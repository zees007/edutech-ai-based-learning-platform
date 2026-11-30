import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/providers/auth_provider.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_button.dart';

class _SampleRoadmap {
  final String topic;
  final String prerequisiteNote;
  final List<String> steps;

  const _SampleRoadmap({
    required this.topic,
    required this.prerequisiteNote,
    required this.steps,
  });
}

/// Interactive "Try Any Topic" roadmap hook positioned directly beneath HeroSection.
///
/// Gives prospective learners an instant preview of how EduTech AI structures
/// a topic into progressive milestones before asking them to sign up.
class HeroTopicTryBar extends ConsumerStatefulWidget {
  const HeroTopicTryBar({super.key});

  @override
  ConsumerState<HeroTopicTryBar> createState() => _HeroTopicTryBarState();
}

class _HeroTopicTryBarState extends ConsumerState<HeroTopicTryBar> {
  final TextEditingController _topicController = TextEditingController();
  String _selectedTopic = 'Quantum Superposition';
  String _selectedMode = 'Visual';
  String _selectedLevel = 'Undergraduate';

  static const List<String> _modes = ['Visual', 'Deep Dive', 'Bite-Sized'];
  static const List<String> _levels = [
    'Middle School',
    'High School',
    'Undergraduate',
    'Graduate',
    'General Curious',
  ];

  static const Map<String, _SampleRoadmap> _presets = {
    'Quantum Superposition': _SampleRoadmap(
      topic: 'Quantum Superposition',
      prerequisiteNote: 'Warmup added: Classical Bits vs Probability Waves',
      steps: [
        'Warmup: Why Classical 0s and 1s Hit a Limit',
        'Wave-Particle Duality & Probability Amplitudes',
        'The Bloch Sphere & Qubit State Representation',
        'Measurement Collapse & Real-World Quantum Gates',
      ],
    ),
    'Organic Chemistry': _SampleRoadmap(
      topic: 'Organic Chemistry',
      prerequisiteNote: 'Warmup added: Electronegativity & Hybrid Orbitals',
      steps: [
        'Warmup: Carbon Bonding & sp3/sp2 Hybridization',
        'Functional Groups & Polarity Patterns',
        'Nucleophiles, Electrophiles & Arrow Pushing',
        'SN1 vs SN2 Substitution Reaction Pathways',
      ],
    ),
    'System Design': _SampleRoadmap(
      topic: 'System Design',
      prerequisiteNote: 'Warmup added: Latency, Throughput & Bottlenecks',
      steps: [
        'Warmup: Single-Server Limits & Vertical vs Horizontal Scale',
        'Load Balancing, Caching & CDN Strategies',
        'Database Sharding, Replication & Consistency Tradeoffs',
        'Designing a Fault-Tolerant Distributed URL Shortener',
      ],
    ),
    'Macroeconomics': _SampleRoadmap(
      topic: 'Macroeconomics',
      prerequisiteNote: 'Warmup added: Supply, Demand & Circular Flow',
      steps: [
        'Warmup: How GDP Measures National Output',
        'Inflation, Unemployment & the Phillips Curve',
        'Central Bank Interest Rates & Monetary Policy',
        'Fiscal Stimulus, Sovereign Debt & Global Trade Cycles',
      ],
    ),
  };

  @override
  void initState() {
    super.initState();
    _topicController.text = _selectedTopic;
  }

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  void _selectPreset(String topic) {
    setState(() {
      _selectedTopic = topic;
      _topicController.text = topic;
    });
  }

  void _applyCustomTopic() {
    final trimmed = _topicController.text.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _selectedTopic = trimmed;
    });
  }

  _SampleRoadmap _resolveRoadmap() {
    final preset = _presets[_selectedTopic];
    if (preset != null) {
      if (_selectedMode == 'Bite-Sized') {
        return _SampleRoadmap(
          topic: preset.topic,
          prerequisiteNote: 'Capped at 4 rapid steps (<10 mins) for fast revision',
          steps: preset.steps,
        );
      }
      return preset;
    }

    return _SampleRoadmap(
      topic: _selectedTopic,
      prerequisiteNote: 'Prerequisite warmup calibrated for $_selectedLevel',
      steps: [
        'Warmup: Core Foundations for $_selectedTopic',
        'First Principles & Anchor Mental Model',
        'Deep Mechanics, Diagrams & Video Explanations',
        'Practice Scenarios & Mastery Knowledge Check',
      ],
    );
  }

  String _videoCountLabel() {
    switch (_selectedMode) {
      case 'Bite-Sized':
        return '1 Best Video Clip / step';
      default:
        return 'Up to 3 Timestamped Videos / step';
    }
  }

  String _researchLabel() {
    if (_selectedMode == 'Bite-Sized') {
      return 'Distraction-free concise takeaways';
    }
    if (_selectedLevel == 'Middle School' || _selectedLevel == 'High School') {
      return 'Grade-calibrated analogies & examples';
    }
    return 'arXiv & OpenAlex open-access papers';
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final isAuthenticated = ref.watch(
      authProvider.select((s) => s.isAuthenticated),
    );
    final roadmap = _resolveRoadmap();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 18 : 28),
      decoration: BoxDecoration(
        color: const Color(0xE0090A14),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.28),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: 36,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.14),
            blurRadius: 32,
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Eyebrow
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const SectionBadgePill(
                label: 'INSTANT ROADMAP PREVIEW',
              ),
              const Text(
                'Pick a topic or type your own to see how EduTech AI maps your lesson:',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Topic Input + Action Row
          if (isMobile) ...[
            _buildTopicInputField(),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: GradientButton(
                text: 'Preview Roadmap',
                icon: Icons.auto_awesome_rounded,
                height: 46,
                borderRadius: BorderRadius.circular(14),
                onPressed: _applyCustomTopic,
              ),
            ),
          ] else
            Row(
              children: [
                Expanded(child: _buildTopicInputField()),
                const SizedBox(width: 12),
                GradientButton(
                  text: 'Preview Roadmap',
                  icon: Icons.auto_awesome_rounded,
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  borderRadius: BorderRadius.circular(14),
                  onPressed: _applyCustomTopic,
                ),
              ],
            ),
          const SizedBox(height: 14),

          // Sample Topic Presets
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _presets.keys.map((topic) {
              final isSelected = _selectedTopic == topic;
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: InkWell(
                  onTap: () => _selectPreset(topic),
                  borderRadius: BorderRadius.circular(9999),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.22)
                          : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Text(
                      topic,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFFCBD5E1),
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),

          // Mode & Level Calibrators
          Wrap(
            spacing: 16,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _buildSelectorGroup(
                label: 'MODE:',
                options: _modes,
                selected: _selectedMode,
                accent: const Color(0xFF00F5D4),
                onChanged: (val) => setState(() => _selectedMode = val),
              ),
              _buildSelectorGroup(
                label: 'LEVEL:',
                options: _levels,
                selected: _selectedLevel,
                accent: AppColors.purpleLight,
                onChanged: (val) => setState(() => _selectedLevel = val),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Generated Sample Roadmap Card
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Container(
              key: ValueKey('${roadmap.topic}_$_selectedMode$_selectedLevel'),
              width: double.infinity,
              padding: EdgeInsets.all(isMobile ? 16 : 20),
              decoration: BoxDecoration(
                color: AppColors.darkPalette.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.alt_route_rounded,
                          color: Color(0xFF60A5FA),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Roadmap: ${roadmap.topic}',
                              style: const TextStyle(
                                color: Color(0xFFF8FAFC),
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${roadmap.prerequisiteNote} • ${_videoCountLabel()} • ${_researchLabel()}',
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 4 Step Pills
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final bool twoCol = constraints.maxWidth >= 680;
                      if (twoCol) {
                        return Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          children: List.generate(roadmap.steps.length, (i) {
                            return SizedBox(
                              width: (constraints.maxWidth - 12) / 2,
                              child: _buildStepTile(i + 1, roadmap.steps[i]),
                            );
                          }),
                        );
                      }
                      return Column(
                        children: List.generate(
                          roadmap.steps.length,
                          (i) => Padding(
                            padding: EdgeInsets.only(
                              bottom: i == roadmap.steps.length - 1 ? 0 : 8,
                            ),
                            child: _buildStepTile(i + 1, roadmap.steps[i]),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 18),

                  // Bottom CTA
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Includes Socratic hints, interactive quizzes & PDF/Markdown export',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (!isMobile) const SizedBox(width: 16),
                      if (!isMobile)
                        GradientButton(
                          text: isAuthenticated
                              ? 'Launch in Workspace →'
                              : 'Start This Roadmap Free →',
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          borderRadius: BorderRadius.circular(9999),
                          onPressed: () =>
                              context.go(isAuthenticated ? '/learning' : '/auth'),
                        ),
                    ],
                  ),
                  if (isMobile) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: GradientButton(
                        text: isAuthenticated
                            ? 'Launch in Workspace →'
                            : 'Start This Roadmap Free →',
                        height: 44,
                        borderRadius: BorderRadius.circular(9999),
                        onPressed: () =>
                            context.go(isAuthenticated ? '/learning' : '/auth'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicInputField() {
    return TextField(
      controller: _topicController,
      onSubmitted: (_) => _applyCustomTopic(),
      style: const TextStyle(color: Colors.white, fontSize: 14.5),
      decoration: InputDecoration(
        hintText: 'What do you want to master today? (e.g., Neural Networks)',
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.blueLight,
          size: 20,
        ),
        filled: true,
        fillColor: AppColors.darkPalette.chipBackground,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
    );
  }

  Widget _buildSelectorGroup({
    required String label,
    required List<String> options,
    required String selected,
    required Color accent,
    required ValueChanged<String> onChanged,
  }) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
          ),
        ),
        ...options.map((opt) {
          final isSel = selected == opt;
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            child: InkWell(
              onTap: () => onChanged(opt),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: isSel
                      ? accent.withValues(alpha: 0.16)
                      : Colors.white.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSel
                        ? accent.withValues(alpha: 0.55)
                        : Colors.white.withValues(alpha: 0.09),
                  ),
                ),
                child: Text(
                  opt,
                  style: TextStyle(
                    color: isSel ? Colors.white : const Color(0xFF94A3B8),
                    fontSize: 11.5,
                    fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStepTile(int stepNumber, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Center(
              child: Text(
                '$stepNumber',
                style: const TextStyle(
                  color: Color(0xFF60A5FA),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFE2E8F0),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
