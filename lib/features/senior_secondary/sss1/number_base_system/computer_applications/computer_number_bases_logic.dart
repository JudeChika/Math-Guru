import '../../../../../core/widgets/math_input_kit.dart';
import 'computer_number_bases_models.dart';

class ComputerNumberBasesLogic {
  static const String _hexDigits = '0123456789ABCDEF';
  static const List<String> storageUnits = [
    'Bits',
    'Nibbles',
    'Bytes',
    'KB',
    'MB',
    'GB',
    'TB',
  ];
  static const List<String> logicGates = [
    'AND',
    'OR',
    'NOT',
    'NAND',
    'NOR',
    'XOR',
  ];

  // ===========================================================================
  // CURATED SS1 & ICT EXAM PRESETS (Zero textbook page numbers!)
  // ===========================================================================
  static const List<ComputerBasePreset> examPresets = [
    // Mode 0: Fast 3-Bit / 4-Bit Grouping
    ComputerBasePreset(
      chipLabel: "Binary → Hex (4-Bit): 1101101011₂ → 36B₁₆",
      mode: 0,
      input1: "1101101011",
      subOption: "bin_to_hex",
    ),
    ComputerBasePreset(
      chipLabel: "Binary → Octal (3-Bit): 101110110₂ → 566₈",
      mode: 0,
      input1: "101110110",
      subOption: "bin_to_oct",
    ),
    ComputerBasePreset(
      chipLabel: "Hex → Binary (4-Bit): 2F9₁₆ → 1011111001₂",
      mode: 0,
      input1: "2F9",
      subOption: "hex_to_bin",
    ),
    ComputerBasePreset(
      chipLabel: "Octal → Binary (3-Bit): 745₈ → 111100101₂",
      mode: 0,
      input1: "745",
      subOption: "oct_to_bin",
    ),

    // Mode 1: Storage Units (Exact BigInt Bits → TB)
    ComputerBasePreset(
      chipLabel: "Memory Units: 4 KB → 32,768 Bits",
      mode: 1,
      input1: "4",
      input2: "KB",
      subOption: "Bits",
    ),
    ComputerBasePreset(
      chipLabel: "Memory Units: 2 MB → 2,097,152 Bytes",
      mode: 1,
      input1: "2",
      input2: "MB",
      subOption: "Bytes",
    ),
    ComputerBasePreset(
      chipLabel: "Memory Units: 1 TB → 1,024 GB",
      mode: 1,
      input1: "1",
      input2: "TB",
      subOption: "GB",
    ),

    // Mode 2: Bidirectional ASCII Text ↔ Binary & Hex
    ComputerBasePreset(
      chipLabel: "ASCII Encode: \"MATH\" → Binary & Hex",
      mode: 2,
      input1: "MATH",
      subOption: "encode",
    ),
    ComputerBasePreset(
      chipLabel: "ASCII Decode Hex: 47 55 52 55 → \"GURU\"",
      mode: 2,
      input1: "47 55 52 55",
      subOption: "decode_hex",
    ),

    // Mode 3: Interactive Logic Gates
    ComputerBasePreset(
      chipLabel: "Logic Gate Circuit: AND Gate",
      mode: 3,
      input1: "AND",
    ),
    ComputerBasePreset(
      chipLabel: "Logic Gate Circuit: XOR Gate",
      mode: 3,
      input1: "XOR",
    ),
    ComputerBasePreset(
      chipLabel: "Logic Gate Circuit: NAND Gate",
      mode: 3,
      input1: "NAND",
    ),

    // Mode 4: Bidirectional 2's Complement & 24-Bit RGB Hex Color
    ComputerBasePreset(
      chipLabel: "8-Bit 2's Comp Encode: −25 → 11100111₂",
      mode: 4,
      input1: "-25",
      subOption: "twos_encode",
    ),
    ComputerBasePreset(
      chipLabel: "8-Bit 2's Comp Decode: 11100111₂ → −25₁₀",
      mode: 4,
      input1: "11100111",
      subOption: "twos_decode",
    ),
    ComputerBasePreset(
      chipLabel: "24-Bit RGB Hex Color: #4E5AE8",
      mode: 4,
      input1: "#4E5AE8",
      subOption: "rgb_hex",
    ),
  ];

  // ===========================================================================
  // EXACT BIGINT & SAFE LATEX HELPERS
  // ===========================================================================
  static BigInt _bigPow(int base, int exp) {
    BigInt res = BigInt.one;
    final BigInt b = BigInt.from(base);
    for (int i = 0; i < exp; i++) {
      res *= b;
    }
    return res;
  }

  static BigInt _bigGcd(BigInt a, BigInt b) {
    BigInt x = a.abs();
    BigInt y = b.abs();
    while (y != BigInt.zero) {
      final BigInt t = x % y;
      x = y;
      y = t;
    }
    return x == BigInt.zero ? BigInt.one : x;
  }

  /// Inserts clean thousands commas into a positive BigInt string (e.g. `2,097,152`).
  static String formatBigIntWithCommas(BigInt val) {
    final bool neg = val.isNegative;
    final String s = val.abs().toString();
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) out.write(',');
      out.write(s[i]);
    }
    return neg ? '-${out.toString()}' : out.toString();
  }

  /// Formats an exact rational `num / den` cleanly with commas on the integer
  /// part and up to [maxDec] trimmed fractional digits.
  static String _formatExactBigDecimal(BigInt num, BigInt den,
      {int maxDec = 6}) {
    final BigInt g = _bigGcd(num, den);
    final BigInt rn = num ~/ g;
    final BigInt rd = den ~/ g;
    final BigInt intPart = rn ~/ rd;
    BigInt rem = rn % rd;
    final String intStr = formatBigIntWithCommas(intPart);
    if (rem == BigInt.zero) return intStr;

    final StringBuffer frac = StringBuffer();
    final BigInt ten = BigInt.from(10);
    for (int i = 0; i < maxDec && rem != BigInt.zero; i++) {
      rem *= ten;
      frac.write((rem ~/ rd).toString());
      rem %= rd;
    }
    final String trimmed = frac.toString().replaceFirst(RegExp(r'0+$'), '');
    if (trimmed.isEmpty) return intStr;
    return rem == BigInt.zero ? '$intStr.$trimmed' : '$intStr.$trimmed…';
  }

  /// Safely escapes EVERY LaTeX metacharacter inside `\text{...}` so ASCII
  /// inputs like `%`, `_`, `#`, `&`, `$`, `{`, `}`, `\`, `^`, `~` NEVER crash `Math.tex`!
  static String escTexText(String s) {
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final String ch = s[i];
      switch (ch) {
        case '\\':
          out.write('BSLASH');
          break;
        case '{':
          out.write('\\{');
          break;
        case '}':
          out.write('\\}');
          break;
        case '&':
          out.write('\\&');
          break;
        case '%':
          out.write('\\%');
          break;
        case '_':
          out.write('\\_');
          break;
        case '#':
          out.write('\\#');
          break;
        case r'$':
          out.write('\\\$');
          break;
        case '^':
          out.write('CARET');
          break;
        case '~':
          out.write('TILDE');
          break;
        default:
          out.write(ch);
      }
    }
    return out.toString();
  }

  static String _richTitleToLaTeX(String title) {
    final String cleaned = title
        .replaceFirst(RegExp(r'^Step\s+\d+\s*:\s*'), '')
        .replaceFirst(RegExp(r'^Step\s+\d+\s+'), '')
        .trim();

    final RegExp mathReg = RegExp(r'\$([^$]+)\$');
    final RegExp symReg = RegExp(r'(→|↔|≈|−|×|÷|=|≠|≤|≥|✓)');
    final StringBuffer out = StringBuffer();
    int lastEnd = 0;

    void appendPlainChunk(String rawChunk) {
      if (rawChunk.isEmpty) return;
      int p = 0;
      for (final RegExpMatch sm in symReg.allMatches(rawChunk)) {
        if (sm.start > p) {
          final String sub = rawChunk.substring(p, sm.start);
          if (sub.isNotEmpty) out.write('\\text{${escTexText(sub)}}');
        }
        switch (sm.group(0)) {
          case '→':
            out.write(' \\to ');
            break;
          case '↔':
            out.write(' \\leftrightarrow ');
            break;
          case '≈':
            out.write(' \\approx ');
            break;
          case '−':
            out.write('-');
            break;
          case '×':
            out.write(' \\times ');
            break;
          case '÷':
            out.write(' \\div ');
            break;
          case '=':
            out.write(' = ');
            break;
          case '≠':
            out.write(' \\neq ');
            break;
          case '≤':
            out.write(' \\le ');
            break;
          case '≥':
            out.write(' \\ge ');
            break;
          case '✓':
            out.write(' \\checkmark ');
            break;
        }
        p = sm.end;
      }
      if (p < rawChunk.length) {
        final String tail = rawChunk.substring(p);
        if (tail.isNotEmpty) out.write('\\text{${escTexText(tail)}}');
      }
    }

    for (final RegExpMatch m in mathReg.allMatches(cleaned)) {
      if (m.start > lastEnd) {
        appendPlainChunk(cleaned.substring(lastEnd, m.start));
      }
      final String expr = m.group(1)!.trim();
      if (expr.isNotEmpty) out.write(expr);
      lastEnd = m.end;
    }
    if (lastEnd < cleaned.length) {
      appendPlainChunk(cleaned.substring(lastEnd));
    }
    return out.toString();
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<ComputerBaseStep> steps,
      List<String> summaryLines,
      ) {
    return [
      headerTex,
      for (final st in steps)
        '${st.stepNumber}. \\; ${_richTitleToLaTeX(st.title)}',
      '',
      ...summaryLines,
    ];
  }

  /// Evaluates any 1-input (`NOT`) or 2-input (`AND`, `OR`, `NAND`, `NOR`, `XOR`)
  /// logic gate cleanly.
  static int evalGate(String gate, int a, int b) {
    switch (gate) {
      case 'NOT':
        return a == 0 ? 1 : 0;
      case 'AND':
        return (a == 1 && b == 1) ? 1 : 0;
      case 'OR':
        return (a == 1 || b == 1) ? 1 : 0;
      case 'NAND':
        return (a == 1 && b == 1) ? 0 : 1;
      case 'NOR':
        return (a == 0 && b == 0) ? 1 : 0;
      default: // XOR
        return (a != b) ? 1 : 0;
    }
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static ComputerBaseResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String subOption = '',
  }) {
    try {
      switch (mode) {
        case 0:
          return _solveBitGrouping(
            input1,
            subOption.isEmpty ? 'bin_to_hex' : subOption,
          );
        case 1:
          return _solveStorageConversion(
            input1,
            input2.isEmpty ? 'KB' : input2,
            subOption.isEmpty ? 'Bits' : subOption,
          );
        case 2:
          final String sub = subOption.isEmpty ? 'encode' : subOption;
          if (sub == 'decode_bin' || sub == 'decode_hex') {
            return _solveAsciiDecoding(input1, isHex: sub == 'decode_hex');
          }
          return _solveAsciiEncoding(input1);
        case 3:
          return _solveLogicGate(input1.isEmpty ? 'AND' : input1);
        case 4:
          final String trimmed = input1.trim();
          if (subOption == 'rgb_hex' || trimmed.startsWith('#')) {
            return _solveRgbHexInspector(trimmed);
          }
          if (subOption == 'twos_decode') {
            return _solveTwosComplementDecode(trimmed);
          }
          return _solveTwosComplementEncode(trimmed);
        default:
          return ComputerBaseResult.error(
            mode: mode,
            message: 'Unknown Computer Applications mode.',
          );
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
  // MODE 0: FAST 3-BIT (OCTAL) & 4-BIT (HEX) COMPUTER GROUPING
  // ===========================================================================
  static ComputerBaseResult _solveBitGrouping(String raw, String direction) {
    final String clean = MathInputSanitizer.sanitize(raw)
        .trim()
        .toUpperCase()
        .replaceAll(' ', '')
        .replaceAll(',', '');
    if (clean.isEmpty) {
      throw const FormatException('Please enter a number to convert.');
    }

    if (direction == 'bin_to_hex' || direction == 'bin_to_oct') {
      if (!RegExp(r'^[01]+$').hasMatch(clean)) {
        throw const FormatException(
          'Binary numbers can only contain the digits 0 and 1.',
        );
      }
      if (clean.length > 32) {
        throw const FormatException(
          'Please enter up to 32 binary bits for clean visual grouping.',
        );
      }

      final int groupSize = direction == 'bin_to_hex' ? 4 : 3;
      final int targetBase = direction == 'bin_to_hex' ? 16 : 8;
      final String targetName =
      direction == 'bin_to_hex' ? 'Hexadecimal (Base 16)' : 'Octal (Base 8)';

      final int rem = clean.length % groupSize;
      final int padCount = rem == 0 ? 0 : (groupSize - rem);
      final String padded = '${'0' * padCount}$clean';

      final List<BitGroupBlock> blocks = [];
      final List<String> groupLinesLaTeX = [];
      final List<String> groupLinesPlain = [];

      for (int i = 0; i < padded.length; i += groupSize) {
        final String g = padded.substring(i, i + groupSize);
        final int val = int.parse(g, radix: 2);
        final String ch = _hexDigits[val];

        final List<String> activeWeights = [];
        for (int b = 0; b < groupSize; b++) {
          if (g[b] == '1') {
            activeWeights.add('${1 << (groupSize - 1 - b)}');
          }
        }
        final String weightSum =
        activeWeights.isEmpty ? '0' : activeWeights.join(' + ');

        blocks.add(BitGroupBlock(
          groupIndex: blocks.length + 1,
          bits: g,
          decimalValue: val,
          targetDigit: ch,
          hadPadding: i == 0 && padCount > 0,
        ));

        groupLinesLaTeX.add(
          '\\mathbf{${g}_2} = $weightSum = ${val}_{10} = \\mathbf{${ch}_{$targetBase}}',
        );
        groupLinesPlain.add(
          '• **Group ${blocks.length} (\$${g}_2\$):** **\$$weightSum = ${val}_{10} = \\mathbf{${ch}_{$targetBase}}\$**.',
        );
      }

      final String resultStr = blocks.map((b) => b.targetDigit).join();
      final String groupedStr = blocks.map((b) => b.bits).join(' \\; ');

      final List<ComputerBaseStep> steps = [
        ComputerBaseStep(
          stepNumber: 1,
          ruleUsed: 'Power-of-2 Computer Shortcut ($targetBase = 2^$groupSize)',
          title: 'Step 1: Split \$${clean}_2\$ Into $groupSize-Bit Blocks From Right to Left${padCount > 0 ? " (Pad Left With $padCount Zero${padCount > 1 ? "s" : ""})" : ""}!',
          description:
          '• Because **\$$targetBase = 2^{$groupSize}\$**, computers convert directly between Binary and $targetName without ever passing through Base 10!\n'
              '• ${padCount > 0 ? 'Add **$padCount leading zero(s)** to complete the leftmost $groupSize-bit block: **\$\\mathbf{$groupedStr}\$**.' : 'Length (${clean.length} bits) is already an exact multiple of **$groupSize**: **\$\\mathbf{$groupedStr}\$**.'}',
          mathLinesLaTeX: [
            '$targetBase = 2^{$groupSize} \\implies \\text{Split into } $groupSize\\text{-bit groups: } \\mathbf{$groupedStr}',
          ],
          isRuleRecall: true,
        ),
        ComputerBaseStep(
          stepNumber: 2,
          ruleUsed: 'Evaluate Each $groupSize-Bit Block Using Weights (${groupSize == 4 ? "8, 4, 2, 1" : "4, 2, 1"})',
          title: 'Step 2: Convert All ${blocks.length} Block(s) Directly Into Base-$targetBase Digits!',
          description: groupLinesPlain.join('\n'),
          mathLinesLaTeX: groupLinesLaTeX,
        ),
        ComputerBaseStep(
          stepNumber: 3,
          ruleUsed: 'Join Converted Digits Left-to-Right',
          title: 'Step 3: Combine All $targetName Digits → **\$${resultStr}_{$targetBase}\$** ✓!',
          description:
          '• Joining the converted digits left-to-right yields **\$${clean}_2 = \\mathbf{${resultStr}_{$targetBase}}\$** ✓!',
          mathLinesLaTeX: [
            '\\therefore \\; ${clean}_2 = \\mathbf{${resultStr}_{$targetBase}}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{$groupSize-Bit Computer Grouping: } ${clean}_2 = \\mathbf{${resultStr}_{$targetBase}}';
      return ComputerBaseResult(
        mode: 0,
        ruleRecallTitle: 'Why Computers Love Octal (8 = 2³) & Hexadecimal (16 = 2⁴)!',
        ruleRecallBody:
        'Every **3 binary bits** map cleanly to **1 Octal digit** (weights **4-2-1**), and every **4 binary bits** (1 Nibble) map cleanly to **1 Hexadecimal digit** (weights **8-4-2-1**) — zero division needed!',
        bitGroups: blocks,
        finalAnswersLaTeX: {
          'Binary Input': '${clean}_2',
          '$groupSize-Bit Blocks': groupedStr,
          '$targetName Result': '\\mathbf{${resultStr}_{$targetBase}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; ${clean}_2 = \\mathbf{${resultStr}_{$targetBase}}',
        ]),
        steps: steps,
        canvasData: ComputerBaseCanvasData(
          totalSteps: steps.length,
          visualKind: ComputerBaseVisualKind.bitGroupingBoard,
          bitGroups: blocks,
          groupSize: groupSize,
          isExpandingToBinary: false,
          otherBase: targetBase,
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '$targetBase = 2^{$groupSize} \\implies \\text{Each $groupSize-bit block becomes 1 Base-$targetBase digit}',
          card1Title: 'Binary Length',
          card1LaTeX: '${clean.length} \\text{ bits}',
          card2Title: 'Block Weights',
          card2LaTeX: groupSize == 4 ? '8, 4, 2, 1' : '4, 2, 1',
          card3Title: 'Base $targetBase Result',
          card3LaTeX: '\\mathbf{${resultStr}_{$targetBase}}',
          bottomSummaryLaTeX:
          '\\therefore \\; ${clean}_2 = \\mathbf{${resultStr}_{$targetBase}}',
        ),
      );
    }

    // Reverse: hex_to_bin or oct_to_bin
    final int sourceBase = direction == 'hex_to_bin' ? 16 : 8;
    final int groupSize = direction == 'hex_to_bin' ? 4 : 3;
    if (clean.length > 8) {
      throw const FormatException(
        'Please enter up to 8 digits for clear bit-block expansion.',
      );
    }

    final List<BitGroupBlock> blocks = [];
    final List<String> expandLaTeX = [];
    final List<String> expandPlain = [];

    for (int i = 0; i < clean.length; i++) {
      final String ch = clean[i];
      final int val = _hexDigits.indexOf(ch);
      if (val < 0 || val >= sourceBase) {
        throw FormatException(
          "Invalid digit '$ch' for Base $sourceBase! Allowed digits: ${sourceBase == 16 ? '0–9, A–F' : '0–7'}.",
        );
      }
      final String bits = val.toRadixString(2).padLeft(groupSize, '0');
      blocks.add(BitGroupBlock(
        groupIndex: i + 1,
        bits: bits,
        decimalValue: val,
        targetDigit: ch,
      ));
      expandLaTeX.add(
        '\\mathbf{${ch}_{$sourceBase}} = ${val}_{10} = \\mathbf{${bits}_2}',
      );
      expandPlain.add(
        '• **Digit ${i + 1} (\$${ch}_{$sourceBase}\$):** **\$${val}_{10} = \\mathbf{${bits}_2}\$** (*padded to $groupSize bits*).',
      );
    }

    final String fullBin = blocks.map((b) => b.bits).join();
    final String stripped = fullBin.replaceFirst(RegExp(r'^0+'), '');
    final String finalBin = stripped.isEmpty ? '0' : stripped;
    final String groupedBin = blocks.map((b) => b.bits).join(' \\; ');

    final List<ComputerBaseStep> steps = [
      ComputerBaseStep(
        stepNumber: 1,
        ruleUsed: 'Direct Expansion Rule (1 Base-$sourceBase Digit = $groupSize Bits)',
        title: 'Step 1: Expand Every Digit of \$${clean}_{$sourceBase}\$ Into Its Exact $groupSize-Bit Binary Equivalent!',
        description:
        '• **Exam Guardrail:** Always keep leading zeros inside every middle/right block (so every digit produces a full **$groupSize bits**)!\n'
            '${expandPlain.join('\n')}',
        mathLinesLaTeX: expandLaTeX,
        isRuleRecall: true,
      ),
      ComputerBaseStep(
        stepNumber: 2,
        ruleUsed: 'Join All $groupSize-Bit Blocks Together',
        title: 'Step 2: Concatenate All Blocks Left-to-Right → **\$${finalBin}_2\$** ✓!',
        description:
        '• Grouped stream: **\$$groupedBin\$**.\n'
            '• Dropping only unnecessary outer leading zeros gives **\$${clean}_{$sourceBase} = \\mathbf{${finalBin}_2}\$** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; ${clean}_{$sourceBase} = \\mathbf{${finalBin}_2}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Direct Expansion: } ${clean}_{$sourceBase} = \\mathbf{${finalBin}_2}';
    return ComputerBaseResult(
      mode: 0,
      ruleRecallTitle: 'Base-$sourceBase to Binary Guardrail: Pad Every Single Digit to $groupSize Full Bits!',
      ruleRecallBody:
      'Never drop internal leading zeros when expanding digits (e.g., **\$2_{16} = 0010_2\$**, NOT `10`) — only trim outer leading zeros at the very end!',
      bitGroups: blocks,
      finalAnswersLaTeX: {
        'Source Input': '${clean}_{$sourceBase}',
        '$groupSize-Bit Stream': groupedBin,
        'Binary Result': '\\mathbf{${finalBin}_2}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; ${clean}_{$sourceBase} = \\mathbf{${finalBin}_2}',
      ]),
      steps: steps,
      canvasData: ComputerBaseCanvasData(
        totalSteps: steps.length,
        visualKind: ComputerBaseVisualKind.bitGroupingBoard,
        bitGroups: blocks,
        groupSize: groupSize,
        isExpandingToBinary: true,
        otherBase: sourceBase,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Each Base-$sourceBase digit expands into exactly } $groupSize \\text{ bits } (2^{$groupSize} = $sourceBase)',
        card1Title: 'Source Input',
        card1LaTeX: '${clean}_{$sourceBase}',
        card2Title: 'Bits / Digit',
        card2LaTeX: '$groupSize \\text{ bits}',
        card3Title: 'Binary Output',
        card3LaTeX: '\\mathbf{${finalBin}_2}',
        bottomSummaryLaTeX:
        '\\therefore \\; ${clean}_{$sourceBase} = \\mathbf{${finalBin}_2}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: COMPUTER STORAGE UNITS — EXACT BIGINT ARITHMETIC (Bits → TB!)
  // ===========================================================================
  static BigInt _bitsPerUnitExact(String unit) {
    switch (unit) {
      case 'Bits':
        return BigInt.one;
      case 'Nibbles':
        return BigInt.from(4);
      case 'Bytes':
        return BigInt.from(8);
      case 'KB':
        return BigInt.from(8) * _bigPow(2, 10);
      case 'MB':
        return BigInt.from(8) * _bigPow(2, 20);
      case 'GB':
        return BigInt.from(8) * _bigPow(2, 30);
      case 'TB':
        return BigInt.from(8) * _bigPow(2, 40);
      default:
        return BigInt.from(8);
    }
  }

  static String _powerOf2LaTeX(String unit) {
    switch (unit) {
      case 'Bits':
        return '2^0 = 1 \\text{ bit}';
      case 'Nibbles':
        return '2^2 = 4 \\text{ bits}';
      case 'Bytes':
        return '2^3 = 8 \\text{ bits}';
      case 'KB':
        return '2^{10} \\text{ B} = 2^{13} \\text{ bits}';
      case 'MB':
        return '2^{20} \\text{ B} = 2^{23} \\text{ bits}';
      case 'GB':
        return '2^{30} \\text{ B} = 2^{33} \\text{ bits}';
      case 'TB':
        return '2^{40} \\text{ B} = 2^{43} \\text{ bits}';
      default:
        return '2^3 \\text{ bits}';
    }
  }

  /// Parses a non-negative decimal string (e.g. `2.5` or `4`) into exact
  /// `BigInt` rational `(num, den)` so TB→Bits has ZERO floating-point drift!
  static ({BigInt num, BigInt den, String cleanDisp}) _parseNonNegRational(
      String raw) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll(' ', '')
        .trim();
    if (s.isEmpty) {
      throw const FormatException(
        'Please enter a non-negative storage value (e.g. 4, 2.5, or 1).',
      );
    }
    if (!RegExp(r'^\d*\.?\d+$').hasMatch(s)) {
      throw FormatException('"$raw" is not a valid positive storage value.');
    }
    final List<String> parts = s.split('.');
    final String wholeStr = parts[0].isEmpty ? '0' : parts[0];
    final String fracStr =
    parts.length > 1 ? parts[1].replaceFirst(RegExp(r'0+$'), '') : '';

    if (fracStr.isEmpty) {
      final BigInt n = BigInt.parse(wholeStr);
      return (num: n, den: BigInt.one, cleanDisp: formatBigIntWithCommas(n));
    }
    final BigInt scale = _bigPow(10, fracStr.length);
    final BigInt rawNum =
        BigInt.parse(wholeStr) * scale + BigInt.parse(fracStr);
    final BigInt g = _bigGcd(rawNum, scale);
    return (
    num: rawNum ~/ g,
    den: scale ~/ g,
    cleanDisp: '${formatBigIntWithCommas(BigInt.parse(wholeStr))}.$fracStr',
    );
  }

  static ComputerBaseResult _solveStorageConversion(
      String rawVal,
      String fromUnit,
      String toUnit,
      ) {
    final parsed = _parseNonNegRational(rawVal);
    final BigInt fromBits = _bitsPerUnitExact(fromUnit);
    final BigInt toBits = _bitsPerUnitExact(toUnit);

    // Exact rational total bits = (parsed.num * fromBits) / parsed.den
    final BigInt totalBitsNum = parsed.num * fromBits;
    final BigInt totalBitsDen = parsed.den;

    // Exact rational result = totalBitsNum / (totalBitsDen * toBits)
    final BigInt resNum = totalBitsNum;
    final BigInt resDen = totalBitsDen * toBits;

    final String valStr = parsed.cleanDisp;
    final String bitsStr =
    _formatExactBigDecimal(totalBitsNum, totalBitsDen, maxDec: 4);
    final String resStr = _formatExactBigDecimal(resNum, resDen, maxDec: 6);
    final String fromBitsFmt = formatBigIntWithCommas(fromBits);
    final String toBitsFmt = formatBigIntWithCommas(toBits);

    final List<ComputerBaseStep> steps = [
      ComputerBaseStep(
        stepNumber: 1,
        ruleUsed: 'Binary Memory Powers of 2 (1 Byte = 8 Bits, 1 KB = 1,024 Bytes)',
        title: 'Step 1: Express Both **$fromUnit** and **$toUnit** in Exact Binary Bits!',
        description:
        '• Computer memory grows in exact powers of **2**:\n'
            '  – **\$1 \\text{ $fromUnit} = ${_powerOf2LaTeX(fromUnit)} = $fromBitsFmt \\text{ bits}\$**.\n'
            '  – **\$1 \\text{ $toUnit} = ${_powerOf2LaTeX(toUnit)} = $toBitsFmt \\text{ bits}\$**.',
        mathLinesLaTeX: [
          '1 \\text{ $fromUnit} = ${_powerOf2LaTeX(fromUnit)}',
          '1 \\text{ $toUnit} = ${_powerOf2LaTeX(toUnit)}',
        ],
        isRuleRecall: true,
      ),
      ComputerBaseStep(
        stepNumber: 2,
        ruleUsed: 'Convert Input ($valStr $fromUnit) Into Exact Total Bits',
        title: 'Step 2: Multiply by **$fromBitsFmt** bits/$fromUnit → **\$$bitsStr\$ bits**!',
        description:
        '• **Total Bits:** **\$$valStr \\times $fromBitsFmt = \\mathbf{$bitsStr \\text{ bits}}\$**.',
        mathLinesLaTeX: [
          '$valStr \\text{ $fromUnit} = $valStr \\times $fromBitsFmt = \\mathbf{$bitsStr \\text{ bits}}',
        ],
      ),
      ComputerBaseStep(
        stepNumber: 3,
        ruleUsed: 'Divide Total Bits by Bits Per $toUnit ($toBitsFmt)',
        title: 'Step 3: Divide by **$toBitsFmt** bits/$toUnit → **\$$resStr \\text{ $toUnit}\$** ✓!',
        description:
        '• **Converted Value:** **\$\\frac{$bitsStr}{$toBitsFmt} = \\mathbf{$resStr \\text{ $toUnit}}\$** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; $valStr \\text{ $fromUnit} = \\mathbf{$resStr \\text{ $toUnit}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Computer Storage: } $valStr \\text{ $fromUnit} = \\mathbf{$resStr \\text{ $toUnit}}';
    return ComputerBaseResult(
      mode: 1,
      ruleRecallTitle: 'Binary Memory Ladder: 8 Bits = 1 Byte • Each Prefix Step = × 1,024 (2¹⁰)!',
      ruleRecallBody:
      'Unlike metric units (× 1,000), WAEC/SS1 computer memory uses **binary powers of 2**: **\$1\\text{ Nibble} = 4\\text{ bits}\$**, **\$1\\text{ Byte} = 8\\text{ bits}\$**, and **\$1\\text{ KB} = 1\\,024\\text{ B}, \\; 1\\text{ MB} = 1\\,024\\text{ KB}, \\; 1\\text{ GB} = 1\\,024\\text{ MB}, \\; 1\\text{ TB} = 1\\,024\\text{ GB}\$**!',
      infoNotice:
      'Standard Note: SS1/WAEC computer memory calculations use exact binary multiples (1,024 = 2¹⁰, technically KiB/MiB/GiB/TiB in IEC notation) rather than decimal SI powers of 1,000.',
      finalAnswersLaTeX: {
        'Input': '$valStr \\text{ $fromUnit}',
        'Total Bits': '$bitsStr \\text{ bits}',
        'Converted ($toUnit)': '\\mathbf{$resStr \\text{ $toUnit}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $valStr \\text{ $fromUnit} = \\mathbf{$resStr \\text{ $toUnit}}',
      ]),
      steps: steps,
      canvasData: ComputerBaseCanvasData(
        totalSteps: steps.length,
        visualKind: ComputerBaseVisualKind.storageLadderBoard,
        fromUnit: fromUnit,
        toUnit: toUnit,
        inputStorageText: '$valStr $fromUnit',
        outputStorageText: '$resStr $toUnit',
        totalBitsFormatted: bitsStr,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Exact BigInt Conversion: } 2^3 = 8 \\text{ bits/B}, \\; 2^{10} = 1\\,024 \\text{ per prefix}',
        card1Title: 'From',
        card1LaTeX: '$valStr \\text{ $fromUnit}',
        card2Title: 'Total Bits',
        card2LaTeX: bitsStr,
        card3Title: 'Result',
        card3LaTeX: '\\mathbf{$resStr \\text{ $toUnit}}',
        bottomSummaryLaTeX:
        '\\therefore \\; $valStr \\text{ $fromUnit} = \\mathbf{$resStr \\text{ $toUnit}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2A: ASCII TEXT → 8-BIT BINARY & HEXADECIMAL (LATEX-SAFE!)
  // ===========================================================================
  static ComputerBaseResult _solveAsciiEncoding(String rawText) {
    final String text = rawText.trim();
    if (text.isEmpty) {
      throw const FormatException(
        'Please enter a short word or ASCII characters (e.g. MATH, GURU, or A#1).',
      );
    }
    if (text.length > 10) {
      throw const FormatException(
        'Please enter up to 10 characters so every 8-bit byte register displays clearly.',
      );
    }

    final List<AsciiCharEntry> entries = [];
    final List<String> detailLaTeX = [];
    final List<String> detailPlain = [];

    for (int i = 0; i < text.length; i++) {
      final String ch = text[i];
      final int code = text.codeUnitAt(i);
      if (code > 127) {
        throw FormatException(
          'Character "$ch" (Unicode $code) is outside standard 7-bit ASCII (0–127). Please use standard English letters, digits, or keyboard symbols.',
        );
      }
      final String bin8 = code.toRadixString(2).padLeft(8, '0');
      final String hex2 = code.toRadixString(16).toUpperCase().padLeft(2, '0');
      final String dispChar = ch == ' ' ? 'SPACE' : ch;

      entries.add(AsciiCharEntry(
        charDisplay: dispChar,
        asciiCode: code,
        binary8Bit: bin8,
        hex2Digit: hex2,
      ));

      final String safeChTex =
      ch == ' ' ? '\\text{SPACE}' : '\\text{${escTexText(ch)}}';
      detailLaTeX.add(
        "'$safeChTex' \\to \\text{ASCII } ${code}_{10} = \\mathbf{${bin8}_2} = \\mathbf{${hex2}_{16}}",
      );
      detailPlain.add(
        '• **\'$dispChar\'** → ASCII **\$${code}_{10}\$** → 8-Bit Binary **\$${bin8}_2\$** → Hex **\$${hex2}_{16}\$**.',
      );
    }

    final String safeTextTex = escTexText(text);
    final String hexSeq = entries.map((e) => e.hex2Digit).join(' \\; ');
    final String binSeq = entries.map((e) => e.binary8Bit).join(' \\; ');

    final List<ComputerBaseStep> steps = [
      ComputerBaseStep(
        stepNumber: 1,
        ruleUsed: 'ASCII Standard: 1 Character = 1 Byte (8 Bits = 2 Hex Digits)',
        title: 'Step 1: Look Up the Base-10 ASCII Code for Each of the ${entries.length} Character(s)!',
        description:
        '• Inside RAM, computers store text purely as binary bytes using the **ASCII** code table (e.g., `\'A\' = 65`, `\'a\' = 97`, `\'0\' = 48`).\n'
            '${detailPlain.join('\n')}',
        mathLinesLaTeX: detailLaTeX,
        isRuleRecall: true,
      ),
      ComputerBaseStep(
        stepNumber: 2,
        ruleUsed: 'Convert Each ASCII Code to 8-Bit Binary & 2-Digit Hexadecimal',
        title: 'Step 2: Pack Into ${entries.length} Byte(s) (${entries.length * 8} Bits) → Hex Stream **\$$hexSeq\$** ✓!',
        description:
        '• Splitting each 8-bit byte into two 4-bit nibbles immediately gives the 2-digit Hexadecimal sequence **\$$hexSeq\$** ✓!',
        mathLinesLaTeX: [
          '\\text{Hex Stream: } \\mathbf{$hexSeq}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{ASCII Encoding: } \\text{"$safeTextTex"} \\; (${entries.length} \\text{ Bytes})';
    return ComputerBaseResult(
      mode: 2,
      ruleRecallTitle: 'How Computers Store Text: 1 ASCII Character = 1 Byte (8 Bits = 2 Hex Digits)!',
      ruleRecallBody:
      'Every character is mapped to its **ASCII Base-10 number (0–127)**, padded to **8 binary bits**, and compressed into **2 Hexadecimal digits**!',
      asciiEntries: entries,
      finalAnswersLaTeX: {
        'Text Input': '\\text{"$safeTextTex"}',
        'Memory Size':
        '${entries.length} \\text{ Bytes } (${entries.length * 8} \\text{ bits})',
        'Hex Stream': '\\mathbf{$hexSeq}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{Hex: } \\mathbf{$hexSeq}',
      ]),
      steps: steps,
      canvasData: ComputerBaseCanvasData(
        totalSteps: steps.length,
        visualKind: ComputerBaseVisualKind.asciiByteStreamBoard,
        asciiEntries: entries,
        isAsciiDecoding: false,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{1 Character = 1 Byte (8 bits) = 2 Hex Nibbles}',
        card1Title: 'Characters',
        card1LaTeX: '${entries.length}',
        card2Title: 'Memory Size',
        card2LaTeX: '${entries.length * 8} \\text{ bits}',
        card3Title: 'Hex Sequence',
        card3LaTeX: '\\mathbf{$hexSeq}',
        bottomSummaryLaTeX: '\\text{Binary: } $binSeq',
      ),
    );
  }

  // ===========================================================================
  // MODE 2B: REVERSE ASCII DECODER (8-Bit Binary OR 2-Digit Hex → Plain Text!)
  // ===========================================================================
  static ComputerBaseResult _solveAsciiDecoding(String rawCode,
      {required bool isHex}) {
    final List<String> tokens = rawCode
        .trim()
        .toUpperCase()
        .split(RegExp(r'[\s,;]+'))
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.isEmpty) {
      throw FormatException(
        isHex
            ? 'Please enter 2-digit Hex ASCII bytes separated by spaces (e.g. 47 55 52 55).'
            : 'Please enter 8-bit Binary ASCII bytes separated by spaces (e.g. 01001000 01001001).',
      );
    }
    if (tokens.length > 10) {
      throw const FormatException('Please enter up to 10 bytes to decode.');
    }

    final List<AsciiCharEntry> entries = [];
    final StringBuffer decodedBuf = StringBuffer();
    final List<String> detailLaTeX = [];
    final List<String> detailPlain = [];

    for (final tok in tokens) {
      int code;
      if (isHex) {
        if (!RegExp(r'^[0-9A-F]{1,2}$').hasMatch(tok)) {
          throw FormatException(
            'Invalid Hex byte "$tok"! Each byte must be 1–2 Hex digits (00 to 7F).',
          );
        }
        code = int.parse(tok, radix: 16);
      } else {
        if (!RegExp(r'^[01]{7,8}$').hasMatch(tok)) {
          throw FormatException(
            'Invalid Binary byte "$tok"! Each ASCII byte must be 7 or 8 bits of 0s and 1s.',
          );
        }
        code = int.parse(tok, radix: 2);
      }
      if (code < 32 || code > 126) {
        throw FormatException(
          'Byte "$tok" (ASCII $code) is a non-printable control code (printable ASCII is 32–126, i.e. 20₁₆–7E₁₆).',
        );
      }
      final String ch = String.fromCharCode(code);
      final String bin8 = code.toRadixString(2).padLeft(8, '0');
      final String hex2 = code.toRadixString(16).toUpperCase().padLeft(2, '0');
      decodedBuf.write(ch);

      final String dispChar = ch == ' ' ? 'SPACE' : ch;
      entries.add(AsciiCharEntry(
        charDisplay: dispChar,
        asciiCode: code,
        binary8Bit: bin8,
        hex2Digit: hex2,
      ));
      final String safeChTex =
      ch == ' ' ? '\\text{SPACE}' : '\\text{${escTexText(ch)}}';
      detailLaTeX.add(
        '${isHex ? "${hex2}_{16}" : "${bin8}_2"} = ${code}_{10} \\to \\mathbf{"$safeChTex"}',
      );
      detailPlain.add(
        '• **${isHex ? "${hex2}₁₆" : "${bin8}₂"}** = **\$${code}_{10}\$** → character **\'$dispChar\'**.',
      );
    }

    final String decodedText = decodedBuf.toString();
    final String safeDecodedTex = escTexText(decodedText);

    final List<ComputerBaseStep> steps = [
      ComputerBaseStep(
        stepNumber: 1,
        ruleUsed: 'Convert Each Byte From ${isHex ? "Hex (Base 16)" : "Binary (Base 2)"} to Base 10',
        title: 'Step 1: Convert All ${entries.length} Byte(s) to Decimal ASCII Codes & Match Characters!',
        description: detailPlain.join('\n'),
        mathLinesLaTeX: detailLaTeX,
        isRuleRecall: true,
      ),
      ComputerBaseStep(
        stepNumber: 2,
        ruleUsed: 'Join Decoded Characters Left-to-Right',
        title: 'Step 2: Assemble Decoded ASCII Word → **"$decodedText"** ✓!',
        description:
        '• Joining all ${entries.length} decoded characters produces **"$decodedText"** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; \\text{Decoded Text} = \\mathbf{\\text{"$safeDecodedTex"}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{ASCII Decoder (${isHex ? "Hex" : "Binary"} → Text): } \\mathbf{\\text{"$safeDecodedTex"}}';
    return ComputerBaseResult(
      mode: 2,
      ruleRecallTitle: 'Reverse ASCII Decoding: Byte → Base 10 Code → Printable Character (32–126)!',
      ruleRecallBody:
      'Convert each 8-bit binary (or 2-digit hex) byte to its Base-10 integer, then look up that number in the ASCII table!',
      asciiEntries: entries,
      finalAnswersLaTeX: {
        'Bytes Decoded': '${entries.length} \\text{ Bytes}',
        'Decoded Text': '\\mathbf{\\text{"$safeDecodedTex"}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\text{Decoded Text} = \\mathbf{\\text{"$safeDecodedTex"}}',
      ]),
      steps: steps,
      canvasData: ComputerBaseCanvasData(
        totalSteps: steps.length,
        visualKind: ComputerBaseVisualKind.asciiByteStreamBoard,
        asciiEntries: entries,
        isAsciiDecoding: true,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Each Byte Converts to Base 10 ASCII Code } \\to \\text{ Character}',
        card1Title: 'Input Format',
        card1LaTeX: isHex ? '\\text{Hex Bytes}' : '\\text{8-Bit Binary}',
        card2Title: 'Bytes Read',
        card2LaTeX: '${entries.length}',
        card3Title: 'Decoded Text',
        card3LaTeX: '\\mathbf{\\text{"$safeDecodedTex"}}',
        bottomSummaryLaTeX:
        '\\text{Decoded Message: } \\mathbf{\\text{"$safeDecodedTex"}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: INTERACTIVE DIGITAL LOGIC GATES & TRUTH TABLES
  // ===========================================================================
  static ComputerBaseResult _solveLogicGate(String gateRaw) {
    final String gate = gateRaw.trim().toUpperCase();
    final String g = logicGates.contains(gate) ? gate : 'AND';

    late String exprLaTeX;
    late String exprPlain;
    late String ruleDesc;
    final List<LogicTruthRow> rows = [];

    if (g == 'NOT') {
      exprLaTeX = 'Y = \\overline{A}';
      exprPlain = 'Y = Ā';
      ruleDesc =
      'Inverter gate: flips 0 (OFF) to 1 (ON), and flips 1 (ON) to 0 (OFF).';
      rows.add(const LogicTruthRow(inputA: 0, outputY: 1));
      rows.add(const LogicTruthRow(inputA: 1, outputY: 0));
    } else {
      switch (g) {
        case 'AND':
          exprLaTeX = 'Y = A \\cdot B';
          exprPlain = 'Y = A · B';
          ruleDesc =
          'Output is 1 (HIGH) ONLY when BOTH inputs A and B are 1 (HIGH).';
          break;
        case 'OR':
          exprLaTeX = 'Y = A + B';
          exprPlain = 'Y = A + B';
          ruleDesc =
          'Output is 1 (HIGH) whenever AT LEAST ONE input (A or B) is 1 (HIGH).';
          break;
        case 'NAND':
          exprLaTeX = 'Y = \\overline{A \\cdot B}';
          exprPlain = 'Y = (A · B)\'';
          ruleDesc =
          'NOT-AND: Output is 0 ONLY when both inputs A and B are 1 (universal gate!).';
          break;
        case 'NOR':
          exprLaTeX = 'Y = \\overline{A + B}';
          exprPlain = 'Y = (A + B)\'';
          ruleDesc =
          'NOT-OR: Output is 1 ONLY when both inputs A and B are 0 (universal gate!).';
          break;
        default: // XOR
          exprLaTeX = 'Y = A \\oplus B';
          exprPlain = 'Y = A ⊕ B';
          ruleDesc =
          'Exclusive-OR: Output is 1 ONLY when inputs A and B are DIFFERENT (used in binary adders!).';
          break;
      }

      for (final pair in const [
        [0, 0],
        [0, 1],
        [1, 0],
        [1, 1],
      ]) {
        rows.add(LogicTruthRow(
          inputA: pair[0],
          inputB: pair[1],
          outputY: evalGate(g, pair[0], pair[1]),
        ));
      }
    }

    final List<ComputerBaseStep> steps = [
      ComputerBaseStep(
        stepNumber: 1,
        ruleUsed: 'Binary Switching States: 0 = OFF (Low Voltage), 1 = ON (High Voltage)',
        title: 'Step 1: Recall the **$g Gate** Boolean Law (\$$exprLaTeX\$) & Test Live Switches Above!',
        description:
        '• **$g Gate Rule:** $ruleDesc\n'
            '• Tap the **Live Input Switches (`A` / `B`)** directly above the circuit schematic to watch the signal wires glow **Emerald Green (`1`)** or **Grey (`0`)** in real time!',
        mathLinesLaTeX: [exprLaTeX],
        isRuleRecall: true,
      ),
      ComputerBaseStep(
        stepNumber: 2,
        ruleUsed: 'Complete Truth Table (${g == "NOT" ? "2¹ = 2" : "2² = 4"} Combinations)',
        title: 'Step 2: Verify All ${rows.length} Input Combinations in the Truth Table Above!',
        description: rows
            .map((r) => r.inputB == null
            ? '• **A = ${r.inputA}** → **Y = ${r.outputY}**'
            : '• **A = ${r.inputA}, B = ${r.inputB}** → **Y = ${r.outputY}**')
            .join('\n'),
        mathLinesLaTeX: [
          for (final r in rows)
            r.inputB == null
                ? 'A = ${r.inputA} \\implies Y = \\mathbf{${r.outputY}}'
                : '(A, B) = (${r.inputA}, ${r.inputB}) \\implies Y = \\mathbf{${r.outputY}}',
        ],
      ),
    ];

    final String hTex = '\\textbf{Digital Logic Gate: $g Gate } ($exprLaTeX)';
    return ComputerBaseResult(
      mode: 3,
      ruleRecallTitle: 'Why Computers Use Binary (Base 2): Transistors Are Simple 0/1 Logic Switches!',
      ruleRecallBody:
      'Every CPU combines millions of tiny **AND, OR, NOT, NAND, NOR & XOR** gates operating purely on **0 (OFF)** and **1 (ON)** electrical signals!',
      truthRows: rows,
      finalAnswersLaTeX: {
        'Logic Gate': '\\textbf{$g Gate}',
        'Boolean Law': '\\mathbf{$exprLaTeX}',
        'Input States': g == 'NOT' ? '2^1 = 2' : '2^2 = 4',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{$g Gate: } \\mathbf{$exprLaTeX}',
      ]),
      steps: steps,
      canvasData: ComputerBaseCanvasData(
        totalSteps: steps.length,
        visualKind: ComputerBaseVisualKind.logicGateCircuitBoard,
        gateType: g,
        booleanFormulaPlain: exprPlain,
        truthRows: rows,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{${escTexText(ruleDesc)}}',
        card1Title: 'Gate Type',
        card1LaTeX: '\\textbf{$g}',
        card2Title: 'Boolean Law',
        card2LaTeX: exprLaTeX,
        card3Title: 'Truth Rows',
        card3LaTeX: g == 'NOT' ? '2^1 = 2' : '2^2 = 4',
        bottomSummaryLaTeX:
        '\\text{Interactive $g Logic Gate Circuit Verified } \\checkmark',
      ),
    );
  }

  // ===========================================================================
  // MODE 4A: 8-BIT 2's COMPLEMENT ENCODER (Signed Decimal → 8-Bit Binary)
  // ===========================================================================
  static ComputerBaseResult _solveTwosComplementEncode(String rawNum) {
    final String clean = MathInputSanitizer.sanitize(rawNum)
        .replaceAll('−', '-')
        .trim();
    final int? n = int.tryParse(clean);
    if (n == null || n < -128 || n > 127) {
      throw const FormatException(
        'For 8-bit signed 2\'s complement, enter an integer between −128 and +127 (e.g. −25 or 42).',
      );
    }

    final int absVal = n.abs();
    final String magBin = absVal.toRadixString(2).padLeft(8, '0');
    final String onesComp =
    magBin.split('').map((b) => b == '0' ? '1' : '0').join();
    final int twosVal = (int.parse(onesComp, radix: 2) + 1) & 0xFF;
    final String twosComp = twosVal.toRadixString(2).padLeft(8, '0');
    final String final8Bit = n >= 0 ? magBin : twosComp;
    final String hexByte = int.parse(final8Bit, radix: 2)
        .toRadixString(16)
        .toUpperCase()
        .padLeft(2, '0');

    // Signed-weight check: -128*b7 + 64*b6 + ... + 1*b0
    const List<int> weights = [-128, 64, 32, 16, 8, 4, 2, 1];
    final List<String> checkTerms = [];
    for (int i = 0; i < 8; i++) {
      if (final8Bit[i] == '1') {
        checkTerms.add(weights[i] < 0 ? '(-128)' : '${weights[i]}');
      }
    }
    final String checkExpr =
    checkTerms.isEmpty ? '0' : checkTerms.join(' + ');

    final List<ComputerBaseStep> steps = [
      ComputerBaseStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Write Positive Magnitude |n| in 8-Bit Binary',
        title: 'Step 1: Express Magnitude \$|$n| = $absVal\$ as an 8-Bit Byte → **\$${magBin}_2\$**!',
        description:
        '• Signed 8-bit 2\'s complement stores numbers from **\$-128\$** to **\$+127\$** (leading bit **\$b_7\$** has weight **\$-128\$**).\n'
            '• **Magnitude:** **\$${absVal}_{10} = \\mathbf{${magBin}_2}\$**.',
        mathLinesLaTeX: ['|$n| = ${absVal}_{10} = \\mathbf{${magBin}_2}'],
        isRuleRecall: true,
      ),
      ComputerBaseStep(
        stepNumber: 2,
        ruleUsed: "Step 2 — Flip Every Bit (1's Complement) & Add +1₂ (2's Complement)",
        title: n < 0
            ? 'Step 2: Flip Bits (\$${onesComp}_2\$) & Add \$+1_2\$ → Signed Byte = **\$${final8Bit}_2\$** (\$${hexByte}_{16}\$)!'
            : 'Step 2: Because \$$n \\ge 0\$, Signed Byte Is Directly **\$${final8Bit}_2\$** (\$${hexByte}_{16}\$) (Leading Sign Bit = 0)!',
        description: n < 0
            ? '• **1\'s Complement (invert \$0 \\leftrightarrow 1\$):** **\$${onesComp}_2\$**.\n'
            '• **2\'s Complement (add \$+1_2\$):** **\$${onesComp}_2 + 1_2 = \\mathbf{${twosComp}_2}\$** (**\$${hexByte}_{16}\$**).'
            : '• Non-negative integers keep their positive 8-bit form **\$${magBin}_2\$** (for reference, **\$-${absVal}\$** would be **\$${twosComp}_2\$**).',
        mathLinesLaTeX: [
          '\\text{1\'s Comp} = ${onesComp}_2, \\qquad \\text{2\'s Comp} = \\mathbf{${twosComp}_2}',
          '\\text{Final Signed 8-Bit Byte: } \\mathbf{${final8Bit}_2} \\; (${hexByte}_{16})',
        ],
      ),
      ComputerBaseStep(
        stepNumber: 3,
        ruleUsed: 'Verify via Signed Bit Weights (−128, 64, 32, 16, 8, 4, 2, 1)',
        title: 'Step 3: Check Signed Bit Weights → \$$checkExpr = ${n}_{10}\$ ✓!',
        description:
        '• Summing active weights with **MSB = −128**: **\$$checkExpr = \\mathbf{${n}_{10}}\$** — 100% verified ✓!',
        mathLinesLaTeX: ['$checkExpr = \\mathbf{${n}_{10}} \\; \\checkmark'],
      ),
    ];

    final String hTex =
        '\\textbf{8-Bit 2\'s Complement: } ${n}_{10} = \\mathbf{${final8Bit}_2} \\; (${hexByte}_{16})';
    return ComputerBaseResult(
      mode: 4,
      ruleRecallTitle: "How CPUs Store Negative Numbers: 2's Complement = (Flip All Bits) + 1!",
      ruleRecallBody:
      'In 8-bit signed 2\'s complement, the leftmost bit (**MSB**) has weight **\$-128\$** (`0` = positive, `1` = negative). Range: **\$-128\$** to **\$+127\$**!',
      finalAnswersLaTeX: {
        'Decimal Input': '${n}_{10}',
        "1's Complement": '${onesComp}_2',
        '8-Bit Signed Byte': '\\mathbf{${final8Bit}_2} \\; (${hexByte}_{16})',
        'Sign Bit (MSB)':
        '${final8Bit[0]} \\; (${final8Bit[0] == "1" ? "\\text{Negative}" : "\\text{Positive}"})',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; ${n}_{10} = \\mathbf{${final8Bit}_2} \\; (${hexByte}_{16})',
      ]),
      steps: steps,
      canvasData: ComputerBaseCanvasData(
        totalSteps: steps.length,
        visualKind: ComputerBaseVisualKind.twosComplementBoard,
        magBits8: magBin,
        onesCompBits8: onesComp,
        twosCompBits8: twosComp,
        finalSignedBits8: final8Bit,
        signedDecimalVal: n,
        isTwosDecoding: false,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{MSB Sign Bit} = ${final8Bit[0]} \\; (${final8Bit[0] == "1" ? "\\text{Negative}" : "\\text{Positive}"}) \\; | \\; \\text{Hex: } ${hexByte}_{16}',
        card1Title: 'Magnitude |n|',
        card1LaTeX: '${magBin}_2',
        card2Title: "1's Comp",
        card2LaTeX: '${onesComp}_2',
        card3Title: '8-Bit Signed',
        card3LaTeX: '\\mathbf{${final8Bit}_2}',
        bottomSummaryLaTeX:
        '\\therefore \\; ${n}_{10} = \\mathbf{${final8Bit}_2} \\; (${hexByte}_{16})',
      ),
    );
  }

  // ===========================================================================
  // MODE 4B: REVERSE 8-BIT 2's COMPLEMENT DECODER (8-Bit Binary → Signed Decimal)
  // ===========================================================================
  static ComputerBaseResult _solveTwosComplementDecode(String rawBits) {
    final String bits = rawBits.trim().replaceAll(' ', '');
    if (!RegExp(r'^[01]{8}$').hasMatch(bits)) {
      throw const FormatException(
        'Please enter an exact 8-bit binary string of 0s and 1s (e.g. 11100111).',
      );
    }

    const List<int> weights = [-128, 64, 32, 16, 8, 4, 2, 1];
    int signedVal = 0;
    final List<String> terms = [];
    for (int i = 0; i < 8; i++) {
      if (bits[i] == '1') {
        signedVal += weights[i];
        terms.add(weights[i] < 0 ? '(-128)' : '${weights[i]}');
      }
    }

    final bool isNeg = bits[0] == '1';
    final String flipped =
    bits.split('').map((b) => b == '0' ? '1' : '0').join();
    final int magVal = isNeg ? ((int.parse(flipped, radix: 2) + 1) & 0xFF) : signedVal;
    final String magBits = magVal.toRadixString(2).padLeft(8, '0');
    final String hexByte = int.parse(bits, radix: 2)
        .toRadixString(16)
        .toUpperCase()
        .padLeft(2, '0');
    final String sumExpr = terms.isEmpty ? '0' : terms.join(' + ');

    final List<ComputerBaseStep> steps = [
      ComputerBaseStep(
        stepNumber: 1,
        ruleUsed: 'Inspect Leading Sign Bit (MSB = ${bits[0]})',
        title: isNeg
            ? 'Step 1: Leading Bit Is **1** → The Number Is **NEGATIVE** (Weight of MSB = −128)!'
            : 'Step 1: Leading Bit Is **0** → The Number Is **POSITIVE** (Standard Binary)!',
        description:
        '• In 8-bit signed 2\'s complement, bit weights from left to right are **−128, 64, 32, 16, 8, 4, 2, 1**.',
        mathLinesLaTeX: [
          '\\text{Input Byte} = \\mathbf{${bits}_2} \\; (${hexByte}_{16}), \\qquad \\text{Sign} = \\text{${isNeg ? "Negative (−)" : "Positive (+)"}}',
        ],
        isRuleRecall: true,
      ),
      ComputerBaseStep(
        stepNumber: 2,
        ruleUsed: 'Method 1 — Direct Signed-Weight Sum (−128·b₇ + 64·b₆ + … + 1·b₀)',
        title: 'Step 2: Sum Active Signed Weights → \$$sumExpr = ${signedVal}_{10}\$ ✓!',
        description:
        '• **Direct Sum:** **\$$sumExpr = \\mathbf{${signedVal}_{10}}\$**.\n'
            '${isNeg ? '• **Method 2 Check (Flip + 1):** Flip **\$${bits}_2\$** → **\$${flipped}_2\$**, add **\$+1_2\$** → **\$${magBits}_2 = $magVal\$** → attach minus sign → **\$\\mathbf{${signedVal}_{10}}\$** ✓!' : ''}',
        mathLinesLaTeX: [
          '$sumExpr = \\mathbf{${signedVal}_{10}} \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Decode 8-Bit 2\'s Complement: } ${bits}_2 = \\mathbf{${signedVal}_{10}}';
    return ComputerBaseResult(
      mode: 4,
      ruleRecallTitle: "Fast 2's Complement Decoding: Leftmost Bit = −128, Remaining Bits = +64, +32, …, +1!",
      ruleRecallBody:
      'Simply add the weights of all `1` bits using **−128** for the leftmost bit — works instantly for both positive and negative bytes!',
      finalAnswersLaTeX: {
        '8-Bit Signed Input': '${bits}_2 \\; (${hexByte}_{16})',
        'Sign': isNeg ? '\\text{Negative (−)}' : '\\text{Positive (+)}',
        'Signed Decimal Value': '\\mathbf{${signedVal}_{10}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; ${bits}_2 = \\mathbf{${signedVal}_{10}}',
      ]),
      steps: steps,
      canvasData: ComputerBaseCanvasData(
        totalSteps: steps.length,
        visualKind: ComputerBaseVisualKind.twosComplementBoard,
        magBits8: magBits,
        onesCompBits8: flipped,
        twosCompBits8: bits,
        finalSignedBits8: bits,
        signedDecimalVal: signedVal,
        isTwosDecoding: true,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX: '$sumExpr = \\mathbf{${signedVal}_{10}}',
        card1Title: '8-Bit Byte',
        card1LaTeX: '${bits}_2',
        card2Title: 'Hex Byte',
        card2LaTeX: '${hexByte}_{16}',
        card3Title: 'Signed Decimal',
        card3LaTeX: '\\mathbf{${signedVal}_{10}}',
        bottomSummaryLaTeX:
        '\\therefore \\; ${bits}_2 \\; (\\text{2\'s Comp}) = \\mathbf{${signedVal}_{10}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4C: 24-BIT RGB HEXADECIMAL COLOR INSPECTOR (#RRGGBB)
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

    final List<ComputerBaseStep> steps = [
      ComputerBaseStep(
        stepNumber: 1,
        ruleUsed: 'Split 6-Digit Hex Code Into 3 Color Bytes (Red, Green, Blue)',
        title: 'Step 1: Split **#$clean** Into 3 Two-Digit Hex Channels → R = \$${rHex}_{16}\$, G = \$${gHex}_{16}\$, B = \$${bHex}_{16}\$!',
        description:
        '• Digital screens mix **Red, Green, and Blue** light using **1 Byte (2 Hex digits = 0 to 255)** per channel — giving **\$256^3 = 16\\,777\\,216\$** possible 24-bit True Colors!',
        mathLinesLaTeX: [
          '\\textbf{\\#$clean} \\implies R = ${rHex}_{16}, \\quad G = ${gHex}_{16}, \\quad B = ${bHex}_{16}',
        ],
        isRuleRecall: true,
      ),
      ComputerBaseStep(
        stepNumber: 2,
        ruleUsed: 'Convert Each 2-Digit Hex Channel to Base 10 & 8-Bit Binary',
        title: 'Step 2: Evaluate Each Channel → **rgb($rVal, $gVal, $bVal)** (24 Bits = 3 Bytes)!',
        description:
        '• **Red:** **\$${rHex}_{16} = (${_hexDigits.indexOf(rHex[0])} \\times 16) + ${_hexDigits.indexOf(rHex[1])} = \\mathbf{$rVal}\$** (**\$${rBin}_2\$**).\n'
            '• **Green:** **\$${gHex}_{16} = (${_hexDigits.indexOf(gHex[0])} \\times 16) + ${_hexDigits.indexOf(gHex[1])} = \\mathbf{$gVal}\$** (**\$${gBin}_2\$**).\n'
            '• **Blue:** **\$${bHex}_{16} = (${_hexDigits.indexOf(bHex[0])} \\times 16) + ${_hexDigits.indexOf(bHex[1])} = \\mathbf{$bVal}\$** (**\$${bBin}_2\$**).',
        mathLinesLaTeX: [
          'R = ${rHex}_{16} = \\mathbf{$rVal} = ${rBin}_2',
          'G = ${gHex}_{16} = \\mathbf{$gVal} = ${gBin}_2',
          'B = ${bHex}_{16} = \\mathbf{$bVal} = ${bBin}_2',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{24-Bit RGB Hex Color: \\#$clean} = \\mathbf{rgb($rVal, $gVal, $bVal)}';
    return ComputerBaseResult(
      mode: 4,
      ruleRecallTitle: 'Hexadecimal in Graphics: #RRGGBB = 3 Bytes (24 Bits) = 16.7 Million Colors!',
      ruleRecallBody:
      'Every pixel on your phone screen stores **8 bits for Red**, **8 bits for Green**, and **8 bits for Blue** — written compactly in **Base 16** as `#RRGGBB`!',
      finalAnswersLaTeX: {
        'Hex Color Code': '\\textbf{\\#$clean}',
        'RGB (Base 10)': '\\mathbf{rgb($rVal, $gVal, $bVal)}',
        'Color Depth': '24 \\text{ bits } (3 \\text{ Bytes})',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\textbf{\\#$clean} = \\mathbf{rgb($rVal, $gVal, $bVal)}',
      ]),
      steps: steps,
      canvasData: ComputerBaseCanvasData(
        totalSteps: steps.length,
        visualKind: ComputerBaseVisualKind.rgbColorRegisterBoard,
        previewColorArgb: argb,
        redVal: rVal,
        greenVal: gVal,
        blueVal: bVal,
        hexColorClean: clean,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{24-Bit True Color: } R = $rVal/255, \\; G = $gVal/255, \\; B = $bVal/255',
        card1Title: 'Red (${rHex}₁₆)',
        card1LaTeX: '\\mathbf{${rVal}_{10}}',
        card2Title: 'Green (${gHex}₁₆)',
        card2LaTeX: '\\mathbf{${gVal}_{10}}',
        card3Title: 'Blue (${bHex}₁₆)',
        card3LaTeX: '\\mathbf{${bVal}_{10}}',
        bottomSummaryLaTeX:
        '\\textbf{\\#$clean} \\iff rgb($rVal, $gVal, $bVal)',
      ),
    );
  }
}