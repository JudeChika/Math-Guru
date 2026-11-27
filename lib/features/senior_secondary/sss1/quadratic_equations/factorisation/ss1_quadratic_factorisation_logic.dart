import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'ss1_quadratic_factorisation_models.dart';

/// Exact Rational Number helper so fractional coefficients (e.g. 1/16 - (1/2)r + r²)
/// and fractional roots (e.g. -1 1/2, 4 1/2, -1/3) are solved with 100% exactness.
class _QfFrac {
  final int num;
  final int den;

  const _QfFrac(this.num, [this.den = 1]);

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

  static int lcm(int a, int b) {
    if (a == 0 || b == 0) return 1;
    return (a.abs() ~/ gcd(a, b)) * b.abs();
  }

  factory _QfFrac.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _QfFrac(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _QfFrac(sign * (an ~/ g), ad ~/ g);
  }

  factory _QfFrac.parse(String raw, {int defaultIfEmpty = 0}) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(',', '').trim();
    if (s.isEmpty) return _QfFrac(defaultIfEmpty, 1);
    if (s == '+') return const _QfFrac(1, 1);
    if (s == '-') return const _QfFrac(-1, 1);

    final RegExp mixedReg = RegExp(r'^([+-]?\d+)\s+(\d+)\s*/\s*(\d+)$');
    final Match? mm = mixedReg.firstMatch(s);
    if (mm != null) {
      final int w = int.parse(mm.group(1)!);
      final int n = int.parse(mm.group(2)!);
      final int d = int.parse(mm.group(3)!);
      final int sign = w < 0 ? -1 : 1;
      return _QfFrac.from(sign * (w.abs() * d + n), d);
    }

    final RegExp fracReg = RegExp(r'^([+-]?\d+)\s*/\s*(\d+)$');
    final Match? fm = fracReg.firstMatch(s);
    if (fm != null) {
      return _QfFrac.from(int.parse(fm.group(1)!), int.parse(fm.group(2)!));
    }

    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0].isEmpty ? '0' : p[0]) * d + int.parse(p[1]);
      return _QfFrac.from(neg ? -n : n, d);
    }

    return _QfFrac.from(int.parse(s), 1);
  }

  _QfFrac operator +(_QfFrac o) =>
      _QfFrac.from(num * o.den + o.num * den, den * o.den);
  _QfFrac operator -(_QfFrac o) =>
      _QfFrac.from(num * o.den - o.num * den, den * o.den);
  _QfFrac operator *(_QfFrac o) => _QfFrac.from(num * o.num, den * o.den);
  _QfFrac operator /(_QfFrac o) {
    if (o.num == 0) throw const FormatException('Cannot divide by zero.');
    return _QfFrac.from(num * o.den, den * o.num);
  }

  _QfFrac operator -() => _QfFrac(-num, den);
  _QfFrac abs() => _QfFrac(num.abs(), den);

  bool get isZero => num == 0;
  bool get isInt => den == 1;
  bool get isNeg => num < 0;
  bool get isMixed => den != 1 && num.abs() > den;
  double get toDouble => num / den;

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

  /// Formats coefficient before a variable (omitting "1" so 1x -> x and -1x -> -x).
  String coeffBeforeVar({bool isFirst = true}) {
    if (num == 0) return '';
    final String sign = num < 0 ? (isFirst ? '-' : ' - ') : (isFirst ? '' : ' + ');
    final int an = num.abs();
    if (den == 1 && an == 1) return sign;
    if (den == 1) return '$sign$an';
    return '$sign\\frac{$an}{$den}';
  }
}

class QuadraticFactorisationLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<QuadFactorPreset> examPresets = [
    QuadFactorPreset(
      chipLabel: "Monic Trinomial: x² + 9x + 14",
      isEquation: false,
      shapeType: 0,
      var1: "x",
      coeffA: "1",
      signB: "+",
      coeffB: "9",
      signC: "+",
      coeffC: "14",
    ),
    QuadFactorPreset(
      chipLabel: "Negative Middle & Last: v² − 6v − 27",
      isEquation: false,
      shapeType: 0,
      var1: "v",
      coeffA: "1",
      signB: "-",
      coeffB: "6",
      signC: "-",
      coeffC: "27",
    ),
    QuadFactorPreset(
      chipLabel: "Perfect Square Trinomial: t² − 12t + 36",
      isEquation: false,
      shapeType: 0,
      var1: "t",
      coeffA: "1",
      signB: "-",
      coeffB: "12",
      signC: "+",
      coeffC: "36",
    ),
    QuadFactorPreset(
      chipLabel: "Non-Monic (a > 1): 4x² + 13x + 9",
      isEquation: false,
      shapeType: 0,
      var1: "x",
      coeffA: "4",
      signB: "+",
      coeffB: "13",
      signC: "+",
      coeffC: "9",
    ),
    QuadFactorPreset(
      chipLabel: "HCF First (Cubic): 16y³ + 16y² + 4y",
      isEquation: false,
      shapeType: 2,
      var1: "y",
      coeffA: "16",
      signB: "+",
      coeffB: "16",
      signC: "+",
      coeffC: "4",
    ),
    QuadFactorPreset(
      chipLabel: "Compound Variable: 12x²y² − 11xy − 1",
      isEquation: false,
      shapeType: 4,
      var1: "x",
      var2: "y",
      coeffA: "12",
      signB: "-",
      coeffB: "11",
      signC: "-",
      coeffC: "1",
    ),
    QuadFactorPreset(
      chipLabel: "Two-Variable: 3h² + 7hk + 2k²",
      isEquation: false,
      shapeType: 3,
      var1: "h",
      var2: "k",
      coeffA: "3",
      signB: "+",
      coeffB: "7",
      signC: "+",
      coeffC: "2",
    ),
    QuadFactorPreset(
      chipLabel: "Fractional Coeffs: r² − (1/2)r + 1/16",
      isEquation: false,
      shapeType: 0,
      var1: "r",
      coeffA: "1",
      signB: "-",
      coeffB: "1/2",
      signC: "+",
      coeffC: "1/16",
    ),
    QuadFactorPreset(
      chipLabel: "Solve Binomial (= 0): 3t² − 12t = 0",
      isEquation: true,
      shapeType: 1,
      var1: "t",
      coeffA: "3",
      signB: "-",
      coeffB: "12",
    ),
    QuadFactorPreset(
      chipLabel: "Solve Rearranged: u² + 15u = 34",
      isEquation: true,
      shapeType: 0,
      var1: "u",
      coeffA: "1",
      signB: "+",
      coeffB: "15",
      signC: "+",
      coeffC: "0",
      rhsConst: "34",
    ),
    QuadFactorPreset(
      chipLabel: "Solve Non-Monic: 2x² + 9x + 9 = 0",
      isEquation: true,
      shapeType: 0,
      var1: "x",
      coeffA: "2",
      signB: "+",
      coeffB: "9",
      signC: "+",
      coeffC: "9",
    ),
    QuadFactorPreset(
      chipLabel: "Solve Both Sides: 6t² = 25t + 9",
      isEquation: true,
      shapeType: 0,
      var1: "t",
      coeffA: "6",
      signB: "+",
      coeffB: "0",
      signC: "+",
      coeffC: "0",
      rhsVarCoeff: "25",
      rhsConst: "9",
    ),
    QuadFactorPreset(
      chipLabel: "Negative Leading Term: −3x² + 4x + 15 = 0",
      isEquation: true,
      shapeType: 0,
      var1: "x",
      coeffA: "-3",
      signB: "+",
      coeffB: "4",
      signC: "+",
      coeffC: "15",
    ),
  ];

  static int? _exactIntSqrt(int n) {
    if (n < 0) return null;
    final int r = math.sqrt(n).round();
    return r * r == n ? r : null;
  }

  static String _cleanDouble(double v, {int maxDec = 3}) {
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  /// Formats an integer term like 4x², -9v, +12xy, -1 cleanly.
  static String _intTermLaTeX(int c, String sym, {bool isFirst = true}) {
    if (c == 0) return '';
    final String sign = c < 0 ? (isFirst ? '-' : ' - ') : (isFirst ? '' : ' + ');
    final int ac = c.abs();
    if (sym.isEmpty) return '$sign$ac';
    if (ac == 1) return '$sign$sym';
    return '$sign$ac$sym';
  }

  /// Plain-text version of an integer term for CustomPainter labels (e.g. "4x²", "-9v").
  static String _intTermPlain(int c, String sym, {bool isFirst = true}) {
    if (c == 0) return '';
    final String sign = c < 0 ? (isFirst ? '−' : ' − ') : (isFirst ? '' : ' + ');
    final int ac = c.abs();
    if (sym.isEmpty) return '$sign$ac';
    if (ac == 1) return '$sign$sym';
    return '$sign$ac$sym';
  }

  /// Builds a clean LaTeX polynomial `a*s2 + b*s1 + c*s0` for rational coefficients.
  static String _ratPolyLaTeX(
      _QfFrac a,
      _QfFrac b,
      _QfFrac c,
      String s2,
      String s1,
      String s0,
      ) {
    final StringBuffer sb = StringBuffer();
    bool first = true;
    if (!a.isZero) {
      sb.write('${a.coeffBeforeVar(isFirst: first)}$s2');
      first = false;
    }
    if (!b.isZero) {
      sb.write('${b.coeffBeforeVar(isFirst: first)}$s1');
      first = false;
    }
    if (!c.isZero) {
      if (s0.isEmpty) {
        final String sign = c.isNeg ? (first ? '-' : ' - ') : (first ? '' : ' + ');
        sb.write('$sign${c.abs().toLaTeX()}');
      } else {
        sb.write('${c.coeffBeforeVar(isFirst: first)}$s0');
      }
      first = false;
    }
    return first ? '0' : sb.toString();
  }

  static String _intPolyLaTeX(
      int a,
      int b,
      int c,
      String s2,
      String s1,
      String s0,
      ) {
    final StringBuffer sb = StringBuffer();
    bool first = true;
    if (a != 0) {
      sb.write(_intTermLaTeX(a, s2, isFirst: first));
      first = false;
    }
    if (b != 0) {
      sb.write(_intTermLaTeX(b, s1, isFirst: first));
      first = false;
    }
    if (c != 0) {
      sb.write(_intTermLaTeX(c, s0, isFirst: first));
      first = false;
    }
    return first ? '0' : sb.toString();
  }

  static String _intPolyPlain(
      int a,
      int b,
      int c,
      String s2,
      String s1,
      String s0,
      ) {
    final StringBuffer sb = StringBuffer();
    bool first = true;
    if (a != 0) {
      sb.write(_intTermPlain(a, s2, isFirst: first));
      first = false;
    }
    if (b != 0) {
      sb.write(_intTermPlain(b, s1, isFirst: first));
      first = false;
    }
    if (c != 0) {
      sb.write(_intTermPlain(c, s0, isFirst: first));
      first = false;
    }
    return first ? '0' : sb.toString();
  }

  /// Builds a clean linear factor `(p·v1 + q·v2)` in LaTeX.
  static String _linearFactorLaTeX(int p, int q, String v1, String v2) {
    final String t1 = _intTermLaTeX(p, v1, isFirst: true);
    final String t2 = _intTermLaTeX(q, v2, isFirst: t1.isEmpty);
    return '$t1$t2';
  }

  static String _linearFactorPlain(int p, int q, String v1, String v2) {
    final String t1 = _intTermPlain(p, v1, isFirst: true);
    final String t2 = _intTermPlain(q, v2, isFirst: t1.isEmpty);
    return '$t1$t2';
  }

  /// Builds the systematic Factor-Pair Discovery Table in LaTeX (matching Textbook p. 109!).
  static String _buildFactorDiscoveryTable({
    required int productAc,
    required int targetSum,
    required int winU,
    required int winV,
    required String midSymLaTeX,
  }) {
    final int absP = productAc.abs();
    final List<({int f1, int f2, int sum, bool winner})> rows = [];
    final Set<String> seen = {};

    void addCandidate(int x, int y) {
      final int lo = math.min(x, y);
      final int hi = math.max(x, y);
      final String key = '$lo,$hi';
      if (!seen.add(key)) return;
      final bool isWin = (x + y == targetSum) && (x * y == productAc);
      rows.add((f1: x, f2: y, sum: x + y, winner: isWin));
    }

    // Collect divisor pairs of |P|
    final int lim = math.sqrt(absP).floor();
    final List<(int, int)> rawPairs = [];
    for (int d = 1; d <= lim; d++) {
      if (absP % d == 0) {
        rawPairs.add((d, absP ~/ d));
      }
    }

    for (final pair in rawPairs) {
      final int d1 = pair.$1;
      final int d2 = pair.$2;
      if (productAc > 0) {
        if (targetSum >= 0) {
          addCandidate(d1, d2);
        } else {
          addCandidate(-d1, -d2);
        }
      } else {
        // Opposite signs: add both sign orientations so student sees why the winning sign works!
        addCandidate(d1, -d2);
        if (d1 != d2) addCandidate(-d1, d2);
      }
    }

    // Ensure the exact winning pair is present even if absP is huge
    addCandidate(winU, winV);

    // Keep table compact & readable (max 8 rows, always keeping the winner!)
    List<({int f1, int f2, int sum, bool winner})> displayRows = rows;
    if (rows.length > 8) {
      final winRow = rows.firstWhere((r) => r.winner);
      final others = rows.where((r) => !r.winner).take(7).toList();
      displayRows = [...others, winRow];
    }

    final StringBuffer sb = StringBuffer();
    sb.write(
      '\\begin{array}{|c|c|c|c|} \\hline '
          '\\textbf{Factor Pair of } $productAc$midSymLaTeX^2 & \\textbf{Product} & \\textbf{Sum (Target: } $targetSum$midSymLaTeX\\textbf{)} & \\textbf{Match?} \\\\ \\hline ',
    );
    for (final r in displayRows) {
      final String f1S = _intTermLaTeX(r.f1, midSymLaTeX, isFirst: true);
      final String f2S = _intTermLaTeX(r.f2, midSymLaTeX, isFirst: true);
      final String sumEq =
          '$f1S ${_intTermLaTeX(r.f2, midSymLaTeX, isFirst: false)} = ${_intTermLaTeX(r.sum, midSymLaTeX, isFirst: true)}';
      if (r.winner) {
        sb.write(
          '\\mathbf{$f1S \\text{ and } $f2S} & \\mathbf{$productAc} & \\mathbf{$sumEq} & \\mathbf{\\checkmark\\text{ Yes!}} \\\\ \\hline ',
        );
      } else {
        sb.write(
          '$f1S \\text{ and } $f2S & $productAc & $sumEq & \\times \\\\ \\hline ',
        );
      }
    }
    sb.write('\\end{array}');
    return sb.toString();
  }

  /// Helper to solve one linear bracket `p·x + q = 0` with full step lines.
  static ({_QfFrac root, List<String> lines, String rootDisp}) _solveLinearBracket(
      int p,
      int q,
      String v,
      ) {
    final _QfFrac root = _QfFrac.from(-q, p);
    final String lhs = _linearFactorLaTeX(p, q, v, '');
    final String rootDisp = root.isInt
        ? root.toLaTeX()
        : (root.isMixed
        ? '${root.toLaTeX()} = ${root.toMixedLaTeX()}'
        : root.toLaTeX());

    final List<String> lines = ['$lhs = 0'];
    if (q != 0) {
      lines.add('${_intTermLaTeX(p, v, isFirst: true)} = ${-q}');
    }
    if (p != 1) {
      lines.add('$v = \\frac{${-q}}{$p} = \\mathbf{$rootDisp}');
    } else {
      lines.add('$v = \\mathbf{$rootDisp}');
    }
    return (root: root, lines: lines, rootDisp: rootDisp);
  }

  /// Helper to build an explicit LHS = RHS verification check for a root.
  static String _buildVerificationLine({
    required _QfFrac aOrig,
    required _QfFrac bOrig,
    required _QfFrac cOrig,
    required _QfFrac rhsVar,
    required _QfFrac rhsConst,
    required _QfFrac root,
    required String v,
    required bool hasRhs,
  }) {
    final _QfFrac lhsVal = (aOrig * root * root) + (bOrig * root) + cOrig;
    final _QfFrac rhsVal = (rhsVar * root) + rhsConst;
    final String rTex = root.toLaTeX();
    final String aStr = aOrig.toLaTeX();
    final String bStr = bOrig.isNeg ? '- ${bOrig.abs().toLaTeX()}' : '+ ${bOrig.toLaTeX()}';
    final String cStr = cOrig.isZero
        ? ''
        : (cOrig.isNeg ? ' - ${cOrig.abs().toLaTeX()}' : ' + ${cOrig.toLaTeX()}');
    final String lhsExpr =
        '$aStr($rTex)^2 ${bOrig.isZero ? '' : '$bStr($rTex)'}$cStr';
    if (!hasRhs) {
      return '\\text{When } $v = $rTex: \\quad \\text{LHS} = $lhsExpr = \\mathbf{${lhsVal.toLaTeX()}} = \\text{RHS} \\; \\checkmark';
    }
    return '\\text{When } $v = $rTex: \\quad \\text{LHS} = $lhsExpr = ${lhsVal.toLaTeX()}, \\quad \\text{RHS} = ${rhsVal.toLaTeX()} \\; (\\text{LHS} = \\text{RHS} \\; \\checkmark)';
  }

  // ===========================================================================
  // MASTER SOLVER
  // ===========================================================================
  static QuadFactorResult solve({
    required bool isEquation,
    required int shapeType,
    required String var1Raw,
    String var2Raw = 'y',
    required String coeffARaw,
    String signB = '+',
    required String coeffBRaw,
    String signC = '+',
    String coeffCRaw = '0',
    String rhsVarCoeffRaw = '',
    String rhsConstRaw = '',
  }) {
    try {
      final String v1 = var1Raw.trim().isEmpty ? 'x' : var1Raw.trim()[0];
      final String v2 = var2Raw.trim().isEmpty ? 'y' : var2Raw.trim()[0];

      final _QfFrac aIn = _QfFrac.parse(coeffARaw, defaultIfEmpty: 1);
      if (aIn.isZero) {
        throw FormatException(
          'The coefficient of the highest power ($v1²) cannot be 0 in a quadratic!',
        );
      }

      _QfFrac parseSigned(String raw, String sign, {int emptyVal = 0}) {
        final String t = raw.trim();
        if (t.isEmpty) return _QfFrac(emptyVal, 1);
        final _QfFrac mag = _QfFrac.parse(t);
        if (t.startsWith('-') || t.startsWith('−') || t.startsWith('+')) {
          return mag;
        }
        return sign == '-' ? -mag : mag;
      }

      final _QfFrac bIn = parseSigned(coeffBRaw, signB, emptyVal: 0);
      final _QfFrac cIn =
      shapeType == 1 ? const _QfFrac(0, 1) : parseSigned(coeffCRaw, signC, emptyVal: 0);

      // Equation mode only applies cleanly to single-variable shapes (0, 1, 2)
      final bool eqMode = isEquation && (shapeType == 0 || shapeType == 1 || shapeType == 2);
      final _QfFrac rhsVar = eqMode && rhsVarCoeffRaw.trim().isNotEmpty
          ? _QfFrac.parse(rhsVarCoeffRaw)
          : const _QfFrac(0, 1);
      final _QfFrac rhsConst = eqMode && rhsConstRaw.trim().isNotEmpty
          ? _QfFrac.parse(rhsConstRaw)
          : const _QfFrac(0, 1);
      final bool hasNonZeroRhs = !rhsVar.isZero || !rhsConst.isZero;

      // Effective quadratic coefficients after moving RHS to LHS (if equation)
      final _QfFrac aEff = aIn;
      final _QfFrac bEff = bIn - rhsVar;
      final _QfFrac cEff = cIn - rhsConst;

      // Determine symbolic bases according to shapeType:
      // 0: s2 = v1², s1 = v1, s0 = ''
      // 1: s2 = v1², s1 = v1, s0 = '' (binomial, c == 0)
      // 2: cubic v1³ + v1² + v1 -> extract v1 first!
      // 3: two-variable homogeneous v1², v1v2, v2²
      // 4: compound product (v1v2)², v1v2, ''
      final bool isCubic = shapeType == 2;
      final String leadSymLaTeX = shapeType == 4 ? '$v1$v2' : v1;
      final String tailSymLaTeX = shapeType == 3 ? v2 : '';
      final String s2LaTeX = shapeType == 4 ? '${v1}^2${v2}^2' : '${v1}^2';
      final String s1LaTeX = (shapeType == 3 || shapeType == 4) ? '$v1$v2' : v1;
      final String s0LaTeX = shapeType == 3 ? '${v2}^2' : '';

      final String leadSymPlain = shapeType == 4 ? '$v1$v2' : v1;
      final String tailSymPlain = shapeType == 3 ? v2 : '';
      final String s2Plain = shapeType == 4 ? '$v1²$v2²' : '$v1²';
      final String s1Plain = (shapeType == 3 || shapeType == 4) ? '$v1$v2' : v1;
      final String s0Plain = shapeType == 3 ? '$v2²' : '';

      // Original printed expression / equation
      final String origLhsLaTeX = isCubic
          ? _ratPolyLaTeX(aIn, bIn, cIn, '${v1}^3', '${v1}^2', v1)
          : _ratPolyLaTeX(aIn, bIn, cIn, s2LaTeX, s1LaTeX, s0LaTeX);

      String origRhsLaTeX = '0';
      if (hasNonZeroRhs) {
        origRhsLaTeX = _ratPolyLaTeX(
          const _QfFrac(0, 1),
          rhsVar,
          rhsConst,
          '',
          v1,
          '',
        );
      }
      final String origFullLaTeX =
      eqMode ? '$origLhsLaTeX = $origRhsLaTeX' : origLhsLaTeX;

      final List<Ss1QuadFactorStep> steps = [];
      final List<String> workings = [
        '\\textbf{${eqMode ? 'Solve by Factorisation:' : 'Factorise Completely:'}} \\quad $origFullLaTeX',
        '',
      ];
      int stepNo = 1;

      // -----------------------------------------------------------------------
      // STEP 1 (IF EQUATION HAS NON-ZERO RHS): REARRANGE TO STANDARD FORM = 0
      // -----------------------------------------------------------------------
      if (eqMode && hasNonZeroRhs) {
        final String stdLhs = isCubic
            ? _ratPolyLaTeX(aEff, bEff, cEff, '${v1}^3', '${v1}^2', v1)
            : _ratPolyLaTeX(aEff, bEff, cEff, s2LaTeX, s1LaTeX, s0LaTeX);
        steps.add(
          Ss1QuadFactorStep(
            title: 'Step $stepNo: Rearrange Into Standard Quadratic Form (\$= 0\$)',
            description:
            '• **Golden Rule for Solving Quadratics:** Before you can factorise and use the Zero Product Rule, the Right-Hand Side (RHS) **MUST equal 0**!\n'
                '• Move **\$$origRhsLaTeX\$** across from the RHS to the LHS — remember that every term **flips its sign** when it crosses the equals sign (\$+\$ becomes \$-\$, and \$-\$ becomes \$+\$).',
            mathLinesLaTeX: [
              origFullLaTeX,
              '$stdLhs = 0',
            ],
          ),
        );
        workings.addAll([
          '\\textbf{Step $stepNo: Rearrange so RHS = 0}',
          '$stdLhs = 0',
          '',
        ]);
        stepNo++;
      }

      // -----------------------------------------------------------------------
      // SPECIAL FAST PATH: BINOMIAL `a·v² + b·v` (cEff == 0 and not cubic)
      // -----------------------------------------------------------------------
      if (!isCubic && cEff.isZero) {
        final int lcmDen = _QfFrac.lcm(aEff.den, bEff.den);
        final int ai = (aEff * _QfFrac(lcmDen, 1)).num;
        final int bi = (bEff * _QfFrac(lcmDen, 1)).num;
        final int g = _QfFrac.gcd(ai, bi);
        final int signOut = ai < 0 ? -1 : 1;
        final int outerNum = signOut * g;
        final int p = ai ~/ outerNum;
        final int q = bi ~/ outerNum;

        final String outerFactorLaTeX = lcmDen == 1
            ? _intTermLaTeX(outerNum, leadSymLaTeX, isFirst: true)
            : '${outerNum < 0 ? '-' : ''}\\frac{${outerNum.abs()}}{$lcmDen}$leadSymLaTeX';
        final String innerBracketLaTeX =
        _linearFactorLaTeX(p, q, leadSymLaTeX, tailSymLaTeX);
        final String factoredLaTeX = '$outerFactorLaTeX($innerBracketLaTeX)';

        steps.add(
          Ss1QuadFactorStep(
            title: 'Step $stepNo: Pull Out the Highest Common Factor (HCF)',
            description:
            '• **Spot the Pattern!** There are only **two terms** (no constant term \$c\$ at the end), and **BOTH** terms contain the letter **\$$leadSymLaTeX\$**!\n'
                '• Find the Highest Common Factor (HCF) of both terms: **\$$outerFactorLaTeX\$**.\n'
                '• Pull **\$$outerFactorLaTeX\$** outside a bracket and divide each term by \$$outerFactorLaTeX\$ to see what stays inside: **\$($innerBracketLaTeX)\$**!',
            mathLinesLaTeX: [
              eqMode
                  ? '${_ratPolyLaTeX(aEff, bEff, cEff, s2LaTeX, s1LaTeX, s0LaTeX)} = 0'
                  : _ratPolyLaTeX(aEff, bEff, cEff, s2LaTeX, s1LaTeX, s0LaTeX),
              eqMode ? '\\mathbf{$factoredLaTeX = 0}' : '\\mathbf{$factoredLaTeX}',
            ],
          ),
        );
        workings.addAll([
          '\\textbf{Step $stepNo: Factor Out Common Term } $outerFactorLaTeX',
          eqMode ? '$factoredLaTeX = 0' : '\\therefore \\; \\mathbf{$factoredLaTeX}',
        ]);
        stepNo++;

        final Map<String, String> ansMap = {
          'Factored Form': '\\mathbf{$factoredLaTeX}',
        };

        if (eqMode) {
          final solved = _solveLinearBracket(p, q, v1);
          final String check0 = _buildVerificationLine(
            aOrig: aIn,
            bOrig: bIn,
            cOrig: cIn,
            rhsVar: rhsVar,
            rhsConst: rhsConst,
            root: const _QfFrac(0, 1),
            v: v1,
            hasRhs: hasNonZeroRhs,
          );
          final String checkR = _buildVerificationLine(
            aOrig: aIn,
            bOrig: bIn,
            cOrig: cIn,
            rhsVar: rhsVar,
            rhsConst: rhsConst,
            root: solved.root,
            v: v1,
            hasRhs: hasNonZeroRhs,
          );
          steps.add(
            Ss1QuadFactorStep(
              title: 'Step $stepNo: Apply the Zero Product Property (\$A \\times B = 0\$)',
              description:
              '• **Zero Product Rule:** If two things multiply to give **0**, then at least one of them **MUST equal 0**!\n'
                  '• Set **EITHER** the outside factor \$$outerFactorLaTeX = 0\$ **OR** the bracket \$$innerBracketLaTeX = 0\$, and solve each simple linear equation.',
              mathLinesLaTeX: [
                '\\text{Either } $outerFactorLaTeX = 0 \\quad \\text{or} \\quad $innerBracketLaTeX = 0',
                '$v1 = 0 \\quad \\text{or} \\quad ${solved.lines.last}',
                '\\therefore \\; \\mathbf{$v1 = 0 \\text{ or } ${solved.rootDisp}}',
              ],
            ),
          );
          stepNo++;
          steps.add(
            Ss1QuadFactorStep(
              title: 'Step $stepNo: Double-Check Both Roots (LHS = RHS Verification)',
              description:
              '• Plug each root back into the original equation to confirm **100%** that both sides match!',
              mathLinesLaTeX: [check0, checkR],
            ),
          );
          workings.addAll([
            '',
            '\\textbf{Step ${stepNo - 1}: Set Each Factor Equal to Zero}',
            '\\text{Either } $outerFactorLaTeX = 0 \\implies $v1 = 0',
            '\\text{Or } ${solved.lines.join(' \\implies ')}',
            '\\therefore \\; \\mathbf{$v1 = 0 \\text{ or } ${solved.rootDisp}}',
          ]);
          ansMap['Roots ($v1)'] = '\\mathbf{$v1 = 0 \\text{ or } ${solved.rootDisp}}';
        }

        final String summaryBox =
            '\\begin{array}{|l|c|} \\hline '
            '\\textbf{Common HCF Factor} & $outerFactorLaTeX \\\\ \\hline '
            '\\textbf{Factored Form} & \\mathbf{$factoredLaTeX} \\\\ \\hline '
            '${eqMode ? '\\textbf{Roots} & \\mathbf{$v1 = 0 \\text{ or } ${ansMap['Roots ($v1)']!.replaceAll('\\mathbf{', '').replaceAll('}', '')}} \\\\ \\hline ' : ''}'
            '\\end{array}';

        return QuadFactorResult(
          isEquation: eqMode,
          finalAnswersLaTeX: ansMap,
          workingsLaTeX: workings,
          steps: steps,
          canvasData: QuadFactorCanvasData(
            showDiamond: false,
            headerLaTeX: '\\text{Common-Factor Quadratic: } $origFullLaTeX',
            subHeaderLaTeX: '\\text{Factored Form: } \\mathbf{$factoredLaTeX}',
            card1Title: 'Common HCF',
            card1LaTeX: '\\mathbf{$outerFactorLaTeX}',
            card2Title: 'Inside Bracket',
            card2LaTeX: '($innerBracketLaTeX)',
            card3Title: eqMode ? 'Roots' : 'Factored Form',
            card3LaTeX: eqMode ? ansMap['Roots ($v1)']! : '\\mathbf{$factoredLaTeX}',
            fallbackBoxLaTeX: summaryBox,
            bottomSummaryLaTeX:
            '\\therefore \\; ${eqMode ? ansMap['Roots ($v1)']! : '\\mathbf{$factoredLaTeX}'}',
          ),
        );
      }

      // -----------------------------------------------------------------------
      // STEP 2: CLEAR DENOMINATORS / EXTRACT COMMON HCF (AND CUBIC VARIABLE!)
      // -----------------------------------------------------------------------
      final int lcmDen = _QfFrac.lcm(_QfFrac.lcm(aEff.den, bEff.den), cEff.den);
      int aInt = (aEff * _QfFrac(lcmDen, 1)).num;
      int bInt = (bEff * _QfFrac(lcmDen, 1)).num;
      int cInt = (cEff * _QfFrac(lcmDen, 1)).num;

      final int numHcf = _QfFrac.gcd(_QfFrac.gcd(aInt, bInt), cInt);
      final bool wasLeadNeg = aInt < 0;

      // Divide out numeric HCF and make leading integer A > 0
      final int factorDiv = wasLeadNeg ? -numHcf : numHcf;
      final int A = aInt ~/ factorDiv;
      final int B = bInt ~/ factorDiv;
      final int C = cInt ~/ factorDiv;

      // Build human-readable outer factor prefix (for expressions, or noting division in equations)
      final _QfFrac outerFrac = _QfFrac.from(factorDiv, lcmDen);
      final bool hasOuterNumeric = !(outerFrac.num == 1 && outerFrac.den == 1);
      final bool hasOuterAny = isCubic || hasOuterNumeric;

      String outerPrefixLaTeX = '';
      if (isCubic) {
        if (outerFrac.num == 1 && outerFrac.den == 1) {
          outerPrefixLaTeX = v1;
        } else if (outerFrac.num == -1 && outerFrac.den == 1) {
          outerPrefixLaTeX = '-$v1';
        } else {
          outerPrefixLaTeX = '${outerFrac.toLaTeX()}$v1';
        }
      } else if (hasOuterNumeric) {
        if (outerFrac.num == -1 && outerFrac.den == 1) {
          outerPrefixLaTeX = '-';
        } else {
          outerPrefixLaTeX = outerFrac.toLaTeX();
        }
      }

      final String reducedQuadLaTeX =
      _intPolyLaTeX(A, B, C, s2LaTeX, s1LaTeX, s0LaTeX);
      final String reducedQuadPlain =
      _intPolyPlain(A, B, C, s2Plain, s1Plain, s0Plain);

      if (hasOuterAny) {
        final List<String> hcfLines = [];
        final StringBuffer desc = StringBuffer();
        if (eqMode && !isCubic) {
          // In an equation = 0, dividing/multiplying both sides by a constant keeps the exact same roots!
          if (lcmDen > 1) {
            desc.write(
              '• **Clear Fractions First:** Multiply every single term on both sides by the LCD **\$$lcmDen\$** so all fractions disappear.\n',
            );
            hcfLines.add(
              '${_intPolyLaTeX(aInt, bInt, cInt, s2LaTeX, s1LaTeX, s0LaTeX)} = 0',
            );
          }
          if (wasLeadNeg) {
            desc.write(
              '• **Make the \$${s2LaTeX}\$-Term Positive:** Multiply every term by **\$-1\$** (flipping all signs) so the leading coefficient is positive — this makes factorising much easier!\n',
            );
          }
          if (numHcf > 1) {
            desc.write(
              '• **Shrink the Numbers (Divide by HCF = \$$numHcf\$):** Since \$$numHcf\$ divides into every term cleanly, divide both sides by \$$numHcf\$!',
            );
          }
          hcfLines.add('$reducedQuadLaTeX = 0');
          steps.add(
            Ss1QuadFactorStep(
              title: 'Step $stepNo: Simplify the Equation Before Factorising',
              description: desc.toString().trim(),
              mathLinesLaTeX: hcfLines,
            ),
          );
          workings.addAll([
            '\\textbf{Step $stepNo: Simplify Equation (Clear Fractions / Divide by HCF)}',
            '$reducedQuadLaTeX = 0',
            '',
          ]);
        } else {
          // Expression mode (or cubic equation where variable factor v1 MUST stay!)
          if (isCubic) {
            desc.write(
              '• **Spot the Common Factor First!** Notice this starts with \$${v1}^3\$ — it is not a plain quadratic yet! Every term shares **\$$outerPrefixLaTeX\$**.\n'
                  '• Pull **\$$outerPrefixLaTeX\$** outside a bracket so the inside becomes a clean quadratic expression: **\$$reducedQuadLaTeX\$**!',
            );
          } else if (lcmDen > 1) {
            desc.write(
              '• **Clear Fractions Using the LCD (\$$lcmDen\$):** Factor **\$${outerFrac.toLaTeX()}\$** outside a bracket so all numbers inside are clean whole integers!',
            );
          } else if (wasLeadNeg) {
            desc.write(
              '• **Pull Out the Common Factor (\$$outerPrefixLaTeX\$):** Factoring out **\$$outerPrefixLaTeX\$** makes the leading term inside the bracket positive (**\$$reducedQuadLaTeX\$**)!',
            );
          } else {
            desc.write(
              '• **Always Check for an HCF First!** Every term is divisible by **\$$numHcf\$**. Pulling \$$numHcf\$ outside shrinks the numbers inside to **\$$reducedQuadLaTeX\$**!',
            );
          }
          hcfLines.add(
            '$outerPrefixLaTeX($reducedQuadLaTeX)${eqMode ? ' = 0' : ''}',
          );
          steps.add(
            Ss1QuadFactorStep(
              title: 'Step $stepNo: Pull Out the Common Factor (\$$outerPrefixLaTeX\$) First',
              description: desc.toString().trim(),
              mathLinesLaTeX: hcfLines,
            ),
          );
          workings.addAll([
            '\\textbf{Step $stepNo: Pull Out Common Factor } $outerPrefixLaTeX',
            '$outerPrefixLaTeX($reducedQuadLaTeX)${eqMode ? ' = 0' : ''}',
            '',
          ]);
        }
        stepNo++;
      }

      // -----------------------------------------------------------------------
      // STEP 3: MULTIPLY FIRST & LAST TERMS (a × c) & CHECK DISCRIMINANT
      // -----------------------------------------------------------------------
      final int prodAc = A * C;
      final int disc = (B * B) - (4 * A * C);
      final int? discSqrt = _exactIntSqrt(disc);

      // Guardrail: If discriminant is NOT a perfect square
      if (discSqrt == null) {
        if (!eqMode) {
          throw FormatException(
            'This expression ($reducedQuadPlain) cannot be factorised using exact whole numbers because its discriminant Δ = $B² − 4($A)($C) = $disc is ${disc < 0 ? 'negative' : 'not a perfect square'}.',
          );
        }
        // In Equation Mode, seamlessly solve with Quadratic Formula (or report no real roots)
        if (disc < 0) {
          throw FormatException(
            'No real roots exist because the discriminant Δ = $B² − 4($A)($C) = $disc is negative (< 0).',
          );
        }
        final double r1 = (-B + math.sqrt(disc)) / (2 * A);
        final double r2 = (-B - math.sqrt(disc)) / (2 * A);
        final String r1Str = _cleanDouble(r1, maxDec: 3);
        final String r2Str = _cleanDouble(r2, maxDec: 3);
        final String qfAns =
            '$v1 = \\frac{${-B} \\pm \\sqrt{$disc}}{${2 * A}} \\approx $r1Str \\text{ or } $r2Str';
        steps.add(
          Ss1QuadFactorStep(
            title: 'Step $stepNo: Check Factorisability & Apply the Quadratic Formula',
            description:
            '• Checking \$b^2 - 4ac = ($B)^2 - 4($A)($C) = $disc\$. Because **\$$disc\$** is NOT a perfect square, no two rational numbers multiply to \$$prodAc\$ and add to \$$B\$.\n'
                '• So we apply the **Quadratic Formula** \$$v1 = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}\$ to find the exact roots!',
            mathLinesLaTeX: [
              'a = $A, \\quad b = $B, \\quad c = $C',
              'b^2 - 4ac = ($B)^2 - 4($A)($C) = $disc',
              '\\therefore \\; \\mathbf{$qfAns}',
            ],
          ),
        );
        return QuadFactorResult(
          isEquation: true,
          finalAnswersLaTeX: {
            'Discriminant (Δ)': '$disc \\; (\\text{Not a perfect square})',
            'Exact Roots': '\\mathbf{$v1 = \\frac{${-B} \\pm \\sqrt{$disc}}{${2 * A}}}',
            'Decimal Roots': '\\mathbf{$v1 \\approx $r1Str \\text{ or } $r2Str}',
          },
          workingsLaTeX: [
            ...workings,
            '\\Delta = ($B)^2 - 4($A)($C) = $disc',
            '\\therefore \\; \\mathbf{$qfAns}',
          ],
          steps: steps,
          canvasData: QuadFactorCanvasData(
            showDiamond: false,
            headerLaTeX: '\\text{Quadratic Formula Fallback: } $reducedQuadLaTeX = 0',
            subHeaderLaTeX: '\\Delta = $disc \\text{ is not a perfect square}',
            card1Title: 'a, b, c',
            card1LaTeX: '$A, \\; $B, \\; $C',
            card2Title: 'Δ = b² − 4ac',
            card2LaTeX: '$disc',
            card3Title: 'Roots',
            card3LaTeX: '$r1Str, \\; $r2Str',
            fallbackBoxLaTeX: qfAns,
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$qfAns}',
          ),
        );
      }

      // -----------------------------------------------------------------------
      // EXACT INTEGER FACTORISATION FOUND!
      // -----------------------------------------------------------------------
      int u = (B + discSqrt) ~/ 2;
      int v = (B - discSqrt) ~/ 2;
      // Order (u, v) so gcd(A, |u|) >= gcd(A, |v|) for the cleanest textbook grouping!
      if (_QfFrac.gcd(A, v.abs()) > _QfFrac.gcd(A, u.abs())) {
        final int tmp = u;
        u = v;
        v = tmp;
      }

      final String signDetectiveRule = prodAc > 0
          ? (B >= 0
          ? '• **Sign Detective Clue:** Because the product (**\$+$prodAc\$**) is **POSITIVE** and the sum (**\$+$B\$**) is **POSITIVE**, BOTH numbers must be **POSITIVE (+ and +)**!'
          : '• **Sign Detective Clue:** Because the product (**\$+$prodAc\$**) is **POSITIVE** and the sum (**\$$B\$**) is **NEGATIVE**, BOTH numbers must be **NEGATIVE (− and −)**! (Remember: negative × negative = positive!)')
          : '• **Sign Detective Clue:** Because the product (**\$$prodAc\$**) is **NEGATIVE**, the two numbers MUST have **OPPOSITE signs** (one **+** and one **−**), and the **bigger number** takes the sign of the middle term (**${B >= 0 ? '+' : '−'}**)!';

      final String prodTermLaTeX =
          '$prodAc${s1LaTeX.isEmpty ? '' : '$s1LaTeX^2'}';
      final String firstTermLaTeX = _intTermLaTeX(A, s2LaTeX, isFirst: true);
      final String lastTermLaTeX = _intTermLaTeX(C, s0LaTeX, isFirst: true);
      final String midTermLaTeX = _intTermLaTeX(B, s1LaTeX, isFirst: true);

      steps.add(
        Ss1QuadFactorStep(
          title: 'Step $stepNo: Find the Target Product (\$a \\times c\$) & Target Sum (\$b\$)',
          description:
          '• Compare **\$$reducedQuadLaTeX\$** with \$a$s2LaTeX + b$s1LaTeX + c$s0LaTeX\$: here **\$a = $A\$**, **\$b = $B\$**, and **\$c = $C\$**.\n'
              '• Multiply the first and last numbers: **\$a \\times c = ($A) \\times ($C) = $prodAc\$**.\n'
              '• **Our Mission:** Find TWO numbers that **multiply** to give **\$$prodAc\$** AND **add** to give the middle coefficient **\$$B\$**.\n'
              '$signDetectiveRule',
          mathLinesLaTeX: [
            'a = $A, \\quad b = $B, \\quad c = $C',
            '\\text{Product (first } \\times \\text{ last)} = ($firstTermLaTeX) \\times ($lastTermLaTeX) = \\mathbf{$prodAc${shapeType == 3 ? '${v1}^2${v2}^2' : (shapeType == 4 ? '${v1}^2${v2}^2' : '${v1}^2')}}',
            '\\text{Target Sum (middle term)} = \\mathbf{$midTermLaTeX}',
          ],
        ),
      );
      workings.addAll([
        '\\textbf{Step $stepNo: Identify } a = $A, \\; b = $B, \\; c = $C \\text{ and Compute } a \\times c = $prodAc',
        '\\text{Need two factors of } $prodAc \\text{ whose sum is } $B',
        '',
      ]);
      stepNo++;

      // -----------------------------------------------------------------------
      // STEP 4: SYSTEMATIC FACTOR-PAIR DISCOVERY TABLE
      // -----------------------------------------------------------------------
      final String discoveryTable = _buildFactorDiscoveryTable(
        productAc: prodAc,
        targetSum: B,
        winU: u,
        winV: v,
        midSymLaTeX: s1LaTeX,
      );
      final String uTermLaTeX = _intTermLaTeX(u, s1LaTeX, isFirst: true);
      final String vTermLaTeX = _intTermLaTeX(v, s1LaTeX, isFirst: true);

      steps.add(
        Ss1QuadFactorStep(
          title: 'Step $stepNo: Test Factor Pairs of \$$prodAc\$ to Discover the Winning Pair',
          description:
          '• Never guess blindly! List the factor pairs of **\$$prodAc\$** and check their sum until you hit **\$$B\$**.\n'
              '• **Winner Found!** **\$$uTermLaTeX\$** and **\$$vTermLaTeX\$** multiply to give **\$$prodAc\$** and add up to **\$$midTermLaTeX\$**!',
          mathLinesLaTeX: [
            discoveryTable,
            '\\text{Check: } ($u) \\times ($v) = $prodAc \\; \\checkmark \\quad \\text{and} \\quad ($u) + ($v) = $B \\; \\checkmark',
          ],
        ),
      );
      workings.addAll([
        '\\textbf{Step $stepNo: Winning Factor Pair}',
        '\\text{Factors: } $uTermLaTeX \\text{ and } $vTermLaTeX \\quad (\\text{Product} = $prodAc, \\; \\text{Sum} = $B)',
        '',
      ]);
      stepNo++;

      // -----------------------------------------------------------------------
      // STEP 5: SPLIT THE MIDDLE TERM INTO 4 TERMS
      // -----------------------------------------------------------------------
      final String fourTermsLaTeX =
          '$firstTermLaTeX${_intTermLaTeX(u, s1LaTeX, isFirst: false)}${_intTermLaTeX(v, s1LaTeX, isFirst: false)}${_intTermLaTeX(C, s0LaTeX, isFirst: false)}';
      final String fourTermsPlain =
          '${_intTermPlain(A, s2Plain, isFirst: true)}${_intTermPlain(u, s1Plain, isFirst: false)}${_intTermPlain(v, s1Plain, isFirst: false)}${_intTermPlain(C, s0Plain, isFirst: false)}';

      steps.add(
        Ss1QuadFactorStep(
          title: 'Step $stepNo: Split the Middle Term (\$$midTermLaTeX\$) Into Two Terms',
          description:
          '• Replace the single middle term **\$$midTermLaTeX\$** with **\$$uTermLaTeX${_intTermLaTeX(v, s1LaTeX, isFirst: false)}\$**.\n'
              '• Notice we haven\'t changed the expression\'s value at all — we just turned 3 terms into **4 terms** so we can group them in pairs!',
          mathLinesLaTeX: [
            reducedQuadLaTeX,
            '= $fourTermsLaTeX',
          ],
        ),
      );
      workings.addAll([
        '\\textbf{Step $stepNo: Split the Middle Term}',
        '$reducedQuadLaTeX = $fourTermsLaTeX',
        '',
      ]);
      stepNo++;

      // -----------------------------------------------------------------------
      // STEP 6: GROUP IN PAIRS & FACTOR OUT EACH PAIR'S HCF
      // -----------------------------------------------------------------------
      final int g1 = _QfFrac.gcd(A, u.abs());
      final int p = A ~/ g1;
      final int q = u ~/ g1;
      final int g2 = v ~/ p; // Guaranteed exact integer!

      final String group1Inner =
          '$firstTermLaTeX${_intTermLaTeX(u, s1LaTeX, isFirst: false)}';
      final String group2Inner =
          '${_intTermLaTeX(v, s1LaTeX, isFirst: true)}${_intTermLaTeX(C, s0LaTeX, isFirst: false)}';

      final String hcf1LaTeX = _intTermLaTeX(g1, leadSymLaTeX, isFirst: true);
      final String hcf2LaTeX =
      _intTermLaTeX(g2, tailSymLaTeX, isFirst: false); // includes leading + or -
      final String hcf2Standalone =
      _intTermLaTeX(g2, tailSymLaTeX, isFirst: true);
      final String commonBracketLaTeX =
      _linearFactorLaTeX(p, q, leadSymLaTeX, tailSymLaTeX);
      final String outerBracketLaTeX =
      _linearFactorLaTeX(g1, g2, leadSymLaTeX, tailSymLaTeX);

      final String groupedPairsLaTeX = '($group1Inner) + ($group2Inner)';
      final String factoredPairsLaTeX =
          '$hcf1LaTeX($commonBracketLaTeX)$hcf2LaTeX($commonBracketLaTeX)';

      final String negSignWatchOut = g2 < 0
          ? '\n• **Watch Out (Sign Trap!):** Because the 3rd term is **negative**, pulling out **\$$hcf2Standalone\$** flips the sign of the last term inside the second bracket so it matches **\$($commonBracketLaTeX)\$**! (Check: \$($hcf2Standalone) \\times (${_intTermLaTeX(q, tailSymLaTeX, isFirst: true)}) = ${_intTermLaTeX(C, s0LaTeX, isFirst: true)}\$ ✓)'
          : '';

      steps.add(
        Ss1QuadFactorStep(
          title: 'Step $stepNo: Group Into Two Pairs & Pull Out Each Pair\'s HCF',
          description:
          '• Put the first two terms in Pair 1 and the last two terms in Pair 2.\n'
              '  1. **Pair 1 (\$($group1Inner)\$):** The HCF is **\$$hcf1LaTeX\$**, leaving **\$($commonBracketLaTeX)\$** inside.\n'
              '  2. **Pair 2 (\$($group2Inner)\$):** The HCF is **\$$hcf2Standalone\$**, leaving the **EXACT SAME bracket** **\$($commonBracketLaTeX)\$** inside!$negSignWatchOut',
          mathLinesLaTeX: [
            '= $groupedPairsLaTeX',
            '= $factoredPairsLaTeX',
          ],
        ),
      );
      workings.addAll([
        '\\textbf{Step $stepNo: Group in Pairs \\& Factor Each Pair}',
        '= $groupedPairsLaTeX',
        '= $factoredPairsLaTeX',
        '',
      ]);
      stepNo++;

      // -----------------------------------------------------------------------
      // STEP 7: PULL OUT THE MATCHING COMMON BRACKET
      // -----------------------------------------------------------------------
      final bool isPerfectSquareBracket = (p == g1 && q == g2);
      final String coreFactoredLaTeX = isPerfectSquareBracket
          ? '($commonBracketLaTeX)($outerBracketLaTeX) = ($commonBracketLaTeX)^2'
          : '($commonBracketLaTeX)($outerBracketLaTeX)';
      final String coreShortLaTeX = isPerfectSquareBracket
          ? '($commonBracketLaTeX)^2'
          : '($commonBracketLaTeX)($outerBracketLaTeX)';

      final String finalFactoredLaTeX = (hasOuterAny && (!eqMode || isCubic))
          ? '$outerPrefixLaTeX$coreShortLaTeX'
          : coreShortLaTeX;

      final String coreFactoredPlain = isPerfectSquareBracket
          ? '(${_linearFactorPlain(p, q, leadSymPlain, tailSymPlain)})²'
          : '(${_linearFactorPlain(p, q, leadSymPlain, tailSymPlain)})(${_linearFactorPlain(g1, g2, leadSymPlain, tailSymPlain)})';

      steps.add(
        Ss1QuadFactorStep(
          title: 'Step $stepNo: Pull Out the Matching Common Bracket (\$($commonBracketLaTeX)\$)',
          description:
          '• **Success Check:** Notice that **\$($commonBracketLaTeX)\$** appears in BOTH halves! Whenever both brackets match identically, you know your factorisation is **100% right**!\n'
              '• Write the shared bracket **\$($commonBracketLaTeX)\$** once, and gather the two outside pieces (**\$$hcf1LaTeX\$** and **\$$hcf2LaTeX\$**) into the second bracket **\$($outerBracketLaTeX)\$**.'
              '${(hasOuterAny && (!eqMode || isCubic)) ? '\n• Don\'t forget to re-attach the common factor **\$$outerPrefixLaTeX\$** we pulled out earlier!' : ''}',
          mathLinesLaTeX: [
            '= $factoredPairsLaTeX',
            '= $coreFactoredLaTeX',
            if (hasOuterAny && (!eqMode || isCubic))
              '\\therefore \\; \\mathbf{$finalFactoredLaTeX}'
            else
              '\\therefore \\; \\mathbf{$finalFactoredLaTeX}',
          ],
        ),
      );
      workings.addAll([
        '\\textbf{Step $stepNo: Factor Out the Common Bracket}',
        '\\therefore \\; \\mathbf{$finalFactoredLaTeX}${eqMode ? ' = 0' : ''}',
      ]);
      stepNo++;

      final Map<String, String> finalAnswers = {
        'Factored Form': '\\mathbf{$finalFactoredLaTeX}',
      };

      // -----------------------------------------------------------------------
      // STEP 8 & 9 (EQUATION MODE ONLY): ZERO PRODUCT PROPERTY + CHECK
      // -----------------------------------------------------------------------
      String rootsSummaryLaTeX = '\\mathbf{$finalFactoredLaTeX}';
      if (eqMode) {
        final s1 = _solveLinearBracket(p, q, v1);
        final s2 = _solveLinearBracket(g1, g2, v1);

        final List<String> zeroLines = [];
        if (isCubic) {
          zeroLines.add(
            '\\text{Either } $v1 = 0, \\quad $commonBracketLaTeX = 0, \\quad \\text{or} \\quad $outerBracketLaTeX = 0',
          );
          zeroLines.add(s1.lines.join(' \\implies '));
          if (!isPerfectSquareBracket) {
            zeroLines.add(s2.lines.join(' \\implies '));
          }
          rootsSummaryLaTeX = isPerfectSquareBracket
              ? '$v1 = 0 \\text{ or } ${s1.rootDisp} \\; (\\text{twice})'
              : '$v1 = 0, \\; ${s1.rootDisp}, \\text{ or } ${s2.rootDisp}';
        } else if (isPerfectSquareBracket) {
          zeroLines.add('$commonBracketLaTeX = 0 \\; (\\text{repeated factor})');
          zeroLines.addAll(s1.lines);
          rootsSummaryLaTeX = '$v1 = ${s1.rootDisp} \\; (\\text{twice})';
        } else {
          zeroLines.add(
            '\\text{Either } $commonBracketLaTeX = 0 \\quad \\text{or} \\quad $outerBracketLaTeX = 0',
          );
          zeroLines.add(
            '\\text{Bracket 1: } ${s1.lines.join(' \\implies ')}',
          );
          zeroLines.add(
            '\\text{Bracket 2: } ${s2.lines.join(' \\implies ')}',
          );
          rootsSummaryLaTeX = '$v1 = ${s1.rootDisp} \\text{ or } ${s2.rootDisp}';
        }
        zeroLines.add('\\therefore \\; \\mathbf{$rootsSummaryLaTeX}');

        steps.add(
          Ss1QuadFactorStep(
            title: 'Step $stepNo: Apply the Zero Product Property (\$A \\times B = 0\$)',
            description:
            '• **Why set each bracket to 0?** If two numbers multiply together to give **0**, then at least one of them **MUST be 0**!\n'
                '• Set each bracket equal to **0** and solve the resulting simple linear equation(s) using the **Balance Scale Rule**.',
            mathLinesLaTeX: zeroLines,
          ),
        );
        workings.addAll([
          '',
          '\\textbf{Step $stepNo: Solve Each Factor Equal to Zero}',
          ...zeroLines,
        ]);
        stepNo++;

        // Verification Check (for non-cubic quadratics)
        if (!isCubic) {
          final String chk1 = _buildVerificationLine(
            aOrig: aIn,
            bOrig: bIn,
            cOrig: cIn,
            rhsVar: rhsVar,
            rhsConst: rhsConst,
            root: s1.root,
            v: v1,
            hasRhs: hasNonZeroRhs,
          );
          final String chk2 = _buildVerificationLine(
            aOrig: aIn,
            bOrig: bIn,
            cOrig: cIn,
            rhsVar: rhsVar,
            rhsConst: rhsConst,
            root: s2.root,
            v: v1,
            hasRhs: hasNonZeroRhs,
          );
          steps.add(
            Ss1QuadFactorStep(
              title: 'Step $stepNo: Verify Your Roots in the Original Equation (LHS = RHS Check)',
              description:
              '• **Smart Exam Habit:** Substitute ${isPerfectSquareBracket ? 'your root' : 'BOTH roots'} back into the **original equation** \$$origFullLaTeX\$ to confirm 100% that Left-Hand Side equals Right-Hand Side!',
              mathLinesLaTeX: isPerfectSquareBracket ? [chk1] : [chk1, chk2],
            ),
          );
          workings.addAll([
            '',
            '\\textbf{Step $stepNo: Verification Check}',
            chk1,
            if (!isPerfectSquareBracket) chk2,
          ]);
        }

        finalAnswers['Roots ($v1)'] = '\\mathbf{$rootsSummaryLaTeX}';
      }

      return QuadFactorResult(
        isEquation: eqMode,
        finalAnswersLaTeX: finalAnswers,
        workingsLaTeX: workings,
        steps: steps,
        canvasData: QuadFactorCanvasData(
          showDiamond: true,
          originalExprPlain: reducedQuadPlain,
          productAcPlain: '$prodAc$s2Plain',
          targetSumPlain: 'Sum = ${_intTermPlain(B, s1Plain, isFirst: true)}',
          splitLeftPlain: _intTermPlain(u, s1Plain, isFirst: true),
          splitRightPlain: _intTermPlain(v, s1Plain, isFirst: true),
          firstTermPlain: _intTermPlain(A, s2Plain, isFirst: true),
          lastTermPlain: _intTermPlain(C, s0Plain, isFirst: true),
          fourTermLinePlain: fourTermsPlain,
          factoredLinePlain: coreFactoredPlain,
          headerLaTeX:
          '\\text{Splitting-Diamond Diagram: } $reducedQuadLaTeX',
          subHeaderLaTeX:
          '\\text{Product } ac = $prodAc \\quad | \\quad \\text{Sum } b = $B \\quad | \\quad \\text{Factors: } $u, \\; $v',
          card1Title: 'Product (a × c)',
          card1LaTeX: '\\mathbf{$prodAc}',
          card2Title: 'Winning Pair',
          card2LaTeX: '\\mathbf{$u \\text{ and } $v}',
          card3Title: eqMode ? 'Roots' : 'Factored Form',
          card3LaTeX: eqMode
              ? '\\mathbf{$rootsSummaryLaTeX}'
              : '\\mathbf{$finalFactoredLaTeX}',
          bottomSummaryLaTeX: eqMode
              ? '\\therefore \\; \\mathbf{$finalFactoredLaTeX = 0 \\implies $rootsSummaryLaTeX}'
              : '\\therefore \\; \\mathbf{$finalFactoredLaTeX}',
        ),
      );
    } catch (e) {
      return QuadFactorResult.error(
        isEquation: isEquation,
        message: e is FormatException
            ? e.message
            : 'Please check your quadratic coefficients and try again.',
      );
    }
  }
}