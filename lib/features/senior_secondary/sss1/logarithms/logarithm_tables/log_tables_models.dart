/// Represents a single pedagogical step in Use of Logarithm Tables.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class LogTablesStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const LogTablesStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive 4-Figure Logarithm Table Row Visualizer.
class LogTablesCanvasData {
  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String mainBoxLaTeX; // Live 4-Figure Log Table Row (0-9 + Differences 1-9) rendered via Math.tex
  final String bottomSummaryLaTeX;

  const LogTablesCanvasData({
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
class LogTablesPreset {
  final String chipLabel;
  final int mode;
  // 0: Find Characteristic (Integer Part) — Both Subtraction & Standard Form Methods
  // 1: Full 4-Figure Logarithm Table Lookup (Characteristic + Mantissa + Mean Difference)
  final String numberInput;

  const LogTablesPreset({
    required this.chipLabel,
    required this.mode,
    required this.numberInput,
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class LogTablesResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<LogTablesStep> steps;
  final LogTablesCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const LogTablesResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory LogTablesResult.error({
    required int mode,
    required String message,
  }) {
    return LogTablesResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const LogTablesCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}