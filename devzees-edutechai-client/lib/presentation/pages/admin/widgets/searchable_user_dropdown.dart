import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_palette.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../data/models/admin/paginated_user_response.dart';
import '../../../../data/models/admin/user_response.dart';
import 'tier_badge.dart';

/// Searchable user dropdown component for Admin management.
/// Displays an interactive trigger field with current user details,
/// and opens a paginated (25 per page) searchable popover overlay.
class SearchableUserDropdown extends StatefulWidget {
  final List<AdminUserResponse> users;
  final AdminUserResponse? selectedUser;
  final ValueChanged<AdminUserResponse?> onUserSelected;
  final String hintText;
  final Future<List<AdminUserResponse>> Function(String query)? onSearchRemote;
  final Future<PaginatedUserResponse> Function(String query, int page, int size)?
      onLoadPage;
  final int? initialTotalUsers;
  final int pageSize;
  final bool isEnabled;

  const SearchableUserDropdown({
    super.key,
    required this.users,
    required this.selectedUser,
    required this.onUserSelected,
    this.hintText = 'Search and select a user to manage roles...',
    this.onSearchRemote,
    this.onLoadPage,
    this.initialTotalUsers,
    this.pageSize = 25,
    this.isEnabled = true,
  });

  @override
  State<SearchableUserDropdown> createState() => _SearchableUserDropdownState();
}

class _SearchableUserDropdownState extends State<SearchableUserDropdown> {
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _triggerKey = GlobalKey();
  final Object _tapRegionGroupId = Object();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _listScrollController = ScrollController();

  List<AdminUserResponse> _filteredUsers = [];
  bool _isRemoteSearching = false;
  bool _isLoadingMore = false;
  int _currentPage = 0;
  int? _remoteTotal;
  int _requestToken = 0;
  Timer? _debounceTimer;

  // Callback to trigger re-renders inside the overlay's StatefulBuilder
  void Function(void Function())? _overlaySetState;

  bool get _hasMore =>
      widget.onLoadPage != null &&
      _remoteTotal != null &&
      _filteredUsers.length < _remoteTotal!;

  @override
  void initState() {
    super.initState();
    _filteredUsers = widget.users.take(widget.pageSize).toList();
    _remoteTotal = widget.initialTotalUsers;
    _listScrollController.addListener(_onListScroll);
  }

  @override
  void didUpdateWidget(covariant SearchableUserDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.users != oldWidget.users ||
            widget.initialTotalUsers != oldWidget.initialTotalUsers) &&
        _searchController.text.trim().isEmpty &&
        !_isOpen) {
      _filteredUsers = widget.users.take(widget.pageSize).toList();
      _remoteTotal = widget.initialTotalUsers;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _listScrollController.removeListener(_onListScroll);
    _listScrollController.dispose();
    _removeOverlay();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onListScroll() {
    if (!_listScrollController.hasClients) return;
    if (!_hasMore || _isLoadingMore || _isRemoteSearching) return;
    final pos = _listScrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 48) {
      _loadNextPage();
    }
  }

  Future<void> _fetchRemotePage({
    required String query,
    required int page,
    required bool append,
  }) async {
    final loader = widget.onLoadPage;
    if (loader == null) return;

    final token = _requestToken;
    if (append) {
      _isLoadingMore = true;
    } else {
      _isRemoteSearching = true;
    }
    _refreshUi();

    try {
      final result = await loader(query, page, widget.pageSize);
      if (!mounted || token != _requestToken) return;

      if (append) {
        final existingIds = _filteredUsers.map((u) => u.id).toSet();
        for (final item in result.items) {
          if (existingIds.add(item.id)) {
            _filteredUsers.add(item);
          }
        }
      } else {
        _filteredUsers = List<AdminUserResponse>.from(result.items);
      }
      _currentPage = result.page;
      _remoteTotal = result.total;
    } catch (_) {
      // Fall back to local results on error
    } finally {
      if (mounted && token == _requestToken) {
        _isLoadingMore = false;
        _isRemoteSearching = false;
        _refreshUi();
      }
    }
  }

  void _loadNextPage() {
    if (!_hasMore || _isLoadingMore || _isRemoteSearching) return;
    _fetchRemotePage(
      query: _searchController.text.trim(),
      page: _currentPage + 1,
      append: true,
    );
  }

  void _refreshUi() {
    _overlaySetState?.call(() {});
    if (mounted) setState(() {});
  }

  void _toggleDropdown() {
    if (!widget.isEnabled) return;
    if (_isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    if (_isOpen) return;
    _requestToken++;
    _filteredUsers = widget.users.take(widget.pageSize).toList();
    _currentPage = 0;
    _remoteTotal = widget.initialTotalUsers;
    _isLoadingMore = false;
    _searchController.clear();
    _isOpen = true;

    final overlay = Overlay.of(context);
    final renderBox = _triggerKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final triggerSize = renderBox.size;
    final triggerOffset = renderBox.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.of(context).size.height;
    final spaceBelow = screenHeight - (triggerOffset.dy + triggerSize.height);
    final openUpwards = spaceBelow < 320 && triggerOffset.dy > 320;

    _overlayEntry = OverlayEntry(
      builder: (ctx) {
        return Stack(
          children: [
            // Positioned popover attached to trigger (single search box lives in trigger)
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: openUpwards ? Alignment.topLeft : Alignment.bottomLeft,
              followerAnchor: openUpwards ? Alignment.bottomLeft : Alignment.topLeft,
              offset: Offset(0, openUpwards ? -6 : 6),
              child: TapRegion(
                groupId: _tapRegionGroupId,
                onTapOutside: (_) => _closeDropdown(),
                child: Material(
                  color: Colors.transparent,
                  child: StatefulBuilder(
                    builder: (context, setOverlayState) {
                      _overlaySetState = setOverlayState;
                      final colors = context.appColors;
                      final accent = AppColors.primary;
                      final showLoadMoreFooter = _hasMore || _isLoadingMore;
                      final totalDisplay = _remoteTotal;

                      return Container(
                        width: triggerSize.width,
                        constraints: const BoxConstraints(
                          maxHeight: 300,
                          minHeight: 80,
                        ),
                        decoration: BoxDecoration(
                          color: colors.popoverBackground,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.45),
                            width: 1.5,
                          ),
                          boxShadow: colors.cardShadow,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(13),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (totalDisplay != null && _filteredUsers.isNotEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surfaceSubtle.withValues(
                                      alpha: 0.65,
                                    ),
                                    border: Border(
                                      bottom: BorderSide(
                                        color: colors.border.withValues(
                                          alpha: 0.4,
                                        ),
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Showing ${_filteredUsers.length} of $totalDisplay users',
                                          style: AppTextStyles.caption.copyWith(
                                            color: colors.textSecondary,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      if (_hasMore)
                                        Text(
                                          'Scroll for next ${widget.pageSize}',
                                          style: AppTextStyles.caption.copyWith(
                                            color: AppColors.adaptiveBlueLight,
                                            fontSize: 11,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              Flexible(
                                child: _filteredUsers.isEmpty
                                    ? Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 28,
                                          horizontal: 16,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.person_search_outlined,
                                              size: 32,
                                              color: colors.textSecondary
                                                  .withValues(alpha: 0.5),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              _searchController.text.isNotEmpty
                                                  ? 'No users match "${_searchController.text.trim()}"'
                                                  : 'No users found',
                                              style: AppTextStyles.body2.copyWith(
                                                color: colors.textSecondary,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Try searching by first name, last name, or email',
                                              style: AppTextStyles.caption.copyWith(
                                                color: colors.textSecondary,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
                                      )
                                    : ListView.separated(
                                        controller: _listScrollController,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 6,
                                        ),
                                        shrinkWrap: true,
                                        itemCount: _filteredUsers.length +
                                            (showLoadMoreFooter ? 1 : 0),
                                        separatorBuilder: (context, index) =>
                                            Divider(
                                          height: 1,
                                          thickness: 1,
                                          color: colors.border.withValues(
                                            alpha: 0.3,
                                          ),
                                        ),
                                        itemBuilder: (context, index) {
                                          if (index >= _filteredUsers.length) {
                                            return InkWell(
                                              onTap: _isLoadingMore
                                                  ? null
                                                  : _loadNextPage,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 12,
                                                  horizontal: 14,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    if (_isLoadingMore) ...[
                                                      SizedBox(
                                                        width: 14,
                                                        height: 14,
                                                        child:
                                                            CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          color: accent,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        'Loading next ${widget.pageSize} users...',
                                                        style: AppTextStyles
                                                            .caption
                                                            .copyWith(
                                                          color: colors
                                                              .textSecondary,
                                                        ),
                                                      ),
                                                    ] else ...[
                                                      Icon(
                                                        Icons
                                                            .expand_more_rounded,
                                                        size: 16,
                                                        color: AppColors
                                                            .adaptiveBlueLight,
                                                      ),
                                                      const SizedBox(width: 6),
                                                      Text(
                                                        'Load next ${widget.pageSize} users',
                                                        style: AppTextStyles
                                                            .captionBold
                                                            .copyWith(
                                                          color: AppColors
                                                              .adaptiveBlueLight,
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            );
                                          }

                                          final user = _filteredUsers[index];
                                          final isSelected =
                                              widget.selectedUser?.id == user.id;

                                          return _UserTile(
                                            user: user,
                                            isSelected: isSelected,
                                            onTap: () {
                                              _closeDropdown();
                                              widget.onUserSelected(user);
                                            },
                                          );
                                        },
                                      ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    overlay.insert(_overlayEntry!);
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isOpen) {
        _searchFocusNode.requestFocus();
      }
    });

    if (widget.onLoadPage != null) {
      _fetchRemotePage(query: '', page: 0, append: false);
    }
  }

  void _onSearchQueryChanged(String text) {
    final trimmed = text.trim();
    final query = trimmed.toLowerCase();
    _requestToken++;
    _debounceTimer?.cancel();

    // Instant local filtering while remote search debounces
    if (query.isEmpty) {
      _filteredUsers = widget.users.take(widget.pageSize).toList();
      _remoteTotal = widget.initialTotalUsers;
    } else {
      _filteredUsers = widget.users.where((u) {
        final fullName = '${u.firstName} ${u.lastName}'.toLowerCase();
        final email = u.email.toLowerCase();
        final mobile = u.mobile?.toLowerCase() ?? '';
        return fullName.contains(query) ||
            email.contains(query) ||
            mobile.contains(query);
      }).toList();
      if (widget.onLoadPage != null) {
        _remoteTotal = null;
      }
    }
    _currentPage = 0;
    _refreshUi();

    if (widget.onLoadPage != null) {
      _debounceTimer = Timer(const Duration(milliseconds: 300), () {
        if (!mounted) return;
        _fetchRemotePage(query: trimmed, page: 0, append: false);
      });
      return;
    }

    // Legacy remote query callback if provided without onLoadPage
    if (widget.onSearchRemote != null && query.isNotEmpty) {
      _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
        final token = _requestToken;
        if (!mounted) return;
        setState(() => _isRemoteSearching = true);
        try {
          final remoteResults = await widget.onSearchRemote!(query);
          if (!mounted || token != _requestToken) return;
          final existingIds = _filteredUsers.map((u) => u.id).toSet();
          for (final r in remoteResults) {
            if (!existingIds.contains(r.id)) {
              _filteredUsers.add(r);
              existingIds.add(r.id);
            }
          }
          _overlaySetState?.call(() {});
        } catch (_) {
          // Keep local results
        } finally {
          if (mounted && token == _requestToken) {
            setState(() => _isRemoteSearching = false);
          }
        }
      });
    }
  }

  void _closeDropdown() {
    _removeOverlay();
    _searchController.clear();
    if (mounted) {
      setState(() {
        _isOpen = false;
      });
    }
  }

  void _removeOverlay() {
    _overlaySetState = null;
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final accent = AppColors.primary;
    final user = widget.selectedUser;
    final showSearchInput = user == null || _isOpen;

    return TapRegion(
      groupId: _tapRegionGroupId,
      child: CompositedTransformTarget(
        link: _layerLink,
        child: MouseRegion(
          cursor: widget.isEnabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          child: GestureDetector(
            key: _triggerKey,
            onTap: showSearchInput ? _openDropdown : _toggleDropdown,
            child: Container(
              constraints: const BoxConstraints(minHeight: 50),
              padding: EdgeInsets.symmetric(
                horizontal: showSearchInput ? 12 : 14,
                vertical: showSearchInput ? 4 : 8,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isOpen ? accent : colors.border,
                  width: _isOpen ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  if (showSearchInput) ...[
                    Icon(
                      Icons.person_search_outlined,
                      color: _isOpen ? accent : colors.textSecondary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        enabled: widget.isEnabled,
                        style: AppTextStyles.body2.copyWith(
                          color: colors.textPrimary,
                        ),
                        onTap: _openDropdown,
                        onChanged: (text) {
                          if (!_isOpen) {
                            _openDropdown();
                          }
                          _onSearchQueryChanged(text);
                        },
                        decoration: InputDecoration(
                          isDense: true,
                          filled: false,
                          hintText: user != null
                              ? '${user.firstName} ${user.lastName} (${user.email}) — type to switch...'
                              : widget.hintText,
                          hintStyle: AppTextStyles.body2.copyWith(
                            color: colors.textSecondary,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    if (_isRemoteSearching)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: accent,
                          ),
                        ),
                      )
                    else if (_searchController.text.isNotEmpty)
                      IconButton(
                        icon: Icon(
                          Icons.clear_rounded,
                          size: 16,
                          color: colors.textSecondary,
                        ),
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          _onSearchQueryChanged('');
                        },
                      ),
                  ] else ...[
                    // User Initials Avatar
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: accent.withValues(alpha: 0.2),
                      child: Text(
                        _getInitials(user),
                        style: AppTextStyles.captionBold.copyWith(
                          color: accent,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Name and Email
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '${user.firstName} ${user.lastName}',
                                  style: AppTextStyles.body2.copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (user.roles.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    user.roles
                                        .where((r) => !r.retired)
                                        .map((r) => r.name)
                                        .join(', '),
                                    style: AppTextStyles.caption.copyWith(
                                      color: accent,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            user.email,
                            style: AppTextStyles.caption.copyWith(
                              color: colors.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    // Clear Button
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      color: colors.textSecondary,
                      hoverColor: AppColors.rose.withValues(alpha: 0.2),
                      tooltip: 'Deselect user',
                      onPressed: () {
                        widget.onUserSelected(null);
                      },
                    ),
                  ],
                  const SizedBox(width: 4),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                    icon: AnimatedRotation(
                      turns: _isOpen ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.arrow_drop_down,
                        color: _isOpen ? accent : colors.textSecondary,
                        size: 24,
                      ),
                    ),
                    onPressed: _toggleDropdown,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getInitials(AdminUserResponse user) {
    final first = user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : '';
    final last = user.lastName.isNotEmpty ? user.lastName[0].toUpperCase() : '';
    if (first.isEmpty && last.isEmpty) return 'U';
    return '$first$last';
  }
}

class _UserTile extends StatefulWidget {
  final AdminUserResponse user;
  final bool isSelected;
  final VoidCallback onTap;

  const _UserTile({
    required this.user,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_UserTile> createState() => _UserTileState();
}

class _UserTileState extends State<_UserTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
    final rolesStr = u.roles.where((r) => !r.retired).map((r) => r.name).join(', ');

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? AppColors.primary.withValues(alpha: 0.14)
                : _isHovered
                    ? AppColors.primary.withValues(alpha: 0.05)
                    : Colors.transparent,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: widget.isSelected
                    ? AppColors.primary
                    : AppColors.primary.withValues(alpha: 0.16),
                child: Text(
                  '${u.firstName.isNotEmpty ? u.firstName[0].toUpperCase() : ''}${u.lastName.isNotEmpty ? u.lastName[0].toUpperCase() : ''}',
                  style: AppTextStyles.captionBold.copyWith(
                    color: widget.isSelected ? Colors.white : AppColors.adaptiveBlueLight,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${u.firstName} ${u.lastName}',
                            style: AppTextStyles.body2.copyWith(
                              color: widget.isSelected
                                  ? AppColors.adaptiveBlueLight
                                  : context.appColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        TierBadge(tier: u.subscription?.tier ?? 'free'),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      u.email,
                      style: AppTextStyles.caption.copyWith(
                        color: context.appColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (rolesStr.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Roles: $rolesStr',
                        style: AppTextStyles.caption.copyWith(
                          color: context.appColors.textSecondary,
                          fontSize: 11,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.isSelected)
                const Icon(
                  Icons.check_circle,
                  color: AppColors.primary,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
