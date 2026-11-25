/// Represents a single pedagogical step in Antilogarithm Tables & Log Table Calculations.
class AntilogTablesStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const AntilogTablesStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Antilog Table Row / `No. | Log` Table Visualizer.
class AntilogTablesCanvasData {
  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String mainBoxLaTeX; // 4-Figure Antilog Row OR Authentic `No. | Log` Table via Math.tex
  final String bottomSummaryLaTeX;

  const AntilogTablesCanvasData({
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

/// Pre-configured practice & WAEC/SSCE examination preset.
class AntilogTablesPreset {
  final String chipLabel;
  final int mode;
  // 0: Pure Antilogarithm Table Lookup (antilog(L) = 10^L)
  // 1: Multiplication & Division Using `No. | Log` Tables
  // 2: Powers & Roots Using `No. | Log` Tables (a^n, q√a, q√(a^p))
  // 3: Combined Operations Using Multi-Column `No. | Log` Table (WAEC/SSCE Standard)
  final String input1;
  final String input2;
  final String input3;
  final String input4;
  final String subOption;

  const AntilogTablesPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.input3 = '',
    this.input4 = '',
    this.subOption = '',
  });
}

/// Holds the complete evaluated results, workings, steps, and `No. | Log` visualizer state.
class AntilogTablesResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<AntilogTablesStep> steps;
  final AntilogTablesCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const AntilogTablesResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory AntilogTablesResult.error({
    required int mode,
    required String message,
  }) {
    return AntilogTablesResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const AntilogTablesCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}