import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'quadrilaterals_theorems_models.dart';

class QuadrilateralsTheoremsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC QUADRILATERAL PRESETS (Zero textbook page references)
  // ===========================================================================
  static const List<QuadThmPreset> examPresets = [
    // Mode 0: 6-Quadrilateral Explorer
    QuadThmPreset(
      chipLabel: "Explore: Square (4 Symmetry Axes & All Properties)",
      quadMode: 0,
      variant: 0,
    ),
    QuadThmPreset(
      chipLabel: "Explore: Rectangle (2 Symmetry Axes & Equal Diags)",
      quadMode: 0,
      variant: 1,
    ),
    QuadThmPreset(
      chipLabel: "Explore: Parallelogram (Opposite Sides & Angles Equal)",
      quadMode: 0,
      variant: 2,
    ),
    QuadThmPreset(
      chipLabel: "Explore: Rhombus (90° Diagonals & Angle Bisectors)",
      quadMode: 0,
      variant: 3,
    ),
    QuadThmPreset(
      chipLabel: "Explore: Kite (Adjacent Equal Pairs & 1 Main Axis)",
      quadMode: 0,
      variant: 4,
    ),
    QuadThmPreset(
      chipLabel: "Explore: Trapezium (1 Parallel Pair + Special Cases)",
      quadMode: 0,
      variant: 5,
    ),

    // Mode 1: Parallelogram Angles & Extended Base
    QuadThmPreset(
      chipLabel: "Parallelogram Corner: 120° → Find x, p & q",
      quadMode: 1,
      variant: 0,
      p1: "120",
    ),
    QuadThmPreset(
      chipLabel: "Extended Base + Diagonal: ∠ADE=110°, ∠ABD=26° → ∠DBC",
      quadMode: 1,
      variant: 1,
      p1: "110",
      p2: "26",
    ),

    // Mode 2: Rhombus & Kite Diagonal Angles
    QuadThmPreset(
      chipLabel: "Rhombus Diagonals: Bottom ∠ = 42° → Find a & b",
      quadMode: 2,
      variant: 0,
      p1: "42",
    ),
    QuadThmPreset(
      chipLabel: "Symmetric Kite / Rhombus: Tip = 40° → Find x & y",
      quadMode: 2,
      variant: 1,
      p1: "40",
    ),
    QuadThmPreset(
      chipLabel: "General Kite Diagonals: Right 40°, Left 64° → x & y",
      quadMode: 2,
      variant: 1,
      p1: "40",
      p2: "64",
    ),

    // Mode 3: Parallel-Split Trapezium
    QuadThmPreset(
      chipLabel: "Parallel-Split Trapezium: 60° & 45° → Find x & y",
      quadMode: 3,
      variant: 0,
      p1: "60",
      p2: "45",
    ),

    // Mode 4: Square Area <-> Half-Perimeter & Parallelogram Height
    QuadThmPreset(
      chipLabel: "WAEC Symbolic Square: Area = R cm² → Half-Perimeter = 2√R",
      quadMode: 4,
      variant: 0,
      p1: "R",
    ),
    QuadThmPreset(
      chipLabel: "Numeric Square: Area = 50 cm² → Side, Half-Perim & Diag",
      quadMode: 4,
      variant: 1,
      p1: "50",
    ),
    QuadThmPreset(
      chipLabel: "Parallelogram Height: Area = 96 cm², Base = 8 cm → h = 12",
      quadMode: 4,
      variant: 2,
      p1: "96",
      p2: "8",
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

  /// Formats `sqrt(val)` cleanly as an exact integer or simplified surd.
  static String _exactSqrtLaTeX(double sqVal) {
    final double root = math.sqrt(sqVal);
    if ((root - root.roundToDouble()).abs() < 1e-9) {
      return root.round().toString();
    }
    if ((sqVal - sqVal.roundToDouble()).abs() < 1e-9) {
      final int n = sqVal.round();
      int outCoeff = 1;
      int rem = n;
      for (int f = 2; f * f <= rem; f++) {
        while (rem % (f * f) == 0) {
          outCoeff *= f;
          rem ~/= (f * f);
        }
      }
      if (rem == 1) return '$outCoeff';
      if (outCoeff == 1) return '\\sqrt{$rem}';
      return '$outCoeff\\sqrt{$rem}';
    }
    return '\\sqrt{${fmt(sqVal)}}';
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
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|=|²|√|Δ|⊂)');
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
          case '²':
            out.write('^{2}');
            break;
          case '√':
            out.write('\\sqrt{}');
            break;
          case 'Δ':
            out.write('\\triangle ');
            break;
          case '⊂':
            out.write(' \\subset ');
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
    final double? v = double.tryParse(s);
    if (v == null || v <= 0) {
      throw FormatException('$name must be a positive number greater than 0.');
    }
    return v;
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<QuadThmStep> steps,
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
  static QuadThmResult solve({
    required int quadMode,
    int variant = 0,
    String p1Raw = '',
    String p2Raw = '',
  }) {
    try {
      switch (quadMode) {
        case 0:
          return _solveShapeExplorer(variant: variant);
        case 1:
          return _solveParallelogramAngles(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 2:
          return _solveRhombusAndKiteDiagonals(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 3:
          return _solveParallelSplitTrapezium(p1Raw: p1Raw, p2Raw: p2Raw);
        case 4:
          return _solveSquareAndAreaHeight(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        default:
          return QuadThmResult.error(
            quadMode: quadMode,
            variant: variant,
            message: 'Unknown Quadrilaterals mode.',
          );
      }
    } catch (e) {
      return QuadThmResult.error(
        quadMode: quadMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: 6-QUADRILATERAL PROPERTY & SYMMETRY EXPLORER (Figs. 14.1–14.6)
  // ===========================================================================
  static QuadThmResult _solveShapeExplorer({required int variant}) {
    switch (variant) {
      case 0: // SQUARE (Fig. 14.1)
        const double s = 3.2;
        const double h = s / 2.0;
        final List<QuadThmPoint> pts = const [
          QuadThmPoint(x: -h, y: -h, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
          QuadThmPoint(x: h, y: -h, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
          QuadThmPoint(x: h, y: h, label: 'C', stepIndex: 1, labelDx: 14, labelDy: -14),
          QuadThmPoint(x: -h, y: h, label: 'D', stepIndex: 1, labelDx: -14, labelDy: -14),
          QuadThmPoint(x: 0, y: 0, label: 'O', stepIndex: 3, labelDx: 10, labelDy: 14, isHighlight: true),
        ];
        final List<QuadThmLine> lines = const [
          QuadThmLine(x1: -h, y1: -h, x2: h, y2: -h, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1, equalTickMarks: 1, activeOnSteps: [1]),
          QuadThmLine(x1: h, y1: -h, x2: h, y2: h, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2, equalTickMarks: 1, activeOnSteps: [1]),
          QuadThmLine(x1: -h, y1: h, x2: h, y2: h, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1, equalTickMarks: 1, activeOnSteps: [1]),
          QuadThmLine(x1: -h, y1: -h, x2: -h, y2: h, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2, equalTickMarks: 1, activeOnSteps: [1]),
          // Diagonals (also 2 of the 4 symmetry axes!)
          QuadThmLine(x1: -h - 0.35, y1: -h - 0.35, x2: h + 0.35, y2: h + 0.35, stepIndex: 3, role: QuadThmLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: [3, 4]),
          QuadThmLine(x1: -h - 0.35, y1: h + 0.35, x2: h + 0.35, y2: -h - 0.35, stepIndex: 3, role: QuadThmLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: [3, 4]),
          // Horizontal & vertical symmetry axes
          QuadThmLine(x1: -h - 0.5, y1: 0, x2: h + 0.5, y2: 0, stepIndex: 4, role: QuadThmLayerRole.targetResult, isDashed: true, activeOnSteps: [4]),
          QuadThmLine(x1: 0, y1: -h - 0.5, x2: 0, y2: h + 0.5, stepIndex: 4, role: QuadThmLayerRole.targetResult, isDashed: true, activeOnSteps: [4]),
        ];
        final List<QuadThmRightAngle> rAngles = const [
          QuadThmRightAngle(vx: -h, vy: -h, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.38, stepIndex: 2, activeOnSteps: [2]),
          QuadThmRightAngle(vx: h, vy: -h, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: 0.38, stepIndex: 2, activeOnSteps: [2]),
          QuadThmRightAngle(vx: h, vy: h, angle1Rad: math.pi, angle2Rad: -math.pi / 2, sizeWorld: 0.38, stepIndex: 2, activeOnSteps: [2]),
          QuadThmRightAngle(vx: -h, vy: h, angle1Rad: 0, angle2Rad: -math.pi / 2, sizeWorld: 0.38, stepIndex: 2, activeOnSteps: [2]),
          QuadThmRightAngle(vx: 0, vy: 0, angle1Rad: math.pi / 4, angle2Rad: 3 * math.pi / 4, sizeWorld: 0.34, stepIndex: 3, activeOnSteps: [3]),
        ];
        final List<QuadThmStep> steps = const [
          QuadThmStep(
            stepNumber: 1,
            ruleUsed: 'Sides & Parallel Pairs',
            title: 'Step 1: Sides — All 4 Sides Are Equal & Opposite Sides Are Parallel!',
            description:
            '• **Equal Sides:** **\$|AB| = |BC| = |CD| = |DA|\$** (matching single ticks **`|`**).\n'
                '• **Parallel Pairs:** **\$\\overline{AB} \\parallel \\overline{DC}\$** (`>`) and **\$\\overline{AD} \\parallel \\overline{BC}\$** (`>>`).',
            mathLinesLaTeX: ['|AB| = |BC| = |CD| = |DA|, \\qquad \\overline{AB} \\parallel \\overline{DC}, \\; \\overline{AD} \\parallel \\overline{BC}'],
            isRuleRecall: true,
          ),
          QuadThmStep(
            stepNumber: 2,
            ruleUsed: 'Interior Angles (360° Check)',
            title: 'Step 2: Angles — All 4 Corners Are Exact \$90^\\circ\$ Right Angles!',
            description:
            '• Every corner measures **\$90^\\circ\$**, so the sum of interior angles is **\$4 \\times 90^\\circ = 360^\\circ\$** ✓!',
            mathLinesLaTeX: ['\\hat{A} = \\hat{B} = \\hat{C} = \\hat{D} = 90^\\circ \\implies \\text{Sum} = 4 \\times 90^\\circ = \\mathbf{360^\\circ} \\; \\checkmark'],
          ),
          QuadThmStep(
            stepNumber: 3,
            ruleUsed: 'Diagonal Properties (All 4 Superpowers!)',
            title: 'Step 3: Diagonals — Equal, Bisect Each Other at \$90^\\circ\$, & Bisect Corner Angles!',
            description:
            '• **Equal Length:** **\$|AC| = |BD|\$**.\n'
                '• **Bisect at \$90^\\circ\$:** **\$|OA| = |OB| = |OC| = |OD|\$** and **\$\\overline{AC} \\perp \\overline{BD}\$**.\n'
                '• **Bisect Corners:** Each diagonal splits every **\$90^\\circ\$** corner into two **\$45^\\circ\$** halves!',
            mathLinesLaTeX: ['|AC| = |BD|, \\quad \\overline{AC} \\perp \\overline{BD}, \\quad \\text{Half-corner} = 45^\\circ'],
          ),
          QuadThmStep(
            stepNumber: 4,
            ruleUsed: 'Symmetry & Quadrilateral Family Hierarchy',
            title: 'Step 4: 4 Lines of Symmetry & Why a Square Belongs to Every Special Family!',
            description:
            '• A square has **4 lines of symmetry** (2 diagonals + 2 mid-line axes).\n'
                '• **Family Hierarchy:** Because a square has 4 right angles (like a rectangle), 4 equal sides (like a rhombus), and 2 parallel pairs (like a parallelogram), **Square \$\\subset\$ Rectangle / Rhombus \$\\subset\$ Parallelogram \$\\subset\$ Quadrilateral**!',
            mathLinesLaTeX: ['\\text{Square} \\subset \\text{Rectangle \\& Rhombus} \\subset \\text{Parallelogram} \\subset \\text{Quadrilateral}'],
          ),
        ];
        const String hTex = '\\textbf{Quadrilateral Explorer: } \\text{Square } ABCD \\; (\\text{4 Axes of Symmetry})';
        return QuadThmResult(
          quadMode: 0,
          variant: 0,
          ruleRecallTitle: 'Square — The Most Symmetric Quadrilateral!',
          ruleRecallBody: 'A square combines EVERY property of a **rectangle** (four \$90^\\circ\$ corners, equal diagonals) AND a **rhombus** (four equal sides, diagonals bisecting at \$90^\\circ\$)!',
          finalAnswersLaTeX: const {
            'Sides & Angles': '4\\text{ equal sides}, \\; 4 \\times 90^\\circ = 360^\\circ',
            'Diagonals': '\\text{Equal, bisect at } 90^\\circ, \\text{ bisect } \\angle\\text{s}',
            'Lines of Symmetry': '\\mathbf{4 \\text{ axes}}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\text{Square: 4 equal sides, 4 right angles, 4 symmetry axes, equal } \\perp \\text{ diagonals.}']),
          steps: steps,
          canvasData: QuadThmCanvasData(
            totalSteps: steps.length,
            fills: const [QuadThmFilledRegion(vertices: [(x: -h, y: -h), (x: h, y: -h), (x: h, y: h), (x: -h, y: h)], stepIndex: 1)],
            points: pts,
            lines: lines,
            rightAngles: rAngles,
            headerLaTeX: hTex,
            subHeaderLaTeX: '\\text{All 4 sides equal, all 4 corners } 90^\\circ, \\text{ diagonals equal \\& } \\perp',
            card1Title: 'Symmetry Axes',
            card1LaTeX: '\\mathbf{4}',
            card2Title: 'Diagonals Meet',
            card2LaTeX: '\\mathbf{90^\\circ} \\text{ (Equal)}',
            card3Title: 'Angle Sum',
            card3LaTeX: '360^\\circ \\; \\checkmark',
            bottomSummaryLaTeX: '\\text{Square } \\subset \\text{ Rectangle \\& Rhombus } \\subset \\text{ Parallelogram}',
          ),
        );

      case 1: // RECTANGLE (Fig. 14.2)
        const double hw = 2.4, hh = 1.45;
        final List<QuadThmPoint> pts = const [
          QuadThmPoint(x: -hw, y: -hh, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
          QuadThmPoint(x: hw, y: -hh, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
          QuadThmPoint(x: hw, y: hh, label: 'C', stepIndex: 1, labelDx: 14, labelDy: -14),
          QuadThmPoint(x: -hw, y: hh, label: 'D', stepIndex: 1, labelDx: -14, labelDy: -14),
          QuadThmPoint(x: 0, y: 0, label: 'O', stepIndex: 3, labelDx: 0, labelDy: -16, isHighlight: true),
        ];
        final List<QuadThmLine> lines = const [
          QuadThmLine(x1: -hw, y1: -hh, x2: hw, y2: -hh, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1, equalTickMarks: 1, activeOnSteps: [1]),
          QuadThmLine(x1: -hw, y1: hh, x2: hw, y2: hh, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1, equalTickMarks: 1, activeOnSteps: [1]),
          QuadThmLine(x1: -hw, y1: -hh, x2: -hw, y2: hh, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2, equalTickMarks: 2, activeOnSteps: [1]),
          QuadThmLine(x1: hw, y1: -hh, x2: hw, y2: hh, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2, equalTickMarks: 2, activeOnSteps: [1]),
          // Equal diagonals (do NOT meet at 90° unless it's a square!)
          QuadThmLine(x1: -hw, y1: -hh, x2: hw, y2: hh, stepIndex: 3, role: QuadThmLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: [3]),
          QuadThmLine(x1: -hw, y1: hh, x2: hw, y2: -hh, stepIndex: 3, role: QuadThmLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: [3]),
          // 2 mid-line axes of symmetry
          QuadThmLine(x1: -hw - 0.5, y1: 0, x2: hw + 0.5, y2: 0, stepIndex: 4, role: QuadThmLayerRole.targetResult, isDashed: true, activeOnSteps: [4]),
          QuadThmLine(x1: 0, y1: -hh - 0.5, x2: 0, y2: hh + 0.5, stepIndex: 4, role: QuadThmLayerRole.targetResult, isDashed: true, activeOnSteps: [4]),
        ];
        final List<QuadThmRightAngle> rAngles = const [
          QuadThmRightAngle(vx: -hw, vy: -hh, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.36, stepIndex: 2, activeOnSteps: [2]),
          QuadThmRightAngle(vx: hw, vy: -hh, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: 0.36, stepIndex: 2, activeOnSteps: [2]),
          QuadThmRightAngle(vx: hw, vy: hh, angle1Rad: math.pi, angle2Rad: -math.pi / 2, sizeWorld: 0.36, stepIndex: 2, activeOnSteps: [2]),
          QuadThmRightAngle(vx: -hw, vy: hh, angle1Rad: 0, angle2Rad: -math.pi / 2, sizeWorld: 0.36, stepIndex: 2, activeOnSteps: [2]),
        ];
        final List<QuadThmStep> steps = const [
          QuadThmStep(
            stepNumber: 1,
            ruleUsed: 'Opposite Sides Equal & Parallel',
            title: 'Step 1: Sides — Opposite Sides Are Equal and Parallel!',
            description:
            '• **Length pair:** **\$|AB| = |DC|\$** and **\$\\overline{AB} \\parallel \\overline{DC}\$** (`>`, `|`).\n'
                '• **Breadth pair:** **\$|AD| = |BC|\$** and **\$\\overline{AD} \\parallel \\overline{BC}\$** (`>>`, `||`).',
            mathLinesLaTeX: ['|AB| = |DC|, \\quad |AD| = |BC|, \\quad \\overline{AB}\\parallel\\overline{DC}, \\; \\overline{AD}\\parallel\\overline{BC}'],
            isRuleRecall: true,
          ),
          QuadThmStep(
            stepNumber: 2,
            ruleUsed: 'Four Right Angles',
            title: 'Step 2: Angles — All 4 Interior Angles Equal Exact \$90^\\circ\$!',
            description: '• Every corner is a crisp **\$90^\\circ\$** right angle, totaling **\$4 \\times 90^\\circ = 360^\\circ\$** ✓!',
            mathLinesLaTeX: ['\\hat{A} = \\hat{B} = \\hat{C} = \\hat{D} = 90^\\circ \\implies \\text{Sum} = 360^\\circ \\; \\checkmark'],
          ),
          QuadThmStep(
            stepNumber: 3,
            ruleUsed: 'Diagonals Equal & Bisect Each Other',
            title: 'Step 3: Diagonals — Equal in Length & Bisect Each Other (Forming 2 Acute + 2 Obtuse ∠s)!',
            description:
            '• **Equal:** **\$|AC| = |BD|\$** and they bisect at **\$O\$** (**\$|OA| = |OB| = |OC| = |OD|\$**).\n'
                '• **Key Exam Trap:** Unless it is a square, a rectangle\'s diagonals do **NOT** meet at **\$90^\\circ\$** — they form **two acute** and **two obtuse** angles at **\$O\$**, and do **NOT** bisect the corner angles!',
            mathLinesLaTeX: ['|AC| = |BD|, \\qquad |OA|=|OB|=|OC|=|OD|, \\qquad \\angle AOB \\neq 90^\\circ'],
          ),
          QuadThmStep(
            stepNumber: 4,
            ruleUsed: '2 Symmetry Axes & Hierarchy',
            title: 'Step 4: Only 2 Lines of Symmetry (Horizontal & Vertical Mid-Lines)!',
            description:
            '• A rectangle has **2 lines of symmetry** (the diagonals are NOT fold-symmetry lines!).\n'
                '• **Hierarchy:** Every rectangle is a special **parallelogram** with \$90^\\circ\$ corners!',
            mathLinesLaTeX: ['\\text{Rectangle} \\subset \\text{Parallelogram} \\subset \\text{Quadrilateral}'],
          ),
        ];
        const String hTex = '\\textbf{Quadrilateral Explorer: } \\text{Rectangle } ABCD \\; (\\text{2 Axes of Symmetry})';
        return QuadThmResult(
          quadMode: 0,
          variant: 1,
          ruleRecallTitle: 'Rectangle — A Special Parallelogram With Four 90° Corners',
          ruleRecallBody: 'Remember: a rectangle has **equal diagonals** that bisect each other, but only **2 lines of symmetry** (its diagonals do NOT fold symmetrically unless it is a square)!',
          finalAnswersLaTeX: const {
            'Sides': '\\text{Opposite sides equal \\& parallel}',
            'Angles': '4 \\times 90^\\circ = 360^\\circ',
            'Diagonals': '\\text{Equal \\& bisect each other (not } 90^\\circ\\text{)}',
            'Symmetry Axes': '\\mathbf{2 \\text{ axes}}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\text{Rectangle: opposite sides equal/parallel, 4 right angles, equal diagonals, 2 symmetry axes.}']),
          steps: steps,
          canvasData: QuadThmCanvasData(
            totalSteps: steps.length,
            fills: const [QuadThmFilledRegion(vertices: [(x: -hw, y: -hh), (x: hw, y: -hh), (x: hw, y: hh), (x: -hw, y: hh)], stepIndex: 1)],
            points: pts,
            lines: lines,
            rightAngles: rAngles,
            headerLaTeX: hTex,
            subHeaderLaTeX: '\\text{Opposite sides equal \\& parallel, 4 right angles, equal diagonals}',
            card1Title: 'Symmetry Axes',
            card1LaTeX: '\\mathbf{2}',
            card2Title: 'Diagonals',
            card2LaTeX: '\\text{Equal (Bisect)}',
            card3Title: 'Angle Sum',
            card3LaTeX: '360^\\circ \\; \\checkmark',
            bottomSummaryLaTeX: '\\text{Rectangle: 4 Right Angles, Equal Diagonals, 2 Symmetry Axes}',
          ),
        );

      case 2: // PARALLELOGRAM (Fig. 14.3)
        const double ax = -2.4, ay = -1.3;
        const double bx = 1.6, by = -1.3;
        const double cx = 2.6, cy = 1.3;
        const double dx = -1.4, dy = 1.3;
        final double slantAng = math.atan2(dy - ay, dx - ax);
        final List<QuadThmPoint> pts = const [
          QuadThmPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
          QuadThmPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
          QuadThmPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 14, labelDy: -14),
          QuadThmPoint(x: dx, y: dy, label: 'D', stepIndex: 1, labelDx: -14, labelDy: -14),
          QuadThmPoint(x: 0.1, y: 0.0, label: 'O', stepIndex: 3, labelDx: 0, labelDy: -16, isHighlight: true),
        ];
        final List<QuadThmLine> lines = const [
          QuadThmLine(x1: ax, y1: ay, x2: bx, y2: by, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2, equalTickMarks: 2, activeOnSteps: [1]),
          QuadThmLine(x1: dx, y1: dy, x2: cx, y2: cy, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2, equalTickMarks: 2, activeOnSteps: [1]),
          QuadThmLine(x1: ax, y1: ay, x2: dx, y2: dy, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1, equalTickMarks: 1, activeOnSteps: [1]),
          QuadThmLine(x1: bx, y1: by, x2: cx, y2: cy, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1, equalTickMarks: 1, activeOnSteps: [1]),
          QuadThmLine(x1: ax, y1: ay, x2: cx, y2: cy, stepIndex: 3, role: QuadThmLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: [3]),
          QuadThmLine(x1: bx, y1: by, x2: dx, y2: dy, stepIndex: 3, role: QuadThmLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: [3]),
        ];
        final List<QuadThmArc> arcs = [
          QuadThmArc(cx: ax, cy: ay, radius: 0.65, startAngleRad: 0, sweepAngleRad: slantAng, stepIndex: 2, role: QuadThmLayerRole.highlightShape, label: 'α', activeOnSteps: const [2]),
          QuadThmArc(cx: cx, cy: cy, radius: 0.65, startAngleRad: math.pi, sweepAngleRad: slantAng, stepIndex: 2, role: QuadThmLayerRole.highlightShape, label: 'α', activeOnSteps: const [2]),
          QuadThmArc(cx: bx, cy: by, radius: 0.65, startAngleRad: slantAng, sweepAngleRad: math.pi - slantAng, stepIndex: 2, role: QuadThmLayerRole.targetResult, isDoubleArc: true, label: 'β', activeOnSteps: const [2]),
          QuadThmArc(cx: dx, cy: dy, radius: 0.65, startAngleRad: math.pi + slantAng, sweepAngleRad: math.pi - slantAng, stepIndex: 2, role: QuadThmLayerRole.targetResult, isDoubleArc: true, label: 'β', activeOnSteps: const [2]),
        ];
        final List<QuadThmStep> steps = const [
          QuadThmStep(
            stepNumber: 1,
            ruleUsed: 'Opposite Sides Equal & Parallel',
            title: 'Step 1: Sides — Two Pairs of Opposite Parallel & Equal Sides!',
            description:
            '• **\$|AB| = |DC|\$** with **\$\\overline{AB} \\parallel \\overline{DC}\$** (`>>`), and **\$|AD| = |BC|\$** with **\$\\overline{AD} \\parallel \\overline{BC}\$** (`>`).',
            mathLinesLaTeX: ['|AB| = |DC|, \\quad |AD| = |BC|, \\quad \\overline{AB}\\parallel\\overline{DC}, \\; \\overline{AD}\\parallel\\overline{BC}'],
            isRuleRecall: true,
          ),
          QuadThmStep(
            stepNumber: 2,
            ruleUsed: 'Opposite Angles Equal & Adjacent Angles = 180°',
            title: 'Step 2: Angles — Opposite Angles Match (\$\\hat{A} = \\hat{C}\$, \$\\hat{B} = \\hat{D}\$) & Adjacent Angles Sum to \$180^\\circ\$!',
            description:
            '• Opposite angles are equal (**\$\\alpha = \\alpha\$**, **\$\\beta = \\beta\$**), and any two adjacent angles are co-interior (**\$\\alpha + \\beta = 180^\\circ\$**), so all 4 sum to **\$2(\\alpha + \\beta) = 360^\\circ\$** ✓!',
            mathLinesLaTeX: ['\\hat{A} = \\hat{C} = \\alpha, \\quad \\hat{B} = \\hat{D} = \\beta, \\quad \\alpha + \\beta = 180^\\circ'],
          ),
          QuadThmStep(
            stepNumber: 3,
            ruleUsed: 'Diagonals Bisect Each Other (Unequal Lengths!)',
            title: 'Step 3: Diagonals — Bisect Each Other at \$O\$, But Are NOT Equal in Length!',
            description:
            '• **\$|OA| = |OC|\$** and **\$|OB| = |OD|\$**, though **\$|AC| \\neq |BD|\$** in general!\n'
                '• **Zero Lines of Symmetry:** A general slanted parallelogram has **0 lines of fold symmetry** (only rotational symmetry of order 2)!',
            mathLinesLaTeX: ['|OA| = |OC|, \\quad |OB| = |OD|, \\quad |AC| \\neq |BD|, \\quad \\text{Symmetry Axes} = \\mathbf{0}'],
          ),
        ];
        const String hTex = '\\textbf{Quadrilateral Explorer: } \\text{Parallelogram } ABCD';
        return QuadThmResult(
          quadMode: 0,
          variant: 2,
          ruleRecallTitle: 'Parallelogram — The Parent of Squares, Rectangles & Rhombuses!',
          ruleRecallBody: 'Every **square**, **rectangle**, and **rhombus** is a special type of parallelogram — they ALL inherit opposite sides equal, opposite angles equal, and diagonals bisecting each other!',
          finalAnswersLaTeX: const {
            'Sides': '\\text{Opposite sides parallel \\& equal}',
            'Angles': '\\text{Opposite } \\angle\\text{s equal; adjacent sum } = 180^\\circ',
            'Diagonals': '\\text{Bisect each other (unequal lengths)}',
            'Symmetry Axes': '\\mathbf{0 \\text{ fold axes}}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\text{Parallelogram: 2 parallel pairs, opposite } \\angle\\text{s equal, diagonals bisect each other.}']),
          steps: steps,
          canvasData: QuadThmCanvasData(
            totalSteps: steps.length,
            fills: const [QuadThmFilledRegion(vertices: [(x: ax, y: ay), (x: bx, y: by), (x: cx, y: cy), (x: dx, y: dy)], stepIndex: 1)],
            points: pts,
            lines: lines,
            arcs: arcs,
            headerLaTeX: hTex,
            subHeaderLaTeX: '\\text{Opposite sides parallel \\& equal; opposite angles equal; diagonals bisect}',
            card1Title: 'Symmetry Axes',
            card1LaTeX: '\\mathbf{0}',
            card2Title: 'Diagonals',
            card2LaTeX: '\\text{Bisect (Unequal)}',
            card3Title: 'Adjacent Sum',
            card3LaTeX: '180^\\circ',
            bottomSummaryLaTeX: '\\text{Squares, Rectangles \\& Rhombuses are special Parallelograms!}',
          ),
        );

      case 3: // RHOMBUS (Fig. 14.4)
        const double rx = 1.9, ry = 2.45;
        final double angTop = math.atan2(-ry, -rx);
        final double angTop2 = math.atan2(-ry, rx);
        final double angRight = math.atan2(ry, -rx);
        final List<QuadThmPoint> pts = const [
          QuadThmPoint(x: 0, y: ry, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
          QuadThmPoint(x: rx, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 4),
          QuadThmPoint(x: 0, y: -ry, label: 'C', stepIndex: 1, labelDx: 0, labelDy: 16),
          QuadThmPoint(x: -rx, y: 0, label: 'D', stepIndex: 1, labelDx: -14, labelDy: 4),
          QuadThmPoint(x: 0, y: 0, label: 'O', stepIndex: 3, labelDx: 12, labelDy: 14, isHighlight: true),
        ];
        final List<QuadThmLine> lines = const [
          QuadThmLine(x1: 0, y1: ry, x2: rx, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1, equalTickMarks: 1, activeOnSteps: [1]),
          QuadThmLine(x1: rx, y1: 0, x2: 0, y2: -ry, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2, equalTickMarks: 1, activeOnSteps: [1]),
          QuadThmLine(x1: 0, y1: -ry, x2: -rx, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1, equalTickMarks: 1, activeOnSteps: [1]),
          QuadThmLine(x1: -rx, y1: 0, x2: 0, y2: ry, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2, equalTickMarks: 1, activeOnSteps: [1]),
          // Diagonals (also the 2 axes of symmetry, meeting at 90°!)
          QuadThmLine(x1: -rx, y1: 0, x2: rx, y2: 0, stepIndex: 3, role: QuadThmLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: [3]),
          QuadThmLine(x1: 0, y1: -ry, x2: 0, y2: ry, stepIndex: 3, role: QuadThmLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: [3]),
        ];
        final List<QuadThmArc> arcs = [
          QuadThmArc(cx: 0, cy: ry, radius: 0.62, startAngleRad: angTop, sweepAngleRad: angTop2 - angTop, stepIndex: 2, role: QuadThmLayerRole.highlightShape, label: 'α', activeOnSteps: const [2]),
          QuadThmArc(cx: rx, cy: 0, radius: 0.62, startAngleRad: angRight, sweepAngleRad: 2 * (math.pi - angRight), stepIndex: 2, role: QuadThmLayerRole.targetResult, isDoubleArc: true, label: 'β', activeOnSteps: const [2]),
        ];
        final List<QuadThmRightAngle> rAngles = const [
          QuadThmRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.36, stepIndex: 3, activeOnSteps: [3]),
        ];
        final List<QuadThmStep> steps = const [
          QuadThmStep(
            stepNumber: 1,
            ruleUsed: 'All 4 Sides Equal & Opposite Parallel',
            title: 'Step 1: Sides — All 4 Sides Are Equal & Opposite Sides Are Parallel!',
            description:
            '• Think of a **rhombus** as a "slanted square": all 4 sides have identical length (**\$|AB|=|BC|=|CD|=|DA|\$**), and both opposite pairs are parallel!',
            mathLinesLaTeX: ['|AB| = |BC| = |CD| = |DA|, \\qquad \\overline{AB}\\parallel\\overline{DC}, \\; \\overline{AD}\\parallel\\overline{BC}'],
            isRuleRecall: true,
          ),
          QuadThmStep(
            stepNumber: 2,
            ruleUsed: 'Opposite Angles Equal',
            title: 'Step 2: Angles — Opposite Angles Are Equal (\$\\hat{A} = \\hat{C}\$, \$\\hat{B} = \\hat{D}\$) & Sum to \$360^\\circ\$!',
            description: '• Adjacent angles add up to **\$180^\\circ\$**, and all 4 interior angles sum to **\$360^\\circ\$** ✓!',
            mathLinesLaTeX: ['\\hat{A} = \\hat{C}, \\quad \\hat{B} = \\hat{D}, \\quad \\hat{A} + \\hat{B} = 180^\\circ'],
          ),
          QuadThmStep(
            stepNumber: 3,
            ruleUsed: 'Diagonals Bisect at 90° & Bisect Corner Angles!',
            title: 'Step 3: Diagonals — Bisect Each Other at \$90^\\circ\$, Bisect Vertex Angles, & Form 2 Symmetry Axes!',
            description:
            '• Diagonals meet at **exact \$90^\\circ\$** (**\$\\overline{AC} \\perp \\overline{BD}\$**), bisect each other (**\$|OA|=|OC|\$**, **\$|OB|=|OD|\$**), and **bisect all 4 interior corner angles** — though **\$|AC| \\neq |BD|\$**!\n'
                '• Both diagonals are **lines of symmetry** (**2 axes of symmetry**)!',
            mathLinesLaTeX: ['\\overline{AC} \\perp \\overline{BD}, \\quad |AC| \\neq |BD|, \\quad \\text{Symmetry Axes} = \\mathbf{2}'],
          ),
        ];
        const String hTex = '\\textbf{Quadrilateral Explorer: } \\text{Rhombus } ABCD \\; (\\text{2 Symmetry Axes})';
        return QuadThmResult(
          quadMode: 0,
          variant: 3,
          ruleRecallTitle: 'Rhombus — An Equilateral Parallelogram!',
          ruleRecallBody: 'Every rhombus has **4 equal sides**, **2 lines of symmetry**, and **unequal diagonals** that bisect each other at **\$90^\\circ\$** and bisect every corner angle!',
          finalAnswersLaTeX: const {
            'Sides': '4 \\text{ equal sides; opposite parallel}',
            'Diagonals': '\\text{Unequal, bisect at } \\mathbf{90^\\circ}, \\text{ bisect } \\angle\\text{s}',
            'Symmetry Axes': '\\mathbf{2 \\text{ axes (the diagonals)}}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\text{Rhombus: 4 equal sides, diagonals bisect at } 90^\\circ \\text{ and bisect vertex angles.}']),
          steps: steps,
          canvasData: QuadThmCanvasData(
            totalSteps: steps.length,
            fills: const [QuadThmFilledRegion(vertices: [(x: 0, y: ry), (x: rx, y: 0), (x: 0, y: -ry), (x: -rx, y: 0)], stepIndex: 1)],
            points: pts,
            lines: lines,
            arcs: arcs,
            rightAngles: rAngles,
            headerLaTeX: hTex,
            subHeaderLaTeX: '\\text{All 4 sides equal; diagonals bisect at } 90^\\circ \\text{ \\& bisect corners}',
            card1Title: 'Symmetry Axes',
            card1LaTeX: '\\mathbf{2}',
            card2Title: 'Diagonals Meet',
            card2LaTeX: '\\mathbf{90^\\circ}',
            card3Title: 'Sides Equal',
            card3LaTeX: '\\text{All } 4',
            bottomSummaryLaTeX: '\\text{Rhombus: 4 Equal Sides, Diagonals } \\perp \\text{ \\& Bisect Angles}',
          ),
        );

      case 4: // KITE (Fig. 14.5)
        const double kx = 1.9, kyTop = 1.6, kyBot = -2.6;
        final List<QuadThmPoint> pts = const [
          QuadThmPoint(x: 0, y: kyTop, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
          QuadThmPoint(x: kx, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 4),
          QuadThmPoint(x: 0, y: kyBot, label: 'C', stepIndex: 1, labelDx: 0, labelDy: 16),
          QuadThmPoint(x: -kx, y: 0, label: 'D', stepIndex: 1, labelDx: -14, labelDy: 4),
          QuadThmPoint(x: 0, y: 0, label: 'O', stepIndex: 3, labelDx: 12, labelDy: 14, isHighlight: true),
        ];
        final List<QuadThmLine> lines = const [
          QuadThmLine(x1: 0, y1: kyTop, x2: kx, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, equalTickMarks: 2, activeOnSteps: [1]),
          QuadThmLine(x1: 0, y1: kyTop, x2: -kx, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, equalTickMarks: 2, activeOnSteps: [1]),
          QuadThmLine(x1: 0, y1: kyBot, x2: kx, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, equalTickMarks: 1, activeOnSteps: [1]),
          QuadThmLine(x1: 0, y1: kyBot, x2: -kx, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, equalTickMarks: 1, activeOnSteps: [1]),
          // Main symmetry axis AC (bisects BD at 90° and bisects ∠A & ∠C)
          QuadThmLine(x1: 0, y1: kyBot - 0.35, x2: 0, y2: kyTop + 0.35, stepIndex: 3, role: QuadThmLayerRole.targetResult, isDashed: true, midLabel: 'Main Axis', activeOnSteps: [3]),
          QuadThmLine(x1: -kx, y1: 0, x2: kx, y2: 0, stepIndex: 3, role: QuadThmLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: [3]),
        ];
        final double angBA = math.atan2(kyTop, -kx);
        final double angBC = math.atan2(kyBot, -kx);
        double swB = angBC - angBA;
        if (swB < 0) swB += 2 * math.pi;
        final List<QuadThmArc> arcs = [
          QuadThmArc(cx: kx, cy: 0, radius: 0.62, startAngleRad: angBA, sweepAngleRad: swB, stepIndex: 2, role: QuadThmLayerRole.highlightShape, isDoubleArc: true, label: '∠B', activeOnSteps: const [2]),
        ];
        final List<QuadThmRightAngle> rAngles = const [
          QuadThmRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.36, stepIndex: 3, activeOnSteps: [3]),
        ];
        final List<QuadThmStep> steps = const [
          QuadThmStep(
            stepNumber: 1,
            ruleUsed: 'Two Pairs of Adjacent Equal Sides',
            title: 'Step 1: Sides — Two Pairs of ADJACENT (Touching) Sides Are Equal!',
            description:
            '• Unlike a parallelogram (opposite sides equal), a **kite** has **two pairs of adjacent equal sides**: **\$|AB| = |AD|\$** (`||`) and **\$|CB| = |CD|\$** (`|`).',
            mathLinesLaTeX: ['|AB| = |AD|, \\qquad |CB| = |CD| \\quad (\\text{Adjacent pairs})'],
            isRuleRecall: true,
          ),
          QuadThmStep(
            stepNumber: 2,
            ruleUsed: 'Only ONE Pair of Opposite Angles Equal',
            title: 'Step 2: Angles — Only ONE Opposite Pair Matches (\$\\hat{B} = \\hat{D}\$, While \$\\hat{A} \\neq \\hat{C}\$)!',
            description:
            '• The two side corners between the unequal sides are equal (**\$\\hat{B} = \\hat{D}\$**), and all 4 corners sum to **\$360^\\circ\$** ✓!',
            mathLinesLaTeX: ['\\hat{B} = \\hat{D}, \\qquad \\hat{A} \\neq \\hat{C}, \\qquad \\hat{A}+\\hat{B}+\\hat{C}+\\hat{D} = 360^\\circ'],
          ),
          QuadThmStep(
            stepNumber: 3,
            ruleUsed: '1 Main Axis of Symmetry & 90° Diagonals',
            title: 'Step 3: Diagonals — Meet at \$90^\\circ\$; ONLY the Main Axis Bisects the Other Diagonal & Angles!',
            description:
            '• Diagonals intersect at **exact \$90^\\circ\$** (**\$\\overline{AC} \\perp \\overline{BD}\$**), and **\$|AC| \\neq |BD|\$**.\n'
                '• The main symmetry axis **\$\\overline{AC}\$** bisects minor diagonal **\$\\overline{BD}\$** (**\$|OB| = |OD|\$**) AND bisects **\$\\hat{A}\$** and **\$\\hat{C}\$** (**1 line of symmetry**)!',
            mathLinesLaTeX: ['\\overline{AC} \\perp \\overline{BD}, \\quad |OB| = |OD|, \\quad \\text{Symmetry Axes} = \\mathbf{1}'],
          ),
        ];
        const String hTex = '\\textbf{Quadrilateral Explorer: } \\text{Kite } ABCD \\; (\\text{1 Symmetry Axis})';
        return QuadThmResult(
          quadMode: 0,
          variant: 4,
          ruleRecallTitle: 'Kite — Adjacent Equal Pairs & One Main Symmetry Axis!',
          ruleRecallBody: 'In a kite, diagonals always meet at **\$90^\\circ\$**, and the **main axis** splits the minor diagonal AND both end-angles cleanly in half!',
          finalAnswersLaTeX: const {
            'Sides': '2 \\text{ pairs of adjacent equal sides}',
            'Angles': '\\text{Only } 1 \\text{ pair opposite equal } (\\hat{B}=\\hat{D})',
            'Diagonals': '\\text{Meet at } \\mathbf{90^\\circ}; \\text{ main axis bisects minor}',
            'Symmetry Axes': '\\mathbf{1 \\text{ axis}}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\text{Kite: 2 adjacent equal pairs, diagonals } \\perp, \\text{ 1 pair opposite } \\angle\\text{s equal, 1 symmetry axis.}']),
          steps: steps,
          canvasData: QuadThmCanvasData(
            totalSteps: steps.length,
            fills: const [QuadThmFilledRegion(vertices: [(x: 0, y: kyTop), (x: kx, y: 0), (x: 0, y: kyBot), (x: -kx, y: 0)], stepIndex: 1)],
            points: pts,
            lines: lines,
            arcs: arcs,
            rightAngles: rAngles,
            headerLaTeX: hTex,
            subHeaderLaTeX: '\\text{2 adjacent equal pairs; diagonals } \\perp; \\text{ 1 symmetry axis}',
            card1Title: 'Symmetry Axes',
            card1LaTeX: '\\mathbf{1}',
            card2Title: 'Diagonals Meet',
            card2LaTeX: '\\mathbf{90^\\circ}',
            card3Title: 'Equal ∠ Pair',
            card3LaTeX: '\\hat{B} = \\hat{D}',
            bottomSummaryLaTeX: '\\text{Kite: } |AB|=|AD|, \\; |CB|=|CD|, \\; \\overline{AC} \\perp \\overline{BD}',
          ),
        );

      default: // TRAPEZIUM (Fig. 14.6)
        const double ax = -2.4, ay = -1.3;
        const double bx = 2.6, by = -1.3;
        const double cx = 1.0, cy = 1.3;
        const double dx = -2.4, dy = 1.3;
        final List<QuadThmPoint> pts = const [
          QuadThmPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
          QuadThmPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
          QuadThmPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 12, labelDy: -14),
          QuadThmPoint(x: dx, y: dy, label: 'D', stepIndex: 1, labelDx: -14, labelDy: -14),
        ];
        final List<QuadThmLine> lines = const [
          QuadThmLine(x1: ax, y1: ay, x2: bx, y2: by, stepIndex: 1, role: QuadThmLayerRole.targetResult, parallelChevrons: 1, activeOnSteps: [1, 2]),
          QuadThmLine(x1: dx, y1: dy, x2: cx, y2: cy, stepIndex: 1, role: QuadThmLayerRole.targetResult, parallelChevrons: 1, activeOnSteps: [1, 2]),
          QuadThmLine(x1: ax, y1: ay, x2: dx, y2: dy, stepIndex: 1, role: QuadThmLayerRole.baseShape),
          QuadThmLine(x1: bx, y1: by, x2: cx, y2: cy, stepIndex: 1, role: QuadThmLayerRole.baseShape),
          QuadThmLine(x1: ax, y1: ay, x2: cx, y2: cy, stepIndex: 3, role: QuadThmLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: [3]),
          QuadThmLine(x1: bx, y1: by, x2: dx, y2: dy, stepIndex: 3, role: QuadThmLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: [3]),
        ];
        final List<QuadThmStep> steps = const [
          QuadThmStep(
            stepNumber: 1,
            ruleUsed: 'ONLY ONE Pair of Parallel Sides',
            title: 'Step 1: Sides — Exactly ONE Pair of Opposite Sides Is Parallel (\$\\overline{DC} \\parallel \\overline{AB}\$)!',
            description:
            '• The defining property of ANY trapezium is having **only ONE pair of parallel opposite sides** (**\$\\overline{DC} \\parallel \\overline{AB}\$**, marked with **`>`**).\n'
                '• In a **general trapezium**, all 4 sides have unequal lengths and all 4 angles can differ.',
            mathLinesLaTeX: ['\\overline{DC} \\parallel \\overline{AB} \\quad (\\text{ONLY 1 parallel pair})'],
            isRuleRecall: true,
          ),
          QuadThmStep(
            stepNumber: 2,
            ruleUsed: 'Co-Interior Angle Pairs (= 180°)',
            title: 'Step 2: Angles — Angles Along Each Slant Side Are Co-Interior (\$\\hat{A}+\\hat{D}=180^\\circ\$, \$\\hat{B}+\\hat{C}=180^\\circ\$)!',
            description:
            '• Because **\$\\overline{DC} \\parallel \\overline{AB}\$**, C-shape co-interior angles along BOTH legs sum to **\$180^\\circ\$**, giving total sum **\$180^\\circ + 180^\\circ = 360^\\circ\$** ✓!',
            mathLinesLaTeX: ['\\hat{A} + \\hat{D} = 180^\\circ, \\qquad \\hat{B} + \\hat{C} = 180^\\circ, \\qquad \\text{Total} = 360^\\circ \\; \\checkmark'],
          ),
          QuadThmStep(
            stepNumber: 3,
            ruleUsed: 'General vs. Special Trapeziums (Zero Confusion!)',
            title: 'Step 3: Diagonals & Special Cases (Isosceles & Right-Angled Trapeziums)!',
            description:
            '• In a **general trapezium**, the diagonals are **unequal** and do NOT bisect each other (0 symmetry axes).\n'
                '• **Special Cases to Know:** A **Right-Angled Trapezium** has two \$90^\\circ\$ corners (as shown at **\$A\$** and **\$D\$**!), while an **Isosceles Trapezium** has two equal slant legs, equal base angles, equal diagonals, and **1 vertical line of symmetry**!',
            mathLinesLaTeX: ['\\text{Area} = \\frac{1}{2}(a + b)h'],
          ),
        ];
        const String hTex = '\\textbf{Quadrilateral Explorer: } \\text{Trapezium } ABCD';
        return QuadThmResult(
          quadMode: 0,
          variant: 5,
          ruleRecallTitle: 'Trapezium — One Pair of Parallel Opposite Sides!',
          ruleRecallBody: 'A **general trapezium** has 1 parallel pair, unequal sides, and unequal diagonals — while special cases include **right-angled** and **isosceles** trapeziums!',
          finalAnswersLaTeX: const {
            'Parallel Pairs': '\\mathbf{1 \\text{ pair}} \\; (\\overline{DC} \\parallel \\overline{AB})',
            'Co-Interior Pairs': '\\hat{A}+\\hat{D}=180^\\circ, \\; \\hat{B}+\\hat{C}=180^\\circ',
            'Diagonals (General)': '\\text{Unequal; do not bisect each other}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\text{Trapezium: 1 pair of parallel sides, co-interior pairs sum to } 180^\\circ.']),
          steps: steps,
          canvasData: QuadThmCanvasData(
            totalSteps: steps.length,
            fills: const [QuadThmFilledRegion(vertices: [(x: ax, y: ay), (x: bx, y: by), (x: cx, y: cy), (x: dx, y: dy)], stepIndex: 1)],
            points: pts,
            lines: lines,
            rightAngles: const [
              QuadThmRightAngle(vx: ax, vy: ay, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.36, stepIndex: 3),
              QuadThmRightAngle(vx: dx, vy: dy, angle1Rad: 0, angle2Rad: -math.pi / 2, sizeWorld: 0.36, stepIndex: 3),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '\\overline{DC} \\parallel \\overline{AB} \\implies \\hat{A}+\\hat{D}=180^\\circ, \\; \\hat{B}+\\hat{C}=180^\\circ',
            card1Title: 'Parallel Pairs',
            card1LaTeX: '\\mathbf{1}',
            card2Title: 'Co-Interior',
            card2LaTeX: '180^\\circ',
            card3Title: 'Total Sum',
            card3LaTeX: '360^\\circ \\; \\checkmark',
            bottomSummaryLaTeX: '\\text{Trapezium: Exactly ONE pair of opposite parallel sides } (\\overline{DC} \\parallel \\overline{AB})',
          ),
        );
    }
  }

  // ===========================================================================
  // MODE 1: PARALLELOGRAM ANGLES & EXTENDED-BASE DIAGONAL (Ex. 2 & Ex. 14.1 #16)
  // ===========================================================================
  static QuadThmResult _solveParallelogramAngles({
    required int variant,
    required String p1Raw,
    required String p2Raw,
  }) {
    final List<QuadThmStep> steps = [];

    if (variant == 0) {
      // Example 2 (Fig. 14.12): One corner known (e.g. 120°) -> Find x, p, q!
      final double known = _parsePos(p1Raw, 'Known Corner Angle (°)');
      if (known >= 180.0 - 1e-6) {
        throw const FormatException(
          'An interior angle of a parallelogram must be strictly between 0° and 180°.',
        );
      }
      final double oppX = known;
      final double adjPQ = 180.0 - known;

      steps.add(QuadThmStep(
        stepNumber: 1,
        ruleUsed: 'Opposite Angles of a Parallelogram Are Equal',
        title: 'Step 1: Match Both Pairs of Opposite Angles → \$x = ${fmt(oppX)}^\\circ\$ and \$p = q\$!',
        description:
        '• In parallelogram **\$ABCD\$**, opposite interior angles are **ALWAYS equal**!\n'
            '• Therefore **\$x = ${fmt(oppX)}^\\circ\$** (opposite **\$${fmt(known)}^\\circ\$**) and **\$p = q\$** (opposite each other)!',
        mathLinesLaTeX: [
          'x = \\mathbf{${fmt(oppX)}^\\circ} \\quad (\\text{Opposite angles of a } \\parallel\\text{gm})',
          'p = q \\quad (\\text{Opposite angles of a } \\parallel\\text{gm})',
        ],
        isRuleRecall: true,
      ));
      steps.add(QuadThmStep(
        stepNumber: 2,
        ruleUsed: 'Sum of Angles of a Quadrilateral = 360°',
        title: 'Step 2: Sum All 4 Angles to \$360^\\circ\$ & Substitute \$x = ${fmt(oppX)}^\\circ\$ and \$q = p\$!',
        description:
        '• Every quadrilateral has interior angle sum **\$360^\\circ\$**:\n'
            '• **\$x + p + q + ${fmt(known)}^\\circ = 360^\\circ \\implies ${fmt(oppX)}^\\circ + p + p + ${fmt(known)}^\\circ = 360^\\circ\$**!',
        mathLinesLaTeX: [
          '${fmt(oppX)}^\\circ + 2p + ${fmt(known)}^\\circ = 360^\\circ',
          '2p + ${fmt(2 * known)}^\\circ = 360^\\circ',
        ],
      ));
      steps.add(QuadThmStep(
        stepNumber: 3,
        ruleUsed: 'Subtract, Divide by 2 & Cross-Check With Co-Interior 180°!',
        title: 'Step 3: Solve \$p = q = \\frac{360^\\circ - ${fmt(2 * known)}^\\circ}{2} = ${fmt(adjPQ)}^\\circ\$ & Cross-Check!',
        description:
        '• Subtract **\$${fmt(2 * known)}^\\circ\$**: **\$2p = ${fmt(360 - 2 * known)}^\\circ \\implies p = q = \\frac{${fmt(360 - 2 * known)}^\\circ}{2} = \\mathbf{${fmt(adjPQ)}^\\circ}\$**!\n'
            '• **Fast Co-Interior Cross-Check:** Adjacent angles between parallel sides sum to **\$180^\\circ\$** → **\$p = 180^\\circ - ${fmt(known)}^\\circ = \\mathbf{${fmt(adjPQ)}^\\circ}\$** ✓!',
        mathLinesLaTeX: [
          'p = q = \\frac{${fmt(360 - 2 * known)}^\\circ}{2} = \\mathbf{${fmt(adjPQ)}^\\circ}',
          '\\text{Check: } ${fmt(oppX)}^\\circ + ${fmt(adjPQ)}^\\circ + ${fmt(known)}^\\circ + ${fmt(adjPQ)}^\\circ = \\mathbf{360^\\circ} \\; \\checkmark',
        ],
      ));

      final double drawAcute = math.min(known, adjPQ).clamp(35.0, 82.0);
      final double dx = 2.6 * math.cos(_degToRad(drawAcute));
      final double dy = 2.6 * math.sin(_degToRad(drawAcute));
      const double base = 4.2;
      final double slantRad = math.atan2(dy, dx);

      final String hTex = '\\textbf{Parallelogram Angles: } \\text{Given } ${fmt(known)}^\\circ \\implies x=${fmt(oppX)}^\\circ, \\; p=q=${fmt(adjPQ)}^\\circ';
      return QuadThmResult(
        quadMode: 1,
        variant: 0,
        ruleRecallTitle: 'Parallelogram Angle Rules (Opposite Equal + Co-Interior 180°)',
        ruleRecallBody: 'Knowing just **ONE** angle of a parallelogram immediately unlocks all 3 other angles!',
        finalAnswersLaTeX: {
          'Opposite Angle x': '\\mathbf{${fmt(oppX)}^\\circ}',
          'Adjacent Angles p = q': '\\mathbf{${fmt(adjPQ)}^\\circ} \\text{ each}',
          '360° Check': '${fmt(oppX)}^\\circ + ${fmt(adjPQ)}^\\circ + ${fmt(known)}^\\circ + ${fmt(adjPQ)}^\\circ = 360^\\circ \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; x = \\mathbf{${fmt(oppX)}^\\circ}, \\quad p = q = \\mathbf{${fmt(adjPQ)}^\\circ}']),
        steps: steps,
        canvasData: QuadThmCanvasData(
          totalSteps: steps.length,
          fills: [QuadThmFilledRegion(vertices: [(x: 0, y: 0), (x: base, y: 0), (x: base + dx, y: dy), (x: dx, y: dy)], stepIndex: 1)],
          points: [
            const QuadThmPoint(x: 0, y: 0, label: 'D', stepIndex: 1, labelDx: -14, labelDy: 14),
            const QuadThmPoint(x: base, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            QuadThmPoint(x: base + dx, y: dy, label: 'B', stepIndex: 1, labelDx: 14, labelDy: -14),
            QuadThmPoint(x: dx, y: dy, label: 'A', stepIndex: 1, labelDx: -14, labelDy: -14),
          ],
          lines: [
            const QuadThmLine(x1: 0, y1: 0, x2: base, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1),
            QuadThmLine(x1: dx, y1: dy, x2: base + dx, y2: dy, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1),
            QuadThmLine(x1: 0, y1: 0, x2: dx, y2: dy, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2),
            QuadThmLine(x1: base, y1: 0, x2: base + dx, y2: dy, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2),
          ],
          arcs: [
            QuadThmArc(cx: base, cy: 0, radius: 0.72, startAngleRad: slantRad, sweepAngleRad: math.pi - slantRad, stepIndex: 1, role: QuadThmLayerRole.highlightShape, label: '${fmt(known)}°'),
            QuadThmArc(cx: dx, cy: dy, radius: 0.72, startAngleRad: math.pi + slantRad, sweepAngleRad: math.pi - slantRad, stepIndex: 1, role: QuadThmLayerRole.targetResult, label: 'x=${fmt(oppX)}°', activeOnSteps: const [1]),
            QuadThmArc(cx: 0, cy: 0, radius: 0.72, startAngleRad: 0, sweepAngleRad: slantRad, stepIndex: 2, role: QuadThmLayerRole.targetResult, isDoubleArc: true, label: 'p=${fmt(adjPQ)}°', activeOnSteps: const [2, 3]),
            QuadThmArc(cx: base + dx, cy: dy, radius: 0.72, startAngleRad: math.pi, sweepAngleRad: slantRad, stepIndex: 2, role: QuadThmLayerRole.targetResult, isDoubleArc: true, label: 'q=${fmt(adjPQ)}°', activeOnSteps: const [2, 3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'x = ${fmt(oppX)}^\\circ, \\; p = q = ${fmt(adjPQ)}^\\circ',
          card1Title: 'Solved x',
          card1LaTeX: '\\mathbf{${fmt(oppX)}^\\circ}',
          card2Title: 'Solved p = q',
          card2LaTeX: '\\mathbf{${fmt(adjPQ)}^\\circ}',
          card3Title: '360° Check',
          card3LaTeX: '360^\\circ \\; \\checkmark',
          bottomSummaryLaTeX: 'x = \\mathbf{${fmt(oppX)}^\\circ}, \\qquad p = q = \\mathbf{${fmt(adjPQ)}^\\circ}',
        ),
      );
    } else {
      // Variant 1: Ex. 14.1 #16 (Fig. 14.27) — Extended Base EDC + Diagonal BD (∠ADE = 110°, ∠ABD = 26° -> ∠DBC = 44°)
      final double extADE = _parsePos(p1Raw, 'Exterior Angle ∠ADE (°)');
      final double diagABD = _parsePos(p2Raw, 'Diagonal Angle ∠ABD (°)');
      if (extADE >= 180.0 - 1e-6) {
        throw const FormatException('Exterior angle ∠ADE must be strictly between 0° and 180°.');
      }
      if (extADE + diagABD >= 180.0 - 1e-6) {
        throw FormatException(
          'Impossible Parallelogram! Since ∠BAD = ∠ADE = ${fmt(extADE)}°, we need ∠BAD + ∠ABD = ${fmt(extADE + diagABD)}° < 180° inside △ABD!',
        );
      }

      final double intADC = 180.0 - extADE;
      final double angBAD = extADE; // Alternate with ∠ADE (AB ∥ EC) AND co-interior with ∠ADC!
      final double angADB = 180.0 - (angBAD + diagABD);
      final double angDBC = angADB; // Alternate angles (AD ∥ BC, transversal BD)!

      steps.add(QuadThmStep(
        stepNumber: 1,
        ruleUsed: 'Straight Line EDC & Parallel Sides (Z-Shape)',
        title: 'Step 1: Unlock \$\\hat{ADC} = ${fmt(intADC)}^\\circ\$ & \$\\hat{BAD} = ${fmt(angBAD)}^\\circ\$!',
        description:
        '• Along straight line **\$EDC\$**: **\$\\hat{ADC} = 180^\\circ - ${fmt(extADE)}^\\circ = ${fmt(intADC)}^\\circ\$**.\n'
            '• Because **\$\\overline{AB} \\parallel \\overline{EC}\$** (opposite sides of parallelogram), **Z-shape alternate angles** give **\$\\hat{BAD} = \\hat{ADE} = \\mathbf{${fmt(angBAD)}^\\circ}\$** (also confirmed by co-interior \$180^\\circ - ${fmt(intADC)}^\\circ = ${fmt(angBAD)}^\\circ\$ ✓)!',
        mathLinesLaTeX: [
          '\\hat{ADC} = 180^\\circ - ${fmt(extADE)}^\\circ = ${fmt(intADC)}^\\circ',
          '\\hat{BAD} = \\hat{ADE} = \\mathbf{${fmt(angBAD)}^\\circ} \\quad (\\text{Alternate angles, } \\overline{AB} \\parallel \\overline{EC})',
        ],
        isRuleRecall: true,
      ));
      steps.add(QuadThmStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 1 Inside △ABD',
        title: 'Step 2: Apply Triangle Sum to \$\\triangle ABD\$ to Find \$\\hat{ADB} = ${fmt(angADB)}^\\circ\$!',
        description:
        '• Inside **\$\\triangle ABD\$**, we know **\$\\hat{BAD} = ${fmt(angBAD)}^\\circ\$** and **\$\\hat{ABD} = ${fmt(diagABD)}^\\circ\$**:\n'
            '• **\$\\hat{ADB} = 180^\\circ - (${fmt(angBAD)}^\\circ + ${fmt(diagABD)}^\\circ) = 180^\\circ - ${fmt(angBAD + diagABD)}^\\circ = \\mathbf{${fmt(angADB)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '\\hat{ADB} = 180^\\circ - (${fmt(angBAD)}^\\circ + ${fmt(diagABD)}^\\circ) = \\mathbf{${fmt(angADB)}^\\circ}',
        ],
      ));
      steps.add(QuadThmStep(
        stepNumber: 3,
        ruleUsed: 'Z-Shape Alternate Angles (AD ∥ BC)',
        title: 'Step 3: Use Alternate Angles on \$\\overline{AD} \\parallel \\overline{BC}\$ → \$\\hat{DBC} = \\hat{ADB} = ${fmt(angDBC)}^\\circ\$!',
        description:
        '• Because opposite sides **\$\\overline{AD} \\parallel \\overline{BC}\$** and diagonal **\$\\overline{BD}\$** cuts across them in a **Z-shape**:\n'
            '• **\$\\hat{DBC} = \\hat{ADB} = \\mathbf{${fmt(angDBC)}^\\circ}\$**!\n'
            '• **Double-Check at Corner \$D\$:** **\$\\hat{BDC} = \\hat{ABD} = ${fmt(diagABD)}^\\circ\$**, and **\$\\hat{ADB} + \\hat{BDC} = ${fmt(angADB)}^\\circ + ${fmt(diagABD)}^\\circ = ${fmt(intADC)}^\\circ = \\hat{ADC}\$** ✓!',
        mathLinesLaTeX: [
          '\\hat{DBC} = \\hat{ADB} = \\mathbf{${fmt(angDBC)}^\\circ} \\quad (\\text{Alternate angles, } \\overline{AD} \\parallel \\overline{BC})',
        ],
      ));

      // Draw exact Fig. 14.27 geometry!
      const double baseDC = 4.4;
      final double drawIntD = intADC.clamp(35.0, 145.0);
      final double adLen = 2.5;
      final double ax = adLen * math.cos(_degToRad(drawIntD));
      final double ay = adLen * math.sin(_degToRad(drawIntD));
      final double bx = baseDC + ax;
      final double by = ay;

      final String hTex = '\\textbf{Parallelogram Diagonal Puzzle: } \\hat{ADE}=${fmt(extADE)}^\\circ, \\; \\hat{ABD}=${fmt(diagABD)}^\\circ';
      return QuadThmResult(
        quadMode: 1,
        variant: 1,
        ruleRecallTitle: 'Parallelogram Diagonal + Extended Base Strategy',
        ruleRecallBody: 'Chain **Alternate Angles (Z-Shape)** on **\$\\overline{AB} \\parallel \\overline{EC}\$** → **Triangle Sum (\$180^\\circ\$)** in **\$\\triangle ABD\$** → **Alternate Angles** on **\$\\overline{AD} \\parallel \\overline{BC}\$**!',
        finalAnswersLaTeX: {
          'Interior ∠BAD': '${fmt(angBAD)}^\\circ',
          'Angle ∠ADB': '${fmt(angADB)}^\\circ',
          'Required ∠DBC': '\\mathbf{${fmt(angDBC)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{\\hat{DBC} = ${fmt(angDBC)}^\\circ}']),
        steps: steps,
        canvasData: QuadThmCanvasData(
          totalSteps: steps.length,
          fills: [QuadThmFilledRegion(vertices: [(x: 0, y: 0), (x: baseDC, y: 0), (x: bx, y: by), (x: ax, y: ay)], stepIndex: 1)],
          points: [
            const QuadThmPoint(x: -1.8, y: 0, label: 'E', stepIndex: 1, labelDx: -12, labelDy: 14),
            const QuadThmPoint(x: 0, y: 0, label: 'D', stepIndex: 1, labelDx: 0, labelDy: 16),
            const QuadThmPoint(x: baseDC, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            QuadThmPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: 14, labelDy: -14, isHighlight: true),
            QuadThmPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: -14, labelDy: -14),
          ],
          lines: [
            const QuadThmLine(x1: -1.8, y1: 0, x2: 0, y2: 0, stepIndex: 1, role: QuadThmLayerRole.auxiliaryLine, arrowStart: true, activeOnSteps: [1]),
            const QuadThmLine(x1: 0, y1: 0, x2: baseDC, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1),
            QuadThmLine(x1: ax, y1: ay, x2: bx, y2: by, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1, activeOnSteps: const [1]),
            QuadThmLine(x1: 0, y1: 0, x2: ax, y2: ay, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2, activeOnSteps: const [3]),
            QuadThmLine(x1: baseDC, y1: 0, x2: bx, y2: by, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2, activeOnSteps: const [3]),
            QuadThmLine(x1: 0, y1: 0, x2: bx, y2: by, stepIndex: 1, role: QuadThmLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: const [2, 3]),
          ],
          arcs: [
            QuadThmArc(cx: 0, cy: 0, radius: 0.72, startAngleRad: _degToRad(drawIntD), sweepAngleRad: math.pi - _degToRad(drawIntD), stepIndex: 1, role: QuadThmLayerRole.highlightShape, label: '${fmt(extADE)}°', activeOnSteps: const [1]),
            QuadThmArc(cx: bx, cy: by, radius: 0.85, startAngleRad: math.pi, sweepAngleRad: math.atan2(-by, -bx) + math.pi, stepIndex: 1, role: QuadThmLayerRole.highlightShape, label: '${fmt(diagABD)}°', activeOnSteps: const [2]),
            QuadThmArc(cx: bx, cy: by, radius: 0.92, startAngleRad: math.atan2(-by, -bx), sweepAngleRad: math.atan2(-by, baseDC - bx) - math.atan2(-by, -bx), stepIndex: 3, role: QuadThmLayerRole.targetResult, label: '∠DBC=${fmt(angDBC)}°', labelRadiusOffset: 0.65, activeOnSteps: const [3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\hat{BAD}=${fmt(angBAD)}^\\circ \\implies \\hat{ADB}=${fmt(angADB)}^\\circ \\implies \\hat{DBC}=${fmt(angDBC)}^\\circ',
          card1Title: '∠BAD (Alt.)',
          card1LaTeX: '${fmt(angBAD)}^\\circ',
          card2Title: '∠ADB (△)',
          card2LaTeX: '${fmt(angADB)}^\\circ',
          card3Title: 'Solved ∠DBC',
          card3LaTeX: '\\mathbf{${fmt(angDBC)}^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\hat{DBC} = ${fmt(angDBC)}^\\circ}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 2: RHOMBUS & KITE DIAGONAL-ANGLE SOLVERS (Ex. 14.1 #17a & #18)
  // ===========================================================================
  static QuadThmResult _solveRhombusAndKiteDiagonals({
    required int variant,
    required String p1Raw,
    required String p2Raw,
  }) {
    final List<QuadThmStep> steps = [];

    if (variant == 0) {
      // Ex. 14.1 #17a (Fig. 14.28a): Rhombus with diagonals at 90°, full bottom angle θ (42°) -> a = 21°, b = 69°!
      final double bottomAng = _parsePos(p1Raw, 'Full Bottom Corner Angle (°)');
      if (bottomAng >= 180.0 - 1e-6) {
        throw const FormatException('Interior angle of a rhombus must be strictly between 0° and 180°.');
      }
      final double a = bottomAng / 2.0;
      final double b = 90.0 - a;
      final double sideCorner = 2.0 * b;

      steps.add(QuadThmStep(
        stepNumber: 1,
        ruleUsed: 'Identify Shape: Parallelogram With 90° Diagonals = Rhombus!',
        title: 'Step 1: Spot Parallel Opposite Sides + \$90^\\circ\$ Diagonals → It Is a **Rhombus**!',
        description:
        '• Because opposite sides are parallel (`>` and `>>`) AND the diagonals intersect at **\$90^\\circ\$**, the figure is a **rhombus**!\n'
            '• Therefore opposite angles are equal (**full top angle = \$${fmt(bottomAng)}^\\circ\$**) and the diagonals **bisect the vertex angles**!',
        mathLinesLaTeX: ['\\text{Full Top Corner} = 2a = ${fmt(bottomAng)}^\\circ'],
        isRuleRecall: true,
      ));
      steps.add(QuadThmStep(
        stepNumber: 2,
        ruleUsed: 'Diagonal Bisects Vertex Angle',
        title: 'Step 2: Divide \$${fmt(bottomAng)}^\\circ\$ by 2 to Find \$a = ${fmt(a)}^\\circ\$!',
        description: '• **\$2a = ${fmt(bottomAng)}^\\circ \\implies a = \\frac{${fmt(bottomAng)}^\\circ}{2} = \\mathbf{${fmt(a)}^\\circ}\$**!',
        mathLinesLaTeX: ['a = \\frac{${fmt(bottomAng)}^\\circ}{2} = \\mathbf{${fmt(a)}^\\circ}'],
      ));
      steps.add(QuadThmStep(
        stepNumber: 3,
        ruleUsed: 'Theorem 1 in Right Triangle Formed by Diagonals',
        title: 'Step 3: Use the \$90^\\circ\$ Right Triangle at Centre \$O\$ to Find \$b = ${fmt(b)}^\\circ\$!',
        description:
        '• In the upper-right right-angled triangle: **\$a + b + 90^\\circ = 180^\\circ\$**!\n'
            '• Substitute **\$a = ${fmt(a)}^\\circ\$**: **\$b = 90^\\circ - ${fmt(a)}^\\circ = \\mathbf{${fmt(b)}^\\circ}\$**!\n'
            '• **Co-Interior Check:** Full right corner **\$= 2b = ${fmt(sideCorner)}^\\circ\$**, and **\$${fmt(bottomAng)}^\\circ + ${fmt(sideCorner)}^\\circ = 180^\\circ\$** ✓!',
        mathLinesLaTeX: [
          'a + b + 90^\\circ = 180^\\circ \\implies b = 90^\\circ - ${fmt(a)}^\\circ = \\mathbf{${fmt(b)}^\\circ}',
        ],
      ));

      const double rx = 1.9, ry = 2.5;
      final String hTex = '\\textbf{Rhombus Diagonal Angles: } \\text{Corner}=${fmt(bottomAng)}^\\circ \\implies a=${fmt(a)}^\\circ, \\; b=${fmt(b)}^\\circ';
      return QuadThmResult(
        quadMode: 2,
        variant: 0,
        ruleRecallTitle: 'Rhombus Diagonal Superpower: 90° Right Triangles + Halved Corners!',
        ruleRecallBody: 'In every rhombus, the diagonals cut the shape into **4 identical right-angled triangles** where **\$a + b = 90^\\circ\$**!',
        finalAnswersLaTeX: {
          'Solved a': '\\mathbf{${fmt(a)}^\\circ}',
          'Solved b': '\\mathbf{${fmt(b)}^\\circ}',
          'Full Side Corner (2b)': '${fmt(sideCorner)}^\\circ',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{a = ${fmt(a)}^\\circ}, \\quad \\mathbf{b = ${fmt(b)}^\\circ}']),
        steps: steps,
        canvasData: QuadThmCanvasData(
          totalSteps: steps.length,
          fills: const [QuadThmFilledRegion(vertices: [(x: 0, y: ry), (x: rx, y: 0), (x: 0, y: -ry), (x: -rx, y: 0)], stepIndex: 1)],
          points: const [
            QuadThmPoint(x: 0, y: ry, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
            QuadThmPoint(x: rx, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 4),
            QuadThmPoint(x: 0, y: -ry, label: 'C', stepIndex: 1, labelDx: 0, labelDy: 16),
            QuadThmPoint(x: -rx, y: 0, label: 'D', stepIndex: 1, labelDx: -14, labelDy: 4),
            QuadThmPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: -12, labelDy: 14, isHighlight: true),
          ],
          lines: const [
            QuadThmLine(x1: 0, y1: ry, x2: rx, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2),
            QuadThmLine(x1: rx, y1: 0, x2: 0, y2: -ry, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1),
            QuadThmLine(x1: 0, y1: -ry, x2: -rx, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2),
            QuadThmLine(x1: -rx, y1: 0, x2: 0, y2: ry, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1),
            QuadThmLine(x1: -rx, y1: 0, x2: rx, y2: 0, stepIndex: 1, role: QuadThmLayerRole.auxiliaryLine, isDashed: true),
            QuadThmLine(x1: 0, y1: -ry, x2: 0, y2: ry, stepIndex: 1, role: QuadThmLayerRole.auxiliaryLine, isDashed: true),
          ],
          arcs: [
            QuadThmArc(cx: 0, cy: -ry, radius: 0.68, startAngleRad: math.atan2(ry, rx), sweepAngleRad: math.atan2(ry, -rx) - math.atan2(ry, rx), stepIndex: 1, role: QuadThmLayerRole.highlightShape, label: '${fmt(bottomAng)}°'),
            QuadThmArc(cx: 0, cy: ry, radius: 0.72, startAngleRad: -math.pi / 2, sweepAngleRad: math.atan2(-ry, rx) + math.pi / 2, stepIndex: 2, role: QuadThmLayerRole.targetResult, label: 'a=${fmt(a)}°', activeOnSteps: const [2, 3]),
            QuadThmArc(cx: rx, cy: 0, radius: 0.72, startAngleRad: math.atan2(ry, -rx), sweepAngleRad: math.pi - math.atan2(ry, -rx), stepIndex: 3, role: QuadThmLayerRole.targetResult, label: 'b=${fmt(b)}°', activeOnSteps: const [3]),
          ],
          rightAngles: const [QuadThmRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.36, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'a = \\frac{${fmt(bottomAng)}^\\circ}{2} = ${fmt(a)}^\\circ, \\; b = 90^\\circ - ${fmt(a)}^\\circ = ${fmt(b)}^\\circ',
          card1Title: 'Given Corner',
          card1LaTeX: '${fmt(bottomAng)}^\\circ',
          card2Title: 'Solved a',
          card2LaTeX: '\\mathbf{${fmt(a)}^\\circ}',
          card3Title: 'Solved b',
          card3LaTeX: '\\mathbf{${fmt(b)}^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{a = ${fmt(a)}^\\circ}, \\qquad \\mathbf{b = ${fmt(b)}^\\circ}',
        ),
      );
    } else {
      // Variant 1: Ex. 14.1 #18 (Fig. 14.29) — Horizontal Kite / Rhombus Diagonals (Right Tip 40°, Optional Left Tip -> x & y!)
      final double rightTip = _parsePos(p1Raw, 'Right Tip Angle (°)');
      final bool isSymmetric = p2Raw.trim().isEmpty;
      final double leftTip = isSymmetric ? rightTip : _parsePos(p2Raw, 'Left Tip Angle (°)');
      if (rightTip >= 180.0 - 1e-6 || leftTip >= 180.0 - 1e-6) {
        throw const FormatException('Each tip angle must be strictly between 0° and 180°.');
      }

      final double halfRight = rightTip / 2.0;
      final double halfLeft = leftTip / 2.0;
      final double y = 90.0 - halfRight;
      final double x = 90.0 - halfLeft;
      final double fullBottom = x + y;

      steps.add(QuadThmStep(
        stepNumber: 1,
        ruleUsed: 'Kite Symmetry Axis Bisects Both Tip Angles & Meets Minor Axis at 90°',
        title: 'Step 1: Halve the Right Tip Angle (\$${fmt(rightTip)}^\\circ \\div 2 = ${fmt(halfRight)}^\\circ\$) & Mark \$90^\\circ\$ at \$O\$!',
        description:
        '• The horizontal main axis is the **line of symmetry**, so it cuts the right tip **\$${fmt(rightTip)}^\\circ\$** exactly in half (**\$${fmt(halfRight)}^\\circ\$** above and **\$${fmt(halfRight)}^\\circ\$** below) and meets the vertical diagonal at **\$90^\\circ\$**!',
        mathLinesLaTeX: ['\\text{Lower-Right Half-Tip} = \\frac{${fmt(rightTip)}^\\circ}{2} = \\mathbf{${fmt(halfRight)}^\\circ}, \\quad \\angle BOC = 90^\\circ'],
        isRuleRecall: true,
      ));
      steps.add(QuadThmStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 1 in Lower-Right Right Triangle',
        title: 'Step 2: Solve the Lower-Right Right Triangle to Find \$y = ${fmt(y)}^\\circ\$!',
        description:
        '• **\$y + ${fmt(halfRight)}^\\circ + 90^\\circ = 180^\\circ \\implies y = 90^\\circ - ${fmt(halfRight)}^\\circ = \\mathbf{${fmt(y)}^\\circ}\$**!',
        mathLinesLaTeX: ['y = 180^\\circ - (90^\\circ + ${fmt(halfRight)}^\\circ) = \\mathbf{${fmt(y)}^\\circ}'],
      ));
      steps.add(QuadThmStep(
        stepNumber: 3,
        ruleUsed: isSymmetric
            ? 'All 4 Sides Equal (Symmetric Kite = Rhombus!)'
            : 'Theorem 1 in Lower-Left Right Triangle',
        title: isSymmetric
            ? 'Step 3: Because All 4 Sides Are Equal (`||`), Symmetry Immediately Gives \$x = y = ${fmt(x)}^\\circ\$!'
            : 'Step 3: Halve Left Tip (\$${fmt(leftTip)}^\\circ \\div 2 = ${fmt(halfLeft)}^\\circ\$) to Find \$x = ${fmt(x)}^\\circ\$!',
        description: isSymmetric
            ? '• Notice all 4 outer sides carry equal tick marks (`||`), so the left half mirrors the right half identically: **\$x = y = \\mathbf{${fmt(x)}^\\circ}\$**!\n'
            '• **360° Quad Check:** **\$${fmt(rightTip)}^\\circ + ${fmt(leftTip)}^\\circ + ${fmt(fullBottom)}^\\circ + ${fmt(fullBottom)}^\\circ = 360^\\circ\$** ✓!'
            : '• Half of left tip = **\$${fmt(halfLeft)}^\\circ\$**, so in the lower-left right triangle: **\$x = 90^\\circ - ${fmt(halfLeft)}^\\circ = \\mathbf{${fmt(x)}^\\circ}\$**!\n'
            '• **360° Quad Check:** **\$${fmt(rightTip)}^\\circ + ${fmt(leftTip)}^\\circ + 2(${fmt(fullBottom)}^\\circ) = 360^\\circ\$** ✓!',
        mathLinesLaTeX: [
          'x = 90^\\circ - ${fmt(halfLeft)}^\\circ = \\mathbf{${fmt(x)}^\\circ}, \\qquad \\text{Full Bottom } (x + y) = \\mathbf{${fmt(fullBottom)}^\\circ}',
        ],
      ));

      final double leftX = isSymmetric ? -2.9 : -2.2;
      const double rightX = 2.9;
      const double vertY = 1.65;
      final String hTex = isSymmetric
          ? '\\textbf{Symmetric Kite / Rhombus Diagonals: } \\text{Tip}=${fmt(rightTip)}^\\circ \\implies x=y=${fmt(x)}^\\circ'
          : '\\textbf{Kite Diagonal Angles: } ${fmt(rightTip)}^\\circ \\& ${fmt(leftTip)}^\\circ \\implies x=${fmt(x)}^\\circ, \\; y=${fmt(y)}^\\circ';
      return QuadThmResult(
        quadMode: 2,
        variant: 1,
        ruleRecallTitle: 'Kite Diagonals Always Create 4 Right-Angled Triangles!',
        ruleRecallBody: 'Halve each axis tip angle, then subtract from **\$90^\\circ\$** to unlock **\$x\$** and **\$y\$** cleanly!',
        finalAnswersLaTeX: {
          'Solved x': '\\mathbf{${fmt(x)}^\\circ}',
          'Solved y': '\\mathbf{${fmt(y)}^\\circ}',
          'Full Corner (x + y)': '${fmt(fullBottom)}^\\circ',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x = ${fmt(x)}^\\circ}, \\quad \\mathbf{y = ${fmt(y)}^\\circ}']),
        steps: steps,
        canvasData: QuadThmCanvasData(
          totalSteps: steps.length,
          fills: [QuadThmFilledRegion(vertices: [(x: leftX, y: 0), (x: 0, y: vertY), (x: rightX, y: 0), (x: 0, y: -vertY)], stepIndex: 1)],
          points: [
            QuadThmPoint(x: leftX, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 4),
            const QuadThmPoint(x: 0, y: vertY, label: 'B', stepIndex: 1, labelDx: 0, labelDy: -16),
            const QuadThmPoint(x: rightX, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 4),
            const QuadThmPoint(x: 0, y: -vertY, label: 'D', stepIndex: 1, labelDx: 0, labelDy: 16),
            const QuadThmPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: 12, labelDy: -12, isHighlight: true),
          ],
          lines: [
            QuadThmLine(x1: leftX, y1: 0, x2: 0, y2: vertY, stepIndex: 1, role: QuadThmLayerRole.baseShape, equalTickMarks: isSymmetric ? 2 : 1),
            QuadThmLine(x1: leftX, y1: 0, x2: 0, y2: -vertY, stepIndex: 1, role: QuadThmLayerRole.baseShape, equalTickMarks: isSymmetric ? 2 : 1),
            const QuadThmLine(x1: rightX, y1: 0, x2: 0, y2: vertY, stepIndex: 1, role: QuadThmLayerRole.baseShape, equalTickMarks: 2),
            const QuadThmLine(x1: rightX, y1: 0, x2: 0, y2: -vertY, stepIndex: 1, role: QuadThmLayerRole.baseShape, equalTickMarks: 2),
            QuadThmLine(x1: leftX, y1: 0, x2: rightX, y2: 0, stepIndex: 1, role: QuadThmLayerRole.auxiliaryLine, isDashed: true),
            const QuadThmLine(x1: 0, y1: -vertY, x2: 0, y2: vertY, stepIndex: 1, role: QuadThmLayerRole.auxiliaryLine, isDashed: true),
          ],
          arcs: [
            QuadThmArc(cx: rightX, cy: 0, radius: 0.72, startAngleRad: math.atan2(vertY, -rightX), sweepAngleRad: 2 * (math.pi - math.atan2(vertY, -rightX)), stepIndex: 1, role: QuadThmLayerRole.highlightShape, label: '${fmt(rightTip)}°'),
            QuadThmArc(cx: 0, cy: -vertY, radius: 0.68, startAngleRad: math.atan2(vertY, rightX), sweepAngleRad: math.pi / 2 - math.atan2(vertY, rightX), stepIndex: 2, role: QuadThmLayerRole.targetResult, label: 'y=${fmt(y)}°', activeOnSteps: const [2]),
            QuadThmArc(cx: 0, cy: -vertY, radius: 0.68, startAngleRad: math.pi / 2, sweepAngleRad: math.atan2(vertY, leftX) - math.pi / 2, stepIndex: 3, role: QuadThmLayerRole.targetResult, label: 'x=${fmt(x)}°', activeOnSteps: const [3]),
          ],
          rightAngles: const [QuadThmRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: -math.pi / 2, sizeWorld: 0.34, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'y = 90^\\circ - ${fmt(halfRight)}^\\circ = ${fmt(y)}^\\circ, \\; x = 90^\\circ - ${fmt(halfLeft)}^\\circ = ${fmt(x)}^\\circ',
          card1Title: 'Solved x',
          card1LaTeX: '\\mathbf{${fmt(x)}^\\circ}',
          card2Title: 'Solved y',
          card2LaTeX: '\\mathbf{${fmt(y)}^\\circ}',
          card3Title: 'Full Corner',
          card3LaTeX: '${fmt(fullBottom)}^\\circ',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = ${fmt(x)}^\\circ}, \\qquad \\mathbf{y = ${fmt(y)}^\\circ}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 3: PARALLEL-SPLIT TRAPEZIUM / 3-TRIANGLE PUZZLE (Ex. 14.1 #17b)
  // ===========================================================================
  static QuadThmResult _solveParallelSplitTrapezium({
    required String p1Raw,
    required String p2Raw,
  }) {
    final double topAngle = _parsePos(p1Raw, 'Top Slant Interior Angle (°)');
    final double rightBase = _parsePos(p2Raw, 'Right Base Angle (°)');
    if (topAngle + rightBase >= 180.0 - 1e-6) {
      throw FormatException(
        'Impossible Parallel-Split Trapezium! The two slant angles (${fmt(topAngle)}° + ${fmt(rightBase)}° = ${fmt(topAngle + rightBase)}°) must sum to strictly less than 180°!',
      );
    }

    final double y = topAngle;
    final double x = 180.0 - (topAngle + rightBase);

    final List<QuadThmStep> steps = [
      QuadThmStep(
        stepNumber: 1,
        ruleUsed: 'Z-Shape (Alternate) + F-Shape (Corresponding) → y',
        title: 'Step 1: Transfer \$${fmt(topAngle)}^\\circ\$ Down to the Bottom Base to Unlock \$y = ${fmt(y)}^\\circ\$!',
        description:
        '• Top base and bottom base are **parallel (`>`)**, so **Z-shape alternate angles** carry **\$${fmt(topAngle)}^\\circ\$** down to the angle right beside **\$x\$** (between the inner `>>` slant and the bottom base)!\n'
            '• Now since the leftmost slant and inner-right slant are **parallel (`>>`)**, **F-shape corresponding angles** immediately give **\$y = \\mathbf{${fmt(y)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '\\text{Lower-right inner angle} = ${fmt(topAngle)}^\\circ \\quad (\\text{Alternate } \\angle\\text{s})',
          '\\therefore \\; y = \\mathbf{${fmt(y)}^\\circ} \\quad (\\text{Corresponding } \\angle\\text{s})',
        ],
        isRuleRecall: true,
      ),
      QuadThmStep(
        stepNumber: 2,
        ruleUsed: 'F-Shape (Corresponding Angles) on Triple-Arrow Slants',
        title: 'Step 2: Transfer \$${fmt(rightBase)}^\\circ\$ Leftward Along the Bottom Base (Parallel `>>>`)!',
        description:
        '• Because the rightmost outer slant and inner-left slant are **parallel (`>>>`)**, **F-shape corresponding angles** give the angle to the left of **\$x\$** as **\$${fmt(rightBase)}^\\circ\$**!',
        mathLinesLaTeX: ['\\text{Lower-left inner angle} = \\mathbf{${fmt(rightBase)}^\\circ} \\quad (\\text{Corresponding } \\angle\\text{s})'],
      ),
      QuadThmStep(
        stepNumber: 3,
        ruleUsed: 'Angles on a Straight Line (180°) + Triangle Cross-Check',
        title: 'Step 3: Use Straight-Line Sum at the Middle Base Vertex → \$x = ${fmt(x)}^\\circ\$!',
        description:
        '• At the middle bottom vertex, **\$${fmt(rightBase)}^\\circ\$**, **\$x\$**, and **\$${fmt(topAngle)}^\\circ\$** sit together on the straight bottom base:\n'
            '• **\$x = 180^\\circ - (${fmt(rightBase)}^\\circ + ${fmt(topAngle)}^\\circ) = 180^\\circ - ${fmt(rightBase + topAngle)}^\\circ = \\mathbf{${fmt(x)}^\\circ}\$**!\n'
            '• *(Triangle Cross-Check: inside the middle inverted triangle, top corners are \$${fmt(rightBase)}^\\circ\$ and \$${fmt(topAngle)}^\\circ\$, so \$x = 180^\\circ - ${fmt(rightBase + topAngle)}^\\circ = \\mathbf{${fmt(x)}^\\circ}\$ ✓!)*',
        mathLinesLaTeX: [
          '${fmt(rightBase)}^\\circ + x + ${fmt(topAngle)}^\\circ = 180^\\circ',
          '\\therefore \\; x = 180^\\circ - ${fmt(rightBase + topAngle)}^\\circ = \\mathbf{${fmt(x)}^\\circ}',
        ],
      ),
    ];

    // Exact Fig. 14.28b coordinates!
    const double h = 2.4;
    final double dxL = h / math.tan(_degToRad(topAngle.clamp(25.0, 80.0)));
    final double dxR = h / math.tan(_degToRad(rightBase.clamp(25.0, 80.0)));
    final double midB = dxL + dxR; // Bottom middle vertex M
    final double topL = dxL; // Top-left vertex
    final double topR = midB + dxL; // Top-right vertex
    final double botR = topR + dxR; // Bottom-right vertex

    final String hTex = '\\textbf{Parallel-Split Trapezium: } ${fmt(topAngle)}^\\circ \\& ${fmt(rightBase)}^\\circ \\implies x=${fmt(x)}^\\circ, \\; y=${fmt(y)}^\\circ';
    return QuadThmResult(
      quadMode: 3,
      variant: 0,
      ruleRecallTitle: 'Parallel-Split Trapezium Chain (F-Shape + Z-Shape + 180°)',
      ruleRecallBody: 'All 3 pairs of parallel arrows (`>`, `>>`, `>>>`) lock together so the middle triangle\'s top angles equal **\$${fmt(rightBase)}^\\circ\$** and **\$${fmt(topAngle)}^\\circ\$**!',
      finalAnswersLaTeX: {
        'Solved y': '\\mathbf{${fmt(y)}^\\circ}',
        'Solved x': '\\mathbf{${fmt(x)}^\\circ}',
        'Straight-Line Check': '${fmt(rightBase)}^\\circ + ${fmt(x)}^\\circ + ${fmt(topAngle)}^\\circ = 180^\\circ \\; \\checkmark',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x = ${fmt(x)}^\\circ}, \\quad \\mathbf{y = ${fmt(y)}^\\circ}']),
      steps: steps,
      canvasData: QuadThmCanvasData(
        totalSteps: steps.length,
        fills: [QuadThmFilledRegion(vertices: [(x: 0, y: 0), (x: botR, y: 0), (x: topR, y: h), (x: topL, y: h)], stepIndex: 1)],
        points: [
          const QuadThmPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
          QuadThmPoint(x: midB, y: 0, label: 'M', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
          QuadThmPoint(x: botR, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
          QuadThmPoint(x: topR, y: h, label: 'C', stepIndex: 1, labelDx: 14, labelDy: -14),
          QuadThmPoint(x: topL, y: h, label: 'D', stepIndex: 1, labelDx: -14, labelDy: -14),
        ],
        lines: [
          QuadThmLine(x1: 0, y1: 0, x2: botR, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1),
          QuadThmLine(x1: topL, y1: h, x2: topR, y2: h, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1, activeOnSteps: const [1]),
          QuadThmLine(x1: 0, y1: 0, x2: topL, y2: h, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2, activeOnSteps: const [1]),
          QuadThmLine(x1: midB, y1: 0, x2: topR, y2: h, stepIndex: 1, role: QuadThmLayerRole.auxiliaryLine, parallelChevrons: 2, activeOnSteps: const [1, 3]),
          QuadThmLine(x1: botR, y1: 0, x2: topR, y2: h, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 3, activeOnSteps: const [2]),
          QuadThmLine(x1: midB, y1: 0, x2: topL, y2: h, stepIndex: 1, role: QuadThmLayerRole.auxiliaryLine, parallelChevrons: 3, activeOnSteps: const [2, 3]),
        ],
        arcs: [
          QuadThmArc(cx: topR, cy: h, radius: 0.72, startAngleRad: math.pi, sweepAngleRad: math.atan2(-h, midB - topR) + math.pi, stepIndex: 1, role: QuadThmLayerRole.highlightShape, label: '${fmt(topAngle)}°', activeOnSteps: const [1]),
          QuadThmArc(cx: botR, cy: 0, radius: 0.72, startAngleRad: math.atan2(h, topR - botR), sweepAngleRad: math.pi - math.atan2(h, topR - botR), stepIndex: 1, role: QuadThmLayerRole.highlightShape, label: '${fmt(rightBase)}°', activeOnSteps: const [2]),
          QuadThmArc(cx: 0, cy: 0, radius: 0.72, startAngleRad: 0, sweepAngleRad: math.atan2(h, topL), stepIndex: 1, role: QuadThmLayerRole.targetResult, label: 'y=${fmt(y)}°', activeOnSteps: const [1]),
          QuadThmArc(cx: midB, cy: 0, radius: 0.75, startAngleRad: math.atan2(h, topR - midB), sweepAngleRad: math.atan2(h, topL - midB) - math.atan2(h, topR - midB), stepIndex: 3, role: QuadThmLayerRole.targetResult, label: 'x=${fmt(x)}°', activeOnSteps: const [3]),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'y = ${fmt(y)}^\\circ \\; (\\text{Alt + Corr}), \\qquad x = 180^\\circ - (${fmt(rightBase)}^\\circ + ${fmt(topAngle)}^\\circ) = ${fmt(x)}^\\circ',
        card1Title: 'Solved y',
        card1LaTeX: '\\mathbf{${fmt(y)}^\\circ}',
        card2Title: 'Solved x',
        card2LaTeX: '\\mathbf{${fmt(x)}^\\circ}',
        card3Title: '180° Check',
        card3LaTeX: '180^\\circ \\; \\checkmark',
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = ${fmt(x)}^\\circ}, \\qquad \\mathbf{y = ${fmt(y)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: SQUARE AREA <-> HALF-PERIMETER & PARALLELOGRAM AREA-HEIGHT (Ex. 14.1 #15 & #9)
  // ===========================================================================
  static QuadThmResult _solveSquareAndAreaHeight({
    required int variant,
    required String p1Raw,
    required String p2Raw,
  }) {
    final List<QuadThmStep> steps = [];

    if (variant == 0) {
      // WAEC Ex. 14.1 #15: Area of square = R cm² -> Half of its perimeter = 2√R cm!
      final String sym = p1Raw.trim().isEmpty
          ? 'R'
          : p1Raw.trim().replaceAll(RegExp(r'[^a-zA-Z]'), '')[0].toUpperCase();

      steps.add(QuadThmStep(
        stepNumber: 1,
        ruleUsed: 'Area of Square = s²',
        title: 'Step 1: Express Side Length \$s\$ in Terms of Area \$$sym\$!',
        description:
        '• Let each equal side of the square be **\$s\\text{ cm}\$**.\n'
            '• Since **\$\\text{Area} = s^2 = $sym\$**, take the positive square root of both sides: **\$s = \\sqrt{$sym}\\text{ cm}\$**!',
        mathLinesLaTeX: ['s^2 = $sym \\implies s = \\mathbf{\\sqrt{$sym}\\text{ cm}}'],
        isRuleRecall: true,
      ));
      steps.add(QuadThmStep(
        stepNumber: 2,
        ruleUsed: 'Perimeter of Square = 4s',
        title: 'Step 2: Write Full Perimeter = \$4s = 4\\sqrt{$sym}\\text{ cm}\$!',
        description: '• A square has **4 equal sides**, so full perimeter **\$P = 4 \\times s = 4\\sqrt{$sym}\\text{ cm}\$**.',
        mathLinesLaTeX: ['\\text{Perimeter } P = 4s = \\mathbf{4\\sqrt{$sym}\\text{ cm}}'],
      ));
      steps.add(QuadThmStep(
        stepNumber: 3,
        ruleUsed: 'Divide by 2 for Half-Perimeter!',
        title: 'Step 3: Divide Perimeter by 2 → Half of Its Perimeter = \$2\\sqrt{$sym}\\text{ cm}\$!',
        description:
        '• Half of perimeter = **\$\\frac{1}{2} \\times 4\\sqrt{$sym} = \\mathbf{2\\sqrt{$sym}\\text{ cm}}\$**!\n'
            '• *(Bonus Diagonal: **\$d = \\sqrt{s^2 + s^2} = \\sqrt{2$sym}\\text{ cm}\$**!)*',
        mathLinesLaTeX: [
          '\\text{Half Perimeter} = \\frac{1}{2} \\times 4\\sqrt{$sym} = \\mathbf{2\\sqrt{$sym}\\text{ cm}}',
          '\\text{Bonus Diagonal} = \\sqrt{$sym + $sym} = \\sqrt{2$sym}\\text{ cm}',
        ],
      ));

      const double side = 3.0;
      final String hTex = '\\textbf{WAEC Symbolic Square: } \\text{Area} = $sym\\text{ cm}^2 \\implies \\frac{1}{2}P = 2\\sqrt{$sym}\\text{ cm}';
      return QuadThmResult(
        quadMode: 4,
        variant: 0,
        ruleRecallTitle: 'Symbolic Area-to-Perimeter Bridge: Area → Side → Perimeter → Half-Perimeter',
        ruleRecallBody: 'Never guess — walk cleanly in 3 micro-steps: **\$s = \\sqrt{$sym}\$** → **\$P = 4\\sqrt{$sym}\$** → **\$\\frac{1}{2}P = 2\\sqrt{$sym}\$**!',
        finalAnswersLaTeX: {
          'Side Length s': '\\sqrt{$sym}\\text{ cm}',
          'Full Perimeter P': '4\\sqrt{$sym}\\text{ cm}',
          'Half-Perimeter (½P)': '\\mathbf{2\\sqrt{$sym}\\text{ cm}}',
          'Diagonal': '\\sqrt{2$sym}\\text{ cm}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{\\text{Half Perimeter} = 2\\sqrt{$sym}\\text{ cm}}']),
        steps: steps,
        canvasData: QuadThmCanvasData(
          totalSteps: steps.length,
          fills: const [QuadThmFilledRegion(vertices: [(x: 0, y: 0), (x: side, y: 0), (x: side, y: side), (x: 0, y: side)], stepIndex: 1)],
          points: const [
            QuadThmPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            QuadThmPoint(x: side, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
            QuadThmPoint(x: side, y: side, label: 'C', stepIndex: 1, labelDx: 14, labelDy: -14),
            QuadThmPoint(x: 0, y: side, label: 'D', stepIndex: 1, labelDx: -14, labelDy: -14),
          ],
          lines: [
            QuadThmLine(x1: 0, y1: 0, x2: side, y2: 0, stepIndex: 1, role: QuadThmLayerRole.targetResult, equalTickMarks: 1, midLabel: 's = √$sym', labelOffsetY: 16, activeOnSteps: const [1, 3]),
            QuadThmLine(x1: side, y1: 0, x2: side, y2: side, stepIndex: 1, role: QuadThmLayerRole.targetResult, equalTickMarks: 1, midLabel: 's = √$sym', activeOnSteps: const [1, 3]),
            const QuadThmLine(x1: side, y1: side, x2: 0, y2: side, stepIndex: 1, role: QuadThmLayerRole.baseShape, equalTickMarks: 1),
            const QuadThmLine(x1: 0, y1: side, x2: 0, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, equalTickMarks: 1),
            QuadThmLine(x1: 0, y1: 0, x2: side, y2: side, stepIndex: 3, role: QuadThmLayerRole.auxiliaryLine, isDashed: true, midLabel: '√(2$sym)'),
          ],
          rightAngles: const [QuadThmRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.40, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Side } s = \\sqrt{$sym} \\implies \\text{Half-Perimeter} = s + s = 2\\sqrt{$sym}\\text{ cm}',
          card1Title: 'Side s',
          card1LaTeX: '\\sqrt{$sym}\\text{ cm}',
          card2Title: 'Half-Perim',
          card2LaTeX: '\\mathbf{2\\sqrt{$sym}\\text{ cm}}',
          card3Title: 'Diagonal',
          card3LaTeX: '\\sqrt{2$sym}\\text{ cm}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Half of Perimeter} = 2\\sqrt{$sym}\\text{ cm}}',
        ),
      );
    } else if (variant == 1) {
      // Numeric Square From Area R -> Side, Perimeter, Half-Perimeter, Diagonal
      final double area = _parsePos(p1Raw, 'Square Area (cm²)');
      final double side = math.sqrt(area);
      final double halfP = 2.0 * side;
      final double perim = 4.0 * side;
      final double diag = math.sqrt(2.0 * area);
      final String sSurd = _exactSqrtLaTeX(area);
      final String dSurd = _exactSqrtLaTeX(2.0 * area);

      steps.add(QuadThmStep(
        stepNumber: 1,
        ruleUsed: 'Side = √Area',
        title: 'Step 1: Take the Square Root of Area \$${fmt(area)}\\text{ cm}^2\$ to Find Side \$s\$!',
        description: '• **\$s = \\sqrt{${fmt(area)}} = $sSurd \\approx \\mathbf{${fmt(side)}\\text{ cm}}\$**.',
        mathLinesLaTeX: ['s = \\sqrt{${fmt(area)}} = \\mathbf{$sSurd} \\approx ${fmt(side)}\\text{ cm}'],
        isRuleRecall: true,
      ));
      steps.add(QuadThmStep(
        stepNumber: 2,
        ruleUsed: 'Perimeter, Half-Perimeter & Diagonal',
        title: 'Step 2: Calculate Perimeter (\$4s\$), Half-Perimeter (\$2s\$), & Diagonal (\$\\sqrt{2\\text{Area}}\$)!',
        description:
        '• **Full Perimeter:** **\$4 \\times ${fmt(side)} = ${fmt(perim)}\\text{ cm}\$**.\n'
            '• **Half-Perimeter:** **\$2 \\times ${fmt(side)} = ${fmt(halfP)}\\text{ cm}\$**.\n'
            '• **Diagonal:** **\$\\sqrt{${fmt(2 * area)}} = $dSurd \\approx ${fmt(diag)}\\text{ cm}\$**!',
        mathLinesLaTeX: [
          'P = \\mathbf{${fmt(perim)}\\text{ cm}}, \\quad \\frac{1}{2}P = \\mathbf{${fmt(halfP)}\\text{ cm}}, \\quad d = \\mathbf{$dSurd \\approx ${fmt(diag)}\\text{ cm}}',
        ],
      ));

      final String hTex = '\\textbf{Numeric Square From Area: } A = ${fmt(area)}\\text{ cm}^2';
      return QuadThmResult(
        quadMode: 4,
        variant: 1,
        ruleRecallTitle: 'Square Dimensions From Area',
        ruleRecallBody: 'From Area **\$A\$**, immediately obtain Side **\$\\sqrt{A}\$**, Half-Perimeter **\$2\\sqrt{A}\$**, and Diagonal **\$\\sqrt{2A}\$**!',
        finalAnswersLaTeX: {
          'Side s': '\\mathbf{$sSurd \\approx ${fmt(side)}\\text{ cm}}',
          'Half-Perimeter': '\\mathbf{${fmt(halfP)}\\text{ cm}}',
          'Diagonal': '\\mathbf{$dSurd \\approx ${fmt(diag)}\\text{ cm}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['s = $sSurd \\approx ${fmt(side)}\\text{ cm}, \\; \\frac{1}{2}P = ${fmt(halfP)}\\text{ cm}, \\; d = $dSurd \\approx ${fmt(diag)}\\text{ cm}']),
        steps: steps,
        canvasData: QuadThmCanvasData(
          totalSteps: steps.length,
          fills: [QuadThmFilledRegion(vertices: [(x: 0, y: 0), (x: side, y: 0), (x: side, y: side), (x: 0, y: side)], stepIndex: 1)],
          points: [
            const QuadThmPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            QuadThmPoint(x: side, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
            QuadThmPoint(x: side, y: side, label: 'C', stepIndex: 1, labelDx: 14, labelDy: -14),
            QuadThmPoint(x: 0, y: side, label: 'D', stepIndex: 1, labelDx: -14, labelDy: -14),
          ],
          lines: [
            QuadThmLine(x1: 0, y1: 0, x2: side, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, equalTickMarks: 1, midLabel: 's≈${fmt(side)}', labelOffsetY: 16),
            QuadThmLine(x1: side, y1: 0, x2: side, y2: side, stepIndex: 1, role: QuadThmLayerRole.baseShape, equalTickMarks: 1),
            QuadThmLine(x1: side, y1: side, x2: 0, y2: side, stepIndex: 1, role: QuadThmLayerRole.baseShape, equalTickMarks: 1),
            QuadThmLine(x1: 0, y1: side, x2: 0, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, equalTickMarks: 1),
            QuadThmLine(x1: 0, y1: 0, x2: side, y2: side, stepIndex: 2, role: QuadThmLayerRole.targetResult, isDashed: true, midLabel: 'd≈${fmt(diag)}'),
          ],
          rightAngles: [QuadThmRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: side * 0.14, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: 's = $sSurd \\approx ${fmt(side)}\\text{ cm}, \\; d = $dSurd \\approx ${fmt(diag)}\\text{ cm}',
          card1Title: 'Side s',
          card1LaTeX: '$sSurd',
          card2Title: 'Half-Perim',
          card2LaTeX: '\\mathbf{${fmt(halfP)}\\text{ cm}}',
          card3Title: 'Diagonal',
          card3LaTeX: '$dSurd',
          bottomSummaryLaTeX: 's = $sSurd \\approx ${fmt(side)}\\text{ cm}, \\quad \\frac{1}{2}P = \\mathbf{${fmt(halfP)}\\text{ cm}}',
        ),
      );
    } else {
      // Variant 2: Ex. 14.1 #9 — Parallelogram Area = 96 cm², Base |UV| = 8 cm -> Find Height h = 12 cm!
      final double area = _parsePos(p1Raw, 'Parallelogram Area (cm²)');
      final double base = _parsePos(p2Raw, 'Base Length (cm)');
      final double height = area / base;

      steps.add(QuadThmStep(
        stepNumber: 1,
        ruleUsed: 'Area of Parallelogram = Base × Perpendicular Height',
        title: 'Step 1: Write the Parallelogram Area Formula & Substitute Known Values',
        description:
        '• **Formula:** **\$\\text{Area} = \\text{Base} \\times \\text{Perpendicular Height}\$** (**\$A = b \\times h\$**).\n'
            '• Substitute **\$A = ${fmt(area)}\\text{ cm}^2\$** and **\$b = ${fmt(base)}\\text{ cm}\$**:',
        mathLinesLaTeX: ['${fmt(area)} = ${fmt(base)} \\times h'],
        isRuleRecall: true,
      ));
      steps.add(QuadThmStep(
        stepNumber: 2,
        ruleUsed: 'Divide Both Sides by Base',
        title: 'Step 2: Divide Area by Base to Solve for Height \$h = ${fmt(height)}\\text{ cm}\$!',
        description:
        '• **\$h = \\frac{${fmt(area)}}{${fmt(base)}} = \\mathbf{${fmt(height)}\\text{ cm}}\$**!\n'
            '• **Check:** **\$${fmt(base)} \\times ${fmt(height)} = ${fmt(area)}\\text{ cm}^2\$** ✓!',
        mathLinesLaTeX: [
          'h = \\frac{${fmt(area)}}{${fmt(base)}} = \\mathbf{${fmt(height)}\\text{ cm}}',
          '\\text{Check: } ${fmt(base)} \\times ${fmt(height)} = \\mathbf{${fmt(area)}\\text{ cm}^2} \\; \\checkmark',
        ],
      ));

      final double slantShift = base * 0.25;
      final String hTex = '\\textbf{Parallelogram Area \\& Height: } A=${fmt(area)}\\text{ cm}^2, \\; b=${fmt(base)}\\text{ cm}';
      return QuadThmResult(
        quadMode: 4,
        variant: 2,
        ruleRecallTitle: 'Parallelogram Area Uses PERPENDICULAR Height (Not Slant Side!)',
        ruleRecallBody: 'Rearranging **\$A = b \\times h\$** cleanly gives **\$h = \\frac{A}{b}\$**.',
        finalAnswersLaTeX: {
          'Perpendicular Height h': '\\mathbf{${fmt(height)}\\text{ cm}}',
          'Verification': '${fmt(base)} \\times ${fmt(height)} = ${fmt(area)}\\text{ cm}^2 \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{h = ${fmt(height)}\\text{ cm}}']),
        steps: steps,
        canvasData: QuadThmCanvasData(
          totalSteps: steps.length,
          fills: [QuadThmFilledRegion(vertices: [(x: 0, y: 0), (x: base, y: 0), (x: base + slantShift, y: height), (x: slantShift, y: height)], stepIndex: 1)],
          points: [
            const QuadThmPoint(x: 0, y: 0, label: 'S', stepIndex: 1, labelDx: -14, labelDy: 14),
            QuadThmPoint(x: base, y: 0, label: 'T', stepIndex: 1, labelDx: 14, labelDy: 14),
            QuadThmPoint(x: base + slantShift, y: height, label: 'U', stepIndex: 1, labelDx: 14, labelDy: -14),
            QuadThmPoint(x: slantShift, y: height, label: 'V', stepIndex: 1, labelDx: -14, labelDy: -14),
          ],
          lines: [
            QuadThmLine(x1: 0, y1: 0, x2: base, y2: 0, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1, midLabel: 'b=${fmt(base)} cm', labelOffsetY: 16),
            QuadThmLine(x1: slantShift, y1: height, x2: base + slantShift, y2: height, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 1, midLabel: '|UV|=${fmt(base)} cm'),
            QuadThmLine(x1: 0, y1: 0, x2: slantShift, y2: height, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2),
            QuadThmLine(x1: base, y1: 0, x2: base + slantShift, y2: height, stepIndex: 1, role: QuadThmLayerRole.baseShape, parallelChevrons: 2),
            QuadThmLine(x1: slantShift, y1: 0, x2: slantShift, y2: height, stepIndex: 2, role: QuadThmLayerRole.targetResult, isDashed: true, midLabel: 'h=${fmt(height)} cm', activeOnSteps: const [2]),
          ],
          rightAngles: [QuadThmRightAngle(vx: slantShift, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(base, height) * 0.14, stepIndex: 2)],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'h = \\frac{${fmt(area)}}{${fmt(base)}} = ${fmt(height)}\\text{ cm}',
          card1Title: 'Area A',
          card1LaTeX: '${fmt(area)}\\text{ cm}^2',
          card2Title: 'Base b',
          card2LaTeX: '${fmt(base)}\\text{ cm}',
          card3Title: 'Height h',
          card3LaTeX: '\\mathbf{${fmt(height)}\\text{ cm}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Height } h = ${fmt(height)}\\text{ cm}}',
        ),
      );
    }
  }
}