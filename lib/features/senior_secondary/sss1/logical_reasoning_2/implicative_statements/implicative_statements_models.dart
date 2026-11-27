/// Represents a single pedagogical step in the Implicative (Conditional) Statements solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class ImplicativeStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const ImplicativeStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for all 3 Implicative Visualizer Modes:
/// - mode == 0: Broken-Promise Arrow Visualizer (`CustomPainter` showing P ──⇒── Q & Promise Check)
/// - mode == 1: 4-Way Conditional Compass (`CustomPainter` linking Original ≡ Contrapositive & Converse ≡ Inverse)
/// - mode == 2: Colour-Coded Implication Truth Table Matrix
class ImplicativeCanvasData {
  final int mode; // 0: Promise Checker, 1: 4-Way Compass, 2: Custom Truth Table

  // Mode 0 (Broken-Promise Checker)
  final String pSym;
  final String qSym;
  final String pTextPlain;
  final String qTextPlain;
  final bool pVal;
  final bool qVal;
  final bool finalVal;
  final String promiseStatusPlain;

  // Mode 1 (4-Way Conditional Compass)
  final String originalPlain;
  final String conversePlain;
  final String inversePlain;
  final String contrapositivePlain;

  // Mode 2 (Truth Table Matrix)
  final List<String> colHeadersLaTeX;
  final List<String> colHeadersPlain;
  final List<List<bool>> rows;
  final List<String> rowScenarios;
  final int brokenRowIdx; // Row where T ⇒ F = F (if highlighting)

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String bottomSummaryLaTeX;

  const ImplicativeCanvasData({
    this.mode = 0,
    this.pSym = 'P',
    this.qSym = 'Q',
    this.pTextPlain = '',
    this.qTextPlain = '',
    this.pVal = true,
    this.qVal = true,
    this.finalVal = true,
    this.promiseStatusPlain = '',
    this.originalPlain = '',
    this.conversePlain = '',
    this.inversePlain = '',
    this.contrapositivePlain = '',
    this.colHeadersLaTeX = const [],
    this.colHeadersPlain = const [],
    this.rows = const [],
    this.rowScenarios = const [],
    this.brokenRowIdx = -1,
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

/// Pre-configured SS1 & WAEC examination preset for instant one-tap loading.
class ImplicativePreset {
  final String chipLabel;
  final int mode;
  // 0: Build & Evaluate P ⇒ Q (Antecedent, Consequent, Broken-Promise Check)
  // 1: Converse, Inverse & Contrapositive Lab (with Equivalence Truth Table)
  // 2: Custom Implication Truth Table Builder
  final String pSym;
  final String qSym;
  final String pText;
  final String qText;
  final String pTruthChoice; // 'auto', 'T', 'F'
  final String qTruthChoice; // 'auto', 'T', 'F'
  final String exprRaw; // Mode 2

  const ImplicativePreset({
    required this.chipLabel,
    required this.mode,
    this.pSym = 'P',
    this.qSym = 'Q',
    this.pText = '',
    this.qText = '',
    this.pTruthChoice = 'auto',
    this.qTruthChoice = 'auto',
    this.exprRaw = '',
  });
}

/// Holds the complete evaluated conditional results, workings, steps, and visualizer state.
class ImplicativeResult {
  final int mode;
  final bool highlightSuccess;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<ImplicativeStep> steps;
  final ImplicativeCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const ImplicativeResult({
    required this.mode,
    required this.highlightSuccess,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory ImplicativeResult.error({
    required int mode,
    required String message,
  }) {
    return ImplicativeResult(
      mode: mode,
      highlightSuccess: false,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const ImplicativeCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}