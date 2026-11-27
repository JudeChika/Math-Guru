/// Represents a single pedagogical step in the Disjunction (∨) solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class DisjunctionStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const DisjunctionStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for all 3 Disjunction Visualizer Modes:
/// - mode == 0: Side-by-Side Inclusive (∨) vs. Exclusive (⊻) Comparator Matrix (Row 1 highlighted!)
/// - mode == 1: English ↔ Symbol Translation Diagram (`CustomPainter`)
/// - mode == 2: Colour-Coded 2-Variable (4-Row) or 3-Variable (8-Row) Truth Table & Law Prover
class DisjunctionCanvasData {
  final int mode; // 0: Inclusive vs Exclusive, 1: Translator Diagram, 2: Truth Table / Proof

  // Mode 0 & Mode 2 Matrix data
  final List<String> colHeadersLaTeX;
  final List<String> colHeadersPlain;
  final List<List<bool>> rows;
  final List<String> rowScenarios;
  final int highlightRowIdx; // e.g. 0 to glow Row 1 (T, T) where Inclusive vs Exclusive differ!
  final bool isProofMode;
  final bool proofPassed;
  final int lhsColIdx;
  final int rhsColIdx;

  // Mode 1 Translator Diagram data
  final String pSym;
  final String qSym;
  final String pTextPlain;
  final String qTextPlain;
  final String patternNamePlain;
  final String translatedEnglishPlain;
  final String symbolicPlain;
  final String trapNotePlain;

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String bottomSummaryLaTeX;

  const DisjunctionCanvasData({
    this.mode = 0,
    this.colHeadersLaTeX = const [],
    this.colHeadersPlain = const [],
    this.rows = const [],
    this.rowScenarios = const [],
    this.highlightRowIdx = -1,
    this.isProofMode = false,
    this.proofPassed = false,
    this.lhsColIdx = -1,
    this.rhsColIdx = -1,
    this.pSym = 'P',
    this.qSym = 'Q',
    this.pTextPlain = '',
    this.qTextPlain = '',
    this.patternNamePlain = '',
    this.translatedEnglishPlain = '',
    this.symbolicPlain = '',
    this.trapNotePlain = '',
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
class DisjunctionPreset {
  final String chipLabel;
  final int mode;
  // 0: Inclusive vs Exclusive Comparator
  // 1: English ↔ Symbol Translator (incl. "Neither ... nor ...")
  // 2: 2-Var / 3-Var Truth Table & Equivalence Law Prover
  final String pSym;
  final String qSym;
  final String pText;
  final String qText;
  final String disjKind; // 'compare', 'inclusive', 'exclusive' (Mode 0)
  final String patternKey; // 'or', 'notP_or_Q', 'P_or_notQ', 'notP_or_notQ', 'either_or', 'neither_nor' (Mode 1)
  final String exprLhs; // Mode 2 (e.g. "(P ∧ Q) ∨ (R ∧ P)" or "A ∨ B")
  final String exprRhs; // Mode 2 optional equivalence RHS (e.g. "~(~A ∧ ~B)")

  const DisjunctionPreset({
    required this.chipLabel,
    required this.mode,
    this.pSym = 'P',
    this.qSym = 'Q',
    this.pText = '',
    this.qText = '',
    this.disjKind = 'compare',
    this.patternKey = 'or',
    this.exprLhs = '',
    this.exprRhs = '',
  });
}

/// Holds the complete evaluated disjunction results, workings, steps, and visualizer state.
class DisjunctionResult {
  final int mode;
  final bool highlightSuccess;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<DisjunctionStep> steps;
  final DisjunctionCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const DisjunctionResult({
    required this.mode,
    required this.highlightSuccess,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory DisjunctionResult.error({
    required int mode,
    required String message,
  }) {
    return DisjunctionResult(
      mode: mode,
      highlightSuccess: false,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const DisjunctionCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}