import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'base10_to_other_models.dart';

class Base10ToOtherLogic {
  static const List<int> supportedBases = [
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    11,
    12,
    16,
  ];

  // ===========================================================================
  // CURATED SS1 & WAEC PRESETS (Zero textbook page numbers!)
  // ===========================================================================
  static const List<Base10ToOtherPreset> examPresets = [
    // Mode 0: Whole Numbers
    Base10ToOtherPreset(
      chipLabel: "Binary: 45₁₀ → 101101₂",
      convMode: 0,
      decimalInput: '45',
      targetBase: 2,
    ),
    Base10ToOtherPreset(
      chipLabel: "WAEC Base 5: 139₁₀ → 1024₅",
      convMode: 0,
      decimalInput: '139',
      targetBase: 5,
    ),
    Base10ToOtherPreset(
      chipLabel: "Octal: 253₁₀ → 375₈",
      convMode: 0,
      decimalInput: '253',
      targetBase: 8,
    ),
    Base10ToOtherPreset(
      chipLabel: "Duodecimal (T, E): 239₁₀ → 17E₁₂",
      convMode: 0,
      decimalInput: '239',
      targetBase: 12,
      useBase12TE: true,
    ),
    Base10ToOtherPreset(
      chipLabel: "Hexadecimal: 427₁₀ → 1AB₁₆",
      convMode: 0,
      decimalInput: '427',
      targetBase: 16,
    ),

    // Mode 1: Decimals & Common Fractions
    Base10ToOtherPreset(
      chipLabel: "Terminating Binary: 13.625₁₀ → 1101.101₂",
      convMode: 1,
      decimalInput: '13.625',
      targetBase: 2,
    ),
    Base10ToOtherPreset(
      chipLabel: "Recurring Binary: 5.3₁₀ → 101.0(1001)₂",
      convMode: 1,
      decimalInput: '5.3',
      targetBase: 2,
    ),
    Base10ToOtherPreset(
      chipLabel: "Exact Fraction: 5/8₁₀ → 0.101₂",
      convMode: 1,
      decimalInput: '5/8',
      targetBase: 2,
    ),
    Base10ToOtherPreset(
      chipLabel: "Mixed Fraction to Base 8: 25 3/4₁₀ → 31.6₈",
      convMode: 1,
      decimalInput: '25 3/4',
      targetBase: 8,
    ),
    Base10ToOtherPreset(
      chipLabel: "Decimal to Base 5: 18.24₁₀ → 33.11₅",
      convMode: 1,
      decimalInput: '18.24',
      targetBase: 5,
    ),

    // Mode 2: Multi-Base Comparator
    Base10ToOtherPreset(
      chipLabel: "Multi-Base Compare: 75₁₀ Across Bases 2, 5, 8, 12 & 16",
      convMode: 2,
      decimalInput: '75',
      targetBase: 2,
    ),
  ];

  // ===========================================================================
  // EXACT ARITHMETIC & FORMATTING HELPERS (Zero double precision loss!)
  // ===========================================================================

  /// Returns the textbook symbol for digit value [val] in [base].
  /// Standard computing notation uses `A–F`; optional SS1/WAEC Base-12 mode
  /// uses `T (10)` and `E (11)`.
  static String digitSymbol(int val, int base, {bool useBase12TE = false}) {
    if (val < 10) return val.toString();
    if (base == 12 && useBase12TE) {
      if (val == 10) return 'T';
      if (val == 11) return 'E';
    }
    const String hex = '0123456789ABCDEF';
    return hex[val];
  }

  static String digitKeyDescription(int base, {bool useBase12TE = false}) {
    if (base <= 10) return '';
    if (base == 11) return 'Base 11 Digit Key: 0–9, A = 10';
    if (base == 12) {
      return useBase12TE
          ? 'Base 12 (WAEC/SS1 Notation): 0–9, T = 10 (Ten), E = 11 (Eleven)'
          : 'Base 12 (Standard Alphanumeric): 0–9, A = 10, B = 11';
    }
    return 'Base 16 (Hexadecimal) Digit Key: 0–9, A = 10, B = 11, C = 12, D = 13, E = 14, F = 15';
  }

  static String baseFriendlyName(int base) {
    switch (base) {
      case 2:
        return 'Binary (Base 2)';
      case 3:
        return 'Ternary (Base 3)';
      case 4:
        return 'Quaternary (Base 4)';
      case 5:
        return 'Quinary (Base 5)';
      case 6:
        return 'Senary (Base 6)';
      case 7:
        return 'Septenary (Base 7)';
      case 8:
        return 'Octal (Base 8)';
      case 9:
        return 'Nonary (Base 9)';
      case 11:
        return 'Undecimal (Base 11)';
      case 12:
        return 'Duodecimal (Base 12)';
      case 16:
        return 'Hexadecimal (Base 16)';
      default:
        return 'Base $base';
    }
  }

  /// Exact BigInt exponentiation avoiding IEEE-754 `math.pow().toInt()` loss.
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

  /// Formats a reduced proper/improper rational `num / den` as a clean decimal
  /// preview string (up to [maxDec] places) for table readability.
  static String _rationalToDecPreview(BigInt num, BigInt den,
      {int maxDec = 6}) {
    if (num == BigInt.zero) return '0';
    final BigInt intPart = num ~/ den;
    BigInt rem = num % den;
    if (rem == BigInt.zero) return intPart.toString();

    final StringBuffer fracBuf = StringBuffer();
    for (int i = 0; i < maxDec && rem != BigInt.zero; i++) {
      rem *= BigInt.from(10);
      fracBuf.write((rem ~/ den).toString());
      rem %= den;
    }
    String fracStr = fracBuf.toString();
    if (rem == BigInt.zero) {
      fracStr = fracStr.replaceFirst(RegExp(r'0+$'), '');
      return fracStr.isEmpty ? intPart.toString() : '$intPart.$fracStr';
    }
    return '$intPart.$fracStr…';
  }

  static String _escTexText(String s) {
    return s
        .replaceAll('\\', '')
        .replaceAll('{', '\\{')
        .replaceAll('}', '\\}')
        .replaceAll('&', '\\&')
        .replaceAll('%', '\\%')
        .replaceAll('_', '\\_')
        .replaceAll('#', '\\#')
        .replaceAll(r'$', '\\\$')
        .replaceAll('^', '')
        .replaceAll('~', '');
  }

  static String _richTitleToLaTeX(String title) {
    final String cleaned = title
        .replaceFirst(RegExp(r'^Step\s+\d+\s*:\s*'), '')
        .replaceFirst(RegExp(r'^Step\s+\d+\s+'), '')
        .trim();

    final RegExp mathReg = RegExp(r'\$([^$]+)\$');
    final RegExp symReg = RegExp(r'(→|↑|↓|≈|−|×|÷|=|≠|≤|≥|✓)');
    final StringBuffer out = StringBuffer();
    int lastEnd = 0;

    void appendPlainChunk(String rawChunk) {
      if (rawChunk.isEmpty) return;
      int p = 0;
      for (final RegExpMatch sm in symReg.allMatches(rawChunk)) {
        if (sm.start > p) {
          final String sub = rawChunk.substring(p, sm.start);
          if (sub.isNotEmpty) out.write('\\text{${_escTexText(sub)}}');
        }
        switch (sm.group(0)) {
          case '→':
            out.write(' \\to ');
            break;
          case '↑':
            out.write(' \\uparrow ');
            break;
          case '↓':
            out.write(' \\downarrow ');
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
        if (tail.isNotEmpty) out.write('\\text{${_escTexText(tail)}}');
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
      List<Base10ConversionStep> steps,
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

  /// Parses a non-negative Base-10 whole number, normalizing leading zeros
  /// gracefully while noting if cleanup occurred.
  static ({BigInt value, String cleanDisplay, bool hadLeadingZeros})
  _parseWholeBase10(String raw) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll(' ', '')
        .trim();
    if (s.isEmpty) {
      throw const FormatException(
        'Please enter a Base 10 whole number (e.g. 45, 139, or 427).',
      );
    }
    if (s.startsWith('-')) {
      throw const FormatException(
        'Please enter a non-negative Base 10 whole number (0 or greater).',
      );
    }
    if (s.contains('.') || s.contains('/')) {
      throw const FormatException(
        'Detected a decimal or fraction! Please switch to Mode 1 (Decimals & Fractions) to convert fractional Base 10 numbers.',
      );
    }
    if (!RegExp(r'^\d+$').hasMatch(s)) {
      throw FormatException(
        '"$raw" contains invalid characters for a Base 10 whole number (use digits 0–9 only).',
      );
    }
    if (s.length > 18) {
      throw const FormatException(
        'Please keep Base 10 inputs to 18 digits or fewer for clear ladder display.',
      );
    }
    final BigInt val = BigInt.parse(s);
    final bool hadLeadingZeros = s.length > 1 && s.startsWith('0');
    return (
    value: val,
    cleanDisplay: val.toString(),
    hadLeadingZeros: hadLeadingZeros,
    );
  }

  /// Parses a Base-10 decimal (`13.625`), common fraction (`5/8`), improper
  /// fraction (`11/4`), or mixed fraction (`25 3/4`) into exact `(whole, num, den)`.
  static ({
  BigInt wholePart,
  BigInt fracNum,
  BigInt fracDen,
  String displayInput,
  String exactInputLaTeX,
  bool hadLeadingZeros,
  }) _parseExactRationalBase10(String raw) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw const FormatException(
        'Please enter a Base 10 decimal (e.g. 13.625) or fraction (e.g. 5/8 or 25 3/4).',
      );
    }
    if (s.startsWith('-')) {
      throw const FormatException(
        'Please enter a non-negative Base 10 decimal or fraction.',
      );
    }

    // Case 1: Mixed fraction e.g. "25 3/4"
    final RegExp mixedReg = RegExp(r'^(\d+)\s+(\d+)\s*/\s*(\d+)$');
    final RegExpMatch? mMixed = mixedReg.firstMatch(s);
    if (mMixed != null) {
      final BigInt wRaw = BigInt.parse(mMixed.group(1)!);
      final BigInt nRaw = BigInt.parse(mMixed.group(2)!);
      final BigInt dRaw = BigInt.parse(mMixed.group(3)!);
      if (dRaw == BigInt.zero) {
        throw const FormatException('Denominator cannot be zero.');
      }
      final BigInt extraWhole = nRaw ~/ dRaw;
      final BigInt remNum = nRaw % dRaw;
      final BigInt g = _bigGcd(remNum, dRaw);
      final BigInt whole = wRaw + extraWhole;
      final BigInt rNum = remNum ~/ g;
      final BigInt rDen = dRaw ~/ g;
      final String disp = rNum == BigInt.zero ? '$whole' : '$whole $rNum/$rDen';
      final String tex = rNum == BigInt.zero
          ? '$whole'
          : '$whole\\frac{$rNum}{$rDen}';
      return (
      wholePart: whole,
      fracNum: rNum,
      fracDen: rDen,
      displayInput: disp,
      exactInputLaTeX: tex,
      hadLeadingZeros: false,
      );
    }

    // Case 2: Simple or improper fraction e.g. "5/8" or "11/4"
    final RegExp fracReg = RegExp(r'^(\d+)\s*/\s*(\d+)$');
    final RegExpMatch? mFrac = fracReg.firstMatch(s);
    if (mFrac != null) {
      final BigInt nRaw = BigInt.parse(mFrac.group(1)!);
      final BigInt dRaw = BigInt.parse(mFrac.group(2)!);
      if (dRaw == BigInt.zero) {
        throw const FormatException('Denominator cannot be zero.');
      }
      final BigInt whole = nRaw ~/ dRaw;
      final BigInt remNum = nRaw % dRaw;
      final BigInt g = _bigGcd(remNum, dRaw);
      final BigInt rNum = remNum ~/ g;
      final BigInt rDen = dRaw ~/ g;
      final String disp = '$nRaw/$dRaw';
      final String tex = '\\frac{$nRaw}{$dRaw}';
      return (
      wholePart: whole,
      fracNum: rNum,
      fracDen: rDen,
      displayInput: disp,
      exactInputLaTeX: tex,
      hadLeadingZeros: false,
      );
    }

    // Case 3: Decimal or plain integer e.g. "13.625", "0.3", ".625", "45"
    final String compact = s.replaceAll(' ', '');
    if (!RegExp(r'^\d*\.?\d+$').hasMatch(compact)) {
      throw FormatException(
        '"$raw" is not a valid Base 10 decimal or fraction (e.g. 13.625, 5.3, or 5/8).',
      );
    }
    final List<String> parts = compact.split('.');
    final String intStr = parts[0].isEmpty ? '0' : parts[0];
    final String fracStr = parts.length > 1 ? parts[1] : '';

    if (intStr.length > 14 || fracStr.length > 8) {
      throw const FormatException(
        'Please keep integer parts ≤ 14 digits and fractional parts ≤ 8 decimal places.',
      );
    }

    final BigInt whole = BigInt.parse(intStr);
    final bool hadLeadingZeros = intStr.length > 1 && intStr.startsWith('0');
    if (fracStr.isEmpty || BigInt.parse(fracStr) == BigInt.zero) {
      return (
      wholePart: whole,
      fracNum: BigInt.zero,
      fracDen: BigInt.one,
      displayInput: whole.toString(),
      exactInputLaTeX: whole.toString(),
      hadLeadingZeros: hadLeadingZeros,
      );
    }

    final String trimmedFrac = fracStr.replaceFirst(RegExp(r'0+$'), '');
    final BigInt rawNum = BigInt.parse(trimmedFrac);
    final BigInt rawDen = _bigPow(10, trimmedFrac.length);
    final BigInt g = _bigGcd(rawNum, rawDen);
    final String cleanDisp = '$whole.$trimmedFrac';
    return (
    wholePart: whole,
    fracNum: rawNum ~/ g,
    fracDen: rawDen ~/ g,
    displayInput: cleanDisp,
    exactInputLaTeX: cleanDisp,
    hadLeadingZeros: hadLeadingZeros,
    );
  }

  /// Runs authentic repeated division on [wholeVal] by [base], producing ladder
  /// rows down to terminal quotient `0` plus the base-[base] digit string.
  static ({
  List<DivisionLadderRow> rows,
  String resultDigits,
  List<int> digitsMSBtoLSB,
  }) _runDivisionLadder(
      BigInt wholeVal,
      int base, {
        required bool useBase12TE,
      }) {
    final List<DivisionLadderRow> rows = [];
    if (wholeVal == BigInt.zero) {
      rows.add(DivisionLadderRow(
        stepIndex: 1,
        divisorBase: base,
        dividendText: '0',
        quotientText: '0',
        remainderValue: 0,
        remainderSymbol: '0',
      ));
      return (rows: rows, resultDigits: '0', digitsMSBtoLSB: const [0]);
    }

    final BigInt b = BigInt.from(base);
    BigInt current = wholeVal;
    int step = 1;
    final List<int> remaindersLSB = [];

    while (current > BigInt.zero) {
      final BigInt q = current ~/ b;
      final int r = (current % b).toInt();
      final String sym = digitSymbol(r, base, useBase12TE: useBase12TE);
      rows.add(DivisionLadderRow(
        stepIndex: step,
        divisorBase: base,
        dividendText: current.toString(),
        quotientText: q.toString(),
        remainderValue: r,
        remainderSymbol: sym,
      ));
      remaindersLSB.add(r);
      current = q;
      step++;
    }

    final List<int> digitsMSB = remaindersLSB.reversed.toList();
    final String resultStr = digitsMSB
        .map((d) => digitSymbol(d, base, useBase12TE: useBase12TE))
        .join();
    return (rows: rows, resultDigits: resultStr, digitsMSBtoLSB: digitsMSB);
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static Base10ConversionResult solve({
    required int convMode,
    required String decimalInput,
    required int targetBase,
    bool useBase12TE = false,
  }) {
    try {
      if (targetBase < 2 || targetBase > 16 || targetBase == 10) {
        return Base10ConversionResult.error(
          convMode: convMode,
          message: 'Please select a target base between 2 and 16 (excluding 10).',
        );
      }

      switch (convMode) {
        case 0:
          return _solveWholeNumber(
            rawInput: decimalInput,
            targetBase: targetBase,
            useBase12TE: useBase12TE,
          );
        case 1:
          return _solveDecimalOrFraction(
            rawInput: decimalInput,
            targetBase: targetBase,
            useBase12TE: useBase12TE,
          );
        case 2:
          return _solveMultiBaseComparator(
            rawInput: decimalInput,
            spotlightBase: targetBase,
            useBase12TE: useBase12TE,
          );
        default:
          return Base10ConversionResult.error(
            convMode: convMode,
            message: 'Unknown Base 10 conversion mode.',
          );
      }
    } catch (e) {
      return Base10ConversionResult.error(
        convMode: convMode,
        message: e is FormatException
            ? e.message
            : 'Please check your Base 10 input and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: WHOLE NUMBER REPEATED DIVISION LADDER (↑ BOTTOM TO TOP)
  // ===========================================================================
  static Base10ConversionResult _solveWholeNumber({
    required String rawInput,
    required int targetBase,
    required bool useBase12TE,
  }) {
    final parsed = _parseWholeBase10(rawInput);
    final BigInt val = parsed.value;
    final String cleanDec = parsed.cleanDisplay;
    final ladder = _runDivisionLadder(val, targetBase, useBase12TE: useBase12TE);
    final String resDigits = ladder.resultDigits;
    final List<int> digitsMSB = ladder.digitsMSBtoLSB;

    // Exact integer reverse verification check using _bigPow (zero precision loss!)
    final List<String> checkTerms = [];
    final List<String> evalTerms = [];
    BigInt checkSum = BigInt.zero;
    for (int i = 0; i < digitsMSB.length; i++) {
      final int power = digitsMSB.length - 1 - i;
      final int dVal = digitsMSB[i];
      final BigInt placeVal = _bigPow(targetBase, power);
      final BigInt termVal = BigInt.from(dVal) * placeVal;
      checkSum += termVal;
      checkTerms.add('($dVal \\times $targetBase^{$power})');
      evalTerms.add(termVal.toString());
    }

    final String keyNote =
    digitKeyDescription(targetBase, useBase12TE: useBase12TE);
    final String resultTex = '${resDigits}_{$targetBase}';
    final String remUpList = ladder.rows.reversed
        .map((r) => r.remainderSymbol)
        .join(', \\; ');

    final List<Base10ConversionStep> steps = [
      Base10ConversionStep(
        stepNumber: 1,
        ruleUsed: 'Repeated Division Rule (Divide by Target Base $targetBase Until Quotient = 0)',
        title: 'Step 1: Set Up the Vertical Division Ladder for \$${cleanDec}_{10}\$ Dividing Repeatedly by Base **$targetBase**!',
        description:
        '${parsed.hadLeadingZeros ? '• Normalized leading zeros cleanly to **\$$cleanDec\$**.\n' : ''}'
            '• Write divisor **$targetBase** on the left of the vertical bracket and **\$$cleanDec\$** on the right.\n'
            '• Divide repeatedly by **$targetBase**, recording every whole quotient directly underneath until reaching the terminal **\$0\$** row, and placing each remainder in the **R** column!'
            '${keyNote.isNotEmpty ? '\n• **$keyNote**.' : ''}',
        mathLinesLaTeX: [
          '${cleanDec}_{10} \\longrightarrow (\\; ? \\;)_{$targetBase}',
        ],
        isRuleRecall: true,
      ),
      Base10ConversionStep(
        stepNumber: 2,
        ruleUsed: 'Execute Every Division Rung Down to Terminal Quotient 0',
        title: 'Step 2: Perform All ${ladder.rows.length} Division Step(s) by **$targetBase** Until Reaching Quotient **0**!',
        description:
        '• **Step-by-Step Division Breakdown:**\n'
            '${ladder.rows.map((r) => '  – **Rung ${r.stepIndex}:** **\$${r.dividendText} \\div $targetBase = ${r.quotientText}\$** with remainder **\$R = ${r.remainderValue}${r.remainderValue >= 10 ? " (${r.remainderSymbol})" : ""}\$**').join('\n')}',
        mathLinesLaTeX: [
          for (final r in ladder.rows)
            '${r.dividendText} \\div $targetBase = ${r.quotientText} \\quad \\text{R } \\mathbf{${r.remainderSymbol}}${r.remainderValue >= 10 ? " \\; (${r.remainderValue})" : ""}',
        ],
      ),
      Base10ConversionStep(
        stepNumber: 3,
        ruleUsed: 'Read Remainders Strictly UPWARDS (↑ Bottom-to-Top!)',
        title: 'Step 3: Follow the Crimson Upward Arrow (↑) From Bottom Remainder to Top → **\$$resultTex\$**!',
        description:
        '• **Exam Guardrail:** The **bottom remainder** is the **Most Significant Digit** (leftmost), and the **top remainder** is the **Least Significant Digit** (rightmost)!\n'
            '• Reading remainders bottom-to-top (**↑**): **\$$remUpList\$** → **\$\\mathbf{$resultTex}\$** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; ${cleanDec}_{10} = \\mathbf{$resultTex}',
        ],
      ),
      Base10ConversionStep(
        stepNumber: 4,
        ruleUsed: 'Exact Reverse Base-10 Expansion Check (Zero Precision Loss!)',
        title: 'Step 4: Verify by Expanding \$$resultTex\$ Back to Base 10 → **\$${checkSum}_{10}\$** ✓!',
        description:
        '• Expand each digit by its exact power of **$targetBase** to guarantee 100% accuracy:\n'
            '• **\$${checkTerms.join(" + ")} = ${evalTerms.join(" + ")} = \\mathbf{${checkSum}_{10}}\$** — matches our original input **\$${cleanDec}_{10}\$** ✓!',
        mathLinesLaTeX: [
          if (digitsMSB.length <= 8) checkTerms.join(' + '),
          '${evalTerms.join(" + ")} = \\mathbf{${checkSum}_{10}} \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Base 10 to ${baseFriendlyName(targetBase)}: } ${cleanDec}_{10} = \\mathbf{$resultTex}';
    return Base10ConversionResult(
      convMode: 0,
      ruleRecallTitle: 'WAEC Vertical Ladder Rule: Divide Until Quotient = 0, Then Read Remainders UPWARDS (↑)!',
      ruleRecallBody:
      'Never stop before reaching the terminal **0** row, and ALWAYS read the **R (Remainder)** column from **bottom to top (↑)** — reading top-to-bottom reverses the entire answer!',
      digitKeyNote: keyNote,
      ladderRows: ladder.rows,
      finalAnswersLaTeX: {
        'Base 10 Input': '${cleanDec}_{10}',
        'Target Base': baseFriendlyName(targetBase),
        'Converted Result': '\\mathbf{$resultTex}',
        'Reverse Check': '${checkSum}_{10} \\; \\checkmark',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; ${cleanDec}_{10} = \\mathbf{$resultTex}',
      ]),
      steps: steps,
      canvasData: Base10CanvasData(
        totalSteps: steps.length,
        visualKind: Base10VisualKind.wholeLadder,
        inputDisplay: cleanDec,
        targetBase: targetBase,
        useBase12TE: useBase12TE,
        ladderRows: ladder.rows,
        wholeResultDigits: resDigits,
        exactResultLaTeX: resultTex,
        ladderHighlightSteps: const [1, 2],
        upwardArrowHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Repeated Division by } $targetBase \\; | \\; \\text{Read Remainders } \\uparrow \\; \\text{Bottom-to-Top}',
        card1Title: 'Base 10 Input',
        card1LaTeX: '${cleanDec}_{10}',
        card2Title: 'Division Rungs',
        card2LaTeX: '\\mathbf{${ladder.rows.length}}',
        card3Title: 'Base $targetBase Result',
        card3LaTeX: '\\mathbf{$resultTex}',
        bottomSummaryLaTeX:
        '${cleanDec}_{10} = \\mathbf{$resultTex} \\quad (\\text{Verified Back to } ${checkSum}_{10} \\; \\checkmark)',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: DECIMALS & COMMON FRACTIONS (EXACT CYCLE DETECTION + NEGATIVE-POWER CHECK)
  // ===========================================================================
  static Base10ConversionResult _solveDecimalOrFraction({
    required String rawInput,
    required int targetBase,
    required bool useBase12TE,
  }) {
    final parsed = _parseExactRationalBase10(rawInput);

    // If pure whole number with no fractional part, delegate cleanly to Mode 0!
    if (parsed.fracNum == BigInt.zero) {
      return _solveWholeNumber(
        rawInput: parsed.wholePart.toString(),
        targetBase: targetBase,
        useBase12TE: useBase12TE,
      );
    }

    // 1. Convert whole part using authentic vertical division ladder (↑)
    final wholeLadder = _runDivisionLadder(
      parsed.wholePart,
      targetBase,
      useBase12TE: useBase12TE,
    );
    final String wholeDigits = wholeLadder.resultDigits;

    // 2. Convert exact fractional part (fracNum / fracDen) by repeated
    //    multiplication with exact rational-state cycle detection!
    final BigInt bBig = BigInt.from(targetBase);
    BigInt curNum = parsed.fracNum;
    BigInt curDen = parsed.fracDen;

    final Map<String, int> seenStates = {};
    final List<FractionMultiplyRow> rawFracRows = [];
    bool isRecurring = false;
    int cycleStartIdx = -1;
    const int maxSteps = 12;

    for (int i = 0; i < maxSteps && curNum != BigInt.zero; i++) {
      final String stateKey = '$curNum/$curDen';
      if (seenStates.containsKey(stateKey)) {
        isRecurring = true;
        cycleStartIdx = seenStates[stateKey]!;
        break;
      }
      seenStates[stateKey] = i;

      final String inDec = _rationalToDecPreview(curNum, curDen, maxDec: 5);
      final String inRat = '$curNum/$curDen';

      final BigInt prodNum = curNum * bBig;
      final String prodDec = _rationalToDecPreview(prodNum, curDen, maxDec: 5);
      final int carry = (prodNum ~/ curDen).toInt();
      final String carrySym =
      digitSymbol(carry, targetBase, useBase12TE: useBase12TE);

      final BigInt remNum = prodNum % curDen;
      final BigInt g = _bigGcd(remNum, curDen);
      final BigInt nextNum = remNum ~/ g;
      final BigInt nextDen = curDen ~/ g;
      final String remDec = _rationalToDecPreview(nextNum, nextDen, maxDec: 5);

      rawFracRows.add(FractionMultiplyRow(
        stepIndex: i + 1,
        inputFracText: inDec,
        inputRationalText: inRat,
        multiplierBase: targetBase,
        productText: prodDec,
        integerCarry: carry,
        carrySymbol: carrySym,
        remainingFracText: remDec,
      ));

      curNum = nextNum;
      curDen = nextDen;
    }

    // Check if the final state right after the loop closes a cycle immediately!
    if (!isRecurring && curNum != BigInt.zero) {
      final String nextKey = '$curNum/$curDen';
      if (seenStates.containsKey(nextKey)) {
        isRecurring = true;
        cycleStartIdx = seenStates[nextKey]!;
      }
    }

    // Tag recurring cycle rows cleanly
    final List<FractionMultiplyRow> fracRows = [
      for (int i = 0; i < rawFracRows.length; i++)
        FractionMultiplyRow(
          stepIndex: rawFracRows[i].stepIndex,
          inputFracText: rawFracRows[i].inputFracText,
          inputRationalText: rawFracRows[i].inputRationalText,
          multiplierBase: rawFracRows[i].multiplierBase,
          productText: rawFracRows[i].productText,
          integerCarry: rawFracRows[i].integerCarry,
          carrySymbol: rawFracRows[i].carrySymbol,
          remainingFracText: rawFracRows[i].remainingFracText,
          isCycleMember: isRecurring && i >= cycleStartIdx,
        ),
    ];

    final bool truncatedLongNonTerminating =
        !isRecurring && curNum != BigInt.zero;

    // Build exact LaTeX & truncated approximation strings
    late String exactFracLaTeX;
    late String approxFracDigits;
    if (isRecurring) {
      final String nonRep = fracRows
          .sublist(0, cycleStartIdx)
          .map((r) => r.carrySymbol)
          .join();
      final String rep = fracRows
          .sublist(cycleStartIdx)
          .map((r) => r.carrySymbol)
          .join();
      exactFracLaTeX = '$nonRep\\overline{$rep}';
      // Build 6-place truncated preview by expanding the cycle
      final StringBuffer buf = StringBuffer(nonRep);
      int guard = 0;
      while (buf.length < 6 && rep.isNotEmpty && guard < 10) {
        buf.write(rep);
        guard++;
      }
      approxFracDigits = '${buf.toString().substring(0, math.min(6, buf.length))}…';
    } else if (truncatedLongNonTerminating) {
      final String rawD = fracRows.map((r) => r.carrySymbol).join();
      exactFracLaTeX = '$rawD\\dots';
      approxFracDigits = '$rawD…';
    } else {
      final String rawD = fracRows.map((r) => r.carrySymbol).join();
      exactFracLaTeX = rawD;
      approxFracDigits = rawD;
    }

    final String exactFullLaTeX = '$wholeDigits.$exactFracLaTeX\\,_{$targetBase}';
    final String keyNote =
    digitKeyDescription(targetBase, useBase12TE: useBase12TE);

    // 3. Build automatic Negative-Power Reverse Verification Check for terminating fractions!
    final List<String> negPowTerms = [];
    final List<String> negPowFracs = [];
    double negPowSum = 0.0;
    if (!isRecurring && !truncatedLongNonTerminating) {
      for (int i = 0; i < fracRows.length; i++) {
        final int exp = i + 1;
        final int d = fracRows[i].integerCarry;
        final BigInt denom = _bigPow(targetBase, exp);
        negPowTerms.add('($d \\times $targetBase^{-$exp})');
        negPowFracs.add('\\frac{$d}{$denom}');
        negPowSum += d / denom.toDouble();
      }
    }

    final String fracInputPreview =
    _rationalToDecPreview(parsed.fracNum, parsed.fracDen, maxDec: 5);

    final List<Base10ConversionStep> steps = [
      Base10ConversionStep(
        stepNumber: 1,
        ruleUsed: 'Split Into Whole Part (Divide ↑) & Fractional Part (Multiply ↓)',
        title: 'Step 1: Separate \$${parsed.exactInputLaTeX}_{10}\$ Into Whole Part (**\$${parsed.wholePart}\$**) & Fractional Part (**\$\\frac{${parsed.fracNum}}{${parsed.fracDen}} = $fracInputPreview\$**)!',
        description:
        '• **Exam Guardrail:** Whole parts and fractional parts use **opposite operations and opposite reading directions**:\n'
            '  – **Whole Part (\$${parsed.wholePart}\$):** Repeated **division** by **$targetBase**, reading remainders **UPWARDS (↑)**.\n'
            '  – **Fractional Part (\$\\frac{${parsed.fracNum}}{${parsed.fracDen}}\$):** Repeated **multiplication** by **$targetBase**, reading integer carries **DOWNWARDS (↓)**!'
            '${keyNote.isNotEmpty ? '\n• **$keyNote**.' : ''}',
        mathLinesLaTeX: [
          '${parsed.exactInputLaTeX}_{10} = \\mathbf{${parsed.wholePart}} + \\mathbf{\\frac{${parsed.fracNum}}{${parsed.fracDen}}}',
        ],
        isRuleRecall: true,
      ),
      Base10ConversionStep(
        stepNumber: 2,
        ruleUsed: 'Part A — Convert Whole Part (${parsed.wholePart}) via Vertical Ladder ↑',
        title: parsed.wholePart == BigInt.zero
            ? 'Step 2 (Whole Part): Whole Part Is **\$0\$**, So the Base-$targetBase Whole Part Is Simply **\$0_{$targetBase}\$**!'
            : 'Step 2 (Whole Part): Repeatedly Divide **\$${parsed.wholePart}\$** by **$targetBase** & Read Remainders ↑ → **\$${wholeDigits}_{$targetBase}\$**!',
        description: parsed.wholePart == BigInt.zero
            ? '• Because **\$${parsed.exactInputLaTeX} < 1\$**, the whole-number part before the radix point is **\$0\$**.'
            : '• **Division Ladder:** ${wholeLadder.rows.map((r) => '${r.dividendText} ÷ $targetBase = ${r.quotientText} R **${r.remainderSymbol}**').join('  →  ')}.\n'
            '• Reading remainders **bottom-to-top (↑)** gives **\$\\mathbf{${wholeDigits}_{$targetBase}}\$**.',
        mathLinesLaTeX: [
          '${parsed.wholePart}_{10} = \\mathbf{${wholeDigits}_{$targetBase}}',
        ],
      ),
      Base10ConversionStep(
        stepNumber: 3,
        ruleUsed: 'Part B — Repeatedly Multiply Fraction by $targetBase & Read Carries DOWNWARDS (↓)',
        title: isRecurring
            ? 'Step 3 (Fraction Part): Multiply Repeatedly by **$targetBase** → Exact Recurring Cycle Detected: **\$0.$exactFracLaTeX\\,_{$targetBase}\$**!'
            : 'Step 3 (Fraction Part): Multiply Repeatedly by **$targetBase** Until Remainder = 0 → **\$0.$exactFracLaTeX\\,_{$targetBase}\$**!',
        description:
        '• Multiply only the **fractional remainder** by **$targetBase** at each step and peel off the integer carry **top-to-bottom (↓)**:\n'
            '${fracRows.map((r) => '  – **Step ${r.stepIndex}:** **\$${r.inputFracText} \\times $targetBase = ${r.productText}\$** → Carry **\$\\mathbf{${r.carrySymbol}}\$**, Remainder **\$${r.remainingFracText}\$**${r.isCycleMember ? " *(in cycle)*" : ""}').join('\n')}'
            '${isRecurring ? '\n• **Exact Cycle Detected:** Because remainder **\$${fracRows[cycleStartIdx].inputRationalText} (${fracRows[cycleStartIdx].inputFracText})\$** repeats, the digits **\$${fracRows.sublist(cycleStartIdx).map((r) => r.carrySymbol).join()}\$** repeat forever — marked with an **overline**: **\$0.$exactFracLaTeX\\,_{$targetBase}\$**!' : ''}',
        mathLinesLaTeX: [
          '\\frac{${parsed.fracNum}}{${parsed.fracDen}}_{10} = \\mathbf{0.$exactFracLaTeX\\,_{$targetBase}}',
        ],
      ),
      Base10ConversionStep(
        stepNumber: 4,
        ruleUsed: isRecurring
            ? 'Combine Whole & Recurring Fractional Parts'
            : 'Combine & Verify via Negative-Power Expansion Check (b⁻¹, b⁻², …)!',
        title: isRecurring
            ? 'Step 4: Combine Both Parts → Exact **\$$exactFullLaTeX\$** (6-Place Approx: **\$${wholeDigits}.$approxFracDigits\\,_{$targetBase}\$**)!'
            : 'Step 4: Combine → **\$$exactFullLaTeX\$** & Verify Fractional Part via Negative Powers (\$${parsed.wholePart} + ${negPowSum.toStringAsFixed(math.min(6, fracRows.length)).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')} = ${parsed.displayInput}_{10}\$ ✓)!',
        description: isRecurring
            ? '• Joining whole part **\$$wholeDigits\$** and recurring fractional part **\$0.$exactFracLaTeX\$** gives:\n'
            '• **Exact Base-$targetBase Form:** **\$\\mathbf{$exactFullLaTeX}\$** (truncated to 6 places: **\$${wholeDigits}.$approxFracDigits\\,_{$targetBase}\$**) ✓!'
            : (truncatedLongNonTerminating
            ? '• Combining both parts gives **\$\\mathbf{$exactFullLaTeX}\$** (exact to $maxSteps base-$targetBase fractional places) ✓!'
            : '• **Negative-Power Reverse Verification:**\n'
            '  – **\$${negPowTerms.join(" + ")} = ${negPowFracs.join(" + ")} = $fracInputPreview\$**.\n'
            '  – Adding whole part **\$${parsed.wholePart}\$** recovers **\$${parsed.displayInput}_{10}\$** 100% identically ✓!'),
        mathLinesLaTeX: [
          '\\therefore \\; ${parsed.exactInputLaTeX}_{10} = \\mathbf{$exactFullLaTeX}',
          if (negPowTerms.isNotEmpty)
            '\\text{Check: } ${negPowTerms.join(" + ")} = ${negPowFracs.join(" + ")} = \\mathbf{$fracInputPreview} \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Decimal / Fraction to Base $targetBase: } ${parsed.exactInputLaTeX}_{10} = \\mathbf{$exactFullLaTeX}';
    return Base10ConversionResult(
      convMode: 1,
      ruleRecallTitle: 'Opposite Directions: Whole Part Reads UPWARDS (↑), Fraction Reads DOWNWARDS (↓)!',
      ruleRecallBody:
      'Convert the **whole part** by repeated **division** (reading remainders **↑**), and the **fractional part** by repeated **multiplication** (peeling integer carries **↓**). If a fractional remainder repeats, mark the exact **recurring cycle** with an overline!',
      digitKeyNote: keyNote,
      ladderRows: wholeLadder.rows,
      fractionRows: fracRows,
      isRecurringFraction: isRecurring,
      finalAnswersLaTeX: {
        'Base 10 Input': '${parsed.exactInputLaTeX}_{10}',
        'Exact Base $targetBase': '\\mathbf{$exactFullLaTeX}',
        if (isRecurring)
          '6-Place Approximation': '${wholeDigits}.$approxFracDigits\\,_{$targetBase}',
        'Fraction Type': isRecurring
            ? '\\text{Recurring Cycle}'
            : (truncatedLongNonTerminating
            ? '\\text{Long Non-Terminating}'
            : '\\text{Terminating } \\checkmark'),
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; ${parsed.exactInputLaTeX}_{10} = \\mathbf{$exactFullLaTeX}',
      ]),
      steps: steps,
      canvasData: Base10CanvasData(
        totalSteps: steps.length,
        visualKind: Base10VisualKind.decimalSplitBoard,
        inputDisplay: parsed.displayInput,
        targetBase: targetBase,
        useBase12TE: useBase12TE,
        ladderRows: wholeLadder.rows,
        fractionRows: fracRows,
        isRecurringFraction: isRecurring,
        recurringStartIndex: cycleStartIdx,
        wholeResultDigits: wholeDigits,
        exactResultLaTeX: exactFullLaTeX,
        ladderHighlightSteps: const [2],
        upwardArrowHighlightSteps: const [2],
        fractionHighlightSteps: const [3],
        downwardArrowHighlightSteps: const [3, 4],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Left: Whole Ladder } (\\uparrow) \\quad | \\quad \\text{Right: Fraction Multiplication } (\\downarrow)',
        card1Title: 'Whole Part ↑',
        card1LaTeX: '${wholeDigits}_{$targetBase}',
        card2Title: 'Fraction Part ↓',
        card2LaTeX: '0.$exactFracLaTeX\\,_{$targetBase}',
        card3Title: 'Combined Result',
        card3LaTeX: '\\mathbf{$exactFullLaTeX}',
        bottomSummaryLaTeX:
        '${parsed.exactInputLaTeX}_{10} = \\mathbf{$exactFullLaTeX}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: MULTI-BASE SIDE-BY-SIDE COMPARATOR (Bases 2, 5, 8, 12 & 16)
  // ===========================================================================
  static Base10ConversionResult _solveMultiBaseComparator({
    required String rawInput,
    required int spotlightBase,
    required bool useBase12TE,
  }) {
    final parsed = _parseWholeBase10(rawInput);
    final BigInt val = parsed.value;
    final String cleanDec = parsed.cleanDisplay;

    const List<int> compareBases = [2, 5, 8, 12, 16];
    final List<MultiBaseComparisonRow> compRows = [];
    for (final b in compareBases) {
      final run = _runDivisionLadder(val, b, useBase12TE: useBase12TE);
      compRows.add(MultiBaseComparisonRow(
        base: b,
        baseName: baseFriendlyName(b),
        resultDigits: run.resultDigits,
        resultLaTeX: '${run.resultDigits}_{$b}',
        digitCount: run.resultDigits.length,
        digitKeyNote: b <= 10
            ? 'Digits 0–${b - 1}'
            : (b == 12
            ? (useBase12TE ? '0–9, T(10), E(11)' : '0–9, A(10), B(11)')
            : '0–9, A(10)–F(15)'),
      ));
    }

    final int activeBase =
    compareBases.contains(spotlightBase) ? spotlightBase : 2;
    final spotlightLadder =
    _runDivisionLadder(val, activeBase, useBase12TE: useBase12TE);

    final List<Base10ConversionStep> steps = [
      Base10ConversionStep(
        stepNumber: 1,
        ruleUsed: 'Same Quantity, Smaller Base = Longer Numeral!',
        title: 'Step 1: Compare \$${cleanDec}_{10}\$ Simultaneously Across Bases 2, 5, 8, 12 & 16!',
        description:
        '• Notice the fundamental law of number bases: **the smaller the base, the more digits are needed** to represent the exact same value **\$${cleanDec}_{10}\$**!\n'
            '${compRows.map((r) => '  – **${r.baseName}:** **\$\\mathbf{${r.resultLaTeX}}\$** (*${r.digitCount} digits*).').join('\n')}',
        mathLinesLaTeX: [
          for (final r in compRows)
            '${cleanDec}_{10} = \\mathbf{${r.resultLaTeX}}',
        ],
        isRuleRecall: true,
      ),
      Base10ConversionStep(
        stepNumber: 2,
        ruleUsed: 'Inspect Spotlight Ladder (Base $activeBase) & Tap Any Table Row!',
        title: 'Step 2: Spotlight Division Ladder for **${baseFriendlyName(activeBase)}** → **\$${spotlightLadder.resultDigits}_{$activeBase}\$**!',
        description:
        '• Tap any base row in the Multi-Base Comparison Table above to switch the live vertical division ladder directly to that base!',
        mathLinesLaTeX: [
          '\\text{Spotlight: } ${cleanDec}_{10} = \\mathbf{${spotlightLadder.resultDigits}_{$activeBase}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Multi-Base Comparator: } ${cleanDec}_{10} \\text{ Across Bases 2, 5, 8, 12 \\& 16}';
    return Base10ConversionResult(
      convMode: 2,
      ruleRecallTitle: 'Number Base Insight: Same Value, Fewer Digits in Higher Bases!',
      ruleRecallBody:
      'Binary (Base 2) needs the **most digits** (only 0 & 1), whereas Hexadecimal (Base 16) compresses the exact same number into the **fewest digits** (4 binary bits = 1 hex digit)!',
      digitKeyNote: digitKeyDescription(activeBase, useBase12TE: useBase12TE),
      ladderRows: spotlightLadder.rows,
      multiBaseRows: compRows,
      finalAnswersLaTeX: {
        for (final r in compRows) r.baseName: '\\mathbf{${r.resultLaTeX}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        compRows.map((r) => r.resultLaTeX).join(' = '),
      ]),
      steps: steps,
      canvasData: Base10CanvasData(
        totalSteps: steps.length,
        visualKind: Base10VisualKind.multiBaseSpotlight,
        inputDisplay: cleanDec,
        targetBase: activeBase,
        useBase12TE: useBase12TE,
        ladderRows: spotlightLadder.rows,
        wholeResultDigits: spotlightLadder.resultDigits,
        exactResultLaTeX: '${spotlightLadder.resultDigits}_{$activeBase}',
        ladderHighlightSteps: const [2],
        upwardArrowHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Spotlight Ladder: } ${cleanDec}_{10} = \\mathbf{${spotlightLadder.resultDigits}_{$activeBase}}',
        card1Title: 'Binary (Base 2)',
        card1LaTeX: '\\mathbf{${compRows[0].resultLaTeX}}',
        card2Title: 'Octal (Base 8)',
        card2LaTeX: '\\mathbf{${compRows[2].resultLaTeX}}',
        card3Title: 'Hex (Base 16)',
        card3LaTeX: '\\mathbf{${compRows[4].resultLaTeX}}',
        bottomSummaryLaTeX:
        '${cleanDec}_{10} = ${compRows[0].resultLaTeX} = ${compRows[1].resultLaTeX} = ${compRows[2].resultLaTeX} = ${compRows[4].resultLaTeX}',
      ),
    );
  }
}