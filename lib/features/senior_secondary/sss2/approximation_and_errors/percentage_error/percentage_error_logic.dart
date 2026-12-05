import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'percentage_error_models.dart';

class PercentageErrorLogic {
  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 4.2 & Exercise 4b)
  // ===========================================================================
  static const List<PercentageErrorPreset> examPresets = [
    // Textbook Worked Examples & Fig. 4.1
    PercentageErrorPreset(
      chipLabel: "Fig. 4.1a: Room Width 2.8 m (2 s.f., u = 0.1) → ±1.79%",
      toolMode: 0,
      subOption: 0,
      p1: "2.8",
      p2: "0.1",
      unit: "m",
    ),
    PercentageErrorPreset(
      chipLabel: "Fig. 4.1b: Same Room 280 cm (Nearest cm, u = 1) → ±0.18%",
      toolMode: 0,
      subOption: 0,
      p1: "280",
      p2: "1",
      unit: "cm",
    ),
    PercentageErrorPreset(
      chipLabel: "Example 7: Pole 5 m (Nearest m, u = 1) → ±10%",
      toolMode: 0,
      subOption: 0,
      p1: "5",
      p2: "1",
      unit: "m",
    ),
    PercentageErrorPreset(
      chipLabel: "Example 8 (All 3): Track 400 m (Nearest 1 m, 10 m & 1 s.f.)",
      toolMode: 0,
      subOption: 1,
      p1: "400",
      p2: "1, 10, 100",
      unit: "m",
    ),
    PercentageErrorPreset(
      chipLabel: "Example 9 (WAEC): Stick 1.75 m Measured as 1.80 m → +2 6/7%",
      toolMode: 1,
      p1: "1.75",
      p2: "1.80",
      unit: "m",
    ),
    PercentageErrorPreset(
      chipLabel: "Example 10: Square 5 cm Measured as 4.9 cm → −2% & −3.96%",
      toolMode: 2,
      subOption: 0,
      p1: "5",
      p2: "4.9",
      unit: "cm",
    ),
    PercentageErrorPreset(
      chipLabel: "Formula Guide: Divide by Measurement vs. True Value",
      toolMode: 4,
    ),

    // Exercise 4b Practice Variations
    PercentageErrorPreset(
      chipLabel: "Ex. 4b Q1c: Earth Radius 6,400 km (2 s.f., u = 100) → ±25/32%",
      toolMode: 0,
      subOption: 0,
      p1: "6400",
      p2: "100",
      unit: "km",
    ),
    PercentageErrorPreset(
      chipLabel: "Ex. 4b Q1d: Distance 9.8 km (1 d.p., u = 0.1) → ±25/49%",
      toolMode: 0,
      subOption: 0,
      p1: "9.8",
      p2: "0.1",
      unit: "km",
    ),
    PercentageErrorPreset(
      chipLabel: "Ex. 4b Q1f: Petrol 7.5 L (Nearest 0.1 L) → ±⅔%",
      toolMode: 0,
      subOption: 0,
      p1: "7.5",
      p2: "0.1",
      unit: "litres",
    ),
    PercentageErrorPreset(
      chipLabel: "Ex. 4b Q4: Stick 8 cm Measured as 8.5 cm → +6¼%",
      toolMode: 1,
      p1: "8",
      p2: "8.5",
      unit: "cm",
    ),
    PercentageErrorPreset(
      chipLabel: "Ex. 4b Q6: Line 10.2 cm Drawn as 10 cm → −1 49/51%",
      toolMode: 1,
      p1: "10.2",
      p2: "10",
      unit: "cm",
    ),
    PercentageErrorPreset(
      chipLabel: "Ex. 4b Q7: Cola Can 341 ml Labelled 330 ml → −3 7/31%",
      toolMode: 1,
      p1: "341",
      p2: "330",
      unit: "ml",
    ),
    PercentageErrorPreset(
      chipLabel: "Ex. 4b Q8: Stick 20 cm with 5% Error → 21 cm or 19 cm",
      toolMode: 3,
      subOption: 0,
      p1: "20",
      p2: "5",
      unit: "cm",
    ),
    PercentageErrorPreset(
      chipLabel: "Ex. 4b Q9: Road 69.3 km with −1% Error → True = 70 km",
      toolMode: 3,
      subOption: 1,
      p1: "69.3",
      p2: "-1",
      unit: "km",
    ),
    PercentageErrorPreset(
      chipLabel: "Ex. 4b Q10: Square 10 cm Measured as 9.9 cm → −1% & −1.99%",
      toolMode: 2,
      subOption: 0,
      p1: "10",
      p2: "9.9",
      unit: "cm",
    ),
  ];

  // ===========================================================================
  // EXACT RATIONAL PARSING, FORMATTING & FULL-STEP PROTOCOL HELPERS
  // ===========================================================================

  static String fmtDouble(double value, {int decimals = 2, int? maxDecimals}) {
    final int effectiveDecimals = maxDecimals ?? decimals;
    if (value.isNaN || value.isInfinite) return '0';
    if (value.abs() < 1e-11) return '0';
    if ((value - value.roundToDouble()).abs() < 1e-9 && value.abs() < 1e14) {
      return value.round().toString();
    }
    String fixed = value.toStringAsFixed(effectiveDecimals);
    if (fixed.contains('.')) {
      fixed = fixed.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return fixed;
  }

  static String formatReadableNum(double v, {int maxDecimals = 6}) {
    final String s = fmtDouble(v, decimals: maxDecimals);
    final bool neg = s.startsWith('-');
    final String body = neg ? s.substring(1) : s;
    final parts = body.split('.');
    final intPart = parts[0];
    final fracPart = parts.length > 1 ? parts[1] : '';
    String grouped = intPart;
    if (intPart.length >= 5) {
      final sb = StringBuffer();
      for (int i = 0; i < intPart.length; i++) {
        if (i > 0 && (intPart.length - i) % 3 == 0) sb.write(',');
        sb.write(intPart[i]);
      }
      grouped = sb.toString();
    }
    return '${neg ? "-" : ""}$grouped${fracPart.isEmpty ? "" : ".$fracPart"}';
  }

  static String _withUnitPlain(String numStr, String unit) {
    final u = unit.trim();
    if (u.isEmpty) return numStr;
    if (u == '₦' || u == r'$' || u == 'US\$') return '$u$numStr';
    return '$numStr $u';
  }

  static String _withUnitLaTeX(String numTex, String unit) {
    final u = unit.trim();
    if (u.isEmpty) return numTex;
    final safeU = _escTexText(u);
    if (u == '₦' || u == r'$' || u == 'US\$') {
      return '\\text{$safeU}$numTex';
    }
    return '$numTex\\text{ $safeU}';
  }

  /// Parses an integer, finite decimal (`1.75`, `0.05`, `-1`), or fraction (`1/4`)
  /// into an exact reduced [_Frac] with zero floating-point rounding drift.
  static _Frac _parseExactFrac(String raw, String fieldName) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll(' ', '')
        .replaceAll('%', '')
        .replaceAll('₦', '')
        .replaceAll(r'$', '')
        .replaceAll('−', '-')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a value for $fieldName.');
    }
    if (s.startsWith('+')) s = s.substring(1);

    // 1. Fraction a/b
    final fm = RegExp(r'^([+-]?\d+)/([+-]?\d+)$').firstMatch(s);
    if (fm != null) {
      final n = int.parse(fm.group(1)!);
      final d = int.parse(fm.group(2)!);
      if (d == 0) {
        throw FormatException('Denominator cannot be 0 in $fieldName.');
      }
      return _Frac.reduced(n, d);
    }

    // 2. Integer
    final int? iv = int.tryParse(s);
    if (iv != null) {
      return _Frac(iv, 1);
    }

    // 3. Finite decimal
    final dm = RegExp(r'^([+-]?)(\d*)\.(\d+)$').firstMatch(s);
    if (dm != null) {
      final bool neg = dm.group(1) == '-';
      final String intPart = dm.group(2)!.isEmpty ? '0' : dm.group(2)!;
      final String fracPart = dm.group(3)!;
      if (fracPart.length > 7) {
        throw FormatException(
          'Please keep decimals to 7 decimal places or fewer in $fieldName.',
        );
      }
      final int den = math.pow(10, fracPart.length).round();
      final int absN = int.parse(intPart) * den + int.parse(fracPart);
      return _Frac.reduced(neg ? -absN : absN, den);
    }

    throw FormatException('"$raw" is not a valid number for $fieldName.');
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±)');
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
          case '∴':
            out.write('\\therefore ');
            break;
          case '±':
            out.write(' \\pm ');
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

  static String _ensurePureLaTeX(String tex) {
    return tex
        .replaceAll('∴', '\\therefore ')
        .replaceAll('×', ' \\times ')
        .replaceAll('÷', ' \\div ')
        .replaceAll('≈', ' \\approx ')
        .replaceAll('−', '-')
        .replaceAll('±', '\\pm ')
        .replaceAll('≤', ' \\le ')
        .replaceAll('≥', ' \\ge ')
        .replaceAll('≠', ' \\neq ');
  }

  static String _ruleReasonToLaTeX(String reason) {
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±)');
    final StringBuffer out = StringBuffer();
    int p = 0;
    for (final RegExpMatch sm in symReg.allMatches(reason)) {
      if (sm.start > p) {
        final String sub = reason.substring(p, sm.start);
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
        case '∴':
          out.write('\\therefore ');
          break;
        case '±':
          out.write(' \\pm ');
          break;
      }
      p = sm.end;
    }
    if (p < reason.length) {
      final String tail = reason.substring(p);
      if (tail.isNotEmpty) out.write('\\text{${_escTexText(tail)}}');
    }
    return out.toString();
  }

  /// Builds the full, unabridged mathematical working for Section 3
  /// ("Exam-Ready Solution Protocol"), printing Given Information, every
  /// Step Title, its Rule/Reason, and every single indented LaTeX equation
  /// line by line so young SS2 students never miss a single fraction or % step.
  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<PercentageErrorStep> steps,
      List<String> summaryLines,
      ) {
    final List<String> lines = [
      _ensurePureLaTeX(headerTex),
    ];

    if (givenSummaryItems.isNotEmpty) {
      lines.add('');
      lines.add('\\textbf{Given Information:}');
      for (final g in givenSummaryItems) {
        lines.add('\\bullet \\; ${_ruleReasonToLaTeX(g)}');
      }
    }

    for (final st in steps) {
      lines.add('');
      lines.add(
        '\\textbf{Step ${st.stepNumber}:} \\; ${_richTitleToLaTeX(st.title)}',
      );
      lines.add(
        '\\quad \\textit{Rule / Reason: } ${_ruleReasonToLaTeX(st.ruleUsed)}',
      );
      for (final mLine in st.mathLinesLaTeX) {
        final String trimmed = mLine.trim();
        if (trimmed.isNotEmpty) {
          lines.add('\\qquad ${_ensurePureLaTeX(trimmed)}');
        }
      }
    }

    lines.add('');
    for (final sLine in summaryLines) {
      if (sLine.trim().isNotEmpty) {
        lines.add(_ensurePureLaTeX(sLine.trim()));
      }
    }
    return lines;
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================

  static PercentageErrorResult solve({
    required int toolMode,
    int subOption = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    String unitRaw = '',
  }) {
    try {
      final String unit = unitRaw.trim();
      switch (toolMode) {
        case 0:
          if (subOption == 1) {
            return _solveMultiPrecisionComparison(
              measRaw: p1Raw,
              unitsListRaw: p2Raw,
              unit: unit,
            );
          }
          return _solveRoundedMeasurementError(
            measRaw: p1Raw,
            unitStepRaw: p2Raw,
            unit: unit,
          );
        case 1:
          return _solveTrueVsMeasuredError(
            trueRaw: p1Raw,
            measRaw: p2Raw,
            unit: unit,
          );
        case 2:
          return _solveCompoundAreaError(
            isRectangle: subOption == 1,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
            unit: unit.isEmpty ? 'cm' : unit,
          );
        case 3:
          return _solveReversePercentageError(
            subOption: subOption,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            unit: unit,
          );
        case 4:
          return _solveFormulaDecisionGuide();
        default:
          return PercentageErrorResult.error(
            toolMode: toolMode,
            message: 'Unknown Percentage Error tool mode.',
          );
      }
    } catch (e) {
      return PercentageErrorResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0 (SUB 0): ROUNDED MEASUREMENT ERROR (FIG. 4.1, EX. 7, EX. 4b Q1–3)
  // ===========================================================================

  static PercentageErrorResult _solveRoundedMeasurementError({
    required String measRaw,
    required String unitStepRaw,
    required String unit,
  }) {
    final _Frac mFrac = _parseExactFrac(measRaw, 'Measured Value');
    final _Frac uFrac = _parseExactFrac(unitStepRaw, 'Rounding Unit / Precision Step (u)');

    if (mFrac.num <= 0) {
      throw const FormatException(
        'The measured value must be strictly greater than 0.',
      );
    }
    if (uFrac.num <= 0) {
      throw const FormatException(
        'The rounding unit u must be strictly greater than 0 (e.g. 1 for nearest unit, 0.1 for 1 d.p., 10 for nearest 10).',
      );
    }

    final _Frac halfU = uFrac / const _Frac(2, 1);
    final _Frac lowerF = mFrac - halfU;
    final _Frac upperF = mFrac + halfU;

    // Percentage error = ± (halfU / mFrac) * 100%
    final _Frac pctFrac = (halfU / mFrac) * const _Frac(100, 1);
    final double pctDec = pctFrac.asDouble;
    final String pctDec2 = fmtDouble(pctDec, decimals: 2);
    final String pctDec4 = fmtDouble(pctDec, decimals: 4);

    final String mStr = formatReadableNum(mFrac.asDouble, maxDecimals: 6);
    final String uStr = formatReadableNum(uFrac.asDouble, maxDecimals: 6);
    final String errStr = formatReadableNum(halfU.asDouble, maxDecimals: 6);
    final String lowStr = formatReadableNum(lowerF.asDouble, maxDecimals: 6);
    final String highStr = formatReadableNum(upperF.asDouble, maxDecimals: 6);

    final String mUnitPlain = _withUnitPlain(mStr, unit);
    final String errUnitPlain = _withUnitPlain(errStr, unit);
    final String lowUnitPlain = _withUnitPlain(lowStr, unit);
    final String highUnitPlain = _withUnitPlain(highStr, unit);

    final String mUnitTex = _withUnitLaTeX(mStr, unit);
    final String errUnitTex = _withUnitLaTeX(errStr, unit);
    final String lowUnitTex = _withUnitLaTeX(lowStr, unit);
    final String highUnitTex = _withUnitLaTeX(highStr, unit);

    // Clear decimal step display: (errStr * 100) / mStr
    final double errTimes100 = halfU.asDouble * 100.0;
    final String errTimes100Str = fmtDouble(errTimes100, decimals: 4);

    final List<String> given = [
      'Measured value = $mUnitPlain',
      'Degree of precision (smallest unit rounded to), u = ${_withUnitPlain(uStr, unit)}',
      'True value is unknown → Use Percentage Error = (Error ÷ Measurement) × 100%',
    ];

    final List<PercentageErrorStep> steps = [
      PercentageErrorStep(
        stepNumber: 1,
        ruleUsed: 'Range of Actual Measurement (Fig. 4.1) & Maximum Error = ±(u ÷ 2)',
        title: 'Step 1: Find Range **$lowUnitPlain to $highUnitPlain** and Error = **±$errUnitPlain**!',
        description:
        '• Because the measurement **$mUnitPlain** is rounded to the nearest **${_withUnitPlain(uStr, unit)}**, the maximum possible error is half of **$uStr**: **\$\\pm\\frac{$uStr}{2} = \\pm $errUnitTex\$**.\n'
            '• Subtracting and adding **$errUnitPlain** gives the range of actual values (matching **Fig. 4.1** on page 44):',
        mathLinesLaTeX: [
          '\\text{Maximum Error} = \\pm\\frac{u}{2} = \\pm\\frac{$uStr}{2} = \\mathbf{\\pm $errUnitTex}',
          '\\text{Lower Bound} = $mStr - $errStr = \\mathbf{$lowUnitTex}',
          '\\text{Upper Bound} = $mStr + $errStr = \\mathbf{$highUnitTex}',
          '\\text{Range of actual value: } $lowUnitTex \\text{ to } $highUnitTex',
        ],
        isRuleRecall: true,
      ),
      PercentageErrorStep(
        stepNumber: 2,
        ruleUsed: 'Formula: Percentage Error = (Error ÷ Measurement) × 100%',
        title: 'Step 2: Substitute Into **\$\\pm\\frac{$errStr}{$mStr} \\times 100\\%\$** and Multiply Numerator by 100!',
        description:
        '• When the true value is NOT known, divide the error (**\$\\pm $errStr\$**) by the **measurement** (**$mStr**) and multiply by **100%**:',
        mathLinesLaTeX: [
          '\\text{Percentage Error} = \\frac{\\text{error}}{\\text{measurement}} \\times 100\\%',
          '\\text{Percentage Error} = \\pm\\frac{$errUnitTex}{$mUnitTex} \\times 100\\%',
          '\\text{Multiply numerator by } 100: \\quad \\pm\\frac{$errStr \\times 100}{$mStr}\\% = \\pm\\frac{$errTimes100Str}{$mStr}\\%',
        ],
      ),
      PercentageErrorStep(
        stepNumber: 3,
        ruleUsed: 'Simplify to Exact Mixed Fraction & Decimal Form (2 d.p.)',
        title: 'Step 3: Final Percentage Error = **\$\\pm ${pctFrac.mixedOrImproperLaTeX}\\%\$** (**\$\\approx \\pm $pctDec2\\%\$**) ✓!',
        description:
        '• Simplify the fraction to its lowest terms (and mixed-number form where applicable) and evaluate as a decimal:',
        mathLinesLaTeX: [
          '\\text{Exact Fraction Form: } \\mathbf{\\pm ${pctFrac.fullDisplayLaTeX}\\%}',
          if (!pctFrac.isExactDecimal2dp)
            '\\text{Decimal Form: } \\pm $pctDec4\\% \\approx \\mathbf{\\pm $pctDec2\\%} \\; (\\text{to 2 d.p.})'
          else
            '\\text{Decimal Form: } \\mathbf{\\pm $pctDec2\\%}',
        ],
      ),
    ];

    final String summaryPctTex = pctFrac.isExactDecimal2dp
        ? '\\pm ${pctFrac.fullDisplayLaTeX}\\% \\; (\\pm $pctDec2\\%)'
        : '\\pm ${pctFrac.mixedOrImproperLaTeX}\\% \\; (\\approx \\pm $pctDec2\\%)';

    final String hTex =
        '\\textbf{Measurement Percentage Error: } $mUnitTex \\; (u = $uStr) \\implies \\mathbf{$summaryPctTex}';

    return PercentageErrorResult(
      toolMode: 0,
      ruleRecallTitle: 'Unknown True Value → Divide Error (±u/2) by the Measurement!',
      ruleRecallBody:
      'When only a rounded measurement is given (like **2.8 m to 2 s.f.** or **400 m to nearest m**), the error is **\$\\pm\\frac{u}{2}\$** and **\$\\text{Percentage Error} = \\pm\\frac{\\text{error}}{\\text{measurement}} \\times 100\\%\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Actual Value Range': '$lowUnitTex \\text{ to } $highUnitTex',
        'Absolute Error': '\\pm $errUnitTex',
        'Percentage Error (Exact)': '\\mathbf{\\pm ${pctFrac.mixedOrImproperLaTeX}\\%}',
        'Percentage Error (Decimal)': '\\mathbf{\\pm $pctDec2\\%}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\text{Range: } $lowUnitTex \\text{ to } $highUnitTex, \\qquad \\text{Percentage Error} = \\mathbf{$summaryPctTex}',
      ]),
      steps: steps,
      canvasData: PercentageErrorCanvasData(
        totalSteps: steps.length,
        visualKind: PercentageErrorVisualKind.fig41IntervalRulerBoard,
        lowerBoundLabel: lowUnitPlain,
        measurementLabel: mUnitPlain,
        upperBoundLabel: highUnitPlain,
        absErrorLabel: '± $errUnitPlain',
        pctErrorBadge:
        'Percentage Error = ± ${pctFrac.plainMixedOrImproper}%  (± $pctDec2%)',
        unitLabel: unit,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Range: } $lowUnitTex \\text{ to } $highUnitTex \\quad | \\quad \\text{Error} = \\pm $errUnitTex',
        card1Title: 'Range of Value',
        card1LaTeX: '$lowUnitTex \\text{ to } $highUnitTex',
        card2Title: 'Error (±u/2)',
        card2LaTeX: '\\pm $errUnitTex',
        card3Title: 'Percentage Error',
        card3LaTeX: '\\mathbf{\\pm $pctDec2\\%}',
        bottomSummaryLaTeX:
        '\\text{Percentage Error} = \\pm\\frac{$errStr}{$mStr} \\times 100\\% = \\mathbf{$summaryPctTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 0 (SUB 1): MULTI-PRECISION COMPARISON (EXAMPLE 8a, 8b, 8c!)
  // ===========================================================================

  static PercentageErrorResult _solveMultiPrecisionComparison({
    required String measRaw,
    required String unitsListRaw,
    required String unit,
  }) {
    final _Frac mFrac = _parseExactFrac(measRaw, 'Measured Value');
    if (mFrac.num <= 0) {
      throw const FormatException('Measured value must be greater than 0.');
    }

    final List<String> uTokens = unitsListRaw
        .split(RegExp(r'[,;\n]+'))
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (uTokens.length < 2 || uTokens.length > 4) {
      throw const FormatException(
        'Please enter 2 to 4 rounding units separated by commas (e.g. 1, 10, 100 for Example 8).',
      );
    }

    final String mStr = formatReadableNum(mFrac.asDouble, maxDecimals: 6);
    final String mUnitPlain = _withUnitPlain(mStr, unit);
    final String mUnitTex = _withUnitLaTeX(mStr, unit);

    final List<String> given = [
      'Same measurement = $mUnitPlain',
      'Compare percentage errors across ${uTokens.length} rounding units: ${uTokens.join(', ')}${unit.isEmpty ? "" : " $unit"}',
    ];

    final List<PercentageErrorStep> steps = [];
    final Map<String, String> answers = {};
    final List<String> summaryBits = [];

    for (int i = 0; i < uTokens.length; i++) {
      final _Frac uFrac = _parseExactFrac(uTokens[i], 'Rounding Unit ${i + 1}');
      if (uFrac.num <= 0) {
        throw const FormatException('Every rounding unit must be greater than 0.');
      }
      final _Frac halfU = uFrac / const _Frac(2, 1);
      final _Frac lowF = mFrac - halfU;
      final _Frac highF = mFrac + halfU;
      final _Frac pctF = (halfU / mFrac) * const _Frac(100, 1);

      final String uStr = formatReadableNum(uFrac.asDouble, maxDecimals: 6);
      final String errStr = formatReadableNum(halfU.asDouble, maxDecimals: 6);
      final String lowStr = formatReadableNum(lowF.asDouble, maxDecimals: 6);
      final String highStr = formatReadableNum(highF.asDouble, maxDecimals: 6);
      final String pctDec = fmtDouble(pctF.asDouble, decimals: 3);
      final String letter = String.fromCharCode(97 + i); // a, b, c...

      steps.add(PercentageErrorStep(
        stepNumber: i + 1,
        ruleUsed: 'Case ($letter): Rounded to Nearest ${_withUnitPlain(uStr, unit)} (Error = ±$errStr)',
        title: 'Step ${i + 1} ($letter): Nearest **${_withUnitPlain(uStr, unit)}** → **\$\\pm ${pctF.mixedOrImproperLaTeX}\\%\$** (**\$\\pm $pctDec\\%\$**)!',
        description:
        '• Range of actual measurement: **${_withUnitPlain(lowStr, unit)}** to **${_withUnitPlain(highStr, unit)}** (Error = **±${_withUnitPlain(errStr, unit)}**):',
        mathLinesLaTeX: [
          '\\text{Range: } ${_withUnitLaTeX(lowStr, unit)} \\text{ to } ${_withUnitLaTeX(highStr, unit)}, \\quad \\text{Error} = \\pm ${_withUnitLaTeX(errStr, unit)}',
          '\\text{Percentage Error} = \\pm\\frac{$errStr}{$mStr} \\times 100\\% = \\mathbf{\\pm ${pctF.mixedOrImproperLaTeX}\\%} \\; (\\pm $pctDec\\%)',
        ],
        isRuleRecall: i == 0,
      ));

      answers['($letter) Nearest ${_withUnitPlain(uStr, unit)}'] =
      '\\mathbf{\\pm ${pctF.mixedOrImproperLaTeX}\\%} \\; (\\pm $pctDec\\%)';
      summaryBits.add('($letter) \\pm ${pctF.mixedOrImproperLaTeX}\\%');
    }

    final String hTex =
        '\\textbf{Precision Comparison: } $mUnitTex \\implies ${summaryBits.join(", \\; ")}';

    return PercentageErrorResult(
      toolMode: 0,
      ruleRecallTitle: 'Key Principle (Page 44): Smaller Measuring Unit = Smaller Percentage Error!',
      ruleRecallBody:
      'Notice how in Example 8 (**400 m**), measuring to the nearest **1 m** gives **±0.125%**, nearest **10 m** gives **±1¼%**, and 1 s.f. (**100 m**) gives **±12½%** — finer precision drastically cuts percentage error!',
      givenSummaryItems: given,
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; ${summaryBits.join(", \\quad ")}',
      ]),
      steps: steps,
      canvasData: PercentageErrorCanvasData(
        totalSteps: steps.length,
        visualKind: PercentageErrorVisualKind.fig41IntervalRulerBoard,
        lowerBoundLabel: 'Finest Unit (${uTokens.first})',
        measurementLabel: mUnitPlain,
        upperBoundLabel: 'Coarsest Unit (${uTokens.last})',
        absErrorLabel: 'Smaller u → Smaller % Error',
        pctErrorBadge: 'Finer precision reduces percentage error!',
        unitLabel: unit,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: [steps.length],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Smaller rounding unit } u \\implies \\text{Smaller maximum error } \\pm\\frac{u}{2} \\implies \\text{Higher accuracy!}',
        card1Title: 'Measurement',
        card1LaTeX: mUnitTex,
        card2Title: 'Precisions Tested',
        card2LaTeX: '${uTokens.length}\\text{ Levels}',
        card3Title: 'Key Rule',
        card3LaTeX: '\\text{Smaller } u \\to \\text{More Accurate}',
        bottomSummaryLaTeX: summaryBits.join(' \\quad | \\quad '),
      ),
    );
  }

  // ===========================================================================
  // MODE 1: KNOWN TRUE VALUE VS. MEASURED VALUE (EXAMPLE 9 & EX. 4b Q4–Q7)
  // ===========================================================================

  static PercentageErrorResult _solveTrueVsMeasuredError({
    required String trueRaw,
    required String measRaw,
    required String unit,
  }) {
    final _Frac tFrac = _parseExactFrac(trueRaw, 'True / Actual Value');
    final _Frac mFrac = _parseExactFrac(measRaw, 'Measured / Estimated Value');

    if (tFrac.num <= 0) {
      throw const FormatException(
        'The true / actual value must be strictly greater than 0.',
      );
    }
    if (mFrac.num < 0) {
      throw const FormatException(
        'The measured value cannot be negative.',
      );
    }

    // Signed error = Measured - True (matches Example 9: 1.8 - 1.75 = +0.05 m, Example 10: 4.9 - 5 = -0.1 cm)
    final _Frac errFrac = mFrac - tFrac;
    final _Frac absErrFrac = errFrac.abs();
    final bool isOver = errFrac.num >= 0;
    final String signPrefix = errFrac.num == 0 ? '' : (isOver ? '+' : '-');

    // Percentage error = (error / true value) * 100%
    final _Frac pctSignedFrac = (errFrac / tFrac) * const _Frac(100, 1);
    final _Frac pctAbsFrac = pctSignedFrac.abs();

    final String tStr = formatReadableNum(tFrac.asDouble, maxDecimals: 6);
    final String mStr = formatReadableNum(mFrac.asDouble, maxDecimals: 6);
    final String absErrStr = formatReadableNum(absErrFrac.asDouble, maxDecimals: 6);
    final String signedErrStr = errFrac.num == 0
        ? '0'
        : '$signPrefix$absErrStr';

    final String tUnitPlain = _withUnitPlain(tStr, unit);
    final String mUnitPlain = _withUnitPlain(mStr, unit);
    final String signedErrUnitPlain = _withUnitPlain(signedErrStr, unit);

    final String tUnitTex = _withUnitLaTeX(tStr, unit);
    final String mUnitTex = _withUnitLaTeX(mStr, unit);
    final String signedErrUnitTex = _withUnitLaTeX(signedErrStr, unit);

    // Clear decimal-fraction step just like Example 9:
    // +(0.05 / 1.75) × 100% = +(5 / 1.75)% = +(20 / 7)% = +2 6/7%
    final double errTimes100 = absErrFrac.asDouble * 100.0;
    final String errTimes100Str = fmtDouble(errTimes100, decimals: 4);
    final double pctDec = pctAbsFrac.asDouble;
    final String pctDec2 = fmtDouble(pctDec, decimals: 2);

    final List<String> given = [
      'True / Actual value = $tUnitPlain',
      'Measured / Estimated value = $mUnitPlain',
      'True value is KNOWN → Use Percentage Error = (Error ÷ True Value) × 100%',
    ];

    final List<PercentageErrorStep> steps = [
      PercentageErrorStep(
        stepNumber: 1,
        ruleUsed: 'Error in Measurement = Measured Value − True Value',
        title: 'Step 1: Subtract True Value from Measured Value → Error = **$signedErrUnitPlain**!',
        description:
        '• Subtract the **true value** (**$tUnitPlain**) from the **measured value** (**$mUnitPlain**):\n'
            '  – A **+** sign means an overestimate (measured > true); a **−** sign means an underestimate (measured < true).',
        mathLinesLaTeX: [
          '\\text{Error} = \\text{Measured Value} - \\text{True Value}',
          '\\text{Error} = $mStr - $tStr = \\mathbf{$signedErrUnitTex}',
        ],
        isRuleRecall: true,
      ),
      PercentageErrorStep(
        stepNumber: 2,
        ruleUsed: 'Formula: Percentage Error = (Error ÷ True Value) × 100%',
        title: 'Step 2: Divide Error (**$signedErrStr**) by **True Value** (**$tStr**) and Multiply by 100%!',
        description:
        '• **Critical Rule (Summary #5, p. 47):** When the true value is known, ALWAYS divide by the **TRUE VALUE** (**$tUnitPlain**), NOT the measured value!',
        mathLinesLaTeX: [
          '\\text{Percentage Error} = \\frac{\\text{error}}{\\text{true value}} \\times 100\\%',
          '\\text{Percentage Error} = $signPrefix\\frac{$absErrStr}{$tStr} \\times 100\\% = $signPrefix\\frac{$errTimes100Str}{$tStr}\\%',
        ],
      ),
      PercentageErrorStep(
        stepNumber: 3,
        ruleUsed: 'Simplify Fraction to Lowest Terms & Mixed Number (Example 9 Style)',
        title: 'Step 3: Percentage Error = **$signPrefix${pctAbsFrac.plainMixedOrImproper}%** (**$signPrefix$pctDec2%**) ✓!',
        description:
        '• Clear any decimal in the denominator by multiplying numerator and denominator by the same power of 10, reduce by the HCF, and convert improper fractions to mixed numbers.\n'
            '• *(Textbook Note, p. 45: In exams, omitting the ± sign and writing **${pctAbsFrac.plainMixedOrImproper}%** is also accepted.)*',
        mathLinesLaTeX: [
          '\\text{Exact Signed Form: } \\mathbf{$signPrefix${pctAbsFrac.fullDisplayLaTeX}\\%}',
          if (!pctAbsFrac.isExactDecimal2dp)
            '\\text{Decimal Form (2 d.p.): } \\mathbf{$signPrefix$pctDec2\\%}',
          '\\text{Unsigned Magnitude: } \\mathbf{${pctAbsFrac.mixedOrImproperLaTeX}\\%} \\; (\\text{also accepted in exams})',
        ],
      ),
    ];

    final String summaryPctTex = pctAbsFrac.isExactDecimal2dp
        ? '$signPrefix${pctAbsFrac.fullDisplayLaTeX}\\%'
        : '$signPrefix${pctAbsFrac.mixedOrImproperLaTeX}\\% \\; (\\approx $signPrefix$pctDec2\\%)';

    final String hTex =
        '\\textbf{Percentage Error: } \\text{True} = $tUnitTex, \\; \\text{Meas.} = $mUnitTex \\implies \\mathbf{$summaryPctTex}';

    return PercentageErrorResult(
      toolMode: 1,
      ruleRecallTitle: 'True Value Is Known → ALWAYS Divide by the TRUE VALUE!',
      ruleRecallBody:
      'When comparing a measurement (**$mUnitPlain**) against a known true value (**$tUnitPlain**), **\$\\text{Percentage Error} = \\frac{\\text{Measured} - \\text{True}}{\\text{True}} \\times 100\\%\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Error in Measurement': '\\mathbf{$signedErrUnitTex}',
        'Percentage Error (Exact)': '\\mathbf{$signPrefix${pctAbsFrac.mixedOrImproperLaTeX}\\%}',
        'Decimal Form (2 d.p.)': '\\mathbf{$signPrefix$pctDec2\\%}',
        'Unsigned Form': '${pctAbsFrac.mixedOrImproperLaTeX}\\%',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\text{Percentage Error} = \\mathbf{$summaryPctTex} \\quad (\\text{or } ${pctAbsFrac.mixedOrImproperLaTeX}\\%)',
      ]),
      steps: steps,
      canvasData: PercentageErrorCanvasData(
        totalSteps: steps.length,
        visualKind: PercentageErrorVisualKind.trueVsMeasuredGaugeBoard,
        trueNumeric: tFrac.asDouble,
        measuredNumeric: mFrac.asDouble,
        trueValueLabel: 'True Value: $tUnitPlain',
        measuredValueLabel: 'Measured: $mUnitPlain',
        signedErrorLabel: 'Error = $signedErrUnitPlain',
        pctExactAndDecLabel:
        '$signPrefix${pctAbsFrac.plainMixedOrImproper}%  (≈ $signPrefix$pctDec2%)',
        isOverestimate: isOver,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Error} = $mStr - $tStr = $signedErrUnitTex \\implies \\frac{$signedErrStr}{$tStr} \\times 100\\% = \\mathbf{$summaryPctTex}',
        card1Title: 'True Value',
        card1LaTeX: tUnitTex,
        card2Title: 'Error',
        card2LaTeX: '\\mathbf{$signedErrUnitTex}',
        card3Title: 'Percentage Error',
        card3LaTeX: '\\mathbf{$signPrefix${pctAbsFrac.mixedOrImproperLaTeX}\\%}',
        bottomSummaryLaTeX:
        '\\therefore \\; \\text{Percentage Error} = \\mathbf{$summaryPctTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: COMPOUND AREA PERCENTAGE ERROR (EXAMPLE 10 & EX. 4b Q10)
  // ===========================================================================

  static PercentageErrorResult _solveCompoundAreaError({
    required bool isRectangle,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
    required String unit,
  }) {
    final _Frac tL = _parseExactFrac(
      p1Raw,
      isRectangle ? 'True Length' : 'True Side of Square',
    );
    final _Frac mL = _parseExactFrac(
      p2Raw,
      isRectangle ? 'Measured Length' : 'Measured Side of Square',
    );
    final _Frac tW = isRectangle
        ? _parseExactFrac(p3Raw, 'True Width')
        : tL;
    final _Frac mW = isRectangle
        ? _parseExactFrac(p4Raw, 'Measured Width')
        : mL;

    if (tL.num <= 0 || tW.num <= 0 || mL.num <= 0 || mW.num <= 0) {
      throw const FormatException('All true and measured dimensions must be greater than 0.');
    }

    // Part (a): Percentage error in length of side
    final _Frac sideErr = mL - tL;
    final _Frac sidePctSigned = (sideErr / tL) * const _Frac(100, 1);
    final String sideSign =
    sideErr.num == 0 ? '' : (sideErr.num > 0 ? '+' : '-');
    final _Frac sidePctAbs = sidePctSigned.abs();

    // Part (b): Percentage error in area
    final _Frac actualArea = tL * tW;
    final _Frac calcArea = mL * mW;
    final _Frac areaErr = calcArea - actualArea;
    final _Frac areaPctSigned = (areaErr / actualArea) * const _Frac(100, 1);
    final String areaSign =
    areaErr.num == 0 ? '' : (areaErr.num > 0 ? '+' : '-');
    final _Frac areaPctAbs = areaPctSigned.abs();

    final String tLStr = fmtDouble(tL.asDouble, decimals: 4);
    final String mLStr = fmtDouble(mL.asDouble, decimals: 4);
    final String tWStr = fmtDouble(tW.asDouble, decimals: 4);
    final String mWStr = fmtDouble(mW.asDouble, decimals: 4);

    final String sideErrStr =
        '${sideErr.num == 0 ? "" : (sideErr.num > 0 ? "+" : "-")}${fmtDouble(sideErr.abs().asDouble, decimals: 4)}';
    final String actAreaStr = fmtDouble(actualArea.asDouble, decimals: 4);
    final String calcAreaStr = fmtDouble(calcArea.asDouble, decimals: 4);
    final String areaErrStr =
        '${areaErr.num == 0 ? "" : (areaErr.num > 0 ? "+" : "-")}${fmtDouble(areaErr.abs().asDouble, decimals: 4)}';

    final String sidePctDec = fmtDouble(sidePctAbs.asDouble, decimals: 2);
    final String areaPctDec = fmtDouble(areaPctAbs.asDouble, decimals: 2);

    final List<String> given = isRectangle
        ? [
      'True rectangle: $tLStr $unit by $tWStr $unit',
      'Measured rectangle: $mLStr $unit by $mWStr $unit',
    ]
        : [
      'True square: $tLStr $unit by $tLStr $unit',
      'Student measures side as: $mLStr $unit',
    ];

    final List<PercentageErrorStep> steps = [
      PercentageErrorStep(
        stepNumber: 1,
        ruleUsed: 'Part (a): Percentage Error in Length = (Error in Side ÷ True Side) × 100%',
        title: 'Step 1 (Part a): Side Error = **$sideErrStr $unit** → Percentage Error = **$sideSign$sidePctDec%**!',
        description:
        '• Subtract the true side (**$tLStr $unit**) from the measured side (**$mLStr $unit**), then divide by the true side and multiply by **100%**:',
        mathLinesLaTeX: [
          '\\text{Error in side} = $mLStr - $tLStr = \\mathbf{$sideErrStr\\text{ $unit}}',
          '\\text{Percentage error in side} = \\frac{$sideErrStr}{$tLStr} \\times 100\\% = \\mathbf{$sideSign${sidePctAbs.mixedOrImproperLaTeX}\\%} \\; ($sideSign$sidePctDec\\%)',
        ],
        isRuleRecall: true,
      ),
      PercentageErrorStep(
        stepNumber: 2,
        ruleUsed: 'Part (b) — Compute Actual Area vs. Calculated Area Separately',
        title: 'Step 2 (Part b): Actual Area = **$actAreaStr $unit²**, Calculated Area = **$calcAreaStr $unit²**!',
        description:
        '• Compute the true area and the student’s calculated area separately before subtracting:',
        mathLinesLaTeX: [
          '\\text{Actual area} = $tLStr \\times $tWStr = \\mathbf{$actAreaStr\\text{ $unit}^2}',
          '\\text{Calculated area} = $mLStr \\times $mWStr = \\mathbf{$calcAreaStr\\text{ $unit}^2}',
          '\\text{Error in area} = $calcAreaStr - $actAreaStr = \\mathbf{$areaErrStr\\text{ $unit}^2}',
        ],
      ),
      PercentageErrorStep(
        stepNumber: 3,
        ruleUsed: 'Part (b) — Percentage Error in Area = (Error in Area ÷ Actual Area) × 100%',
        title: 'Step 3 (Part b): Area Percentage Error = **$areaSign$areaPctDec%** ✓!',
        description:
        '• Divide the error in area (**$areaErrStr $unit²**) by the **actual area** (**$actAreaStr $unit²**) and multiply by **100%**:\n'
            '• Notice that for small errors, the area percentage error is approximately **twice** the side percentage error (**$sideSign$sidePctDec% × 2 ≈ $areaSign$areaPctDec%**)!',
        mathLinesLaTeX: [
          '\\text{Percentage error in area} = \\frac{$areaErrStr}{$actAreaStr} \\times 100\\% = \\mathbf{$areaSign${areaPctAbs.mixedOrImproperLaTeX}\\%} \\; (\\mathbf{$areaSign$areaPctDec\\%})',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Compound Area Error: } \\text{(a) Side Error} = \\mathbf{$sideSign$sidePctDec\\%}, \\quad \\text{(b) Area Error} = \\mathbf{$areaSign$areaPctDec\\%}';

    return PercentageErrorResult(
      toolMode: 2,
      ruleRecallTitle: 'Worked Example 10 Rule: Area Error Is Roughly TWICE the Side Error!',
      ruleRecallBody:
      'Never assume a **2%** error in length causes only a **2%** error in area — squaring multiplies the error so a **−2%** side error causes a **−3.96%** error in area!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        '(a) Side % Error': '\\mathbf{$sideSign$sidePctDec\\%} \\; (\\text{or } $sidePctDec\\%)',
        'Actual Area': '$actAreaStr\\text{ $unit}^2',
        'Calculated Area': '$calcAreaStr\\text{ $unit}^2',
        '(b) Area % Error': '\\mathbf{$areaSign$areaPctDec\\%} \\; (\\text{or } $areaPctDec\\%)',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\text{(a) Side \\% Error} = \\mathbf{$sideSign$sidePctDec\\%}, \\qquad \\text{(b) Area \\% Error} = \\mathbf{$areaSign$areaPctDec\\%}',
      ]),
      steps: steps,
      canvasData: PercentageErrorCanvasData(
        totalSteps: steps.length,
        visualKind: PercentageErrorVisualKind.compoundAreaErrorBoard,
        trueSide1: tL.asDouble,
        trueSide2: tW.asDouble,
        measSide1: mL.asDouble,
        measSide2: mW.asDouble,
        unitLabel: unit,
        trueAreaLabel: 'Actual Area = $actAreaStr $unit²',
        measAreaLabel: 'Calculated Area = $calcAreaStr $unit²',
        sidePctErrorLabel: '(a) Side % Error = $sideSign$sidePctDec%',
        areaPctErrorLabel: '(b) Area % Error = $areaSign$areaPctDec%',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Error in Area} = $calcAreaStr - $actAreaStr = $areaErrStr\\text{ $unit}^2 \\implies \\mathbf{$areaSign$areaPctDec\\%}',
        card1Title: '(a) Side % Error',
        card1LaTeX: '\\mathbf{$sideSign$sidePctDec\\%}',
        card2Title: 'Area Error',
        card2LaTeX: '$areaErrStr\\text{ $unit}^2',
        card3Title: '(b) Area % Error',
        card3LaTeX: '\\mathbf{$areaSign$areaPctDec\\%}',
        bottomSummaryLaTeX:
        '\\text{(a) Side Error} = \\mathbf{$sideSign$sidePctDec\\%} \\quad | \\quad \\text{(b) Area Error} = \\mathbf{$areaSign$areaPctDec\\%}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: REVERSE PERCENTAGE ERROR SOLVER (EXERCISE 4b Q8 & Q9)
  // ===========================================================================

  static PercentageErrorResult _solveReversePercentageError({
    required int subOption, // 0 = Q8 (Given True Value & % Error -> Two Possible Measurements), 1 = Q9 (Given Measured & Signed % Error -> True Value)
    required String p1Raw,
    required String p2Raw,
    required String unit,
  }) {
    if (subOption == 0) {
      // Exercise 4b Q8: Stick is 20 cm long, 5% error -> find two possible measurements (21 cm or 19 cm)
      final _Frac tFrac = _parseExactFrac(p1Raw, 'True Value');
      final _Frac pctFrac = _parseExactFrac(p2Raw, 'Percentage Error (%)').abs();
      if (tFrac.num <= 0 || pctFrac.num <= 0) {
        throw const FormatException(
          'Both the true value and percentage error must be greater than 0.',
        );
      }

      final _Frac absErr = (pctFrac / const _Frac(100, 1)) * tFrac;
      final _Frac highMeas = tFrac + absErr;
      final _Frac lowMeas = tFrac - absErr;

      final String tStr = formatReadableNum(tFrac.asDouble, maxDecimals: 4);
      final String pctStr = formatReadableNum(pctFrac.asDouble, maxDecimals: 4);
      final String errStr = formatReadableNum(absErr.asDouble, maxDecimals: 4);
      final String highStr = formatReadableNum(highMeas.asDouble, maxDecimals: 4);
      final String lowStr = formatReadableNum(lowMeas.asDouble, maxDecimals: 4);

      final List<String> given = [
        'True length / value = ${_withUnitPlain(tStr, unit)}',
        'Percentage error in measurement = ±$pctStr%',
      ];

      final List<PercentageErrorStep> steps = [
        PercentageErrorStep(
          stepNumber: 1,
          ruleUsed: 'Convert Percentage Error Into Actual Error: Error = ±(% ÷ 100) × True Value',
          title: 'Step 1: Compute **$pctStr%** of **$tStr** → Error = **±${_withUnitPlain(errStr, unit)}**!',
          description:
          '• Multiply **$pctStr%** (**\$\\frac{$pctStr}{100}\$**) by the true value (**$tStr**) to find how many units above or below the true value the measurement can be:',
          mathLinesLaTeX: [
            '\\text{Error} = \\pm\\frac{$pctStr}{100} \\times $tStr = \\mathbf{\\pm ${_withUnitLaTeX(errStr, unit)}}',
          ],
          isRuleRecall: true,
        ),
        PercentageErrorStep(
          stepNumber: 2,
          ruleUsed: 'Add and Subtract the Error to Find Both Possible Measurements',
          title: 'Step 2: Two Possible Measurements = **${_withUnitPlain(highStr, unit)}** or **${_withUnitPlain(lowStr, unit)}** ✓!',
          description:
          '• An error of **±$pctStr%** means the student could have overestimated by **+$errStr** OR underestimated by **−$errStr**:',
          mathLinesLaTeX: [
            '\\text{Option 1 (Overestimate): } $tStr + $errStr = \\mathbf{${_withUnitLaTeX(highStr, unit)}}',
            '\\text{Option 2 (Underestimate): } $tStr - $errStr = \\mathbf{${_withUnitLaTeX(lowStr, unit)}}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Two Possible Measurements: } ${_withUnitLaTeX(tStr, unit)} \\pm $pctStr\\% \\implies \\mathbf{${_withUnitLaTeX(highStr, unit)} \\text{ or } ${_withUnitLaTeX(lowStr, unit)}}';

      return PercentageErrorResult(
        toolMode: 3,
        ruleRecallTitle: 'Unsigned % Error (±p%) Gives TWO Possible Measurements: True + Error and True − Error!',
        ruleRecallBody:
        'First compute **\$\\text{Error} = \\frac{p}{100} \\times \\text{True Value}\$**, then add it to get the overestimate and subtract it to get the underestimate!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Actual Error': '\\pm ${_withUnitLaTeX(errStr, unit)}',
          'Overestimate (+$pctStr%)': '\\mathbf{${_withUnitLaTeX(highStr, unit)}}',
          'Underestimate (−$pctStr%)': '\\mathbf{${_withUnitLaTeX(lowStr, unit)}}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; \\text{Two possible measurements: } \\mathbf{${_withUnitLaTeX(highStr, unit)}} \\text{ or } \\mathbf{${_withUnitLaTeX(lowStr, unit)}}',
        ]),
        steps: steps,
        canvasData: PercentageErrorCanvasData(
          totalSteps: steps.length,
          visualKind: PercentageErrorVisualKind.fig41IntervalRulerBoard,
          lowerBoundLabel: _withUnitPlain(lowStr, unit),
          measurementLabel: 'True: ${_withUnitPlain(tStr, unit)}',
          upperBoundLabel: _withUnitPlain(highStr, unit),
          absErrorLabel: '± ${_withUnitPlain(errStr, unit)} (±$pctStr%)',
          pctErrorBadge:
          'Possible Measurements: ${_withUnitPlain(lowStr, unit)} or ${_withUnitPlain(highStr, unit)}',
          unitLabel: unit,
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '${_withUnitLaTeX(tStr, unit)} \\pm ${_withUnitLaTeX(errStr, unit)} \\implies ${_withUnitLaTeX(lowStr, unit)} \\text{ or } ${_withUnitLaTeX(highStr, unit)}',
          card1Title: 'Error (±)',
          card1LaTeX: '\\pm ${_withUnitLaTeX(errStr, unit)}',
          card2Title: 'Overestimate',
          card2LaTeX: '\\mathbf{${_withUnitLaTeX(highStr, unit)}}',
          card3Title: 'Underestimate',
          card3LaTeX: '\\mathbf{${_withUnitLaTeX(lowStr, unit)}}',
          bottomSummaryLaTeX:
          '\\therefore \\; \\mathbf{${_withUnitLaTeX(highStr, unit)}} \\quad \\text{or} \\quad \\mathbf{${_withUnitLaTeX(lowStr, unit)}}',
        ),
      );
    }

    // subOption == 1: Exercise 4b Q9 (Surveyor measures road as 69.3 km with -1% error -> True = 70 km)
    final _Frac mFrac = _parseExactFrac(p1Raw, 'Measured Value');
    final _Frac pctSigned = _parseExactFrac(p2Raw, 'Signed Percentage Error (%)');
    if (mFrac.num <= 0) {
      throw const FormatException('Measured value must be greater than 0.');
    }

    // Measured = True * (1 + pctSigned / 100)
    final _Frac factor = const _Frac(1, 1) + (pctSigned / const _Frac(100, 1));
    if (factor.num <= 0) {
      throw const FormatException(
        'Percentage error cannot be −100% or lower.',
      );
    }

    final _Frac trueFrac = mFrac / factor;
    final _Frac errFrac = mFrac - trueFrac;

    final String mStr = formatReadableNum(mFrac.asDouble, maxDecimals: 4);
    final String pctStr = fmtDouble(pctSigned.asDouble, decimals: 2);
    final String factorPctStr = fmtDouble(factor.asDouble * 100.0, decimals: 2);
    final String factorDecStr = fmtDouble(factor.asDouble, decimals: 4);
    final String trueStr = formatReadableNum(trueFrac.asDouble, maxDecimals: 4);
    final String errStr =
        '${errFrac.num >= 0 ? "+" : "-"}${formatReadableNum(errFrac.abs().asDouble, maxDecimals: 4)}';

    final List<String> given = [
      'Measured length / value = ${_withUnitPlain(mStr, unit)}',
      'Signed percentage error = $pctStr%',
      'Goal: Recover the unknown True Value T',
    ];

    final List<PercentageErrorStep> steps = [
      PercentageErrorStep(
        stepNumber: 1,
        ruleUsed: 'Avoid the #1 Trap: Percentage Error Is Based on TRUE Value T, Not Measured Value!',
        title: 'Step 1: Set Up **(100% ${pctSigned.num >= 0 ? "+ $pctStr%" : "− ${pctStr.substring(1)}%"}) × T = $mStr** → **$factorPctStr% × T = $mStr**!',
        description:
        '• **Exam Trap Warning:** Do NOT take **$pctStr%** of **$mStr**! Because percentage error divides by the **true value T**, a **$pctStr%** error means the measured value is **$factorPctStr%** (**$factorDecStr**) of **T**:',
        mathLinesLaTeX: [
          '\\text{Measured Value} = \\left(1 + \\frac{$pctStr}{100}\\right) \\times T = $factorDecStr T',
          '$factorDecStr T = $mStr',
        ],
        isRuleRecall: true,
      ),
      PercentageErrorStep(
        stepNumber: 2,
        ruleUsed: 'Divide Measured Value by $factorDecStr to Find True Value T & Verify',
        title: 'Step 2: Divide **$mStr ÷ $factorDecStr** → True Value **T = ${_withUnitPlain(trueStr, unit)}** ✓!',
        description:
        '• Divide both sides by **$factorDecStr** and verify that the percentage error from **$trueStr** to **$mStr** is indeed **$pctStr%**:',
        mathLinesLaTeX: [
          'T = \\frac{$mStr}{$factorDecStr} = \\mathbf{${_withUnitLaTeX(trueStr, unit)}}',
          '\\text{Check: } \\frac{$mStr - $trueStr}{$trueStr} \\times 100\\% = \\frac{$errStr}{$trueStr} \\times 100\\% = $pctStr\\% \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Recover True Value: } \\text{Meas.} = ${_withUnitLaTeX(mStr, unit)} \\; ($pctStr\\%) \\implies T = \\mathbf{${_withUnitLaTeX(trueStr, unit)}}';

    return PercentageErrorResult(
      toolMode: 3,
      ruleRecallTitle: 'Reverse % Error Trap: Divide Measured Value by (1 ± p/100) — Don’t Add p% of Measured!',
      ruleRecallBody:
      'When a measurement has a **−1%** error, the measurement equals **99% (0.99)** of the true value **T** — so **\$T = \\frac{\\text{Measured}}{0.99}\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Scale Multiplier': '$factorPctStr\\% = $factorDecStr',
        'True Value (T)': '\\mathbf{${_withUnitLaTeX(trueStr, unit)}}',
        'Actual Error': _withUnitLaTeX(errStr, unit),
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\text{True Value } T = \\mathbf{${_withUnitLaTeX(trueStr, unit)}}',
      ]),
      steps: steps,
      canvasData: PercentageErrorCanvasData(
        totalSteps: steps.length,
        visualKind: PercentageErrorVisualKind.trueVsMeasuredGaugeBoard,
        trueNumeric: trueFrac.asDouble,
        measuredNumeric: mFrac.asDouble,
        trueValueLabel: 'Recovered True Value: ${_withUnitPlain(trueStr, unit)}',
        measuredValueLabel: 'Given Measured: ${_withUnitPlain(mStr, unit)}',
        signedErrorLabel: 'Error = ${_withUnitPlain(errStr, unit)} ($pctStr%)',
        pctExactAndDecLabel: 'True Value = ${_withUnitPlain(trueStr, unit)} ✓',
        isOverestimate: errFrac.num >= 0,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '$factorDecStr T = $mStr \\implies T = \\frac{$mStr}{$factorDecStr} = \\mathbf{${_withUnitLaTeX(trueStr, unit)}}',
        card1Title: 'Measured',
        card1LaTeX: _withUnitLaTeX(mStr, unit),
        card2Title: 'Multiplier',
        card2LaTeX: factorDecStr,
        card3Title: 'True Value T',
        card3LaTeX: '\\mathbf{${_withUnitLaTeX(trueStr, unit)}}',
        bottomSummaryLaTeX:
        '\\therefore \\; \\text{True Value } T = \\mathbf{${_withUnitLaTeX(trueStr, unit)}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: FORMULA DECISION GUIDE (MEASUREMENT VS. TRUE VALUE DENOMINATOR)
  // ===========================================================================

  static PercentageErrorResult _solveFormulaDecisionGuide() {
    const List<String> given = [
      'Complete Formula Decision Reference for Section 4.2: Percentage Error',
    ];

    const List<PercentageErrorStep> steps = [
      PercentageErrorStep(
        stepNumber: 1,
        ruleUsed: 'Case 1: Rounded Measurement (True Value Unknown) → Divide by MEASUREMENT',
        title: '1. When Only a Rounded Measurement Is Given: **\$\\text{Percentage Error} = \\pm\\frac{\\text{Error}}{\\text{Measurement}} \\times 100\\%\$**!',
        description:
        '• Example: *"The length of a pole is measured as 5 m to the nearest metre."* Here the true length is unknown (somewhere between **4.5 m** and **5.5 m**), so the maximum error is **±0.5 m** and we divide by the **measurement (5 m)**.',
        mathLinesLaTeX: [
          '\\text{Percentage Error} = \\frac{\\text{error}}{\\text{measurement}} \\times 100\\% = \\pm\\frac{0.5}{5} \\times 100\\% = \\mathbf{\\pm 10\\%}',
        ],
        isRuleRecall: true,
      ),
      PercentageErrorStep(
        stepNumber: 2,
        ruleUsed: 'Case 2: Known True Value Compared to Measurement → Divide by TRUE VALUE',
        title: '2. When the True Value Is Known: **\$\\text{Percentage Error} = \\frac{\\text{Error}}{\\text{True Value}} \\times 100\\%\$**!',
        description:
        '• Example (WAEC): *"A stick of length 1.75 m was measured as 1.80 m."* Here the true length (**1.75 m**) is known, so **\$\\text{Error} = 1.80 - 1.75 = +0.05\\text{ m}\$** and we MUST divide by **1.75 m** (the true value)!',
        mathLinesLaTeX: [
          '\\text{Percentage Error} = \\frac{\\text{error}}{\\text{true value}} \\times 100\\% = +\\frac{0.05}{1.75} \\times 100\\% = +\\frac{20}{7}\\% = \\mathbf{+2\\frac{6}{7}\\%}',
        ],
      ),
      PercentageErrorStep(
        stepNumber: 3,
        ruleUsed: 'Accuracy Principle & Exam Sign Convention (Page 44 & Page 45)',
        title: '3. Smaller Measuring Unit = Smaller Percentage Error (Higher Accuracy) ✓!',
        description:
        '• Measuring the same room as **280 cm** (nearest cm, **±0.18%**) is 10 times more accurate than **2.8 m** (2 s.f., **±1.8%**).\n'
            '• In WAEC/school exams, omitting the **+** or **−** sign on the final percentage error is also accepted.',
        mathLinesLaTeX: [
          '\\text{Smaller measuring unit } u \\implies \\text{Smaller percentage error} \\implies \\text{Greater accuracy } \\checkmark',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Section 4.2 Formula Guide: } \\frac{\\text{Error}}{\\text{Measurement}} \\times 100\\% \\quad \\text{vs.} \\quad \\frac{\\text{Error}}{\\text{True Value}} \\times 100\\%';

    return PercentageErrorResult(
      toolMode: 4,
      ruleRecallTitle: 'Choose the Right Denominator: Measurement (Unknown True) vs. True Value (Known True)!',
      ruleRecallBody:
      'Check whether the problem gives **one rounded measurement** or **two values (true and measured)** — that immediately tells you which denominator to use!',
      givenSummaryItems: given,
      finalAnswersLaTeX: const {
        'Unknown True Value': '\\pm\\frac{\\text{Error}}{\\text{Measurement}} \\times 100\\%',
        'Known True Value': '\\frac{\\text{Measured} - \\text{True}}{\\text{True}} \\times 100\\%',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, const [
        '\\text{Section 4.2: Percentage Error Rules Verified } \\checkmark',
      ]),
      steps: steps,
      canvasData: const PercentageErrorCanvasData(
        totalSteps: 3,
        visualKind: PercentageErrorVisualKind.fig41IntervalRulerBoard,
        lowerBoundLabel: '2.75 m',
        measurementLabel: '2.8 m (Fig. 4.1)',
        upperBoundLabel: '2.85 m',
        absErrorLabel: '± 0.05 m',
        pctErrorBadge: 'Fig. 4.1: Percentage Error = ±(0.05 / 2.8) × 100% ≈ ±1.8%',
        unitLabel: 'm',
        stage1HighlightSteps: [1],
        stage2HighlightSteps: [2],
        stage3HighlightSteps: [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Fig. 4.1 Room Width: } 2.75\\text{ m to } 2.85\\text{ m} \\implies \\pm\\frac{0.05}{2.8} \\times 100\\% \\approx \\pm 1.8\\%',
        card1Title: 'Rounded Data',
        card1LaTeX: '\\div \\text{ Measurement}',
        card2Title: 'Known True Data',
        card2LaTeX: '\\div \\text{ True Value}',
        card3Title: 'Accuracy Rule',
        card3LaTeX: '\\text{Smaller } u \\to \\text{Better}',
        bottomSummaryLaTeX:
        '\\text{Always multiply by } 100\\% \\text{ and include the } \\% \\text{ sign!}',
      ),
    );
  }
}

class _Frac {
  final int num;
  final int den;

  const _Frac(this.num, this.den);

  factory _Frac.reduced(int n, int d) {
    if (d == 0 || n == 0) return const _Frac(0, 1);
    if (d < 0) {
      n = -n;
      d = -d;
    }
    int a = n.abs();
    int b = d;
    while (b != 0) {
      final int t = b;
      b = a % b;
      a = t;
    }
    return _Frac(n ~/ a, d ~/ a);
  }

  double get asDouble => num / den;

  _Frac abs() => _Frac(num.abs(), den);

  _Frac operator +(_Frac other) =>
      _Frac.reduced(num * other.den + other.num * den, den * other.den);

  _Frac operator -(_Frac other) =>
      _Frac.reduced(num * other.den - other.num * den, den * other.den);

  _Frac operator *(_Frac other) =>
      _Frac.reduced(num * other.num, den * other.den);

  _Frac operator /(_Frac other) =>
      _Frac.reduced(num * other.den, den * other.num);

  bool get isExactDecimal2dp {
    final double scaled = (num.abs() * 100) / den;
    return (scaled - scaled.roundToDouble()).abs() < 1e-9;
  }

  String get mixedOrImproperLaTeX {
    if (den == 1) return '$num';
    final String sign = num < 0 ? '-' : '';
    final int absN = num.abs();
    if (absN > den) {
      final int whole = absN ~/ den;
      final int rem = absN % den;
      return '$sign$whole\\frac{$rem}{$den}';
    }
    return '$sign\\frac{$absN}{$den}';
  }

  String get fullDisplayLaTeX {
    if (den == 1) return '$num';
    final String sign = num < 0 ? '-' : '';
    final int absN = num.abs();
    final String frac = '$sign\\frac{$absN}{$den}';
    if (absN > den) {
      final int whole = absN ~/ den;
      final int rem = absN % den;
      return '$frac = $sign$whole\\frac{$rem}{$den}';
    }
    return frac;
  }

  String get plainMixedOrImproper {
    if (den == 1) return '$num';
    final String sign = num < 0 ? '-' : '';
    final int absN = num.abs();
    if (absN > den) {
      final int whole = absN ~/ den;
      final int rem = absN % den;
      return '$sign$whole $rem/$den';
    }
    return '$num/$den';
  }
}