/// Represents a single pedagogical step in the Quadratic Word Problems solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class QuadWordStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const QuadWordStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Context-Aware Word Problem Visualizer:
/// - diagramMode 0: English-to-Algebra Translation Pipeline (LaTeX table)
/// - diagramMode 1: Labelled Rectangle Area & Perimeter Diagram (CustomPainter)
/// - diagramMode 2: Two Poles with Cut-Off Ends Diagram (CustomPainter)
class QuadWordCanvasData {
  final int diagramMode; // 0: Table, 1: Rectangle, 2: Cut-Off Poles

  // Rectangle diagram data (diagramMode == 1)
  final String rectLengthLabel;
  final String rectBreadthLabel;
  final String rectAreaLabel;
  final String rectPerimLabel;

  // Cut-Off Poles diagram data (diagramMode == 2)
  final String pole1OrigLabel;
  final String pole2OrigLabel;
  final String poleCutLabel;
  final String pole1RemLabel;
  final String pole2RemLabel;

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String mainBoxLaTeX;
  final String bottomSummaryLaTeX;

  const QuadWordCanvasData({
    this.diagramMode = 0,
    this.rectLengthLabel = '',
    this.rectBreadthLabel = '',
    this.rectAreaLabel = '',
    this.rectPerimLabel = '',
    this.pole1OrigLabel = '',
    this.pole2OrigLabel = '',
    this.poleCutLabel = '',
    this.pole1RemLabel = '',
    this.pole2RemLabel = '',
    this.headerLaTeX = '',
    this.subHeaderLaTeX = '',
    this.card1Title = '',
    this.card1LaTeX = '',
    this.card2Title = '',
    this.card2LaTeX = '',
    this.card3Title = '',
    this.card3LaTeX = '',
    this.mainBoxLaTeX = '',
    this.bottomSummaryLaTeX = '',
  });
}

/// Pre-configured SS1 & WAEC quadratic word-problem preset for instant one-tap loading.
class QuadWordPreset {
  final String chipLabel;
  final int storyType;
  // 0: Sum & Product (supports scaled sum/product + optional follow-up subtraction e.g. bad oranges)
  // 1: Difference & Product (e.g. two pencils differ by 5 cm, product 66 cm²)
  // 2: Rectangle Area & Perimeter (e.g. swimming pool, table top)
  // 3: Difference & Sum of Squares (e.g. Anu & Sumbo ages)
  // 4: Difference & Difference of Squares (e.g. Moyo & Adamu heights)
  // 5: Cut-Off Poles (original product & present sum after cutting c from each)
  // 6: Number Sentence (a·x² + b·x = c·x + d, covers linear & quadratic number clues)
  final String val1;
  final String val2;
  final String val3;
  final String val4;
  final String val5;
  final String unit;
  final String contextName; // e.g. "Numbers", "Oranges", "Pencils", "Ages", "Heights"

  const QuadWordPreset({
    required this.chipLabel,
    required this.storyType,
    this.val1 = '',
    this.val2 = '',
    this.val3 = '',
    this.val4 = '',
    this.val5 = '',
    this.unit = '',
    this.contextName = 'Numbers',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class QuadWordResult {
  final int storyType;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<QuadWordStep> steps;
  final QuadWordCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const QuadWordResult({
    required this.storyType,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory QuadWordResult.error({
    required int storyType,
    required String message,
  }) {
    return QuadWordResult(
      storyType: storyType,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const QuadWordCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}