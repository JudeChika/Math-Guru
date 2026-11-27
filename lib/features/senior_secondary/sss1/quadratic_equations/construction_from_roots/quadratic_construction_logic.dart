import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import '../construction_from_roots/quadratic_construction_models.dart';

/// Exact Rational Number helper for integer, fractional, and mixed-number roots
/// (e.g. -2/5, 1/3, -1 1/2, 3 1/2, 2/7) with zero rounding errors.
class _QcFrac {
  final int num;
  final int den;

  const _QcFrac(this.num, [this.den = 1]);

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

  factory _QcFrac.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _QcFrac(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _QcFrac(sign * (an ~/ g), ad ~/ g);
  }

  factory _QcFrac.parse(String raw) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(',', '').trim();
    if (s.isEmpty) throw const FormatException('Please enter a value for the root.');

    // Mixed fraction e.g. "-1 1/2" or "3 1/2"
    final RegExp mixedReg = RegExp(r'^([+-]?\d+)\s+(\d+)\s*/\s*(\d+)$');
    final Match? mm = mixedReg.firstMatch(s);
    if (mm != null) {
      final int w = int.parse(mm.group(1)!);
      final int n = int.parse(mm.group(2)!);
      final int d = int.parse(mm.group(3)!);
      final int sign = w < 0 ? -1 : 1;
      return _QcFrac.from(sign * (w.abs() * d + n), d);
    }

    // Simple fraction e.g. "-2/5" or "1/3"
    final RegExp fracReg = RegExp(r'^([+-]?\d+)\s*/\s*(\d+)$');
    final Match? fm = fracReg.firstMatch(s);
    if (fm != null) {
      return _QcFrac.from(int.parse(fm.group(1)!), int.parse(fm.group(2)!));
    }

    // Decimal e.g. "0.5" or "-1.5"
    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0].isEmpty ? '0' : p[0]) * d + int.parse(p[1]);
      return _QcFrac.from(neg ? -n : n, d);
    }

    return _QcFrac.from(int.parse(s), 1);
  }

  _QcFrac operator +(_QcFrac o) =>
      _QcFrac.from(num * o.den + o.num * den, den * o.den);
  _QcFrac operator -(_QcFrac o) =>
      _QcFrac.from(num * o.den - o.num * den, den * o.den);
  _QcFrac operator *(_QcFrac o) => _QcFrac.from(num * o.num, den * o.den);
  _QcFrac operator -() => _QcFrac(-num, den);
  _QcFrac abs() => _QcFrac(num.abs(), den);

  bool get isZero => num == 0;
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

class QuadraticConstructionLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<QuadConstructPreset> examPresets = [
    QuadConstructPreset(
      chipLabel: "Integer Roots: 5 and −8 (in y)",
      mode: 0,
      varLetter: "y",
      root1: "5",
      root2: "-8",
    ),
    QuadConstructPreset(
      chipLabel: "Fractional Roots: −2/5 and 1/3 (in t)",
      mode: 0,
      varLetter: "t",
      root1: "-2/5",
      root2: "1/3",
    ),
    QuadConstructPreset(
      chipLabel: "Integer Roots: −2 and +3",
      mode: 0,
      varLetter: "x",
      root1: "-2",
      root2: "3",
    ),
    QuadConstructPreset(
      chipLabel: "Both Negative Fractions: −1/3 and −2/3",
      mode: 0,
      varLetter: "x",
      root1: "-1/3",
      root2: "-2/3",
    ),
    QuadConstructPreset(
      chipLabel: "Mixed Fraction & Zero: −1 1/2 and 0",
      mode: 0,
      varLetter: "x",
      root1: "-1 1/2",
      root2: "0",
    ),
    QuadConstructPreset(
      chipLabel: "Opposite Fractions: +1/2 and −1/2",
      mode: 0,
      varLetter: "x",
      root1: "1/2",
      root2: "-1/2",
    ),
    QuadConstructPreset(
      chipLabel: "Mixed & Simple Fraction: 3 1/2 and 2/7",
      mode: 0,
      varLetter: "x",
      root1: "3 1/2",
      root2: "2/7",
    ),
    QuadConstructPreset(
      chipLabel: "Repeated Root: −2/5 twice",
      mode: 0,
      varLetter: "x",
      root1: "-2/5",
      root2: "-2/5",
      isRepeated: true,
    ),
    QuadConstructPreset(
      chipLabel: "Conjugate Surds: (3 + √5) and (3 − √5)",
      mode: 1,
      varLetter: "x",
      w1: "3",
      s1: "+",
      c1: "1",
      rad1: "5",
      w2: "3",
      s2: "-",
      c2: "1",
      rad2: "5",
    ),
    QuadConstructPreset(
      chipLabel: "Simple Surds: √3 and √5",
      mode: 1,
      varLetter: "x",
      w1: "0",
      s1: "+",
      c1: "1",
      rad1: "3",
      w2: "0",
      s2: "+",
      c2: "1",
      rad2: "5",
    ),
  ];

  static String _intTermLaTeX(int c, String sym, {bool isFirst = true}) {
    if (c == 0) return '';
    final String sign = c < 0 ? (isFirst ? '-' : ' - ') : (isFirst ? '' : ' + ');
    final int ac = c.abs();
    if (sym.isEmpty) return '$sign$ac';
    if (ac == 1) return '$sign$sym';
    return '$sign$ac$sym';
  }

  static String _intQuadLaTeX(int a, int b, int c, String v) {
    final StringBuffer sb = StringBuffer();
    bool first = true;
    if (a != 0) {
      sb.write(_intTermLaTeX(a, '${v}^2', isFirst: first));
      first = false;
    }
    if (b != 0) {
      sb.write(_intTermLaTeX(b, v, isFirst: first));
      first = false;
    }
    if (c != 0) {
      sb.write(_intTermLaTeX(c, '', isFirst: first));
      first = false;
    }
    return '${first ? '0' : sb.toString()} = 0';
  }

  static String _linearFactorLaTeX(int q, int negP, String v) {
    // Represents (q*v + negP)
    final String t1 = _intTermLaTeX(q, v, isFirst: true);
    final String t2 = _intTermLaTeX(negP, '', isFirst: t1.isEmpty);
    return '$t1$t2';
  }

  /// Simplifies √n into (outFactor, insideRadicand), e.g. √12 -> (2, 3), √16 -> (4, 1).
  static ({int out, int inside}) _simplifySqrt(int n) {
    if (n <= 0) return (out: 0, inside: 1);
    int out = 1;
    int rem = n;
    for (int d = 2; d * d <= rem; d++) {
      while (rem % (d * d) == 0) {
        out *= d;
        rem ~/= (d * d);
      }
    }
    return (out: out, inside: rem);
  }

  static String _formatSurdTerm(int whole, int coeff, int rad) {
    final bool hasW = whole != 0;
    final bool hasS = coeff != 0 && rad > 1;
    final int effWhole = rad == 1 ? (whole + coeff) : whole;
    if (!hasS) return '$effWhole';

    final String sSign = coeff < 0 ? (hasW ? ' - ' : '-') : (hasW ? ' + ' : '');
    final int ac = coeff.abs();
    final String surdPart = ac == 1 ? '\\sqrt{$rad}' : '$ac\\sqrt{$rad}';
    return hasW ? '$whole$sSign$surdPart' : '$sSign$surdPart';
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static QuadConstructResult solveRational({
    required String varLetterRaw,
    required String root1Raw,
    required String root2Raw,
    bool isRepeated = false,
  }) {
    try {
      final String v =
      varLetterRaw.trim().isEmpty ? 'x' : varLetterRaw.trim()[0];
      final _QcFrac u = _QcFrac.parse(root1Raw);
      final _QcFrac w = isRepeated ? u : _QcFrac.parse(root2Raw);

      final String uRawDisp = u.isMixed ? u.toMixedLaTeX() : u.toLaTeX();
      final String wRawDisp = w.isMixed ? w.toMixedLaTeX() : w.toLaTeX();
      final String uImp = u.toLaTeX();
      final String wImp = w.toLaTeX();

      // -----------------------------------------------------------------------
      // COMPUTE EXACT FINAL INTEGER EQUATION: A·v² + B·v + C = 0
      // From (q1·v - p1)(q2·v - p2) = 0 where u = p1/q1, w = p2/q2 (q1, q2 > 0)
      // -----------------------------------------------------------------------
      final int p1 = u.num;
      final int q1 = u.den;
      final int p2 = w.num;
      final int q2 = w.den;

      final int aRaw = q1 * q2;
      final int bRaw = -(q1 * p2 + q2 * p1);
      final int cRaw = p1 * p2;

      final int gAll = _QcFrac.gcd(_QcFrac.gcd(aRaw, bRaw), cRaw);
      final int A = aRaw ~/ gAll;
      final int B = bRaw ~/ gAll;
      final int C = cRaw ~/ gAll;

      final String finalEqLaTeX = _intQuadLaTeX(A, B, C, v);

      // Sum and Product exact fractions
      final _QcFrac sumFrac = u + w;
      final _QcFrac prodFrac = u * w;
      final _QcFrac negSumFrac = -sumFrac;

      final String f1Inner = _linearFactorLaTeX(q1, -p1, v);
      final String f2Inner = _linearFactorLaTeX(q2, -p2, v);
      final String prodBrackets = u.isZero && w.isZero
          ? '${v}^2 = 0'
          : (u.isZero
          ? '$v($f2Inner) = 0'
          : (w.isZero
          ? '$v($f1Inner) = 0'
          : '($f1Inner)($f2Inner) = 0'));

      // Explicit FOIL terms of (q1*v - p1)(q2*v - p2)
      final int foilF = q1 * q2;
      final int foilO = -q1 * p2;
      final int foilI = -p1 * q2;
      final int foilL = p1 * p2;

      final String foilLine = u.isZero
          ? '${_intTermLaTeX(q2, '${v}^2', isFirst: true)}${_intTermLaTeX(-p2, v, isFirst: false)} = 0'
          : (w.isZero
          ? '${_intTermLaTeX(q1, '${v}^2', isFirst: true)}${_intTermLaTeX(-p1, v, isFirst: false)} = 0'
          : '${_intTermLaTeX(foilF, '${v}^2', isFirst: true)}${_intTermLaTeX(foilO, v, isFirst: false)}${_intTermLaTeX(foilI, v, isFirst: false)}${_intTermLaTeX(foilL, '', isFirst: false)} = 0');

      final List<QuadConstructStep> steps = [];
      int stepNo = 1;

      // -----------------------------------------------------------------------
      // METHOD 1: REVERSE FACTORISATION (WORKING BACKWARDS FROM THE ROOTS)
      // -----------------------------------------------------------------------
      final List<String> m1Step1Lines = [
        if (u.isMixed) '\\text{Convert Root 1: } ${u.mixedToImproperStepsLaTeX()}',
        if (!isRepeated && w.isMixed)
          '\\text{Convert Root 2: } ${w.mixedToImproperStepsLaTeX()}',
        '\\text{Either } $v = $uImp \\quad \\text{or} \\quad $v = $wImp',
      ];

      final List<String> m1ClearLines = [];
      if (!u.isInt || !w.isInt) {
        if (!u.isInt) {
          m1ClearLines.add(
            '\\text{From } $v = $uImp: \\; \\text{multiply by } $q1 \\implies $q1$v = $p1 \\implies $f1Inner = 0',
          );
        } else {
          m1ClearLines.add(
            '\\text{From } $v = $uImp \\implies $f1Inner = 0',
          );
        }
        if (!w.isInt) {
          m1ClearLines.add(
            '\\text{From } $v = $wImp: \\; \\text{multiply by } $q2 \\implies $q2$v = $p2 \\implies $f2Inner = 0',
          );
        } else {
          m1ClearLines.add(
            '\\text{From } $v = $wImp \\implies $f2Inner = 0',
          );
        }
      } else {
        m1ClearLines.add(
          '\\text{Either } $f1Inner = 0 \\quad \\text{or} \\quad $f2Inner = 0',
        );
      }

      steps.add(
        QuadConstructStep(
          title: 'Step $stepNo (Method 1 — Reverse Factorisation): Turn Each Root Into a Zero Factor',
          description:
          '• **Big Idea:** Constructing an equation from its roots is just **running factorisation in reverse**! Start with \$$v = $uRawDisp\$ or \$$v = $wRawDisp\$.'
              '${(u.isMixed || w.isMixed) ? '\n• First convert any **mixed number** into an **improper fraction** so it is easy to work with.' : ''}'
              '${(!u.isInt || !w.isInt) ? '\n• **Smart Fraction Trick (No Messy Fractions!):** Multiply each root equation by its denominator FIRST before moving the number across to the LHS — this gives clean whole-number brackets right away!' : '\n• Move each number across to the LHS (flipping its sign!) so each mini-equation equals **0**.'}',
          mathLinesLaTeX: [...m1Step1Lines, ...m1ClearLines],
        ),
      );
      stepNo++;

      final String foilDesc = (u.isZero || w.isZero)
          ? '• Multiply the single term **\$$v\$** into the bracket **\$${u.isZero ? '($f2Inner)' : '($f1Inner)'}\$** to expand cleanly!'
          : '• Multiply the two linear brackets together and set the product equal to **0**: **\$$prodBrackets\$**.\n'
          '• **Expand Using FOIL** (multiply every term in Bracket 1 by every term in Bracket 2):\n'
          '  1. **First:** \$${_intTermLaTeX(q1, v, isFirst: true)} \\times ${_intTermLaTeX(q2, v, isFirst: true)} = ${_intTermLaTeX(foilF, '${v}^2', isFirst: true)}\$\n'
          '  2. **Outer:** \$${_intTermLaTeX(q1, v, isFirst: true)} \\times (${-p2}) = ${_intTermLaTeX(foilO, v, isFirst: true)}\$\n'
          '  3. **Inner:** \$(${-p1}) \\times ${_intTermLaTeX(q2, v, isFirst: true)} = ${_intTermLaTeX(foilI, v, isFirst: true)}\$\n'
          '  4. **Last:** \$(${-p1}) \\times (${-p2}) = $foilL\$\n'
          '• Finally, combine the two middle \$$v\$-terms (**\$${_intTermLaTeX(foilO, v, isFirst: true)}${_intTermLaTeX(foilI, v, isFirst: false)} = ${_intTermLaTeX(bRaw, v, isFirst: true)}\$**)${gAll > 1 ? ' and divide through by the common factor **\$$gAll\$**' : ''}!';

      steps.add(
        QuadConstructStep(
          title: 'Step $stepNo (Method 1): Multiply the Two Brackets & Expand Using FOIL',
          description: foilDesc,
          mathLinesLaTeX: [
            prodBrackets,
            foilLine,
            if (gAll > 1) _intQuadLaTeX(aRaw, bRaw, cRaw, v),
            '\\therefore \\; \\mathbf{$finalEqLaTeX}',
          ],
        ),
      );
      stepNo++;

      // -----------------------------------------------------------------------
      // METHOD 2: SUM & PRODUCT FORMULA: v² − (u + w)v + (u × w) = 0
      // -----------------------------------------------------------------------
      final int sumLcd = _QcFrac.lcm(u.den, w.den);
      final int uScaled = u.num * (sumLcd ~/ u.den);
      final int wScaled = w.num * (sumLcd ~/ w.den);
      final int sumNumRaw = uScaled + wScaled;

      final List<String> sumLines = [
        '\\text{Sum } (u + w) = ($uImp) + ($wImp)',
        if (!u.isInt || !w.isInt) ...[
          '= \\frac{$uScaled ${wScaled < 0 ? '- ${wScaled.abs()}' : '+ $wScaled'}}{$sumLcd} = \\frac{$sumNumRaw}{$sumLcd}${sumFrac.den != sumLcd ? ' = \\mathbf{${sumFrac.toLaTeX()}}' : ''}',
        ] else
          '= \\mathbf{${sumFrac.toLaTeX()}}',
      ];

      final List<String> prodLines = [
        '\\text{Product } (u \\times w) = ($uImp) \\times ($wImp)',
        if (!u.isInt || !w.isInt)
          '= \\frac{(${u.num}) \\times (${w.num})}{${u.den} \\times ${w.den}} = \\frac{${u.num * w.num}}{${u.den * w.den}}${(u.den * w.den) != prodFrac.den ? ' = \\mathbf{${prodFrac.toLaTeX()}}' : ''}'
        else
          '= \\mathbf{${prodFrac.toLaTeX()}}',
      ];

      steps.add(
        QuadConstructStep(
          title: 'Step $stepNo (Method 2 — Sum & Product Formula): Compute Sum and Product',
          description:
          '• **The Formula:** Any quadratic with roots \$u\$ and \$w\$ obeys **\$${v}^2 - (\\text{Sum})$v + (\\text{Product}) = 0\$**!\n'
              '• **Watch the Signs in the Formula:** There is a **MINUS (−)** in front of the Sum, and a **PLUS (+)** in front of the Product.\n'
              '• Calculate the **Sum** (\$u + w\$)${(!u.isInt || !w.isInt) ? ' using LCD = **\$$sumLcd\$**' : ''} and the **Product** (\$u \\times w\$) separately first.',
          mathLinesLaTeX: [...sumLines, ...prodLines],
        ),
      );
      stepNo++;

      final String rawFormulaSub =
          '${v}^2 - \\left(${sumFrac.toLaTeX()}\\right)$v + \\left(${prodFrac.toLaTeX()}\\right) = 0';

      final StringBuffer tidyFracEq = StringBuffer('${v}^2');
      if (!negSumFrac.isZero) {
        final String s = negSumFrac.isNeg ? ' - ' : ' + ';
        final String mag =
        (negSumFrac.isInt && negSumFrac.num.abs() == 1)
            ? ''
            : negSumFrac.abs().toLaTeX();
        tidyFracEq.write('$s$mag$v');
      }
      if (!prodFrac.isZero) {
        final String s = prodFrac.isNeg ? ' - ' : ' + ';
        tidyFracEq.write('$s${prodFrac.abs().toLaTeX()}');
      }
      tidyFracEq.write(' = 0');

      final int clearLcm = _QcFrac.lcm(sumFrac.den, prodFrac.den);
      final String doubleNegNote = sumFrac.isNeg
          ? '\n• **Watch Out (Double Negative!):** Because the Sum is **negative** (**\$${sumFrac.toLaTeX()}\$**), putting it after the minus sign gives **\$-(${sumFrac.toLaTeX()}) = +${sumFrac.abs().toLaTeX()}\$**!'
          : '';
      final String clearDenNote = clearLcm > 1
          ? '\n• **Clear Fractions:** Multiply **EVERY SINGLE TERM** on both sides (including the **0** on the RHS!) by the LCM **\$$clearLcm\$** so all coefficients become clean whole numbers!'
          : '';

      steps.add(
        QuadConstructStep(
          title: 'Step $stepNo (Method 2): Substitute Into \$${v}^2 - (u + w)$v + uw = 0\$${clearLcm > 1 ? ' & Clear Fractions' : ''}',
          description:
          '• Plug Sum = **\$${sumFrac.toLaTeX()}\$** and Product = **\$${prodFrac.toLaTeX()}\$** into the formula.$doubleNegNote$clearDenNote',
          mathLinesLaTeX: [
            '${v}^2 - (u + w)$v + uw = 0',
            rawFormulaSub,
            tidyFracEq.toString(),
            if (clearLcm > 1)
              '\\text{Multiply every term by } $clearLcm: \\quad \\mathbf{$finalEqLaTeX}',
          ],
        ),
      );
      stepNo++;

      // -----------------------------------------------------------------------
      // VERIFICATION CHECK: Plug both roots back into A*v² + B*v + C = 0
      // -----------------------------------------------------------------------
      final _QcFrac chkU =
          (_QcFrac(A) * u * u) + (_QcFrac(B) * u) + _QcFrac(C);
      final _QcFrac chkW =
          (_QcFrac(A) * w * w) + (_QcFrac(B) * w) + _QcFrac(C);
      final String chkLineU =
          '\\text{Check } $v = $uImp: \\quad $A($uImp)^2 ${B >= 0 ? '+ $B' : '- ${B.abs()}'}($uImp) ${C >= 0 ? '+ $C' : '- ${C.abs()}'} = \\mathbf{${chkU.toLaTeX()}} \\; \\checkmark';
      final String chkLineW =
          '\\text{Check } $v = $wImp: \\quad $A($wImp)^2 ${B >= 0 ? '+ $B' : '- ${B.abs()}'}($wImp) ${C >= 0 ? '+ $C' : '- ${C.abs()}'} = \\mathbf{${chkW.toLaTeX()}} \\; \\checkmark';

      steps.add(
        QuadConstructStep(
          title: 'Step $stepNo: Verify Both Roots Satisfy Our New Equation!',
          description:
          '• **Notice BOTH Method 1 and Method 2 produced the EXACT same equation!**\n'
              '• Substitute ${isRepeated ? 'the root' : 'both roots'} into **\$$finalEqLaTeX\$** to prove that LHS equals **0** (`✓`).',
          mathLinesLaTeX: isRepeated ? [chkLineU] : [chkLineU, chkLineW],
        ),
      );

      final String blueprintTable =
          '\\begin{array}{|l|l|} \\hline '
          '\\textbf{Method 1: Reverse Factorisation} & \\textbf{Method 2: Sum \\& Product Formula} \\\\ \\hline '
          '$v = $uImp \\text{ or } $v = $wImp & \\text{Sum } = ${sumFrac.toLaTeX()}, \\; \\text{Prod } = ${prodFrac.toLaTeX()} \\\\ \\hline '
          '$prodBrackets & ${tidyFracEq.toString()} \\\\ \\hline '
          '\\mathbf{$finalEqLaTeX} & \\mathbf{$finalEqLaTeX} \\\\ \\hline '
          '\\end{array}';

      return QuadConstructResult(
        mode: 0,
        finalAnswersLaTeX: {
          'Given Roots': isRepeated
              ? '$v = $uRawDisp \\; (\\text{twice})'
              : '$v = $uRawDisp \\text{ and } $wRawDisp',
          'Sum & Product':
          'u + w = ${sumFrac.toLaTeX()}, \\quad uw = ${prodFrac.toLaTeX()}',
          'Constructed Equation': '\\mathbf{$finalEqLaTeX}',
        },
        workingsLaTeX: [
          '\\textbf{Construct the Quadratic Equation in } $v \\textbf{ with Roots } $uRawDisp \\textbf{ and } $wRawDisp',
          '',
          '\\textbf{Method 1: Reverse Factorisation}',
          ...m1Step1Lines,
          ...m1ClearLines,
          prodBrackets,
          foilLine,
          '\\therefore \\; \\mathbf{$finalEqLaTeX}',
          '',
          '\\textbf{Method 2: Sum \\& Product Formula } (${v}^2 - (u + w)$v + uw = 0)',
          ...sumLines,
          ...prodLines,
          rawFormulaSub,
          tidyFracEq.toString(),
          if (clearLcm > 1)
            '\\text{Multiply through by } $clearLcm \\implies \\mathbf{$finalEqLaTeX}',
        ],
        steps: steps,
        canvasData: QuadConstructCanvasData(
          headerLaTeX:
          '\\text{Two-Method Construction Blueprint (Roots: } $uRawDisp, \\; $wRawDisp\\text{)}',
          subHeaderLaTeX:
          '\\text{Both methods give the exact same equation: } \\mathbf{$finalEqLaTeX}',
          card1Title: 'Sum (u + w)',
          card1LaTeX: '\\mathbf{${sumFrac.toLaTeX()}}',
          card2Title: 'Product (u × w)',
          card2LaTeX: '\\mathbf{${prodFrac.toLaTeX()}}',
          card3Title: 'Final Equation',
          card3LaTeX: '\\mathbf{$finalEqLaTeX}',
          mainBoxLaTeX: blueprintTable,
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$finalEqLaTeX}',
        ),
      );
    } catch (e) {
      return QuadConstructResult.error(
        mode: 0,
        message: e is FormatException
            ? e.message
            : 'Please enter valid numbers or fractions for both roots.',
      );
    }
  }

  // ===========================================================================
  // MODE 1: SURD & CONJUGATE ROOTS (w₁ ± c₁√r₁ and w₂ ± c₂√r₂)
  // Covers Ex 8.7 #6 (√3 and √5) and #10 ((3 + √5) and (3 - √5)) & more!
  // ===========================================================================
  static QuadConstructResult solveSurdRoots({
    required String varLetterRaw,
    required String w1Raw,
    required String s1,
    required String c1Raw,
    required String rad1Raw,
    required String w2Raw,
    required String s2,
    required String c2Raw,
    required String rad2Raw,
  }) {
    try {
      final String v =
      varLetterRaw.trim().isEmpty ? 'x' : varLetterRaw.trim()[0];

      int parseIntOr(String raw, int def) {
        final String s = MathInputSanitizer.sanitize(raw).trim();
        if (s.isEmpty) return def;
        return int.parse(s);
      }

      final int w1 = parseIntOr(w1Raw, 0);
      final int c1Mag = parseIntOr(c1Raw, 1).abs();
      final int r1Raw = parseIntOr(rad1Raw, 2);
      final int w2 = parseIntOr(w2Raw, 0);
      final int c2Mag = parseIntOr(c2Raw, 1).abs();
      final int r2Raw = parseIntOr(rad2Raw, 2);

      if (r1Raw <= 0 || r2Raw <= 0) {
        throw const FormatException(
          'Numbers inside the square root (√) must be positive whole numbers (e.g. 2, 3, 5)!',
        );
      }

      final simp1 = _simplifySqrt(r1Raw);
      final simp2 = _simplifySqrt(r2Raw);
      final int c1 = (s1 == '-' ? -1 : 1) * c1Mag * simp1.out;
      final int r1 = simp1.inside;
      final int c2 = (s2 == '-' ? -1 : 1) * c2Mag * simp2.out;
      final int r2 = simp2.inside;

      // If both roots turned out completely rational (e.g. √4 = 2), route to rational solver!
      if (r1 == 1 && r2 == 1) {
        return solveRational(
          varLetterRaw: v,
          root1Raw: '${w1 + c1}',
          root2Raw: '${w2 + c2}',
        );
      }

      final String uTex = _formatSurdTerm(w1, c1, r1);
      final String wTex = _formatSurdTerm(w2, c2, r2);

      // CASE A: Exact Conjugate Pair (w1 == w2, r1 == r2, c1 == -c2) e.g. (3 + √5) & (3 − √5)!
      if (w1 == w2 && r1 == r2 && c1 == -c2) {
        final int sumInt = 2 * w1;
        final int sqW = w1 * w1;
        final int sqSurd = c1 * c1 * r1;
        final int prodInt = sqW - sqSurd;
        final String finalEq = _intQuadLaTeX(1, -sumInt, prodInt, v);

        final String surdAbs =
        c1.abs() == 1 ? '\\sqrt{$r1}' : '${c1.abs()}\\sqrt{$r1}';

        final List<QuadConstructStep> steps = [
          QuadConstructStep(
            title: 'Step 1: Spot the Conjugate Pair! (Why Surds Disappear!)',
            description:
            '• Look closely at the two roots: **\$$uTex\$** and **\$$wTex\$**. They are **conjugate surds** (identical numbers with opposite middle signs: **+** and **−**)!\n'
                '• Because they are conjugates, when we add them OR multiply them, **EVERY square root cancels out completely** — leaving clean whole numbers!',
            mathLinesLaTeX: ['u = $uTex, \\qquad w = $wTex'],
          ),
          QuadConstructStep(
            title: 'Step 2: Find the Sum of the Roots (\$u + w\$)',
            description:
            '• Add the whole numbers together (**\$$w1 + $w2 = $sumInt\$**).\n'
                '• Look at the square roots: **\$+$surdAbs - $surdAbs = 0\$** — they cancel each other out cleanly!',
            mathLinesLaTeX: [
              'u + w = ($uTex) + ($wTex)',
              '= ($w1 + $w2) + ($surdAbs - $surdAbs)',
              '= \\mathbf{$sumInt}',
            ],
          ),
          QuadConstructStep(
            title: 'Step 3: Find the Product (\$u \\times w\$) Using Difference of Two Squares!',
            description:
            '• **Shortcut Identity:** \$(A + B)(A - B) = A^2 - B^2\$!\n'
                '  1. First square: **\$($w1)^2 = $sqW\$**\n'
                '  2. Second square: **\$($surdAbs)^2 = ${c1.abs() > 1 ? '${c1 * c1} \\times $r1 = ' : ''}$sqSurd\$** (squaring cancels **\$\\sqrt{\\;}\$**!)\n'
                '• Subtract them: **\$$sqW - $sqSurd = $prodInt\$**!',
            mathLinesLaTeX: [
              'u \\times w = ($uTex)($wTex)',
              '= ($w1)^2 - ($surdAbs)^2',
              '= $sqW - $sqSurd = \\mathbf{$prodInt}',
            ],
          ),
          QuadConstructStep(
            title: 'Step 4: Plug Sum & Product Into \$${v}^2 - (u + w)$v + uw = 0\$',
            description:
            '• Substitute **Sum = \$$sumInt\$** and **Product = \$$prodInt\$** into **\$${v}^2 - (\\text{Sum})$v + (\\text{Product}) = 0\$**.\n'
                '• Every square root is gone — we get a super clean integer quadratic equation!',
            mathLinesLaTeX: [
              '${v}^2 - (u + w)$v + uw = 0',
              '${v}^2 - ($sumInt)$v + ($prodInt) = 0',
              '\\therefore \\; \\mathbf{$finalEq}',
            ],
          ),
        ];

        final String blueprintBox =
            '\\begin{array}{|l|c|} \\hline '
            '\\textbf{Conjugate Roots} & u = $uTex, \\; w = $wTex \\\\ \\hline '
            '\\textbf{Sum } (u + w) & \\mathbf{$sumInt} \\; (\\text{surds cancel!}) \\\\ \\hline '
            '\\textbf{Product } (u \\times w) & $sqW - $sqSurd = \\mathbf{$prodInt} \\\\ \\hline '
            '\\textbf{Constructed Equation} & \\mathbf{$finalEq} \\\\ \\hline '
            '\\end{array}';

        return QuadConstructResult(
          mode: 1,
          finalAnswersLaTeX: {
            'Sum (u + w)': '\\mathbf{$sumInt}',
            'Product (u × w)': '\\mathbf{$prodInt}',
            'Constructed Equation': '\\mathbf{$finalEq}',
          },
          workingsLaTeX: [
            '\\textbf{Construct Quadratic Equation with Conjugate Surd Roots } ($uTex) \\text{ and } ($wTex)',
            '',
            '\\text{Sum: } u + w = ($uTex) + ($wTex) = \\mathbf{$sumInt}',
            '\\text{Product: } uw = ($uTex)($wTex) = ($w1)^2 - ($surdAbs)^2 = $sqW - $sqSurd = \\mathbf{$prodInt}',
            '',
            '${v}^2 - (u + w)$v + uw = 0',
            '${v}^2 - ($sumInt)$v + ($prodInt) = 0',
            '\\therefore \\; \\mathbf{$finalEq}',
          ],
          steps: steps,
          canvasData: QuadConstructCanvasData(
            headerLaTeX:
            '\\text{Conjugate Surd Construction: } ($uTex) \\text{ and } ($wTex)',
            subHeaderLaTeX:
            '\\text{Both surds cancel cleanly } \\implies \\mathbf{$finalEq}',
            card1Title: 'Sum (u + w)',
            card1LaTeX: '\\mathbf{$sumInt}',
            card2Title: 'Product (u × w)',
            card2LaTeX: '\\mathbf{$prodInt}',
            card3Title: 'Final Equation',
            card3LaTeX: '\\mathbf{$finalEq}',
            mainBoxLaTeX: blueprintBox,
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$finalEq}',
          ),
        );
      }

      // CASE B: Pure Surds (w1 == 0 && w2 == 0) e.g. √3 and √5 (Textbook Ex 8.7 #6!)
      if (w1 == 0 && w2 == 0) {
        final bool sameRad = r1 == r2;
        final String sumTex = sameRad
            ? _formatSurdTerm(0, c1 + c2, r1)
            : '$uTex ${c2 < 0 ? '-' : '+'} ${_formatSurdTerm(0, c2.abs(), r2)}';

        final int prodRadRaw = r1 * r2;
        final simpProd = _simplifySqrt(prodRadRaw);
        final int prodCoeff = c1 * c2 * simpProd.out;
        final String prodTex = simpProd.inside == 1
            ? '$prodCoeff'
            : _formatSurdTerm(0, prodCoeff, simpProd.inside);

        final String midPart = (sameRad && (c1 + c2) == 0)
            ? ''
            : ' - ($sumTex)$v';
        final String constPart = prodCoeff == 0
            ? ''
            : (prodCoeff < 0
            ? ' - ${_formatSurdTerm(0, prodCoeff.abs(), simpProd.inside)}'
            : ' + $prodTex');
        final String finalEq = '${v}^2$midPart$constPart = 0';

        final List<QuadConstructStep> steps = [
          QuadConstructStep(
            title: 'Step 1: Write the Sum & Product Formula',
            description:
            '• For surd roots like **\$$uTex\$** and **\$$wTex\$**, the **Sum & Product Formula** (\$${v}^2 - (u + w)$v + uw = 0\$) is the cleanest, fastest method!\n'
                '• **Surd Rules Reminder:**\n'
                '  1. You can ONLY add like surds (same number inside \$\\sqrt{\\;}\$); unlike surds like \$\\sqrt{3} + \\sqrt{5}\$ stay in brackets!\n'
                '  2. To multiply two surds, multiply the numbers *inside* the square roots: **\$\\sqrt{a} \\times \\sqrt{b} = \\sqrt{a \\times b}\$**!',
            mathLinesLaTeX: ['${v}^2 - (u + w)$v + uw = 0'],
          ),
          QuadConstructStep(
            title: 'Step 2: Calculate the Sum (\$u + w\$) and Product (\$u \\times w\$)',
            description: sameRad
                ? '• Since both roots share **\$\\sqrt{$r1}\$**, combine their coefficients: **\$$uTex + ($wTex) = $sumTex\$**.\n'
                '• For the product, multiply coefficients and remember **\$\\sqrt{$r1} \\times \\sqrt{$r1} = $r1\$**, giving **\$$prodTex\$**!'
                : '• **Sum:** Since \$\\sqrt{$r1}\$ and \$\\sqrt{$r2}\$ are unlike surds, leave their sum grouped neatly as **\$($sumTex)\$**.\n'
                '• **Product:** Multiply inside the roots: **\$\\sqrt{$r1} \\times \\sqrt{$r2} = \\sqrt{$prodRadRaw}\$**${simpProd.out > 1 ? ', which simplifies to **\$$prodTex\$**' : ''}!',
            mathLinesLaTeX: [
              '\\text{Sum: } u + w = $sumTex',
              '\\text{Product: } u \\times w = ($uTex)($wTex) = \\mathbf{$prodTex}',
            ],
          ),
          QuadConstructStep(
            title: 'Step 3: Substitute Into the Formula to Write the Final Equation',
            description:
            '• Substitute Sum = **\$$sumTex\$** and Product = **\$$prodTex\$** into **\$${v}^2 - (u + w)$v + uw = 0\$**.\n'
                '• **Method 1 Check:** Expanding \$($v - $uTex)($v - $wTex) = 0\$ gives the exact same equation!',
            mathLinesLaTeX: [
              '($v - $uTex)($v - $wTex) = 0',
              '\\therefore \\; \\mathbf{$finalEq}',
            ],
          ),
        ];

        final String box =
            '\\begin{array}{|l|c|} \\hline '
            '\\textbf{Given Surd Roots} & u = $uTex, \\; w = $wTex \\\\ \\hline '
            '\\textbf{Sum } (u + w) & $sumTex \\\\ \\hline '
            '\\textbf{Product } (u \\times w) & $prodTex \\\\ \\hline '
            '\\textbf{Constructed Equation} & \\mathbf{$finalEq} \\\\ \\hline '
            '\\end{array}';

        return QuadConstructResult(
          mode: 1,
          finalAnswersLaTeX: {
            'Sum (u + w)': sumTex,
            'Product (u × w)': prodTex,
            'Constructed Equation': '\\mathbf{$finalEq}',
          },
          workingsLaTeX: [
            '\\textbf{Construct Quadratic Equation with Surd Roots } $uTex \\text{ and } $wTex',
            '',
            'u + w = $sumTex',
            'uw = ($uTex)($wTex) = $prodTex',
            '',
            '${v}^2 - (u + w)$v + uw = 0',
            '\\therefore \\; \\mathbf{$finalEq}',
          ],
          steps: steps,
          canvasData: QuadConstructCanvasData(
            headerLaTeX: '\\text{Surd Roots Construction: } $uTex \\text{ and } $wTex',
            subHeaderLaTeX: '\\text{Final Equation: } \\mathbf{$finalEq}',
            card1Title: 'Sum (u + w)',
            card1LaTeX: sumTex,
            card2Title: 'Product (u × w)',
            card2LaTeX: prodTex,
            card3Title: 'Equation',
            card3LaTeX: '\\mathbf{$finalEq}',
            mainBoxLaTeX: box,
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$finalEq}',
          ),
        );
      }

      // CASE C: General Mixed Surds (e.g. 2 + √3 and 1 + √3, or 2 + √3 and 1 - √5)
      final int sumW = w1 + w2;
      final String sumTex = (r1 == r2)
          ? _formatSurdTerm(sumW, c1 + c2, r1)
          : '${sumW == 0 ? '' : '$sumW'}${c1 < 0 ? ' - ' : (sumW == 0 ? '' : ' + ')}${_formatSurdTerm(0, c1.abs(), r1)}${c2 < 0 ? ' - ' : ' + '}${_formatSurdTerm(0, c2.abs(), r2)}';

      // Expand product (w1 + c1√r1)(w2 + c2√r2) = w1*w2 + w1*c2√r2 + w2*c1√r1 + c1*c2√(r1*r2)
      final int pRadRaw = r1 * r2;
      final simpP = _simplifySqrt(pRadRaw);
      final int pWhole =
          (w1 * w2) + (simpP.inside == 1 ? (c1 * c2 * simpP.out) : 0);

      final List<String> prodParts = [];
      if (pWhole != 0) prodParts.add('$pWhole');
      if (r1 == r2) {
        final int combSurd = w1 * c2 + w2 * c1;
        if (combSurd != 0) {
          prodParts.add(
            '${combSurd < 0 ? (prodParts.isEmpty ? '-' : ' - ') : (prodParts.isEmpty ? '' : ' + ')}${_formatSurdTerm(0, combSurd.abs(), r1)}',
          );
        }
      } else {
        void addS(int coeff, int rad) {
          if (coeff == 0) return;
          prodParts.add(
            '${coeff < 0 ? (prodParts.isEmpty ? '-' : ' - ') : (prodParts.isEmpty ? '' : ' + ')}${_formatSurdTerm(0, coeff.abs(), rad)}',
          );
        }
        addS(w2 * c1, r1);
        addS(w1 * c2, r2);
        if (simpP.inside > 1) addS(c1 * c2 * simpP.out, simpP.inside);
      }
      final String prodTex = prodParts.isEmpty ? '0' : prodParts.join('');
      final String finalEq = '${v}^2 - ($sumTex)$v + ($prodTex) = 0';

      final String box =
          '\\begin{array}{|l|c|} \\hline '
          '\\textbf{Given Roots} & u = $uTex, \\; w = $wTex \\\\ \\hline '
          '\\textbf{Sum } (u + w) & $sumTex \\\\ \\hline '
          '\\textbf{Product } (u \\times w) & $prodTex \\\\ \\hline '
          '\\textbf{Constructed Equation} & \\mathbf{$finalEq} \\\\ \\hline '
          '\\end{array}';

      return QuadConstructResult(
        mode: 1,
        finalAnswersLaTeX: {
          'Sum (u + w)': sumTex,
          'Product (u × w)': prodTex,
          'Constructed Equation': '\\mathbf{$finalEq}',
        },
        workingsLaTeX: [
          '\\textbf{Construct Quadratic Equation with Roots } ($uTex) \\text{ and } ($wTex)',
          '',
          'u + w = ($uTex) + ($wTex) = $sumTex',
          'uw = ($uTex)($wTex) = $prodTex',
          '\\therefore \\; \\mathbf{$finalEq}',
        ],
        steps: [
          QuadConstructStep(
            title: 'Step 1: Find the Sum of Both Surd Roots (\$u + w\$)',
            description:
            '• Add the whole-number parts together (**\$$w1 + $w2 = $sumW\$**) and combine any like surds.',
            mathLinesLaTeX: ['u + w = ($uTex) + ($wTex) = $sumTex'],
          ),
          QuadConstructStep(
            title: 'Step 2: Expand the Product (\$u \\times w\$) Using FOIL',
            description:
            '• Multiply every part of **\$($uTex)\$** by every part of **\$($wTex)\$** and simplify any square roots.',
            mathLinesLaTeX: ['uw = ($uTex)($wTex) = $prodTex'],
          ),
          QuadConstructStep(
            title: 'Step 3: Substitute Into \$${v}^2 - (u + w)$v + uw = 0\$',
            description:
            '• Plug the Sum and Product into the standard construction formula!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{$finalEq}'],
          ),
        ],
        canvasData: QuadConstructCanvasData(
          headerLaTeX: '\\text{General Surd Construction: } ($uTex), \\; ($wTex)',
          subHeaderLaTeX: '\\text{Final Equation: } \\mathbf{$finalEq}',
          card1Title: 'Sum (u + w)',
          card1LaTeX: sumTex,
          card2Title: 'Product (u × w)',
          card2LaTeX: prodTex,
          card3Title: 'Equation',
          card3LaTeX: '\\mathbf{$finalEq}',
          mainBoxLaTeX: box,
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$finalEq}',
        ),
      );
    } catch (e) {
      return QuadConstructResult.error(
        mode: 1,
        message: e is FormatException
            ? e.message
            : 'Please enter valid whole numbers for your surd roots.',
      );
    }
  }
}