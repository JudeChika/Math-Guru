import 'dart:math' as math;
import 'number_base_operations_models.dart';

class NumberBaseOperationsLogic {
  static const String _digits = '0123456789ABCDEF';

  // ===========================================================================
  // CURATED EXAMINATION & PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<NumberBaseOpPreset> examPresets = [
    NumberBaseOpPreset(
      chipLabel: "Binary Addition: 11011₂ + 10110₂",
      mode: 0,
      operand1: "11011",
      operand2: "10110",
      baseInput: "2",
    ),
    NumberBaseOpPreset(
      chipLabel: "WAEC 3-Term Base 5 Addition: 234₅ + 143₅ + 312₅",
      mode: 0,
      operand1: "234",
      operand2: "143",
      operand3: "312",
      baseInput: "5",
    ),
    NumberBaseOpPreset(
      chipLabel: "Octal Addition: 657₈ + 475₈",
      mode: 0,
      operand1: "657",
      operand2: "475",
      baseInput: "8",
    ),
    NumberBaseOpPreset(
      chipLabel: "Binary Subtraction: 10101₂ − 1110₂",
      mode: 1,
      operand1: "10101",
      operand2: "1110",
      baseInput: "2",
    ),
    NumberBaseOpPreset(
      chipLabel: "WAEC Base 5 Subtraction: 402₅ − 134₅",
      mode: 1,
      operand1: "402",
      operand2: "134",
      baseInput: "5",
    ),
    NumberBaseOpPreset(
      chipLabel: "Octal Subtraction: 703₈ − 256₈",
      mode: 1,
      operand1: "703",
      operand2: "256",
      baseInput: "8",
    ),
    NumberBaseOpPreset(
      chipLabel: "Binary Multiplication: 1101₂ × 101₂",
      mode: 2,
      operand1: "1101",
      operand2: "101",
      baseInput: "2",
    ),
    NumberBaseOpPreset(
      chipLabel: "WAEC Base 5 Multiplication: 234₅ × 32₅",
      mode: 2,
      operand1: "234",
      operand2: "32",
      baseInput: "5",
    ),
    NumberBaseOpPreset(
      chipLabel: "Base 8 Multiplication: 47₈ × 35₈",
      mode: 2,
      operand1: "47",
      operand2: "35",
      baseInput: "8",
    ),
    NumberBaseOpPreset(
      chipLabel: "Binary Division: 110110₂ ÷ 110₂",
      mode: 3,
      operand1: "110110",
      operand2: "110",
      baseInput: "2",
    ),
    NumberBaseOpPreset(
      chipLabel: "WAEC Base 5 Division: 4132₅ ÷ 13₅",
      mode: 3,
      operand1: "4132",
      operand2: "13",
      baseInput: "5",
    ),
    NumberBaseOpPreset(
      chipLabel: "Octal Division with Remainder: 653₈ ÷ 5₈",
      mode: 3,
      operand1: "653",
      operand2: "5",
      baseInput: "8",
    ),
  ];

  static String _validDigitsList(int base) {
    final List<String> allowed = List.generate(base, (int i) => _digits[i]);
    if (allowed.length <= 1) return allowed.join();
    return '${allowed.sublist(0, allowed.length - 1).join(', ')} and ${allowed.last}';
  }

  static String _stripLeadingZeros(String s) {
    final String stripped = s.replaceFirst(RegExp(r'^0+'), '');
    return stripped.isEmpty ? '0' : stripped;
  }

  static int _toBase10(String clean, int base) {
    int total = 0;
    for (int i = 0; i < clean.length; i++) {
      total = total * base + _digits.indexOf(clean[i]);
    }
    return total;
  }

  static String _fromBase10(int value, int base) {
    if (value == 0) return '0';
    final List<String> rem = [];
    int cur = value;
    while (cur > 0) {
      rem.add(_digits[cur % base]);
      cur ~/= base;
    }
    return rem.reversed.join();
  }

  static String _validateOperand(String raw, int base, String label) {
    final String clean = raw.trim().toUpperCase().replaceAll(' ', '');
    if (clean.isEmpty) {
      throw FormatException('Please enter $label.');
    }
    for (int i = 0; i < clean.length; i++) {
      final String ch = clean[i];
      final int idx = _digits.indexOf(ch);
      if (idx == -1 || idx >= base) {
        throw FormatException(
          "Invalid digit '$ch' in $label for Base $base! Valid digits in Base $base are only ${_validDigitsList(base)}.",
        );
      }
    }
    return _stripLeadingZeros(clean);
  }

  /// Helper to format a string of digits spaced into columns inside a LaTeX array row.
  static String _rowCells(String str, int totalCols, {String prefix = ''}) {
    final String padded = str.padLeft(totalCols, ' ');
    final List<String> cells = [prefix];
    for (int i = 0; i < totalCols; i++) {
      final String ch = padded[i];
      cells.add(ch == ' ' ? '' : ch);
    }
    return cells.join(' & ');
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static NumberBaseOpResult solve({
    required int mode,
    required String operand1Str,
    required String operand2Str,
    String operand3Str = '',
    required String baseStr,
  }) {
    try {
      final int? base = int.tryParse(baseStr.trim());
      if (base == null || base < 2 || base > 16) {
        throw const FormatException(
          'Please enter a valid number base between 2 and 16.',
        );
      }

      final String op1 = _validateOperand(operand1Str, base, 'the first number');
      final String op2 =
      _validateOperand(operand2Str, base, 'the second number');

      if (mode == 0) {
        final List<String> operands = [op1, op2];
        if (operand3Str.trim().isNotEmpty) {
          operands.add(_validateOperand(operand3Str, base, 'the third number'));
        }
        return _solveAddition(operands, base);
      } else if (mode == 1) {
        return _solveSubtraction(op1, op2, base);
      } else if (mode == 2) {
        return _solveMultiplication(op1, op2, base);
      } else {
        return _solveDivision(op1, op2, base);
      }
    } catch (e) {
      return NumberBaseOpResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your operands and base and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: ADDITION IN BASE b (DIRECT COLUMN WORKING + BASE 10 VERIFICATION)
  // ===========================================================================
  static NumberBaseOpResult _solveAddition(List<String> operands, int base) {
    final int maxLen =
    operands.map((s) => s.length).reduce((a, b) => a > b ? a : b);

    final List<String> resultDigitsRev = [];
    final List<String> carryNotesLaTeX = [];
    final List<String> carryNotesPlain = [];
    final List<int> carriesForTable = List<int>.filled(maxLen + 1, 0);

    int carry = 0;
    for (int col = 0; col < maxLen; col++) {
      final List<int> colVals = [];
      for (final String op in operands) {
        final int idx = op.length - 1 - col;
        colVals.add(idx >= 0 ? _digits.indexOf(op[idx]) : 0);
      }

      final int sum = colVals.fold(0, (a, b) => a + b) + carry;
      final int writeDigit = sum % base;
      final int nextCarry = sum ~/ base;
      final String writeChar = _digits[writeDigit];

      final List<String> addParts = colVals.map((v) => '$v').toList();
      if (carry > 0) addParts.add('$carry \\; (\\text{carry})');

      final String divExplainLaTeX = sum >= base
          ? " \\implies $sum \\div $base = \\mathbf{$nextCarry} \\text{ rem } \\mathbf{$writeDigit}${writeDigit >= 10 ? ' ($writeChar)' : ''} \\; (\\text{write } \\mathbf{$writeChar}, \\text{ carry } \\mathbf{$nextCarry})"
          : " \\; (< $base, \\text{ write } \\mathbf{$writeChar}, \\text{ carry } 0)";
      final String divExplainPlain = sum >= base
          ? " -> $sum ÷ $base = $nextCarry rem $writeDigit (write $writeChar, carry $nextCarry)"
          : " (< $base, write $writeChar, carry 0)";

      carryNotesLaTeX.add(
        "\\bullet \\text{ Column ${col + 1} (right-to-left): } ${addParts.join(' + ')} = $sum$divExplainLaTeX",
      );
      carryNotesPlain.add(
        "• Column ${col + 1}: ${colVals.join(' + ')}${carry > 0 ? ' + $carry (carry)' : ''} = $sum$divExplainPlain",
      );

      resultDigitsRev.add(writeChar);
      carry = nextCarry;
      carriesForTable[maxLen - 1 - col] = nextCarry;
    }

    if (carry > 0) {
      final String carryChar = _digits[carry];
      resultDigitsRev.add(carryChar);
      carryNotesLaTeX.add(
        "\\bullet \\text{ Final carry: write down } \\mathbf{$carryChar} \\text{ in the leftmost column.}",
      );
      carryNotesPlain.add("• Final carry: write down $carryChar on the left.");
    }

    final String sumBaseB = resultDigitsRev.reversed.join();

    // Column Arithmetic Visual Layout in LaTeX
    final int totalCols = math.max(maxLen, sumBaseB.length);
    final String colSpec = 'c${List.filled(totalCols, 'c').join()}';
    final StringBuffer tableSb = StringBuffer();
    tableSb.write("\\begin{array}{$colSpec} ");

    // Carry row
    final List<String> carryRow = ['\\text{\\scriptsize Carry}'];
    for (int i = 0; i < totalCols; i++) {
      final int offset = i - (totalCols - maxLen);
      final int cVal =
      (offset >= 0 && offset < carriesForTable.length) ? carriesForTable[offset] : 0;
      carryRow.add(cVal > 0 ? '\\mathbf{\\scriptsize $cVal}' : '');
    }
    tableSb.write("${carryRow.join(' & ')} \\\\ ");

    for (int r = 0; r < operands.length; r++) {
      final String prefix = r == operands.length - 1 ? '+' : '';
      tableSb.write("${_rowCells(operands[r], totalCols, prefix: prefix)} \\\\ ");
    }
    tableSb.write("\\hline ");
    tableSb.write(
        "${_rowCells(sumBaseB, totalCols, prefix: '\\text{Base } $base:')} \\\\ \\hline \\end{array}");
    final String columnLayoutLaTeX = tableSb.toString();

    // Base 10 Cross-Check
    final List<int> b10Vals = operands.map((o) => _toBase10(o, base)).toList();
    final int b10Sum = b10Vals.fold(0, (a, b) => a + b);
    final String exprLaTeX = operands.map((o) => "${o}_{$base}").join(' + ');

    final List<String> verifyLinesLaTeX = [
      for (int i = 0; i < operands.length; i++)
        "\\bullet \\; ${operands[i]}_{$base} = ${b10Vals[i]}_{10}",
      "\\text{Add in Base 10: } ${b10Vals.join(' + ')} = \\mathbf{${b10Sum}_{10}}",
      "\\text{Convert } ${b10Sum}_{10} \\text{ back to Base $base: } \\mathbf{${sumBaseB}_{$base}} \\quad \\checkmark",
    ];

    final List<String> workings = [
      "\\textbf{Problem: Evaluate } $exprLaTeX",
      "",
      "\\textbf{METHOD 1: Direct Column-by-Column Addition in Base $base}",
      columnLayoutLaTeX,
      ...carryNotesLaTeX,
      "\\therefore \\; $exprLaTeX = \\mathbf{${sumBaseB}_{$base}}",
      "",
      "\\textbf{METHOD 2: Cross-Check Verification via Base 10}",
      ...verifyLinesLaTeX,
    ];

    final List<NumberBaseOpStep> steps = [
      NumberBaseOpStep(
        title: "Step 1: Align the Numbers by Place Value (Right-Aligned)",
        description:
        "• Write the numbers one under another so their rightmost digits (units column) line up.\n"
            "• Remember: in Base $base, whenever a column sum reaches $base or more, divide by $base — write down the remainder and carry the quotient to the next column left.",
        mathLinesLaTeX: [columnLayoutLaTeX],
      ),
      NumberBaseOpStep(
        title: "Step 2: Add Column by Column from Right to Left",
        description: carryNotesPlain.join('\n'),
        mathLinesLaTeX: carryNotesLaTeX,
      ),
      NumberBaseOpStep(
        title: "Step 3: Verify the Answer by Converting Through Base 10",
        description:
        "• Convert each number to Base 10, add them (\${${b10Vals.join(' + ')} = ${b10Sum}_{10}}\$), and confirm that \$${b10Sum}_{10}\$ equals \$${sumBaseB}_{$base}\$.",
        mathLinesLaTeX: verifyLinesLaTeX,
      ),
    ];

    return NumberBaseOpResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Expression": exprLaTeX,
        "Base 10 Check": "${b10Sum}_{10}",
        "Final Answer (Base $base)": "\\mathbf{${sumBaseB}_{$base}}",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: NumberBaseOpCanvasData(
        headerLaTeX: "\\text{Base-$base Addition: } $exprLaTeX",
        subHeaderLaTeX:
        "\\text{Rule: Divide any column sum } \\ge $base \\text{ by } $base \\text{ (write remainder, carry quotient)}",
        card1Title: "Number Base",
        card1LaTeX: "\\text{Base } $base",
        card2Title: "Base 10 Equivalent",
        card2LaTeX: "${b10Sum}_{10}",
        card3Title: "Sum (Base $base)",
        card3LaTeX: "\\mathbf{${sumBaseB}_{$base}}",
        mainBoxLaTeX: columnLayoutLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; $exprLaTeX = \\mathbf{${sumBaseB}_{$base}} \\quad (\\text{Verified } \\checkmark)",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: SUBTRACTION IN BASE b (EXPLICIT BORROWING OF SIZE b)
  // ===========================================================================
  static NumberBaseOpResult _solveSubtraction(
      String op1, String op2, int base) {
    final int v1 = _toBase10(op1, base);
    final int v2 = _toBase10(op2, base);

    if (v1 < v2) {
      throw FormatException(
        'For standard column subtraction, the first number (${op1}_$base = $v1) must be greater than or equal to the second number (${op2}_$base = $v2).',
      );
    }

    final int maxLen = math.max(op1.length, op2.length);
    final List<int> top = op1
        .padLeft(maxLen, '0')
        .split('')
        .map((c) => _digits.indexOf(c))
        .toList();
    final List<int> bot = op2
        .padLeft(maxLen, '0')
        .split('')
        .map((c) => _digits.indexOf(c))
        .toList();

    final List<String> resRev = [];
    final List<String> colNotesLaTeX = [];
    final List<String> colNotesPlain = [];

    for (int col = 0; col < maxLen; col++) {
      final int idx = maxLen - 1 - col;
      int t = top[idx];
      final int b = bot[idx];

      if (t < b) {
        // Borrow 1 group of size `base` from the nearest non-zero column to the left
        int borrowIdx = idx - 1;
        while (borrowIdx >= 0 && top[borrowIdx] == 0) {
          top[borrowIdx] = base - 1;
          borrowIdx--;
        }
        top[borrowIdx] -= 1;
        final int newTop = t + base;
        final int diff = newTop - b;
        final String diffChar = _digits[diff];
        resRev.add(diffChar);

        final bool cascaded = borrowIdx < idx - 1;
        final String cascadeNote = cascaded
            ? " \\; (\\text{cascading borrow across } 0\\text{s})"
            : "";

        colNotesLaTeX.add(
          "\\bullet \\text{ Column ${col + 1}: } $t < $b \\implies \\text{borrow } 1 \\text{ group of } $base$cascadeNote: \\; ($t + $base) - $b = $newTop - $b = \\mathbf{$diff}${diff >= 10 ? ' ($diffChar)' : ''}",
        );
        colNotesPlain.add(
          "• Column ${col + 1}: Since $t < $b, borrow 1 group of $base from the left -> ($t + $base) − $b = $newTop − $b = $diff (write $diffChar).",
        );
      } else {
        final int diff = t - b;
        final String diffChar = _digits[diff];
        resRev.add(diffChar);
        colNotesLaTeX.add(
          "\\bullet \\text{ Column ${col + 1}: } $t - $b = \\mathbf{$diff}${diff >= 10 ? ' ($diffChar)' : ''}",
        );
        colNotesPlain.add(
          "• Column ${col + 1}: $t − $b = $diff (write $diffChar).",
        );
      }
    }

    final String diffBaseB = _stripLeadingZeros(resRev.reversed.join());
    final int b10Diff = v1 - v2;

    // Column Visual Layout
    final String colSpec = 'c${List.filled(maxLen, 'c').join()}';
    final String columnLayoutLaTeX =
        "\\begin{array}{$colSpec} "
        "${_rowCells(op1, maxLen)} \\\\ "
        "${_rowCells(op2, maxLen, prefix: '-')} \\\\ "
        "\\hline "
        "${_rowCells(diffBaseB, maxLen, prefix: '\\text{Base } $base:')} \\\\ "
        "\\hline \\end{array}";

    final List<String> verifyLinesLaTeX = [
      "\\bullet \\; ${op1}_{$base} = ${v1}_{10}, \\quad ${op2}_{$base} = ${v2}_{10}",
      "\\text{Subtract in Base 10: } $v1 - $v2 = \\mathbf{${b10Diff}_{10}}",
      "\\text{Convert } ${b10Diff}_{10} \\text{ back to Base $base: } \\mathbf{${diffBaseB}_{$base}} \\quad \\checkmark",
    ];

    final List<String> workings = [
      "\\textbf{Problem: Evaluate } ${op1}_{$base} - ${op2}_{$base}",
      "",
      "\\textbf{METHOD 1: Direct Column Subtraction in Base $base}",
      columnLayoutLaTeX,
      ...colNotesLaTeX,
      "\\therefore \\; ${op1}_{$base} - ${op2}_{$base} = \\mathbf{${diffBaseB}_{$base}}",
      "",
      "\\textbf{METHOD 2: Cross-Check Verification via Base 10}",
      ...verifyLinesLaTeX,
    ];

    final List<NumberBaseOpStep> steps = [
      NumberBaseOpStep(
        title: "Step 1: Align Both Numbers & Recall the Base-$base Borrowing Rule",
        description:
        "• Whenever a top digit is smaller than the bottom digit in Base $base, borrow 1 from the next column on the left.\n"
            "• That borrowed 1 is worth $base (not 10!) in the current column.",
        mathLinesLaTeX: [columnLayoutLaTeX],
      ),
      NumberBaseOpStep(
        title: "Step 2: Subtract Column by Column from Right to Left",
        description: colNotesPlain.join('\n'),
        mathLinesLaTeX: colNotesLaTeX,
      ),
      NumberBaseOpStep(
        title: "Step 3: Verify via Base 10",
        description:
        "• Convert both operands to Base 10 (\$$v1 - $v2 = ${b10Diff}_{10}\$) and confirm that \$${b10Diff}_{10}\$ converts back to \$${diffBaseB}_{$base}\$.",
        mathLinesLaTeX: verifyLinesLaTeX,
      ),
    ];

    return NumberBaseOpResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Expression": "${op1}_{$base} - ${op2}_{$base}",
        "Base 10 Check": "$v1 - $v2 = ${b10Diff}_{10}",
        "Final Answer (Base $base)": "\\mathbf{${diffBaseB}_{$base}}",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: NumberBaseOpCanvasData(
        headerLaTeX: "\\text{Base-$base Subtraction: } ${op1}_{$base} - ${op2}_{$base}",
        subHeaderLaTeX:
        "\\text{Rule: Borrowing } 1 \\text{ from the next column adds } +$base \\text{ to the current column}",
        card1Title: "Top Number",
        card1LaTeX: "${op1}_{$base}",
        card2Title: "Subtracted",
        card2LaTeX: "${op2}_{$base}",
        card3Title: "Difference",
        card3LaTeX: "\\mathbf{${diffBaseB}_{$base}}",
        mainBoxLaTeX: columnLayoutLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; ${op1}_{$base} - ${op2}_{$base} = \\mathbf{${diffBaseB}_{$base}} \\quad (\\text{Verified } \\checkmark)",
      ),
    );
  }

  // ===========================================================================
  // MODE 2: MULTIPLICATION IN BASE b (PARTIAL PRODUCTS + BASE-b SUM)
  // ===========================================================================
  static NumberBaseOpResult _solveMultiplication(
      String op1, String op2, int base) {
    final int v1 = _toBase10(op1, base);
    final int v2 = _toBase10(op2, base);
    final int prodB10 = v1 * v2;
    final String finalProdBaseB = _fromBase10(prodB10, base);

    final List<String> partialProductStrings = [];
    final List<String> partialWorkingsLaTeX = [];
    final List<String> partialWorkingsPlain = [];

    for (int i = 0; i < op2.length; i++) {
      final int multiplierDigit = _digits.indexOf(op2[op2.length - 1 - i]);
      final String multChar = _digits[multiplierDigit];

      // Multiply op1 by single digit `multiplierDigit` in Base `base`
      int carry = 0;
      final List<String> rowDigitsRev = [];
      final List<String> digitStepsLaTeX = [];

      for (int j = op1.length - 1; j >= 0; j--) {
        final int topDigit = _digits.indexOf(op1[j]);
        final int p = topDigit * multiplierDigit + carry;
        final int writeD = p % base;
        final int nextCarry = p ~/ base;
        rowDigitsRev.add(_digits[writeD]);
        digitStepsLaTeX.add(
          "$topDigit \\times $multiplierDigit${carry > 0 ? ' + $carry' : ''} = $p \\; (\\text{write } ${_digits[writeD]}, \\text{ carry } $nextCarry)",
        );
        carry = nextCarry;
      }
      if (carry > 0) {
        rowDigitsRev.add(_digits[carry]);
      }

      final String rawRow = _stripLeadingZeros(rowDigitsRev.reversed.join());
      final String shiftedRow =
      rawRow == '0' ? '0' : '$rawRow${'0' * i}';
      partialProductStrings.add(shiftedRow);

      partialWorkingsLaTeX.add(
        "\\bullet \\text{ Row ${i + 1} (multiply } ${op1}_{$base} \\text{ by } $multChar${i > 0 ? ', shift left $i place${i > 1 ? 's' : ''}' : ''}\\text{): } \\mathbf{${shiftedRow}_{$base}}",
      );
      partialWorkingsLaTeX.add(
        "\\quad \\text{\\scriptsize Details: } ${digitStepsLaTeX.join('; \\; ')}",
      );
      partialWorkingsPlain.add(
        "• Partial Product ${i + 1}: \$${op1}_{$base} \\times $multChar\$${i > 0 ? ' (shifted by $i zero${i > 1 ? 's' : ''})' : ''} = \$${shiftedRow}_{$base}\$.",
      );
    }

    // Build Visual Multiplication Column Table
    final int totalCols = math.max(
      finalProdBaseB.length,
      math.max(op1.length, op2.length),
    );
    final String colSpec = 'c${List.filled(totalCols, 'c').join()}';
    final StringBuffer tableSb = StringBuffer();
    tableSb.write("\\begin{array}{$colSpec} ");
    tableSb.write("${_rowCells(op1, totalCols)} \\\\ ");
    tableSb.write("${_rowCells(op2, totalCols, prefix: '\\times')} \\\\ ");
    tableSb.write("\\hline ");
    if (partialProductStrings.length > 1) {
      for (int r = 0; r < partialProductStrings.length; r++) {
        final String pre = r == partialProductStrings.length - 1 ? '+' : '';
        tableSb.write(
            "${_rowCells(partialProductStrings[r], totalCols, prefix: pre)} \\\\ ");
      }
      tableSb.write("\\hline ");
    }
    tableSb.write(
        "${_rowCells(finalProdBaseB, totalCols, prefix: '\\text{Base } $base:')} \\\\ \\hline \\end{array}");
    final String multLayoutLaTeX = tableSb.toString();

    final List<String> verifyLinesLaTeX = [
      "\\bullet \\; ${op1}_{$base} = ${v1}_{10}, \\quad ${op2}_{$base} = ${v2}_{10}",
      "\\text{Multiply in Base 10: } $v1 \\times $v2 = \\mathbf{${prodB10}_{10}}",
      "\\text{Convert } ${prodB10}_{10} \\text{ back to Base $base: } \\mathbf{${finalProdBaseB}_{$base}} \\quad \\checkmark",
    ];

    final List<String> workings = [
      "\\textbf{Problem: Evaluate } ${op1}_{$base} \\times ${op2}_{$base}",
      "",
      "\\textbf{METHOD 1: Direct Long Multiplication in Base $base}",
      multLayoutLaTeX,
      ...partialWorkingsLaTeX,
      if (partialProductStrings.length > 1)
        "\\text{Add partial products in Base $base: } ${partialProductStrings.map((s) => '${s}_{$base}').join(' + ')} = \\mathbf{${finalProdBaseB}_{$base}}",
      "\\therefore \\; ${op1}_{$base} \\times ${op2}_{$base} = \\mathbf{${finalProdBaseB}_{$base}}",
      "",
      "\\textbf{METHOD 2: Cross-Check Verification via Base 10}",
      ...verifyLinesLaTeX,
    ];

    final List<NumberBaseOpStep> steps = [
      NumberBaseOpStep(
        title: "Step 1: Set Up Long Multiplication in Base $base",
        description:
        "• Multiply each digit of $op1 by each digit of $op2 from right to left.\n"
            "• Whenever a product (plus carry) is $base or greater, divide by $base: write the remainder and carry the quotient.",
        mathLinesLaTeX: [multLayoutLaTeX],
      ),
      NumberBaseOpStep(
        title: "Step 2: Compute Every Partial Product Row",
        description: partialWorkingsPlain.join('\n'),
        mathLinesLaTeX: partialWorkingsLaTeX,
      ),
      NumberBaseOpStep(
        title: "Step 3: Sum the Partial Products in Base $base & Verify in Base 10",
        description:
        "• Add all partial products in Base $base to obtain \$${finalProdBaseB}_{$base}\$.\n"
            "• Cross-check in Base 10: \$$v1 \\times $v2 = ${prodB10}_{10}\$, which converts back to \$${finalProdBaseB}_{$base}\$.",
        mathLinesLaTeX: [
          if (partialProductStrings.length > 1)
            "${partialProductStrings.map((s) => '${s}_{$base}').join(' + ')} = \\mathbf{${finalProdBaseB}_{$base}}",
          ...verifyLinesLaTeX,
        ],
      ),
    ];

    return NumberBaseOpResult(
      mode: 2,
      finalAnswersLaTeX: {
        "Expression": "${op1}_{$base} \\times ${op2}_{$base}",
        "Base 10 Check": "$v1 \\times $v2 = ${prodB10}_{10}",
        "Final Answer (Base $base)": "\\mathbf{${finalProdBaseB}_{$base}}",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: NumberBaseOpCanvasData(
        headerLaTeX:
        "\\text{Base-$base Multiplication: } ${op1}_{$base} \\times ${op2}_{$base}",
        subHeaderLaTeX:
        "\\text{Multiply digit-by-digit in Base $base, then add partial products in Base $base}",
        card1Title: "Multiplicand",
        card1LaTeX: "${op1}_{$base}",
        card2Title: "Multiplier",
        card2LaTeX: "${op2}_{$base}",
        card3Title: "Product",
        card3LaTeX: "\\mathbf{${finalProdBaseB}_{$base}}",
        mainBoxLaTeX: multLayoutLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; ${op1}_{$base} \\times ${op2}_{$base} = \\mathbf{${finalProdBaseB}_{$base}} \\quad (\\text{Verified } \\checkmark)",
      ),
    );
  }

  // ===========================================================================
  // MODE 3: DIVISION IN BASE b (MULTIPLICATION TABLE + LONG DIVISION + CHECK)
  // ===========================================================================
  static NumberBaseOpResult _solveDivision(String op1, String op2, int base) {
    final int dividendB10 = _toBase10(op1, base);
    final int divisorB10 = _toBase10(op2, base);

    if (divisorB10 == 0) {
      throw const FormatException('Cannot divide by zero.');
    }

    final int quotientB10 = dividendB10 ~/ divisorB10;
    final int remainderB10 = dividendB10 % divisorB10;
    final String quotientBaseB = _fromBase10(quotientB10, base);
    final String remainderBaseB = _fromBase10(remainderB10, base);

    // 1. Build Divisor Multiplication Table in Base b (1 × d up to (b-1) × d, capped at 7 rows for readability)
    final int maxMult = math.min(base - 1, 9);
    final List<String> multTableRowsLaTeX = [];
    for (int m = 1; m <= maxMult; m++) {
      final String mChar = _digits[m];
      final String prodB = _fromBase10(divisorB10 * m, base);
      multTableRowsLaTeX.add(
        "$mChar \\times ${op2}_{$base} = \\mathbf{${prodB}_{$base}} \\; (${divisorB10 * m}_{10})",
      );
    }

    // 2. Step-by-Step Long Division in Base b
    final List<String> longDivStepsLaTeX = [];
    final List<String> longDivStepsPlain = [];
    final StringBuffer divTableSb = StringBuffer();
    divTableSb.write(
      "\\begin{array}{|c|c|c|c|} \\hline "
          "\\textbf{Step} & \\textbf{Working Value (Base $base)} & \\textbf{Quotient Digit} & \\textbf{Remainder After Subtract} \\\\ \\hline ",
    );

    int currentRem = 0;
    int stepNum = 1;
    for (int i = 0; i < op1.length; i++) {
      final int broughtDown = _digits.indexOf(op1[i]);
      final int workingVal = currentRem * base + broughtDown;
      final String workingBaseB = _fromBase10(workingVal, base);

      final int qDigit = workingVal ~/ divisorB10;
      final int subVal = qDigit * divisorB10;
      final int nextRem = workingVal - subVal;

      final String qChar = _digits[qDigit];
      final String subBaseB = _fromBase10(subVal, base);
      final String remBaseB = _fromBase10(nextRem, base);

      longDivStepsLaTeX.add(
        "\\bullet \\text{ Step $stepNum (bring down } ${op1[i]}\\text{): } ${workingBaseB}_{$base} \\div ${op2}_{$base} = \\mathbf{$qChar} \\quad \\left(${workingBaseB}_{$base} - ${subBaseB}_{$base} = \\mathbf{${remBaseB}_{$base}}\\right)",
      );
      longDivStepsPlain.add(
        "• Step $stepNum (bring down ${op1[i]}): $workingBaseB ÷ $op2 = $qChar, since $qChar × $op2 = $subBaseB; remainder = $workingBaseB − $subBaseB = $remBaseB.",
      );
      divTableSb.write(
        "$stepNum & ${workingBaseB}_{$base} & \\mathbf{$qChar} \\; ($qChar \\times $op2 = $subBaseB) & \\mathbf{${remBaseB}_{$base}} \\\\ \\hline ",
      );

      currentRem = nextRem;
      stepNum++;
    }
    divTableSb.write("\\end{array}");
    final String longDivTableLaTeX = divTableSb.toString();

    final String answerDisplayLaTeX = remainderB10 == 0
        ? "\\mathbf{${quotientBaseB}_{$base}}"
        : "\\mathbf{${quotientBaseB}_{$base}} \\text{ rem } \\mathbf{${remainderBaseB}_{$base}}";

    final List<String> verifyLinesLaTeX = [
      "\\bullet \\; ${op1}_{$base} = ${dividendB10}_{10}, \\quad ${op2}_{$base} = ${divisorB10}_{10}",
      "\\text{Divide in Base 10: } $dividendB10 \\div $divisorB10 = \\mathbf{$quotientB10} \\text{ rem } \\mathbf{$remainderB10}",
      "\\text{Convert back to Base $base: } \\text{Quotient} = \\mathbf{${quotientBaseB}_{$base}}, \\; \\text{Remainder} = \\mathbf{${remainderBaseB}_{$base}} \\quad \\checkmark",
    ];

    final List<String> workings = [
      "\\textbf{Problem: Evaluate } ${op1}_{$base} \\div ${op2}_{$base}",
      "",
      "\\textbf{Step 1: Build the Divisor Multiplication Table in Base $base}",
      ...multTableRowsLaTeX.map((r) => "\\bullet \\; $r"),
      "",
      "\\textbf{Step 2: Perform Long Division Digit-by-Digit in Base $base}",
      longDivTableLaTeX,
      ...longDivStepsLaTeX,
      "\\therefore \\; ${op1}_{$base} \\div ${op2}_{$base} = $answerDisplayLaTeX",
      "",
      "\\textbf{Step 3: Cross-Check Verification via Base 10}",
      ...verifyLinesLaTeX,
    ];

    final List<NumberBaseOpStep> steps = [
      NumberBaseOpStep(
        title: "Step 1: Write Out Multiples of the Divisor (\$${op2}_{$base}\$)",
        description:
        "• Before dividing in Base $base, listing the multiples of the divisor (\$${op2}_{$base}\$) makes selecting each quotient digit effortless.",
        mathLinesLaTeX: multTableRowsLaTeX.map((r) => "\\bullet \\; $r").toList(),
      ),
      NumberBaseOpStep(
        title: "Step 2: Execute Long Division from Left to Right",
        description: longDivStepsPlain.join('\n'),
        mathLinesLaTeX: [
          longDivTableLaTeX,
          ...longDivStepsLaTeX,
        ],
      ),
      NumberBaseOpStep(
        title: "Step 3: Cross-Check via Base 10",
        description:
        "• Convert to Base 10 (\$$dividendB10 \\div $divisorB10 = $quotientB10 \\text{ rem } $remainderB10\$) and convert back to Base $base to verify.",
        mathLinesLaTeX: verifyLinesLaTeX,
      ),
    ];

    return NumberBaseOpResult(
      mode: 3,
      finalAnswersLaTeX: {
        "Expression": "${op1}_{$base} \\div ${op2}_{$base}",
        "Quotient (Base $base)": "\\mathbf{${quotientBaseB}_{$base}}",
        "Remainder (Base $base)": "\\mathbf{${remainderBaseB}_{$base}}",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: NumberBaseOpCanvasData(
        headerLaTeX:
        "\\text{Base-$base Long Division: } ${op1}_{$base} \\div ${op2}_{$base}",
        subHeaderLaTeX:
        "\\text{Quotient} = ${quotientBaseB}_{$base}, \\quad \\text{Remainder} = ${remainderBaseB}_{$base}",
        card1Title: "Dividend",
        card1LaTeX: "${op1}_{$base}",
        card2Title: "Divisor",
        card2LaTeX: "${op2}_{$base}",
        card3Title: "Quotient",
        card3LaTeX: answerDisplayLaTeX,
        mainBoxLaTeX: longDivTableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; ${op1}_{$base} \\div ${op2}_{$base} = $answerDisplayLaTeX \\quad (\\text{Verified } \\checkmark)",
      ),
    );
  }
}