/// Represents a single pedagogical step in Menstrual Arithmetic (28-Day Cyclic Modeling).
class MenstrualStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const MenstrualStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Represents one complete menstrual cycle projection (Flow start, Flow end, Ovulation, Fertile window).
class MenstrualCycleEntry {
  final int cycleNumber;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime ovulationDay;
  final DateTime fertileStart;
  final DateTime fertileEnd;

  const MenstrualCycleEntry({
    required this.cycleNumber,
    required this.periodStart,
    required this.periodEnd,
    required this.ovulationDay,
    required this.fertileStart,
    required this.fertileEnd,
  });
}

/// Encapsulates visual elements for the Interactive 6-Month Cycle Calendar & Summary Visualizer.
class MenstrualCanvasData {
  final List<MenstrualCycleEntry> cycles;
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

  const MenstrualCanvasData({
    this.cycles = const [],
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

/// Pre-configured practice & examination preset.
class MenstrualPreset {
  final String chipLabel;
  final int startMonth; // 1..12
  final int startDay; // 1..31
  final int flowDays; // default 5
  final int cycleLength; // default 28
  final int numCycles; // default 6
  final bool inclusiveDay1Counting; // true matches 27-day interval (5 Jul -> 1 Aug -> 28 Aug -> 24 Sep...)

  const MenstrualPreset({
    required this.chipLabel,
    required this.startMonth,
    required this.startDay,
    this.flowDays = 5,
    this.cycleLength = 28,
    this.numCycles = 7,
    this.inclusiveDay1Counting = true,
  });
}

/// Holds the complete evaluated results, workings, steps, and calendar chart data.
class MenstrualResult {
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<MenstrualStep> steps;
  final MenstrualCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const MenstrualResult({
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory MenstrualResult.error({required String message}) {
    return MenstrualResult(
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const MenstrualCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}