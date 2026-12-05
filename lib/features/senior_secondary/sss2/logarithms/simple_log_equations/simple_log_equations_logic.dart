import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'simple_log_equations_models.dart';

/// Exact integer rational `(num, den)` helper with `den > 0` and `gcd = 1`.
class _Rat {
  final int num;
  final int den;

  const _Rat(this.num, this.den);

  static int gcd(int a, int b) {
    int x = a.abs(), y = b.abs();
    while (y != 0) {
      final int t = x % y;
      x = y;
      y = t;
    }
    return x == 0 ? 1 : x;
  }

  factory _Rat.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _Rat(0, 1);
    final bool neg = (n < 0) ^ (d < 0);
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    final int rn = an ~/ g;
    return _Rat(neg ? -rn : rn, ad ~/ g);
  }

  double get toDouble => num / den;
  bool get isInt => den == 1;

  String toLaTeX() {
    if (num == 0) return '0';
    final String sign = num < 0 ? '-' : '';
    final int an = num.abs();
    if (den == 1) return '$sign$an';
    return '$sign\\frac{$an}{$den}';
  }

  String toPlain() {
    if (num == 0) return '0';
    final String sign = num < 0 ? '-' : '';
    final int an = num.abs();
    if (den == 1) return '$sign$an';
    return '$sign$an/$den';
  }
}

class SimpleLogEquationsLogic {
  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 1.6, p. 24)
  // ===========================================================================
  static const List<SimpleLogEqPreset> examPresets = [
    // Mode 0: Find Unknown Base x (log_x N = b -> x^b = N)
    SimpleLogEqPreset(
      chipLabel: "Unknown Base: logₓ 32 = 5 → x = 2",
      eqMode: 0,
      p1: "32",
      p2: "5",
    ),
    SimpleLogEqPreset(
      chipLabel: "Unknown Base: logₓ 81 = 4 → x = 3",
      eqMode: 0,
      p1: "81",
      p2: "4",
    ),
    SimpleLogEqPreset(
      chipLabel: "Negative Index Base: logₓ (1/8) = −3 → x = 2",
      eqMode: 0,
      p1: "1/8",
      p2: "-3",
    ),
    SimpleLogEqPreset(
      chipLabel: "Fractional Index Base: logₓ 9 = 1/2 → x = 81",
      eqMode: 0,
      p1: "9",
      p2: "1/2",
    ),

    // Mode 1: Find Unknown Number / Argument x (log_a x = b -> x = a^b)
    SimpleLogEqPreset(
      chipLabel: "Unknown Number: log₁₀ x = 3 → x = 1,000",
      eqMode: 1,
      p1: "10",
      p2: "3",
    ),
    SimpleLogEqPreset(
      chipLabel: "Negative Power: log₂ x = −3 → x = 1/8",
      eqMode: 1,
      p1: "2",
      p2: "-3",
    ),
    SimpleLogEqPreset(
      chipLabel: "Fractional Power: log₈ x = 2/3 → x = 4",
      eqMode: 1,
      p1: "8",
      p2: "2/3",
    ),

    // Mode 2: Evaluate Logarithm Value x (log_a N = x -> a^x = N)
    SimpleLogEqPreset(
      chipLabel: "Evaluate Log: log₃ 9 = x → x = 2",
      eqMode: 2,
      p1: "3",
      p2: "9",
    ),
    SimpleLogEqPreset(
      chipLabel: "Fraction Argument: log₂ (1/8) = x → x = −3",
      eqMode: 2,
      p1: "2",
      p2: "1/8",
    ),
    SimpleLogEqPreset(
      chipLabel: "Common Base: log₂₅ 5 = x → x = 1/2",
      eqMode: 2,
      p1: "25",
      p2: "5",
    ),
    SimpleLogEqPreset(
      chipLabel: "Common Base: log₈ 4 = x → x = 2/3",
      eqMode: 2,
      p1: "8",
      p2: "4",
    ),

    // Mode 3: Base-10 Log & Antilog Table Equations
    SimpleLogEqPreset(
      chipLabel: "Table Equation: log₁₀(0.089) = n → n = 2̄.9494",
      eqMode: 3,
      variant: 0,
      p1: "0.089",
    ),
    SimpleLogEqPreset(
      chipLabel: "Table Equation: log₁₀(452) = n → n = 2.6551",
      eqMode: 3,
      variant: 0,
      p1: "452",
    ),
    SimpleLogEqPreset(
      chipLabel: "Antilog Equation: log₁₀ n = 2̄.6767 → n = 0.0475",
      eqMode: 3,
      variant: 1,
      p1: "b2.6767",
    ),
    SimpleLogEqPreset(
      chipLabel: "Antilog Equation: log₁₀ n = 1.4684 → n = 29.4",
      eqMode: 3,
      variant: 1,
      p1: "1.4684",
    ),
  ];

  // ===========================================================================
  // PARSING & EXACT POWER / ROOT HELPERS
  // ===========================================================================
  static double _log10(double x) => math.log(x) / math.ln10;

  static String toSuperscript(int value) {
    const Map<String, String> map = {
      '-': '⁻',
      '0': '⁰',
      '1': '¹',
      '2': '²',
      '3': '³',
      '4': '⁴',
      '5': '⁵',
      '6': '⁶',
      '7': '⁷',
      '8': '⁸',
      '9': '⁹',
    };
    return value.toString().split('').map((c) => map[c] ?? c).join();
  }

  static String formatSigFigs(double x, int sigFigs) {
    if (x == 0 || !x.isFinite) return '0';
    final bool neg = x < 0;
    final double ax = x.abs();
    final int exp = _log10(ax).floor();
    final double scale = math.pow(10.0, exp - (sigFigs - 1)).toDouble();
    final double rounded = (ax / scale).roundToDouble() * scale;
    final int decPlaces = math.max(0, (sigFigs - 1) - exp);
    if (decPlaces <= 10) {
      String s = rounded.toStringAsFixed(decPlaces);
      if (decPlaces > 0) {
        s = s.replaceFirst(RegExp(r'0+$'), '');
        if (s.endsWith('.')) s = s.substring(0, s.length - 1);
      }
      return neg ? '-$s' : s;
    }
    return rounded.toStringAsPrecision(sigFigs);
  }

  /// Parses an integer, reduced fraction (`1/8`, `-3/2`), or terminating decimal
  /// (`0.5`, `0.125`) into an exact [_Rat].
  static _Rat _parseRational(String raw, String label,
      {bool allowNegative = true, bool allowZero = true}) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(' ', '')
        .replaceAll(',', '')
        .replaceAll('−', '-')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a value for $label.');
    }

    if (s.contains('/')) {
      final parts = s.split('/');
      if (parts.length != 2) {
        throw FormatException('Invalid fraction "$raw" in $label.');
      }
      final int? n = int.tryParse(parts[0]);
      final int? d = int.tryParse(parts[1]);
      if (n == null || d == null || d == 0) {
        throw FormatException('Invalid fraction "$raw" in $label.');
      }
      final _Rat r = _Rat.from(n, d);
      if (!allowNegative && r.num < 0) {
        throw FormatException('$label must be positive.');
      }
      if (!allowZero && r.num == 0) {
        throw FormatException('$label cannot be zero.');
      }
      return r;
    }

    if (s.contains('.')) {
      if (!RegExp(r'^[+-]?\d*\.\d+$').hasMatch(s)) {
        throw FormatException('Invalid decimal "$raw" in $label.');
      }
      final bool neg = s.startsWith('-');
      final String unsigned = s.replaceFirst(RegExp(r'^[+-]'), '');
      final List<String> parts = unsigned.split('.');
      final int whole = parts[0].isEmpty ? 0 : int.parse(parts[0]);
      final String frac = parts[1].replaceFirst(RegExp(r'0+$'), '');
      if (frac.isEmpty) {
        final _Rat r = _Rat.from(neg ? -whole : whole, 1);
        if (!allowNegative && r.num < 0) {
          throw FormatException('$label must be positive.');
        }
        if (!allowZero && r.num == 0) {
          throw FormatException('$label cannot be zero.');
        }
        return r;
      }
      if (frac.length > 6) {
        throw FormatException(
          'Please enter $label as a simpler decimal or exact fraction (e.g. 1/8).',
        );
      }
      final int scale = math.pow(10, frac.length).round();
      final int rawNum = whole * scale + int.parse(frac);
      final _Rat r = _Rat.from(neg ? -rawNum : rawNum, scale);
      if (!allowNegative && r.num < 0) {
        throw FormatException('$label must be positive.');
      }
      if (!allowZero && r.num == 0) {
        throw FormatException('$label cannot be zero.');
      }
      return r;
    }

    final int? iv = int.tryParse(s);
    if (iv == null) {
      throw FormatException('"$raw" is not a valid number for $label.');
    }
    if (!allowNegative && iv < 0) {
      throw FormatException('$label must be positive.');
    }
    if (!allowZero && iv == 0) {
      throw FormatException('$label cannot be zero.');
    }
    return _Rat(iv, 1);
  }

  /// Checks if positive integer [val] is an exact [k]-th power `r^k`, returning `r` or null.
  static int? _exactIntRoot(int val, int k) {
    if (val <= 0 || k <= 0) return null;
    if (k == 1 || val == 1) return val;
    final int approx = math.pow(val.toDouble(), 1.0 / k).round();
    for (int cand = math.max(1, approx - 1); cand <= approx + 1; cand++) {
      int prod = 1;
      bool overflow = false;
      for (int i = 0; i < k; i++) {
        if (prod > 1000000000 ~/ cand) {
          overflow = true;
          break;
        }
        prod *= cand;
      }
      if (!overflow && prod == val) return cand;
    }
    return null;
  }

  static int _intPow(int base, int exp) {
    int res = 1;
    for (int i = 0; i < exp; i++) {
      res *= base;
    }
    return res;
  }

  /// Finds the smallest integer base `c >= 2` and integer exponent `e >= 1`
  /// such that `val = c^e` (e.g. `32 = 2^5`, `81 = 3^4`, `25 = 5^2`).
  static ({int baseC, int expE}) _smallestPrimePowerBase(int val) {
    if (val <= 1) return (baseC: val, expE: 1);
    for (int e = 20; e >= 2; e--) {
      final int? root = _exactIntRoot(val, e);
      if (root != null && root >= 2) {
        return (baseC: root, expE: e);
      }
    }
    return (baseC: val, expE: 1);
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
        .replaceAll('**', '')
        .trim();

    final RegExp mathReg = RegExp(r'\$([^$]+)\$');
    final RegExp symReg = RegExp(r'(→|↔|≈|−|×|÷|=|≠|≤|≥|✓|√)');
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
          case '√':
            out.write('\\sqrt{}');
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
      List<SimpleLogEqStep> steps,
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

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static SimpleLogEqResult solve({
    required int eqMode,
    int variant = 0,
    String p1Raw = '',
    String p2Raw = '',
  }) {
    try {
      switch (eqMode) {
        case 0:
          return _solveUnknownBaseX(
            argRaw: p1Raw,
            rhsRaw: p2Raw,
          );
        case 1:
          return _solveUnknownNumberX(
            baseRaw: p1Raw,
            rhsRaw: p2Raw,
          );
        case 2:
          return _solveUnknownExponentX(
            baseRaw: p1Raw,
            argRaw: p2Raw,
          );
        case 3:
          return _solveBase10TableEquation(
            isAntilogEq: variant == 1,
            inputRaw: p1Raw,
          );
        default:
          return SimpleLogEqResult.error(
            eqMode: eqMode,
            message: 'Unknown Logarithmic Equation mode.',
          );
      }
    } catch (e) {
      return SimpleLogEqResult.error(
        eqMode: eqMode,
        message: e is FormatException
            ? e.message
            : 'Please check your logarithmic equation inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: FIND UNKNOWN BASE x (log_x N = b → x^b = N — Example 18 & Ex. 1k #1a,d)
  // ===========================================================================
  static SimpleLogEqResult _solveUnknownBaseX({
    required String argRaw,
    required String rhsRaw,
  }) {
    final _Rat argN = _parseRational(
      argRaw,
      'Number / Argument N',
      allowNegative: false,
      allowZero: false,
    );
    final _Rat expB = _parseRational(
      rhsRaw,
      'Exponent / RHS b',
      allowNegative: true,
      allowZero: false,
    );

    if (argN.num == 1 && argN.den == 1) {
      throw const FormatException(
        'If N = 1 and b ≠ 0, log_x(1) = b has no valid base x > 0 (since x^b = 1 for b ≠ 0 would force x = 1, which is excluded as a logarithm base!).',
      );
    }

    // Solve x^(p/q) = u/v  =>  x = (u/v)^(q/p)
    int p = expB.num;
    final int q = expB.den;
    int u = argN.num;
    int v = argN.den;

    bool flippedNeg = false;
    if (p < 0) {
      flippedNeg = true;
      p = p.abs();
      final int tmp = u;
      u = v;
      v = tmp;
    }

    // Now x = (u / v)^(q / p) = (p-th root of (u / v))^q
    final int? rootU = _exactIntRoot(u, p);
    final int? rootV = _exactIntRoot(v, p);

    late String solvedXLaTeX;
    late String solvedXPlain;
    late String rootStepLaTeX;
    late String rootStepPlain;

    if (rootU != null && rootV != null && p <= 12 && q <= 12) {
      final int resNum = _intPow(rootU, q);
      final int resDen = _intPow(rootV, q);
      final _Rat exactX = _Rat.from(resNum, resDen);
      solvedXLaTeX = exactX.toLaTeX();
      solvedXPlain = exactX.toPlain();

      final String uBaseStr =
      p > 1 ? '$rootU^{$p}' : '$u';
      final String vBaseStr =
      (p > 1 && v > 1) ? '$rootV^{$p}' : '$v';
      final String rhsFactored = v == 1 ? uBaseStr : '\\frac{$uBaseStr}{$vBaseStr}';

      if (q == 1) {
        rootStepLaTeX =
        'x^{$p} = $rhsFactored \\implies x = \\mathbf{$solvedXLaTeX}';
        rootStepPlain = 'x = $solvedXPlain';
      } else {
        rootStepLaTeX =
        'x = \\left($rhsFactored\\right)^{\\frac{$q}{$p}} = \\mathbf{$solvedXLaTeX}';
        rootStepPlain = 'x = $solvedXPlain';
      }
    } else {
      final double xApprox = math.pow(u / v, q / p).toDouble();
      solvedXPlain = formatSigFigs(xApprox, 4);
      solvedXLaTeX = solvedXPlain;
      rootStepLaTeX =
      'x = \\left(${_Rat(u, v).toLaTeX()}\\right)^{\\frac{$q}{$p}} \\approx \\mathbf{$solvedXLaTeX}';
      rootStepPlain = 'x ≈ $solvedXPlain';
    }

    final String logEqTex = '\\log_{x}\\left(${argN.toLaTeX()}\\right) = ${expB.toLaTeX()}';
    final String idxEqTex = 'x^{${expB.toLaTeX()}} = ${argN.toLaTeX()}';

    final List<SimpleLogEqStep> steps = [
      SimpleLogEqStep(
        stepNumber: 1,
        ruleUsed: 'Index–Logarithm Equivalence: logₓ(N) = b ⟺ xᵇ = N',
        title: 'Step 1: Rewrite \$$logEqTex\$ in Exponential (Index) Form → **\$$idxEqTex\$**!',
        description:
        '• **The Base Stays the Base:** In **\$\\log_x N = b\$**, the base is **\$x\$** and the logarithm **\$b\$** is the exponent:\n'
            '  – **\$$logEqTex \\iff \\mathbf{$idxEqTex}\$**.',
        mathLinesLaTeX: [
          '$logEqTex \\iff \\mathbf{$idxEqTex}',
        ],
        isRuleRecall: true,
      ),
      SimpleLogEqStep(
        stepNumber: 2,
        ruleUsed: flippedNeg
            ? 'Clear Negative Exponent (x⁻ᵖ = 1 / xᵖ) & Take Root'
            : 'Express RHS as a Power & Isolate Base x',
        title: flippedNeg
            ? 'Step 2: Flip Both Sides to Clear the Negative Power → **\$$rootStepLaTeX\$**!'
            : 'Step 2: Express RHS in Power Form & Solve → **\$$rootStepLaTeX\$**!',
        description:
        '${flippedNeg ? '• Using **\$x^{-$p} = \\frac{1}{x^{$p}}\$**, inverting both sides gives **\$x^{$p} = ${_Rat(u, v).toLaTeX()}\$**.\n' : ''}'
            '• Taking the exact root/power gives **\$x = \\mathbf{$solvedXLaTeX}\$**.',
        mathLinesLaTeX: [rootStepLaTeX],
      ),
      SimpleLogEqStep(
        stepNumber: 3,
        ruleUsed: 'Logarithm Base Domain Check (x > 0 and x ≠ 1)',
        title: 'Step 3: Verify Base Domain (\$x = $solvedXLaTeX > 0, \\; x \\neq 1\$) → **\$x = $solvedXLaTeX\$** ✓!',
        description:
        '• A valid logarithm base must be **positive and not equal to 1** (**\$x > 0, \\; x \\neq 1\$**).\n'
            '• Since **\$x = $solvedXLaTeX\$** satisfies both conditions and **\$($solvedXLaTeX)^{${expB.toLaTeX()}} = ${argN.toLaTeX()}\$**, our solution is 100% verified ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; x = \\mathbf{$solvedXLaTeX} \\quad (x > 0, \\; x \\neq 1 \\; \\checkmark)',
        ],
      ),
    ];

    final String hTex = '\\textbf{Solve for Base } x: \\; $logEqTex \\implies \\mathbf{x = $solvedXLaTeX}';
    return SimpleLogEqResult(
      eqMode: 0,
      ruleRecallTitle: 'Golden Bridge Law: logₓ(N) = b  ⟺  xᵇ = N ("The Base Stays the Base!")',
      ruleRecallBody:
      'Convert any logarithmic equation into index form immediately: **base **\$x\$ raised to **power **\$b\$ equals **number **\$N\$ (**\$x^b = N\$**)!',
      finalAnswersLaTeX: {
        'Logarithmic Form': logEqTex,
        'Index Form': idxEqTex,
        'Solved Base (x)': '\\mathbf{x = $solvedXLaTeX}',
        'Domain Check': 'x > 0, \\; x \\neq 1 \\; \\checkmark',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; x = \\mathbf{$solvedXLaTeX}',
      ]),
      steps: steps,
      canvasData: SimpleLogEqCanvasData(
        totalSteps: steps.length,
        visualKind: SimpleLogEqVisualKind.indexLogBridgeBoard,
        unknownRole: 0,
        baseDisplayPlain: 'x',
        numberDisplayPlain: argN.toPlain(),
        exponentDisplayPlain: expB.toPlain(),
        logFormPlain: 'log_x(${argN.toPlain()}) = ${expB.toPlain()}',
        indexFormPlain: 'x^(${expB.toPlain()}) = ${argN.toPlain()}',
        bridgeActionPlain: rootStepPlain,
        solvedXPlain: 'x = $solvedXPlain',
        domainRulePlain: 'Valid Base: x > 0 and x ≠ 1 ✓',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '$logEqTex \\iff $idxEqTex \\implies \\mathbf{x = $solvedXLaTeX}',
        card1Title: 'Log Form',
        card1LaTeX: logEqTex,
        card2Title: 'Index Form',
        card2LaTeX: idxEqTex,
        card3Title: 'Solved Base x',
        card3LaTeX: '\\mathbf{x = $solvedXLaTeX}',
        bottomSummaryLaTeX: '\\therefore \\; x = \\mathbf{$solvedXLaTeX}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: FIND UNKNOWN NUMBER / ARGUMENT x (log_a x = b → x = a^b)
  // ===========================================================================
  static SimpleLogEqResult _solveUnknownNumberX({
    required String baseRaw,
    required String rhsRaw,
  }) {
    final _Rat baseA = _parseRational(
      baseRaw,
      'Logarithm Base a',
      allowNegative: false,
      allowZero: false,
    );
    if (baseA.num == 1 && baseA.den == 1) {
      throw const FormatException(
        'Base a cannot be 1 (logarithms are only defined for positive bases a ≠ 1).',
      );
    }
    final _Rat expB = _parseRational(
      rhsRaw,
      'Exponent / RHS b',
      allowNegative: true,
      allowZero: true,
    );

    // Compute x = (u / v)^(p / q)
    int p = expB.num;
    final int q = expB.den;
    int u = baseA.num;
    int v = baseA.den;

    bool isNegExp = false;
    if (p < 0) {
      isNegExp = true;
      p = p.abs();
      final int tmp = u;
      u = v;
      v = tmp;
    }

    late String solvedXLaTeX;
    late String solvedXPlain;
    late String evalDetailLaTeX;

    if (p == 0) {
      solvedXLaTeX = '1';
      solvedXPlain = '1';
      evalDetailLaTeX = '\\left(${baseA.toLaTeX()}\\right)^0 = \\mathbf{1}';
    } else {
      final int? rootU = _exactIntRoot(u, q);
      final int? rootV = _exactIntRoot(v, q);
      if (rootU != null && rootV != null && q <= 12 && p <= 12) {
        final _Rat exactX = _Rat.from(_intPow(rootU, p), _intPow(rootV, p));
        solvedXLaTeX = exactX.toLaTeX();
        solvedXPlain = exactX.toPlain();
        if (q == 1) {
          evalDetailLaTeX = isNegExp
              ? '\\left(${baseA.toLaTeX()}\\right)^{-$p} = \\left(${_Rat(u, v).toLaTeX()}\\right)^{$p} = \\mathbf{$solvedXLaTeX}'
              : '\\left(${baseA.toLaTeX()}\\right)^{$p} = \\mathbf{$solvedXLaTeX}';
        } else {
          evalDetailLaTeX =
          '\\left(\\sqrt[$q]{${_Rat(u, v).toLaTeX()}}\\right)^{$p} = \\left(${_Rat(rootU, rootV).toLaTeX()}\\right)^{$p} = \\mathbf{$solvedXLaTeX}';
        }
      } else {
        final double xApprox = math.pow(u / v, p / q).toDouble();
        solvedXPlain = formatSigFigs(xApprox, 4);
        solvedXLaTeX = solvedXPlain;
        evalDetailLaTeX =
        '\\left(${baseA.toLaTeX()}\\right)^{${expB.toLaTeX()}} \\approx \\mathbf{$solvedXLaTeX}';
      }
    }

    final String baseWrapped =
    baseA.isInt ? baseA.toLaTeX() : '\\left(${baseA.toLaTeX()}\\right)';
    final String logEqTex = '\\log_{${baseA.toLaTeX()}} x = ${expB.toLaTeX()}';
    final String idxEqTex = 'x = $baseWrapped^{${expB.toLaTeX()}}';

    final List<SimpleLogEqStep> steps = [
      SimpleLogEqStep(
        stepNumber: 1,
        ruleUsed: 'Index–Logarithm Equivalence: logₐ(x) = b ⟺ x = aᵇ',
        title: 'Step 1: Rewrite \$$logEqTex\$ in Index Form → **\$$idxEqTex\$**!',
        description:
        '• Base **\$${baseA.toLaTeX()}\$** raised to exponent **\$${expB.toLaTeX()}\$** equals the unknown number **\$x\$**!',
        mathLinesLaTeX: ['$logEqTex \\iff \\mathbf{$idxEqTex}'],
        isRuleRecall: true,
      ),
      SimpleLogEqStep(
        stepNumber: 2,
        ruleUsed: isNegExp
            ? 'Apply Negative Index Law: a⁻ᵐ = 1 / aᵐ'
            : (q > 1
            ? 'Apply Fractional Index Law: a^(p/q) = (ᵍ√a)ᵖ'
            : 'Evaluate Power Directly'),
        title: 'Step 2: Evaluate Power → **\$x = $solvedXLaTeX\$** (Valid since \$x > 0\$) ✓!',
        description:
        '• **Evaluation:** **\$$evalDetailLaTeX\$**.\n'
            '• **Argument Domain Check:** Since **\$x = $solvedXLaTeX > 0\$**, the logarithm is well-defined ✓!',
        mathLinesLaTeX: [
          evalDetailLaTeX,
          '\\therefore \\; x = \\mathbf{$solvedXLaTeX} \\quad (x > 0 \\; \\checkmark)',
        ],
      ),
    ];

    final String hTex = '\\textbf{Solve for Number } x: \\; $logEqTex \\implies \\mathbf{x = $solvedXLaTeX}';
    return SimpleLogEqResult(
      eqMode: 1,
      ruleRecallTitle: 'Finding the Argument x: logₐ(x) = b  ⟺  x = aᵇ!',
      ruleRecallBody:
      'Remember negative exponents produce fractions (**\$2^{-3} = \\frac{1}{2^3} = \\frac{1}{8}\$**), and fractional exponents produce roots (**\$8^{2/3} = (\\sqrt[3]{8})^2 = 4\$**)!',
      finalAnswersLaTeX: {
        'Logarithmic Form': logEqTex,
        'Index Form': idxEqTex,
        'Solved Number (x)': '\\mathbf{x = $solvedXLaTeX}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; x = \\mathbf{$solvedXLaTeX}',
      ]),
      steps: steps,
      canvasData: SimpleLogEqCanvasData(
        totalSteps: steps.length,
        visualKind: SimpleLogEqVisualKind.indexLogBridgeBoard,
        unknownRole: 1,
        baseDisplayPlain: baseA.toPlain(),
        numberDisplayPlain: 'x',
        exponentDisplayPlain: expB.toPlain(),
        logFormPlain: 'log_${baseA.toPlain()}(x) = ${expB.toPlain()}',
        indexFormPlain: 'x = ${baseA.toPlain()}^(${expB.toPlain()})',
        bridgeActionPlain: 'Evaluate power → x = $solvedXPlain',
        solvedXPlain: 'x = $solvedXPlain',
        domainRulePlain: 'Valid Argument: x > 0 ✓',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '$logEqTex \\iff $idxEqTex = \\mathbf{$solvedXLaTeX}',
        card1Title: 'Log Form',
        card1LaTeX: logEqTex,
        card2Title: 'Index Form',
        card2LaTeX: idxEqTex,
        card3Title: 'Solved x',
        card3LaTeX: '\\mathbf{x = $solvedXLaTeX}',
        bottomSummaryLaTeX: '\\therefore \\; x = \\mathbf{$solvedXLaTeX}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: EVALUATE LOGARITHM VALUE x (log_a N = x → a^x = N)
  // ===========================================================================
  static SimpleLogEqResult _solveUnknownExponentX({
    required String baseRaw,
    required String argRaw,
  }) {
    final _Rat baseA = _parseRational(
      baseRaw,
      'Logarithm Base a',
      allowNegative: false,
      allowZero: false,
    );
    if (baseA.num == 1 && baseA.den == 1) {
      throw const FormatException('Logarithm base a cannot be 1.');
    }
    final _Rat argN = _parseRational(
      argRaw,
      'Number / Argument N',
      allowNegative: false,
      allowZero: false,
    );

    final String logEqTex =
        '\\log_{${baseA.toLaTeX()}}\\left(${argN.toLaTeX()}\\right) = x';
    final String baseWrapped =
    baseA.isInt ? baseA.toLaTeX() : '\\left(${baseA.toLaTeX()}\\right)';
    final String idxEqTex = '$baseWrapped^{x} = ${argN.toLaTeX()}';

    // Check if both baseA and argN share a common prime-power base c >= 2!
    // Write baseA = c^(m) and argN = c^(n) where m, n are signed integers.
    int? commonC;
    int mExp = 0;
    int nExp = 0;

    if (argN.num == 1 && argN.den == 1) {
      commonC = baseA.isInt ? baseA.num : baseA.den;
      mExp = baseA.isInt ? 1 : -1;
      nExp = 0;
    } else if ((baseA.isInt || baseA.num == 1) && (argN.isInt || argN.num == 1)) {
      final int aInt = baseA.isInt ? baseA.num : baseA.den;
      final int aSign = baseA.isInt ? 1 : -1;
      final int nInt = argN.isInt ? argN.num : argN.den;
      final int nSign = argN.isInt ? 1 : -1;

      final pA = _smallestPrimePowerBase(aInt);
      final pN = _smallestPrimePowerBase(nInt);
      if (pA.baseC == pN.baseC && pA.baseC >= 2) {
        commonC = pA.baseC;
        mExp = aSign * pA.expE;
        nExp = nSign * pN.expE;
      }
    }

    if (commonC != null && mExp != 0) {
      final _Rat solvedX = _Rat.from(nExp, mExp);
      final String lhsCommon =
      mExp == 1 ? '$commonC^{x}' : '$commonC^{${mExp}x}';
      final String rhsCommon = '$commonC^{$nExp}';
      final String eqIndicesTex =
      mExp == 1 ? 'x = \\mathbf{$nExp}' : '${mExp}x = $nExp \\implies x = \\mathbf{${solvedX.toLaTeX()}}';

      final List<SimpleLogEqStep> steps = [
        SimpleLogEqStep(
          stepNumber: 1,
          ruleUsed: 'Index–Logarithm Equivalence: logₐ(N) = x ⟺ aˣ = N',
          title: 'Step 1: Rewrite \$$logEqTex\$ in Index Form → **\$$idxEqTex\$**!',
          description:
          '• Set the logarithm equal to **\$x\$** and convert to exponential form: **\$$idxEqTex\$**.',
          mathLinesLaTeX: ['$logEqTex \\iff \\mathbf{$idxEqTex}'],
          isRuleRecall: true,
        ),
        SimpleLogEqStep(
          stepNumber: 2,
          ruleUsed: 'Express Both Sides With Common Prime Base $commonC',
          title: 'Step 2: Rewrite Both Sides in Base **$commonC** → **\$$lhsCommon = $rhsCommon\$**!',
          description:
          '• Write **\$${baseA.toLaTeX()} = $commonC^{$mExp}\$** and **\$${argN.toLaTeX()} = $commonC^{$nExp}\$** so both sides share the exact same base **$commonC**!',
          mathLinesLaTeX: ['$lhsCommon = $rhsCommon'],
        ),
        SimpleLogEqStep(
          stepNumber: 3,
          ruleUsed: 'Equate Indices (If cᵐˣ = cⁿ, Then mx = n)',
          title: 'Step 3: Equate Powers → **\$$eqIndicesTex\$** ✓!',
          description:
          '• Since the bases are equal (**\$$commonC > 0, \\; $commonC \\neq 1\$**), equate the exponents directly:\n'
              '  – **\$$eqIndicesTex\$** ✓!',
          mathLinesLaTeX: [
            eqIndicesTex,
            '\\therefore \\; \\log_{${baseA.toLaTeX()}}\\left(${argN.toLaTeX()}\\right) = \\mathbf{${solvedX.toLaTeX()}}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Evaluate Logarithm: } \\log_{${baseA.toLaTeX()}}\\left(${argN.toLaTeX()}\\right) = \\mathbf{${solvedX.toLaTeX()}}';
      return SimpleLogEqResult(
        eqMode: 2,
        ruleRecallTitle: 'Common-Base Index Method: Write Both Sides as Powers of the Same Prime Base!',
        ruleRecallBody:
        'Once both sides share the same base (**\$c^{mx} = c^n\$**), drop the base and equate the exponents (**\$mx = n\$**)!',
        finalAnswersLaTeX: {
          'Index Form': idxEqTex,
          'Common Base Form': '$lhsCommon = $rhsCommon',
          'Evaluated Value (x)': '\\mathbf{x = ${solvedX.toLaTeX()}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; x = \\mathbf{${solvedX.toLaTeX()}}',
        ]),
        steps: steps,
        canvasData: SimpleLogEqCanvasData(
          totalSteps: steps.length,
          visualKind: SimpleLogEqVisualKind.indexLogBridgeBoard,
          unknownRole: 2,
          baseDisplayPlain: baseA.toPlain(),
          numberDisplayPlain: argN.toPlain(),
          exponentDisplayPlain: 'x',
          logFormPlain: 'log_${baseA.toPlain()}(${argN.toPlain()}) = x',
          indexFormPlain: '${baseA.toPlain()}^x = ${argN.toPlain()}',
          bridgeActionPlain:
          'Common base $commonC: $commonC^(${mExp == 1 ? "" : "$mExp"}x) = $commonC^($nExp)',
          solvedXPlain: 'x = ${solvedX.toPlain()}',
          domainRulePlain: 'Equate exponents → x = ${solvedX.toPlain()} ✓',
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '$lhsCommon = $rhsCommon \\implies \\mathbf{x = ${solvedX.toLaTeX()}}',
          card1Title: 'Index Form',
          card1LaTeX: idxEqTex,
          card2Title: 'Common Base',
          card2LaTeX: '$lhsCommon = $rhsCommon',
          card3Title: 'Evaluated x',
          card3LaTeX: '\\mathbf{x = ${solvedX.toLaTeX()}}',
          bottomSummaryLaTeX:
          '\\log_{${baseA.toLaTeX()}}\\left(${argN.toLaTeX()}\\right) = \\mathbf{${solvedX.toLaTeX()}}',
        ),
      );
    }

    // Fallback: General Change-of-Base (Base 10) when no common integer base exists
    final double log10N = _log10(argN.toDouble);
    final double log10A = _log10(baseA.toDouble);
    final double xApprox = log10N / log10A;
    final String xStr = formatSigFigs(xApprox, 4);

    final List<SimpleLogEqStep> steps = [
      SimpleLogEqStep(
        stepNumber: 1,
        ruleUsed: 'Index Form & Base-10 Logarithm Law: logₐ N = (log₁₀ N) ÷ (log₁₀ a)',
        title: 'Step 1: Rewrite \$$logEqTex\$ as \$$idxEqTex\$ & Take Base-10 Logs of Both Sides!',
        description:
        '• Because **\$${baseA.toLaTeX()}\$** and **\$${argN.toLaTeX()}\$** do not share an integer prime base, apply **\$\\log_{10}\$** to both sides:\n'
            '  – **\$x \\log_{10}(${baseA.toLaTeX()}) = \\log_{10}(${argN.toLaTeX()})\$**.',
        mathLinesLaTeX: [
          'x = \\frac{\\log_{10}(${argN.toLaTeX()})}}{\\log_{10}(${baseA.toLaTeX()})}',
        ],
        isRuleRecall: true,
      ),
      SimpleLogEqStep(
        stepNumber: 2,
        ruleUsed: 'Divide 4-Figure Base-10 Logarithms',
        title: 'Step 2: Divide \$\\frac{${log10N.toStringAsFixed(4)}}{${log10A.toStringAsFixed(4)}} = $xStr\$ ✓!',
        description:
        '• **\$x = \\frac{${log10N.toStringAsFixed(4)}}{${log10A.toStringAsFixed(4)}} = \\mathbf{$xStr}\$** ✓!',
        mathLinesLaTeX: ['\\therefore \\; x = \\mathbf{$xStr}'],
      ),
    ];

    final String hTex =
        '\\textbf{Evaluate Logarithm: } \\log_{${baseA.toLaTeX()}}\\left(${argN.toLaTeX()}\\right) = \\mathbf{$xStr}';
    return SimpleLogEqResult(
      eqMode: 2,
      ruleRecallTitle: 'Change-of-Base Formula: logₐ N = (log₁₀ N) ÷ (log₁₀ a)',
      ruleRecallBody:
      'When **\$N\$** is not a simple rational power of **\$a\$**, take Base-10 logarithms of both sides of **\$a^x = N\$** and divide!',
      finalAnswersLaTeX: {
        'Index Form': idxEqTex,
        'Change-of-Base':
        '\\frac{\\log_{10}(${argN.toLaTeX()})}}{\\log_{10}(${baseA.toLaTeX()})}',
        'Evaluated Value (x)': '\\mathbf{x = $xStr}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; x = \\mathbf{$xStr}']),
      steps: steps,
      canvasData: SimpleLogEqCanvasData(
        totalSteps: steps.length,
        visualKind: SimpleLogEqVisualKind.indexLogBridgeBoard,
        unknownRole: 2,
        baseDisplayPlain: baseA.toPlain(),
        numberDisplayPlain: argN.toPlain(),
        exponentDisplayPlain: 'x',
        logFormPlain: 'log_${baseA.toPlain()}(${argN.toPlain()}) = x',
        indexFormPlain: '${baseA.toPlain()}^x = ${argN.toPlain()}',
        bridgeActionPlain: 'x = log₁₀(${argN.toPlain()}) ÷ log₁₀(${baseA.toPlain()})',
        solvedXPlain: 'x = $xStr',
        domainRulePlain: 'Verified: ${baseA.toPlain()}^($xStr) ≈ ${argN.toPlain()} ✓',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'x = \\mathbf{$xStr}',
        card1Title: 'Index Form',
        card1LaTeX: idxEqTex,
        card2Title: 'Base-10 Ratio',
        card2LaTeX: '\\frac{${log10N.toStringAsFixed(4)}}{${log10A.toStringAsFixed(4)}}',
        card3Title: 'Evaluated x',
        card3LaTeX: '\\mathbf{$xStr}',
        bottomSummaryLaTeX: '\\therefore \\; x = \\mathbf{$xStr}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: BASE-10 LOG & ANTILOG TABLE EQUATIONS (Exercise 1k #2a–d)
  // ===========================================================================
  static SimpleLogEqResult _solveBase10TableEquation({
    required bool isAntilogEq,
    required String inputRaw,
  }) {
    if (!isAntilogEq) {
      // Variant 0: Solve log10(N) = n for unknown logarithm n
      String s = MathInputSanitizer.sanitize(inputRaw)
          .replaceAll(',', '')
          .replaceAll(' ', '')
          .trim();
      if (s.isEmpty) {
        throw const FormatException(
          'Please enter a positive number N (e.g. 0.089 or 452).',
        );
      }
      if (s.startsWith('.')) s = '0$s';
      final double? val = double.tryParse(s);
      if (val == null || !val.isFinite || val <= 0 || val < 1e-12 || val > 1e12) {
        throw FormatException('"$inputRaw" is not a valid positive number.');
      }

      int charN = _log10(val).floor();
      double sigA = val / math.pow(10.0, charN);
      if (sigA >= 9.999999999) {
        sigA = 1.0;
        charN += 1;
      } else if (sigA < 1.0) {
        sigA *= 10.0;
        charN -= 1;
      }
      int sig4 = (sigA * 1000.0).round();
      if (sig4 >= 10000) {
        sig4 = 1000;
        charN += 1;
      }

      final String sig4Str = sig4.toString().padLeft(4, '0');
      final String rowKey = sig4Str.substring(0, 2);
      final int colIdx = int.parse(sig4Str[2]);
      final int diffIdx = int.parse(sig4Str[3]);
      final int threeD = int.parse(sig4Str.substring(0, 3));
      final int main4 = (_log10(threeD / 100.0) * 10000.0).round();
      final int full4 = (_log10(sig4 / 1000.0) * 10000.0).round();
      final int diffAdd = math.max(0, full4 - main4);

      final String mant4Str = full4.toString().padLeft(4, '0');
      final String charTex =
      charN < 0 ? '\\bar{${charN.abs()}}' : '$charN';
      final String charPlain =
      charN < 0 ? '${charN.abs()}\u0304' : '$charN';
      final String resLaTeX = '$charTex.$mant4Str';
      final String resPlain = '$charPlain.$mant4Str';

      String aClean = sigA.toStringAsFixed(4).replaceFirst(RegExp(r'0+$'), '');
      if (aClean.endsWith('.')) aClean = aClean.substring(0, aClean.length - 1);

      final trace = LogEqFourFigTrace(
        isAntilog: false,
        inputDisplay: s,
        fourSigDigits: sig4Str,
        rowKey: rowKey,
        colDigit: '$colIdx',
        diffDigit: '$diffIdx',
        mainEntry: main4.toString().padLeft(4, '0'),
        meanDiffAdd: diffAdd,
        combinedFourDigits: mant4Str,
        characteristic: charN,
        standardFormLaTeX: '$aClean \\times 10^{$charN}',
        standardFormPlain: '$aClean × 10^$charN',
        finalResultLaTeX: resLaTeX,
        finalResultPlain: resPlain,
      );

      final List<SimpleLogEqStep> steps = [
        SimpleLogEqStep(
          stepNumber: 1,
          ruleUsed: 'Express $s in Standard Form to Determine Characteristic',
          title: 'Step 1: Write \$$s = ${trace.standardFormLaTeX}\$ → Characteristic = **\$$charTex\$**!',
          description:
          '• The power of 10 in standard form gives the characteristic: **\$$charTex\$**.',
          mathLinesLaTeX: [
            '$s = ${trace.standardFormLaTeX} \\implies \\text{Characteristic} = \\mathbf{$charTex}',
          ],
          isRuleRecall: true,
        ),
        SimpleLogEqStep(
          stepNumber: 2,
          ruleUsed: '4-Figure Logarithm Table Lookup & Combine',
          title: 'Step 2: Look Up **$sig4Str** (Row **$rowKey**, Col **$colIdx**, Diff **+$diffIdx**) → **\$n = $resLaTeX\$** ✓!',
          description:
          '• **Mantissa:** **\$0.${trace.mainEntry} + 0.000$diffAdd = 0.$mant4Str\$**.\n'
              '• **Combine:** **\$n = \\log_{10}($s) = \\mathbf{$resLaTeX}\$** ✓!',
          mathLinesLaTeX: [
            '\\therefore \\; n = \\mathbf{$resLaTeX}',
          ],
        ),
      ];

      final String hTex = '\\textbf{Solve Log Table Equation: } \\log_{10}($s) = n \\implies \\mathbf{n = $resLaTeX}';
      return SimpleLogEqResult(
        eqMode: 3,
        ruleRecallTitle: 'Solving log₁₀(N) = n Using Standard Form & 4-Figure Tables!',
        ruleRecallBody:
        'Find the characteristic from standard form (**\$N = A \\times 10^c\$**, using bar notation **\$\\bar{c}\$** if **\$N < 1\$**), then append the positive 4-figure mantissa!',
        finalAnswersLaTeX: {
          'Equation': '\\log_{10}($s) = n',
          'Standard Form': trace.standardFormLaTeX,
          'Solved Value (n)': '\\mathbf{n = $resLaTeX}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; n = \\mathbf{$resLaTeX}']),
        steps: steps,
        canvasData: SimpleLogEqCanvasData(
          totalSteps: steps.length,
          visualKind: SimpleLogEqVisualKind.base10TableEqBoard,
          tableTrace: trace,
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX: '$s = ${trace.standardFormLaTeX} \\implies \\mathbf{n = $resLaTeX}',
          card1Title: 'Standard Form',
          card1LaTeX: trace.standardFormLaTeX,
          card2Title: '4-Fig Mantissa',
          card2LaTeX: '+0.$mant4Str',
          card3Title: 'Solved n',
          card3LaTeX: '\\mathbf{n = $resLaTeX}',
          bottomSummaryLaTeX: '\\therefore \\; n = \\mathbf{$resLaTeX}',
        ),
      );
    }

    // Variant 1: Solve log10(n) = L for unknown number n (using 4-Figure Antilog Table!)
    String rawL = inputRaw
        .trim()
        .replaceAll(' ', '')
        .replaceAll('−', '-')
        .replaceAll('\u0304', '');
    if (rawL.isEmpty) {
      throw const FormatException(
        'Please enter the given logarithm L (e.g. b2.6767 or 1.4684).',
      );
    }

    bool isBar = inputRaw.contains('\u0304');
    final RegExp latexBar = RegExp(r'^\\bar\{(\d+)\}(\.\d+)?$');
    final RegExpMatch? ml = latexBar.firstMatch(rawL);
    if (ml != null) {
      isBar = true;
      rawL = '${ml.group(1)}${ml.group(2) ?? ".0"}';
    } else if (rawL.toLowerCase().startsWith('bar')) {
      isBar = true;
      rawL = rawL.substring(3);
    } else if (rawL.toLowerCase().startsWith('b')) {
      isBar = true;
      rawL = rawL.substring(1);
    } else if (rawL.startsWith('-')) {
      isBar = true;
      rawL = rawL.substring(1);
    }

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(rawL)) {
      throw FormatException(
        'Invalid logarithm "$inputRaw"! Use formats like "b2.6767" or "1.4684".',
      );
    }
    final List<String> parts = rawL.split('.');
    final int charMag = int.parse(parts[0]);
    if (charMag > 10) {
      throw const FormatException('Characteristic must be ≤ 10.');
    }
    final int charSigned = isBar ? -charMag : charMag;
    final String fracStr = parts.length > 1 ? parts[1] : '0';
    final int mant4 = (double.parse('0.$fracStr') * 10000.0).round().clamp(0, 9999);
    final String mantStr = mant4.toString().padLeft(4, '0');

    final String rowKey = '.${mantStr.substring(0, 2)}';
    final int colIdx = int.parse(mantStr[2]);
    final int diffIdx = int.parse(mantStr[3]);
    final int first3 = int.parse(mantStr.substring(0, 3));
    final int mainSig4 = (math.pow(10.0, first3 / 1000.0) * 1000.0).round();
    final int fullSig4 = (math.pow(10.0, mant4 / 10000.0) * 1000.0).round();
    final int diffAdd = math.max(0, fullSig4 - mainSig4);

    final double sigA = fullSig4 / 1000.0;
    final double finalVal = sigA * math.pow(10.0, charSigned);
    final String finalNumStr = formatSigFigs(finalVal, 4);

    String aStr = sigA.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '');
    if (aStr.endsWith('.')) aStr = aStr.substring(0, aStr.length - 1);

    final String logTex = charSigned < 0
        ? '\\bar{${charSigned.abs()}}.$mantStr'
        : '$charSigned.$mantStr';
    final String logPlain = charSigned < 0
        ? '${charSigned.abs()}\u0304.$mantStr'
        : '$charSigned.$mantStr';

    final trace = LogEqFourFigTrace(
      isAntilog: true,
      inputDisplay: logPlain,
      fourSigDigits: mantStr,
      rowKey: rowKey,
      colDigit: '$colIdx',
      diffDigit: '$diffIdx',
      mainEntry: '$mainSig4',
      meanDiffAdd: diffAdd,
      combinedFourDigits: '$fullSig4',
      characteristic: charSigned,
      standardFormLaTeX: '$aStr \\times 10^{$charSigned}',
      standardFormPlain: '$aStr × 10^$charSigned',
      finalResultLaTeX: finalNumStr,
      finalResultPlain: finalNumStr,
    );

    final List<SimpleLogEqStep> steps = [
      SimpleLogEqStep(
        stepNumber: 1,
        ruleUsed: 'Rewrite log₁₀ n = $logPlain in Antilog Form: n = Antilog($logPlain)',
        title: 'Step 1: Separate Characteristic (**$charSigned**) & Positive Mantissa (**.$mantStr**)!',
        description:
        '• Look up ONLY the 4-digit mantissa **.$mantStr** in the Antilogarithm table, then multiply by **\$10^{$charSigned}\$**.',
        mathLinesLaTeX: [
          '\\log_{10} n = $logTex \\iff n = \\text{Antilog}($logTex)',
        ],
        isRuleRecall: true,
      ),
      SimpleLogEqStep(
        stepNumber: 2,
        ruleUsed: '4-Figure Antilogarithm Lookup & Decimal Placement',
        title: 'Step 2: Look Up **.$mantStr** → **${trace.standardFormLaTeX}** = **\$n = $finalNumStr\$** ✓!',
        description:
        '• **Row $rowKey**, **Col $colIdx** → **$mainSig4**; **Diff +$diffIdx** → **+$diffAdd** = **$fullSig4**.\n'
            '• **Final Number:** **\$n = ${trace.standardFormLaTeX} = \\mathbf{$finalNumStr}\$** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; n = ${trace.standardFormLaTeX} = \\mathbf{$finalNumStr}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Solve Antilog Equation: } \\log_{10} n = $logTex \\implies \\mathbf{n = $finalNumStr}';
    return SimpleLogEqResult(
      eqMode: 3,
      ruleRecallTitle: 'Solving log₁₀ n = L Using 4-Figure Antilogarithm Tables!',
      ruleRecallBody:
      'If **\$\\log_{10} n = L\$**, then **\$n = \\text{Antilog}(L)\$** — look up the positive mantissa **.xxxx** and shift the decimal point according to the characteristic!',
      finalAnswersLaTeX: {
        'Equation': '\\log_{10} n = $logTex',
        'Standard Form': trace.standardFormLaTeX,
        'Solved Number (n)': '\\mathbf{n = $finalNumStr}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; n = \\mathbf{$finalNumStr}']),
      steps: steps,
      canvasData: SimpleLogEqCanvasData(
        totalSteps: steps.length,
        visualKind: SimpleLogEqVisualKind.base10TableEqBoard,
        tableTrace: trace,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'n = \\text{Antilog}($logTex) = ${trace.standardFormLaTeX} = \\mathbf{$finalNumStr}',
        card1Title: 'Characteristic',
        card1LaTeX: '$charSigned',
        card2Title: 'Standard Form',
        card2LaTeX: trace.standardFormLaTeX,
        card3Title: 'Solved n',
        card3LaTeX: '\\mathbf{n = $finalNumStr}',
        bottomSummaryLaTeX: '\\therefore \\; n = \\mathbf{$finalNumStr}',
      ),
    );
  }
}