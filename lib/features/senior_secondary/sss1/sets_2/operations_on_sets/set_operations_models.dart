/// Represents a single pedagogical step in the Operations on Sets solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class SetOperationsStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const SetOperationsStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates all visual data for the Interactive 2-Set & 3-Set Universal Venn Diagram Painters.
class SetOperationsCanvasData {
  final int vennType; // 0: 2-Set Venn in μ, 1: 3-Set Venn in μ, 2: Table Only

  // 2-Set Regions
  final String set1Name;
  final String set2Name;
  final String set3Name;
  final List<String> only1;
  final List<String> only2;
  final List<String> both12;
  final List<String> outsideAll;

  // Additional 3-Set Regions (Total 8 Disjoint Regions in μ)
  final List<String> only3;
  final List<String> only12Not3; // P ∩ Q ∩ R'
  final List<String> only13Not2; // P ∩ R ∩ Q'
  final List<String> only23Not1; // P' ∩ Q ∩ R
  final List<String> allThree; // P ∩ Q ∩ R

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

  const SetOperationsCanvasData({
    this.vennType = 0,
    this.set1Name = 'A',
    this.set2Name = 'B',
    this.set3Name = 'C',
    this.only1 = const [],
    this.only2 = const [],
    this.both12 = const [],
    this.outsideAll = const [],
    this.only3 = const [],
    this.only12Not3 = const [],
    this.only13Not2 = const [],
    this.only23Not1 = const [],
    this.allThree = const [],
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

/// Pre-configured practice & WAEC examination preset for instant one-tap loading.
class SetOperationsPreset {
  final String chipLabel;
  final int mode;
  // 0: 2-Set Operations (μ, A, B) — Union, Intersection, Disjoint, Complements & De Morgan's Laws
  // 1: 3-Set Operations (μ, P, Q, R) — Complete 8-Region Decomposition & Combined Operations
  // 2: Set-Builder Inequalities, Quadratic Roots & Distributive Law Proof (WAEC)
  final String universalInput;
  final String set1Input;
  final String set2Input;
  final String set3Input;
  final String setNames; // e.g. "A,B,C" or "P,Q,R"

  const SetOperationsPreset({
    required this.chipLabel,
    required this.mode,
    this.universalInput = '',
    required this.set1Input,
    required this.set2Input,
    this.set3Input = '',
    this.setNames = 'A,B,C',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and Venn visualizer state.
class SetOperationsResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<SetOperationsStep> steps;
  final SetOperationsCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const SetOperationsResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory SetOperationsResult.error({
    required int mode,
    required String message,
  }) {
    return SetOperationsResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const SetOperationsCanvasData(vennType: 2),
      valid: false,
      errorMessage: message,
    );
  }
}