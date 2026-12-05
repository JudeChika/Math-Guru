import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'solving_right_triangles_models.dart';

class SolvingRightTrianglesLogic {
  // ===========================================================================
  // CURATED SS1, WAEC, NECO & JAMB RIGHT-TRIANGLE PRESETS (Zero page numbers)
  // ===========================================================================
  static const List<RightTriPreset> examPresets = [
    // Mode 0: Complete Single Right-Triangle Solver
    RightTriPreset(
      chipLabel: "Single Δ (OPP Known): OPP = 8 cm, θ = 41° → Find HYP x",
      solveMode: 0,
      variant: 0,
      p1: "8",
      p2: "41",
      unit: "cm",
    ),
    RightTriPreset(
      chipLabel: "Single Δ (HYP Known): HYP = 12 cm, θ = 35° → Both Legs",
      solveMode: 0,
      variant: 2,
      p1: "12",
      p2: "35",
      unit: "cm",
    ),

    // Mode 1: Altitude-Split & Stacked Right Triangles
    RightTriPreset(
      chipLabel: "Altitude Split ΔXYZ: |XY|=8 cm, ∠Y=40° → z=50°, x=4.31, y=6.71",
      solveMode: 1,
      variant: 0,
      p1: "8",
      p2: "40",
      unit: "cm",
    ),
    RightTriPreset(
      chipLabel: "WAEC Stacked ΔABD: |AB|=3, |AD|=5, ∠ACB=61° → x = 24.1°",
      solveMode: 1,
      variant: 1,
      p1: "3",
      p2: "5",
      p3: "61",
      unit: "cm",
    ),

    // Mode 2: Double Right Triangles With Two Angles
    RightTriPreset(
      chipLabel: "Double Δ (Base Given): |PQ|=34 cm, 45° & 60° → Find |PS|",
      solveMode: 2,
      variant: 0,
      p1: "34",
      p2: "45",
      p3: "60",
      unit: "cm",
    ),
    RightTriPreset(
      chipLabel: "Double Δ (Height Given): h=5 cm, 45° & 60° → Find Base y",
      solveMode: 2,
      variant: 1,
      p1: "5",
      p2: "45",
      p3: "60",
      unit: "cm",
    ),
    RightTriPreset(
      chipLabel: "Two Observers Elevation: |AB|=10 m, 45° & 60° → Find Height",
      solveMode: 2,
      variant: 2,
      p1: "10",
      p2: "45",
      p3: "60",
      unit: "m",
    ),
    RightTriPreset(
      chipLabel: "Back-to-Back Δs: Left Hyp=12 cm (45°), Right 30° → Find z",
      solveMode: 2,
      variant: 3,
      p1: "12",
      p2: "45",
      p3: "30",
      unit: "cm",
    ),

    // Mode 3: Ladders, Walls, Hills & JAMB Tangent-Ladder
    RightTriPreset(
      chipLabel: "Ladder (Ground ∠): 9 m Ladder at 64° to Horizontal → Foot Dist",
      solveMode: 3,
      variant: 0,
      p1: "9",
      p2: "64",
      unit: "m",
    ),
    RightTriPreset(
      chipLabel: "NECO Ladder: 5 m Ladder at 60° to Ground → 2.5 m From Wall",
      solveMode: 3,
      variant: 0,
      p1: "5",
      p2: "60",
      unit: "m",
    ),
    RightTriPreset(
      chipLabel: "WAEC Wall-Angle Trap!: Wall 12 m, 60° to WALL → Ladder 24 m",
      solveMode: 3,
      variant: 1,
      p1: "12",
      p2: "60",
      unit: "m",
    ),
    RightTriPreset(
      chipLabel: "Sloping Hill: Walk 40 m at 20° → Horizontal 38 m & Rise 14 m",
      solveMode: 3,
      variant: 2,
      p1: "40",
      p2: "20",
      unit: "m",
    ),
    RightTriPreset(
      chipLabel: "JAMB Tangent-Ladder: tan θ = 2.4, Base 50 cm → Ladder 130 cm",
      solveMode: 3,
      variant: 3,
      p1: "2.4",
      p2: "50",
      unit: "cm",
    ),

    // Mode 4: Elevation, Depression, Shadows & WAEC Eye-Height Guardrail
    RightTriPreset(
      chipLabel: "Angle of Depression: 1st Floor 11 m High, Camera 8 m Away",
      solveMode: 4,
      variant: 0,
      p1: "11",
      p2: "8",
      unit: "m",
    ),
    RightTriPreset(
      chipLabel: "NECO Sun Shadow: 7 m Pole, Sun Altitude 60° → Shadow 4.04 m",
      solveMode: 4,
      variant: 1,
      p1: "7",
      p2: "60",
      unit: "m",
    ),
    RightTriPreset(
      chipLabel: "WAEC Eye-Height Guardrail!: Eye 1.5 m, Dist 12 m, 50° → 16 m",
      solveMode: 4,
      variant: 2,
      p1: "1.5",
      p2: "12",
      p3: "50",
      unit: "m",
    ),
  ];

  static double _degToRad(double d) => d * math.pi / 180.0;
  static double _radToDeg(double r) => r * 180.0 / math.pi;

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
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|=|≠|²|√|Δ|θ)');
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

  static double _parsePos(String raw, String name) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a positive number for $name.');
    }
    if (s.contains('/')) {
      final parts = s.split('/');
      if (parts.length == 2) {
        final double? a = double.tryParse(parts[0].trim());
        final double? b = double.tryParse(parts[1].trim());
        if (a != null && b != null && a > 0 && b > 0) return a / b;
      }
    }
    final double? v = double.tryParse(s);
    if (v == null || v <= 0) {
      throw FormatException('$name must be a positive number greater than 0.');
    }
    return v;
  }

  static double _parseAcuteAngle(String raw, String name) {
    final double a = _parsePos(raw, name);
    if (a >= 90.0 - 1e-6) {
      throw FormatException(
        '$name must be strictly acute (between 0° and 90°), e.g. 40°, 45°, or 60°.',
      );
    }
    return a;
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<RightTriStep> steps,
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
  static RightTriResult solve({
    required int solveMode,
    int variant = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String unitRaw = 'cm',
  }) {
    final String u = unitRaw.trim().isEmpty ? 'cm' : unitRaw.trim();
    try {
      switch (solveMode) {
        case 0:
          return _solveSingleRightTriangle(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            u: u,
          );
        case 1:
          return _solveAltitudeAndStacked(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            u: u,
          );
        case 2:
          return _solveDoubleRightTriangles(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            u: u,
          );
        case 3:
          return _solveLaddersAndHills(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            u: u,
          );
        case 4:
          return _solveElevationDepressionShadows(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            u: u,
          );
        default:
          return RightTriResult.error(
            solveMode: solveMode,
            variant: variant,
            message: 'Unknown Right-Angled Triangle solver mode.',
          );
      }
    } catch (e) {
      return RightTriResult.error(
        solveMode: solveMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your triangle measurements and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: COMPLETE SINGLE RIGHT-TRIANGLE SOLVER (1 Side + 1 Acute Angle)
  // ===========================================================================
  static RightTriResult _solveSingleRightTriangle({
    required int variant, // 0 = OPP known, 1 = ADJ known, 2 = HYP known
    required String p1Raw,
    required String p2Raw,
    required String u,
  }) {
    final String uTex = _escTexText(u);
    final String knownRole = variant == 0 ? 'OPP' : (variant == 1 ? 'ADJ' : 'HYP');
    final double knownSide = _parsePos(p1Raw, 'Known Side ($knownRole)');
    final double theta = _parseAcuteAngle(p2Raw, 'Acute Angle θ (°)');
    final double rad = _degToRad(theta);
    final double sinT = math.sin(rad);
    final double cosT = math.cos(rad);
    final double tanT = math.tan(rad);
    final double compAng = 90.0 - theta;

    late double opp, adj, hyp;
    final List<RightTriStep> steps = [];

    if (variant == 0) {
      // OPP known -> HYP = OPP / sin θ (SWAP & DIVIDE!), ADJ = OPP / tan θ
      opp = knownSide;
      hyp = opp / sinT;
      adj = opp / tanT;

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'SOH-CAH-TOA Decision Tree',
        title: 'Step 1: Label Known Side (OPP = \$${fmt(opp)}\\text{ $uTex}\$) & Choose SOH and TOA!',
        description:
        '• **What we KNOW:** Angle **\$\\theta = ${fmt(theta)}^\\circ\$** and **OPP = \$${fmt(opp)}\\text{ $uTex}\$**.\n'
            '• **To find HYP (\$x\$):** We have OPP and want HYP → use **SOH** (**\$\\sin\\theta = \\frac{\\text{OPP}}{\\text{HYP}}\$**).\n'
            '• **To find ADJ (\$y\$):** We have OPP and want ADJ → use **TOA** (**\$\\tan\\theta = \\frac{\\text{OPP}}{\\text{ADJ}}\$**)!',
        mathLinesLaTeX: ['\\text{Known: } \\theta = ${fmt(theta)}^\\circ, \\quad \\text{OPP} = ${fmt(opp)}\\text{ $uTex}'],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'Unknown in DENOMINATOR → Swap & Divide!',
        title: 'Step 2: Solve for Hypotenuse \$x = \\frac{${fmt(opp)}}{\\sin ${fmt(theta)}^\\circ} = ${fmt(hyp)}\\text{ $uTex}\$!',
        description:
        '• **Algebra Alert:** Because **\$x\$** sits in the **bottom (denominator)** of **\$\\sin ${fmt(theta)}^\\circ = \\frac{${fmt(opp)}}{x}\$**, multiply by **\$x\$** and divide by **\$\\sin ${fmt(theta)}^\\circ\$** (Swap & Divide!):\n'
            '• **\$x = \\frac{${fmt(opp)}}{${fmt4(sinT)}} = \\mathbf{${fmt(hyp)}\\text{ $uTex}}\$**!',
        mathLinesLaTeX: [
          '\\sin ${fmt(theta)}^\\circ = \\frac{${fmt(opp)}}{x} \\implies x = \\frac{${fmt(opp)}}{\\sin ${fmt(theta)}^\\circ}',
          'x = \\frac{${fmt(opp)}}{${fmt4(sinT)}} = \\mathbf{${fmt(hyp)}\\text{ $uTex}}',
        ],
      ));
      steps.add(RightTriStep(
        stepNumber: 3,
        ruleUsed: 'Find Adjacent Leg via TOA & Complementary Angle',
        title: 'Step 3: Solve for Adjacent Leg \$y = \\frac{${fmt(opp)}}{\\tan ${fmt(theta)}^\\circ} = ${fmt(adj)}\\text{ $uTex}\$ & 3rd Angle!',
        description:
        '• **Swap & Divide with TOA:** **\$y = \\frac{${fmt(opp)}}{\\tan ${fmt(theta)}^\\circ} = \\frac{${fmt(opp)}}{${fmt4(tanT)}} = \\mathbf{${fmt(adj)}\\text{ $uTex}}\$**.\n'
            '• **Remaining Angle:** **\$90^\\circ - ${fmt(theta)}^\\circ = \\mathbf{${fmt(compAng)}^\\circ}\$**.\n'
            '• **Pythagoras Check:** **\$\\sqrt{${fmt(opp)}^2 + ${fmt(adj)}^2} = \\mathbf{${fmt(hyp)}\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: [
          'y = \\frac{${fmt(opp)}}{\\tan ${fmt(theta)}^\\circ} = \\frac{${fmt(opp)}}{${fmt4(tanT)}} = \\mathbf{${fmt(adj)}\\text{ $uTex}}',
          '\\text{Other Acute } \\angle = 90^\\circ - ${fmt(theta)}^\\circ = \\mathbf{${fmt(compAng)}^\\circ}',
        ],
      ));
    } else if (variant == 1) {
      // ADJ known -> OPP = ADJ * tan θ (MULTIPLY ACROSS!), HYP = ADJ / cos θ (SWAP & DIVIDE!)
      adj = knownSide;
      opp = adj * tanT;
      hyp = adj / cosT;

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'SOH-CAH-TOA Decision Tree',
        title: 'Step 1: Label Known Side (ADJ = \$${fmt(adj)}\\text{ $uTex}\$) & Choose TOA and CAH!',
        description:
        '• **Known:** Angle **\$\\theta = ${fmt(theta)}^\\circ\$** and **ADJ = \$${fmt(adj)}\\text{ $uTex}\$**.\n'
            '• Use **TOA** to find **OPP** (unknown on top → multiply across!) and **CAH** to find **HYP** (unknown on bottom → swap & divide!).',
        mathLinesLaTeX: ['\\text{Known: } \\theta = ${fmt(theta)}^\\circ, \\quad \\text{ADJ} = ${fmt(adj)}\\text{ $uTex}'],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'Unknown in NUMERATOR → Multiply Across!',
        title: 'Step 2: Solve for Opposite Side \$y = ${fmt(adj)} \\tan ${fmt(theta)}^\\circ = ${fmt(opp)}\\text{ $uTex}\$!',
        description:
        '• From **\$\\tan ${fmt(theta)}^\\circ = \\frac{y}{${fmt(adj)}}\$**, multiply both sides by **\$${fmt(adj)}\$**:\n'
            '• **\$y = ${fmt(adj)} \\times ${fmt4(tanT)} = \\mathbf{${fmt(opp)}\\text{ $uTex}}\$**!',
        mathLinesLaTeX: ['y = ${fmt(adj)} \\tan ${fmt(theta)}^\\circ = ${fmt(adj)}(${fmt4(tanT)}) = \\mathbf{${fmt(opp)}\\text{ $uTex}}'],
      ));
      steps.add(RightTriStep(
        stepNumber: 3,
        ruleUsed: 'Unknown in DENOMINATOR → Swap & Divide (CAH)',
        title: 'Step 3: Solve for Hypotenuse \$x = \\frac{${fmt(adj)}}{\\cos ${fmt(theta)}^\\circ} = ${fmt(hyp)}\\text{ $uTex}\$ & Verify!',
        description:
        '• **\$x = \\frac{${fmt(adj)}}{${fmt4(cosT)}} = \\mathbf{${fmt(hyp)}\\text{ $uTex}}\$**, remaining angle **\$= ${fmt(compAng)}^\\circ\$**, and **\$\\sqrt{${fmt(opp)}^2 + ${fmt(adj)}^2} = ${fmt(hyp)}\$** ✓!',
        mathLinesLaTeX: [
          'x = \\frac{${fmt(adj)}}{\\cos ${fmt(theta)}^\\circ} = \\frac{${fmt(adj)}}{${fmt4(cosT)}} = \\mathbf{${fmt(hyp)}\\text{ $uTex}}',
          '\\text{Other Acute } \\angle = 90^\\circ - ${fmt(theta)}^\\circ = \\mathbf{${fmt(compAng)}^\\circ}',
        ],
      ));
    } else {
      // HYP known -> OPP = HYP * sin θ & ADJ = HYP * cos θ (BOTH Multiply Across!)
      hyp = knownSide;
      opp = hyp * sinT;
      adj = hyp * cosT;

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'SOH-CAH-TOA Decision Tree',
        title: 'Step 1: Label Known Hypotenuse (HYP = \$${fmt(hyp)}\\text{ $uTex}\$) & Choose SOH and CAH!',
        description:
        '• When the **Hypotenuse** is known, BOTH missing legs sit in the **numerator**, so BOTH simply **multiply across**!\n'
            '• **OPP = HYP × sin θ** and **ADJ = HYP × cos θ**!',
        mathLinesLaTeX: ['\\text{OPP} = \\text{HYP}\\sin\\theta, \\qquad \\text{ADJ} = \\text{HYP}\\cos\\theta'],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'SOH (Multiply Across)',
        title: 'Step 2: Solve for Opposite Leg \$\\text{OPP} = ${fmt(hyp)} \\sin ${fmt(theta)}^\\circ = ${fmt(opp)}\\text{ $uTex}\$!',
        description: '• **\$\\text{OPP} = ${fmt(hyp)} \\times ${fmt4(sinT)} = \\mathbf{${fmt(opp)}\\text{ $uTex}}\$**!',
        mathLinesLaTeX: ['\\text{OPP} = ${fmt(hyp)} \\sin ${fmt(theta)}^\\circ = ${fmt(hyp)}(${fmt4(sinT)}) = \\mathbf{${fmt(opp)}\\text{ $uTex}}'],
      ));
      steps.add(RightTriStep(
        stepNumber: 3,
        ruleUsed: 'CAH (Multiply Across) + Pythagoras Verification',
        title: 'Step 3: Solve for Adjacent Leg \$\\text{ADJ} = ${fmt(hyp)} \\cos ${fmt(theta)}^\\circ = ${fmt(adj)}\\text{ $uTex}\$ & Verify!',
        description:
        '• **\$\\text{ADJ} = ${fmt(hyp)} \\times ${fmt4(cosT)} = \\mathbf{${fmt(adj)}\\text{ $uTex}}\$**, other angle **\$= ${fmt(compAng)}^\\circ\$**.\n'
            '• **Pythagoras Check:** **\$\\sqrt{${fmt(opp)}^2 + ${fmt(adj)}^2} = \\mathbf{${fmt(hyp)}\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: [
          '\\text{ADJ} = ${fmt(hyp)} \\cos ${fmt(theta)}^\\circ = ${fmt(hyp)}(${fmt4(cosT)}) = \\mathbf{${fmt(adj)}\\text{ $uTex}}',
          '\\text{Other Acute } \\angle = \\mathbf{${fmt(compAng)}^\\circ}',
        ],
      ));
    }

    final double dScale = 3.6 / math.max(opp, adj);
    final double dOpp = opp * dScale;
    final double dAdj = adj * dScale;
    final String hTex = '\\textbf{Solve Right } \\triangle: \\; \\text{$knownRole}=${fmt(knownSide)}\\text{ $uTex}, \\; \\theta=${fmt(theta)}^\\circ';

    return RightTriResult(
      solveMode: 0,
      variant: variant,
      ruleRecallTitle: 'Multiply-Across vs. Swap-and-Divide Rule!',
      ruleRecallBody:
      'Unknown on **TOP** (**\$\\frac{x}{c} = \\sin\\theta\$**) → **Multiply** (**\$x = c\\sin\\theta\$**). Unknown on **BOTTOM** (**\$\\frac{a}{x} = \\sin\\theta\$**) → **Swap & Divide** (**\$x = \\frac{a}{\\sin\\theta}\$**)!',
      finalAnswersLaTeX: {
        'Opposite (OPP)': '\\mathbf{${fmt(opp)}\\text{ $uTex}}',
        'Adjacent (ADJ)': '\\mathbf{${fmt(adj)}\\text{ $uTex}}',
        'Hypotenuse (HYP)': '\\mathbf{${fmt(hyp)}\\text{ $uTex}}',
        'Complementary ∠': '\\mathbf{${fmt(compAng)}^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{OPP}=${fmt(opp)}, \\; \\text{ADJ}=${fmt(adj)}, \\; \\text{HYP}=${fmt(hyp)}\\text{ $uTex} \\; (\\text{Pythagoras } \\checkmark)',
      ]),
      steps: steps,
      canvasData: RightTriCanvasData(
        totalSteps: steps.length,
        fills: [
          RightTriFilledRegion(vertices: [(x: 0, y: 0), (x: dAdj, y: 0), (x: 0, y: dOpp)], stepIndex: 1),
        ],
        points: [
          const RightTriPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
          RightTriPoint(x: dAdj, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14, isHighlight: true),
          RightTriPoint(x: 0, y: dOpp, label: 'C', stepIndex: 1, labelDx: -14, labelDy: -14),
        ],
        lines: [
          RightTriLine(x1: 0, y1: 0, x2: 0, y2: dOpp, stepIndex: 1, role: RightTriLayerRole.oppositeSide, midLabel: 'OPP = ${fmt(opp)} $u', labelOffsetX: -38, labelOffsetY: 0, activeOnSteps: variant == 0 ? const [1] : const [2]),
          RightTriLine(x1: 0, y1: 0, x2: dAdj, y2: 0, stepIndex: 1, role: RightTriLayerRole.adjacentSide, midLabel: 'ADJ = ${fmt(adj)} $u', labelOffsetY: 18, activeOnSteps: variant == 1 ? const [1] : const [3]),
          RightTriLine(x1: 0, y1: dOpp, x2: dAdj, y2: 0, stepIndex: 1, role: RightTriLayerRole.hypotenuseSide, midLabel: 'HYP = ${fmt(hyp)} $u', labelOffsetX: 32, labelOffsetY: -12, activeOnSteps: variant == 2 ? const [1] : const [2, 3]),
        ],
        arcs: [
          RightTriArc(cx: dAdj, cy: 0, radius: math.min(dAdj, dOpp) * 0.34, startAngleRad: math.pi - rad, sweepAngleRad: rad, stepIndex: 1, role: RightTriLayerRole.targetResult, label: '${fmt(theta)}°', labelRadiusOffset: 0.60),
        ],
        rightAngles: [
          RightTriRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(dAdj, dOpp) * 0.16, stepIndex: 1),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{OPP}=${fmt(opp)}, \\; \\text{ADJ}=${fmt(adj)}, \\; \\text{HYP}=${fmt(hyp)}\\text{ $uTex}',
        card1Title: 'OPP',
        card1LaTeX: '${fmt(opp)}\\text{ $uTex}',
        card2Title: 'ADJ',
        card2LaTeX: '${fmt(adj)}\\text{ $uTex}',
        card3Title: 'HYP',
        card3LaTeX: '\\mathbf{${fmt(hyp)}\\text{ $uTex}}',
        bottomSummaryLaTeX: '\\text{OPP}=${fmt(opp)}, \\; \\text{ADJ}=${fmt(adj)}, \\; \\text{HYP}=${fmt(hyp)}\\text{ $uTex}, \\; \\angle C=${fmt(compAng)}^\\circ',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: ALTITUDE-SPLIT (Example 3) & STACKED RIGHT TRIANGLES (Example 20 WAEC)
  // ===========================================================================
  static RightTriResult _solveAltitudeAndStacked({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String u,
  }) {
    final String uTex = _escTexText(u);
    final List<RightTriStep> steps = [];

    if (variant == 0) {
      // Example 3 (Fig. 15.3): Right △XYZ (∠YXZ = 90°), altitude XT ⊥ YZ, |XY| = 8 cm, ∠Y = 40° -> z=50°, x=4.31, y=6.71!
      final double legXY = _parsePos(p1Raw, 'Left Leg |XY|');
      final double angY = _parseAcuteAngle(p2Raw, 'Base Angle ∠Y (°)');
      final double radY = _degToRad(angY);
      final double zDeg = 90.0 - angY;

      final double yt = legXY * math.cos(radY);
      final double xt = legXY * math.sin(radY);
      final double yz = legXY / math.cos(radY);
      final double xVal = yz - yt; // |TZ|
      final double yVal = legXY * math.tan(radY); // |XZ|

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'Complementary Acute Angles in Full Right △XYZ',
        title: 'Step 1: Find Angle \$z = 90^\\circ - ${fmt(angY)}^\\circ = ${fmt(zDeg)}^\\circ\$ Inside Large \$\\triangle XYZ\$!',
        description:
        '• Because **\$\\hat{YXZ} = 90^\\circ\$**, acute angles **\$\\hat{Y}\$** and **\$z\$** sum to **\$90^\\circ\$**: **\$z = 90^\\circ - ${fmt(angY)}^\\circ = \\mathbf{${fmt(zDeg)}^\\circ}\$**!',
        mathLinesLaTeX: ['z = 90^\\circ - ${fmt(angY)}^\\circ = \\mathbf{${fmt(zDeg)}^\\circ} \\quad (\\text{in } \\triangle XYZ)'],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'CAH in Inner Left Right Triangle △XYT',
        title: 'Step 2: Find Left Base Segment \$|YT| = ${fmt(legXY)}\\cos ${fmt(angY)}^\\circ = ${fmt(yt)}\\text{ $uTex}\$!',
        description:
        '• Focus on left right-angled **\$\\triangle XYT\$** (\$\\hat{XTY} = 90^\\circ\$): **\$|XY| = ${fmt(legXY)}\$** is the hypotenuse and **\$|YT|\$** is ADJACENT to **\$${fmt(angY)}^\\circ\$**!\n'
            '• **\$\\cos ${fmt(angY)}^\\circ = \\frac{|YT|}{${fmt(legXY)}} \\implies |YT| = ${fmt(legXY)}(${fmt4(math.cos(radY))}) = \\mathbf{${fmt(yt)}\\text{ $uTex}}\$**! *(Altitude **\$|XT| = ${fmt(legXY)}\\sin ${fmt(angY)}^\\circ = ${fmt(xt)}\\text{ $uTex}\$**.)*',
        mathLinesLaTeX: [
          '\\cos ${fmt(angY)}^\\circ = \\frac{|YT|}{${fmt(legXY)}} \\implies |YT| = ${fmt(legXY)}(${fmt4(math.cos(radY))}) = \\mathbf{${fmt(yt)}\\text{ $uTex}}',
        ],
      ));
      steps.add(RightTriStep(
        stepNumber: 3,
        ruleUsed: 'CAH in Full Right Triangle △XYZ → Full Hypotenuse |YZ| & Subtract!',
        title: 'Step 3: Find Full Base \$|YZ| = \\frac{${fmt(legXY)}}{\\cos ${fmt(angY)}^\\circ} = ${fmt(yz)}\\text{ $uTex}\$, Then Subtract to Get \$x = ${fmt(xVal)}\\text{ $uTex}\$!',
        description:
        '• Now zoom out to full right **\$\\triangle XYZ\$** (\$\\hat{YXZ} = 90^\\circ\$): **\$|XY| = ${fmt(legXY)}\$** is ADJACENT to **\$${fmt(angY)}^\\circ\$** and **\$|YZ|\$** is the full HYPOTENUSE!\n'
            '• **\$|YZ| = \\frac{${fmt(legXY)}}{${fmt4(math.cos(radY))}} = ${fmt(yz)}\\text{ $uTex}\$**.\n'
            '• Since **\$|YZ| = |YT| + x\$**, subtract: **\$x = ${fmt(yz)} - ${fmt(yt)} = \\mathbf{${fmt(xVal)}\\text{ $uTex}}\$**!',
        mathLinesLaTeX: [
          '|YZ| = \\frac{${fmt(legXY)}}{\\cos ${fmt(angY)}^\\circ} = \\frac{${fmt(legXY)}}{${fmt4(math.cos(radY))}} = ${fmt(yz)}\\text{ $uTex}',
          'x = |YZ| - |YT| = ${fmt(yz)} - ${fmt(yt)} = \\mathbf{${fmt(xVal)}\\text{ $uTex}}',
        ],
      ));
      steps.add(RightTriStep(
        stepNumber: 4,
        ruleUsed: 'TOA in Full Right Triangle △XYZ → Side y (+ Pythagoras Check!)',
        title: 'Step 4: Find Right Leg \$y = ${fmt(legXY)}\\tan ${fmt(angY)}^\\circ = ${fmt(yVal)}\\text{ $uTex}\$ & Verify!',
        description:
        '• Inside full right **\$\\triangle XYZ\$**: **\$\\tan ${fmt(angY)}^\\circ = \\frac{y}{${fmt(legXY)}} \\implies y = ${fmt(legXY)}(${fmt4(math.tan(radY))}) = \\mathbf{${fmt(yVal)}\\text{ $uTex}}\$**!\n'
            '• **Pythagoras Cross-Check:** **\$\\sqrt{${fmt(legXY)}^2 + ${fmt(yVal)}^2} = \\mathbf{${fmt(yz)}\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: [
          '\\tan ${fmt(angY)}^\\circ = \\frac{y}{${fmt(legXY)}} \\implies y = ${fmt(legXY)}(${fmt4(math.tan(radY))}) = \\mathbf{${fmt(yVal)}\\text{ $uTex}}',
          '\\therefore \\; z = \\mathbf{${fmt(zDeg)}^\\circ}, \\quad x = \\mathbf{${fmt(xVal)}\\text{ $uTex}}, \\quad y = \\mathbf{${fmt(yVal)}\\text{ $uTex}}',
        ],
      ));

      final double angXY = math.atan2(-xt, -yt);
      final double angXZ = math.atan2(-xt, xVal);
      final String hTex = '\\textbf{Altitude-Split } \\triangle XYZ: \\; |XY|=${fmt(legXY)}\\text{ $uTex}, \\; \\hat{Y}=${fmt(angY)}^\\circ';

      return RightTriResult(
        solveMode: 1,
        variant: 0,
        ruleRecallTitle: '3 Right Triangles in One Figure (△XYT, △XTZ, & Full △XYZ)!',
        ruleRecallBody: 'Use **inner △XYT** for **\$|YT|\$**, then zoom out to **full △XYZ** for **\$|YZ|\$** and **\$y\$**, then subtract **\$x = |YZ| - |YT|\$**!',
        finalAnswersLaTeX: {
          'Angle z': '\\mathbf{${fmt(zDeg)}^\\circ}',
          'Segment x (|TZ|)': '\\mathbf{${fmt(xVal)}\\text{ $uTex}}',
          'Side y (|XZ|)': '\\mathbf{${fmt(yVal)}\\text{ $uTex}}',
          'Full Base |YZ|': '${fmt(yz)}\\text{ $uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\mathbf{z = ${fmt(zDeg)}^\\circ}, \\quad \\mathbf{x = ${fmt(xVal)}\\text{ $uTex}}, \\quad \\mathbf{y = ${fmt(yVal)}\\text{ $uTex}}',
        ]),
        steps: steps,
        canvasData: RightTriCanvasData(
          totalSteps: steps.length,
          fills: [
            RightTriFilledRegion(vertices: [(x: 0, y: 0), (x: yt, y: 0), (x: yt, y: xt)], stepIndex: 2, role: RightTriLayerRole.adjacentSide, activeOnSteps: const [2]),
            RightTriFilledRegion(vertices: [(x: yt, y: 0), (x: yz, y: 0), (x: yt, y: xt)], stepIndex: 3, role: RightTriLayerRole.targetResult, activeOnSteps: const [3, 4]),
          ],
          points: [
            const RightTriPoint(x: 0, y: 0, label: 'Y', stepIndex: 1, labelDx: -14, labelDy: 14),
            RightTriPoint(x: yt, y: 0, label: 'T', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            RightTriPoint(x: yz, y: 0, label: 'Z', stepIndex: 1, labelDx: 14, labelDy: 14),
            RightTriPoint(x: yt, y: xt, label: 'X', stepIndex: 1, labelDx: 0, labelDy: -16, isHighlight: true),
          ],
          lines: [
            RightTriLine(x1: 0, y1: 0, x2: yt, y2: xt, stepIndex: 1, role: RightTriLayerRole.hypotenuseSide, midLabel: '${fmt(legXY)} $u', labelOffsetX: -24, activeOnSteps: const [2, 3, 4]),
            RightTriLine(x1: yt, y1: xt, x2: yz, y2: 0, stepIndex: 1, role: RightTriLayerRole.targetResult, midLabel: 'y=${fmt(yVal)}', labelOffsetX: 26, activeOnSteps: const [4]),
            RightTriLine(x1: 0, y1: 0, x2: yt, y2: 0, stepIndex: 1, role: RightTriLayerRole.adjacentSide, midLabel: '|YT|=${fmt(yt)}', labelOffsetY: 18, activeOnSteps: const [2]),
            RightTriLine(x1: yt, y1: 0, x2: yz, y2: 0, stepIndex: 1, role: RightTriLayerRole.targetResult, midLabel: 'x=${fmt(xVal)}', labelOffsetY: 18, activeOnSteps: const [3]),
            RightTriLine(x1: yt, y1: 0, x2: yt, y2: xt, stepIndex: 1, role: RightTriLayerRole.auxiliaryLine, isDashed: true, midLabel: 'h=${fmt(xt)}', labelOffsetX: 22),
          ],
          arcs: [
            RightTriArc(cx: 0, cy: 0, radius: yz * 0.14, startAngleRad: 0, sweepAngleRad: radY, stepIndex: 1, role: RightTriLayerRole.auxiliaryLine, label: '${fmt(angY)}°', labelRadiusOffset: 0.55),
            RightTriArc(cx: yz, cy: 0, radius: yz * 0.14, startAngleRad: math.pi - _degToRad(zDeg), sweepAngleRad: _degToRad(zDeg), stepIndex: 1, role: RightTriLayerRole.targetResult, label: 'z=${fmt(zDeg)}°', labelRadiusOffset: 0.58, activeOnSteps: const [1]),
          ],
          rightAngles: [
            RightTriRightAngle(vx: yt, vy: xt, angle1Rad: angXY, angle2Rad: angXZ, sizeWorld: legXY * 0.08, stepIndex: 1),
            RightTriRightAngle(vx: yt, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: legXY * 0.08, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'z=${fmt(zDeg)}^\\circ, \\; x=${fmt(xVal)}\\text{ $uTex}, \\; y=${fmt(yVal)}\\text{ $uTex}',
          card1Title: 'Angle z',
          card1LaTeX: '\\mathbf{${fmt(zDeg)}^\\circ}',
          card2Title: 'Length x',
          card2LaTeX: '\\mathbf{${fmt(xVal)}\\text{ $uTex}}',
          card3Title: 'Length y',
          card3LaTeX: '\\mathbf{${fmt(yVal)}\\text{ $uTex}}',
          bottomSummaryLaTeX: 'z=\\mathbf{${fmt(zDeg)}^\\circ}, \\quad x=\\mathbf{${fmt(xVal)}\\text{ $uTex}}, \\quad y=\\mathbf{${fmt(yVal)}\\text{ $uTex}}',
        ),
      );
    } else {
      // Variant 1: Example 20 WAEC (Fig. 15.22) — Stacked Right Triangles Sharing Base AB
      // |AB|=3, |AD|=5, ∠ACB=61° -> ∠BAC=29°, cos(x+29°)=3/5=0.6 -> x+29°=53.13° -> x=24.1°!
      final double baseAB = _parsePos(p1Raw, 'Shared Base |AB|');
      final double hypAD = _parsePos(p2Raw, 'Outer Hypotenuse |AD|');
      final double innerACB = _parseAcuteAngle(p3Raw, 'Inner Upper Angle ∠ACB (°)');
      if (baseAB >= hypAD) {
        throw FormatException(
          'Outer Hypotenuse |AD| (${fmt(hypAD)}) MUST be strictly longer than shared base |AB| (${fmt(baseAB)})!',
        );
      }

      final double bac = 90.0 - innerACB;
      final double cosFull = baseAB / hypAD;
      final double fullBAD = _radToDeg(math.acos(cosFull));
      final double xDeg = fullBAD - bac;
      if (xDeg <= 1e-6) {
        throw FormatException(
          'Point C must lie strictly below D on side BD! Currently ∠BAC (${fmt(bac)}°) ≥ ∠BAD (${fmt(fullBAD)}°). Increase ∠ACB or |AD|!',
        );
      }
      final double bc = baseAB * math.tan(_degToRad(bac));
      final double bd = math.sqrt(hypAD * hypAD - baseAB * baseAB);
      final double cd = bd - bc;

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 1 in Inner Right △ABC',
        title: 'Step 1: Find Inner Base Angle \$\\hat{BAC} = 90^\\circ - ${fmt(innerACB)}^\\circ = ${fmt(bac)}^\\circ\$!',
        description:
        '• Focus on lower right **\$\\triangle ABC\$** (\$\\hat{B} = 90^\\circ\$): **\$\\hat{BAC} = 180^\\circ - 90^\\circ - ${fmt(innerACB)}^\\circ = \\mathbf{${fmt(bac)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\hat{BAC} = 90^\\circ - ${fmt(innerACB)}^\\circ = \\mathbf{${fmt(bac)}^\\circ}'],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'CAH in Full Outer Right △ABD',
        title: 'Step 2: Apply CAH to Full Angle \$(x + ${fmt(bac)}^\\circ)\$ in Outer \$\\triangle ABD\$!',
        description:
        '• In full outer **\$\\triangle ABD\$**, the angle at **\$A\$** is **\$\\hat{BAD} = x + ${fmt(bac)}^\\circ\$**.\n'
            '• Adjacent base **\$|AB| = ${fmt(baseAB)}\$**, Hypotenuse **\$|AD| = ${fmt(hypAD)}\$** → **\$\\cos(x + ${fmt(bac)}^\\circ) = \\frac{${fmt(baseAB)}}{${fmt(hypAD)}} = ${fmt4(cosFull)}\$**!',
        mathLinesLaTeX: [
          '\\cos(x + ${fmt(bac)}^\\circ) = \\frac{|AB|}{|AD|} = \\frac{${fmt(baseAB)}}{${fmt(hypAD)}} = \\mathbf{${fmt4(cosFull)}}',
          'x + ${fmt(bac)}^\\circ = \\cos^{-1}(${fmt4(cosFull)}) = \\mathbf{${fmt(fullBAD, maxDec: 2)}^\\circ}',
        ],
      ));
      steps.add(RightTriStep(
        stepNumber: 3,
        ruleUsed: 'Subtract ∠BAC From Full ∠BAD',
        title: 'Step 3: Subtract \$${fmt(bac)}^\\circ\$ From \$${fmt(fullBAD, maxDec: 2)}^\\circ\$ → \$x = ${fmt(xDeg, maxDec: 1)}^\\circ\$ (1 d.p.)!',
        description:
        '• **\$x = ${fmt(fullBAD, maxDec: 2)}^\\circ - ${fmt(bac)}^\\circ = ${fmt(xDeg, maxDec: 2)}^\\circ \\approx \\mathbf{${fmt(xDeg, maxDec: 1)}^\\circ}\$** (to 1 decimal place) ✓!\n'
            '• *(Bonus Vertical Heights: **\$|BC| = ${fmt(bc)}\\text{ $uTex}\$**, **\$|BD| = ${fmt(bd)}\\text{ $uTex}\$**, **\$|CD| = ${fmt(cd)}\\text{ $uTex}\$**!)*',
        mathLinesLaTeX: [
          'x = ${fmt(fullBAD, maxDec: 2)}^\\circ - ${fmt(bac)}^\\circ = ${fmt(xDeg, maxDec: 2)}^\\circ \\approx \\mathbf{${fmt(xDeg, maxDec: 1)}^\\circ} \\; (\\text{1 d.p.})',
        ],
      ));

      final String hTex = '\\textbf{WAEC Stacked Right } \\triangle ABD: \\; |AB|=${fmt(baseAB)}, \\; |AD|=${fmt(hypAD)}, \\; \\hat{ACB}=${fmt(innerACB)}^\\circ';
      return RightTriResult(
        solveMode: 1,
        variant: 1,
        ruleRecallTitle: 'WAEC Stacked-Triangles Strategy: Inner △ABC → Outer △ABD → Subtract!',
        ruleRecallBody: 'Find lower angle **\$\\hat{BAC}\$** first, find full angle **\$\\hat{BAD} = \\cos^{-1}\\!\\left(\\frac{|AB|}{|AD|}\\right)\$**, then subtract to get **\$x\$**!',
        finalAnswersLaTeX: {
          'Inner ∠BAC': '${fmt(bac)}^\\circ',
          'Full ∠BAD': '${fmt(fullBAD, maxDec: 2)}^\\circ',
          'Solved x (1 d.p.)': '\\mathbf{${fmt(xDeg, maxDec: 1)}^\\circ} \\; (${fmt(xDeg, maxDec: 2)}^\\circ)',
          'Vertical Gap |CD|': '${fmt(cd)}\\text{ $uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\mathbf{x = ${fmt(xDeg, maxDec: 1)}^\\circ} \\; (\\text{to 1 d.p.})',
        ]),
        steps: steps,
        canvasData: RightTriCanvasData(
          totalSteps: steps.length,
          fills: [
            RightTriFilledRegion(vertices: [(x: 0, y: 0), (x: baseAB, y: 0), (x: baseAB, y: bc)], stepIndex: 1, role: RightTriLayerRole.adjacentSide, activeOnSteps: const [1]),
            RightTriFilledRegion(vertices: [(x: 0, y: 0), (x: baseAB, y: bc), (x: baseAB, y: bd)], stepIndex: 2, role: RightTriLayerRole.targetResult, activeOnSteps: const [2, 3]),
          ],
          points: [
            const RightTriPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14, isHighlight: true),
            RightTriPoint(x: baseAB, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
            RightTriPoint(x: baseAB, y: bc, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 0),
            RightTriPoint(x: baseAB, y: bd, label: 'D', stepIndex: 1, labelDx: 14, labelDy: -14),
          ],
          lines: [
            RightTriLine(x1: 0, y1: 0, x2: baseAB, y2: 0, stepIndex: 1, role: RightTriLayerRole.adjacentSide, midLabel: '${fmt(baseAB)} $u', labelOffsetY: 18),
            RightTriLine(x1: baseAB, y1: 0, x2: baseAB, y2: bd, stepIndex: 1, role: RightTriLayerRole.oppositeSide, midLabel: '|BD|=${fmt(bd)}', labelOffsetX: 30, labelOffsetY: 0),
            RightTriLine(x1: 0, y1: 0, x2: baseAB, y2: bc, stepIndex: 1, role: RightTriLayerRole.auxiliaryLine, activeOnSteps: const [1]),
            RightTriLine(x1: 0, y1: 0, x2: baseAB, y2: bd, stepIndex: 1, role: RightTriLayerRole.hypotenuseSide, midLabel: '${fmt(hypAD)} $u', labelOffsetX: -24, activeOnSteps: const [2]),
          ],
          arcs: [
            RightTriArc(cx: 0, cy: 0, radius: baseAB * 0.34, startAngleRad: 0, sweepAngleRad: _degToRad(bac), stepIndex: 1, role: RightTriLayerRole.auxiliaryLine, label: '${fmt(bac)}°', labelRadiusOffset: 0.45, activeOnSteps: const [1]),
            RightTriArc(cx: 0, cy: 0, radius: baseAB * 0.48, startAngleRad: _degToRad(bac), sweepAngleRad: _degToRad(xDeg), stepIndex: 2, role: RightTriLayerRole.targetResult, label: 'x=${fmt(xDeg, maxDec: 1)}°', labelRadiusOffset: 0.55, activeOnSteps: const [2, 3]),
          ],
          rightAngles: [
            RightTriRightAngle(vx: baseAB, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: baseAB * 0.14, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\hat{BAC}=${fmt(bac)}^\\circ, \\; \\hat{BAD}=${fmt(fullBAD, maxDec: 2)}^\\circ \\implies x=${fmt(xDeg, maxDec: 1)}^\\circ',
          card1Title: 'Inner ∠BAC',
          card1LaTeX: '${fmt(bac)}^\\circ',
          card2Title: 'Outer ∠BAD',
          card2LaTeX: '${fmt(fullBAD, maxDec: 2)}^\\circ',
          card3Title: 'Solved x',
          card3LaTeX: '\\mathbf{${fmt(xDeg, maxDec: 1)}^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = ${fmt(xDeg, maxDec: 1)}^\\circ} \\; (\\text{1 d.p.})',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 2: DOUBLE RIGHT TRIANGLES WITH TWO ANGLES (Ex. 19, Ex. 15.2 #6, Ex. 15.3 #6b–c)
  // ===========================================================================
  static RightTriResult _solveDoubleRightTriangles({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String u,
  }) {
    final String uTex = _escTexText(u);
    final List<RightTriStep> steps = [];

    if (variant == 3) {
      // Back-to-Back Right Triangles Sharing Central Altitude (Ex. 15.3 #6c — Fig. 15.25)
      final double hyp1 = _parsePos(p1Raw, 'Left Hypotenuse');
      final double angL = _parseAcuteAngle(p2Raw, 'Left Base Angle (°)');
      final double angR = _parseAcuteAngle(p3Raw, 'Right Base Angle (°)');
      final double h = hyp1 * math.sin(_degToRad(angL));
      final double baseL = hyp1 * math.cos(_degToRad(angL));
      final double zHyp = h / math.sin(_degToRad(angR));
      final double baseR = h / math.tan(_degToRad(angR));

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'Bridge Step: Find Shared Central Altitude h From Left Δ!',
        title: 'Step 1: Use SOH in Left Right Triangle to Find Shared Height \$h = ${fmt(hyp1)}\\sin ${fmt(angL)}^\\circ = ${fmt(h)}\\text{ $uTex}\$!',
        description:
        '• Both triangles share the exact same **vertical altitude \$h\$**!\n'
            '• In the left right triangle: **\$h = ${fmt(hyp1)} \\times ${fmt4(math.sin(_degToRad(angL)))} = \\mathbf{${fmt(h)}\\text{ $uTex}}\$**!',
        mathLinesLaTeX: ['h = ${fmt(hyp1)}\\sin ${fmt(angL)}^\\circ = \\mathbf{${fmt(h)}\\text{ $uTex}}'],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'SOH in Right Triangle → Unknown Hypotenuse z (Swap & Divide!)',
        title: 'Step 2: Use Shared \$h = ${fmt(h)}\\text{ $uTex}\$ in Right Triangle → \$z = \\frac{h}{\\sin ${fmt(angR)}^\\circ} = ${fmt(zHyp)}\\text{ $uTex}\$!',
        description:
        '• Now in the right triangle, **\$h\$** is OPPOSITE **\$${fmt(angR)}^\\circ\$** and **\$z\$** is the HYPOTENUSE:\n'
            '• **\$\\sin ${fmt(angR)}^\\circ = \\frac{${fmt(h)}}{z} \\implies z = \\frac{${fmt(h)}}{${fmt4(math.sin(_degToRad(angR)))}} = \\mathbf{${fmt(zHyp)}\\text{ $uTex}}\$**!',
        mathLinesLaTeX: ['z = \\frac{${fmt(h)}}{\\sin ${fmt(angR)}^\\circ} = \\mathbf{${fmt(zHyp)}\\text{ $uTex}}'],
      ));

      final String hTex = '\\textbf{Back-to-Back Right } \\triangle\\textbf{s: } L_1=${fmt(hyp1)}\\text{ $uTex} (${fmt(angL)}^\\circ), \\; ${fmt(angR)}^\\circ \\implies z=${fmt(zHyp)}\\text{ $uTex}';
      return RightTriResult(
        solveMode: 2,
        variant: 3,
        ruleRecallTitle: 'Back-to-Back Bridge: Solve Shared Altitude h First!',
        ruleRecallBody: 'Find the shared vertical height **\$h\$** from the known triangle, then pass **\$h\$** directly into the second triangle!',
        finalAnswersLaTeX: {
          'Shared Altitude h': '\\mathbf{${fmt(h)}\\text{ $uTex}}',
          'Right Hypotenuse z': '\\mathbf{${fmt(zHyp)}\\text{ $uTex}}',
          'Full Base Width': '${fmt(baseL + baseR)}\\text{ $uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; h=${fmt(h)}\\text{ $uTex}, \\quad \\mathbf{z = ${fmt(zHyp)}\\text{ $uTex}}']),
        steps: steps,
        canvasData: RightTriCanvasData(
          totalSteps: steps.length,
          fills: [
            RightTriFilledRegion(vertices: [(x: -baseL, y: 0), (x: 0, y: 0), (x: 0, y: h)], stepIndex: 1, role: RightTriLayerRole.adjacentSide),
            RightTriFilledRegion(vertices: [(x: 0, y: 0), (x: baseR, y: 0), (x: 0, y: h)], stepIndex: 2, role: RightTriLayerRole.targetResult),
          ],
          points: [
            RightTriPoint(x: -baseL, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            const RightTriPoint(x: 0, y: 0, label: 'M', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            RightTriPoint(x: baseR, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            RightTriPoint(x: 0, y: h, label: 'B', stepIndex: 1, labelDx: 0, labelDy: -16),
          ],
          lines: [
            RightTriLine(x1: -baseL, y1: 0, x2: baseR, y2: 0, stepIndex: 1, role: RightTriLayerRole.adjacentSide, labelOffsetY: 16),
            RightTriLine(x1: -baseL, y1: 0, x2: 0, y2: h, stepIndex: 1, role: RightTriLayerRole.hypotenuseSide, midLabel: '${fmt(hyp1)} $u', labelOffsetX: -24, activeOnSteps: const [1]),
            RightTriLine(x1: 0, y1: 0, x2: 0, y2: h, stepIndex: 1, role: RightTriLayerRole.auxiliaryLine, isDashed: true, midLabel: 'h=${fmt(h)}', labelOffsetX: 24, activeOnSteps: const [1, 2]),
            RightTriLine(x1: 0, y1: h, x2: baseR, y2: 0, stepIndex: 1, role: RightTriLayerRole.targetResult, midLabel: 'z=${fmt(zHyp)} $u', labelOffsetX: 28, activeOnSteps: const [2]),
          ],
          arcs: [
            RightTriArc(cx: -baseL, cy: 0, radius: h * 0.25, startAngleRad: 0, sweepAngleRad: _degToRad(angL), stepIndex: 1, role: RightTriLayerRole.auxiliaryLine, label: '${fmt(angL)}°'),
            RightTriArc(cx: baseR, cy: 0, radius: h * 0.25, startAngleRad: math.pi - _degToRad(angR), sweepAngleRad: _degToRad(angR), stepIndex: 1, role: RightTriLayerRole.targetResult, label: '${fmt(angR)}°'),
          ],
          rightAngles: [
            RightTriRightAngle(vx: 0, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: h * 0.14, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'h = ${fmt(h)}\\text{ $uTex} \\implies z = ${fmt(zHyp)}\\text{ $uTex}',
          card1Title: 'Altitude h',
          card1LaTeX: '${fmt(h)}\\text{ $uTex}',
          card2Title: 'Solved z',
          card2LaTeX: '\\mathbf{${fmt(zHyp)}\\text{ $uTex}}',
          card3Title: 'Full Base',
          card3LaTeX: '${fmt(baseL + baseR)}\\text{ $uTex}',
          bottomSummaryLaTeX: '\\therefore \\; h=${fmt(h)}\\text{ $uTex}, \\qquad \\mathbf{z = ${fmt(zHyp)}\\text{ $uTex}}',
        ),
      );
    }

    // Variants 0, 1, 2: Same-Side Double Right Triangles (Q = 90° corner, S inner, P outer, R top!)
    final double givenVal = _parsePos(
      p1Raw,
      variant == 0
          ? 'Full Base |PQ|'
          : (variant == 1 ? 'Shared Vertical Height |QR|' : 'Separation |PS|'),
    );
    final double angOuter = _parseAcuteAngle(p2Raw, 'Outer Smaller Angle ∠P (°)');
    final double angInner = _parseAcuteAngle(p3Raw, 'Inner Larger Angle ∠S (°)');
    if (angInner <= angOuter + 0.1) {
      throw FormatException(
        'The inner angle (${fmt(angInner)}°) MUST be strictly larger than the outer angle (${fmt(angOuter)}°) because point S is closer to the vertical tower Q!',
      );
    }

    final double tanOuter = math.tan(_degToRad(angOuter));
    final double tanInner = math.tan(_degToRad(angInner));
    late double heightQR, innerQS, fullPQ, sepPS;

    if (variant == 0) {
      // Example 19: Full base |PQ| known (34 cm, 45° & 60° -> |QR|=34, |QS|=19.63, |PS|=14.37 cm!)
      fullPQ = givenVal;
      heightQR = fullPQ * tanOuter;
      innerQS = heightQR / tanInner;
      sepPS = fullPQ - innerQS;

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'TOA in Full Outer Right △RQP',
        title: 'Step 1: Find Vertical Height \$|QR| = ${fmt(fullPQ)}\\tan ${fmt(angOuter)}^\\circ = ${fmt(heightQR)}\\text{ $uTex}\$!',
        description:
        '• In full outer **\$\\triangle RQP\$**${(angOuter - 45.0).abs() < 0.05 ? ' (an isosceles **\$45^\\circ\\text{–}45^\\circ\\text{–}90^\\circ\$** triangle!)' : ''}: **\$|QR| = ${fmt(fullPQ)} \\times ${fmt4(tanOuter)} = \\mathbf{${fmt(heightQR)}\\text{ $uTex}}\$**!',
        mathLinesLaTeX: ['|QR| = ${fmt(fullPQ)}\\tan ${fmt(angOuter)}^\\circ = \\mathbf{${fmt(heightQR)}\\text{ $uTex}}'],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'TOA in Inner Right △RQS (Swap & Divide!)',
        title: 'Step 2: Find Inner Base \$|QS| = \\frac{${fmt(heightQR)}}{\\tan ${fmt(angInner)}^\\circ} = ${fmt(innerQS)}\\text{ $uTex}\$!',
        description:
        '• In inner **\$\\triangle RQS\$**: **\$\\tan ${fmt(angInner)}^\\circ = \\frac{${fmt(heightQR)}}{|QS|} \\implies |QS| = \\frac{${fmt(heightQR)}}{${fmt4(tanInner)}} = \\mathbf{${fmt(innerQS)}\\text{ $uTex}}\$**!',
        mathLinesLaTeX: ['|QS| = \\frac{${fmt(heightQR)}}{\\tan ${fmt(angInner)}^\\circ} = \\mathbf{${fmt(innerQS)}\\text{ $uTex}}'],
      ));
      steps.add(RightTriStep(
        stepNumber: 3,
        ruleUsed: 'Subtract Collinear Segments Along QP',
        title: 'Step 3: Subtract \$|QS|\$ From Full Base \$|PQ|\$ → \$|PS| = ${fmt(sepPS)}\\text{ $uTex}\$!',
        description:
        '• **\$|PS| = |PQ| - |QS| = ${fmt(fullPQ)} - ${fmt(innerQS)} = \\mathbf{${fmt(sepPS)}\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: ['|PS| = ${fmt(fullPQ)} - ${fmt(innerQS)} = \\mathbf{${fmt(sepPS)}\\text{ $uTex}}'],
      ));
    } else if (variant == 1) {
      // Ex. 15.3 #6b: Height known (5 cm, 45° & 60° -> Full base y=5, Inner base=2.89, Gap=2.11 cm!)
      heightQR = givenVal;
      fullPQ = heightQR / tanOuter;
      innerQS = heightQR / tanInner;
      sepPS = fullPQ - innerQS;

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'TOA in Full Outer Right △RQP',
        title: 'Step 1: Find Full Base \$|PQ| = \\frac{${fmt(heightQR)}}{\\tan ${fmt(angOuter)}^\\circ} = ${fmt(fullPQ)}\\text{ $uTex}\$!',
        description:
        '• In outer **\$\\triangle RQP\$**: **\$|PQ| = \\frac{${fmt(heightQR)}}{${fmt4(tanOuter)}} = \\mathbf{${fmt(fullPQ)}\\text{ $uTex}}\$**!',
        mathLinesLaTeX: ['|PQ| = \\frac{${fmt(heightQR)}}{\\tan ${fmt(angOuter)}^\\circ} = \\mathbf{${fmt(fullPQ)}\\text{ $uTex}}'],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'TOA in Inner Right △RQS & Subtract',
        title: 'Step 2: Find Inner Base \$|QS| = ${fmt(innerQS)}\\text{ $uTex}\$ & Separation \$|PS| = ${fmt(sepPS)}\\text{ $uTex}\$!',
        description:
        '• **\$|QS| = \\frac{${fmt(heightQR)}}{\\tan ${fmt(angInner)}^\\circ} = ${fmt(innerQS)}\\text{ $uTex}\$** → **\$|PS| = ${fmt(fullPQ)} - ${fmt(innerQS)} = \\mathbf{${fmt(sepPS)}\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: [
          '|QS| = \\frac{${fmt(heightQR)}}{${fmt4(tanInner)}} = ${fmt(innerQS)}\\text{ $uTex}',
          '|PS| = ${fmt(fullPQ)} - ${fmt(innerQS)} = \\mathbf{${fmt(sepPS)}\\text{ $uTex}}',
        ],
      ));
    } else {
      // Variant 2: Ex. 15.2 #6 — Two Observers Separation |PS| = d (10 m), Elevation 45° & 60° -> Find Height h!
      sepPS = givenVal;
      final double cotOuter = 1.0 / tanOuter;
      final double cotInner = 1.0 / tanInner;
      final double diffCot = cotOuter - cotInner;
      heightQR = sepPS / diffCot;
      innerQS = heightQR / tanInner;
      fullPQ = heightQR / tanOuter;

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'Express BOTH Bases in Terms of Unknown Height h!',
        title: 'Step 1: Write \$|PQ| = \\frac{h}{\\tan ${fmt(angOuter)}^\\circ}\$ & \$|QS| = \\frac{h}{\\tan ${fmt(angInner)}^\\circ}\$!',
        description:
        '• Let the unknown vertical height be **\$h = |QR|\$**.\n'
            '• Outer **\$\\triangle RQP\$**: **\$|PQ| = \\frac{h}{\\tan ${fmt(angOuter)}^\\circ} = ${fmt4(cotOuter)}h\$**.\n'
            '• Inner **\$\\triangle RQS\$**: **\$|QS| = \\frac{h}{\\tan ${fmt(angInner)}^\\circ} = ${fmt4(cotInner)}h\$**!',
        mathLinesLaTeX: [
          '|PQ| = \\frac{h}{\\tan ${fmt(angOuter)}^\\circ} = ${fmt4(cotOuter)}h, \\qquad |QS| = \\frac{h}{\\tan ${fmt(angInner)}^\\circ} = ${fmt4(cotInner)}h',
        ],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'Subtract Bases = Separation d & Factor Out h!',
        title: 'Step 2: Set \$|PQ| - |QS| = ${fmt(sepPS)}\\text{ $uTex}\$, Factor Out \$h\$, & Divide!',
        description:
        '• Since **\$|PQ| - |QS| = |PS| = ${fmt(sepPS)}\$**:\n'
            '• **\$(${fmt4(cotOuter)} - ${fmt4(cotInner)})h = ${fmt(sepPS)} \\implies ${fmt4(diffCot)}h = ${fmt(sepPS)}\$**.\n'
            '• Divide cleanly: **\$h = \\frac{${fmt(sepPS)}}{${fmt4(diffCot)}} = \\mathbf{${fmt(heightQR)}\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: [
          '(${fmt4(cotOuter)} - ${fmt4(cotInner)})h = ${fmt(sepPS)} \\implies ${fmt4(diffCot)}h = ${fmt(sepPS)}',
          '\\therefore \\; h = \\frac{${fmt(sepPS)}}{${fmt4(diffCot)}} = \\mathbf{${fmt(heightQR)}\\text{ $uTex}}',
        ],
      ));
    }

    final String hTex = '\\textbf{Double Right } \\triangle\\textbf{s: } ${fmt(angOuter)}^\\circ \\; \\& \\; ${fmt(angInner)}^\\circ';
    return RightTriResult(
      solveMode: 2,
      variant: variant,
      ruleRecallTitle: 'Double-Tangent Rule: Connect Both Right Triangles Through Shared Height |QR|!',
      ruleRecallBody: 'In both right triangles (**\$\\triangle RQP\$** and **\$\\triangle RQS\$**), **\$|QR|\$** is the shared vertical OPP side!',
      finalAnswersLaTeX: {
        'Height |QR|': '\\mathbf{${fmt(heightQR)}\\text{ $uTex}}',
        'Inner Base |QS|': '${fmt(innerQS)}\\text{ $uTex}',
        'Full Base |PQ|': '\\mathbf{${fmt(fullPQ)}\\text{ $uTex}}',
        'Separation |PS|': '\\mathbf{${fmt(sepPS)}\\text{ $uTex}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '|QR|=${fmt(heightQR)}, \\; |QS|=${fmt(innerQS)}, \\; |PS|=${fmt(sepPS)}, \\; |PQ|=${fmt(fullPQ)}\\text{ $uTex}',
      ]),
      steps: steps,
      canvasData: RightTriCanvasData(
        totalSteps: steps.length,
        fills: [
          RightTriFilledRegion(vertices: [(x: 0, y: 0), (x: innerQS, y: 0), (x: 0, y: heightQR)], stepIndex: 1, role: RightTriLayerRole.adjacentSide),
          RightTriFilledRegion(vertices: [(x: innerQS, y: 0), (x: fullPQ, y: 0), (x: 0, y: heightQR)], stepIndex: 2, role: RightTriLayerRole.targetResult),
        ],
        points: [
          const RightTriPoint(x: 0, y: 0, label: 'Q', stepIndex: 1, labelDx: -14, labelDy: 14),
          RightTriPoint(x: innerQS, y: 0, label: 'S', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
          RightTriPoint(x: fullPQ, y: 0, label: 'P', stepIndex: 1, labelDx: 14, labelDy: 14),
          RightTriPoint(x: 0, y: heightQR, label: 'R', stepIndex: 1, labelDx: -14, labelDy: -14, isHighlight: true),
        ],
        lines: [
          RightTriLine(x1: 0, y1: 0, x2: 0, y2: heightQR, stepIndex: 1, role: RightTriLayerRole.oppositeSide, midLabel: 'h=${fmt(heightQR)}', labelOffsetX: -32, labelOffsetY: 0, activeOnSteps: const [1, 2]),
          RightTriLine(x1: 0, y1: 0, x2: innerQS, y2: 0, stepIndex: 1, role: RightTriLayerRole.adjacentSide, midLabel: '${fmt(innerQS)}', labelOffsetY: 18),
          RightTriLine(x1: innerQS, y1: 0, x2: fullPQ, y2: 0, stepIndex: 1, role: RightTriLayerRole.targetResult, midLabel: '|PS|=${fmt(sepPS)}', labelOffsetY: 18, activeOnSteps: const [2, 3]),
          RightTriLine(x1: 0, y1: heightQR, x2: innerQS, y2: 0, stepIndex: 1, role: RightTriLayerRole.auxiliaryLine),
          RightTriLine(x1: 0, y1: heightQR, x2: fullPQ, y2: 0, stepIndex: 1, role: RightTriLayerRole.hypotenuseSide),
        ],
        arcs: [
          RightTriArc(cx: innerQS, cy: 0, radius: math.min(innerQS, heightQR) * 0.34, startAngleRad: math.pi - _degToRad(angInner), sweepAngleRad: _degToRad(angInner), stepIndex: 1, role: RightTriLayerRole.auxiliaryLine, label: '${fmt(angInner)}°'),
          RightTriArc(cx: fullPQ, cy: 0, radius: math.min(sepPS, heightQR) * 0.38, startAngleRad: math.pi - _degToRad(angOuter), sweepAngleRad: _degToRad(angOuter), stepIndex: 1, role: RightTriLayerRole.targetResult, label: '${fmt(angOuter)}°'),
        ],
        rightAngles: [
          RightTriRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(innerQS, heightQR) * 0.16, stepIndex: 1),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '|QR|=${fmt(heightQR)}, \\; |QS|=${fmt(innerQS)}, \\; |PS|=${fmt(sepPS)}\\text{ $uTex}',
        card1Title: 'Height |QR|',
        card1LaTeX: '\\mathbf{${fmt(heightQR)}\\text{ $uTex}}',
        card2Title: 'Full |PQ|',
        card2LaTeX: '${fmt(fullPQ)}\\text{ $uTex}',
        card3Title: 'Gap |PS|',
        card3LaTeX: '\\mathbf{${fmt(sepPS)}\\text{ $uTex}}',
        bottomSummaryLaTeX: '|QR|=${fmt(heightQR)}\\text{ $uTex}, \\; |QS|=${fmt(innerQS)}\\text{ $uTex}, \\; |PS|=${fmt(sepPS)}\\text{ $uTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: LADDERS, WALLS, SLOPING HILLS & JAMB TANGENT-LADDER
  // (Ex. 15.1 #7, #8 WAEC, #9, #10 JAMB, Ex. 15.4 #3 NECO)
  // ===========================================================================
  static RightTriResult _solveLaddersAndHills({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String u,
  }) {
    final String uTex = _escTexText(u);
    final List<RightTriStep> steps = [];
    late double horiz, vert, slant, groundAng;
    late String titleTex, recallTitle, recallBody;
    late Map<String, String> answers;

    if (variant == 0) {
      // Ladder With GROUND Angle (Ex. 15.1 #7: 9 m, 64°; NECO Ex. 15.4 #3: 5 m, 60°)
      slant = _parsePos(p1Raw, 'Ladder Length');
      groundAng = _parseAcuteAngle(p2Raw, 'Angle With Horizontal Ground (°)');
      final double rad = _degToRad(groundAng);
      horiz = slant * math.cos(rad);
      vert = slant * math.sin(rad);

      titleTex = '\\textbf{Ladder Against Wall (Ground } \\angle\\textbf{): } L=${fmt(slant)}\\text{ $uTex}, \\; \\theta=${fmt(groundAng)}^\\circ';
      recallTitle = 'Ladder = Hypotenuse; Ground Distance = ADJ to Ground Angle!';
      recallBody = 'Always sketch the vertical wall (\$90^\\circ\$) and slanted ladder (**HYP**)! Distance from wall is **ADJ = \$L\\cos\\theta\$**!';

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'Model Real-World Ladder as Right Triangle',
        title: 'Step 1: Identify Ladder as HYP (\$${fmt(slant)}\\text{ $uTex}\$) & Foot Distance as ADJ to \$${fmt(groundAng)}^\\circ\$!',
        description:
        '• The ladder leans slantwise (**HYP = \$${fmt(slant)}\\text{ $uTex}\$**), making **\$${fmt(groundAng)}^\\circ\$** with the flat horizontal ground (**ADJ**)!',
        mathLinesLaTeX: ['\\cos ${fmt(groundAng)}^\\circ = \\frac{\\text{Foot Distance}}{${fmt(slant)}}'],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'CAH (Foot Distance) & SOH (Height on Wall)',
        title: 'Step 2: Multiply Across → Foot Distance = \$${fmt(horiz)}\\text{ $uTex}\$ & Wall Height = \$${fmt(vert)}\\text{ $uTex}\$!',
        description:
        '• **Foot Distance:** **\$${fmt(slant)} \\times \\cos ${fmt(groundAng)}^\\circ = ${fmt(slant)}(${fmt4(math.cos(rad))}) = \\mathbf{${fmt(horiz)}\\text{ $uTex}}\$**!\n'
            '• **Height Reached on Wall:** **\$${fmt(slant)} \\times \\sin ${fmt(groundAng)}^\\circ = ${fmt(slant)}(${fmt4(math.sin(rad))}) = \\mathbf{${fmt(vert)}\\text{ $uTex}}\$**!',
        mathLinesLaTeX: [
          '\\text{Foot Distance} = ${fmt(slant)}(${fmt4(math.cos(rad))}) = \\mathbf{${fmt(horiz)}\\text{ $uTex}}',
          '\\text{Wall Height} = ${fmt(slant)}(${fmt4(math.sin(rad))}) = \\mathbf{${fmt(vert)}\\text{ $uTex}}',
        ],
      ));

      answers = {
        'Foot From Wall': '\\mathbf{${fmt(horiz)}\\text{ $uTex}}',
        'Height on Wall': '${fmt(vert)}\\text{ $uTex}',
        'Ladder Length': '${fmt(slant)}\\text{ $uTex}',
      };
    } else if (variant == 1) {
      // WAEC Ex. 15.1 #8 — WALL-ANGLE TRAP! Angle 60° is with the VERTICAL WALL, Wall Height = 12 m -> Ladder = 24 m!
      vert = _parsePos(p1Raw, 'Vertical Wall Height');
      final double wallAng = _parseAcuteAngle(p2Raw, 'Angle With Vertical WALL (°)');
      groundAng = 90.0 - wallAng;
      final double radW = _degToRad(wallAng);
      slant = vert / math.cos(radW);
      horiz = vert * math.tan(radW);

      titleTex = '\\textbf{WAEC Wall-Angle Trap!: } H=${fmt(vert)}\\text{ $uTex}, \\; ${fmt(wallAng)}^\\circ \\text{ to WALL}';
      recallTitle = 'WAEC EXAM TRAP ALERT: Angle Is With the VERTICAL WALL — NOT the Ground!';
      recallBody =
      'Standing at the **top** angle (**\$${fmt(wallAng)}^\\circ\$** between wall & ladder), the vertical wall (**\$${fmt(vert)}\\text{ $uTex}\$**) is **ADJACENT** (NOT opposite!) — so use **CAH** (**\$\\cos ${fmt(wallAng)}^\\circ = \\frac{${fmt(vert)}}{L}\$**)!';

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'WAEC Wall-Angle Trap Detector!',
        title: 'Step 1: Place \$${fmt(wallAng)}^\\circ\$ at the TOP Between Ladder & Wall → Wall Is ADJACENT!',
        description:
        '• Read carefully: *"angle \$${fmt(wallAng)}^\\circ\$ **to the wall**"* puts **\$${fmt(wallAng)}^\\circ\$** at the top corner touching the vertical wall (**ADJ = \$${fmt(vert)}\\text{ $uTex}\$**)!\n'
            '• *(Equivalently, the ground angle is **\$90^\\circ - ${fmt(wallAng)}^\\circ = ${fmt(groundAng)}^\\circ\$**, where the wall is OPPOSITE!)*',
        mathLinesLaTeX: ['\\cos ${fmt(wallAng)}^\\circ = \\frac{\\text{ADJ (Wall)}}{\\text{HYP (Ladder)}} = \\frac{${fmt(vert)}}{L}'],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'Swap & Divide (CAH) → Ladder Length L!',
        title: 'Step 2: Solve \$L = \\frac{${fmt(vert)}}{\\cos ${fmt(wallAng)}^\\circ} = ${fmt(slant)}\\text{ $uTex}\$!',
        description:
        '• **\$L = \\frac{${fmt(vert)}}{${fmt4(math.cos(radW))}} = \\mathbf{${fmt(slant)}\\text{ $uTex}}\$**!\n'
            '• *(Cross-Check via ground angle \$${fmt(groundAng)}^\\circ\$: **\$L = \\frac{${fmt(vert)}}{\\sin ${fmt(groundAng)}^\\circ} = \\mathbf{${fmt(slant)}\\text{ $uTex}}\$** ✓!)*\n'
            '• **Bonus Foot Distance:** **\$${fmt(vert)}\\tan ${fmt(wallAng)}^\\circ = ${fmt(horiz)}\\text{ $uTex}\$**.',
        mathLinesLaTeX: [
          'L = \\frac{${fmt(vert)}}{${fmt4(math.cos(radW))}} = \\mathbf{${fmt(slant)}\\text{ $uTex}}',
          '\\text{Foot Distance} = ${fmt(vert)}\\tan ${fmt(wallAng)}^\\circ = ${fmt(horiz)}\\text{ $uTex}',
        ],
      ));

      answers = {
        'Ladder Length L': '\\mathbf{${fmt(slant)}\\text{ $uTex}}',
        'Foot From Wall': '${fmt(horiz)}\\text{ $uTex}',
        'Ground Angle': '${fmt(groundAng)}^\\circ',
      };
    } else if (variant == 2) {
      // Sloping Hill Walk (Ex. 15.1 #9: 40 m at 20° -> Horizontal 37.59 ≈ 38 m, Rise 13.68 ≈ 14 m!)
      slant = _parsePos(p1Raw, 'Distance Walked Up Hill');
      groundAng = _parseAcuteAngle(p2Raw, 'Slope Angle to Horizontal (°)');
      final double rad = _degToRad(groundAng);
      horiz = slant * math.cos(rad);
      vert = slant * math.sin(rad);

      titleTex = '\\textbf{Sloping Hill Walk: } D=${fmt(slant)}\\text{ $uTex} \\text{ at } ${fmt(groundAng)}^\\circ';
      recallTitle = 'Resolving a Sloped Path Into Horizontal (CAH) & Vertical Rise (SOH)!';
      recallBody = 'Walking **\$${fmt(slant)}\\text{ $uTex}\$** up the hill is the **Hypotenuse** — multiply by **\$\\cos\\theta\$** for horizontal run and **\$\\sin\\theta\$** for vertical rise!';

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'Part (a) — Horizontal Distance Covered (CAH)',
        title: 'Step 1 (a): Multiply \$${fmt(slant)}\\cos ${fmt(groundAng)}^\\circ = ${fmt(horiz)}\\text{ $uTex}\$ (Nearest Whole: \$${horiz.round()}\\text{ $uTex}\$)!',
        description: '• **\$\\text{Horizontal Distance} = ${fmt(slant)} \\times ${fmt4(math.cos(rad))} = ${fmt(horiz)}\\text{ $uTex} \\approx \\mathbf{${horiz.round()}\\text{ $uTex}}\$**!',
        mathLinesLaTeX: ['\\text{(a) Horizontal} = ${fmt(slant)}\\cos ${fmt(groundAng)}^\\circ = ${fmt(horiz)}\\text{ $uTex} \\approx \\mathbf{${horiz.round()}\\text{ $uTex}}'],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'Part (b) — Vertical Height Risen (SOH)',
        title: 'Step 2 (b): Multiply \$${fmt(slant)}\\sin ${fmt(groundAng)}^\\circ = ${fmt(vert)}\\text{ $uTex}\$ (Nearest Whole: \$${vert.round()}\\text{ $uTex}\$)!',
        description: '• **\$\\text{Vertical Rise} = ${fmt(slant)} \\times ${fmt4(math.sin(rad))} = ${fmt(vert)}\\text{ $uTex} \\approx \\mathbf{${vert.round()}\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: ['\\text{(b) Vertical Rise} = ${fmt(slant)}\\sin ${fmt(groundAng)}^\\circ = ${fmt(vert)}\\text{ $uTex} \\approx \\mathbf{${vert.round()}\\text{ $uTex}}'],
      ));

      answers = {
        '(a) Horizontal Dist': '\\mathbf{${fmt(horiz)}\\text{ $uTex}} \\; (\\approx ${horiz.round()}\\text{ $uTex})',
        '(b) Vertical Rise': '\\mathbf{${fmt(vert)}\\text{ $uTex}} \\; (\\approx ${vert.round()}\\text{ $uTex})',
      };
    } else {
      // Variant 3: JAMB Tangent-Ladder Combo (Ex. 15.1 #10 JAMB: tan θ = 2.4, Foot = 50 cm -> Wall = 120 cm -> Ladder = 130 cm!)
      final double tanVal = _parsePos(p1Raw, 'Given tan θ');
      horiz = _parsePos(p2Raw, 'Foot Distance From Wall');
      vert = horiz * tanVal;
      slant = math.sqrt(horiz * horiz + vert * vert);
      groundAng = _radToDeg(math.atan(tanVal));

      titleTex = '\\textbf{JAMB Tangent-Ladder Combo: } \\tan\\theta=${fmt(tanVal)}, \\; \\text{Base}=${fmt(horiz)}\\text{ $uTex}';
      recallTitle = 'JAMB Fast 2-Step Combo: TOA Finds Wall Height → Pythagoras Finds Ladder (No Tables Needed!)';
      recallBody = 'Notice you don\'t even need a calculator or angle tables! Use **\$\\tan\\theta = \\frac{\\text{Height}}{\\text{Base}}\$** to get height, then Pythagoras for the ladder!';

    steps.add(RightTriStep(
    stepNumber: 1,
    ruleUsed: 'TOA (Find Vertical Wall Height Without Tables!)',
    title: 'Step 1: Multiply Base × \$\\tan\\theta\$ → Wall Height = \$${fmt(horiz)} \\times ${fmt(tanVal)} = ${fmt(vert)}\\text{ $uTex}\$!',
    description:
    '• **\$\\tan\\theta = \\frac{\\text{Height}}{${fmt(horiz)}} = ${fmt(tanVal)} \\implies \\text{Height} = ${fmt(horiz)} \\times ${fmt(tanVal)} = \\mathbf{${fmt(vert)}\\text{ $uTex}}\$**!',
    mathLinesLaTeX: ['\\text{Height} = ${fmt(horiz)} \\times ${fmt(tanVal)} = \\mathbf{${fmt(vert)}\\text{ $uTex}}'],
    isRuleRecall: true,
    ));
    steps.add(RightTriStep(
    stepNumber: 2,
    ruleUsed: "Pythagoras' Theorem → Ladder Length L!",
    title: 'Step 2: Apply Pythagoras → Ladder Length \$L = \\sqrt{${fmt(horiz)}^2 + ${fmt(vert)}^2} = ${fmt(slant)}\\text{ $uTex}\$!',
    description:
    '• **\$L^2 = ${fmt(horiz)}^2 + ${fmt(vert)}^2 = ${fmt(horiz * horiz)} + ${fmt(vert * vert)} = ${fmt(horiz * horiz + vert * vert)}\$**.\n'
    '• Take square root: **\$L = \\mathbf{${fmt(slant)}\\text{ $uTex}}\$** *(famous **5–12–13** Pythagorean triple scaled ×10!)* ✓!',
    mathLinesLaTeX: [
    'L^2 = ${fmt(horiz)}^2 + ${fmt(vert)}^2 = ${fmt(horiz * horiz + vert * vert)}',
    '\\therefore \\; L = \\mathbf{${fmt(slant)}\\text{ $uTex}} \\quad (\\theta \\approx ${fmt(groundAng, maxDec: 1)}^\\circ)',
    ],
    ));

    answers = {
    'Wall Height': '${fmt(vert)}\\text{ $uTex}',
    'Ladder Length L': '\\mathbf{${fmt(slant)}\\text{ $uTex}}',
    'Ground Angle θ': '\\approx ${fmt(groundAng, maxDec: 1)}^\\circ',
    };
    }

    final double dScale = 3.4 / math.max(horiz, vert);
    final double dH = horiz * dScale;
    final double dV = vert * dScale;

    return RightTriResult(
    solveMode: 3,
    variant: variant,
    ruleRecallTitle: recallTitle,
    ruleRecallBody: recallBody,
    finalAnswersLaTeX: answers,
    workingsLaTeX: _buildProtocol(titleTex, steps, [
    '\\text{Horiz}=${fmt(horiz)}, \\; \\text{Vert}=${fmt(vert)}, \\; \\text{Slant}=${fmt(slant)}\\text{ $uTex}',
    ]),
    steps: steps,
    canvasData: RightTriCanvasData(
    totalSteps: steps.length,
    fills: [
    RightTriFilledRegion(vertices: [(x: 0, y: 0), (x: dH, y: 0), (x: 0, y: dV)], stepIndex: 1),
    ],
    points: [
    const RightTriPoint(x: 0, y: 0, label: 'Base', stepIndex: 1, labelDx: -16, labelDy: 16),
    RightTriPoint(x: dH, y: 0, label: 'Foot', stepIndex: 1, labelDx: 16, labelDy: 14, isHighlight: true),
    RightTriPoint(x: 0, y: dV, label: 'Top', stepIndex: 1, labelDx: -14, labelDy: -14, isHighlight: true),
    ],
    lines: [
    RightTriLine(x1: 0, y1: 0, x2: 0, y2: dV, stepIndex: 1, role: RightTriLayerRole.oppositeSide, midLabel: 'Wall=${fmt(vert)} $u', labelOffsetX: -36, labelOffsetY: 0),
    RightTriLine(x1: 0, y1: 0, x2: dH, y2: 0, stepIndex: 1, role: RightTriLayerRole.adjacentSide, midLabel: 'Ground=${fmt(horiz)} $u', labelOffsetY: 18),
    RightTriLine(x1: 0, y1: dV, x2: dH, y2: 0, stepIndex: 1, role: RightTriLayerRole.hypotenuseSide, midLabel: 'Slope/Ladder=${fmt(slant)} $u', labelOffsetX: 38, labelOffsetY: -12),
    ],
    arcs: [
    if (variant == 1)
    RightTriArc(cx: 0, cy: dV, radius: math.min(dH, dV) * 0.34, startAngleRad: -math.pi / 2, sweepAngleRad: _degToRad(90 - groundAng), stepIndex: 1, role: RightTriLayerRole.targetResult, label: '${fmt(90 - groundAng)}° (Wall!)', labelRadiusOffset: 0.65)
    else
    RightTriArc(cx: dH, cy: 0, radius: math.min(dH, dV) * 0.34, startAngleRad: math.pi - _degToRad(groundAng), sweepAngleRad: _degToRad(groundAng), stepIndex: 1, role: RightTriLayerRole.targetResult, label: '${fmt(groundAng, maxDec: 1)}°', labelRadiusOffset: 0.60),
    ],
    rightAngles: [
    RightTriRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(dH, dV) * 0.16, stepIndex: 1),
    ],
    headerLaTeX: titleTex,
    subHeaderLaTeX: '\\text{Ground}=${fmt(horiz)}, \\; \\text{Height}=${fmt(vert)}, \\; \\text{Hyp}=${fmt(slant)}\\text{ $uTex}',
    card1Title: 'Ground',
    card1LaTeX: '${fmt(horiz)}\\text{ $uTex}',
    card2Title: 'Height',
    card2LaTeX: '${fmt(vert)}\\text{ $uTex}',
    card3Title: 'Ladder / Slope',
    card3LaTeX: '\\mathbf{${fmt(slant)}\\text{ $uTex}}',
    bottomSummaryLaTeX: '\\text{Ground}=${fmt(horiz)}\\text{ $uTex}, \\; \\text{Height}=${fmt(vert)}\\text{ $uTex}, \\; \\text{Hyp}=${fmt(slant)}\\text{ $uTex}',
    ),
    );
  }

  // ===========================================================================
  // MODE 4: ANGLE OF ELEVATION, DEPRESSION, SHADOWS & EYE-HEIGHT GUARDRAIL
  // (Ex. 15.1 #6, Ex. 15.4 #4b NECO, Ex. 15.4 #8 WAEC)
  // ===========================================================================
  static RightTriResult _solveElevationDepressionShadows({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String u,
  }) {
    final String uTex = _escTexText(u);
    final List<RightTriStep> steps = [];

    if (variant == 0) {
      // Angle of Depression / Elevation (Ex. 15.1 #6: Building 11 m, Camera 8 m away -> 53.97° ≈ 54.0°!)
      final double h = _parsePos(p1Raw, 'Vertical Height');
      final double d = _parsePos(p2Raw, 'Horizontal Distance');
      final double tanV = h / d;
      final double angDeg = _radToDeg(math.atan(tanV));
      final double los = math.sqrt(h * h + d * d);

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'Z-Shape Alternate Angles (Depression = Elevation!)',
        title: 'Step 1: Draw Horizontal Line-of-Sight at the Top → Angle of Depression = Angle of Elevation (\$\\theta\$)!',
        description:
        '• **Exam Trap Alert:** Angle of depression is ALWAYS measured **downward from the HORIZONTAL** (NEVER from the vertical building wall!).\n'
            '• Because the top horizontal line-of-sight is **parallel (`>`)** to the flat ground, **Z-shape alternate interior angles** prove **Angle of Depression = Angle of Elevation = \$\\theta\$**!',
        mathLinesLaTeX: ['\\text{Angle of Depression} = \\text{Angle of Elevation} = \\theta \\quad (\\text{Alternate } \\angle\\text{s})'],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'TOA (OPP = Height, ADJ = Horizontal Distance)',
        title: 'Step 2: Apply \$\\tan\\theta = \\frac{${fmt(h)}}{${fmt(d)}} = ${fmt4(tanV)}\$ & Take \$\\tan^{-1}\$ → \$${fmt(angDeg, maxDec: 1)}^\\circ\$!',
        description:
        '• **\$\\theta = \\tan^{-1}(${fmt4(tanV)}) = ${fmt(angDeg, maxDec: 2)}^\\circ \\approx \\mathbf{${fmt(angDeg, maxDec: 1)}^\\circ}\$**!\n'
            '• *(Line-of-sight distance = **\$\\sqrt{${fmt(h)}^2 + ${fmt(d)}^2} = ${fmt(los)}\\text{ $uTex}\$**.)*',
        mathLinesLaTeX: [
          '\\tan\\theta = \\frac{${fmt(h)}}{${fmt(d)}} = ${fmt4(tanV)}',
          '\\therefore \\; \\theta = \\tan^{-1}(${fmt4(tanV)}) = \\mathbf{${fmt(angDeg, maxDec: 2)}^\\circ} \\approx \\mathbf{${fmt(angDeg, maxDec: 1)}^\\circ}',
        ],
      ));

      final double sc = 3.2 / math.max(h, d);
      final double dH = h * sc, dD = d * sc;
      final double angRad = math.atan2(dH, dD);
      final String hTex = '\\textbf{Angle of Depression / Elevation: } H=${fmt(h)}\\text{ $uTex}, \\; D=${fmt(d)}\\text{ $uTex}';

      return RightTriResult(
        solveMode: 4,
        variant: 0,
        ruleRecallTitle: 'Depression & Elevation Are ALWAYS Measured From the HORIZONTAL!',
        ruleRecallBody: 'By the **Z-shape** between the observer\'s horizontal eye-line and the ground, **Angle of Depression = Angle of Elevation**!',
        finalAnswersLaTeX: {
          'Angle of Depression': '\\mathbf{${fmt(angDeg, maxDec: 1)}^\\circ} \\; (${fmt(angDeg, maxDec: 2)}^\\circ)',
          'Line-of-Sight Dist': '${fmt(los)}\\text{ $uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{\\theta = ${fmt(angDeg, maxDec: 1)}^\\circ}']),
        steps: steps,
        canvasData: RightTriCanvasData(
          totalSteps: steps.length,
          fills: [RightTriFilledRegion(vertices: [(x: 0, y: 0), (x: dD, y: 0), (x: 0, y: dH)], stepIndex: 1)],
          points: [
            const RightTriPoint(x: 0, y: 0, label: 'Base', stepIndex: 1, labelDx: -16, labelDy: 14),
            RightTriPoint(x: dD, y: 0, label: 'Target', stepIndex: 1, labelDx: 18, labelDy: 14, isHighlight: true),
            RightTriPoint(x: 0, y: dH, label: 'Eye', stepIndex: 1, labelDx: -16, labelDy: -12, isHighlight: true),
          ],
          lines: [
            RightTriLine(x1: 0, y1: dH, x2: dD + 0.6, y2: dH, stepIndex: 1, role: RightTriLayerRole.auxiliaryLine, isDashed: true, arrowEnd: true, parallelChevrons: 1, midLabel: 'Horizontal Eye-Line', activeOnSteps: const [1]),
            RightTriLine(x1: 0, y1: 0, x2: 0, y2: dH, stepIndex: 1, role: RightTriLayerRole.oppositeSide, midLabel: 'H=${fmt(h)} $u', labelOffsetX: -32, labelOffsetY: 0),
            RightTriLine(x1: 0, y1: 0, x2: dD, y2: 0, stepIndex: 1, role: RightTriLayerRole.adjacentSide, parallelChevrons: 1, midLabel: 'D=${fmt(d)} $u', labelOffsetY: 18),
            RightTriLine(x1: 0, y1: dH, x2: dD, y2: 0, stepIndex: 1, role: RightTriLayerRole.hypotenuseSide, isDashed: true, midLabel: 'Line of Sight'),
          ],
          arcs: [
            RightTriArc(cx: 0, cy: dH, radius: math.min(dD, dH) * 0.34, startAngleRad: -angRad, sweepAngleRad: angRad, stepIndex: 1, role: RightTriLayerRole.targetResult, label: 'Depr ${fmt(angDeg, maxDec: 1)}°', labelRadiusOffset: 0.72, activeOnSteps: const [1, 2]),
            RightTriArc(cx: dD, cy: 0, radius: math.min(dD, dH) * 0.34, startAngleRad: math.pi - angRad, sweepAngleRad: angRad, stepIndex: 1, role: RightTriLayerRole.targetResult, label: 'Elev ${fmt(angDeg, maxDec: 1)}°', labelRadiusOffset: 0.68, activeOnSteps: const [1, 2]),
          ],
          rightAngles: [
            RightTriRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(dD, dH) * 0.16, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Z-Shape: Depression} = \\text{Elevation} = \\tan^{-1}(${fmt4(tanV)}) = ${fmt(angDeg, maxDec: 1)}^\\circ',
          card1Title: 'tan θ',
          card1LaTeX: fmt4(tanV),
          card2Title: 'Depression ∠',
          card2LaTeX: '\\mathbf{${fmt(angDeg, maxDec: 1)}^\\circ}',
          card3Title: 'Line of Sight',
          card3LaTeX: '${fmt(los)}\\text{ $uTex}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Angle of Depression} = ${fmt(angDeg, maxDec: 1)}^\\circ}',
        ),
      );
    } else if (variant == 1) {
      // NECO Ex. 15.4 #4b — Sun Altitude & Pole Shadow (Pole 7 m, Sun Altitude 60° -> Shadow 4.04 m!)
      final double h = _parsePos(p1Raw, 'Pole Height');
      final double sunAlt = _parseAcuteAngle(p2Raw, 'Altitude of the Sun (°)');
      final double tanA = math.tan(_degToRad(sunAlt));
      final double shadow = h / tanA;
      final bool isSixty = (sunAlt - 60.0).abs() < 0.05;
      final String exactShadowTex =
      isSixty ? '\\frac{${fmt(h)}\\sqrt{3}}{3}' : fmt(shadow);

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'Sun Altitude = Angle of Elevation From Tip of Shadow!',
        title: 'Step 1: Model Vertical Pole (\$${fmt(h)}\\text{ $uTex}\$) & Shadow \$s\$ With Sun Altitude \$${fmt(sunAlt)}^\\circ\$!',
        description:
        '• The **altitude of the sun** is the angle of elevation (**\$${fmt(sunAlt)}^\\circ\$**) made by the sun\'s ray with the horizontal ground at the tip of the shadow!\n'
            '• Pole height **\$${fmt(h)}\\text{ $uTex}\$** is **OPP**, and horizontal shadow **\$s\$** is **ADJ** → use **TOA**!',
        mathLinesLaTeX: ['\\tan ${fmt(sunAlt)}^\\circ = \\frac{\\text{Pole Height}}{\\text{Shadow } s} = \\frac{${fmt(h)}}{s}'],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'Swap & Divide (TOA)',
        title: 'Step 2: Solve for Shadow Length \$s = \\frac{${fmt(h)}}{\\tan ${fmt(sunAlt)}^\\circ} = ${fmt(shadow)}\\text{ $uTex}\$!',
        description:
        '• **\$s = \\frac{${fmt(h)}}{${fmt4(tanA)}} = \\mathbf{${fmt(shadow)}\\text{ $uTex}}\$**${isSixty ? ' (exact rationalised surd: **\$\\frac{${fmt(h)}}{\\sqrt{3}} = \\frac{${fmt(h)}\\sqrt{3}}{3}\$**)' : ''} ✓!',
        mathLinesLaTeX: [
          if (isSixty) 's = \\frac{${fmt(h)}}{\\sqrt{3}} = \\mathbf{\\frac{${fmt(h)}\\sqrt{3}}{3}} \\approx \\mathbf{${fmt(shadow)}\\text{ $uTex}}',
          if (!isSixty) 's = \\frac{${fmt(h)}}{${fmt4(tanA)}} = \\mathbf{${fmt(shadow)}\\text{ $uTex}}',
        ],
      ));

      final double sc = 3.2 / math.max(h, shadow);
      final double dH = h * sc, dS = shadow * sc;
      final String hTex = '\\textbf{NECO Sun Altitude \\& Shadow: } H=${fmt(h)}\\text{ $uTex}, \\; \\text{Alt}=${fmt(sunAlt)}^\\circ';

      return RightTriResult(
        solveMode: 4,
        variant: 1,
        ruleRecallTitle: 'Sun Altitude = Angle of Elevation Along the Sun\'s Ray!',
        ruleRecallBody: 'Pole = **OPP**, Shadow = **ADJ** → **\$\\text{Shadow} = \\frac{\\text{Pole Height}}{\\tan(\\text{Sun Altitude})}\$**!',
        finalAnswersLaTeX: {
          'Shadow Length': isSixty
              ? '\\mathbf{$exactShadowTex \\approx ${fmt(shadow)}\\text{ $uTex}}'
              : '\\mathbf{${fmt(shadow)}\\text{ $uTex}}',
          'Pole Height': '${fmt(h)}\\text{ $uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{\\text{Shadow} = ${fmt(shadow)}\\text{ $uTex}}']),
        steps: steps,
        canvasData: RightTriCanvasData(
          totalSteps: steps.length,
          fills: [RightTriFilledRegion(vertices: [(x: 0, y: 0), (x: dS, y: 0), (x: 0, y: dH)], stepIndex: 1)],
          points: [
            const RightTriPoint(x: 0, y: 0, label: 'Base', stepIndex: 1, labelDx: -16, labelDy: 14),
            RightTriPoint(x: dS, y: 0, label: 'Shadow Tip', stepIndex: 1, labelDx: 24, labelDy: 14, isHighlight: true),
            RightTriPoint(x: 0, y: dH, label: 'Pole Top', stepIndex: 1, labelDx: -18, labelDy: -14),
          ],
          lines: [
            RightTriLine(x1: 0, y1: 0, x2: 0, y2: dH, stepIndex: 1, role: RightTriLayerRole.oppositeSide, midLabel: 'Pole=${fmt(h)} $u', labelOffsetX: -36, labelOffsetY: 0),
            RightTriLine(x1: 0, y1: 0, x2: dS, y2: 0, stepIndex: 1, role: RightTriLayerRole.targetResult, midLabel: 'Shadow=${fmt(shadow)} $u', labelOffsetY: 18, activeOnSteps: const [2]),
            RightTriLine(x1: 0, y1: dH, x2: dS, y2: 0, stepIndex: 1, role: RightTriLayerRole.auxiliaryLine, isDashed: true, arrowEnd: true, midLabel: 'Sun Ray'),
          ],
          arcs: [
            RightTriArc(cx: dS, cy: 0, radius: math.min(dS, dH) * 0.34, startAngleRad: math.pi - _degToRad(sunAlt), sweepAngleRad: _degToRad(sunAlt), stepIndex: 1, role: RightTriLayerRole.targetResult, label: '${fmt(sunAlt)}°'),
          ],
          rightAngles: [
            RightTriRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(dS, dH) * 0.16, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 's = \\frac{${fmt(h)}}{\\tan ${fmt(sunAlt)}^\\circ} \\approx ${fmt(shadow)}\\text{ $uTex}',
          card1Title: 'Pole Height',
          card1LaTeX: '${fmt(h)}\\text{ $uTex}',
          card2Title: 'Sun Altitude',
          card2LaTeX: '${fmt(sunAlt)}^\\circ',
          card3Title: 'Shadow',
          card3LaTeX: '\\mathbf{${fmt(shadow)}\\text{ $uTex}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Shadow Length} = ${fmt(shadow)}\\text{ $uTex}}',
        ),
      );
    } else {
      // Variant 2: WAEC Ex. 15.4 #8 — Observer With Eye Height Guardrail!
      // Eye E = 1.5 m above ground, Z is 12 m from pole foot Y, ∠XEY = 50° -> upper = 14.30 m -> TOTAL = 15.80 ≈ 16 m!
      final double eyeH = _parsePos(p1Raw, 'Observer Eye Height Above Ground');
      final double distD = _parsePos(p2Raw, 'Horizontal Distance From Pole');
      final double elevAng = _parseAcuteAngle(p3Raw, 'Angle of Elevation From Eye (°)');
      final double tanE = math.tan(_degToRad(elevAng));
      final double upperPole = distD * tanE;
      final double totalHeight = upperPole + eyeH;

      steps.add(RightTriStep(
        stepNumber: 1,
        ruleUsed: 'Draw Horizontal Eye-Level Line EM ∥ Ground ZY!',
        title: 'Step 1: Split Pole \$XY\$ at Eye Level \$M\$ → Bottom = \$${fmt(eyeH)}\\text{ $uTex}\$, Upper = \$h\$!',
        description:
        '• Draw a horizontal dashed line from observer\'s eye **\$E\$** across to point **\$M\$** on the vertical pole.\n'
            '• Below eye level is a rectangle (**\$|MY| = |EZ| = ${fmt(eyeH)}\\text{ $uTex}\$**, **\$|EM| = ${fmt(distD)}\\text{ $uTex}\$**); above eye level is right-angled **\$\\triangle XME\$**!',
        mathLinesLaTeX: ['|XY| = |XM| + |MY| = h + ${fmt(eyeH)}\\text{ $uTex}'],
        isRuleRecall: true,
      ));
      steps.add(RightTriStep(
        stepNumber: 2,
        ruleUsed: 'TOA in Upper Right Triangle △XME',
        title: 'Step 2: Find Upper Pole Height \$|XM| = ${fmt(distD)}\\tan ${fmt(elevAng)}^\\circ = ${fmt(upperPole)}\\text{ $uTex}\$!',
        description:
        '• Inside upper **\$\\triangle XME\$**: **\$\\tan ${fmt(elevAng)}^\\circ = \\frac{|XM|}{${fmt(distD)}} \\implies |XM| = ${fmt(distD)}(${fmt4(tanE)}) = \\mathbf{${fmt(upperPole)}\\text{ $uTex}}\$**!',
        mathLinesLaTeX: ['|XM| = ${fmt(distD)}\\tan ${fmt(elevAng)}^\\circ = ${fmt(distD)}(${fmt4(tanE)}) = \\mathbf{${fmt(upperPole)}\\text{ $uTex}}'],
      ));
      steps.add(RightTriStep(
        stepNumber: 3,
        ruleUsed: 'WAEC EYE-HEIGHT GUARDRAIL — NEVER Forget to Add Eye Height!',
        title: 'Step 3: Add Observer\'s Eye Height (\$${fmt(eyeH)}\\text{ $uTex}\$) → Total Pole Height = \$${fmt(totalHeight)}\\text{ $uTex} \\approx ${totalHeight.round()}\\text{ $uTex}\$!',
        description:
        '• **Classic WAEC Mistake Avoided!** **\$${fmt(upperPole)}\\text{ $uTex}\$** is ONLY the height above the student\'s eyes — add **\$${fmt(eyeH)}\\text{ $uTex}\$** to measure from the **ground**:\n'
            '• **\$|XY| = ${fmt(upperPole)} + ${fmt(eyeH)} = ${fmt(totalHeight)}\\text{ $uTex} \\approx \\mathbf{${totalHeight.round()}\\text{ $uTex}}\$** (to the nearest whole $u) ✓!',
        mathLinesLaTeX: [
          '|XY| = ${fmt(upperPole)} + ${fmt(eyeH)} = \\mathbf{${fmt(totalHeight)}\\text{ $uTex}}',
          '\\text{To nearest whole $uTex: } \\mathbf{${totalHeight.round()}\\text{ $uTex}}',
        ],
      ));

      final double sc = 3.2 / math.max(totalHeight, distD);
      final double dDist = distD * sc;
      final double dEye = math.max(eyeH * sc, 0.45);
      final double dTot = dEye + upperPole * sc;
      final String hTex = '\\textbf{WAEC Eye-Height Elevation: } e=${fmt(eyeH)}, \\; d=${fmt(distD)}\\text{ $uTex}, \\; ${fmt(elevAng)}^\\circ';

      return RightTriResult(
        solveMode: 4,
        variant: 2,
        ruleRecallTitle: 'WAEC EYE-HEIGHT GUARDRAIL: Total Pole Height = Upper Triangle Height + Eye Height!',
        ruleRecallBody: 'Always split the pole at eye level: solve **\$h = d\\tan\\theta\$**, then **ADD \$e = ${fmt(eyeH)}\\text{ $uTex}\$** at the end!',
        finalAnswersLaTeX: {
          'Upper Pole |XM|': '${fmt(upperPole)}\\text{ $uTex}',
          'Eye Height Added': '+ ${fmt(eyeH)}\\text{ $uTex}',
          'Total Height |XY|': '\\mathbf{${fmt(totalHeight)}\\text{ $uTex}}',
          'Nearest Whole $u': '\\mathbf{${totalHeight.round()}\\text{ $uTex}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; |XY| = ${fmt(upperPole)} + ${fmt(eyeH)} = \\mathbf{${fmt(totalHeight)}\\text{ $uTex}} \\approx \\mathbf{${totalHeight.round()}\\text{ $uTex}}',
        ]),
        steps: steps,
        canvasData: RightTriCanvasData(
          totalSteps: steps.length,
          fills: [
            RightTriFilledRegion(vertices: [(x: 0, y: dEye), (x: dDist, y: dEye), (x: dDist, y: dTot)], stepIndex: 2, role: RightTriLayerRole.targetResult, activeOnSteps: const [2]),
          ],
          points: [
            const RightTriPoint(x: 0, y: 0, label: 'Z', stepIndex: 1, labelDx: -14, labelDy: 14),
            RightTriPoint(x: 0, y: dEye, label: 'E (Eye)', stepIndex: 1, labelDx: -24, labelDy: -6, isHighlight: true),
            RightTriPoint(x: dDist, y: 0, label: 'Y', stepIndex: 1, labelDx: 14, labelDy: 14),
            RightTriPoint(x: dDist, y: dEye, label: 'M', stepIndex: 1, labelDx: 14, labelDy: 0),
            RightTriPoint(x: dDist, y: dTot, label: 'X', stepIndex: 1, labelDx: 14, labelDy: -14, isHighlight: true),
          ],
          lines: [
            RightTriLine(x1: 0, y1: 0, x2: dDist, y2: 0, stepIndex: 1, role: RightTriLayerRole.adjacentSide, midLabel: 'Ground = ${fmt(distD)} $u', labelOffsetY: 18),
            RightTriLine(x1: 0, y1: 0, x2: 0, y2: dEye, stepIndex: 1, role: RightTriLayerRole.auxiliaryLine, midLabel: 'e=${fmt(eyeH)}', labelOffsetX: -26, labelOffsetY: 0, activeOnSteps: const [1, 3]),
            RightTriLine(x1: 0, y1: dEye, x2: dDist, y2: dEye, stepIndex: 1, role: RightTriLayerRole.auxiliaryLine, isDashed: true, midLabel: '${fmt(distD)} $u', activeOnSteps: const [1, 2]),
            RightTriLine(x1: dDist, y1: 0, x2: dDist, y2: dEye, stepIndex: 1, role: RightTriLayerRole.auxiliaryLine, midLabel: '+${fmt(eyeH)}', labelOffsetX: 24, labelOffsetY: 0, activeOnSteps: const [3]),
            RightTriLine(x1: dDist, y1: dEye, x2: dDist, y2: dTot, stepIndex: 1, role: RightTriLayerRole.oppositeSide, midLabel: 'h=${fmt(upperPole)}', labelOffsetX: 30, labelOffsetY: 0, activeOnSteps: const [2, 3]),
            RightTriLine(x1: 0, y1: dEye, x2: dDist, y2: dTot, stepIndex: 1, role: RightTriLayerRole.hypotenuseSide, isDashed: true),
          ],
          arcs: [
            RightTriArc(cx: 0, cy: dEye, radius: dDist * 0.24, startAngleRad: 0, sweepAngleRad: _degToRad(elevAng), stepIndex: 1, role: RightTriLayerRole.targetResult, label: '${fmt(elevAng)}°', labelRadiusOffset: 0.52),
          ],
          rightAngles: [
            RightTriRightAngle(vx: dDist, vy: dEye, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: dDist * 0.12, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '|XM|=${fmt(upperPole)} + e=${fmt(eyeH)} \\implies |XY|=${fmt(totalHeight)}\\text{ $uTex} \\approx ${totalHeight.round()}\\text{ $uTex}',
          card1Title: 'Upper |XM|',
          card1LaTeX: '${fmt(upperPole)}\\text{ $uTex}',
          card2Title: 'Total |XY|',
          card2LaTeX: '\\mathbf{${fmt(totalHeight)}\\text{ $uTex}}',
          card3Title: 'Nearest $u',
          card3LaTeX: '\\mathbf{${totalHeight.round()}\\text{ $uTex}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Total Pole Height} = ${fmt(totalHeight)}\\text{ $uTex} \\approx ${totalHeight.round()}\\text{ $uTex}}',
        ),
      );
    }
  }
}