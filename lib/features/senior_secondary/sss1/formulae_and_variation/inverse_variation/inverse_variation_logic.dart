import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'inverse_variation_models.dart';

/// Exact Rational Number helper for inverse variation constants, fractions, and decimals
/// (e.g. 0.32, 1.5, 2 1/2) so every calculation stays exact with zero premature rounding.
class _InvFrac {
  final int num;
  final int den;

  const _InvFrac(this.num, [this.den = 1]);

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

  factory _InvFrac.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _InvFrac(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _InvFrac(sign * (an ~/ g), ad ~/ g);
  }

  factory _InvFrac.parse(String raw) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(',', '').trim();
    if (s.isEmpty) throw const FormatException('Please enter a valid number.');

    // Mixed fraction e.g. "2 1/2"
    final RegExp mixedReg = RegExp(r'^([+-]?\d+)\s+(\d+)\s*/\s*(\d+)$');
    final Match? mm = mixedReg.firstMatch(s);
    if (mm != null) {
      final int w = int.parse(mm.group(1)!);
      final int n = int.parse(mm.group(2)!);
      final int d = int.parse(mm.group(3)!);
      final int sign = w < 0 ? -1 : 1;
      return _InvFrac.from(sign * (w.abs() * d + n), d);
    }

    // Simple fraction e.g. "5/2"
    final RegExp fracReg = RegExp(r'^([+-]?\d+)\s*/\s*(\d+)$');
    final Match? fm = fracReg.firstMatch(s);
    if (fm != null) {
      return _InvFrac.from(int.parse(fm.group(1)!), int.parse(fm.group(2)!));
    }

    // Decimal e.g. "0.32" or "1.5"
    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0].isEmpty ? '0' : p[0]) * d + int.parse(p[1]);
      return _InvFrac.from(neg ? -n : n, d);
    }

    return _InvFrac.from(int.parse(s), 1);
  }

  _InvFrac operator *(_InvFrac o) => _InvFrac.from(num * o.num, den * o.den);
  _InvFrac operator /(_InvFrac o) {
    if (o.num == 0) throw const FormatException('Cannot divide by zero.');
    return _InvFrac.from(num * o.den, den * o.num);
  }

  double get toDouble => num / den;
  bool get isInt => den == 1;
  bool get isNeg => num < 0;
  bool get isMixed => den != 1 && num.abs() > den;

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

  /// Reciprocal as LaTeX (used to show "Keep, Change, Flip" clearly).
  String reciprocalLaTeX() {
    if (num == 0) throw const FormatException('Zero has no reciprocal.');
    final String sign = num < 0 ? '-' : '';
    final int an = num.abs();
    if (an == 1) return '$sign$den';
    return '$sign\\frac{$den}{$an}';
  }

  /// Shows the exact step-by-step conversion from mixed number to improper fraction.
  String mixedToImproperStepsLaTeX() {
    if (!isMixed) return toLaTeX();
    final String sign = num < 0 ? '-' : '';
    final int an = num.abs();
    final int w = an ~/ den;
    final int r = an % den;
    final int prod = w * den;
    return '$sign$w\\frac{$r}{$den} = $sign\\frac{($w \\times $den) + $r}{$den} = $sign\\frac{$prod + $r}{$den} = $sign\\frac{$an}{$den}';
  }
}

class InverseVariationLogic {
  // ===========================================================================
  // CURATED PRACTICE & WAEC/JAMB PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<InverseVarPreset> examPresets = [
    InverseVarPreset(
      chipLabel: "Simple Inverse: v ∝ 1/w (v=120 when w=6, find v when w=9)",
      mode: 0,
      varY: "v",
      varX: "w",
      powerKey: "1",
      y1: "120",
      x1: "6",
      queryX: "9",
    ),
    InverseVarPreset(
      chipLabel: "Electrical Resistance: R ∝ 1/d² (R=0.32, d=1.5; find d@R=18)",
      mode: 0,
      varY: "R",
      varX: "d",
      powerKey: "2",
      y1: "0.32",
      x1: "1.5",
      queryY: "18",
    ),
    InverseVarPreset(
      chipLabel: "WAEC Inverse: P ∝ 1/Q (P=5 when Q=4, find Q when P=25)",
      mode: 0,
      varY: "P",
      varX: "Q",
      powerKey: "1",
      y1: "5",
      x1: "4",
      queryY: "25",
    ),
    InverseVarPreset(
      chipLabel: "Inverse Square: t ∝ 1/S² (t=9, S=10; find t@S=6 & S@t=4)",
      mode: 0,
      varY: "t",
      varX: "S",
      powerKey: "2",
      y1: "9",
      x1: "10",
      queryX: "6",
      queryY: "4",
    ),
    InverseVarPreset(
      chipLabel: "Mixed Fraction Query: T ∝ 1/S (T=2, S=60; find T@90 & S@2 1/2)",
      mode: 0,
      varY: "T",
      varX: "S",
      powerKey: "1",
      y1: "2",
      x1: "60",
      queryX: "90",
      queryY: "2 1/2",
    ),
    InverseVarPreset(
      chipLabel: "Projector Illumination: I ∝ 1/d² (I=2.5, d=20; find d@I=62.5)",
      mode: 0,
      varY: "I",
      varX: "d",
      powerKey: "2",
      y1: "2.5",
      x1: "20",
      queryY: "62.5",
    ),
    InverseVarPreset(
      chipLabel: "Inverse Square Root: y ∝ 1/√x (y=5, x=16; find y@100 & x@60)",
      mode: 0,
      varY: "y",
      varX: "x",
      powerKey: "1/2",
      y1: "5",
      x1: "16",
      queryX: "100",
      queryY: "60",
    ),
    InverseVarPreset(
      chipLabel: "Paper Reams & Cost: N ∝ 1/C (50 reams @ ₦45; find N@35 & C@700)",
      mode: 0,
      varY: "N",
      varX: "C",
      powerKey: "1",
      y1: "50",
      x1: "45",
      queryX: "35",
      queryY: "700",
    ),
    InverseVarPreset(
      chipLabel: "Ratio Change Exam: y ∝ 1/x², x increases in ratio 4 : 3",
      mode: 1,
      varY: "y",
      varX: "x",
      powerKey: "2",
      y1: "4",
      x1: "3",
    ),
    InverseVarPreset(
      chipLabel: "Ratio Change (Simple): y ∝ 1/x, x changes in ratio 5 : 2",
      mode: 1,
      varY: "y",
      varX: "x",
      powerKey: "1",
      y1: "5",
      x1: "2",
    ),
  ];

  static String _cleanDouble(double v, {int maxDec = 4}) {
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static int? _exactIntRoot(int n, int q) {
    if (n < 0 && q.isEven) return null;
    if (n == 0) return 0;
    final int an = n.abs();
    final int approx = math.pow(an, 1.0 / q).round();
    for (int c = math.max(1, approx - 2); c <= approx + 2; c++) {
      int p = 1;
      for (int i = 0; i < q; i++) {
        p *= c;
      }
      if (p == an) return n < 0 ? -c : c;
    }
    return null;
  }

  static ({double expDouble, String xExprLaTeX, String xNamePlain}) _powerMeta(
      String varX,
      String powerKey,
      ) {
    switch (powerKey) {
      case '2':
        return (
        expDouble: 2.0,
        xExprLaTeX: '${varX}^2',
        xNamePlain: 'square of $varX',
        );
      case '3':
        return (
        expDouble: 3.0,
        xExprLaTeX: '${varX}^3',
        xNamePlain: 'cube of $varX',
        );
      case '1/2':
        return (
        expDouble: 0.5,
        xExprLaTeX: '\\sqrt{$varX}',
        xNamePlain: 'square root of $varX',
        );
      default:
        return (expDouble: 1.0, xExprLaTeX: varX, xNamePlain: varX);
    }
  }

  static String _subPowerExprLaTeX(String valLaTeX, String powerKey) {
    switch (powerKey) {
      case '2':
        return '($valLaTeX)^2';
      case '3':
        return '($valLaTeX)^3';
      case '1/2':
        return '\\sqrt{$valLaTeX}';
      default:
        return valLaTeX;
    }
  }

  static _InvFrac? _evalPowerExact(_InvFrac x, String powerKey) {
    if (powerKey == '1') return x;
    if (powerKey == '2') return x * x;
    if (powerKey == '3') return x * x * x;
    if (powerKey == '1/2') {
      final int? rn = _exactIntRoot(x.num, 2);
      final int? rd = _exactIntRoot(x.den, 2);
      if (rn != null && rd != null) return _InvFrac.from(rn, rd);
    }
    return null;
  }

  static ({String exactLaTeX, double decVal, bool isExact}) _invertPower(
      _InvFrac val,
      String powerKey,
      ) {
    if (powerKey == '1') {
      return (
      exactLaTeX: val.toMixedLaTeX(),
      decVal: val.toDouble,
      isExact: true,
      );
    }
    if (powerKey == '1/2') {
      final _InvFrac sq = val * val;
      return (
      exactLaTeX: sq.toMixedLaTeX(),
      decVal: sq.toDouble,
      isExact: true,
      );
    }
    final int q = powerKey == '2' ? 2 : 3;
    if (val.num < 0 && q.isEven) {
      throw const FormatException(
        'Cannot take a real square root of a negative value.',
      );
    }
    final int? rn = _exactIntRoot(val.num, q);
    final int? rd = _exactIntRoot(val.den, q);
    if (rn != null && rd != null) {
      final _InvFrac r = _InvFrac.from(rn, rd);
      return (
      exactLaTeX: r.toMixedLaTeX(),
      decVal: r.toDouble,
      isExact: true,
      );
    }
    final double approx = math.pow(val.toDouble.abs(), 1.0 / q).toDouble();
    final double signed = val.isNeg ? -approx : approx;
    return (
    exactLaTeX: _cleanDouble(signed, maxDec: 3),
    decVal: signed,
    isExact: false,
    );
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static InverseVarResult solve({
    required int mode,
    required String varYRaw,
    required String varXRaw,
    required String powerKey,
    required String y1Raw,
    required String x1Raw,
    String queryXRaw = '',
    String queryYRaw = '',
  }) {
    try {
      final String vY = varYRaw.trim().isEmpty ? 'y' : varYRaw.trim()[0];
      final String vX = varXRaw.trim().isEmpty ? 'x' : varXRaw.trim()[0];

      if (mode == 1) {
        return _solveRatioChange(vY, vX, powerKey, y1Raw, x1Raw);
      }
      return _solveStandardInverse(
        vY,
        vX,
        powerKey,
        y1Raw,
        x1Raw,
        queryXRaw,
        queryYRaw,
      );
    } catch (e) {
      return InverseVarResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your inverse variation inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: STANDARD & POWER INVERSE VARIATION (y = k / x^p)
  // ===========================================================================
  static InverseVarResult _solveStandardInverse(
      String vY,
      String vX,
      String powerKey,
      String y1Raw,
      String x1Raw,
      String queryXRaw,
      String queryYRaw,
      ) {
    final _InvFrac y1 = _InvFrac.parse(y1Raw);
    final _InvFrac x1 = _InvFrac.parse(x1Raw);
    if (x1.toDouble <= 0 || y1.toDouble == 0) {
      throw FormatException('Please enter non-zero values (with $vX > 0).');
    }

    final meta = _powerMeta(vX, powerKey);
    final _InvFrac? x1PowExact = _evalPowerExact(x1, powerKey);
    final double x1PowDouble =
    math.pow(x1.toDouble, meta.expDouble).toDouble();

    // k = y1 * x1^p
    final _InvFrac kExact = x1PowExact != null
        ? (y1 * x1PowExact)
        : _InvFrac.parse(_cleanDouble(y1.toDouble * x1PowDouble, maxDec: 5));

    final bool prefersDec = y1Raw.contains('.') || x1Raw.contains('.');
    final String kDecStr = _cleanDouble(kExact.toDouble, maxDec: 4);
    final String kDisplay = prefersDec ? kDecStr : kExact.toLaTeX();

    final String propLaTeX = '$vY \\propto \\frac{1}{${meta.xExprLaTeX}}';
    final String genEqLaTeX = '$vY = \\frac{k}{${meta.xExprLaTeX}}';
    final String lawLaTeX = kExact.isInt || prefersDec
        ? '$vY = \\frac{$kDisplay}{${meta.xExprLaTeX}}'
        : '$vY = \\frac{${kExact.num}}{${kExact.den}${meta.xExprLaTeX}}';

    // Clean rearranged formula for x in terms of y (avoiding stacked fractions!)
    final String kOverYLaTeX = kExact.isInt || prefersDec
        ? '\\frac{$kDisplay}{$vY}'
        : '\\frac{${kExact.num}}{${kExact.den}$vY}';

    String rearrangedXLaTeX;
    if (powerKey == '1') {
      rearrangedXLaTeX = '$vX = $kOverYLaTeX';
    } else if (powerKey == '2') {
      rearrangedXLaTeX = '$vX = \\sqrt{$kOverYLaTeX}';
    } else if (powerKey == '3') {
      rearrangedXLaTeX = '$vX = \\sqrt[3]{$kOverYLaTeX}';
    } else {
      rearrangedXLaTeX = '$vX = \\left($kOverYLaTeX\\right)^2';
    }

    final String y1Disp = prefersDec ? _cleanDouble(y1.toDouble) : y1.toLaTeX();
    final String x1Disp = prefersDec ? _cleanDouble(x1.toDouble) : x1.toLaTeX();
    final String x1SubExpr = _subPowerExprLaTeX(x1Disp, powerKey);
    final String x1PowDisp = x1PowExact != null
        ? (prefersDec ? _cleanDouble(x1PowExact.toDouble) : x1PowExact.toLaTeX())
        : _cleanDouble(x1PowDouble, maxDec: 4);

    // Step 2: Substitute initial pair & clear denominator to isolate k
    final List<String> subAndClearLines = [
      genEqLaTeX,
      '$y1Disp = \\frac{k}{$x1SubExpr}',
      if (powerKey != '1') '$y1Disp = \\frac{k}{$x1PowDisp}',
    ];

    final List<String> solveKLines = [
      '$y1Disp \\times $x1PowDisp = \\frac{k}{$x1PowDisp} \\times $x1PowDisp',
      'k = $y1Disp \\times $x1PowDisp',
      'k = \\mathbf{$kDisplay}${!kExact.isInt && !prefersDec ? ' \\; ($kDecStr)' : ''}',
    ];

    final Map<String, String> finalAnswers = {
      'Constant (k)': '\\mathbf{k = $kDisplay}',
      'Connecting Law': '\\mathbf{$lawLaTeX}',
      '$vX in Terms of $vY': '\\mathbf{$rearrangedXLaTeX}',
    };

    final List<String> followUpWorkings = [];
    final List<InverseVarStep> followUpSteps = [];
    double? plottedX2;
    double? plottedY2;
    int nextStepNum = 5;

    // -------------------------------------------------------------------------
    // OPTIONAL FORWARD QUERY: Find y when x = x2
    // -------------------------------------------------------------------------
    if (queryXRaw.trim().isNotEmpty) {
      final _InvFrac x2 = _InvFrac.parse(queryXRaw);
      if (x2.toDouble <= 0) {
        throw FormatException('Query value $vX must be positive.');
      }
      final _InvFrac? x2PowExact = _evalPowerExact(x2, powerKey);
      final double x2PowD = math.pow(x2.toDouble, meta.expDouble).toDouble();

      final bool qPrefDec = prefersDec || queryXRaw.contains('.');
      final String x2Disp = qPrefDec ? _cleanDouble(x2.toDouble) : x2.toLaTeX();
      final String x2SubExpr = _subPowerExprLaTeX(x2Disp, powerKey);
      final String x2PowStr = x2PowExact != null
          ? (qPrefDec ? _cleanDouble(x2PowExact.toDouble) : x2PowExact.toLaTeX())
          : _cleanDouble(x2PowD, maxDec: 4);

      String y2AnsLaTeX;
      double y2Val;
      if (x2PowExact != null) {
        final _InvFrac y2Rat = kExact / x2PowExact;
        y2Val = y2Rat.toDouble;
        y2AnsLaTeX = qPrefDec
            ? _cleanDouble(y2Val, maxDec: 4)
            : (y2Rat.isInt
            ? y2Rat.toLaTeX()
            : '${y2Rat.toLaTeX()} = ${y2Rat.toMixedLaTeX()} \\; (${_cleanDouble(y2Val)})');
      } else {
        y2Val = kExact.toDouble / x2PowD;
        y2AnsLaTeX = _cleanDouble(y2Val, maxDec: 4);
      }

      plottedX2 = x2.toDouble;
      plottedY2 = y2Val;

      final List<String> q1Lines = [
        lawLaTeX,
        '$vY = \\frac{$kDisplay}{$x2SubExpr}',
        if (powerKey != '1') '$vY = \\frac{$kDisplay}{$x2PowStr}',
        if (x2PowExact != null && !x2PowExact.isInt && !qPrefDec)
          '$vY = $kDisplay \\div $x2PowStr = $kDisplay \\times ${x2PowExact.reciprocalLaTeX()}',
        '\\therefore \\; $vY = \\mathbf{$y2AnsLaTeX}',
      ];

      followUpWorkings.addAll([
        '',
        '\\textbf{Step $nextStepNum (Forward Query): Find } $vY \\textbf{ when } $vX = $x2Disp',
        ...q1Lines,
      ]);
      followUpSteps.add(
        InverseVarStep(
          title: 'Step $nextStepNum (Forward): Find \$$vY\$ When \$$vX = $x2Disp\$',
          description:
          '• **Goal:** Plug the new value \$$vX = $x2Disp\$ into the denominator of our connecting law \$$lawLaTeX\$.\n'
              '${powerKey != '1' ? '• **BODMAS First:** Evaluate the ${meta.xNamePlain} in the denominator BEFORE dividing: \$$x2SubExpr = $x2PowStr\$.\n' : ''}'
              '• Divide \$$kDisplay\$ by \$$x2PowStr\$ and simplify to lowest terms to find \$$vY\$.',
          mathLinesLaTeX: q1Lines,
        ),
      );
      finalAnswers['$vY when $vX = $x2Disp'] = '\\mathbf{$y2AnsLaTeX}';
      nextStepNum++;
    }

    // -------------------------------------------------------------------------
    // OPTIONAL REVERSE QUERY: Find x when y = y2
    // -------------------------------------------------------------------------
    if (queryYRaw.trim().isNotEmpty) {
      final _InvFrac y2 = _InvFrac.parse(queryYRaw);
      if (y2.toDouble == 0) {
        throw FormatException(
          'Query value $vY cannot be zero in inverse variation.',
        );
      }
      final _InvFrac xPowTarget = kExact / y2;
      final inv = _invertPower(xPowTarget, powerKey);

      plottedX2 ??= inv.decVal;
      plottedY2 ??= y2.toDouble;

      final bool qPrefDec = prefersDec || queryYRaw.contains('.');
      final String y2Disp = qPrefDec
          ? _cleanDouble(y2.toDouble)
          : (y2.isMixed ? y2.toMixedLaTeX() : y2.toLaTeX());
      final String y2Improper = y2.toLaTeX();
      final String targetPowDisp = qPrefDec
          ? _cleanDouble(xPowTarget.toDouble, maxDec: 5)
          : xPowTarget.toLaTeX();
      final String invDisp = qPrefDec
          ? _cleanDouble(inv.decVal, maxDec: 4)
          : '${inv.exactLaTeX}${!xPowTarget.isInt && powerKey == '1' ? ' \\; (${_cleanDouble(inv.decVal)})' : ''}';

      final List<String> q2Lines = [
        lawLaTeX,
        if (y2.isMixed && !qPrefDec)
          '\\text{Convert mixed number: } ${y2.mixedToImproperStepsLaTeX()}',
        '${y2.isMixed && !qPrefDec ? y2Improper : y2Disp} = \\frac{$kDisplay}{${meta.xExprLaTeX}}',
        '\\text{Multiply both sides by } ${meta.xExprLaTeX}: \\; (${y2.isMixed && !qPrefDec ? y2Improper : y2Disp})${meta.xExprLaTeX} = $kDisplay',
        if (!y2.isInt && !qPrefDec) ...[
          '${meta.xExprLaTeX} = $kDisplay \\div $y2Improper = $kDisplay \\times ${y2.reciprocalLaTeX()}',
          '${meta.xExprLaTeX} = \\mathbf{$targetPowDisp}',
        ] else
          '${meta.xExprLaTeX} = \\frac{$kDisplay}{$y2Disp} = \\mathbf{$targetPowDisp}',
        if (powerKey == '2')
          '$vX = \\sqrt{$targetPowDisp} = \\mathbf{$invDisp}'
        else if (powerKey == '3')
          '$vX = \\sqrt[3]{$targetPowDisp} = \\mathbf{$invDisp}'
        else if (powerKey == '1/2')
            '$vX = ($targetPowDisp)^2 = \\mathbf{$invDisp}'
          else
            '\\therefore \\; $vX = \\mathbf{$invDisp}',
      ];

      final String mixedTip = y2.isMixed && !qPrefDec
          ? '• **Convert First:** Turn the mixed number \$$y2Disp\$ into the improper fraction \$$y2Improper\$ before dividing.\n'
          : '';
      final String divTip = !y2.isInt && !qPrefDec
          ? '• **Keep, Change, Flip!** Dividing \$$kDisplay\$ by \$$y2Improper\$ is the same as multiplying \$$kDisplay\$ by its reciprocal \$${y2.reciprocalLaTeX()}\$, giving \$${meta.xExprLaTeX} = $targetPowDisp\$.\n'
          : '• Divide **BOTH** sides by \$$y2Disp\$ to isolate \$${meta.xExprLaTeX} = $targetPowDisp\$.\n';

      String undoPowTip = '';
      if (powerKey == '2') {
        undoPowTip =
        '• **Undo the Square:** Take the positive square root of both sides (\$\\sqrt{$targetPowDisp}\$) to obtain \$$vX = $invDisp\$!';
      } else if (powerKey == '3') {
        undoPowTip =
        '• **Undo the Cube:** Take the cube root of both sides (\$\\sqrt[3]{$targetPowDisp}\$) to obtain \$$vX = $invDisp\$!';
      } else if (powerKey == '1/2') {
        undoPowTip =
        '• **Undo the Square Root:** Square **BOTH** sides (\$($targetPowDisp)^2\$) so the root cancels out, giving \$$vX = $invDisp\$!';
      } else {
        undoPowTip =
        '• Simplify the result to lowest terms to find \$$vX = $invDisp\$.';
      }

      followUpWorkings.addAll([
        '',
        '\\textbf{Step $nextStepNum (Reverse Query): Find } $vX \\textbf{ when } $vY = $y2Disp',
        ...q2Lines,
      ]);
      followUpSteps.add(
        InverseVarStep(
          title:
          'Step $nextStepNum (Reverse): Find \$$vX\$ When \$$vY = $y2Disp\$',
          description:
          '• **Goal:** Plug \$$vY = $y2Disp\$ into \$$lawLaTeX\$ and bring \$$vX\$ out of the denominator.\n'
              '$mixedTip'
              '• **Never Leave the Unknown at the Bottom!** Multiply both sides by \$${meta.xExprLaTeX}\$ (cross-multiply) so it moves up to the main line.\n'
              '$divTip'
              '$undoPowTip',
          mathLinesLaTeX: q2Lines,
        ),
      );
      finalAnswers['$vX when $vY = $y2Disp'] = '\\mathbf{$invDisp}';
    }

    return InverseVarResult(
      mode: 0,
      finalAnswersLaTeX: finalAnswers,
      workingsLaTeX: [
        '\\textbf{Step 1: Translate Inverse Proportionality into an Equation}',
        '$propLaTeX \\implies \\mathbf{$genEqLaTeX} \\quad (k \\text{ is a non-zero constant})',
        '',
        '\\textbf{Step 2: Substitute Given Pair } ($vY = $y1Disp, \\; $vX = $x1Disp)',
        ...subAndClearLines,
        '',
        '\\textbf{Step 3: Clear the Denominator \\& Solve for Constant } k',
        ...solveKLines,
        '',
        '\\textbf{Step 4: State the Connecting Formula \\& Rearranged Form}',
        '\\therefore \\; \\mathbf{$lawLaTeX} \\quad \\text{and} \\quad \\mathbf{$rearrangedXLaTeX}',
        ...followUpWorkings,
      ],
      steps: [
        InverseVarStep(
          title: 'Step 1: Translate Inverse Variation Into an Equation (Introduce \$k\$)',
          description:
          '• **What does Inverse Variation mean?** It works like a seesaw — when \$$vX\$ gets **bigger**, \$$vY\$ gets **smaller** (and when \$$vX\$ gets smaller, \$$vY\$ gets bigger)!\n'
              '• Because it is *inverse*, put \$${meta.xExprLaTeX}\$ in the **denominator** (bottom of the fraction), then replace **\$\\propto\$** with **\$= k \\times\$** to write \$$genEqLaTeX\$.',
          mathLinesLaTeX: [propLaTeX, genEqLaTeX],
        ),
        InverseVarStep(
          title: 'Step 2: Substitute the Given Pair (\$$vY = $y1Disp\$, \$$vX = $x1Disp\$)',
          description:
          '• Replace \$$vY\$ with \$$y1Disp\$ and \$$vX\$ with \$$x1Disp\$ in \$$genEqLaTeX\$.'
              '${powerKey != '1' ? '\n• **BODMAS First:** Always evaluate the ${meta.xNamePlain} in the denominator first: \$$x1SubExpr = $x1PowDisp\$.' : '\n• Now we have a simple fraction equation with only \$k\$ unknown!'}',
          mathLinesLaTeX: subAndClearLines,
        ),
        InverseVarStep(
          title: 'Step 3: Clear the Denominator to Find the Constant \$k\$',
          description:
          '• **Balance Scale Rule:** Since \$k\$ is being **divided** by \$$x1PowDisp\$, do the opposite — **multiply BOTH sides by \$$x1PowDisp\$**!\n'
              '• On the RHS, \$$x1PowDisp\$ cancels top and bottom, leaving \$k = $y1Disp \\times $x1PowDisp = $kDisplay\$.\n'
              '• **Memory Shortcut:** In inverse variation, \$k\$ is always the **product** \$($vY \\times ${meta.xExprLaTeX})\$!',
          mathLinesLaTeX: solveKLines,
        ),
        InverseVarStep(
          title: 'Step 4: Write the Connecting Formula (and Rearranged Form for \$$vX\$)',
          description:
          '• Plug \$k = $kDisplay\$ back into \$$genEqLaTeX\$ to get the formula connecting \$$vY\$ and \$$vX\$.\n'
              '• We can also rearrange the formula to make \$$vX\$ the subject (\$$rearrangedXLaTeX\$), which is super handy if an exam asks for \$$vX\$ in terms of \$$vY\$!',
          mathLinesLaTeX: [
            '\\mathbf{$lawLaTeX}',
            '\\text{Or making } $vX \\text{ the subject: } \\mathbf{$rearrangedXLaTeX}',
          ],
        ),
        ...followUpSteps,
      ],
      canvasData: InverseVarCanvasData(
        showGraph: true,
        varY: vY,
        varX: vX,
        kVal: kExact.toDouble,
        powerP: meta.expDouble,
        x1: x1.toDouble,
        y1: y1.toDouble,
        x2: plottedX2,
        y2: plottedY2,
        headerLaTeX: '\\text{Inverse Variation Curve: } $lawLaTeX',
        subHeaderLaTeX:
        '\\text{As } $vX \\text{ increases, } $vY \\text{ decreases smoothly (constant } k = \\mathbf{$kDisplay}\\text{)}',
        card1Title: 'Constant (k)',
        card1LaTeX: '\\mathbf{$kDisplay}',
        card2Title: 'Given Point',
        card2LaTeX: '($x1Disp, \\; $y1Disp)',
        card3Title: 'Law',
        card3LaTeX: '\\mathbf{$lawLaTeX}',
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$lawLaTeX}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: RATIO & PERCENTAGE CHANGE IN INVERSE VARIATION
  // ===========================================================================
  static InverseVarResult _solveRatioChange(
      String vY,
      String vX,
      String powerKey,
      String newRatioStr,
      String oldRatioStr,
      ) {
    final int? a = int.tryParse(newRatioStr.trim());
    final int? b = int.tryParse(oldRatioStr.trim());
    if (a == null || b == null || a <= 0 || b <= 0) {
      throw const FormatException(
        'Enter two positive whole numbers for the ratio a : b (e.g. 4 and 3 for ratio 4 : 3).',
      );
    }

    final meta = _powerMeta(vX, powerKey);
    final _InvFrac xFactor = _InvFrac.from(a, b); // x_new = (a/b) * x_old
    final bool xIncreased = a > b;

    // y_new / y_old = (b / a)^p
    String ratioNewToOldLaTeX;
    String yFracLaTeX;
    String xPowFracLaTeX;
    double yFactorDouble;
    if (powerKey == '1') {
      final _InvFrac r = _InvFrac.from(b, a);
      yFactorDouble = r.toDouble;
      ratioNewToOldLaTeX = '${r.num} : ${r.den}';
      yFracLaTeX = r.toLaTeX();
      xPowFracLaTeX = xFactor.toLaTeX();
    } else if (powerKey == '2') {
      final _InvFrac r = _InvFrac.from(b * b, a * a);
      final _InvFrac xp = _InvFrac.from(a * a, b * b);
      yFactorDouble = r.toDouble;
      ratioNewToOldLaTeX = '${r.num} : ${r.den}';
      yFracLaTeX = r.toLaTeX();
      xPowFracLaTeX = xp.toLaTeX();
    } else if (powerKey == '3') {
      final _InvFrac r = _InvFrac.from(b * b * b, a * a * a);
      final _InvFrac xp = _InvFrac.from(a * a * a, b * b * b);
      yFactorDouble = r.toDouble;
      ratioNewToOldLaTeX = '${r.num} : ${r.den}';
      yFracLaTeX = r.toLaTeX();
      xPowFracLaTeX = xp.toLaTeX();
    } else {
      yFactorDouble = math.sqrt(b / a);
      ratioNewToOldLaTeX = '${_cleanDouble(yFactorDouble, maxDec: 3)} : 1';
      yFracLaTeX = '\\sqrt{\\frac{$b}{$a}} \\approx ${_cleanDouble(yFactorDouble, maxDec: 4)}';
      xPowFracLaTeX = '\\sqrt{\\frac{$a}{$b}}';
    }

    final double pctChange = (yFactorDouble - 1.0) * 100.0;
    final String changeDir = pctChange < 0 ? 'decreases' : 'increases';
    final String changeNoun = pctChange < 0 ? 'decrease' : 'increase';
    final String pctStr = '${pctChange.abs().toStringAsFixed(2)}\\%';
    final String yDecFactor = _cleanDouble(yFactorDouble, maxDec: 4);

    final String tableBox =
        '\\begin{array}{|l|c|} \\hline '
        '\\textbf{Inverse Law} & $vY = \\frac{k}{${meta.xExprLaTeX}} \\\\ \\hline '
        '\\textbf{Change in } $vX & ${vX}_{\\text{new}} = \\frac{$a}{$b}${vX}_{\\text{old}} \\; (\\text{ratio } $a : $b) \\\\ \\hline '
        '\\textbf{Resulting Ratio in } $vY & \\mathbf{$ratioNewToOldLaTeX} \\; (\\text{$changeDir}) \\\\ \\hline '
        '\\textbf{Percentage Change} & \\mathbf{$pctStr \\text{ $changeNoun}} \\\\ \\hline '
        '\\end{array}';

    return InverseVarResult(
      mode: 1,
      finalAnswersLaTeX: {
        'Ratio of Change ($vY)': '\\mathbf{$ratioNewToOldLaTeX}',
        'Direction': '\\text{$vY $changeDir}',
        'Percentage Change': '\\mathbf{$pctStr \\text{ $changeNoun}}',
      },
      workingsLaTeX: [
        '\\textbf{Problem: If } $vY \\propto \\frac{1}{${meta.xExprLaTeX}}, \\textbf{ find how } $vY \\textbf{ changes when } $vX \\textbf{ changes in ratio } $a : $b',
        '',
        '\\textbf{Step 1: Express } ${vX}_{\\text{new}} \\textbf{ in Terms of } ${vX}_{\\text{old}}',
        '\\frac{${vX}_{\\text{new}}}{${vX}_{\\text{old}}} = \\frac{$a}{$b} \\implies ${vX}_{\\text{new}} = ${xFactor.toLaTeX()}${vX}_{\\text{old}}',
        '',
        '\\textbf{Step 2: Substitute } ${vX}_{\\text{new}} \\textbf{ into } $vY = \\frac{k}{${meta.xExprLaTeX}}',
        '${vY}_{\\text{new}} = \\frac{k}{\\left(${xFactor.toLaTeX()}${vX}_{\\text{old}}\\right)^{$powerKey}} = \\frac{k}{$xPowFracLaTeX \\cdot ${vX}_{\\text{old}}^{$powerKey}}',
        '',
        '\\textbf{Step 3: Keep, Change, Flip \\& Recognise } ${vY}_{\\text{old}} = \\frac{k}{${vX}_{\\text{old}}^{$powerKey}}',
        '${vY}_{\\text{new}} = $yFracLaTeX \\cdot \\left(\\frac{k}{${vX}_{\\text{old}}^{$powerKey}}\\right) = $yFracLaTeX \\cdot ${vY}_{\\text{old}}',
        '\\therefore \\; \\mathbf{${vY}_{\\text{new}} : ${vY}_{\\text{old}} = $ratioNewToOldLaTeX}',
        '',
        '\\textbf{Step 4: Convert Ratio Into Percentage Change}',
        '\\text{Percentage change} = ($yDecFactor - 1) \\times 100\\% = \\mathbf{${pctChange >= 0 ? '+' : '-'}$pctStr} \\; (\\mathbf{$pctStr \\text{ $changeNoun}})',
      ],
      steps: [
        InverseVarStep(
          title: 'Step 1: Translate the Ratio \$$a : $b\$ Into an Equation for \$$vX\$',
          description:
          '• When a question says **\$$vX\$ changes in the ratio \$$a : $b\$**, it means **New : Old = \$$a : $b\$**, so \$${vX}_{\\text{new}} = \\frac{$a}{$b}${vX}_{\\text{old}}\$.\n'
              '• **Predict the Direction First!** Because \$$a ${xIncreased ? '>' : '<'} $b\$, \$$vX\$ got **${xIncreased ? 'bigger' : 'smaller'}**. Since \$$vY\$ varies *inversely* with \$$vX\$, \$$vY\$ MUST do the opposite and **$changeDir**!',
          mathLinesLaTeX: [
            '\\frac{${vX}_{\\text{new}}}{${vX}_{\\text{old}}} = \\frac{$a}{$b}',
            '${vX}_{\\text{new}} = ${xFactor.toLaTeX()}${vX}_{\\text{old}}',
          ],
        ),
        InverseVarStep(
          title: 'Step 2: Substitute \$${vX}_{\\text{new}}\$ Into the Inverse Law',
          description:
          '• Write the old equation \$${vY}_{\\text{old}} = \\frac{k}{${vX}_{\\text{old}}^{$powerKey}}\$.\n'
              '• Now replace \$$vX\$ with \$${xFactor.toLaTeX()}${vX}_{\\text{old}}\$ in the denominator, and apply the power \$$powerKey\$ to **BOTH** the fraction \$${xFactor.toLaTeX()}\$ and \$${vX}_{\\text{old}}\$!',
          mathLinesLaTeX: [
            '${vY}_{\\text{new}} = \\frac{k}{\\left(${xFactor.toLaTeX()}${vX}_{\\text{old}}\\right)^{$powerKey}}',
            '${vY}_{\\text{new}} = \\frac{k}{$xPowFracLaTeX \\cdot ${vX}_{\\text{old}}^{$powerKey}}',
          ],
        ),
        InverseVarStep(
          title: 'Step 3: Keep, Change, Flip! Bring the Fraction Out of the Denominator',
          description:
          '• **Why does the ratio flip upside down?** Dividing by a fraction \$\\frac{\\text{top}}{\\text{bottom}}\$ is the exact same as multiplying by its reciprocal \$\\frac{\\text{bottom}}{\\text{top}}\$!\n'
              '• Notice that the remaining piece \$\\frac{k}{${vX}_{\\text{old}}^{$powerKey}}\$ is literally **\$${vY}_{\\text{old}}\$** (the constant \$k\$ never even needed a number!).\n'
              '• Therefore, \$$vY\$ **$changeDir** in the exact ratio **$ratioNewToOldLaTeX**!',
          mathLinesLaTeX: [
            '${vY}_{\\text{new}} = $yFracLaTeX \\cdot \\underbrace{\\frac{k}{${vX}_{\\text{old}}^{$powerKey}}}_{${vY}_{\\text{old}}}',
            '\\frac{${vY}_{\\text{new}}}{${vY}_{\\text{old}}} = $yFracLaTeX \\implies \\mathbf{${vY}_{\\text{new}} : ${vY}_{\\text{old}} = $ratioNewToOldLaTeX}',
          ],
        ),
        InverseVarStep(
          title: 'Step 4: Calculate the Percentage Change in \$$vY\$',
          description:
          '• Convert the ratio into a decimal multiplier (\$$yDecFactor\$), subtract **1** (which represents the original 100%), and multiply by **100%**.\n'
              '• ${pctChange < 0 ? 'A **negative** sign simply confirms a **decrease**' : 'A **positive** sign confirms an **increase**'} of **$pctStr**!',
          mathLinesLaTeX: [
            '\\text{\\% Change} = ($yDecFactor - 1) \\times 100\\% = ${pctChange >= 0 ? '+' : '-'}$pctStr',
            tableBox,
          ],
        ),
      ],
      canvasData: InverseVarCanvasData(
        showGraph: false,
        headerLaTeX:
        '\\text{Inverse Variation Ratio Change: } $vY \\propto \\frac{1}{${meta.xExprLaTeX}}',
        subHeaderLaTeX:
        '$vX \\text{ in ratio } $a : $b \\implies $vY \\text{ $changeDir in ratio } \\mathbf{$ratioNewToOldLaTeX}',
        card1Title: '$vX Ratio',
        card1LaTeX: '$a : $b',
        card2Title: '$vY New Ratio',
        card2LaTeX: '\\mathbf{$ratioNewToOldLaTeX}',
        card3Title: '% Change',
        card3LaTeX: '\\mathbf{$pctStr}',
        mainBoxLaTeX: tableBox,
        bottomSummaryLaTeX:
        '\\therefore \\; $vY \\text{ $changeDir in the ratio } \\mathbf{$ratioNewToOldLaTeX} \\; ($pctStr \\text{ $changeNoun})',
      ),
    );
  }
}