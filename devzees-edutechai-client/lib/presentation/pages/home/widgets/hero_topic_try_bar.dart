import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/providers/auth_provider.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/app_theme.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/data/models/learning/milestone_step.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/pages/learning/widgets/main_content/journey_prompt_card.dart';
import 'package:devzees_edutechai_client/presentation/pages/learning/widgets/workspace/milestone_roadmap_stepper.dart';
import 'package:devzees_edutechai_client/presentation/widgets/app_gradient_spinner.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_button.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';

class _PromptPresetConfig {
  final String fullPrompt;
  final String focusSubject;
  final String defaultLevel;
  final String prerequisiteReason;
  final List<MilestoneStep> baseSteps;

  const _PromptPresetConfig({
    required this.fullPrompt,
    required this.focusSubject,
    required this.defaultLevel,
    required this.prerequisiteReason,
    required this.baseSteps,
  });
}

/// Interactive prompt-to-milestone showcase positioned beneath [HeroSection].
///
/// Mirrors the real workspace [JourneyPromptCard] composer with a curated
/// "Browse Suggested Topics" menu of 10 subjects (6 Middle School friendly + 4
/// High School/University) and adapts generated [MilestoneStep] items across
/// both Learning Mode and Education Level inside [MilestoneRoadmapStepper].
class HeroTopicTryBar extends ConsumerStatefulWidget {
  const HeroTopicTryBar({super.key});

  @override
  ConsumerState<HeroTopicTryBar> createState() => _HeroTopicTryBarState();
}

class _HeroTopicTryBarState extends ConsumerState<HeroTopicTryBar>
    with SingleTickerProviderStateMixin {
  String _activePrompt = '';
  String _draftPrompt = '';
  String _draftMode = 'Visual 🎬';
  String _draftLevel = 'Middle School 🏫';
  String _generatedMode = 'Visual 🎬';
  String _generatedLevel = 'Middle School 🏫';
  int _activeStepIndex = 0;
  int _previewResourceTab = 0;
  bool _hasGenerated = false;
  bool _isLoadingMilestones = false;
  bool _isContainerHovered = false;
  int _generationId = 0;
  Timer? _generationTimer;
  late final AnimationController _revealController;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 580),
    );
  }

  @override
  void dispose() {
    _generationTimer?.cancel();
    _revealController.dispose();
    super.dispose();
  }

  static const List<_PromptPresetConfig> _presets = [
    // 1. Physics (Middle School)
    _PromptPresetConfig(
      fullPrompt:
          "I want to learn how Gravity, Forces, and Motion work in everyday life with fun examples 🚀",
      focusSubject: 'Forces, Gravity & Everyday Motion',
      defaultLevel: 'Middle School 🏫',
      prerequisiteReason:
          'Added an intuitive pushes-and-pulls warmup before introducing Newton\'s laws.',
      baseSteps: [
        MilestoneStep(
          index: 0,
          title: 'Pushes, Pulls & Invisible Forces',
          description:
              'See what a force really is using tug-of-war, bicycle brakes, and falling apples.',
          isPrerequisite: true,
          prerequisite:
              'Simple warmup connecting everyday movement to balanced and unbalanced forces.',
          status: 'in_progress',
          estimatedMinutes: 4,
        ),
        MilestoneStep(
          index: 1,
          title: 'Gravity & Why Things Fall',
          description:
              'Understand how Earth pulls objects downward and why a heavy stone and marble fall at the same rate without air drag.',
          status: 'pending',
          estimatedMinutes: 5,
        ),
        MilestoneStep(
          index: 2,
          title: "Newton's 3 Laws Made Simple",
          description:
              'Connect car seatbelts (inertia), kicking a soccer ball (F = ma), and rocket liftoff (action-reaction).',
          status: 'pending',
          estimatedMinutes: 6,
        ),
        MilestoneStep(
          index: 3,
          title: 'Friction, Speed & Mini Quiz',
          description:
              'Spot why ice is slippery, how friction slows bikes safely, and solve fun everyday motion puzzles.',
          status: 'pending',
          estimatedMinutes: 5,
        ),
      ],
    ),
    // 2. Chemistry (Middle School)
    _PromptPresetConfig(
      fullPrompt:
          'Explain Atoms, Molecules, and Chemical Reactions in simple words like baking and rusting ⚗️',
      focusSubject: 'Atoms, Molecules & Chemical Reactions',
      defaultLevel: 'Middle School 🏫',
      prerequisiteReason:
          'Starts with tiny-building-block intuition before comparing physical and chemical changes.',
      baseSteps: [
        MilestoneStep(
          index: 0,
          title: 'Everything Is Made of Tiny Atoms',
          description:
              'Picture atoms like tiny building bricks that combine to make air, water, food, and everything around you.',
          isPrerequisite: true,
          prerequisite:
              'Friendly mental model of matter before naming molecules and formulas.',
          status: 'in_progress',
          estimatedMinutes: 4,
        ),
        MilestoneStep(
          index: 1,
          title: 'Molecules & States of Matter',
          description:
              'Watch how the exact same water molecules behave differently as solid ice, liquid water, and steam.',
          status: 'pending',
          estimatedMinutes: 5,
        ),
        MilestoneStep(
          index: 2,
          title: 'Physical vs Chemical Changes',
          description:
              'See why melting chocolate can be reversed, while baking a cake or rusting iron creates a brand-new substance.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
        MilestoneStep(
          index: 3,
          title: 'Kitchen Chemistry & Quick Check',
          description:
              'Discover why vinegar and baking soda fizz into gas bubbles and test your grasp with an interactive quiz.',
          status: 'pending',
          estimatedMinutes: 5,
        ),
      ],
    ),
    // 3. Mathematics (Middle School)
    _PromptPresetConfig(
      fullPrompt:
          'Help me understand Fractions, Percentages, and Ratios easily with pizza and shopping examples 📐',
      focusSubject: 'Fractions, Percentages & Ratios',
      defaultLevel: 'Middle School 🏫',
      prerequisiteReason:
          'Starts visually with equal-part pizza slices before converting between fractions and percents.',
      baseSteps: [
        MilestoneStep(
          index: 0,
          title: 'Equal Parts & Visual Fractions',
          description:
              'Picture fractions as sliced pizzas so numerators and denominators finally click right away.',
          isPrerequisite: true,
          prerequisite:
              'Visual fraction warmup so percent and ratio conversions feel effortless.',
          status: 'in_progress',
          estimatedMinutes: 4,
        ),
        MilestoneStep(
          index: 1,
          title: 'Turning Fractions Into Percentages',
          description:
              'See why 1/2 = 50% and 1/4 = 25% using simple 100-square grids you can picture in your head.',
          status: 'pending',
          estimatedMinutes: 5,
        ),
        MilestoneStep(
          index: 2,
          title: 'Ratios & Fair Sharing',
          description:
              'Use simple ratios to double a pancake recipe or compare two speeds without memorizing tricky rules.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
        MilestoneStep(
          index: 3,
          title: 'Real-Life Discounts & Quiz',
          description:
              'Calculate "30% off a \$40 backpack" mentally and master everyday school word problems.',
          status: 'pending',
          estimatedMinutes: 5,
        ),
      ],
    ),
    // 4. Biology (Middle School)
    _PromptPresetConfig(
      fullPrompt:
          'Teach me how Cells, DNA, and Photosynthesis keep plants and animals alive in easy words 🌱',
      focusSubject: 'Living Cells, DNA & Photosynthesis',
      defaultLevel: 'Middle School 🏫',
      prerequisiteReason:
          'Introduces a cell like a mini city before comparing plant solar factories and DNA recipes.',
      baseSteps: [
        MilestoneStep(
          index: 0,
          title: 'Cells: Tiny Living Building Blocks',
          description:
              'Tour a cell like a mini city with a power plant (mitochondria), outer boundary, and control center.',
          isPrerequisite: true,
          prerequisite:
              'Turns microscope vocabulary into familiar city roles for quick recall.',
          status: 'in_progress',
          estimatedMinutes: 4,
        ),
        MilestoneStep(
          index: 1,
          title: 'Plant Cells vs Animal Cells',
          description:
              'Spot the extra green solar panels (chloroplasts) and sturdy cell walls that plants have and animals do not.',
          status: 'pending',
          estimatedMinutes: 5,
        ),
        MilestoneStep(
          index: 2,
          title: 'How Photosynthesis Makes Food',
          description:
              'Follow sunlight, water, and carbon dioxide turning into sugar food and the fresh oxygen we breathe.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
        MilestoneStep(
          index: 3,
          title: 'What DNA Does Inside Every Cell',
          description:
              'Think of DNA as the master instruction recipe book inside the nucleus and check your learning.',
          status: 'pending',
          estimatedMinutes: 5,
        ),
      ],
    ),
    // 5. Programming Language (Middle School - default hero prompt)
    _PromptPresetConfig(
      fullPrompt:
          'I want to learn Python coding from zero step by step by building a simple guessing game 🐍',
      focusSubject: 'Python Coding from Zero (Guessing Game)',
      defaultLevel: 'Middle School 🏫',
      prerequisiteReason:
          'Detected starter cue ("from zero") — added a friendly step-by-step logic warmup first.',
      baseSteps: [
        MilestoneStep(
          index: 0,
          title: 'How Computers Follow Instructions',
          description:
              'Learn how code runs top to bottom and store player names or secret numbers inside simple variables.',
          isPrerequisite: true,
          prerequisite:
              'Zero-jargon warmup for first-time coders starting Python.',
          status: 'in_progress',
          estimatedMinutes: 4,
        ),
        MilestoneStep(
          index: 1,
          title: 'Making Decisions with If/Else',
          description:
              'Teach your program to reply "Too high!" or "Too low!" based on what number the player guesses.',
          status: 'pending',
          estimatedMinutes: 5,
        ),
        MilestoneStep(
          index: 2,
          title: 'Repeating Steps with Loops',
          description:
              'Use while and for loops so players get multiple chances to guess without repeating lines of code.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
        MilestoneStep(
          index: 3,
          title: 'Build Your Number Guessing Game',
          description:
              'Combine variables, if/else checks, and loops to play and test your very first working Python mini-game.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
      ],
    ),
    // 6. Finance (Middle School)
    _PromptPresetConfig(
      fullPrompt:
          'Explain Saving, Pocket-Money Budgeting, and How Interest Grows in simple everyday words 💰',
      focusSubject: 'Smart Money, Budgeting & Interest',
      defaultLevel: 'Middle School 🏫',
      prerequisiteReason:
          'Grounds spending choices and trade-offs first before showing how compound saving grows.',
      baseSteps: [
        MilestoneStep(
          index: 0,
          title: 'Needs vs Wants & Smart Choices',
          description:
              'Learn why every spending choice has a trade-off and how to separate essentials from impulse buys.',
          isPrerequisite: true,
          prerequisite:
              'Simple everyday foundation before setting up a personal budget.',
          status: 'in_progress',
          estimatedMinutes: 4,
        ),
        MilestoneStep(
          index: 1,
          title: 'The Simple Budget Jar Method',
          description:
              'Split allowance or earnings cleanly into Save, Spend, and Share jars that are easy to track each week.',
          status: 'pending',
          estimatedMinutes: 5,
        ),
        MilestoneStep(
          index: 2,
          title: 'How Compound Interest Snowballs',
          description:
              'Watch how money saved early earns extra interest on top of previous interest like a rolling snowball.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
        MilestoneStep(
          index: 3,
          title: 'Savings Goal Planner Challenge',
          description:
              'Calculate how many weeks it takes to afford a big goal and pass a fun real-life money quiz.',
          status: 'pending',
          estimatedMinutes: 5,
        ),
      ],
    ),
    // 7. Artificial Intelligence (High School)
    _PromptPresetConfig(
      fullPrompt:
          'Explain how AI Chatbots and Deep Neural Networks learn from examples without scary math 🧠',
      focusSubject: 'Deep Neural Networks & How AI Learns',
      defaultLevel: 'High School 🎒',
      prerequisiteReason:
          'Contrasts fixed human-written rules with data-driven pattern learning before neural layers.',
      baseSteps: [
        MilestoneStep(
          index: 0,
          title: 'Rules vs Learning From Data',
          description:
              'See why traditional software follows rigid rules while neural networks discover patterns from thousands of examples.',
          isPrerequisite: true,
          prerequisite:
              'Clarifies how machine learning differs from regular programming.',
          status: 'in_progress',
          estimatedMinutes: 5,
        ),
        MilestoneStep(
          index: 1,
          title: 'Artificial Neurons & Layers',
          description:
              'Follow how weighted inputs combine across hidden layers to recognize edges, shapes, or meaning.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
        MilestoneStep(
          index: 2,
          title: 'Training, Mistakes & Adjustments',
          description:
              'Watch how an AI model scores wrong predictions with a loss function and nudges weights to improve.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
        MilestoneStep(
          index: 3,
          title: 'How Modern Chatbots Predict Words',
          description:
              'Understand tokens, attention context, and why chatbots sound fluent yet still need grounded citations.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
      ],
    ),
    // 8. Mathematics — Calculus (High School)
    _PromptPresetConfig(
      fullPrompt:
          'Give me an intuitive visual guide to Calculus, Slopes, and Derivatives before heavy formulas 📏',
      focusSubject: 'Intuitive Calculus & Derivatives',
      defaultLevel: 'High School 🎒',
      prerequisiteReason:
          'Connects basic straight-line slope (rise over run) to instantaneous speedometer speed first.',
      baseSteps: [
        MilestoneStep(
          index: 0,
          title: 'Average Speed vs Exact Moment',
          description:
              'Move from algebra line slopes to understanding what a car speedometer reads at one exact second.',
          isPrerequisite: true,
          prerequisite:
              'Refreshes algebra slope intuition before introducing limits.',
          status: 'in_progress',
          estimatedMinutes: 5,
        ),
        MilestoneStep(
          index: 1,
          title: 'Zooming In: Limits & Tangents',
          description:
              'Zoom visually into smooth curves until a tiny segment flattens into a straight tangent line.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
        MilestoneStep(
          index: 2,
          title: 'Derivative Patterns & Chain Rule',
          description:
              'Understand power and chain rules as nested rates turning together like linked bicycle gears.',
          status: 'pending',
          estimatedMinutes: 7,
        ),
        MilestoneStep(
          index: 3,
          title: 'Finding Peaks & Optimization',
          description:
              'Use zero-slope turning points to solve classic max-area, profit, and motion optimization problems.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
      ],
    ),
    // 9. Cybersecurity (High School)
    _PromptPresetConfig(
      fullPrompt:
          'How do HTTPS, Passwords, and Encryption keep websites safe from hackers on public Wi-Fi? 🔐',
      focusSubject: 'HTTPS, Encryption & Web Security',
      defaultLevel: 'High School 🎒',
      prerequisiteReason:
          'Shows how plain HTTP messages are readable on open networks before locking them with TLS.',
      baseSteps: [
        MilestoneStep(
          index: 0,
          title: 'Why Plain HTTP Is Readable',
          description:
              'See how unencrypted web traffic travels like open postcards that strangers on shared Wi-Fi could read.',
          isPrerequisite: true,
          prerequisite:
              'Establishes the network threat model before learning cryptographic locks.',
          status: 'in_progress',
          estimatedMinutes: 5,
        ),
        MilestoneStep(
          index: 1,
          title: 'Secret Keys vs Public Locks',
          description:
              'Compare fast shared-key AES encryption with public-key math where anyone can lock, only the owner unlocks.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
        MilestoneStep(
          index: 2,
          title: 'Password Hashing & Salt',
          description:
              'Learn why secure logins never store your real password and how salted hashes defend against leaked tables.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
        MilestoneStep(
          index: 3,
          title: 'Inside the Browser Padlock (TLS)',
          description:
              'Trace how your browser verifies a site certificate and opens an encrypted tunnel in milliseconds.',
          status: 'pending',
          estimatedMinutes: 7,
        ),
      ],
    ),
    // 10. Physics / CS — Quantum Computing (Undergraduate)
    _PromptPresetConfig(
      fullPrompt:
          'Explain Quantum Computing, Qubit Superposition, and Entanglement from scratch with diagrams ⚛️',
      focusSubject: 'Quantum Computing & Superposition',
      defaultLevel: 'Undergraduate 🏛️',
      prerequisiteReason:
          'Detected beginner framing ("from scratch") — added Classical Bit vs probability warmup.',
      baseSteps: [
        MilestoneStep(
          index: 0,
          title: 'Classical Bits vs Probability Waves',
          description:
              'Contrast deterministic 0/1 voltage switches with probability amplitudes and wave interference.',
          isPrerequisite: true,
          prerequisite:
              'Bridges probability and bit basics cleanly to Dirac qubit notation.',
          status: 'in_progress',
          estimatedMinutes: 5,
        ),
        MilestoneStep(
          index: 1,
          title: 'Qubit State & Superposition',
          description:
              'Visualize |ψ⟩ = α|0⟩ + β|1⟩ using state amplitudes, phase, and animated wave diagrams.',
          status: 'pending',
          estimatedMinutes: 7,
        ),
        MilestoneStep(
          index: 2,
          title: 'The Bloch Sphere & Quantum Gates',
          description:
              'Trace Hadamard and CNOT gate rotations to see how two-qubit entanglement correlations form.',
          status: 'pending',
          estimatedMinutes: 8,
        ),
        MilestoneStep(
          index: 3,
          title: 'Measurement Collapse & Search',
          description:
              'Inspect how observation collapses amplitudes into eigenbases and drives quantum algorithm speedups.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
      ],
    ),
  ];

  static String _stripEmoji(String value) {
    return value
        .replaceAll('🎬', '')
        .replaceAll('🔬', '')
        .replaceAll('⚡', '')
        .replaceAll('🏫', '')
        .replaceAll('🎒', '')
        .replaceAll('🏛️', '')
        .replaceAll('🎓', '')
        .replaceAll('💡', '')
        .replaceAll('🚀', '')
        .replaceAll('⚗️', '')
        .replaceAll('📐', '')
        .replaceAll('🌱', '')
        .replaceAll('🐍', '')
        .replaceAll('💰', '')
        .replaceAll('🧠', '')
        .replaceAll('📏', '')
        .replaceAll('🔐', '')
        .replaceAll('⚛️', '')
        .trim();
  }

  static int _levelRank(String cleanLevel) {
    switch (cleanLevel) {
      case 'Middle School':
      case 'General Curious':
        return 0;
      case 'High School':
        return 1;
      case 'Undergraduate':
        return 2;
      case 'Graduate':
        return 3;
      default:
        return 1;
    }
  }

  static bool _looksLikeStarterPrompt(String prompt) {
    final lower = prompt.toLowerCase();
    return lower.contains('from zero') ||
        lower.contains('from scratch') ||
        lower.contains('beginner') ||
        lower.contains('basics') ||
        lower.contains('simple') ||
        lower.contains('easy') ||
        lower.contains('start') ||
        lower.contains('no experience') ||
        lower.contains('step by step') ||
        lower.contains('101') ||
        lower.contains('intuitively');
  }

  static String _extractReadableFocus(String prompt) {
    var cleaned = _stripEmoji(prompt).trim();
    const prefixes = [
      'i want to learn how ',
      'i want to learn ',
      'teach me how ',
      'teach me ',
      'explain how ',
      'explain ',
      'help me understand ',
      'help me learn ',
      'help me revise ',
      'give me an intuitive visual guide to ',
      'guide me through ',
      'how do ',
      'how does ',
      'what is ',
    ];
    final lower = cleaned.toLowerCase();
    for (final prefix in prefixes) {
      if (lower.startsWith(prefix)) {
        cleaned = cleaned.substring(prefix.length).trim();
        break;
      }
    }
    cleaned = cleaned.replaceAll(
      RegExp(
        r'\s*(from zero|from scratch|step by step|in simple.*|in easy.*|quickly before finals|with diagrams|intuitively.*|without.*)\s*\??$',
        caseSensitive: false,
      ),
      '',
    );
    cleaned = cleaned.replaceAll(RegExp(r'\?+$'), '').trim();
    if (cleaned.isEmpty) return 'Your Custom Learning Goal';
    if (cleaned.length > 52) {
      cleaned = '${cleaned.substring(0, 49).trimRight()}...';
    }
    return cleaned[0].toUpperCase() + cleaned.substring(1);
  }

  MilestoneStep _calibrateStepForLevel({
    required MilestoneStep step,
    required String cleanLevel,
    required String defaultLevel,
    required String focusTitle,
    required bool isPreset,
  }) {
    final int chosenRank = _levelRank(cleanLevel);
    final int baseRank = _levelRank(_stripEmoji(defaultLevel));

    String description = step.description;
    bool isPrereq = step.isPrerequisite;
    String? prereqText = step.prerequisite;
    int minutes = step.estimatedMinutes;

    if (isPreset && cleanLevel != _stripEmoji(defaultLevel)) {
      if (cleanLevel == 'Middle School') {
        minutes = (minutes - 1).clamp(4, 7);
        if (step.index == 0) {
          isPrereq = true;
          prereqText =
              'Simplified for Middle School: turns $focusTitle into everyday analogies with zero heavy jargon.';
        }
        description =
            '$description (Explained with simple analogies & zero heavy math for Middle School.)';
      } else if (cleanLevel == 'General Curious') {
        minutes = (minutes - 1).clamp(4, 7);
        if (step.index == 0) {
          isPrereq = true;
          prereqText =
              'Jargon-free intuition warmup tailored for curious lifelong learners.';
        }
        description =
            '$description (Story-first, jargon-free perspective without homework drills.)';
      } else if (cleanLevel == 'High School') {
        if (chosenRank > baseRank) {
          minutes = (minutes + 1).clamp(5, 8);
          description =
              '$description Connects directly to High School equations, labeled graphs, and practice problems.';
        } else {
          description =
              '$description Focused on High School visual models, key formulas, and exam intuition.';
        }
      } else if (cleanLevel == 'Undergraduate') {
        if (chosenRank > baseRank) {
          minutes = (minutes + 2).clamp(6, 10);
          description =
              '$description Expanded to Undergraduate analytical models, formal notation, and worked derivations.';
        }
      } else if (cleanLevel == 'Graduate') {
        minutes = (minutes + (baseRank < 2 ? 3 : 2)).clamp(7, 12);
        description =
            '$description Rigorous Graduate treatment covering formal proofs, boundary edge cases, and current research.';
      }
    }

    return step.copyWith(
      description: description,
      isPrerequisite: isPrereq,
      prerequisite: prereqText,
      estimatedMinutes: minutes,
    );
  }

  MilestoneStep _buildDeepDiveCapstone({
    required int index,
    required String cleanLevel,
    required String focusTitle,
  }) {
    switch (cleanLevel) {
      case 'Middle School':
        return MilestoneStep(
          index: index,
          title: 'Hands-On Experiment & Challenge',
          description:
              'Try a safe, playful mini project or thought experiment that puts $focusTitle into action without scary math.',
          status: 'pending',
          estimatedMinutes: 7,
        );
      case 'High School':
        return MilestoneStep(
          index: index,
          title: 'Exam Problem Set & Synthesis',
          description:
              'Work through multi-step High School practice problems and connect every formula inside $focusTitle.',
          status: 'pending',
          estimatedMinutes: 8,
        );
      case 'General Curious':
        return MilestoneStep(
          index: index,
          title: 'Real-World Cases & Big Picture',
          description:
              'Connect $focusTitle to real-world breakthroughs, history, and how experts use it every day.',
          status: 'pending',
          estimatedMinutes: 8,
        );
      case 'Undergraduate':
        return MilestoneStep(
          index: index,
          title: 'Formal Derivations & Case Studies',
          description:
              'Explore analytical derivations, assumptions, and open-access university case studies on $focusTitle.',
          status: 'pending',
          estimatedMinutes: 10,
        );
      case 'Graduate':
      default:
        return MilestoneStep(
          index: index,
          title: 'Primary Papers (arXiv) & Proofs',
          description:
              'Inspect formal theorems, frontier edge cases, and peer-reviewed arXiv & OpenAlex literature on $focusTitle.',
          status: 'pending',
          estimatedMinutes: 12,
        );
    }
  }

  ({String focusTitle, String? prereqNote, List<MilestoneStep> steps})
  _buildRoadmapFromPrompt() {
    final cleanMode = _stripEmoji(_generatedMode);
    final cleanLevel = _stripEmoji(_generatedLevel);
    final normalizedPrompt = _activePrompt.trim().toLowerCase();

    _PromptPresetConfig? matched;
    for (final preset in _presets) {
      if (preset.fullPrompt.toLowerCase() == normalizedPrompt) {
        matched = preset;
        break;
      }
    }

    final List<MilestoneStep> levelAdaptedSteps;
    final String focusTitle;
    final String? prereqNote;
    final String presetDefaultLevel = matched?.defaultLevel ?? _generatedLevel;

    if (matched != null) {
      focusTitle = matched.focusSubject;
      prereqNote = cleanLevel == _stripEmoji(matched.defaultLevel)
          ? matched.prerequisiteReason
          : 'Re-calibrated from ${_stripEmoji(matched.defaultLevel)} framing to $cleanLevel depth in $cleanMode mode.';
      levelAdaptedSteps = matched.baseSteps
          .map(
            (step) => _calibrateStepForLevel(
              step: step,
              cleanLevel: cleanLevel,
              defaultLevel: presetDefaultLevel,
              focusTitle: focusTitle,
              isPreset: true,
            ),
          )
          .toList();
    } else {
      focusTitle = _extractReadableFocus(_activePrompt);
      final bool isYoungOrBeginner =
          _looksLikeStarterPrompt(_activePrompt) ||
          cleanLevel == 'Middle School' ||
          cleanLevel == 'High School' ||
          cleanLevel == 'General Curious';
      prereqNote = isYoungOrBeginner
          ? 'Detected foundational starting point for $cleanLevel — added an anchor prerequisite warmup step.'
          : 'Calibrated directly for $cleanLevel rigor in $cleanMode mode.';

      levelAdaptedSteps = [
        MilestoneStep(
          index: 0,
          title: isYoungOrBeginner
              ? 'Warmup: Core Foundations'
              : 'First Principles & Formal Scope',
          description: cleanLevel == 'Middle School'
              ? 'Start with simple everyday examples so "$focusTitle" makes immediate sense before any tricky words.'
              : 'Establish the essential vocabulary, mental model, and scope behind "$focusTitle" tailored to $cleanLevel learners.',
          isPrerequisite: isYoungOrBeginner,
          prerequisite: isYoungOrBeginner ? prereqNote : null,
          status: 'in_progress',
          estimatedMinutes: cleanLevel == 'Middle School' ? 4 : 5,
        ),
        MilestoneStep(
          index: 1,
          title: cleanLevel == 'Middle School'
              ? 'How It Works with Fun Examples'
              : 'Core Mechanics & Guided Breakdown',
          description: cleanLevel == 'Graduate' || cleanLevel == 'Undergraduate'
              ? 'Analyze formal mechanisms, equations, and structural principles governing $focusTitle.'
              : 'Walk through Socratic explanations and relatable analogies showing how $focusTitle works step by step.',
          status: 'pending',
          estimatedMinutes: cleanLevel == 'Middle School' ? 5 : 7,
        ),
        MilestoneStep(
          index: 2,
          title: 'Visual Flow & Timestamped Clips',
          description:
              'Reinforce key transitions with Mermaid diagrams and exact-timestamp curated YouTube explanations.',
          status: 'pending',
          estimatedMinutes: 6,
        ),
        MilestoneStep(
          index: 3,
          title: 'Applied Practice & Quick Quiz',
          description:
              'Check your understanding with $cleanLevel scenario questions derived from your roadmap (+10 XP accuracy bonus).',
          status: 'pending',
          estimatedMinutes: cleanLevel == 'Middle School' ? 5 : 6,
        ),
      ];
    }

    final List<MilestoneStep> finalSteps;
    if (cleanMode == 'Bite-Sized') {
      finalSteps = levelAdaptedSteps
          .take(3)
          .toList()
          .asMap()
          .entries
          .map(
            (e) => e.value.copyWith(
              index: e.key,
              status: e.key == 0 ? 'in_progress' : 'pending',
              estimatedMinutes: (e.value.estimatedMinutes - 2).clamp(3, 4),
            ),
          )
          .toList();
    } else if (cleanMode == 'Deep Dive') {
      finalSteps = levelAdaptedSteps
          .take(4)
          .toList()
          .asMap()
          .entries
          .map(
            (e) => e.value.copyWith(
              index: e.key,
              status: e.key == 0 ? 'in_progress' : 'pending',
              estimatedMinutes: (e.value.estimatedMinutes + 2).clamp(5, 12),
            ),
          )
          .toList();
      finalSteps.add(
        _buildDeepDiveCapstone(
          index: finalSteps.length,
          cleanLevel: cleanLevel,
          focusTitle: focusTitle,
        ),
      );
    } else {
      finalSteps = levelAdaptedSteps
          .take(4)
          .toList()
          .asMap()
          .entries
          .map(
            (e) => e.value.copyWith(
              index: e.key,
              status: e.key == 0 ? 'in_progress' : 'pending',
            ),
          )
          .toList();
    }

    return (
      focusTitle: focusTitle,
      prereqNote: cleanMode == 'Bite-Sized'
          ? 'Capped at ${finalSteps.length} crisp steps (<12 mins) for fast $cleanLevel revision.'
          : prereqNote,
      steps: finalSteps,
    );
  }

  String _modalitySummary() {
    final cleanMode = _stripEmoji(_generatedMode);
    final cleanLevel = _stripEmoji(_generatedLevel);
    if (cleanMode == 'Bite-Sized') {
      return '$cleanLevel • 1 Best Video Clip • Quick Quiz Checks';
    }
    if (cleanMode == 'Deep Dive') {
      return cleanLevel == 'Undergraduate' || cleanLevel == 'Graduate'
          ? '$cleanLevel • Derivations • arXiv & OpenAlex PDFs'
          : '$cleanLevel • Deep Walkthrough • Hands-On Challenge';
    }
    if (cleanLevel == 'Middle School' || cleanLevel == 'High School') {
      return '$cleanLevel • Up to 3 Video Clips • Everyday Analogies';
    }
    return '$cleanLevel • Mermaid Diagrams • 3 Timestamped Videos';
  }

  void _selectSuggestedPrompt(String selectedPrompt) {
    final normalized = selectedPrompt.trim().toLowerCase();
    _PromptPresetConfig? matched;
    for (final preset in _presets) {
      if (preset.fullPrompt.toLowerCase() == normalized) {
        matched = preset;
        break;
      }
    }
    setState(() {
      _draftPrompt = selectedPrompt;
      if (matched != null) {
        _draftLevel = matched.defaultLevel;
      }
    });
  }

  void _previewCustomPrompt(String prompt, String mode, String level) {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) return;

    _generationTimer?.cancel();
    final int currentId = ++_generationId;

    setState(() {
      _activePrompt = trimmed;
      _draftPrompt = trimmed;
      _draftMode = mode;
      _draftLevel = level;
      _generatedMode = mode;
      _generatedLevel = level;
      _activeStepIndex = 0;
      _previewResourceTab = 0;
      _isLoadingMilestones = true;
      _hasGenerated = false;
    });

    _generationTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted || currentId != _generationId) return;
      setState(() {
        _isLoadingMilestones = false;
        _hasGenerated = true;
      });
      _revealController.forward(from: 0.0);
    });
  }

  void _launchInWorkspace() {
    final isAuthenticated = ref.read(
      authProvider.select((s) => s.isAuthenticated),
    );
    final promptText = _activePrompt.isNotEmpty
        ? _activePrompt
        : _draftPrompt.trim();
    final cleanMode = _stripEmoji(_generatedMode);
    final cleanLevel = _stripEmoji(_generatedLevel);

    final target =
        '/learning?prompt=${Uri.encodeComponent(promptText)}'
        '&mode=${Uri.encodeComponent(cleanMode)}'
        '&level=${Uri.encodeComponent(cleanLevel)}';

    if (isAuthenticated) {
      context.go(target);
    } else {
      context.go('/auth?redirect=${Uri.encodeComponent(target)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isAuthenticated = ref.watch(
      authProvider.select((s) => s.isAuthenticated),
    );
    final roadmap = _hasGenerated ? _buildRoadmapFromPrompt() : null;

    return Theme(
      data: AppTheme.darkTheme,
      child: Column(
        children: [
          const SectionBadgePill(label: 'LIVE WORKSPACE PREVIEW'),
          const SizedBox(height: 16),
          GradientText(
            'Describe What You Want to Learn—See Your Roadmap Live',
            style: (isMobile ? AppTextStyles.h3 : AppTextStyles.h2).copyWith(
              fontWeight: FontWeight.w900,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Text(
              'Type any topic from any field below—from programming languages, sciences, and math to AI, finance, and beyond—or try an example in Browse Suggested Topics. Our planner adapts milestones to your Mode and Education Level.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body1.copyWith(
                color: AppColors.darkPalette.textSecondary,
                fontSize: isMobile ? 14.5 : 16.5,
                height: 1.55,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Unified Prompt Composer + Live Milestone Roadmap Container
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1020),
            child: MouseRegion(
              onEnter: (_) => setState(() => _isContainerHovered = true),
              onExit: (_) => setState(() => _isContainerHovered = false),
              child: Container(
                width: double.infinity,
                margin: EdgeInsets.symmetric(
                  horizontal: isMobile ? 4 : 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xEC090A14),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.primary.withValues(
                      alpha: _isContainerHovered ? 0.65 : 0.42,
                    ),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(
                        alpha: _isContainerHovered ? 0.28 : 0.18,
                      ),
                      blurRadius: _isContainerHovered ? 48 : 38,
                      spreadRadius: _isContainerHovered ? 1 : 0,
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.55),
                      blurRadius: 34,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22.5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Top Zone: Interactive Workspace Prompt Composer
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          isMobile ? 16 : 26,
                          isMobile ? 16 : 20,
                          isMobile ? 16 : 26,
                          isMobile ? 14 : 16,
                        ),
                        child: JourneyPromptCard(
                          initialPrompt: _draftPrompt,
                          initialMode: _draftMode,
                          initialLevel: _draftLevel,
                          isMarketingMode: true,
                          embedded: true,
                          hintText:
                              'What do you want to learn? (e.g., Learn a programming language from zero, Quantum Physics, or Finance)',
                          submitButtonText: '✨ Generate Milestones',
                          compactSubmitButtonText: '✨ Preview',
                          suggestedPromptsLabel: 'Browse Suggested Topics',
                          suggestedPrompts: _presets
                              .map((p) => p.fullPrompt)
                              .toList(),
                          onSuggestedPromptSelected: _selectSuggestedPrompt,
                          onPromptChanged: (value) {
                            _draftPrompt = value;
                          },
                          onConfigChanged: (mode, level) {
                            setState(() {
                              _draftMode = mode;
                              _draftLevel = level;
                            });
                          },
                          onStartJourney: _previewCustomPrompt,
                        ),
                      ),

                      // Bottom Zone: Loader first, then animated milestone steps
                      AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: _isLoadingMilestones
                            ? _buildLoadingMilestonesSection(isMobile)
                            : (roadmap == null
                                  ? const SizedBox.shrink()
                                  : _buildGeneratedMilestonesSection(
                                      roadmap: roadmap,
                                      isMobile: isMobile,
                                      isAuthenticated: isAuthenticated,
                                    )),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnifiedDivider() {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.04),
            AppColors.primary.withValues(alpha: 0.30),
            AppColors.primaryPink.withValues(alpha: 0.22),
            Colors.white.withValues(alpha: 0.04),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingMilestonesSection(bool isMobile) {
    final cleanMode = _stripEmoji(_generatedMode);
    final cleanLevel = _stripEmoji(_generatedLevel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildUnifiedDivider(),
        Container(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 26,
            isMobile ? 18 : 22,
            isMobile ? 16 : 26,
            isMobile ? 18 : 24,
          ),
          color: Colors.white.withValues(alpha: 0.015),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppGradientSpinner(
                    size: 32,
                    strokeWidth: 2.6,
                    showSparkle: true,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Generating $cleanMode milestones for $cleanLevel...',
                      style: const TextStyle(
                        color: Color(0xFFE2E8F0),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: List.generate(
                  4,
                  (i) => Expanded(
                    child: Container(
                      height: 44,
                      margin: EdgeInsets.only(right: i < 3 ? 8 : 0),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                height: 86,
                decoration: BoxDecoration(
                  color: AppColors.darkPalette.surface.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGeneratedMilestonesSection({
    required ({
      String focusTitle,
      String? prereqNote,
      List<MilestoneStep> steps,
    })
    roadmap,
    required bool isMobile,
    required bool isAuthenticated,
  }) {
    final int safeActiveIdx = _activeStepIndex.clamp(
      0,
      roadmap.steps.length - 1,
    );
    final MilestoneStep activeStep = roadmap.steps[safeActiveIdx];
    final int totalMinutes = roadmap.steps.fold<int>(
      0,
      (sum, step) => sum + step.estimatedMinutes,
    );
    final bool hasPrerequisiteStep = roadmap.steps.any((s) => s.isPrerequisite);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hairline gradient connector separating input & live output
        _buildUnifiedDivider(),
        Container(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 26,
            isMobile ? 16 : 20,
            isMobile ? 16 : 26,
            isMobile ? 16 : 22,
          ),
          color: Colors.white.withValues(alpha: 0.015),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Roadmap Summary Header
              _FadeSlideReveal(
                animation: _revealController,
                begin: 0.0,
                end: 0.45,
                child: Builder(
                  builder: (context) {
                    final iconBox = Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.alt_route_rounded,
                        color: AppColors.blueLight,
                        size: 18,
                      ),
                    );

                    final titleColumn = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Generated Milestones: ${roadmap.focusTitle}',
                          style: const TextStyle(
                            color: Color(0xFFF8FAFC),
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${roadmap.steps.length} Steps • ~$totalMinutes mins • ${_modalitySummary()}',
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    );

                    final prereqPill = Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentAmber.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(9999),
                        border: Border.all(
                          color: AppColors.accentAmber.withValues(alpha: 0.35),
                        ),
                      ),
                      child: const Text(
                        'PREREQUISITE WARMUP',
                        style: TextStyle(
                          color: AppColors.accentAmber,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    );

                    if (isMobile) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (hasPrerequisiteStep) ...[
                            Align(
                              alignment: Alignment.topRight,
                              child: prereqPill,
                            ),
                            const SizedBox(height: 8),
                          ],
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              iconBox,
                              const SizedBox(width: 10),
                              Expanded(child: titleColumn),
                            ],
                          ),
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        iconBox,
                        const SizedBox(width: 10),
                        Expanded(child: titleColumn),
                        if (hasPrerequisiteStep) ...[
                          const SizedBox(width: 12),
                          prereqPill,
                        ],
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Real Interactive MilestoneRoadmapStepper Chevron Pipeline
              MilestoneRoadmapStepper(
                steps: roadmap.steps,
                activeIndex: safeActiveIdx,
                unlockAllForPreview: true,
                entranceAnimation: _revealController,
                onStepTapped: (index) {
                  setState(() => _activeStepIndex = index);
                },
              ),
              const SizedBox(height: 14),

              // Selected MilestoneStep Detail Card
              _FadeSlideReveal(
                animation: _revealController,
                begin: 0.25,
                end: 0.80,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.04),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    key: ValueKey(
                      '${roadmap.focusTitle}_step_${activeStep.index}_${_generatedMode}_$_generatedLevel',
                    ),
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.darkPalette.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'STEP ${activeStep.index + 1} OF ${roadmap.steps.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            if (activeStep.isPrerequisite)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppColors.amberGradient,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'PREREQ',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.schedule_rounded,
                                  size: 13,
                                  color: AppColors.blueLight,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '~${activeStep.estimatedMinutes} min milestone',
                                  style: const TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          activeStep.title,
                          style: const TextStyle(
                            color: Color(0xFFF8FAFC),
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          activeStep.description,
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 13.5,
                            height: 1.5,
                          ),
                        ),
                        if (activeStep.isPrerequisite &&
                            activeStep.prerequisite != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentAmber.withValues(
                                alpha: 0.10,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.accentAmber.withValues(
                                  alpha: 0.28,
                                ),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.tips_and_updates_rounded,
                                  size: 14,
                                  color: AppColors.accentAmber,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    activeStep.prerequisite!,
                                    style: const TextStyle(
                                      color: Color(0xFFFDE68A),
                                      fontSize: 12,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        _buildMiniWorkspacePreview(
                          activeStep: activeStep,
                          totalSteps: roadmap.steps.length,
                          isMobile: isMobile,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Bottom Conversion Bar Carrying Prompt Into /learning
              _FadeSlideReveal(
                animation: _revealController,
                begin: 0.42,
                end: 1.0,
                child: isMobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Tap any chevron step above to inspect it—or launch your full interactive session now.',
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          GradientButton(
                            text: isAuthenticated
                                ? 'Launch in Workspace →'
                                : 'Launch This Journey Free →',
                            height: 44,
                            borderRadius: BorderRadius.circular(9999),
                            onPressed: _launchInWorkspace,
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Text(
                              'Tap any chevron step above to inspect it—or launch this exact prompt in your interactive workspace.',
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          GradientButton(
                            text: isAuthenticated
                                ? 'Launch in Workspace →'
                                : 'Launch This Journey Free →',
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 22),
                            borderRadius: BorderRadius.circular(9999),
                            onPressed: _launchInWorkspace,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Compact replica of [SplitLearningWorkspace] showing the Socratic Tutor
  /// skeleton chat window (left 55%) and tabbed Learning Resources skeleton (right 45%).
  Widget _buildMiniWorkspacePreview({
    required MilestoneStep activeStep,
    required int totalSteps,
    required bool isMobile,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.darkPalette.workspaceBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: isMobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildMiniChatPanel(
                    activeStep: activeStep,
                    totalSteps: totalSteps,
                  ),
                  Divider(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                  _buildMiniResourcesPanel(),
                ],
              )
            : IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 55,
                      child: _buildMiniChatPanel(
                        activeStep: activeStep,
                        totalSteps: totalSteps,
                      ),
                    ),
                    VerticalDivider(
                      width: 1,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                    Expanded(flex: 45, child: _buildMiniResourcesPanel()),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildMiniChatPanel({
    required MilestoneStep activeStep,
    required int totalSteps,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header mirroring _TutorPanelHeader
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.darkPalette.topBarBackground,
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 11,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 7),
              const Text(
                'Socratic Tutor',
                style: TextStyle(
                  color: Color(0xFFF8FAFC),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: AppColors.accentGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                'Online',
                style: TextStyle(
                  color: AppColors.accentGreen,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.30),
                  ),
                ),
                child: Text(
                  'Step ${activeStep.index + 1}/$totalSteps',
                  style: const TextStyle(
                    color: AppColors.blueLight,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Body: 4 small skeleton chat bubbles (without text) + input bar skeleton
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSkeletonChatBubble(
                isTutor: true,
                lineWidths: const [1.0, 0.82, 0.56],
              ),
              const SizedBox(height: 8),
              _buildSkeletonChatBubble(
                isTutor: false,
                lineWidths: const [0.58, 0.36],
              ),
              const SizedBox(height: 8),
              _buildSkeletonChatBubble(
                isTutor: true,
                lineWidths: const [0.90, 0.64],
              ),
              const SizedBox(height: 8),
              _buildSkeletonChatBubble(
                isTutor: false,
                lineWidths: const [0.46],
              ),
              const SizedBox(height: 12),
              // Compact composer input skeleton
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.darkPalette.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildSkeletonBar(
                        widthFactor: 0.55,
                        height: 7,
                        alpha: 0.07,
                      ),
                    ),
                    Container(
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.primaryGradient,
                      ),
                      child: const Icon(
                        Icons.arrow_upward_rounded,
                        size: 11,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSkeletonChatBubble({
    required bool isTutor,
    required List<double> lineWidths,
  }) {
    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isTutor
            ? AppColors.darkPalette.surface
            : AppColors.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(10),
          topRight: const Radius.circular(10),
          bottomLeft: Radius.circular(isTutor ? 3 : 10),
          bottomRight: Radius.circular(isTutor ? 10 : 3),
        ),
        border: Border.all(
          color: isTutor
              ? Colors.white.withValues(alpha: 0.06)
              : AppColors.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < lineWidths.length; i++) ...[
            if (i > 0) const SizedBox(height: 5),
            _buildSkeletonBar(
              widthFactor: lineWidths[i],
              height: 6.5,
              color: isTutor ? Colors.white : AppColors.blueLight,
              alpha: isTutor ? 0.11 : 0.28,
            ),
          ],
        ],
      ),
    );

    if (isTutor) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 16,
            height: 16,
            margin: const EdgeInsets.only(top: 2, right: 7),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.18),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
              ),
            ),
            child: const Icon(
              Icons.auto_awesome,
              size: 9,
              color: AppColors.blueLight,
            ),
          ),
          Expanded(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: 0.86,
              child: bubble,
            ),
          ),
        ],
      );
    }

    return Align(
      alignment: Alignment.centerRight,
      child: FractionallySizedBox(
        alignment: Alignment.centerRight,
        widthFactor: 0.62,
        child: bubble,
      ),
    );
  }

  Widget _buildMiniResourcesPanel() {
    const tabs = [
      (
        index: 0,
        label: 'Videos',
        icon: Icons.play_circle_outline_rounded,
        color: AppColors.accentRose,
      ),
      (
        index: 1,
        label: 'Papers',
        icon: Icons.science_outlined,
        color: AppColors.blueLight,
      ),
      (
        index: 2,
        label: 'Quiz',
        icon: Icons.quiz_outlined,
        color: AppColors.accentGreen,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header mirroring _ResourcesPanelHeader
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.darkPalette.topBarBackground,
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.accentCyan.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Icon(
                  Icons.library_books_rounded,
                  size: 12,
                  color: AppColors.accentCyan,
                ),
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'Learning Resources',
                  style: TextStyle(
                    color: Color(0xFFF8FAFC),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),

        // 3 Segmented Tabs (Videos, Papers, Quiz) mirroring LearningResourcesPanel
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
          child: Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              color: AppColors.darkPalette.surface,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
            ),
            child: Row(
              children: [
                for (final tab in tabs)
                  Expanded(
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _previewResourceTab = tab.index),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _previewResourceTab == tab.index
                                ? tab.color.withValues(alpha: 0.14)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(7),
                            border: _previewResourceTab == tab.index
                                ? Border.all(
                                    color: tab.color.withValues(alpha: 0.35),
                                  )
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                tab.icon,
                                size: 12,
                                color: _previewResourceTab == tab.index
                                    ? tab.color
                                    : const Color(0xFF94A3B8),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  tab.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: _previewResourceTab == tab.index
                                        ? const Color(0xFFF8FAFC)
                                        : const Color(0xFF94A3B8),
                                    fontSize: 10.5,
                                    fontWeight: _previewResourceTab == tab.index
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Resource skeleton body (Video skeleton by default)
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
          child: _buildMiniResourceSkeletonBody(),
        ),
      ],
    );
  }

  Widget _buildMiniResourceSkeletonBody() {
    if (_previewResourceTab == 1) {
      // Compact Papers skeleton
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.darkPalette.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.blueLight.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(
                    Icons.article_outlined,
                    size: 11,
                    color: AppColors.blueLight,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildSkeletonBar(widthFactor: 0.78, height: 8),
                ),
              ],
            ),
            const SizedBox(height: 9),
            _buildSkeletonBar(widthFactor: 0.96, height: 6.5, alpha: 0.09),
            const SizedBox(height: 5),
            _buildSkeletonBar(widthFactor: 0.84, height: 6.5, alpha: 0.09),
            const SizedBox(height: 5),
            _buildSkeletonBar(widthFactor: 0.62, height: 6.5, alpha: 0.09),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildSkeletonPill(width: 54),
                const SizedBox(width: 6),
                _buildSkeletonPill(width: 44),
              ],
            ),
          ],
        ),
      );
    }

    if (_previewResourceTab == 2) {
      // Compact Quiz skeleton
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.darkPalette.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSkeletonBar(widthFactor: 0.88, height: 8),
            const SizedBox(height: 10),
            for (int i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accentGreen.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildSkeletonBar(
                        widthFactor: 0.72 - (i * 0.1),
                        height: 6.5,
                        alpha: 0.09,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    }

    // Default (tab 0): Video skeleton matching VideoCuratorShimmer
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkPalette.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail skeleton with play indicator
          Container(
            height: 86,
            width: double.infinity,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(9)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF151726), Color(0xFF1D2036)],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accentRose.withValues(alpha: 0.18),
                    border: Border.all(
                      color: AppColors.accentRose.withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    size: 18,
                    color: AppColors.roseLight,
                  ),
                ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Container(
                    width: 34,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Video metadata skeleton bars
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSkeletonBar(widthFactor: 0.88, height: 8),
                const SizedBox(height: 6),
                _buildSkeletonBar(widthFactor: 0.56, height: 7, alpha: 0.09),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildSkeletonPill(width: 58),
                    const SizedBox(width: 6),
                    _buildSkeletonPill(width: 44),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonBar({
    required double widthFactor,
    required double height,
    Color color = Colors.white,
    double alpha = 0.12,
  }) {
    return FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: color.withValues(alpha: alpha),
          borderRadius: BorderRadius.circular(height / 2),
        ),
      ),
    );
  }

  Widget _buildSkeletonPill({required double width}) {
    return Container(
      width: width,
      height: 14,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

/// Smoothly fades and slides a section into view over a curved sub-interval.
class _FadeSlideReveal extends StatelessWidget {
  final Animation<double> animation;
  final double begin;
  final double end;
  final Widget child;

  const _FadeSlideReveal({
    required this.animation,
    required this.begin,
    required this.end,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final double rawT = ((animation.value - begin) / (end - begin)).clamp(
          0.0,
          1.0,
        );
        final double t = Curves.easeOutCubic.transform(rawT);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1.0 - t) * 12.0),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
