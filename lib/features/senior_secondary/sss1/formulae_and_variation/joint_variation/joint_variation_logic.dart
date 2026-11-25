import 'dart:math' as math;
import 'joint_variation_models.dart';

/// Exact Rational Number helper for joint variation constants like k = 3/2, k = 64, and fraction inputs like E = 32/25, 5/6.
class _JntFrac {
  final int num;
  final int den;

  const _JntFrac(this.num, [this.den = 1]);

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

  factory _JntFrac.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _JntFrac(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _JntFrac(sign * (an ~/ g), ad ~/ g);
  }

  factory _JntFrac.parse(String raw) {
    final String s = raw.trim().replaceAll('−', '-').replaceAll(',', '');
    if (s.isEmpty) throw const FormatException('Empty number.');

    final RegExp mixedReg = RegExp(r'^([+-]?\d+)\s+(\d+)\s*/\s*(\d+)$');
    final Match? mm = mixedReg.firstMatch(s);
    if (mm != null) {
      final int w = int.parse(mm.group(1)!);
      final int n = int.parse(mm.group(2)!);
      final int d = int.parse(mm.group(3)!);
      final int sign = w < 0 ? -1 : 1;
      return _JntFrac.from(sign * (w.abs() * d + n), d);
    }

    final RegExp fracReg = RegExp(r'^([+-]?\d+)\s*/\s*(\d+)$');
    final Match? fm = fracReg.firstMatch(s);
    if (fm != null) {
      return _JntFrac.from(int.parse(fm.group(1)!), int.parse(fm.group(2)!));
    }

    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0]) * d + int.parse(p[1]);
      return _JntFrac.from(neg ? -n : n, d);
    }

    return _JntFrac.from(int.parse(s), 1);
  }

  _JntFrac operator *(_JntFrac o) => _JntFrac.from(num * o.num, den * o.den);
  _JntFrac operator /(_JntFrac o) {
    if (o.num == 0) throw const FormatException('Cannot divide by zero.');
    return _JntFrac.from(num * o.den, den * o.num);
  }

  double get toDouble => num / den;
  bool get isInt => den == 1;
  bool get isNeg => num < 0;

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

class JointVariationLogic {
  // ===========================================================================
  // CURATED PRACTICE & WAEC/JAMB PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<JointVarPreset> examPresets = [
    JointVarPreset(
      chipLabel: "JAMB Combined: m ∝ n/p² (m=3, n=2, p=1 → find law)",
      mode: 0,
      varY: "m",
      varX1: "n",
      varX2: "p",
      pow1: "1",
      pow2: "-2",
      y1: "3",
      x1Init: "2",
      x2Init: "1",
    ),
    JointVarPreset(
      chipLabel: "WAEC Combined: x ∝ y³/z² (x=108, y=3, z=4; find z@x=4000, y=10)",
      mode: 0,
      varY: "x",
      varX1: "y",
      varX2: "z",
      pow1: "3",
      pow2: "-2",
      y1: "108",
      x1Init: "3",
      x2Init: "4",
      qY: "4000",
      qX1: "10",
      qX2: "x",
    ),
    JointVarPreset(
      chipLabel: "Combined Square: p ∝ q²/r (p=36, q=3, r=4; find p@q=5, r=2)",
      mode: 0,
      varY: "p",
      varX1: "q",
      varX2: "r",
      pow1: "2",
      pow2: "-1",
      y1: "36",
      x1Init: "3",
      x2Init: "4",
      qY: "x",
      qX1: "5",
      qX2: "2",
    ),
    JointVarPreset(
      chipLabel: "Solve Unknown Q: P ∝ Q²/R (P=36, Q=3, R=4; find Q@P=200, R=2)",
      mode: 0,
      varY: "P",
      varX1: "Q",
      varX2: "R",
      pow1: "2",
      pow2: "-1",
      y1: "36",
      x1Init: "3",
      x2Init: "4",
      qY: "200",
      qX1: "x",
      qX2: "2",
    ),
    JointVarPreset(
      chipLabel: "Pure Joint Direct: X ∝ YZ (X=6, Y=4, Z=9; find Y@X=8, Z=12)",
      mode: 0,
      varY: "X",
      varX1: "Y",
      varX2: "Z",
      pow1: "1",
      pow2: "1",
      y1: "6",
      x1Init: "4",
      x2Init: "9",
      qY: "8",
      qX1: "x",
      qX2: "12",
    ),
    JointVarPreset(
      chipLabel: "Inverse Square Root: x ∝ y/√z (x=300, y=75, z=25; find x@468, 144)",
      mode: 0,
      varY: "x",
      varX1: "y",
      varX2: "z",
      pow1: "1",
      pow2: "-1/2",
      y1: "300",
      x1Init: "75",
      x2Init: "25",
      qY: "x",
      qX1: "468",
      qX2: "144",
    ),
    JointVarPreset(
      chipLabel: "Crane Load Physics: L ∝ m/h (L=40, m=175, h=70; find L@m=260, h=50)",
      mode: 0,
      varY: "L",
      varX1: "m",
      varX2: "h",
      pow1: "1",
      pow2: "-1",
      y1: "40",
      x1Init: "175",
      x2Init: "70",
      qY: "x",
      qX1: "260",
      qX2: "50",
    ),
    JointVarPreset(
      chipLabel: "WAEC Energy Law: E ∝ R/d² (E=32/25, R=8, d=5; find R@E=16, d=3)",
      mode: 0,
      varY: "E",
      varX1: "R",
      varX2: "d",
      pow1: "1",
      pow2: "-2",
      y1: "32/25",
      x1Init: "8",
      x2Init: "5",
      qY: "16",
      qX1: "x",
      qX2: "3",
    ),
    JointVarPreset(
      chipLabel: "WAEC % Change: R ∝ E·d² (Both E & d Increase by +3%)",
      mode: 1,
      varY: "R",
      varX1: "E",
      varX2: "d",
      pow1: "1",
      pow2: "2",
      qX1: "3",
      qX2: "3",
    ),
    JointVarPreset(
      chipLabel: "Exam % Change: y ∝ x²/z (x increases +10%, z decreases −20%)",
      mode: 1,
      varY: "y",
      varX1: "x",
      varX2: "z",
      pow1: "2",
      pow2: "-1",
      qX1: "10",
      qX2: "-20",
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

  static ({bool isInverse, String posKey, double signedExp, String posExprLaTeX})
  _parsePowKey(String varName, String key) {
    final bool isInv = key.startsWith('-');
    final String posKey = isInv ? key.substring(1) : key;
    double absExp;
    String posExpr;
    switch (posKey) {
      case '2':
        absExp = 2.0;
        posExpr = '${varName}^2';
        break;
      case '3':
        absExp = 3.0;
        posExpr = '${varName}^3';
        break;
      case '1/2':
        absExp = 0.5;
        posExpr = '\\sqrt{$varName}';
        break;
      default:
        absExp = 1.0;
        posExpr = varName;
    }
    return (
    isInverse: isInv,
    posKey: posKey,
    signedExp: isInv ? -absExp : absExp,
    posExprLaTeX: posExpr,
    );
  }

  static _JntFrac? _evalSignedPowerExact(_JntFrac val, String key) {
    final bool isInv = key.startsWith('-');
    final String posKey = isInv ? key.substring(1) : key;
    _JntFrac? mag;
    if (posKey == '1') {
      mag = val;
    } else if (posKey == '2') {
      mag = val * val;
    } else if (posKey == '3') {
      mag = val * val * val;
    } else if (posKey == '1/2') {
      final int? rn = _exactIntRoot(val.num, 2);
      final int? rd = _exactIntRoot(val.den, 2);
      if (rn != null && rd != null) mag = _JntFrac.from(rn, rd);
    }
    if (mag == null) return null;
    if (isInv) return const _JntFrac(1, 1) / mag;
    return mag;
  }

  static ({String exactLaTeX, double decVal}) _invertPosPower(
      _JntFrac val, String posKey) {
    if (posKey == '1') {
      return (exactLaTeX: val.toMixedLaTeX(), decVal: val.toDouble);
    }
    if (posKey == '1/2') {
      final _JntFrac sq = val * val;
      return (exactLaTeX: sq.toMixedLaTeX(), decVal: sq.toDouble);
    }
    final int q = posKey == '2' ? 2 : 3;
    if (val.num < 0 && q.isEven) {
      throw const FormatException('Cannot take a real square root of a negative value.');
    }
    final int? rn = _exactIntRoot(val.num, q);
    final int? rd = _exactIntRoot(val.den, q);
    if (rn != null && rd != null) {
      final _JntFrac r = _JntFrac.from(rn, rd);
      return (exactLaTeX: r.toMixedLaTeX(), decVal: r.toDouble);
    }
    final double approx = math.pow(val.toDouble.abs(), 1.0 / q).toDouble();
    final double signed = val.isNeg ? -approx : approx;
    return (exactLaTeX: _cleanDouble(signed, maxDec: 3), decVal: signed);
  }

  /// Builds the exact fraction/product LaTeX for k * x1^p1 * x2^p2 cleanly (e.g. \frac{3n}{2p^2} or \frac{64y^3}{z^2}).
  static String _buildFormulaRHS({
    required String kNumStr,
    required String kDenStr,
    required ({bool isInverse, String posKey, double signedExp, String posExprLaTeX}) m1,
    required ({bool isInverse, String posKey, double signedExp, String posExprLaTeX}) m2,
  }) {
    final List<String> numVars = [];
    final List<String> denVars = [];
    if (m1.isInverse) {
      denVars.add(m1.posExprLaTeX);
    } else {
      numVars.add(m1.posExprLaTeX);
    }
    if (m2.isInverse) {
      denVars.add(m2.posExprLaTeX);
    } else {
      numVars.add(m2.posExprLaTeX);
    }

    final String numStr = (kNumStr == '1' && numVars.isNotEmpty)
        ? numVars.join('')
        : '$kNumStr${numVars.join('')}';
    final String denStr = (kDenStr == '1' && denVars.isNotEmpty)
        ? denVars.join('')
        : (kDenStr == '1' && denVars.isEmpty ? '' : '$kDenStr${denVars.join('')}');

    if (denStr.isEmpty) return numStr;
    return '\\frac{$numStr}{$denStr}';
  }

  static bool _isUnknownToken(String raw) {
    final String s = raw.trim().toLowerCase();
    return s.isEmpty || s == 'x' || s == '?' || s == 'find';
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static JointVarResult solve({
    required int mode,
    required String varYRaw,
    required String varX1Raw,
    required String varX2Raw,
    required String pow1,
    required String pow2,
    required String y1Raw,
    required String x1InitRaw,
    required String x2InitRaw,
    String qYRaw = '',
    String qX1Raw = '',
    String qX2Raw = '',
  }) {
    try {
      final String vY = varYRaw.trim().isEmpty ? 'y' : varYRaw.trim()[0];
      final String v1 = varX1Raw.trim().isEmpty ? 'x' : varX1Raw.trim()[0];
      final String v2 = varX2Raw.trim().isEmpty ? 'z' : varX2Raw.trim()[0];

      if (mode == 1) {
        return _solvePercentageChange(vY, v1, v2, pow1, pow2, qX1Raw, qX2Raw);
      }
      return _solveCombinedJoint(
        vY,
        v1,
        v2,
        pow1,
        pow2,
        y1Raw,
        x1InitRaw,
        x2InitRaw,
        qYRaw,
        qX1Raw,
        qX2Raw,
      );
    } catch (e) {
      return JointVarResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your joint variation inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: COMBINED / JOINT VARIATION SOLVER (y = k * x1^p1 * x2^p2)
  // ===========================================================================
  static JointVarResult _solveCombinedJoint(
      String vY,
      String v1,
      String v2,
      String pow1,
      String pow2,
      String y1Raw,
      String x1InitRaw,
      String x2InitRaw,
      String qYRaw,
      String qX1Raw,
      String qX2Raw,
      ) {
    final _JntFrac yInit = _JntFrac.parse(y1Raw);
    final _JntFrac x1Init = _JntFrac.parse(x1InitRaw);
    final _JntFrac x2Init = _JntFrac.parse(x2InitRaw);

    if (yInit.toDouble == 0 || x1Init.toDouble <= 0 || x2Init.toDouble <= 0) {
      throw const FormatException(
        'Initial values must be positive non-zero numbers.',
      );
    }

    final m1 = _parsePowKey(v1, pow1);
    final m2 = _parsePowKey(v2, pow2);

    // Evaluate x1^p1 and x2^p2
    final _JntFrac? f1Exact = _evalSignedPowerExact(x1Init, pow1);
    final _JntFrac? f2Exact = _evalSignedPowerExact(x2Init, pow2);

    final double f1D = math.pow(x1Init.toDouble, m1.signedExp).toDouble();
    final double f2D = math.pow(x2Init.toDouble, m2.signedExp).toDouble();

    final _JntFrac kExact = (f1Exact != null && f2Exact != null)
        ? (yInit / (f1Exact * f2Exact))
        : _JntFrac.parse(_cleanDouble(yInit.toDouble / (f1D * f2D), maxDec: 5));

    final String propRHS = _buildFormulaRHS(
      kNumStr: '1',
      kDenStr: '1',
      m1: m1,
      m2: m2,
    );
    final String genEqRHS = _buildFormulaRHS(
      kNumStr: 'k',
      kDenStr: '1',
      m1: m1,
      m2: m2,
    );
    final String lawRHS = _buildFormulaRHS(
      kNumStr: '${kExact.num}',
      kDenStr: '${kExact.den}',
      m1: m1,
      m2: m2,
    );

    final String propLaTeX = '$vY \\propto $propRHS';
    final String genEqLaTeX = '$vY = $genEqRHS';
    final String lawLaTeX = '$vY = $lawRHS';
    final String kDec = _cleanDouble(kExact.toDouble, maxDec: 4);

    // Step 2: Explicit evaluation of k
    final _JntFrac? x1PosMag = _evalSignedPowerExact(x1Init, m1.posKey);
    final _JntFrac? x2PosMag = _evalSignedPowerExact(x2Init, m2.posKey);
    final String x1MagStr = x1PosMag != null
        ? x1PosMag.toLaTeX()
        : _cleanDouble(math.pow(x1Init.toDouble, m1.signedExp.abs()).toDouble());
    final String x2MagStr = x2PosMag != null
        ? x2PosMag.toLaTeX()
        : _cleanDouble(math.pow(x2Init.toDouble, m2.signedExp.abs()).toDouble());

    final List<String> findKLines = [
      genEqLaTeX,
      '\\text{Evaluate powers: } ${m1.posExprLaTeX} = $x1MagStr, \\quad ${m2.posExprLaTeX} = $x2MagStr',
      '${yInit.toLaTeX()} = ${_buildFormulaRHS(kNumStr: 'k', kDenStr: '1', m1: (isInverse: m1.isInverse, posKey: m1.posKey, signedExp: m1.signedExp, posExprLaTeX: '($x1MagStr)'), m2: (isInverse: m2.isInverse, posKey: m2.posKey, signedExp: m2.signedExp, posExprLaTeX: '($x2MagStr)'))}',
      'k = \\mathbf{${kExact.toLaTeX()}}${!kExact.isInt ? ' \\; ($kDec)' : ''}',
    ];

    final Map<String, String> finalAnswers = {
      'Constant (k)':
      '\\mathbf{k = ${kExact.toLaTeX()}}${!kExact.isInt ? ' \\; ($kDec)' : ''}',
      'Connecting Law': '\\mathbf{$lawLaTeX}',
    };

    // Optional Follow-Up Query (2 of 3 filled, 1 blank or 'x')
    final bool hasAnyQuery =
        qYRaw.trim().isNotEmpty || qX1Raw.trim().isNotEmpty || qX2Raw.trim().isNotEmpty;
    final List<String> queryWorkings = [];
    final List<JointVarStep> querySteps = [];
    String querySummaryCard = '\\mathbf{$lawLaTeX}';
    String queryCardTitle = 'Connecting Law';

    if (hasAnyQuery) {
      final bool unkY = _isUnknownToken(qYRaw);
      final bool unk1 = _isUnknownToken(qX1Raw);
      final bool unk2 = _isUnknownToken(qX2Raw);
      final int unkCount = (unkY ? 1 : 0) + (unk1 ? 1 : 0) + (unk2 ? 1 : 0);

      if (unkCount != 1) {
        throw FormatException(
          'In the Follow-Up Query row, enter TWO known values and leave ONE unknown blank (or type "x") among $vY, $v1, and $v2.',
        );
      }

      if (unkY) {
        // Solve for y given qX1 and qX2
        final _JntFrac q1 = _JntFrac.parse(qX1Raw);
        final _JntFrac q2 = _JntFrac.parse(qX2Raw);
        final _JntFrac? p1Ex = _evalSignedPowerExact(q1, pow1);
        final _JntFrac? p2Ex = _evalSignedPowerExact(q2, pow2);

        String ansLaTeX;
        double ansD;
        if (p1Ex != null && p2Ex != null) {
          final _JntFrac res = kExact * p1Ex * p2Ex;
          ansD = res.toDouble;
          ansLaTeX = res.isInt
              ? res.toLaTeX()
              : '${res.toLaTeX()} = ${res.toMixedLaTeX()} \\; (${_cleanDouble(ansD, maxDec: 3)})';
        } else {
          ansD = kExact.toDouble *
              math.pow(q1.toDouble, m1.signedExp).toDouble() *
              math.pow(q2.toDouble, m2.signedExp).toDouble();
          ansLaTeX = _cleanDouble(ansD, maxDec: 3);
        }

        final List<String> qLines = [
          '\\text{Substitute } $v1 = ${q1.toLaTeX()}, \\; $v2 = ${q2.toLaTeX()} \\text{ into } $lawLaTeX:',
          '$vY = \\mathbf{$ansLaTeX}',
        ];
        queryWorkings.addAll([
          '',
          '\\textbf{Follow-Up: Find } $vY \\textbf{ when } $v1 = ${q1.toLaTeX()} \\text{ and } $v2 = ${q2.toLaTeX()}',
          ...qLines,
        ]);
        querySteps.add(JointVarStep(
          title: 'Step 4: Find \$$vY\$ When \$$v1 = ${q1.toLaTeX()}\$ & \$$v2 = ${q2.toLaTeX()}\$',
          description:
          '• Substitute both known values into \$$lawLaTeX\$, evaluate every power/root first, and simplify.',
          mathLinesLaTeX: qLines,
        ));
        finalAnswers['Solved $vY'] = '\\mathbf{$vY = $ansLaTeX}';
        queryCardTitle = 'Solved $vY';
        querySummaryCard = '\\mathbf{$ansLaTeX}';
      } else if (unk1) {
        // Solve for x1 given qY and qX2: x1^p1 = qY / (k * q2^p2)
        final _JntFrac qY = _JntFrac.parse(qYRaw);
        final _JntFrac q2 = _JntFrac.parse(qX2Raw);
        final _JntFrac? p2Ex = _evalSignedPowerExact(q2, pow2);

        final _JntFrac signedTarget = p2Ex != null
            ? (qY / (kExact * p2Ex))
            : _JntFrac.parse(_cleanDouble(
            qY.toDouble /
                (kExact.toDouble * math.pow(q2.toDouble, m2.signedExp).toDouble()),
            maxDec: 6));

        final _JntFrac posPowTarget =
        m1.isInverse ? (const _JntFrac(1, 1) / signedTarget) : signedTarget;
        final inv = _invertPosPower(posPowTarget, m1.posKey);

        final List<String> qLines = [
          '\\text{Substitute } $vY = ${qY.toLaTeX()}, \\; $v2 = ${q2.toLaTeX()} \\text{ into } $lawLaTeX:',
          '${m1.posExprLaTeX} = \\mathbf{${posPowTarget.toLaTeX()}}',
          '\\therefore \\; $v1 = \\mathbf{${inv.exactLaTeX}}${!posPowTarget.isInt && m1.posKey == '1' ? ' \\; (${_cleanDouble(inv.decVal, maxDec: 3)})' : ''}',
        ];
        queryWorkings.addAll([
          '',
          '\\textbf{Follow-Up: Find } $v1 \\textbf{ when } $vY = ${qY.toLaTeX()} \\text{ and } $v2 = ${q2.toLaTeX()}',
          ...qLines,
        ]);
        querySteps.add(JointVarStep(
          title: 'Step 4: Find \$$v1\$ When \$$vY = ${qY.toLaTeX()}\$ & \$$v2 = ${q2.toLaTeX()}\$',
          description:
          '• Substitute \$$vY\$ and \$$v2\$, cross-multiply to isolate \$${m1.posExprLaTeX} = ${posPowTarget.toLaTeX()}\$, and extract \$$v1\$.',
          mathLinesLaTeX: qLines,
        ));
        finalAnswers['Solved $v1'] = '\\mathbf{$v1 = ${inv.exactLaTeX}}';
        queryCardTitle = 'Solved $v1';
        querySummaryCard = '\\mathbf{${inv.exactLaTeX}}';
      } else {
        // Solve for x2 given qY and qX1: x2^p2 = qY / (k * q1^p1)
        final _JntFrac qY = _JntFrac.parse(qYRaw);
        final _JntFrac q1 = _JntFrac.parse(qX1Raw);
        final _JntFrac? p1Ex = _evalSignedPowerExact(q1, pow1);

        final _JntFrac signedTarget = p1Ex != null
            ? (qY / (kExact * p1Ex))
            : _JntFrac.parse(_cleanDouble(
            qY.toDouble /
                (kExact.toDouble * math.pow(q1.toDouble, m1.signedExp).toDouble()),
            maxDec: 6));

        final _JntFrac posPowTarget =
        m2.isInverse ? (const _JntFrac(1, 1) / signedTarget) : signedTarget;
        final inv = _invertPosPower(posPowTarget, m2.posKey);

        final List<String> qLines = [
          '\\text{Substitute } $vY = ${qY.toLaTeX()}, \\; $v1 = ${q1.toLaTeX()} \\text{ into } $lawLaTeX:',
          '${m2.posExprLaTeX} = \\mathbf{${posPowTarget.toLaTeX()}}',
          '\\therefore \\; $v2 = \\mathbf{${inv.exactLaTeX}}${!posPowTarget.isInt && m2.posKey == '1' ? ' \\; (${_cleanDouble(inv.decVal, maxDec: 3)})' : ''}',
        ];
        queryWorkings.addAll([
          '',
          '\\textbf{Follow-Up: Find } $v2 \\textbf{ when } $vY = ${qY.toLaTeX()} \\text{ and } $v1 = ${q1.toLaTeX()}',
          ...qLines,
        ]);
        querySteps.add(JointVarStep(
          title: 'Step 4: Find \$$v2\$ When \$$vY = ${qY.toLaTeX()}\$ & \$$v1 = ${q1.toLaTeX()}\$',
          description:
          '• Substitute \$$vY\$ and \$$v1\$, cross-multiply to isolate \$${m2.posExprLaTeX} = ${posPowTarget.toLaTeX()}\$, and extract \$$v2\$.',
          mathLinesLaTeX: qLines,
        ));
        finalAnswers['Solved $v2'] = '\\mathbf{$v2 = ${inv.exactLaTeX}}';
        queryCardTitle = 'Solved $v2';
        querySummaryCard = '\\mathbf{${inv.exactLaTeX}}';
      }
    }

    final String summaryBox =
        '\\begin{array}{|l|c|} \\hline '
        '\\textbf{Proportionality} & $propLaTeX \\\\ \\hline '
        '\\textbf{Constant } k & k = \\mathbf{${kExact.toLaTeX()}} \\\\ \\hline '
        '\\textbf{Connecting Formula} & \\mathbf{$lawLaTeX} \\\\ \\hline '
        '\\end{array}';

    return JointVarResult(
      mode: 0,
      finalAnswersLaTeX: finalAnswers,
      workingsLaTeX: [
        '\\textbf{Step 1: Translate the Joint / Combined Variation Statement}',
        '$propLaTeX \\implies \\mathbf{$genEqLaTeX} \\quad (k \\text{ is a constant})',
        '',
        '\\textbf{Step 2: Substitute Initial Values } ($vY = ${yInit.toLaTeX()}, \\; $v1 = ${x1Init.toLaTeX()}, \\; $v2 = ${x2Init.toLaTeX()}) \\textbf{ to Find } k',
        ...findKLines,
        '',
        '\\textbf{Step 3: Write the Formula Connecting } $vY, \\; $v1, \\text{ and } $v2',
        '\\therefore \\; \\mathbf{$lawLaTeX}',
        ...queryWorkings,
      ],
      steps: [
        JointVarStep(
          title: 'Step 1: Write the Joint Variation Equation with Constant \$k\$',
          description:
          '• Place direct factors in the numerator and inverse factors in the denominator: \$$propLaTeX \\implies $genEqLaTeX\$.',
          mathLinesLaTeX: [propLaTeX, genEqLaTeX],
        ),
        JointVarStep(
          title: 'Step 2: Substitute the Given Triple & Solve for \$k\$',
          description:
          '• Evaluate every power/root first, cross-multiply, and simplify to get exact \$k = ${kExact.toLaTeX()}\$.',
          mathLinesLaTeX: findKLines,
        ),
        JointVarStep(
          title: 'Step 3: Substitute \$k = ${kExact.toLaTeX()}\$ Back to Get the Law',
          description:
          '• Merging the numerator and denominator of \$k\$ into the formula gives \$$lawLaTeX\$.',
          mathLinesLaTeX: [summaryBox],
        ),
        ...querySteps,
      ],
      canvasData: JointVarCanvasData(
        headerLaTeX: '\\text{Joint / Combined Variation: } $lawLaTeX',
        subHeaderLaTeX:
        '\\text{Constant } k = \\mathbf{${kExact.toLaTeX()}} \\quad | \\quad \\text{Law: } \\mathbf{$lawLaTeX}',
        card1Title: 'Constant (k)',
        card1LaTeX: '\\mathbf{${kExact.toLaTeX()}}',
        card2Title: 'Formula',
        card2LaTeX: lawLaTeX,
        card3Title: queryCardTitle,
        card3LaTeX: querySummaryCard,
        mainBoxLaTeX: summaryBox,
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$lawLaTeX}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: PERCENTAGE CHANGE IN JOINT VARIATION (WAEC Ex 7.6 #10c)
  // ===========================================================================
  static JointVarResult _solvePercentageChange(
      String vY,
      String v1,
      String v2,
      String pow1,
      String pow2,
      String pct1Raw,
      String pct2Raw,
      ) {
    final double? pct1 = double.tryParse(pct1Raw.trim().replaceAll('%', ''));
    final double? pct2 = double.tryParse(pct2Raw.trim().replaceAll('%', ''));
    if (pct1 == null || pct2 == null) {
      throw const FormatException(
        'Enter the percentage change for both variables (e.g. 3 and 3, or 10 and -20).',
      );
    }

    final m1 = _parsePowKey(v1, pow1);
    final m2 = _parsePowKey(v2, pow2);

    final double f1 = 1.0 + (pct1 / 100.0);
    final double f2 = 1.0 + (pct2 / 100.0);
    if (f1 <= 0 || f2 <= 0) {
      throw const FormatException('Percentage decrease cannot be 100% or more.');
    }

    final double mult1 = math.pow(f1, m1.signedExp).toDouble();
    final double mult2 = math.pow(f2, m2.signedExp).toDouble();
    final double combinedMult = mult1 * mult2;
    final double netPct = (combinedMult - 1.0) * 100.0;
    final bool isIncrease = netPct >= 0;
    final String dirWord = isIncrease ? 'increase' : 'decrease';
    final String netPctStr = '${netPct.abs().toStringAsFixed(2)}\\%';

    final String lawRHS = _buildFormulaRHS(
      kNumStr: 'k',
      kDenStr: '1',
      m1: m1,
      m2: m2,
    );

    final String tableBox =
        '\\begin{array}{|l|c|} \\hline '
        '\\textbf{Variation Law} & $vY = $lawRHS \\\\ \\hline '
        '\\textbf{New } $v1 & ${v1}_{\\text{new}} = ${_cleanDouble(f1)}$v1 \\; (${pct1 >= 0 ? '+${_cleanDouble(pct1)}' : _cleanDouble(pct1)}\\%) \\\\ \\hline '
        '\\textbf{New } $v2 & ${v2}_{\\text{new}} = ${_cleanDouble(f2)}$v2 \\; (${pct2 >= 0 ? '+${_cleanDouble(pct2)}' : _cleanDouble(pct2)}\\%) \\\\ \\hline '
        '\\textbf{Combined Scale Factor} & (${_cleanDouble(f1)})^{$pow1} \\times (${_cleanDouble(f2)})^{$pow2} = \\mathbf{${combinedMult.toStringAsFixed(6)}} \\\\ \\hline '
        '\\textbf{Net Percentage Change in } $vY & \\mathbf{$netPctStr \\text{ $dirWord}} \\\\ \\hline '
        '\\end{array}';

    return JointVarResult(
      mode: 1,
      finalAnswersLaTeX: {
        'Scale Factor': combinedMult.toStringAsFixed(4),
        'Percentage Change in $vY': '\\mathbf{$netPctStr \\text{ $dirWord}}',
      },
      workingsLaTeX: [
        '\\textbf{Problem: Find the Percentage Change in } $vY = $lawRHS',
        '\\text{Given: } $v1 \\text{ changes by } ${pct1 >= 0 ? '+${_cleanDouble(pct1)}' : _cleanDouble(pct1)}\\% \\text{ and } $v2 \\text{ changes by } ${pct2 >= 0 ? '+${_cleanDouble(pct2)}' : _cleanDouble(pct2)}\\%',
        '',
        '\\textbf{Step 1: Convert Each Percentage Change into a Decimal Multiplier}',
        '\\bullet \\; ${v1}_{\\text{new}} = \\left(1 ${pct1 >= 0 ? '+' : '-'} \\frac{${_cleanDouble(pct1.abs())}}{100}\\right)$v1 = \\mathbf{${_cleanDouble(f1)}$v1}',
        '\\bullet \\; ${v2}_{\\text{new}} = \\left(1 ${pct2 >= 0 ? '+' : '-'} \\frac{${_cleanDouble(pct2.abs())}}{100}\\right)$v2 = \\mathbf{${_cleanDouble(f2)}$v2}',
        '',
        '\\textbf{Step 2: Substitute into the Joint Variation Formula}',
        '${vY}_{\\text{new}} = (${_cleanDouble(f1)})^{$pow1} \\times (${_cleanDouble(f2)})^{$pow2} \\cdot ${vY}_{\\text{old}}',
        '= (${mult1.toStringAsFixed(5)})(${mult2.toStringAsFixed(5)})${vY}_{\\text{old}} = \\mathbf{${combinedMult.toStringAsFixed(6)}}${vY}_{\\text{old}}',
        '',
        '\\textbf{Step 3: Compute Net Percentage Change}',
        '\\text{\\% Change} = (${combinedMult.toStringAsFixed(6)} - 1) \\times 100\\% = \\mathbf{${isIncrease ? '+' : '-'}$netPctStr} \\; (\\mathbf{$netPctStr \\text{ $dirWord}})',
      ],
      steps: [
        JointVarStep(
          title: 'Step 1: Write Each New Variable as a Multiplier of Its Old Value',
          description:
          '• An increase of \$p\\%\$ multiplies a quantity by \$(1 + \\frac{p}{100})\$, while a decrease multiplies by \$(1 - \\frac{p}{100})\$.\n'
              '• Here \$${v1}_{\\text{new}} = ${_cleanDouble(f1)}$v1\$ and \$${v2}_{\\text{new}} = ${_cleanDouble(f2)}$v2\$.',
          mathLinesLaTeX: [
            '${v1}_{\\text{new}} = ${_cleanDouble(f1)}$v1, \\quad ${v2}_{\\text{new}} = ${_cleanDouble(f2)}$v2',
          ],
        ),
        JointVarStep(
          title: 'Step 2: Raise Each Multiplier to Its Power & Multiply Together',
          description:
          '• Notice that the constant \$k\$ cancels completely! Evaluating \$(${_cleanDouble(f1)})^{$pow1} \\times (${_cleanDouble(f2)})^{$pow2}\$ gives scale factor **${combinedMult.toStringAsFixed(6)}**.',
          mathLinesLaTeX: [
            '${vY}_{\\text{new}} = ${combinedMult.toStringAsFixed(6)} \\cdot ${vY}_{\\text{old}}',
          ],
        ),
        JointVarStep(
          title: 'Step 3: Subtract 1 and Multiply by 100% for the Final Answer',
          description:
          '• \$(${combinedMult.toStringAsFixed(6)} - 1) \\times 100\\%\$ gives a **$netPctStr $dirWord** in \$$vY\$.',
          mathLinesLaTeX: [tableBox],
        ),
      ],
      canvasData: JointVarCanvasData(
        headerLaTeX: '\\text{WAEC Percentage Change: } $vY = $lawRHS',
        subHeaderLaTeX:
        '\\text{Scale Factor} = ${combinedMult.toStringAsFixed(4)} \\implies \\mathbf{$netPctStr \\text{ $dirWord}}',
        card1Title: '$v1 Change',
        card1LaTeX: '${pct1 >= 0 ? '+${_cleanDouble(pct1)}' : _cleanDouble(pct1)}\\%',
        card2Title: '$v2 Change',
        card2LaTeX: '${pct2 >= 0 ? '+${_cleanDouble(pct2)}' : _cleanDouble(pct2)}\\%',
        card3Title: 'Net Change ($vY)',
        card3LaTeX: '\\mathbf{$netPctStr \\text{ $dirWord}}',
        mainBoxLaTeX: tableBox,
        bottomSummaryLaTeX:
        '\\therefore \\; $vY \\text{ has a } \\mathbf{$netPctStr \\text{ $dirWord}}',
      ),
    );
  }
}