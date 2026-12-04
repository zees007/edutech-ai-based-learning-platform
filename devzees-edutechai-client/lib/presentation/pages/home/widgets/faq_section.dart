import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';

class FaqSection extends StatefulWidget {
  const FaqSection({super.key});

  @override
  State<FaqSection> createState() => _FaqSectionState();
}

class _FaqSectionState extends State<FaqSection> {
  final Set<int> _expandedIndices = {0}; // First question open by default

  final List<Map<String, String>> _faqs = [
    {
      'category': 'LEARNING METHOD',
      'question':
          'How does EduTech AI differ from generic AI chatbots like ChatGPT or Claude?',
      'answer':
          'Standard chatbots generate long walls of text that are easy to skim and forget. EduTech AI turns any topic into a structured 4–10 step roadmap, teaches through guided hints, relatable analogies, and visual diagrams, pairs each step with exact-timestamp YouTube segments and open-access research papers, and checks your understanding with instant quizzes.',
    },
    {
      'category': 'ACCURACY & GROUNDING',
      'question': 'How do you keep lessons, videos, and quizzes accurate?',
      'answer':
          'Quizzes are generated directly from the active lesson step so questions stay strictly relevant to what you just studied. Video clips are matched against verified video transcripts to drop you at the exact explanation timestamp—so you never have to scrub through long lectures—and academic citations pull directly from live OpenAlex, Semantic Scholar, and arXiv records with real DOIs and direct PDF links.',
    },
    {
      'category': 'LEVELS & SUBJECTS',
      'question': 'What topics, subjects, and education levels does EduTech AI support?',
      'answer':
          'You are free to ask about any topic—from school and university subjects (like math, science, economics, or history) to programming languages, modern technologies, or anything you are curious to learn—and calibrate depth across 5 education levels (Middle School, High School, Undergraduate, Graduate, and General Curious) plus 3 modes. Bite-Sized and Visual modes are included on Free, while Deep Dive mode unlocks on Pro and Ultra.',
    },
    {
      'category': 'AI TUTOR & FOLLOW-UPS',
      'question': 'Can I ask follow-up questions if I get stuck on a step?',
      'answer':
          'Yes. Every lesson step includes an interactive AI Tutor chat for hints, examples, and step-by-step clarifications—with 1 follow-up per step on Free, 5 per step on Pro, and unlimited follow-ups on Ultra. Pro and Ultra plans also let you regenerate a step explanation anytime for a fresh perspective.',
    },
    {
      'category': 'PROGRESS & ANALYTICS',
      'question':
          'Does EduTech AI track my progress and weak concepts over time?',
      'answer':
          'Yes. Every completed session, milestone, quiz score, study duration, daily streak, and XP rank is saved to your account. Your Performance Dashboard automatically highlights weak concepts where quiz accuracy dipped so you can jump back to that exact step for targeted review.',
    },
    {
      'category': 'QUIZZES, XP & STREAKS',
      'question': 'How do quizzes, XP, streaks, and trophies work?',
      'answer':
          'Each lesson step ends with a quick 3-question quiz to verify your grasp. You earn +10 XP per completed step, +20 XP per correct quiz answer, and a +10 XP bonus for 3/3 accuracy—climbing 10 Mastery Ranks and unlocking 6 Prestige Trophies (Bronze through Diamond), boosted by daily streaks (with 1.5x streak XP on Pro and 2x on Ultra).',
    },
    {
      'category': 'STUDY EXPORTS',
      'question': 'Can I download and keep my study notes offline?',
      'answer':
          'Yes! Once you complete a learning journey, Pro subscribers can export sessions as clean Markdown (.md) with visual diagrams and math formulas or standalone Interactive HTML documents, and Ultra subscribers unlock professionally styled PDF (.pdf) study guides—yours to keep forever.',
    },
    {
      'category': 'MOBILE & SYNC',
      'question': 'Can I learn on my phone with iOS and Android apps?',
      'answer':
          'Yes! EduTech AI is available on Web, iOS, and Android. Your study journeys, quiz progress, XP, daily streaks, trophies, and active subscription sync automatically across all your devices under one account.',
    },
    {
      'category': 'PRICING & ACCESS',
      'question':
          'What is included in the Free plan, and can I cancel paid plans anytime?',
      'answer':
          'The Free plan gives you 10 AI learning sessions every month with no credit card required—including Bite-Sized and Visual modes, quizzes, XP, and all 5 education levels. Paid Pro and Ultra plans unlock unlimited sessions, Deep Dive mode, research paper access, and full exports, and you can upgrade, downgrade, or cancel auto-renewal in one click.',
    },
    {
      'category': 'DATA & CANCELLATION',
      'question':
          'What happens to my saved progress and notes if I cancel or downgrade?',
      'answer':
          'Your past learning sessions, study streaks, XP, earned trophies, and any notes you have already exported stay safely saved in your account—nothing is deleted if you switch back to the Free plan.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);

    return Column(
      children: [
        // Section Header Badge
        const SectionBadgePill(
          label: 'FREQUENTLY ASKED QUESTIONS',
          dotColor: AppColors.purpleLight,
        ),
        const SizedBox(height: 18),
        GradientText(
          'Got Questions? We Have Answers',
          style: (isMobile ? AppTextStyles.h3 : AppTextStyles.h2).copyWith(
            fontWeight: FontWeight.w900,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(
            'Everything you need to know about how EduTech AI teaches, keeps answers accurate, tracks your progress, and handles plans or exports.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body1.copyWith(
              color: const Color(0xFF94A3B8),
              fontSize: isMobile ? 15 : 17,
              height: 1.6,
            ),
          ),
        ),
        SizedBox(height: isMobile ? 28 : 48),

        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: Column(
            children: List.generate(_faqs.length, (index) {
              final faq = _faqs[index];
              final isExpanded = _expandedIndices.contains(index);
              final String indexNumber = (index + 1).toString().padLeft(2, '0');

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  decoration: BoxDecoration(
                    color: isExpanded
                        ? AppColors.darkPalette.chipBackground
                        : const Color(0xE0090A14),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isExpanded
                          ? AppColors.primary.withValues(alpha: 0.55)
                          : Colors.white.withValues(alpha: 0.09),
                      width: 1.2,
                    ),
                    boxShadow: isExpanded
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.16),
                              blurRadius: 24,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 14,
                            ),
                          ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      mouseCursor: SystemMouseCursors.click,
                      onTap: () {
                        setState(() {
                          if (isExpanded) {
                            _expandedIndices.remove(index);
                          } else {
                            _expandedIndices.add(index);
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: EdgeInsets.all(isMobile ? 18 : 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Number & Category Tag
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isExpanded
                                        ? AppColors.primary.withValues(
                                            alpha: 0.22,
                                          )
                                        : Colors.white.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    indexNumber,
                                    style: TextStyle(
                                      color: isExpanded
                                          ? AppColors.blueLight
                                          : const Color(0xFF94A3B8),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Question Title
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        faq['category']!,
                                        style: TextStyle(
                                          color: isExpanded
                                              ? AppColors.blueLight
                                              : const Color(0xFF94A3B8),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        faq['question']!,
                                        style: TextStyle(
                                          color: const Color(0xFFF1F5F9),
                                          fontSize: isMobile ? 14.5 : 16,
                                          fontWeight: FontWeight.w700,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),

                                // Animated Chevron
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: isExpanded
                                        ? AppColors.primary.withValues(
                                            alpha: 0.22,
                                          )
                                        : Colors.white.withValues(alpha: 0.04),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: AnimatedRotation(
                                    duration: const Duration(milliseconds: 220),
                                    turns: isExpanded ? 0.5 : 0.0,
                                    child: Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: isExpanded
                                          ? AppColors.blueLight
                                          : const Color(0xFF94A3B8),
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (isExpanded) ...[
                              const SizedBox(height: 16),
                              Divider(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                              const SizedBox(height: 14),
                              Padding(
                                padding: EdgeInsets.only(left: isMobile ? 0 : 42),
                                child: Text(
                                  faq['answer']!,
                                  style: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 14,
                                    height: 1.65,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
