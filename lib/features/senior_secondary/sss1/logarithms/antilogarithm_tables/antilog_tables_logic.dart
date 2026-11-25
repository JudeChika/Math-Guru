import 'dart:math' as math;
import 'antilog_tables_models.dart';

class _CombFactor {
  final double base;
  final String baseRaw;
  final double power; // e.g. 2, 0.5, 1/3
  final String powerDisplayLaTeX;
  final bool isRoot;
  final int rootIndex;

  const _CombFactor({
    required this.base,
    required this.baseRaw,
    required this.power,
    required this.powerDisplayLaTeX,
    this.isRoot = false,
    this.rootIndex = 1,
  });
}

class AntilogTablesLogic {
  // ===========================================================================
  // CURATED PRACTICE & WAEC/SSCE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<AntilogTablesPreset> examPresets = [
    AntilogTablesPreset(
      chipLabel: "Antilog Lookup: antilog(2.4485)",
      mode: 0,
      input1: "2.4485",
    ),
    AntilogTablesPreset(
      chipLabel: "Antilog Lookup: antilog(0.5663)",
      mode: 0,
      input1: "0.5663",
    ),
    AntilogTablesPreset(
      chipLabel: "Antilog Lookup: antilog(1.5658)",
      mode: 0,
      input1: "1.5658",
    ),
    AntilogTablesPreset(
      chipLabel: "Antilog Lookup: antilog(5.0813)",
      mode: 0,
      input1: "5.0813",
    ),
    AntilogTablesPreset(
      chipLabel: "Multiply (No.|Log): 71.056 × 9.1837",
      mode: 1,
      input1: "71.056",
      input2: "9.1837",
      subOption: "mul",
    ),
    AntilogTablesPreset(
      chipLabel: "Multiply (No.|Log): 507.8 × 6.51",
      mode: 1,
      input1: "507.8",
      input2: "6.51",
      subOption: "mul",
    ),
    AntilogTablesPreset(
      chipLabel: "Divide (No.|Log): 53.24 ÷ 9.351",
      mode: 1,
      input1: "53.24",
      input2: "9.351",
      subOption: "div",
    ),
    AntilogTablesPreset(
      chipLabel: "Divide (No.|Log): 352.83 ÷ 24.350",
      mode: 1,
      input1: "352.83",
      input2: "24.350",
      subOption: "div",
    ),
    AntilogTablesPreset(
      chipLabel: "Power (No.|Log): (27.52)²",
      mode: 2,
      input1: "27.52",
      input2: "2",
      input3: "1",
    ),
    AntilogTablesPreset(
      chipLabel: "Power (No.|Log): (3.096)¹⁰",
      mode: 2,
      input1: "3.096",
      input2: "10",
      input3: "1",
    ),
    AntilogTablesPreset(
      chipLabel: "4th Root (No.|Log): ⁴√854",
      mode: 2,
      input1: "854",
      input2: "1",
      input3: "4",
    ),
    AntilogTablesPreset(
      chipLabel: "Cube Root (No.|Log): ∛972.7",
      mode: 2,
      input1: "972.7",
      input2: "1",
      input3: "3",
    ),
    AntilogTablesPreset(
      chipLabel: "Combined Root: √((9.6230 × 2.340) ÷ (5.310 × 3.721))",
      mode: 3,
      input1: "9.6230 * 2.340",
      input2: "5.310 * 3.721",
      input3: "1",
      input4: "2",
    ),
    AntilogTablesPreset(
      chipLabel: "WAEC Combined: ((35.20)² × (17.45)^(1/2)) ÷ ((3.15)⁴ × 8.150)",
      mode: 3,
      input1: "35.20^2 * 17.45^(1/2)",
      input2: "3.15^4 * 8.150",
      input3: "1",
      input4: "1",
    ),
    AntilogTablesPreset(
      chipLabel: "WAEC Combined: (4.078)³ ÷ √631.6",
      mode: 3,
      input1: "4.078^3",
      input2: "631.6^(1/2)",
      input3: "1",
      input4: "1",
    ),
    AntilogTablesPreset(
      chipLabel: "WAEC Combined: ((36.12)³ × 750.9) ÷ ((113.2)² × √92.5)",
      mode: 3,
      input1: "36.12^3 * 750.9",
      input2: "113.2^2 * 92.5^(1/2)",
      input3: "1",
      input4: "1",
    ),
    AntilogTablesPreset(
      chipLabel: "5th Root of Cube: ⁵√((92.83 ÷ 64.89)³)",
      mode: 3,
      input1: "92.83",
      input2: "64.89",
      input3: "3",
      input4: "5",
    ),
  ];

  // ===========================================================================
  // 4-FIGURE LOG & ANTILOG TABLE HELPERS
  // ===========================================================================
  static double log4(double v) {
    final double raw = math.log(v) / math.ln10;
    return double.parse(raw.toStringAsFixed(4));
  }

  static String fmtLog4(double v) => v.toStringAsFixed(4);

  /// Computes standard 4-figure antilogarithm table base entry for row (.00 to .99) and col (0..9).
  static int antilogTableBaseEntry(int row, int col) {
    final double mant = (row * 10 + col) / 1000.0; // in [0.000, 0.999]
    return (math.pow(10.0, mant) * 1000.0).round();
  }

  /// Computes standard 4-figure antilog table Mean Difference entry for row (0..99) and diffDigit (1..9).
  static int antilogTableMeanDiff(int row, int diffDigit) {
    if (diffDigit <= 0) return 0;
    final double step =
        (math.pow(10.0, (row + 1) / 100.0) - math.pow(10.0, row / 100.0)) *
            1000.0 /
            10.0;
    return (step * diffDigit / 10.0).round();
  }

  /// Evaluates 4-figure antilog of `logVal` returning the 4-digit figure string & final decimal value.
  static ({
  int characteristic,
  String mantissa4,
  int row,
  int col,
  int diffDigit,
  int baseEntry,
  int diffEntry,
  int fig4,
  String fig4Str,
  double finalValue,
  String finalFormatted,
  String final2dp,
  }) computeAntilog4(double logVal) {
    final int c = logVal.floor();
    double mant = logVal - c;
    int mant4Int = (mant * 10000.0).round();
    int effChar = c;
    if (mant4Int >= 10000) {
      mant4Int = 0;
      effChar += 1;
    }
    final String mantStr = mant4Int.toString().padLeft(4, '0');
    final int row = int.parse(mantStr.substring(0, 2)); // 00..99
    final int col = int.parse(mantStr[2]); // 0..9
    final int diffDigit = int.parse(mantStr[3]); // 0..9

    final int baseEntry = antilogTableBaseEntry(row, col);
    final int diffEntry = antilogTableMeanDiff(row, diffDigit);
    final int fig4 = baseEntry + diffEntry;
    final String fig4Str = fig4.toString().padLeft(4, '0');

    final double mantissaVal = fig4 / 1000.0; // e.g. 2.808
    final double finalVal = mantissaVal * math.pow(10.0, effChar);

    // Format to 4 significant figures cleanly
    String finalStr;
    if (effChar >= 3) {
      finalStr = (mantissaVal * math.pow(10.0, effChar)).round().toString();
    } else if (effChar >= 0) {
      final int decs = 3 - effChar;
      finalStr = finalVal.toStringAsFixed(decs);
    } else {
      final int decs = 3 + effChar.abs();
      finalStr = finalVal.toStringAsFixed(decs);
    }

    return (
    characteristic: effChar,
    mantissa4: mantStr,
    row: row,
    col: col,
    diffDigit: diffDigit,
    baseEntry: baseEntry,
    diffEntry: diffEntry,
    fig4: fig4,
    fig4Str: fig4Str,
    finalValue: finalVal,
    finalFormatted: finalStr,
    final2dp: finalVal.toStringAsFixed(2),
    );
  }

  static String _buildAntilogRowLaTeX({
    required int row,
    required int activeCol,
    required int activeDiff,
  }) {
    final String rowLabel = '.${row.toString().padLeft(2, '0')}';
    final List<String> colHeaders =
    List.generate(10, (c) => c == activeCol ? '\\mathbf{$c}' : '$c');
    final List<String> diffHeaders = List.generate(
        9, (i) => (i + 1) == activeDiff ? '\\mathbf{${i + 1}}' : '${i + 1}');

    final List<String> mainVals = List.generate(10, (c) {
      final String s = antilogTableBaseEntry(row, c).toString().padLeft(4, '0');
      return c == activeCol ? '\\mathbf{[$s]}' : s;
    });

    final List<String> diffVals = List.generate(9, (i) {
      final int d = i + 1;
      final int v = antilogTableMeanDiff(row, d);
      return d == activeDiff ? '\\mathbf{[$v]}' : '$v';
    });

    return "\\begin{array}{|c|cccccccccc|ccccccccc|} \\hline "
        "\\textbf{x} & \\multicolumn{10}{c|}{\\textbf{Main Columns (0–9)}} & \\multicolumn{9}{c|}{\\textbf{Mean Differences (1–9)}} \\\\ \\hline "
        "\\mathbf{$rowLabel} & ${colHeaders.join(' & ')} & ${diffHeaders.join(' & ')} \\\\ \\hline "
        "\\mathbf{$rowLabel} & ${mainVals.join(' & ')} & ${diffVals.join(' & ')} \\\\ \\hline "
        "\\end{array}";
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static AntilogTablesResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String input3 = '',
    String input4 = '',
    String subOption = '',
  }) {
    try {
      if (mode == 0) {
        return _solvePureAntilog(input1);
      } else if (mode == 1) {
        return _solveMulDiv(input1, input2, input3, subOption == 'div');
      } else if (mode == 2) {
        return _solvePowerOrRoot(input1, input2, input3);
      } else {
        return _solveCombinedOperations(input1, input2, input3, input4);
      }
    } catch (e) {
      return AntilogTablesResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: PURE 4-FIGURE ANTILOGARITHM TABLE LOOKUP
  // ===========================================================================
  static AntilogTablesResult _solvePureAntilog(String rawLog) {
    final String clean = rawLog.trim().replaceAll(' ', '');
    final double? val = double.tryParse(clean);
    if (val == null || val < -6 || val > 10) {
      throw const FormatException(
        'Please enter a valid logarithm value between -6 and 10 (e.g. 2.4485, 0.5663, or 5.0813).',
      );
    }

    final a = computeAntilog4(val);
    final String rowStr = '.${a.row.toString().padLeft(2, '0')}';
    final String baseStr = a.baseEntry.toString().padLeft(4, '0');
    final String stdMant = '${a.fig4Str[0]}.${a.fig4Str.substring(1)}';
    final String tableRowLaTeX = _buildAntilogRowLaTeX(
      row: a.row,
      activeCol: a.col,
      activeDiff: a.diffDigit,
    );

    final String decimalRuleText = a.characteristic >= 0
        ? 'Since the characteristic is ${a.characteristic}, there are ${a.characteristic} + 1 = ${a.characteristic + 1} digit(s) before the decimal point.'
        : 'Since the characteristic is ${a.characteristic}, shift the decimal point ${a.characteristic.abs()} place(s) to the left.';

    return AntilogTablesResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Characteristic": "${a.characteristic}",
        "4-Figure Reading": a.fig4Str,
        "Antilogarithm": "\\mathbf{${a.finalFormatted}}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Find } \\text{antilog}($clean) \\textbf{ Using 4-Figure Antilogarithm Tables}",
        "",
        "\\textbf{Step 1: Separate the Characteristic \\& Mantissa}",
        "$clean \\implies \\text{Characteristic} = \\mathbf{${a.characteristic}}, \\quad \\text{Mantissa} = \\mathbf{.${a.mantissa4}}",
        "",
        "\\textbf{Step 2: Look Up } .${a.mantissa4} \\textbf{ in the Antilogarithm Table}",
        tableRowLaTeX,
        "\\bullet \\text{ Read } \\mathbf{$rowStr} \\text{ under } \\mathbf{${a.col}} = $baseStr",
        if (a.diffDigit > 0)
          "\\bullet \\text{ Add Mean Difference } \\mathbf{${a.diffDigit}} = +${a.diffEntry} \\implies $baseStr + ${a.diffEntry} = \\mathbf{${a.fig4Str}}"
        else
          "\\bullet \\text{ 4th digit is 0 (no difference added)} \\implies \\mathbf{${a.fig4Str}}",
        "",
        "\\textbf{Step 3: Place the Decimal Point Using the Characteristic } (${a.characteristic})",
        "\\text{antilog}($clean) = $stdMant \\times 10^{${a.characteristic}} = \\mathbf{${a.finalFormatted}}",
      ],
      steps: [
        AntilogTablesStep(
          title: "Step 1: Separate Characteristic (${a.characteristic}) and Mantissa (.${a.mantissa4})",
          description:
          "• Only the fractional part (mantissa \$.${a.mantissa4}\$) is looked up in the antilogarithm table.\n"
              "• The integer part (characteristic = ${a.characteristic}) determines where the decimal point goes in the final answer.",
          mathLinesLaTeX: [
            "\\text{Characteristic} = ${a.characteristic}, \\quad \\text{Mantissa} = .${a.mantissa4}",
          ],
        ),
        AntilogTablesStep(
          title:
          "Step 2: Read Row $rowStr Under Column ${a.col} & Add Difference ${a.diffDigit}",
          description: a.diffDigit > 0
              ? "• In the antilogarithm table, read **$rowStr** under **${a.col}** = **$baseStr**, then add Difference **${a.diffDigit}** (**+${a.diffEntry}**) to get **${a.fig4Str}**."
              : "• In the antilogarithm table, read **$rowStr** under **${a.col}** = **${a.fig4Str}**.",
          mathLinesLaTeX: [tableRowLaTeX],
        ),
        AntilogTablesStep(
          title: "Step 3: Position the Decimal Point via Standard Form",
          description:
          "• Write the 4 digits as \$$stdMant \\times 10^{${a.characteristic}}\$.\n"
              "• $decimalRuleText → **${a.finalFormatted}**.",
          mathLinesLaTeX: [
            "\\therefore \\; \\text{antilog}($clean) = $stdMant \\times 10^{${a.characteristic}} = \\mathbf{${a.finalFormatted}}",
          ],
        ),
      ],
      canvasData: AntilogTablesCanvasData(
        headerLaTeX:
        "\\text{4-Figure Antilogarithm Table Lookup: } \\text{antilog}($clean) = \\mathbf{${a.finalFormatted}}",
        subHeaderLaTeX:
        "\\text{Row } $rowStr \\text{ under } ${a.col} = $baseStr + \\text{Diff } ${a.diffDigit} (${a.diffEntry}) = ${a.fig4Str}",
        card1Title: "Characteristic",
        card1LaTeX: "${a.characteristic}",
        card2Title: "4-Digit Figure",
        card2LaTeX: a.fig4Str,
        card3Title: "Antilog Value",
        card3LaTeX: "\\mathbf{${a.finalFormatted}}",
        mainBoxLaTeX: tableRowLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; \\text{antilog}($clean) = $stdMant \\times 10^{${a.characteristic}} = \\mathbf{${a.finalFormatted}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: MULTIPLICATION & DIVISION USING `No. | Log` TABLES
  // ===========================================================================
  static AntilogTablesResult _solveMulDiv(
      String raw1,
      String raw2,
      String raw3,
      bool isDiv,
      ) {
    final double? a = double.tryParse(raw1.trim());
    final double? b = double.tryParse(raw2.trim());
    if (a == null || b == null || a <= 0 || b <= 0) {
      throw const FormatException(
        'Please enter positive numbers (e.g. 71.056 and 9.1837, or 53.24 and 9.351).',
      );
    }

    final double? c =
    (!isDiv && raw3.trim().isNotEmpty) ? double.tryParse(raw3.trim()) : null;
    if (!isDiv && raw3.trim().isNotEmpty && (c == null || c <= 0)) {
      throw const FormatException('Third number must be a positive number.');
    }

    final double logA = log4(a);
    final double logB = log4(b);
    final double? logC = c != null ? log4(c) : null;

    final double resLog =
    isDiv ? (logA - logB) : (logA + logB + (logC ?? 0.0));
    final anti = computeAntilog4(resLog);

    final String opSym = isDiv ? '\\div' : '\\times';
    final String exprLaTeX = c != null
        ? "${raw1.trim()} \\times ${raw2.trim()} \\times ${raw3.trim()}"
        : "${raw1.trim()} $opSym ${raw2.trim()}";

    // Authentic Textbook `No. | Log` Table!
    final StringBuffer tb = StringBuffer();
    tb.write("\\begin{array}{l|r} \\textbf{No.} & \\textbf{Log} \\\\ \\hline ");
    tb.write("${raw1.trim()} & ${fmtLog4(logA)} \\\\ ");
    if (isDiv) {
      tb.write("${raw2.trim()} & -\\;${fmtLog4(logB)} \\\\ \\hline ");
    } else if (c == null) {
      tb.write("${raw2.trim()} & +\\;${fmtLog4(logB)} \\\\ \\hline ");
    } else {
      tb.write("${raw2.trim()} & ${fmtLog4(logB)} \\\\ ");
      tb.write("${raw3.trim()} & +\\;${fmtLog4(logC!)} \\\\ \\hline ");
    }
    tb.write(
        "\\text{Antilog } \\mathbf{${anti.fig4Str}} & \\mathbf{${fmtLog4(resLog)}} \\\\ \\hline \\end{array}");
    final String noLogTable = tb.toString();

    return AntilogTablesResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Expression": exprLaTeX,
        "Resulting Log": fmtLog4(resLog),
        "Final Answer (4 s.f.)": "\\mathbf{${anti.finalFormatted}}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Evaluate } $exprLaTeX \\textbf{ Using Logarithm Tables}",
        "",
        "\\textbf{Step 1: Look Up the 4-Figure Logarithm of Each Number}",
        "\\bullet \\; \\log_{10}(${raw1.trim()}) = ${fmtLog4(logA)}",
        "\\bullet \\; \\log_{10}(${raw2.trim()}) = ${fmtLog4(logB)}",
        if (c != null) "\\bullet \\; \\log_{10}(${raw3.trim()}) = ${fmtLog4(logC!)}",
        "",
        "\\textbf{Step 2: Set Out the } \\mathbf{\\text{No. } | \\text{ Log}} \\textbf{ Table (${isDiv ? 'Subtract Logs for Division' : 'Add Logs for Multiplication'})}",
        noLogTable,
        "",
        "\\textbf{Step 3: Take the Antilogarithm of } ${fmtLog4(resLog)}",
        "\\text{antilog}(${fmtLog4(resLog)}) \\implies \\text{4-figure digits } ${anti.fig4Str}, \\; \\text{characteristic } ${anti.characteristic}",
        "\\therefore \\; $exprLaTeX = \\mathbf{${anti.finalFormatted}}",
      ],
      steps: [
        AntilogTablesStep(
          title: "Step 1: Find the 4-Figure Logarithm of Every Number",
          description:
          "• Look up each number's characteristic and 4-figure mantissa from the logarithm tables.",
          mathLinesLaTeX: [
            "\\log(${raw1.trim()}) = ${fmtLog4(logA)}, \\quad \\log(${raw2.trim()}) = ${fmtLog4(logB)}${c != null ? ', \\quad \\log(${raw3.trim()}) = ${fmtLog4(logC!)}' : ''}",
          ],
        ),
        AntilogTablesStep(
          title: isDiv
              ? "Step 2: Subtract the Logarithms in a No. | Log Table"
              : "Step 2: Add the Logarithms in a No. | Log Table",
          description: isDiv
              ? "• By the division law of logarithms (\$\\log(a \\div b) = \\log a - \\log b\$), subtract the second logarithm from the first: \$${fmtLog4(logA)} - ${fmtLog4(logB)} = ${fmtLog4(resLog)}\$."
              : "• By the multiplication law of logarithms (\$\\log(a \\times b) = \\log a + \\log b\$), add all logarithms to obtain \$${fmtLog4(resLog)}\$.",
          mathLinesLaTeX: [noLogTable],
        ),
        AntilogTablesStep(
          title: "Step 3: Find the Antilogarithm of \$${fmtLog4(resLog)}\$",
          description:
          "• Look up \$.${anti.mantissa4}\$ in the antilog table → **${anti.fig4Str}**.\n"
              "• Place the decimal point using characteristic **${anti.characteristic}** → **${anti.finalFormatted}**.",
          mathLinesLaTeX: [
            "\\therefore \\; $exprLaTeX = \\mathbf{${anti.finalFormatted}}",
          ],
        ),
      ],
      canvasData: AntilogTablesCanvasData(
        headerLaTeX: "\\text{Log Table ${isDiv ? 'Division' : 'Multiplication'}: } $exprLaTeX",
        subHeaderLaTeX: isDiv
            ? "\\text{Rule: Subtract logarithms } \\longrightarrow \\text{ Take Antilog}"
            : "\\text{Rule: Add logarithms } \\longrightarrow \\text{ Take Antilog}",
        card1Title: "Combined Log",
        card1LaTeX: fmtLog4(resLog),
        card2Title: "Antilog Digits",
        card2LaTeX: anti.fig4Str,
        card3Title: "Final Answer",
        card3LaTeX: "\\mathbf{${anti.finalFormatted}}",
        mainBoxLaTeX: noLogTable,
        bottomSummaryLaTeX: "\\therefore \\; $exprLaTeX = \\mathbf{${anti.finalFormatted}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 2: POWERS & ROOTS USING `No. | Log` TABLES: (a^p)^(1/q) = q√(a^p)
  // ===========================================================================
  static AntilogTablesResult _solvePowerOrRoot(
      String rawBase,
      String rawPow,
      String rawRoot,
      ) {
    final double? a = double.tryParse(rawBase.trim());
    final int? p = int.tryParse(rawPow.trim().isEmpty ? '1' : rawPow.trim());
    final int? q = int.tryParse(rawRoot.trim().isEmpty ? '1' : rawRoot.trim());

    if (a == null || a <= 0 || p == null || q == null || q < 1) {
      throw const FormatException(
        'Enter a positive base (e.g. 27.52 or 854), integer power p, and root index q ≥ 1.',
      );
    }

    final double logA = log4(a);
    final double afterPow = double.parse((logA * p).toStringAsFixed(4));
    final double finalLog = double.parse((afterPow / q).toStringAsFixed(4));
    final anti = computeAntilog4(finalLog);

    String exprLaTeX;
    if (q == 1) {
      exprLaTeX = "(${rawBase.trim()})^{$p}";
    } else if (p == 1) {
      exprLaTeX = q == 2
          ? "\\sqrt{${rawBase.trim()}}"
          : "\\sqrt[$q]{${rawBase.trim()}}";
    } else {
      exprLaTeX = q == 2
          ? "\\sqrt{(${rawBase.trim()})^{$p}}"
          : "\\sqrt[$q]{(${rawBase.trim()})^{$p}}";
    }

    // Authentic `No. | Log` Table
    final StringBuffer tb = StringBuffer();
    tb.write("\\begin{array}{l|r} \\textbf{No.} & \\textbf{Log} \\\\ \\hline ");
    tb.write("${rawBase.trim()} & ${fmtLog4(logA)} \\\\ ");
    if (p != 1 && q == 1) {
      tb.write("(${rawBase.trim()})^{$p} & ${fmtLog4(logA)} \\times $p \\\\ \\hline ");
      tb.write(" & \\mathbf{${fmtLog4(finalLog)}} \\\\ \\hline ");
    } else if (p == 1 && q > 1) {
      tb.write("$exprLaTeX & ${fmtLog4(logA)} \\div $q \\\\ \\hline ");
      tb.write(" & \\mathbf{${fmtLog4(finalLog)}} \\\\ \\hline ");
    } else {
      tb.write("(${rawBase.trim()})^{$p} & ${fmtLog4(logA)} \\times $p = ${fmtLog4(afterPow)} \\\\ ");
      tb.write("$exprLaTeX & ${fmtLog4(afterPow)} \\div $q \\\\ \\hline ");
      tb.write(" & \\mathbf{${fmtLog4(finalLog)}} \\\\ \\hline ");
    }
    tb.write(
        "\\text{Antilog } \\mathbf{${anti.fig4Str}} & \\mathbf{${anti.finalFormatted}} \\\\ \\hline \\end{array}");
    final String noLogTable = tb.toString();

    return AntilogTablesResult(
      mode: 2,
      finalAnswersLaTeX: {
        "Expression": exprLaTeX,
        "Final Log": fmtLog4(finalLog),
        "Answer (4 s.f.)": "\\mathbf{${anti.finalFormatted}}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Evaluate } $exprLaTeX \\textbf{ Using Logarithm Tables}",
        "",
        "\\textbf{Step 1: Find } \\log_{10}(${rawBase.trim()})",
        "\\log_{10}(${rawBase.trim()}) = ${fmtLog4(logA)}",
        "",
        "\\textbf{Step 2: Apply Power / Root Rule in the } \\mathbf{\\text{No. } | \\text{ Log}} \\textbf{ Table}",
        if (p != 1) "\\bullet \\text{ Multiply log by power } $p: \\; ${fmtLog4(logA)} \\times $p = ${fmtLog4(afterPow)}",
        if (q > 1) "\\bullet \\text{ Divide log by root } $q: \\; ${fmtLog4(afterPow)} \\div $q = \\mathbf{${fmtLog4(finalLog)}}",
        noLogTable,
        "",
        "\\textbf{Step 3: Take the Antilogarithm of } ${fmtLog4(finalLog)}",
        "\\therefore \\; $exprLaTeX = \\mathbf{${anti.finalFormatted}}",
      ],
      steps: [
        AntilogTablesStep(
          title: "Step 1: Look Up \$\\log_{10}(${rawBase.trim()}) = ${fmtLog4(logA)}\$",
          description:
          "• First find the 4-figure logarithm of the base number ${rawBase.trim()}.",
          mathLinesLaTeX: ["\\log_{10}(${rawBase.trim()}) = ${fmtLog4(logA)}"],
        ),
        AntilogTablesStep(
          title: "Step 2: Multiply by Power ($p) and/or Divide by Root ($q)",
          description:
          "• For powers, multiply the logarithm by the index (\$\\log(a^p) = p\\log a\$).\n"
              "• For roots, divide the logarithm by the root index (\$\\log(\\sqrt[q]{a}) = \\frac{\\log a}{q}\$).",
          mathLinesLaTeX: [noLogTable],
        ),
        AntilogTablesStep(
          title: "Step 3: Look Up the Antilogarithm of \$${fmtLog4(finalLog)}\$",
          description:
          "• Reading \$.${anti.mantissa4}\$ in the antilog table gives **${anti.fig4Str}**, and with characteristic **${anti.characteristic}** the final answer is **${anti.finalFormatted}**.",
          mathLinesLaTeX: ["\\therefore \\; $exprLaTeX = \\mathbf{${anti.finalFormatted}}"],
        ),
      ],
      canvasData: AntilogTablesCanvasData(
        headerLaTeX: "\\text{Log Table Power / Root: } $exprLaTeX",
        subHeaderLaTeX:
        "\\log($exprLaTeX) = ${fmtLog4(finalLog)} \\implies \\mathbf{${anti.finalFormatted}}",
        card1Title: "Base Log",
        card1LaTeX: fmtLog4(logA),
        card2Title: "Result Log",
        card2LaTeX: fmtLog4(finalLog),
        card3Title: "Final Answer",
        card3LaTeX: "\\mathbf{${anti.finalFormatted}}",
        mainBoxLaTeX: noLogTable,
        bottomSummaryLaTeX: "\\therefore \\; $exprLaTeX = \\mathbf{${anti.finalFormatted}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 3: COMBINED OPERATIONS (AUTHENTIC MULTI-COLUMN `No. | Log` TABLE)
  // ===========================================================================
  static List<_CombFactor> _parseCombSide(String raw) {
    final List<String> tokens = raw
        .replaceAll('×', '*')
        .split('*')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (tokens.isEmpty) {
      throw const FormatException('Enter at least one factor.');
    }

    final List<_CombFactor> result = [];
    for (final String tok in tokens) {
      if (tok.contains('^')) {
        final List<String> bp = tok.split('^');
        final String bStr = bp[0].replaceAll('(', '').replaceAll(')', '').trim();
        final String pStr = bp[1].replaceAll('(', '').replaceAll(')', '').trim();
        final double? bVal = double.tryParse(bStr);
        if (bVal == null || bVal <= 0) {
          throw FormatException("Invalid positive base '$bStr'.");
        }
        if (pStr.contains('/')) {
          final List<String> f = pStr.split('/');
          final int pn = int.parse(f[0].trim());
          final int pd = int.parse(f[1].trim());
          result.add(_CombFactor(
            base: bVal,
            baseRaw: bStr,
            power: pn / pd,
            powerDisplayLaTeX: '\\frac{$pn}{$pd}',
            isRoot: pn == 1 && pd > 1,
            rootIndex: pd,
          ));
        } else {
          final double pv = double.parse(pStr);
          final String pClean =
          (pv - pv.roundToDouble()).abs() < 1e-9 ? '${pv.round()}' : '$pv';
          result.add(_CombFactor(
            base: bVal,
            baseRaw: bStr,
            power: pv,
            powerDisplayLaTeX: pClean,
          ));
        }
      } else {
        final String bStr = tok.replaceAll('(', '').replaceAll(')', '').trim();
        final double? bVal = double.tryParse(bStr);
        if (bVal == null || bVal <= 0) {
          throw FormatException("Invalid positive number '$bStr'.");
        }
        result.add(_CombFactor(
          base: bVal,
          baseRaw: bStr,
          power: 1.0,
          powerDisplayLaTeX: '1',
        ));
      }
    }
    return result;
  }

  static AntilogTablesResult _solveCombinedOperations(
      String numRaw,
      String denRaw,
      String outerPowRaw,
      String outerRootRaw,
      ) {
    final List<_CombFactor> numFactors = _parseCombSide(numRaw);
    final List<_CombFactor> denFactors =
    denRaw.trim().isEmpty || denRaw.trim() == '1'
        ? const []
        : _parseCombSide(denRaw);

    final int outerP =
        int.tryParse(outerPowRaw.trim().isEmpty ? '1' : outerPowRaw.trim()) ?? 1;
    final int outerQ =
        int.tryParse(outerRootRaw.trim().isEmpty ? '1' : outerRootRaw.trim()) ?? 1;
    if (outerQ < 1) {
      throw const FormatException('Outer root index must be ≥ 1.');
    }

    String fmtFactorLaTeX(_CombFactor f) {
      if (f.power == 1.0) return f.baseRaw;
      return "(${f.baseRaw})^{${f.powerDisplayLaTeX}}";
    }

    // Build authentic multi-column `No. | Log | Work` Table
    final StringBuffer tb = StringBuffer();
    tb.write(
        "\\begin{array}{l|r|r} \\textbf{No.} & \\textbf{Log Working} & \\textbf{Total Log} \\\\ \\hline ");

    double numLogSum = 0.0;
    for (int i = 0; i < numFactors.length; i++) {
      final _CombFactor f = numFactors[i];
      final double bLog = log4(f.base);
      final double effLog = double.parse((bLog * f.power).toStringAsFixed(4));
      numLogSum = double.parse((numLogSum + effLog).toStringAsFixed(4));

      String workCol;
      if (f.isRoot) {
        workCol = "${fmtLog4(bLog)} \\div ${f.rootIndex}";
      } else if (f.power != 1.0) {
        workCol = "${fmtLog4(bLog)} \\times ${f.powerDisplayLaTeX}";
      } else {
        workCol = fmtLog4(bLog);
      }
      final String plusPrefix = (i == numFactors.length - 1 && numFactors.length > 1) ? '+\\;' : '';
      tb.write("${fmtFactorLaTeX(f)} & $workCol & $plusPrefix${fmtLog4(effLog)} \\\\ ");
    }
    tb.write("\\hline \\textbf{Numerator} & & \\mathbf{${fmtLog4(numLogSum)}} \\\\ \\hline ");

    double denLogSum = 0.0;
    if (denFactors.isNotEmpty) {
      for (int i = 0; i < denFactors.length; i++) {
        final _CombFactor f = denFactors[i];
        final double bLog = log4(f.base);
        final double effLog = double.parse((bLog * f.power).toStringAsFixed(4));
        denLogSum = double.parse((denLogSum + effLog).toStringAsFixed(4));

        String workCol;
        if (f.isRoot) {
          workCol = "${fmtLog4(bLog)} \\div ${f.rootIndex}";
        } else if (f.power != 1.0) {
          workCol = "${fmtLog4(bLog)} \\times ${f.powerDisplayLaTeX}";
        } else {
          workCol = fmtLog4(bLog);
        }
        final String plusPrefix = (i == denFactors.length - 1 && denFactors.length > 1) ? '+\\;' : '';
        tb.write("${fmtFactorLaTeX(f)} & $workCol & $plusPrefix${fmtLog4(effLog)} \\\\ ");
      }
      tb.write("\\hline \\textbf{Denominator} & & -\\;\\mathbf{${fmtLog4(denLogSum)}} \\\\ \\hline ");
    }

    final double fracLog = double.parse((numLogSum - denLogSum).toStringAsFixed(4));
    tb.write("\\textbf{Num − Den} & & \\mathbf{${fmtLog4(fracLog)}} \\\\ ");

    double finalLog = fracLog;
    if (outerP != 1) {
      finalLog = double.parse((finalLog * outerP).toStringAsFixed(4));
      tb.write("\\text{Outer Power } (\\times $outerP) & ${fmtLog4(fracLog)} \\times $outerP & \\mathbf{${fmtLog4(finalLog)}} \\\\ ");
    }
    if (outerQ > 1) {
      final double beforeDiv = finalLog;
      finalLog = double.parse((finalLog / outerQ).toStringAsFixed(4));
      tb.write("\\text{Outer Root } (\\div $outerQ) & ${fmtLog4(beforeDiv)} \\div $outerQ & \\mathbf{${fmtLog4(finalLog)}} \\\\ ");
    }

    final anti = computeAntilog4(finalLog);
    tb.write(
        "\\hline \\textbf{Antilog } (${anti.fig4Str}) & & \\mathbf{${anti.finalFormatted}} \\\\ \\hline \\end{array}");
    final String multiTableLaTeX = tb.toString();

    final String innerFrac = denFactors.isEmpty
        ? numFactors.map(fmtFactorLaTeX).join(' \\times ')
        : "\\frac{${numFactors.map(fmtFactorLaTeX).join(' \\times ')}}{${denFactors.map(fmtFactorLaTeX).join(' \\times ')}}";
    String fullExprLaTeX = innerFrac;
    if (outerP != 1) fullExprLaTeX = "\\left($fullExprLaTeX\\right)^{$outerP}";
    if (outerQ == 2) {
      fullExprLaTeX = "\\sqrt{$fullExprLaTeX}";
    } else if (outerQ > 2) {
      fullExprLaTeX = "\\sqrt[$outerQ]{$fullExprLaTeX}";
    }

    return AntilogTablesResult(
      mode: 3,
      finalAnswersLaTeX: {
        "Numerator Log": fmtLog4(numLogSum),
        if (denFactors.isNotEmpty) "Denominator Log": fmtLog4(denLogSum),
        "Final Answer (4 s.f.)": "\\mathbf{${anti.finalFormatted}}",
        "To 2 d.p.": "\\mathbf{${anti.final2dp}}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Evaluate Using Logarithm Tables: } $fullExprLaTeX",
        "",
        "\\textbf{Complete Multi-Column } \\mathbf{\\text{No. } | \\text{ Log}} \\textbf{ Table:}",
        multiTableLaTeX,
        "",
        "\\textbf{Final Antilogarithm Step:}",
        "\\text{antilog}(${fmtLog4(finalLog)}) \\implies \\text{Digits } ${anti.fig4Str}, \\; \\text{Characteristic } ${anti.characteristic}",
        "\\therefore \\; $fullExprLaTeX = \\mathbf{${anti.finalFormatted}} \\approx \\mathbf{${anti.final2dp}} \\; (2\\text{ d.p.})",
      ],
      steps: [
        AntilogTablesStep(
          title: "Step 1: Convert All Roots to Fractional Indices & Compute Numerator Log",
          description:
          "• Rewrite any square root as power \$\\frac{1}{2}\$ (or \$q\$-th root as \$\\frac{1}{q}\$), multiply each factor's log by its power, and add all numerator logs to get \$${fmtLog4(numLogSum)}\$.",
          mathLinesLaTeX: ["\\text{Numerator Total Log} = \\mathbf{${fmtLog4(numLogSum)}}"],
        ),
        if (denFactors.isNotEmpty)
          AntilogTablesStep(
            title: "Step 2: Compute Denominator Log & Subtract (Num − Den)",
            description:
            "• Add all denominator logs (\$${fmtLog4(denLogSum)}\$) and subtract from the numerator log: \$${fmtLog4(numLogSum)} - ${fmtLog4(denLogSum)} = ${fmtLog4(fracLog)}\$.",
            mathLinesLaTeX: [
              "${fmtLog4(numLogSum)} - ${fmtLog4(denLogSum)} = \\mathbf{${fmtLog4(fracLog)}}",
            ],
          ),
        AntilogTablesStep(
          title: "Step ${denFactors.isNotEmpty ? 3 : 2}: Apply Outer Power/Root & Take Antilogarithm",
          description:
          "• ${outerP != 1 ? 'Multiply by outer power $outerP. ' : ''}${outerQ > 1 ? 'Divide by outer root $outerQ. ' : ''}Look up the final logarithm \$${fmtLog4(finalLog)}\$ in the antilog table to obtain **${anti.finalFormatted}** (≈ **${anti.final2dp}** to 2 d.p.).",
          mathLinesLaTeX: [multiTableLaTeX],
        ),
      ],
      canvasData: AntilogTablesCanvasData(
        headerLaTeX: "\\text{Combined Log Table Evaluation: } $fullExprLaTeX",
        subHeaderLaTeX:
        "\\text{Final Log} = ${fmtLog4(finalLog)} \\implies \\mathbf{${anti.finalFormatted}} \\; (${anti.final2dp} \\text{ to 2 d.p.})",
        card1Title: "Numerator Log",
        card1LaTeX: fmtLog4(numLogSum),
        card2Title: "Final Log",
        card2LaTeX: fmtLog4(finalLog),
        card3Title: "Answer (2 d.p.)",
        card3LaTeX: "\\mathbf{${anti.final2dp}}",
        mainBoxLaTeX: multiTableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; \\mathbf{${anti.finalFormatted}} \\approx \\mathbf{${anti.final2dp}} \\; (2\\text{ d.p.})",
      ),
    );
  }
}