import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'ss1_difference_of_two_squares_models.dart';

/// Exact Rational Number helper for fraction coefficients (e.g. 1/4, 1/225, 4/25, 1/9)
/// and exact square roots of fractions.
class _DosFrac {
  final int num;
  final int den;

  const _DosFrac(this.num, [this.den = 1]);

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

  factory _DosFrac.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _DosFrac(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _DosFrac(sign * (an ~/ g), ad ~/ g);
  }

  factory _DosFrac.parse(String raw, {int defaultIfEmpty = 1}) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(',', '').trim();
    if (s.isEmpty) return _DosFrac(defaultIfEmpty, 1);

    final RegExp mixedReg = RegExp(r'^([+-]?\d+)\s+(\d+)\s*/\s*(\d+)$');
    final Match? mm = mixedReg.firstMatch(s);
    if (mm != null) {
      final int w = int.parse(mm.group(1)!);
      final int n = int.parse(mm.group(2)!);
      final int d = int.parse(mm.group(3)!);
      final int sign = w < 0 ? -1 : 1;
      return _DosFrac.from(sign * (w.abs() * d + n), d);
    }

    final RegExp fracReg = RegExp(r'^([+-]?\d+)\s*/\s*(\d+)$');
    final Match? fm = fracReg.firstMatch(s);
    if (fm != null) {
      return _DosFrac.from(int.parse(fm.group(1)!), int.parse(fm.group(2)!));
    }

    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0].isEmpty ? '0' : p[0]) * d + int.parse(p[1]);
      return _DosFrac.from(neg ? -n : n, d);
    }

    return _DosFrac.from(int.parse(s), 1);
  }

  _DosFrac operator *(_DosFrac o) => _DosFrac.from(num * o.num, den * o.den);
  _DosFrac operator /(_DosFrac o) {
    if (o.num == 0) throw const FormatException('Cannot divide by zero.');
    return _DosFrac.from(num * o.den, den * o.num);
  }

  bool get isInt => den == 1;
  bool get isOne => num == 1 && den == 1;
  bool get isMixed => den != 1 && num.abs() > den;
  double get toDouble => num / den;

  _DosFrac? exactSqrt() {
    if (num < 0) return null;
    final int rn = math.sqrt(num).round();
    final int rd = math.sqrt(den).round();
    if (rn * rn == num && rd * rd == den) {
      return _DosFrac.from(rn, rd);
    }
    return null;
  }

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

  String reciprocalLaTeX() {
    if (num == 0) throw const FormatException('Zero has no reciprocal.');
    final String sign = num < 0 ? '-' : '';
    final int an = num.abs();
    if (an == 1) return '$sign$den';
    return '$sign\\frac{$den}{$an}';
  }
}

class DifferenceOfTwoSquaresLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<DiffSquaresPreset> examPresets = [
    DiffSquaresPreset(
      chipLabel: "Classic: b² − 121",
      isEquation: false,
      shapeType: 0,
      leftCoeff: "1",
      leftVar: "b",
      rightCoeff: "121",
      rightVar: "",
    ),
    DiffSquaresPreset(
      chipLabel: "HCF & Perfect Squares: 36x² − 225",
      isEquation: false,
      shapeType: 0,
      leftCoeff: "36",
      leftVar: "x",
      rightCoeff: "225",
      rightVar: "",
    ),
    DiffSquaresPreset(
      chipLabel: "Pull HCF First: 3y² − 75",
      isEquation: false,
      shapeType: 0,
      leftCoeff: "3",
      leftVar: "y",
      rightCoeff: "75",
      rightVar: "",
    ),
    DiffSquaresPreset(
      chipLabel: "Number First: 121 − 25b²",
      isEquation: false,
      shapeType: 0,
      leftCoeff: "121",
      leftVar: "",
      rightCoeff: "25",
      rightVar: "b",
    ),
    DiffSquaresPreset(
      chipLabel: "Fraction Square: 1/225 − 4c²",
      isEquation: false,
      shapeType: 0,
      leftCoeff: "1/225",
      leftVar: "",
      rightCoeff: "4",
      rightVar: "c",
    ),
    DiffSquaresPreset(
      chipLabel: "Two Variables + HCF: 27p² − 3q²",
      isEquation: false,
      shapeType: 0,
      leftCoeff: "27",
      leftVar: "p",
      rightCoeff: "3",
      rightVar: "q",
    ),
    DiffSquaresPreset(
      chipLabel: "Bracket First: (x + y)² − 9",
      isEquation: false,
      shapeType: 1,
      brP: "1",
      brV1: "x",
      brSign: "+",
      brQ: "1",
      brV2: "y",
      rightCoeff: "9",
    ),
    DiffSquaresPreset(
      chipLabel: "Watch Minus Sign: 100 − (2a − 3b)²",
      isEquation: false,
      shapeType: 2,
      leftCoeff: "100",
      brP: "2",
      brV1: "a",
      brSign: "-",
      brQ: "3",
      brV2: "b",
    ),
    DiffSquaresPreset(
      chipLabel: "Solve Rearranged: 169 = a²",
      isEquation: true,
      shapeType: 0,
      leftCoeff: "169",
      leftVar: "",
      rightCoeff: "1",
      rightVar: "a",
      isLhsEqualsRhs: true,
    ),
    DiffSquaresPreset(
      chipLabel: "Solve With HCF: 3x² − 75 = 0",
      isEquation: true,
      shapeType: 0,
      leftCoeff: "3",
      leftVar: "x",
      rightCoeff: "75",
      rightVar: "",
    ),
    DiffSquaresPreset(
      chipLabel: "Solve Fractions: (4/25)u² − 1/9 = 0",
      isEquation: true,
      shapeType: 0,
      leftCoeff: "4/25",
      leftVar: "u",
      rightCoeff: "1/9",
      rightVar: "",
    ),
    DiffSquaresPreset(
      chipLabel: "Solve Equation: 4x² = 25",
      isEquation: true,
      shapeType: 0,
      leftCoeff: "4",
      leftVar: "x",
      rightCoeff: "25",
      rightVar: "",
      isLhsEqualsRhs: true,
    ),
  ];

  /// Formats a variable squared, e.g. "x" -> "x^2", "pq" -> "p^2q^2", "" -> "".
  static String _varSquaredLaTeX(String v) {
    final String clean = v.replaceAll(RegExp(r'[^a-zA-Z]'), '');
    if (clean.isEmpty) return '';
    return clean.split('').map((ch) => '$ch^2').join('');
  }

  /// Formats a coefficient paired with an optional variable string (e.g. 4, "c" -> "4c"; 1, "b" -> "b").
  static String _coeffVarLaTeX(_DosFrac c, String v) {
    final String cleanV = v.replaceAll(RegExp(r'[^a-zA-Z]'), '');
    if (cleanV.isEmpty) return c.toLaTeX();
    if (c.isOne) return cleanV;
    return '${c.toLaTeX()}$cleanV';
  }

  static String _coeffVarPlain(_DosFrac c, String v) {
    final String cleanV = v.replaceAll(RegExp(r'[^a-zA-Z]'), '');
    final String cStr = c.isInt ? '${c.num}' : '${c.num}/${c.den}';
    if (cleanV.isEmpty) return cStr;
    if (c.isOne) return cleanV;
    return '$cStr$cleanV';
  }

  static String _coeffVarSqLaTeX(_DosFrac c, String v) {
    final String sq = _varSquaredLaTeX(v);
    if (sq.isEmpty) return c.toLaTeX();
    if (c.isOne) return sq;
    return '${c.toLaTeX()}$sq';
  }

  static String _wrapIfCompound(String termTex, _DosFrac c, String v) {
    final bool needsParens = !c.isInt || (!c.isOne && v.isNotEmpty) || v.length > 1;
    return needsParens ? '\\left($termTex\\right)^2' : '${termTex}^2';
  }

  // ===========================================================================
  // MASTER SOLVER
  // ===========================================================================
  static DiffSquaresResult solve({
    required bool isEquation,
    required int shapeType,
    required String leftCoeffRaw,
    String leftVarRaw = '',
    String midSign = '-',
    required String rightCoeffRaw,
    String rightVarRaw = '',
    String brPRaw = '1',
    String brV1Raw = 'x',
    String brSign = '+',
    String brQRaw = '1',
    String brV2Raw = 'y',
    bool isLhsEqualsRhs = false,
  }) {
    try {
      // GUARDRAIL: Sum of Two Squares check!
      if (midSign == '+' && !(isEquation && isLhsEqualsRhs)) {
        return DiffSquaresResult.error(
          isEquation: isEquation,
          message:
          'Watch Out! That has a PLUS (+) sign (a Sum of Two Squares: A² + B²). The identity A² − B² = (A − B)(A + B) ONLY works when the two squares are separated by a MINUS (−) sign! Tap the sign button to change + to −.',
        );
      }

      if (shapeType == 1 || shapeType == 2) {
        return _solveBracketedDiffSquares(
          shapeType: shapeType,
          constRaw: shapeType == 1 ? rightCoeffRaw : leftCoeffRaw,
          brPRaw: brPRaw,
          brV1Raw: brV1Raw,
          brSign: brSign,
          brQRaw: brQRaw,
          brV2Raw: brV2Raw,
        );
      }

      // -----------------------------------------------------------------------
      // SHAPE 0: STANDARD `c1·v1² − c2·v2²` (OR EQUATION `c1·v1² = c2·v2²`)
      // -----------------------------------------------------------------------
      final _DosFrac c1 = _DosFrac.parse(leftCoeffRaw, defaultIfEmpty: 1);
      final _DosFrac c2 = _DosFrac.parse(rightCoeffRaw, defaultIfEmpty: 1);
      final String v1 = leftVarRaw.replaceAll(RegExp(r'[^a-zA-Z]'), '');
      final String v2 = rightVarRaw.replaceAll(RegExp(r'[^a-zA-Z]'), '');

      if (c1.num <= 0 || c2.num <= 0) {
        throw const FormatException(
          'Enter positive numbers for both squares (the minus sign between them is handled automatically!).',
        );
      }

      final String leftTermOrig = _coeffVarSqLaTeX(c1, v1);
      final String rightTermOrig = _coeffVarSqLaTeX(c2, v2);
      final String diffExprOrig = '$leftTermOrig - $rightTermOrig';
      final String origFullLaTeX = isEquation
          ? (isLhsEqualsRhs
          ? '$leftTermOrig = $rightTermOrig'
          : '$diffExprOrig = 0')
          : diffExprOrig;

      final List<DiffSquaresStep> steps = [];
      final List<String> workings = [
        '\\textbf{${isEquation ? 'Solve Using Difference of Two Squares:' : 'Factorise Using Difference of Two Squares:'}} \\quad $origFullLaTeX',
        '',
      ];
      int stepNo = 1;

      // Step 1: Rearrange if `LHS = RHS` (e.g. 169 = a² or 4x² = 25)
      if (isEquation && isLhsEqualsRhs) {
        steps.add(
          DiffSquaresStep(
            title: 'Step $stepNo: Move Everything to the Left-Hand Side (\$= 0\$)',
            description:
            '• **Goal:** To use Difference of Two Squares to solve an equation, the Right-Hand Side MUST be **0**!\n'
                '• Subtract **\$$rightTermOrig\$** from **BOTH** sides so it crosses over to the LHS with a **minus (−)** sign.',
            mathLinesLaTeX: [
              origFullLaTeX,
              '$diffExprOrig = 0',
            ],
          ),
        );
        workings.addAll([
          '\\textbf{Step $stepNo: Rearrange so RHS = 0}',
          '$diffExprOrig = 0',
          '',
        ]);
        stepNo++;
      }

      // Step 2: Check for Common Integer HCF (when both coefficients are integers with gcd > 1)
      int hcfOut = 1;
      _DosFrac r1 = c1;
      _DosFrac r2 = c2;
      if (c1.isInt && c2.isInt) {
        final int g = _DosFrac.gcd(c1.num, c2.num);
        if (g > 1) {
          // Always extract HCF if (c1/g) and (c2/g) are perfect squares (e.g. 3y²-75 -> 3(y²-25), 36x²-225 -> 9(4x²-25))
          final _DosFrac test1 = _DosFrac.from(c1.num ~/ g, 1);
          final _DosFrac test2 = _DosFrac.from(c2.num ~/ g, 1);
          if (test1.exactSqrt() != null && test2.exactSqrt() != null) {
            hcfOut = g;
            r1 = test1;
            r2 = test2;
          }
        }
      }

      final _DosFrac? root1 = r1.exactSqrt();
      final _DosFrac? root2 = r2.exactSqrt();
      if (root1 == null || root2 == null) {
        throw const FormatException(
          'After checking for a common factor, both coefficients must be perfect squares (like 1, 4, 9, 16, 25, 36, 49, 64, 81, 100, 121, 144, 169, 225, or fractions like 4/25 and 1/9)!',
        );
      }

      final String innerDiffLaTeX =
          '${_coeffVarSqLaTeX(r1, v1)} - ${_coeffVarSqLaTeX(r2, v2)}';

      // Bonus check: were the original c1, c2 ALSO perfect squares before HCF? (like Textbook Example 8: 36x² - 225!)
      final _DosFrac? origSq1 = c1.exactSqrt();
      final _DosFrac? origSq2 = c2.exactSqrt();
      final bool bothOrigAlsoPerfectSquares =
          hcfOut > 1 && origSq1 != null && origSq2 != null;

      if (hcfOut > 1) {
        final String actionText = isEquation
            ? '• **Simplify First!** Notice that **\$$hcfOut\$** divides cleanly into BOTH **\$${c1.toLaTeX()}\$** and **\$${c2.toLaTeX()}\$**.\n'
            '• Divide every term on both sides by **\$$hcfOut\$** (\$0 \\div $hcfOut = 0\$) to reveal clean perfect squares: **\$$innerDiffLaTeX = 0\$**!'
            : '• **Always Pull Out the HCF First!** Notice that **\$$hcfOut\$** is the Highest Common Factor of **\$${c1.toLaTeX()}\$** and **\$${c2.toLaTeX()}\$**.\n'
            '• Factor **\$$hcfOut\$** outside a bracket: **\$$hcfOut($innerDiffLaTeX)\$** — now both terms inside are clean, smaller perfect squares!';
        steps.add(
          DiffSquaresStep(
            title: isEquation
                ? 'Step $stepNo: Divide Every Term by the Common Factor (\$$hcfOut\$)'
                : 'Step $stepNo: Pull Out the Highest Common Factor (\$$hcfOut\$) First',
            description: actionText,
            mathLinesLaTeX: isEquation
                ? ['$diffExprOrig = 0', '$innerDiffLaTeX = 0']
                : [diffExprOrig, '= $hcfOut($innerDiffLaTeX)'],
          ),
        );
        workings.addAll([
          '\\textbf{Step $stepNo: ${isEquation ? 'Divide Through by HCF = $hcfOut' : 'Factor Out HCF = $hcfOut'}}',
          isEquation ? '$innerDiffLaTeX = 0' : '= $hcfOut($innerDiffLaTeX)',
          '',
        ]);
        stepNo++;
      }

      // Step 3: Rewrite each term as a clear Perfect Square (A)² − (B)²
      final String aLaTeX = _coeffVarLaTeX(root1, v1);
      final String bLaTeX = _coeffVarLaTeX(root2, v2);
      final String aPlain = _coeffVarPlain(root1, v1);
      final String bPlain = _coeffVarPlain(root2, v2);

      final String aSqWrapped = _wrapIfCompound(aLaTeX, root1, v1);
      final String bSqWrapped = _wrapIfCompound(bLaTeX, root2, v2);

      final String fracRootNote = (!r1.isInt || !r2.isInt)
          ? '\n• **Fraction Square-Root Tip:** Take the square root of the **top** and **bottom** separately (for example, \$\\sqrt{\\frac{${r1.num}}{${r1.den}}} = \\frac{${root1.num}}{${root1.den}}\$ and \$\\sqrt{\\frac{${r2.num}}{${r2.den}}} = \\frac{${root2.num}}{${root2.den}}\$)!'
          : '';

      steps.add(
        DiffSquaresStep(
          title: 'Step $stepNo: Rewrite Both Terms as Perfect Squares (\$A^2 - B^2\$)',
          description:
          '• **Spot the Two Squares:** Find what was squared to make each term:\n'
              '  1. First square **\$A\$**: \$\\sqrt{${_coeffVarSqLaTeX(r1, v1)}} = \\mathbf{$aLaTeX}\$\n'
              '  2. Second square **\$B\$**: \$\\sqrt{${_coeffVarSqLaTeX(r2, v2)}} = \\mathbf{$bLaTeX}\$$fracRootNote',
          mathLinesLaTeX: [
            'A = $aLaTeX, \\quad B = $bLaTeX',
            hcfOut > 1 && !isEquation
                ? '= $hcfOut\\left[$aSqWrapped - $bSqWrapped\\right]'
                : '$aSqWrapped - $bSqWrapped${isEquation ? ' = 0' : ''}',
          ],
        ),
      );
      workings.addAll([
        '\\textbf{Step $stepNo: Express as } A^2 - B^2 \\text{ with } A = $aLaTeX, \\; B = $bLaTeX',
        hcfOut > 1 && !isEquation
            ? '= $hcfOut\\left[$aSqWrapped - $bSqWrapped\\right]'
            : '$aSqWrapped - $bSqWrapped${isEquation ? ' = 0' : ''}',
        '',
      ]);
      stepNo++;

      // Step 4: Apply the Identity A² − B² = (A − B)(A + B)
      final String bracketMinus = '$aLaTeX - $bLaTeX';
      final String bracketPlus = '$aLaTeX + $bLaTeX';
      final String coreFactored = '($bracketMinus)($bracketPlus)';
      final String fullFactored =
      (hcfOut > 1 && !isEquation) ? '$hcfOut$coreFactored' : coreFactored;
      final String factoredPlain =
          '${hcfOut > 1 && !isEquation ? '$hcfOut' : ''}($aPlain − $bPlain)($aPlain + $bPlain)';

      final String bonusEx8Note = bothOrigAlsoPerfectSquares && !isEquation
          ? '\n• **Alternative Method Check:** Even if you factored immediately as \$($origSq1${v1.isEmpty ? '' : v1} - $origSq2${v2.isEmpty ? '' : v2})($origSq1${v1.isEmpty ? '' : v1} + $origSq2${v2.isEmpty ? '' : v2})\$, pulling out **\$${math.sqrt(hcfOut).round()}\$** from EACH bracket gives \$${math.sqrt(hcfOut).round()} \\times ${math.sqrt(hcfOut).round()} = $hcfOut\$, matching **\$$fullFactored\$**!'
          : '';

      steps.add(
        DiffSquaresStep(
          title: 'Step $stepNo: Apply the Identity \$A^2 - B^2 = (A - B)(A + B)\$',
          description:
          '• **Why does this identity work?** When you expand \$(A - B)(A + B) = A^2 + AB - AB - B^2\$, the two middle terms **\$+AB\$** and **\$-AB\$** cancel to **0**!\n'
              '• Plug **\$A = $aLaTeX\$** and **\$B = $bLaTeX\$** into **(First − Second)(First + Second)**!$bonusEx8Note',
          mathLinesLaTeX: [
            'A^2 - B^2 = (A - B)(A + B)',
            '\\therefore \\; \\mathbf{$fullFactored}${isEquation ? ' = 0' : ''}',
          ],
        ),
      );
      workings.addAll([
        '\\textbf{Step $stepNo: Apply } A^2 - B^2 = (A - B)(A + B)',
        '\\therefore \\; \\mathbf{$fullFactored}${isEquation ? ' = 0' : ''}',
      ]);
      stepNo++;

      final Map<String, String> finalAnswers = {
        'A and B': 'A = $aLaTeX, \\quad B = $bLaTeX',
        'Factored Form': '\\mathbf{$fullFactored}',
      };

      // Step 5 & 6 (Equation Mode Only — requires single unknown variable!)
      String bottomSummary = '\\therefore \\; \\mathbf{$fullFactored}';
      if (isEquation) {
        final bool v1HasSingle = v1.length == 1 && v2.isEmpty;
        final bool v2HasSingle = v2.length == 1 && v1.isEmpty;
        if (!v1HasSingle && !v2HasSingle) {
          throw const FormatException(
            'To solve an equation for numerical roots, include exactly one variable letter (e.g. 4x² − 25 = 0 or 169 = a²).',
          );
        }

        final String unk = v1HasSingle ? v1 : v2;
        final _DosFrac posRoot = v1HasSingle ? (root2 / root1) : (root1 / root2);
        final _DosFrac negRoot = _DosFrac(-posRoot.num, posRoot.den);

        final String posDisp = posRoot.isInt
            ? posRoot.toLaTeX()
            : (posRoot.isMixed
            ? '${posRoot.toLaTeX()} = ${posRoot.toMixedLaTeX()}'
            : posRoot.toLaTeX());
        final String negDisp = negRoot.isInt
            ? negRoot.toLaTeX()
            : (negRoot.isMixed
            ? '${negRoot.toLaTeX()} = ${negRoot.toMixedLaTeX()}'
            : negRoot.toLaTeX());

        final String divDetail = v1HasSingle
            ? (root1.isOne
            ? ''
            : (root1.isInt
            ? '$unk = \\frac{${root2.toLaTeX()}}{${root1.toLaTeX()}} \\text{ or } \\frac{-${root2.toLaTeX()}}{${root1.toLaTeX()}}'
            : '$unk = ${root2.toLaTeX()} \\div ${root1.toLaTeX()} = ${root2.toLaTeX()} \\times ${root1.reciprocalLaTeX()}'))
            : (root2.isOne
            ? ''
            : (root2.isInt
            ? '$unk = \\frac{${root1.toLaTeX()}}{${root2.toLaTeX()}} \\text{ or } \\frac{-${root1.toLaTeX()}}{${root2.toLaTeX()}}'
            : '$unk = ${root1.toLaTeX()} \\div ${root2.toLaTeX()} = ${root1.toLaTeX()} \\times ${root2.reciprocalLaTeX()}'));

        final List<String> solveLines = [
          '\\text{Either } $bracketMinus = 0 \\quad \\text{or} \\quad $bracketPlus = 0',
          v1HasSingle
              ? '$aLaTeX = $bLaTeX \\quad \\text{or} \\quad $aLaTeX = -$bLaTeX'
              : '$aLaTeX = $bLaTeX \\quad \\text{or} \\quad $bLaTeX = -$aLaTeX',
          if (divDetail.isNotEmpty) divDetail,
          '\\therefore \\; \\mathbf{$unk = $posDisp \\text{ or } $negDisp}',
        ];

        steps.add(
          DiffSquaresStep(
            title: 'Step $stepNo: Set Each Bracket Equal to Zero (Zero Product Rule)',
            description:
            '• Because **\$($bracketMinus)($bracketPlus) = 0\$**, either the first bracket equals **0** OR the second bracket equals **0**!\n'
                '• Solve each linear equation${(!root1.isInt || !root2.isInt) ? ' (using **Keep, Change, Flip** when dividing fractions!)' : ''} to obtain BOTH the positive and negative root!',
            mathLinesLaTeX: solveLines,
          ),
        );
        workings.addAll([
          '',
          '\\textbf{Step $stepNo: Solve Each Bracket Equal to Zero}',
          ...solveLines,
        ]);
        stepNo++;

        // Verification Check
        final _DosFrac posSq = posRoot * posRoot;
        final _DosFrac checkTerm1 = v1HasSingle ? (c1 * posSq) : c1;
        final _DosFrac checkTerm2 = v2HasSingle ? (c2 * posSq) : c2;
        final String pTex = posRoot.toLaTeX();
        final String nTex = negRoot.toLaTeX();

        final List<String> checkLines = [
          '\\text{When } $unk = $pTex: \\quad ${v1HasSingle ? '${c1.toLaTeX()}($pTex)^2 - ${c2.toLaTeX()}' : '${c1.toLaTeX()} - ${c2.toLaTeX()}($pTex)^2'} = ${checkTerm1.toLaTeX()} - ${checkTerm2.toLaTeX()} = 0 \\; \\checkmark',
          '\\text{When } $unk = $nTex: \\quad ${v1HasSingle ? '${c1.toLaTeX()}($nTex)^2 - ${c2.toLaTeX()}' : '${c1.toLaTeX()} - ${c2.toLaTeX()}($nTex)^2'} = ${checkTerm1.toLaTeX()} - ${checkTerm2.toLaTeX()} = 0 \\; \\checkmark',
        ];
        steps.add(
          DiffSquaresStep(
            title: 'Step $stepNo: Verify Both Roots in the Original Equation',
            description:
            '• **Watch Out!** Squaring a negative number ALWAYS gives a **positive** result: **\$($nTex)^2 = +${posSq.toLaTeX()}\$**!\n'
                '• Both roots satisfy the original equation cleanly (`✓`).',
            mathLinesLaTeX: checkLines,
          ),
        );
        workings.addAll([
          '',
          '\\textbf{Step $stepNo: Verification Check}',
          ...checkLines,
        ]);

        finalAnswers['Roots ($unk)'] =
        '\\mathbf{$unk = $posDisp \\text{ or } $negDisp}';
        bottomSummary =
        '\\therefore \\; \\mathbf{$unk = $posDisp \\text{ or } $negDisp}';
      }

      return DiffSquaresResult(
        isEquation: isEquation,
        finalAnswersLaTeX: finalAnswers,
        workingsLaTeX: workings,
        steps: steps,
        canvasData: DiffSquaresCanvasData(
          showAreaDiagram: true,
          labelAPlain: aPlain,
          labelBPlain: bPlain,
          factoredPlain: factoredPlain,
          headerLaTeX: '\\text{Difference of Two Squares: } $origFullLaTeX',
          subHeaderLaTeX:
          'A = $aLaTeX, \\quad B = $bLaTeX \\quad \\implies \\quad \\mathbf{$fullFactored}',
          card1Title: 'First Square (A)',
          card1LaTeX: '\\mathbf{$aLaTeX}',
          card2Title: 'Second Square (B)',
          card2LaTeX: '\\mathbf{$bLaTeX}',
          card3Title: isEquation ? 'Roots' : 'Factored Form',
          card3LaTeX: isEquation
              ? finalAnswers.values.last
              : '\\mathbf{$fullFactored}',
          bottomSummaryLaTeX: bottomSummary,
        ),
      );
    } catch (e) {
      return DiffSquaresResult.error(
        isEquation: isEquation,
        message: e is FormatException
            ? e.message
            : 'Please check your Difference of Two Squares inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // SHAPES 1 & 2: BRACKETED DIFFERENCE OF TWO SQUARES
  //   Shape 1: (p·v1 ± q·v2)² − K       (e.g. (x + y)² − 9)
  //   Shape 2: K − (p·v1 ± q·v2)²       (e.g. 100 − (2a − 3b)²)
  // ===========================================================================
  static DiffSquaresResult _solveBracketedDiffSquares({
    required int shapeType,
    required String constRaw,
    required String brPRaw,
    required String brV1Raw,
    required String brSign,
    required String brQRaw,
    required String brV2Raw,
  }) {
    final _DosFrac kFrac = _DosFrac.parse(constRaw, defaultIfEmpty: 9);
    final _DosFrac? kRoot = kFrac.exactSqrt();
    if (kRoot == null || kFrac.num <= 0) {
      throw const FormatException(
        'The constant must be a positive perfect square (like 4, 9, 16, 25, 36, 49, 64, 81, 100, or 1/4)!',
      );
    }

    final _DosFrac p = _DosFrac.parse(brPRaw, defaultIfEmpty: 1);
    final _DosFrac q = _DosFrac.parse(brQRaw, defaultIfEmpty: 1);
    final String v1 = brV1Raw.trim().isEmpty ? 'x' : brV1Raw.trim()[0];
    final String v2 = brV2Raw.trim().isEmpty ? '' : brV2Raw.trim()[0];
    final String sgn = brSign == '-' ? '-' : '+';
    final String flippedSgn = sgn == '-' ? '+' : '-';

    final String t1Tex = _coeffVarLaTeX(p, v1);
    final String t2Tex = _coeffVarLaTeX(q, v2);
    final String bracketExpr = '$t1Tex $sgn $t2Tex';
    final String kTex = kFrac.toLaTeX();
    final String kRootTex = kRoot.toLaTeX();

    final String t1Plain = _coeffVarPlain(p, v1);
    final String t2Plain = _coeffVarPlain(q, v2);
    final String bracketPlain = '$t1Plain ${sgn == '-' ? '−' : '+'} $t2Plain';
    final String kRootPlain = kRoot.isInt ? '${kRoot.num}' : '${kRoot.num}/${kRoot.den}';

    final bool bracketFirst = shapeType == 1;
    final String origLaTeX = bracketFirst
        ? '($bracketExpr)^2 - $kTex'
        : '$kTex - ($bracketExpr)^2';
    final String asSquaresLaTeX = bracketFirst
        ? '($bracketExpr)^2 - ${_wrapIfCompound(kRootTex, kRoot, '')}'
        : '${_wrapIfCompound(kRootTex, kRoot, '')} - ($bracketExpr)^2';

    final String aLaTeX = bracketFirst ? '($bracketExpr)' : kRootTex;
    final String bLaTeX = bracketFirst ? kRootTex : '($bracketExpr)';

    final String rawProductLaTeX = bracketFirst
        ? '[($bracketExpr) - $kRootTex][($bracketExpr) + $kRootTex]'
        : '[$kRootTex - ($bracketExpr)][$kRootTex + ($bracketExpr)]';

    final String cleanFactor1 = bracketFirst
        ? '$bracketExpr - $kRootTex'
        : '$kRootTex - $t1Tex $flippedSgn $t2Tex';
    final String cleanFactor2 = bracketFirst
        ? '$bracketExpr + $kRootTex'
        : '$kRootTex + $t1Tex $sgn $t2Tex';
    final String finalFactored = '($cleanFactor1)($cleanFactor2)';

    final List<DiffSquaresStep> steps = [
      DiffSquaresStep(
        title: 'Step 1: Treat the Entire Bracket as One Single Letter (\$A\$ or \$B\$)',
        description:
        '• **Smart Trick (Don\'t Expand!):** Expanding \$($bracketExpr)^2\$ would make things longer and harder!\n'
            '• Instead, keep **\$($bracketExpr)\$** glued together as ONE block, and rewrite **\$$kTex\$** as **\$${_wrapIfCompound(kRootTex, kRoot, '')}\$** because \$\\sqrt{$kTex} = $kRootTex\$.\n'
            '• That gives **\$A = $aLaTeX\$** and **\$B = $bLaTeX\$**!',
        mathLinesLaTeX: [
          origLaTeX,
          '= $asSquaresLaTeX',
          'A = $aLaTeX, \\quad B = $bLaTeX',
        ],
      ),
      DiffSquaresStep(
        title: 'Step 2: Apply \$A^2 - B^2 = (A - B)(A + B)\$ Keeping Inner Brackets Safe',
        description:
        '• Substitute **\$A = $aLaTeX\$** and **\$B = $bLaTeX\$** into **(A − B)(A + B)**.\n'
            '• **Golden Habit:** Use square brackets **[ ... ]** on the outside and keep round brackets around **\$($bracketExpr)\$** on the inside so you never miss a minus sign!',
        mathLinesLaTeX: [
          'A^2 - B^2 = (A - B)(A + B)',
          '= $rawProductLaTeX',
        ],
      ),
      DiffSquaresStep(
        title: 'Step 3: Remove the Inner Brackets Carefully & Write the Final Answer',
        description: bracketFirst
            ? '• Since nothing negative sits in front of **\$($bracketExpr)\$**, the inner round brackets simply drop away cleanly!'
            : '• **WATCH OUT (Classic Exam Sign Trap!):** In the first bracket **\$[$kRootTex - ($bracketExpr)]\$**, the minus sign multiplies **BOTH** terms inside **\$($bracketExpr)\$**:\n'
            '  1. \$-($t1Tex) = -$t1Tex\$\n'
            '  2. \$-($sgn $t2Tex) = $flippedSgn $t2Tex\$ (the sign **flips**!)\n'
            '• In the second bracket, the **+\$** sign keeps all signs inside unchanged!',
        mathLinesLaTeX: [
          '= $rawProductLaTeX',
          '\\therefore \\; \\mathbf{$finalFactored}',
        ],
      ),
    ];

    return DiffSquaresResult(
      isEquation: false,
      finalAnswersLaTeX: {
        'A and B': 'A = $aLaTeX, \\quad B = $bLaTeX',
        'Factored Form': '\\mathbf{$finalFactored}',
      },
      workingsLaTeX: [
        '\\textbf{Factorise Using Difference of Two Squares: } $origLaTeX',
        '',
        '= $asSquaresLaTeX',
        '= $rawProductLaTeX',
        '\\therefore \\; \\mathbf{$finalFactored}',
      ],
      steps: steps,
      canvasData: DiffSquaresCanvasData(
        showAreaDiagram: true,
        labelAPlain: bracketFirst ? '($bracketPlain)' : kRootPlain,
        labelBPlain: bracketFirst ? kRootPlain : '($bracketPlain)',
        factoredPlain: bracketFirst
            ? '($bracketPlain − $kRootPlain)($bracketPlain + $kRootPlain)'
            : '($kRootPlain − $t1Plain ${flippedSgn == '-' ? '−' : '+'} $t2Plain)($kRootPlain + $t1Plain ${sgn == '-' ? '−' : '+'} $t2Plain)',
        headerLaTeX: '\\text{Bracketed Difference of Two Squares: } $origLaTeX',
        subHeaderLaTeX: 'A = $aLaTeX, \\quad B = $bLaTeX',
        card1Title: 'First Square (A)',
        card1LaTeX: aLaTeX,
        card2Title: 'Second Square (B)',
        card2LaTeX: bLaTeX,
        card3Title: 'Factored Form',
        card3LaTeX: '\\mathbf{$finalFactored}',
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$finalFactored}',
      ),
    );
  }
}