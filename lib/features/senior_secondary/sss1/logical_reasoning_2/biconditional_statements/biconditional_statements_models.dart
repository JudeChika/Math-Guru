/// Represents a single pedagogical step in the Biconditional Statements & Complex Truth Table solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class BiconditionalStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const BiconditionalStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for both Biconditional Visualizer Modes:
/// - mode == 0: Two-Way Bridge Diagram (`CustomPainter` showing P ──⇒── Q AND P ──⇐── Q + Twins Rule!)
/// - mode == 1: Overflow-Safe Colour-Coded Multi-Column Truth Table Matrix (2, 4, or 8 rows)
class BiconditionalCanvasData {
  final int mode; // 0: Two-Way Bridge Diagram, 1: Complex Compound Truth Table

  // Mode 0 (Two-Way Bridge Diagram)
  final String pSym;
  final String qSym;
  final String pTextPlain;
  final String qTextPlain;
  final bool pVal;
  final bool qVal;
  final bool fwdVal; // P ⇒ Q
  final bool bwdVal; // Q ⇒ P
  final bool finalVal; // P ⇔ Q
  final String twinsStatusPlain;

  // Mode 1 (Complex Compound Truth Table Matrix)
  final List<String> colHeadersLaTeX;
  final List<String> colHeadersPlain;
  final List<List<bool>> rows;
  final List<String> rowScenarios;
  final String classificationTag; // 'TAUTOLOGY', 'CONTRADICTION', 'CONTINGENCY'

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String bottomSummaryLaTeX;

  const BiconditionalCanvasData({
    this.mode = 0,
    this.pSym = 'P',
    this.qSym = 'Q',
    this.pTextPlain = '',
    this.qTextPlain = '',
    this.pVal = true,
    this.qVal = true,
    this.fwdVal = true,
    this.bwdVal = true,
    this.finalVal = true,
    this.twinsStatusPlain = '',
    this.colHeadersLaTeX = const [],
    this.colHeadersPlain = const [],
    this.rows = const [],
    this.rowScenarios = const [],
    this.classificationTag = 'CONTINGENCY',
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

/// Pre-configured SS1 & WAEC practice preset for instant one-tap loading.
class BiconditionalPreset {
  final String chipLabel;
  final int mode;
  // 0: Biconditional Builder & Truth Checker (P ⇔ Q)
  // 1: Complex Compound Expression Truth Table Builder (all 5 connectives!)
  final String pSym;
  final String qSym;
  final String pText;
  final String qText;
  final String pTruthChoice; // 'auto', 'T', 'F'
  final String qTruthChoice; // 'auto', 'T', 'F'
  final String exprRaw; // Mode 1 symbolic compound formula

  const BiconditionalPreset({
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

/// Holds the complete evaluated biconditional results, workings, steps, and visualizer state.
class BiconditionalResult {
  final int mode;
  final bool highlightSuccess;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<BiconditionalStep> steps;
  final BiconditionalCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const BiconditionalResult({
    required this.mode,
    required this.highlightSuccess,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory BiconditionalResult.error({
    required int mode,
    required String message,
  }) {
    return BiconditionalResult(
      mode: mode,
      highlightSuccess: false,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const BiconditionalCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}