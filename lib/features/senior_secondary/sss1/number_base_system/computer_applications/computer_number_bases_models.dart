/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Number Base Systems — Computer Applications of Number Bases solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class ComputerBaseStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const ComputerBaseStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single 3-bit (Octal) or 4-bit (Hex) grouping block for Mode 0.
class BitGroupBlock {
  final int groupIndex;
  final String bits; // e.g. "1011" or "110"
  final int decimalValue; // 0..7 or 0..15
  final String targetDigit; // e.g. "B" or "6"
  final bool hadPadding; // True on leftmost block if padded with leading zeros

  const BitGroupBlock({
    required this.groupIndex,
    required this.bits,
    required this.decimalValue,
    required this.targetDigit,
    this.hadPadding = false,
  });
}

/// A single encoded or decoded ASCII character byte (Mode 2).
class AsciiCharEntry {
  final String charDisplay; // Safe plain display (e.g. "M", "SPACE", "#")
  final int asciiCode; // 0..127 (or 0..255 extended)
  final String binary8Bit; // e.g. "01001101"
  final String hex2Digit; // e.g. "4D"

  const AsciiCharEntry({
    required this.charDisplay,
    required this.asciiCode,
    required this.binary8Bit,
    required this.hex2Digit,
  });
}

/// A single row of a Digital Logic Gate Truth Table (Mode 3).
class LogicTruthRow {
  final int inputA;
  final int? inputB; // null for single-input NOT gate
  final int outputY;

  const LogicTruthRow({
    required this.inputA,
    this.inputB,
    required this.outputY,
  });
}

/// Visual board rendering family for the Interactive Computer Systems Canvas.
enum ComputerBaseVisualKind {
  bitGroupingBoard, // Mode 0: Colour-coded 3-bit / 4-bit grouping brackets
  storageLadderBoard, // Mode 1: Binary powers-of-2 memory hierarchy (Bits → TB)
  asciiByteStreamBoard, // Mode 2: 8-bit character byte registers + Hex nibbles
  logicGateCircuitBoard, // Mode 3: Interactive IEEE/ANSI Logic Gate Schematic with live wires
  twosComplementBoard, // Mode 4A/B: Signed 8-bit register (-128, 64, 32, 16, 8, 4, 2, 1)
  rgbColorRegisterBoard, // Mode 4C: 24-bit True Color Swatch + R/G/B Bars & Binary Bytes
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class ComputerBaseCanvasData {
  final int totalSteps;
  final ComputerBaseVisualKind visualKind;

  // Mode 0: Bit grouping blocks
  final List<BitGroupBlock> bitGroups;
  final int groupSize; // 3 or 4
  final bool isExpandingToBinary;
  final int otherBase; // 8 or 16

  // Mode 1: Storage hierarchy ladder
  final String fromUnit;
  final String toUnit;
  final String inputStorageText;
  final String outputStorageText;
  final String totalBitsFormatted;

  // Mode 2: ASCII character byte stream
  final List<AsciiCharEntry> asciiEntries;
  final bool isAsciiDecoding;

  // Mode 3: Logic gate schematic
  final String gateType; // AND, OR, NOT, NAND, NOR, XOR
  final String booleanFormulaPlain;
  final List<LogicTruthRow> truthRows;

  // Mode 4A/B: 8-bit signed 2's complement register
  final String magBits8;
  final String onesCompBits8;
  final String twosCompBits8;
  final String finalSignedBits8;
  final int signedDecimalVal;
  final bool isTwosDecoding;

  // Mode 4C: 24-bit RGB Hex Color
  final int? previewColorArgb;
  final int redVal;
  final int greenVal;
  final int blueVal;
  final String hexColorClean;

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> stage1HighlightSteps;
  final List<int> stage2HighlightSteps;
  final List<int> stage3HighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const ComputerBaseCanvasData({
    this.totalSteps = 1,
    this.visualKind = ComputerBaseVisualKind.bitGroupingBoard,
    this.bitGroups = const [],
    this.groupSize = 4,
    this.isExpandingToBinary = false,
    this.otherBase = 16,
    this.fromUnit = 'KB',
    this.toUnit = 'Bits',
    this.inputStorageText = '',
    this.outputStorageText = '',
    this.totalBitsFormatted = '',
    this.asciiEntries = const [],
    this.isAsciiDecoding = false,
    this.gateType = 'AND',
    this.booleanFormulaPlain = 'Y = A · B',
    this.truthRows = const [],
    this.magBits8 = '00000000',
    this.onesCompBits8 = '11111111',
    this.twosCompBits8 = '00000000',
    this.finalSignedBits8 = '00000000',
    this.signedDecimalVal = 0,
    this.isTwosDecoding = false,
    this.previewColorArgb,
    this.redVal = 0,
    this.greenVal = 0,
    this.blueVal = 0,
    this.hexColorClean = '000000',
    this.stage1HighlightSteps = const [],
    this.stage2HighlightSteps = const [],
    this.stage3HighlightSteps = const [],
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

/// Pre-configured SS1 & ICT examination preset for instant 1-tap loading.
///
/// [mode] mapping:
/// - `0`: Fast 3-Bit / 4-Bit Grouping (`subOption`: `bin_to_hex`, `bin_to_oct`, `hex_to_bin`, `oct_to_bin`)
/// - `1`: Computer Memory & Storage Units (`input2`: fromUnit, `subOption`: toUnit — Bits..TB)
/// - `2`: ASCII Text ↔ 8-Bit Binary & Hex (`subOption`: `encode`, `decode_bin`, `decode_hex`)
/// - `3`: Interactive Digital Logic Gates & Truth Tables (`input1`: `AND`, `OR`, `NOT`, `NAND`, `NOR`, `XOR`)
/// - `4`: 8-Bit 2's Complement & RGB Hex Inspector (`subOption`: `twos_encode`, `twos_decode`, `rgb_hex`)
class ComputerBasePreset {
  final String chipLabel;
  final int mode;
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

/// Complete evaluated Number Bases in Computers result.
class ComputerBaseResult {
  final int mode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String infoNotice;
  final List<BitGroupBlock> bitGroups;
  final List<AsciiCharEntry> asciiEntries;
  final List<LogicTruthRow> truthRows;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<ComputerBaseStep> steps;
  final ComputerBaseCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const ComputerBaseResult({
    required this.mode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.infoNotice = '',
    this.bitGroups = const [],
    this.asciiEntries = const [],
    this.truthRows = const [],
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