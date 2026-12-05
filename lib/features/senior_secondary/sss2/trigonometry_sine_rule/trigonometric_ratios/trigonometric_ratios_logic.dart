import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'trigonometric_ratios_models.dart';

class TrigRatiosLogic {
  static const double _eps = 1e-9;
  static const double _degToRad = math.pi / 180.0;
  static const double _radToDeg = 180.0 / math.pi;

  static const List<String> ratioNames = ['sin', 'cos', 'tan'];

  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 5.1 & Exercise 5a)
  // ===========================================================================
  static const List<TrigRatiosPreset> examPresets = [
    // Textbook Worked Example 1a–1d
    TrigRatiosPreset(
      chipLabel: "Example 1a: cos 127° (Q2) → −0.6018",
      toolMode: 0,
      ratioType: 1,
      p1: "127",
    ),
    TrigRatiosPreset(
      chipLabel: "Example 1b: tan 236° (Q3) → +1.4826",
      toolMode: 0,
      ratioType: 2,
      p1: "236",
    ),
    TrigRatiosPreset(
      chipLabel: "Example 1c: sin 308° (Q4) → −0.7880",
      toolMode: 0,
      ratioType: 0,
      p1: "308",
    ),
    TrigRatiosPreset(
      chipLabel: "Example 1d: sin(−219°) → sin 141° → +0.6293",
      toolMode: 0,
      ratioType: 0,
      p1: "-219",
    ),

    // Textbook Worked Example 2a–2d (0° to 360°)
    TrigRatiosPreset(
      chipLabel: "Example 2a: cos θ = 0.2874 (0°–360°) → 73.3°, 286.7°",
      toolMode: 1,
      ratioType: 1,
      subOption: 0,
      p1: "0.2874",
    ),
    TrigRatiosPreset(
      chipLabel: "Example 2b: sin θ = 0.9361 (0°–360°) → 69.4°, 110.6°",
      toolMode: 1,
      ratioType: 0,
      subOption: 0,
      p1: "0.9361",
    ),
    TrigRatiosPreset(
      chipLabel: "Example 2c: cos θ = −0.8271 (0°–360°) → 145.8°, 214.2°",
      toolMode: 1,
      ratioType: 1,
      subOption: 0,
      p1: "-0.8271",
    ),
    TrigRatiosPreset(
      chipLabel: "Example 2d: tan θ = −2.106 (0°–360°) → 115.4°, 295.4°",
      toolMode: 1,
      ratioType: 2,
      subOption: 0,
      p1: "-2.106",
    ),

    // Exercise 5a Practice Variations (Negative Angles & 0°–180° Range)
    TrigRatiosPreset(
      chipLabel: "Ex. 5a Q1j: tan(−281°) → tan 79° (Q1) → +5.1446",
      toolMode: 0,
      ratioType: 2,
      p1: "-281",
    ),
    TrigRatiosPreset(
      chipLabel: "Ex. 5a Q1k: tan(−125.2°) → tan 234.8° (Q3)",
      toolMode: 0,
      ratioType: 2,
      p1: "-125.2",
    ),
    TrigRatiosPreset(
      chipLabel: "Ex. 5a Q3a: sin θ = 0.9646 (0°–180°) → 74.7°, 105.3°",
      toolMode: 1,
      ratioType: 0,
      subOption: 1,
      p1: "0.9646",
    ),
    TrigRatiosPreset(
      chipLabel: "Ex. 5a Q3b: tan θ = −3.442 (0°–180°) → 106.2°",
      toolMode: 1,
      ratioType: 2,
      subOption: 1,
      p1: "-3.442",
    ),
    TrigRatiosPreset(
      chipLabel: "Ex. 5a Q3d: cos θ = −0.4253 (0°–180°) → 115.2°",
      toolMode: 1,
      ratioType: 1,
      subOption: 1,
      p1: "-0.4253",
    ),

    // SOH-CAH-TOA Revision, Degrees-Minutes Bridge & ACTS Guide
    TrigRatiosPreset(
      chipLabel: "Fig. 5.1 SOH-CAH-TOA: Opp = 3, Adj = 4 → Hyp = 5",
      toolMode: 2,
      subOption: 0,
      p1: "3",
      p2: "4",
    ),
    TrigRatiosPreset(
      chipLabel: "Convert D°M' → Decimal: 63°18' → 63.3° (Prep Ex. 5)",
      toolMode: 3,
      subOption: 0,
      p1: "63",
      p2: "18",
    ),
    TrigRatiosPreset(
      chipLabel: "Convert Decimal → D°M': 41.89° → 41°53' (Prep Ex. 5)",
      toolMode: 3,
      subOption: 1,
      p1: "41.89",
    ),
    TrigRatiosPreset(
      chipLabel: "ACTS / CAST & Four-Quadrant Summary Table (p. 50 & 55)",
      toolMode: 4,
    ),
  ];

  // ===========================================================================
  // FORMATTING, PARSING & FULL-STEP PROTOCOL HELPERS
  // ===========================================================================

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

  /// Formats trig ratios to 4 decimal places (matching 4-figure trigonometric tables!).
  static String fmt4Table(double value) {
    if (value.isNaN || value.isInfinite) return 'Undefined';
    if (value.abs() < 1e-10) return '0.0000';
    return value.toStringAsFixed(4);
  }

  static String fmtDeg1(double deg) {
    if (deg.abs() < 1e-9) return '0°';
    if ((deg - deg.roundToDouble()).abs() < 1e-6) {
      return '${deg.round()}°';
    }
    return '${deg.toStringAsFixed(1)}°';
  }

  static String fmtDeg1LaTeX(double deg) {
    if (deg.abs() < 1e-9) return '0^\\circ';
    if ((deg - deg.roundToDouble()).abs() < 1e-6) {
      return '${deg.round()}^\\circ';
    }
    return '${deg.toStringAsFixed(1)}^\\circ';
  }

  static String toDmsPlain(double deg) {
    final bool neg = deg < 0;
    final double absDeg = deg.abs();
    int d = absDeg.floor();
    int m = ((absDeg - d) * 60.0).round();
    if (m == 60) {
      d += 1;
      m = 0;
    }
    return '${neg ? "-" : ""}$d°${m.toString().padLeft(2, '0')}\'';
  }

  static double _parseNumber(String raw, String fieldName) {
    final String cleaned = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll(',', '')
        .replaceAll('−', '-')
        .replaceAll(' ', '')
        .trim();
    if (cleaned.isEmpty) {
      throw FormatException('Please enter a value for $fieldName.');
    }
    final double? val = double.tryParse(cleaned);
    if (val == null || val.isNaN || val.isInfinite) {
      throw FormatException('"$raw" is not a valid number for $fieldName.');
    }
    return val;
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±|°|θ|α|△|∠)');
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
          case '°':
            out.write('^\\circ');
            break;
          case 'θ':
            out.write('\\theta ');
            break;
          case 'α':
            out.write('\\alpha ');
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
        .replaceAll('θ', '\\theta ')
        .replaceAll('α', '\\alpha ')
        .replaceAll('△', '\\triangle ')
        .replaceAll('∠', '\\angle ')
        .replaceAll('≤', ' \\le ')
        .replaceAll('≥', ' \\ge ')
        .replaceAll('≠', ' \\neq ');
  }

  static String _ruleReasonToLaTeX(String reason) {
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±|°|θ|α|△|∠)');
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
        case '°':
          out.write('^\\circ');
          break;
        case 'θ':
          out.write('\\theta ');
          break;
        case 'α':
          out.write('\\alpha ');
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
  /// line by line so young SS2 students see every angle reduction and ACTS check.
  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<TrigRatiosStep> steps,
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

  static TrigRatiosResult solve({
    required int toolMode,
    int ratioType = 0, // 0 = sin, 1 = cos, 2 = tan
    int subOption = 0,
    String p1Raw = '',
    String p2Raw = '',
  }) {
    try {
      switch (toolMode) {
        case 0:
          return _solveRatioOfAnyAngle(
            ratioType: ratioType.clamp(0, 2),
            angleRaw: p1Raw,
          );
        case 1:
          return _solveTrigEquationForTheta(
            ratioType: ratioType.clamp(0, 2),
            restrictTo180: subOption == 1,
            valueRaw: p1Raw,
          );
        case 2:
          return _solveRightTriangleSohCahToa(
            pairMode: subOption.clamp(0, 2),
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 3:
          return _solveDegreesMinutesConverter(
            toDms: subOption == 1,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 4:
          return _solveActsConceptGuide();
        default:
          return TrigRatiosResult.error(
            toolMode: toolMode,
            message: 'Unknown Trigonometric Ratios tool mode.',
          );
      }
    } catch (e) {
      return TrigRatiosResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: FIND TRIGONOMETRIC RATIO OF ANY ANGLE (EXAMPLE 1 & EX. 5a Q1)
  // ===========================================================================

  static TrigRatiosResult _solveRatioOfAnyAngle({
    required int ratioType,
    required String angleRaw,
  }) {
    final double rawDeg = _parseNumber(angleRaw, 'Angle θ (degrees)');
    final String fn = ratioNames[ratioType]; // "sin", "cos", "tan"
    final String fnTex = '\\$fn';

    // Normalize angle into [0°, 360°)
    double normDeg = rawDeg % 360.0;
    if (normDeg < 0) normDeg += 360.0;
    if ((normDeg - 360.0).abs() < 1e-7 || normDeg.abs() < 1e-7) normDeg = 0.0;

    final bool neededNorm = rawDeg < -_eps || rawDeg >= 360.0 - _eps;
    final int fullTurns = neededNorm
        ? ((normDeg - rawDeg) / 360.0).round()
        : 0;

    final List<String> given = [
      'Ratio to evaluate: $fn(${fmt(rawDeg)}°)',
      if (rawDeg < 0)
        'Negative angle means clockwise rotation from the positive x-axis (Ox)'
      else
        'Positive angle means anticlockwise rotation from the positive x-axis (Ox)',
    ];

    final List<TrigRatiosStep> steps = [];
    int stepNum = 1;

    // Step 1 (optional): Normalize negative or >360° angle to [0°, 360°)
    if (neededNorm) {
      final String turnOp = fullTurns > 0
          ? '+ ${fullTurns == 1 ? "360^\\circ" : "$fullTurns \\times 360^\\circ"}'
          : '- ${fullTurns.abs() == 1 ? "360^\\circ" : "${fullTurns.abs()} \\times 360^\\circ"}';
      steps.add(TrigRatiosStep(
        stepNumber: stepNum++,
        ruleUsed: 'Coterminal Angle Rule: Add or Subtract Multiples of 360° to Reach [0°, 360°)',
        title: 'Step 1: Convert **${fmt(rawDeg)}°** to Its Positive Angle Between **0° and 360°** → **${fmt(normDeg)}°**!',
        description: rawDeg < 0
            ? '• A negative angle (**${fmt(rawDeg)}°**) rotates **clockwise** from the positive x-axis **Ox**.\n'
            '• Adding **360°** (one full turn) lands on the exact same terminal ray **OP**, giving the equivalent positive angle **${fmt(normDeg)}°**:'
            : '• Since **${fmt(rawDeg)}°** is more than one full revolution (**360°**), subtract multiples of **360°** to land inside **0° to 360°**:',
        mathLinesLaTeX: [
          '${fmt(rawDeg)}^\\circ $turnOp = \\mathbf{${fmt(normDeg)}^\\circ}',
          '\\therefore \\; $fnTex(${fmt(rawDeg)}^\\circ) = \\mathbf{$fnTex ${fmt(normDeg)}^\\circ}',
        ],
        isRuleRecall: true,
      ));
    }

    // Handle exact axis / quadrantal angles (0°, 90°, 180°, 270°)
    final bool isAxisAngle = (normDeg % 90.0).abs() < 1e-6 ||
        (90.0 - (normDeg % 90.0)).abs() < 1e-6;
    if (isAxisAngle) {
      final int axisDeg = (normDeg / 90.0).round() * 90 % 360;
      final bool tanUndefined =
          ratioType == 2 && (axisDeg == 90 || axisDeg == 270);
      final double exactVal = tanUndefined
          ? double.nan
          : (ratioType == 0
          ? math.sin(axisDeg * _degToRad)
          : (ratioType == 1
          ? math.cos(axisDeg * _degToRad)
          : math.tan(axisDeg * _degToRad)));
      final String valStr = tanUndefined
          ? 'Undefined (∞)'
          : fmt(exactVal, decimals: 4);
      final String valTex = tanUndefined
          ? '\\text{Undefined } (\\div 0)'
          : '\\mathbf{$valStr}';

      steps.add(TrigRatiosStep(
        stepNumber: stepNum++,
        ruleUsed: 'Quadrantal / Axis Angle Values (0°, 90°, 180°, 270°, 360°)',
        title: 'Step ${stepNum - 1}: **${axisDeg}°** Lies Directly on a Coordinate Axis → **$fn $axisDeg° = $valStr** ✓!',
        description: tanUndefined
            ? '• At **$axisDeg°**, **\$\\cos $axisDeg^\\circ = 0\$**. Because **\$\\tan\\theta = \\frac{\\sin\\theta}{\\cos\\theta}\$**, dividing by **0** is **undefined**!'
            : '• Reading the exact unit-circle coordinates at **$axisDeg°** gives **\$$fnTex $axisDeg^\\circ = $valStr\$**.',
        mathLinesLaTeX: [
          '$fnTex ${axisDeg}^\\circ = $valTex',
        ],
        isRuleRecall: steps.isEmpty,
      ));

      final String hTex =
          '\\textbf{Axis Angle: } $fnTex(${fmt(rawDeg)}^\\circ) = $valTex';

      return TrigRatiosResult(
        toolMode: 0,
        ruleRecallTitle: 'Quadrantal Angles (0°, 90°, 180°, 270°) Lie Directly on the Axes!',
        ruleRecallBody:
        'On the unit circle, **\$\\sin\\theta = y\$**, **\$\\cos\\theta = x\$**, and **\$\\tan\\theta = \\frac{y}{x}\$** — so **\$\\tan 90^\\circ\$** and **\$\\tan 270^\\circ\$** are undefined!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Normalized Angle': '$axisDeg^\\circ',
          'Exact Value ($fn $axisDeg°)': valTex,
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; $fnTex(${fmt(rawDeg)}^\\circ) = $valTex',
        ]),
        steps: steps,
        canvasData: TrigRatiosCanvasData(
          totalSteps: steps.length,
          visualKind: TrigRatiosVisualKind.unitCircleActsBoard,
          rayAnglesDeg: [axisDeg.toDouble()],
          activeQuadrants: const [],
          originalAngleDeg: rawDeg,
          referenceAngleDeg: axisDeg % 180 == 0 ? 0.0 : 90.0,
          showNegativeRotationArc: rawDeg < 0,
          ratioName: fn,
          signBadgeText: 'Axis Angle: $axisDeg°',
          raySummaryText: '$fn(${fmt(rawDeg)}°) = $valStr',
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: [steps.length],
          stage3HighlightSteps: [steps.length],
          headerLaTeX: hTex,
          subHeaderLaTeX: '$fnTex ${axisDeg}^\\circ = $valTex',
          card1Title: 'Angle',
          card1LaTeX: '$axisDeg^\\circ',
          card2Title: 'Location',
          card2LaTeX: '\\text{Coordinate Axis}',
          card3Title: 'Value',
          card3LaTeX: valTex,
          bottomSummaryLaTeX: '$fnTex(${fmt(rawDeg)}^\\circ) = $valTex',
        ),
      );
    }

    // Standard Quadrant 1, 2, 3, or 4 reduction (Matching Figs. 5.5–5.9 & Example 1!)
    int quad;
    double refDeg;
    String quadName;
    String quadRange;
    String refFormulaTex;
    String actsLetter;
    String actsPositiveList;
    bool isPositive;

    if (normDeg < 90.0) {
      quad = 1;
      refDeg = normDeg;
      quadName = '1st Quadrant';
      quadRange = '0° < θ < 90°';
      refFormulaTex = '${fmt(normDeg)}^\\circ';
      actsLetter = 'A (All positive)';
      actsPositiveList = 'sin, cos, and tan are ALL positive';
      isPositive = true;
    } else if (normDeg < 180.0) {
      quad = 2;
      refDeg = 180.0 - normDeg;
      quadName = '2nd Quadrant';
      quadRange = '90° < θ < 180°';
      refFormulaTex = '(180^\\circ - ${fmt(normDeg)}^\\circ) = \\mathbf{${fmt(refDeg)}^\\circ}';
      actsLetter = 'S (Sine positive)';
      actsPositiveList = 'ONLY sin is positive (cos & tan are negative)';
      isPositive = ratioType == 0;
    } else if (normDeg < 270.0) {
      quad = 3;
      refDeg = normDeg - 180.0;
      quadName = '3rd Quadrant';
      quadRange = '180° < θ < 270°';
      refFormulaTex = '(${fmt(normDeg)}^\\circ - 180^\\circ) = \\mathbf{${fmt(refDeg)}^\\circ}';
      actsLetter = 'T (Tangent positive)';
      actsPositiveList = 'ONLY tan is positive (sin & cos are negative)';
      isPositive = ratioType == 2;
    } else {
      quad = 4;
      refDeg = 360.0 - normDeg;
      quadName = '4th Quadrant';
      quadRange = '270° < θ < 360°';
      refFormulaTex = '(360^\\circ - ${fmt(normDeg)}^\\circ) = \\mathbf{${fmt(refDeg)}^\\circ}';
      actsLetter = 'C (Cosine positive)';
      actsPositiveList = 'ONLY cos is positive (sin & tan are negative)';
      isPositive = ratioType == 1;
    }

    final String signStr = isPositive ? '+' : '-';
    final String signWord = isPositive ? 'POSITIVE (+)' : 'NEGATIVE (−)';
    final double acuteMag = ratioType == 0
        ? math.sin(refDeg * _degToRad)
        : (ratioType == 1
        ? math.cos(refDeg * _degToRad)
        : math.tan(refDeg * _degToRad));
    final double finalVal = isPositive ? acuteMag : -acuteMag;
    final String mag4dp = fmt4Table(acuteMag);
    final String signed4dp = '$signStr$mag4dp';

    // Step 2: Locate Quadrant & Check ACTS/CAST Sign Rule
    final int quadStepIdx = stepNum;
    steps.add(TrigRatiosStep(
      stepNumber: stepNum++,
      ruleUsed: 'Locate Quadrant & Apply ACTS / CAST Sign Rule (Fig. 5.9)',
      title: 'Step ${stepNum - 1}: **${fmt(normDeg)}°** Lies in the **$quadName** ($quadRange) → **$fn** Is **$signWord**!',
      description:
      '• Since **${fmt(normDeg)}°** lies between **$quadRange**, the terminal ray **OP** is in the **$quadName**.\n'
          '• Checking the **ACTS** diagram (**Fig. 5.9**): **$actsLetter** → $actsPositiveList.\n'
          '• Therefore **$fn ${fmt(normDeg)}°** carries a **$signWord** sign!',
      mathLinesLaTeX: [
        '${fmt(normDeg)}^\\circ \\in \\text{$quadName } ($quadRange)',
        '\\text{ACTS Rule ($actsLetter): } $fnTex ${fmt(normDeg)}^\\circ \\text{ is } \\mathbf{\\text{${isPositive ? "POSITIVE (+)" : "NEGATIVE (-)"}}}',
      ],
      isRuleRecall: steps.isEmpty,
    ));

    // Step 3: Find Acute Reference Angle with the x-Axis
    final int refStepIdx = stepNum;
    steps.add(TrigRatiosStep(
      stepNumber: stepNum++,
      ruleUsed: 'Find Acute Reference Angle α Between Ray OP and the Horizontal x-Axis',
      title: 'Step ${stepNum - 1}: Reduce to Acute Angle **\$\\alpha = ${fmt(refDeg)}^\\circ\$** → **\$$fnTex ${fmt(normDeg)}^\\circ = $signStr$fnTex ${fmt(refDeg)}^\\circ\$**!',
      description: quad == 1
          ? '• Because **${fmt(normDeg)}°** is already an acute angle in the 1st Quadrant, its reference angle is simply **${fmt(refDeg)}°**:'
          : '• Always measure the acute reference angle **α** to the **horizontal x-axis** (180° or 360° — NEVER 90° or 270°!):',
      mathLinesLaTeX: [
        if (quad > 1) '\\alpha = $refFormulaTex',
        '$fnTex ${fmt(normDeg)}^\\circ = \\mathbf{$signStr$fnTex ${fmt(refDeg)}^\\circ}',
      ],
    ));

    // Step 4: Read Acute Value from 4-Figure Tables / Calculator & Apply Sign
    final int evalStepIdx = stepNum;
    steps.add(TrigRatiosStep(
      stepNumber: stepNum++,
      ruleUsed: 'Evaluate Acute Ratio (4-Figure Tables / Calculator) & Attach Quadrant Sign',
      title: 'Step ${stepNum - 1}: Look Up **$fn ${fmt(refDeg)}° = $mag4dp** → Final Value = **$signed4dp** ✓!',
      description:
      '• From 4-figure trigonometric tables (or calculator), **\$$fnTex ${fmt(refDeg)}^\\circ = $mag4dp\$**.\n'
          '• Attaching the **$quadName** sign (**$signStr**) gives the final answer **\$\\mathbf{$signed4dp}\$** (or **${finalVal.toStringAsFixed(3)}** to 3 d.p.):',
      mathLinesLaTeX: [
        '$fnTex ${fmt(refDeg)}^\\circ = $mag4dp \\quad (\\text{from 4-figure tables / calculator})',
        '\\therefore \\; $fnTex(${fmt(rawDeg)}^\\circ) = $signStr$fnTex ${fmt(refDeg)}^\\circ = \\mathbf{$signed4dp}',
      ],
    ));

    final String hTex =
        '\\textbf{Trig Ratio: } $fnTex(${fmt(rawDeg)}^\\circ) = $signStr$fnTex ${fmt(refDeg)}^\\circ = \\mathbf{$signed4dp}';

    return TrigRatiosResult(
      toolMode: 0,
      ruleRecallTitle: 'ACTS / CAST Rule: Find the Quadrant → Attach Sign → Measure Acute Angle to x-Axis!',
      ruleRecallBody:
      'Remember **ACTS** (Fig. 5.9): **1st Q (All +)**, **2nd Q (Sin +)** using **180° − θ**, **3rd Q (Tan +)** using **θ − 180°**, and **4th Q (Cos +)** using **360° − θ**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Quadrant & Sign': '\\text{$quadName } ($signStr)',
        'Acute Reduction': '$signStr$fnTex ${fmt(refDeg)}^\\circ',
        '4-Figure Table Value': '\\mathbf{$signed4dp}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; $fnTex(${fmt(rawDeg)}^\\circ) = $signStr$fnTex ${fmt(refDeg)}^\\circ = \\mathbf{$signed4dp}',
      ]),
      steps: steps,
      canvasData: TrigRatiosCanvasData(
        totalSteps: steps.length,
        visualKind: TrigRatiosVisualKind.unitCircleActsBoard,
        rayAnglesDeg: [normDeg],
        activeQuadrants: [quad],
        originalAngleDeg: rawDeg,
        referenceAngleDeg: refDeg,
        showNegativeRotationArc: rawDeg < 0,
        ratioName: fn,
        signBadgeText: '$quadName: $fn is $signWord',
        raySummaryText:
        '$fn(${fmt(rawDeg)}°) = $signStr$fn ${fmt(refDeg)}° = $signed4dp',
        stage1HighlightSteps: [1, quadStepIdx],
        stage2HighlightSteps: [refStepIdx],
        stage3HighlightSteps: [evalStepIdx],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{$quadName} \\implies \\alpha = ${fmt(refDeg)}^\\circ \\implies $fnTex(${fmt(rawDeg)}^\\circ) = \\mathbf{$signed4dp}',
        card1Title: 'Quadrant',
        card1LaTeX: '\\text{$quadName}',
        card2Title: 'Reduced Form',
        card2LaTeX: '$signStr$fnTex ${fmt(refDeg)}^\\circ',
        card3Title: 'Final Value',
        card3LaTeX: '\\mathbf{$signed4dp}',
        bottomSummaryLaTeX:
        '\\therefore \\; $fnTex(${fmt(rawDeg)}^\\circ) = \\mathbf{$signed4dp}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: SOLVE TRIG EQUATION sin θ = k, cos θ = k, tan θ = k (EX. 2 & EX. 5a Q2–3)
  // ===========================================================================

  static TrigRatiosResult _solveTrigEquationForTheta({
    required int ratioType,
    required bool restrictTo180,
    required String valueRaw,
  }) {
    final double k = _parseNumber(valueRaw, 'Trigonometric Ratio Value (k)');
    final String fn = ratioNames[ratioType];
    final String fnTex = '\\$fn';
    final String rangeText = restrictTo180 ? '0° to 180°' : '0° to 360°';

    // Domain validation for sin and cos!
    if ((ratioType == 0 || ratioType == 1) && k.abs() > 1.0 + _eps) {
      throw FormatException(
        'No real angle θ exists! For every angle θ, $fn θ must lie between −1 and +1 (because Opposite ≤ Hypotenuse and Adjacent ≤ Hypotenuse). You entered $k.',
      );
    }

    final List<String> given = [
      'Equation to solve: $fn θ = ${fmt(k, decimals: 4)}',
      'Required interval for θ: $rangeText',
    ];

    // Special case k == 0
    if (k.abs() < 1e-9) {
      final List<double> sols = ratioType == 1
          ? (restrictTo180 ? [90.0] : [90.0, 270.0])
          : (restrictTo180 ? [0.0, 180.0] : [0.0, 180.0, 360.0]);
      final String solsTex = sols.map(fmtDeg1LaTeX).join(', \\; ');

      final steps = [
        TrigRatiosStep(
          stepNumber: 1,
          ruleUsed: 'Axis Angles Where $fn θ = 0',
          title: 'Step 1: Read All Angles Where **$fn θ = 0** in **$rangeText** → **\$$solsTex\$** ✓!',
          description:
          '• On the unit circle, **$fn θ = 0** at the coordinate axis angles **$solsTex** within **$rangeText**.',
          mathLinesLaTeX: [
            '$fnTex\\theta = 0 \\implies \\theta = \\mathbf{$solsTex}',
          ],
          isRuleRecall: true,
        ),
      ];

      final String hTex = '\\textbf{Solve Trig Equation: } $fnTex\\theta = 0 \\implies \\theta = \\mathbf{$solsTex}';
      return TrigRatiosResult(
        toolMode: 1,
        ruleRecallTitle: 'Zero Ratio ($fn θ = 0) Occurs Directly on the Coordinate Axes!',
        ruleRecallBody:
        'sin θ = 0 and tan θ = 0 on the horizontal x-axis (0°, 180°, 360°), while cos θ = 0 on the vertical y-axis (90°, 270°)!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {'Solution(s) ($rangeText)': '\\mathbf{$solsTex}'},
        workingsLaTeX: _buildProtocol(hTex, given, steps, ['\\therefore \\; \\theta = \\mathbf{$solsTex}']),
        steps: steps,
        canvasData: TrigRatiosCanvasData(
          totalSteps: 1,
          visualKind: TrigRatiosVisualKind.unitCircleActsBoard,
          rayAnglesDeg: sols.where((a) => a < 360.0).toList(),
          activeQuadrants: const [],
          ratioName: fn,
          signBadgeText: '$fn θ = 0 (Axis Angles)',
          raySummaryText: 'θ = ${sols.map(fmtDeg1).join(", ")}',
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\theta \\in [$rangeText] \\implies \\theta = \\mathbf{$solsTex}',
          card1Title: 'Equation',
          card1LaTeX: '$fnTex\\theta = 0',
          card2Title: 'Range',
          card2LaTeX: '\\text{$rangeText}',
          card3Title: 'Solutions',
          card3LaTeX: '\\mathbf{$solsTex}',
          bottomSummaryLaTeX: '\\therefore \\; \\theta = \\mathbf{$solsTex}',
        ),
      );
    }

    // Special case |k| == 1 for sin or cos
    if ((ratioType == 0 || ratioType == 1) && (k.abs() - 1.0).abs() < 1e-7) {
      final double exactAxis = ratioType == 0
          ? (k > 0 ? 90.0 : 270.0)
          : (k > 0 ? 0.0 : 180.0);
      final bool inRange = !restrictTo180 || exactAxis <= 180.0;
      final String ansTex = inRange ? '\\mathbf{${fmtDeg1LaTeX(exactAxis)}}' : '\\text{No solution in } 0^\\circ\\text{–}180^\\circ';

      final steps = [
        TrigRatiosStep(
          stepNumber: 1,
          ruleUsed: 'Extreme Unit-Circle Value ($fn θ = ${k > 0 ? "+1" : "−1"})',
          title: 'Step 1: **$fn θ = ${k > 0 ? "1" : "−1"}** Occurs at **${fmtDeg1(exactAxis)}**!',
          description: inRange
              ? '• On the unit circle, **$fn θ** reaches **${k > 0 ? "+1" : "−1"}** at **${fmtDeg1(exactAxis)}**, which lies inside **$rangeText**.'
              : '• **$fn θ = −1** occurs only at **270°**, which lies outside the interval **0° to 180°**.',
          mathLinesLaTeX: ['$fnTex\\theta = ${k > 0 ? "1" : "-1"} \\implies \\theta = $ansTex'],
          isRuleRecall: true,
        ),
      ];

      final String hTex = '\\textbf{Solve Trig Equation: } $fnTex\\theta = ${k > 0 ? "1" : "-1"} \\implies \\theta = $ansTex';
      return TrigRatiosResult(
        toolMode: 1,
        ruleRecallTitle: 'Maximum (+1) and Minimum (−1) Occur Once Per Full 360° Revolution!',
        ruleRecallBody: 'sin 90° = 1, sin 270° = −1, cos 0° = 1, and cos 180° = −1.',
        givenSummaryItems: given,
        finalAnswersLaTeX: {'Solution ($rangeText)': ansTex},
        workingsLaTeX: _buildProtocol(hTex, given, steps, ['\\therefore \\; \\theta = $ansTex']),
        steps: steps,
        canvasData: TrigRatiosCanvasData(
          totalSteps: 1,
          visualKind: TrigRatiosVisualKind.unitCircleActsBoard,
          rayAnglesDeg: inRange ? [exactAxis] : const [],
          activeQuadrants: const [],
          ratioName: fn,
          signBadgeText: '$fn θ = ${k > 0 ? "1" : "−1"}',
          raySummaryText: inRange ? 'θ = ${fmtDeg1(exactAxis)}' : 'No solution in 0°–180°',
          headerLaTeX: hTex,
          subHeaderLaTeX: '$fnTex\\theta = ${k > 0 ? "1" : "-1"} \\implies \\theta = $ansTex',
          card1Title: 'Equation',
          card1LaTeX: '$fnTex\\theta = ${k > 0 ? "1" : "-1"}',
          card2Title: 'Range',
          card2LaTeX: '\\text{$rangeText}',
          card3Title: 'Solution',
          card3LaTeX: ansTex,
          bottomSummaryLaTeX: '\\therefore \\; \\theta = $ansTex',
        ),
      );
    }

    // General Inverse Trig Solver (Matches Worked Example 2a–2d & Ex. 5a Q2–Q3!)
    final bool isPos = k > 0;
    final double absK = k.abs();
    final double acuteAlpha = ratioType == 0
        ? math.asin(absK.clamp(0.0, 1.0)) * _radToDeg
        : (ratioType == 1
        ? math.acos(absK.clamp(0.0, 1.0)) * _radToDeg
        : math.atan(absK) * _radToDeg);
    final double alphaRounded = double.parse(acuteAlpha.toStringAsFixed(1));
    final String absKStr = fmt(absK, decimals: 4);
    final String kStr = fmt(k, decimals: 4);

    // Determine the two quadrants on 0°–360° using ACTS!
    final List<int> quads360;
    final String quadExplain;
    if (ratioType == 0) {
      quads360 = isPos ? [1, 2] : [3, 4];
      quadExplain = isPos
          ? '1st and 2nd quadrants (A and S in ACTS)'
          : '3rd and 4th quadrants (T and C in ACTS)';
    } else if (ratioType == 1) {
      quads360 = isPos ? [1, 4] : [2, 3];
      quadExplain = isPos
          ? '1st and 4th quadrants (A and C in ACTS)'
          : '2nd and 3rd quadrants (S and T in ACTS)';
    } else {
      quads360 = isPos ? [1, 3] : [2, 4];
      quadExplain = isPos
          ? '1st and 3rd quadrants (A and T in ACTS)'
          : '2nd and 4th quadrants (S and C in ACTS)';
    }

    double angleForQuad(int q) {
      switch (q) {
        case 1:
          return alphaRounded;
        case 2:
          return double.parse((180.0 - alphaRounded).toStringAsFixed(1));
        case 3:
          return double.parse((180.0 + alphaRounded).toStringAsFixed(1));
        case 4:
        default:
          return double.parse((360.0 - alphaRounded).toStringAsFixed(1));
      }
    }

    String formulaForQuadTex(int q, double res) {
      switch (q) {
        case 1:
          return '\\text{1st Quadrant: } \\theta = \\alpha = \\mathbf{${fmtDeg1LaTeX(res)}}';
        case 2:
          return '\\text{2nd Quadrant: } \\theta = 180^\\circ - ${fmtDeg1LaTeX(alphaRounded)} = \\mathbf{${fmtDeg1LaTeX(res)}}';
        case 3:
          return '\\text{3rd Quadrant: } \\theta = 180^\\circ + ${fmtDeg1LaTeX(alphaRounded)} = \\mathbf{${fmtDeg1LaTeX(res)}}';
        case 4:
        default:
          return '\\text{4th Quadrant: } \\theta = 360^\\circ - ${fmtDeg1LaTeX(alphaRounded)} = \\mathbf{${fmtDeg1LaTeX(res)}}';
      }
    }

    final List<({int q, double deg})> allCandidates = [
      for (final q in quads360) (q: q, deg: angleForQuad(q)),
    ];
    final List<({int q, double deg})> validSolutions = restrictTo180
        ? allCandidates.where((c) => c.deg <= 180.0 + _eps).toList()
        : allCandidates;

    final List<TrigRatiosStep> steps = [
      TrigRatiosStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 (Ignore Minus Sign First!): Find Positive Acute Reference Angle α',
        title: 'Step 1: Find Acute Reference Angle **\$\\alpha = $fnTex^{-1}($absKStr) = ${fmtDeg1LaTeX(alphaRounded)}\$**!',
        description: isPos
            ? '• Use 4-figure tables (or **\$\\text{SHIFT} \\to $fn\$** on a calculator) to find the acute angle whose **$fn** is **$absKStr**:'
            : '• **Important Rule (Example 2c & 2d):** First IGNORE the minus sign and find the **positive acute reference angle α** whose **$fn** is **+$absKStr** (we will use the minus sign in Step 2 to pick the exact quadrants!):',
        mathLinesLaTeX: [
          '\\alpha = $fnTex^{-1}($absKStr) = ${acuteAlpha.toStringAsFixed(2)}^\\circ \\approx \\mathbf{${fmtDeg1LaTeX(alphaRounded)}} \\quad (\\text{to 1 d.p.})',
        ],
        isRuleRecall: true,
      ),
      TrigRatiosStep(
        stepNumber: 2,
        ruleUsed: 'Apply ACTS / CAST Rule to Select the Matching Quadrants',
        title: 'Step 2: Since **$fn θ** Is **${isPos ? "Positive (+)" : "Negative (−)"}**, **θ** Lies in the **$quadExplain**!',
        description:
        '• Look at the sign of **$kStr**: **$fn θ** is **${isPos ? "positive" : "negative"}**, so the terminal ray **OP** lies in the **$quadExplain**.\n'
            '${restrictTo180 ? "• Because the question restricts **θ** to **0° – 180°**, we ONLY keep angles in the **1st and 2nd quadrants**!" : "• Since the question asks for **0° – 360°**, BOTH quadrants produce valid solutions!"}',
        mathLinesLaTeX: [
          '$fnTex\\theta = $kStr \\; (${isPos ? "> 0" : "< 0"}) \\implies \\theta \\in \\text{$quadExplain}',
        ],
      ),
      TrigRatiosStep(
        stepNumber: 3,
        ruleUsed: 'Compute Quadrant Angle(s) Using α = ${fmtDeg1(alphaRounded)} & Filter to $rangeText',
        title: validSolutions.isEmpty
            ? 'Step 3: No Solution Lies Inside **0° to 180°**!'
            : 'Step 3: Final Angle${validSolutions.length > 1 ? "s" : ""} → **\$\\theta = ${validSolutions.map((c) => fmtDeg1LaTeX(c.deg)).join(" \\text{ or } ")}\$** ✓!',
        description: validSolutions.isEmpty
            ? '• Both **3rd Quadrant (${fmtDeg1(allCandidates[0].deg)})** and **4th Quadrant (${fmtDeg1(allCandidates[1].deg)})** exceed **180°**, so there is **no solution** for **$fn θ = $kStr** between **0° and 180°** (sine is always positive in 0°–180°!).'
            : '• Substitute **\$\\alpha = ${fmtDeg1LaTeX(alphaRounded)}\$** into each quadrant formula${restrictTo180 && validSolutions.length < allCandidates.length ? " and discard angles > 180°" : ""}:',
        mathLinesLaTeX: [
          for (final c in allCandidates)
            restrictTo180 && c.deg > 180.0
                ? '${formulaForQuadTex(c.q, c.deg)} \\quad (\\text{Outside } 0^\\circ\\text{–}180^\\circ \\text{ — excluded})'
                : formulaForQuadTex(c.q, c.deg),
          if (validSolutions.isNotEmpty)
            '\\therefore \\; \\theta = ${validSolutions.map((c) => "\\mathbf{${fmtDeg1LaTeX(c.deg)}}").join(" \\quad \\text{or} \\quad ")} \\quad (\\text{to 1 d.p.})',
        ],
      ),
    ];

    final String ansShortTex = validSolutions.isEmpty
        ? '\\text{No solution in } 0^\\circ\\text{–}180^\\circ'
        : validSolutions.map((c) => fmtDeg1LaTeX(c.deg)).join(' \\text{ or } ');

    final String hTex =
        '\\textbf{Solve Trig Equation: } $fnTex\\theta = $kStr \\; ($rangeText) \\implies \\theta = \\mathbf{$ansShortTex}';

    final Map<String, String> answers = {
      'Acute Ref. Angle (α)': '\\mathbf{${fmtDeg1LaTeX(alphaRounded)}}',
      'Valid Quadrant(s)': validSolutions.isEmpty
          ? '\\text{None in } 0^\\circ\\text{–}180^\\circ'
          : validSolutions.map((c) => 'Q${c.q}').join(' \\& '),
      'Final Solution(s)': '\\mathbf{$ansShortTex}',
    };
    for (int i = 0; i < validSolutions.length; i++) {
      answers['Angle θ${i + 1} (Nearest Min.)'] =
      '${fmtDeg1LaTeX(validSolutions[i].deg)} \\; (${toDmsPlain(validSolutions[i].deg)})';
    }

    return TrigRatiosResult(
      toolMode: 1,
      ruleRecallTitle: 'Always Find the Positive Acute Angle α First, Then Use ACTS to Place It!',
      ruleRecallBody:
      'Never press **\$\\sin^{-1}\$**, **\$\\cos^{-1}\$**, or **\$\\tan^{-1}\$** on a negative number directly in SS2! Drop the minus sign to get **\$\\alpha = ${fmtDeg1LaTeX(alphaRounded)}\$**, then apply **180° − α**, **180° + α**, or **360° − α**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        validSolutions.isEmpty
            ? '\\therefore \\; \\text{No solution exists in } 0^\\circ < \\theta < 180^\\circ.'
            : '\\therefore \\; \\theta = \\mathbf{$ansShortTex}',
      ]),
      steps: steps,
      canvasData: TrigRatiosCanvasData(
        totalSteps: steps.length,
        visualKind: TrigRatiosVisualKind.unitCircleActsBoard,
        rayAnglesDeg: validSolutions.map((c) => c.deg).toList(),
        activeQuadrants: validSolutions.map((c) => c.q).toList(),
        originalAngleDeg:
        validSolutions.isNotEmpty ? validSolutions.first.deg : alphaRounded,
        referenceAngleDeg: alphaRounded,
        ratioName: fn,
        signBadgeText: '$fn θ = $kStr ($rangeText)',
        raySummaryText: validSolutions.isEmpty
            ? 'No solution in 0°–180°'
            : 'Ref α = ${fmtDeg1(alphaRounded)}  →  θ = ${validSolutions.map((c) => fmtDeg1(c.deg)).join(" or ")}',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\alpha = ${fmtDeg1LaTeX(alphaRounded)} \\implies \\theta = \\mathbf{$ansShortTex}',
        card1Title: 'Ref. Angle α',
        card1LaTeX: fmtDeg1LaTeX(alphaRounded),
        card2Title: 'Quadrant(s)',
        card2LaTeX: validSolutions.isEmpty
            ? '\\text{None}'
            : validSolutions.map((c) => 'Q${c.q}').join(', \\; '),
        card3Title: 'Solution(s)',
        card3LaTeX: '\\mathbf{$ansShortTex}',
        bottomSummaryLaTeX: '\\therefore \\; \\theta = \\mathbf{$ansShortTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: RIGHT-ANGLED TRIANGLE SOH-CAH-TOA REVISION (FIG. 5.1, PAGE 48)
  // ===========================================================================

  static TrigRatiosResult _solveRightTriangleSohCahToa({
    required int pairMode, // 0 = Opp & Adj, 1 = Opp & Hyp, 2 = Adj & Hyp
    required String p1Raw,
    required String p2Raw,
  }) {
    double opp;
    double adj;
    double hyp;
    String pythStepTitle;
    List<String> pythLines;

    if (pairMode == 0) {
      opp = _parseNumber(p1Raw, 'Opposite Side |MP|');
      adj = _parseNumber(p2Raw, 'Adjacent Side |OM|');
      if (opp <= 0 || adj <= 0) {
        throw const FormatException('Both side lengths must be greater than 0.');
      }
      final double hypSq = opp * opp + adj * adj;
      hyp = math.sqrt(hypSq);
      pythStepTitle =
      'Step 1: Find Hypotenuse **|OP|** via Pythagoras → **|OP| = ${fmt(hyp, decimals: 3)}**!';
      pythLines = [
        '|OP|^2 = |MP|^2 + |OM|^2 = ${fmt(opp)}^2 + ${fmt(adj)}^2',
        '|OP|^2 = ${fmt(opp * opp)} + ${fmt(adj * adj)} = ${fmt(hypSq)}',
        '|OP| = \\sqrt{${fmt(hypSq)}} = \\mathbf{${fmt(hyp, decimals: 4)}}',
      ];
    } else if (pairMode == 1) {
      opp = _parseNumber(p1Raw, 'Opposite Side |MP|');
      hyp = _parseNumber(p2Raw, 'Hypotenuse |OP|');
      if (opp <= 0 || hyp <= 0 || opp >= hyp - _eps) {
        throw const FormatException(
          'Hypotenuse |OP| must be strictly longer than Opposite side |MP| (and both > 0).',
        );
      }
      final double adjSq = hyp * hyp - opp * opp;
      adj = math.sqrt(adjSq);
      pythStepTitle =
      'Step 1: Find Adjacent **|OM|** via Pythagoras → **|OM| = ${fmt(adj, decimals: 3)}**!';
      pythLines = [
        '|OM|^2 = |OP|^2 - |MP|^2 = ${fmt(hyp)}^2 - ${fmt(opp)}^2',
        '|OM|^2 = ${fmt(hyp * hyp)} - ${fmt(opp * opp)} = ${fmt(adjSq)}',
        '|OM| = \\sqrt{${fmt(adjSq)}} = \\mathbf{${fmt(adj, decimals: 4)}}',
      ];
    } else {
      adj = _parseNumber(p1Raw, 'Adjacent Side |OM|');
      hyp = _parseNumber(p2Raw, 'Hypotenuse |OP|');
      if (adj <= 0 || hyp <= 0 || adj >= hyp - _eps) {
        throw const FormatException(
          'Hypotenuse |OP| must be strictly longer than Adjacent side |OM| (and both > 0).',
        );
      }
      final double oppSq = hyp * hyp - adj * adj;
      opp = math.sqrt(oppSq);
      pythStepTitle =
      'Step 1: Find Opposite **|MP|** via Pythagoras → **|MP| = ${fmt(opp, decimals: 3)}**!';
      pythLines = [
        '|MP|^2 = |OP|^2 - |OM|^2 = ${fmt(hyp)}^2 - ${fmt(adj)}^2',
        '|MP|^2 = ${fmt(hyp * hyp)} - ${fmt(adj * adj)} = ${fmt(oppSq)}',
        '|MP| = \\sqrt{${fmt(oppSq)}} = \\mathbf{${fmt(opp, decimals: 4)}}',
      ];
    }

    final double sinVal = opp / hyp;
    final double cosVal = adj / hyp;
    final double tanVal = opp / adj;
    final double thetaDeg = math.atan2(opp, adj) * _radToDeg;

    final List<String> given = [
      'Right-angled △OMP (Fig. 5.1) with ∠OMP = 90° and acute angle θ = ∠MOP',
      'Opposite |MP| = ${fmt(opp, decimals: 3)}, Adjacent |OM| = ${fmt(adj, decimals: 3)}, Hypotenuse |OP| = ${fmt(hyp, decimals: 3)}',
    ];

    final List<TrigRatiosStep> steps = [
      TrigRatiosStep(
        stepNumber: 1,
        ruleUsed: 'Pythagoras’ Theorem in Right-Angled △OMP (|OP|² = |MP|² + |OM|²)',
        title: pythStepTitle,
        description:
        '• In right-angled **\$\\triangle OMP\$** (**\$\\angle OMP = 90^\\circ\$**), use Pythagoras’ theorem to find the missing third side:',
        mathLinesLaTeX: pythLines,
        isRuleRecall: true,
      ),
      TrigRatiosStep(
        stepNumber: 2,
        ruleUsed: 'SOH-CAH-TOA Definitions (Fig. 5.1, Page 48)',
        title: 'Step 2: Compute **sin θ**, **cos θ**, and **tan θ** Using SOH-CAH-TOA!',
        description:
        '• Substitute **\$\\text{opp} = |MP| = ${fmt(opp, decimals: 3)}\$**, **\$\\text{adj} = |OM| = ${fmt(adj, decimals: 3)}\$**, and **\$\\text{hyp} = |OP| = ${fmt(hyp, decimals: 3)}\$**:',
        mathLinesLaTeX: [
          '\\sin\\theta = \\frac{|MP|}{|OP|} = \\frac{${fmt(opp, decimals: 3)}}{${fmt(hyp, decimals: 3)}} = \\mathbf{${fmt4Table(sinVal)}}',
          '\\cos\\theta = \\frac{|OM|}{|OP|} = \\frac{${fmt(adj, decimals: 3)}}{${fmt(hyp, decimals: 3)}} = \\mathbf{${fmt4Table(cosVal)}}',
          '\\tan\\theta = \\frac{|MP|}{|OM|} = \\frac{${fmt(opp, decimals: 3)}}{${fmt(adj, decimals: 3)}} = \\mathbf{${fmt4Table(tanVal)}}',
        ],
      ),
      TrigRatiosStep(
        stepNumber: 3,
        ruleUsed: 'Inverse Trigonometric Ratio to Find Acute Angle θ',
        title: 'Step 3: Acute Angle **\$\\theta = ${fmtDeg1LaTeX(thetaDeg)}\$** (**${toDmsPlain(thetaDeg)}**) ✓!',
        description:
        '• Apply **\$\\tan^{-1}\$** (or **\$\\sin^{-1}\$** / **\$\\cos^{-1}\$**) to find the exact acute angle **θ**:',
        mathLinesLaTeX: [
          '\\theta = \\tan^{-1}\\left(${fmt4Table(tanVal)}\\right) = \\mathbf{${fmtDeg1LaTeX(thetaDeg)}} \\quad (\\text{or } ${toDmsPlain(thetaDeg)})',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Fig. 5.1 SOH-CAH-TOA: } \\sin\\theta = ${fmt4Table(sinVal)}, \\; \\cos\\theta = ${fmt4Table(cosVal)}, \\; \\tan\\theta = ${fmt4Table(tanVal)}';

    return TrigRatiosResult(
      toolMode: 2,
      ruleRecallTitle: 'SOH-CAH-TOA Revision (Fig. 5.1): sin = Opp/Hyp, cos = Adj/Hyp, tan = Opp/Adj!',
      ruleRecallBody:
      'In right-angled **\$\\triangle OMP\$**, identify the **Hypotenuse** opposite **\$90^\\circ\$**, the **Opposite** side across from **θ**, and the **Adjacent** side beside **θ**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'sin θ (Opp / Hyp)': '\\mathbf{${fmt4Table(sinVal)}}',
        'cos θ (Adj / Hyp)': '\\mathbf{${fmt4Table(cosVal)}}',
        'tan θ (Opp / Adj)': '\\mathbf{${fmt4Table(tanVal)}}',
        'Acute Angle θ': '\\mathbf{${fmtDeg1LaTeX(thetaDeg)}} \\; (${toDmsPlain(thetaDeg)})',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\sin\\theta = \\mathbf{${fmt4Table(sinVal)}}, \\quad \\cos\\theta = \\mathbf{${fmt4Table(cosVal)}}, \\quad \\tan\\theta = \\mathbf{${fmt4Table(tanVal)}}, \\quad \\theta = \\mathbf{${fmtDeg1LaTeX(thetaDeg)}}',
      ]),
      steps: steps,
      canvasData: TrigRatiosCanvasData(
        totalSteps: steps.length,
        visualKind: TrigRatiosVisualKind.rightTriangleSohCahToaBoard,
        oppLen: opp,
        adjLen: adj,
        hypLen: hyp,
        oppLabel: 'Opp |MP| = ${fmt(opp, decimals: 2)}',
        adjLabel: 'Adj |OM| = ${fmt(adj, decimals: 2)}',
        hypLabel: 'Hyp |OP| = ${fmt(hyp, decimals: 2)}',
        acuteThetaLabel: 'θ = ${fmtDeg1(thetaDeg)}',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '|MP| = ${fmt(opp, decimals: 2)}, \\; |OM| = ${fmt(adj, decimals: 2)}, \\; |OP| = ${fmt(hyp, decimals: 2)} \\implies \\theta = \\mathbf{${fmtDeg1LaTeX(thetaDeg)}}',
        card1Title: 'sin θ',
        card1LaTeX: '\\mathbf{${fmt4Table(sinVal)}}',
        card2Title: 'cos θ',
        card2LaTeX: '\\mathbf{${fmt4Table(cosVal)}}',
        card3Title: 'tan θ',
        card3LaTeX: '\\mathbf{${fmt4Table(tanVal)}}',
        bottomSummaryLaTeX:
        '\\theta = \\mathbf{${fmtDeg1LaTeX(thetaDeg)}} \\quad (${toDmsPlain(thetaDeg)})',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: DEGREES & MINUTES CONVERTER (D°M' ↔ D.d° — PREP FOR SECTION 5.2!)
  // ===========================================================================

  static TrigRatiosResult _solveDegreesMinutesConverter({
    required bool toDms,
    required String p1Raw,
    required String p2Raw,
  }) {
    if (!toDms) {
      // D° M' -> Decimal Degrees (e.g. 63° 18' -> 63 + 18/60 = 63.3°)
      final int d = _parseNumber(p1Raw, 'Whole Degrees (D)').round();
      final double m = p2Raw.trim().isEmpty
          ? 0.0
          : _parseNumber(p2Raw, 'Minutes (M)');
      if (m < 0 || m >= 60) {
        throw const FormatException('Minutes M must be between 0 and 59.9.');
      }
      final double fracDeg = m / 60.0;
      final double decDeg = d >= 0 ? (d + fracDeg) : (d - fracDeg);
      final String decStr = fmt(decDeg, decimals: 4);

      final given = [
        'Angle in degrees & minutes: $d°${fmt(m)}\'',
        'Conversion fact: 1° = 60\' (so divide minutes by 60)',
      ];
      final steps = [
        TrigRatiosStep(
          stepNumber: 1,
          ruleUsed: 'Divide Minutes by 60 (Since 60 Minutes = 1 Degree)',
          title: 'Step 1: Convert **${fmt(m)}\'** to Decimal Degrees → **${fmt(fracDeg, decimals: 4)}°**!',
          description:
          '• Just like converting minutes to hours, divide **${fmt(m)}** by **60**:',
          mathLinesLaTeX: [
            '${fmt(m)}\' = \\frac{${fmt(m)}}{60}^\\circ = \\mathbf{${fmt(fracDeg, decimals: 4)}^\\circ}',
          ],
          isRuleRecall: true,
        ),
        TrigRatiosStep(
          stepNumber: 2,
          ruleUsed: 'Add Decimal Part to Whole Degrees',
          title: 'Step 2: Add to **$d°** → **\$$decStr^\\circ\$** ✓!',
          description:
          '• Combine the whole degrees with the decimal degrees:',
          mathLinesLaTeX: [
            '$d^\\circ ${fmt(m)}\' = $d^\\circ + ${fmt(fracDeg, decimals: 4)}^\\circ = \\mathbf{$decStr^\\circ}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Convert to Decimal Degrees: } $d^\\circ ${fmt(m)}\' = \\mathbf{$decStr^\\circ}';

      return TrigRatiosResult(
        toolMode: 3,
        ruleRecallTitle: 'Degrees & Minutes Rule: 1° = 60\' — Divide Minutes by 60 to Get Decimal Degrees!',
        ruleRecallBody:
        'You will use this exact conversion in Section 5.2 (Example 5: **\$63^\\circ 18\' = 63\\frac{18}{60}^\\circ = 63.3^\\circ\$** and WAEC problems)!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Input (D°M\')': '$d^\\circ ${fmt(m)}\'',
          'Minutes ÷ 60': '${fmt(fracDeg, decimals: 4)}^\\circ',
          'Decimal Degrees': '\\mathbf{$decStr^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; $d^\\circ ${fmt(m)}\' = \\mathbf{$decStr^\\circ}',
        ]),
        steps: steps,
        canvasData: TrigRatiosCanvasData(
          totalSteps: steps.length,
          visualKind: TrigRatiosVisualKind.dmsConversionFlowBoard,
          dmsInputPlain: '$d° ${fmt(m)}\'',
          dmsMidStepPlain: '$d° + (${fmt(m)} ÷ 60)° = $d° + ${fmt(fracDeg, decimals: 4)}°',
          dmsOutputPlain: '$decStr°',
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX: '$d^\\circ + \\frac{${fmt(m)}}{60}^\\circ = \\mathbf{$decStr^\\circ}',
          card1Title: 'Given D°M\'',
          card1LaTeX: '$d^\\circ ${fmt(m)}\'',
          card2Title: 'M ÷ 60',
          card2LaTeX: '${fmt(fracDeg, decimals: 4)}^\\circ',
          card3Title: 'Decimal Degrees',
          card3LaTeX: '\\mathbf{$decStr^\\circ}',
          bottomSummaryLaTeX: '$d^\\circ ${fmt(m)}\' = \\mathbf{$decStr^\\circ}',
        ),
      );
    }

    // Decimal Degrees -> D° M' (e.g. 41.89° -> 41° + 0.89 × 60' = 41° 53.4' ≈ 41° 53')
    final double rawDec = _parseNumber(p1Raw, 'Decimal Angle (degrees)');
    final bool neg = rawDec < 0;
    final double absDec = rawDec.abs();
    int wholeDeg = absDec.floor();
    final double fracPart = absDec - wholeDeg;
    final double exactMins = fracPart * 60.0;
    int roundedMins = exactMins.round();
    if (roundedMins == 60) {
      wholeDeg += 1;
      roundedMins = 0;
    }
    final String signedDms =
        '${neg ? "-" : ""}$wholeDeg^\\circ ${roundedMins.toString().padLeft(2, '0')}\'';
    final String signedDmsPlain =
        '${neg ? "-" : ""}$wholeDeg°${roundedMins.toString().padLeft(2, '0')}\'';

    final given = [
      'Angle in decimal degrees: ${fmt(rawDec, decimals: 4)}°',
      'Conversion fact: 1° = 60\' (multiply the decimal part by 60)',
    ];
    final steps = [
      TrigRatiosStep(
        stepNumber: 1,
        ruleUsed: 'Separate Whole Degrees & Multiply Decimal Fraction by 60',
        title: 'Step 1: Whole Part = **$wholeDeg°**, Multiply **${fmt(fracPart, decimals: 4)} × 60** = **${fmt(exactMins, decimals: 2)}\'**!',
        description:
        '• Keep the whole degrees (**$wholeDeg°**) and multiply ONLY the decimal part (**${fmt(fracPart, decimals: 4)}**) by **60**:',
        mathLinesLaTeX: [
          '${fmt(absDec, decimals: 4)}^\\circ = $wholeDeg^\\circ + (${fmt(fracPart, decimals: 4)} \\times 60)\'',
          '= $wholeDeg^\\circ + ${fmt(exactMins, decimals: 2)}\'',
        ],
        isRuleRecall: true,
      ),
      TrigRatiosStep(
        stepNumber: 2,
        ruleUsed: 'Round Minutes to the Nearest Whole Minute',
        title: 'Step 2: Final Angle (Nearest Minute) = **$signedDmsPlain** ✓!',
        description:
        '• Round **${fmt(exactMins, decimals: 2)}\'** to the nearest whole minute (**$roundedMins\'**):',
        mathLinesLaTeX: [
          '\\therefore \\; ${fmt(rawDec, decimals: 4)}^\\circ \\approx \\mathbf{$signedDms} \\quad (\\text{to the nearest minute})',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Convert to Degrees \\& Minutes: } ${fmt(rawDec, decimals: 4)}^\\circ \\approx \\mathbf{$signedDms}';

    return TrigRatiosResult(
      toolMode: 3,
      ruleRecallTitle: 'Decimal Degrees → D°M\' (Page 53 Note): Multiply the Decimal Part by 60!',
      ruleRecallBody:
      'Just as shown on page 53 (**\$41.89^\\circ = 41^\\circ + (0.89 \\times 60)\' = 41^\\circ 53.4\' \\approx 41^\\circ 53\'\$**), multiply the decimal fraction by **60** and round to the nearest minute!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Decimal Input': '${fmt(rawDec, decimals: 4)}^\\circ',
        'Exact Minutes': '${fmt(exactMins, decimals: 2)}\'',
        'Nearest Minute': '\\mathbf{$signedDms}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; ${fmt(rawDec, decimals: 4)}^\\circ \\approx \\mathbf{$signedDms}',
      ]),
      steps: steps,
      canvasData: TrigRatiosCanvasData(
        totalSteps: steps.length,
        visualKind: TrigRatiosVisualKind.dmsConversionFlowBoard,
        dmsInputPlain: '${fmt(rawDec, decimals: 4)}°',
        dmsMidStepPlain:
        '$wholeDeg° + (${fmt(fracPart, decimals: 4)} × 60)\' = $wholeDeg° ${fmt(exactMins, decimals: 1)}\'',
        dmsOutputPlain: '$signedDmsPlain (nearest min.)',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '${fmt(rawDec, decimals: 4)}^\\circ = $wholeDeg^\\circ + ${fmt(exactMins, decimals: 2)}\' \\approx \\mathbf{$signedDms}',
        card1Title: 'Whole Degrees',
        card1LaTeX: '$wholeDeg^\\circ',
        card2Title: 'Decimal × 60',
        card2LaTeX: '${fmt(exactMins, decimals: 2)}\'',
        card3Title: 'Nearest Minute',
        card3LaTeX: '\\mathbf{$signedDms}',
        bottomSummaryLaTeX: '${fmt(rawDec, decimals: 4)}^\\circ \\approx \\mathbf{$signedDms}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: ACTS / CAST & FOUR-QUADRANT SUMMARY GUIDE (FIGS. 5.5–5.9 & p. 55)
  // ===========================================================================

  static TrigRatiosResult _solveActsConceptGuide() {
    const List<String> given = [
      'Complete 4-Quadrant Reference Table (Section 5.1, Figs. 5.5–5.9 & Summary p. 55)',
    ];

    const List<TrigRatiosStep> steps = [
      TrigRatiosStep(
        stepNumber: 1,
        ruleUsed: '1st Quadrant (0° < θ < 90°) — A: ALL Ratios Positive',
        title: '1st Quadrant (**A**): **sin θ = +sin θ**, **cos θ = +cos θ**, **tan θ = +tan θ**!',
        description:
        '• All three primary ratios are positive for acute angles between **0°** and **90°**.',
        mathLinesLaTeX: [
          '\\text{1st Q } (0^\\circ < \\theta < 90^\\circ): \\; \\sin\\theta = +\\sin\\theta, \\quad \\cos\\theta = +\\cos\\theta, \\quad \\tan\\theta = +\\tan\\theta',
        ],
        isRuleRecall: true,
      ),
      TrigRatiosStep(
        stepNumber: 2,
        ruleUsed: '2nd Quadrant (90° < θ < 180°) — S: ONLY Sine Positive (Use 180° − θ)',
        title: '2nd Quadrant (**S**): **sin** Is **+**, While **cos** and **tan** Are **−**!',
        description:
        '• **Vital for the Sine Rule:** Notice **\$\\sin(180^\\circ - \\theta) = +\\sin\\theta\$** — an obtuse angle and its acute supplement have the **EXACT SAME sine** (e.g. **\$\\sin 116^\\circ = \\sin 64^\\circ\$**)!',
        mathLinesLaTeX: [
          '\\text{2nd Q } (90^\\circ < \\theta < 180^\\circ): \\; \\sin\\theta = +\\sin(180^\\circ - \\theta), \\quad \\cos\\theta = -\\cos(180^\\circ - \\theta), \\quad \\tan\\theta = -\\tan(180^\\circ - \\theta)',
        ],
      ),
      TrigRatiosStep(
        stepNumber: 3,
        ruleUsed: '3rd Quadrant (180° < θ < 270°) — T: ONLY Tangent Positive (Use θ − 180°)',
        title: '3rd Quadrant (**T**): **tan** Is **+**, While **sin** and **cos** Are **−**!',
        description:
        '• Subtract **180°** from **θ** to find the acute reference angle in the 3rd Quadrant:',
        mathLinesLaTeX: [
          '\\text{3rd Q } (180^\\circ < \\theta < 270^\\circ): \\; \\sin\\theta = -\\sin(\\theta - 180^\\circ), \\quad \\cos\\theta = -\\cos(\\theta - 180^\\circ), \\quad \\tan\\theta = +\\tan(\\theta - 180^\\circ)',
        ],
      ),
      TrigRatiosStep(
        stepNumber: 4,
        ruleUsed: '4th Quadrant (270° < θ < 360°) — C: ONLY Cosine Positive (Use 360° − θ)',
        title: '4th Quadrant (**C**): **cos** Is **+**, While **sin** and **tan** Are **−** ✓!',
        description:
        '• Subtract **θ** from **360°** to find the acute reference angle in the 4th Quadrant (and for negative angles, add **360°** first!):',
        mathLinesLaTeX: [
          '\\text{4th Q } (270^\\circ < \\theta < 360^\\circ): \\; \\sin\\theta = -\\sin(360^\\circ - \\theta), \\quad \\cos\\theta = +\\cos(360^\\circ - \\theta), \\quad \\tan\\theta = -\\tan(360^\\circ - \\theta)',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{ACTS / CAST Quadrant Guide: } \\text{All (Q1) } | \\text{ Sin (Q2) } | \\text{ Tan (Q3) } | \\text{ Cos (Q4)}';

    return TrigRatiosResult(
      toolMode: 4,
      ruleRecallTitle: 'ACTS / CAST Mnemonic (Fig. 5.9): Know Which Ratio Is Positive in Every Quadrant!',
      ruleRecallBody:
      'Going anticlockwise from Q1 → Q2 → Q3 → Q4: **A**ll → **S**ine → **T**angent → **C**osine (or textbook **ACTS** reading clockwise from Q1)!',
      givenSummaryItems: given,
      finalAnswersLaTeX: const {
        'Q1 (0°–90°)': '\\text{ALL } (+): \\; \\alpha = \\theta',
        'Q2 (90°–180°)': '\\text{SIN } (+): \\; \\alpha = 180^\\circ - \\theta',
        'Q3 (180°–270°)': '\\text{TAN } (+): \\; \\alpha = \\theta - 180^\\circ',
        'Q4 (270°–360°)': '\\text{COS } (+): \\; \\alpha = 360^\\circ - \\theta',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, const [
        '\\text{Section 5.1 Four-Quadrant Table Verified } \\checkmark',
      ]),
      steps: steps,
      canvasData: const TrigRatiosCanvasData(
        totalSteps: 4,
        visualKind: TrigRatiosVisualKind.unitCircleActsBoard,
        rayAnglesDeg: [35.0, 145.0, 215.0, 325.0],
        activeQuadrants: [1, 2, 3, 4],
        referenceAngleDeg: 35.0,
        signBadgeText: 'ACTS: Q1 All(+), Q2 Sin(+), Q3 Tan(+), Q4 Cos(+)',
        raySummaryText: 'Reference angle α is ALWAYS measured to the horizontal x-axis!',
        stage1HighlightSteps: [1, 2],
        stage2HighlightSteps: [3],
        stage3HighlightSteps: [4],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Reference angle } \\alpha \\text{ always touches the } x\\text{-axis (never the } y\\text{-axis!)}',
        card1Title: 'Q1 & Q2',
        card1LaTeX: '\\text{All (+)}, \\; \\text{Sin (+)}',
        card2Title: 'Q3 & Q4',
        card2LaTeX: '\\text{Tan (+)}, \\; \\text{Cos (+)}',
        card3Title: 'Sine Identity',
        card3LaTeX: '\\sin(180^\\circ - \\theta) = \\sin\\theta',
        bottomSummaryLaTeX:
        '\\text{1st: } \\theta \\; | \\; \\text{2nd: } 180^\\circ - \\theta \\; | \\; \\text{3rd: } \\theta - 180^\\circ \\; | \\; \\text{4th: } 360^\\circ - \\theta',
      ),
    );
  }
}