import 'dart:math' as math;
import 'product_of_indices_models.dart';

/// Exact rational number helper for fractional/decimal exponents (e.g. 0.5 = 1/2, 2/3) and coefficients (e.g. 1/4, 1/8).
class _ProdFrac {
  final int num;
  final int den;

  const _ProdFrac(this.num, [this.den = 1]);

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

  factory _ProdFrac.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _ProdFrac(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _ProdFrac(sign * (an ~/ g), ad ~/ g);
  }

  factory _ProdFrac.parse(String raw) {
    final String s = raw.trim().replaceAll('(', '').replaceAll(')', '');
    if (s.isEmpty) return const _ProdFrac(1, 1);
    if (s == '-') return const _ProdFrac(-1, 1);
    if (s == '+') return const _ProdFrac(1, 1);
    if (s.contains('/')) {
      final List<String> p = s.split('/');
      return _ProdFrac.from(int.parse(p[0].trim()), int.parse(p[1].trim()));
    }
    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0]) * d + int.parse(p[1]);
      return _ProdFrac.from(neg ? -n : n, d);
    }
    return _ProdFrac.from(int.parse(s), 1);
  }

  _ProdFrac operator +(_ProdFrac o) =>
      _ProdFrac.from(num * o.den + o.num * den, den * o.den);
  _ProdFrac operator -(_ProdFrac o) =>
      _ProdFrac.from(num * o.den - o.num * den, den * o.den);
  _ProdFrac operator *(_ProdFrac o) => _ProdFrac.from(num * o.num, den * o.den);
  _ProdFrac operator /(_ProdFrac o) {
    if (o.num == 0) throw const FormatException('Cannot divide by zero.');
    return _ProdFrac.from(num * o.den, den * o.num);
  }

  _ProdFrac powInt(int exp) {
    if (exp == 0) return const _ProdFrac(1, 1);
    if (exp > 0) {
      return _ProdFrac.from(
        math.pow(num, exp).toInt(),
        math.pow(den, exp).toInt(),
      );
    }
    final int absE = exp.abs();
    if (num == 0) throw const FormatException('Cannot raise zero to a negative power.');
    return _ProdFrac.from(
      math.pow(den, absE).toInt(),
      math.pow(num, absE).toInt(),
    );
  }

  bool get isZero => num == 0;
  bool get isOne => num == 1 && den == 1;
  bool get isNegOne => num == -1 && den == 1;
  bool get isNeg => num < 0;
  bool get isInt => den == 1;
  _ProdFrac abs() => _ProdFrac(num.abs(), den);

  String toLaTeX() {
    if (num == 0) return '0';
    final String sign = num < 0 ? '-' : '';
    final int an = num.abs();
    if (den == 1) return '$sign$an';
    return '$sign\\frac{$an}{$den}';
  }

  String toExpLaTeX() {
    if (den == 1) return '$num';
    final String sign = num < 0 ? '-' : '';
    return '$sign\\frac{${num.abs()}}{$den}';
  }
}

/// Represents a simplified algebraic monomial: coeff * (var1^p1 * var2^p2 * ...)
class _SimplifiedMonomial {
  final _ProdFrac coeff;
  final Map<String, _ProdFrac> powers;

  const _SimplifiedMonomial(this.coeff, this.powers);
}

class ProductOfIndicesLogic {
  // ===========================================================================
  // CURATED PRACTICE & EXAM PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<ProductOfIndicesPreset> examPresets = [
    ProductOfIndicesPreset(
      chipLabel: "Numeric Power Law: (3⁵)³",
      mode: 0,
      input1: "1",
      input2: "3^5",
      input3: "3",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Variable Power: (b³)⁴",
      mode: 0,
      input1: "1",
      input2: "b^3",
      input3: "4",
    ),
    ProductOfIndicesPreset(
      chipLabel: "With Coefficient: (3m²)³",
      mode: 0,
      input1: "1",
      input2: "3m^2",
      input3: "3",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Negative Inside (Even Power): (−a²m)⁴",
      mode: 0,
      input1: "1",
      input2: "-a^2m",
      input3: "4",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Negative Outside Bracket: −3(de³)⁴",
      mode: 0,
      input1: "-3",
      input2: "de^3",
      input3: "4",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Negative Outside: −(j⁴)⁵",
      mode: 0,
      input1: "-1",
      input2: "j^4",
      input3: "5",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Decimal Outer Power: (v⁴)^0.5",
      mode: 0,
      input1: "1",
      input2: "v^4",
      input3: "0.5",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Fractional Inner Power: (m^(2/3))⁶",
      mode: 0,
      input1: "1",
      input2: "m^(2/3)",
      input3: "6",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Multi-Variable Square: (5a²bc²)²",
      mode: 0,
      input1: "1",
      input2: "5a^2bc^2",
      input3: "2",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Fraction Multiplier: (1/4)(8m)²",
      mode: 0,
      input1: "1/4",
      input2: "8m",
      input3: "2",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Negative Cube & Fraction: (1/8)(−2x²)³",
      mode: 0,
      input1: "1/8",
      input2: "-2x^2",
      input3: "3",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Compound Quotient: v⁶ ÷ (−v)²",
      mode: 1,
      input1: "v^6",
      input2: "(-v)^2",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Compound Quotient: 18t³ ÷ (3t)²",
      mode: 1,
      input1: "18t^3",
      input2: "(3t)^2",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Signs & Powers: (−x³)² ÷ (−x⁴)",
      mode: 1,
      input1: "(-x^3)^2",
      input2: "-x^4",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Exam Quotient: ((−a³)² × a⁴) ÷ (−a)⁵",
      mode: 1,
      input1: "(-a^3)^2 * a^4",
      input2: "(-a)^5",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Exam Quotient: −(p²)³ ÷ (p⁴ × (−p))",
      mode: 1,
      input1: "-(p^2)^3",
      input2: "p^4 * (-p)",
    ),
    ProductOfIndicesPreset(
      chipLabel: "Negative Outer Power: 4a⁵b × (3ab)⁻³",
      mode: 1,
      input1: "4a^5b * (3ab)^-3",
      input2: "1",
    ),
    ProductOfIndicesPreset(
      chipLabel: "WAEC Style: (4p²)⁴ ÷ (8p³)²",
      mode: 1,
      input1: "(4p^2)^4",
      input2: "(8p^3)^2",
    ),
  ];

  // ===========================================================================
  // PARSING & FORMATTING HELPERS
  // ===========================================================================
  static ({_ProdFrac coeff, Map<String, _ProdFrac> powers, bool isPureNumBase, String displayLaTeX})
  _parseBaseMonomial(String raw) {
    final String s = raw.trim().replaceAll('−', '-').replaceAll(' ', '');
    if (s.isEmpty) {
      throw const FormatException('Please enter a base expression (e.g. 3m^2, -a^2m, or 3^5).');
    }

    // Pure numeric power e.g. "3^5" or "5^-3"
    final RegExp pureNumPow = RegExp(r'^([+-]?\d+)\^(\(?[+-]?\d+(?:/\d+)?\)?)$');
    final Match? pnp = pureNumPow.firstMatch(s);
    if (pnp != null) {
      final String baseNum = pnp.group(1)!;
      final _ProdFrac exp = _ProdFrac.parse(pnp.group(2)!);
      return (
      coeff: const _ProdFrac(1, 1),
      powers: {baseNum: exp},
      isPureNumBase: true,
      displayLaTeX: '${baseNum}^{${exp.toExpLaTeX()}}',
      );
    }

    final RegExp coeffPrefix = RegExp(r'^([+-]?\d+)?(.*)$');
    final Match? cm = coeffPrefix.firstMatch(s);
    if (cm == null) throw FormatException("Cannot parse '$raw'.");

    String cStr = cm.group(1) ?? '';
    String rest = cm.group(2) ?? '';
    if (cStr.isEmpty && rest.startsWith('-')) {
      cStr = '-';
      rest = rest.substring(1);
    } else if (cStr.isEmpty && rest.startsWith('+')) {
      rest = rest.substring(1);
    }

    final _ProdFrac coeff = _ProdFrac.parse(cStr);
    final Map<String, _ProdFrac> powers = {};
    final StringBuffer disp = StringBuffer();
    if (coeff.isNegOne && rest.isNotEmpty) {
      disp.write('-');
    } else if (!coeff.isOne || rest.isEmpty) {
      disp.write(coeff.toLaTeX());
    }

    if (rest.isNotEmpty) {
      final RegExp varReg =
      RegExp(r'([a-zA-Z])(?:\^(\(?[+-]?\d+(?:/\d+)?\)?))?');
      int pos = 0;
      for (final RegExpMatch vm in varReg.allMatches(rest)) {
        if (vm.start != pos) {
          throw FormatException(
            "Invalid syntax near '${rest.substring(pos)}' in '$raw'.",
          );
        }
        final String vName = vm.group(1)!;
        final _ProdFrac exp = vm.group(2) != null
            ? _ProdFrac.parse(vm.group(2)!)
            : const _ProdFrac(1, 1);
        powers[vName] = (powers[vName] ?? const _ProdFrac(0, 1)) + exp;
        disp.write(vm.group(2) != null ? '$vName^{${exp.toExpLaTeX()}}' : vName);
        pos = vm.end;
      }
      if (pos != rest.length) {
        throw FormatException("Could not parse '$raw'.");
      }
    }

    return (
    coeff: coeff,
    powers: powers,
    isPureNumBase: false,
    displayLaTeX: disp.toString(),
    );
  }

  static ({String indexLaTeX, String positiveLaTeX, bool hasNegative})
  _formatMonomial(_ProdFrac coeff, Map<String, _ProdFrac> powers) {
    final List<String> idxParts = [];
    final List<String> numVars = [];
    final List<String> denVars = [];
    bool hasNeg = false;

    final List<String> keys = powers.keys.toList()..sort();
    for (final String k in keys) {
      final _ProdFrac p = powers[k]!;
      if (p.isZero) continue;
      if (p.isOne) {
        idxParts.add(k);
        numVars.add(k);
      } else if (p.isNeg) {
        hasNeg = true;
        idxParts.add('$k^{${p.toExpLaTeX()}}');
        final _ProdFrac ap = p.abs();
        denVars.add(ap.isOne ? k : '$k^{${ap.toExpLaTeX()}}');
      } else {
        idxParts.add('$k^{${p.toExpLaTeX()}}');
        numVars.add('$k^{${p.toExpLaTeX()}}');
      }
    }

    String idxStr;
    if (idxParts.isEmpty) {
      idxStr = coeff.toLaTeX();
    } else if (coeff.isOne) {
      idxStr = idxParts.join();
    } else if (coeff.isNegOne) {
      idxStr = '-${idxParts.join()}';
    } else {
      idxStr = '${coeff.toLaTeX()}${idxParts.join()}';
    }

    final String sign = coeff.num < 0 ? '-' : '';
    final int absN = coeff.num.abs();
    final int absD = coeff.den;

    final String top =
    (absN == 1 && numVars.isNotEmpty) ? numVars.join() : '$absN${numVars.join()}';
    final String bot = (absD == 1 && denVars.isNotEmpty)
        ? denVars.join()
        : (denVars.isEmpty && absD == 1 ? '' : '$absD${denVars.join()}');

    final String posStr = bot.isEmpty ? '$sign$top' : '$sign\\frac{$top}{$bot}';
    return (
    indexLaTeX: idxStr,
    positiveLaTeX: posStr,
    hasNegative: hasNeg || absD > 1,
    );
  }

  /// Evaluates a single factor inside Mode 1 (e.g. "(-a^3)^2", "-(p^2)^3", "(3ab)^-3", "a^4", "-x^4").
  static ({_SimplifiedMonomial result, String stepLaTeX, String stepPlain})
  _evalCompoundFactor(String rawFactor) {
    final String s = rawFactor.trim().replaceAll('−', '-').replaceAll(' ', '');
    if (s.isEmpty || s == '1') {
      return (
      result: const _SimplifiedMonomial(_ProdFrac(1, 1), {}),
      stepLaTeX: '1',
      stepPlain: '1',
      );
    }

    // Pattern: optional outer coeff + (inner)^outerExp
    final RegExp powBracketReg =
    RegExp(r'^([+-]?\d*(?:/\d+)?)?\(([^()]+)\)(?:\^([+-]?\d+))?$');
    final Match? m = powBracketReg.firstMatch(s);
    if (m != null) {
      final String outerKRaw = m.group(1) ?? '';
      final String innerRaw = m.group(2)!;
      final int outerExp = m.group(3) != null ? int.parse(m.group(3)!) : 1;

      final _ProdFrac outerK = _ProdFrac.parse(outerKRaw);
      final parsedInner = _parseBaseMonomial(innerRaw);

      final _ProdFrac innerCoeffPow = parsedInner.coeff.powInt(outerExp);
      final _ProdFrac combinedCoeff = outerK * innerCoeffPow;
      final Map<String, _ProdFrac> newPowers = {};
      parsedInner.powers.forEach((k, v) {
        newPowers[k] = v * _ProdFrac(outerExp, 1);
      });

      final fmt = _formatMonomial(combinedCoeff, newPowers);
      final String outerPrefix = outerK.isOne
          ? ''
          : (outerK.isNegOne ? '-' : outerK.toLaTeX());
      final String givenDisp =
          '$outerPrefix(${parsedInner.displayLaTeX})${outerExp == 1 ? '' : '^{$outerExp}'}';

      return (
      result: _SimplifiedMonomial(combinedCoeff, newPowers),
      stepLaTeX: "$givenDisp = \\mathbf{${fmt.indexLaTeX}}",
      stepPlain: "\$$givenDisp = ${fmt.indexLaTeX}\$",
      );
    }

    // Plain monomial without outer power e.g. "4a^5b", "-x^4", "a^4"
    final parsed = _parseBaseMonomial(s);
    final fmt = _formatMonomial(parsed.coeff, parsed.powers);
    return (
    result: _SimplifiedMonomial(parsed.coeff, parsed.powers),
    stepLaTeX: "${parsed.displayLaTeX} = \\mathbf{${fmt.indexLaTeX}}",
    stepPlain: "\$${parsed.displayLaTeX}\$",
    );
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static ProductOfIndicesResult solve({
    required int mode,
    required String input1,
    required String input2,
    String input3 = '',
  }) {
    try {
      if (mode == 0) {
        return _solvePowerOfMonomial(input1, input2, input3);
      } else {
        return _solveCompoundQuotient(input1, input2);
      }
    } catch (e) {
      return ProductOfIndicesResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your expression format (e.g. (3m^2)^3 or (-a^3)^2) and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: POWER OF A MONOMIAL: k * (inner)^n (BOTH TEXTBOOK METHODS!)
  // ===========================================================================
  static ProductOfIndicesResult _solvePowerOfMonomial(
      String outerKStr,
      String innerStr,
      String outerExpStr,
      ) {
    final _ProdFrac outerK = _ProdFrac.parse(
      outerKStr.trim().isEmpty ? '1' : outerKStr.trim(),
    );
    final _ProdFrac outerExp = _ProdFrac.parse(outerExpStr.trim());
    final parsedInner = _parseBaseMonomial(innerStr);

    if (!outerExp.isInt && !parsedInner.coeff.isOne) {
      throw const FormatException(
        'For fractional/decimal outer exponents here, please use a variable base like (v^4)^0.5 or (m^(2/3))^6.',
      );
    }

    final String outerKDisp = outerK.isOne
        ? ''
        : (outerK.isNegOne ? '-' : outerK.toLaTeX());
    final String givenLaTeX =
        "$outerKDisp(${parsedInner.displayLaTeX})^{${outerExp.toExpLaTeX()}}";

    // Compute new coefficient & powers
    final _ProdFrac innerCoeffRaised = outerExp.isInt
        ? parsedInner.coeff.powInt(outerExp.num)
        : parsedInner.coeff;
    final _ProdFrac finalCoeff = outerK * innerCoeffRaised;

    final Map<String, _ProdFrac> finalPowers = {};
    final List<String> distLinesLaTeX = [];
    final List<String> distPlain = [];

    // Sign explanation if inner coefficient is negative
    if (parsedInner.coeff.isNeg && outerExp.isInt) {
      final bool evenPow = outerExp.num.abs() % 2 == 0;
      distLinesLaTeX.add(
        "\\bullet \\text{ Sign Rule: } (-1)^{${outerExp.num}} = \\mathbf{${evenPow ? '+1' : '-1'}} \\; (\\text{negative base to an ${evenPow ? 'even' : 'odd'} power is ${evenPow ? 'positive' : 'negative'}})",
      );
      distPlain.add(
        "• Sign rule: \$(-1)^{${outerExp.num}} = ${evenPow ? '+1' : '-1'}\$ because ${outerExp.num} is ${evenPow ? 'even' : 'odd'}.",
      );
    }

    if (!parsedInner.coeff.isOne && !parsedInner.coeff.isNegOne && outerExp.isInt) {
      distLinesLaTeX.add(
        "\\bullet \\text{ Raise inner coefficient to power } ${outerExp.num}: \\; (${parsedInner.coeff.toLaTeX()})^{${outerExp.num}} = \\mathbf{${innerCoeffRaised.toLaTeX()}}",
      );
      distPlain.add(
        "• Raise inner coefficient: \$(${parsedInner.coeff.toLaTeX()})^{${outerExp.num}} = ${innerCoeffRaised.toLaTeX()}\$.",
      );
    }

    parsedInner.powers.forEach((base, innerPow) {
      final _ProdFrac prodPow = innerPow * outerExp;
      finalPowers[base] = prodPow;
      distLinesLaTeX.add(
        "\\bullet \\text{ Multiply index of } $base: \\; ($base^{${innerPow.toExpLaTeX()}})^{${outerExp.toExpLaTeX()}} = $base^{${innerPow.toExpLaTeX()} \\times ${outerExp.toExpLaTeX()}} = \\mathbf{$base^{${prodPow.toExpLaTeX()}}}",
      );
      distPlain.add(
        "• Multiply the exponent of \$$base\$: \$$base^{${innerPow.toExpLaTeX()} \\times ${outerExp.toExpLaTeX()}} = $base^{${prodPow.toExpLaTeX()}}\$.",
      );
    });

    if (!outerK.isOne) {
      distLinesLaTeX.add(
        "\\bullet \\text{ Multiply by outer factor } ${outerK.toLaTeX()}: \\; ${outerK.toLaTeX()} \\times (${innerCoeffRaised.toLaTeX()}) = \\mathbf{${finalCoeff.toLaTeX()}}",
      );
      distPlain.add(
        "• Multiply by the outside factor \$${outerK.toLaTeX()}\$: \$${outerK.toLaTeX()} \\times (${innerCoeffRaised.toLaTeX()}) = ${finalCoeff.toLaTeX()}\$.",
      );
    }

    final fmt = _formatMonomial(finalCoeff, finalPowers);

    // Method 1: Repeated Multiplication / 1st Law (for small positive integer outer powers 2..5)
    final List<String> method1LinesLaTeX = [];
    if (outerExp.isInt && outerExp.num >= 2 && outerExp.num <= 5) {
      final int n = outerExp.num;
      final String rep = List.filled(n, parsedInner.displayLaTeX).join(' \\times ');
      method1LinesLaTeX.add(
        "$givenLaTeX = $outerKDisp[$rep]",
      );
      if (parsedInner.powers.length == 1) {
        final String b = parsedInner.powers.keys.first;
        final _ProdFrac p = parsedInner.powers[b]!;
        final String sumP = List.filled(n, p.toExpLaTeX()).join(' + ');
        method1LinesLaTeX.add(
          "= ${finalCoeff.isOne ? '' : (finalCoeff.isNegOne ? '-' : '${finalCoeff.toLaTeX()} \\times ')}$b^{$sumP} = \\mathbf{${fmt.positiveLaTeX}}",
        );
      } else {
        method1LinesLaTeX.add("= \\mathbf{${fmt.positiveLaTeX}}");
      }
    }

    final String summaryBox =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Product Law} & (b^x)^y = b^{x \\times y} \\\\ \\hline "
        "\\textbf{Given Expression} & $givenLaTeX \\\\ \\hline "
        "\\textbf{Index Form} & \\mathbf{${fmt.indexLaTeX}} \\\\ \\hline "
        "\\textbf{Positive-Index Form} & \\mathbf{${fmt.positiveLaTeX}} \\\\ \\hline "
        "\\end{array}";

    return ProductOfIndicesResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Original": givenLaTeX,
        "Simplified Answer": "\\mathbf{${fmt.positiveLaTeX}}",
        if (fmt.hasNegative) "Index Form": "\\mathbf{${fmt.indexLaTeX}}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Simplify } $givenLaTeX",
        if (method1LinesLaTeX.isNotEmpty) ...[
          "",
          "\\textbf{METHOD 1: Repeated Multiplication (1st Law of Indices)}",
          ...method1LinesLaTeX,
        ],
        "",
        "\\textbf{METHOD 2: Product Law of Indices } ((b^x)^y = b^{xy})",
        ...distLinesLaTeX,
        "\\therefore \\; $givenLaTeX = \\mathbf{${fmt.positiveLaTeX}}",
      ],
      steps: [
        if (method1LinesLaTeX.isNotEmpty)
          ProductOfIndicesStep(
            title: "Method 1: Expand as Repeated Multiplication (${outerExp.num} Times)",
            description:
            "• Write the bracketed expression ${outerExp.num} times and apply the addition law of indices to add the powers.",
            mathLinesLaTeX: method1LinesLaTeX,
          ),
        ProductOfIndicesStep(
          title: "Method 2: Apply the Product Law (\$(b^x)^y = b^{x \\times y}\$)",
          description: distPlain.join('\n'),
          mathLinesLaTeX: [
            ...distLinesLaTeX,
            "\\therefore \\; $givenLaTeX = \\mathbf{${fmt.positiveLaTeX}}",
          ],
        ),
      ],
      canvasData: ProductOfIndicesCanvasData(
        headerLaTeX: "\\text{Product Law of Indices: } $givenLaTeX",
        subHeaderLaTeX:
        "\\text{Keep the base and MULTIPLY the powers: } (b^x)^y = b^{x \\times y}",
        card1Title: "Law Used",
        card1LaTeX: "(b^x)^y = b^{xy}",
        card2Title: "Outer Power",
        card2LaTeX: outerExp.toExpLaTeX(),
        card3Title: "Final Result",
        card3LaTeX: "\\mathbf{${fmt.positiveLaTeX}}",
        mainBoxLaTeX: summaryBox,
        bottomSummaryLaTeX: "\\therefore \\; $givenLaTeX = \\mathbf{${fmt.positiveLaTeX}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: COMPOUND PRODUCT / QUOTIENT WITH POWERS
  // ===========================================================================
  static ProductOfIndicesResult _solveCompoundQuotient(
      String numRaw, String denRaw) {
    final List<String> numFactors = numRaw
        .replaceAll('×', '*')
        .split('*')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final List<String> denFactors = denRaw.trim().isEmpty
        ? ['1']
        : denRaw
        .replaceAll('×', '*')
        .split('*')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (numFactors.isEmpty) {
      throw const FormatException('Please enter a numerator expression.');
    }

    // 1. Expand numerator factors
    _ProdFrac numCoeff = const _ProdFrac(1, 1);
    final Map<String, _ProdFrac> numPowers = {};
    final List<String> numStepsLaTeX = [];
    final List<String> numStepsPlain = [];

    for (final String f in numFactors) {
      final ev = _evalCompoundFactor(f);
      numCoeff = numCoeff * ev.result.coeff;
      ev.result.powers.forEach((k, v) {
        numPowers[k] = (numPowers[k] ?? const _ProdFrac(0, 1)) + v;
      });
      numStepsLaTeX.add("\\bullet \\; ${ev.stepLaTeX}");
      numStepsPlain.add("• ${ev.stepPlain}");
    }
    final numFmt = _formatMonomial(numCoeff, numPowers);

    // 2. Expand denominator factors
    _ProdFrac denCoeff = const _ProdFrac(1, 1);
    final Map<String, _ProdFrac> denPowers = {};
    final List<String> denStepsLaTeX = [];
    final List<String> denStepsPlain = [];

    final bool hasDen = !(denFactors.length == 1 && denFactors.first == '1');
    if (hasDen) {
      for (final String f in denFactors) {
        final ev = _evalCompoundFactor(f);
        denCoeff = denCoeff * ev.result.coeff;
        ev.result.powers.forEach((k, v) {
          denPowers[k] = (denPowers[k] ?? const _ProdFrac(0, 1)) + v;
        });
        denStepsLaTeX.add("\\bullet \\; ${ev.stepLaTeX}");
        denStepsPlain.add("• ${ev.stepPlain}");
      }
    }
    if (denCoeff.isZero) {
      throw const FormatException('Denominator cannot evaluate to zero.');
    }
    final denFmt = _formatMonomial(denCoeff, denPowers);

    // 3. Divide numerator by denominator (divide coefficients, subtract exponents)
    final _ProdFrac finalCoeff = numCoeff / denCoeff;
    final Set<String> allBases = {...numPowers.keys, ...denPowers.keys};
    final Map<String, _ProdFrac> finalPowers = {};
    final List<String> divLinesLaTeX = [];

    if (!numCoeff.isOne || !denCoeff.isOne) {
      divLinesLaTeX.add(
        "\\bullet \\text{ Simplify coefficients: } \\frac{${numCoeff.toLaTeX()}}{${denCoeff.toLaTeX()}} = \\mathbf{${finalCoeff.toLaTeX()}}",
      );
    }

    for (final String b in (allBases.toList()..sort())) {
      final _ProdFrac pTop = numPowers[b] ?? const _ProdFrac(0, 1);
      final _ProdFrac pBot = denPowers[b] ?? const _ProdFrac(0, 1);
      final _ProdFrac diff = pTop - pBot;
      finalPowers[b] = diff;
      if (hasDen && !pBot.isZero) {
        divLinesLaTeX.add(
          "\\bullet \\text{ Subtract powers of } $b: \\; $b^{${pTop.toExpLaTeX()} - (${pBot.toExpLaTeX()})} = \\mathbf{$b^{${diff.toExpLaTeX()}}}",
        );
      }
    }

    final finalFmt = _formatMonomial(finalCoeff, finalPowers);
    final String givenExpr = hasDen
        ? "\\frac{${numRaw.trim().replaceAll('*', ' \\times ')}}{${denRaw.trim().replaceAll('*', ' \\times ')}}"
        : numRaw.trim().replaceAll('*', ' \\times ');

    final String summaryBox =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Numerator Simplified} & ${numFmt.indexLaTeX} \\\\ \\hline "
        "${hasDen ? '\\textbf{Denominator Simplified} & ${denFmt.indexLaTeX} \\\\ \\hline ' : ''}"
        "\\textbf{Final Answer} & \\mathbf{${finalFmt.positiveLaTeX}} \\\\ \\hline "
        "\\end{array}";

    return ProductOfIndicesResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Numerator": numFmt.indexLaTeX,
        if (hasDen) "Denominator": denFmt.indexLaTeX,
        "Simplified Answer": "\\mathbf{${finalFmt.positiveLaTeX}}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Simplify } $givenExpr",
        "",
        "\\textbf{Step 1: Expand All Powers in the Numerator}",
        ...numStepsLaTeX,
        "\\text{Combined Numerator} = \\mathbf{${numFmt.indexLaTeX}}",
        if (hasDen) ...[
          "",
          "\\textbf{Step 2: Expand All Powers in the Denominator}",
          ...denStepsLaTeX,
          "\\text{Combined Denominator} = \\mathbf{${denFmt.indexLaTeX}}",
          "",
          "\\textbf{Step 3: Divide Numerator by Denominator}",
          "\\frac{${numFmt.indexLaTeX}}{${denFmt.indexLaTeX}}",
          ...divLinesLaTeX,
        ],
        "\\therefore \\; \\text{Final Answer} = \\mathbf{${finalFmt.positiveLaTeX}}",
      ],
      steps: [
        ProductOfIndicesStep(
          title: "Step 1: Expand Every Bracketed Power in the Numerator",
          description: numStepsPlain.join('\n'),
          mathLinesLaTeX: [
            ...numStepsLaTeX,
            "\\text{Numerator} = \\mathbf{${numFmt.indexLaTeX}}",
          ],
        ),
        if (hasDen)
          ProductOfIndicesStep(
            title: "Step 2: Expand Every Bracketed Power in the Denominator",
            description: denStepsPlain.join('\n'),
            mathLinesLaTeX: [
              ...denStepsLaTeX,
              "\\text{Denominator} = \\mathbf{${denFmt.indexLaTeX}}",
            ],
          ),
        ProductOfIndicesStep(
          title: hasDen
              ? "Step 3: Simplify Coefficients & Subtract Matching Exponents"
              : "Step 2: Write the Final Answer with Positive Indices",
          description: hasDen
              ? "• Divide the numerator coefficient by the denominator coefficient, and subtract matching variable exponents to obtain \$${finalFmt.positiveLaTeX}\$."
              : "• Express any negative powers in the denominator to obtain \$${finalFmt.positiveLaTeX}\$.",
          mathLinesLaTeX: [
            ...divLinesLaTeX,
            "\\therefore \\; \\mathbf{${finalFmt.positiveLaTeX}}",
          ],
        ),
      ],
      canvasData: ProductOfIndicesCanvasData(
        headerLaTeX: "\\text{Compound Power Simplification}",
        subHeaderLaTeX:
        hasDen ? "\\frac{${numFmt.indexLaTeX}}{${denFmt.indexLaTeX}} = \\mathbf{${finalFmt.positiveLaTeX}}" : "\\mathbf{${finalFmt.positiveLaTeX}}",
        card1Title: "Numerator",
        card1LaTeX: numFmt.indexLaTeX,
        card2Title: hasDen ? "Denominator" : "Index Form",
        card2LaTeX: hasDen ? denFmt.indexLaTeX : finalFmt.indexLaTeX,
        card3Title: "Final Answer",
        card3LaTeX: "\\mathbf{${finalFmt.positiveLaTeX}}",
        mainBoxLaTeX: summaryBox,
        bottomSummaryLaTeX: "\\therefore \\; \\mathbf{${finalFmt.positiveLaTeX}}",
      ),
    );
  }
}