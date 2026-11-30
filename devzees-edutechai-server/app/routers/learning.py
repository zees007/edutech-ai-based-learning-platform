"""
EduTechAI — Learning REST Endpoints

REST API for managing learning sessions:
- POST /api/learn — Start a new learning session
- GET /api/sessions/quota — Get user monthly session quota
- GET /api/sessions/{session_id} — Get session state & progress
- POST /api/sessions/{session_id}/step/{step_index}/complete — Mark step done
- POST /api/sessions/{session_id}/mode — Switch learning mode
- GET /api/sessions — Search & paginate user learning sessions
- DELETE /api/sessions/{session_id} — Delete learning session
"""

from __future__ import annotations

import asyncio
from datetime import date
import logging

from fastapi import APIRouter, Depends, Query, Request

from pydantic import BaseModel
from agents.orchestrator import OrchestratorAgent
from agents.socratic_tutor import SocraticTutorAgent
from app.dependencies import (
    get_current_user,
    require_privilege,
    has_privilege,
    resolve_user_followup_limit,
)
from app.exceptions import BadRequestException, NotFoundException, ForbiddenException
from app.privileges_config import (
    ET_ALL,
    ET_VIEW_USER,
    ET_FULL_ACCESS_USER,
    ET_VIEW_ANALYTICS,
    ET_INTERACT_LEARNING_SESSION,
    ET_START_LEARNING_SESSION,
    ET_VIEW_LEARNING_HISTORY,
    ET_VIEW_QUOTA,
    ET_ACCESS_DEEP_DIVE_MODE,
    ET_REGENERATE_STEP,
    ET_ACCESS_ACADEMIC_SEARCH,
    ET_DASHBOARD,
)
from models.dashboard_schemas import (
    LearnerStandingResponse,
    LearningDashboardResponse,
    PeriodPerformanceResponse,
)
from services.analytics_service import AnalyticsService
from services.database import get_db
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from models.db_models import User
from models.schemas import (
    AcademicPaper,
    LearningMode,
    LearningRequest,
    ModeChangeRequest,
    SessionQuotaResponse,
    SessionResponse,
    StepStatus,
)
from models.shared_memory import SharedMemory
from models.user_schemas import SearchDTO
from services.cache import BoundedTTLCache, BoundedTTLSet
from services.session_manager import SessionManager
from config import get_settings

class FollowUpRequest(BaseModel):
    question: str

logger = logging.getLogger(__name__)
router = APIRouter()
session_manager = SessionManager()
settings = get_settings()

# ─── Bounded In-memory session store (30-min sliding TTL, max 5000 active sessions) ───
_sessions: BoundedTTLCache[SharedMemory] = BoundedTTLCache(
    maxsize=5000, ttl_seconds=1800.0, sliding=True
)
_cancelled_session_ids: BoundedTTLSet = BoundedTTLSet(maxsize=5000, ttl_seconds=3600.0)


async def get_session_or_404(session_id: str) -> SharedMemory:
    """Retrieve a session from memory or DB, or raise 404."""
    memory = _sessions.get(session_id)
    if memory is not None:
        return memory

    memory = await session_manager.get_session(session_id)
    if memory:
        _sessions[session_id] = memory
        return memory

    raise NotFoundException(
        error_code="SESSION_NOT_FOUND",
        errors=f"Session '{session_id}' not found.",
    )


# Backward-compatible alias
get_session = get_session_or_404


def get_user_tier_and_is_unlimited(user: User) -> tuple[str, bool]:
    """
    Determine the user's billing tier and whether they have unlimited sessions.
    Evaluates role and subscription directly from the database entity, checking
    dynamic tier limits if available.
    """
    active_role_names = {r.name.lower() for r in user.roles if not r.retired}

    # 1. Admin role always gets unlimited sessions
    if "admin" in active_role_names:
        return "admin", True

    # 2. Check active subscription record and bound tier limits
    if user.subscription and user.subscription.status == "active":
        sub_tier = user.subscription.tier.lower()
        if user.subscription.tier_ref:
            is_unlimited = user.subscription.tier_ref.monthly_session_limit is None
            return sub_tier, is_unlimited

        if sub_tier in ("pro", "ultra"):
            return sub_tier, True
        if sub_tier == "free":
            return "free", False

    # 3. Fallback to assigned role if subscription record is missing or pending
    if "ultra" in active_role_names:
        return "ultra", True
    if "pro" in active_role_names:
        return "pro", True

    return "free", False


def _build_session_response(memory: SharedMemory) -> SessionResponse:
    """Helper to merge step results into the milestone steps for API responses."""
    for idx, step in enumerate(memory.steps):
        # Synchronize quiz score from session-level dict onto the step if not set
        if step.quiz_score is None and idx in memory.quiz_scores:
            step.quiz_score = memory.quiz_scores[idx]

        if idx < memory.steps_completed:
            step.status = StepStatus.COMPLETE
        elif idx == memory.current_step_index and step.status != StepStatus.COMPLETE:
            step.status = StepStatus.IN_PROGRESS

    return SessionResponse(
        session_id=memory.session_id,
        topic=memory.topic,
        learning_mode=memory.learning_mode,
        student_level=memory.student_level,
        created_at=memory.created_at,
        steps=memory.steps,
        current_step_index=memory.current_step_index,
        xp_earned=memory.xp_earned,
        steps_completed=memory.steps_completed,
        conversation_history=memory.conversation_history,
    )


@router.post(
    "/learn",
    response_model=SessionResponse,
    dependencies=[Depends(require_privilege(ET_START_LEARNING_SESSION))],
)
async def start_learning_session(
    request: LearningRequest,
    http_request: Request,
    current_user: User = Depends(get_current_user),
):
    """
    Start a new learning session for a topic.

    The Orchestrator agent will decompose the topic into milestone steps.
    Returns the session ID and the learning plan.
    """
    logger.info(
        f"New learning session for user '{current_user.id}': topic='{request.topic}', mode={request.learning_mode}"
    )

    # 1. Enforce Learning Mode Privilege
    if request.learning_mode == LearningMode.DEEP_DIVE:
        if not has_privilege(current_user, ET_ACCESS_DEEP_DIVE_MODE):
            raise ForbiddenException(
                error_code="MODE_UPGRADE_REQUIRED",
                errors="Upgrade to Pro or Ultra to access Deep Dive mode."
            )

    # 2. Enforce Monthly Session Quota
    tier, is_unlimited = get_user_tier_and_is_unlimited(current_user)
    if not is_unlimited:
        tier_ref = current_user.subscription.tier_ref if current_user.subscription else None
        session_limit = (
            tier_ref.monthly_session_limit
            if tier_ref and tier_ref.monthly_session_limit is not None
            else settings.free_monthly_session_limit
        )
        monthly_sessions = await session_manager.get_monthly_session_count(current_user.id)
        if monthly_sessions >= session_limit:
            raise ForbiddenException(
                error_code="SESSION_QUOTA_EXCEEDED",
                errors=f"You have reached your limit of {session_limit} AI sessions this month. Upgrade your plan for higher limits."
            )

    # Create SharedMemory for this session
    memory_kwargs = {
        "user_id": current_user.id,
        "topic": request.topic,
        "learning_mode": request.learning_mode,
        "student_level": request.student_level,
    }
    if request.session_id:
        memory_kwargs["session_id"] = request.session_id

    memory = SharedMemory(**memory_kwargs)

    # Check if session was pre-cancelled before starting
    if memory.session_id in _cancelled_session_ids:
        logger.info(f"Session {memory.session_id} pre-cancelled before orchestrator. Aborting.")
        _cancelled_session_ids.discard(memory.session_id)
        raise BadRequestException(
            error_code="SESSION_CANCELLED",
            errors=f"Session '{memory.session_id}' was cancelled.",
        )

    try:
        # Run the Orchestrator to create the learning plan
        orchestrator = OrchestratorAgent()
        await orchestrator.execute(memory)

        # Check if cancelled during orchestrator execution
        if memory.session_id in _cancelled_session_ids or await http_request.is_disconnected():
            logger.info(f"Session {memory.session_id} cancelled during milestone creation. Discarding...")
            _cancelled_session_ids.discard(memory.session_id)
            _sessions.pop(memory.session_id, None)
            raise BadRequestException(
                error_code="SESSION_CANCELLED",
                errors=f"Session '{memory.session_id}' was cancelled by user.",
            )

        # Store in-memory and persist to database
        _sessions[memory.session_id] = memory
        try:
            await session_manager.create_session(memory, user_id=current_user.id)
        except Exception as e:
            logger.warning(f"Failed to persist session {memory.session_id} to DB: {e}")

        # Check if cancelled right after DB persistence
        if memory.session_id in _cancelled_session_ids or await http_request.is_disconnected():
            logger.info(f"Session {memory.session_id} cancelled right after DB persistence. Cleaning up DB...")
            _cancelled_session_ids.discard(memory.session_id)
            _sessions.pop(memory.session_id, None)
            try:
                await session_manager.delete_session(memory.session_id, user_id=current_user.id)
            except Exception as e:
                logger.warning(f"Failed to delete cancelled session {memory.session_id}: {e}")
            raise BadRequestException(
                error_code="SESSION_CANCELLED",
                errors=f"Session '{memory.session_id}' was cancelled by user.",
            )

        logger.info(f"Session {memory.session_id} created with {len(memory.steps)} steps")

        return _build_session_response(memory)
    except asyncio.CancelledError:
        logger.info(f"Client disconnected during /learn for session {memory.session_id}. Cleaning up...")
        _sessions.pop(memory.session_id, None)
        try:
            await session_manager.delete_session(memory.session_id, user_id=current_user.id)
        except Exception as e:
            logger.warning(f"Failed to cleanup cancelled session {memory.session_id}: {e}")
        raise


@router.get(
    "/sessions/quota",
    response_model=SessionQuotaResponse,
    dependencies=[Depends(require_privilege(ET_VIEW_QUOTA))],
)
async def get_session_quota(
    current_user: User = Depends(get_current_user),
):
    """
    Retrieve the monthly AI session quota status for the authenticated user.
    - Free tier: 10 sessions/month limit, returns used and remaining count.
    - Pro / Ultra / Admin tier: unlimited sessions (is_unlimited=True).
    """
    tier, is_unlimited = get_user_tier_and_is_unlimited(current_user)
    used = await session_manager.get_monthly_session_count(current_user.id)

    tier_ref = (
        current_user.subscription.tier_ref
        if current_user.subscription and current_user.subscription.status == "active"
        else None
    )
    is_admin = has_privilege(current_user, "ET_ALL") or any(r.name.lower() == "admin" for r in current_user.roles if not r.retired)

    _, follow_up_limit = resolve_user_followup_limit(current_user)
    if is_admin:
        youtube_limit = None
    else:
        youtube_limit = tier_ref.youtube_limit_per_step if tier_ref else 1

    if is_unlimited:
        return SessionQuotaResponse(
            tier=tier,
            is_unlimited=True,
            used=used,
            limit=None,
            remaining=None,
            follow_up_limit=follow_up_limit,
            youtube_limit=youtube_limit,
        )

    session_limit = (
        tier_ref.monthly_session_limit
        if tier_ref and tier_ref.monthly_session_limit is not None
        else settings.free_monthly_session_limit
    )
    remaining = max(0, session_limit - used)
    return SessionQuotaResponse(
        tier=tier,
        is_unlimited=False,
        used=used,
        limit=session_limit,
        remaining=remaining,
        follow_up_limit=follow_up_limit,
        youtube_limit=youtube_limit,
    )


@router.get(
    "/sessions/{session_id}",
    response_model=SessionResponse,
    dependencies=[Depends(require_privilege(ET_INTERACT_LEARNING_SESSION))],
)
async def get_session_state(session_id: str):
    """Retrieve the current state of a learning session."""
    memory = await get_session_or_404(session_id)
    return _build_session_response(memory)


@router.post(
    "/sessions/{session_id}/step/{step_index}/complete",
    dependencies=[Depends(require_privilege(ET_INTERACT_LEARNING_SESSION))],
)
async def complete_step(
    session_id: str, 
    step_index: int,
    current_user: User = Depends(get_current_user)
):
    """
    Mark a step as complete and advance the session progress.
    Awards XP via Gamification service.
    """
    memory = await get_session_or_404(session_id)

    if step_index < 0 or step_index >= len(memory.steps):
        raise BadRequestException(
            error_code="INVALID_STEP_INDEX",
            errors=f"Step index {step_index} out of range [0, {len(memory.steps) - 1}]",
        )

    # Mark complete
    memory.mark_step_complete(step_index)

    # Award XP
    from services.gamification import calculate_step_xp, update_streak, XP_SESSION_COMPLETE
    from services.subscription_service import SubscriptionService
    from services.database import get_db_session

    memory.streak_count = update_streak(
        memory.created_at,
        getattr(memory, "streak_count", 0),
    )

    # Resolve dynamic streak multiplier based on active SubscriptionTier
    async with get_db_session() as db:
        multiplier = await SubscriptionService.get_user_streak_multiplier(db, current_user)

    # Base step XP (10 XP flat) + Tier-scaled Streak Bonus
    awarded_xp = calculate_step_xp(streak_count=memory.streak_count, multiplier=multiplier)

    # Award +50 XP flat session completion bonus if all milestone steps are now complete
    if memory.is_complete:
        awarded_xp += XP_SESSION_COMPLETE

    memory.xp_earned += awarded_xp

    # Attribute step completion XP to milestone step
    step_total_xp = awarded_xp
    if 0 <= step_index < len(memory.steps):
        step_obj = memory.steps[step_index]
        step_obj.xp_earned = getattr(step_obj, "xp_earned", 0) + awarded_xp
        step_total_xp = step_obj.xp_earned

    try:
        await session_manager.update_session(memory)
        await session_manager.save_step_progress(
            session_id=session_id,
            step_index=step_index,
            status="complete",
            xp_earned=step_total_xp,
        )
        AnalyticsService.invalidate_standing_cache(current_user.id)
    except Exception as e:
        logger.warning(f"Failed to persist step progress to DB: {e}")

    # Broadcast XPUpdateEvent
    try:
        from models.schemas import XPUpdateEvent
        from services.gamification import calculate_level
        from app.routers.websocket import manager as ws_manager
        
        level_info = calculate_level(memory.xp_earned)
        xp_event = XPUpdateEvent(
            xp_earned=awarded_xp,
            total_xp=memory.xp_earned,
            level=level_info["level"],
            level_title=level_info["title"],
        )
        await ws_manager.send_event(session_id, xp_event)
    except Exception as e:
        logger.error(f"Failed to broadcast XPUpdateEvent: {e}")

    logger.info(
        f"Session {session_id}: step {step_index} completed (+{awarded_xp} XP, total={memory.xp_earned})"
    )

    return {
        "message": f"Step {step_index} completed!",
        "xp_earned": awarded_xp,
        "total_xp": memory.xp_earned,
        "next_step_index": memory.current_step_index,
        "is_session_complete": memory.is_complete,
        "progress_percentage": memory.progress_percentage,
    }


@router.post(
    "/sessions/{session_id}/step/{step_index}/followup",
    dependencies=[Depends(require_privilege(ET_INTERACT_LEARNING_SESSION))],
)
async def answer_followup(
    session_id: str, 
    step_index: int,
    request: FollowUpRequest,
    current_user: User = Depends(get_current_user)
):
    """
    Answer a follow up question from the student on a specific step.
    """
    memory = await get_session_or_404(session_id)

    if step_index < 0 or step_index >= len(memory.steps):
        raise BadRequestException(
            error_code="INVALID_STEP_INDEX",
            errors=f"Step index {step_index} out of range [0, {len(memory.steps) - 1}]",
        )

    step = memory.steps[step_index]

    is_unlimited, limit = resolve_user_followup_limit(current_user)
    if not is_unlimited and limit is not None and step.follow_up_count >= limit:
        raise ForbiddenException(
            error_code="FOLLOW_UP_LIMIT_REACHED",
            errors="Follow-up limit reached for this step. Upgrade for more questions.",
        )

    tutor = SocraticTutorAgent()
    step.follow_up_count += 1
    memory.add_conversation_turn("student", request.question, step_index=step_index)

    chat_history_dicts = [
        {"role": "user" if t.role == "student" else "assistant", "text": t.content}
        for t in memory.conversation_history
    ]

    try:
        answer = await tutor.answer_followup(
            question=request.question,
            step_title=step.title,
            step_description=step.description,
            explanation=step.tutor_explanation or "",
            topic=memory.topic,
            student_level=memory.student_level,
            chat_history=chat_history_dicts,
        )
    except Exception:
        step.follow_up_count = max(0, step.follow_up_count - 1)
        raise

    memory.add_conversation_turn("tutor", answer, step_index=step_index)

    try:
        await session_manager.update_session(memory)
    except Exception as e:
        logger.warning(f"Failed to persist session after follow-up: {e}")

    return {"answer": answer, "follow_up_count": step.follow_up_count}

@router.post(
    "/sessions/{session_id}/step/{step_index}/regenerate",
    dependencies=[Depends(require_privilege(ET_REGENERATE_STEP))],
)
async def regenerate_step(
    session_id: str, 
    step_index: int,
):
    """
    Regenerate the content and results for a specific step.
    Requires ET_REGENERATE_STEP privilege (Pro/Ultra feature).
    """
    memory = await get_session_or_404(session_id)

    if step_index < 0 or step_index >= len(memory.steps):
        raise BadRequestException(
            error_code="INVALID_STEP_INDEX",
            errors=f"Step index {step_index} out of range [0, {len(memory.steps) - 1}]",
        )

    # Clear the step content so it can be regenerated upon next interaction or load
    step = memory.steps[step_index]
    step.tutor_explanation = None
    step.socratic_questions = []
    step.quiz = None
    step.follow_up_count = 0

    # Clear conversation history ONLY for the regenerated step
    memory.conversation_history = [
        turn for turn in memory.conversation_history 
        if turn.step_index != step_index
    ]
    
    # We could optionally trigger the agents right here, but typically the orchestrator/ws layer 
    # lazy-loads or we just return success and let the client re-fetch/re-interact.

    try:
        await session_manager.update_session(memory)
    except Exception as e:
        logger.warning(f"Failed to update session after step regeneration: {e}")

    logger.info(f"Session {session_id}: step {step_index} cleared for regeneration")

    return {
        "message": f"Step {step_index} has been marked for regeneration.",
    }


@router.post(
    "/sessions/{session_id}/mode",
    dependencies=[Depends(require_privilege(ET_INTERACT_LEARNING_SESSION))],
)
async def change_learning_mode(
    session_id: str, 
    request: ModeChangeRequest,
    current_user: User = Depends(get_current_user)
):
    """
    Switch the learning mode for an active session.
    Affects how subsequent steps are generated (content depth, media emphasis).
    """
    memory = await get_session_or_404(session_id)
    
    # Check privilege for Deep Dive mode
    if request.learning_mode == LearningMode.DEEP_DIVE:
        if not has_privilege(current_user, ET_ACCESS_DEEP_DIVE_MODE):
            raise ForbiddenException(
                error_code="MODE_UPGRADE_REQUIRED",
                errors="Upgrade to Pro or Ultra to access Deep Dive mode."
            )

    old_mode = memory.learning_mode
    memory.learning_mode = request.learning_mode

    try:
        await session_manager.update_session(memory)
    except Exception as e:
        logger.warning(f"Failed to update session mode in DB: {e}")

    logger.info(f"Session {session_id}: mode changed {old_mode} → {request.learning_mode}")

    return {
        "message": f"Learning mode changed to {request.learning_mode.value}",
        "previous_mode": old_mode.value,
        "new_mode": request.learning_mode.value,
    }


@router.get(
    "/sessions",
    dependencies=[Depends(require_privilege(ET_VIEW_LEARNING_HISTORY))],
)
async def list_user_sessions(
    page: int = Query(0, ge=0, description="0-indexed page number"),
    size: int = Query(20, ge=1, le=100, description="Page size limit"),
    lookup_text: str | None = Query(None, description="Search term for topic, mode, level"),
    status_filter: str = Query("all", description="Status filter: all, in_progress, completed"),
    current_user: User = Depends(get_current_user),
):
    """
    Search & paginate learning sessions for the currently authenticated user.
    Incomplete sessions are sorted to the top, followed by completed sessions.
    """
    search_dto = SearchDTO(
        page=page,
        size=size,
        sortBy="updated_at",
        isDesc=True,
        lookupText=lookup_text,
    )
    items, total = await session_manager.search_user_sessions(
        user_id=current_user.id,
        dto=search_dto,
        status_filter=status_filter,
    )

    return {
        "items": items,
        "total": total,
        "page": page,
        "size": size,
    }


async def _resolve_analytics_target_user(
    current_user: User,
    user_id: str | None,
    db: AsyncSession,
) -> str:
    """
    Resolve and validate the target user ID for analytics endpoints.
    Regular users can only view their own analytics. Users with ET_ALL (SuperAdmin),
    ET_VIEW_USER, ET_FULL_ACCESS_USER, or ET_VIEW_ANALYTICS can inspect another user.
    """
    cleaned_id = user_id.strip() if user_id and user_id.strip() else None
    target_id = cleaned_id or current_user.id

    if target_id != current_user.id:
        can_inspect = (
            has_privilege(current_user, ET_ALL)
            or has_privilege(current_user, ET_VIEW_USER)
            or has_privilege(current_user, ET_FULL_ACCESS_USER)
            or has_privilege(current_user, ET_VIEW_ANALYTICS)
        )
        if not can_inspect:
            raise ForbiddenException("Permission required to view another user's learning dashboard.")

        stmt = select(User).where(User.id == target_id)
        res = await db.execute(stmt)
        target_user = res.scalar_one_or_none()
        if not target_user:
            raise NotFoundException(f"User with ID '{target_id}' was not found.")

    return target_id


@router.get(
    "/learning/analytics/standing",
    response_model=LearnerStandingResponse,
    dependencies=[Depends(require_privilege(ET_DASHBOARD))],
)
async def get_learner_standing(
    user_id: str | None = Query(None, description="Optional target user ID (admin privilege required if not self)"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """
    Retrieve all-time cumulative gamification standing: level title, XP progression,
    active and personal best study streaks, and permanently unlocked trophies.
    """
    target_id = await _resolve_analytics_target_user(current_user, user_id, db)
    return await AnalyticsService.get_user_standing(
        db=db,
        user_id=target_id,
    )


@router.get(
    "/learning/analytics/performance",
    response_model=PeriodPerformanceResponse,
    dependencies=[Depends(require_privilege(ET_DASHBOARD))],
)
async def get_learner_performance(
    user_id: str | None = Query(None, description="Optional target user ID (admin privilege required if not self)"),
    time_range: str = Query("30d", pattern="^(7d|30d|90d|1y|all|custom)$", description="Performance interval window"),
    start_date: date | None = Query(None, description="Start date YYYY-MM-DD for custom range"),
    end_date: date | None = Query(None, description="End date YYYY-MM-DD for custom range"),
    tz_offset_minutes: int = Query(0, ge=-840, le=840, description="Client timezone offset in minutes"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """
    Retrieve interval-scoped learner performance metrics, quiz accuracy curves,
    weak concept identification, mode usage, and heatmap density for the specified time window.
    """
    target_id = await _resolve_analytics_target_user(current_user, user_id, db)
    return await AnalyticsService.get_user_performance(
        db=db,
        user_id=target_id,
        time_range=time_range,
        start_date=start_date,
        end_date=end_date,
        tz_offset_minutes=tz_offset_minutes,
    )


@router.delete(
    "/sessions/{session_id}",
    dependencies=[Depends(require_privilege(ET_INTERACT_LEARNING_SESSION))],
)
async def delete_user_session(
    session_id: str,
    current_user: User = Depends(get_current_user),
):
    """
    Delete a learning session and associated progress records belonging to the current user.
    """
    _cancelled_session_ids.add(session_id)
    _sessions.pop(session_id, None)

    deleted = await session_manager.delete_session(session_id=session_id, user_id=current_user.id)

    return {"message": f"Session '{session_id}' deleted successfully", "deleted": deleted}


@router.post(
    "/sessions/{session_id}/cancel",
    dependencies=[Depends(require_privilege(ET_INTERACT_LEARNING_SESSION))],
)
async def cancel_learning_session(
    session_id: str,
    current_user: User = Depends(get_current_user),
):
    """
    Cancel an in-progress learning session during active synthesis.
    - If user is on Free tier: logs usage against the monthly session quota.
    - Atomically deletes the session, gamification, and step progress records from DB.
    - Cleans up in-memory session and active WebSocket.
    """
    _cancelled_session_ids.add(session_id)
    memory = _sessions.get(session_id) or await session_manager.get_session(session_id)
    if memory and memory.user_id and memory.user_id != current_user.id:
        raise ForbiddenException(
            error_code="SESSION_ACCESS_DENIED",
            errors="You do not have permission to cancel this session.",
        )

    tier, is_unlimited = get_user_tier_and_is_unlimited(current_user)
    if not is_unlimited:
        await session_manager.record_session_usage(
            user_id=current_user.id,
            session_id=session_id,
            action="cancelled_in_synthesis",
        )

    # Disconnect active WebSocket if connected and cancel background tasks
    try:
        from app.routers.websocket import manager as ws_manager
        ws = ws_manager.active_connections.get(session_id)
        if ws:
            try:
                await ws.close()
            except Exception:
                pass
            ws_manager.disconnect(session_id)
        else:
            ws_manager.cancel_tasks(session_id)
    except Exception as e:
        logger.warning(f"Error disconnecting WebSocket during session cancel: {e}")

    # Delete session records atomically from DB
    deleted = await session_manager.delete_session(session_id=session_id, user_id=current_user.id)

    # Remove from in-memory cache
    _sessions.pop(session_id, None)

    logger.info(
        f"Session {session_id} cancelled by user {current_user.id} (deleted={deleted}, quota_consumed={not is_unlimited})"
    )

    return {
        "message": f"Session '{session_id}' cancelled and cleaned up successfully.",
        "quota_consumed": not is_unlimited,
    }



@router.get(
    "/academic/search",
    response_model=list[AcademicPaper],
    dependencies=[Depends(require_privilege(ET_ACCESS_ACADEMIC_SEARCH))],
)
async def search_academic_papers(
    query: str = Query(..., min_length=1, description="Topic or query keywords for scholarly research"),
    max_results: int = Query(5, ge=1, le=10, description="Maximum number of papers to return"),
    current_user: User = Depends(get_current_user),
):
    """
    Search across OpenAlex, Semantic Scholar, and arXiv in parallel.
    Returns deduplicated, relevance-ranked papers with AI TLDR summaries & open-access links.
    Protected by ET_ACCESS_ACADEMIC_SEARCH privilege.
    """
    from services.academic_client import AcademicClient

    client = AcademicClient()
    papers = await client.search_all(query=query, max_results=max_results)
    return papers

