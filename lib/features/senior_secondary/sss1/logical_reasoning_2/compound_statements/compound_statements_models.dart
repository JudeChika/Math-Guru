/// Represents a single pedagogical step in the Compound Statements analyzer/builder.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class CompoundStatementStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const CompoundStatementStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Interactive Sentence Splitter / Bridge Diagram (`CustomPainter`).
class CompoundStatementCanvasData {
  final bool isCompound;
  final String fullSentencePlain;
  final String connectiveWordPlain; // e.g. "and", "but", "or", "if ... then", "if and only if", "neither ... nor"
  final String connectiveSymbolPlain; // e.g. "∧", "∨", "⇒", "⇔", "None"
  final String connectiveNamePlain; // e.g. "Conjunction (AND)"
  final String sub1Symbol; // e.g. "P"
  final String sub1Plain;
  final String sub2Symbol; // e.g. "Q"
  final String sub2Plain;
  final String restoredSubjectNote; // Non-empty when an implied subject was restored (e.g. "[She] restored!")
  final String symbolicFormulaPlain; // e.g. "P ∧ Q" or "(~P) ∨ (~Q)"

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String bottomSummaryLaTeX;

  const CompoundStatementCanvasData({
    this.isCompound = true,
    this.fullSentencePlain = '',
    this.connectiveWordPlain = '',
    this.connectiveSymbolPlain = '',
    this.connectiveNamePlain = '',
    this.sub1Symbol = 'P',
    this.sub1Plain = '',
    this.sub2Symbol = 'Q',
    this.sub2Plain = '',
    this.restoredSubjectNote = '',
    this.symbolicFormulaPlain = '',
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
class CompoundStatementPreset {
  final String chipLabel;
  final int mode; // 0: Decompose (Split) Sentence, 1: Combine Two Simple Statements
  final String sentence; // Mode 0
  final String sub1; // Mode 1
  final String sub2; // Mode 1
  final String connectiveKey; // 'and', 'but', 'or', 'implies', 'iff'
  final String sym1;
  final String sym2;

  const CompoundStatementPreset({
    required this.chipLabel,
    required this.mode,
    this.sentence = '',
    this.sub1 = '',
    this.sub2 = '',
    this.connectiveKey = 'and',
    this.sym1 = 'P',
    this.sym2 = 'Q',
  });
}

/// Holds the complete classification, substatements, formal workings, steps, and diagram state.
class CompoundStatementResult {
  final int mode;
  final bool isCompound;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<CompoundStatementStep> steps;
  final CompoundStatementCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const CompoundStatementResult({
    required this.mode,
    required this.isCompound,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory CompoundStatementResult.error({
    required int mode,
    required String message,
  }) {
    return CompoundStatementResult(
      mode: mode,
      isCompound: false,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const CompoundStatementCanvasData(isCompound: false),
      valid: false,
      errorMessage: message,
    );
  }
}