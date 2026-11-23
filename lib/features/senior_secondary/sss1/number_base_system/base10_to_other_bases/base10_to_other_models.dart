/// Represents a single pedagogical step in the Base 10 to Other Bases solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class Base10ToOtherStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const Base10ToOtherStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Represents one row in the Repeated Division Ladder (Integer Part Conversion).
class DivisionStepRow {
  final int dividend;
  final int divisor;
  final int quotient;
  final int remainder;
  final String digitChar;

  const DivisionStepRow({
    required this.dividend,
    required this.divisor,
    required this.quotient,
    required this.remainder,
    required this.digitChar,
  });
}

/// Represents one row in the Repeated Multiplication Table (Fractional Part Conversion).
class FractionMultStepRow {
  final String startFractionStr;
  final int targetBase;
  final String productStr;
  final int integerCarry;
  final String digitChar;
  final String nextFractionStr;

  const FractionMultStepRow({
    required this.startFractionStr,
    required this.targetBase,
    required this.productStr,
    required this.integerCarry,
    required this.digitChar,
    required this.nextFractionStr,
  });
}

/// Encapsulates all visual elements for the Interactive Division Ladder & Visualizer.
class Base10ToOtherCanvasData {
  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String mainBoxLaTeX; // Division Ladder / Fractional Table rendered via Math.tex
  final String bottomSummaryLaTeX;

  const Base10ToOtherCanvasData({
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

/// Pre-configured examination & practice preset for instant one-tap loading.
class Base10ToOtherPreset {
  final String chipLabel;
  final int mode;
  // 0: Whole Number Conversion (Base 10 -> Base 2 to 16 via Repeated Division)
  // 1: Decimal / Fractional Number Conversion (Base 10 -> Base 2 to 16 via Division + Multiplication)
  final String numberInput;
  final String targetBaseInput;
  final String precisionInput;

  const Base10ToOtherPreset({
    required this.chipLabel,
    required this.mode,
    required this.numberInput,
    required this.targetBaseInput,
    this.precisionInput = '6',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class Base10ToOtherResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<Base10ToOtherStep> steps;
  final Base10ToOtherCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const Base10ToOtherResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory Base10ToOtherResult.error({
    required int mode,
    required String message,
  }) {
    return Base10ToOtherResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const Base10ToOtherCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}