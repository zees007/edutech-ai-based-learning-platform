import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/presentation/widgets/glass_card.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';
import 'package:devzees_edutechai_client/presentation/widgets/interactive_3d_card.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';

class WorkspacePreviewSection extends StatefulWidget {
  const WorkspacePreviewSection({super.key});

  @override
  State<WorkspacePreviewSection> createState() =>
      _WorkspacePreviewSectionState();
}

class _WorkspacePreviewSectionState extends State<WorkspacePreviewSection> {
  int _activeContextTab =
      0; // 0: Video Clip, 1: Academic Paper, 2: Formative Quiz
  int? _selectedQuizAnswer;
  bool _quizSubmitted = false;
  bool _showFollowUpAnswer = false;

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);

    return Column(
      children: [
        // Section Header Badge
        const SectionBadgePill(label: 'LIVE WORKSPACE PREVIEW'),
        const SizedBox(height: 16),
        GradientText(
          'Dual-Panel Cognitive Workspace',
          style: (isMobile ? AppTextStyles.h3 : AppTextStyles.h2).copyWith(
            fontWeight: FontWeight.w900,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Text(
            'See how our autonomous agent squad turns passive reading into an active, multi-modal masterclass. Socratic dialogue on the left, verified multimedia and grounded quizzes on the right.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body1.copyWith(
              color: AppColors.darkPalette.textSecondary,
              fontSize: isMobile ? 15 : 17,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 28),

        // Interactive Context Tab Switcher
        Wrap(
          spacing: 12,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            _buildTabPill(
              index: 0,
              icon: Icons.smart_display_rounded,
              label: 'Timestamped Video Clip',
              badge: 'Auto-Cued Moment',
            ),
            _buildTabPill(
              index: 1,
              icon: Icons.menu_book_rounded,
              label: 'Academic Preprints',
              badge: 'arXiv & OpenAlex',
            ),
            _buildTabPill(
              index: 2,
              icon: Icons.quiz_rounded,
              label: 'Dynamic Formative Quiz',
              badge: 'Instant Grading',
            ),
          ],
        ),
        const SizedBox(height: 28),

        // Workspace Container Mockup
        Interactive3DCard(
          maxTiltAngle: 0.045, // Subtle tilt for large workspace container
          perspective: 0.0006,
          hoverScale: 1.008,
          glareColor: AppColors.primary,
          maxGlareOpacity: 0.10,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xE0090A14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.10),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.65),
                  blurRadius: 48,
                  offset: const Offset(0, 16),
                ),
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  blurRadius: 40,
                  spreadRadius: -4,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Column(
                children: [
                  _buildMockWorkspaceHeader(isMobile),
                  Divider(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                  if (isMobile)
                    Column(
                      children: [
                        _buildLeftTutorPanel(isMobile),
                        Divider(
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                        _buildRightContextPanel(isMobile),
                      ],
                    )
                  else
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 6,
                            child: _buildLeftTutorPanel(isMobile),
                          ),
                          VerticalDivider(
                            width: 1,
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                          Expanded(
                            flex: 5,
                            child: _buildRightContextPanel(isMobile),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabPill({
    required int index,
    required IconData icon,
    required String label,
    required String badge,
  }) {
    final bool isSelected = _activeContextTab == index;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      opaque: true,
      child: InkWell(
        onTap: () {
          setState(() {
            _activeContextTab = index;
          });
        },
        mouseCursor: SystemMouseCursors.click,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.22)
                : AppColors.darkPalette.chipBackground.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : Colors.white.withValues(alpha: 0.10),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 14,
                    ),
                  ]
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isSelected
                      ? Colors.white
                      : AppColors.darkPalette.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : AppColors.darkPalette.textSecondary,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.35)
                        : AppColors.darkPalette.surface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : AppColors.darkPalette.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMockWorkspaceHeader(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 20,
        vertical: isMobile ? 10 : 14,
      ),
      color: AppColors.darkPalette.surface.withValues(alpha: 0.9),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppColors.accentPurple.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('⚛️', style: TextStyle(fontSize: 14)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quantum Computing & Superposition',
                            style: TextStyle(
                              color: AppColors.darkPalette.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Text(
                            'Step 2 of 5: The Superposition Principle',
                            style: TextStyle(
                              color: AppColors.lavender,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildStreakBadge(),
                    const SizedBox(width: 8),
                    _buildXpBadge(),
                  ],
                ),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.accentPurple.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('⚛️', style: TextStyle(fontSize: 16)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Quantum Computing & Superposition',
                              style: TextStyle(
                                color: AppColors.darkPalette.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Text(
                              'Step 2 of 5: The Superposition Principle & Bloch Sphere',
                              style: TextStyle(
                                color: AppColors.lavender,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildStreakBadge(),
                    const SizedBox(width: 8),
                    _buildXpBadge(),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildStreakBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accentAmber.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accentAmber.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 14,
            color: AppColors.accentAmber,
          ),
          const SizedBox(width: 4),
          Text(
            '3 DAYS',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: AppColors.accentAmber,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildXpBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.military_tech_rounded, size: 14, color: Colors.white),
          SizedBox(width: 4),
          Text(
            '720 XP',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftTutorPanel(bool isMobile) {
    return Padding(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Agent Identity Header
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.psychology_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Socratic Tutor Agent',
                        style: TextStyle(
                          color: AppColors.darkPalette.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Pedagogical Scaffolding • Level: Undergraduate',
                        style: TextStyle(
                          color: AppColors.darkPalette.textSecondary,
                          fontSize: 10,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.accentGreen.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 3,
                        backgroundColor: AppColors.accentGreen,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Active Turn',
                        style: TextStyle(
                          color: AppColors.accentGreen,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Socratic Text
            Text(
              'Imagine flipping a coin. While spinning through the air, before landing flat on the table, is it definitely Heads or definitely Tails?\n\nIn classical computing, a bit is strictly 0 or 1. But a quantum qubit exists in a linear combination of both states simultaneously, governed by probability amplitudes: |ψ⟩ = α|0⟩ + β|1⟩.',
              style: AppTextStyles.body1.copyWith(
                fontSize: 14,
                height: 1.5,
                color: AppColors.darkPalette.textPrimary,
              ),
            ),
            const SizedBox(height: 14),

            // Mermaid Flowchart Mockup Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkPalette.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.account_tree_outlined,
                        size: 14,
                        color: AppColors.lavender,
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'CONCEPT FLOW DIAGRAM (MERMAID.JS)',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                            color: AppColors.lavender,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildDiagramNode(
                          'Classical Bit',
                          'Deterministic [0 OR 1]',
                          AppColors.blueLight,
                        ),
                        _buildDiagramArrow('Superposition'),
                        _buildDiagramNode(
                          'Quantum Qubit',
                          '|ψ⟩ = α|0⟩ + β|1⟩',
                          AppColors.purpleLight,
                        ),
                        _buildDiagramArrow('Measurement'),
                        _buildDiagramNode(
                          'State Collapse',
                          'Eigenvalue |0⟩ or |1⟩',
                          AppColors.accentGreen,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Socratic Guiding Questions
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.accentPurple.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.accentPurple.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(
                        Icons.tips_and_updates_rounded,
                        color: AppColors.accentAmber,
                        size: 16,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Ponder This Before Advancing:',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'What physical mechanism causes the probability wave function to collapse upon observation? Can a qubit perform computations while in superposition?',
                    style: TextStyle(
                      color: AppColors.darkPalette.textSecondary,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Interactive Follow-up Chat Input Bar Mockup
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: InkWell(
                onTap: () =>
                    setState(() => _showFollowUpAnswer = !_showFollowUpAnswer),
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.darkPalette.chipBackground,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: _showFollowUpAnswer
                          ? AppColors.primary
                          : Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 16,
                        color: AppColors.darkPalette.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _showFollowUpAnswer
                              ? 'You: "Why does observation collapse the state?"'
                              : 'Tap to preview a Socratic follow-up exchange...',
                          style: TextStyle(
                            color: _showFollowUpAnswer
                                ? Colors.white
                                : AppColors.darkPalette.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _showFollowUpAnswer
                              ? Icons.expand_less_rounded
                              : Icons.arrow_upward,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_showFollowUpAnswer) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.30),
                  ),
                ),
                child: const Text(
                  'Tutor: Imagine catching that spinning coin in your palm—to observe it, your detector must interact with the qubit, coupling it with the environment and locking it into |0⟩ or |1⟩.',
                  style: TextStyle(
                    color: Color(0xFFE2E8F0),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDiagramNode(String title, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              color: AppColors.darkPalette.textSecondary,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiagramArrow(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.darkPalette.textSecondary,
              fontSize: 8,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Container(
                width: 24,
                height: 1.5,
                color: Colors.white.withValues(alpha: 0.22),
              ),
              Icon(
                Icons.chevron_right,
                size: 12,
                color: Colors.white.withValues(alpha: 0.45),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRightContextPanel(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      color: AppColors.darkPalette.surface.withValues(alpha: 0.45),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _buildSelectedTabContent(),
        ),
      ),
    );
  }

  Widget _buildSelectedTabContent() {
    switch (_activeContextTab) {
      case 0:
        return _buildVideoClipCard();
      case 1:
        return _buildAcademicPaperCard();
      case 2:
      default:
        return _buildQuizCard();
    }
  }

  Widget _buildVideoClipCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Icon(
              Icons.play_circle_fill_rounded,
              color: AppColors.accentRose,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Curated YouTube Deep-Link',
                style: TextStyle(
                  color: AppColors.darkPalette.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.accentRose.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.accentRose.withValues(alpha: 0.4),
                ),
              ),
              child: const Text(
                'AUTO-SEEK: 03:42',
                style: TextStyle(
                  color: AppColors.accentRose,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Video Player Mockup Card
        Container(
          width: double.infinity,
          height: 180,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [AppColors.darkPalette.surface, const Color(0xFF090A14)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.accentRose.withValues(alpha: 0.92),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentRose.withValues(alpha: 0.4),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.play_arrow,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Veritasium: How Quantum Computers Break Encryption',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Positioned(
                bottom: 10,
                left: 12,
                right: 12,
                child: Row(
                  children: [
                    const Text(
                      '03:42',
                      style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 10),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: 0.32,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.accentRose,
                          ),
                          minHeight: 4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '14:20',
                      style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.darkPalette.chipBackground,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.format_quote, size: 16, color: AppColors.accentCyan),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Transcript Match: "...and when the electron traverses both slits at once, it creates an interference pattern characteristic of quantum superposition..."',
                  style: TextStyle(
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                    color: Color(0xFFCBD5E1),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAcademicPaperCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Icon(
              Icons.menu_book_rounded,
              color: AppColors.accentGreen,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Curated Academic Literature',
                style: TextStyle(
                  color: AppColors.darkPalette.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.accentGreen.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.accentGreen.withValues(alpha: 0.3),
                ),
              ),
              child: const Text(
                'arXiv:2308.10928',
                style: TextStyle(
                  color: AppColors.accentGreen,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        GlassCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Experimental Demonstration of Multi-Qubit Quantum Superposition in Superconducting Circuits',
                style: TextStyle(
                  color: AppColors.darkPalette.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Authors: J. Martinez, E. Chen et al. • Physical Review Letters',
                style: TextStyle(
                  color: AppColors.darkPalette.textSecondary,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.lightbulb_rounded,
                          size: 12,
                          color: AppColors.blueLight,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'AI KEY TAKEAWAY',
                          style: TextStyle(
                            color: AppColors.blueLight,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Achieves 99.8% fidelity in maintaining coherent superposition states across 12 entangled Josephson junction qubits at 15mK.',
                      style: TextStyle(
                        color: AppColors.darkPalette.textSecondary,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _showPaperActionPreview(
                      'Direct PDF Access',
                      'In an active session, EduTech AI links straight to open-access full-text PDFs from arXiv and OpenAlex with zero paywalls.',
                    ),
                    icon: const Icon(Icons.picture_as_pdf, size: 14),
                    label: const Text(
                      'Download PDF',
                      style: TextStyle(fontSize: 11),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.darkPalette.textPrimary,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _showPaperActionPreview(
                      'Verified OpenAlex DOI',
                      'Every paper citation includes verified metadata, author list, AI-generated TL;DR takeaway, and a direct DOI link.',
                    ),
                    icon: const Icon(Icons.open_in_new, size: 14),
                    label: const Text(
                      'OpenAlex DOI',
                      style: TextStyle(fontSize: 11),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.blueLight,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuizCard() {
    final List<String> options = [
      'Measurement interaction with the external environment',
      'Increasing the temperature above absolute zero',
      'The spontaneous decay of electrons over time',
      'Gravitational lensing around the quantum sensor',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Icon(
              Icons.quiz_rounded,
              color: AppColors.accentAmber,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Formative Knowledge Check',
                style: TextStyle(
                  color: AppColors.darkPalette.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.accentAmber.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.accentAmber.withValues(alpha: 0.3),
                ),
              ),
              child: const Text(
                '+20 XP REWARD',
                style: TextStyle(
                  color: AppColors.accentAmber,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'According to the Copenhagen interpretation, what precipitates the collapse of a superposition wave function into a single state?',
          style: TextStyle(
            color: AppColors.darkPalette.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),

        ...List.generate(options.length, (i) {
          final isSelected = _selectedQuizAnswer == i;
          final isCorrect = i == 0;
          Color cardBorder = Colors.white.withValues(alpha: 0.10);
          Color cardBg = AppColors.darkPalette.chipBackground;

          if (_quizSubmitted) {
            if (isCorrect) {
              cardBorder = AppColors.accentGreen;
              cardBg = AppColors.accentGreen.withValues(alpha: 0.15);
            } else if (isSelected && !isCorrect) {
              cardBorder = AppColors.accentRose;
              cardBg = AppColors.accentRose.withValues(alpha: 0.15);
            }
          } else if (isSelected) {
            cardBorder = AppColors.primary;
            cardBg = AppColors.primary.withValues(alpha: 0.2);
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () {
                if (!_quizSubmitted) {
                  setState(() {
                    _selectedQuizAnswer = i;
                  });
                }
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: cardBorder),
                ),
                child: Row(
                  children: [
                    Text(
                      '${String.fromCharCode(65 + i)}.',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        color: isSelected
                            ? AppColors.blueLight
                            : AppColors.darkPalette.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        options[i],
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.darkPalette.textPrimary,
                        ),
                      ),
                    ),
                    if (_quizSubmitted && isCorrect)
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.accentGreen,
                        size: 16,
                      ),
                  ],
                ),
              ),
            ),
          );
        }),

        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: _quizSubmitted
                  ? const Text(
                      '✅ Correct! +20 XP awarded to profile.',
                      style: TextStyle(
                        color: AppColors.accentGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    )
                  : Text(
                      'Select an answer to verify mastery',
                      style: TextStyle(
                        color: AppColors.darkPalette.textSecondary,
                        fontSize: 10,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _selectedQuizAnswer == null
                  ? null
                  : () {
                      setState(() {
                        _quizSubmitted = !_quizSubmitted;
                        if (!_quizSubmitted) _selectedQuizAnswer = null;
                      });
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                _quizSubmitted ? 'Reset' : 'Submit Answer',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showPaperActionPreview(String title, String description) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkPalette.popoverBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Color(0xFFF8FAFC),
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          description,
          style: const TextStyle(
            color: Color(0xFFCBD5E1),
            fontSize: 13.5,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Close',
              style: TextStyle(color: Color(0xFF94A3B8)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go('/auth');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Start Free Session →'),
          ),
        ],
      ),
    );
  }
}
