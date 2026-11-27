import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'partial_variation_models.dart';

/// Exact Rational Number helper for partial variation simultaneous equations
/// (mixed fractions & decimals supported with zero premature rounding).
class _PartFrac {
  final int num;
  final int den;

  const _PartFrac(this.num, [this.den = 1]);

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

  factory _PartFrac.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _PartFrac(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _PartFrac(sign * (an ~/ g), ad ~/ g);
  }

  factory _PartFrac.parse(String raw) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(',', '').trim();
    if (s.isEmpty) throw const FormatException('Please enter a valid number.');

    // Mixed fraction e.g. "3 1/2"
    final RegExp mixedReg = RegExp(r'^([+-]?\d+)\s+(\d+)\s*/\s*(\d+)$');
    final Match? mm = mixedReg.firstMatch(s);
    if (mm != null) {
      final int w = int.parse(mm.group(1)!);
      final int n = int.parse(mm.group(2)!);
      final int d = int.parse(mm.group(3)!);
      final int sign = w < 0 ? -1 : 1;
      return _PartFrac.from(sign * (w.abs() * d + n), d);
    }

    // Simple fraction e.g. "7/2"
    final RegExp fracReg = RegExp(r'^([+-]?\d+)\s*/\s*(\d+)$');
    final Match? fm = fracReg.firstMatch(s);
    if (fm != null) {
      return _PartFrac.from(int.parse(fm.group(1)!), int.parse(fm.group(2)!));
    }

    // Decimal e.g. "302.5"
    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0].isEmpty ? '0' : p[0]) * d + int.parse(p[1]);
      return _PartFrac.from(neg ? -n : n, d);
    }

    return _PartFrac.from(int.parse(s), 1);
  }

  _PartFrac operator +(_PartFrac o) =>
      _PartFrac.from(num * o.den + o.num * den, den * o.den);
  _PartFrac operator -(_PartFrac o) =>
      _PartFrac.from(num * o.den - o.num * den, den * o.den);
  _PartFrac operator *(_PartFrac o) => _PartFrac.from(num * o.num, den * o.den);
  _PartFrac operator /(_PartFrac o) {
    if (o.num == 0) throw const FormatException('Cannot divide by zero.');
    return _PartFrac.from(num * o.den, den * o.num);
  }

  double get toDouble => num / den;
  bool get isInt => den == 1;
  bool get isNeg => num < 0;
  bool get isZero => num == 0;
  bool get isMixed => den != 1 && num.abs() > den;
  _PartFrac abs() => _PartFrac(num.abs(), den);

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

class PartialVariationLogic {
  // ===========================================================================
  // CURATED PRACTICE & WAEC EXAMINATION PRESETS (No direct textbook page refs)
  // ===========================================================================
  static const List<PartialVarPreset> examPresets = [
    PartialVarPreset(
      chipLabel: "Linear Partial: y = a + bx (x=2→16, x=7→31)",
      modelType: 0,
      varY: "y",
      varX: "x",
      x1: "2",
      y1: "16",
      x2: "7",
      y2: "31",
    ),
    PartialVarPreset(
      chipLabel: "Car Maintenance: c = a + kd (300km→₦1250, 1200km→₦3500; @1600km)",
      modelType: 0,
      varY: "c",
      varX: "d",
      x1: "300",
      y1: "1250",
      x2: "1200",
      y2: "3500",
      queryX: "1600",
    ),
    PartialVarPreset(
      chipLabel: "Car Servicing (Mixed Frac): C = a + bT (2h→₦2500, 3 1/2h→₦4000; T@₦7500)",
      modelType: 0,
      varY: "C",
      varX: "T",
      x1: "2",
      y1: "2500",
      x2: "3 1/2",
      y2: "4000",
      queryY: "7500",
    ),
    PartialVarPreset(
      chipLabel: "Telephone Charge: C = a + bu (50→₦2500, 120→₦3000; find u@₦4000)",
      modelType: 0,
      varY: "C",
      varX: "u",
      x1: "50",
      y1: "2500",
      x2: "120",
      y2: "3000",
      queryY: "4000",
    ),
    PartialVarPreset(
      chipLabel: "WAEC Break-Even School Cost: 50→₦15000, 44→₦13800 (Fee ₦360/pupil)",
      modelType: 0,
      varY: "C",
      varX: "N",
      x1: "44",
      y1: "13800",
      x2: "50",
      y2: "15000",
      queryX: "40",
      breakEvenFee: "360",
    ),
    PartialVarPreset(
      chipLabel: "WAEC Square Partial: y = a + bx² (x=1→11, x=2→5; find y@x=4)",
      modelType: 1,
      varY: "y",
      varX: "x",
      x1: "1",
      y1: "11",
      x2: "2",
      y2: "5",
      queryX: "4",
    ),
    PartialVarPreset(
      chipLabel: "WAEC Car Resistance: r = a + bv² (30→190N, 50→350N; find v@302.5N)",
      modelType: 1,
      varY: "r",
      varX: "v",
      x1: "30",
      y1: "190",
      x2: "50",
      y2: "350",
      queryY: "302.5",
    ),
    PartialVarPreset(
      chipLabel: "Inverse Partial (Party Catering): C = a + b/G (40→₦600, 50→₦500; @100)",
      modelType: 2,
      varY: "C",
      varX: "G",
      x1: "40",
      y1: "600",
      x2: "50",
      y2: "500",
      queryX: "100",
    ),
    PartialVarPreset(
      chipLabel: "WAEC Two-Term Partial: y = ax + bx² (x=2→14, x=5→65; find y@x=4)",
      modelType: 3,
      varY: "y",
      varX: "x",
      x1: "2",
      y1: "14",
      x2: "5",
      y2: "65",
      queryX: "4",
    ),
  ];

  static String _cleanDouble(double v, {int maxDec = 4}) {
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static String _fmtCoeff(_PartFrac f, {bool preferDecimal = false}) {
    if (f.isInt) return f.toLaTeX();
    if (preferDecimal) return _cleanDouble(f.toDouble, maxDec: 4);
    // Clean terminating decimals like 2.5 or 0.1 look super readable alongside exact fraction!
    final int d = f.den;
    int temp = d;
    while (temp % 2 == 0) {
      temp ~/= 2;
    }
    while (temp % 5 == 0) {
      temp ~/= 5;
    }
    if (temp == 1 && d <= 100) {
      return _cleanDouble(f.toDouble, maxDec: 4);
    }
    return f.toLaTeX();
  }

  static int? _exactIntSqrt(int n) {
    if (n < 0) return null;
    final int r = math.sqrt(n).round();
    return r * r == n ? r : null;
  }

  // ===========================================================================
  // MASTER SOLVER (ALL 4 PARTIAL VARIATION MODELS — ZERO SKIPPED STEPS)
  // ===========================================================================
  static PartialVarResult solve({
    required int modelType,
    required String varYRaw,
    required String varXRaw,
    required String x1Raw,
    required String y1Raw,
    required String x2Raw,
    required String y2Raw,
    String queryXRaw = '',
    String queryYRaw = '',
    String breakEvenFeeRaw = '',
  }) {
    try {
      final String vY = varYRaw.trim().isEmpty ? 'y' : varYRaw.trim()[0];
      final String vX = varXRaw.trim().isEmpty ? 'x' : varXRaw.trim()[0];

      final _PartFrac x1 = _PartFrac.parse(x1Raw);
      final _PartFrac y1 = _PartFrac.parse(y1Raw);
      final _PartFrac x2 = _PartFrac.parse(x2Raw);
      final _PartFrac y2 = _PartFrac.parse(y2Raw);

      if (x1.toDouble == x2.toDouble) {
        throw FormatException(
          'The two given $vX values must be different so we can form two distinct simultaneous equations.',
        );
      }
      if (modelType == 2 && (x1.isZero || x2.isZero)) {
        throw FormatException(
          '$vX cannot be 0 in inverse partial variation (a + b/$vX).',
        );
      }
      if (modelType == 3 && (x1.isZero || x2.isZero)) {
        throw FormatException(
          'Both $vX values must be non-zero for $vY = a$vX + b$vX².',
        );
      }

      // Compute general basis functions f1(x) and f2(x):
      // Model 0: 1*a + x*b = y
      // Model 1: 1*a + x^2*b = y
      // Model 2: 1*a + (1/x)*b = y
      // Model 3: x*a + x^2*b = y
      _PartFrac f1(_PartFrac x) => modelType == 3 ? x : const _PartFrac(1, 1);
      _PartFrac f2(_PartFrac x) {
        if (modelType == 0) return x;
        if (modelType == 1 || modelType == 3) return x * x;
        return const _PartFrac(1, 1) / x;
      }

      final _PartFrac c11 = f1(x1);
      final _PartFrac c12 = f2(x1);
      final _PartFrac c21 = f1(x2);
      final _PartFrac c22 = f2(x2);

      final _PartFrac det = (c11 * c22) - (c21 * c12);
      if (det.isZero) {
        throw const FormatException(
          'These two pairs do not yield a unique pair of constants (a, b). Check that x₁ and x₂ give distinct equations.',
        );
      }

      // Exact simultaneous solution (a, b)
      final _PartFrac aExact = ((y1 * c22) - (y2 * c12)) / det;
      final _PartFrac bExact = ((c11 * y2) - (c21 * y1)) / det;

      final String aStr = _fmtCoeff(aExact);
      final String bStr = _fmtCoeff(bExact);
      final String bAbsStr = _fmtCoeff(bExact.abs());

      // General model formula string & plain-English description
      String genModelLaTeX;
      String modelDescPlain;
      String realLifeHint;
      if (modelType == 0) {
        genModelLaTeX = '$vY = a + b$vX';
        modelDescPlain =
        'partly constant (**\$a\$**) and partly varies directly as \$$vX\$ (**\$b$vX\$**)';
        realLifeHint =
        'Think of a taxi fare or utility bill: a fixed base charge (**\$a\$**) PLUS a rate (**\$b\$**) multiplied by \$$vX\$!';
      } else if (modelType == 1) {
        genModelLaTeX = '$vY = a + b${vX}^2';
        modelDescPlain =
        'partly constant (**\$a\$**) and partly varies as the square of \$$vX\$ (**\$b${vX}^2\$**)';
        realLifeHint =
        'One part stays fixed (**\$a\$**), while the second part grows with the **square** of \$$vX\$ (**\$b${vX}^2\$**).';
      } else if (modelType == 2) {
        genModelLaTeX = '$vY = a + \\frac{b}{$vX}';
        modelDescPlain =
        'partly constant (**\$a\$**) and partly varies inversely as \$$vX\$ (**\$\\frac{b}{$vX}\$**)';
        realLifeHint =
        'One part stays fixed per person/item (**\$a\$**), while a shared lump sum (**\$b\$**) is divided among \$$vX\$!';
      } else {
        genModelLaTeX = '$vY = a$vX + b${vX}^2';
        modelDescPlain =
        'partly varies directly as \$$vX\$ (**\$a$vX\$**) and partly as \$${vX}^2\$ (**\$b${vX}^2\$**)';
        realLifeHint =
        'Both parts change with \$$vX\$ — the first grows linearly (**\$a$vX\$**) and the second grows with the square (**\$b${vX}^2\$**).';
      }

      // Solved Connecting Formula
      String lawLaTeX;
      if (modelType == 0) {
        lawLaTeX = '$vY = $aStr ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}$vX';
      } else if (modelType == 1) {
        lawLaTeX =
        '$vY = $aStr ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}${vX}^2';
      } else if (modelType == 2) {
        lawLaTeX =
        '$vY = $aStr ${bExact.isNeg ? '-' : '+'} \\frac{$bAbsStr}{$vX}';
      } else {
        lawLaTeX =
        '$vY = $aStr$vX ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}${vX}^2';
      }

      // -----------------------------------------------------------------------
      // STEP 2: EXPLICIT SUBSTITUTION OF BOTH CLUES TO FORM EQUATIONS (1) & (2)
      // -----------------------------------------------------------------------
      final String x1RawDisp = x1.isMixed ? x1.toMixedLaTeX() : x1.toLaTeX();
      final String x2RawDisp = x2.isMixed ? x2.toMixedLaTeX() : x2.toLaTeX();
      final String y1Disp = y1.isMixed ? y1.toMixedLaTeX() : y1.toLaTeX();
      final String y2Disp = y2.isMixed ? y2.toMixedLaTeX() : y2.toLaTeX();

      final String eq1LaTeX = modelType == 2
          ? '${y1.toLaTeX()} = a + \\frac{b}{${x1.toLaTeX()}} \\qquad \\text{--- (1)}'
          : (modelType == 3
          ? '${y1.toLaTeX()} = ${c11.toLaTeX()}a + ${c12.toLaTeX()}b \\qquad \\text{--- (1)}'
          : '${y1.toLaTeX()} = a + ${c12.toLaTeX()}b \\qquad \\text{--- (1)}');
      final String eq2LaTeX = modelType == 2
          ? '${y2.toLaTeX()} = a + \\frac{b}{${x2.toLaTeX()}} \\qquad \\text{--- (2)}'
          : (modelType == 3
          ? '${y2.toLaTeX()} = ${c21.toLaTeX()}a + ${c22.toLaTeX()}b \\qquad \\text{--- (2)}'
          : '${y2.toLaTeX()} = a + ${c22.toLaTeX()}b \\qquad \\text{--- (2)}');

      final List<String> formEqLines = [
        if (x1.isMixed)
          '\\text{Convert Clue 1 mixed number: } ${x1.mixedToImproperStepsLaTeX()}',
        if (x2.isMixed)
          '\\text{Convert Clue 2 mixed number: } ${x2.mixedToImproperStepsLaTeX()}',
        if (modelType == 1) ...[
          '\\text{Clue 1 } ($vX = ${x1.toLaTeX()}, \\; $vY = ${y1.toLaTeX()}): \\quad ${y1.toLaTeX()} = a + b(${x1.toLaTeX()})^2',
          eq1LaTeX,
          '\\text{Clue 2 } ($vX = ${x2.toLaTeX()}, \\; $vY = ${y2.toLaTeX()}): \\quad ${y2.toLaTeX()} = a + b(${x2.toLaTeX()})^2',
          eq2LaTeX,
        ] else if (modelType == 3) ...[
          '\\text{Clue 1 } ($vX = ${x1.toLaTeX()}, \\; $vY = ${y1.toLaTeX()}): \\quad ${y1.toLaTeX()} = a(${x1.toLaTeX()}) + b(${x1.toLaTeX()})^2',
          eq1LaTeX,
          '\\text{Clue 2 } ($vX = ${x2.toLaTeX()}, \\; $vY = ${y2.toLaTeX()}): \\quad ${y2.toLaTeX()} = a(${x2.toLaTeX()}) + b(${x2.toLaTeX()})^2',
          eq2LaTeX,
        ] else ...[
          eq1LaTeX,
          eq2LaTeX,
        ],
      ];

      // -----------------------------------------------------------------------
      // STEP 3: ELIMINATE CONSTANT `a` TO SOLVE FOR CONSTANT `b`
      // -----------------------------------------------------------------------
      final List<String> elimLinesLaTeX = [];
      String elimPlain = '';

      if (modelType == 3) {
        // Divide (1) by x1 and (2) by x2 to make coefficient of a equal to 1!
        final _PartFrac r1 = y1 / x1;
        final _PartFrac r2 = y2 / x2;
        final _PartFrac diffR = r2 - r1;
        final _PartFrac diffX = x2 - x1;
        elimLinesLaTeX.addAll([
          '\\text{Divide Eq. (1) by } ${x1.toLaTeX()}: \\quad ${_fmtCoeff(r1)} = a + ${x1.toLaTeX()}b \\qquad \\text{--- (3)}',
          '\\text{Divide Eq. (2) by } ${x2.toLaTeX()}: \\quad ${_fmtCoeff(r2)} = a + ${x2.toLaTeX()}b \\qquad \\text{--- (4)}',
          '\\text{Now subtract Eq. (3) from Eq. (4) so } a - a = 0:',
          '(${_fmtCoeff(r2)} - ${_fmtCoeff(r1)}) = (a - a) + (${x2.toLaTeX()} - ${x1.toLaTeX()})b',
          '${_fmtCoeff(diffR)} = ${_fmtCoeff(diffX)}b',
          if (!diffX.isInt)
            'b = ${diffR.toLaTeX()} \\div ${diffX.toLaTeX()} = ${diffR.toLaTeX()} \\times ${diffX.reciprocalLaTeX()} = \\mathbf{$bStr}'
          else
            'b = \\frac{${_fmtCoeff(diffR)}}{${_fmtCoeff(diffX)}} = \\mathbf{$bStr}',
        ]);
        elimPlain =
        '• **Why divide first?** Right now, Eq. (1) has \$${c11.toLaTeX()}a\$ and Eq. (2) has \$${c21.toLaTeX()}a\$, so subtracting directly will NOT cancel \$a\$.\n'
            '• Divide every term in Eq. (1) by \$${x1.toLaTeX()}\$ and every term in Eq. (2) by \$${x2.toLaTeX()}\$ so **BOTH** equations have plain **\$1a\$**!\n'
            '• Subtract Eq. (3) from Eq. (4): \$a - a = 0\$, leaving \$${_fmtCoeff(diffR)} = ${_fmtCoeff(diffX)}b\$. Divide by \$${_fmtCoeff(diffX)}\$ to find **\$b = $bStr\$**!';
      } else {
        // Direct subtraction: Eq (2) - Eq (1) eliminates constant a immediately!
        final _PartFrac diffY = y2 - y1;
        final _PartFrac diffC = c22 - c12;
        final bool negDivNeg = diffY.isNeg && diffC.isNeg;
        elimLinesLaTeX.addAll([
          '\\text{Subtract Equation (1) from Equation (2): } \\text{Eq. (2)} - \\text{Eq. (1)}',
          '(${y2.toLaTeX()} - ${y1.toLaTeX()}) = (a - a) + \\left(${c22.toLaTeX()} - ${c12.toLaTeX()}\\right)b',
          '${diffY.toLaTeX()} = ${diffC.toLaTeX()}b',
          if (!diffC.isInt)
            'b = ${diffY.toLaTeX()} \\div \\left(${diffC.toLaTeX()}\\right) = ${diffY.toLaTeX()} \\times \\left(${diffC.reciprocalLaTeX()}\\right)'
          else
            'b = \\frac{${diffY.toLaTeX()}}{${diffC.toLaTeX()}}',
          '\\therefore \\; b = \\mathbf{$bStr}${!bExact.isInt ? ' \\; (${bExact.toLaTeX()})' : ''}',
        ]);
        elimPlain =
        '• **Why subtract Equation (1) from Equation (2)?** Look! Both equations contain **\$+a\$**. Subtracting them makes **\$a - a = 0\$**, wiping out \$a\$ completely so only \$b\$ is left!\n'
            '• Subtract left sides (\$${y2.toLaTeX()} - ${y1.toLaTeX()} = ${diffY.toLaTeX()}\$) and subtract the \$b\$-coefficients (\$${c22.toLaTeX()} - ${c12.toLaTeX()} = ${diffC.toLaTeX()}\$).\n'
            '${!diffC.isInt ? '• **Keep, Change, Flip!** Divide \$${diffY.toLaTeX()}\$ by the fraction \$${diffC.toLaTeX()}\$ by multiplying by its reciprocal \$${diffC.reciprocalLaTeX()}\$' : '• **Balance Scale Rule:** Divide **BOTH** sides by \$${diffC.toLaTeX()}\$'}'
            '${negDivNeg ? ' (remember: a **negative divided by a negative** gives a **positive**!)' : ''} to get **\$b = $bStr\$**!';
      }

      // -----------------------------------------------------------------------
      // STEP 4: BACK-SUBSTITUTE `b` TO FIND `a` & VERIFY IN EQUATION (2)
      // -----------------------------------------------------------------------
      final _PartFrac bTerm1 = c12 * bExact;
      final _PartFrac rhsMinusBTerm1 = y1 - bTerm1;
      final _PartFrac checkY2 = (c21 * aExact) + (c22 * bExact);

      final List<String> backSubLinesLaTeX = [
        '\\text{Substitute } b = $bStr \\text{ into Equation (1):}',
        if (modelType == 3) ...[
          '${y1.toLaTeX()} = ${c11.toLaTeX()}a + (${c12.toLaTeX()})($bStr)',
          '${y1.toLaTeX()} = ${c11.toLaTeX()}a ${bTerm1.isNeg ? '- ${_fmtCoeff(bTerm1.abs())}' : '+ ${_fmtCoeff(bTerm1)}'}',
          '${c11.toLaTeX()}a = ${y1.toLaTeX()} ${bTerm1.isNeg ? '+ ${_fmtCoeff(bTerm1.abs())}' : '- ${_fmtCoeff(bTerm1)}'} = ${_fmtCoeff(rhsMinusBTerm1)}',
          'a = \\frac{${_fmtCoeff(rhsMinusBTerm1)}}{${c11.toLaTeX()}} = \\mathbf{$aStr}',
        ] else ...[
          if (modelType == 2)
            '${y1.toLaTeX()} = a + \\frac{$bStr}{${x1.toLaTeX()}}'
          else
            '${y1.toLaTeX()} = a + (${c12.toLaTeX()})($bStr)',
          '${y1.toLaTeX()} = a ${bTerm1.isNeg ? '- ${_fmtCoeff(bTerm1.abs())}' : '+ ${_fmtCoeff(bTerm1)}'}',
          'a = ${y1.toLaTeX()} ${bTerm1.isNeg ? '+ ${_fmtCoeff(bTerm1.abs())}' : '- ${_fmtCoeff(bTerm1)}'} = \\mathbf{$aStr}',
        ],
        '\\text{Quick Check in Eq. (2): } (${c21.toLaTeX()})($aStr) + (${c22.toLaTeX()})($bStr) = \\mathbf{${_fmtCoeff(checkY2)}} = ${y2.toLaTeX()} \\quad \\checkmark',
      ];

      final Map<String, String> finalAnswers = {
        'Constant a':
        '\\mathbf{a = $aStr}${!aExact.isInt ? ' \\; (${aExact.toLaTeX()})' : ''}',
        'Constant b':
        '\\mathbf{b = $bStr}${!bExact.isInt ? ' \\; (${bExact.toLaTeX()})' : ''}',
        'Connecting Law': '\\mathbf{$lawLaTeX}',
      };

      final List<String> followUpWorkings = [];
      final List<PartialVarStep> followUpSteps = [];
      double? plottedX3;
      double? plottedY3;
      int nextStepNum = 6;

      // -----------------------------------------------------------------------
      // OPTIONAL FORWARD QUERY: Find y when x = x3
      // -----------------------------------------------------------------------
      if (queryXRaw.trim().isNotEmpty) {
        final _PartFrac x3 = _PartFrac.parse(queryXRaw);
        if (modelType == 2 && x3.isZero) {
          throw FormatException('Query $vX cannot be 0 in $vY = a + b/$vX.');
        }
        final _PartFrac term1 = f1(x3) * aExact;
        final _PartFrac term2 = f2(x3) * bExact;
        final _PartFrac y3Rat = term1 + term2;
        final String y3Str = _fmtCoeff(y3Rat);
        plottedX3 = x3.toDouble;
        plottedY3 = y3Rat.toDouble;

        final String x3Disp = x3.isMixed ? x3.toMixedLaTeX() : x3.toLaTeX();
        final String subLine = modelType == 0
            ? '$vY = $aStr ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}(${x3.toLaTeX()})'
            : (modelType == 1
            ? '$vY = $aStr ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}(${x3.toLaTeX()})^2'
            : (modelType == 2
            ? '$vY = $aStr ${bExact.isNeg ? '-' : '+'} \\frac{$bAbsStr}{${x3.toLaTeX()}}'
            : '$vY = $aStr(${x3.toLaTeX()}) ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}(${x3.toLaTeX()})^2'));

        final List<String> q1Lines = [
          lawLaTeX,
          subLine,
          if (modelType == 1)
            '$vY = $aStr ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}(${f2(x3).toLaTeX()})'
          else if (modelType == 3)
            '$vY = $aStr(${x3.toLaTeX()}) ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}(${f2(x3).toLaTeX()})',
          '$vY = ${_fmtCoeff(term1)} ${term2.isNeg ? '- ${_fmtCoeff(term2.abs())}' : '+ ${_fmtCoeff(term2)}'}',
          '\\therefore \\; $vY = \\mathbf{$y3Str}',
        ];
        followUpWorkings.addAll([
          '',
          '\\textbf{Step $nextStepNum (Forward Query): Find } $vY \\textbf{ when } $vX = $x3Disp',
          ...q1Lines,
        ]);
        followUpSteps.add(
          PartialVarStep(
            title: 'Step $nextStepNum (Forward): Find \$$vY\$ When \$$vX = $x3Disp\$',
            description:
            '• **Goal:** Plug \$$vX = $x3Disp\$ directly into our verified law \$$lawLaTeX\$.\n'
                '• **BODMAS First:** ${modelType == 1 || modelType == 3 ? 'Square \$$x3Disp\$ first (\$($x3Disp)^2 = ${f2(x3).toLaTeX()}\$), then multiply by \$b\$, and finally combine the two parts!' : (modelType == 2 ? 'Divide \$$bAbsStr\$ by \$$x3Disp\$ first to get \$${_fmtCoeff(term2.abs())}\$, then combine with \$a = $aStr\$!' : 'Multiply \$$bAbsStr \\times $x3Disp = ${_fmtCoeff(term2.abs())}\$ first, then combine with \$a = $aStr\$!')}',
            mathLinesLaTeX: q1Lines,
          ),
        );
        finalAnswers['$vY when $vX = $x3Disp'] = '\\mathbf{$y3Str}';
        nextStepNum++;
      }

      // -----------------------------------------------------------------------
      // OPTIONAL REVERSE QUERY: Find x when y = y3
      // -----------------------------------------------------------------------
      if (queryYRaw.trim().isNotEmpty) {
        final _PartFrac y3 = _PartFrac.parse(queryYRaw);
        final String y3Disp = _fmtCoeff(y3);
        final List<String> q2Lines = [];
        String x3Display = '';
        String q2Desc = '';

        if (modelType == 0) {
          final _PartFrac diff = y3 - aExact;
          final _PartFrac x3Rat = diff / bExact;
          x3Display = x3Rat.isInt
              ? x3Rat.toLaTeX()
              : '${x3Rat.toMixedLaTeX()} \\; (${_cleanDouble(x3Rat.toDouble, maxDec: 3)})';
          plottedX3 ??= x3Rat.toDouble;
          plottedY3 ??= y3.toDouble;
          q2Lines.addAll([
            lawLaTeX,
            '$y3Disp = $aStr ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}$vX',
            '$y3Disp ${aExact.isNeg ? '+ ${_fmtCoeff(aExact.abs())}' : '- $aStr'} = $bStr$vX',
            '${_fmtCoeff(diff)} = $bStr$vX',
            if (!bExact.isInt)
              '$vX = ${diff.toLaTeX()} \\div ${bExact.toLaTeX()} = ${diff.toLaTeX()} \\times ${bExact.reciprocalLaTeX()} = \\mathbf{$x3Display}'
            else
              '$vX = \\frac{${_fmtCoeff(diff)}}{$bStr} = \\mathbf{$x3Display}',
          ]);
          q2Desc =
          '• **Goal:** Replace \$$vY\$ with \$$y3Disp\$ and unwrap \$$vX\$ using **Reverse BODMAS**.\n'
              '  1. First ${aExact.isNeg ? 'add' : 'subtract'} \$${_fmtCoeff(aExact.abs())}\$ on **BOTH** sides to isolate \$$bStr$vX = ${_fmtCoeff(diff)}\$.\n'
              '  2. Next divide **BOTH** sides by \$$bStr\$${!bExact.isInt ? ' (using **Keep, Change, Flip**!)' : ''} to get **\$$vX = $x3Display\$**!';
        } else if (modelType == 1) {
          final _PartFrac diff = y3 - aExact;
          final _PartFrac x3Sq = diff / bExact;
          if (x3Sq.isNeg) {
            throw const FormatException(
              'Reverse query gives negative x² — no real solution exists for that target value.',
            );
          }
          final int? rn = _exactIntSqrt(x3Sq.num);
          final int? rd = _exactIntSqrt(x3Sq.den);
          double x3Val;
          if (rn != null && rd != null) {
            final _PartFrac exactR = _PartFrac.from(rn, rd);
            x3Val = exactR.toDouble;
            x3Display = _fmtCoeff(exactR);
          } else {
            x3Val = math.sqrt(x3Sq.toDouble);
            x3Display = _cleanDouble(x3Val, maxDec: 3);
          }
          plottedX3 ??= x3Val;
          plottedY3 ??= y3.toDouble;
          q2Lines.addAll([
            lawLaTeX,
            '$y3Disp = $aStr ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}${vX}^2',
            '${_fmtCoeff(diff)} = $bStr${vX}^2',
            '${vX}^2 = \\frac{${_fmtCoeff(diff)}}{$bStr} = \\mathbf{${_fmtCoeff(x3Sq)}}',
            '$vX = \\sqrt{${_fmtCoeff(x3Sq)}} = \\mathbf{$x3Display}',
          ]);
          q2Desc =
          '• **Goal:** Plug \$$vY = $y3Disp\$ into \$$lawLaTeX\$ and work backwards to isolate \$$vX\$.\n'
              '  1. ${aExact.isNeg ? 'Add' : 'Subtract'} \$${_fmtCoeff(aExact.abs())}\$ on both sides: \$$bStr${vX}^2 = ${_fmtCoeff(diff)}\$.\n'
              '  2. Divide both sides by \$$bStr\$ to get \$${vX}^2 = ${_fmtCoeff(x3Sq)}\$.\n'
              '  3. **Undo the Square:** Take the positive square root of both sides to obtain **\$$vX = $x3Display\$**!';
        } else if (modelType == 2) {
          final _PartFrac diff = y3 - aExact;
          if (diff.isZero) {
            throw FormatException(
              '$vY cannot equal the horizontal asymptote a = $aStr.',
            );
          }
          final _PartFrac x3Rat = bExact / diff;
          x3Display = _fmtCoeff(x3Rat);
          plottedX3 ??= x3Rat.toDouble;
          plottedY3 ??= y3.toDouble;
          q2Lines.addAll([
            lawLaTeX,
            '$y3Disp = $aStr ${bExact.isNeg ? '-' : '+'} \\frac{$bAbsStr}{$vX}',
            '${_fmtCoeff(diff)} = \\frac{$bStr}{$vX}',
            '\\text{Cross-multiply: } (${_fmtCoeff(diff)})$vX = $bStr',
            '$vX = \\frac{$bStr}{${_fmtCoeff(diff)}} = \\mathbf{$x3Display}',
          ]);
          q2Desc =
          '• **Goal:** Plug \$$vY = $y3Disp\$ into \$$lawLaTeX\$ and free \$$vX\$ from the denominator.\n'
              '  1. ${aExact.isNeg ? 'Add' : 'Subtract'} \$${_fmtCoeff(aExact.abs())}\$ on both sides to isolate the fraction \$\\frac{$bStr}{$vX} = ${_fmtCoeff(diff)}\$.\n'
              '  2. **Never leave the unknown at the bottom!** Cross-multiply to get \$(${_fmtCoeff(diff)})$vX = $bStr\$, then divide by \$${_fmtCoeff(diff)}\$ to find **\$$vX = $x3Display\$**!';
        } else {
          // Model 3: b*x^2 + a*x - y3 = 0 (Quadratic formula!)
          final double qa = bExact.toDouble;
          final double qb = aExact.toDouble;
          final double qc = -y3.toDouble;
          final double disc = qb * qb - 4 * qa * qc;
          if (disc < 0) {
            throw const FormatException(
              'No real root for the given target y.',
            );
          }
          final double r1 = (-qb + math.sqrt(disc)) / (2 * qa);
          final double r2 = (-qb - math.sqrt(disc)) / (2 * qa);
          final double posRoot = r1 >= 0 ? r1 : r2;
          x3Display = _cleanDouble(posRoot, maxDec: 3);
          plottedX3 ??= posRoot;
          plottedY3 ??= y3.toDouble;
          q2Lines.addAll([
            '$y3Disp = $aStr$vX ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}${vX}^2',
            '$bStr${vX}^2 ${aExact.isNeg ? '- ${_fmtCoeff(aExact.abs())}' : '+ $aStr'}$vX - $y3Disp = 0',
            '\\text{Discriminant } \\Delta = ($aStr)^2 - 4($bStr)(-$y3Disp) = ${_cleanDouble(disc, maxDec: 3)}',
            '$vX = \\frac{-($aStr) \\pm \\sqrt{${_cleanDouble(disc, maxDec: 3)}}}{2($bStr)} \\implies $vX = \\mathbf{$x3Display}',
          ]);
          q2Desc =
          '• **Spot the Quadratic!** Moving \$$y3Disp\$ across gives a standard quadratic equation \$A${vX}^2 + B$vX + C = 0\$ with \$A = $bStr\$, \$B = $aStr\$, and \$C = -$y3Disp\$.\n'
              '• Calculate the discriminant \$B^2 - 4AC = ${_cleanDouble(disc, maxDec: 3)}\$, then plug into the **Quadratic Formula** to get **\$$vX = $x3Display\$**!';
        }

        followUpWorkings.addAll([
          '',
          '\\textbf{Step $nextStepNum (Reverse Query): Find } $vX \\textbf{ when } $vY = $y3Disp',
          ...q2Lines,
        ]);
        followUpSteps.add(
          PartialVarStep(
            title: 'Step $nextStepNum (Reverse): Find \$$vX\$ When \$$vY = $y3Disp\$',
            description: q2Desc,
            mathLinesLaTeX: q2Lines,
          ),
        );
        finalAnswers['$vX when $vY = $y3Disp'] = '\\mathbf{$x3Display}';
        nextStepNum++;
      }

      // -----------------------------------------------------------------------
      // OPTIONAL WAEC BREAK-EVEN INEQUALITY SOLVER (Model 0: Fee*x >= a + b*x)
      // -----------------------------------------------------------------------
      if (modelType == 0 && breakEvenFeeRaw.trim().isNotEmpty) {
        final _PartFrac fee = _PartFrac.parse(breakEvenFeeRaw);
        final _PartFrac netMargin = fee - bExact;
        final String feeStr = _fmtCoeff(fee);

        if (netMargin.toDouble <= 0) {
          followUpWorkings.addAll([
            '',
            '\\textbf{Step $nextStepNum (Break-Even Check — Fee = $feeStr per unit):}',
            '\\text{Since Fee } ($feeStr) \\le \\text{ Variable Cost } ($bStr), \\text{ revenue cannot cover the fixed cost } $aStr.',
          ]);
          followUpSteps.add(
            PartialVarStep(
              title: 'Step $nextStepNum: Break-Even Check (Fee = \$$feeStr\$)',
              description:
              '• Each unit brings in \$$feeStr\$, which is **less than or equal to** the variable cost per unit (\$$bStr\$). That means it can never pay off the fixed cost (\$$aStr\$)!',
              mathLinesLaTeX: ['$feeStr \\le $bStr \\implies \\text{Cannot Break Even}'],
            ),
          );
          finalAnswers['Break-Even ($vX)'] = '\\text{Not Profitable}';
        } else {
          final _PartFrac exactMin = aExact / netMargin;
          final int leastWhole = exactMin.toDouble.ceil();
          final bool neededRoundUp = !exactMin.isInt;
          final List<String> beLines = [
            '\\text{No-Loss Rule: Total Revenue } \\ge \\text{ Total Cost}',
            '$feeStr$vX \\ge $aStr + $bStr$vX',
            '$feeStr$vX - $bStr$vX \\ge $aStr',
            '${_fmtCoeff(netMargin)}$vX \\ge $aStr',
            '$vX \\ge \\frac{$aStr}{${_fmtCoeff(netMargin)}} = ${_cleanDouble(exactMin.toDouble, maxDec: 2)}',
            '\\therefore \\; \\text{Least whole number without loss} = \\mathbf{$leastWhole}',
          ];
          followUpWorkings.addAll([
            '',
            '\\textbf{Step $nextStepNum (WAEC Break-Even Inequality — Unit Fee = $feeStr):}',
            ...beLines,
          ]);
          followUpSteps.add(
            PartialVarStep(
              title: 'Step $nextStepNum: Break-Even Inequality (Run Without Loss)',
              description:
              '• **Real-Life Logic:** To run *without making a loss*, Total Money Collected (**\$$feeStr$vX\$**) must be **greater than or equal to (\$\\ge\$)** Total Cost (**\$$aStr + $bStr$vX\$**).\n'
                  '• Subtract \$$bStr$vX\$ from both sides: every unit leaves a net contribution of **\$${_fmtCoeff(netMargin)}\$** toward paying off the fixed cost **\$$aStr\$**.\n'
                  '• Divide by \$${_fmtCoeff(netMargin)}\$ to get \$$vX \\ge ${_cleanDouble(exactMin.toDouble, maxDec: 2)}\$.'
                  '${neededRoundUp ? '\n• **Watch Out!** Always round **UP** (never down!) to the next whole number (**$leastWhole**), because ${leastWhole - 1} would still leave a tiny loss!' : '\n• Since $leastWhole is already an exact whole number, the minimum required is **$leastWhole**!'}',
              mathLinesLaTeX: beLines,
            ),
          );
          finalAnswers['Least $vX (No Loss)'] = '\\mathbf{$leastWhole}';
        }
      }

      return PartialVarResult(
        modelType: modelType,
        finalAnswersLaTeX: finalAnswers,
        workingsLaTeX: [
          '\\textbf{Step 1: State the Partial Variation Model (Two Constants } a \\text{ and } b\\textbf{)}',
          '\\mathbf{$genModelLaTeX}',
          '',
          '\\textbf{Step 2: Substitute Both Given Clues to Form Simultaneous Equations}',
          ...formEqLines,
          '',
          '\\textbf{Step 3: Eliminate } a \\textbf{ to Solve for } b',
          ...elimLinesLaTeX,
          '',
          '\\textbf{Step 4: Back-Substitute } b = $bStr \\textbf{ to Find } a \\textbf{ \\& Verify in Eq. (2)}',
          ...backSubLinesLaTeX,
          '',
          '\\textbf{Step 5: State the Connecting Formula (Law)}',
          '\\therefore \\; \\mathbf{$lawLaTeX}',
          ...followUpWorkings,
        ],
        steps: [
          PartialVarStep(
            title: 'Step 1: Translate Partial Variation Into a Two-Constant Equation (\$a\$ and \$b\$)',
            description:
            '• **What makes Partial Variation special?** Unlike direct or inverse variation, \$$vY\$ is built by **adding TWO separate parts together**: it is $modelDescPlain.\n'
                '• $realLifeHint\n'
                '• Because there are **TWO unknown constants** (**\$a\$** and **\$b\$**), we always need **TWO given clues** (data pairs) to solve for them simultaneously!',
            mathLinesLaTeX: ['\\mathbf{$genModelLaTeX}'],
          ),
          PartialVarStep(
            title: 'Step 2: Plug In Both Given Clues to Form Equations (1) & (2)',
            description:
            '• **Clue 1:** Replace \$$vX\$ with \$$x1RawDisp\$ and \$$vY\$ with \$$y1Disp\$ to build **Equation (1)**.\n'
                '• **Clue 2:** Replace \$$vX\$ with \$$x2RawDisp\$ and \$$vY\$ with \$$y2Disp\$ to build **Equation (2)**.'
                '${(x1.isMixed || x2.isMixed) ? '\n• **Convert Mixed Fractions First:** Always turn mixed numbers into improper fractions before solving!' : ''}'
                '${(modelType == 1 || modelType == 3) ? '\n• **BODMAS First:** Evaluate the squares (\$${x1.toLaTeX()}^2 = ${c12.toLaTeX()}\$ and \$${x2.toLaTeX()}^2 = ${c22.toLaTeX()}\$) so each equation looks clean!' : ''}',
            mathLinesLaTeX: formEqLines,
          ),
          PartialVarStep(
            title: 'Step 3: Eliminate Constant \$a\$ to Solve for Constant \$b\$',
            description: elimPlain,
            mathLinesLaTeX: elimLinesLaTeX,
          ),
          PartialVarStep(
            title: 'Step 4: Back-Substitute \$b = $bStr\$ to Find \$a\$ & Verify in Eq. (2)',
            description:
            '• Now that we know **\$b = $bStr\$**, plug it back into **Equation (1)** so only **\$a\$** is left!\n'
                '• Evaluate the \$b\$-term first (\$${_fmtCoeff(bTerm1)}\$), then move it to the other side using the **Balance Scale Rule** to get **\$a = $aStr\$**.\n'
                '• **Smart Exam Habit (Double-Check!):** Always test your values (\$a = $aStr\$, \$b = $bStr\$) inside **Equation (2)** — getting \$${y2.toLaTeX()}\$ proves 100% that both constants are right!',
            mathLinesLaTeX: backSubLinesLaTeX,
          ),
          PartialVarStep(
            title: 'Step 5: Write the Final Connecting Law',
            description:
            '• Plug **\$a = $aStr\$** and **\$b = $bStr\$** back into the original model \$$genModelLaTeX\$ to get the formula connecting \$$vY\$ and \$$vX\$!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{$lawLaTeX}'],
          ),
          ...followUpSteps,
        ],
        canvasData: PartialVarCanvasData(
          modelType: modelType,
          varY: vY,
          varX: vX,
          aVal: aExact.toDouble,
          bVal: bExact.toDouble,
          x1: x1.toDouble,
          y1: y1.toDouble,
          x2: x2.toDouble,
          y2: y2.toDouble,
          x3: plottedX3,
          y3: plottedY3,
          headerLaTeX: '\\text{Partial Variation Curve: } $lawLaTeX',
          subHeaderLaTeX:
          'a = \\mathbf{$aStr}, \\quad b = \\mathbf{$bStr} \\quad | \\quad \\text{Both Equations Verified } \\checkmark',
          card1Title: 'Constant a',
          card1LaTeX: '\\mathbf{$aStr}',
          card2Title: 'Constant b',
          card2LaTeX: '\\mathbf{$bStr}',
          card3Title: 'Law',
          card3LaTeX: '\\mathbf{$lawLaTeX}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$lawLaTeX}',
        ),
      );
    } catch (e) {
      return PartialVarResult.error(
        modelType: modelType,
        message: e is FormatException
            ? e.message
            : 'Please check your partial variation data pairs and try again.',
      );
    }
  }
}