import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'sector_and_cone_models.dart';

class SectorAndConeLogic {
  static const List<String> units = ['cm', 'm', 'mm'];

  // ===========================================================================
  // CURATED SS1 & WAEC SECTOR-TO-CONE PRESETS (Zero textbook page numbers!)
  // ===========================================================================
  static const List<SectorConePreset> examPresets = [
    // Mode 0: Interactive Sector-to-Cone Folding Proof Studio
    SectorConePreset(
      chipLabel: "Folding Proof Lab: Sector l = 10 cm, θ = 216° → r = 6 cm",
      coneMode: 0,
      piMode: 0,
      unit: 'cm',
      p1: "10",
      p2: "216",
    ),

    // Mode 1: Fold Sector Into Cone Solver
    SectorConePreset(
      chipLabel: "WAEC Fold Sector: l = 7.2 cm, θ = 300° → r = 6 cm, β = 113°",
      coneMode: 1,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "7.2",
      p2: "300",
    ),
    SectorConePreset(
      chipLabel: "Fold Sector: l = 8 cm, θ = 280° → r = 6.22 cm, β = 102°",
      coneMode: 1,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "8",
      p2: "280",
    ),
    SectorConePreset(
      chipLabel: "Fold Sector: l = 10 cm, θ = 210° → r = 5.83 cm, h = 8.12 cm",
      coneMode: 1,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "10",
      p2: "210",
    ),
    SectorConePreset(
      chipLabel: "Find Circle Radius l: Cone r = 7 cm, θ = 320° → l = 7.88 cm",
      coneMode: 1,
      variant: 1,
      piMode: 0,
      unit: 'cm',
      p1: "7",
      p2: "320",
      typoNote:
      'Textbook Answer-Key Correction: In Exercise 17.5 #3 (r = 7 cm, θ = 320°), the printed answer key writes l = 6.225 cm (multiplying by 320/360 instead of 360/320). Because slant height l is the hypotenuse of the cone, l MUST exceed base radius r: l = (7 × 360°) ÷ 320° = 7.875 cm!',
    ),

    // Mode 2: Cone Dimensions & Surface Area Calculator
    SectorConePreset(
      chipLabel: "Cone CSA: r = 5 cm, Height h = 8 cm → l = 9.43 cm, CSA = 148.2 cm²",
      coneMode: 2,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "5",
      p2: "8",
    ),
    SectorConePreset(
      chipLabel: "Cone CSA: Diameter = 24 cm, Height h = 11 cm → CSA = 614 cm²",
      coneMode: 2,
      variant: 0,
      useDiameter: true,
      piMode: 0,
      unit: 'cm',
      p1: "24",
      p2: "11",
    ),
    SectorConePreset(
      chipLabel: "WAEC Cone TSA: r = 5 cm, Height h = 12 cm → TSA = 282.86 cm²",
      coneMode: 2,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "5",
      p2: "12",
    ),

    // Mode 3: Reverse Curved Surface Area Solver
    SectorConePreset(
      chipLabel: "Reverse CSA (π): CSA = 50π cm², l = 8 cm → r = 6.25 cm, β = 103°",
      coneMode: 3,
      variant: 0,
      csaIsMultipleOfPi: true,
      piMode: 0,
      unit: 'cm',
      p1: "50",
      p2: "8",
    ),
    SectorConePreset(
      chipLabel: "Reverse CSA (π): CSA = 108π cm², r = 8 cm → l = 13.5 cm",
      coneMode: 3,
      variant: 1,
      csaIsMultipleOfPi: true,
      piMode: 0,
      unit: 'cm',
      p1: "108",
      p2: "8",
    ),
    SectorConePreset(
      chipLabel: "Reverse CSA (Plain): CSA = 132 cm², r = 8 cm → l = 5.25 cm",
      coneMode: 3,
      variant: 1,
      csaIsMultipleOfPi: false,
      piMode: 0,
      unit: 'cm',
      p1: "132",
      p2: "8",
      typoNote:
      'Geometric Guardrail: In Exercise 17.5 #7 (CSA = 132 cm², r = 8 cm), solving πrl = 132 gives l = 5.25 cm. Algebraically l = 5.25 cm, though physically a right circular cone requires l > r so that h = √(l² − r²) is real.',
    ),

    // Mode 4: Conical Light Beam & Divergent Angle Solver
    SectorConePreset(
      chipLabel: "Security Light Beam: Patch r = 12 cm, Dist = 60 cm → l = 61.19 cm, β = 22.6°",
      coneMode: 4,
      unit: 'cm',
      p1: "12",
      p2: "60",
    ),
    SectorConePreset(
      chipLabel: "Light Source Beam: Patch r = 10 cm, Dist = 40 cm → l = 41.23 cm, β = 28°",
      coneMode: 4,
      unit: 'cm',
      p1: "10",
      p2: "40",
    ),
  ];

  static double _radToDeg(double r) => r * 180.0 / math.pi;

  static String fmt(double v, {int maxDec = 2}) {
    if (v.abs() < 1e-9) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static int _gcd(int a, int b) {
    int x = a.abs(), y = b.abs();
    while (y != 0) {
      final int t = x % y;
      x = y;
      y = t;
    }
    return x == 0 ? 1 : x;
  }

  static ({int num, int den}) _reduceAngleFraction(double deg) {
    if ((deg - deg.roundToDouble()).abs() < 1e-6) {
      final int n = deg.round();
      final int g = _gcd(n, 360);
      return (num: n ~/ g, den: 360 ~/ g);
    }
    if ((deg * 2 - (deg * 2).roundToDouble()).abs() < 1e-6) {
      final int n = (deg * 2).round();
      final int g = _gcd(n, 720);
      return (num: n ~/ g, den: 720 ~/ g);
    }
    return (num: 0, den: 0);
  }

  static double _piVal(int piMode) =>
      piMode == 0 ? 22.0 / 7.0 : (piMode == 1 ? 3.142 : math.pi);

  static String _piTex(int piMode) =>
      piMode == 0 ? '\\frac{22}{7}' : (piMode == 1 ? '3.142' : '\\pi');

  static String _fmtPiQty(double coeff, int piMode, {int maxDec = 2}) {
    if (piMode == 2) {
      if (coeff.abs() < 1e-9) return '0';
      if ((coeff - 1.0).abs() < 1e-9) return '\\pi';
      return '${fmt(coeff, maxDec: maxDec)}\\pi';
    }
    return fmt(coeff * _piVal(piMode), maxDec: maxDec);
  }

  static double _parsePos(String raw, String name) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll('−', '-')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a positive number for $name.');
    }
    double? v;
    if (s.contains('/')) {
      final parts = s.split('/');
      if (parts.length == 2) {
        final double? a = double.tryParse(parts[0].trim());
        final double? b = double.tryParse(parts[1].trim());
        if (a != null && b != null && b != 0) v = a / b;
      }
    } else {
      v = double.tryParse(s);
    }
    if (v == null || v <= 0) {
      throw FormatException('$name must be a positive number greater than 0.');
    }
    return v;
  }

  static double _parseOpt(String raw, double fallback) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll('−', '-')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) return fallback;
    return _parsePos(s, 'Value');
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
    final RegExp symReg = RegExp(r'(°|→|↔|≈|½|−|×|÷|=|≠|≤|≥|²|√|π|θ|β|φ)');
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
          case '↔':
            out.write(' \\leftrightarrow ');
            break;
          case '≈':
            out.write(' \\approx ');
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
          case 'π':
            out.write('\\pi');
            break;
          case 'θ':
            out.write('\\theta');
            break;
          case 'β':
            out.write('\\beta');
            break;
          case 'φ':
            out.write('\\phi');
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
      List<SectorConeStep> steps,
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
  static SectorConeResult solve({
    required int coneMode,
    int variant = 0,
    bool useDiameter = false,
    bool csaIsMultipleOfPi = false,
    int piMode = 0,
    String unit = 'cm',
    String p1Raw = '',
    String p2Raw = '',
    String typoNote = '',
  }) {
    try {
      switch (coneMode) {
        case 0:
          return _solveFoldingProofLab(
            piMode: piMode.clamp(0, 2),
            u: unit,
            sectorRadiusRaw: p1Raw,
            sectorAngleRaw: p2Raw,
          );
        case 1:
          return _solveSectorToCone(
            variant: variant.clamp(0, 1),
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            typoNote: typoNote,
          );
        case 2:
          return _solveConeDimensions(
            variant: variant.clamp(0, 1),
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 3:
          return _solveReverseCSA(
            variant: variant.clamp(0, 1),
            csaIsMultipleOfPi: csaIsMultipleOfPi,
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            typoNote: typoNote,
          );
        case 4:
          return _solveLightBeamCone(
            useDiameter: useDiameter,
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        default:
          return SectorConeResult.error(
            coneMode: coneMode,
            message: 'Unknown Sector & Cone mode.',
          );
      }
    } catch (e) {
      return SectorConeResult.error(
        coneMode: coneMode,
        message: e is FormatException
            ? e.message
            : 'Please check your sector/cone inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: INTERACTIVE SECTOR-TO-CONE FOLDING PROOF STUDIO (Fig. 17.25a <-> b)
  // ===========================================================================
  static SectorConeResult _solveFoldingProofLab({
    required int piMode,
    required String u,
    required String sectorRadiusRaw,
    required String sectorAngleRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final double l = _parseOpt(sectorRadiusRaw, 10.0);
    final double theta = _parseOpt(sectorAngleRaw, 216.0).clamp(30.0, 345.0);

    final double r = (theta / 360.0) * l;
    final double h = math.sqrt(math.max(0.0, l * l - r * r));
    final double beta = 2.0 * _radToDeg(math.asin((r / l).clamp(0.0, 1.0)));
    final double pi = _piVal(piMode);
    final double csa = pi * r * l;
    final double tsa = pi * r * (l + r);

    final List<SectorConeStep> steps = [
      SectorConeStep(
        stepNumber: 1,
        ruleUsed: 'Identity 1: Sector Radius l = Cone Slant Height l',
        title: 'Step 1: When Sector \$OXY\$ Folds Into a Cone, Its Straight Edges \$OX\$ and \$OY\$ Meet to Form Slant Height \$l = ${fmt(l)}$uTex\$!',
        description:
        '• Cut out circular sector **\$OXY\$** of radius **\$l = ${fmt(l)}$uTex\$** and central angle **\$\\theta\$**.\n'
            '• Bring the two straight edges **\$OX\$** and **\$OY\$** together: the centre **\$O\$** becomes the **apex (vertex)** of the cone, and the sector radius **\$l\$** becomes the cone\'s **slant height \$l\$**!',
        mathLinesLaTeX: [
          '\\text{Sector Radius } l = \\text{Cone Slant Height } l = \\mathbf{${fmt(l)}$uTex}',
        ],
        isRuleRecall: true,
      ),
      SectorConeStep(
        stepNumber: 2,
        ruleUsed: 'Identity 2: Curved Arc XY = Base Circumference 2πr → r / l = θ / 360°',
        title: 'Step 2: Equate Curved Arc \$\\frac{\\theta}{360^\\circ}(2\\pi l)\$ to Base Circumference \$2\\pi r\$ → \$\\frac{r}{l} = \\frac{\\theta}{360^\\circ}\$!',
        description:
        '• The red curved arc **\$XY\$** curls around to become the circular base rim of the cone:\n'
            '  – **\$\\frac{\\theta}{360^\\circ} \\times 2\\pi l = 2\\pi r\$**.\n'
            '• Cancel **\$2\\pi\$** on both sides to get the master folding ratio: **\$\\frac{r}{l} = \\frac{\\theta}{360^\\circ} \\implies r = \\frac{\\theta}{360^\\circ} l\$**!',
        mathLinesLaTeX: [
          '\\frac{\\theta}{360^\\circ} \\times 2\\pi l = 2\\pi r \\implies \\mathbf{\\frac{r}{l} = \\frac{\\theta}{360^\\circ}}',
        ],
      ),
      SectorConeStep(
        stepNumber: 3,
        ruleUsed: 'Identity 3: Area of Sector = Curved Surface Area of Cone = πrl',
        title: 'Step 3: Substitute \$\\frac{\\theta}{360^\\circ} = \\frac{r}{l}\$ Into Sector Area \$\\frac{\\theta}{360^\\circ}\\pi l^2\$ → \$\\text{CSA} = \\pi r l\$!',
        description:
        '• The flat paper of the sector forms the entire **curved surface** of the cone with zero stretching:\n'
            '  – **\$\\text{CSA} = \\text{Area of Sector} = \\frac{\\theta}{360^\\circ}\\pi l^2 = \\left(\\frac{r}{l}\\right)\\pi l^2 = \\mathbf{\\pi r l}\$**!\n'
            '• **Exam Guardrail (Fixing p. 240):** Notice that the cone\'s **vertical (apex) angle \$\\beta\$** is **NOT** equal to **\$\\theta\$** — instead **\$\\sin(\\frac{\\beta}{2}) = \\frac{r}{l} \\implies \\beta = 2\\sin^{-1}(\\frac{r}{l})\$**!',
        mathLinesLaTeX: [
          '\\text{CSA} = \\left(\\frac{r}{l}\\right)\\pi l^2 = \\mathbf{\\pi r l}, \\qquad \\text{TSA} = \\pi r l + \\pi r^2 = \\mathbf{\\pi r(l + r)}',
          '\\text{Cone Vertical Angle } \\beta = 2\\sin^{-1}\\left(\\frac{r}{l}\\right) \\neq \\theta',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Sector-to-Cone Folding Proof: } \\frac{r}{l} = \\frac{\\theta}{360^\\circ}, \\; \\text{CSA} = \\pi r l';
    return SectorConeResult(
      coneMode: 0,
      ruleRecallTitle: 'Master Folding Identities (and Fixing a Common Textbook Confusion!)',
      ruleRecallBody:
      'When a sector of radius **\$l\$** and angle **\$\\theta\$** folds into a cone of base radius **\$r\$**: (1) **\$\\frac{r}{l} = \\frac{\\theta}{360^\\circ}\$**, (2) **\$\\text{CSA} = \\pi r l\$**, and (3) the cone\'s **vertical (apex) angle \$\\beta = 2\\sin^{-1}(r/l)\$** is **NEVER** equal to **\$\\theta\$**!',
      finalAnswersLaTeX: {
        'Folding Ratio': '\\mathbf{\\frac{r}{l} = \\frac{\\theta}{360^\\circ}}',
        'Curved Surface Area': '\\mathbf{\\pi r l}',
        'Total Surface Area': '\\mathbf{\\pi r(l + r)}',
        'Vertical (Apex) Angle': '\\mathbf{\\beta = 2\\sin^{-1}\\left(\\frac{r}{l}\\right)}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\frac{r}{l} = \\frac{\\theta}{360^\\circ}, \\qquad \\text{CSA} = \\pi r l, \\qquad \\beta = 2\\sin^{-1}\\left(\\frac{r}{l}\\right)',
      ]),
      steps: steps,
      canvasData: SectorConeCanvasData(
        totalSteps: steps.length,
        visualKind: SectorConeVisualKind.foldingProof,
        sectorRadiusL: l,
        sectorAngleDeg: theta,
        baseRadiusR: r,
        heightH: h,
        verticalAngleDeg: beta,
        csaVal: csa,
        tsaVal: tsa,
        unit: u,
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Drag the Live Sector Angle Slider Below to Fold Different Sectors Into Cones!}',
        card1Title: 'Base Radius r',
        card1LaTeX: '${fmt(r)}$uTex',
        card2Title: 'Slant Height l',
        card2LaTeX: '${fmt(l)}$uTex',
        card3Title: 'CSA = πrl',
        card3LaTeX: '${_fmtPiQty(r * l, piMode)}$u2Tex',
        bottomSummaryLaTeX:
        '\\text{Curved Arc } XY = \\text{Base Rim } 2\\pi r \\implies \\text{CSA} = \\mathbf{\\pi r l}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: FOLD SECTOR INTO CONE SOLVER (Ex. 17.5 #3, #4, #5 WAEC, Rev. Ex. 18 #1)
  // ===========================================================================
  static SectorConeResult _solveSectorToCone({
    required int variant, // 0 = Given Sector Radius l & θ, 1 = Given Cone Radius r & θ
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
    String typoNote = '',
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';

    late double l;
    late double r;
    final double theta = _parsePos(p2Raw, 'Sector Central Angle θ (°)');
    if (theta >= 360.0) {
      throw const FormatException(
        'Sector central angle θ must be strictly between 0° and 360°.',
      );
    }

    final frac = _reduceAngleFraction(theta);
    final bool hasReducedFrac = frac.den > 0 && frac.den < 360;
    final String fracTex = hasReducedFrac
        ? '\\frac{${frac.num}}{${frac.den}}'
        : '\\frac{${fmt(theta)}^\\circ}{360^\\circ}';

    if (variant == 0) {
      l = _parsePos(p1Raw, 'Sector Radius / Slant Height l ($u)');
      r = (theta / 360.0) * l;
    } else {
      r = _parsePos(p1Raw, 'Cone Base Radius r ($u)');
      l = (360.0 * r) / theta;
    }

    final double h = math.sqrt(math.max(0.0, l * l - r * r));
    final double halfBeta = _radToDeg(math.asin((r / l).clamp(0.0, 1.0)));
    final double beta = 2.0 * halfBeta;
    final double pi = _piVal(piMode);
    final double csa = pi * r * l;
    final double tsa = pi * r * (l + r);

    final String csaDisp = _fmtPiQty(r * l, piMode);
    final String tsaDisp = _fmtPiQty(r * (l + r), piMode);

    final List<SectorConeStep> steps = [
      SectorConeStep(
        stepNumber: 1,
        ruleUsed: 'Use Folding Ratio r / l = θ / 360°',
        title: variant == 0
            ? 'Step 1: Find Cone Base Radius \$r = $fracTex \\times ${fmt(l)} = ${fmt(r, maxDec: 3)}$uTex\$!'
            : 'Step 1: Find Circle Sector Radius (Slant Height) \$l = \\frac{360^\\circ \\times ${fmt(r)}}{${fmt(theta)}^\\circ} = ${fmt(l, maxDec: 3)}$uTex\$!',
        description: variant == 0
            ? '• Equate arc length to base circumference: **\$\\frac{r}{l} = \\frac{\\theta}{360^\\circ} = $fracTex\$**.\n'
            '• Multiply by slant height **\$l = ${fmt(l)}$uTex\$**: **\$r = $fracTex \\times ${fmt(l)} = \\mathbf{${fmt(r, maxDec: 3)}$uTex}\$**.'
            : '• From **\$\\frac{r}{l} = \\frac{\\theta}{360^\\circ}\$**, cross-multiply to isolate **\$l\$**:\n'
            '• **\$l = \\frac{360^\\circ \\times ${fmt(r)}}{${fmt(theta)}^\\circ} = \\mathbf{${fmt(l, maxDec: 3)}$uTex}\$** *(note that **\$l = ${fmt(l, maxDec: 3)} > r = ${fmt(r)}\$**, as required for every real cone!)*',
        mathLinesLaTeX: [
          if (variant == 0)
            'r = $fracTex \\times ${fmt(l)} = \\mathbf{${fmt(r, maxDec: 3)}$uTex}'
          else
            'l = \\frac{360^\\circ \\times ${fmt(r)}}{${fmt(theta)}^\\circ} = \\mathbf{${fmt(l, maxDec: 3)}$uTex}',
        ],
        isRuleRecall: true,
      ),
      SectorConeStep(
        stepNumber: 2,
        ruleUsed: 'Apply Pythagoras Theorem: h = √(l² − r²)',
        title: 'Step 2: Calculate Perpendicular Height \$h = \\sqrt{${fmt(l)}^2 - ${fmt(r)}^2} = ${fmt(h)}$uTex\$!',
        description:
        '• In the right-angled triangle formed by height **\$h\$**, base radius **\$r\$**, and slant height **\$l\$**:\n'
            '• **\$h^2 = l^2 - r^2 = (${fmt(l)})^2 - (${fmt(r)})^2 = ${fmt(l * l)} - ${fmt(r * r)} = ${fmt(l * l - r * r)}\$**.\n'
            '• **\$h = \\sqrt{${fmt(l * l - r * r)}} = \\mathbf{${fmt(h)}$uTex}\$**.',
        mathLinesLaTeX: [
          'h = \\sqrt{${fmt(l)}^2 - ${fmt(r)}^2} = \\sqrt{${fmt(l * l - r * r)}} = \\mathbf{${fmt(h)}$uTex}',
        ],
      ),
      SectorConeStep(
        stepNumber: 3,
        ruleUsed: 'Vertical (Apex) Angle β = 2 sin⁻¹(r / l)',
        title: 'Step 3: Find Vertical Angle \$\\beta = 2\\sin^{-1}\\left(\\frac{${fmt(r)}}{${fmt(l)}}\\right) = ${fmt(beta, maxDec: 1)}^\\circ \\approx ${beta.round()}^\\circ\$!',
        description:
        '• Half of the apex angle satisfies **\$\\sin\\left(\\frac{\\beta}{2}\\right) = \\frac{r}{l} = \\frac{${fmt(r)}}{${fmt(l)}} = ${fmt(r / l, maxDec: 4)}\$**.\n'
            '• **\$\\frac{\\beta}{2} = \\sin^{-1}(${fmt(r / l, maxDec: 4)}) = ${fmt(halfBeta, maxDec: 2)}^\\circ\$**.\n'
            '• Double for the full vertical angle at the vertex: **\$\\beta = 2 \\times ${fmt(halfBeta, maxDec: 2)}^\\circ = \\mathbf{${fmt(beta, maxDec: 1)}^\\circ}\$** (nearest degree: **\$${beta.round()}^\\circ\$**).',
        mathLinesLaTeX: [
          '\\beta = 2\\sin^{-1}\\left(\\frac{${fmt(r)}}{${fmt(l)}}\\right) = 2(${fmt(halfBeta, maxDec: 2)}^\\circ) = \\mathbf{${fmt(beta, maxDec: 1)}^\\circ}',
        ],
      ),
      SectorConeStep(
        stepNumber: 4,
        ruleUsed: 'Curved Surface Area (πrl) & Total Surface Area (πr(l + r))',
        title: 'Step 4: Compute \$\\text{CSA} = $csaDisp$u2Tex\$ and \$\\text{TSA} = $tsaDisp$u2Tex\$!',
        description:
        '• **Curved Surface Area:** **\$\\text{CSA} = \\pi r l = ${_piTex(piMode)} \\times ${fmt(r)} \\times ${fmt(l)} = \\mathbf{$csaDisp$u2Tex}\$**.\n'
            '• **Total Surface Area (Including Circular Base):** **\$\\text{TSA} = \\pi r(l + r) = ${_piTex(piMode)} \\times ${fmt(r)} \\times (${fmt(l)} + ${fmt(r)}) = \\mathbf{$tsaDisp$u2Tex}\$** ✓!',
        mathLinesLaTeX: [
          '\\text{CSA} = ${_piTex(piMode)} \\times ${fmt(r)} \\times ${fmt(l)} = \\mathbf{$csaDisp$u2Tex}',
          '\\text{TSA} = ${_piTex(piMode)} \\times ${fmt(r)} \\times ${fmt(l + r)} = \\mathbf{$tsaDisp$u2Tex}',
        ],
      ),
    ];

    final String hTex = variant == 0
        ? '\\textbf{Fold Sector Into Cone: } l = ${fmt(l)}$uTex, \\; \\theta = ${fmt(theta)}^\\circ'
        : '\\textbf{Sector Radius from Cone: } r = ${fmt(r)}$uTex, \\; \\theta = ${fmt(theta)}^\\circ';

    return SectorConeResult(
      coneMode: 1,
      ruleRecallTitle: 'Sector-to-Cone Conversion Recipe: r / l = θ / 360° & β = 2 sin⁻¹(r / l)',
      ruleRecallBody:
      'First link **\$r\$**, **\$l\$**, and **\$\\theta\$** via **\$\\frac{r}{l} = \\frac{\\theta}{360^\\circ}\$**; then use Pythagoras (**\$h = \\sqrt{l^2 - r^2}\$**) and **\$\\beta = 2\\sin^{-1}(r/l)\$**!',
      typoNotice: typoNote,
      finalAnswersLaTeX: {
        if (variant == 0)
          'Base Radius (r)': '\\mathbf{${fmt(r, maxDec: 3)}$uTex}'
        else
          'Sector Radius / Slant (l)': '\\mathbf{${fmt(l, maxDec: 3)}$uTex}',
        'Perpendicular Height (h)': '\\mathbf{${fmt(h)}$uTex}',
        'Vertical Angle (β)':
        '\\mathbf{${fmt(beta, maxDec: 1)}^\\circ} \\; (${beta.round()}^\\circ)',
        'Curved Surface Area': '\\mathbf{$csaDisp$u2Tex}',
        'Total Surface Area': '$tsaDisp$u2Tex',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'r = ${fmt(r, maxDec: 3)}$uTex, \\quad l = ${fmt(l, maxDec: 3)}$uTex, \\quad h = ${fmt(h)}$uTex, \\quad \\beta = \\mathbf{${fmt(beta, maxDec: 1)}^\\circ}',
      ]),
      steps: steps,
      canvasData: SectorConeCanvasData(
        totalSteps: steps.length,
        visualKind: SectorConeVisualKind.sectorToCone,
        sectorRadiusL: l,
        sectorAngleDeg: theta,
        baseRadiusR: r,
        heightH: h,
        verticalAngleDeg: beta,
        csaVal: csa,
        tsaVal: tsa,
        unit: u,
        arcRimHighlightSteps: const [1],
        slantHighlightSteps: const [1, 4],
        heightHighlightSteps: const [2],
        angleHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'r = ${fmt(r)}$uTex \\; | \\; l = ${fmt(l)}$uTex \\; | \\; h = ${fmt(h)}$uTex \\; | \\; \\beta = ${fmt(beta, maxDec: 1)}^\\circ',
        card1Title: variant == 0 ? 'Base Radius r' : 'Slant Height l',
        card1LaTeX: variant == 0 ? '\\mathbf{${fmt(r)}$uTex}' : '\\mathbf{${fmt(l)}$uTex}',
        card2Title: 'Vertical Angle β',
        card2LaTeX: '\\mathbf{${fmt(beta, maxDec: 1)}^\\circ}',
        card3Title: 'CSA = πrl',
        card3LaTeX: '\\mathbf{$csaDisp$u2Tex}',
        bottomSummaryLaTeX:
        'r = ${fmt(r)}$uTex, \\quad h = ${fmt(h)}$uTex, \\quad \\beta = \\mathbf{${fmt(beta, maxDec: 1)}^\\circ}, \\quad \\text{CSA} = \\mathbf{$csaDisp$u2Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: CONE DIMENSIONS & SURFACE AREA CALCULATOR (Ex. 17.5 #1, #2)
  // ===========================================================================
  static SectorConeResult _solveConeDimensions({
    required int variant, // 0 = Given r/d & Height h, 1 = Given r/d & Slant Height l
    required bool useDiameter,
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final double rawDim = _parsePos(
      p1Raw,
      useDiameter ? 'Base Diameter d ($u)' : 'Base Radius r ($u)',
    );
    final double r = useDiameter ? rawDim / 2.0 : rawDim;
    final double d = 2.0 * r;

    late double h;
    late double l;
    if (variant == 0) {
      h = _parsePos(p2Raw, 'Perpendicular Height h ($u)');
      l = math.sqrt(r * r + h * h);
    } else {
      l = _parsePos(p2Raw, 'Slant Height l ($u)');
      if (l <= r) {
        throw FormatException(
          'Slant height l (${fmt(l)} $u) must be strictly greater than base radius r (${fmt(r)} $u)!',
        );
      }
      h = math.sqrt(l * l - r * r);
    }

    final double pi = _piVal(piMode);
    final double csa = pi * r * l;
    final double baseArea = pi * r * r;
    final double tsa = csa + baseArea;
    final double beta = 2.0 * _radToDeg(math.asin((r / l).clamp(0.0, 1.0)));
    final double sectorTheta = (r / l) * 360.0;

    final String csaDisp = _fmtPiQty(r * l, piMode);
    final String baseDisp = _fmtPiQty(r * r, piMode);
    final String tsaDisp = _fmtPiQty(r * (l + r), piMode);

    final List<SectorConeStep> steps = [
      SectorConeStep(
        stepNumber: 1,
        ruleUsed: variant == 0
            ? 'Find Slant Height l via Pythagoras: l = √(r² + h²)'
            : 'Find Perpendicular Height h via Pythagoras: h = √(l² − r²)',
        title: variant == 0
            ? 'Step 1: ${useDiameter ? "Halve Diameter d = ${fmt(d)} → r = ${fmt(r)}, Then " : ""}Find Slant Height \$l = \\sqrt{${fmt(r)}^2 + ${fmt(h)}^2} = ${fmt(l)}$uTex\$!'
            : 'Step 1: ${useDiameter ? "Halve Diameter d = ${fmt(d)} → r = ${fmt(r)}, Then " : ""}Find Height \$h = \\sqrt{${fmt(l)}^2 - ${fmt(r)}^2} = ${fmt(h)}$uTex\$!',
        description:
        '${useDiameter ? '• **Convert Diameter to Radius:** **\$r = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.\n' : ''}'
            '${variant == 0 ? '• **Slant Height:** **\$l = \\sqrt{${fmt(r)}^2 + ${fmt(h)}^2} = \\sqrt{${fmt(r * r)} + ${fmt(h * h)}} = \\sqrt{${fmt(r * r + h * h)}} = \\mathbf{${fmt(l)}$uTex}\$**.' : '• **Perpendicular Height:** **\$h = \\sqrt{${fmt(l)}^2 - ${fmt(r)}^2} = \\sqrt{${fmt(l * l)} - ${fmt(r * r)}} = \\sqrt{${fmt(l * l - r * r)}} = \\mathbf{${fmt(h)}$uTex}\$**.'}',
        mathLinesLaTeX: [
          if (useDiameter) 'r = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}$uTex}',
          if (variant == 0)
            'l = \\sqrt{${fmt(r)}^2 + ${fmt(h)}^2} = \\mathbf{${fmt(l)}$uTex}'
          else
            'h = \\sqrt{${fmt(l)}^2 - ${fmt(r)}^2} = \\mathbf{${fmt(h)}$uTex}',
        ],
        isRuleRecall: true,
      ),
      SectorConeStep(
        stepNumber: 2,
        ruleUsed: 'Curved Surface Area of Cone = πrl',
        title: 'Step 2: Calculate Curved Surface Area \$\\text{CSA} = ${_piTex(piMode)} \\times ${fmt(r)} \\times ${fmt(l)} = $csaDisp$u2Tex\$!',
        description:
        '• **\$\\text{CSA} = \\pi r l = ${_piTex(piMode)} \\times ${fmt(r)} \\times ${fmt(l)} = \\mathbf{$csaDisp$u2Tex}\$**.',
        mathLinesLaTeX: [
          '\\text{CSA} = ${_piTex(piMode)} \\times ${fmt(r)} \\times ${fmt(l)} = \\mathbf{$csaDisp$u2Tex}',
        ],
      ),
      SectorConeStep(
        stepNumber: 3,
        ruleUsed: 'Total Surface Area = CSA + Base Circle = πr(l + r)',
        title: 'Step 3: Add Circular Base (\$\\pi r^2 = $baseDisp$u2Tex\$) → \$\\text{TSA} = $tsaDisp$u2Tex\$ (Unfolded Sector \$\\theta = ${fmt(sectorTheta, maxDec: 1)}^\\circ\$)!',
        description:
        '• **Base Circle Area:** **\$\\pi r^2 = ${_piTex(piMode)} \\times (${fmt(r)})^2 = $baseDisp$u2Tex\$**.\n'
            '• **Total Surface Area:** **\$\\text{TSA} = $csaDisp + $baseDisp = \\mathbf{$tsaDisp$u2Tex}\$**.\n'
            '• **Unfolded Net Sector Angle:** **\$\\theta = \\frac{r}{l} \\times 360^\\circ = \\frac{${fmt(r)}}{${fmt(l)}} \\times 360^\\circ = \\mathbf{${fmt(sectorTheta, maxDec: 1)}^\\circ}\$** (Apex angle **\$\\beta = ${fmt(beta, maxDec: 1)}^\\circ\$**) ✓!',
        mathLinesLaTeX: [
          '\\text{TSA} = $csaDisp + $baseDisp = \\mathbf{$tsaDisp$u2Tex}',
          '\\text{Unfolded Sector Angle } \\theta = \\frac{${fmt(r)}}{${fmt(l)}} \\times 360^\\circ = \\mathbf{${fmt(sectorTheta, maxDec: 1)}^\\circ}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Cone Surface Area: } r = ${fmt(r)}$uTex, \\; h = ${fmt(h)}$uTex, \\; l = ${fmt(l)}$uTex';
    return SectorConeResult(
      coneMode: 2,
      ruleRecallTitle: 'Cone Surface Area Guardrail: Always Use Slant Height l in πrl!',
      ruleRecallBody:
      'Never substitute perpendicular height **\$h\$** into **\$\\pi r l\$** — find **\$l = \\sqrt{r^2 + h^2}\$** via Pythagoras first!',
      finalAnswersLaTeX: {
        'Slant Height (l)': '\\mathbf{${fmt(l)}$uTex}',
        'Curved Surface Area': '\\mathbf{$csaDisp$u2Tex}',
        'Total Surface Area': '\\mathbf{$tsaDisp$u2Tex}',
        'Unfolded Sector Angle': '${fmt(sectorTheta, maxDec: 1)}^\\circ',
        'Vertical Angle (β)': '${fmt(beta, maxDec: 1)}^\\circ',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'l = ${fmt(l)}$uTex, \\quad \\text{CSA} = \\mathbf{$csaDisp$u2Tex}, \\quad \\text{TSA} = \\mathbf{$tsaDisp$u2Tex}',
      ]),
      steps: steps,
      canvasData: SectorConeCanvasData(
        totalSteps: steps.length,
        visualKind: SectorConeVisualKind.coneDimensions,
        sectorRadiusL: l,
        sectorAngleDeg: sectorTheta,
        baseRadiusR: r,
        heightH: h,
        verticalAngleDeg: beta,
        csaVal: csa,
        tsaVal: tsa,
        unit: u,
        slantHighlightSteps: const [1, 2],
        heightHighlightSteps: const [1],
        arcRimHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{CSA} = \\mathbf{$csaDisp$u2Tex} \\quad | \\quad \\text{TSA} = \\mathbf{$tsaDisp$u2Tex}',
        card1Title: 'Slant Height l',
        card1LaTeX: '\\mathbf{${fmt(l)}$uTex}',
        card2Title: 'Curved SA',
        card2LaTeX: '\\mathbf{$csaDisp$u2Tex}',
        card3Title: 'Total SA',
        card3LaTeX: '\\mathbf{$tsaDisp$u2Tex}',
        bottomSummaryLaTeX:
        '\\text{CSA} = \\mathbf{$csaDisp$u2Tex}, \\quad \\text{TSA} = \\mathbf{$tsaDisp$u2Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: REVERSE CURVED SURFACE AREA SOLVER (Example 12 & Ex. 17.5 #7–#10)
  // ===========================================================================
  static SectorConeResult _solveReverseCSA({
    required int variant, // 0 = Find r given CSA & l, 1 = Find l given CSA & r
    required bool csaIsMultipleOfPi,
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
    String typoNote = '',
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final double csaInput = _parsePos(
      p1Raw,
      csaIsMultipleOfPi ? 'CSA Coefficient k (in kπ)' : 'Curved Surface Area ($u²)',
    );
    final double knownDim = _parsePos(
      p2Raw,
      variant == 0 ? 'Slant Height l ($u)' : 'Base Radius r ($u)',
    );

    final double pi = _piVal(piMode == 2 ? 0 : piMode);
    final String piTex = _piTex(piMode == 2 ? 0 : piMode);
    final double actualCSA = csaIsMultipleOfPi ? (csaInput * pi) : csaInput;

    late double r;
    late double l;
    if (variant == 0) {
      l = knownDim;
      r = csaIsMultipleOfPi ? (csaInput / l) : (csaInput / (pi * l));
    } else {
      r = knownDim;
      l = csaIsMultipleOfPi ? (csaInput / r) : (csaInput / (pi * r));
    }

    final bool validCone = l > r + 1e-6;
    final double h = validCone ? math.sqrt(l * l - r * r) : 0.0;
    final double beta = validCone
        ? 2.0 * _radToDeg(math.asin((r / l).clamp(0.0, 1.0)))
        : 0.0;
    final double sectorTheta = validCone ? ((r / l) * 360.0) : 180.0;

    final String csaLabelTex =
    csaIsMultipleOfPi ? '${fmt(csaInput)}\\pi' : fmt(csaInput);

    final List<SectorConeStep> steps = [
      SectorConeStep(
        stepNumber: 1,
        ruleUsed: variant == 0
            ? 'Make r the Subject of CSA = πrl → r = CSA ÷ (πl)'
            : 'Make l the Subject of CSA = πrl → l = CSA ÷ (πr)',
        title: variant == 0
            ? 'Step 1: Substitute \$\\text{CSA} = $csaLabelTex\$ and \$l = ${fmt(l)}$uTex\$ → \$r = ${fmt(r)}$uTex\$!'
            : 'Step 1: Substitute \$\\text{CSA} = $csaLabelTex\$ and \$r = ${fmt(r)}$uTex\$ → \$l = ${fmt(l)}$uTex\$!',
        description: csaIsMultipleOfPi
            ? '• Notice **\$\\pi\$** cancels cleanly from both sides of **\$\\pi r l = ${fmt(csaInput)}\\pi\$**:\n'
            '• **\$${variant == 0 ? "r" : "l"} = \\frac{${fmt(csaInput)}\\pi}{\\pi \\times ${fmt(knownDim)}} = \\frac{${fmt(csaInput)}}{${fmt(knownDim)}} = \\mathbf{${fmt(variant == 0 ? r : l)}$uTex}\$**!'
            : '• Divide **\$\\text{CSA} = ${fmt(csaInput)}\$** by **\$\\pi \\times ${fmt(knownDim)}\$** (using **\$\\pi = $piTex\$**):\n'
            '• **\$${variant == 0 ? "r" : "l"} = \\frac{${fmt(csaInput)}}{$piTex \\times ${fmt(knownDim)}} = \\mathbf{${fmt(variant == 0 ? r : l)}$uTex}\$**!',
        mathLinesLaTeX: [
          if (csaIsMultipleOfPi)
            '${variant == 0 ? "r" : "l"} = \\frac{${fmt(csaInput)}\\pi}{\\pi \\times ${fmt(knownDim)}} = \\mathbf{${fmt(variant == 0 ? r : l)}$uTex}'
          else
            '${variant == 0 ? "r" : "l"} = \\frac{${fmt(csaInput)}}{$piTex \\times ${fmt(knownDim)}} = \\mathbf{${fmt(variant == 0 ? r : l)}$uTex}',
        ],
        isRuleRecall: true,
      ),
      if (validCone) ...[
        SectorConeStep(
          stepNumber: 2,
          ruleUsed: 'Pythagoras Theorem for Perpendicular Height: h = √(l² − r²)',
          title: 'Step 2: Calculate Perpendicular Height \$h = \\sqrt{${fmt(l)}^2 - ${fmt(r)}^2} = ${fmt(h)}$uTex\$!',
          description:
          '• **\$h = \\sqrt{${fmt(l)}^2 - ${fmt(r)}^2} = \\sqrt{${fmt(l * l)} - ${fmt(r * r)}} = \\sqrt{${fmt(l * l - r * r)}} = \\mathbf{${fmt(h)}$uTex}\$**.',
          mathLinesLaTeX: [
            'h = \\sqrt{${fmt(l)}^2 - ${fmt(r)}^2} = \\mathbf{${fmt(h)}$uTex}',
          ],
        ),
        SectorConeStep(
          stepNumber: 3,
          ruleUsed: 'Vertical (Apex) Angle β = 2 sin⁻¹(r / l)',
          title: 'Step 3: Find Vertical Angle \$\\beta = 2\\sin^{-1}\\left(\\frac{${fmt(r)}}{${fmt(l)}}\\right) = ${fmt(beta, maxDec: 1)}^\\circ \\approx ${beta.round()}^\\circ\$!',
          description:
          '• **\$\\beta = 2\\sin^{-1}\\left(\\frac{${fmt(r)}}{${fmt(l)}}\\right) = 2(${fmt(beta / 2.0, maxDec: 2)}^\\circ) = \\mathbf{${fmt(beta, maxDec: 1)}^\\circ}\$** (nearest whole degree: **\$${beta.round()}^\\circ\$**) ✓!',
          mathLinesLaTeX: [
            '\\beta = 2\\sin^{-1}\\left(\\frac{${fmt(r)}}{${fmt(l)}}\\right) = \\mathbf{${fmt(beta, maxDec: 1)}^\\circ} \\approx \\mathbf{${beta.round()}^\\circ}',
          ],
        ),
      ] else
        SectorConeStep(
          stepNumber: 2,
          ruleUsed: 'Geometric Reality Check (l vs. r)',
          title: 'Step 2: Note That \$l = ${fmt(l)}$uTex < r = ${fmt(r)}$uTex\$ — Perpendicular Height Is Unreal!',
          description:
          '• In a real right circular cone, slant height **\$l\$** is the hypotenuse and must exceed **\$r\$**; here **\$l^2 - r^2 < 0\$**, so **\$l = ${fmt(l)}$uTex\$** is the exact algebraic solution.',
          mathLinesLaTeX: [
            'l = \\mathbf{${fmt(l)}$uTex} \\quad (< r = ${fmt(r)}$uTex)',
          ],
        ),
    ];

    final String autoGuardNote = (!validCone && typoNote.isEmpty)
        ? 'Geometric Note: Solving πrl = $csaLabelTex gives l = ${fmt(l)} $u, which is shorter than r = ${fmt(r)} $u, so a real perpendicular height h does not exist for these numbers.'
        : typoNote;

    final String hTex =
        '\\textbf{Reverse Cone CSA: } \\text{CSA} = $csaLabelTex$u2Tex, \\; ${variant == 0 ? "l = ${fmt(l)}$uTex" : "r = ${fmt(r)}$uTex"}';
    return SectorConeResult(
      coneMode: 3,
      ruleRecallTitle: 'Reverse CSA Formula: πrl = CSA (Cancel π First When Both Sides Have π!)',
      ruleRecallBody:
      'When CSA is given in terms of **\$\\pi\$** (like **\$50\\pi\$**), cancel **\$\\pi\$** immediately instead of multiplying by **\$\\frac{22}{7}\$**!',
      typoNotice: autoGuardNote,
      finalAnswersLaTeX: {
        if (variant == 0)
          'Base Radius (r)': '\\mathbf{${fmt(r)}$uTex}'
        else
          'Slant Height (l)': '\\mathbf{${fmt(l)}$uTex}',
        if (validCone) 'Perpendicular Height (h)': '\\mathbf{${fmt(h)}$uTex}',
        if (validCone)
          'Vertical Angle (β)':
          '\\mathbf{${fmt(beta, maxDec: 1)}^\\circ} \\; (${beta.round()}^\\circ)',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        if (validCone)
          'r = ${fmt(r)}$uTex, \\quad l = ${fmt(l)}$uTex, \\quad h = ${fmt(h)}$uTex, \\quad \\beta = \\mathbf{${fmt(beta, maxDec: 1)}^\\circ}'
        else
          'l = \\mathbf{${fmt(l)}$uTex}',
      ]),
      steps: steps,
      canvasData: SectorConeCanvasData(
        totalSteps: steps.length,
        visualKind: SectorConeVisualKind.coneDimensions,
        sectorRadiusL: math.max(l, r * 1.15),
        sectorAngleDeg: sectorTheta.clamp(20.0, 340.0),
        baseRadiusR: r,
        heightH: h,
        verticalAngleDeg: beta,
        csaVal: actualCSA,
        tsaVal: actualCSA + pi * r * r,
        unit: u,
        isValidCone: validCone,
        slantHighlightSteps: const [1],
        heightHighlightSteps: const [2],
        angleHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX: validCone
            ? 'r = ${fmt(r)}$uTex \\; | \\; l = ${fmt(l)}$uTex \\; | \\; h = ${fmt(h)}$uTex \\; | \\; \\beta = ${fmt(beta, maxDec: 1)}^\\circ'
            : 'l = \\mathbf{${fmt(l)}$uTex}',
        card1Title: variant == 0 ? 'Solved Radius r' : 'Solved Slant l',
        card1LaTeX:
        variant == 0 ? '\\mathbf{${fmt(r)}$uTex}' : '\\mathbf{${fmt(l)}$uTex}',
        card2Title: 'Height h',
        card2LaTeX: validCone ? '\\mathbf{${fmt(h)}$uTex}' : '\\text{N/A}',
        card3Title: 'Vertical Angle β',
        card3LaTeX: validCone ? '\\mathbf{${fmt(beta, maxDec: 1)}^\\circ}' : '\\text{N/A}',
        bottomSummaryLaTeX: validCone
            ? 'r = ${fmt(r)}$uTex, \\quad h = ${fmt(h)}$uTex, \\quad \\beta = \\mathbf{${fmt(beta, maxDec: 1)}^\\circ}'
            : 'l = \\mathbf{${fmt(l)}$uTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: CONICAL LIGHT BEAM & DIVERGENT ANGLE SOLVER (Ex. 17.5 #6)
  // ===========================================================================
  static SectorConeResult _solveLightBeamCone({
    required bool useDiameter,
    required String u,
    required String p1Raw,
    required String p2Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final double rawDim = _parsePos(
      p1Raw,
      useDiameter ? 'Light Circle Diameter d ($u)' : 'Light Circle Radius r ($u)',
    );
    final double h = _parsePos(p2Raw, 'Distance from Source to Wall h ($u)');
    final double r = useDiameter ? rawDim / 2.0 : rawDim;

    final double l = math.sqrt(h * h + r * r);
    final double halfAngle = _radToDeg(math.atan(r / h));
    final double divergentAngle = 2.0 * halfAngle;

    final List<SectorConeStep> steps = [
      SectorConeStep(
        stepNumber: 1,
        ruleUsed: 'Model the Light Beam as a Right Circular Cone',
        title: 'Step 1: Find Slant Length of Beam via Pythagoras → \$l = \\sqrt{${fmt(h)}^2 + ${fmt(r)}^2} = ${fmt(l)}$uTex\$!',
        description:
        '${useDiameter ? '• Halve the circular light patch diameter: **\$r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.\n' : ''}'
            '• The perpendicular distance **\$h = ${fmt(h)}$uTex\$** and patch radius **\$r = ${fmt(r)}$uTex\$** form a right-angled triangle with the outer light ray **\$l\$**:\n'
            '• **\$l = \\sqrt{${fmt(h)}^2 + ${fmt(r)}^2} = \\sqrt{${fmt(h * h)} + ${fmt(r * r)}} = \\sqrt{${fmt(h * h + r * r)}} = \\mathbf{${fmt(l)}$uTex}\$**!',
        mathLinesLaTeX: [
          if (useDiameter) 'r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}',
          'l = \\sqrt{${fmt(h)}^2 + ${fmt(r)}^2} = \\sqrt{${fmt(h * h + r * r)}} = \\mathbf{${fmt(l)}$uTex}',
        ],
        isRuleRecall: true,
      ),
      SectorConeStep(
        stepNumber: 2,
        ruleUsed: 'Divergent Angle β = 2 tan⁻¹(r / h)',
        title: 'Step 2: Find Semi-Angle \$\\phi = \\tan^{-1}\\left(\\frac{${fmt(r)}}{${fmt(h)}}\\right) = ${fmt(halfAngle, maxDec: 2)}^\\circ\$ → Total Divergent Angle \$\\beta = ${fmt(divergentAngle, maxDec: 1)}^\\circ\$!',
        description:
        '• In the right-angled half-cone: **\$\\tan\\phi = \\frac{\\text{Opposite}}{\\text{Adjacent}} = \\frac{r}{h} = \\frac{${fmt(r)}}{${fmt(h)}} = ${fmt(r / h, maxDec: 4)}\$**.\n'
            '• **\$\\phi = \\tan^{-1}(${fmt(r / h, maxDec: 4)}) = ${fmt(halfAngle, maxDec: 2)}^\\circ\$**.\n'
            '• Double for the full divergent beam angle from the source: **\$\\beta = 2 \\times ${fmt(halfAngle, maxDec: 2)}^\\circ = \\mathbf{${fmt(divergentAngle, maxDec: 1)}^\\circ}\$** (nearest degree: **\$${divergentAngle.round()}^\\circ\$**) ✓!',
        mathLinesLaTeX: [
          '\\phi = \\tan^{-1}\\left(\\frac{${fmt(r)}}{${fmt(h)}}\\right) = ${fmt(halfAngle, maxDec: 2)}^\\circ',
          '\\beta = 2\\phi = \\mathbf{${fmt(divergentAngle, maxDec: 1)}^\\circ} \\approx \\mathbf{${divergentAngle.round()}^\\circ}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Conical Light Beam: } r = ${fmt(r)}$uTex, \\; \\text{Distance } h = ${fmt(h)}$uTex';
    return SectorConeResult(
      coneMode: 4,
      ruleRecallTitle: 'Conical Beam Geometry: Slant Ray l = √(h² + r²) & Divergent Angle β = 2 tan⁻¹(r / h)',
      ruleRecallBody:
      'A spotlight or halogen beam forms a **cone** whose apex is the light source and whose base is the circular patch on the wall!',
      finalAnswersLaTeX: {
        'Slant Beam Length (l)': '\\mathbf{${fmt(l)}$uTex}',
        'Semi-Divergent Angle (φ)': '${fmt(halfAngle, maxDec: 2)}^\\circ',
        'Total Divergent Angle (β)':
        '\\mathbf{${fmt(divergentAngle, maxDec: 1)}^\\circ} \\; (${divergentAngle.round()}^\\circ)',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'l = \\mathbf{${fmt(l)}$uTex}, \\qquad \\text{Divergent Angle } \\beta = \\mathbf{${fmt(divergentAngle, maxDec: 1)}^\\circ}',
      ]),
      steps: steps,
      canvasData: SectorConeCanvasData(
        totalSteps: steps.length,
        visualKind: SectorConeVisualKind.lightBeamCone,
        sectorRadiusL: l,
        sectorAngleDeg: (r / l) * 360.0,
        baseRadiusR: r,
        heightH: h,
        verticalAngleDeg: divergentAngle,
        unit: u,
        slantHighlightSteps: const [1],
        angleHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'l = \\mathbf{${fmt(l)}$uTex} \\quad | \\quad \\text{Divergent Angle } \\beta = \\mathbf{${fmt(divergentAngle, maxDec: 1)}^\\circ}',
        card1Title: 'Wall Patch r',
        card1LaTeX: '${fmt(r)}$uTex',
        card2Title: 'Slant Length l',
        card2LaTeX: '\\mathbf{${fmt(l)}$uTex}',
        card3Title: 'Divergent Angle',
        card3LaTeX: '\\mathbf{${fmt(divergentAngle, maxDec: 1)}^\\circ}',
        bottomSummaryLaTeX:
        '\\text{Slant Length } l = \\mathbf{${fmt(l)}$uTex}, \\quad \\text{Divergent Angle } \\beta = \\mathbf{${fmt(divergentAngle, maxDec: 1)}^\\circ}',
      ),
    );
  }
}