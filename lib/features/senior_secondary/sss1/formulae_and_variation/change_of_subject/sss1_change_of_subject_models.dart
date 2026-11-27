/// Represents a single pedagogical step in the SS1 Change of Subject of Formulae solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class Sss1ChangeOfSubjectStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const Sss1ChangeOfSubjectStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Interactive Reverse-BODMAS Transformation Pipeline Visualizer.
class Sss1ChangeOfSubjectCanvasData {
  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String mainBoxLaTeX; // Step-by-Step Transformation Pipeline rendered via Math.tex
  final String bottomSummaryLaTeX;

  const Sss1ChangeOfSubjectCanvasData({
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
class Sss1ChangeOfSubjectPreset {
  final String chipLabel;
  final int mode;
  // 0: Linear, Bracketed & Fractional Formulae (Single Occurrence)
  // 1: Repeated Subject (Clear Fractions, Collect Terms & Factorise)
  // 2: Formulae Involving Squares & Square Roots
  // 3: Word Problems — Rearrange & Numerical Substitution (Exact Fractions & π = 22/7)
  final String formulaKey;
  final String targetSubject;
  final String customEquation;
  final String subValues; // e.g. "V=898 1/3, h=70, pi=22/7"

  const Sss1ChangeOfSubjectPreset({
    required this.chipLabel,
    required this.mode,
    this.formulaKey = '',
    required this.targetSubject,
    this.customEquation = '',
    this.subValues = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class Sss1ChangeOfSubjectResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<Sss1ChangeOfSubjectStep> steps;
  final Sss1ChangeOfSubjectCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const Sss1ChangeOfSubjectResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory Sss1ChangeOfSubjectResult.error({
    required int mode,
    required String message,
  }) {
    return Sss1ChangeOfSubjectResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const Sss1ChangeOfSubjectCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}