import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'logs_gt_one_models.dart';

class LogsGtOneLogic {
  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 1.2, pp. 16–18)
  // ===========================================================================
  static const List<LogsGtOnePreset> examPresets = [
    // Mode 0: Single Number Log & Antilog Explorer
    LogsGtOnePreset(
      chipLabel: "Find log₁₀(76.7) → 1.8848",
      logMode: 0,
      variant: 0,
      p1: "76.7",
    ),
    LogsGtOnePreset(
      chipLabel: "4-Digit Log Lookup: log₁₀(5812) → 3.7643",
      logMode: 0,
      variant: 0,
      p1: "5812",
    ),
    LogsGtOnePreset(
      chipLabel: "Find Antilog(3.4684) → 2940",
      logMode: 0,
      variant: 1,
      p1: "3.4684",
    ),

    // Mode 1: Multiplication & Division Using Log Tables
    LogsGtOnePreset(
      chipLabel: "Log Product: 76.7 × 308.2 → 23,640",
      logMode: 1,
      variant: 0,
      p1: "76.7",
      p2: "308.2",
    ),
    LogsGtOnePreset(
      chipLabel: "Log Quotient: 894.5 ÷ 27.3 → 32.77",
      logMode: 1,
      variant: 1,
      p1: "894.5",
      p2: "27.3",
    ),
    LogsGtOnePreset(
      chipLabel: "WAEC Combined: (48.63 × 85.4) ÷ 19.7 → 210.8",
      logMode: 1,
      variant: 2,
      p1: "48.63",
      p2: "85.4",
      p3: "19.7",
    ),

    // Mode 2: Powers & Roots Using Log Tables
    LogsGtOnePreset(
      chipLabel: "Log Power: 17.8³ → 5,640",
      logMode: 2,
      variant: 0,
      p1: "17.8",
      e1: "3",
    ),
    LogsGtOnePreset(
      chipLabel: "5th Root: ⁵√40,000 → 8.325",
      logMode: 2,
      variant: 1,
      p1: "40000",
      e1: "5",
    ),
    LogsGtOnePreset(
      chipLabel: "Fractional Power: 24.6^(2/3) → 8.458",
      logMode: 2,
      variant: 2,
      p1: "24.6",
      e1: "2",
      e2: "3",
    ),

    // Mode 3: Compound Powers, Roots, Multiplication & Division
    LogsGtOnePreset(
      chipLabel: "WAEC Compound: (√94100 × 38.2) ÷ (5.68³ × 8.14)",
      logMode: 3,
      p1: "94100",
      e1: "1/2",
      p2: "38.2",
      e2: "1",
      p3: "5.68",
      e3: "3",
      p4: "8.14",
      e4: "1",
    ),
  ];

  // ===========================================================================
  // AUTHENTIC 4-FIGURE LOGARITHM & ANTILOGARITHM TABLE LOOKUP ENGINE
  // ===========================================================================
  static double _log10(double x) => math.log(x) / math.ln10;

  static String fmt4(double logVal) {
    if (logVal.abs() < 1e-9) return '0.0000';
    return logVal.toStringAsFixed(4);
  }

  /// Rounds a positive number [x] to [sigFigs] significant figures cleanly.
  static String formatSigFigs(double x, int sigFigs) {
    if (x == 0 || !x.isFinite) return '0';
    final bool neg = x < 0;
    final double ax = x.abs();
    final int exp = _log10(ax).floor();
    final double scaled = ax / math.pow(10.0, exp - (sigFigs - 1));
    final double roundedScaled = scaled.roundToDouble();
    final double finalVal = roundedScaled * math.pow(10.0, exp - (sigFigs - 1));

    final int decPlaces = math.max(0, (sigFigs - 1) - exp);
    String s = finalVal.toStringAsFixed(decPlaces);
    if (decPlaces > 0) {
      s = s.replaceFirst(RegExp(r'0+$'), '');
      if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    }
    return neg ? '-$s' : s;
  }

  /// Formats a positive number [x] into standard form `A × 10^n` (1 ≤ A < 10).
  static ({double mantissaA, int charN, String standardLaTeX}) toStandardForm(
      double x) {
    int n = _log10(x).floor();
    double a = x / math.pow(10.0, n);
    if (a >= 9.999999999) {
      a = 1.0;
      n += 1;
    } else if (a < 1.0) {
      a *= 10.0;
      n -= 1;
    }
    String aStr = a.toStringAsFixed(4).replaceFirst(RegExp(r'0+$'), '');
    if (aStr.endsWith('.')) aStr = aStr.substring(0, aStr.length - 1);
    return (
    mantissaA: a,
    charN: n,
    standardLaTeX: '$aStr \\times 10^{$n}',
    );
  }

  /// Authentic 4-Figure Logarithm Lookup for any positive number `x >= 1`.
  /// Splits into Characteristic `n` + 4-digit Mantissa (`mainEntry + meanDiffAdd`).
  static ({double logVal, FourFigureLookupTrace trace}) lookupLogGtOne(
      double x, String displayInput) {
    final sf = toStandardForm(x);
    final int charN = sf.charN;

    // Extract 4 significant digits from mantissaA (1.000 to 9.999)
    int sig4 = (sf.mantissaA * 1000.0).round();
    int adjChar = charN;
    if (sig4 >= 10000) {
      sig4 = 1000;
      adjChar += 1;
    }
    final String sig4Str = sig4.toString().padLeft(4, '0');
    final String rowKey = sig4Str.substring(0, 2);
    final int colIdx = int.parse(sig4Str[2]);
    final int diffIdx = int.parse(sig4Str[3]);

    final int threeDigitInt = int.parse(sig4Str.substring(0, 3)); // 100..999
    final int main4 = (_log10(threeDigitInt / 100.0) * 10000.0).round();
    final int full4 = (_log10(sig4 / 1000.0) * 10000.0).round();
    final int meanDiff = math.max(0, full4 - main4);

    final String mainStr = main4.toString().padLeft(4, '0');
    final String fullStr = full4.toString().padLeft(4, '0');
    final double logResult = adjChar + (full4 / 10000.0);

    return (
    logVal: logResult,
    trace: FourFigureLookupTrace(
      isAntilog: false,
      inputDisplay: displayInput,
      fourSigDigits: sig4Str,
      rowKey: rowKey,
      colDigit: '$colIdx',
      diffDigit: '$diffIdx',
      mainEntry: mainStr,
      meanDiffAdd: meanDiff,
      combinedFourDigits: fullStr,
      characteristic: adjChar,
      standardFormLaTeX: sf.standardLaTeX,
      finalResultLaTeX: fmt4(logResult),
    ),
    );
  }

  /// Authentic 4-Figure Antilogarithm Lookup for any non-negative logarithm `L >= 0`.
  static ({double value, FourFigureLookupTrace trace}) lookupAntilogGtOne(
      double logVal) {
    final String roundedLog = fmt4(logVal);
    final double cleanLog = double.parse(roundedLog);
    final int charN = cleanLog.floor();
    final int mant4 = ((cleanLog - charN) * 10000.0).round();

    final String mantStr = mant4.toString().padLeft(4, '0');
    final String rowKey = '.${mantStr.substring(0, 2)}';
    final int colIdx = int.parse(mantStr[2]);
    final int diffIdx = int.parse(mantStr[3]);

    final int first3Mant = int.parse(mantStr.substring(0, 3)); // 000..999
    final int mainSig4 =
    (math.pow(10.0, first3Mant / 1000.0) * 1000.0).round();
    final int fullSig4 = (math.pow(10.0, mant4 / 10000.0) * 1000.0).round();
    final int meanDiff = math.max(0, fullSig4 - mainSig4);

    final double significandA = fullSig4 / 1000.0;
    final double finalValue = significandA * math.pow(10.0, charN);
    final String finalStr = formatSigFigs(finalValue, 4);

    String aStr = significandA.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '');
    if (aStr.endsWith('.')) aStr = aStr.substring(0, aStr.length - 1);

    return (
    value: finalValue,
    trace: FourFigureLookupTrace(
      isAntilog: true,
      inputDisplay: roundedLog,
      fourSigDigits: mantStr,
      rowKey: rowKey,
      colDigit: '$colIdx',
      diffDigit: '$diffIdx',
      mainEntry: '$mainSig4',
      meanDiffAdd: meanDiff,
      combinedFourDigits: '$fullSig4',
      characteristic: charN,
      standardFormLaTeX: '$aStr \\times 10^{$charN}',
      finalResultLaTeX: finalStr,
    ),
    );
  }

  // ===========================================================================
  // PARSING & LATEX HELPERS
  // ===========================================================================
  static double _parseNumGeOne(String raw, String label) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll('−', '-')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a number for $label.');
    }
    final double? v = double.tryParse(s);
    if (v == null || !v.isFinite) {
      throw FormatException('"$raw" is not a valid number for $label.');
    }
    if (v < 1.0) {
      throw FormatException(
        '$label ($raw) is less than 1! This module covers numbers ≥ 1 (characteristic ≥ 0). Please use "Logarithms of Numbers Less Than 1" for 0 < N < 1.',
      );
    }
    if (v >= 1e15) {
      throw FormatException('$label must be smaller than 10¹⁵.');
    }
    return v;
  }

  static double _parseNonNegLog(String raw) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll('−', '-')
        .trim();
    if (s.isEmpty) {
      throw const FormatException('Please enter a logarithm value (e.g. 3.4684).');
    }
    final double? v = double.tryParse(s);
    if (v == null || !v.isFinite) {
      throw FormatException('"$raw" is not a valid logarithm value.');
    }
    if (v < 0) {
      throw const FormatException(
        'Negative/bar logarithms belong to numbers less than 1! Please enter a logarithm ≥ 0 here.',
      );
    }
    if (v > 14.0) {
      throw const FormatException('Please enter a characteristic ≤ 14.');
    }
    return v;
  }

  /// Parses an exponent like `3`, `1/2`, `1/3`, `2/3`, or `0.5`.
  static ({double value, int num, int den, bool isFraction, String dispTex})
  _parseExponent(String raw, String label) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(' ', '').trim();
    if (s.isEmpty) {
      return (value: 1.0, num: 1, den: 1, isFraction: false, dispTex: '1');
    }
    if (s.contains('/')) {
      final parts = s.split('/');
      if (parts.length != 2) {
        throw FormatException('Invalid fractional power "$raw" in $label.');
      }
      final int? n = int.tryParse(parts[0]);
      final int? d = int.tryParse(parts[1]);
      if (n == null || d == null || n <= 0 || d <= 0) {
        throw FormatException(
          'Fractional power "$raw" in $label must have positive integers (e.g. 1/2 or 2/3).',
        );
      }
      return (
      value: n / d,
      num: n,
      den: d,
      isFraction: d != 1,
      dispTex: d == 1 ? '$n' : '\\frac{$n}{$d}',
      );
    }
    final double? v = double.tryParse(s);
    if (v == null || v <= 0) {
      throw FormatException('Power "$raw" in $label must be positive.');
    }
    if ((v - v.round()).abs() < 1e-9) {
      final int iv = v.round();
      return (value: iv.toDouble(), num: iv, den: 1, isFraction: false, dispTex: '$iv');
    }
    return (value: v, num: 1, den: 1, isFraction: false, dispTex: '$v');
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|√)');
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
          case '√':
            out.write('\\sqrt{}');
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
      List<LogsGtOneStep> steps,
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
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static LogsGtOneResult solve({
    required int logMode,
    int variant = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    String e1Raw = '1',
    String e2Raw = '1',
    String e3Raw = '1',
    String e4Raw = '1',
  }) {
    try {
      switch (logMode) {
        case 0:
          return _solveSingleLookup(
            isAntilog: variant == 1,
            inputRaw: p1Raw,
          );
        case 1:
          return _solveMulDiv(
            variant: variant.clamp(0, 2),
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 2:
          return _solvePowerOrRoot(
            variant: variant.clamp(0, 2),
            baseNumRaw: p1Raw,
            exp1Raw: e1Raw,
            exp2Raw: e2Raw,
          );
        case 3:
          return _solveCompoundExpression(
            p1Raw: p1Raw,
            e1Raw: e1Raw,
            p2Raw: p2Raw,
            e2Raw: e2Raw,
            p3Raw: p3Raw,
            e3Raw: e3Raw,
            p4Raw: p4Raw,
            e4Raw: e4Raw,
          );
        default:
          return LogsGtOneResult.error(
            logMode: logMode,
            message: 'Unknown Logarithm mode.',
          );
      }
    } catch (e) {
      return LogsGtOneResult.error(
        logMode: logMode,
        message: e is FormatException
            ? e.message
            : 'Please check your inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: SINGLE NUMBER LOGARITHM & ANTILOGARITHM EXPLORER (Exercise 1b)
  // ===========================================================================
  static LogsGtOneResult _solveSingleLookup({
    required bool isAntilog,
    required String inputRaw,
  }) {
    if (!isAntilog) {
      final double nVal = _parseNumGeOne(inputRaw, 'Number N');
      final String cleanDisp = inputRaw.trim();
      final res = lookupLogGtOne(nVal, cleanDisp);
      final t = res.trace;

      final List<LogsGtOneStep> steps = [
        LogsGtOneStep(
          stepNumber: 1,
          ruleUsed: 'Characteristic Rule: Express N in Standard Form A × 10ⁿ (1 ≤ A < 10)',
          title: 'Step 1: Write \$$cleanDisp\$ in Standard Form \$$cleanDisp = ${t.standardFormLaTeX}\$ → Characteristic = **\$${t.characteristic}\$**!',
          description:
          '• Every base-10 logarithm splits into two parts: **Characteristic (integer)** + **Mantissa (positive 4-digit decimal)**.\n'
              '• Since **\$$cleanDisp = ${t.standardFormLaTeX}\$**, the power of 10 gives the **Characteristic = \$\\mathbf{${t.characteristic}}\$** (equivalently: digits before decimal point minus 1)!',
          mathLinesLaTeX: [
            '$cleanDisp = ${t.standardFormLaTeX} \\implies \\text{Characteristic} = \\mathbf{${t.characteristic}}',
          ],
          isRuleRecall: true,
        ),
        LogsGtOneStep(
          stepNumber: 2,
          ruleUsed: '4-Figure Logarithm Table Lookup (Row ${t.rowKey}, Col ${t.colDigit}, Diff +${t.diffDigit})',
          title: 'Step 2: Look Up **${t.fourSigDigits}** in 4-Figure Log Tables → Main **${t.mainEntry}** + Diff **${t.meanDiffAdd}** = **.${t.combinedFourDigits}**!',
          description:
          '• Using the 4 significant digits **${t.fourSigDigits}**:\n'
              '  – Locate row **${t.rowKey}** and column **${t.colDigit}** → **${t.mainEntry}**.\n'
              '  – Look across row **${t.rowKey}** to mean-difference column **${t.diffDigit}** → **+${t.meanDiffAdd}**.\n'
              '  – **Mantissa:** **\$0.${t.mainEntry} + 0.000${t.meanDiffAdd} = \\mathbf{0.${t.combinedFourDigits}}\$**.',
          mathLinesLaTeX: [
            '\\text{Row } ${t.rowKey}, \\text{ Col } ${t.colDigit} \\to ${t.mainEntry}, \\quad \\text{Diff } ${t.diffDigit} \\to +${t.meanDiffAdd} \\implies \\text{Mantissa} = \\mathbf{0.${t.combinedFourDigits}}',
          ],
        ),
        LogsGtOneStep(
          stepNumber: 3,
          ruleUsed: 'Combine Characteristic + Mantissa',
          title: 'Step 3: Combine Characteristic **${t.characteristic}** & Mantissa **.${t.combinedFourDigits}** → **\$\\log_{10}($cleanDisp) = ${t.finalResultLaTeX}\$** ✓!',
          description:
          '• **\$\\log_{10}($cleanDisp) = ${t.characteristic} + 0.${t.combinedFourDigits} = \\mathbf{${t.finalResultLaTeX}}\$** ✓!',
          mathLinesLaTeX: [
            '\\therefore \\; \\log_{10}($cleanDisp) = \\mathbf{${t.finalResultLaTeX}}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{4-Figure Logarithm: } \\log_{10}($cleanDisp) = \\mathbf{${t.finalResultLaTeX}}';
      return LogsGtOneResult(
        logMode: 0,
        ruleRecallTitle: 'Anatomy of a Logarithm: log₁₀(A × 10ⁿ) = Characteristic (n) + Mantissa (log₁₀ A)',
        ruleRecallBody:
        'For any number **\$N \\ge 1\$**, write **\$N = A \\times 10^n\$** (**\$1 \\le A < 10\$**). The exponent **\$n\$** is the **Characteristic**, and **\$\\log_{10} A\$** from the 4-figure table is the **Mantissa**!',
        lookupTrace: t,
        finalAnswersLaTeX: {
          'Standard Form': t.standardFormLaTeX,
          'Characteristic': '\\mathbf{${t.characteristic}}',
          '4-Figure Mantissa': '\\mathbf{0.${t.combinedFourDigits}}',
          'log₁₀($cleanDisp)': '\\mathbf{${t.finalResultLaTeX}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\log_{10}($cleanDisp) = \\mathbf{${t.finalResultLaTeX}}',
        ]),
        steps: steps,
        canvasData: LogsGtOneCanvasData(
          totalSteps: steps.length,
          visualKind: LogsGtOneVisualKind.lookupAnatomyBoard,
          primaryLookup: t,
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '$cleanDisp = ${t.standardFormLaTeX} \\implies ${t.characteristic} + 0.${t.combinedFourDigits} = \\mathbf{${t.finalResultLaTeX}}',
          card1Title: 'Characteristic',
          card1LaTeX: '\\mathbf{${t.characteristic}}',
          card2Title: 'Table Mantissa',
          card2LaTeX: '\\mathbf{0.${t.combinedFourDigits}}',
          card3Title: 'log₁₀($cleanDisp)',
          card3LaTeX: '\\mathbf{${t.finalResultLaTeX}}',
          bottomSummaryLaTeX:
          '\\log_{10}($cleanDisp) = \\mathbf{${t.finalResultLaTeX}}',
        ),
      );
    }

    // Variant 1: Find Antilog(L)
    final double lVal = _parseNonNegLog(inputRaw);
    final anti = lookupAntilogGtOne(lVal);
    final t = anti.trace;

    final List<LogsGtOneStep> steps = [
      LogsGtOneStep(
        stepNumber: 1,
        ruleUsed: 'Separate Integer Characteristic & Decimal Mantissa',
        title: 'Step 1: Split Logarithm **${t.inputDisplay}** Into Characteristic = **${t.characteristic}** & Mantissa = **.${t.fourSigDigits}**!',
        description:
        '• **Exam Guardrail:** Only the **4-digit decimal mantissa (`.${t.fourSigDigits}`)** is looked up in the Antilogarithm table — the integer **${t.characteristic}** sets the power of 10 (**\$10^{${t.characteristic}}\$**)!',
        mathLinesLaTeX: [
          '${t.inputDisplay} = \\underbrace{${t.characteristic}}_{\\text{Characteristic}} + \\underbrace{0.${t.fourSigDigits}}_{\\text{Look up in Antilog Table}}',
        ],
        isRuleRecall: true,
      ),
      LogsGtOneStep(
        stepNumber: 2,
        ruleUsed: '4-Figure Antilogarithm Lookup (Row ${t.rowKey}, Col ${t.colDigit}, Diff +${t.diffDigit})',
        title: 'Step 2: Look Up **.${t.fourSigDigits}** in Antilog Tables → Main **${t.mainEntry}** + Diff **${t.meanDiffAdd}** = **${t.combinedFourDigits}**!',
        description:
        '• Locate row **${t.rowKey}** and column **${t.colDigit}** → **${t.mainEntry}**.\n'
            '• Add mean difference under **${t.diffDigit}** (**+${t.meanDiffAdd}**) → **${t.combinedFourDigits}** → standard-form significand **\$${t.standardFormLaTeX}\$**.',
        mathLinesLaTeX: [
          '\\text{Antilog}(0.${t.fourSigDigits}) \\implies ${t.standardFormLaTeX}',
        ],
      ),
      LogsGtOneStep(
        stepNumber: 3,
        ruleUsed: 'Multiply by 10^Characteristic to Place Decimal Point',
        title: 'Step 3: Evaluate **\$${t.standardFormLaTeX}\$** → **\$\\text{Antilog}(${t.inputDisplay}) = ${t.finalResultLaTeX}\$** ✓!',
        description:
        '• Moving the decimal point **${t.characteristic}** place(s) to the right gives **\$\\mathbf{${t.finalResultLaTeX}}\$** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; \\text{Antilog}(${t.inputDisplay}) = ${t.standardFormLaTeX} = \\mathbf{${t.finalResultLaTeX}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{4-Figure Antilogarithm: } \\text{Antilog}(${t.inputDisplay}) = \\mathbf{${t.finalResultLaTeX}}';
    return LogsGtOneResult(
      logMode: 0,
      ruleRecallTitle: 'Antilogarithm Rule: Look Up ONLY the Mantissa (.xxxx), Then Multiply by 10ⁿ!',
      ruleRecallBody:
      'Never include the integer characteristic when reading the antilog table! Look up the 4 decimal digits to get **\$A\$** (**\$1 \\le A < 10\$**), then write **\$A \\times 10^n\$**.',
      antilogTrace: t,
      finalAnswersLaTeX: {
        'Characteristic (n)': '${t.characteristic}',
        'Standard Form': t.standardFormLaTeX,
        'Antilog(${t.inputDisplay})': '\\mathbf{${t.finalResultLaTeX}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\text{Antilog}(${t.inputDisplay}) = \\mathbf{${t.finalResultLaTeX}}',
      ]),
      steps: steps,
      canvasData: LogsGtOneCanvasData(
        totalSteps: steps.length,
        visualKind: LogsGtOneVisualKind.lookupAnatomyBoard,
        primaryLookup: t,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Antilog}(0.${t.fourSigDigits}) \\times 10^{${t.characteristic}} = ${t.standardFormLaTeX} = \\mathbf{${t.finalResultLaTeX}}',
        card1Title: 'Characteristic n',
        card1LaTeX: '${t.characteristic}',
        card2Title: '4-Sig Digits',
        card2LaTeX: t.combinedFourDigits,
        card3Title: 'Final Number',
        card3LaTeX: '\\mathbf{${t.finalResultLaTeX}}',
        bottomSummaryLaTeX:
        '\\text{Antilog}(${t.inputDisplay}) = \\mathbf{${t.finalResultLaTeX}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: MULTIPLICATION & DIVISION USING LOG TABLES (Example 2 & Ex. 1c)
  // ===========================================================================
  static LogsGtOneResult _solveMulDiv({
    required int variant, // 0: a * b, 1: a / b, 2: (a * b) / c
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final double a = _parseNumGeOne(p1Raw, 'First Number');
    final double b = _parseNumGeOne(p2Raw, 'Second Number');
    final double? c =
    variant == 2 ? _parseNumGeOne(p3Raw, 'Denominator Number') : null;

    final logA = lookupLogGtOne(a, p1Raw.trim());
    final logB = lookupLogGtOne(b, p2Raw.trim());
    final logC = c != null ? lookupLogGtOne(c, p3Raw.trim()) : null;

    final List<NumberLogTableRow> rows = [];
    late double netLog;
    late String exprTex;
    late double roughEst;
    late String roughTex;

    final String a1Sf = formatSigFigs(a, 1);
    final String b1Sf = formatSigFigs(b, 1);

    if (variant == 0) {
      // Product a * b
      netLog = double.parse(fmt4(logA.logVal + logB.logVal));
      exprTex = '${p1Raw.trim()} \\times ${p2Raw.trim()}';
      roughEst = double.parse(a1Sf) * double.parse(b1Sf);
      roughTex = '$a1Sf \\times $b1Sf = ${formatSigFigs(roughEst, 2)}';

      rows.add(NumberLogTableRow(
        numberLaTeX: p1Raw.trim(),
        standardFormLaTeX: logA.trace.standardFormLaTeX,
        baseLogText: fmt4(logA.logVal),
        operationNote: 'Add (+)',
        resultingLogText: fmt4(logA.logVal),
      ));
      rows.add(NumberLogTableRow(
        numberLaTeX: p2Raw.trim(),
        standardFormLaTeX: logB.trace.standardFormLaTeX,
        baseLogText: fmt4(logB.logVal),
        operationNote: 'Add (+)',
        resultingLogText: fmt4(logB.logVal),
      ));
      rows.add(NumberLogTableRow(
        numberLaTeX: '\\textbf{Sum of Logs}',
        baseLogText: '—',
        operationNote: 'log(a × b)',
        resultingLogText: fmt4(netLog),
        isSummaryRow: true,
      ));
    } else if (variant == 1) {
      // Quotient a / b
      if (a < b) {
        throw const FormatException(
          'For this section (numbers ≥ 1), please ensure Numerator ≥ Denominator so the quotient is ≥ 1 (use "Logarithms of Numbers Less Than 1" when Numerator < Denominator).',
        );
      }
      netLog = double.parse(fmt4(logA.logVal - logB.logVal));
      exprTex = '${p1Raw.trim()} \\div ${p2Raw.trim()}';
      roughEst = double.parse(a1Sf) / double.parse(b1Sf);
      roughTex = '$a1Sf \\div $b1Sf \\approx ${formatSigFigs(roughEst, 2)}';

      rows.add(NumberLogTableRow(
        numberLaTeX: p1Raw.trim(),
        standardFormLaTeX: logA.trace.standardFormLaTeX,
        baseLogText: fmt4(logA.logVal),
        operationNote: 'Numerator',
        resultingLogText: fmt4(logA.logVal),
      ));
      rows.add(NumberLogTableRow(
        numberLaTeX: p2Raw.trim(),
        standardFormLaTeX: logB.trace.standardFormLaTeX,
        baseLogText: fmt4(logB.logVal),
        operationNote: 'Subtract (−)',
        resultingLogText: fmt4(logB.logVal),
        isDenominator: true,
      ));
      rows.add(NumberLogTableRow(
        numberLaTeX: '\\textbf{Difference}',
        baseLogText: '—',
        operationNote: 'log(a ÷ b)',
        resultingLogText: fmt4(netLog),
        isSummaryRow: true,
      ));
    } else {
      // Combined (a * b) / c
      final double numLog = double.parse(fmt4(logA.logVal + logB.logVal));
      if (numLog < logC!.logVal) {
        throw const FormatException(
          'The resulting quotient is less than 1! Please switch to "Logarithms of Numbers Less Than 1" for quotients < 1.',
        );
      }
      netLog = double.parse(fmt4(numLog - logC.logVal));
      exprTex = '\\frac{${p1Raw.trim()} \\times ${p2Raw.trim()}}{${p3Raw.trim()}}';
      final String c1Sf = formatSigFigs(c!, 1);
      roughEst = (double.parse(a1Sf) * double.parse(b1Sf)) / double.parse(c1Sf);
      roughTex = '($a1Sf \\times $b1Sf) \\div $c1Sf \\approx ${formatSigFigs(roughEst, 2)}';

      rows.add(NumberLogTableRow(
        numberLaTeX: p1Raw.trim(),
        standardFormLaTeX: logA.trace.standardFormLaTeX,
        baseLogText: fmt4(logA.logVal),
        operationNote: 'Num (+)',
        resultingLogText: fmt4(logA.logVal),
      ));
      rows.add(NumberLogTableRow(
        numberLaTeX: p2Raw.trim(),
        standardFormLaTeX: logB.trace.standardFormLaTeX,
        baseLogText: fmt4(logB.logVal),
        operationNote: 'Num (+)',
        resultingLogText: fmt4(logB.logVal),
      ));
      rows.add(NumberLogTableRow(
        numberLaTeX: '\\textbf{Numerator Log}',
        baseLogText: '—',
        operationNote: 'Sum',
        resultingLogText: fmt4(numLog),
        isSummaryRow: true,
      ));
      rows.add(NumberLogTableRow(
        numberLaTeX: p3Raw.trim(),
        standardFormLaTeX: logC.trace.standardFormLaTeX,
        baseLogText: fmt4(logC.logVal),
        operationNote: 'Denom (−)',
        resultingLogText: fmt4(logC.logVal),
        isDenominator: true,
      ));
      rows.add(NumberLogTableRow(
        numberLaTeX: '\\textbf{Net Log}',
        baseLogText: '—',
        operationNote: 'Num − Den',
        resultingLogText: fmt4(netLog),
        isSummaryRow: true,
      ));
    }

    final anti = lookupAntilogGtOne(netLog);
    final String tableAns = anti.trace.finalResultLaTeX;
    final String ans3Sf = formatSigFigs(anti.value, 3);

    final List<LogsGtOneStep> steps = [
      LogsGtOneStep(
        stepNumber: 1,
        ruleUsed: 'Laws of Logarithms: log(ab) = log a + log b  &  log(a ÷ b) = log a − log b',
        title: 'Step 1: Look Up the 4-Figure Logarithm of Every Number in the `Number | Log` Table!',
        description:
        '• **${p1Raw.trim()}:** ${logA.trace.standardFormLaTeX} → **\$${fmt4(logA.logVal)}\$**.\n'
            '• **${p2Raw.trim()}:** ${logB.trace.standardFormLaTeX} → **\$${fmt4(logB.logVal)}\$**.'
            '${logC != null ? '\n• **${p3Raw.trim()}:** ${logC.trace.standardFormLaTeX} → **\$${fmt4(logC.logVal)}\$**.' : ''}',
        mathLinesLaTeX: [
          '\\log(${p1Raw.trim()}) = \\mathbf{${fmt4(logA.logVal)}}, \\qquad \\log(${p2Raw.trim()}) = \\mathbf{${fmt4(logB.logVal)}}',
          if (logC != null) '\\log(${p3Raw.trim()}) = \\mathbf{${fmt4(logC.logVal)}}',
        ],
        isRuleRecall: true,
      ),
      LogsGtOneStep(
        stepNumber: 2,
        ruleUsed: variant == 0
            ? 'Add Logarithms for Multiplication'
            : (variant == 1
            ? 'Subtract Denominator Logarithm for Division'
            : 'Add Numerator Logs, Then Subtract Denominator Log'),
        title: 'Step 2: Combine Logarithms in the Right-Hand Column → Net Log = **\$${fmt4(netLog)}\$**!',
        description:
        '• Performing the logarithm arithmetic in the `Log` column yields **\$\\log(\\text{Answer}) = \\mathbf{${fmt4(netLog)}}\$**.',
        mathLinesLaTeX: [
          '\\log(\\text{Answer}) = \\mathbf{${fmt4(netLog)}}',
        ],
      ),
      LogsGtOneStep(
        stepNumber: 3,
        ruleUsed: 'Look Up Antilogarithm & Verify With 1-s.f. Rough Estimate',
        title: 'Step 3: Take Antilog(**${fmt4(netLog)}**) → **\$$tableAns\$** (**\$$ans3Sf\$** to 3 s.f.) • Rough Check: \$$roughTex\$ ✓!',
        description:
        '• Look up mantissa **.${anti.trace.fourSigDigits}** in Antilog tables → **${anti.trace.standardFormLaTeX} = \$$tableAns\$** (**\$$ans3Sf\$** to 3 significant figures).\n'
            '• **Rough Sanity Check (1 s.f.):** **\$$roughTex\$** — confirms the decimal point is 100% in the right spot ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; $exprTex = \\mathbf{$tableAns} \\; (\\mathbf{$ans3Sf} \\text{ to 3 s.f.})',
          '\\text{Rough Check: } $roughTex \\; \\checkmark',
        ],
      ),
    ];

    final String hTex = '\\textbf{Logarithm Calculation: } $exprTex = \\mathbf{$ans3Sf}';
    return LogsGtOneResult(
      logMode: 1,
      ruleRecallTitle: 'Multiplication → ADD Logs  •  Division → SUBTRACT Logs!',
      ruleRecallBody:
      'Logarithms turn hard multiplication and division into simple addition and subtraction. Always run a **1-s.f. rough estimation check** at the end!',
      antilogTrace: anti.trace,
      numberLogRows: rows,
      finalAnswersLaTeX: {
        'Net Logarithm': '\\mathbf{${fmt4(netLog)}}',
        '4-Figure Antilog': '\\mathbf{$tableAns}',
        'Answer (3 s.f.)': '\\mathbf{$ans3Sf}',
        'Rough Check (1 s.f.)': '$roughTex \\; \\checkmark',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $exprTex = \\mathbf{$ans3Sf} \\; (3\\text{ s.f.})',
      ]),
      steps: steps,
      canvasData: LogsGtOneCanvasData(
        totalSteps: steps.length,
        visualKind: LogsGtOneVisualKind.numberLogPipelineBoard,
        primaryLookup: anti.trace,
        pipelineRows: rows,
        roughEstimateLaTeX: roughTex,
        roughEstimatePlain: roughTex,
        tableResultPlain: tableAns,
        rounded3SfPlain: ans3Sf,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Net Log} = ${fmt4(netLog)} \\implies \\text{Antilog} = $tableAns \\approx \\mathbf{$ans3Sf} \\; (3\\text{ s.f.})',
        card1Title: 'Net Logarithm',
        card1LaTeX: '\\mathbf{${fmt4(netLog)}}',
        card2Title: '4-Figure Value',
        card2LaTeX: tableAns,
        card3Title: 'Answer (3 s.f.)',
        card3LaTeX: '\\mathbf{$ans3Sf}',
        bottomSummaryLaTeX:
        '$exprTex = \\mathbf{$ans3Sf} \\quad (\\text{Rough Check: } $roughTex)',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: POWERS & ROOTS USING LOG TABLES (Example 3 & Exercise 1d)
  // ===========================================================================
  static LogsGtOneResult _solvePowerOrRoot({
    required int variant, // 0: Power a^p, 1: Root r√a, 2: Fractional a^(p/r)
    required String baseNumRaw,
    required String exp1Raw,
    required String exp2Raw,
  }) {
    final double a = _parseNumGeOne(baseNumRaw, 'Number');
    final logA = lookupLogGtOne(a, baseNumRaw.trim());

    late double netLog;
    late String exprTex;
    late String opNote;
    late String ruleTitle;
    late String step2Title;
    late String step2Desc;
    late String step2Tex;

    if (variant == 0) {
      // Power a^p
      final p = _parseExponent(exp1Raw, 'Power Exponent');
      netLog = double.parse(fmt4(logA.logVal * p.value));
      exprTex = '(${baseNumRaw.trim()})^{${p.dispTex}}';
      opNote = '× ${p.dispTex}';
      ruleTitle = 'Power Law of Logarithms: log(aⁿ) = n × log a';
      step2Title =
      'Step 2: Multiply \$\\log(${baseNumRaw.trim()}) = ${fmt4(logA.logVal)}\$ by **${p.dispTex}** → **\$${fmt4(netLog)}\$**!';
      step2Desc =
      '• **\$${fmt4(logA.logVal)} \\times ${p.dispTex} = \\mathbf{${fmt4(netLog)}}\$**.';
      step2Tex =
      '\\log\\left(${baseNumRaw.trim()}^{${p.dispTex}}\\right) = ${p.dispTex} \\times ${fmt4(logA.logVal)} = \\mathbf{${fmt4(netLog)}}';
    } else if (variant == 1) {
      // Root r√a
      final r = _parseExponent(exp1Raw.trim().isEmpty ? '2' : exp1Raw, 'Root Index');
      netLog = double.parse(fmt4(logA.logVal / r.value));
      exprTex = r.num == 2
          ? '\\sqrt{${baseNumRaw.trim()}}'
          : '\\sqrt[${r.dispTex}]{${baseNumRaw.trim()}}';
      opNote = '÷ ${r.dispTex}';
      ruleTitle = 'Root Law of Logarithms: log(ⁿ√a) = (log a) ÷ n';
      step2Title =
      'Step 2: Divide \$\\log(${baseNumRaw.trim()}) = ${fmt4(logA.logVal)}\$ by **${r.dispTex}** → **\$${fmt4(netLog)}\$**!';
      step2Desc =
      '• **\$\\frac{${fmt4(logA.logVal)}}{${r.dispTex}} = \\mathbf{${fmt4(netLog)}}\$**.';
      step2Tex =
      '\\log($exprTex) = \\frac{${fmt4(logA.logVal)}}{${r.dispTex}} = \\mathbf{${fmt4(netLog)}}';
    } else {
      // Fractional power a^(p/r)
      final p = _parseExponent(exp1Raw, 'Numerator Power p');
      final r = _parseExponent(exp2Raw.trim().isEmpty ? '2' : exp2Raw, 'Root Denominator r');
      final double afterMul = double.parse(fmt4(logA.logVal * p.value));
      netLog = double.parse(fmt4(afterMul / r.value));
      exprTex = '(${baseNumRaw.trim()})^{${p.dispTex}/${r.dispTex}}';
      opNote = '× ${p.dispTex} ÷ ${r.dispTex}';
      ruleTitle = 'Fractional Power Law: log(a^(p/r)) = (p × log a) ÷ r';
      step2Title =
      'Step 2: Multiply by **${p.dispTex}** (\$${fmt4(afterMul)}\$) & Divide by **${r.dispTex}** → **\$${fmt4(netLog)}\$**!';
      step2Desc =
      '• First multiply: **\$${fmt4(logA.logVal)} \\times ${p.dispTex} = ${fmt4(afterMul)}\$**.\n'
          '• Then divide by root **${r.dispTex}**: **\$\\frac{${fmt4(afterMul)}}{${r.dispTex}} = \\mathbf{${fmt4(netLog)}}\$**.';
      step2Tex =
      '\\frac{${p.dispTex} \\times ${fmt4(logA.logVal)}}{${r.dispTex}} = \\frac{${fmt4(afterMul)}}{${r.dispTex}} = \\mathbf{${fmt4(netLog)}}';
    }

    final anti = lookupAntilogGtOne(netLog);
    final String tableAns = anti.trace.finalResultLaTeX;
    final String ans3Sf = formatSigFigs(anti.value, 3);

    final List<NumberLogTableRow> rows = [
      NumberLogTableRow(
        numberLaTeX: baseNumRaw.trim(),
        standardFormLaTeX: logA.trace.standardFormLaTeX,
        baseLogText: fmt4(logA.logVal),
        operationNote: opNote,
        resultingLogText: fmt4(netLog),
        isSummaryRow: true,
      ),
    ];

    final List<LogsGtOneStep> steps = [
      LogsGtOneStep(
        stepNumber: 1,
        ruleUsed: ruleTitle,
        title: 'Step 1: Look Up \$\\log_{10}(${baseNumRaw.trim()}) = ${fmt4(logA.logVal)}\$ in 4-Figure Tables!',
        description:
        '• **${baseNumRaw.trim()} = ${logA.trace.standardFormLaTeX}** → **\$\\log_{10}(${baseNumRaw.trim()}) = \\mathbf{${fmt4(logA.logVal)}}\$**.',
        mathLinesLaTeX: [
          '\\log_{10}(${baseNumRaw.trim()}) = \\mathbf{${fmt4(logA.logVal)}}',
        ],
        isRuleRecall: true,
      ),
      LogsGtOneStep(
        stepNumber: 2,
        ruleUsed: 'Apply Power / Root Arithmetic on the Logarithm',
        title: step2Title,
        description: step2Desc,
        mathLinesLaTeX: [step2Tex],
      ),
      LogsGtOneStep(
        stepNumber: 3,
        ruleUsed: 'Look Up Antilogarithm to Recover Final Answer',
        title: 'Step 3: Take Antilog(**${fmt4(netLog)}**) → **\$$tableAns\$** (**\$$ans3Sf\$** to 3 s.f.) ✓!',
        description:
        '• Look up mantissa **.${anti.trace.fourSigDigits}** in Antilog tables → **${anti.trace.standardFormLaTeX} = \$$tableAns\$** (**\$$ans3Sf\$** to 3 significant figures) ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; $exprTex = \\mathbf{$tableAns} \\; (\\mathbf{$ans3Sf} \\text{ to 3 s.f.})',
        ],
      ),
    ];

    final String hTex = '\\textbf{Power / Root via Logs: } $exprTex = \\mathbf{$ans3Sf}';
    return LogsGtOneResult(
      logMode: 2,
      ruleRecallTitle: 'Powers → MULTIPLY Log  •  Roots → DIVIDE Log!',
      ruleRecallBody:
      'Logarithms turn powers (**\$a^n\$**) into multiplication (**\$n \\log a\$**) and roots (**\$\\sqrt[n]{a}\$**) into division (**\$\\frac{\\log a}{n}\$**)!',
      antilogTrace: anti.trace,
      numberLogRows: rows,
      finalAnswersLaTeX: {
        'Base Log': fmt4(logA.logVal),
        'Resulting Log': '\\mathbf{${fmt4(netLog)}}',
        '4-Figure Antilog': '\\mathbf{$tableAns}',
        'Answer (3 s.f.)': '\\mathbf{$ans3Sf}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $exprTex = \\mathbf{$ans3Sf} \\; (3\\text{ s.f.})',
      ]),
      steps: steps,
      canvasData: LogsGtOneCanvasData(
        totalSteps: steps.length,
        visualKind: LogsGtOneVisualKind.numberLogPipelineBoard,
        primaryLookup: anti.trace,
        pipelineRows: rows,
        tableResultPlain: tableAns,
        rounded3SfPlain: ans3Sf,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Net Log} = ${fmt4(netLog)} \\implies \\text{Antilog} = $tableAns \\approx \\mathbf{$ans3Sf}',
        card1Title: 'Base Log',
        card1LaTeX: fmt4(logA.logVal),
        card2Title: 'Resulting Log',
        card2LaTeX: '\\mathbf{${fmt4(netLog)}}',
        card3Title: 'Answer (3 s.f.)',
        card3LaTeX: '\\mathbf{$ans3Sf}',
        bottomSummaryLaTeX:
        '$exprTex = \\mathbf{$ans3Sf} \\; (3\\text{ s.f.})',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: COMPOUND POWERS, ROOTS, MULTIPLICATION & DIVISION (Example 4)
  // ===========================================================================
  static LogsGtOneResult _solveCompoundExpression({
    required String p1Raw,
    required String e1Raw,
    required String p2Raw,
    required String e2Raw,
    required String p3Raw,
    required String e3Raw,
    required String p4Raw,
    required String e4Raw,
  }) {
    final double n1 = _parseNumGeOne(p1Raw, 'Numerator Factor 1');
    final exp1 = _parseExponent(e1Raw, 'Numerator Power 1');
    final log1 = lookupLogGtOne(n1, p1Raw.trim());
    final double term1Log = double.parse(fmt4(log1.logVal * exp1.value));

    final bool hasN2 = p2Raw.trim().isNotEmpty;
    final double? n2 = hasN2 ? _parseNumGeOne(p2Raw, 'Numerator Factor 2') : null;
    final exp2 = hasN2 ? _parseExponent(e2Raw, 'Numerator Power 2') : null;
    final log2 = n2 != null ? lookupLogGtOne(n2, p2Raw.trim()) : null;
    final double term2Log =
    log2 != null ? double.parse(fmt4(log2.logVal * exp2!.value)) : 0.0;

    final double numSumLog = double.parse(fmt4(term1Log + term2Log));

    final double d1 = _parseNumGeOne(p3Raw, 'Denominator Factor 1');
    final exp3 = _parseExponent(e3Raw, 'Denominator Power 1');
    final log3 = lookupLogGtOne(d1, p3Raw.trim());
    final double term3Log = double.parse(fmt4(log3.logVal * exp3.value));

    final bool hasD2 = p4Raw.trim().isNotEmpty;
    final double? d2 =
    hasD2 ? _parseNumGeOne(p4Raw, 'Denominator Factor 2') : null;
    final exp4 = hasD2 ? _parseExponent(e4Raw, 'Denominator Power 2') : null;
    final log4 = d2 != null ? lookupLogGtOne(d2, p4Raw.trim()) : null;
    final double term4Log =
    log4 != null ? double.parse(fmt4(log4.logVal * exp4!.value)) : 0.0;

    final double denSumLog = double.parse(fmt4(term3Log + term4Log));

    if (numSumLog < denSumLog) {
      throw const FormatException(
        'Numerator log is smaller than Denominator log (resulting value < 1). Please use "Powers & Roots of Numbers Less Than 1" for compound expressions < 1!',
      );
    }

    final double netLog = double.parse(fmt4(numSumLog - denSumLog));
    final anti = lookupAntilogGtOne(netLog);
    final String tableAns = anti.trace.finalResultLaTeX;
    final String ans3Sf = formatSigFigs(anti.value, 3);

    String fmtFactorTex(String numStr, ({double value, int num, int den, bool isFraction, String dispTex}) e) {
      if (e.num == 1 && e.den == 1) return numStr;
      if (e.num == 1 && e.den == 2) return '\\sqrt{$numStr}';
      if (e.num == 1 && e.den > 2) return '\\sqrt[${e.den}]{$numStr}';
      return '$numStr^{${e.dispTex}}';
    }

    final String f1Tex = fmtFactorTex(p1Raw.trim(), exp1);
    final String f2Tex = hasN2 ? fmtFactorTex(p2Raw.trim(), exp2!) : '';
    final String f3Tex = fmtFactorTex(p3Raw.trim(), exp3);
    final String f4Tex = hasD2 ? fmtFactorTex(p4Raw.trim(), exp4!) : '';

    final String numExpr = hasN2 ? '$f1Tex \\times $f2Tex' : f1Tex;
    final String denExpr = hasD2 ? '$f3Tex \\times $f4Tex' : f3Tex;
    final String fullExpr = '\\frac{$numExpr}{$denExpr}';

    final List<NumberLogTableRow> rows = [
      NumberLogTableRow(
        numberLaTeX: f1Tex,
        standardFormLaTeX: log1.trace.standardFormLaTeX,
        baseLogText: fmt4(log1.logVal),
        operationNote: exp1.dispTex == '1' ? '× 1' : '× ${exp1.dispTex}',
        resultingLogText: fmt4(term1Log),
      ),
      if (log2 != null)
        NumberLogTableRow(
          numberLaTeX: f2Tex,
          standardFormLaTeX: log2.trace.standardFormLaTeX,
          baseLogText: fmt4(log2.logVal),
          operationNote: exp2!.dispTex == '1' ? '× 1' : '× ${exp2.dispTex}',
          resultingLogText: fmt4(term2Log),
        ),
      NumberLogTableRow(
        numberLaTeX: '\\textbf{Numerator Log}',
        baseLogText: '—',
        operationNote: 'Sum (+)',
        resultingLogText: fmt4(numSumLog),
        isSummaryRow: true,
      ),
      NumberLogTableRow(
        numberLaTeX: f3Tex,
        standardFormLaTeX: log3.trace.standardFormLaTeX,
        baseLogText: fmt4(log3.logVal),
        operationNote: exp3.dispTex == '1' ? '× 1' : '× ${exp3.dispTex}',
        resultingLogText: fmt4(term3Log),
        isDenominator: true,
      ),
      if (log4 != null)
        NumberLogTableRow(
          numberLaTeX: f4Tex,
          standardFormLaTeX: log4.trace.standardFormLaTeX,
          baseLogText: fmt4(log4.logVal),
          operationNote: exp4!.dispTex == '1' ? '× 1' : '× ${exp4.dispTex}',
          resultingLogText: fmt4(term4Log),
          isDenominator: true,
        ),
      NumberLogTableRow(
        numberLaTeX: '\\textbf{Denominator Log}',
        baseLogText: '—',
        operationNote: 'Sum (+)',
        resultingLogText: fmt4(denSumLog),
        isDenominator: true,
        isSummaryRow: true,
      ),
      NumberLogTableRow(
        numberLaTeX: '\\textbf{Net Logarithm}',
        baseLogText: '—',
        operationNote: 'Num − Den',
        resultingLogText: fmt4(netLog),
        isSummaryRow: true,
      ),
    ];

    final List<LogsGtOneStep> steps = [
      LogsGtOneStep(
        stepNumber: 1,
        ruleUsed: 'Stage 1 — Evaluate & Sum Numerator Logarithms',
        title: 'Step 1 (Numerator): Find \$\\log(\\text{Numerator}) = ${fmt4(numSumLog)}\$!',
        description:
        '• **Factor 1 (\$${f1Tex}\$):** **\$${fmt4(log1.logVal)} \\times ${exp1.dispTex} = ${fmt4(term1Log)}\$**.'
            '${log2 != null ? '\n• **Factor 2 (\$${f2Tex}\$):** **\$${fmt4(log2.logVal)} \\times ${exp2!.dispTex} = ${fmt4(term2Log)}\$**.' : ''}\n'
            '• **Numerator Log Sum:** **\$\\mathbf{${fmt4(numSumLog)}}\$**.',
        mathLinesLaTeX: [
          '\\log(\\text{Numerator}) = ${log2 != null ? "${fmt4(term1Log)} + ${fmt4(term2Log)} = " : ""}\\mathbf{${fmt4(numSumLog)}}',
        ],
        isRuleRecall: true,
      ),
      LogsGtOneStep(
        stepNumber: 2,
        ruleUsed: 'Stage 2 — Evaluate & Sum Denominator Logarithms',
        title: 'Step 2 (Denominator): Find \$\\log(\\text{Denominator}) = ${fmt4(denSumLog)}\$!',
        description:
        '• **Factor 1 (\$${f3Tex}\$):** **\$${fmt4(log3.logVal)} \\times ${exp3.dispTex} = ${fmt4(term3Log)}\$**.'
            '${log4 != null ? '\n• **Factor 2 (\$${f4Tex}\$):** **\$${fmt4(log4.logVal)} \\times ${exp4!.dispTex} = ${fmt4(term4Log)}\$**.' : ''}\n'
            '• **Denominator Log Sum:** **\$\\mathbf{${fmt4(denSumLog)}}\$**.',
        mathLinesLaTeX: [
          '\\log(\\text{Denominator}) = ${log4 != null ? "${fmt4(term3Log)} + ${fmt4(term4Log)} = " : ""}\\mathbf{${fmt4(denSumLog)}}',
        ],
      ),
      LogsGtOneStep(
        stepNumber: 3,
        ruleUsed: 'Stage 3 — Subtract Denominator Log From Numerator Log & Take Antilog',
        title: 'Step 3: Subtract \$${fmt4(numSumLog)} - ${fmt4(denSumLog)} = ${fmt4(netLog)}\$ → Antilog = **\$$tableAns\$** (**\$$ans3Sf\$** to 3 s.f.) ✓!',
        description:
        '• **Net Logarithm:** **\$${fmt4(numSumLog)} - ${fmt4(denSumLog)} = \\mathbf{${fmt4(netLog)}}\$**.\n'
            '• **Antilogarithm Lookup:** **\$\\text{Antilog}(${fmt4(netLog)}) = ${anti.trace.standardFormLaTeX} = \\mathbf{$tableAns}\$** (**\$\\mathbf{$ans3Sf}\$** to 3 significant figures) ✓!',
        mathLinesLaTeX: [
          '\\text{Net Log} = ${fmt4(numSumLog)} - ${fmt4(denSumLog)} = \\mathbf{${fmt4(netLog)}}',
          '\\therefore \\; $fullExpr = \\mathbf{$tableAns} \\; (\\mathbf{$ans3Sf} \\text{ to 3 s.f.})',
        ],
      ),
    ];

    final String hTex = '\\textbf{Compound Log Evaluation: } $fullExpr = \\mathbf{$ans3Sf}';
    return LogsGtOneResult(
      logMode: 3,
      ruleRecallTitle: 'WAEC Compound Fraction Strategy: Sum Numerator Logs, Sum Denominator Logs, Then Subtract!',
      ruleRecallBody:
      'Never mix numerator and denominator logs prematurely — compute **\$\\log(\\text{Numerator})\$** and **\$\\log(\\text{Denominator})\$** separately in the `Number | Log` table before subtracting!',
      antilogTrace: anti.trace,
      numberLogRows: rows,
      finalAnswersLaTeX: {
        'Numerator Log': fmt4(numSumLog),
        'Denominator Log': fmt4(denSumLog),
        'Net Logarithm': '\\mathbf{${fmt4(netLog)}}',
        'Answer (3 s.f.)': '\\mathbf{$ans3Sf}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $fullExpr = \\mathbf{$ans3Sf} \\; (3\\text{ s.f.})',
      ]),
      steps: steps,
      canvasData: LogsGtOneCanvasData(
        totalSteps: steps.length,
        visualKind: LogsGtOneVisualKind.numberLogPipelineBoard,
        primaryLookup: anti.trace,
        pipelineRows: rows,
        tableResultPlain: tableAns,
        rounded3SfPlain: ans3Sf,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '${fmt4(numSumLog)} - ${fmt4(denSumLog)} = ${fmt4(netLog)} \\implies \\mathbf{$ans3Sf} \\; (3\\text{ s.f.})',
        card1Title: 'Num − Den Log',
        card1LaTeX: '\\mathbf{${fmt4(netLog)}}',
        card2Title: '4-Figure Antilog',
        card2LaTeX: tableAns,
        card3Title: 'Answer (3 s.f.)',
        card3LaTeX: '\\mathbf{$ans3Sf}',
        bottomSummaryLaTeX:
        '$fullExpr = \\mathbf{$ans3Sf} \\; (3\\text{ s.f.})',
      ),
    );
  }
}