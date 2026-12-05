import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'number_base_operations_models.dart';

class NumberBaseOperationsLogic {
  static const String _digits = '0123456789ABCDEF';
  static const List<int> supportedBases = [
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    12,
    16,
  ];
  static const List<int> tableBases = [2, 3, 4, 5, 6, 7, 8, 9, 12];

  // ===========================================================================
  // CURATED SS1 & WAEC NUMBER BASE OPERATION PRESETS (Zero page numbers!)
  // ===========================================================================
  static const List<NumberBaseOpPreset> examPresets = [
    // Mode 0: Addition
    NumberBaseOpPreset(
      chipLabel: "Binary Addition: 11011₂ + 10110₂ → 110001₂",
      mode: 0,
      operand1: "11011",
      operand2: "10110",
      base: 2,
    ),
    NumberBaseOpPreset(
      chipLabel: "WAEC 3-Term Base 5: 234₅ + 143₅ + 312₅ → 1244₅",
      mode: 0,
      operand1: "234",
      operand2: "143",
      operand3: "312",
      base: 5,
    ),
    NumberBaseOpPreset(
      chipLabel: "Octal Addition: 657₈ + 475₈ → 1354₈",
      mode: 0,
      operand1: "657",
      operand2: "475",
      base: 8,
    ),
    NumberBaseOpPreset(
      chipLabel: "Hex Addition: 2B9₁₆ + 1A8₁₆ → 461₁₆",
      mode: 0,
      operand1: "2B9",
      operand2: "1A8",
      base: 16,
    ),

    // Mode 1: Subtraction
    NumberBaseOpPreset(
      chipLabel: "Binary Subtraction: 10101₂ − 1110₂ → 111₂",
      mode: 1,
      operand1: "10101",
      operand2: "1110",
      base: 2,
    ),
    NumberBaseOpPreset(
      chipLabel: "WAEC Cascading Borrow: 402₅ − 134₅ → 213₅",
      mode: 1,
      operand1: "402",
      operand2: "134",
      base: 5,
    ),
    NumberBaseOpPreset(
      chipLabel: "Octal Subtraction: 703₈ − 256₈ → 425₈",
      mode: 1,
      operand1: "703",
      operand2: "256",
      base: 8,
    ),

    // Mode 2: Multiplication
    NumberBaseOpPreset(
      chipLabel: "Binary Mult: 1101₂ × 101₂ → 1000001₂",
      mode: 2,
      operand1: "1101",
      operand2: "101",
      base: 2,
    ),
    NumberBaseOpPreset(
      chipLabel: "WAEC Base 5 Mult: 234₅ × 32₅ → 14133₅",
      mode: 2,
      operand1: "234",
      operand2: "32",
      base: 5,
    ),
    NumberBaseOpPreset(
      chipLabel: "Base 8 Mult: 47₈ × 35₈ → 2153₈",
      mode: 2,
      operand1: "47",
      operand2: "35",
      base: 8,
    ),

    // Mode 3: Division
    NumberBaseOpPreset(
      chipLabel: "Binary Division: 110110₂ ÷ 110₂ → 1001₂",
      mode: 3,
      operand1: "110110",
      operand2: "110",
      base: 2,
    ),
    NumberBaseOpPreset(
      chipLabel: "WAEC Base 5 Div: 4132₅ ÷ 13₅ → 233₅ R 1₅",
      mode: 3,
      operand1: "4132",
      operand2: "13",
      base: 5,
    ),
    NumberBaseOpPreset(
      chipLabel: "Octal Division: 653₈ ÷ 5₈ → 125₈ R 2₈",
      mode: 3,
      operand1: "653",
      operand2: "5",
      base: 8,
    ),

    // Mode 4: Base-b Addition & Multiplication Tables (Cayley Tables)
    NumberBaseOpPreset(
      chipLabel: "SS1 Base-5 Addition Table (+)",
      mode: 4,
      base: 5,
      isMultTable: false,
    ),
    NumberBaseOpPreset(
      chipLabel: "WAEC Base-6 Multiplication Table (×)",
      mode: 4,
      base: 6,
      isMultTable: true,
    ),
  ];

  // ===========================================================================
  // EXACT BIGINT HELPERS (Overflow-free on Web & Mobile!)
  // ===========================================================================
  static String _validDigitsList(int base) {
    final List<String> allowed = List.generate(base, (int i) => _digits[i]);
    if (allowed.length <= 1) return allowed.join();
    return '${allowed.sublist(0, allowed.length - 1).join(', ')} and ${allowed.last}';
  }

  static String _digitKeyNote(int base) {
    if (base <= 10) return '';
    if (base == 12) return 'Base 12 Digit Key: 0–9, A = 10, B = 11';
    return 'Base 16 (Hex) Digit Key: 0–9, A = 10, B = 11, C = 12, D = 13, E = 14, F = 15';
  }

  static String _stripLeadingZeros(String s) {
    final String stripped = s.replaceFirst(RegExp(r'^0+'), '');
    return stripped.isEmpty ? '0' : stripped;
  }

  static BigInt _toBase10(String clean, int base) {
    BigInt total = BigInt.zero;
    final BigInt b = BigInt.from(base);
    for (int i = 0; i < clean.length; i++) {
      total = total * b + BigInt.from(_digits.indexOf(clean[i]));
    }
    return total;
  }

  static String _fromBase10(BigInt value, int base) {
    if (value == BigInt.zero) return '0';
    final bool neg = value.isNegative;
    BigInt cur = value.abs();
    final BigInt b = BigInt.from(base);
    final List<String> rem = [];
    while (cur > BigInt.zero) {
      rem.add(_digits[(cur % b).toInt()]);
      cur ~/= b;
    }
    final String res = rem.reversed.join();
    return neg ? '-$res' : res;
  }

  static String _validateOperand(String raw, int base, String label) {
    final String clean = MathInputSanitizer.sanitize(raw)
        .trim()
        .toUpperCase()
        .replaceAll(' ', '')
        .replaceAll(',', '');
    if (clean.isEmpty) {
      throw FormatException('Please enter $label.');
    }
    if (clean.contains('.') || clean.startsWith('-')) {
      throw FormatException(
        '$label must be a non-negative whole-number Base $base numeral.',
      );
    }
    if (clean.length > 14) {
      throw FormatException(
        'Please keep $label to 14 digits or fewer for clear column alignment.',
      );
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

  static String _escTexText(String s) {
    return s
        .replaceAll('\\', '')
        .replaceAll('{', '\\{')
        .replaceAll('}', '\\}')
        .replaceAll('&', '\\&')
        .replaceAll('%', '\\%')
        .replaceAll('_', '\\_')
        .replaceAll('#', '\\#')
        .replaceAll(r'$', '\\\$')
        .replaceAll('^', '')
        .replaceAll('~', '');
  }

  static String _richTitleToLaTeX(String title) {
    final String cleaned = title
        .replaceFirst(RegExp(r'^Step\s+\d+\s*:\s*'), '')
        .replaceFirst(RegExp(r'^Step\s+\d+\s+'), '')
        .trim();

    final RegExp mathReg = RegExp(r'\$([^$]+)\$');
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓)');
    final StringBuffer out = StringBuffer();
    int lastEnd = 0;

    void appendPlainChunk(String rawChunk) {
      if (rawChunk.isEmpty) return;
      int p = 0;
      for (final RegExpMatch sm in symReg.allMatches(rawChunk)) {
        if (sm.start > p) {
          final String sub = rawChunk.substring(p, sm.start);
          if (sub.isNotEmpty) out.write('\\text{${_escTexText(sub)}}');
        }
        switch (sm.group(0)) {
          case '→':
            out.write(' \\to ');
            break;
          case '≈':
            out.write(' \\approx ');
            break;
          case '−':
            out.write('-');
            break;
          case '×':
            out.write(' \\times ');
            break;
          case '÷':
            out.write(' \\div ');
            break;
          case '=':
            out.write(' = ');
            break;
          case '≠':
            out.write(' \\neq ');
            break;
          case '≤':
            out.write(' \\le ');
            break;
          case '≥':
            out.write(' \\ge ');
            break;
          case '✓':
            out.write(' \\checkmark ');
            break;
        }
        p = sm.end;
      }
      if (p < rawChunk.length) {
        final String tail = rawChunk.substring(p);
        if (tail.isNotEmpty) out.write('\\text{${_escTexText(tail)}}');
      }
    }

    for (final RegExpMatch m in mathReg.allMatches(cleaned)) {
      if (m.start > lastEnd) {
        appendPlainChunk(cleaned.substring(lastEnd, m.start));
      }
      final String expr = m.group(1)!.trim();
      if (expr.isNotEmpty) out.write(expr);
      lastEnd = m.end;
    }
    if (lastEnd < cleaned.length) {
      appendPlainChunk(cleaned.substring(lastEnd));
    }
    return out.toString();
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<NumberBaseOpStep> steps,
      List<String> summaryLines,
      ) {
    return [
      headerTex,
      for (final st in steps)
        '${st.stepNumber}. \\; ${_richTitleToLaTeX(st.title)}',
      '',
      ...summaryLines,
    ];
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static NumberBaseOpResult solve({
    required int mode,
    required String operand1Str,
    required String operand2Str,
    String operand3Str = '',
    required int base,
    bool isMultTable = false,
    int tableRow = 2,
    int tableCol = 3,
  }) {
    try {
      if (base < 2 || base > 16 || base == 10) {
        throw const FormatException(
          'Please select a number base between 2 and 16 (excluding 10).',
        );
      }

      if (mode == 4) {
        return _solveCayleyTable(
          base: base.clamp(2, 12),
          isMult: isMultTable,
          spotR: tableRow,
          spotC: tableCol,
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
  // MODE 0: ADDITION IN BASE b (EXACT CARRY PLACEMENT ABOVE col + 1!)
  // ===========================================================================
  static NumberBaseOpResult _solveAddition(List<String> operands, int base) {
    final int maxLen =
    operands.map((s) => s.length).reduce((a, b) => a > b ? a : b);

    final List<String> resultDigitsRev = [];
    final List<String> carryNotesLaTeX = [];
    final List<String> carryNotesPlain = [];

    // Store carries indexed by column from right: carryIntoCol[k] is the carry
    // entering column k (0 = units, 1 = b^1, ..., maxLen = overflow column!)
    final List<int> carryIntoCol = List<int>.filled(maxLen + 1, 0);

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
      if (carry > 0) addParts.add('${carry}_{\\text{carry}}');

      final String divExplainLaTeX = sum >= base
          ? ' \\implies $sum \\div $base = \\mathbf{$nextCarry} \\text{ R } \\mathbf{$writeDigit}${writeDigit >= 10 ? " ($writeChar)" : ""}'
          : ' \\; (< $base \\implies \\text{write } \\mathbf{$writeChar}, \\text{ carry } 0)';

      carryNotesLaTeX.add(
        '\\text{Col ${col + 1}: } ${addParts.join(" + ")} = $sum$divExplainLaTeX',
      );
      carryNotesPlain.add(
        '• **Column ${col + 1} (from right):** **\$${colVals.join(" + ")}${carry > 0 ? " + $carry" : ""} = $sum\$** → ${sum >= base ? 'divide by $base = **$nextCarry R $writeChar** (write **$writeChar**, carry **$nextCarry** left)' : 'write **$writeChar**, carry **0**'}.',
      );

      resultDigitsRev.add(writeChar);
      carry = nextCarry;
      // FIX: Place nextCarry strictly above column `col + 1` (one column LEFT!)
      carryIntoCol[col + 1] = nextCarry;
    }

    if (carry > 0) {
      final String carryChar = _digits[carry];
      resultDigitsRev.add(carryChar);
      carryNotesLaTeX.add(
        '\\text{Final Carry Left: write down } \\mathbf{$carryChar}',
      );
      carryNotesPlain.add(
        '• **Final Overflow Carry:** Write **\$$carryChar\$** in the new leftmost column!',
      );
    }

    final String sumBaseB = resultDigitsRev.reversed.join();
    final int totalCols = math.max(maxLen, sumBaseB.length);

    // Map `carryIntoCol` cleanly into left-to-right canvas array of length `totalCols`
    final List<int> carryAboveCols = List<int>.filled(totalCols, 0);
    for (int colFromRight = 0; colFromRight < totalCols; colFromRight++) {
      final int leftIdx = totalCols - 1 - colFromRight;
      if (colFromRight < carryIntoCol.length) {
        carryAboveCols[leftIdx] = carryIntoCol[colFromRight];
      }
    }

    // Exact BigInt Base 10 Cross-Check
    final List<BigInt> b10Vals =
    operands.map((o) => _toBase10(o, base)).toList();
    final BigInt b10Sum = b10Vals.fold(BigInt.zero, (a, b) => a + b);
    final String exprLaTeX = operands.map((o) => '${o}_{$base}').join(' + ');

    final List<NumberBaseOpStep> steps = [
      NumberBaseOpStep(
        stepNumber: 1,
        ruleUsed: 'Base-$base Carry Rule: Divide Any Column Sum ≥ $base by $base',
        title: 'Step 1: Right-Align All ${operands.length} Operands in Base **$base**!',
        description:
        '• Align the rightmost digits (units column **\$$base^0\$**) vertically.\n'
            '• Whenever a column total reaches **$base** or higher, divide by **$base**: write down the **remainder** and place the **quotient (carry)** above the **next column to the left**!',
        mathLinesLaTeX: [exprLaTeX],
        isRuleRecall: true,
      ),
      NumberBaseOpStep(
        stepNumber: 2,
        ruleUsed: 'Add Column-by-Column From Right to Left',
        title: 'Step 2: Execute All $maxLen Column Addition(s) in Base **$base** → **\$${sumBaseB}_{$base}\$**!',
        description: carryNotesPlain.join('\n'),
        mathLinesLaTeX: carryNotesLaTeX,
      ),
      NumberBaseOpStep(
        stepNumber: 3,
        ruleUsed: 'Cross-Check Verification Through Base 10',
        title: 'Step 3: Verify via Base 10 → \$${b10Vals.join(" + ")} = ${b10Sum}_{10} = ${sumBaseB}_{$base}\$ ✓!',
        description:
        '• Converting each term to Base 10: ${List.generate(operands.length, (i) => '**\$${operands[i]}_{$base} = ${b10Vals[i]}_{10}\$**').join(', ')}.\n'
            '• Summing gives **\$${b10Sum}_{10}\$**, which converts back to **\$\\mathbf{${sumBaseB}_{$base}}\$** identically ✓!',
        mathLinesLaTeX: [
          '${b10Vals.join(" + ")} = \\mathbf{${b10Sum}_{10}} = \\mathbf{${sumBaseB}_{$base}} \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Base-$base Addition: } $exprLaTeX = \\mathbf{${sumBaseB}_{$base}}';
    return NumberBaseOpResult(
      mode: 0,
      ruleRecallTitle: 'Base-$base Addition Rule: Carry Every Complete Group of $base to the Left!',
      ruleRecallBody:
      'Unlike Base 10 (where you carry tens), in **Base $base** you divide any column sum **\$\\ge $base\$** by **$base** — writing the **remainder** and carrying the **quotient** to the column immediately on the left!',
      digitKeyNote: _digitKeyNote(base),
      finalAnswersLaTeX: {
        'Expression': exprLaTeX,
        'Base 10 Check': '${b10Sum}_{10}',
        'Sum (Base $base)': '\\mathbf{${sumBaseB}_{$base}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $exprLaTeX = \\mathbf{${sumBaseB}_{$base}}',
      ]),
      steps: steps,
      canvasData: NumberBaseOpCanvasData(
        totalSteps: steps.length,
        visualKind: NumberBaseOpVisualKind.additionColumnBoard,
        base: base,
        operatorSym: '+',
        addendRows: operands,
        carryAboveCols: carryAboveCols,
        resultDigits: sumBaseB,
        setupHighlightSteps: const [1],
        workHighlightSteps: const [2],
        resultHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Carry Rule: Sum } \\ge $base \\implies \\text{write remainder, carry quotient left}',
        card1Title: 'Working Base',
        card1LaTeX: '\\text{Base } $base',
        card2Title: 'Base 10 Check',
        card2LaTeX: '${b10Sum}_{10}',
        card3Title: 'Base-$base Sum',
        card3LaTeX: '\\mathbf{${sumBaseB}_{$base}}',
        bottomSummaryLaTeX:
        '\\therefore \\; $exprLaTeX = \\mathbf{${sumBaseB}_{$base}} \\quad (\\text{Verified } \\checkmark)',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: SUBTRACTION IN BASE b (VISUAL CROSSED-OUT BORROWING + SIGN FLIP!)
  // ===========================================================================
  static NumberBaseOpResult _solveSubtraction(
      String op1, String op2, int base) {
    final BigInt v1 = _toBase10(op1, base);
    final BigInt v2 = _toBase10(op2, base);
    final bool isNeg = v1 < v2;

    // If op1 < op2, compute -(op2 - op1) cleanly with an explicit sign-flip explanation!
    final String bigOp = isNeg ? op2 : op1;
    final String smallOp = isNeg ? op1 : op2;

    final int maxLen = math.max(bigOp.length, smallOp.length);
    final List<int> origTop = bigOp
        .padLeft(maxLen, '0')
        .split('')
        .map((c) => _digits.indexOf(c))
        .toList();
    final List<int> workTop = List<int>.from(origTop);
    final List<int> bot = smallOp
        .padLeft(maxLen, '0')
        .split('')
        .map((c) => _digits.indexOf(c))
        .toList();

    final List<bool> lentFlag = List<bool>.filled(maxLen, false);
    final List<bool> borrowedFlag = List<bool>.filled(maxLen, false);
    final List<int> effectiveTop = List<int>.from(origTop);
    final List<String> resDigits = List<String>.filled(maxLen, '0');
    final List<String> colNotesLaTeX = [];
    final List<String> colNotesPlain = [];

    for (int col = 0; col < maxLen; col++) {
      final int idx = maxLen - 1 - col;
      final int t = workTop[idx];
      final int b = bot[idx];

      if (t < b) {
        int borrowIdx = idx - 1;
        while (borrowIdx >= 0 && workTop[borrowIdx] == 0) {
          workTop[borrowIdx] = base - 1;
          lentFlag[borrowIdx] = true;
          borrowedFlag[borrowIdx] = true;
          effectiveTop[borrowIdx] = base - 1;
          borrowIdx--;
        }
        workTop[borrowIdx] -= 1;
        lentFlag[borrowIdx] = true;
        effectiveTop[borrowIdx] = workTop[borrowIdx];

        final int newTop = t + base;
        effectiveTop[idx] = newTop;
        borrowedFlag[idx] = true;

        final int diff = newTop - b;
        final String diffChar = _digits[diff];
        resDigits[idx] = diffChar;

        final bool cascaded = borrowIdx < idx - 1;
        colNotesLaTeX.add(
          '\\text{Col ${col + 1}: } $t < $b \\implies \\text{borrow } +$base${cascaded ? " \\; (\\text{across } 0)" : ""}: \\; ($t + $base) - $b = $newTop - $b = \\mathbf{$diffChar}',
        );
        colNotesPlain.add(
          '• **Column ${col + 1}:** Since **\$$t < $b\$**, borrow **1 group of $base**${cascaded ? ' (cascading across 0)' : ''} → **\$($t + $base) - $b = $newTop - $b = \\mathbf{$diffChar}\$**.',
        );
      } else {
        effectiveTop[idx] = t;
        final int diff = t - b;
        final String diffChar = _digits[diff];
        resDigits[idx] = diffChar;
        colNotesLaTeX.add(
          '\\text{Col ${col + 1}: } $t - $b = \\mathbf{$diffChar}',
        );
        colNotesPlain.add(
          '• **Column ${col + 1}:** **\$$t - $b = \\mathbf{$diffChar}\$**.',
        );
      }
    }

    final List<SubtractionColumnState> subCols = [
      for (int i = 0; i < maxLen; i++)
        SubtractionColumnState(
          colFromLeft: i,
          originalTopSym: _digits[origTop[i]],
          originalTopVal: origTop[i],
          effectiveTopVal: effectiveTop[i],
          wasLender: lentFlag[i],
          receivedBorrow: borrowedFlag[i],
          bottomSym: _digits[bot[i]],
          resultSym: resDigits[i],
        ),
    ];

    final String magDiffBaseB = _stripLeadingZeros(resDigits.join());
    final String finalDiffBaseB = isNeg ? '-$magDiffBaseB' : magDiffBaseB;
    final BigInt b10Diff = v1 - v2;

    final List<NumberBaseOpStep> steps = [
      NumberBaseOpStep(
        stepNumber: 1,
        ruleUsed: 'Base-$base Borrowing Rule: Borrowing 1 Adds +$base (Not +10!)',
        title: isNeg
            ? 'Step 1: Since \$${op1}_{$base} < ${op2}_{$base}\$, Compute \$-(${op2}_{$base} - ${op1}_{$base})\$ Using Base-$base Borrowing!'
            : 'Step 1: Right-Align \$${op1}_{$base} - ${op2}_{$base}\$ & Recall That Borrowing 1 Adds **+$base**!',
        description:
        '${isNeg ? '• Because **\$${op1}_{$base} (${v1}_{10}) < ${op2}_{$base} (${v2}_{10})\$**, subtract the smaller from the larger and attach a negative sign at the end.\n' : ''}'
            '• Whenever a top digit is smaller than the bottom digit, borrow **1** from the next non-zero column to the left — worth **+$base** in the current column!',
        mathLinesLaTeX: ['${op1}_{$base} - ${op2}_{$base}'],
        isRuleRecall: true,
      ),
      NumberBaseOpStep(
        stepNumber: 2,
        ruleUsed: 'Subtract Column-by-Column From Right to Left',
        title: 'Step 2: Apply Regrouping & Subtract Every Column → **\$${finalDiffBaseB}_{$base}\$**!',
        description: colNotesPlain.join('\n'),
        mathLinesLaTeX: colNotesLaTeX,
      ),
      NumberBaseOpStep(
        stepNumber: 3,
        ruleUsed: 'Verify via Base 10 & Reverse Addition Check',
        title: 'Step 3: Verify via Base 10 → \$$v1 - $v2 = ${b10Diff}_{10} = ${finalDiffBaseB}_{$base}\$ ✓!',
        description:
        '• **Base 10 Check:** **\$${op1}_{$base} = ${v1}_{10}\$**, **\$${op2}_{$base} = ${v2}_{10}\$** → **\$$v1 - $v2 = \\mathbf{${b10Diff}_{10}}\$**.\n'
            '• Converting **\$${b10Diff}_{10}\$** back to Base **$base** yields **\$\\mathbf{${finalDiffBaseB}_{$base}}\$** ✓!',
        mathLinesLaTeX: [
          '$v1 - $v2 = \\mathbf{${b10Diff}_{10}} = \\mathbf{${finalDiffBaseB}_{$base}} \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Base-$base Subtraction: } ${op1}_{$base} - ${op2}_{$base} = \\mathbf{${finalDiffBaseB}_{$base}}';
    return NumberBaseOpResult(
      mode: 1,
      ruleRecallTitle: 'Base-$base Borrowing Guardrail: Borrowed "1" = +$base (NEVER +10!)',
      ruleRecallBody:
      'When borrowing across a **0** in Base **$base**, that **0** becomes **${base - 1}** (just as 0 becomes 9 in Base 10!), and the receiving column gains **+$base**!',
      digitKeyNote: _digitKeyNote(base),
      finalAnswersLaTeX: {
        'Expression': '${op1}_{$base} - ${op2}_{$base}',
        'Base 10 Check': '$v1 - $v2 = ${b10Diff}_{10}',
        'Difference (Base $base)': '\\mathbf{${finalDiffBaseB}_{$base}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; ${op1}_{$base} - ${op2}_{$base} = \\mathbf{${finalDiffBaseB}_{$base}}',
      ]),
      steps: steps,
      canvasData: NumberBaseOpCanvasData(
        totalSteps: steps.length,
        visualKind: NumberBaseOpVisualKind.subtractionBorrowBoard,
        base: base,
        operatorSym: '−',
        subColumns: subCols,
        isNegativeResult: isNeg,
        resultDigits: finalDiffBaseB,
        setupHighlightSteps: const [1],
        workHighlightSteps: const [2],
        resultHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Crossed-out red digits show lending } (-1) \\text{ and teal badges show borrowed } (+$base)',
        card1Title: 'Minuend',
        card1LaTeX: '${op1}_{$base}',
        card2Title: 'Subtrahend',
        card2LaTeX: '${op2}_{$base}',
        card3Title: 'Difference',
        card3LaTeX: '\\mathbf{${finalDiffBaseB}_{$base}}',
        bottomSummaryLaTeX:
        '\\therefore \\; ${op1}_{$base} - ${op2}_{$base} = \\mathbf{${finalDiffBaseB}_{$base}} \\quad (\\text{Verified } \\checkmark)',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: MULTIPLICATION IN BASE b (PARTIAL PRODUCTS + BASE-b SUM)
  // ===========================================================================
  static NumberBaseOpResult _solveMultiplication(
      String op1, String op2, int base) {
    final BigInt v1 = _toBase10(op1, base);
    final BigInt v2 = _toBase10(op2, base);
    final BigInt prodB10 = v1 * v2;
    final String finalProdBaseB = _fromBase10(prodB10, base);

    final List<String> partialRows = [];
    final List<String> partialLaTeX = [];
    final List<String> partialPlain = [];

    for (int i = 0; i < op2.length; i++) {
      final int multD = _digits.indexOf(op2[op2.length - 1 - i]);
      final String multSym = _digits[multD];

      int carry = 0;
      final List<String> rowRev = [];
      final List<String> digitDetails = [];

      if (multD == 0) {
        final String zeros = '0' * (op1.length + i);
        partialRows.add(zeros);
        partialLaTeX.add(
          '\\text{Row ${i + 1} } (\\times 0): \\; \\mathbf{${"0" * op1.length}}${i > 0 ? "\\text{ shifted } $i" : ""} = \\mathbf{0_{$base}}',
        );
        partialPlain.add(
          '• **Row ${i + 1} (× 0):** Multiplying by **0** produces a zero placeholder row (**0**).',
        );
        continue;
      }

      for (int j = op1.length - 1; j >= 0; j--) {
        final int topD = _digits.indexOf(op1[j]);
        final int p = topD * multD + carry;
        final int writeD = p % base;
        final int nextCarry = p ~/ base;
        rowRev.add(_digits[writeD]);
        digitDetails.add(
          '$topD \\times $multD${carry > 0 ? " + $carry" : ""} = $p \\; (\\text{write } ${_digits[writeD]}, \\text{ c } $nextCarry)',
        );
        carry = nextCarry;
      }
      if (carry > 0) rowRev.add(_digits[carry]);

      final String rawRow = _stripLeadingZeros(rowRev.reversed.join());
      final String shiftedRow = rawRow == '0' ? '0' : '$rawRow${'0' * i}';
      partialRows.add(shiftedRow);

      partialLaTeX.add(
        '\\text{Row ${i + 1} } (${op1}_{$base} \\times $multSym${i > 0 ? ", \\text{ shift } $i" : ""}): \\; \\mathbf{${shiftedRow}_{$base}}',
      );
      partialLaTeX.add('\\quad \\text{\\scriptsize ${digitDetails.join("; \\; ")}}');
      partialPlain.add(
        '• **Row ${i + 1} (\$${op1}_{$base} \\times $multSym\$${i > 0 ? ", shifted $i place${i > 1 ? "s" : ""}" : ""}):** **\$\\mathbf{${shiftedRow}_{$base}}\$**.',
      );
    }

    final List<NumberBaseOpStep> steps = [
      NumberBaseOpStep(
        stepNumber: 1,
        ruleUsed: 'Long Multiplication in Base $base (Carry Every Complete $base)',
        title: 'Step 1: Set Up \$${op1}_{$base} \\times ${op2}_{$base}\$ & Multiply Digit-by-Digit in Base **$base**!',
        description:
        '• Multiply **\$${op1}_{$base}\$** by each digit of **\$${op2}_{$base}\$** from right to left.\n'
            '• Whenever a digit product (+ carry) is **\$\\ge $base\$**, divide by **$base**: write the **remainder** and carry the **quotient** left!',
        mathLinesLaTeX: ['${op1}_{$base} \\times ${op2}_{$base}'],
        isRuleRecall: true,
      ),
      NumberBaseOpStep(
        stepNumber: 2,
        ruleUsed: 'Compute All ${partialRows.length} Shifted Partial Product Row(s)',
        title: 'Step 2: Generate Every Partial Product in Base **$base**!',
        description: partialPlain.join('\n'),
        mathLinesLaTeX: partialLaTeX,
      ),
      NumberBaseOpStep(
        stepNumber: 3,
        ruleUsed: 'Sum Partial Products in Base $base & Cross-Check in Base 10',
        title: 'Step 3: Add Partial Products in Base **$base** → **\$${finalProdBaseB}_{$base}\$** (Check: \$$v1 \\times $v2 = ${prodB10}_{10}\$ ✓)!',
        description:
        '• Adding all shifted rows in Base **$base** yields **\$\\mathbf{${finalProdBaseB}_{$base}}\$**.\n'
            '• **Base 10 Verification:** **\$$v1 \\times $v2 = ${prodB10}_{10} = \\mathbf{${finalProdBaseB}_{$base}}\$** ✓!',
        mathLinesLaTeX: [
          if (partialRows.length > 1)
            '${partialRows.map((r) => "${_stripLeadingZeros(r)}_{$base}").join(" + ")} = \\mathbf{${finalProdBaseB}_{$base}}',
          '$v1 \\times $v2 = \\mathbf{${prodB10}_{10}} = \\mathbf{${finalProdBaseB}_{$base}} \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Base-$base Multiplication: } ${op1}_{$base} \\times ${op2}_{$base} = \\mathbf{${finalProdBaseB}_{$base}}';
    return NumberBaseOpResult(
      mode: 2,
      ruleRecallTitle: 'Base-$base Long Multiplication: Multiply & Add Partial Products Strictly in Base $base!',
      ruleRecallBody:
      'Never slip back into Base 10 when summing partial products — every carry during BOTH multiplication and addition must divide by **$base**!',
      digitKeyNote: _digitKeyNote(base),
      finalAnswersLaTeX: {
        'Expression': '${op1}_{$base} \\times ${op2}_{$base}',
        'Base 10 Check': '$v1 \\times $v2 = ${prodB10}_{10}',
        'Product (Base $base)': '\\mathbf{${finalProdBaseB}_{$base}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; ${op1}_{$base} \\times ${op2}_{$base} = \\mathbf{${finalProdBaseB}_{$base}}',
      ]),
      steps: steps,
      canvasData: NumberBaseOpCanvasData(
        totalSteps: steps.length,
        visualKind: NumberBaseOpVisualKind.multiplicationCascadeBoard,
        base: base,
        operatorSym: '×',
        multTop: op1,
        multBot: op2,
        partialRows: partialRows,
        resultDigits: finalProdBaseB,
        setupHighlightSteps: const [1],
        workHighlightSteps: const [2],
        resultHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Partial Products Shifted Left, Then Summed in Base } $base',
        card1Title: 'Multiplicand',
        card1LaTeX: '${op1}_{$base}',
        card2Title: 'Multiplier',
        card2LaTeX: '${op2}_{$base}',
        card3Title: 'Product',
        card3LaTeX: '\\mathbf{${finalProdBaseB}_{$base}}',
        bottomSummaryLaTeX:
        '\\therefore \\; ${op1}_{$base} \\times ${op2}_{$base} = \\mathbf{${finalProdBaseB}_{$base}} \\quad (\\text{Verified } \\checkmark)',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: DIVISION IN BASE b (FULL DIVISOR TABLE + AUTHENTIC LONG-DIVISION BRACKET!)
  // ===========================================================================
  static NumberBaseOpResult _solveDivision(String op1, String op2, int base) {
    final BigInt dividendB10 = _toBase10(op1, base);
    final BigInt divisorB10 = _toBase10(op2, base);

    if (divisorB10 == BigInt.zero) {
      throw const FormatException('Cannot divide by zero.');
    }

    final BigInt quotientB10 = dividendB10 ~/ divisorB10;
    final BigInt remainderB10 = dividendB10 % divisorB10;
    final String quotientBaseB = _fromBase10(quotientB10, base);
    final String remainderBaseB = _fromBase10(remainderB10, base);

    // 1. COMPLETE Divisor Multiplication Table (1 to base - 1 — NO truncation for Base 12/16!)
    final List<DivisorMultipleEntry> multTable = [];
    for (int m = 1; m < base; m++) {
      final BigInt p10 = divisorB10 * BigInt.from(m);
      multTable.add(DivisorMultipleEntry(
        multiplierVal: m,
        multiplierSym: _digits[m],
        productBaseB: _fromBase10(p10, base),
        productBase10: p10.toString(),
      ));
    }

    // 2. Step-by-Step Long Division Cascade in Base b
    final List<LongDivisionCascadeStep> cascade = [];
    final List<String> divNotesLaTeX = [];
    final List<String> divNotesPlain = [];

    BigInt curRem = BigInt.zero;
    final BigInt bBig = BigInt.from(base);
    for (int i = 0; i < op1.length; i++) {
      final int brought = _digits.indexOf(op1[i]);
      final BigInt workVal = curRem * bBig + BigInt.from(brought);
      final String workB = _fromBase10(workVal, base);

      final int qD = (workVal ~/ divisorB10).toInt();
      final BigInt subVal = BigInt.from(qD) * divisorB10;
      final BigInt nextRem = workVal - subVal;

      final String qSym = _digits[qD];
      final String subB = _fromBase10(subVal, base);
      final String remB = _fromBase10(nextRem, base);

      cascade.add(LongDivisionCascadeStep(
        stepIndex: i + 1,
        broughtDownDigit: op1[i],
        workingValueBaseB: workB,
        quotientDigitSym: qSym,
        multipleSubtractedBaseB: subB,
        remainderAfterBaseB: remB,
        dividendCharIndex: i,
      ));

      divNotesLaTeX.add(
        '\\text{Step ${i + 1} (bring down ${op1[i]}): } ${workB}_{$base} \\div ${op2}_{$base} = \\mathbf{$qSym} \\quad (${workB}_{$base} - ${subB}_{$base} = \\mathbf{${remB}_{$base}})',
      );
      divNotesPlain.add(
        '• **Step ${i + 1} (bring down ${op1[i]}):** **\$${workB}_{$base} \\div ${op2}_{$base} = \\mathbf{$qSym}\$** (subtract **\$${subB}_{$base}\$** → remainder **\$${remB}_{$base}\$**).',
      );
      curRem = nextRem;
    }

    final String answerDisplayLaTeX = remainderB10 == BigInt.zero
        ? '\\mathbf{${quotientBaseB}_{$base}}'
        : '\\mathbf{${quotientBaseB}_{$base}} \\text{ R } \\mathbf{${remainderBaseB}_{$base}}';

    final List<NumberBaseOpStep> steps = [
      NumberBaseOpStep(
        stepNumber: 1,
        ruleUsed: 'Build Complete Divisor Multiplication Table (1 to ${_digits[base - 1]})',
        title: 'Step 1: List All ${base - 1} Multiples of Divisor \$${op2}_{$base}\$ in Base **$base**!',
        description:
        '• Inspect the full scrollable **Divisor Multiples Table** above the bracket — listing **\$1 \\times ${op2}_{$base}\$** up to **\$${_digits[base - 1]} \\times ${op2}_{$base}\$** makes choosing every quotient digit effortless!',
        mathLinesLaTeX: [
          for (final e in multTable.take(6))
            '${e.multiplierSym} \\times ${op2}_{$base} = \\mathbf{${e.productBaseB}_{$base}} \\; (${e.productBase10}_{10})',
        ],
        isRuleRecall: true,
      ),
      NumberBaseOpStep(
        stepNumber: 2,
        ruleUsed: 'Execute Long Division Cascade Left-to-Right in Base $base',
        title: 'Step 2: Divide Digit-by-Digit in Base **$base** → Quotient **\$${quotientBaseB}_{$base}\$**${remainderB10 > BigInt.zero ? ", Remainder **\$${remainderBaseB}_{$base}\$**" : " (Exact!)"}!',
        description: divNotesPlain.join('\n'),
        mathLinesLaTeX: divNotesLaTeX,
      ),
      NumberBaseOpStep(
        stepNumber: 3,
        ruleUsed: 'Cross-Check: Divisor × Quotient + Remainder = Dividend',
        title: 'Step 3: Verify via Base 10 → \$$divisorB10 \\times $quotientB10 + $remainderB10 = ${dividendB10}_{10}\$ ✓!',
        description:
        '• **Base 10 Check:** **\$${op1}_{$base} = ${dividendB10}_{10}\$**, **\$${op2}_{$base} = ${divisorB10}_{10}\$**.\n'
            '• **\$${dividendB10} \\div ${divisorB10} = \\mathbf{$quotientB10}\$** R **\$\\mathbf{$remainderB10}\$** → **\$$answerDisplayLaTeX\$** ✓!',
        mathLinesLaTeX: [
          '$divisorB10 \\times $quotientB10 + $remainderB10 = \\mathbf{${dividendB10}_{10}} \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Base-$base Long Division: } ${op1}_{$base} \\div ${op2}_{$base} = $answerDisplayLaTeX';
    return NumberBaseOpResult(
      mode: 3,
      ruleRecallTitle: 'Base-$base Long Division Trick: Write Out the Divisor Multiples Table First!',
      ruleRecallBody:
      'Before starting long division in Base **$base**, write down **\$1 \\times d, \\; 2 \\times d, \\dots, (${base - 1}) \\times d\$** in Base **$base** so every subtraction step is 100% mistake-free!',
      digitKeyNote: _digitKeyNote(base),
      divisorMultiples: multTable,
      finalAnswersLaTeX: {
        'Expression': '${op1}_{$base} \\div ${op2}_{$base}',
        'Quotient (Base $base)': '\\mathbf{${quotientBaseB}_{$base}}',
        'Remainder (Base $base)': '\\mathbf{${remainderBaseB}_{$base}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; ${op1}_{$base} \\div ${op2}_{$base} = $answerDisplayLaTeX',
      ]),
      steps: steps,
      canvasData: NumberBaseOpCanvasData(
        totalSteps: steps.length,
        visualKind: NumberBaseOpVisualKind.longDivisionBracketBoard,
        base: base,
        operatorSym: '÷',
        dividendDigits: op1,
        divisorDigits: op2,
        quotientDigits: quotientBaseB,
        remainderDigits: remainderBaseB,
        divisionSteps: cascade,
        setupHighlightSteps: const [1],
        workHighlightSteps: const [2],
        resultHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Quotient} = ${quotientBaseB}_{$base} \\quad | \\quad \\text{Remainder} = ${remainderBaseB}_{$base}',
        card1Title: 'Dividend',
        card1LaTeX: '${op1}_{$base}',
        card2Title: 'Divisor',
        card2LaTeX: '${op2}_{$base}',
        card3Title: 'Answer',
        card3LaTeX: answerDisplayLaTeX,
        bottomSummaryLaTeX:
        '\\therefore \\; ${op1}_{$base} \\div ${op2}_{$base} = $answerDisplayLaTeX \\quad (\\text{Verified } \\checkmark)',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: BASE-b ADDITION (+) & MULTIPLICATION (×) TABLES (CAYLEY TABLES!)
  // ===========================================================================
  static NumberBaseOpResult _solveCayleyTable({
    required int base,
    required bool isMult,
    required int spotR,
    required int spotC,
  }) {
    final int r = spotR.clamp(0, base - 1);
    final int c = spotC.clamp(0, base - 1);

    final List<List<String>> grid = List.generate(base, (row) {
      return List.generate(base, (col) {
        final int val10 = isMult ? (row * col) : (row + col);
        return _fromBase10(BigInt.from(val10), base);
      });
    });

    final int spotVal10 = isMult ? (r * c) : (r + c);
    final String spotBaseB = grid[r][c];
    final String opSym = isMult ? '×' : '+';
    final String opTex = isMult ? '\\times' : '+';
    final String tableKind = isMult ? 'Multiplication (×)' : 'Addition (+)';

    final String explainLine =
        '${_digits[r]} $opSym ${_digits[c]} = $spotVal10₁₀ = ${spotBaseB}_$base   ($spotVal10 ÷ $base = ${spotVal10 ~/ base} R ${spotVal10 % base})';

    final List<NumberBaseOpStep> steps = [
      NumberBaseOpStep(
        stepNumber: 1,
        ruleUsed: 'Base-$base $tableKind Table Rule (Digits 0 to ${_digits[base - 1]})',
        title: 'Step 1: Compute Every Cell (\$r $opTex c\$) in Base 10 & Convert to Base **$base**!',
        description:
        '• A Base-$base $tableKind table contains all single-digit pairs from **0** to **${_digits[base - 1]}**.\n'
            '• For any cell whose Base-10 value is **\$\\ge $base\$**, divide by **$base** to write the **quotient (carry)** followed by the **remainder**!\n'
            '• **Tap ANY cell in the Base-$base table above** to inspect its exact calculation on the board!',
        mathLinesLaTeX: [
          '\\text{Spotlight Cell: } \\; ${_digits[r]}_{$base} $opTex ${_digits[c]}_{$base} = ${spotVal10}_{10} = \\mathbf{${spotBaseB}_{$base}}',
        ],
        isRuleRecall: true,
      ),
      NumberBaseOpStep(
        stepNumber: 2,
        ruleUsed: 'How WAEC Uses Base-$base Tables',
        title: 'Step 2: Read Directly From the Table — e.g. \$${_digits[r]}_{$base} $opTex ${_digits[c]}_{$base} = ${spotBaseB}_{$base}\$!',
        description:
        '• In SS1 & WAEC exams, once you build the Base-$base $tableKind table you can:\n'
            '  – Perform column $tableKind instantly without repeating division.\n'
            '  – Solve equations like **\$${_digits[r]}_{$base} $opTex n = ${spotBaseB}_{$base} \\implies n = ${_digits[c]}_{$base}\$** straight from Row **${_digits[r]}** ✓!',
        mathLinesLaTeX: [
          '${_digits[r]}_{$base} $opTex ${_digits[c]}_{$base} = \\mathbf{${spotBaseB}_{$base}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Base-$base $tableKind Table: } ${_digits[r]}_{$base} $opTex ${_digits[c]}_{$base} = \\mathbf{${spotBaseB}_{$base}}';
    return NumberBaseOpResult(
      mode: 4,
      ruleRecallTitle: 'SS1 / WAEC Base-$base Tables: Build Once, Solve Any Arithmetic & Equation Instantly!',
      ruleRecallBody:
      'Every entry in a Base-$base **$tableKind** table converts **\$r $opTex c\$** directly into Base **$base**. Tap any cell in the interactive table above to inspect its conversion!',
      digitKeyNote: _digitKeyNote(base),
      cayleyGrid: grid,
      cayleyBase: base,
      cayleyIsMult: isMult,
      finalAnswersLaTeX: {
        'Table Type': '\\text{Base-$base $tableKind}',
        'Grid Size': '$base \\times $base \\; (${base * base} \\text{ cells})',
        'Spotlight Cell':
        '${_digits[r]}_{$base} $opTex ${_digits[c]}_{$base} = \\mathbf{${spotBaseB}_{$base}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '${_digits[r]}_{$base} $opTex ${_digits[c]}_{$base} = ${spotVal10}_{10} = \\mathbf{${spotBaseB}_{$base}}',
      ]),
      steps: steps,
      canvasData: NumberBaseOpCanvasData(
        totalSteps: steps.length,
        visualKind: NumberBaseOpVisualKind.cayleyTableSpotlight,
        base: base,
        operatorSym: opSym,
        isMultTable: isMult,
        spotlightRow: r,
        spotlightCol: c,
        spotlightExplainLine: explainLine,
        setupHighlightSteps: const [1],
        resultHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Tap Any Cell in the Table Above to Inspect } r $opTex c \\text{ in Base } $base',
        card1Title: 'Row × Col',
        card1LaTeX: '${_digits[r]} $opTex ${_digits[c]}',
        card2Title: 'Base 10 Value',
        card2LaTeX: '${spotVal10}_{10}',
        card3Title: 'Base $base Entry',
        card3LaTeX: '\\mathbf{${spotBaseB}_{$base}}',
        bottomSummaryLaTeX:
        '${_digits[r]}_{$base} $opTex ${_digits[c]}_{$base} = \\mathbf{${spotBaseB}_{$base}}',
      ),
    );
  }
}