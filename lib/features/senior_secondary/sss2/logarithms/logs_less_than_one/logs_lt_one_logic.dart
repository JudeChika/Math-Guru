import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'logs_lt_one_models.dart';

class LogsLtOneLogic {
  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Sections 1.3–1.4, pp. 18–21)
  // ===========================================================================
  static const List<LogsLtOnePreset> examPresets = [
    // Mode 0: Log & Antilog of Numbers < 1
    LogsLtOnePreset(
      chipLabel: "Find log₁₀(0.005812) → 3̄.7643",
      ltMode: 0,
      variant: 0,
      p1: "0.005812",
    ),
    LogsLtOnePreset(
      chipLabel: "Find log₁₀(0.031) → 2̄.4914",
      ltMode: 0,
      variant: 0,
      p1: "0.031",
    ),
    LogsLtOnePreset(
      chipLabel: "Find Antilog(2̄.5682) → 0.0370",
      ltMode: 0,
      variant: 1,
      p1: "2",
      p2: "5682",
    ),
    LogsLtOnePreset(
      chipLabel: "Find Antilog(3̄.7643) → 0.005812",
      ltMode: 0,
      variant: 1,
      p1: "3",
      p2: "7643",
    ),

    // Mode 1: Bar-Notation Addition & Subtraction Drill
    LogsLtOnePreset(
      chipLabel: "Bar Addition (Carry): 3̄.7 + 5̄.8 → 7̄.5",
      ltMode: 1,
      variant: 0,
      p1: "b3.7",
      p2: "b5.8",
    ),
    LogsLtOnePreset(
      chipLabel: "Bar Subtraction (Borrow): 5̄.3 − 2̄.7 → 4̄.6",
      ltMode: 1,
      variant: 1,
      p1: "b5.3",
      p2: "b2.7",
    ),
    LogsLtOnePreset(
      chipLabel: "Bar Sub → Positive: 2̄.4 − 5̄.8 → 2.6",
      ltMode: 1,
      variant: 1,
      p1: "b2.4",
      p2: "b5.8",
    ),
    LogsLtOnePreset(
      chipLabel: "3-Term Mixed Sum: 1.7627 + 3̄.4472 + 1̄.7782",
      ltMode: 1,
      variant: 2,
      p1: "1.7627",
      p2: "b3.4472",
      p3: "b1.7782",
    ),

    // Mode 2: Multiplication & Division With Numbers < 1
    LogsLtOnePreset(
      chipLabel: "Product < 1: 0.0842 × 0.619 → 0.0521",
      ltMode: 2,
      variant: 0,
      p1: "0.0842",
      p2: "0.619",
    ),
    LogsLtOnePreset(
      chipLabel: "3-Factor Mixed: 57.9 × 0.0028 × 0.6 → 0.0973",
      ltMode: 2,
      variant: 0,
      p1: "57.9",
      p2: "0.0028",
      p3: "0.6",
    ),
    LogsLtOnePreset(
      chipLabel: "WAEC Quotient: 0.7685 ÷ 341.5 → 0.00225",
      ltMode: 2,
      variant: 1,
      p1: "0.7685",
      p2: "341.5",
    ),

    // Mode 3: Combined Fractions With Numbers < 1
    LogsLtOnePreset(
      chipLabel: "WAEC Fraction: (4.762 × 0.007853) ÷ 0.0129 → 2.90",
      ltMode: 3,
      p1: "4.762",
      p2: "0.007853",
      p3: "0.0129",
    ),
    LogsLtOnePreset(
      chipLabel: "Small Fraction: (0.0485 × 0.624) ÷ (0.0091 × 15.2)",
      ltMode: 3,
      p1: "0.0485",
      p2: "0.624",
      p3: "0.0091",
      p4: "15.2",
    ),
  ];

  // ===========================================================================
  // AUTHENTIC 4-FIGURE LOG & ANTILOG LOOKUP ENGINE (ALL POSITIVE NUMBERS > 0)
  // ===========================================================================
  static double _log10(double x) => math.log(x) / math.ln10;

  static String formatSigFigs(double x, int sigFigs) {
    if (x == 0 || !x.isFinite) return '0';
    final bool neg = x < 0;
    final double ax = x.abs();
    final int exp = _log10(ax).floor();
    final double scale = math.pow(10.0, exp - (sigFigs - 1)).toDouble();
    final double rounded = (ax / scale).roundToDouble() * scale;
    final int decPlaces = math.max(0, (sigFigs - 1) - exp);

    // Avoid scientific notation for practical SS2 decimals down to 10^-9
    if (decPlaces <= 10) {
      String s = rounded.toStringAsFixed(decPlaces);
      if (decPlaces > 0) {
        s = s.replaceFirst(RegExp(r'0+$'), '');
        if (s.endsWith('.')) s = s.substring(0, s.length - 1);
      }
      return neg ? '-$s' : s;
    }
    final sf = toStandardForm(rounded);
    return neg ? '-${sf.standardPlain}' : sf.standardPlain;
  }

  static ({
  double mantissaA,
  int charN,
  String standardLaTeX,
  String standardPlain,
  }) toStandardForm(double x) {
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
    standardPlain: '$aStr × 10^$n',
    );
  }

  /// Looks up the exact 4-figure base-10 logarithm of any positive number `x > 0`,
  /// returning a clean [BarLogValue] (negative characteristic if `0 < x < 1`,
  /// non-negative if `x >= 1`) plus the full 4-figure table trace.
  static ({BarLogValue barLog, BarFourFigureLookup trace}) lookupLogAny(
      double x,
      String displayInput,
      ) {
    final sf = toStandardForm(x);
    int charN = sf.charN;
    int sig4 = (sf.mantissaA * 1000.0).round();
    if (sig4 >= 10000) {
      sig4 = 1000;
      charN += 1;
    }

    final String sig4Str = sig4.toString().padLeft(4, '0');
    final String rowKey = sig4Str.substring(0, 2);
    final int colIdx = int.parse(sig4Str[2]);
    final int diffIdx = int.parse(sig4Str[3]);

    final int threeDigitInt = int.parse(sig4Str.substring(0, 3));
    final int main4 = (_log10(threeDigitInt / 100.0) * 10000.0).round();
    final int full4 = (_log10(sig4 / 1000.0) * 10000.0).round();
    final int meanDiff = math.max(0, full4 - main4);

    final BarLogValue barVal = BarLogValue(
      characteristic: charN,
      mantissaInt: full4,
    );

    return (
    barLog: barVal,
    trace: BarFourFigureLookup(
      isAntilog: false,
      inputDisplay: displayInput,
      fourSigDigits: sig4Str,
      rowKey: rowKey,
      colDigit: '$colIdx',
      diffDigit: '$diffIdx',
      mainEntry: main4.toString().padLeft(4, '0'),
      meanDiffAdd: meanDiff,
      combinedFourDigits: full4.toString().padLeft(4, '0'),
      characteristic: charN,
      standardFormLaTeX: sf.standardLaTeX,
      finalResultLaTeX: barVal.toLaTeX(),
      finalResultPlain: barVal.toPlain(),
    ),
    );
  }

  /// Looks up the 4-figure Antilogarithm of any [BarLogValue] (positive OR
  /// bar-negative characteristic!).
  static ({double value, BarFourFigureLookup trace}) lookupAntilogBar(
      BarLogValue barLog) {
    final int charN = barLog.characteristic;
    final int mant4 = barLog.mantissaInt.clamp(0, 9999);
    final String mantStr = mant4.toString().padLeft(4, '0');
    final String rowKey = '.${mantStr.substring(0, 2)}';
    final int colIdx = int.parse(mantStr[2]);
    final int diffIdx = int.parse(mantStr[3]);

    final int first3Mant = int.parse(mantStr.substring(0, 3));
    final int mainSig4 =
    (math.pow(10.0, first3Mant / 1000.0) * 1000.0).round();
    final int fullSig4 = (math.pow(10.0, mant4 / 10000.0) * 1000.0).round();
    final int meanDiff = math.max(0, fullSig4 - mainSig4);

    final double sigA = fullSig4 / 1000.0;
    final double finalVal = sigA * math.pow(10.0, charN);
    final String finalStr = formatSigFigs(finalVal, 4);

    String aStr = sigA.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '');
    if (aStr.endsWith('.')) aStr = aStr.substring(0, aStr.length - 1);

    return (
    value: finalVal,
    trace: BarFourFigureLookup(
      isAntilog: true,
      inputDisplay: barLog.toPlain(),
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
      finalResultPlain: finalStr,
    ),
    );
  }

  // ===========================================================================
  // BAR-NOTATION ARITHMETIC ENGINE (EXACT INTEGER MANTISSA ARITHMETIC!)
  // ===========================================================================

  /// Adds a list of [BarLogValue]s cleanly, returning exact carry count and
  /// explicit step-by-step characteristic & mantissa workings.
  static BarArithmeticBreakdown addBarLogs(List<BarLogValue> ops) {
    int totalMant = 0;
    int totalChar = 0;
    for (final op in ops) {
      totalMant += op.mantissaInt;
      totalChar += op.characteristic;
    }

    final int carry = totalMant ~/ 10000;
    final int remMant = totalMant % 10000;
    final int finalChar = totalChar + carry;
    final BarLogValue res = BarLogValue(
      characteristic: finalChar,
      mantissaInt: remMant,
    );

    final String mantAddParts =
    ops.map((o) => '0.${o.mantissa4Digits}').join(' + ');
    final String mantSumDec = (totalMant / 10000.0).toStringAsFixed(4);
    final String mantWork = carry > 0
        ? '$mantAddParts = $mantSumDec → write .${res.mantissa4Digits}, carry +$carry'
        : '$mantAddParts = 0.${res.mantissa4Digits} (no carry)';

    final String charParts = ops
        .map((o) => o.characteristic < 0 ? '(${o.characteristic})' : '${o.characteristic}')
        .join(' + ');
    final String carryStr = carry > 0 ? ' + $carry(carry)' : '';
    final String charResNote =
    finalChar < 0 ? '$finalChar (${finalChar.abs()}\u0304)' : '$finalChar';
    final String charWork = '$charParts$carryStr = $charResNote';

    return BarArithmeticBreakdown(
      isSubtraction: false,
      operands: ops,
      result: res,
      carryOrBorrow: carry,
      charWorkPlain: charWork,
      mantWorkPlain: mantWork,
    );
  }

  /// Subtracts `l1 - l2` in exact Bar Notation with explicit borrowing (`-1`
  /// from characteristic, `+1.0000` to mantissa) whenever `m1 < m2`.
  static BarArithmeticBreakdown subtractBarLogs(
      BarLogValue l1,
      BarLogValue l2,
      ) {
    int c1 = l1.characteristic;
    int m1 = l1.mantissaInt;
    final int c2 = l2.characteristic;
    final int m2 = l2.mantissaInt;

    int borrow = 0;
    late String mantWork;
    if (m1 < m2) {
      borrow = -1;
      m1 += 10000;
      c1 -= 1;
      final int mDiff = m1 - m2;
      final String mDiffStr = mDiff.toString().padLeft(4, '0');
      mantWork =
      '0.${l1.mantissa4Digits} < 0.${l2.mantissa4Digits} → borrow +1.0: 1.${l1.mantissa4Digits} − 0.${l2.mantissa4Digits} = 0.$mDiffStr';
    } else {
      final int mDiff = m1 - m2;
      final String mDiffStr = mDiff.toString().padLeft(4, '0');
      mantWork =
      '0.${l1.mantissa4Digits} − 0.${l2.mantissa4Digits} = 0.$mDiffStr (no borrow)';
    }

    final int finalChar = c1 - c2;
    final int finalMant = m1 - m2;
    final BarLogValue res = BarLogValue(
      characteristic: finalChar,
      mantissaInt: finalMant,
    );

    final String c1Str = l1.characteristic < 0
        ? '(${l1.characteristic})'
        : '${l1.characteristic}';
    final String c2Str = c2 < 0 ? '($c2)' : '$c2';
    final String borrowNote = borrow < 0 ? ' − 1(borrow)' : '';
    final String resNote =
    finalChar < 0 ? '$finalChar (${finalChar.abs()}\u0304)' : '$finalChar';
    final String charWork = '$c1Str$borrowNote − $c2Str = $resNote';

    return BarArithmeticBreakdown(
      isSubtraction: true,
      operands: [l1, l2],
      result: res,
      carryOrBorrow: borrow,
      charWorkPlain: charWork,
      mantWorkPlain: mantWork,
    );
  }

  // ===========================================================================
  // FLEXIBLE PARSERS & LATEX HELPERS
  // ===========================================================================
  static double _parsePositiveNum(String raw, String label,
      {bool requireLessThanOne = false}) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll(' ', '')
        .replaceAll('−', '-')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a positive number for $label.');
    }
    if (s.startsWith('.')) s = '0$s';
    final double? v = double.tryParse(s);
    if (v == null || !v.isFinite || v <= 0) {
      throw FormatException('$label must be a positive number greater than 0.');
    }
    if (requireLessThanOne && v >= 1.0) {
      throw FormatException(
        '$label ($raw) is ≥ 1! Enter a decimal strictly between 0 and 1 (e.g. 0.005812 or 0.031).',
      );
    }
    if (v < 1e-12 || v > 1e12) {
      throw FormatException('$label is out of practical 4-figure table range.');
    }
    return v;
  }

  /// Parses flexible bar-notation strings entered by users or AI:
  /// - `b3.7`, `bar3.7`, `bar 3.7643`, `\bar{3}.7643`, `3̄.7643`, `-3.7` (bar -3 + 0.7)
  /// - `1.7627` (positive characteristic 1 + mantissa .7627)
  static BarLogValue parseBarLogInput(String raw, String label) {
    String s = raw
        .trim()
        .replaceAll(' ', '')
        .replaceAll('−', '-')
        .replaceAll('\u0304', ''); // strip combining overline after checking

    if (s.isEmpty) {
      throw FormatException(
        'Please enter a bar logarithm for $label (e.g. b3.7 or 1.45).',
      );
    }

    final bool hadOverline = raw.contains('\u0304');
    bool isBarNeg = hadOverline;

    // Detect \bar{n}, barN, bN, or leading minus -N
    final RegExp latexBar = RegExp(r'^\\bar\{(\d+)\}(\.\d+)?$');
    final RegExpMatch? ml = latexBar.firstMatch(s);
    if (ml != null) {
      isBarNeg = true;
      s = '${ml.group(1)}${ml.group(2) ?? ".0"}';
    } else if (s.toLowerCase().startsWith('bar')) {
      isBarNeg = true;
      s = s.substring(3);
    } else if (s.toLowerCase().startsWith('b')) {
      isBarNeg = true;
      s = s.substring(1);
    } else if (s.startsWith('-')) {
      isBarNeg = true;
      s = s.substring(1);
    }

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(s)) {
      throw FormatException(
        'Invalid bar logarithm "$raw" in $label! Use formats like "b3.7", "bar2.5682", or "1.45".',
      );
    }

    final List<String> parts = s.split('.');
    final int charMag = int.parse(parts[0]);
    if (charMag > 15) {
      throw FormatException('Characteristic in $label must be ≤ 15.');
    }
    final int charSigned = isBarNeg ? -charMag : charMag;

    String fracStr = parts.length > 1 ? parts[1] : '0';
    if (fracStr.length > 4) {
      // Round cleanly to 4 decimal places
      final double f = double.parse('0.$fracStr');
      final int m4 = (f * 10000.0).round();
      if (m4 >= 10000) {
        return BarLogValue(characteristic: charSigned + 1, mantissaInt: 0);
      }
      return BarLogValue(characteristic: charSigned, mantissaInt: m4);
    }
    final String padded4 = fracStr.padRight(4, '0');
    return BarLogValue(
      characteristic: charSigned,
      mantissaInt: int.parse(padded4),
    );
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
        .replaceAll('**', '')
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
      List<LogsLtOneStep> steps,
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
  static LogsLtOneResult solve({
    required int ltMode,
    int variant = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
  }) {
    try {
      switch (ltMode) {
        case 0:
          return _solveSingleBarLookup(
            isAntilog: variant == 1,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 1:
          return _solveBarArithmeticDrill(
            variant: variant.clamp(0, 2),
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 2:
          return _solveMulDivLtOne(
            isDivision: variant == 1,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 3:
          return _solveCombinedFractionLtOne(
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
          );
        default:
          return LogsLtOneResult.error(
            ltMode: ltMode,
            message: 'Unknown Logarithms (< 1) mode.',
          );
      }
    } catch (e) {
      return LogsLtOneResult.error(
        ltMode: ltMode,
        message: e is FormatException
            ? e.message
            : 'Please check your inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: LOG & ANTILOG OF NUMBERS < 1 IN BAR NOTATION (Examples 5–6)
  // ===========================================================================
  static LogsLtOneResult _solveSingleBarLookup({
    required bool isAntilog,
    required String p1Raw,
    required String p2Raw,
  }) {
    if (!isAntilog) {
      final double x =
      _parsePositiveNum(p1Raw, 'Number N (< 1)', requireLessThanOne: true);
      final String cleanDisp = p1Raw.trim().startsWith('.')
          ? '0${p1Raw.trim()}'
          : p1Raw.trim();
      final res = lookupLogAny(x, cleanDisp);
      final t = res.trace;
      final bVal = res.barLog;
      final int posN = t.characteristic.abs();

      final List<LogsLtOneStep> steps = [
        LogsLtOneStep(
          stepNumber: 1,
          ruleUsed: 'Convert Number < 1 to Standard Form A × 10⁻ⁿ',
          title: 'Step 1: Write \$$cleanDisp = ${t.standardFormLaTeX}\$ → Negative Characteristic = **\$\\bar{$posN}\$** (i.e. **\$-${posN}\$**)!',
          description:
          '• Writing **\$$cleanDisp\$** in standard form gives **\$${t.standardFormLaTeX}\$**.\n'
              '• The negative exponent **\$-${posN}\$** becomes the **Bar Characteristic \$\\mathbf{\\bar{$posN}}\$** (equivalently: count the number of leading zeros including the zero before the decimal point = **$posN**)!',
          mathLinesLaTeX: [
            '$cleanDisp = ${t.standardFormLaTeX} \\implies \\text{Characteristic} = -${posN} = \\mathbf{\\bar{$posN}}',
          ],
          isRuleRecall: true,
        ),
        LogsLtOneStep(
          stepNumber: 2,
          ruleUsed: '4-Figure Table Lookup (Row ${t.rowKey}, Col ${t.colDigit}, Diff +${t.diffDigit})',
          title: 'Step 2: Look Up **${t.fourSigDigits}** in 4-Figure Log Tables → Positive Mantissa = **\$+0.${t.combinedFourDigits}\$**!',
          description:
          '• **Row ${t.rowKey}**, **Col ${t.colDigit}** → **${t.mainEntry}**; **Mean Diff ${t.diffDigit}** → **+${t.meanDiffAdd}**.\n'
              '• **Always-Positive Mantissa:** **\$+0.${t.combinedFourDigits}\$**.',
          mathLinesLaTeX: [
            '\\log(${t.fourSigDigits[0]}.${t.fourSigDigits.substring(1)}) = \\mathbf{+0.${t.combinedFourDigits}}',
          ],
        ),
        LogsLtOneStep(
          stepNumber: 3,
          ruleUsed: 'Write in Bar Notation (Contrast n̄.m vs −n.m!)',
          title: 'Step 3: Combine **\$\\bar{$posN}\$** & **\$+0.${t.combinedFourDigits}\$** → **\$\\log_{10}($cleanDisp) = ${bVal.toLaTeX()}\$** ✓!',
          description:
          '• **Bar Notation Meaning:** **\$${bVal.toLaTeX()} = ${bVal.toSplitLaTeX()}\$** *(only the characteristic is negative; the decimal mantissa stays positive!)*.\n'
              '• **Exam Guardrail:** Never write **\$-${posN}.${t.combinedFourDigits}\$** — that would make the decimal part negative too (in fact, the signed calculator value is **\$${bVal.exactValue.toStringAsFixed(4)}\$**)!',
          mathLinesLaTeX: [
            '\\therefore \\; \\log_{10}($cleanDisp) = \\mathbf{${bVal.toLaTeX()}} = ${bVal.toSplitLaTeX()}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Logarithm (< 1): } \\log_{10}($cleanDisp) = \\mathbf{${bVal.toLaTeX()}}';
      return LogsLtOneResult(
        ltMode: 0,
        ruleRecallTitle: 'Critical SS2 Rule: In Bar Notation n̄.m, ONLY the Characteristic Is Negative!',
        ruleRecallBody:
        '**\$${bVal.toLaTeX()}\$** means **\$${bVal.toSplitLaTeX()}\$** (a negative integer plus a positive 4-figure mantissa) — NEVER confuse it with **\$-${posN}.${t.combinedFourDigits}\$**!',
        lookupTrace: t,
        finalAnswersLaTeX: {
          'Standard Form': t.standardFormLaTeX,
          'Bar Characteristic': '\\mathbf{\\bar{$posN}} \\; (-$posN)',
          'Positive Mantissa': '+0.${t.combinedFourDigits}',
          'log₁₀($cleanDisp)': '\\mathbf{${bVal.toLaTeX()}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\log_{10}($cleanDisp) = \\mathbf{${bVal.toLaTeX()}}',
        ]),
        steps: steps,
        canvasData: LogsLtOneCanvasData(
          totalSteps: steps.length,
          visualKind: LogsLtOneVisualKind.barLookupBoard,
          primaryLookup: t,
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '$cleanDisp = ${t.standardFormLaTeX} \\implies ${bVal.toSplitLaTeX()} = \\mathbf{${bVal.toLaTeX()}}',
          card1Title: 'Bar Characteristic',
          card1LaTeX: '\\mathbf{\\bar{$posN}}',
          card2Title: 'Positive Mantissa',
          card2LaTeX: '+0.${t.combinedFourDigits}',
          card3Title: 'Bar Logarithm',
          card3LaTeX: '\\mathbf{${bVal.toLaTeX()}}',
          bottomSummaryLaTeX:
          '\\log_{10}($cleanDisp) = \\mathbf{${bVal.toLaTeX()}}',
        ),
      );
    }

    // Variant 1: Antilog of Bar Logarithm (p1 = bar characteristic magnitude n, p2 = 4-digit mantissa)
    final String cClean = MathInputSanitizer.sanitize(p1Raw)
        .replaceAll('−', '-')
        .replaceAll('b', '')
        .replaceAll('bar', '')
        .trim();
    final int? nRaw = int.tryParse(cClean);
    if (nRaw == null || nRaw.abs() == 0 || nRaw.abs() > 10) {
      throw const FormatException(
        'Please enter the bar characteristic integer n (1 to 10, e.g. 2 for 2̄).',
      );
    }
    final int posN = nRaw.abs();

    String mClean = MathInputSanitizer.sanitize(p2Raw)
        .replaceAll(' ', '')
        .replaceFirst(RegExp(r'^0?\.'), '')
        .trim();
    if (mClean.isEmpty || !RegExp(r'^\d{1,4}$').hasMatch(mClean)) {
      throw const FormatException(
        'Please enter the positive mantissa digits (1 to 4 digits, e.g. 5682 or .5682).',
      );
    }
    final int mant4 = int.parse(mClean.padRight(4, '0'));
    final BarLogValue barVal = BarLogValue(
      characteristic: -posN,
      mantissaInt: mant4,
    );

    final anti = lookupAntilogBar(barVal);
    final t = anti.trace;
    final int zerosAfterDot = posN - 1;

    final List<LogsLtOneStep> steps = [
      LogsLtOneStep(
        stepNumber: 1,
        ruleUsed: 'Separate Bar Characteristic (n̄) From Positive Mantissa (.xxxx)',
        title: 'Step 1: Split **\$${barVal.toLaTeX()}\$** Into Bar Characteristic **\$\\bar{$posN}\$** (\$10^{-$posN}\$) & Mantissa **.${barVal.mantissa4Digits}**!',
        description:
        '• Look up ONLY the positive decimal part **.${barVal.mantissa4Digits}** in the 4-figure Antilogarithm table!',
        mathLinesLaTeX: [
          '${barVal.toLaTeX()} = \\underbrace{\\bar{$posN}}_{10^{-$posN}} + \\underbrace{0.${barVal.mantissa4Digits}}_{\\text{Antilog Table}}',
        ],
        isRuleRecall: true,
      ),
      LogsLtOneStep(
        stepNumber: 2,
        ruleUsed: '4-Figure Antilogarithm Table Lookup (Row ${t.rowKey}, Col ${t.colDigit}, Diff +${t.diffDigit})',
        title: 'Step 2: Look Up **.${t.fourSigDigits}** in Antilog Tables → Main **${t.mainEntry}** + Diff **${t.meanDiffAdd}** = **${t.combinedFourDigits}**!',
        description:
        '• Row **${t.rowKey}**, Col **${t.colDigit}** → **${t.mainEntry}**; Mean Diff **${t.diffDigit}** → **+${t.meanDiffAdd}** → **${t.combinedFourDigits}**.\n'
            '• Standard Form: **\$${t.standardFormLaTeX}\$**.',
        mathLinesLaTeX: [
          '\\text{Antilog}(${barVal.toLaTeX()}) = ${t.standardFormLaTeX}',
        ],
      ),
      LogsLtOneStep(
        stepNumber: 3,
        ruleUsed: 'Shift Decimal Point $posN Place(s) Left (Place $zerosAfterDot Zero(s) After Decimal Point!)',
        title: 'Step 3: Evaluate **\$${t.standardFormLaTeX}\$** → **\$${t.finalResultLaTeX}\$** ✓!',
        description:
        '• Multiplying by **\$10^{-$posN}\$** moves the decimal point **$posN** place(s) LEFT (giving **$zerosAfterDot** zero(s) right after the decimal point) → **\$\\mathbf{${t.finalResultLaTeX}}\$** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; \\text{Antilog}(${barVal.toLaTeX()}) = ${t.standardFormLaTeX} = \\mathbf{${t.finalResultLaTeX}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Antilogarithm (< 1): } \\text{Antilog}(${barVal.toLaTeX()}) = \\mathbf{${t.finalResultLaTeX}}';
    return LogsLtOneResult(
      ltMode: 0,
      ruleRecallTitle: 'Antilog of n̄.m Rule: Look Up .m → Multiply by 10⁻ⁿ ($zerosAfterDot Zeros After Decimal Point)!',
      ruleRecallBody:
      'A bar characteristic **\$\\bar{$posN}\$** ALWAYS produces a decimal less than 1 with **\$n - 1 = $zerosAfterDot\$** zero(s) immediately after the decimal point!',
      antilogTrace: t,
      finalAnswersLaTeX: {
        'Bar Logarithm': barVal.toLaTeX(),
        'Standard Form': t.standardFormLaTeX,
        'Antilogarithm': '\\mathbf{${t.finalResultLaTeX}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\text{Antilog}(${barVal.toLaTeX()}) = \\mathbf{${t.finalResultLaTeX}}',
      ]),
      steps: steps,
      canvasData: LogsLtOneCanvasData(
        totalSteps: steps.length,
        visualKind: LogsLtOneVisualKind.barLookupBoard,
        primaryLookup: t,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '${t.standardFormLaTeX} = \\mathbf{${t.finalResultLaTeX}}',
        card1Title: 'Bar Power',
        card1LaTeX: '10^{-$posN}',
        card2Title: '4-Sig Digits',
        card2LaTeX: t.combinedFourDigits,
        card3Title: 'Final Decimal',
        card3LaTeX: '\\mathbf{${t.finalResultLaTeX}}',
        bottomSummaryLaTeX:
        '\\text{Antilog}(${barVal.toLaTeX()}) = \\mathbf{${t.finalResultLaTeX}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: BAR-NOTATION ADDITION & SUBTRACTION DRILL STUDIO (Table 1.2 & Ex. 1f)
  // ===========================================================================
  static LogsLtOneResult _solveBarArithmeticDrill({
    required int variant, // 0: Add 2, 1: Sub 2, 2: Add 3
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final BarLogValue l1 = parseBarLogInput(p1Raw, 'First Logarithm');
    final BarLogValue l2 = parseBarLogInput(p2Raw, 'Second Logarithm');
    final BarLogValue? l3 = variant == 2
        ? parseBarLogInput(p3Raw, 'Third Logarithm')
        : null;

    final bool isSub = variant == 1;
    final List<BarLogValue> ops = l3 != null ? [l1, l2, l3] : [l1, l2];
    final BarArithmeticBreakdown br =
    isSub ? subtractBarLogs(l1, l2) : addBarLogs(ops);
    final BarLogValue res = br.result;

    final String exprTex = isSub
        ? '${l1.toLaTeX()} - ${l2.toLaTeX()}'
        : ops.map((o) => o.toLaTeX()).join(' + ');

    final List<LogsLtOneStep> steps = [
      LogsLtOneStep(
        stepNumber: 1,
        ruleUsed: 'Split Every Logarithm Into Directed Characteristic + Positive Mantissa',
        title: 'Step 1: Separate Every Term Into Characteristic (Integer) & Positive Mantissa!',
        description: ops
            .asMap()
            .entries
            .map((e) =>
        '• **Term ${e.key + 1}:** **\$${e.value.toLaTeX()} = ${e.value.toSplitLaTeX()}\$**')
            .join('\n'),
        mathLinesLaTeX: [
          for (final o in ops) '${o.toLaTeX()} = ${o.toSplitLaTeX()}',
        ],
        isRuleRecall: true,
      ),
      LogsLtOneStep(
        stepNumber: 2,
        ruleUsed: isSub
            ? (br.carryOrBorrow < 0
            ? 'Mantissa Borrow Rule: Borrow −1 From Characteristic, Add +1.0000 to Mantissa!'
            : 'Subtract Positive Mantissas Directly')
            : (br.carryOrBorrow > 0
            ? 'Mantissa Carry Rule: Carry +${br.carryOrBorrow} Into Characteristic Column!'
            : 'Add Positive Mantissas Directly'),
        title: isSub
            ? 'Step 2 (Mantissa): ${br.carryOrBorrow < 0 ? "Borrow +1.0 to Keep Mantissa Positive" : "Subtract Mantissas"} → **\$+0.${res.mantissa4Digits}\$**!'
            : 'Step 2 (Mantissa): Sum Positive Mantissas → Write **\$.${res.mantissa4Digits}\$**${br.carryOrBorrow > 0 ? " & Carry **+${br.carryOrBorrow}** Left" : ""}!',
        description: '• **Mantissa Column:** ${br.mantWorkPlain}.',
        mathLinesLaTeX: [
          '\\text{Mantissa} = \\mathbf{+0.${res.mantissa4Digits}}${br.carryOrBorrow != 0 ? " \\quad (${br.carryOrBorrow > 0 ? "\\text{Carry } +${br.carryOrBorrow}" : "\\text{Borrow } -1"})" : ""}',
        ],
      ),
      LogsLtOneStep(
        stepNumber: 3,
        ruleUsed: 'Combine Directed Characteristics (Including Any Carry / Borrow)',
        title: 'Step 3 (Characteristic): Evaluate Directed Integers → **\$${res.characteristic < 0 ? "\\bar{${res.characteristic.abs()}}" : "${res.characteristic}"}\$** → Final Answer **\$${res.toLaTeX()}\$** ✓!',
        description:
        '• **Characteristic Column:** ${br.charWorkPlain}.\n'
            '• **Combined Bar Notation Result:** **\$\\mathbf{${res.toLaTeX()}}\$** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; $exprTex = \\mathbf{${res.toLaTeX()}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Bar-Notation ${isSub ? "Subtraction" : "Addition"}: } $exprTex = \\mathbf{${res.toLaTeX()}}';
    return LogsLtOneResult(
      ltMode: 1,
      ruleRecallTitle: isSub
          ? 'Bar Subtraction Borrow Rule: Mantissa Must Stay POSITIVE (+1.0 to Mantissa, −1 to Characteristic)!'
          : 'Bar Addition Carry Rule: Carry Every Whole +1 From Mantissa Into Directed Characteristics!',
      ruleRecallBody:
      'Always compute the **Mantissa column first**, transfer any **carry (+1)** or **borrow (−1)** into the **Characteristic column**, and then add/subtract directed integers carefully!',
      finalAnswersLaTeX: {
        'Expression': exprTex,
        'Carry / Borrow': br.carryOrBorrow == 0
            ? '0 \\; (\\text{None})'
            : (br.carryOrBorrow > 0
            ? '+${br.carryOrBorrow} \\; (\\text{Carry})'
            : '-1 \\; (\\text{Borrow})'),
        'Result': '\\mathbf{${res.toLaTeX()}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $exprTex = \\mathbf{${res.toLaTeX()}}',
      ]),
      steps: steps,
      canvasData: LogsLtOneCanvasData(
        totalSteps: steps.length,
        visualKind: LogsLtOneVisualKind.barArithmeticBoard,
        arithmeticBreakdown: br,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Split Characteristic (Directed Integer) \\& Mantissa (Always Positive)}',
        card1Title: 'Mantissa Result',
        card1LaTeX: '+0.${res.mantissa4Digits}',
        card2Title: 'Carry / Borrow',
        card2LaTeX: br.carryOrBorrow == 0
            ? '0'
            : (br.carryOrBorrow > 0 ? '+${br.carryOrBorrow}' : '-1'),
        card3Title: 'Final Result',
        card3LaTeX: '\\mathbf{${res.toLaTeX()}}',
        bottomSummaryLaTeX:
        '$exprTex = \\mathbf{${res.toLaTeX()}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: MULTIPLICATION & DIVISION WITH NUMBERS < 1 (Examples 7–10, Ex. 1g)
  // ===========================================================================
  static LogsLtOneResult _solveMulDivLtOne({
    required bool isDivision,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final double a = _parsePositiveNum(p1Raw, 'First Number');
    final double b = _parsePositiveNum(p2Raw, 'Second Number');
    final bool hasThird = !isDivision && p3Raw.trim().isNotEmpty;
    final double? c =
    hasThird ? _parsePositiveNum(p3Raw, 'Third Number') : null;

    final logA = lookupLogAny(a, p1Raw.trim());
    final logB = lookupLogAny(b, p2Raw.trim());
    final logC = c != null ? lookupLogAny(c, p3Raw.trim()) : null;

    final BarArithmeticBreakdown br = isDivision
        ? subtractBarLogs(logA.barLog, logB.barLog)
        : addBarLogs([
      logA.barLog,
      logB.barLog,
      if (logC != null) logC.barLog,
    ]);

    final BarLogValue netLog = br.result;
    final anti = lookupAntilogBar(netLog);
    final String tableAns = anti.trace.finalResultLaTeX;
    final String ans3Sf = formatSigFigs(anti.value, 3);

    final String a1 = formatSigFigs(a, 1);
    final String b1 = formatSigFigs(b, 1);
    final double roughVal = isDivision
        ? double.parse(a1) / double.parse(b1)
        : (c != null
        ? double.parse(a1) *
        double.parse(b1) *
        double.parse(formatSigFigs(c, 1))
        : double.parse(a1) * double.parse(b1));
    final String roughStr = isDivision
        ? '$a1 ÷ $b1 ≈ ${formatSigFigs(roughVal, 2)}'
        : (c != null
        ? '$a1 × $b1 × ${formatSigFigs(c, 1)} ≈ ${formatSigFigs(roughVal, 2)}'
        : '$a1 × $b1 ≈ ${formatSigFigs(roughVal, 2)}');

    final String exprTex = isDivision
        ? '${p1Raw.trim()} \\div ${p2Raw.trim()}'
        : (hasThird
        ? '${p1Raw.trim()} \\times ${p2Raw.trim()} \\times ${p3Raw.trim()}'
        : '${p1Raw.trim()} \\times ${p2Raw.trim()}');

    final List<BarNumberLogRow> rows = [
      BarNumberLogRow(
        numberLaTeX: p1Raw.trim(),
        standardFormLaTeX: logA.trace.standardFormLaTeX,
        logLaTeX: logA.barLog.toLaTeX(),
        logPlain: logA.barLog.toPlain(),
        operationNote: isDivision ? 'Numerator' : 'Add (+)',
      ),
      BarNumberLogRow(
        numberLaTeX: p2Raw.trim(),
        standardFormLaTeX: logB.trace.standardFormLaTeX,
        logLaTeX: logB.barLog.toLaTeX(),
        logPlain: logB.barLog.toPlain(),
        operationNote: isDivision ? 'Subtract (−)' : 'Add (+)',
        isDenominator: isDivision,
      ),
      if (logC != null)
        BarNumberLogRow(
          numberLaTeX: p3Raw.trim(),
          standardFormLaTeX: logC.trace.standardFormLaTeX,
          logLaTeX: logC.barLog.toLaTeX(),
          logPlain: logC.barLog.toPlain(),
          operationNote: 'Add (+)',
        ),
      BarNumberLogRow(
        numberLaTeX: isDivision ? '\\textbf{Difference}' : '\\textbf{Sum of Logs}',
        logLaTeX: netLog.toLaTeX(),
        logPlain: netLog.toPlain(),
        operationNote: isDivision ? 'Log(a ÷ b)' : 'Log(Product)',
        isSummaryRow: true,
      ),
    ];

    final List<LogsLtOneStep> steps = [
      LogsLtOneStep(
        stepNumber: 1,
        ruleUsed: 'Look Up 4-Figure Bar Logarithms for All Operands',
        title: 'Step 1: Write Each Operand in Standard Form & Read Its Bar Logarithm!',
        description:
        '• **${p1Raw.trim()}** (${logA.trace.standardFormLaTeX}) → **\$${logA.barLog.toLaTeX()}\$**.\n'
            '• **${p2Raw.trim()}** (${logB.trace.standardFormLaTeX}) → **\$${logB.barLog.toLaTeX()}\$**.'
            '${logC != null ? '\n• **${p3Raw.trim()}** (${logC.trace.standardFormLaTeX}) → **\$${logC.barLog.toLaTeX()}\$**.' : ''}',
        mathLinesLaTeX: [
          '\\log(${p1Raw.trim()}) = \\mathbf{${logA.barLog.toLaTeX()}}, \\qquad \\log(${p2Raw.trim()}) = \\mathbf{${logB.barLog.toLaTeX()}}',
          if (logC != null)
            '\\log(${p3Raw.trim()}) = \\mathbf{${logC.barLog.toLaTeX()}}',
        ],
        isRuleRecall: true,
      ),
      LogsLtOneStep(
        stepNumber: 2,
        ruleUsed: isDivision
            ? 'Subtract Bar Logarithms (Watch Borrows & Directed Characteristics!)'
            : 'Add Bar Logarithms (Carry Any +1 From Positive Mantissas!)',
        title: 'Step 2: Combine in Bar Notation → Net Log = **\$${netLog.toLaTeX()}\$**!',
        description:
        '• **Mantissas:** ${br.mantWorkPlain}.\n'
            '• **Characteristics:** ${br.charWorkPlain}.\n'
            '• **Net Logarithm:** **\$\\mathbf{${netLog.toLaTeX()}}\$**.',
        mathLinesLaTeX: [
          '\\log(\\text{Answer}) = \\mathbf{${netLog.toLaTeX()}}',
        ],
      ),
      LogsLtOneStep(
        stepNumber: 3,
        ruleUsed: 'Look Up Antilogarithm & Verify With 1-s.f. Rough Estimate',
        title: 'Step 3: Take Antilog(**\$${netLog.toLaTeX()}\$**) → **\$$tableAns\$** (**\$$ans3Sf\$** to 3 s.f.) ✓!',
        description:
        '• Look up mantissa **.${anti.trace.fourSigDigits}** in Antilog tables → **${anti.trace.standardFormLaTeX} = \$$tableAns\$** (**\$$ans3Sf\$** to 3 s.f.).\n'
            '• **Rough Check (1 s.f.):** **$roughStr** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; $exprTex = ${anti.trace.standardFormLaTeX} = \\mathbf{$ans3Sf} \\; (3\\text{ s.f.})',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Bar-Log ${isDivision ? "Division" : "Multiplication"}: } $exprTex = \\mathbf{$ans3Sf}';
    return LogsLtOneResult(
      ltMode: 2,
      ruleRecallTitle: 'Bar-Notation Multiplication & Division: Add for ×, Subtract for ÷ — Keep Mantissas Positive!',
      ruleRecallBody:
      'When adding or subtracting bar logarithms in the `Number | Log` table, treat the **Characteristic** as a directed integer and the **Mantissa** as always positive!',
      antilogTrace: anti.trace,
      numberLogRows: rows,
      finalAnswersLaTeX: {
        'Net Bar Log': '\\mathbf{${netLog.toLaTeX()}}',
        'Standard Form': anti.trace.standardFormLaTeX,
        'Answer (3 s.f.)': '\\mathbf{$ans3Sf}',
        'Rough Check': '\\text{$roughStr} \\; \\checkmark',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $exprTex = \\mathbf{$ans3Sf} \\; (3\\text{ s.f.})',
      ]),
      steps: steps,
      canvasData: LogsLtOneCanvasData(
        totalSteps: steps.length,
        visualKind: LogsLtOneVisualKind.barPipelineBoard,
        primaryLookup: anti.trace,
        pipelineRows: rows,
        roughEstimatePlain: roughStr,
        tableResultPlain: tableAns,
        rounded3SfPlain: ans3Sf,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Net Log} = ${netLog.toLaTeX()} \\implies \\text{Antilog} = $tableAns \\approx \\mathbf{$ans3Sf}',
        card1Title: 'Net Bar Log',
        card1LaTeX: '\\mathbf{${netLog.toLaTeX()}}',
        card2Title: '4-Fig Antilog',
        card2LaTeX: tableAns,
        card3Title: 'Answer (3 s.f.)',
        card3LaTeX: '\\mathbf{$ans3Sf}',
        bottomSummaryLaTeX:
        '$exprTex = \\mathbf{$ans3Sf} \\quad (\\text{Rough Check: } \\text{$roughStr})',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: COMBINED FRACTIONS WITH NUMBERS < 1 (Example 11 & Ex. 1g #19–24)
  // ===========================================================================
  static LogsLtOneResult _solveCombinedFractionLtOne({
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
  }) {
    final double n1 = _parsePositiveNum(p1Raw, 'Numerator 1');
    final bool hasN2 = p2Raw.trim().isNotEmpty;
    final double? n2 = hasN2 ? _parsePositiveNum(p2Raw, 'Numerator 2') : null;

    final double d1 = _parsePositiveNum(p3Raw, 'Denominator 1');
    final bool hasD2 = p4Raw.trim().isNotEmpty;
    final double? d2 = hasD2 ? _parsePositiveNum(p4Raw, 'Denominator 2') : null;

    final logN1 = lookupLogAny(n1, p1Raw.trim());
    final logN2 = n2 != null ? lookupLogAny(n2, p2Raw.trim()) : null;
    final logD1 = lookupLogAny(d1, p3Raw.trim());
    final logD2 = d2 != null ? lookupLogAny(d2, p4Raw.trim()) : null;

    final BarArithmeticBreakdown numSumBr = logN2 != null
        ? addBarLogs([logN1.barLog, logN2.barLog])
        : addBarLogs([logN1.barLog]);
    final BarArithmeticBreakdown denSumBr = logD2 != null
        ? addBarLogs([logD1.barLog, logD2.barLog])
        : addBarLogs([logD1.barLog]);
    final BarArithmeticBreakdown diffBr =
    subtractBarLogs(numSumBr.result, denSumBr.result);

    final BarLogValue netLog = diffBr.result;
    final anti = lookupAntilogBar(netLog);
    final String tableAns = anti.trace.finalResultLaTeX;
    final String ans3Sf = formatSigFigs(anti.value, 3);

    final double roughVal =
        (double.parse(formatSigFigs(n1, 1)) *
            (n2 != null ? double.parse(formatSigFigs(n2, 1)) : 1.0)) /
            (double.parse(formatSigFigs(d1, 1)) *
                (d2 != null ? double.parse(formatSigFigs(d2, 1)) : 1.0));
    final String roughStr = '≈ ${formatSigFigs(roughVal, 2)}';

    final String numExpr =
    hasN2 ? '${p1Raw.trim()} \\times ${p2Raw.trim()}' : p1Raw.trim();
    final String denExpr =
    hasD2 ? '${p3Raw.trim()} \\times ${p4Raw.trim()}' : p3Raw.trim();
    final String fullExpr = '\\frac{$numExpr}{$denExpr}';

    final List<BarNumberLogRow> rows = [
      BarNumberLogRow(
        numberLaTeX: p1Raw.trim(),
        standardFormLaTeX: logN1.trace.standardFormLaTeX,
        logLaTeX: logN1.barLog.toLaTeX(),
        logPlain: logN1.barLog.toPlain(),
        operationNote: 'Num (+)',
      ),
      if (logN2 != null)
        BarNumberLogRow(
          numberLaTeX: p2Raw.trim(),
          standardFormLaTeX: logN2.trace.standardFormLaTeX,
          logLaTeX: logN2.barLog.toLaTeX(),
          logPlain: logN2.barLog.toPlain(),
          operationNote: 'Num (+)',
        ),
      BarNumberLogRow(
        numberLaTeX: '\\textbf{Numerator Log}',
        logLaTeX: numSumBr.result.toLaTeX(),
        logPlain: numSumBr.result.toPlain(),
        operationNote: 'Num Sum',
        isSummaryRow: true,
      ),
      BarNumberLogRow(
        numberLaTeX: p3Raw.trim(),
        standardFormLaTeX: logD1.trace.standardFormLaTeX,
        logLaTeX: logD1.barLog.toLaTeX(),
        logPlain: logD1.barLog.toPlain(),
        operationNote: 'Denom (+)',
        isDenominator: true,
      ),
      if (logD2 != null)
        BarNumberLogRow(
          numberLaTeX: p4Raw.trim(),
          standardFormLaTeX: logD2.trace.standardFormLaTeX,
          logLaTeX: logD2.barLog.toLaTeX(),
          logPlain: logD2.barLog.toPlain(),
          operationNote: 'Denom (+)',
          isDenominator: true,
        ),
      BarNumberLogRow(
        numberLaTeX: '\\textbf{Denominator Log}',
        logLaTeX: denSumBr.result.toLaTeX(),
        logPlain: denSumBr.result.toPlain(),
        operationNote: 'Den Sum',
        isDenominator: true,
        isSummaryRow: true,
      ),
      BarNumberLogRow(
        numberLaTeX: '\\textbf{Net Bar Log}',
        logLaTeX: netLog.toLaTeX(),
        logPlain: netLog.toPlain(),
        operationNote: 'Num − Den',
        isSummaryRow: true,
      ),
    ];

    final List<LogsLtOneStep> steps = [
      LogsLtOneStep(
        stepNumber: 1,
        ruleUsed: 'Stage 1 — Sum Numerator Bar Logarithms',
        title: 'Step 1 (Numerator): Find \$\\log(\\text{Numerator}) = ${numSumBr.result.toLaTeX()}\$!',
        description:
        '• **${p1Raw.trim()}:** **\$${logN1.barLog.toLaTeX()}\$**'
            '${logN2 != null ? '; **${p2Raw.trim()}:** **\$${logN2.barLog.toLaTeX()}\$** → ${numSumBr.charWorkPlain}.' : '.'}',
        mathLinesLaTeX: [
          '\\log(\\text{Numerator}) = \\mathbf{${numSumBr.result.toLaTeX()}}',
        ],
        isRuleRecall: true,
      ),
      LogsLtOneStep(
        stepNumber: 2,
        ruleUsed: 'Stage 2 — Sum Denominator Bar Logarithms',
        title: 'Step 2 (Denominator): Find \$\\log(\\text{Denominator}) = ${denSumBr.result.toLaTeX()}\$!',
        description:
        '• **${p3Raw.trim()}:** **\$${logD1.barLog.toLaTeX()}\$**'
            '${logD2 != null ? '; **${p4Raw.trim()}:** **\$${logD2.barLog.toLaTeX()}\$** → ${denSumBr.charWorkPlain}.' : '.'}',
        mathLinesLaTeX: [
          '\\log(\\text{Denominator}) = \\mathbf{${denSumBr.result.toLaTeX()}}',
        ],
      ),
      LogsLtOneStep(
        stepNumber: 3,
        ruleUsed: 'Stage 3 — Subtract Denominator Log From Numerator Log & Take Antilog',
        title: 'Step 3: Subtract \$${numSumBr.result.toLaTeX()} - ${denSumBr.result.toLaTeX()} = ${netLog.toLaTeX()}\$ → Antilog = **\$$ans3Sf\$** (3 s.f.) ✓!',
        description:
        '• **Mantissa Subtraction:** ${diffBr.mantWorkPlain}.\n'
            '• **Characteristic Subtraction:** ${diffBr.charWorkPlain}.\n'
            '• **Antilogarithm:** **\$\\text{Antilog}(${netLog.toLaTeX()}) = ${anti.trace.standardFormLaTeX} = \\mathbf{$tableAns}\$** (**\$\\mathbf{$ans3Sf}\$** to 3 s.f., rough check **$roughStr**) ✓!',
        mathLinesLaTeX: [
          '\\text{Net Log} = ${numSumBr.result.toLaTeX()} - ${denSumBr.result.toLaTeX()} = \\mathbf{${netLog.toLaTeX()}}',
          '\\therefore \\; $fullExpr = \\mathbf{$tableAns} \\; (\\mathbf{$ans3Sf} \\text{ to 3 s.f.})',
        ],
      ),
    ];

    final String hTex = '\\textbf{Compound Bar-Log Fraction: } $fullExpr = \\mathbf{$ans3Sf}';
    return LogsLtOneResult(
      ltMode: 3,
      ruleRecallTitle: 'WAEC Combined Bar-Log Fractions: Sum Numerator, Sum Denominator, Then Subtract Carefully!',
      ruleRecallBody:
      'Remember subtracting a negative characteristic adds it (e.g. **\$\\bar{2} - \\bar{2} = (-2) - (-2) = 0\$**)!',
      antilogTrace: anti.trace,
      numberLogRows: rows,
      finalAnswersLaTeX: {
        'Numerator Log': numSumBr.result.toLaTeX(),
        'Denominator Log': denSumBr.result.toLaTeX(),
        'Net Bar Log': '\\mathbf{${netLog.toLaTeX()}}',
        'Answer (3 s.f.)': '\\mathbf{$ans3Sf}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $fullExpr = \\mathbf{$ans3Sf} \\; (3\\text{ s.f.})',
      ]),
      steps: steps,
      canvasData: LogsLtOneCanvasData(
        totalSteps: steps.length,
        visualKind: LogsLtOneVisualKind.barPipelineBoard,
        primaryLookup: anti.trace,
        pipelineRows: rows,
        roughEstimatePlain: roughStr,
        tableResultPlain: tableAns,
        rounded3SfPlain: ans3Sf,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '${numSumBr.result.toLaTeX()} - ${denSumBr.result.toLaTeX()} = ${netLog.toLaTeX()} \\implies \\mathbf{$ans3Sf}',
        card1Title: 'Net Bar Log',
        card1LaTeX: '\\mathbf{${netLog.toLaTeX()}}',
        card2Title: '4-Fig Antilog',
        card2LaTeX: tableAns,
        card3Title: 'Answer (3 s.f.)',
        card3LaTeX: '\\mathbf{$ans3Sf}',
        bottomSummaryLaTeX:
        '$fullExpr = \\mathbf{$ans3Sf} \\; (\\text{Rough Check } $roughStr)',
      ),
    );
  }
}