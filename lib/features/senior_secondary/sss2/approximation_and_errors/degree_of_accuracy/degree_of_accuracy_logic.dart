import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'degree_of_accuracy_models.dart';

class DegreeOfAccuracyLogic {
  // ===========================================================================
  // SCIENTIFIC EXPRESSION OPTIONS FOR MODE 2 (EXERCISE 4c Q4 & Q5)
  // ===========================================================================
  static const List<({String label, String templateLaTeX, bool usesPi, bool needsB})>
  expressionTypes = [
    (label: 'π × √a  (Ex. 4c Q4a)', templateLaTeX: '\\pi\\sqrt{a}', usesPi: true, needsB: false),
    (label: '2π × a  (Ex. 4c Q4b)', templateLaTeX: '2\\pi \\times a', usesPi: true, needsB: false),
    (label: 'a³  (Ex. 4c Q4c)', templateLaTeX: 'a^3', usesPi: false, needsB: false),
    (label: 'π ÷ a  (Ex. 4c Q4d)', templateLaTeX: '\\frac{\\pi}{a}', usesPi: true, needsB: false),
    (label: '1 ÷ √a  (Ex. 4c Q5a)', templateLaTeX: '\\frac{1}{\\sqrt{a}}', usesPi: false, needsB: false),
    (label: '√a ÷ b  (Ex. 4c Q5b)', templateLaTeX: '\\frac{\\sqrt{a}}{b}', usesPi: false, needsB: true),
    (label: 'a ÷ √b  (Ex. 4c Q5c)', templateLaTeX: '\\frac{a}{\\sqrt{b}}', usesPi: false, needsB: true),
  ];

  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 4.3, Ex. 4c & p. 47)
  // ===========================================================================
  static const List<DegreeOfAccuracyPreset> examPresets = [
    // Worked Example 11 & Chapter 4 Master Summary
    DegreeOfAccuracyPreset(
      chipLabel: "Example 11: Circle Area (r = 3.5 cm, π = 3.14) → 38 cm²",
      toolMode: 0,
      subOption: 0,
      p1: "3.5",
      p2: "3.14",
      unit: "cm",
    ),
    DegreeOfAccuracyPreset(
      chipLabel: "Chapter 4 Master Summary: All 6 Rules (p. 47)",
      toolMode: 4,
    ),

    // All 8 Exercises in Exercise 4c
    DegreeOfAccuracyPreset(
      chipLabel: "Ex. 4c Q1: 100 km in 1 h 38 min 45 s → Nearest ¼ h & 60 km/h",
      toolMode: 1,
      subOption: 0,
      p1: "100",
      p2: "1",
      p3: "38",
      p4: "45",
    ),
    DegreeOfAccuracyPreset(
      chipLabel: "Ex. 4c Q2: Sphere Volume (r = 21 cm, π = 3.14) → 39,000 cm³",
      toolMode: 0,
      subOption: 1,
      p1: "21",
      p2: "3.14",
      unit: "cm",
    ),
    DegreeOfAccuracyPreset(
      chipLabel: "Ex. 4c Q3 (Fig. 4.2): Right △ (45 cm, 124 cm) → |AC| = 130 cm",
      toolMode: 0,
      subOption: 2,
      p1: "45",
      p2: "124",
      unit: "cm",
    ),
    DegreeOfAccuracyPreset(
      chipLabel: "Ex. 4c Q4a: π√3 (π = 3.142) → 5.442 (4 s.f.)",
      toolMode: 2,
      exprType: 0,
      p1: "3",
      p2: "3.142",
    ),
    DegreeOfAccuracyPreset(
      chipLabel: "Ex. 4c Q4b: 2π × 5.289 (π = 3.142) → 33.24 (4 s.f.)",
      toolMode: 2,
      exprType: 1,
      p1: "5.289",
      p2: "3.142",
    ),
    DegreeOfAccuracyPreset(
      chipLabel: "Ex. 4c Q4c: 2.41³ → 14.0 (3 s.f.)",
      toolMode: 2,
      exprType: 2,
      p1: "2.41",
    ),
    DegreeOfAccuracyPreset(
      chipLabel: "Ex. 4c Q4d: π ÷ 28 (π = 3.142) → 0.11 (2 s.f.)",
      toolMode: 2,
      exprType: 3,
      p1: "28",
      p2: "3.142",
    ),
    DegreeOfAccuracyPreset(
      chipLabel: "Ex. 4c Q5a: 1 ÷ √110 → 0.095 (2 s.f.)",
      toolMode: 2,
      exprType: 4,
      p1: "110",
    ),
    DegreeOfAccuracyPreset(
      chipLabel: "Ex. 4c Q5b: √56 ÷ 9 → 0.8 (1 s.f.)",
      toolMode: 2,
      exprType: 5,
      p1: "56",
      p2: "9",
    ),
    DegreeOfAccuracyPreset(
      chipLabel: "Ex. 4c Q5c: 80 ÷ √12.5 → 20 (1 s.f.)",
      toolMode: 2,
      exprType: 6,
      p1: "80",
      p2: "12.5",
    ),
    DegreeOfAccuracyPreset(
      chipLabel: "Ex. 4c Q6: Cardboard 0.8 mm → 328 Sheets & 50 cm Pile",
      toolMode: 3,
      p1: "0.8",
      p2: "0.1",
      p3: "328",
      p4: "50",
    ),
    DegreeOfAccuracyPreset(
      chipLabel: "Ex. 4c Q7: Room (4.6 m × 3.7 m × 3.2 m) Wall & Floor Diagonals",
      toolMode: 0,
      subOption: 3,
      p1: "4.6",
      p2: "3.7",
      p3: "3.2",
      unit: "m",
    ),
    DegreeOfAccuracyPreset(
      chipLabel: "Ex. 4c Q8: Aircraft 5,000 km (1 s.f.) in 6 h → 800 km/h",
      toolMode: 1,
      subOption: 1,
      p1: "5000",
      p2: "1000",
      p3: "6",
      p4: "1",
    ),
  ];

  // ===========================================================================
  // SIGNIFICANT-FIGURE COUNTING, EXACT ROUNDING & PROTOCOL HELPERS
  // ===========================================================================

  static String _sanitizeNumStr(String raw, String fieldName) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll(' ', '')
        .replaceAll('−', '-')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a number for $fieldName.');
    }
    if (s.startsWith('+')) s = s.substring(1);
    final bool neg = s.startsWith('-');
    final String body = neg ? s.substring(1) : s;
    final String norm = body.startsWith('.') ? '0$body' : body;
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(norm)) {
      throw FormatException('"$raw" is not a valid number for $fieldName.');
    }
    return '${neg ? "-" : ""}$norm';
  }

  /// Counts the exact number of significant figures in a numeric string [cleanNum]
  /// according to standard SS2 / WAEC rules:
  /// - Leading zeros before the first non-zero digit are NOT significant.
  /// - All digits from the first non-zero digit onward ARE significant,
  ///   EXCEPT trailing zeros in an integer without a decimal point (e.g. `5000` -> 1 s.f., `450` -> 2 s.f.).
  static int countSigFigs(String cleanNum) {
    final String body = cleanNum.startsWith('-') ? cleanNum.substring(1) : cleanNum;
    if (RegExp(r'^0(\.0+)?$').hasMatch(body)) return 1;

    if (body.contains('.')) {
      final String noDot = body.replaceAll('.', '');
      final int firstNz = noDot.indexOf(RegExp(r'[1-9]'));
      return firstNz == -1 ? 1 : (noDot.length - firstNz);
    } else {
      final String strippedLeading = body.replaceFirst(RegExp(r'^0+'), '');
      final String strippedTrailing =
      strippedLeading.replaceFirst(RegExp(r'0+$'), '');
      return strippedTrailing.isEmpty ? 1 : strippedTrailing.length;
    }
  }

  /// Rounds a positive or negative double [val] to [k] significant figures
  /// cleanly as a formatted string (e.g. `38.465` to 2 s.f. -> `38`,
  /// `38772.72` to 2 s.f. -> `39,000`, `13.9975` to 3 s.f. -> `14.0`).
  static String roundToSigFigs(double val, int k, {bool groupThousands = true}) {
    if (val.isNaN || val.isInfinite || val.abs() < 1e-14) return '0';
    final bool neg = val < 0;
    final double absVal = val.abs();
    final int mag = (math.log(absVal) / math.ln10).floor();
    final int shift = k - 1 - mag;
    final double factor = math.pow(10, shift).toDouble();
    final double rounded = (absVal * factor).roundToDouble() / factor;

    String rawOut;
    if (shift > 0) {
      rawOut = rounded.toStringAsFixed(shift);
    } else {
      rawOut = rounded.round().toString();
    }

    if (groupThousands) {
      rawOut = formatReadableStr(rawOut);
    }
    return '${neg ? "-" : ""}$rawOut';
  }

  /// Rounds [val] to 1 significant figure for rough order-of-magnitude checks.
  static double round1SfDouble(double val) {
    if (val == 0 || val.isNaN || val.isInfinite) return 0.0;
    final double sign = val < 0 ? -1.0 : 1.0;
    final double absVal = val.abs();
    final int mag = (math.log(absVal) / math.ln10).floor();
    final double factor = math.pow(10, -mag).toDouble();
    return sign * ((absVal * factor).roundToDouble() / factor);
  }

  static String formatReadableStr(String numStr) {
    final bool neg = numStr.startsWith('-');
    final String body = neg ? numStr.substring(1) : numStr;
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

  static String fmtDouble(double value, {int decimals = 4, bool group = true}) {
    if (value.isNaN || value.isInfinite) return '0';
    if (value.abs() < 1e-11) return '0';
    if ((value - value.roundToDouble()).abs() < 1e-8 && value.abs() < 1e14) {
      final String s = value.round().toString();
      return group ? formatReadableStr(s) : s;
    }
    String fixed = value.toStringAsFixed(decimals);
    if (fixed.contains('.')) {
      fixed = fixed.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return group ? formatReadableStr(fixed) : fixed;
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±|π|△)');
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
          case 'π':
            out.write('\\pi ');
            break;
          case '△':
            out.write('\\triangle ');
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
        .replaceAll('π', '\\pi ')
        .replaceAll('△', '\\triangle ')
        .replaceAll('≤', ' \\le ')
        .replaceAll('≥', ' \\ge ')
        .replaceAll('≠', ' \\neq ');
  }

  static String _ruleReasonToLaTeX(String reason) {
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±|π|△)');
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
        case 'π':
          out.write('\\pi ');
          break;
        case '△':
          out.write('\\triangle ');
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
  /// line by line so young SS2 students see every intermediate value and s.f. decision.
  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<DegreeOfAccuracyStep> steps,
      List<String> summaryLines,
      ) {
    final List<String> lines = [
      _ensurePureLaTeX(headerTex),
    ];

    if (givenSummaryItems.isNotEmpty) {
      lines.add('');
      lines.add('\\textbf{Given Information \\& Accuracy Analysis:}');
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

  static DegreeOfAccuracyResult solve({
    required int toolMode,
    int subOption = 0,
    int exprType = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    String unitRaw = 'cm',
  }) {
    try {
      final String unit = unitRaw.trim().isEmpty ? 'cm' : unitRaw.trim();
      switch (toolMode) {
        case 0:
          return _solveGeometryAccuracy(
            subOption: subOption,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            unit: unit,
          );
        case 1:
          return _solveSpeedTimeAndBounds(
            subOption: subOption,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
          );
        case 2:
          return _solveScientificExpression(
            exprType: exprType,
            aRaw: p1Raw,
            bOrPiRaw: p2Raw,
          );
        case 3:
          return _solveStackPileBounds(
            thickRaw: p1Raw,
            unitStepRaw: p2Raw,
            sheetCountRaw: p3Raw,
            pileHeightCmRaw: p4Raw,
          );
        case 4:
          return _solveChapter4MasterSummary();
        default:
          return DegreeOfAccuracyResult.error(
            toolMode: toolMode,
            message: 'Unknown Degree of Accuracy tool mode.',
          );
      }
    } catch (e) {
      return DegreeOfAccuracyResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: GEOMETRY & MENSURATION ACCURACY (EX. 11, EX. 4c Q2, Q3, Q7)
  // ===========================================================================

  static DegreeOfAccuracyResult _solveGeometryAccuracy({
    required int subOption,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String unit,
  }) {
    // SubOption 0: Circle Area = π * r² (Worked Example 11: r = 3.5 cm, π = 3.14 -> 38 cm² to 2 s.f.)
    if (subOption == 0) {
      final String rStr = _sanitizeNumStr(p1Raw, 'Radius (r)');
      final String piStr =
      p2Raw.trim().isEmpty ? '3.14' : _sanitizeNumStr(p2Raw, 'Value of π');
      final double r = double.parse(rStr);
      final double pi = double.parse(piStr);
      if (r <= 0 || pi <= 0) {
        throw const FormatException('Radius r and π must be strictly greater than 0.');
      }

      final int sfR = countSigFigs(rStr);
      final int sfPi = countSigFigs(piStr);
      final int targetSf = math.min(sfR, sfPi);

      final double rSq = r * r;
      final double exactArea = pi * rSq;
      final String finalAreaStr = roundToSigFigs(exactArea, targetSf);

      // 1 s.f. Rough Estimate (Example 11: 3 × 4 × 4 = 48 cm²)
      final double pi1 = round1SfDouble(pi);
      final double r1 = round1SfDouble(r);
      final double roughArea = pi1 * r1 * r1;

      final List<String> given = [
        'Radius of circle: r = $rStr $unit ($sfR significant figure${sfR == 1 ? "" : "s"})',
        'Approximation of π used: π = $piStr ($sfPi significant figures)',
        'Limiting accuracy rule (Summary #6, p. 47): min($sfR s.f., $sfPi s.f.) = $targetSf significant figure${targetSf == 1 ? "" : "s"}',
      ];

      final List<DegreeOfAccuracyStep> steps = [
        DegreeOfAccuracyStep(
          stepNumber: 1,
          ruleUsed: 'Determine Appropriate Degree of Accuracy (Least s.f. in Given Data)',
          title: 'Step 1: Count Significant Figures → **r = $rStr** ($sfR s.f.) & **π = $piStr** ($sfPi s.f.) → Round Final Answer to **$targetSf s.f.**!',
          description:
          '• **Golden Accuracy Rule (p. 46–47):** Never give the final result of a calculation to **more significant figures** than the least accurate value in the given data, AND **never round off intermediate values**!\n'
              '• Since **$rStr $unit** has **$sfR s.f.** and **$piStr** has **$sfPi s.f.**, our final answer must be rounded to **$targetSf s.f.**.',
          mathLinesLaTeX: [
            'r = $rStr\\text{ $unit} \\; ($sfR\\text{ s.f.}), \\qquad \\pi = $piStr \\; ($sfPi\\text{ s.f.})',
            '\\text{Appropriate accuracy} = \\min($sfR, $sfPi) = \\mathbf{$targetSf\\text{ s.f.}}',
          ],
          isRuleRecall: true,
        ),
        DegreeOfAccuracyStep(
          stepNumber: 2,
          ruleUsed: 'Area of Circle = π × r² (Keep Full Precision During Calculation!)',
          title: 'Step 2: Calculate Full Unrounded Area → **${fmtDouble(exactArea, decimals: 5)} $unit²**, Then Round to **$targetSf s.f.** → **$finalAreaStr $unit²**!',
          description:
          '• First square **$rStr** (**\$($rStr)^2 = ${fmtDouble(rSq, decimals: 6)}\$**), then multiply by **$piStr** without rounding early, and finally round to **$targetSf s.f.**:',
          mathLinesLaTeX: [
            '\\text{Area of circle} = \\pi \\times r^2 = $piStr \\times ($rStr)^2\\text{ $unit}^2',
            '\\text{Area} = $piStr \\times ${fmtDouble(rSq, decimals: 6)} = ${fmtDouble(exactArea, decimals: 6)}\\text{ $unit}^2 \\; (\\text{calculator})',
            '\\text{Area} = \\mathbf{$finalAreaStr\\text{ $unit}^2} \\quad (\\text{to } $targetSf\\text{ s.f.})',
          ],
        ),
        DegreeOfAccuracyStep(
          stepNumber: 3,
          ruleUsed: 'Order-of-Magnitude Verification (1 s.f. Rough Estimate — Example 11)',
          title: 'Step 3: Rough Estimate Check (1 s.f.) → **${fmtDouble(pi1)} × ${fmtDouble(r1)} × ${fmtDouble(r1)} = ${fmtDouble(roughArea)} $unit²** ✓!',
          description:
          '• Round every number to **1 s.f.** (**\$\\pi \\approx ${fmtDouble(pi1)}\$**, **\$r \\approx ${fmtDouble(r1)}\$**) to verify that **$finalAreaStr $unit²** is of the right order of magnitude:',
          mathLinesLaTeX: [
            '\\text{Rough estimate} = ${fmtDouble(pi1)} \\times ${fmtDouble(r1)} \\times ${fmtDouble(r1)} = \\mathbf{${fmtDouble(roughArea)}\\text{ $unit}^2} \\quad (\\text{Same order of magnitude } \\checkmark)',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Circle Area Accuracy: } r = $rStr\\text{ $unit} \\; ($sfR\\text{ s.f.}) \\implies \\text{Area} = \\mathbf{$finalAreaStr\\text{ $unit}^2} \\; ($targetSf\\text{ s.f.})';

      return DegreeOfAccuracyResult(
        toolMode: 0,
        ruleRecallTitle: 'Worked Example 11 Rule: Keep Full Intermediate Digits, Round ONLY at the End!',
        ruleRecallBody:
        'Because **\$r = $rStr\\text{ $unit}\$** is given to **$sfR s.f.**, the final area **\$${fmtDouble(exactArea, decimals: 5)}\\text{ $unit}^2\$** must be rounded to **$targetSf s.f.** (**\$$finalAreaStr\\text{ $unit}^2\$**)!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Unrounded Area': '${fmtDouble(exactArea, decimals: 5)}\\text{ $unit}^2',
          'Appropriate Accuracy': '$targetSf\\text{ s.f.}',
          'Final Circle Area': '\\mathbf{$finalAreaStr\\text{ $unit}^2}',
          'Rough Estimate (1 s.f.)': '${fmtDouble(roughArea)}\\text{ $unit}^2',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; \\text{Area of circle} = \\mathbf{$finalAreaStr\\text{ $unit}^2} \\quad (\\text{to } $targetSf\\text{ s.f.})',
        ]),
        steps: steps,
        canvasData: DegreeOfAccuracyCanvasData(
          totalSteps: steps.length,
          visualKind: DegreeOfAccuracyVisualKind.accuracyPipelineBoard,
          input1Summary: 'Radius r = $rStr $unit ($sfR s.f.)',
          input2Summary: 'π = $piStr ($sfPi s.f.)',
          limitingSfBadge: 'Final Accuracy = min($sfR, $sfPi) = $targetSf s.f.',
          unroundedValuePlain: '${fmtDouble(exactArea, decimals: 5)} $unit²',
          finalRoundedPlain: '$finalAreaStr $unit² (to $targetSf s.f.)',
          roughEstimatePlain:
          'Rough (1 s.f.): ${fmtDouble(pi1)} × ${fmtDouble(r1)}² = ${fmtDouble(roughArea)} $unit² ✓',
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '\\text{Calculator: } ${fmtDouble(exactArea, decimals: 5)}\\text{ $unit}^2 \\longrightarrow \\mathbf{$finalAreaStr\\text{ $unit}^2} \\; (\\text{to } $targetSf\\text{ s.f.})',
          card1Title: 'Given Accuracy',
          card1LaTeX: '$targetSf\\text{ s.f.}',
          card2Title: 'Unrounded Value',
          card2LaTeX: fmtDouble(exactArea, decimals: 5),
          card3Title: 'Final Area',
          card3LaTeX: '\\mathbf{$finalAreaStr\\text{ $unit}^2}',
          bottomSummaryLaTeX:
          '\\therefore \\; \\text{Area} = \\mathbf{$finalAreaStr\\text{ $unit}^2} \\; (\\text{to } $targetSf\\text{ s.f.})',
        ),
      );
    }

    // SubOption 1: Sphere Volume V = (4/3) * π * r³ (Exercise 4c Q2: r = 21 cm, π = 3.14 -> 39,000 cm³)
    if (subOption == 1) {
      final String rStr = _sanitizeNumStr(p1Raw, 'Radius of Sphere (r)');
      final String piStr =
      p2Raw.trim().isEmpty ? '3.14' : _sanitizeNumStr(p2Raw, 'Value of π');
      final double r = double.parse(rStr);
      final double pi = double.parse(piStr);
      if (r <= 0 || pi <= 0) {
        throw const FormatException('Radius r and π must be strictly greater than 0.');
      }

      final int sfR = countSigFigs(rStr);
      final int sfPi = countSigFigs(piStr);
      final int targetSf = math.min(sfR, sfPi);

      final double rCubed = r * r * r;
      final double exactVol = (4.0 / 3.0) * pi * rCubed;
      final String finalVolStr = roundToSigFigs(exactVol, targetSf);

      final double pi1 = round1SfDouble(pi);
      final double r1 = round1SfDouble(r);
      final double roughVol = (4.0 / 3.0) * pi1 * r1 * r1 * r1;

      final List<String> given = [
        'Radius of spherical balloon: r = $rStr $unit ($sfR significant figure${sfR == 1 ? "" : "s"})',
        'Approximation of π: π = $piStr ($sfPi significant figures)',
        'Formula: V = (4/3) π r³ → Appropriate final accuracy = min($sfR, $sfPi) = $targetSf s.f.',
      ];

      final List<DegreeOfAccuracyStep> steps = [
        DegreeOfAccuracyStep(
          stepNumber: 1,
          ruleUsed: 'Identify Limiting Significant Figures in Given Data',
          title: 'Step 1: **r = $rStr $unit** ($sfR s.f.) & **π = $piStr** ($sfPi s.f.) → Round Final Volume to **$targetSf s.f.**!',
          description:
          '• Since **$rStr $unit** has **$sfR s.f.** and **π = $piStr** has **$sfPi s.f.**, the final answer should not exceed **$targetSf s.f.**.',
          mathLinesLaTeX: [
            '\\text{Limiting accuracy} = \\min($sfR\\text{ s.f.}, \\; $sfPi\\text{ s.f.}) = \\mathbf{$targetSf\\text{ s.f.}}',
          ],
          isRuleRecall: true,
        ),
        DegreeOfAccuracyStep(
          stepNumber: 2,
          ruleUsed: 'Substitute Into V = (4/3) π r³ Without Intermediate Rounding',
          title: 'Step 2: Compute Unrounded Volume → **${fmtDouble(exactVol, decimals: 4)} $unit³**, Then Round to **$targetSf s.f.** → **$finalVolStr $unit³** ✓!',
          description:
          '• Cube **$rStr** (**\$($rStr)^3 = ${fmtDouble(rCubed)}\$**), multiply by **\$\\frac{4}{3} \\times $piStr\$**, and round to **$targetSf s.f.** (with a 1 s.f. rough check **≈ ${fmtDouble(roughVol)} $unit³**):',
          mathLinesLaTeX: [
            'V = \\frac{4}{3}\\pi r^3 = \\frac{4}{3} \\times $piStr \\times ($rStr)^3',
            'V = \\frac{4}{3} \\times $piStr \\times ${fmtDouble(rCubed)} = ${fmtDouble(exactVol, decimals: 4)}\\text{ $unit}^3',
            '\\therefore \\; V = \\mathbf{$finalVolStr\\text{ $unit}^3} \\quad (\\text{to } $targetSf\\text{ s.f.})',
            '\\text{Rough check (1 s.f.): } \\frac{4}{3} \\times ${fmtDouble(pi1)} \\times (${fmtDouble(r1)})^3 = ${fmtDouble(roughVol)}\\text{ $unit}^3 \\; \\checkmark',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Sphere Volume Accuracy: } r = $rStr\\text{ $unit} \\implies V = \\mathbf{$finalVolStr\\text{ $unit}^3} \\; ($targetSf\\text{ s.f.})';

      return DegreeOfAccuracyResult(
        toolMode: 0,
        ruleRecallTitle: 'Sphere Volume V = (4/3)πr³: Do Not Round Intermediate Products!',
        ruleRecallBody:
        'Keep all decimal digits until the final step, then round **${fmtDouble(exactVol, decimals: 2)} $unit³** to **$targetSf s.f.** (**$finalVolStr $unit³**)!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Unrounded Volume': '${fmtDouble(exactVol, decimals: 4)}\\text{ $unit}^3',
          'Appropriate Accuracy': '$targetSf\\text{ s.f.}',
          'Final Sphere Volume': '\\mathbf{$finalVolStr\\text{ $unit}^3}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; V = \\mathbf{$finalVolStr\\text{ $unit}^3} \\quad (\\text{to } $targetSf\\text{ s.f.})',
        ]),
        steps: steps,
        canvasData: DegreeOfAccuracyCanvasData(
          totalSteps: steps.length,
          visualKind: DegreeOfAccuracyVisualKind.accuracyPipelineBoard,
          input1Summary: 'Radius r = $rStr $unit ($sfR s.f.)',
          input2Summary: 'π = $piStr ($sfPi s.f.)',
          limitingSfBadge: 'Final Accuracy = min($sfR, $sfPi) = $targetSf s.f.',
          unroundedValuePlain: '${fmtDouble(exactVol, decimals: 2)} $unit³',
          finalRoundedPlain: '$finalVolStr $unit³ (to $targetSf s.f.)',
          roughEstimatePlain: 'Rough (1 s.f.): ${fmtDouble(roughVol)} $unit³ ✓',
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'V = \\frac{4}{3}(3.14)($rStr)^3 = ${fmtDouble(exactVol, decimals: 2)} \\longrightarrow \\mathbf{$finalVolStr\\text{ $unit}^3}',
          card1Title: 'Accuracy',
          card1LaTeX: '$targetSf\\text{ s.f.}',
          card2Title: 'Exact Calc.',
          card2LaTeX: fmtDouble(exactVol, decimals: 2),
          card3Title: 'Final Volume',
          card3LaTeX: '\\mathbf{$finalVolStr\\text{ $unit}^3}',
          bottomSummaryLaTeX:
          '\\therefore \\; V = \\mathbf{$finalVolStr\\text{ $unit}^3} \\; (\\text{to } $targetSf\\text{ s.f.})',
        ),
      );
    }

    // SubOption 2: Right-Angled Triangle Hypotenuse |AC| = √(AB² + BC²) (Exercise 4c Q3, Fig. 4.2!)
    if (subOption == 2) {
      final String aStr = _sanitizeNumStr(p1Raw, 'First Perpendicular Side (AB)');
      final String bStr = _sanitizeNumStr(p2Raw, 'Second Perpendicular Side (BC)');
      final double a = double.parse(aStr);
      final double b = double.parse(bStr);
      if (a <= 0 || b <= 0) {
        throw const FormatException('Both side lengths must be greater than 0.');
      }

      final int sfA = countSigFigs(aStr);
      final int sfB = countSigFigs(bStr);
      final int targetSf = math.min(sfA, sfB);

      final double aSq = a * a;
      final double bSq = b * b;
      final double sumSq = aSq + bSq;
      final double hypExact = math.sqrt(sumSq);
      final String hypRoundedSf = roundToSigFigs(hypExact, targetSf);
      final String hypNearestWhole = hypExact.round().toString();

      final List<String> given = [
        'Right-angled △ABC with ∠B = 90°',
        'Side AB = $aStr $unit ($sfA s.f.) and Side BC = $bStr $unit ($sfB s.f.)',
        'Limiting s.f. accuracy = min($sfA, $sfB) = $targetSf s.f.',
      ];

      final List<DegreeOfAccuracyStep> steps = [
        DegreeOfAccuracyStep(
          stepNumber: 1,
          ruleUsed: 'Pythagoras’ Theorem in Right-Angled △ABC (∠B = 90°)',
          title: 'Step 1: Set Up **\$|AC|^2 = |AB|^2 + |BC|^2\$** and Sum the Squares!',
          description:
          '• Because **\$\\hat{B} = 90^\\circ\$**, side **AC** is the hypotenuse opposite **B**.\n'
              '• Square **$aStr** and **$bStr** separately and add them:',
          mathLinesLaTeX: [
            '|AC|^2 = |AB|^2 + |BC|^2 = ($aStr)^2 + ($bStr)^2',
            '|AC|^2 = ${fmtDouble(aSq, decimals: 4)} + ${fmtDouble(bSq, decimals: 4)} = \\mathbf{${fmtDouble(sumSq, decimals: 4)}}',
          ],
          isRuleRecall: true,
        ),
        DegreeOfAccuracyStep(
          stepNumber: 2,
          ruleUsed: 'Take Square Root & Round to Appropriate Degree of Accuracy ($targetSf s.f.)',
          title: 'Step 2: Take **\$\\sqrt{${fmtDouble(sumSq, decimals: 4)}}\$** → **\$|AC| = $hypRoundedSf\\text{ $unit}\$** (to $targetSf s.f.) ✓!',
          description:
          '• Because **$aStr $unit** has **$sfA s.f.** and **$bStr $unit** has **$sfB s.f.**, round the final length to **$targetSf s.f.** (**$hypRoundedSf $unit**):',
          mathLinesLaTeX: [
            '|AC| = \\sqrt{${fmtDouble(sumSq, decimals: 4)}} = ${fmtDouble(hypExact, decimals: 5)}\\text{ $unit}',
            '\\therefore \\; |AC| = \\mathbf{$hypRoundedSf\\text{ $unit}} \\quad (\\text{to } $targetSf\\text{ s.f., matching } $aStr\\text{ $unit})',
            if (hypRoundedSf != hypNearestWhole)
              '\\text{(Note: To nearest whole $unit, } |AC| = $hypNearestWhole\\text{ $unit)}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Right Triangle Hypotenuse: } |AC| = \\sqrt{$aStr^2 + $bStr^2} = \\mathbf{$hypRoundedSf\\text{ $unit}} \\; ($targetSf\\text{ s.f.})';

      return DegreeOfAccuracyResult(
        toolMode: 0,
        ruleRecallTitle: 'Exercise 4c Q3 Rule: Final Hypotenuse Matches the Least s.f. of the Given Sides!',
        ruleRecallBody:
        'Since **$aStr $unit** is given to **$sfA s.f.** and **$bStr $unit** to **$sfB s.f.**, **\$|AC| = ${fmtDouble(hypExact, decimals: 2)}\\text{ $unit}\$** rounds to **$targetSf s.f.** (**$hypRoundedSf $unit**)!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Unrounded |AC|': '${fmtDouble(hypExact, decimals: 4)}\\text{ $unit}',
          'Final |AC| ($targetSf s.f.)': '\\mathbf{$hypRoundedSf\\text{ $unit}}',
          if (hypRoundedSf != hypNearestWhole)
            'Nearest Whole $unit': '$hypNearestWhole\\text{ $unit}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; |AC| = \\mathbf{$hypRoundedSf\\text{ $unit}} \\quad (\\text{to } $targetSf\\text{ s.f.})',
        ]),
        steps: steps,
        canvasData: DegreeOfAccuracyCanvasData(
          totalSteps: steps.length,
          visualKind: DegreeOfAccuracyVisualKind.rightTriangleDiagonalBoard,
          sideA: a,
          sideB: b,
          sideALabel: 'AB = $aStr $unit ($sfA s.f.)',
          sideBLabel: 'BC = $bStr $unit ($sfB s.f.)',
          hypotenuseLabel: 'AC = ${fmtDouble(hypExact, decimals: 2)} → $hypRoundedSf $unit',
          triangleTitle: 'Fig. 4.2 Right-Angled △ABC (∠B = 90°)',
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '|AC| = \\sqrt{${fmtDouble(sumSq, decimals: 4)}} = ${fmtDouble(hypExact, decimals: 3)} \\longrightarrow \\mathbf{$hypRoundedSf\\text{ $unit}} \\; ($targetSf\\text{ s.f.})',
          card1Title: 'Sum of Squares',
          card1LaTeX: fmtDouble(sumSq, decimals: 4),
          card2Title: 'Unrounded |AC|',
          card2LaTeX: '${fmtDouble(hypExact, decimals: 3)}\\text{ $unit}',
          card3Title: 'Final ($targetSf s.f.)',
          card3LaTeX: '\\mathbf{$hypRoundedSf\\text{ $unit}}',
          bottomSummaryLaTeX:
          '\\therefore \\; |AC| = \\mathbf{$hypRoundedSf\\text{ $unit}} \\; (\\text{to } $targetSf\\text{ s.f.})',
        ),
      );
    }

    // SubOption 3: Room Wall & Floor Diagonals (Exercise 4c Q7: L = 4.6 m, W = 3.7 m, H = 3.2 m)
    final String lStr = _sanitizeNumStr(p1Raw, 'Room Length (L)');
    final String wStr = _sanitizeNumStr(p2Raw, 'Room Width (W)');
    final String hStr = _sanitizeNumStr(p3Raw, 'Room Height (H)');
    final double l = double.parse(lStr);
    final double w = double.parse(wStr);
    final double h = double.parse(hStr);
    if (l <= 0 || w <= 0 || h <= 0) {
      throw const FormatException('Length, width, and height must all be greater than 0.');
    }

    final double longerHorizontal = math.max(l, w);
    final String longerStr = l >= w ? lStr : wStr;

    final int sfL = countSigFigs(lStr);
    final int sfW = countSigFigs(wStr);
    final int sfH = countSigFigs(hStr);
    final int sfWall = math.min(l >= w ? sfL : sfW, sfH);
    final int sfFloor = math.min(sfL, sfW);

    final double wallSumSq = longerHorizontal * longerHorizontal + h * h;
    final double wallExact = math.sqrt(wallSumSq);
    final String wallRounded = roundToSigFigs(wallExact, sfWall);

    final double floorSumSq = l * l + w * w;
    final double floorExact = math.sqrt(floorSumSq);
    final String floorRounded = roundToSigFigs(floorExact, sfFloor);

    final List<String> given = [
      'Room dimensions: Length = $lStr $unit ($sfL s.f.), Width = $wStr $unit ($sfW s.f.), Height = $hStr $unit ($sfH s.f.)',
      'Longer wall dimensions: $longerStr $unit by $hStr $unit',
      'Floor dimensions: $lStr $unit by $wStr $unit',
    ];

    final List<DegreeOfAccuracyStep> steps = [
      DegreeOfAccuracyStep(
        stepNumber: 1,
        ruleUsed: 'Part (a): Diagonal of Longer Wall = √(Length² + Height²)',
        title: 'Step 1 (Part a): Longer Wall Diagonal = **\$\\sqrt{$longerStr^2 + $hStr^2} = $wallRounded\\text{ $unit}\$** (to $sfWall s.f.)!',
        description:
        '• The longer wall has length **$longerStr $unit** and height **$hStr $unit** (each **$sfWall s.f.**). Apply Pythagoras’ theorem and round ONLY at the end to **$sfWall s.f.**:',
        mathLinesLaTeX: [
          'd_{\\text{wall}} = \\sqrt{($longerStr)^2 + ($hStr)^2} = \\sqrt{${fmtDouble(longerHorizontal * longerHorizontal, decimals: 4)} + ${fmtDouble(h * h, decimals: 4)}}',
          'd_{\\text{wall}} = \\sqrt{${fmtDouble(wallSumSq, decimals: 4)}} = ${fmtDouble(wallExact, decimals: 5)}\\text{ $unit} = \\mathbf{$wallRounded\\text{ $unit}} \\quad (\\text{to } $sfWall\\text{ s.f.})',
        ],
        isRuleRecall: true,
      ),
      DegreeOfAccuracyStep(
        stepNumber: 2,
        ruleUsed: 'Part (b): Diagonal of Floor = √(Length² + Width²)',
        title: 'Step 2 (Part b): Floor Diagonal = **\$\\sqrt{$lStr^2 + $wStr^2} = $floorRounded\\text{ $unit}\$** (to $sfFloor s.f.) ✓!',
        description:
        '• The rectangular floor has length **$lStr $unit** and width **$wStr $unit** (each **$sfFloor s.f.**). Apply Pythagoras’ theorem and round to **$sfFloor s.f.**:',
        mathLinesLaTeX: [
          'd_{\\text{floor}} = \\sqrt{($lStr)^2 + ($wStr)^2} = \\sqrt{${fmtDouble(l * l, decimals: 4)} + ${fmtDouble(w * w, decimals: 4)}}',
          'd_{\\text{floor}} = \\sqrt{${fmtDouble(floorSumSq, decimals: 4)}} = ${fmtDouble(floorExact, decimals: 5)}\\text{ $unit} = \\mathbf{$floorRounded\\text{ $unit}} \\quad (\\text{to } $sfFloor\\text{ s.f.})',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Room Diagonals: } \\text{(a) Wall} = \\mathbf{$wallRounded\\text{ $unit}}, \\quad \\text{(b) Floor} = \\mathbf{$floorRounded\\text{ $unit}}';

    return DegreeOfAccuracyResult(
      toolMode: 0,
      ruleRecallTitle: 'Exercise 4c Q7: Both Diagonals Use Pythagoras’ Theorem & Match the 2 s.f. Input Precision!',
      ruleRecallBody:
      'Keep exact squares (**${fmtDouble(wallSumSq, decimals: 2)}** and **${fmtDouble(floorSumSq, decimals: 2)}**) under the square root before rounding to **$sfWall s.f.**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        '(a) Longer Wall Diagonal': '\\mathbf{$wallRounded\\text{ $unit}} \\; ($sfWall\\text{ s.f.})',
        '(b) Floor Diagonal': '\\mathbf{$floorRounded\\text{ $unit}} \\; ($sfFloor\\text{ s.f.})',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\text{(a) Wall Diagonal} = \\mathbf{$wallRounded\\text{ $unit}}, \\qquad \\text{(b) Floor Diagonal} = \\mathbf{$floorRounded\\text{ $unit}}',
      ]),
      steps: steps,
      canvasData: DegreeOfAccuracyCanvasData(
        totalSteps: steps.length,
        visualKind: DegreeOfAccuracyVisualKind.rightTriangleDiagonalBoard,
        sideA: h,
        sideB: longerHorizontal,
        sideALabel: 'Height = $hStr $unit',
        sideBLabel: 'Longer Wall = $longerStr $unit',
        hypotenuseLabel: 'Wall Diag. = $wallRounded $unit | Floor Diag. = $floorRounded $unit',
        triangleTitle: 'Room Wall ($longerStr × $hStr $unit) & Floor ($lStr × $wStr $unit)',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Wall: } \\sqrt{${fmtDouble(wallSumSq, decimals: 2)}} \\to \\mathbf{$wallRounded\\text{ $unit}} \\quad | \\quad \\text{Floor: } \\sqrt{${fmtDouble(floorSumSq, decimals: 2)}} \\to \\mathbf{$floorRounded\\text{ $unit}}',
        card1Title: '(a) Wall Diagonal',
        card1LaTeX: '\\mathbf{$wallRounded\\text{ $unit}}',
        card2Title: '(b) Floor Diagonal',
        card2LaTeX: '\\mathbf{$floorRounded\\text{ $unit}}',
        card3Title: 'Accuracy',
        card3LaTeX: '$sfWall\\text{ s.f.}',
        bottomSummaryLaTeX:
        '\\text{(a) } \\mathbf{$wallRounded\\text{ $unit}} \\quad | \\quad \\text{(b) } \\mathbf{$floorRounded\\text{ $unit}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: SPEED, TIME & QUOTIENT BOUNDS (EXERCISE 4c Q1 & Q8)
  // ===========================================================================

  static DegreeOfAccuracyResult _solveSpeedTimeAndBounds({
    required int subOption, // 0 = Ex. 4c Q1 (d km in h:m:s -> nearest 1/4 h & 1 s.f. speed), 1 = Ex. 4c Q8 (5000 km 1 s.f. in 6 h nearest hr)
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
  }) {
    if (subOption == 0) {
      // Exercise 4c Q1: Distance = 100 km, Time = 1 h 38 min 45 s -> nearest 1/4 hour -> speed to 1 s.f.
      final String dStr = _sanitizeNumStr(p1Raw, 'Distance (km)');
      final double d = double.parse(dStr);
      final int hrs = int.tryParse(p2Raw.trim().isEmpty ? '0' : p2Raw.trim()) ?? -1;
      final int mins = int.tryParse(p3Raw.trim().isEmpty ? '0' : p3Raw.trim()) ?? -1;
      final double secs =
      p4Raw.trim().isEmpty ? 0.0 : double.parse(_sanitizeNumStr(p4Raw, 'Seconds'));

      if (d <= 0 || hrs < 0 || mins < 0 || mins >= 60 || secs < 0 || secs >= 60) {
        throw const FormatException(
          'Please enter a positive distance, hours ≥ 0, minutes (0–59), and seconds (0–59).',
        );
      }

      final double totalMinutes = hrs * 60.0 + mins + (secs / 60.0);
      final double exactHours = totalMinutes / 60.0;
      if (exactHours <= 0) {
        throw const FormatException('Total travel time must be greater than 0.');
      }

      // Nearest 1/4 hour (0.25 h = 15 min)
      final int quarterSteps = (exactHours / 0.25).round();
      final double roundedHours = quarterSteps * 0.25;
      if (roundedHours <= 0) {
        throw const FormatException(
          'Time rounds to 0 hours at nearest ¼ hour; please enter a time of at least 8 minutes.',
        );
      }

      final int wholeH = quarterSteps ~/ 4;
      final int remQ = quarterSteps % 4;
      final String mixedQuarterTex = remQ == 0
          ? '$wholeH\\text{ hours}'
          : (remQ == 2
          ? '${wholeH > 0 ? "$wholeH" : ""}\\frac{1}{2}\\text{ hours}'
          : '${wholeH > 0 ? "$wholeH" : ""}\\frac{$remQ}{4}\\text{ hours}');
      final String mixedQuarterPlain = remQ == 0
          ? '$wholeH h'
          : (remQ == 2
          ? '${wholeH > 0 ? "$wholeH " : ""}½ h'
          : '${wholeH > 0 ? "$wholeH " : ""}$remQ/4 h');

      final double exactSpeed = d / roundedHours;
      final String speed1Sf = roundToSigFigs(exactSpeed, 1);

      final List<String> given = [
        'Distance travelled: d = $dStr km',
        'Exact journey time: ${hrs} h ${mins} min ${fmtDouble(secs, group: false)} s',
        'Part (a): Round time to nearest ¼ hour (15 minutes) | Part (b): Average speed to 1 s.f.',
      ];

      final List<DegreeOfAccuracyStep> steps = [
        DegreeOfAccuracyStep(
          stepNumber: 1,
          ruleUsed: 'Part (a): Convert Time to Minutes & Hours, Then Round to Nearest ¼ Hour (15 min)',
          title: 'Step 1 (Part a): Convert **${hrs} h ${mins} min ${fmtDouble(secs, group: false)} s** → Nearest ¼ Hour = **$mixedQuarterPlain** (**${fmtDouble(roundedHours, decimals: 2)} h**)!',
          description:
          '• Notice that **\$\\frac{1}{4}\\text{ hour} = 15\\text{ minutes}\$**.\n'
              '• Convert the full time into minutes (**${fmtDouble(totalMinutes, decimals: 2)} min**) and hours (**${fmtDouble(exactHours, decimals: 5)} h**), then pick the closest multiple of **15 minutes** (**\$$quarterSteps \\times 15\\text{ min} = $mixedQuarterPlain\$**):',
          mathLinesLaTeX: [
            '\\text{Total minutes} = (${hrs} \\times 60) + $mins + \\frac{${fmtDouble(secs, group: false)}}{60} = ${fmtDouble(totalMinutes, decimals: 2)}\\text{ min}',
            '\\text{Exact hours} = \\frac{${fmtDouble(totalMinutes, decimals: 2)}}{60} = ${fmtDouble(exactHours, decimals: 5)}\\text{ h}',
            '\\text{Nearest } \\frac{1}{4}\\text{ hour } (15\\text{ min}): \\quad \\mathbf{$mixedQuarterTex} = \\mathbf{${fmtDouble(roundedHours, decimals: 2)}\\text{ h}}',
          ],
          isRuleRecall: true,
        ),
        DegreeOfAccuracyStep(
          stepNumber: 2,
          ruleUsed: 'Part (b): Average Speed = Distance ÷ Rounded Time (Give Answer to 1 s.f.)',
          title: 'Step 2 (Part b): Divide **$dStr km ÷ ${fmtDouble(roundedHours, decimals: 2)} h** → **$speed1Sf km/h** (to 1 s.f.) ✓!',
          description:
          '• Using **\$\\text{Average Speed} = \\frac{\\text{Distance}}{\\text{Time}}\$** with the rounded time **$mixedQuarterPlain** (**${fmtDouble(roundedHours, decimals: 2)} h**) and rounding to **1 s.f.**:',
          mathLinesLaTeX: [
            '\\text{Average Speed} = \\frac{$dStr\\text{ km}}{${fmtDouble(roundedHours, decimals: 2)}\\text{ h}} = ${fmtDouble(exactSpeed, decimals: 4)}\\text{ km/h}',
            '\\therefore \\; \\text{Average Speed} = \\mathbf{$speed1Sf\\text{ km/h}} \\quad (\\text{to } 1\\text{ s.f.})',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Journey Speed: } \\text{(a) Time} = \\mathbf{$mixedQuarterTex}, \\quad \\text{(b) Speed} = \\mathbf{$speed1Sf\\text{ km/h}} \\; (1\\text{ s.f.})';

      return DegreeOfAccuracyResult(
        toolMode: 1,
        ruleRecallTitle: 'Exercise 4c Q1: ¼ Hour = 15 Minutes — Round Time First, Then Divide Distance by Time!',
        ruleRecallBody:
        'Converting **${hrs} h ${mins} min ${fmtDouble(secs, group: false)} s** to **${fmtDouble(totalMinutes, decimals: 2)} min** makes it easy to see it is closest to **${quarterSteps * 15} min = $mixedQuarterPlain**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          '(a) Time (Nearest ¼ h)': '\\mathbf{$mixedQuarterTex} \\; (${fmtDouble(roundedHours, decimals: 2)}\\text{ h})',
          'Unrounded Speed': '${fmtDouble(exactSpeed, decimals: 2)}\\text{ km/h}',
          '(b) Speed (to 1 s.f.)': '\\mathbf{$speed1Sf\\text{ km/h}}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\text{(a) } \\mathbf{$mixedQuarterTex}, \\qquad \\text{(b) } \\mathbf{$speed1Sf\\text{ km/h}} \\; (\\text{to } 1\\text{ s.f.})',
        ]),
        steps: steps,
        canvasData: DegreeOfAccuracyCanvasData(
          totalSteps: steps.length,
          visualKind: DegreeOfAccuracyVisualKind.accuracyPipelineBoard,
          input1Summary: 'Distance = $dStr km',
          input2Summary: 'Time ≈ $mixedQuarterPlain (${fmtDouble(roundedHours, decimals: 2)} h)',
          limitingSfBadge: 'Part (b) Target Accuracy = 1 s.f.',
          unroundedValuePlain: '${fmtDouble(exactSpeed, decimals: 2)} km/h',
          finalRoundedPlain: '$speed1Sf km/h (to 1 s.f.)',
          roughEstimatePlain: 'Quarter-hour steps: ${quarterSteps * 15} min = $mixedQuarterPlain',
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '\\frac{$dStr\\text{ km}}{${fmtDouble(roundedHours, decimals: 2)}\\text{ h}} = ${fmtDouble(exactSpeed, decimals: 2)}\\text{ km/h} \\longrightarrow \\mathbf{$speed1Sf\\text{ km/h}}',
          card1Title: '(a) Rounded Time',
          card1LaTeX: '\\mathbf{$mixedQuarterTex}',
          card2Title: 'Exact Speed',
          card2LaTeX: '${fmtDouble(exactSpeed, decimals: 2)}\\text{ km/h}',
          card3Title: '(b) Speed (1 s.f.)',
          card3LaTeX: '\\mathbf{$speed1Sf\\text{ km/h}}',
          bottomSummaryLaTeX:
          '\\text{(a) } \\mathbf{$mixedQuarterTex} \\quad | \\quad \\text{(b) } \\mathbf{$speed1Sf\\text{ km/h}}',
        ),
      );
    }

    // SubOption 1: Exercise 4c Q8 (Aircraft 5,000 km to 1 s.f. in 6 h to nearest hour -> Estimate speed & bounds)
    final String dStr = _sanitizeNumStr(p1Raw, 'Distance (km)');
    final String uDStr =
    p2Raw.trim().isEmpty ? '1000' : _sanitizeNumStr(p2Raw, 'Distance Rounding Unit u_D');
    final String tStr = _sanitizeNumStr(p3Raw, 'Time (hours)');
    final String uTStr =
    p4Raw.trim().isEmpty ? '1' : _sanitizeNumStr(p4Raw, 'Time Rounding Unit u_T');

    final double d = double.parse(dStr);
    final double uD = double.parse(uDStr);
    final double t = double.parse(tStr);
    final double uT = double.parse(uTStr);

    if (d <= 0 || t <= 0 || uD <= 0 || uT <= 0) {
      throw const FormatException('Distance, time, and rounding units must be greater than 0.');
    }

    final int sfD = countSigFigs(dStr);
    final int sfT = countSigFigs(tStr);
    final int targetSf = math.min(sfD, sfT);

    final double dMin = d - uD / 2.0;
    final double dMax = d + uD / 2.0;
    final double tMin = t - uT / 2.0;
    final double tMax = t + uT / 2.0;

    if (tMin <= 0) {
      throw const FormatException('Lower bound of time must be greater than 0.');
    }

    final double centralSpeed = d / t;
    final String centralSpeedRounded = roundToSigFigs(centralSpeed, targetSf);
    final double minSpeed = dMin / tMax;
    final double maxSpeed = dMax / tMin;

    final List<String> given = [
      'Distance: D = ${formatReadableStr(dStr)} km (rounding unit u_D = ${formatReadableStr(uDStr)} km → $sfD s.f.)',
      'Time: T = $tStr hours (rounding unit u_T = $uTStr h → $sfT s.f.)',
      'Appropriate central accuracy = min($sfD s.f., $sfT s.f.) = $targetSf s.f.',
    ];

    final List<DegreeOfAccuracyStep> steps = [
      DegreeOfAccuracyStep(
        stepNumber: 1,
        ruleUsed: 'Central Speed Estimate = D ÷ T Rounded to $targetSf s.f.',
        title: 'Step 1: Estimate Speed = **\$\\frac{${formatReadableStr(dStr)}}{${tStr}} = ${fmtDouble(centralSpeed, decimals: 2)}\\text{ km/h}\$** → **$centralSpeedRounded km/h** (to $targetSf s.f.)!',
        description:
        '• Divide the given distance by the given time, then round to **$targetSf s.f.** (matching the least accurate input):',
        mathLinesLaTeX: [
          '\\text{Estimated Speed} = \\frac{${formatReadableStr(dStr)}\\text{ km}}{$tStr\\text{ h}} = ${fmtDouble(centralSpeed, decimals: 2)}\\text{ km/h} = \\mathbf{$centralSpeedRounded\\text{ km/h}} \\quad (\\text{to } $targetSf\\text{ s.f.})',
        ],
        isRuleRecall: true,
      ),
      DegreeOfAccuracyStep(
        stepNumber: 2,
        ruleUsed: 'Quotient Bounds Rule: Max Speed = D_max ÷ T_min; Min Speed = D_min ÷ T_max',
        title: 'Step 2: True Speed Range = **${fmtDouble(minSpeed, decimals: 2)} km/h to ${fmtDouble(maxSpeed, decimals: 2)} km/h** ✓!',
        description:
        '• **Quotient Bounds Principle:** A fraction is largest when the numerator is **largest** and denominator is **smallest**, and smallest when numerator is **smallest** and denominator is **largest**:',
        mathLinesLaTeX: [
          '${formatReadableStr(fmtDouble(dMin, group: false))}\\text{ km} \\le D < ${formatReadableStr(fmtDouble(dMax, group: false))}\\text{ km}, \\qquad ${fmtDouble(tMin)}\\text{ h} \\le T < ${fmtDouble(tMax)}\\text{ h}',
          '\\text{Minimum Speed} = \\frac{${formatReadableStr(fmtDouble(dMin, group: false))}}{${fmtDouble(tMax)}} = \\mathbf{${fmtDouble(minSpeed, decimals: 2)}\\text{ km/h}}',
          '\\text{Maximum Speed} = \\frac{${formatReadableStr(fmtDouble(dMax, group: false))}}{${fmtDouble(tMin)}} = \\mathbf{${fmtDouble(maxSpeed, decimals: 2)}\\text{ km/h}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Aircraft Speed Estimate: } \\frac{${formatReadableStr(dStr)}}{$tStr} \\approx \\mathbf{$centralSpeedRounded\\text{ km/h}} \\; ($targetSf\\text{ s.f.})';

    return DegreeOfAccuracyResult(
      toolMode: 1,
      ruleRecallTitle: 'Exercise 4c Q8: Rounded Inputs Give 800 km/h (1 s.f.), Lying Between 692 km/h & 1,000 km/h!',
      ruleRecallBody:
      'When dividing two rounded measurements, the central estimate matches **$targetSf s.f.** (**$centralSpeedRounded km/h**), while the true speed spans **\$\\frac{D_{\\min}}{T_{\\max}}\$** to **\$\\frac{D_{\\max}}{T_{\\min}}\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Estimated Speed ($targetSf s.f.)': '\\mathbf{$centralSpeedRounded\\text{ km/h}}',
        'Minimum Possible Speed': '${fmtDouble(minSpeed, decimals: 2)}\\text{ km/h}',
        'Maximum Possible Speed': '${fmtDouble(maxSpeed, decimals: 2)}\\text{ km/h}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\text{Estimated Speed} = \\mathbf{$centralSpeedRounded\\text{ km/h}} \\quad (\\text{Range: } ${fmtDouble(minSpeed, decimals: 2)} \\text{ to } ${fmtDouble(maxSpeed, decimals: 2)}\\text{ km/h})',
      ]),
      steps: steps,
      canvasData: DegreeOfAccuracyCanvasData(
        totalSteps: steps.length,
        visualKind: DegreeOfAccuracyVisualKind.accuracyPipelineBoard,
        input1Summary: 'D = ${formatReadableStr(dStr)} km ($sfD s.f.)',
        input2Summary: 'T = $tStr h ($sfT s.f.)',
        limitingSfBadge: 'Central Accuracy = min($sfD, $sfT) = $targetSf s.f.',
        unroundedValuePlain: '${fmtDouble(centralSpeed, decimals: 2)} km/h',
        finalRoundedPlain: '$centralSpeedRounded km/h (to $targetSf s.f.)',
        roughEstimatePlain:
        'Bounds: ${fmtDouble(minSpeed, decimals: 1)} to ${fmtDouble(maxSpeed, decimals: 1)} km/h',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Central: } \\mathbf{$centralSpeedRounded\\text{ km/h}} \\quad | \\quad \\text{Bounds: } ${fmtDouble(minSpeed, decimals: 2)} \\text{ to } ${fmtDouble(maxSpeed, decimals: 2)}\\text{ km/h}',
        card1Title: 'Estimate ($targetSf s.f.)',
        card1LaTeX: '\\mathbf{$centralSpeedRounded\\text{ km/h}}',
        card2Title: 'Min Speed',
        card2LaTeX: fmtDouble(minSpeed, decimals: 2),
        card3Title: 'Max Speed',
        card3LaTeX: fmtDouble(maxSpeed, decimals: 2),
        bottomSummaryLaTeX:
        '\\therefore \\; \\text{Speed} = \\mathbf{$centralSpeedRounded\\text{ km/h}} \\; (\\text{to } $targetSf\\text{ s.f.})',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: SCIENTIFIC EXPRESSION EVALUATOR (EXERCISE 4c Q4 & Q5)
  // ===========================================================================

  static DegreeOfAccuracyResult _solveScientificExpression({
    required int exprType,
    required String aRaw,
    required String bOrPiRaw,
  }) {
    final int idx = exprType.clamp(0, expressionTypes.length - 1);
    final spec = expressionTypes[idx];
    final String aStr = _sanitizeNumStr(aRaw, 'Value of a');
    final double a = double.parse(aStr);
    if (a <= 0) {
      throw const FormatException('Value of a must be greater than 0.');
    }

    final int sfA = countSigFigs(aStr);
    double exactVal;
    double roughVal;
    int targetSf;
    String exprLaTeX;
    String subLaTeX;
    String roughLaTeX;
    String input2Desc;

    if (spec.usesPi) {
      final String piStr = bOrPiRaw.trim().isEmpty
          ? '3.142'
          : _sanitizeNumStr(bOrPiRaw, 'Value of π');
      final double pi = double.parse(piStr);
      if (pi <= 0) throw const FormatException('Value of π must be > 0.');
      final int sfPi = countSigFigs(piStr);
      // Note: exact integers like 3 in √3 or 28 in π/28 determine s.f. when given as data (Ex. 4c Q4d π/28 -> 2 s.f.),
      // whereas for √3 in Q4a textbook gives 4 s.f. matching π = 3.142.
      final double pi1 = round1SfDouble(pi);
      final double a1 = round1SfDouble(a);

      switch (idx) {
        case 0: // π * √a (Ex. 4c Q4a: π√3 with π = 3.142 -> 5.442 to 4 s.f.)
          targetSf = sfPi;
          final double sqrtA = math.sqrt(a);
          exactVal = pi * sqrtA;
          roughVal = pi1 * round1SfDouble(sqrtA);
          exprLaTeX = '\\pi\\sqrt{$aStr}';
          subLaTeX = '$piStr \\times \\sqrt{$aStr} = $piStr \\times ${fmtDouble(sqrtA, decimals: 6)} = ${fmtDouble(exactVal, decimals: 6)}';
          roughLaTeX = '${fmtDouble(pi1)} \\times ${fmtDouble(round1SfDouble(sqrtA))} = ${fmtDouble(roughVal)}';
          input2Desc = 'π = $piStr ($sfPi s.f.)';
          break;
        case 1: // 2π * a (Ex. 4c Q4b: 2π × 5.289 -> 33.24 to 4 s.f.)
          targetSf = math.min(sfPi, sfA);
          exactVal = 2.0 * pi * a;
          roughVal = 2.0 * pi1 * a1;
          exprLaTeX = '2\\pi \\times $aStr';
          subLaTeX = '2 \\times $piStr \\times $aStr = ${fmtDouble(exactVal, decimals: 6)}';
          roughLaTeX = '2 \\times ${fmtDouble(pi1)} \\times ${fmtDouble(a1)} = ${fmtDouble(roughVal)}';
          input2Desc = 'π = $piStr ($sfPi s.f.)';
          break;
        case 3: // π / a (Ex. 4c Q4d: π / 28 -> 0.11 to 2 s.f.)
        default:
          targetSf = math.min(sfPi, sfA);
          exactVal = pi / a;
          roughVal = pi1 / a1;
          exprLaTeX = '\\frac{\\pi}{$aStr}';
          subLaTeX = '\\frac{$piStr}{$aStr} = ${fmtDouble(exactVal, decimals: 6)}';
          roughLaTeX = '\\frac{${fmtDouble(pi1)}}{${fmtDouble(a1)}} = ${fmtDouble(roughVal)}';
          input2Desc = 'π = $piStr ($sfPi s.f.)';
          break;
      }
    } else if (!spec.needsB) {
      final double a1 = round1SfDouble(a);
      if (idx == 2) {
        // a³ (Ex. 4c Q4c: 2.41³ = 13.997521 -> 14.0 to 3 s.f.)
        targetSf = sfA;
        exactVal = a * a * a;
        roughVal = a1 * a1 * a1;
        exprLaTeX = '($aStr)^3';
        subLaTeX = '$aStr \\times $aStr \\times $aStr = ${fmtDouble(exactVal, decimals: 6)}';
        roughLaTeX = '${fmtDouble(a1)}^3 = ${fmtDouble(roughVal)}';
        input2Desc = 'Exponent = 3 (exact)';
      } else {
        // 1 / √a (Ex. 4c Q5a: 1 / √110 -> 0.095 to 2 s.f.)
        targetSf = sfA;
        final double sqrtA = math.sqrt(a);
        exactVal = 1.0 / sqrtA;
        roughVal = 1.0 / round1SfDouble(sqrtA);
        exprLaTeX = '\\frac{1}{\\sqrt{$aStr}}';
        subLaTeX = '\\frac{1}{\\sqrt{$aStr}} = \\frac{1}{${fmtDouble(sqrtA, decimals: 6)}} = ${fmtDouble(exactVal, decimals: 6)}';
        roughLaTeX = '\\frac{1}{${fmtDouble(round1SfDouble(sqrtA))}} = ${fmtDouble(roughVal)}';
        input2Desc = 'Numerator = 1 (exact)';
      }
    } else {
      final String bStr = _sanitizeNumStr(bOrPiRaw, 'Value of b');
      final double b = double.parse(bStr);
      if (b <= 0) throw const FormatException('Value of b must be > 0.');
      final int sfB = countSigFigs(bStr);
      targetSf = math.min(sfA, sfB);
      final double a1 = round1SfDouble(a);
      final double b1 = round1SfDouble(b);

      if (idx == 5) {
        // √a / b (Ex. 4c Q5b: √56 / 9 -> 0.8 to 1 s.f.)
        final double sqrtA = math.sqrt(a);
        exactVal = sqrtA / b;
        roughVal = round1SfDouble(sqrtA) / b1;
        exprLaTeX = '\\frac{\\sqrt{$aStr}}{$bStr}';
        subLaTeX = '\\frac{\\sqrt{$aStr}}{$bStr} = \\frac{${fmtDouble(sqrtA, decimals: 6)}}{$bStr} = ${fmtDouble(exactVal, decimals: 6)}';
        roughLaTeX = '\\frac{${fmtDouble(round1SfDouble(sqrtA))}}{${fmtDouble(b1)}} = ${fmtDouble(roughVal)}';
        input2Desc = 'b = $bStr ($sfB s.f.)';
      } else {
        // a / √b (Ex. 4c Q5c: 80 / √12.5 -> 20 to 1 s.f.)
        final double sqrtB = math.sqrt(b);
        exactVal = a / sqrtB;
        roughVal = a1 / round1SfDouble(sqrtB);
        exprLaTeX = '\\frac{$aStr}{\\sqrt{$bStr}}';
        subLaTeX = '\\frac{$aStr}{\\sqrt{$bStr}} = \\frac{$aStr}{${fmtDouble(sqrtB, decimals: 6)}} = ${fmtDouble(exactVal, decimals: 6)}';
        roughLaTeX = '\\frac{${fmtDouble(a1)}}{${fmtDouble(round1SfDouble(sqrtB))}} = ${fmtDouble(roughVal)}';
        input2Desc = 'b = $bStr ($sfB s.f.)';
      }
    }

    final String finalRoundedStr = roundToSigFigs(exactVal, targetSf);
    final String exactStr = fmtDouble(exactVal, decimals: 6);
    final String roughStr = fmtDouble(roughVal, decimals: 4);

    final List<String> given = [
      'Expression to evaluate: ${spec.label}',
      'Input a = $aStr ($sfA s.f.) and $input2Desc',
      'Appropriate final accuracy = $targetSf significant figure${targetSf == 1 ? "" : "s"}',
    ];

    final List<DegreeOfAccuracyStep> steps = [
      DegreeOfAccuracyStep(
        stepNumber: 1,
        ruleUsed: 'Evaluate Full Unrounded Expression First (No Premature Rounding!)',
        title: 'Step 1: Compute Full Value → **$exactStr**!',
        description:
        '• Keep full square-root / decimal precision during the intermediate calculation:',
        mathLinesLaTeX: [
          '$exprLaTeX = $subLaTeX',
        ],
        isRuleRecall: true,
      ),
      DegreeOfAccuracyStep(
        stepNumber: 2,
        ruleUsed: 'Round Final Result to $targetSf s.f. & Cross-Check with 1 s.f. Rough Estimate',
        title: 'Step 2: Round to **$targetSf s.f.** → **$finalRoundedStr** (Rough Estimate: **$roughStr**) ✓!',
        description:
        '• Matching the limiting significant figures (**$targetSf s.f.**) of the given data gives **$finalRoundedStr** (verified by the 1 s.f. rough check **$roughStr**):',
        mathLinesLaTeX: [
          '$exprLaTeX = \\mathbf{$finalRoundedStr} \\quad (\\text{to } $targetSf\\text{ s.f.})',
          '\\text{Rough check (1 s.f.): } $roughLaTeX \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Evaluate Expression: } $exprLaTeX = \\mathbf{$finalRoundedStr} \\; ($targetSf\\text{ s.f.})';

    return DegreeOfAccuracyResult(
      toolMode: 2,
      ruleRecallTitle: 'Exercise 4c Q4 & Q5: Final Answer Matches the Least s.f. of the Given Numbers!',
      ruleRecallBody:
      'Never round off intermediate square roots or products—compute **$exactStr** first, then round once at the end to **$targetSf s.f.** (**$finalRoundedStr**)!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Unrounded Value': exactStr,
        'Appropriate Accuracy': '$targetSf\\text{ s.f.}',
        'Final Rounded Result': '\\mathbf{$finalRoundedStr}',
        'Rough Check (1 s.f.)': roughStr,
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; $exprLaTeX = \\mathbf{$finalRoundedStr} \\quad (\\text{to } $targetSf\\text{ s.f.})',
      ]),
      steps: steps,
      canvasData: DegreeOfAccuracyCanvasData(
        totalSteps: steps.length,
        visualKind: DegreeOfAccuracyVisualKind.accuracyPipelineBoard,
        input1Summary: 'a = $aStr ($sfA s.f.)',
        input2Summary: input2Desc,
        limitingSfBadge: 'Final Accuracy = $targetSf s.f.',
        unroundedValuePlain: exactStr,
        finalRoundedPlain: '$finalRoundedStr (to $targetSf s.f.)',
        roughEstimatePlain: 'Rough (1 s.f.): $roughStr ✓',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '$exprLaTeX = $exactStr \\longrightarrow \\mathbf{$finalRoundedStr} \\; (\\text{to } $targetSf\\text{ s.f.})',
        card1Title: 'Accuracy',
        card1LaTeX: '$targetSf\\text{ s.f.}',
        card2Title: 'Unrounded',
        card2LaTeX: exactStr,
        card3Title: 'Final Result',
        card3LaTeX: '\\mathbf{$finalRoundedStr}',
        bottomSummaryLaTeX:
        '$exprLaTeX = \\mathbf{$finalRoundedStr} \\quad (\\text{to } $targetSf\\text{ s.f.})',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: STACK / PILE THICKNESS BOUNDS PROPAGATION (EXERCISE 4c Q6)
  // ===========================================================================

  static DegreeOfAccuracyResult _solveStackPileBounds({
    required String thickRaw,
    required String unitStepRaw,
    required String sheetCountRaw,
    required String pileHeightCmRaw,
  }) {
    final String tStr = _sanitizeNumStr(thickRaw, 'Thickness of 1 Sheet (mm)');
    final String uStr =
    unitStepRaw.trim().isEmpty ? '0.1' : _sanitizeNumStr(unitStepRaw, 'Rounding Unit u (mm)');
    final String nStr = _sanitizeNumStr(sheetCountRaw, 'Number of Sheets (N)');
    final String hCmStr = _sanitizeNumStr(pileHeightCmRaw, 'Target Pile Height (cm)');

    final double t = double.parse(tStr);
    final double u = double.parse(uStr);
    final double n = double.parse(nStr);
    final double hCm = double.parse(hCmStr);

    if (t <= 0 || u <= 0 || n <= 0 || hCm <= 0) {
      throw const FormatException('All measurements and sheet counts must be greater than 0.');
    }

    final double halfU = u / 2.0;
    final double tMin = t - halfU;
    final double tMax = t + halfU;
    if (tMin <= 0) {
      throw const FormatException(
        'The rounding unit u is too large relative to the sheet thickness (lower bound must be > 0).',
      );
    }

    // Part (a): Range of height of N sheets
    final double hMinMm = n * tMin;
    final double hMaxMm = n * tMax;
    final double hMinCm = hMinMm / 10.0;
    final double hMaxCm = hMaxMm / 10.0;

    // Part (b): Max and Min number of sheets in a pile of hCm cm (= hMm mm)
    final double hMm = hCm * 10.0;
    final double maxSheetsExact = hMm / tMin;
    final double minSheetsExact = hMm / tMax;
    final int maxSheetsWhole = maxSheetsExact.floor();
    final int minSheetsWhole = minSheetsExact.ceil();

    final List<String> given = [
      'Thickness of 1 sheet of cardboard: t = $tStr mm (rounded to nearest $uStr mm → error = ±${fmtDouble(halfU, decimals: 4)} mm)',
      'Part (a): Find range of height for ${fmtDouble(n)} sheets',
      'Part (b): Find maximum and minimum number of sheets in a pile $hCmStr cm (= ${fmtDouble(hMm)} mm) high',
    ];

    final List<DegreeOfAccuracyStep> steps = [
      DegreeOfAccuracyStep(
        stepNumber: 1,
        ruleUsed: 'Bounds of Single Sheet Thickness: t − u/2 ≤ t_actual < t + u/2',
        title: 'Step 1: Find Thickness Bounds of 1 Sheet → **${fmtDouble(tMin, decimals: 4)} mm to ${fmtDouble(tMax, decimals: 4)} mm**!',
        description:
        '• Because **$tStr mm** is rounded to the nearest **$uStr mm**, the maximum error per sheet is **\$\\pm\\frac{$uStr}{2} = \\pm ${fmtDouble(halfU, decimals: 4)}\\text{ mm}\$**:',
        mathLinesLaTeX: [
          't_{\\min} = $tStr - ${fmtDouble(halfU, decimals: 4)} = \\mathbf{${fmtDouble(tMin, decimals: 4)}\\text{ mm}}',
          't_{\\max} = $tStr + ${fmtDouble(halfU, decimals: 4)} = \\mathbf{${fmtDouble(tMax, decimals: 4)}\\text{ mm}}',
        ],
        isRuleRecall: true,
      ),
      DegreeOfAccuracyStep(
        stepNumber: 2,
        ruleUsed: 'Part (a): Multiply Sheet Bounds by N = ${fmtDouble(n)} Sheets',
        title: 'Step 2 (Part a): Height of **${fmtDouble(n)}** Sheets Lies Between **${fmtDouble(hMinMm, decimals: 2)} mm** and **${fmtDouble(hMaxMm, decimals: 2)} mm**!',
        description:
        '• Multiply the minimum and maximum single-sheet thickness by **${fmtDouble(n)}** (and convert to cm by dividing by 10):',
        mathLinesLaTeX: [
          '\\text{Minimum height} = ${fmtDouble(n)} \\times ${fmtDouble(tMin, decimals: 4)} = \\mathbf{${fmtDouble(hMinMm, decimals: 2)}\\text{ mm}} \\; (${fmtDouble(hMinCm, decimals: 3)}\\text{ cm})',
          '\\text{Maximum height} = ${fmtDouble(n)} \\times ${fmtDouble(tMax, decimals: 4)} = \\mathbf{${fmtDouble(hMaxMm, decimals: 2)}\\text{ mm}} \\; (${fmtDouble(hMaxCm, decimals: 3)}\\text{ cm})',
        ],
      ),
      DegreeOfAccuracyStep(
        stepNumber: 3,
        ruleUsed: 'Part (b): Max Sheets = Pile ÷ t_min (Thin Sheets); Min Sheets = Pile ÷ t_max (Thick Sheets)',
        title: 'Step 3 (Part b): Maximum = **$maxSheetsWhole sheets**, Minimum = **$minSheetsWhole sheets** ✓!',
        description:
        '• First convert **$hCmStr cm** into millimetres: **\$$hCmStr \\times 10 = ${fmtDouble(hMm)}\\text{ mm}\$**.\n'
            '• **Maximum sheets** occurs when each sheet is as **thin** as possible (**${fmtDouble(tMin, decimals: 4)} mm**): **\$\\frac{${fmtDouble(hMm)}}{${fmtDouble(tMin, decimals: 4)}} = ${fmtDouble(maxSheetsExact, decimals: 2)} \\implies \\mathbf{$maxSheetsWhole\\text{ sheets}}\$** *(round down so height does not exceed ${fmtDouble(hMm)} mm)*.\n'
            '• **Minimum sheets** occurs when each sheet is as **thick** as possible (**${fmtDouble(tMax, decimals: 4)} mm**): **\$\\frac{${fmtDouble(hMm)}}{${fmtDouble(tMax, decimals: 4)}} = ${fmtDouble(minSheetsExact, decimals: 2)} \\implies \\mathbf{$minSheetsWhole\\text{ sheets}}\$** *(round up so pile reaches ${fmtDouble(hMm)} mm)*!',
        mathLinesLaTeX: [
          '\\text{Pile height in mm} = $hCmStr \\times 10 = \\mathbf{${fmtDouble(hMm)}\\text{ mm}}',
          '\\text{Max sheets} = \\frac{${fmtDouble(hMm)}}{${fmtDouble(tMin, decimals: 4)}} = ${fmtDouble(maxSheetsExact, decimals: 2)} \\implies \\mathbf{$maxSheetsWhole\\text{ sheets}}',
          '\\text{Min sheets} = \\frac{${fmtDouble(hMm)}}{${fmtDouble(tMax, decimals: 4)}} = ${fmtDouble(minSheetsExact, decimals: 2)} \\implies \\mathbf{$minSheetsWhole\\text{ sheets}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Cardboard Stack Bounds: } \\text{(a) } ${fmtDouble(hMinMm, decimals: 2)}\\text{ mm to } ${fmtDouble(hMaxMm, decimals: 2)}\\text{ mm}, \\quad \\text{(b) Max } \\mathbf{$maxSheetsWhole}, \\text{ Min } \\mathbf{$minSheetsWhole}';

    return DegreeOfAccuracyResult(
      toolMode: 3,
      ruleRecallTitle: 'Quotient Bounds Rule (Exercise 4c Q6): Divide by Thin Sheets for MAX Count, Thick Sheets for MIN Count!',
      ruleRecallBody:
      'Convert **$hCmStr cm** to **${fmtDouble(hMm)} mm** first so both heights share the exact same unit (**mm**)!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        '(a) Height Range (mm)': '\\mathbf{${fmtDouble(hMinMm, decimals: 2)}\\text{ mm to } ${fmtDouble(hMaxMm, decimals: 2)}\\text{ mm}}',
        '(a) Height Range (cm)': '${fmtDouble(hMinCm, decimals: 3)}\\text{ cm to } ${fmtDouble(hMaxCm, decimals: 3)}\\text{ cm}',
        '(b) Maximum Sheets': '\\mathbf{$maxSheetsWhole\\text{ sheets}}',
        '(b) Minimum Sheets': '\\mathbf{$minSheetsWhole\\text{ sheets}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\text{(a) } ${fmtDouble(hMinMm, decimals: 2)}\\text{ mm to } ${fmtDouble(hMaxMm, decimals: 2)}\\text{ mm}, \\qquad \\text{(b) Max } = \\mathbf{$maxSheetsWhole\\text{ sheets}}, \\; \\text{Min } = \\mathbf{$minSheetsWhole\\text{ sheets}}',
      ]),
      steps: steps,
      canvasData: DegreeOfAccuracyCanvasData(
        totalSteps: steps.length,
        visualKind: DegreeOfAccuracyVisualKind.stackPileBoundsBoard,
        unitThicknessRangePlain:
        '${fmtDouble(tMin, decimals: 4)} mm ≤ t < ${fmtDouble(tMax, decimals: 4)} mm',
        minHeightLabel: 'Min Height: ${fmtDouble(hMinMm, decimals: 2)} mm',
        maxHeightLabel: 'Max Height: ${fmtDouble(hMaxMm, decimals: 2)} mm',
        maxCountLabel: 'Max Sheets (÷ ${fmtDouble(tMin, decimals: 4)}): $maxSheetsWhole',
        minCountLabel: 'Min Sheets (÷ ${fmtDouble(tMax, decimals: 4)}): $minSheetsWhole',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Sheet Bounds: } [${fmtDouble(tMin, decimals: 4)}, \\; ${fmtDouble(tMax, decimals: 4)})\\text{ mm} \\quad | \\quad \\text{Pile} = ${fmtDouble(hMm)}\\text{ mm}',
        card1Title: '(a) Height Range',
        card1LaTeX: '${fmtDouble(hMinMm, decimals: 1)}–${fmtDouble(hMaxMm, decimals: 1)}\\text{ mm}',
        card2Title: '(b) Max Sheets',
        card2LaTeX: '\\mathbf{$maxSheetsWhole}',
        card3Title: '(b) Min Sheets',
        card3LaTeX: '\\mathbf{$minSheetsWhole}',
        bottomSummaryLaTeX:
        '\\text{(a) } ${fmtDouble(hMinMm, decimals: 2)}\\text{–}${fmtDouble(hMaxMm, decimals: 2)}\\text{ mm} \\quad | \\quad \\text{(b) Max } \\mathbf{$maxSheetsWhole}, \\text{ Min } \\mathbf{$minSheetsWhole}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: CHAPTER 4 MASTER SUMMARY REFERENCE (TEXTBOOK PAGE 47)
  // ===========================================================================

  static DegreeOfAccuracyResult _solveChapter4MasterSummary() {
    const List<String> given = [
      'Complete Chapter 4 Master Reference: Numerical Processes (2) — Approximation and Errors (Sections 4.1–4.3)',
    ];

    const List<DegreeOfAccuracyStep> steps = [
      DegreeOfAccuracyStep(
        stepNumber: 1,
        ruleUsed: 'Summary Rules 1 & 2 — Rounding Off & Place Significance',
        title: '1. Round Down (0–4) vs. Round Up (5–9) & Digit Significance by Position!',
        description:
        '• **Rule 1:** When rounding off, round down the digits **0, 1, 2, 3, 4** and round up (**+1**) the digits **5, 6, 7, 8, 9**.\n'
            '• **Rule 2:** The significance of a digit depends on its position (leading zeros before the first non-zero digit are NOT significant; zeros between non-zero digits ARE significant).',
        mathLinesLaTeX: [
          '163.864 = 163.9 \\; (1\\text{ d.p.}), \\qquad 0.002487 = 0.0025 \\; (2\\text{ s.f.})',
        ],
        isRuleRecall: true,
      ),
      DegreeOfAccuracyStep(
        stepNumber: 2,
        ruleUsed: 'Summary Rule 3 — Order of Magnitude Rough Estimation',
        title: '2. Round Every Number to 1 Significant Figure to Check Order of Magnitude!',
        description:
        '• To find the **order of magnitude** of a calculation and catch calculator/decimal errors, use values rounded off to **one significant figure (1 s.f.)**.',
        mathLinesLaTeX: [
          '\\frac{1.386 \\times 0.0894}{15.67} \\approx \\frac{1 \\times 0.09}{20} = 0.0045 \\; (\\text{Order } 10^{-3})',
        ],
      ),
      DegreeOfAccuracyStep(
        stepNumber: 3,
        ruleUsed: 'Summary Rules 4 & 5 — The Two Percentage Error Formulas',
        title: '3. Divide by **Measurement** (Unknown True) vs. **True Value** (Known True)!',
        description:
        '• **Rule 4 (In measurements where true value is unknown):** **\$\\text{Percentage Error} = \\frac{\\text{error}}{\\text{measurement}} \\times 100\\%\$**.\n'
            '• **Rule 5 (If the true value is known):** **\$\\text{Percentage Error} = \\frac{\\text{error}}{\\text{true value}} \\times 100\\%\$**.',
        mathLinesLaTeX: [
          '\\text{Unknown True: } \\pm\\frac{\\text{error}}{\\text{measurement}} \\times 100\\%, \\qquad \\text{Known True: } \\frac{\\text{error}}{\\text{true value}} \\times 100\\%',
        ],
      ),
      DegreeOfAccuracyStep(
        stepNumber: 4,
        ruleUsed: 'Summary Rule 6 — Degree of Accuracy in Multi-Step Calculations',
        title: '4. Never Round Intermediate Steps & Match the Least s.f. of the Given Data ✓!',
        description:
        '• Keep full unrounded digits during intermediate stages, and in general **do not give the final result of a calculation to more significant figures than those given in the initial data**!',
        mathLinesLaTeX: [
          '\\text{Circle } (r = 3.5\\text{ cm, 2 s.f.}): \\; 3.14 \\times 3.5^2 = 38.465 \\longrightarrow \\mathbf{38\\text{ cm}^2} \\; (\\text{to } 2\\text{ s.f.}) \\; \\checkmark',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Chapter 4 Master Summary: } \\text{All 6 Approximation \\& Error Rules (Page 47)}';

    return DegreeOfAccuracyResult(
      toolMode: 4,
      ruleRecallTitle: 'SS2 Chapter 4 Complete! Master All 6 Rules of Approximation & Errors!',
      ruleRecallBody:
      'Rounding off, significant figures, 1 s.f. order-of-magnitude checks, both percentage error formulas, and appropriate degree of accuracy all work together!',
      givenSummaryItems: given,
      finalAnswersLaTeX: const {
        'Rounding': '0\\text{–}4 \\downarrow, \\; 5\\text{–}9 \\uparrow',
        'Rough Check': '\\text{Round inputs to } 1\\text{ s.f.}',
        '% Error (Meas.)': '\\frac{\\text{error}}{\\text{measurement}} \\times 100\\%',
        '% Error (True)': '\\frac{\\text{error}}{\\text{true value}} \\times 100\\%',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, const [
        '\\text{SS2 Chapter 4: Numerical Processes (2) — Approximation and Errors Complete } \\checkmark',
      ]),
      steps: steps,
      canvasData: const DegreeOfAccuracyCanvasData(
        totalSteps: 4,
        visualKind: DegreeOfAccuracyVisualKind.accuracyPipelineBoard,
        input1Summary: '1. Keep Full Intermediate Precision',
        input2Summary: '2. Count Input s.f. (Min s.f. Wins)',
        limitingSfBadge: 'Never exceed the least s.f. of the initial data!',
        unroundedValuePlain: '38.465 cm² (unrounded)',
        finalRoundedPlain: '38 cm² (2 s.f. final)',
        roughEstimatePlain: '1 s.f. Rough Estimate: 3 × 4² = 48 cm² ✓',
        stage1HighlightSteps: [1],
        stage2HighlightSteps: [2, 3],
        stage3HighlightSteps: [4],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Rounding } | \\text{ Sig. Figs } | \\text{ 1 s.f. Estimate } | \\text{ Percentage Error } | \\text{ Degree of Accuracy}',
        card1Title: 'Rough Check',
        card1LaTeX: '1\\text{ s.f.}',
        card2Title: 'Intermediate',
        card2LaTeX: '\\text{Unrounded}',
        card3Title: 'Final Answer',
        card3LaTeX: '\\le \\min(\\text{input s.f.})',
        bottomSummaryLaTeX:
        '\\text{Do not give final results to more s.f. than those given in the initial data!}',
      ),
    );
  }
}