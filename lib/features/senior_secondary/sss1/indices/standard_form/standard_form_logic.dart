import 'dart:math' as math;
import 'standard_form_models.dart';

class StandardFormLogic {
  // ===========================================================================
  // CURATED PRACTICE & EXAM PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<StandardFormPreset> examPresets = [
    StandardFormPreset(
      chipLabel: "Whole Number → Std Form: 560",
      mode: 0,
      input1: "560",
    ),
    StandardFormPreset(
      chipLabel: "Small Decimal → Std Form: 0.056",
      mode: 0,
      input1: "0.056",
    ),
    StandardFormPreset(
      chipLabel: "Very Small Decimal → Std Form: 0.000002",
      mode: 0,
      input1: "0.000002",
    ),
    StandardFormPreset(
      chipLabel: "Large Number → Std Form: 85000000",
      mode: 0,
      input1: "85000000",
    ),
    StandardFormPreset(
      chipLabel: "Decimal → Std Form: 0.00437211",
      mode: 0,
      input1: "0.00437211",
    ),
    StandardFormPreset(
      chipLabel: "Mixed Decimal → Std Form: 235.6",
      mode: 0,
      input1: "235.6",
    ),
    StandardFormPreset(
      chipLabel: "Std Form → Ordinary: 3.16 × 10²",
      mode: 1,
      input1: "3.16",
      input2: "2",
    ),
    StandardFormPreset(
      chipLabel: "Negative Power → Ordinary: 4.746 × 10⁻⁴",
      mode: 1,
      input1: "4.746",
      input2: "-4",
    ),
    StandardFormPreset(
      chipLabel: "Large Power → Ordinary: 5.82 × 10⁷",
      mode: 1,
      input1: "5.82",
      input2: "7",
    ),
    StandardFormPreset(
      chipLabel: "Zero Power → Ordinary: 2.636 × 10⁰",
      mode: 1,
      input1: "2.636",
      input2: "0",
    ),
    StandardFormPreset(
      chipLabel: "Std Form Division: (18 × 10⁹) ÷ (3 × 10⁵)",
      mode: 2,
      input1: "18",
      input2: "9",
      input3: "3",
      input4: "5",
      operation: "÷",
    ),
    StandardFormPreset(
      chipLabel: "Std Form Multiplication: (4.5 × 10⁴) × (3 × 10³)",
      mode: 2,
      input1: "4.5",
      input2: "4",
      input3: "3",
      input4: "3",
      operation: "×",
    ),
    StandardFormPreset(
      chipLabel: "Std Form Addition: (3.2 × 10⁴) + (4.5 × 10³)",
      mode: 2,
      input1: "3.2",
      input2: "4",
      input3: "4.5",
      input4: "3",
      operation: "+",
    ),
  ];

  // ===========================================================================
  // EXACT STRING-BASED NUMBER HELPERS (AVOIDS FLOATING-POINT DRIFT)
  // ===========================================================================
  static String _formatWithSpaces(String intDigits) {
    final StringBuffer sb = StringBuffer();
    final int len = intDigits.length;
    for (int i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) sb.write('\\,');
      sb.write(intDigits[i]);
    }
    return sb.toString();
  }

  static String _powerOf10Expanded(int n) {
    if (n == 0) return '1';
    final int absN = n.abs();
    if (absN <= 12) {
      return '1${'0' * absN}';
    }
    return '10^{$absN}';
  }

  static String _cleanDouble(double v, {int maxDec = 8}) {
    if ((v - v.roundToDouble()).abs() < 1e-10) {
      return v.round().toString();
    }
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static StandardFormResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String input3 = '',
    String input4 = '',
    String operation = '×',
  }) {
    try {
      if (mode == 0) {
        return _solveOrdinaryToStandard(input1);
      } else if (mode == 1) {
        return _solveStandardToOrdinary(input1, input2);
      } else {
        return _solveStandardFormOperation(
            input1, input2, input3, input4, operation);
      }
    } catch (e) {
      return StandardFormResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your numbers and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: ORDINARY FORM -> STANDARD FORM (A × 10^n, 1 ≤ A < 10)
  // ===========================================================================
  static StandardFormResult _solveOrdinaryToStandard(String rawInput) {
    String clean = rawInput.trim().replaceAll(',', '').replaceAll(' ', '');
    if (clean.isEmpty) {
      throw const FormatException(
        'Please enter an ordinary number (e.g. 560, 0.056, or 0.000002).',
      );
    }

    final bool isNeg = clean.startsWith('-');
    if (isNeg || clean.startsWith('+')) {
      clean = clean.substring(1);
    }

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(clean)) {
      throw FormatException(
        "'$rawInput' is not a valid ordinary decimal number.",
      );
    }

    if (double.parse(clean) == 0.0) {
      throw const FormatException(
        'Zero (0) cannot be written in standard form A × 10^n because A must satisfy 1 ≤ A < 10.',
      );
    }

    // Split into integer and fractional digits
    final List<String> parts = clean.split('.');
    String intPart = parts[0].replaceFirst(RegExp(r'^0+'), '');
    final String fracPart = parts.length > 1 ? parts[1] : '';

    String mantissaA;
    int exponentN;
    String directionText;
    String method1FractionLaTeX;

    if (intPart.isNotEmpty) {
      // Number >= 1 -> move decimal point LEFT by (intPart.length - 1) places
      exponentN = intPart.length - 1;
      final String combined = '$intPart$fracPart'.replaceFirst(RegExp(r'0+$'), '');
      if (combined.length == 1) {
        mantissaA = combined;
      } else {
        mantissaA = '${combined[0]}.${combined.substring(1)}';
      }
      directionText = exponentN == 0
          ? 'No shift needed (already between 1 and 10)'
          : 'Shift decimal point $exponentN place(s) to the LEFT (+$exponentN)';

      final String expanded10 = _powerOf10Expanded(exponentN);
      final String prettyExpanded10 =
      exponentN <= 12 ? _formatWithSpaces(expanded10) : expanded10;
      method1FractionLaTeX = exponentN == 0
          ? "$clean = $mantissaA \\times 1 = \\mathbf{$mantissaA \\times 10^{0}}"
          : "$clean = $mantissaA \\times $prettyExpanded10 = \\mathbf{$mantissaA \\times 10^{$exponentN}}";
    } else {
      // 0 < Number < 1 -> move decimal point RIGHT past leading zeros to first non-zero digit
      int firstNonZero = 0;
      while (firstNonZero < fracPart.length && fracPart[firstNonZero] == '0') {
        firstNonZero++;
      }
      exponentN = -(firstNonZero + 1);
      final String sigDigits =
      fracPart.substring(firstNonZero).replaceFirst(RegExp(r'0+$'), '');
      if (sigDigits.length == 1) {
        mantissaA = sigDigits;
      } else {
        mantissaA = '${sigDigits[0]}.${sigDigits.substring(1)}';
      }
      final int shiftsRight = exponentN.abs();
      directionText =
      'Shift decimal point $shiftsRight place(s) to the RIGHT ($exponentN)';

      final String expanded10 = _powerOf10Expanded(shiftsRight);
      final String prettyExpanded10 =
      shiftsRight <= 12 ? _formatWithSpaces(expanded10) : expanded10;
      method1FractionLaTeX =
      "$clean = \\frac{$mantissaA}{$prettyExpanded10} = \\frac{$mantissaA}{10^{$shiftsRight}} = \\mathbf{$mantissaA \\times 10^{$exponentN}}";
    }

    final String signPrefix = isNeg ? '-' : '';
    final String finalStdLaTeX = "$signPrefix$mantissaA \\times 10^{$exponentN}";
    final String absExp10 = _powerOf10Expanded(exponentN.abs());

    // Build Powers-of-10 Reference & Shift Summary Table
    final String summaryTableLaTeX =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Original Number} & $signPrefix$clean \\\\ \\hline "
        "\\textbf{Coefficient } A \\; (1 \\le A < 10) & \\mathbf{$signPrefix$mantissaA} \\\\ \\hline "
        "\\textbf{Power of 10} & ${exponentN >= 0 ? '10^{$exponentN} = ${_formatWithSpaces(absExp10)}' : '\\frac{1}{10^{${exponentN.abs()}}} = \\frac{1}{${_formatWithSpaces(absExp10)}} = 10^{$exponentN}'} \\\\ \\hline "
        "\\textbf{Standard Form } (A \\times 10^n) & \\mathbf{$finalStdLaTeX} \\\\ \\hline "
        "\\end{array}";

    final List<String> workings = [
      "\\textbf{Problem: Express } $signPrefix$clean \\textbf{ in Standard Form } (A \\times 10^n, \\; 1 \\le A < 10)",
      "",
      "\\textbf{METHOD 1: Fraction \\& Power-of-10 Method}",
      "$signPrefix$method1FractionLaTeX",
      "",
      "\\textbf{METHOD 2: Decimal-Point Shift Counter}",
      "\\bullet \\text{ Identify the first non-zero digit to place the decimal point immediately after it: } A = \\mathbf{$signPrefix$mantissaA}",
      "\\bullet \\text{ Verify range: } 1 \\le $mantissaA < 10 \\quad \\checkmark",
      "\\bullet \\text{ Count decimal shifts: } \\text{$directionText}",
      "\\therefore \\; $signPrefix$clean = \\mathbf{$finalStdLaTeX}",
    ];

    final List<StandardFormStep> steps = [
      StandardFormStep(
        title: "Step 1: Recall the Definition of Standard Form (\$A \\times 10^n\$)",
        description:
        "• A number in standard form is written as \$A \\times 10^n\$, where \$1 \\le A < 10\$ and \$n\$ is a positive, zero, or negative integer.",
        mathLinesLaTeX: [
          "\\text{Standard Form} = A \\times 10^n \\quad (1 \\le A < 10)",
        ],
      ),
      StandardFormStep(
        title: "Step 2 (Method 1): Express Using Powers of 10 & Fractions",
        description: exponentN >= 0
            ? "• Rewrite \$$signPrefix$clean\$ as a product of \$$signPrefix$mantissaA\$ and \$10^{$exponentN} = $absExp10\$."
            : "• Rewrite \$$signPrefix$clean\$ as a fraction with denominator \$10^{${exponentN.abs()}} = $absExp10\$, then apply the negative index rule \$\\frac{1}{10^{${exponentN.abs()}}} = 10^{$exponentN}\$.",
        mathLinesLaTeX: ["$signPrefix$method1FractionLaTeX"],
      ),
      StandardFormStep(
        title: "Step 3 (Method 2): Verify by Counting Decimal-Point Shifts",
        description:
        "• Place the decimal point directly after the first non-zero digit to get \$A = $signPrefix$mantissaA\$ (check: \$1 \\le $mantissaA < 10\$).\n"
            "• $directionText → exponent \$n = $exponentN\$.",
        mathLinesLaTeX: [
          summaryTableLaTeX,
          "\\therefore \\; $signPrefix$clean = \\mathbf{$finalStdLaTeX}",
        ],
      ),
    ];

    return StandardFormResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Coefficient (A)": "$signPrefix$mantissaA",
        "Exponent (n)": "$exponentN",
        "Standard Form": "\\mathbf{$finalStdLaTeX}",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: StandardFormCanvasData(
        headerLaTeX:
        "\\text{Ordinary to Standard Form: } $signPrefix$clean = \\mathbf{$finalStdLaTeX}",
        subHeaderLaTeX: "\\text{$directionText}",
        card1Title: "Coefficient (A)",
        card1LaTeX: "$signPrefix$mantissaA",
        card2Title: "Power of 10",
        card2LaTeX: "10^{$exponentN}",
        card3Title: "Standard Form",
        card3LaTeX: "\\mathbf{$finalStdLaTeX}",
        mainBoxLaTeX: summaryTableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; $signPrefix$clean = \\mathbf{$finalStdLaTeX}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: STANDARD FORM (A × 10^n) -> ORDINARY FORM
  // ===========================================================================
  static StandardFormResult _solveStandardToOrdinary(
      String coeffStr, String expStr) {
    String cleanA = coeffStr.trim().replaceAll(',', '').replaceAll(' ', '');
    if (cleanA.isEmpty) {
      throw const FormatException(
        'Please enter the coefficient A (e.g. 3.16 or 4.746).',
      );
    }

    final bool isNeg = cleanA.startsWith('-');
    if (isNeg || cleanA.startsWith('+')) cleanA = cleanA.substring(1);

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(cleanA)) {
      throw FormatException("'$coeffStr' is not a valid decimal number.");
    }

    final int? n = int.tryParse(expStr.trim());
    if (n == null || n < -15 || n > 15) {
      throw const FormatException(
        'Please enter an integer exponent n between -15 and 15.',
      );
    }

    // Exact string-based decimal shift (zero floating-point inaccuracy!)
    final List<String> parts = cleanA.split('.');
    final String intDigits = parts[0];
    final String fracDigits = parts.length > 1 ? parts[1] : '';
    final String allDigits = '$intDigits$fracDigits';
    final int newDotPos = intDigits.length + n;

    String ordinaryStr;
    if (newDotPos <= 0) {
      final String leadingZeros = '0' * (-newDotPos);
      ordinaryStr = '0.$leadingZeros$allDigits';
    } else if (newDotPos >= allDigits.length) {
      final String trailingZeros = '0' * (newDotPos - allDigits.length);
      ordinaryStr = '$allDigits$trailingZeros';
    } else {
      ordinaryStr =
      '${allDigits.substring(0, newDotPos)}.${allDigits.substring(newDotPos)}';
    }

    // Clean unnecessary trailing zeros after decimal point if present
    if (ordinaryStr.contains('.')) {
      ordinaryStr = ordinaryStr.replaceFirst(RegExp(r'0+$'), '');
      if (ordinaryStr.endsWith('.')) {
        ordinaryStr = ordinaryStr.substring(0, ordinaryStr.length - 1);
      }
    } else {
      ordinaryStr = ordinaryStr.replaceFirst(RegExp(r'^0+'), '');
      if (ordinaryStr.isEmpty) ordinaryStr = '0';
    }

    final String signPrefix = isNeg ? '-' : '';
    final String givenStdLaTeX = "$signPrefix$cleanA \\times 10^{$n}";
    final String expanded10 = _powerOf10Expanded(n.abs());
    final String pretty10 =
    n.abs() <= 12 ? _formatWithSpaces(expanded10) : expanded10;

    String expansionStepLaTeX;
    String shiftExplain;
    if (n > 0) {
      expansionStepLaTeX =
      "$givenStdLaTeX = $signPrefix$cleanA \\times $pretty10 = \\mathbf{$signPrefix$ordinaryStr}";
      shiftExplain =
      'Since the exponent is positive (+$n), move the decimal point $n place(s) to the RIGHT, inserting trailing zeros where needed.';
    } else if (n < 0) {
      expansionStepLaTeX =
      "$givenStdLaTeX = \\frac{$signPrefix$cleanA}{10^{${n.abs()}}} = \\frac{$signPrefix$cleanA}{$pretty10} = \\mathbf{$signPrefix$ordinaryStr}";
      shiftExplain =
      'Since the exponent is negative ($n), divide by \$10^{${n.abs()}} = $expanded10\$ by moving the decimal point ${n.abs()} place(s) to the LEFT, inserting leading zeros after the decimal point.';
    } else {
      expansionStepLaTeX =
      "$givenStdLaTeX = $signPrefix$cleanA \\times 1 = \\mathbf{$signPrefix$ordinaryStr}";
      shiftExplain =
      'Since \$10^0 = 1\$, multiplying by \$10^0\$ leaves the number unchanged.';
    }

    final String summaryBox =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Standard Form} & $givenStdLaTeX \\\\ \\hline "
        "\\textbf{Power of 10 Meaning} & ${n >= 0 ? '10^{$n} = $pretty10' : '10^{$n} = \\frac{1}{10^{${n.abs()}}} = \\frac{1}{$pretty10}'} \\\\ \\hline "
        "\\textbf{Decimal Shift} & ${n > 0 ? '$n \\text{ place(s) RIGHT}' : (n < 0 ? '${n.abs()} \\text{ place(s) LEFT}' : '\\text{No shift (0 places)}')} \\\\ \\hline "
        "\\textbf{Ordinary Form} & \\mathbf{$signPrefix$ordinaryStr} \\\\ \\hline "
        "\\end{array}";

    return StandardFormResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Standard Form": givenStdLaTeX,
        "Power Expanded": n >= 0 ? pretty10 : "\\frac{1}{$pretty10}",
        "Ordinary Form": "\\mathbf{$signPrefix$ordinaryStr}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Express } $givenStdLaTeX \\textbf{ in Ordinary Form}",
        "",
        "\\textbf{Step 1: Expand the Power of 10}",
        n >= 0
            ? "10^{$n} = $pretty10"
            : "10^{$n} = \\frac{1}{10^{${n.abs()}}} = \\frac{1}{$pretty10}",
        "",
        "\\textbf{Step 2: Multiply / Divide \\& Shift the Decimal Point}",
        expansionStepLaTeX,
        "\\therefore \\; $givenStdLaTeX = \\mathbf{$signPrefix$ordinaryStr}",
      ],
      steps: [
        StandardFormStep(
          title: "Step 1: Interpret the Power of 10 (\$10^{$n}\$)",
          description: n > 0
              ? "• A positive power \$10^{$n}\$ means multiplying by \$$expanded10\$."
              : (n < 0
              ? "• A negative power \$10^{$n}\$ means dividing by \$10^{${n.abs()}} = $expanded10\$ (because \$10^{-k} = \\frac{1}{10^k}\$)."
              : "• By the zero-index law, \$10^0 = 1\$."),
          mathLinesLaTeX: [
            n >= 0
                ? "10^{$n} = $pretty10"
                : "10^{$n} = \\frac{1}{10^{${n.abs()}}} = \\frac{1}{$pretty10}",
          ],
        ),
        StandardFormStep(
          title: "Step 2: Shift the Decimal Point & Write the Ordinary Number",
          description: "• $shiftExplain",
          mathLinesLaTeX: [expansionStepLaTeX, summaryBox],
        ),
      ],
      canvasData: StandardFormCanvasData(
        headerLaTeX:
        "\\text{Standard to Ordinary Form: } $givenStdLaTeX = \\mathbf{$signPrefix$ordinaryStr}",
        subHeaderLaTeX: n >= 0
            ? "\\text{Positive exponent (+$n) } \\implies \\text{ shift decimal point $n place(s) RIGHT}"
            : "\\text{Negative exponent ($n) } \\implies \\text{ shift decimal point ${n.abs()} place(s) LEFT}",
        card1Title: "Coefficient",
        card1LaTeX: "$signPrefix$cleanA",
        card2Title: "Exponent",
        card2LaTeX: "10^{$n}",
        card3Title: "Ordinary Form",
        card3LaTeX: "\\mathbf{$signPrefix$ordinaryStr}",
        mainBoxLaTeX: summaryBox,
        bottomSummaryLaTeX:
        "\\therefore \\; $givenStdLaTeX = \\mathbf{$signPrefix$ordinaryStr}",
      ),
    );
  }

  // ===========================================================================
  // MODE 2: ARITHMETIC OPERATIONS IN STANDARD FORM (×, ÷, +, −)
  // ===========================================================================
  static StandardFormResult _solveStandardFormOperation(
      String a1Str,
      String n1Str,
      String a2Str,
      String n2Str,
      String op,
      ) {
    final double? a1 = double.tryParse(a1Str.trim());
    final int? n1 = int.tryParse(n1Str.trim());
    final double? a2 = double.tryParse(a2Str.trim());
    final int? n2 = int.tryParse(n2Str.trim());

    if (a1 == null || n1 == null || a2 == null || n2 == null) {
      throw const FormatException(
        'Please enter valid numbers for A₁, n₁, A₂, and n₂.',
      );
    }
    if (op == '÷' && a2 == 0) {
      throw const FormatException('Cannot divide by zero.');
    }

    final String sA1 = _cleanDouble(a1);
    final String sA2 = _cleanDouble(a2);
    final String opLaTeX = op == '×'
        ? '\\times'
        : (op == '÷' ? '\\div' : (op == '-' ? '-' : '+'));
    final String exprLaTeX = "($sA1 \\times 10^{$n1}) $opLaTeX ($sA2 \\times 10^{$n2})";

    double rawCoeff;
    int rawExp;
    final List<String> opStepsLaTeX = [];
    final List<String> opStepsPlain = [];

    if (op == '×') {
      rawCoeff = a1 * a2;
      rawExp = n1 + n2;
      opStepsLaTeX.addAll([
        "\\text{Group coefficients together and powers of 10 together:}",
        "= ($sA1 \\times $sA2) \\times (10^{$n1} \\times 10^{$n2})",
        "= ${_cleanDouble(rawCoeff)} \\times 10^{$n1 + ($n2)} = \\mathbf{${_cleanDouble(rawCoeff)} \\times 10^{$rawExp}}",
      ]);
      opStepsPlain.add(
        "• Multiply the coefficients (\$$sA1 \\times $sA2 = ${_cleanDouble(rawCoeff)}\$) and add the powers of 10 (\$10^{$n1} \\times 10^{$n2} = 10^{$rawExp}\$).",
      );
    } else if (op == '÷') {
      rawCoeff = a1 / a2;
      rawExp = n1 - n2;
      opStepsLaTeX.addAll([
        "\\text{Divide the coefficients and subtract the powers of 10:}",
        "= \\left(\\frac{$sA1}{$sA2}\\right) \\times \\left(\\frac{10^{$n1}}{10^{$n2}}\\right)",
        "= ${_cleanDouble(rawCoeff)} \\times 10^{$n1 - ($n2)} = \\mathbf{${_cleanDouble(rawCoeff)} \\times 10^{$rawExp}}",
      ]);
      opStepsPlain.add(
        "• Divide the coefficients (\$\\frac{$sA1}{$sA2} = ${_cleanDouble(rawCoeff)}\$) and subtract the exponents (\$10^{$n1 - ($n2)} = 10^{$rawExp}\$).",
      );
    } else {
      // Addition or Subtraction: match both terms to the higher power of 10
      final int highExp = math.max(n1, n2);
      final double adj1 = a1 * math.pow(10, n1 - highExp);
      final double adj2 = a2 * math.pow(10, n2 - highExp);
      rawCoeff = op == '+' ? (adj1 + adj2) : (adj1 - adj2);
      rawExp = highExp;

      opStepsLaTeX.addAll([
        "\\text{Rewrite both terms using the common power } 10^{$highExp}:",
        "\\bullet \\; $sA1 \\times 10^{$n1} = ${_cleanDouble(adj1)} \\times 10^{$highExp}",
        "\\bullet \\; $sA2 \\times 10^{$n2} = ${_cleanDouble(adj2)} \\times 10^{$highExp}",
        "\\text{Factor out } 10^{$highExp}: \\; (${_cleanDouble(adj1)} $opLaTeX ${_cleanDouble(adj2)}) \\times 10^{$highExp} = \\mathbf{${_cleanDouble(rawCoeff)} \\times 10^{$rawExp}}",
      ]);
      opStepsPlain.add(
        "• Match both terms to \$10^{$highExp}\$, then combine coefficients: \$(${_cleanDouble(adj1)} $opLaTeX ${_cleanDouble(adj2)}) \\times 10^{$highExp} = ${_cleanDouble(rawCoeff)} \\times 10^{$rawExp}\$.",
      );
    }

    // Re-normalize into strict Standard Form (1 ≤ A < 10)
    double normCoeff = rawCoeff;
    int normExp = rawExp;
    final List<String> normLinesLaTeX = [];
    String normPlain;

    if (normCoeff == 0) {
      normLinesLaTeX.add("\\text{Result is } 0.");
      normPlain = "• The result is 0.";
    } else {
      int shift = 0;
      while (normCoeff.abs() >= 10.0) {
        normCoeff /= 10.0;
        shift++;
      }
      while (normCoeff.abs() < 1.0) {
        normCoeff *= 10.0;
        shift--;
      }
      normExp += shift;

      if (shift != 0) {
        normLinesLaTeX.addAll([
          "\\text{Since } ${_cleanDouble(rawCoeff)} \\text{ is not between } 1 \\text{ and } 10, \\text{ adjust the decimal point:}",
          "${_cleanDouble(rawCoeff)} = ${_cleanDouble(normCoeff)} \\times 10^{$shift}",
          "\\therefore \\; (${_cleanDouble(normCoeff)} \\times 10^{$shift}) \\times 10^{$rawExp} = ${_cleanDouble(normCoeff)} \\times 10^{$shift + ($rawExp)} = \\mathbf{${_cleanDouble(normCoeff)} \\times 10^{$normExp}}",
        ]);
        normPlain =
        "• Re-normalize \$${_cleanDouble(rawCoeff)} = ${_cleanDouble(normCoeff)} \\times 10^{$shift}\$ and combine powers of 10 to get \$${_cleanDouble(normCoeff)} \\times 10^{$normExp}\$.";
      } else {
        normLinesLaTeX.add(
          "\\text{Coefficient } ${_cleanDouble(normCoeff)} \\text{ already satisfies } 1 \\le A < 10 \\quad \\checkmark",
        );
        normPlain =
        "• Coefficient \$${_cleanDouble(normCoeff)}\$ is already between 1 and 10, so no further adjustment is needed.";
      }
    }

    final String finalAnswerLaTeX = normCoeff == 0
        ? "0"
        : "${_cleanDouble(normCoeff)} \\times 10^{$normExp}";

    final String box =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Expression} & $exprLaTeX \\\\ \\hline "
        "\\textbf{Unnormalized Result} & ${_cleanDouble(rawCoeff)} \\times 10^{$rawExp} \\\\ \\hline "
        "\\textbf{Final Standard Form} & \\mathbf{$finalAnswerLaTeX} \\\\ \\hline "
        "\\end{array}";

    return StandardFormResult(
      mode: 2,
      finalAnswersLaTeX: {
        "Expression": exprLaTeX,
        "Standard Form Answer": "\\mathbf{$finalAnswerLaTeX}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Evaluate } $exprLaTeX \\textbf{ in Standard Form}",
        "",
        "\\textbf{Step 1: Perform the Operation}",
        ...opStepsLaTeX,
        "",
        "\\textbf{Step 2: Adjust to Strict Standard Form } (1 \\le A < 10)",
        ...normLinesLaTeX,
      ],
      steps: [
        StandardFormStep(
          title: "Step 1: Combine Coefficients & Powers of 10",
          description: opStepsPlain.join('\n'),
          mathLinesLaTeX: opStepsLaTeX,
        ),
        StandardFormStep(
          title: "Step 2: Verify \$1 \\le A < 10\$ (Re-Normalize if Needed)",
          description: normPlain,
          mathLinesLaTeX: [...normLinesLaTeX, box],
        ),
      ],
      canvasData: StandardFormCanvasData(
        headerLaTeX: "\\text{Standard Form Arithmetic: } $exprLaTeX",
        subHeaderLaTeX:
        "\\text{Final Standard Form: } \\mathbf{$finalAnswerLaTeX}",
        card1Title: "Operation",
        card1LaTeX: "\\text{$op}",
        card2Title: "Raw Result",
        card2LaTeX: "${_cleanDouble(rawCoeff)} \\times 10^{$rawExp}",
        card3Title: "Standard Form",
        card3LaTeX: "\\mathbf{$finalAnswerLaTeX}",
        mainBoxLaTeX: box,
        bottomSummaryLaTeX: "\\therefore \\; $exprLaTeX = \\mathbf{$finalAnswerLaTeX}",
      ),
    );
  }
}