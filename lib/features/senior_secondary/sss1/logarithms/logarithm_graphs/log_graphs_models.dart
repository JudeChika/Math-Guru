/// Represents a single pedagogical step in Use of Graphs in Logarithms (y = 10^x).
class LogGraphStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const LogGraphStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive y = 10^x CustomPainter Graph.
class LogGraphCanvasData {
  final int mode; // 0: Find log10(y) from y-axis -> x-axis, 1: Find 10^x (antilog) from x-axis -> y-axis
  final double targetX; // Value on x-axis in [0, 1]
  final double targetY; // Value on y-axis in [1, 10]

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String bottomSummaryLaTeX;

  const LogGraphCanvasData({
    this.mode = 0,
    this.targetX = 0.301,
    this.targetY = 2.0,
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

/// Pre-configured practice & examination preset.
class LogGraphPreset {
  final String chipLabel;
  final int mode; // 0: Find log10(y), 1: Find 10^x (Antilog)
  final String valueInput;

  const LogGraphPreset({
    required this.chipLabel,
    required this.mode,
    required this.valueInput,
  });
}

/// Holds the complete evaluated results, workings, steps, and graph plotting state.
class LogGraphResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<LogGraphStep> steps;
  final LogGraphCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const LogGraphResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory LogGraphResult.error({
    required int mode,
    required String message,
  }) {
    return LogGraphResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const LogGraphCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}