# EduTechAI — Scalability & Efficiency Review Report

> **Target Scale:** 1,00,000 (1 Lakh) users · 1,000 sessions/user · 500 concurrent users  
> **Total Row Volume:** ~100M session rows · ~500M–1B step_progress rows · ~100M gamification rows  
> **Generated:** 2026-11-30  
> **Scope:** Admin Panel APIs, Dashboard/Analytics APIs, WebSocket Layer, Database, Caching, Concurrency

---

## Executive Summary

The EduTechAI server is built on **FastAPI + async SQLAlchemy + PostgreSQL (asyncpg)**, which is a solid async foundation. Many scalability best practices are already in place: bounded in-memory TTL/LRU caches, bulk queries replacing N+1 patterns, CTE-consolidated analytics queries, trigram GIN indexes for search, and connection pool tuning. However, at the target scale of **1 lakh users × 1,000 sessions each**, several critical bottlenecks emerge that must be addressed before production deployment.

| Area | Current Rating | At Target Scale |
|------|:---:|:---:|
| Admin Metrics API | ⚠️ Moderate | 🔴 Bottleneck |
| Dashboard Standing API | ✅ Good | ⚠️ Moderate |
| Dashboard Performance API | ⚠️ Moderate | 🔴 Bottleneck |
| User Search API | ✅ Good | ✅ Good |
| WebSocket Concurrency | ⚠️ Moderate | 🔴 Bottleneck |
| Session Management | ⚠️ Moderate | 🔴 Bottleneck |
| Database Connection Pool | ✅ Good | ⚠️ Moderate |
| In-Memory Caching | ✅ Good | ⚠️ Moderate |
| DB Indexing | ✅ Good | ✅ Good |

**Overall Verdict:** The system can handle ~10K–20K users comfortably today. Reaching **1 lakh users with 500 concurrent** requires targeted improvements in 6 critical areas.

---

## 1. Admin Panel APIs — Detailed Analysis

### 1.1 `GET /admin/metrics` — Admin Dashboard Metrics

**File:** [`admin_service.py#L17-L84`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/services/admin_service.py#L17-L84)

**Current Implementation:**
- Runs 3 separate `COUNT` queries sequentially: users, roles, and subscription tier breakdown
- Each query touches the full table every time (no caching)

**Scalability Issues at 1 Lakh Users:**

| Query | Rows Scanned | Estimated Time |
|-------|:---:|:---:|
| `COUNT(users) WHERE retired=False` | 100K rows | ~15-30ms |
| `COUNT(roles) WHERE retired=False` | ~10 rows | <1ms |
| Subscription `GROUP BY tier` with JOIN | 100K subscriptions + 100K users | ~50-150ms |

**🔴 Critical Issue — No Result Caching:**
```python
# Every admin dashboard page load triggers 3 fresh DB queries
users_stmt = select(func.count(User.id)).where(User.retired == False)
# ... followed by roles count ... followed by subscription join
```
At 1 lakh users, the subscription GROUP BY query joins `subscriptions` with `users` table (100K × 100K), filters, and groups — this will take **50-150ms per request**. If multiple admins refresh the dashboard, this hits the DB hard.

**🟡 Moderate Issue — Sequential Query Execution:**
Three queries run sequentially instead of concurrently. Total response time = sum of all three instead of max.

**Recommendations:**
1. **Add TTL cache** (5-min BoundedTTLCache) for the entire `AdminMetricsResponse` — metrics don't change per-second
2. **Consolidate into a single CTE query** (similar to what `AnalyticsService.get_user_standing` already does)
3. **Run queries concurrently** with `asyncio.gather()` if keeping them separate
4. **Add a composite index** on `subscriptions(status, tier)` — already partially done with `ix_subscriptions_tier_status`

### 1.2 `GET /admin/tiers` — List Subscription Tiers

**File:** [`admin_service.py#L88-L137`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/services/admin_service.py#L88-L137)

**Current Implementation:**
- Fetches all tiers with `selectinload(SubscriptionTier.role)` ✅
- Runs a separate `GROUP BY` count query for active subscribers per tier
- Both queries are lightweight (tiers table is small: ~5-10 rows)

**✅ Assessment: This endpoint is efficient.** The tier table will never grow large. The subscriber count query benefits from `ix_subscriptions_tier_status` index.

### 1.3 `POST/PUT/DELETE /admin/tiers` — Tier CRUD

**Files:** [`admin_service.py#L139-L314`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/services/admin_service.py#L139-L314)

**✅ Assessment: These are low-frequency admin operations.** They properly invalidate the tier cache via `SubscriptionService.invalidate_tier_cache()`. The slug uniqueness check and role validation are single-row lookups with indexed columns.

### 1.4 Admin Feedback Moderation

**File:** [`feedback.py#L212-L305`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/app/routers/feedback.py#L212-L305)

**🟡 Moderate Issue — Metrics Query Scans Full Table:**
```python
metrics_stmt = select(
    func.count(FeedbackRecord.id).label("total_count"),
    func.count(case((FeedbackRecord.status == "pending", ...))),
    # ... 3 more conditional counts + AVG
)
```
At scale (100K+ feedback rows), this unfiltered aggregation scans the entire `feedbacks` table on every admin page load.

**Recommendations:**
1. Cache the metrics summary with a 2-min TTL (admin feedback doesn't change per-second)
2. Add index on `feedbacks(status)` for the filtered list query

### 1.5 Admin User Search

**File:** [`user_service.py#L200-L248`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/services/user_service.py#L200-L248)

**✅ Assessment: Well-optimized.** Uses:
- GIN trigram indexes (`ix_users_fname_trgm`, `ix_users_lname_trgm`, `ix_users_email_trgm`, `ix_users_mobile_trgm`) for `ILIKE` search
- `COUNT` + `LIMIT/OFFSET` pagination pattern
- Direct column filtering without loading relationships

---

## 2. Dashboard & Analytics APIs — Detailed Analysis

### 2.1 `GET /learning/analytics/standing` — Learner Standing (HUD)

**File:** [`analytics_service.py#L99-L255`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/services/analytics_service.py#L99-L255)

**Current Implementation (Well-Designed):**
- Uses **3 CTEs consolidated into 1 round-trip** for XP, session stats, and step stats ✅
- In-memory **BoundedTTLCache** (5-min TTL, 10K max entries) for responses ✅
- Cache invalidation on step completion events ✅
- Streak calculation uses only distinct dates (not full rows) ✅

**🟡 Moderate Issue — Streak Query at 1,000 Sessions/User:**
```python
sp_dates_query = (
    select(func.distinct(func.date(StepProgress.completed_at)))
    .join(SessionRecord, ...)
    .where(SessionRecord.user_id == user_id, ...)
)
```
For a power user with 1,000 sessions × ~5 steps each = **5,000 step_progress rows** to scan. With the `ix_step_progress_session_status` index + the join on `sessions.user_id`, PostgreSQL will need to:
1. Index scan `sessions` for user_id → ~1,000 session_ids
2. Index scan `step_progress` for those session_ids → ~5,000 rows
3. Extract distinct dates

**Estimated time: 20-80ms** (acceptable, and cached for 5 min).

**🟡 Moderate Issue — Trophy Persistence Query:**
```python
persisted_query = select(UserTrophy.trophy_id, UserTrophy.unlocked_at)
    .where(UserTrophy.user_id == user_id)
```
This is fine (max 6 trophies per user), but it runs outside the CTE consolidation, adding an extra round-trip.

**Recommendations:**
1. Consider adding a **covering index** on `step_progress(session_id, status, completed_at)` to avoid table lookups for the dates query
2. Include trophy query inside the CTE consolidation

### 2.2 `GET /learning/analytics/performance` — Period Performance

**File:** [`analytics_service.py#L348-L765`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/services/analytics_service.py#L348-L765)

**🔴 Critical — The Most Expensive Endpoint:**

This is the heaviest API in the entire system. For a user with 1,000 sessions and `time_range=all`:

| Operation | Rows | Estimated Time |
|-----------|:---:|:---:|
| StepProgress JOIN sessions (all user steps) | ~5,000 rows | 30-100ms |
| Sessions query (all user sessions) | 1,000 rows | 10-30ms |
| Step aggregation per-session (GROUP BY) | 1,000 groups | 20-50ms |
| Step titles fetch (JSONB extraction) | Variable | 10-50ms |
| Python-side loop (heatmap, duration clamping) | 5,000 iterations | 5-15ms |

**Total estimated: 75-245ms per request (uncached)**

**Key Design Strengths Already Present:**
- ✅ Never loads `state_json` blob in the main queries (uses column projection)
- ✅ SQL-side window filtering reduces scanned rows for shorter time ranges
- ✅ Uses PostgreSQL `jsonb_array_elements` with `CROSS JOIN LATERAL` for step titles (avoids loading full JSON blobs)
- ✅ Lookback window for step duration clamping is bounded

**Remaining Issues:**

1. **No result caching** — every page load re-runs the full computation
2. **Python-side nested loops** for heatmap/duration clamping could be slow for 5K+ steps
3. **`time_range=all`** scans all historical data (unbounded)
4. **Multiple DB round-trips** (steps query → sessions query → aggregation query → titles query)

**Recommendations:**
1. **Add BoundedTTLCache** (2-5 min) keyed by `(user_id, time_range, start_date, end_date)` — same pattern as standing cache
2. **Limit `time_range=all`** to fetch a maximum of 2 years of data or add pagination to the accuracy trend
3. **Consider materialized views** or pre-computed daily aggregation tables for heatmap data at scale
4. **Consolidate the 4 queries into 2** using CTEs

### 2.3 `GET /learning/analytics/dashboard` (Legacy)

**File:** [`analytics_service.py#L767-L808`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/services/analytics_service.py#L767-L808)

**🔴 Double-Cost Issue:** This calls both `get_user_standing()` AND `get_user_performance()`, effectively doubling the query load. The standing result is cached, but performance is not.

**Recommendation:** If this endpoint is still used in production, cache its combined result or deprecate in favor of the split endpoints.

---

## 3. WebSocket Layer — Concurrency Analysis

### 3.1 Connection Manager

**File:** [`websocket.py#L45-L85`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/app/routers/websocket.py#L45-L85)

**🔴 Critical — Single-Process In-Memory Connection Store:**
```python
class ConnectionManager:
    def __init__(self):
        self.active_connections: dict[str, WebSocket] = {}
        self.active_tasks: dict[str, set[asyncio.Task]] = {}
```

**At 500 Concurrent Users:**
- Each WebSocket connection holds an open TCP socket + asyncio task references
- The `active_connections` dict grows to 500 entries (memory: ~negligible)
- The `active_tasks` dict can hold multiple background tasks per session (YouTube curator, quiz agent, academic researcher) = **up to 1,500-2,000 concurrent asyncio tasks**

**Issues:**
1. **Single-process limitation**: All 500 connections share one Python process. With `asyncio`, this works for I/O-bound work but CPU-bound work (JSON serialization, model_dump) blocks the event loop
2. **No horizontal scaling**: Cannot distribute WebSocket connections across multiple server instances without a pub/sub layer (Redis, NATS)
3. **Memory**: Each `SharedMemory` object cached in `_sessions` can be **50-500KB** (contains full `state_json` with explanations, quiz data, videos, etc.). At 500 concurrent sessions: **25-250MB** RAM for session cache alone

### 3.2 Session State Serialization

**File:** [`session_manager.py#L169-L274`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/services/session_manager.py#L169-L274)

**🟡 Per-Step DB Persist:**
```python
# Called after EVERY step completion
await SessionManager().update_session(memory)
```
This serializes the full `SharedMemory` to JSON (`model_dump`) and writes it to the `state_json` column on every step. For a 5-step session, that's 5 full-state writes.

**At 500 concurrent users completing steps simultaneously:**
- 500 concurrent `UPDATE sessions SET state_json = ...` queries
- Each `state_json` can be **50-500KB** of JSONB data
- Total write throughput: **25-250MB/s** of JSONB updates

**Recommendations:**
1. **Debounce session updates** — batch step progress writes instead of persisting after every step
2. **Separate hot path (step_progress) from cold path (state_json)** — only write state_json on session completion or disconnect
3. **Consider Redis** for hot session state, with periodic DB sync

### 3.3 Per-Chat Follow-Up DB Query

**File:** [`websocket.py#L480-L534`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/app/routers/websocket.py#L480-L534)

**🔴 Critical — Full User + Roles + Subscription Fetch Per Chat Message:**
```python
async with get_db_session() as db:
    res = await db.execute(
        select(User)
        .options(
            selectinload(User.roles).selectinload(Role.privileges),
            selectinload(User.subscription).selectinload(Subscription.tier_ref),
        )
        .where(User.id == memory.user_id)
    )
```
Every follow-up chat message triggers a **4-table eager-load query** (users → roles → privileges + subscriptions → tiers) just to check the follow-up limit. At 500 concurrent users chatting:
- **500+ DB queries per second** just for privilege checks
- Each query involves 2 `selectinload` operations = 3 SQL statements behind the scenes

**Recommendations:**
1. **Cache the resolved follow-up limit** in the `SharedMemory` object on session start
2. **Or cache per-user privilege/limit data** in BoundedTTLCache (1-min TTL)
3. The User model already has `lazy="selectin"` on roles — leverage the pre-loaded data from WebSocket auth instead of re-querying

---

## 4. Database Layer — Pool & Connection Analysis

### 4.1 Connection Pool Configuration

**File:** [`config.py#L135-L137`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/config.py#L135-L137)

```python
db_pool_size: int = 20
db_max_overflow: int = 30
db_pool_timeout: int = 30
```

**At 500 Concurrent Users:**
- Max connections = `pool_size + max_overflow` = **50 connections**
- FastAPI request handler (REST) + WebSocket handlers + background tasks all compete for connections
- Each WebSocket step processing uses **1-3 DB connections** (session fetch, step persist, gamification update)

**Capacity Estimation:**

| Consumer | Concurrent Connections |
|----------|:---:|
| REST API requests (~100 concurrent) | 10-20 |
| WebSocket step processing (~100 active) | 30-50 |
| WebSocket chat follow-ups (~50 active) | 15-25 |
| Background YouTube hydration tasks | 5-10 |
| **Total Peak Demand** | **60-105** |

**🔴 Pool Exhaustion Risk:** At peak, demand (60-105) exceeds capacity (50). Requests will queue at `pool_timeout=30s` and eventually fail.

**Recommendations:**
1. Increase `db_pool_size` to **30-40** and `db_max_overflow` to **50-60**
2. Ensure your PostgreSQL `max_connections` is set to at least **150** (default is 100)
3. Consider **PgBouncer** in transaction pooling mode (already compatible — `statement_cache_size=0` is set)
4. If using Supabase pooler, verify the connection limit on your plan

### 4.2 Session Factory Pattern

**File:** [`database.py#L200-L235`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/services/database.py#L200-L235)

**✅ Well-implemented:** Both `get_db_session()` (context manager) and `get_db()` (FastAPI dependency) properly handle commit/rollback with try/except. The `expire_on_commit=False` setting avoids unnecessary lazy-load queries after commit.

---

## 5. In-Memory Caching — Capacity Analysis

### 5.1 Session Cache

**File:** [`learning.py#L80-L83`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/app/routers/learning.py#L80-L83)

```python
_sessions: BoundedTTLCache[SharedMemory] = BoundedTTLCache(
    maxsize=5000, ttl_seconds=1800.0, sliding=True
)
```

**At 500 Concurrent Users:**
- 500 active sessions × ~100-500KB each = **50-250MB** RAM
- `maxsize=5000` is sufficient for 500 concurrent (10x headroom)
- Sliding TTL of 30 min keeps active sessions hot ✅

**🟡 Issue at 1 Lakh Users:**
- If many users have recently active sessions, LRU eviction will frequently flush entries, causing DB re-fetches
- Each DB re-fetch loads the full `state_json` JSONB column (expensive for large sessions)

### 5.2 Standing Cache

**File:** [`analytics_service.py#L40-L46`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/services/analytics_service.py#L40-L46)

```python
STANDING_CACHE_MAXSIZE = 10000
_standing_cache: BoundedTTLCache[LearnerStandingResponse] = BoundedTTLCache(
    maxsize=STANDING_CACHE_MAXSIZE, ttl_seconds=300.0, sliding=False
)
```

**✅ Well-sized:** 10K entries with 5-min TTL covers 10% of the user base at any time.

### 5.3 Cancelled Sessions Set

```python
_cancelled_session_ids: BoundedTTLSet = BoundedTTLSet(maxsize=5000, ttl_seconds=3600.0)
```

**✅ Adequate:** 5000 cancelled sessions with 1-hour TTL is sufficient.

### 5.4 Tier Cache

**File:** [`subscription_service.py#L44-L96`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/services/subscription_service.py#L44-L96)

**✅ Efficient:** Single in-memory dict with 5-min TTL. Tiers rarely change.

---

## 6. Database Indexing — Completeness Audit

### 6.1 Existing Indexes (All Good) ✅

| Table | Index | Purpose |
|-------|-------|---------|
| `users` | `ix_users_email_trgm` (GIN) | Fuzzy email search |
| `users` | `ix_users_fname_trgm` (GIN) | Fuzzy name search |
| `users` | `email` (UNIQUE B-tree) | Login lookup |
| `sessions` | `ix_sessions_user_created` | User session history |
| `sessions` | `ix_sessions_user_complete_updated` | Dashboard queries |
| `sessions` | `ix_sessions_topic_trgm` (GIN) | Topic search |
| `step_progress` | `ix_step_progress_session_status` | Step queries by status |
| `step_progress` | `ix_step_progress_session_step` (UNIQUE) | Upsert guard |
| `subscriptions` | `ix_subscriptions_tier_status` | Admin metrics GROUP BY |
| `feedbacks` | `ix_feedbacks_featured` (partial) | Public testimonials |
| `refresh_tokens` | `ix_refresh_token_user_active` | Token validation |
| `payment_transactions` | `ix_payment_txn_user_created` | Transaction history |

### 6.2 Missing Indexes for Target Scale ⚠️

| Table | Recommended Index | Reason |
|-------|-------------------|--------|
| `step_progress` | `(session_id, status, completed_at, xp_earned)` | Covering index for analytics standing CTE — avoids table lookups |
| `step_progress` | `completed_at` (B-tree) | Performance window filter uses `completed_at >= :start AND completed_at <= :end` without a direct index |
| `gamification` | `(session_id) INCLUDE (xp_earned)` | Covering index for XP SUM aggregation in standing query |
| `sessions` | `(user_id, learning_mode, is_complete)` | Analytics mode distribution filter |
| `session_usage_logs` | `(user_id, created_at)` | Already exists ✅ |
| `feedbacks` | `status` (B-tree) | Admin filtered listing |

---

## 7. Security Observations (Scalability-Adjacent)

### 7.1 JWT Secret Keys Hardcoded in Config Default

**File:** [`config.py#L150-L151`](file:///d:/Projects/Python%20Projects/EduTechAI/devzees-edutechai-server/config.py#L150-L151)

```python
jwt_secret_key: str = "D5rTsC2QeoxN3LRGPcFR6KJX5Z/SXw/J8JINJ2Kh35c="
jwt_refresh_secret_key: str = "R7kTsC2QeoxN3LRGPcFR6KJX5Z/SXw/J8JINJ2Kh35c="
```

**🔴 Critical Security Issue:** These are default values in the source code. If `.env` doesn't override them, all tokens are signed with known keys. At scale, this is a severe vulnerability.

**Recommendation:** Remove defaults and require `.env` to set them, or raise an error on startup if they match the defaults.

### 7.2 CORS Allow All Origins

```python
app.add_middleware(CORSMiddleware, allow_origins=["*"], ...)
```

**⚠️ Tighten for production** to specific frontend domains.

---

## 8. Concurrency & Throughput Projections

### 8.1 Request Throughput Model

| Endpoint | Avg Latency | At 500 Concurrent | Throughput |
|----------|:---:|:---:|:---:|
| `POST /learn` (session start) | 2-5s (LLM call) | 10-20 concurrent | 2-10 req/s |
| `GET /sessions` (list) | 10-30ms | 50 concurrent | 1,500-5,000 req/s |
| `GET /sessions/{id}` (state) | 5-20ms | 100 concurrent | 5,000-20,000 req/s |
| `POST /step/complete` | 20-50ms | 100 concurrent | 2,000-5,000 req/s |
| WebSocket step processing | 2-8s (LLM + agents) | 100 concurrent | 12-50 steps/s |
| `GET /analytics/standing` | 1-80ms (cached/uncached) | 50 concurrent | 625-50,000 req/s |
| `GET /analytics/performance` | 75-245ms | 50 concurrent | 200-700 req/s |
| `GET /admin/metrics` | 50-200ms | 5 concurrent | 25-100 req/s |

### 8.2 Bottleneck Identification

```mermaid
flowchart LR
    subgraph "🟢 No Issues"
        A["User Search<br/>(GIN indexes)"]
        B["Tier CRUD<br/>(small table)"]
        C["Session List<br/>(paginated)"]
    end
    subgraph "🟡 Moderate Risk"
        D["Standing API<br/>(cached, OK)"]
        E["DB Pool<br/>(50 max)"]
        F["Session Cache<br/>(250MB RAM)"]
    end
    subgraph "🔴 Critical Bottleneck"
        G["Performance API<br/>(uncached, 245ms)"]
        H["Admin Metrics<br/>(uncached, 200ms)"]
        I["WS Chat Auth<br/>(4-table JOIN/msg)"]
        J["state_json writes<br/>(500KB × 500 users)"]
        K["Single-process WS<br/>(no horizontal scale)"]
    end
```

---

## 9. Prioritized Recommendations

### P0 — Must Fix Before 1 Lakh Users

| # | Issue | Fix | Impact | Effort |
|---|-------|-----|:---:|:---:|
| 1 | **Performance API has no cache** | Add `BoundedTTLCache` keyed by `(user_id, time_range)` with 2-min TTL | 🔴→✅ | Low |
| 2 | **Admin metrics has no cache** | Add `BoundedTTLCache` with 5-min TTL for `AdminMetricsResponse` | 🔴→✅ | Low |
| 3 | **WS chat re-queries user privilege per message** | Cache resolved follow-up limit in `SharedMemory` on session creation | 🔴→✅ | Low |
| 4 | **DB pool too small** | Increase `pool_size=40`, `max_overflow=60`, verify PG `max_connections≥150` | 🔴→✅ | Low |
| 5 | **JWT secrets hardcoded** | Remove defaults, require `.env` override | 🔴→✅ | Low |
| 6 | **`state_json` written every step** | Write state_json only on session complete/disconnect; write step_progress immediately | ⚠️→✅ | Medium |

### P1 — Important for 500 Concurrent Users

| # | Issue | Fix | Impact | Effort |
|---|-------|-----|:---:|:---:|
| 7 | **Single-process WebSocket** | Deploy with Uvicorn `--workers 2-4` + sticky sessions (or add Redis pub/sub for WS fan-out) | ⚠️→✅ | Medium |
| 8 | **Admin metrics: 3 sequential queries** | Consolidate into single CTE or use `asyncio.gather()` | ⚠️→✅ | Low |
| 9 | **Missing covering indexes** | Add indexes from Section 6.2 | ⚠️→✅ | Low |
| 10 | **Feedback metrics full-table scan** | Cache feedback summary metrics with 2-min TTL | ⚠️→✅ | Low |
| 11 | **CORS allow all origins** | Restrict to production frontend domain(s) | ⚠️→✅ | Low |

### P2 — Recommended for Long-Term Scale

| # | Issue | Fix | Impact | Effort |
|---|-------|-----|:---:|:---:|
| 12 | **No Redis for session state** | Introduce Redis for hot session cache (replace in-memory `_sessions`) | ⚠️→✅ | High |
| 13 | **No rate limiting on APIs** | Add rate limiter middleware (e.g., `slowapi`) for public endpoints | — | Medium |
| 14 | **Performance API `time_range=all`** | Cap maximum lookback to 2 years or paginate accuracy trend | ⚠️→✅ | Low |
| 15 | **Pre-computed daily aggregation** | Create a materialized view or daily rollup table for heatmap/XP data | ⚠️→✅ | High |
| 16 | **Multi-node WebSocket** | Redis Pub/Sub or NATS for WS event fan-out across server instances | — | High |

---

## 10. Estimated Data Volume at Target Scale

| Table | Rows | Avg Row Size | Total Size |
|-------|:---:|:---:|:---:|
| `users` | 100,000 | ~500B | ~50MB |
| `sessions` | 100,000,000 | ~2KB (w/ state_json) | **~200GB** |
| `step_progress` | 500,000,000 | ~100B | **~50GB** |
| `gamification` | 100,000,000 | ~100B | ~10GB |
| `subscriptions` | 100,000 | ~300B | ~30MB |
| `feedbacks` | ~500,000 | ~500B | ~250MB |
| `user_trophies` | ~600,000 | ~80B | ~50MB |
| `refresh_tokens` | ~500,000 | ~200B | ~100MB |
| **Total Estimated** | | | **~260GB** |

> [!CAUTION]
> The `sessions.state_json` column dominates storage. At 1,000 sessions/user × 100K users, the JSONB blobs alone could reach **100-200GB**. Consider archiving completed session state_json to cold storage (S3) and keeping only metadata in PostgreSQL.

---

## 11. What's Already Well Done ✅

The codebase demonstrates strong engineering practices:

1. **Async-first architecture** — FastAPI + asyncpg + async SQLAlchemy throughout
2. **N+1 elimination** — `update_session()` uses bulk `SELECT` for step progress instead of per-step queries
3. **CTE consolidation** in analytics standing query (3 queries → 1 round-trip)
4. **Column projection** — analytics queries explicitly select needed columns, never loading `state_json` unnecessarily
5. **GIN trigram indexes** for fuzzy user search
6. **Bounded TTL/LRU caches** with configurable eviction (not unbounded dicts)
7. **Soft-delete pattern** (retired flag) with consistent filtering
8. **Privilege-based authorization** with hierarchical full-access bypass
9. **Connection pool tuning** with `pool_pre_ping`, `pool_recycle`, and PgBouncer compatibility
10. **Proper cascade deletes** using DB foreign keys
11. **WebSocket task lifecycle management** with cancellation on disconnect
12. **Decoupled YouTube hydration** — doesn't block step completion

---

## Conclusion

The EduTechAI server has a **solid async foundation** and many scalability patterns already in place. The **6 P0 fixes** (caching performance API, caching admin metrics, caching WS auth checks, increasing pool size, securing JWT defaults, and debouncing state_json writes) are all **low-to-medium effort** and would collectively push the system from handling ~20K users to comfortably serving **1 lakh users with 500 concurrent connections**.

The WebSocket single-process limitation and lack of Redis are the main barriers to **horizontal scaling** beyond a single server, but these are P1/P2 items that can be addressed as traffic grows.
