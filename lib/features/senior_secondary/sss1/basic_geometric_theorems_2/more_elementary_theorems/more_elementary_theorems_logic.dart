import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'more_elementary_theorems_models.dart';

class MoreElementaryTheoremsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC MORE ELEMENTARY THEOREMS PRESETS (Zero page references)
  // ===========================================================================
  static const List<MoreElemPreset> examPresets = [
    // Mode 0: Formal Proofs Studio
    MoreElemPreset(
      chipLabel: "Proof: Theorem 7 (∥gm Opposite Sides & Angles Equal)",
      thmMode: 0,
      variant: 0,
    ),
    MoreElemPreset(
      chipLabel: "Proof: Theorem 8 (∥gm Diagonals Bisect Each Other)",
      thmMode: 0,
      variant: 1,
    ),
    MoreElemPreset(
      chipLabel: "Proof: Theorem 9 (∥gms Same Base = Equal Area)",
      thmMode: 0,
      variant: 2,
    ),
    MoreElemPreset(
      chipLabel: "Proof: Theorem 10 (△s Same Base = Equal Area)",
      thmMode: 0,
      variant: 3,
    ),
    MoreElemPreset(
      chipLabel: "Proof: Diagonal Halves ∥gm Area (△VXY = ½VXYZ)",
      thmMode: 0,
      variant: 4,
    ),
    MoreElemPreset(
      chipLabel: "WAEC Rider Proof: △BAF ≡ △ACD & Area(FACE) = Area(ADEB)",
      thmMode: 0,
      variant: 5,
    ),

    // Mode 1: Parallelogram Equal-Elements Inspector
    MoreElemPreset(
      chipLabel: "Inspect: All 7 Equal Parts of Parallelogram ABCD + Diag BD",
      thmMode: 1,
      variant: 0,
    ),

    // Mode 2: Collinear Dual Parallelograms on Same Base
    MoreElemPreset(
      chipLabel: "Dual ∥gms (Gap): |RS|=14, Gap |QX|=8 → Find |PY|=36 cm",
      thmMode: 2,
      variant: 0,
      p1: "14",
      p2: "8",
    ),
    MoreElemPreset(
      chipLabel: "WAEC Dual ∥gms (Gap): |RS|=3, |QY|=2 → Find |PZ|=8 cm",
      thmMode: 2,
      variant: 0,
      p1: "3",
      p2: "2",
    ),
    MoreElemPreset(
      chipLabel: "Dual ∥gms (Reverse): Total |PY|=18, Gap |QX|=4 → |RS|=7 cm",
      thmMode: 2,
      variant: 2,
      p1: "18",
      p2: "4",
    ),

    // Mode 3: WAEC Parallel-Line Bend & Zig-Zag Riders
    MoreElemPreset(
      chipLabel: "Reflex Elbow Bend: 75° & 35° → Find Reflex x = 250°",
      thmMode: 3,
      variant: 0,
      p1: "75",
      p2: "35",
    ),
    MoreElemPreset(
      chipLabel: "WAEC Reflex Elbow: 62° & 312° → Find x = 110°",
      thmMode: 3,
      variant: 0,
      p1: "62",
      p2: "312",
    ),
    MoreElemPreset(
      chipLabel: "V-Trough Co-Interior Bend: 123° & 105° → Find y = 132°",
      thmMode: 3,
      variant: 1,
      p1: "123",
      p2: "105",
    ),
    MoreElemPreset(
      chipLabel: "WAEC 2-Bend Reflex Step: 43° & 290° → Find x = 153°",
      thmMode: 3,
      variant: 2,
      p1: "43",
      p2: "290",
    ),
    MoreElemPreset(
      chipLabel: "WAEC 3-Bend Multi-Zig-Zag: 50°, 86°, 64° → Find x = 100°",
      thmMode: 3,
      variant: 3,
      p1: "50",
      p2: "86",
      p3: "64",
    ),
    MoreElemPreset(
      chipLabel: "WAEC Parallel Fork: ∠ABE=105°, ∠CDB=48° → Find x = 123°",
      thmMode: 3,
      variant: 4,
      p1: "105",
      p2: "48",
    ),

    // Mode 4: Equal-Area Riders Between Parallels
    MoreElemPreset(
      chipLabel: "Equal-Area △s: Same Base PQ Between Parallels XZ ∥ PQ",
      thmMode: 4,
      variant: 0,
    ),
    MoreElemPreset(
      chipLabel: "Equal-Area (Subtract Shared △): XY ∥ QZ → △XYZ = △XYQ",
      thmMode: 4,
      variant: 1,
    ),
    MoreElemPreset(
      chipLabel: "Equal-Area (Add Shared △): XR ∥ PY → △XYZ = △RPZ",
      thmMode: 4,
      variant: 2,
    ),
    MoreElemPreset(
      chipLabel: "WAEC Rhombus Sub-∥gms: |XT|=|TS| → Area(RSMP) = Area(KXYP)",
      thmMode: 4,
      variant: 3,
    ),

    // Mode 5: Area-Height-Pythagoras Calculator
    MoreElemPreset(
      chipLabel: "Parallelogram Height: Area=96 cm², Base=8 cm → h=12 cm",
      thmMode: 5,
      variant: 0,
      p1: "96",
      p2: "8",
    ),
    MoreElemPreset(
      chipLabel: "Half-Area △ Inside ∥gm: Area(STUV)=82 cm² → △KST=41 cm²",
      thmMode: 5,
      variant: 1,
      p1: "82",
    ),
    MoreElemPreset(
      chipLabel: "WAEC Right-△ Height Bridge: |HQ|=10, |PQ|=6 → Area=48 cm²",
      thmMode: 5,
      variant: 2,
      p1: "10",
      p2: "6",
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
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|=|²|√|Δ|≡)');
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
          case '≡':
            out.write(' \\equiv ');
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
      List<MoreElemStep> steps,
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
  static MoreElemResult solve({
    required int thmMode,
    int variant = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
  }) {
    try {
      switch (thmMode) {
        case 0:
          return _solveFormalProofStudio(variant: variant);
        case 1:
          return _solveParallelogramInspector();
        case 2:
          return _solveDualParallelograms(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 3:
          return _solveParallelBendRiders(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 4:
          return _solveEqualAreaRiders(variant: variant);
        case 5:
          return _solveAreaHeightPythagoras(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        default:
          return MoreElemResult.error(
            thmMode: thmMode,
            variant: variant,
            message: 'Unknown More Elementary Theorems mode.',
          );
      }
    } catch (e) {
      return MoreElemResult.error(
        thmMode: thmMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: FORMAL PROOFS STUDIO (THEOREMS 7, 8, 9, 10, EXAMPLE 5 & WAEC #20)
  // ===========================================================================
  static MoreElemResult _solveFormalProofStudio({required int variant}) {
    if (variant == 0) {
      // THEOREM 7: Opposite sides & opposite angles of a parallelogram are equal (Fig. 14.7)
      // Explicitly fixes textbook gap by citing BOTH PQ ∥ SR (a1 = a2) AND PS ∥ QR (b1 = b2)!
      const double sx = 0.0, sy = 0.0;
      const double rx = 4.2, ry = 0.0;
      const double px = 1.0, py = 2.6;
      const double qx = 5.2, qy = 2.6;

      final double angPR = math.atan2(ry - py, rx - px);
      final double angPS = math.atan2(sy - py, sx - px);
      final double angRP = math.atan2(py - ry, px - rx);
      final double angRQ = math.atan2(qy - ry, qx - rx);

      const proof = MoreElemFormalProof(
        theoremTitle: 'Theorem 7: Opposite Sides & Opposite Angles of a Parallelogram',
        statementWords:
        'In any parallelogram: (a) the opposite sides are equal, (b) the opposite angles are equal, and (c) each diagonal bisects the parallelogram into two equal-area congruent triangles.',
        givenLaTeX: '\\text{Parallelogram } PQRS \\; (\\overline{PQ} \\parallel \\overline{SR} \\text{ and } \\overline{PS} \\parallel \\overline{QR})',
        toProveLaTeX: '(a)\\; |PQ|=|SR|, \\; |QR|=|PS| \\qquad (b)\\; \\hat{Q}=\\hat{S}, \\; \\hat{P}=\\hat{R}',
        constructionText: 'Draw diagonal PR joining vertices P and R to divide parallelogram PQRS into △PQR and △RSP.',
        proofRows: [
          MoreElemProofRow(statementLaTeX: 'a_1 = a_2', reasonText: 'Alternate interior angles (PQ ∥ SR, transversal PR — Z-Shape)', stepIndex: 3),
          MoreElemProofRow(statementLaTeX: 'b_1 = b_2', reasonText: 'Alternate interior angles (PS ∥ QR, transversal PR — second Z-Shape!)', stepIndex: 3),
          MoreElemProofRow(statementLaTeX: '|PR| = |PR|', reasonText: 'Common (shared) side of both △PQR and △RSP', stepIndex: 3),
          MoreElemProofRow(statementLaTeX: '\\therefore \\; \\triangle PQR \\equiv \\triangle RSP \\; (\\text{ASA})', reasonText: 'Two angles and the included common side PR match identically!', stepIndex: 4),
          MoreElemProofRow(statementLaTeX: '(a)\\; |PQ| = |SR| \\text{ and } |QR| = |PS|', reasonText: 'Corresponding sides of congruent triangles △PQR and △RSP', stepIndex: 5),
          MoreElemProofRow(statementLaTeX: '(b)\\; \\hat{Q} = \\hat{S}', reasonText: 'Corresponding angles of congruent triangles △PQR and △RSP', stepIndex: 5),
          MoreElemProofRow(statementLaTeX: '\\hat{P} = a_1 + b_2 = a_2 + b_1 = \\hat{R}', reasonText: 'Substitute a₁ = a₂ and b₂ = b₁ to prove ∠P = ∠R! Q.E.D.', stepIndex: 5),
        ],
      );

      final List<MoreElemStep> steps = const [
        MoreElemStep(
          stepNumber: 1,
          ruleUsed: 'Given & To Prove',
          title: 'Step 1: Recall the Definition of a Parallelogram (BOTH Opposite Pairs Parallel!)',
          description:
          '• **Given:** Parallelogram **\$PQRS\$** — which means **\$\\overline{PQ} \\parallel \\overline{SR}\$** (`>>`) AND **\$\\overline{PS} \\parallel \\overline{QR}\$** (`>`).\n'
              '• **To Prove:** (a) **\$|PQ| = |SR|\$** and **\$|QR| = |PS|\$**, and (b) **\$\\hat{Q} = \\hat{S}\$** and **\$\\hat{P} = \\hat{R}\$**!',
          mathLinesLaTeX: ['\\overline{PQ} \\parallel \\overline{SR} \\quad \\text{and} \\quad \\overline{PS} \\parallel \\overline{QR}'],
          isRuleRecall: true,
        ),
        MoreElemStep(
          stepNumber: 2,
          ruleUsed: 'Auxiliary Diagonal Construction',
          title: 'Step 2: Draw Diagonal \$\\overline{PR}\$ to Split \$PQRS\$ Into \$\\triangle PQR\$ and \$\\triangle RSP\$!',
          description:
          '• Drawing diagonal **\$\\overline{PR}\$** creates two triangles sharing **\$\\overline{PR}\$** as a transversal cutting BOTH pairs of parallel sides!',
          mathLinesLaTeX: ['\\text{Construction: Join diagonal } \\overline{PR}'],
        ),
        MoreElemStep(
          stepNumber: 3,
          ruleUsed: 'Two Z-Shapes + Common Side (Zero Skipped Reasons!)',
          title: 'Step 3: Identify BOTH Alternate-Angle Pairs (\$a_1 = a_2\$ and \$b_1 = b_2\$) + Common Side \$|PR|\$!',
          description:
          '• **Z-Shape 1 (using \$\\overline{PQ} \\parallel \\overline{SR}\$):** **\$a_1 = a_2\$** (alternate interior angles).\n'
              '• **Z-Shape 2 (using \$\\overline{PS} \\parallel \\overline{QR}\$):** **\$b_1 = b_2\$** (alternate interior angles — notice this uses the *second* parallel pair!).\n'
              '• **Included Side:** **\$|PR| = |PR|\$** (exact same shared diagonal!).',
          mathLinesLaTeX: [
            'a_1 = a_2 \\; (\\overline{PQ}\\parallel\\overline{SR}), \\quad b_1 = b_2 \\; (\\overline{PS}\\parallel\\overline{QR}), \\quad |PR|=|PR|',
          ],
        ),
        MoreElemStep(
          stepNumber: 4,
          ruleUsed: 'ASA Congruence + ½-Area Corollary',
          title: 'Step 4: Conclude \$\\triangle PQR \\equiv \\triangle RSP\$ (ASA) → Equal Areas Too!',
          description:
          '• Because two angles (**\$a\$** and **\$b\$**) and the side squeezed between them (**\$|PR|\$**) match, **\$\\triangle PQR \\equiv \\triangle RSP\$** (**ASA Congruence**).\n'
              '• **Bonus Corollary:** Congruent triangles have identical areas, so diagonal **\$\\overline{PR}\$** bisects parallelogram **\$PQRS\$** into two equal-area halves (**\$\\text{Area}(\\triangle PQR) = \\text{Area}(\\triangle RSP) = \\frac{1}{2}\\text{Area}(PQRS)\$**)!',
          mathLinesLaTeX: ['\\triangle PQR \\equiv \\triangle RSP \\; (\\text{ASA}) \\implies \\text{Area}(\\triangle PQR) = \\text{Area}(\\triangle RSP)'],
        ),
        MoreElemStep(
          stepNumber: 5,
          ruleUsed: 'Corresponding Parts & Angle Addition (Q.E.D.)',
          title: 'Step 5: Read Off Equal Opposite Sides & Prove BOTH Opposite Angle Pairs Match!',
          description:
          '• **(a) Corresponding Sides:** **\$|PQ| = |SR|\$** and **\$|QR| = |PS|\$** ✓.\n'
              '• **(b) Corresponding Angles:** **\$\\hat{Q} = \\hat{S}\$** directly from congruence! And at **\$P\$** and **\$R\$**: **\$\\hat{P} = a_1 + b_2 = a_2 + b_1 = \\hat{R}\$** ✓ (**Q.E.D.**)!',
          mathLinesLaTeX: [
            '|PQ| = |SR|, \\quad |QR| = |PS|, \\quad \\hat{Q} = \\hat{S}',
            '\\hat{P} = a_1 + b_2 = a_2 + b_1 = \\hat{R} \\quad (\\text{Q.E.D.})',
          ],
        ),
      ];

      const String hTex = '\\textbf{Theorem 7 Formal Proof: } \\text{Opposite Sides \\& Angles of a Parallelogram Are Equal}';
      return MoreElemResult(
        thmMode: 0,
        variant: 0,
        ruleRecallTitle: 'Theorem 7 — Two Z-Shapes + Common Diagonal Prove Everything!',
        ruleRecallBody: 'Using BOTH parallel pairs (**\$\\overline{PQ} \\parallel \\overline{SR}\$** and **\$\\overline{PS} \\parallel \\overline{QR}\$**) gives **ASA congruence** immediately!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Congruence Test': '\\triangle PQR \\equiv \\triangle RSP \\; (\\text{ASA})',
          'Proved (a)': '|PQ|=|SR|, \\; |QR|=|PS|',
          'Proved (b)': '\\hat{P}=\\hat{R}, \\; \\hat{Q}=\\hat{S}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; |PQ|=|SR|, \\; |QR|=|PS|, \\; \\hat{P}=\\hat{R}, \\; \\hat{Q}=\\hat{S} \\; (\\text{Q.E.D.})']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          fills: const [
            MoreElemFilledRegion(vertices: [(x: px, y: py), (x: qx, y: qy), (x: rx, y: ry)], stepIndex: 4, role: MoreElemLayerRole.highlightShape, activeOnSteps: [4]),
            MoreElemFilledRegion(vertices: [(x: px, y: py), (x: rx, y: ry), (x: sx, y: sy)], stepIndex: 4, role: MoreElemLayerRole.targetResult, activeOnSteps: [4]),
          ],
          points: const [
            MoreElemPoint(x: sx, y: sy, label: 'S', stepIndex: 1, labelDx: -14, labelDy: 14),
            MoreElemPoint(x: rx, y: ry, label: 'R', stepIndex: 1, labelDx: 14, labelDy: 14),
            MoreElemPoint(x: qx, y: qy, label: 'Q', stepIndex: 1, labelDx: 14, labelDy: -14),
            MoreElemPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: -14, labelDy: -14),
          ],
          lines: const [
            MoreElemLine(x1: sx, y1: sy, x2: rx, y2: ry, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2, activeOnSteps: [3, 5]),
            MoreElemLine(x1: px, y1: py, x2: qx, y2: qy, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2, activeOnSteps: [3, 5]),
            MoreElemLine(x1: sx, y1: sy, x2: px, y2: py, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1, activeOnSteps: [3, 5]),
            MoreElemLine(x1: rx, y1: ry, x2: qx, y2: qy, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1, activeOnSteps: [3, 5]),
            MoreElemLine(x1: px, y1: py, x2: rx, y2: ry, stepIndex: 2, role: MoreElemLayerRole.auxiliaryLine, isDashed: true, midLabel: 'Diag PR', activeOnSteps: [2, 3, 4]),
          ],
          arcs: [
            MoreElemArc(cx: px, cy: py, radius: 0.75, startAngleRad: angPR, sweepAngleRad: -angPR, stepIndex: 3, role: MoreElemLayerRole.highlightShape, label: 'a₁', activeOnSteps: const [3, 5]),
            MoreElemArc(cx: rx, cy: ry, radius: 0.75, startAngleRad: angRP, sweepAngleRad: math.pi - angRP, stepIndex: 3, role: MoreElemLayerRole.highlightShape, label: 'a₂', activeOnSteps: const [3, 5]),
            MoreElemArc(cx: px, cy: py, radius: 0.65, startAngleRad: angPS, sweepAngleRad: angPR - angPS, stepIndex: 3, role: MoreElemLayerRole.targetResult, isDoubleArc: true, label: 'b₂', activeOnSteps: const [3, 5]),
            MoreElemArc(cx: rx, cy: ry, radius: 0.65, startAngleRad: angRQ, sweepAngleRad: angRP - angRQ, stepIndex: 3, role: MoreElemLayerRole.targetResult, isDoubleArc: true, label: 'b₁', activeOnSteps: const [3, 5]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\triangle PQR \\equiv \\triangle RSP \\; (\\text{ASA}) \\implies \\text{Opposite sides \\& angles equal!}',
          card1Title: 'Z-Shapes',
          card1LaTeX: 'a_1=a_2, \\; b_1=b_2',
          card2Title: 'Congruence',
          card2LaTeX: '\\mathbf{\\text{ASA}}',
          card3Title: 'Corollary',
          card3LaTeX: '\\triangle = \\frac{1}{2}\\parallel\\text{gm}',
          bottomSummaryLaTeX: '\\therefore \\; |PQ|=|SR|, \\; |QR|=|PS|, \\; \\hat{P}=\\hat{R}, \\; \\hat{Q}=\\hat{S} \\; (\\text{Q.E.D.})',
        ),
      );
    } else if (variant == 1) {
      // THEOREM 8: The diagonals of a parallelogram bisect each other (Fig. 14.8)
      const double sx = 0.0, sy = 0.0;
      const double rx = 4.2, ry = 0.0;
      const double px = 1.2, py = 2.6;
      const double qx = 5.4, qy = 2.6;
      const double xx = (px + rx) / 2.0, xy = (py + ry) / 2.0;

      final double angPR = math.atan2(ry - py, rx - px);
      final double angQS = math.atan2(sy - qy, sx - qx);
      final double angRP = math.atan2(py - ry, px - rx);
      final double angSQ = math.atan2(qy - sy, qx - sx);

      const proof = MoreElemFormalProof(
        theoremTitle: 'Theorem 8: Diagonals of a Parallelogram Bisect Each Other',
        statementWords: 'The diagonals of any parallelogram bisect each other at their point of intersection.',
        givenLaTeX: '\\text{Parallelogram } PQRS \\text{ with diagonals } \\overline{PR} \\text{ and } \\overline{QS} \\text{ intersecting at } X',
        toProveLaTeX: '|PX| = |XR| \\quad \\text{and} \\quad |QX| = |XS|',
        constructionText: 'No extra construction line needed — both diagonals PR and QS are given intersecting at X.',
        proofRows: [
          MoreElemProofRow(statementLaTeX: 'a_1 = a_2 \\; (\\hat{QPX} = \\hat{SRX})', reasonText: 'Alternate interior angles (PQ ∥ SR, transversal PR — Z-Shape)', stepIndex: 2),
          MoreElemProofRow(statementLaTeX: 'b_1 = b_2 \\; (\\hat{PQX} = \\hat{RSX})', reasonText: 'Alternate interior angles (PQ ∥ SR, transversal QS — Z-Shape)', stepIndex: 2),
          MoreElemProofRow(statementLaTeX: '|PQ| = |RS|', reasonText: 'Opposite sides of parallelogram PQRS are equal (Theorem 7)', stepIndex: 2),
          MoreElemProofRow(statementLaTeX: '\\therefore \\; \\triangle PXQ \\equiv \\triangle RXS \\; (\\text{ASA})', reasonText: 'Two angles and the included side match identically!', stepIndex: 3),
          MoreElemProofRow(statementLaTeX: '\\therefore \\; |PX| = |XR| \\text{ and } |QX| = |XS|', reasonText: 'Corresponding sides of congruent △PXQ and △RXS! Q.E.D.', stepIndex: 4),
        ],
      );

      final List<MoreElemStep> steps = const [
        MoreElemStep(
          stepNumber: 1,
          ruleUsed: 'Given & Focus Triangles',
          title: 'Step 1: Focus on Top Triangle \$\\triangle PXQ\$ & Bottom Triangle \$\\triangle RXS\$!',
          description:
          '• Diagonals **\$\\overline{PR}\$** and **\$\\overline{QS}\$** cross at **\$X\$**, forming four triangles.\n'
              '• Comparing top **\$\\triangle PXQ\$** and bottom **\$\\triangle RXS\$** directly puts all 4 half-diagonals (**\$PX, XR, QX, XS\$**) into corresponding positions!',
          mathLinesLaTeX: ['\\text{To Prove: } |PX| = |XR| \\quad \\text{and} \\quad |QX| = |XS|'],
          isRuleRecall: true,
        ),
        MoreElemStep(
          stepNumber: 2,
          ruleUsed: 'Alternate Angles (Z-Shapes) + Theorem 7',
          title: 'Step 2: Match Two Angle Pairs (\$a_1 = a_2\$, \$b_1 = b_2\$) & Included Equal Sides (\$|PQ| = |RS|\$)!',
          description:
          '• Because **\$\\overline{PQ} \\parallel \\overline{SR}\$**, diagonal **\$PR\$** gives **\$a_1 = a_2\$** (Z-shape) and diagonal **\$QS\$** gives **\$b_1 = b_2\$** (Z-shape).\n'
              '• By **Theorem 7**, opposite sides of a parallelogram are equal: **\$|PQ| = |RS|\$** (single ticks **`|`**)!',
          mathLinesLaTeX: ['a_1 = a_2 \\; (\\text{Alt.}), \\quad b_1 = b_2 \\; (\\text{Alt.}), \\quad |PQ| = |RS| \\; (\\text{Thm 7})'],
        ),
        MoreElemStep(
          stepNumber: 3,
          ruleUsed: 'ASA Congruence',
          title: 'Step 3: Conclude \$\\triangle PXQ \\equiv \\triangle RXS\$ (ASA Congruence)!',
          description:
          '• Side **\$|PQ|\$** lies directly *between* angles **\$a_1, b_1\$** and side **\$|RS|\$** lies directly *between* **\$a_2, b_2\$** → **ASA Congruence**!',
          mathLinesLaTeX: ['\\therefore \\; \\triangle PXQ \\equiv \\triangle RXS \\quad (\\text{ASA})'],
        ),
        MoreElemStep(
          stepNumber: 4,
          ruleUsed: 'Corresponding Sides (Q.E.D.)',
          title: 'Step 4: Read Off Equal Corresponding Half-Diagonals → \$|PX| = |XR|\$ & \$|QX| = |XS|\$!',
          description:
          '• Matching sides opposite equal angles in congruent triangles give **\$|PX| = |XR|\$** and **\$|QX| = |XS|\$** — proving both diagonals cut each other exactly in half ✓ (**Q.E.D.**)!',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{|PX| = |XR|} \\quad \\text{and} \\quad \\mathbf{|QX| = |XS|} \\quad (\\text{Q.E.D.})'],
        ),
      ];

      const String hTex = '\\textbf{Theorem 8 Formal Proof: } \\text{Diagonals of a Parallelogram Bisect Each Other}';
      return MoreElemResult(
        thmMode: 0,
        variant: 1,
        ruleRecallTitle: 'Theorem 8 — Top & Bottom Triangles Are Congruent by ASA!',
        ruleRecallBody: 'Using **\$\\overline{PQ} \\parallel \\overline{SR}\$** and **\$|PQ| = |RS|\$** locks **\$\\triangle PXQ \\equiv \\triangle RXS\$ (ASA)**!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Congruent Pair': '\\triangle PXQ \\equiv \\triangle RXS \\; (\\text{ASA})',
          'Proved Result': '|PX| = |XR|, \\quad |QX| = |XS|',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; |PX| = |XR| \\text{ and } |QX| = |XS| \\; (\\text{Q.E.D.})']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          fills: const [
            MoreElemFilledRegion(vertices: [(x: px, y: py), (x: qx, y: qy), (x: xx, y: xy)], stepIndex: 3, role: MoreElemLayerRole.highlightShape, activeOnSteps: [3]),
            MoreElemFilledRegion(vertices: [(x: rx, y: ry), (x: sx, y: sy), (x: xx, y: xy)], stepIndex: 3, role: MoreElemLayerRole.targetResult, activeOnSteps: [3]),
          ],
          points: const [
            MoreElemPoint(x: sx, y: sy, label: 'S', stepIndex: 1, labelDx: -14, labelDy: 14),
            MoreElemPoint(x: rx, y: ry, label: 'R', stepIndex: 1, labelDx: 14, labelDy: 14),
            MoreElemPoint(x: qx, y: qy, label: 'Q', stepIndex: 1, labelDx: 14, labelDy: -14),
            MoreElemPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: -14, labelDy: -14),
            MoreElemPoint(x: xx, y: xy, label: 'X', stepIndex: 1, labelDx: -16, labelDy: 2, isHighlight: true),
          ],
          lines: const [
            MoreElemLine(x1: sx, y1: sy, x2: rx, y2: ry, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1, equalTickMarks: 1, activeOnSteps: [2]),
            MoreElemLine(x1: px, y1: py, x2: qx, y2: qy, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1, equalTickMarks: 1, activeOnSteps: [2]),
            MoreElemLine(x1: sx, y1: sy, x2: px, y2: py, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: rx, y1: ry, x2: qx, y2: qy, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: px, y1: py, x2: rx, y2: ry, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, activeOnSteps: [2, 4]),
            MoreElemLine(x1: qx, y1: qy, x2: sx, y2: sy, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, activeOnSteps: [2, 4]),
          ],
          arcs: [
            MoreElemArc(cx: px, cy: py, radius: 0.72, startAngleRad: angPR, sweepAngleRad: -angPR, stepIndex: 2, role: MoreElemLayerRole.highlightShape, label: 'a₁', activeOnSteps: const [2]),
            MoreElemArc(cx: rx, cy: ry, radius: 0.72, startAngleRad: angRP, sweepAngleRad: math.pi - angRP, stepIndex: 2, role: MoreElemLayerRole.highlightShape, label: 'a₂', activeOnSteps: const [2]),
            MoreElemArc(cx: qx, cy: qy, radius: 0.72, startAngleRad: math.pi, sweepAngleRad: angQS + math.pi, stepIndex: 2, role: MoreElemLayerRole.targetResult, isDoubleArc: true, label: 'b₁', activeOnSteps: const [2]),
            MoreElemArc(cx: sx, cy: sy, radius: 0.72, startAngleRad: 0, sweepAngleRad: angSQ, stepIndex: 2, role: MoreElemLayerRole.targetResult, isDoubleArc: true, label: 'b₂', activeOnSteps: const [2]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\triangle PXQ \\equiv \\triangle RXS \\; (\\text{ASA}) \\implies |PX|=|XR|, \\; |QX|=|XS|',
          card1Title: 'Z-Shapes',
          card1LaTeX: 'a_1=a_2, \\; b_1=b_2',
          card2Title: 'Congruence',
          card2LaTeX: '\\mathbf{\\text{ASA}}',
          card3Title: 'Midpoint X',
          card3LaTeX: '|PX|=|XR|',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{|PX| = |XR|} \\quad \\text{and} \\quad \\mathbf{|QX| = |XS|} \\; (\\text{Q.E.D.})',
        ),
      );
    } else if (variant == 2) {
      // THEOREM 9: Parallelograms on the same base & between the same parallels are equal in area (Fig. 14.9)
      // EXPLICITLY FIXES the textbook subtraction slip by subtracting congruent △YQR & △XPS from outer trapezium PYRS!
      const double sx = 1.6, sy = 0.0;
      const double rx = 3.6, ry = 0.0; // Base |SR| = 2.0
      const double px = 0.0, py = 2.6;
      const double qx = 2.0, qy = 2.6; // PQRS has |PQ| = 2.0
      const double xx = 3.2, xy = 2.6;
      const double yx = 5.2, yy = 2.6; // XYRS has |XY| = 2.0

      const proof = MoreElemFormalProof(
        theoremTitle: 'Theorem 9: Parallelograms on the Same Base & Between Same Parallels',
        statementWords:
        'Parallelograms on the same base and between the same parallel lines are equal in area.',
        givenLaTeX: '\\text{Parallelograms } PQRS \\text{ and } XYRS \\text{ on common base } \\overline{RS} \\text{ between parallels } \\overline{PY} \\parallel \\overline{SR}',
        toProveLaTeX: '\\text{Area}(PQRS) = \\text{Area}(XYRS)',
        constructionText: 'No extra line needed — notice both parallelograms sit inside the same outer trapezium PYRS!',
        proofRows: [
          MoreElemProofRow(statementLaTeX: 'a_1 = a_2 \\; (\\hat{XPS} = \\hat{YQR})', reasonText: 'Corresponding angles (PS ∥ QR, transversal PY — F-Shape)', stepIndex: 2),
          MoreElemProofRow(statementLaTeX: 'd_1 = d_2 \\; (\\hat{PXS} = \\hat{QYR})', reasonText: 'Corresponding angles (XS ∥ YR, transversal PY — F-Shape)', stepIndex: 2),
          MoreElemProofRow(statementLaTeX: '|PS| = |QR|', reasonText: 'Opposite sides of parallelogram PQRS are equal (Theorem 7)', stepIndex: 2),
          MoreElemProofRow(statementLaTeX: '\\therefore \\; \\triangle XPS \\equiv \\triangle YQR \\; (\\text{AAS})', reasonText: 'Two angles & corresponding non-included side match → Equal Area!', stepIndex: 3),
          MoreElemProofRow(statementLaTeX: '\\text{Area}(PYRS) - \\text{Area}(\\triangle YQR) = \\text{Area}(PQRS)', reasonText: 'Removing right triangle △YQR from outer trapezium PYRS leaves PQRS!', stepIndex: 4),
          MoreElemProofRow(statementLaTeX: '\\text{Area}(PYRS) - \\text{Area}(\\triangle XPS) = \\text{Area}(XYRS)', reasonText: 'Removing left triangle △XPS from the SAME trapezium PYRS leaves XYRS!', stepIndex: 4),
          MoreElemProofRow(statementLaTeX: '\\therefore \\; \\text{Area}(PQRS) = \\text{Area}(XYRS)', reasonText: 'Subtracting equal areas from the same trapezium leaves equal areas! Q.E.D.', stepIndex: 4),
        ],
      );

      final List<MoreElemStep> steps = const [
        MoreElemStep(
          stepNumber: 1,
          ruleUsed: 'Given & Outer Trapezium Vision',
          title: 'Step 1: Spot Both Parallelograms (\$PQRS\$ & \$XYRS\$) Inside Outer Trapezium \$PYRS\$!',
          description:
          '• Both parallelograms stand on the **EXACT SAME base \$\\overline{RS}\$** and reach the **EXACT SAME top parallel line \$\\overline{PY} \\parallel \\overline{SR}\$**.\n'
              '• Notice that the ENTIRE outer shape **\$PYRS\$** is a single trapezium containing BOTH parallelograms!',
          mathLinesLaTeX: ['\\text{Common Base: } \\overline{RS}, \\qquad \\text{Same Parallels: } \\overline{PY} \\parallel \\overline{SR}'],
          isRuleRecall: true,
        ),
        MoreElemStep(
          stepNumber: 2,
          ruleUsed: 'Two F-Shapes + Opposite Sides Equal',
          title: 'Step 2: Compare Left Side-Triangle \$\\triangle XPS\$ & Right Side-Triangle \$\\triangle YQR\$!',
          description:
          '• **F-Shape 1 (\$\\overline{PS} \\parallel \\overline{QR}\$):** **\$a_1 = a_2\$** (corresponding angles).\n'
              '• **F-Shape 2 (\$\\overline{XS} \\parallel \\overline{YR}\$):** **\$d_1 = d_2\$** (corresponding angles).\n'
              '• **Equal Sides:** **\$|PS| = |QR|\$** (opposite sides of parallelogram **\$PQRS\$**)!',
          mathLinesLaTeX: ['a_1 = a_2 \\; (\\text{Corr.}), \\quad d_1 = d_2 \\; (\\text{Corr.}), \\quad |PS| = |QR|'],
        ),
        MoreElemStep(
          stepNumber: 3,
          ruleUsed: 'AAS Congruence → Equal Triangle Areas',
          title: 'Step 3: Prove \$\\triangle XPS \\equiv \\triangle YQR\$ (AAS) → Therefore \$\\text{Area}(\\triangle XPS) = \\text{Area}(\\triangle YQR)\$!',
          description:
          '• By **AAS Congruence**, the two outer side-triangles are identical copies — so they have the **exact same area**!',
          mathLinesLaTeX: ['\\triangle XPS \\equiv \\triangle YQR \\; (\\text{AAS}) \\implies \\text{Area}(\\triangle XPS) = \\text{Area}(\\triangle YQR)'],
        ),
        MoreElemStep(
          stepNumber: 4,
          ruleUsed: 'Subtract Equal Triangles From Outer Trapezium PYRS! (Q.E.D.)',
          title: 'Step 4: Subtract Each Equal Triangle From Outer Trapezium \$PYRS\$!',
          description:
          '• **Take outer trapezium \$PYRS\$ and chop off \$\\triangle YQR\$** → you are left with **parallelogram \$PQRS\$**!\n'
              '• **Take the SAME trapezium \$PYRS\$ and chop off \$\\triangle XPS\$** → you are left with **parallelogram \$XYRS\$**!\n'
              '• Because we subtracted **equal areas** from the **exact same whole**, **\$\\text{Area}(PQRS) = \\text{Area}(XYRS)\$** ✓ (**Q.E.D.**)! *(This works whether the parallelograms overlap OR stay separate!)*',
          mathLinesLaTeX: [
            '\\text{Area}(PQRS) = \\text{Area}(PYRS) - \\text{Area}(\\triangle YQR)',
            '\\text{Area}(XYRS) = \\text{Area}(PYRS) - \\text{Area}(\\triangle XPS)',
            '\\therefore \\; \\mathbf{\\text{Area}(PQRS) = \\text{Area}(XYRS)} \\quad (\\text{Q.E.D.})',
          ],
        ),
      ];

      const String hTex = '\\textbf{Theorem 9 Formal Proof: } \\text{Area}(PQRS) = \\text{Area}(XYRS)';
      return MoreElemResult(
        thmMode: 0,
        variant: 2,
        ruleRecallTitle: 'Theorem 9 — Clean Trapezium-Subtraction Proof (Zero Confusion!)',
        ruleRecallBody: 'Start with the whole outer trapezium **\$PYRS\$**: removing **\$\\triangle YQR\$** leaves **\$PQRS\$**, while removing congruent **\$\\triangle XPS\$** leaves **\$XYRS\$**!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Congruent Side △s': '\\triangle XPS \\equiv \\triangle YQR \\; (\\text{AAS})',
          'Proved Result': '\\mathbf{\\text{Area}(PQRS) = \\text{Area}(XYRS)}',
          'Intuitive Check': '\\text{Same base } b \\times \\text{same height } h',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\text{Area}(PQRS) = \\text{Area}(XYRS)} \\; (\\text{Q.E.D.})']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          fills: const [
            MoreElemFilledRegion(vertices: [(x: px, y: py), (x: xx, y: xy), (x: sx, y: sy)], stepIndex: 3, role: MoreElemLayerRole.highlightShape, activeOnSteps: [3, 4]),
            MoreElemFilledRegion(vertices: [(x: qx, y: qy), (x: yx, y: yy), (x: rx, y: ry)], stepIndex: 3, role: MoreElemLayerRole.targetResult, activeOnSteps: [3, 4]),
          ],
          points: const [
            MoreElemPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: qx, y: qy, label: 'Q', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: xx, y: xy, label: 'X', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: yx, y: yy, label: 'Y', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: sx, y: sy, label: 'S', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            MoreElemPoint(x: rx, y: ry, label: 'R', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
          ],
          lines: const [
            // Top & bottom parallel rails
            MoreElemLine(x1: -0.6, y1: py, x2: 5.8, y2: py, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, parallelChevrons: 1),
            MoreElemLine(x1: -0.6, y1: sy, x2: 5.8, y2: sy, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, parallelChevrons: 1),
            // Common base SR
            MoreElemLine(x1: sx, y1: sy, x2: rx, y2: ry, stepIndex: 1, role: MoreElemLayerRole.targetResult, midLabel: 'Common Base SR', labelOffsetY: 16),
            // Parallelogram PQRS sides
            MoreElemLine(x1: px, y1: py, x2: sx, y2: sy, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2, activeOnSteps: [2, 3]),
            MoreElemLine(x1: qx, y1: qy, x2: rx, y2: ry, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2, activeOnSteps: [2, 3]),
            // Parallelogram XYRS sides
            MoreElemLine(x1: xx, y1: xy, x2: sx, y2: sy, stepIndex: 1, role: MoreElemLayerRole.highlightShape, parallelChevrons: 3, activeOnSteps: [2, 3]),
            MoreElemLine(x1: yx, y1: yy, x2: rx, y2: ry, stepIndex: 1, role: MoreElemLayerRole.highlightShape, parallelChevrons: 3, activeOnSteps: [2, 3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Area}(PYRS) - \\triangle YQR = \\text{Area}(PYRS) - \\triangle XPS',
          card1Title: 'Congruent △s',
          card1LaTeX: '\\triangle XPS \\equiv \\triangle YQR',
          card2Title: 'Test Used',
          card2LaTeX: '\\mathbf{\\text{AAS}}',
          card3Title: 'Proved',
          card3LaTeX: '\\text{Area } PQRS = XYRS',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Area}(PQRS) = \\text{Area}(XYRS)} \\; (\\text{Q.E.D.})',
        ),
      );
    } else if (variant == 3) {
      // THEOREM 10: Triangles on the same base & between the same parallels are equal in area (Fig. 14.10)
      // EXPLICITLY FIXES textbook typo `Draw SP Δ RQ` -> crisp `SP ∥ RQ` and `RY ∥ SX`!
      const double sx = 1.6, sy = 0.0;
      const double rx = 3.6, ry = 0.0;
      const double px = 0.0, py = 2.6;
      const double qx = 2.0, qy = 2.6;
      const double xx = 3.6, xy = 2.6;
      const double yx = 5.6, yy = 2.6;

      const proof = MoreElemFormalProof(
        theoremTitle: 'Theorem 10: Triangles on the Same Base & Between Same Parallels',
        statementWords:
        'Triangles standing on the same base and lying between the same pair of parallel lines are equal in area.',
        givenLaTeX: '\\triangle QRS \\text{ and } \\triangle XRS \\text{ on common base } \\overline{RS} \\text{ between parallels } \\overline{QX} \\parallel \\overline{SR}',
        toProveLaTeX: '\\text{Area}(\\triangle QRS) = \\text{Area}(\\triangle XRS)',
        constructionText:
        'Draw SP ∥ RQ (meeting QX extended at P) and draw RY ∥ SX (meeting QX extended at Y) to complete parallelograms PQRS and XYRS.',
        proofRows: [
          MoreElemProofRow(statementLaTeX: '\\text{Area}(\\triangle QRS) = \\frac{1}{2}\\text{Area}(\\parallel\\text{gm } PQRS)', reasonText: 'Diagonal QS bisects parallelogram PQRS into two equal triangles (Theorem 7)', stepIndex: 3),
          MoreElemProofRow(statementLaTeX: '\\text{Area}(\\parallel\\text{gm } PQRS) = \\text{Area}(\\parallel\\text{gm } XYRS)', reasonText: 'Both parallelograms share base RS between the same parallels PY ∥ SR (Theorem 9)', stepIndex: 3),
          MoreElemProofRow(statementLaTeX: '\\text{Area}(\\triangle XRS) = \\frac{1}{2}\\text{Area}(\\parallel\\text{gm } XYRS)', reasonText: 'Diagonal XR bisects parallelogram XYRS into two equal triangles (Theorem 7)', stepIndex: 4),
          MoreElemProofRow(statementLaTeX: '\\therefore \\; \\text{Area}(\\triangle QRS) = \\text{Area}(\\triangle XRS)', reasonText: 'Halves of equal areas are equal! Q.E.D.', stepIndex: 4),
        ],
      );

      final List<MoreElemStep> steps = const [
        MoreElemStep(
          stepNumber: 1,
          ruleUsed: 'Given & To Prove',
          title: 'Step 1: Identify Both Triangles (\$\\triangle QRS\$ & \$\\triangle XRS\$) Sharing Base \$\\overline{RS}\$!',
          description:
          '• Both **\$\\triangle QRS\$** and **\$\\triangle XRS\$** stand on base **\$\\overline{RS}\$**, and their tips **\$Q\$** and **\$X\$** sit on the same top line parallel to **\$\\overline{RS}\$**.',
          mathLinesLaTeX: ['\\text{To Prove: } \\text{Area}(\\triangle QRS) = \\text{Area}(\\triangle XRS)'],
          isRuleRecall: true,
        ),
        MoreElemStep(
          stepNumber: 2,
          ruleUsed: 'Complete Two Parallelograms (Clean Parallel Notation!)',
          title: 'Step 2: Draw \$\\overline{SP} \\parallel \\overline{RQ}\$ & \$\\overline{RY} \\parallel \\overline{SX}\$ to Complete Parallelograms \$PQRS\$ & \$XYRS\$!',
          description:
          '• **Why complete parallelograms?** Because we ALREADY proved **Theorem 9** for parallelograms!\n'
              '• Drawing **\$\\overline{SP} \\parallel \\overline{RQ}\$** creates parallelogram **\$PQRS\$** around **\$\\triangle QRS\$**, and drawing **\$\\overline{RY} \\parallel \\overline{SX}\$** creates parallelogram **\$XYRS\$** around **\$\\triangle XRS\$**!',
          mathLinesLaTeX: ['\\overline{SP} \\parallel \\overline{RQ} \\; (\\parallel\\text{gm } PQRS), \\qquad \\overline{RY} \\parallel \\overline{SX} \\; (\\parallel\\text{gm } XYRS)'],
        ),
        MoreElemStep(
          stepNumber: 3,
          ruleUsed: 'Link Theorem 7 (Half-Area) + Theorem 9 (Equal ∥gms)',
          title: 'Step 3: Show \$\\triangle QRS = \\frac{1}{2}PQRS = \\frac{1}{2}XYRS\$!',
          description:
          '• Diagonal **\$QS\$** cuts parallelogram **\$PQRS\$** in half (**Theorem 7**): **\$\\triangle QRS = \\frac{1}{2}PQRS\$**.\n'
              '• By **Theorem 9**, **\$\\text{Area}(PQRS) = \\text{Area}(XYRS)\$** (same base **\$RS\$**, same parallels **\$PY \\parallel SR\$**)!',
          mathLinesLaTeX: ['\\text{Area}(\\triangle QRS) = \\frac{1}{2}\\text{Area}(PQRS) = \\frac{1}{2}\\text{Area}(XYRS)'],
        ),
        MoreElemStep(
          stepNumber: 4,
          ruleUsed: 'Conclude Equal Triangle Areas (Q.E.D.)',
          title: 'Step 4: Since Diagonal \$XR\$ Halves \$XYRS\$ Into \$\\triangle XRS\$, Conclude \$\\triangle QRS = \\triangle XRS\$!',
          description:
          '• **\$\\frac{1}{2}\\text{Area}(XYRS) = \\text{Area}(\\triangle XRS)\$** → therefore **\$\\text{Area}(\\triangle QRS) = \\text{Area}(\\triangle XRS)\$** ✓ (**Q.E.D.**)!',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\text{Area}(\\triangle QRS) = \\text{Area}(\\triangle XRS)} \\quad (\\text{Q.E.D.})'],
        ),
      ];

      const String hTex = '\\textbf{Theorem 10 Formal Proof: } \\text{Area}(\\triangle QRS) = \\text{Area}(\\triangle XRS)';
      return MoreElemResult(
        thmMode: 0,
        variant: 3,
        ruleRecallTitle: 'Theorem 10 — Built Directly on Theorem 7 & Theorem 9!',
        ruleRecallBody: 'Complete each triangle into a parallelogram on the same base **\$RS\$**, apply **Theorem 9**, and take half of each!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Key Construction': '\\overline{SP}\\parallel\\overline{RQ} \\text{ and } \\overline{RY}\\parallel\\overline{SX}',
          'Chain': '\\triangle QRS = \\frac{1}{2}PQRS = \\frac{1}{2}XYRS = \\triangle XRS',
          'Proved Result': '\\mathbf{\\text{Area}(\\triangle QRS) = \\text{Area}(\\triangle XRS)}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\text{Area}(\\triangle QRS) = \\text{Area}(\\triangle XRS)} \\; (\\text{Q.E.D.})']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          fills: const [
            MoreElemFilledRegion(vertices: [(x: qx, y: qy), (x: rx, y: ry), (x: sx, y: sy)], stepIndex: 1, role: MoreElemLayerRole.highlightShape, activeOnSteps: [1, 3, 4]),
            MoreElemFilledRegion(vertices: [(x: xx, y: xy), (x: rx, y: ry), (x: sx, y: sy)], stepIndex: 1, role: MoreElemLayerRole.targetResult, activeOnSteps: [1, 4]),
          ],
          points: const [
            MoreElemPoint(x: px, y: py, label: 'P', stepIndex: 2, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: qx, y: qy, label: 'Q', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: xx, y: xy, label: 'X', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: yx, y: yy, label: 'Y', stepIndex: 2, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: sx, y: sy, label: 'S', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            MoreElemPoint(x: rx, y: ry, label: 'R', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
          ],
          lines: const [
            MoreElemLine(x1: -0.5, y1: py, x2: 6.1, y2: py, stepIndex: 1, role: MoreElemLayerRole.guideline, parallelChevrons: 1),
            MoreElemLine(x1: -0.5, y1: sy, x2: 6.1, y2: sy, stepIndex: 1, role: MoreElemLayerRole.guideline, parallelChevrons: 1),
            MoreElemLine(x1: sx, y1: sy, x2: rx, y2: ry, stepIndex: 1, role: MoreElemLayerRole.targetResult, midLabel: 'Common Base SR', labelOffsetY: 16),
            // Original △QRS & △XRS
            MoreElemLine(x1: qx, y1: qy, x2: sx, y2: sy, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: qx, y1: qy, x2: rx, y2: ry, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2),
            MoreElemLine(x1: xx, y1: xy, x2: sx, y2: sy, stepIndex: 1, role: MoreElemLayerRole.highlightShape, parallelChevrons: 3),
            MoreElemLine(x1: xx, y1: xy, x2: rx, y2: ry, stepIndex: 1, role: MoreElemLayerRole.highlightShape),
            // Auxiliary parallel sides at Step 2!
            MoreElemLine(x1: px, y1: py, x2: sx, y2: sy, stepIndex: 2, role: MoreElemLayerRole.auxiliaryLine, isDashed: true, parallelChevrons: 2, activeOnSteps: [2, 3]),
            MoreElemLine(x1: yx, y1: yy, x2: rx, y2: ry, stepIndex: 2, role: MoreElemLayerRole.auxiliaryLine, isDashed: true, parallelChevrons: 3, activeOnSteps: [2, 4]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\triangle QRS = \\frac{1}{2}PQRS = \\frac{1}{2}XYRS = \\triangle XRS',
          card1Title: 'Parallelograms',
          card1LaTeX: 'PQRS = XYRS',
          card2Title: 'Each Triangle',
          card2LaTeX: '\\frac{1}{2} \\text{ of } \\parallel\\text{gm}',
          card3Title: 'Proved',
          card3LaTeX: '\\triangle QRS = \\triangle XRS',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Area}(\\triangle QRS) = \\text{Area}(\\triangle XRS)} \\; (\\text{Q.E.D.})',
        ),
      );
    } else if (variant == 4) {
      // EXAMPLE 5 (Fig. 14.15): Prove Area(△VXY) = ½ Area(VXYZ) — Zero Skipped SAS Congruence Proof!
      const double zx = 0.0, zy = 0.0;
      const double vx = 3.8, vy = 0.0;
      const double yx = 1.0, yy = 2.6;
      const double xx = 4.8, xy = 2.6;

      final double angYV = math.atan2(vy - yy, vx - yx);
      final double angYZ = math.atan2(zy - yy, zx - yx);
      final double angVY = math.atan2(yy - vy, yx - vx);
      final double angVX = math.atan2(xy - vy, xx - vx);

      const proof = MoreElemFormalProof(
        theoremTitle: 'Diagonal Halves Parallelogram Area (Complete SAS Proof)',
        statementWords: 'In parallelogram VXYZ, prove that the area of △VXY is half the area of parallelogram VXYZ.',
        givenLaTeX: '\\text{Parallelogram } VXYZ \\text{ with diagonal } \\overline{VY}',
        toProveLaTeX: '\\text{Area}(\\triangle VXY) = \\frac{1}{2}\\text{Area}(VXYZ)',
        constructionText: 'Diagonal VY divides parallelogram VXYZ into △VYZ and △YVX.',
        proofRows: [
          MoreElemProofRow(statementLaTeX: '|VX| = |ZY| \\text{ and } |XY| = |VZ|', reasonText: 'Opposite sides of parallelogram VXYZ are equal (Theorem 7)', stepIndex: 1),
          MoreElemProofRow(statementLaTeX: 'a_1 = a_2 \\; (\\hat{ZYV} = \\hat{XVY})', reasonText: 'Alternate interior angles (ZY ∥ VX, transversal VY — Z-Shape)', stepIndex: 2),
          MoreElemProofRow(statementLaTeX: '|VY| = |VY|', reasonText: 'Common (shared) diagonal of both △VYZ and △YVX', stepIndex: 2),
          MoreElemProofRow(statementLaTeX: '\\therefore \\; \\triangle VYZ \\equiv \\triangle YVX \\; (\\text{SAS or SSS})', reasonText: 'All 3 conditions verified explicitly → Equal Areas!', stepIndex: 3),
          MoreElemProofRow(statementLaTeX: '\\text{Area}(VXYZ) = \\text{Area}(\\triangle VYZ) + \\text{Area}(\\triangle VXY) = 2\\,\\text{Area}(\\triangle VXY)', reasonText: 'Replace Area(△VYZ) with equal Area(△VXY)', stepIndex: 4),
          MoreElemProofRow(statementLaTeX: '\\therefore \\; \\text{Area}(\\triangle VXY) = \\frac{1}{2}\\text{Area}(VXYZ)', reasonText: 'Divide both sides by 2! Q.E.D.', stepIndex: 4),
        ],
      );

      final List<MoreElemStep> steps = const [
        MoreElemStep(
          stepNumber: 1,
          ruleUsed: 'Opposite Sides of Parallelogram (Theorem 7)',
          title: 'Step 1: List Both Equal Opposite-Side Pairs of Parallelogram \$VXYZ\$',
          description: '• By Theorem 7: **\$|VX| = |ZY|\$** and **\$|XY| = |VZ|\$**.',
          mathLinesLaTeX: ['|VX| = |ZY|, \\qquad |XY| = |VZ|'],
          isRuleRecall: true,
        ),
        MoreElemStep(
          stepNumber: 2,
          ruleUsed: 'Alternate Angles + Common Diagonal (Zero Skipped Steps!)',
          title: 'Step 2: State Alternate Angles \$a_1 = a_2\$ AND Common Side \$|VY| = |VY|\$ Explicitly!',
          description:
          '• Notice **\$\\overline{ZY} \\parallel \\overline{VX}\$** (`>>`), so transversal **\$VY\$** gives **\$a_1 = a_2\$** (Z-shape).\n'
              '• Diagonal **\$|VY| = |VY|\$** is shared by both **\$\\triangle VYZ\$** and **\$\\triangle YVX\$**!',
          mathLinesLaTeX: ['a_1 = a_2 \\; (\\text{Alt. } \\angle\\text{s}), \\qquad |VY| = |VY| \\; (\\text{Common side})'],
        ),
        MoreElemStep(
          stepNumber: 3,
          ruleUsed: 'SAS / SSS Congruence → Equal Area',
          title: 'Step 3: Conclude \$\\triangle VYZ \\equiv \\triangle YVX\$ (SAS / SSS) → Identical Areas!',
          description: '• Both halves match by **SAS** (`|ZY|=|VX|`, `a₁=a₂`, `|VY|=|VY|`) — and ALSO by **SSS**! Therefore **\$\\text{Area}(\\triangle VYZ) = \\text{Area}(\\triangle VXY)\$**.',
          mathLinesLaTeX: ['\\triangle VYZ \\equiv \\triangle YVX \\implies \\text{Area}(\\triangle VYZ) = \\text{Area}(\\triangle VXY)'],
        ),
        MoreElemStep(
          stepNumber: 4,
          ruleUsed: 'Whole = Sum of Two Equal Halves (Q.E.D.)',
          title: 'Step 4: Add Both Equal Halves & Divide by 2 → \$\\triangle VXY = \\frac{1}{2}VXYZ\$!',
          description:
          '• **\$\\text{Area}(VXYZ) = \\text{Area}(\\triangle VYZ) + \\text{Area}(\\triangle VXY) = 2\\,\\text{Area}(\\triangle VXY)\$**.\n'
              '• Divide by 2: **\$\\text{Area}(\\triangle VXY) = \\frac{1}{2}\\text{Area}(VXYZ)\$** ✓ (**Q.E.D.**)!',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\text{Area}(\\triangle VXY) = \\frac{1}{2}\\text{Area}(VXYZ)} \\quad (\\text{Q.E.D.})'],
        ),
      ];

      const String hTex = '\\textbf{Proof: } \\text{Area}(\\triangle VXY) = \\frac{1}{2}\\text{Area}(VXYZ)';
      return MoreElemResult(
        thmMode: 0,
        variant: 4,
        ruleRecallTitle: 'Complete Congruence Proof (Never Skip the 3rd Condition!)',
        ruleRecallBody: 'Always explicitly list ALL THREE congruence conditions (including shared side **\$|VY| = |VY|\$**) before writing **\$\\triangle VYZ \\equiv \\triangle YVX\$**!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Congruence': '\\triangle VYZ \\equiv \\triangle YVX \\; (\\text{SAS / SSS})',
          'Proved Result': '\\mathbf{\\text{Area}(\\triangle VXY) = \\frac{1}{2}\\text{Area}(VXYZ)}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\text{Area}(\\triangle VXY) = \\frac{1}{2}\\text{Area}(VXYZ)} \\; (\\text{Q.E.D.})']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          fills: const [
            MoreElemFilledRegion(vertices: [(x: vx, y: vy), (x: xx, y: xy), (x: yx, y: yy)], stepIndex: 3, role: MoreElemLayerRole.targetResult, activeOnSteps: [3, 4]),
            MoreElemFilledRegion(vertices: [(x: vx, y: vy), (x: yx, y: yy), (x: zx, y: zy)], stepIndex: 3, role: MoreElemLayerRole.highlightShape, activeOnSteps: [3]),
          ],
          points: const [
            MoreElemPoint(x: zx, y: zy, label: 'Z', stepIndex: 1, labelDx: -14, labelDy: 14),
            MoreElemPoint(x: vx, y: vy, label: 'V', stepIndex: 1, labelDx: 14, labelDy: 14),
            MoreElemPoint(x: xx, y: xy, label: 'X', stepIndex: 1, labelDx: 14, labelDy: -14),
            MoreElemPoint(x: yx, y: yy, label: 'Y', stepIndex: 1, labelDx: -14, labelDy: -14),
          ],
          lines: const [
            MoreElemLine(x1: zx, y1: zy, x2: vx, y2: vy, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1, activeOnSteps: [1]),
            MoreElemLine(x1: yx, y1: yy, x2: xx, y2: xy, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1, activeOnSteps: [1]),
            MoreElemLine(x1: zx, y1: zy, x2: yx, y2: yy, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2, activeOnSteps: [1, 2]),
            MoreElemLine(x1: vx, y1: vy, x2: xx, y2: xy, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2, activeOnSteps: [1, 2]),
            MoreElemLine(x1: yx, y1: yy, x2: vx, y2: vy, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, midLabel: 'Common VY', activeOnSteps: [2, 3]),
          ],
          arcs: [
            MoreElemArc(cx: yx, cy: yy, radius: 0.72, startAngleRad: angYZ, sweepAngleRad: angYV - angYZ, stepIndex: 2, role: MoreElemLayerRole.highlightShape, label: 'a₁', activeOnSteps: const [2]),
            MoreElemArc(cx: vx, cy: vy, radius: 0.72, startAngleRad: angVX, sweepAngleRad: angVY - angVX, stepIndex: 2, role: MoreElemLayerRole.highlightShape, label: 'a₂', activeOnSteps: const [2]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\triangle VYZ \\equiv \\triangle YVX \\implies VXYZ = 2\\triangle VXY',
          card1Title: 'Congruence',
          card1LaTeX: '\\text{SAS / SSS}',
          card2Title: 'Total Area',
          card2LaTeX: '2\\,\\text{Area}(\\triangle VXY)',
          card3Title: 'Proved',
          card3LaTeX: '\\mathbf{\\frac{1}{2}VXYZ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Area}(\\triangle VXY) = \\frac{1}{2}\\text{Area}(VXYZ)}',
        ),
      );
    } else {
      // Variant 5: WAEC Rider Ex. 14.1 #20 (Fig. 14.31)
      // ABCD and ABEC are parallelograms; EBF and DAF are straight lines.
      // Prove (a) △BAF ≡ △ACD, and (b) Area(FACE) = Area(ADEB)!
      // Exact inverted-triangle midpoint layout: D=(-2.4, 2.4), C=(0, 2.4), E=(2.4, 2.4), A=(-1.2, 0.8), B=(1.2, 0.8), F=(0, -0.8)!
      const double dx = -2.4, dy = 2.4;
      const double cx = 0.0, cy = 2.4;
      const double ex = 2.4, ey = 2.4;
      const double ax = -1.2, ay = 0.8;
      const double bx = 1.2, by = 0.8;
      const double fx = 0.0, fy = -0.8;

      const proof = MoreElemFormalProof(
        theoremTitle: 'WAEC Double-Parallelogram Rider (Ex. 14.1 #20)',
        statementWords:
        'ABCD and ABEC are parallelograms, and EBF and DAF are straight lines. Prove that: (a) △BAF ≡ △ACD, and (b) Area(quadrilateral FACE) = Area(quadrilateral ADEB).',
        givenLaTeX: '\\parallel\\text{gms } ABCD \\text{ and } ABEC; \\; EBF \\text{ and } DAF \\text{ are straight lines}',
        toProveLaTeX: '(a)\\; \\triangle BAF \\equiv \\triangle ACD \\qquad (b)\\; \\text{Area}(FACE) = \\text{Area}(ADEB)',
        constructionText: 'No extra construction needed — notice D-C-E is a straight line parallel to AB!',
        proofRows: [
          MoreElemProofRow(statementLaTeX: '|AB| = |DC| \\text{ and } \\overline{AB} \\parallel \\overline{DC}', reasonText: 'Opposite sides of parallelogram ABCD', stepIndex: 1),
          MoreElemProofRow(statementLaTeX: '|AB| = |CE| \\text{ and } \\overline{AB} \\parallel \\overline{CE}', reasonText: 'Opposite sides of parallelogram ABEC (so D-C-E is collinear!)', stepIndex: 1),
          MoreElemProofRow(statementLaTeX: '\\hat{BAF} = \\hat{CDA} \\text{ and } \\hat{ABF} = \\hat{DCA}', reasonText: 'Corresponding angles: AB ∥ DC (transversal DAF) & BF ∥ CA (since EB ∥ CA in ∥gm ABEC!)', stepIndex: 2),
          MoreElemProofRow(statementLaTeX: '\\therefore \\; \\triangle BAF \\equiv \\triangle ACD \\; (\\text{ASA})', reasonText: 'Side |AB| = |DC| included between two equal angle pairs! Proves (a)!', stepIndex: 3),
          MoreElemProofRow(statementLaTeX: '\\text{Area}(\\triangle BAF) = \\text{Area}(\\triangle ACD)', reasonText: 'Congruent triangles have identical areas', stepIndex: 4),
          MoreElemProofRow(statementLaTeX: '\\text{Add Area}(ABEC): \\; \\triangle BAF + ABEC = \\triangle ACD + ABEC', reasonText: 'Notice △BAF + ABEC = quad FACE, and △ACD + ABEC = quad ADEB!', stepIndex: 4),
          MoreElemProofRow(statementLaTeX: '\\therefore \\; \\text{Area}(FACE) = \\text{Area}(ADEB)', reasonText: 'Adding the SAME shared region ABEC to equal areas! Q.E.D.', stepIndex: 4),
        ],
      );

      final List<MoreElemStep> steps = const [
        MoreElemStep(
          stepNumber: 1,
          ruleUsed: 'Properties of BOTH Parallelograms (ABCD & ABEC)',
          title: 'Step 1: Match Sides & Parallels From BOTH Parallelograms \$ABCD\$ and \$ABEC\$!',
          description:
          '• In parallelogram **\$ABCD\$**: **\$|AB| = |DC|\$**, **\$\\overline{AB} \\parallel \\overline{DC}\$**, and **\$\\overline{AD} \\parallel \\overline{BC}\$**.\n'
              '• In parallelogram **\$ABEC\$**: **\$|AB| = |CE|\$**, **\$\\overline{AB} \\parallel \\overline{CE}\$**, and **\$\\overline{AC} \\parallel \\overline{BE}\$** (so straight line **\$EBF \\parallel \\overline{AC}\$**!).',
          mathLinesLaTeX: ['|AB| = |DC| = |CE|, \\qquad \\overline{AB} \\parallel \\overline{DCE}, \\qquad \\overline{AC} \\parallel \\overline{EBF}'],
          isRuleRecall: true,
        ),
        MoreElemStep(
          stepNumber: 2,
          ruleUsed: 'Corresponding Angles (Two F-Shapes!)',
          title: 'Step 2: Match Two Angle Pairs Between \$\\triangle BAF\$ and \$\\triangle ACD\$!',
          description:
          '• **Angle 1:** Because **\$\\overline{AB} \\parallel \\overline{DC}\$** along straight transversal **\$DAF\$**, corresponding angles give **\$\\hat{BAF} = \\hat{CDA}\$**.\n'
              '• **Angle 2:** Because **\$\\overline{BF} \\parallel \\overline{CA}\$** (part of **\$\\overline{EBF} \\parallel \\overline{AC}\$**) and **\$\\overline{AB} \\parallel \\overline{DC}\$**, **\$\\hat{ABF} = \\hat{DCA}\$** (both equal **\$\\hat{BAC}\$** via alternate angles!).',
          mathLinesLaTeX: ['\\hat{BAF} = \\hat{CDA}, \\qquad \\hat{ABF} = \\hat{DCA}, \\qquad |BA| = |CD|'],
        ),
        MoreElemStep(
          stepNumber: 3,
          ruleUsed: 'ASA Congruence → Part (a) Proved!',
          title: 'Step 3: Conclude \$\\triangle BAF \\equiv \\triangle ACD\$ (ASA) — Part (a) Proved!',
          description:
          '• With included side **\$|BA| = |CD|\$** between two equal angle pairs, **\$\\triangle BAF \\equiv \\triangle ACD\$** (**ASA**) ✓!',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\triangle BAF \\equiv \\triangle ACD} \\quad (\\text{ASA — Part (a) Proved!})'],
        ),
        MoreElemStep(
          stepNumber: 4,
          ruleUsed: 'Add Shared Parallelogram ABEC → Part (b) Proved!',
          title: 'Step 4: Add Shared Parallelogram \$ABEC\$ to Both Congruent Triangles → \$\\text{Area}(FACE) = \\text{Area}(ADEB)\$!',
          description:
          '• Since **\$\\triangle BAF \\equiv \\triangle ACD\$**, they have **equal area**: **\$\\text{Area}(\\triangle BAF) = \\text{Area}(\\triangle ACD)\$**.\n'
              '• Now **add the EXACT SAME shared parallelogram \$ABEC\$** to both sides:\n'
              '  – Left side: **\$\\text{Area}(\\triangle BAF) + \\text{Area}(ABEC) = \\mathbf{\\text{Area}(FACE)}\$**!\n'
              '  – Right side: **\$\\text{Area}(\\triangle ACD) + \\text{Area}(ABEC) = \\mathbf{\\text{Area}(ADEB)}\$**!\n'
              '• Therefore **\$\\text{Area}(FACE) = \\text{Area}(ADEB)\$** ✓ (**Q.E.D.**)!',
          mathLinesLaTeX: [
            '\\text{Area}(\\triangle BAF) + \\text{Area}(ABEC) = \\text{Area}(\\triangle ACD) + \\text{Area}(ABEC)',
            '\\therefore \\; \\mathbf{\\text{Area}(FACE) = \\text{Area}(ADEB)} \\quad (\\text{Q.E.D.})',
          ],
        ),
      ];

      const String hTex = '\\textbf{WAEC Rider Proof: } \\triangle BAF \\equiv \\triangle ACD \\; \\& \\; \\text{Area}(FACE)=\\text{Area}(ADEB)';
      return MoreElemResult(
        thmMode: 0,
        variant: 5,
        ruleRecallTitle: 'WAEC Master Trick: Congruent Triangles + Same Shared Region = Equal Areas!',
        ruleRecallBody: 'Once **\$\\triangle BAF \\equiv \\triangle ACD\$** is proved by ASA, simply **add parallelogram \$ABEC\$** to both sides to unlock Part (b) effortlessly!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Part (a)': '\\mathbf{\\triangle BAF \\equiv \\triangle ACD} \\; (\\text{ASA})',
          'Shared Piece': '\\text{Parallelogram } ABEC',
          'Part (b)': '\\mathbf{\\text{Area}(FACE) = \\text{Area}(ADEB)}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; (a)\\; \\triangle BAF \\equiv \\triangle ACD, \\quad (b)\\; \\text{Area}(FACE) = \\text{Area}(ADEB)']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          fills: const [
            MoreElemFilledRegion(vertices: [(x: bx, y: by), (x: ax, y: ay), (x: fx, y: fy)], stepIndex: 3, role: MoreElemLayerRole.targetResult, activeOnSteps: [3, 4]),
            MoreElemFilledRegion(vertices: [(x: ax, y: ay), (x: cx, y: cy), (x: dx, y: dy)], stepIndex: 3, role: MoreElemLayerRole.targetResult, activeOnSteps: [3, 4]),
            MoreElemFilledRegion(vertices: [(x: ax, y: ay), (x: bx, y: by), (x: ex, y: ey), (x: cx, y: cy)], stepIndex: 4, role: MoreElemLayerRole.highlightShape, activeOnSteps: [4]),
          ],
          points: const [
            MoreElemPoint(x: dx, y: dy, label: 'D', stepIndex: 1, labelDx: -14, labelDy: -10),
            MoreElemPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: ex, y: ey, label: 'E', stepIndex: 1, labelDx: 14, labelDy: -10),
            MoreElemPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: -16, labelDy: 2),
            MoreElemPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: 16, labelDy: 2),
            MoreElemPoint(x: fx, y: fy, label: 'F', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
          ],
          lines: const [
            MoreElemLine(x1: dx, y1: dy, x2: ex, y2: ey, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1),
            MoreElemLine(x1: ax, y1: ay, x2: bx, y2: by, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1, activeOnSteps: [1, 2, 3]),
            MoreElemLine(x1: dx, y1: dy, x2: fx, y2: fy, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: ex, y1: ey, x2: fx, y2: fy, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2, activeOnSteps: [2]),
            MoreElemLine(x1: cx, y1: cy, x2: ax, y2: ay, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, parallelChevrons: 2, activeOnSteps: [2, 3]),
            MoreElemLine(x1: cx, y1: cy, x2: bx, y2: by, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\triangle BAF \\equiv \\triangle ACD \\; (\\text{ASA}) \\; + \\; \\parallel\\text{gm } ABEC \\implies FACE = ADEB',
          card1Title: 'Part (a)',
          card1LaTeX: '\\triangle BAF \\equiv \\triangle ACD',
          card2Title: 'Add Shared',
          card2LaTeX: '+ \\; \\text{Area}(ABEC)',
          card3Title: 'Part (b)',
          card3LaTeX: 'FACE = ADEB',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Area}(FACE) = \\text{Area}(ADEB)} \\; (\\text{Q.E.D.})',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 1: PARALLELOGRAM EQUAL-ELEMENTS INSPECTOR (Example 1 — Fig. 14.11)
  // ===========================================================================
  static MoreElemResult _solveParallelogramInspector() {
    const double dx = 0.0, dy = 0.0;
    const double cx = 4.2, cy = 0.0;
    const double ax = 1.2, ay = 2.6;
    const double bx = 5.4, by = 2.6;

    final double angDB = math.atan2(by - dy, bx - dx);
    final double angDA = math.atan2(ay - dy, ax - dx);
    final double angBD = math.atan2(dy - by, dx - bx);
    final double angBC = math.atan2(cy - by, cx - bx);

    final List<MoreElemStep> steps = const [
      MoreElemStep(
        stepNumber: 1,
        ruleUsed: 'Opposite Sides of Parallelogram (Theorem 7a)',
        title: 'Step 1 (a & b): Identify BOTH Pairs of Equal Opposite Sides!',
        description:
        '• **(a)** **\$|AB| = |DC|\$** *(opposite sides of parallelogram `>>`)*.\n'
            '• **(b)** **\$|AD| = |BC|\$** *(opposite sides of parallelogram `>`)*!',
        mathLinesLaTeX: ['(a)\\; |AB| = |DC|, \\qquad (b)\\; |AD| = |BC|'],
        isRuleRecall: true,
      ),
      MoreElemStep(
        stepNumber: 2,
        ruleUsed: 'Opposite Angles of Parallelogram (Theorem 7b)',
        title: 'Step 2 (c & f): Identify BOTH Pairs of Equal Opposite Interior Angles!',
        description:
        '• **(c)** **\$\\hat{BAD} = \\hat{DCB}\$** *(opposite angles of parallelogram)*.\n'
            '• **(f)** **\$\\hat{ADC} = \\hat{ABC}\$** *(opposite angles of parallelogram)*!',
        mathLinesLaTeX: ['(c)\\; \\hat{BAD} = \\hat{DCB}, \\qquad (f)\\; \\hat{ADC} = \\hat{ABC}'],
      ),
      MoreElemStep(
        stepNumber: 3,
        ruleUsed: 'Alternate Interior Angles Along Diagonal BD (Z-Shapes)',
        title: 'Step 3 (d & e): Identify BOTH Pairs of Equal Alternate Angles Along Diagonal \$\\overline{BD}\$!',
        description:
        '• **(d)** **\$\\hat{ADB} = \\hat{DBC}\$** *(alternate interior angles, **\$\\overline{AD} \\parallel \\overline{BC}\$**)*.\n'
            '• **(e)** **\$\\hat{ABD} = \\hat{BDC}\$** *(alternate interior angles, **\$\\overline{AB} \\parallel \\overline{DC}\$**)*!',
        mathLinesLaTeX: ['(d)\\; \\hat{ADB} = \\hat{DBC}, \\qquad (e)\\; \\hat{ABD} = \\hat{BDC}'],
      ),
      MoreElemStep(
        stepNumber: 4,
        ruleUsed: 'Diagonal Bisects Parallelogram Into 2 Congruent Triangles',
        title: 'Step 4 (g): State the Equal Congruent Triangle Pair → \$\\triangle BAD \\equiv \\triangle DCB\$!',
        description:
        '• **(g)** **\$\\triangle BAD \\equiv \\triangle DCB\$** *(diagonal **\$\\overline{BD}\$** bisects parallelogram **\$ABCD\$** into two identical triangles of equal area)*!\n'
            '• Notice the vertex matching order: **\$B \\leftrightarrow D\$**, **\$A \\leftrightarrow C\$**, **\$D \\leftrightarrow B\$**!',
        mathLinesLaTeX: ['(g)\\; \\triangle BAD \\equiv \\triangle DCB \\quad (\\text{Diagonal bisects } \\parallel\\text{gm})'],
      ),
    ];

    const String hTex = '\\textbf{Parallelogram Inspector: } \\text{All 7 Equal Elements in } ABCD';
    return MoreElemResult(
      thmMode: 1,
      variant: 0,
      ruleRecallTitle: '7 Instant Exam Equalities Inside Any Parallelogram With 1 Diagonal!',
      ruleRecallBody: 'Memorise this 4-group checklist: **2 side pairs** + **2 corner angle pairs** + **2 alternate Z-pairs** + **1 congruent triangle pair**!',
      finalAnswersLaTeX: const {
        'Sides (a, b)': '|AB|=|DC|, \\; |AD|=|BC|',
        'Corners (c, f)': '\\hat{BAD}=\\hat{DCB}, \\; \\hat{ADC}=\\hat{ABC}',
        'Alternates (d, e)': '\\hat{ADB}=\\hat{DBC}, \\; \\hat{ABD}=\\hat{BDC}',
        'Triangles (g)': '\\triangle BAD \\equiv \\triangle DCB',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, const ['\\text{All 7 equal sides, angles \\& triangles verified with exact reasons } \\checkmark']),
      steps: steps,
      canvasData: MoreElemCanvasData(
        totalSteps: steps.length,
        fills: const [
          MoreElemFilledRegion(vertices: [(x: bx, y: by), (x: ax, y: ay), (x: dx, y: dy)], stepIndex: 4, role: MoreElemLayerRole.highlightShape, activeOnSteps: [4]),
          MoreElemFilledRegion(vertices: [(x: dx, y: dy), (x: cx, y: cy), (x: bx, y: by)], stepIndex: 4, role: MoreElemLayerRole.targetResult, activeOnSteps: [4]),
        ],
        points: const [
          MoreElemPoint(x: dx, y: dy, label: 'D', stepIndex: 1, labelDx: -14, labelDy: 14),
          MoreElemPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
          MoreElemPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: 14, labelDy: -14),
          MoreElemPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: -14, labelDy: -14),
        ],
        lines: const [
          MoreElemLine(x1: dx, y1: dy, x2: cx, y2: cy, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2, equalTickMarks: 2, activeOnSteps: [1, 3]),
          MoreElemLine(x1: ax, y1: ay, x2: bx, y2: by, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2, equalTickMarks: 2, activeOnSteps: [1, 3]),
          MoreElemLine(x1: dx, y1: dy, x2: ax, y2: ay, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1, equalTickMarks: 1, activeOnSteps: [1, 3]),
          MoreElemLine(x1: cx, y1: cy, x2: bx, y2: by, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1, equalTickMarks: 1, activeOnSteps: [1, 3]),
          MoreElemLine(x1: dx, y1: dy, x2: bx, y2: by, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, isDashed: true, midLabel: 'Diag BD', activeOnSteps: [3, 4]),
        ],
        arcs: [
          MoreElemArc(cx: dx, cy: dy, radius: 0.78, startAngleRad: angDB, sweepAngleRad: angDA - angDB, stepIndex: 3, role: MoreElemLayerRole.highlightShape, label: 'd', activeOnSteps: const [3]),
          MoreElemArc(cx: bx, cy: by, radius: 0.78, startAngleRad: angBC, sweepAngleRad: angBD - angBC, stepIndex: 3, role: MoreElemLayerRole.highlightShape, label: 'd', activeOnSteps: const [3]),
          MoreElemArc(cx: dx, cy: dy, radius: 0.92, startAngleRad: 0, sweepAngleRad: angDB, stepIndex: 3, role: MoreElemLayerRole.targetResult, isDoubleArc: true, label: 'e', activeOnSteps: const [3]),
          MoreElemArc(cx: bx, cy: by, radius: 0.92, startAngleRad: math.pi, sweepAngleRad: angBD + math.pi, stepIndex: 3, role: MoreElemLayerRole.targetResult, isDoubleArc: true, label: 'e', activeOnSteps: const [3]),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '2 \\text{ side pairs} + 2 \\text{ corner pairs} + 2 \\text{ Z-pairs} + 1 \\text{ congruent } \\triangle \\text{ pair}',
        card1Title: 'Equal Sides',
        card1LaTeX: '2 \\text{ pairs}',
        card2Title: 'Equal Angles',
        card2LaTeX: '4 \\text{ pairs}',
        card3Title: 'Triangles',
        card3LaTeX: '\\triangle BAD \\equiv \\triangle DCB',
        bottomSummaryLaTeX: '\\text{All 7 Equalities in Parallelogram } ABCD \\text{ Unlocked!}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: COLLINEAR DUAL PARALLELOGRAMS ON SAME BASE (Ex. 3, Ex. 14.1 #7, #11)
  // ===========================================================================
  static MoreElemResult _solveDualParallelograms({
    required int variant,
    required String p1Raw,
    required String p2Raw,
  }) {
    final List<MoreElemStep> steps = [];
    late double baseRS;
    late double midVal;
    late double totalPY;
    final bool isOverlap = variant == 1;
    final bool isReverse = variant == 2;

    if (!isReverse) {
      baseRS = _parsePos(p1Raw, 'Shared Base |RS|');
      midVal = _parsePos(p2Raw, isOverlap ? 'Overlap |XQ|' : 'Middle Gap |QX|');
      if (isOverlap && midVal >= baseRS) {
        throw FormatException(
          'Overlap (${fmt(midVal)}) must be strictly less than shared base |RS| (${fmt(baseRS)})!',
        );
      }
      totalPY = isOverlap ? (2.0 * baseRS - midVal) : (2.0 * baseRS + midVal);

      steps.add(MoreElemStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 7 (Opposite Sides of Both Parallelograms Are Equal!)',
        title: 'Step 1: Transfer Shared Base \$|RS| = ${fmt(baseRS)}\\text{ cm}\$ to BOTH Top Sides (\$|PQ|\$ and \$|XY|\$)!',
        description:
        '• In parallelogram **\$PQRS\$**: opposite sides are equal → **\$|PQ| = |SR| = ${fmt(baseRS)}\\text{ cm}\$**.\n'
            '• In parallelogram **\$XYRS\$**: opposite sides are equal → **\$|XY| = |SR| = ${fmt(baseRS)}\\text{ cm}\$**!',
        mathLinesLaTeX: ['|PQ| = |SR| = |XY| = \\mathbf{${fmt(baseRS)}\\text{ cm}} \\quad (\\text{Opposite sides of } \\parallel\\text{gms})'],
        isRuleRecall: true,
      ));
      steps.add(MoreElemStep(
        stepNumber: 2,
        ruleUsed: isOverlap ? 'Collinear Line With Overlap' : 'Collinear Line Addition',
        title: isOverlap
            ? 'Step 2: Subtract the Double-Counted Overlap \$|XQ| = ${fmt(midVal)}\\text{ cm}\$ → \$|PY| = ${fmt(totalPY)}\\text{ cm}\$!'
            : 'Step 2: Add All Three Collinear Segments Along Straight Line \$PQXY\$ → \$|PY| = ${fmt(totalPY)}\\text{ cm}\$!',
        description: isOverlap
            ? '• Because **\$PQ\$** and **\$XY\$** overlap along **\$XQ = ${fmt(midVal)}\\text{ cm}\$**, adding **\$|PQ| + |XY|\$** counts the overlap twice — so subtract it once:\n'
            '• **\$|PY| = ${fmt(baseRS)} + ${fmt(baseRS)} - ${fmt(midVal)} = \\mathbf{${fmt(totalPY)}\\text{ cm}}\$**!'
            : '• Since **\$P, Q, X, Y\$** lie in order on ONE straight line:\n'
            '• **\$|PY| = |PQ| + |QX| + |XY| = ${fmt(baseRS)} + ${fmt(midVal)} + ${fmt(baseRS)} = \\mathbf{${fmt(totalPY)}\\text{ cm}}\$**!',
        mathLinesLaTeX: [
          isOverlap
              ? '|PY| = |PQ| + |XY| - |XQ| = ${fmt(baseRS)} + ${fmt(baseRS)} - ${fmt(midVal)} = \\mathbf{${fmt(totalPY)}\\text{ cm}}'
              : '|PY| = |PQ| + |QX| + |XY| = ${fmt(baseRS)} + ${fmt(midVal)} + ${fmt(baseRS)} = \\mathbf{${fmt(totalPY)}\\text{ cm}}',
        ],
      ));
    } else {
      // Variant 2 (Ex. 14.1 #11): Given Total |PY| (18) & Gap |QX| (4) -> Find Shared Base |RS| (7)!
      totalPY = _parsePos(p1Raw, 'Total Top Length |PY|');
      midVal = _parsePos(p2Raw, 'Middle Gap |QX|');
      if (midVal >= totalPY) {
        throw FormatException('Middle gap |QX| (${fmt(midVal)}) must be strictly less than total length |PY| (${fmt(totalPY)})!');
      }
      baseRS = (totalPY - midVal) / 2.0;

      steps.add(MoreElemStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 7 (Let Shared Base |RS| = x)',
        title: 'Step 1: Let Shared Base \$|RS| = x\$ → Then \$|PQ| = |XY| = x\$ Too!',
        description:
        '• Opposite sides of parallelograms **\$PQRS\$** and **\$XYRS\$** are equal to base **\$|RS| = x\$**.\n'
            '• Along straight line **\$PQXY\$**: **\$|PQ| + |QX| + |XY| = |PY| \\implies x + ${fmt(midVal)} + x = ${fmt(totalPY)}\$**!',
        mathLinesLaTeX: [
          '|PQ| = |XY| = |RS| = x',
          '2x + ${fmt(midVal)} = ${fmt(totalPY)}',
        ],
        isRuleRecall: true,
      ));
      steps.add(MoreElemStep(
        stepNumber: 2,
        ruleUsed: 'Subtract Gap & Divide by 2',
        title: 'Step 2: Subtract Gap \$${fmt(midVal)}\$ From \$${fmt(totalPY)}\$, Then Divide by 2 → \$|RS| = ${fmt(baseRS)}\\text{ cm}\$!',
        description:
        '• **\$2x = ${fmt(totalPY)} - ${fmt(midVal)} = ${fmt(totalPY - midVal)}\$** → **\$x = \\frac{${fmt(totalPY - midVal)}}{2} = \\mathbf{${fmt(baseRS)}\\text{ cm}}\$**!\n'
            '• **Check:** **\$${fmt(baseRS)} + ${fmt(midVal)} + ${fmt(baseRS)} = ${fmt(totalPY)}\\text{ cm}\$** ✓!',
        mathLinesLaTeX: [
          '2|RS| = ${fmt(totalPY)} - ${fmt(midVal)} = ${fmt(totalPY - midVal)}',
          '\\therefore \\; |RS| = \\frac{${fmt(totalPY - midVal)}}{2} = \\mathbf{${fmt(baseRS)}\\text{ cm}}',
        ],
      ));
    }

    // Visual scaling for clean diagram!
    const double h = 2.6;
    const double drawB = 2.2;
    final double drawMid = (drawB * (midVal / baseRS)).clamp(0.6, 2.2);
    const double px = 0.0;
    final double qx = drawB;
    final double xx = isOverlap ? (drawB - drawMid) : (drawB + drawMid);
    final double yx = xx + drawB;
    final double midTop = (px + yx) / 2.0;
    final double sx = midTop - drawB / 2.0;
    final double rx = midTop + drawB / 2.0;

    final String hTex = isReverse
        ? '\\textbf{Reverse Dual } \\parallel\\text{gms: } |PY|=${fmt(totalPY)}, \\; |QX|=${fmt(midVal)} \\implies |RS|=${fmt(baseRS)}\\text{ cm}'
        : '\\textbf{Dual } \\parallel\\text{gms: } |RS|=${fmt(baseRS)}, \\; ${isOverlap ? "|XQ|" : "|QX|"}=${fmt(midVal)} \\implies |PY|=${fmt(totalPY)}\\text{ cm}';

    return MoreElemResult(
      thmMode: 2,
      variant: variant,
      ruleRecallTitle: 'Collinear Dual Parallelograms Trick (Both Top Sides Equal the Shared Base!)',
      ruleRecallBody: 'Because BOTH parallelograms stand on **\$\\overline{RS}\$**, **\$|PQ| = |XY| = |RS|\$**!',
      finalAnswersLaTeX: {
        'Shared Base |RS|': '\\mathbf{${fmt(baseRS)}\\text{ cm}}',
        'Top Sides |PQ| = |XY|': '${fmt(baseRS)}\\text{ cm}',
        'Total Top |PY|': '\\mathbf{${fmt(totalPY)}\\text{ cm}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        isReverse
            ? '\\therefore \\; \\mathbf{|RS| = ${fmt(baseRS)}\\text{ cm}}'
            : '\\therefore \\; \\mathbf{|PY| = ${fmt(totalPY)}\\text{ cm}}',
      ]),
      steps: steps,
      canvasData: MoreElemCanvasData(
        totalSteps: steps.length,
        points: [
          const MoreElemPoint(x: px, y: h, label: 'P', stepIndex: 1, labelDx: -8, labelDy: -16),
          MoreElemPoint(x: qx, y: h, label: 'Q', stepIndex: 1, labelDx: 0, labelDy: -16),
          MoreElemPoint(x: xx, y: h, label: 'X', stepIndex: 1, labelDx: 0, labelDy: -16),
          MoreElemPoint(x: yx, y: h, label: 'Y', stepIndex: 1, labelDx: 8, labelDy: -16),
          MoreElemPoint(x: sx, y: 0, label: 'S', stepIndex: 1, labelDx: -10, labelDy: 16, isHighlight: true),
          MoreElemPoint(x: rx, y: 0, label: 'R', stepIndex: 1, labelDx: 10, labelDy: 16, isHighlight: true),
        ],
        lines: [
          MoreElemLine(x1: px, y1: h, x2: qx, y2: h, stepIndex: 1, role: MoreElemLayerRole.baseShape, midLabel: '${fmt(baseRS)} cm', activeOnSteps: const [1, 2]),
          MoreElemLine(x1: qx, y1: h, x2: xx, y2: h, stepIndex: 1, role: MoreElemLayerRole.targetResult, midLabel: '${fmt(midVal)} cm', activeOnSteps: const [2]),
          MoreElemLine(x1: xx, y1: h, x2: yx, y2: h, stepIndex: 1, role: MoreElemLayerRole.highlightShape, midLabel: '${fmt(baseRS)} cm', activeOnSteps: const [1, 2]),
          MoreElemLine(x1: sx, y1: 0, x2: rx, y2: 0, stepIndex: 1, role: MoreElemLayerRole.targetResult, midLabel: '|RS|=${fmt(baseRS)} cm', labelOffsetY: 16, activeOnSteps: const [1]),
          MoreElemLine(x1: px, y1: h, x2: sx, y2: 0, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2),
          MoreElemLine(x1: qx, y1: h, x2: rx, y2: 0, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2),
          MoreElemLine(x1: xx, y1: h, x2: sx, y2: 0, stepIndex: 1, role: MoreElemLayerRole.highlightShape, parallelChevrons: 3),
          MoreElemLine(x1: yx, y1: h, x2: rx, y2: 0, stepIndex: 1, role: MoreElemLayerRole.highlightShape, parallelChevrons: 3),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '|PQ| = |XY| = |RS| = ${fmt(baseRS)}\\text{ cm} \\implies |PY| = ${fmt(totalPY)}\\text{ cm}',
        card1Title: 'Base |RS|',
        card1LaTeX: '\\mathbf{${fmt(baseRS)}\\text{ cm}}',
        card2Title: isOverlap ? 'Overlap' : 'Gap |QX|',
        card2LaTeX: '${fmt(midVal)}\\text{ cm}',
        card3Title: 'Total |PY|',
        card3LaTeX: '\\mathbf{${fmt(totalPY)}\\text{ cm}}',
        bottomSummaryLaTeX: isReverse
            ? '\\therefore \\; \\mathbf{|RS| = ${fmt(baseRS)}\\text{ cm}}'
            : '\\therefore \\; \\mathbf{|PY| = ${fmt(totalPY)}\\text{ cm}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: WAEC PARALLEL-LINE BEND & ZIG-ZAG RIDERS (Ex. 4 & Ex. 14.1 #2–#6)
  // ===========================================================================
  static MoreElemResult _solveParallelBendRiders({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final List<MoreElemStep> steps = [];

    if (variant == 0) {
      // Variant 0: Reflex Elbow Bend (Example 4: 75° & 35° -> Reflex 250°; AND WAEC Ex. 14.1 #4: 62° & 312° -> 110°!)
      final double ang1 = _parsePos(p1Raw, 'First Parallel Angle (°)');
      final double ang2Raw = _parsePos(p2Raw, 'Second Angle (Acute OR Reflex > 180°)');
      final bool isSecondReflex = ang2Raw > 180.0;
      if (ang1 >= 180.0 - 1e-6 || ang2Raw >= 360.0 - 1e-6) {
        throw const FormatException('First angle must be < 180° and second angle < 360°.');
      }

      final double acute2 = isSecondReflex ? (360.0 - ang2Raw) : ang2Raw;
      final double innerBend = ang1 + acute2;
      final double reflexBend = 360.0 - innerBend;
      final double targetX = isSecondReflex ? innerBend : reflexBend;

      steps.add(MoreElemStep(
        stepNumber: 1,
        ruleUsed: 'Golden WAEC Trick: Draw an Auxiliary Parallel Line Through the Bend!',
        title: 'Step 1: Draw a Dashed Auxiliary Line Through Elbow Vertex \$C\$ Parallel to BOTH Given Parallel Lines!',
        description:
        '• Whenever a path bends between two parallel lines, **ALWAYS draw a dashed parallel line straight through the bend point \$C\$**!\n'
            '• This instantly creates **TWO crisp Z-shapes (alternate angles)** meeting at **\$C\$**!',
        mathLinesLaTeX: ['\\text{Construction: Draw dashed line through } C \\text{ parallel to BOTH lines!}'],
        isRuleRecall: true,
      ));

      if (isSecondReflex) {
        steps.add(MoreElemStep(
          stepNumber: 2,
          ruleUsed: 'Angles at a Point (360°) on Reflex Corner',
          title: 'Step 2: Convert Reflex Angle \$${fmt(ang2Raw)}^\\circ\$ Into Its Inner Acute Angle \$${fmt(acute2)}^\\circ\$!',
          description:
          '• Around the lower vertex, the inner acute angle and reflex **\$${fmt(ang2Raw)}^\\circ\$** make a full **\$360^\\circ\$** circle:\n'
              '• **\$\\text{Inner Angle} = 360^\\circ - ${fmt(ang2Raw)}^\\circ = \\mathbf{${fmt(acute2)}^\\circ}\$**!',
          mathLinesLaTeX: ['\\text{Inner Acute Angle} = 360^\\circ - ${fmt(ang2Raw)}^\\circ = \\mathbf{${fmt(acute2)}^\\circ}'],
        ));
      }

      final int stepAlt = steps.length + 1;
      steps.add(MoreElemStep(
        stepNumber: stepAlt,
        ruleUsed: 'Z-Shape Alternate Angles (Top & Bottom)',
        title: 'Step $stepAlt: Transfer BOTH Alternate Angles to Elbow \$C\$ → \$b = ${fmt(ang1)}^\\circ\$ and \$a = ${fmt(acute2)}^\\circ\$!',
        description:
        '• Top Z-shape gives **\$b = ${fmt(ang1)}^\\circ\$** and bottom Z-shape gives **\$a = ${fmt(acute2)}^\\circ\$**.\n'
            '• Combining them gives the full inner bend **\$a + b = ${fmt(ang1)}^\\circ + ${fmt(acute2)}^\\circ = \\mathbf{${fmt(innerBend)}^\\circ}\$**!',
        mathLinesLaTeX: [
          'b = ${fmt(ang1)}^\\circ \\; (\\text{Alt.}), \\qquad a = ${fmt(acute2)}^\\circ \\; (\\text{Alt.})',
          '\\text{Inner Bend } (a + b) = ${fmt(ang1)}^\\circ + ${fmt(acute2)}^\\circ = \\mathbf{${fmt(innerBend)}^\\circ}',
        ],
      ));

      if (!isSecondReflex) {
        steps.add(MoreElemStep(
          stepNumber: steps.length + 1,
          ruleUsed: 'Angles at a Point (360°)',
          title: 'Step ${steps.length + 1}: Subtract Inner Bend \$${fmt(innerBend)}^\\circ\$ From \$360^\\circ\$ to Find Reflex \$x = ${fmt(reflexBend)}^\\circ\$!',
          description:
          '• Around point **\$C\$**, **\$a + b + x = 360^\\circ\$**:\n'
              '• **\$x = 360^\\circ - ${fmt(innerBend)}^\\circ = \\mathbf{${fmt(reflexBend)}^\\circ}\$**!',
          mathLinesLaTeX: [
            '${fmt(ang1)}^\\circ + ${fmt(acute2)}^\\circ + x = 360^\\circ',
            '\\therefore \\; x = 360^\\circ - ${fmt(innerBend)}^\\circ = \\mathbf{${fmt(reflexBend)}^\\circ}',
          ],
        ));
      }

      // Clean horizontal parallel-bend diagram (Fig. 14.14 style)!
      const double yTop = 1.6, yBot = -1.6;
      const double cx = 0.2, cy = 0.0;
      const double xTopHit = -1.4, xBotHit = -1.7;
      final double angTop = math.atan2(yTop - cy, xTopHit - cx);
      final double angBot = math.atan2(yBot - cy, xBotHit - cx);

      final String hTex = isSecondReflex
          ? '\\textbf{WAEC Parallel Elbow: } ${fmt(ang1)}^\\circ \\& ${fmt(ang2Raw)}^\\circ \\implies x = ${fmt(targetX)}^\\circ'
          : '\\textbf{Reflex Parallel Elbow: } ${fmt(ang1)}^\\circ \\& ${fmt(acute2)}^\\circ \\implies x = ${fmt(targetX)}^\\circ';

      return MoreElemResult(
        thmMode: 3,
        variant: 0,
        ruleRecallTitle: 'Parallel Bend Rule: Draw an Auxiliary Parallel Line Right Through the Elbow!',
        ruleRecallBody: 'One dashed parallel line splits the elbow into **two Z-shapes** (**\$a + b = ${fmt(innerBend)}^\\circ\$**), and its reflex partner is **\$360^\\circ - ${fmt(innerBend)}^\\circ = ${fmt(reflexBend)}^\\circ\$**!',
        finalAnswersLaTeX: {
          'Inner Bend (a + b)': '\\mathbf{${fmt(innerBend)}^\\circ}',
          'Reflex Partner': '\\mathbf{${fmt(reflexBend)}^\\circ}',
          'Required Angle x': '\\mathbf{${fmt(targetX)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x = ${fmt(targetX)}^\\circ}']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          points: const [
            MoreElemPoint(x: xTopHit, y: yTop, label: 'A', stepIndex: 1, labelDx: -12, labelDy: -14),
            MoreElemPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 16, labelDy: -12, isHighlight: true),
            MoreElemPoint(x: xBotHit, y: yBot, label: 'B', stepIndex: 1, labelDx: -12, labelDy: 14),
          ],
          lines: const [
            MoreElemLine(x1: -2.8, y1: yTop, x2: 3.0, y2: yTop, stepIndex: 1, role: MoreElemLayerRole.baseShape, arrowEnd: true, parallelChevrons: 1),
            MoreElemLine(x1: -2.8, y1: yBot, x2: 3.0, y2: yBot, stepIndex: 1, role: MoreElemLayerRole.baseShape, arrowEnd: true, parallelChevrons: 1),
            // Dashed auxiliary parallel line through bend C!
            MoreElemLine(x1: -2.8, y1: cy, x2: 3.0, y2: cy, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, isDashed: true, arrowEnd: true, parallelChevrons: 1, activeOnSteps: [1, 2, 3]),
            MoreElemLine(x1: xTopHit, y1: yTop, x2: cx, y2: cy, stepIndex: 1, role: MoreElemLayerRole.baseShape, activeOnSteps: [2, 3]),
            MoreElemLine(x1: xBotHit, y1: yBot, x2: cx, y2: cy, stepIndex: 1, role: MoreElemLayerRole.baseShape, activeOnSteps: [2, 3]),
          ],
          arcs: [
            MoreElemArc(cx: cx, cy: cy, radius: 0.78, startAngleRad: angTop, sweepAngleRad: math.pi - angTop, stepIndex: 2, role: MoreElemLayerRole.highlightShape, label: 'b=${fmt(ang1)}°'),
            MoreElemArc(cx: cx, cy: cy, radius: 0.78, startAngleRad: math.pi, sweepAngleRad: (angBot + 2 * math.pi) - math.pi, stepIndex: 2, role: MoreElemLayerRole.highlightShape, label: 'a=${fmt(acute2)}°'),
            MoreElemArc(
              cx: cx,
              cy: cy,
              radius: 0.92,
              startAngleRad: angBot,
              sweepAngleRad: angTop - angBot,
              stepIndex: steps.length,
              role: MoreElemLayerRole.targetResult,
              label: isSecondReflex ? 'x=${fmt(innerBend)}°' : 'x=${fmt(reflexBend)}°',
              labelRadiusOffset: 0.68,
              activeOnSteps: [steps.length],
            ),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'a=${fmt(acute2)}^\\circ, \\; b=${fmt(ang1)}^\\circ \\implies \\text{Inner}=${fmt(innerBend)}^\\circ, \\; \\text{Reflex}=${fmt(reflexBend)}^\\circ',
          card1Title: 'Alt. Pair',
          card1LaTeX: '${fmt(ang1)}^\\circ, \\; ${fmt(acute2)}^\\circ',
          card2Title: 'Inner Bend',
          card2LaTeX: '${fmt(innerBend)}^\\circ',
          card3Title: 'Solved x',
          card3LaTeX: '\\mathbf{${fmt(targetX)}^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = ${fmt(targetX)}^\\circ}',
        ),
      );
    } else if (variant == 1) {
      // Variant 1: V-Trough Co-Interior Bend (Ex. 14.1 #5: Fig. 14.20 — 123° & 105° -> y = 132°!)
      final double angL = _parsePos(p1Raw, 'Left Top Obtuse Angle (°)');
      final double angR = _parsePos(p2Raw, 'Right Top Obtuse Angle (°)');
      if (angL >= 180.0 || angR >= 180.0) {
        throw const FormatException('Both upper angles must be strictly less than 180°.');
      }
      final double partL = 180.0 - angL;
      final double partR = 180.0 - angR;
      final double y = partL + partR;

      steps.add(MoreElemStep(
        stepNumber: 1,
        ruleUsed: 'Auxiliary Parallel Line Through Bottom Vertex V',
        title: 'Step 1: Draw a Horizontal Dashed Line Through Bottom Vertex \$V\$ Parallel to BOTH Top Rays!',
        description:
        '• Drawing a parallel line straight through the tip of the V-trough splits angle **\$y\$** into **\$y_1\$** (left) and **\$y_2\$** (right), forming **two C-shapes (co-interior pairs)**!',
        mathLinesLaTeX: ['y = y_1 + y_2 \\quad (\\text{Split by dashed parallel line through } V)'],
        isRuleRecall: true,
      ));
      steps.add(MoreElemStep(
        stepNumber: 2,
        ruleUsed: 'C-Shape Co-Interior Angles (= 180°)',
        title: 'Step 2: Find Left Half \$y_1 = 180^\\circ - ${fmt(angL)}^\\circ = ${fmt(partL)}^\\circ\$ & Right Half \$y_2 = 180^\\circ - ${fmt(angR)}^\\circ = ${fmt(partR)}^\\circ\$!',
        description:
        '• Left C-shape: **\$y_1 = 180^\\circ - ${fmt(angL)}^\\circ = \\mathbf{${fmt(partL)}^\\circ}\$**.\n'
            '• Right C-shape: **\$y_2 = 180^\\circ - ${fmt(angR)}^\\circ = \\mathbf{${fmt(partR)}^\\circ}\$**!',
        mathLinesLaTeX: [
          'y_1 = 180^\\circ - ${fmt(angL)}^\\circ = \\mathbf{${fmt(partL)}^\\circ}',
          'y_2 = 180^\\circ - ${fmt(angR)}^\\circ = \\mathbf{${fmt(partR)}^\\circ}',
        ],
      ));
      steps.add(MoreElemStep(
        stepNumber: 3,
        ruleUsed: 'Add Both Halves',
        title: 'Step 3: Add \$y_1 + y_2\$ to Unlock \$y = ${fmt(y)}^\\circ\$!',
        description:
        '• **\$y = ${fmt(partL)}^\\circ + ${fmt(partR)}^\\circ = \\mathbf{${fmt(y)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\therefore \\; y = ${fmt(partL)}^\\circ + ${fmt(partR)}^\\circ = \\mathbf{${fmt(y)}^\\circ}'],
      ));

      final String hTex = '\\textbf{V-Trough Parallel Bend: } ${fmt(angL)}^\\circ \\& ${fmt(angR)}^\\circ \\implies y = ${fmt(y)}^\\circ';
      return MoreElemResult(
        thmMode: 3,
        variant: 1,
        ruleRecallTitle: 'V-Trough C-Shape Trick: Subtract Each Obtuse Top Angle From 180° & Add!',
        ruleRecallBody: 'One horizontal parallel line at vertex **\$V\$** turns both sides into **C-shape co-interior pairs**!',
        finalAnswersLaTeX: {
          'Left Co-Interior y₁': '${fmt(partL)}^\\circ',
          'Right Co-Interior y₂': '${fmt(partR)}^\\circ',
          'Solved Angle y': '\\mathbf{${fmt(y)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{y = ${fmt(y)}^\\circ}']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          points: const [
            MoreElemPoint(x: -1.6, y: 1.6, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: 1.6, y: 1.6, label: 'B', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: 0.0, y: 0.0, label: 'V', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
          ],
          lines: const [
            MoreElemLine(x1: -3.4, y1: 1.6, x2: -1.6, y2: 1.6, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1),
            MoreElemLine(x1: 1.6, y1: 1.6, x2: 3.4, y2: 1.6, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1),
            MoreElemLine(x1: -1.6, y1: 1.6, x2: 0.0, y2: 0.0, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: 1.6, y1: 1.6, x2: 0.0, y2: 0.0, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: -3.4, y1: 0.0, x2: 3.4, y2: 0.0, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, isDashed: true, parallelChevrons: 1, activeOnSteps: [1, 2]),
          ],
          arcs: [
            MoreElemArc(cx: -1.6, cy: 1.6, radius: 0.65, startAngleRad: math.pi, sweepAngleRad: math.atan2(-1.6, 1.6) + math.pi, stepIndex: 1, role: MoreElemLayerRole.highlightShape, label: '${fmt(angL)}°'),
            MoreElemArc(cx: 1.6, cy: 1.6, radius: 0.65, startAngleRad: math.atan2(-1.6, -1.6) + 2 * math.pi, sweepAngleRad: 2 * math.pi - (math.atan2(-1.6, -1.6) + 2 * math.pi), stepIndex: 1, role: MoreElemLayerRole.highlightShape, label: '${fmt(angR)}°'),
            MoreElemArc(cx: 0.0, cy: 0.0, radius: 0.85, startAngleRad: math.pi / 4, sweepAngleRad: math.pi / 2, stepIndex: 3, role: MoreElemLayerRole.targetResult, label: 'y=${fmt(y)}°', activeOnSteps: const [3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'y = (180^\\circ - ${fmt(angL)}^\\circ) + (180^\\circ - ${fmt(angR)}^\\circ) = ${fmt(y)}^\\circ',
          card1Title: 'Left y₁',
          card1LaTeX: '${fmt(partL)}^\\circ',
          card2Title: 'Right y₂',
          card2LaTeX: '${fmt(partR)}^\\circ',
          card3Title: 'Solved y',
          card3LaTeX: '\\mathbf{${fmt(y)}^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{y = ${fmt(y)}^\\circ}',
        ),
      );
    } else if (variant == 2) {
      // Variant 2: WAEC 2-Bend Reflex Step Rider (Ex. 14.1 #2: Fig. 14.17 — AB ∥ DE, ∠B=43°, reflex ∠C=290° -> x = 153°!)
      final double angB = _parsePos(p1Raw, 'Top Peak Angle ∠ABC (°)');
      final double reflexC = _parsePos(p2Raw, 'Reflex Angle at Bend C (°)');
      if (reflexC <= 180.0 || reflexC >= 360.0) {
        throw const FormatException('Reflex angle at C must be strictly between 180° and 360° (e.g. 290°).');
      }
      final double innerC = 360.0 - reflexC;
      final double remC = innerC - angB;
      if (remC <= 0) {
        throw FormatException('Inner angle at C (${fmt(innerC)}°) must exceed ∠ABC (${fmt(angB)}°) for this configuration.');
      }
      final double x = 180.0 - remC;

      steps.add(MoreElemStep(
        stepNumber: 1,
        ruleUsed: 'Angles at a Point (360°) at Bend C',
        title: 'Step 1: Find Inner Angle \$\\hat{BCD} = 360^\\circ - ${fmt(reflexC)}^\\circ = ${fmt(innerC)}^\\circ\$!',
        description: '• Around point **\$C\$**, full revolution is **\$360^\\circ\$**, so **\$\\hat{BCD} = 360^\\circ - ${fmt(reflexC)}^\\circ = \\mathbf{${fmt(innerC)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\hat{BCD} = 360^\\circ - ${fmt(reflexC)}^\\circ = \\mathbf{${fmt(innerC)}^\\circ}'],
        isRuleRecall: true,
      ));
      steps.add(MoreElemStep(
        stepNumber: 2,
        ruleUsed: 'Auxiliary Parallel Line Through C (CF ∥ AB ∥ DE)',
        title: 'Step 2: Draw \$\\overline{CF} \\parallel \\overline{AB} \\parallel \\overline{DE}\$ — Splits \$${fmt(innerC)}^\\circ\$ Into \$${fmt(angB)}^\\circ\$ + \$${fmt(remC)}^\\circ\$!',
        description:
        '• Draw auxiliary parallel ray **\$\\overline{CF}\$** upward-right from **\$C\$** parallel to **\$\\overline{AB}\$** and **\$\\overline{DE}\$**!\n'
            '• By **Z-shape alternate angles** (**\$\\overline{AB} \\parallel \\overline{CF}\$**): **\$\\hat{BCF} = \\hat{ABC} = ${fmt(angB)}^\\circ\$**.\n'
            '• Remaining right piece: **\$\\hat{FCD} = ${fmt(innerC)}^\\circ - ${fmt(angB)}^\\circ = \\mathbf{${fmt(remC)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '\\hat{BCF} = \\hat{ABC} = ${fmt(angB)}^\\circ \\; (\\text{Alt. } \\angle\\text{s})',
          '\\hat{FCD} = ${fmt(innerC)}^\\circ - ${fmt(angB)}^\\circ = \\mathbf{${fmt(remC)}^\\circ}',
        ],
      ));
      steps.add(MoreElemStep(
        stepNumber: 3,
        ruleUsed: 'C-Shape Co-Interior Angles (CF ∥ DE)',
        title: 'Step 3: Use Co-Interior Angles Between \$\\overline{CF} \\parallel \\overline{DE}\$ → \$x = 180^\\circ - ${fmt(remC)}^\\circ = ${fmt(x)}^\\circ\$!',
        description:
        '• Angles **\$\\hat{FCD} = ${fmt(remC)}^\\circ\$** and **\$x\$** are **co-interior (C-shape)** between **\$\\overline{CF} \\parallel \\overline{DE}\$**:\n'
            '• **\$x = 180^\\circ - ${fmt(remC)}^\\circ = \\mathbf{${fmt(x)}^\\circ}\$**!',
        mathLinesLaTeX: ['x = 180^\\circ - ${fmt(remC)}^\\circ = \\mathbf{${fmt(x)}^\\circ}'],
      ));

      final String hTex = '\\textbf{WAEC 2-Bend Reflex Step: } \\hat{B}=${fmt(angB)}^\\circ, \\; \\text{Ref } C=${fmt(reflexC)}^\\circ \\implies x=${fmt(x)}^\\circ';
      return MoreElemResult(
        thmMode: 3,
        variant: 2,
        ruleRecallTitle: '2-Bend Step Rider: One Parallel Through C Connects AB and DE!',
        ruleRecallBody: 'Draw **\$\\overline{CF} \\parallel \\overline{AB} \\parallel \\overline{DE}\$** at **\$C\$** → Z-shape takes **\$${fmt(angB)}^\\circ\$**, leaving **\$${fmt(remC)}^\\circ\$** co-interior to **\$x\$**!',
        finalAnswersLaTeX: {
          'Inner ∠BCD': '${fmt(innerC)}^\\circ',
          'Remaining ∠FCD': '${fmt(remC)}^\\circ',
          'Solved Angle x': '\\mathbf{${fmt(x)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x = ${fmt(x)}^\\circ}']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          points: const [
            MoreElemPoint(x: -2.4, y: 0.0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 10),
            MoreElemPoint(x: -1.1, y: 2.3, label: 'B', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: 0.4, y: 0.4, label: 'C', stepIndex: 1, labelDx: -8, labelDy: 16, isHighlight: true),
            MoreElemPoint(x: 2.4, y: 0.4, label: 'D', stepIndex: 1, labelDx: 10, labelDy: 16),
            MoreElemPoint(x: 3.7, y: 2.7, label: 'E', stepIndex: 1, labelDx: 14, labelDy: -10),
            MoreElemPoint(x: 1.5, y: 2.35, label: 'F', stepIndex: 2, labelDx: 8, labelDy: -14),
          ],
          lines: const [
            MoreElemLine(x1: -2.4, y1: 0.0, x2: -1.1, y2: 2.3, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1),
            MoreElemLine(x1: -1.1, y1: 2.3, x2: 0.4, y2: 0.4, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: 0.4, y1: 0.4, x2: 2.4, y2: 0.4, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: 2.4, y1: 0.4, x2: 3.7, y2: 2.7, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1),
            MoreElemLine(x1: 0.4, y1: 0.4, x2: 1.5, y2: 2.35, stepIndex: 2, role: MoreElemLayerRole.auxiliaryLine, isDashed: true, arrowEnd: true, parallelChevrons: 1, activeOnSteps: [2, 3]),
          ],
          arcs: [
            MoreElemArc(cx: 2.4, cy: 0.4, radius: 0.72, startAngleRad: math.atan2(2.3, 1.3), sweepAngleRad: math.pi - math.atan2(2.3, 1.3), stepIndex: 3, role: MoreElemLayerRole.targetResult, label: 'x=${fmt(x)}°', activeOnSteps: const [3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\hat{BCD}=${fmt(innerC)}^\\circ \\implies \\hat{FCD}=${fmt(remC)}^\\circ \\implies x=${fmt(x)}^\\circ',
          card1Title: 'Inner ∠C',
          card1LaTeX: '${fmt(innerC)}^\\circ',
          card2Title: 'Split ∠FCD',
          card2LaTeX: '${fmt(remC)}^\\circ',
          card3Title: 'Solved x',
          card3LaTeX: '\\mathbf{${fmt(x)}^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = ${fmt(x)}^\\circ}',
        ),
      );
    } else if (variant == 3) {
      // Variant 3: WAEC 3-Bend Multi-Zig-Zag (Ex. 14.1 #3: Fig. 14.18 — PQ ∥ TU, 50°, 86°, 64° -> x = 100°!)
      final double angQ = _parsePos(p1Raw, '∠PQR (°)');
      final double angR = _parsePos(p2Raw, '∠QRS (°)');
      final double angT = _parsePos(p3Raw, '∠STU (°)');
      final double remR = angR - angQ;
      if (remR <= 0) {
        throw FormatException('∠QRS (${fmt(angR)}°) must exceed ∠PQR (${fmt(angQ)}°) in this zig-zag!');
      }
      final double x = remR + angT;

      steps.add(MoreElemStep(
        stepNumber: 1,
        ruleUsed: 'Draw Parallel Lines Through EVERY Bend (R and S)!',
        title: 'Step 1: Draw Dashed Lines Through \$R\$ and \$S\$ Parallel to \$\\overline{PQ} \\parallel \\overline{TU}\$!',
        description:
        '• For ANY multi-bend zig-zag between two parallel lines (**\$\\overline{PQ} \\parallel \\overline{TU}\$**), draw a parallel line through **each interior corner** (**\$R\$** and **\$S\$**)!',
        mathLinesLaTeX: ['\\text{Draw } l_R \\parallel l_S \\parallel \\overline{PQ} \\parallel \\overline{TU}'],
        isRuleRecall: true,
      ));
      steps.add(MoreElemStep(
        stepNumber: 2,
        ruleUsed: 'Propagate Alternate Angles From Q → R!',
        title: 'Step 2: Split \$\\hat{QRS} = ${fmt(angR)}^\\circ\$ at \$R\$ → Left = \$${fmt(angQ)}^\\circ\$, Right = \$${fmt(remR)}^\\circ\$!',
        description:
        '• Z-shape from **\$Q\$** to **\$R\$**: left part at **\$R\$** equals **\$${fmt(angQ)}^\\circ\$**.\n'
            '• Remaining right part at **\$R\$** = **\$${fmt(angR)}^\\circ - ${fmt(angQ)}^\\circ = \\mathbf{${fmt(remR)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\text{Right Part at } R = ${fmt(angR)}^\\circ - ${fmt(angQ)}^\\circ = \\mathbf{${fmt(remR)}^\\circ}'],
      ));
      steps.add(MoreElemStep(
        stepNumber: 3,
        ruleUsed: 'Propagate Both Z-Shapes Into Bend S → Unlock x!',
        title: 'Step 3: Add Both Alternate Angles Meeting at \$S\$ → \$x = ${fmt(remR)}^\\circ + ${fmt(angT)}^\\circ = ${fmt(x)}^\\circ\$!',
        description:
        '• Left Z-shape from **\$R\$** brings **\$${fmt(remR)}^\\circ\$** into **\$S\$**.\n'
            '• Right Z-shape from **\$T\$** brings **\$${fmt(angT)}^\\circ\$** into **\$S\$**.\n'
            '• Adding both parts gives **\$x = ${fmt(remR)}^\\circ + ${fmt(angT)}^\\circ = \\mathbf{${fmt(x)}^\\circ}\$**!\n'
            '• **Master Zig-Zag Check (Sum of Left-Pointing ∠s = Sum of Right-Pointing ∠s!):** **\$${fmt(angQ)}^\\circ + x = ${fmt(angR)}^\\circ + ${fmt(angT)}^\\circ \\implies x = ${fmt(angR + angT - angQ)}^\\circ\$** ✓!',
        mathLinesLaTeX: [
          'x = ${fmt(remR)}^\\circ + ${fmt(angT)}^\\circ = \\mathbf{${fmt(x)}^\\circ}',
          '\\text{Zig-Zag Check: } ${fmt(angQ)}^\\circ + ${fmt(x)}^\\circ = ${fmt(angR)}^\\circ + ${fmt(angT)}^\\circ = \\mathbf{${fmt(angR + angT)}^\\circ} \\; \\checkmark',
        ],
      ));

      final String hTex = '\\textbf{WAEC 3-Bend Zig-Zag: } ${fmt(angQ)}^\\circ, \\; ${fmt(angR)}^\\circ, \\; ${fmt(angT)}^\\circ \\implies x = ${fmt(x)}^\\circ';
      return MoreElemResult(
        thmMode: 3,
        variant: 3,
        ruleRecallTitle: 'Multi-Zig-Zag Golden Shortcut: Sum of Peaks = Sum of Valleys!',
        ruleRecallBody: 'Parallel lines at every corner prove **\$\\hat{Q} + x = \\hat{R} + \\hat{T}\$** — so **\$x = ${fmt(angR)}^\\circ + ${fmt(angT)}^\\circ - ${fmt(angQ)}^\\circ = ${fmt(x)}^\\circ\$**!',
        finalAnswersLaTeX: {
          'Remaining Angle at R': '${fmt(remR)}^\\circ',
          'Solved Angle x': '\\mathbf{${fmt(x)}^\\circ}',
          'Zig-Zag Check': '${fmt(angQ)}^\\circ + ${fmt(x)}^\\circ = ${fmt(angR)}^\\circ + ${fmt(angT)}^\\circ \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x = ${fmt(x)}^\\circ}']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          points: const [
            MoreElemPoint(x: -3.2, y: 2.2, label: 'P', stepIndex: 1, labelDx: -12, labelDy: -10),
            MoreElemPoint(x: -2.0, y: 0.0, label: 'Q', stepIndex: 1, labelDx: 0, labelDy: 16),
            MoreElemPoint(x: -0.6, y: 1.6, label: 'R', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: 0.8, y: 0.4, label: 'S', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            MoreElemPoint(x: 2.2, y: 2.1, label: 'T', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: 3.4, y: -0.1, label: 'U', stepIndex: 1, labelDx: 12, labelDy: 10),
          ],
          lines: const [
            MoreElemLine(x1: -3.2, y1: 2.2, x2: -2.0, y2: 0.0, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2),
            MoreElemLine(x1: -2.0, y1: 0.0, x2: -0.6, y2: 1.6, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: -0.6, y1: 1.6, x2: 0.8, y2: 0.4, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: 0.8, y1: 0.4, x2: 2.2, y2: 2.1, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: 2.2, y1: 2.1, x2: 3.4, y2: -0.1, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2),
            // Auxiliary parallels through R and S (slope = -2.2 / 1.2)
            MoreElemLine(x1: -1.2, y1: 2.7, x2: 0.2, y2: 0.13, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, isDashed: true, parallelChevrons: 2, activeOnSteps: [1, 2]),
            MoreElemLine(x1: 0.2, y1: 1.5, x2: 1.4, y2: -0.7, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, isDashed: true, parallelChevrons: 2, activeOnSteps: [1, 3]),
          ],
          arcs: [
            MoreElemArc(cx: 0.8, cy: 0.4, radius: 0.72, startAngleRad: math.atan2(1.7, 1.4), sweepAngleRad: math.atan2(1.2, -1.4) - math.atan2(1.7, 1.4), stepIndex: 3, role: MoreElemLayerRole.targetResult, label: 'x=${fmt(x)}°', activeOnSteps: const [3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'x = (${fmt(angR)}^\\circ - ${fmt(angQ)}^\\circ) + ${fmt(angT)}^\\circ = ${fmt(x)}^\\circ',
          card1Title: 'Split at R',
          card1LaTeX: '${fmt(remR)}^\\circ',
          card2Title: 'Alt. From T',
          card2LaTeX: '${fmt(angT)}^\\circ',
          card3Title: 'Solved x',
          card3LaTeX: '\\mathbf{${fmt(x)}^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = ${fmt(x)}^\\circ}',
        ),
      );
    } else {
      // Variant 4: WAEC Parallel Ray + Transversal Fork (Ex. 14.1 #6: Fig. 14.21 — AB ∥ CD, ∠ABE=105°, ∠CDB=48° -> x = 123°!)
      final double abe = _parsePos(p1Raw, 'Angle ∠ABE (°)');
      final double cdb = _parsePos(p2Raw, 'Angle ∠CDB (°)');
      if (abe >= 180.0 || cdb >= 180.0) {
        throw const FormatException('Both given angles must be strictly less than 180°.');
      }
      final double ebg = 180.0 - abe;
      final double gbd = cdb;
      final double x = ebg + gbd;

      steps.add(MoreElemStep(
        stepNumber: 1,
        ruleUsed: 'Extend Parallel Line AB Straight Past B to G!',
        title: 'Step 1: Extend Horizontal Line \$\\overline{AB}\$ Rightward to \$G\$ → Splits \$x\$ Into \$\\hat{EBG} + \\hat{GBD}\$!',
        description:
        '• Extend **\$\\overline{AB}\$** straight past **\$B\$** to **\$G\$** (still parallel to **\$\\overline{CD}\$**!).\n'
            '• Now **\$x = \\hat{EBD}\$** splits neatly into **upper part \$\\hat{EBG}\$** and **lower part \$\\hat{GBD}\$**!',
        mathLinesLaTeX: ['x = \\hat{EBG} + \\hat{GBD}'],
        isRuleRecall: true,
      ));
      steps.add(MoreElemStep(
        stepNumber: 2,
        ruleUsed: 'Straight Line ABG (180°) & Z-Shape Alternate Angles',
        title: 'Step 2: Find \$\\hat{EBG} = ${fmt(ebg)}^\\circ\$ (Straight Line) & \$\\hat{GBD} = ${fmt(gbd)}^\\circ\$ (Alternate ∠)!',
        description:
        '• Along straight line **\$ABG\$**: **\$\\hat{EBG} = 180^\\circ - ${fmt(abe)}^\\circ = \\mathbf{${fmt(ebg)}^\\circ}\$**.\n'
            '• By **Z-shape alternate angles** (**\$\\overline{BG} \\parallel \\overline{CD}\$**, transversal **\$BD\$**): **\$\\hat{GBD} = \\hat{CDB} = \\mathbf{${fmt(gbd)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '\\hat{EBG} = 180^\\circ - ${fmt(abe)}^\\circ = \\mathbf{${fmt(ebg)}^\\circ}',
          '\\hat{GBD} = \\hat{CDB} = \\mathbf{${fmt(gbd)}^\\circ} \\; (\\text{Alt. } \\angle\\text{s})',
        ],
      ));
      steps.add(MoreElemStep(
        stepNumber: 3,
        ruleUsed: 'Add Both Parts at Vertex B',
        title: 'Step 3: Add \$\\hat{EBG} + \\hat{GBD}\$ → \$x = ${fmt(x)}^\\circ\$!',
        description: '• **\$x = ${fmt(ebg)}^\\circ + ${fmt(gbd)}^\\circ = \\mathbf{${fmt(x)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\therefore \\; x = ${fmt(ebg)}^\\circ + ${fmt(gbd)}^\\circ = \\mathbf{${fmt(x)}^\\circ}'],
      ));

      final String hTex = '\\textbf{WAEC Parallel Fork: } \\hat{ABE}=${fmt(abe)}^\\circ, \\; \\hat{CDB}=${fmt(cdb)}^\\circ \\implies x=${fmt(x)}^\\circ';
      return MoreElemResult(
        thmMode: 3,
        variant: 4,
        ruleRecallTitle: 'Extending Parallel Line AB Past B Unlocks BOTH Parts of x!',
        ruleRecallBody: 'Straight line **\$ABG\$** gives upper part **\$180^\\circ - ${fmt(abe)}^\\circ\$**, and Z-shape with **\$\\overline{CD}\$** gives lower part **\$${fmt(cdb)}^\\circ\$**!',
        finalAnswersLaTeX: {
          'Upper Part ∠EBG': '${fmt(ebg)}^\\circ',
          'Lower Part ∠GBD': '${fmt(gbd)}^\\circ',
          'Solved Angle x': '\\mathbf{${fmt(x)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x = ${fmt(x)}^\\circ}']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          points: const [
            MoreElemPoint(x: -2.4, y: 1.4, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 2),
            MoreElemPoint(x: 1.0, y: 1.4, label: 'B', stepIndex: 1, labelDx: -10, labelDy: 16, isHighlight: true),
            MoreElemPoint(x: 3.2, y: 1.4, label: 'G', stepIndex: 1, labelDx: 14, labelDy: 2),
            MoreElemPoint(x: -2.4, y: -0.4, label: 'C', stepIndex: 1, labelDx: -14, labelDy: 2),
            MoreElemPoint(x: 2.6, y: -0.4, label: 'D', stepIndex: 1, labelDx: 14, labelDy: 6),
            MoreElemPoint(x: 2.0, y: 2.9, label: 'E', stepIndex: 1, labelDx: 12, labelDy: -10),
          ],
          lines: const [
            MoreElemLine(x1: -2.4, y1: 1.4, x2: 1.0, y2: 1.4, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1),
            MoreElemLine(x1: 1.0, y1: 1.4, x2: 3.2, y2: 1.4, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, isDashed: true, arrowEnd: true, parallelChevrons: 1, activeOnSteps: [1, 2]),
            MoreElemLine(x1: -2.4, y1: -0.4, x2: 2.6, y2: -0.4, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1),
            MoreElemLine(x1: 1.0, y1: 1.4, x2: 2.0, y2: 2.9, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: 1.0, y1: 1.4, x2: 2.6, y2: -0.4, stepIndex: 1, role: MoreElemLayerRole.baseShape),
          ],
          arcs: [
            MoreElemArc(cx: 1.0, cy: 1.4, radius: 0.78, startAngleRad: math.atan2(-1.8, 1.6), sweepAngleRad: math.atan2(1.5, 1.0) - math.atan2(-1.8, 1.6), stepIndex: 3, role: MoreElemLayerRole.targetResult, label: 'x=${fmt(x)}°', labelRadiusOffset: 0.62, activeOnSteps: const [3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'x = (180^\\circ - ${fmt(abe)}^\\circ) + ${fmt(cdb)}^\\circ = ${fmt(x)}^\\circ',
          card1Title: '∠EBG (Line)',
          card1LaTeX: '${fmt(ebg)}^\\circ',
          card2Title: '∠GBD (Alt.)',
          card2LaTeX: '${fmt(gbd)}^\\circ',
          card3Title: 'Solved x',
          card3LaTeX: '\\mathbf{${fmt(x)}^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = ${fmt(x)}^\\circ}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 4: EQUAL-AREA RIDERS BETWEEN PARALLELS (Ex. 6 & Ex. 14.1 #8a, #8b, #10)
  // ===========================================================================
  static MoreElemResult _solveEqualAreaRiders({required int variant}) {
    if (variant == 0) {
      // Example 6 (Fig. 14.16): XZ ∥ PQ -> △XQP = △YQP = △ZQP!
      final List<MoreElemStep> steps = const [
        MoreElemStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 10 (Same Base + Same Parallels)',
          title: 'Step 1: Spot Common Base \$\\overline{PQ}\$ & Parallel Top Rail \$\\overline{XZ} \\parallel \\overline{PQ}\$!',
          description:
          '• All three tips **\$X, Y, Z\$** sit on the exact same line parallel to base **\$\\overline{PQ}\$** — so all three triangles share identical base **\$|PQ|\$** and identical perpendicular height **\$h\$**!',
          mathLinesLaTeX: ['\\overline{XZ} \\parallel \\overline{PQ} \\implies \\text{Same base } |PQ| \\text{ \\& same height } h'],
          isRuleRecall: true,
        ),
        MoreElemStep(
          stepNumber: 2,
          ruleUsed: 'List All Equal-Area Triangles',
          title: 'Step 2: Conclude \$\\text{Area}(\\triangle XQP) = \\text{Area}(\\triangle YQP) = \\text{Area}(\\triangle ZQP)\$!',
          description: '• By **Theorem 10**, all three triangles have the **exact same area** (**\$\\frac{1}{2} \\times |PQ| \\times h\$**)!',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\triangle XQP = \\triangle YQP = \\triangle ZQP} \\quad (\\text{Equal in area})'],
        ),
      ];
      const String hTex = '\\textbf{Equal-Area Triangles: } \\overline{XZ} \\parallel \\overline{PQ} \\implies \\triangle XQP = \\triangle YQP = \\triangle ZQP';
      return MoreElemResult(
        thmMode: 4,
        variant: 0,
        ruleRecallTitle: 'Sliding a Triangle\'s Tip Along a Parallel Line NEVER Changes Its Area!',
        ruleRecallBody: 'Whether the tip sits at **\$X\$**, **\$Y\$**, or **\$Z\$**, the base **\$|PQ|\$** and height **\$h\$** stay identical!',
        finalAnswersLaTeX: const {
          'Equal-Area Triangles': '\\mathbf{\\triangle XQP = \\triangle YQP = \\triangle ZQP}',
          'Reason': '\\text{Same base } \\overline{PQ}, \\text{ between } \\overline{XZ} \\parallel \\overline{PQ}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\triangle XQP = \\triangle YQP = \\triangle ZQP}']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          fills: const [
            MoreElemFilledRegion(vertices: [(x: 0.0, y: 2.5), (x: 1.5, y: 0.0), (x: 3.7, y: 0.0)], stepIndex: 2, role: MoreElemLayerRole.highlightShape),
            MoreElemFilledRegion(vertices: [(x: 2.4, y: 2.5), (x: 1.5, y: 0.0), (x: 3.7, y: 0.0)], stepIndex: 2, role: MoreElemLayerRole.targetResult),
          ],
          points: const [
            MoreElemPoint(x: 0.0, y: 2.5, label: 'X', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: 2.4, y: 2.5, label: 'Y', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: 4.8, y: 2.5, label: 'Z', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: 1.5, y: 0.0, label: 'P', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            MoreElemPoint(x: 3.7, y: 0.0, label: 'Q', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
          ],
          lines: const [
            MoreElemLine(x1: -0.4, y1: 2.5, x2: 5.2, y2: 2.5, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, parallelChevrons: 1),
            MoreElemLine(x1: 0.4, y1: 0.0, x2: 4.8, y2: 0.0, stepIndex: 1, role: MoreElemLayerRole.targetResult, parallelChevrons: 1, midLabel: 'Common Base PQ', labelOffsetY: 16),
            MoreElemLine(x1: 0.0, y1: 2.5, x2: 1.5, y2: 0.0, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: 0.0, y1: 2.5, x2: 3.7, y2: 0.0, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: 2.4, y1: 2.5, x2: 1.5, y2: 0.0, stepIndex: 1, role: MoreElemLayerRole.highlightShape),
            MoreElemLine(x1: 2.4, y1: 2.5, x2: 3.7, y2: 0.0, stepIndex: 1, role: MoreElemLayerRole.highlightShape),
            MoreElemLine(x1: 4.8, y1: 2.5, x2: 1.5, y2: 0.0, stepIndex: 1, role: MoreElemLayerRole.targetResult),
            MoreElemLine(x1: 4.8, y1: 2.5, x2: 3.7, y2: 0.0, stepIndex: 1, role: MoreElemLayerRole.targetResult),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{All 3 tips } X, Y, Z \\text{ lie on the same parallel rail } \\overline{XZ} \\parallel \\overline{PQ}',
          card1Title: 'Common Base',
          card1LaTeX: '\\overline{PQ}',
          card2Title: 'Parallel Rail',
          card2LaTeX: '\\overline{XZ} \\parallel \\overline{PQ}',
          card3Title: 'Equal Areas',
          card3LaTeX: '\\triangle XQP = \\triangle YQP = \\triangle ZQP',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\triangle XQP = \\triangle YQP = \\triangle ZQP}',
        ),
      );
    } else if (variant == 1) {
      // Ex. 14.1 #8a (Fig. 14.23a): XY ∥ QZ -> △XYZ = △XYQ (same base XY) & subtracting shared △XPY gives △YPZ = △XPQ!
      final List<MoreElemStep> steps = const [
        MoreElemStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 10 on Common Base XY (XY ∥ QZ)',
          title: 'Step 1: Match \$\\triangle XYZ\$ With \$\\triangle XYQ\$ Standing on Common Base \$\\overline{XY}\$!',
          description:
          '• Notice vertical parallel arrows (`>`) mark **\$\\overline{XY} \\parallel \\overline{QZ}\$**!\n'
              '• Both **\$\\triangle XYZ\$** and **\$\\triangle XYQ\$** stand on base **\$\\overline{XY}\$** and reach parallel line **\$\\overline{QZ}\$**, so by **Theorem 10**: **\$\\text{Area}(\\triangle XYZ) = \\text{Area}(\\triangle XYQ)\$**!',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\text{Area}(\\triangle XYZ) = \\text{Area}(\\triangle XYQ)} \\quad (\\text{Same base } \\overline{XY}, \\; \\overline{XY}\\parallel\\overline{QZ})'],
          isRuleRecall: true,
        ),
        MoreElemStep(
          stepNumber: 2,
          ruleUsed: 'Bonus: Subtract Shared Triangle △XPY!',
          title: 'Step 2 (Bonus): Subtracting Shared Left Triangle \$\\triangle XPY\$ Proves \$\\text{Area}(\\triangle YPZ) = \\text{Area}(\\triangle XPQ)\$!',
          description:
          '• Both **\$\\triangle XYZ\$** and **\$\\triangle XYQ\$** contain **\$\\triangle XPY\$** — removing **\$\\triangle XPY\$** from both leaves equal-area "butterfly wings" **\$\\triangle YPZ\$** and **\$\\triangle XPQ\$**!',
          mathLinesLaTeX: ['\\text{Area}(\\triangle YPZ) = \\text{Area}(\\triangle XPQ) \\quad (\\text{Subtract shared } \\triangle XPY)'],
        ),
      ];
      const String hTex = '\\textbf{Equal-Area Rider (Trapezium Diagonals): } \\overline{XY} \\parallel \\overline{QZ}';
      return MoreElemResult(
        thmMode: 4,
        variant: 1,
        ruleRecallTitle: 'Trapezium Diagonals Always Create Two Equal-Area Pairs!',
        ruleRecallBody: '1) **\$\\triangle XYZ = \\triangle XYQ\$** (Theorem 10 directly). 2) Subtracting shared **\$\\triangle XPY\$** gives **\$\\triangle YPZ = \\triangle XPQ\$**!',
        finalAnswersLaTeX: const {
          'Equal to △XYZ': '\\mathbf{\\triangle XYQ}',
          'Bonus Butterfly Wings': '\\triangle YPZ = \\triangle XPQ',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\text{Area}(\\triangle XYZ) = \\text{Area}(\\triangle XYQ)}']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          fills: const [
            MoreElemFilledRegion(vertices: [(x: 0, y: 2.2), (x: 0, y: 0.4), (x: 2.8, y: -0.2)], stepIndex: 1, role: MoreElemLayerRole.highlightShape, activeOnSteps: [1]),
            MoreElemFilledRegion(vertices: [(x: 0, y: 2.2), (x: 0, y: 0.4), (x: 2.8, y: 2.8)], stepIndex: 1, role: MoreElemLayerRole.targetResult, activeOnSteps: [1]),
          ],
          points: const [
            MoreElemPoint(x: 0, y: 2.2, label: 'X', stepIndex: 1, labelDx: -14, labelDy: -10),
            MoreElemPoint(x: 0, y: 0.4, label: 'Y', stepIndex: 1, labelDx: -14, labelDy: 12),
            MoreElemPoint(x: 2.8, y: 2.8, label: 'Q', stepIndex: 1, labelDx: 12, labelDy: -12),
            MoreElemPoint(x: 2.8, y: -0.2, label: 'Z', stepIndex: 1, labelDx: 12, labelDy: 14),
            MoreElemPoint(x: 1.05, y: 1.3, label: 'P', stepIndex: 2, labelDx: 14, labelDy: 0, isHighlight: true),
          ],
          lines: const [
            MoreElemLine(x1: 0, y1: 0.4, x2: 0, y2: 2.2, stepIndex: 1, role: MoreElemLayerRole.targetResult, parallelChevrons: 1, midLabel: 'Base XY'),
            MoreElemLine(x1: 2.8, y1: -0.2, x2: 2.8, y2: 2.8, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, parallelChevrons: 1),
            MoreElemLine(x1: 0, y1: 2.2, x2: 2.8, y2: 2.8, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: 0, y1: 0.4, x2: 2.8, y2: -0.2, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: 0, y1: 2.2, x2: 2.8, y2: -0.2, stepIndex: 1, role: MoreElemLayerRole.highlightShape),
            MoreElemLine(x1: 0, y1: 0.4, x2: 2.8, y2: 2.8, stepIndex: 1, role: MoreElemLayerRole.targetResult),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\triangle XYZ = \\triangle XYQ \\quad (\\text{Same base } \\overline{XY}, \\; \\overline{XY}\\parallel\\overline{QZ})',
          card1Title: 'Common Base',
          card1LaTeX: '\\overline{XY}',
          card2Title: 'Equal to △XYZ',
          card2LaTeX: '\\mathbf{\\triangle XYQ}',
          card3Title: 'Bonus Pair',
          card3LaTeX: '\\triangle YPZ = \\triangle XPQ',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\triangle XYZ = \\triangle XYQ}',
        ),
      );
    } else if (variant == 2) {
      // Ex. 14.1 #8b (Fig. 14.23b): XR ∥ PY -> △XYP = △RYP (same base PY) -> add △PYZ -> △XYZ = △RPZ!
      final List<MoreElemStep> steps = const [
        MoreElemStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 10 on Common Base PY (XR ∥ PY)',
          title: 'Step 1: Spot Parallel Lines \$\\overline{XR} \\parallel \\overline{PY}\$ → \$\\text{Area}(\\triangle XYP) = \\text{Area}(\\triangle RYP)\$!',
          description:
          '• Notice **\$\\overline{XR} \\parallel \\overline{PY}\$** (`>`).\n'
              '• Both **\$\\triangle XYP\$** and **\$\\triangle RYP\$** stand on the **same base \$\\overline{PY}\$** between the same parallels, so **\$\\text{Area}(\\triangle XYP) = \\text{Area}(\\triangle RYP)\$**!',
          mathLinesLaTeX: ['\\text{Area}(\\triangle XYP) = \\text{Area}(\\triangle RYP) \\quad (\\text{Same base } \\overline{PY}, \\; \\overline{XR}\\parallel\\overline{PY})'],
          isRuleRecall: true,
        ),
        MoreElemStep(
          stepNumber: 2,
          ruleUsed: 'Add Shared Right Triangle △PYZ to Both Sides!',
          title: 'Step 2: Add Shared \$\\triangle PYZ\$ to Both Equal Areas → \$\\text{Area}(\\triangle XYZ) = \\text{Area}(\\triangle RPZ)\$!',
          description:
          '• Add **\$\\text{Area}(\\triangle PYZ)\$** to **\$\\triangle XYP\$** → forms **\$\\triangle XYZ\$**!\n'
              '• Add **\$\\text{Area}(\\triangle PYZ)\$** to **\$\\triangle RYP\$** → forms **\$\\triangle RPZ\$**!\n'
              '• Therefore **\$\\text{Area}(\\triangle XYZ) = \\text{Area}(\\triangle RPZ)\$** ✓!',
          mathLinesLaTeX: [
            '\\text{Area}(\\triangle XYP) + \\text{Area}(\\triangle PYZ) = \\text{Area}(\\triangle RYP) + \\text{Area}(\\triangle PYZ)',
            '\\therefore \\; \\mathbf{\\text{Area}(\\triangle XYZ) = \\text{Area}(\\triangle RPZ)}',
          ],
        ),
      ];
      const String hTex = '\\textbf{Equal-Area Rider (Add Shared △): } \\overline{XR} \\parallel \\overline{PY} \\implies \\triangle XYZ = \\triangle RPZ';
      return MoreElemResult(
        thmMode: 4,
        variant: 2,
        ruleRecallTitle: 'Adding a Shared Piece Turns Two Equal Triangles Into Larger Equal Triangles!',
        ruleRecallBody: '**\$\\triangle XYP = \\triangle RYP\$** (Theorem 10) + shared **\$\\triangle PYZ\$** gives **\$\\triangle XYZ = \\triangle RPZ\$**!',
        finalAnswersLaTeX: const {
          'Base Step (Thm 10)': '\\triangle XYP = \\triangle RYP',
          'Shared Added Piece': '+ \\; \\triangle PYZ',
          'Equal to △XYZ': '\\mathbf{\\triangle RPZ}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\text{Area}(\\triangle XYZ) = \\text{Area}(\\triangle RPZ)}']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          fills: const [
            MoreElemFilledRegion(vertices: [(x: 0, y: 2.6), (x: 1.6, y: 0.4), (x: 1.6, y: 2.0)], stepIndex: 1, role: MoreElemLayerRole.highlightShape, activeOnSteps: [1]),
            MoreElemFilledRegion(vertices: [(x: 0, y: -0.2), (x: 1.6, y: 0.4), (x: 1.6, y: 2.0)], stepIndex: 1, role: MoreElemLayerRole.targetResult, activeOnSteps: [1]),
            MoreElemFilledRegion(vertices: [(x: 1.6, y: 2.0), (x: 1.6, y: 0.4), (x: 4.2, y: 1.1)], stepIndex: 2, role: MoreElemLayerRole.auxiliaryLine, activeOnSteps: [2]),
          ],
          points: const [
            MoreElemPoint(x: 0, y: 2.6, label: 'X', stepIndex: 1, labelDx: -14, labelDy: -10),
            MoreElemPoint(x: 0, y: -0.2, label: 'R', stepIndex: 1, labelDx: -14, labelDy: 14),
            MoreElemPoint(x: 1.6, y: 2.0, label: 'P', stepIndex: 1, labelDx: 0, labelDy: -16, isHighlight: true),
            MoreElemPoint(x: 1.6, y: 0.4, label: 'Y', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            MoreElemPoint(x: 4.2, y: 1.1, label: 'Z', stepIndex: 1, labelDx: 14, labelDy: 0),
          ],
          lines: const [
            MoreElemLine(x1: 0, y1: -0.2, x2: 0, y2: 2.6, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1),
            MoreElemLine(x1: 1.6, y1: 0.4, x2: 1.6, y2: 2.0, stepIndex: 1, role: MoreElemLayerRole.targetResult, parallelChevrons: 1),
            MoreElemLine(x1: 0, y1: 2.6, x2: 4.2, y2: 1.1, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: 0, y1: -0.2, x2: 4.2, y2: 1.1, stepIndex: 1, role: MoreElemLayerRole.baseShape),
            MoreElemLine(x1: 0, y1: 2.6, x2: 1.6, y2: 0.4, stepIndex: 1, role: MoreElemLayerRole.highlightShape),
            MoreElemLine(x1: 0, y1: -0.2, x2: 1.6, y2: 2.0, stepIndex: 1, role: MoreElemLayerRole.targetResult),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\triangle XYP = \\triangle RYP \\; (+ \\triangle PYZ) \\implies \\triangle XYZ = \\triangle RPZ',
          card1Title: 'Common Base',
          card1LaTeX: '\\overline{PY}',
          card2Title: 'Added Piece',
          card2LaTeX: '\\triangle PYZ',
          card3Title: 'Equal to △XYZ',
          card3LaTeX: '\\mathbf{\\triangle RPZ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Area}(\\triangle XYZ) = \\text{Area}(\\triangle RPZ)}',
        ),
      );
    } else {
      // Variant 3: WAEC Ex. 14.1 #10 (Fig. 14.24) — Rhombus KTMP, XY ∥ TM, RS ∥ PM, |XT| = |TS| -> Name ∥gm equal in area to RSMP!
      final List<MoreElemStep> steps = const [
        MoreElemStep(
          stepNumber: 1,
          ruleUsed: 'Rhombus Equal Sides & Equal Altitudes',
          title: 'Step 1: Use Rhombus \$KTMP\$ Equal Sides (\$|KT| = |TM| = |MP| = |PK| = s\$)!',
          description:
          '• All 4 sides of rhombus **\$KTMP\$** have identical length **\$s\$**, and **\$|XT| = |TS|\$** (given!).\n'
              '• Subtracting equal segments from equal rhombus sides gives: **\$|KX| = |KT| - |XT| = |TM| - |TS| = |SM|\$**!',
          mathLinesLaTeX: ['|KX| = s - |XT| = s - |TS| = |SM|'],
          isRuleRecall: true,
        ),
        MoreElemStep(
          stepNumber: 2,
          ruleUsed: 'Compare Parallelograms RSMP and KXYP',
          title: 'Step 2: Compare Dimensions of Parallelogram \$RSMP\$ & Parallelogram \$KXYP\$!',
          description:
          '• **Parallelogram \$RSMP\$** has sides **\$|PM| = s\$** and **\$|SM| = s - |TS|\$** with corner angle **\$\\hat{M}\$**.\n'
              '• **Parallelogram \$KXYP\$** has sides **\$|KP| = s\$** and **\$|KX| = |PY| = s - |XT|\$** with corner angle **\$\\hat{P} = 180^\\circ - \\hat{M}\$** (so **\$\\sin(\\hat{P}) = \\sin(\\hat{M})\$**!).\n'
              '• Both parallelograms have identical side lengths and identical perpendicular heights — therefore **\$\\text{Area}(KXYP) = \\text{Area}(RSMP)\$** ✓!',
          mathLinesLaTeX: [
            '\\text{Area}(RSMP) = |PM| \\cdot |SM| \\sin\\hat{M} = |KP| \\cdot |KX| \\sin\\hat{P} = \\text{Area}(KXYP)',
            '\\therefore \\; \\mathbf{\\text{Parallelogram } KXYP \\text{ is equal in area to } RSMP!}',
          ],
        ),
      ];
      const String hTex = '\\textbf{WAEC Rhombus Sub-}\\parallel\\textbf{gms: } \\text{Area}(KXYP) = \\text{Area}(RSMP)';
      return MoreElemResult(
        thmMode: 4,
        variant: 3,
        ruleRecallTitle: 'Rhombus Symmetry Makes Perpendicular Sub-Parallelograms Match!',
        ruleRecallBody: 'Since **\$|KT| = |TM|\$** and **\$|XT| = |TS|\$**, the remaining strips **\$KXYP\$** and **\$RSMP\$** are congruent parallelograms with equal area!',
        finalAnswersLaTeX: const {
          'Equal to RSMP': '\\mathbf{\\text{Parallelogram } KXYP}',
          'Bonus Equal Pair': '\\text{Parallelogram } KTSR = XYMT',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\text{Area}(KXYP) = \\text{Area}(RSMP)}']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          fills: const [
            MoreElemFilledRegion(vertices: [(x: 0.72, y: 2.1), (x: 3.72, y: 2.1), (x: 3.0, y: 0.0), (x: 0.0, y: 0.0)], stepIndex: 1, role: MoreElemLayerRole.highlightShape, activeOnSteps: [2]),
            MoreElemFilledRegion(vertices: [(x: 0.9, y: 2.65), (x: 3.2, y: 2.65), (x: 2.3, y: 0.0), (x: 0.0, y: 0.0)], stepIndex: 2, role: MoreElemLayerRole.targetResult, activeOnSteps: [2]),
          ],
          points: const [
            MoreElemPoint(x: 0.0, y: 0.0, label: 'P', stepIndex: 1, labelDx: -14, labelDy: 14),
            MoreElemPoint(x: 3.0, y: 0.0, label: 'M', stepIndex: 1, labelDx: 14, labelDy: 14),
            MoreElemPoint(x: 3.9, y: 2.65, label: 'T', stepIndex: 1, labelDx: 14, labelDy: -14),
            MoreElemPoint(x: 0.9, y: 2.65, label: 'K', stepIndex: 1, labelDx: -14, labelDy: -14),
            MoreElemPoint(x: 3.2, y: 2.65, label: 'X', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: 2.3, y: 0.0, label: 'Y', stepIndex: 1, labelDx: 0, labelDy: 16),
            MoreElemPoint(x: 0.72, y: 2.1, label: 'R', stepIndex: 1, labelDx: -14, labelDy: 0),
            MoreElemPoint(x: 3.72, y: 2.1, label: 'S', stepIndex: 1, labelDx: 14, labelDy: 0),
          ],
          lines: const [
            MoreElemLine(x1: 0.0, y1: 0.0, x2: 3.0, y2: 0.0, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1),
            MoreElemLine(x1: 0.9, y1: 2.65, x2: 3.9, y2: 2.65, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1),
            MoreElemLine(x1: 0.0, y1: 0.0, x2: 0.9, y2: 2.65, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2),
            MoreElemLine(x1: 3.0, y1: 0.0, x2: 3.9, y2: 2.65, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2),
            MoreElemLine(x1: 0.72, y1: 2.1, x2: 3.72, y2: 2.1, stepIndex: 1, role: MoreElemLayerRole.highlightShape, parallelChevrons: 1, activeOnSteps: [2]),
            MoreElemLine(x1: 2.3, y1: 0.0, x2: 3.2, y2: 2.65, stepIndex: 1, role: MoreElemLayerRole.targetResult, parallelChevrons: 2, activeOnSteps: [2]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '|XT| = |TS| \\implies |KX| = |SM| \\implies \\text{Area}(KXYP) = \\text{Area}(RSMP)',
          card1Title: 'Given',
          card1LaTeX: '|XT| = |TS|',
          card2Title: 'Remaining',
          card2LaTeX: '|KX| = |SM|',
          card3Title: 'Answer',
          card3LaTeX: '\\mathbf{KXYP}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Parallelogram } KXYP = \\text{Parallelogram } RSMP}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 5: PARALLELOGRAM & TRIANGLE AREA-HEIGHT-PYTHAGORAS (Ex. 14.1 #9, #13, #19)
  // ===========================================================================
  static MoreElemResult _solveAreaHeightPythagoras({
    required int variant,
    required String p1Raw,
    required String p2Raw,
  }) {
    final List<MoreElemStep> steps = [];

    if (variant == 0) {
      // Ex. 14.1 #9: Area = 96, Base = 8 -> Height = 12 cm
      final double area = _parsePos(p1Raw, 'Parallelogram Area (cm²)');
      final double base = _parsePos(p2Raw, 'Base Length |UV| (cm)');
      final double h = area / base;

      steps.add(MoreElemStep(
        stepNumber: 1,
        ruleUsed: 'Area of Parallelogram = Base × Height',
        title: 'Step 1: Substitute Area = \$${fmt(area)}\\text{ cm}^2\$ & Base = \$${fmt(base)}\\text{ cm}\$ Into \$A = b \\times h\$',
        description: '• **\$${fmt(area)} = ${fmt(base)} \\times h\$**.',
        mathLinesLaTeX: ['${fmt(area)} = ${fmt(base)} \\times h'],
        isRuleRecall: true,
      ));
      steps.add(MoreElemStep(
        stepNumber: 2,
        ruleUsed: 'Divide by Base',
        title: 'Step 2: Divide \$${fmt(area)} \\div ${fmt(base)} = ${fmt(h)}\\text{ cm}\$!',
        description: '• **\$h = \\frac{${fmt(area)}}{${fmt(base)}} = \\mathbf{${fmt(h)}\\text{ cm}}\$** ✓!',
        mathLinesLaTeX: ['\\therefore \\; h = \\mathbf{${fmt(h)}\\text{ cm}}'],
      ));

      final double shift = base * 0.28;
      final String hTex = '\\textbf{Parallelogram Height: } A=${fmt(area)}\\text{ cm}^2, \\; b=${fmt(base)}\\text{ cm} \\implies h=${fmt(h)}\\text{ cm}';
      return MoreElemResult(
        thmMode: 5,
        variant: 0,
        ruleRecallTitle: 'Parallelogram Area Formula: A = Base × Perpendicular Height',
        ruleRecallBody: 'Simply divide Area by Base to find the perpendicular height!',
        finalAnswersLaTeX: {'Perpendicular Height h': '\\mathbf{${fmt(h)}\\text{ cm}}'},
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{h = ${fmt(h)}\\text{ cm}}']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          fills: [MoreElemFilledRegion(vertices: [(x: 0, y: 0), (x: base, y: 0), (x: base + shift, y: h), (x: shift, y: h)], stepIndex: 1)],
          points: [
            const MoreElemPoint(x: 0, y: 0, label: 'S', stepIndex: 1, labelDx: -14, labelDy: 14),
            MoreElemPoint(x: base, y: 0, label: 'T', stepIndex: 1, labelDx: 14, labelDy: 14),
            MoreElemPoint(x: base + shift, y: h, label: 'U', stepIndex: 1, labelDx: 14, labelDy: -14),
            MoreElemPoint(x: shift, y: h, label: 'V', stepIndex: 1, labelDx: -14, labelDy: -14),
          ],
          lines: [
            MoreElemLine(x1: 0, y1: 0, x2: base, y2: 0, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1, midLabel: 'b=${fmt(base)}', labelOffsetY: 16),
            MoreElemLine(x1: shift, y1: h, x2: base + shift, y2: h, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1),
            MoreElemLine(x1: 0, y1: 0, x2: shift, y2: h, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2),
            MoreElemLine(x1: base, y1: 0, x2: base + shift, y2: h, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2),
            MoreElemLine(x1: shift, y1: 0, x2: shift, y2: h, stepIndex: 2, role: MoreElemLayerRole.targetResult, isDashed: true, midLabel: 'h=${fmt(h)} cm', activeOnSteps: const [2]),
          ],
          rightAngles: [MoreElemRightAngle(vx: shift, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(base, h) * 0.14, stepIndex: 2)],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'h = ${fmt(area)} \\div ${fmt(base)} = ${fmt(h)}\\text{ cm}',
          card1Title: 'Area',
          card1LaTeX: '${fmt(area)}\\text{ cm}^2',
          card2Title: 'Base',
          card2LaTeX: '${fmt(base)}\\text{ cm}',
          card3Title: 'Height h',
          card3LaTeX: '\\mathbf{${fmt(h)}\\text{ cm}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{h = ${fmt(h)}\\text{ cm}}',
        ),
      );
    } else if (variant == 1) {
      // Ex. 14.1 #13 (Fig. 14.26): Area(STUV) = 82 cm², ∠KST = 90° (K on VU extended) -> Area(△KST) = 41 cm²!
      final double paraArea = _parsePos(p1Raw, 'Area of Parallelogram STUV (cm²)');
      final double triArea = paraArea / 2.0;

      steps.add(MoreElemStep(
        stepNumber: 1,
        ruleUsed: 'Triangle & Parallelogram on Same Base Between Same Parallels!',
        title: 'Step 1: Spot Common Base \$\\overline{ST}\$ Between Parallels \$\\overline{KVU} \\parallel \\overline{ST}\$!',
        description:
        '• Triangle **\$\\triangle KST\$** and parallelogram **\$STUV\$** share the **exact same base \$\\overline{ST}\$** and reach the **exact same parallel line \$\\overline{KVU}\$** (so both have perpendicular height **\$|KS|\$**!).\n'
            '• Therefore **\$\\text{Area}(\\triangle KST) = \\frac{1}{2} \\times \\text{Area}(STUV)\$**!',
        mathLinesLaTeX: ['\\text{Area}(\\triangle KST) = \\frac{1}{2} \\times \\text{Area}(STUV)'],
        isRuleRecall: true,
      ));
      steps.add(MoreElemStep(
        stepNumber: 2,
        ruleUsed: 'Divide by 2',
        title: 'Step 2: Halve \$${fmt(paraArea)}\\text{ cm}^2\$ → \$\\text{Area}(\\triangle KST) = ${fmt(triArea)}\\text{ cm}^2\$!',
        description: '• **\$\\text{Area}(\\triangle KST) = \\frac{1}{2} \\times ${fmt(paraArea)} = \\mathbf{${fmt(triArea)}\\text{ cm}^2}\$** ✓!',
        mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\text{Area}(\\triangle KST) = ${fmt(triArea)}\\text{ cm}^2}'],
      ));

      final String hTex = '\\textbf{Half-Area Triangle: } \\text{Area}(STUV)=${fmt(paraArea)}\\text{ cm}^2 \\implies \\triangle KST=${fmt(triArea)}\\text{ cm}^2';
      return MoreElemResult(
        thmMode: 5,
        variant: 1,
        ruleRecallTitle: 'Golden Corollary: Triangle Area = ½ × Parallelogram Area (Same Base & Parallels!)',
        ruleRecallBody: 'Because **\$\\text{Area}(\\triangle) = \\frac{1}{2}bh\$** and **\$\\text{Area}(\\parallel\\text{gm}) = bh\$**, any triangle sharing the same base & height is **EXACTLY HALF**!',
        finalAnswersLaTeX: {
          'Parallelogram STUV': '${fmt(paraArea)}\\text{ cm}^2',
          'Triangle △KST': '\\mathbf{${fmt(triArea)}\\text{ cm}^2}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{\\text{Area}(\\triangle KST) = ${fmt(triArea)}\\text{ cm}^2}']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          fills: const [
            MoreElemFilledRegion(vertices: [(x: 0, y: 0), (x: 3.4, y: 0), (x: 4.3, y: 2.8), (x: 0.9, y: 2.8)], stepIndex: 1, role: MoreElemLayerRole.highlightShape),
            MoreElemFilledRegion(vertices: [(x: 0, y: 0), (x: 3.4, y: 0), (x: 0, y: 2.8)], stepIndex: 2, role: MoreElemLayerRole.targetResult, activeOnSteps: [2]),
          ],
          points: const [
            MoreElemPoint(x: 0, y: 0, label: 'S', stepIndex: 1, labelDx: -14, labelDy: 14),
            MoreElemPoint(x: 3.4, y: 0, label: 'T', stepIndex: 1, labelDx: 14, labelDy: 14),
            MoreElemPoint(x: 4.3, y: 2.8, label: 'U', stepIndex: 1, labelDx: 14, labelDy: -14),
            MoreElemPoint(x: 0.9, y: 2.8, label: 'V', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: 0, y: 2.8, label: 'K', stepIndex: 1, labelDx: -14, labelDy: -14, isHighlight: true),
          ],
          lines: const [
            MoreElemLine(x1: 0, y1: 0, x2: 3.4, y2: 0, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1, midLabel: 'Common Base ST', labelOffsetY: 16),
            MoreElemLine(x1: 0, y1: 2.8, x2: 4.3, y2: 2.8, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1),
            MoreElemLine(x1: 0, y1: 0, x2: 0.9, y2: 2.8, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2),
            MoreElemLine(x1: 3.4, y1: 0, x2: 4.3, y2: 2.8, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2),
            MoreElemLine(x1: 0, y1: 0, x2: 0, y2: 2.8, stepIndex: 1, role: MoreElemLayerRole.targetResult, activeOnSteps: [1, 2]),
            MoreElemLine(x1: 0, y1: 2.8, x2: 3.4, y2: 0, stepIndex: 1, role: MoreElemLayerRole.targetResult, activeOnSteps: [2]),
          ],
          rightAngles: const [MoreElemRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.38, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Area}(\\triangle KST) = \\frac{1}{2} \\times ${fmt(paraArea)} = ${fmt(triArea)}\\text{ cm}^2',
          card1Title: '∥gm STUV',
          card1LaTeX: '${fmt(paraArea)}\\text{ cm}^2',
          card2Title: 'Ratio',
          card2LaTeX: '\\frac{1}{2}',
          card3Title: '△KST Area',
          card3LaTeX: '\\mathbf{${fmt(triArea)}\\text{ cm}^2}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Area}(\\triangle KST) = ${fmt(triArea)}\\text{ cm}^2}',
        ),
      );
    } else {
      // Variant 2: WAEC Ex. 14.1 #19 (Fig. 14.30) — Parallelogram PQRS, HSR straight line, ∠HPQ = 90°, |HQ|=10, |PQ|=6 -> h=8, Area=48 cm²!
      final double hq = _parsePos(p1Raw, 'Hypotenuse |HQ| (cm)');
      final double pq = _parsePos(p2Raw, 'Base |PQ| (cm)');
      if (pq >= hq) {
        throw FormatException('Hypotenuse |HQ| (${fmt(hq)}) MUST be strictly longer than base |PQ| (${fmt(pq)})!');
      }
      final double hSq = hq * hq - pq * pq;
      final double hp = math.sqrt(hSq);
      final double area = pq * hp;
      final String surdH = _exactSqrtLaTeX(hSq);

      steps.add(MoreElemStep(
        stepNumber: 1,
        ruleUsed: 'Pythagoras in Right △HPQ (∠HPQ = 90°)',
        title: 'Step 1: Find Perpendicular Height \$|HP|\$ of Parallelogram \$PQRS\$ Using Pythagoras!',
        description:
        '• Because **\$HSR\$** is straight and **\$\\hat{HPQ} = 90^\\circ\$**, segment **\$|HP|\$** is the exact **perpendicular height** of parallelogram **\$PQRS\$**!\n'
            '• In right **\$\\triangle HPQ\$**, hypotenuse **\$|HQ| = ${fmt(hq)}\$** and base **\$|PQ| = ${fmt(pq)}\$**:\n'
            '• **\$|HP|^2 = ${fmt(hq)}^2 - ${fmt(pq)}^2 = ${fmt(hq * hq)} - ${fmt(pq * pq)} = ${fmt(hSq)} \\implies |HP| = $surdH \\approx \\mathbf{${fmt(hp)}\\text{ cm}}\$**!',
        mathLinesLaTeX: [
          '|HP|^2 = |HQ|^2 - |PQ|^2 = ${fmt(hq)}^2 - ${fmt(pq)}^2 = ${fmt(hSq)}',
          '|HP| = \\sqrt{${fmt(hSq)}} = \\mathbf{$surdH} \\approx \\mathbf{${fmt(hp)}\\text{ cm}}',
        ],
        isRuleRecall: true,
      ));
      steps.add(MoreElemStep(
        stepNumber: 2,
        ruleUsed: 'Area of Parallelogram = Base × Perpendicular Height',
        title: 'Step 2: Multiply Base \$|PQ|\$ × Height \$|HP|\$ → Area = \$${fmt(area)}\\text{ cm}^2\$!',
        description:
        '• **\$\\text{Area}(PQRS) = |PQ| \\times |HP| = ${fmt(pq)} \\times ${fmt(hp)} = \\mathbf{${fmt(area)}\\text{ cm}^2}\$** ✓!',
        mathLinesLaTeX: ['\\therefore \\; \\text{Area}(PQRS) = ${fmt(pq)} \\times ${fmt(hp)} = \\mathbf{${fmt(area)}\\text{ cm}^2}'],
      ));

      final double shift = pq * 0.25;
      final String hTex = '\\textbf{WAEC Right-}\\triangle\\textbf{ Height Bridge: } |HQ|=${fmt(hq)}, \\; |PQ|=${fmt(pq)} \\implies \\text{Area}=${fmt(area)}\\text{ cm}^2';
      return MoreElemResult(
        thmMode: 5,
        variant: 2,
        ruleRecallTitle: '2-Step WAEC Combo: Pythagoras Finds Height |HP| → Multiply by Base |PQ|!',
        ruleRecallBody: 'Since **\$HSR\$** lies on the top parallel line and **\$\\hat{HPQ} = 90^\\circ\$**, leg **\$|HP|\$** IS the exact height of parallelogram **\$PQRS\$**!',
        finalAnswersLaTeX: {
          'Perp. Height |HP|': '\\mathbf{$surdH \\approx ${fmt(hp)}\\text{ cm}}',
          'Area of ∥gm PQRS': '\\mathbf{${fmt(area)}\\text{ cm}^2}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; |HP| = $surdH \\approx ${fmt(hp)}\\text{ cm}, \\quad \\mathbf{\\text{Area}(PQRS) = ${fmt(area)}\\text{ cm}^2}']),
        steps: steps,
        canvasData: MoreElemCanvasData(
          totalSteps: steps.length,
          fills: [
            MoreElemFilledRegion(vertices: [(x: 0, y: 0), (x: pq, y: 0), (x: pq + shift, y: hp), (x: shift, y: hp)], stepIndex: 2, role: MoreElemLayerRole.targetResult, activeOnSteps: const [2]),
          ],
          points: [
            const MoreElemPoint(x: 0, y: 0, label: 'P', stepIndex: 1, labelDx: -14, labelDy: 14),
            MoreElemPoint(x: pq, y: 0, label: 'Q', stepIndex: 1, labelDx: 14, labelDy: 14),
            MoreElemPoint(x: pq + shift, y: hp, label: 'R', stepIndex: 1, labelDx: 14, labelDy: -14),
            MoreElemPoint(x: shift, y: hp, label: 'S', stepIndex: 1, labelDx: 0, labelDy: -16),
            MoreElemPoint(x: 0, y: hp, label: 'H', stepIndex: 1, labelDx: -14, labelDy: -14, isHighlight: true),
          ],
          lines: [
            MoreElemLine(x1: 0, y1: 0, x2: pq, y2: 0, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1, midLabel: '|PQ|=${fmt(pq)}', labelOffsetY: 16),
            MoreElemLine(x1: 0, y1: hp, x2: pq + shift, y2: hp, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 1),
            MoreElemLine(x1: 0, y1: 0, x2: shift, y2: hp, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2),
            MoreElemLine(x1: pq, y1: 0, x2: pq + shift, y2: hp, stepIndex: 1, role: MoreElemLayerRole.baseShape, parallelChevrons: 2),
            MoreElemLine(x1: 0, y1: 0, x2: 0, y2: hp, stepIndex: 1, role: MoreElemLayerRole.targetResult, isDashed: true, midLabel: '|HP|=${fmt(hp)}', activeOnSteps: const [1, 2]),
            MoreElemLine(x1: 0, y1: hp, x2: pq, y2: 0, stepIndex: 1, role: MoreElemLayerRole.auxiliaryLine, midLabel: '|HQ|=${fmt(hq)}', activeOnSteps: const [1]),
          ],
          rightAngles: [MoreElemRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(pq, hp) * 0.14, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: '|HP| = \\sqrt{${fmt(hq)}^2 - ${fmt(pq)}^2} = $surdH \\implies \\text{Area} = ${fmt(area)}\\text{ cm}^2',
          card1Title: 'Height |HP|',
          card1LaTeX: '\\mathbf{$surdH}',
          card2Title: 'Base |PQ|',
          card2LaTeX: '${fmt(pq)}\\text{ cm}',
          card3Title: '∥gm Area',
          card3LaTeX: '\\mathbf{${fmt(area)}\\text{ cm}^2}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Area}(PQRS) = ${fmt(area)}\\text{ cm}^2}',
        ),
      );
    }
  }
}