/// Represents a single pedagogical step in Application of Logarithms to Capital Markets.
class CapitalMarketsStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const CapitalMarketsStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Financial `No. | Log` Table Visualizer.
class CapitalMarketsCanvasData {
  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String mainBoxLaTeX; // Authentic `No. | Log` Financial Table rendered via Math.tex
  final String bottomSummaryLaTeX;

  const CapitalMarketsCanvasData({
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

/// Pre-configured practice & examination preset for Capital Market problems.
class CapitalMarketsPreset {
  final String chipLabel;
  final int mode;
  // 0: Investment Time via Simple Interest & Log Tables (T = 100I / PR)
  // 1: Share Trading — Total Value, Profit / Loss & Gifted Shares (No. | Log Tables)
  // 2: Shares Purchased & Total Dividend Received
  // 3: Debenture Stock Cost & Annual Return
  final String input1;
  final String input2;
  final String input3;
  final String input4;
  final String currency;

  const CapitalMarketsPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.input3 = '',
    this.input4 = '',
    this.currency = '₦',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class CapitalMarketsResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<CapitalMarketsStep> steps;
  final CapitalMarketsCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const CapitalMarketsResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory CapitalMarketsResult.error({
    required int mode,
    required String message,
  }) {
    return CapitalMarketsResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const CapitalMarketsCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}