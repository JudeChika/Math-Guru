import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'areas_perimeters_models.dart';

class AreasPerimetersLogic {
  static const List<String> shapeNames = [
    'Circle',
    'Square',
    'Rectangle',
    'Parallelogram',
    'Rhombus',
    'Triangle',
    'Trapezium',
  ];

  static const List<String> units = ['cm', 'm', 'mm'];

  // ===========================================================================
  // CURATED SS1 & WAEC PRESETS (Zero textbook page numbers!)
  // ===========================================================================
  static const List<AreaPerimPreset> examPresets = [
    // Mode 0: Standard Plane Shapes
    AreaPerimPreset(
      chipLabel: "Circle: r = 10.5 cm (π = 22/7)",
      toolMode: 0,
      shapeIndex: 0,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "10.5",
    ),
    AreaPerimPreset(
      chipLabel: "Square: Side s = 26.4 cm",
      toolMode: 0,
      shapeIndex: 1,
      variant: 0,
      unit: 'cm',
      p1: "26.4",
    ),
    AreaPerimPreset(
      chipLabel: "Parallelogram Altitude: Sides 10 & 15.5 cm, ∠35°",
      toolMode: 0,
      shapeIndex: 3,
      variant: 1,
      unit: 'cm',
      p1: "15.5",
      p2: "10",
      p3: "35",
    ),
    AreaPerimPreset(
      chipLabel: "Rhombus: Diagonals d₁ = 8 cm, d₂ = 6 cm",
      toolMode: 0,
      shapeIndex: 4,
      variant: 0,
      unit: 'cm',
      p1: "8",
      p2: "6",
    ),
    AreaPerimPreset(
      chipLabel: "Triangle (SAS): a = 14 cm, c = 16 cm, ∠30°",
      toolMode: 0,
      shapeIndex: 5,
      variant: 1,
      unit: 'cm',
      p1: "14",
      p2: "16",
      p3: "30",
    ),
    AreaPerimPreset(
      chipLabel: "Trapezium: Parallel 5 & 9 cm, h = 3 cm (Isosceles)",
      toolMode: 0,
      shapeIndex: 6,
      variant: 2,
      unit: 'cm',
      p1: "5",
      p2: "9",
      p3: "3",
    ),

    // Mode 1: Reverse Mensuration & Word Problems
    AreaPerimPreset(
      chipLabel: "Reverse Circle: Area = 205 cm² → Find r",
      toolMode: 1,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "205",
    ),
    AreaPerimPreset(
      chipLabel: "Reverse Circle: Circumference = 90 cm → Find r",
      toolMode: 1,
      variant: 1,
      piMode: 0,
      unit: 'cm',
      p1: "90",
    ),
    AreaPerimPreset(
      chipLabel: "Garden Word Problem: l = 2w, Perimeter = 72 m",
      toolMode: 1,
      variant: 2,
      unit: 'm',
      p1: "72",
      p2: "2",
      p3: "0",
    ),

    // Mode 2: Compound & Cut-Out Shapes
    AreaPerimPreset(
      chipLabel: "Semicircle: Diameter d = 10 cm (π = 22/7)",
      toolMode: 2,
      variant: 1,
      piMode: 0,
      unit: 'cm',
      p1: "10",
      p2: "0",
      p3: "1",
    ),
    AreaPerimPreset(
      chipLabel: "WAEC Arch Window: Rect 70×50 cm + Semicircle",
      toolMode: 2,
      variant: 1,
      piMode: 0,
      unit: 'cm',
      p1: "70",
      p2: "50",
      p3: "1",
    ),
    AreaPerimPreset(
      chipLabel: "L-Shape Cut-Out: 5×3 cm minus 3×1 cm Notch",
      toolMode: 2,
      variant: 0,
      unit: 'cm',
      p1: "5",
      p2: "3",
      p3: "3",
      p4: "1",
    ),
    AreaPerimPreset(
      chipLabel: "Concentric Ring: R = 5 cm, r = 2 cm (π = 22/7)",
      toolMode: 2,
      variant: 3,
      piMode: 0,
      unit: 'cm',
      p1: "5",
      p2: "2",
    ),

    // Mode 3: Same-Base Between-Parallels Theorem
    AreaPerimPreset(
      chipLabel: "Parallel Theorem: Parallelogram ABEF = 43.5 cm²",
      toolMode: 3,
      variant: 1,
      unit: 'cm',
      p1: "8.7",
      p2: "5",
      p3: "3.5",
    ),
    AreaPerimPreset(
      chipLabel: "Parallel Theorem: △PXY = △QXY (Base 8 cm, h = 5 cm)",
      toolMode: 3,
      variant: 0,
      unit: 'cm',
      p1: "8",
      p2: "5",
      p3: "4",
    ),

    // Mode 4: 7-Shape Reference Matrix
    AreaPerimPreset(
      chipLabel: "7-Shape Formula Matrix (Tap Any Shape!)",
      toolMode: 4,
    ),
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
    if (s.contains('/')) {
      final parts = s.split('/');
      if (parts.length == 2) {
        final double? a = double.tryParse(parts[0].trim());
        final double? b = double.tryParse(parts[1].trim());
        if (a != null && b != null && b != 0) return a / b;
      }
    }
    final double? v = double.tryParse(s);
    if (v == null) {
      throw FormatException('"$raw" is not a valid number.');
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
    final RegExp symReg = RegExp(r'(°|→|≈|∠|⊥|∥|½|−|×|÷|=|≠|≤|≥|²|³|√|Δ|π|θ|α|β)');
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
          case '³':
            out.write('^{3}');
            break;
          case '√':
            out.write('\\sqrt{}');
            break;
          case 'Δ':
            out.write('\\triangle ');
            break;
          case 'π':
            out.write('\\pi');
            break;
          case 'θ':
            out.write('\\theta');
            break;
          case 'α':
            out.write('\\alpha');
            break;
          case 'β':
            out.write('\\beta');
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
      List<AreaPerimStep> steps,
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
  static AreaPerimResult solve({
    required int toolMode,
    int shapeIndex = 0,
    int variant = 0,
    int piMode = 0,
    String unit = 'cm',
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    String p5Raw = '',
  }) {
    try {
      switch (toolMode) {
        case 0:
          return _solveStandardShape(
            shapeIndex: shapeIndex.clamp(0, 6),
            variant: variant,
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
            p5Raw: p5Raw,
          );
        case 1:
          return _solveReverseAndWordProblem(
            variant: variant.clamp(0, 2),
            shapeIndex: shapeIndex.clamp(0, 6),
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 2:
          return _solveCompoundShape(
            variant: variant.clamp(0, 3),
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
          );
        case 3:
          return _solveParallelTheoremLab(
            variant: variant.clamp(0, 1),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 4:
          return _solveFormulaMatrix();
        default:
          return AreaPerimResult.error(
            toolMode: toolMode,
            message: 'Unknown Mensuration tool mode.',
          );
      }
    } catch (e) {
      return AreaPerimResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your shape dimensions and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: STANDARD PLANE SHAPES STUDIO (ALL 7 SHAPES!)
  // ===========================================================================
  static AreaPerimResult _solveStandardShape({
    required int shapeIndex,
    required int variant,
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
    required String p5Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';

    // -------------------------------------------------------------------------
    // 0. CIRCLE (variant 0 = Radius r given, variant 1 = Diameter d given)
    // -------------------------------------------------------------------------
    if (shapeIndex == 0) {
      final bool isDiam = variant == 1;
      final double rawVal =
      _parsePos(p1Raw, isDiam ? 'Diameter d ($u)' : 'Radius r ($u)');
      final double r = isDiam ? rawVal / 2.0 : rawVal;
      final double d = 2.0 * r;
      final double pi = _piVal(piMode);
      final double circ = 2.0 * pi * r;
      final double area = pi * r * r;

      final String cDisp = _fmtPiQty(2.0 * r, piMode);
      final String aDisp = _fmtPiQty(r * r, piMode);

      final List<AreaPerimStep> steps = [
        AreaPerimStep(
          stepNumber: 1,
          ruleUsed: 'Circle Perimeter (Circumference) & Area Formulas',
          title: isDiam
              ? 'Step 1: Convert Diameter \$d = ${fmt(d)}$uTex\$ to Radius \$r = \\frac{${fmt(d)}}{2} = ${fmt(r)}$uTex\$!'
              : 'Step 1: Identify Radius \$r = ${fmt(r)}$uTex\$ & Recall \$C = 2\\pi r\$ and \$A = \\pi r^2\$!',
          description: isDiam
              ? '• Always halve the diameter first so you never plug \$d\$ into \$\\pi r^2\$ by mistake:\n'
              '• **\$r = \\frac{d}{2} = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}$uTex}\$** (using **\$\\pi = ${_piTex(piMode)}\$**).'
              : '• Given radius **\$r = ${fmt(r)}$uTex\$** and **\$\\pi = ${_piTex(piMode)}\$**.\n'
              '• **Circumference:** **\$C = 2\\pi r\$**; **Area:** **\$A = \\pi r^2\$**.',
          mathLinesLaTeX: [
            if (isDiam) 'r = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}$uTex}',
            'C = 2\\pi r, \\qquad A = \\pi r^2 \\quad (\\pi = ${_piTex(piMode)})',
          ],
          isRuleRecall: true,
        ),
        AreaPerimStep(
          stepNumber: 2,
          ruleUsed: 'Circumference (Perimeter of Circle) = 2πr',
          title: 'Step 2: Calculate Circumference \$C = 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = $cDisp$uTex\$!',
          description:
          '• Substitute **\$r = ${fmt(r)}\$** into **\$C = 2\\pi r\$**:\n'
              '• **\$C = 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = \\mathbf{$cDisp$uTex}\$**.',
          mathLinesLaTeX: [
            'C = 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = \\mathbf{$cDisp$uTex}',
          ],
        ),
        AreaPerimStep(
          stepNumber: 3,
          ruleUsed: 'Area of Circle = πr²',
          title: 'Step 3: Square the Radius (\$r^2 = ${fmt(r * r)}\$) & Multiply by \$\\pi\$ → \$A = $aDisp$u2Tex\$!',
          description:
          '• Compute **\$r^2 = (${fmt(r)})^2 = ${fmt(r * r)}\$**.\n'
              '• Multiply by **\$\\pi = ${_piTex(piMode)}\$**: **\$A = ${_piTex(piMode)} \\times ${fmt(r * r)} = \\mathbf{$aDisp$u2Tex}\$** ✓!',
          mathLinesLaTeX: [
            'A = ${_piTex(piMode)} \\times (${fmt(r)})^2 = ${_piTex(piMode)} \\times ${fmt(r * r)} = \\mathbf{$aDisp$u2Tex}',
          ],
        ),
      ];

      final String hTex = '\\textbf{Circle Mensuration: } r = ${fmt(r)}$uTex';
      return AreaPerimResult(
        toolMode: 0,
        ruleRecallTitle: 'Circle Guardrail: Always Use Radius r (Never Diameter d) in πr²!',
        ruleRecallBody:
        'If a question gives **diameter \$d\$**, divide by **2** immediately (**\$r = d/2\$**) before computing **Circumference \$C = 2\\pi r\$** and **Area \$A = \\pi r^2\$**.',
        finalAnswersLaTeX: {
          'Radius (r)': '\\mathbf{${fmt(r)}$uTex}',
          'Circumference (C)': '\\mathbf{$cDisp$uTex}',
          'Area (A)': '\\mathbf{$aDisp$u2Tex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          'C = \\mathbf{$cDisp$uTex}, \\qquad A = \\mathbf{$aDisp$u2Tex}',
        ]),
        steps: steps,
        canvasData: AreaPerimCanvasData(
          totalSteps: steps.length,
          circles: [
            const MensurationCircleSpec(
              cx: 0,
              cy: 0,
              radius: 4.0,
              stepIndex: 1,
              role: MensurationRole.arcCurve,
              activeOnSteps: [2, 3],
            ),
          ],
          segments: [
            MensurationSegment(
              x1: 0,
              y1: 0,
              x2: 4.0,
              y2: 0,
              stepIndex: 1,
              role: MensurationRole.heightDrop,
              isDashed: true,
              label: 'r = ${fmt(r)} $u',
              labelOffsetY: -12,
              activeOnSteps: const [1, 3],
            ),
            if (isDiam)
              MensurationSegment(
                x1: -4.0,
                y1: 0,
                x2: 0,
                y2: 0,
                stepIndex: 1,
                role: MensurationRole.diagonalLine,
                isDashed: true,
                label: 'd = ${fmt(d)} $u',
                labelOffsetY: 14,
              ),
          ],
          points: const [
            MensurationPoint(x: 0, y: 0, label: 'O', labelDx: -10, labelDy: 12),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'C = $cDisp$uTex \\quad | \\quad A = $aDisp$u2Tex',
          card1Title: 'Radius r',
          card1LaTeX: '${fmt(r)}$uTex',
          card2Title: 'Circumference',
          card2LaTeX: '\\mathbf{$cDisp$uTex}',
          card3Title: 'Area',
          card3LaTeX: '\\mathbf{$aDisp$u2Tex}',
          bottomSummaryLaTeX:
          '\\text{Circle } (r = ${fmt(r)}$uTex): \\; C = \\mathbf{$cDisp$uTex}, \\quad A = \\mathbf{$aDisp$u2Tex}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // 1. SQUARE (variant 0 = Side s given, variant 1 = Diagonal d given)
    // -------------------------------------------------------------------------
    if (shapeIndex == 1) {
      final bool fromDiag = variant == 1;
      final double raw =
      _parsePos(p1Raw, fromDiag ? 'Diagonal d ($u)' : 'Side S ($u)');
      final double s = fromDiag ? raw / math.sqrt(2) : raw;
      final double diag = fromDiag ? raw : s * math.sqrt(2);
      final double perim = 4.0 * s;
      final double area = s * s;

      final List<AreaPerimStep> steps = [
        AreaPerimStep(
          stepNumber: 1,
          ruleUsed: 'Square Properties (4 Equal Sides & 4 Right Angles)',
          title: fromDiag
              ? 'Step 1: Find Side \$S\$ from Diagonal \$d = ${fmt(diag)}$uTex\$ Using Pythagoras (\$2S^2 = d^2\$)!'
              : 'Step 1: Recall Square Formulas: \$P = 4S\$ and \$A = S^2\$ for \$S = ${fmt(s)}$uTex\$!',
          description: fromDiag
              ? '• In a square, two sides and a diagonal form a right-angled triangle: **\$S^2 + S^2 = d^2 \\implies 2S^2 = (${fmt(diag)})^2 = ${fmt(diag * diag)}\$**.\n'
              '• Thus **\$S^2 = \\frac{${fmt(diag * diag)}}{2} = ${fmt(area)}\$** and **\$S = \\sqrt{${fmt(area)}} = \\mathbf{${fmt(s)}$uTex}\$**!'
              : '• All 4 sides equal **\$S = ${fmt(s)}$uTex\$** and all 4 corners are **\$90^\\circ\$**.',
          mathLinesLaTeX: [
            if (fromDiag)
              '2S^2 = ${fmt(diag)}^2 \\implies S^2 = \\mathbf{${fmt(area)}}, \\quad S = \\mathbf{${fmt(s)}$uTex}',
            'P = 4S, \\qquad A = S^2',
          ],
          isRuleRecall: true,
        ),
        AreaPerimStep(
          stepNumber: 2,
          ruleUsed: 'Perimeter of Square = 4S',
          title: 'Step 2: Multiply Side by 4 → \$P = 4 \\times ${fmt(s)} = ${fmt(perim)}$uTex\$!',
          description:
          '• **\$P = S + S + S + S = 4(${fmt(s)}) = \\mathbf{${fmt(perim)}$uTex}\$**.',
          mathLinesLaTeX: [
            'P = 4 \\times ${fmt(s)} = \\mathbf{${fmt(perim)}$uTex}',
          ],
        ),
        AreaPerimStep(
          stepNumber: 3,
          ruleUsed: 'Area of Square = S²',
          title: 'Step 3: Square the Side → \$A = (${fmt(s)})^2 = ${fmt(area)}$u2Tex\$!',
          description:
          '• **\$A = S \\times S = (${fmt(s)})^2 = \\mathbf{${fmt(area)}$u2Tex}\$** ✓!',
          mathLinesLaTeX: [
            'A = (${fmt(s)})^2 = \\mathbf{${fmt(area)}$u2Tex}',
          ],
        ),
      ];

      const double w = 6.0;
      final String hTex = '\\textbf{Square Mensuration: } S = ${fmt(s)}$uTex';
      return AreaPerimResult(
        toolMode: 0,
        ruleRecallTitle: 'Square Formula Recall',
        ruleRecallBody:
        'A square has **4 equal sides** and **4 right angles**: **\$P = 4S\$**, **\$A = S^2\$**, and diagonal **\$d = S\\sqrt{2}\$**.',
        finalAnswersLaTeX: {
          'Side Length (S)': '\\mathbf{${fmt(s)}$uTex}',
          'Perimeter (P)': '\\mathbf{${fmt(perim)}$uTex}',
          'Area (A)': '\\mathbf{${fmt(area)}$u2Tex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          'P = \\mathbf{${fmt(perim)}$uTex}, \\qquad A = \\mathbf{${fmt(area)}$u2Tex}',
        ]),
        steps: steps,
        canvasData: AreaPerimCanvasData(
          totalSteps: steps.length,
          polygons: [
            MensurationPolygon(
              vertices: const [(x: 0, y: 0), (x: w, y: 0), (x: w, y: w), (x: 0, y: w)],
              stepIndex: 1,
              centerLabel: 'A = ${fmt(area)} $u²',
              activeOnSteps: const [3],
            ),
          ],
          segments: [
            MensurationSegment(x1: 0, y1: 0, x2: w, y2: 0, stepIndex: 1, label: 'S = ${fmt(s)} $u', labelOffsetY: 14, activeOnSteps: const [2]),
            MensurationSegment(x1: w, y1: 0, x2: w, y2: w, stepIndex: 1, label: 'S = ${fmt(s)} $u', labelOffsetX: 38, labelOffsetY: 0, activeOnSteps: const [2]),
            MensurationSegment(x1: w, y1: w, x2: 0, y2: w, stepIndex: 1, activeOnSteps: const [2]),
            MensurationSegment(x1: 0, y1: w, x2: 0, y2: 0, stepIndex: 1, activeOnSteps: const [2]),
            if (fromDiag)
              MensurationSegment(
                x1: 0,
                y1: 0,
                x2: w,
                y2: w,
                stepIndex: 1,
                role: MensurationRole.diagonalLine,
                isDashed: true,
                label: 'd = ${fmt(diag)} $u',
                labelOffsetX: -24,
                labelOffsetY: -12,
              ),
          ],
          rightAngles: const [
            MensurationRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2),
            MensurationRightAngle(vx: w, vy: 0, angle1Rad: math.pi / 2, angle2Rad: math.pi),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'P = ${fmt(perim)}$uTex \\quad | \\quad A = ${fmt(area)}$u2Tex',
          card1Title: 'Side S',
          card1LaTeX: '${fmt(s)}$uTex',
          card2Title: 'Perimeter',
          card2LaTeX: '\\mathbf{${fmt(perim)}$uTex}',
          card3Title: 'Area',
          card3LaTeX: '\\mathbf{${fmt(area)}$u2Tex}',
          bottomSummaryLaTeX:
          '\\text{Square } (S = ${fmt(s)}$uTex): \\; P = \\mathbf{${fmt(perim)}$uTex}, \\quad A = \\mathbf{${fmt(area)}$u2Tex}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // 2. RECTANGLE (Length x, Width y)
    // -------------------------------------------------------------------------
    if (shapeIndex == 2) {
      final double l = _parsePos(p1Raw, 'Length x ($u)');
      final double w = _parsePos(p2Raw, 'Width y ($u)');
      final double perim = 2.0 * (l + w);
      final double area = l * w;
      final double diag = math.sqrt(l * l + w * w);

      final List<AreaPerimStep> steps = [
        AreaPerimStep(
          stepNumber: 1,
          ruleUsed: 'Rectangle Formulas: P = 2(x + y) & A = xy',
          title: 'Step 1: Identify Length \$x = ${fmt(l)}$uTex\$ and Width \$y = ${fmt(w)}$uTex\$!',
          description:
          '• Opposite sides of a rectangle are equal and parallel, meeting at **\$90^\\circ\$** corners.\n'
              '• **Perimeter:** **\$P = 2(x + y)\$**; **Area:** **\$A = x \\times y\$**.',
          mathLinesLaTeX: ['P = 2(x + y), \\qquad A = xy'],
          isRuleRecall: true,
        ),
        AreaPerimStep(
          stepNumber: 2,
          ruleUsed: 'Perimeter = 2(Length + Width)',
          title: 'Step 2: Add Length & Width First, Then Double → \$P = 2(${fmt(l)} + ${fmt(w)}) = ${fmt(perim)}$uTex\$!',
          description:
          '• **\$x + y = ${fmt(l)} + ${fmt(w)} = ${fmt(l + w)}$uTex\$**.\n'
              '• **\$P = 2 \\times ${fmt(l + w)} = \\mathbf{${fmt(perim)}$uTex}\$**.',
          mathLinesLaTeX: [
            'P = 2(${fmt(l)} + ${fmt(w)}) = 2(${fmt(l + w)}) = \\mathbf{${fmt(perim)}$uTex}',
          ],
        ),
        AreaPerimStep(
          stepNumber: 3,
          ruleUsed: 'Area = Length × Width',
          title: 'Step 3: Multiply Length by Width → \$A = ${fmt(l)} \\times ${fmt(w)} = ${fmt(area)}$u2Tex\$!',
          description:
          '• **\$A = ${fmt(l)} \\times ${fmt(w)} = \\mathbf{${fmt(area)}$u2Tex}\$** (Diagonal **\$d = \\sqrt{${fmt(l)}^2 + ${fmt(w)}^2} = ${fmt(diag)}$uTex\$**) ✓!',
          mathLinesLaTeX: [
            'A = ${fmt(l)} \\times ${fmt(w)} = \\mathbf{${fmt(area)}$u2Tex}',
          ],
        ),
      ];

      final double ratio = (l / w).clamp(0.35, 2.8);
      final double ww = ratio >= 1.0 ? 8.0 : 8.0 * ratio;
      final double wh = ratio >= 1.0 ? 8.0 / ratio : 8.0;

      final String hTex =
          '\\textbf{Rectangle: } x = ${fmt(l)}$uTex, \\; y = ${fmt(w)}$uTex';
      return AreaPerimResult(
        toolMode: 0,
        ruleRecallTitle: 'Rectangle Formula Recall',
        ruleRecallBody:
        'Add length and width inside brackets before multiplying by 2: **\$P = 2(x + y)\$**, and **\$A = xy\$**.',
        finalAnswersLaTeX: {
          'Perimeter (P)': '\\mathbf{${fmt(perim)}$uTex}',
          'Area (A)': '\\mathbf{${fmt(area)}$u2Tex}',
          'Diagonal (d)': '${fmt(diag)}$uTex',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          'P = \\mathbf{${fmt(perim)}$uTex}, \\qquad A = \\mathbf{${fmt(area)}$u2Tex}',
        ]),
        steps: steps,
        canvasData: AreaPerimCanvasData(
          totalSteps: steps.length,
          polygons: [
            MensurationPolygon(
              vertices: [(x: 0, y: 0), (x: ww, y: 0), (x: ww, y: wh), (x: 0, y: wh)],
              stepIndex: 1,
              centerLabel: 'A = ${fmt(area)} $u²',
              activeOnSteps: const [3],
            ),
          ],
          segments: [
            MensurationSegment(x1: 0, y1: 0, x2: ww, y2: 0, stepIndex: 1, label: 'x = ${fmt(l)} $u', labelOffsetY: 14, activeOnSteps: const [2]),
            MensurationSegment(x1: ww, y1: 0, x2: ww, y2: wh, stepIndex: 1, label: 'y = ${fmt(w)} $u', labelOffsetX: 38, labelOffsetY: 0, activeOnSteps: const [2]),
            MensurationSegment(x1: ww, y1: wh, x2: 0, y2: wh, stepIndex: 1, activeOnSteps: const [2]),
            MensurationSegment(x1: 0, y1: wh, x2: 0, y2: 0, stepIndex: 1, activeOnSteps: const [2]),
          ],
          rightAngles: const [
            MensurationRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'P = ${fmt(perim)}$uTex \\quad | \\quad A = ${fmt(area)}$u2Tex',
          card1Title: 'Dimensions',
          card1LaTeX: '${fmt(l)} \\times ${fmt(w)}',
          card2Title: 'Perimeter',
          card2LaTeX: '\\mathbf{${fmt(perim)}$uTex}',
          card3Title: 'Area',
          card3LaTeX: '\\mathbf{${fmt(area)}$u2Tex}',
          bottomSummaryLaTeX:
          '\\text{Rectangle } (${fmt(l)} \\times ${fmt(w)}$uTex): \\; P = \\mathbf{${fmt(perim)}$uTex}, \\quad A = \\mathbf{${fmt(area)}$u2Tex}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // 3. PARALLELOGRAM (variant 0: base x, height h, slant y;
    //                   variant 1: adjacent sides x, y & included angle α)
    // -------------------------------------------------------------------------
    if (shapeIndex == 3) {
      final bool byAngle = variant == 1;
      final double base = _parsePos(p1Raw, 'Base x ($u)');
      late double slant;
      late double height;
      late double alphaDeg;

      if (!byAngle) {
        height = _parsePos(p2Raw, 'Perpendicular Height h ($u)');
        slant = _parseOpt(p3Raw, 0.0);
        if (slant > 0 && slant < height) {
          throw FormatException(
            'Slant side y (${fmt(slant)} $u) cannot be shorter than perpendicular height h (${fmt(height)} $u)!',
          );
        }
        alphaDeg = slant > 0
            ? (math.asin((height / slant).clamp(0.0, 1.0)) * 180.0 / math.pi)
            : 65.0;
      } else {
        slant = _parsePos(p2Raw, 'Slant Side y ($u)');
        alphaDeg = _parsePos(p3Raw, 'Included Angle α (°)');
        if (alphaDeg >= 180) {
          throw const FormatException('Included angle α must be between 0° and 180°.');
        }
        height = slant * math.sin(_degToRad(alphaDeg));
      }

      final double area = base * height;
      final double perim = slant > 0 ? 2.0 * (base + slant) : 0.0;

      final List<AreaPerimStep> steps = [
        AreaPerimStep(
          stepNumber: 1,
          ruleUsed: 'Parallelogram Formulas: A = xh = xy sin α & P = 2(x + y)',
          title: byAngle
              ? 'Step 1: Drop Perpendicular Altitude \$h = y\\sin\\alpha = ${fmt(slant)}\\sin ${fmt(alphaDeg)}^\\circ = ${fmt(height)}$uTex\$!'
              : 'Step 1: Recall Parallelogram Area \$A = \\text{base} \\times \\text{perpendicular height} = xh\$!',
          description: byAngle
              ? '• In the right-angled corner triangle, **\$\\sin ${fmt(alphaDeg)}^\\circ = \\frac{h}{${fmt(slant)}} = ${fmt(math.sin(_degToRad(alphaDeg)), maxDec: 4)}\$**.\n'
              '• Multiply by **\$${fmt(slant)}\$**: **\$h = ${fmt(slant)} \\times ${fmt(math.sin(_degToRad(alphaDeg)), maxDec: 4)} = \\mathbf{${fmt(height)}$uTex}\$**!'
              : '• Always multiply the **base** by the **perpendicular height \$h\$** (never the slanted side!).',
          mathLinesLaTeX: [
            if (byAngle)
              'h = ${fmt(slant)}\\sin ${fmt(alphaDeg)}^\\circ = ${fmt(slant)}(${fmt(math.sin(_degToRad(alphaDeg)), maxDec: 4)}) = \\mathbf{${fmt(height)}$uTex}',
            'A = xh, \\qquad P = 2(x + y)',
          ],
          isRuleRecall: true,
        ),
        AreaPerimStep(
          stepNumber: 2,
          ruleUsed: 'Area of Parallelogram = Base × Perpendicular Height',
          title: 'Step 2: Multiply Base by Height → \$A = ${fmt(base)} \\times ${fmt(height)} = ${fmt(area)}$u2Tex\$!',
          description:
          '• **\$A = ${fmt(base)} \\times ${fmt(height)} = \\mathbf{${fmt(area)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            'A = ${fmt(base)} \\times ${fmt(height)} = \\mathbf{${fmt(area)}$u2Tex}',
          ],
        ),
        if (slant > 0)
          AreaPerimStep(
            stepNumber: 3,
            ruleUsed: 'Perimeter of Parallelogram = 2(x + y)',
            title: 'Step 3: Sum Outer Sides → \$P = 2(${fmt(base)} + ${fmt(slant)}) = ${fmt(perim)}$uTex\$!',
            description:
            '• Opposite sides are equal: **\$P = 2(${fmt(base)} + ${fmt(slant)}) = 2(${fmt(base + slant)}) = \\mathbf{${fmt(perim)}$uTex}\$** ✓!',
            mathLinesLaTeX: [
              'P = 2(${fmt(base)} + ${fmt(slant)}) = \\mathbf{${fmt(perim)}$uTex}',
            ],
          ),
      ];

      // World geometry
      const double wb = 7.5;
      final double wh = 4.6;
      final double dx = alphaDeg <= 90 ? 2.1 : -2.1;
      final double footX = dx.clamp(0.5, wb - 0.5);

      final String hTex = '\\textbf{Parallelogram: } x = ${fmt(base)}$uTex, \\; h = ${fmt(height)}$uTex';
      return AreaPerimResult(
        toolMode: 0,
        ruleRecallTitle: 'Parallelogram Guardrail: Height Must Be Perpendicular (90°) to Base!',
        ruleRecallBody:
        'If given two adjacent sides **\$x, y\$** and angle **\$\\alpha\$**, first find the perpendicular height **\$h = y\\sin\\alpha\$**, then **\$A = xh = xy\\sin\\alpha\$**.',
        finalAnswersLaTeX: {
          'Perpendicular Height (h)': '\\mathbf{${fmt(height)}$uTex}',
          'Area (A)': '\\mathbf{${fmt(area)}$u2Tex}',
          if (slant > 0) 'Perimeter (P)': '\\mathbf{${fmt(perim)}$uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          'h = \\mathbf{${fmt(height)}$uTex}, \\quad A = \\mathbf{${fmt(area)}$u2Tex}${slant > 0 ? ", \\quad P = \\mathbf{${fmt(perim)}$uTex}" : ""}',
        ]),
        steps: steps,
        canvasData: AreaPerimCanvasData(
          totalSteps: steps.length,
          polygons: [
            MensurationPolygon(
              vertices: [
                const (x: 0, y: 0),
                const (x: wb, y: 0),
                (x: wb + dx, y: wh),
                (x: dx, y: wh),
              ],
              stepIndex: 1,
              centerLabel: 'A = ${fmt(area)} $u²',
              activeOnSteps: const [2],
            ),
          ],
          segments: [
            MensurationSegment(x1: 0, y1: 0, x2: wb, y2: 0, stepIndex: 1, label: 'x = ${fmt(base)} $u', labelOffsetY: 14, activeOnSteps: const [2, 3]),
            MensurationSegment(x1: wb, y1: 0, x2: wb + dx, y2: wh, stepIndex: 1, label: slant > 0 ? 'y = ${fmt(slant)} $u' : '', labelOffsetX: 34, labelOffsetY: 0, activeOnSteps: const [3]),
            MensurationSegment(x1: wb + dx, y1: wh, x2: dx, y2: wh, stepIndex: 1, activeOnSteps: const [3]),
            MensurationSegment(x1: dx, y1: wh, x2: 0, y2: 0, stepIndex: 1, activeOnSteps: const [3]),
            MensurationSegment(
              x1: footX,
              y1: wh,
              x2: footX,
              y2: 0,
              stepIndex: 1,
              role: MensurationRole.heightDrop,
              isDashed: true,
              label: 'h = ${fmt(height)} $u',
              labelOffsetX: 34,
              labelOffsetY: 0,
              activeOnSteps: const [1, 2],
            ),
          ],
          rightAngles: [
            MensurationRightAngle(vx: footX, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2),
          ],
          angleArcs: [
            if (byAngle && dx > 0)
              MensurationAngleArc(
                vx: 0,
                vy: 0,
                startAngleRad: 0,
                sweepAngleRad: math.atan2(wh, dx),
                label: '${fmt(alphaDeg)}°',
              ),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'A = ${fmt(area)}$u2Tex${slant > 0 ? " \\quad | \\quad P = ${fmt(perim)}$uTex" : ""}',
          card1Title: 'Height h',
          card1LaTeX: '\\mathbf{${fmt(height)}$uTex}',
          card2Title: 'Area',
          card2LaTeX: '\\mathbf{${fmt(area)}$u2Tex}',
          card3Title: slant > 0 ? 'Perimeter' : 'Angle α',
          card3LaTeX: slant > 0 ? '\\mathbf{${fmt(perim)}$uTex}' : '${fmt(alphaDeg)}^\\circ',
          bottomSummaryLaTeX:
          '\\text{Parallelogram: } \\; h = ${fmt(height)}$uTex, \\quad A = \\mathbf{${fmt(area)}$u2Tex}${slant > 0 ? ", \\quad P = \\mathbf{${fmt(perim)}$uTex}" : ""}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // 4. RHOMBUS (variant 0: diagonals d1 & d2; variant 1: side x & angle α)
    // -------------------------------------------------------------------------
    if (shapeIndex == 4) {
      final bool bySideAngle = variant == 1;
      late double area;
      late double side;
      late double perim;
      late double d1;
      late double d2;

      final List<AreaPerimStep> steps = [];
      if (!bySideAngle) {
        d1 = _parsePos(p1Raw, 'Diagonal 1 ($u)');
        d2 = _parsePos(p2Raw, 'Diagonal 2 ($u)');
        area = 0.5 * d1 * d2;
        final double half1 = d1 / 2.0;
        final double half2 = d2 / 2.0;
        side = math.sqrt(half1 * half1 + half2 * half2);
        perim = 4.0 * side;

        steps.add(AreaPerimStep(
          stepNumber: 1,
          ruleUsed: 'Area of Rhombus = ½ × d₁ × d₂',
          title: 'Step 1: Compute Area from Diagonals → \$A = \\frac{1}{2} \\times ${fmt(d1)} \\times ${fmt(d2)} = ${fmt(area)}$u2Tex\$!',
          description:
          '• The diagonals of a rhombus bisect each other at **\$90^\\circ\$**.\n'
              '• **\$A = \\frac{1}{2} d_1 d_2 = \\frac{1}{2}(${fmt(d1)})(${fmt(d2)}) = \\mathbf{${fmt(area)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            'A = \\frac{1}{2} d_1 d_2 = \\frac{1}{2} \\times ${fmt(d1)} \\times ${fmt(d2)} = \\mathbf{${fmt(area)}$u2Tex}',
          ],
          isRuleRecall: true,
        ));
        steps.add(AreaPerimStep(
          stepNumber: 2,
          ruleUsed: 'Pythagoras on Half-Diagonals → Side x',
          title: 'Step 2: Halve Both Diagonals (${fmt(half1)} & ${fmt(half2)}) & Use Pythagoras → Side \$x = ${fmt(side)}$uTex\$!',
          description:
          '• Because the diagonals bisect at **\$90^\\circ\$**, each quadrant is a right-angled triangle with legs **\$\\frac{${fmt(d1)}}{2} = ${fmt(half1)}$uTex\$** and **\$\\frac{${fmt(d2)}}{2} = ${fmt(half2)}$uTex\$**.\n'
              '• **\$x^2 = (${fmt(half1)})^2 + (${fmt(half2)})^2 = ${fmt(half1 * half1)} + ${fmt(half2 * half2)} = ${fmt(side * side)} \\implies x = \\mathbf{${fmt(side)}$uTex}\$**!',
          mathLinesLaTeX: [
            'x = \\sqrt{${fmt(half1)}^2 + ${fmt(half2)}^2} = \\sqrt{${fmt(side * side)}} = \\mathbf{${fmt(side)}$uTex}',
          ],
        ));
        steps.add(AreaPerimStep(
          stepNumber: 3,
          ruleUsed: 'Perimeter of Rhombus = 4x',
          title: 'Step 3: Multiply Side by 4 → \$P = 4 \\times ${fmt(side)} = ${fmt(perim)}$uTex\$!',
          description: '• All 4 sides of a rhombus are equal: **\$P = 4(${fmt(side)}) = \\mathbf{${fmt(perim)}$uTex}\$** ✓!',
          mathLinesLaTeX: ['P = 4 \\times ${fmt(side)} = \\mathbf{${fmt(perim)}$uTex}'],
        ));
      } else {
        side = _parsePos(p1Raw, 'Side Length x ($u)');
        final double alpha = _parsePos(p2Raw, 'Acute Angle α (°)');
        if (alpha >= 180) {
          throw const FormatException('Angle α must be between 0° and 180°.');
        }
        area = side * side * math.sin(_degToRad(alpha));
        perim = 4.0 * side;
        d1 = 2.0 * side * math.cos(_degToRad(alpha / 2.0));
        d2 = 2.0 * side * math.sin(_degToRad(alpha / 2.0));

        steps.add(AreaPerimStep(
          stepNumber: 1,
          ruleUsed: 'Rhombus Formulas: P = 4x & A = x² sin α',
          title: 'Step 1: Compute Perimeter \$P = 4(${fmt(side)}) = ${fmt(perim)}$uTex\$ & Area \$A = ${fmt(side)}^2\\sin ${fmt(alpha)}^\\circ = ${fmt(area)}$u2Tex\$!',
          description:
          '• **Perimeter:** **\$P = 4(${fmt(side)}) = \\mathbf{${fmt(perim)}$uTex}\$**.\n'
              '• **Area:** **\$A = x^2\\sin\\alpha = (${fmt(side)})^2 \\sin ${fmt(alpha)}^\\circ = ${fmt(side * side)} \\times ${fmt(math.sin(_degToRad(alpha)), maxDec: 4)} = \\mathbf{${fmt(area)}$u2Tex}\$** ✓!',
          mathLinesLaTeX: [
            'P = 4(${fmt(side)}) = \\mathbf{${fmt(perim)}$uTex}',
            'A = ${fmt(side)}^2 \\sin ${fmt(alpha)}^\\circ = \\mathbf{${fmt(area)}$u2Tex}',
          ],
          isRuleRecall: true,
        ));
      }

      const double rx = 4.4, ry = 3.0;
      final String hTex = '\\textbf{Rhombus: } x = ${fmt(side)}$uTex, \\; d_1 = ${fmt(d1)}$uTex, \\; d_2 = ${fmt(d2)}$uTex';
      return AreaPerimResult(
        toolMode: 0,
        ruleRecallTitle: 'Rhombus Key Property: Diagonals Bisect at Right Angles (90°)!',
        ruleRecallBody:
        'A rhombus has **4 equal sides** and perpendicular diagonals: **\$A = \\frac{1}{2}d_1 d_2\$**, **\$x = \\sqrt{(d_1/2)^2 + (d_2/2)^2}\$**, and **\$P = 4x\$**.',
        finalAnswersLaTeX: {
          'Side Length (x)': '\\mathbf{${fmt(side)}$uTex}',
          'Area (A)': '\\mathbf{${fmt(area)}$u2Tex}',
          'Perimeter (P)': '\\mathbf{${fmt(perim)}$uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          'x = \\mathbf{${fmt(side)}$uTex}, \\quad A = \\mathbf{${fmt(area)}$u2Tex}, \\quad P = \\mathbf{${fmt(perim)}$uTex}',
        ]),
        steps: steps,
        canvasData: AreaPerimCanvasData(
          totalSteps: steps.length,
          polygons: [
            MensurationPolygon(
              vertices: const [(x: -rx, y: 0), (x: 0, y: -ry), (x: rx, y: 0), (x: 0, y: ry)],
              stepIndex: 1,
              centerLabel: 'A = ${fmt(area)} $u²',
              activeOnSteps: const [1],
            ),
          ],
          segments: [
            MensurationSegment(x1: -rx, y1: 0, x2: 0, y2: -ry, stepIndex: 1, label: 'x = ${fmt(side)} $u', labelOffsetX: -32, labelOffsetY: 12, activeOnSteps: const [2, 3]),
            MensurationSegment(x1: 0, y1: -ry, x2: rx, y2: 0, stepIndex: 1, activeOnSteps: const [3]),
            MensurationSegment(x1: rx, y1: 0, x2: 0, y2: ry, stepIndex: 1, activeOnSteps: const [3]),
            MensurationSegment(x1: 0, y1: ry, x2: -rx, y2: 0, stepIndex: 1, activeOnSteps: const [3]),
            MensurationSegment(x1: -rx, y1: 0, x2: rx, y2: 0, stepIndex: 1, role: MensurationRole.diagonalLine, isDashed: true, label: 'd₁ = ${fmt(d1)}', labelOffsetX: -46, labelOffsetY: -10, activeOnSteps: const [1, 2]),
            MensurationSegment(x1: 0, y1: -ry, x2: 0, y2: ry, stepIndex: 1, role: MensurationRole.diagonalLine, isDashed: true, label: 'd₂ = ${fmt(d2)}', labelOffsetX: 34, labelOffsetY: -22, activeOnSteps: const [1, 2]),
          ],
          rightAngles: const [
            MensurationRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.36),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'A = ${fmt(area)}$u2Tex \\quad | \\quad P = ${fmt(perim)}$uTex',
          card1Title: 'Side x',
          card1LaTeX: '\\mathbf{${fmt(side)}$uTex}',
          card2Title: 'Area',
          card2LaTeX: '\\mathbf{${fmt(area)}$u2Tex}',
          card3Title: 'Perimeter',
          card3LaTeX: '\\mathbf{${fmt(perim)}$uTex}',
          bottomSummaryLaTeX:
          '\\text{Rhombus: } \\; x = ${fmt(side)}$uTex, \\quad A = \\mathbf{${fmt(area)}$u2Tex}, \\quad P = \\mathbf{${fmt(perim)}$uTex}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // 5. TRIANGLE (variant 0: Base b & Height h; variant 1: SAS a, c, β;
    //              variant 2: SSS a, b, c)
    // -------------------------------------------------------------------------
    if (shapeIndex == 5) {
      final List<AreaPerimStep> steps = [];
      late double area;
      double? perim;
      late double dispB;
      late double dispH;
      String extraInfo = '';

      if (variant == 0) {
        final double b = _parsePos(p1Raw, 'Base b ($u)');
        final double h = _parsePos(p2Raw, 'Perpendicular Height h ($u)');
        final double s1 = _parseOpt(p3Raw, 0.0);
        final double s2 = _parseOpt(p4Raw, 0.0);
        area = 0.5 * b * h;
        dispB = b;
        dispH = h;
        if (s1 > 0 && s2 > 0) {
          if (b + s1 <= s2 || b + s2 <= s1 || s1 + s2 <= b) {
            throw const FormatException('Those three sides violate the Triangle Inequality.');
          }
          perim = b + s1 + s2;
        }
        steps.add(AreaPerimStep(
          stepNumber: 1,
          ruleUsed: 'Area of Triangle = ½ × Base × Height',
          title: 'Step 1: Compute Area → \$A = \\frac{1}{2} \\times ${fmt(b)} \\times ${fmt(h)} = ${fmt(area)}$u2Tex\$!',
          description:
          '• **\$A = \\frac{1}{2} bh = \\frac{1}{2}(${fmt(b)})(${fmt(h)}) = \\mathbf{${fmt(area)}$u2Tex}\$**.'
              '${perim != null ? '\n• **Perimeter:** **\$P = ${fmt(b)} + ${fmt(s1)} + ${fmt(s2)} = \\mathbf{${fmt(perim)}$uTex}\$**.' : '\n• *(Note: Only base & height were entered; enter the other two sides if you also want the exact perimeter.)*'}',
          mathLinesLaTeX: [
            'A = \\frac{1}{2} \\times ${fmt(b)} \\times ${fmt(h)} = \\mathbf{${fmt(area)}$u2Tex}',
            if (perim != null)
              'P = ${fmt(b)} + ${fmt(s1)} + ${fmt(s2)} = \\mathbf{${fmt(perim)}$uTex}',
          ],
          isRuleRecall: true,
        ));
      } else if (variant == 1) {
        final double a = _parsePos(p1Raw, 'Side a ($u)');
        final double c = _parsePos(p2Raw, 'Side c ($u)');
        final double beta = _parsePos(p3Raw, 'Included Angle β (°)');
        if (beta >= 180) {
          throw const FormatException('Included angle β must be strictly between 0° and 180°.');
        }
        final double sinB = math.sin(_degToRad(beta));
        final double cosB = math.cos(_degToRad(beta));
        area = 0.5 * a * c * sinB;
        final double b3 = math.sqrt(a * a + c * c - 2.0 * a * c * cosB);
        perim = a + c + b3;
        dispB = c;
        dispH = a * sinB;
        extraInfo = 'Third side b = ${fmt(b3)} $u';

        steps.add(AreaPerimStep(
          stepNumber: 1,
          ruleUsed: 'SAS Triangle Area Formula = ½ ac sin β',
          title: 'Step 1: Compute Area Using Two Sides & Included Angle → \$A = \\frac{1}{2}(${fmt(a)})(${fmt(c)})\\sin ${fmt(beta)}^\\circ = ${fmt(area)}$u2Tex\$!',
          description:
          '• Recall **\$\\sin ${fmt(beta)}^\\circ = ${fmt(sinB, maxDec: 4)}\$**.\n'
              '• **\$A = \\frac{1}{2} ac \\sin\\beta = \\frac{1}{2}(${fmt(a)})(${fmt(c)})(${fmt(sinB, maxDec: 4)}) = \\mathbf{${fmt(area)}$u2Tex}\$**!',
          mathLinesLaTeX: [
            'A = \\frac{1}{2}(${fmt(a)})(${fmt(c)})\\sin ${fmt(beta)}^\\circ = \\mathbf{${fmt(area)}$u2Tex}',
          ],
          isRuleRecall: true,
        ));
        steps.add(AreaPerimStep(
          stepNumber: 2,
          ruleUsed: 'Cosine Rule for Third Side & Perimeter = a + b + c',
          title: 'Step 2: Find Third Side \$b = ${fmt(b3)}$uTex\$ (Cosine Rule) → Perimeter \$P = ${fmt(perim)}$uTex\$!',
          description:
          '• **\$b^2 = a^2 + c^2 - 2ac\\cos\\beta = ${fmt(a)}^2 + ${fmt(c)}^2 - 2(${fmt(a)})(${fmt(c)})\\cos ${fmt(beta)}^\\circ = ${fmt(b3 * b3)} \\implies b = \\mathbf{${fmt(b3)}$uTex}\$**.\n'
              '• **Perimeter:** **\$P = ${fmt(a)} + ${fmt(c)} + ${fmt(b3)} = \\mathbf{${fmt(perim)}$uTex}\$** ✓!',
          mathLinesLaTeX: [
            'b = \\sqrt{${fmt(a)}^2 + ${fmt(c)}^2 - 2(${fmt(a)})(${fmt(c)})\\cos ${fmt(beta)}^\\circ} = \\mathbf{${fmt(b3)}$uTex}',
            'P = ${fmt(a)} + ${fmt(c)} + ${fmt(b3)} = \\mathbf{${fmt(perim)}$uTex}',
          ],
        ));
      } else {
        // SSS Heron's formula
        final double a = _parsePos(p1Raw, 'Side a ($u)');
        final double b = _parsePos(p2Raw, 'Side b ($u)');
        final double c = _parsePos(p3Raw, 'Side c ($u)');
        if (a + b <= c || a + c <= b || b + c <= a) {
          throw const FormatException('Invalid triangle: sum of any two sides must exceed the third side.');
        }
        perim = a + b + c;
        final double s = perim / 2.0;
        area = math.sqrt(s * (s - a) * (s - b) * (s - c));
        dispB = c;
        dispH = 2.0 * area / c;

        steps.add(AreaPerimStep(
          stepNumber: 1,
          ruleUsed: 'Perimeter & Semi-Perimeter s = ½(a + b + c)',
          title: 'Step 1: Find Perimeter \$P = ${fmt(perim)}$uTex\$ and Semi-Perimeter \$s = \\frac{${fmt(perim)}}{2} = ${fmt(s)}$uTex\$!',
          description:
          '• **\$P = ${fmt(a)} + ${fmt(b)} + ${fmt(c)} = \\mathbf{${fmt(perim)}$uTex}\$**; **\$s = \\frac{P}{2} = \\mathbf{${fmt(s)}$uTex}\$**.',
          mathLinesLaTeX: [
            'P = ${fmt(a)} + ${fmt(b)} + ${fmt(c)} = \\mathbf{${fmt(perim)}$uTex}, \\qquad s = \\mathbf{${fmt(s)}$uTex}',
          ],
          isRuleRecall: true,
        ));
        steps.add(AreaPerimStep(
          stepNumber: 2,
          ruleUsed: "Heron's Area Formula = √[s(s − a)(s − b)(s − c)]",
          title: 'Step 2: Apply Heron\'s Formula → \$A = ${fmt(area)}$u2Tex\$!',
          description:
          '• **\$s - a = ${fmt(s - a)}\$**, **\$s - b = ${fmt(s - b)}\$**, **\$s - c = ${fmt(s - c)}\$**.\n'
              '• **\$A = \\sqrt{${fmt(s)} \\times ${fmt(s - a)} \\times ${fmt(s - b)} \\times ${fmt(s - c)}} = \\sqrt{${fmt(area * area)}} = \\mathbf{${fmt(area)}$u2Tex}\$** ✓!',
          mathLinesLaTeX: [
            'A = \\sqrt{${fmt(s)}(${fmt(s - a)})(${fmt(s - b)})(${fmt(s - c)})} = \\mathbf{${fmt(area)}$u2Tex}',
          ],
        ));
      }

      const double tb = 7.6, th = 4.8, apexX = 2.6;
      final String hTex = '\\textbf{Triangle Mensuration: } A = ${fmt(area)}$u2Tex';
      return AreaPerimResult(
        toolMode: 0,
        ruleRecallTitle: 'Triangle Area Formulas (Base-Height, SAS & SSS)',
        ruleRecallBody:
        'Use **\$A = \\frac{1}{2}bh\$** when height is given, **\$A = \\frac{1}{2}ac\\sin\\beta\$** when two sides and their included angle are given, and **\$P = a + b + c\$** for perimeter!',
        finalAnswersLaTeX: {
          'Area (A)': '\\mathbf{${fmt(area)}$u2Tex}',
          if (perim != null) 'Perimeter (P)': '\\mathbf{${fmt(perim)}$uTex}',
          if (extraInfo.isNotEmpty) 'Missing Side': extraInfo,
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          'A = \\mathbf{${fmt(area)}$u2Tex}${perim != null ? ", \\qquad P = \\mathbf{${fmt(perim)}$uTex}" : ""}',
        ]),
        steps: steps,
        canvasData: AreaPerimCanvasData(
          totalSteps: steps.length,
          polygons: [
            MensurationPolygon(
              vertices: const [(x: 0, y: 0), (x: tb, y: 0), (x: apexX, y: th)],
              stepIndex: 1,
              centerLabel: 'A = ${fmt(area)} $u²',
              activeOnSteps: const [1],
            ),
          ],
          segments: [
            MensurationSegment(x1: 0, y1: 0, x2: tb, y2: 0, stepIndex: 1, label: 'Base = ${fmt(dispB)} $u', labelOffsetY: 14, activeOnSteps: const [2]),
            MensurationSegment(x1: tb, y1: 0, x2: apexX, y2: th, stepIndex: 1, activeOnSteps: const [2]),
            MensurationSegment(x1: apexX, y1: th, x2: 0, y2: 0, stepIndex: 1, activeOnSteps: const [2]),
            MensurationSegment(
              x1: apexX,
              y1: th,
              x2: apexX,
              y2: 0,
              stepIndex: 1,
              role: MensurationRole.heightDrop,
              isDashed: true,
              label: 'h = ${fmt(dispH)} $u',
              labelOffsetX: 34,
              labelOffsetY: 0,
            ),
          ],
          rightAngles: const [
            MensurationRightAngle(vx: apexX, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'A = ${fmt(area)}$u2Tex${perim != null ? " \\quad | \\quad P = ${fmt(perim)}$uTex" : ""}',
          card1Title: 'Area A',
          card1LaTeX: '\\mathbf{${fmt(area)}$u2Tex}',
          card2Title: perim != null ? 'Perimeter P' : 'Height h',
          card2LaTeX: perim != null ? '\\mathbf{${fmt(perim)}$uTex}' : '${fmt(dispH)}$uTex',
          card3Title: 'Base',
          card3LaTeX: '${fmt(dispB)}$uTex',
          bottomSummaryLaTeX:
          '\\text{Triangle: } \\; A = \\mathbf{${fmt(area)}$u2Tex}${perim != null ? ", \\quad P = \\mathbf{${fmt(perim)}$uTex}" : ""}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // 6. TRAPEZIUM (variant 0: general slant sides p, q;
    //               variant 1: right-angled; variant 2: isosceles)
    // -------------------------------------------------------------------------
    final double a = _parsePos(p1Raw, 'Top Parallel Side x ($u)');
    final double b = _parsePos(p2Raw, 'Bottom Parallel Side y ($u)');
    final double h = _parsePos(p3Raw, 'Perpendicular Height h ($u)');
    final double diff = (b - a).abs();

    late double slantP;
    late double slantQ;
    if (variant == 0) {
      slantP = _parsePos(p4Raw, 'Left Slant Side p ($u)');
      slantQ = _parsePos(p5Raw, 'Right Slant Side q ($u)');
      if (slantP < h || slantQ < h) {
        throw FormatException(
          'Slant sides cannot be shorter than the perpendicular height h (${fmt(h)} $u)!',
        );
      }
    } else if (variant == 1) {
      // Right-angled trapezium: one vertical side = h, one slanted side = sqrt(h² + diff²)
      slantP = h;
      slantQ = math.sqrt(h * h + diff * diff);
    } else {
      // Isosceles trapezium: both slant sides = sqrt(h² + (diff/2)²)
      final double halfDiff = diff / 2.0;
      slantP = math.sqrt(h * h + halfDiff * halfDiff);
      slantQ = slantP;
    }

    final double area = 0.5 * (a + b) * h;
    final double perim = a + b + slantP + slantQ;

    final List<AreaPerimStep> steps = [
      AreaPerimStep(
        stepNumber: 1,
        ruleUsed: 'Area of Trapezium = ½(x + y)h',
        title: 'Step 1: Add Parallel Sides (${fmt(a)} + ${fmt(b)} = ${fmt(a + b)}) & Multiply by ½h → \$A = ${fmt(area)}$u2Tex\$!',
        description:
        '• **\$A = \\frac{1}{2}(x + y)h = \\frac{1}{2}(${fmt(a)} + ${fmt(b)})(${fmt(h)}) = \\frac{1}{2}(${fmt(a + b)})(${fmt(h)}) = \\mathbf{${fmt(area)}$u2Tex}\$**!',
        mathLinesLaTeX: [
          'A = \\frac{1}{2}(${fmt(a)} + ${fmt(b)}) \\times ${fmt(h)} = \\mathbf{${fmt(area)}$u2Tex}',
        ],
        isRuleRecall: true,
      ),
      if (variant != 0)
        AreaPerimStep(
          stepNumber: 2,
          ruleUsed: 'Pythagoras for Non-Parallel Side(s)',
          title: variant == 1
              ? 'Step 2: Find Slanted Side via Pythagoras → \$q = \\sqrt{${fmt(h)}^2 + ${fmt(diff)}^2} = ${fmt(slantQ)}$uTex\$!'
              : 'Step 2: Find Equal Slant Sides via Pythagoras → \$p = q = \\sqrt{${fmt(h)}^2 + ${fmt(diff / 2)}^2} = ${fmt(slantP)}$uTex\$!',
          description: variant == 1
              ? '• The horizontal overhang is **\$|${fmt(b)} - ${fmt(a)}| = ${fmt(diff)}$uTex\$**, so **\$q = \\sqrt{${fmt(h)}^2 + ${fmt(diff)}^2} = \\mathbf{${fmt(slantQ)}$uTex}\$** (vertical side **\$p = ${fmt(h)}$uTex\$**).'
              : '• Each symmetric overhang is **\$\\frac{|${fmt(b)} - ${fmt(a)}|}{2} = ${fmt(diff / 2)}$uTex\$**, so **\$p = q = \\sqrt{${fmt(h)}^2 + ${fmt(diff / 2)}^2} = \\mathbf{${fmt(slantP)}$uTex}\$**.',
          mathLinesLaTeX: [
            variant == 1
                ? 'p = ${fmt(h)}$uTex, \\qquad q = \\sqrt{${fmt(h)}^2 + ${fmt(diff)}^2} = \\mathbf{${fmt(slantQ)}$uTex}'
                : 'p = q = \\sqrt{${fmt(h)}^2 + ${fmt(diff / 2)}^2} = \\mathbf{${fmt(slantP)}$uTex}',
          ],
        ),
      AreaPerimStep(
        stepNumber: variant == 0 ? 2 : 3,
        ruleUsed: 'Perimeter of Trapezium = x + y + p + q',
        title: 'Step ${variant == 0 ? 2 : 3}: Sum All 4 Outer Sides → \$P = ${fmt(a)} + ${fmt(b)} + ${fmt(slantP)} + ${fmt(slantQ)} = ${fmt(perim)}$uTex\$!',
        description:
        '• **\$P = ${fmt(a)} + ${fmt(b)} + ${fmt(slantP)} + ${fmt(slantQ)} = \\mathbf{${fmt(perim)}$uTex}\$** ✓!',
        mathLinesLaTeX: [
          'P = ${fmt(a)} + ${fmt(b)} + ${fmt(slantP)} + ${fmt(slantQ)} = \\mathbf{${fmt(perim)}$uTex}',
        ],
      ),
    ];

    const double wb = 8.0, wt = 4.4, wh = 4.2;
    final double leftOff = variant == 1 ? 0.0 : (wb - wt) / 2.0;
    final double rightTopX = leftOff + wt;
    final double dropX = leftOff > 0.3 ? leftOff : leftOff + 1.2;

    final String hTex = '\\textbf{Trapezium: } x = ${fmt(a)}$uTex, \\; y = ${fmt(b)}$uTex, \\; h = ${fmt(h)}$uTex';
    return AreaPerimResult(
      toolMode: 0,
      ruleRecallTitle: 'Trapezium Area & Perimeter Rules',
      ruleRecallBody:
      'A trapezium has **one pair of parallel sides** (**\$x \\parallel y\$**): **\$A = \\frac{1}{2}(x + y)h\$** and **\$P = x + y + p + q\$**.',
      finalAnswersLaTeX: {
        'Area (A)': '\\mathbf{${fmt(area)}$u2Tex}',
        'Perimeter (P)': '\\mathbf{${fmt(perim)}$uTex}',
        if (variant != 0) 'Slant Side(s)': '\\mathbf{${fmt(slantQ)}$uTex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'A = \\mathbf{${fmt(area)}$u2Tex}, \\qquad P = \\mathbf{${fmt(perim)}$uTex}',
      ]),
      steps: steps,
      canvasData: AreaPerimCanvasData(
        totalSteps: steps.length,
        polygons: [
          MensurationPolygon(
            vertices: [
              const (x: 0, y: 0),
              const (x: wb, y: 0),
              (x: rightTopX, y: wh),
              (x: leftOff, y: wh),
            ],
            stepIndex: 1,
            centerLabel: 'A = ${fmt(area)} $u²',
            activeOnSteps: const [1],
          ),
        ],
        segments: [
          MensurationSegment(x1: 0, y1: 0, x2: wb, y2: 0, stepIndex: 1, parallelArrows: true, label: 'y = ${fmt(b)} $u', labelOffsetY: 14, activeOnSteps: const [2, 3]),
          MensurationSegment(x1: rightTopX, y1: wh, x2: leftOff, y2: wh, stepIndex: 1, parallelArrows: true, label: 'x = ${fmt(a)} $u', labelOffsetY: -13, activeOnSteps: const [2, 3]),
          MensurationSegment(x1: wb, y1: 0, x2: rightTopX, y2: wh, stepIndex: 1, label: 'q = ${fmt(slantQ)} $u', labelOffsetX: 34, labelOffsetY: 0, activeOnSteps: const [2, 3]),
          MensurationSegment(x1: leftOff, y1: wh, x2: 0, y2: 0, stepIndex: 1, label: 'p = ${fmt(slantP)} $u', labelOffsetX: -34, labelOffsetY: 0, activeOnSteps: const [2, 3]),
          MensurationSegment(
            x1: dropX,
            y1: wh,
            x2: dropX,
            y2: 0,
            stepIndex: 1,
            role: MensurationRole.heightDrop,
            isDashed: true,
            label: 'h = ${fmt(h)} $u',
            labelOffsetX: 32,
            labelOffsetY: 0,
          ),
        ],
        rightAngles: [
          MensurationRightAngle(vx: dropX, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'A = ${fmt(area)}$u2Tex \\quad | \\quad P = ${fmt(perim)}$uTex',
        card1Title: 'Parallel Sides',
        card1LaTeX: '${fmt(a)} + ${fmt(b)}',
        card2Title: 'Area',
        card2LaTeX: '\\mathbf{${fmt(area)}$u2Tex}',
        card3Title: 'Perimeter',
        card3LaTeX: '\\mathbf{${fmt(perim)}$uTex}',
        bottomSummaryLaTeX:
        '\\text{Trapezium: } \\; A = \\mathbf{${fmt(area)}$u2Tex}, \\quad P = \\mathbf{${fmt(perim)}$uTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: REVERSE MENSURATION & WORD-PROBLEM SOLVER (Ex. 17.1 #2, #5, #7)
  // ===========================================================================
  static AreaPerimResult _solveReverseAndWordProblem({
    required int variant, // 0=Circle from Area, 1=Circle from Circ, 2=Rectangle Ratio Word Problem
    required int shapeIndex,
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final double pi = _piVal(piMode == 2 ? 0 : piMode);
    final String piTex = _piTex(piMode == 2 ? 0 : piMode);

    if (variant == 0) {
      // Given Area A -> find r, d, C (Ex. 17.1 #7a: Area = 205 cm²)
      final double area = _parsePos(p1Raw, 'Circle Area A ($u²)');
      final double r2 = area / pi;
      final double r = math.sqrt(r2);
      final double circ = 2.0 * pi * r;

      final List<AreaPerimStep> steps = [
        AreaPerimStep(
          stepNumber: 1,
          ruleUsed: 'Make r the Subject of A = πr²',
          title: 'Step 1: Substitute \$A = ${fmt(area)}$u2Tex\$ and \$\\pi = $piTex\$ Into \$A = \\pi r^2\$!',
          description:
          '• **\$${fmt(area)} = $piTex \\times r^2 \\implies r^2 = \\frac{${fmt(area)}}{${piTex}} = ${fmt(r2, maxDec: 4)}\$**.',
          mathLinesLaTeX: [
            'r^2 = \\frac{${fmt(area)}}{${piTex}} = ${fmt(r2, maxDec: 4)}',
          ],
          isRuleRecall: true,
        ),
        AreaPerimStep(
          stepNumber: 2,
          ruleUsed: 'Take Positive Square Root → Radius r',
          title: 'Step 2: Take Square Root → \$r = \\sqrt{${fmt(r2, maxDec: 4)}} = ${fmt(r)}$uTex\$!',
          description:
          '• Since radius must be positive: **\$r = \\sqrt{${fmt(r2, maxDec: 4)}} = \\mathbf{${fmt(r)}$uTex}\$** (Diameter **\$d = ${fmt(2 * r)}$uTex\$, Circumference **\$C = ${fmt(circ)}$uTex\$**) ✓!',
          mathLinesLaTeX: [
            'r = \\sqrt{${fmt(r2, maxDec: 4)}} = \\mathbf{${fmt(r)}$uTex}',
          ],
        ),
      ];

      final String hTex = '\\textbf{Reverse Circle (Given Area): } A = ${fmt(area)}$u2Tex';
      return AreaPerimResult(
        toolMode: 1,
        ruleRecallTitle: 'Reverse Circle Area Formula: r = √(A ÷ π)',
        ruleRecallBody:
        'Always divide by **\$\\pi\$** FIRST to isolate **\$r^2\$**, and take the **square root** as your very last step!',
        finalAnswersLaTeX: {
          'Radius (r)': '\\mathbf{${fmt(r)}$uTex}',
          'Diameter (d)': '${fmt(2 * r)}$uTex',
          'Circumference (C)': '${fmt(circ)}$uTex',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; r = \\mathbf{${fmt(r)}$uTex}',
        ]),
        steps: steps,
        canvasData: AreaPerimCanvasData(
          totalSteps: steps.length,
          circles: const [MensurationCircleSpec(cx: 0, cy: 0, radius: 4.0, stepIndex: 1)],
          segments: [
            MensurationSegment(x1: 0, y1: 0, x2: 4.0, y2: 0, stepIndex: 2, role: MensurationRole.heightDrop, isDashed: true, label: 'r = ${fmt(r)} $u', labelOffsetY: -12),
          ],
          points: const [MensurationPoint(x: 0, y: 0, label: 'O', labelDx: -10, labelDy: 12)],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'r = \\sqrt{A / \\pi} = ${fmt(r)}$uTex',
          card1Title: 'Given Area',
          card1LaTeX: '${fmt(area)}$u2Tex',
          card2Title: 'r²',
          card2LaTeX: fmt(r2, maxDec: 2),
          card3Title: 'Radius r',
          card3LaTeX: '\\mathbf{${fmt(r)}$uTex}',
          bottomSummaryLaTeX: '\\text{Given } A = ${fmt(area)}$u2Tex \\implies r = \\mathbf{${fmt(r)}$uTex}',
        ),
      );
    }

    if (variant == 1) {
      // Given Circumference C -> find r, d, A (Ex. 17.1 #7b: C = 90 cm)
      final double circ = _parsePos(p1Raw, 'Circumference C ($u)');
      final double r = circ / (2.0 * pi);
      final double area = pi * r * r;

      final List<AreaPerimStep> steps = [
        AreaPerimStep(
          stepNumber: 1,
          ruleUsed: 'Make r the Subject of C = 2πr',
          title: 'Step 1: Divide Circumference by \$2\\pi\$ → \$r = \\frac{${fmt(circ)}}{2 \\times $piTex} = ${fmt(r)}$uTex\$!',
          description:
          '• **\$${fmt(circ)} = 2 \\times $piTex \\times r \\implies r = \\frac{${fmt(circ)}}{2 \\times $piTex} = \\mathbf{${fmt(r)}$uTex}\$** (Diameter **\$d = ${fmt(2 * r)}$uTex\$, Area **\$A = ${fmt(area)}$u2Tex\$**) ✓!',
          mathLinesLaTeX: [
            'r = \\frac{${fmt(circ)}}{2 \\times $piTex} = \\mathbf{${fmt(r)}$uTex}',
          ],
          isRuleRecall: true,
        ),
      ];

      final String hTex = '\\textbf{Reverse Circle (Given Circumference): } C = ${fmt(circ)}$uTex';
      return AreaPerimResult(
        toolMode: 1,
        ruleRecallTitle: 'Reverse Circumference Formula: r = C ÷ (2π)',
        ruleRecallBody:
        'Remember to divide by **\$2\\pi\$** (both **2** and **\$\\pi\$**!) to get the radius **\$r\$**.',
        finalAnswersLaTeX: {
          'Radius (r)': '\\mathbf{${fmt(r)}$uTex}',
          'Diameter (d)': '${fmt(2 * r)}$uTex',
          'Area (A)': '${fmt(area)}$u2Tex',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; r = \\mathbf{${fmt(r)}$uTex}',
        ]),
        steps: steps,
        canvasData: AreaPerimCanvasData(
          totalSteps: 1,
          circles: const [MensurationCircleSpec(cx: 0, cy: 0, radius: 4.0, stepIndex: 1)],
          segments: [
            MensurationSegment(x1: 0, y1: 0, x2: 4.0, y2: 0, stepIndex: 1, role: MensurationRole.heightDrop, isDashed: true, label: 'r = ${fmt(r)} $u', labelOffsetY: -12),
          ],
          points: const [MensurationPoint(x: 0, y: 0, label: 'O', labelDx: -10, labelDy: 12)],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'r = C / (2\\pi) = ${fmt(r)}$uTex',
          card1Title: 'Given C',
          card1LaTeX: '${fmt(circ)}$uTex',
          card2Title: 'Diameter d',
          card2LaTeX: '${fmt(2 * r)}$uTex',
          card3Title: 'Radius r',
          card3LaTeX: '\\mathbf{${fmt(r)}$uTex}',
          bottomSummaryLaTeX: '\\text{Given } C = ${fmt(circ)}$uTex \\implies r = \\mathbf{${fmt(r)}$uTex}',
        ),
      );
    }

    // Variant 2: Rectangle Word Problem: l = k*w + d, given Perimeter P (Ex. 17.1 #2)
    final double perim = _parsePos(p1Raw, 'Perimeter P ($u)');
    final double k = _parsePos(p2Raw.trim().isEmpty ? '2' : p2Raw, 'Multiplier k');
    final double d = _parseOpt(p3Raw, 0.0);

    // P = 2((k*w + d) + w) = 2(k + 1)w + 2d
    final double coeffW = 2.0 * (k + 1.0);
    final double rhs = perim - 2.0 * d;
    if (rhs <= 0) {
      throw const FormatException('Perimeter is too small for the given extra length.');
    }
    final double w = rhs / coeffW;
    final double l = k * w + d;
    final double area = l * w;

    final String lExprTex = d.abs() < 1e-9
        ? '${fmt(k)}w'
        : (d > 0 ? '${fmt(k)}w + ${fmt(d)}' : '${fmt(k)}w - ${fmt(d.abs())}');

    final List<AreaPerimStep> steps = [
      AreaPerimStep(
        stepNumber: 1,
        ruleUsed: 'Translate Word Problem Into Algebra (Let Width = w)',
        title: 'Step 1: Let Width = \$w\$ and Length \$l = $lExprTex\$, Then Substitute Into \$P = 2(l + w)\$!',
        description:
        '• Let the width be **\$w$uTex\$**. Then length **\$l = $lExprTex$uTex\$**.\n'
            '• Substitute into **\$P = 2(l + w)\$**: **\$${fmt(perim)} = 2(($lExprTex) + w)\$**.',
        mathLinesLaTeX: [
          'l = $lExprTex, \\qquad 2(($lExprTex) + w) = ${fmt(perim)}',
        ],
        isRuleRecall: true,
      ),
      AreaPerimStep(
        stepNumber: 2,
        ruleUsed: 'Solve Linear Equation for Width w & Length l',
        title: 'Step 2: Solve \$${fmt(coeffW)}w = ${fmt(rhs)}\$ → Width \$w = ${fmt(w)}$uTex\$, Length \$l = ${fmt(l)}$uTex\$!',
        description:
        '• Combine like terms: **\$${fmt(coeffW)}w = ${fmt(rhs)} \\implies w = \\frac{${fmt(rhs)}}{${fmt(coeffW)}} = \\mathbf{${fmt(w)}$uTex}\$**.\n'
            '• Substitute back: **\$l = ${fmt(k)}(${fmt(w)})${d.abs() > 1e-9 ? (d > 0 ? " + ${fmt(d)}" : " - ${fmt(d.abs())}") : ""} = \\mathbf{${fmt(l)}$uTex}\$**.',
        mathLinesLaTeX: [
          'w = \\frac{${fmt(rhs)}}{${fmt(coeffW)}} = \\mathbf{${fmt(w)}$uTex}, \\qquad l = \\mathbf{${fmt(l)}$uTex}',
        ],
      ),
      AreaPerimStep(
        stepNumber: 3,
        ruleUsed: 'Area of Rectangle = l × w',
        title: 'Step 3: Multiply Length by Width → \$A = ${fmt(l)} \\times ${fmt(w)} = ${fmt(area)}$u2Tex\$!',
        description:
        '• **\$A = l \\times w = ${fmt(l)} \\times ${fmt(w)} = \\mathbf{${fmt(area)}$u2Tex}\$** ✓!',
        mathLinesLaTeX: [
          'A = ${fmt(l)} \\times ${fmt(w)} = \\mathbf{${fmt(area)}$u2Tex}',
        ],
      ),
    ];

    final String hTex = '\\textbf{Rectangle Word Problem: } P = ${fmt(perim)}$uTex, \\; l = $lExprTex';
    return AreaPerimResult(
      toolMode: 1,
      ruleRecallTitle: 'Solving Perimeter Word Problems Without Guessing',
      ruleRecallBody:
      'Always assign a letter (**\$w\$**) to the smaller side, express length in terms of **\$w\$**, and solve **\$2(l + w) = P\$** before finding Area **\$lw\$**!',
      finalAnswersLaTeX: {
        'Width (w)': '\\mathbf{${fmt(w)}$uTex}',
        'Length (l)': '\\mathbf{${fmt(l)}$uTex}',
        'Area (A)': '\\mathbf{${fmt(area)}$u2Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'w = \\mathbf{${fmt(w)}$uTex}, \\quad l = \\mathbf{${fmt(l)}$uTex}, \\quad A = \\mathbf{${fmt(area)}$u2Tex}',
      ]),
      steps: steps,
      canvasData: AreaPerimCanvasData(
        totalSteps: steps.length,
        polygons: [
          MensurationPolygon(
            vertices: const [(x: 0, y: 0), (x: 8.4, y: 0), (x: 8.4, y: 4.4), (x: 0, y: 4.4)],
            stepIndex: 1,
            centerLabel: 'A = ${fmt(area)} $u²',
            activeOnSteps: const [3],
          ),
        ],
        segments: [
          MensurationSegment(x1: 0, y1: 0, x2: 8.4, y2: 0, stepIndex: 1, label: 'l = ${fmt(l)} $u', labelOffsetY: 14, activeOnSteps: const [2]),
          MensurationSegment(x1: 8.4, y1: 0, x2: 8.4, y2: 4.4, stepIndex: 1, label: 'w = ${fmt(w)} $u', labelOffsetX: 38, labelOffsetY: 0, activeOnSteps: const [2]),
          MensurationSegment(x1: 8.4, y1: 4.4, x2: 0, y2: 4.4, stepIndex: 1),
          MensurationSegment(x1: 0, y1: 4.4, x2: 0, y2: 0, stepIndex: 1),
        ],
        rightAngles: const [
          MensurationRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'w = ${fmt(w)}$uTex \\quad | \\quad l = ${fmt(l)}$uTex \\quad | \\quad A = ${fmt(area)}$u2Tex',
        card1Title: 'Width w',
        card1LaTeX: '\\mathbf{${fmt(w)}$uTex}',
        card2Title: 'Length l',
        card2LaTeX: '\\mathbf{${fmt(l)}$uTex}',
        card3Title: 'Area A',
        card3LaTeX: '\\mathbf{${fmt(area)}$u2Tex}',
        bottomSummaryLaTeX:
        'w = \\mathbf{${fmt(w)}$uTex}, \\quad l = \\mathbf{${fmt(l)}$uTex}, \\quad A = \\mathbf{${fmt(area)}$u2Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: COMPOUND & CUT-OUT PLANE SHAPES BUILDER (Ex. 17.1 #1e, #3, #4)
  // ===========================================================================
  static AreaPerimResult _solveCompoundShape({
    required int variant, // 0=L-Shape, 1=Rect+Semicircle(s), 2=Trapezium+Rect, 3=Annulus
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final double pi = _piVal(piMode);
    final String piTex = _piTex(piMode);

    // -------------------------------------------------------------------------
    // Variant 0: L-Shape / Stepped Cut-Out Polygon (Ex. 17.1 #3 — Fig. 17.11)
    // -------------------------------------------------------------------------
    if (variant == 0) {
      final double W = _parsePos(p1Raw, 'Outer Width W ($u)');
      final double H = _parsePos(p2Raw, 'Outer Height H ($u)');
      final double wc = _parsePos(p3Raw, 'Notch Cut-Out Width ($u)');
      final double hc = _parsePos(p4Raw, 'Notch Cut-Out Height ($u)');
      if (wc >= W || hc >= H) {
        throw const FormatException(
          'Notch dimensions must be strictly smaller than the outer width and height.',
        );
      }

      final double innerW = W - wc;
      final double innerH = H - hc;
      final double outerArea = W * H;
      final double cutArea = wc * hc;
      final double area = outerArea - cutArea;
      final double perim = 2.0 * (W + H);

      final List<AreaPerimStep> steps = [
        AreaPerimStep(
          stepNumber: 1,
          ruleUsed: 'Find Missing Inner Step Edges by Subtraction',
          title: 'Step 1: Derive Missing Inner Edges → \$W - w_c = ${fmt(innerW)}$uTex\$ and \$H - h_c = ${fmt(innerH)}$uTex\$!',
          description:
          '• **Horizontal inner step:** **\$${fmt(W)} - ${fmt(wc)} = \\mathbf{${fmt(innerW)}$uTex}\$**.\n'
              '• **Vertical inner step:** **\$${fmt(H)} - ${fmt(hc)} = \\mathbf{${fmt(innerH)}$uTex}\$**.',
          mathLinesLaTeX: [
            '\\text{Inner Horizontal} = ${fmt(W)} - ${fmt(wc)} = \\mathbf{${fmt(innerW)}$uTex}',
            '\\text{Inner Vertical} = ${fmt(H)} - ${fmt(hc)} = \\mathbf{${fmt(innerH)}$uTex}',
          ],
          isRuleRecall: true,
        ),
        AreaPerimStep(
          stepNumber: 2,
          ruleUsed: 'Subtract Cut-Out Notch Area from Bounding Rectangle',
          title: 'Step 2: Calculate Net Area → \$A = (${fmt(W)} \\times ${fmt(H)}) - (${fmt(wc)} \\times ${fmt(hc)}) = ${fmt(area)}$u2Tex\$!',
          description:
          '• **Full Bounding Rectangle:** **\$${fmt(W)} \\times ${fmt(H)} = ${fmt(outerArea)}$u2Tex\$**.\n'
              '• **Minus Corner Cut-Out:** **\$${fmt(outerArea)} - ${fmt(cutArea)} = \\mathbf{${fmt(area)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            'A = ${fmt(outerArea)} - ${fmt(cutArea)} = \\mathbf{${fmt(area)}$u2Tex}',
          ],
        ),
        AreaPerimStep(
          stepNumber: 3,
          ruleUsed: 'Trace All 6 Outer Boundary Edges for Perimeter',
          title: 'Step 3: Sum All 6 Outer Edges → \$P = ${fmt(W)} + ${fmt(H)} + ${fmt(innerW)} + ${fmt(hc)} + ${fmt(wc)} + ${fmt(innerH)} = ${fmt(perim)}$uTex\$!',
          description:
          '• Notice how the two inner steps push outward to match the full bounding rectangle: **\$P = 2(${fmt(W)} + ${fmt(H)}) = \\mathbf{${fmt(perim)}$uTex}\$** ✓!',
          mathLinesLaTeX: [
            'P = ${fmt(W)} + ${fmt(H)} + ${fmt(innerW)} + ${fmt(hc)} + ${fmt(wc)} + ${fmt(innerH)} = \\mathbf{${fmt(perim)}$uTex}',
          ],
        ),
      ];

      const double wW = 8.4, wH = 5.4;
      final double nX = wW * (1.0 - wc / W);
      final double nY = wH * (1.0 - hc / H);

      final String hTex = '\\textbf{L-Shape Cut-Out: } (${fmt(W)} \\times ${fmt(H)}) - (${fmt(wc)} \\times ${fmt(hc)})';
      return AreaPerimResult(
        toolMode: 2,
        ruleRecallTitle: 'L-Shape Mensuration Trick: Never Guess Missing Edges!',
        ruleRecallBody:
        'Always find the two missing inner edges by subtraction first, then compute **Area = Outer Rectangle − Cut-Out** and sum all **6 outer sides** for Perimeter!',
        finalAnswersLaTeX: {
          'Net Area (A)': '\\mathbf{${fmt(area)}$u2Tex}',
          'Perimeter (P)': '\\mathbf{${fmt(perim)}$uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          'A = \\mathbf{${fmt(area)}$u2Tex}, \\qquad P = \\mathbf{${fmt(perim)}$uTex}',
        ]),
        steps: steps,
        canvasData: AreaPerimCanvasData(
          totalSteps: steps.length,
          polygons: [
            MensurationPolygon(
              vertices: [
                const (x: 0, y: 0),
                const (x: wW, y: 0),
                (x: wW, y: nY),
                (x: nX, y: nY),
                (x: nX, y: wH),
                const (x: 0, y: wH),
              ],
              stepIndex: 1,
              centerLabel: 'A = ${fmt(area)} $u²',
              activeOnSteps: const [2],
            ),
          ],
          segments: [
            MensurationSegment(x1: 0, y1: 0, x2: wW, y2: 0, stepIndex: 1, label: '${fmt(W)} $u', labelOffsetY: 14, activeOnSteps: const [3]),
            MensurationSegment(x1: wW, y1: 0, x2: wW, y2: nY, stepIndex: 1, label: '${fmt(innerH)} $u', labelOffsetX: 28, labelOffsetY: 0, activeOnSteps: const [1, 3]),
            MensurationSegment(x1: wW, y1: nY, x2: nX, y2: nY, stepIndex: 1, label: '${fmt(wc)} $u', labelOffsetY: -12, activeOnSteps: const [3]),
            MensurationSegment(x1: nX, y1: nY, x2: nX, y2: wH, stepIndex: 1, label: '${fmt(hc)} $u', labelOffsetX: 26, labelOffsetY: 0, activeOnSteps: const [3]),
            MensurationSegment(x1: nX, y1: wH, x2: 0, y2: wH, stepIndex: 1, label: '${fmt(innerW)} $u', labelOffsetY: -13, activeOnSteps: const [1, 3]),
            MensurationSegment(x1: 0, y1: wH, x2: 0, y2: 0, stepIndex: 1, label: '${fmt(H)} $u', labelOffsetX: -28, labelOffsetY: 0, activeOnSteps: const [3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'A = ${fmt(area)}$u2Tex \\quad | \\quad P = ${fmt(perim)}$uTex',
          card1Title: 'Outer Box',
          card1LaTeX: '${fmt(outerArea)}$u2Tex',
          card2Title: 'Net Area',
          card2LaTeX: '\\mathbf{${fmt(area)}$u2Tex}',
          card3Title: 'Perimeter',
          card3LaTeX: '\\mathbf{${fmt(perim)}$uTex}',
          bottomSummaryLaTeX:
          '\\text{L-Shape: } \\; A = \\mathbf{${fmt(area)}$u2Tex}, \\quad P = \\mathbf{${fmt(perim)}$uTex}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // Variant 1: Rectangle + 1 or 2 Semicircular Ends (Ex. 17.1 #1e & WAEC Window)
    // -------------------------------------------------------------------------
    if (variant == 1) {
      final double d = _parsePos(p1Raw, 'Semicircle Diameter / Width d ($u)');
      final double rectH = _parseOpt(p2Raw, 0.0);
      if (rectH < 0) {
        throw const FormatException('Rectangle height cannot be negative.');
      }
      final int semiCount = _parseOpt(p3Raw, 1.0).round() == 2 ? 2 : 1;
      final double r = d / 2.0;

      final double rectArea = d * rectH;
      final double semiArea = 0.5 * pi * r * r * semiCount;
      final double totalArea = rectArea + semiArea;

      final double curvedLen = pi * r * semiCount;
      final double straightLen = semiCount == 1 ? (d + 2.0 * rectH) : (2.0 * rectH);
      final double totalPerim = curvedLen + straightLen;

      final String shapeTitle = rectH == 0
          ? 'Semicircle (d = ${fmt(d)} $u)'
          : (semiCount == 1
          ? 'Arch Window (Rect + 1 Semicircle)'
          : 'Stadium Track (Rect + 2 Semicircles)');

      final List<AreaPerimStep> steps = [
        AreaPerimStep(
          stepNumber: 1,
          ruleUsed: 'Find Semicircle Radius r = d ÷ 2',
          title: 'Step 1: Halve Diameter \$d = ${fmt(d)}$uTex\$ → Radius \$r = \\frac{${fmt(d)}}{2} = ${fmt(r)}$uTex\$!',
          description:
          '• **\$r = \\frac{d}{2} = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}$uTex}\$** (using **\$\\pi = $piTex\$**).',
          mathLinesLaTeX: ['r = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}$uTex}'],
          isRuleRecall: true,
        ),
        AreaPerimStep(
          stepNumber: 2,
          ruleUsed: 'Sum Sub-Areas (Rectangle + Semicircular End(s))',
          title: 'Step 2: Calculate Total Area → \$A = ${fmt(totalArea)}$u2Tex\$!',
          description: rectH == 0
              ? '• **Semicircle Area:** **\$A = \\frac{1}{2}\\pi r^2 = \\frac{1}{2} \\times $piTex \\times (${fmt(r)})^2 = \\mathbf{${fmt(totalArea)}$u2Tex}\$**.'
              : '• **Rectangle Area:** **\$${fmt(d)} \\times ${fmt(rectH)} = ${fmt(rectArea)}$u2Tex\$**.\n'
              '• **${semiCount == 1 ? "Semicircle Area (½πr²)" : "2 Semicircles = 1 Full Circle (πr²)"}:** **\$${fmt(semiArea)}$u2Tex\$**.\n'
              '• **Total Area:** **\$${fmt(rectArea)} + ${fmt(semiArea)} = \\mathbf{${fmt(totalArea)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            if (rectH > 0)
              'A = ${fmt(rectArea)} + ${fmt(semiArea)} = \\mathbf{${fmt(totalArea)}$u2Tex}'
            else
              'A = \\frac{1}{2} \\times $piTex \\times ${fmt(r)}^2 = \\mathbf{${fmt(totalArea)}$u2Tex}',
          ],
        ),
        AreaPerimStep(
          stepNumber: 3,
          ruleUsed: 'Outer Boundary Only (Exclude Internal Dashed Join!)',
          title: 'Step 3: Sum Outer Curved Arc(s) + Outer Straight Edges → \$P = ${fmt(totalPerim)}$uTex\$!',
          description:
          '• **Exam Guardrail:** Never include the dashed internal join line(s) where the semicircle meets the rectangle!\n'
              '• **Curved Boundary:** **\$${semiCount == 1 ? "\\pi r" : "2\\pi r"} = ${fmt(curvedLen)}$uTex\$**.\n'
              '• **Outer Straight Edges:** **\$${fmt(straightLen)}$uTex\$**.\n'
              '• **Total Perimeter:** **\$P = ${fmt(curvedLen)} + ${fmt(straightLen)} = \\mathbf{${fmt(totalPerim)}$uTex}\$** ✓!',
          mathLinesLaTeX: [
            'P = ${fmt(curvedLen)} + ${fmt(straightLen)} = \\mathbf{${fmt(totalPerim)}$uTex}',
          ],
        ),
      ];

      const double wr = 2.8;
      final double wh = rectH == 0 ? 0.0 : (4.2 * (rectH / d)).clamp(1.8, 4.6);
      final String hTex = '\\textbf{$shapeTitle: } A = ${fmt(totalArea)}$u2Tex';

      return AreaPerimResult(
        toolMode: 2,
        ruleRecallTitle: 'Arch & Semicircle Guardrail: Do NOT Add the Internal Join Line to Perimeter!',
        ruleRecallBody:
        'Perimeter means the **outside boundary only**. For a pure semicircle, **\$P = \\pi r + 2r\$**; for a rectangular arch window, **\$P = \\pi r + d + 2h\$**!',
        finalAnswersLaTeX: {
          'Radius (r)': '\\mathbf{${fmt(r)}$uTex}',
          'Total Area (A)': '\\mathbf{${fmt(totalArea)}$u2Tex}',
          'Total Perimeter (P)': '\\mathbf{${fmt(totalPerim)}$uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          'A = \\mathbf{${fmt(totalArea)}$u2Tex}, \\qquad P = \\mathbf{${fmt(totalPerim)}$uTex}',
        ]),
        steps: steps,
        canvasData: AreaPerimCanvasData(
          totalSteps: steps.length,
          polygons: [
            if (rectH > 0)
              MensurationPolygon(
                vertices: [
                  const (x: -wr, y: 0),
                  const (x: wr, y: 0),
                  (x: wr, y: wh),
                  (x: -wr, y: wh),
                ],
                stepIndex: 1,
                centerLabel: 'A = ${fmt(totalArea)} $u²',
                activeOnSteps: const [2],
              ),
          ],
          circles: [
            MensurationCircleSpec(
              cx: 0,
              cy: wh,
              radius: wr,
              startAngleRad: 0,
              sweepAngleRad: math.pi,
              closeChord: rectH == 0,
              stepIndex: 1,
              activeOnSteps: const [2, 3],
            ),
            if (semiCount == 2)
              MensurationCircleSpec(
                cx: 0,
                cy: 0,
                radius: wr,
                startAngleRad: math.pi,
                sweepAngleRad: math.pi,
                closeChord: false,
                stepIndex: 1,
                activeOnSteps: const [2, 3],
              ),
          ],
          segments: [
            if (rectH > 0) ...[
              if (semiCount == 1)
                MensurationSegment(x1: -wr, y1: 0, x2: wr, y2: 0, stepIndex: 1, label: 'd = ${fmt(d)} $u', labelOffsetY: 14, activeOnSteps: const [3]),
              MensurationSegment(x1: wr, y1: 0, x2: wr, y2: wh, stepIndex: 1, label: 'h = ${fmt(rectH)} $u', labelOffsetX: 34, labelOffsetY: 0, activeOnSteps: const [3]),
              MensurationSegment(x1: -wr, y1: wh, x2: -wr, y2: 0, stepIndex: 1, activeOnSteps: const [3]),
              MensurationSegment(x1: -wr, y1: wh, x2: wr, y2: wh, stepIndex: 1, role: MensurationRole.heightDrop, isDashed: true, label: 'r = ${fmt(r)} $u', labelOffsetY: 12),
            ] else
              MensurationSegment(x1: -wr, y1: 0, x2: wr, y2: 0, stepIndex: 1, label: 'd = ${fmt(d)} $u', labelOffsetY: 14, activeOnSteps: const [3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'A = ${fmt(totalArea)}$u2Tex \\quad | \\quad P = ${fmt(totalPerim)}$uTex',
          card1Title: 'Radius r',
          card1LaTeX: '${fmt(r)}$uTex',
          card2Title: 'Total Area',
          card2LaTeX: '\\mathbf{${fmt(totalArea)}$u2Tex}',
          card3Title: 'Perimeter',
          card3LaTeX: '\\mathbf{${fmt(totalPerim)}$uTex}',
          bottomSummaryLaTeX:
          'A = \\mathbf{${fmt(totalArea)}$u2Tex}, \\qquad P = \\mathbf{${fmt(totalPerim)}$uTex}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // Variant 2: Trapezium + Rectangle Composite (Ex. 17.1 #4 — Fig. 17.12)
    // -------------------------------------------------------------------------
    if (variant == 2) {
      final double baseW = _parsePos(p1Raw, 'Bottom Base Width W ($u)');
      final double rectH = _parsePos(p2Raw, 'Rectangle Height h₁ ($u)');
      final double topW = _parsePos(p3Raw, 'Top Parallel Side a ($u)');
      final double trapH = _parsePos(p4Raw, 'Trapezium Height h₂ ($u)');

      final double overhang = (baseW - topW).abs() / 2.0;
      final double slant = math.sqrt(trapH * trapH + overhang * overhang);
      final double rectArea = baseW * rectH;
      final double trapArea = 0.5 * (baseW + topW) * trapH;
      final double totalArea = rectArea + trapArea;
      final double totalPerim = baseW + 2.0 * rectH + topW + 2.0 * slant;

      final List<AreaPerimStep> steps = [
        AreaPerimStep(
          stepNumber: 1,
          ruleUsed: 'Split Composite Shape Into Rectangle + Trapezium',
          title: 'Step 1: Compute Rectangle Area (\$${fmt(rectArea)}$u2Tex\$) + Trapezium Area (\$${fmt(trapArea)}$u2Tex\$) = \$${fmt(totalArea)}$u2Tex\$!',
          description:
          '• **Lower Rectangle:** **\$${fmt(baseW)} \\times ${fmt(rectH)} = \\mathbf{${fmt(rectArea)}$u2Tex}\$**.\n'
              '• **Upper Isosceles Trapezium:** **\$\\frac{1}{2}(${fmt(baseW)} + ${fmt(topW)})(${fmt(trapH)}) = \\mathbf{${fmt(trapArea)}$u2Tex}\$**.\n'
              '• **Total Area:** **\$${fmt(rectArea)} + ${fmt(trapArea)} = \\mathbf{${fmt(totalArea)}$u2Tex}\$**.',
          mathLinesLaTeX: [
            'A = ${fmt(rectArea)} + ${fmt(trapArea)} = \\mathbf{${fmt(totalArea)}$u2Tex}',
          ],
          isRuleRecall: true,
        ),
        AreaPerimStep(
          stepNumber: 2,
          ruleUsed: 'Pythagoras on Slant Edges & Outer Perimeter',
          title: 'Step 2: Find Slanted Side \$s = ${fmt(slant)}$uTex\$ → Total Perimeter \$P = ${fmt(totalPerim)}$uTex\$!',
          description:
          '• Horizontal offset on each side: **\$\\frac{|${fmt(baseW)} - ${fmt(topW)}|}{2} = ${fmt(overhang)}$uTex\$**.\n'
              '• **Slant Edge:** **\$s = \\sqrt{${fmt(trapH)}^2 + ${fmt(overhang)}^2} = \\mathbf{${fmt(slant)}$uTex}\$**.\n'
              '• **Outer Perimeter:** **\$P = ${fmt(baseW)} + 2(${fmt(rectH)}) + ${fmt(topW)} + 2(${fmt(slant)}) = \\mathbf{${fmt(totalPerim)}$uTex}\$** ✓!',
          mathLinesLaTeX: [
            's = \\sqrt{${fmt(trapH)}^2 + ${fmt(overhang)}^2} = \\mathbf{${fmt(slant)}$uTex}',
            'P = ${fmt(baseW)} + 2(${fmt(rectH)}) + ${fmt(topW)} + 2(${fmt(slant)}) = \\mathbf{${fmt(totalPerim)}$uTex}',
          ],
        ),
      ];

      final String hTex = '\\textbf{Trapezium + Rectangle Composite: } A = ${fmt(totalArea)}$u2Tex';
      return AreaPerimResult(
        toolMode: 2,
        ruleRecallTitle: 'Composite Polygons: Add Sub-Areas, Trace Only Outer Edges!',
        ruleRecallBody:
        'Split the figure cleanly along a horizontal line, sum the sub-areas, and trace around the **outside boundary** only for perimeter.',
        finalAnswersLaTeX: {
          'Total Area (A)': '\\mathbf{${fmt(totalArea)}$u2Tex}',
          'Total Perimeter (P)': '\\mathbf{${fmt(totalPerim)}$uTex}',
          'Slant Edge (s)': '${fmt(slant)}$uTex',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          'A = \\mathbf{${fmt(totalArea)}$u2Tex}, \\qquad P = \\mathbf{${fmt(totalPerim)}$uTex}',
        ]),
        steps: steps,
        canvasData: AreaPerimCanvasData(
          totalSteps: steps.length,
          polygons: [
            MensurationPolygon(
              vertices: const [
                (x: 0, y: 0),
                (x: 8.0, y: 0),
                (x: 8.0, y: 2.8),
                (x: 6.2, y: 5.4),
                (x: 1.8, y: 5.4),
                (x: 0, y: 2.8),
              ],
              stepIndex: 1,
              centerLabel: 'A = ${fmt(totalArea)} $u²',
              activeOnSteps: const [1],
            ),
          ],
          segments: [
            MensurationSegment(x1: 0, y1: 0, x2: 8.0, y2: 0, stepIndex: 1, label: '${fmt(baseW)} $u', labelOffsetY: 14, activeOnSteps: const [2]),
            MensurationSegment(x1: 8.0, y1: 0, x2: 8.0, y2: 2.8, stepIndex: 1, label: '${fmt(rectH)} $u', labelOffsetX: 28, labelOffsetY: 0, activeOnSteps: const [2]),
            MensurationSegment(x1: 8.0, y1: 2.8, x2: 6.2, y2: 5.4, stepIndex: 1, label: 's = ${fmt(slant)}', labelOffsetX: 30, labelOffsetY: 0, activeOnSteps: const [2]),
            MensurationSegment(x1: 6.2, y1: 5.4, x2: 1.8, y2: 5.4, stepIndex: 1, label: '${fmt(topW)} $u', labelOffsetY: -13, activeOnSteps: const [2]),
            MensurationSegment(x1: 1.8, y1: 5.4, x2: 0, y2: 2.8, stepIndex: 1, activeOnSteps: const [2]),
            MensurationSegment(x1: 0, y1: 2.8, x2: 0, y2: 0, stepIndex: 1, activeOnSteps: const [2]),
            const MensurationSegment(x1: 0, y1: 2.8, x2: 8.0, y2: 2.8, stepIndex: 1, role: MensurationRole.heightDrop, isDashed: true),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'A = ${fmt(totalArea)}$u2Tex \\quad | \\quad P = ${fmt(totalPerim)}$uTex',
          card1Title: 'Rect + Trap',
          card1LaTeX: '${fmt(rectArea)} + ${fmt(trapArea)}',
          card2Title: 'Total Area',
          card2LaTeX: '\\mathbf{${fmt(totalArea)}$u2Tex}',
          card3Title: 'Perimeter',
          card3LaTeX: '\\mathbf{${fmt(totalPerim)}$uTex}',
          bottomSummaryLaTeX: 'A = \\mathbf{${fmt(totalArea)}$u2Tex}, \\qquad P = \\mathbf{${fmt(totalPerim)}$uTex}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // Variant 3: Concentric Ring / Annulus (R & r)
    // -------------------------------------------------------------------------
    final double bigR = _parsePos(p1Raw, 'Outer Radius R ($u)');
    final double smallR = _parsePos(p2Raw, 'Inner Radius r ($u)');
    if (smallR >= bigR) {
      throw const FormatException('Outer radius R must be strictly greater than inner radius r.');
    }
    final double diffSq = bigR * bigR - smallR * smallR;
    final double ringArea = pi * diffSq;
    final double outerCirc = 2.0 * pi * bigR;
    final double innerCirc = 2.0 * pi * smallR;

    final List<AreaPerimStep> steps = [
      AreaPerimStep(
        stepNumber: 1,
        ruleUsed: 'Annulus Area = π(R² − r²) = π(R − r)(R + r)',
        title: 'Step 1: Factorise \$R^2 - r^2 = (${fmt(bigR)} - ${fmt(smallR)})(${fmt(bigR)} + ${fmt(smallR)}) = ${fmt(diffSq)}\$ → \$A = ${fmt(ringArea)}$u2Tex\$!',
        description:
        '• **Difference of Two Squares:** **\$${fmt(bigR)}^2 - ${fmt(smallR)}^2 = (${fmt(bigR - smallR)})(${fmt(bigR + smallR)}) = \\mathbf{${fmt(diffSq)}}\$**.\n'
            '• **Ring Area:** **\$A = $piTex \\times ${fmt(diffSq)} = \\mathbf{${fmt(ringArea)}$u2Tex}\$** ✓!',
        mathLinesLaTeX: [
          'A = \\pi(R^2 - r^2) = $piTex(${fmt(bigR)} - ${fmt(smallR)})(${fmt(bigR)} + ${fmt(smallR)}) = \\mathbf{${fmt(ringArea)}$u2Tex}',
        ],
        isRuleRecall: true,
      ),
    ];

    final double innerScale = (4.0 * (smallR / bigR)).clamp(1.0, 3.3);
    final String hTex = '\\textbf{Concentric Ring (Annulus): } R = ${fmt(bigR)}$uTex, \\; r = ${fmt(smallR)}$uTex';
    return AreaPerimResult(
      toolMode: 2,
      ruleRecallTitle: 'Concentric Ring Shortcut: A = π(R − r)(R + r)',
      ruleRecallBody:
      'Using **\$R^2 - r^2 = (R - r)(R + r)\$** avoids squaring large numbers and makes cancelling **\$7\$** with **\$\\pi = \\frac{22}{7}\$** effortless!',
      finalAnswersLaTeX: {
        'Shaded Ring Area': '\\mathbf{${fmt(ringArea)}$u2Tex}',
        'Outer Circumference': '${fmt(outerCirc)}$uTex',
        'Inner Circumference': '${fmt(innerCirc)}$uTex',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'A_{\\text{ring}} = \\mathbf{${fmt(ringArea)}$u2Tex}',
      ]),
      steps: steps,
      canvasData: AreaPerimCanvasData(
        totalSteps: 1,
        circles: [
          const MensurationCircleSpec(cx: 0, cy: 0, radius: 4.0, stepIndex: 1),
          MensurationCircleSpec(cx: 0, cy: 0, radius: innerScale, isCutOut: true, stepIndex: 1),
        ],
        segments: [
          MensurationSegment(x1: 0, y1: 0, x2: 4.0, y2: 0, stepIndex: 1, role: MensurationRole.heightDrop, isDashed: true, label: 'R = ${fmt(bigR)}', labelOffsetX: 16, labelOffsetY: -12),
          MensurationSegment(x1: 0, y1: 0, x2: -innerScale, y2: 0, stepIndex: 1, role: MensurationRole.diagonalLine, isDashed: true, label: 'r = ${fmt(smallR)}', labelOffsetY: 13),
        ],
        points: const [MensurationPoint(x: 0, y: 0, label: 'O', labelDx: 0, labelDy: -14)],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'A = \\pi(R^2 - r^2) = ${fmt(ringArea)}$u2Tex',
        card1Title: 'Outer R',
        card1LaTeX: '${fmt(bigR)}$uTex',
        card2Title: 'Inner r',
        card2LaTeX: '${fmt(smallR)}$uTex',
        card3Title: 'Ring Area',
        card3LaTeX: '\\mathbf{${fmt(ringArea)}$u2Tex}',
        bottomSummaryLaTeX: 'A_{\\text{ring}} = \\mathbf{${fmt(ringArea)}$u2Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: SAME-BASE BETWEEN-PARALLELS THEOREM STUDIO (Figs. 17.8, 17.9, 17.13)
  // ===========================================================================
  static AreaPerimResult _solveParallelTheoremLab({
    required int variant, // 0 = Triangles on same base, 1 = Parallelograms on same base
    required String u,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final bool isPara = variant == 1;

    final double base = _parsePos(p1Raw, 'Common Base ($u)');
    final double height = _parsePos(p2Raw, 'Perpendicular Height h ($u)');
    final double shift = _parseOpt(p3Raw, 3.0);

    final double area = isPara ? (base * height) : (0.5 * base * height);

    final List<AreaPerimStep> steps = [
      AreaPerimStep(
        stepNumber: 1,
        ruleUsed: isPara
            ? 'Theorem: Parallelograms on Same Base & Between Same Parallels Are Equal in Area'
            : 'Theorem: Triangles on Same Base & Between Same Parallels Are Equal in Area',
        title: isPara
            ? 'Step 1: Both Parallelograms Share Base \$${fmt(base)}$uTex\$ and Perpendicular Height \$h = ${fmt(height)}$uTex\$!'
            : 'Step 1: Both Triangles Share Base \$${fmt(base)}$uTex\$ and Perpendicular Height \$h = ${fmt(height)}$uTex\$!',
        description:
        '• Because the top line is **parallel** to the base line, the perpendicular distance **\$h = ${fmt(height)}$uTex\$** between them is constant everywhere.\n'
            '• Drag the **Top Vertex Slide** slider above the diagram to see the second ${isPara ? "parallelogram" : "triangle"} shear along the top parallel while its area stays locked at **\$${fmt(area)}$u2Tex\$**!',
        mathLinesLaTeX: [
          isPara
              ? '\\text{Area}(ABEF) = \\text{Area}(ABCD) = b \\times h'
              : '\\text{Area}(\\triangle PXY) = \\text{Area}(\\triangle QXY) = \\frac{1}{2}bh',
        ],
        isRuleRecall: true,
      ),
      AreaPerimStep(
        stepNumber: 2,
        ruleUsed: 'Calculate Shared Exact Area',
        title: 'Step 2: Shared Area = \$${isPara ? "${fmt(base)} \\times ${fmt(height)}" : "\\frac{1}{2} \\times ${fmt(base)} \\times ${fmt(height)}"} = ${fmt(area)}$u2Tex\$!',
        description:
        '• **Shared Area:** **\$\\mathbf{${fmt(area)}$u2Tex}\$** ✓!',
        mathLinesLaTeX: [
          isPara
              ? '\\text{Area} = ${fmt(base)} \\times ${fmt(height)} = \\mathbf{${fmt(area)}$u2Tex}'
              : '\\text{Area} = \\frac{1}{2} \\times ${fmt(base)} \\times ${fmt(height)} = \\mathbf{${fmt(area)}$u2Tex}',
        ],
      ),
    ];

    final String hTex = isPara
        ? '\\textbf{Same-Base Parallelograms Theorem: } \\text{Area} = ${fmt(area)}$u2Tex'
        : '\\textbf{Same-Base Triangles Theorem: } \\text{Area} = ${fmt(area)}$u2Tex';

    return AreaPerimResult(
      toolMode: 3,
      ruleRecallTitle: isPara
          ? 'Parallelograms on the Same Base & Between the Same Parallels Have EQUAL Area!'
          : 'Triangles on the Same Base & Between the Same Parallels Have EQUAL Area!',
      ruleRecallBody:
      'Sliding the top vertex/edge along a line **parallel** to the base changes the side lengths and angles, **NOT** the base **\$b\$** or perpendicular height **\$h\$** — so the area never changes!',
      finalAnswersLaTeX: {
        'Common Base (b)': '${fmt(base)}$uTex',
        'Perpendicular Height (h)': '${fmt(height)}$uTex',
        'Equal Area (Both Shapes)': '\\mathbf{${fmt(area)}$u2Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\text{Shared Area} = \\mathbf{${fmt(area)}$u2Tex}',
      ]),
      steps: steps,
      canvasData: AreaPerimCanvasData(
        totalSteps: steps.length,
        isParallelTheoremLab: true,
        defaultSlideShift: shift.clamp(-4.0, 5.0),
        polygons: isPara
            ? const [
          MensurationPolygon(
            vertices: [(x: -2.5, y: 0), (x: 2.5, y: 0), (x: 2.5, y: 4.0), (x: -2.5, y: 4.0)],
            stepIndex: 1,
          ),
        ]
            : const [
          MensurationPolygon(
            vertices: [(x: -2.5, y: 0), (x: 2.5, y: 0), (x: -1.2, y: 4.0)],
            stepIndex: 1,
          ),
        ],
        segments: [
          const MensurationSegment(x1: -6.5, y1: 0, x2: 6.5, y2: 0, stepIndex: 1, role: MensurationRole.parallelGuide, parallelArrows: true),
          const MensurationSegment(x1: -6.5, y1: 4.0, x2: 6.5, y2: 4.0, stepIndex: 1, role: MensurationRole.parallelGuide, parallelArrows: true),
          MensurationSegment(x1: -2.5, y1: 0, x2: 2.5, y2: 0, stepIndex: 1, label: 'Base = ${fmt(base)} $u', labelOffsetY: 14),
          MensurationSegment(x1: -2.5, y1: 4.0, x2: -2.5, y2: 0, stepIndex: 1, role: MensurationRole.heightDrop, isDashed: true, label: 'h = ${fmt(height)} $u', labelOffsetX: -36, labelOffsetY: 0),
        ],
        rightAngles: const [
          MensurationRightAngle(vx: -2.5, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{Drag the Slider Below to Slide Along the Top Parallel Line!}',
        card1Title: 'Common Base',
        card1LaTeX: '${fmt(base)}$uTex',
        card2Title: 'Constant Height',
        card2LaTeX: '${fmt(height)}$uTex',
        card3Title: 'Equal Area',
        card3LaTeX: '\\mathbf{${fmt(area)}$u2Tex}',
        bottomSummaryLaTeX: '\\text{Equal Area} = \\mathbf{${fmt(area)}$u2Tex} \\quad (\\text{Same Base \\& Same Parallels})',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: INTERACTIVE 7-SHAPE FORMULA & UNIT REFERENCE MATRIX
  // ===========================================================================
  static AreaPerimResult _solveFormulaMatrix() {
    const List<ShapeFormulaRow> rows = [
      ShapeFormulaRow(
        shapeIndex: 0,
        shapeName: 'Circle',
        perimeterLaTeX: 'C = 2\\pi r = \\pi d',
        areaLaTeX: 'A = \\pi r^2',
        keyNote: 'r = d ÷ 2; π ≈ 22/7 or 3.142',
      ),
      ShapeFormulaRow(
        shapeIndex: 1,
        shapeName: 'Square',
        perimeterLaTeX: 'P = 4S',
        areaLaTeX: 'A = S^2 = \\frac{1}{2}d^2',
        keyNote: '4 equal sides, 90° corners',
      ),
      ShapeFormulaRow(
        shapeIndex: 2,
        shapeName: 'Rectangle',
        perimeterLaTeX: 'P = 2(x + y)',
        areaLaTeX: 'A = xy',
        keyNote: 'Opposite sides equal & parallel',
      ),
      ShapeFormulaRow(
        shapeIndex: 3,
        shapeName: 'Parallelogram',
        perimeterLaTeX: 'P = 2(x + y)',
        areaLaTeX: 'A = xh = xy\\sin\\alpha',
        keyNote: 'h must be perpendicular to base x',
      ),
      ShapeFormulaRow(
        shapeIndex: 4,
        shapeName: 'Rhombus',
        perimeterLaTeX: 'P = 4x',
        areaLaTeX: 'A = \\frac{1}{2}d_1 d_2 = x^2\\sin\\alpha',
        keyNote: 'Diagonals bisect at 90°',
      ),
      ShapeFormulaRow(
        shapeIndex: 5,
        shapeName: 'Triangle',
        perimeterLaTeX: 'P = a + b + c',
        areaLaTeX: 'A = \\frac{1}{2}bh = \\frac{1}{2}ac\\sin\\beta',
        keyNote: 'Included angle β between a & c',
      ),
      ShapeFormulaRow(
        shapeIndex: 6,
        shapeName: 'Trapezium',
        perimeterLaTeX: 'P = x + y + p + q',
        areaLaTeX: 'A = \\frac{1}{2}(x + y)h',
        keyNote: 'x and y are the parallel sides',
      ),
    ];

    final AreaPerimResult spotlight = _solveStandardShape(
      shapeIndex: 6,
      variant: 2,
      piMode: 0,
      u: 'cm',
      p1Raw: '5',
      p2Raw: '9',
      p3Raw: '3',
      p4Raw: '',
      p5Raw: '',
    );

    return AreaPerimResult(
      toolMode: 4,
      ruleRecallTitle: 'Complete 7-Shape Mensuration Reference Matrix — Tap Any Row to Launch!',
      ruleRecallBody:
      'Tap any plane shape row below to open its interactive diagram and step-by-step calculator immediately.',
      formulaRows: rows,
      finalAnswersLaTeX: spotlight.finalAnswersLaTeX,
      workingsLaTeX: spotlight.workingsLaTeX,
      steps: spotlight.steps,
      canvasData: spotlight.canvasData,
    );
  }
}