/// Represents a single pedagogical step in the Types of Sets solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class TypesOfSetsStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const TypesOfSetsStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Nested Subset Venn Diagram & Summary Visualizer.
class TypesOfSetsCanvasData {
  final bool showSubsetVenn;
  final String setAName;
  final String setBName;
  final List<String> onlyAElements; // Elements in A but not in B
  final List<String> bothElements; // Elements in both A and B (A ∩ B)
  final List<String> onlyBElements; // Elements in B but not in A (empty if B ⊂ A)
  final bool bIsSubsetOfA;
  final bool aEqualsB;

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

  const TypesOfSetsCanvasData({
    this.showSubsetVenn = false,
    this.setAName = 'A',
    this.setBName = 'B',
    this.onlyAElements = const [],
    this.bothElements = const [],
    this.onlyBElements = const [],
    this.bIsSubsetOfA = false,
    this.aEqualsB = false,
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
class TypesOfSetsPreset {
  final String chipLabel;
  final int mode;
  // 0: Equal (=) vs. Equivalent (↔) Set Comparator
  // 1: Subset Checker (B ⊂ A vs. B ⊄ A) with Live Nested Venn Diagram
  // 2: All Subsets & Power Set Generator (P(S), Total = 2^n)
  // 3: Set Classifier (Empty / Singleton / Finite / Infinite / Universal Set μ)
  final String input1;
  final String input2;
  final String input3;
  final String subOption;

  const TypesOfSetsPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.input3 = '',
    this.subOption = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class TypesOfSetsResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<TypesOfSetsStep> steps;
  final TypesOfSetsCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const TypesOfSetsResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory TypesOfSetsResult.error({
    required int mode,
    required String message,
  }) {
    return TypesOfSetsResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const TypesOfSetsCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}