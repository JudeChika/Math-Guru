/// Represents a single pedagogical step in the Elements (Membership & Cardinality) solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class SetElementsStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const SetElementsStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Membership Venn Diagram / Cardinality Visualizer.
class SetElementsCanvasData {
  final bool showMembershipVenn;
  final String setName;
  final List<String> setPreviewElements;
  final String testedElementLabel;
  final bool isMember; // true -> drawn INSIDE oval, false -> drawn OUTSIDE oval

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String mainBoxLaTeX;
  final String bottomSummaryLaTeX;

  const SetElementsCanvasData({
    this.showMembershipVenn = false,
    this.setName = 'A',
    this.setPreviewElements = const [],
    this.testedElementLabel = '',
    this.isMember = true,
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

/// Pre-configured practice & examination preset for instant one-tap loading.
class SetElementsPreset {
  final String chipLabel;
  final int mode;
  // 0: Membership Checker (∈ vs ∉) — Direct Roster OR Rule + Arithmetic Expression Evaluation!
  // 1: Cardinality Calculator n(A) — Direct Roster, Strict/Inclusive Integer Range, or Word Letters
  // 2: English Statement ↔ Symbolic Set Notation Translator
  final String input1;
  final String input2;
  final String input3;
  final String subOption;

  const SetElementsPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.input3 = '',
    this.subOption = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class SetElementsResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<SetElementsStep> steps;
  final SetElementsCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const SetElementsResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory SetElementsResult.error({
    required int mode,
    required String message,
  }) {
    return SetElementsResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const SetElementsCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}