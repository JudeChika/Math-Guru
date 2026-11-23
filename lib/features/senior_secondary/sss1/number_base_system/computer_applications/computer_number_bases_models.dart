/// Represents a single pedagogical step in Computer Applications of Number Bases.
class ComputerBaseStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const ComputerBaseStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Computer Systems Visualizer.
class ComputerBaseCanvasData {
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
  final int? previewColorArgb; // Optional RGB preview swatch for Hex Color mode

  const ComputerBaseCanvasData({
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
    this.previewColorArgb,
  });
}

/// Pre-configured exam & ICT practice preset.
class ComputerBasePreset {
  final String chipLabel;
  final int mode;
  // 0: Fast Binary <-> Octal (3-Bit) & Hex (4-Bit) Grouping
  // 1: Storage Units (Bits, Nibbles, Bytes, KB, MB, GB)
  // 2: ASCII Text -> 8-Bit Binary & Hexadecimal
  // 3: Logic Gates & Truth Tables (AND, OR, NOT, NAND, NOR, XOR)
  // 4: 8-Bit 1's & 2's Complement OR RGB Hex Color Inspector
  final String input1;
  final String input2;
  final String subOption;

  const ComputerBasePreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.subOption = '',
  });
}

/// Holds the complete evaluated results, workings, steps, and visualizer state.
class ComputerBaseResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<ComputerBaseStep> steps;
  final ComputerBaseCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const ComputerBaseResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory ComputerBaseResult.error({
    required int mode,
    required String message,
  }) {
    return ComputerBaseResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const ComputerBaseCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}