import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'volume_solids_models.dart';

class VolumeSolidsLogic {
  static const List<String> units = ['cm', 'm', 'mm'];

  // ===========================================================================
  // CURATED SS1 & WAEC VOLUME OF SOLID SHAPES PRESETS (Zero page numbers!)
  // ===========================================================================
  static const List<SolidVolumePreset> examPresets = [
    // Mode 0: Cube, Cuboid & Prisms
    SolidVolumePreset(
      chipLabel: "Cube Volume: Edge S = 5.5 cm → 166.38 cm³",
      volMode: 0,
      variant: 0,
      subVariant: 0,
      unit: 'cm',
      p1: "5.5",
    ),
    SolidVolumePreset(
      chipLabel: "Cuboid Volume: 12 cm × 11 cm × 5 cm → 660 cm³",
      volMode: 0,
      variant: 1,
      subVariant: 0,
      unit: 'cm',
      p1: "12",
      p2: "11",
      p3: "5",
    ),
    SolidVolumePreset(
      chipLabel: "Trapezoidal Prism: Parallel 6 & 10, Slant 5, L = 15 → 360 cm³",
      volMode: 0,
      variant: 3,
      subVariant: 1,
      unit: 'cm',
      p1: "6",
      p2: "10",
      p3: "5",
      p4: "15",
    ),
    SolidVolumePreset(
      chipLabel: "WAEC Triangular Prism: Hyp 5 cm, Leg 3 cm, L = 7 cm → 42 cm³",
      volMode: 0,
      variant: 2,
      subVariant: 1,
      unit: 'cm',
      p1: "3",
      p2: "5",
      p3: "7",
    ),

    // Mode 1: Cylinder Volume, Reverse & Litres Capacity
    SolidVolumePreset(
      chipLabel: "Cylinder Volume: r = 4 cm, h = 25 cm → 1,257.14 cm³",
      volMode: 1,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "4",
      p2: "25",
      p3: "1",
    ),
    SolidVolumePreset(
      chipLabel: "Half-Full Drum (Litres): r = 21 cm, h = 90 cm → 62.37 L",
      volMode: 1,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "21",
      p2: "90",
      p3: "0.5",
    ),
    SolidVolumePreset(
      chipLabel: "Reverse Cylinder Height: V = 308 cm³, r = 7 cm → h = 2 cm",
      volMode: 1,
      variant: 1,
      piMode: 0,
      unit: 'cm',
      p1: "308",
      p2: "7",
    ),
    SolidVolumePreset(
      chipLabel: "Reverse Cylinder Radius: V = 390 cm³, h = 12 cm → r = 3.22 cm",
      volMode: 1,
      variant: 2,
      piMode: 0,
      unit: 'cm',
      p1: "390",
      p2: "12",
    ),

    // Mode 2: Cone & Pyramid Volume
    SolidVolumePreset(
      chipLabel: "Cone Volume: Diameter = 15 cm, Height = 25 cm → 1,473.21 cm³",
      volMode: 2,
      variant: 0,
      useDiameter: true,
      piMode: 0,
      unit: 'cm',
      p1: "15",
      p2: "25",
      p3: "1",
      typoNote:
      'Formula Guardrail: Remember that a cone is ONE-THIRD (1/3 πr²h) of a cylinder with the same base and height (correcting the 1/2 πr²h slip in the summary table), and volume is always measured in cubic units (cm³)!',
    ),
    SolidVolumePreset(
      chipLabel: "Cone from Slant: r = 7 cm, Slant l = 15 cm → h = 13.27 cm, V = 681 cm³",
      volMode: 2,
      variant: 1,
      piMode: 0,
      unit: 'cm',
      p1: "7",
      p2: "15",
    ),
    SolidVolumePreset(
      chipLabel: "WAEC Reverse Cone Radius: V = 1,848 cm³, h = 9 cm → r = 14 cm",
      volMode: 2,
      variant: 3,
      subVariant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "1848",
      p2: "9",
    ),
    SolidVolumePreset(
      chipLabel: "WAEC Half-Full Cone: r = 4.5 cm, h = 14 cm → 148.5 cm³",
      volMode: 2,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "4.5",
      p2: "14",
      p3: "0.5",
    ),
    SolidVolumePreset(
      chipLabel: "Square Pyramid Volume: Base 13 cm, Height 20 cm → 1,126.67 cm³",
      volMode: 2,
      variant: 4,
      unit: 'cm',
      p1: "13",
      p2: "13",
      p3: "20",
    ),

    // Mode 3: Liquid Transfer Conservation
    SolidVolumePreset(
      chipLabel: "WAEC Water Transfer: Cyl(r=3, h=49) → Cyl(r=7) → h₂ = 9 cm",
      volMode: 3,
      variant: 0,
      unit: 'cm',
      p1: "3",
      p2: "49",
      p3: "7",
    ),
    SolidVolumePreset(
      chipLabel: "Cone-to-Cylinder Pour: Cone(r=6, h=15) → Cyl(r=3) → h₂ = 20 cm",
      volMode: 3,
      variant: 1,
      unit: 'cm',
      p1: "6",
      p2: "15",
      p3: "3",
    ),

    // Mode 4: 1/3 Volume Ratio Lab
    SolidVolumePreset(
      chipLabel: "1/3 Ratio Proof: Cylinder vs. Cone (r = 7 cm, h = 12 cm)",
      volMode: 4,
      piMode: 0,
      unit: 'cm',
      p1: "7",
      p2: "12",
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
      List<SolidVolumeStep> steps,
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

  /// Converts a volume in `cm³`, `m³`, or `mm³` directly into Litres.
  static double _toLitres(double vol, String u) {
    if (u == 'm') return vol * 1000.0; // 1 m³ = 1000 L
    if (u == 'mm') return vol / 1000000.0; // 1 L = 1,000,000 mm³
    return vol / 1000.0; // 1 L = 1000 cm³
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static SolidVolumeResult solve({
    required int volMode,
    int variant = 0,
    int subVariant = 0,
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
      switch (volMode) {
        case 0:
          return _solveCubeCuboidPrismVolume(
            variant: variant.clamp(0, 3),
            subVariant: subVariant.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
          );
        case 1:
          return _solveCylinderVolume(
            variant: variant.clamp(0, 2),
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 2:
          return _solveConeAndPyramidVolume(
            variant: variant.clamp(0, 4),
            subVariant: subVariant.clamp(0, 1),
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            typoNote: typoNote,
          );
        case 3:
          return _solveLiquidTransfer(
            variant: variant.clamp(0, 2),
            useDiameter: useDiameter,
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 4:
          return _solveRatioComparisonLab(
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        default:
          return SolidVolumeResult.error(
            volMode: volMode,
            message: 'Unknown Volume of Solid Shapes mode.',
          );
      }
    } catch (e) {
      return SolidVolumeResult.error(
        volMode: volMode,
        message: e is FormatException
            ? e.message
            : 'Please check your solid dimensions and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: CUBE, CUBOID & PRISM VOLUME STUDIO (Examples 8, 11, 12)
  // ===========================================================================
  static SolidVolumeResult _solveCubeCuboidPrismVolume({
    required int variant, // 0=Cube, 1=Cuboid, 2=Triangular Prism, 3=Trapezoidal Prism
    required int subVariant,
    required String u,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final String u3Tex = '\\text{ $u}^3';

    // -------------------------------------------------------------------------
    // 0. CUBE (subVariant 0 = Forward V = S³, subVariant 1 = Reverse Edge S = ³√V)
    // -------------------------------------------------------------------------
    if (variant == 0) {
      if (subVariant == 1) {
        final double vol = _parsePos(p1Raw, 'Cube Volume V ($u³)');
        final double s = math.pow(vol, 1.0 / 3.0).toDouble();

        final List<SolidVolumeStep> steps = [
          SolidVolumeStep(
            stepNumber: 1,
            ruleUsed: 'Make Edge S the Subject of V = S³ → S = ∛V',
            title: 'Step 1: Take Cube Root of Volume \$V = ${fmt(vol)}$u3Tex\$ → Edge \$S = \\sqrt[3]{${fmt(vol)}} = ${fmt(s)}$uTex\$!',
            description:
            '• Because **\$V = S \\times S \\times S = S^3\$**:\n'
                '• **\$S = \\sqrt[3]{${fmt(vol)}} = \\mathbf{${fmt(s)}$uTex}\$** ✓!',
            mathLinesLaTeX: [
              'S = \\sqrt[3]{${fmt(vol)}} = \\mathbf{${fmt(s)}$uTex}',
            ],
            isRuleRecall: true,
          ),
        ];

        final String hTex = '\\textbf{Reverse Cube Edge: } V = S^3 = ${fmt(vol)}$u3Tex';
        return SolidVolumeResult(
          volMode: 0,
          ruleRecallTitle: 'Finding Cube Edge from Volume: S = ∛V',
          ruleRecallBody: 'Take the **cube root** (NOT square root!) of a cube\'s volume to recover its edge length **\$S\$**.',
          finalAnswersLaTeX: {
            'Given Volume (V)': '${fmt(vol)}$u3Tex',
            'Cube Edge (S)': '\\mathbf{${fmt(s)}$uTex}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; S = \\mathbf{${fmt(s)}$uTex}']),
          steps: steps,
          canvasData: SolidVolumeCanvasData(
            totalSteps: 1,
            visualKind: SolidVolumeKind.cube,
            unit: u,
            dim1: s,
            dim2: s,
            dim3: s,
            crossSectionArea: s * s,
            totalVolume: vol,
            litresCapacity: _toLitres(vol, u),
            volumeHighlightSteps: const [1],
            headerLaTeX: hTex,
            subHeaderLaTeX: 'S = \\sqrt[3]{${fmt(vol)}} = \\mathbf{${fmt(s)}$uTex}',
            card1Title: 'Volume V',
            card1LaTeX: '${fmt(vol)}$u3Tex',
            card2Title: 'Base Area S²',
            card2LaTeX: '${fmt(s * s)}$u2Tex',
            card3Title: 'Edge S',
            card3LaTeX: '\\mathbf{${fmt(s)}$uTex}',
            bottomSummaryLaTeX: '\\text{Cube Edge } S = \\mathbf{${fmt(s)}$uTex}',
          ),
        );
      }

      final double s = _parsePos(p1Raw, 'Cube Edge S ($u)');
      final double baseArea = s * s;
      final double vol = baseArea * s;
      final double litres = _toLitres(vol, u);

      final List<SolidVolumeStep> steps = [
        SolidVolumeStep(
          stepNumber: 1,
          ruleUsed: 'Base Cross-Section Area = S²',
          title: 'Step 1: Find Base Square Area → \$S^2 = (${fmt(s)})^2 = ${fmt(baseArea)}$u2Tex\$!',
          description:
          '• **Base Area:** **\$S \\times S = (${fmt(s)})^2 = \\mathbf{${fmt(baseArea)}$u2Tex}\$**.',
          mathLinesLaTeX: ['A_{\\text{base}} = (${fmt(s)})^2 = \\mathbf{${fmt(baseArea)}$u2Tex}'],
          isRuleRecall: true,
        ),
        SolidVolumeStep(
          stepNumber: 2,
          ruleUsed: 'Volume of Cube = S³',
          title: 'Step 2: Multiply by Height \$S = ${fmt(s)}$uTex\$ → \$V = (${fmt(s)})^3 = ${fmt(vol)}$u3Tex\$!',
          description:
          '• **\$V = S \\times S \\times S = ${fmt(baseArea)} \\times ${fmt(s)} = \\mathbf{${fmt(vol)}$u3Tex}\$** (Capacity **\$= ${fmt(litres, maxDec: 3)}\\text{ L}\$**) ✓!',
          mathLinesLaTeX: [
            'V = (${fmt(s)})^3 = \\mathbf{${fmt(vol)}$u3Tex} \\quad (= ${fmt(litres, maxDec: 3)}\\text{ litres})',
          ],
        ),
      ];

      final String hTex = '\\textbf{Volume of Cube: } S = ${fmt(s)}$uTex';
      return SolidVolumeResult(
        volMode: 0,
        ruleRecallTitle: 'Volume of a Cube: V = S × S × S = S³',
        ruleRecallBody: 'Volume is measured in **cubic units** (**\$\\text{cm}^3\$**, **\$\\text{m}^3\$**). Note: **\$1\\text{ litre} = 1\\,000\\text{ cm}^3\$**.',
        finalAnswersLaTeX: {
          'Base Area (S²)': '${fmt(baseArea)}$u2Tex',
          'Volume of Cube': '\\mathbf{${fmt(vol)}$u3Tex}',
          'Capacity (Litres)': '${fmt(litres, maxDec: 3)}\\text{ L}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; V = \\mathbf{${fmt(vol)}$u3Tex}']),
        steps: steps,
        canvasData: SolidVolumeCanvasData(
          totalSteps: steps.length,
          visualKind: SolidVolumeKind.cube,
          unit: u,
          dim1: s,
          dim2: s,
          dim3: s,
          crossSectionArea: baseArea,
          totalVolume: vol,
          litresCapacity: litres,
          baseHighlightSteps: const [1],
          volumeHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'V = S^3 = (${fmt(s)})^3 = \\mathbf{${fmt(vol)}$u3Tex}',
          card1Title: 'Edge S',
          card1LaTeX: '${fmt(s)}$uTex',
          card2Title: 'Base S²',
          card2LaTeX: '${fmt(baseArea)}$u2Tex',
          card3Title: 'Volume V',
          card3LaTeX: '\\mathbf{${fmt(vol)}$u3Tex}',
          bottomSummaryLaTeX: 'V = S^3 = \\mathbf{${fmt(vol)}$u3Tex}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // 1. CUBOID (subVariant 0 = Forward V = xyz, subVariant 1 = Reverse z = V / xy)
    // -------------------------------------------------------------------------
    if (variant == 1) {
      if (subVariant == 1) {
        final double vol = _parsePos(p1Raw, 'Cuboid Volume V ($u³)');
        final double x = _parsePos(p2Raw, 'Length x ($u)');
        final double y = _parsePos(p3Raw, 'Breadth y ($u)');
        final double baseArea = x * y;
        final double z = vol / baseArea;

        final List<SolidVolumeStep> steps = [
          SolidVolumeStep(
            stepNumber: 1,
            ruleUsed: 'Find Base Area xy & Divide Volume V by xy',
            title: 'Step 1: Base Area \$xy = ${fmt(x)} \\times ${fmt(y)} = ${fmt(baseArea)}$u2Tex\$ → Height \$z = \\frac{${fmt(vol)}}{${fmt(baseArea)}} = ${fmt(z)}$uTex\$!',
            description:
            '• **Base Area:** **\$xy = ${fmt(x)} \\times ${fmt(y)} = \\mathbf{${fmt(baseArea)}$u2Tex}\$**.\n'
                '• **Missing Edge:** **\$z = \\frac{V}{xy} = \\frac{${fmt(vol)}}{${fmt(baseArea)}} = \\mathbf{${fmt(z)}$uTex}\$** ✓!',
            mathLinesLaTeX: [
              'z = \\frac{${fmt(vol)}}{${fmt(x)} \\times ${fmt(y)}} = \\frac{${fmt(vol)}}{${fmt(baseArea)}} = \\mathbf{${fmt(z)}$uTex}',
            ],
            isRuleRecall: true,
          ),
        ];

        final String hTex =
            '\\textbf{Reverse Cuboid Height: } V = ${fmt(vol)}$u3Tex, \\; x = ${fmt(x)}$uTex, \\; y = ${fmt(y)}$uTex';
        return SolidVolumeResult(
          volMode: 0,
          ruleRecallTitle: 'Making Height z the Subject of V = xyz',
          ruleRecallBody: 'Divide the total volume **\$V\$** by the base area **\$xy\$**: **\$z = \\frac{V}{xy}\$**.',
          finalAnswersLaTeX: {
            'Base Area (xy)': '${fmt(baseArea)}$u2Tex',
            'Missing Height (z)': '\\mathbf{${fmt(z)}$uTex}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; z = \\mathbf{${fmt(z)}$uTex}']),
          steps: steps,
          canvasData: SolidVolumeCanvasData(
            totalSteps: 1,
            visualKind: SolidVolumeKind.cuboid,
            unit: u,
            dim1: x,
            dim2: y,
            dim3: z,
            crossSectionArea: baseArea,
            totalVolume: vol,
            litresCapacity: _toLitres(vol, u),
            heightHighlightSteps: const [1],
            headerLaTeX: hTex,
            subHeaderLaTeX: 'z = \\frac{${fmt(vol)}}{${fmt(baseArea)}} = \\mathbf{${fmt(z)}$uTex}',
            card1Title: 'Volume V',
            card1LaTeX: '${fmt(vol)}$u3Tex',
            card2Title: 'Base xy',
            card2LaTeX: '${fmt(baseArea)}$u2Tex',
            card3Title: 'Height z',
            card3LaTeX: '\\mathbf{${fmt(z)}$uTex}',
            bottomSummaryLaTeX: 'z = \\mathbf{${fmt(z)}$uTex}',
          ),
        );
      }

      final double x = _parsePos(p1Raw, 'Length x ($u)');
      final double y = _parsePos(p2Raw, 'Breadth y ($u)');
      final double z = _parsePos(p3Raw, 'Height z ($u)');
      final double baseArea = x * y;
      final double vol = baseArea * z;
      final double litres = _toLitres(vol, u);

      final List<SolidVolumeStep> steps = [
        SolidVolumeStep(
          stepNumber: 1,
          ruleUsed: 'Base Cross-Section Area = Length × Breadth',
          title: 'Step 1: Find Rectangular Base Area → \$xy = ${fmt(x)} \\times ${fmt(y)} = ${fmt(baseArea)}$u2Tex\$!',
          description:
          '• **Base Area:** **\$${fmt(x)} \\times ${fmt(y)} = \\mathbf{${fmt(baseArea)}$u2Tex}\$**.',
          mathLinesLaTeX: ['A_{\\text{base}} = ${fmt(x)} \\times ${fmt(y)} = \\mathbf{${fmt(baseArea)}$u2Tex}'],
          isRuleRecall: true,
        ),
        SolidVolumeStep(
          stepNumber: 2,
          ruleUsed: 'Volume of Cuboid = Base Area × Height = xyz',
          title: 'Step 2: Multiply by Height \$z = ${fmt(z)}$uTex\$ → \$V = ${fmt(baseArea)} \\times ${fmt(z)} = ${fmt(vol)}$u3Tex\$!',
          description:
          '• **\$V = xyz = ${fmt(x)} \\times ${fmt(y)} \\times ${fmt(z)} = \\mathbf{${fmt(vol)}$u3Tex}\$** (Capacity **\$= ${fmt(litres, maxDec: 3)}\\text{ L}\$**) ✓!',
          mathLinesLaTeX: [
            'V = ${fmt(x)} \\times ${fmt(y)} \\times ${fmt(z)} = \\mathbf{${fmt(vol)}$u3Tex}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Volume of Cuboid: } x = ${fmt(x)}$uTex, \\; y = ${fmt(y)}$uTex, \\; z = ${fmt(z)}$uTex';
      return SolidVolumeResult(
        volMode: 0,
        ruleRecallTitle: 'Volume of a Cuboid: V = Base Area × Height = xyz',
        ruleRecallBody: 'Multiply length, breadth, and height in the same unit: **\$V = xyz\$**.',
        finalAnswersLaTeX: {
          'Base Area (xy)': '${fmt(baseArea)}$u2Tex',
          'Volume of Cuboid': '\\mathbf{${fmt(vol)}$u3Tex}',
          'Capacity (Litres)': '${fmt(litres, maxDec: 3)}\\text{ L}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; V = \\mathbf{${fmt(vol)}$u3Tex}']),
        steps: steps,
        canvasData: SolidVolumeCanvasData(
          totalSteps: steps.length,
          visualKind: SolidVolumeKind.cuboid,
          unit: u,
          dim1: x,
          dim2: y,
          dim3: z,
          crossSectionArea: baseArea,
          totalVolume: vol,
          litresCapacity: litres,
          baseHighlightSteps: const [1],
          volumeHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'V = xyz = \\mathbf{${fmt(vol)}$u3Tex}',
          card1Title: 'Base xy',
          card1LaTeX: '${fmt(baseArea)}$u2Tex',
          card2Title: 'Height z',
          card2LaTeX: '${fmt(z)}$uTex',
          card3Title: 'Volume V',
          card3LaTeX: '\\mathbf{${fmt(vol)}$u3Tex}',
          bottomSummaryLaTeX: 'V = xyz = \\mathbf{${fmt(vol)}$u3Tex}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // 2. TRIANGULAR PRISM
    // subVariant: 0 = Two Perpendicular Legs (a, b & L),
    //             1 = One Leg (a), Hypotenuse (c) & L (Rev. Ex. 18 #12-13!),
    //             2 = Base (b), Triangle Height (h) & L
    // -------------------------------------------------------------------------
    if (variant == 2) {
      late double baseT;
      late double heightT;
      late double length;
      late double triArea;
      final List<SolidVolumeStep> steps = [];

      if (subVariant == 1) {
        final double leg1 = _parsePos(p1Raw, 'Known Perpendicular Leg ($u)');
        final double hyp = _parsePos(p2Raw, 'Right-Triangle Hypotenuse ($u)');
        length = _parsePos(p3Raw, 'Prism Length L ($u)');
        if (hyp <= leg1) {
          throw FormatException(
            'Hypotenuse (${fmt(hyp)} $u) must be strictly longer than leg (${fmt(leg1)} $u)!',
          );
        }
        final double leg2 = math.sqrt(hyp * hyp - leg1 * leg1);
        baseT = leg1;
        heightT = leg2;
        triArea = 0.5 * leg1 * leg2;

        steps.add(SolidVolumeStep(
          stepNumber: 1,
          ruleUsed: 'Find Missing Right-Triangle Leg via Pythagoras',
          title: 'Step 1: Find Second Leg \$b = \\sqrt{${fmt(hyp)}^2 - ${fmt(leg1)}^2} = ${fmt(leg2)}$uTex\$ → Cross-Section Area \$A_{\\triangle} = ${fmt(triArea)}$u2Tex\$!',
          description:
          '• **Missing Leg:** **\$b = \\sqrt{${fmt(hyp)}^2 - ${fmt(leg1)}^2} = \\sqrt{${fmt(hyp * hyp)} - ${fmt(leg1 * leg1)}} = \\sqrt{${fmt(hyp * hyp - leg1 * leg1)}} = \\mathbf{${fmt(leg2)}$uTex}\$**.\n'
              '• **Triangular Cross-Section:** **\$A_{\\triangle} = \\frac{1}{2}(${fmt(leg1)})(${fmt(leg2)}) = \\mathbf{${fmt(triArea)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            'b = \\sqrt{${fmt(hyp)}^2 - ${fmt(leg1)}^2} = \\mathbf{${fmt(leg2)}$uTex}, \\qquad A_{\\triangle} = \\frac{1}{2}(${fmt(leg1)})(${fmt(leg2)}) = \\mathbf{${fmt(triArea)}$u2Tex}',
          ],
          isRuleRecall: true,
        ));
      } else {
        baseT = _parsePos(p1Raw, subVariant == 0 ? 'Leg a ($u)' : 'Triangle Base b ($u)');
        heightT = _parsePos(p2Raw, subVariant == 0 ? 'Leg b ($u)' : 'Triangle Height h ($u)');
        length = _parsePos(p3Raw, 'Prism Length L ($u)');
        triArea = 0.5 * baseT * heightT;

        steps.add(SolidVolumeStep(
          stepNumber: 1,
          ruleUsed: 'Triangular Cross-Section Area = ½ × Base × Height',
          title: 'Step 1: Compute Cross-Section Area → \$A_{\\triangle} = \\frac{1}{2}(${fmt(baseT)})(${fmt(heightT)}) = ${fmt(triArea)}$u2Tex\$!',
          description:
          '• **Triangular Cross-Section:** **\$A_{\\triangle} = \\frac{1}{2} \\times ${fmt(baseT)} \\times ${fmt(heightT)} = \\mathbf{${fmt(triArea)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            'A_{\\triangle} = \\frac{1}{2} \\times ${fmt(baseT)} \\times ${fmt(heightT)} = \\mathbf{${fmt(triArea)}$u2Tex}',
          ],
          isRuleRecall: true,
        ));
      }

      final double vol = triArea * length;
      steps.add(SolidVolumeStep(
        stepNumber: 2,
        ruleUsed: 'Volume of Prism = Cross-Section Area × Length',
        title: 'Step 2: Multiply by Prism Length \$L = ${fmt(length)}$uTex\$ → \$V = ${fmt(triArea)} \\times ${fmt(length)} = ${fmt(vol)}$u3Tex\$!',
        description:
        '• **\$V = A_{\\text{cross-section}} \\times L = ${fmt(triArea)} \\times ${fmt(length)} = \\mathbf{${fmt(vol)}$u3Tex}\$** ✓!',
        mathLinesLaTeX: [
          'V = ${fmt(triArea)} \\times ${fmt(length)} = \\mathbf{${fmt(vol)}$u3Tex}',
        ],
      ));

      final String hTex =
          '\\textbf{Triangular Prism Volume: } A_{\\triangle} = ${fmt(triArea)}$u2Tex, \\; L = ${fmt(length)}$uTex';
      return SolidVolumeResult(
        volMode: 0,
        ruleRecallTitle: 'Universal Prism Volume Formula: V = Area of Cross-Section × Length',
        ruleRecallBody:
        'Find the area of the **uniform triangular end** first (**\$A = \\frac{1}{2}bh\$**), then multiply by the prism\'s **length \$L\$**!',
        finalAnswersLaTeX: {
          'Cross-Section Area': '${fmt(triArea)}$u2Tex',
          'Volume of Prism': '\\mathbf{${fmt(vol)}$u3Tex}',
          'Capacity (Litres)': '${fmt(_toLitres(vol, u), maxDec: 3)}\\text{ L}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; V = \\mathbf{${fmt(vol)}$u3Tex}']),
        steps: steps,
        canvasData: SolidVolumeCanvasData(
          totalSteps: steps.length,
          visualKind: SolidVolumeKind.triangularPrism,
          unit: u,
          dim1: baseT,
          dim2: heightT,
          dim4: length,
          crossSectionArea: triArea,
          totalVolume: vol,
          litresCapacity: _toLitres(vol, u),
          baseHighlightSteps: const [1],
          volumeHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'V = ${fmt(triArea)} \\times ${fmt(length)} = \\mathbf{${fmt(vol)}$u3Tex}',
          card1Title: 'End Area A',
          card1LaTeX: '${fmt(triArea)}$u2Tex',
          card2Title: 'Length L',
          card2LaTeX: '${fmt(length)}$uTex',
          card3Title: 'Volume V',
          card3LaTeX: '\\mathbf{${fmt(vol)}$u3Tex}',
          bottomSummaryLaTeX: 'V = \\mathbf{${fmt(vol)}$u3Tex}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // 3. TRAPEZOIDAL PRISM (Example 12: parallel a & b, height h or slant s, length L)
    // -------------------------------------------------------------------------
    final double a = _parsePos(p1Raw, 'Top Parallel Side a ($u)');
    final double b = _parsePos(p2Raw, 'Bottom Parallel Side b ($u)');
    final bool slantGiven = subVariant == 1;
    late double h;
    final List<SolidVolumeStep> steps = [];

    if (slantGiven) {
      final double slant = _parsePos(p3Raw, 'Slanted Side s ($u)');
      final double diff = (b - a).abs();
      if (slant <= diff + 1e-6) {
        throw FormatException(
          'Slanted side s (${fmt(slant)} $u) must exceed |b − a| (${fmt(diff)} $u)!',
        );
      }
      h = math.sqrt(slant * slant - diff * diff);
      steps.add(SolidVolumeStep(
        stepNumber: 1,
        ruleUsed: 'Find Trapezium Height h via Pythagoras',
        title: 'Step 1: Find Perpendicular Height \$h = \\sqrt{${fmt(slant)}^2 - ${fmt(diff)}^2} = ${fmt(h)}$uTex\$!',
        description:
        '• Horizontal overhang: **\$|${fmt(b)} - ${fmt(a)}| = ${fmt(diff)}$uTex\$**.\n'
            '• **\$h = \\sqrt{${fmt(slant)}^2 - ${fmt(diff)}^2} = \\sqrt{${fmt(slant * slant - diff * diff)}} = \\mathbf{${fmt(h)}$uTex}\$**.',
        mathLinesLaTeX: [
          'h = \\sqrt{${fmt(slant)}^2 - ${fmt(diff)}^2} = \\mathbf{${fmt(h)}$uTex}',
        ],
        isRuleRecall: true,
      ));
    } else {
      h = _parsePos(p3Raw, 'Trapezium Height h ($u)');
    }

    final double length = _parsePos(p4Raw, 'Prism Length L ($u)');
    final double trapArea = 0.5 * (a + b) * h;
    final double vol = trapArea * length;

    steps.add(SolidVolumeStep(
      stepNumber: steps.length + 1,
      ruleUsed: 'Trapezium Cross-Section Area = ½(a + b)h',
      title: 'Step ${steps.length + 1}: Compute Trapezium End Area → \$A = \\frac{1}{2}(${fmt(a)} + ${fmt(b)})(${fmt(h)}) = ${fmt(trapArea)}$u2Tex\$!',
      description:
      '• **\$A_{\\text{trapezium}} = \\frac{1}{2}(${fmt(a)} + ${fmt(b)}) \\times ${fmt(h)} = \\frac{1}{2}(${fmt(a + b)})(${fmt(h)}) = \\mathbf{${fmt(trapArea)}$u2Tex}\$**.',
      mathLinesLaTeX: [
        'A_{\\text{trapezium}} = \\frac{1}{2}(${fmt(a)} + ${fmt(b)})(${fmt(h)}) = \\mathbf{${fmt(trapArea)}$u2Tex}',
      ],
      isRuleRecall: !slantGiven,
    ));

    steps.add(SolidVolumeStep(
      stepNumber: steps.length + 1,
      ruleUsed: 'Volume of Prism = Cross-Section Area × Length',
      title: 'Step ${steps.length + 1}: Multiply by Length \$L = ${fmt(length)}$uTex\$ → \$V = ${fmt(trapArea)} \\times ${fmt(length)} = ${fmt(vol)}$u3Tex\$!',
      description:
      '• **\$V = ${fmt(trapArea)} \\times ${fmt(length)} = \\mathbf{${fmt(vol)}$u3Tex}\$** ✓!',
      mathLinesLaTeX: [
        'V = ${fmt(trapArea)} \\times ${fmt(length)} = \\mathbf{${fmt(vol)}$u3Tex}',
      ],
    ));

    final String hTex =
        '\\textbf{Trapezoidal Prism Volume: } a = ${fmt(a)}, \\; b = ${fmt(b)}, \\; h = ${fmt(h)}, \\; L = ${fmt(length)}$uTex';
    return SolidVolumeResult(
      volMode: 0,
      ruleRecallTitle: 'Trapezoidal Prism Volume: V = [½(a + b)h] × Length',
      ruleRecallBody:
      'Calculate the area of the **trapezium end** first, then multiply by the prism\'s **length**!',
      finalAnswersLaTeX: {
        'Trapezium Height (h)': '${fmt(h)}$uTex',
        'Cross-Section Area': '${fmt(trapArea)}$u2Tex',
        'Volume of Prism': '\\mathbf{${fmt(vol)}$u3Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; V = \\mathbf{${fmt(vol)}$u3Tex}']),
      steps: steps,
      canvasData: SolidVolumeCanvasData(
        totalSteps: steps.length,
        visualKind: SolidVolumeKind.trapezoidalPrism,
        unit: u,
        dim1: a,
        dim2: b,
        dim3: h,
        dim4: length,
        crossSectionArea: trapArea,
        totalVolume: vol,
        litresCapacity: _toLitres(vol, u),
        baseHighlightSteps: [slantGiven ? 2 : 1],
        volumeHighlightSteps: [steps.length],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'V = ${fmt(trapArea)} \\times ${fmt(length)} = \\mathbf{${fmt(vol)}$u3Tex}',
        card1Title: 'Trap End Area',
        card1LaTeX: '${fmt(trapArea)}$u2Tex',
        card2Title: 'Length L',
        card2LaTeX: '${fmt(length)}$uTex',
        card3Title: 'Volume V',
        card3LaTeX: '\\mathbf{${fmt(vol)}$u3Tex}',
        bottomSummaryLaTeX: 'V = \\mathbf{${fmt(vol)}$u3Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: CYLINDER VOLUME, REVERSE DIMENSIONS & LITRES CAPACITY
  // ===========================================================================
  static SolidVolumeResult _solveCylinderVolume({
    required int variant, // 0=Forward Volume & Litres, 1=Reverse Height h, 2=Reverse Radius r
    required bool useDiameter,
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final String u3Tex = '\\text{ $u}^3';

    if (variant == 0) {
      final double rawDim = _parsePos(
        p1Raw,
        useDiameter ? 'Base Diameter d ($u)' : 'Base Radius r ($u)',
      );
      final double h = _parsePos(p2Raw, 'Cylinder Height h ($u)');
      final double fill = _parseOpt(p3Raw, 1.0);
      if (fill <= 0 || fill > 1.0 + 1e-6) {
        throw const FormatException('Fill fraction must be between 0 and 1 (e.g. 1 for full, 0.5 or 1/2 for half-full).');
      }

      final double r = useDiameter ? rawDim / 2.0 : rawDim;
      final double pi = _piVal(piMode);
      final double baseArea = pi * r * r;
      final double fullVol = baseArea * h;
      final double actualVol = fill * fullVol;
      final double litres = _toLitres(actualVol, u);

      final String baseDisp = _fmtPiQty(r * r, piMode);
      final String volDisp = _fmtPiQty(fill * r * r * h, piMode);
      final bool isPartial = (fill - 1.0).abs() > 1e-6;

      final List<SolidVolumeStep> steps = [
        SolidVolumeStep(
          stepNumber: 1,
          ruleUsed: 'Circular Cross-Section Area = πr²',
          title: 'Step 1: ${useDiameter ? "Halve Diameter d = ${fmt(rawDim)} → r = ${fmt(r)}, Then " : ""}Compute Base Area \$\\pi r^2 = ${_piTex(piMode)} \\times (${fmt(r)})^2 = $baseDisp$u2Tex\$!',
          description:
          '${useDiameter ? '• **Convert Diameter to Radius:** **\$r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.\n' : ''}'
              '• **Circular Base Area:** **\$\\pi r^2 = ${_piTex(piMode)} \\times ${fmt(r * r)} = \\mathbf{$baseDisp$u2Tex}\$**.',
          mathLinesLaTeX: [
            if (useDiameter) 'r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}',
            'A_{\\text{base}} = ${_piTex(piMode)} \\times (${fmt(r)})^2 = \\mathbf{$baseDisp$u2Tex}',
          ],
          isRuleRecall: true,
        ),
        SolidVolumeStep(
          stepNumber: 2,
          ruleUsed: 'Volume of Cylinder = πr²h (and Litres = cm³ ÷ 1,000)',
          title: isPartial
              ? 'Step 2: Multiply by Height \$h = ${fmt(h)}\$ and Fill Fraction \$${fmt(fill)}\$ → \$V = $volDisp$u3Tex\$ (**\$${fmt(litres, maxDec: 3)}\\text{ L}\$**)!'
              : 'Step 2: Multiply Base Area by Height \$h = ${fmt(h)}$uTex\$ → \$V = $volDisp$u3Tex\$ (**\$${fmt(litres, maxDec: 3)}\\text{ L}\$**)!',
          description:
          '• **Full Cylinder Volume:** **\$\\pi r^2 h = $baseDisp \\times ${fmt(h)} = ${_fmtPiQty(r * r * h, piMode)}$u3Tex\$**.\n'
              '${isPartial ? '• **Liquid Volume (${fmt(fill)} full):** **\$${fmt(fill)} \\times ${_fmtPiQty(r * r * h, piMode)} = \\mathbf{$volDisp$u3Tex}\$**.\n' : ''}'
              '• **Capacity in Litres:** **\$\\frac{${fmt(actualVol)}}{1\\,000} = \\mathbf{${fmt(litres, maxDec: 3)}\\text{ litres}}\$** ✓!',
          mathLinesLaTeX: [
            'V = ${isPartial ? "${fmt(fill)} \\times " : ""}${_piTex(piMode)} \\times ${fmt(r)}^2 \\times ${fmt(h)} = \\mathbf{$volDisp$u3Tex}',
            '\\text{Litres} = \\mathbf{${fmt(litres, maxDec: 3)}\\text{ L}}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Cylinder Volume: } r = ${fmt(r)}$uTex, \\; h = ${fmt(h)}$uTex${isPartial ? ", \\; \\text{Fill} = ${fmt(fill)}" : ""}';
      return SolidVolumeResult(
        volMode: 1,
        ruleRecallTitle: 'Cylinder Volume & Capacity: V = πr²h  •  1 Litre = 1,000 cm³',
        ruleRecallBody:
        'A cylinder is a circular prism (**\$V = \\text{Base Area} \\times \\text{Height} = \\pi r^2 h\$**). Divide **\$\\text{cm}^3\$** by **1,000** to convert to **litres**!',
        finalAnswersLaTeX: {
          'Base Area (πr²)': '$baseDisp$u2Tex',
          'Volume': '\\mathbf{$volDisp$u3Tex}',
          'Capacity (Litres)': '\\mathbf{${fmt(litres, maxDec: 3)}\\text{ L}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; V = \\mathbf{$volDisp$u3Tex} \\quad (= \\mathbf{${fmt(litres, maxDec: 3)}\\text{ litres}})',
        ]),
        steps: steps,
        canvasData: SolidVolumeCanvasData(
          totalSteps: steps.length,
          visualKind: SolidVolumeKind.cylinder,
          unit: u,
          dim1: r,
          dim2: h,
          fillFraction: fill,
          crossSectionArea: baseArea,
          totalVolume: actualVol,
          litresCapacity: litres,
          baseHighlightSteps: const [1],
          volumeHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'V = \\mathbf{$volDisp$u3Tex} \\quad | \\quad ${fmt(litres, maxDec: 3)}\\text{ litres}',
          card1Title: 'Base πr²',
          card1LaTeX: '$baseDisp$u2Tex',
          card2Title: 'Volume',
          card2LaTeX: '\\mathbf{$volDisp$u3Tex}',
          card3Title: 'Litres',
          card3LaTeX: '\\mathbf{${fmt(litres, maxDec: 3)}\\text{ L}}',
          bottomSummaryLaTeX:
          'V = \\mathbf{$volDisp$u3Tex} \\quad (${fmt(litres, maxDec: 3)}\\text{ L})',
        ),
      );
    }

    final double pi = _piVal(piMode == 2 ? 0 : piMode);
    final String piTex = _piTex(piMode == 2 ? 0 : piMode);

    if (variant == 1) {
      // Reverse Height h given V and r/d (Example 10)
      final double vol = _parsePos(p1Raw, 'Cylinder Volume V ($u³)');
      final double rawDim = _parsePos(
        p2Raw,
        useDiameter ? 'Base Diameter d ($u)' : 'Base Radius r ($u)',
      );
      final double r = useDiameter ? rawDim / 2.0 : rawDim;
      final double baseArea = pi * r * r;
      final double h = vol / baseArea;

      final List<SolidVolumeStep> steps = [
        SolidVolumeStep(
          stepNumber: 1,
          ruleUsed: 'Compute Circular Base Area πr²',
          title: 'Step 1: Find Base Area \$\\pi r^2 = $piTex \\times (${fmt(r)})^2 = ${fmt(baseArea)}$u2Tex\$!',
          description:
          '${useDiameter ? '• **Radius:** **\$r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.\n' : ''}'
              '• **Base Area:** **\$\\pi r^2 = $piTex \\times ${fmt(r * r)} = \\mathbf{${fmt(baseArea)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            '\\pi r^2 = $piTex \\times (${fmt(r)})^2 = \\mathbf{${fmt(baseArea)}$u2Tex}',
          ],
          isRuleRecall: true,
        ),
        SolidVolumeStep(
          stepNumber: 2,
          ruleUsed: 'Divide Volume V by Base Area πr² → Height h',
          title: 'Step 2: Isolate Height \$h = \\frac{V}{\\pi r^2} = \\frac{${fmt(vol)}}{${fmt(baseArea)}} = ${fmt(h)}$uTex\$!',
          description:
          '• **\$h = \\frac{${fmt(vol)}}{${fmt(baseArea)}} = \\mathbf{${fmt(h)}$uTex}\$** ✓!',
          mathLinesLaTeX: [
            'h = \\frac{${fmt(vol)}}{${fmt(baseArea)}} = \\mathbf{${fmt(h)}$uTex}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Reverse Cylinder Height: } V = ${fmt(vol)}$u3Tex, \\; r = ${fmt(r)}$uTex';
      return SolidVolumeResult(
        volMode: 1,
        ruleRecallTitle: 'Making Height h the Subject of V = πr²h: h = V ÷ (πr²)',
        ruleRecallBody: 'Divide the cylinder\'s volume by its circular base area **\$\\pi r^2\$**.',
        finalAnswersLaTeX: {
          'Base Area (πr²)': '${fmt(baseArea)}$u2Tex',
          'Cylinder Height (h)': '\\mathbf{${fmt(h)}$uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; h = \\mathbf{${fmt(h)}$uTex}']),
        steps: steps,
        canvasData: SolidVolumeCanvasData(
          totalSteps: steps.length,
          visualKind: SolidVolumeKind.cylinder,
          unit: u,
          dim1: r,
          dim2: h,
          crossSectionArea: baseArea,
          totalVolume: vol,
          litresCapacity: _toLitres(vol, u),
          baseHighlightSteps: const [1],
          heightHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'h = \\frac{${fmt(vol)}}{${fmt(baseArea)}} = \\mathbf{${fmt(h)}$uTex}',
          card1Title: 'Volume V',
          card1LaTeX: '${fmt(vol)}$u3Tex',
          card2Title: 'Base πr²',
          card2LaTeX: '${fmt(baseArea)}$u2Tex',
          card3Title: 'Height h',
          card3LaTeX: '\\mathbf{${fmt(h)}$uTex}',
          bottomSummaryLaTeX: 'h = \\mathbf{${fmt(h)}$uTex}',
        ),
      );
    }

    // Variant 2: Reverse Radius r given V and h (Ex. 18.2 #9b)
    final double vol = _parsePos(p1Raw, 'Cylinder Volume V ($u³)');
    final double h = _parsePos(p2Raw, 'Cylinder Height h ($u)');
    final double r2 = vol / (pi * h);
    final double r = math.sqrt(r2);

    final List<SolidVolumeStep> steps = [
      SolidVolumeStep(
        stepNumber: 1,
        ruleUsed: 'Isolate r² in V = πr²h → r² = V ÷ (πh)',
        title: 'Step 1: Compute \$r^2 = \\frac{${fmt(vol)}}{$piTex \\times ${fmt(h)}} = ${fmt(r2, maxDec: 4)}$u2Tex\$!',
        description:
        '• **\$r^2 = \\frac{V}{\\pi h} = \\frac{${fmt(vol)}}{$piTex \\times ${fmt(h)}} = \\mathbf{${fmt(r2, maxDec: 4)}$u2Tex}\$**.',
        mathLinesLaTeX: [
          'r^2 = \\frac{${fmt(vol)}}{$piTex \\times ${fmt(h)}} = \\mathbf{${fmt(r2, maxDec: 4)}$u2Tex}',
        ],
        isRuleRecall: true,
      ),
      SolidVolumeStep(
        stepNumber: 2,
        ruleUsed: 'Take Positive Square Root → Radius r',
        title: 'Step 2: Take Square Root → \$r = \\sqrt{${fmt(r2, maxDec: 4)}} = ${fmt(r)}$uTex\$!',
        description:
        '• **\$r = \\sqrt{${fmt(r2, maxDec: 4)}} = \\mathbf{${fmt(r)}$uTex}\$** (Diameter **\$d = ${fmt(2 * r)}$uTex\$**) ✓!',
        mathLinesLaTeX: [
          'r = \\sqrt{${fmt(r2, maxDec: 4)}} = \\mathbf{${fmt(r)}$uTex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Reverse Cylinder Radius: } V = ${fmt(vol)}$u3Tex, \\; h = ${fmt(h)}$uTex';
    return SolidVolumeResult(
      volMode: 1,
      ruleRecallTitle: 'Making Radius r the Subject of V = πr²h: r = √[V ÷ (πh)]',
      ruleRecallBody: 'Divide **\$V\$** by **\$\\pi h\$** first to isolate **\$r^2\$**, then take the positive square root!',
      finalAnswersLaTeX: {
        'Radius (r)': '\\mathbf{${fmt(r)}$uTex}',
        'Diameter (d)': '${fmt(2 * r)}$uTex',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; r = \\mathbf{${fmt(r)}$uTex}']),
      steps: steps,
      canvasData: SolidVolumeCanvasData(
        totalSteps: steps.length,
        visualKind: SolidVolumeKind.cylinder,
        unit: u,
        dim1: r,
        dim2: h,
        crossSectionArea: pi * r * r,
        totalVolume: vol,
        litresCapacity: _toLitres(vol, u),
        baseHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'r = \\sqrt{\\frac{${fmt(vol)}}{\\pi(${fmt(h)})}} = \\mathbf{${fmt(r)}$uTex}',
        card1Title: 'Volume V',
        card1LaTeX: '${fmt(vol)}$u3Tex',
        card2Title: 'r²',
        card2LaTeX: fmt(r2, maxDec: 2),
        card3Title: 'Radius r',
        card3LaTeX: '\\mathbf{${fmt(r)}$uTex}',
        bottomSummaryLaTeX: 'r = \\mathbf{${fmt(r)}$uTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: CONE & PYRAMID VOLUME STUDIO (Examples 13–14, Ex. 18.2 #1–#6)
  // ===========================================================================
  static SolidVolumeResult _solveConeAndPyramidVolume({
    required int variant, // 0=Cone (r/d & h), 1=Cone (r/d & slant l), 2=Cone (Base Area & h), 3=Reverse Cone, 4=Pyramid
    required int subVariant,
    required bool useDiameter,
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    String typoNote = '',
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final String u3Tex = '\\text{ $u}^3';

    // -------------------------------------------------------------------------
    // Variant 4: Square / Rectangular Pyramid (V = 1/3 × Base Area × h)
    // -------------------------------------------------------------------------
    if (variant == 4) {
      final double baseL = _parsePos(p1Raw, 'Base Length ($u)');
      final double baseW = _parseOpt(p2Raw, baseL);
      final double h = _parsePos(p3Raw, 'Perpendicular Height h ($u)');
      final double baseArea = baseL * baseW;
      final double vol = (1.0 / 3.0) * baseArea * h;

      final List<SolidVolumeStep> steps = [
        SolidVolumeStep(
          stepNumber: 1,
          ruleUsed: 'Base Area of Pyramid = Length × Breadth',
          title: 'Step 1: Compute Base Area → \$A_{\\text{base}} = ${fmt(baseL)} \\times ${fmt(baseW)} = ${fmt(baseArea)}$u2Tex\$!',
          description:
          '• **Base Area:** **\$${fmt(baseL)} \\times ${fmt(baseW)} = \\mathbf{${fmt(baseArea)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            'A_{\\text{base}} = ${fmt(baseL)} \\times ${fmt(baseW)} = \\mathbf{${fmt(baseArea)}$u2Tex}',
          ],
          isRuleRecall: true,
        ),
        SolidVolumeStep(
          stepNumber: 2,
          ruleUsed: 'Volume of Pyramid = ⅓ × Base Area × Perpendicular Height',
          title: 'Step 2: Multiply by \$\\frac{1}{3}\$ and Height \$h = ${fmt(h)}$uTex\$ → \$V = \\frac{1}{3} \\times ${fmt(baseArea)} \\times ${fmt(h)} = ${fmt(vol)}$u3Tex\$!',
          description:
          '• **\$V = \\frac{1}{3} \\times ${fmt(baseArea)} \\times ${fmt(h)} = \\frac{${fmt(baseArea * h)}}{3} = \\mathbf{${fmt(vol)}$u3Tex}\$** ✓!',
          mathLinesLaTeX: [
            'V = \\frac{1}{3} \\times ${fmt(baseArea)} \\times ${fmt(h)} = \\mathbf{${fmt(vol)}$u3Tex}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Volume of Pyramid: } \\text{Base} = ${fmt(baseL)} \\times ${fmt(baseW)}$uTex, \\; h = ${fmt(h)}$uTex';
      return SolidVolumeResult(
        volMode: 2,
        ruleRecallTitle: 'Volume of a Pyramid: V = ⅓ × Base Area × Perpendicular Height',
        ruleRecallBody:
        'Every pyramid (square, rectangular, or triangular base) holds **one-third** the volume of a prism with the same base and vertical height!',
        finalAnswersLaTeX: {
          'Base Area': '${fmt(baseArea)}$u2Tex',
          'Volume of Pyramid': '\\mathbf{${fmt(vol)}$u3Tex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; V = \\mathbf{${fmt(vol)}$u3Tex}']),
        steps: steps,
        canvasData: SolidVolumeCanvasData(
          totalSteps: steps.length,
          visualKind: SolidVolumeKind.pyramid,
          unit: u,
          dim1: baseL,
          dim2: baseW,
          dim3: h,
          crossSectionArea: baseArea,
          totalVolume: vol,
          litresCapacity: _toLitres(vol, u),
          baseHighlightSteps: const [1],
          volumeHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'V = \\frac{1}{3}(${fmt(baseArea)})(${fmt(h)}) = \\mathbf{${fmt(vol)}$u3Tex}',
          card1Title: 'Base Area',
          card1LaTeX: '${fmt(baseArea)}$u2Tex',
          card2Title: 'Height h',
          card2LaTeX: '${fmt(h)}$uTex',
          card3Title: 'Volume V',
          card3LaTeX: '\\mathbf{${fmt(vol)}$u3Tex}',
          bottomSummaryLaTeX: 'V = \\frac{1}{3}Ah = \\mathbf{${fmt(vol)}$u3Tex}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // Variant 2: Cone from Base Area A & Height h (Ex. 18.2 #2)
    // -------------------------------------------------------------------------
    if (variant == 2) {
      final double baseArea = _parsePos(p1Raw, 'Circular Base Area A ($u²)');
      final double h = _parsePos(p2Raw, 'Perpendicular Height h ($u)');
      final double vol = (1.0 / 3.0) * baseArea * h;
      final double estR = math.sqrt(baseArea / math.pi);

      final List<SolidVolumeStep> steps = [
        SolidVolumeStep(
          stepNumber: 1,
          ruleUsed: 'Direct Cone Volume Formula: V = ⅓ × Base Area × h',
          title: 'Step 1: Substitute Base Area \$A = ${fmt(baseArea)}$u2Tex\$ and Height \$h = ${fmt(h)}$uTex\$ Into \$V = \\frac{1}{3}Ah\$!',
          description:
          '• **Exam Shortcut:** Because **\$\\pi r^2 = ${fmt(baseArea)}$u2Tex\$** is already given, substitute it directly into **\$V = \\frac{1}{3}(\\pi r^2)h\$**:\n'
              '• **\$V = \\frac{1}{3} \\times ${fmt(baseArea)} \\times ${fmt(h)} = \\frac{${fmt(baseArea * h)}}{3} = \\mathbf{${fmt(vol)}$u3Tex}\$** ✓!',
          mathLinesLaTeX: [
            'V = \\frac{1}{3} \\times ${fmt(baseArea)} \\times ${fmt(h)} = \\mathbf{${fmt(vol)}$u3Tex}',
          ],
          isRuleRecall: true,
        ),
      ];

      final String hTex =
          '\\textbf{Cone Volume (Base Area Given): } A = ${fmt(baseArea)}$u2Tex, \\; h = ${fmt(h)}$uTex';
      return SolidVolumeResult(
        volMode: 2,
        ruleRecallTitle: 'Speed Shortcut: V = ⅓ × Base Area × Height',
        ruleRecallBody: 'When base area **\$\\pi r^2\$** is given directly, there is no need to solve for radius **\$r\$** first!',
        finalAnswersLaTeX: {
          'Base Area (πr²)': '${fmt(baseArea)}$u2Tex',
          'Volume of Cone': '\\mathbf{${fmt(vol)}$u3Tex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; V = \\mathbf{${fmt(vol)}$u3Tex}']),
        steps: steps,
        canvasData: SolidVolumeCanvasData(
          totalSteps: 1,
          visualKind: SolidVolumeKind.cone,
          unit: u,
          dim1: estR,
          dim2: h,
          dim3: math.sqrt(estR * estR + h * h),
          crossSectionArea: baseArea,
          totalVolume: vol,
          litresCapacity: _toLitres(vol, u),
          volumeHighlightSteps: const [1],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'V = \\frac{1}{3}(${fmt(baseArea)})(${fmt(h)}) = \\mathbf{${fmt(vol)}$u3Tex}',
          card1Title: 'Base Area',
          card1LaTeX: '${fmt(baseArea)}$u2Tex',
          card2Title: 'Height h',
          card2LaTeX: '${fmt(h)}$uTex',
          card3Title: 'Cone Volume',
          card3LaTeX: '\\mathbf{${fmt(vol)}$u3Tex}',
          bottomSummaryLaTeX: 'V = \\mathbf{${fmt(vol)}$u3Tex}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // Variant 3: Reverse Cone Radius r (subVariant 0) or Height h (subVariant 1)
    // -------------------------------------------------------------------------
    if (variant == 3) {
      final double pi = _piVal(piMode == 2 ? 0 : piMode);
      final String piTex = _piTex(piMode == 2 ? 0 : piMode);
      final double vol = _parsePos(p1Raw, 'Cone Volume V ($u³)');

      if (subVariant == 0) {
        // Find r given V & h (Ex. 18.2 #6 WAEC: V = 1848, h = 9 -> r = 14)
        final double h = _parsePos(p2Raw, 'Cone Height h ($u)');
        final double r2 = (3.0 * vol) / (pi * h);
        final double r = math.sqrt(r2);

        final List<SolidVolumeStep> steps = [
          SolidVolumeStep(
            stepNumber: 1,
            ruleUsed: 'Multiply Volume by 3 in V = ⅓ πr²h → πr²h = 3V',
            title: 'Step 1: Multiply Both Sides by 3 → \$3V = 3 \\times ${fmt(vol)} = ${fmt(3 * vol)}\$, Isolate \$r^2 = ${fmt(r2, maxDec: 4)}$u2Tex\$!',
            description:
            '• **Exam Guardrail:** Multiply by **3** FIRST so the **\$\\frac{1}{3}\$** clears cleanly!\n'
                '• **\$r^2 = \\frac{3V}{\\pi h} = \\frac{${fmt(3 * vol)}}{$piTex \\times ${fmt(h)}} = \\mathbf{${fmt(r2, maxDec: 4)}$u2Tex}\$**.',
            mathLinesLaTeX: [
              'r^2 = \\frac{3 \\times ${fmt(vol)}}{$piTex \\times ${fmt(h)}} = \\mathbf{${fmt(r2, maxDec: 4)}$u2Tex}',
            ],
            isRuleRecall: true,
          ),
          SolidVolumeStep(
            stepNumber: 2,
            ruleUsed: 'Take Positive Square Root → Radius r',
            title: 'Step 2: Take Square Root → \$r = \\sqrt{${fmt(r2, maxDec: 4)}} = ${fmt(r)}$uTex\$!',
            description:
            '• **\$r = \\sqrt{${fmt(r2, maxDec: 4)}} = \\mathbf{${fmt(r)}$uTex}\$** (Diameter **\$d = ${fmt(2 * r)}$uTex\$**) ✓!',
            mathLinesLaTeX: [
              'r = \\sqrt{${fmt(r2, maxDec: 4)}} = \\mathbf{${fmt(r)}$uTex}',
            ],
          ),
        ];

        final String hTex =
            '\\textbf{Reverse Cone Radius: } V = ${fmt(vol)}$u3Tex, \\; h = ${fmt(h)}$uTex';
        return SolidVolumeResult(
          volMode: 2,
          ruleRecallTitle: 'Making Radius r the Subject of Cone Volume: r = √[(3V) ÷ (πh)]',
          ruleRecallBody: 'Multiply **\$V\$** by **3** first (**\$3V = \\pi r^2 h\$**), divide by **\$\\pi h\$**, and take the square root!',
          finalAnswersLaTeX: {
            'Radius (r)': '\\mathbf{${fmt(r)}$uTex}',
            'Diameter (d)': '${fmt(2 * r)}$uTex',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; r = \\mathbf{${fmt(r)}$uTex}']),
          steps: steps,
          canvasData: SolidVolumeCanvasData(
            totalSteps: steps.length,
            visualKind: SolidVolumeKind.cone,
            unit: u,
            dim1: r,
            dim2: h,
            dim3: math.sqrt(r * r + h * h),
            crossSectionArea: pi * r * r,
            totalVolume: vol,
            litresCapacity: _toLitres(vol, u),
            baseHighlightSteps: const [2],
            headerLaTeX: hTex,
            subHeaderLaTeX: 'r = \\sqrt{\\frac{3(${fmt(vol)})}{\\pi(${fmt(h)})}} = \\mathbf{${fmt(r)}$uTex}',
            card1Title: '3V',
            card1LaTeX: '${fmt(3 * vol)}$u3Tex',
            card2Title: 'r²',
            card2LaTeX: fmt(r2, maxDec: 2),
            card3Title: 'Radius r',
            card3LaTeX: '\\mathbf{${fmt(r)}$uTex}',
            bottomSummaryLaTeX: 'r = \\mathbf{${fmt(r)}$uTex}',
          ),
        );
      }

      // subVariant 1: Find Height h given V and r/d
      final double rawDim = _parsePos(
        p2Raw,
        useDiameter ? 'Base Diameter d ($u)' : 'Base Radius r ($u)',
      );
      final double r = useDiameter ? rawDim / 2.0 : rawDim;
      final double baseArea = pi * r * r;
      final double h = (3.0 * vol) / baseArea;

      final List<SolidVolumeStep> steps = [
        SolidVolumeStep(
          stepNumber: 1,
          ruleUsed: 'Make Height h the Subject of V = ⅓ πr²h → h = (3V) ÷ (πr²)',
          title: 'Step 1: Compute \$3V = ${fmt(3 * vol)}\$ and Base Area \$\\pi r^2 = ${fmt(baseArea)}$u2Tex\$ → \$h = ${fmt(h)}$uTex\$!',
          description:
          '• **\$h = \\frac{3 \\times ${fmt(vol)}}{$piTex \\times (${fmt(r)})^2} = \\frac{${fmt(3 * vol)}}{${fmt(baseArea)}} = \\mathbf{${fmt(h)}$uTex}\$** ✓!',
          mathLinesLaTeX: [
            'h = \\frac{3 \\times ${fmt(vol)}}{${fmt(baseArea)}} = \\mathbf{${fmt(h)}$uTex}',
          ],
          isRuleRecall: true,
        ),
      ];

      final String hTex =
          '\\textbf{Reverse Cone Height: } V = ${fmt(vol)}$u3Tex, \\; r = ${fmt(r)}$uTex';
      return SolidVolumeResult(
        volMode: 2,
        ruleRecallTitle: 'Making Height h the Subject of Cone Volume: h = (3V) ÷ (πr²)',
        ruleRecallBody: 'Multiply **\$V\$** by **3** and divide by the circular base area **\$\\pi r^2\$**.',
        finalAnswersLaTeX: {
          'Base Area (πr²)': '${fmt(baseArea)}$u2Tex',
          'Cone Height (h)': '\\mathbf{${fmt(h)}$uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; h = \\mathbf{${fmt(h)}$uTex}']),
        steps: steps,
        canvasData: SolidVolumeCanvasData(
          totalSteps: 1,
          visualKind: SolidVolumeKind.cone,
          unit: u,
          dim1: r,
          dim2: h,
          dim3: math.sqrt(r * r + h * h),
          crossSectionArea: baseArea,
          totalVolume: vol,
          litresCapacity: _toLitres(vol, u),
          heightHighlightSteps: const [1],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'h = \\frac{3(${fmt(vol)})}{${fmt(baseArea)}} = \\mathbf{${fmt(h)}$uTex}',
          card1Title: '3V',
          card1LaTeX: '${fmt(3 * vol)}$u3Tex',
          card2Title: 'Base πr²',
          card2LaTeX: '${fmt(baseArea)}$u2Tex',
          card3Title: 'Height h',
          card3LaTeX: '\\mathbf{${fmt(h)}$uTex}',
          bottomSummaryLaTeX: 'h = \\mathbf{${fmt(h)}$uTex}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // Variants 0 & 1: Forward Cone Volume (0 = r/d & h, 1 = r/d & Slant Height l)
    // -------------------------------------------------------------------------
    final double rawDim = _parsePos(
      p1Raw,
      useDiameter ? 'Base Diameter d ($u)' : 'Base Radius r ($u)',
    );
    final double r = useDiameter ? rawDim / 2.0 : rawDim;
    final bool slantGiven = variant == 1;
    late double h;
    late double l;
    final double fill = slantGiven ? 1.0 : _parseOpt(p3Raw, 1.0);
    if (fill <= 0 || fill > 1.0 + 1e-6) {
      throw const FormatException('Fill fraction must be between 0 and 1 (e.g. 1 or 0.5).');
    }

    final List<SolidVolumeStep> steps = [];
    if (slantGiven) {
      l = _parsePos(p2Raw, 'Slant Height l ($u)');
      if (l <= r) {
        throw FormatException(
          'Slant height l (${fmt(l)} $u) must be strictly greater than base radius r (${fmt(r)} $u)!',
        );
      }
      h = math.sqrt(l * l - r * r);
      steps.add(SolidVolumeStep(
        stepNumber: 1,
        ruleUsed: 'Find Perpendicular Height h via Pythagoras: h = √(l² − r²)',
        title: 'Step 1: Derive Vertical Height \$h = \\sqrt{${fmt(l)}^2 - ${fmt(r)}^2} = ${fmt(h)}$uTex\$!',
        description:
        '• **Exam Guardrail:** Cone volume requires **perpendicular height \$h\$** — NEVER plug slant height **\$l\$** into **\$\\frac{1}{3}\\pi r^2 h\$**!\n'
            '• **\$h = \\sqrt{${fmt(l)}^2 - ${fmt(r)}^2} = \\sqrt{${fmt(l * l)} - ${fmt(r * r)}} = \\sqrt{${fmt(l * l - r * r)}} = \\mathbf{${fmt(h)}$uTex}\$**.',
        mathLinesLaTeX: [
          'h = \\sqrt{${fmt(l)}^2 - ${fmt(r)}^2} = \\mathbf{${fmt(h)}$uTex}',
        ],
        isRuleRecall: true,
      ));
    } else {
      h = _parsePos(p2Raw, 'Perpendicular Height h ($u)');
      l = math.sqrt(r * r + h * h);
      if (useDiameter) {
        steps.add(SolidVolumeStep(
          stepNumber: 1,
          ruleUsed: 'Convert Diameter to Radius: r = d ÷ 2',
          title: 'Step 1: Halve Diameter \$d = ${fmt(rawDim)}$uTex\$ → Radius \$r = \\frac{${fmt(rawDim)}}{2} = ${fmt(r)}$uTex\$!',
          description:
          '• **\$r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.',
          mathLinesLaTeX: ['r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}'],
          isRuleRecall: true,
        ));
      }
    }

    final double pi = _piVal(piMode);
    final double baseArea = pi * r * r;
    final double fullVol = (1.0 / 3.0) * baseArea * h;
    final double actualVol = fill * fullVol;
    final bool isPartial = (fill - 1.0).abs() > 1e-6;

    final String volDisp = _fmtPiQty(fill * (1.0 / 3.0) * r * r * h, piMode);
    final String baseDisp = _fmtPiQty(r * r, piMode);

    steps.add(SolidVolumeStep(
      stepNumber: steps.length + 1,
      ruleUsed: 'Volume of Cone = ⅓ πr²h',
      title: isPartial
          ? 'Step ${steps.length + 1}: Compute ${fmt(fill)} of Cone Volume → \$V = ${fmt(fill)} \\times \\frac{1}{3} \\times ${_piTex(piMode)} \\times (${fmt(r)})^2 \\times ${fmt(h)} = $volDisp$u3Tex\$!'
          : 'Step ${steps.length + 1}: Apply \$V = \\frac{1}{3}\\pi r^2 h\$ → \$V = \\frac{1}{3} \\times ${_piTex(piMode)} \\times (${fmt(r)})^2 \\times ${fmt(h)} = $volDisp$u3Tex\$!',
      description:
      '• **Base Area:** **\$\\pi r^2 = ${_piTex(piMode)} \\times ${fmt(r * r)} = $baseDisp$u2Tex\$**.\n'
          '• **Full Cone Volume:** **\$\\frac{1}{3} \\times $baseDisp \\times ${fmt(h)} = ${_fmtPiQty((1.0 / 3.0) * r * r * h, piMode)}$u3Tex\$**.\n'
          '${isPartial ? '• **Requested Fraction (${fmt(fill)}):** **\$V = \\mathbf{$volDisp$u3Tex}\$** ✓!' : '• **Volume of Cone:** **\$V = \\mathbf{$volDisp$u3Tex}\$** ✓!'}',
      mathLinesLaTeX: [
        'V = ${isPartial ? "${fmt(fill)} \\times " : ""}\\frac{1}{3} \\times ${_piTex(piMode)} \\times ${fmt(r)}^2 \\times ${fmt(h)} = \\mathbf{$volDisp$u3Tex}',
      ],
      isRuleRecall: steps.isEmpty,
    ));

    final String hTex =
        '\\textbf{Volume of Cone: } r = ${fmt(r)}$uTex, \\; h = ${fmt(h)}$uTex${isPartial ? ", \\; \\text{Fill} = ${fmt(fill)}" : ""}';
    return SolidVolumeResult(
      volMode: 2,
      ruleRecallTitle: 'Volume of a Cone: V = ⅓ πr²h (Requires Perpendicular Height h!)',
      ruleRecallBody:
      'A cone holds **one-third** the volume of a cylinder with the same base and height (**\$V = \\frac{1}{3}\\pi r^2 h\$**). If slant height **\$l\$** is given, find **\$h = \\sqrt{l^2 - r^2}\$** first!',
      typoNotice: typoNote,
      finalAnswersLaTeX: {
        'Base Radius (r)': '${fmt(r)}$uTex',
        'Perpendicular Height (h)': '${fmt(h)}$uTex',
        'Volume of Cone': '\\mathbf{$volDisp$u3Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; V = \\mathbf{$volDisp$u3Tex}']),
      steps: steps,
      canvasData: SolidVolumeCanvasData(
        totalSteps: steps.length,
        visualKind: SolidVolumeKind.cone,
        unit: u,
        dim1: r,
        dim2: h,
        dim3: l,
        fillFraction: fill,
        crossSectionArea: baseArea,
        totalVolume: actualVol,
        litresCapacity: _toLitres(actualVol, u),
        heightHighlightSteps: slantGiven ? const [1] : const [],
        volumeHighlightSteps: [steps.length],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'V = \\mathbf{$volDisp$u3Tex}',
        card1Title: 'Radius r',
        card1LaTeX: '${fmt(r)}$uTex',
        card2Title: 'Height h',
        card2LaTeX: '${fmt(h)}$uTex',
        card3Title: 'Volume V',
        card3LaTeX: '\\mathbf{$volDisp$u3Tex}',
        bottomSummaryLaTeX: 'V = \\frac{1}{3}\\pi r^2 h = \\mathbf{$volDisp$u3Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: LIQUID-TRANSFER & MELTING CONSERVATION SOLVER (Rev. Ex. 18 #4)
  // ===========================================================================
  static SolidVolumeResult _solveLiquidTransfer({
    required int variant, // 0=Cyl -> Cyl, 1=Cone -> Cyl, 2=Cyl -> Cone
    required bool useDiameter,
    required String u,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final double rawR1 = _parsePos(
      p1Raw,
      useDiameter ? 'Container 1 Diameter d₁ ($u)' : 'Container 1 Radius r₁ ($u)',
    );
    final double h1 = _parsePos(p2Raw, 'Container 1 Height h₁ ($u)');
    final double rawR2 = _parsePos(
      p3Raw,
      useDiameter ? 'Container 2 Diameter d₂ ($u)' : 'Container 2 Radius r₂ ($u)',
    );

    final double r1 = useDiameter ? rawR1 / 2.0 : rawR1;
    final double r2 = useDiameter ? rawR2 / 2.0 : rawR2;

    final bool fromCone = variant == 1;
    final bool toCone = variant == 2;
    final double f1 = fromCone ? (1.0 / 3.0) : 1.0;
    final double f2 = toCone ? (1.0 / 3.0) : 1.0;

    // f1 * pi * r1^2 * h1 = f2 * pi * r2^2 * h2  =>  h2 = (f1 * r1^2 * h1) / (f2 * r2^2)
    final double h2 = (f1 * r1 * r1 * h1) / (f2 * r2 * r2);
    final double volExact = f1 * math.pi * r1 * r1 * h1;

    final String c1Name = fromCone ? 'Cone' : 'Cylinder';
    final String c2Name = toCone ? 'Cone' : 'Cylinder';
    final String lhsFormula = fromCone ? '\\frac{1}{3}\\pi r_1^2 h_1' : '\\pi r_1^2 h_1';
    final String rhsFormula = toCone ? '\\frac{1}{3}\\pi r_2^2 h_2' : '\\pi r_2^2 h_2';

    final List<SolidVolumeStep> steps = [
      SolidVolumeStep(
        stepNumber: 1,
        ruleUsed: 'Conservation of Volume: Volume in Container 1 = Volume in Container 2',
        title: 'Step 1: Equate Volumes ($lhsFormula = $rhsFormula) & Cancel \$\\pi\$ on Both Sides!',
        description:
        '${useDiameter ? '• Convert diameters to radii: **\$r_1 = ${fmt(r1)}$uTex\$**, **\$r_2 = ${fmt(r2)}$uTex\$**.\n' : ''}'
            '• When liquid is poured (or metal recast) without spilling, **\$V_1 = V_2\$**:\n'
            '• **\$$lhsFormula = $rhsFormula\$** — notice **\$\\pi\$** cancels immediately without needing **\$\\frac{22}{7}\$**!',
        mathLinesLaTeX: [
          '$lhsFormula = $rhsFormula',
        ],
        isRuleRecall: true,
      ),
      SolidVolumeStep(
        stepNumber: 2,
        ruleUsed: 'Substitute r₁ = ${fmt(r1)}, h₁ = ${fmt(h1)}, r₂ = ${fmt(r2)} & Solve for h₂',
        title: 'Step 2: Solve for New Height \$h_2 = \\frac{${fromCone ? "\\frac{1}{3} \\times " : ""}${fmt(r1)}^2 \\times ${fmt(h1)}}{${toCone ? "\\frac{1}{3} \\times " : ""}${fmt(r2)}^2} = ${fmt(h2)}$uTex\$!',
        description:
        '• Substitute **\$r_1^2 = ${fmt(r1 * r1)}\$**, **\$h_1 = ${fmt(h1)}\$**, and **\$r_2^2 = ${fmt(r2 * r2)}\$**:\n'
            '• **\$h_2 = \\frac{${fmt(f1 * r1 * r1 * h1)}}{${fmt(f2 * r2 * r2)}} = \\mathbf{${fmt(h2)}$uTex}\$** ✓!',
        mathLinesLaTeX: [
          'h_2 = \\frac{${fmt(f1 * r1 * r1 * h1)}}{${fmt(f2 * r2 * r2)}} = \\mathbf{${fmt(h2)}$uTex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Liquid Transfer ($c1Name → $c2Name): } h_2 = \\mathbf{${fmt(h2)}$uTex}';
    return SolidVolumeResult(
      volMode: 3,
      ruleRecallTitle: 'Conservation of Volume Speed Trick: Cancel π Before Multiplying!',
      ruleRecallBody:
      'When pouring liquid from one circular container to another, **\$\\pi\$** appears on **both sides** of **\$V_1 = V_2\$** and cancels out cleanly!',
      finalAnswersLaTeX: {
        '$c1Name Dimensions': 'r_1 = ${fmt(r1)}$uTex, \\; h_1 = ${fmt(h1)}$uTex',
        '$c2Name Radius': 'r_2 = ${fmt(r2)}$uTex',
        'New Height (h₂)': '\\mathbf{${fmt(h2)}$uTex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; h_2 = \\mathbf{${fmt(h2)}$uTex}']),
      steps: steps,
      canvasData: SolidVolumeCanvasData(
        totalSteps: steps.length,
        visualKind: SolidVolumeKind.liquidTransfer,
        unit: u,
        dim1: r1,
        dim2: h1,
        dim4: r2,
        secondHeightVal: h2,
        transferFromCone: fromCone,
        transferToCone: toCone,
        totalVolume: volExact,
        litresCapacity: _toLitres(volExact, u),
        heightHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'V_1 = V_2 \\implies h_2 = \\mathbf{${fmt(h2)}$uTex}',
        card1Title: '$c1Name (r₁, h₁)',
        card1LaTeX: '${fmt(r1)}, \\; ${fmt(h1)}',
        card2Title: '$c2Name r₂',
        card2LaTeX: '${fmt(r2)}$uTex',
        card3Title: 'New Height h₂',
        card3LaTeX: '\\mathbf{${fmt(h2)}$uTex}',
        bottomSummaryLaTeX:
        '\\text{Conserved Volume } V_1 = V_2 \\implies h_2 = \\mathbf{${fmt(h2)}$uTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: 1/3 VOLUME RATIO COMPARISON LAB (Cylinder vs. Cone)
  // ===========================================================================
  static SolidVolumeResult _solveRatioComparisonLab({
    required bool useDiameter,
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u3Tex = '\\text{ $u}^3';
    final double rawDim = _parseOpt(p1Raw, 7.0);
    final double h = _parseOpt(p2Raw, 12.0);
    final double r = useDiameter ? rawDim / 2.0 : rawDim;

    final double pi = _piVal(piMode);
    final double cylVol = pi * r * r * h;
    final double coneVol = cylVol / 3.0;

    final String cylDisp = _fmtPiQty(r * r * h, piMode);
    final String coneDisp = _fmtPiQty((1.0 / 3.0) * r * r * h, piMode);

    final List<SolidVolumeStep> steps = [
      SolidVolumeStep(
        stepNumber: 1,
        ruleUsed: 'Exact 3 : 1 Volume Relationship (Same Base Radius r & Height h)',
        title: 'Step 1: Compare Cylinder Volume (\$\\pi r^2 h = $cylDisp$u3Tex\$) with Cone Volume (\$\\frac{1}{3}\\pi r^2 h = $coneDisp$u3Tex\$)!',
        description:
        '• **Cylinder Volume:** **\$V_{\\text{cyl}} = \\pi r^2 h = \\mathbf{$cylDisp$u3Tex}\$**.\n'
            '• **Cone Volume (Exact ⅓):** **\$V_{\\text{cone}} = \\frac{1}{3}\\pi r^2 h = \\frac{$cylDisp}{3} = \\mathbf{$coneDisp$u3Tex}\$**.\n'
            '• It takes **3 full cones** of water to fill **1 cylinder** of the exact same radius and perpendicular height!',
        mathLinesLaTeX: [
          'V_{\\text{cylinder}} = \\pi r^2 h = \\mathbf{$cylDisp$u3Tex}',
          'V_{\\text{cone}} = \\frac{1}{3}\\pi r^2 h = \\mathbf{$coneDisp$u3Tex} \\quad (\\text{Ratio } = 3 : 1)',
        ],
        isRuleRecall: true,
      ),
    ];

    final String hTex =
        '\\textbf{1/3 Volume Ratio Lab: } r = ${fmt(r)}$uTex, \\; h = ${fmt(h)}$uTex';
    return SolidVolumeResult(
      volMode: 4,
      ruleRecallTitle: 'Why Cone & Pyramid Volumes Always Have the Factor ⅓ (NOT ½!)',
      ruleRecallBody:
      'Whether circular (**Cylinder vs. Cone**) or polygonal (**Prism vs. Pyramid**), tapering straight up to an apex divides the volume by **3**: **\$V_{\\text{tapered}} = \\frac{1}{3} V_{\\text{uniform}}\$**!',
      finalAnswersLaTeX: {
        'Cylinder Volume (πr²h)': '\\mathbf{$cylDisp$u3Tex}',
        'Cone Volume (⅓ πr²h)': '\\mathbf{$coneDisp$u3Tex}',
        'Exact Ratio': '\\mathbf{3 : 1}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'V_{\\text{cone}} = \\frac{1}{3} V_{\\text{cylinder}} = \\mathbf{$coneDisp$u3Tex}',
      ]),
      steps: steps,
      canvasData: SolidVolumeCanvasData(
        totalSteps: 1,
        visualKind: SolidVolumeKind.ratioComparison,
        unit: u,
        dim1: r,
        dim2: h,
        crossSectionArea: pi * r * r,
        totalVolume: cylVol,
        litresCapacity: _toLitres(coneVol, u),
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'V_{\\text{cylinder}} = $cylDisp$u3Tex \\quad = \\quad 3 \\times V_{\\text{cone}} \\; ($coneDisp$u3Tex)',
        card1Title: 'Cylinder πr²h',
        card1LaTeX: '$cylDisp$u3Tex',
        card2Title: 'Cone ⅓πr²h',
        card2LaTeX: '\\mathbf{$coneDisp$u3Tex}',
        card3Title: 'Ratio',
        card3LaTeX: '\\mathbf{3 : 1}',
        bottomSummaryLaTeX:
        '\\text{3 Cones} = \\text{1 Cylinder} \\implies V_{\\text{cone}} = \\mathbf{\\frac{1}{3}\\pi r^2 h}',
      ),
    );
  }
}