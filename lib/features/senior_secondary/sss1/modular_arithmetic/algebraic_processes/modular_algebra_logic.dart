import 'dart:math' as math;
import 'modular_algebra_models.dart';

class ModularAlgebraLogic {
  // ===========================================================================
  // CURATED PRACTICE & EXAMINATION PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<ModularAlgebraPreset> examPresets = [
    ModularAlgebraPreset(
      chipLabel: "Sum (mod 6): 8 + 13 (mod 6)",
      mode: 0,
      input1: "8 + 13",
      modulus: "6",
    ),
    ModularAlgebraPreset(
      chipLabel: "3-Term Sum (mod 15): 12 + 24 + 32 (mod 15)",
      mode: 0,
      input1: "12 + 24 + 32",
      modulus: "15",
    ),
    ModularAlgebraPreset(
      chipLabel: "Algebraic Sum (mod 7): (3x + 6) + (6x + 2) (mod 7)",
      mode: 0,
      input1: "(3x + 6) + (6x + 2)",
      modulus: "7",
    ),
    ModularAlgebraPreset(
      chipLabel: "Negative Difference (mod 9): 18 − 21 (mod 9)",
      mode: 0,
      input1: "18 - 21",
      modulus: "9",
    ),
    ModularAlgebraPreset(
      chipLabel: "Negative Subtraction (mod 5): −8 − 11 (mod 5)",
      mode: 0,
      input1: "-8 - 11",
      modulus: "5",
    ),
    ModularAlgebraPreset(
      chipLabel: "Product (mod 8): 12 × 5 (mod 8)",
      mode: 1,
      input1: "12 * 5",
      modulus: "8",
    ),
    ModularAlgebraPreset(
      chipLabel: "3-Factor Product (mod 7): 3 × 3 × 5 (mod 7)",
      mode: 1,
      input1: "3 * 3 * 5",
      modulus: "7",
    ),
    ModularAlgebraPreset(
      chipLabel: "Algebraic Product (mod 8): 3(7x + 6) (mod 8)",
      mode: 1,
      input1: "3(7x + 6)",
      modulus: "8",
    ),
    ModularAlgebraPreset(
      chipLabel: "Binomial Product (mod 5): (2x − 1)(x + 3) (mod 5)",
      mode: 1,
      input1: "(2x - 1)(x + 3)",
      modulus: "5",
    ),
    ModularAlgebraPreset(
      chipLabel: "Modular Division (Both Methods): 6 ÷ 7 (mod 9)",
      mode: 2,
      input1: "6",
      input2: "7",
      modulus: "9",
    ),
    ModularAlgebraPreset(
      chipLabel: "Powers Division (mod 5): 2^3 ÷ 3^2 (mod 5)",
      mode: 2,
      input1: "2^3",
      input2: "3^2",
      modulus: "5",
    ),
    ModularAlgebraPreset(
      chipLabel: "No-Solution Division: 5 ÷ 2 (mod 6)",
      mode: 2,
      input1: "5",
      input2: "2",
      modulus: "6",
    ),
    ModularAlgebraPreset(
      chipLabel: "Addition Table: Modulo 5 (+)",
      mode: 3,
      input1: "+",
      modulus: "5",
    ),
    ModularAlgebraPreset(
      chipLabel: "Subtraction Table: Modulo 6 (−)",
      mode: 3,
      input1: "-",
      modulus: "6",
    ),
    ModularAlgebraPreset(
      chipLabel: "Multiplication Table: Modulo 6 (×)",
      mode: 3,
      input1: "*",
      modulus: "6",
    ),
    ModularAlgebraPreset(
      chipLabel: "Division Table: Modulo 3 (÷)",
      mode: 3,
      input1: "/",
      modulus: "3",
    ),
  ];

  // ===========================================================================
  // MATH HELPERS
  // ===========================================================================
  static int _modPos(int x, int m) => ((x % m) + m) % m;

  static int _floorDiv(int x, int m) => (x - _modPos(x, m)) ~/ m;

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

  /// Evaluates simple integer/power/product expressions like "2^3", "3*2", "18".
  static ({int value, String evalStepsLaTeX, bool hadExpr}) _evalSimpleIntExpr(
      String raw) {
    final String clean = raw
        .trim()
        .replaceAll('×', '*')
        .replaceAll('−', '-')
        .replaceAll(' ', '');
    if (clean.isEmpty) {
      throw const FormatException('Empty numeric expression.');
    }

    // Power form a^b
    final RegExp powReg = RegExp(r'^([+-]?\d+)\^(\d+)$');
    final Match? pm = powReg.firstMatch(clean);
    if (pm != null) {
      final int base = int.parse(pm.group(1)!);
      final int exp = int.parse(pm.group(2)!);
      if (exp > 12) {
        throw const FormatException('Exponent is too large (max 12).');
      }
      final int val = math.pow(base, exp).toInt();
      final String multExpand =
      exp <= 5 && exp > 1 ? ' = ${List.filled(exp, '$base').join(' \\times ')}' : '';
      return (
      value: val,
      evalStepsLaTeX: '${base}^{$exp}$multExpand = \\mathbf{$val}',
      hadExpr: true,
      );
    }

    // Simple product a*b
    if (clean.contains('*')) {
      final List<String> parts = clean.split('*');
      int prod = 1;
      for (final p in parts) {
        final int? v = int.tryParse(p);
        if (v == null) throw FormatException("Cannot parse '$raw'.");
        prod *= v;
      }
      return (
      value: prod,
      evalStepsLaTeX: '${parts.join(' \\times ')} = \\mathbf{$prod}',
      hadExpr: true,
      );
    }

    final int? v = int.tryParse(clean);
    if (v == null) {
      throw FormatException("Could not parse '$raw' as an integer or power.");
    }
    return (value: v, evalStepsLaTeX: '$v', hadExpr: false);
  }

  static String _formatLinearPoly(int a, int b, String v) {
    final List<String> parts = [];
    if (a != 0) {
      parts.add(a == 1 ? v : (a == -1 ? '-$v' : '$a$v'));
    }
    if (b != 0 || parts.isEmpty) {
      if (parts.isEmpty) {
        parts.add('$b');
      } else {
        parts.add(b > 0 ? ' + $b' : ' - ${b.abs()}');
      }
    }
    return parts.join();
  }

  static String _formatQuadPoly(int a, int b, int c, String v) {
    final List<String> parts = [];
    if (a != 0) {
      parts.add(a == 1 ? '${v}^2' : (a == -1 ? '-${v}^2' : '$a${v}^2'));
    }
    if (b != 0) {
      final String sgn =
      parts.isEmpty ? (b < 0 ? '-' : '') : (b < 0 ? ' - ' : ' + ');
      final int ab = b.abs();
      parts.add('$sgn${ab == 1 ? '' : '$ab'}$v');
    }
    if (c != 0 || parts.isEmpty) {
      final String sgn =
      parts.isEmpty ? (c < 0 ? '-' : '') : (c < 0 ? ' - ' : ' + ');
      parts.add('$sgn${c.abs()}');
    }
    return parts.join();
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static ModularAlgebraResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    required String modulusStr,
  }) {
    try {
      final int? m = int.tryParse(modulusStr.trim());
      if (m == null || m < 2 || m > 50) {
        throw const FormatException(
          'Please enter a valid modulus m between 2 and 50 (e.g. 5, 6, 7, 9, or 12).',
        );
      }

      if (mode == 0) {
        return _solveAddSub(input1, m);
      } else if (mode == 1) {
        return _solveMultiplication(input1, m);
      } else if (mode == 2) {
        return _solveDivision(input1, input2, m);
      } else {
        return _solveOperationTable(input1, m);
      }
    } catch (e) {
      return ModularAlgebraResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your expression and modulus and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: MODULAR ADDITION & SUBTRACTION (NUMERIC & ALGEBRAIC)
  // ===========================================================================
  static ModularAlgebraResult _solveAddSub(String rawExpr, int m) {
    final String cleaned = rawExpr.trim().replaceAll('−', '-');
    if (cleaned.isEmpty) {
      throw const FormatException(
        'Please enter an addition or subtraction expression (e.g. 8 + 13, 18 - 21, or (3x + 6) + (6x + 2)).',
      );
    }

    // Check if algebraic (contains a variable letter like x)
    final Match? varMatch = RegExp(r'[a-zA-Z]').firstMatch(cleaned);
    if (varMatch != null) {
      return _solveAlgebraicAddSub(cleaned, varMatch.group(0)!.toLowerCase(), m);
    }

    // Numeric expression: parse signed integers
    final String noSpace = cleaned.replaceAll(' ', '');
    final RegExp tokReg = RegExp(r'([+-]?)(\d+)');
    final List<({int sign, int val})> terms = [];
    int pos = 0;
    for (final RegExpMatch match in tokReg.allMatches(noSpace)) {
      if (match.group(0)!.isEmpty) continue;
      if (match.start != pos) {
        throw FormatException(
          "Unexpected symbol near '${noSpace.substring(pos)}'. Use integers with + or -.",
        );
      }
      terms.add((
      sign: match.group(1) == '-' ? -1 : 1,
      val: int.parse(match.group(2)!),
      ));
      pos = match.end;
    }

    if (terms.length < 2 || pos != noSpace.length) {
      throw const FormatException(
        'Enter at least two integers separated by + or − (e.g. 8 + 13 or 18 - 21).',
      );
    }

    final StringBuffer exprSb = StringBuffer();
    for (int i = 0; i < terms.length; i++) {
      final String sgn = i == 0
          ? (terms[i].sign < 0 ? '-' : '')
          : (terms[i].sign < 0 ? ' - ' : ' + ');
      exprSb.write('$sgn${terms[i].val}');
    }
    final String exprLaTeX = exprSb.toString();

    // Progressive step-by-step evaluation
    int running = terms[0].sign * terms[0].val;
    final List<String> evalLines = [];
    for (int i = 1; i < terms.length; i++) {
      final int prev = running;
      final int delta = terms[i].sign * terms[i].val;
      running += delta;
      evalLines.add(
        "\\bullet \\; $prev ${delta >= 0 ? '+ $delta' : '- ${delta.abs()}'} = \\mathbf{$running}",
      );
    }

    final int rem = _modPos(running, m);
    final int q = _floorDiv(running, m);

    final List<String> reduceLines = [];
    final List<String> reducePlain = [];
    if (running < 0) {
      // Explicitly show adding multiples of m until positive (textbook negative wrap-around rule!)
      int cur = running;
      int adds = 0;
      reduceLines.add(
        "\\text{Since } $running \\text{ is negative, add multiples of the modulus } ($m) \\text{ until we get a non-negative integer in } \\{0, 1, \\dots, ${m - 1}\\}:",
      );
      while (cur < 0) {
        final int prev = cur;
        cur += m;
        adds++;
        reduceLines.add(
          "\\bullet \\text{ Add } $m \\; (\\text{step $adds}): \\; $prev + $m = \\mathbf{$cur}",
        );
        reducePlain.add("• Add $m: \$$prev + $m = $cur\$");
      }
      reduceLines.add(
        "\\text{Division form: } $running = ($q \\times $m) + $rem \\equiv \\mathbf{$rem} \\pmod{$m}",
      );
    } else {
      reduceLines.addAll([
        "$running \\div $m = $q \\text{ remainder } \\mathbf{$rem}",
        "$running = ($q \\times $m) + $rem = ${q * m} + $rem",
        "\\therefore \\; $exprLaTeX \\equiv \\mathbf{$rem \\pmod{$m}}",
      ]);
      reducePlain.add(
        "• Divide $running by $m: \$$running = ($q \\times $m) + $rem\$, leaving remainder \$$rem\$.",
      );
    }

    final String summaryBox =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Expression} & $exprLaTeX \\pmod{$m} \\\\ \\hline "
        "\\textbf{Ordinary Value} & $running \\\\ \\hline "
        "\\textbf{Division Form} & $running = ($q \\times $m) + \\mathbf{$rem} \\\\ \\hline "
        "\\textbf{Modular Result} & \\mathbf{$rem \\pmod{$m}} \\\\ \\hline "
        "\\end{array}";

    return ModularAlgebraResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Expression": "$exprLaTeX \\pmod{$m}",
        "Ordinary Result": "$running",
        "Final Answer": "\\mathbf{$rem \\pmod{$m}}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Simplify } $exprLaTeX \\pmod{$m}",
        "",
        "\\textbf{Step 1: Evaluate the Ordinary Sum / Difference}",
        ...evalLines,
        "",
        "\\textbf{Step 2: Reduce } $running \\textbf{ Modulo $m}",
        ...reduceLines,
      ],
      steps: [
        ModularAlgebraStep(
          title: "Step 1: Compute the Ordinary Arithmetic Value",
          description:
          "• First evaluate \$$exprLaTeX\$ in ordinary arithmetic to obtain \$$running\$.",
          mathLinesLaTeX: evalLines,
        ),
        ModularAlgebraStep(
          title: "Step 2: Reduce \$$running\$ to Its Least Positive Residue (mod $m)",
          description: running < 0
              ? "• Because \$$running\$ is negative, repeatedly add the modulus ($m) until the result lies between 0 and \$${m - 1}\$:\n${reducePlain.join('\n')}"
              : reducePlain.join('\n'),
          mathLinesLaTeX: reduceLines,
        ),
      ],
      canvasData: ModularAlgebraCanvasData(
        headerLaTeX: "\\text{Modular Addition / Subtraction: } $exprLaTeX \\pmod{$m}",
        subHeaderLaTeX:
        "$exprLaTeX = $running \\equiv \\mathbf{$rem \\pmod{$m}}",
        card1Title: "Ordinary Value",
        card1LaTeX: "$running",
        card2Title: "Modulus",
        card2LaTeX: "\\text{mod } $m",
        card3Title: "Modular Result",
        card3LaTeX: "\\mathbf{$rem \\pmod{$m}}",
        mainBoxLaTeX: summaryBox,
        bottomSummaryLaTeX:
        "\\therefore \\; $exprLaTeX \\equiv \\mathbf{$rem \\pmod{$m}}",
      ),
    );
  }

  static ModularAlgebraResult _solveAlgebraicAddSub(
      String cleaned, String varName, int m) {
    // Parse linear binomials like (3x + 6) + (6x + 2) or (5x + 2) - (2x + 7)
    final RegExp pairReg = RegExp(
      r'^\(\s*([+-]?\d*)' +
          varName +
          r'\s*([+-]\s*\d+)\s*\)\s*([+-])\s*\(\s*([+-]?\d*)' +
          varName +
          r'\s*([+-]\s*\d+)\s*\)$',
      caseSensitive: false,
    );
    final Match? match = pairReg.firstMatch(cleaned);
    if (match == null) {
      throw const FormatException(
        'For algebraic addition/subtraction, use format: (3x + 6) + (6x + 2) or (5x + 4) - (2x + 7).',
      );
    }

    int parseCoeff(String raw) {
      final String s = raw.replaceAll(' ', '');
      if (s.isEmpty || s == '+') return 1;
      if (s == '-') return -1;
      return int.parse(s);
    }

    final int a1 = parseCoeff(match.group(1)!);
    final int b1 = int.parse(match.group(2)!.replaceAll(' ', ''));
    final String op = match.group(3)!;
    final int a2 = parseCoeff(match.group(4)!);
    final int b2 = int.parse(match.group(5)!.replaceAll(' ', ''));

    final int combA = op == '+' ? (a1 + a2) : (a1 - a2);
    final int combB = op == '+' ? (b1 + b2) : (b1 - b2);

    final int redA = _modPos(combA, m);
    final int redB = _modPos(combB, m);
    final int qA = _floorDiv(combA, m);
    final int qB = _floorDiv(combB, m);

    final String lhsExpr =
        "(${_formatLinearPoly(a1, b1, varName)}) $op (${_formatLinearPoly(a2, b2, varName)})";
    final String combinedLaTeX = _formatLinearPoly(combA, combB, varName);
    final String reducedLaTeX = _formatLinearPoly(redA, redB, varName);

    final String box =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Combined Expression} & $combinedLaTeX \\pmod{$m} \\\\ \\hline "
        "\\textbf{Reduce $varName-Coefficient} & $combA = ($qA \\times $m) + \\mathbf{$redA} \\implies ${redA}$varName \\\\ \\hline "
        "\\textbf{Reduce Constant Term} & $combB = ($qB \\times $m) + \\mathbf{$redB} \\\\ \\hline "
        "\\textbf{Final Simplified Form} & \\mathbf{($reducedLaTeX) \\pmod{$m}} \\\\ \\hline "
        "\\end{array}";

    return ModularAlgebraResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Combined Terms": combinedLaTeX,
        "Simplified (mod $m)": "\\mathbf{($reducedLaTeX) \\pmod{$m}}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Simplify } $lhsExpr \\pmod{$m}",
        "",
        "\\textbf{Step 1: Remove Brackets \\& Collect Like Terms}",
        "$lhsExpr = ($a1 $op $a2)$varName + ($b1 $op $b2) = \\mathbf{$combinedLaTeX}",
        "",
        "\\textbf{Step 2: Reduce Each Coefficient Separately Modulo $m}",
        "\\bullet \\; ${combA}$varName: \\quad $combA = ($qA \\times $m) + $redA \\equiv \\mathbf{${redA}$varName} \\pmod{$m}",
        "\\bullet \\; $combB: \\quad $combB = ($qB \\times $m) + $redB \\equiv \\mathbf{$redB} \\pmod{$m}",
        "",
        "\\textbf{Step 3: Combine the Reduced Terms}",
        "\\therefore \\; $lhsExpr \\equiv \\mathbf{($reducedLaTeX) \\pmod{$m}}",
      ],
      steps: [
        ModularAlgebraStep(
          title: "Step 1: Collect Like Terms Together",
          description:
          "• Combine the \$$varName\$-terms (\$$a1 $op $a2 = $combA\$) and the constant terms (\$$b1 $op $b2 = $combB\$) to obtain \$$combinedLaTeX\$.",
          mathLinesLaTeX: ["$lhsExpr = \\mathbf{$combinedLaTeX}"],
        ),
        ModularAlgebraStep(
          title: "Step 2: Reduce Every Coefficient Modulo $m\$",
          description:
          "• Divide each coefficient by $m\$ and keep its remainder:\n"
              "• Coefficient of \$$varName\$: \$$combA = ($qA \\times $m) + $redA \\equiv $redA \\pmod{$m}\$.\n"
              "• Constant term: \$$combB = ($qB \\times $m) + $redB \\equiv $redB \\pmod{$m}\$.",
          mathLinesLaTeX: [
            "\\therefore \\; \\mathbf{($reducedLaTeX) \\pmod{$m}}",
          ],
        ),
      ],
      canvasData: ModularAlgebraCanvasData(
        headerLaTeX: "\\text{Algebraic Modular Sum/Diff: } $lhsExpr \\pmod{$m}",
        subHeaderLaTeX: "$combinedLaTeX \\equiv \\mathbf{($reducedLaTeX) \\pmod{$m}}",
        card1Title: "Combined",
        card1LaTeX: combinedLaTeX,
        card2Title: "Modulus",
        card2LaTeX: "\\text{mod } $m",
        card3Title: "Reduced Result",
        card3LaTeX: "\\mathbf{$reducedLaTeX}",
        mainBoxLaTeX: box,
        bottomSummaryLaTeX: "\\therefore \\; ($reducedLaTeX) \\pmod{$m}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: MODULAR MULTIPLICATION (NUMERIC & ALGEBRAIC EXPANSION)
  // ===========================================================================
  static ModularAlgebraResult _solveMultiplication(String rawExpr, int m) {
    final String cleaned =
    rawExpr.trim().replaceAll('×', '*').replaceAll('−', '-');
    if (cleaned.isEmpty) {
      throw const FormatException(
        'Please enter a multiplication expression (e.g. 12 * 5, 3 * 3 * 5, 3(7x + 6), or (2x - 1)(x + 3)).',
      );
    }

    final Match? varMatch = RegExp(r'[a-zA-Z]').firstMatch(cleaned);
    if (varMatch != null) {
      return _solveAlgebraicMultiplication(
          cleaned, varMatch.group(0)!.toLowerCase(), m);
    }

    // Numeric multiplication: 2 or more factors separated by *
    final List<String> factorStrs = cleaned
        .split('*')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (factorStrs.length < 2) {
      throw const FormatException(
        'Enter at least two integers separated by * or × (e.g. 12 * 5 or 2 * 3 * 4).',
      );
    }

    final List<int> factors = factorStrs.map((s) {
      final int? v = int.tryParse(s);
      if (v == null) throw FormatException("'$s' is not a valid integer.");
      return v;
    }).toList();

    // Method 1: Direct product then reduce mod m
    int product = 1;
    final List<String> stepMultLaTeX = [];
    for (int i = 0; i < factors.length; i++) {
      if (i == 0) {
        product = factors[0];
      } else {
        final int prev = product;
        product *= factors[i];
        stepMultLaTeX.add(
          "\\bullet \\; $prev \\times ${factors[i]} = \\mathbf{$product}",
        );
      }
    }
    final int rem = _modPos(product, m);
    final int q = _floorDiv(product, m);

    // Method 2: Reduce each factor mod m FIRST, then multiply!
    final List<int> redFactors = factors.map((f) => _modPos(f, m)).toList();
    final int redProd = redFactors.fold(1, (a, b) => a * b);

    final String exprLaTeX = factors.join(' \\times ');
    final String box =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Method 1 (Direct)} & $exprLaTeX = $product = ($q \\times $m) + \\mathbf{$rem} \\\\ \\hline "
        "\\textbf{Method 2 (Reduce First)} & ${redFactors.join(' \\times ')} = $redProd \\equiv \\mathbf{$rem} \\pmod{$m} \\\\ \\hline "
        "\\end{array}";

    return ModularAlgebraResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Expression": "$exprLaTeX \\pmod{$m}",
        "Ordinary Product": "$product",
        "Final Answer": "\\mathbf{$rem \\pmod{$m}}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Simplify } $exprLaTeX \\pmod{$m}",
        "",
        "\\textbf{METHOD 1: Multiply First, Then Reduce Modulo $m}",
        ...stepMultLaTeX,
        "$product = ($q \\times $m) + \\mathbf{$rem}",
        "\\therefore \\; $exprLaTeX \\equiv \\mathbf{$rem \\pmod{$m}}",
        "",
        "\\textbf{METHOD 2: Reduce Each Factor Modulo $m First (Exam Shortcut)}",
        for (int i = 0; i < factors.length; i++)
          "\\bullet \\; ${factors[i]} \\equiv ${redFactors[i]} \\pmod{$m}",
        "${redFactors.join(' \\times ')} = $redProd \\equiv \\mathbf{$rem \\pmod{$m}} \\quad \\checkmark",
      ],
      steps: [
        ModularAlgebraStep(
          title: "Step 1: Multiply All Factors Together",
          description:
          "• Multiply the numbers step-by-step: \$$exprLaTeX = $product\$.",
          mathLinesLaTeX: stepMultLaTeX,
        ),
        ModularAlgebraStep(
          title: "Step 2: Divide \$$product\$ by $m\$ to Find the Remainder",
          description:
          "• Write \$$product = ($q \\times $m) + $rem\$, leaving remainder \$$rem \\pmod{$m}\$.",
          mathLinesLaTeX: [
            "$product = ($q \\times $m) + \\mathbf{$rem} \\implies \\mathbf{$rem \\pmod{$m}}",
          ],
        ),
        ModularAlgebraStep(
          title: "Step 3 (Alternative Shortcut): Reduce Each Factor First",
          description:
          "• Reducing each factor modulo $m\$ first gives \$${redFactors.join(' \\times ')} = $redProd \\equiv $rem \\pmod{$m}\$, confirming our answer.",
          mathLinesLaTeX: [box],
        ),
      ],
      canvasData: ModularAlgebraCanvasData(
        headerLaTeX: "\\text{Modular Multiplication: } $exprLaTeX \\pmod{$m}",
        subHeaderLaTeX: "$product = ($q \\times $m) + $rem \\equiv \\mathbf{$rem \\pmod{$m}}",
        card1Title: "Product",
        card1LaTeX: "$product",
        card2Title: "Modulus",
        card2LaTeX: "\\text{mod } $m",
        card3Title: "Modular Result",
        card3LaTeX: "\\mathbf{$rem \\pmod{$m}}",
        mainBoxLaTeX: box,
        bottomSummaryLaTeX:
        "\\therefore \\; $exprLaTeX \\equiv \\mathbf{$rem \\pmod{$m}}",
      ),
    );
  }

  static ModularAlgebraResult _solveAlgebraicMultiplication(
      String cleaned, String v, int m) {
    int parseCoeff(String raw) {
      final String s = raw.replaceAll(' ', '');
      if (s.isEmpty || s == '+') return 1;
      if (s == '-') return -1;
      return int.parse(s);
    }

    // Case A: Scalar × Binomial: k(ax + b)
    final RegExp scalarReg = RegExp(
      r'^([+-]?\d+)\s*\*?\s*\(\s*([+-]?\d*)' + v + r'\s*([+-]\s*\d+)\s*\)$',
      caseSensitive: false,
    );
    final Match? sm = scalarReg.firstMatch(cleaned);
    if (sm != null) {
      final int k = int.parse(sm.group(1)!);
      final int a = parseCoeff(sm.group(2)!);
      final int b = int.parse(sm.group(3)!.replaceAll(' ', ''));

      final int expA = k * a;
      final int expB = k * b;
      final int redA = _modPos(expA, m);
      final int redB = _modPos(expB, m);
      final int qA = _floorDiv(expA, m);
      final int qB = _floorDiv(expB, m);

      final String givenLaTeX = "$k(${_formatLinearPoly(a, b, v)})";
      final String expandedLaTeX = _formatLinearPoly(expA, expB, v);
      final String reducedLaTeX = _formatLinearPoly(redA, redB, v);

      final String box =
          "\\begin{array}{|l|c|} \\hline "
          "\\textbf{Expand Bracket} & $givenLaTeX = $expandedLaTeX \\\\ \\hline "
          "\\textbf{Reduce $v-Term (mod $m)} & $expA = ($qA \\times $m) + \\mathbf{$redA} \\\\ \\hline "
          "\\textbf{Reduce Constant (mod $m)} & $expB = ($qB \\times $m) + \\mathbf{$redB} \\\\ \\hline "
          "\\textbf{Final Answer} & \\mathbf{($reducedLaTeX) \\pmod{$m}} \\\\ \\hline "
          "\\end{array}";

      return ModularAlgebraResult(
        mode: 1,
        finalAnswersLaTeX: {
          "Expanded": expandedLaTeX,
          "Simplified (mod $m)": "\\mathbf{($reducedLaTeX) \\pmod{$m}}",
        },
        workingsLaTeX: [
          "\\textbf{Problem: Simplify } $givenLaTeX \\pmod{$m}",
          "",
          "\\textbf{Step 1: Expand the Bracket Term-by-Term}",
          "$givenLaTeX = ($k \\times ${a}$v) + ($k \\times $b) = \\mathbf{$expandedLaTeX}",
          "",
          "\\textbf{Step 2: Reduce Every Coefficient Modulo $m}",
          "\\bullet \\; ${expA}$v: \\; $expA = ($qA \\times $m) + $redA \\equiv \\mathbf{${redA}$v} \\pmod{$m}",
          "\\bullet \\; $expB: \\; $expB = ($qB \\times $m) + $redB \\equiv \\mathbf{$redB} \\pmod{$m}",
          "\\therefore \\; $givenLaTeX \\equiv \\mathbf{($reducedLaTeX) \\pmod{$m}}",
        ],
        steps: [
          ModularAlgebraStep(
            title: "Step 1: Multiply Each Term Inside the Bracket by $k",
            description:
            "• Expand \$$givenLaTeX = ($k \\times ${a}$v) + ($k \\times $b) = $expandedLaTeX\$.",
            mathLinesLaTeX: ["$givenLaTeX = \\mathbf{$expandedLaTeX}"],
          ),
          ModularAlgebraStep(
            title: "Step 2: Reduce Each Coefficient Modulo $m\$",
            description:
            "• Divide each coefficient by $m\$ and keep the remainders: \$$expA \\equiv $redA \\pmod{$m}\$ and \$$expB \\equiv $redB \\pmod{$m}\$.",
            mathLinesLaTeX: [
              "\\therefore \\; \\mathbf{($reducedLaTeX) \\pmod{$m}}",
            ],
          ),
        ],
        canvasData: ModularAlgebraCanvasData(
          headerLaTeX: "\\text{Algebraic Modular Expansion: } $givenLaTeX \\pmod{$m}",
          subHeaderLaTeX: "$expandedLaTeX \\equiv \\mathbf{($reducedLaTeX) \\pmod{$m}}",
          card1Title: "Expanded",
          card1LaTeX: expandedLaTeX,
          card2Title: "Modulus",
          card2LaTeX: "\\text{mod } $m",
          card3Title: "Reduced",
          card3LaTeX: "\\mathbf{$reducedLaTeX}",
          mainBoxLaTeX: box,
          bottomSummaryLaTeX: "\\therefore \\; ($reducedLaTeX) \\pmod{$m}",
        ),
      );
    }

    // Case B: Binomial × Binomial: (ax + b)(cx + d)
    final RegExp binomReg = RegExp(
      r'^\(\s*([+-]?\d*)' +
          v +
          r'\s*([+-]\s*\d+)\s*\)\s*\*?\s*\(\s*([+-]?\d*)' +
          v +
          r'\s*([+-]\s*\d+)\s*\)$',
      caseSensitive: false,
    );
    final Match? bm = binomReg.firstMatch(cleaned);
    if (bm != null) {
      final int a = parseCoeff(bm.group(1)!);
      final int b = int.parse(bm.group(2)!.replaceAll(' ', ''));
      final int c = parseCoeff(bm.group(3)!);
      final int d = int.parse(bm.group(4)!.replaceAll(' ', ''));

      final int c2 = a * c;
      final int c1Outer = a * d;
      final int c1Inner = b * c;
      final int c1 = c1Outer + c1Inner;
      final int c0 = b * d;

      final int r2 = _modPos(c2, m);
      final int r1 = _modPos(c1, m);
      final int r0 = _modPos(c0, m);

      final String givenLaTeX =
          "(${_formatLinearPoly(a, b, v)})(${_formatLinearPoly(c, d, v)})";
      final String expandedLaTeX = _formatQuadPoly(c2, c1, c0, v);
      final String reducedPosLaTeX = _formatQuadPoly(r2, r1, r0, v);

      // Also show signed equivalent if constant is negative (matching textbook style e.g. (2x^2 - 3) mod 5 == (2x^2 + 2) mod 5)
      final String altNote = c0 < 0 && c0.abs() < m
          ? "\\text{Note: } ${c0} \\equiv $r0 \\pmod{$m}, \\text{ so } (${_formatQuadPoly(r2, r1, c0, v)}) \\equiv \\mathbf{($reducedPosLaTeX) \\pmod{$m}}"
          : "";

      final String box =
          "\\begin{array}{|l|c|} \\hline "
          "\\textbf{FOIL Expansion} & $expandedLaTeX \\\\ \\hline "
          "\\textbf{Reduce } ${v}^2\\text{-coeff} & $c2 \\equiv \\mathbf{$r2} \\pmod{$m} \\\\ \\hline "
          "\\textbf{Reduce } $v\\text{-coeff} & $c1 \\equiv \\mathbf{$r1} \\pmod{$m} \\\\ \\hline "
          "\\textbf{Reduce Constant} & $c0 \\equiv \\mathbf{$r0} \\pmod{$m} \\\\ \\hline "
          "\\textbf{Least-Residue Form} & \\mathbf{($reducedPosLaTeX) \\pmod{$m}} \\\\ \\hline "
          "\\end{array}";

      return ModularAlgebraResult(
        mode: 1,
        finalAnswersLaTeX: {
          "Expanded": expandedLaTeX,
          "Simplified (mod $m)": "\\mathbf{($reducedPosLaTeX) \\pmod{$m}}",
        },
        workingsLaTeX: [
          "\\textbf{Problem: Expand \\& Simplify } $givenLaTeX \\pmod{$m}",
          "",
          "\\textbf{Step 1: Expand Both Brackets Using FOIL}",
          "$givenLaTeX = (${a}$v)(${c}$v) + (${a}$v)($d) + ($b)(${c}$v) + ($b)($d)",
          "= ${c2}${v}^2 ${c1Outer >= 0 ? '+ $c1Outer' : '- ${c1Outer.abs()}'}$v ${c1Inner >= 0 ? '+ $c1Inner' : '- ${c1Inner.abs()}'}$v ${c0 >= 0 ? '+ $c0' : '- ${c0.abs()}'}",
          "= \\mathbf{$expandedLaTeX}",
          "",
          "\\textbf{Step 2: Reduce Every Coefficient Modulo $m}",
          "\\bullet \\; $c2 \\equiv \\mathbf{$r2} \\pmod{$m}, \\quad $c1 \\equiv \\mathbf{$r1} \\pmod{$m}, \\quad $c0 \\equiv \\mathbf{$r0} \\pmod{$m}",
          if (altNote.isNotEmpty) altNote,
          "\\therefore \\; $givenLaTeX \\equiv \\mathbf{($reducedPosLaTeX) \\pmod{$m}}",
        ],
        steps: [
          ModularAlgebraStep(
            title: "Step 1: Expand the Binomial Product Completely",
            description:
            "• Multiply every term in the first bracket by every term in the second bracket and collect like terms to get \$$expandedLaTeX\$.",
            mathLinesLaTeX: [
              "$givenLaTeX = \\mathbf{$expandedLaTeX}",
            ],
          ),
          ModularAlgebraStep(
            title: "Step 2: Reduce Each Coefficient Modulo $m\$",
            description:
            "• Reduce every coefficient modulo $m\$: \$$c2 \\equiv $r2\$, \$$c1 \\equiv $r1\$, and \$$c0 \\equiv $r0 \\pmod{$m}\$.",
            mathLinesLaTeX: [
              box,
              if (altNote.isNotEmpty) altNote,
              "\\therefore \\; \\mathbf{($reducedPosLaTeX) \\pmod{$m}}",
            ],
          ),
        ],
        canvasData: ModularAlgebraCanvasData(
          headerLaTeX: "\\text{Binomial Modular Product: } $givenLaTeX \\pmod{$m}",
          subHeaderLaTeX: "$expandedLaTeX \\equiv \\mathbf{($reducedPosLaTeX) \\pmod{$m}}",
          card1Title: "Expanded",
          card1LaTeX: expandedLaTeX,
          card2Title: "Modulus",
          card2LaTeX: "\\text{mod } $m",
          card3Title: "Reduced Form",
          card3LaTeX: "\\mathbf{$reducedPosLaTeX}",
          mainBoxLaTeX: box,
          bottomSummaryLaTeX: "\\therefore \\; ($reducedPosLaTeX) \\pmod{$m}",
        ),
      );
    }

    throw const FormatException(
      'Supported algebraic formats: k(ax + b) like 3(7x + 6) OR (ax + b)(cx + d) like (2x - 1)(x + 3).',
    );
  }

  // ===========================================================================
  // MODE 2: MODULAR DIVISION (SHOWS BOTH METHOD 1 & METHOD 2 + NO-SOLUTION CHECK)
  // ===========================================================================
  static ModularAlgebraResult _solveDivision(
      String rawDividend, String rawDivisor, int m) {
    final evalA = _evalSimpleIntExpr(rawDividend);
    final evalB = _evalSimpleIntExpr(rawDivisor);

    final int aRaw = evalA.value;
    final int bRaw = evalB.value;
    final int a = _modPos(aRaw, m);
    final int b = _modPos(bRaw, m);

    if (b == 0) {
      throw FormatException(
        'Cannot divide by $rawDivisor in mod $m because $bRaw ≡ 0 (mod $m), and division by zero is undefined!',
      );
    }

    final int g = _gcd(b, m);
    final bool hasSolution = (a % g == 0);
    final String givenExpr = "${rawDividend.trim()} \\div ${rawDivisor.trim()} \\pmod{$m}";

    if (!hasSolution) {
      // Clear pedagogical explanation of why division has NO solution (e.g. 5 ÷ 2 mod 6)
      final List<String> multCheck = List.generate(
        m,
            (x) => "$b \\times $x = ${b * x} \\equiv \\mathbf{${_modPos(b * x, m)}} \\pmod{$m}",
      );

      final String box =
          "\\begin{array}{|l|c|} \\hline "
          "\\textbf{Division} & $a \\div $b \\pmod{$m} \\\\ \\hline "
          "\\textbf{GCD Check} & \\gcd($b, $m) = $g \\text{ does NOT divide } $a \\\\ \\hline "
          "\\textbf{Conclusion} & \\mathbf{\\text{No Solution in mod } $m} \\\\ \\hline "
          "\\end{array}";

      return ModularAlgebraResult(
        mode: 2,
        finalAnswersLaTeX: {
          "Division": givenExpr,
          "GCD Test": "\\gcd($b, $m) = $g \\nmid $a",
          "Result": "\\mathbf{\\text{No Solution (Undefined)}}",
        },
        workingsLaTeX: [
          "\\textbf{Problem: Evaluate } $givenExpr",
          if (evalA.hadExpr || evalB.hadExpr) ...[
            "\\textbf{Step 1: Evaluate Powers / Expressions \\& Reduce Modulo $m}",
            "\\bullet \\; ${evalA.evalStepsLaTeX} \\equiv $a \\pmod{$m}",
            "\\bullet \\; ${evalB.evalStepsLaTeX} \\equiv $b \\pmod{$m}",
          ],
          "\\text{Let } $a \\div $b \\equiv x \\pmod{$m} \\implies ${b}x \\equiv $a \\pmod{$m}",
          "",
          "\\textbf{Test Every Possible Residue } x \\in \\{0, 1, \\dots, ${m - 1}\\}:",
          ...multCheck.map((l) => "\\bullet \\; $l"),
          "",
          "\\textbf{Conclusion:}",
          "\\text{Because } \\gcd($b, $m) = $g \\text{ does not divide } $a, \\text{ no multiple of } $b \\text{ ever leaves remainder } $a \\pmod{$m}.",
          "\\therefore \\; $a \\div $b \\pmod{$m} \\text{ has \\textbf{NO SOLUTION}.}",
        ],
        steps: [
          ModularAlgebraStep(
            title: "Step 1: Rewrite Division as a Multiplication Equation",
            description:
            "• Let \$$a \\div $b \\equiv x \\pmod{$m}\$, which means \$${b}x \\equiv $a \\pmod{$m}\$.",
            mathLinesLaTeX: ["${b}x \\equiv $a \\pmod{$m}"],
          ),
          ModularAlgebraStep(
            title: "Step 2: Check Divisibility Condition (\$\\gcd($b, $m) = $g\$)",
            description:
            "• A modular division \$$a \\div $b \\pmod{$m}\$ only has a solution if \$\\gcd($b, $m)\$ divides \$$a\$.\n"
                "• Here \$\\gcd($b, $m) = $g\$, which does NOT divide \$$a\$. Testing every residue confirms no value of \$x\$ works.",
            mathLinesLaTeX: [
              ...multCheck.map((l) => "\\bullet \\; $l"),
              box,
            ],
          ),
        ],
        canvasData: ModularAlgebraCanvasData(
          headerLaTeX: "\\text{Modular Division: } $givenExpr",
          subHeaderLaTeX:
          "\\gcd($b, $m) = $g \\nmid $a \\implies \\mathbf{\\text{No Solution in mod } $m}",
          card1Title: "Dividend (mod $m)",
          card1LaTeX: "$a",
          card2Title: "Divisor (mod $m)",
          card2LaTeX: "$b",
          card3Title: "Result",
          card3LaTeX: "\\mathbf{\\text{No Solution}}",
          mainBoxLaTeX: box,
          bottomSummaryLaTeX:
          "\\therefore \\; $a \\div $b \\pmod{$m} \\text{ has no solution (not all modular divisions exist).}",
        ),
      );
    }

    // Find all solutions in {0..m-1}
    final List<int> allSolutions = [];
    for (int x = 0; x < m; x++) {
      if (_modPos(b * x, m) == a) {
        allSolutions.add(x);
      }
    }

    // Method 2: Repeatedly add multiples of m ("adding zero") to a until divisible by b!
    final List<String> addZeroLinesLaTeX = [];
    final List<String> addZeroPlain = [];
    int kFound = 0;
    int targetNum = a;
    for (int k = 0; k <= m; k++) {
      final int cand = a + k * m;
      if (cand % b == 0) {
        kFound = k;
        targetNum = cand;
        if (k == 0) {
          addZeroLinesLaTeX.add(
            "\\bullet \\; $a \\text{ is already divisible by } $b: \\; \\frac{$a}{$b} = \\mathbf{${a ~/ b}}",
          );
          addZeroPlain.add("• $a is already divisible by $b: \$$a \\div $b = ${a ~/ b}\$.");
        } else {
          addZeroLinesLaTeX.add(
            "\\bullet \\; $a + ${k * m} = $cand \\text{ IS divisible by } $b! \\quad \\checkmark",
          );
          addZeroPlain.add(
              "• Add ${k * m} ($k × $m): \$$a + ${k * m} = $cand\$, which IS divisible by $b!");
        }
        break;
      } else if (k > 0) {
        addZeroLinesLaTeX.add(
          "\\bullet \\; $a + ${k * m} = $cand \\; (\\text{not divisible by } $b)",
        );
        addZeroPlain.add("• Add ${k * m}: \$$a + ${k * m} = $cand\$ (not divisible by $b).");
      }
    }

    final int primarySol = targetNum ~/ b;
    final int reducedPrimarySol = _modPos(primarySol, m);
    final String solListLaTeX = allSolutions.length == 1
        ? "\\mathbf{$reducedPrimarySol \\pmod{$m}}"
        : "\\mathbf{${allSolutions.join(' \\text{ or } ')} \\pmod{$m}}";

    final String box =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Reduced Division} & $a \\div $b \\pmod{$m} \\\\ \\hline "
        "\\textbf{Multiple of $m Added} & $a + ${kFound * m} = $targetNum \\\\ \\hline "
        "\\textbf{Exact Division} & \\frac{$targetNum}{$b} = \\mathbf{$primarySol} \\\\ \\hline "
        "\\textbf{Solution(s) in mod $m} & $solListLaTeX \\\\ \\hline "
        "\\end{array}";

    return ModularAlgebraResult(
      mode: 2,
      finalAnswersLaTeX: {
        "Division": givenExpr,
        "Reduced Form": "$a \\div $b \\pmod{$m}",
        "Answer": solListLaTeX,
      },
      workingsLaTeX: [
        "\\textbf{Problem: Evaluate } $givenExpr",
        if (evalA.hadExpr || evalB.hadExpr || aRaw != a || bRaw != b) ...[
          "\\textbf{Preliminary Step: Evaluate \\& Reduce Modulo $m}",
          "\\bullet \\; ${evalA.evalStepsLaTeX} \\equiv \\mathbf{$a} \\pmod{$m}",
          "\\bullet \\; ${evalB.evalStepsLaTeX} \\equiv \\mathbf{$b} \\pmod{$m}",
          "\\text{So the problem becomes: } $a \\div $b \\pmod{$m}",
          "",
        ],
        "\\textbf{METHOD 1: Algebraic Equation Method}",
        "\\text{Let } $a \\div $b \\equiv x \\pmod{$m} \\implies \\frac{$a}{$b} = x \\implies ${b}x = $a \\pmod{$m}",
        "\\text{Add a multiple of } $m \\; (${kFound * m}) \\text{ to } $a \\text{ so it is divisible by } $b:",
        "$a + ${kFound * m} = ${b}x \\implies $targetNum = ${b}x",
        "x = \\frac{$targetNum}{$b} = \\mathbf{$reducedPrimarySol \\pmod{$m}}",
        "",
        "\\textbf{METHOD 2: Repeatedly Adding the Modulus (\"Adding Zero\")}",
        ...addZeroLinesLaTeX,
        "\\therefore \\; $targetNum \\div $b \\pmod{$m} = \\mathbf{$reducedPrimarySol \\pmod{$m}}",
        if (allSolutions.length > 1)
          "\\text{Complete solution set in } \\mathbb{Z}_{$m}: \\; x \\in \\{${allSolutions.join(', ')}\\}",
      ],
      steps: [
        if (evalA.hadExpr || evalB.hadExpr || aRaw != a || bRaw != b)
          ModularAlgebraStep(
            title: "Step 1: Evaluate Powers / Numbers & Reduce Modulo $m\$",
            description:
            "• Simplify the dividend and divisor modulo $m\$ first: \$${rawDividend.trim()} \\equiv $a \\pmod{$m}\$ and \$${rawDivisor.trim()} \\equiv $b \\pmod{$m}\$.",
            mathLinesLaTeX: [
              "${evalA.evalStepsLaTeX} \\equiv $a \\pmod{$m}",
              "${evalB.evalStepsLaTeX} \\equiv $b \\pmod{$m}",
            ],
          ),
        ModularAlgebraStep(
          title: "Method 1: Set Up the Equation \$${b}x \\equiv $a \\pmod{$m}\$",
          description:
          "• Let \$\\frac{$a}{$b} = x \\pmod{$m}\$, so \$${b}x = $a \\pmod{$m}\$.\n"
              "• Add the multiple of $m\$ (\$$kFound \\times $m = ${kFound * m}\$) to $a\$ so the left-hand side becomes divisible by $b\$: \$$targetNum = ${b}x \\implies x = \\frac{$targetNum}{$b} = $reducedPrimarySol\$.",
          mathLinesLaTeX: [
            "$a + ${kFound * m} = ${b}x \\implies $targetNum = ${b}x",
            "x = \\frac{$targetNum}{$b} = \\mathbf{$reducedPrimarySol \\pmod{$m}}",
          ],
        ),
        ModularAlgebraStep(
          title: "Method 2: Keep Adding Zero (Modulus $m\$) Until Divisible by $b\$",
          description: addZeroPlain.join('\n'),
          mathLinesLaTeX: [
            ...addZeroLinesLaTeX,
            "\\therefore \\; $a \\div $b \\pmod{$m} = $solListLaTeX",
          ],
        ),
        ModularAlgebraStep(
          title: "Verification Check",
          description:
          "• Multiply back: \$$b \\times $reducedPrimarySol = ${b * reducedPrimarySol} \\equiv ${_modPos(b * reducedPrimarySol, m)} \\pmod{$m}\$, which matches the dividend \$$a\$!",
          mathLinesLaTeX: [
            "$b \\times $reducedPrimarySol = ${b * reducedPrimarySol} \\equiv $a \\pmod{$m} \\quad \\checkmark",
          ],
        ),
      ],
      canvasData: ModularAlgebraCanvasData(
        headerLaTeX: "\\text{Modular Division (2 Methods): } $givenExpr",
        subHeaderLaTeX:
        "$a + ${kFound * m} = $targetNum \\implies \\frac{$targetNum}{$b} = \\mathbf{$reducedPrimarySol \\pmod{$m}}",
        card1Title: "Dividend (mod $m)",
        card1LaTeX: "$a",
        card2Title: "Divisor (mod $m)",
        card2LaTeX: "$b",
        card3Title: "Quotient",
        card3LaTeX: solListLaTeX,
        mainBoxLaTeX: box,
        bottomSummaryLaTeX: "\\therefore \\; $givenExpr = $solListLaTeX",
      ),
    );
  }

  // ===========================================================================
  // MODE 3: MODULAR OPERATION TABLE GENERATOR (+, −, ×, ÷)
  // ===========================================================================
  static ModularAlgebraResult _solveOperationTable(String opRaw, int m) {
    if (m > 12) {
      throw const FormatException(
        'For clear visual display, operation tables support moduli from 2 up to 12.',
      );
    }

    final String op = opRaw.trim();
    final String opSymLaTeX = op == '+'
        ? '+'
        : (op == '-' ? '-' : (op == '/' ? '\\div' : '\\times'));
    final String opName = op == '+'
        ? 'Addition'
        : (op == '-'
        ? 'Subtraction'
        : (op == '/' ? 'Division' : 'Multiplication'));

    // For Division tables, exclude 0 as a divisor (use 1..m-1); for +, -, × use 0..m-1
    final List<int> elements = op == '/'
        ? List.generate(m - 1, (i) => i + 1)
        : List.generate(m, (i) => i);

    final String colSpec = 'c|${List.filled(elements.length, 'c').join('|')}';
    final StringBuffer tb = StringBuffer();
    tb.write(
      "\\begin{array}{|$colSpec|} \\hline "
          "\\mathbf{$opSymLaTeX} & ${elements.map((e) => '\\mathbf{$e}').join(' & ')} \\\\ \\hline ",
    );

    final List<String> sampleCellsLaTeX = [];
    final List<String> sampleCellsPlain = [];

    for (final int r in elements) {
      final List<String> rowCells = ['\\mathbf{$r}'];
      for (final int c in elements) {
        String cellVal;
        if (op == '+') {
          final int v = _modPos(r + c, m);
          cellVal = '$v';
          if (sampleCellsLaTeX.length < 4 && r + c >= m) {
            sampleCellsLaTeX.add(
              "\\bullet \\; $r + $c = ${r + c} \\equiv \\mathbf{$v} \\pmod{$m}",
            );
            sampleCellsPlain.add("• \$$r + $c = ${r + c} \\equiv $v \\pmod{$m}\$");
          }
        } else if (op == '-') {
          final int v = _modPos(r - c, m);
          cellVal = '$v';
          if (sampleCellsLaTeX.length < 4 && r - c < 0) {
            sampleCellsLaTeX.add(
              "\\bullet \\; $r - $c = ${r - c} = ${r - c} + $m = \\mathbf{$v} \\pmod{$m}",
            );
            sampleCellsPlain.add(
                "• \$$r - $c = ${r - c} \\equiv ${r - c} + $m = $v \\pmod{$m}\$");
          }
        } else if (op == '/') {
          int? sol;
          for (int x = 0; x < m; x++) {
            if (_modPos(c * x, m) == r) {
              sol = x;
              break;
            }
          }
          cellVal = sol != null ? '$sol' : '\\text{-}';
          if (sampleCellsLaTeX.length < 4 && sol != null) {
            sampleCellsLaTeX.add(
              "\\bullet \\; $r \\div $c \\equiv \\mathbf{$sol} \\pmod{$m} \\; (\\text{since } $c \\times $sol = ${c * sol} \\equiv $r)",
            );
            sampleCellsPlain.add(
                "• \$$r \\div $c \\equiv $sol \\pmod{$m}\$ (since \$$c \\times $sol = ${c * sol} \\equiv $r\$)");
          }
        } else {
          final int v = _modPos(r * c, m);
          cellVal = '$v';
          if (sampleCellsLaTeX.length < 4 && r * c >= m) {
            sampleCellsLaTeX.add(
              "\\bullet \\; $r \\times $c = ${r * c} \\equiv \\mathbf{$v} \\pmod{$m}",
            );
            sampleCellsPlain
                .add("• \$$r \\times $c = ${r * c} \\equiv $v \\pmod{$m}\$");
          }
        }
        rowCells.add(cellVal);
      }
      tb.write("${rowCells.join(' & ')} \\\\ \\hline ");
    }
    tb.write("\\end{array}");
    final String tableLaTeX = tb.toString();

    return ModularAlgebraResult(
      mode: 3,
      finalAnswersLaTeX: {
        "Table Type": "\\text{$opName Table (mod $m)}",
        "Element Set": "\\{${elements.join(', ')}\\}",
        "Total Cells": "${elements.length * elements.length} \\text{ entries}",
      },
      workingsLaTeX: [
        "\\textbf{Complete Modular $opName Table for Modulo $m}",
        tableLaTeX,
        if (sampleCellsLaTeX.isNotEmpty) ...[
          "",
          "\\textbf{Sample Cell-by-Cell Calculations:}",
          ...sampleCellsLaTeX,
        ],
      ],
      steps: [
        ModularAlgebraStep(
          title: "Step 1: List the Elements of Modulo $m\$ Across Top Row & Left Column",
          description: op == '/'
              ? "• For division in modulo $m\$, list the non-zero elements \$\\{${elements.join(', ')}\\}\$ (since division by 0 is undefined)."
              : "• Write all elements of \$\\mathbb{Z}_{$m} = \\{${elements.join(', ')}\\}\$ along both the header row and left column.",
          mathLinesLaTeX: [tableLaTeX],
        ),
        if (sampleCellsLaTeX.isNotEmpty)
          ModularAlgebraStep(
            title: "Step 2: Compute Each Cell (Row $opSymLaTeX Column) Modulo $m\$",
            description: sampleCellsPlain.join('\n'),
            mathLinesLaTeX: sampleCellsLaTeX,
          ),
      ],
      canvasData: ModularAlgebraCanvasData(
        headerLaTeX: "\\text{Modular $opName Table: } (\\mathbb{Z}_{$m}, \\; $opSymLaTeX)",
        subHeaderLaTeX: "\\text{Read as: (Left Row Element) } $opSymLaTeX \\text{ (Top Column Element) mod } $m",
        card1Title: "Operation",
        card1LaTeX: "\\text{$opName } ($opSymLaTeX)",
        card2Title: "Modulus",
        card2LaTeX: "m = $m",
        card3Title: "Table Size",
        card3LaTeX: "${elements.length} \\times ${elements.length}",
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX:
        "\\text{Complete $opName Table for Modulo $m Verified } \\checkmark",
      ),
    );
  }
}