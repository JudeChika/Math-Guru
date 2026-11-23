import 'dart:math' as math;
import 'number_base_equations_models.dart';

class _ParsedBaseTerm {
  final int sign; // +1 or -1
  final String rawDigits;
  final String baseToken; // e.g. 'x', 'n', '10', '5'

  const _ParsedBaseTerm({
    required this.sign,
    required this.rawDigits,
    required this.baseToken,
  });
}

class NumberBaseEquationsLogic {
  static const String _digits = '0123456789ABCDEF';

  // ===========================================================================
  // CURATED EXAMINATION & PRACTICE PRESETS (WAEC / NECO / JAMB Standards)
  // ===========================================================================
  static const List<NumberBaseEqPreset> examPresets = [
    NumberBaseEqPreset(
      chipLabel: "WAEC Quadratic Base: 132_x = 42_10",
      mode: 0,
      input1: "132_x = 42_10",
    ),
    NumberBaseEqPreset(
      chipLabel: "NECO Two-Base Equation: 124_n = 232_5",
      mode: 0,
      input1: "124_n = 232_5",
    ),
    NumberBaseEqPreset(
      chipLabel: "JAMB Addition Base Equation: 23_x + 14_x = 42_x",
      mode: 0,
      input1: "23_x + 14_x = 42_x",
    ),
    NumberBaseEqPreset(
      chipLabel: "Quadratic Base Practice: 203_x = 53_10",
      mode: 0,
      input1: "203_x = 53_10",
    ),
    NumberBaseEqPreset(
      chipLabel: "Unknown Digit (Base 5): 2x3_5 = 68_10",
      mode: 1,
      input1: "2x3",
      input2: "5",
      input3: "68",
      input4: "10",
    ),
    NumberBaseEqPreset(
      chipLabel: "Unknown Digit (Base 8): 3x4_8 = 236_10",
      mode: 1,
      input1: "3x4",
      input2: "8",
      input3: "236",
      input4: "10",
    ),
    NumberBaseEqPreset(
      chipLabel: "Unknown Digit (Base 2 -> Base 5): 1x01_2 = 23_5",
      mode: 1,
      input1: "1x01",
      input2: "2",
      input3: "23",
      input4: "5",
    ),
    NumberBaseEqPreset(
      chipLabel: "Unknown Number (Binary): x_2 + 1011_2 = 10100_2",
      mode: 2,
      input1: "1",
      input2: "1011",
      input3: "10100",
      input4: "2",
    ),
    NumberBaseEqPreset(
      chipLabel: "Linear Base 5 Equation: 3x_5 - 12_5 = 23_5",
      mode: 2,
      input1: "3",
      input2: "-12",
      input3: "23",
      input4: "5",
    ),
    NumberBaseEqPreset(
      chipLabel: "Simultaneous Base 5: x + y = 12_5, x - y = 2_5",
      mode: 3,
      input1: "1, 1, 12",
      input2: "1, -1, 2",
      input3: "5",
    ),
    NumberBaseEqPreset(
      chipLabel: "Simultaneous Base 2: x + y = 1010_2, x - y = 100_2",
      mode: 3,
      input1: "1, 1, 1010",
      input2: "1, -1, 100",
      input3: "2",
    ),
  ];

  static int _toBase10(String clean, int base) {
    int total = 0;
    for (int i = 0; i < clean.length; i++) {
      final int d = _digits.indexOf(clean[i]);
      if (d < 0 || d >= base) {
        throw FormatException(
          "Digit '${clean[i]}' is not valid in Base $base (digits must be less than $base).",
        );
      }
      total = total * base + d;
    }
    return total;
  }

  static String _fromBase10(int value, int base) {
    if (value == 0) return '0';
    final bool neg = value < 0;
    int cur = value.abs();
    final List<String> rem = [];
    while (cur > 0) {
      rem.add(_digits[cur % base]);
      cur ~/= base;
    }
    return '${neg ? '-' : ''}${rem.reversed.join()}';
  }

  static int _gcd(int a, int b) {
    a = a.abs();
    b = b.abs();
    while (b != 0) {
      final int t = b;
      b = a % b;
      a = t;
    }
    return a == 0 ? 1 : a;
  }

  static String _formatPolyLaTeX(int a, int b, int c, String v) {
    final List<String> parts = [];
    if (a != 0) {
      if (a == 1) {
        parts.add('${v}^2');
      } else if (a == -1) {
        parts.add('-${v}^2');
      } else {
        parts.add('$a${v}^2');
      }
    }
    if (b != 0) {
      final String sign = parts.isEmpty ? (b < 0 ? '-' : '') : (b < 0 ? ' - ' : ' + ');
      final int ab = b.abs();
      parts.add('$sign${ab == 1 ? '' : '$ab'}$v');
    }
    if (c != 0 || parts.isEmpty) {
      final String sign = parts.isEmpty ? (c < 0 ? '-' : '') : (c < 0 ? ' - ' : ' + ');
      parts.add('$sign${c.abs()}');
    }
    return parts.join();
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static NumberBaseEqResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String input3 = '',
    String input4 = '',
  }) {
    try {
      if (mode == 0) {
        return _solveUnknownBaseEquation(input1);
      } else if (mode == 1) {
        return _solveUnknownDigitEquation(input1, input2, input3, input4);
      } else if (mode == 2) {
        return _solveUnknownNumberInBase(input1, input2, input3, input4);
      } else {
        return _solveSimultaneousBaseEquations(input1, input2, input3);
      }
    } catch (e) {
      return NumberBaseEqResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your equation format and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: FIND AN UNKNOWN BASE (x or n) — LINEAR OR QUADRATIC
  // ===========================================================================
  static List<_ParsedBaseTerm> _parseSideTerms(String side) {
    final String normalized =
    side.replaceAll('−', '-').replaceAll(' ', '');
    if (normalized.isEmpty) {
      throw const FormatException('One side of the equation is empty.');
    }

    final RegExp termReg = RegExp(r'([+-]?)([0-9A-Fa-f]+)(?:_([0-9a-zA-Z]+))?');
    final List<_ParsedBaseTerm> terms = [];
    int pos = 0;

    for (final RegExpMatch m in termReg.allMatches(normalized)) {
      if (m.group(0)!.isEmpty) continue;
      if (m.start != pos) {
        throw FormatException(
          "Could not parse '${normalized.substring(pos, m.start)}'. Use format like 132_x = 42_10 or 23_x + 14_x = 42_x.",
        );
      }
      final int sign = m.group(1) == '-' ? -1 : 1;
      final String digits = m.group(2)!.toUpperCase();
      final String baseTok = (m.group(3) ?? '10').toLowerCase();
      terms.add(_ParsedBaseTerm(
        sign: sign,
        rawDigits: digits,
        baseToken: baseTok,
      ));
      pos = m.end;
    }

    if (pos != normalized.length || terms.isEmpty) {
      throw const FormatException(
        'Invalid equation syntax. Use underscore for bases, e.g. 132_x = 42_10 or 124_n = 232_5.',
      );
    }
    return terms;
  }

  static NumberBaseEqResult _solveUnknownBaseEquation(String rawEquation) {
    final String cleaned = rawEquation.trim().replaceAll('−', '-');
    if (!cleaned.contains('=')) {
      throw const FormatException(
        'Please include an equals sign "=" (e.g. 132_x = 42_10 or 23_x + 14_x = 42_x).',
      );
    }

    final List<String> sides = cleaned.split('=');
    if (sides.length != 2) {
      throw const FormatException('Please enter a single equation with one "=".');
    }

    final List<_ParsedBaseTerm> lhsTerms = _parseSideTerms(sides[0]);
    final List<_ParsedBaseTerm> rhsTerms = _parseSideTerms(sides[1]);

    // Identify the unknown base variable name (e.g. 'x' or 'n')
    String? unknownVar;
    int maxDigitInUnknownBase = 0;

    for (final _ParsedBaseTerm t in [...lhsTerms, ...rhsTerms]) {
      final int? numericBase = int.tryParse(t.baseToken);
      if (numericBase == null) {
        if (unknownVar != null && unknownVar != t.baseToken) {
          throw FormatException(
            "Found two different unknown bases ('$unknownVar' and '${t.baseToken}'). Please use one unknown base variable.",
          );
        }
        unknownVar = t.baseToken;
        if (t.rawDigits.length > 3) {
          throw const FormatException(
            'For quadratic/linear SS1 equations, unknown-base terms may have up to 3 digits (degree ≤ 2).',
          );
        }
        for (int i = 0; i < t.rawDigits.length; i++) {
          final int d = _digits.indexOf(t.rawDigits[i]);
          if (d > maxDigitInUnknownBase) maxDigitInUnknownBase = d;
        }
      } else {
        if (numericBase < 2 || numericBase > 16) {
          throw FormatException(
            'Known base $numericBase must be between 2 and 16.',
          );
        }
        _toBase10(t.rawDigits, numericBase); // Validates digits
      }
    }

    if (unknownVar == null) {
      throw const FormatException(
        'No unknown base variable detected. Write the unknown base after an underscore, e.g. 132_x = 42_10.',
      );
    }

    // Build polynomial coefficients: a*v^2 + b*v + c = 0 (LHS - RHS = 0)
    int a = 0;
    int b = 0;
    int c = 0;

    final List<String> expansionStepsLaTeX = [];
    final List<String> expansionPlain = [];

    String formatSideLaTeX(List<_ParsedBaseTerm> side) {
      final StringBuffer sb = StringBuffer();
      for (int i = 0; i < side.length; i++) {
        final _ParsedBaseTerm t = side[i];
        final String sgn = i == 0 ? (t.sign < 0 ? '-' : '') : (t.sign < 0 ? ' - ' : ' + ');
        sb.write('$sgn${t.rawDigits}_{${t.baseToken}}');
      }
      return sb.toString();
    }

    void processSide(List<_ParsedBaseTerm> side, int sideSign) {
      for (final _ParsedBaseTerm t in side) {
        final int effectiveSign = t.sign * sideSign;
        final int? numericBase = int.tryParse(t.baseToken);

        if (numericBase == null) {
          // Expand in powers of unknownVar
          final int len = t.rawDigits.length;
          final List<String> termExp = [];
          final List<String> termSimple = [];
          for (int i = 0; i < len; i++) {
            final int powIdx = len - 1 - i;
            final int d = _digits.indexOf(t.rawDigits[i]);
            termExp.add("($d \\times ${unknownVar}^{$powIdx})");
            if (powIdx == 2) {
              a += effectiveSign * d;
              if (d != 0) termSimple.add('${d == 1 ? '' : '$d'}${unknownVar}^2');
            } else if (powIdx == 1) {
              b += effectiveSign * d;
              if (d != 0) termSimple.add('${d == 1 ? '' : '$d'}$unknownVar');
            } else {
              c += effectiveSign * d;
              termSimple.add('$d');
            }
          }
          final String simplified =
          termSimple.isEmpty ? '0' : termSimple.join(' + ');
          expansionStepsLaTeX.add(
            "\\bullet \\; ${t.rawDigits}_{$unknownVar} = ${termExp.join(' + ')} = \\mathbf{$simplified}",
          );
          expansionPlain.add(
            "• Expand \$${t.rawDigits}_{$unknownVar} = $simplified\$",
          );
        } else {
          // Known base -> convert to Base 10
          final int val10 = _toBase10(t.rawDigits, numericBase);
          c += effectiveSign * val10;
          if (numericBase == 10) {
            expansionStepsLaTeX.add(
              "\\bullet \\; ${t.rawDigits}_{10} = \\mathbf{$val10} \\; (\\text{already in Base 10})",
            );
            expansionPlain.add(
              "• \$${t.rawDigits}_{10} = $val10\$ (already in Base 10)",
            );
          } else {
            final int len = t.rawDigits.length;
            final List<String> parts = [];
            for (int i = 0; i < len; i++) {
              final int p = len - 1 - i;
              final int d = _digits.indexOf(t.rawDigits[i]);
              parts.add("($d \\times ${numericBase}^{$p})");
            }
            expansionStepsLaTeX.add(
              "\\bullet \\; ${t.rawDigits}_{$numericBase} = ${parts.join(' + ')} = \\mathbf{${val10}_{10}}",
            );
            expansionPlain.add(
              "• Convert \$${t.rawDigits}_{$numericBase} = ${val10}_{10}\$",
            );
          }
        }
      }
    }

    processSide(lhsTerms, 1);
    processSide(rhsTerms, -1);

    // Ensure leading coefficient is positive
    if (a < 0 || (a == 0 && b < 0)) {
      a = -a;
      b = -b;
      c = -c;
    }

    final String eqDisplayLaTeX =
        "${formatSideLaTeX(lhsTerms)} = ${formatSideLaTeX(rhsTerms)}";
    final String standardEqLaTeX = "${_formatPolyLaTeX(a, b, c, unknownVar)} = 0";

    final List<String> solveLinesLaTeX = [];
    final List<String> solveBulletsPlain = [];
    final List<double> roots = [];

    if (a == 0 && b == 0) {
      throw const FormatException(
        'The unknown base cancels out completely! Please check your equation.',
      );
    } else if (a == 0) {
      // Linear equation: b*v + c = 0 => v = -c / b
      final double root = -c / b;
      roots.add(root);
      solveLinesLaTeX.addAll([
        "${_formatPolyLaTeX(0, b, c, unknownVar)} = 0",
        "$b$unknownVar = ${-c}",
        "$unknownVar = \\frac{${-c}}{$b} = \\mathbf{${root == root.roundToDouble() ? root.round() : root.toStringAsFixed(2)}}",
      ]);
      solveBulletsPlain.add(
        "• Solve the linear equation \$$b$unknownVar = ${-c}\$ by dividing both sides by $b: \$$unknownVar = \\frac{${-c}}{$b}\$.",
      );
    } else {
      // Quadratic equation: a*v^2 + b*v + c = 0
      final int g = _gcd(_gcd(a, b), c);
      int sa = a;
      int sb = b;
      int sc = c;
      if (g > 1) {
        sa ~/= g;
        sb ~/= g;
        sc ~/= g;
        solveLinesLaTeX.add(
          "\\text{Divide through by } $g: \\quad ${_formatPolyLaTeX(sa, sb, sc, unknownVar)} = 0",
        );
      }

      final int disc = sb * sb - 4 * sa * sc;
      solveLinesLaTeX.add(
        "\\text{Discriminant } \\Delta = b^2 - 4ac = ($sb)^2 - 4($sa)($sc) = ${sb * sb} - ${4 * sa * sc} = \\mathbf{$disc}",
      );

      if (disc < 0) {
        throw const FormatException(
          'This equation has no real solution for the base (discriminant < 0).',
        );
      }

      final double sqrtD = math.sqrt(disc);
      final int sqrtInt = sqrtD.round();
      final bool isPerfectSquare = sqrtInt * sqrtInt == disc;

      final double r1 = (-sb + sqrtD) / (2 * sa);
      final double r2 = (-sb - sqrtD) / (2 * sa);
      roots.add(r1);
      if ((r1 - r2).abs() > 1e-9) roots.add(r2);

      // Show Factorisation if roots are nice integers
      if (isPerfectSquare &&
          (r1 - r1.roundToDouble()).abs() < 1e-9 &&
          (r2 - r2.roundToDouble()).abs() < 1e-9 &&
          sa == 1) {
        final int ir1 = r1.round();
        final int ir2 = r2.round();
        final String f1 = ir1 >= 0 ? "($unknownVar - $ir1)" : "($unknownVar + ${ir1.abs()})";
        final String f2 = ir2 >= 0 ? "($unknownVar - $ir2)" : "($unknownVar + ${ir2.abs()})";
        solveLinesLaTeX.addAll([
          "\\text{Factorise the quadratic: } $f1$f2 = 0",
          "$f1 = 0 \\quad \\text{or} \\quad $f2 = 0",
          "$unknownVar = \\mathbf{$ir1} \\quad \\text{or} \\quad $unknownVar = \\mathbf{$ir2}",
        ]);
        solveBulletsPlain.add(
          "• Factorise \$${_formatPolyLaTeX(sa, sb, sc, unknownVar)} = 0\$ into \$$f1$f2 = 0\$, giving \$$unknownVar = $ir1\$ or \$$unknownVar = $ir2\$.",
        );
      } else {
        solveLinesLaTeX.addAll([
          "$unknownVar = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a} = \\frac{${-sb} \\pm \\sqrt{$disc}}{${2 * sa}}",
          "$unknownVar = \\frac{${-sb} + ${isPerfectSquare ? sqrtInt : sqrtD.toStringAsFixed(2)}}{${2 * sa}} = \\mathbf{${r1 == r1.roundToDouble() ? r1.round() : r1.toStringAsFixed(2)}} \\quad \\text{or} \\quad $unknownVar = \\frac{${-sb} - ${isPerfectSquare ? sqrtInt : sqrtD.toStringAsFixed(2)}}{${2 * sa}} = \\mathbf{${r2 == r2.roundToDouble() ? r2.round() : r2.toStringAsFixed(2)}}",
        ]);
        solveBulletsPlain.add(
          "• Apply the quadratic formula \$$unknownVar = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}\$ to find the candidate roots.",
        );
      }
    }

    // Strict Base Validity Check: Base must be a positive integer strictly > maxDigitInUnknownBase
    final List<int> validBases = [];
    final List<String> validityChecksLaTeX = [
      "\\text{Largest digit appearing in a Base-$unknownVar term is } d_{\\max} = \\mathbf{$maxDigitInUnknownBase}",
      "\\text{Validity Rule: Base } $unknownVar \\text{ must be a positive integer with } $unknownVar > $maxDigitInUnknownBase \\text{ (i.e., } $unknownVar \\ge ${maxDigitInUnknownBase + 1}\\text{)}.",
    ];
    final List<String> validityChecksPlain = [];

    for (final double r in roots) {
      final bool isInt = (r - r.roundToDouble()).abs() < 1e-9;
      final String rStr = isInt ? '${r.round()}' : r.toStringAsFixed(2);
      if (!isInt) {
        validityChecksLaTeX.add(
          "\\bullet \\; $unknownVar = $rStr \\; \\text{(Rejected: a number base must be a whole number)}",
        );
        validityChecksPlain.add("• Reject \$$unknownVar = $rStr\$ (not a whole number).");
      } else if (r.round() <= 1) {
        validityChecksLaTeX.add(
          "\\bullet \\; $unknownVar = ${r.round()} \\; \\text{(Rejected: a number base cannot be negative, 0, or 1)}",
        );
        validityChecksPlain.add(
            "• Reject \$$unknownVar = ${r.round()}\$ (a number base cannot be negative or less than 2).");
      } else if (r.round() <= maxDigitInUnknownBase) {
        validityChecksLaTeX.add(
          "\\bullet \\; $unknownVar = ${r.round()} \\; \\text{(Rejected: base must be strictly greater than digit $maxDigitInUnknownBase)}",
        );
        validityChecksPlain.add(
            "• Reject \$$unknownVar = ${r.round()}\$ (must be greater than the largest digit $maxDigitInUnknownBase).");
      } else {
        validBases.add(r.round());
        validityChecksLaTeX.add(
          "\\bullet \\; $unknownVar = \\mathbf{${r.round()}} \\; \\checkmark \\; (\\text{Valid: } ${r.round()} > $maxDigitInUnknownBase)",
        );
        validityChecksPlain.add(
            "• Accept \$$unknownVar = ${r.round()}\$ because it is a positive integer greater than $maxDigitInUnknownBase.");
      }
    }

    if (validBases.isEmpty) {
      throw FormatException(
        'No valid integer base greater than $maxDigitInUnknownBase satisfies this equation.',
      );
    }

    final int finalBase = validBases.first;
    final String summaryBoxLaTeX =
        "\\begin{array}{|c|c|} \\hline "
        "\\textbf{Original Equation} & $eqDisplayLaTeX \\\\ \\hline "
        "\\textbf{Standard Algebraic Form} & $standardEqLaTeX \\\\ \\hline "
        "\\textbf{Digit Constraint} & $unknownVar > $maxDigitInUnknownBase \\\\ \\hline "
        "\\textbf{Valid Base Solution} & \\mathbf{$unknownVar = $finalBase} \\\\ \\hline "
        "\\end{array}";

    final List<String> workings = [
      "\\textbf{Problem: Find the unknown base } $unknownVar \\textbf{ in } $eqDisplayLaTeX",
      "",
      "\\textbf{Step 1: Expand Every Term to Base 10}",
      ...expansionStepsLaTeX,
      "",
      "\\textbf{Step 2: Collect Like Terms into Standard Form}",
      standardEqLaTeX,
      "",
      "\\textbf{Step 3: Solve the Algebraic Equation for } $unknownVar",
      ...solveLinesLaTeX,
      "",
      "\\textbf{Step 4: Apply the Number Base Validity Rule}",
      ...validityChecksLaTeX,
      "\\therefore \\; \\mathbf{$unknownVar = $finalBase}",
    ];

    final List<NumberBaseEqStep> steps = [
      NumberBaseEqStep(
        title: "Step 1: Convert Every Term in the Equation to Base 10",
        description:
        "• Expand every Base-\$$unknownVar\$ number in powers of \$$unknownVar\$ and convert any known-base numbers to Base 10:\n"
            "${expansionPlain.join('\n')}",
        mathLinesLaTeX: expansionStepsLaTeX,
      ),
      NumberBaseEqStep(
        title: "Step 2: Equate Both Sides & Collect Like Terms",
        description:
        "• Move all terms to one side to obtain the standard equation \$$standardEqLaTeX\$.",
        mathLinesLaTeX: [standardEqLaTeX],
      ),
      NumberBaseEqStep(
        title: "Step 3: Solve for \$$unknownVar\$",
        description: solveBulletsPlain.join('\n'),
        mathLinesLaTeX: solveLinesLaTeX,
      ),
      NumberBaseEqStep(
        title: "Step 4: Reject Invalid Bases & State the Final Answer",
        description: validityChecksPlain.join('\n'),
        mathLinesLaTeX: [
          ...validityChecksLaTeX,
          "\\therefore \\; \\mathbf{$unknownVar = $finalBase}",
        ],
      ),
    ];

    return NumberBaseEqResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Equation": eqDisplayLaTeX,
        "Algebraic Form": standardEqLaTeX,
        "Unknown Base": "\\mathbf{$unknownVar = $finalBase}",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: NumberBaseEqCanvasData(
        headerLaTeX: "\\text{Unknown Base Equation: } $eqDisplayLaTeX",
        subHeaderLaTeX:
        "\\text{Expand to Base 10} \\implies $standardEqLaTeX \\implies \\mathbf{$unknownVar = $finalBase}",
        card1Title: "Equation Degree",
        card1LaTeX: a == 0 ? "\\text{Linear}" : "\\text{Quadratic}",
        card2Title: "Base Constraint",
        card2LaTeX: "$unknownVar > $maxDigitInUnknownBase",
        card3Title: "Final Base",
        card3LaTeX: "\\mathbf{$unknownVar = $finalBase}",
        mainBoxLaTeX: summaryBoxLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; \\text{The unknown base is } \\mathbf{$unknownVar = $finalBase}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: FIND AN UNKNOWN DIGIT (x) INSIDE A NUMBER IN BASE b
  // ===========================================================================
  static NumberBaseEqResult _solveUnknownDigitEquation(
      String lhsPatternRaw,
      String lhsBaseRaw,
      String rhsNumRaw,
      String rhsBaseRaw,
      ) {
    final String pattern = lhsPatternRaw.trim().toUpperCase().replaceAll(' ', '');
    final int? lhsBase = int.tryParse(lhsBaseRaw.trim());
    final int? rhsBase = int.tryParse(rhsBaseRaw.trim());
    final String rhsClean = rhsNumRaw.trim().toUpperCase().replaceAll(' ', '');

    if (pattern.isEmpty || rhsClean.isEmpty) {
      throw const FormatException(
        'Please enter the number containing the unknown digit (e.g. 2x3) and the right-hand value (e.g. 68).',
      );
    }
    if (lhsBase == null || lhsBase < 2 || lhsBase > 16) {
      throw const FormatException('LHS base must be between 2 and 16.');
    }
    if (rhsBase == null || rhsBase < 2 || rhsBase > 16) {
      throw const FormatException('RHS base must be between 2 and 16.');
    }

    // Find unknown digit letter (not a valid digit in lhsBase, e.g. X, Y, P, K)
    String? varChar;
    int coeffX = 0;
    int knownSum = 0;
    final List<String> lhsExpTerms = [];
    final List<String> lhsEvalTerms = [];

    for (int i = 0; i < pattern.length; i++) {
      final int power = pattern.length - 1 - i;
      final int powVal = math.pow(lhsBase, power).toInt();
      final String ch = pattern[i];
      final int idx = _digits.indexOf(ch);

      if (idx != -1 && idx < lhsBase) {
        knownSum += idx * powVal;
        lhsExpTerms.add("($idx \\times ${lhsBase}^{$power})");
        lhsEvalTerms.add("${idx * powVal}");
      } else if (RegExp(r'^[A-Z]$').hasMatch(ch)) {
        final String lowerVar = ch.toLowerCase();
        if (varChar != null && varChar != lowerVar) {
          throw const FormatException(
            'Please use only one unknown digit letter (e.g. x).',
          );
        }
        varChar = lowerVar;
        coeffX += powVal;
        lhsExpTerms.add("($lowerVar \\times ${lhsBase}^{$power})");
        lhsEvalTerms.add("${powVal == 1 ? '' : '$powVal'}$lowerVar");
      } else {
        throw FormatException(
          "Character '$ch' is invalid for Base $lhsBase.",
        );
      }
    }

    if (varChar == null || coeffX == 0) {
      throw const FormatException(
        'Please include an unknown digit letter such as "x" inside the LHS number (e.g. 2x3).',
      );
    }

    final int rhsB10 = _toBase10(rhsClean, rhsBase);
    final int rem = rhsB10 - knownSum;

    if (rem % coeffX != 0) {
      throw FormatException(
        'Solving gives $varChar = $rem/$coeffX, which is not a whole-number digit.',
      );
    }

    final int solvedDigit = rem ~/ coeffX;
    if (solvedDigit < 0 || solvedDigit >= lhsBase) {
      throw FormatException(
        'Solved value $varChar = $solvedDigit is outside the valid digit range (0 to ${lhsBase - 1}) for Base $lhsBase!',
      );
    }

    final String lhsPretty = pattern.replaceAll(varChar.toUpperCase(), varChar);
    final String solvedNum =
    pattern.replaceAll(varChar.toUpperCase(), _digits[solvedDigit]);

    final String summaryBoxLaTeX =
        "\\begin{array}{|c|c|} \\hline "
        "\\textbf{Given Equation} & {${lhsPretty}}_{$lhsBase} = ${rhsClean}_{$rhsBase} \\\\ \\hline "
        "\\textbf{Expanded Base 10} & ${coeffX}$varChar + $knownSum = $rhsB10 \\\\ \\hline "
        "\\textbf{Solved Digit} & \\mathbf{$varChar = $solvedDigit} \\; (0 \\le $solvedDigit < $lhsBase) \\\\ \\hline "
        "\\textbf{Completed Number} & \\mathbf{${solvedNum}_{$lhsBase} = ${rhsB10}_{10}} \\\\ \\hline "
        "\\end{array}";

    final List<String> workings = [
      "\\textbf{Problem: Find the unknown digit } $varChar \\textbf{ in } {${lhsPretty}}_{$lhsBase} = ${rhsClean}_{$rhsBase}",
      "",
      "\\textbf{Step 1: Expand the Left-Hand Side in Powers of $lhsBase}",
      "{${lhsPretty}}_{$lhsBase} = ${lhsExpTerms.join(' + ')}",
      "= ${lhsEvalTerms.join(' + ')} = ${coeffX}$varChar + $knownSum",
      "",
      "\\textbf{Step 2: Convert the Right-Hand Side to Base 10}",
      "${rhsClean}_{$rhsBase} = \\mathbf{${rhsB10}_{10}}",
      "",
      "\\textbf{Step 3: Equate Both Sides \\& Solve for } $varChar",
      "${coeffX}$varChar + $knownSum = $rhsB10",
      "${coeffX}$varChar = $rhsB10 - $knownSum = $rem",
      "$varChar = \\frac{$rem}{$coeffX} = \\mathbf{$solvedDigit}",
      "",
      "\\textbf{Step 4: Digit Validity Check}",
      "\\text{Since } 0 \\le $solvedDigit < $lhsBase, \\; \\mathbf{$varChar = $solvedDigit} \\text{ is a valid digit in Base $lhsBase } \\checkmark",
    ];

    final List<NumberBaseEqStep> steps = [
      NumberBaseEqStep(
        title: "Step 1: Expand \${${lhsPretty}}_{$lhsBase}\$ in Base 10",
        description:
        "• Multiply every digit (including the unknown digit \$$varChar\$) by its place-value power of $lhsBase.",
        mathLinesLaTeX: [
          "{${lhsPretty}}_{$lhsBase} = ${lhsExpTerms.join(' + ')}",
          "= ${coeffX}$varChar + $knownSum",
        ],
      ),
      NumberBaseEqStep(
        title: "Step 2: Convert \$${rhsClean}_{$rhsBase}\$ to Base 10 & Equate",
        description:
        "• Convert the right-hand side to Base 10 (\$${rhsB10}_{10}\$) and equate it to \$${coeffX}$varChar + $knownSum\$.",
        mathLinesLaTeX: [
          "${coeffX}$varChar + $knownSum = $rhsB10",
          "${coeffX}$varChar = $rhsB10 - $knownSum = $rem",
        ],
      ),
      NumberBaseEqStep(
        title: "Step 3: Divide by $coeffX & Verify Digit Range (\$0 \\le $varChar < $lhsBase\$)",
        description:
        "• Divide both sides by $coeffX to get \$$varChar = \\frac{$rem}{$coeffX} = $solvedDigit\$.\n"
            "• Because \$0 \\le $solvedDigit < $lhsBase\$, the digit is valid in Base $lhsBase.",
        mathLinesLaTeX: [
          "$varChar = \\frac{$rem}{$coeffX} = \\mathbf{$solvedDigit}",
          "\\text{Check: } ${solvedNum}_{$lhsBase} = ${rhsB10}_{10} \\quad \\checkmark",
        ],
      ),
    ];

    return NumberBaseEqResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Equation": "{${lhsPretty}}_{$lhsBase} = ${rhsClean}_{$rhsBase}",
        "Unknown Digit": "\\mathbf{$varChar = $solvedDigit}",
        "Completed Number": "\\mathbf{${solvedNum}_{$lhsBase}}",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: NumberBaseEqCanvasData(
        headerLaTeX:
        "\\text{Unknown Digit Solver: } {${lhsPretty}}_{$lhsBase} = ${rhsClean}_{$rhsBase}",
        subHeaderLaTeX:
        "${coeffX}$varChar + $knownSum = $rhsB10 \\implies $varChar = \\frac{$rem}{$coeffX} = \\mathbf{$solvedDigit}",
        card1Title: "Base",
        card1LaTeX: "\\text{Base } $lhsBase",
        card2Title: "Valid Digit Range",
        card2LaTeX: "0 \\le $varChar \\le ${lhsBase - 1}",
        card3Title: "Unknown Digit",
        card3LaTeX: "\\mathbf{$varChar = $solvedDigit}",
        mainBoxLaTeX: summaryBoxLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; \\mathbf{$varChar = $solvedDigit} \\quad (${solvedNum}_{$lhsBase} = ${rhsB10}_{10})",
      ),
    );
  }

  // ===========================================================================
  // MODE 2: FIND UNKNOWN NUMBER IN A GIVEN BASE (a * x_b + c_b = d_b)
  // ===========================================================================
  static NumberBaseEqResult _solveUnknownNumberInBase(
      String coeffARaw,
      String constCRaw,
      String rhsDRaw,
      String baseRaw,
      ) {
    final int? base = int.tryParse(baseRaw.trim());
    if (base == null || base < 2 || base > 16) {
      throw const FormatException('Please enter a valid base between 2 and 16.');
    }

    final int? coeffA = int.tryParse(coeffARaw.trim().isEmpty ? '1' : coeffARaw.trim());
    if (coeffA == null || coeffA == 0) {
      throw const FormatException('Coefficient of x must be a non-zero integer.');
    }

    String cleanC = constCRaw.trim().toUpperCase().replaceAll('−', '-');
    final bool negC = cleanC.startsWith('-');
    if (negC || cleanC.startsWith('+')) cleanC = cleanC.substring(1).trim();
    final int cB10 = cleanC.isEmpty ? 0 : (negC ? -1 : 1) * _toBase10(cleanC, base);

    final String cleanD = rhsDRaw.trim().toUpperCase();
    if (cleanD.isEmpty) {
      throw const FormatException('Please enter the right-hand side number.');
    }
    final int dB10 = _toBase10(cleanD, base);

    final int rhsAfterMove = dB10 - cB10;
    if (rhsAfterMove % coeffA != 0) {
      throw FormatException(
        'Solving in Base 10 gives x = $rhsAfterMove/$coeffA, which is not a whole number.',
      );
    }

    final int xB10 = rhsAfterMove ~/ coeffA;
    final String xBaseB = _fromBase10(xB10, base);

    final String aPrefix = coeffA == 1 ? '' : '$coeffA';
    final String cPartLaTeX = cleanC.isEmpty
        ? ''
        : (negC ? " - ${cleanC}_{$base}" : " + ${cleanC}_{$base}");
    final String eqLaTeX = "${aPrefix}x_{$base}$cPartLaTeX = ${cleanD}_{$base}";

    final String summaryBoxLaTeX =
        "\\begin{array}{|c|c|} \\hline "
        "\\textbf{Original Equation} & $eqLaTeX \\\\ \\hline "
        "\\textbf{Base 10 Equation} & ${aPrefix}x ${cB10 < 0 ? '- ${cB10.abs()}' : (cB10 > 0 ? '+ $cB10' : '')} = $dB10 \\\\ \\hline "
        "\\textbf{Solution (Base 10)} & x = ${xB10}_{10} \\\\ \\hline "
        "\\textbf{Solution (Base $base)} & \\mathbf{x = ${xBaseB}_{$base}} \\\\ \\hline "
        "\\end{array}";

    final List<String> workings = [
      "\\textbf{Problem: Solve for } x \\textbf{ in Base $base: } $eqLaTeX",
      "",
      "\\textbf{Step 1: Convert Known Base-$base Terms to Base 10}",
      if (cleanC.isNotEmpty) "\\bullet \\; ${cleanC}_{$base} = ${cB10.abs()}_{10}",
      "\\bullet \\; ${cleanD}_{$base} = ${dB10}_{10}",
      "",
      "\\textbf{Step 2: Solve the Linear Equation in Base 10}",
      "${aPrefix}x ${cB10 < 0 ? '- ${cB10.abs()}' : (cB10 > 0 ? '+ $cB10' : '')} = $dB10",
      "${aPrefix}x = $dB10 ${cB10 < 0 ? '+ ${cB10.abs()}' : (cB10 > 0 ? '- $cB10' : '')} = $rhsAfterMove",
      if (coeffA != 1) "x = \\frac{$rhsAfterMove}{$coeffA} = \\mathbf{${xB10}_{10}}",
      "",
      "\\textbf{Step 3: Convert } ${xB10}_{10} \\textbf{ Back to Base $base}",
      "\\therefore \\; x = \\mathbf{${xBaseB}_{$base}}",
    ];

    final List<NumberBaseEqStep> steps = [
      NumberBaseEqStep(
        title: "Step 1: Convert Known Base-$base Numbers to Base 10",
        description:
        "• Convert every known constant in Base $base to Base 10 so we can solve cleanly using standard algebra.",
        mathLinesLaTeX: [
          if (cleanC.isNotEmpty) "${cleanC}_{$base} = ${cB10.abs()}_{10}",
          "${cleanD}_{$base} = ${dB10}_{10}",
        ],
      ),
      NumberBaseEqStep(
        title: "Step 2: Isolate \$x\$ in Base 10",
        description:
        "• Collect constants on the right-hand side and divide by $coeffA to get \$x = ${xB10}_{10}\$.",
        mathLinesLaTeX: [
          "${aPrefix}x = $rhsAfterMove",
          "x = \\frac{$rhsAfterMove}{$coeffA} = \\mathbf{${xB10}_{10}}",
        ],
      ),
      NumberBaseEqStep(
        title: "Step 3: Convert \$${xB10}_{10}\$ Back to Base $base",
        description:
        "• Repeatedly divide $xB10 by $base to express the final answer in Base $base: \$x = ${xBaseB}_{$base}\$.",
        mathLinesLaTeX: [
          "${xB10}_{10} = \\mathbf{${xBaseB}_{$base}}",
        ],
      ),
    ];

    return NumberBaseEqResult(
      mode: 2,
      finalAnswersLaTeX: {
        "Equation": eqLaTeX,
        "Base 10 Value": "${xB10}_{10}",
        "Answer in Base $base": "\\mathbf{x = ${xBaseB}_{$base}}",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: NumberBaseEqCanvasData(
        headerLaTeX: "\\text{Linear Base-$base Equation: } $eqLaTeX",
        subHeaderLaTeX:
        "\\text{Solve in Base 10 } (x = ${xB10}_{10}) \\longrightarrow \\text{Convert to Base $base } (\\mathbf{${xBaseB}_{$base}})",
        card1Title: "Number Base",
        card1LaTeX: "\\text{Base } $base",
        card2Title: "Base 10 Root",
        card2LaTeX: "${xB10}_{10}",
        card3Title: "Base $base Answer",
        card3LaTeX: "\\mathbf{${xBaseB}_{$base}}",
        mainBoxLaTeX: summaryBoxLaTeX,
        bottomSummaryLaTeX: "\\therefore \\; \\mathbf{x = ${xBaseB}_{$base}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 3: SIMULTANEOUS NUMBER BASE EQUATIONS (a1*x + b1*y = c1_b, a2*x + b2*y = c2_b)
  // ===========================================================================
  static NumberBaseEqResult _solveSimultaneousBaseEquations(
      String eq1Raw,
      String eq2Raw,
      String baseRaw,
      ) {
    final int? base = int.tryParse(baseRaw.trim());
    if (base == null || base < 2 || base > 16) {
      throw const FormatException('Please enter a valid base between 2 and 16.');
    }

    final List<String> p1 = eq1Raw.split(',').map((s) => s.trim()).toList();
    final List<String> p2 = eq2Raw.split(',').map((s) => s.trim()).toList();
    if (p1.length != 3 || p2.length != 3) {
      throw const FormatException(
        'Enter each equation as 3 comma-separated values: a, b, c (e.g. 1, 1, 12 for x + y = 12_5).',
      );
    }

    final int a1 = int.parse(p1[0]);
    final int b1 = int.parse(p1[1]);
    final int c1B10 = _toBase10(p1[2].toUpperCase(), base);

    final int a2 = int.parse(p2[0]);
    final int b2 = int.parse(p2[1]);
    final int c2B10 = _toBase10(p2[2].toUpperCase(), base);

    final int det = a1 * b2 - a2 * b1;
    if (det == 0) {
      throw const FormatException(
        'The two equations are parallel or identical (determinant = 0) and have no unique solution.',
      );
    }

    final int numX = c1B10 * b2 - c2B10 * b1;
    final int numY = a1 * c2B10 - a2 * c1B10;

    if (numX % det != 0 || numY % det != 0) {
      throw const FormatException(
        'The solution does not yield whole numbers for x and y in this base.',
      );
    }

    final int x10 = numX ~/ det;
    final int y10 = numY ~/ det;
    final String xBaseB = _fromBase10(x10, base);
    final String yBaseB = _fromBase10(y10, base);

    String fmtEq(int a, int b, String cStr) {
      final String ax = a == 1 ? 'x' : (a == -1 ? '-x' : '${a}x');
      final String by = b >= 0
          ? '+ ${b == 1 ? '' : '$b'}y'
          : '- ${b.abs() == 1 ? '' : '${b.abs()}'}y';
      return '$ax $by = $cStr';
    }

    final String eq1BaseLaTeX = fmtEq(a1, b1, '${p1[2].toUpperCase()}_{$base}');
    final String eq2BaseLaTeX = fmtEq(a2, b2, '${p2[2].toUpperCase()}_{$base}');
    final String eq1B10LaTeX = fmtEq(a1, b1, '$c1B10');
    final String eq2B10LaTeX = fmtEq(a2, b2, '$c2B10');

    final String summaryBoxLaTeX =
        "\\begin{array}{|c|c|} \\hline "
        "\\textbf{Equation (1)} & $eq1BaseLaTeX \\iff $eq1B10LaTeX \\\\ \\hline "
        "\\textbf{Equation (2)} & $eq2BaseLaTeX \\iff $eq2B10LaTeX \\\\ \\hline "
        "\\textbf{Solution (Base 10)} & x = ${x10}_{10}, \\quad y = ${y10}_{10} \\\\ \\hline "
        "\\textbf{Solution (Base $base)} & \\mathbf{x = ${xBaseB}_{$base}}, \\quad \\mathbf{y = ${yBaseB}_{$base}} \\\\ \\hline "
        "\\end{array}";

    final List<String> workings = [
      "\\textbf{Problem: Solve Simultaneously in Base $base}",
      "(1) \\; $eq1BaseLaTeX",
      "(2) \\; $eq2BaseLaTeX",
      "",
      "\\textbf{Step 1: Convert Right-Hand Constants to Base 10}",
      "${p1[2].toUpperCase()}_{$base} = ${c1B10}_{10}, \\quad ${p2[2].toUpperCase()}_{$base} = ${c2B10}_{10}",
      "(1) \\; $eq1B10LaTeX",
      "(2) \\; $eq2B10LaTeX",
      "",
      "\\textbf{Step 2: Eliminate \\& Solve for } x \\text{ and } y \\text{ in Base 10}",
      "\\text{Determinant } D = ($a1)($b2) - ($a2)($b1) = $det",
      "x = \\frac{($c1B10)($b2) - ($c2B10)($b1)}{$det} = \\frac{$numX}{$det} = \\mathbf{${x10}_{10}}",
      "y = \\frac{($a1)($c2B10) - ($a2)($c1B10)}{$det} = \\frac{$numY}{$det} = \\mathbf{${y10}_{10}}",
      "",
      "\\textbf{Step 3: Convert Both Solutions Back to Base $base}",
      "x = ${x10}_{10} = \\mathbf{${xBaseB}_{$base}}, \\quad y = ${y10}_{10} = \\mathbf{${yBaseB}_{$base}}",
    ];

    final List<NumberBaseEqStep> steps = [
      NumberBaseEqStep(
        title: "Step 1: Convert Both Equations to Base 10",
        description:
        "• Convert \$${p1[2].toUpperCase()}_{$base} = ${c1B10}_{10}\$ and \$${p2[2].toUpperCase()}_{$base} = ${c2B10}_{10}\$.",
        mathLinesLaTeX: [
          "(1) \\; $eq1B10LaTeX",
          "(2) \\; $eq2B10LaTeX",
        ],
      ),
      NumberBaseEqStep(
        title: "Step 2: Solve Simultaneously in Base 10",
        description:
        "• Solve the simultaneous system to obtain \$x = ${x10}_{10}\$ and \$y = ${y10}_{10}\$.",
        mathLinesLaTeX: [
          "x = \\frac{$numX}{$det} = \\mathbf{${x10}_{10}}",
          "y = \\frac{$numY}{$det} = \\mathbf{${y10}_{10}}",
        ],
      ),
      NumberBaseEqStep(
        title: "Step 3: Convert Both Answers Back to Base $base",
        description:
        "• Convert \$${x10}_{10}\$ and \$${y10}_{10}\$ into Base $base using repeated division by $base.",
        mathLinesLaTeX: [
          "\\therefore \\; x = \\mathbf{${xBaseB}_{$base}}, \\quad y = \\mathbf{${yBaseB}_{$base}}",
        ],
      ),
    ];

    return NumberBaseEqResult(
      mode: 3,
      finalAnswersLaTeX: {
        "x (Base $base)": "\\mathbf{${xBaseB}_{$base}} \\; (${x10}_{10})",
        "y (Base $base)": "\\mathbf{${yBaseB}_{$base}} \\; (${y10}_{10})",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: NumberBaseEqCanvasData(
        headerLaTeX: "\\text{Simultaneous Equations in Base $base}",
        subHeaderLaTeX: "$eq1BaseLaTeX \\quad \\text{and} \\quad $eq2BaseLaTeX",
        card1Title: "Base",
        card1LaTeX: "\\text{Base } $base",
        card2Title: "Value of x",
        card2LaTeX: "\\mathbf{${xBaseB}_{$base}}",
        card3Title: "Value of y",
        card3LaTeX: "\\mathbf{${yBaseB}_{$base}}",
        mainBoxLaTeX: summaryBoxLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; x = \\mathbf{${xBaseB}_{$base}}, \\quad y = \\mathbf{${yBaseB}_{$base}}",
      ),
    );
  }
}