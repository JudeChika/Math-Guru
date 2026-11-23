import 'dart:math' as math;
import 'other_to_base10_models.dart';

class OtherToBase10Logic {
  static const String _digits = '0123456789ABCDEF';

  // ===========================================================================
  // CURATED EXAMINATION & PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<OtherToBase10Preset> examPresets = [
    OtherToBase10Preset(
      chipLabel: "Binary to Base 10: Convert 11011₂ to Base 10",
      mode: 0,
      numberInput: "11011",
      sourceBaseInput: "2",
    ),
    OtherToBase10Preset(
      chipLabel: "WAEC Standard: Convert 234₅ to Base 10",
      mode: 0,
      numberInput: "234",
      sourceBaseInput: "5",
    ),
    OtherToBase10Preset(
      chipLabel: "Octal to Base 10: Convert 472₈ to Base 10",
      mode: 0,
      numberInput: "472",
      sourceBaseInput: "8",
    ),
    OtherToBase10Preset(
      chipLabel: "Base 3 Practice: Convert 2102₃ to Base 10",
      mode: 0,
      numberInput: "2102",
      sourceBaseInput: "3",
    ),
    OtherToBase10Preset(
      chipLabel: "Hexadecimal to Base 10: Convert 2A7₁₆ to Base 10",
      mode: 0,
      numberInput: "2A7",
      sourceBaseInput: "16",
    ),
    OtherToBase10Preset(
      chipLabel: "Duodecimal (Base 12): Convert 1B4₁₂ to Base 10",
      mode: 0,
      numberInput: "1B4",
      sourceBaseInput: "12",
    ),
    OtherToBase10Preset(
      chipLabel: "WAEC Bridge Exam: Convert 234₅ to Base 8",
      mode: 1,
      numberInput: "234",
      sourceBaseInput: "5",
      targetBaseInput: "8",
    ),
    OtherToBase10Preset(
      chipLabel: "NECO Bridge Exam: Convert 101101₂ to Base 5",
      mode: 1,
      numberInput: "101101",
      sourceBaseInput: "2",
      targetBaseInput: "5",
    ),
    OtherToBase10Preset(
      chipLabel: "Base 7 to Base 4: Convert 561₇ to Base 4",
      mode: 1,
      numberInput: "561",
      sourceBaseInput: "7",
      targetBaseInput: "4",
    ),
    OtherToBase10Preset(
      chipLabel: "Octal to Binary: Convert 75₈ to Base 2",
      mode: 1,
      numberInput: "75",
      sourceBaseInput: "8",
      targetBaseInput: "2",
    ),
  ];

  static String _validDigitsList(int base) {
    final List<String> allowed =
    List.generate(base, (int i) => _digits[i]);
    if (allowed.length <= 1) return allowed.join();
    return '${allowed.sublist(0, allowed.length - 1).join(', ')} and ${allowed.last}';
  }

  static List<int> _parseAndValidateDigits(String rawNum, int sourceBase) {
    final String clean = rawNum.trim().toUpperCase().replaceAll(' ', '');
    if (clean.isEmpty) {
      throw const FormatException(
        'Please enter a number to convert (e.g. 11011 or 234).',
      );
    }
    if (clean.contains('.')) {
      throw const FormatException(
        'This screen converts whole numbers. For numbers with decimal/base fractions (like 110.101₂), please use the "Decimal Fractions from Other Bases to Base 10" topic!',
      );
    }

    final List<int> vals = [];
    for (int i = 0; i < clean.length; i++) {
      final String ch = clean[i];
      final int idx = _digits.indexOf(ch);
      if (idx == -1 || idx >= sourceBase) {
        throw FormatException(
          "Invalid digit '$ch' for Base $sourceBase! In Base $sourceBase, every digit must be strictly less than $sourceBase (valid digits are only ${_validDigitsList(sourceBase)}).",
        );
      }
      vals.add(idx);
    }
    return vals;
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static OtherToBase10Result solve({
    required int mode,
    required String numberStr,
    required String sourceBaseStr,
    String targetBaseStr = '10',
  }) {
    try {
      final int? sourceBase = int.tryParse(sourceBaseStr.trim());
      if (sourceBase == null || sourceBase < 2 || sourceBase > 16) {
        throw const FormatException(
          'Please enter a valid source base between 2 and 16.',
        );
      }

      final String cleanNum = numberStr.trim().toUpperCase().replaceAll(' ', '');
      final List<int> digitValues =
      _parseAndValidateDigits(cleanNum, sourceBase);

      if (mode == 1) {
        final int? targetBase = int.tryParse(targetBaseStr.trim());
        if (targetBase == null || targetBase < 2 || targetBase > 16) {
          throw const FormatException(
            'Please enter a valid target base between 2 and 16.',
          );
        }
        if (targetBase == sourceBase) {
          throw FormatException(
            'Source base and target base are both Base $sourceBase. Please choose a different target base.',
          );
        }
        if (targetBase == 10) {
          return _solveToBase10(cleanNum, digitValues, sourceBase);
        }
        return _solveBaseToBaseBridge(
            cleanNum, digitValues, sourceBase, targetBase);
      } else {
        return _solveToBase10(cleanNum, digitValues, sourceBase);
      }
    } catch (e) {
      return OtherToBase10Result.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your number and base values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: OTHER BASE -> BASE 10 (BOTH METHOD 1 & METHOD 2, ZERO SKIPPED STEPS)
  // ===========================================================================
  static OtherToBase10Result _solveToBase10(
      String cleanNum,
      List<int> digitValues,
      int sourceBase,
      ) {
    final int n = digitValues.length;
    final bool usesLetters = digitValues.any((d) => d >= 10);

    // 1. Place-Value Table & Expansion Terms
    final List<String> expandedTermsLaTeX = [];
    final List<String> powerEvalLinesLaTeX = [];
    final List<String> powerEvalPlain = [];
    final List<String> multLinesLaTeX = [];
    final List<String> multPlain = [];
    final List<int> termProducts = [];

    final List<String> headerCells = [];
    final List<String> digitCells = [];
    final List<String> powerCells = [];
    final List<String> valueCells = [];

    for (int i = 0; i < n; i++) {
      final int power = n - 1 - i;
      final String ch = cleanNum[i];
      final int dVal = digitValues[i];
      final int powVal = math.pow(sourceBase, power).toInt();
      final int prod = dVal * powVal;
      termProducts.add(prod);

      headerCells.add("\\text{Index } $power");
      digitCells.add(
        dVal >= 10 ? "\\mathbf{$ch \\; ($dVal)}" : "\\mathbf{$ch}",
      );
      powerCells.add("${sourceBase}^{$power} = $powVal");
      valueCells.add("$dVal \\times $powVal = \\mathbf{$prod}");

      expandedTermsLaTeX.add("($dVal \\times ${sourceBase}^{$power})");

      String powRuleNote = '';
      if (power == 0) {
        powRuleNote = " \\; (\\text{any non-zero base to power } 0 \\text{ is } 1)";
      } else if (power == 1) {
        powRuleNote = " \\; (\\text{any base to power } 1 \\text{ is itself})";
      } else {
        final String repeatedMult =
        List.filled(power, '$sourceBase').join(' \\times ');
        powRuleNote = " = $repeatedMult";
      }
      powerEvalLinesLaTeX.add(
        "\\bullet \\; ${sourceBase}^{$power}$powRuleNote = \\mathbf{$powVal}",
      );
      powerEvalPlain.add("• \$${sourceBase}^{$power} = $powVal\$");

      multLinesLaTeX.add(
        "\\bullet \\text{ Position $power (digit } $ch${dVal >= 10 ? ' = $dVal' : ''}\\text{): } $dVal \\times $powVal = \\mathbf{$prod}",
      );
      multPlain.add(
        "• Position $power (digit $ch${dVal >= 10 ? ' = $dVal' : ''}): \$$dVal \\times $powVal = $prod\$",
      );
    }

    // 2. Progressive Step-by-Step Addition (Skipping Nothing!)
    final List<String> addLinesLaTeX = [
      "\\text{Sum} = ${termProducts.join(' + ')}",
    ];
    final List<String> addBulletsPlain = [];
    int runningSum = termProducts[0];
    for (int i = 1; i < termProducts.length; i++) {
      final int prev = runningSum;
      final int cur = termProducts[i];
      runningSum += cur;
      addLinesLaTeX.add(
        "\\bullet \\text{ Add term ${i + 1}: } $prev + $cur = \\mathbf{$runningSum}",
      );
      addBulletsPlain.add("• $prev + $cur = $runningSum");
    }
    addLinesLaTeX.add(
      "\\therefore \\; ${cleanNum}_{$sourceBase} = \\mathbf{${runningSum}_{10}}",
    );

    // 3. Method 2: Repeated Multiplication (Horner's Method)
    final List<String> hornerLinesLaTeX = [];
    final List<String> hornerBulletsPlain = [];
    int acc = digitValues[0];
    hornerLinesLaTeX.add(
      "\\bullet \\text{ Start with the leftmost digit: } \\mathbf{$acc}",
    );
    hornerBulletsPlain.add("• Start with the leftmost digit: $acc");
    for (int i = 1; i < n; i++) {
      final int prevAcc = acc;
      final int multRes = prevAcc * sourceBase;
      final int nextDigit = digitValues[i];
      acc = multRes + nextDigit;
      hornerLinesLaTeX.add(
        "\\bullet \\text{ Step $i: } ($prevAcc \\times $sourceBase) + $nextDigit = $multRes + $nextDigit = \\mathbf{$acc}",
      );
      hornerBulletsPlain.add(
        "• Step $i: ($prevAcc × $sourceBase) + $nextDigit = $multRes + $nextDigit = $acc",
      );
    }
    hornerLinesLaTeX.add(
      "\\therefore \\; ${cleanNum}_{$sourceBase} = \\mathbf{${acc}_{10}} \\quad (\\text{Matches Method 1 } \\checkmark)",
    );

    // Build Place-Value Table in LaTeX
    final String colSpec = List.filled(n, 'c').join('|');
    final String placeValueTableLaTeX =
        "\\begin{array}{|l|$colSpec|} \\hline "
        "\\textbf{Place Index} & ${headerCells.join(' & ')} \\\\ \\hline "
        "\\textbf{Digit} & ${digitCells.join(' & ')} \\\\ \\hline "
        "\\textbf{Place Value} & ${powerCells.join(' & ')} \\\\ \\hline "
        "\\textbf{Product} & ${valueCells.join(' & ')} \\\\ \\hline "
        "\\end{array}";

    final List<String> workings = [
      "\\textbf{Problem: Convert } ${cleanNum}_{$sourceBase} \\textbf{ to Base 10}",
      if (usesLetters) ...[
        "\\text{Letter Digit Key: } A=10,\\; B=11,\\; C=12,\\; D=13,\\; E=14,\\; F=15",
      ],
      "",
      "\\textbf{METHOD 1: Place-Value / Expanded Notation}",
      placeValueTableLaTeX,
      "${cleanNum}_{$sourceBase} = ${expandedTermsLaTeX.join(' + ')}",
      "",
      "\\textbf{Evaluate Every Power of $sourceBase:}",
      ...powerEvalLinesLaTeX,
      "",
      "\\textbf{Multiply Each Digit by Its Place Value:}",
      ...multLinesLaTeX,
      "",
      "\\textbf{Add All Products Step-by-Step:}",
      ...addLinesLaTeX,
      "",
      "\\textbf{METHOD 2: Repeated Multiplication (Quick Exam Check)}",
      ...hornerLinesLaTeX,
    ];

    final List<OtherToBase10Step> steps = [
      OtherToBase10Step(
        title: "Step 1: Label Each Digit's Place-Value Power (Right to Left)",
        description:
        "• Starting from the rightmost digit as power 0, assign increasing powers of $sourceBase (\$${sourceBase}^0, ${sourceBase}^1, ${sourceBase}^2, \\dots\$) moving leftward.\n"
            "• Write the full expanded sum by multiplying each digit by its place value.",
        mathLinesLaTeX: [
          placeValueTableLaTeX,
          "${cleanNum}_{$sourceBase} = ${expandedTermsLaTeX.join(' + ')}",
        ],
      ),
      OtherToBase10Step(
        title: "Step 2: Evaluate Every Power of $sourceBase Individually",
        description:
        "• Compute each power of $sourceBase carefully without skipping any index:\n"
            "${powerEvalPlain.join('\n')}",
        mathLinesLaTeX: powerEvalLinesLaTeX,
      ),
      OtherToBase10Step(
        title: "Step 3: Multiply Each Digit by Its Evaluated Place Value",
        description: multPlain.join('\n'),
        mathLinesLaTeX: multLinesLaTeX,
      ),
      OtherToBase10Step(
        title: "Step 4: Add All Resulting Values Progressively",
        description: addBulletsPlain.isEmpty
            ? "• There is only one term, so the Base 10 value is $runningSum."
            : "• Add the products one after another:\n${addBulletsPlain.join('\n')}",
        mathLinesLaTeX: addLinesLaTeX,
      ),
      OtherToBase10Step(
        title: "Step 5 (Alternative Method): Repeated Multiplication Method",
        description:
        "• Start with the first (leftmost) digit, multiply by $sourceBase, and add the next digit repeatedly until the last digit:\n"
            "${hornerBulletsPlain.join('\n')}",
        mathLinesLaTeX: hornerLinesLaTeX,
      ),
    ];

    return OtherToBase10Result(
      mode: 0,
      finalAnswersLaTeX: {
        "Original Number": "${cleanNum}_{$sourceBase}",
        "Expanded Sum": termProducts.join(' + '),
        "Base 10 Answer": "\\mathbf{${runningSum}_{10}}",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: OtherToBase10CanvasData(
        headerLaTeX:
        "\\text{Place-Value Expansion: Convert } ${cleanNum}_{$sourceBase} \\text{ to Base 10}",
        subHeaderLaTeX:
        "${cleanNum}_{$sourceBase} = ${expandedTermsLaTeX.join(' + ')}",
        card1Title: "Source Number",
        card1LaTeX: "${cleanNum}_{$sourceBase}",
        card2Title: "Number of Digits",
        card2LaTeX: "$n \\text{ digits}",
        card3Title: "Base 10 Result",
        card3LaTeX: "\\mathbf{${runningSum}_{10}}",
        mainBoxLaTeX: placeValueTableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; ${cleanNum}_{$sourceBase} = ${termProducts.join(' + ')} = \\mathbf{${runningSum}_{10}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: NON-DECIMAL BASE b1 -> BASE 10 -> NON-DECIMAL BASE b2 (BRIDGE)
  // ===========================================================================
  static OtherToBase10Result _solveBaseToBaseBridge(
      String cleanNum,
      List<int> digitValues,
      int sourceBase,
      int targetBase,
      ) {
    final int n = digitValues.length;

    // STAGE 1: Source Base -> Base 10
    final List<String> expandedTerms = [];
    final List<String> stage1MultLines = [];
    final List<int> products = [];

    for (int i = 0; i < n; i++) {
      final int power = n - 1 - i;
      final int dVal = digitValues[i];
      final int powVal = math.pow(sourceBase, power).toInt();
      final int prod = dVal * powVal;
      products.add(prod);
      expandedTerms.add("($dVal \\times ${sourceBase}^{$power})");
      stage1MultLines.add(
        "\\bullet \\; $dVal \\times ${sourceBase}^{$power} = $dVal \\times $powVal = \\mathbf{$prod}",
      );
    }

    int base10Value = 0;
    for (final int p in products) {
      base10Value += p;
    }

    // STAGE 2: Base 10 -> Target Base via Repeated Division (KaTeX-safe table, no \cline)
    final List<String> divLinesLaTeX = [];
    final List<String> divPlain = [];
    final List<String> remChars = [];
    final StringBuffer ladderSb = StringBuffer();
    ladderSb.write(
      "\\begin{array}{|c|r|r|l|} \\hline \\textbf{Base} & \\textbf{Dividend} & \\textbf{Quotient} & \\textbf{Remainder } (\\uparrow) \\\\ \\hline ",
    );

    if (base10Value == 0) {
      remChars.add('0');
      divLinesLaTeX.add("0 \\div $targetBase = 0 \\text{ rem } 0");
      divPlain.add("• 0 ÷ $targetBase = 0 remainder 0");
      ladderSb.write("$targetBase & 0 & 0 & \\text{Rem } \\mathbf{0} \\\\ \\hline ");
    } else {
      int cur = base10Value;
      int stepNo = 1;
      while (cur > 0) {
        final int q = cur ~/ targetBase;
        final int r = cur % targetBase;
        final String ch = _digits[r];
        remChars.add(ch);
        divLinesLaTeX.add(
          "\\bullet \\text{ Div $stepNo: } $cur \\div $targetBase = \\mathbf{$q} \\text{ remainder } \\mathbf{$r}${r >= 10 ? ' ($ch)' : ''}",
        );
        divPlain.add(
          "• Division $stepNo: $cur ÷ $targetBase = $q remainder $r${r >= 10 ? ' ($ch)' : ''}",
        );
        ladderSb.write(
          "$targetBase & $cur & $q & \\text{Rem } \\mathbf{${r >= 10 ? '$r ($ch)' : '$r'}} \\\\ \\hline ",
        );
        cur = q;
        stepNo++;
      }
    }
    ladderSb.write("\\end{array}");
    final String ladderTableLaTeX = ladderSb.toString();
    final String finalTargetStr = remChars.reversed.join();

    final List<String> workings = [
      "\\textbf{Two-Stage Conversion: } ${cleanNum}_{$sourceBase} \\longrightarrow \\text{Base 10} \\longrightarrow \\text{Base } $targetBase",
      "",
      "\\textbf{STAGE 1: Convert } ${cleanNum}_{$sourceBase} \\textbf{ to Base 10 (Expanded Notation)}",
      "${cleanNum}_{$sourceBase} = ${expandedTerms.join(' + ')}",
      ...stage1MultLines,
      "\\text{Sum in Base 10} = ${products.join(' + ')} = \\mathbf{${base10Value}_{10}}",
      "",
      "\\textbf{STAGE 2: Convert } ${base10Value}_{10} \\textbf{ to Base $targetBase (Repeated Division)}",
      ...divLinesLaTeX,
      ladderTableLaTeX,
      "\\text{Read remainders from bottom to top } (\\uparrow): \\; ${remChars.reversed.join(', \\; ')}",
      "\\therefore \\; ${cleanNum}_{$sourceBase} = ${base10Value}_{10} = \\mathbf{${finalTargetStr}_{$targetBase}}",
    ];

    final List<OtherToBase10Step> steps = [
      OtherToBase10Step(
        title: "Step 1: Plan the Two-Stage Bridge Through Base 10",
        description:
        "• To convert a number directly from Base $sourceBase to Base $targetBase:\n"
            "  1. First expand the number from Base $sourceBase into Base 10.\n"
            "  2. Then repeatedly divide the Base 10 result by $targetBase.",
        mathLinesLaTeX: [
          "${cleanNum}_{$sourceBase} \\longrightarrow \\text{Base 10} \\longrightarrow \\text{Base } $targetBase",
        ],
      ),
      OtherToBase10Step(
        title: "Step 2 (Stage 1): Expand $cleanNum (Base $sourceBase) to Base 10",
        description:
        "• Multiply each digit by its corresponding power of $sourceBase and add all products to obtain $base10Value in Base 10.",
        mathLinesLaTeX: [
          "${cleanNum}_{$sourceBase} = ${expandedTerms.join(' + ')}",
          ...stage1MultLines,
          "\\text{Intermediate Base 10 Value} = ${products.join(' + ')} = \\mathbf{${base10Value}_{10}}",
        ],
      ),
      OtherToBase10Step(
        title:
        "Step 2 (Stage 1): Expand \$${cleanNum}_{$sourceBase}\$ to Base 10",
        description:
        "• Multiply each digit by its corresponding power of $sourceBase and add all products to obtain \$${base10Value}_{10}\$.",
        mathLinesLaTeX: [
          "${cleanNum}_{$sourceBase} = ${expandedTerms.join(' + ')}",
          ...stage1MultLines,
          "\\text{Intermediate Base 10 Value} = ${products.join(' + ')} = \\mathbf{${base10Value}_{10}}",
        ],
      ),
      OtherToBase10Step(
        title:
        "Step 3 (Stage 2): Repeatedly Divide \$${base10Value}_{10}\$ by $targetBase",
        description:
        "• Divide $base10Value repeatedly by $targetBase until the quotient is 0:\n"
            "${divPlain.join('\n')}",
        mathLinesLaTeX: [
          ...divLinesLaTeX,
          ladderTableLaTeX,
        ],
      ),
      OtherToBase10Step(
        title:
        "Step 4: Read Remainders Upwards for the Final Base $targetBase Answer",
        description:
        "• Reading the remainders from bottom to top gives \$${finalTargetStr}_{$targetBase}\$.",
        mathLinesLaTeX: [
          "\\therefore \\; ${cleanNum}_{$sourceBase} = \\mathbf{${finalTargetStr}_{$targetBase}}",
        ],
      ),
    ];

    return OtherToBase10Result(
      mode: 1,
      finalAnswersLaTeX: {
        "Original": "${cleanNum}_{$sourceBase}",
        "Stage 1 (Base 10)": "\\mathbf{${base10Value}_{10}}",
        "Stage 2 (Base $targetBase)": "\\mathbf{${finalTargetStr}_{$targetBase}}",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: OtherToBase10CanvasData(
        headerLaTeX:
        "\\text{Two-Stage Bridge: } ${cleanNum}_{$sourceBase} \\longrightarrow ${base10Value}_{10} \\longrightarrow \\mathbf{${finalTargetStr}_{$targetBase}}",
        subHeaderLaTeX:
        "\\text{Stage 1: Expand to Base 10 } (${base10Value}_{10}) \\quad | \\quad \\text{Stage 2: Repeated Division by } $targetBase",
        card1Title: "Start (Base $sourceBase)",
        card1LaTeX: "${cleanNum}_{$sourceBase}",
        card2Title: "Bridge (Base 10)",
        card2LaTeX: "${base10Value}_{10}",
        card3Title: "Final (Base $targetBase)",
        card3LaTeX: "\\mathbf{${finalTargetStr}_{$targetBase}}",
        mainBoxLaTeX: ladderTableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; ${cleanNum}_{$sourceBase} = ${base10Value}_{10} = \\mathbf{${finalTargetStr}_{$targetBase}}",
      ),
    );
  }
}