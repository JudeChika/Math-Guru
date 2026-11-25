import 'dart:math' as math;
import 'partial_variation_models.dart';

/// Exact Rational Number helper for partial variation simultaneous equations (mixed fractions & decimals supported).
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
    final String s = raw.trim().replaceAll('−', '-').replaceAll(',', '');
    if (s.isEmpty) throw const FormatException('Empty numerical value.');

    final RegExp mixedReg = RegExp(r'^([+-]?\d+)\s+(\d+)\s*/\s*(\d+)$');
    final Match? mm = mixedReg.firstMatch(s);
    if (mm != null) {
      final int w = int.parse(mm.group(1)!);
      final int n = int.parse(mm.group(2)!);
      final int d = int.parse(mm.group(3)!);
      final int sign = w < 0 ? -1 : 1;
      return _PartFrac.from(sign * (w.abs() * d + n), d);
    }

    final RegExp fracReg = RegExp(r'^([+-]?\d+)\s*/\s*(\d+)$');
    final Match? fm = fracReg.firstMatch(s);
    if (fm != null) {
      return _PartFrac.from(int.parse(fm.group(1)!), int.parse(fm.group(2)!));
    }

    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0]) * d + int.parse(p[1]);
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
        throw FormatException('$vX cannot be 0 in inverse partial variation (a + b/$vX).');
      }
      if (modelType == 3 && (x1.isZero || x2.isZero)) {
        throw FormatException(
          'Both $vX values must be non-zero for y = a$vX + b$vX².',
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
      final String aAbsStr = _fmtCoeff(aExact.abs());
      final String bAbsStr = _fmtCoeff(bExact.abs());

      // General model formula string
      String genModelLaTeX;
      String modelDescPlain;
      if (modelType == 0) {
        genModelLaTeX = '$vY = a + b$vX';
        modelDescPlain = 'partly constant (\$a\$) and partly varies directly as \$$vX\$ (\$b$vX\$)';
      } else if (modelType == 1) {
        genModelLaTeX = '$vY = a + b${vX}^2';
        modelDescPlain = 'partly constant (\$a\$) and partly varies as the square of \$$vX\$ (\$b${vX}^2\$)';
      } else if (modelType == 2) {
        genModelLaTeX = '$vY = a + \\frac{b}{$vX}';
        modelDescPlain = 'partly constant (\$a\$) and partly varies inversely as \$$vX\$ (\$\\frac{b}{$vX}\$)';
      } else {
        genModelLaTeX = '$vY = a$vX + b${vX}^2';
        modelDescPlain = 'partly varies directly as \$$vX\$ (\$a$vX\$) and partly as \$${vX}^2\$ (\$b${vX}^2\$)';
      }

      // Solved Connecting Formula
      String lawLaTeX;
      if (modelType == 0) {
        lawLaTeX = '$vY = $aStr ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}$vX';
      } else if (modelType == 1) {
        lawLaTeX = '$vY = $aStr ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}${vX}^2';
      } else if (modelType == 2) {
        lawLaTeX = '$vY = $aStr ${bExact.isNeg ? '-' : '+'} \\frac{$bAbsStr}{$vX}';
      } else {
        lawLaTeX = '$vY = $aStr$vX ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}${vX}^2';
      }

      // Build Equation (1) & Equation (2) and Explicit Elimination Workings (Zero Skipped Steps!)
      final String eq1LaTeX = modelType == 2
          ? '${y1.toLaTeX()} = a + \\frac{b}{${x1.toLaTeX()}} \\qquad \\text{--- (1)}'
          : (modelType == 3
          ? '${y1.toLaTeX()} = ${c11.toLaTeX()}a + ${c12.toLaTeX()}b \\qquad \\text{--- (1)}'
          : '${y1.toLaTeX()} = a + ${_fmtCoeff(c12)}b \\qquad \\text{--- (1)}');
      final String eq2LaTeX = modelType == 2
          ? '${y2.toLaTeX()} = a + \\frac{b}{${x2.toLaTeX()}} \\qquad \\text{--- (2)}'
          : (modelType == 3
          ? '${y2.toLaTeX()} = ${c21.toLaTeX()}a + ${c22.toLaTeX()}b \\qquad \\text{--- (2)}'
          : '${y2.toLaTeX()} = a + ${_fmtCoeff(c22)}b \\qquad \\text{--- (2)}');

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
          '\\text{Subtract Eq. (3) from Eq. (4) to eliminate } a:',
          '(${_fmtCoeff(r2)} - ${_fmtCoeff(r1)}) = (a - a) + (${x2.toLaTeX()} - ${x1.toLaTeX()})b',
          '${_fmtCoeff(diffR)} = ${_fmtCoeff(diffX)}b \\implies b = \\frac{${_fmtCoeff(diffR)}}{${_fmtCoeff(diffX)}} = \\mathbf{$bStr}',
        ]);
        elimPlain =
        '• Divide Eq. (1) by \$${x1.toLaTeX()}\$ and Eq. (2) by \$${x2.toLaTeX()}\$ so both have \$1a\$, then subtract to eliminate \$a\$ and find \$b = $bStr\$.';
      } else {
        // Direct subtraction: Eq (2) - Eq (1) eliminates constant a immediately!
        final _PartFrac diffY = y2 - y1;
        final _PartFrac diffC = c22 - c12;
        elimLinesLaTeX.addAll([
          '\\text{Subtract Equation (1) from Equation (2) to eliminate } a:',
          '(${y2.toLaTeX()} - ${y1.toLaTeX()}) = (a - a) + \\left(${c22.toLaTeX()} - ${c12.toLaTeX()}\\right)b',
          '${diffY.toLaTeX()} = ${diffC.toLaTeX()}b',
          'b = \\frac{${diffY.toLaTeX()}}{${diffC.toLaTeX()}} = \\mathbf{$bStr}${!bExact.isInt ? ' \\; (${bExact.toLaTeX()})' : ''}',
        ]);
        elimPlain =
        '• Subtract Equation (1) from Equation (2): \$a - a = 0\$, leaving \$${diffY.toLaTeX()} = ${diffC.toLaTeX()}b\$. Divide both sides by \$${diffC.toLaTeX()}\$ to obtain \$b = $bStr\$.';
      }

      // Back-substitution into Equation (1) + Independent Verification in Equation (2)!
      final _PartFrac bTerm1 = c12 * bExact;
      final _PartFrac checkY2 = (c21 * aExact) + (c22 * bExact);
      final List<String> backSubLinesLaTeX = [
        '\\text{Substitute } b = $bStr \\text{ into Equation (1):}',
        if (modelType == 3) ...[
          '${y1.toLaTeX()} = ${c11.toLaTeX()}a + (${c12.toLaTeX()})($bStr)',
          '${y1.toLaTeX()} = ${c11.toLaTeX()}a + ${_fmtCoeff(bTerm1)} \\implies ${c11.toLaTeX()}a = ${_fmtCoeff(y1 - bTerm1)}',
          'a = \\frac{${_fmtCoeff(y1 - bTerm1)}}{${c11.toLaTeX()}} = \\mathbf{$aStr}',
        ] else ...[
          '${y1.toLaTeX()} = a + (${c12.toLaTeX()})($bStr)',
          '${y1.toLaTeX()} = a ${bTerm1.isNeg ? '- ${_fmtCoeff(bTerm1.abs())}' : '+ ${_fmtCoeff(bTerm1)}'}',
          'a = ${y1.toLaTeX()} ${bTerm1.isNeg ? '+ ${_fmtCoeff(bTerm1.abs())}' : '- ${_fmtCoeff(bTerm1)}'} = \\mathbf{$aStr}',
        ],
        '\\text{Verify in Equation (2): } (${c21.toLaTeX()})($aStr) + (${c22.toLaTeX()})($bStr) = \\mathbf{${_fmtCoeff(checkY2)}} = ${y2.toLaTeX()} \\quad \\checkmark',
      ];

      final Map<String, String> finalAnswers = {
        'Constant a': '\\mathbf{a = $aStr}${!aExact.isInt ? ' \\; (${aExact.toLaTeX()})' : ''}',
        'Constant b': '\\mathbf{b = $bStr}${!bExact.isInt ? ' \\; (${bExact.toLaTeX()})' : ''}',
        'Connecting Law': '\\mathbf{$lawLaTeX}',
      };

      final List<String> followUpWorkings = [];
      final List<PartialVarStep> followUpSteps = [];
      double? plottedX3;
      double? plottedY3;

      // Optional Forward Query: Find y when x = x3
      if (queryXRaw.trim().isNotEmpty) {
        final _PartFrac x3 = _PartFrac.parse(queryXRaw);
        if (modelType == 2 && x3.isZero) {
          throw FormatException('Query $vX cannot be 0 in $vY = a + b/$vX.');
        }
        final _PartFrac y3Rat = (f1(x3) * aExact) + (f2(x3) * bExact);
        final String y3Str = _fmtCoeff(y3Rat);
        plottedX3 = x3.toDouble;
        plottedY3 = y3Rat.toDouble;

        final List<String> q1Lines = [
          '\\text{Substitute } $vX = ${x3.toLaTeX()} \\text{ into } $lawLaTeX:',
          '$vY = (${f1(x3).toLaTeX()})($aStr) + (${f2(x3).toLaTeX()})($bStr)',
          '$vY = ${_fmtCoeff(f1(x3) * aExact)} ${(f2(x3) * bExact).isNeg ? '- ${_fmtCoeff((f2(x3) * bExact).abs())}' : '+ ${_fmtCoeff(f2(x3) * bExact)}'} = \\mathbf{$y3Str}',
        ];
        followUpWorkings.addAll([
          '',
          '\\textbf{Forward Query: Find } $vY \\textbf{ when } $vX = ${x3.toLaTeX()}',
          ...q1Lines,
        ]);
        followUpSteps.add(PartialVarStep(
          title: 'Step 5 (Forward): Find \$$vY\$ When \$$vX = ${x3.toLaTeX()}\$',
          description:
          '• Substitute \$$vX = ${x3.toLaTeX()}\$ into our connecting formula \$$lawLaTeX\$ to obtain \$$vY = $y3Str\$.',
          mathLinesLaTeX: q1Lines,
        ));
        finalAnswers['$vY when $vX = ${x3.toLaTeX()}'] = '\\mathbf{$y3Str}';
      }

      // Optional Reverse Query: Find x when y = y3
      if (queryYRaw.trim().isNotEmpty) {
        final _PartFrac y3 = _PartFrac.parse(queryYRaw);
        final List<String> q2Lines = [];
        String x3Display = '';

        if (modelType == 0) {
          final _PartFrac diff = y3 - aExact;
          final _PartFrac x3Rat = diff / bExact;
          x3Display = x3Rat.isInt
              ? x3Rat.toLaTeX()
              : '${x3Rat.toMixedLaTeX()} \\; (${_cleanDouble(x3Rat.toDouble, maxDec: 3)})';
          plottedX3 ??= x3Rat.toDouble;
          plottedY3 ??= y3.toDouble;
          q2Lines.addAll([
            '${_fmtCoeff(y3)} = $aStr ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}$vX',
            '${_fmtCoeff(diff)} = $bStr$vX \\implies $vX = \\frac{${_fmtCoeff(diff)}}{$bStr} = \\mathbf{$x3Display}',
          ]);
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
            '${_fmtCoeff(y3)} = $aStr ${bExact.isNeg ? '- $bAbsStr' : '+ $bAbsStr'}${vX}^2',
            '${vX}^2 = \\frac{${_fmtCoeff(diff)}}{$bStr} = \\mathbf{${_fmtCoeff(x3Sq)}}',
            '$vX = \\sqrt{${_fmtCoeff(x3Sq)}} = \\mathbf{$x3Display}',
          ]);
        } else if (modelType == 2) {
          final _PartFrac diff = y3 - aExact;
          if (diff.isZero) {
            throw FormatException('$vY cannot equal the horizontal asymptote a = $aStr.');
          }
          final _PartFrac x3Rat = bExact / diff;
          x3Display = _fmtCoeff(x3Rat);
          plottedX3 ??= x3Rat.toDouble;
          plottedY3 ??= y3.toDouble;
          q2Lines.addAll([
            '${_fmtCoeff(y3)} = $aStr + \\frac{$bStr}{$vX} \\implies ${_fmtCoeff(diff)} = \\frac{$bStr}{$vX}',
            '$vX = \\frac{$bStr}{${_fmtCoeff(diff)}} = \\mathbf{$x3Display}',
          ]);
        } else {
          // Model 3: b*x^2 + a*x - y3 = 0 (Quadratic formula!)
          final double qa = bExact.toDouble;
          final double qb = aExact.toDouble;
          final double qc = -y3.toDouble;
          final double disc = qb * qb - 4 * qa * qc;
          if (disc < 0) {
            throw const FormatException('No real root for the given target y.');
          }
          final double r1 = (-qb + math.sqrt(disc)) / (2 * qa);
          final double r2 = (-qb - math.sqrt(disc)) / (2 * qa);
          final double posRoot = r1 >= 0 ? r1 : r2;
          x3Display = _cleanDouble(posRoot, maxDec: 3);
          plottedX3 ??= posRoot;
          plottedY3 ??= y3.toDouble;
          q2Lines.addAll([
            '$bStr${vX}^2 + $aStr$vX - ${_fmtCoeff(y3)} = 0',
            '$vX = \\frac{-($aStr) \\pm \\sqrt{($aStr)^2 - 4($bStr)(-${_fmtCoeff(y3)})}}{2($bStr)} \\implies $vX = \\mathbf{$x3Display}',
          ]);
        }

        followUpWorkings.addAll([
          '',
          '\\textbf{Reverse Query: Find } $vX \\textbf{ when } $vY = ${_fmtCoeff(y3)}',
          ...q2Lines,
        ]);
        followUpSteps.add(PartialVarStep(
          title:
          'Step ${5 + followUpSteps.length} (Reverse): Find \$$vX\$ When \$$vY = ${_fmtCoeff(y3)}\$',
          description:
          '• Substitute \$$vY = ${_fmtCoeff(y3)}\$ into \$$lawLaTeX\$ and solve algebraically for \$$vX\$.',
          mathLinesLaTeX: q2Lines,
        ));
        finalAnswers['$vX when $vY = ${_fmtCoeff(y3)}'] = '\\mathbf{$x3Display}';
      }

      // Optional WAEC Break-Even Inequality Solver (Model 0: Fee*x >= a + b*x)
      if (modelType == 0 && breakEvenFeeRaw.trim().isNotEmpty) {
        final _PartFrac fee = _PartFrac.parse(breakEvenFeeRaw);
        final _PartFrac netMargin = fee - bExact;
        if (netMargin.toDouble <= 0) {
          followUpWorkings.addAll([
            '',
            '\\textbf{Break-Even Check (Fee = ${_fmtCoeff(fee)} per unit):}',
            '\\text{Since Fee } (${_fmtCoeff(fee)}) \\le \\text{ Variable Cost } ($bStr), \\text{ revenue cannot cover the fixed cost } $aStr.',
          ]);
          finalAnswers['Break-Even ($vX)'] = '\\text{Not Profitable}';
        } else {
          final _PartFrac exactMin = aExact / netMargin;
          final int leastWhole = exactMin.toDouble.ceil();
          final List<String> beLines = [
            '\\text{For no loss: Total Revenue } \\ge \\text{ Total Cost}',
            '${_fmtCoeff(fee)}$vX \\ge $aStr + $bStr$vX',
            '(${_fmtCoeff(fee)} - $bStr)$vX \\ge $aStr \\implies ${_fmtCoeff(netMargin)}$vX \\ge $aStr',
            '$vX \\ge \\frac{$aStr}{${_fmtCoeff(netMargin)}} = ${_cleanDouble(exactMin.toDouble, maxDec: 2)}',
            '\\therefore \\; \\text{Least whole number without loss} = \\mathbf{$leastWhole}',
          ];
          followUpWorkings.addAll([
            '',
            '\\textbf{WAEC Break-Even Analysis (Unit Fee = ${_fmtCoeff(fee)}):}',
            ...beLines,
          ]);
          followUpSteps.add(PartialVarStep(
            title: 'Step ${5 + followUpSteps.length}: Break-Even Inequality (Run Without Loss)',
            description:
            '• Set Total Revenue \$\\ge\$ Total Cost (\$${_fmtCoeff(fee)}$vX \\ge $aStr + $bStr$vX\$), solve for \$$vX\$, and round UP to the nearest whole number (**$leastWhole**).',
            mathLinesLaTeX: beLines,
          ));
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
          '\\textbf{Step 2: Substitute Both Given Pairs to Form Simultaneous Equations}',
          eq1LaTeX,
          eq2LaTeX,
          '',
          '\\textbf{Step 3: Eliminate } a \\textbf{ to Solve for } b',
          ...elimLinesLaTeX,
          '',
          '\\textbf{Step 4: Substitute } b = $bStr \\textbf{ Back to Find } a \\textbf{ \\& Verify in Eq. (2)}',
          ...backSubLinesLaTeX,
          '',
          '\\textbf{Connecting Law: } \\mathbf{$lawLaTeX}',
          ...followUpWorkings,
        ],
        steps: [
          PartialVarStep(
            title: 'Step 1: Translate the Partial Variation Sentence into an Equation',
            description:
            '• Because \$$vY\$ is $modelDescPlain, write \$$genModelLaTeX\$ where \$a\$ and \$b\$ are constants to be determined.',
            mathLinesLaTeX: [genModelLaTeX],
          ),
          PartialVarStep(
            title: 'Step 2: Substitute Both Given Data Pairs to Form Equations (1) & (2)',
            description:
            '• Pair 1: \$($vX = ${x1.toLaTeX()}, \\; $vY = ${y1.toLaTeX()})\$ → Eq. (1).\n'
                '• Pair 2: \$($vX = ${x2.toLaTeX()}, \\; $vY = ${y2.toLaTeX()})\$ → Eq. (2).',
            mathLinesLaTeX: [eq1LaTeX, eq2LaTeX],
          ),
          PartialVarStep(
            title: 'Step 3: Eliminate Constant \$a\$ to Find Constant \$b\$',
            description: elimPlain,
            mathLinesLaTeX: elimLinesLaTeX,
          ),
          PartialVarStep(
            title: 'Step 4: Back-Substitute \$b = $bStr\$ to Find \$a\$ & Verify in Eq. (2)',
            description:
            '• Substitute \$b = $bStr\$ into Equation (1) to get \$a = $aStr\$, verify both constants in Equation (2), and write the final connecting law \$$lawLaTeX\$.',
            mathLinesLaTeX: [...backSubLinesLaTeX, '\\therefore \\; \\mathbf{$lawLaTeX}'],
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