import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'surface_areas_solids_models.dart';

class SurfaceAreasSolidsLogic {
  static const List<String> units = ['cm', 'm', 'mm'];

  // ===========================================================================
  // CURATED SS1 & WAEC SURFACE AREA OF SOLIDS PRESETS (Zero page numbers!)
  // ===========================================================================
  static const List<SolidSurfacePreset> examPresets = [
    // Mode 0: Cube & Cuboid
    SolidSurfacePreset(
      chipLabel: "Cube SA: Edge x = 5 cm → 150 cm²",
      solidMode: 0,
      variant: 0,
      closureCase: 0,
      unit: 'cm',
      p1: "5",
    ),
    SolidSurfacePreset(
      chipLabel: "Reverse Cube Edge: Total SA = 290 cm² → 6.95 cm",
      solidMode: 0,
      variant: 0,
      closureCase: 2,
      unit: 'cm',
      p1: "290",
    ),
    SolidSurfacePreset(
      chipLabel: "Cuboid SA: 8 cm × 3.5 cm × 6 cm → 194 cm²",
      solidMode: 0,
      variant: 1,
      closureCase: 0,
      unit: 'cm',
      p1: "8",
      p2: "3.5",
      p3: "6",
    ),
    SolidSurfacePreset(
      chipLabel: "Open-Top Cuboid: 8 cm × 5 cm × 6 cm → 196 cm²",
      solidMode: 0,
      variant: 1,
      closureCase: 1,
      unit: 'cm',
      p1: "8",
      p2: "5",
      p3: "6",
    ),
    SolidSurfacePreset(
      chipLabel: "Reverse Cuboid Height: SA = 130 cm², l = 7, w = 5 → h = 2.5 cm",
      solidMode: 0,
      variant: 1,
      closureCase: 3,
      unit: 'cm',
      p1: "130",
      p2: "7",
      p3: "5",
    ),

    // Mode 1: Cylinder (All 3 Closure Cases & Reverse Height)
    SolidSurfacePreset(
      chipLabel: "Cylinder (Hollow Open): r = 21 cm, h = 35 cm → 4,620 cm²",
      solidMode: 1,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "21",
      p2: "35",
    ),
    SolidSurfacePreset(
      chipLabel: "Cylinder (1 End Open): r = 21 cm, h = 35 cm → 6,006 cm²",
      solidMode: 1,
      variant: 1,
      piMode: 0,
      unit: 'cm',
      p1: "21",
      p2: "35",
    ),
    SolidSurfacePreset(
      chipLabel: "Cylinder (Closed Tin): r = 21 cm, h = 35 cm → 7,392 cm²",
      solidMode: 1,
      variant: 2,
      piMode: 0,
      unit: 'cm',
      p1: "21",
      p2: "35",
    ),
    SolidSurfacePreset(
      chipLabel: "Reverse Cylinder Height: CSA = 704 cm², r = 8 cm → h = 14 cm",
      solidMode: 1,
      variant: 3,
      piMode: 0,
      unit: 'cm',
      p1: "704",
      p2: "8",
    ),

    // Mode 2: Cone & Sector-Folded Cone
    SolidSurfacePreset(
      chipLabel: "Cone TSA (Exact π): r = 10 cm, Slant l = 45 cm → 550π cm²",
      solidMode: 2,
      variant: 0,
      piMode: 2,
      unit: 'cm',
      p1: "10",
      p2: "45",
    ),
    SolidSurfacePreset(
      chipLabel: "WAEC Cone TSA: r = 5 cm, Height h = 12 cm → 282.86 cm²",
      solidMode: 2,
      variant: 1,
      piMode: 0,
      unit: 'cm',
      p1: "5",
      p2: "12",
    ),
    SolidSurfacePreset(
      chipLabel: "WAEC Sector-to-Cone TSA: l = 7 cm, θ = 270° → 202.13 cm²",
      solidMode: 2,
      variant: 2,
      piMode: 0,
      unit: 'cm',
      p1: "7",
      p2: "270",
    ),

    // Mode 3: Triangular & Trapezoidal Prisms
    SolidSurfacePreset(
      chipLabel: "Trapezoidal Prism: Parallel 3 & 8 cm, Slant 6, L = 10 → 239.72 cm²",
      solidMode: 3,
      variant: 2,
      unit: 'cm',
      p1: "3",
      p2: "8",
      p3: "6",
      p4: "10",
    ),
    SolidSurfacePreset(
      chipLabel: "Triangular Prism: Legs 3 & 4 cm, Length 7 cm → 96 cm²",
      solidMode: 3,
      variant: 0,
      unit: 'cm',
      p1: "3",
      p2: "4",
      p3: "7",
      typoNote:
      'Answer-Key Verification: For a right-triangular prism with legs 3 cm & 4 cm (hypotenuse = 5 cm) and length 7 cm, the 2 triangular ends give 2 × 6 = 12 cm² and the 3 rectangular faces give (3 + 4 + 5) × 7 = 84 cm², so Total Surface Area = 96 cm² (correcting the printed 75.50 cm² slip).',
    ),
    SolidSurfacePreset(
      chipLabel: "Triangular Prism: Legs 5 & 12 cm, Length 9 cm → 330 cm²",
      solidMode: 3,
      variant: 0,
      unit: 'cm',
      p1: "5",
      p2: "12",
      p3: "9",
      typoNote:
      'Answer-Key Verification: For legs 5 cm & 12 cm (hypotenuse = 13 cm) and length 9 cm, the 2 triangular ends give 2 × 30 = 60 cm² and the 3 rectangular faces give (5 + 12 + 13) × 9 = 270 cm², so Total Surface Area = 330 cm² (correcting the printed 474 cm² slip).',
    ),

    // Mode 4: Square-Based Pyramid
    SolidSurfacePreset(
      chipLabel: "Square Pyramid SA: Base 6 cm, Height 13 cm → 196.08 cm²",
      solidMode: 4,
      variant: 0,
      unit: 'cm',
      p1: "6",
      p2: "13",
    ),
    SolidSurfacePreset(
      chipLabel: "Pyramid Slant Edge & SA: Base 7 cm, Height 10 cm → Edge 11.16 cm",
      solidMode: 4,
      variant: 0,
      unit: 'cm',
      p1: "7",
      p2: "10",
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
    final RegExp symReg = RegExp(r'(°|→|≈|½|−|×|÷|=|≠|≤|≥|²|³|√|π|θ)');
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
      List<SolidSurfaceStep> steps,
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
  static SolidSurfaceResult solve({
    required int solidMode,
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
      switch (solidMode) {
        case 0:
          return _solveCubeAndCuboid(
            isCuboid: variant == 1,
            closureCase: closureCase,
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 1:
          return _solveCylinderSA(
            variant: variant.clamp(0, 3),
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 2:
          return _solveConeSA(
            variant: variant.clamp(0, 2),
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 3:
          return _solvePrismSA(
            variant: variant.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
            typoNote: typoNote,
          );
        case 4:
          return _solveSquarePyramidSA(
            variant: variant.clamp(0, 1),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        default:
          return SolidSurfaceResult.error(
            solidMode: solidMode,
            message: 'Unknown Surface Area of Solids mode.',
          );
      }
    } catch (e) {
      return SolidSurfaceResult.error(
        solidMode: solidMode,
        message: e is FormatException
            ? e.message
            : 'Please check your 3D solid dimensions and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: CUBE & CUBOID SURFACE AREA STUDIO (Examples 1–3 & Ex. 18.1 #1–#4)
  // ===========================================================================
  static SolidSurfaceResult _solveCubeAndCuboid({
    required bool isCuboid,
    required int closureCase,
    required String u,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';

    // -------------------------------------------------------------------------
    // CUBE (closureCase: 0 = Closed 6-face, 1 = Open-Top 5-face, 2 = Reverse Edge from SA)
    // -------------------------------------------------------------------------
    if (!isCuboid) {
      if (closureCase == 2) {
        final double tsa = _parsePos(p1Raw, 'Total Surface Area ($u²)');
        final double s2 = tsa / 6.0;
        final double s = math.sqrt(s2);

        final List<SolidSurfaceStep> steps = [
          SolidSurfaceStep(
            stepNumber: 1,
            ruleUsed: 'Divide Total Surface Area by 6 Congruent Square Faces',
            title: 'Step 1: Divide \$\\text{TSA} = ${fmt(tsa)}$u2Tex\$ by 6 → One Face Area \$x^2 = \\frac{${fmt(tsa)}}{6} = ${fmt(s2, maxDec: 4)}$u2Tex\$!',
            description:
            '• A closed cube has **6 identical square faces**, each of area **\$x^2\$**:\n'
                '• **\$6x^2 = ${fmt(tsa)} \\implies x^2 = \\frac{${fmt(tsa)}}{6} = \\mathbf{${fmt(s2, maxDec: 4)}$u2Tex}\$**.',
            mathLinesLaTeX: [
              '6x^2 = ${fmt(tsa)} \\implies x^2 = \\frac{${fmt(tsa)}}{6} = \\mathbf{${fmt(s2, maxDec: 4)}$u2Tex}',
            ],
            isRuleRecall: true,
          ),
          SolidSurfaceStep(
            stepNumber: 2,
            ruleUsed: 'Take Positive Square Root → Cube Edge x',
            title: 'Step 2: Take Square Root → Cube Edge \$x = \\sqrt{${fmt(s2, maxDec: 4)}} = ${fmt(s)}$uTex\$!',
            description:
            '• **\$x = \\sqrt{${fmt(s2, maxDec: 4)}} = \\mathbf{${fmt(s)}$uTex}\$** ✓!',
            mathLinesLaTeX: [
              'x = \\sqrt{${fmt(s2, maxDec: 4)}} = \\mathbf{${fmt(s)}$uTex}',
            ],
          ),
        ];

        final String hTex = '\\textbf{Reverse Cube Edge: } \\text{TSA} = 6x^2 = ${fmt(tsa)}$u2Tex';
        return SolidSurfaceResult(
          solidMode: 0,
          ruleRecallTitle: 'Finding Cube Edge from Surface Area: x = √(SA ÷ 6)',
          ruleRecallBody:
          'Divide the total surface area by **6** first to get the area of **one square face** (**\$x^2\$**), then take the square root!',
          finalAnswersLaTeX: {
            'One Square Face (x²)': '${fmt(s2)}$u2Tex',
            'Cube Edge (x)': '\\mathbf{${fmt(s)}$uTex}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, [
            '\\therefore \\; x = \\mathbf{${fmt(s)}$uTex}',
          ]),
          steps: steps,
          canvasData: SolidSurfaceCanvasData(
            totalSteps: steps.length,
            solidKind: SolidSurfaceKind.cube,
            unit: u,
            dim1: s,
            dim2: s,
            dim3: s,
            closureCase: 0,
            baseOrEndArea: s2,
            lateralArea: 4.0 * s2,
            totalSurfaceArea: tsa,
            baseHighlightSteps: const [1],
            totalHighlightSteps: const [2],
            headerLaTeX: hTex,
            subHeaderLaTeX: 'x = \\sqrt{${fmt(tsa)} / 6} = \\mathbf{${fmt(s)}$uTex}',
            card1Title: 'Given TSA',
            card1LaTeX: '${fmt(tsa)}$u2Tex',
            card2Title: 'One Face x²',
            card2LaTeX: '${fmt(s2)}$u2Tex',
            card3Title: 'Cube Edge x',
            card3LaTeX: '\\mathbf{${fmt(s)}$uTex}',
            bottomSummaryLaTeX: '\\text{Cube Edge } x = \\mathbf{${fmt(s)}$uTex}',
          ),
        );
      }

      final bool isOpenTop = closureCase == 1;
      final int faces = isOpenTop ? 5 : 6;
      final double x = _parsePos(p1Raw, 'Cube Edge x ($u)');
      final double faceArea = x * x;
      final double sa = faces * faceArea;

      final List<SolidSurfaceStep> steps = [
        SolidSurfaceStep(
          stepNumber: 1,
          ruleUsed: 'Area of One Square Face = x²',
          title: 'Step 1: Find Area of One Square Face → \$x^2 = (${fmt(x)})^2 = ${fmt(faceArea)}$u2Tex\$!',
          description:
          '• Every face of a cube is a square of side **\$x = ${fmt(x)}$uTex\$**:\n'
              '• **Area of 1 face:** **\$${fmt(x)} \\times ${fmt(x)} = \\mathbf{${fmt(faceArea)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            '\\text{Area of 1 Face} = (${fmt(x)})^2 = \\mathbf{${fmt(faceArea)}$u2Tex}',
          ],
          isRuleRecall: true,
        ),
        SolidSurfaceStep(
          stepNumber: 2,
          ruleUsed: isOpenTop ? 'Open-Top Cube = 5 Square Faces (5x²)' : 'Closed Cube = 6 Square Faces (6x²)',
          title: 'Step 2: Multiply by $faces Faces → \$\\text{SA} = $faces \\times ${fmt(faceArea)} = ${fmt(sa)}$u2Tex\$!',
          description:
          '• A ${isOpenTop ? "open-top" : "closed"} cube has **$faces identical square faces**:\n'
              '• **\$\\text{SA} = ${faces}x^2 = $faces \\times ${fmt(faceArea)} = \\mathbf{${fmt(sa)}$u2Tex}\$** ✓!',
          mathLinesLaTeX: [
            '\\text{SA} = ${faces}x^2 = $faces \\times ${fmt(faceArea)} = \\mathbf{${fmt(sa)}$u2Tex}',
          ],
        ),
      ];

      final String hTex = '\\textbf{${isOpenTop ? "Open-Top Cube (5 Faces)" : "Closed Cube (6 Faces)"}: } x = ${fmt(x)}$uTex';
      return SolidSurfaceResult(
        solidMode: 0,
        ruleRecallTitle: 'Cube Surface Area: 6x² (Closed) or 5x² (Open Top)',
        ruleRecallBody:
        'Unfolding a closed cube produces a net of **6 identical squares** (**\$\\text{TSA} = 6x^2\$**). If the top lid is open, subtract one square (**\$5x^2\$**).',
        finalAnswersLaTeX: {
          'One Square Face (x²)': '${fmt(faceArea)}$u2Tex',
          'Surface Area ($faces Faces)': '\\mathbf{${fmt(sa)}$u2Tex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\text{SA} = \\mathbf{${fmt(sa)}$u2Tex}',
        ]),
        steps: steps,
        canvasData: SolidSurfaceCanvasData(
          totalSteps: steps.length,
          solidKind: SolidSurfaceKind.cube,
          unit: u,
          dim1: x,
          dim2: x,
          dim3: x,
          closureCase: isOpenTop ? 1 : 0,
          baseOrEndArea: faceArea,
          lateralArea: 4.0 * faceArea,
          totalSurfaceArea: sa,
          baseHighlightSteps: const [1],
          totalHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{SA} = ${faces}x^2 = \\mathbf{${fmt(sa)}$u2Tex}',
          card1Title: 'Edge x',
          card1LaTeX: '${fmt(x)}$uTex',
          card2Title: '1 Face (x²)',
          card2LaTeX: '${fmt(faceArea)}$u2Tex',
          card3Title: 'Surface Area',
          card3LaTeX: '\\mathbf{${fmt(sa)}$u2Tex}',
          bottomSummaryLaTeX: '\\text{SA} = ${faces}x^2 = \\mathbf{${fmt(sa)}$u2Tex}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // CUBOID (closureCase: 0 = Closed 6-face, 1 = Open-Top 5-face,
    //                      2 = 4 Walls Only, 3 = Reverse Missing Height z)
    // -------------------------------------------------------------------------
    if (closureCase == 3) {
      final double tsa = _parsePos(p1Raw, 'Total Surface Area ($u²)');
      final double x = _parsePos(p2Raw, 'Length x ($u)');
      final double y = _parsePos(p3Raw, 'Width y ($u)');
      final double topBottom = 2.0 * x * y;
      if (tsa <= topBottom + 1e-6) {
        throw FormatException(
          'Total Surface Area (${fmt(tsa)} $u²) must exceed the top & bottom faces 2xy (${fmt(topBottom)} $u²)!',
        );
      }
      final double rem = tsa - topBottom;
      final double perimBase = 2.0 * (x + y);
      final double z = rem / perimBase;

      final List<SolidSurfaceStep> steps = [
        SolidSurfaceStep(
          stepNumber: 1,
          ruleUsed: 'Substitute Known x, y & TSA Into 2(xy + yz + xz) = TSA',
          title: 'Step 1: Compute Top & Bottom Faces \$2xy = 2(${fmt(x)})(${fmt(y)}) = ${fmt(topBottom)}$u2Tex\$!',
          description:
          '• Expand **\$\\text{TSA} = 2xy + 2(x + y)z\$**:\n'
              '• **Top + Bottom Area:** **\$2xy = 2(${fmt(x)})(${fmt(y)}) = \\mathbf{${fmt(topBottom)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            '${fmt(topBottom)} + 2(${fmt(x)} + ${fmt(y)})z = ${fmt(tsa)}',
          ],
          isRuleRecall: true,
        ),
        SolidSurfaceStep(
          stepNumber: 2,
          ruleUsed: 'Isolate Height z',
          title: 'Step 2: Subtract \$${fmt(topBottom)}\$ and Divide by \$2(${fmt(x)} + ${fmt(y)}) = ${fmt(perimBase)}\$ → Height \$z = ${fmt(z)}$uTex\$!',
          description:
          '• **\$${fmt(perimBase)}z = ${fmt(tsa)} - ${fmt(topBottom)} = ${fmt(rem)}\$**.\n'
              '• **\$z = \\frac{${fmt(rem)}}{${fmt(perimBase)}} = \\mathbf{${fmt(z)}$uTex}\$** ✓!',
          mathLinesLaTeX: [
            'z = \\frac{${fmt(rem)}}{${fmt(perimBase)}} = \\mathbf{${fmt(z)}$uTex}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Reverse Cuboid Height: } \\text{TSA} = ${fmt(tsa)}$u2Tex, \\; x = ${fmt(x)}$uTex, \\; y = ${fmt(y)}$uTex';
      return SolidSurfaceResult(
        solidMode: 0,
        ruleRecallTitle: 'Finding Missing Cuboid Height: z = (TSA − 2xy) ÷ [2(x + y)]',
        ruleRecallBody:
        'Subtract the top and bottom rectangles (**\$2xy\$**) from the total surface area, then divide by the base perimeter **\$2(x + y)\$**!',
        finalAnswersLaTeX: {
          'Top + Bottom (2xy)': '${fmt(topBottom)}$u2Tex',
          'Missing Height (z)': '\\mathbf{${fmt(z)}$uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; z = \\mathbf{${fmt(z)}$uTex}',
        ]),
        steps: steps,
        canvasData: SolidSurfaceCanvasData(
          totalSteps: steps.length,
          solidKind: SolidSurfaceKind.cuboid,
          unit: u,
          dim1: x,
          dim2: y,
          dim3: z,
          closureCase: 0,
          baseOrEndArea: x * y,
          lateralArea: rem,
          totalSurfaceArea: tsa,
          baseHighlightSteps: const [1],
          lateralHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'z = \\frac{${fmt(tsa)} - ${fmt(topBottom)}}{${fmt(perimBase)}} = \\mathbf{${fmt(z)}$uTex}',
          card1Title: '2xy (Top/Bot)',
          card1LaTeX: '${fmt(topBottom)}$u2Tex',
          card2Title: '4 Side Walls',
          card2LaTeX: '${fmt(rem)}$u2Tex',
          card3Title: 'Height z',
          card3LaTeX: '\\mathbf{${fmt(z)}$uTex}',
          bottomSummaryLaTeX: '\\text{Height } z = \\mathbf{${fmt(z)}$uTex}',
        ),
      );
    }

    final double x = _parsePos(p1Raw, 'Length x ($u)');
    final double y = _parsePos(p2Raw, 'Width y ($u)');
    final double z = _parsePos(p3Raw, 'Height z ($u)');

    final double xy = x * y;
    final double yz = y * z;
    final double xz = x * z;
    final double wallsArea = 2.0 * (yz + xz);

    late double sa;
    late String caseName;
    late String formulaTex;
    if (closureCase == 1) {
      // Open top (5 faces: 1 bottom xy + 4 side walls)
      sa = xy + wallsArea;
      caseName = 'Open-Top Cuboid (5 Faces)';
      formulaTex = 'xy + 2(yz + xz)';
    } else if (closureCase == 2) {
      // 4 walls only (no floor, no ceiling)
      sa = wallsArea;
      caseName = '4 Walls Only (Open Top & Bottom)';
      formulaTex = '2(xz + yz) = 2(x + y)z';
    } else {
      // Closed 6 faces
      sa = 2.0 * (xy + yz + xz);
      caseName = 'Closed Cuboid (6 Faces)';
      formulaTex = '2(xy + yz + xz)';
    }

    final List<SolidSurfaceStep> steps = [
      SolidSurfaceStep(
        stepNumber: 1,
        ruleUsed: 'Compute Each Rectangular Face Area Separately',
        title: 'Step 1: Find Face Areas → Base \$xy = ${fmt(xy)}$u2Tex\$, Side \$yz = ${fmt(yz)}$u2Tex\$, Front \$xz = ${fmt(xz)}$u2Tex\$!',
        description:
        '• **Bottom / Top rectangle:** **\$xy = ${fmt(x)} \\times ${fmt(y)} = ${fmt(xy)}$u2Tex\$**.\n'
            '• **Left / Right rectangle:** **\$yz = ${fmt(y)} \\times ${fmt(z)} = ${fmt(yz)}$u2Tex\$**.\n'
            '• **Front / Back rectangle:** **\$xz = ${fmt(x)} \\times ${fmt(z)} = ${fmt(xz)}$u2Tex\$**.',
        mathLinesLaTeX: [
          'xy = ${fmt(xy)}$u2Tex, \\qquad yz = ${fmt(yz)}$u2Tex, \\qquad xz = ${fmt(xz)}$u2Tex',
        ],
        isRuleRecall: true,
      ),
      SolidSurfaceStep(
        stepNumber: 2,
        ruleUsed: 'Sum Exposed Faces for $caseName',
        title: 'Step 2: Apply \$\\text{SA} = $formulaTex\$ → **\$${fmt(sa)}$u2Tex\$**!',
        description: closureCase == 0
            ? '• **Closed 6-Face Cuboid:** **\$\\text{TSA} = 2(${fmt(xy)} + ${fmt(yz)} + ${fmt(xz)}) = 2(${fmt(xy + yz + xz)}) = \\mathbf{${fmt(sa)}$u2Tex}\$** ✓!'
            : (closureCase == 1
            ? '• **Open-Top 5-Face Box (1 Base + 4 Walls):** **\$\\text{SA} = ${fmt(xy)} + 2(${fmt(yz)} + ${fmt(xz)}) = ${fmt(xy)} + ${fmt(wallsArea)} = \\mathbf{${fmt(sa)}$u2Tex}\$** ✓!'
            : '• **4 Walls Only (Perimeter × Height):** **\$\\text{SA} = 2(${fmt(x)} + ${fmt(y)}) \\times ${fmt(z)} = \\mathbf{${fmt(sa)}$u2Tex}\$** ✓!'),
        mathLinesLaTeX: [
          if (closureCase == 0)
            '\\text{TSA} = 2(${fmt(xy)} + ${fmt(yz)} + ${fmt(xz)}) = \\mathbf{${fmt(sa)}$u2Tex}'
          else if (closureCase == 1)
            '\\text{SA} = ${fmt(xy)} + 2(${fmt(yz)} + ${fmt(xz)}) = \\mathbf{${fmt(sa)}$u2Tex}'
          else
            '\\text{SA} = 2(${fmt(yz)} + ${fmt(xz)}) = \\mathbf{${fmt(sa)}$u2Tex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{$caseName: } x = ${fmt(x)}$uTex, \\; y = ${fmt(y)}$uTex, \\; z = ${fmt(z)}$uTex';
    return SolidSurfaceResult(
      solidMode: 0,
      ruleRecallTitle: 'Cuboid Surface Area: Always Check How Many Faces Are Closed!',
      ruleRecallBody:
      '• **Closed Box (6 faces):** **\$2(xy + yz + xz)\$**  • **Open Top (5 faces):** **\$xy + 2(yz + xz)\$**  • **4 Walls Only:** **\$2(x + y)z\$**.',
      finalAnswersLaTeX: {
        '4 Side Walls': '${fmt(wallsArea)}$u2Tex',
        '1 Base Face (xy)': '${fmt(xy)}$u2Tex',
        caseName: '\\mathbf{${fmt(sa)}$u2Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\text{SA} = \\mathbf{${fmt(sa)}$u2Tex}',
      ]),
      steps: steps,
      canvasData: SolidSurfaceCanvasData(
        totalSteps: steps.length,
        solidKind: SolidSurfaceKind.cuboid,
        unit: u,
        dim1: x,
        dim2: y,
        dim3: z,
        closureCase: closureCase,
        baseOrEndArea: xy,
        lateralArea: wallsArea,
        totalSurfaceArea: sa,
        baseHighlightSteps: const [1],
        totalHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{SA} = $formulaTex = \\mathbf{${fmt(sa)}$u2Tex}',
        card1Title: 'Base (xy)',
        card1LaTeX: '${fmt(xy)}$u2Tex',
        card2Title: '4 Walls',
        card2LaTeX: '${fmt(wallsArea)}$u2Tex',
        card3Title: 'Surface Area',
        card3LaTeX: '\\mathbf{${fmt(sa)}$u2Tex}',
        bottomSummaryLaTeX: '\\text{SA} = \\mathbf{${fmt(sa)}$u2Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: CYLINDER SURFACE AREA STUDIO (Example 4 & Rev. Ex. 18 #2)
  // ===========================================================================
  static SolidSurfaceResult _solveCylinderSA({
    required int variant, // 0=Hollow Open, 1=1 End Closed, 2=2 Ends Closed, 3=Reverse Height
    required bool useDiameter,
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';

    if (variant == 3) {
      // Reverse Height h given CSA and r/d (Rev. Ex. 18 #2)
      final double csa = _parsePos(p1Raw, 'Curved Surface Area ($u²)');
      final double rawDim = _parsePos(
        p2Raw,
        useDiameter ? 'Base Diameter d ($u)' : 'Base Radius r ($u)',
      );
      final double r = useDiameter ? rawDim / 2.0 : rawDim;
      final double pi = _piVal(piMode == 2 ? 0 : piMode);
      final String piTex = _piTex(piMode == 2 ? 0 : piMode);
      final double circ = 2.0 * pi * r;
      final double h = csa / circ;

      final List<SolidSurfaceStep> steps = [
        SolidSurfaceStep(
          stepNumber: 1,
          ruleUsed: 'Substitute Into CSA = 2πrh & Isolate Height h',
          title: 'Step 1: Compute Base Circumference \$2\\pi r = 2 \\times $piTex \\times ${fmt(r)} = ${fmt(circ)}$uTex\$!',
          description:
          '${useDiameter ? '• Convert diameter to radius: **\$r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.\n' : ''}'
              '• **Base Circumference:** **\$2\\pi r = 2 \\times $piTex \\times ${fmt(r)} = \\mathbf{${fmt(circ)}$uTex}\$**.',
          mathLinesLaTeX: [
            if (useDiameter) 'r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}',
            '2\\pi r = 2 \\times $piTex \\times ${fmt(r)} = \\mathbf{${fmt(circ)}$uTex}',
          ],
          isRuleRecall: true,
        ),
        SolidSurfaceStep(
          stepNumber: 2,
          ruleUsed: 'Divide CSA by 2πr → Height h',
          title: 'Step 2: Divide \$h = \\frac{\\text{CSA}}{2\\pi r} = \\frac{${fmt(csa)}}{${fmt(circ)}} = ${fmt(h)}$uTex\$!',
          description:
          '• **\$h = \\frac{${fmt(csa)}}{${fmt(circ)}} = \\mathbf{${fmt(h)}$uTex}\$** ✓!',
          mathLinesLaTeX: [
            'h = \\frac{${fmt(csa)}}{${fmt(circ)}} = \\mathbf{${fmt(h)}$uTex}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Reverse Cylinder Height: } \\text{CSA} = ${fmt(csa)}$u2Tex, \\; r = ${fmt(r)}$uTex';
      return SolidSurfaceResult(
        solidMode: 1,
        ruleRecallTitle: 'Making Height h the Subject of CSA = 2πrh',
        ruleRecallBody:
        'Because unrolling a cylinder\'s curved wall forms a rectangle of width **\$2\\pi r\$** and height **\$h\$**, **\$h = \\frac{\\text{CSA}}{2\\pi r}\$**!',
        finalAnswersLaTeX: {
          'Base Circumference (2πr)': '${fmt(circ)}$uTex',
          'Cylinder Height (h)': '\\mathbf{${fmt(h)}$uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; h = \\mathbf{${fmt(h)}$uTex}',
        ]),
        steps: steps,
        canvasData: SolidSurfaceCanvasData(
          totalSteps: steps.length,
          solidKind: SolidSurfaceKind.cylinder,
          unit: u,
          dim1: r,
          dim2: h,
          closureCase: 0,
          baseOrEndArea: pi * r * r,
          lateralArea: csa,
          totalSurfaceArea: csa,
          lateralHighlightSteps: const [1, 2],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'h = \\frac{${fmt(csa)}}{2\\pi r} = \\mathbf{${fmt(h)}$uTex}',
          card1Title: 'Given CSA',
          card1LaTeX: '${fmt(csa)}$u2Tex',
          card2Title: 'Circumf. 2πr',
          card2LaTeX: '${fmt(circ)}$uTex',
          card3Title: 'Height h',
          card3LaTeX: '\\mathbf{${fmt(h)}$uTex}',
          bottomSummaryLaTeX: 'h = \\mathbf{${fmt(h)}$uTex}',
        ),
      );
    }

    final double rawDim = _parsePos(
      p1Raw,
      useDiameter ? 'Base Diameter d ($u)' : 'Base Radius r ($u)',
    );
    final double h = _parsePos(p2Raw, 'Height h ($u)');
    final double r = useDiameter ? rawDim / 2.0 : rawDim;
    final double pi = _piVal(piMode);

    final double csa = 2.0 * pi * r * h;
    final double oneCircle = pi * r * r;
    final double sa =
    variant == 0 ? csa : (variant == 1 ? csa + oneCircle : csa + 2.0 * oneCircle);

    final String csaDisp = _fmtPiQty(2.0 * r * h, piMode);
    final String oneCircleDisp = _fmtPiQty(r * r, piMode);
    final String saDisp = variant == 0
        ? csaDisp
        : (variant == 1
        ? _fmtPiQty(2.0 * r * h + r * r, piMode)
        : _fmtPiQty(2.0 * r * (h + r), piMode));

    final String caseTitle = variant == 0
        ? 'Hollow Cylinder (Both Ends Open)'
        : (variant == 1
        ? 'Open-Top Cylinder (1 End Closed)'
        : 'Closed Cylinder (Both Ends Closed)');

    final List<SolidSurfaceStep> steps = [
      SolidSurfaceStep(
        stepNumber: 1,
        ruleUsed: 'Curved Surface Area (Unrolled Rectangle) = 2πrh',
        title: 'Step 1: ${useDiameter ? "Halve Diameter d = ${fmt(rawDim)} → r = ${fmt(r)}, Then " : ""}Compute Curved Wall \$\\text{CSA} = 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} \\times ${fmt(h)} = $csaDisp$u2Tex\$!',
        description:
        '${useDiameter ? '• **Convert Diameter to Radius:** **\$r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.\n' : ''}'
            '• Unrolling the curved surface gives a rectangle of length **\$2\\pi r\$** and height **\$h\$**:\n'
            '• **\$\\text{CSA} = 2\\pi r h = 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} \\times ${fmt(h)} = \\mathbf{$csaDisp$u2Tex}\$**.',
        mathLinesLaTeX: [
          if (useDiameter) 'r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}',
          '\\text{CSA} = 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} \\times ${fmt(h)} = \\mathbf{$csaDisp$u2Tex}',
        ],
        isRuleRecall: true,
      ),
      if (variant > 0)
        SolidSurfaceStep(
          stepNumber: 2,
          ruleUsed: variant == 1
              ? 'Add One Circular Base (πr²)'
              : 'Add Two Circular Ends (2πr²)',
          title: variant == 1
              ? 'Step 2: Add 1 Circular Base (\$\\pi r^2 = $oneCircleDisp$u2Tex\$) → \$\\text{SA} = $csaDisp + $oneCircleDisp = $saDisp$u2Tex\$!'
              : 'Step 2: Add 2 Circular Ends (\$2\\pi r^2 = ${_fmtPiQty(2 * r * r, piMode)}$u2Tex\$) → \$\\text{TSA} = $saDisp$u2Tex\$!',
          description: variant == 1
              ? '• **Base Circle Area:** **\$\\pi r^2 = ${_piTex(piMode)} \\times (${fmt(r)})^2 = $oneCircleDisp$u2Tex\$**.\n'
              '• **Total Exposed Surface Area:** **\$\\text{SA} = $csaDisp + $oneCircleDisp = \\mathbf{$saDisp$u2Tex}\$** ✓!'
              : '• **Two Circular Ends:** **\$2\\pi r^2 = 2 \\times ${_piTex(piMode)} \\times (${fmt(r)})^2 = ${_fmtPiQty(2 * r * r, piMode)}$u2Tex\$**.\n'
              '• **Total Surface Area:** **\$\\text{TSA} = 2\\pi r(h + r) = \\mathbf{$saDisp$u2Tex}\$** ✓!',
          mathLinesLaTeX: [
            if (variant == 1)
              '\\text{SA} = 2\\pi r h + \\pi r^2 = $csaDisp + $oneCircleDisp = \\mathbf{$saDisp$u2Tex}'
            else
              '\\text{TSA} = 2\\pi r(h + r) = 2 \\times ${_piTex(piMode)} \\times ${fmt(r)}(${fmt(h)} + ${fmt(r)}) = \\mathbf{$saDisp$u2Tex}',
          ],
        ),
    ];

    final String hTex =
        '\\textbf{$caseTitle: } r = ${fmt(r)}$uTex, \\; h = ${fmt(h)}$uTex';
    return SolidSurfaceResult(
      solidMode: 1,
      ruleRecallTitle: 'Cylinder Net: 1 Curved Rectangle (2πrh) + 0, 1, or 2 Circles (πr²)',
      ruleRecallBody:
      '• **Both Ends Open (Pipe):** **\$2\\pi r h\$**  • **One End Open (Cup):** **\$2\\pi r h + \\pi r^2\$**  • **Closed Tin:** **\$2\\pi r(h + r)\$**.',
      finalAnswersLaTeX: {
        'Curved Wall (2πrh)': '$csaDisp$u2Tex',
        if (variant > 0) 'One Circular End (πr²)': '$oneCircleDisp$u2Tex',
        caseTitle: '\\mathbf{$saDisp$u2Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\text{SA} = \\mathbf{$saDisp$u2Tex}',
      ]),
      steps: steps,
      canvasData: SolidSurfaceCanvasData(
        totalSteps: steps.length,
        solidKind: SolidSurfaceKind.cylinder,
        unit: u,
        dim1: r,
        dim2: h,
        closureCase: variant,
        baseOrEndArea: oneCircle,
        lateralArea: csa,
        totalSurfaceArea: sa,
        lateralHighlightSteps: const [1],
        baseHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{SA} = \\mathbf{$saDisp$u2Tex}',
        card1Title: 'Curved 2πrh',
        card1LaTeX: '$csaDisp$u2Tex',
        card2Title: '1 End πr²',
        card2LaTeX: '$oneCircleDisp$u2Tex',
        card3Title: 'Surface Area',
        card3LaTeX: '\\mathbf{$saDisp$u2Tex}',
        bottomSummaryLaTeX: '$caseTitle = \\mathbf{$saDisp$u2Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: CONE & SECTOR-FOLDED CONE SURFACE AREA (Example 5, Ex. 18.1 #5, #7, #10)
  // ===========================================================================
  static SolidSurfaceResult _solveConeSA({
    required int variant, // 0=r/d & Slant l, 1=r/d & Height h, 2=Sector l & θ
    required bool useDiameter,
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';

    late double r;
    late double l;
    late double h;
    double? sectorTheta;

    if (variant == 0) {
      final double rawDim = _parsePos(
        p1Raw,
        useDiameter ? 'Base Diameter d ($u)' : 'Base Radius r ($u)',
      );
      r = useDiameter ? rawDim / 2.0 : rawDim;
      l = _parsePos(p2Raw, 'Slant Height l ($u)');
      if (l <= r) {
        throw FormatException(
          'Slant height l (${fmt(l)} $u) must be strictly greater than base radius r (${fmt(r)} $u)!',
        );
      }
      h = math.sqrt(l * l - r * r);
    } else if (variant == 1) {
      final double rawDim = _parsePos(
        p1Raw,
        useDiameter ? 'Base Diameter d ($u)' : 'Base Radius r ($u)',
      );
      r = useDiameter ? rawDim / 2.0 : rawDim;
      h = _parsePos(p2Raw, 'Perpendicular Height h ($u)');
      l = math.sqrt(r * r + h * h);
    } else {
      // Folded from circular sector of radius l and central angle θ (Ex. 18.1 #7 WAEC)
      l = _parsePos(p1Raw, 'Sector Radius / Slant Height l ($u)');
      sectorTheta = _parsePos(p2Raw, 'Sector Central Angle θ (°)');
      if (sectorTheta >= 360.0) {
        throw const FormatException('Sector angle θ must be strictly between 0° and 360°.');
      }
      r = (sectorTheta / 360.0) * l;
      h = math.sqrt(l * l - r * r);
    }

    final double pi = _piVal(piMode);
    final double csa = pi * r * l;
    final double baseArea = pi * r * r;
    final double tsa = csa + baseArea;

    final String csaDisp = _fmtPiQty(r * l, piMode);
    final String baseDisp = _fmtPiQty(r * r, piMode);
    final String tsaDisp = _fmtPiQty(r * (l + r), piMode);

    final List<SolidSurfaceStep> steps = [
      SolidSurfaceStep(
        stepNumber: 1,
        ruleUsed: variant == 2
            ? 'Find Cone Base Radius from Sector: r = (θ / 360°) × l'
            : (variant == 1
            ? 'Find Slant Height l via Pythagoras: l = √(r² + h²)'
            : 'Identify Cone Base Radius r & Slant Height l'),
        title: variant == 2
            ? 'Step 1: Equate Sector Arc to Base Circumference → \$r = \\frac{${fmt(sectorTheta!)}^\\circ}{360^\\circ} \\times ${fmt(l)} = ${fmt(r)}$uTex\$!'
            : (variant == 1
            ? 'Step 1: Derive Slant Height \$l = \\sqrt{${fmt(r)}^2 + ${fmt(h)}^2} = ${fmt(l)}$uTex\$!'
            : 'Step 1: Identify \$r = ${fmt(r)}$uTex\$ and Slant Height \$l = ${fmt(l)}$uTex\$!'),
        description: variant == 2
            ? '• When the sector folds into a cone, sector radius **\$l = ${fmt(l)}$uTex\$** becomes the slant height and **\$r = \\frac{${fmt(sectorTheta!)}^\\circ}{360^\\circ} \\times ${fmt(l)} = \\mathbf{${fmt(r)}$uTex}\$**.'
            : (variant == 1
            ? '• **\$l = \\sqrt{${fmt(r)}^2 + ${fmt(h)}^2} = \\sqrt{${fmt(r * r)} + ${fmt(h * h)}} = \\sqrt{${fmt(r * r + h * h)}} = \\mathbf{${fmt(l)}$uTex}\$**.'
            : '• Given base radius **\$r = ${fmt(r)}$uTex\$** and slant height **\$l = ${fmt(l)}$uTex\$**.'),
        mathLinesLaTeX: [
          if (variant == 2)
            'r = \\frac{${fmt(sectorTheta!)}^\\circ}{360^\\circ} \\times ${fmt(l)} = \\mathbf{${fmt(r)}$uTex}'
          else if (variant == 1)
            'l = \\sqrt{${fmt(r)}^2 + ${fmt(h)}^2} = \\mathbf{${fmt(l)}$uTex}'
          else
            'r = ${fmt(r)}$uTex, \\qquad l = ${fmt(l)}$uTex',
        ],
        isRuleRecall: true,
      ),
      SolidSurfaceStep(
        stepNumber: 2,
        ruleUsed: 'Curved Surface Area of Cone = πrl',
        title: 'Step 2: Calculate Curved Surface Area \$\\text{CSA} = ${_piTex(piMode)} \\times ${fmt(r)} \\times ${fmt(l)} = $csaDisp$u2Tex\$!',
        description:
        '• **\$\\text{CSA} = \\pi r l = ${_piTex(piMode)} \\times ${fmt(r)} \\times ${fmt(l)} = \\mathbf{$csaDisp$u2Tex}\$**.',
        mathLinesLaTeX: [
          '\\text{CSA} = ${_piTex(piMode)} \\times ${fmt(r)} \\times ${fmt(l)} = \\mathbf{$csaDisp$u2Tex}',
        ],
      ),
      SolidSurfaceStep(
        stepNumber: 3,
        ruleUsed: 'Total Surface Area of Solid Cone = πrl + πr² = πr(l + r)',
        title: 'Step 3: Add Circular Base (\$\\pi r^2 = $baseDisp$u2Tex\$) → \$\\text{TSA} = $tsaDisp$u2Tex\$!',
        description:
        '• **Circular Base:** **\$\\pi r^2 = ${_piTex(piMode)} \\times (${fmt(r)})^2 = $baseDisp$u2Tex\$**.\n'
            '• **Total Surface Area:** **\$\\text{TSA} = \\pi r(l + r) = ${_piTex(piMode)} \\times ${fmt(r)}(${fmt(l)} + ${fmt(r)}) = \\mathbf{$tsaDisp$u2Tex}\$** ✓!',
        mathLinesLaTeX: [
          '\\text{TSA} = $csaDisp + $baseDisp = \\mathbf{$tsaDisp$u2Tex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Cone Surface Area: } r = ${fmt(r)}$uTex, \\; l = ${fmt(l)}$uTex';
    return SolidSurfaceResult(
      solidMode: 2,
      ruleRecallTitle: 'Cone Surface Area: CSA = πrl & TSA = πr(l + r)',
      ruleRecallBody:
      'A solid cone\'s net consists of a **curved sector** (**\$\\pi r l\$**) plus **1 circular base** (**\$\\pi r^2\$**).',
      finalAnswersLaTeX: {
        'Base Radius (r)': '${fmt(r)}$uTex',
        'Slant Height (l)': '${fmt(l)}$uTex',
        'Curved Surface Area': '\\mathbf{$csaDisp$u2Tex}',
        'Total Surface Area': '\\mathbf{$tsaDisp$u2Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{CSA} = \\mathbf{$csaDisp$u2Tex}, \\qquad \\text{TSA} = \\mathbf{$tsaDisp$u2Tex}',
      ]),
      steps: steps,
      canvasData: SolidSurfaceCanvasData(
        totalSteps: steps.length,
        solidKind: SolidSurfaceKind.cone,
        unit: u,
        dim1: r,
        dim2: h,
        dim3: l,
        baseOrEndArea: baseArea,
        lateralArea: csa,
        totalSurfaceArea: tsa,
        lateralHighlightSteps: const [2],
        baseHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{CSA} = \\mathbf{$csaDisp$u2Tex} \\quad | \\quad \\text{TSA} = \\mathbf{$tsaDisp$u2Tex}',
        card1Title: 'Curved πrl',
        card1LaTeX: '\\mathbf{$csaDisp$u2Tex}',
        card2Title: 'Base πr²',
        card2LaTeX: '$baseDisp$u2Tex',
        card3Title: 'Total SA',
        card3LaTeX: '\\mathbf{$tsaDisp$u2Tex}',
        bottomSummaryLaTeX:
        '\\text{CSA} = \\mathbf{$csaDisp$u2Tex}, \\quad \\text{TSA} = \\mathbf{$tsaDisp$u2Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: TRIANGULAR & TRAPEZOIDAL PRISM SURFACE AREA (Example 6, Ex. 18.1 #6, #8)
  // ===========================================================================
  static SolidSurfaceResult _solvePrismSA({
    required int variant, // 0=Right-Triangular, 1=General Triangular (SSS), 2=Trapezoidal
    required String u,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
    String typoNote = '',
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';

    if (variant == 2) {
      // Trapezoidal Prism (Example 6: parallel top a, parallel bottom b, slant s, length L)
      final double a = _parsePos(p1Raw, 'Top Parallel Side a ($u)');
      final double b = _parsePos(p2Raw, 'Bottom Parallel Side b ($u)');
      final double slant = _parsePos(p3Raw, 'Slanted Side s ($u)');
      final double length = _parsePos(p4Raw, 'Prism Length L ($u)');

      final double diff = (b - a).abs();
      if (slant <= diff + 1e-6) {
        throw FormatException(
          'Slanted side s (${fmt(slant)} $u) must exceed the horizontal offset |b − a| (${fmt(diff)} $u)!',
        );
      }
      final double h = math.sqrt(slant * slant - diff * diff);
      final double trapArea = 0.5 * (a + b) * h;
      final double twoEnds = 2.0 * trapArea;
      final double perimTrap = a + b + h + slant;
      final double lateralArea = perimTrap * length;
      final double tsa = twoEnds + lateralArea;

      final List<SolidSurfaceStep> steps = [
        SolidSurfaceStep(
          stepNumber: 1,
          ruleUsed: 'Find Perpendicular Height h of Trapezium via Pythagoras',
          title: 'Step 1: Compute Trapezium Height \$h = \\sqrt{${fmt(slant)}^2 - ${fmt(diff)}^2} = ${fmt(h)}$uTex\$!',
          description:
          '• Horizontal overhang **\$|${fmt(b)} - ${fmt(a)}| = ${fmt(diff)}$uTex\$**.\n'
              '• **\$h = \\sqrt{${fmt(slant)}^2 - ${fmt(diff)}^2} = \\sqrt{${fmt(slant * slant)} - ${fmt(diff * diff)}} = \\sqrt{${fmt(slant * slant - diff * diff)}} = \\mathbf{${fmt(h)}$uTex}\$**.',
          mathLinesLaTeX: [
            'h = \\sqrt{${fmt(slant)}^2 - ${fmt(diff)}^2} = \\mathbf{${fmt(h)}$uTex}',
          ],
          isRuleRecall: true,
        ),
        SolidSurfaceStep(
          stepNumber: 2,
          ruleUsed: 'Area of Both Congruent Trapezium Ends = 2 × ½(a + b)h',
          title: 'Step 2: Find Both Trapezium Ends → \$2 \\times \\frac{1}{2}(${fmt(a)} + ${fmt(b)})(${fmt(h)}) = ${fmt(twoEnds)}$u2Tex\$!',
          description:
          '• **One Trapezium End:** **\$\\frac{1}{2}(${fmt(a)} + ${fmt(b)})(${fmt(h)}) = ${fmt(trapArea)}$u2Tex\$**.\n'
              '• **Both Ends Combined:** **\$2 \\times ${fmt(trapArea)} = \\mathbf{${fmt(twoEnds)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            '2 \\times A_{\\text{trapezium}} = (${fmt(a)} + ${fmt(b)})(${fmt(h)}) = \\mathbf{${fmt(twoEnds)}$u2Tex}',
          ],
        ),
        SolidSurfaceStep(
          stepNumber: 3,
          ruleUsed: 'Sum All 4 Rectangular Side Faces + Both Ends = TSA',
          title: 'Step 3: Add 4 Rectangular Faces (\$${fmt(lateralArea)}$u2Tex\$) + Both Ends (\$${fmt(twoEnds)}$u2Tex\$) → \$\\text{TSA} = ${fmt(tsa)}$u2Tex\$!',
          description:
          '• **4 Rectangular Side Faces:** **\$(${fmt(b)} \\times ${fmt(length)}) + (${fmt(a)} \\times ${fmt(length)}) + (${fmt(slant)} \\times ${fmt(length)}) + (${fmt(h)} \\times ${fmt(length)}) = ${fmt(b * length)} + ${fmt(a * length)} + ${fmt(slant * length)} + ${fmt(h * length)} = \\mathbf{${fmt(lateralArea)}$u2Tex}\$**.\n'
              '• **Total Surface Area:** **\$\\text{TSA} = ${fmt(twoEnds)} + ${fmt(lateralArea)} = \\mathbf{${fmt(tsa)}$u2Tex}\$** ✓!',
          mathLinesLaTeX: [
            '\\text{TSA} = ${fmt(twoEnds)} + ${fmt(lateralArea)} = \\mathbf{${fmt(tsa)}$u2Tex}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Trapezoidal Prism SA: } a = ${fmt(a)}, \\; b = ${fmt(b)}, \\; L = ${fmt(length)}$uTex';
      return SolidSurfaceResult(
        solidMode: 3,
        ruleRecallTitle: 'Universal Prism Surface Area Formula: TSA = 2(Base Area) + (Base Perimeter × Length)',
        ruleRecallBody:
        'Every uniform prism has **2 identical end polygons** plus **rectangular side walls** whose total area equals **(Perimeter of Cross-Section) × (Length)**!',
        finalAnswersLaTeX: {
          'Trapezium Height (h)': '${fmt(h)}$uTex',
          'Both Ends (2 × Trap)': '${fmt(twoEnds)}$u2Tex',
          '4 Side Rectangles': '${fmt(lateralArea)}$u2Tex',
          'Total Surface Area': '\\mathbf{${fmt(tsa)}$u2Tex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\text{TSA} = \\mathbf{${fmt(tsa)}$u2Tex}',
        ]),
        steps: steps,
        canvasData: SolidSurfaceCanvasData(
          totalSteps: steps.length,
          solidKind: SolidSurfaceKind.trapezoidalPrism,
          unit: u,
          dim1: a,
          dim2: b,
          dim3: h,
          dim4: length,
          baseOrEndArea: trapArea,
          lateralArea: lateralArea,
          totalSurfaceArea: tsa,
          baseHighlightSteps: const [2],
          lateralHighlightSteps: const [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '\\text{TSA} = ${fmt(twoEnds)} + ${fmt(lateralArea)} = \\mathbf{${fmt(tsa)}$u2Tex}',
          card1Title: '2 Ends Area',
          card1LaTeX: '${fmt(twoEnds)}$u2Tex',
          card2Title: '4 Side Walls',
          card2LaTeX: '${fmt(lateralArea)}$u2Tex',
          card3Title: 'Total SA',
          card3LaTeX: '\\mathbf{${fmt(tsa)}$u2Tex}',
          bottomSummaryLaTeX:
          '\\text{TSA} = \\mathbf{${fmt(tsa)}$u2Tex}',
        ),
      );
    }

    // Triangular Prism: variant 0 = Right-Triangular (legs a, b & length L),
    //                   variant 1 = General Triangular (sides a, b, c & length L)
    late double a;
    late double b;
    late double c;
    late double length;
    late double triArea;

    if (variant == 0) {
      a = _parsePos(p1Raw, 'Right-Triangle Leg a ($u)');
      b = _parsePos(p2Raw, 'Right-Triangle Leg b ($u)');
      length = _parsePos(p3Raw, 'Prism Length L ($u)');
      c = math.sqrt(a * a + b * b);
      triArea = 0.5 * a * b;
    } else {
      a = _parsePos(p1Raw, 'Triangle Side a ($u)');
      b = _parsePos(p2Raw, 'Triangle Side b ($u)');
      c = _parsePos(p3Raw, 'Triangle Side c ($u)');
      length = _parsePos(p4Raw, 'Prism Length L ($u)');
      if (a + b <= c || a + c <= b || b + c <= a) {
        throw const FormatException(
          'Invalid triangle cross-section: sum of any two sides must exceed the third side.',
        );
      }
      final double s = 0.5 * (a + b + c);
      triArea = math.sqrt(s * (s - a) * (s - b) * (s - c));
    }

    final double twoTriangles = 2.0 * triArea;
    final double triPerim = a + b + c;
    final double lateralArea = triPerim * length;
    final double tsa = twoTriangles + lateralArea;

    final List<SolidSurfaceStep> steps = [
      SolidSurfaceStep(
        stepNumber: 1,
        ruleUsed: variant == 0
            ? 'Find Hypotenuse c via Pythagoras & Triangle Area = ½ab'
            : "Find Triangle Cross-Section Area via Heron's Formula",
        title: variant == 0
            ? 'Step 1: Find Hypotenuse \$c = \\sqrt{${fmt(a)}^2 + ${fmt(b)}^2} = ${fmt(c)}$uTex\$ & Both Ends \$2 \\times \\frac{1}{2}(${fmt(a)})(${fmt(b)}) = ${fmt(twoTriangles)}$u2Tex\$!'
            : 'Step 1: Compute Cross-Section Area \$A_{\\triangle} = ${fmt(triArea)}$u2Tex\$ (Both Ends = **\$${fmt(twoTriangles)}$u2Tex\$**)!',
        description: variant == 0
            ? '• **Hypotenuse:** **\$c = \\sqrt{${fmt(a)}^2 + ${fmt(b)}^2} = \\sqrt{${fmt(a * a + b * b)}} = \\mathbf{${fmt(c)}$uTex}\$**.\n'
            '• **One Triangular End:** **\$\\frac{1}{2}(${fmt(a)})(${fmt(b)}) = ${fmt(triArea)}$u2Tex\$**.\n'
            '• **Both Triangular Ends:** **\$2 \\times ${fmt(triArea)} = \\mathbf{${fmt(twoTriangles)}$u2Tex}\$**.'
            : '• **Semi-perimeter:** **\$s = \\frac{${fmt(a)} + ${fmt(b)} + ${fmt(c)}}{2} = ${fmt(0.5 * triPerim)}$uTex\$**.\n'
            '• **Both Triangular Ends:** **\$2 \\times ${fmt(triArea)} = \\mathbf{${fmt(twoTriangles)}$u2Tex}\$**.',
        mathLinesLaTeX: [
          if (variant == 0)
            'c = \\sqrt{${fmt(a)}^2 + ${fmt(b)}^2} = \\mathbf{${fmt(c)}$uTex}, \\qquad 2A_{\\triangle} = \\mathbf{${fmt(twoTriangles)}$u2Tex}'
          else
            '2A_{\\triangle} = 2(${fmt(triArea)}) = \\mathbf{${fmt(twoTriangles)}$u2Tex}',
        ],
        isRuleRecall: true,
      ),
      SolidSurfaceStep(
        stepNumber: 2,
        ruleUsed: '3 Rectangular Side Faces = (a + b + c) × Length',
        title: 'Step 2: Multiply Triangle Perimeter (\$${fmt(a)} + ${fmt(b)} + ${fmt(c)} = ${fmt(triPerim)}$uTex\$) by Length \$${fmt(length)}$uTex\$ → \$${fmt(lateralArea)}$u2Tex\$!',
        description:
        '• Unrolling the 3 side rectangles forms one wide rectangle of width **\$${fmt(triPerim)}$uTex\$** and length **\$${fmt(length)}$uTex\$**:\n'
            '• **3 Rectangular Walls:** **\$(${fmt(a)} + ${fmt(b)} + ${fmt(c)}) \\times ${fmt(length)} = ${fmt(triPerim)} \\times ${fmt(length)} = \\mathbf{${fmt(lateralArea)}$u2Tex}\$**.',
        mathLinesLaTeX: [
          '\\text{Lateral Area} = (${fmt(a)} + ${fmt(b)} + ${fmt(c)}) \\times ${fmt(length)} = \\mathbf{${fmt(lateralArea)}$u2Tex}',
        ],
      ),
      SolidSurfaceStep(
        stepNumber: 3,
        ruleUsed: 'Total Surface Area = 2 Triangular Ends + 3 Rectangular Walls',
        title: 'Step 3: Add Both Ends + 3 Walls → \$\\text{TSA} = ${fmt(twoTriangles)} + ${fmt(lateralArea)} = ${fmt(tsa)}$u2Tex\$!',
        description:
        '• **Total Surface Area (all 5 faces):** **\$\\text{TSA} = ${fmt(twoTriangles)} + ${fmt(lateralArea)} = \\mathbf{${fmt(tsa)}$u2Tex}\$** ✓!',
        mathLinesLaTeX: [
          '\\text{TSA} = ${fmt(twoTriangles)} + ${fmt(lateralArea)} = \\mathbf{${fmt(tsa)}$u2Tex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Triangular Prism SA: } \\triangle(${fmt(a)}, ${fmt(b)}, ${fmt(c)}), \\; L = ${fmt(length)}$uTex';
    return SolidSurfaceResult(
      solidMode: 3,
      ruleRecallTitle: 'Triangular Prism Net: 2 Congruent Triangles + 3 Rectangles (5 Faces Total)',
      ruleRecallBody:
      'Never forget the **third side** of the triangle when computing the 3 rectangular walls: **\$\\text{TSA} = 2A_{\\triangle} + (a + b + c)L\$**!',
      typoNotice: typoNote,
      finalAnswersLaTeX: {
        'Triangle Sides': '${fmt(a)}, \\; ${fmt(b)}, \\; ${fmt(c)}$uTex',
        '2 Triangular Ends': '${fmt(twoTriangles)}$u2Tex',
        '3 Rectangular Walls': '${fmt(lateralArea)}$u2Tex',
        'Total Surface Area': '\\mathbf{${fmt(tsa)}$u2Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\text{TSA} = ${fmt(twoTriangles)} + ${fmt(lateralArea)} = \\mathbf{${fmt(tsa)}$u2Tex}',
      ]),
      steps: steps,
      canvasData: SolidSurfaceCanvasData(
        totalSteps: steps.length,
        solidKind: SolidSurfaceKind.triangularPrism,
        unit: u,
        dim1: a,
        dim2: b,
        dim3: c,
        dim4: length,
        baseOrEndArea: triArea,
        lateralArea: lateralArea,
        totalSurfaceArea: tsa,
        baseHighlightSteps: const [1],
        lateralHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{TSA} = ${fmt(twoTriangles)} + ${fmt(lateralArea)} = \\mathbf{${fmt(tsa)}$u2Tex}',
        card1Title: '2 Ends (2A)',
        card1LaTeX: '${fmt(twoTriangles)}$u2Tex',
        card2Title: '3 Rectangles',
        card2LaTeX: '${fmt(lateralArea)}$u2Tex',
        card3Title: 'Total SA',
        card3LaTeX: '\\mathbf{${fmt(tsa)}$u2Tex}',
        bottomSummaryLaTeX:
        '\\text{TSA} = \\mathbf{${fmt(tsa)}$u2Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: REGULAR SQUARE-BASED PYRAMID SURFACE AREA (Example 7 & Ex. 18.1 #9)
  // ===========================================================================
  static SolidSurfaceResult _solveSquarePyramidSA({
    required int variant, // 0 = Given Base Side s & Height h, 1 = Given Base Side s & Face Slant l_face
    required String u,
    required String p1Raw,
    required String p2Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final double s = _parsePos(p1Raw, 'Square Base Side s ($u)');
    final double halfS = s / 2.0;

    late double h;
    late double faceSlant;
    if (variant == 0) {
      h = _parsePos(p2Raw, 'Perpendicular Height h ($u)');
      faceSlant = math.sqrt(h * h + halfS * halfS);
    } else {
      faceSlant = _parsePos(p2Raw, 'Triangular Face Slant Height l_face ($u)');
      if (faceSlant <= halfS) {
        throw FormatException(
          'Face slant height (${fmt(faceSlant)} $u) must exceed half the base side s/2 (${fmt(halfS)} $u)!',
        );
      }
      h = math.sqrt(faceSlant * faceSlant - halfS * halfS);
    }

    // Slant corner edge e from apex to base vertex: e² = h² + (s/2)² + (s/2)² = h² + s²/2
    final double slantEdge = math.sqrt(h * h + 2.0 * halfS * halfS);
    final double baseArea = s * s;
    final double oneTriArea = 0.5 * s * faceSlant;
    final double fourTriArea = 4.0 * oneTriArea;
    final double tsa = baseArea + fourTriArea;

    final List<SolidSurfaceStep> steps = [
      SolidSurfaceStep(
        stepNumber: 1,
        ruleUsed: 'Square Base Area = s²',
        title: 'Step 1: Compute Square Base Area → \$A_{\\text{base}} = (${fmt(s)})^2 = ${fmt(baseArea)}$u2Tex\$!',
        description:
        '• **Square Base:** **\$A_{\\text{base}} = ${fmt(s)} \\times ${fmt(s)} = \\mathbf{${fmt(baseArea)}$u2Tex}\$**.',
        mathLinesLaTeX: [
          'A_{\\text{base}} = (${fmt(s)})^2 = \\mathbf{${fmt(baseArea)}$u2Tex}',
        ],
        isRuleRecall: true,
      ),
      SolidSurfaceStep(
        stepNumber: 2,
        ruleUsed: 'Face Slant Height l_face = √[h² + (s/2)²] vs. Corner Slant Edge e = √[h² + s²/2]',
        title: variant == 0
            ? 'Step 2: Find Face Slant Height \$l_{\\text{face}} = \\sqrt{${fmt(h)}^2 + ${fmt(halfS)}^2} = ${fmt(faceSlant)}$uTex\$ (Corner Edge \$e = ${fmt(slantEdge)}$uTex\$)!'
            : 'Step 2: Identify Face Slant Height \$l_{\\text{face}} = ${fmt(faceSlant)}$uTex\$ (Height \$h = ${fmt(h)}$uTex\$, Corner Edge \$e = ${fmt(slantEdge)}$uTex\$)!',
        description:
        '• **Exam Guardrail:** Do NOT confuse the **face slant height \$l_{\\text{face}}\$** (to the midpoint of a base edge, used for triangle area) with the **slant corner edge \$e\$** (to a base corner)!\n'
            '• **Face Slant Height:** **\$l_{\\text{face}} = \\sqrt{${fmt(h)}^2 + (${fmt(halfS)})^2} = \\sqrt{${fmt(h * h + halfS * halfS)}} = \\mathbf{${fmt(faceSlant)}$uTex}\$**.\n'
            '• **Slant Corner Edge:** **\$e = \\sqrt{${fmt(h)}^2 + 2(${fmt(halfS)})^2} = \\sqrt{${fmt(h * h + 2 * halfS * halfS)}} = \\mathbf{${fmt(slantEdge)}$uTex}\$**.',
        mathLinesLaTeX: [
          'l_{\\text{face}} = \\sqrt{${fmt(h)}^2 + ${fmt(halfS)}^2} = \\mathbf{${fmt(faceSlant)}$uTex}',
          'e_{\\text{edge}} = \\sqrt{${fmt(h)}^2 + 2(${fmt(halfS)})^2} = \\mathbf{${fmt(slantEdge)}$uTex}',
        ],
      ),
      SolidSurfaceStep(
        stepNumber: 3,
        ruleUsed: '4 Congruent Triangular Faces + Square Base = TSA',
        title: 'Step 3: Add 4 Triangles (\$4 \\times \\frac{1}{2}(${fmt(s)})(${fmt(faceSlant)}) = ${fmt(fourTriArea)}$u2Tex\$) + Base (\$${fmt(baseArea)}$u2Tex\$) → \$\\text{TSA} = ${fmt(tsa)}$u2Tex\$!',
        description:
        '• **Area of 1 Triangle:** **\$\\frac{1}{2} \\times ${fmt(s)} \\times ${fmt(faceSlant)} = ${fmt(oneTriArea)}$u2Tex\$**.\n'
            '• **4 Congruent Triangles:** **\$4 \\times ${fmt(oneTriArea)} = \\mathbf{${fmt(fourTriArea)}$u2Tex}\$**.\n'
            '• **Total Surface Area:** **\$\\text{TSA} = ${fmt(baseArea)} + ${fmt(fourTriArea)} = \\mathbf{${fmt(tsa)}$u2Tex}\$** ✓!',
        mathLinesLaTeX: [
          '4A_{\\triangle} = 4 \\times \\frac{1}{2}(${fmt(s)})(${fmt(faceSlant)}) = \\mathbf{${fmt(fourTriArea)}$u2Tex}',
          '\\text{TSA} = ${fmt(baseArea)} + ${fmt(fourTriArea)} = \\mathbf{${fmt(tsa)}$u2Tex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Square Pyramid SA: } s = ${fmt(s)}$uTex, \\; h = ${fmt(h)}$uTex';
    return SolidSurfaceResult(
      solidMode: 4,
      ruleRecallTitle: 'Pyramid Guardrail: Use Face Slant Height l_face = √[h² + (s/2)²] for Area!',
      ruleRecallBody:
      'A square-based pyramid unfolds into **1 central square (\$s^2\$)** + **4 congruent isosceles triangles (\$4 \\times \\frac{1}{2}s \\cdot l_{\\text{face}}\$)**.',
      finalAnswersLaTeX: {
        'Face Slant Height (l_face)': '\\mathbf{${fmt(faceSlant)}$uTex}',
        'Slant Corner Edge (e)': '${fmt(slantEdge)}$uTex',
        '4 Triangular Faces': '${fmt(fourTriArea)}$u2Tex',
        'Total Surface Area': '\\mathbf{${fmt(tsa)}$u2Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'l_{\\text{face}} = ${fmt(faceSlant)}$uTex, \\quad e = ${fmt(slantEdge)}$uTex, \\quad \\text{TSA} = \\mathbf{${fmt(tsa)}$u2Tex}',
      ]),
      steps: steps,
      canvasData: SolidSurfaceCanvasData(
        totalSteps: steps.length,
        solidKind: SolidSurfaceKind.squarePyramid,
        unit: u,
        dim1: s,
        dim2: h,
        dim3: faceSlant,
        dim4: slantEdge,
        baseOrEndArea: baseArea,
        lateralArea: fourTriArea,
        totalSurfaceArea: tsa,
        baseHighlightSteps: const [1],
        lateralHighlightSteps: const [2, 3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'l_{\\text{face}} = ${fmt(faceSlant)}$uTex \\; | \\; e = ${fmt(slantEdge)}$uTex \\; | \\; \\text{TSA} = \\mathbf{${fmt(tsa)}$u2Tex}',
        card1Title: 'Face Slant l',
        card1LaTeX: '${fmt(faceSlant)}$uTex',
        card2Title: '4 Triangles',
        card2LaTeX: '${fmt(fourTriArea)}$u2Tex',
        card3Title: 'Total SA',
        card3LaTeX: '\\mathbf{${fmt(tsa)}$u2Tex}',
        bottomSummaryLaTeX:
        '\\text{TSA} = ${fmt(baseArea)} + ${fmt(fourTriArea)} = \\mathbf{${fmt(tsa)}$u2Tex}',
      ),
    );
  }
}