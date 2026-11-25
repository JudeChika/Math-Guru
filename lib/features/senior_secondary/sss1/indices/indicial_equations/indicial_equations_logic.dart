import 'dart:math' as math;
import 'indicial_equations_models.dart';

/// Exact rational arithmetic helper for fractional exponents and exact solutions.
class _IndRat {
  final int num;
  final int den;

  const _IndRat(this.num, [this.den = 1]);

  static int gcd(int a, int b) {
    a = a.abs();
    b = b.abs();
    while (b != 0) {
      final int t = b;
      b = a % b;
      a = t;
    }
    return a == 0 ? 1 : a;
  }

  factory _IndRat.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _IndRat(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _IndRat(sign * (an ~/ g), ad ~/ g);
  }

  factory _IndRat.parse(String raw) {
    final String s =
    raw.trim().replaceAll('−', '-').replaceAll('(', '').replaceAll(')', '');
    if (s.isEmpty) return const _IndRat(0, 1);
    if (s.contains('/')) {
      final List<String> p = s.split('/');
      return _IndRat.from(int.parse(p[0].trim()), int.parse(p[1].trim()));
    }
    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0]) * d + int.parse(p[1]);
      return _IndRat.from(neg ? -n : n, d);
    }
    return _IndRat.from(int.parse(s), 1);
  }

  _IndRat operator +(_IndRat o) =>
      _IndRat.from(num * o.den + o.num * den, den * o.den);
  _IndRat operator -(_IndRat o) =>
      _IndRat.from(num * o.den - o.num * den, den * o.den);
  _IndRat operator *(_IndRat o) => _IndRat.from(num * o.num, den * o.den);
  _IndRat operator /(_IndRat o) {
    if (o.num == 0) throw const FormatException('Cannot divide by zero.');
    return _IndRat.from(num * o.den, den * o.num);
  }

  _IndRat operator -() => _IndRat(-num, den);

  double get toDouble => num / den;
  bool get isZero => num == 0;
  bool get isOne => num == 1 && den == 1;
  bool get isNegOne => num == -1 && den == 1;
  bool get isNeg => num < 0;
  bool get isInt => den == 1;
  _IndRat abs() => _IndRat(num.abs(), den);

  String toLaTeX() {
    if (num == 0) return '0';
    final String sign = num < 0 ? '-' : '';
    final int an = num.abs();
    if (den == 1) return '$sign$an';
    return '$sign\\frac{$an}{$den}';
  }

  String toMixedLaTeX() {
    if (den == 1 || num.abs() < den) return toLaTeX();
    final String sign = num < 0 ? '-' : '';
    final int an = num.abs();
    final int w = an ~/ den;
    final int r = an % den;
    if (r == 0) return '$sign$w';
    return '$sign$w\\frac{$r}{$den}';
  }
}

/// Linear expression m*v + c with exact rational coefficients.
class _LinExp {
  final _IndRat m;
  final _IndRat c;

  const _LinExp(this.m, this.c);

  _LinExp operator +(_LinExp o) => _LinExp(m + o.m, c + o.c);
  _LinExp operator -(_LinExp o) => _LinExp(m - o.m, c - o.c);
  _LinExp scale(int k) => _LinExp(m * _IndRat(k, 1), c * _IndRat(k, 1));

  String toLaTeX(String v) {
    final List<String> parts = [];
    if (!m.isZero) {
      if (m.isOne) {
        parts.add(v);
      } else if (m.isNegOne) {
        parts.add('-$v');
      } else {
        parts.add('${m.toLaTeX()}$v');
      }
    }
    if (!c.isZero || parts.isEmpty) {
      if (parts.isEmpty) {
        parts.add(c.toLaTeX());
      } else {
        parts.add(c.isNeg ? ' - ${c.abs().toLaTeX()}' : ' + ${c.toLaTeX()}');
      }
    }
    return parts.join();
  }
}

class _BaseFactor {
  final bool isDiv;
  final _IndRat base;
  final String rawBase;
  final _LinExp exp;
  final String rawExp;

  const _BaseFactor({
    required this.isDiv,
    required this.base,
    required this.rawBase,
    required this.exp,
    required this.rawExp,
  });
}

class IndicialEquationsLogic {
  // ===========================================================================
  // CURATED PRACTICE & WAEC/JAMB PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<IndicialEqPreset> examPresets = [
    IndicialEqPreset(
      chipLabel: "Unknown Base: y^(1/2) = 3",
      mode: 0,
      input1: "1",
      input2: "1/2",
      input3: "3",
      input4: "0",
      varName: "y",
    ),
    IndicialEqPreset(
      chipLabel: "Negative Fractional Base: n^(-2/3) = 9",
      mode: 0,
      input1: "1",
      input2: "-2/3",
      input3: "9",
      input4: "0",
      varName: "n",
    ),
    IndicialEqPreset(
      chipLabel: "With Coefficient: 2r^(3/2) = 54",
      mode: 0,
      input1: "2",
      input2: "3/2",
      input3: "54",
      input4: "0",
      varName: "r",
    ),
    IndicialEqPreset(
      chipLabel: "Negative Exponent: 2x^(-1/3) = -14",
      mode: 0,
      input1: "2",
      input2: "-1/3",
      input3: "-14",
      input4: "0",
      varName: "x",
    ),
    IndicialEqPreset(
      chipLabel: "Variable Both Sides: 5x = 40x^(-1/2)",
      mode: 0,
      input1: "5",
      input2: "1",
      input3: "40",
      input4: "-1/2",
      varName: "x",
    ),
    IndicialEqPreset(
      chipLabel: "Common Base: 3^(x-1) = 81",
      mode: 1,
      input1: "3",
      input2: "x-1",
      input3: "81",
      input4: "1",
    ),
    IndicialEqPreset(
      chipLabel: "Decimal Base: (0.25)^(x-1) = 32",
      mode: 1,
      input1: "0.25",
      input2: "x-1",
      input3: "32",
      input4: "1",
    ),
    IndicialEqPreset(
      chipLabel: "Fraction RHS: 10^(-3x) = 1/1000",
      mode: 1,
      input1: "10",
      input2: "-3x",
      input3: "1/1000",
      input4: "1",
    ),
    IndicialEqPreset(
      chipLabel: "Zero Index RHS: 2^(x+1) = 1",
      mode: 1,
      input1: "2",
      input2: "x+1",
      input3: "1",
      input4: "1",
    ),
    IndicialEqPreset(
      chipLabel: "WAEC Common Base: 2^(4-6x) = 8^(1-x)",
      mode: 1,
      input1: "2",
      input2: "4-6x",
      input3: "8",
      input4: "1-x",
    ),
    IndicialEqPreset(
      chipLabel: "Quotient Equation: 5^(x+3) / 25^(2x-3) = 1",
      mode: 2,
      input1: "5^(x+3) / 25^(2x-3) = 1",
    ),
    IndicialEqPreset(
      chipLabel: "JAMB Standard: 5^(2x-2) * 5^(x+1) = 0.04",
      mode: 2,
      input1: "5^(2x-2) * 5^(x+1) = 0.04",
    ),
    IndicialEqPreset(
      chipLabel: "WAEC Standard: 9^(2x-1) * 3^(3x-1) = 27^(x+3)",
      mode: 2,
      input1: "9^(2x-1) * 3^(3x-1) = 27^(x+3)",
    ),
    IndicialEqPreset(
      chipLabel: "Fractional Power: 4^x = 2^(1/2) * 8",
      mode: 2,
      input1: "4^x = 2^(1/2) * 8",
    ),
    IndicialEqPreset(
      chipLabel: "WAEC Exam: 2 * 4^(1-y) = 8^(-y)",
      mode: 2,
      input1: "2 * 4^(1-y) = 8^(-y)",
    ),
    IndicialEqPreset(
      chipLabel: "Multi-Term Exam: 2 * 4^(a-3) = 16^a / 8^(1-a)",
      mode: 2,
      input1: "2 * 4^(a-3) = 16^a / 8^(1-a)",
    ),
  ];

  static String _cleanDouble(double v, {int maxDec = 5}) {
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static int? _exactIntRoot(int n, int q) {
    if (n < 0) return null;
    if (n == 0) return 0;
    if (n == 1 || q == 1) return n;
    final int approx = math.pow(n, 1.0 / q).round();
    for (int cand = math.max(1, approx - 2); cand <= approx + 2; cand++) {
      int p = 1;
      for (int i = 0; i < q; i++) {
        p *= cand;
      }
      if (p == n) return cand;
    }
    return null;
  }

  /// Checks if positive rational `r` equals `prime^k` for an integer `k` (positive, zero, or negative).
  static int? _logBaseInt(_IndRat r, int base) {
    if (r.num <= 0) return null;
    if (r.isOne) return 0;
    if (r.den == 1) {
      int cur = r.num;
      int k = 0;
      while (cur > 1) {
        if (cur % base != 0) return null;
        cur ~/= base;
        k++;
      }
      return k;
    }
    if (r.num == 1) {
      int cur = r.den;
      int k = 0;
      while (cur > 1) {
        if (cur % base != 0) return null;
        cur ~/= base;
        k++;
      }
      return -k;
    }
    return null;
  }

  /// Finds the smallest integer base P >= 2 such that every rational in `bases` is an exact integer power of P.
  static int? _findCommonBase(List<_IndRat> bases) {
    final List<int> candidates = [2, 3, 5, 7, 10, 11, 13, 6, 4, 8, 9, 12];
    for (final int p in candidates) {
      if (bases.every((b) => _logBaseInt(b, p) != null)) {
        return p;
      }
    }
    return null;
  }

  /// Parses a linear exponent string like "x-1", "2x-3", "4-6x", "-y", "1/2", "2(x-1)", "1".
  static _LinExp _parseLinearExp(String raw, String varName) {
    String s = raw.trim().replaceAll('−', '-').replaceAll(' ', '');
    if (s.isEmpty) return const _LinExp(_IndRat(1, 1), _IndRat(0, 1));

    // Strip outer wrapping parentheses if balanced
    while (s.startsWith('(') && s.endsWith(')')) {
      int depth = 0;
      bool wrapsAll = true;
      for (int i = 0; i < s.length - 1; i++) {
        if (s[i] == '(') depth++;
        if (s[i] == ')') depth--;
        if (depth == 0) {
          wrapsAll = false;
          break;
        }
      }
      if (wrapsAll) {
        s = s.substring(1, s.length - 1);
      } else {
        break;
      }
    }

    // Check k*(inner) like 2(x-1)
    final RegExp multBracket = RegExp(r'^([+-]?\d+)\(([^()]+)\)$');
    final Match? mb = multBracket.firstMatch(s);
    if (mb != null) {
      final int k = int.parse(mb.group(1)!);
      final _LinExp inner = _parseLinearExp(mb.group(2)!, varName);
      return inner.scale(k);
    }

    // Split into signed terms
    final RegExp termReg = RegExp(
      r'([+-]?)(\d+(?:/\d+)?(?:\.\d+)?)?(' + varName + r')?',
      caseSensitive: false,
    );
    _IndRat mTotal = const _IndRat(0, 1);
    _IndRat cTotal = const _IndRat(0, 1);
    int pos = 0;

    for (final RegExpMatch match in termReg.allMatches(s)) {
      if (match.group(0)!.isEmpty) continue;
      if (match.start != pos) {
        throw FormatException("Could not parse exponent '$raw'.");
      }
      final int sign = match.group(1) == '-' ? -1 : 1;
      final String? numStr = match.group(2);
      final bool hasVar = match.group(3) != null;

      if (hasVar) {
        final _IndRat mag =
        numStr == null ? const _IndRat(1, 1) : _IndRat.parse(numStr);
        mTotal = mTotal + (sign < 0 ? -mag : mag);
      } else if (numStr != null) {
        final _IndRat mag = _IndRat.parse(numStr);
        cTotal = cTotal + (sign < 0 ? -mag : mag);
      }
      pos = match.end;
    }

    if (pos != s.length) {
      throw FormatException("Could not parse exponent '$raw'.");
    }
    return _LinExp(mTotal, cTotal);
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static IndicialEqResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String input3 = '',
    String input4 = '',
    String varName = 'x',
  }) {
    try {
      final String v =
      varName.trim().isEmpty ? 'x' : varName.trim()[0].toLowerCase();

      if (mode == 0) {
        return _solveUnknownInBase(input1, input2, input3, input4, v);
      } else if (mode == 1) {
        return _solveTwoSideCommonBase(input1, input2, input3, input4, v);
      } else {
        return _solveMultiTermEquation(input1);
      }
    } catch (e) {
      return IndicialEqResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your indicial equation format and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: UNKNOWN IN THE BASE (k1 * x^p1 = k2 * x^p2)
  // ===========================================================================
  static IndicialEqResult _solveUnknownInBase(
      String k1Raw,
      String p1Raw,
      String k2Raw,
      String p2Raw,
      String v,
      ) {
    final _IndRat k1 = _IndRat.parse(k1Raw.trim().isEmpty ? '1' : k1Raw);
    final _IndRat p1 = _IndRat.parse(p1Raw.trim().isEmpty ? '1' : p1Raw);
    final _IndRat k2 = _IndRat.parse(k2Raw.trim());
    final _IndRat p2 = _IndRat.parse(p2Raw.trim().isEmpty ? '0' : p2Raw);

    if (k1.isZero) {
      throw const FormatException('Leading coefficient k₁ cannot be zero.');
    }

    final _IndRat netPow = p1 - p2;
    if (netPow.isZero) {
      throw const FormatException(
        'The variable powers on both sides cancel out (p₁ = p₂).',
      );
    }

    final _IndRat isolatedRhs = k2 / k1;
    final String lhsOrig =
        "${k1.isOne ? '' : k1.toLaTeX()}$v^{${p1.toLaTeX()}}";
    final String rhsOrig = p2.isZero
        ? k2.toLaTeX()
        : "${k2.isOne ? '' : k2.toLaTeX()}$v^{${p2.toLaTeX()}}";
    final String origEqLaTeX = "$lhsOrig = $rhsOrig";

    final List<String> isoStepsLaTeX = [origEqLaTeX];
    if (!p2.isZero) {
      isoStepsLaTeX.add(
        "\\text{Divide both sides by } $v^{${p2.toLaTeX()}}: \\; ${k1.isOne ? '' : k1.toLaTeX()}$v^{${p1.toLaTeX()} - (${p2.toLaTeX()})} = ${k2.toLaTeX()} \\implies ${k1.isOne ? '' : k1.toLaTeX()}$v^{${netPow.toLaTeX()}} = ${k2.toLaTeX()}",
      );
    }
    if (!k1.isOne) {
      isoStepsLaTeX.add(
        "\\text{Divide both sides by } ${k1.toLaTeX()}: \\; $v^{${netPow.toLaTeX()}} = \\frac{${k2.toLaTeX()}}{${k1.toLaTeX()}} = \\mathbf{${isolatedRhs.toLaTeX()}}",
      );
    }

    // Reciprocal exponent: q / p
    final _IndRat recipPow = _IndRat.from(netPow.den, netPow.num);
    final int pNum = netPow.num;
    final int qDen = netPow.den;

    // Evaluate isolatedRhs ^ (qDen / pNum)
    final bool rhsIsNeg = isolatedRhs.isNeg;
    if (rhsIsNeg && pNum.abs().isEven) {
      throw const FormatException(
        'No real solution: an even root of a negative number is not real.',
      );
    }

    final bool hasPlusMinus = pNum.abs().isEven && !rhsIsNeg;
    _IndRat workRhs = isolatedRhs.abs();
    int evalPower = qDen;
    int evalRoot = pNum.abs();

    if (pNum < 0) {
      workRhs = _IndRat.from(workRhs.den, workRhs.num);
    }

    final int? rN = _exactIntRoot(workRhs.num, evalRoot);
    final int? rD = _exactIntRoot(workRhs.den, evalRoot);
    String finalValLaTeX;
    String evalDetailLaTeX;

    if (rN != null && rD != null) {
      final int resN = math.pow(rN, evalPower).toInt();
      final int resD = math.pow(rD, evalPower).toInt();
      final _IndRat exactAns = _IndRat.from(rhsIsNeg ? -resN : resN, resD);
      finalValLaTeX =
      hasPlusMinus ? "\\pm ${exactAns.toLaTeX()}" : exactAns.toLaTeX();
      evalDetailLaTeX =
      "\\left(${isolatedRhs.toLaTeX()}\\right)^{${recipPow.toLaTeX()}} = \\mathbf{$finalValLaTeX}";
    } else {
      final double approx =
      math.pow(workRhs.toDouble, evalPower / evalRoot).toDouble();
      final String approxStr = _cleanDouble(rhsIsNeg ? -approx : approx, maxDec: 4);
      finalValLaTeX = hasPlusMinus ? "\\pm $approxStr" : approxStr;
      evalDetailLaTeX =
      "\\left(${isolatedRhs.toLaTeX()}\\right)^{${recipPow.toLaTeX()}} \\approx \\mathbf{$finalValLaTeX}";
    }

    final String recipStepLaTeX =
        "\\left($v^{${netPow.toLaTeX()}}\\right)^{${recipPow.toLaTeX()}} = \\left(${isolatedRhs.toLaTeX()}\\right)^{${recipPow.toLaTeX()}}";
    final String cancelStepLaTeX =
        "$v^{${netPow.toLaTeX()} \\times ${recipPow.toLaTeX()}} = $v^1 = \\mathbf{$finalValLaTeX}";

    final String summaryBox =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Original Equation} & $origEqLaTeX \\\\ \\hline "
        "\\textbf{Isolated Power} & $v^{${netPow.toLaTeX()}} = ${isolatedRhs.toLaTeX()} \\\\ \\hline "
        "\\textbf{Reciprocal Power Applied} & ${recipPow.toLaTeX()} \\\\ \\hline "
        "\\textbf{Solution} & \\mathbf{$v = $finalValLaTeX} \\\\ \\hline "
        "\\end{array}";

    return IndicialEqResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Equation": origEqLaTeX,
        "Isolated Form": "$v^{${netPow.toLaTeX()}} = ${isolatedRhs.toLaTeX()}",
        "Final Answer": "\\mathbf{$v = $finalValLaTeX}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Solve for } $v \\textbf{ in } $origEqLaTeX",
        "",
        "\\textbf{Step 1: Isolate } $v^{${netPow.toLaTeX()}}",
        ...isoStepsLaTeX,
        "",
        "\\textbf{Step 2: Raise Both Sides to the Reciprocal Exponent } \\left(${recipPow.toLaTeX()}\\right)",
        recipStepLaTeX,
        cancelStepLaTeX,
        evalDetailLaTeX,
        "\\therefore \\; \\mathbf{$v = $finalValLaTeX}",
      ],
      steps: [
        IndicialEqStep(
          title: "Step 1: Isolate the Variable Power (\$$v^{${netPow.toLaTeX()}}\$)",
          description:
          "• Gather the variable powers on the left and constants on the right to get \$$v^{${netPow.toLaTeX()}} = ${isolatedRhs.toLaTeX()}\$.",
          mathLinesLaTeX: isoStepsLaTeX,
        ),
        IndicialEqStep(
          title:
          "Step 2: Raise Both Sides to the Reciprocal Power (\$${recipPow.toLaTeX()}\$)",
          description:
          "• Raising both sides to the reciprocal power \$${recipPow.toLaTeX()}\$ cancels the exponent on \$$v\$ because \$${netPow.toLaTeX()} \\times ${recipPow.toLaTeX()} = 1\$.",
          mathLinesLaTeX: [recipStepLaTeX, cancelStepLaTeX, evalDetailLaTeX],
        ),
        IndicialEqStep(
          title: "Step 3: State the Final Value of \$$v\$",
          description: hasPlusMinus
              ? "• Because the denominator of the reciprocal power is even, remember both positive and negative roots: \$$v = $finalValLaTeX\$."
              : "• Simplifying completely gives \$$v = $finalValLaTeX\$.",
          mathLinesLaTeX: [summaryBox, "\\therefore \\; \\mathbf{$v = $finalValLaTeX}"],
        ),
      ],
      canvasData: IndicialEqCanvasData(
        headerLaTeX: "\\text{Indicial Equation (Unknown Base): } $origEqLaTeX",
        subHeaderLaTeX:
        "$v^{${netPow.toLaTeX()}} = ${isolatedRhs.toLaTeX()} \\implies \\mathbf{$v = $finalValLaTeX}",
        card1Title: "Isolated Power",
        card1LaTeX: "$v^{${netPow.toLaTeX()}} = ${isolatedRhs.toLaTeX()}",
        card2Title: "Reciprocal Power",
        card2LaTeX: recipPow.toLaTeX(),
        card3Title: "Solution",
        card3LaTeX: "\\mathbf{$v = $finalValLaTeX}",
        mainBoxLaTeX: summaryBox,
        bottomSummaryLaTeX: "\\therefore \\; \\mathbf{$v = $finalValLaTeX}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: TWO-SIDE COMMON BASE (A^(px+q) = B^(rx+s))
  // ===========================================================================
  static IndicialEqResult _solveTwoSideCommonBase(
      String baseARaw,
      String expARaw,
      String baseBRaw,
      String expBRaw,
      String v,
      ) {
    final String eqStr =
        "(${baseARaw.trim()})^(${expARaw.trim().isEmpty ? '1' : expARaw.trim()}) = (${baseBRaw.trim()})^(${expBRaw.trim().isEmpty ? '1' : expBRaw.trim()})";
    final IndicialEqResult res = _solveMultiTermEquation(eqStr, forcedVar: v);
    return IndicialEqResult(
      mode: 1,
      finalAnswersLaTeX: res.finalAnswersLaTeX,
      workingsLaTeX: res.workingsLaTeX,
      steps: res.steps,
      canvasData: res.canvasData,
      valid: res.valid,
      errorMessage: res.errorMessage,
    );
  }

  // ===========================================================================
  // MODE 2: GENERAL MULTI-TERM / FRACTIONAL INDICIAL EQUATION SOLVER (WAEC/JAMB)
  // ===========================================================================
  static List<_BaseFactor> _parseSideFactors(String sideRaw, String varName) {
    String s = sideRaw.trim().replaceAll('×', '*').replaceAll('÷', '/').replaceAll('−', '-');
    if (s.isEmpty) throw const FormatException('One side of the equation is empty.');

    // Tokenize top-level * and / operators (outside parentheses)
    final List<({bool isDiv, String token})> rawFactors = [];
    int depth = 0;
    int start = 0;
    bool nextIsDiv = false;

    for (int i = 0; i < s.length; i++) {
      final String ch = s[i];
      if (ch == '(') {
        depth++;
      } else if (ch == ')') {
        depth--;
      } else if (depth == 0 && (ch == '*' || ch == '/')) {
        final String seg = s.substring(start, i).trim();
        if (seg.isNotEmpty) {
          rawFactors.add((isDiv: nextIsDiv, token: seg));
        }
        nextIsDiv = (ch == '/');
        start = i + 1;
      }
    }
    final String lastSeg = s.substring(start).trim();
    if (lastSeg.isNotEmpty) {
      rawFactors.add((isDiv: nextIsDiv, token: lastSeg));
    }

    final List<_BaseFactor> parsed = [];
    for (final item in rawFactors) {
      String tok = item.token;

      // Unwrap outer parentheses around denominator group e.g. /(3 * 81^x)
      if (tok.startsWith('(') && tok.endsWith(')') && tok.contains('*')) {
        final String inner = tok.substring(1, tok.length - 1);
        final List<_BaseFactor> sub = _parseSideFactors(inner, varName);
        for (final sf in sub) {
          parsed.add(_BaseFactor(
            isDiv: item.isDiv ? !sf.isDiv : sf.isDiv,
            base: sf.base,
            rawBase: sf.rawBase,
            exp: sf.exp,
            rawExp: sf.rawExp,
          ));
        }
        continue;
      }

      // Split into base ^ exponent at top-level '^'
      int caretIdx = -1;
      int d = 0;
      for (int i = 0; i < tok.length; i++) {
        if (tok[i] == '(') d++;
        if (tok[i] == ')') d--;
        if (d == 0 && tok[i] == '^') {
          caretIdx = i;
          break;
        }
      }

      String bStr;
      String eStr;
      if (caretIdx == -1) {
        bStr = tok;
        eStr = '1';
      } else {
        bStr = tok.substring(0, caretIdx).trim();
        eStr = tok.substring(caretIdx + 1).trim();
      }

      final _IndRat baseRat = _IndRat.parse(bStr);
      final _LinExp linExp = _parseLinearExp(eStr, varName);
      parsed.add(_BaseFactor(
        isDiv: item.isDiv,
        base: baseRat,
        rawBase: bStr.replaceAll('(', '').replaceAll(')', ''),
        exp: linExp,
        rawExp: eStr.replaceAll('(', '').replaceAll(')', ''),
      ));
    }

    return parsed;
  }

  static IndicialEqResult _solveMultiTermEquation(
      String rawEq, {
        String? forcedVar,
      }) {
    final String cleaned = rawEq.trim().replaceAll('−', '-');
    if (!cleaned.contains('=')) {
      throw const FormatException(
        'Please include an equals sign "=" (e.g. 9^(2x-1) * 3^(3x-1) = 27^(x+3)).',
      );
    }

    final List<String> sides = cleaned.split('=');
    if (sides.length != 2) {
      throw const FormatException('Enter a single equation with one "=".');
    }

    // Detect variable letter (e.g. x, y, n, a)
    final Match? vm = RegExp(r'[a-zA-Z]').firstMatch(cleaned);
    final String v = forcedVar ?? (vm != null ? vm.group(0)!.toLowerCase() : 'x');

    final List<_BaseFactor> lhsFactors = _parseSideFactors(sides[0], v);
    final List<_BaseFactor> rhsFactors = _parseSideFactors(sides[1], v);

    // Find common prime base P across all non-1 bases
    final List<_IndRat> allBases = [
      ...lhsFactors.map((f) => f.base),
      ...rhsFactors.map((f) => f.base),
    ];
    final int? commonP = _findCommonBase(allBases);
    if (commonP == null) {
      throw const FormatException(
        'Could not find a common integer prime base (e.g. 2, 3, 5, 7, 10) for all terms in this equation. Please check your bases.',
      );
    }

    String formatFactorOrig(_BaseFactor f) {
      final String b = f.base.isInt ? '${f.base.num}' : f.base.toLaTeX();
      if (f.rawExp == '1') return b;
      return f.base.isInt ? '${b}^{${f.rawExp}}' : '\\left($b\\right)^{${f.rawExp}}';
    }

    String formatSideOrig(List<_BaseFactor> list) {
      final StringBuffer sb = StringBuffer();
      for (int i = 0; i < list.length; i++) {
        if (i > 0) sb.write(list[i].isDiv ? ' \\div ' : ' \\times ');
        sb.write(formatFactorOrig(list[i]));
      }
      return sb.toString();
    }

    final String origEqLaTeX =
        "${formatSideOrig(lhsFactors)} = ${formatSideOrig(rhsFactors)}";

    // Convert every factor to commonP ^ (...)
    final List<String> rewriteStepsLaTeX = [];
    final List<String> rewritePlain = [];

    _LinExp lhsExpSum = const _LinExp(_IndRat(0, 1), _IndRat(0, 1));
    final List<String> lhsRewrittenTerms = [];
    for (final _BaseFactor f in lhsFactors) {
      final int k = _logBaseInt(f.base, commonP)!;
      final _LinExp scaled = f.exp.scale(k);
      lhsExpSum = f.isDiv ? (lhsExpSum - scaled) : (lhsExpSum + scaled);
      final String termLaTeX = "${commonP}^{${scaled.toLaTeX(v)}}";
      lhsRewrittenTerms.add("${f.isDiv ? '\\div ' : (lhsRewrittenTerms.isEmpty ? '' : '\\times ')}$termLaTeX");
      if (f.base.num != commonP || !f.base.isInt) {
        rewriteStepsLaTeX.add(
          "\\bullet \\; ${f.base.toLaTeX()} = ${commonP}^{$k} \\implies ${formatFactorOrig(f)} = (${commonP}^{$k})^{${f.rawExp}} = \\mathbf{$termLaTeX}",
        );
        rewritePlain.add("• Rewrite \$${f.base.toLaTeX()} = ${commonP}^{$k}\$ → \$$termLaTeX\$.");
      }
    }

    _LinExp rhsExpSum = const _LinExp(_IndRat(0, 1), _IndRat(0, 1));
    final List<String> rhsRewrittenTerms = [];
    for (final _BaseFactor f in rhsFactors) {
      final int k = _logBaseInt(f.base, commonP)!;
      final _LinExp scaled = f.exp.scale(k);
      rhsExpSum = f.isDiv ? (rhsExpSum - scaled) : (rhsExpSum + scaled);
      final String termLaTeX = "${commonP}^{${scaled.toLaTeX(v)}}";
      rhsRewrittenTerms.add("${f.isDiv ? '\\div ' : (rhsRewrittenTerms.isEmpty ? '' : '\\times ')}$termLaTeX");
      if (f.base.num != commonP || !f.base.isInt) {
        rewriteStepsLaTeX.add(
          "\\bullet \\; ${f.base.toLaTeX()} = ${commonP}^{$k} \\implies ${formatFactorOrig(f)} = (${commonP}^{$k})^{${f.rawExp}} = \\mathbf{$termLaTeX}",
        );
        rewritePlain.add("• Rewrite \$${f.base.toLaTeX()} = ${commonP}^{$k}\$ → \$$termLaTeX\$.");
      }
    }

    final String lhsCombinedExpLaTeX = lhsExpSum.toLaTeX(v);
    final String rhsCombinedExpLaTeX = rhsExpSum.toLaTeX(v);
    final String commonBaseEqLaTeX =
        "${commonP}^{$lhsCombinedExpLaTeX} = ${commonP}^{$rhsCombinedExpLaTeX}";

    // Equate exponents: lhsExpSum = rhsExpSum => (mL - mR)*v = cR - cL
    final _IndRat coeffV = lhsExpSum.m - rhsExpSum.m;
    final _IndRat constRhs = rhsExpSum.c - lhsExpSum.c;

    if (coeffV.isZero) {
      throw const FormatException(
        'The unknown variable cancels out when equating exponents! Please check your equation.',
      );
    }

    final _IndRat solution = constRhs / coeffV;
    final String solExactLaTeX = solution.toLaTeX();
    final String solMixedLaTeX = solution.toMixedLaTeX();
    final String solDecStr = _cleanDouble(solution.toDouble, maxDec: 4);

    final List<String> linearSolveLaTeX = [
      "\\text{Since the bases are equal (both Base $commonP), equate the indices:}",
      "$lhsCombinedExpLaTeX = $rhsCombinedExpLaTeX",
      "${coeffV.toLaTeX()}$v = ${constRhs.toLaTeX()}",
      "$v = \\frac{${constRhs.toLaTeX()}}{${coeffV.toLaTeX()}} = \\mathbf{$solExactLaTeX}${solMixedLaTeX != solExactLaTeX ? ' = \\mathbf{$solMixedLaTeX}' : ''}${!solution.isInt ? ' \\; ($solDecStr)' : ''}",
    ];

    final String summaryBox =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Common Prime Base} & \\mathbf{$commonP} \\\\ \\hline "
        "\\textbf{Single-Base Equation} & $commonBaseEqLaTeX \\\\ \\hline "
        "\\textbf{Equated Indices} & $lhsCombinedExpLaTeX = $rhsCombinedExpLaTeX \\\\ \\hline "
        "\\textbf{Final Solution} & \\mathbf{$v = $solMixedLaTeX} \\\\ \\hline "
        "\\end{array}";

    return IndicialEqResult(
      mode: 2,
      finalAnswersLaTeX: {
        "Common Base": "\\mathbf{$commonP}",
        "Linear Equation": "$lhsCombinedExpLaTeX = $rhsCombinedExpLaTeX",
        "Solution ($v)":
        "\\mathbf{$v = $solMixedLaTeX}${!solution.isInt ? ' \\; ($solDecStr)' : ''}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Solve for } $v \\textbf{ in } $origEqLaTeX",
        "",
        "\\textbf{Step 1: Express Every Base as a Power of Common Base $commonP}",
        ...rewriteStepsLaTeX,
        "${lhsRewrittenTerms.join(' ')} = ${rhsRewrittenTerms.join(' ')}",
        "",
        "\\textbf{Step 2: Apply Laws of Indices (Add for } \\times, \\textbf{ Subtract for } \\div\\textbf{)}",
        commonBaseEqLaTeX,
        "",
        "\\textbf{Step 3: Equate the Powers \\& Solve for } $v",
        ...linearSolveLaTeX,
      ],
      steps: [
        IndicialEqStep(
          title: "Step 1: Rewrite Every Term Using the Common Prime Base ($commonP)",
          description: rewritePlain.isEmpty
              ? "• Every term already has Base $commonP."
              : rewritePlain.join('\n'),
          mathLinesLaTeX: [
            ...rewriteStepsLaTeX,
            "${lhsRewrittenTerms.join(' ')} = ${rhsRewrittenTerms.join(' ')}",
          ],
        ),
        IndicialEqStep(
          title: "Step 2: Combine Exponents on Each Side Using Laws of Indices",
          description:
          "• On each side, add exponents of multiplied Base-$commonP terms and subtract exponents of divided Base-$commonP terms to obtain \$$commonBaseEqLaTeX\$.",
          mathLinesLaTeX: [commonBaseEqLaTeX],
        ),
        IndicialEqStep(
          title: "Step 3: Equate the Indices & Solve the Linear Equation for \$$v\$",
          description:
          "• Since both sides now have the same base ($commonP), their powers must be equal: \$$lhsCombinedExpLaTeX = $rhsCombinedExpLaTeX\$.\n"
              "• Collect like terms and divide by \$${coeffV.toLaTeX()}\$ to find \$$v = $solMixedLaTeX\$.",
          mathLinesLaTeX: [...linearSolveLaTeX, summaryBox],
        ),
      ],
      canvasData: IndicialEqCanvasData(
        headerLaTeX: "\\text{Indicial Equation (Common Base $commonP): } $origEqLaTeX",
        subHeaderLaTeX:
        "$commonBaseEqLaTeX \\implies $lhsCombinedExpLaTeX = $rhsCombinedExpLaTeX",
        card1Title: "Common Base",
        card1LaTeX: "P = $commonP",
        card2Title: "Index Equation",
        card2LaTeX: "$lhsCombinedExpLaTeX = $rhsCombinedExpLaTeX",
        card3Title: "Solution",
        card3LaTeX: "\\mathbf{$v = $solMixedLaTeX}",
        mainBoxLaTeX: summaryBox,
        bottomSummaryLaTeX:
        "\\therefore \\; \\mathbf{$v = $solMixedLaTeX}${!solution.isInt ? ' \\; ($solDecStr)' : ''}",
      ),
    );
  }
}