import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'joint_variation_models.dart';

/// Exact Rational Number helper for joint variation constants like k = 3/2, k = 64,
/// and fraction/mixed-number inputs like E = 32/25 or 2 1/2.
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
      return _JntFrac.from(sign * (w.abs() * d + n), d);
    }

    // Simple fraction e.g. "32/25"
    final RegExp fracReg = RegExp(r'^([+-]?\d+)\s*/\s*(\d+)$');
    final Match? fm = fracReg.firstMatch(s);
    if (fm != null) {
      return _JntFrac.from(int.parse(fm.group(1)!), int.parse(fm.group(2)!));
    }

    // Decimal e.g. "1.5"
    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0].isEmpty ? '0' : p[0]) * d + int.parse(p[1]);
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

  static ({
  bool isInverse,
  String posKey,
  double signedExp,
  String posExprLaTeX,
  String plainRole,
  }) _parsePowKey(String varName, String key) {
    final bool isInv = key.startsWith('-');
    final String posKey = isInv ? key.substring(1) : key;
    double absExp;
    String posExpr;
    String powerPhrase;
    switch (posKey) {
      case '2':
        absExp = 2.0;
        posExpr = '${varName}^2';
        powerPhrase = 'the square of $varName';
        break;
      case '3':
        absExp = 3.0;
        posExpr = '${varName}^3';
        powerPhrase = 'the cube of $varName';
        break;
      case '1/2':
        absExp = 0.5;
        posExpr = '\\sqrt{$varName}';
        powerPhrase = 'the square root of $varName';
        break;
      default:
        absExp = 1.0;
        posExpr = varName;
        powerPhrase = varName;
    }
    final String role = isInv
        ? 'inversely as $powerPhrase (bottom / denominator)'
        : 'directly as $powerPhrase (top / numerator)';
    return (
    isInverse: isInv,
    posKey: posKey,
    signedExp: isInv ? -absExp : absExp,
    posExprLaTeX: posExpr,
    plainRole: role,
    );
  }

  static String _subPosPowerLaTeX(String valLaTeX, String posKey) {
    switch (posKey) {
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

  static ({String exactLaTeX, double decVal, bool isExact}) _invertPosPower(
      _JntFrac val,
      String posKey,
      ) {
    if (posKey == '1') {
      return (
      exactLaTeX: val.toMixedLaTeX(),
      decVal: val.toDouble,
      isExact: true,
      );
    }
    if (posKey == '1/2') {
      final _JntFrac sq = val * val;
      return (
      exactLaTeX: sq.toMixedLaTeX(),
      decVal: sq.toDouble,
      isExact: true,
      );
    }
    final int q = posKey == '2' ? 2 : 3;
    if (val.num < 0 && q.isEven) {
      throw const FormatException(
        'Cannot take a real square root of a negative value.',
      );
    }
    final int? rn = _exactIntRoot(val.num, q);
    final int? rd = _exactIntRoot(val.den, q);
    if (rn != null && rd != null) {
      final _JntFrac r = _JntFrac.from(rn, rd);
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

  /// Builds the exact fraction/product LaTeX for k * x1^p1 * x2^p2 cleanly
  /// (e.g. `\frac{3n}{2p^2}`, `\frac{64y^3}{z^2}`, or `kYZ`).
  static String _buildFormulaRHS({
    required String kNumStr,
    required String kDenStr,
    required bool isNeg,
    required ({bool isInverse, String expr}) f1,
    required ({bool isInverse, String expr}) f2,
    String sep = '',
  }) {
    final List<String> numVars = [];
    final List<String> denVars = [];
    if (f1.isInverse) {
      denVars.add(f1.expr);
    } else {
      numVars.add(f1.expr);
    }
    if (f2.isInverse) {
      denVars.add(f2.expr);
    } else {
      numVars.add(f2.expr);
    }

    final String numJoin = numVars.join(sep);
    final String denJoin = denVars.join(sep);

    final String numStr = (kNumStr == '1' && numVars.isNotEmpty)
        ? numJoin
        : (numVars.isEmpty
        ? kNumStr
        : (sep.isEmpty ? '$kNumStr$numJoin' : '$kNumStr$sep$numJoin'));

    final String denStr = (kDenStr == '1' && denVars.isNotEmpty)
        ? denJoin
        : (kDenStr == '1' && denVars.isEmpty
        ? ''
        : (denVars.isEmpty
        ? kDenStr
        : (sep.isEmpty ? '$kDenStr$denJoin' : '$kDenStr$sep$denJoin')));

    final String prefix = isNeg ? '-' : '';
    if (denStr.isEmpty) return '$prefix$numStr';
    return '$prefix\\frac{$numStr}{$denStr}';
  }

  static bool _isUnknownToken(String raw) {
    final String s = raw.trim().toLowerCase();
    return s.isEmpty || s == 'x' || s == '?' || s == 'find';
  }

  static String _undoPowerExplanation(
      String varName,
      String posKey,
      String targetLaTeX,
      String resultLaTeX,
      ) {
    if (posKey == '2') {
      return '• **Undo the Square:** Take the positive square root of both sides (\$\\sqrt{$targetLaTeX}\$) to obtain \$$varName = $resultLaTeX\$!';
    }
    if (posKey == '3') {
      return '• **Undo the Cube:** Take the cube root of both sides (\$\\sqrt[3]{$targetLaTeX}\$) to obtain \$$varName = $resultLaTeX\$!';
    }
    if (posKey == '1/2') {
      return '• **Undo the Square Root:** Square **BOTH** sides (\$($targetLaTeX)^2\$) so the square root disappears, giving \$$varName = $resultLaTeX\$!';
    }
    return '• Reduce the fraction to lowest terms to get \$$varName = $resultLaTeX\$.';
  }

  static String _undoPowerLine(
      String varName,
      String posKey,
      String targetLaTeX,
      String resultLaTeX,
      ) {
    if (posKey == '2') {
      return '$varName = \\sqrt{$targetLaTeX} = \\mathbf{$resultLaTeX}';
    }
    if (posKey == '3') {
      return '$varName = \\sqrt[3]{$targetLaTeX} = \\mathbf{$resultLaTeX}';
    }
    if (posKey == '1/2') {
      return '$varName = ($targetLaTeX)^2 = \\mathbf{$resultLaTeX}';
    }
    return '\\therefore \\; $varName = \\mathbf{$resultLaTeX}';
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

    final _JntFrac rhsFactor = (f1Exact != null && f2Exact != null)
        ? (f1Exact * f2Exact)
        : _JntFrac.parse(_cleanDouble(f1D * f2D, maxDec: 6));

    final _JntFrac kExact = yInit / rhsFactor;

    final String propRHS = _buildFormulaRHS(
      kNumStr: '1',
      kDenStr: '1',
      isNeg: false,
      f1: (isInverse: m1.isInverse, expr: m1.posExprLaTeX),
      f2: (isInverse: m2.isInverse, expr: m2.posExprLaTeX),
    );
    final String genEqRHS = _buildFormulaRHS(
      kNumStr: 'k',
      kDenStr: '1',
      isNeg: false,
      f1: (isInverse: m1.isInverse, expr: m1.posExprLaTeX),
      f2: (isInverse: m2.isInverse, expr: m2.posExprLaTeX),
    );
    final String lawRHS = _buildFormulaRHS(
      kNumStr: '${kExact.num.abs()}',
      kDenStr: '${kExact.den}',
      isNeg: kExact.isNeg,
      f1: (isInverse: m1.isInverse, expr: m1.posExprLaTeX),
      f2: (isInverse: m2.isInverse, expr: m2.posExprLaTeX),
    );

    final String propLaTeX = '$vY \\propto $propRHS';
    final String genEqLaTeX = '$vY = $genEqRHS';
    final String lawLaTeX = '$vY = $lawRHS';
    final String kDec = _cleanDouble(kExact.toDouble, maxDec: 4);

    // Step 2: Explicit substitution & BODMAS evaluation
    final _JntFrac? x1PosMag = _evalSignedPowerExact(x1Init, m1.posKey);
    final _JntFrac? x2PosMag = _evalSignedPowerExact(x2Init, m2.posKey);
    final String x1SubExpr = _subPosPowerLaTeX(x1Init.toLaTeX(), m1.posKey);
    final String x2SubExpr = _subPosPowerLaTeX(x2Init.toLaTeX(), m2.posKey);
    final String x1MagStr = x1PosMag != null
        ? x1PosMag.toLaTeX()
        : _cleanDouble(
      math.pow(x1Init.toDouble, m1.signedExp.abs()).toDouble(),
    );
    final String x2MagStr = x2PosMag != null
        ? x2PosMag.toLaTeX()
        : _cleanDouble(
      math.pow(x2Init.toDouble, m2.signedExp.abs()).toDouble(),
    );

    final String subBeforeEvalRHS = _buildFormulaRHS(
      kNumStr: 'k',
      kDenStr: '1',
      isNeg: false,
      f1: (isInverse: m1.isInverse, expr: x1SubExpr),
      f2: (isInverse: m2.isInverse, expr: x2SubExpr),
      sep: ' \\times ',
    );
    final String subAfterEvalRHS = _buildFormulaRHS(
      kNumStr: 'k',
      kDenStr: '1',
      isNeg: false,
      f1: (isInverse: m1.isInverse, expr: x1MagStr),
      f2: (isInverse: m2.isInverse, expr: x2MagStr),
      sep: ' \\times ',
    );

    final List<String> subTripleLines = [
      genEqLaTeX,
      '${yInit.toLaTeX()} = $subBeforeEvalRHS',
      if (m1.posKey != '1' || m2.posKey != '1')
        '\\text{Evaluate powers/roots: } ${m1.posExprLaTeX} = $x1MagStr, \\quad ${m2.posExprLaTeX} = $x2MagStr',
      if (m1.posKey != '1' || m2.posKey != '1')
        '${yInit.toLaTeX()} = $subAfterEvalRHS',
    ];

    // Step 3: Explicit algebraic isolation of k
    final List<String> solveKLines = [
      '${yInit.toLaTeX()} = k \\times \\left(${rhsFactor.toLaTeX()}\\right)',
      if (!rhsFactor.isInt) ...[
        'k = ${yInit.toLaTeX()} \\div ${rhsFactor.toLaTeX()} = ${yInit.toLaTeX()} \\times ${rhsFactor.reciprocalLaTeX()}',
      ] else ...[
        '\\frac{${yInit.toLaTeX()}}{${rhsFactor.toLaTeX()}} = \\frac{k(${rhsFactor.toLaTeX()})}{${rhsFactor.toLaTeX()}}',
      ],
      'k = \\mathbf{${kExact.toLaTeX()}}${!kExact.isInt ? ' = ${kExact.toMixedLaTeX()} \\; ($kDec)' : ''}',
    ];

    final Map<String, String> finalAnswers = {
      'Constant (k)':
      '\\mathbf{k = ${kExact.toLaTeX()}}${!kExact.isInt ? ' \\; ($kDec)' : ''}',
      'Connecting Law': '\\mathbf{$lawLaTeX}',
    };

    // -------------------------------------------------------------------------
    // OPTIONAL FOLLOW-UP QUERY (2 of 3 filled, 1 blank or 'x')
    // -------------------------------------------------------------------------
    final bool hasAnyQuery = qYRaw.trim().isNotEmpty ||
        qX1Raw.trim().isNotEmpty ||
        qX2Raw.trim().isNotEmpty;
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
          'In the Follow-Up Query section, choose ONE letter to find and fill in the other TWO boxes among $vY, $v1, and $v2.',
        );
      }

      if (unkY) {
        // Solve for y given qX1 and qX2
        final _JntFrac q1 = _JntFrac.parse(qX1Raw);
        final _JntFrac q2 = _JntFrac.parse(qX2Raw);
        final _JntFrac? p1Ex = _evalSignedPowerExact(q1, pow1);
        final _JntFrac? p2Ex = _evalSignedPowerExact(q2, pow2);
        final _JntFrac? p1Mag = _evalSignedPowerExact(q1, m1.posKey);
        final _JntFrac? p2Mag = _evalSignedPowerExact(q2, m2.posKey);

        final String q1Sub = _subPosPowerLaTeX(q1.toLaTeX(), m1.posKey);
        final String q2Sub = _subPosPowerLaTeX(q2.toLaTeX(), m2.posKey);
        final String q1MagStr = p1Mag != null
            ? p1Mag.toLaTeX()
            : _cleanDouble(math.pow(q1.toDouble, m1.signedExp.abs()).toDouble());
        final String q2MagStr = p2Mag != null
            ? p2Mag.toLaTeX()
            : _cleanDouble(math.pow(q2.toDouble, m2.signedExp.abs()).toDouble());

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

        final String qSubBefore = _buildFormulaRHS(
          kNumStr: '${kExact.num.abs()}',
          kDenStr: '${kExact.den}',
          isNeg: kExact.isNeg,
          f1: (isInverse: m1.isInverse, expr: q1Sub),
          f2: (isInverse: m2.isInverse, expr: q2Sub),
          sep: ' \\times ',
        );
        final String qSubAfter = _buildFormulaRHS(
          kNumStr: '${kExact.num.abs()}',
          kDenStr: '${kExact.den}',
          isNeg: kExact.isNeg,
          f1: (isInverse: m1.isInverse, expr: q1MagStr),
          f2: (isInverse: m2.isInverse, expr: q2MagStr),
          sep: ' \\times ',
        );

        final List<String> qLines = [
          lawLaTeX,
          '$vY = $qSubBefore',
          if (m1.posKey != '1' || m2.posKey != '1') '$vY = $qSubAfter',
          '\\therefore \\; $vY = \\mathbf{$ansLaTeX}',
        ];
        queryWorkings.addAll([
          '',
          '\\textbf{Step 5 (Follow-Up): Find } $vY \\textbf{ when } $v1 = ${q1.toLaTeX()} \\text{ and } $v2 = ${q2.toLaTeX()}',
          ...qLines,
        ]);
        querySteps.add(
          JointVarStep(
            title:
            'Step 5: Plug In \$$v1 = ${q1.toLaTeX()}\$ & \$$v2 = ${q2.toLaTeX()}\$ to Find \$$vY\$',
            description:
            '• **Goal:** Replace \$$v1\$ with \$${q1.toLaTeX()}\$ and \$$v2\$ with \$${q2.toLaTeX()}\$ inside our connecting formula \$$lawLaTeX\$.\n'
                '${(m1.posKey != '1' || m2.posKey != '1') ? '• **BODMAS First:** Evaluate every power and root before multiplying or dividing (\$${m1.posExprLaTeX} = $q1MagStr\$ and \$${m2.posExprLaTeX} = $q2MagStr\$).\n' : ''}'
                '• Multiply out the top and bottom, cancel common factors, and simplify to get \$$vY = $ansLaTeX\$!',
            mathLinesLaTeX: qLines,
          ),
        );
        finalAnswers['Solved $vY'] = '\\mathbf{$vY = $ansLaTeX}';
        queryCardTitle = 'Solved $vY';
        querySummaryCard = '\\mathbf{$ansLaTeX}';
      } else if (unk1) {
        // Solve for x1 given qY and qX2
        final _JntFrac qY = _JntFrac.parse(qYRaw);
        final _JntFrac q2 = _JntFrac.parse(qX2Raw);
        final _JntFrac? p2Ex = _evalSignedPowerExact(q2, pow2);
        final _JntFrac? p2Mag = _evalSignedPowerExact(q2, m2.posKey);
        final String q2Sub = _subPosPowerLaTeX(q2.toLaTeX(), m2.posKey);
        final String q2MagStr = p2Mag != null
            ? p2Mag.toLaTeX()
            : _cleanDouble(math.pow(q2.toDouble, m2.signedExp.abs()).toDouble());

        final _JntFrac coeffOfX1 = p2Ex != null
            ? (kExact * p2Ex)
            : _JntFrac.parse(
          _cleanDouble(
            kExact.toDouble *
                math.pow(q2.toDouble, m2.signedExp).toDouble(),
            maxDec: 6,
          ),
        );

        final _JntFrac posPowTarget =
        m1.isInverse ? (coeffOfX1 / qY) : (qY / coeffOfX1);
        final inv = _invertPosPower(posPowTarget, m1.posKey);

        final String subLine = _buildFormulaRHS(
          kNumStr: '${kExact.num.abs()}',
          kDenStr: '${kExact.den}',
          isNeg: kExact.isNeg,
          f1: (isInverse: m1.isInverse, expr: m1.posExprLaTeX),
          f2: (isInverse: m2.isInverse, expr: q2Sub),
          sep: ' \\times ',
        );
        final String simpEqLine = m1.isInverse
            ? '${qY.toLaTeX()} = \\frac{${coeffOfX1.toLaTeX()}}{${m1.posExprLaTeX}}'
            : '${qY.toLaTeX()} = \\left(${coeffOfX1.toLaTeX()}\\right) \\cdot ${m1.posExprLaTeX}';

        final List<String> qLines = [
          lawLaTeX,
          '${qY.toLaTeX()} = $subLine',
          simpEqLine,
          if (m1.isInverse)
            '\\text{Cross-multiply: } (${qY.toLaTeX()})${m1.posExprLaTeX} = ${coeffOfX1.toLaTeX()}',
          if (m1.isInverse)
            '${m1.posExprLaTeX} = ${coeffOfX1.toLaTeX()} \\div ${qY.toLaTeX()}${!qY.isInt ? ' = ${coeffOfX1.toLaTeX()} \\times ${qY.reciprocalLaTeX()}' : ''} = \\mathbf{${posPowTarget.toLaTeX()}}'
          else
            '${m1.posExprLaTeX} = ${qY.toLaTeX()} \\div ${coeffOfX1.toLaTeX()}${!coeffOfX1.isInt ? ' = ${qY.toLaTeX()} \\times ${coeffOfX1.reciprocalLaTeX()}' : ''} = \\mathbf{${posPowTarget.toLaTeX()}}',
          _undoPowerLine(
            v1,
            m1.posKey,
            posPowTarget.toLaTeX(),
            '${inv.exactLaTeX}${!posPowTarget.isInt && m1.posKey == '1' ? ' \\; (${_cleanDouble(inv.decVal, maxDec: 3)})' : ''}',
          ),
        ];

        queryWorkings.addAll([
          '',
          '\\textbf{Step 5 (Follow-Up): Find } $v1 \\textbf{ when } $vY = ${qY.toLaTeX()} \\text{ and } $v2 = ${q2.toLaTeX()}',
          ...qLines,
        ]);
        querySteps.add(
          JointVarStep(
            title:
            'Step 5: Substitute \$$vY = ${qY.toLaTeX()}\$ & \$$v2 = ${q2.toLaTeX()}\$ to Find \$$v1\$',
            description:
            '• **Goal:** Plug in the two known numbers and isolate \$${m1.posExprLaTeX}\$.\n'
                '${m2.posKey != '1' ? '• **BODMAS First:** Evaluate \$${m2.posExprLaTeX} = $q2MagStr\$, then combine all known numbers into \$${coeffOfX1.toLaTeX()}\$.\n' : '• Combine the known numbers with \$k\$ to simplify the equation to \$$simpEqLine\$.\n'}'
                '${m1.isInverse ? '• **Never Leave the Unknown in the Denominator!** Cross-multiply to move \$${m1.posExprLaTeX}\$ up, then divide by \$${qY.toLaTeX()}\$.\n' : '• **Balance Scale Rule:** Divide **BOTH** sides by \$${coeffOfX1.toLaTeX()}\$${!coeffOfX1.isInt ? ' (using **Keep, Change, Flip**!)' : ''} to get \$${m1.posExprLaTeX} = ${posPowTarget.toLaTeX()}\$.\n'}'
                '${_undoPowerExplanation(v1, m1.posKey, posPowTarget.toLaTeX(), inv.exactLaTeX)}',
            mathLinesLaTeX: qLines,
          ),
        );
        finalAnswers['Solved $v1'] = '\\mathbf{$v1 = ${inv.exactLaTeX}}';
        queryCardTitle = 'Solved $v1';
        querySummaryCard = '\\mathbf{${inv.exactLaTeX}}';
      } else {
        // Solve for x2 given qY and qX1
        final _JntFrac qY = _JntFrac.parse(qYRaw);
        final _JntFrac q1 = _JntFrac.parse(qX1Raw);
        final _JntFrac? p1Ex = _evalSignedPowerExact(q1, pow1);
        final _JntFrac? p1Mag = _evalSignedPowerExact(q1, m1.posKey);
        final String q1Sub = _subPosPowerLaTeX(q1.toLaTeX(), m1.posKey);
        final String q1MagStr = p1Mag != null
            ? p1Mag.toLaTeX()
            : _cleanDouble(math.pow(q1.toDouble, m1.signedExp.abs()).toDouble());

        final _JntFrac coeffOfX2 = p1Ex != null
            ? (kExact * p1Ex)
            : _JntFrac.parse(
          _cleanDouble(
            kExact.toDouble *
                math.pow(q1.toDouble, m1.signedExp).toDouble(),
            maxDec: 6,
          ),
        );

        final _JntFrac posPowTarget =
        m2.isInverse ? (coeffOfX2 / qY) : (qY / coeffOfX2);
        final inv = _invertPosPower(posPowTarget, m2.posKey);

        final String subLine = _buildFormulaRHS(
          kNumStr: '${kExact.num.abs()}',
          kDenStr: '${kExact.den}',
          isNeg: kExact.isNeg,
          f1: (isInverse: m1.isInverse, expr: q1Sub),
          f2: (isInverse: m2.isInverse, expr: m2.posExprLaTeX),
          sep: ' \\times ',
        );
        final String simpEqLine = m2.isInverse
            ? '${qY.toLaTeX()} = \\frac{${coeffOfX2.toLaTeX()}}{${m2.posExprLaTeX}}'
            : '${qY.toLaTeX()} = \\left(${coeffOfX2.toLaTeX()}\\right) \\cdot ${m2.posExprLaTeX}';

        final List<String> qLines = [
          lawLaTeX,
          '${qY.toLaTeX()} = $subLine',
          simpEqLine,
          if (m2.isInverse)
            '\\text{Cross-multiply: } (${qY.toLaTeX()})${m2.posExprLaTeX} = ${coeffOfX2.toLaTeX()}',
          if (m2.isInverse)
            '${m2.posExprLaTeX} = ${coeffOfX2.toLaTeX()} \\div ${qY.toLaTeX()}${!qY.isInt ? ' = ${coeffOfX2.toLaTeX()} \\times ${qY.reciprocalLaTeX()}' : ''} = \\mathbf{${posPowTarget.toLaTeX()}}'
          else
            '${m2.posExprLaTeX} = ${qY.toLaTeX()} \\div ${coeffOfX2.toLaTeX()}${!coeffOfX2.isInt ? ' = ${qY.toLaTeX()} \\times ${coeffOfX2.reciprocalLaTeX()}' : ''} = \\mathbf{${posPowTarget.toLaTeX()}}',
          _undoPowerLine(
            v2,
            m2.posKey,
            posPowTarget.toLaTeX(),
            '${inv.exactLaTeX}${!posPowTarget.isInt && m2.posKey == '1' ? ' \\; (${_cleanDouble(inv.decVal, maxDec: 3)})' : ''}',
          ),
        ];

        queryWorkings.addAll([
          '',
          '\\textbf{Step 5 (Follow-Up): Find } $v2 \\textbf{ when } $vY = ${qY.toLaTeX()} \\text{ and } $v1 = ${q1.toLaTeX()}',
          ...qLines,
        ]);
        querySteps.add(
          JointVarStep(
            title:
            'Step 5: Substitute \$$vY = ${qY.toLaTeX()}\$ & \$$v1 = ${q1.toLaTeX()}\$ to Find \$$v2\$',
            description:
            '• **Goal:** Plug in the two known numbers and isolate \$${m2.posExprLaTeX}\$.\n'
                '${m1.posKey != '1' ? '• **BODMAS First:** Evaluate \$${m1.posExprLaTeX} = $q1MagStr\$, then combine all known numbers into \$${coeffOfX2.toLaTeX()}\$.\n' : '• Combine the known numbers with \$k\$ to simplify the equation to \$$simpEqLine\$.\n'}'
                '${m2.isInverse ? '• **Never Leave the Unknown in the Denominator!** Cross-multiply to bring \$${m2.posExprLaTeX}\$ up onto the main line, then divide both sides by \$${qY.toLaTeX()}\$.\n' : '• **Balance Scale Rule:** Divide **BOTH** sides by \$${coeffOfX2.toLaTeX()}\$${!coeffOfX2.isInt ? ' (using **Keep, Change, Flip**!)' : ''} to get \$${m2.posExprLaTeX} = ${posPowTarget.toLaTeX()}\$.\n'}'
                '${_undoPowerExplanation(v2, m2.posKey, posPowTarget.toLaTeX(), inv.exactLaTeX)}',
            mathLinesLaTeX: qLines,
          ),
        );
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
        '$propLaTeX \\implies \\mathbf{$genEqLaTeX} \\quad (k \\text{ is the constant of proportionality})',
        '',
        '\\textbf{Step 2: Substitute Given Triple } ($vY = ${yInit.toLaTeX()}, \\; $v1 = ${x1Init.toLaTeX()}, \\; $v2 = ${x2Init.toLaTeX()})',
        ...subTripleLines,
        '',
        '\\textbf{Step 3: Solve for the Constant of Proportionality } k',
        ...solveKLines,
        '',
        '\\textbf{Step 4: Write the Formula Connecting } $vY, \\; $v1, \\text{ and } $v2',
        '\\therefore \\; \\mathbf{$lawLaTeX}',
        ...queryWorkings,
      ],
      steps: [
        JointVarStep(
          title: 'Step 1: Translate the Joint Variation Statement Into an Equation (Introduce \$k\$)',
          description:
          '• **Top vs. Bottom Rule:** Always put **direct** variables in the **numerator (top)** and **inverse** variables in the **denominator (bottom)**!\n'
              '  1. \$$vY\$ varies **${m1.plainRole}**.\n'
              '  2. \$$vY\$ varies **${m2.plainRole}**.\n'
              '• Replace the proportionality symbol **\$\\propto\$** with **\$= k \\times\$** (where **\$k\$** is a single constant of proportionality) to write \$$genEqLaTeX\$.',
          mathLinesLaTeX: [propLaTeX, genEqLaTeX],
        ),
        JointVarStep(
          title:
          'Step 2: Plug In the Given Triple (\$$vY = ${yInit.toLaTeX()}\$, \$$v1 = ${x1Init.toLaTeX()}\$, \$$v2 = ${x2Init.toLaTeX()}\$)',
          description:
          '• Substitute the three known starting numbers into \$$genEqLaTeX\$ so only \$k\$ is left unknown.\n'
              '${(m1.posKey != '1' || m2.posKey != '1') ? '• **BODMAS First:** Always evaluate every power and square root **before** multiplying or cross-multiplying (\$${m1.posExprLaTeX} = $x1MagStr\$ and \$${m2.posExprLaTeX} = $x2MagStr\$).' : '• Simplify the fraction/product multiplying \$k\$ before isolating \$k\$.'}',
          mathLinesLaTeX: subTripleLines,
        ),
        JointVarStep(
          title: 'Step 3: Solve for the Constant \$k\$ Using the Balance Scale Rule',
          description:
          '• Combining the numbers next to \$k\$ gives \$${yInit.toLaTeX()} = k \\times \\left(${rhsFactor.toLaTeX()}\\right)\$.\n'
              '${!rhsFactor.isInt ? '• **Keep, Change, Flip!** To undo multiplying \$k\$ by \$${rhsFactor.toLaTeX()}\$, divide \$${yInit.toLaTeX()}\$ by \$${rhsFactor.toLaTeX()}\$ — which means multiplying \$${yInit.toLaTeX()}\$ by the reciprocal \$${rhsFactor.reciprocalLaTeX()}\$!\n' : '• **Balance Scale Rule:** Divide **BOTH** sides by \$${rhsFactor.toLaTeX()}\$ so it cancels on the RHS.\n'}'
              '• Simplifying to lowest terms gives the exact constant **\$k = ${kExact.toLaTeX()}\$**!',
          mathLinesLaTeX: solveKLines,
        ),
        JointVarStep(
          title: 'Step 4: Write the Connecting Formula (Law)',
          description:
          '• Substitute \$k = ${kExact.toLaTeX()}\$ back into \$$genEqLaTeX\$.\n'
              '${!kExact.isInt ? '• **Tidy Fraction Tip:** Since \$k = ${kExact.toLaTeX()}\$ is a fraction, place its numerator (\$${kExact.num.abs()}\$) on **top** and its denominator (\$${kExact.den}\$) on the **bottom** so there are no stacked fractions!' : '• This single law connects \$$vY\$, \$$v1\$, and \$$v2\$ for every possible value!'}',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{$lawLaTeX}', summaryBox],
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
  // MODE 1: PERCENTAGE CHANGE IN JOINT VARIATION (WAEC Exam Standard)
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
    final double? pct1 = double.tryParse(
      MathInputSanitizer.sanitize(pct1Raw).replaceAll('%', '').trim(),
    );
    final double? pct2 = double.tryParse(
      MathInputSanitizer.sanitize(pct2Raw).replaceAll('%', '').trim(),
    );
    if (pct1 == null || pct2 == null) {
      throw const FormatException(
        'Enter the percentage change for both variables (e.g. +3 and +3, or +10 and −20).',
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

    final String p1Label = pct1 >= 0
        ? '+${_cleanDouble(pct1)}\\%'
        : '-${_cleanDouble(pct1.abs())}\\%';
    final String p2Label = pct2 >= 0
        ? '+${_cleanDouble(pct2)}\\%'
        : '-${_cleanDouble(pct2.abs())}\\%';
    final String f1Str = _cleanDouble(f1, maxDec: 4);
    final String f2Str = _cleanDouble(f2, maxDec: 4);

    final String lawRHS = _buildFormulaRHS(
      kNumStr: 'k',
      kDenStr: '1',
      isNeg: false,
      f1: (isInverse: m1.isInverse, expr: m1.posExprLaTeX),
      f2: (isInverse: m2.isInverse, expr: m2.posExprLaTeX),
    );
    final String newSubRHS = _buildFormulaRHS(
      kNumStr: 'k',
      kDenStr: '1',
      isNeg: false,
      f1: (
      isInverse: m1.isInverse,
      expr: _subPosPowerLaTeX('$f1Str$v1', m1.posKey),
      ),
      f2: (
      isInverse: m2.isInverse,
      expr: _subPosPowerLaTeX('$f2Str$v2', m2.posKey),
      ),
      sep: ' \\cdot ',
    );
    final String multOnlyRHS = _buildFormulaRHS(
      kNumStr: '1',
      kDenStr: '1',
      isNeg: false,
      f1: (
      isInverse: m1.isInverse,
      expr: _subPosPowerLaTeX(f1Str, m1.posKey),
      ),
      f2: (
      isInverse: m2.isInverse,
      expr: _subPosPowerLaTeX(f2Str, m2.posKey),
      ),
      sep: ' \\times ',
    );

    final String tableBox =
        '\\begin{array}{|l|c|} \\hline '
        '\\textbf{Variation Law} & $vY = $lawRHS \\\\ \\hline '
        '\\textbf{New } $v1 & ${v1}_{\\text{new}} = $f1Str$v1 \\; ($p1Label) \\\\ \\hline '
        '\\textbf{New } $v2 & ${v2}_{\\text{new}} = $f2Str$v2 \\; ($p2Label) \\\\ \\hline '
        '\\textbf{Combined Scale Factor} & $multOnlyRHS = \\mathbf{${combinedMult.toStringAsFixed(6)}} \\\\ \\hline '
        '\\textbf{Net Percentage Change in } $vY & \\mathbf{$netPctStr \\text{ $dirWord}} \\\\ \\hline '
        '\\end{array}';

    final double newPct1 = 100.0 + pct1;
    final double newPct2 = 100.0 + pct2;

    return JointVarResult(
      mode: 1,
      finalAnswersLaTeX: {
        'Scale Factor': combinedMult.toStringAsFixed(4),
        'Percentage Change in $vY': '\\mathbf{$netPctStr \\text{ $dirWord}}',
      },
      workingsLaTeX: [
        '\\textbf{Problem: Find the Percentage Change in } $vY = $lawRHS',
        '\\text{Given: } $v1 \\text{ changes by } $p1Label \\text{ and } $v2 \\text{ changes by } $p2Label',
        '',
        '\\textbf{Step 1: Convert Each Percentage Change into a Decimal Multiplier}',
        '${v1}_{\\text{new}} = (100\\% $p1Label) \\text{ of } $v1 = ${_cleanDouble(newPct1)}\\% \\text{ of } $v1 = \\mathbf{$f1Str$v1}',
        '${v2}_{\\text{new}} = (100\\% $p2Label) \\text{ of } $v2 = ${_cleanDouble(newPct2)}\\% \\text{ of } $v2 = \\mathbf{$f2Str$v2}',
        '',
        '\\textbf{Step 2: Substitute the New Variables Into } $vY = $lawRHS',
        '${vY}_{\\text{new}} = $newSubRHS',
        '${vY}_{\\text{new}} = \\left($multOnlyRHS\\right) \\cdot \\left($lawRHS\\right)',
        '',
        '\\textbf{Step 3: Evaluate the Combined Scale Factor}',
        '${vY}_{\\text{new}} = (${mult1.toStringAsFixed(5)})(${mult2.toStringAsFixed(5)})${vY}_{\\text{old}} = \\mathbf{${combinedMult.toStringAsFixed(6)}}${vY}_{\\text{old}}',
        '',
        '\\textbf{Step 4: Compute Net Percentage Change}',
        '\\text{\\% Change} = (${combinedMult.toStringAsFixed(6)} - 1) \\times 100\\% = \\mathbf{${isIncrease ? '+' : '-'}$netPctStr} \\; (\\mathbf{$netPctStr \\text{ $dirWord}})',
      ],
      steps: [
        JointVarStep(
          title: 'Step 1: Write the Joint Variation Formula (Notice \$k\$ Does Not Need a Value!)',
          description:
          '• Start by writing the general law \$$vY = $lawRHS\$, where \$k\$ is the constant of proportionality.\n'
              '• **Why don\'t we need to know \$k\$?** Because we are comparing the **new** value to the **old** value, the constant \$k\$ stays the exact same and cancels out automatically!',
          mathLinesLaTeX: ['${vY}_{\\text{old}} = $lawRHS'],
        ),
        JointVarStep(
          title: 'Step 2: Turn Each Percentage Change Into a Decimal Multiplier',
          description:
          '• Every original quantity starts at **100%** (which equals **1** as a decimal).\n'
              '  1. Since \$$v1\$ ${pct1 >= 0 ? 'increases' : 'decreases'} by **${_cleanDouble(pct1.abs())}%**, its new percentage is \$100\\% $p1Label = ${_cleanDouble(newPct1)}\\% = $f1Str\$, so \$${v1}_{\\text{new}} = $f1Str$v1\$.\n'
              '  2. Since \$$v2\$ ${pct2 >= 0 ? 'increases' : 'decreases'} by **${_cleanDouble(pct2.abs())}%**, its new percentage is \$100\\% $p2Label = ${_cleanDouble(newPct2)}\\% = $f2Str\$, so \$${v2}_{\\text{new}} = $f2Str$v2\$.',
          mathLinesLaTeX: [
            '${v1}_{\\text{new}} = \\frac{${_cleanDouble(newPct1)}}{100}$v1 = \\mathbf{$f1Str$v1}',
            '${v2}_{\\text{new}} = \\frac{${_cleanDouble(newPct2)}}{100}$v2 = \\mathbf{$f2Str$v2}',
          ],
        ),
        JointVarStep(
          title: 'Step 3: Substitute Into the Formula & Separate the Numbers From \$${vY}_{\\text{old}}\$',
          description:
          '• Replace \$$v1\$ with \$$f1Str$v1\$ and \$$v2\$ with \$$f2Str$v2\$ inside \$$vY = $lawRHS\$.\n'
              '• **Watch Out!** Apply the power/root to **BOTH** the decimal multiplier AND the letter! Then pull all the numbers to the front — what remains (\$ $lawRHS \$) is literally **\$${vY}_{\\text{old}}\$**!',
          mathLinesLaTeX: [
            '${vY}_{\\text{new}} = $newSubRHS',
            '${vY}_{\\text{new}} = \\left($multOnlyRHS\\right) \\cdot \\underbrace{\\left($lawRHS\\right)}_{${vY}_{\\text{old}}}',
          ],
        ),
        JointVarStep(
          title: 'Step 4: Compute the Combined Scale Factor',
          description:
          '• Evaluate the numerical factor in front of \$${vY}_{\\text{old}}\$:\n'
              '  1. Contribution from \$$v1\$: **${mult1.toStringAsFixed(5)}**\n'
              '  2. Contribution from \$$v2\$: **${mult2.toStringAsFixed(5)}**\n'
              '• Multiplying them together gives the combined scale factor **${combinedMult.toStringAsFixed(6)}**.',
          mathLinesLaTeX: [
            '\\text{Scale Factor} = ${mult1.toStringAsFixed(5)} \\times ${mult2.toStringAsFixed(5)} = \\mathbf{${combinedMult.toStringAsFixed(6)}}',
            '${vY}_{\\text{new}} = ${combinedMult.toStringAsFixed(6)} \\cdot ${vY}_{\\text{old}}',
          ],
        ),
        JointVarStep(
          title: 'Step 5: Convert the Scale Factor Into the Net Percentage Change',
          description:
          '• Subtract **1** (representing the original 100%) from **${combinedMult.toStringAsFixed(6)}** and multiply by **100%**.\n'
              '• ${isIncrease ? 'Because the result is **positive** (greater than 1), \$$vY\$ has a **$netPctStr increase**!' : 'Because the result is **negative** (less than 1), \$$vY\$ has a **$netPctStr decrease**!'}',
          mathLinesLaTeX: [
            '\\text{\\% Change} = (${combinedMult.toStringAsFixed(6)} - 1) \\times 100\\% = \\mathbf{${isIncrease ? '+' : '-'}$netPctStr}',
            tableBox,
          ],
        ),
      ],
      canvasData: JointVarCanvasData(
        headerLaTeX: '\\text{WAEC Percentage Change: } $vY = $lawRHS',
        subHeaderLaTeX:
        '\\text{Scale Factor} = ${combinedMult.toStringAsFixed(4)} \\implies \\mathbf{$netPctStr \\text{ $dirWord}}',
        card1Title: '$v1 Change',
        card1LaTeX: p1Label,
        card2Title: '$v2 Change',
        card2LaTeX: p2Label,
        card3Title: 'Net Change ($vY)',
        card3LaTeX: '\\mathbf{$netPctStr \\text{ $dirWord}}',
        mainBoxLaTeX: tableBox,
        bottomSummaryLaTeX:
        '\\therefore \\; $vY \\text{ has a } \\mathbf{$netPctStr \\text{ $dirWord}}',
      ),
    );
  }
}