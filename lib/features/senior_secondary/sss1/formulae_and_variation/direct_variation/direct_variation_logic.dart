import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'direct_variation_models.dart';

/// Exact Rational Number helper so constants like k = 5/6, 3/4, and mixed results like 7 1/5 stay exact!
class _DirFrac {
  final int num;
  final int den;

  const _DirFrac(this.num, [this.den = 1]);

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

  factory _DirFrac.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _DirFrac(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _DirFrac(sign * (an ~/ g), ad ~/ g);
  }

  factory _DirFrac.parse(String raw) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(',', '').trim();
    if (s.isEmpty) throw const FormatException('Please enter a valid number.');

    // Mixed fraction e.g. "7 1/5" or "-2 1/2"
    final RegExp mixedReg = RegExp(r'^([+-]?\d+)\s+(\d+)\s*/\s*(\d+)$');
    final Match? mm = mixedReg.firstMatch(s);
    if (mm != null) {
      final int w = int.parse(mm.group(1)!);
      final int n = int.parse(mm.group(2)!);
      final int d = int.parse(mm.group(3)!);
      final int sign = w < 0 ? -1 : 1;
      return _DirFrac.from(sign * (w.abs() * d + n), d);
    }

    // Simple fraction e.g. "5/6"
    final RegExp fracReg = RegExp(r'^([+-]?\d+)\s*/\s*(\d+)$');
    final Match? fm = fracReg.firstMatch(s);
    if (fm != null) {
      return _DirFrac.from(int.parse(fm.group(1)!), int.parse(fm.group(2)!));
    }

    // Decimal e.g. "3.6"
    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0].isEmpty ? '0' : p[0]) * d + int.parse(p[1]);
      return _DirFrac.from(neg ? -n : n, d);
    }

    return _DirFrac.from(int.parse(s), 1);
  }

  _DirFrac operator +(_DirFrac o) =>
      _DirFrac.from(num * o.den + o.num * den, den * o.den);
  _DirFrac operator -(_DirFrac o) =>
      _DirFrac.from(num * o.den - o.num * den, den * o.den);
  _DirFrac operator *(_DirFrac o) => _DirFrac.from(num * o.num, den * o.den);
  _DirFrac operator /(_DirFrac o) {
    if (o.num == 0) throw const FormatException('Cannot divide by zero.');
    return _DirFrac.from(num * o.den, den * o.num);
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

  /// Formats magnitude (always positive) as LaTeX for shifted expressions like (y - 3) or (y + 2).
  String absLaTeX() => _DirFrac(num.abs(), den).toLaTeX();
}

class DirectVariationLogic {
  // ===========================================================================
  // CURATED PRACTICE & WAEC/JAMB PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<DirectVarPreset> examPresets = [
    DirectVarPreset(
      chipLabel: "Linear Direct: P ∝ R (P=10 when R=12, find R when P=6)",
      mode: 0,
      varY: "P",
      varX: "R",
      powerKey: "1",
      y1: "10",
      x1: "12",
      queryY: "6",
    ),
    DirectVarPreset(
      chipLabel: "Square Direct: a ∝ b² (a=3 when b=2; find a@b=3 & b@a=12)",
      mode: 0,
      varY: "a",
      varX: "b",
      powerKey: "2",
      y1: "3",
      x1: "2",
      queryX: "3",
      queryY: "12",
    ),
    DirectVarPreset(
      chipLabel: "WAEC Square Direct: y ∝ x² (y=98 when x=7, find y when x=5)",
      mode: 0,
      varY: "y",
      varX: "x",
      powerKey: "2",
      y1: "98",
      x1: "7",
      queryX: "5",
    ),
    DirectVarPreset(
      chipLabel: "Decimal Direct: a ∝ b (a=3.6 when b=2)",
      mode: 0,
      varY: "a",
      varX: "b",
      powerKey: "1",
      y1: "3.6",
      x1: "2",
      queryX: "5",
    ),
    DirectVarPreset(
      chipLabel: "Linear Dual Query: x ∝ y (x=20, y=8; find x@y=7 & y@x=10)",
      mode: 0,
      varY: "x",
      varX: "y",
      powerKey: "1",
      y1: "20",
      x1: "8",
      queryX: "7",
      queryY: "10",
    ),
    DirectVarPreset(
      chipLabel: "Square Root Direct: y ∝ √x (y=12 when x=9, find y when x=25)",
      mode: 0,
      varY: "y",
      varX: "x",
      powerKey: "1/2",
      y1: "12",
      x1: "9",
      queryX: "25",
    ),
    DirectVarPreset(
      chipLabel: "JAMB Shifted Direct: (x − 3) ∝ y² (x=5 when y=2, find x when y=6)",
      mode: 1,
      varY: "x",
      varX: "y",
      powerKey: "2",
      shiftC: "-3",
      y1: "5",
      x1: "2",
      queryX: "6",
    ),
    DirectVarPreset(
      chipLabel: "Shifted Linear: (y + 2) ∝ x (y=10 when x=4, find y when x=7)",
      mode: 1,
      varY: "y",
      varX: "x",
      powerKey: "1",
      shiftC: "2",
      y1: "10",
      x1: "4",
      queryX: "7",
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
      case '1/3':
        return (
        expDouble: 1.0 / 3.0,
        xExprLaTeX: '\\sqrt[3]{$varX}',
        xNamePlain: 'cube root of $varX',
        );
      default:
        return (expDouble: 1.0, xExprLaTeX: varX, xNamePlain: varX);
    }
  }

  /// Formats substituting a concrete value `valLaTeX` into the power/root expression.
  static String _subPowerExprLaTeX(String valLaTeX, String powerKey) {
    switch (powerKey) {
      case '2':
        return '($valLaTeX)^2';
      case '3':
        return '($valLaTeX)^3';
      case '1/2':
        return '\\sqrt{$valLaTeX}';
      case '1/3':
        return '\\sqrt[3]{$valLaTeX}';
      default:
        return valLaTeX;
    }
  }

  /// Evaluates x^p exactly as a rational fraction if possible.
  static _DirFrac? _evalPowerExact(_DirFrac x, String powerKey) {
    if (powerKey == '1') return x;
    if (powerKey == '2') return x * x;
    if (powerKey == '3') return x * x * x;
    if (powerKey == '1/2' || powerKey == '1/3') {
      final int q = powerKey == '1/2' ? 2 : 3;
      final int? rn = _exactIntRoot(x.num, q);
      final int? rd = _exactIntRoot(x.den, q);
      if (rn != null && rd != null) return _DirFrac.from(rn, rd);
    }
    return null;
  }

  /// Solves x^p = val for x > 0 exactly as a fraction if possible.
  static ({String exactLaTeX, double decVal, bool isExact}) _invertPower(
      _DirFrac val,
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
      final _DirFrac sq = val * val;
      return (
      exactLaTeX: sq.toMixedLaTeX(),
      decVal: sq.toDouble,
      isExact: true,
      );
    }
    if (powerKey == '1/3') {
      final _DirFrac cb = val * val * val;
      return (
      exactLaTeX: cb.toMixedLaTeX(),
      decVal: cb.toDouble,
      isExact: true,
      );
    }
    final int q = powerKey == '2' ? 2 : 3;
    if (val.num < 0 && q.isEven) {
      throw const FormatException(
        'Cannot take a real square root of a negative number.',
      );
    }
    final int? rn = _exactIntRoot(val.num, q);
    final int? rd = _exactIntRoot(val.den, q);
    if (rn != null && rd != null) {
      final _DirFrac root = _DirFrac.from(rn, rd);
      return (
      exactLaTeX: root.toMixedLaTeX(),
      decVal: root.toDouble,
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
  // MASTER SOLVER (BOTH MODE 0 STANDARD/POWER & MODE 1 SHIFTED DIRECT)
  // ===========================================================================
  static DirectVarResult solve({
    required int mode,
    required String varYRaw,
    required String varXRaw,
    required String powerKey,
    String shiftCRaw = '0',
    required String y1Raw,
    required String x1Raw,
    String queryXRaw = '',
    String queryYRaw = '',
  }) {
    try {
      final String vY = varYRaw.trim().isEmpty ? 'y' : varYRaw.trim()[0];
      final String vX = varXRaw.trim().isEmpty ? 'x' : varXRaw.trim()[0];
      final _DirFrac shiftC = mode == 1 && shiftCRaw.trim().isNotEmpty
          ? _DirFrac.parse(shiftCRaw)
          : const _DirFrac(0, 1);

      final _DirFrac y1 = _DirFrac.parse(y1Raw);
      final _DirFrac x1 = _DirFrac.parse(x1Raw);

      final meta = _powerMeta(vX, powerKey);
      if (powerKey == '1/2' && x1.toDouble < 0) {
        throw FormatException(
          '$vX must be non-negative for square root variation.',
        );
      }

      // Evaluate x1^p
      final _DirFrac? x1PowExact = _evalPowerExact(x1, powerKey);
      final double x1PowDouble =
      math.pow(x1.toDouble, meta.expDouble).toDouble();
      if (x1PowDouble == 0) {
        throw FormatException(
          'Initial value $vX = 0 cannot determine the constant k.',
        );
      }

      final _DirFrac lhs1 = y1 + shiftC; // y1 + c0 (equals y1 when mode == 0)
      if (lhs1.num == 0) {
        throw FormatException(
          'Initial left-hand side evaluates to 0, which gives k = 0 and cannot define a variation law.',
        );
      }

      final _DirFrac kExact = x1PowExact != null
          ? (lhs1 / x1PowExact)
          : _DirFrac.parse(
        _cleanDouble(lhs1.toDouble / x1PowDouble, maxDec: 5),
      );

      final bool hasShift = shiftC.num != 0;
      final String shiftSign = shiftC.isNeg ? '-' : '+';
      final String shiftInvSign = shiftC.isNeg ? '+' : '-';
      final String shiftAbs = shiftC.absLaTeX();

      final String lhsSymbolLaTeX =
      hasShift ? '($vY $shiftSign $shiftAbs)' : vY;
      final String propStatementLaTeX =
          '$lhsSymbolLaTeX \\propto ${meta.xExprLaTeX}';
      final String kEqGeneralLaTeX = '$lhsSymbolLaTeX = k${meta.xExprLaTeX}';

      final String kLaTeX = kExact.toLaTeX();
      final String kMixed = kExact.toMixedLaTeX();
      final String kDec = _cleanDouble(kExact.toDouble, maxDec: 4);
      final String kCoeff = kExact.isInt ? kLaTeX : '\\left($kLaTeX\\right)';

      final String x1Disp = x1.toLaTeX();
      final String y1Disp = y1.toLaTeX();
      final String x1SubExpr = _subPowerExprLaTeX(x1Disp, powerKey);
      final String x1PowDisp = x1PowExact != null
          ? x1PowExact.toLaTeX()
          : _cleanDouble(x1PowDouble, maxDec: 4);

      // Connecting Formula (Law)
      final String shiftedLawBeforeMove =
          '$lhsSymbolLaTeX = $kCoeff${meta.xExprLaTeX}';
      final String shortLawLaTeX = hasShift
          ? '$vY = $kLaTeX${meta.xExprLaTeX} $shiftInvSign $shiftAbs'
          : '$vY = $kLaTeX${meta.xExprLaTeX}';
      final String lawLaTeX = hasShift
          ? '$shiftedLawBeforeMove \\implies $vY = $kCoeff${meta.xExprLaTeX} $shiftInvSign $shiftAbs'
          : '$vY = $kCoeff${meta.xExprLaTeX}';

      // Detailed Step 2 & Step 3 math lines (zero skipped arithmetic!)
      final List<String> subPairLines = [
        kEqGeneralLaTeX,
        if (hasShift)
          '($y1Disp $shiftSign $shiftAbs) = k \\times $x1SubExpr'
        else
          '$y1Disp = k \\times $x1SubExpr',
        if (hasShift || powerKey != '1')
          '${lhs1.toLaTeX()} = k($x1PowDisp)',
      ];

      final List<String> solveKLines = [
        '${lhs1.toLaTeX()} = k($x1PowDisp)',
        '\\frac{${lhs1.toLaTeX()}}{$x1PowDisp} = \\frac{k($x1PowDisp)}{$x1PowDisp}',
        if (x1PowExact != null && !x1PowExact.isInt)
          'k = ${lhs1.toLaTeX()} \\div $x1PowDisp = ${lhs1.toLaTeX()} \\times ${x1PowExact.reciprocalLaTeX()}',
        'k = \\mathbf{$kLaTeX}${!kExact.isInt ? ' = $kMixed \\; ($kDec)' : ''}',
      ];

      final List<String> stateLawLines = [
        kEqGeneralLaTeX,
        if (hasShift) ...[
          shiftedLawBeforeMove,
          '$vY = $kCoeff${meta.xExprLaTeX} $shiftInvSign $shiftAbs',
        ] else
          '\\therefore \\; \\mathbf{$shortLawLaTeX}',
      ];

      final Map<String, String> finalAnswers = {
        'Constant (k)':
        '\\mathbf{k = $kMixed}${!kExact.isInt ? ' \\; ($kDec)' : ''}',
        'Connecting Law': '\\mathbf{$shortLawLaTeX}',
      };

      final List<String> followUpWorkings = [];
      final List<DirectVarStep> followUpSteps = [];
      double? plottedX2;
      double? plottedY2;
      int nextStepNum = 5;

      // -----------------------------------------------------------------------
      // OPTIONAL QUERY 1 (FORWARD): Find y when x = x2
      // -----------------------------------------------------------------------
      if (queryXRaw.trim().isNotEmpty) {
        final _DirFrac x2 = _DirFrac.parse(queryXRaw);
        if (powerKey == '1/2' && x2.toDouble < 0) {
          throw FormatException(
            'Query value $vX must be non-negative for square root variation.',
          );
        }
        final _DirFrac? x2PowExact = _evalPowerExact(x2, powerKey);
        final double x2PowD = math.pow(x2.toDouble, meta.expDouble).toDouble();
        final String x2Disp = x2.toLaTeX();
        final String x2SubExpr = _subPowerExprLaTeX(x2Disp, powerKey);
        final String x2PowStr =
        x2PowExact != null ? x2PowExact.toLaTeX() : _cleanDouble(x2PowD);

        String prodStr;
        String y2AnsLaTeX;
        double y2Double;
        if (x2PowExact != null) {
          final _DirFrac prodRat = kExact * x2PowExact;
          prodStr = prodRat.toLaTeX();
          final _DirFrac y2Rat = prodRat - shiftC;
          y2Double = y2Rat.toDouble;
          y2AnsLaTeX = y2Rat.isInt
              ? y2Rat.toLaTeX()
              : '${y2Rat.toLaTeX()} = ${y2Rat.toMixedLaTeX()} \\; (${_cleanDouble(y2Double)})';
        } else {
          final double prodD = kExact.toDouble * x2PowD;
          prodStr = _cleanDouble(prodD);
          y2Double = prodD - shiftC.toDouble;
          y2AnsLaTeX = _cleanDouble(y2Double);
        }
        plottedX2 = x2.toDouble;
        plottedY2 = y2Double;

        final List<String> q1Lines = [
          shortLawLaTeX,
          if (hasShift)
            '$vY = $kCoeff \\times $x2SubExpr $shiftInvSign $shiftAbs'
          else
            '$vY = $kCoeff \\times $x2SubExpr',
          if (powerKey != '1')
            hasShift
                ? '$vY = $kCoeff \\times ($x2PowStr) $shiftInvSign $shiftAbs'
                : '$vY = $kCoeff \\times ($x2PowStr)',
          if (hasShift) ...[
            '$vY = $prodStr $shiftInvSign $shiftAbs',
            '\\therefore \\; $vY = \\mathbf{$y2AnsLaTeX}',
          ] else
            '\\therefore \\; $vY = \\mathbf{$y2AnsLaTeX}',
        ];

        final String powerTip = powerKey == '1'
            ? ''
            : '• **BODMAS First:** Always evaluate the ${meta.xNamePlain} **BEFORE** multiplying by \$k\$: \$$x2SubExpr = $x2PowStr\$.\n';
        final String shiftTip = hasShift
            ? '• Finally, ${shiftC.isNeg ? 'add' : 'subtract'} \$$shiftAbs\$ to get \$$vY = $prodStr $shiftInvSign $shiftAbs\$.'
            : '• Multiply \$$kLaTeX\$ by \$$x2PowStr\$ and simplify to lowest terms.';

        followUpWorkings.addAll([
          '',
          '\\textbf{Step $nextStepNum (Forward Query): Find } $vY \\textbf{ when } $vX = $x2Disp',
          ...q1Lines,
        ]);
        followUpSteps.add(
          DirectVarStep(
            title: 'Step $nextStepNum (Forward): Find \$$vY\$ When \$$vX = $x2Disp\$',
            description:
            '• **Goal:** Plug the new value \$$vX = $x2Disp\$ straight into our connecting formula \$$shortLawLaTeX\$.\n'
                '$powerTip'
                '$shiftTip',
            mathLinesLaTeX: q1Lines,
          ),
        );
        finalAnswers['$vY when $vX = $x2Disp'] = '\\mathbf{$y2AnsLaTeX}';
        nextStepNum++;
      }

      // -----------------------------------------------------------------------
      // OPTIONAL QUERY 2 (REVERSE): Find x when y = y2
      // -----------------------------------------------------------------------
      if (queryYRaw.trim().isNotEmpty) {
        final _DirFrac y2 = _DirFrac.parse(queryYRaw);
        final _DirFrac lhs2 = y2 + shiftC;
        final _DirFrac xPowTarget = lhs2 / kExact;
        final invRes = _invertPower(xPowTarget, powerKey);

        plottedX2 ??= invRes.decVal;
        plottedY2 ??= y2.toDouble;

        final String y2Disp = y2.toLaTeX();
        final String lhs2Disp = lhs2.toLaTeX();
        final String targetDisp = xPowTarget.toLaTeX();

        final List<String> q2Lines = [
          if (hasShift) ...[
            shiftedLawBeforeMove,
            '($y2Disp $shiftSign $shiftAbs) = $kCoeff${meta.xExprLaTeX}',
            '$lhs2Disp = $kCoeff${meta.xExprLaTeX}',
          ] else ...[
            shortLawLaTeX,
            '$y2Disp = $kCoeff${meta.xExprLaTeX}',
          ],
          if (!kExact.isInt) ...[
            '${meta.xExprLaTeX} = $lhs2Disp \\div $kLaTeX = $lhs2Disp \\times ${kExact.reciprocalLaTeX()}',
            '${meta.xExprLaTeX} = \\mathbf{$targetDisp}',
          ] else
            '${meta.xExprLaTeX} = \\frac{$lhs2Disp}{$kLaTeX} = \\mathbf{$targetDisp}',
          if (powerKey == '2')
            '$vX = \\sqrt{$targetDisp} = \\mathbf{${invRes.exactLaTeX}}${!invRes.isExact ? '' : ' \\; (\\text{or } \\pm ${invRes.exactLaTeX})'}'
          else if (powerKey == '3')
            '$vX = \\sqrt[3]{$targetDisp} = \\mathbf{${invRes.exactLaTeX}}'
          else if (powerKey == '1/2')
              '$vX = ($targetDisp)^2 = \\mathbf{${invRes.exactLaTeX}}'
            else if (powerKey == '1/3')
                '$vX = ($targetDisp)^3 = \\mathbf{${invRes.exactLaTeX}}'
              else
                '\\therefore \\; $vX = \\mathbf{${invRes.exactLaTeX}}${!xPowTarget.isInt ? ' \\; (${_cleanDouble(invRes.decVal)})' : ''}',
        ];

        final String kDivExplanation = !kExact.isInt
            ? '• **Keep, Change, Flip!** To divide \$$lhs2Disp\$ by the fraction \$k = $kLaTeX\$, keep \$$lhs2Disp\$, change \$\\div\$ to \$\\times\$, and flip \$$kLaTeX\$ to \$${kExact.reciprocalLaTeX()}\$! That gives \$${meta.xExprLaTeX} = $targetDisp\$.\n'
            : '• **Balance Scale Rule:** Divide **BOTH** sides by \$k = $kLaTeX\$ to isolate \$${meta.xExprLaTeX} = $targetDisp\$.\n';

        String undoPowerTip = '';
        if (powerKey == '2') {
          undoPowerTip =
          '• **Undo the Square:** Take the square root of both sides (\$\\sqrt{$targetDisp}\$) to get \$$vX = ${invRes.exactLaTeX}\$!';
        } else if (powerKey == '3') {
          undoPowerTip =
          '• **Undo the Cube:** Take the cube root of both sides (\$\\sqrt[3]{$targetDisp}\$) to get \$$vX = ${invRes.exactLaTeX}\$!';
        } else if (powerKey == '1/2') {
          undoPowerTip =
          '• **Undo the Square Root:** Square **BOTH** sides (\$($targetDisp)^2\$) so the square root disappears, giving \$$vX = ${invRes.exactLaTeX}\$!';
        } else if (powerKey == '1/3') {
          undoPowerTip =
          '• **Undo the Cube Root:** Cube **BOTH** sides (\$($targetDisp)^3\$) to get \$$vX = ${invRes.exactLaTeX}\$!';
        } else {
          undoPowerTip =
          '• Reduce the result to its simplest fraction or mixed number to get \$$vX = ${invRes.exactLaTeX}\$.';
        }

        followUpWorkings.addAll([
          '',
          '\\textbf{Step $nextStepNum (Reverse Query): Find } $vX \\textbf{ when } $vY = $y2Disp',
          ...q2Lines,
        ]);
        followUpSteps.add(
          DirectVarStep(
            title: 'Step $nextStepNum (Reverse): Find \$$vX\$ When \$$vY = $y2Disp\$',
            description:
            '• **Goal:** Plug \$$vY = $y2Disp\$ into our equation and work backwards to uncover \$$vX\$.\n'
                '${hasShift ? '• First evaluate the shifted LHS bracket: \$$y2Disp $shiftSign $shiftAbs = $lhs2Disp\$.\n' : ''}'
                '$kDivExplanation'
                '$undoPowerTip',
            mathLinesLaTeX: q2Lines,
          ),
        );
        finalAnswers['$vX when $vY = $y2Disp'] = '\\mathbf{${invRes.exactLaTeX}}';
      }

      return DirectVarResult(
        mode: mode,
        finalAnswersLaTeX: finalAnswers,
        workingsLaTeX: [
          '\\textbf{Step 1: Translate the Proportionality Statement into an Equation}',
          '$propStatementLaTeX \\implies \\mathbf{$kEqGeneralLaTeX} \\quad (k \\text{ is the constant of proportionality})',
          '',
          '\\textbf{Step 2: Substitute Given Pair } ($vY = $y1Disp, \\; $vX = $x1Disp)',
          ...subPairLines,
          '',
          '\\textbf{Step 3: Divide Both Sides by } $x1PowDisp \\textbf{ to Find Constant } k',
          ...solveKLines,
          '',
          '\\textbf{Step 4: Write the Law (Formula) Connecting } $vY \\textbf{ and } $vX',
          '\\therefore \\; \\mathbf{$lawLaTeX}',
          ...followUpWorkings,
        ],
        steps: [
          DirectVarStep(
            title: 'Step 1: Translate the Variation Statement Into an Equation (Introduce \$k\$)',
            description:
            '• **What does Direct Variation mean?** When \$$vX\$ grows, ${hasShift ? 'the shifted quantity \$$lhsSymbolLaTeX\$' : '\$$vY\$'} grows along with it by the exact same fixed multiplier!\n'
                '• Replace the proportionality symbol **\$\\propto\$** with **\$= k \\cdot\$** (where **\$k\$** is a fixed number called the **constant of proportionality**).${hasShift ? '\n• **Watch Out!** Keep brackets around \$$lhsSymbolLaTeX\$ so it stays grouped together as one block.' : ''}',
            mathLinesLaTeX: [propStatementLaTeX, kEqGeneralLaTeX],
          ),
          DirectVarStep(
            title: 'Step 2: Plug In the Given Pair (\$$vY = $y1Disp\$, \$$vX = $x1Disp\$)',
            description:
            '• We use the known pair given in the question to discover the exact value of \$k\$.\n'
                '• Replace \$$vY\$ with \$$y1Disp\$ and \$$vX\$ with \$$x1Disp\$.'
                '${hasShift ? '\n• Evaluate the LHS bracket first: \$$y1Disp $shiftSign $shiftAbs = ${lhs1.toLaTeX()}\$.' : ''}'
                '${powerKey != '1' ? '\n• **BODMAS First:** Evaluate the ${meta.xNamePlain} before dividing: \$$x1SubExpr = $x1PowDisp\$.' : ''}',
            mathLinesLaTeX: subPairLines,
          ),
          DirectVarStep(
            title: 'Step 3: Isolate the Constant \$k\$ Using the Balance Scale Rule',
            description:
            '• Right now, \$k\$ is being **multiplied** by \$$x1PowDisp\$.\n'
                '• **Balance Scale Rule:** Divide **BOTH** sides by \$$x1PowDisp\$ so \$$x1PowDisp\$ cancels out on the RHS, leaving \$k\$ completely alone!'
                '${!kExact.isInt ? '\n• Reduce the fraction to its lowest terms (exact fractions like \$$kLaTeX\$ avoid rounding errors in later steps!).' : ''}',
            mathLinesLaTeX: solveKLines,
          ),
          DirectVarStep(
            title: 'Step 4: Write the Connecting Formula (Relationship Between \$$vY\$ and \$$vX\$)',
            description:
            '• Now that we know \$k = $kLaTeX\$, substitute it back into \$$kEqGeneralLaTeX\$.'
                '${hasShift ? '\n• Finally, ${shiftC.isNeg ? 'add' : 'subtract'} \$$shiftAbs\$ on **BOTH** sides so \$$vY\$ stands completely alone on the LHS!' : '\n• This formula works for **every** pair of values of \$$vY\$ and \$$vX\$!'}',
            mathLinesLaTeX: stateLawLines,
          ),
          ...followUpSteps,
        ],
        canvasData: DirectVarCanvasData(
          varY: vY,
          varX: vX,
          kVal: kExact.toDouble,
          powerP: meta.expDouble,
          shiftC: shiftC.toDouble,
          x1: x1.toDouble,
          y1: y1.toDouble,
          x2: plottedX2,
          y2: plottedY2,
          headerLaTeX: '\\text{Direct Variation Graph: } $shortLawLaTeX',
          subHeaderLaTeX: !hasShift && powerKey == '1'
              ? '\\text{Linear direct variation passes straight through the origin } (0, 0)!'
              : '\\text{Constant of proportionality } k = \\mathbf{$kLaTeX}',
          card1Title: 'Constant (k)',
          card1LaTeX: '\\mathbf{$kLaTeX}',
          card2Title: 'Given Point',
          card2LaTeX: '($x1Disp, \\; $y1Disp)',
          card3Title: 'Law',
          card3LaTeX: '\\mathbf{$shortLawLaTeX}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$shortLawLaTeX}',
        ),
      );
    } catch (e) {
      return DirectVarResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your variation inputs and try again.',
      );
    }
  }
}