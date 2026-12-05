import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'base_fraction_to_base10_models.dart';

/// Exact overflow-free `BigInt` Rational Arithmetic helper so fractional base
/// conversions (even 8+ digits in Base 16) NEVER overflow 64-bit `int` or lose
/// precision through IEEE-754 `double`!
class _BigFrac {
  final BigInt num;
  final BigInt den;

  const _BigFrac(this.num, this.den);

  static BigInt gcd(BigInt a, BigInt b) {
    BigInt x = a.abs();
    BigInt y = b.abs();
    while (y != BigInt.zero) {
      final BigInt t = x % y;
      x = y;
      y = t;
    }
    return x == BigInt.zero ? BigInt.one : x;
  }

  factory _BigFrac.from(BigInt n, [BigInt? d]) {
    final BigInt denVal = d ?? BigInt.one;
    if (denVal == BigInt.zero) {
      throw const FormatException('Denominator cannot be zero.');
    }
    if (n == BigInt.zero) return _BigFrac(BigInt.zero, BigInt.one);
    final bool neg = (n.isNegative) ^ (denVal.isNegative);
    final BigInt an = n.abs();
    final BigInt ad = denVal.abs();
    final BigInt g = gcd(an, ad);
    final BigInt rn = an ~/ g;
    return _BigFrac(neg ? -rn : rn, ad ~/ g);
  }

  _BigFrac operator +(_BigFrac other) =>
      _BigFrac.from(num * other.den + other.num * den, den * other.den);

  bool get isZero => num == BigInt.zero;
  bool get isInteger => den == BigInt.one;

  String toLaTeX() {
    if (num == BigInt.zero) return '0';
    final String sign = num.isNegative ? '-' : '';
    final BigInt an = num.abs();
    if (den == BigInt.one) return '$sign$an';
    return '$sign\\frac{$an}{$den}';
  }

  String toPlain() {
    if (num == BigInt.zero) return '0';
    final String sign = num.isNegative ? '-' : '';
    final BigInt an = num.abs();
    if (den == BigInt.one) return '$sign$an';
    return '$sign$an/$den';
  }

  String toMixedLaTeX() {
    if (den == BigInt.one || num.abs() < den) return toLaTeX();
    final String sign = num.isNegative ? '-' : '';
    final BigInt an = num.abs();
    final BigInt whole = an ~/ den;
    final BigInt rem = an % den;
    if (rem == BigInt.zero) return '$sign$whole';
    return '$sign$whole\\frac{$rem}{$den}';
  }

  /// Exact Base-10 decimal expansion with cycle detection!
  /// Returns exact LaTeX (with `\overline{...}` if recurring), plain string,
  /// rounded 6-decimal preview, and whether it recurs.
  ({
  String exactLaTeX,
  String exactPlain,
  String rounded6,
  bool isRecurring,
  }) toExactBase10Decimal({int maxCycleSearch = 24}) {
    final String sign = num.isNegative ? '-' : '';
    final BigInt an = num.abs();
    final BigInt whole = an ~/ den;
    BigInt rem = an % den;

    if (rem == BigInt.zero) {
      final String s = '$sign$whole';
      return (exactLaTeX: s, exactPlain: s, rounded6: s, isRecurring: false);
    }

    final Map<BigInt, int> seen = {};
    final List<String> digits = [];
    int cycleStart = -1;
    final BigInt ten = BigInt.from(10);

    for (int i = 0; i < maxCycleSearch && rem != BigInt.zero; i++) {
      if (seen.containsKey(rem)) {
        cycleStart = seen[rem]!;
        break;
      }
      seen[rem] = i;
      rem *= ten;
      digits.add((rem ~/ den).toString());
      rem %= den;
    }

    if (cycleStart == -1 && rem != BigInt.zero && seen.containsKey(rem)) {
      cycleStart = seen[rem]!;
    }

    // Build rounded 6-d.p. approximation directly from exact double ratio
    final double approxD = an.toDouble() / den.toDouble();
    String r6 = approxD.toStringAsFixed(6);
    r6 = r6.replaceFirst(RegExp(r'0+$'), '');
    if (r6.endsWith('.')) r6 = r6.substring(0, r6.length - 1);
    r6 = '$sign$r6';

    if (rem == BigInt.zero) {
      final String exact = '$sign$whole.${digits.join()}';
      return (
      exactLaTeX: exact,
      exactPlain: exact,
      rounded6: exact,
      isRecurring: false,
      );
    }

    if (cycleStart != -1) {
      final String nonRep = digits.sublist(0, cycleStart).join();
      final String rep = digits.sublist(cycleStart).join();
      return (
      exactLaTeX: '$sign$whole.$nonRep\\overline{$rep}',
      exactPlain: '$sign$whole.$nonRep($rep)…',
      rounded6: r6,
      isRecurring: true,
      );
    }

    // Very long cycle (> 24 digits)
    final String trunc = digits.take(8).join();
    return (
    exactLaTeX: '$sign$whole.$trunc\\dots',
    exactPlain: '$sign$whole.$trunc…',
    rounded6: r6,
    isRecurring: true,
    );
  }
}

class BaseFractionToBase10Logic {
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
  // CURATED SS1, WAEC & NECO PRESETS (Zero textbook page numbers!)
  // ===========================================================================
  static const List<BaseFractionPreset> examPresets = [
    // Mode 0: Base Fraction to Base 10
    BaseFractionPreset(
      chipLabel: "Pure Binary Fraction: 0.1101₂ → 0.8125₁₀",
      convMode: 0,
      numberInput: "0.1101",
      sourceBase: 2,
    ),
    BaseFractionPreset(
      chipLabel: "WAEC Mixed Binary: 110.101₂ → 6.625₁₀",
      convMode: 0,
      numberInput: "110.101",
      sourceBase: 2,
    ),
    BaseFractionPreset(
      chipLabel: "Base 4 Fraction: 21.23₄ → 9.6875₁₀",
      convMode: 0,
      numberInput: "21.23",
      sourceBase: 4,
    ),
    BaseFractionPreset(
      chipLabel: "NECO Base 5: 23.14₅ → 13.36₁₀",
      convMode: 0,
      numberInput: "23.14",
      sourceBase: 5,
    ),
    BaseFractionPreset(
      chipLabel: "Recurring Base 3: 12.12₃ → 5 5/9 (5.5̅₁₀)",
      convMode: 0,
      numberInput: "12.12",
      sourceBase: 3,
    ),
    BaseFractionPreset(
      chipLabel: "Octal Fraction: 41.24₈ → 33.3125₁₀",
      convMode: 0,
      numberInput: "41.24",
      sourceBase: 8,
    ),
    BaseFractionPreset(
      chipLabel: "Duodecimal (T, E): 1T.6₁₂ → 22.5₁₀",
      convMode: 0,
      numberInput: "1T.6",
      sourceBase: 12,
      useBase12TE: true,
    ),
    BaseFractionPreset(
      chipLabel: "Hexadecimal Fraction: A2.4₁₆ → 162.25₁₀",
      convMode: 0,
      numberInput: "A2.4",
      sourceBase: 16,
    ),

    // Mode 1: Fractional Base-to-Base Bridge (b1 → 10 → b2)
    BaseFractionPreset(
      chipLabel: "Fractional Bridge: 110.101₂ → Base 4 (12.22₄)",
      convMode: 1,
      numberInput: "110.101",
      sourceBase: 2,
      targetBase: 4,
    ),
    BaseFractionPreset(
      chipLabel: "Fractional Bridge: 21.2₄ → Base 2 (1001.1₂)",
      convMode: 1,
      numberInput: "21.2",
      sourceBase: 4,
      targetBase: 2,
    ),
    BaseFractionPreset(
      chipLabel: "Hex → Binary Bridge: A.8₁₆ → 1010.1₂",
      convMode: 1,
      numberInput: "A.8",
      sourceBase: 16,
      targetBase: 2,
    ),
  ];

  // ===========================================================================
  // EXACT ARITHMETIC & SYMBOL HELPERS
  // ===========================================================================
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

  static int? _charToDigitVal(String ch, int base, {bool useBase12TE = false}) {
    final String u = ch.toUpperCase();
    final int code = u.codeUnitAt(0);
    if (code >= 48 && code <= 57) return code - 48;
    if (base == 12 && useBase12TE) {
      if (u == 'T') return 10;
      if (u == 'E') return 11;
    }
    if (base == 12 && u == 'T') return 10;
    if (base == 12 && u == 'E') return 11;
    if (code >= 65 && code <= 70) return 10 + (code - 65);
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
      List<BaseFractionToBase10Step> steps,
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

  /// Parses & validates a fractional base numeral, normalizing leading/trailing zeros.
  static ({
  String cleanFull,
  String cleanInt,
  String cleanFrac,
  List<int> intDigits,
  List<String> intSyms,
  List<int> fracDigits,
  List<String> fracSyms,
  bool trimmedZeros,
  }) _parseBaseFraction(
      String raw,
      int base, {
        required bool useBase12TE,
      }) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(' ', '')
        .replaceAll(',', '')
        .toUpperCase()
        .trim();
    if (s.isEmpty) {
      throw const FormatException(
        'Please enter a fractional base number (e.g. 110.101, 0.1101, or 23.14).',
      );
    }
    if (s.startsWith('-')) {
      throw const FormatException('Please enter a non-negative fractional number.');
    }
    if (s.startsWith('.')) {
      s = '0$s';
    }
    final List<String> parts = s.split('.');
    if (parts.length != 2 || parts[1].isEmpty) {
      throw const FormatException(
        'Please include a radix (decimal) point "." and at least one fractional digit (e.g. 110.101 or 0.1101).',
      );
    }

    final String rawIntStr = parts[0];
    final String rawFracStr = parts[1];
    if (rawIntStr.length > 12 || rawFracStr.length > 10) {
      throw const FormatException(
        'Please keep whole parts ≤ 12 digits and fractional parts ≤ 10 digits for clean place-value display.',
      );
    }

    final List<int> rawIntVals = [];
    final List<String> rawIntSyms = [];
    for (int i = 0; i < rawIntStr.length; i++) {
      final int? dVal =
      _charToDigitVal(rawIntStr[i], base, useBase12TE: useBase12TE);
      if (dVal == null || dVal >= base) {
        final String allowed = base <= 10
            ? '0 to ${base - 1}'
            : (base == 12 && useBase12TE
            ? '0–9, T (10), E (11)'
            : '0–9, A–${digitSymbol(base - 1, base)}');
        throw FormatException(
          'Invalid digit "${rawIntStr[i]}" in whole part for Base $base! Valid digits in Base $base are $allowed.',
        );
      }
      rawIntVals.add(dVal);
      rawIntSyms.add(digitSymbol(dVal, base, useBase12TE: useBase12TE));
    }

    final List<int> rawFracVals = [];
    final List<String> rawFracSyms = [];
    for (int i = 0; i < rawFracStr.length; i++) {
      final int? dVal =
      _charToDigitVal(rawFracStr[i], base, useBase12TE: useBase12TE);
      if (dVal == null || dVal >= base) {
        final String allowed = base <= 10
            ? '0 to ${base - 1}'
            : (base == 12 && useBase12TE
            ? '0–9, T (10), E (11)'
            : '0–9, A–${digitSymbol(base - 1, base)}');
        throw FormatException(
          'Invalid digit "${rawFracStr[i]}" in fractional part for Base $base! Valid digits in Base $base are $allowed.',
        );
      }
      rawFracVals.add(dVal);
      rawFracSyms.add(digitSymbol(dVal, base, useBase12TE: useBase12TE));
    }

    // Normalize redundant leading zeros on integer part & trailing zeros on fractional part
    int firstIntNZ = 0;
    while (firstIntNZ < rawIntVals.length - 1 && rawIntVals[firstIntNZ] == 0) {
      firstIntNZ++;
    }
    int lastFracNZ = rawFracVals.length - 1;
    while (lastFracNZ > 0 && rawFracVals[lastFracNZ] == 0) {
      lastFracNZ--;
    }

    final bool trimmedZeros =
        firstIntNZ > 0 || lastFracNZ < rawFracVals.length - 1;
    final List<int> intVals = rawIntVals.sublist(firstIntNZ);
    final List<String> intSyms = rawIntSyms.sublist(firstIntNZ);
    final List<int> fracVals = rawFracVals.sublist(0, lastFracNZ + 1);
    final List<String> fracSyms = rawFracSyms.sublist(0, lastFracNZ + 1);

    final String cleanInt = intSyms.join();
    final String cleanFrac = fracSyms.join();
    return (
    cleanFull: '$cleanInt.$cleanFrac',
    cleanInt: cleanInt,
    cleanFrac: cleanFrac,
    intDigits: intVals,
    intSyms: intSyms,
    fracDigits: fracVals,
    fracSyms: fracSyms,
    trimmedZeros: trimmedZeros,
    );
  }

  /// Performs exact BigInt expansion of both whole & fractional parts.
  static ({
  List<RadixPlaceColumn> wholeCols,
  List<RadixPlaceColumn> fracCols,
  BigInt intPartSum,
  _BigFrac fracPartExact,
  _BigFrac grandTotalExact,
  BigInt maxDen,
  BigInt sumScaledNum,
  List<BigInt> scaledNumerators,
  String oversetLaTeX,
  String fullExpandedLaTeX,
  }) _expandExact(
      List<int> intDigits,
      List<String> intSyms,
      List<int> fracDigits,
      List<String> fracSyms,
      int base,
      ) {
    final List<RadixPlaceColumn> wholeCols = [];
    final List<RadixPlaceColumn> fracCols = [];
    final List<String> oversetParts = [];
    final List<String> fullTerms = [];

    BigInt intSum = BigInt.zero;
    for (int i = 0; i < intDigits.length; i++) {
      final int p = intDigits.length - 1 - i;
      final int d = intDigits[i];
      final String sym = intSyms[i];
      final BigInt pVal = _bigPow(base, p);
      final BigInt prod = BigInt.from(d) * pVal;
      intSum += prod;

      wholeCols.add(RadixPlaceColumn(
        digitSymbol: sym,
        digitValue: d,
        base: base,
        powerIndex: p,
        isFractional: false,
        powerLaTeX: '$base^{$p}',
        placeValueLaTeX: '$pVal',
        placeValuePlain: '$pVal',
        termFractionLaTeX: '$prod',
        termPlain: '$prod',
        decimalPreview: '$prod',
      ));
      oversetParts.add('\\overset{$p}{$sym}');
      fullTerms.add('($d \\times $base^{$p})');
    }

    oversetParts.add('\\mathbf{.}');

    final int nFrac = fracDigits.length;
    final BigInt maxDen = _bigPow(base, nFrac);
    final List<BigInt> scaledNums = [];
    _BigFrac fracSum = _BigFrac(BigInt.zero, BigInt.one);

    for (int j = 0; j < nFrac; j++) {
      final int k = j + 1;
      final int d = fracDigits[j];
      final String sym = fracSyms[j];
      final BigInt den = _bigPow(base, k);
      final _BigFrac termF = _BigFrac.from(BigInt.from(d), den);
      fracSum = fracSum + termF;

      final BigInt scaleFactor = maxDen ~/ den;
      scaledNums.add(BigInt.from(d) * scaleFactor);

      final decInfo = termF.toExactBase10Decimal();
      fracCols.add(RadixPlaceColumn(
        digitSymbol: sym,
        digitValue: d,
        base: base,
        powerIndex: -k,
        isFractional: true,
        powerLaTeX: '$base^{-$k}',
        placeValueLaTeX: '\\frac{1}{$den}',
        placeValuePlain: '1/$den',
        termFractionLaTeX: '\\frac{$d}{$den}',
        termPlain: '$d/$den',
        decimalPreview: decInfo.isRecurring ? decInfo.exactPlain : decInfo.rounded6,
      ));
      oversetParts.add('\\overset{-$k}{$sym}');
      fullTerms.add('($d \\times $base^{-$k})');
    }

    final BigInt sumScaledNum =
    scaledNums.fold(BigInt.zero, (a, b) => a + b);
    final _BigFrac grand = _BigFrac.from(intSum) + fracSum;

    return (
    wholeCols: wholeCols,
    fracCols: fracCols,
    intPartSum: intSum,
    fracPartExact: fracSum,
    grandTotalExact: grand,
    maxDen: maxDen,
    sumScaledNum: sumScaledNum,
    scaledNumerators: scaledNums,
    oversetLaTeX: '${oversetParts.join("\\,")}_{$base}',
    fullExpandedLaTeX: fullTerms.join(' + '),
    );
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static BaseFractionToBase10Result solve({
    int convMode = 0,
    required String numberStr,
    required int sourceBase,
    int targetBase = 10,
    bool useBase12TE = false,
  }) {
    try {
      if (sourceBase < 2 || sourceBase > 16 || sourceBase == 10) {
        throw const FormatException(
          'Please choose a source base between 2 and 16 (excluding 10).',
        );
      }
      if (convMode == 1) {
        if (targetBase < 2 || targetBase > 16 || targetBase == 10) {
          throw const FormatException(
            'Please choose a target base between 2 and 16 (excluding 10).',
          );
        }
        if (sourceBase == targetBase) {
          throw FormatException(
            'Source Base ($sourceBase) and Target Base ($targetBase) are the same! Pick a different target base.',
          );
        }
        return _solveFractionalBridge(
          numberStr: numberStr,
          sourceBase: sourceBase,
          targetBase: targetBase,
          useBase12TE: useBase12TE,
        );
      }
      return _solveToBase10(
        numberStr: numberStr,
        sourceBase: sourceBase,
        useBase12TE: useBase12TE,
      );
    } catch (e) {
      return BaseFractionToBase10Result.error(
        convMode: convMode,
        message: e is FormatException
            ? e.message
            : 'Please check your fractional base number and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: OTHER BASE FRACTION TO BASE 10 (EXACT BIGINT + RECURRING OVERLINE)
  // ===========================================================================
  static BaseFractionToBase10Result _solveToBase10({
    required String numberStr,
    required int sourceBase,
    required bool useBase12TE,
  }) {
    final parsed = _parseBaseFraction(
      numberStr,
      sourceBase,
      useBase12TE: useBase12TE,
    );
    final exp = _expandExact(
      parsed.intDigits,
      parsed.intSyms,
      parsed.fracDigits,
      parsed.fracSyms,
      sourceBase,
    );

    final fracDec = exp.fracPartExact.toExactBase10Decimal();
    final totalDec = exp.grandTotalExact.toExactBase10Decimal();
    final String mixedTex = exp.grandTotalExact.toMixedLaTeX();
    final String improperTex = exp.grandTotalExact.toLaTeX();
    final BigInt finalGcd = _BigFrac.gcd(exp.sumScaledNum, exp.maxDen);

    final String keyNote =
    digitKeyDescription(sourceBase, useBase12TE: useBase12TE);

    final List<String> wholeEvalLines = [
      for (final c in exp.wholeCols)
        '${c.digitValue} \\times $sourceBase^{${c.powerIndex}} = ${c.digitValue} \\times ${c.placeValueLaTeX} = \\mathbf{${c.termFractionLaTeX}}',
    ];
    final List<String> fracEvalLines = [
      for (final c in exp.fracCols)
        '${c.digitValue} \\times $sourceBase^{${c.powerIndex}} = ${c.digitValue} \\times ${c.placeValueLaTeX} = ${c.termFractionLaTeX} = \\mathbf{${c.decimalPreview}}',
    ];

    final List<BaseFractionToBase10Step> steps = [
      BaseFractionToBase10Step(
        stepNumber: 1,
        ruleUsed: 'Assign Positive Powers Left of "." & Negative Powers Right of "."',
        title: 'Step 1: Tag Superscript Powers Around the Radix Point → \$${exp.oversetLaTeX}\$!',
        description:
        '${parsed.trimmedZeros ? '• Normalized redundant outer zeros to **\$${parsed.cleanFull}_{$sourceBase}\$**.\n' : ''}'
            '• **Left of Radix Point (`.`):** Non-negative powers **\$0, 1, 2, \\dots\$** going right-to-left.\n'
            '• **Right of Radix Point (`.`):** **Negative powers** **\$-1, -2, -3, \\dots\$** going left-to-right!'
            '${keyNote.isNotEmpty ? '\n• **$keyNote**.' : ''}',
        mathLinesLaTeX: [
          exp.oversetLaTeX,
          if (exp.wholeCols.length + exp.fracCols.length <= 8)
            '${parsed.cleanFull}_{$sourceBase} = ${exp.fullExpandedLaTeX}',
        ],
        isRuleRecall: true,
      ),
      BaseFractionToBase10Step(
        stepNumber: 2,
        ruleUsed: 'Evaluate Whole-Number Part (Left of Radix Point)',
        title: 'Step 2: Expand Whole Part \$${parsed.cleanInt}_{$sourceBase}\$ → **\$${exp.intPartSum}_{10}\$**!',
        description:
        '• Evaluate each whole-number place value and add:\n'
            '  – **\$${exp.wholeCols.map((c) => c.termPlain).join(" + ")} = \\mathbf{${exp.intPartSum}}\$**.',
        mathLinesLaTeX: [
          ...wholeEvalLines,
          '\\text{Whole Part} = ${exp.wholeCols.map((c) => c.termFractionLaTeX).join(" + ")} = \\mathbf{${exp.intPartSum}_{10}}',
        ],
      ),
      BaseFractionToBase10Step(
        stepNumber: 3,
        ruleUsed: 'Negative Exponent Law: b⁻ᵏ = 1 / bᵏ (Right of Radix Point)',
        title: 'Step 3: Rewrite Every Negative Power as a Positive-Power Fraction (\$b^{-k} = \\frac{1}{b^k}\$)!',
        description:
        '• Convert each negative exponent into a clean fraction (exact `BigInt` denominators — zero rounding distortion!):\n'
            '${exp.fracCols.map((c) => '  – **\$${c.digitValue} \\times $sourceBase^{${c.powerIndex}} = ${c.termFractionLaTeX}\$** (*${c.decimalPreview}*)').join('\n')}',
        mathLinesLaTeX: fracEvalLines,
      ),
      BaseFractionToBase10Step(
        stepNumber: 4,
        ruleUsed: 'Exact Rational Sum Over Common Denominator (LCD = ${sourceBase}^${exp.fracCols.length} = ${exp.maxDen})',
        title: 'Step 4: Sum Fractional Part Over LCD = **\$${exp.maxDen}\$** → Exact Mixed Fraction **\$${mixedTex}_{10}\$**!',
        description:
        '• Scale every fractional term to the common denominator **\$${sourceBase}^{${exp.fracCols.length}} = ${exp.maxDen}\$**:\n'
            '  – **\$\\frac{${exp.scaledNumerators.join(" + ")}}{${exp.maxDen}} = \\frac{${exp.sumScaledNum}}{${exp.maxDen}}\$**'
            '${finalGcd > BigInt.one && exp.sumScaledNum > BigInt.zero ? ' → divide top & bottom by **\$\\gcd = $finalGcd\$** → **\$\\mathbf{${exp.fracPartExact.toLaTeX()}}\$**!' : '.'}\n'
            '• Attach whole part **\$${exp.intPartSum}\$**: **\$\\mathbf{${mixedTex}_{10}}\$** (Improper: **\$${improperTex}_{10}\$**).',
        mathLinesLaTeX: [
          '\\text{Fractional Sum} = \\frac{${exp.scaledNumerators.join(" + ")}}{${exp.maxDen}} = \\frac{${exp.sumScaledNum}}{${exp.maxDen}}${finalGcd > BigInt.one && exp.sumScaledNum > BigInt.zero ? " = \\mathbf{${exp.fracPartExact.toLaTeX()}}" : ""}',
          '\\text{Exact Base 10 Fraction} = ${exp.intPartSum} + ${exp.fracPartExact.toLaTeX()} = \\mathbf{${mixedTex}_{10}}',
        ],
      ),
      BaseFractionToBase10Step(
        stepNumber: 5,
        ruleUsed: totalDec.isRecurring
            ? 'Exact Recurring Base-10 Decimal Form (Overline Notation!)'
            : 'Exact Terminating Base-10 Decimal Form',
        title: totalDec.isRecurring
            ? 'Step 5: Divide Exact Fraction → Recurring Decimal **\$${totalDec.exactLaTeX}\\,_{10}\$** (≈ \$${totalDec.rounded6}_{10}\$)!'
            : 'Step 5: Combine Whole + Fractional Decimals → **\$${totalDec.exactLaTeX}_{10}\$** ✓!',
        description: totalDec.isRecurring
            ? '• Because the reduced denominator (**\$${exp.fracPartExact.den}\$**) has prime factors other than 2 and 5, the Base-10 decimal repeats infinitely!\n'
            '• **Exact Recurring Form:** **\$\\mathbf{${totalDec.exactLaTeX}\\,_{10}}\$** *(rounded to 6 d.p.: **\$${totalDec.rounded6}_{10}\$**)* ✓!'
            : '• **Exact Base-10 Decimal:** **\$${exp.intPartSum} + ${fracDec.exactLaTeX} = \\mathbf{${totalDec.exactLaTeX}_{10}}\$** ✓!',
        mathLinesLaTeX: [
          totalDec.isRecurring
              ? '${parsed.cleanFull}_{$sourceBase} = ${mixedTex}_{10} = \\mathbf{${totalDec.exactLaTeX}\\,_{10}} \\approx ${totalDec.rounded6}_{10}'
              : '${parsed.cleanFull}_{$sourceBase} = ${exp.intPartSum} + ${fracDec.exactLaTeX} = \\mathbf{${totalDec.exactLaTeX}_{10}} \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Base-$sourceBase Fraction to Base 10: } ${parsed.cleanFull}_{$sourceBase} = \\mathbf{${totalDec.exactLaTeX}\\,_{10}}';
    return BaseFractionToBase10Result(
      convMode: 0,
      ruleRecallTitle: 'Radix-Point Rule: Positive Powers (0, 1, 2…) Left • Negative Powers (−1, −2, −3…) Right!',
      ruleRecallBody:
      'Every step right of the radix point divides by another factor of **$sourceBase** (**\$b^{-1} = \\frac{1}{b}, \\; b^{-2} = \\frac{1}{b^2}, \\dots\$**). Always compute the **exact fraction first** so repeating Base-10 decimals like **\$5.\\overline{5}_{10}\$** never suffer rounding drift!',
      digitKeyNote: keyNote,
      isRecurringBase10Decimal: totalDec.isRecurring,
      wholeColumns: exp.wholeCols,
      fracColumns: exp.fracCols,
      finalAnswersLaTeX: {
        'Whole Part': '${exp.intPartSum}_{10}',
        'Fractional Part':
        '${exp.fracPartExact.toLaTeX()} \\; (${fracDec.exactLaTeX})',
        'Exact Fraction (Base 10)': '\\mathbf{${mixedTex}_{10}}',
        'Decimal Form (Base 10)': totalDec.isRecurring
            ? '\\mathbf{${totalDec.exactLaTeX}\\,_{10}} \\; (\\approx ${totalDec.rounded6})'
            : '\\mathbf{${totalDec.exactLaTeX}_{10}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; ${parsed.cleanFull}_{$sourceBase} = \\mathbf{${mixedTex}_{10}} = \\mathbf{${totalDec.exactLaTeX}\\,_{10}}',
      ]),
      steps: steps,
      canvasData: BaseFractionCanvasData(
        totalSteps: steps.length,
        visualKind: BaseFractionVisualKind.radixPowerBoard,
        cleanInputDigits: parsed.cleanFull,
        sourceBase: sourceBase,
        targetBase: 10,
        wholeColumns: exp.wholeCols,
        fracColumns: exp.fracCols,
        wholeSumText: '${exp.intPartSum}',
        fracSumPlainText: exp.fracPartExact.toPlain(),
        totalBase10PlainText: totalDec.exactPlain,
        wholeHighlightSteps: const [2],
        radixPointHighlightSteps: const [1],
        negPowerHighlightSteps: const [3, 4],
        headerLaTeX: hTex,
        subHeaderLaTeX: exp.oversetLaTeX,
        card1Title: 'Whole Part',
        card1LaTeX: '${exp.intPartSum}_{10}',
        card2Title: 'Exact Fraction',
        card2LaTeX: '\\mathbf{${mixedTex}_{10}}',
        card3Title: 'Base 10 Decimal',
        card3LaTeX: '\\mathbf{${totalDec.exactLaTeX}\\,_{10}}',
        bottomSummaryLaTeX:
        '${parsed.cleanFull}_{$sourceBase} = \\mathbf{${mixedTex}_{10}} = \\mathbf{${totalDec.exactLaTeX}\\,_{10}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: FRACTIONAL BASE-TO-BASE BRIDGE (b₁ → Exact Base 10 → b₂)
  // ===========================================================================
  static BaseFractionToBase10Result _solveFractionalBridge({
    required String numberStr,
    required int sourceBase,
    required int targetBase,
    required bool useBase12TE,
  }) {
    final parsed = _parseBaseFraction(
      numberStr,
      sourceBase,
      useBase12TE: useBase12TE,
    );
    final exp = _expandExact(
      parsed.intDigits,
      parsed.intSyms,
      parsed.fracDigits,
      parsed.fracSyms,
      sourceBase,
    );

    // Stage 2A: Whole part repeated division by targetBase (↑)
    final List<FracBridgeDivisionRow> ladderRows = [];
    final BigInt dstBig = BigInt.from(targetBase);
    String targetWholeDigits;
    if (exp.intPartSum == BigInt.zero) {
      ladderRows.add(FracBridgeDivisionRow(
        stepIndex: 1,
        divisorBase: targetBase,
        dividendText: '0',
        quotientText: '0',
        remainderSymbol: '0',
      ));
      targetWholeDigits = '0';
    } else {
      BigInt cur = exp.intPartSum;
      int idx = 1;
      final List<String> rems = [];
      while (cur > BigInt.zero) {
        final BigInt q = cur ~/ dstBig;
        final int r = (cur % dstBig).toInt();
        final String sym =
        digitSymbol(r, targetBase, useBase12TE: useBase12TE);
        ladderRows.add(FracBridgeDivisionRow(
          stepIndex: idx,
          divisorBase: targetBase,
          dividendText: cur.toString(),
          quotientText: q.toString(),
          remainderSymbol: sym,
        ));
        rems.add(sym);
        cur = q;
        idx++;
      }
      targetWholeDigits = rems.reversed.join();
    }

    // Stage 2B: Exact rational fractional multiplication by targetBase (↓) with cycle detection
    BigInt cNum = exp.fracPartExact.num;
    BigInt cDen = exp.fracPartExact.den;
    final Map<String, int> seen = {};
    final List<FracBridgeMultiplyRow> rawMult = [];
    bool isRec = false;
    int cycleStart = -1;
    const int maxSteps = 10;

    for (int i = 0; i < maxSteps && cNum != BigInt.zero; i++) {
      final String key = '$cNum/$cDen';
      if (seen.containsKey(key)) {
        isRec = true;
        cycleStart = seen[key]!;
        break;
      }
      seen[key] = i;

      final BigInt prodNum = cNum * dstBig;
      final int carry = (prodNum ~/ cDen).toInt();
      final String carrySym =
      digitSymbol(carry, targetBase, useBase12TE: useBase12TE);
      final BigInt remNum = prodNum % cDen;
      final BigInt g = _BigFrac.gcd(remNum, cDen);
      final BigInt nNum = remNum ~/ g;
      final BigInt nDen = cDen ~/ g;

      rawMult.add(FracBridgeMultiplyRow(
        stepIndex: i + 1,
        inputFracText: '$cNum/$cDen',
        multiplierBase: targetBase,
        productText: '$prodNum/$cDen',
        carrySymbol: carrySym,
        remainingFracText: nNum == BigInt.zero ? '0' : '$nNum/$nDen',
      ));

      cNum = nNum;
      cDen = nDen;
    }

    if (!isRec && cNum != BigInt.zero && seen.containsKey('$cNum/$cDen')) {
      isRec = true;
      cycleStart = seen['$cNum/$cDen']!;
    }

    final List<FracBridgeMultiplyRow> multRows = [
      for (int i = 0; i < rawMult.length; i++)
        FracBridgeMultiplyRow(
          stepIndex: rawMult[i].stepIndex,
          inputFracText: rawMult[i].inputFracText,
          multiplierBase: rawMult[i].multiplierBase,
          productText: rawMult[i].productText,
          carrySymbol: rawMult[i].carrySymbol,
          remainingFracText: rawMult[i].remainingFracText,
          isCycleMember: isRec && i >= cycleStart,
        ),
    ];

    String targetFracLaTeX;
    String targetFracPlain;
    if (multRows.isEmpty) {
      targetFracLaTeX = '0';
      targetFracPlain = '0';
    } else if (isRec) {
      final String nr =
      multRows.sublist(0, cycleStart).map((r) => r.carrySymbol).join();
      final String rep =
      multRows.sublist(cycleStart).map((r) => r.carrySymbol).join();
      targetFracLaTeX = '$nr\\overline{$rep}';
      targetFracPlain = '$nr($rep)';
    } else if (cNum != BigInt.zero) {
      final String s = multRows.map((r) => r.carrySymbol).join();
      targetFracLaTeX = '$s\\dots';
      targetFracPlain = '$s…';
    } else {
      final String s = multRows.map((r) => r.carrySymbol).join();
      targetFracLaTeX = s;
      targetFracPlain = s;
    }

    final String finalTargetLaTeX =
        '$targetWholeDigits.$targetFracLaTeX\\,_{$targetBase}';
    final String finalTargetPlain = '$targetWholeDigits.$targetFracPlain';
    final totalDec = exp.grandTotalExact.toExactBase10Decimal();
    final String mixedTex = exp.grandTotalExact.toMixedLaTeX();

    final String key1 =
    digitKeyDescription(sourceBase, useBase12TE: useBase12TE);
    final String key2 =
    digitKeyDescription(targetBase, useBase12TE: useBase12TE);
    final String combinedKey =
    [key1, key2].where((k) => k.isNotEmpty).join('  •  ');

    final List<BaseFractionToBase10Step> steps = [
      BaseFractionToBase10Step(
        stepNumber: 1,
        ruleUsed: 'Stage 1 — Convert ${parsed.cleanFull} (Base $sourceBase) to Exact Base-10 Bridge',
        title: 'Step 1 (Stage 1): Expand \$${exp.oversetLaTeX}\$ → Exact Base-10 Bridge = **\$${mixedTex}_{10}\$** (\$${totalDec.exactLaTeX}\\,_{10}\$)!',
        description:
        '• **Whole Part:** **\$${parsed.cleanInt}_{$sourceBase} = ${exp.intPartSum}_{10}\$**.\n'
            '• **Fractional Part:** **\$0.${parsed.cleanFrac}_{$sourceBase} = ${exp.fracPartExact.toLaTeX()}\$**.\n'
            '• Keeping the fraction exact avoids any intermediate rounding errors before Stage 2!',
        mathLinesLaTeX: [
          '${parsed.cleanFull}_{$sourceBase} = \\mathbf{${exp.intPartSum}} + \\mathbf{${exp.fracPartExact.toLaTeX()}} = \\mathbf{${mixedTex}_{10}}',
        ],
        isRuleRecall: true,
      ),
      BaseFractionToBase10Step(
        stepNumber: 2,
        ruleUsed: 'Stage 2A — Convert Whole Part (${exp.intPartSum}₁₀) to Base $targetBase via Division ↑',
        title: 'Step 2 (Whole Part ↑): Divide **\$${exp.intPartSum}\$** Repeatedly by **$targetBase** → **\$${targetWholeDigits}_{$targetBase}\$**!',
        description:
        '• ${ladderRows.map((r) => '${r.dividendText} ÷ $targetBase = ${r.quotientText} R **${r.remainderSymbol}**').join('  →  ')}.\n'
            '• Reading remainders **bottom-to-top (↑)** gives **\$\\mathbf{${targetWholeDigits}_{$targetBase}}\$**.',
        mathLinesLaTeX: [
          '${exp.intPartSum}_{10} = \\mathbf{${targetWholeDigits}_{$targetBase}}',
        ],
      ),
      BaseFractionToBase10Step(
        stepNumber: 3,
        ruleUsed: 'Stage 2B — Convert Fractional Part (${exp.fracPartExact.toPlain()}) to Base $targetBase via Multiplication ↓',
        title: 'Step 3 (Fraction Part ↓): Multiply **\$${exp.fracPartExact.toLaTeX()}\$** Repeatedly by **$targetBase** → **\$0.$targetFracLaTeX\\,_{$targetBase}\$**!',
        description:
        '• Peel off integer carries **top-to-bottom (↓)**:\n'
            '${multRows.map((r) => '  – **Step ${r.stepIndex}:** **\$${r.inputFracText} \\times $targetBase = ${r.productText}\$** → Carry **\$\\mathbf{${r.carrySymbol}}\$**, Rem **\$${r.remainingFracText}\$**').join('\n')}',
        mathLinesLaTeX: [
          '${exp.fracPartExact.toLaTeX()} = \\mathbf{0.$targetFracLaTeX\\,_{$targetBase}}',
        ],
      ),
      BaseFractionToBase10Step(
        stepNumber: 4,
        ruleUsed: 'Combine Whole & Fractional Base-$targetBase Parts',
        title: 'Step 4: Join Both Parts → **\$${parsed.cleanFull}_{$sourceBase} = $finalTargetLaTeX\$** ✓!',
        description:
        '• **Complete Fractional Bridge:** **\$${parsed.cleanFull}_{$sourceBase} = ${mixedTex}_{10} = \\mathbf{$finalTargetLaTeX}\$** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; ${parsed.cleanFull}_{$sourceBase} = ${mixedTex}_{10} = \\mathbf{$finalTargetLaTeX}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Fractional Bridge: } ${parsed.cleanFull}_{$sourceBase} \\to ${mixedTex}_{10} \\to \\mathbf{$finalTargetLaTeX}';
    return BaseFractionToBase10Result(
      convMode: 1,
      ruleRecallTitle: 'Fractional Base-to-Base Bridge: Exact Base-10 Rational → Divide Whole ↑ & Multiply Fraction ↓!',
      ruleRecallBody:
      'Always pass through **Base 10 as an exact fraction** (never round mid-way!), then convert the whole part by division (**↑**) and the fractional part by multiplication (**↓**)!',
      digitKeyNote: combinedKey,
      isRecurringBase10Decimal: totalDec.isRecurring,
      wholeColumns: exp.wholeCols,
      fracColumns: exp.fracCols,
      finalAnswersLaTeX: {
        'Source Input': '${parsed.cleanFull}_{$sourceBase}',
        'Exact Base 10 Bridge': '\\mathbf{${mixedTex}_{10}}',
        'Base $targetBase Result': '\\mathbf{$finalTargetLaTeX}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; ${parsed.cleanFull}_{$sourceBase} = \\mathbf{$finalTargetLaTeX}',
      ]),
      steps: steps,
      canvasData: BaseFractionCanvasData(
        totalSteps: steps.length,
        visualKind: BaseFractionVisualKind.fractionalBridgeBoard,
        cleanInputDigits: parsed.cleanFull,
        sourceBase: sourceBase,
        targetBase: targetBase,
        wholeColumns: exp.wholeCols,
        fracColumns: exp.fracCols,
        bridgeLadderRows: ladderRows,
        bridgeMultRows: multRows,
        bridgeFractionRecurring: isRec,
        wholeSumText: '${exp.intPartSum}',
        fracSumPlainText: exp.fracPartExact.toPlain(),
        totalBase10PlainText: totalDec.exactPlain,
        finalTargetPlainText: finalTargetPlain,
        wholeHighlightSteps: const [1],
        negPowerHighlightSteps: const [1],
        bridgeStage2HighlightSteps: const [2, 3, 4],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Stage 1: } ${parsed.cleanFull}_{$sourceBase} = ${mixedTex}_{10} \\quad | \\quad \\text{Stage 2: } \\mathbf{$finalTargetLaTeX}',
        card1Title: 'Source (Base $sourceBase)',
        card1LaTeX: '${parsed.cleanFull}_{$sourceBase}',
        card2Title: 'Base 10 Bridge',
        card2LaTeX: '${mixedTex}_{10}',
        card3Title: 'Base $targetBase Final',
        card3LaTeX: '\\mathbf{$finalTargetLaTeX}',
        bottomSummaryLaTeX:
        '${parsed.cleanFull}_{$sourceBase} = ${mixedTex}_{10} = \\mathbf{$finalTargetLaTeX}',
      ),
    );
  }
}