import 'dart:math' as math;
import 'base10_to_other_models.dart';

class Base10ToOtherLogic {
  static const String _digits = '0123456789ABCDEF';

  // ===========================================================================
  // CURATED EXAMINATION & PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<Base10ToOtherPreset> examPresets = [
    Base10ToOtherPreset(
      chipLabel: "Binary Practice: Convert 45₁₀ to Base 2",
      mode: 0,
      numberInput: "45",
      targetBaseInput: "2",
    ),
    Base10ToOtherPreset(
      chipLabel: "WAEC Standard: Convert 134₁₀ to Base 5",
      mode: 0,
      numberInput: "134",
      targetBaseInput: "5",
    ),
    Base10ToOtherPreset(
      chipLabel: "Octal Conversion: Convert 259₁₀ to Base 8",
      mode: 0,
      numberInput: "259",
      targetBaseInput: "8",
    ),
    Base10ToOtherPreset(
      chipLabel: "Base 3 Practice: Convert 85₁₀ to Base 3",
      mode: 0,
      numberInput: "85",
      targetBaseInput: "3",
    ),
    Base10ToOtherPreset(
      chipLabel: "Duodecimal (Base 12): Convert 310₁₀ to Base 12",
      mode: 0,
      numberInput: "310",
      targetBaseInput: "12",
    ),
    Base10ToOtherPreset(
      chipLabel: "Hexadecimal (Base 16): Convert 428₁₀ to Base 16",
      mode: 0,
      numberInput: "428",
      targetBaseInput: "16",
    ),
    Base10ToOtherPreset(
      chipLabel: "Exact Binary Fraction: Convert 13.625₁₀ to Base 2",
      mode: 1,
      numberInput: "13.625",
      targetBaseInput: "2",
      precisionInput: "6",
    ),
    Base10ToOtherPreset(
      chipLabel: "Pure Decimal Fraction: Convert 0.375₁₀ to Base 2",
      mode: 1,
      numberInput: "0.375",
      targetBaseInput: "2",
      precisionInput: "6",
    ),
    Base10ToOtherPreset(
      chipLabel: "Base 5 Decimal: Convert 27.4₁₀ to Base 5",
      mode: 1,
      numberInput: "27.4",
      targetBaseInput: "5",
      precisionInput: "6",
    ),
    Base10ToOtherPreset(
      chipLabel: "Recurring Binary Fraction: Convert 5.3₁₀ to Base 2",
      mode: 1,
      numberInput: "5.3",
      targetBaseInput: "2",
      precisionInput: "6",
    ),
    Base10ToOtherPreset(
      chipLabel: "Octal Fraction: Convert 42.25₁₀ to Base 8",
      mode: 1,
      numberInput: "42.25",
      targetBaseInput: "8",
      precisionInput: "6",
    ),
    Base10ToOtherPreset(
      chipLabel: "Hex Fraction: Convert 175.5₁₀ to Base 16",
      mode: 1,
      numberInput: "175.5",
      targetBaseInput: "16",
      precisionInput: "6",
    ),
  ];

  static String _baseName(int b) {
    switch (b) {
      case 2:
        return 'Binary (Base 2)';
      case 3:
        return 'Ternary (Base 3)';
      case 4:
        return 'Quaternary (Base 4)';
      case 5:
        return 'Quinary (Base 5)';
      case 6:
        return 'Senary (Base 6)';
      case 7:
        return 'Septenary (Base 7)';
      case 8:
        return 'Octal (Base 8)';
      case 9:
        return 'Nonary (Base 9)';
      case 10:
        return 'Denary (Base 10)';
      case 11:
        return 'Undecimal (Base 11)';
      case 12:
        return 'Duodecimal (Base 12)';
      case 16:
        return 'Hexadecimal (Base 16)';
      default:
        return 'Base $b';
    }
  }

  static String _digitFor(int rem) => _digits[rem];

  static String _cleanDecimal(double v, {int maxDecimals = 8}) {
    String s = v.toStringAsFixed(maxDecimals);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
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

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static Base10ToOtherResult solve({
    required int mode,
    required String numberStr,
    required String targetBaseStr,
    String precisionStr = '6',
  }) {
    try {
      final String cleanNum = numberStr.trim().replaceAll(',', '');
      if (cleanNum.isEmpty) {
        throw const FormatException(
          'Please enter a Base 10 number to convert (e.g. 45 or 13.625).',
        );
      }

      final int? targetBase = int.tryParse(targetBaseStr.trim());
      if (targetBase == null || targetBase < 2 || targetBase > 16) {
        throw const FormatException(
          'Please enter a valid target base between 2 and 16.',
        );
      }

      if (targetBase == 10) {
        throw const FormatException(
          'The number is already in Base 10. Please choose another base between 2 and 16 (excluding 10).',
        );
      }

      final int precision =
      (int.tryParse(precisionStr.trim()) ?? 6).clamp(2, 10);

      // Auto-route to decimal solver if the user typed a decimal point in Mode 0
      if (mode == 1 || cleanNum.contains('.')) {
        return _solveDecimalConversion(cleanNum, targetBase, precision);
      } else {
        return _solveWholeNumberConversion(cleanNum, targetBase);
      }
    } catch (e) {
      return Base10ToOtherResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your input number and target base and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: WHOLE NUMBER CONVERSION (REPEATED DIVISION BY TARGET BASE)
  // ===========================================================================
  static Base10ToOtherResult _solveWholeNumberConversion(
      String rawNumber,
      int targetBase,
      ) {
    final int? parsed = int.tryParse(rawNumber);
    if (parsed == null) {
      throw FormatException(
        "'$rawNumber' is not a valid whole number in Base 10. If you want to convert a decimal number, include a decimal point (e.g. 13.625).",
      );
    }
    if (parsed < 0) {
      throw const FormatException(
        'Please enter a non-negative whole number (0 or greater).',
      );
    }
    if (parsed > 999999999999) {
      throw const FormatException(
        'Please enter a number up to 999,999,999,999 for clear step-by-step display.',
      );
    }

    final String bName = _baseName(targetBase);

    // Special case: 0
    if (parsed == 0) {
      final String ladder =
          "\\begin{array}{|c|c|c|} \\hline \\textbf{Base} & \\textbf{Division} & \\textbf{Remainder} \\\\ \\hline $targetBase & 0 \\div $targetBase = 0 & \\mathbf{0} \\\\ \\hline \\end{array}";
      return Base10ToOtherResult(
        mode: 0,
        finalAnswersLaTeX: {
          "Base 10 Input": "0_{10}",
          "Target Base": "\\text{$bName}",
          "Converted Answer": "\\mathbf{0_{$targetBase}}",
        },
        workingsLaTeX: [
          "\\textbf{Convert } 0_{10} \\textbf{ to Base } $targetBase:",
          "0 \\div $targetBase = 0 \\text{ remainder } 0",
          "\\therefore \\; 0_{10} = \\mathbf{0_{$targetBase}}",
        ],
        steps: [
          Base10ToOtherStep(
            title: "Step 1: Zero in Any Number Base",
            description:
            "• The number 0 remains 0 in every number base system.",
            mathLinesLaTeX: ["0_{10} = \\mathbf{0_{$targetBase}}"],
          ),
        ],
        canvasData: Base10ToOtherCanvasData(
          headerLaTeX:
          "\\text{Base 10 to $bName Conversion: } 0_{10} = 0_{$targetBase}",
          subHeaderLaTeX: "\\text{Zero has the same representation in all bases}",
          card1Title: "Base 10 Input",
          card1LaTeX: "0_{10}",
          card2Title: "Target Base",
          card2LaTeX: "$targetBase",
          card3Title: "Result",
          card3LaTeX: "\\mathbf{0_{$targetBase}}",
          mainBoxLaTeX: ladder,
          bottomSummaryLaTeX: "\\therefore \\; 0_{10} = \\mathbf{0_{$targetBase}}",
        ),
      );
    }

    // Repeated Division Steps
    final List<DivisionStepRow> rows = [];
    int current = parsed;
    while (current > 0) {
      final int q = current ~/ targetBase;
      final int r = current % targetBase;
      rows.add(DivisionStepRow(
        dividend: current,
        divisor: targetBase,
        quotient: q,
        remainder: r,
        digitChar: _digitFor(r),
      ));
      current = q;
    }

    final List<String> remaindersBottomToTop =
    rows.reversed.map((r) => r.digitChar).toList();
    final String convertedStr = remaindersBottomToTop.join();
    final bool usesLetters = rows.any((r) => r.remainder >= 10);

    // Step-by-step division explanations (no step skipped)
    final List<String> divisionLinesLaTeX = [];
    final List<String> divisionBulletsPlain = [];
    for (int i = 0; i < rows.length; i++) {
      final DivisionStepRow r = rows[i];
      final int product = r.quotient * r.divisor;
      final String letterNote = r.remainder >= 10
          ? " \\; (\\text{where } ${r.remainder} \\equiv \\mathbf{${r.digitChar}})"
          : "";
      final String letterNotePlain =
      r.remainder >= 10 ? " (written as ${r.digitChar} in Base $targetBase)" : "";

      divisionLinesLaTeX.add(
        "\\bullet \\text{ Division ${i + 1}: } ${r.dividend} \\div ${r.divisor} = \\mathbf{${r.quotient}} \\text{ remainder } \\mathbf{${r.remainder}}$letterNote \\quad \\left[\\text{since } ${r.divisor} \\times ${r.quotient} = $product \\text{ and } ${r.dividend} - $product = ${r.remainder}\\right]",
      );
      divisionBulletsPlain.add(
        "• Division ${i + 1}: ${r.dividend} ÷ ${r.divisor} = ${r.quotient} remainder ${r.remainder}$letterNotePlain (because ${r.divisor} × ${r.quotient} = $product, and ${r.dividend} − $product = ${r.remainder}).",
      );
    }

    // Build Repeated Division Ladder Table in KaTeX-safe LaTeX (no \cline)
    final StringBuffer ladderSb = StringBuffer();
    ladderSb.write(
      "\\begin{array}{|c|r|r|l|} \\hline \\textbf{Base} & \\textbf{Dividend} & \\textbf{Quotient} & \\textbf{Remainder } (\\uparrow \\text{ Read Up}) \\\\ \\hline ",
    );
    for (int i = 0; i < rows.length; i++) {
      final DivisionStepRow r = rows[i];
      final String remDisplay = r.remainder >= 10
          ? "\\mathbf{${r.remainder} \\; (${r.digitChar})}"
          : "\\mathbf{${r.remainder}}";
      final String startNote =
      i == rows.length - 1 ? " \\; \\longleftarrow \\text{Start (MSB)}" : "";
      ladderSb.write(
        "${r.divisor} & ${r.dividend} & ${r.quotient} & \\text{Rem } $remDisplay$startNote \\\\ \\hline ",
      );
    }
    ladderSb.write("\\end{array}");
    final String ladderTableLaTeX = ladderSb.toString();

    // Automatic Examination Verification Check (Expand back to Base 10)
    final List<String> checkTerms = [];
    final List<String> checkProducts = [];
    int checkSum = 0;
    final int len = convertedStr.length;
    for (int i = 0; i < len; i++) {
      final int power = len - 1 - i;
      final String ch = convertedStr[i];
      final int val = _digits.indexOf(ch);
      final int powVal = math.pow(targetBase, power).toInt();
      final int prod = val * powVal;
      checkSum += prod;
      checkTerms.add("($val \\times ${targetBase}^{$power})");
      checkProducts.add("$prod");
    }
    final List<String> verificationLinesLaTeX = [
      "${convertedStr}_{$targetBase} = ${checkTerms.join(' + ')}",
      "= ${checkProducts.join(' + ')} = \\mathbf{${checkSum}_{10}} \\quad \\checkmark \\; (\\text{Matches original } ${parsed}_{10}!)",
    ];

    final List<String> workings = [
      "\\textbf{Problem: Convert } ${parsed}_{10} \\textbf{ to $bName}",
      "",
      "\\textbf{Step 1: Repeatedly Divide by the Target Base ($targetBase) Until the Quotient is 0}",
      ...divisionLinesLaTeX,
      "",
      if (usesLetters) ...[
        "\\textbf{Note on Digits Above 9 in Base $targetBase:}",
        "10 = A, \\; 11 = B, \\; 12 = C, \\; 13 = D, \\; 14 = E, \\; 15 = F",
        "",
      ],
      "\\textbf{Step 2: Arrange in a Repeated Division Table}",
      ladderTableLaTeX,
      "",
      "\\textbf{Step 3: Read the Remainders from Bottom to Top (Most Significant Digit First)}",
      "\\text{Remainders (bottom to top): } ${remaindersBottomToTop.join(', \\; ')}",
      "\\therefore \\; ${parsed}_{10} = \\mathbf{${convertedStr}_{$targetBase}}",
      "",
      "\\textbf{Step 4: Verification Check (Expand Back to Base 10)}",
      ...verificationLinesLaTeX,
    ];

    final List<Base10ToOtherStep> steps = [
      Base10ToOtherStep(
        title: "Step 1: Understand the Repeated Division Rule",
        description:
        "• To convert any whole number from Base 10 to $bName, divide the number repeatedly by $targetBase.\n"
            "• At every step, record the whole-number quotient and the remainder (which must always be less than $targetBase).\n"
            "• Stop when the quotient becomes 0.",
        mathLinesLaTeX: [
          "\\text{Given: } ${parsed}_{10} \\longrightarrow \\text{Target Base: } $targetBase",
        ],
      ),
      Base10ToOtherStep(
        title: "Step 2: Perform Every Division Step-by-Step (No Step Skipped)",
        description: divisionBulletsPlain.join('\n'),
        mathLinesLaTeX: [
          ...divisionLinesLaTeX,
          if (usesLetters)
            "\\text{Letter Digit Key: } 10=A,\\; 11=B,\\; 12=C,\\; 13=D,\\; 14=E,\\; 15=F",
        ],
      ),
      Base10ToOtherStep(
        title:
        "Step 3: Read the Remainders Upwards (From Last Remainder to First)",
        description:
        "• Reading the remainders from bottom to top gives the digits: ${remaindersBottomToTop.join(', ')}.\n"
            "• Always write the base as a subscript so the number base is unmistakable: \$${convertedStr}_{$targetBase}\$.",
        mathLinesLaTeX: [
          ladderTableLaTeX,
          "\\therefore \\; ${parsed}_{10} = \\mathbf{${convertedStr}_{$targetBase}}",
        ],
      ),
      Base10ToOtherStep(
        title: "Step 4: Examination Self-Check (Convert Back to Base 10)",
        description:
        "• In an exam, you can immediately verify your answer by expanding \$${convertedStr}_{$targetBase}\$ back into Base 10 and checking that it equals \$${parsed}_{10}\$.",
        mathLinesLaTeX: verificationLinesLaTeX,
      ),
    ];

    return Base10ToOtherResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Original (Base 10)": "${parsed}_{10}",
        "Target Base": "\\text{$bName}",
        "Final Answer": "\\mathbf{${convertedStr}_{$targetBase}}",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: Base10ToOtherCanvasData(
        headerLaTeX:
        "\\text{Repeated Division Ladder: Convert } ${parsed}_{10} \\text{ to $bName}",
        subHeaderLaTeX:
        "\\text{Divide repeatedly by } $targetBase \\text{ and read remainders from bottom to top } (\\uparrow)",
        card1Title: "Base 10 Input",
        card1LaTeX: "${parsed}_{10}",
        card2Title: "Divisions Performed",
        card2LaTeX: "${rows.length} \\text{ steps}",
        card3Title: "Base $targetBase Result",
        card3LaTeX: "\\mathbf{${convertedStr}_{$targetBase}}",
        mainBoxLaTeX: ladderTableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; ${parsed}_{10} = \\mathbf{${convertedStr}_{$targetBase}} \\quad (\\text{Verified } \\checkmark)",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: BASE 10 DECIMAL / FRACTIONAL CONVERSION TO OTHER BASES
  // ===========================================================================
  static Base10ToOtherResult _solveDecimalConversion(
      String rawNumber,
      int targetBase,
      int precision,
      ) {
    final double? val = double.tryParse(rawNumber);
    if (val == null || val < 0) {
      throw FormatException(
        "'$rawNumber' is not a valid non-negative Base 10 decimal number (e.g. 13.625 or 0.375).",
      );
    }

    final List<String> splitParts = rawNumber.split('.');
    final int intPart =
    splitParts[0].isEmpty ? 0 : (int.tryParse(splitParts[0]) ?? 0);
    final String fracDigitsRaw =
    splitParts.length > 1 ? splitParts[1].replaceAll(RegExp(r'0+$'), '') : '';

    if (fracDigitsRaw.isEmpty) {
      return _solveWholeNumberConversion(intPart.toString(), targetBase);
    }

    final String bName = _baseName(targetBase);

    // PART A: Integer Part via Repeated Division
    final List<DivisionStepRow> intRows = [];
    String intConvertedStr = '0';
    final List<String> intWorkingsLaTeX = [];
    final List<String> intBulletsPlain = [];

    if (intPart == 0) {
      intWorkingsLaTeX.add(
        "\\text{Integer part is } 0 \\implies 0_{10} = \\mathbf{0_{$targetBase}}",
      );
      intBulletsPlain.add("• The whole-number part is 0, so it stays 0.");
    } else {
      int cur = intPart;
      while (cur > 0) {
        final int q = cur ~/ targetBase;
        final int r = cur % targetBase;
        intRows.add(DivisionStepRow(
          dividend: cur,
          divisor: targetBase,
          quotient: q,
          remainder: r,
          digitChar: _digitFor(r),
        ));
        cur = q;
      }
      intConvertedStr = intRows.reversed.map((r) => r.digitChar).join();
      for (int i = 0; i < intRows.length; i++) {
        final DivisionStepRow r = intRows[i];
        intWorkingsLaTeX.add(
          "\\bullet \\; ${r.dividend} \\div $targetBase = ${r.quotient} \\text{ rem } \\mathbf{${r.remainder}}${r.remainder >= 10 ? ' (${r.digitChar})' : ''}",
        );
        intBulletsPlain.add(
          "• ${r.dividend} ÷ $targetBase = ${r.quotient} remainder ${r.remainder}${r.remainder >= 10 ? ' (${r.digitChar})' : ''}",
        );
      }
      intWorkingsLaTeX.add(
        "\\text{Read remainders bottom-to-top } (\\uparrow): \\; ${intPart}_{10} = \\mathbf{${intConvertedStr}_{$targetBase}}",
      );
    }

    // PART B: Fractional Part via Exact Rational Repeated Multiplication
    // Represent 0.fracDigitsRaw as exact fraction fracNum / fracDen to avoid floating-point drift!
    int fracNum = int.parse(fracDigitsRaw);
    int fracDen = math.pow(10, fracDigitsRaw.length).toInt();
    final int initialG = _gcd(fracNum, fracDen);
    fracNum ~/= initialG;
    fracDen ~/= initialG;

    final List<FractionMultStepRow> multRows = [];
    final List<String> multWorkingsLaTeX = [];
    final List<String> multBulletsPlain = [];
    final Map<String, int> seenStates = {};

    bool terminated = false;
    bool recurring = false;
    int? recurringStartIndex;

    int curNum = fracNum;
    int curDen = fracDen;

    for (int step = 0; step < precision; step++) {
      if (curNum == 0) {
        terminated = true;
        break;
      }
      final String stateKey = '$curNum/$curDen';
      if (seenStates.containsKey(stateKey)) {
        recurring = true;
        recurringStartIndex = seenStates[stateKey];
        break;
      }
      seenStates[stateKey] = step;

      final double startDec = curNum / curDen;
      final String startStr = _cleanDecimal(startDec, maxDecimals: 6);

      final int prodNum = curNum * targetBase;
      final double prodDec = prodNum / curDen;
      final String prodStr = _cleanDecimal(prodDec, maxDecimals: 6);

      final int carry = prodNum ~/ curDen;
      int remNum = prodNum % curDen;
      int remDen = curDen;
      if (remNum != 0) {
        final int g = _gcd(remNum, remDen);
        remNum ~/= g;
        remDen ~/= g;
      }

      final double nextDec = remNum == 0 ? 0.0 : remNum / remDen;
      final String nextStr =
      remNum == 0 ? '0' : _cleanDecimal(nextDec, maxDecimals: 6);
      final String digitChar = _digitFor(carry);

      multRows.add(FractionMultStepRow(
        startFractionStr: startStr,
        targetBase: targetBase,
        productStr: prodStr,
        integerCarry: carry,
        digitChar: digitChar,
        nextFractionStr: nextStr,
      ));

      final String letterNote = carry >= 10 ? " (\\mathbf{$digitChar})" : "";
      multWorkingsLaTeX.add(
        "\\bullet \\text{ Step ${step + 1}: } $startStr \\times $targetBase = $prodStr \\implies \\text{Integer part} = \\mathbf{$carry}$letterNote, \\quad \\text{New fraction} = $nextStr",
      );
      multBulletsPlain.add(
        "• Step ${step + 1}: $startStr × $targetBase = $prodStr -> record integer $carry${carry >= 10 ? ' ($digitChar)' : ''}, remaining fraction = $nextStr.",
      );

      curNum = remNum;
      curDen = remDen;
      if (curNum == 0) {
        terminated = true;
        break;
      }
    }

    final String fracConvertedDigits =
    multRows.map((r) => r.digitChar).join();
    final String suffixDots = terminated ? '' : '\\dots';
    final String finalCombinedLaTeX =
        "{$intConvertedStr.$fracConvertedDigits$suffixDots}_{$targetBase}";

    // Build Visual Multiplication Table in LaTeX
    final StringBuffer tableSb = StringBuffer();
    tableSb.write(
      "\\begin{array}{|c|c|c|c|} \\hline "
          "\\textbf{Step} & \\textbf{Fraction} \\times $targetBase & \\textbf{Whole Digit } (\\downarrow) & \\textbf{Remaining Fraction} \\\\ \\hline ",
    );
    for (int i = 0; i < multRows.length; i++) {
      final FractionMultStepRow r = multRows[i];
      tableSb.write(
        "${i + 1} & ${r.startFractionStr} \\times $targetBase = ${r.productStr} & \\mathbf{${r.digitChar}} & ${r.nextFractionStr} \\\\ \\hline ",
      );
    }
    tableSb.write("\\end{array}");
    final String multTableLaTeX = tableSb.toString();

    final String statusNoteLaTeX = terminated
        ? "\\text{Exact terminating base-$targetBase fraction (remainder reached 0).}"
        : (recurring
        ? "\\text{Recurring base-$targetBase fraction (cycle repeats from digit ${(recurringStartIndex ?? 0) + 1}; shown to ${multRows.length} places).}"
        : "\\text{Non-terminating within $precision places (shown to $precision base-$targetBase places).}");

    final List<String> workings = [
      "\\textbf{Problem: Convert } ${rawNumber}_{10} \\textbf{ to $bName}",
      "\\text{Split into Whole Part and Fractional Part: } $rawNumber = $intPart + 0.$fracDigitsRaw",
      "",
      "\\textbf{Part A: Convert the Whole-Number Part ($intPart) by Repeated Division by $targetBase}",
      ...intWorkingsLaTeX,
      "",
      "\\textbf{Part B: Convert the Fractional Part (0.$fracDigitsRaw) by Repeated Multiplication by $targetBase}",
      ...multWorkingsLaTeX,
      multTableLaTeX,
      statusNoteLaTeX,
      "\\text{Read recorded whole digits top-to-bottom } (\\downarrow): \\; {0.$fracDigitsRaw}_{10} = \\mathbf{{0.$fracConvertedDigits$suffixDots}_{$targetBase}}",
      "",
      "\\textbf{Part C: Combine Whole Part and Fractional Part}",
      "${rawNumber}_{10} = ${intConvertedStr}_{$targetBase} + {0.$fracConvertedDigits$suffixDots}_{$targetBase} = \\mathbf{$finalCombinedLaTeX}",
    ];

    final List<Base10ToOtherStep> steps = [
      Base10ToOtherStep(
        title: "Step 1: Separate the Whole-Number Part and Fractional Part",
        description:
        "• Split $rawNumber into its whole-number part ($intPart) and its fractional part (0.$fracDigitsRaw).\n"
            "• The whole part is converted by repeated DIVISION by $targetBase (reading bottom-to-top ↑), while the fractional part is converted by repeated MULTIPLICATION by $targetBase (reading top-to-bottom ↓).",
        mathLinesLaTeX: [
          "${rawNumber}_{10} = $intPart + 0.$fracDigitsRaw",
        ],
      ),
      Base10ToOtherStep(
        title: "Step 2: Convert the Whole-Number Part ($intPart) to Base $targetBase",
        description: intBulletsPlain.join('\n'),
        mathLinesLaTeX: intWorkingsLaTeX,
      ),
      Base10ToOtherStep(
        title:
        "Step 3: Convert the Fractional Part (0.$fracDigitsRaw) by Repeated Multiplication",
        description:
        "• Multiply the fractional part by $targetBase at each step, peel off the whole-number digit before the decimal point, and continue multiplying the remaining fraction:\n"
            "${multBulletsPlain.join('\n')}",
        mathLinesLaTeX: [
          ...multWorkingsLaTeX,
          multTableLaTeX,
          statusNoteLaTeX,
        ],
      ),
      Base10ToOtherStep(
        title: "Step 4: Combine Both Parts Around the Base Point",
        description:
        "• Read the fractional digits from TOP to BOTTOM (↓): .$fracConvertedDigits.\n"
            "• Join the whole part (\$${intConvertedStr}_{$targetBase}\$) and fractional part (\${0.$fracConvertedDigits$suffixDots}_{$targetBase}\$) to obtain \$$finalCombinedLaTeX\$.",
        mathLinesLaTeX: [
          "\\therefore \\; ${rawNumber}_{10} = \\mathbf{$finalCombinedLaTeX}",
        ],
      ),
    ];

    return Base10ToOtherResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Whole Part": "${intPart}_{10} = ${intConvertedStr}_{$targetBase}",
        "Fractional Part":
        "{0.$fracDigitsRaw}_{10} = {0.$fracConvertedDigits$suffixDots}_{$targetBase}",
        "Final Answer": "\\mathbf{$finalCombinedLaTeX}",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: Base10ToOtherCanvasData(
        headerLaTeX:
        "\\text{Decimal Conversion to $bName: } ${rawNumber}_{10} = $intPart + 0.$fracDigitsRaw",
        subHeaderLaTeX:
        "\\text{Whole part: Divide } (\\uparrow) \\quad | \\quad \\text{Fractional part: Multiply by } $targetBase \\; (\\downarrow)",
        card1Title: "Whole Part",
        card1LaTeX: "${intConvertedStr}_{$targetBase}",
        card2Title: "Fractional Part",
        card2LaTeX: "{0.$fracConvertedDigits$suffixDots}_{$targetBase}",
        card3Title: "Combined Result",
        card3LaTeX: "\\mathbf{$finalCombinedLaTeX}",
        mainBoxLaTeX: multTableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; ${rawNumber}_{10} = \\mathbf{$finalCombinedLaTeX}",
      ),
    );
  }
}