import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'number_base_equations_models.dart';

class NumberBaseEquationsLogic {
  static const List<int> supportedBases = [
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    12,
    16,
  ];

  // ===========================================================================
  // CURATED SS1, WAEC & JAMB NUMBER BASE EQUATION PRESETS (Zero page numbers!)
  // ===========================================================================
  static const List<BaseEquationPreset> examPresets = [
    // Mode 0: Unknown Base x (Linear, Quadratic, Sum-of-Terms & Cubic!)
    BaseEquationPreset(
      chipLabel: "WAEC Quadratic: 132ₓ = 42₁₀ → x = 5",
      eqMode: 0,
      base2: 10,
      p1: "132",
      p3: "42",
    ),
    BaseEquationPreset(
      chipLabel: "WAEC Two-Base: 124ₓ = 232₅ → x = 7",
      eqMode: 0,
      base2: 5,
      p1: "124",
      p3: "232",
    ),
    BaseEquationPreset(
      chipLabel: "JAMB Linear Base: 34ₓ = 10011₂ → x = 5",
      eqMode: 0,
      base2: 2,
      p1: "34",
      p3: "10011",
    ),
    BaseEquationPreset(
      chipLabel: "Sum in Base x: 23ₓ + 14ₓ = 25₁₀ → x = 6",
      eqMode: 0,
      base2: 10,
      p1: "23",
      p2: "14",
      p3: "25",
    ),
    BaseEquationPreset(
      chipLabel: "WAEC Cubic Base x: 1011ₓ = 31₁₀ → x = 3",
      eqMode: 0,
      base2: 10,
      p1: "1011",
      p3: "31",
    ),

    // Mode 1: Missing Digit Inside a Numeral
    BaseEquationPreset(
      chipLabel: "WAEC Missing Digit: 2x3₅ = 68₁₀ → x = 3",
      eqMode: 1,
      base1: 5,
      base2: 10,
      p1: "2x3",
      p2: "68",
    ),
    BaseEquationPreset(
      chipLabel: "Binary Missing Digit: 1x01₂ = 13₁₀ → x = 1",
      eqMode: 1,
      base1: 2,
      base2: 10,
      p1: "1x01",
      p2: "13",
    ),
    BaseEquationPreset(
      chipLabel: "Leading Missing Digit: x24₅ = 89₁₀ → x = 3",
      eqMode: 1,
      base1: 5,
      base2: 10,
      p1: "x24",
      p2: "89",
    ),
    BaseEquationPreset(
      chipLabel: "Two-Base Missing Digit: 1x3₆ = 110111₂ → x = 3",
      eqMode: 1,
      base1: 6,
      base2: 2,
      p1: "1x3",
      p2: "110111",
    ),

    // Mode 2: Linear Equation in Base b
    BaseEquationPreset(
      chipLabel: "WAEC Linear Binary: x + 101₂ = 1110₂ → x = 1001₂",
      eqMode: 2,
      base1: 2,
      coeffsInBaseB: false,
      p1: "1",
      p2: "101",
      p3: "1110",
    ),
    BaseEquationPreset(
      chipLabel: "Linear Base 5: 2x − 13₅ = 31₅ → x = 22₅",
      eqMode: 2,
      base1: 5,
      coeffsInBaseB: false,
      isSubtractOp: true,
      p1: "2",
      p2: "13",
      p3: "31",
    ),
    BaseEquationPreset(
      chipLabel: "All-Binary Linear: 11₂x + 10₂ = 1110₂ → x = 100₂",
      eqMode: 2,
      base1: 2,
      coeffsInBaseB: true,
      p1: "11",
      p2: "10",
      p3: "1110",
    ),

    // Mode 3: Simultaneous Equations in Number Bases
    BaseEquationPreset(
      chipLabel: "WAEC Simultaneous (Base 2): 2x + y = 1101₂, x − y = 100₂",
      eqMode: 3,
      base1: 2,
      coeffsInBaseB: false,
      p1: "2",
      p2: "1",
      p3: "1101",
      p4: "1",
      p5: "-1",
      p6: "100",
    ),
    BaseEquationPreset(
      chipLabel: "Simultaneous (All Base 2): 11₂x + 10₂y = 1011₂, 10₂x − 1₂y = 11₂",
      eqMode: 3,
      base1: 2,
      coeffsInBaseB: true,
      p1: "11",
      p2: "10",
      p3: "1011",
      p4: "10",
      p5: "-1",
      p6: "11",
    ),
    BaseEquationPreset(
      chipLabel: "Simultaneous (Base 5): 3x + 2y = 33₅, 2x − y = 11₅",
      eqMode: 3,
      base1: 5,
      coeffsInBaseB: false,
      p1: "3",
      p2: "2",
      p3: "33",
      p4: "2",
      p5: "-1",
      p6: "11",
    ),
  ];

  // ===========================================================================
  // EXACT BIGINT ARITHMETIC & FORMATTING HELPERS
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

  static String _digitSym(int v) {
    const String hex = '0123456789ABCDEF';
    return hex[v];
  }

  static int? _charToDigit(String ch) {
    final String u = ch.toUpperCase();
    final int c = u.codeUnitAt(0);
    if (c >= 48 && c <= 57) return c - 48;
    if (c >= 65 && c <= 70) return 10 + (c - 65);
    return null;
  }

  /// Exact conversion of a signed BigInt Base-10 integer into Base [base].
  static String _intToBase(BigInt val, int base) {
    if (val == BigInt.zero) return '0';
    final bool neg = val.isNegative;
    BigInt cur = val.abs();
    final BigInt b = BigInt.from(base);
    final List<String> digits = [];
    while (cur > BigInt.zero) {
      digits.add(_digitSym((cur % b).toInt()));
      cur ~/= b;
    }
    final String s = digits.reversed.join();
    return neg ? '-$s' : s;
  }

  /// Formats a reduced exact fraction `num / den` in LaTeX (never prints `/1`!).
  static String _fracLaTeX(BigInt num, BigInt den) {
    if (num == BigInt.zero) return '0';
    final bool neg = num.isNegative ^ den.isNegative;
    final BigInt an = num.abs();
    final BigInt ad = den.abs();
    final BigInt g = _bigGcd(an, ad);
    final BigInt rn = an ~/ g;
    final BigInt rd = ad ~/ g;
    final String sign = neg ? '-' : '';
    if (rd == BigInt.one) return '$sign$rn';
    return '$sign\\frac{$rn}{$rd}';
  }

  /// Validates and converts a signed or unsigned numeral string in [base] to exact BigInt.
  static ({
  String cleanDigits,
  BigInt base10Value,
  String expansionLaTeX,
  }) _parseNumeralInBase(
      String raw,
      int base, {
        required String fieldName,
        bool allowNegative = false,
      }) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(' ', '')
        .replaceAll(',', '')
        .replaceAll('−', '-')
        .toUpperCase()
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a value for $fieldName.');
    }
    bool neg = false;
    if (s.startsWith('-')) {
      if (!allowNegative) {
        throw FormatException('$fieldName must be non-negative.');
      }
      neg = true;
      s = s.substring(1);
    } else if (s.startsWith('+')) {
      s = s.substring(1);
    }
    if (s.isEmpty || s.contains('.')) {
      throw FormatException(
        'Please enter a whole-number Base $base value for $fieldName.',
      );
    }

    BigInt total = BigInt.zero;
    final List<String> terms = [];
    for (int i = 0; i < s.length; i++) {
      final int? d = _charToDigit(s[i]);
      if (d == null || d >= base) {
        throw FormatException(
          'Digit "${s[i]}" is invalid in Base $base ($fieldName)! Digits must be strictly less than $base.',
        );
      }
      final int p = s.length - 1 - i;
      total += BigInt.from(d) * _bigPow(base, p);
      terms.add('($d \\times $base^{$p})');
    }

    final BigInt signedVal = neg ? -total : total;
    final String clean = neg ? '-$s' : s;
    final String expTex = base == 10
        ? '$signedVal'
        : '${neg ? "-[" : ""}${terms.join(" + ")}${neg ? "]" : ""} = $signedVal';
    return (cleanDigits: clean, base10Value: signedVal, expansionLaTeX: expTex);
  }

  /// Formats a linear expression `a*x + b*y` cleanly without `+ 0y` or `1x` glitches!
  static String _formatLinear2VarLaTeX(BigInt a, BigInt b,
      {String v1 = 'x', String v2 = 'y'}) {
    final List<String> parts = [];
    if (a != BigInt.zero) {
      if (a == BigInt.one) {
        parts.add(v1);
      } else if (a == -BigInt.one) {
        parts.add('-$v1');
      } else {
        parts.add('$a$v1');
      }
    }
    if (b != BigInt.zero) {
      final BigInt ab = b.abs();
      final String mag = ab == BigInt.one ? v2 : '$ab$v2';
      if (parts.isEmpty) {
        parts.add(b.isNegative ? '-$mag' : mag);
      } else {
        parts.add(b.isNegative ? '- $mag' : '+ $mag');
      }
    }
    return parts.isEmpty ? '0' : parts.join(' ');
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|±)');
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
          case '±':
            out.write(' \\pm ');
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
      List<BaseEquationStep> steps,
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

  /// Formats a polynomial `sum coeffs[p] * x^p` (highest degree first) cleanly.
  static String _polyLaTeX(Map<int, BigInt> coeffs) {
    final List<int> degs = coeffs.keys.toList()..sort((a, b) => b.compareTo(a));
    final List<String> parts = [];
    for (final p in degs) {
      final BigInt c = coeffs[p]!;
      if (c == BigInt.zero) continue;
      final BigInt ac = c.abs();
      String term;
      if (p == 0) {
        term = '$ac';
      } else if (p == 1) {
        term = ac == BigInt.one ? 'x' : '${ac}x';
      } else {
        term = ac == BigInt.one ? 'x^{$p}' : '${ac}x^{$p}';
      }
      if (parts.isEmpty) {
        parts.add(c.isNegative ? '-$term' : term);
      } else {
        parts.add(c.isNegative ? '- $term' : '+ $term');
      }
    }
    return parts.isEmpty ? '0' : parts.join(' ');
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static BaseEquationResult solve({
    required int eqMode,
    int base1 = 5,
    int base2 = 10,
    bool coeffsInBaseB = false,
    bool isSubtractOp = false,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    String p5Raw = '',
    String p6Raw = '',
  }) {
    try {
      switch (eqMode) {
        case 0:
          return _solveUnknownBaseX(
            lhs1Raw: p1Raw,
            lhs2Raw: p2Raw,
            isSubtract: isSubtractOp,
            rhsRaw: p3Raw,
            rhsBase: base2,
          );
        case 1:
          return _solveMissingDigit(
            patternRaw: p1Raw,
            lhsBase: base1,
            rhsRaw: p2Raw,
            rhsBase: base2,
          );
        case 2:
          return _solveLinearInBaseB(
            workBase: base1,
            coeffsInBaseB: coeffsInBaseB,
            isSubtract: isSubtractOp,
            aRaw: p1Raw,
            cRaw: p2Raw,
            dRaw: p3Raw,
          );
        case 3:
          return _solveSimultaneousInBaseB(
            workBase: base1,
            coeffsInBaseB: coeffsInBaseB,
            a1Raw: p1Raw,
            b1Raw: p2Raw,
            c1Raw: p3Raw,
            a2Raw: p4Raw,
            b2Raw: p5Raw,
            c2Raw: p6Raw,
          );
        default:
          return BaseEquationResult.error(
            eqMode: eqMode,
            message: 'Unknown Number Base Equation mode.',
          );
      }
    } catch (e) {
      return BaseEquationResult.error(
        eqMode: eqMode,
        message: e is FormatException
            ? e.message
            : 'Please check your equation inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: UNKNOWN BASE x EQUATION (Linear, Quadratic, Sum/Diff & Cubic+!)
  // ===========================================================================
  static BaseEquationResult _solveUnknownBaseX({
    required String lhs1Raw,
    required String lhs2Raw, // Optional second term in base x!
    required bool isSubtract,
    required String rhsRaw,
    required int rhsBase,
  }) {
    List<int> parseXDigits(String raw, String fieldName) {
      final String s = MathInputSanitizer.sanitize(raw)
          .replaceAll(' ', '')
          .replaceAll(',', '')
          .toUpperCase()
          .trim();
      if (s.isEmpty) {
        throw FormatException('Please enter a numeral in unknown base x for $fieldName.');
      }
      if (s.contains('.') || s.startsWith('-')) {
        throw FormatException('$fieldName must be a positive whole-number numeral.');
      }
      if (s.length > 7) {
        throw FormatException('$fieldName must have 7 digits or fewer.');
      }
      final List<int> ds = [];
      for (int i = 0; i < s.length; i++) {
        final int? d = _charToDigit(s[i]);
        if (d == null) {
          throw FormatException('Invalid digit "${s[i]}" in $fieldName.');
        }
        ds.add(d);
      }
      return ds;
    }

    final List<int> d1 = parseXDigits(lhs1Raw, 'Left Numeral 1');
    final String lhs1Clean = d1.map(_digitSym).join();
    final bool hasSecond = lhs2Raw.trim().isNotEmpty;
    final List<int> d2 = hasSecond ? parseXDigits(lhs2Raw, 'Left Numeral 2') : const [];
    final String lhs2Clean = d2.map(_digitSym).join();

    int maxDigit = 0;
    for (final d in [...d1, ...d2]) {
      if (d > maxDigit) maxDigit = d;
    }
    final int minAllowedBase = math.max(2, maxDigit + 1);

    // Combine polynomial coefficients of LHS in x
    final Map<int, BigInt> lhsCoeffs = {};
    void addDigits(List<int> ds, int sign) {
      final int n = ds.length;
      for (int i = 0; i < n; i++) {
        final int p = n - 1 - i;
        lhsCoeffs[p] = (lhsCoeffs[p] ?? BigInt.zero) + BigInt.from(sign * ds[i]);
      }
    }

    addDigits(d1, 1);
    if (hasSecond) addDigits(d2, isSubtract ? -1 : 1);

    // Remove zero higher-degree coefficients
    lhsCoeffs.removeWhere((_, v) => v == BigInt.zero);
    final int degree = lhsCoeffs.keys.isEmpty
        ? 0
        : lhsCoeffs.keys.reduce(math.max);
    if (degree == 0) {
      throw const FormatException(
        'The variable x cancels out completely! Enter at least one multi-digit numeral in Base x (e.g. 132 or 23).',
      );
    }

    // Parse & convert RHS to Base 10
    final rhs = _parseNumeralInBase(
      rhsRaw,
      rhsBase,
      fieldName: 'Right-Hand Side',
    );
    final BigInt rhs10 = rhs.base10Value;

    // Polynomial P(x) = LHS(x) - rhs10 = 0
    final Map<int, BigInt> polyZero = Map<int, BigInt>.from(lhsCoeffs);
    polyZero[0] = (polyZero[0] ?? BigInt.zero) - rhs10;

    final String lhsStrTex = hasSecond
        ? '${lhs1Clean}_x ${isSubtract ? "-" : "+"} ${lhs2Clean}_x'
        : '${lhs1Clean}_x';
    final String rhsStrTex = '${rhs.cleanDigits}_{$rhsBase}';
    final String lhsPolyTex = _polyLaTeX(lhsCoeffs);
    final String stdPolyTex = '${_polyLaTeX(polyZero)} = 0';

    BigInt evalLhs(int x) {
      BigInt sum = BigInt.zero;
      for (final entry in lhsCoeffs.entries) {
        sum += entry.value * _bigPow(x, entry.key);
      }
      return sum;
    }

    int? solvedX;
    double? rejectedRoot;
    String solveRule = '';
    String solveTitle = '';
    String solveDesc = '';
    List<String> solveMathLines = [];
    String eqPlain = '';

    if (degree == 1) {
      final BigInt a = lhsCoeffs[1]!;
      final BigInt b = lhsCoeffs[0] ?? BigInt.zero;
      final BigInt diff = rhs10 - b;
      eqPlain = '${a}x + $b = $rhs10';

      if (a == BigInt.zero || diff % a != BigInt.zero) {
        throw FormatException(
          'Solving ${a}x + $b = $rhs10 does not give a whole-number base x!',
        );
      }
      final BigInt cand = diff ~/ a;
      if (cand < BigInt.from(minAllowedBase)) {
        throw FormatException(
          'Solving yields x = $cand, which is INVALID because a base must be strictly greater than its largest digit ($maxDigit → x ≥ $minAllowedBase)!',
        );
      }
      solvedX = cand.toInt();
      solveRule = 'Solve Linear Equation for Base x';
      solveTitle =
      'Step ${rhsBase == 10 ? 2 : 3}: Solve \$$lhsPolyTex = $rhs10\$ → **\$x = $solvedX\$** (Valid since \$$solvedX > $maxDigit\$)!';
      solveDesc =
      '• Isolate **\$x\$**: **\$${a}x = $rhs10 ${b.isNegative ? "+ ${b.abs()}" : "- $b"} = $diff\$**.\n'
          '• Divide by **\$$a\$**: **\$x = ${_fracLaTeX(diff, a)} = \\mathbf{$solvedX}\$**.\n'
          '• **Validity Rule:** Every digit is **\$\\le $maxDigit\$**, so **\$x = $solvedX \\ge $minAllowedBase\$** is 100% valid ✓!';
      solveMathLines = [
        '$lhsPolyTex = $rhs10',
        '${a}x = $diff \\implies x = \\mathbf{$solvedX} \\quad ($solvedX > $maxDigit \\; \\checkmark)',
      ];
    } else if (degree == 2) {
      final BigInt a = lhsCoeffs[2]!;
      final BigInt b = lhsCoeffs[1] ?? BigInt.zero;
      final BigInt c = polyZero[0] ?? BigInt.zero;

      // Exact BigInt discriminant with CLEAN signed LaTeX (NO double-minus "9 - -160"!)
      final BigInt bSq = b * b;
      final BigInt fourAC = BigInt.from(4) * a * c;
      final BigInt disc = bSq - fourAC;
      eqPlain = '${_polyLaTeX(polyZero).replaceAll("{", "").replaceAll("}", "")} = 0';

      if (disc.isNegative) {
        throw FormatException(
          'Quadratic equation has negative discriminant (Δ = $disc < 0) — no real base x exists!',
        );
      }
      final int discInt = disc.toInt();
      final int sqrtD = math.sqrt(discInt).round();
      if (BigInt.from(sqrtD) * BigInt.from(sqrtD) != disc) {
        throw FormatException(
          'Discriminant Δ = $disc is not a perfect square — no whole-number integer base x exists!',
        );
      }

      final BigInt twoA = BigInt.from(2) * a;
      final BigInt num1 = -b + BigInt.from(sqrtD);
      final BigInt num2 = -b - BigInt.from(sqrtD);
      final double r1 = num1.toDouble() / twoA.toDouble();
      final double r2 = num2.toDouble() / twoA.toDouble();
      final bool r1Int = num1 % twoA == BigInt.zero;
      final bool r2Int = num2 % twoA == BigInt.zero;

      if (r1Int && (num1 ~/ twoA).toInt() >= minAllowedBase) {
        solvedX = (num1 ~/ twoA).toInt();
        rejectedRoot = r2;
      } else if (r2Int && (num2 ~/ twoA).toInt() >= minAllowedBase) {
        solvedX = (num2 ~/ twoA).toInt();
        rejectedRoot = r1;
      }

      if (solvedX == null) {
        throw FormatException(
          'Quadratic roots (${r1.toStringAsFixed(2)} and ${r2.toStringAsFixed(2)}) do not give a valid integer base strictly greater than $maxDigit!',
        );
      }

      final String cleanFourACSign = fourAC.isNegative
          ? '$bSq + ${fourAC.abs()}'
          : '$bSq - $fourAC';
      final String rejStr = (rejectedRoot! - rejectedRoot.round()).abs() < 1e-9
          ? '${rejectedRoot.round()}'
          : rejectedRoot.toStringAsFixed(2);

      String factorLine = '';
      if (a == BigInt.one && r1Int && r2Int) {
        final int v1 = (num1 ~/ twoA).toInt();
        final int v2 = (num2 ~/ twoA).toInt();
        final String f1 = v1 >= 0 ? '(x - $v1)' : '(x + ${v1.abs()})';
        final String f2 = v2 >= 0 ? '(x - $v2)' : '(x + ${v2.abs()})';
        factorLine = '$f1$f2 = 0 \\implies x = $v1 \\text{ or } x = $v2';
      }

      solveRule = 'Solve Quadratic Equation & Enforce Base Rule (x > $maxDigit)';
      solveTitle =
      'Step ${rhsBase == 10 ? 2 : 3}: Solve \$$stdPolyTex\$ → **\$x = $solvedX\$** (Reject \$x = $rejStr\$)!';
      solveDesc =
      '• **Standard Quadratic Form:** **\$$stdPolyTex\$**.\n'
          '• **Discriminant Check (Clean Sign Handling):** **\$\\Delta = b^2 - 4ac = ($b)^2 - 4($a)($c) = $cleanFourACSign = $disc = $sqrtD^2\$**.\n'
          '• **Roots:** **\$x = $solvedX\$** or **\$x = $rejStr\$**.\n'
          '• **Validity Filter:** A number base MUST be a positive integer strictly greater than the largest digit (**\$x > $maxDigit \\implies x \\ge $minAllowedBase\$**). Reject **\$x = $rejStr\$** and keep **\$x = \\mathbf{$solvedX}\$** ✓!';
      solveMathLines = [
        stdPolyTex,
        '\\Delta = ($b)^2 - 4($a)($c) = $cleanFourACSign = \\mathbf{$disc} = $sqrtD^2',
        if (factorLine.isNotEmpty)
          factorLine
        else
          'x = \\frac{${-b} \\pm $sqrtD}{$twoA} \\implies x = $solvedX \\text{ or } x = $rejStr',
        '\\therefore \\; x = \\mathbf{$solvedX} \\quad (\\text{Reject } x = $rejStr < $minAllowedBase)',
      ];
    } else {
      // Degree >= 3 (e.g. WAEC cubic 1011_x = 31_10) -> Exact integer search for x >= minAllowedBase!
      eqPlain = '$lhs1Clean (Base x) = $rhs10₁₀';
      for (int cand = minAllowedBase; cand <= 1000; cand++) {
        final BigInt val = evalLhs(cand);
        if (val == rhs10) {
          solvedX = cand;
          break;
        }
        // Only break early if all coefficients are non-negative (strictly increasing)
        if (!hasSecond && val > rhs10) break;
      }
      if (solvedX == null) {
        throw FormatException(
          'No integer base x ≥ $minAllowedBase satisfies $lhsStrTex = $rhsStrTex.',
        );
      }
      solveRule = 'Solve Degree-$degree Polynomial Base Equation (x ≥ $minAllowedBase)';
      solveTitle =
      'Step ${rhsBase == 10 ? 2 : 3}: Solve \$$lhsPolyTex = $rhs10\$ for Integer \$x \\ge $minAllowedBase\$ → **\$x = $solvedX\$**!';
      solveDesc =
      '• Since **\$x \\ge $minAllowedBase\$** and the polynomial increases strictly for positive integers, testing **\$x = $solvedX\$** yields the exact root:\n'
          '  – **\$${_polyLaTeX(lhsCoeffs)}\$** evaluated at **\$x = $solvedX\$** equals **\$$rhs10\$** ✓!';
      solveMathLines = [
        stdPolyTex,
        '\\text{Testing } x = $solvedX \\; (\\ge $minAllowedBase): \\quad \\text{LHS} = \\mathbf{$rhs10} = \\text{RHS} \\; \\checkmark',
      ];
    }

    // Build digit slots for primary LHS numeral
    final List<EquationDigitSlot> slots = [
      for (int i = 0; i < d1.length; i++)
        EquationDigitSlot(
          symbol: _digitSym(d1[i]),
          numericValue: d1[i],
          powerIndex: d1.length - 1 - i,
          placeValueText: 'x^${d1.length - 1 - i}',
        ),
    ];

    final List<BaseEquationStep> steps = [
      BaseEquationStep(
        stepNumber: 1,
        ruleUsed: 'Expand Base-x Numeral(s) in Powers of x (Domain: x ≥ $minAllowedBase)',
        title: 'Step 1: Expand \$$lhsStrTex\$ in Powers of \$x\$ → \$$lhsPolyTex\$ (Largest Digit = $maxDigit ⇒ \$x \\ge $minAllowedBase\$)!',
        description:
        '• Expand every numeral written in unknown base **\$x\$** into Base 10:\n'
            '  – **\$$lhsStrTex = $lhsPolyTex\$**.\n'
            '• **Mandatory Base Validity Rule:** Because **$maxDigit** appears as a digit, base **\$x\$** MUST satisfy **\$x > $maxDigit\$** (so **\$x \\ge $minAllowedBase\$**)!',
        mathLinesLaTeX: [
          '$lhsStrTex = $lhsPolyTex \\quad (x \\ge $minAllowedBase)',
        ],
        isRuleRecall: true,
      ),
      if (rhsBase != 10)
        BaseEquationStep(
          stepNumber: 2,
          ruleUsed: 'Convert Right-Hand Side From Base $rhsBase to Base 10',
          title: 'Step 2: Expand RHS \$$rhsStrTex\$ Into Base 10 → **\$${rhs10}_{10}\$**!',
          description:
          '• Convert the right-hand side to Base 10 so both sides share the same base:\n'
              '  – **\$$rhsStrTex = ${rhs.expansionLaTeX}_{10}\$**.',
          mathLinesLaTeX: ['$rhsStrTex = ${rhs.expansionLaTeX}_{10}'],
        ),
      BaseEquationStep(
        stepNumber: rhsBase == 10 ? 2 : 3,
        ruleUsed: solveRule,
        title: solveTitle,
        description: solveDesc,
        mathLinesLaTeX: solveMathLines,
      ),
      BaseEquationStep(
        stepNumber: rhsBase == 10 ? 3 : 4,
        ruleUsed: 'Back-Substitution Verification Check',
        title: 'Step ${rhsBase == 10 ? 3 : 4}: Substitute \$x = $solvedX\$ Back Into LHS → **\$${evalLhs(solvedX)}_{10} = ${rhs10}_{10}\$** ✓!',
        description:
        '• Substituting **\$x = $solvedX\$** into **\$$lhsPolyTex\$** gives **\$${evalLhs(solvedX)}_{10}\$**, matching the right-hand side **\$${rhs10}_{10}\$** identically ✓!',
        mathLinesLaTeX: [
          '\\text{Check at } x = $solvedX: \\; \\text{LHS} = \\mathbf{${evalLhs(solvedX)}_{10}} = \\text{RHS} \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Solve for Unknown Base } x: \\; $lhsStrTex = $rhsStrTex \\implies \\mathbf{x = $solvedX}';
    return BaseEquationResult(
      eqMode: 0,
      ruleRecallTitle: 'Solving for Unknown Base x: Expand Both Sides to Base 10 & Check x > max(digit)!',
      ruleRecallBody:
      'Every quadratic base equation gives two roots — ALWAYS reject any negative root or any root **\$\\le \\max(\\text{digits})\$**!',
      finalAnswersLaTeX: {
        'Equation': '$lhsStrTex = $rhsStrTex',
        'Solved Base (x)': '\\mathbf{x = $solvedX}',
        'Base Domain Rule': 'x = $solvedX \\ge $minAllowedBase \\; \\checkmark',
        'Base 10 Value': '${rhs10}_{10}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; x = \\mathbf{$solvedX} \\quad (x > $maxDigit \\; \\checkmark)',
      ]),
      steps: steps,
      canvasData: BaseEquationCanvasData(
        totalSteps: steps.length,
        visualKind: BaseEquationVisualKind.unknownBaseValidityBoard,
        workBase: solvedX,
        digitSlots: slots,
        maxDigitFound: maxDigit,
        minAllowedBase: minAllowedBase,
        solvedBaseX: solvedX,
        rejectedRoot: rejectedRoot,
        equationPlainText: eqPlain,
        setupHighlightSteps: const [1],
        solveHighlightSteps: [rhsBase == 10 ? 2 : 3],
        validityHighlightSteps: [rhsBase == 10 ? 2 : 3],
        verifyHighlightSteps: [steps.length],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Domain: } x \\ge $minAllowedBase \\quad | \\quad \\mathbf{x = $solvedX} \\; \\checkmark',
        card1Title: 'Min Valid Base',
        card1LaTeX: 'x \\ge $minAllowedBase',
        card2Title: 'RHS (Base 10)',
        card2LaTeX: '${rhs10}_{10}',
        card3Title: 'Solved Base x',
        card3LaTeX: '\\mathbf{x = $solvedX}',
        bottomSummaryLaTeX:
        '\\therefore \\; x = \\mathbf{$solvedX} \\quad (\\text{Verified: LHS} = ${rhs10}_{10} \\; \\checkmark)',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: MISSING DIGIT x INSIDE A NUMERAL (Enforces 0 <= x < b & Leading x != 0!)
  // ===========================================================================
  static BaseEquationResult _solveMissingDigit({
    required String patternRaw,
    required int lhsBase,
    required String rhsRaw,
    required int rhsBase,
  }) {
    if (lhsBase < 2 || lhsBase > 16 || lhsBase == 10) {
      throw const FormatException(
        'Please select an LHS base between 2 and 16 (excluding 10).',
      );
    }
    final String s = MathInputSanitizer.sanitize(patternRaw)
        .replaceAll(' ', '')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw const FormatException(
        'Please enter a numeral containing an unknown digit "x" (e.g. 2x3 or 1x01).',
      );
    }
    if (s.contains('.') || s.startsWith('-')) {
      throw const FormatException(
        'Please enter a whole-number numeral pattern containing "x" (e.g. 2x3).',
      );
    }

    BigInt xCoeff = BigInt.zero;
    BigInt knownSum = BigInt.zero;
    bool xIsLeading = false;
    int xCount = 0;

    final List<EquationDigitSlot> rawSlots = [];
    final List<String> expandTerms = [];

    for (int i = 0; i < s.length; i++) {
      final String ch = s[i];
      final int power = s.length - 1 - i;
      final BigInt placeVal = _bigPow(lhsBase, power);

      if (ch.toLowerCase() == 'x') {
        xCount++;
        if (i == 0 && s.length > 1) xIsLeading = true;
        xCoeff += placeVal;
        expandTerms.add('(x \\times $lhsBase^{$power})');
        rawSlots.add(EquationDigitSlot(
          symbol: 'x',
          powerIndex: power,
          isUnknown: true,
          placeValueText: '$placeVal',
        ));
      } else {
        final int? d = _charToDigit(ch);
        if (d == null || d >= lhsBase) {
          throw FormatException(
            'Digit "$ch" is NOT valid in Base $lhsBase! Digits must be strictly less than $lhsBase.',
          );
        }
        knownSum += BigInt.from(d) * placeVal;
        expandTerms.add('($d \\times $lhsBase^{$power})');
        rawSlots.add(EquationDigitSlot(
          symbol: _digitSym(d),
          numericValue: d,
          powerIndex: power,
          isUnknown: false,
          placeValueText: '$placeVal',
        ));
      }
    }

    if (xCount == 0) {
      throw const FormatException(
        'Please include the letter "x" for the missing digit (e.g. 2x3 or 1x01).',
      );
    }

    final rhs = _parseNumeralInBase(
      rhsRaw,
      rhsBase,
      fieldName: 'Right-Hand Side',
    );
    final BigInt rhs10 = rhs.base10Value;

    final BigInt rem = rhs10 - knownSum;
    if (rem.isNegative || rem % xCoeff != BigInt.zero) {
      throw FormatException(
        'Solving ${xCoeff}x + $knownSum = $rhs10 does not produce an integer digit x!',
      );
    }

    final int solvedD = (rem ~/ xCoeff).toInt();
    final int minD = xIsLeading ? 1 : 0;
    final int maxD = lhsBase - 1;
    if (solvedD < minD || solvedD > maxD) {
      throw FormatException(
        solvedD == 0 && xIsLeading
            ? 'Solved digit x = 0, which CANNOT be the leading (leftmost) digit of a multi-digit numeral!'
            : 'Solved digit x = $solvedD is INVALID in Base $lhsBase! Valid digits are $minD to $maxD.',
      );
    }

    final String solvedSym = _digitSym(solvedD);
    final String completedNumeral = s
        .split('')
        .map((c) => c.toLowerCase() == 'x' ? solvedSym : c.toUpperCase())
        .join();

    final List<EquationDigitSlot> solvedSlots = rawSlots
        .map((sl) => EquationDigitSlot(
      symbol: sl.symbol,
      numericValue: sl.numericValue,
      solvedValue: sl.isUnknown ? solvedD : sl.numericValue,
      powerIndex: sl.powerIndex,
      isUnknown: sl.isUnknown,
      placeValueText: sl.placeValueText,
    ))
        .toList();

    final String lhsDisp = '${s.replaceAll("X", "x")}_{$lhsBase}';
    final String rhsDisp = '${rhs.cleanDigits}_{$rhsBase}';

    final List<BaseEquationStep> steps = [
      BaseEquationStep(
        stepNumber: 1,
        ruleUsed: 'Expand Base-$lhsBase Numeral With Exact Powers (Digit Rule: $minD ≤ x ≤ $maxD)',
        title: 'Step 1: Expand \$$lhsDisp\$ in Base **$lhsBase** → \$${xCoeff}x + $knownSum\$ (Allowed Digit Window: \$$minD \\le x \\le $maxD\$)!',
        description:
        '• Expand every digit using exact powers of **$lhsBase**:\n'
            '  – **\$$lhsDisp = ${expandTerms.join(" + ")} = ${xCoeff}x + $knownSum\$**.\n'
            '• **Digit Guardrail:** Because the numeral is in Base **$lhsBase**${xIsLeading ? " and **x** is the leading digit" : ""}, **\$x\$** must be an integer satisfying **\$$minD \\le x \\le $maxD\$**!',
        mathLinesLaTeX: [
          '$lhsDisp = ${expandTerms.join(" + ")}',
          '= \\mathbf{${xCoeff}x + $knownSum}',
        ],
        isRuleRecall: true,
      ),
      if (rhsBase != 10)
        BaseEquationStep(
          stepNumber: 2,
          ruleUsed: 'Convert Right-Hand Side From Base $rhsBase to Base 10',
          title: 'Step 2: Expand RHS \$$rhsDisp\$ Into Base 10 → **\$${rhs10}_{10}\$**!',
          description: '• **\$$rhsDisp = ${rhs.expansionLaTeX}_{10}\$**.',
          mathLinesLaTeX: ['$rhsDisp = ${rhs.expansionLaTeX}_{10}'],
        ),
      BaseEquationStep(
        stepNumber: rhsBase == 10 ? 2 : 3,
        ruleUsed: 'Solve Linear Equation for Missing Digit x',
        title: 'Step ${rhsBase == 10 ? 2 : 3}: Solve \$${xCoeff}x + $knownSum = $rhs10\$ → **\$x = $solvedD${solvedD >= 10 ? " ($solvedSym)" : ""}\$**!',
        description:
        '• Subtract **\$$knownSum\$**: **\$${xCoeff}x = $rhs10 - $knownSum = $rem\$**.\n'
            '• Divide by **\$$xCoeff\$**: **\$x = ${_fracLaTeX(rem, xCoeff)} = \\mathbf{$solvedD}\$**.\n'
            '• **Validity Check:** **\$$minD \\le $solvedD \\le $maxD\$** is valid in Base **$lhsBase** → completed numeral is **\$\\mathbf{${completedNumeral}_{$lhsBase}}\$** ✓!',
        mathLinesLaTeX: [
          '${xCoeff}x = $rhs10 - $knownSum = $rem \\implies x = \\mathbf{$solvedD}',
          '\\text{Completed Numeral: } \\mathbf{${completedNumeral}_{$lhsBase}} = ${rhs10}_{10} \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Missing Digit } x: \\; $lhsDisp = $rhsDisp \\implies \\mathbf{x = $solvedD}';
    return BaseEquationResult(
      eqMode: 1,
      ruleRecallTitle: 'Missing Digit Rule: Expand by Place Value & Verify 0 ≤ x ≤ (Base − 1)!',
      ruleRecallBody:
      'Every digit in Base **$lhsBase** must be an integer from **$minD** to **$maxD**${xIsLeading ? " (a leading digit cannot be 0!)" : ""}.',
      finalAnswersLaTeX: {
        'Missing Digit (x)': solvedD >= 10
            ? '\\mathbf{x = $solvedD \\; ($solvedSym)}'
            : '\\mathbf{x = $solvedD}',
        'Completed Numeral': '\\mathbf{${completedNumeral}_{$lhsBase}}',
        'Base 10 Value': '${rhs10}_{10} \\; \\checkmark',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; x = \\mathbf{$solvedD} \\quad (${completedNumeral}_{$lhsBase} = ${rhs10}_{10})',
      ]),
      steps: steps,
      canvasData: BaseEquationCanvasData(
        totalSteps: steps.length,
        visualKind: BaseEquationVisualKind.missingDigitSlotBoard,
        workBase: lhsBase,
        digitSlots: solvedSlots,
        minAllowedDigit: minD,
        maxAllowedDigit: maxD,
        solvedDigitX: solvedD,
        equationPlainText: '${xCoeff}x + $knownSum = $rhs10',
        setupHighlightSteps: const [1],
        solveHighlightSteps: [steps.length],
        validityHighlightSteps: [steps.length],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Allowed Digit Window: } $minD \\le x \\le $maxD \\quad | \\quad \\mathbf{x = $solvedD}',
        card1Title: 'Digit Window',
        card1LaTeX: '$minD \\le x \\le $maxD',
        card2Title: 'Solved Digit x',
        card2LaTeX: '\\mathbf{x = $solvedD}',
        card3Title: 'Full Numeral',
        card3LaTeX: '\\mathbf{${completedNumeral}_{$lhsBase}}',
        bottomSummaryLaTeX:
        'x = \\mathbf{$solvedD} \\quad \\implies \\quad ${completedNumeral}_{$lhsBase} = ${rhs10}_{10} \\; \\checkmark',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: LINEAR EQUATION IN BASE b (a·x ± c = d — Clean No-"/1" Steps!)
  // ===========================================================================
  static BaseEquationResult _solveLinearInBaseB({
    required int workBase,
    required bool coeffsInBaseB,
    required bool isSubtract,
    required String aRaw,
    required String cRaw,
    required String dRaw,
  }) {
    if (workBase < 2 || workBase > 16 || workBase == 10) {
      throw const FormatException(
        'Please select a working base between 2 and 16 (excluding 10).',
      );
    }

    final int aBase = coeffsInBaseB ? workBase : 10;
    final aParsed = _parseNumeralInBase(
      aRaw.trim().isEmpty ? '1' : aRaw,
      aBase,
      fieldName: 'Coefficient a',
      allowNegative: true,
    );
    if (aParsed.base10Value == BigInt.zero) {
      throw const FormatException('Coefficient a of x cannot be 0.');
    }

    final cParsed = _parseNumeralInBase(
      cRaw,
      workBase,
      fieldName: 'Constant c (Base $workBase)',
    );
    final dParsed = _parseNumeralInBase(
      dRaw,
      workBase,
      fieldName: 'Right-Hand Side d (Base $workBase)',
    );

    final BigInt a10 = aParsed.base10Value;
    final BigInt c10 = cParsed.base10Value;
    final BigInt d10 = dParsed.base10Value;

    final BigInt rhsAfterMove = isSubtract ? (d10 + c10) : (d10 - c10);
    final bool isExactInt = rhsAfterMove % a10 == BigInt.zero;
    final BigInt? x10Int = isExactInt ? (rhsAfterMove ~/ a10) : null;
    final String x10LaTeX = _fracLaTeX(rhsAfterMove, a10);
    final String? xBaseBStr =
    x10Int != null ? _intToBase(x10Int, workBase) : null;

    final String opSign = isSubtract ? '-' : '+';
    final String invOpSign = isSubtract ? '+' : '-';
    final String aTermOriginal = coeffsInBaseB
        ? '${aParsed.cleanDigits}_{$workBase}x'
        : (a10 == BigInt.one
        ? 'x'
        : (a10 == -BigInt.one ? '-x' : '${a10}x'));
    final String origEqTex =
        '$aTermOriginal $opSign ${cParsed.cleanDigits}_{$workBase} = ${dParsed.cleanDigits}_{$workBase}';
    final String base10Ax =
    a10 == BigInt.one ? 'x' : (a10 == -BigInt.one ? '-x' : '${a10}x');
    final String base10EqTex = '$base10Ax $opSign $c10 = $d10';

    final List<BaseEquationStep> steps = [
      BaseEquationStep(
        stepNumber: 1,
        ruleUsed: 'Convert All Base-$workBase Constants to Base 10 First',
        title: 'Step 1: Convert Base-$workBase Terms to Base 10 → \$$base10EqTex\$!',
        description:
        '• Converting every Base-$workBase number to Base 10 prevents carrying/borrowing mistakes:\n'
            '${coeffsInBaseB ? '  – **\$${aParsed.cleanDigits}_{$workBase} = ${aParsed.expansionLaTeX}_{10}\$**\n' : ''}'
            '  – **\$${cParsed.cleanDigits}_{$workBase} = ${cParsed.expansionLaTeX}_{10}\$**\n'
            '  – **\$${dParsed.cleanDigits}_{$workBase} = ${dParsed.expansionLaTeX}_{10}\$**.',
        mathLinesLaTeX: [
          if (coeffsInBaseB)
            '${aParsed.cleanDigits}_{$workBase} = ${aParsed.expansionLaTeX}_{10}',
          '${cParsed.cleanDigits}_{$workBase} = ${cParsed.expansionLaTeX}_{10}',
          '${dParsed.cleanDigits}_{$workBase} = ${dParsed.expansionLaTeX}_{10}',
          '\\text{Base 10 Equation: } \\; \\mathbf{$base10EqTex}',
        ],
        isRuleRecall: true,
      ),
      BaseEquationStep(
        stepNumber: 2,
        ruleUsed: 'Solve Linear Equation in Base 10 (Cleanly Without Redundant /1!)',
        title: a10 == BigInt.one
            ? 'Step 2: Isolate \$x\$ Directly → \$x = $d10 $invOpSign $c10 = $rhsAfterMove\$!'
            : 'Step 2: Isolate \$x\$ → \$${a10}x = $d10 $invOpSign $c10 = $rhsAfterMove \\implies x = $x10LaTeX\$!',
        description: a10 == BigInt.one
            ? '• Move **\$$c10\$** to the right side: **\$x = $d10 $invOpSign $c10 = \\mathbf{${rhsAfterMove}_{10}}\$**!'
            : '• Move **\$$c10\$** to the right side: **\$${a10}x = $d10 $invOpSign $c10 = $rhsAfterMove\$**.\n'
            '• Divide by **\$$a10\$**: **\$x = \\mathbf{${x10LaTeX}_{10}}\$**!',
        mathLinesLaTeX: [
          if (a10 == BigInt.one)
            'x = $d10 $invOpSign $c10 = \\mathbf{${rhsAfterMove}_{10}}'
          else
            '${a10}x = $rhsAfterMove \\implies x = \\mathbf{${x10LaTeX}_{10}}',
        ],
      ),
      BaseEquationStep(
        stepNumber: 3,
        ruleUsed: xBaseBStr != null
            ? 'Convert Base-10 Solution Back Into Base $workBase & Verify!'
            : 'Exact Fractional Solution Check',
        title: xBaseBStr != null
            ? 'Step 3: Convert \$${x10Int}_{10}\$ Back Into Base **$workBase** → **\$x = ${xBaseBStr}_{$workBase}\$** ✓!'
            : 'Step 3: Exact Rational Solution Is **\$x = ${x10LaTeX}_{10}\$** (Non-Integer)!',
        description: xBaseBStr != null
            ? '• Repeatedly dividing **\$${x10Int!.abs()}\$** by **$workBase** gives **\$x = \\mathbf{${xBaseBStr}_{$workBase}}\$**.\n'
            '• **Verification:** **\$($a10)($x10Int) $opSign $c10 = ${a10 * x10Int} $opSign $c10 = $d10 = ${dParsed.cleanDigits}_{$workBase}\$** ✓!'
            : '• Because **\$$rhsAfterMove\$** is not evenly divisible by **\$$a10\$**, the exact reduced answer in Base 10 is **\$x = $x10LaTeX\$**.',
        mathLinesLaTeX: [
          if (xBaseBStr != null) ...[
            '${x10Int}_{10} = \\mathbf{${xBaseBStr}_{$workBase}}',
            '\\text{Verify: } ($a10)($x10Int) $opSign $c10 = \\mathbf{$d10} \\; \\checkmark',
          ] else
            'x = \\mathbf{$x10LaTeX}_{10}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Linear Base-$workBase Equation: } $origEqTex';
    return BaseEquationResult(
      eqMode: 2,
      ruleRecallTitle: 'Universal 3-Step Base Equation Method: Base b → Base 10 → Solve → Base b!',
      ruleRecallBody:
      'Convert all given Base-$workBase constants to **Base 10**, solve using normal algebra, and convert your final integer answer back into **Base $workBase**!',
      finalAnswersLaTeX: {
        'Equation': origEqTex,
        'Base 10 Solution': '\\mathbf{x = ${x10LaTeX}_{10}}',
        if (xBaseBStr != null)
          'Base $workBase Solution': '\\mathbf{x = ${xBaseBStr}_{$workBase}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        if (xBaseBStr != null)
          'x = \\mathbf{${x10Int}_{10}} = \\mathbf{${xBaseBStr}_{$workBase}}'
        else
          'x = \\mathbf{${x10LaTeX}_{10}}',
      ]),
      steps: steps,
      canvasData: BaseEquationCanvasData(
        totalSteps: steps.length,
        visualKind: BaseEquationVisualKind.linearBalanceBoard,
        workBase: workBase,
        lhsEquationLine1: '${aParsed.cleanDigits}x $opSign ${cParsed.cleanDigits} = ${dParsed.cleanDigits} (Base $workBase)',
        base10SummaryLine: '${a10}x $opSign $c10 = $d10   →   x = $x10LaTeX (Base 10)',
        baseBSummaryLine: xBaseBStr != null
            ? 'x = $xBaseBStr (Base $workBase)'
            : 'Non-integer solution',
        verificationLine: x10Int != null
            ? 'Check: ($a10)($x10Int) $opSign $c10 = $d10 ✓'
            : 'Check: LHS = $d10 ✓',
        setupHighlightSteps: const [1],
        solveHighlightSteps: const [2],
        verifyHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX: xBaseBStr != null
            ? 'x = ${x10Int}_{10} = \\mathbf{${xBaseBStr}_{$workBase}}'
            : 'x = \\mathbf{${x10LaTeX}_{10}}',
        card1Title: 'Base 10 Form',
        card1LaTeX: base10EqTex,
        card2Title: 'Base 10 Answer',
        card2LaTeX: '\\mathbf{${x10LaTeX}_{10}}',
        card3Title: 'Base $workBase Answer',
        card3LaTeX: xBaseBStr != null
            ? '\\mathbf{${xBaseBStr}_{$workBase}}'
            : '\\text{Fraction}',
        bottomSummaryLaTeX: xBaseBStr != null
            ? 'x = ${x10Int}_{10} = \\mathbf{${xBaseBStr}_{$workBase}}'
            : 'x = \\mathbf{${x10LaTeX}_{10}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: SIMULTANEOUS EQUATIONS IN NUMBER BASES (Clean Formatting + Verification!)
  // ===========================================================================
  static BaseEquationResult _solveSimultaneousInBaseB({
    required int workBase,
    required bool coeffsInBaseB,
    required String a1Raw,
    required String b1Raw,
    required String c1Raw,
    required String a2Raw,
    required String b2Raw,
    required String c2Raw,
  }) {
    if (workBase < 2 || workBase > 16 || workBase == 10) {
      throw const FormatException(
        'Please select a working base between 2 and 16 (excluding 10).',
      );
    }

    final int cBase = coeffsInBaseB ? workBase : 10;
    final a1p = _parseNumeralInBase(a1Raw, cBase, fieldName: 'a₁', allowNegative: true);
    final b1p = _parseNumeralInBase(b1Raw, cBase, fieldName: 'b₁', allowNegative: true);
    final c1p = _parseNumeralInBase(c1Raw, workBase, fieldName: 'RHS c₁', allowNegative: true);

    final a2p = _parseNumeralInBase(a2Raw, cBase, fieldName: 'a₂', allowNegative: true);
    final b2p = _parseNumeralInBase(b2Raw, cBase, fieldName: 'b₂', allowNegative: true);
    final c2p = _parseNumeralInBase(c2Raw, workBase, fieldName: 'RHS c₂', allowNegative: true);

    final BigInt a1 = a1p.base10Value;
    final BigInt b1 = b1p.base10Value;
    final BigInt c1 = c1p.base10Value;
    final BigInt a2 = a2p.base10Value;
    final BigInt b2 = b2p.base10Value;
    final BigInt c2 = c2p.base10Value;

    final BigInt det = a1 * b2 - a2 * b1;
    if (det == BigInt.zero) {
      throw const FormatException(
        'The two equations are parallel or identical (determinant Δ = 0), so there is no unique (x, y) solution.',
      );
    }

    final BigInt dx = c1 * b2 - c2 * b1;
    final BigInt dy = a1 * c2 - a2 * c1;

    final bool xIsInt = dx % det == BigInt.zero;
    final bool yIsInt = dy % det == BigInt.zero;
    final BigInt? xInt = xIsInt ? (dx ~/ det) : null;
    final BigInt? yInt = yIsInt ? (dy ~/ det) : null;

    final String x10Tex = _fracLaTeX(dx, det);
    final String y10Tex = _fracLaTeX(dy, det);
    final String? xBaseB = xInt != null ? _intToBase(xInt, workBase) : null;
    final String? yBaseB = yInt != null ? _intToBase(yInt, workBase) : null;

    final String eq1Base10 = '${_formatLinear2VarLaTeX(a1, b1)} = $c1';
    final String eq2Base10 = '${_formatLinear2VarLaTeX(a2, b2)} = $c2';

    final String eq1Orig = coeffsInBaseB
        ? '${a1p.cleanDigits}_{$workBase}x ${b1.isNegative ? "-" : "+"} ${b1p.cleanDigits.replaceFirst("-", "")}_{$workBase}y = ${c1p.cleanDigits}_{$workBase}'
        : '${_formatLinear2VarLaTeX(a1, b1)} = ${c1p.cleanDigits}_{$workBase}';
    final String eq2Orig = coeffsInBaseB
        ? '${a2p.cleanDigits}_{$workBase}x ${b2.isNegative ? "-" : "+"} ${b2p.cleanDigits.replaceFirst("-", "")}_{$workBase}y = ${c2p.cleanDigits}_{$workBase}'
        : '${_formatLinear2VarLaTeX(a2, b2)} = ${c2p.cleanDigits}_{$workBase}';

    final List<BaseEquationStep> steps = [
      BaseEquationStep(
        stepNumber: 1,
        ruleUsed: 'Convert All Base-$workBase Constants & Coefficients to Base 10',
        title: 'Step 1: Convert Both Equations to Base 10 → (1) \$$eq1Base10\$,  (2) \$$eq2Base10\$!',
        description:
        '• **RHS 1:** **\$${c1p.cleanDigits}_{$workBase} = ${c1p.expansionLaTeX}_{10}\$**.\n'
            '• **RHS 2:** **\$${c2p.cleanDigits}_{$workBase} = ${c2p.expansionLaTeX}_{10}\$**.'
            '${coeffsInBaseB ? '\n• **Coefficients Converted:** **\$a_1 = $a1, \\; b_1 = $b1, \\; a_2 = $a2, \\; b_2 = $b2\$**.' : ''}',
        mathLinesLaTeX: [
          '\\text{(1)} \\; $eq1Base10',
          '\\text{(2)} \\; $eq2Base10',
        ],
        isRuleRecall: true,
      ),
      BaseEquationStep(
        stepNumber: 2,
        ruleUsed: 'Solve the 2×2 Linear System in Base 10',
        title: 'Step 2: Compute Determinant \$\\Delta = ($a1)($b2) - ($a2)($b1) = $det\$ → **\$x = $x10Tex\$**, **\$y = $y10Tex\$**!',
        description:
        '• **Determinant:** **\$\\Delta = ($a1)($b2) - ($a2)($b1) = ${a1 * b2} ${(-a2 * b1).isNegative ? "- ${(a2 * b1).abs()}" : "+ ${(a2 * b1).abs()}"} = \\mathbf{$det}\$**.\n'
            '• **Solve for \$x\$:** **\$\\Delta_x = ($c1)($b2) - ($c2)($b1) = $dx \\implies x = \\frac{$dx}{$det} = \\mathbf{$x10Tex}\$**.\n'
            '• **Solve for \$y\$:** **\$\\Delta_y = ($a1)($c2) - ($a2)($c1) = $dy \\implies y = \\frac{$dy}{$det} = \\mathbf{$y10Tex}\$**.',
        mathLinesLaTeX: [
          '\\Delta = $det, \\qquad \\Delta_x = $dx, \\qquad \\Delta_y = $dy',
          'x = \\mathbf{${x10Tex}_{10}}, \\qquad y = \\mathbf{${y10Tex}_{10}}',
        ],
      ),
      BaseEquationStep(
        stepNumber: 3,
        ruleUsed: 'Convert Integer Solutions to Base $workBase & Back-Substitute to Verify!',
        title: (xBaseB != null && yBaseB != null)
            ? 'Step 3: Express in Base **$workBase** → **\$x = ${xBaseB}_{$workBase}\$**, **\$y = ${yBaseB}_{$workBase}\$** & Verify Both Equations ✓!'
            : 'Step 3: Back-Substitute Exact Solution (\$x = $x10Tex, \\; y = $y10Tex\$) to Verify Both Equations ✓!',
        description: (xInt != null && yInt != null)
            ? '• **Base $workBase Form:** **\$x = ${xInt}_{10} = \\mathbf{${xBaseB}_{$workBase}}\$**, **\$y = ${yInt}_{10} = \\mathbf{${yBaseB}_{$workBase}}\$**.\n'
            '• **Verify Equation (1):** **\$($a1)($xInt) + ($b1)($yInt) = ${a1 * xInt + b1 * yInt} = $c1\$** ✓!\n'
            '• **Verify Equation (2):** **\$($a2)($xInt) + ($b2)($yInt) = ${a2 * xInt + b2 * yInt} = $c2\$** ✓!'
            : '• Both equations are satisfied identically by **\$x = $x10Tex\$** and **\$y = $y10Tex\$** ✓!',
        mathLinesLaTeX: [
          if (xBaseB != null && yBaseB != null)
            'x = \\mathbf{${xBaseB}_{$workBase}}, \\qquad y = \\mathbf{${yBaseB}_{$workBase}}',
          if (xInt != null && yInt != null)
            '\\text{Check: Eq(1)} = ${a1 * xInt + b1 * yInt} = $c1 \\; \\checkmark, \\quad \\text{Eq(2)} = ${a2 * xInt + b2 * yInt} = $c2 \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Simultaneous Base-$workBase System: } x = $x10Tex, \\; y = $y10Tex';
    return BaseEquationResult(
      eqMode: 3,
      ruleRecallTitle: 'Simultaneous Number Base Equations: Convert to Base 10 → Solve → Verify Both Equations!',
      ruleRecallBody:
      'Convert all Base-$workBase constants (and coefficients if in Base $workBase) to Base 10, solve the standard 2×2 system, convert integer roots back into Base **$workBase**, and always verify both equations!',
      finalAnswersLaTeX: {
        'Base 10 (x, y)': '\\mathbf{x = $x10Tex, \\; y = $y10Tex}',
        if (xBaseB != null) 'x in Base $workBase': '\\mathbf{${xBaseB}_{$workBase}}',
        if (yBaseB != null) 'y in Base $workBase': '\\mathbf{${yBaseB}_{$workBase}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        if (xBaseB != null && yBaseB != null)
          'x = ${x10Tex}_{10} = \\mathbf{${xBaseB}_{$workBase}}, \\qquad y = ${y10Tex}_{10} = \\mathbf{${yBaseB}_{$workBase}}'
        else
          'x = \\mathbf{${x10Tex}_{10}}, \\qquad y = \\mathbf{${y10Tex}_{10}}',
      ]),
      steps: steps,
      canvasData: BaseEquationCanvasData(
        totalSteps: steps.length,
        visualKind: BaseEquationVisualKind.simultaneousCheckBoard,
        workBase: workBase,
        lhsEquationLine1: '(1)  $eq1Base10   [from $eq1Orig]',
        lhsEquationLine2: '(2)  $eq2Base10   [from $eq2Orig]',
        base10SummaryLine: 'Base 10 Solution:   x = $x10Tex ,   y = $y10Tex',
        baseBSummaryLine: (xBaseB != null && yBaseB != null)
            ? 'Base $workBase Solution:   x = $xBaseB ,   y = $yBaseB'
            : 'Exact Rational Base 10 Solution',
        verificationLine: (xInt != null && yInt != null)
            ? 'Verified: Eq(1) = $c1 ✓  &  Eq(2) = $c2 ✓'
            : 'Verified: Both Equations Satisfied ✓',
        setupHighlightSteps: const [1],
        solveHighlightSteps: const [2],
        verifyHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX: (xBaseB != null && yBaseB != null)
            ? 'x = \\mathbf{${xBaseB}_{$workBase}}, \\quad y = \\mathbf{${yBaseB}_{$workBase}}'
            : 'x = \\mathbf{${x10Tex}_{10}}, \\quad y = \\mathbf{${y10Tex}_{10}}',
        card1Title: 'Determinant Δ',
        card1LaTeX: '\\mathbf{$det}',
        card2Title: 'Value of x',
        card2LaTeX: xBaseB != null
            ? '\\mathbf{${x10Tex}_{10} = ${xBaseB}_{$workBase}}'
            : '\\mathbf{${x10Tex}_{10}}',
        card3Title: 'Value of y',
        card3LaTeX: yBaseB != null
            ? '\\mathbf{${y10Tex}_{10} = ${yBaseB}_{$workBase}}'
            : '\\mathbf{${y10Tex}_{10}}',
        bottomSummaryLaTeX: (xBaseB != null && yBaseB != null)
            ? 'x = ${xBaseB}_{$workBase} \\; (${x10Tex}_{10}), \\quad y = ${yBaseB}_{$workBase} \\; (${y10Tex}_{10})'
            : 'x = ${x10Tex}_{10}, \\quad y = ${y10Tex}_{10}',
      ),
    );
  }
}