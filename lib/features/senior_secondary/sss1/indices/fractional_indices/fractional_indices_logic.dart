import 'dart:math' as math;
import 'fractional_indices_models.dart';

class _FracRat {
  final int num;
  final int den;

  const _FracRat(this.num, [this.den = 1]);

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

  factory _FracRat.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _FracRat(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _FracRat(sign * (an ~/ g), ad ~/ g);
  }

  factory _FracRat.parse(String raw) {
    final String s =
    raw.trim().replaceAll('−', '-').replaceAll('(', '').replaceAll(')', '');
    if (s.isEmpty) throw const FormatException('Empty number.');
    if (s.contains('/')) {
      final List<String> p = s.split('/');
      return _FracRat.from(int.parse(p[0].trim()), int.parse(p[1].trim()));
    }
    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0]) * d + int.parse(p[1]);
      return _FracRat.from(neg ? -n : n, d);
    }
    return _FracRat.from(int.parse(s), 1);
  }

  _FracRat operator *(_FracRat o) => _FracRat.from(num * o.num, den * o.den);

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

class FractionalIndicesLogic {
  // ===========================================================================
  // CURATED PRACTICE & EXAM PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<FractionalIndicesPreset> examPresets = [
    FractionalIndicesPreset(
      chipLabel: "Decimal Exponent: 4^0.5",
      mode: 0,
      input1: "4",
      input2: "0.5",
    ),
    FractionalIndicesPreset(
      chipLabel: "Decimal Base & Negative Index: 0.125^(-1/3)",
      mode: 0,
      input1: "0.125",
      input2: "-1/3",
    ),
    FractionalIndicesPreset(
      chipLabel: "Fraction & Negative Root: (196/225)^(-1/2)",
      mode: 0,
      input1: "196/225",
      input2: "-1/2",
    ),
    FractionalIndicesPreset(
      chipLabel: "Reduce Before Root: (128/200)^(1/2)",
      mode: 0,
      input1: "128/200",
      input2: "1/2",
    ),
    FractionalIndicesPreset(
      chipLabel: "Negative Fractional Power: (8/27)^(-2/3)",
      mode: 0,
      input1: "8/27",
      input2: "-2/3",
    ),
    FractionalIndicesPreset(
      chipLabel: "Fourth Root & Cube: 16^(3/4)",
      mode: 0,
      input1: "16",
      input2: "3/4",
    ),
    FractionalIndicesPreset(
      chipLabel: "Decimal Base: 0.027^(-2/3)",
      mode: 0,
      input1: "0.027",
      input2: "-2/3",
    ),
    FractionalIndicesPreset(
      chipLabel: "Decimal Base (Square Root): (0.36)^(3/2)",
      mode: 0,
      input1: "0.36",
      input2: "3/2",
    ),
    FractionalIndicesPreset(
      chipLabel: "Reduce Fraction First: (18/50)^(1/2)",
      mode: 0,
      input1: "18/50",
      input2: "1/2",
    ),
    FractionalIndicesPreset(
      chipLabel: "Multi-Term Product: 49^(1/2) × 3^0 × 4^(3/2)",
      mode: 1,
      input1: "49^(1/2) * 3^0 * 4^(3/2)",
    ),
    FractionalIndicesPreset(
      chipLabel: "Nested Radical: √((125²)^(1/3))",
      mode: 1,
      input1: "125",
      input2: "2/3",
      input3: "2",
    ),
    FractionalIndicesPreset(
      chipLabel: "Cube Root of Negative Power: ∛(8^-6)",
      mode: 1,
      input1: "8",
      input2: "-6",
      input3: "3",
    ),
    FractionalIndicesPreset(
      chipLabel: "Cube Root of Decimal Power: ∛(4^1.5)",
      mode: 1,
      input1: "4",
      input2: "1.5",
      input3: "3",
    ),
    FractionalIndicesPreset(
      chipLabel: "Nested Decimal Radical: √((0.0081)^(3/2))",
      mode: 1,
      input1: "0.0081",
      input2: "3/2",
      input3: "2",
    ),
    FractionalIndicesPreset(
      chipLabel: "Root ↔ Index Converter: y^(3/5) = ⁵√(y³)",
      mode: 2,
      input1: "y",
      input2: "3",
      input3: "5",
    ),
  ];

  static String _cleanDouble(double v, {int maxDec = 6}) {
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  /// Checks if positive integer `n` is an exact `q`-th power (returns `r` such that r^q == n, or null).
  static int? _exactIntRoot(int n, int q) {
    if (n < 0) return null;
    if (n == 0) return 0;
    if (n == 1 || q == 1) return n;
    final int approx = math.pow(n, 1.0 / q).round();
    for (int cand = math.max(1, approx - 2); cand <= approx + 2; cand++) {
      int p = 1;
      for (int i = 0; i < q; i++) {
        p *= cand;
      }
      if (p == n) return cand;
    }
    return null;
  }

  static String _rootLaTeX(int q, String inside) {
    if (q == 1) return inside;
    if (q == 2) return '\\sqrt{$inside}';
    return '\\sqrt[$q]{$inside}';
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static FractionalIndicesResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String input3 = '',
  }) {
    try {
      if (mode == 0) {
        return _solveSingleFractionalIndex(input1, input2);
      } else if (mode == 1) {
        return _solveCompoundOrNested(input1, input2, input3);
      } else {
        return _solveRootConverter(input1, input2, input3);
      }
    } catch (e) {
      return FractionalIndicesResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your base and fractional exponent and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: EVALUATE BASE^(±p/q) — BOTH TEXTBOOK METHODS (ZERO SKIPPED STEPS)
  // ===========================================================================
  static FractionalIndicesResult _solveSingleFractionalIndex(
      String rawBase, String rawExp) {
    final String bClean = rawBase.trim();
    final String eClean = rawExp.trim();
    if (bClean.isEmpty || eClean.isEmpty) {
      throw const FormatException(
        'Please enter both a Base (e.g. 0.125, 196/225, 16) and a Fractional/Decimal Exponent (e.g. -1/3, 3/4, 0.5).',
      );
    }

    final _FracRat baseOrig = _FracRat.parse(bClean);
    final _FracRat expRat = _FracRat.parse(eClean);

    if (baseOrig.num <= 0) {
      throw const FormatException(
        'Please enter a positive base for fractional root evaluation.',
      );
    }

    final List<String> prepLinesLaTeX = [];
    final List<String> prepPlain = [];

    // 1. Decimal base -> exact fraction & reduction
    final bool wasDecimalBase = bClean.contains('.');
    final bool wasUnreducedFrac = bClean.contains('/') &&
        _FracRat.gcd(
          int.parse(bClean.split('/')[0].trim()),
          int.parse(bClean.split('/')[1].trim()),
        ) >
            1;

    if (wasDecimalBase) {
      final List<String> dp = bClean.split('.');
      final int unredDen = math.pow(10, dp[1].length).toInt();
      final int unredNum = int.parse(dp[0]) * unredDen + int.parse(dp[1]);
      prepLinesLaTeX.add(
        "\\bullet \\text{ Convert decimal base to a fraction: } $bClean = \\frac{$unredNum}{$unredDen} = \\mathbf{${baseOrig.toLaTeX()}}",
      );
      prepPlain.add(
        "• Convert decimal base \$$bClean\$ to an exact fraction: \$\\frac{$unredNum}{$unredDen} = ${baseOrig.toLaTeX()}\$.",
      );
    } else if (wasUnreducedFrac) {
      final int uN = int.parse(bClean.split('/')[0].trim());
      final int uD = int.parse(bClean.split('/')[1].trim());
      final int g = _FracRat.gcd(uN, uD);
      prepLinesLaTeX.add(
        "\\bullet \\text{ Reduce the fraction base first (divide top and bottom by $g): } \\frac{$uN}{$uD} = \\frac{$g \\times ${baseOrig.num}}{$g \\times ${baseOrig.den}} = \\mathbf{${baseOrig.toLaTeX()}}",
      );
      prepPlain.add(
        "• Simplify the base fraction by dividing numerator and denominator by \$$g\$: \$\\frac{$uN}{$uD} = ${baseOrig.toLaTeX()}\$.",
      );
    }

    // 2. Decimal exponent -> simplified fraction
    if (eClean.contains('.')) {
      prepLinesLaTeX.add(
        "\\bullet \\text{ Convert decimal exponent to a fraction: } $eClean = \\mathbf{${expRat.toLaTeX()}}",
      );
      prepPlain.add(
        "• Convert decimal exponent \$$eClean\$ into fraction form \$${expRat.toLaTeX()}\$.",
      );
    }

    // 3. Handle negative exponent by taking the reciprocal of the base
    _FracRat workBase = baseOrig;
    int p = expRat.num;
    final int q = expRat.den;
    final bool wasNegExp = p < 0;

    if (wasNegExp) {
      workBase = _FracRat.from(baseOrig.den, baseOrig.num);
      p = p.abs();
      prepLinesLaTeX.add(
        "\\bullet \\text{ Negative Index Rule } \\left(\\left(\\frac{a}{b}\\right)^{-\\frac{p}{q}} = \\left(\\frac{b}{a}\\right)^{\\frac{p}{q}}\\right): \\; \\left(${baseOrig.toLaTeX()}\\right)^{${expRat.toLaTeX()}} = \\mathbf{\\left(${workBase.toLaTeX()}\\right)^{\\frac{$p}{$q}}}",
      );
      prepPlain.add(
        "• Invert the base to make the negative exponent positive: \$\\left(${baseOrig.toLaTeX()}\\right)^{${expRat.toLaTeX()}} = \\left(${workBase.toLaTeX()}\\right)^{\\frac{$p}{$q}}\$.",
      );
    }

    // 4. Evaluate q-th root of numerator and denominator
    final int? rootNum = _exactIntRoot(workBase.num, q);
    final int? rootDen = _exactIntRoot(workBase.den, q);
    final bool isExactRationalRoot = rootNum != null && rootDen != null;

    final String givenDispLaTeX = (bClean.contains('/') || bClean.contains('.'))
        ? "\\left($bClean\\right)^{${expRat.toLaTeX()}}"
        : "${bClean}^{${expRat.toLaTeX()}}";

    final List<String> method1LinesLaTeX = [];
    final List<String> method2LinesLaTeX = [];
    String finalExactLaTeX;
    String finalMixedLaTeX;
    String finalDecStr;

    if (isExactRationalRoot) {
      final int finalNum = math.pow(rootNum, p).toInt();
      final int finalDen = math.pow(rootDen, p).toInt();
      final _FracRat finalRat = _FracRat.from(finalNum, finalDen);
      finalExactLaTeX = finalRat.toLaTeX();
      finalMixedLaTeX = finalRat.toMixedLaTeX();
      finalDecStr = _cleanDouble(finalRat.toDouble);

      // Method 1: Root-Then-Power Law: (a/b)^(p/q) = (q√a / q√b)^p
      final String radNum = _rootLaTeX(q, '${workBase.num}');
      final String radDen = _rootLaTeX(q, '${workBase.den}');
      final String radBase = workBase.isInt
          ? radNum
          : "\\frac{$radNum}{$radDen}";
      final String rootFracStr =
      workBase.isInt ? '$rootNum' : '\\frac{$rootNum}{$rootDen}';

      method1LinesLaTeX.addAll([
        "\\left(${workBase.toLaTeX()}\\right)^{\\frac{$p}{$q}} = \\left($radBase\\right)^{$p}",
        "= \\left($rootFracStr\\right)^{$p} = ${workBase.isInt ? '\\mathbf{$finalNum}' : '\\frac{${rootNum}^{$p}}{${rootDen}^{$p}} = \\mathbf{${finalRat.toLaTeX()}}'}",
        if (!finalRat.isInt && finalRat.num > finalRat.den)
          "\\text{As a mixed number: } \\mathbf{$finalMixedLaTeX} \\quad (\\text{Decimal: } $finalDecStr)",
      ]);

      // Method 2: Prime-Power / Index Cancellation: ((r_n^q)/(r_d^q))^(p/q) = (r_n/r_d)^(q * p/q)
      final String powBaseStr = workBase.isInt
          ? "${rootNum}^{$q}"
          : "\\left(\\frac{$rootNum}{$rootDen}\\right)^{$q}";
      method2LinesLaTeX.addAll([
        "\\text{Rewrite base as a $q-th power: } ${workBase.toLaTeX()} = $powBaseStr",
        "\\left($powBaseStr\\right)^{\\frac{$p}{$q}} = \\left($rootFracStr\\right)^{$q \\times \\frac{$p}{$q}} = \\left($rootFracStr\\right)^{$p} = \\mathbf{$finalExactLaTeX}",
      ]);
    } else {
      // Irrational decimal fallback
      final double approxVal = math.pow(workBase.toDouble, p / q).toDouble();
      finalDecStr = _cleanDouble(approxVal, maxDec: 5);
      finalExactLaTeX = finalDecStr;
      finalMixedLaTeX = finalDecStr;
      method1LinesLaTeX.add(
        "\\left(${workBase.toLaTeX()}\\right)^{\\frac{$p}{$q}} = \\left(${_rootLaTeX(q, workBase.toLaTeX())}\\right)^{$p} \\approx \\mathbf{$finalDecStr}",
      );
    }

    final String summaryBox =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Rule Used} & y^{\\frac{p}{q}} = \\left(\\sqrt[q]{y}\\right)^p = \\sqrt[q]{y^p} \\\\ \\hline "
        "\\textbf{Root ($q\$-th) \\& Power ($p\$)} & \\text{Take $q\$-th root, then raise to power $p\$} \\\\ \\hline "
        "\\textbf{Exact Value} & \\mathbf{$finalMixedLaTeX} \\\\ \\hline "
        "\\textbf{Decimal Value} & \\mathbf{$finalDecStr} \\\\ \\hline "
        "\\end{array}";

    return FractionalIndicesResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Expression": givenDispLaTeX,
        "Exact Answer": "\\mathbf{$finalMixedLaTeX}",
        if (finalExactLaTeX != finalMixedLaTeX)
          "Improper Fraction": finalExactLaTeX,
        if (finalDecStr != finalMixedLaTeX) "Decimal": finalDecStr,
      },
      workingsLaTeX: [
        "\\textbf{Problem: Evaluate } $givenDispLaTeX",
        if (prepLinesLaTeX.isNotEmpty) ...[
          "",
          "\\textbf{Step 1: Prepare the Base \\& Exponent}",
          ...prepLinesLaTeX,
        ],
        "",
        "\\textbf{METHOD 1: Root-Then-Power Law } \\left(y^{\\frac{p}{q}} = (\\sqrt[q]{y})^p\\right)",
        ...method1LinesLaTeX,
        if (method2LinesLaTeX.isNotEmpty) ...[
          "",
          "\\textbf{METHOD 2: Power-Cancellation Method}",
          ...method2LinesLaTeX,
        ],
      ],
      steps: [
        if (prepLinesLaTeX.isNotEmpty)
          FractionalIndicesStep(
            title: "Step 1: Simplify the Base & Handle Any Negative Exponent",
            description: prepPlain.join('\n'),
            mathLinesLaTeX: prepLinesLaTeX,
          ),
        FractionalIndicesStep(
          title:
          "Method 1: Apply the Fractional Index Law (\$y^{\\frac{p}{q}} = (\\sqrt[q]{y})^p\$)",
          description:
          "• The denominator (\$q = $q\$) tells us the root to take (\$$q\$-th root), and the numerator (\$p = $p\$) tells us the power to raise to.\n"
              "• Taking the \$$q\$-th root first keeps the numbers small and easy to compute!",
          mathLinesLaTeX: method1LinesLaTeX,
        ),
        if (method2LinesLaTeX.isNotEmpty)
          FractionalIndicesStep(
            title: "Method 2: Rewrite Base as a \$$q\$-th Power & Cancel Denominator",
            description:
            "• Express the base as a \$$q\$-th power so the exponent \$$q\$ cancels directly with \$\\frac{$p}{$q}\$.",
            mathLinesLaTeX: method2LinesLaTeX,
          ),
      ],
      canvasData: FractionalIndicesCanvasData(
        headerLaTeX: "\\text{Fractional Index Evaluation: } $givenDispLaTeX",
        subHeaderLaTeX:
        "\\text{Denominator } q = $q \\text{ (Root)} \\quad | \\quad \\text{Numerator } p = $p \\text{ (Power)}",
        card1Title: "Prepared Base",
        card1LaTeX: workBase.toLaTeX(),
        card2Title: "Positive Index",
        card2LaTeX: "\\frac{$p}{$q}",
        card3Title: "Final Value",
        card3LaTeX: "\\mathbf{$finalMixedLaTeX}",
        mainBoxLaTeX: summaryBox,
        bottomSummaryLaTeX:
        "\\therefore \\; $givenDispLaTeX = \\mathbf{$finalMixedLaTeX}${finalDecStr != finalMixedLaTeX ? ' \\; ($finalDecStr)' : ''}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: COMPOUND FRACTIONAL PRODUCT OR NESTED RADICAL (e.g. ∛(8^-6), 49^(1/2)*3^0*4^(3/2))
  // ===========================================================================
  static FractionalIndicesResult _solveCompoundOrNested(
      String in1,
      String in2,
      String in3,
      ) {
    // Subcase A: Multi-term product expression like "49^(1/2) * 3^0 * 4^(3/2)"
    if (in1.contains('*') || in1.contains('×')) {
      final List<String> terms = in1
          .replaceAll('×', '*')
          .split('*')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      double runningProd = 1.0;
      final List<String> termEvalLaTeX = [];
      final List<String> termEvalPlain = [];
      final List<String> evalValuesStr = [];

      for (int i = 0; i < terms.length; i++) {
        final List<String> bp = terms[i].split('^');
        if (bp.length != 2) {
          throw FormatException("Term '${terms[i]}' must have format base^exponent.");
        }
        final _FracRat b = _FracRat.parse(bp[0]);
        final _FracRat e = _FracRat.parse(bp[1]);
        final double v = math.pow(b.toDouble, e.toDouble).toDouble();
        runningProd *= v;
        final String vStr = _cleanDouble(v);
        evalValuesStr.add(vStr);

        termEvalLaTeX.add(
          "\\bullet \\text{ Term ${i + 1}: } ${b.toLaTeX()}^{${e.toLaTeX()}} = \\mathbf{$vStr}",
        );
        termEvalPlain.add("• Term ${i + 1}: \$${b.toLaTeX()}^{${e.toLaTeX()}} = $vStr\$.");
      }

      final String totalStr = _cleanDouble(runningProd);
      final String exprLaTeX = in1.replaceAll('*', ' \\times ');
      final String box =
          "\\begin{array}{|l|c|} \\hline \\textbf{Evaluated Terms} & ${evalValuesStr.join(' \\times ')} \\\\ \\hline \\textbf{Final Product} & \\mathbf{$totalStr} \\\\ \\hline \\end{array}";

      return FractionalIndicesResult(
        mode: 1,
        finalAnswersLaTeX: {
          "Evaluated Factors": evalValuesStr.join(' \\times '),
          "Final Answer": "\\mathbf{$totalStr}",
        },
        workingsLaTeX: [
          "\\textbf{Problem: Evaluate } $exprLaTeX",
          "",
          "\\textbf{Step 1: Evaluate Each Term Separately}",
          ...termEvalLaTeX,
          "",
          "\\textbf{Step 2: Multiply the Evaluated Values Together}",
          "${evalValuesStr.join(' \\times ')} = \\mathbf{$totalStr}",
        ],
        steps: [
          FractionalIndicesStep(
            title: "Step 1: Evaluate Every Individual Index Term",
            description: termEvalPlain.join('\n'),
            mathLinesLaTeX: termEvalLaTeX,
          ),
          FractionalIndicesStep(
            title: "Step 2: Multiply All Results Together",
            description:
            "• Multiply the simplified values: \$${evalValuesStr.join(' \\times ')} = $totalStr\$.",
            mathLinesLaTeX: ["${evalValuesStr.join(' \\times ')} = \\mathbf{$totalStr}"],
          ),
        ],
        canvasData: FractionalIndicesCanvasData(
          headerLaTeX: "\\text{Compound Fractional Indices: } $exprLaTeX",
          subHeaderLaTeX: "${evalValuesStr.join(' \\times ')} = \\mathbf{$totalStr}",
          card1Title: "Terms",
          card1LaTeX: "${terms.length}",
          card2Title: "Product",
          card2LaTeX: evalValuesStr.join(' \\times '),
          card3Title: "Answer",
          card3LaTeX: "\\mathbf{$totalStr}",
          mainBoxLaTeX: box,
          bottomSummaryLaTeX: "\\therefore \\; \\mathbf{$totalStr}",
        ),
      );
    }

    // Subcase B: Nested Radical: outerRoot-th root of (base ^ innerExp)
    final _FracRat base = _FracRat.parse(in1);
    final _FracRat innerExp = _FracRat.parse(in2.trim().isEmpty ? '1' : in2);
    final int? outerRoot = int.tryParse(in3.trim().isEmpty ? '2' : in3.trim());
    if (outerRoot == null || outerRoot < 2) {
      throw const FormatException('Outer root index must be an integer ≥ 2 (e.g. 2 for √, 3 for ∛).');
    }

    final _FracRat combinedExp = innerExp * _FracRat(1, outerRoot);
    final FractionalIndicesResult innerSolved =
    _solveSingleFractionalIndex(in1, '${combinedExp.num}/${combinedExp.den}');
    if (!innerSolved.valid) return innerSolved;

    final String nestedDispLaTeX =
    _rootLaTeX(outerRoot, "\\left(${in1.trim()}\\right)^{${innerExp.toLaTeX()}}");

    return FractionalIndicesResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Nested Radical": nestedDispLaTeX,
        "Combined Index": "\\left(${base.toLaTeX()}\\right)^{${combinedExp.toLaTeX()}}",
        "Final Answer": innerSolved.finalAnswersLaTeX["Exact Answer"] ?? '',
      },
      workingsLaTeX: [
        "\\textbf{Problem: Evaluate Nested Radical } $nestedDispLaTeX",
        "",
        "\\textbf{Step 1: Rewrite the Outer $outerRoot-th Root as Power } \\frac{1}{$outerRoot}",
        "$nestedDispLaTeX = \\left(\\left(${base.toLaTeX()}\\right)^{${innerExp.toLaTeX()}}\\right)^{\\frac{1}{$outerRoot}}",
        "= \\left(${base.toLaTeX()}\\right)^{${innerExp.toLaTeX()} \\times \\frac{1}{$outerRoot}} = \\mathbf{\\left(${base.toLaTeX()}\\right)^{${combinedExp.toLaTeX()}}}",
        "",
        ...innerSolved.workingsLaTeX.skip(1),
      ],
      steps: [
        FractionalIndicesStep(
          title: "Step 1: Convert the Outer Radical into a Fractional Power (\$\\frac{1}{$outerRoot}\$)",
          description:
          "• Rewrite the outer \$$outerRoot\$-th root as exponent \$\\frac{1}{$outerRoot}\$ and multiply exponents using the product law: \$${innerExp.toLaTeX()} \\times \\frac{1}{$outerRoot} = ${combinedExp.toLaTeX()}\$.",
          mathLinesLaTeX: [
            "$nestedDispLaTeX = \\left(${base.toLaTeX()}\\right)^{${combinedExp.toLaTeX()}}",
          ],
        ),
        ...innerSolved.steps,
      ],
      canvasData: FractionalIndicesCanvasData(
        headerLaTeX: "\\text{Nested Radical Simplification: } $nestedDispLaTeX",
        subHeaderLaTeX:
        "\\text{Combine exponents: } ${innerExp.toLaTeX()} \\times \\frac{1}{$outerRoot} = \\mathbf{${combinedExp.toLaTeX()}}",
        card1Title: "Base",
        card1LaTeX: base.toLaTeX(),
        card2Title: "Combined Index",
        card2LaTeX: combinedExp.toLaTeX(),
        card3Title: "Answer",
        card3LaTeX: innerSolved.canvasData.card3LaTeX,
        mainBoxLaTeX: innerSolved.canvasData.mainBoxLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; $nestedDispLaTeX = ${innerSolved.canvasData.card3LaTeX}",
      ),
    );
  }

  // ===========================================================================
  // MODE 2: INTERACTIVE ROOTS <-> FRACTIONAL INDEX CONVERTER & REFERENCE TABLE
  // ===========================================================================
  static FractionalIndicesResult _solveRootConverter(
      String varRaw,
      String pStr,
      String qStr,
      ) {
    final String v = varRaw.trim().isEmpty ? 'y' : varRaw.trim()[0];
    final int? p = int.tryParse(pStr.trim().isEmpty ? '1' : pStr.trim());
    final int? q = int.tryParse(qStr.trim().isEmpty ? '2' : qStr.trim());
    if (p == null || q == null || q < 2) {
      throw const FormatException('Enter an integer power p and root index q ≥ 2.');
    }

    final String indexForm = "$v^{\\frac{$p}{$q}}";
    final String rootForm1 = p == 1 ? _rootLaTeX(q, v) : _rootLaTeX(q, "$v^{$p}");
    final String rootForm2 = p == 1 ? _rootLaTeX(q, v) : "\\left(${_rootLaTeX(q, v)}\\right)^{$p}";

    final String refTable =
        "\\begin{array}{|c|c|l|} \\hline "
        "\\textbf{Index Form} & \\textbf{Root Symbol} & \\textbf{Meaning} \\\\ \\hline "
        "$v^{\\frac{1}{2}} & \\sqrt{$v} & \\text{Square root of } $v \\\\ \\hline "
        "$v^{\\frac{1}{3}} & \\sqrt[3]{$v} & \\text{Cube root of } $v \\\\ \\hline "
        "$v^{\\frac{1}{4}} & \\sqrt[4]{$v} & \\text{Fourth root of } $v \\\\ \\hline "
        "$v^{\\frac{1}{5}} & \\sqrt[5]{$v} & \\text{Fifth root of } $v \\\\ \\hline "
        "$v^{\\frac{1}{n}} & \\sqrt[n]{$v} & n\\text{-th root of } $v \\\\ \\hline "
        "\\end{array}";

    return FractionalIndicesResult(
      mode: 2,
      finalAnswersLaTeX: {
        "Fractional Index Form": "\\mathbf{$indexForm}",
        "Radical Form 1": "\\mathbf{$rootForm1}",
        "Radical Form 2": "\\mathbf{$rootForm2}",
      },
      workingsLaTeX: [
        "\\textbf{Why } \\sqrt{$v} = $v^{\\frac{1}{2}} \\textbf{ (Proof Derivation):}",
        "\\text{Let } \\sqrt{$v} = $v^q. \\text{ Since } \\sqrt{$v} \\times \\sqrt{$v} = $v^1:",
        "$v^q \\times $v^q = $v^1 \\implies $v^{2q} = $v^1 \\implies 2q = 1 \\implies q = \\frac{1}{2}",
        "",
        "\\textbf{Your Converted Expression:}",
        "\\mathbf{$indexForm} = \\mathbf{$rootForm1} = \\mathbf{$rootForm2}",
        "",
        "\\textbf{Standard Roots Reference Table:}",
        refTable,
      ],
      steps: [
        FractionalIndicesStep(
          title: "Step 1: Understand the Roles of Numerator (\$p = $p\$) & Denominator (\$q = $q\$)",
          description:
          "• In \$y^{\\frac{p}{q}}\$, the denominator (\$q = $q\$) is ALWAYS the root index (\$$q\$-th root), while the numerator (\$p = $p\$) is the power to which the base is raised.",
          mathLinesLaTeX: ["$indexForm = $rootForm1 = $rootForm2"],
        ),
        FractionalIndicesStep(
          title: "Step 2: Standard \$n\$-th Roots Reference Table",
          description:
          "• Memorise these fundamental root-to-index conversions for SS1 and WAEC exams.",
          mathLinesLaTeX: [refTable],
        ),
      ],
      canvasData: FractionalIndicesCanvasData(
        headerLaTeX: "\\text{Root } \\leftrightarrow \\text{ Fractional Index Equivalence: } $indexForm = $rootForm1",
        subHeaderLaTeX: "\\text{Denominator } q = $q \\text{ (Root)} \\quad | \\quad \\text{Numerator } p = $p \\text{ (Power)}",
        card1Title: "Index Form",
        card1LaTeX: "\\mathbf{$indexForm}",
        card2Title: "Root Form",
        card2LaTeX: "\\mathbf{$rootForm1}",
        card3Title: "Parenthesized Form",
        card3LaTeX: "\\mathbf{$rootForm2}",
        mainBoxLaTeX: refTable,
        bottomSummaryLaTeX: "$indexForm = $rootForm1 = $rootForm2",
      ),
    );
  }
}