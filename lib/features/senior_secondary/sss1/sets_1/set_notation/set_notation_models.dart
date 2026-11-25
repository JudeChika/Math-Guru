/// Represents a single pedagogical step in the Set Notation solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class SetNotationStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const SetNotationStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Interactive Single-Set Venn Diagram Painter & Summary Visualizer.
class SetNotationCanvasData {
  final bool showVennDiagram;
  final String setName;
  final List<String> vennElements;
  final bool isInfinite;
  final String? outlierElement; // Optional outlier drawn outside oval in Mode 2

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

  const SetNotationCanvasData({
    this.showVennDiagram = true,
    this.setName = 'A',
    this.vennElements = const [],
    this.isInfinite = false,
    this.outlierElement,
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

/// Pre-configured practice & examination preset for instant one-tap loading.
class SetNotationPreset {
  final String chipLabel;
  final int mode;
  // 0: Four-Way Set Representation Converter (Word <-> Roster <-> Set-Builder <-> Venn Diagram)
  // 1: Rule-to-Listing Generator (Divisibility, Parity, Primes, Squares, Calendar & Vowels)
  // 2: Odd-One-Out & Common Defining Property Analyzer
  final String input1;
  final String input2;
  final String input3;
  final String subOption;

  const SetNotationPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.input3 = '',
    this.subOption = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class SetNotationResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<SetNotationStep> steps;
  final SetNotationCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const SetNotationResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory SetNotationResult.error({
    required int mode,
    required String message,
  }) {
    return SetNotationResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const SetNotationCanvasData(showVennDiagram: false),
      valid: false,
      errorMessage: message,
    );
  }
}