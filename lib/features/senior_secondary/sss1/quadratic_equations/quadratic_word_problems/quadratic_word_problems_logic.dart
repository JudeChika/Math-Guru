import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'quadratic_word_problems_models.dart';

/// Exact Rational Number helper so fractions like 1/2, 1/4, and exact heights like 2 1/6 & 11 1/6
/// stay 100% exact throughout every step!
class _QwFrac {
  final int num;
  final int den;

  const _QwFrac(this.num, [this.den = 1]);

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

  factory _QwFrac.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _QwFrac(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _QwFrac(sign * (an ~/ g), ad ~/ g);
  }

  factory _QwFrac.parse(String raw, {int defaultIfEmpty = 0}) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(',', '').trim();
    if (s.isEmpty) return _QwFrac(defaultIfEmpty, 1);

    final RegExp mixedReg = RegExp(r'^([+-]?\d+)\s+(\d+)\s*/\s*(\d+)$');
    final Match? mm = mixedReg.firstMatch(s);
    if (mm != null) {
      final int w = int.parse(mm.group(1)!);
      final int n = int.parse(mm.group(2)!);
      final int d = int.parse(mm.group(3)!);
      final int sign = w < 0 ? -1 : 1;
      return _QwFrac.from(sign * (w.abs() * d + n), d);
    }

    final RegExp fracReg = RegExp(r'^([+-]?\d+)\s*/\s*(\d+)$');
    final Match? fm = fracReg.firstMatch(s);
    if (fm != null) {
      return _QwFrac.from(int.parse(fm.group(1)!), int.parse(fm.group(2)!));
    }

    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0].isEmpty ? '0' : p[0]) * d + int.parse(p[1]);
      return _QwFrac.from(neg ? -n : n, d);
    }

    return _QwFrac.from(int.parse(s), 1);
  }

  _QwFrac operator +(_QwFrac o) =>
      _QwFrac.from(num * o.den + o.num * den, den * o.den);
  _QwFrac operator -(_QwFrac o) =>
      _QwFrac.from(num * o.den - o.num * den, den * o.den);
  _QwFrac operator *(_QwFrac o) => _QwFrac.from(num * o.num, den * o.den);
  _QwFrac operator /(_QwFrac o) {
    if (o.num == 0) throw const FormatException('Cannot divide by zero.');
    return _QwFrac.from(num * o.den, den * o.num);
  }

  _QwFrac operator -() => _QwFrac(-num, den);
  bool get isInt => den == 1;
  bool get isZero => num == 0;
  bool get isNeg => num < 0;
  bool get isOne => num == 1 && den == 1;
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
}

class QuadraticWordProblemsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC WORD-PROBLEM PRESETS (No direct textbook page refs)
  // ===========================================================================
  static const List<QuadWordPreset> examPresets = [
    QuadWordPreset(
      chipLabel: "Two Numbers: Sum = 13, Product = 40",
      storyType: 0,
      val1: "13",
      val2: "40",
      val3: "1",
      val4: "1",
      val5: "",
      contextName: "Numbers",
    ),
    QuadWordPreset(
      chipLabel: "Orange Baskets: Sum = 22, Product = 120 (5 Bad in Bigger)",
      storyType: 0,
      val1: "22",
      val2: "120",
      val3: "1",
      val4: "1",
      val5: "5",
      unit: "oranges",
      contextName: "Oranges",
    ),
    QuadWordPreset(
      chipLabel: "Scaled Product: Sum = 11, Twice Product = 48",
      storyType: 0,
      val1: "11",
      val2: "48",
      val3: "1",
      val4: "2",
      val5: "",
      contextName: "Numbers",
    ),
    QuadWordPreset(
      chipLabel: "Fractional Clues: Half of Sum = 12, 1/4 of Product = 35",
      storyType: 0,
      val1: "12",
      val2: "35",
      val3: "1/2",
      val4: "1/4",
      val5: "",
      contextName: "Numbers",
    ),
    QuadWordPreset(
      chipLabel: "Two Pencils: Differ by 5 cm, Product = 66 cm²",
      storyType: 1,
      val1: "5",
      val2: "66",
      unit: "cm",
      contextName: "Pencils",
    ),
    QuadWordPreset(
      chipLabel: "Swimming Pool: Perimeter = 24 m, Area = 35 m²",
      storyType: 2,
      val1: "24",
      val2: "35",
      unit: "m",
      contextName: "Swimming Pool",
    ),
    QuadWordPreset(
      chipLabel: "Table Top: Perimeter = 60 cm, Area = 161 cm²",
      storyType: 2,
      val1: "60",
      val2: "161",
      unit: "cm",
      contextName: "Table Top",
    ),
    QuadWordPreset(
      chipLabel: "Ages (Sum of Squares): Differ by 15, Sum of Squares = 725",
      storyType: 3,
      val1: "15",
      val2: "725",
      unit: "years",
      contextName: "Ages",
    ),
    QuadWordPreset(
      chipLabel: "Heights (Diff. of Squares): Differ by 9, Diff. of Squares = 120",
      storyType: 4,
      val1: "9",
      val2: "120",
      unit: "units",
      contextName: "Heights",
    ),
    QuadWordPreset(
      chipLabel: "Cut-Off Poles: Cut 2 cm Each, Present Sum = 30, Orig. Prod = 285",
      storyType: 5,
      val1: "2",
      val2: "30",
      val3: "285",
      unit: "cm",
      contextName: "Poles",
    ),
    QuadWordPreset(
      chipLabel: "Number Sentence: 4x is 27 Less Than 7x",
      storyType: 6,
      val1: "0",
      val2: "4",
      val3: "7",
      val4: "-27",
      contextName: "Number",
    ),
  ];

  static String _fmt(double v, {int maxDec = 2}) {
    if (v.abs() < 1e-9) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static int? _exactIntSqrt(int n) {
    if (n < 0) return null;
    final int r = math.sqrt(n).round();
    return r * r == n ? r : null;
  }

  static String _intTerm(int c, String sym, {bool isFirst = true}) {
    if (c == 0) return '';
    final String s = c < 0 ? (isFirst ? '-' : ' - ') : (isFirst ? '' : ' + ');
    final int ac = c.abs();
    if (sym.isEmpty) return '$s$ac';
    if (ac == 1) return '$s$sym';
    return '$s$ac$sym';
  }

  static String _quadEqTex(int a, int b, int c, String v) {
    final StringBuffer sb = StringBuffer();
    bool first = true;
    if (a != 0) {
      sb.write(_intTerm(a, '${v}^2', isFirst: first));
      first = false;
    }
    if (b != 0) {
      sb.write(_intTerm(b, v, isFirst: first));
      first = false;
    }
    if (c != 0) {
      sb.write(_intTerm(c, '', isFirst: first));
      first = false;
    }
    return '${first ? '0' : sb.toString()} = 0';
  }

  /// Solves `A·v² + B·v + C = 0` (with integer A > 0) with FULL zero-skipped-step workings
  /// (HCF check -> product a×c -> factor pair -> split middle term -> group -> Zero Product Rule,
  /// or Quadratic Formula if irrational!).
  static ({
  double r1,
  double r2,
  bool isFactorable,
  List<QuadWordStep> solveSteps,
  List<String> solveWorkings,
  }) _solveStandardQuadraticZeroSkipped({
    required int aOrig,
    required int bOrig,
    required int cOrig,
    required String v,
    required int startStepNo,
  }) {
    final List<QuadWordStep> outSteps = [];
    final List<String> outWorkings = [];
    int stepNo = startStepNo;

    int a = aOrig;
    int b = bOrig;
    int c = cOrig;

    if (a < 0) {
      a = -a;
      b = -b;
      c = -c;
    }

    final int hcf = _QwFrac.gcd(_QwFrac.gcd(a, b), c);
    if (hcf > 1) {
      final int aNew = a ~/ hcf;
      final int bNew = b ~/ hcf;
      final int cNew = c ~/ hcf;
      outSteps.add(
        QuadWordStep(
          title: 'Step $stepNo: Simplify the Quadratic by Dividing Every Term by \$$hcf\$',
          description:
          '• **Smart Shortcut:** Notice **\$$hcf\$** divides cleanly into **\$$a\$**, **\$$b\$**, and **\$$c\$** (and \$0 \\div $hcf = 0\$)!\n'
              '• Dividing through shrinks the numbers so factorising becomes super easy.',
          mathLinesLaTeX: [
            _quadEqTex(a, b, c, v),
            _quadEqTex(aNew, bNew, cNew, v),
          ],
        ),
      );
      outWorkings.addAll([
        '\\text{Divide through by } $hcf: \\quad ${_quadEqTex(aNew, bNew, cNew, v)}',
      ]);
      a = aNew;
      b = bNew;
      c = cNew;
      stepNo++;
    }

    final int disc = b * b - 4 * a * c;
    if (disc < 0) {
      throw const FormatException(
        'These word-problem numbers give a negative discriminant (no real solution). Please double-check the numbers from your question!',
      );
    }

    final int? discSqrt = _exactIntSqrt(disc);
    if (discSqrt != null) {
      // Exact factorisation!
      final int prodAc = a * c;
      int u = (b + discSqrt) ~/ 2;
      int w = (b - discSqrt) ~/ 2;
      if (_QwFrac.gcd(a, w.abs()) > _QwFrac.gcd(a, u.abs())) {
        final int tmp = u;
        u = w;
        w = tmp;
      }

      final int g1 = _QwFrac.gcd(a, u.abs());
      final int p = a ~/ g1;
      final int q = u ~/ g1;
      final int g2 = w ~/ p;

      final String fourTerm =
          '${_intTerm(a, '${v}^2', isFirst: true)}${_intTerm(u, v, isFirst: false)}${_intTerm(w, v, isFirst: false)}${_intTerm(c, '', isFirst: false)} = 0';
      final String grp1 =
          '${_intTerm(a, '${v}^2', isFirst: true)}${_intTerm(u, v, isFirst: false)}';
      final String grp2 =
          '${_intTerm(w, v, isFirst: true)}${_intTerm(c, '', isFirst: false)}';
      final String hcf1 = _intTerm(g1, v, isFirst: true);
      final String hcf2 = _intTerm(g2, '', isFirst: false);
      final String br1 =
          '${_intTerm(p, v, isFirst: true)}${_intTerm(q, '', isFirst: false)}';
      final String br2 =
          '${_intTerm(g1, v, isFirst: true)}${_intTerm(g2, '', isFirst: false)}';

      final _QwFrac root1F = _QwFrac.from(-q, p);
      final _QwFrac root2F = _QwFrac.from(-g2, g1);

      outSteps.add(
        QuadWordStep(
          title: 'Step $stepNo: Factorise \$${_quadEqTex(a, b, c, v)}\$ Step-by-Step',
          description:
          '• We need TWO numbers whose **product** is **\$a \\times c = $prodAc\$** and whose **sum** is **\$b = $b\$**.\n'
              '• Testing factor pairs of **\$$prodAc\$** gives **\$$u\$** and **\$$w\$** (check: \$($u) \\times ($w) = $prodAc\$ ✓ and \$($u) + ($w) = $b\$ ✓)!\n'
              '• Split the middle term **\$${_intTerm(b, v, isFirst: true)}\$** into **\$${_intTerm(u, v, isFirst: true)}${_intTerm(w, v, isFirst: false)}\$**, group in pairs, and pull out the common bracket **\$($br1)\$**!',
          mathLinesLaTeX: [
            _quadEqTex(a, b, c, v),
            fourTerm,
            '($grp1) + ($grp2) = 0',
            '$hcf1($br1)$hcf2($br1) = 0',
            '\\mathbf{($br1)($br2) = 0}',
          ],
        ),
      );
      stepNo++;

      outSteps.add(
        QuadWordStep(
          title: 'Step $stepNo: Apply the Zero Product Rule to Find Both Candidate Roots',
          description:
          '• Because the two brackets multiply to **0**, set **EITHER** bracket equal to **0** and solve for **\$$v\$**!',
          mathLinesLaTeX: [
            '\\text{Either } $br1 = 0 \\quad \\text{or} \\quad $br2 = 0',
            '$v = \\mathbf{${root1F.toMixedLaTeX()}} \\quad \\text{or} \\quad $v = \\mathbf{${root2F.toMixedLaTeX()}}',
          ],
        ),
      );

      outWorkings.addAll([
        fourTerm,
        '$hcf1($br1)$hcf2($br1) = 0',
        '($br1)($br2) = 0',
        '\\text{Either } $br1 = 0 \\text{ or } $br2 = 0 \\implies $v = \\mathbf{${root1F.toMixedLaTeX()}} \\text{ or } \\mathbf{${root2F.toMixedLaTeX()}}',
      ]);

      return (
      r1: root1F.toDouble,
      r2: root2F.toDouble,
      isFactorable: true,
      solveSteps: outSteps,
      solveWorkings: outWorkings,
      );
    } else {
      // Quadratic Formula fallback for irrational solutions
      final double sd = math.sqrt(disc);
      final double r1 = (-b + sd) / (2 * a);
      final double r2 = (-b - sd) / (2 * a);
      outSteps.add(
        QuadWordStep(
          title: 'Step $stepNo: Solve \$${_quadEqTex(a, b, c, v)}\$ Using the Quadratic Formula',
          description:
          '• Because \$\\Delta = ($b)^2 - 4($a)($c) = $disc\$ is not a perfect square, apply the **Quadratic Formula** \$$v = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}\$!',
          mathLinesLaTeX: [
            '$v = \\frac{-($b) \\pm \\sqrt{$disc}}{${2 * a}}',
            '$v \\approx \\mathbf{${_fmt(r1)}} \\quad \\text{or} \\quad $v \\approx \\mathbf{${_fmt(r2)}}',
          ],
        ),
      );
      outWorkings.addAll([
        '$v = \\frac{${-b} \\pm \\sqrt{$disc}}{${2 * a}} \\approx \\mathbf{${_fmt(r1)}} \\text{ or } \\mathbf{${_fmt(r2)}}',
      ]);
      return (
      r1: r1,
      r2: r2,
      isFactorable: false,
      solveSteps: outSteps,
      solveWorkings: outWorkings,
      );
    }
  }

  static String _buildTranslationTable(List<({String phrase, String math})> rows) {
    final StringBuffer sb = StringBuffer();
    sb.write(
      '\\begin{array}{|l|c|} \\hline \\textbf{English Clue From Story} & \\textbf{Algebraic Expression} \\\\ \\hline ',
    );
    for (final r in rows) {
      sb.write('\\text{${r.phrase}} & ${r.math} \\\\ \\hline ');
    }
    sb.write('\\end{array}');
    return sb.toString();
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static QuadWordResult solve({
    required int storyType,
    required String val1Raw,
    required String val2Raw,
    String val3Raw = '',
    String val4Raw = '',
    String val5Raw = '',
    String unitRaw = '',
    String contextName = 'Numbers',
  }) {
    try {
      final String unit = unitRaw.trim();
      final String uSp = unit.isEmpty ? '' : ' $unit';
      final String uTex = unit.isEmpty ? '' : '\\text{ $unit}';

      switch (storyType) {
        case 0:
          return _solveSumAndProduct(
            sumGivenRaw: val1Raw,
            prodGivenRaw: val2Raw,
            sumScaleRaw: val3Raw,
            prodScaleRaw: val4Raw,
            subtractFromBiggerRaw: val5Raw,
            uSp: uSp,
            uTex: uTex,
            contextName: contextName,
          );
        case 1:
          return _solveDiffAndProduct(
            diffRaw: val1Raw,
            prodRaw: val2Raw,
            uSp: uSp,
            uTex: uTex,
            contextName: contextName,
          );
        case 2:
          return _solveRectangle(
            perimRaw: val1Raw,
            areaRaw: val2Raw,
            unit: unit.isEmpty ? 'm' : unit,
          );
        case 3:
          return _solveDiffAndSumOfSquares(
            diffRaw: val1Raw,
            sumSqRaw: val2Raw,
            uSp: uSp,
            uTex: uTex,
            contextName: contextName,
          );
        case 4:
          return _solveDiffAndDiffOfSquares(
            diffRaw: val1Raw,
            diffSqRaw: val2Raw,
            uSp: uSp,
            uTex: uTex,
            contextName: contextName,
          );
        case 5:
          return _solveCutOffPoles(
            cutRaw: val1Raw,
            presentSumRaw: val2Raw,
            origProdRaw: val3Raw,
            unit: unit.isEmpty ? 'cm' : unit,
          );
        default:
          return _solveNumberSentence(
            lhsSqRaw: val1Raw,
            lhsXRaw: val2Raw,
            rhsXRaw: val3Raw,
            rhsConstRaw: val4Raw,
          );
      }
    } catch (e) {
      return QuadWordResult.error(
        storyType: storyType,
        message: e is FormatException
            ? e.message
            : 'Please check the numbers entered for your word problem and try again.',
      );
    }
  }

  // ===========================================================================
  // STORY 0: SUM & PRODUCT (Examples 17, 18 & Ex 8.9 #2, #3, #4)
  // ===========================================================================
  static QuadWordResult _solveSumAndProduct({
    required String sumGivenRaw,
    required String prodGivenRaw,
    required String sumScaleRaw,
    required String prodScaleRaw,
    required String subtractFromBiggerRaw,
    required String uSp,
    required String uTex,
    required String contextName,
  }) {
    final _QwFrac sGiven = _QwFrac.parse(sumGivenRaw);
    final _QwFrac pGiven = _QwFrac.parse(prodGivenRaw);
    final _QwFrac sScale = _QwFrac.parse(sumScaleRaw, defaultIfEmpty: 1);
    final _QwFrac pScale = _QwFrac.parse(prodScaleRaw, defaultIfEmpty: 1);
    if (sScale.isZero || pScale.isZero) {
      throw const FormatException('Scale multipliers cannot be zero.');
    }

    final _QwFrac actualSum = sGiven / sScale;
    final _QwFrac actualProd = pGiven / pScale;
    if (!actualSum.isInt || !actualProd.isInt) {
      throw const FormatException(
        'Actual sum and product should simplify to whole numbers for this SS1 model.',
      );
    }
    final int S = actualSum.num;
    final int P = actualProd.num;

    final bool hasBadSub = subtractFromBiggerRaw.trim().isNotEmpty;
    final _QwFrac badCount =
    hasBadSub ? _QwFrac.parse(subtractFromBiggerRaw) : const _QwFrac(0, 1);

    final List<QuadWordStep> steps = [];
    final List<String> workings = [
      '\\textbf{Word Problem: Sum \\& Product of Two Quantities}',
      '',
    ];
    int stepNo = 1;

    // Optional Step 1: Unwrap scaled sum/product (like "half of sum = 12", "twice product = 48")
    if (!sScale.isOne || !pScale.isOne) {
      final List<String> scaleLines = [];
      if (!sScale.isOne) {
        scaleLines.add(
          '${sScale.toLaTeX()} \\times (\\text{Sum}) = ${sGiven.toLaTeX()} \\implies \\text{Sum} = \\mathbf{$S}',
        );
      } else {
        scaleLines.add('\\text{Actual Sum} = \\mathbf{$S}');
      }
      if (!pScale.isOne) {
        scaleLines.add(
          '${pScale.toLaTeX()} \\times (\\text{Product}) = ${pGiven.toLaTeX()} \\implies \\text{Product} = \\mathbf{$P}',
        );
      } else {
        scaleLines.add('\\text{Actual Product} = \\mathbf{$P}');
      }
      steps.add(
        QuadWordStep(
          title: 'Step $stepNo: First Find the Actual Sum and Actual Product',
          description:
          '• **Watch Out!** The question gave a *fraction* or *multiple* of the sum/product — always find the **full actual Sum** and **full actual Product** before forming the quadratic!\n'
              '• Actual Sum = **\$$S\$** and Actual Product = **\$$P\$**.',
          mathLinesLaTeX: scaleLines,
        ),
      );
      workings.addAll(scaleLines);
      workings.add('');
      stepNo++;
    }

    // Define the two unknowns
    steps.add(
      QuadWordStep(
        title: 'Step $stepNo: Define the Two Unknown Quantities Using ONE Letter (\$y\$)',
        description:
        '• Let the first quantity be **\$y\$**.\n'
            '• **Why only one letter?** Since the two quantities add up to **\$$S\$** (\$\\text{First} + \\text{Second} = $S\$), subtracting \$y\$ from both sides immediately gives the second quantity: **\$$S - y\$**!',
        mathLinesLaTeX: [
          '\\text{First quantity} = y',
          '\\text{Second quantity} = $S - y',
        ],
      ),
    );
    workings.addAll([
      '\\text{Let first quantity} = y \\implies \\text{second quantity} = $S - y',
    ]);
    stepNo++;

    // Translate product clue & expand into standard quadratic form
    steps.add(
      QuadWordStep(
        title: 'Step $stepNo: Translate the Product Clue & Rearrange to Standard Form (\$= 0\$)',
        description:
        '• The word **"product"** means **multiply**! Multiply \$y\$ by \$($S - y)\$ and set it equal to **\$$P\$**.\n'
            '• Expand the bracket: \$y \\times $S = ${S}y\$ and \$y \\times (-y) = -y^2\$.\n'
            '• **Tidy Sign Trick:** Move **\$-y^2\$** and **\$+${S}y\$** across to the RHS (flipping both signs!) so **\$y^2\$** becomes **POSITIVE**!',
        mathLinesLaTeX: [
          'y($S - y) = $P',
          '${S}y - y^2 = $P',
          '0 = y^2 - ${S}y + $P',
          '\\mathbf{y^2 - ${S}y + $P = 0}',
        ],
      ),
    );
    workings.addAll([
      'y($S - y) = $P \\implies ${S}y - y^2 = $P',
      'y^2 - ${S}y + $P = 0',
      '',
    ]);
    stepNo++;

    final solved = _solveStandardQuadraticZeroSkipped(
      aOrig: 1,
      bOrig: -S,
      cOrig: P,
      v: 'y',
      startStepNo: stepNo,
    );
    steps.addAll(solved.solveSteps);
    workings.addAll(solved.solveWorkings);
    stepNo += solved.solveSteps.length;

    final double bigger = math.max(solved.r1, solved.r2);
    final double smaller = math.min(solved.r1, solved.r2);
    final String bigStr = _fmt(bigger);
    final String smlStr = _fmt(smaller);

    // Final Story Check + Optional Follow-Up Subtraction (Example 18: good oranges!)
    final List<String> finalLines = [
      '\\text{The two quantities are } \\mathbf{$bigStr$uTex} \\text{ and } \\mathbf{$smlStr$uTex}',
      '\\text{Check Sum: } $bigStr + $smlStr = $S \\; \\checkmark',
      '\\text{Check Product: } $bigStr \\times $smlStr = $P \\; \\checkmark',
    ];

    final Map<String, String> finalAnswers = {
      'Quadratic Equation': 'y^2 - ${S}y + $P = 0',
      'Two Quantities': '\\mathbf{$bigStr$uTex \\text{ and } $smlStr$uTex}',
    };

    String bottomSum = '\\therefore \\; \\mathbf{$bigStr$uTex \\text{ and } $smlStr$uTex}';
    if (hasBadSub) {
      final double goodRem = bigger - badCount.toDouble;
      final String goodStr = _fmt(goodRem);
      finalLines.add(
        '\\text{Good items in bigger group} = $bigStr - ${badCount.toLaTeX()} = \\mathbf{$goodStr$uTex}',
      );
      finalAnswers['Remaining Good (Bigger)'] = '\\mathbf{$goodStr$uTex}';
      bottomSum =
      '\\text{Bigger} = $bigStr$uTex \\implies \\text{Good} = $bigStr - ${badCount.toLaTeX()} = \\mathbf{$goodStr$uTex}';
    }

    steps.add(
      QuadWordStep(
        title: 'Step $stepNo: Interpret the Answer${hasBadSub ? ' (Bonus Follow-Up!)' : ''} & Verify Against the Story',
        description:
        '• Notice when \$y = $bigStr\$, the second quantity is \$$S - $bigStr = $smlStr\$ (and vice versa) — so the two quantities are **$bigStr$uSp** and **$smlStr$uSp**!\n'
            '${hasBadSub ? '• **Follow-Up Question:** The bigger group contains **$bigStr$uSp**. Removing **${badCount.toLaTeX()}** bad ones leaves **$bigStr − ${badCount.toLaTeX()} = ${_fmt(bigger - badCount.toDouble)}$uSp**!\n' : ''}'
            '• **Story Check:** Both conditions match 100% (`✓`)!',
        mathLinesLaTeX: finalLines,
      ),
    );
    workings.addAll(['', ...finalLines]);

    final String tableBox = _buildTranslationTable([
      (phrase: 'Let first quantity be', math: 'y'),
      (phrase: 'Second quantity (Sum = $S)', math: '$S - y'),
      (phrase: 'Product equals $P', math: 'y($S - y) = $P'),
      (phrase: 'Standard quadratic equation', math: 'y^2 - ${S}y + $P = 0'),
      (phrase: 'Verified answers', math: '\\mathbf{$bigStr$uTex \\text{ and } $smlStr$uTex}'),
    ]);

    return QuadWordResult(
      storyType: 0,
      finalAnswersLaTeX: finalAnswers,
      workingsLaTeX: workings,
      steps: steps,
      canvasData: QuadWordCanvasData(
        diagramMode: 0,
        headerLaTeX: '\\text{Sum \\& Product Story: Sum} = $S, \\; \\text{Product} = $P',
        subHeaderLaTeX: '\\text{Equation: } y^2 - ${S}y + $P = 0',
        card1Title: 'Actual Sum',
        card1LaTeX: '$S',
        card2Title: 'Actual Product',
        card2LaTeX: '$P',
        card3Title: hasBadSub ? 'Good in Bigger' : 'Two Numbers',
        card3LaTeX: hasBadSub
            ? '\\mathbf{${_fmt(bigger - badCount.toDouble)}$uTex}'
            : '\\mathbf{$bigStr, \\; $smlStr}',
        mainBoxLaTeX: tableBox,
        bottomSummaryLaTeX: bottomSum,
      ),
    );
  }

  // ===========================================================================
  // STORY 1: DIFFERENCE & PRODUCT (Exercise 8.9 #5: Two Pencils)
  // ===========================================================================
  static QuadWordResult _solveDiffAndProduct({
    required String diffRaw,
    required String prodRaw,
    required String uSp,
    required String uTex,
    required String contextName,
  }) {
    final _QwFrac dF = _QwFrac.parse(diffRaw);
    final _QwFrac pF = _QwFrac.parse(prodRaw);
    if (!dF.isInt || !pF.isInt || dF.num <= 0 || pF.num <= 0) {
      throw const FormatException(
        'Enter positive whole numbers for the difference and product (e.g. 5 and 66).',
      );
    }
    final int d = dF.num;
    final int P = pF.num;

    final List<QuadWordStep> steps = [];
    final List<String> workings = [
      '\\textbf{Word Problem: Difference = } $d$uTex, \\; \\textbf{Product = } $P',
      '',
    ];

    steps.add(
      QuadWordStep(
        title: 'Step 1: Define the Smaller and Bigger Quantities Using \$x\$',
        description:
        '• Let the **shorter / smaller** quantity be **\$x\$**.\n'
            '• Because the two quantities **differ by \$$d\$**, the **longer / bigger** quantity is **\$x + $d\$**!',
        mathLinesLaTeX: [
          '\\text{Smaller quantity} = x',
          '\\text{Bigger quantity} = x + $d',
        ],
      ),
    );

    steps.add(
      QuadWordStep(
        title: 'Step 2: Multiply Them to Equal \$$P\$ & Rearrange to Standard Form (\$= 0\$)',
        description:
        '• Multiply **\$x\$** by **\$(x + $d)\$** and set it equal to **\$$P\$**.\n'
            '• Expand the bracket (**\$x^2 + ${d}x = $P\$**) and subtract **\$$P\$** from both sides so the RHS becomes **0**!',
        mathLinesLaTeX: [
          'x(x + $d) = $P',
          'x^2 + ${d}x = $P',
          '\\mathbf{x^2 + ${d}x - $P = 0}',
        ],
      ),
    );
    workings.addAll([
      '\\text{Let smaller} = x \\implies \\text{bigger} = x + $d',
      'x(x + $d) = $P \\implies x^2 + ${d}x - $P = 0',
      '',
    ]);

    final solved = _solveStandardQuadraticZeroSkipped(
      aOrig: 1,
      bOrig: d,
      cOrig: -P,
      v: 'x',
      startStepNo: 3,
    );
    steps.addAll(solved.solveSteps);
    workings.addAll(solved.solveWorkings);

    final double posRoot = solved.r1 > 0 ? solved.r1 : solved.r2;
    final double negRoot = solved.r1 <= 0 ? solved.r1 : solved.r2;
    final double bigger = posRoot + d;
    final String smlStr = _fmt(posRoot);
    final String bigStr = _fmt(bigger);

    steps.add(
      QuadWordStep(
        title: 'Step ${3 + solved.solveSteps.length}: Real-World Reality Check & Story Verification',
        description:
        '• **Reject the Negative Root!** A physical length/quantity cannot be negative (**\$x = ${_fmt(negRoot)}\$** is impossible), so we pick the positive root **\$x = $smlStr$uSp\$**!\n'
            '• Therefore the bigger quantity is **\$$smlStr + $d = $bigStr$uSp\$**.\n'
            '• **Verify:** Difference = \$$bigStr - $smlStr = $d\$ ✓ and Product = \$$bigStr \\times $smlStr = $P\$ ✓!',
        mathLinesLaTeX: [
          'x = $smlStr$uTex \\quad (\\text{reject } x = ${_fmt(negRoot)} < 0)',
          '\\text{Bigger} = $smlStr + $d = \\mathbf{$bigStr$uTex}',
          '\\text{Check: } $bigStr - $smlStr = $d \\; \\checkmark, \\quad $bigStr \\times $smlStr = $P \\; \\checkmark',
        ],
      ),
    );

    final String tableBox = _buildTranslationTable([
      (phrase: 'Smaller quantity', math: 'x'),
      (phrase: 'Bigger (differs by $d)', math: 'x + $d'),
      (phrase: 'Product equals $P', math: 'x(x + $d) = $P'),
      (phrase: 'Quadratic equation', math: 'x^2 + ${d}x - $P = 0'),
      (phrase: 'Positive solution', math: '\\mathbf{$smlStr$uTex \\text{ and } $bigStr$uTex}'),
    ]);

    return QuadWordResult(
      storyType: 1,
      finalAnswersLaTeX: {
        'Quadratic Equation': 'x^2 + ${d}x - $P = 0',
        'Smaller': '\\mathbf{$smlStr$uTex}',
        'Bigger': '\\mathbf{$bigStr$uTex}',
      },
      workingsLaTeX: [
        ...workings,
        '',
        '\\therefore \\; \\text{Smaller} = \\mathbf{$smlStr$uTex}, \\quad \\text{Bigger} = \\mathbf{$bigStr$uTex}',
      ],
      steps: steps,
      canvasData: QuadWordCanvasData(
        diagramMode: 0,
        headerLaTeX: '\\text{Difference \\& Product Story: Diff} = $d, \\; \\text{Product} = $P',
        subHeaderLaTeX: '\\text{Equation: } x^2 + ${d}x - $P = 0',
        card1Title: 'Difference',
        card1LaTeX: '$d$uTex',
        card2Title: 'Product',
        card2LaTeX: '$P',
        card3Title: 'Both Quantities',
        card3LaTeX: '\\mathbf{$smlStr, \\; $bigStr}',
        mainBoxLaTeX: tableBox,
        bottomSummaryLaTeX:
        '\\therefore \\; \\mathbf{$smlStr$uTex \\text{ and } $bigStr$uTex}',
      ),
    );
  }

  // ===========================================================================
  // STORY 2: RECTANGLE AREA & PERIMETER (Exercise 8.9 #6 & #7)
  // ===========================================================================
  static QuadWordResult _solveRectangle({
    required String perimRaw,
    required String areaRaw,
    required String unit,
  }) {
    final _QwFrac pF = _QwFrac.parse(perimRaw);
    final _QwFrac aF = _QwFrac.parse(areaRaw);
    if (pF.toDouble <= 0 || aF.toDouble <= 0) {
      throw const FormatException(
        'Perimeter and Area must both be positive numbers.',
      );
    }
    final _QwFrac halfP = pF / const _QwFrac(2, 1);
    if (!halfP.isInt || !aF.isInt) {
      throw const FormatException(
        'Half-perimeter (P ÷ 2) and Area should be whole numbers (e.g. P = 24, A = 35 or P = 60, A = 161).',
      );
    }
    final int P = pF.num;
    final int S = halfP.num; // L + B = P / 2
    final int A = aF.num;
    final String uTex = '\\text{ $unit}';

    final List<QuadWordStep> steps = [
      QuadWordStep(
        title: 'Step 1: Use the Perimeter Formula to Express Breadth in Terms of Length (\$x\$)',
        description:
        '• Recall that the **Perimeter of a Rectangle** is **\$P = 2(\\text{Length} + \\text{Breadth})\$**.\n'
            '• Divide both sides by **\$2\$** so we find **\$\\text{Length} + \\text{Breadth} = $P \\div 2 = $S$uTex\$**!\n'
            '• Let Length = **\$x\$**. Then Breadth = **\$$S - x\$**.',
        mathLinesLaTeX: [
          '2(L + B) = $P \\implies L + B = \\frac{$P}{2} = $S',
          '\\text{Let Length } (L) = x \\implies \\text{Breadth } (B) = $S - x',
        ],
      ),
      QuadWordStep(
        title: 'Step 2: Use the Area Formula (\$L \\times B = A\$) to Build the Quadratic Equation',
        description:
        '• Multiply Length (\$x\$) by Breadth (\$($S - x)\$) and set equal to Area (**\$$A\$**).\n'
            '• Expand the bracket (**\$${S}x - x^2 = $A\$**) and move every term to the RHS so **\$x^2\$** becomes **positive**!',
        mathLinesLaTeX: [
          '\\text{Area} = L \\times B = $A',
          'x($S - x) = $A',
          '${S}x - x^2 = $A',
          '\\mathbf{x^2 - ${S}x + $A = 0}',
        ],
      ),
    ];

    final List<String> workings = [
      '\\textbf{Rectangle Problem: Perimeter} = $P$uTex, \\; \\textbf{Area} = $A\\text{ $unit}^2',
      '',
      '2(L + B) = $P \\implies L + B = $S',
      '\\text{Let } L = x \\implies B = $S - x',
      'x($S - x) = $A \\implies ${S}x - x^2 = $A \\implies x^2 - ${S}x + $A = 0',
      '',
    ];

    final solved = _solveStandardQuadraticZeroSkipped(
      aOrig: 1,
      bOrig: -S,
      cOrig: A,
      v: 'x',
      startStepNo: 3,
    );
    steps.addAll(solved.solveSteps);
    workings.addAll(solved.solveWorkings);

    final double length = math.max(solved.r1, solved.r2);
    final double breadth = math.min(solved.r1, solved.r2);
    final String lStr = _fmt(length);
    final String bStr = _fmt(breadth);

    steps.add(
      QuadWordStep(
        title: 'Step ${3 + solved.solveSteps.length}: Assign Length (Longer) & Breadth (Shorter) + Verify!',
        description:
        '• By convention, the **Length** is the **longer** side (**$lStr $unit**) and the **Breadth (Width)** is the **shorter** side (**$bStr $unit**).\n'
            '• **Double-Check Both Rectangle Formulas:**\n'
            '  1. Perimeter = \$2($lStr + $bStr) = 2($S) = $P$uTex\$ ✓\n'
            '  2. Area = \$$lStr \\times $bStr = $A\\text{ $unit}^2\$ ✓',
        mathLinesLaTeX: [
          '\\text{Length} = \\mathbf{$lStr$uTex}, \\qquad \\text{Breadth} = \\mathbf{$bStr$uTex}',
          '\\text{Check: } 2($lStr + $bStr) = $P \\; \\checkmark, \\quad $lStr \\times $bStr = $A \\; \\checkmark',
        ],
      ),
    );

    return QuadWordResult(
      storyType: 2,
      finalAnswersLaTeX: {
        'Quadratic Equation': 'x^2 - ${S}x + $A = 0',
        'Length': '\\mathbf{$lStr$uTex}',
        'Breadth': '\\mathbf{$bStr$uTex}',
      },
      workingsLaTeX: [
        ...workings,
        '',
        '\\therefore \\; \\text{Length} = \\mathbf{$lStr$uTex}, \\quad \\text{Breadth} = \\mathbf{$bStr$uTex}',
      ],
      steps: steps,
      canvasData: QuadWordCanvasData(
        diagramMode: 1,
        rectLengthLabel: 'Length = x = $lStr $unit',
        rectBreadthLabel: 'Breadth = $S − x = $bStr $unit',
        rectAreaLabel: 'Area = $A $unit²',
        rectPerimLabel: 'Perimeter = $P $unit (L + B = $S $unit)',
        headerLaTeX: '\\text{Rectangle Diagram: } P = $P$uTex, \\; A = $A\\text{ $unit}^2',
        subHeaderLaTeX: '\\text{Equation: } x^2 - ${S}x + $A = 0',
        card1Title: 'Half-Perimeter (L+B)',
        card1LaTeX: '$S$uTex',
        card2Title: 'Length (L)',
        card2LaTeX: '\\mathbf{$lStr$uTex}',
        card3Title: 'Breadth (B)',
        card3LaTeX: '\\mathbf{$bStr$uTex}',
        bottomSummaryLaTeX:
        '\\therefore \\; \\text{Length} = \\mathbf{$lStr$uTex}, \\quad \\text{Breadth} = \\mathbf{$bStr$uTex}',
      ),
    );
  }

  // ===========================================================================
  // STORY 3: DIFFERENCE & SUM OF SQUARES (Exercise 8.9 #8: Anu & Sumbo Ages)
  // ===========================================================================
  static QuadWordResult _solveDiffAndSumOfSquares({
    required String diffRaw,
    required String sumSqRaw,
    required String uSp,
    required String uTex,
    required String contextName,
  }) {
    final _QwFrac dF = _QwFrac.parse(diffRaw);
    final _QwFrac sSqF = _QwFrac.parse(sumSqRaw);
    if (!dF.isInt || !sSqF.isInt || dF.num <= 0 || sSqF.num <= 0) {
      throw const FormatException(
        'Enter positive whole numbers for the difference and sum of squares (e.g. 15 and 725).',
      );
    }
    final int d = dF.num;
    final int S = sSqF.num;
    final int twoD = 2 * d;
    final int dSq = d * d;
    final int cRaw = dSq - S;

    final List<QuadWordStep> steps = [
      QuadWordStep(
        title: 'Step 1: Define Both Quantities Using \$x\$',
        description:
        '• Let the **younger / smaller** value be **\$x\$**.\n'
            '• Since the **older / bigger** value exceeds it by **\$$d\$**, write the bigger value as **\$x + $d\$**.',
        mathLinesLaTeX: [
          '\\text{Smaller} = x, \\qquad \\text{Bigger} = x + $d',
        ],
      ),
      QuadWordStep(
        title: 'Step 2: Translate "Sum of Their Squares = \$$S\$" & Expand Carefully!',
        description:
        '• Square BOTH expressions and add them together: **\$x^2 + (x + $d)^2 = $S\$**.\n'
            '• **WATCH OUT (Most Common Algebra Mistake!):** \$(x + $d)^2\$ does **NOT** equal \$x^2 + $dSq\$! Write it as \$(x + $d)(x + $d) = x^2 + ${twoD}x + $dSq\$ (never forget the middle **\$+${twoD}x\$** term!).\n'
            '• Combine \$x^2 + x^2 = 2x^2\$ and subtract **\$$S\$** from both sides so the RHS equals **0**!',
        mathLinesLaTeX: [
          'x^2 + (x + $d)^2 = $S',
          'x^2 + (x^2 + ${twoD}x + $dSq) = $S',
          '2x^2 + ${twoD}x + $dSq - $S = 0',
          '\\mathbf{${_quadEqTex(2, twoD, cRaw, 'x')}}',
        ],
      ),
    ];

    final List<String> workings = [
      '\\textbf{Word Problem: Difference} = $d, \\; \\textbf{Sum of Squares} = $S',
      '',
      'x^2 + (x + $d)^2 = $S',
      'x^2 + x^2 + ${twoD}x + $dSq = $S',
      _quadEqTex(2, twoD, cRaw, 'x'),
    ];

    final solved = _solveStandardQuadraticZeroSkipped(
      aOrig: 2,
      bOrig: twoD,
      cOrig: cRaw,
      v: 'x',
      startStepNo: 3,
    );
    steps.addAll(solved.solveSteps);
    workings.addAll(solved.solveWorkings);

    final double younger = solved.r1 > 0 ? solved.r1 : solved.r2;
    final double rejected = solved.r1 <= 0 ? solved.r1 : solved.r2;
    final double older = younger + d;
    final String yStr = _fmt(younger);
    final String oStr = _fmt(older);

    steps.add(
      QuadWordStep(
        title: 'Step ${3 + solved.solveSteps.length}: Reject Negative Root & Verify Both Squares!',
        description:
        '• Since an age/quantity cannot be negative, reject **\$x = ${_fmt(rejected)}\$** and keep **\$x = $yStr$uSp\$**!\n'
            '• Therefore the bigger value is **\$$yStr + $d = $oStr$uSp\$**.\n'
            '• **Verify:** \$$yStr^2 + $oStr^2 = ${_fmt(younger * younger)} + ${_fmt(older * older)} = $S\$ ✓!',
        mathLinesLaTeX: [
          '\\text{Smaller} = \\mathbf{$yStr$uTex}, \\qquad \\text{Bigger} = $yStr + $d = \\mathbf{$oStr$uTex}',
          '\\text{Check: } ($yStr)^2 + ($oStr)^2 = ${_fmt(younger * younger)} + ${_fmt(older * older)} = $S \\; \\checkmark',
        ],
      ),
    );

    final String tableBox = _buildTranslationTable([
      (phrase: 'Smaller / Younger', math: 'x'),
      (phrase: 'Bigger (exceeds by $d)', math: 'x + $d'),
      (phrase: 'Sum of squares = $S', math: 'x^2 + (x + $d)^2 = $S'),
      (phrase: 'Expanded quadratic', math: _quadEqTex(2, twoD, cRaw, 'x')),
      (phrase: 'Verified answers', math: '\\mathbf{$yStr$uTex \\text{ and } $oStr$uTex}'),
    ]);

    return QuadWordResult(
      storyType: 3,
      finalAnswersLaTeX: {
        'Quadratic Equation': _quadEqTex(2, twoD, cRaw, 'x'),
        'Smaller': '\\mathbf{$yStr$uTex}',
        'Bigger': '\\mathbf{$oStr$uTex}',
      },
      workingsLaTeX: [
        ...workings,
        '',
        '\\therefore \\; \\mathbf{$yStr$uTex \\text{ and } $oStr$uTex}',
      ],
      steps: steps,
      canvasData: QuadWordCanvasData(
        diagramMode: 0,
        headerLaTeX: '\\text{Difference \\& Sum of Squares: Diff} = $d, \\; \\text{Sum of Sq} = $S',
        subHeaderLaTeX: '\\text{Equation: } x^2 + (x + $d)^2 = $S',
        card1Title: 'Smaller',
        card1LaTeX: '\\mathbf{$yStr$uTex}',
        card2Title: 'Bigger',
        card2LaTeX: '\\mathbf{$oStr$uTex}',
        card3Title: 'Check Squares',
        card3LaTeX: '${_fmt(younger * younger)} + ${_fmt(older * older)} = $S',
        mainBoxLaTeX: tableBox,
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$yStr$uTex \\text{ and } $oStr$uTex}',
      ),
    );
  }

  // ===========================================================================
  // STORY 4: DIFFERENCE & DIFFERENCE OF SQUARES (Exercise 8.9 #9: Moyo & Adamu)
  // ===========================================================================
  static QuadWordResult _solveDiffAndDiffOfSquares({
    required String diffRaw,
    required String diffSqRaw,
    required String uSp,
    required String uTex,
    required String contextName,
  }) {
    final _QwFrac dF = _QwFrac.parse(diffRaw);
    final _QwFrac D = _QwFrac.parse(diffSqRaw);
    if (dF.toDouble <= 0 || D.toDouble <= 0) {
      throw const FormatException(
        'Enter positive values for both the difference and the difference of squares (e.g. 9 and 120).',
      );
    }

    final _QwFrac twoD = const _QwFrac(2, 1) * dF;
    final _QwFrac dSq = dF * dF;
    final _QwFrac rhs = D - dSq;
    final _QwFrac smaller = rhs / twoD;
    if (smaller.isNeg) {
      throw const FormatException(
        'Difference of squares must be greater than (difference)² so both heights are positive!',
      );
    }
    final _QwFrac bigger = smaller + dF;

    final String smlDisp = smaller.isInt
        ? smaller.toLaTeX()
        : '${smaller.toLaTeX()} = ${smaller.toMixedLaTeX()} \\; (${_fmt(smaller.toDouble)})';
    final String bigDisp = bigger.isInt
        ? bigger.toLaTeX()
        : '${bigger.toLaTeX()} = ${bigger.toMixedLaTeX()} \\; (${_fmt(bigger.toDouble)})';

    final List<QuadWordStep> steps = [
      QuadWordStep(
        title: 'Step 1: Define the Shorter and Taller Heights Using \$x\$',
        description:
        '• Let the **shorter** height be **\$x\$**.\n'
            '• Since the heights differ by **\$${dF.toLaTeX()}\$**, the **taller** height is **\$x + ${dF.toLaTeX()}\$**.',
        mathLinesLaTeX: [
          '\\text{Shorter} = x, \\qquad \\text{Taller} = x + ${dF.toLaTeX()}',
        ],
      ),
      QuadWordStep(
        title: 'Step 2: Write the Difference of Squares & Watch \$x^2\$ Cancel Cleanly!',
        description:
        '• Subtract the square of the shorter height from the square of the taller height: **\$(x + ${dF.toLaTeX()})^2 - x^2 = ${D.toLaTeX()}\$**.\n'
            '• Expand \$(x + ${dF.toLaTeX()})^2 = x^2 + ${twoD.toLaTeX()}x + ${dSq.toLaTeX()}\$.\n'
            '• **Nice Surprise (Don\'t Panic!):** Notice **\$x^2 - x^2 = 0\$**! The \$x^2\$ terms cancel completely, leaving a super simple linear equation!',
        mathLinesLaTeX: [
          '(x + ${dF.toLaTeX()})^2 - x^2 = ${D.toLaTeX()}',
          '(x^2 + ${twoD.toLaTeX()}x + ${dSq.toLaTeX()}) - x^2 = ${D.toLaTeX()}',
          '${twoD.toLaTeX()}x + ${dSq.toLaTeX()} = ${D.toLaTeX()}',
        ],
      ),
      QuadWordStep(
        title: 'Step 3: Solve for \$x\$ & Find Both Heights',
        description:
        '• Subtract **\$${dSq.toLaTeX()}\$** from both sides, then divide both sides by **\$${twoD.toLaTeX()}\$** and simplify the fraction to lowest terms.\n'
            '• Add **\$${dF.toLaTeX()}\$** to get the taller height!',
        mathLinesLaTeX: [
          '${twoD.toLaTeX()}x = ${D.toLaTeX()} - ${dSq.toLaTeX()} = ${rhs.toLaTeX()}',
          'x = \\frac{${rhs.toLaTeX()}}{${twoD.toLaTeX()}} = \\mathbf{$smlDisp}',
          '\\text{Taller} = ${smaller.toMixedLaTeX()} + ${dF.toLaTeX()} = \\mathbf{$bigDisp}',
        ],
      ),
      QuadWordStep(
        title: 'Step 4: Quick Verification Check Using Difference of Squares!',
        description:
        '• Remember **\$A^2 - B^2 = (A - B)(A + B)\$**! Checking: **\$(${bigger.toLaTeX()} - ${smaller.toLaTeX()})(${bigger.toLaTeX()} + ${smaller.toLaTeX()}) = ${dF.toLaTeX()} \\times ${(bigger + smaller).toLaTeX()} = ${D.toLaTeX()}\$** ✓!',
        mathLinesLaTeX: [
          '\\left(${bigger.toLaTeX()}\\right)^2 - \\left(${smaller.toLaTeX()}\\right)^2 = ${D.toLaTeX()} \\; \\checkmark',
        ],
      ),
    ];

    final String tableBox = _buildTranslationTable([
      (phrase: 'Shorter height', math: 'x'),
      (phrase: 'Taller height (diff = ${dF.toLaTeX()})', math: 'x + ${dF.toLaTeX()}'),
      (phrase: 'Difference of squares', math: '(x + ${dF.toLaTeX()})^2 - x^2 = ${D.toLaTeX()}'),
      (phrase: 'After x² cancels', math: '${twoD.toLaTeX()}x = ${rhs.toLaTeX()}'),
      (phrase: 'Exact heights', math: '\\mathbf{${smaller.toMixedLaTeX()} \\text{ and } ${bigger.toMixedLaTeX()}}'),
    ]);

    return QuadWordResult(
      storyType: 4,
      finalAnswersLaTeX: {
        'Shorter': '\\mathbf{${smaller.toMixedLaTeX()}$uTex} \\; (${_fmt(smaller.toDouble)})',
        'Taller': '\\mathbf{${bigger.toMixedLaTeX()}$uTex} \\; (${_fmt(bigger.toDouble)})',
      },
      workingsLaTeX: [
        '\\textbf{Difference of Squares Word Problem: Diff} = ${dF.toLaTeX()}, \\; \\textbf{Diff. of Squares} = ${D.toLaTeX()}',
        '',
        '(x + ${dF.toLaTeX()})^2 - x^2 = ${D.toLaTeX()}',
        'x^2 + ${twoD.toLaTeX()}x + ${dSq.toLaTeX()} - x^2 = ${D.toLaTeX()}',
        '${twoD.toLaTeX()}x = ${rhs.toLaTeX()} \\implies x = \\mathbf{$smlDisp}',
        '\\text{Taller} = ${smaller.toMixedLaTeX()} + ${dF.toLaTeX()} = \\mathbf{$bigDisp}',
      ],
      steps: steps,
      canvasData: QuadWordCanvasData(
        diagramMode: 0,
        headerLaTeX: '\\text{Difference of Squares Story: } (x + ${dF.toLaTeX()})^2 - x^2 = ${D.toLaTeX()}',
        subHeaderLaTeX: 'x^2 \\text{ cancels cleanly!} \\implies x = \\mathbf{${smaller.toMixedLaTeX()}}',
        card1Title: 'Shorter',
        card1LaTeX: '\\mathbf{${smaller.toMixedLaTeX()}}',
        card2Title: 'Taller',
        card2LaTeX: '\\mathbf{${bigger.toMixedLaTeX()}}',
        card3Title: 'Check Diff. Sq.',
        card3LaTeX: '${D.toLaTeX()} \\; \\checkmark',
        mainBoxLaTeX: tableBox,
        bottomSummaryLaTeX:
        '\\therefore \\; \\mathbf{${smaller.toMixedLaTeX()}$uTex \\text{ and } ${bigger.toMixedLaTeX()}$uTex}',
      ),
    );
  }

  // ===========================================================================
  // STORY 5: CUT-OFF POLES (Exercise 8.9 #10)
  // ===========================================================================
  static QuadWordResult _solveCutOffPoles({
    required String cutRaw,
    required String presentSumRaw,
    required String origProdRaw,
    required String unit,
  }) {
    final _QwFrac cF = _QwFrac.parse(cutRaw);
    final _QwFrac psF = _QwFrac.parse(presentSumRaw);
    final _QwFrac opF = _QwFrac.parse(origProdRaw);
    if (!cF.isInt || !psF.isInt || !opF.isInt || cF.num < 0 || psF.num <= 0 || opF.num <= 0) {
      throw const FormatException(
        'Enter positive whole numbers for cut amount, present sum, and original product (e.g. 2, 30, 285).',
      );
    }
    final int cut = cF.num;
    final int presentSum = psF.num;
    final int origProd = opF.num;
    final int origSum = presentSum + 2 * cut;
    final String uTex = '\\text{ $unit}';

    final List<QuadWordStep> steps = [
      QuadWordStep(
        title: 'Step 1: Recover the ORIGINAL Sum Before Cutting \$$cut$uTex\$ From Each Pole!',
        description:
        '• **Watch Out (Key Insight!):** Since **$cut $unit** was cut off **EACH** of the 2 poles, a total of **\$$cut + $cut = ${2 * cut}$uTex\$** was removed!\n'
            '• Add **\$${2 * cut}$uTex\$** back to the present sum (**\$$presentSum$uTex\$**) to recover the original sum: **\$$presentSum + ${2 * cut} = $origSum$uTex\$**!\n'
            '• Let the first original pole be **\$x\$**. Then the second original pole is **\$$origSum - x\$**.',
        mathLinesLaTeX: [
          '(x - $cut) + (y - $cut) = $presentSum \\implies x + y = $presentSum + ${2 * cut} = \\mathbf{$origSum}',
          '\\text{Original Pole 1} = x, \\qquad \\text{Original Pole 2} = $origSum - x',
        ],
      ),
      QuadWordStep(
        title: 'Step 2: Use the Original Product (\$$origProd\$) to Form the Quadratic Equation',
        description:
        '• Multiply the two **original** lengths together and set equal to **\$$origProd\$**.\n'
            '• Expand and rearrange so **\$x^2\$** is positive!',
        mathLinesLaTeX: [
          'x($origSum - x) = $origProd',
          '${origSum}x - x^2 = $origProd',
          '\\mathbf{x^2 - ${origSum}x + $origProd = 0}',
        ],
      ),
    ];

    final List<String> workings = [
      '\\textbf{Cut-Off Poles Problem: Cut} = $cut$uTex, \\; \\textbf{Present Sum} = $presentSum$uTex, \\; \\textbf{Orig. Product} = $origProd',
      '',
      '\\text{Original Sum} = $presentSum + 2($cut) = $origSum$uTex',
      'x($origSum - x) = $origProd \\implies x^2 - ${origSum}x + $origProd = 0',
      '',
    ];

    final solved = _solveStandardQuadraticZeroSkipped(
      aOrig: 1,
      bOrig: -origSum,
      cOrig: origProd,
      v: 'x',
      startStepNo: 3,
    );
    steps.addAll(solved.solveSteps);
    workings.addAll(solved.solveWorkings);

    final double origLong = math.max(solved.r1, solved.r2);
    final double origShort = math.min(solved.r1, solved.r2);
    final double remLong = origLong - cut;
    final double remShort = origShort - cut;

    final String oLS = _fmt(origLong);
    final String oSS = _fmt(origShort);
    final String rLS = _fmt(remLong);
    final String rSS = _fmt(remShort);

    steps.add(
      QuadWordStep(
        title: 'Step ${3 + solved.solveSteps.length}: Compare Original vs. Present Lengths & Verify!',
        description:
        '• **Original lengths (before cutting):** **$oLS $unit** (longer) and **$oSS $unit** (shorter)!\n'
            '• **Present lengths (after cutting $cut $unit from each):** **$rLS $unit** (longer) and **$rSS $unit** (shorter)!\n'
            '• **Verify Both Story Clues:**\n'
            '  1. Original Product = \$$oLS \\times $oSS = $origProd\$ ✓\n'
            '  2. Present Sum = \$$rLS + $rSS = $presentSum$uTex\$ ✓',
        mathLinesLaTeX: [
          '\\text{Original Shorter Pole} = \\mathbf{$oSS$uTex} \\quad (\\text{Longer} = $oLS$uTex)',
          '\\text{Present Shorter Pole (after cutting $cut)} = $oSS - $cut = \\mathbf{$rSS$uTex}',
          '\\text{Check: } $oLS \\times $oSS = $origProd \\; \\checkmark, \\quad $rLS + $rSS = $presentSum \\; \\checkmark',
        ],
      ),
    );

    return QuadWordResult(
      storyType: 5,
      finalAnswersLaTeX: {
        'Quadratic Equation': 'x^2 - ${origSum}x + $origProd = 0',
        'Original Shorter Pole': '\\mathbf{$oSS$uTex}',
        'Present Shorter Pole': '\\mathbf{$rSS$uTex}',
        'Both Original Poles': '$oLS$uTex \\text{ and } $oSS$uTex',
      },
      workingsLaTeX: [
        ...workings,
        '',
        '\\therefore \\; \\text{Original Poles} = $oLS$uTex, \\; $oSS$uTex \\quad (\\text{Shorter: } \\mathbf{$oSS$uTex} \\text{ orig. / } \\mathbf{$rSS$uTex} \\text{ present})',
      ],
      steps: steps,
      canvasData: QuadWordCanvasData(
        diagramMode: 2,
        pole1OrigLabel: 'Longer Pole: $oLS $unit',
        pole2OrigLabel: 'Shorter Pole: $oSS $unit',
        poleCutLabel: '−$cut $unit',
        pole1RemLabel: 'Remaining: $rLS $unit',
        pole2RemLabel: 'Remaining: $rSS $unit',
        headerLaTeX: '\\text{Cut-Off Poles Diagram: Orig. Sum} = $origSum$uTex, \\; \\text{Orig. Prod} = $origProd',
        subHeaderLaTeX: '\\text{Equation: } x^2 - ${origSum}x + $origProd = 0',
        card1Title: 'Orig. Shorter',
        card1LaTeX: '\\mathbf{$oSS$uTex}',
        card2Title: 'Present Shorter',
        card2LaTeX: '\\mathbf{$rSS$uTex}',
        card3Title: 'Orig. Longer',
        card3LaTeX: '$oLS$uTex',
        bottomSummaryLaTeX:
        '\\text{Shorter Pole: } \\mathbf{$oSS$uTex} \\text{ (before cutting)} \\; | \\; \\mathbf{$rSS$uTex} \\text{ (after cutting)}',
      ),
    );
  }

  // ===========================================================================
  // STORY 6: NUMBER SENTENCE (`a·x² + b·x = c·x + d`, covers Ex 8.9 #1 & more!)
  // ===========================================================================
  static QuadWordResult _solveNumberSentence({
    required String lhsSqRaw,
    required String lhsXRaw,
    required String rhsXRaw,
    required String rhsConstRaw,
  }) {
    final _QwFrac aF = _QwFrac.parse(lhsSqRaw, defaultIfEmpty: 0);
    final _QwFrac bF = _QwFrac.parse(lhsXRaw, defaultIfEmpty: 0);
    final _QwFrac cF = _QwFrac.parse(rhsXRaw, defaultIfEmpty: 0);
    final _QwFrac dF = _QwFrac.parse(rhsConstRaw, defaultIfEmpty: 0);

    // Equation: aF*x² + bF*x = cF*x + dF  =>  aF*x² + (bF - cF)*x - dF = 0
    final _QwFrac linCoeff = bF - cF;
    final _QwFrac constTerm = -dF;

    final String lhsTex =
        '${aF.isZero ? '' : '${aF.toLaTeX()}x^2'}${bF.isZero ? '' : '${!aF.isZero && !bF.isNeg ? ' + ' : ''}${bF.toLaTeX()}x'}';
    final String rhsTex =
        '${cF.isZero ? '' : '${cF.toLaTeX()}x'}${dF.isZero ? '' : '${!cF.isZero && !dF.isNeg ? ' + ' : ' '}${dF.toLaTeX()}'}';
    final String origEq =
        '${lhsTex.trim().isEmpty ? '0' : lhsTex.trim()} = ${rhsTex.trim().isEmpty ? '0' : rhsTex.trim()}';

    // Linear case (like Exercise 8.9 #1: 4x = 7x - 27!)
    if (aF.isZero) {
      if (linCoeff.isZero) {
        throw const FormatException(
          'The x-terms cancel out completely — please check your numbers!',
        );
      }
      final _QwFrac ans = dF / linCoeff;
      final String ansDisp = ans.isInt
          ? ans.toLaTeX()
          : '${ans.toLaTeX()} = ${ans.toMixedLaTeX()}';
      final String tableBox = _buildTranslationTable([
        (phrase: 'Let the unknown number be', math: 'x'),
        (phrase: 'Translated equation', math: origEq),
        (phrase: 'Collect x-terms', math: '${linCoeff.toLaTeX()}x = ${dF.toLaTeX()}'),
        (phrase: 'Solved number', math: '\\mathbf{x = $ansDisp}'),
      ]);

      return QuadWordResult(
        storyType: 6,
        finalAnswersLaTeX: {
          'Equation': origEq,
          'Unknown Number (x)': '\\mathbf{x = $ansDisp}',
        },
        workingsLaTeX: [
          '\\textbf{Number Sentence: } $origEq',
          '${bF.toLaTeX()}x - ${cF.toLaTeX()}x = ${dF.toLaTeX()}',
          '${linCoeff.toLaTeX()}x = ${dF.toLaTeX()}',
          'x = \\frac{${dF.toLaTeX()}}{${linCoeff.toLaTeX()}} = \\mathbf{$ansDisp}',
        ],
        steps: [
          QuadWordStep(
            title: 'Step 1: Translate the English Sentence Into an Equation',
            description:
            '• Let the unknown number be **\$x\$**.\n'
                '• Translate each phrase word-for-word (remember: **"27 less than 7x"** means **\$7x - 27\$**, NOT \$27 - 7x\$!) to get **\$$origEq\$**.',
            mathLinesLaTeX: [origEq],
          ),
          QuadWordStep(
            title: 'Step 2: Collect Like Terms & Solve for \$x\$',
            description:
            '• Move the \$x\$-term from the RHS to the LHS (flipping its sign!), combine like terms, and divide both sides by **\$${linCoeff.toLaTeX()}\$**!',
            mathLinesLaTeX: [
              '${linCoeff.toLaTeX()}x = ${dF.toLaTeX()}',
              'x = \\frac{${dF.toLaTeX()}}{${linCoeff.toLaTeX()}} = \\mathbf{$ansDisp}',
            ],
          ),
        ],
        canvasData: QuadWordCanvasData(
          diagramMode: 0,
          headerLaTeX: '\\text{Number Sentence Translation: } $origEq',
          subHeaderLaTeX: '\\text{Solved Number: } \\mathbf{x = $ansDisp}',
          card1Title: 'LHS',
          card1LaTeX: lhsTex.trim().isEmpty ? '0' : lhsTex.trim(),
          card2Title: 'RHS',
          card2LaTeX: rhsTex.trim().isEmpty ? '0' : rhsTex.trim(),
          card3Title: 'Number (x)',
          card3LaTeX: '\\mathbf{$ansDisp}',
          mainBoxLaTeX: tableBox,
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = $ansDisp}',
        ),
      );
    }

    // Quadratic Number Sentence
    if (!aF.isInt || !linCoeff.isInt || !constTerm.isInt) {
      throw const FormatException(
        'Please enter whole-number coefficients for quadratic number sentences.',
      );
    }

    final int A = aF.num;
    final int B = linCoeff.num;
    final int C = constTerm.num;

    final List<QuadWordStep> steps = [
      QuadWordStep(
        title: 'Step 1: Translate the Number Sentence & Rearrange to Standard Form (\$= 0\$)',
        description:
        '• Let the unknown number be **\$x\$**.\n'
            '• Translate both sides into **\$$origEq\$**, then move all RHS terms across to the LHS (flipping their signs!) so RHS = **0**.',
        mathLinesLaTeX: [origEq, _quadEqTex(A, B, C, 'x')],
      ),
    ];
    final List<String> workings = [
      '\\textbf{Quadratic Number Sentence: } $origEq',
      _quadEqTex(A, B, C, 'x'),
      '',
    ];

    final solved = _solveStandardQuadraticZeroSkipped(
      aOrig: A,
      bOrig: B,
      cOrig: C,
      v: 'x',
      startStepNo: 2,
    );
    steps.addAll(solved.solveSteps);
    workings.addAll(solved.solveWorkings);

    final String r1S = _fmt(solved.r1);
    final String r2S = _fmt(solved.r2);
    final String tableBox = _buildTranslationTable([
      (phrase: 'Translated equation', math: origEq),
      (phrase: 'Standard quadratic', math: _quadEqTex(A, B, C, 'x')),
      (phrase: 'Solved values of x', math: '\\mathbf{x = $r1S \\text{ or } $r2S}'),
    ]);

    return QuadWordResult(
      storyType: 6,
      finalAnswersLaTeX: {
        'Standard Quadratic': _quadEqTex(A, B, C, 'x'),
        'Number (x)': '\\mathbf{x = $r1S \\text{ or } $r2S}',
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: QuadWordCanvasData(
        diagramMode: 0,
        headerLaTeX: '\\text{Quadratic Number Sentence: } $origEq',
        subHeaderLaTeX: '\\text{Roots: } \\mathbf{x = $r1S \\text{ or } $r2S}',
        card1Title: 'Equation',
        card1LaTeX: _quadEqTex(A, B, C, 'x'),
        card2Title: 'Root 1',
        card2LaTeX: '\\mathbf{$r1S}',
        card3Title: 'Root 2',
        card3LaTeX: '\\mathbf{$r2S}',
        mainBoxLaTeX: tableBox,
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = $r1S \\text{ or } $r2S}',
      ),
    );
  }
}