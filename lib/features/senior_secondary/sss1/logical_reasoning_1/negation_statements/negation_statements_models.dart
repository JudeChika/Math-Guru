/// Represents a single pedagogical step in the Negation of Logical Statements solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class NegationStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const NegationStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Context-Aware Negation Visualizer:
/// - showNumberLine == true: Number-Line Complement Diagram (open ○ vs filled ● circle!)
/// - showNumberLine == false: Truth-Flip Mirror Card (P  <-- ~ -->  ~P)
class NegationCanvasData {
  final bool showNumberLine;

  // Number-Line Complement Diagram data (e.g. x > 5 vs x <= 5, or x + 1 >= 4 => x >= 3 vs x < 3)
  final double boundaryValue;
  final String varSymbol;
  final String origInequalityPlain; // e.g. "x > 5" or "x ≥ 3"
  final String negInequalityPlain; // e.g. "x ≤ 5" or "x < 3"
  final bool origShadeRight; // true for >, >=; false for <, <=
  final bool origIncludeBoundary; // true for >=, <=; false for >, <

  // Truth-Flip Mirror Card data (verbal / quantifier / equality statements)
  final String symbolLetter;
  final String origStatementPlain;
  final String negStatementPlain;
  final String ruleBadgePlain;
  final String origTruthCode; // 'T', 'F', or 'T / F'
  final String negTruthCode; // 'F', 'T', or 'F / T'

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String bottomSummaryLaTeX;

  const NegationCanvasData({
    this.showNumberLine = false,
    this.boundaryValue = 0.0,
    this.varSymbol = 'x',
    this.origInequalityPlain = '',
    this.negInequalityPlain = '',
    this.origShadeRight = true,
    this.origIncludeBoundary = false,
    this.symbolLetter = 'P',
    this.origStatementPlain = '',
    this.negStatementPlain = '',
    this.ruleBadgePlain = '',
    this.origTruthCode = 'T / F',
    this.negTruthCode = 'F / T',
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
class NegationPreset {
  final String chipLabel;
  final int mode; // 0: English / Verbal Statement, 1: Math Relation / Inequality
  final String symbolLetter;
  // Mode 0 fields
  final String statementText;
  final bool avoidNot; // true: "without using the word 'not'"
  // Mode 1 fields
  final String mathLhs;
  final String mathOp; // '=', '≠', '>', '<', '≥', '≤', '∈', '∉'
  final String mathRhs;
  final String mathCondition; // optional e.g. "if x = 3"

  const NegationPreset({
    required this.chipLabel,
    required this.mode,
    this.symbolLetter = 'P',
    this.statementText = '',
    this.avoidNot = false,
    this.mathLhs = '',
    this.mathOp = '>',
    this.mathRhs = '',
    this.mathCondition = '',
  });
}

/// Holds the complete negated forms, workings, steps, and visualizer state.
class NegationResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<NegationStep> steps;
  final NegationCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const NegationResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory NegationResult.error({
    required int mode,
    required String message,
  }) {
    return NegationResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const NegationCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}