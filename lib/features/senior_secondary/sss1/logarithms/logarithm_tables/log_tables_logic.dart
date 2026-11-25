import 'dart:math' as math;
import 'log_tables_models.dart';

class LogTablesLogic {
  // ===========================================================================
  // CURATED PRACTICE & EXAM PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<LogTablesPreset> examPresets = [
    LogTablesPreset(
      chipLabel: "Characteristic: 603",
      mode: 0,
      numberInput: "603",
    ),
    LogTablesPreset(
      chipLabel: "Characteristic: 1.314",
      mode: 0,
      numberInput: "1.314",
    ),
    LogTablesPreset(
      chipLabel: "Characteristic: 45318",
      mode: 0,
      numberInput: "45318",
    ),
    LogTablesPreset(
      chipLabel: "Bar Characteristic (< 1): 0.0034",
      mode: 0,
      numberInput: "0.0034",
    ),
    LogTablesPreset(
      chipLabel: "Full 4-Figure Log: log 164.7",
      mode: 1,
      numberInput: "164.7",
    ),
    LogTablesPreset(
      chipLabel: "Full 4-Figure Log: log 36.74",
      mode: 1,
      numberInput: "36.74",
    ),
    LogTablesPreset(
      chipLabel: "Round 5th Digit: log 7.2658",
      mode: 1,
      numberInput: "7.2658",
    ),
    LogTablesPreset(
      chipLabel: "Large Number (Round 5th Digit): log 209680",
      mode: 1,
      numberInput: "209680",
    ),
    LogTablesPreset(
      chipLabel: "Same Mantissa Demo: log 726.58",
      mode: 1,
      numberInput: "726.58",
    ),
    LogTablesPreset(
      chipLabel: "4-Digit Whole: log 2702",
      mode: 1,
      numberInput: "2702",
    ),
    LogTablesPreset(
      chipLabel: "Near-Unity Log: log 1.0043",
      mode: 1,
      numberInput: "1.0043",
    ),
    LogTablesPreset(
      chipLabel: "Bar-Notation Log (< 1): log 0.729",
      mode: 1,
      numberInput: "0.729",
    ),
  ];

  /// Formats characteristic in standard bar notation when negative (e.g. -2 -> \bar{2}).
  static String formatCharacteristicLaTeX(int c) {
    if (c >= 0) return '$c';
    return '\\bar{${c.abs()}}';
  }

  /// Computes standard 4-figure logarithm table base entry for row (10..99) and column (0..9).
  static int logTableBaseEntry(int row, int col) {
    final double val = (row * 10 + col) / 100.0; // in [1.00, 9.99]
    return ((math.log(val) / math.ln10) * 10000.0).round();
  }

  /// Computes standard 4-figure logarithm table Mean Difference entry for row (10..99) and diffDigit (1..9).
  static int logTableMeanDiff(int row, int diffDigit) {
    if (diffDigit <= 0) return 0;
    // Mean difference across the row [row, row+1] scaled to 1/10th units
    final double rowStep =
        (math.log(row + 1) - math.log(row)) / math.ln10 * 10000.0 / 10.0;
    return (rowStep * diffDigit / 10.0).round();
  }

  /// Builds the authentic 4-Figure Logarithm Table Row in LaTeX for `row` (10..99),
  /// bolding the active `col` (0..9) and `diffDigit` (1..9).
  static String buildLogTableRowLaTeX({
    required int row,
    required int activeCol,
    required int activeDiff,
  }) {
    final List<String> colHeaders =
    List.generate(10, (c) => c == activeCol ? '\\mathbf{$c}' : '$c');
    final List<String> diffHeaders =
    List.generate(9, (i) => (i + 1) == activeDiff ? '\\mathbf{${i + 1}}' : '${i + 1}');

    final List<String> mainVals = List.generate(10, (c) {
      final String s = logTableBaseEntry(row, c).toString().padLeft(4, '0');
      return c == activeCol ? '\\mathbf{[$s]}' : s;
    });

    final List<String> diffVals = List.generate(9, (i) {
      final int d = i + 1;
      final int v = logTableMeanDiff(row, d);
      return d == activeDiff ? '\\mathbf{[$v]}' : '$v';
    });

    return "\\begin{array}{|c|cccccccccc|ccccccccc|} \\hline "
        "\\textbf{x} & \\multicolumn{10}{c|}{\\textbf{Main Columns (0–9)}} & \\multicolumn{9}{c|}{\\textbf{Mean Differences (1–9)}} \\\\ \\hline "
        "\\mathbf{$row} & ${colHeaders.join(' & ')} & ${diffHeaders.join(' & ')} \\\\ \\hline "
        "\\mathbf{$row} & ${mainVals.join(' & ')} & ${diffVals.join(' & ')} \\\\ \\hline "
        "\\end{array}";
  }

  /// Extracts exact standard form A × 10^n, characteristic n, and 4 significant figures (with rounding explanation).
  static ({
  double value,
  int characteristic,
  String stdFormMantissa,
  int digitsBeforeDot,
  String rawSigDigits,
  String rounded4SfDigits,
  bool wasRounded,
  int row,
  int col,
  int diffDigit,
  int baseEntry,
  int diffEntry,
  int totalMantissa,
  }) analyzeNumberForLog(String rawNum) {
    final String clean = rawNum.trim().replaceAll(',', '').replaceAll(' ', '');
    final double? val = double.tryParse(clean);
    if (val == null || val <= 0) {
      throw const FormatException(
        'Please enter a positive number greater than 0 (e.g. 164.7, 36.74, 7.2658, or 209680).',
      );
    }

    // Determine characteristic n = floor(log10(val))
    final int charN = (math.log(val) / math.ln10).floor();
    final double scaled = val / math.pow(10.0, charN); // in [1, 10)

    // Digits before decimal point (for numbers >= 1)
    final List<String> parts = clean.split('.');
    final String intPartStripped = parts[0].replaceFirst(RegExp(r'^0+'), '');
    final int digitsBeforeDot = intPartStripped.length;

    // Extract raw significant digits from the input string
    final String allDigits =
    clean.replaceAll('.', '').replaceFirst(RegExp(r'^0+'), '');
    final String sigNoTrailing = allDigits.replaceFirst(RegExp(r'0+$'), '');
    final String stdMantissa = sigNoTrailing.length <= 1
        ? sigNoTrailing
        : '${sigNoTrailing[0]}.${sigNoTrailing.substring(1)}';

    // Round to 4 significant figures: scaled * 1000 rounded to nearest integer (1000..9999)
    int fourSfInt = (scaled * 1000.0).round();
    int effectiveChar = charN;
    if (fourSfInt >= 10000) {
      fourSfInt = 1000;
      effectiveChar += 1;
    }
    final String fourSfStr = fourSfInt.toString().padLeft(4, '0');
    final bool wasRounded = allDigits.length > 4 &&
        allDigits.substring(4).replaceAll('0', '').isNotEmpty;

    final int row = int.parse(fourSfStr.substring(0, 2)); // 10..99
    final int col = int.parse(fourSfStr[2]); // 0..9
    final int diffDigit = int.parse(fourSfStr[3]); // 0..9

    final int baseEntry = logTableBaseEntry(row, col);
    final int diffEntry = logTableMeanDiff(row, diffDigit);
    final int totalMantissa = baseEntry + diffEntry;

    return (
    value: val,
    characteristic: effectiveChar,
    stdFormMantissa: stdMantissa,
    digitsBeforeDot: digitsBeforeDot,
    rawSigDigits: allDigits,
    rounded4SfDigits: fourSfStr,
    wasRounded: wasRounded,
    row: row,
    col: col,
    diffDigit: diffDigit,
    baseEntry: baseEntry,
    diffEntry: diffEntry,
    totalMantissa: totalMantissa,
    );
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static LogTablesResult solve({
    required int mode,
    required String numberStr,
  }) {
    try {
      final String clean = numberStr.trim().replaceAll(',', '');
      if (clean.isEmpty) {
        throw const FormatException(
          'Please enter a positive number (e.g. 164.7, 36.74, or 45318).',
        );
      }

      if (mode == 0) {
        return _solveCharacteristicOnly(clean);
      } else {
        return _solveFullLogLookup(clean);
      }
    } catch (e) {
      return LogTablesResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your input number and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: FIND CHARACTERISTIC (INTEGER PART) — BOTH TEXTBOOK METHODS!
  // ===========================================================================
  static LogTablesResult _solveCharacteristicOnly(String cleanNum) {
    final info = analyzeNumberForLog(cleanNum);
    final int c = info.characteristic;
    final String cLaTeX = formatCharacteristicLaTeX(c);

    final String method1LaTeX = c >= 0
        ? "\\text{Digits before decimal point} = ${info.digitsBeforeDot} \\implies \\text{Characteristic} = ${info.digitsBeforeDot} - 1 = \\mathbf{$c}"
        : "\\text{Number is } < 1 \\text{ with } ${c.abs() - 1} \\text{ zero(s) immediately after the decimal point} \\implies -(${c.abs() - 1} + 1) = \\mathbf{$cLaTeX}";

    final String method2LaTeX =
        "$cleanNum = ${info.stdFormMantissa} \\times 10^{$c} \\implies \\text{Characteristic (power of 10)} = \\mathbf{$cLaTeX}";

    final String summaryTable =
        "\\begin{array}{|c|c|c|c|} \\hline "
        "\\textbf{Number} & \\textbf{Method 1 (Digits − 1)} & \\textbf{Method 2 (Standard Form)} & \\textbf{Characteristic} \\\\ \\hline "
        "$cleanNum & ${c >= 0 ? '${info.digitsBeforeDot} - 1 = $c' : '-(${c.abs() - 1} + 1) = $cLaTeX'} & ${info.stdFormMantissa} \\times 10^{$c} & \\mathbf{$cLaTeX} \\\\ \\hline "
        "\\end{array}";

    return LogTablesResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Number": cleanNum,
        "Standard Form": "${info.stdFormMantissa} \\times 10^{$c}",
        "Characteristic": "\\mathbf{$cLaTeX}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Find the Characteristic (Integer Part) of } \\log_{10} $cleanNum",
        "",
        "\\textbf{METHOD 1: Subtraction Method (Digits Before Decimal Point − 1)}",
        method1LaTeX,
        "",
        "\\textbf{METHOD 2: Standard Form Method } (A \\times 10^n, \\; 1 \\le A < 10)",
        method2LaTeX,
        "",
        summaryTable,
      ],
      steps: [
        LogTablesStep(
          title: "Method 1: Subtraction Method (Count Digits Before Decimal Point)",
          description: c >= 0
              ? "• Count how many digits appear in the whole-number part (before the decimal point) of $cleanNum: there are ${info.digitsBeforeDot} digit(s).\n"
              "• Subtract 1: \$${info.digitsBeforeDot} - 1 = $c\$."
              : "• Because $cleanNum is less than 1, count the zeros immediately after the decimal point (${c.abs() - 1}), add 1, and write with a bar: \$$cLaTeX\$.",
          mathLinesLaTeX: [method1LaTeX],
        ),
        LogTablesStep(
          title: "Method 2: Express in Standard Form (\$A \\times 10^n\$)",
          description:
          "• Rewrite $cleanNum in standard form: \$${info.stdFormMantissa} \\times 10^{$c}\$.\n"
              "• The power of 10 (\$$cLaTeX\$) is always the characteristic!",
          mathLinesLaTeX: [method2LaTeX, summaryTable],
        ),
      ],
      canvasData: LogTablesCanvasData(
        headerLaTeX: "\\text{Characteristic of } \\log_{10} $cleanNum = \\mathbf{$cLaTeX}",
        subHeaderLaTeX:
        "\\text{Standard Form: } $cleanNum = ${info.stdFormMantissa} \\times 10^{$c}",
        card1Title: "Number",
        card1LaTeX: cleanNum,
        card2Title: "Standard Form",
        card2LaTeX: "${info.stdFormMantissa} \\times 10^{$c}",
        card3Title: "Characteristic",
        card3LaTeX: "\\mathbf{$cLaTeX}",
        mainBoxLaTeX: summaryTable,
        bottomSummaryLaTeX:
        "\\therefore \\; \\text{The characteristic of } \\log_{10} $cleanNum \\text{ is } \\mathbf{$cLaTeX}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: FULL 4-FIGURE LOGARITHM TABLE LOOKUP (CHARACTERISTIC + MANTISSA)
  // ===========================================================================
  static LogTablesResult _solveFullLogLookup(String cleanNum) {
    final info = analyzeNumberForLog(cleanNum);
    final int c = info.characteristic;
    final String cLaTeX = formatCharacteristicLaTeX(c);

    final String baseStr = info.baseEntry.toString().padLeft(4, '0');
    final String mantissaStr = info.totalMantissa.toString().padLeft(4, '0');
    final String finalLogLaTeX = "$cLaTeX.$mantissaStr";

    final String tableRowLaTeX = buildLogTableRowLaTeX(
      row: info.row,
      activeCol: info.col,
      activeDiff: info.diffDigit,
    );

    final String roundingNoteLaTeX = info.wasRounded
        ? "\\text{More than 4 significant digits found } (${info.rawSigDigits}) \\implies \\text{round off the 5th digit to 4 s.f.: } \\mathbf{${info.rounded4SfDigits}}"
        : "\\text{First 4 significant figures for table lookup: } \\mathbf{${info.rounded4SfDigits}}";

    final String lookupDetailLaTeX = info.diffDigit > 0
        ? "\\text{Read } \\mathbf{${info.row}} \\text{ under } \\mathbf{${info.col}} = $baseStr; \\quad \\text{Difference } \\mathbf{${info.diffDigit}} = +${info.diffEntry} \\implies \\text{Mantissa} = $baseStr + ${info.diffEntry} = \\mathbf{.$mantissaStr}"
        : "\\text{Read } \\mathbf{${info.row}} \\text{ under } \\mathbf{${info.col}} = $baseStr; \\quad \\text{4th digit is } 0 \\text{ (no difference added)} \\implies \\text{Mantissa} = \\mathbf{.$mantissaStr}";

    return LogTablesResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Characteristic": "\\mathbf{$cLaTeX}",
        "4-Figure Mantissa": "\\mathbf{.$mantissaStr}",
        "Logarithm (log₁₀)": "\\log_{10} $cleanNum = \\mathbf{$finalLogLaTeX}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Find } \\log_{10} $cleanNum \\textbf{ Using 4-Figure Logarithm Tables}",
        "",
        "\\textbf{Step 1: Find the Characteristic (Integer Part)}",
        "$cleanNum = ${info.stdFormMantissa} \\times 10^{$c} \\implies \\text{Characteristic} = \\mathbf{$cLaTeX}",
        if (c >= 0)
          "\\text{(Check by Subtraction Method: } ${info.digitsBeforeDot} - 1 = \\mathbf{$c}\\text{)}",
        "",
        "\\textbf{Step 2: Identify the 4 Significant Digits for the Table}",
        roundingNoteLaTeX,
        "\\text{Split } ${info.rounded4SfDigits} \\longrightarrow \\text{Row } \\mathbf{${info.row}}, \\; \\text{Column } \\mathbf{${info.col}}, \\; \\text{Difference } \\mathbf{${info.diffDigit}}",
        "",
        "\\textbf{Step 3: Read the Mantissa from the 4-Figure Logarithm Table Row}",
        tableRowLaTeX,
        lookupDetailLaTeX,
        "",
        "\\textbf{Step 4: Combine Characteristic \\& Mantissa}",
        "\\therefore \\; \\log_{10} $cleanNum = \\mathbf{$finalLogLaTeX}",
      ],
      steps: [
        LogTablesStep(
          title: "Step 1: Determine the Characteristic (Integer Part)",
          description: c >= 0
              ? "• Write $cleanNum in standard form: \$${info.stdFormMantissa} \\times 10^{$c}\$ (or subtract 1 from the ${info.digitsBeforeDot} digit(s) before the decimal point: \$${info.digitsBeforeDot} - 1 = $c\$).\n"
              "• Thus the characteristic is \$$cLaTeX\$."
              : "• Write $cleanNum in standard form: \$${info.stdFormMantissa} \\times 10^{$c}\$. Because it is less than 1, write the characteristic in bar notation: \$$cLaTeX\$.",
          mathLinesLaTeX: [
            "$cleanNum = ${info.stdFormMantissa} \\times 10^{$c} \\implies \\text{Characteristic} = \\mathbf{$cLaTeX}",
          ],
        ),
        LogTablesStep(
          title: "Step 2: Round to 4 Significant Figures (${info.rounded4SfDigits})",
          description: info.wasRounded
              ? "• A 4-figure logarithm table only uses 4 digits. Rounding ${info.rawSigDigits} at the 5th digit gives ${info.rounded4SfDigits}.\n"
              "• Locate Row **${info.row}** on the left, Column **${info.col}** across the top, and Difference **${info.diffDigit}** on the right."
              : "• Use the 4 digits ${info.rounded4SfDigits}: Row **${info.row}** on the left, Column **${info.col}** across the top, and Difference **${info.diffDigit}** on the right.",
          mathLinesLaTeX: [roundingNoteLaTeX],
        ),
        LogTablesStep(
          title:
          "Step 3: Read Row ${info.row} Under ${info.col} & Add Mean Difference ${info.diffDigit}",
          description: info.diffDigit > 0
              ? "• From Row ${info.row} under column ${info.col}, read **$baseStr**.\n"
              "• From the Mean Differences column under **${info.diffDigit}**, read **+${info.diffEntry}**.\n"
              "• Add them: \$$baseStr + ${info.diffEntry} = $mantissaStr\$ (mantissa = \$.$mantissaStr\$)."
              : "• From Row ${info.row} under column ${info.col}, read **$baseStr**. Since the 4th digit is 0, no difference is added (mantissa = \$.$mantissaStr\$).",
          mathLinesLaTeX: [tableRowLaTeX, lookupDetailLaTeX],
        ),
        LogTablesStep(
          title: "Step 4: Combine Characteristic & Mantissa",
          description:
          "• Join the characteristic (\$$cLaTeX\$) and the mantissa (\$.$mantissaStr\$) to obtain \$\\log_{10} $cleanNum = $finalLogLaTeX\$.",
          mathLinesLaTeX: [
            "\\therefore \\; \\log_{10} $cleanNum = \\mathbf{$finalLogLaTeX}",
          ],
        ),
      ],
      canvasData: LogTablesCanvasData(
        headerLaTeX:
        "\\text{4-Figure Logarithm Table Lookup: } \\log_{10} $cleanNum = \\mathbf{$finalLogLaTeX}",
        subHeaderLaTeX:
        "\\text{Row } ${info.row} \\text{ under } ${info.col} = $baseStr \\quad + \\quad \\text{Diff } ${info.diffDigit} = ${info.diffEntry} \\implies \\text{Mantissa } .$mantissaStr",
        card1Title: "Characteristic",
        card1LaTeX: "\\mathbf{$cLaTeX}",
        card2Title: "Mantissa",
        card2LaTeX: "\\mathbf{.$mantissaStr}",
        card3Title: "log₁₀($cleanNum)",
        card3LaTeX: "\\mathbf{$finalLogLaTeX}",
        mainBoxLaTeX: tableRowLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; \\log_{10} $cleanNum = \\mathbf{$finalLogLaTeX}",
      ),
    );
  }
}