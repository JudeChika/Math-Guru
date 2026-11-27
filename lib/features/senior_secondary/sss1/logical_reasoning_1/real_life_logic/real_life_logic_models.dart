/// Represents a single pedagogical step in the Real-Life Logical Reasoning solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class RealLifeLogicStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const RealLifeLogicStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Context-Aware Real-Life Logic Visualizer:
/// - mode == 0: 3×3 Elimination Grid (Table 9.4) + "If... Then..." Branching Tree
/// - mode == 1: Venn / Euler Circle Diagram proving Deductive Validity or Fallacy
class RealLifeLogicCanvasData {
  final int mode; // 0: Elimination Grid & Branching Tree, 1: Venn / Euler Syllogism

  // Mode 0 (Elimination Grid & Solutions)
  final List<String> people;
  final List<String> items;
  final List<List<bool>> allowedGrid; // 3x3 matrix: true = ✓, false = ✗
  final List<List<int>> validAssignments; // each assignment[personIdx] = itemIdx
  final int startPersonIdx; // Most restricted person ("Best Clue First")

  // Mode 1 (Euler / Venn Syllogism Diagram)
  final bool isAllRule; // true: "All A are B" (nested), false: "No A is B" (disjoint)
  final String groupA;
  final String groupB;
  final String subjectX;
  final String premise2Key; // 'isA', 'notA', 'isB', 'notB'
  final String conclusionKey; // 'isA', 'notA', 'isB', 'notB'
  final bool isArgumentValid;
  final String forcedRegionTag; // e.g. 'insideA', 'insideB_outA', 'outsideB', 'ambiguous_all'
  final String counterexampleRegionTag; // where X can sit to break the conclusion

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String bottomSummaryLaTeX;

  const RealLifeLogicCanvasData({
    this.mode = 0,
    this.people = const [],
    this.items = const [],
    this.allowedGrid = const [],
    this.validAssignments = const [],
    this.startPersonIdx = 0,
    this.isAllRule = true,
    this.groupA = '',
    this.groupB = '',
    this.subjectX = '',
    this.premise2Key = 'isA',
    this.conclusionKey = 'isB',
    this.isArgumentValid = true,
    this.forcedRegionTag = '',
    this.counterexampleRegionTag = '',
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

/// Pre-configured SS1 & WAEC real-life logic preset for instant one-tap loading.
class RealLifeLogicPreset {
  final String chipLabel;
  final int mode; // 0: 3×3 Elimination Grid, 1: Deductive Syllogism

  // Mode 0 fields
  final List<String> people;
  final List<String> items;
  final List<List<bool>> grid;
  final List<String> clues;
  final bool distinctChoices;

  // Mode 1 fields
  final bool isAllRule; // true: "All A are B", false: "No A is B"
  final String groupA;
  final String groupB;
  final String subjectX;
  final String premise2Key; // 'isA', 'notA', 'isB', 'notB'
  final String conclusionKey; // 'isA', 'notA', 'isB', 'notB'

  const RealLifeLogicPreset({
    required this.chipLabel,
    required this.mode,
    this.people = const [],
    this.items = const [],
    this.grid = const [],
    this.clues = const [],
    this.distinctChoices = true,
    this.isAllRule = true,
    this.groupA = '',
    this.groupB = '',
    this.subjectX = '',
    this.premise2Key = 'isA',
    this.conclusionKey = 'isB',
  });
}

/// Holds the complete evaluated solutions, workings, steps, and visualizer state.
class RealLifeLogicResult {
  final int mode;
  final bool isSuccessVerdict; // true if >=1 valid grid option or valid syllogism
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<RealLifeLogicStep> steps;
  final RealLifeLogicCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const RealLifeLogicResult({
    required this.mode,
    required this.isSuccessVerdict,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory RealLifeLogicResult.error({
    required int mode,
    required String message,
  }) {
    return RealLifeLogicResult(
      mode: mode,
      isSuccessVerdict: false,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const RealLifeLogicCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}