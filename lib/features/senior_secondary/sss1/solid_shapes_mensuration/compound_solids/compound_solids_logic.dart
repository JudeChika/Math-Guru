import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'compound_solids_models.dart';

class CompoundSolidsLogic {
  static const List<String> units = ['cm', 'm', 'mm'];

  // ===========================================================================
  // CURATED SS1 & WAEC COMPOUND SHAPES PRESETS (Zero textbook page numbers!)
  // ===========================================================================
  static const List<CompoundSolidPreset> examPresets = [
    // Mode 0: Cone + Cylinder Composite (Hut, Tent, Silo & Bullet)
    CompoundSolidPreset(
      chipLabel: "Silo (Exact π): r = 10 cm, h_cyl = 30, h_cone = 15 → 50π(√13 + 14)",
      compMode: 0,
      variant: 1,
      piMode: 2,
      unit: 'cm',
      p1: "10",
      p2: "30",
      p3: "15",
      typoNote:
      'Print-Slip Notice: In Example 17, the textbook prints "5500π(√13 + 14)" on the final line instead of 50π(√13 + 14) cm² (since 50π√13 + 700π = 50π(√13 + 14)).',
    ),
    CompoundSolidPreset(
      chipLabel: "Bullet Solid: Diam = 1 cm, Cyl = 3 cm, Cone = 1.5 cm → 12.7 cm²",
      compMode: 0,
      variant: 1,
      useDiameter: true,
      piMode: 0,
      unit: 'cm',
      p1: "1",
      p2: "3",
      p3: "1.5",
    ),
    CompoundSolidPreset(
      chipLabel: "Composite Volume: Diam = 25 cm, Cyl = 30 cm, Cone = 15 cm → 17,187.5 cm³",
      compMode: 0,
      variant: 1,
      useDiameter: true,
      piMode: 0,
      unit: 'cm',
      p1: "25",
      p2: "30",
      p3: "15",
    ),
    CompoundSolidPreset(
      chipLabel: "Military Tent (Open Floor): Diam = 6 m, Cyl = 4 m, Cone = 3 m → 115.43 m²",
      compMode: 0,
      variant: 0,
      useDiameter: true,
      piMode: 0,
      unit: 'm',
      p1: "6",
      p2: "4",
      p3: "3",
    ),

    // Mode 1: Cylinder + Hemisphere(s) (Bowl Dome & Drug Capsule)
    CompoundSolidPreset(
      chipLabel: "WAEC Bowl Dome: r = 7 cm, h_cyl = 10 cm → SA = 902 cm², V = 2,258.67 cm³",
      compMode: 1,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "7",
      p2: "10",
    ),
    CompoundSolidPreset(
      chipLabel: "Drug Capsule: Diam = 3 cm, Cyl Length = 5 cm → SA = 75.43 cm²",
      compMode: 1,
      variant: 1,
      subVariant: 0,
      useDiameter: true,
      piMode: 0,
      unit: 'cm',
      p1: "3",
      p2: "5",
    ),

    // Mode 2: Double-Sharpened Pencil (Cylinder + 2 Cones)
    CompoundSolidPreset(
      chipLabel: "Double-Sharpened Pencil: Diam = 1 cm, Shaft = 10 cm, Tips = 3 cm → 40.99 cm²",
      compMode: 2,
      useDiameter: true,
      piMode: 0,
      unit: 'cm',
      p1: "1",
      p2: "10",
      p3: "3",
    ),

    // Mode 3: Stepped L-Prism & Cylindrical Wedge
    CompoundSolidPreset(
      chipLabel: "Stepped L-Prism: W = 8, H = 10, Step h = 6, Step w = 6, Depth = 4 → 304 cm³",
      compMode: 3,
      variant: 0,
      unit: 'cm',
      p1: "8",
      p2: "10",
      p3: "6",
      p4: "6",
      p5: "4",
    ),
    CompoundSolidPreset(
      chipLabel: "WAEC Cylindrical Wedge: r = 7 cm, h = 15 cm, θ = 120° → V = 770 cm³",
      compMode: 3,
      variant: 1,
      piMode: 0,
      unit: 'cm',
      p1: "7",
      p2: "15",
      p3: "120",
      typoNote:
      'Textbook Discrepancy Notice: Revision Exercise 18 #20 labels the wedge angle as 120° (which gives V = 770 cm³ and TSA = 522.7 cm²), whereas the back-of-book answer key prints 1 540 cm³ and 855.33 cm² (which correspond to the 240° reflex complement).',
    ),

    // Mode 4: Compound 2D Semicircular & Square Cut-Outs
    CompoundSolidPreset(
      chipLabel: "WAEC Joined Semicircles: Big R = 7 cm, Small r = 3.5 cm → 96.25 cm²",
      compMode: 4,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "7",
      p2: "3.5",
    ),
    CompoundSolidPreset(
      chipLabel: "WAEC Arch Window: Semicircle r = 35 cm, Rect h = 50 cm → 5,425 cm²",
      compMode: 4,
      variant: 1,
      piMode: 0,
      unit: 'cm',
      p1: "35",
      p2: "50",
    ),
    CompoundSolidPreset(
      chipLabel: "Square Cut-Out: Square 10 cm, Inscribed Circle r = 4 cm → 65.58 cm²",
      compMode: 4,
      variant: 2,
      piMode: 0,
      unit: 'cm',
      p1: "10",
      p2: "4",
      p3: "360",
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
    final RegExp symReg = RegExp(r'(°|→|≈|½|⅓|⅔|−|×|÷|=|≠|≤|≥|²|³|√|π|θ)');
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
          case '⅔':
            out.write('\\frac{2}{3}');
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

  static List<String> _buildProtocol(
      String headerTex,
      List<CompoundSolidStep> steps,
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
  static CompoundSolidResult solve({
    required int compMode,
    int variant = 0,
    int subVariant = 0,
    bool useDiameter = false,
    int piMode = 0,
    String unit = 'cm',
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    String p5Raw = '',
    String typoNote = '',
  }) {
    try {
      switch (compMode) {
        case 0:
          return _solveConeOnCylinder(
            closedBase: variant == 1,
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            radRaw: p1Raw,
            hCylRaw: p2Raw,
            hConeRaw: p3Raw,
            typoNote: typoNote,
          );
        case 1:
          return _solveHemisphereCylinder(
            isCapsule: variant == 1,
            totalLenGiven: subVariant == 1,
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            radRaw: p1Raw,
            lenRaw: p2Raw,
          );
        case 2:
          return _solveDoubleConePencil(
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            radRaw: p1Raw,
            hCylRaw: p2Raw,
            hConeRaw: p3Raw,
          );
        case 3:
          return _solveLPrismOrWedge(
            isWedge: variant == 1,
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
            p5Raw: p5Raw,
            typoNote: typoNote,
          );
        case 4:
          return _solveCompound2D(
            variant: variant.clamp(0, 2),
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        default:
          return CompoundSolidResult.error(
            compMode: compMode,
            message: 'Unknown Compound Shapes mode.',
          );
      }
    } catch (e) {
      return CompoundSolidResult.error(
        compMode: compMode,
        message: e is FormatException
            ? e.message
            : 'Please check your compound shape dimensions and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: CONE + CYLINDER COMPOSITE (Hut, Tent, Silo & Bullet — Example 17)
  // ===========================================================================
  static CompoundSolidResult _solveConeOnCylinder({
    required bool closedBase, // false = open floor (tent/hut), true = closed base (silo/bullet)
    required bool useDiameter,
    required int piMode,
    required String u,
    required String radRaw,
    required String hCylRaw,
    required String hConeRaw,
    String typoNote = '',
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final String u3Tex = '\\text{ $u}^3';

    final double rawDim = _parsePos(
      radRaw,
      useDiameter ? 'Base Diameter d ($u)' : 'Base Radius r ($u)',
    );
    final double hCyl = _parsePos(hCylRaw, 'Cylinder Height h_cyl ($u)');
    final double hCone = _parsePos(hConeRaw, 'Cone Height h_cone ($u)');
    final double r = useDiameter ? rawDim / 2.0 : rawDim;

    final double l = math.sqrt(r * r + hCone * hCone);
    final double pi = _piVal(piMode);

    final double coneCSACoeff = r * l;
    final double cylWallCoeff = 2.0 * r * hCyl;
    final double baseCoeff = closedBase ? (r * r) : 0.0;
    final double totalSACoeff = coneCSACoeff + cylWallCoeff + baseCoeff;

    final double coneVolCoeff = (1.0 / 3.0) * r * r * hCone;
    final double cylVolCoeff = r * r * hCyl;
    final double totalVolCoeff = coneVolCoeff + cylVolCoeff;

    final double totalSA = totalSACoeff * pi;
    final double totalVol = totalVolCoeff * pi;

    final String coneCSADisp = _fmtPiQty(coneCSACoeff, piMode);
    final String cylSADisp = _fmtPiQty(cylWallCoeff + baseCoeff, piMode);
    final String totalSADisp = _fmtPiQty(totalSACoeff, piMode);
    final String totalVolDisp = _fmtPiQty(totalVolCoeff, piMode);

    final List<CompoundSolidStep> steps = [
      CompoundSolidStep(
        stepNumber: 1,
        ruleUsed: 'Find Cone Slant Height l via Pythagoras: l = √(r² + h_cone²)',
        title: 'Step 1: ${useDiameter ? "Halve Diameter d = ${fmt(rawDim)} → r = ${fmt(r)}, Then " : ""}Find Cone Slant Height \$l = \\sqrt{${fmt(r)}^2 + ${fmt(hCone)}^2} = ${fmt(l)}$uTex\$!',
        description:
        '${useDiameter ? '• **Convert Diameter to Radius:** **\$r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.\n' : ''}'
            '• **Cone Slant Height:** **\$l = \\sqrt{${fmt(r)}^2 + ${fmt(hCone)}^2} = \\sqrt{${fmt(r * r)} + ${fmt(hCone * hCone)}} = \\sqrt{${fmt(r * r + hCone * hCone)}} = \\mathbf{${fmt(l)}$uTex}\$**.',
        mathLinesLaTeX: [
          if (useDiameter) 'r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}',
          'l = \\sqrt{${fmt(r)}^2 + ${fmt(hCone)}^2} = \\sqrt{${fmt(r * r + hCone * hCone)}} = \\mathbf{${fmt(l)}$uTex}',
        ],
        isRuleRecall: true,
      ),
      CompoundSolidStep(
        stepNumber: 2,
        ruleUsed: 'Sum ONLY Exposed Exterior Surfaces (Exclude Internal Join Circle!)',
        title: 'Step 2: Add Conical Roof (\$\\pi r l = $coneCSADisp$u2Tex\$) + Cylinder (\$${closedBase ? "2\\pi r h + \\pi r^2" : "2\\pi r h"} = $cylSADisp$u2Tex\$) → \$\\text{SA} = $totalSADisp$u2Tex\$!',
        description:
        '• **Exam Guardrail:** The circular join where the cone sits on the cylinder is **hidden inside** — NEVER include it in Surface Area!\n'
            '• **Conical Roof:** **\$\\pi r l = ${_piTex(piMode)} \\times ${fmt(r)} \\times ${fmt(l)} = $coneCSADisp$u2Tex\$**.\n'
            '• **Cylinder (${closedBase ? "Wall + Closed Floor" : "Curved Wall Only"}):** **\$$cylSADisp$u2Tex\$**.\n'
            '• **Total Exposed Surface Area:** **\$\\text{SA} = $coneCSADisp + $cylSADisp = \\mathbf{$totalSADisp$u2Tex}\$**.',
        mathLinesLaTeX: [
          '\\text{SA} = $coneCSADisp + $cylSADisp = \\mathbf{$totalSADisp$u2Tex}',
        ],
      ),
      CompoundSolidStep(
        stepNumber: 3,
        ruleUsed: 'Total Volume = Cone Volume (⅓ πr²h_cone) + Cylinder Volume (πr²h_cyl)',
        title: 'Step 3: Add Both Volumes → \$V = \\frac{1}{3}\\pi r^2(${fmt(hCone)}) + \\pi r^2(${fmt(hCyl)}) = $totalVolDisp$u3Tex\$!',
        description:
        '• **Conical Top Volume:** **\$\\frac{1}{3}\\pi(${fmt(r)})^2(${fmt(hCone)}) = ${_fmtPiQty(coneVolCoeff, piMode)}$u3Tex\$**.\n'
            '• **Cylindrical Body Volume:** **\$\\pi(${fmt(r)})^2(${fmt(hCyl)}) = ${_fmtPiQty(cylVolCoeff, piMode)}$u3Tex\$**.\n'
            '• **Total Composite Volume:** **\$V = \\mathbf{$totalVolDisp$u3Tex}\$** ✓!',
        mathLinesLaTeX: [
          'V = ${_fmtPiQty(coneVolCoeff, piMode)} + ${_fmtPiQty(cylVolCoeff, piMode)} = \\mathbf{$totalVolDisp$u3Tex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Cone + Cylinder (${closedBase ? "Closed Base" : "Open Floor"}): } r = ${fmt(r)}, \\; h_{\\text{cyl}} = ${fmt(hCyl)}, \\; h_{\\text{cone}} = ${fmt(hCone)}$uTex';
    return CompoundSolidResult(
      compMode: 0,
      ruleRecallTitle: 'Compound Surface Area Guardrail: Count ONLY Exposed Outer Faces!',
      ruleRecallBody:
      'When two solids are joined face-to-face, their **shared internal circle disappears** from the outside! For a cone on a cylinder: **\$\\text{SA} = \\pi r l + 2\\pi r h_{\\text{cyl}} + [\\pi r^2\\text{ if closed base}]\$**.',
      typoNotice: typoNote,
      finalAnswersLaTeX: {
        'Cone Slant Height (l)': '${fmt(l)}$uTex',
        'Exposed Surface Area': '\\mathbf{$totalSADisp$u2Tex}',
        'Total Volume': '\\mathbf{$totalVolDisp$u3Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{SA} = \\mathbf{$totalSADisp$u2Tex}, \\qquad V = \\mathbf{$totalVolDisp$u3Tex}',
      ]),
      steps: steps,
      canvasData: CompoundSolidCanvasData(
        totalSteps: steps.length,
        visualKind: CompoundVisualKind.coneOnCylinder,
        unit: u,
        radiusOrWidth: r,
        height1: hCyl,
        height2: hCone,
        slantOrExtra: l,
        closedBase: closedBase,
        surfaceAreaVal: totalSA,
        volumeVal: totalVol,
        part1HighlightSteps: const [1, 2],
        part2HighlightSteps: const [2],
        totalHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{SA} = \\mathbf{$totalSADisp$u2Tex} \\quad | \\quad V = \\mathbf{$totalVolDisp$u3Tex}',
        card1Title: 'Slant Height l',
        card1LaTeX: '${fmt(l)}$uTex',
        card2Title: 'Surface Area',
        card2LaTeX: '\\mathbf{$totalSADisp$u2Tex}',
        card3Title: 'Total Volume',
        card3LaTeX: '\\mathbf{$totalVolDisp$u3Tex}',
        bottomSummaryLaTeX:
        '\\text{SA} = \\mathbf{$totalSADisp$u2Tex}, \\quad V = \\mathbf{$totalVolDisp$u3Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: CYLINDER + HEMISPHERE(S) (Bowl Dome & Drug Capsule — Ex. 18.4 #5, #8)
  // ===========================================================================
  static CompoundSolidResult _solveHemisphereCylinder({
    required bool isCapsule, // false = 1 hemisphere (dome), true = 2 hemispheres (capsule)
    required bool totalLenGiven, // for capsule: true if total length L given (h_cyl = L - 2r)
    required bool useDiameter,
    required int piMode,
    required String u,
    required String radRaw,
    required String lenRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final String u3Tex = '\\text{ $u}^3';

    final double rawDim = _parsePos(
      radRaw,
      useDiameter ? 'Diameter d ($u)' : 'Radius r ($u)',
    );
    final double r = useDiameter ? rawDim / 2.0 : rawDim;
    final double rawLen = _parsePos(
      lenRaw,
      (isCapsule && totalLenGiven)
          ? 'Total Capsule Length L ($u)'
          : 'Cylindrical Height h_cyl ($u)',
    );

    late double hCyl;
    if (isCapsule && totalLenGiven) {
      if (rawLen <= 2.0 * r) {
        throw FormatException(
          'Total capsule length L (${fmt(rawLen)} $u) must exceed the two hemispherical caps 2r (${fmt(2 * r)} $u)!',
        );
      }
      hCyl = rawLen - 2.0 * r;
    } else {
      hCyl = rawLen;
    }

    final double pi = _piVal(piMode);
    // 1 hemisphere on closed cylinder: base circle (πr²) + cyl wall (2πrh) + hemi dome (2πr²) = 3πr² + 2πrh
    // 2 hemispheres (capsule): cyl wall (2πrh) + 2 hemispheres (4πr²)
    final double hemiSACoeff = isCapsule ? (4.0 * r * r) : (2.0 * r * r);
    final double cylSACoeff = isCapsule ? (2.0 * r * hCyl) : (2.0 * r * hCyl + r * r);
    final double totalSACoeff = hemiSACoeff + cylSACoeff;

    final double hemiVolCoeff =
    isCapsule ? ((4.0 / 3.0) * r * r * r) : ((2.0 / 3.0) * r * r * r);
    final double cylVolCoeff = r * r * hCyl;
    final double totalVolCoeff = hemiVolCoeff + cylVolCoeff;

    final String saDisp = _fmtPiQty(totalSACoeff, piMode);
    final String volDisp = _fmtPiQty(totalVolCoeff, piMode);

    final List<CompoundSolidStep> steps = [
      CompoundSolidStep(
        stepNumber: 1,
        ruleUsed: isCapsule
            ? '2 Hemispheres = 1 Full Sphere (SA = 4πr², V = 4/3 πr³)'
            : 'Hemisphere Dome (Curved SA = 2πr², V = 2/3 πr³)',
        title: isCapsule
            ? 'Step 1: Combine Both Hemispherical Caps Into 1 Sphere → \$\\text{SA}_{\\text{caps}} = 4\\pi r^2 = ${_fmtPiQty(hemiSACoeff, piMode)}$u2Tex\$!'
            : 'Step 1: Compute Hemispherical Dome Curved Area → \$2\\pi r^2 = 2 \\times ${_piTex(piMode)} \\times (${fmt(r)})^2 = ${_fmtPiQty(hemiSACoeff, piMode)}$u2Tex\$!',
        description:
        '${useDiameter ? '• **Radius:** **\$r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.\n' : ''}'
            '${(isCapsule && totalLenGiven) ? '• **Cylindrical Middle Length:** **\$h_{\\text{cyl}} = L - 2r = ${fmt(rawLen)} - ${fmt(2 * r)} = \\mathbf{${fmt(hCyl)}$uTex}\$**.\n' : ''}'
            '• ${isCapsule ? 'Two hemispheres of radius **\$r = ${fmt(r)}$uTex\$** form one full sphere of exposed surface **\$4\\pi r^2 = \\mathbf{${_fmtPiQty(hemiSACoeff, piMode)}$u2Tex}\$**.' : 'The open hemispherical dome has curved surface area **\$2\\pi r^2 = \\mathbf{${_fmtPiQty(hemiSACoeff, piMode)}$u2Tex}\$**.'}',
        mathLinesLaTeX: [
          if (isCapsule && totalLenGiven)
            'h_{\\text{cyl}} = ${fmt(rawLen)} - 2(${fmt(r)}) = \\mathbf{${fmt(hCyl)}$uTex}',
          isCapsule
              ? '\\text{SA}_{\\text{2 hemi}} = 4\\pi r^2 = \\mathbf{${_fmtPiQty(hemiSACoeff, piMode)}$u2Tex}'
              : '\\text{SA}_{\\text{hemi}} = 2\\pi r^2 = \\mathbf{${_fmtPiQty(hemiSACoeff, piMode)}$u2Tex}',
        ],
        isRuleRecall: true,
      ),
      CompoundSolidStep(
        stepNumber: 2,
        ruleUsed: 'Add Exposed Cylindrical Surface → Total Surface Area',
        title: isCapsule
            ? 'Step 2: Add Cylinder Wall (\$2\\pi r h = ${_fmtPiQty(cylSACoeff, piMode)}$u2Tex\$) → \$\\text{TSA} = $saDisp$u2Tex\$!'
            : 'Step 2: Add Cylinder Wall + Base Circle (\$2\\pi r h + \\pi r^2 = ${_fmtPiQty(cylSACoeff, piMode)}$u2Tex\$) → \$\\text{TSA} = $saDisp$u2Tex\$!',
        description: isCapsule
            ? '• **Cylinder Wall:** **\$2\\pi r h = 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} \\times ${fmt(hCyl)} = ${_fmtPiQty(cylSACoeff, piMode)}$u2Tex\$**.\n'
            '• **Total Capsule Surface Area:** **\$${_fmtPiQty(hemiSACoeff, piMode)} + ${_fmtPiQty(cylSACoeff, piMode)} = \\mathbf{$saDisp$u2Tex}\$**.'
            : '• **Cylinder Wall + Flat Bottom Base:** **\$2\\pi r h + \\pi r^2 = ${_fmtPiQty(cylSACoeff, piMode)}$u2Tex\$**.\n'
            '• **Total Surface Area:** **\$${_fmtPiQty(hemiSACoeff, piMode)} + ${_fmtPiQty(cylSACoeff, piMode)} = \\mathbf{$saDisp$u2Tex}\$**.',
        mathLinesLaTeX: [
          '\\text{TSA} = ${_fmtPiQty(hemiSACoeff, piMode)} + ${_fmtPiQty(cylSACoeff, piMode)} = \\mathbf{$saDisp$u2Tex}',
        ],
      ),
      CompoundSolidStep(
        stepNumber: 3,
        ruleUsed: 'Total Volume = Cylinder Volume (πr²h) + Hemisphere Volume',
        title: 'Step 3: Add Volumes → \$V = ${_fmtPiQty(cylVolCoeff, piMode)} + ${_fmtPiQty(hemiVolCoeff, piMode)} = $volDisp$u3Tex\$!',
        description:
        '• **Cylinder Volume:** **\$\\pi r^2 h = ${_fmtPiQty(cylVolCoeff, piMode)}$u3Tex\$**.\n'
            '• **${isCapsule ? "2 Hemispheres (4/3 πr³)" : "1 Hemisphere (2/3 πr³)"}:** **\$${_fmtPiQty(hemiVolCoeff, piMode)}$u3Tex\$**.\n'
            '• **Total Volume:** **\$V = \\mathbf{$volDisp$u3Tex}\$** ✓!',
        mathLinesLaTeX: [
          'V = ${_fmtPiQty(cylVolCoeff, piMode)} + ${_fmtPiQty(hemiVolCoeff, piMode)} = \\mathbf{$volDisp$u3Tex}',
        ],
      ),
    ];

    final String label = isCapsule
        ? 'Drug Capsule (Cylinder + 2 Hemispheres)'
        : 'Cylinder + Hemisphere Bowl';
    final String hTex =
        '\\textbf{$label: } r = ${fmt(r)}$uTex, \\; h_{\\text{cyl}} = ${fmt(hCyl)}$uTex';
    return CompoundSolidResult(
      compMode: 1,
      ruleRecallTitle: isCapsule
          ? 'Capsule Shortcut: 2 Hemispheres = 1 Full Sphere (SA = 2πrh + 4πr²)'
          : 'Bowl Dome Formula: TSA = 2πrh + 3πr² (Wall + Base + Dome)',
      ruleRecallBody:
      'Never count the hidden internal join circle(s)! Volume simply adds: **\$V = \\pi r^2 h + ${isCapsule ? "\\frac{4}{3}" : "\\frac{2}{3}"}\\pi r^3\$**.',
      finalAnswersLaTeX: {
        'Total Surface Area': '\\mathbf{$saDisp$u2Tex}',
        'Total Volume': '\\mathbf{$volDisp$u3Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{TSA} = \\mathbf{$saDisp$u2Tex}, \\qquad V = \\mathbf{$volDisp$u3Tex}',
      ]),
      steps: steps,
      canvasData: CompoundSolidCanvasData(
        totalSteps: steps.length,
        visualKind: isCapsule
            ? CompoundVisualKind.capsule
            : CompoundVisualKind.hemisphereOnCylinder,
        unit: u,
        radiusOrWidth: r,
        height1: hCyl,
        surfaceAreaVal: totalSACoeff * pi,
        volumeVal: totalVolCoeff * pi,
        part1HighlightSteps: const [1],
        part2HighlightSteps: const [2],
        totalHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{TSA} = \\mathbf{$saDisp$u2Tex} \\quad | \\quad V = \\mathbf{$volDisp$u3Tex}',
        card1Title: 'Radius r',
        card1LaTeX: '${fmt(r)}$uTex',
        card2Title: 'Total SA',
        card2LaTeX: '\\mathbf{$saDisp$u2Tex}',
        card3Title: 'Total Volume',
        card3LaTeX: '\\mathbf{$volDisp$u3Tex}',
        bottomSummaryLaTeX:
        '\\text{TSA} = \\mathbf{$saDisp$u2Tex}, \\quad V = \\mathbf{$volDisp$u3Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: CYLINDER + 2 CONES (Double-Sharpened Pencil — Ex. 18.4 #9)
  // ===========================================================================
  static CompoundSolidResult _solveDoubleConePencil({
    required bool useDiameter,
    required int piMode,
    required String u,
    required String radRaw,
    required String hCylRaw,
    required String hConeRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final String u3Tex = '\\text{ $u}^3';

    final double rawDim = _parsePos(
      radRaw,
      useDiameter ? 'Pencil Diameter d ($u)' : 'Pencil Radius r ($u)',
    );
    final double hCyl = _parsePos(hCylRaw, 'Cylindrical Shaft Length ($u)');
    final double hCone = _parsePos(hConeRaw, 'Each Conical Tip Height ($u)');
    final double r = useDiameter ? rawDim / 2.0 : rawDim;

    final double l = math.sqrt(r * r + hCone * hCone);
    final double pi = _piVal(piMode);

    final double twoConesSACoeff = 2.0 * r * l;
    final double shaftSACoeff = 2.0 * r * hCyl;
    final double totalSACoeff = twoConesSACoeff + shaftSACoeff;

    final double twoConesVolCoeff = (2.0 / 3.0) * r * r * hCone;
    final double shaftVolCoeff = r * r * hCyl;
    final double totalVolCoeff = twoConesVolCoeff + shaftVolCoeff;

    final String saDisp = _fmtPiQty(totalSACoeff, piMode);
    final String volDisp = _fmtPiQty(totalVolCoeff, piMode);

    final List<CompoundSolidStep> steps = [
      CompoundSolidStep(
        stepNumber: 1,
        ruleUsed: 'Find Slant Height l of Each Conical Tip: l = √(r² + h_cone²)',
        title: 'Step 1: ${useDiameter ? "Halve Diameter d = ${fmt(rawDim)} → r = ${fmt(r)}, Then " : ""}Find Cone Slant Height \$l = \\sqrt{${fmt(r)}^2 + ${fmt(hCone)}^2} = ${fmt(l)}$uTex\$!',
        description:
        '• **Slant Height of Each Tip:** **\$l = \\sqrt{${fmt(r)}^2 + ${fmt(hCone)}^2} = \\sqrt{${fmt(r * r + hCone * hCone)}} = \\mathbf{${fmt(l)}$uTex}\$**.',
        mathLinesLaTeX: [
          'l = \\sqrt{${fmt(r)}^2 + ${fmt(hCone)}^2} = \\mathbf{${fmt(l)}$uTex}',
        ],
        isRuleRecall: true,
      ),
      CompoundSolidStep(
        stepNumber: 2,
        ruleUsed: 'Total Surface Area = Cylinder Shaft (2πrh) + 2 Conical Tips (2πrl)',
        title: 'Step 2: Sum Shaft (\$${_fmtPiQty(shaftSACoeff, piMode)}$u2Tex\$) + 2 Conical Tips (\$${_fmtPiQty(twoConesSACoeff, piMode)}$u2Tex\$) → \$\\text{TSA} = $saDisp$u2Tex\$!',
        description:
        '• **Cylindrical Shaft:** **\$2\\pi r h_{\\text{cyl}} = ${_fmtPiQty(shaftSACoeff, piMode)}$u2Tex\$**.\n'
            '• **Two Conical Tips:** **\$2 \\times \\pi r l = ${_fmtPiQty(twoConesSACoeff, piMode)}$u2Tex\$**.\n'
            '• **Total Surface Area:** **\$\\text{TSA} = \\mathbf{$saDisp$u2Tex}\$**.',
        mathLinesLaTeX: [
          '\\text{TSA} = ${_fmtPiQty(shaftSACoeff, piMode)} + ${_fmtPiQty(twoConesSACoeff, piMode)} = \\mathbf{$saDisp$u2Tex}',
        ],
      ),
      CompoundSolidStep(
        stepNumber: 3,
        ruleUsed: 'Total Volume = πr²h_cyl + 2(⅓ πr²h_cone)',
        title: 'Step 3: Compute Total Volume → \$V = ${_fmtPiQty(shaftVolCoeff, piMode)} + ${_fmtPiQty(twoConesVolCoeff, piMode)} = $volDisp$u3Tex\$!',
        description:
        '• **Total Volume:** **\$V = \\pi r^2 h_{\\text{cyl}} + \\frac{2}{3}\\pi r^2 h_{\\text{cone}} = \\mathbf{$volDisp$u3Tex}\$** ✓!',
        mathLinesLaTeX: [
          'V = ${_fmtPiQty(shaftVolCoeff, piMode)} + ${_fmtPiQty(twoConesVolCoeff, piMode)} = \\mathbf{$volDisp$u3Tex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Double-Sharpened Pencil: } r = ${fmt(r)}, \\; h_{\\text{cyl}} = ${fmt(hCyl)}, \\; h_{\\text{cone}} = ${fmt(hCone)}$uTex';
    return CompoundSolidResult(
      compMode: 2,
      ruleRecallTitle: 'Double-Sharpened Pencil: TSA = 2πrh_cyl + 2πrl & V = πr²h_cyl + ⅔πr²h_cone',
      ruleRecallBody:
      'All flat circular ends are replaced by **2 conical tips**, so every exposed surface is curved!',
      finalAnswersLaTeX: {
        'Tip Slant Height (l)': '${fmt(l)}$uTex',
        'Total Surface Area': '\\mathbf{$saDisp$u2Tex}',
        'Total Volume': '\\mathbf{$volDisp$u3Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{TSA} = \\mathbf{$saDisp$u2Tex}, \\qquad V = \\mathbf{$volDisp$u3Tex}',
      ]),
      steps: steps,
      canvasData: CompoundSolidCanvasData(
        totalSteps: steps.length,
        visualKind: CompoundVisualKind.doubleConePencil,
        unit: u,
        radiusOrWidth: r,
        height1: hCyl,
        height2: hCone,
        slantOrExtra: l,
        surfaceAreaVal: totalSACoeff * pi,
        volumeVal: totalVolCoeff * pi,
        part1HighlightSteps: const [1, 2],
        part2HighlightSteps: const [2],
        totalHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{TSA} = \\mathbf{$saDisp$u2Tex} \\quad | \\quad V = \\mathbf{$volDisp$u3Tex}',
        card1Title: 'Slant Tip l',
        card1LaTeX: '${fmt(l)}$uTex',
        card2Title: 'Total SA',
        card2LaTeX: '\\mathbf{$saDisp$u2Tex}',
        card3Title: 'Total Volume',
        card3LaTeX: '\\mathbf{$volDisp$u3Tex}',
        bottomSummaryLaTeX:
        '\\text{TSA} = \\mathbf{$saDisp$u2Tex}, \\quad V = \\mathbf{$volDisp$u3Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: STEPPED L-PRISM & CYLINDRICAL WEDGE (Ex. 18.4 #10 & Rev. Ex. 18 #20)
  // ===========================================================================
  static CompoundSolidResult _solveLPrismOrWedge({
    required bool isWedge,
    required bool useDiameter,
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
    required String p5Raw,
    String typoNote = '',
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final String u3Tex = '\\text{ $u}^3';

    if (!isWedge) {
      // Stepped L-Prism (Ex. 18.4 #10 — Fig. 18.28)
      final double totalW = _parsePos(p1Raw, 'Total Base Width W ($u)');
      final double tallH = _parsePos(p2Raw, 'Tall Left Height H ($u)');
      final double stepH = _parsePos(p3Raw, 'Lower Step Height h_step ($u)');
      final double stepW = _parsePos(p4Raw, 'Right Step Width w_step ($u)');
      final double depth = _parsePos(p5Raw, 'Prism Extrusion Depth d ($u)');

      if (stepH >= tallH || stepW >= totalW) {
        throw const FormatException(
          'Step height and step width must be strictly smaller than total height H and total width W.',
        );
      }
      final double leftW = totalW - stepW;
      final double crossArea = (leftW * tallH) + (stepW * stepH);
      final double crossPerim = 2.0 * (totalW + tallH);
      final double vol = crossArea * depth;
      final double tsa = 2.0 * crossArea + crossPerim * depth;

      final List<CompoundSolidStep> steps = [
        CompoundSolidStep(
          stepNumber: 1,
          ruleUsed: 'Split L-Shaped Cross-Section Into Two Rectangles',
          title: 'Step 1: Compute L-Cross-Section Area → \$(${fmt(leftW)} \\times ${fmt(tallH)}) + (${fmt(stepW)} \\times ${fmt(stepH)}) = ${fmt(crossArea)}$u2Tex\$!',
          description:
          '• **Left Tall Column:** **\$(${fmt(totalW)} - ${fmt(stepW)}) \\times ${fmt(tallH)} = ${fmt(leftW)} \\times ${fmt(tallH)} = ${fmt(leftW * tallH)}$u2Tex\$**.\n'
              '• **Right Lower Step:** **\$${fmt(stepW)} \\times ${fmt(stepH)} = ${fmt(stepW * stepH)}$u2Tex\$**.\n'
              '• **Total Cross-Section Area:** **\$A_{\\text{cross}} = ${fmt(leftW * tallH)} + ${fmt(stepW * stepH)} = \\mathbf{${fmt(crossArea)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            'A_{\\text{cross}} = (${fmt(leftW)} \\times ${fmt(tallH)}) + (${fmt(stepW)} \\times ${fmt(stepH)}) = \\mathbf{${fmt(crossArea)}$u2Tex}',
          ],
          isRuleRecall: true,
        ),
        CompoundSolidStep(
          stepNumber: 2,
          ruleUsed: 'Volume = Cross-Section Area × Depth & TSA = 2A_cross + P_cross × Depth',
          title: 'Step 2: Multiply by Depth \$d = ${fmt(depth)}$uTex\$ → Volume \$V = ${fmt(vol)}$u3Tex\$, Total SA \$= ${fmt(tsa)}$u2Tex\$!',
          description:
          '• **Volume:** **\$V = A_{\\text{cross}} \\times d = ${fmt(crossArea)} \\times ${fmt(depth)} = \\mathbf{${fmt(vol)}$u3Tex}\$**.\n'
              '• **Total Surface Area:** **\$\\text{TSA} = 2(${fmt(crossArea)}) + (${fmt(crossPerim)} \\times ${fmt(depth)}) = \\mathbf{${fmt(tsa)}$u2Tex}\$** ✓!',
          mathLinesLaTeX: [
            'V = ${fmt(crossArea)} \\times ${fmt(depth)} = \\mathbf{${fmt(vol)}$u3Tex}, \\qquad \\text{TSA} = \\mathbf{${fmt(tsa)}$u2Tex}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Stepped L-Prism: } A_{\\text{cross}} = ${fmt(crossArea)}$u2Tex, \\; \\text{Depth } d = ${fmt(depth)}$uTex';
      return CompoundSolidResult(
        compMode: 3,
        ruleRecallTitle: 'Stepped Prism Method: Find Cross-Section Area First, Then Multiply by Depth!',
        ruleRecallBody:
        'Every uniform stepped block is a prism: **\$V = A_{\\text{cross-section}} \\times \\text{depth}\$** and **\$\\text{TSA} = 2A_{\\text{cross-section}} + P_{\\text{cross-section}} \\times \\text{depth}\$**.',
        finalAnswersLaTeX: {
          'L-Cross-Section Area': '${fmt(crossArea)}$u2Tex',
          'Total Volume': '\\mathbf{${fmt(vol)}$u3Tex}',
          'Total Surface Area': '${fmt(tsa)}$u2Tex',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          'V = \\mathbf{${fmt(vol)}$u3Tex}, \\qquad \\text{TSA} = ${fmt(tsa)}$u2Tex',
        ]),
        steps: steps,
        canvasData: CompoundSolidCanvasData(
          totalSteps: steps.length,
          visualKind: CompoundVisualKind.steppedLPrism,
          unit: u,
          radiusOrWidth: totalW,
          height1: tallH,
          height2: stepH,
          slantOrExtra: stepW,
          depthOrAngle: depth,
          surfaceAreaVal: tsa,
          volumeVal: vol,
          part1HighlightSteps: const [1],
          totalHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'V = ${fmt(crossArea)} \\times ${fmt(depth)} = \\mathbf{${fmt(vol)}$u3Tex}',
          card1Title: 'Cross-Section',
          card1LaTeX: '${fmt(crossArea)}$u2Tex',
          card2Title: 'Depth d',
          card2LaTeX: '${fmt(depth)}$uTex',
          card3Title: 'Volume V',
          card3LaTeX: '\\mathbf{${fmt(vol)}$u3Tex}',
          bottomSummaryLaTeX:
          'V = \\mathbf{${fmt(vol)}$u3Tex}, \\quad \\text{TSA} = ${fmt(tsa)}$u2Tex',
        ),
      );
    }

    // Cylindrical Wedge Slice (Rev. Ex. 18 #20 WAEC)
    final double rawDim = _parsePos(
      p1Raw,
      useDiameter ? 'Cylinder Diameter d ($u)' : 'Cylinder Radius r ($u)',
    );
    final double h = _parsePos(p2Raw, 'Cylinder Height h ($u)');
    final double theta = _parsePos(p3Raw, 'Wedge Sector Angle θ (°)');
    if (theta >= 360.0) {
      throw const FormatException('Wedge angle θ must be strictly between 0° and 360°.');
    }

    final double r = useDiameter ? rawDim / 2.0 : rawDim;
    final double pi = _piVal(piMode);
    final double frac = theta / 360.0;

    final double volCoeff = frac * r * r * h;
    final double vol = volCoeff * pi;

    final double twoSectorsCoeff = 2.0 * frac * r * r;
    final double curvedWallCoeff = frac * 2.0 * r * h;
    final double twoFlatRects = 2.0 * r * h;
    final double tsa = (twoSectorsCoeff + curvedWallCoeff) * pi + twoFlatRects;

    final String volDisp = _fmtPiQty(volCoeff, piMode);
    final String tsaDisp = piMode == 2
        ? '${_fmtPiQty(twoSectorsCoeff + curvedWallCoeff, piMode)} + ${fmt(twoFlatRects)}'
        : fmt(tsa);

    final List<CompoundSolidStep> steps = [
      CompoundSolidStep(
        stepNumber: 1,
        ruleUsed: 'Volume of Cylindrical Wedge = (θ / 360°) × πr²h',
        title: 'Step 1: Compute Wedge Volume → \$V = \\frac{${fmt(theta)}^\\circ}{360^\\circ} \\times ${_piTex(piMode)} \\times (${fmt(r)})^2 \\times ${fmt(h)} = $volDisp$u3Tex\$!',
        description:
        '• A cylindrical sector slice occupies **\$\\frac{${fmt(theta)}^\\circ}{360^\\circ}\$** of the full cylinder:\n'
            '• **\$V = \\frac{${fmt(theta)}^\\circ}{360^\\circ} \\times ${_piTex(piMode)} \\times ${fmt(r * r)} \\times ${fmt(h)} = \\mathbf{$volDisp$u3Tex}\$**.',
        mathLinesLaTeX: [
          'V = \\frac{${fmt(theta)}^\\circ}{360^\\circ} \\times ${_piTex(piMode)} \\times (${fmt(r)})^2 \\times ${fmt(h)} = \\mathbf{$volDisp$u3Tex}',
        ],
        isRuleRecall: true,
      ),
      CompoundSolidStep(
        stepNumber: 2,
        ruleUsed: 'Sum All 5 Faces of the Wedge (2 Sectors + Curved Wall + 2 Flat Rectangles)',
        title: 'Step 2: Add Top & Bottom Sectors (\$${_fmtPiQty(twoSectorsCoeff, piMode)}\$) + Curved Back (\$${_fmtPiQty(curvedWallCoeff, piMode)}\$) + 2 Flat Cuts (\$2 \\times ${fmt(r)} \\times ${fmt(h)} = ${fmt(twoFlatRects)}\$) → \$\\text{TSA} = $tsaDisp$u2Tex\$!',
        description:
        '• **Exam Guardrail:** Cutting out a wedge exposes **2 flat rectangular faces** of size **\$r \\times h\$** along the cut!\n'
            '• **2 Sector Ends:** **\$2 \\times \\frac{${fmt(theta)}^\\circ}{360^\\circ}\\pi r^2 = ${_fmtPiQty(twoSectorsCoeff, piMode)}$u2Tex\$**.\n'
            '• **Curved Back Wall:** **\$\\frac{${fmt(theta)}^\\circ}{360^\\circ}(2\\pi r h) = ${_fmtPiQty(curvedWallCoeff, piMode)}$u2Tex\$**.\n'
            '• **2 Flat Rectangular Faces:** **\$2(${fmt(r)} \\times ${fmt(h)}) = ${fmt(twoFlatRects)}$u2Tex\$**.\n'
            '• **Total Surface Area:** **\$\\text{TSA} = \\mathbf{$tsaDisp$u2Tex}\$** ✓!',
        mathLinesLaTeX: [
          '\\text{TSA} = ${_fmtPiQty(twoSectorsCoeff, piMode)} + ${_fmtPiQty(curvedWallCoeff, piMode)} + ${fmt(twoFlatRects)} = \\mathbf{$tsaDisp$u2Tex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Cylindrical Wedge Slice: } r = ${fmt(r)}$uTex, \\; h = ${fmt(h)}$uTex, \\; \\theta = ${fmt(theta)}^\\circ';
    return CompoundSolidResult(
      compMode: 3,
      ruleRecallTitle: 'Cylindrical Wedge Guardrail: Count All 5 Faces (Including the 2 Flat Cuts)!',
      ruleRecallBody:
      'A cylindrical sector wedge has **5 faces**: **2 sector ends** + **1 curved arc wall** + **2 flat rectangular cut faces (\$2rh\$)**.',
      typoNotice: typoNote,
      finalAnswersLaTeX: {
        'Wedge Volume': '\\mathbf{$volDisp$u3Tex}',
        '2 Flat Rectangles (2rh)': '${fmt(twoFlatRects)}$u2Tex',
        'Total Surface Area': '\\mathbf{$tsaDisp$u2Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'V = \\mathbf{$volDisp$u3Tex}, \\qquad \\text{TSA} = \\mathbf{$tsaDisp$u2Tex}',
      ]),
      steps: steps,
      canvasData: CompoundSolidCanvasData(
        totalSteps: steps.length,
        visualKind: CompoundVisualKind.cylindricalWedge,
        unit: u,
        radiusOrWidth: r,
        height1: h,
        depthOrAngle: theta,
        surfaceAreaVal: tsa,
        volumeVal: vol,
        part1HighlightSteps: const [1],
        totalHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'V = \\mathbf{$volDisp$u3Tex} \\quad | \\quad \\text{TSA} = \\mathbf{$tsaDisp$u2Tex}',
        card1Title: 'Volume V',
        card1LaTeX: '\\mathbf{$volDisp$u3Tex}',
        card2Title: '2 Flat Cuts',
        card2LaTeX: '${fmt(twoFlatRects)}$u2Tex',
        card3Title: 'Total SA',
        card3LaTeX: '\\mathbf{$tsaDisp$u2Tex}',
        bottomSummaryLaTeX:
        'V = \\mathbf{$volDisp$u3Tex}, \\quad \\text{TSA} = \\mathbf{$tsaDisp$u2Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: COMPOUND 2D SEMICIRCULAR & SQUARE CUT-OUT REGIONS (Example 18, Ex. 18.4 #7)
  // ===========================================================================
  static CompoundSolidResult _solveCompound2D({
    required int variant, // 0=Joined Semicircles, 1=Arch Window (Rect+Semicircle), 2=Square Cut-Out
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final double pi = _piVal(piMode);
    final String piTex = _piTex(piMode);

    if (variant == 0) {
      // Joined Semicircles (Example 18 WAEC — Fig. 18.20: Big Semicircle + Small Semicircle)
      final double bigR = _parsePos(p1Raw, 'Bigger Semicircle Radius R ($u)');
      final double smallR = _parsePos(p2Raw, 'Smaller Semicircle Radius r ($u)');
      final double bigArea = 0.5 * pi * bigR * bigR;
      final double smallArea = 0.5 * pi * smallR * smallR;
      final double totalArea = bigArea + smallArea;

      final List<CompoundSolidStep> steps = [
        CompoundSolidStep(
          stepNumber: 1,
          ruleUsed: 'Area of Each Semicircle = ½ πr²',
          title: 'Step 1: Compute Bigger Semicircle (\$${fmt(bigArea)}$u2Tex\$) & Smaller Semicircle (\$${fmt(smallArea)}$u2Tex\$)!',
          description:
          '• **Bigger Semicircle:** **\$\\frac{1}{2} \\times $piTex \\times (${fmt(bigR)})^2 = \\mathbf{${fmt(bigArea)}$u2Tex}\$**.\n'
              '• **Smaller Semicircle:** **\$\\frac{1}{2} \\times $piTex \\times (${fmt(smallR)})^2 = \\mathbf{${fmt(smallArea)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            'A_{\\text{big}} = \\frac{1}{2} \\times $piTex \\times ${fmt(bigR)}^2 = \\mathbf{${fmt(bigArea)}$u2Tex}',
            'A_{\\text{small}} = \\frac{1}{2} \\times $piTex \\times ${fmt(smallR)}^2 = \\mathbf{${fmt(smallArea)}$u2Tex}',
          ],
          isRuleRecall: true,
        ),
        CompoundSolidStep(
          stepNumber: 2,
          ruleUsed: 'Sum Both Semicircular Regions',
          title: 'Step 2: Add Both Semicircles → Total Enclosed Area = **\$${fmt(totalArea)}$u2Tex\$**!',
          description:
          '• **Total Enclosed Area:** **\$${fmt(bigArea)} + ${fmt(smallArea)} = \\mathbf{${fmt(totalArea)}$u2Tex}\$** ✓!',
          mathLinesLaTeX: [
            'A_{\\text{total}} = ${fmt(bigArea)} + ${fmt(smallArea)} = \\mathbf{${fmt(totalArea)}$u2Tex}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Joined Semicircles: } R = ${fmt(bigR)}$uTex, \\; r = ${fmt(smallR)}$uTex';
      return CompoundSolidResult(
        compMode: 4,
        ruleRecallTitle: 'Joined Semicircles: Sum ½πR² + ½πr²',
        ruleRecallBody: 'Check carefully whether each semicircle gives its **radius** or **diameter** before squaring!',
        finalAnswersLaTeX: {
          'Big Semicircle': '${fmt(bigArea)}$u2Tex',
          'Small Semicircle': '${fmt(smallArea)}$u2Tex',
          'Total Area': '\\mathbf{${fmt(totalArea)}$u2Tex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; A = \\mathbf{${fmt(totalArea)}$u2Tex}']),
        steps: steps,
        canvasData: CompoundSolidCanvasData(
          totalSteps: steps.length,
          visualKind: CompoundVisualKind.joinedSemicircles,
          unit: u,
          radiusOrWidth: bigR,
          height2: smallR,
          surfaceAreaVal: totalArea,
          part1HighlightSteps: const [1],
          totalHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'A = ${fmt(bigArea)} + ${fmt(smallArea)} = \\mathbf{${fmt(totalArea)}$u2Tex}',
          card1Title: 'Big Semi',
          card1LaTeX: '${fmt(bigArea)}$u2Tex',
          card2Title: 'Small Semi',
          card2LaTeX: '${fmt(smallArea)}$u2Tex',
          card3Title: 'Total Area',
          card3LaTeX: '\\mathbf{${fmt(totalArea)}$u2Tex}',
          bottomSummaryLaTeX: 'A_{\\text{total}} = \\mathbf{${fmt(totalArea)}$u2Tex}',
        ),
      );
    }

    if (variant == 1) {
      // Rectangle + Semicircular Arch Window (Ex. 18.4 #7 WAEC: r = 35 cm -> width = 70 cm, rect h = 50 cm)
      final double r = _parsePos(p1Raw, 'Semicircle Radius r ($u)');
      final double rectH = _parsePos(p2Raw, 'Rectangle Height h ($u)');
      final double width = 2.0 * r;
      final double rectArea = width * rectH;
      final double semiArea = 0.5 * pi * r * r;
      final double totalArea = rectArea + semiArea;

      final List<CompoundSolidStep> steps = [
        CompoundSolidStep(
          stepNumber: 1,
          ruleUsed: 'Rectangle Width = Diameter = 2r',
          title: 'Step 1: Find Rectangle Width \$2r = 2(${fmt(r)}) = ${fmt(width)}$uTex\$ → Rectangle Area = **\$${fmt(rectArea)}$u2Tex\$**!',
          description:
          '• Because the semicircle sits across the top of the rectangle, the rectangle\'s width is the **diameter \$2r = ${fmt(width)}$uTex\$**!\n'
              '• **Rectangle Area:** **\$${fmt(width)} \\times ${fmt(rectH)} = \\mathbf{${fmt(rectArea)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            '\\text{Width} = 2(${fmt(r)}) = ${fmt(width)}$uTex, \\qquad A_{\\text{rect}} = ${fmt(width)} \\times ${fmt(rectH)} = \\mathbf{${fmt(rectArea)}$u2Tex}',
          ],
          isRuleRecall: true,
        ),
        CompoundSolidStep(
          stepNumber: 2,
          ruleUsed: 'Add Semicircle Area (½ πr²) → Total Window Area',
          title: 'Step 2: Add Semicircle (\$${fmt(semiArea)}$u2Tex\$) → Total Area = **\$${fmt(totalArea)}$u2Tex\$**!',
          description:
          '• **Semicircle Area:** **\$\\frac{1}{2} \\times $piTex \\times (${fmt(r)})^2 = \\mathbf{${fmt(semiArea)}$u2Tex}\$**.\n'
              '• **Total Window Area:** **\$${fmt(rectArea)} + ${fmt(semiArea)} = \\mathbf{${fmt(totalArea)}$u2Tex}\$** ✓!',
          mathLinesLaTeX: [
            'A_{\\text{total}} = ${fmt(rectArea)} + ${fmt(semiArea)} = \\mathbf{${fmt(totalArea)}$u2Tex}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Arch Window (Rect + Semicircle): } r = ${fmt(r)}$uTex, \\; h = ${fmt(rectH)}$uTex';
      return CompoundSolidResult(
        compMode: 4,
        ruleRecallTitle: 'Arch Window Key Link: Rectangle Width = Semicircle Diameter (2r)!',
        ruleRecallBody: 'When a semicircle caps a rectangle, **\$\\text{Width} = 2r\$**, so **\$A = 2rh + \\frac{1}{2}\\pi r^2\$**!',
        finalAnswersLaTeX: {
          'Rectangle Area (2rh)': '${fmt(rectArea)}$u2Tex',
          'Semicircle Area (½πr²)': '${fmt(semiArea)}$u2Tex',
          'Total Window Area': '\\mathbf{${fmt(totalArea)}$u2Tex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; A = \\mathbf{${fmt(totalArea)}$u2Tex}']),
        steps: steps,
        canvasData: CompoundSolidCanvasData(
          totalSteps: steps.length,
          visualKind: CompoundVisualKind.archWindow,
          unit: u,
          radiusOrWidth: r,
          height1: rectH,
          surfaceAreaVal: totalArea,
          part1HighlightSteps: const [1],
          totalHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'A = ${fmt(rectArea)} + ${fmt(semiArea)} = \\mathbf{${fmt(totalArea)}$u2Tex}',
          card1Title: 'Rect Area',
          card1LaTeX: '${fmt(rectArea)}$u2Tex',
          card2Title: 'Semicircle',
          card2LaTeX: '${fmt(semiArea)}$u2Tex',
          card3Title: 'Total Area',
          card3LaTeX: '\\mathbf{${fmt(totalArea)}$u2Tex}',
          bottomSummaryLaTeX: 'A_{\\text{window}} = \\mathbf{${fmt(totalArea)}$u2Tex}',
        ),
      );
    }

    // Variant 2: Square Minus Circle / Sector Cut-Out (Rev. Ex. 18 #7 & #15)
    final double side = _parsePos(p1Raw, 'Square Side s ($u)');
    final double r = _parsePos(p2Raw, 'Circle / Sector Radius r ($u)');
    final double theta = p3Raw.trim().isEmpty
        ? 360.0
        : _parsePos(p3Raw, 'Cut-Out Angle θ (°)').clamp(1.0, 360.0);

    final double sqArea = side * side;
    final double cutArea = (theta / 360.0) * pi * r * r;
    if (cutArea >= sqArea) {
      throw const FormatException(
        'The cut-out circle/sector area exceeds the square area — please reduce radius r or angle θ.',
      );
    }
    final double shadedArea = sqArea - cutArea;

    final List<CompoundSolidStep> steps = [
      CompoundSolidStep(
        stepNumber: 1,
        ruleUsed: 'Square Area (s²) & Cut-Out Circle/Sector Area ((θ / 360°) × πr²)',
        title: 'Step 1: Square Area = **\$${fmt(sqArea)}$u2Tex\$**, Cut-Out Area = **\$${fmt(cutArea)}$u2Tex\$**!',
        description:
        '• **Square Area:** **\$s^2 = (${fmt(side)})^2 = \\mathbf{${fmt(sqArea)}$u2Tex}\$**.\n'
            '• **Cut-Out Area:** **\$\\frac{${fmt(theta)}^\\circ}{360^\\circ} \\times $piTex \\times (${fmt(r)})^2 = \\mathbf{${fmt(cutArea)}$u2Tex}\$**.',
        mathLinesLaTeX: [
          'A_{\\text{square}} = ${fmt(sqArea)}$u2Tex, \\qquad A_{\\text{cut}} = \\mathbf{${fmt(cutArea)}$u2Tex}',
        ],
        isRuleRecall: true,
      ),
      CompoundSolidStep(
        stepNumber: 2,
        ruleUsed: 'Subtract Cut-Out from Square → Shaded Remaining Area',
        title: 'Step 2: Subtract \$A_{\\text{shaded}} = ${fmt(sqArea)} - ${fmt(cutArea)} = ${fmt(shadedArea)}$u2Tex\$!',
        description:
        '• **Shaded Area:** **\$${fmt(sqArea)} - ${fmt(cutArea)} = \\mathbf{${fmt(shadedArea)}$u2Tex}\$** ✓!',
        mathLinesLaTeX: [
          'A_{\\text{shaded}} = ${fmt(sqArea)} - ${fmt(cutArea)} = \\mathbf{${fmt(shadedArea)}$u2Tex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Square Cut-Out: } s = ${fmt(side)}$uTex, \\; r = ${fmt(r)}$uTex, \\; \\theta = ${fmt(theta)}^\\circ';
    return CompoundSolidResult(
      compMode: 4,
      ruleRecallTitle: 'Shaded Cut-Out Rule: Shaded Area = Outer Shape − Unshaded Cut-Out',
      ruleRecallBody: 'Compute the outer square (**\$s^2\$**) and the unshaded circle/sector separately, then **subtract**!',
      finalAnswersLaTeX: {
        'Square Area (s²)': '${fmt(sqArea)}$u2Tex',
        'Cut-Out Area': '${fmt(cutArea)}$u2Tex',
        'Shaded Remaining Area': '\\mathbf{${fmt(shadedArea)}$u2Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; A_{\\text{shaded}} = \\mathbf{${fmt(shadedArea)}$u2Tex}']),
      steps: steps,
      canvasData: CompoundSolidCanvasData(
        totalSteps: steps.length,
        visualKind: CompoundVisualKind.squareCutOut,
        unit: u,
        radiusOrWidth: side,
        height2: r,
        depthOrAngle: theta,
        surfaceAreaVal: shadedArea,
        part1HighlightSteps: const [1],
        totalHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'A_{\\text{shaded}} = ${fmt(sqArea)} - ${fmt(cutArea)} = \\mathbf{${fmt(shadedArea)}$u2Tex}',
        card1Title: 'Square s²',
        card1LaTeX: '${fmt(sqArea)}$u2Tex',
        card2Title: 'Cut-Out',
        card2LaTeX: '${fmt(cutArea)}$u2Tex',
        card3Title: 'Shaded Area',
        card3LaTeX: '\\mathbf{${fmt(shadedArea)}$u2Tex}',
        bottomSummaryLaTeX: 'A_{\\text{shaded}} = \\mathbf{${fmt(shadedArea)}$u2Tex}',
      ),
    );
  }
}