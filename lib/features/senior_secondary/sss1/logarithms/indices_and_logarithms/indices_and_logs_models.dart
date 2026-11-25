/// Represents a single pedagogical step in the Relationship Between Indices & Logarithms solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class IndicesAndLogsStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const IndicesAndLogsStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Index <-> Logarithm Mapping Visualizer.
class IndicesAndLogsCanvasData {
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

  const IndicesAndLogsCanvasData({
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
class IndicesAndLogsPreset {
  final String chipLabel;
  final int mode;
  // 0: Express a Number in All Possible Index & Log Forms (e.g. 64 = 8^2 = 4^3 = 2^6)
  // 1: Convert Between Index Form & Logarithm Form (a^x = N <-> log_a N = x)
  // 2: Evaluate / Simplify log_a N Without Tables (whole, fraction, decimal bases/numbers)
  // 3: Solve Simple Unknowns in Logarithm Equations (log_a N = rhs)
  final String input1;
  final String input2;
  final String input3;
  final String subOption;

  const IndicesAndLogsPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.input3 = '',
    this.subOption = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class IndicesAndLogsResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<IndicesAndLogsStep> steps;
  final IndicesAndLogsCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const IndicesAndLogsResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory IndicesAndLogsResult.error({
    required int mode,
    required String message,
  }) {
    return IndicesAndLogsResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const IndicesAndLogsCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}