import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/theme_palette.dart';

/// Shared date-range filter dropdown with custom range picker (max 730 days).
///
/// Used by both the learner [DashboardHeader] and the admin [UserAnalyticsDialog]
/// so admins experience the exact same filter UX when inspecting a learner.
class DateRangeFilterDropdown extends StatefulWidget {
  final String activeRange;
  final DateTime? customStart;
  final DateTime? customEnd;
  final bool isMobile;
  final bool fullWidth;
  final String pickerHelpText;
  final ValueChanged<String> onRangeChanged;
  final FutureOr<void> Function(DateTime start, DateTime end)
      onCustomRangeSelected;
  final VoidCallback? onResetCustomRange;

  const DateRangeFilterDropdown({
    super.key,
    required this.activeRange,
    this.customStart,
    this.customEnd,
    this.isMobile = false,
    this.fullWidth = false,
    this.pickerHelpText = 'Select Learning Analytics Range (Max 2 Years)',
    required this.onRangeChanged,
    required this.onCustomRangeSelected,
    this.onResetCustomRange,
  });

  @override
  State<DateRangeFilterDropdown> createState() =>
      _DateRangeFilterDropdownState();
}

class _DateRangeFilterDropdownState extends State<DateRangeFilterDropdown> {
  final GlobalKey _dropdownKey = GlobalKey();
  bool _isHovered = false;

  String get _displayLabel {
    if (widget.activeRange == 'custom' &&
        widget.customStart != null &&
        widget.customEnd != null) {
      if (widget.isMobile) {
        return '${_formatShortMonthDay(widget.customStart!)} – ${_formatShortMonthDay(widget.customEnd!)}';
      }
      return '${_formatFullMonthDay(widget.customStart!)} – ${_formatFullMonthDay(widget.customEnd!)}';
    }

    switch (widget.activeRange) {
      case '7d':
        return 'Last 7 Days';
      case '90d':
        return 'Last 90 Days';
      case '1y':
        return 'Last 1 Year';
      case 'all':
        return 'All Time';
      case 'custom':
        return 'Custom Range';
      case '30d':
      default:
        return 'Last 30 Days';
    }
  }

  String _formatShortMonthDay(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$m/$day';
  }

  String _formatFullMonthDay(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final m = months[d.month - 1];
    return '$m ${d.day}, ${d.year}';
  }

  Future<void> _selectCustomDateRange() async {
    if (!mounted) return;
    final now = DateTime.now();
    final twoYearsAgo = now.subtract(const Duration(days: 730));

    final picked = await showDateRangePicker(
      context: context,
      firstDate: twoYearsAgo,
      lastDate: now,
      initialDateRange: DateTimeRange(
        start: widget.customStart ?? now.subtract(const Duration(days: 30)),
        end: widget.customEnd ?? now,
      ),
      helpText: widget.pickerHelpText,
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? const ColorScheme.dark(
                    primary: AppColors.primary,
                    onPrimary: Colors.white,
                    surface: Color(0xFF1E293B),
                    onSurface: Colors.white,
                  )
                : const ColorScheme.light(
                    primary: AppColors.primary,
                    onPrimary: Colors.white,
                    surface: Colors.white,
                    onSurface: Color(0xFF0F172A),
                  ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked == null || !mounted) return;

    final daysDiff = picked.end.difference(picked.start).inDays;
    if (daysDiff > 730) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Date range cannot exceed 2 years (730 days). Please select a narrower period.',
          ),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    await widget.onCustomRangeSelected(picked.start, picked.end);
  }

  void _showFilterDialog(BuildContext context, bool isDark) {
    final RenderBox? renderBox =
        _dropdownKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    showMenu<String>(
      context: context,
      color: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide.none,
      ),
      position: RelativeRect.fromLTRB(
        offset.dx,
        offset.dy + size.height + 4,
        MediaQuery.of(context).size.width - offset.dx - size.width,
        0,
      ),
      items: [
        PopupMenuItem<String>(
          enabled: false,
          padding: EdgeInsets.zero,
          child: IconTheme(
            data: const IconThemeData(opacity: 1.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  width: 175,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: context.appColors.popoverBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: context.appColors.border,
                      width: 1.0,
                    ),
                    boxShadow: isDark
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ]
                        : const [
                            BoxShadow(
                              color: Color(0x18000000),
                              blurRadius: 20,
                              offset: Offset(0, 8),
                              spreadRadius: 0,
                            ),
                            BoxShadow(
                              color: Color(0x0A000000),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                              spreadRadius: 0,
                            ),
                          ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildDialogItem(context, '7d', 'Last 7 Days', isDark),
                      _buildDialogItem(context, '30d', 'Last 30 Days', isDark),
                      _buildDialogItem(context, '90d', 'Last 90 Days', isDark),
                      _buildDialogItem(context, '1y', 'Last 1 Year', isDark),
                      _buildDialogItem(context, 'all', 'All Time', isDark),
                      _buildDialogItem(
                        context,
                        'custom',
                        'Custom Range...',
                        isDark,
                        onTapOverride: _selectCustomDateRange,
                      ),
                      if (widget.activeRange == 'custom')
                        _buildDialogItem(
                          context,
                          'reset',
                          'Reset to 30 Days',
                          isDark,
                          onTapOverride: () {
                            if (widget.onResetCustomRange != null) {
                              widget.onResetCustomRange!();
                            } else {
                              widget.onRangeChanged('30d');
                            }
                          },
                          isDestructive: true,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDialogItem(
    BuildContext context,
    String value,
    String label,
    bool isDark, {
    VoidCallback? onTapOverride,
    bool isDestructive = false,
  }) {
    final isSelected = value == widget.activeRange;
    bool isItemHovered = false;
    const primaryAccent = AppColors.primary;

    return StatefulBuilder(
      builder: (context, setItemState) {
        final Color bg = isSelected
            ? primaryAccent.withValues(alpha: isDark ? 0.20 : 0.12)
            : (isItemHovered
                  ? (isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : primaryAccent.withValues(alpha: 0.08))
                  : Colors.transparent);

        final Color targetTextColor = isDestructive
            ? const Color(0xFFEF4444)
            : (isSelected
                  ? primaryAccent
                  : (isItemHovered
                        ? (isDark ? context.appColors.textPrimary : primaryAccent)
                        : (isDark
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFF334155))));

        return MouseRegion(
          onEnter: (_) => setItemState(() => isItemHovered = true),
          onExit: (_) => setItemState(() => isItemHovered = false),
          child: InkWell(
            onTap: () {
              Navigator.of(context).pop();
              if (onTapOverride != null) {
                onTapOverride();
              } else {
                widget.onRangeChanged(value);
              }
            },
            borderRadius: BorderRadius.circular(8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 150),
                      curve: Curves.easeOut,
                      style: AppTextStyles.label.copyWith(
                        color: targetTextColor,
                        fontWeight: (isSelected || isItemHovered)
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(
                      Icons.check_rounded,
                      color: primaryAccent,
                      size: 16,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    const primaryBlue = AppColors.primary;

    final Color borderColor = _isHovered
        ? primaryBlue
        : primaryBlue.withValues(alpha: 0.60);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        key: _dropdownKey,
        onTap: () => _showFilterDialog(context, isDark),
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: _isHovered
                ? primaryBlue.withValues(alpha: 0.16)
                : primaryBlue.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor, width: 1.0),
            boxShadow: [
              if (_isHovered)
                BoxShadow(
                  color: primaryBlue.withValues(alpha: 0.30),
                  blurRadius: 8,
                  spreadRadius: 0.5,
                  offset: const Offset(0, 1),
                ),
            ],
          ),
          child: Row(
            mainAxisSize: widget.fullWidth
                ? MainAxisSize.max
                : MainAxisSize.min,
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: primaryBlue.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Center(
                  child: Icon(
                    Icons.calendar_today_rounded,
                    size: 10.5,
                    color: primaryBlue,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                fit: widget.fullWidth ? FlexFit.tight : FlexFit.loose,
                child: Text(
                  _displayLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.subtitle2.copyWith(
                    color: context.appColors.textPrimary,
                    fontSize: widget.isMobile ? 11.0 : 12.0,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 14,
                color: isDark
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF64748B),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
