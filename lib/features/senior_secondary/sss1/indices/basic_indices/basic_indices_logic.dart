import 'dart:math' as math;
import 'basic_indices_models.dart';

/// Exact rational number helper for fractional exponents (like a^(-1/2)) and coefficient fractions.
class _IdxFrac {
  final int num;
  final int den;

  const _IdxFrac(this.num, [this.den = 1]);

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

  factory _IdxFrac.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _IdxFrac(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _IdxFrac(sign * (an ~/ g), ad ~/ g);
  }

  _IdxFrac operator +(_IdxFrac o) =>
      _IdxFrac.from(num * o.den + o.num * den, den * o.den);
  _IdxFrac operator -(_IdxFrac o) =>
      _IdxFrac.from(num * o.den - o.num * den, den * o.den);
  _IdxFrac operator *(_IdxFrac o) => _IdxFrac.from(num * o.num, den * o.den);
  _IdxFrac operator /(_IdxFrac o) {
    if (o.num == 0) throw const FormatException('Cannot divide by zero.');
    return _IdxFrac.from(num * o.den, den * o.num);
  }

  bool get isZero => num == 0;
  bool get isOne => num == 1 && den == 1;
  bool get isNeg => num < 0;
  bool get isInt => den == 1;
  _IdxFrac abs() => _IdxFrac(num.abs(), den);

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

/// Parsed monomial term: coefficient * (base1^p1 * base2^p2 * ...)
/// Supports numeric bases (e.g. 3^4), algebraic bases (e.g. 5b^2, 12x^4y^5), and bracketed terms (e.g. (5x)^-3).
class _Monomial {
  final _IdxFrac coeff;
  final Map<String, _IdxFrac> powers; // base symbol (e.g. 'b', 'x', '3') -> exponent
  final bool isPureNumericBase;
  final String rawDisplayLaTeX;

  const _Monomial({
    required this.coeff,
    required this.powers,
    required this.isPureNumericBase,
    required this.rawDisplayLaTeX,
  });
}

class BasicIndicesLogic {
  // ===========================================================================
  // CURATED PRACTICE & EXAM PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<BasicIndicesPreset> examPresets = [
    BasicIndicesPreset(
      chipLabel: "Multiplication Law: b⁵ × b²",
      mode: 0,
      term1: "b^5",
      term2: "b^2",
    ),
    BasicIndicesPreset(
      chipLabel: "With Coefficients: 5b² × 2b³",
      mode: 0,
      term1: "5b^2",
      term2: "2b^3",
    ),
    BasicIndicesPreset(
      chipLabel: "Numeric Base: 3⁴ × 3²",
      mode: 0,
      term1: "3^4",
      term2: "3^2",
    ),
    BasicIndicesPreset(
      chipLabel: "Zero Index Cancel: m⁻³ × m³",
      mode: 0,
      term1: "m^-3",
      term2: "m^3",
    ),
    BasicIndicesPreset(
      chipLabel: "3-Term Product: 6x² × 3x⁰ × 2x⁻⁶",
      mode: 0,
      term1: "6x^2",
      term2: "3x^0",
      term3: "2x^-6",
    ),
    BasicIndicesPreset(
      chipLabel: "3-Term Product: 4x³ × x⁵ × 5x²",
      mode: 0,
      term1: "4x^3",
      term2: "x^5",
      term3: "5x^2",
    ),
    BasicIndicesPreset(
      chipLabel: "Multi-Variable: 6pq × 7r²",
      mode: 0,
      term1: "6pq",
      term2: "7r^2",
    ),
    BasicIndicesPreset(
      chipLabel: "Division Law: y⁴ ÷ y²",
      mode: 1,
      term1: "y^4",
      term2: "y^2",
    ),
    BasicIndicesPreset(
      chipLabel: "With Coefficients: 18x³ ÷ 3x²",
      mode: 1,
      term1: "18x^3",
      term2: "3x^2",
    ),
    BasicIndicesPreset(
      chipLabel: "Negative Result Power: 5² ÷ 5⁶",
      mode: 1,
      term1: "5^2",
      term2: "5^6",
    ),
    BasicIndicesPreset(
      chipLabel: "Multi-Variable Division: 12x⁴y⁵ ÷ 3x⁴y²",
      mode: 1,
      term1: "12x^4y^5",
      term2: "3x^4y^2",
    ),
    BasicIndicesPreset(
      chipLabel: "Fraction Reduction: 4ab³ ÷ 3ab",
      mode: 1,
      term1: "4ab^3",
      term2: "3ab",
    ),
    BasicIndicesPreset(
      chipLabel: "Negative Exponent Quotient: 35x²y² ÷ 5x³y³",
      mode: 1,
      term1: "35x^2y^2",
      term2: "5x^3y^3",
    ),
    BasicIndicesPreset(
      chipLabel: "Zero Index Quotient: r⁻⁷ ÷ b⁰",
      mode: 1,
      term1: "r^-7",
      term2: "b^0",
    ),
    BasicIndicesPreset(
      chipLabel: "Negative Index (No Brackets): 5x⁻³",
      mode: 2,
      term1: "5x^-3",
    ),
    BasicIndicesPreset(
      chipLabel: "Negative Index (With Brackets): (5x)⁻³",
      mode: 2,
      term1: "(5x)^-3",
    ),
    BasicIndicesPreset(
      chipLabel: "Zero Index: n⁰",
      mode: 2,
      term1: "n^0",
    ),
    BasicIndicesPreset(
      chipLabel: "Negative Fractional Index: 4a⁻¹/²",
      mode: 2,
      term1: "4a^-1/2",
    ),
  ];

  // ===========================================================================
  // PARSING & FORMATTING HELPERS
  // ===========================================================================
  static _IdxFrac _parseExp(String raw) {
    final String s = raw.trim().replaceAll('(', '').replaceAll(')', '');
    if (s.contains('/')) {
      final List<String> parts = s.split('/');
      return _IdxFrac.from(int.parse(parts[0]), int.parse(parts[1]));
    }
    return _IdxFrac.from(int.parse(s), 1);
  }

  static _Monomial _parseMonomial(String raw) {
    final String s = raw.trim().replaceAll('−', '-').replaceAll(' ', '');
    if (s.isEmpty) {
      throw const FormatException('Please enter a valid index term (e.g. 5b^2 or 3^4).');
    }

    // 1. Check for pure numeric power e.g. "3^4", "5^-2", "10^9"
    final RegExp pureNumPow =
    RegExp(r'^([+-]?\d+)\^(\(?[+-]?\d+(?:/\d+)?\)?)$');
    final Match? pnp = pureNumPow.firstMatch(s);
    if (pnp != null) {
      final String baseNum = pnp.group(1)!;
      final _IdxFrac exp = _parseExp(pnp.group(2)!);
      return _Monomial(
        coeff: const _IdxFrac(1, 1),
        powers: {baseNum: exp},
        isPureNumericBase: true,
        rawDisplayLaTeX: '${baseNum}^{${exp.toExpLaTeX()}}',
      );
    }

    // 2. Check for bracketed monomial power e.g. "(5x)^-3"
    final RegExp bracketReg =
    RegExp(r'^\(([+-]?\d*)([a-zA-Z0-9^+-]+)\)\^([+-]?\d+)$');
    final Match? bm = bracketReg.firstMatch(s);
    if (bm != null) {
      final int outerExp = int.parse(bm.group(3)!);
      final String innerCoeffStr = bm.group(1)!;
      final String innerVarsStr = bm.group(2)!;
      final int innerCoeff = innerCoeffStr.isEmpty || innerCoeffStr == '+'
          ? 1
          : (innerCoeffStr == '-' ? -1 : int.parse(innerCoeffStr));

      final _Monomial inner = _parseMonomial(innerVarsStr);
      _IdxFrac newCoeff;
      if (outerExp >= 0) {
        newCoeff = _IdxFrac.from(math.pow(innerCoeff, outerExp).toInt(), 1);
      } else {
        newCoeff = _IdxFrac.from(1, math.pow(innerCoeff, outerExp.abs()).toInt());
      }
      final Map<String, _IdxFrac> newPowers = {};
      inner.powers.forEach((k, v) {
        newPowers[k] = v * _IdxFrac(outerExp, 1);
      });
      return _Monomial(
        coeff: newCoeff,
        powers: newPowers,
        isPureNumericBase: false,
        rawDisplayLaTeX: '($innerCoeffStr${inner.rawDisplayLaTeX})^{$outerExp}',
      );
    }

    // 3. Standard algebraic monomial: optional coefficient + variable^power sequence (e.g. 12x^4y^5, 4a^-1/2, b^5)
    final RegExp coeffPrefix = RegExp(r'^([+-]?\d+)?(.*)$');
    final Match? cm = coeffPrefix.firstMatch(s);
    if (cm == null) {
      throw FormatException("Could not read '$raw' as a valid index term.");
    }

    final String cStr = cm.group(1) ?? '';
    final String rest = cm.group(2) ?? '';
    final _IdxFrac coeff = cStr.isEmpty
        ? const _IdxFrac(1, 1)
        : (cStr == '-'
        ? const _IdxFrac(-1, 1)
        : _IdxFrac.from(int.parse(cStr), 1));

    final Map<String, _IdxFrac> powers = {};
    final StringBuffer disp = StringBuffer();
    if (!coeff.isOne || rest.isEmpty) {
      disp.write(coeff.toLaTeX());
    }

    if (rest.isNotEmpty) {
      final RegExp varReg =
      RegExp(r'([a-zA-Z])(?:\^(\(?[+-]?\d+(?:/\d+)?\)?))?');
      int pos = 0;
      for (final RegExpMatch vm in varReg.allMatches(rest)) {
        if (vm.start != pos) {
          throw FormatException(
            "Invalid syntax near '${rest.substring(pos)}' in '$raw'. Use format like 5b^2 or 12x^4y^5.",
          );
        }
        final String vName = vm.group(1)!;
        final _IdxFrac exp =
        vm.group(2) != null ? _parseExp(vm.group(2)!) : const _IdxFrac(1, 1);
        powers[vName] = (powers[vName] ?? const _IdxFrac(0, 1)) + exp;
        if (vm.group(2) != null) {
          disp.write('$vName^{${exp.toExpLaTeX()}}');
        } else {
          disp.write(vName);
        }
        pos = vm.end;
      }
      if (pos != rest.length) {
        throw FormatException(
          "Could not parse '$raw'. Use '^' for powers (e.g. 5b^2, x^-3).",
        );
      }
    }

    return _Monomial(
      coeff: coeff,
      powers: powers,
      isPureNumericBase: false,
      rawDisplayLaTeX: disp.toString(),
    );
  }

  /// Formats a combined monomial both in index form (allowing negative powers) and positive-index fraction form.
  static ({String indexFormLaTeX, String positiveFractionLaTeX, bool hasNegative})
  _formatResultMonomial(_IdxFrac coeff, Map<String, _IdxFrac> powers) {
    final List<String> indexParts = [];
    final List<String> numVars = [];
    final List<String> denVars = [];
    bool hasNeg = false;

    final List<String> sortedKeys = powers.keys.toList()..sort();
    for (final String k in sortedKeys) {
      final _IdxFrac p = powers[k]!;
      if (p.isZero) continue;
      if (p.isOne) {
        indexParts.add(k);
        numVars.add(k);
      } else if (p.isNeg) {
        hasNeg = true;
        indexParts.add('$k^{${p.toExpLaTeX()}}');
        final _IdxFrac posP = p.abs();
        denVars.add(posP.isOne ? k : '$k^{${posP.toExpLaTeX()}}');
      } else {
        indexParts.add('$k^{${p.toExpLaTeX()}}');
        numVars.add('$k^{${p.toExpLaTeX()}}');
      }
    }

    // Index form
    String idxStr;
    if (indexParts.isEmpty) {
      idxStr = coeff.toLaTeX();
    } else if (coeff.isOne) {
      idxStr = indexParts.join();
    } else if (coeff.num == -1 && coeff.den == 1) {
      idxStr = '-${indexParts.join()}';
    } else {
      idxStr = '${coeff.toLaTeX()}${indexParts.join()}';
    }

    // Positive-index fraction form
    final String sign = coeff.num < 0 ? '-' : '';
    final int absNum = coeff.num.abs();
    final int absDen = coeff.den;

    final String topPart = (absNum == 1 && numVars.isNotEmpty)
        ? numVars.join()
        : '$absNum${numVars.join()}';
    final String botPart = (absDen == 1 && denVars.isNotEmpty)
        ? denVars.join()
        : (denVars.isEmpty && absDen == 1 ? '' : '$absDen${denVars.join()}');

    final String posFracStr =
    botPart.isEmpty ? '$sign$topPart' : '$sign\\frac{$topPart}{$botPart}';

    return (
    indexFormLaTeX: idxStr,
    positiveFractionLaTeX: posFracStr,
    hasNegative: hasNeg || absDen > 1,
    );
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static BasicIndicesResult solve({
    required int mode,
    required String term1Str,
    String term2Str = '',
    String term3Str = '',
  }) {
    try {
      if (mode == 0) {
        return _solveMultiplication(term1Str, term2Str, term3Str);
      } else if (mode == 1) {
        return _solveDivision(term1Str, term2Str);
      } else {
        return _solveSingleSimplify(term1Str);
      }
    } catch (e) {
      return BasicIndicesResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your index expression (e.g. 5b^2, 18x^3, 5x^-3) and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: MULTIPLICATION LAW (b^x × b^y = b^(x+y)) — SHOWS BOTH METHODS!
  // ===========================================================================
  static BasicIndicesResult _solveMultiplication(
      String t1Raw,
      String t2Raw,
      String t3Raw,
      ) {
    final List<String> rawList = [t1Raw, t2Raw];
    if (t3Raw.trim().isNotEmpty) rawList.add(t3Raw);

    final List<_Monomial> terms = rawList.map(_parseMonomial).toList();
    final String givenExprLaTeX =
    terms.map((t) => t.rawDisplayLaTeX).join(' \\times ');

    // Multiply coefficients and sum exponents per base
    _IdxFrac totalCoeff = const _IdxFrac(1, 1);
    final Map<String, List<_IdxFrac>> expLists = {};
    for (final _Monomial t in terms) {
      totalCoeff = totalCoeff * t.coeff;
      t.powers.forEach((base, exp) {
        expLists.putIfAbsent(base, () => []).add(exp);
      });
    }

    final Map<String, _IdxFrac> finalPowers = {};
    final List<String> lawLinesLaTeX = [];
    final List<String> lawPlain = [];

    final List<String> coeffNums = terms.map((t) => t.coeff.toLaTeX()).toList();
    final bool hasNonOneCoeff = terms.any((t) => !t.coeff.isOne);
    if (hasNonOneCoeff) {
      lawLinesLaTeX.add(
        "\\bullet \\text{ Multiply coefficients: } ${coeffNums.join(' \\times ')} = \\mathbf{${totalCoeff.toLaTeX()}}",
      );
      lawPlain.add(
        "• Multiply the numerical coefficients: \$${coeffNums.join(' \\times ')} = ${totalCoeff.toLaTeX()}\$.",
      );
    }

    final List<String> sortedBases = expLists.keys.toList()..sort();
    for (final String b in sortedBases) {
      final List<_IdxFrac> exps = expLists[b]!;
      _IdxFrac sum = const _IdxFrac(0, 1);
      for (final _IdxFrac e in exps) {
        sum = sum + e;
      }
      finalPowers[b] = sum;
      final String sumExpr = exps
          .asMap()
          .entries
          .map((e) => e.key == 0
          ? e.value.toExpLaTeX()
          : (e.value.isNeg ? ' + (${e.value.toExpLaTeX()})' : ' + ${e.value.toExpLaTeX()}'))
          .join();
      final String zeroNote =
      sum.isZero ? ' = \\mathbf{1} \\; (\\text{since } $b^0 = 1)' : '';
      lawLinesLaTeX.add(
        "\\bullet \\text{ Add powers of base } $b: \\; $b^{$sumExpr} = \\mathbf{$b^{${sum.toExpLaTeX()}}}$zeroNote",
      );
      lawPlain.add(
        "• Add the indices of base \$$b\$: \$$b^{$sumExpr} = $b^{${sum.toExpLaTeX()}}\$${sum.isZero ? ' = 1 (zero index law)' : ''}.",
      );
    }

    final formatted = _formatResultMonomial(totalCoeff, finalPowers);

    // Method 1: Expansion Method (when exponents are small integers so students see WHY the law works!)
    final List<String> expansionLinesLaTeX = [];
    final bool canExpand = terms.every((t) =>
        t.powers.values.every((p) => p.isInt && p.num.abs() <= 6));
    if (canExpand && sortedBases.length == 1) {
      final String b = sortedBases.first;
      final List<String> expandedGroups = [];
      for (final _Monomial t in terms) {
        final _IdxFrac p = t.powers[b] ?? const _IdxFrac(0, 1);
        final String cPart = t.coeff.isOne ? '' : '${t.coeff.toLaTeX()} \\times ';
        if (p.num > 0) {
          final String rep = List.filled(p.num, b).join(' \\times ');
          expandedGroups.add('($cPart$rep)');
        } else if (p.num == 0) {
          expandedGroups.add('(${t.coeff.toLaTeX()} \\times 1)');
        } else {
          final String rep = List.filled(p.num.abs(), b).join(' \\times ');
          expandedGroups.add('\\frac{${t.coeff.toLaTeX()}}{$rep}');
        }
      }
      expansionLinesLaTeX.add(
        "$givenExprLaTeX = ${expandedGroups.join(' \\times ')} = \\mathbf{${formatted.positiveFractionLaTeX}}",
      );
    }

    final String summaryBox =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Law Used} & b^x \\times b^y = b^{x + y} \\\\ \\hline "
        "\\textbf{Index Form} & \\mathbf{${formatted.indexFormLaTeX}} \\\\ \\hline "
        "\\textbf{Positive-Index Form} & \\mathbf{${formatted.positiveFractionLaTeX}} \\\\ \\hline "
        "\\end{array}";

    return BasicIndicesResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Expression": givenExprLaTeX,
        "Index Form": "\\mathbf{${formatted.indexFormLaTeX}}",
        if (formatted.hasNegative)
          "Positive-Index Form": "\\mathbf{${formatted.positiveFractionLaTeX}}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Simplify } $givenExprLaTeX",
        if (expansionLinesLaTeX.isNotEmpty) ...[
          "",
          "\\textbf{METHOD 1: Expansion Method}",
          ...expansionLinesLaTeX,
        ],
        "",
        "\\textbf{METHOD 2: Direct Multiplication Law } (b^x \\times b^y = b^{x + y})",
        ...lawLinesLaTeX,
        "\\therefore \\; $givenExprLaTeX = \\mathbf{${formatted.indexFormLaTeX}}${formatted.hasNegative ? ' = \\mathbf{${formatted.positiveFractionLaTeX}}' : ''}",
      ],
      steps: [
        if (expansionLinesLaTeX.isNotEmpty)
          BasicIndicesStep(
            title: "Method 1: Expand Each Power into Repeated Factors",
            description:
            "• Write out each power as repeated multiplication (and negative powers as fractions \$b^{-k} = \\frac{1}{b^k}\$), then combine or cancel identical factors.",
            mathLinesLaTeX: expansionLinesLaTeX,
          ),
        BasicIndicesStep(
          title: "Method 2: Apply the Multiplication Law (\$b^x \\times b^y = b^{x+y}\$)",
          description: lawPlain.join('\n'),
          mathLinesLaTeX: [
            ...lawLinesLaTeX,
            "\\therefore \\; \\mathbf{${formatted.indexFormLaTeX}}${formatted.hasNegative ? ' = \\mathbf{${formatted.positiveFractionLaTeX}}' : ''}",
          ],
        ),
      ],
      canvasData: BasicIndicesCanvasData(
        headerLaTeX: "\\text{Multiplication Law of Indices: } $givenExprLaTeX",
        subHeaderLaTeX:
        "\\text{Multiply coefficients and ADD powers of identical bases: } b^x \\times b^y = b^{x+y}",
        card1Title: "Law Applied",
        card1LaTeX: "b^x \\times b^y = b^{x+y}",
        card2Title: "Index Form",
        card2LaTeX: "\\mathbf{${formatted.indexFormLaTeX}}",
        card3Title: "Positive Form",
        card3LaTeX: "\\mathbf{${formatted.positiveFractionLaTeX}}",
        mainBoxLaTeX: summaryBox,
        bottomSummaryLaTeX:
        "\\therefore \\; $givenExprLaTeX = \\mathbf{${formatted.positiveFractionLaTeX}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: DIVISION LAW (b^x ÷ b^y = b^(x-y)) — SHOWS BOTH METHODS!
  // ===========================================================================
  static BasicIndicesResult _solveDivision(String numRaw, String denRaw) {
    final _Monomial numTerm = _parseMonomial(numRaw);
    final _Monomial denTerm = _parseMonomial(denRaw);

    if (denTerm.coeff.isZero) {
      throw const FormatException('Cannot divide by zero.');
    }

    final String givenExprLaTeX =
        "${numTerm.rawDisplayLaTeX} \\div ${denTerm.rawDisplayLaTeX} = \\frac{${numTerm.rawDisplayLaTeX}}{${denTerm.rawDisplayLaTeX}}";

    final _IdxFrac finalCoeff = numTerm.coeff / denTerm.coeff;
    final Set<String> allBases = {...numTerm.powers.keys, ...denTerm.powers.keys};
    final List<String> sortedBases = allBases.toList()..sort();

    final Map<String, _IdxFrac> finalPowers = {};
    final List<String> lawLinesLaTeX = [];
    final List<String> lawPlain = [];

    if (!numTerm.coeff.isOne || !denTerm.coeff.isOne) {
      lawLinesLaTeX.add(
        "\\bullet \\text{ Divide coefficients: } \\frac{${numTerm.coeff.toLaTeX()}}{${denTerm.coeff.toLaTeX()}} = \\mathbf{${finalCoeff.toLaTeX()}}",
      );
      lawPlain.add(
        "• Divide the coefficients: \$\\frac{${numTerm.coeff.toLaTeX()}}{${denTerm.coeff.toLaTeX()}} = ${finalCoeff.toLaTeX()}\$.",
      );
    }

    for (final String b in sortedBases) {
      final _IdxFrac pTop = numTerm.powers[b] ?? const _IdxFrac(0, 1);
      final _IdxFrac pBot = denTerm.powers[b] ?? const _IdxFrac(0, 1);
      final _IdxFrac diff = pTop - pBot;
      finalPowers[b] = diff;

      final String botDisplay =
      pBot.isNeg ? '(${pBot.toExpLaTeX()})' : pBot.toExpLaTeX();
      final String zeroNote =
      diff.isZero ? ' = \\mathbf{1} \\; (\\text{since } $b^0 = 1)' : '';
      lawLinesLaTeX.add(
        "\\bullet \\text{ Subtract powers of base } $b: \\; $b^{${pTop.toExpLaTeX()} - $botDisplay} = \\mathbf{$b^{${diff.toExpLaTeX()}}}$zeroNote",
      );
      lawPlain.add(
        "• Subtract powers of base \$$b\$: \$$b^{${pTop.toExpLaTeX()} - $botDisplay} = $b^{${diff.toExpLaTeX()}}\$${diff.isZero ? ' = 1' : ''}.",
      );
    }

    final formatted = _formatResultMonomial(finalCoeff, finalPowers);

    // Method 1: Expansion & Cancellation (when single base with small positive integer powers)
    final List<String> cancelLinesLaTeX = [];
    if (sortedBases.length == 1) {
      final String b = sortedBases.first;
      final _IdxFrac p1 = numTerm.powers[b] ?? const _IdxFrac(0, 1);
      final _IdxFrac p2 = denTerm.powers[b] ?? const _IdxFrac(0, 1);
      if (p1.isInt && p2.isInt && p1.num > 0 && p2.num > 0 && p1.num <= 6 && p2.num <= 6) {
        final String topRep = List.filled(p1.num, b).join(' \\times ');
        final String botRep = List.filled(p2.num, b).join(' \\times ');
        final String c1 = numTerm.coeff.isOne ? '' : '${numTerm.coeff.toLaTeX()} \\times ';
        final String c2 = denTerm.coeff.isOne ? '' : '${denTerm.coeff.toLaTeX()} \\times ';
        cancelLinesLaTeX.add(
          "\\frac{${numTerm.rawDisplayLaTeX}}{${denTerm.rawDisplayLaTeX}} = \\frac{$c1$topRep}{$c2$botRep} = \\mathbf{${formatted.positiveFractionLaTeX}}",
        );
      }
    }

    final String summaryBox =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Law Used} & b^x \\div b^y = b^{x - y} \\\\ \\hline "
        "\\textbf{Index Form} & \\mathbf{${formatted.indexFormLaTeX}} \\\\ \\hline "
        "\\textbf{Positive-Index Form} & \\mathbf{${formatted.positiveFractionLaTeX}} \\\\ \\hline "
        "\\end{array}";

    return BasicIndicesResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Quotient": "\\frac{${numTerm.rawDisplayLaTeX}}{${denTerm.rawDisplayLaTeX}}",
        "Index Form": "\\mathbf{${formatted.indexFormLaTeX}}",
        if (formatted.hasNegative)
          "Positive-Index Form": "\\mathbf{${formatted.positiveFractionLaTeX}}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Simplify } $givenExprLaTeX",
        if (cancelLinesLaTeX.isNotEmpty) ...[
          "",
          "\\textbf{METHOD 1: Expansion \\& Fraction Cancellation}",
          ...cancelLinesLaTeX,
        ],
        "",
        "\\textbf{METHOD 2: Direct Division Law } (b^x \\div b^y = b^{x - y})",
        ...lawLinesLaTeX,
        "\\therefore \\; \\frac{${numTerm.rawDisplayLaTeX}}{${denTerm.rawDisplayLaTeX}} = \\mathbf{${formatted.indexFormLaTeX}}${formatted.hasNegative ? ' = \\mathbf{${formatted.positiveFractionLaTeX}}' : ''}",
      ],
      steps: [
        if (cancelLinesLaTeX.isNotEmpty)
          BasicIndicesStep(
            title: "Method 1: Expand Numerator & Denominator and Cancel Common Factors",
            description:
            "• Write out both numerator and denominator as repeated factors and cancel matching factors from top and bottom.",
            mathLinesLaTeX: cancelLinesLaTeX,
          ),
        BasicIndicesStep(
          title: "Method 2: Apply the Division Law (\$b^x \\div b^y = b^{x - y}\$)",
          description: lawPlain.join('\n'),
          mathLinesLaTeX: [
            ...lawLinesLaTeX,
            "\\therefore \\; \\mathbf{${formatted.indexFormLaTeX}}${formatted.hasNegative ? ' = \\mathbf{${formatted.positiveFractionLaTeX}}' : ''}",
          ],
        ),
      ],
      canvasData: BasicIndicesCanvasData(
        headerLaTeX: "\\text{Division Law of Indices: } $givenExprLaTeX",
        subHeaderLaTeX:
        "\\text{Divide coefficients and SUBTRACT powers of identical bases: } b^x \\div b^y = b^{x - y}",
        card1Title: "Law Applied",
        card1LaTeX: "b^x \\div b^y = b^{x-y}",
        card2Title: "Index Form",
        card2LaTeX: "\\mathbf{${formatted.indexFormLaTeX}}",
        card3Title: "Positive Form",
        card3LaTeX: "\\mathbf{${formatted.positiveFractionLaTeX}}",
        mainBoxLaTeX: summaryBox,
        bottomSummaryLaTeX:
        "\\therefore \\; \\frac{${numTerm.rawDisplayLaTeX}}{${denTerm.rawDisplayLaTeX}} = \\mathbf{${formatted.positiveFractionLaTeX}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 2: ZERO, NEGATIVE & BRACKETED INDEX SIMPLIFIER (5x^-3 vs (5x)^-3)
  // ===========================================================================
  static BasicIndicesResult _solveSingleSimplify(String rawTerm) {
    final _Monomial term = _parseMonomial(rawTerm);
    final formatted = _formatResultMonomial(term.coeff, term.powers);

    final bool hadBrackets = rawTerm.contains('(');
    final String bracketNoteLaTeX = hadBrackets
        ? "\\text{Bracket Rule: The outer exponent applies to BOTH the coefficient and the variable inside the bracket!}"
        : "\\text{No-Bracket Rule: The exponent applies ONLY to the variable immediately before it — NOT to the leading coefficient!}";

    final String summaryBox =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Original Expression} & ${term.rawDisplayLaTeX} \\\\ \\hline "
        "\\textbf{Positive-Index Form} & \\mathbf{${formatted.positiveFractionLaTeX}} \\\\ \\hline "
        "\\end{array}";

    return BasicIndicesResult(
      mode: 2,
      finalAnswersLaTeX: {
        "Original": term.rawDisplayLaTeX,
        "Simplified Form": "\\mathbf{${formatted.positiveFractionLaTeX}}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Simplify } ${term.rawDisplayLaTeX}",
        "",
        "\\textbf{Step 1: Apply Zero-Index } (b^0 = 1) \\textbf{ \\& Negative-Index } \\left(b^{-n} = \\frac{1}{b^n}\\right) \\textbf{ Laws}",
        bracketNoteLaTeX,
        "${term.rawDisplayLaTeX} = \\mathbf{${formatted.positiveFractionLaTeX}}",
      ],
      steps: [
        BasicIndicesStep(
          title: "Step 1: Check Brackets & Identify Which Factor Carries the Exponent",
          description: hadBrackets
              ? "• Because brackets are present around the term, the exponent acts on EVERY factor inside the brackets (coefficient and variable)."
              : "• Without brackets, the exponent acts ONLY on the letter directly beneath it; the coefficient stays in the numerator.",
          mathLinesLaTeX: [bracketNoteLaTeX],
        ),
        BasicIndicesStep(
          title: "Step 2: Apply \$b^0 = 1\$ and \$b^{-n} = \\frac{1}{b^n}\$",
          description:
          "• Rewrite every negative exponent as a positive exponent in the denominator to obtain \$${formatted.positiveFractionLaTeX}\$.",
          mathLinesLaTeX: [
            summaryBox,
            "\\therefore \\; ${term.rawDisplayLaTeX} = \\mathbf{${formatted.positiveFractionLaTeX}}",
          ],
        ),
      ],
      canvasData: BasicIndicesCanvasData(
        headerLaTeX: "\\text{Zero \\& Negative Index Law: } ${term.rawDisplayLaTeX}",
        subHeaderLaTeX: "b^0 = 1 \\quad | \\quad b^{-n} = \\frac{1}{b^n}",
        card1Title: "Input",
        card1LaTeX: term.rawDisplayLaTeX,
        card2Title: "Rule",
        card2LaTeX: "b^{-n} = \\frac{1}{b^n}",
        card3Title: "Simplified",
        card3LaTeX: "\\mathbf{${formatted.positiveFractionLaTeX}}",
        mainBoxLaTeX: summaryBox,
        bottomSummaryLaTeX:
        "\\therefore \\; ${term.rawDisplayLaTeX} = \\mathbf{${formatted.positiveFractionLaTeX}}",
      ),
    );
  }
}