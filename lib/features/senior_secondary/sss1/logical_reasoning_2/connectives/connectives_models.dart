/// Represents a single pedagogical step in the Connectives & Conjunction solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class ConnectivesStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const ConnectivesStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for Connectives & Conjunction:
/// - mode == 0: Series Circuit Switch Truth-Gate (`CustomPainter` showing BOTH switches must close!)
/// - mode == 1: Colour-Coded Conjunction Truth Table Matrix (Tables 10.1, 10.2, ~P ∧ Q, etc.)
/// - mode == 2: Interactive 6-Connectives Reference Wallchart Card
class ConnectivesCanvasData {
  final int mode; // 0: Series Switch Gate, 1: Truth Table, 2: Reference Wallchart

  // Mode 0 (Series Circuit Switch Diagram)
  final String pSym;
  final String qSym;
  final String pLabelPlain;
  final String qLabelPlain;
  final bool pVal;
  final bool qVal;
  final bool effPVal; // After optional ~P
  final bool effQVal; // After optional ~Q
  final bool negP;
  final bool negQ;
  final bool negWhole;
  final bool finalResult;
  final String formulaPlain;

  // Mode 1 (Truth Table Matrix)
  final List<String> colHeadersLaTeX;
  final List<String> colHeadersPlain;
  final List<List<bool>> rows;
  final List<String> rowScenarios;

  // Mode 2 (Wallchart Box)
  final String wallchartBoxLaTeX;

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String bottomSummaryLaTeX;

  const ConnectivesCanvasData({
    this.mode = 0,
    this.pSym = 'P',
    this.qSym = 'Q',
    this.pLabelPlain = '',
    this.qLabelPlain = '',
    this.pVal = true,
    this.qVal = true,
    this.effPVal = true,
    this.effQVal = true,
    this.negP = false,
    this.negQ = false,
    this.negWhole = false,
    this.finalResult = true,
    this.formulaPlain = 'P ∧ Q',
    this.colHeadersLaTeX = const [],
    this.colHeadersPlain = const [],
    this.rows = const [],
    this.rowScenarios = const [],
    this.wallchartBoxLaTeX = '',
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
class ConnectivesPreset {
  final String chipLabel;
  final int mode; // 0: Concrete Conjunction Check, 1: Conjunction Truth Table, 2: 6-Connectives Wallchart
  final String pSym;
  final String qSym;
  final String pText;
  final String qText;
  final bool negP;
  final bool negQ;
  final bool negWhole;
  final String pTruthChoice; // 'auto', 'T', 'F'
  final String qTruthChoice; // 'auto', 'T', 'F'
  final String tableKey; // 'and', 'notAnd', 'notP_and_Q', 'P_and_notQ', 'notP_and_notQ'
  final String wallchartKey; // 'and', 'or', 'not', 'implies', 'iff', 'equiv'

  const ConnectivesPreset({
    required this.chipLabel,
    required this.mode,
    this.pSym = 'P',
    this.qSym = 'Q',
    this.pText = '',
    this.qText = '',
    this.negP = false,
    this.negQ = false,
    this.negWhole = false,
    this.pTruthChoice = 'auto',
    this.qTruthChoice = 'auto',
    this.tableKey = 'and',
    this.wallchartKey = 'and',
  });
}

/// Holds the complete evaluated conjunction results, workings, steps, and visualizer state.
class ConnectivesResult {
  final int mode;
  final bool highlightSuccess;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<ConnectivesStep> steps;
  final ConnectivesCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const ConnectivesResult({
    required this.mode,
    required this.highlightSuccess,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory ConnectivesResult.error({
    required int mode,
    required String message,
  }) {
    return ConnectivesResult(
      mode: mode,
      highlightSuccess: false,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const ConnectivesCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}