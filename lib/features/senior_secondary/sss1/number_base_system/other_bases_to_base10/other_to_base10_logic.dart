import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'other_to_base10_models.dart';

class OtherToBase10Logic {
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

  static const List<int> rhsBases = [
    10,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    12,
    16,
  ];

  // ===========================================================================
  // CURATED SS1, WAEC & JAMB PRESETS (Zero textbook page numbers!)
  // ===========================================================================
  static const List<OtherToBase10Preset> examPresets = [
    // Mode 0: Other Base to Base 10
    OtherToBase10Preset(
      chipLabel: "Binary → Base 10: 11011₂ → 27₁₀ (Both Methods)",
      convMode: 0,
      methodChoice: 2,
      numberInput: '11011',
      sourceBase: 2,
    ),
    OtherToBase10Preset(
      chipLabel: "Base 5 → Base 10: 234₅ → 69₁₀ (Expansion)",
      convMode: 0,
      methodChoice: 0,
      numberInput: '234',
      sourceBase: 5,
    ),
    OtherToBase10Preset(
      chipLabel: "Horner's Method: 312₄ → 54₁₀",
      convMode: 0,
      methodChoice: 1,
      numberInput: '312',
      sourceBase: 4,
    ),
    OtherToBase10Preset(
      chipLabel: "Duodecimal (T, E): 17E₁₂ → 239₁₀",
      convMode: 0,
      methodChoice: 0,
      numberInput: '17E',
      sourceBase: 12,
      useBase12TE: true,
    ),
    OtherToBase10Preset(
      chipLabel: "Hexadecimal: 1AB₁₆ → 427₁₀",
      convMode: 0,
      methodChoice: 0,
      numberInput: '1AB',
      sourceBase: 16,
    ),

    // Mode 1: Two-Stage Base-to-Base Bridge (b1 → 10 → b2)
    OtherToBase10Preset(
      chipLabel: "WAEC Bridge: 11011₂ → Base 5 (102₅)",
      convMode: 1,
      numberInput: '11011',
      sourceBase: 2,
      targetBase: 5,
    ),
    OtherToBase10Preset(
      chipLabel: "WAEC Bridge: 324₅ → Base 2 (1011001₂)",
      convMode: 1,
      numberInput: '324',
      sourceBase: 5,
      targetBase: 2,
    ),
    OtherToBase10Preset(
      chipLabel: "Power-of-2 Bridge: 110110₂ → Base 8 (66₈)",
      convMode: 1,
      numberInput: '110110',
      sourceBase: 2,
      targetBase: 8,
    ),
    OtherToBase10Preset(
      chipLabel: "Octal → Hex Bridge: 375₈ → FD₁₆",
      convMode: 1,
      numberInput: '375',
      sourceBase: 8,
      targetBase: 16,
    ),

    // Mode 2: Find Unknown Base x (Classic SS1 & WAEC/JAMB Equations!)
    OtherToBase10Preset(
      chipLabel: "WAEC Find Base x: 23ₓ = 17₁₀ → x = 7",
      convMode: 2,
      numberInput: '23',
      rhsInput: '17',
      targetBase: 10,
    ),
    OtherToBase10Preset(
      chipLabel: "WAEC Quadratic Base x: 124ₓ = 232₅ → x = 7",
      convMode: 2,
      numberInput: '124',
      rhsInput: '232',
      targetBase: 5,
    ),
    OtherToBase10Preset(
      chipLabel: "JAMB Find Base x: 34ₓ = 10011₂ → x = 5",
      convMode: 2,
      numberInput: '34',
      rhsInput: '10011',
      targetBase: 2,
    ),
    OtherToBase10Preset(
      chipLabel: "WAEC Quadratic Base x: 133ₓ = 43₁₀ → x = 5",
      convMode: 2,
      numberInput: '133',
      rhsInput: '43',
      targetBase: 10,
    ),
  ];

  // ===========================================================================
  // EXACT ARITHMETIC & SYMBOL HELPERS (Zero double precision loss!)
  // ===========================================================================

  /// Exact BigInt exponentiation avoiding IEEE-754 `math.pow().toInt()` loss.
  static BigInt _bigPow(int base, int exp) {
    BigInt res = BigInt.one;
    final BigInt b = BigInt.from(base);
    for (int i = 0; i < exp; i++) {
      res *= b;
    }
    return res;
  }

  static String digitSymbol(int val, int base, {bool useBase12TE = false}) {
    if (val < 10) return val.toString();
    if (base == 12 && useBase12TE) {
      if (val == 10) return 'T';
      if (val == 11) return 'E';
    }
    const String hex = '0123456789ABCDEF';
    return hex[val];
  }

  /// Parses a single character into its integer digit value, supporting both
  /// standard `0–9, A–F` and SS1/WAEC Base-12 `T (10), E (11)`.
  static int? _charToDigitVal(String ch, int? knownBase,
      {bool useBase12TE = false}) {
    final String u = ch.toUpperCase();
    final int code = u.codeUnitAt(0);
    if (code >= 48 && code <= 57) return code - 48; // '0'-'9'
    if (knownBase == 12 && useBase12TE) {
      if (u == 'T') return 10;
      if (u == 'E') return 11;
    }
    if (u == 'T' && knownBase == 12) return 10;
    if (u == 'E' && knownBase == 12) return 11;
    if (code >= 65 && code <= 70) return 10 + (code - 65); // 'A'-'F'
    return null;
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
      case 10:
        return 'Denary (Base 10)';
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
    final RegExp symReg = RegExp(r'(→|↑|≈|−|×|÷|=|≠|≤|≥|✓)');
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
      List<OtherToBase10Step> steps,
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

  /// Validates and parses a numeral string in [base], normalizing leading zeros
  /// while preserving the routing boundary for fractional non-base-10 inputs.
  static ({
  String cleanDigits,
  List<int> digitValues,
  List<String> digitSymbols,
  bool hadLeadingZeros,
  }) _parseBaseNumeral(
      String raw,
      int base, {
        required bool useBase12TE,
        String fieldName = 'Number',
      }) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(' ', '')
        .replaceAll(',', '')
        .toUpperCase()
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a valid Base $base numeral for $fieldName.');
    }
    if (s.startsWith('-')) {
      throw const FormatException('Please enter a non-negative numeral.');
    }
    if (s.contains('.')) {
      throw const FormatException(
        'Detected a fractional base number (e.g. 110.101₂)! Please use the dedicated "Decimal Fractions from Other Bases to Base 10" module for fractional base numbers.',
      );
    }
    if (s.length > 20) {
      throw const FormatException(
        'Please keep inputs to 20 digits or fewer for clear place-value display.',
      );
    }

    final List<int> rawVals = [];
    final List<String> rawSyms = [];
    for (int i = 0; i < s.length; i++) {
      final String ch = s[i];
      final int? dVal = _charToDigitVal(ch, base, useBase12TE: useBase12TE);
      if (dVal == null || dVal >= base) {
        final String allowed = base <= 10
            ? '0 to ${base - 1}'
            : (base == 12 && useBase12TE
            ? '0–9, T (10), E (11)'
            : '0–9, A–${digitSymbol(base - 1, base)}');
        throw FormatException(
          'Digit "$ch" is NOT valid in Base $base! Every digit in Base $base must be strictly less than $base (allowed: $allowed).',
        );
      }
      rawVals.add(dVal);
      rawSyms.add(digitSymbol(dVal, base, useBase12TE: useBase12TE));
    }

    // Normalize redundant leading zeros (e.g. "00101" -> "101")
    int firstNonZero = 0;
    while (firstNonZero < rawVals.length - 1 && rawVals[firstNonZero] == 0) {
      firstNonZero++;
    }
    final bool hadLeadingZeros = firstNonZero > 0;
    final List<int> vals = rawVals.sublist(firstNonZero);
    final List<String> syms = rawSyms.sublist(firstNonZero);

    return (
    cleanDigits: syms.join(),
    digitValues: vals,
    digitSymbols: syms,
    hadLeadingZeros: hadLeadingZeros,
    );
  }

  /// Builds Method 1 (Place-Value Expansion) columns & exact Base-10 BigInt sum.
  static ({
  List<PlaceValueColumnData> columns,
  BigInt totalBase10,
  String oversetLaTeX,
  String expandedFormulaLaTeX,
  String evaluatedSumLaTeX,
  }) _computeExpansion(
      List<int> digitValues,
      List<String> digitSymbols,
      int base,
      ) {
    final List<PlaceValueColumnData> cols = [];
    final List<String> oversetParts = [];
    final List<String> expandedTerms = [];
    final List<String> evalTerms = [];
    BigInt sum = BigInt.zero;

    for (int i = 0; i < digitValues.length; i++) {
      final int power = digitValues.length - 1 - i;
      final int dVal = digitValues[i];
      final String dSym = digitSymbols[i];
      final BigInt placeVal = _bigPow(base, power);
      final BigInt prod = BigInt.from(dVal) * placeVal;
      sum += prod;

      cols.add(PlaceValueColumnData(
        positionFromLeft: i,
        digitSymbol: dSym,
        digitValue: dVal,
        base: base,
        powerIndex: power,
        placeValueText: placeVal.toString(),
        productText: prod.toString(),
      ));
      oversetParts.add('\\overset{$power}{$dSym}');
      expandedTerms.add('($dVal \\times $base^{$power})');
      evalTerms.add(prod.toString());
    }

    return (
    columns: cols,
    totalBase10: sum,
    oversetLaTeX: '${oversetParts.join("\\,")}_{$base}',
    expandedFormulaLaTeX: expandedTerms.join(' + '),
    evaluatedSumLaTeX: '${evalTerms.join(" + ")} = \\mathbf{${sum}_{10}}',
    );
  }

  /// Builds Method 2 (Repeated Multiplication / Horner's Method) steps & nested
  /// textbook LaTeX expression.
  static ({
  List<HornerStepData> steps,
  BigInt totalBase10,
  String nestedLaTeX,
  }) _computeHorner(
      List<int> digitValues,
      List<String> digitSymbols,
      int base,
      ) {
    final List<HornerStepData> steps = [];
    final BigInt bBig = BigInt.from(base);
    BigInt acc = BigInt.from(digitValues.first);
    String nested = '${digitValues.first}';

    steps.add(HornerStepData(
      stepIndex: 1,
      incomingDigitSymbol: digitSymbols.first,
      incomingDigitValue: digitValues.first,
      prevAccText: '0',
      base: base,
      multipliedText: '0',
      newAccText: acc.toString(),
      expressionText: 'Start with leftmost digit = ${digitValues.first}',
    ));

    for (int i = 1; i < digitValues.length; i++) {
      final BigInt prev = acc;
      final BigInt mult = prev * bBig;
      final int dVal = digitValues[i];
      acc = mult + BigInt.from(dVal);

      nested = '($nested \\times $base + $dVal)';
      steps.add(HornerStepData(
        stepIndex: i + 1,
        incomingDigitSymbol: digitSymbols[i],
        incomingDigitValue: dVal,
        prevAccText: prev.toString(),
        base: base,
        multipliedText: mult.toString(),
        newAccText: acc.toString(),
        expressionText: '($prev × $base) + $dVal = $mult + $dVal = $acc',
      ));
    }

    return (steps: steps, totalBase10: acc, nestedLaTeX: '$nested = \\mathbf{${acc}_{10}}');
  }

  /// Runs Stage 2 Vertical Repeated-Division Ladder on [base10Val] into [targetBase].
  static ({List<BridgeDivisionRow> rows, String resultDigits})
  _runBridgeDivision(
      BigInt base10Val,
      int targetBase, {
        required bool useBase12TE,
      }) {
    final List<BridgeDivisionRow> rows = [];
    if (base10Val == BigInt.zero) {
      rows.add(BridgeDivisionRow(
        stepIndex: 1,
        divisorBase: targetBase,
        dividendText: '0',
        quotientText: '0',
        remainderValue: 0,
        remainderSymbol: '0',
      ));
      return (rows: rows, resultDigits: '0');
    }

    final BigInt b = BigInt.from(targetBase);
    BigInt cur = base10Val;
    int idx = 1;
    final List<String> remsLSB = [];

    while (cur > BigInt.zero) {
      final BigInt q = cur ~/ b;
      final int r = (cur % b).toInt();
      final String sym = digitSymbol(r, targetBase, useBase12TE: useBase12TE);
      rows.add(BridgeDivisionRow(
        stepIndex: idx,
        divisorBase: targetBase,
        dividendText: cur.toString(),
        quotientText: q.toString(),
        remainderValue: r,
        remainderSymbol: sym,
      ));
      remsLSB.add(sym);
      cur = q;
      idx++;
    }

    return (rows: rows, resultDigits: remsLSB.reversed.join());
  }

  /// Detects if a Base-to-Base conversion sits inside the power-of-2 family
  /// {2, 8, 16} and returns a crisp WAEC/computing grouping cross-check tip!
  static String _powerOf2ShortcutNote(
      String srcDigits,
      int srcBase,
      int dstBase,
      String dstDigits,
      ) {
    final bool srcPow2 = srcBase == 2 || srcBase == 8 || srcBase == 16;
    final bool dstPow2 = dstBase == 2 || dstBase == 8 || dstBase == 16;
    if (!srcPow2 || !dstPow2 || srcBase == dstBase) return '';

    if (srcBase == 2 && dstBase == 8) {
      return 'Exam Grouping Shortcut (Base 2 ↔ Base 8): Because 8 = 2³, group binary bits in 3s from right to left to cross-check directly → ${dstDigits}₈!';
    }
    if (srcBase == 2 && dstBase == 16) {
      return 'Exam Grouping Shortcut (Base 2 ↔ Base 16): Because 16 = 2⁴, group binary bits in 4s from right to left to cross-check directly → ${dstDigits}₁₆!';
    }
    if (srcBase == 8 && dstBase == 2) {
      return 'Exam Grouping Shortcut (Base 8 ↔ Base 2): Expand each octal digit into 3 binary bits to verify ${srcDigits}₈ = ${dstDigits}₂!';
    }
    if (srcBase == 16 && dstBase == 2) {
      return 'Exam Grouping Shortcut (Base 16 ↔ Base 2): Expand each hexadecimal digit into 4 binary bits to verify ${srcDigits}₁₆ = ${dstDigits}₂!';
    }
    return 'Exam Grouping Shortcut (Base 8 ↔ Base 16): Both 8 = 2³ and 16 = 2⁴ are powers of 2 — you can also cross-check by converting through 3-bit / 4-bit binary groups!';
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static OtherToBase10Result solve({
    required int convMode,
    int methodChoice = 2, // Mode 0: 0=Expansion, 1=Horner, 2=Both
    required String numberInput,
    required int sourceBase,
    int targetBase = 10,
    String rhsInput = '',
    bool useBase12TE = false,
  }) {
    try {
      switch (convMode) {
        case 0:
          return _solveToBase10(
            rawInput: numberInput,
            sourceBase: sourceBase,
            methodChoice: methodChoice.clamp(0, 2),
            useBase12TE: useBase12TE,
          );
        case 1:
          return _solveBaseToBaseBridge(
            rawInput: numberInput,
            sourceBase: sourceBase,
            targetBase: targetBase,
            useBase12TE: useBase12TE,
          );
        case 2:
          return _solveUnknownBaseEquation(
            lhsRaw: numberInput,
            rhsRaw: rhsInput,
            rhsBase: targetBase,
            useBase12TE: useBase12TE,
          );
        default:
          return OtherToBase10Result.error(
            convMode: convMode,
            message: 'Unknown Number Base conversion mode.',
          );
      }
    } catch (e) {
      return OtherToBase10Result.error(
        convMode: convMode,
        message: e is FormatException
            ? e.message
            : 'Please check your number base input and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: OTHER BASE TO BASE 10 (METHOD 1 EXPANSION + METHOD 2 HORNER'S)
  // ===========================================================================
  static OtherToBase10Result _solveToBase10({
    required String rawInput,
    required int sourceBase,
    required int methodChoice, // 0=Expansion, 1=Horner, 2=Both
    required bool useBase12TE,
  }) {
    if (sourceBase < 2 || sourceBase > 16 || sourceBase == 10) {
      throw const FormatException(
        'Please select a source base between 2 and 16 (excluding 10).',
      );
    }

    final parsed = _parseBaseNumeral(
      rawInput,
      sourceBase,
      useBase12TE: useBase12TE,
    );
    final exp = _computeExpansion(
      parsed.digitValues,
      parsed.digitSymbols,
      sourceBase,
    );
    final horner = _computeHorner(
      parsed.digitValues,
      parsed.digitSymbols,
      sourceBase,
    );

    final String b10Str = exp.totalBase10.toString();
    final String keyNote =
    digitKeyDescription(sourceBase, useBase12TE: useBase12TE);

    final List<OtherToBase10Step> steps = [];
    if (methodChoice == 0 || methodChoice == 2) {
      steps.add(OtherToBase10Step(
        stepNumber: steps.length + 1,
        ruleUsed: 'Method 1 (Step 1) — Tag Superscript Power Indices Right-to-Left (0, 1, 2, …)',
        title: 'Step ${steps.length + 1}: Label Each Digit of \$${parsed.cleanDigits}_{$sourceBase}\$ With Its Power of **$sourceBase** From Right to Left → \$${exp.oversetLaTeX}\$!',
        description:
        '${parsed.hadLeadingZeros ? '• Normalized redundant leading zeros to **\$${parsed.cleanDigits}_{$sourceBase}\$**.\n' : ''}'
            '• Starting from the **rightmost digit** with power **\$0\$**, assign ascending powers **\$0, 1, 2, \\dots, ${parsed.digitValues.length - 1}\$** directly above each digit.'
            '${keyNote.isNotEmpty ? '\n• **$keyNote**.' : ''}',
        mathLinesLaTeX: [exp.oversetLaTeX],
        isRuleRecall: true,
      ));

      steps.add(OtherToBase10Step(
        stepNumber: steps.length + 1,
        ruleUsed: 'Method 1 (Step 2) — Expand Each Digit × Base Power & Evaluate',
        title: 'Step ${steps.length + 1}: Multiply Every Digit by Its Exact Power of **$sourceBase** & Sum → **\$${b10Str}_{10}\$**!',
        description:
        '• Write the full expanded sum and evaluate every power carefully (**remember \$b^0 = 1\$**!):\n'
            '  – **Expanded Form:** **\$${exp.expandedFormulaLaTeX}\$**.\n'
            '  – **Evaluated Sum:** **\$${exp.evaluatedSumLaTeX}\$** ✓!',
        mathLinesLaTeX: [
          if (exp.columns.length <= 8) exp.expandedFormulaLaTeX,
          exp.evaluatedSumLaTeX,
        ],
      ));
    }

    if (methodChoice == 1 || methodChoice == 2) {
      steps.add(OtherToBase10Step(
        stepNumber: steps.length + 1,
        ruleUsed: 'Method 2 — Repeated Multiplication (Horner\'s Nested Method)',
        title: 'Step ${steps.length + 1}: Multiply Accumulator by **$sourceBase** & Add Next Digit Left-to-Right → **\$${b10Str}_{10}\$**!',
        description:
        '• Start with the leftmost digit (**\$${parsed.digitValues.first}\$**), then repeatedly multiply the running total by **$sourceBase** and add the next digit:\n'
            '${horner.steps.map((h) => '  – **Step ${h.stepIndex}:** ${h.expressionText}').join('\n')}',
        mathLinesLaTeX: [
          if (parsed.digitValues.length <= 8) horner.nestedLaTeX,
          '\\therefore \\; ${parsed.cleanDigits}_{$sourceBase} = \\mathbf{${b10Str}_{10}} \\; \\checkmark',
        ],
        isRuleRecall: methodChoice == 1,
      ));
    }

    final OtherToBase10VisualKind vKind = methodChoice == 0
        ? OtherToBase10VisualKind.expansionBoard
        : (methodChoice == 1
        ? OtherToBase10VisualKind.hornerChainBoard
        : OtherToBase10VisualKind.dualMethodBoard);

    final String hTex =
        '\\textbf{${baseFriendlyName(sourceBase)} to Base 10: } ${parsed.cleanDigits}_{$sourceBase} = \\mathbf{${b10Str}_{10}}';
    return OtherToBase10Result(
      convMode: 0,
      ruleRecallTitle: methodChoice == 1
          ? "Method 2 (Horner's Repeated Multiplication): Multiply by Base & Add Next Digit!"
          : 'Method 1 (Textbook Superscript Expansion): Tag Powers 0, 1, 2… Right-to-Left (Remember b⁰ = 1!)',
      ruleRecallBody:
      'Every digit in Base **$sourceBase** must be strictly less than **$sourceBase**. Both **Place-Value Expansion** and **Repeated Multiplication (Horner\'s)** ALWAYS yield the exact same Base-10 answer!',
      digitKeyNote: keyNote,
      placeColumns: exp.columns,
      hornerSteps: horner.steps,
      finalAnswersLaTeX: {
        'Source Input': '${parsed.cleanDigits}_{$sourceBase}',
        'Base 10 Value': '\\mathbf{${b10Str}_{10}}',
        'Methods Verified': methodChoice == 2
            ? '\\text{Expansion \\& Horner Match } \\checkmark'
            : (methodChoice == 0
            ? '\\text{Place-Value Expansion } \\checkmark'
            : '\\text{Repeated Multiplication } \\checkmark'),
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; ${parsed.cleanDigits}_{$sourceBase} = \\mathbf{${b10Str}_{10}}',
      ]),
      steps: steps,
      canvasData: OtherToBase10CanvasData(
        totalSteps: steps.length,
        visualKind: vKind,
        inputDigits: parsed.cleanDigits,
        sourceBase: sourceBase,
        targetBase: 10,
        base10ValueText: b10Str,
        finalResultDigits: b10Str,
        placeColumns: exp.columns,
        hornerSteps: horner.steps,
        powerTagHighlightSteps: const [1],
        productHighlightSteps: const [2],
        hornerHighlightSteps: [methodChoice == 1 ? 1 : 3],
        headerLaTeX: hTex,
        subHeaderLaTeX: exp.oversetLaTeX,
        card1Title: 'Source Numeral',
        card1LaTeX: '${parsed.cleanDigits}_{$sourceBase}',
        card2Title: 'Highest Power',
        card2LaTeX: '$sourceBase^{${parsed.digitValues.length - 1}}',
        card3Title: 'Base 10 Answer',
        card3LaTeX: '\\mathbf{${b10Str}_{10}}',
        bottomSummaryLaTeX:
        '${parsed.cleanDigits}_{$sourceBase} = \\mathbf{${b10Str}_{10}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: TWO-STAGE BASE-TO-BASE BRIDGE (b₁ → 10 → b₂) — DUPLICATE STEP FIXED!
  // ===========================================================================
  static OtherToBase10Result _solveBaseToBaseBridge({
    required String rawInput,
    required int sourceBase,
    required int targetBase,
    required bool useBase12TE,
  }) {
    if (sourceBase < 2 || sourceBase > 16 || sourceBase == 10) {
      throw const FormatException('Please select a source base between 2 and 16 (excluding 10).');
    }
    if (targetBase < 2 || targetBase > 16 || targetBase == 10) {
      throw const FormatException('Please select a target base between 2 and 16 (excluding 10).');
    }
    if (sourceBase == targetBase) {
      throw FormatException(
        'Source Base ($sourceBase) and Target Base ($targetBase) are the same! Please pick a different target base.',
      );
    }

    final parsed = _parseBaseNumeral(
      rawInput,
      sourceBase,
      useBase12TE: useBase12TE,
    );
    final exp = _computeExpansion(
      parsed.digitValues,
      parsed.digitSymbols,
      sourceBase,
    );
    final BigInt midBase10 = exp.totalBase10;
    final String midStr = midBase10.toString();

    final bridgeDiv = _runBridgeDivision(
      midBase10,
      targetBase,
      useBase12TE: useBase12TE,
    );
    final String finalDigits = bridgeDiv.resultDigits;
    final String finalTex = '${finalDigits}_{$targetBase}';

    final String key1 =
    digitKeyDescription(sourceBase, useBase12TE: useBase12TE);
    final String key2 =
    digitKeyDescription(targetBase, useBase12TE: useBase12TE);
    final String combinedKey = [key1, key2].where((k) => k.isNotEmpty).join('  •  ');
    final String shortcut = _powerOf2ShortcutNote(
      parsed.cleanDigits,
      sourceBase,
      targetBase,
      finalDigits,
    );

    // Clean 4-step pipeline (ZERO duplicate Step 2 cards!)
    final List<OtherToBase10Step> steps = [
      OtherToBase10Step(
        stepNumber: 1,
        ruleUsed: 'Two-Stage Base-10 Bridge Plan (Base $sourceBase → Base 10 → Base $targetBase)',
        title: 'Step 1: Plan the Two-Stage Conversion → Stage 1: \$${parsed.cleanDigits}_{$sourceBase} \\to (\\; ? \\;)_{10}\$, Stage 2: \$(\\text{Base 10}) \\to (\\; ? \\;)_{$targetBase}\$!',
        description:
        '• To convert cleanly between two non-decimal bases, use **Base 10 as your bridge**:\n'
            '  1. **Stage 1:** Expand **\$${parsed.cleanDigits}_{$sourceBase}\$** into Base 10.\n'
            '  2. **Stage 2:** Repeatedly divide the Base-10 bridge value by **$targetBase** and read remainders **UPWARDS (↑)**!',
        mathLinesLaTeX: [
          '${parsed.cleanDigits}_{$sourceBase} \\xrightarrow{\\text{Stage 1}} (\\; ? \\;)_{10} \\xrightarrow{\\text{Stage 2}} (\\; ? \\;)_{$targetBase}',
        ],
        isRuleRecall: true,
      ),
      OtherToBase10Step(
        stepNumber: 2,
        ruleUsed: 'Stage 1 — Convert Base $sourceBase to Base 10 via Superscript Expansion',
        title: 'Step 2 (Stage 1): Expand \$${exp.oversetLaTeX}\$ → Base-10 Bridge Value = **\$${midStr}_{10}\$**!',
        description:
        '• Tag powers **\$0, 1, \\dots, ${parsed.digitValues.length - 1}\$** right-to-left and sum:\n'
            '  – **\$${exp.expandedFormulaLaTeX}\$**\n'
            '  – **\$${exp.evaluatedSumLaTeX}\$**!',
        mathLinesLaTeX: [
          exp.oversetLaTeX,
          if (exp.columns.length <= 7) exp.expandedFormulaLaTeX,
          exp.evaluatedSumLaTeX,
        ],
      ),
      OtherToBase10Step(
        stepNumber: 3,
        ruleUsed: 'Stage 2 — Repeatedly Divide ${midStr}₁₀ by Target Base $targetBase',
        title: 'Step 3 (Stage 2): Divide **\$${midStr}_{10}\$** Repeatedly by **$targetBase** Until Reaching Terminal Quotient **0**!',
        description:
        '• **Vertical Ladder Rungs:**\n'
            '${bridgeDiv.rows.map((r) => '  – **Rung ${r.stepIndex}:** **\$${r.dividendText} \\div $targetBase = ${r.quotientText}\$** R **\$\\mathbf{${r.remainderSymbol}}\$**').join('\n')}',
        mathLinesLaTeX: [
          for (final r in bridgeDiv.rows)
            '${r.dividendText} \\div $targetBase = ${r.quotientText} \\quad \\text{R } \\mathbf{${r.remainderSymbol}}',
        ],
      ),
      OtherToBase10Step(
        stepNumber: 4,
        ruleUsed: 'Read Remainders UPWARDS (↑) to Complete the Bridge!',
        title: 'Step 4: Read Remainders Bottom-to-Top (↑) → **\$${parsed.cleanDigits}_{$sourceBase} = $finalTex\$** ✓!',
        description:
        '• Reading the Stage 2 remainders **bottom-to-top (↑)** gives **\$\\mathbf{$finalTex}\$**.\n'
            '• **Complete Bridge Identity:** **\$${parsed.cleanDigits}_{$sourceBase} = ${midStr}_{10} = \\mathbf{$finalTex}\$** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; ${parsed.cleanDigits}_{$sourceBase} = ${midStr}_{10} = \\mathbf{$finalTex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Base-to-Base Bridge: } ${parsed.cleanDigits}_{$sourceBase} \\to ${midStr}_{10} \\to \\mathbf{$finalTex}';
    return OtherToBase10Result(
      convMode: 1,
      ruleRecallTitle: 'The Base-10 Bridge Strategy: Expand to Base 10 First, Then Divide Into Target Base!',
      ruleRecallBody:
      '**Stage 1** converts Base **$sourceBase** into Denary (**Base 10**) via place-value expansion; **Stage 2** divides that Base-10 value by **$targetBase** down to **0** and reads remainders **UPWARDS (↑)**!',
      digitKeyNote: combinedKey,
      shortcutNote: shortcut,
      placeColumns: exp.columns,
      bridgeLadderRows: bridgeDiv.rows,
      finalAnswersLaTeX: {
        'Source Input': '${parsed.cleanDigits}_{$sourceBase}',
        'Base 10 Bridge': '\\mathbf{${midStr}_{10}}',
        'Base $targetBase Result': '\\mathbf{$finalTex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; ${parsed.cleanDigits}_{$sourceBase} = ${midStr}_{10} = \\mathbf{$finalTex}',
      ]),
      steps: steps,
      canvasData: OtherToBase10CanvasData(
        totalSteps: steps.length,
        visualKind: OtherToBase10VisualKind.twoStageBridgeBoard,
        inputDigits: parsed.cleanDigits,
        sourceBase: sourceBase,
        targetBase: targetBase,
        base10ValueText: midStr,
        finalResultDigits: finalDigits,
        placeColumns: exp.columns,
        bridgeLadderRows: bridgeDiv.rows,
        powerTagHighlightSteps: const [2],
        productHighlightSteps: const [2],
        ladderHighlightSteps: const [3],
        arrowHighlightSteps: const [4],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Left: Stage 1 Expansion } ($sourceBase \\to 10) \\quad | \\quad \\text{Right: Stage 2 Vertical Ladder } (10 \\to $targetBase \\; \\uparrow)',
        card1Title: 'Source (Base $sourceBase)',
        card1LaTeX: '${parsed.cleanDigits}_{$sourceBase}',
        card2Title: 'Base 10 Bridge',
        card2LaTeX: '\\mathbf{${midStr}_{10}}',
        card3Title: 'Base $targetBase Final',
        card3LaTeX: '\\mathbf{$finalTex}',
        bottomSummaryLaTeX:
        '${parsed.cleanDigits}_{$sourceBase} = ${midStr}_{10} = \\mathbf{$finalTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: FIND UNKNOWN BASE x (CLASSIC SS1 CHAPTER 1 & WAEC/JAMB EQUATIONS!)
  // ===========================================================================
  static OtherToBase10Result _solveUnknownBaseEquation({
    required String lhsRaw,
    required String rhsRaw,
    required int rhsBase,
    required bool useBase12TE,
  }) {
    // 1. Parse LHS digits in unknown base x (digits 0-9, A-F)
    final String cleanLhs = MathInputSanitizer.sanitize(lhsRaw)
        .replaceAll(' ', '')
        .replaceAll(',', '')
        .toUpperCase()
        .trim();
    if (cleanLhs.isEmpty) {
      throw const FormatException(
        'Please enter the numeral written in unknown base x (e.g. 23, 124, or 34).',
      );
    }
    if (cleanLhs.contains('.')) {
      throw const FormatException(
        'Please enter a whole-number numeral for unknown base x (e.g. 124).',
      );
    }
    if (cleanLhs.length < 2 || cleanLhs.length > 6) {
      throw const FormatException(
        'Unknown-base numeral must have between 2 and 6 digits (a 1-digit number has the same value in every valid base!).',
      );
    }

    final List<int> lhsVals = [];
    final List<String> lhsSyms = [];
    int maxDigit = 0;
    for (int i = 0; i < cleanLhs.length; i++) {
      final int? dVal = _charToDigitVal(cleanLhs[i], null);
      if (dVal == null) {
        throw FormatException(
          'Invalid digit "${cleanLhs[i]}" in left-hand numeral "$cleanLhs".',
        );
      }
      if (dVal > maxDigit) maxDigit = dVal;
      lhsVals.add(dVal);
      lhsSyms.add(cleanLhs[i]);
    }
    // Strip leading zeros
    int firstNZ = 0;
    while (firstNZ < lhsVals.length - 1 && lhsVals[firstNZ] == 0) {
      firstNZ++;
    }
    final List<int> digits = lhsVals.sublist(firstNZ);
    final List<String> syms = lhsSyms.sublist(firstNZ);
    if (digits.length < 2) {
      throw const FormatException(
        'Leading digit cannot be zero — enter at least 2 significant digits (e.g. 23 or 124).',
      );
    }
    final String lhsCleanStr = syms.join();
    final int minValidBase = math.max(2, maxDigit + 1);

    // 2. Parse & convert RHS into exact Base 10
    if (rhsBase < 2 || rhsBase > 16) {
      throw const FormatException('Right-hand base must be between 2 and 16.');
    }
    final rhsParsed = _parseBaseNumeral(
      rhsRaw,
      rhsBase,
      useBase12TE: useBase12TE,
      fieldName: 'Right-Hand Numeral',
    );
    BigInt rhsVal;
    String rhsConversionDesc = '';
    String rhsConversionLaTeX = '';
    if (rhsBase == 10) {
      rhsVal = BigInt.parse(rhsParsed.cleanDigits);
    } else {
      final rhsExp = _computeExpansion(
        rhsParsed.digitValues,
        rhsParsed.digitSymbols,
        rhsBase,
      );
      rhsVal = rhsExp.totalBase10;
      rhsConversionDesc =
      'Convert **\$${rhsParsed.cleanDigits}_{$rhsBase}\$** to Base 10 first: **\$${rhsExp.expandedFormulaLaTeX} = ${rhsExp.evaluatedSumLaTeX}\$**!';
      rhsConversionLaTeX =
      '${rhsParsed.cleanDigits}_{$rhsBase} = ${rhsExp.expandedFormulaLaTeX} = \\mathbf{${rhsVal}_{10}}';
    }

    // 3. Build symbolic polynomial in x: P(x) = sum d_i * x^(n-1-i) = rhsVal
    final int deg = digits.length - 1;
    final List<String> polyTerms = [];
    final List<String> oversetX = [];
    for (int i = 0; i < digits.length; i++) {
      final int p = deg - i;
      final int d = digits[i];
      oversetX.add('\\overset{$p}{${syms[i]}}');
      if (d == 0) continue;
      if (p == 0) {
        polyTerms.add('$d');
      } else if (p == 1) {
        polyTerms.add(d == 1 ? 'x' : '${d}x');
      } else {
        polyTerms.add(d == 1 ? 'x^{$p}' : '${d}x^{$p}');
      }
    }
    final String lhsPolyTex = polyTerms.join(' + ');

    BigInt evalPoly(int x) {
      BigInt sum = BigInt.zero;
      for (int i = 0; i < digits.length; i++) {
        sum += BigInt.from(digits[i]) * _bigPow(x, deg - i);
      }
      return sum;
    }

    int? solvedX;
    String solveRule = '';
    String solveTitle = '';
    String solveDesc = '';
    List<String> solveMathLines = [];
    String rejectedNote = '';
    String eqPlain = '';

    if (deg == 1) {
      // Linear equation: a*x + b = rhsVal
      final BigInt a = BigInt.from(digits[0]);
      final BigInt b = BigInt.from(digits[1]);
      final BigInt diff = rhsVal - b;
      eqPlain = '${digits[0]}x + ${digits[1]} = $rhsVal';

      if (diff <= BigInt.zero || diff % a != BigInt.zero) {
        throw FormatException(
          'Solving ${digits[0]}x + ${digits[1]} = $rhsVal does not yield a positive whole-number base x! Please check your equation.',
        );
      }
      final int cand = (diff ~/ a).toInt();
      if (cand < minValidBase) {
        throw FormatException(
          'Solving gives x = $cand, which is INVALID because a base must be strictly greater than its largest digit ($maxDigit → x ≥ $minValidBase)!',
        );
      }
      solvedX = cand;
      solveRule = 'Solve Linear Equation for Base x';
      solveTitle =
      'Step ${rhsBase == 10 ? 2 : 3}: Solve \$${digits[0]}x + ${digits[1]} = $rhsVal\$ → **\$x = $cand\$** (Valid since \$$cand > $maxDigit\$)!';
      solveDesc =
      '• Subtract **\$${digits[1]}\$**: **\$${digits[0]}x = $rhsVal - ${digits[1]} = $diff\$**.\n'
          '• Divide by **\$${digits[0]}\$**: **\$x = \\frac{$diff}{${digits[0]}} = \\mathbf{$cand}\$**.\n'
          '• **Validity Check:** Since every digit in **\$${lhsCleanStr}_x\$** is **\$\\le $maxDigit\$**, base **\$x = $cand > $maxDigit\$** is 100% valid ✓!';
      solveMathLines = [
        '${digits[0]}x = $rhsVal - ${digits[1]} = $diff \\implies x = \\mathbf{$cand} \\quad ($cand > $maxDigit \\; \\checkmark)',
      ];
    } else if (deg == 2) {
      // Quadratic equation: a*x^2 + b*x + (c - rhsVal) = 0
      final int a = digits[0];
      final int b = digits[1];
      final int c = digits[2] - rhsVal.toInt();
      final String cSign = c >= 0 ? '+ $c' : '- ${c.abs()}';
      eqPlain = '${a == 1 ? "" : "$a"}x² + ${b}x $cSign = 0';

      final int disc = b * b - 4 * a * c;
      if (disc < 0) {
        throw FormatException(
          'Quadratic equation $eqPlain has negative discriminant ($disc < 0) — no real base x exists!',
        );
      }
      final int sqrtD = math.sqrt(disc).round();
      if (sqrtD * sqrtD != disc) {
        throw FormatException(
          'Quadratic equation $eqPlain has non-integer roots (Δ = $disc is not a perfect square), so no whole-number base x exists!',
        );
      }

      final double r1 = (-b + sqrtD) / (2 * a);
      final double r2 = (-b - sqrtD) / (2 * a);
      final bool r1Int = (r1 - r1.round()).abs() < 1e-9;
      final bool r2Int = (r2 - r2.round()).abs() < 1e-9;

      int? validRoot;
      String? rejText;
      if (r1Int && r1.round() >= minValidBase) {
        validRoot = r1.round();
        rejText = r2Int ? 'x = ${r2.round()}' : 'x = ${r2.toStringAsFixed(2)}';
      } else if (r2Int && r2.round() >= minValidBase) {
        validRoot = r2.round();
        rejText = r1Int ? 'x = ${r1.round()}' : 'x = ${r1.toStringAsFixed(2)}';
      }

      if (validRoot == null) {
        throw FormatException(
          'The roots of $eqPlain ($r1 and $r2) do not produce a valid integer base strictly greater than the largest digit ($maxDigit)!',
        );
      }
      solvedX = validRoot;
      rejectedNote = 'Rejected $rejText (base must be > $maxDigit)';

      final String quadTex =
          '${a == 1 ? "" : "$a"}x^2 ${b == 0 ? "" : "+ ${b}x"} $cSign = 0';
      String factorLine = '';
      if (a == 1 && r1Int && r2Int) {
        final int v1 = r1.round();
        final int v2 = r2.round();
        final String f1 = v1 >= 0 ? '(x - $v1)' : '(x + ${v1.abs()})';
        final String f2 = v2 >= 0 ? '(x - $v2)' : '(x + ${v2.abs()})';
        factorLine = '$f1$f2 = 0 \\implies x = $v1 \\text{ or } x = $v2';
      } else {
        factorLine =
        'x = \\frac{-$b \\pm \\sqrt{$disc}}{${2 * a}} = \\frac{-$b \\pm $sqrtD}{${2 * a}}';
      }

      solveRule = 'Solve Quadratic Base Equation & Reject Invalid/Negative Root!';
      solveTitle =
      'Step ${rhsBase == 10 ? 2 : 3}: Solve \$$quadTex\$ → **\$x = $validRoot\$** (Reject $rejText)!';
      solveDesc =
      '• Bring **\$$rhsVal\$** to the left-hand side to form a standard quadratic equation: **\$$quadTex\$**.\n'
          '• Factorise / solve: **\$$factorLine\$**.\n'
          '• **Textbook Validity Rule:** A number base MUST be a **positive integer strictly greater than every digit** (**\$x > $maxDigit \\implies x \\ge $minValidBase\$**). Therefore reject **$rejText** and keep **\$x = \\mathbf{$validRoot}\$** ✓!';
      solveMathLines = [
        quadTex,
        factorLine,
        '\\therefore \\; x = \\mathbf{$validRoot} \\quad (\\text{since base } x > $maxDigit)',
      ];
    } else {
      // Degree >= 3: strictly monotonic increasing for x >= minValidBase -> binary search!
      eqPlain = '$lhsCleanStr in Base x = $rhsVal₁₀';
      int lo = minValidBase;
      int hi = 10000;
      while (lo <= hi) {
        final int mid = (lo + hi) ~/ 2;
        final BigInt val = evalPoly(mid);
        if (val == rhsVal) {
          solvedX = mid;
          break;
        } else if (val < rhsVal) {
          lo = mid + 1;
        } else {
          hi = mid - 1;
        }
      }
      if (solvedX == null) {
        throw FormatException(
          'No integer base x ≥ $minValidBase satisfies ${lhsCleanStr}_x = ${rhsVal}_10.',
        );
      }
      solveRule = 'Solve Polynomial Base Equation (x ≥ $minValidBase)';
      solveTitle =
      'Step ${rhsBase == 10 ? 2 : 3}: Solve \$$lhsPolyTex = $rhsVal\$ → **\$x = $solvedX\$**!';
      solveDesc =
      '• Testing positive integers **\$x \\ge $minValidBase\$** gives the unique exact solution **\$x = \\mathbf{$solvedX}\$** ✓!';
      solveMathLines = [
        '$lhsPolyTex = $rhsVal \\implies x = \\mathbf{$solvedX}',
      ];
    }

    // Build verification expansion using the solved base x!
    final verifyExp = _computeExpansion(digits, syms, solvedX);
    final List<OtherToBase10Step> steps = [
      OtherToBase10Step(
        stepNumber: 1,
        ruleUsed: 'Expand Unknown-Base Numeral in Powers of x (Base Rule: x > $maxDigit)',
        title: 'Step 1: Expand \$${oversetX.join("\\,")}_x\$ in Powers of \$x\$ → \$$lhsPolyTex\$ (Largest Digit = $maxDigit ⇒ \$x \\ge $minValidBase\$)!',
        description:
        '• Tag powers **\$0, 1, \\dots, $deg\$** from right to left and expand in Base **\$x\$**:\n'
            '  – **\$${lhsCleanStr}_x = $lhsPolyTex\$**.\n'
            '• **Exam Guardrail:** Because **$maxDigit** appears as a digit in **\$${lhsCleanStr}_x\$**, the unknown base MUST satisfy **\$x > $maxDigit\$** (i.e. **\$x \\ge $minValidBase\$**)!',
        mathLinesLaTeX: [
          '${oversetX.join("\\,")}_x = $lhsPolyTex \\quad (x \\ge $minValidBase)',
        ],
        isRuleRecall: true,
      ),
      if (rhsBase != 10)
        OtherToBase10Step(
          stepNumber: 2,
          ruleUsed: 'Convert Right-Hand Side From Base $rhsBase to Base 10',
          title: 'Step 2: Convert RHS \$${rhsParsed.cleanDigits}_{$rhsBase}\$ to Base 10 → **\$${rhsVal}_{10}\$**!',
          description: '• $rhsConversionDesc',
          mathLinesLaTeX: [rhsConversionLaTeX],
        ),
      OtherToBase10Step(
        stepNumber: rhsBase == 10 ? 2 : 3,
        ruleUsed: solveRule,
        title: solveTitle,
        description: solveDesc,
        mathLinesLaTeX: solveMathLines,
      ),
      OtherToBase10Step(
        stepNumber: rhsBase == 10 ? 3 : 4,
        ruleUsed: 'Substitute x = $solvedX Back to Verify Both Sides Match!',
        title: 'Step ${rhsBase == 10 ? 3 : 4}: Verify \$${lhsCleanStr}_{$solvedX} = ${verifyExp.evaluatedSumLaTeX}\$ ✓!',
        description:
        '• Plugging **\$x = $solvedX\$** back into the left-hand side:\n'
            '  – **\$${verifyExp.expandedFormulaLaTeX} = ${verifyExp.evaluatedSumLaTeX}\$** — matches RHS **\$${rhsVal}_{10}\$** 100% ✓!',
        mathLinesLaTeX: [
          '${lhsCleanStr}_{$solvedX} = ${verifyExp.expandedFormulaLaTeX} = \\mathbf{${rhsVal}_{10}} \\; \\checkmark',
        ],
      ),
    ];

    final String rhsTex = '${rhsParsed.cleanDigits}_{$rhsBase}';
    final String hTex =
        '\\textbf{Find Unknown Base } x: \\; ${lhsCleanStr}_x = $rhsTex \\implies x = \\mathbf{$solvedX}';
    return OtherToBase10Result(
      convMode: 2,
      ruleRecallTitle: 'Solving Base Equations: Expand Both Sides to Base 10 & Enforce x > max(digit)!',
      ruleRecallBody:
      'Expand **\$${lhsCleanStr}_x\$** as a polynomial in **\$x\$**, equate to the Base-10 value of the right-hand side, and reject any negative or too-small root (**base \$x\$ MUST exceed the largest digit**)!',
      placeColumns: verifyExp.columns,
      finalAnswersLaTeX: {
        'Equation': '${lhsCleanStr}_x = $rhsTex',
        'Solved Base (x)': '\\mathbf{x = $solvedX}',
        'Validity Check': 'x = $solvedX > $maxDigit \\; \\checkmark',
        'Base 10 Value': '${rhsVal}_{10}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; x = \\mathbf{$solvedX} \\quad (\\text{Verified: } ${lhsCleanStr}_{$solvedX} = ${rhsVal}_{10})',
      ]),
      steps: steps,
      canvasData: OtherToBase10CanvasData(
        totalSteps: steps.length,
        visualKind: OtherToBase10VisualKind.unknownBaseBoard,
        inputDigits: lhsCleanStr,
        sourceBase: solvedX,
        targetBase: rhsBase,
        base10ValueText: rhsVal.toString(),
        finalResultDigits: '$solvedX',
        placeColumns: verifyExp.columns,
        equationPlainText: eqPlain,
        rhsBase10Text: '$rhsVal₁₀',
        minAllowedBase: minValidBase,
        solvedBaseX: solvedX,
        rejectedRootNote: rejectedNote,
        powerTagHighlightSteps: const [1],
        productHighlightSteps: [steps.length],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '${lhsCleanStr}_x = ${rhsVal}_{10} \\implies \\mathbf{x = $solvedX} \\; (x \\ge $minValidBase)',
        card1Title: 'Min Valid Base',
        card1LaTeX: 'x \\ge $minValidBase',
        card2Title: 'RHS (Base 10)',
        card2LaTeX: '${rhsVal}_{10}',
        card3Title: 'Solved Base x',
        card3LaTeX: '\\mathbf{x = $solvedX}',
        bottomSummaryLaTeX:
        '\\therefore \\; x = \\mathbf{$solvedX} \\quad (\\text{Verified: } ${lhsCleanStr}_{$solvedX} = ${rhsVal}_{10} \\; \\checkmark)',
      ),
    );
  }
}