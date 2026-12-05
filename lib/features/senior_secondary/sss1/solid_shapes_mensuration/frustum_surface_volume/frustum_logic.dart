import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'frustum_models.dart';

class FrustumLogic {
  static const List<String> units = ['cm', 'm', 'mm'];

  // ===========================================================================
  // CURATED SS1 & WAEC FRUSTUM PRESETS (Zero textbook page numbers!)
  // ===========================================================================
  static const List<FrustumPreset> examPresets = [
    // Mode 0: Conical Frustum Volume
    FrustumPreset(
      chipLabel: "Bucket Volume: Top d = 14 cm, Bot d = 10 cm, Depth = 9 cm → 327π cm³",
      frustumMode: 0,
      useDiameter: true,
      piMode: 0,
      unit: 'cm',
      p1: "14",
      p2: "10",
      p3: "9",
    ),
    FrustumPreset(
      chipLabel: "Frustum Volume: r₁ = 4 cm, r₂ = 7 cm, h = 5 cm → 487.67 cm³",
      frustumMode: 0,
      piMode: 0,
      unit: 'cm',
      p1: "4",
      p2: "7",
      p3: "5",
    ),
    FrustumPreset(
      chipLabel: "Frustum Volume (Exact π): r₁ = 16 cm, r₂ = 8 cm, h = 4 cm → 597.33π cm³",
      frustumMode: 0,
      piMode: 2,
      unit: 'cm',
      p1: "16",
      p2: "8",
      p3: "4",
    ),

    // Mode 1: Conical Frustum Surface Area
    FrustumPreset(
      chipLabel: "Lampshade SA (Open): Top d = 18 cm, Bot d = 30 cm, h = 4 cm → 544.18 cm²",
      frustumMode: 1,
      variant: 0,
      closureCase: 0,
      useDiameter: true,
      piMode: 0,
      unit: 'cm',
      p1: "18",
      p2: "30",
      p3: "4",
    ),
    FrustumPreset(
      chipLabel: "Lampshade Cloth: Top r = 5 cm, Bot r = 10 cm, h = 12 cm → 612.86 cm²",
      frustumMode: 1,
      variant: 0,
      closureCase: 0,
      piMode: 0,
      unit: 'cm',
      p1: "5",
      p2: "10",
      p3: "12",
    ),
    FrustumPreset(
      chipLabel: "Closed Frustum TSA: Top r = 16 cm, Bot r = 8 cm, h = 16 cm → 2,355 cm²",
      frustumMode: 1,
      variant: 0,
      closureCase: 2,
      piMode: 0,
      unit: 'cm',
      p1: "16",
      p2: "8",
      p3: "16",
    ),
    FrustumPreset(
      chipLabel: "WAEC Cut-Cone Frustum: Large(R=12, L=24), Top(r=6, l=12) → 216π cm²",
      frustumMode: 1,
      variant: 2,
      closureCase: 0,
      piMode: 2,
      unit: 'cm',
      p1: "12",
      p2: "24",
      p3: "6",
      p4: "12",
    ),
    FrustumPreset(
      chipLabel: "Frustum from Slant l_f: r₁ = 20 cm, r₂ = 30 cm, l_f = 40 cm → h = 38.73 cm",
      frustumMode: 1,
      variant: 1,
      closureCase: 0,
      piMode: 0,
      unit: 'cm',
      p1: "20",
      p2: "30",
      p3: "40",
    ),

    // Mode 2: Bucket-to-Cylinder Liquid Transfer
    FrustumPreset(
      chipLabel: "WAEC Water Transfer: Bucket(r=18, 28, h=30) → Cyl(r=20) → h = 40.3 cm",
      frustumMode: 2,
      piMode: 0,
      unit: 'cm',
      p1: "18",
      p2: "28",
      p3: "30",
      p4: "20",
    ),

    // Mode 3: Square-Based Pyramidal Frustum
    FrustumPreset(
      chipLabel: "Square Pyramid Frustum: Top a = 4 cm, Bot b = 10 cm, h = 4 cm",
      frustumMode: 3,
      variant: 0,
      unit: 'cm',
      p1: "4",
      p2: "10",
      p3: "4",
    ),
  ];

  static String fmt(double v, {int maxDec = 2}) {
    if (v.abs() < 1e-9) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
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
    final RegExp symReg = RegExp(r'(°|→|≈|½|⅓|−|×|÷|=|≠|≤|≥|²|³|√|π)');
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
          case '≈':
            out.write(' \\approx ');
            break;
          case '½':
            out.write('\\frac{1}{2}');
            break;
          case '⅓':
            out.write('\\frac{1}{3}');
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
          case '³':
            out.write('^{3}');
            break;
          case '√':
            out.write('\\sqrt{}');
            break;
          case 'π':
            out.write('\\pi');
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
      List<FrustumStep> steps,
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

  static double _toLitres(double vol, String u) {
    if (u == 'm') return vol * 1000.0;
    if (u == 'mm') return vol / 1000000.0;
    return vol / 1000.0;
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static FrustumResult solve({
    required int frustumMode,
    int variant = 0,
    int closureCase = 0,
    bool useDiameter = false,
    int piMode = 0,
    String unit = 'cm',
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    String typoNote = '',
  }) {
    try {
      switch (frustumMode) {
        case 0:
          return _solveConicalFrustumVolume(
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            topRaw: p1Raw,
            botRaw: p2Raw,
            heightRaw: p3Raw,
          );
        case 1:
          return _solveConicalFrustumSurfaceArea(
            variant: variant.clamp(0, 2),
            closureCase: closureCase.clamp(0, 2),
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
          );
        case 2:
          return _solveBucketToCylinderTransfer(
            useDiameter: useDiameter,
            u: unit,
            r1Raw: p1Raw,
            r2Raw: p2Raw,
            depthRaw: p3Raw,
            cylRRaw: p4Raw,
          );
        case 3:
          return _solvePyramidalFrustum(
            variant: variant.clamp(0, 1),
            u: unit,
            topSideRaw: p1Raw,
            botSideRaw: p2Raw,
            heightOrSlantRaw: p3Raw,
          );
        default:
          return FrustumResult.error(
            frustumMode: frustumMode,
            message: 'Unknown Frustum mode.',
          );
      }
    } catch (e) {
      return FrustumResult.error(
        frustumMode: frustumMode,
        message: e is FormatException
            ? e.message
            : 'Please check your frustum dimensions and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: CONICAL FRUSTUM VOLUME (Similar Triangles + Direct Formula — Ex. 15)
  // ===========================================================================
  static FrustumResult _solveConicalFrustumVolume({
    required bool useDiameter,
    required int piMode,
    required String u,
    required String topRaw,
    required String botRaw,
    required String heightRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u3Tex = '\\text{ $u}^3';
    final double rawTop = _parsePos(
      topRaw,
      useDiameter ? 'Top Diameter d₁ ($u)' : 'Top Radius r₁ ($u)',
    );
    final double rawBot = _parsePos(
      botRaw,
      useDiameter ? 'Bottom Diameter d₂ ($u)' : 'Bottom Radius r₂ ($u)',
    );
    final double h = _parsePos(heightRaw, 'Vertical Height / Depth h ($u)');

    final double rTop = useDiameter ? rawTop / 2.0 : rawTop;
    final double rBot = useDiameter ? rawBot / 2.0 : rawBot;
    if ((rTop - rBot).abs() < 1e-6) {
      throw const FormatException(
        'Top and bottom radii are equal — that is a cylinder, not a frustum!',
      );
    }

    final double bigR = math.max(rTop, rBot);
    final double smallR = math.min(rTop, rBot);
    final double diffR = bigR - smallR;

    // 1. Similar triangles: x / smallR = (x + h) / bigR  =>  x = (smallR * h) / (bigR - smallR)
    final double apexX = (smallR * h) / diffR;
    final double fullH = apexX + h;

    // 2. Volume = 1/3 pi R^2 H - 1/3 pi r^2 x
    final double pi = _piVal(piMode);
    final double largeConeCoeff = (1.0 / 3.0) * bigR * bigR * fullH;
    final double smallConeCoeff = (1.0 / 3.0) * smallR * smallR * apexX;
    final double frustumCoeff = largeConeCoeff - smallConeCoeff;
    final double frustumVol = frustumCoeff * pi;
    final double litres = _toLitres(frustumVol, u);

    final String volDisp = _fmtPiQty(frustumCoeff, piMode);
    final String exactPiDisp = '${fmt(frustumCoeff)}\\pi$u3Tex';

    final List<FrustumStep> steps = [
      FrustumStep(
        stepNumber: 1,
        ruleUsed: 'Extend Frustum to Full Cone & Apply Similar Triangles',
        title: '${useDiameter ? "Halve Diameters → R = ${fmt(bigR)}, r = ${fmt(smallR)}; " : ""}Solve Similar Triangles \$\\frac{x}{${fmt(smallR)}} = \\frac{x + ${fmt(h)}}{${fmt(bigR)}}\$ → Removed Cone Height \$x = ${fmt(apexX)}$uTex\$!',
        description:
        '${useDiameter ? '• **Convert Diameters to Radii:** **\$R = \\frac{${fmt(2 * bigR)}}{2} = \\mathbf{${fmt(bigR)}$uTex}\$**, **\$r = \\frac{${fmt(2 * smallR)}}{2} = \\mathbf{${fmt(smallR)}$uTex}\$**.\n' : ''}'
            '• Extend the frustum sides to the ghost vertex (apex) at height **\$x\$** beyond the smaller circular end:\n'
            '  – **\$\\frac{x}{${fmt(smallR)}} = \\frac{x + ${fmt(h)}}{${fmt(bigR)}} \\implies ${fmt(bigR)}x = ${fmt(smallR)}(x + ${fmt(h)}) = ${fmt(smallR)}x + ${fmt(smallR * h)}\$**.\n'
            '  – **\$${fmt(diffR)}x = ${fmt(smallR * h)} \\implies x = \\frac{${fmt(smallR * h)}}{${fmt(diffR)}} = \\mathbf{${fmt(apexX)}$uTex}\$**.\n'
            '• **Full Original Cone Height:** **\$H = x + h = ${fmt(apexX)} + ${fmt(h)} = \\mathbf{${fmt(fullH)}$uTex}\$**!',
        mathLinesLaTeX: [
          '\\frac{x}{${fmt(smallR)}} = \\frac{x + ${fmt(h)}}{${fmt(bigR)}} \\implies x = \\mathbf{${fmt(apexX)}$uTex}, \\qquad H = ${fmt(apexX)} + ${fmt(h)} = \\mathbf{${fmt(fullH)}$uTex}',
        ],
        isRuleRecall: true,
      ),
      FrustumStep(
        stepNumber: 2,
        ruleUsed: 'Volume of Frustum = Volume(Large Cone) − Volume(Removed Small Cone)',
        title: 'Step 2: Subtract Cones → \$V = \\frac{1}{3}\\pi(${fmt(bigR)})^2(${fmt(fullH)}) - \\frac{1}{3}\\pi(${fmt(smallR)})^2(${fmt(apexX)}) = $volDisp$u3Tex\$!',
        description:
        '• **Large Cone:** **\$\\frac{1}{3}\\pi(${fmt(bigR)})^2(${fmt(fullH)}) = ${_fmtPiQty(largeConeCoeff, piMode)}$u3Tex\$**.\n'
            '• **Removed Small Cone:** **\$\\frac{1}{3}\\pi(${fmt(smallR)})^2(${fmt(apexX)}) = ${_fmtPiQty(smallConeCoeff, piMode)}$u3Tex\$**.\n'
            '• **Frustum Volume:** **\$V = ${_fmtPiQty(largeConeCoeff, piMode)} - ${_fmtPiQty(smallConeCoeff, piMode)} = \\mathbf{$volDisp$u3Tex}\$**.',
        mathLinesLaTeX: [
          'V = \\frac{1}{3}\\pi(${fmt(bigR)}^2 \\times ${fmt(fullH)} - ${fmt(smallR)}^2 \\times ${fmt(apexX)}) = \\mathbf{$volDisp$u3Tex}',
        ],
      ),
      FrustumStep(
        stepNumber: 3,
        ruleUsed: 'Direct Formula Cross-Check: V = ⅓ πh(R² + Rr + r²)',
        title: 'Step 3: Verify via Direct Formula \$V = \\frac{1}{3}\\pi(${fmt(h)})(${fmt(bigR)}^2 + ${fmt(bigR)}(${fmt(smallR)}) + ${fmt(smallR)}^2) = $volDisp$u3Tex\$ ✓!',
        description:
        '• **\$R^2 + Rr + r^2 = ${fmt(bigR * bigR)} + ${fmt(bigR * smallR)} + ${fmt(smallR * smallR)} = ${fmt(bigR * bigR + bigR * smallR + smallR * smallR)}\$**.\n'
            '• **\$V = \\frac{1}{3} \\times ${_piTex(piMode)} \\times ${fmt(h)} \\times ${fmt(bigR * bigR + bigR * smallR + smallR * smallR)} = \\mathbf{$volDisp$u3Tex}\$** (Capacity **\$= ${fmt(litres, maxDec: 3)}\\text{ L}\$**) ✓!',
        mathLinesLaTeX: [
          'V = \\frac{1}{3}\\pi h(R^2 + Rr + r^2) = \\mathbf{$volDisp$u3Tex}',
        ],
      ),
    ];

    final double lf = math.sqrt(h * h + diffR * diffR);
    final String hTex =
        '\\textbf{Conical Frustum Volume: } R = ${fmt(bigR)}$uTex, \\; r = ${fmt(smallR)}$uTex, \\; h = ${fmt(h)}$uTex';
    return FrustumResult(
      frustumMode: 0,
      ruleRecallTitle: 'Conical Frustum Volume: Similar Triangles + V = ⅓ πh(R² + Rr + r²)',
      ruleRecallBody:
      'Extending a frustum to its apex creates two similar right triangles (**\$\\frac{x}{r} = \\frac{x + h}{R}\$**). Subtracting the removed top cone gives **\$V = \\frac{1}{3}\\pi R^2 H - \\frac{1}{3}\\pi r^2 x = \\frac{1}{3}\\pi h(R^2 + Rr + r^2)\$**!',
      finalAnswersLaTeX: {
        'Removed Apex Height (x)': '${fmt(apexX)}$uTex',
        'Exact π Volume': exactPiDisp,
        'Frustum Volume': '\\mathbf{$volDisp$u3Tex}',
        'Capacity (Litres)': '${fmt(litres, maxDec: 3)}\\text{ L}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; V_{\\text{frustum}} = \\mathbf{$volDisp$u3Tex}',
      ]),
      steps: steps,
      canvasData: FrustumCanvasData(
        totalSteps: steps.length,
        visualKind: FrustumVisualKind.conicalVolume,
        unit: u,
        topDim: rTop,
        bottomDim: rBot,
        heightH: h,
        apexHeightX: apexX,
        slantHeightLf: lf,
        primaryValue: frustumVol,
        apexHighlightSteps: const [1],
        bodyHighlightSteps: const [2, 3],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'x = ${fmt(apexX)}$uTex \\quad | \\quad V = \\mathbf{$volDisp$u3Tex}',
        card1Title: 'Apex Height x',
        card1LaTeX: '${fmt(apexX)}$uTex',
        card2Title: 'Full Height H',
        card2LaTeX: '${fmt(fullH)}$uTex',
        card3Title: 'Volume V',
        card3LaTeX: '\\mathbf{$volDisp$u3Tex}',
        bottomSummaryLaTeX:
        'V_{\\text{frustum}} = \\mathbf{$volDisp$u3Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: CONICAL FRUSTUM SURFACE AREA (Lampshade, Bucket & Closed — Ex. 16)
  // ===========================================================================
  static FrustumResult _solveConicalFrustumSurfaceArea({
    required int variant, // 0 = Vertical Height h Given, 1 = Frustum Slant l_f Given, 2 = Full Cone & Top Cone Given
    required int closureCase, // 0 = Open Both Ends, 1 = Bottom Closed (Bucket), 2 = Both Ends Closed
    required bool useDiameter,
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';

    late double rTop;
    late double rBot;
    late double bigR;
    late double smallR;
    late double h;
    late double lf;
    late double apexX;

    final List<FrustumStep> steps = [];

    if (variant == 2) {
      // Ex. 18.3 #3 WAEC: Original large cone (R, L_full) & removed top cone (r, l_top)
      final double rawBig = _parsePos(
        p1Raw,
        useDiameter ? 'Large Cone Diameter D ($u)' : 'Large Cone Radius R ($u)',
      );
      final double lFull = _parsePos(p2Raw, 'Full Cone Slant Height L ($u)');
      final double rawSmall = _parsePos(
        p3Raw,
        useDiameter ? 'Top Cone Diameter d ($u)' : 'Top Cone Radius r ($u)',
      );
      final double lTop = _parsePos(p4Raw, 'Removed Top Cone Slant Height l ($u)');

      bigR = useDiameter ? rawBig / 2.0 : rawBig;
      smallR = useDiameter ? rawSmall / 2.0 : rawSmall;
      if (smallR >= bigR || lTop >= lFull) {
        throw const FormatException(
          'Removed top cone must be strictly smaller than the full original cone.',
        );
      }
      rTop = smallR;
      rBot = bigR;
      lf = lFull - lTop;
      final double diffR = bigR - smallR;
      if (lf <= diffR) {
        throw const FormatException('Slant height of frustum must exceed (R − r).');
      }
      h = math.sqrt(lf * lf - diffR * diffR);
      apexX = (smallR * h) / diffR;

      steps.add(FrustumStep(
        stepNumber: 1,
        ruleUsed: 'Find Frustum Slant Height l_f = L − l_top',
        title: 'Step 1: Subtract Removed Top Slant Height → \$l_f = ${fmt(lFull)} - ${fmt(lTop)} = ${fmt(lf)}$uTex\$!',
        description:
        '• **Frustum Slant Height:** **\$l_f = L - l_{\\text{top}} = ${fmt(lFull)} - ${fmt(lTop)} = \\mathbf{${fmt(lf)}$uTex}\$** (and **\$\\text{CSA} = \\pi R L - \\pi r l_{\\text{top}} = \\pi(R + r)l_f\$**).',
        mathLinesLaTeX: ['l_f = ${fmt(lFull)} - ${fmt(lTop)} = \\mathbf{${fmt(lf)}$uTex}'],
        isRuleRecall: true,
      ));
    } else {
      final double rawTop = _parsePos(
        p1Raw,
        useDiameter ? 'Top Diameter d₁ ($u)' : 'Top Radius r₁ ($u)',
      );
      final double rawBot = _parsePos(
        p2Raw,
        useDiameter ? 'Bottom Diameter d₂ ($u)' : 'Bottom Radius r₂ ($u)',
      );
      rTop = useDiameter ? rawTop / 2.0 : rawTop;
      rBot = useDiameter ? rawBot / 2.0 : rawBot;
      if ((rTop - rBot).abs() < 1e-6) {
        throw const FormatException('Top and bottom radii must be different for a frustum.');
      }
      bigR = math.max(rTop, rBot);
      smallR = math.min(rTop, rBot);
      final double diffR = bigR - smallR;

      if (variant == 0) {
        h = _parsePos(p3Raw, 'Vertical Height h ($u)');
        lf = math.sqrt(h * h + diffR * diffR);
        apexX = (smallR * h) / diffR;

        steps.add(FrustumStep(
          stepNumber: 1,
          ruleUsed: 'Find Frustum Slant Height via Pythagoras: l_f = √[h² + (R − r)²]',
          title: 'Step 1: Compute Radial Step \$R - r = ${fmt(bigR)} - ${fmt(smallR)} = ${fmt(diffR)}$uTex\$ → Slant Height \$l_f = \\sqrt{${fmt(h)}^2 + ${fmt(diffR)}^2} = ${fmt(lf)}$uTex\$!',
          description:
          '${useDiameter ? '• Convert diameters to radii: **\$R = ${fmt(bigR)}$uTex\$**, **\$r = ${fmt(smallR)}$uTex\$**.\n' : ''}'
              '• Drop a vertical from the smaller rim to the larger rim: the horizontal step is **\$R - r = \\mathbf{${fmt(diffR)}$uTex}\$** and vertical height is **\$h = ${fmt(h)}$uTex\$**.\n'
              '• **Slant Height:** **\$l_f = \\sqrt{${fmt(h)}^2 + ${fmt(diffR)}^2} = \\sqrt{${fmt(h * h)} + ${fmt(diffR * diffR)}} = \\sqrt{${fmt(h * h + diffR * diffR)}} = \\mathbf{${fmt(lf)}$uTex}\$**!',
          mathLinesLaTeX: [
            'l_f = \\sqrt{${fmt(h)}^2 + (${fmt(bigR)} - ${fmt(smallR)})^2} = \\sqrt{${fmt(h * h + diffR * diffR)}} = \\mathbf{${fmt(lf)}$uTex}',
          ],
          isRuleRecall: true,
        ));
      } else {
        lf = _parsePos(p3Raw, 'Frustum Slant Height l_f ($u)');
        if (lf <= diffR + 1e-6) {
          throw FormatException(
            'Frustum slant height l_f (${fmt(lf)} $u) must strictly exceed (R − r) (${fmt(diffR)} $u)!',
          );
        }
        h = math.sqrt(lf * lf - diffR * diffR);
        apexX = (smallR * h) / diffR;

        steps.add(FrustumStep(
          stepNumber: 1,
          ruleUsed: 'Find Vertical Height via Pythagoras: h = √[l_f² − (R − r)²]',
          title: 'Step 1: Compute Vertical Height \$h = \\sqrt{${fmt(lf)}^2 - ${fmt(diffR)}^2} = ${fmt(h)}$uTex\$!',
          description:
          '• **\$h = \\sqrt{${fmt(lf)}^2 - (${fmt(bigR)} - ${fmt(smallR)})^2} = \\sqrt{${fmt(lf * lf - diffR * diffR)}} = \\mathbf{${fmt(h)}$uTex}\$**.',
          mathLinesLaTeX: [
            'h = \\sqrt{${fmt(lf)}^2 - ${fmt(diffR)}^2} = \\mathbf{${fmt(h)}$uTex}',
          ],
          isRuleRecall: true,
        ));
      }
    }

    final double pi = _piVal(piMode);
    final double csaCoeff = (bigR + smallR) * lf;
    final double csa = csaCoeff * pi;

    final double botCircleCoeff = rBot * rBot;
    final double topCircleCoeff = rTop * rTop;

    late double totalCoeff;
    late String closureTitle;
    if (closureCase == 0) {
      totalCoeff = csaCoeff;
      closureTitle = 'Curved SA (Open Lampshade)';
    } else if (closureCase == 1) {
      totalCoeff = csaCoeff + botCircleCoeff;
      closureTitle = 'Surface Area (Open-Top Bucket)';
    } else {
      totalCoeff = csaCoeff + botCircleCoeff + topCircleCoeff;
      closureTitle = 'Total SA (Both Ends Closed)';
    }
    final double totalSA = totalCoeff * pi;

    final String csaDisp = _fmtPiQty(csaCoeff, piMode);
    final String saDisp = _fmtPiQty(totalCoeff, piMode);

    steps.add(FrustumStep(
      stepNumber: 2,
      ruleUsed: 'Curved Surface Area of Conical Frustum = π(R + r)l_f',
      title: 'Step 2: Compute Curved Surface Area \$\\text{CSA} = ${_piTex(piMode)}(${fmt(bigR)} + ${fmt(smallR)})(${fmt(lf)}) = $csaDisp$u2Tex\$!',
      description:
      '• **\$R + r = ${fmt(bigR)} + ${fmt(smallR)} = ${fmt(bigR + smallR)}$uTex\$**.\n'
          '• **\$\\text{CSA} = \\pi(R + r)l_f = ${_piTex(piMode)} \\times ${fmt(bigR + smallR)} \\times ${fmt(lf)} = \\mathbf{$csaDisp$u2Tex}\$**.',
      mathLinesLaTeX: [
        '\\text{CSA} = ${_piTex(piMode)}(${fmt(bigR)} + ${fmt(smallR)})(${fmt(lf)}) = \\mathbf{$csaDisp$u2Tex}',
      ],
    ));

    if (closureCase > 0) {
      steps.add(FrustumStep(
        stepNumber: 3,
        ruleUsed: closureCase == 1
            ? 'Add Closed Circular Bottom (πr_bottom²)'
            : 'Add Both Circular Ends (πR² + πr²)',
        title: closureCase == 1
            ? 'Step 3: Add Bottom Circle (\$\\pi(${fmt(rBot)})^2 = ${_fmtPiQty(botCircleCoeff, piMode)}$u2Tex\$) → \$\\text{SA} = $saDisp$u2Tex\$!'
            : 'Step 3: Add Both Circular Ends (\$\\pi(${fmt(bigR)}^2 + ${fmt(smallR)}^2) = ${_fmtPiQty(botCircleCoeff + topCircleCoeff, piMode)}$u2Tex\$) → \$\\text{TSA} = $saDisp$u2Tex\$!',
        description: closureCase == 1
            ? '• **Bottom Base Area:** **\$${_fmtPiQty(botCircleCoeff, piMode)}$u2Tex\$**.\n'
            '• **Total Bucket Surface Area:** **\$$csaDisp + ${_fmtPiQty(botCircleCoeff, piMode)} = \\mathbf{$saDisp$u2Tex}\$** ✓!'
            : '• **Both Circular Ends:** **\$${_piTex(piMode)}(${fmt(bigR * bigR)} + ${fmt(smallR * smallR)}) = ${_fmtPiQty(botCircleCoeff + topCircleCoeff, piMode)}$u2Tex\$**.\n'
            '• **Total Surface Area:** **\$$csaDisp + ${_fmtPiQty(botCircleCoeff + topCircleCoeff, piMode)} = \\mathbf{$saDisp$u2Tex}\$** ✓!',
        mathLinesLaTeX: [
          '\\text{SA} = \\mathbf{$saDisp$u2Tex}',
        ],
      ));
    }

    final String hTex =
        '\\textbf{$closureTitle: } R = ${fmt(bigR)}$uTex, \\; r = ${fmt(smallR)}$uTex, \\; l_f = ${fmt(lf)}$uTex';
    return FrustumResult(
      frustumMode: 1,
      ruleRecallTitle: 'Conical Frustum Surface Area: CSA = π(R + r)l_f',
      ruleRecallBody:
      'First find the frustum\'s slant height **\$l_f = \\sqrt{h^2 + (R - r)^2}\$**, then **\$\\text{CSA} = \\pi(R + r)l_f\$** (plus **\$\\pi r^2\$** for any closed circular ends!).',
      finalAnswersLaTeX: {
        'Frustum Slant Height (l_f)': '\\mathbf{${fmt(lf)}$uTex}',
        'Curved SA (π(R+r)l_f)': '$csaDisp$u2Tex',
        closureTitle: '\\mathbf{$saDisp$u2Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'l_f = ${fmt(lf)}$uTex, \\qquad \\text{SA} = \\mathbf{$saDisp$u2Tex}',
      ]),
      steps: steps,
      canvasData: FrustumCanvasData(
        totalSteps: steps.length,
        visualKind: FrustumVisualKind.conicalSurface,
        unit: u,
        topDim: rTop,
        bottomDim: rBot,
        heightH: h,
        apexHeightX: apexX,
        slantHeightLf: lf,
        closureCase: closureCase,
        primaryValue: totalSA,
        secondaryValue: csa,
        slantHighlightSteps: const [1, 2],
        bodyHighlightSteps: const [2, 3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'l_f = ${fmt(lf)}$uTex \\quad | \\quad \\text{SA} = \\mathbf{$saDisp$u2Tex}',
        card1Title: 'Slant Height l_f',
        card1LaTeX: '\\mathbf{${fmt(lf)}$uTex}',
        card2Title: 'Curved SA',
        card2LaTeX: '$csaDisp$u2Tex',
        card3Title: 'Surface Area',
        card3LaTeX: '\\mathbf{$saDisp$u2Tex}',
        bottomSummaryLaTeX:
        '$closureTitle = \\mathbf{$saDisp$u2Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: BUCKET-TO-CYLINDER LIQUID TRANSFER SOLVER (Ex. 18.3 #5 WAEC)
  // ===========================================================================
  static FrustumResult _solveBucketToCylinderTransfer({
    required bool useDiameter,
    required String u,
    required String r1Raw,
    required String r2Raw,
    required String depthRaw,
    required String cylRRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final double raw1 = _parsePos(
      r1Raw,
      useDiameter ? 'Bucket Bottom Diameter ($u)' : 'Bucket Bottom Radius ($u)',
    );
    final double raw2 = _parsePos(
      r2Raw,
      useDiameter ? 'Bucket Top Diameter ($u)' : 'Bucket Top Radius ($u)',
    );
    final double hb = _parsePos(depthRaw, 'Bucket Vertical Depth h ($u)');
    final double rawRc = _parsePos(
      cylRRaw,
      useDiameter ? 'Cylinder Diameter ($u)' : 'Cylinder Radius r_c ($u)',
    );

    final double r1 = useDiameter ? raw1 / 2.0 : raw1;
    final double r2 = useDiameter ? raw2 / 2.0 : raw2;
    final double rc = useDiameter ? rawRc / 2.0 : rawRc;

    if ((r1 - r2).abs() < 1e-6) {
      throw const FormatException('Bucket top and bottom radii must differ for a frustum bucket.');
    }

    final double bigR = math.max(r1, r2);
    final double smallR = math.min(r1, r2);
    final double sumSq = bigR * bigR + bigR * smallR + smallR * smallR;
    final double bucketCoeff = (1.0 / 3.0) * hb * sumSq; // in units of π
    final double hWater = bucketCoeff / (rc * rc);
    final double apexX = (smallR * hb) / (bigR - smallR);

    final List<FrustumStep> steps = [
      FrustumStep(
        stepNumber: 1,
        ruleUsed: 'Bucket Volume = ⅓ πh(R² + Rr + r²)',
        title: 'Step 1: Express Frustum Bucket Volume in Terms of \$\\pi\$ → \$V_{\\text{bucket}} = \\frac{1}{3}\\pi(${fmt(hb)})(${fmt(bigR)}^2 + ${fmt(bigR)}(${fmt(smallR)}) + ${fmt(smallR)}^2) = ${fmt(bucketCoeff)}\\pi$uTex^3\$!',
        description:
        '• **\$R^2 + Rr + r^2 = ${fmt(bigR * bigR)} + ${fmt(bigR * smallR)} + ${fmt(smallR * smallR)} = ${fmt(sumSq)}\$**.\n'
            '• **\$V_{\\text{bucket}} = \\frac{1}{3}\\pi(${fmt(hb)})(${fmt(sumSq)}) = \\mathbf{${fmt(bucketCoeff)}\\pi$uTex^3}\$** *(keep **\$\\pi\$** exact so it cancels in Step 2!)*',
        mathLinesLaTeX: [
          'V_{\\text{bucket}} = \\frac{1}{3}\\pi(${fmt(hb)})(${fmt(sumSq)}) = \\mathbf{${fmt(bucketCoeff)}\\pi$uTex^3}',
        ],
        isRuleRecall: true,
      ),
      FrustumStep(
        stepNumber: 2,
        ruleUsed: 'Equate Cylinder Water Volume πr_c² h_water = V_bucket & Cancel π',
        title: 'Step 2: Equate \$\\pi(${fmt(rc)})^2 h_{\\text{water}} = ${fmt(bucketCoeff)}\\pi\$ → Depth \$h_{\\text{water}} = \\frac{${fmt(bucketCoeff)}}{${fmt(rc * rc)}} = ${fmt(hWater)}$uTex\$!',
        description:
        '• Cancel **\$\\pi\$** from both sides:\n'
            '  – **\$${fmt(rc * rc)} h_{\\text{water}} = ${fmt(bucketCoeff)} \\implies h_{\\text{water}} = \\frac{${fmt(bucketCoeff)}}{${fmt(rc * rc)}} = \\mathbf{${fmt(hWater)}$uTex}\$** ✓!',
        mathLinesLaTeX: [
          '\\pi(${fmt(rc)}^2) h_{\\text{water}} = ${fmt(bucketCoeff)}\\pi \\implies h_{\\text{water}} = \\frac{${fmt(bucketCoeff)}}{${fmt(rc * rc)}} = \\mathbf{${fmt(hWater)}$uTex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Bucket-to-Cylinder Water Transfer: } h_{\\text{water}} = \\mathbf{${fmt(hWater)}$uTex}';
    return FrustumResult(
      frustumMode: 2,
      ruleRecallTitle: 'WAEC Liquid Transfer Speed Trick: Keep π Exact Until It Cancels!',
      ruleRecallBody:
      'Equating **\$\\pi r_c^2 h_{\\text{water}} = \\frac{1}{3}\\pi h_b(R^2 + Rr + r^2)\$** cancels **\$\\pi\$** immediately with zero rounding error!',
      finalAnswersLaTeX: {
        'Bucket Volume (Exact π)': '${fmt(bucketCoeff)}\\pi$uTex^3',
        'Cylinder Base Area (πr_c²)': '${fmt(rc * rc)}\\pi$uTex^2',
        'Water Depth in Cylinder': '\\mathbf{${fmt(hWater)}$uTex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; h_{\\text{water}} = \\mathbf{${fmt(hWater)}$uTex}',
      ]),
      steps: steps,
      canvasData: FrustumCanvasData(
        totalSteps: steps.length,
        visualKind: FrustumVisualKind.bucketTransfer,
        unit: u,
        topDim: r2,
        bottomDim: r1,
        heightH: hb,
        apexHeightX: apexX,
        cylinderRadiusRc: rc,
        cylinderWaterDepth: hWater,
        primaryValue: hWater,
        secondaryValue: bucketCoeff * math.pi,
        bodyHighlightSteps: const [1, 2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'V_{\\text{bucket}} = ${fmt(bucketCoeff)}\\pi \\implies h_{\\text{water}} = \\mathbf{${fmt(hWater)}$uTex}',
        card1Title: 'Bucket Vol',
        card1LaTeX: '${fmt(bucketCoeff)}\\pi',
        card2Title: 'Cylinder r_c',
        card2LaTeX: '${fmt(rc)}$uTex',
        card3Title: 'Water Depth',
        card3LaTeX: '\\mathbf{${fmt(hWater)}$uTex}',
        bottomSummaryLaTeX:
        'h_{\\text{water}} = \\mathbf{${fmt(hWater)}$uTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: SQUARE-BASED PYRAMIDAL FRUSTUM STUDIO (Fig. 18.15b)
  // ===========================================================================
  static FrustumResult _solvePyramidalFrustum({
    required int variant, // 0 = Vertical Height h Given, 1 = Face Slant Height l_f Given
    required String u,
    required String topSideRaw,
    required String botSideRaw,
    required String heightOrSlantRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final String u3Tex = '\\text{ $u}^3';
    final double rawTop = _parsePos(topSideRaw, 'Top Square Side a ($u)');
    final double rawBot = _parsePos(botSideRaw, 'Bottom Square Side b ($u)');
    if ((rawTop - rawBot).abs() < 1e-6) {
      throw const FormatException('Top and bottom square sides must differ for a pyramidal frustum.');
    }

    final double bigB = math.max(rawTop, rawBot);
    final double smallA = math.min(rawTop, rawBot);
    final double halfDiff = (bigB - smallA) / 2.0;

    late double h;
    late double lf;
    if (variant == 0) {
      h = _parsePos(heightOrSlantRaw, 'Vertical Height h ($u)');
      lf = math.sqrt(h * h + halfDiff * halfDiff);
    } else {
      lf = _parsePos(heightOrSlantRaw, 'Face Slant Height l_f ($u)');
      if (lf <= halfDiff + 1e-6) {
        throw FormatException(
          'Face slant height l_f (${fmt(lf)} $u) must strictly exceed (b − a)/2 (${fmt(halfDiff)} $u)!',
        );
      }
      h = math.sqrt(lf * lf - halfDiff * halfDiff);
    }

    final double apexX = (smallA * h) / (bigB - smallA);
    final double fullH = apexX + h;
    final double vol = (1.0 / 3.0) * h * (bigB * bigB + bigB * smallA + smallA * smallA);
    final double lateralSA = 2.0 * (bigB + smallA) * lf;
    final double totalSA = lateralSA + bigB * bigB + smallA * smallA;

    final List<FrustumStep> steps = [
      FrustumStep(
        stepNumber: 1,
        ruleUsed: 'Similar Triangles for Removed Pyramid Apex Height x',
        title: 'Step 1: Solve Similar Triangles \$\\frac{x}{${fmt(smallA)}} = \\frac{x + ${fmt(h)}}{${fmt(bigB)}}\$ → Apex Height \$x = ${fmt(apexX)}$uTex\$!',
        description:
        '• **Removed Top Pyramid Height:** **\$x = \\frac{${fmt(smallA)} \\times ${fmt(h)}}{${fmt(bigB)} - ${fmt(smallA)}} = \\mathbf{${fmt(apexX)}$uTex}\$** (Full height **\$H = ${fmt(fullH)}$uTex\$**).',
        mathLinesLaTeX: [
          'x = \\frac{${fmt(smallA)}(${fmt(h)})}{${fmt(bigB)} - ${fmt(smallA)}} = \\mathbf{${fmt(apexX)}$uTex}',
        ],
        isRuleRecall: true,
      ),
      FrustumStep(
        stepNumber: 2,
        ruleUsed: 'Volume of Pyramidal Frustum = ⅓ h(b² + ab + a²)',
        title: 'Step 2: Calculate Volume → \$V = \\frac{1}{3}(${fmt(h)})(${fmt(bigB)}^2 + ${fmt(bigB)}(${fmt(smallA)}) + ${fmt(smallA)}^2) = ${fmt(vol)}$u3Tex\$!',
        description:
        '• **\$V = \\frac{1}{3}(${fmt(h)})(${fmt(bigB * bigB)} + ${fmt(bigB * smallA)} + ${fmt(smallA * smallA)}) = \\mathbf{${fmt(vol)}$u3Tex}\$**.',
        mathLinesLaTeX: [
          'V = \\frac{1}{3}(${fmt(h)})(${fmt(bigB * bigB + bigB * smallA + smallA * smallA)}) = \\mathbf{${fmt(vol)}$u3Tex}',
        ],
      ),
      FrustumStep(
        stepNumber: 3,
        ruleUsed: '4 Trapezoidal Faces (2(a + b)l_f) + Top & Bottom Squares = TSA',
        title: 'Step 3: Face Slant \$l_f = ${fmt(lf)}$uTex\$ → Lateral SA = **\$${fmt(lateralSA)}$u2Tex\$, Total SA = **\$${fmt(totalSA)}$u2Tex\$!',
        description:
        '• **Face Slant Height:** **\$l_f = \\sqrt{${fmt(h)}^2 + (${fmt(halfDiff)})^2} = \\mathbf{${fmt(lf)}$uTex}\$**.\n'
            '• **4 Trapezoidal Side Faces:** **\$4 \\times \\frac{1}{2}(${fmt(bigB)} + ${fmt(smallA)})(${fmt(lf)}) = \\mathbf{${fmt(lateralSA)}$u2Tex}\$**.\n'
            '• **Total Surface Area (All 6 Faces):** **\$\\text{TSA} = ${fmt(lateralSA)} + ${fmt(bigB * bigB)} + ${fmt(smallA * smallA)} = \\mathbf{${fmt(totalSA)}$u2Tex}\$** ✓!',
        mathLinesLaTeX: [
          '\\text{CSA} = 2(${fmt(bigB)} + ${fmt(smallA)})(${fmt(lf)}) = \\mathbf{${fmt(lateralSA)}$u2Tex}, \\qquad \\text{TSA} = \\mathbf{${fmt(totalSA)}$u2Tex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Square Pyramidal Frustum: } a = ${fmt(smallA)}$uTex, \\; b = ${fmt(bigB)}$uTex, \\; h = ${fmt(h)}$uTex';
    return FrustumResult(
      frustumMode: 3,
      ruleRecallTitle: 'Square Pyramidal Frustum: V = ⅓ h(b² + ab + a²) & TSA = 2(a + b)l_f + a² + b²',
      ruleRecallBody:
      'Each of the **4 sloping faces** is an isosceles trapezium of parallel sides **\$a\$** and **\$b\$** and slant height **\$l_f = \\sqrt{h^2 + [(b - a)/2]^2}\$**!',
      finalAnswersLaTeX: {
        'Volume (V)': '\\mathbf{${fmt(vol)}$u3Tex}',
        'Lateral SA (4 Trapezia)': '${fmt(lateralSA)}$u2Tex',
        'Total Surface Area': '\\mathbf{${fmt(totalSA)}$u2Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'V = \\mathbf{${fmt(vol)}$u3Tex}, \\qquad \\text{TSA} = \\mathbf{${fmt(totalSA)}$u2Tex}',
      ]),
      steps: steps,
      canvasData: FrustumCanvasData(
        totalSteps: steps.length,
        visualKind: FrustumVisualKind.pyramidalFrustum,
        unit: u,
        topDim: rawTop,
        bottomDim: rawBot,
        heightH: h,
        apexHeightX: apexX,
        slantHeightLf: lf,
        primaryValue: vol,
        secondaryValue: totalSA,
        apexHighlightSteps: const [1],
        bodyHighlightSteps: const [2],
        slantHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'V = \\mathbf{${fmt(vol)}$u3Tex} \\quad | \\quad \\text{TSA} = \\mathbf{${fmt(totalSA)}$u2Tex}',
        card1Title: 'Volume V',
        card1LaTeX: '\\mathbf{${fmt(vol)}$u3Tex}',
        card2Title: 'Lateral SA',
        card2LaTeX: '${fmt(lateralSA)}$u2Tex',
        card3Title: 'Total SA',
        card3LaTeX: '\\mathbf{${fmt(totalSA)}$u2Tex}',
        bottomSummaryLaTeX:
        'V = \\mathbf{${fmt(vol)}$u3Tex}, \\quad \\text{TSA} = \\mathbf{${fmt(totalSA)}$u2Tex}',
      ),
    );
  }
}