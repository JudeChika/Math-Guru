/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Statistics (1) — Introduction (Raw Data, Arrays & Dot Plots) solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class StatIntroStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 concept/definition recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const StatIntroStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single row in the overflow-safe Data Types & Statistical Vocabulary Matrix
/// (Mode 3). Tapping any row loads a curated real-world classroom dataset!
class StatVocabRow {
  final String term;
  final String definition;
  final String classroomExample;
  final String sampleData;
  final int targetMode;

  const StatVocabRow({
    required this.term,
    required this.definition,
    required this.classroomExample,
    required this.sampleData,
    this.targetMode = 0,
  });
}

/// Visual board rendering style for the Interactive Statistics Intro Canvas.
enum StatIntroVisualKind {
  arrayBoard, // Displays Raw Data vs. Sorted Array colour-grouped tiles
  filterArrayBoard, // Displays Sorted Array with matching query tiles glowing green
  dotPlotBoard, // Displays a true number-line Dot Plot stacking one dot per observation
}

/// A single grouped value count used for Dot Plot columns & colour banding.
class StatValueBucket {
  final double value;
  final String label;
  final int count;
  final bool isMode;
  final bool isMin;
  final bool isMax;

  const StatValueBucket({
    required this.value,
    required this.label,
    required this.count,
    this.isMode = false,
    this.isMin = false,
    this.isMax = false,
  });
}

/// Complete scene specification for the Interactive Statistics Intro Canvas.
class StatIntroCanvasData {
  final int totalSteps;
  final StatIntroVisualKind visualKind;
  final String dataLabel;
  final List<double> rawValues;
  final List<double> sortedValues;
  final bool isDescendingDisplay;
  final double minVal;
  final double maxVal;
  final double rangeVal;

  /// Indices in [sortedValues] that match the active threshold filter (Mode 1).
  final Set<int> matchedSortedIndices;
  final String filterBadgeText;

  /// Distinct value counts for the Dot Plot board (Mode 2).
  final List<StatValueBucket> buckets;

  /// Step indices when specific visual layers spotlight during playback.
  final List<int> rawHighlightSteps;
  final List<int> extremesHighlightSteps;
  final List<int> sortedHighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const StatIntroCanvasData({
    this.totalSteps = 1,
    this.visualKind = StatIntroVisualKind.arrayBoard,
    this.dataLabel = 'Scores',
    this.rawValues = const [],
    this.sortedValues = const [],
    this.isDescendingDisplay = false,
    this.minVal = 0.0,
    this.maxVal = 0.0,
    this.rangeVal = 0.0,
    this.matchedSortedIndices = const {},
    this.filterBadgeText = '',
    this.buckets = const [],
    this.rawHighlightSteps = const [],
    this.extremesHighlightSteps = const [],
    this.sortedHighlightSteps = const [],
    this.headerLaTeX = '',
    this.subHeaderLaTeX = '',
    this.card1Title = '',
    this.card1LaTeX = '',
    this.card2Title = '',
    this.card2LaTeX = '',
    this.card3Title = '',
    this.card3LaTeX = '',
    this.bottomSummaryLaTeX = '',
  });
}

/// Pre-configured SS1 & WAEC Statistics Intro preset for instant 1-tap loading.
///
/// [introMode] mapping:
/// - `0`: Raw Data to Sorted Array Builder
///        `variant`: 0 = Ascending, 1 = Descending, 2 = Both Side-by-Side
/// - `1`: Array Query & Threshold Filter Studio
///        `variant`: 0 = At least k (≥ k), 1 = Greater than k (> k),
///                   2 = At most k (≤ k), 3 = Less than k (< k),
///                   4 = Between a & b (a ≤ x ≤ b), 5 = Exactly k (= k)
/// - `2`: Interactive Dot-Plot Visualizer (Bridge from Array to Frequency Table)
/// - `3`: Data Types & Statistical Vocabulary Explorer
class StatIntroPreset {
  final String chipLabel;
  final int introMode;
  final int variant;
  final String dataLabel;
  final String rawData;
  final String k1;
  final String k2;

  const StatIntroPreset({
    required this.chipLabel,
    required this.introMode,
    this.variant = 0,
    this.dataLabel = 'Values',
    this.rawData = '',
    this.k1 = '',
    this.k2 = '',
  });
}

/// Complete evaluated Statistics Introduction result.
class StatIntroResult {
  final int introMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<StatVocabRow> vocabRows;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<StatIntroStep> steps;
  final StatIntroCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const StatIntroResult({
    required this.introMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.vocabRows = const [],
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory StatIntroResult.error({
    required int introMode,
    required String message,
  }) {
    return StatIntroResult(
      introMode: introMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const StatIntroCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}