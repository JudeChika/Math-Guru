/// Represents a single pedagogical step in the Simple Statements classifier.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class SimpleStatementStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const SimpleStatementStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Interactive 3-Gate Statement Filter Flowchart
/// (Single Mode) or the Textbook Classification Matrix (Batch Mode).
class SimpleStatementCanvasData {
  final bool isBatchMode;

  // Single-mode 3-Gate Flowchart data
  final String inputPreviewPlain;
  final bool gate1Pass; // Complete sentence or math relation?
  final String gate1Note;
  final bool gate2Pass; // Declaration (not question, command, wish, exclamation, opinion)?
  final String gate2Category;
  final bool gate3Pass; // Strictly True or False, not both?
  final String verdictBadge; // "LOGICAL STATEMENT" or "NOT A STATEMENT"
  final String truthValueBadge; // "True (T)", "False (F)", "T or F (Context)", "N/A"

  // Batch-mode LaTeX table
  final String batchTableLaTeX;

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String bottomSummaryLaTeX;

  const SimpleStatementCanvasData({
    this.isBatchMode = false,
    this.inputPreviewPlain = '',
    this.gate1Pass = false,
    this.gate1Note = '',
    this.gate2Pass = false,
    this.gate2Category = '',
    this.gate3Pass = false,
    this.verdictBadge = '',
    this.truthValueBadge = 'N/A',
    this.batchTableLaTeX = '',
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
class SimpleStatementPreset {
  final String chipLabel;
  final String categoryTag;
  final bool isBatch;
  final String expression;
  final String symbolLetter;
  final List<String> batchItems;

  const SimpleStatementPreset({
    required this.chipLabel,
    required this.categoryTag,
    this.isBatch = false,
    this.expression = '',
    this.symbolLetter = 'p',
    this.batchItems = const [],
  });
}

/// Holds the complete classification verdict, formal workings, steps, and flowchart state.
class SimpleStatementResult {
  final bool isBatchMode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<SimpleStatementStep> steps;
  final SimpleStatementCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const SimpleStatementResult({
    required this.isBatchMode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory SimpleStatementResult.error({
    required bool isBatchMode,
    required String message,
  }) {
    return SimpleStatementResult(
      isBatchMode: isBatchMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const SimpleStatementCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}