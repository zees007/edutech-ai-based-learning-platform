"""
EduTechAI — Follow-Up Limit Resolution & REST Enforcement Tests

Validates:
- Shared `resolve_user_followup_limit` across Admin, Ultra, Pro, Free, custom tiers,
  and inactive subscription role fallbacks.
- `GET /api/v1/sessions/quota` returns the exact follow_up_limit for each tier.
- `POST /api/v1/sessions/{session_id}/step/{step_index}/followup` enforces per-step
  follow-up limits, increments `step.follow_up_count`, and returns 403 FOLLOW_UP_LIMIT_REACHED
  once exhausted.
"""

from types import SimpleNamespace
from unittest.mock import AsyncMock, patch
from uuid import uuid4

import pytest
from httpx import ASGITransport, AsyncClient
from sqlalchemy import select

from app.dependencies import resolve_user_followup_limit
from app.main import create_app
from models.db_models import Role, Subscription, SubscriptionTier, User
from models.schemas import LearningMode, MilestoneStep, StepStatus
from models.shared_memory import SharedMemory
from services.database import get_db_session, init_db
from services.session_manager import SessionManager
from services.user_service import UserService


@pytest.fixture
def app():
    return create_app()


def _fake_user(
    *,
    role_names: list[str],
    priv_codes: list[str] | None = None,
    sub_tier: str | None = None,
    sub_status: str = "active",
    tier_follow_up_limit: int | None = None,
    has_tier_ref: bool = False,
):
    privs = [SimpleNamespace(code=c) for c in (priv_codes or [])]
    roles = [SimpleNamespace(name=n, retired=False, privileges=privs) for n in role_names]
    tier_ref = (
        SimpleNamespace(follow_up_limit_per_step=tier_follow_up_limit)
        if has_tier_ref
        else None
    )
    sub = (
        SimpleNamespace(tier=sub_tier, status=sub_status, tier_ref=tier_ref)
        if sub_tier is not None or has_tier_ref
        else None
    )
    return SimpleNamespace(id="u-test", retired=False, roles=roles, subscription=sub)


def test_resolve_user_followup_limit_cases():
    # Admin via privilege or role -> unlimited
    assert resolve_user_followup_limit(
        _fake_user(role_names=["Free"], priv_codes=["ET_ALL"])
    ) == (True, None)
    assert resolve_user_followup_limit(_fake_user(role_names=["Admin"])) == (True, None)

    # Active subscription with tier_ref limits
    assert resolve_user_followup_limit(
        _fake_user(role_names=["Free"], sub_tier="free", has_tier_ref=True, tier_follow_up_limit=1)
    ) == (False, 1)
    assert resolve_user_followup_limit(
        _fake_user(role_names=["Pro"], sub_tier="pro", has_tier_ref=True, tier_follow_up_limit=5)
    ) == (False, 5)
    assert resolve_user_followup_limit(
        _fake_user(role_names=["Ultra"], sub_tier="ultra", has_tier_ref=True, tier_follow_up_limit=None)
    ) == (True, None)
    assert resolve_user_followup_limit(
        _fake_user(role_names=["Pro"], sub_tier="enterprise", has_tier_ref=True, tier_follow_up_limit=12)
    ) == (False, 12)

    # Inactive subscription ignores tier_ref and falls back to active roles / settings
    assert resolve_user_followup_limit(
        _fake_user(
            role_names=["Free"],
            sub_tier="ultra",
            sub_status="cancelled",
            has_tier_ref=True,
            tier_follow_up_limit=None,
        )
    ) == (False, 1)
    assert resolve_user_followup_limit(
        _fake_user(role_names=["Pro"], sub_tier="free", sub_status="cancelled")
    ) == (False, 5)
    assert resolve_user_followup_limit(
        _fake_user(role_names=["Ultra"], sub_tier=None)
    ) == (True, None)


@pytest.mark.asyncio
async def test_quota_and_rest_followup_enforcement_by_tier(app):
    await init_db()
    sm = SessionManager()

    async def _create_user_with_tier(slug: str, role_name: str):
        email = f"{slug}_{uuid4().hex[:6]}@example.com"
        pwd = "TierUserPass123!"
        async with get_db_session() as db:
            role = (await db.execute(select(Role).where(Role.name == role_name))).scalar_one()
            tier = (
                await db.execute(select(SubscriptionTier).where(SubscriptionTier.slug == slug))
            ).scalar_one()
            user = User(
                email=email,
                password_hash=UserService.hash_password(pwd),
                first_name=slug.title(),
                last_name="Tester",
            )
            user.roles = [role]
            db.add(user)
            await db.flush()
            db.add(
                Subscription(
                    user_id=user.id,
                    tier=slug,
                    tier_id=tier.id,
                    status="active",
                    billing_cycle="monthly",
                    gateway_provider="razorpay",
                )
            )
            await db.commit()
            user_id = user.id
        return user_id, email, pwd

    free_uid, free_email, free_pwd = await _create_user_with_tier("free", "Free")
    pro_uid, pro_email, pro_pwd = await _create_user_with_tier("pro", "Pro")
    ultra_uid, ultra_email, ultra_pwd = await _create_user_with_tier("ultra", "Ultra")

    async def _seed_session(user_id: str) -> str:
        memory = SharedMemory(
            user_id=user_id,
            topic="Linear Algebra",
            learning_mode=LearningMode.BITE_SIZED,
            student_level="general",
        )
        memory.steps = [
            MilestoneStep(
                index=0,
                title="Vectors",
                description="Intro to vectors",
                status=StepStatus.IN_PROGRESS,
                tutor_explanation="Vectors have magnitude and direction.",
            )
        ]
        await sm.create_session(memory, user_id=user_id)
        return memory.session_id

    free_sid = await _seed_session(free_uid)
    pro_sid = await _seed_session(pro_uid)
    ultra_sid = await _seed_session(ultra_uid)

    with patch(
        "agents.socratic_tutor.SocraticTutorAgent.answer_followup",
        new=AsyncMock(return_value="Mocked follow-up answer."),
    ):
        async with AsyncClient(
            transport=ASGITransport(app=app), base_url="http://testserver"
        ) as client:
            # 1. Free tier: quota follow_up_limit == 1, 1st succeeds, 2nd -> 403
            login_free = await client.post(
                "/api/v1/auth/login", json={"email": free_email, "password": free_pwd}
            )
            free_headers = {"Authorization": f"Bearer {login_free.json()['access_token']}"}
            quota_free = await client.get("/api/v1/sessions/quota", headers=free_headers)
            assert quota_free.status_code == 200
            assert quota_free.json()["follow_up_limit"] == 1

            ok_free = await client.post(
                f"/api/v1/sessions/{free_sid}/step/0/followup",
                json={"question": "First question?"},
                headers=free_headers,
            )
            assert ok_free.status_code == 200
            assert ok_free.json()["follow_up_count"] == 1

            blocked_free = await client.post(
                f"/api/v1/sessions/{free_sid}/step/0/followup",
                json={"question": "Second question?"},
                headers=free_headers,
            )
            assert blocked_free.status_code == 403
            assert blocked_free.json()["error_code"] == "FOLLOW_UP_LIMIT_REACHED"

            # 2. Pro tier: quota follow_up_limit == 5, 5 succeed, 6th -> 403
            login_pro = await client.post(
                "/api/v1/auth/login", json={"email": pro_email, "password": pro_pwd}
            )
            pro_headers = {"Authorization": f"Bearer {login_pro.json()['access_token']}"}
            quota_pro = await client.get("/api/v1/sessions/quota", headers=pro_headers)
            assert quota_pro.status_code == 200
            assert quota_pro.json()["follow_up_limit"] == 5

            for i in range(5):
                res = await client.post(
                    f"/api/v1/sessions/{pro_sid}/step/0/followup",
                    json={"question": f"Pro q{i + 1}?"},
                    headers=pro_headers,
                )
                assert res.status_code == 200
                assert res.json()["follow_up_count"] == i + 1

            blocked_pro = await client.post(
                f"/api/v1/sessions/{pro_sid}/step/0/followup",
                json={"question": "Pro q6?"},
                headers=pro_headers,
            )
            assert blocked_pro.status_code == 403
            assert blocked_pro.json()["error_code"] == "FOLLOW_UP_LIMIT_REACHED"

            # 3. Ultra tier: quota follow_up_limit is None, > 5 succeed
            login_ultra = await client.post(
                "/api/v1/auth/login", json={"email": ultra_email, "password": ultra_pwd}
            )
            ultra_headers = {"Authorization": f"Bearer {login_ultra.json()['access_token']}"}
            quota_ultra = await client.get("/api/v1/sessions/quota", headers=ultra_headers)
            assert quota_ultra.status_code == 200
            assert quota_ultra.json()["follow_up_limit"] is None

            for i in range(6):
                res = await client.post(
                    f"/api/v1/sessions/{ultra_sid}/step/0/followup",
                    json={"question": f"Ultra q{i + 1}?"},
                    headers=ultra_headers,
                )
                assert res.status_code == 200
                assert res.json()["follow_up_count"] == i + 1
