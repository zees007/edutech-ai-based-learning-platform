import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/core/theme/theme_palette.dart';
import '../../../widgets/center_toast.dart';

/// Reusable glassmorphic data table with theme-adaptive styling.
/// Supports column headers, sorting, horizontal scrolling with scrollbar,
/// page-size selection (default 25, 50, 75, 1000), and direct page jump.
class AdminDataTable extends StatefulWidget {
  final List<String> columns;
  final List<List<Widget>> rows;
  final List<double>? columnWidths;
  final double? minWidth;

  // Sorting
  final String? sortBy;
  final bool? isDesc;
  final void Function(String column)? onSort;

  // Pagination
  final int? currentPage;
  final int? totalPages;
  final int? totalItems;
  final int? pageSize;
  final List<int> pageSizeOptions;
  final void Function(int newPage)? onPageChanged;
  final ValueChanged<int>? onPageSizeChanged;

  const AdminDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.columnWidths,
    this.minWidth,
    this.sortBy,
    this.isDesc,
    this.onSort,
    this.currentPage,
    this.totalPages,
    this.totalItems,
    this.pageSize,
    this.pageSizeOptions = const [25, 50, 75, 1000],
    this.onPageChanged,
    this.onPageSizeChanged,
  });

  @override
  State<AdminDataTable> createState() => _AdminDataTableState();
}

class _AdminDataTableState extends State<AdminDataTable> {
  late final ScrollController _horizontalScrollController;
  late final TextEditingController _jumpController;
  String? _pageError;

  @override
  void initState() {
    super.initState();
    _horizontalScrollController = ScrollController();
    _jumpController = TextEditingController(
      text: widget.currentPage != null ? '${widget.currentPage! + 1}' : '1',
    );
  }

  @override
  void didUpdateWidget(covariant AdminDataTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentPage != oldWidget.currentPage &&
        widget.currentPage != null) {
      _jumpController.text = '${widget.currentPage! + 1}';
      _pageError = null;
    }
  }

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    _jumpController.dispose();
    super.dispose();
  }

  void _submitPageJump() {
    final totalPages = widget.totalPages ?? 1;
    if (widget.onPageChanged == null || totalPages <= 0) return;

    final raw = _jumpController.text.trim();
    final parsed = int.tryParse(raw);
    if (parsed == null || parsed < 1 || parsed > totalPages) {
      final msg = 'Page must be between 1 and $totalPages';
      setState(() => _pageError = msg);
      CenterToast.showWarning(
        context,
        'Please enter a valid page number between 1 and $totalPages.',
        title: 'Invalid Page Number',
      );
      return;
    }

    if (_pageError != null) {
      setState(() => _pageError = null);
    }
    widget.onPageChanged!(parsed - 1);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final headerAccent = AppColors.adaptiveBlueLight;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? colors.surface.withValues(alpha: 0.88)
            : colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.border,
          width: 1,
        ),
        boxShadow: isDark ? null : colors.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Column(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final double minTableWidth = widget.minWidth ??
                      (widget.columns.length * 110.0).clamp(600.0, 1000.0);
                  final bool needsScroll = constraints.maxWidth < minTableWidth;
                  final double tableWidth =
                      needsScroll ? minTableWidth : constraints.maxWidth;

                  Widget content = SizedBox(
                    width: tableWidth,
                    child: Column(
                      children: [
                        // Header Row
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceSubtle,
                            border: Border(
                              bottom: BorderSide(
                                color: colors.border,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            children: List.generate(widget.columns.length, (i) {
                              final colName = widget.columns[i];
                              final isSorted = widget.sortBy?.toLowerCase() ==
                                  colName.toLowerCase();

                              Widget headerContent = Text(
                                colName,
                                style: AppTextStyles.captionBold.copyWith(
                                  color: headerAccent,
                                  letterSpacing: 0.8,
                                ),
                                overflow: TextOverflow.ellipsis,
                              );

                              if (widget.onSort != null) {
                                headerContent = Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(child: headerContent),
                                    if (isSorted)
                                      Padding(
                                        padding: const EdgeInsets.only(left: 4.0),
                                        child: Icon(
                                          widget.isDesc == true
                                              ? Icons.arrow_downward
                                              : Icons.arrow_upward,
                                          size: 14,
                                          color: headerAccent,
                                        ),
                                      ),
                                  ],
                                );

                                headerContent = MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  opaque: true,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => widget.onSort!(colName),
                                    child: headerContent,
                                  ),
                                );
                              }

                              return Expanded(
                                flex: widget.columnWidths != null
                                    ? (widget.columnWidths![i] * 10).round()
                                    : 1,
                                child: headerContent,
                              );
                            }),
                          ),
                        ),
                        // Data Rows
                        if (widget.rows.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(32),
                            child: Text(
                              'No data available',
                              style: AppTextStyles.body2.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          )
                        else
                          ...List.generate(widget.rows.length, (rowIdx) {
                            return _DataRow(
                              cells: widget.rows[rowIdx],
                              isEven: rowIdx % 2 == 0,
                              columnWidths: widget.columnWidths,
                            );
                          }),
                      ],
                    ),
                  );

                  if (needsScroll) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 16,
                            top: 10,
                            bottom: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.swipe_rounded,
                                size: 13,
                                color: colors.textSecondary.withValues(alpha: 0.8),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'Swipe horizontally for all columns',
                                  style: AppTextStyles.caption.copyWith(
                                    color: colors.textSecondary.withValues(alpha: 0.8),
                                    fontSize: 11,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Scrollbar(
                          controller: _horizontalScrollController,
                          thumbVisibility: false,
                          child: SingleChildScrollView(
                            controller: _horizontalScrollController,
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: content,
                          ),
                        ),
                      ],
                    );
                  }
                  return content;
                },
              ),

              // Pagination Footer
              if (widget.onPageChanged != null &&
                  widget.currentPage != null &&
                  widget.totalPages != null &&
                  (widget.totalPages! > 1 || widget.onPageSizeChanged != null))
                _buildPaginationFooter(colors, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaginationFooter(AppThemeColors colors, bool isDark) {
    final currentPage = widget.currentPage ?? 0;
    final totalPages = (widget.totalPages ?? 1).clamp(1, 999999);
    final pageSize = widget.pageSize ?? 25;
    final options = <int>{...widget.pageSizeOptions, pageSize}.toList()..sort();

    final int? totalItems = widget.totalItems;
    final int startIdx = (totalItems == null || totalItems == 0)
        ? 0
        : (currentPage * pageSize) + 1;
    final int endIdx = (totalItems == null || totalItems == 0)
        ? 0
        : ((currentPage * pageSize) + widget.rows.length).clamp(0, totalItems);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle.withValues(alpha: isDark ? 0.3 : 0.45),
        border: Border(
          top: BorderSide(
            color: colors.border.withValues(alpha: 0.7),
            width: 1,
          ),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          // Left: Page Size Selector + Record Summary
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              if (widget.onPageSizeChanged != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Rows:',
                      style: AppTextStyles.caption.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: colors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: pageSize,
                          isDense: true,
                          dropdownColor: colors.popoverBackground,
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 16,
                            color: colors.textSecondary,
                          ),
                          style: AppTextStyles.caption.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          items: options.map((opt) {
                            return DropdownMenuItem<int>(
                              value: opt,
                              child: Text('$opt'),
                            );
                          }).toList(),
                          onChanged: (newSize) {
                            if (newSize != null && newSize != pageSize) {
                              widget.onPageSizeChanged!(newSize);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              if (totalItems != null)
                Text(
                  totalItems == 0
                      ? '0 results'
                      : 'Showing $startIdx–$endIdx of $totalItems',
                  style: AppTextStyles.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                )
              else
                Text(
                  'Page ${currentPage + 1} of $totalPages',
                  style: AppTextStyles.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
            ],
          ),

          // Right: Prev/Next + Direct Page Jump
          if (totalPages > 1)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    // Previous Page
                    _PageNavButton(
                      tooltip: 'Previous page',
                      enabled: currentPage > 0,
                      onTap: () => widget.onPageChanged!(currentPage - 1),
                      child: const Icon(Icons.chevron_left_rounded, size: 18),
                    ),

                    // Direct Page Jump
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Page',
                          style: AppTextStyles.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 56,
                          height: 32,
                          child: TextField(
                            controller: _jumpController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: (_) {
                              if (_pageError != null) {
                                setState(() => _pageError = null);
                              }
                            },
                            onSubmitted: (_) => _submitPageJump(),
                            style: AppTextStyles.caption.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 7,
                              ),
                              filled: true,
                              fillColor: colors.surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: _pageError != null
                                      ? AppColors.rose
                                      : colors.border,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: _pageError != null
                                      ? AppColors.rose
                                      : colors.border,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: _pageError != null
                                      ? AppColors.rose
                                      : AppColors.primary,
                                  width: 1.4,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'of $totalPages',
                          style: AppTextStyles.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _submitPageJump,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            height: 32,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              'Go',
                              style: AppTextStyles.captionBold.copyWith(
                                color: AppColors.adaptiveBlueLight,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Next Page
                    _PageNavButton(
                      tooltip: 'Next page',
                      enabled: currentPage < totalPages - 1,
                      onTap: () => widget.onPageChanged!(currentPage + 1),
                      child: const Icon(Icons.chevron_right_rounded, size: 18),
                    ),
                  ],
                ),
                if (_pageError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _pageError!,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.rose,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _PageNavButton extends StatelessWidget {
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;
  final Widget child;

  const _PageNavButton({
    required this.tooltip,
    required this.enabled,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: enabled
                  ? colors.border
                  : colors.border.withValues(alpha: 0.45),
            ),
          ),
          child: IconTheme(
            data: IconThemeData(
              color: enabled
                  ? colors.textPrimary
                  : colors.textSecondary.withValues(alpha: 0.45),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _DataRow extends StatefulWidget {
  final List<Widget> cells;
  final bool isEven;
  final List<double>? columnWidths;

  const _DataRow({
    required this.cells,
    required this.isEven,
    this.columnWidths,
  });

  @override
  State<_DataRow> createState() => _DataRowState();
}

class _DataRowState extends State<_DataRow> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _isHovered
              ? AppColors.primary.withValues(alpha: isDark ? 0.08 : 0.05)
              : widget.isEven
                  ? Colors.transparent
                  : colors.surfaceSubtle.withValues(alpha: isDark ? 0.35 : 0.55),
          border: Border(
            bottom: BorderSide(
              color: colors.border.withValues(alpha: 0.7),
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: List.generate(widget.cells.length, (i) {
            return Expanded(
              flex: widget.columnWidths != null
                  ? (widget.columnWidths![i] * 10).round()
                  : 1,
              child: Align(
                alignment: Alignment.centerLeft,
                child: widget.cells[i],
              ),
            );
          }),
        ),
      ),
    );
  }
}
