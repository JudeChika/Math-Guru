import 'dart:math' as math;
import 'base_fraction_to_base10_models.dart';

/// Exact Rational Arithmetic helper so fractional sums are never distorted by floating-point rounding.
class _ExactFrac {
  final int num;
  final int den;

  const _ExactFrac(this.num, [this.den = 1]);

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

  factory _ExactFrac.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _ExactFrac(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _ExactFrac(sign * (an ~/ g), ad ~/ g);
  }

  _ExactFrac operator +(_ExactFrac other) =>
      _ExactFrac.from(num * other.den + other.num * den, den * other.den);

  double get toDouble => num / den;
  bool get isInteger => den == 1;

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
    final int whole = an ~/ den;
    final int rem = an % den;
    if (rem == 0) return '$sign$whole';
    return '$sign$whole\\frac{$rem}{$den}';
  }
}

class BaseFractionToBase10Logic {
  static const String _digits = '0123456789ABCDEF';

  // ===========================================================================
  // CURATED EXAMINATION & PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<BaseFractionPreset> examPresets = [
    BaseFractionPreset(
      chipLabel: "Pure Binary Fraction: 0.1101₂ → Base 10",
      numberInput: "0.1101",
      sourceBaseInput: "2",
    ),
    BaseFractionPreset(
      chipLabel: "WAEC Standard Mixed Binary: 110.101₂ → Base 10",
      numberInput: "110.101",
      sourceBaseInput: "2",
    ),
    BaseFractionPreset(
      chipLabel: "Binary Practice: 1011.011₂ → Base 10",
      numberInput: "1011.011",
      sourceBaseInput: "2",
    ),
    BaseFractionPreset(
      chipLabel: "Base 4 Fraction: 21.23₄ → Base 10",
      numberInput: "21.23",
      sourceBaseInput: "4",
    ),
    BaseFractionPreset(
      chipLabel: "NECO Standard Base 5: 23.14₅ → Base 10",
      numberInput: "23.14",
      sourceBaseInput: "5",
    ),
    BaseFractionPreset(
      chipLabel: "Base 3 Fraction: 12.12₃ → Base 10",
      numberInput: "12.12",
      sourceBaseInput: "3",
    ),
    BaseFractionPreset(
      chipLabel: "Octal Fraction: 41.24₈ → Base 10",
      numberInput: "41.24",
      sourceBaseInput: "8",
    ),
    BaseFractionPreset(
      chipLabel: "Hexadecimal Fraction: A2.4₁₆ → Base 10",
      numberInput: "A2.4",
      sourceBaseInput: "16",
    ),
  ];

  static String _validDigitsList(int base) {
    final List<String> allowed = List.generate(base, (int i) => _digits[i]);
    if (allowed.length <= 1) return allowed.join();
    return '${allowed.sublist(0, allowed.length - 1).join(', ')} and ${allowed.last}';
  }

  static String _cleanDouble(double v, {int maxDecimals = 6}) {
    if ((v - v.roundToDouble()).abs() < 1e-10) {
      return v.round().toString();
    }
    String s = v.toStringAsFixed(maxDecimals);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  // ===========================================================================
  // MAIN SOLVER (ZERO SKIPPED STEPS)
  // ===========================================================================
  static BaseFractionToBase10Result solve({
    required String numberStr,
    required String sourceBaseStr,
  }) {
    try {
      final int? base = int.tryParse(sourceBaseStr.trim());
      if (base == null || base < 2 || base > 16) {
        throw const FormatException(
          'Please enter a valid source base between 2 and 16.',
        );
      }

      String clean = numberStr.trim().toUpperCase().replaceAll(' ', '');
      if (clean.isEmpty) {
        throw const FormatException(
          'Please enter a fractional number (e.g. 110.101 or 0.1101).',
        );
      }

      if (clean.startsWith('.')) {
        clean = '0$clean';
      }

      final List<String> parts = clean.split('.');
      if (parts.length != 2 || parts[1].isEmpty) {
        throw const FormatException(
          'Please include a radix (decimal) point and at least one fractional digit (e.g. 110.101 or 0.23).',
        );
      }

      final String intStr = parts[0];
      final String fracStr = parts[1];

      if (fracStr.length > 8) {
        throw const FormatException(
          'Please enter at most 8 fractional digits for exact rational arithmetic without integer overflow.',
        );
      }

      // Validate every digit in both integer and fractional parts
      final List<int> intDigits = [];
      for (int i = 0; i < intStr.length; i++) {
        final String ch = intStr[i];
        final int idx = _digits.indexOf(ch);
        if (idx == -1 || idx >= base) {
          throw FormatException(
            "Invalid digit '$ch' in whole part for Base $base! Valid digits in Base $base are only ${_validDigitsList(base)}.",
          );
        }
        intDigits.add(idx);
      }

      final List<int> fracDigits = [];
      for (int i = 0; i < fracStr.length; i++) {
        final String ch = fracStr[i];
        final int idx = _digits.indexOf(ch);
        if (idx == -1 || idx >= base) {
          throw FormatException(
            "Invalid digit '$ch' in fractional part for Base $base! Valid digits in Base $base are only ${_validDigitsList(base)}.",
          );
        }
        fracDigits.add(idx);
      }

      final int nInt = intDigits.length;
      final int nFrac = fracDigits.length;
      final bool usesLetters =
          intDigits.any((d) => d >= 10) || fracDigits.any((d) => d >= 10);

      // 1. Build Place-Value Mapping Table (Whole + Radix Point + Fraction)
      final List<String> indexCells = [];
      final List<String> digitCells = [];
      final List<String> powerCells = [];
      final List<String> valueCells = [];

      final List<String> fullExpandedTerms = [];
      final List<String> intTermEvalLaTeX = [];
      final List<String> intTermEvalPlain = [];
      final List<int> intTermProducts = [];

      for (int i = 0; i < nInt; i++) {
        final int power = nInt - 1 - i;
        final String ch = intStr[i];
        final int d = intDigits[i];
        final int powVal = math.pow(base, power).toInt();
        final int prod = d * powVal;
        intTermProducts.add(prod);

        indexCells.add("+$power");
        digitCells.add(d >= 10 ? "\\mathbf{$ch ($d)}" : "\\mathbf{$ch}");
        powerCells.add("${base}^{$power} = $powVal");
        valueCells.add("$d \\times $powVal = \\mathbf{$prod}");

        fullExpandedTerms.add("($d \\times ${base}^{$power})");
        intTermEvalLaTeX.add(
          "\\bullet \\; $d \\times ${base}^{$power} = $d \\times $powVal = \\mathbf{$prod}",
        );
        intTermEvalPlain.add(
          "• \$$d \\times ${base}^{$power} = $d \\times $powVal = $prod\$",
        );
      }

      // Radix point separator column
      indexCells.add("\\cdot");
      digitCells.add("\\mathbf{.}");
      powerCells.add("\\text{Point}");
      valueCells.add("\\cdot");

      final List<String> fracNegExpLaTeX = [];
      final List<String> fracNegExpPlain = [];
      final List<String> fracUnreducedTermsLaTeX = [];
      final List<String> fracDecTermsStr = [];
      final List<double> fracDecTermsVal = [];
      final List<int> fracScaledNumerators = [];

      final int maxDen = math.pow(base, nFrac).toInt();
      _ExactFrac totalFracPart = const _ExactFrac(0, 1);

      for (int j = 0; j < nFrac; j++) {
        final int k = j + 1; // negative power is -k
        final String ch = fracStr[j];
        final int d = fracDigits[j];
        final int den = math.pow(base, k).toInt();
        final _ExactFrac termFrac = _ExactFrac.from(d, den);
        totalFracPart = totalFracPart + termFrac;

        final int scaleFactor = maxDen ~/ den;
        final int scaledNum = d * scaleFactor;
        fracScaledNumerators.add(scaledNum);

        final double decVal = d / den;
        final String decStr = _cleanDouble(decVal, maxDecimals: 6);
        fracDecTermsVal.add(decVal);
        fracDecTermsStr.add(decStr);

        indexCells.add("-$k");
        digitCells.add(d >= 10 ? "\\mathbf{$ch ($d)}" : "\\mathbf{$ch}");
        powerCells.add("${base}^{-$k} = \\frac{1}{$den}");
        valueCells.add("\\frac{$d}{$den}");

        fullExpandedTerms.add("($d \\times ${base}^{-$k})");
        fracUnreducedTermsLaTeX.add("\\frac{$d}{$den}");

        final String simplifiedNote =
        (d != 0 && _ExactFrac.gcd(d, den) > 1)
            ? " = ${termFrac.toLaTeX()}"
            : "";
        fracNegExpLaTeX.add(
          "\\bullet \\; $d \\times ${base}^{-$k} = $d \\times \\frac{1}{${base}^{$k}} = $d \\times \\frac{1}{$den} = \\frac{$d}{$den}$simplifiedNote = \\mathbf{$decStr}",
        );
        fracNegExpPlain.add(
          "• \$$d \\times ${base}^{-$k} = $d \\times \\frac{1}{${base}^{$k}} = $d \\times \\frac{1}{$den} = \\frac{$d}{$den} = $decStr\$",
        );
      }

      // 2. Integer Part Sum
      int intPartSum = 0;
      for (final int p in intTermProducts) {
        intPartSum += p;
      }

      // 3. Fractional Part Exact Sum via Common Denominator (maxDen = base^nFrac)
      final int sumScaledNum =
      fracScaledNumerators.fold(0, (int a, int b) => a + b);
      final int finalGcd = _ExactFrac.gcd(sumScaledNum, maxDen);

      final List<String> fracAdditionLinesLaTeX = [
        "\\text{Fractional Part} = ${fracUnreducedTermsLaTeX.join(' + ')}",
        "\\text{Common Denominator (LCD)} = ${base}^{$nFrac} = \\mathbf{$maxDen}",
        "\\text{Convert each fraction to denominator } $maxDen: \\quad \\frac{${fracScaledNumerators.join(' + ')}}{$maxDen} = \\mathbf{\\frac{$sumScaledNum}{$maxDen}}",
      ];
      if (finalGcd > 1 && sumScaledNum > 0) {
        fracAdditionLinesLaTeX.add(
          "\\text{Divide numerator and denominator by } \\gcd($sumScaledNum, $maxDen) = $finalGcd: \\quad \\mathbf{${totalFracPart.toLaTeX()}}",
        );
      }

      // 4. Decimal Addition (Progressive)
      final double totalDecimalVal = intPartSum + totalFracPart.toDouble;
      final String fracPartDecStr =
      _cleanDouble(totalFracPart.toDouble, maxDecimals: 6);
      final String totalDecimalStr =
      _cleanDouble(totalDecimalVal, maxDecimals: 6);

      final List<String> decAddLinesLaTeX = [
        "\\text{Fractional part in decimals} = ${fracDecTermsStr.join(' + ')} = \\mathbf{$fracPartDecStr}",
        "\\text{Combine Whole + Fractional parts} = $intPartSum + $fracPartDecStr = \\mathbf{${totalDecimalStr}_{10}}",
      ];

      // 5. Combined Exact Rational Result
      final _ExactFrac grandExact =
          _ExactFrac(intPartSum, 1) + totalFracPart;
      final String mixedResultLaTeX = grandExact.toMixedLaTeX();
      final String improperResultLaTeX = grandExact.toLaTeX();

      // Build Place-Value Table
      final int totalCols = nInt + 1 + nFrac;
      final String colSpec = List.filled(totalCols, 'c').join('|');
      final String placeTableLaTeX =
          "\\begin{array}{|l|$colSpec|} \\hline "
          "\\textbf{Power} & ${indexCells.join(' & ')} \\\\ \\hline "
          "\\textbf{Digit} & ${digitCells.join(' & ')} \\\\ \\hline "
          "\\textbf{Place Value} & ${powerCells.join(' & ')} \\\\ \\hline "
          "\\textbf{Term} & ${valueCells.join(' & ')} \\\\ \\hline "
          "\\end{array}";

      final List<String> workings = [
        "\\textbf{Problem: Convert } {${clean}}_{$base} \\textbf{ to Base 10}",
        if (usesLetters)
          "\\text{Letter Digit Key: } A=10,\\; B=11,\\; C=12,\\; D=13,\\; E=14,\\; F=15",
        "",
        "\\textbf{Step 1: Assign Positive Powers Left of the Point \\& Negative Powers Right of the Point}",
        placeTableLaTeX,
        "{${clean}}_{$base} = ${fullExpandedTerms.join(' + ')}",
        "",
        "\\textbf{Step 2: Evaluate the Whole-Number Part (Left of the Point)}",
        ...intTermEvalLaTeX,
        "\\text{Whole-Number Part} = ${intTermProducts.join(' + ')} = \\mathbf{$intPartSum}",
        "",
        "\\textbf{Step 3: Apply the Negative Exponent Law } \\left(b^{-k} = \\frac{1}{b^k}\\right) \\textbf{ to the Fractional Part}",
        ...fracNegExpLaTeX,
        "",
        "\\textbf{Step 4: Add Fractional Terms (Exact Fraction Form)}",
        ...fracAdditionLinesLaTeX,
        "\\text{Exact Mixed Number} = $intPartSum + ${totalFracPart.toLaTeX()} = \\mathbf{${mixedResultLaTeX}_{10}} \\quad \\left(\\text{Improper: } ${improperResultLaTeX}_{10}\\right)",
        "",
        "\\textbf{Step 5: Final Base 10 Answer in Decimal Form}",
        ...decAddLinesLaTeX,
      ];

      final List<BaseFractionToBase10Step> steps = [
        BaseFractionToBase10Step(
          title:
          "Step 1: Label Place-Value Powers Around the Base (Radix) Point",
          description:
          "• Digits to the LEFT of the point take non-negative powers of $base (\$${base}^0, ${base}^1, ${base}^2, \\dots\$).\n"
              "• Digits to the RIGHT of the point take NEGATIVE powers of $base (\$${base}^{-1}, ${base}^{-2}, ${base}^{-3}, \\dots\$).",
          mathLinesLaTeX: [
            placeTableLaTeX,
            "{${clean}}_{$base} = ${fullExpandedTerms.join(' + ')}",
          ],
        ),
        BaseFractionToBase10Step(
          title:
          "Step 2: Evaluate the Whole-Number Part (\$${intStr}_{$base}\$)",
          description: intTermEvalPlain.join('\n'),
          mathLinesLaTeX: [
            ...intTermEvalLaTeX,
            "\\text{Whole Part Sum} = ${intTermProducts.join(' + ')} = \\mathbf{$intPartSum}",
          ],
        ),
        BaseFractionToBase10Step(
          title:
          "Step 3: Convert Every Negative Power into a Fraction (\$b^{-k} = \\frac{1}{b^k}\$)",
          description:
          "• Rewrite each negative exponent as a positive-power fraction and find its decimal equivalent:\n"
              "${fracNegExpPlain.join('\n')}",
          mathLinesLaTeX: fracNegExpLaTeX,
        ),
        BaseFractionToBase10Step(
          title:
          "Step 4: Add the Fractional Part Using the Common Denominator (\$${base}^{$nFrac} = $maxDen\$)",
          description:
          "• Combine all fractional terms over the common denominator \$${base}^{$nFrac} = $maxDen\$, simplify to lowest terms, and attach the whole part ($intPartSum).",
          mathLinesLaTeX: [
            ...fracAdditionLinesLaTeX,
            "\\therefore \\; \\text{Exact Fraction Form} = \\mathbf{${mixedResultLaTeX}_{10}}",
          ],
        ),
        BaseFractionToBase10Step(
          title: "Step 5: Express the Final Base 10 Value as a Decimal",
          description:
          "• Add the decimal values of the fractional terms ($fracPartDecStr) to the whole-number part ($intPartSum) to obtain \$${totalDecimalStr}_{10}\$.",
          mathLinesLaTeX: decAddLinesLaTeX,
        ),
      ];

      return BaseFractionToBase10Result(
        finalAnswersLaTeX: {
          "Whole Part": "${intPartSum}_{10}",
          "Fractional Part":
          "${totalFracPart.toLaTeX()} \\; ($fracPartDecStr)",
          "Exact Fraction (Base 10)": "\\mathbf{${mixedResultLaTeX}_{10}}",
          "Decimal Form (Base 10)": "\\mathbf{${totalDecimalStr}_{10}}",
        },
        workingsLaTeX: workings,
        steps: steps,
        canvasData: BaseFractionCanvasData(
          headerLaTeX:
          "\\text{Base-$base Fraction Expansion: } {${clean}}_{$base} \\longrightarrow \\text{Base 10}",
          subHeaderLaTeX:
          "\\text{Left of point: } ${base}^0, ${base}^1, \\dots \\quad | \\quad \\text{Right of point: } ${base}^{-1} = \\frac{1}{$base}, \\; ${base}^{-2} = \\frac{1}{${base * base}}, \\dots",
          card1Title: "Whole Part",
          card1LaTeX: "${intPartSum}_{10}",
          card2Title: "Exact Fraction",
          card2LaTeX: "\\mathbf{${mixedResultLaTeX}_{10}}",
          card3Title: "Decimal Value",
          card3LaTeX: "\\mathbf{${totalDecimalStr}_{10}}",
          mainBoxLaTeX: placeTableLaTeX,
          bottomSummaryLaTeX:
          "\\therefore \\; {${clean}}_{$base} = \\mathbf{${mixedResultLaTeX}_{10}} = \\mathbf{${totalDecimalStr}_{10}}",
        ),
      );
    } catch (e) {
      return BaseFractionToBase10Result.error(
        message: e is FormatException
            ? e.message
            : 'Please check your fractional number and source base and try again.',
      );
    }
  }
}