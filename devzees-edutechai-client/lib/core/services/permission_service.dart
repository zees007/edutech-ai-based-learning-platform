// EduTechAI — Privilege Code Constants & Permission Checker
//
// Single source of truth for all privilege codes used in the Flutter client.
// Replaces raw `privilegeCodes.contains('ET_...')` calls across the codebase
// with a strongly-typed, testable, super-admin-aware permission layer.
//
// Usage:
//   final perms = ref.watch(permissionProvider);
//   if (perms.canExportPdf) { /* show PDF button */ }
//   if (perms.has(PrivilegeCodes.etAccessDeepDiveMode)) { /* unlock deep dive */ }

import '../../data/models/auth/user_current_profile_response.dart';
import '../constants/app_config.dart';

// ─── Privilege Code Constants ───────────────────────────────────────
/// All EduTechAI privilege codes as compile-time constants.
/// Matches the codes seeded in `02_seed_privileges_and_roles.py`.
abstract class PrivilegeCodes {
  // Root
  static const etAll = 'ET_ALL';

  // Admin & System
  static const etFullAccessAdmin = 'ET_FULL_ACCESS_ADMIN';
  static const etViewAnalytics = 'ET_VIEW_ANALYTICS';
  static const etManageSystemSettings = 'ET_MANAGE_SYSTEM_SETTINGS';

  // User Management
  static const etFullAccessUser = 'ET_FULL_ACCESS_USER';
  static const etCreateUser = 'ET_CREATE_USER';
  static const etViewUser = 'ET_VIEW_USER';
  static const etEditUser = 'ET_EDIT_USER';
  static const etRetireUser = 'ET_RETIRE_USER';
  static const etAssignUserRole = 'ET_ASSIGN_USER_ROLE';
  static const etChangePassword = 'ET_CHANGE_PASSWORD';

  // Role & Privilege
  static const etFullAccessRole = 'ET_FULL_ACCESS_ROLE';
  static const etCreateRole = 'ET_CREATE_ROLE';
  static const etViewRole = 'ET_VIEW_ROLE';
  static const etEditRole = 'ET_EDIT_ROLE';
  static const etRetireRole = 'ET_RETIRE_ROLE';
  static const etViewPrivilege = 'ET_VIEW_PRIVILEGE';

  // Subscription
  static const etFullAccessSubscription = 'ET_FULL_ACCESS_SUBSCRIPTION';
  static const etViewSubscription = 'ET_VIEW_SUBSCRIPTION';
  static const etUpgradeSubscription = 'ET_UPGRADE_SUBSCRIPTION';
  static const etDowngradeSubscription = 'ET_DOWNGRADE_SUBSCRIPTION';
  static const etManageBilling = 'ET_MANAGE_BILLING';
  static const etManageTiers = 'ET_MANAGE_TIERS';

  // Learning
  static const etFullAccessLearning = 'ET_FULL_ACCESS_LEARNING';
  static const etStartLearningSession = 'ET_START_LEARNING_SESSION';
  static const etInteractLearningSession = 'ET_INTERACT_LEARNING_SESSION';
  static const etViewLearningHistory = 'ET_VIEW_LEARNING_HISTORY';
  static const etDashboard = 'ET_DASHBOARD';
  static const etManageKnowledgeBase = 'ET_MANAGE_KNOWLEDGE_BASE';
  static const etAccessVisualMode = 'ET_ACCESS_VISUAL_MODE';
  static const etAccessDeepDiveMode = 'ET_ACCESS_DEEP_DIVE_MODE';
  static const etRegenerateStep = 'ET_REGENERATE_STEP';
  static const etAccessAcademicSearch = 'ET_ACCESS_ACADEMIC_SEARCH';
  static const etReadAcademicPaper = 'ET_READ_ACADEMIC_PAPER';

  // Export
  static const etFullAccessExport = 'ET_FULL_ACCESS_EXPORT';
  static const etExportMarkdown = 'ET_EXPORT_MARKDOWN';
  static const etExportHtml = 'ET_EXPORT_HTML';
  static const etExportPdf = 'ET_EXPORT_PDF';

  // Quiz
  static const etFullAccessQuiz = 'ET_FULL_ACCESS_QUIZ';
  static const etGenerateQuiz = 'ET_GENERATE_QUIZ';
  static const etSubmitQuiz = 'ET_SUBMIT_QUIZ';
}

// ─── Permission Checker ─────────────────────────────────────────────
/// Immutable checker built from the user's `privilegeCodes` list and optional profile.
///
/// Every check automatically cascades through `ET_ALL` (super-admin bypass),
/// so widgets never need to manually check for super-admin status.
class PermissionChecker {
  final Set<String> _codes;
  final UserCurrentProfileResponse? _user;
  final int? _dynamicFollowUpLimit;
  final bool _hasQuotaInfo;

  PermissionChecker(
    List<String> privilegeCodes, [
    this._user,
    this._dynamicFollowUpLimit,
    this._hasQuotaInfo = false,
  ])  : _codes = Set<String>.from(privilegeCodes);

  /// Returns `true` if the user has the given privilege code, or is a super-admin.
  bool has(String code) => _codes.contains(PrivilegeCodes.etAll) || _codes.contains(code);

  // ─── Admin ─────────────────────────────────────────────────────
  bool get isSuperAdmin => _codes.contains(PrivilegeCodes.etAll);
  bool get isAdmin => has(PrivilegeCodes.etFullAccessAdmin);

  // ─── Tier & Membership Resolution ──────────────────────────────
  /// Effective billing / membership tier ('admin', 'ultra', 'pro', or 'free').
  ///
  /// **Display / billing purposes only.** Do NOT use this for feature gating —
  /// use [has] with a [PrivilegeCodes] constant instead.
  ///
  /// Priority:
  /// 1. Super-admin or 'admin' in assigned roles -> 'admin'.
  /// 2. Active subscription with status == 'active' -> tier from subscription ('ultra' or 'pro').
  /// 3. Assigned database roles fallback ('ultra' or 'pro').
  /// 4. Defaults to 'free'.
  String get effectiveTier {
    if (isSuperAdmin) return 'admin';
    if (_user == null) return 'free';

    final roles = _user.roles.map((r) => r.toLowerCase()).toList();
    if (roles.contains('admin')) return 'admin';

    final sub = _user.subscription;
    final bool isSubActive = sub != null && sub.status.toLowerCase() == 'active';
    if (isSubActive) {
      return sub.tier.toLowerCase();
    }

    if (roles.isNotEmpty) {
      final tierRoles = roles.where((r) => r != 'admin').toList();
      if (tierRoles.isNotEmpty) return tierRoles.first;
    }

    return 'free';
  }

  /// Whether the user is on an active premium tier (Pro, Ultra, or Admin).
  ///
  /// **For display / billing UI only** (e.g., upgrade-button labels, cancel-dialog
  /// text). Feature gating must use [has] with a [PrivilegeCodes] constant.
  bool get isPremium => effectiveTier != 'free';

  // ─── Account & User Management ──────────────────────────────────
  bool get canChangePassword => has(PrivilegeCodes.etChangePassword);
  bool get canEditUser => has(PrivilegeCodes.etEditUser);

  // ─── Learning Modes ────────────────────────────────────────────
  bool get canAccessVisualMode => has(PrivilegeCodes.etAccessVisualMode);
  bool get canAccessDeepDiveMode => has(PrivilegeCodes.etAccessDeepDiveMode);

  // ─── Learning Features ─────────────────────────────────────────
  bool get canAccessDashboard => has(PrivilegeCodes.etDashboard);
  bool get canRegenerateStep => has(PrivilegeCodes.etRegenerateStep);
  bool get canAccessAcademicSearch => has(PrivilegeCodes.etAccessAcademicSearch);
  bool get canReadAcademicPaper => has(PrivilegeCodes.etReadAcademicPaper);

  // ─── Export ────────────────────────────────────────────────────
  bool get canExportMarkdown => has(PrivilegeCodes.etExportMarkdown);
  bool get canExportHtml => has(PrivilegeCodes.etExportHtml);
  bool get canExportPdf => has(PrivilegeCodes.etExportPdf);

  // ─── Subscription ──────────────────────────────────────────────
  bool get canViewSubscription => has(PrivilegeCodes.etViewSubscription);
  bool get canUpgradeSubscription => has(PrivilegeCodes.etUpgradeSubscription);
  bool get canDowngradeSubscription => has(PrivilegeCodes.etDowngradeSubscription);
  bool get canManageTiers => has(PrivilegeCodes.etManageTiers) || has(PrivilegeCodes.etFullAccessSubscription);

  // ─── Follow-Up Limit ───────────────────────────────────────────
  /// Returns the maximum follow-up questions allowed per step for this user.
  /// Admin users get `null` (unlimited).
  /// If dynamic quota is loaded, uses the tier's [followUpLimit].
  /// Otherwise, falls back conservatively based on [effectiveTier].
  int? get followUpLimitPerStep {
    if (isSuperAdmin || isAdmin || effectiveTier == 'admin') {
      return null; // Unlimited
    }
    // Dynamic quota from backend SubscriptionTier — the authoritative source.
    if (_hasQuotaInfo) {
      return _dynamicFollowUpLimit; // null if unlimited, or integer limit
    }
    // Tier-aware fallback when quota hasn't loaded yet.
    switch (effectiveTier) {
      case 'ultra':
        return null;
      case 'pro':
        return AppConfig.proFollowUpLimit;
      default:
        return AppConfig.freeFollowUpLimit;
    }
  }

  /// Whether the user has reached their follow-up limit for a given step.
  bool isFollowUpLimitReached(int currentFollowUpCount) {
    final limit = followUpLimitPerStep;
    if (limit == null) return false; // Unlimited
    return currentFollowUpCount >= limit;
  }
}
