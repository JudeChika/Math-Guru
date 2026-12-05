import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'the_sine_rule_models.dart';

class SineRuleLogic {
  static const double _eps = 1e-9;
  static const double _degToRad = math.pi / 180.0;
  static const double _radToDeg = 180.0 / math.pi;

  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 5.2 & Exercise 5b)
  // ===========================================================================
  static const List<SineRulePreset> examPresets = [
    // Worked Examples 3, 4 & 5 + Formal Proof
    SineRulePreset(
      chipLabel: "Example 3: B = 39°, C = 82°, a = 6.73 cm → c = 7.78 cm",
      toolMode: 0,
      subOption: 0,
      triangleLetters: 'ABC',
      p1: "39",
      p2: "82",
      p3: "6.73",
      unit: "cm",
    ),
    SineRulePreset(
      chipLabel: "Example 4: C = 116°, c = 17.7 cm, a = 12.5 cm → A = 39.4°, B = 24.6°",
      toolMode: 1,
      subOption: 0,
      triangleLetters: 'ABC',
      p1: "116",
      p2: "17.7",
      p3: "12.5",
      unit: "cm",
    ),
    SineRulePreset(
      chipLabel: "Example 5: B = 63°18', b = 9.5 cm, a = 7.1 cm (Solve Completely)",
      toolMode: 1,
      subOption: 0,
      triangleLetters: 'ABC',
      p1: "63°18'",
      p2: "9.5",
      p3: "7.1",
      unit: "cm",
    ),
    SineRulePreset(
      chipLabel: "Formal Proof: a/sin A = b/sin B = c/sin C (Acute & Obtuse, p. 51)",
      toolMode: 3,
    ),

    // Exercise 5b Q1–Q12 & WAEC Practice Variations
    SineRulePreset(
      chipLabel: "Ex. 5b Q1: A = 29°, B = 36°, b = 15.8 cm → a = 13.0 cm",
      toolMode: 0,
      subOption: 1,
      triangleLetters: 'ABC',
      p1: "29",
      p2: "36",
      p3: "15.8",
      unit: "cm",
    ),
    SineRulePreset(
      chipLabel: "Ex. 5b Q3: B = 104.3°, C = 31.3°, a = 29.0 cm → c = 21.5 cm",
      toolMode: 0,
      subOption: 0,
      triangleLetters: 'ABC',
      p1: "104.3",
      p2: "31.3",
      p3: "29.0",
      unit: "cm",
    ),
    SineRulePreset(
      chipLabel: "Ex. 5b Q4: △PQR, P = 83°, p = 285 m, r = 216 m → R = 48.8°",
      toolMode: 1,
      subOption: 0,
      triangleLetters: 'PQR',
      p1: "83",
      p2: "285",
      p3: "216",
      unit: "m",
    ),
    SineRulePreset(
      chipLabel: "Ex. 5b Q6: A = 115°, a = 65 m, b = 32 m (Solve Completely)",
      toolMode: 1,
      subOption: 0,
      triangleLetters: 'ABC',
      p1: "115",
      p2: "65",
      p3: "32",
      unit: "m",
    ),
    SineRulePreset(
      chipLabel: "Ex. 5b Q8: △XYZ, Y = 29.8°, Z = 51.4°, x = 19.6 cm",
      toolMode: 0,
      subOption: 0,
      triangleLetters: 'XYZ',
      p1: "29.8",
      p2: "51.4",
      p3: "19.6",
      unit: "cm",
    ),
    SineRulePreset(
      chipLabel: "Ex. 5b Q9: A = 38°18', a = 252 m, b = 198 m (Solve Completely)",
      toolMode: 1,
      subOption: 0,
      triangleLetters: 'ABC',
      p1: "38°18'",
      p2: "252",
      p3: "198",
      unit: "m",
    ),
    SineRulePreset(
      chipLabel: "Ex. 5b Q11 (WAEC): B = 115.6°, b = 14.35 cm, a = 7.82 cm",
      toolMode: 1,
      subOption: 0,
      triangleLetters: 'ABC',
      p1: "115.6",
      p2: "14.35",
      p3: "7.82",
      unit: "cm",
    ),
    SineRulePreset(
      chipLabel: "Ex. 5b Q12 (WAEC): B = 101°15', b = 17.23 cm, c = 10.86 cm",
      toolMode: 1,
      subOption: 0,
      triangleLetters: 'ABC',
      p1: "101°15'",
      p2: "17.23",
      p3: "10.86",
      unit: "cm",
    ),
    SineRulePreset(
      chipLabel: "Ambiguous Case (2 Triangles!): A = 30°, a = 7 cm, b = 10 cm",
      toolMode: 1,
      subOption: 0,
      triangleLetters: 'ABC',
      p1: "30",
      p2: "7",
      p3: "10",
      unit: "cm",
    ),
    SineRulePreset(
      chipLabel: "Decision Guide: When to Use Sine Rule vs. Cosine Rule",
      toolMode: 4,
    ),
  ];

  // ===========================================================================
  // PARSING (DECIMAL DEGREES & DEGREES/MINUTES D°M') + FORMATTING HELPERS
  // ===========================================================================

  /// Parses an angle input supporting BOTH decimal degrees (`63.3`, `116°`)
  /// AND degrees & minutes (`63°18'`, `101° 15'`, `38 18`, `63d18m`).
  static _ParsedAngle _parseAngleInput(String raw, String fieldName) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('−', '-')
        .replaceAll('’', '\'')
        .replaceAll('′', '\'')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter an angle for $fieldName.');
    }

    // 1. Check degrees & minutes pattern: e.g. "63°18'", "63° 18", "63d18m", "63 18"
    final RegExp dmsReg = RegExp(
      r"^(\d+)\s*(?:°|deg|d|\s)\s*(\d+(?:\.\d+)?)\s*(?:'|m|min)?$",
      caseSensitive: false,
    );
    final RegExpMatch? dm = dmsReg.firstMatch(s);
    if (dm != null) {
      final int d = int.parse(dm.group(1)!);
      final double m = double.parse(dm.group(2)!);
      if (m < 0 || m >= 60) {
        throw FormatException(
          'Minutes in $fieldName must be between 0\' and 59.9\' (you entered $m\').',
        );
      }
      final double dec = d + (m / 60.0);
      if (dec <= 0 || dec >= 180) {
        throw FormatException(
          '$fieldName must be strictly between 0° and 180° (you entered $raw).',
        );
      }
      final String mFmt = fmt(m, decimals: 1);
      final String fracDegStr = fmt(m / 60.0, decimals: 4);
      final String decStr = fmt(dec, decimals: 4);
      return _ParsedAngle(
        degrees: dec,
        wasDms: true,
        origLaTeX: '$d^\\circ $mFmt\'',
        origPlain: '$d°$mFmt\'',
        conversionLaTeX:
        '$d^\\circ $mFmt\' = $d^\\circ + \\frac{$mFmt}{60}^\\circ = $d^\\circ + $fracDegStr^\\circ = \\mathbf{$decStr^\\circ}',
      );
    }

    // 2. Standard decimal degrees (with optional ° symbol)
    final String cleaned =
    s.replaceAll('°', '').replaceAll('deg', '').replaceAll(' ', '');
    final double? val = double.tryParse(cleaned);
    if (val == null || val.isNaN || val.isInfinite) {
      throw FormatException(
        '"$raw" is not a valid angle for $fieldName. Enter degrees like 63.3 or degrees & minutes like 63°18\'.',
      );
    }
    if (val <= 0 || val >= 180) {
      throw FormatException(
        'Triangle angle $fieldName must be strictly between 0° and 180° (you entered ${fmt(val)}°).',
      );
    }
    return _ParsedAngle(
      degrees: val,
      wasDms: false,
      origLaTeX: '${fmt(val, decimals: 2)}^\\circ',
      origPlain: '${fmt(val, decimals: 2)}°',
    );
  }

  static double _parsePositiveSide(String raw, String fieldName) {
    final String cleaned = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll('cm', '')
        .replaceAll('m', '')
        .replaceAll('km', '')
        .replaceAll(' ', '')
        .trim();
    if (cleaned.isEmpty) {
      throw FormatException('Please enter a length for $fieldName.');
    }
    final double? val = double.tryParse(cleaned);
    if (val == null || val.isNaN || val.isInfinite || val <= 0) {
      throw FormatException('$fieldName must be a positive number > 0.');
    }
    return val;
  }

  static ({String v1, String v2, String v3, String s1, String s2, String s3})
  _resolveLetters(String letters) {
    final String upper = letters.trim().toUpperCase();
    if (upper == 'PQR') {
      return (v1: 'P', v2: 'Q', v3: 'R', s1: 'p', s2: 'q', s3: 'r');
    }
    if (upper == 'XYZ') {
      return (v1: 'X', v2: 'Y', v3: 'Z', s1: 'x', s2: 'y', s3: 'z');
    }
    return (v1: 'A', v2: 'B', v3: 'C', s1: 'a', s2: 'b', s3: 'c');
  }

  static String fmt(double value, {int decimals = 2}) {
    if (value.isNaN || value.isInfinite) return '0';
    if (value.abs() < 1e-10) return '0';
    if ((value - value.roundToDouble()).abs() < 1e-7) {
      return value.round().toString();
    }
    String fixed = value.toStringAsFixed(decimals);
    if (fixed.contains('.')) {
      fixed = fixed.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return fixed;
  }

  /// Formats a side length to 3 significant figures (matching textbook p. 53 guidance!).
  static String fmt3Sf(double val) {
    if (val.isNaN || val.isInfinite || val.abs() < 1e-12) return '0';
    final double absVal = val.abs();
    final int mag = (math.log(absVal) / math.ln10).floor();
    final int dec = math.max(0, 2 - mag);
    return val.toStringAsFixed(dec);
  }

  static String fmtSin4(double deg) => math.sin(deg * _degToRad).toStringAsFixed(4);

  static String fmtDeg1(double deg) {
    if ((deg - deg.roundToDouble()).abs() < 1e-6) return '${deg.round()}°';
    return '${deg.toStringAsFixed(1)}°';
  }

  static String fmtDeg1LaTeX(double deg) {
    if ((deg - deg.roundToDouble()).abs() < 1e-6) return '${deg.round()}^\\circ';
    return '${deg.toStringAsFixed(1)}^\\circ';
  }

  static String toDmsLaTeX(double deg) {
    final double absDeg = deg.abs();
    int d = absDeg.floor();
    int m = ((absDeg - d) * 60.0).round();
    if (m == 60) {
      d += 1;
      m = 0;
    }
    return '$d^\\circ ${m.toString().padLeft(2, '0')}\'';
  }

  static String toDmsPlain(double deg) {
    final double absDeg = deg.abs();
    int d = absDeg.floor();
    int m = ((absDeg - d) * 60.0).round();
    if (m == 60) {
      d += 1;
      m = 0;
    }
    return '$d°${m.toString().padLeft(2, '0')}\'';
  }

  /// Shows the acute supplement identity whenever an angle is obtuse (> 90°),
  /// matching Example 4 (`sin 116° = sin(180° - 116°) = sin 64° = 0.8988`).
  static String _sinEvalWithObtuseNote(double deg) {
    final String degTex = '${fmt(deg, decimals: 2)}^\\circ';
    final String sinVal = fmtSin4(deg);
    if (deg > 90.0 + _eps) {
      final double supp = 180.0 - deg;
      return '\\sin $degTex = \\sin(180^\\circ - $degTex) = \\sin ${fmt(supp, decimals: 2)}^\\circ = $sinVal';
    }
    return '\\sin $degTex = $sinVal';
  }

  // ===========================================================================
  // LATEX ESCAPING & FULL-WORKING SECTION 3 PROTOCOL BUILDER
  // ===========================================================================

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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|✗|∴|±|°|△|∠)');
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
          case '✗':
            out.write(' \\times ');
            break;
          case '∴':
            out.write('\\therefore ');
            break;
          case '±':
            out.write(' \\pm ');
            break;
          case '°':
            out.write('^\\circ');
            break;
          case '△':
            out.write('\\triangle ');
            break;
          case '∠':
            out.write('\\angle ');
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
        .replaceAll('°', '^\\circ')
        .replaceAll('△', '\\triangle ')
        .replaceAll('∠', '\\angle ')
        .replaceAll('≤', ' \\le ')
        .replaceAll('≥', ' \\ge ')
        .replaceAll('≠', ' \\neq ');
  }

  static String _ruleReasonToLaTeX(String reason) {
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|✗|∴|±|°|△|∠)');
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
        case '✗':
          out.write(' \\times ');
          break;
        case '∴':
          out.write('\\therefore ');
          break;
        case '±':
          out.write(' \\pm ');
          break;
        case '°':
          out.write('^\\circ');
          break;
        case '△':
          out.write('\\triangle ');
          break;
        case '∠':
          out.write('\\angle ');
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
  /// line by line so young SS2 students follow every cross-multiplication cleanly.
  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<SineRuleStep> steps,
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

  static SineRuleResult solve({
    required int toolMode,
    int subOption = 0,
    String triangleLetters = 'ABC',
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String unitRaw = 'cm',
  }) {
    try {
      final String unit = unitRaw.trim().isEmpty ? 'cm' : unitRaw.trim();
      final letters = _resolveLetters(triangleLetters);
      switch (toolMode) {
        case 0:
          return _solveAasOrAsa(
            isOppositeSideGiven: subOption == 1,
            letters: letters,
            ang1Raw: p1Raw,
            ang2Raw: p2Raw,
            sideRaw: p3Raw,
            unit: unit,
          );
        case 1:
          return _solveSsa(
            letters: letters,
            knownAngRaw: p1Raw,
            oppSideRaw: p2Raw,
            otherSideRaw: p3Raw,
            unit: unit,
          );
        case 2:
          return _solveQuickSingleRatio(
            findAngle: subOption == 1,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            unit: unit,
          );
        case 3:
          return _solveFormalProof();
        case 4:
          return _solveDecisionGuide();
        default:
          return SineRuleResult.error(
            toolMode: toolMode,
            message: 'Unknown Sine Rule tool mode.',
          );
      }
    } catch (e) {
      return SineRuleResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: TWO ANGLES & ONE SIDE (AAS / ASA — EXAMPLE 3, EX. 5b Q1–3, Q7–8)
  // ===========================================================================

  static SineRuleResult _solveAasOrAsa({
    required bool isOppositeSideGiven, // false = ASA (Angles V2, V3 & included side s1); true = AAS (Angles V1, V2 & opposite side s2)
    required ({String v1, String v2, String v3, String s1, String s2, String s3})
    letters,
    required String ang1Raw,
    required String ang2Raw,
    required String sideRaw,
    required String unit,
  }) {
    final String v1 = letters.v1;
    final String v2 = letters.v2;
    final String v3 = letters.v3;
    final String s1 = letters.s1;
    final String s2 = letters.s2;
    final String s3 = letters.s3;

    // Map inputs cleanly:
    // If ASA (subOption == 0): p1 = Angle V2 (B), p2 = Angle V3 (C), p3 = included side s1 (a) — matches Example 3 & Ex. 5b Q3, Q8!
    // If AAS (subOption == 1): p1 = Angle V1 (A), p2 = Angle V2 (B), p3 = opposite side s2 (b) — matches Ex. 5b Q1, Q2, Q7!
    final _ParsedAngle pAng1 = _parseAngleInput(
      ang1Raw,
      isOppositeSideGiven ? 'Angle $v1' : 'Angle $v2',
    );
    final _ParsedAngle pAng2 = _parseAngleInput(
      ang2Raw,
      isOppositeSideGiven ? 'Angle $v2' : 'Angle $v3',
    );
    final double givenSide = _parsePositiveSide(
      sideRaw,
      isOppositeSideGiven ? 'Opposite Side $s2' : 'Included Side $s1',
    );

    if (pAng1.degrees + pAng2.degrees >= 180.0 - _eps) {
      throw FormatException(
        'Impossible triangle! The sum of two angles (${fmt(pAng1.degrees)}° + ${fmt(pAng2.degrees)}° = ${fmt(pAng1.degrees + pAng2.degrees)}°) must be strictly less than 180°.',
      );
    }

    final bool anyDms = pAng1.wasDms || pAng2.wasDms;
    final List<SineRuleStep> steps = [];
    int stepNum = 1;

    // Optional Step: Convert degrees & minutes to decimal degrees first
    if (anyDms) {
      steps.add(SineRuleStep(
        stepNumber: stepNum++,
        ruleUsed: 'Convert Degrees & Minutes (D°M\') to Decimal Degrees (÷ 60)',
        title: 'Step 1: Convert Given Angle(s) from Degrees & Minutes to Decimal Degrees!',
        description:
        '• Before calculating sines, convert every angle in **D°M\'** into decimal degrees using **\$1^\\circ = 60\'\$**:',
        mathLinesLaTeX: [
          if (pAng1.conversionLaTeX != null) pAng1.conversionLaTeX!,
          if (pAng2.conversionLaTeX != null) pAng2.conversionLaTeX!,
        ],
        isRuleRecall: true,
      ));
    }

    double aDeg, bDeg, cDeg;
    double sideA, sideB, sideC;
    String knownAngleName, knownSideName;
    double knownAngleVal, knownSideVal;
    String target1AngleName, target1SideName;
    double target1AngleVal, target1SideVal;
    String target2AngleName, target2SideName;
    double target2AngleVal, target2SideVal;

    final int thirdAngleStepIdx = stepNum;
    if (!isOppositeSideGiven) {
      // ASA: B, C, and a given -> Find A first, then c and b!
      bDeg = pAng1.degrees;
      cDeg = pAng2.degrees;
      aDeg = 180.0 - (bDeg + cDeg);
      sideA = givenSide;
      sideC = sideA * math.sin(cDeg * _degToRad) / math.sin(aDeg * _degToRad);
      sideB = sideA * math.sin(bDeg * _degToRad) / math.sin(aDeg * _degToRad);

      knownAngleName = v1;
      knownSideName = s1;
      knownAngleVal = aDeg;
      knownSideVal = sideA;

      target1AngleName = v3;
      target1SideName = s3;
      target1AngleVal = cDeg;
      target1SideVal = sideC;

      target2AngleName = v2;
      target2SideName = s2;
      target2AngleVal = bDeg;
      target2SideVal = sideB;

      steps.add(SineRuleStep(
        stepNumber: stepNum++,
        ruleUsed: 'Angle Sum of a Triangle = 180° (Find Angle Opposite Given Side $s1)',
        title: 'Step ${stepNum - 1}: Find Missing Angle **$v1** = **180° − (${fmt(bDeg)}° + ${fmt(cDeg)}°)** = **${fmtDeg1(aDeg)}**!',
        description:
        '• To use the Sine Rule, we need a **known opposite angle–side pair**! Since side **$s1 = ${fmt(sideA)} $unit** is given, find its opposite angle **$v1** first using the **180°** triangle angle sum:',
        mathLinesLaTeX: [
          '$v1 + $v2 + $v3 = 180^\\circ \\quad (\\text{angle sum of } \\triangle $v1$v2$v3)',
          '$v1 = 180^\\circ - (${fmt(bDeg)}^\\circ + ${fmt(cDeg)}^\\circ) = 180^\\circ - ${fmt(bDeg + cDeg)}^\\circ = \\mathbf{${fmt(aDeg, decimals: 2)}^\\circ}',
          if (anyDms) '$v1 = \\mathbf{${toDmsLaTeX(aDeg)}} \\quad (\\text{to nearest minute})',
        ],
        isRuleRecall: steps.isEmpty,
      ));
    } else {
      // AAS: A, B, and b given -> Find C first, then a and c!
      aDeg = pAng1.degrees;
      bDeg = pAng2.degrees;
      cDeg = 180.0 - (aDeg + bDeg);
      sideB = givenSide;
      sideA = sideB * math.sin(aDeg * _degToRad) / math.sin(bDeg * _degToRad);
      sideC = sideB * math.sin(cDeg * _degToRad) / math.sin(bDeg * _degToRad);

      knownAngleName = v2;
      knownSideName = s2;
      knownAngleVal = bDeg;
      knownSideVal = sideB;

      target1AngleName = v1;
      target1SideName = s1;
      target1AngleVal = aDeg;
      target1SideVal = sideA;

      target2AngleName = v3;
      target2SideName = s3;
      target2AngleVal = cDeg;
      target2SideVal = sideC;

      steps.add(SineRuleStep(
        stepNumber: stepNum++,
        ruleUsed: 'Angle Sum of a Triangle = 180°',
        title: 'Step ${stepNum - 1}: Find Remaining Angle **$v3** = **180° − (${fmt(aDeg)}° + ${fmt(bDeg)}°)** = **${fmtDeg1(cDeg)}**!',
        description:
        '• We already have the known opposite pair (**$v2 = ${fmt(bDeg)}°** and **$s2 = ${fmt(sideB)} $unit**). Subtract **$v1 + $v2** from **180°** to find **$v3**:',
        mathLinesLaTeX: [
          '$v3 = 180^\\circ - (${fmt(aDeg)}^\\circ + ${fmt(bDeg)}^\\circ) = 180^\\circ - ${fmt(aDeg + bDeg)}^\\circ = \\mathbf{${fmt(cDeg, decimals: 2)}^\\circ}',
          if (anyDms) '$v3 = \\mathbf{${toDmsLaTeX(cDeg)}} \\quad (\\text{to nearest minute})',
        ],
        isRuleRecall: steps.isEmpty,
      ));
    }

    // Step 2: Solve First Unknown Side (Unknown on Top-Left Numerator!)
    final int side1StepIdx = stepNum;
    final double sinKnown = math.sin(knownAngleVal * _degToRad);
    final double sinT1 = math.sin(target1AngleVal * _degToRad);
    final double prodT1 = knownSideVal * sinT1;
    final String side1Rounded = fmt3Sf(target1SideVal);

    steps.add(SineRuleStep(
      stepNumber: stepNum++,
      ruleUsed: 'Sine Rule (Put Unknown Side $target1SideName in Top-Left Numerator!)',
      title: 'Step ${stepNum - 1}: Solve for Side **$target1SideName** → **$side1Rounded $unit** (to 3 s.f.)!',
      description:
      '• Write the Sine Rule with the unknown side **$target1SideName** on top-left so only ONE multiplication isolates it.\n'
          '• Evaluate **\$\\sin ${fmt(target1AngleVal)}^\\circ\$** and **\$\\sin ${fmt(knownAngleVal)}^\\circ\$** cleanly (showing obtuse reduction if > 90°):',
      mathLinesLaTeX: [
        '\\frac{$target1SideName}{\\sin $target1AngleName} = \\frac{$knownSideName}{\\sin $knownAngleName} \\quad (\\text{The Sine Rule})',
        '\\frac{$target1SideName}{\\sin ${fmt(target1AngleVal)}^\\circ} = \\frac{${fmt(knownSideVal)}}{\\sin ${fmt(knownAngleVal)}^\\circ}',
        '$target1SideName = \\frac{${fmt(knownSideVal)} \\times \\sin ${fmt(target1AngleVal)}^\\circ}{\\sin ${fmt(knownAngleVal)}^\\circ}',
        _sinEvalWithObtuseNote(target1AngleVal),
        _sinEvalWithObtuseNote(knownAngleVal),
        '$target1SideName = \\frac{${fmt(knownSideVal)} \\times ${fmtSin4(target1AngleVal)}}{${fmtSin4(knownAngleVal)}} = \\frac{${fmt(prodT1, decimals: 4)}}{${fmtSin4(knownAngleVal)}} = ${fmt(target1SideVal, decimals: 3)}\\text{ $unit}',
        '\\therefore \\; $target1SideName = \\mathbf{$side1Rounded\\text{ $unit}} \\quad (\\text{to 3 s.f.})',
      ],
    ));

    // Step 3: Solve Second Unknown Side to Complete the Triangle!
    final int side2StepIdx = stepNum;
    final double sinT2 = math.sin(target2AngleVal * _degToRad);
    final double prodT2 = knownSideVal * sinT2;
    final String side2Rounded = fmt3Sf(target2SideVal);

    steps.add(SineRuleStep(
      stepNumber: stepNum++,
      ruleUsed: 'Sine Rule (Solve Remaining Side $target2SideName Using Original Given Pair!)',
      title: 'Step ${stepNum - 1}: Solve for Remaining Side **$target2SideName** → **$side2Rounded $unit** (to 3 s.f.) ✓!',
      description:
      '• **Pro Accuracy Tip:** Always reuse the **original given pair** (**$knownSideName = ${fmt(knownSideVal)} $unit**, **$knownAngleName = ${fmt(knownAngleVal)}°**) rather than a rounded side so errors never compound!',
      mathLinesLaTeX: [
        '\\frac{$target2SideName}{\\sin $target2AngleName} = \\frac{$knownSideName}{\\sin $knownAngleName}',
        '$target2SideName = \\frac{${fmt(knownSideVal)} \\times \\sin ${fmt(target2AngleVal)}^\\circ}{\\sin ${fmt(knownAngleVal)}^\\circ} = \\frac{${fmt(knownSideVal)} \\times ${fmtSin4(target2AngleVal)}}{${fmtSin4(knownAngleVal)}} = \\frac{${fmt(prodT2, decimals: 4)}}{${fmtSin4(knownAngleVal)}} = ${fmt(target2SideVal, decimals: 3)}\\text{ $unit}',
        '\\therefore \\; $target2SideName = \\mathbf{$side2Rounded\\text{ $unit}} \\quad (\\text{to 3 s.f.})',
      ],
    ));

    final List<String> given = [
      'Triangle △$v1$v2$v3 with opposite sides $s1, $s2, $s3',
      if (!isOppositeSideGiven)
        'Given (ASA): $v2 = ${pAng1.origPlain}, $v3 = ${pAng2.origPlain}, and included side $s1 = ${fmt(sideA)} $unit'
      else
        'Given (AAS): $v1 = ${pAng1.origPlain}, $v2 = ${pAng2.origPlain}, and opposite side $s2 = ${fmt(sideB)} $unit',
    ];

    final String hTex =
        '\\textbf{Sine Rule (AAS/ASA): } \\triangle $v1$v2$v3 \\implies $target1SideName = \\mathbf{$side1Rounded\\text{ $unit}}, \\; $target2SideName = \\mathbf{$side2Rounded\\text{ $unit}}';

    return SineRuleResult(
      toolMode: 0,
      ruleRecallTitle: 'Sine Rule (Finding Sides): Put the Unknown Side on Top-Left (a / sin A = b / sin B)!',
      ruleRecallBody:
      'Whenever **2 angles and any 1 side** are known, find the 3rd angle via **180°** first, then apply **\$\\frac{\\text{unknown side}}{\\sin(\\text{opp. angle})} = \\frac{\\text{known side}}{\\sin(\\text{opp. angle})}\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Angle $v1': '${fmtDeg1LaTeX(aDeg)}${anyDms ? " (${toDmsLaTeX(aDeg)})" : ""}',
        'Angle $v2': '${fmtDeg1LaTeX(bDeg)}${anyDms ? " (${toDmsLaTeX(bDeg)})" : ""}',
        'Angle $v3': '${fmtDeg1LaTeX(cDeg)}${anyDms ? " (${toDmsLaTeX(cDeg)})" : ""}',
        'Side $s1': '\\mathbf{${fmt3Sf(sideA)}\\text{ $unit}}',
        'Side $s2': '\\mathbf{${fmt3Sf(sideB)}\\text{ $unit}}',
        'Side $s3': '\\mathbf{${fmt3Sf(sideC)}\\text{ $unit}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; $v1 = ${fmtDeg1LaTeX(aDeg)}, \\; $v2 = ${fmtDeg1LaTeX(bDeg)}, \\; $v3 = ${fmtDeg1LaTeX(cDeg)}',
        '$s1 = \\mathbf{${fmt3Sf(sideA)}\\text{ $unit}}, \\quad $s2 = \\mathbf{${fmt3Sf(sideB)}\\text{ $unit}}, \\quad $s3 = \\mathbf{${fmt3Sf(sideC)}\\text{ $unit}}',
      ]),
      steps: steps,
      canvasData: SineRuleCanvasData(
        totalSteps: steps.length,
        visualKind: SineRuleVisualKind.proportionalTriangleBoard,
        v1Label: v1,
        v2Label: v2,
        v3Label: v3,
        side1: sideA,
        side2: sideB,
        side3: sideC,
        angle1Deg: aDeg,
        angle2Deg: bDeg,
        angle3Deg: cDeg,
        side1Text: '$s1 = ${fmt3Sf(sideA)} $unit',
        side2Text: '$s2 = ${fmt3Sf(sideB)} $unit',
        side3Text: '$s3 = ${fmt3Sf(sideC)} $unit',
        angle1Text: fmtDeg1(aDeg),
        angle2Text: fmtDeg1(bDeg),
        angle3Text: fmtDeg1(cDeg),
        unitLabel: unit,
        diagramSubtitle: 'True-to-Scale Euclidean △$v1$v2$v3 (Solved Completely)',
        stage1HighlightSteps: [1, thirdAngleStepIdx],
        stage2HighlightSteps: [side1StepIdx],
        stage3HighlightSteps: [side2StepIdx],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\frac{$s1}{\\sin $v1} = \\frac{$s2}{\\sin $v2} = \\frac{$s3}{\\sin $v3} = ${fmt(knownSideVal / sinKnown, decimals: 2)}\\text{ $unit}',
        card1Title: '3rd Angle',
        card1LaTeX: '${!isOppositeSideGiven ? v1 : v3} = \\mathbf{${fmtDeg1LaTeX(!isOppositeSideGiven ? aDeg : cDeg)}}',
        card2Title: 'Side $target1SideName',
        card2LaTeX: '\\mathbf{$side1Rounded\\text{ $unit}}',
        card3Title: 'Side $target2SideName',
        card3LaTeX: '\\mathbf{$side2Rounded\\text{ $unit}}',
        bottomSummaryLaTeX:
        '$s1 = ${fmt3Sf(sideA)}\\text{ $unit} \\; | \\; $s2 = ${fmt3Sf(sideB)}\\text{ $unit} \\; | \\; $s3 = ${fmt3Sf(sideC)}\\text{ $unit}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: TWO SIDES & OPPOSITE ANGLE (SSA — EXAMPLES 4 & 5, EX. 5b Q4–6, Q9–12,
  //         PLUS FULL TRUE AMBIGUOUS CASE WITH 2 VALID TRIANGLES!)
  // ===========================================================================

  static SineRuleResult _solveSsa({
    required ({String v1, String v2, String v3, String s1, String s2, String s3})
    letters,
    required String knownAngRaw,
    required String oppSideRaw,
    required String otherSideRaw,
    required String unit,
  }) {
    // Convention: Known angle = V1 (A), Opposite known side = s1 (a), Other known side = s2 (b)
    // Unknowns to solve: Angle V2 (B), Angle V3 (C), Side s3 (c)
    final String v1 = letters.v1;
    final String v2 = letters.v2;
    final String v3 = letters.v3;
    final String s1 = letters.s1;
    final String s2 = letters.s2;
    final String s3 = letters.s3;

    final _ParsedAngle pKnownAng = _parseAngleInput(knownAngRaw, 'Known Angle $v1');
    final double sideOpp = _parsePositiveSide(oppSideRaw, 'Opposite Side $s1');
    final double sideOther = _parsePositiveSide(otherSideRaw, 'Second Side $s2');

    final double angKnown = pKnownAng.degrees;
    final bool useDms = pKnownAng.wasDms;

    final List<String> given = [
      'Triangle △$v1$v2$v3 with opposite sides $s1, $s2, $s3',
      'Known Angle $v1 = ${pKnownAng.origPlain}, Opposite Side $s1 = ${fmt(sideOpp)} $unit',
      'Second Known Side $s2 = ${fmt(sideOther)} $unit (Goal: Find $v2, $v3, and $s3)',
    ];

    final List<SineRuleStep> steps = [];
    int stepNum = 1;

    if (useDms) {
      steps.add(SineRuleStep(
        stepNumber: stepNum++,
        ruleUsed: 'Convert Given Angle from Degrees & Minutes to Decimal Degrees',
        title: 'Step 1: Convert **$v1 = ${pKnownAng.origPlain}** → **${fmt(angKnown, decimals: 2)}°**!',
        description:
        '• Divide the minutes by **60** to convert **$v1** into decimal degrees:',
        mathLinesLaTeX: [pKnownAng.conversionLaTeX!],
        isRuleRecall: true,
      ));
    }

    // Step 2: Set Up Sine Rule with sin(Unknown Angle V2) in Top-Left Numerator!
    final int sinStepIdx = stepNum;
    final double sinKnown = math.sin(angKnown * _degToRad);
    final double numProd = sideOther * sinKnown;
    final double sinUnknown = numProd / sideOpp;

    // Impossible Triangle Guardrail (sin > 1 or obtuse angle with sideOpp <= sideOther)
    if (sinUnknown > 1.0 + 1e-6) {
      throw FormatException(
        'No triangle can be formed with these measurements! The Sine Rule gives sin $v2 = (${fmt(sideOther)} × sin ${fmt(angKnown)}°) ÷ ${fmt(sideOpp)} = ${sinUnknown.toStringAsFixed(4)} > 1. Because the sine of any real angle can never exceed 1, side $s1 (${fmt(sideOpp)} $unit) is too short to reach the opposite side.',
      );
    }
    if (angKnown >= 90.0 - _eps && sideOpp <= sideOther + _eps) {
      throw FormatException(
        'Impossible triangle! Since angle $v1 = ${fmt(angKnown)}° is ≥ 90°, it is the largest angle in △$v1$v2$v3 — so its opposite side $s1 (${fmt(sideOpp)} $unit) MUST be strictly longer than side $s2 (${fmt(sideOther)} $unit).',
      );
    }

    final double sinClamped = sinUnknown.clamp(0.0, 1.0);
    final double acuteV2 = math.asin(sinClamped) * _radToDeg;
    final double obtuseV2 = 180.0 - acuteV2;

    steps.add(SineRuleStep(
      stepNumber: stepNum++,
      ruleUsed: 'Sine Rule (Put Unknown Angle sin $v2 in Top-Left Numerator!)',
      title: 'Step ${stepNum - 1}: Compute **\$\\sin $v2 = ${sinClamped.toStringAsFixed(4)}\$** → Candidates **${fmt(acuteV2, decimals: 2)}°** or **${fmt(obtuseV2, decimals: 2)}°**!',
      description:
      '• Arrange the Sine Rule with **\$\\sin $v2\$** on top-left: **\$\\frac{\\sin $v2}{$s2} = \\frac{\\sin $v1}{$s1}\$**.\n'
          '• Remember from Section 5.1 that **\$\\sin(180^\\circ - \\theta) = \\sin\\theta\$**, so EVERY positive sine value produces TWO angle candidates between **0°** and **180°**:',
      mathLinesLaTeX: [
        '\\frac{\\sin $v2}{$s2} = \\frac{\\sin $v1}{$s1} \\quad (\\text{The Sine Rule})',
        '\\frac{\\sin $v2}{${fmt(sideOther)}} = \\frac{\\sin ${fmt(angKnown, decimals: 2)}^\\circ}{${fmt(sideOpp)}}',
        '\\sin $v2 = \\frac{${fmt(sideOther)} \\times \\sin ${fmt(angKnown, decimals: 2)}^\\circ}{${fmt(sideOpp)}}',
        _sinEvalWithObtuseNote(angKnown),
        '\\sin $v2 = \\frac{${fmt(sideOther)} \\times ${fmtSin4(angKnown)}}{${fmt(sideOpp)}} = \\frac{${fmt(numProd, decimals: 4)}}{${fmt(sideOpp)}} = \\mathbf{${sinClamped.toStringAsFixed(4)}}',
        '$v2 = \\sin^{-1}(${sinClamped.toStringAsFixed(4)}) = \\mathbf{${fmt(acuteV2, decimals: 2)}^\\circ} \\quad \\text{or} \\quad 180^\\circ - ${fmt(acuteV2, decimals: 2)}^\\circ = \\mathbf{${fmt(obtuseV2, decimals: 2)}^\\circ}',
      ],
      isRuleRecall: steps.isEmpty,
    ));

    // Step 3: Validity & Ambiguous Case Check!
    final int checkStepIdx = stepNum;
    final bool acuteValid = angKnown + acuteV2 < 180.0 - 1e-4;
    final bool obtuseValid = (obtuseV2 - acuteV2).abs() > 1e-3 &&
        (angKnown + obtuseV2 < 180.0 - 1e-4);

    if (!acuteValid) {
      throw FormatException(
        'No valid triangle exists because $v1 + $v2 = ${fmt(angKnown + acuteV2)}° ≥ 180°.',
      );
    }

    // Triangle 1 (Acute V2 — Always Valid!)
    final double ang3Tri1 = 180.0 - (angKnown + acuteV2);
    final double side3Tri1 =
        sideOpp * math.sin(ang3Tri1 * _degToRad) / sinKnown;

    if (!obtuseValid) {
      // SINGLE VALID TRIANGLE (Matches Worked Examples 4 & 5 and Exercise 5b!)
      final String rejectReason = angKnown >= 90.0
          ? 'Angle $v1 = ${fmt(angKnown, decimals: 2)}° is ALREADY obtuse (a triangle can have at most ONE obtuse angle, and ${fmt(angKnown)}° + ${fmt(obtuseV2)}° = ${fmt(angKnown + obtuseV2)}° > 180°!)'
          : 'Side $s2 (${fmt(sideOther)} $unit) ≤ Side $s1 (${fmt(sideOpp)} $unit), so $v2 ≤ $v1 — AND checking the sum confirms ${fmt(angKnown)}° + ${fmt(obtuseV2)}° = ${fmt(angKnown + obtuseV2)}° > 180°!';

      steps.add(SineRuleStep(
        stepNumber: stepNum++,
        ruleUsed: 'Triangle Angle Sum & Side–Angle Order Validity Check',
        title: 'Step ${stepNum - 1}: Reject Obtuse **${fmt(obtuseV2, decimals: 2)}°** → Unique Angle **$v2 = ${fmtDeg1(acuteV2)}** (${toDmsPlain(acuteV2)})!',
        description:
        '• **Check whether obtuse $v2 = ${fmt(obtuseV2, decimals: 2)}° is possible:**\n'
            '• $rejectReason\n'
            '• Therefore ONLY the acute value **$v2 = ${fmt(acuteV2, decimals: 2)}°** (**${toDmsPlain(acuteV2)}**) is valid!',
        mathLinesLaTeX: [
          '\\text{Test obtuse } $v2: \\; ${fmt(angKnown, decimals: 2)}^\\circ + ${fmt(obtuseV2, decimals: 2)}^\\circ = ${fmt(angKnown + obtuseV2, decimals: 2)}^\\circ > 180^\\circ \\; (\\text{Impossible — Reject!})',
          '\\therefore \\; $v2 = \\mathbf{${fmt(acuteV2, decimals: 2)}^\\circ} \\approx \\mathbf{${fmtDeg1LaTeX(acuteV2)}} \\quad (\\text{or } \\mathbf{${toDmsLaTeX(acuteV2)}})',
        ],
      ));

      // Step 4: Find Third Angle V3 & Third Side s3!
      final int completeStepIdx = stepNum;
      steps.add(SineRuleStep(
        stepNumber: stepNum++,
        ruleUsed: 'Angle Sum of △ = 180° & Sine Rule for Final Side $s3',
        title: 'Step ${stepNum - 1}: Find **$v3 = ${fmtDeg1(ang3Tri1)}** (${toDmsPlain(ang3Tri1)}) and Side **$s3 = ${fmt3Sf(side3Tri1)} $unit** ✓!',
        description:
        '• Subtract **$v1 + $v2** from **180°** to obtain **$v3**, then apply the Sine Rule once more to find side **$s3**:',
        mathLinesLaTeX: [
          '$v3 = 180^\\circ - (${fmt(angKnown, decimals: 2)}^\\circ + ${fmt(acuteV2, decimals: 2)}^\\circ) = 180^\\circ - ${fmt(angKnown + acuteV2, decimals: 2)}^\\circ = \\mathbf{${fmt(ang3Tri1, decimals: 2)}^\\circ} \\; (${toDmsLaTeX(ang3Tri1)})',
          '\\frac{$s3}{\\sin $v3} = \\frac{$s1}{\\sin $v1} \\implies $s3 = \\frac{${fmt(sideOpp)} \\times \\sin ${fmt(ang3Tri1, decimals: 2)}^\\circ}{\\sin ${fmt(angKnown, decimals: 2)}^\\circ}',
          '$s3 = \\frac{${fmt(sideOpp)} \\times ${fmtSin4(ang3Tri1)}}{${fmtSin4(angKnown)}} = ${fmt(side3Tri1, decimals: 3)}\\text{ $unit} \\approx \\mathbf{${fmt3Sf(side3Tri1)}\\text{ $unit}} \\; (\\text{to 3 s.f.})',
        ],
      ));

      final String hTex =
          '\\textbf{Sine Rule (SSA): } $v2 = \\mathbf{${fmtDeg1LaTeX(acuteV2)}}, \\; $v3 = \\mathbf{${fmtDeg1LaTeX(ang3Tri1)}}, \\; $s3 = \\mathbf{${fmt3Sf(side3Tri1)}\\text{ $unit}}';

      return SineRuleResult(
        toolMode: 1,
        ruleRecallTitle: 'Finding Angles with the Sine Rule: ALWAYS Test Whether the Obtuse Supplement Fits!',
        ruleRecallBody:
        'Because **\$\\sin\\theta = \\sin(180^\\circ - \\theta)\$**, always list BOTH **\$\\alpha\$** and **\$180^\\circ - \\alpha\$**, then test whether **\$\\text{known angle} + (180^\\circ - \\alpha) < 180^\\circ\$**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Angle $v2 (1 d.p.)': '\\mathbf{${fmtDeg1LaTeX(acuteV2)}}',
          'Angle $v2 (Nearest Min.)': '\\mathbf{${toDmsLaTeX(acuteV2)}}',
          'Angle $v3 (1 d.p.)': '\\mathbf{${fmtDeg1LaTeX(ang3Tri1)}}',
          'Angle $v3 (Nearest Min.)': '\\mathbf{${toDmsLaTeX(ang3Tri1)}}',
          'Side $s3 (3 s.f.)': '\\mathbf{${fmt3Sf(side3Tri1)}\\text{ $unit}}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; $v2 = \\mathbf{${fmtDeg1LaTeX(acuteV2)}} \\; (${toDmsLaTeX(acuteV2)}), \\quad $v3 = \\mathbf{${fmtDeg1LaTeX(ang3Tri1)}} \\; (${toDmsLaTeX(ang3Tri1)}), \\quad $s3 = \\mathbf{${fmt3Sf(side3Tri1)}\\text{ $unit}}',
        ]),
        steps: steps,
        canvasData: SineRuleCanvasData(
          totalSteps: steps.length,
          visualKind: SineRuleVisualKind.proportionalTriangleBoard,
          v1Label: v1,
          v2Label: v2,
          v3Label: v3,
          side1: sideOpp,
          side2: sideOther,
          side3: side3Tri1,
          angle1Deg: angKnown,
          angle2Deg: acuteV2,
          angle3Deg: ang3Tri1,
          side1Text: '$s1 = ${fmt(sideOpp)} $unit',
          side2Text: '$s2 = ${fmt(sideOther)} $unit',
          side3Text: '$s3 = ${fmt3Sf(side3Tri1)} $unit',
          angle1Text: useDms ? toDmsPlain(angKnown) : fmtDeg1(angKnown),
          angle2Text: useDms ? toDmsPlain(acuteV2) : fmtDeg1(acuteV2),
          angle3Text: useDms ? toDmsPlain(ang3Tri1) : fmtDeg1(ang3Tri1),
          unitLabel: unit,
          diagramSubtitle: 'Unique Valid Triangle △$v1$v2$v3 (Obtuse $v2 Rejected)',
          stage1HighlightSteps: [1, sinStepIdx],
          stage2HighlightSteps: [checkStepIdx],
          stage3HighlightSteps: [completeStepIdx],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '$v2 = ${fmtDeg1LaTeX(acuteV2)} \\; (${toDmsLaTeX(acuteV2)}), \\; $v3 = ${fmtDeg1LaTeX(ang3Tri1)} \\; (${toDmsLaTeX(ang3Tri1)}), \\; $s3 = ${fmt3Sf(side3Tri1)}\\text{ $unit}',
          card1Title: 'Angle $v2',
          card1LaTeX: '\\mathbf{${fmtDeg1LaTeX(acuteV2)}}',
          card2Title: 'Angle $v3',
          card2LaTeX: '\\mathbf{${fmtDeg1LaTeX(ang3Tri1)}}',
          card3Title: 'Side $s3',
          card3LaTeX: '\\mathbf{${fmt3Sf(side3Tri1)}\\text{ $unit}}',
          bottomSummaryLaTeX:
          '$v2 = ${fmtDeg1LaTeX(acuteV2)} \\; | \\; $v3 = ${fmtDeg1LaTeX(ang3Tri1)} \\; | \\; $s3 = ${fmt3Sf(side3Tri1)}\\text{ $unit}',
        ),
      );
    }

    // TRUE AMBIGUOUS CASE: BOTH ACUTE AND OBTUSE TRIANGLES ARE VALID!
    final double ang3Tri2 = 180.0 - (angKnown + obtuseV2);
    final double side3Tri2 =
        sideOpp * math.sin(ang3Tri2 * _degToRad) / sinKnown;

    steps.add(SineRuleStep(
      stepNumber: stepNum++,
      ruleUsed: 'Ambiguous Case Detected: BOTH Acute & Obtuse $v2 Satisfy Sum < 180°!',
      title: 'Step ${stepNum - 1}: BOTH **$v2₁ = ${fmtDeg1(acuteV2)}** AND **$v2₂ = ${fmtDeg1(obtuseV2)}** Form Valid Triangles!',
      description:
      '• **Triangle 1 Check (Acute):** **\$${fmt(angKnown)}^\\circ + ${fmt(acuteV2)}^\\circ = ${fmt(angKnown + acuteV2)}^\\circ < 180^\\circ\$** ✓\n'
          '• **Triangle 2 Check (Obtuse):** **\$${fmt(angKnown)}^\\circ + ${fmt(obtuseV2)}^\\circ = ${fmt(angKnown + obtuseV2)}^\\circ < 180^\\circ\$** ✓\n'
          '• Because both sums are strictly under **180°**, there are **TWO completely valid triangles** satisfying the given measurements!',
      mathLinesLaTeX: [
        '\\text{Case 1 (Acute): } \$v2_1 = \\mathbf{${fmtDeg1LaTeX(acuteV2)}} \\quad (${fmt(angKnown)}^\\circ + ${fmt(acuteV2)}^\\circ < 180^\\circ \\; \\checkmark)',
        '\\text{Case 2 (Obtuse): } \$v2_2 = \\mathbf{${fmtDeg1LaTeX(obtuseV2)}} \\quad (${fmt(angKnown)}^\\circ + ${fmt(obtuseV2)}^\\circ < 180^\\circ \\; \\checkmark)',
      ],
    ));

    final int bothTrisIdx = stepNum;
    steps.add(SineRuleStep(
      stepNumber: stepNum++,
      ruleUsed: 'Solve Both Valid Triangles Completely (Case 1 & Case 2)',
      title: 'Step ${stepNum - 1}: Case 1 → **$s3₁ = ${fmt3Sf(side3Tri1)} $unit** | Case 2 → **$s3₂ = ${fmt3Sf(side3Tri2)} $unit** ✓!',
      description:
      '• Solve **$v3\$** and **$s3\$** separately for Triangle 1 (acute **$v2₁\$**) and Triangle 2 (obtuse **$v2₂\$**):',
      mathLinesLaTeX: [
        '\\text{Triangle 1: } \$v3_1 = 180^\\circ - (${fmt(angKnown)}^\\circ + ${fmt(acuteV2)}^\\circ) = \\mathbf{${fmtDeg1LaTeX(ang3Tri1)}}',
        '\$s3_1 = \\frac{${fmt(sideOpp)} \\times \\sin ${fmt(ang3Tri1, decimals: 2)}^\\circ}{\\sin ${fmt(angKnown, decimals: 2)}^\\circ} = \\mathbf{${fmt3Sf(side3Tri1)}\\text{ $unit}}',
        '\\text{Triangle 2: } \$v3_2 = 180^\\circ - (${fmt(angKnown)}^\\circ + ${fmt(obtuseV2)}^\\circ) = \\mathbf{${fmtDeg1LaTeX(ang3Tri2)}}',
        '\$s3_2 = \\frac{${fmt(sideOpp)} \\times \\sin ${fmt(ang3Tri2, decimals: 2)}^\\circ}{\\sin ${fmt(angKnown, decimals: 2)}^\\circ} = \\mathbf{${fmt3Sf(side3Tri2)}\\text{ $unit}}',
      ],
    ));

    final String hTex =
        '\\textbf{Ambiguous Case (2 Triangles!): } $v2 = \\mathbf{${fmtDeg1LaTeX(acuteV2)}} \\text{ or } \\mathbf{${fmtDeg1LaTeX(obtuseV2)}}';

    return SineRuleResult(
      toolMode: 1,
      ruleRecallTitle: 'True Ambiguous Case (SSA): TWO Different Triangles Fit the Exact Same Measurements!',
      ruleRecallBody:
      'When **$v1\$** is acute and **$s2 \\sin $v1 < $s1 < $s2\$**, swinging side **$s1\$** like a compass hits the base at **two** distinct points — producing an acute triangle AND an obtuse triangle!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Triangle 1 ($v2₁, $v3₁)': '${fmtDeg1LaTeX(acuteV2)}, \\; ${fmtDeg1LaTeX(ang3Tri1)}',
        'Triangle 1 Side $s3₁': '\\mathbf{${fmt3Sf(side3Tri1)}\\text{ $unit}}',
        'Triangle 2 ($v2₂, $v3₂)': '${fmtDeg1LaTeX(obtuseV2)}, \\; ${fmtDeg1LaTeX(ang3Tri2)}',
        'Triangle 2 Side $s3₂': '\\mathbf{${fmt3Sf(side3Tri2)}\\text{ $unit}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\text{Triangle 1: } $v2 = ${fmtDeg1LaTeX(acuteV2)}, \\; $v3 = ${fmtDeg1LaTeX(ang3Tri1)}, \\; $s3 = \\mathbf{${fmt3Sf(side3Tri1)}\\text{ $unit}}',
        '\\text{Triangle 2: } $v2 = ${fmtDeg1LaTeX(obtuseV2)}, \\; $v3 = ${fmtDeg1LaTeX(ang3Tri2)}, \\; $s3 = \\mathbf{${fmt3Sf(side3Tri2)}\\text{ $unit}}',
      ]),
      steps: steps,
      canvasData: SineRuleCanvasData(
        totalSteps: steps.length,
        visualKind: SineRuleVisualKind.proportionalTriangleBoard,
        v1Label: v1,
        v2Label: v2,
        v3Label: v3,
        side1: sideOpp,
        side2: sideOther,
        side3: side3Tri1,
        angle1Deg: angKnown,
        angle2Deg: acuteV2,
        angle3Deg: ang3Tri1,
        side1Text: '$s1 = ${fmt(sideOpp)} $unit',
        side2Text: '$s2 = ${fmt(sideOther)} $unit',
        side3Text: '$s3₁ = ${fmt3Sf(side3Tri1)} $unit',
        angle1Text: fmtDeg1(angKnown),
        angle2Text: fmtDeg1(acuteV2),
        angle3Text: fmtDeg1(ang3Tri1),
        unitLabel: unit,
        diagramSubtitle: 'Triangle 1 Shown (Acute $v2₁ = ${fmtDeg1(acuteV2)})',
        isAmbiguousTwoTriangles: true,
        secondTriangleNote:
        'Triangle 2 (Obtuse): $v2₂ = ${fmtDeg1(obtuseV2)}, $v3₂ = ${fmtDeg1(ang3Tri2)}, $s3₂ = ${fmt3Sf(side3Tri2)} $unit',
        stage1HighlightSteps: [1, sinStepIdx],
        stage2HighlightSteps: [checkStepIdx],
        stage3HighlightSteps: [bothTrisIdx],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Tri 1: } \$s3_1 = ${fmt3Sf(side3Tri1)}\\text{ $unit} \\quad | \\quad \\text{Tri 2: } \$s3_2 = ${fmt3Sf(side3Tri2)}\\text{ $unit}',
        card1Title: 'Triangle 1 ($v2₁)',
        card1LaTeX: '\\mathbf{${fmtDeg1LaTeX(acuteV2)}}',
        card2Title: 'Triangle 2 ($v2₂)',
        card2LaTeX: '\\mathbf{${fmtDeg1LaTeX(obtuseV2)}}',
        card3Title: 'Sides $s3₁ / $s3₂',
        card3LaTeX: '${fmt3Sf(side3Tri1)} / ${fmt3Sf(side3Tri2)}',
        bottomSummaryLaTeX:
        '\\text{2 Valid Triangles: } $v2 = ${fmtDeg1LaTeX(acuteV2)} \\text{ or } ${fmtDeg1LaTeX(obtuseV2)}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: QUICK SINGLE-RATIO SOLVER (a / sin A = b / sin B)
  // ===========================================================================

  static SineRuleResult _solveQuickSingleRatio({
    required bool findAngle,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String unit,
  }) {
    if (!findAngle) {
      // Find side x from x / sin(X) = k / sin(K)
      final double kSide = _parsePositiveSide(p1Raw, 'Known Side (a)');
      final _ParsedAngle kAng = _parseAngleInput(p2Raw, 'Known Opposite Angle (A)');
      final _ParsedAngle xAng = _parseAngleInput(p3Raw, 'Angle Opposite Unknown Side (B)');
      if (kAng.degrees + xAng.degrees >= 180.0 - _eps) {
        throw FormatException(
          'Impossible triangle: A + B = ${fmt(kAng.degrees + xAng.degrees)}° must be strictly less than 180°.',
        );
      }

      final double sinK = math.sin(kAng.degrees * _degToRad);
      final double sinX = math.sin(xAng.degrees * _degToRad);
      final double xSide = kSide * sinX / sinK;
      final double angC = 180.0 - kAng.degrees - xAng.degrees;
      final double sideC = kSide * math.sin(angC * _degToRad) / sinK;

      final given = [
        'Known pair: a = ${fmt(kSide)} $unit, A = ${kAng.origPlain}',
        'Target opposite angle: B = ${xAng.origPlain} → Find side b',
      ];
      final steps = [
        SineRuleStep(
          stepNumber: 1,
          ruleUsed: 'Direct Sine Rule Ratio (Unknown Side b on Top-Left)',
          title: 'Step 1: Isolate **b** → **\$b = \\frac{${fmt(kSide)} \\times \\sin ${fmt(xAng.degrees)}^\\circ}{\\sin ${fmt(kAng.degrees)}^\\circ}\$**!',
          description:
          '• Multiply both sides of **\$\\frac{b}{\\sin B} = \\frac{a}{\\sin A}\$** by **\$\\sin B\$**:',
          mathLinesLaTeX: [
            if (kAng.conversionLaTeX != null) kAng.conversionLaTeX!,
            if (xAng.conversionLaTeX != null) xAng.conversionLaTeX!,
            '\\frac{b}{\\sin ${fmt(xAng.degrees)}^\\circ} = \\frac{${fmt(kSide)}}{\\sin ${fmt(kAng.degrees)}^\\circ}',
            'b = \\frac{${fmt(kSide)} \\times \\sin ${fmt(xAng.degrees)}^\\circ}{\\sin ${fmt(kAng.degrees)}^\\circ} = \\frac{${fmt(kSide)} \\times ${fmtSin4(xAng.degrees)}}{${fmtSin4(kAng.degrees)}} = ${fmt(xSide, decimals: 3)}\\text{ $unit}',
            '\\therefore \\; b = \\mathbf{${fmt3Sf(xSide)}\\text{ $unit}} \\quad (\\text{to 3 s.f.})',
          ],
          isRuleRecall: true,
        ),
      ];

      final String hTex =
          '\\textbf{Quick Sine Rule Side: } b = \\mathbf{${fmt3Sf(xSide)}\\text{ $unit}}';

      return SineRuleResult(
        toolMode: 2,
        ruleRecallTitle: '1-Step Cross-Multiplication: Put the Unknown Side in the Top-Left Numerator!',
        ruleRecallBody:
        'Writing **\$\\frac{b}{\\sin B} = \\frac{a}{\\sin A}\$** immediately isolates **\$b = \\frac{a\\sin B}{\\sin A}\$**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Side b (3 s.f.)': '\\mathbf{${fmt3Sf(xSide)}\\text{ $unit}}',
          'Exact 3 d.p.': '${fmt(xSide, decimals: 3)}\\text{ $unit}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; b = \\mathbf{${fmt3Sf(xSide)}\\text{ $unit}}',
        ]),
        steps: steps,
        canvasData: SineRuleCanvasData(
          totalSteps: 1,
          visualKind: SineRuleVisualKind.proportionalTriangleBoard,
          side1: kSide,
          side2: xSide,
          side3: sideC,
          angle1Deg: kAng.degrees,
          angle2Deg: xAng.degrees,
          angle3Deg: angC,
          side1Text: 'a = ${fmt(kSide)} $unit',
          side2Text: 'b = ${fmt3Sf(xSide)} $unit',
          side3Text: 'c = ${fmt3Sf(sideC)} $unit',
          angle1Text: fmtDeg1(kAng.degrees),
          angle2Text: fmtDeg1(xAng.degrees),
          angle3Text: fmtDeg1(angC),
          unitLabel: unit,
          diagramSubtitle: 'Direct Sine Rule Side Ratio',
          stage1HighlightSteps: const [1],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'b = \\frac{${fmt(kSide)} \\times ${fmtSin4(xAng.degrees)}}{${fmtSin4(kAng.degrees)}} = \\mathbf{${fmt3Sf(xSide)}\\text{ $unit}}',
          card1Title: 'Known Ratio',
          card1LaTeX: '\\frac{${fmt(kSide)}}{\\sin ${fmt(kAng.degrees)}^\\circ}',
          card2Title: 'sin B',
          card2LaTeX: fmtSin4(xAng.degrees),
          card3Title: 'Solved Side b',
          card3LaTeX: '\\mathbf{${fmt3Sf(xSide)}\\text{ $unit}}',
          bottomSummaryLaTeX: '\\therefore \\; b = \\mathbf{${fmt3Sf(xSide)}\\text{ $unit}}',
        ),
      );
    }

    // Find angle directly using SSA engine!
    return _solveSsa(
      letters: _resolveLetters('ABC'),
      knownAngRaw: p2Raw,
      oppSideRaw: p1Raw,
      otherSideRaw: p3Raw,
      unit: unit,
    );
  }

  // ===========================================================================
  // MODE 3: FORMAL PROOF OF THE SINE RULE (PAGE 51, FIGS. 5.10a & 5.10b)
  // ===========================================================================

  static SineRuleResult _solveFormalProof() {
    const List<String> given = [
      'Given: Any triangle △ABC — both acute-angled (Fig. 5.10a) and obtuse-angled (Fig. 5.10b) — with opposite sides a, b, c',
      'To Prove: a / sin A = b / sin B = c / sin C',
      'Construction: Draw the perpendicular altitude h from vertex A to side BC (produced if C is obtuse)',
    ];

    const List<SineRuleStep> steps = [
      SineRuleStep(
        stepNumber: 1,
        ruleUsed: 'Right-Angled Triangle Using Angle B (Both Fig. 5.10a and Fig. 5.10b)',
        title: 'Step 1: Express Altitude **h** in Terms of **c** and **sin B** → **\$h = c\\sin B\$**!',
        description:
        '• Drop perpendicular **h** from **A** to **\$\\overline{BC}\$** (extended past **C** if **C** is obtuse).\n'
            '• In the right-angled triangle containing vertex **B** (with hypotenuse **c** and opposite side **h**):',
        mathLinesLaTeX: [
          '\\sin B = \\frac{\\text{opp}}{\\text{hyp}} = \\frac{h}{c} \\qquad \\dots \\; (1)',
          '\\implies h = \\mathbf{c\\sin B}',
        ],
        isRuleRecall: true,
      ),
      SineRuleStep(
        stepNumber: 2,
        ruleUsed: 'Right-Angled Triangle Using Angle C (Acute & Obtuse Identity sin(180° − C) = sin C)',
        title: 'Step 2: Express the SAME Altitude **h** in Terms of **b** and **sin C** → **\$h = b\\sin C\$**!',
        description:
        '• **In Acute Fig. 5.10a:** Directly from the right-angled triangle on the right, **\$\\sin C = \\frac{h}{b}\$**.\n'
            '• **In Obtuse Fig. 5.10b:** The exterior acute angle at **C** is **\$(180^\\circ - C)\$**, so **\$\\sin(180^\\circ - C) = \\frac{h}{b}\$**. By Section 5.1 (**\$\\sin(180^\\circ - \\theta) = \\sin\\theta\$**), this STILL gives **\$\\sin C = \\frac{h}{b}\$**!',
        mathLinesLaTeX: [
          '\\text{Acute Fig. 5.10a: } \\sin C = \\frac{h}{b}',
          '\\text{Obtuse Fig. 5.10b: } \\sin(180^\\circ - C) = \\frac{h}{b} \\implies \\sin C = \\frac{h}{b} \\quad [\\sin(180^\\circ - C) = \\sin C]',
          '\\implies h = \\mathbf{b\\sin C} \\qquad \\dots \\; (2)',
        ],
      ),
      SineRuleStep(
        stepNumber: 3,
        ruleUsed: 'Equate Both Expressions for h & Divide Through by (sin B × sin C)',
        title: 'Step 3: Equate **\$c\\sin B = b\\sin C\$** → **\$\\frac{b}{\\sin B} = \\frac{c}{\\sin C}\$** and Extend to **a / sin A** ✓!',
        description:
        '• Since both **(1)** and **(2)** equal the exact same height **h**, equate them and divide both sides by **\$\\sin B \\sin C\$**.\n'
            '• Repeating the exact same construction from vertex **C** perpendicular to **\$\\overline{AB}\$** yields **\$\\frac{a}{\\sin A} = \\frac{b}{\\sin B}\$**:',
        mathLinesLaTeX: [
          'c\\sin B = b\\sin C \\implies \\frac{b}{\\sin B} = \\frac{c}{\\sin C}',
          '\\text{Similarly (perpendicular from } C \\text{ to } \\overline{AB}\\text{): } \\frac{a}{\\sin A} = \\frac{b}{\\sin B}',
          '\\therefore \\; \\mathbf{\\frac{a}{\\sin A} = \\frac{b}{\\sin B} = \\frac{c}{\\sin C}} \\qquad (\\text{Q.E.D.})',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Proof of the Sine Rule: } \\frac{a}{\\sin A} = \\frac{b}{\\sin B} = \\frac{c}{\\sin C}';

    return SineRuleResult(
      toolMode: 3,
      ruleRecallTitle: 'Why the Sine Rule Works for BOTH Acute & Obtuse Triangles!',
      ruleRecallBody:
      'Dropping altitude **h** from **A** gives **\$h = c\\sin B\$** AND **\$h = b\\sin C\$** (even when **C > 90°**, because **\$\\sin(180^\\circ - C) = \\sin C\$**)!',
      givenSummaryItems: given,
      finalAnswersLaTeX: const {
        'Finding Sides Form': '\\mathbf{\\frac{a}{\\sin A} = \\frac{b}{\\sin B} = \\frac{c}{\\sin C}}',
        'Finding Angles Form': '\\mathbf{\\frac{\\sin A}{a} = \\frac{\\sin B}{b} = \\frac{\\sin C}{c}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, const [
        '\\therefore \\; \\mathbf{\\frac{a}{\\sin A} = \\frac{b}{\\sin B} = \\frac{c}{\\sin C}} \\quad (\\text{Proved for all triangles!})',
      ]),
      steps: steps,
      canvasData: const SineRuleCanvasData(
        totalSteps: 3,
        visualKind: SineRuleVisualKind.sineRuleProofBoard,
        stage1HighlightSteps: [1],
        stage2HighlightSteps: [2],
        stage3HighlightSteps: [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'h = c\\sin B \\text{ and } h = b\\sin C \\implies c\\sin B = b\\sin C \\implies \\frac{b}{\\sin B} = \\frac{c}{\\sin C}',
        card1Title: 'From B',
        card1LaTeX: 'h = c\\sin B',
        card2Title: 'From C',
        card2LaTeX: 'h = b\\sin C',
        card3Title: 'Sine Rule',
        card3LaTeX: '\\mathbf{\\frac{a}{\\sin A} = \\frac{b}{\\sin B} = \\frac{c}{\\sin C}}',
        bottomSummaryLaTeX:
        '\\frac{a}{\\sin A} = \\frac{b}{\\sin B} = \\frac{c}{\\sin C} \\quad (\\text{Holds for acute \\& obtuse triangles!})',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: WHEN TO USE THE SINE RULE DECISION GUIDE
  // ===========================================================================

  static SineRuleResult _solveDecisionGuide() {
    const List<String> given = [
      'Exam Strategy Checklist: Choosing Between SOH-CAH-TOA, Sine Rule, and Cosine Rule',
    ];

    const List<SineRuleStep> steps = [
      SineRuleStep(
        stepNumber: 1,
        ruleUsed: 'Case 1: Two Angles & Any Side (AAS or ASA) → USE THE SINE RULE!',
        title: '1. Given **2 Angles & 1 Side**: Find the 3rd Angle via 180°, Then Use the Sine Rule!',
        description:
        '• Whenever two angles are known, you instantly know ALL three angles (**\$180^\\circ - (A + B)\$**), which guarantees a complete opposite angle–side pair!',
        mathLinesLaTeX: [
          '\\text{Put unknown side on top: } \\frac{c}{\\sin C} = \\frac{a}{\\sin A} \\implies c = \\frac{a\\sin C}{\\sin A}',
        ],
        isRuleRecall: true,
      ),
      SineRuleStep(
        stepNumber: 2,
        ruleUsed: 'Case 2: Two Sides & An Angle Opposite One of Them (SSA) → USE THE SINE RULE!',
        title: '2. Given **2 Sides & Opposite Angle**: Put **sin(Unknown Angle)** on Top-Left!',
        description:
        '• Write **\$\\frac{\\sin A}{a} = \\frac{\\sin C}{c}\$** and ALWAYS check whether the obtuse supplement **\$180^\\circ - A\$** can fit inside the triangle!',
        mathLinesLaTeX: [
          '\\text{Put unknown angle on top: } \\frac{\\sin A}{a} = \\frac{\\sin C}{c} \\implies \\sin A = \\frac{a\\sin C}{c}',
        ],
      ),
      SineRuleStep(
        stepNumber: 3,
        ruleUsed: 'When the Sine Rule CANNOT Start (SAS or SSS)',
        title: '3. No Complete Opposite Pair? Use the **Cosine Rule** First (Next Chapter)!',
        description:
        '• If you are given **2 sides and the INCLUDED angle between them (SAS)**, or **all 3 sides with NO angles (SSS)**, you do not have an opposite angle–side pair — those require the **Cosine Rule**!',
        mathLinesLaTeX: [
          '\\text{Sine Rule Ready: } \\text{AAS, ASA, SSA} \\qquad | \\qquad \\text{Need Cosine Rule: } \\text{SAS, SSS}',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Sine Rule Decision Guide: } \\text{Need ONE Complete Opposite Pair } (a, A)';

    return SineRuleResult(
      toolMode: 4,
      ruleRecallTitle: 'Golden Test: Do You Have an Angle AND the Side Directly Opposite It?',
      ruleRecallBody:
      'If **YES** (or if 2 angles let you find the 3rd via **180°**), the **Sine Rule** solves the triangle cleanly!',
      givenSummaryItems: given,
      finalAnswersLaTeX: const {
        'Use Sine Rule': '\\text{AAS, ASA, SSA (Opposite Pair Available)}',
        'Rounding Tip (p. 53)': '3\\text{ s.f. (sides)} \\; | \\; 1\\text{ d.p. or nearest } 1\' \\text{ (angles)}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, const [
        '\\text{Always place the unknown side or } \\sin(\\text{unknown angle}) \\text{ in the top-left numerator!}',
      ]),
      steps: steps,
      canvasData: const SineRuleCanvasData(
        totalSteps: 3,
        visualKind: SineRuleVisualKind.proportionalTriangleBoard,
        side1: 6.73,
        side2: 4.94,
        side3: 7.78,
        angle1Deg: 59.0,
        angle2Deg: 39.0,
        angle3Deg: 82.0,
        side1Text: 'a (opp. A)',
        side2Text: 'b (opp. B)',
        side3Text: 'c (opp. C)',
        angle1Text: 'A',
        angle2Text: 'B',
        angle3Text: 'C',
        diagramSubtitle: 'Opposite Side–Angle Matching Convention in △ABC',
        stage1HighlightSteps: [1],
        stage2HighlightSteps: [2],
        stage3HighlightSteps: [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Lowercase } a, b, c \\text{ ALWAYS sit directly opposite uppercase angles } A, B, C!',
        card1Title: 'Find Side',
        card1LaTeX: '\\frac{a}{\\sin A} = \\frac{b}{\\sin B}',
        card2Title: 'Find Angle',
        card2LaTeX: '\\frac{\\sin A}{a} = \\frac{\\sin B}{b}',
        card3Title: 'Precision',
        card3LaTeX: '3\\text{ s.f. / } 1\\text{ d.p.}',
        bottomSummaryLaTeX:
        '\\text{Match every side } a, b, c \\text{ with the angle directly across from it } A, B, C!',
      ),
    );
  }
}

class _ParsedAngle {
  final double degrees;
  final bool wasDms;
  final String origLaTeX;
  final String origPlain;
  final String? conversionLaTeX;

  const _ParsedAngle({
    required this.degrees,
    required this.wasDms,
    required this.origLaTeX,
    required this.origPlain,
    this.conversionLaTeX,
  });
}