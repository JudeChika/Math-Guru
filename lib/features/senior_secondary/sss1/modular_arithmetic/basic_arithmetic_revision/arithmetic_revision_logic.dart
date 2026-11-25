import 'dart:math' as math;
import 'arithmetic_revision_models.dart';

class ArithmeticRevisionLogic {
  // ===========================================================================
  // CURATED PRACTICE & EXAMINATION PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<ArithmeticRevPreset> examPresets = [
    ArithmeticRevPreset(
      chipLabel: "Decimal Addition: 16.13 + 2010 + 215.3",
      mode: 0,
      input1: "16.13, 2010, 215.3",
    ),
    ArithmeticRevPreset(
      chipLabel: "3-Term Decimals: 624.3 + 310.6 + 112.5",
      mode: 0,
      input1: "624.3, 310.6, 112.5",
    ),
    ArithmeticRevPreset(
      chipLabel: "Decimal Subtraction: 1826.00 − 338.12",
      mode: 1,
      input1: "1826.00 - 338.12",
    ),
    ArithmeticRevPreset(
      chipLabel: "Combined + / −: 7253 − 3564 + 1013",
      mode: 1,
      input1: "7253 - 3564 + 1013",
    ),
    ArithmeticRevPreset(
      chipLabel: "Long Multiplication: 3232 × 18",
      mode: 2,
      input1: "3232",
      input2: "18",
    ),
    ArithmeticRevPreset(
      chipLabel: "Decimal Multiplication: 281.6 × 11.9",
      mode: 2,
      input1: "281.6",
      input2: "11.9",
    ),
    ArithmeticRevPreset(
      chipLabel: "Exact Long Division: 32320 ÷ 80",
      mode: 3,
      input1: "32320",
      input2: "80",
    ),
    ArithmeticRevPreset(
      chipLabel: "Division to 2 d.p.: 2011 ÷ 101",
      mode: 3,
      input1: "2011",
      input2: "101",
    ),
    ArithmeticRevPreset(
      chipLabel: "Decimal Division (2 d.p.): 218.36 ÷ 30",
      mode: 3,
      input1: "218.36",
      input2: "30",
    ),
    ArithmeticRevPreset(
      chipLabel: "Compound Fraction: (1340 × 2110) ÷ 350",
      mode: 4,
      input1: "1340",
      input2: "2110",
      input3: "350",
      subOption: "mul_div",
    ),
    ArithmeticRevPreset(
      chipLabel: "Compound Difference: (1532.6 − 863.9) ÷ 300",
      mode: 4,
      input1: "1532.6",
      input2: "863.9",
      input3: "300",
      subOption: "sub_div",
    ),
    ArithmeticRevPreset(
      chipLabel: "Difference of Squares: (25² − 22²) ÷ 47",
      mode: 4,
      input1: "25",
      input2: "22",
      input3: "47",
      subOption: "diff_sq_div",
    ),
    ArithmeticRevPreset(
      chipLabel: "Difference of Squares: 215² − 185²",
      mode: 4,
      input1: "215",
      input2: "185",
      input3: "1",
      subOption: "diff_sq_div",
    ),
    ArithmeticRevPreset(
      chipLabel: "Total & Average Enrolment: 880, 728, 618",
      mode: 4,
      input1: "880, 728, 618",
      subOption: "total_avg",
    ),
  ];

  // ===========================================================================
  // FORMATTING HELPERS
  // ===========================================================================
  static String _cleanDouble(double v, {int maxDecimals = 6}) {
    if ((v - v.roundToDouble()).abs() < 1e-9) {
      return v.round().toString();
    }
    String s = v.toStringAsFixed(maxDecimals);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static int _decimalPlacesOf(String s) {
    final String clean = s.trim();
    if (!clean.contains('.')) return 0;
    return clean.split('.')[1].length;
  }

  static String _padToDecimals(String s, int decPlaces) {
    final double v = double.parse(s);
    if (decPlaces == 0) return v.round().toString();
    return v.toStringAsFixed(decPlaces);
  }

  static int _toScaledInt(String paddedStr, int decPlaces) {
    final String noDot = paddedStr.replaceAll('.', '');
    return int.parse(noDot);
  }

  static String _formatScaledInt(int scaledVal, int decPlaces) {
    if (decPlaces == 0) return '$scaledVal';
    final bool neg = scaledVal < 0;
    final String raw = scaledVal.abs().toString().padLeft(decPlaces + 1, '0');
    final int splitIdx = raw.length - decPlaces;
    return '${neg ? '-' : ''}${raw.substring(0, splitIdx)}.${raw.substring(splitIdx)}';
  }

  static String _columnName(int posFromRight, int decPlaces) {
    if (decPlaces > 0) {
      if (posFromRight < decPlaces) {
        final int place = decPlaces - posFromRight;
        if (place == 1) return 'Tenths (0.1)';
        if (place == 2) return 'Hundredths (0.01)';
        if (place == 3) return 'Thousandths (0.001)';
        return 'Decimal place $place';
      }
      final int wholePos = posFromRight - decPlaces;
      return _wholeColumnName(wholePos);
    }
    return _wholeColumnName(posFromRight);
  }

  static String _wholeColumnName(int wholePos) {
    switch (wholePos) {
      case 0:
        return 'Units (1)';
      case 1:
        return 'Tens (10)';
      case 2:
        return 'Hundreds (100)';
      case 3:
        return 'Thousands (1,000)';
      case 4:
        return 'Ten-Thousands';
      case 5:
        return 'Hundred-Thousands';
      default:
        return '10^$wholePos place';
    }
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static ArithmeticRevResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String input3 = '',
    String subOption = '',
  }) {
    try {
      if (mode == 0) {
        return _solveAddition(input1);
      } else if (mode == 1) {
        return _solveSubtractionOrCombined(input1);
      } else if (mode == 2) {
        return _solveLongMultiplication(input1, input2);
      } else if (mode == 3) {
        return _solveLongDivision(input1, input2);
      } else {
        return _solveCompound(input1, input2, input3, subOption);
      }
    } catch (e) {
      return ArithmeticRevResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your input numbers and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: COLUMN ADDITION (WHOLE & DECIMAL NUMBERS — ZERO SKIPPED STEPS)
  // ===========================================================================
  static ArithmeticRevResult _solveAddition(String rawList) {
    final List<String> tokens = rawList
        .replaceAll('+', ',')
        .replaceAll(RegExp(r'\band\b', caseSensitive: false), ',')
        .split(RegExp(r'[,;\n]+'))
        .map((s) => s.trim().replaceAll(' ', ''))
        .where((s) => s.isNotEmpty)
        .toList();

    if (tokens.length < 2) {
      throw const FormatException(
        'Please enter at least 2 numbers separated by commas or "+" (e.g. 16.13, 2010, 215.3).',
      );
    }

    int maxDec = 0;
    for (final String t in tokens) {
      final double? v = double.tryParse(t);
      if (v == null || v < 0) {
        throw FormatException("'$t' is not a valid non-negative number.");
      }
      final int d = _decimalPlacesOf(t);
      if (d > maxDec) maxDec = d;
    }
    if (maxDec > 4) maxDec = 4;

    final List<String> padded =
    tokens.map((t) => _padToDecimals(t, maxDec)).toList();
    final List<int> scaled =
    padded.map((p) => _toScaledInt(p, maxDec)).toList();
    final int sumScaled = scaled.fold(0, (a, b) => a + b);
    final String sumFormatted = _formatScaledInt(sumScaled, maxDec);
    final String sumClean = _cleanDouble(double.parse(sumFormatted));

    // Digit-by-digit column addition from right to left
    final List<String> noDotStrs =
    padded.map((p) => p.replaceAll('.', '')).toList();
    final int maxDigits =
    noDotStrs.map((s) => s.length).reduce((a, b) => a > b ? a : b);

    final List<String> colStepsLaTeX = [];
    final List<String> colStepsPlain = [];
    int carry = 0;

    for (int col = 0; col < maxDigits; col++) {
      final List<int> colDigits = [];
      for (final String s in noDotStrs) {
        final int idx = s.length - 1 - col;
        colDigits.add(idx >= 0 ? int.parse(s[idx]) : 0);
      }
      final int colSum = colDigits.fold(0, (a, b) => a + b) + carry;
      final int writeD = colSum % 10;
      final int nextCarry = colSum ~/ 10;
      final String colName = _columnName(col, maxDec);

      final String addExpr =
          '${colDigits.join(' + ')}${carry > 0 ? ' + $carry \\; (\\text{carry})' : ''}';
      final String carryNote = nextCarry > 0
          ? " \\implies \\text{write } \\mathbf{$writeD}, \\text{ carry } \\mathbf{$nextCarry}"
          : " \\implies \\text{write } \\mathbf{$writeD}";

      colStepsLaTeX.add(
        "\\bullet \\text{ $colName: } $addExpr = $colSum$carryNote",
      );
      colStepsPlain.add(
        "• $colName: ${colDigits.join(' + ')}${carry > 0 ? ' + $carry (carry)' : ''} = $colSum -> write $writeD${nextCarry > 0 ? ', carry $nextCarry' : ''}.",
      );
      carry = nextCarry;
    }
    if (carry > 0) {
      colStepsLaTeX.add(
        "\\bullet \\text{ Final carry: write down } \\mathbf{$carry} \\text{ in the leftmost column.}",
      );
      colStepsPlain.add("• Final carry: write down $carry on the left.");
    }

    // Build vertical aligned LaTeX array
    final StringBuffer arrSb = StringBuffer();
    arrSb.write("\\begin{array}{rr} ");
    for (int i = 0; i < padded.length; i++) {
      final String op = i == padded.length - 1 ? '+' : '';
      arrSb.write("$op & ${padded[i]} \\\\ ");
    }
    arrSb.write("\\hline & \\mathbf{$sumFormatted} \\\\ \\hline \\end{array}");
    final String verticalLayoutLaTeX = arrSb.toString();

    final String exprDisplay = tokens.join(' + ');

    return ArithmeticRevResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Expression": exprDisplay,
        "Exact Sum": "\\mathbf{$sumFormatted}",
        if (sumClean != sumFormatted) "Simplified": "\\mathbf{$sumClean}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Find the sum of } $exprDisplay",
        "",
        "\\textbf{Step 1: Align Decimal Points \\& Pad with Trailing Zeros ($maxDec d.p.)}",
        for (int i = 0; i < tokens.length; i++)
          "\\bullet \\; ${tokens[i]} \\longrightarrow \\mathbf{${padded[i]}}",
        "",
        "\\textbf{Step 2: Vertical Column Layout}",
        verticalLayoutLaTeX,
        "",
        "\\textbf{Step 3: Add Column by Column from Right to Left (Every Carry Shown)}",
        ...colStepsLaTeX,
        "\\therefore \\; $exprDisplay = \\mathbf{$sumFormatted}",
      ],
      steps: [
        ArithmeticRevStep(
          title: "Step 1: Align All Decimal Points & Pad Trailing Zeros",
          description: maxDec > 0
              ? "• The longest decimal has $maxDec decimal place(s). Rewrite every number with $maxDec decimal place(s) so tenths, hundredths, and units line up vertically."
              : "• Line up all whole numbers from the right (units under units, tens under tens, hundreds under hundreds).",
          mathLinesLaTeX: [
            for (int i = 0; i < tokens.length; i++)
              "${tokens[i]} = ${padded[i]}",
            verticalLayoutLaTeX,
          ],
        ),
        ArithmeticRevStep(
          title: "Step 2: Add Every Column from Right to Left",
          description: colStepsPlain.join('\n'),
          mathLinesLaTeX: colStepsLaTeX,
        ),
        ArithmeticRevStep(
          title: "Step 3: Place the Decimal Point & State the Final Sum",
          description:
          "• Bring the decimal point straight down into the answer row to get \$$sumFormatted\$.",
          mathLinesLaTeX: [
            "\\therefore \\; $exprDisplay = \\mathbf{$sumFormatted}",
          ],
        ),
      ],
      canvasData: ArithmeticRevCanvasData(
        headerLaTeX: "\\text{Column Addition: } $exprDisplay",
        subHeaderLaTeX:
        "\\text{Align decimal points vertically and add right-to-left with carries}",
        card1Title: "Terms Added",
        card1LaTeX: "${tokens.length} \\text{ numbers}",
        card2Title: "Decimal Places",
        card2LaTeX: "$maxDec \\text{ d.p.}",
        card3Title: "Total Sum",
        card3LaTeX: "\\mathbf{$sumFormatted}",
        mainBoxLaTeX: verticalLayoutLaTeX,
        bottomSummaryLaTeX: "\\therefore \\; $exprDisplay = \\mathbf{$sumFormatted}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: SUBTRACTION & COMBINED (+ / −) WITH EXPLICIT BORROWING
  // ===========================================================================
  static ArithmeticRevResult _solveSubtractionOrCombined(String rawExpr) {
    final String cleaned =
    rawExpr.trim().replaceAll('−', '-').replaceAll(' ', '');
    if (cleaned.isEmpty) {
      throw const FormatException(
        'Please enter a subtraction or combined expression (e.g. 1826.00 - 338.12 or 7253 - 3564 + 1013).',
      );
    }

    // Parse signed terms e.g. 7253 - 3564 + 1013
    final RegExp termReg = RegExp(r'([+-]?)(\d+(?:\.\d+)?)');
    final List<({int sign, String raw, double val})> terms = [];
    int pos = 0;
    for (final RegExpMatch m in termReg.allMatches(cleaned)) {
      if (m.group(0)!.isEmpty) continue;
      if (m.start != pos) {
        throw FormatException(
          "Unexpected character near '${cleaned.substring(pos)}'. Use numbers separated by + or -.",
        );
      }
      final int sgn = m.group(1) == '-' ? -1 : 1;
      final String numStr = m.group(2)!;
      terms.add((sign: sgn, raw: numStr, val: double.parse(numStr)));
      pos = m.end;
    }

    if (terms.length < 2 || pos != cleaned.length) {
      throw const FormatException(
        'Please enter at least 2 numbers separated by "-" or "+" (e.g. 1826.00 - 338.12).',
      );
    }

    int maxDec = 0;
    for (final t in terms) {
      final int d = _decimalPlacesOf(t.raw);
      if (d > maxDec) maxDec = d;
    }
    if (maxDec > 4) maxDec = 4;

    // If 3+ terms with both + and -, evaluate sequentially left-to-right showing every stage!
    if (terms.length > 2) {
      final List<String> stageWorkingsLaTeX = [];
      final List<String> stagePlain = [];
      int runningScaled =
          terms[0].sign * _toScaledInt(_padToDecimals(terms[0].raw, maxDec), maxDec);

      final StringBuffer exprSb = StringBuffer();
      for (int i = 0; i < terms.length; i++) {
        final String op = i == 0
            ? (terms[i].sign < 0 ? '-' : '')
            : (terms[i].sign < 0 ? ' - ' : ' + ');
        exprSb.write('$op${terms[i].raw}');
      }
      final String fullExpr = exprSb.toString();

      for (int i = 1; i < terms.length; i++) {
        final int nextScaled =
        _toScaledInt(_padToDecimals(terms[i].raw, maxDec), maxDec);
        final String prevStr = _formatScaledInt(runningScaled, maxDec);
        final String nextStr = _formatScaledInt(nextScaled, maxDec);
        final bool isSub = terms[i].sign < 0;
        runningScaled = isSub ? (runningScaled - nextScaled) : (runningScaled + nextScaled);
        final String resStr = _formatScaledInt(runningScaled, maxDec);

        stageWorkingsLaTeX.add(
          "\\bullet \\text{ Stage $i (${isSub ? 'Subtract' : 'Add'}): } $prevStr ${isSub ? '-' : '+'} $nextStr = \\mathbf{$resStr}",
        );
        stagePlain.add(
          "• Stage $i: \$$prevStr ${isSub ? '-' : '+'} $nextStr = $resStr\$",
        );
      }

      final String finalStr = _formatScaledInt(runningScaled, maxDec);
      final String summaryTable =
          "\\begin{array}{|l|r|} \\hline \\textbf{Expression} & $fullExpr \\\\ \\hline \\textbf{Final Answer} & \\mathbf{$finalStr} \\\\ \\hline \\end{array}";

      return ArithmeticRevResult(
        mode: 1,
        finalAnswersLaTeX: {
          "Expression": fullExpr,
          "Final Answer": "\\mathbf{$finalStr}",
        },
        workingsLaTeX: [
          "\\textbf{Problem: Simplify } $fullExpr",
          "",
          "\\textbf{Evaluate Left-to-Right Without Skipping Any Operation:}",
          ...stageWorkingsLaTeX,
          "\\therefore \\; $fullExpr = \\mathbf{$finalStr}",
        ],
        steps: [
          ArithmeticRevStep(
            title: "Step 1: Evaluate Combined Addition & Subtraction Left-to-Right",
            description: stagePlain.join('\n'),
            mathLinesLaTeX: stageWorkingsLaTeX,
          ),
          ArithmeticRevStep(
            title: "Step 2: State the Final Result",
            description: "• Combining all terms gives \$$finalStr\$.",
            mathLinesLaTeX: ["\\therefore \\; $fullExpr = \\mathbf{$finalStr}"],
          ),
        ],
        canvasData: ArithmeticRevCanvasData(
          headerLaTeX: "\\text{Combined Arithmetic: } $fullExpr",
          subHeaderLaTeX: "\\text{Work left-to-right step-by-step}",
          card1Title: "Terms",
          card1LaTeX: "${terms.length}",
          card2Title: "Operations",
          card2LaTeX: "${terms.length - 1}",
          card3Title: "Result",
          card3LaTeX: "\\mathbf{$finalStr}",
          mainBoxLaTeX: summaryTable,
          bottomSummaryLaTeX: "\\therefore \\; $fullExpr = \\mathbf{$finalStr}",
        ),
      );
    }

    // Standard 2-number subtraction (a - b) with explicit digit-by-digit borrowing!
    final String topPad = _padToDecimals(terms[0].raw, maxDec);
    final String botPad = _padToDecimals(terms[1].raw, maxDec);
    final int topScaled = _toScaledInt(topPad, maxDec);
    final int botScaled = _toScaledInt(botPad, maxDec);

    final bool negativeResult = topScaled < botScaled;
    final String biggerPad = negativeResult ? botPad : topPad;
    final String smallerPad = negativeResult ? topPad : botPad;
    final int diffScaled = (topScaled - botScaled).abs();
    final String absDiffStr = _formatScaledInt(diffScaled, maxDec);
    final String finalDiffStr = negativeResult ? '-$absDiffStr' : absDiffStr;

    // Digit-by-digit column subtraction with explicit borrowing
    final String topRawDigits = biggerPad.replaceAll('.', '');
    final String botRawDigits = smallerPad.replaceAll('.', '');
    final int maxLen = math.max(topRawDigits.length, botRawDigits.length);

    final List<int> topD =
    topRawDigits.padLeft(maxLen, '0').split('').map(int.parse).toList();
    final List<int> botD =
    botRawDigits.padLeft(maxLen, '0').split('').map(int.parse).toList();

    final List<String> borrowStepsLaTeX = [];
    final List<String> borrowStepsPlain = [];

    for (int col = 0; col < maxLen; col++) {
      final int idx = maxLen - 1 - col;
      final int t = topD[idx];
      final int b = botD[idx];
      final String colName = _columnName(col, maxDec);

      if (t < b) {
        int bIdx = idx - 1;
        while (bIdx >= 0 && topD[bIdx] == 0) {
          topD[bIdx] = 9;
          bIdx--;
        }
        topD[bIdx] -= 1;
        final int newT = t + 10;
        final int diff = newT - b;
        final bool cascaded = bIdx < idx - 1;
        borrowStepsLaTeX.add(
          "\\bullet \\text{ $colName: } $t < $b \\implies \\text{borrow } 1 \\text{ from left}${cascaded ? ' (across 0s)' : ''}: \\; ($t + 10) - $b = $newT - $b = \\mathbf{$diff}",
        );
        borrowStepsPlain.add(
          "• $colName: Since $t < $b, borrow 1 ten from the left -> ($t + 10) − $b = $newT − $b = $diff.",
        );
      } else {
        final int diff = t - b;
        borrowStepsLaTeX.add(
          "\\bullet \\text{ $colName: } $t - $b = \\mathbf{$diff}",
        );
        borrowStepsPlain.add("• $colName: $t − $b = $diff.");
      }
    }

    final String verticalLayoutLaTeX =
        "\\begin{array}{rr} & $biggerPad \\\\ - & $smallerPad \\\\ \\hline & \\mathbf{$absDiffStr} \\\\ \\hline \\end{array}";
    final String exprDisplay = "${terms[0].raw} - ${terms[1].raw}";

    return ArithmeticRevResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Expression": exprDisplay,
        "Difference": "\\mathbf{$finalDiffStr}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Simplify } $exprDisplay",
        if (negativeResult)
          "\\text{Since } ${terms[0].raw} < ${terms[1].raw}, \\text{ compute } $biggerPad - $smallerPad \\text{ and attach a minus sign.}",
        "",
        "\\textbf{Step 1: Align Decimal Points \\& Pad to $maxDec Decimal Place(s)}",
        verticalLayoutLaTeX,
        "",
        "\\textbf{Step 2: Subtract Column by Column from Right to Left (Every Borrow Shown)}",
        ...borrowStepsLaTeX,
        "\\therefore \\; $exprDisplay = \\mathbf{$finalDiffStr}",
      ],
      steps: [
        ArithmeticRevStep(
          title: "Step 1: Align Decimal Points & Pad Trailing Zeros",
          description:
          "• Write both numbers vertically with decimal points lined up (\$$biggerPad\$ above \$$smallerPad\$).",
          mathLinesLaTeX: [verticalLayoutLaTeX],
        ),
        ArithmeticRevStep(
          title: "Step 2: Subtract Every Column Right-to-Left with Borrowing",
          description: borrowStepsPlain.join('\n'),
          mathLinesLaTeX: borrowStepsLaTeX,
        ),
        ArithmeticRevStep(
          title: "Step 3: Verify by Reverse Addition",
          description:
          "• Check: \$$smallerPad + $absDiffStr = $biggerPad\$ — confirms the subtraction is 100% accurate.",
          mathLinesLaTeX: [
            "$smallerPad + $absDiffStr = $biggerPad \\quad \\checkmark",
            "\\therefore \\; $exprDisplay = \\mathbf{$finalDiffStr}",
          ],
        ),
      ],
      canvasData: ArithmeticRevCanvasData(
        headerLaTeX: "\\text{Column Subtraction: } $exprDisplay",
        subHeaderLaTeX:
        "\\text{Align decimal points vertically and borrow 10 whenever top digit < bottom digit}",
        card1Title: "Top Number",
        card1LaTeX: biggerPad,
        card2Title: "Subtracted",
        card2LaTeX: smallerPad,
        card3Title: "Difference",
        card3LaTeX: "\\mathbf{$finalDiffStr}",
        mainBoxLaTeX: verticalLayoutLaTeX,
        bottomSummaryLaTeX: "\\therefore \\; $exprDisplay = \\mathbf{$finalDiffStr}",
      ),
    );
  }

  // ===========================================================================
  // MODE 2: LONG MULTIPLICATION (WHOLE & DECIMAL — PARTIAL PRODUCTS SHOWN)
  // ===========================================================================
  static ArithmeticRevResult _solveLongMultiplication(String raw1, String raw2) {
    final String s1 = raw1.trim().replaceAll(',', '');
    final String s2 = raw2.trim().replaceAll(',', '');
    final double? v1 = double.tryParse(s1);
    final double? v2 = double.tryParse(s2);

    if (v1 == null || v2 == null || v1 < 0 || v2 < 0) {
      throw const FormatException(
        'Please enter two valid non-negative numbers to multiply (e.g. 3232 and 18, or 281.6 and 11.9).',
      );
    }

    final int d1 = _decimalPlacesOf(s1);
    final int d2 = _decimalPlacesOf(s2);
    final int totalDec = d1 + d2;

    final int int1 = int.parse(s1.replaceAll('.', ''));
    final int int2 = int.parse(s2.replaceAll('.', ''));
    final int prodInt = int1 * int2;
    final String finalProdStr = _formatScaledInt(prodInt, totalDec);
    final String finalProdClean = _cleanDouble(double.parse(finalProdStr));

    final String int2Str = int2.toString();
    final List<String> partialStrings = [];
    final List<String> partialWorkingsLaTeX = [];
    final List<String> partialPlain = [];

    for (int i = 0; i < int2Str.length; i++) {
      final int digit = int.parse(int2Str[int2Str.length - 1 - i]);
      final int rawPartial = int1 * digit;
      final int shiftedPartial = rawPartial * math.pow(10, i).toInt();
      partialStrings.add('$shiftedPartial');

      final int placeMult = math.pow(10, i).toInt();
      partialWorkingsLaTeX.add(
        "\\bullet \\text{ Row ${i + 1} (multiply by } $digit \\times $placeMult = ${digit * placeMult}\\text{): } $int1 \\times ${digit * placeMult} = \\mathbf{$shiftedPartial}",
      );
      partialPlain.add(
        "• Partial Product ${i + 1}: \$$int1 \\times $digit = $rawPartial\$${i > 0 ? ', shifted by $i zero(s) -> \$$shiftedPartial\$' : ''}.",
      );
    }

    final StringBuffer arrSb = StringBuffer();
    arrSb.write("\\begin{array}{rr} ");
    arrSb.write("& $int1 \\\\ ");
    arrSb.write("\\times & $int2 \\\\ \\hline ");
    if (partialStrings.length > 1) {
      for (int i = 0; i < partialStrings.length; i++) {
        final String pre = i == partialStrings.length - 1 ? '+' : '';
        arrSb.write("$pre & ${partialStrings[i]} \\\\ ");
      }
      arrSb.write("\\hline ");
    }
    arrSb.write("& \\mathbf{$prodInt} \\\\ \\hline \\end{array}");
    final String multLayoutLaTeX = arrSb.toString();

    return ArithmeticRevResult(
      mode: 2,
      finalAnswersLaTeX: {
        "Expression": "$s1 \\times $s2",
        "Integer Product": "$prodInt",
        "Final Answer": "\\mathbf{$finalProdClean}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Find the product } $s1 \\times $s2",
        if (totalDec > 0) ...[
          "\\textbf{Step 1: Temporarily Ignore Decimal Points \\& Count Decimal Places}",
          "\\bullet \\; $s1 \\text{ has } $d1 \\text{ d.p.}, \\quad $s2 \\text{ has } $d2 \\text{ d.p.} \\implies \\text{Total decimal places} = $d1 + $d2 = \\mathbf{$totalDec}",
          "\\text{Multiply as whole numbers: } $int1 \\times $int2",
          "",
        ],
        "\\textbf{Step ${totalDec > 0 ? 2 : 1}: Compute Every Partial Product Row}",
        multLayoutLaTeX,
        ...partialWorkingsLaTeX,
        "",
        "\\textbf{Step ${totalDec > 0 ? 3 : 2}: Add Partial Products${totalDec > 0 ? ' \\& Restore $totalDec Decimal Place(s)' : ''}}",
        if (partialStrings.length > 1)
          "${partialStrings.join(' + ')} = \\mathbf{$prodInt}",
        if (totalDec > 0)
          "\\text{Place the decimal point } $totalDec \\text{ digit(s) from the right: } $prodInt \\longrightarrow \\mathbf{$finalProdStr}",
        "\\therefore \\; $s1 \\times $s2 = \\mathbf{$finalProdClean}",
      ],
      steps: [
        if (totalDec > 0)
          ArithmeticRevStep(
            title: "Step 1: Count Total Decimal Places Before Multiplying",
            description:
            "• \$$s1\$ has $d1 decimal place(s) and \$$s2\$ has $d2 decimal place(s), giving \$$d1 + $d2 = $totalDec\$ total decimal places to restore at the end.",
            mathLinesLaTeX: [
              "\\text{Whole-number multiplication: } $int1 \\times $int2",
            ],
          ),
        ArithmeticRevStep(
          title:
          "Step ${totalDec > 0 ? 2 : 1}: Multiply Digit-by-Digit to Form Partial Products",
          description: partialPlain.join('\n'),
          mathLinesLaTeX: [multLayoutLaTeX, ...partialWorkingsLaTeX],
        ),
        ArithmeticRevStep(
          title:
          "Step ${totalDec > 0 ? 3 : 2}: Sum All Partial Products${totalDec > 0 ? ' & Place the Decimal Point' : ''}",
          description: totalDec > 0
              ? "• Adding the partial products gives \$$prodInt\$. Moving the decimal point $totalDec place(s) from the right gives \$$finalProdClean\$."
              : "• Adding all partial products gives \$$finalProdClean\$.",
          mathLinesLaTeX: [
            "\\therefore \\; $s1 \\times $s2 = \\mathbf{$finalProdClean}",
          ],
        ),
      ],
      canvasData: ArithmeticRevCanvasData(
        headerLaTeX: "\\text{Long Multiplication: } $s1 \\times $s2",
        subHeaderLaTeX: totalDec > 0
            ? "\\text{Multiply } $int1 \\times $int2 = $prodInt, \\text{ then restore } $totalDec \\text{ decimal place(s)}"
            : "\\text{Multiply by each digit of } $int2 \\text{ and add partial products}",
        card1Title: "Multiplicand",
        card1LaTeX: s1,
        card2Title: "Multiplier",
        card2LaTeX: s2,
        card3Title: "Product",
        card3LaTeX: "\\mathbf{$finalProdClean}",
        mainBoxLaTeX: multLayoutLaTeX,
        bottomSummaryLaTeX: "\\therefore \\; $s1 \\times $s2 = \\mathbf{$finalProdClean}",
      ),
    );
  }

  // ===========================================================================
  // MODE 3: LONG DIVISION (EXACT OR TO 2 DECIMAL PLACES — ZERO SKIPPED STEPS)
  // ===========================================================================
  static ArithmeticRevResult _solveLongDivision(String rawDividend, String rawDivisor) {
    final String s1 = rawDividend.trim().replaceAll(',', '');
    final String s2 = rawDivisor.trim().replaceAll(',', '');
    final double? dividend = double.tryParse(s1);
    final double? divisor = double.tryParse(s2);

    if (dividend == null || divisor == null || dividend < 0 || divisor <= 0) {
      throw const FormatException(
        'Please enter a non-negative dividend and a positive divisor (e.g. 32320 ÷ 80 or 2011 ÷ 101).',
      );
    }

    // Scale both by 10^maxDec so divisor is a whole integer
    final int d1 = _decimalPlacesOf(s1);
    final int d2 = _decimalPlacesOf(s2);
    final int scalePower = d2; // Only need divisor to be integer
    final double scaledDividend = dividend * math.pow(10, scalePower);
    final int intDivisor = (divisor * math.pow(10, scalePower)).round();

    final double exactQuotient = dividend / divisor;
    final String exactClean = _cleanDouble(exactQuotient, maxDecimals: 6);
    final String rounded2dp = exactQuotient.toStringAsFixed(2);
    final bool isExactInt =
        (exactQuotient - exactQuotient.roundToDouble()).abs() < 1e-9;

    // Perform step-by-step digit long division (up to 3 decimal places to show rounding to 2 d.p.)
    final String scaledStr = _cleanDouble(scaledDividend, maxDecimals: math.max(0, d1 - d2));
    final List<String> parts = scaledStr.split('.');
    final String wholePartStr = parts[0];
    final String fracPartStr = parts.length > 1 ? parts[1] : '';

    final List<String> divStepsLaTeX = [];
    final List<String> divStepsPlain = [];
    final StringBuffer tableSb = StringBuffer();
    tableSb.write(
      "\\begin{array}{|c|c|c|c|} \\hline "
          "\\textbf{Step} & \\textbf{Working Value} & \\textbf{Quotient Digit} & \\textbf{Remainder} \\\\ \\hline ",
    );

    int rem = 0;
    int stepNo = 1;
    final List<String> qWholeDigits = [];

    for (int i = 0; i < wholePartStr.length; i++) {
      final int digit = int.parse(wholePartStr[i]);
      final int working = rem * 10 + digit;
      final int qd = working ~/ intDivisor;
      final int prod = qd * intDivisor;
      final int nextRem = working - prod;
      qWholeDigits.add('$qd');

      divStepsLaTeX.add(
        "\\bullet \\text{ Step $stepNo (bring down $digit): } $working \\div $intDivisor = \\mathbf{$qd} \\quad ($working - $prod = \\mathbf{$nextRem})",
      );
      divStepsPlain.add(
        "• Step $stepNo (bring down $digit): $working ÷ $intDivisor = $qd (since $qd × $intDivisor = $prod), remainder = $working − $prod = $nextRem.",
      );
      tableSb.write(
        "$stepNo & $working & \\mathbf{$qd} \\; ($qd \\times $intDivisor = $prod) & \\mathbf{$nextRem} \\\\ \\hline ",
      );
      rem = nextRem;
      stepNo++;
    }

    // Continue into decimal places if remainder > 0 or dividend has decimal digits
    final List<String> qFracDigits = [];
    int fracIdx = 0;
    while ((rem > 0 || fracIdx < fracPartStr.length) && qFracDigits.length < 3) {
      final int digit =
      fracIdx < fracPartStr.length ? int.parse(fracPartStr[fracIdx]) : 0;
      final int working = rem * 10 + digit;
      final int qd = working ~/ intDivisor;
      final int prod = qd * intDivisor;
      final int nextRem = working - prod;
      qFracDigits.add('$qd');

      divStepsLaTeX.add(
        "\\bullet \\text{ Decimal Step ${fracIdx + 1} (bring down $digit): } $working \\div $intDivisor = \\mathbf{$qd} \\quad ($working - $prod = \\mathbf{$nextRem})",
      );
      divStepsPlain.add(
        "• Decimal place ${fracIdx + 1}: $working ÷ $intDivisor = $qd ($qd × $intDivisor = $prod), remainder = $nextRem.",
      );
      tableSb.write(
        "$stepNo \\text{ (dec)} & $working & \\mathbf{$qd} \\; ($qd \\times $intDivisor = $prod) & \\mathbf{$nextRem} \\\\ \\hline ",
      );
      rem = nextRem;
      fracIdx++;
      stepNo++;
    }
    tableSb.write("\\end{array}");
    final String divTableLaTeX = tableSb.toString();

    final String qWholeClean =
    qWholeDigits.join().replaceFirst(RegExp(r'^0+'), '');
    final String qDisplay = (qWholeClean.isEmpty ? '0' : qWholeClean) +
        (qFracDigits.isEmpty ? '' : '.${qFracDigits.join()}');

    return ArithmeticRevResult(
      mode: 3,
      finalAnswersLaTeX: {
        "Fraction Form": "\\frac{$s1}{$s2}",
        "Quotient": "\\mathbf{$exactClean}",
        if (!isExactInt) "Rounded (2 d.p.)": "\\mathbf{$rounded2dp}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Divide } $s1 \\textbf{ by } $s2 \\quad \\left(\\frac{$s1}{$s2}\\right)",
        if (scalePower > 0)
          "\\text{Multiply numerator and denominator by } ${math.pow(10, scalePower).toInt()} \\text{ to make the divisor a whole number: } \\frac{$scaledStr}{$intDivisor}",
        "",
        "\\textbf{Step 1: Execute Long Division Digit-by-Digit}",
        divTableLaTeX,
        ...divStepsLaTeX,
        "",
        "\\textbf{Step 2: Final Quotient${!isExactInt ? ' \\& Rounding to 2 Decimal Places' : ''}}",
        "\\frac{$s1}{$s2} = \\mathbf{$qDisplay}${rem > 0 ? '\\dots' : ''}",
        if (!isExactInt)
          "\\therefore \\; \\frac{$s1}{$s2} \\approx \\mathbf{$rounded2dp} \\quad (\\text{to 2 d.p.})",
      ],
      steps: [
        ArithmeticRevStep(
          title: "Step 1: Set Up the Long Division (\$\\frac{$s1}{$s2}\$)",
          description: scalePower > 0
              ? "• Multiply both dividend and divisor by \$${math.pow(10, scalePower).toInt()}\$ so the divisor is a whole number ($intDivisor)."
              : "• Divide $s1 by $s2 digit-by-digit from left to right, writing every quotient digit and remainder.",
          mathLinesLaTeX: [divTableLaTeX],
        ),
        ArithmeticRevStep(
          title: "Step 2: Perform Every Bring-Down, Multiply & Subtract Cycle",
          description: divStepsPlain.join('\n'),
          mathLinesLaTeX: divStepsLaTeX,
        ),
        ArithmeticRevStep(
          title: "Step 3: State Exact & 2 Decimal Places Answer",
          description: isExactInt
              ? "• The division terminates cleanly with remainder 0, giving \$$exactClean\$."
              : "• Looking at the 3rd decimal digit of \$$qDisplay\$ gives \$$rounded2dp\$ (correct to 2 decimal places).",
          mathLinesLaTeX: [
            "\\therefore \\; \\frac{$s1}{$s2} = \\mathbf{${isExactInt ? exactClean : '$rounded2dp \\; (\\text{to 2 d.p.})'}}",
          ],
        ),
      ],
      canvasData: ArithmeticRevCanvasData(
        headerLaTeX: "\\text{Long Division: } \\frac{$s1}{$s2}",
        subHeaderLaTeX: isExactInt
            ? "\\text{Exact quotient with zero remainder: } \\mathbf{$exactClean}"
            : "\\text{Quotient to 3 d.p.: } $qDisplay \\implies \\mathbf{$rounded2dp} \\text{ (to 2 d.p.)}",
        card1Title: "Dividend",
        card1LaTeX: s1,
        card2Title: "Divisor",
        card2LaTeX: s2,
        card3Title: isExactInt ? "Exact Quotient" : "Answer (2 d.p.)",
        card3LaTeX: "\\mathbf{${isExactInt ? exactClean : rounded2dp}}",
        mainBoxLaTeX: divTableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; \\frac{$s1}{$s2} = \\mathbf{${isExactInt ? exactClean : '$rounded2dp \\; (2\\text{ d.p.})'}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 4: COMPOUND EXPRESSIONS, DIFFERENCE OF TWO SQUARES & TOTAL/AVERAGE
  // ===========================================================================
  static ArithmeticRevResult _solveCompound(
      String in1,
      String in2,
      String in3,
      String subOption,
      ) {
    final String kind = subOption.isEmpty ? 'mul_div' : subOption;

    if (kind == 'total_avg') {
      final List<String> items = in1
          .split(RegExp(r'[,;\n]+'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (items.length < 2) {
        throw const FormatException(
          'Enter at least 2 numbers separated by commas (e.g. 880, 728, 618).',
        );
      }
      final List<double> vals = items.map((s) => double.parse(s)).toList();
      final double total = vals.fold(0.0, (a, b) => a + b);
      final double avg = total / vals.length;
      final String totalStr = _cleanDouble(total);
      final String avgStr = _cleanDouble(avg, maxDecimals: 2);

      final String box =
          "\\begin{array}{|l|c|} \\hline \\textbf{Total Sum} & ${items.join(' + ')} = \\mathbf{$totalStr} \\\\ \\hline \\textbf{Average (Mean)} & \\frac{$totalStr}{${vals.length}} = \\mathbf{$avgStr} \\\\ \\hline \\end{array}";

      return ArithmeticRevResult(
        mode: 4,
        finalAnswersLaTeX: {
          "Total": "\\mathbf{$totalStr}",
          "Count": "${vals.length}",
          "Average": "\\frac{$totalStr}{${vals.length}} = \\mathbf{$avgStr}",
        },
        workingsLaTeX: [
          "\\textbf{Step 1: Calculate the Total}",
          "\\text{Total} = ${items.join(' + ')} = \\mathbf{$totalStr}",
          "",
          "\\textbf{Step 2: Calculate the Average}",
          "\\text{Average} = \\frac{\\text{Total}}{\\text{Number of items}} = \\frac{$totalStr}{${vals.length}} = \\mathbf{$avgStr}",
        ],
        steps: [
          ArithmeticRevStep(
            title: "Step 1: Add All Values Together for the Total",
            description: "• Add all ${vals.length} values: \$${items.join(' + ')} = $totalStr\$.",
            mathLinesLaTeX: ["\\text{Total} = ${items.join(' + ')} = \\mathbf{$totalStr}"],
          ),
          ArithmeticRevStep(
            title: "Step 2: Divide the Total by ${vals.length} for the Average",
            description: "• Divide \$$totalStr\$ by ${vals.length} to obtain \$\\frac{$totalStr}{${vals.length}} = $avgStr\$.",
            mathLinesLaTeX: [
              "\\text{Average} = \\frac{$totalStr}{${vals.length}} = \\mathbf{$avgStr}",
            ],
          ),
        ],
        canvasData: ArithmeticRevCanvasData(
          headerLaTeX: "\\text{Total \\& Average Calculation}",
          subHeaderLaTeX: "\\text{Total} = $totalStr, \\quad \\text{Average} = \\frac{$totalStr}{${vals.length}} = \\mathbf{$avgStr}",
          card1Title: "Items",
          card1LaTeX: "${vals.length}",
          card2Title: "Total",
          card2LaTeX: "\\mathbf{$totalStr}",
          card3Title: "Average",
          card3LaTeX: "\\mathbf{$avgStr}",
          mainBoxLaTeX: box,
          bottomSummaryLaTeX: "\\therefore \\; \\text{Total} = $totalStr, \\quad \\text{Average} = \\mathbf{$avgStr}",
        ),
      );
    }

    final double? a = double.tryParse(in1.trim());
    final double? b = double.tryParse(in2.trim());
    final double? c = double.tryParse(in3.trim().isEmpty ? '1' : in3.trim());
    if (a == null || b == null || c == null || c == 0) {
      throw const FormatException(
        'Please enter valid numbers for A, B, and non-zero divisor C.',
      );
    }

    final String sa = _cleanDouble(a);
    final String sb = _cleanDouble(b);
    final String sc = _cleanDouble(c);

    if (kind == 'diff_sq_div') {
      // (a^2 - b^2) / c using Difference of Two Squares: (a - b)(a + b) / c
      final double diff = a - b;
      final double sum = a + b;
      final double numVal = diff * sum;
      final double res = numVal / c;
      final String sDiff = _cleanDouble(diff);
      final String sSum = _cleanDouble(sum);
      final String sNum = _cleanDouble(numVal);
      final String sRes = _cleanDouble(res, maxDecimals: 4);
      final bool hasDiv = (c - 1.0).abs() > 1e-9;

      final String exprLaTeX =
      hasDiv ? "\\frac{${sa}^2 - ${sb}^2}{$sc}" : "${sa}^2 - ${sb}^2";
      final String box =
          "\\begin{array}{|l|c|} \\hline \\textbf{Identity Used} & a^2 - b^2 = (a - b)(a + b) \\\\ \\hline \\textbf{Factorised Numerator} & ($sa - $sb)($sa + $sb) = ($sDiff)($sSum) = $sNum \\\\ \\hline \\textbf{Final Answer} & \\mathbf{$sRes} \\\\ \\hline \\end{array}";

      return ArithmeticRevResult(
        mode: 4,
        finalAnswersLaTeX: {
          "Expression": exprLaTeX,
          "Factorised Form": "($sDiff)($sSum)${hasDiv ? ' \\div $sc' : ''}",
          "Final Answer": "\\mathbf{$sRes}",
        },
        workingsLaTeX: [
          "\\textbf{Problem: Simplify } $exprLaTeX",
          "",
          "\\textbf{Step 1: Apply the Difference of Two Squares Identity } a^2 - b^2 = (a - b)(a + b)",
          "${sa}^2 - ${sb}^2 = ($sa - $sb)($sa + $sb)",
          "= ($sDiff) \\times ($sSum) = \\mathbf{$sNum}",
          if (hasDiv) ...[
            "",
            "\\textbf{Step 2: Divide by $sc}",
            "\\frac{$sNum}{$sc} = \\mathbf{$sRes}",
          ],
          "\\therefore \\; $exprLaTeX = \\mathbf{$sRes}",
        ],
        steps: [
          ArithmeticRevStep(
            title: "Step 1: Factorise Using \$a^2 - b^2 = (a - b)(a + b)\$",
            description:
            "• Instead of squaring large numbers directly, apply the difference of two squares: \$${sa}^2 - ${sb}^2 = ($sa - $sb)($sa + $sb) = ($sDiff)($sSum)\$.",
            mathLinesLaTeX: [
              "${sa}^2 - ${sb}^2 = ($sa - $sb)($sa + $sb) = $sDiff \\times $sSum = \\mathbf{$sNum}",
            ],
          ),
          if (hasDiv)
            ArithmeticRevStep(
              title: "Step 2: Divide by \$$sc\$ (Notice Any Common Factor!)",
              description:
              "• Divide \$$sNum\$ by \$$sc\$ to obtain \$\\frac{$sNum}{$sc} = $sRes\$.",
              mathLinesLaTeX: ["\\frac{$sNum}{$sc} = \\mathbf{$sRes}"],
            ),
        ],
        canvasData: ArithmeticRevCanvasData(
          headerLaTeX: "\\text{Difference of Two Squares: } $exprLaTeX",
          subHeaderLaTeX: "$exprLaTeX = ${hasDiv ? '\\frac{($sDiff)($sSum)}{$sc}' : '($sDiff)($sSum)'} = \\mathbf{$sRes}",
          card1Title: "a − b",
          card1LaTeX: sDiff,
          card2Title: "a + b",
          card2LaTeX: sSum,
          card3Title: "Final Answer",
          card3LaTeX: "\\mathbf{$sRes}",
          mainBoxLaTeX: box,
          bottomSummaryLaTeX: "\\therefore \\; $exprLaTeX = \\mathbf{$sRes}",
        ),
      );
    }

    // mul_div: (a * b) / c  OR  sub_div: (a - b) / c
    final bool isMul = kind == 'mul_div';
    final double numVal = isMul ? (a * b) : (a - b);
    final double res = numVal / c;
    final String sNum = _cleanDouble(numVal);
    final String sRes = _cleanDouble(res, maxDecimals: 4);
    final String sRes2dp = res.toStringAsFixed(2);
    final String opSym = isMul ? '\\times' : '-';
    final String exprLaTeX = "\\frac{$sa $opSym $sb}{$sc}";
    final String box =
        "\\begin{array}{|l|c|} \\hline \\textbf{Step 1 (Numerator)} & $sa $opSym $sb = \\mathbf{$sNum} \\\\ \\hline \\textbf{Step 2 (Divide by $sc)} & \\frac{$sNum}{$sc} = \\mathbf{$sRes} \\\\ \\hline \\textbf{To 2 d.p.} & \\mathbf{$sRes2dp} \\\\ \\hline \\end{array}";

    return ArithmeticRevResult(
      mode: 4,
      finalAnswersLaTeX: {
        "Expression": exprLaTeX,
        "Numerator": sNum,
        "Result (2 d.p.)": "\\mathbf{$sRes2dp} \\; (\\text{Exact: } $sRes)",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Simplify } $exprLaTeX",
        "",
        "\\textbf{Step 1: Evaluate the Numerator First}",
        "$sa $opSym $sb = \\mathbf{$sNum}",
        "",
        "\\textbf{Step 2: Divide the Numerator by the Denominator ($sc)}",
        "\\frac{$sNum}{$sc} = $sRes \\approx \\mathbf{$sRes2dp} \\; (\\text{to 2 d.p.})",
      ],
      steps: [
        ArithmeticRevStep(
          title: "Step 1: Simplify the Numerator (\$$sa $opSym $sb\$)",
          description:
          "• First evaluate the numerator completely: \$$sa $opSym $sb = $sNum\$.",
          mathLinesLaTeX: ["$sa $opSym $sb = \\mathbf{$sNum}"],
        ),
        ArithmeticRevStep(
          title: "Step 2: Divide by the Denominator (\$$sc\$)",
          description:
          "• Divide \$$sNum\$ by \$$sc\$ to obtain \$\\frac{$sNum}{$sc} = $sRes\$, which rounds to \$$sRes2dp\$ (2 d.p.).",
          mathLinesLaTeX: [
            "\\frac{$sNum}{$sc} = $sRes \\approx \\mathbf{$sRes2dp} \\; (2\\text{ d.p.})",
          ],
        ),
      ],
      canvasData: ArithmeticRevCanvasData(
        headerLaTeX: "\\text{Compound Expression: } $exprLaTeX",
        subHeaderLaTeX: "\\text{Evaluate numerator first, then divide by denominator}",
        card1Title: "Numerator",
        card1LaTeX: sNum,
        card2Title: "Denominator",
        card2LaTeX: sc,
        card3Title: "Answer (2 d.p.)",
        card3LaTeX: "\\mathbf{$sRes2dp}",
        mainBoxLaTeX: box,
        bottomSummaryLaTeX: "\\therefore \\; $exprLaTeX \\approx \\mathbf{$sRes2dp} \\; (2\\text{ d.p.})",
      ),
    );
  }
}