import 'dart:math' as math;
import 'computer_number_bases_models.dart';

class ComputerNumberBasesLogic {
  static const String _hexDigits = '0123456789ABCDEF';

  // ===========================================================================
  // CURATED COMPUTER SCIENCE & SS1 EXAM PRESETS
  // ===========================================================================
  static const List<ComputerBasePreset> examPresets = [
    ComputerBasePreset(
      chipLabel: "Binary → Hex (4-Bit Grouping): 1101101011₂",
      mode: 0,
      input1: "1101101011",
      subOption: "bin_to_hex",
    ),
    ComputerBasePreset(
      chipLabel: "Binary → Octal (3-Bit Grouping): 101110110₂",
      mode: 0,
      input1: "101110110",
      subOption: "bin_to_oct",
    ),
    ComputerBasePreset(
      chipLabel: "Hex → Binary (4-Bit Expansion): 2F9₁₆",
      mode: 0,
      input1: "2F9",
      subOption: "hex_to_bin",
    ),
    ComputerBasePreset(
      chipLabel: "Storage Units: Convert 4 KB to Bits",
      mode: 1,
      input1: "4",
      input2: "KB",
      subOption: "Bits",
    ),
    ComputerBasePreset(
      chipLabel: "Storage Units: Convert 2 MB to Bytes",
      mode: 1,
      input1: "2",
      input2: "MB",
      subOption: "Bytes",
    ),
    ComputerBasePreset(
      chipLabel: "ASCII Text to Binary & Hex: \"MATH\"",
      mode: 2,
      input1: "MATH",
    ),
    ComputerBasePreset(
      chipLabel: "Logic Gate Truth Table: AND Gate",
      mode: 3,
      input1: "AND",
    ),
    ComputerBasePreset(
      chipLabel: "Logic Gate Truth Table: XOR Gate",
      mode: 3,
      input1: "XOR",
    ),
    ComputerBasePreset(
      chipLabel: "8-Bit 2's Complement: Negative Number -25",
      mode: 4,
      input1: "-25",
      subOption: "twos_comp",
    ),
    ComputerBasePreset(
      chipLabel: "RGB Hex Color Inspector: #4E5AE8",
      mode: 4,
      input1: "#4E5AE8",
      subOption: "rgb_hex",
    ),
  ];

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static ComputerBaseResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String subOption = '',
  }) {
    try {
      if (mode == 0) {
        return _solveBitGrouping(
          input1,
          subOption.isEmpty ? 'bin_to_hex' : subOption,
        );
      } else if (mode == 1) {
        return _solveStorageConversion(
          input1,
          input2.isEmpty ? 'KB' : input2,
          subOption.isEmpty ? 'Bits' : subOption,
        );
      } else if (mode == 2) {
        return _solveAsciiEncoding(input1);
      } else if (mode == 3) {
        return _solveLogicGate(input1.isEmpty ? 'AND' : input1);
      } else {
        final String trimmed = input1.trim();
        if (subOption == 'rgb_hex' || trimmed.startsWith('#')) {
          return _solveRgbHexInspector(trimmed);
        }
        return _solveTwosComplement(trimmed);
      }
    } catch (e) {
      return ComputerBaseResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your input and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: FAST BINARY <-> OCTAL (3-BIT) & BINARY <-> HEX (4-BIT) GROUPING
  // ===========================================================================
  static ComputerBaseResult _solveBitGrouping(String raw, String direction) {
    final String clean = raw.trim().toUpperCase().replaceAll(' ', '');
    if (clean.isEmpty) {
      throw const FormatException('Please enter a value to convert.');
    }

    if (direction == 'bin_to_hex' || direction == 'bin_to_oct') {
      if (!RegExp(r'^[01]+$').hasMatch(clean)) {
        throw const FormatException(
          'Binary numbers can only contain the digits 0 and 1.',
        );
      }
      final int groupSize = direction == 'bin_to_hex' ? 4 : 3;
      final int targetBase = direction == 'bin_to_hex' ? 16 : 8;
      final String targetName =
      direction == 'bin_to_hex' ? 'Hexadecimal (Base 16)' : 'Octal (Base 8)';

      final int rem = clean.length % groupSize;
      final int padCount = rem == 0 ? 0 : (groupSize - rem);
      final String padded = '${'0' * padCount}$clean';

      final List<String> groups = [];
      final List<String> convertedDigits = [];
      final List<String> groupStepsLaTeX = [];
      final List<String> groupStepsPlain = [];

      for (int i = 0; i < padded.length; i += groupSize) {
        final String g = padded.substring(i, i + groupSize);
        groups.add(g);
        final int val = int.parse(g, radix: 2);
        final String ch = _hexDigits[val];
        convertedDigits.add(ch);

        final List<String> weights = [];
        for (int b = 0; b < groupSize; b++) {
          final int bit = int.parse(g[b]);
          final int w = math.pow(2, groupSize - 1 - b).toInt();
          if (bit == 1) weights.add('$w');
        }
        final String weightSum = weights.isEmpty ? '0' : weights.join(' + ');
        groupStepsLaTeX.add(
          "\\bullet \\; \\mathbf{$g}_2 = $weightSum = ${val}_{10} = \\mathbf{$ch}_{$targetBase}",
        );
        groupStepsPlain.add(
          "• Group \$${g}_2 = $weightSum = ${val}_{10} = ${ch}_{$targetBase}\$",
        );
      }

      final String resultStr = convertedDigits.join();
      final String colSpec = List.filled(groups.length, 'c').join('|');
      final String tableLaTeX =
          "\\begin{array}{|l|$colSpec|} \\hline "
          "\\textbf{$groupSize-Bit Group} & ${groups.map((g) => '\\mathbf{$g}').join(' & ')} \\\\ \\hline "
          "\\textbf{Base 10 Value} & ${groups.map((g) => '${int.parse(g, radix: 2)}').join(' & ')} \\\\ \\hline "
          "\\textbf{Base $targetBase Digit} & ${convertedDigits.map((c) => '\\mathbf{$c}').join(' & ')} \\\\ \\hline "
          "\\end{array}";

      return ComputerBaseResult(
        mode: 0,
        finalAnswersLaTeX: {
          "Binary Input": "${clean}_2",
          "Padded ($groupSize-Bit Groups)": groups.join(' \\; '),
          "$targetName Answer": "\\mathbf{${resultStr}_{$targetBase}}",
        },
        workingsLaTeX: [
          "\\textbf{Fast Computer Conversion: } ${clean}_2 \\longrightarrow \\text{$targetName}",
          "\\text{Because } $targetBase = 2^{$groupSize}, \\text{ each Base-$targetBase digit maps to exactly } $groupSize \\text{ binary bits!}",
          "",
          "\\textbf{Step 1: Pad Left with Zeros to a Multiple of $groupSize Bits}",
          if (padCount > 0)
            "\\text{Add } $padCount \\text{ leading zero(s): } ${clean}_2 \\longrightarrow \\mathbf{${groups.join(' \\; ')}}\$"
                .replaceAll(r'$', '')
          else
            "\\text{Length (${clean.length}) is already a multiple of $groupSize: } \\mathbf{${groups.join(' \\; ')}}",
          "",
          "\\textbf{Step 2: Convert Each $groupSize-Bit Group Directly}",
          tableLaTeX,
          ...groupStepsLaTeX,
          "\\therefore \\; ${clean}_2 = \\mathbf{${resultStr}_{$targetBase}}",
        ],
        steps: [
          ComputerBaseStep(
            title:
            "Step 1: Use the Computer Grouping Rule (\$$targetBase = 2^{$groupSize}\$)",
            description:
            "• Since \$$targetBase = 2^{$groupSize}\$, computers convert Binary to $targetName directly by splitting the bits into groups of $groupSize from right to left (without going through Base 10).",
            mathLinesLaTeX: [
              "$targetBase = 2^{$groupSize} \\implies \\text{Group size} = $groupSize \\text{ bits}",
            ],
          ),
          ComputerBaseStep(
            title: "Step 2: Pad the Leftmost Group & Convert Every Group",
            description:
            "• ${padCount > 0 ? 'Add $padCount leading zero(s) to complete the leftmost group.' : 'No leading zeros needed.'}\n"
                "${groupStepsPlain.join('\n')}",
            mathLinesLaTeX: [tableLaTeX, ...groupStepsLaTeX],
          ),
          ComputerBaseStep(
            title: "Step 3: Combine the Converted Digits",
            description:
            "• Joining the digits from left to right gives \$${resultStr}_{$targetBase}\$.",
            mathLinesLaTeX: [
              "\\therefore \\; ${clean}_2 = \\mathbf{${resultStr}_{$targetBase}}",
            ],
          ),
        ],
        canvasData: ComputerBaseCanvasData(
          headerLaTeX:
          "\\text{$groupSize-Bit Computer Grouping: } ${clean}_2 \\longrightarrow \\mathbf{${resultStr}_{$targetBase}}",
          subHeaderLaTeX:
          "$targetBase = 2^{$groupSize} \\implies \\text{Each $groupSize-bit block becomes 1 Base-$targetBase digit}",
          card1Title: "Binary Bits",
          card1LaTeX: "${clean.length} \\text{ bits}",
          card2Title: "Block Size",
          card2LaTeX: "$groupSize \\text{ bits } (2^{$groupSize} = $targetBase)",
          card3Title: "Result",
          card3LaTeX: "\\mathbf{${resultStr}_{$targetBase}}",
          mainBoxLaTeX: tableLaTeX,
          bottomSummaryLaTeX:
          "\\therefore \\; ${clean}_2 = \\mathbf{${resultStr}_{$targetBase}}",
        ),
      );
    } else {
      // hex_to_bin or oct_to_bin
      final int sourceBase = direction == 'hex_to_bin' ? 16 : 8;
      final int groupSize = direction == 'hex_to_bin' ? 4 : 3;
      final List<String> binGroups = [];
      final List<String> expandLinesLaTeX = [];
      final List<String> expandPlain = [];

      for (int i = 0; i < clean.length; i++) {
        final String ch = clean[i];
        final int val = _hexDigits.indexOf(ch);
        if (val < 0 || val >= sourceBase) {
          throw FormatException("Invalid digit '$ch' for Base $sourceBase.");
        }
        final String bits = val.toRadixString(2).padLeft(groupSize, '0');
        binGroups.add(bits);
        expandLinesLaTeX.add(
          "\\bullet \\; \\mathbf{$ch}_{$sourceBase} = ${val}_{10} = \\mathbf{$bits}_2",
        );
        expandPlain.add("• \$${ch}_{$sourceBase} = ${val}_{10} = ${bits}_2\$");
      }

      final String fullBin = binGroups.join();
      final String trimmedBin = fullBin.replaceFirst(RegExp(r'^0+'), '');
      final String finalBin = trimmedBin.isEmpty ? '0' : trimmedBin;
      final String colSpec = List.filled(clean.length, 'c').join('|');
      final String tableLaTeX =
          "\\begin{array}{|l|$colSpec|} \\hline "
          "\\textbf{Base $sourceBase Digit} & ${clean.split('').map((c) => '\\mathbf{$c}').join(' & ')} \\\\ \\hline "
          "\\textbf{$groupSize-Bit Binary} & ${binGroups.map((b) => '\\mathbf{$b}').join(' & ')} \\\\ \\hline "
          "\\end{array}";

      return ComputerBaseResult(
        mode: 0,
        finalAnswersLaTeX: {
          "Source": "${clean}_{$sourceBase}",
          "Grouped Binary": binGroups.join(' \\; '),
          "Final Binary": "\\mathbf{${finalBin}_2}",
        },
        workingsLaTeX: [
          "\\textbf{Expand } ${clean}_{$sourceBase} \\textbf{ Directly to Binary ($groupSize Bits per Digit)}",
          tableLaTeX,
          ...expandLinesLaTeX,
          "\\therefore \\; ${clean}_{$sourceBase} = \\mathbf{${finalBin}_2}",
        ],
        steps: [
          ComputerBaseStep(
            title: "Step 1: Expand Each Base-$sourceBase Digit into $groupSize Bits",
            description: expandPlain.join('\n'),
            mathLinesLaTeX: [tableLaTeX, ...expandLinesLaTeX],
          ),
          ComputerBaseStep(
            title: "Step 2: Join All Bit Groups Together",
            description:
            "• Combine the $groupSize-bit groups left to right (dropping any unnecessary leading zeros) to get \$${finalBin}_2\$.",
            mathLinesLaTeX: [
              "\\therefore \\; ${clean}_{$sourceBase} = \\mathbf{${finalBin}_2}",
            ],
          ),
        ],
        canvasData: ComputerBaseCanvasData(
          headerLaTeX:
          "\\text{Direct Expansion: } ${clean}_{$sourceBase} \\longrightarrow \\mathbf{${finalBin}_2}",
          subHeaderLaTeX:
          "\\text{Each Base-$sourceBase digit expands into } $groupSize \\text{ binary bits } (2^{$groupSize} = $sourceBase)",
          card1Title: "Input",
          card1LaTeX: "${clean}_{$sourceBase}",
          card2Title: "Bits per Digit",
          card2LaTeX: "$groupSize \\text{ bits}",
          card3Title: "Binary Output",
          card3LaTeX: "\\mathbf{${finalBin}_2}",
          mainBoxLaTeX: tableLaTeX,
          bottomSummaryLaTeX:
          "\\therefore \\; ${clean}_{$sourceBase} = \\mathbf{${finalBin}_2}",
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 1: COMPUTER STORAGE UNIT CONVERSIONS (Bits, Nibbles, Bytes, KB, MB, GB)
  // ===========================================================================
  static double _bitsPerUnit(String unit) {
    switch (unit) {
      case 'Bits':
        return 1.0;
      case 'Nibbles':
        return 4.0;
      case 'Bytes':
        return 8.0;
      case 'KB':
        return 8.0 * 1024.0;
      case 'MB':
        return 8.0 * 1024.0 * 1024.0;
      case 'GB':
        return 8.0 * 1024.0 * 1024.0 * 1024.0;
      default:
        return 8.0;
    }
  }

  static String _powerOf2Notation(String unit) {
    switch (unit) {
      case 'Bits':
        return '2^0 \\text{ bits}';
      case 'Nibbles':
        return '2^2 = 4 \\text{ bits}';
      case 'Bytes':
        return '2^3 = 8 \\text{ bits}';
      case 'KB':
        return '2^{10} \\text{ bytes} = 2^{13} \\text{ bits}';
      case 'MB':
        return '2^{20} \\text{ bytes} = 2^{23} \\text{ bits}';
      case 'GB':
        return '2^{30} \\text{ bytes} = 2^{33} \\text{ bits}';
      default:
        return '2^3 \\text{ bits}';
    }
  }

  static String _cleanDouble(double v) {
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(6);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static ComputerBaseResult _solveStorageConversion(
      String rawVal,
      String fromUnit,
      String toUnit,
      ) {
    final double? val = double.tryParse(rawVal.trim().replaceAll(',', ''));
    if (val == null || val < 0) {
      throw const FormatException(
        'Please enter a valid non-negative storage value (e.g. 4 or 2.5).',
      );
    }

    final double fromBits = _bitsPerUnit(fromUnit);
    final double toBits = _bitsPerUnit(toUnit);
    final double totalBits = val * fromBits;
    final double resultVal = totalBits / toBits;

    final String valStr = _cleanDouble(val);
    final String bitsStr = _cleanDouble(totalBits);
    final String resStr = _cleanDouble(resultVal);

    final String refTableLaTeX =
        "\\begin{array}{|l|l|} \\hline "
        "\\textbf{Computer Storage Unit} & \\textbf{Binary (Base 2) Definition} \\\\ \\hline "
        "\\text{1 Nibble} & 4 \\text{ bits } (2^2) \\\\ \\hline "
        "\\text{1 Byte (B)} & 8 \\text{ bits } (2^3) \\\\ \\hline "
        "\\text{1 Kilobyte (KB)} & 1024 \\text{ bytes } (2^{10} \\text{ B}) \\\\ \\hline "
        "\\text{1 Megabyte (MB)} & 1024 \\text{ KB } (2^{20} \\text{ B}) \\\\ \\hline "
        "\\text{1 Gigabyte (GB)} & 1024 \\text{ MB } (2^{30} \\text{ B}) \\\\ \\hline "
        "\\end{array}";

    return ComputerBaseResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Input": "$valStr \\text{ $fromUnit}",
        "In Bits": "$bitsStr \\text{ bits}",
        "Converted ($toUnit)": "\\mathbf{$resStr \\text{ $toUnit}}",
      },
      workingsLaTeX: [
        "\\textbf{Convert } $valStr \\text{ $fromUnit} \\textbf{ to $toUnit}",
        refTableLaTeX,
        "",
        "\\textbf{Step 1: Express Both Units in Binary Bits}",
        "1 \\text{ $fromUnit} = ${_powerOf2Notation(fromUnit)}",
        "1 \\text{ $toUnit} = ${_powerOf2Notation(toUnit)}",
        "",
        "\\textbf{Step 2: Convert Input to Bits}",
        "$valStr \\text{ $fromUnit} = $valStr \\times ${_cleanDouble(fromBits)} = \\mathbf{$bitsStr \\text{ bits}}",
        "",
        "\\textbf{Step 3: Divide by Bits per $toUnit}",
        "\\frac{$bitsStr}{${_cleanDouble(toBits)}} = \\mathbf{$resStr \\text{ $toUnit}}",
      ],
      steps: [
        ComputerBaseStep(
          title: "Step 1: Recall Binary Powers of 2 in Computer Memory",
          description:
          "• Computers measure memory in powers of 2: \$1 \\text{ Byte} = 2^3 = 8 \\text{ bits}\$ and \$1 \\text{ KB} = 2^{10} = 1024 \\text{ bytes}\$.",
          mathLinesLaTeX: [refTableLaTeX],
        ),
        ComputerBaseStep(
          title: "Step 2: Convert $valStr $fromUnit to Bits & Then to $toUnit",
          description:
          "• Multiply by \$${_cleanDouble(fromBits)}\$ bits per $fromUnit to get $bitsStr bits, then divide by \$${_cleanDouble(toBits)}\$ bits per $toUnit.",
          mathLinesLaTeX: [
            "$valStr \\times ${_cleanDouble(fromBits)} = $bitsStr \\text{ bits}",
            "\\frac{$bitsStr}{${_cleanDouble(toBits)}} = \\mathbf{$resStr \\text{ $toUnit}}",
          ],
        ),
      ],
      canvasData: ComputerBaseCanvasData(
        headerLaTeX:
        "\\text{Computer Memory Units: } $valStr \\text{ $fromUnit} \\longrightarrow \\mathbf{$resStr \\text{ $toUnit}}",
        subHeaderLaTeX:
        "\\text{Based on Binary Powers of 2: } 2^3 = 8 \\text{ bits/byte}, \\; 2^{10} = 1024",
        card1Title: "From",
        card1LaTeX: "$valStr \\text{ $fromUnit}",
        card2Title: "Total Bits",
        card2LaTeX: "$bitsStr",
        card3Title: "Result",
        card3LaTeX: "\\mathbf{$resStr \\text{ $toUnit}}",
        mainBoxLaTeX: refTableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; $valStr \\text{ $fromUnit} = \\mathbf{$resStr \\text{ $toUnit}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 2: ASCII TEXT -> 8-BIT BINARY & HEXADECIMAL ENCODER
  // ===========================================================================
  static ComputerBaseResult _solveAsciiEncoding(String rawText) {
    final String text = rawText.trim();
    if (text.isEmpty) {
      throw const FormatException(
        'Please enter a short word or characters (e.g. MATH or GURU).',
      );
    }
    if (text.length > 10) {
      throw const FormatException(
        'Please enter up to 10 characters so every 8-bit binary byte displays clearly.',
      );
    }

    final List<String> rows = [];
    final List<String> binList = [];
    final List<String> hexList = [];
    final List<String> detailLaTeX = [];
    final List<String> detailPlain = [];

    for (int i = 0; i < text.length; i++) {
      final String ch = text[i];
      final int code = text.codeUnitAt(i);
      final String bin8 = code.toRadixString(2).padLeft(8, '0');
      final String hex2 = code.toRadixString(16).toUpperCase().padLeft(2, '0');
      binList.add(bin8);
      hexList.add(hex2);

      final String safeCh = ch == ' ' ? '\\text{SPACE}' : '\\text{$ch}';
      rows.add("$safeCh & ${code}_{10} & \\mathbf{${bin8}_2} & \\mathbf{${hex2}_{16}} \\\\ \\hline ");
      detailLaTeX.add(
        "\\bullet \\; \\text{'$ch'} \\longrightarrow \\text{ASCII } ${code}_{10} = \\mathbf{${bin8}_2} = \\mathbf{${hex2}_{16}}",
      );
      detailPlain.add(
        "• Character '$ch' has ASCII code \$${code}_{10} = ${bin8}_2 = ${hex2}_{16}\$.",
      );
    }

    final String asciiTableLaTeX =
        "\\begin{array}{|c|c|c|c|} \\hline "
        "\\textbf{Char} & \\textbf{ASCII (Base 10)} & \\textbf{8-Bit Binary (1 Byte)} & \\textbf{Hex (Base 16)} \\\\ \\hline "
        "${rows.join()}"
        "\\end{array}";

    return ComputerBaseResult(
      mode: 2,
      finalAnswersLaTeX: {
        "Text Input": "\\text{\"$text\"}",
        "Memory Size": "${text.length} \\text{ Bytes } (${text.length * 8} \\text{ bits})",
        "Hex Sequence": "\\mathbf{${hexList.join(' \\; ')}}",
      },
      workingsLaTeX: [
        "\\textbf{ASCII Computer Encoding for } \\text{\"$text\"}",
        asciiTableLaTeX,
        "",
        "\\textbf{Character-by-Character Conversion:}",
        ...detailLaTeX,
      ],
      steps: [
        ComputerBaseStep(
          title: "Step 1: Map Each Character to Its ASCII Base-10 Code",
          description:
          "• Computers store letters and symbols as numbers using the ASCII standard (1 character = 1 byte = 8 bits).",
          mathLinesLaTeX: detailLaTeX,
        ),
        ComputerBaseStep(
          title: "Step 2: Convert Each ASCII Code into 8-Bit Binary & 2-Digit Hex",
          description: detailPlain.join('\n'),
          mathLinesLaTeX: [asciiTableLaTeX],
        ),
      ],
      canvasData: ComputerBaseCanvasData(
        headerLaTeX: "\\text{ASCII Computer Encoding: \"}$text\\text{\" } (${text.length} \\text{ Bytes})",
        subHeaderLaTeX: "\\text{Each character occupies 1 Byte (8 bits) in computer memory}",
        card1Title: "Characters",
        card1LaTeX: "${text.length}",
        card2Title: "Total Bits",
        card2LaTeX: "${text.length * 8} \\text{ bits}",
        card3Title: "Hex Code",
        card3LaTeX: "\\mathbf{${hexList.join(' ')}}",
        mainBoxLaTeX: asciiTableLaTeX,
        bottomSummaryLaTeX:
        "\\text{Binary Stream: } ${binList.join(' \\; ')}",
      ),
    );
  }

  // ===========================================================================
  // MODE 3: BINARY SWITCHING LOGIC GATES & TRUTH TABLES
  // ===========================================================================
  static ComputerBaseResult _solveLogicGate(String gateRaw) {
    final String gate = gateRaw.trim().toUpperCase();
    final List<String> supported = ['AND', 'OR', 'NOT', 'NAND', 'NOR', 'XOR'];
    final String g = supported.contains(gate) ? gate : 'AND';

    String exprLaTeX;
    String ruleDesc;
    String tableLaTeX;

    if (g == 'NOT') {
      exprLaTeX = "Y = \\overline{A}";
      ruleDesc = "Inverts the binary input: 0 (OFF) becomes 1 (ON), and 1 (ON) becomes 0 (OFF).";
      tableLaTeX =
      "\\begin{array}{|c|c|} \\hline \\textbf{Input } A & \\textbf{Output } Y = \\overline{A} \\\\ \\hline 0 & \\mathbf{1} \\\\ \\hline 1 & \\mathbf{0} \\\\ \\hline \\end{array}";
    } else {
      final List<List<int>> inputs = [
        [0, 0],
        [0, 1],
        [1, 0],
        [1, 1],
      ];
      final StringBuffer sb = StringBuffer();
      switch (g) {
        case 'AND':
          exprLaTeX = "Y = A \\cdot B";
          ruleDesc = "Output is 1 (ON) ONLY when BOTH inputs A and B are 1 (ON).";
          break;
        case 'OR':
          exprLaTeX = "Y = A + B";
          ruleDesc = "Output is 1 (ON) if AT LEAST ONE input (A or B) is 1 (ON).";
          break;
        case 'NAND':
          exprLaTeX = "Y = \\overline{A \\cdot B}";
          ruleDesc = "Exact opposite of AND: output is 0 ONLY when both inputs are 1.";
          break;
        case 'NOR':
          exprLaTeX = "Y = \\overline{A + B}";
          ruleDesc = "Exact opposite of OR: output is 1 ONLY when both inputs are 0.";
          break;
        default: // XOR
          exprLaTeX = "Y = A \\oplus B";
          ruleDesc = "Exclusive OR: output is 1 ONLY when inputs A and B are DIFFERENT.";
          break;
      }

      sb.write(
          "\\begin{array}{|c|c|c|} \\hline \\textbf{Input } A & \\textbf{Input } B & \\textbf{Output } ($exprLaTeX) \\\\ \\hline ");
      for (final List<int> pair in inputs) {
        final int a = pair[0];
        final int b = pair[1];
        int out;
        if (g == 'AND') {
          out = (a == 1 && b == 1) ? 1 : 0;
        } else if (g == 'OR') {
          out = (a == 1 || b == 1) ? 1 : 0;
        } else if (g == 'NAND') {
          out = (a == 1 && b == 1) ? 0 : 1;
        } else if (g == 'NOR') {
          out = (a == 0 && b == 0) ? 1 : 0;
        } else {
          out = (a != b) ? 1 : 0;
        }
        sb.write("$a & $b & \\mathbf{$out} \\\\ \\hline ");
      }
      sb.write("\\end{array}");
      tableLaTeX = sb.toString();
    }

    return ComputerBaseResult(
      mode: 3,
      finalAnswersLaTeX: {
        "Logic Gate": "\\textbf{$g Gate}",
        "Boolean Expression": "\\mathbf{$exprLaTeX}",
        "Binary States": "0 = \\text{OFF}, \\; 1 = \\text{ON}",
      },
      workingsLaTeX: [
        "\\textbf{Binary Switching Circuit: $g Logic Gate}",
        "\\text{Boolean Formula: } \\mathbf{$exprLaTeX}",
        tableLaTeX,
      ],
      steps: [
        ComputerBaseStep(
          title: "Step 1: Understand Digital Binary States (\$0 = \\text{OFF}, \\; 1 = \\text{ON}\$)",
          description:
          "• Inside a computer processor, electrical switches exist in two states: Low voltage (\$0_2\$) and High voltage (\$1_2\$).\n"
              "• $g Gate Rule: $ruleDesc",
          mathLinesLaTeX: [exprLaTeX],
        ),
        ComputerBaseStep(
          title: "Step 2: Complete the Truth Table for All Input Combinations",
          description:
          "• For 2 binary inputs there are \$2^2 = 4\$ possible input combinations (00, 01, 10, 11).",
          mathLinesLaTeX: [tableLaTeX],
        ),
      ],
      canvasData: ComputerBaseCanvasData(
        headerLaTeX: "\\text{Computer Logic Gate: $g Gate } ($exprLaTeX)",
        subHeaderLaTeX: "\\text{$ruleDesc}",
        card1Title: "Gate Type",
        card1LaTeX: "\\mathbf{\\text{$g}}",
        card2Title: "Boolean Law",
        card2LaTeX: exprLaTeX,
        card3Title: "Combinations",
        card3LaTeX: g == 'NOT' ? "2^1 = 2" : "2^2 = 4",
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX: "\\text{Truth Table Verified for $g Logic Gate } \\checkmark",
      ),
    );
  }

  // ===========================================================================
  // MODE 4A: 8-BIT 1's & 2's COMPLEMENT (HOW COMPUTERS STORE NEGATIVE NUMBERS)
  // ===========================================================================
  static ComputerBaseResult _solveTwosComplement(String rawNum) {
    final int? n = int.tryParse(rawNum.trim());
    if (n == null || n < -128 || n > 127) {
      throw const FormatException(
        'For 8-bit signed 2\'s complement, please enter an integer between -128 and 127 (e.g. -25).',
      );
    }

    final int absVal = n.abs();
    final String magBin = absVal.toRadixString(2).padLeft(8, '0');
    final String onesComp =
    magBin.split('').map((b) => b == '0' ? '1' : '0').join();
    final int twosVal = (int.parse(onesComp, radix: 2) + 1) & 0xFF;
    final String twosComp = twosVal.toRadixString(2).padLeft(8, '0');
    final String final8Bit = n >= 0 ? magBin : twosComp;
    final String hexByte =
    int.parse(final8Bit, radix: 2).toRadixString(16).toUpperCase().padLeft(2, '0');

    final String tableLaTeX =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Step} & \\textbf{8-Bit Binary Representation} \\\\ \\hline "
        "\\text{Positive magnitude } |${n}| = ${absVal}_{10} & ${magBin}_2 \\\\ \\hline "
        "\\text{1's Complement (flip } 0 \\leftrightarrow 1\\text{)} & ${onesComp}_2 \\\\ \\hline "
        "\\text{2's Complement (add } +1_2\\text{)} & \\mathbf{${twosComp}_2} \\\\ \\hline "
        "\\textbf{Final Signed 8-Bit Byte for } $n & \\mathbf{${final8Bit}_2} \\; (${hexByte}_{16}) \\\\ \\hline "
        "\\end{array}";

    return ComputerBaseResult(
      mode: 4,
      finalAnswersLaTeX: {
        "Decimal Input": "${n}_{10}",
        "1's Complement": "${onesComp}_2",
        "8-Bit Signed (2's Comp)": "\\mathbf{${final8Bit}_2} \\; (${hexByte}_{16})",
      },
      workingsLaTeX: [
        "\\textbf{8-Bit Signed Binary Representation of } ${n}_{10}",
        tableLaTeX,
      ],
      steps: [
        ComputerBaseStep(
          title: "Step 1: Write Magnitude \$|$n| = $absVal\$ in 8-Bit Binary",
          description:
          "• Convert \$${absVal}_{10}\$ into binary and pad to 8 bits: \$${magBin}_2\$.",
          mathLinesLaTeX: ["${absVal}_{10} = ${magBin}_2"],
        ),
        ComputerBaseStep(
          title: "Step 2: Find 1's Complement (Flip Every Bit) & Add \$1_2\$",
          description: n < 0
              ? "• Invert every bit (\$0 \\to 1, \\; 1 \\to 0\$) to get 1's complement \$${onesComp}_2\$, then add \$1_2\$ to obtain the 2's complement \$${twosComp}_2\$."
              : "• Because $n is non-negative, its signed 8-bit form is simply \$${magBin}_2\$ (we also show its negative 2's complement \$${twosComp}_2\$ for comparison).",
          mathLinesLaTeX: [tableLaTeX],
        ),
      ],
      canvasData: ComputerBaseCanvasData(
        headerLaTeX: "\\text{8-Bit 2's Complement Representation: } ${n}_{10}",
        subHeaderLaTeX: "\\text{Leading sign bit = } ${final8Bit[0]} \\; (${final8Bit[0] == '1' ? 'Negative' : 'Positive'})",
        card1Title: "Magnitude",
        card1LaTeX: "${magBin}_2",
        card2Title: "1's Complement",
        card2LaTeX: "${onesComp}_2",
        card3Title: "8-Bit Result",
        card3LaTeX: "\\mathbf{${final8Bit}_2}",
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX: "\\therefore \\; ${n}_{10} = \\mathbf{${final8Bit}_2} \\; (${hexByte}_{16})",
      ),
    );
  }

  // ===========================================================================
  // MODE 4B: RGB HEXADECIMAL COLOR INSPECTOR (#RRGGBB -> R, G, B Binary & Base 10)
  // ===========================================================================
  static ComputerBaseResult _solveRgbHexInspector(String rawHex) {
    final String clean = rawHex.trim().replaceFirst('#', '').toUpperCase();
    if (!RegExp(r'^[0-9A-F]{6}$').hasMatch(clean)) {
      throw const FormatException(
        'Please enter a valid 6-digit Hex color code like #4E5AE8 or #FF8746.',
      );
    }

    final String rHex = clean.substring(0, 2);
    final String gHex = clean.substring(2, 4);
    final String bHex = clean.substring(4, 6);

    final int rVal = int.parse(rHex, radix: 16);
    final int gVal = int.parse(gHex, radix: 16);
    final int bVal = int.parse(bHex, radix: 16);

    final String rBin = rVal.toRadixString(2).padLeft(8, '0');
    final String gBin = gVal.toRadixString(2).padLeft(8, '0');
    final String bBin = bVal.toRadixString(2).padLeft(8, '0');

    final int argb = 0xFF000000 | (rVal << 16) | (gVal << 8) | bVal;

    final String tableLaTeX =
        "\\begin{array}{|l|c|c|c|} \\hline "
        "\\textbf{Channel} & \\textbf{Hex (Base 16)} & \\textbf{Decimal (0–255)} & \\textbf{8-Bit Binary (1 Byte)} \\\\ \\hline "
        "\\textbf{Red (R)} & ${rHex}_{16} & \\mathbf{$rVal} & ${rBin}_2 \\\\ \\hline "
        "\\textbf{Green (G)} & ${gHex}_{16} & \\mathbf{$gVal} & ${gBin}_2 \\\\ \\hline "
        "\\textbf{Blue (B)} & ${bHex}_{16} & \\mathbf{$bVal} & ${bBin}_2 \\\\ \\hline "
        "\\end{array}";

    return ComputerBaseResult(
      mode: 4,
      finalAnswersLaTeX: {
        "Hex Color": "\\textbf{\\#$clean}",
        "RGB (Base 10)": "\\mathbf{rgb($rVal, $gVal, $bVal)}",
        "Color Depth": "24 \\text{ bits } (3 \\text{ Bytes})",
      },
      workingsLaTeX: [
        "\\textbf{Hexadecimal Computer Color Breakdown: } \\textbf{\\#$clean}",
        tableLaTeX,
        "\\bullet \\text{ Red: } ${rHex}_{16} = (${_hexDigits.indexOf(rHex[0])} \\times 16^1) + (${_hexDigits.indexOf(rHex[1])} \\times 16^0) = \\mathbf{$rVal}",
        "\\bullet \\text{ Green: } ${gHex}_{16} = (${_hexDigits.indexOf(gHex[0])} \\times 16^1) + (${_hexDigits.indexOf(gHex[1])} \\times 16^0) = \\mathbf{$gVal}",
        "\\bullet \\text{ Blue: } ${bHex}_{16} = (${_hexDigits.indexOf(bHex[0])} \\times 16^1) + (${_hexDigits.indexOf(bHex[1])} \\times 16^0) = \\mathbf{$bVal}",
      ],
      steps: [
        ComputerBaseStep(
          title: "Step 1: Split the 6-Digit Hex Code into 3 Colour Bytes",
          description:
          "• Digital screens mix Red, Green, and Blue using 2 Hex digits (\$16^2 = 256\$ levels, 0 to 255) per channel: Red = \$${rHex}_{16}\$, Green = \$${gHex}_{16}\$, Blue = \$${bHex}_{16}\$.",
          mathLinesLaTeX: [tableLaTeX],
        ),
        ComputerBaseStep(
          title: "Step 2: Convert Each Channel from Base 16 to Base 10 & 8-Bit Binary",
          description:
          "• Evaluating each 2-digit Hex value gives \$rgb($rVal, $gVal, $bVal)\$ using 24 bits (3 Bytes) per pixel.",
          mathLinesLaTeX: [
            "\\textbf{\\#$clean} = \\mathbf{rgb($rVal, $gVal, $bVal)}",
          ],
        ),
      ],
      canvasData: ComputerBaseCanvasData(
        headerLaTeX: "\\text{Computer RGB Hex Color: \\#$clean} = rgb($rVal, $gVal, $bVal)",
        subHeaderLaTeX: "\\text{24-Bit True Color (3 Bytes = 256} \\times \\text{256} \\times \\text{256 = 16.7M colors)}",
        card1Title: "Red (${rHex}₁₆)",
        card1LaTeX: "${rVal}_{10}",
        card2Title: "Green (${gHex}₁₆)",
        card2LaTeX: "${gVal}_{10}",
        card3Title: "Blue (${bHex}₁₆)",
        card3LaTeX: "${bVal}_{10}",
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX: "\\text{Hex \\#$clean} \\iff rgb($rVal, $gVal, $bVal)",
        previewColorArgb: argb,
      ),
    );
  }
}