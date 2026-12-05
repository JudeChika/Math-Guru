import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'general_angles_intro_models.dart';

class GeneralAnglesIntroLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC GENERAL ANGLES INTRO PRESETS (Zero page references)
  // ===========================================================================
  static const List<GenAnglePreset> examPresets = [
    // Mode 0: Quadrant & Rotation Explorer (Example 1a–d)
    GenAnglePreset(
      chipLabel: "Locate Quadrant: 35° (1st Quadrant, Anticlockwise)",
      introMode: 0,
      p1: "35",
    ),
    GenAnglePreset(
      chipLabel: "Locate Quadrant: 195° (3rd Quadrant, Acute α = 15°)",
      introMode: 0,
      p1: "195",
    ),
    GenAnglePreset(
      chipLabel: "Locate Quadrant: 230° (3rd Quadrant, Acute α = 50°)",
      introMode: 0,
      p1: "230",
    ),
    GenAnglePreset(
      chipLabel: "Negative Clockwise: −18° (4th Quadrant, Coterminal 342°)",
      introMode: 0,
      p1: "-18",
    ),

    // Mode 1: Coterminal & Related Acute Converter (Example 2a–b & Ex. 16.1 #2)
    GenAnglePreset(
      chipLabel: "Multi-Turn > 360°: 400° → Coterminal & Acute 40°",
      introMode: 1,
      p1: "400",
    ),
    GenAnglePreset(
      chipLabel: "Negative Turn: −326° → +360° = 34° (1st Quadrant)",
      introMode: 1,
      p1: "-326",
    ),
    GenAnglePreset(
      chipLabel: "Negative Q3: −103° → +360° = 257° → Acute α = 77°",
      introMode: 1,
      p1: "-103",
    ),
    GenAnglePreset(
      chipLabel: "Double Turn: 780° → −2(360°) = 60° (1st Quadrant)",
      introMode: 1,
      p1: "780",
    ),

    // Mode 2: Interactive Table 16.1 & Table 16.2 Batch Builder
    GenAnglePreset(
      chipLabel: "Batch Table 16.1: 45°, 135°, 270°, −150°, −45°, −120°",
      introMode: 2,
      variant: 0,
      p1: "-150",
    ),
    GenAnglePreset(
      chipLabel: "Batch Table 16.2: 9 Angles → Quadrants & Acute Angles",
      introMode: 2,
      variant: 1,
      p1: "-103",
    ),

    // Mode 3: Negative & Multi-Turn Trig Evaluator (Ex. 16.1 #3 & #4)
    GenAnglePreset(
      chipLabel: "Evaluate: cos(−230°) = −0.6428 (4 s.f.)",
      introMode: 3,
      variant: 2,
      p1: "-230",
    ),
    GenAnglePreset(
      chipLabel: "Evaluate: tan(−167°) = +0.2309 (4 s.f.)",
      introMode: 3,
      variant: 3,
      p1: "-167",
    ),
    GenAnglePreset(
      chipLabel: "Evaluate: sin(−339°) = +0.3584 (4 s.f.)",
      introMode: 3,
      variant: 1,
      p1: "-339",
    ),
    GenAnglePreset(
      chipLabel: "Evaluate: tan 300° = −√3 ≈ −1.732",
      introMode: 3,
      variant: 3,
      p1: "300",
    ),
    GenAnglePreset(
      chipLabel: "Evaluate: cos(−111°) = −0.3584 (4 s.f.)",
      introMode: 3,
      variant: 2,
      p1: "-111",
    ),

    // Mode 4: 12-Sector Clock-Face Activity Visualizer (Fig. 16.3)
    GenAnglePreset(
      chipLabel: "Clock-Face Activity: +30° Anticlockwise vs −30° (= 330°)",
      introMode: 4,
      p1: "30",
      p2: "-30",
    ),
    GenAnglePreset(
      chipLabel: "Clock-Face Activity: +150° vs −120° (= 240°)",
      introMode: 4,
      p1: "150",
      p2: "-120",
    ),
  ];

  static const List<double> table161Angles = [45, 135, 270, -150, -45, -120];
  static const List<double> table162Angles = [
    10,
    218,
    -318,
    -103,
    246,
    199,
    338,
    -110,
    -135,
  ];

  static double _degToRad(double d) => d * math.pi / 180.0;

  static String fmt(double v, {int maxDec = 2}) {
    if (v.abs() < 1e-9) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static String fmt4(double v) {
    if (v.abs() < 1e-9) return '0.0000';
    return v.toStringAsFixed(4);
  }

  /// Formats to 4 significant figures (matching WAEC & Exercise 16.1 #3!).
  static String fmt4sf(double v) {
    if (v.abs() < 1e-9) return '0';
    final double av = v.abs();
    final int d = (math.log(av) / math.ln10).floor() + 1;
    final int dec = math.max(0, 4 - d);
    return v.toStringAsFixed(dec);
  }

  /// Escapes plain text for safe inclusion inside LaTeX `\text{...}` blocks.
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

  /// Parser-safe conversion of rich step titles into standalone LaTeX.
  static String _richTitleToLaTeX(String title) {
    final String cleaned = title
        .replaceFirst(RegExp(r'^Step\s+\d+\s*:\s*'), '')
        .replaceFirst(RegExp(r'^Step\s+\d+\s+'), '')
        .trim();

    final RegExp mathReg = RegExp(r'\$([^$]+)\$');
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|=|≠|≤|≥|²|√|Δ|θ|α|∞)');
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
          case '°':
            out.write('{}^{\\circ}');
            break;
          case '→':
            out.write(' \\to ');
            break;
          case '∠':
            out.write('\\angle ');
            break;
          case '⊥':
            out.write(' \\perp ');
            break;
          case '∥':
            out.write(' \\parallel ');
            break;
          case '½':
            out.write('\\frac{1}{2}');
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
          case '²':
            out.write('^{2}');
            break;
          case '√':
            out.write('\\sqrt{}');
            break;
          case 'Δ':
            out.write('\\triangle ');
            break;
          case 'θ':
            out.write('\\theta');
            break;
          case 'α':
            out.write('\\alpha');
            break;
          case '∞':
            out.write('\\infty');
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

  static double _parseAngle(String raw, String name) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll('−', '-')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter an angle in degrees for $name.');
    }
    final double? v = double.tryParse(s);
    if (v == null) {
      throw FormatException('"$raw" is not a valid angle in degrees for $name.');
    }
    if (v < -1080.0 || v > 1080.0) {
      throw const FormatException(
        'Please enter an angle between −1080° and +1080° (up to 3 full revolutions!).',
      );
    }
    return v;
  }

  /// Normalizes any general angle θ into principal coterminal angle θ_p ∈ [0°, 360°),
  /// returning full turn count `turns`, `principalDeg`, `quadrant` (1..4, or 0 for axis boundary),
  /// `quadrantLabel`, `relatedAcuteDeg`, and exact `acuteFormulaLaTeX`.
  static ({
  int turns,
  double principalDeg,
  int quadrant,
  String quadrantLabel,
  String boundaryName,
  double acuteDeg,
  String acuteFormulaLaTeX,
  String astcPositive,
  }) _analyzeAngle(double theta) {
    final int turns = (theta / 360.0).floor();
    double p = theta - turns * 360.0;
    if ((p - 360.0).abs() < 1e-7 || p.abs() < 1e-7) p = 0.0;

    // Check axis boundary angles (0°, 90°, 180°, 270°)
    if ((p - 0.0).abs() < 1e-6) {
      return (
      turns: turns,
      principalDeg: 0.0,
      quadrant: 0,
      quadrantLabel: 'Positive x-Axis (0° / 360°)',
      boundaryName: '+Ox',
      acuteDeg: 0.0,
      acuteFormulaLaTeX: '\\alpha = 0^\\circ \\; (\\text{on } +Ox\\text{-axis})',
      astcPositive: 'Axis Boundary',
      );
    }
    if ((p - 90.0).abs() < 1e-6) {
      return (
      turns: turns,
      principalDeg: 90.0,
      quadrant: 0,
      quadrantLabel: 'Positive y-Axis (90°)',
      boundaryName: '+Oy',
      acuteDeg: 90.0,
      acuteFormulaLaTeX: '\\alpha = 90^\\circ \\; (\\text{on } +Oy\\text{-axis})',
      astcPositive: 'Axis Boundary',
      );
    }
    if ((p - 180.0).abs() < 1e-6) {
      return (
      turns: turns,
      principalDeg: 180.0,
      quadrant: 0,
      quadrantLabel: 'Negative x-Axis (180°)',
      boundaryName: '-Ox',
      acuteDeg: 0.0,
      acuteFormulaLaTeX: '\\alpha = 0^\\circ \\; (\\text{on } -Ox\\text{-axis})',
      astcPositive: 'Axis Boundary',
      );
    }
    if ((p - 270.0).abs() < 1e-6) {
      return (
      turns: turns,
      principalDeg: 270.0,
      quadrant: 0,
      quadrantLabel: 'Negative y-Axis (270°)',
      boundaryName: '-Oy',
      acuteDeg: 90.0,
      acuteFormulaLaTeX: '\\alpha = 90^\\circ \\; (\\text{on } -Oy\\text{-axis})',
      astcPositive: 'Axis Boundary',
      );
    }

    if (p < 90.0) {
      return (
      turns: turns,
      principalDeg: p,
      quadrant: 1,
      quadrantLabel: '1st Quadrant (0°–90°)',
      boundaryName: '',
      acuteDeg: p,
      acuteFormulaLaTeX: '\\alpha = \\theta_p = \\mathbf{${fmt(p)}^\\circ}',
      astcPositive: 'All (+sin, +cos, +tan)',
      );
    } else if (p < 180.0) {
      final double a = 180.0 - p;
      return (
      turns: turns,
      principalDeg: p,
      quadrant: 2,
      quadrantLabel: '2nd Quadrant (90°–180°)',
      boundaryName: '',
      acuteDeg: a,
      acuteFormulaLaTeX: '\\alpha = 180^\\circ - ${fmt(p)}^\\circ = \\mathbf{${fmt(a)}^\\circ}',
      astcPositive: 'Sine Only (+sin, −cos, −tan)',
      );
    } else if (p < 270.0) {
      final double a = p - 180.0;
      return (
      turns: turns,
      principalDeg: p,
      quadrant: 3,
      quadrantLabel: '3rd Quadrant (180°–270°)',
      boundaryName: '',
      acuteDeg: a,
      acuteFormulaLaTeX: '\\alpha = ${fmt(p)}^\\circ - 180^\\circ = \\mathbf{${fmt(a)}^\\circ}',
      astcPositive: 'Tangent Only (−sin, −cos, +tan)',
      );
    } else {
      final double a = 360.0 - p;
      return (
      turns: turns,
      principalDeg: p,
      quadrant: 4,
      quadrantLabel: '4th Quadrant (270°–360°)',
      boundaryName: '',
      acuteDeg: a,
      acuteFormulaLaTeX: '\\alpha = 360^\\circ - ${fmt(p)}^\\circ = \\mathbf{${fmt(a)}^\\circ}',
      astcPositive: 'Cosine Only (−sin, +cos, −tan)',
      );
    }
  }

  /// Returns exact surd LaTeX for sin/cos/tan if `principalDeg` is a multiple of 30° or 45°; else null.
  static String? _exactSpecialLaTeX(String fn, double principalDeg) {
    final double r = principalDeg % 360.0;
    final int? exactInt = (r - r.roundToDouble()).abs() < 1e-6 ? r.round() : null;
    if (exactInt == null) return null;
    final int norm = exactInt % 360;
    if (norm % 30 != 0 && norm % 45 != 0) return null;

    if (norm == 0) {
      return fn == 'cos' ? '1' : '0';
    }
    if (norm == 90) {
      if (fn == 'sin') return '1';
      if (fn == 'cos') return '0';
      return '\\infty \\; (\\text{Undef.})';
    }
    if (norm == 180) {
      if (fn == 'cos') return '-1';
      return '0';
    }
    if (norm == 270) {
      if (fn == 'sin') return '-1';
      if (fn == 'cos') return '0';
      return '\\infty \\; (\\text{Undef.})';
    }

    final info = _analyzeAngle(norm.toDouble());
    final int alpha = info.acuteDeg.round();
    final int q = info.quadrant;
    final bool isPos = q == 1 ||
        (q == 2 && fn == 'sin') ||
        (q == 3 && fn == 'tan') ||
        (q == 4 && fn == 'cos');
    final String sign = isPos ? '' : '-';

    late String mag;
    if (alpha == 30) {
      mag = fn == 'sin'
          ? '\\frac{1}{2}'
          : (fn == 'cos' ? '\\frac{\\sqrt{3}}{2}' : '\\frac{\\sqrt{3}}{3}');
    } else if (alpha == 45) {
      mag = fn == 'tan' ? '1' : '\\frac{\\sqrt{2}}{2}';
    } else {
      // 60°
      mag = fn == 'sin'
          ? '\\frac{\\sqrt{3}}{2}'
          : (fn == 'cos' ? '\\frac{1}{2}' : '\\sqrt{3}');
    }
    return '$sign$mag';
  }

  /// Builds the unit circle + rotating pointer OP + spiral + x-axis reference triangle!
  static GenAngleCanvasData _buildCircleScene({
    required double rawTheta,
    required ({
      int turns,
      double principalDeg,
      int quadrant,
      String quadrantLabel,
      String boundaryName,
      double acuteDeg,
      String acuteFormulaLaTeX,
      String astcPositive,
    }) info,
    required int totalSteps,
    required String headerLaTeX,
    required String subHeaderLaTeX,
    required String card1Title,
    required String card1LaTeX,
    required String card2Title,
    required String card2LaTeX,
    required String card3Title,
    required String card3LaTeX,
    required String bottomSummaryLaTeX,
    bool showClockWheel = false,
    double? secondClockAngle,
  }) {
    final double pRad = _degToRad(info.principalDeg);
    final double px = math.cos(pRad);
    final double py = math.sin(pRad);

    final List<GenAngleFilledRegion> fills = [];
    final List<GenAnglePoint> pts = [
      const GenAnglePoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: -12, labelDy: 14),
      GenAnglePoint(
        x: px,
        y: py,
        label: 'P',
        stepIndex: 1,
        labelDx: px >= 0 ? 14 : -14,
        labelDy: py >= 0 ? -14 : 14,
        isHighlight: true,
      ),
    ];

    final List<GenAngleLine> lines = [
      GenAngleLine(
        x1: 0,
        y1: 0,
        x2: px,
        y2: py,
        stepIndex: 1,
        role: GenAngleLayerRole.terminalRay,
        arrowEnd: true,
        midLabel: 'r = 1',
        labelOffsetX: px >= 0 ? -18 : 18,
        labelOffsetY: py >= 0 ? -12 : 12,
        activeOnSteps: const [1, 2],
      ),
    ];

    final List<GenAngleSpiral> spirals = [
      GenAngleSpiral(
        startRadius: 0.22,
        endRadius: rawTheta.abs() > 360 ? 0.56 : 0.40,
        totalSweepDeg: rawTheta,
        stepIndex: 1,
        role: rawTheta >= 0
            ? GenAngleLayerRole.positiveSpiral
            : GenAngleLayerRole.negativeSpiral,
        label: '${fmt(rawTheta)}°',
        activeOnSteps: const [1, 2],
      ),
    ];

    final List<GenAngleArc> arcs = [];
    final List<GenAngleRightAngle> rAngles = [];

    // Drop reference triangle strictly to the x-axis (for non-boundary angles!)
    if (info.quadrant >= 1 && info.quadrant <= 4) {
      final int refStep = math.min(totalSteps, 3);
      fills.add(GenAngleFilledRegion(
        vertices: [(x: 0, y: 0), (x: px, y: 0), (x: px, y: py)],
        stepIndex: refStep,
        role: GenAngleLayerRole.referenceTriangle,
        activeOnSteps: [refStep, totalSteps],
      ));
      pts.add(GenAnglePoint(
        x: px,
        y: 0,
        label: 'M',
        stepIndex: refStep,
        labelDx: 0,
        labelDy: py >= 0 ? 16 : -16,
      ));
      lines.add(GenAngleLine(
        x1: px,
        y1: py,
        x2: px,
        y2: 0,
        stepIndex: refStep,
        role: GenAngleLayerRole.referenceTriangle,
        isDashed: true,
        midLabel: 'y=${fmt4(py)}',
        labelOffsetX: px >= 0 ? 34 : -34,
        labelOffsetY: 0,
        activeOnSteps: [refStep, totalSteps],
      ));
      lines.add(GenAngleLine(
        x1: 0,
        y1: 0,
        x2: px,
        y2: 0,
        stepIndex: refStep,
        role: GenAngleLayerRole.referenceTriangle,
        midLabel: 'x=${fmt4(px)}',
        labelOffsetY: py >= 0 ? 18 : -16,
        activeOnSteps: [refStep, totalSteps],
      ));
      rAngles.add(GenAngleRightAngle(
        vx: px,
        vy: 0,
        angle1Rad: px >= 0 ? math.pi : 0.0,
        angle2Rad: py >= 0 ? math.pi / 2 : -math.pi / 2,
        sizeWorld: 0.13,
        stepIndex: refStep,
      ));

      // Acute angle α strictly between OP and the nearest x-axis (+Ox or -Ox)!
      final double alphaRad = _degToRad(info.acuteDeg);
      late double startA, sweepA;
      if (info.quadrant == 1) {
        startA = 0.0;
        sweepA = alphaRad;
      } else if (info.quadrant == 2) {
        startA = math.pi - alphaRad;
        sweepA = alphaRad;
      } else if (info.quadrant == 3) {
        startA = math.pi;
        sweepA = alphaRad;
      } else {
        startA = 2 * math.pi - alphaRad;
        sweepA = alphaRad;
      }

      arcs.add(GenAngleArc(
        cx: 0,
        cy: 0,
        radius: 0.52,
        startAngleRad: startA,
        sweepAngleRad: sweepA,
        stepIndex: refStep,
        role: GenAngleLayerRole.referenceTriangle,
        label: 'α=${fmt(info.acuteDeg)}°',
        labelRadiusOffset: 0.24,
        activeOnSteps: [refStep, totalSteps],
      ));
    }

    // Optional second pointer for Mode 4 Clock-Face comparison (+30° vs -30° = 330°)!
    if (secondClockAngle != null) {
      final double sRad = _degToRad(secondClockAngle);
      final double sx = math.cos(sRad), sy = math.sin(sRad);
      lines.add(GenAngleLine(
        x1: 0,
        y1: 0,
        x2: sx,
        y2: sy,
        stepIndex: 2,
        role: GenAngleLayerRole.negativeSpiral,
        arrowEnd: true,
        activeOnSteps: const [2],
      ));
      pts.add(GenAnglePoint(
        x: sx,
        y: sy,
        label: 'P₂',
        stepIndex: 2,
        labelDx: sx >= 0 ? 14 : -14,
        labelDy: sy >= 0 ? -14 : 14,
        isHighlight: true,
      ));
      spirals.add(GenAngleSpiral(
        startRadius: 0.26,
        endRadius: 0.44,
        totalSweepDeg: secondClockAngle,
        stepIndex: 2,
        role: secondClockAngle >= 0
            ? GenAngleLayerRole.positiveSpiral
            : GenAngleLayerRole.negativeSpiral,
        label: '${fmt(secondClockAngle)}°',
        activeOnSteps: const [2],
      ));
    }

    return GenAngleCanvasData(
      totalSteps: totalSteps,
      showUnitCircle: true,
      show12SectorClockWheel: showClockWheel,
      highlightQuadrant: info.quadrant,
      fills: fills,
      points: pts,
      lines: lines,
      spirals: spirals,
      arcs: arcs,
      rightAngles: rAngles,
      headerLaTeX: headerLaTeX,
      subHeaderLaTeX: subHeaderLaTeX,
      card1Title: card1Title,
      card1LaTeX: card1LaTeX,
      card2Title: card2Title,
      card2LaTeX: card2LaTeX,
      card3Title: card3Title,
      card3LaTeX: card3LaTeX,
      bottomSummaryLaTeX: bottomSummaryLaTeX,
    );
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<GenAngleStep> steps,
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
  static GenAngleResult solve({
    required int introMode,
    int variant = 0,
    String p1Raw = '',
    String p2Raw = '',
  }) {
    try {
      switch (introMode) {
        case 0:
          return _solveQuadrantAndDirection(p1Raw: p1Raw);
        case 1:
          return _solveCoterminalAndAcute(p1Raw: p1Raw);
        case 2:
          return _solveBatchTables(variant: variant, selectedAngleRaw: p1Raw);
        case 3:
          return _solveGeneralAngleEvaluator(variant: variant, p1Raw: p1Raw);
        case 4:
          return _solveClockFaceActivity(p1Raw: p1Raw, p2Raw: p2Raw);
        default:
          return GenAngleResult.error(
            introMode: introMode,
            variant: variant,
            message: 'Unknown General Angles mode.',
          );
      }
    } catch (e) {
      return GenAngleResult.error(
        introMode: introMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your angle input and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: QUADRANT & ROTATION DIRECTION EXPLORER (Figs. 16.1–16.2, Example 1)
  // ===========================================================================
  static GenAngleResult _solveQuadrantAndDirection({required String p1Raw}) {
    final double theta = _parseAngle(p1Raw, 'General Angle θ');
    final info = _analyzeAngle(theta);
    final bool isNeg = theta < 0;
    final bool isMulti = theta >= 360.0 || theta < 0.0;

    final List<GenAngleStep> steps = [
      GenAngleStep(
        stepNumber: 1,
        ruleUsed: isNeg
            ? 'Negative Angle = CLOCKWISE Rotation From +Ox!'
            : 'Positive Angle = ANTICLOCKWISE Rotation From +Ox!',
        title: isNeg
            ? 'Step 1: Negative Sign (−) Means Rotate CLOCKWISE by \$${fmt(theta.abs())}^\\circ\$ From \$+Ox\$!'
            : 'Step 1: Positive Sign (+) Means Rotate ANTICLOCKWISE by \$${fmt(theta)}^\\circ\$ From \$+Ox\$!',
        description: isNeg
            ? '• Always start pointer **\$OP\$** pointing horizontally right along **\$+Ox\$** (**\$0^\\circ\$**).\n'
            '• Because **\$${fmt(theta)}^\\circ\$** is **negative**, turn **CLOCKWISE** (downward first into the 4th quadrant!) through **\$${fmt(theta.abs())}^\\circ\$**!'
            : '• Always start pointer **\$OP\$** pointing horizontally right along **\$+Ox\$** (**\$0^\\circ\$**).\n'
            '• Because **\$${fmt(theta)}^\\circ\$** is **positive**, turn **ANTICLOCKWISE** (upward first into the 1st quadrant!) through **\$${fmt(theta)}^\\circ\$**!',
        mathLinesLaTeX: [
          '\\theta = \\mathbf{${fmt(theta)}^\\circ} \\quad (${isNeg ? "\\text{Clockwise from } +Ox" : "\\text{Anticlockwise from } +Ox"})',
        ],
        isRuleRecall: true,
      ),
      GenAngleStep(
        stepNumber: 2,
        ruleUsed: isMulti
            ? 'Convert to Principal Coterminal Angle θ_p ∈ [0°, 360°)'
            : 'Check Quadrant Boundary Ranges (0°, 90°, 180°, 270°, 360°)',
        title: isMulti
            ? 'Step 2: ${info.turns < 0 ? "Add" : "Subtract"} Full \$360^\\circ\$ Turns → Principal Position \$\\theta_p = ${fmt(info.principalDeg)}^\\circ\$ (${info.quadrantLabel})!'
            : 'Step 2: Match \$${fmt(info.principalDeg)}^\\circ\$ Against the 4 Quadrants → **${info.quadrantLabel}**!',
        description: isMulti
            ? '• Full turns: **\$k = ${info.turns}\$**, so **\$\\theta_p = ${fmt(theta)}^\\circ ${info.turns < 0 ? "+ ${-info.turns}(360^\\circ)" : "- ${info.turns}(360^\\circ)"} = \\mathbf{${fmt(info.principalDeg)}^\\circ}\$**.\n'
            '• Since **\$${fmt(info.principalDeg)}^\\circ\$** lands in **${info.quadrantLabel}**, pointer **\$OP\$** stops right there!'
            : '• Recall the 4 anticlockwise quadrants: **Q1 (\$0^\\circ\\text{–}90^\\circ\$)**, **Q2 (\$90^\\circ\\text{–}180^\\circ\$)**, **Q3 (\$180^\\circ\\text{–}270^\\circ\$)**, **Q4 (\$270^\\circ\\text{–}360^\\circ\$)**.\n'
            '• Therefore **\$${fmt(theta)}^\\circ\$** lies squarely in the **${info.quadrantLabel}**!',
        mathLinesLaTeX: [
          if (isMulti)
            '\\theta_p = ${fmt(theta)}^\\circ ${info.turns < 0 ? "+ ${-info.turns * 360}^\\circ" : "- ${info.turns * 360}^\\circ"} = \\mathbf{${fmt(info.principalDeg)}^\\circ}',
          '\\text{Location: } \\mathbf{\\text{${_escTexText(info.quadrantLabel)}}}',
        ],
      ),
      GenAngleStep(
        stepNumber: 3,
        ruleUsed: 'Golden Rule: Drop Perpendicular STRICTLY to the x-Axis!',
        title: 'Step 3: Drop From \$P\$ Straight to the \$x\$-Axis → Related Acute Angle \$\\alpha = ${fmt(info.acuteDeg)}^\\circ\$!',
        description:
        '• **Never measure to the \$y\$-axis!** Always drop vertically from **\$P\$** to the horizontal **\$x\$-axis** at **\$M\$** to form the teal right-angled reference triangle **\$\\triangle OMP\$**.\n'
            '• Its acute angle at the origin is **\$\\alpha = \\mathbf{${fmt(info.acuteDeg)}^\\circ}\$**!',
        mathLinesLaTeX: [info.acuteFormulaLaTeX],
      ),
    ];

    final String hTex = '\\textbf{Quadrant Explorer: } \\theta = ${fmt(theta)}^\\circ';
    return GenAngleResult(
      introMode: 0,
      ruleRecallTitle: 'Direction & Quadrant Rules: + Anticlockwise • − Clockwise!',
      ruleRecallBody:
      'Always begin at **\$+Ox\$ (\$0^\\circ\$)**: positive angles turn **anticlockwise** (green), negative angles turn **clockwise** (red), and the related acute angle **\$\\alpha\$** ALWAYS hugs the horizontal **\$x\$-axis**!',
      finalAnswersLaTeX: {
        'Direction': isNeg ? '\\text{Clockwise (Negative)}' : '\\text{Anticlockwise (Positive)}',
        'Principal Position θ_p': '\\mathbf{${fmt(info.principalDeg)}^\\circ}',
        'Quadrant / Axis': '\\mathbf{\\text{${_escTexText(info.quadrantLabel)}}}',
        'Related Acute α': '\\mathbf{${fmt(info.acuteDeg)}^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; ${fmt(theta)}^\\circ \\text{ lies in } \\mathbf{\\text{${_escTexText(info.quadrantLabel)}}} \\; (\\theta_p=${fmt(info.principalDeg)}^\\circ, \\; \\alpha=${fmt(info.acuteDeg)}^\\circ)',
      ]),
      steps: steps,
      canvasData: _buildCircleScene(
        rawTheta: theta,
        info: info,
        totalSteps: steps.length,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{${_escTexText(info.quadrantLabel)}} \\quad | \\quad \\theta_p = ${fmt(info.principalDeg)}^\\circ \\quad | \\quad \\alpha = ${fmt(info.acuteDeg)}^\\circ',
        card1Title: 'Principal θ_p',
        card1LaTeX: '${fmt(info.principalDeg)}^\\circ',
        card2Title: 'Location',
        card2LaTeX: info.quadrant > 0 ? '\\mathbf{Q${info.quadrant}}' : '\\mathbf{\\text{Axis}}',
        card3Title: 'Acute α',
        card3LaTeX: '\\mathbf{${fmt(info.acuteDeg)}^\\circ}',
        bottomSummaryLaTeX: '${fmt(theta)}^\\circ \\to \\mathbf{\\text{${_escTexText(info.quadrantLabel)}}} \\; (\\alpha = ${fmt(info.acuteDeg)}^\\circ)',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: COTERMINAL & RELATED ACUTE ANGLE CONVERTER (Example 2 & Table 16.2)
  // ===========================================================================
  static GenAngleResult _solveCoterminalAndAcute({required String p1Raw}) {
    final double theta = _parseAngle(p1Raw, 'Angle θ (°)');
    final info = _analyzeAngle(theta);
    final int absTurns = info.turns.abs();

    final List<GenAngleStep> steps = [];
    // Step 1: Step-by-step full 360° turn reduction!
    if (info.turns == 0) {
      steps.add(GenAngleStep(
        stepNumber: 1,
        ruleUsed: 'Already in Principal Range [0°, 360°)',
        title: 'Step 1: Confirm \$${fmt(theta)}^\\circ\$ Already Lies Inside \$0^\\circ \\le \\theta < 360^\\circ\$!',
        description: '• No \$360^\\circ\$ turns need to be added or subtracted: principal angle **\$\\theta_p = ${fmt(info.principalDeg)}^\\circ\$**.',
        mathLinesLaTeX: ['\\theta_p = \\mathbf{${fmt(info.principalDeg)}^\\circ}'],
        isRuleRecall: true,
      ));
    } else {
      final List<String> turnLines = [];
      double cur = theta;
      for (int i = 0; i < absTurns; i++) {
        final double nxt = info.turns < 0 ? cur + 360.0 : cur - 360.0;
        turnLines.add(
          '${fmt(cur)}^\\circ ${info.turns < 0 ? "+ 360^\\circ" : "- 360^\\circ"} = \\mathbf{${fmt(nxt)}^\\circ}',
        );
        cur = nxt;
      }
      steps.add(GenAngleStep(
        stepNumber: 1,
        ruleUsed: info.turns < 0
            ? 'Add 360° Until Positive (0° ≤ θ_p < 360°)'
            : 'Subtract 360° Until Below 360° (0° ≤ θ_p < 360°)',
        title: 'Step 1: ${info.turns < 0 ? "Add" : "Subtract"} \$360^\\circ\$ ($absTurns Full Turn${absTurns == 1 ? "" : "s"}) → Principal Angle \$\\theta_p = ${fmt(info.principalDeg)}^\\circ\$!',
        description:
        '• One complete circle is **\$360^\\circ\$**, so ${info.turns < 0 ? "adding" : "subtracting"} **\$360^\\circ\$** lands pointer **\$OP\$** on the **EXACT SAME coterminal ray**!\n'
            '• Repeat until the angle sits cleanly inside **\$[0^\\circ, 360^\\circ)\$**: **\$\\theta_p = \\mathbf{${fmt(info.principalDeg)}^\\circ}\$**!',
        mathLinesLaTeX: turnLines,
        isRuleRecall: true,
      ));
    }

    // Step 2: Identify Quadrant
    steps.add(GenAngleStep(
      stepNumber: 2,
      ruleUsed: 'Quadrant Boundary Check',
      title: 'Step 2: Locate \$\\theta_p = ${fmt(info.principalDeg)}^\\circ\$ → **${info.quadrantLabel}**!',
      description:
      '• Comparing **\$${fmt(info.principalDeg)}^\\circ\$** with **\$0^\\circ, 90^\\circ, 180^\\circ, 270^\\circ, 360^\\circ\$** places pointer **\$OP\$** in **${info.quadrantLabel}**.',
      mathLinesLaTeX: ['\\text{Quadrant: } \\mathbf{\\text{${_escTexText(info.quadrantLabel)}}}'],
    ));

    // Step 3: Exact x-axis formula for related acute angle α
    final String quadFormulaExplain = info.quadrant == 1
        ? 'In **Q1**, the angle is already acute: **\$\\alpha = \\theta_p\$**!'
        : (info.quadrant == 2
        ? 'In **Q2**, measure to the nearest **\$-Ox\$ (\$180^\\circ\$)** axis: **\$\\alpha = 180^\\circ - \\theta_p\$**!'
        : (info.quadrant == 3
        ? 'In **Q3**, measure past **\$-Ox\$ (\$180^\\circ\$)**: **\$\\alpha = \\theta_p - 180^\\circ\$**!'
        : (info.quadrant == 4
        ? 'In **Q4**, measure up to **\$+Ox\$ (\$360^\\circ\$)**: **\$\\alpha = 360^\\circ - \\theta_p\$**!'
        : 'Pointer sits right on an axis boundary!')));

    steps.add(GenAngleStep(
      stepNumber: 3,
      ruleUsed: 'Related Acute Angle α (Always Measured to x-Axis!)',
      title: 'Step 3: Apply the x-Axis Formula → Related Acute Angle \$\\alpha = ${fmt(info.acuteDeg)}^\\circ\$!',
      description: '• $quadFormulaExplain',
      mathLinesLaTeX: [info.acuteFormulaLaTeX],
    ));

    final String hTex = '\\textbf{Coterminal \\& Acute Converter: } ${fmt(theta)}^\\circ \\to \\theta_p=${fmt(info.principalDeg)}^\\circ \\to \\alpha=${fmt(info.acuteDeg)}^\\circ';
    return GenAngleResult(
      introMode: 1,
      ruleRecallTitle: '4-Quadrant Related Acute Formulas (ALWAYS Use 180° or 360° — NEVER 90° or 270°!)',
      ruleRecallBody:
      '**Q1:** \$\\alpha = \\theta_p\$ • **Q2:** \$180^\\circ - \\theta_p\$ • **Q3:** \$\\theta_p - 180^\\circ\$ • **Q4:** \$360^\\circ - \\theta_p\$. Dropping strictly to the **\$x\$-axis** guarantees the exact acute angle every time!',
      finalAnswersLaTeX: {
        'Principal Coterminal θ_p': '\\mathbf{${fmt(info.principalDeg)}^\\circ}',
        'Quadrant': '\\mathbf{\\text{${_escTexText(info.quadrantLabel)}}}',
        'Related Acute Angle α': '\\mathbf{${fmt(info.acuteDeg)}^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\theta_p = ${fmt(info.principalDeg)}^\\circ \\; (\\text{${_escTexText(info.quadrantLabel)}}), \\quad \\mathbf{\\text{Related Acute } \\alpha = ${fmt(info.acuteDeg)}^\\circ}',
      ]),
      steps: steps,
      canvasData: _buildCircleScene(
        rawTheta: theta,
        info: info,
        totalSteps: steps.length,
        headerLaTeX: hTex,
        subHeaderLaTeX: info.acuteFormulaLaTeX,
        card1Title: 'Full Turns',
        card1LaTeX: '${info.turns}',
        card2Title: 'Principal θ_p',
        card2LaTeX: '${fmt(info.principalDeg)}^\\circ',
        card3Title: 'Acute α',
        card3LaTeX: '\\mathbf{${fmt(info.acuteDeg)}^\\circ}',
        bottomSummaryLaTeX: '${fmt(theta)}^\\circ \\equiv ${fmt(info.principalDeg)}^\\circ \\implies \\mathbf{\\text{Related Acute } \\alpha = ${fmt(info.acuteDeg)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: INTERACTIVE TABLE 16.1 & TABLE 16.2 BATCH BUILDER (Ex. 16.1 #1 & #2)
  // ===========================================================================
  static GenAngleResult _solveBatchTables({
    required int variant, // 0 = Table 16.1 (sin, cos, tan), 1 = Table 16.2 (Quadrant & Acute)
    required String selectedAngleRaw,
  }) {
    final bool isT161 = variant == 0;
    final List<double> angleList = isT161 ? table161Angles : table162Angles;
    double spotlightDeg = angleList.first;
    if (selectedAngleRaw.trim().isNotEmpty) {
      final double? parsed = double.tryParse(
        MathInputSanitizer.sanitize(selectedAngleRaw).replaceAll('°', '').replaceAll('−', '-').trim(),
      );
      if (parsed != null && parsed >= -1080 && parsed <= 1080) {
        spotlightDeg = parsed;
      }
    }

    final List<GenAngleTableRow> rows = [];
    for (final double a in angleList) {
      final info = _analyzeAngle(a);
      if (isT161) {
        final double rad = _degToRad(a);
        final String sinEx = _exactSpecialLaTeX('sin', info.principalDeg) ?? fmt4(math.sin(rad));
        final String cosEx = _exactSpecialLaTeX('cos', info.principalDeg) ?? fmt4(math.cos(rad));
        final String tanEx = _exactSpecialLaTeX('tan', info.principalDeg) ?? fmt4(math.tan(rad));
        rows.add(GenAngleTableRow(
          angleDeg: a,
          angleLabel: '${fmt(a)}°',
          col1LaTeX: sinEx,
          col2LaTeX: cosEx,
          col3LaTeX: tanEx,
        ));
      } else {
        rows.add(GenAngleTableRow(
          angleDeg: a,
          angleLabel: '${fmt(a)}°',
          col1LaTeX: '${fmt(info.principalDeg)}^\\circ',
          col2LaTeX: info.quadrant > 0 ? 'Q${info.quadrant}' : '\\text{Axis}',
          col3LaTeX: '\\mathbf{${fmt(info.acuteDeg)}^\\circ}',
        ));
      }
    }

    // Build full zero-skipped-step spotlight for the currently selected table row!
    final GenAngleResult detail = isT161
        ? _solveGeneralAngleEvaluator(variant: 0, p1Raw: fmt(spotlightDeg))
        : _solveCoterminalAndAcute(p1Raw: fmt(spotlightDeg));

    return GenAngleResult(
      introMode: 2,
      variant: variant,
      ruleRecallTitle: isT161
          ? 'Interactive Table 16.1 — Tap Any Row Below to Spotlight Its Exact Proof!'
          : 'Interactive Table 16.2 — Tap Any Row Below to Watch Its Spiral & Reference Triangle!',
      ruleRecallBody: detail.ruleRecallBody,
      isTable161: isT161,
      tableRows: rows,
      selectedTableAngle: spotlightDeg,
      finalAnswersLaTeX: detail.finalAnswersLaTeX,
      workingsLaTeX: detail.workingsLaTeX,
      steps: detail.steps,
      canvasData: detail.canvasData,
    );
  }

  // ===========================================================================
  // MODE 3: NEGATIVE & MULTI-TURN TRIG EVALUATOR (Ex. 16.1 #3 & #4)
  // Shows BOTH Coterminal (+360°) method AND Even/Odd Symmetry Cross-Check!
  // ===========================================================================
  static GenAngleResult _solveGeneralAngleEvaluator({
    required int variant, // 0=All 3, 1=sin, 2=cos, 3=tan
    required String p1Raw,
  }) {
    final double theta = _parseAngle(p1Raw, 'General Angle θ');
    final info = _analyzeAngle(theta);
    final double rad = _degToRad(theta);
    final bool tanUndef = (info.principalDeg - 90.0).abs() < 1e-6 ||
        (info.principalDeg - 270.0).abs() < 1e-6;

    final double sinV = math.sin(rad);
    final double cosV = (tanUndef) ? 0.0 : math.cos(rad);
    final double? tanV = tanUndef ? null : math.tan(rad);

    final String? sinExact = _exactSpecialLaTeX('sin', info.principalDeg);
    final String? cosExact = _exactSpecialLaTeX('cos', info.principalDeg);
    final String? tanExact = _exactSpecialLaTeX('tan', info.principalDeg);

    final String sinSign = (info.quadrant == 1 || info.quadrant == 2) ? '+' : '-';
    final String cosSign = (info.quadrant == 1 || info.quadrant == 4) ? '+' : '-';
    final String tanSign = (info.quadrant == 1 || info.quadrant == 3) ? '+' : '-';

    final List<GenAngleStep> steps = [
      GenAngleStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Coterminal Reduction to [0°, 360°)',
        title: 'Step 1: Find Principal Angle \$\\theta_p = ${fmt(info.principalDeg)}^\\circ\$ & Locate **${info.quadrantLabel}**!',
        description: info.turns == 0
            ? '• **\$${fmt(theta)}^\\circ\$** is already inside **\$[0^\\circ, 360^\\circ)\$**, landing in **${info.quadrantLabel}**.'
            : '• Adjust by full **\$360^\\circ\$** turn(s): **\$\\theta_p = ${fmt(theta)}^\\circ ${info.turns < 0 ? "+ ${-info.turns * 360}^\\circ" : "- ${info.turns * 360}^\\circ"} = \\mathbf{${fmt(info.principalDeg)}^\\circ}\$** (**${info.quadrantLabel}**)!',
        mathLinesLaTeX: [
          '\\theta_p = \\mathbf{${fmt(info.principalDeg)}^\\circ} \\quad (\\text{${_escTexText(info.quadrantLabel)}})',
        ],
        isRuleRecall: true,
      ),
      GenAngleStep(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Related Acute Angle α & ASTC Quadrant Sign!',
        title: 'Step 2: Drop to \$x\$-Axis (\$\\alpha = ${fmt(info.acuteDeg)}^\\circ\$) & Apply ASTC Sign (**${info.astcPositive}**)!',
        description:
        '• Related acute angle to the horizontal \$x\$-axis: **\$\\alpha = ${fmt(info.acuteDeg)}^\\circ\$**.\n'
            '• **ASTC Sign Rule** ("**A**ll **S**tudents **T**ake **C**offee"): in **${info.quadrantLabel}**, **${info.astcPositive}**!',
        mathLinesLaTeX: [
          info.acuteFormulaLaTeX,
          if (info.quadrant > 0)
            '\\sin(${fmt(theta)}^\\circ) = $sinSign\\sin(${fmt(info.acuteDeg)}^\\circ), \\quad \\cos(${fmt(theta)}^\\circ) = $cosSign\\cos(${fmt(info.acuteDeg)}^\\circ), \\quad \\tan(${fmt(theta)}^\\circ) = $tanSign\\tan(${fmt(info.acuteDeg)}^\\circ)',
        ],
      ),
    ];

    // Step 3: Exact surd (if special) + 4 significant figures evaluation + Even/Odd check for negative angles!
    final StringBuffer step3Desc = StringBuffer();
    final List<String> step3Math = [];
    final Map<String, String> answers = {};

    if (variant == 0 || variant == 1) {
      step3Desc.writeln(
          '• **\$\\sin(${fmt(theta)}^\\circ) = ${sinExact != null ? "$sinExact \\approx " : ""}\\mathbf{${fmt4sf(sinV)}}\$** (4 s.f.)${theta < 0 ? ' — *Odd Symmetry Check: \$\\sin(-${fmt(theta.abs())}^\\circ) = -\\sin(${fmt(theta.abs())}^\\circ) = ${fmt4sf(sinV)}\$ ✓!*' : ''}');
      step3Math.add(
          '\\sin(${fmt(theta)}^\\circ) = ${sinExact != null ? "$sinExact \\approx " : ""}\\mathbf{${fmt4sf(sinV)}}');
      answers['sin(${fmt(theta)}°)'] =
      sinExact != null ? '\\mathbf{$sinExact} \\; (${fmt4sf(sinV)})' : '\\mathbf{${fmt4sf(sinV)}}';
    }
    if (variant == 0 || variant == 2) {
      step3Desc.writeln(
          '• **\$\\cos(${fmt(theta)}^\\circ) = ${cosExact != null ? "$cosExact \\approx " : ""}\\mathbf{${fmt4sf(cosV)}}\$** (4 s.f.)${theta < 0 ? ' — *Even Symmetry Check: \$\\cos(-${fmt(theta.abs())}^\\circ) = +\\cos(${fmt(theta.abs())}^\\circ) = ${fmt4sf(cosV)}\$ ✓!*' : ''}');
      step3Math.add(
          '\\cos(${fmt(theta)}^\\circ) = ${cosExact != null ? "$cosExact \\approx " : ""}\\mathbf{${fmt4sf(cosV)}}');
      answers['cos(${fmt(theta)}°)'] =
      cosExact != null ? '\\mathbf{$cosExact} \\; (${fmt4sf(cosV)})' : '\\mathbf{${fmt4sf(cosV)}}';
    }
    if (variant == 0 || variant == 3) {
      step3Desc.writeln(tanV == null
          ? '• **\$\\tan(${fmt(theta)}^\\circ) = \\frac{${fmt(sinV)}}{0} = \\mathbf{\\infty \\; (\\text{Undefined})}\$**!'
          : '• **\$\\tan(${fmt(theta)}^\\circ) = ${tanExact != null ? "$tanExact \\approx " : ""}\\mathbf{${fmt4sf(tanV)}}\$** (4 s.f.)${theta < 0 ? ' — *Odd Symmetry Check: \$\\tan(-${fmt(theta.abs())}^\\circ) = -\\tan(${fmt(theta.abs())}^\\circ) = ${fmt4sf(tanV)}\$ ✓!*' : ''}');
      step3Math.add(tanV == null
          ? '\\tan(${fmt(theta)}^\\circ) = \\mathbf{\\infty \\; (\\text{Undefined})}'
          : '\\tan(${fmt(theta)}^\\circ) = ${tanExact != null ? "$tanExact \\approx " : ""}\\mathbf{${fmt4sf(tanV)}}');
      answers['tan(${fmt(theta)}°)'] = tanV == null
          ? '\\mathbf{\\infty \\; (\\text{Undefined})}'
          : (tanExact != null ? '\\mathbf{$tanExact} \\; (${fmt4sf(tanV)})' : '\\mathbf{${fmt4sf(tanV)}}');
    }

    steps.add(GenAngleStep(
      stepNumber: 3,
      ruleUsed: theta < 0
          ? '4-Figure Evaluation + Even/Odd Negative Symmetry Check!'
          : '4-Figure Table Evaluation & Exact Surd Check!',
      title: 'Step 3: Read Table Value for \$\\alpha = ${fmt(info.acuteDeg)}^\\circ\$ & Attach the Exact Quadrant Sign!',
      description: step3Desc.toString().trim(),
      mathLinesLaTeX: step3Math,
    ));

    final String fnLabel = variant == 1
        ? '\\sin(${fmt(theta)}^\\circ)'
        : (variant == 2
        ? '\\cos(${fmt(theta)}^\\circ)'
        : (variant == 3 ? '\\tan(${fmt(theta)}^\\circ)' : '\\text{Ratios of } ${fmt(theta)}^\\circ'));
    final String mainAnsTex = variant == 1
        ? (sinExact ?? fmt4sf(sinV))
        : (variant == 2
        ? (cosExact ?? fmt4sf(cosV))
        : (variant == 3
        ? (tanV == null ? '\\infty' : (tanExact ?? fmt4sf(tanV)))
        : '\\alpha = ${fmt(info.acuteDeg)}^\\circ'));

    final String hTex = '\\textbf{Evaluate General Angle: } $fnLabel';
    return GenAngleResult(
      introMode: 3,
      variant: variant,
      ruleRecallTitle: '2-Way Verification for Negative Angles: Coterminal +360° AND Even/Odd Symmetry!',
      ruleRecallBody:
      'You can ALWAYS add **\$360^\\circ\$** to make a negative angle positive, OR cross-check with **\$\\sin(-\\theta) = -\\sin\\theta\$**, **\$\\cos(-\\theta) = +\\cos\\theta\$**, **\$\\tan(-\\theta) = -\\tan\\theta\$**!',
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, steps, step3Math),
      steps: steps,
      canvasData: _buildCircleScene(
        rawTheta: theta,
        info: info,
        totalSteps: steps.length,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\theta_p=${fmt(info.principalDeg)}^\\circ \\; (\\text{${_escTexText(info.quadrantLabel)}}), \\; \\alpha=${fmt(info.acuteDeg)}^\\circ',
        card1Title: 'Principal θ_p',
        card1LaTeX: '${fmt(info.principalDeg)}^\\circ',
        card2Title: 'Acute α',
        card2LaTeX: '${fmt(info.acuteDeg)}^\\circ',
        card3Title: variant == 0 ? 'Quadrant' : 'Answer',
        card3LaTeX: variant == 0
            ? (info.quadrant > 0 ? '\\mathbf{Q${info.quadrant}}' : '\\text{Axis}')
            : '\\mathbf{$mainAnsTex}',
        bottomSummaryLaTeX: step3Math.first,
      ),
    );
  }

  // ===========================================================================
  // MODE 4: 12-SECTOR CLOCK-FACE ACTIVITY VISUALIZER (Activity 16.1 — Fig. 16.3)
  // ===========================================================================
  static GenAngleResult _solveClockFaceActivity({
    required String p1Raw,
    required String p2Raw,
  }) {
    final double ang1 = p1Raw.trim().isEmpty ? 30.0 : _parseAngle(p1Raw, 'First Pointer Angle');
    final double ang2 = p2Raw.trim().isEmpty ? -ang1 : _parseAngle(p2Raw, 'Second Pointer Angle');
    final info1 = _analyzeAngle(ang1);
    final info2 = _analyzeAngle(ang2);
    final double sectors1 = ang1 / 30.0;
    final double sectors2 = ang2 / 30.0;

    final List<GenAngleStep> steps = [
      GenAngleStep(
        stepNumber: 1,
        ruleUsed: 'Activity 16.1: 12 Equal Sectors × 30° = 360°!',
        title: 'Step 1: Divide the Circle Into 12 Clock-Face Sectors (\$\\frac{360^\\circ}{12} = 30^\\circ\$ Each!)',
        description:
        '• Just like the 12 hours on a clock face, dividing **\$360^\\circ\$** into **12 equal parts** marks every **\$30^\\circ\$** (**\$0^\\circ, 30^\\circ, 60^\\circ, 90^\\circ, \\dots, 330^\\circ, 360^\\circ\$**).\n'
            '• Moving **pointer \$P_1\$** to **\$${fmt(ang1)}^\\circ\$** turns **${fmt(sectors1.abs())} sector(s)** ${ang1 >= 0 ? "ANTICLOCKWISE (addition)" : "CLOCKWISE (subtraction)"} to position **\$${fmt(info1.principalDeg)}^\\circ\$** (**${info1.quadrantLabel}**) !',
        mathLinesLaTeX: [
          'P_1: \\; ${fmt(ang1)}^\\circ = ${fmt(sectors1)} \\times 30^\\circ \\longrightarrow \\mathbf{${fmt(info1.principalDeg)}^\\circ}',
        ],
        isRuleRecall: true,
      ),
      GenAngleStep(
        stepNumber: 2,
        ruleUsed: 'Compare Opposite Direction (Clockwise = Subtraction From 360°!)',
        title: 'Step 2: Move Second Pointer \$P_2\$ to \$${fmt(ang2)}^\\circ\$ → Lands at \$${fmt(info2.principalDeg)}^\\circ\$!',
        description:
        '• Turning **pointer \$P_2\$** through **\$${fmt(ang2)}^\\circ\$** (${fmt(sectors2.abs())} sectors ${ang2 >= 0 ? "anticlockwise" : "clockwise"}) lands at **\$${fmt(info2.principalDeg)}^\\circ\$** (**${info2.quadrantLabel}**).\n'
            '• Notice how moving **backwards (clockwise)** by **\$30^\\circ\$** from **\$Ox\$** puts you at **\$360^\\circ - 30^\\circ = 330^\\circ\$** — proving that **clockwise is subtraction** and **anticlockwise is addition**!',
        mathLinesLaTeX: [
          'P_2: \\; ${fmt(ang2)}^\\circ \\equiv \\mathbf{${fmt(info2.principalDeg)}^\\circ} \\quad (\\text{${_escTexText(info2.quadrantLabel)}})',
        ],
      ),
    ];

    final String hTex = '\\textbf{12-Sector Clock-Face Activity: } P_1=${fmt(ang1)}^\\circ \\; \\text{vs.} \\; P_2=${fmt(ang2)}^\\circ';
    return GenAngleResult(
      introMode: 4,
      ruleRecallTitle: 'Activity 16.1 Visual Proof: Anticlockwise = Addition • Clockwise = Subtraction!',
      ruleRecallBody: 'Each of the 12 clock-face wedges measures **\$30^\\circ\$** — compare **\$+${fmt(ang1.abs())}^\\circ\$** upward vs **\$-${fmt(ang2.abs())}^\\circ\$** downward on the exact same wheel!',
      finalAnswersLaTeX: {
        'Pointer P₁ (${fmt(ang1)}°)': '${fmt(info1.principalDeg)}^\\circ \\; (\\text{${_escTexText(info1.quadrantLabel)}})',
        'Pointer P₂ (${fmt(ang2)}°)': '${fmt(info2.principalDeg)}^\\circ \\; (\\text{${_escTexText(info2.quadrantLabel)}})',
        '1 Clock Sector': '360^\\circ \\div 12 = \\mathbf{30^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'P_1: ${fmt(ang1)}^\\circ \\equiv ${fmt(info1.principalDeg)}^\\circ, \\qquad P_2: ${fmt(ang2)}^\\circ \\equiv ${fmt(info2.principalDeg)}^\\circ',
      ]),
      steps: steps,
      canvasData: _buildCircleScene(
        rawTheta: ang1,
        info: info1,
        totalSteps: steps.length,
        showClockWheel: true,
        secondClockAngle: ang2,
        headerLaTeX: hTex,
        subHeaderLaTeX: '12 \\text{ equal sectors of } 30^\\circ \\text{ each } (30^\\circ, 60^\\circ, \\dots, 330^\\circ, 360^\\circ)',
        card1Title: 'Pointer P₁',
        card1LaTeX: '${fmt(info1.principalDeg)}^\\circ',
        card2Title: 'Pointer P₂',
        card2LaTeX: '${fmt(info2.principalDeg)}^\\circ',
        card3Title: 'Sector Step',
        card3LaTeX: '30^\\circ',
        bottomSummaryLaTeX: 'P_1=${fmt(ang1)}^\\circ \\; (${fmt(info1.principalDeg)}^\\circ) \\quad | \\quad P_2=${fmt(ang2)}^\\circ \\; (${fmt(info2.principalDeg)}^\\circ)',
      ),
    );
  }
}