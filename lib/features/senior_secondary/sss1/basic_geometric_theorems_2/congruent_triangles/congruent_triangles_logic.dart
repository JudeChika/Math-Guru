import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'congruent_triangles_models.dart';

/// Parsed equality token between △ABC and △PQR (used by Mode 1 checker).
class _CongEqToken {
  final bool isSide;
  final bool isRightAngle;
  final String leftPart; // e.g. "AB" or "B"
  final String rightPart; // e.g. "PQ" or "Q"
  final String latexDisplay;

  const _CongEqToken({
    required this.isSide,
    this.isRightAngle = false,
    required this.leftPart,
    required this.rightPart,
    required this.latexDisplay,
  });
}

class CongruentTrianglesLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC CONGRUENT TRIANGLES PRESETS (Zero page references)
  // ===========================================================================
  static const List<CongPreset> examPresets = [
    // Mode 0: 4 Tests & 2 Trap Guardrails Studio
    CongPreset(
      chipLabel: "Test 1: SAS (2 Sides & Included Angle)",
      congMode: 0,
      variant: 0,
    ),
    CongPreset(
      chipLabel: "Test 2: ASA / AAS (2 Angles & Corresponding Side)",
      congMode: 0,
      variant: 1,
    ),
    CongPreset(
      chipLabel: "Test 3: SSS (All 3 Corresponding Sides Equal)",
      congMode: 0,
      variant: 2,
    ),
    CongPreset(
      chipLabel: "Test 4: RHS (Right Angle, Hypotenuse & Side)",
      congMode: 0,
      variant: 3,
    ),
    CongPreset(
      chipLabel: "TRAP 1: SSA Ambiguous Case (Not Necessarily Congruent!)",
      congMode: 0,
      variant: 4,
    ),
    CongPreset(
      chipLabel: "TRAP 2: AAA (Similar Only — NOT Necessarily Congruent!)",
      congMode: 0,
      variant: 5,
    ),

    // Mode 1: Triangle Pair Congruence & Vertex-Order Checker (Ex. 14.2 #8a-d & Ex. 7)
    CongPreset(
      chipLabel: "Checker (SAS): |AB|=|PQ|, |BC|=|QR|, ∠B=∠Q → △ABC≡△PQR",
      congMode: 1,
      eq1: "AB=PQ",
      eq2: "BC=QR",
      eq3: "B=Q",
    ),
    CongPreset(
      chipLabel: "Checker (AAS Reordered): |AB|=|RQ|, ∠B=∠Q, ∠C=∠P → △RQP",
      congMode: 1,
      eq1: "AB=RQ",
      eq2: "B=Q",
      eq3: "C=P",
    ),
    CongPreset(
      chipLabel: "Checker (AAS Reordered): |BC|=|RQ|, ∠A=∠P, ∠C=∠Q → △PRQ",
      congMode: 1,
      eq1: "BC=RQ",
      eq2: "A=P",
      eq3: "C=Q",
    ),
    CongPreset(
      chipLabel: "Checker (RHS): ∠B=∠Q=90°, |AC|=|PR|, |BC|=|QR|",
      congMode: 1,
      eq1: "R90:B=Q",
      eq2: "AC=PR",
      eq3: "BC=QR",
    ),
    CongPreset(
      chipLabel: "Checker (SSA Trap!): |AB|=|PQ|, |BC|=|QR|, ∠A=∠P",
      congMode: 1,
      eq1: "AB=PQ",
      eq2: "BC=QR",
      eq3: "A=P",
    ),

    // Mode 2: Shared-Side / Overlapping Composite Figures (Ex. 8, Ex. 14.2 #2, #4, #6)
    CongPreset(
      chipLabel: "Composite (RHS): Altitude Split △PQR ≡ △PTR",
      congMode: 2,
      variant: 0,
    ),
    CongPreset(
      chipLabel: "Composite (ASA): Overlapping △PQR ≡ △UQV",
      congMode: 2,
      variant: 1,
    ),
    CongPreset(
      chipLabel: "Composite (SSS): Kite Shared Diagonal △ABC ≡ △ABY",
      congMode: 2,
      variant: 2,
    ),
    CongPreset(
      chipLabel: "Composite (AAS): Parallelogram Strip △ABC ≡ △PQR",
      congMode: 2,
      variant: 3,
    ),
    CongPreset(
      chipLabel: "Composite (SSS): Tri-Split Symmetry △ABC ≡ △AFC",
      congMode: 2,
      variant: 4,
    ),
    CongPreset(
      chipLabel: "Composite (SAS): Bowtie Diagonals △ABC ≡ △AST",
      congMode: 2,
      variant: 5,
    ),
    CongPreset(
      chipLabel: "Composite (RHS/SSS): Rectangle Diagonal △ABC ≡ △CDA",
      congMode: 2,
      variant: 6,
    ),
    CongPreset(
      chipLabel: "Composite (SAS): Central-Star Hexagon △OAB ≡ △OED",
      congMode: 2,
      variant: 7,
    ),

    // Mode 3: WAEC Angle-Side-Position Trap Solver (Ex. 14.2 #5 & #7)
    CongPreset(
      chipLabel: "WAEC Match (AAS): Both 70°, 50° With 11 cm Opposite 50°",
      congMode: 3,
      p1: "70",
      p2: "50",
      p3: "11",
      pos1: 2,
      p4: "70",
      p5: "50",
      p6: "11",
      pos2: 2,
    ),
    CongPreset(
      chipLabel: "WAEC Position Trap!: 11 cm Between 70°&50° vs 11 cm Opp 50°",
      congMode: 3,
      p1: "70",
      p2: "50",
      p3: "11",
      pos1: 0,
      p4: "70",
      p5: "50",
      p6: "11",
      pos2: 2,
    ),
    CongPreset(
      chipLabel: "WAEC Length Trap!: 12 cm Opp 70° vs 11 cm Opp 50°",
      congMode: 3,
      p1: "70",
      p2: "50",
      p3: "12",
      pos1: 1,
      p4: "70",
      p5: "50",
      p6: "11",
      pos2: 2,
    ),

    // Mode 4: Formal Congruence Rider Proofs (Ex. 14.2 #3 & #9)
    CongPreset(
      chipLabel: "Rider Proof 1: Intersecting Lines → Prove ∠ACY = ∠AZB (SAS)",
      congMode: 4,
      variant: 0,
    ),
    CongPreset(
      chipLabel: "Rider Proof 2: Kite Bisector → Prove |PQ|=|PS| & ∠QRP=∠SRP",
      congMode: 4,
      variant: 1,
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
    final RegExp symReg = RegExp(r'(°|→|↔|∠|⊥|∥|½|−|×|÷|=|≠|≡|Δ)');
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
          case '≡':
            out.write(' \\equiv ');
            break;
          case 'Δ':
            out.write('\\triangle ');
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
      List<CongStep> steps,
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
  static CongResult solve({
    required int congMode,
    int variant = 0,
    String eq1 = '',
    String eq2 = '',
    String eq3 = '',
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    int pos1 = 0,
    String p4Raw = '',
    String p5Raw = '',
    String p6Raw = '',
    int pos2 = 0,
  }) {
    try {
      switch (congMode) {
        case 0:
          return _solveTestsAndTrapsStudio(variant: variant);
        case 1:
          return _solvePairVertexChecker(eq1: eq1, eq2: eq2, eq3: eq3);
        case 2:
          return _solveCompositeFigures(variant: variant);
        case 3:
          return _solveAngleSidePositionTrap(
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            pos1: pos1,
            p4Raw: p4Raw,
            p5Raw: p5Raw,
            p6Raw: p6Raw,
            pos2: pos2,
          );
        case 4:
          return _solveFormalRiders(variant: variant);
        default:
          return CongResult.error(
            congMode: congMode,
            variant: variant,
            message: 'Unknown Congruent Triangles mode.',
          );
      }
    } catch (e) {
      return CongResult.error(
        congMode: congMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your triangle inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: THE 4 CONGRUENCE TESTS & 2 TRAP GUARDRAILS STUDIO (Figs. 14.32–14.35)
  // ===========================================================================
  static CongResult _solveTestsAndTrapsStudio({required int variant}) {
    switch (variant) {
      case 0: // SAS (Fig. 14.32: △ABC ≡ △PQR)
        const double ox = 4.2; // horizontal offset for second triangle
        const double b1x = 0.0, b1y = 0.0;
        const double c1x = 3.0, c1y = 0.0;
        const double a1x = 1.1, a1y = 2.4;
        final double angB = math.atan2(a1y, a1x);

        final List<CongStep> steps = const [
          CongStep(
            stepNumber: 1,
            ruleUsed: 'SAS Definition (Included Angle!)',
            title: 'Step 1: Check That Two Corresponding Sides Match (\$|AB|=|PQ|\$ and \$|BC|=|QR|\$)!',
            description:
            '• First side pair: **\$|AB| = |PQ|\$** (single ticks **`|`**).\n'
                '• Second side pair: **\$|BC| = |QR|\$** (double ticks **`||`**).',
            mathLinesLaTeX: ['|AB| = |PQ| \\; (\\text{S}), \\qquad |BC| = |QR| \\; (\\text{S})'],
            isRuleRecall: true,
          ),
          CongStep(
            stepNumber: 2,
            ruleUsed: 'CRITICAL CHECK — Is the Angle Squeezed BETWEEN the Two Sides?',
            title: 'Step 2: Verify \$\\hat{ABC} = \\hat{PQR}\$ Sits Directly BETWEEN the Two Equal Sides!',
            description:
            '• Notice vertex **\$B\$** is where sides **\$AB\$** and **\$BC\$** meet, and vertex **\$Q\$** is where **\$PQ\$** and **\$QR\$** meet!\n'
                '• That makes **\$\\hat{ABC}\$** and **\$\\hat{PQR}\$** the **included angles** — locking the third side **\$|AC| = |PR|\$** uniquely!',
            mathLinesLaTeX: ['\\hat{ABC} = \\hat{PQR} \\; (\\text{Included Angle A})'],
          ),
          CongStep(
            stepNumber: 3,
            ruleUsed: 'SAS Congruence & Vertex Order',
            title: 'Step 3: Write Matching Vertex Order → \$\\triangle ABC \\equiv \\triangle PQR\$ (SAS)!',
            description:
            '• Match vertices in order: **\$A \\leftrightarrow P\$**, **\$B \\leftrightarrow Q\$**, **\$C \\leftrightarrow R\$**.\n'
                '• Therefore **\$\\triangle ABC \\equiv \\triangle PQR\$ (SAS)**, unlocking all remaining parts (**\$|AC|=|PR|\$**, **\$\\hat{A}=\\hat{P}\$**, **\$\\hat{C}=\\hat{R}\$**)!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle PQR} \\quad (\\text{SAS})'],
          ),
        ];

        const String hTex = '\\textbf{Congruence Test 1 (SAS): } \\triangle ABC \\equiv \\triangle PQR';
        return CongResult(
          congMode: 0,
          variant: 0,
          verdict: CongVerdict.congruent,
          ruleRecallTitle: 'Test 1 — SAS (Two Sides and the INCLUDED Angle)',
          ruleRecallBody:
          'The equal angle MUST sit directly **between** the two equal sides! If the angle is NOT between them, you fall into the **SSA Ambiguous Trap**!',
          correspondenceRows: const [
            CongCorrespondenceRow(leftVertex: 'A', rightVertex: 'P', reasonText: 'Free end of 1-tick side AB ↔ PQ'),
            CongCorrespondenceRow(leftVertex: 'B', rightVertex: 'Q', reasonText: 'Included equal angle vertex ∠B = ∠Q'),
            CongCorrespondenceRow(leftVertex: 'C', rightVertex: 'R', reasonText: 'Free end of 2-tick side BC ↔ QR'),
          ],
          remainingEqualElementsLaTeX: const ['|AC| = |PR|', '\\hat{A} = \\hat{P}', '\\hat{C} = \\hat{R}'],
          finalAnswersLaTeX: const {
            'Verdict': '\\mathbf{\\text{CONGRUENT (SAS)}}',
            'Exact Naming': '\\triangle ABC \\equiv \\triangle PQR',
            'Key Requirement': '\\text{Angle MUST be included between sides!}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle PQR \\; (\\text{SAS})}']),
          steps: steps,
          canvasData: CongCanvasData(
            totalSteps: steps.length,
            fills: const [
              CongFilledRegion(vertices: [(x: a1x, y: a1y), (x: b1x, y: b1y), (x: c1x, y: c1y)], stepIndex: 3, role: CongLayerRole.triangleOne),
              CongFilledRegion(vertices: [(x: a1x + ox, y: a1y), (x: b1x + ox, y: b1y), (x: c1x + ox, y: c1y)], stepIndex: 3, role: CongLayerRole.triangleTwo),
            ],
            points: const [
              CongGeomPoint(x: a1x, y: a1y, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
              CongGeomPoint(x: b1x, y: b1y, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14, isHighlight: true),
              CongGeomPoint(x: c1x, y: c1y, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
              CongGeomPoint(x: a1x + ox, y: a1y, label: 'P', stepIndex: 1, labelDx: 0, labelDy: -16),
              CongGeomPoint(x: b1x + ox, y: b1y, label: 'Q', stepIndex: 1, labelDx: -14, labelDy: 14, isHighlight: true),
              CongGeomPoint(x: c1x + ox, y: c1y, label: 'R', stepIndex: 1, labelDx: 14, labelDy: 14),
            ],
            lines: const [
              CongGeomLine(x1: a1x, y1: a1y, x2: b1x, y2: b1y, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 1, activeOnSteps: [1]),
              CongGeomLine(x1: b1x, y1: b1y, x2: c1x, y2: c1y, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 2, activeOnSteps: [1]),
              CongGeomLine(x1: a1x, y1: a1y, x2: c1x, y2: c1y, stepIndex: 1, role: CongLayerRole.triangleOne),
              CongGeomLine(x1: a1x + ox, y1: a1y, x2: b1x + ox, y2: b1y, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 1, activeOnSteps: [1]),
              CongGeomLine(x1: b1x + ox, y1: b1y, x2: c1x + ox, y2: c1y, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 2, activeOnSteps: [1]),
              CongGeomLine(x1: a1x + ox, y1: a1y, x2: c1x + ox, y2: c1y, stepIndex: 1, role: CongLayerRole.triangleTwo),
            ],
            arcs: [
              CongGeomArc(cx: b1x, cy: b1y, radius: 0.72, startAngleRad: 0, sweepAngleRad: angB, stepIndex: 2, role: CongLayerRole.targetResult, label: '∠B', activeOnSteps: const [2, 3]),
              CongGeomArc(cx: b1x + ox, cy: b1y, radius: 0.72, startAngleRad: 0, sweepAngleRad: angB, stepIndex: 2, role: CongLayerRole.targetResult, label: '∠Q', activeOnSteps: const [2, 3]),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '|AB|=|PQ|, \\; \\hat{B}=\\hat{Q} \\text{ (included)}, \\; |BC|=|QR| \\implies \\mathbf{\\text{SAS}}',
            card1Title: 'Condition',
            card1LaTeX: '\\mathbf{\\text{SAS}}',
            card2Title: 'Order',
            card2LaTeX: '\\triangle ABC \\equiv \\triangle PQR',
            card3Title: 'Verdict',
            card3LaTeX: '\\text{CONGRUENT } \\checkmark',
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle PQR \\; (\\text{SAS})}',
          ),
        );

      case 1: // ASA / AAS (Fig. 14.33: △DEF ≡ △STU)
        const double ox = 4.2;
        const double fx = 0.0, fy = 2.4;
        const double ex = 3.0, ey = 2.4;
        const double dx = 1.5, dy = 0.0;
        final double angFD = math.atan2(dy - fy, dx - fx);
        final double angED = math.atan2(dy - ey, dx - ex);

        final List<CongStep> steps = const [
          CongStep(
            stepNumber: 1,
            ruleUsed: 'Two Corresponding Angles Equal',
            title: 'Step 1: Match Both Pairs of Equal Angles (\$\\hat{DEF} = \\hat{STU}\$ & \$\\hat{EFD} = \\hat{TUS}\$)!',
            description:
            '• Single-arc pair: **\$\\hat{E} = \\hat{T}\$**; double-arc pair: **\$\\hat{F} = \\hat{U}\$**.\n'
                '• Because angles in EVERY triangle sum to **\$180^\\circ\$**, the third angle **\$\\hat{D} = \\hat{S}\$** automatically matches too!',
            mathLinesLaTeX: ['\\hat{DEF} = \\hat{STU}, \\qquad \\hat{EFD} = \\hat{TUS} \\implies \\hat{D} = \\hat{S}'],
            isRuleRecall: true,
          ),
          CongStep(
            stepNumber: 2,
            ruleUsed: 'Corresponding Side Equal (ASA or AAS)',
            title: 'Step 2: Verify Corresponding Side \$|EF| = |TU|\$ Matches in the EXACT Same Position!',
            description:
            '• Side **\$|EF|\$** sits between **\$\\hat{E}\$** and **\$\\hat{F}\$**, and **\$|TU|\$** sits between **\$\\hat{T}\$** and **\$\\hat{U}\$** → **ASA**!\n'
                '• *(Note: Even if the equal side were NOT between them — e.g. opposite **\$\\hat{E}\$** and **\$\\hat{T}\$** — it is STILL congruent by **AAS**, as long as it sits in the **matching** opposite position!)*',
            mathLinesLaTeX: ['|EF| = |TU| \\quad (\\text{Included between equal } \\angle\\text{s} \\implies \\mathbf{\\text{ASA}})'],
          ),
          CongStep(
            stepNumber: 3,
            ruleUsed: 'Matching Vertex Order',
            title: 'Step 3: Conclude \$\\triangle DEF \\equiv \\triangle STU\$ (ASA)!',
            description: '• Vertex order: **\$D \\leftrightarrow S\$**, **\$E \\leftrightarrow T\$**, **\$F \\leftrightarrow U\$**!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\triangle DEF \\equiv \\triangle STU} \\quad (\\text{ASA})'],
          ),
        ];

        const String hTex = '\\textbf{Congruence Test 2 (ASA / AAS): } \\triangle DEF \\equiv \\triangle STU';
        return CongResult(
          congMode: 0,
          variant: 1,
          verdict: CongVerdict.congruent,
          ruleRecallTitle: 'Test 2 — ASA / AAS (Two Angles and One CORRESPONDING Side)',
          ruleRecallBody: 'Because 2 angles determine the 3rd angle (**\$180^\\circ\$**), **ASA** and **AAS** both prove congruence — just make sure the equal side sits opposite the **same** equal angle!',
          correspondenceRows: const [
            CongCorrespondenceRow(leftVertex: 'D', rightVertex: 'S', reasonText: 'Remaining third angle ∠D = ∠S'),
            CongCorrespondenceRow(leftVertex: 'E', rightVertex: 'T', reasonText: '1-arc equal angle ∠E = ∠T'),
            CongCorrespondenceRow(leftVertex: 'F', rightVertex: 'U', reasonText: '2-arc equal angle ∠F = ∠U'),
          ],
          remainingEqualElementsLaTeX: const ['|DE| = |ST|', '|DF| = |SU|', '\\hat{D} = \\hat{S}'],
          finalAnswersLaTeX: const {
            'Verdict': '\\mathbf{\\text{CONGRUENT (ASA / AAS)}}',
            'Exact Naming': '\\triangle DEF \\equiv \\triangle STU',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\triangle DEF \\equiv \\triangle STU \\; (\\text{ASA})}']),
          steps: steps,
          canvasData: CongCanvasData(
            totalSteps: steps.length,
            fills: const [
              CongFilledRegion(vertices: [(x: fx, y: fy), (x: ex, y: ey), (x: dx, y: dy)], stepIndex: 3, role: CongLayerRole.triangleOne),
              CongFilledRegion(vertices: [(x: fx + ox, y: fy), (x: ex + ox, y: ey), (x: dx + ox, y: dy)], stepIndex: 3, role: CongLayerRole.triangleTwo),
            ],
            points: const [
              CongGeomPoint(x: fx, y: fy, label: 'F', stepIndex: 1, labelDx: -14, labelDy: -12),
              CongGeomPoint(x: ex, y: ey, label: 'E', stepIndex: 1, labelDx: 14, labelDy: -12),
              CongGeomPoint(x: dx, y: dy, label: 'D', stepIndex: 1, labelDx: 0, labelDy: 16),
              CongGeomPoint(x: fx + ox, y: fy, label: 'U', stepIndex: 1, labelDx: -14, labelDy: -12),
              CongGeomPoint(x: ex + ox, y: ey, label: 'T', stepIndex: 1, labelDx: 14, labelDy: -12),
              CongGeomPoint(x: dx + ox, y: dy, label: 'S', stepIndex: 1, labelDx: 0, labelDy: 16),
            ],
            lines: const [
              CongGeomLine(x1: fx, y1: fy, x2: ex, y2: ey, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 1, activeOnSteps: [2]),
              CongGeomLine(x1: fx, y1: fy, x2: dx, y2: dy, stepIndex: 1, role: CongLayerRole.triangleOne),
              CongGeomLine(x1: ex, y1: ey, x2: dx, y2: dy, stepIndex: 1, role: CongLayerRole.triangleOne),
              CongGeomLine(x1: fx + ox, y1: fy, x2: ex + ox, y2: ey, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 1, activeOnSteps: [2]),
              CongGeomLine(x1: fx + ox, y1: fy, x2: dx + ox, y2: dy, stepIndex: 1, role: CongLayerRole.triangleTwo),
              CongGeomLine(x1: ex + ox, y1: ey, x2: dx + ox, y2: dy, stepIndex: 1, role: CongLayerRole.triangleTwo),
            ],
            arcs: [
              CongGeomArc(cx: fx, cy: fy, radius: 0.65, startAngleRad: angFD, sweepAngleRad: -angFD, stepIndex: 1, role: CongLayerRole.highlightMatch, arcCount: 2, label: '∠F', activeOnSteps: const [1]),
              CongGeomArc(cx: fx + ox, cy: fy, radius: 0.65, startAngleRad: angFD, sweepAngleRad: -angFD, stepIndex: 1, role: CongLayerRole.highlightMatch, arcCount: 2, label: '∠U', activeOnSteps: const [1]),
              CongGeomArc(cx: ex, cy: ey, radius: 0.65, startAngleRad: math.pi, sweepAngleRad: angED + math.pi, stepIndex: 1, role: CongLayerRole.targetResult, arcCount: 1, label: '∠E', activeOnSteps: const [1]),
              CongGeomArc(cx: ex + ox, cy: ey, radius: 0.65, startAngleRad: math.pi, sweepAngleRad: angED + math.pi, stepIndex: 1, role: CongLayerRole.targetResult, arcCount: 1, label: '∠T', activeOnSteps: const [1]),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '\\hat{E}=\\hat{T}, \\; |EF|=|TU|, \\; \\hat{F}=\\hat{U} \\implies \\mathbf{\\text{ASA}}',
            card1Title: 'Condition',
            card1LaTeX: '\\mathbf{\\text{ASA / AAS}}',
            card2Title: 'Order',
            card2LaTeX: '\\triangle DEF \\equiv \\triangle STU',
            card3Title: 'Verdict',
            card3LaTeX: '\\text{CONGRUENT } \\checkmark',
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\triangle DEF \\equiv \\triangle STU \\; (\\text{ASA})}',
          ),
        );

      case 2: // SSS (Fig. 14.34: △GHI ≡ △VWX)
        const double ox = 4.2;
        const double hx = 0.0, hy = 0.0;
        const double ix = 3.1, iy = 0.0;
        const double gx = 1.4, gy = 2.4;

        final List<CongStep> steps = const [
          CongStep(
            stepNumber: 1,
            ruleUsed: 'Three Corresponding Sides Equal (|, ||, |||)',
            title: 'Step 1: Match All 3 Pairs of Equal Sides Between \$\\triangle GHI\$ & \$\\triangle VWX\$!',
            description:
            '• 1-tick pair: **\$|GH| = |VW|\$** (`|`).\n'
                '• 2-tick pair: **\$|GI| = |VX|\$** (`||`).\n'
                '• 3-tick pair: **\$|HI| = |WX|\$** (`|||`).',
            mathLinesLaTeX: ['|GH| = |VW|, \\qquad |GI| = |VX|, \\qquad |HI| = |WX|'],
            isRuleRecall: true,
          ),
          CongStep(
            stepNumber: 2,
            ruleUsed: 'Rigidity of Triangles (SSS Test)',
            title: 'Step 2: Conclude \$\\triangle GHI \\equiv \\triangle VWX\$ (SSS) — All 3 Angles Must Match Too!',
            description:
            '• Unlike a 4-sided frame that can wobble into a parallelogram, a 3-sided triangle is **completely rigid** — fixing all 3 side lengths locks every angle identically!\n'
                '• Therefore **\$\\triangle GHI \\equiv \\triangle VWX\$ (SSS)** and **\$\\hat{G}=\\hat{V}, \\; \\hat{H}=\\hat{W}, \\; \\hat{I}=\\hat{X}\$**!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\triangle GHI \\equiv \\triangle VWX} \\quad (\\text{SSS})'],
          ),
        ];

        const String hTex = '\\textbf{Congruence Test 3 (SSS): } \\triangle GHI \\equiv \\triangle VWX';
        return CongResult(
          congMode: 0,
          variant: 2,
          verdict: CongVerdict.congruent,
          ruleRecallTitle: 'Test 3 — SSS (All Three Corresponding Sides Equal)',
          ruleRecallBody: 'When all 3 sides of one triangle equal the 3 sides of another (`|`, `||`, `|||`), the two triangles are 100% congruent (**SSS**)!',
          correspondenceRows: const [
            CongCorrespondenceRow(leftVertex: 'G', rightVertex: 'V', reasonText: 'Opposite the 3-tick base HI ↔ WX'),
            CongCorrespondenceRow(leftVertex: 'H', rightVertex: 'W', reasonText: 'Opposite the 2-tick side GI ↔ VX'),
            CongCorrespondenceRow(leftVertex: 'I', rightVertex: 'X', reasonText: 'Opposite the 1-tick side GH ↔ VW'),
          ],
          remainingEqualElementsLaTeX: const ['\\hat{G} = \\hat{V}', '\\hat{H} = \\hat{W}', '\\hat{I} = \\hat{X}'],
          finalAnswersLaTeX: const {
            'Verdict': '\\mathbf{\\text{CONGRUENT (SSS)}}',
            'Exact Naming': '\\triangle GHI \\equiv \\triangle VWX',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\triangle GHI \\equiv \\triangle VWX \\; (\\text{SSS})}']),
          steps: steps,
          canvasData: CongCanvasData(
            totalSteps: steps.length,
            fills: const [
              CongFilledRegion(vertices: [(x: gx, y: gy), (x: hx, y: hy), (x: ix, y: iy)], stepIndex: 2, role: CongLayerRole.triangleOne),
              CongFilledRegion(vertices: [(x: gx + ox, y: gy), (x: hx + ox, y: hy), (x: ix + ox, y: iy)], stepIndex: 2, role: CongLayerRole.triangleTwo),
            ],
            points: const [
              CongGeomPoint(x: gx, y: gy, label: 'G', stepIndex: 1, labelDx: 0, labelDy: -16),
              CongGeomPoint(x: hx, y: hy, label: 'H', stepIndex: 1, labelDx: -14, labelDy: 14),
              CongGeomPoint(x: ix, y: iy, label: 'I', stepIndex: 1, labelDx: 14, labelDy: 14),
              CongGeomPoint(x: gx + ox, y: gy, label: 'V', stepIndex: 1, labelDx: 0, labelDy: -16),
              CongGeomPoint(x: hx + ox, y: hy, label: 'W', stepIndex: 1, labelDx: -14, labelDy: 14),
              CongGeomPoint(x: ix + ox, y: iy, label: 'X', stepIndex: 1, labelDx: 14, labelDy: 14),
            ],
            lines: const [
              CongGeomLine(x1: gx, y1: gy, x2: hx, y2: hy, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 1, activeOnSteps: [1]),
              CongGeomLine(x1: gx, y1: gy, x2: ix, y2: iy, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 2, activeOnSteps: [1]),
              CongGeomLine(x1: hx, y1: hy, x2: ix, y2: iy, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 3, activeOnSteps: [1]),
              CongGeomLine(x1: gx + ox, y1: gy, x2: hx + ox, y2: hy, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 1, activeOnSteps: [1]),
              CongGeomLine(x1: gx + ox, y1: gy, x2: ix + ox, y2: iy, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 2, activeOnSteps: [1]),
              CongGeomLine(x1: hx + ox, y1: hy, x2: ix + ox, y2: iy, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 3, activeOnSteps: [1]),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '|GH|=|VW|, \\; |GI|=|VX|, \\; |HI|=|WX| \\implies \\mathbf{\\text{SSS}}',
            card1Title: 'Condition',
            card1LaTeX: '\\mathbf{\\text{SSS}}',
            card2Title: 'Order',
            card2LaTeX: '\\triangle GHI \\equiv \\triangle VWX',
            card3Title: 'Verdict',
            card3LaTeX: '\\text{CONGRUENT } \\checkmark',
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\triangle GHI \\equiv \\triangle VWX \\; (\\text{SSS})}',
          ),
        );

      case 3: // RHS (Fig. 14.35: △LMN ≡ △XYZ)
        const double ox = 4.2;
        const double mx = 0.0, my = 0.0;
        const double nx = 3.0, ny = 0.0;
        const double lx = 0.0, ly = 2.2;

        final List<CongStep> steps = const [
          CongStep(
            stepNumber: 1,
            ruleUsed: 'R = Right Angle (90°)',
            title: 'Step 1 (R): Verify BOTH Triangles Have a \$90^\\circ\$ Right Angle (\$\\hat{LMN} = \\hat{XYZ} = 90^\\circ\$)!',
            description: '• RHS ONLY works for **right-angled triangles**! Here **\$\\hat{M} = \\hat{Y} = 90^\\circ\$**.',
            mathLinesLaTeX: ['\\hat{LMN} = \\hat{XYZ} = 90^\\circ \\quad (\\mathbf{\\text{R}})'],
            isRuleRecall: true,
          ),
          CongStep(
            stepNumber: 2,
            ruleUsed: 'H = Equal Hypotenuse & S = One Other Equal Side',
            title: 'Step 2 (H & S): Check Hypotenuses (\$|LN| = |XZ|\$) & One Leg (\$|MN| = |YZ|\$)!',
            description:
            '• **Hypotenuse (opposite \$90^\\circ\$):** **\$|LN| = |XZ|\$** (`|`).\n'
                '• **One Other Side:** **\$|MN| = |YZ|\$** (`||`).\n'
                '• *(Why RHS works even though the \$90^\\circ\$ angle is NOT included: Pythagoras forces the 3rd leg **\$|LM| = \\sqrt{|LN|^2 - |MN|^2} = |XY|\$** uniquely!)*',
            mathLinesLaTeX: ['|LN| = |XZ| \\; (\\mathbf{\\text{H}}), \\qquad |MN| = |YZ| \\; (\\mathbf{\\text{S}})'],
          ),
          CongStep(
            stepNumber: 3,
            ruleUsed: 'RHS Congruence',
            title: 'Step 3: Conclude \$\\triangle LMN \\equiv \\triangle XYZ\$ (RHS)!',
            description: '• Matching vertex order: **\$L \\leftrightarrow X\$**, **\$M \\leftrightarrow Y\$** (\$90^\\circ\$), **\$N \\leftrightarrow Z\$**!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\triangle LMN \\equiv \\triangle XYZ} \\quad (\\text{RHS})'],
          ),
        ];

        const String hTex = '\\textbf{Congruence Test 4 (RHS): } \\triangle LMN \\equiv \\triangle XYZ';
        return CongResult(
          congMode: 0,
          variant: 3,
          verdict: CongVerdict.congruent,
          ruleRecallTitle: 'Test 4 — RHS (Right Angle, Hypotenuse & One Other Side)',
          ruleRecallBody: 'RHS is the ONE special case where a non-included angle proves congruence — because **Pythagoras** fixes the missing leg uniquely!',
          correspondenceRows: const [
            CongCorrespondenceRow(leftVertex: 'L', rightVertex: 'X', reasonText: 'Opposite the 2-tick base leg MN ↔ YZ'),
            CongCorrespondenceRow(leftVertex: 'M', rightVertex: 'Y', reasonText: 'The 90° right-angle corner ∠M = ∠Y = 90°'),
            CongCorrespondenceRow(leftVertex: 'N', rightVertex: 'Z', reasonText: 'Free end of hypotenuse LN ↔ XZ'),
          ],
          remainingEqualElementsLaTeX: const ['|LM| = |XY|', '\\hat{L} = \\hat{X}', '\\hat{N} = \\hat{Z}'],
          finalAnswersLaTeX: const {
            'Verdict': '\\mathbf{\\text{CONGRUENT (RHS)}}',
            'Exact Naming': '\\triangle LMN \\equiv \\triangle XYZ',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\triangle LMN \\equiv \\triangle XYZ \\; (\\text{RHS})}']),
          steps: steps,
          canvasData: CongCanvasData(
            totalSteps: steps.length,
            fills: const [
              CongFilledRegion(vertices: [(x: lx, y: ly), (x: mx, y: my), (x: nx, y: ny)], stepIndex: 3, role: CongLayerRole.triangleOne),
              CongFilledRegion(vertices: [(x: lx + ox, y: ly), (x: mx + ox, y: my), (x: nx + ox, y: ny)], stepIndex: 3, role: CongLayerRole.triangleTwo),
            ],
            points: const [
              CongGeomPoint(x: lx, y: ly, label: 'L', stepIndex: 1, labelDx: -14, labelDy: -12),
              CongGeomPoint(x: mx, y: my, label: 'M', stepIndex: 1, labelDx: -14, labelDy: 14, isHighlight: true),
              CongGeomPoint(x: nx, y: ny, label: 'N', stepIndex: 1, labelDx: 14, labelDy: 14),
              CongGeomPoint(x: lx + ox, y: ly, label: 'X', stepIndex: 1, labelDx: -14, labelDy: -12),
              CongGeomPoint(x: mx + ox, y: my, label: 'Y', stepIndex: 1, labelDx: -14, labelDy: 14, isHighlight: true),
              CongGeomPoint(x: nx + ox, y: ny, label: 'Z', stepIndex: 1, labelDx: 14, labelDy: 14),
            ],
            lines: const [
              CongGeomLine(x1: lx, y1: ly, x2: mx, y2: my, stepIndex: 1, role: CongLayerRole.triangleOne),
              CongGeomLine(x1: mx, y1: my, x2: nx, y2: ny, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 2, activeOnSteps: [2]),
              CongGeomLine(x1: lx, y1: ly, x2: nx, y2: ny, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 1, midLabel: 'Hyp', activeOnSteps: [2]),
              CongGeomLine(x1: lx + ox, y1: ly, x2: mx + ox, y2: my, stepIndex: 1, role: CongLayerRole.triangleTwo),
              CongGeomLine(x1: mx + ox, y1: my, x2: nx + ox, y2: ny, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 2, activeOnSteps: [2]),
              CongGeomLine(x1: lx + ox, y1: ly, x2: nx + ox, y2: ny, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 1, midLabel: 'Hyp', activeOnSteps: [2]),
            ],
            rightAngles: const [
              CongGeomRightAngle(vx: mx, vy: my, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.38, stepIndex: 1, activeOnSteps: [1]),
              CongGeomRightAngle(vx: mx + ox, vy: my, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.38, stepIndex: 1, activeOnSteps: [1]),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '\\hat{M}=\\hat{Y}=90^\\circ, \\; |LN|=|XZ|, \\; |MN|=|YZ| \\implies \\mathbf{\\text{RHS}}',
            card1Title: 'Condition',
            card1LaTeX: '\\mathbf{\\text{RHS}}',
            card2Title: 'Order',
            card2LaTeX: '\\triangle LMN \\equiv \\triangle XYZ',
            card3Title: 'Verdict',
            card3LaTeX: '\\text{CONGRUENT } \\checkmark',
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\triangle LMN \\equiv \\triangle XYZ \\; (\\text{RHS})}',
          ),
        );

      case 4: // TRAP 1: SSA Ambiguous Case (Example 7c & 7d!)
      // Visually swings a compass arc of radius r = 2.2 from apex A(x, y) to hit the base ray at TWO distinct points C1 and C2!
        const double angDeg = 35.0;
        final double rad = _degToRad(angDeg);
        const double sideAB = 3.6;
        final double ax = sideAB * math.cos(rad);
        final double ay = sideAB * math.sin(rad);
        const double swingR = 2.4; // > ay = 2.065, < sideAB = 3.6 -> TWO valid intersections!
        final double dx = math.sqrt(swingR * swingR - ay * ay);
        final double c1x = ax + dx; // Acute triangle △ABC₁
        final double c2x = ax - dx; // Obtuse triangle △ABC₂ (DIFFERENT shape, SAME SSA!)

        final double angAC1 = math.atan2(-ay, c1x - ax);
        final double angAC2 = math.atan2(-ay, c2x - ax);

        final List<CongStep> steps = const [
          CongStep(
            stepNumber: 1,
            ruleUsed: 'Spot the Non-Included Angle (SSA!)',
            title: 'Step 1: Notice the Given Angle (\$\\hat{B} = 35^\\circ\$) Is NOT Squeezed Between the Two Equal Sides!',
            description:
            '• We know side **\$|BA| = 3.6\$** (`|`), side **\$|AC| = 2.4\$** (`||`), and acute angle **\$\\hat{B} = 35^\\circ\$**.\n'
                '• Because **\$\\hat{B}\$** is NOT between **\$BA\$** and **\$AC\$**, this is **SSA (Side-Side-Angle)** — NOT SAS!',
            mathLinesLaTeX: ['|BA| = 3.6, \\quad |AC| = 2.4, \\quad \\hat{B} = 35^\\circ \\; (\\mathbf{\\text{NOT included!}})'],
            isRuleRecall: true,
          ),
          CongStep(
            stepNumber: 2,
            ruleUsed: 'Visual Compass-Swing Proof of Ambiguity!',
            title: 'Step 2: Swing Side \$|AC| = 2.4\$ Like a Pendulum From \$A\$ — It Cuts the Base at TWO Different Points (\$C_1\$ and \$C_2\$)!',
            description:
            '• Watch the dashed arc centred at **\$A\$** with radius **\$2.4\$**: it hits the bottom base ray at **TWO completely different corners** — outer **\$C_1\$** (forming wide acute **\$\\triangle ABC_1\$**) AND inner **\$C_2\$** (forming narrow obtuse **\$\\triangle ABC_2\$**)!',
            mathLinesLaTeX: ['|AC_1| = |AC_2| = 2.4, \\quad \\text{yet } \\triangle ABC_1 \\not\\equiv \\triangle ABC_2!'],
          ),
          CongStep(
            stepNumber: 3,
            ruleUsed: 'Exam Verdict: Not Necessarily Congruent!',
            title: 'Step 3: State the Exact Exam Verdict — "NOT Necessarily Congruent (Ambiguous Case SSA)!"',
            description:
            '• Because two completely different triangles share the exact same SSA measurements, **SSA is NEVER a valid congruence test** (Example 7c–d)!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\text{NOT Necessarily Congruent (Ambiguous SSA Trap!)}}'],
          ),
        ];

        const String hTex = '\\textbf{Congruence TRAP 1 (SSA): } \\text{Ambiguous Case — Two Different Triangles!}';
        return CongResult(
          congMode: 0,
          variant: 4,
          verdict: CongVerdict.ambiguousTrap,
          ruleRecallTitle: 'WARNING: SSA (Ass / Ambiguous Case) Does NOT Guarantee Congruence!',
          ruleRecallBody: 'When the equal angle is **NOT included** between the two equal sides (and is not \$90^\\circ\$), the free leg can swing inward or outward to form **TWO different triangles**!',
          finalAnswersLaTeX: const {
            'Verdict': '\\mathbf{\\text{NOT Necessarily Congruent}}',
            'Why It Fails': '\\text{Angle is NOT included (SSA Ambiguous Case)}',
            'Visual Proof': '\\triangle ABC_1 \\text{ (acute)} \\neq \\triangle ABC_2 \\text{ (obtuse)}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\text{SSA fails — two distinct triangles } \\triangle ABC_1 \\text{ and } \\triangle ABC_2 \\text{ exist!}}']),
          steps: steps,
          canvasData: CongCanvasData(
            totalSteps: steps.length,
            fills: [
              CongFilledRegion(vertices: [(x: 0, y: 0), (x: ax, y: ay), (x: c1x, y: 0)], stepIndex: 1, role: CongLayerRole.triangleOne),
              CongFilledRegion(vertices: [(x: 0, y: 0), (x: ax, y: ay), (x: c2x, y: 0)], stepIndex: 2, role: CongLayerRole.warningTrap, activeOnSteps: const [2, 3]),
            ],
            points: [
              const CongGeomPoint(x: 0, y: 0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
              CongGeomPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16, isHighlight: true),
              CongGeomPoint(x: c1x, y: 0, label: 'C₁', stepIndex: 1, labelDx: 10, labelDy: 16),
              CongGeomPoint(x: c2x, y: 0, label: 'C₂', stepIndex: 2, labelDx: -10, labelDy: 16, isHighlight: true),
            ],
            lines: [
              CongGeomLine(x1: 0, y1: 0, x2: c1x + 0.6, y2: 0, stepIndex: 1, role: CongLayerRole.guideline, arrowEnd: true),
              CongGeomLine(x1: 0, y1: 0, x2: ax, y2: ay, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 1, midLabel: '3.6'),
              CongGeomLine(x1: ax, y1: ay, x2: c1x, y2: 0, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 2, midLabel: '2.4 (Pos 1)', activeOnSteps: const [2]),
              CongGeomLine(x1: ax, y1: ay, x2: c2x, y2: 0, stepIndex: 2, role: CongLayerRole.warningTrap, isDashed: true, equalTickMarks: 2, midLabel: '2.4 (Pos 2!)', activeOnSteps: const [2, 3]),
            ],
            arcs: [
              CongGeomArc(cx: 0, cy: 0, radius: 0.85, startAngleRad: 0, sweepAngleRad: rad, stepIndex: 1, role: CongLayerRole.highlightMatch, label: '35°'),
              CongGeomArc(
                cx: ax,
                cy: ay,
                radius: swingR,
                startAngleRad: angAC2 - 0.12,
                sweepAngleRad: (angAC1 - angAC2) + 0.24,
                stepIndex: 2,
                role: CongLayerRole.warningTrap,
                fillSector: false,
                isDashed: true,
                label: 'Swing r=2.4',
                labelRadiusOffset: 0.35,
                activeOnSteps: const [2, 3],
              ),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '\\text{Both } \\triangle ABC_1 \\text{ and } \\triangle ABC_2 \\text{ have } |AB|=3.6, \\; |AC|=2.4, \\; \\hat{B}=35^\\circ!',
            card1Title: 'Given Pattern',
            card1LaTeX: '\\mathbf{\\text{SSA (Trap!)}}',
            card2Title: 'Triangles Possible',
            card2LaTeX: '\\mathbf{2 \\text{ Different } \\triangle\\text{s}}',
            card3Title: 'Verdict',
            card3LaTeX: '\\text{NOT Congruent!}',
            bottomSummaryLaTeX: '\\text{SSA Ambiguous Trap: Angle MUST be INCLUDED (SAS)!}',
          ),
        );

      default: // TRAP 2: AAA Similarity Trap (Same Angles, Different Sizes!)
        const double ox = 3.2;
        final List<CongStep> steps = const [
          CongStep(
            stepNumber: 1,
            ruleUsed: 'All 3 Angles Match (AAA)',
            title: 'Step 1: Compare All 3 Angles of Small \$\\triangle ABC\$ & Large \$\\triangle PQR\$!',
            description:
            '• Both triangles have the **EXACT SAME angles**: **\$55^\\circ, 65^\\circ, 60^\\circ\$** (`∠A=∠P`, `∠B=∠Q`, `∠C=∠R`).',
            mathLinesLaTeX: ['\\hat{A} = \\hat{P} = 60^\\circ, \\qquad \\hat{B} = \\hat{Q} = 55^\\circ, \\qquad \\hat{C} = \\hat{R} = 65^\\circ'],
            isRuleRecall: true,
          ),
          CongStep(
            stepNumber: 2,
            ruleUsed: 'Size Check — Similar vs. Congruent!',
            title: 'Step 2: Zooming a Triangle Preserves All Angles But Changes ALL Side Lengths!',
            description:
            '• Look at **\$\\triangle PQR\$**: every side is **\$1.6 \\times\$ longer** than **\$\\triangle ABC\$**!\n'
                '• Same shape + different size = **SIMILAR**, **NOT Congruent**! You ALWAYS need at least **ONE equal side** to prove congruence!',
            mathLinesLaTeX: ['\\triangle ABC \\sim \\triangle PQR \\; (\\text{Similar}), \\quad \\text{but } \\triangle ABC \\not\\equiv \\triangle PQR!'],
          ),
        ];

        const String hTex = '\\textbf{Congruence TRAP 2 (AAA): } \\text{Similar Shape, DIFFERENT Size!}';
        return CongResult(
          congMode: 0,
          variant: 5,
          verdict: CongVerdict.ambiguousTrap,
          ruleRecallTitle: 'WARNING: AAA Proves SIMILARITY Only — NEVER Congruence!',
          ruleRecallBody: 'Two triangles with identical angles can be giant and miniature copies of each other — you need **at least one equal corresponding side**!',
          finalAnswersLaTeX: const {
            'Verdict': '\\mathbf{\\text{NOT Necessarily Congruent (AAA)}}',
            'True Relationship': '\\text{Similar Only } (\\triangle ABC \\sim \\triangle PQR)',
            'Missing Piece': '\\text{At least 1 equal corresponding side!}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\text{AAA proves Similarity only — NOT Congruence!}}']),
          steps: steps,
          canvasData: CongCanvasData(
            totalSteps: steps.length,
            fills: const [
              CongFilledRegion(vertices: [(x: 0.0, y: 0.0), (x: 2.0, y: 0.0), (x: 0.9, y: 1.7)], stepIndex: 1, role: CongLayerRole.triangleOne),
              CongFilledRegion(vertices: [(x: ox, y: 0.0), (x: ox + 3.2, y: 0.0), (x: ox + 1.44, y: 2.72)], stepIndex: 2, role: CongLayerRole.warningTrap, activeOnSteps: [2]),
            ],
            points: const [
              CongGeomPoint(x: 0.0, y: 0.0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
              CongGeomPoint(x: 2.0, y: 0.0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
              CongGeomPoint(x: 0.9, y: 1.7, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
              CongGeomPoint(x: ox, y: 0.0, label: 'Q', stepIndex: 1, labelDx: -14, labelDy: 14),
              CongGeomPoint(x: ox + 3.2, y: 0.0, label: 'R', stepIndex: 1, labelDx: 14, labelDy: 14),
              CongGeomPoint(x: ox + 1.44, y: 2.72, label: 'P', stepIndex: 1, labelDx: 0, labelDy: -16),
            ],
            lines: const [
              CongGeomLine(x1: 0.0, y1: 0.0, x2: 2.0, y2: 0.0, stepIndex: 1, role: CongLayerRole.triangleOne, midLabel: 'Small', labelOffsetY: 16),
              CongGeomLine(x1: 0.0, y1: 0.0, x2: 0.9, y2: 1.7, stepIndex: 1, role: CongLayerRole.triangleOne),
              CongGeomLine(x1: 2.0, y1: 0.0, x2: 0.9, y2: 1.7, stepIndex: 1, role: CongLayerRole.triangleOne),
              CongGeomLine(x1: ox, y1: 0.0, x2: ox + 3.2, y2: 0.0, stepIndex: 1, role: CongLayerRole.warningTrap, midLabel: '1.6× Larger!', labelOffsetY: 16, activeOnSteps: [2]),
              CongGeomLine(x1: ox, y1: 0.0, x2: ox + 1.44, y2: 2.72, stepIndex: 1, role: CongLayerRole.warningTrap, activeOnSteps: [2]),
              CongGeomLine(x1: ox + 3.2, y1: 0.0, x2: ox + 1.44, y2: 2.72, stepIndex: 1, role: CongLayerRole.warningTrap, activeOnSteps: [2]),
            ],
            arcs: [
              CongGeomArc(cx: 0.0, cy: 0.0, radius: 0.55, startAngleRad: 0, sweepAngleRad: math.atan2(1.7, 0.9), stepIndex: 1, role: CongLayerRole.highlightMatch, label: '62°'),
              CongGeomArc(cx: ox, cy: 0.0, radius: 0.72, startAngleRad: 0, sweepAngleRad: math.atan2(1.7, 0.9), stepIndex: 1, role: CongLayerRole.highlightMatch, label: '62°'),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '\\text{Identical angles, DIFFERENT side lengths } \\implies \\text{Similar ONLY!}',
            card1Title: 'Given Pattern',
            card1LaTeX: '\\mathbf{\\text{AAA (Trap!)}}',
            card2Title: 'True Status',
            card2LaTeX: '\\text{Similar Only}',
            card3Title: 'Verdict',
            card3LaTeX: '\\text{NOT Congruent!}',
            bottomSummaryLaTeX: '\\text{AAA Trap: Equal angles do NOT guarantee equal size!}',
          ),
        );
    }
  }

  // ===========================================================================
  // MODE 1: TRIANGLE PAIR CONGRUENCE & VERTEX-ORDER CHECKER (△ABC vs △PQR)
  // Full 6-permutation matcher covering Example 7 & Ex. 14.2 #8a–d!
  // ===========================================================================
  static _CongEqToken _parseEqToken(String raw, int idx) {
    String s = raw.trim().toUpperCase().replaceAll(' ', '');
    if (s.isEmpty) {
      throw FormatException('Please choose Equality $idx between △ABC and △PQR.');
    }
    bool isRight = false;
    if (s.startsWith('R90:')) {
      isRight = true;
      s = s.substring(4);
    } else if (s.endsWith('=90') || s.endsWith('=90°')) {
      isRight = true;
      s = s.replaceFirst(RegExp(r'=90°?$'), '');
    }
    s = s.replaceAll('|', '').replaceAll('∠', '');
    final parts = s.split('=');
    if (parts.length != 2) {
      throw FormatException('Invalid equality "$raw". Use format like AB=PQ or B=Q.');
    }
    final String l = parts[0];
    final String r = parts[1];
    final Set<String> abcSet = {'A', 'B', 'C'};
    final Set<String> pqrSet = {'P', 'Q', 'R'};

    if (l.length == 2 && r.length == 2) {
      if (!abcSet.contains(l[0]) || !abcSet.contains(l[1]) || l[0] == l[1]) {
        throw FormatException('Left side "$l" must be a valid side of △ABC (AB, BC, or AC).');
      }
      if (!pqrSet.contains(r[0]) || !pqrSet.contains(r[1]) || r[0] == r[1]) {
        throw FormatException('Right side "$r" must be a valid side of △PQR (PQ, QR, or PR).');
      }
      return _CongEqToken(
        isSide: true,
        leftPart: l,
        rightPart: r,
        latexDisplay: '|$l| = |$r|',
      );
    } else if (l.length == 1 && r.length == 1) {
      if (!abcSet.contains(l) || !pqrSet.contains(r)) {
        throw FormatException('Angles must pair one vertex of △ABC with one of △PQR (e.g. B=Q).');
      }
      return _CongEqToken(
        isSide: false,
        isRightAngle: isRight,
        leftPart: l,
        rightPart: r,
        latexDisplay: isRight ? '\\hat{$l} = \\hat{$r} = 90^\\circ' : '\\hat{$l} = \\hat{$r}',
      );
    }
    throw FormatException('Equality "$raw" must match a side to a side (AB=PQ) or an angle to an angle (B=Q).');
  }

  static CongResult _solvePairVertexChecker({
    required String eq1,
    required String eq2,
    required String eq3,
  }) {
    final t1 = _parseEqToken(eq1, 1);
    final t2 = _parseEqToken(eq2, 2);
    final t3 = _parseEqToken(eq3, 3);
    final List<_CongEqToken> tokens = [t1, t2, t3];

    // Check duplicate conditions on △ABC
    final Set<String> leftKeys = {};
    for (final t in tokens) {
      final String k = t.isSide
          ? (t.leftPart.split('')..sort()).join()
          : 'ANG_${t.leftPart}';
      if (!leftKeys.add(k)) {
        throw const FormatException('Please choose 3 DIFFERENT conditions (two of your conditions refer to the exact same side or angle!).');
      }
    }

    // Enumerate all 6 bijections π: [A, B, C] -> [p0, p1, p2]
    const List<List<String>> perms = [
      ['P', 'Q', 'R'],
      ['P', 'R', 'Q'],
      ['Q', 'P', 'R'],
      ['Q', 'R', 'P'],
      ['R', 'P', 'Q'],
      ['R', 'Q', 'P'],
    ];

    List<String>? matchedPerm;
    for (final perm in perms) {
      final Map<String, String> map = {'A': perm[0], 'B': perm[1], 'C': perm[2]};
      bool allOk = true;
      for (final t in tokens) {
        if (t.isSide) {
          final Set<String> mappedSide = {map[t.leftPart[0]]!, map[t.leftPart[1]]!};
          final Set<String> targetSide = {t.rightPart[0], t.rightPart[1]};
          if (mappedSide.length != 2 || !mappedSide.containsAll(targetSide)) {
            allOk = false;
            break;
          }
        } else {
          if (map[t.leftPart] != t.rightPart) {
            allOk = false;
            break;
          }
        }
      }
      if (allOk) {
        matchedPerm = perm;
        break;
      }
    }

    final List<CongStep> steps = [];
    final String givenTex = tokens.map((t) => t.latexDisplay).join(', \\; ');

    if (matchedPerm == null) {
      // No consistent correspondence exists! (Non-corresponding positions)
      steps.add(CongStep(
        stepNumber: 1,
        ruleUsed: 'Test All 6 Possible Vertex Correspondences',
        title: 'Step 1: Try Matching Vertices of \$\\triangle ABC\$ to \$\\triangle PQR\$!',
        description:
        '• Given conditions: **\$$givenTex\$**.\n'
            '• Testing every possible letter pairing shows that the equal sides and equal angles do **NOT** line up in matching positions!',
        mathLinesLaTeX: [givenTex],
        isRuleRecall: true,
      ));
      steps.add(const CongStep(
        stepNumber: 2,
        ruleUsed: 'Non-Corresponding Positions Verdict',
        title: 'Step 2: Conclude — NOT Necessarily Congruent (Sides & Angles Do Not Correspond)!',
        description:
        '• For two triangles to be congruent, every equal side must sit opposite its matching equal angle. Because these conditions conflict in position, congruence cannot be proved!',
        mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\text{NOT Necessarily Congruent}}'],
      ));

      final String hTex = '\\textbf{Congruence Checker: } $givenTex';
      return CongResult(
        congMode: 1,
        verdict: CongVerdict.notCongruent,
        ruleRecallTitle: 'Corresponding Position Rule',
        ruleRecallBody: 'Equal sides MUST sit opposite equal angles! If no vertex order makes all 3 conditions line up, the triangles are NOT necessarily congruent.',
        finalAnswersLaTeX: const {
          'Verdict': '\\mathbf{\\text{NOT Congruent (Position Mismatch)}}',
          'Reason': '\\text{No vertex ordering aligns all 3 equalities!}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\text{Not Necessarily Congruent}}']),
        steps: steps,
        canvasData: CongCanvasData(
          totalSteps: steps.length,
          points: const [
            CongGeomPoint(x: 0.0, y: 0.0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
            CongGeomPoint(x: 2.8, y: 0.0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            CongGeomPoint(x: 1.1, y: 2.3, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
            CongGeomPoint(x: 4.2, y: 0.0, label: 'Q', stepIndex: 1, labelDx: -14, labelDy: 14),
            CongGeomPoint(x: 7.0, y: 0.0, label: 'R', stepIndex: 1, labelDx: 14, labelDy: 14),
            CongGeomPoint(x: 5.3, y: 2.3, label: 'P', stepIndex: 1, labelDx: 0, labelDy: -16),
          ],
          lines: const [
            CongGeomLine(x1: 0, y1: 0, x2: 2.8, y2: 0, stepIndex: 1, role: CongLayerRole.triangleOne),
            CongGeomLine(x1: 0, y1: 0, x2: 1.1, y2: 2.3, stepIndex: 1, role: CongLayerRole.triangleOne),
            CongGeomLine(x1: 2.8, y1: 0, x2: 1.1, y2: 2.3, stepIndex: 1, role: CongLayerRole.triangleOne),
            CongGeomLine(x1: 4.2, y1: 0, x2: 7.0, y2: 0, stepIndex: 1, role: CongLayerRole.warningTrap),
            CongGeomLine(x1: 4.2, y1: 0, x2: 5.3, y2: 2.3, stepIndex: 1, role: CongLayerRole.warningTrap),
            CongGeomLine(x1: 7.0, y1: 0, x2: 5.3, y2: 2.3, stepIndex: 1, role: CongLayerRole.warningTrap),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{No vertex ordering aligns all 3 given equalities!}',
          card1Title: 'Matching Order',
          card1LaTeX: '\\text{None}',
          card2Title: 'Test',
          card2LaTeX: '\\text{Fails}',
          card3Title: 'Verdict',
          card3LaTeX: '\\text{NOT Congruent}',
          bottomSummaryLaTeX: '\\text{No valid correspondence exists between } \\triangle ABC \\text{ and } \\triangle PQR!',
        ),
      );
    }

    // Valid vertex correspondence found: A -> p0, B -> p1, C -> p2!
    final String pA = matchedPerm[0], pB = matchedPerm[1], pC = matchedPerm[2];
    final String matchedTriName = '$pA$pB$pC';
    final List<_CongEqToken> sides = tokens.where((t) => t.isSide).toList();
    final List<_CongEqToken> angles = tokens.where((t) => !t.isSide).toList();

    late CongVerdict verdict;
    late String testCode;
    late String testReason;

    if (sides.length == 3) {
      verdict = CongVerdict.congruent;
      testCode = 'SSS';
      testReason = 'All three pairs of corresponding sides are equal!';
    } else if (sides.length == 2 && angles.length == 1) {
      final String angV = angles[0].leftPart;
      final bool onSide1 = sides[0].leftPart.contains(angV);
      final bool onSide2 = sides[1].leftPart.contains(angV);
      if (onSide1 && onSide2) {
        verdict = CongVerdict.congruent;
        testCode = 'SAS';
        testReason = 'Equal angle ∠$angV sits directly BETWEEN the two equal sides (Included Angle)!';
      } else if (angles[0].isRightAngle) {
        // Hypotenuse is the side NOT containing angV
        final bool hasHyp = !onSide1 || !onSide2;
        if (hasHyp) {
          verdict = CongVerdict.congruent;
          testCode = 'RHS';
          testReason = 'Right angle (90° at ∠$angV), equal hypotenuses (opposite 90°), and one other equal side!';
        } else {
          verdict = CongVerdict.congruent;
          testCode = 'SAS';
          testReason = 'Included 90° angle between two equal legs (SAS)!';
        }
      } else {
        verdict = CongVerdict.ambiguousTrap;
        testCode = 'SSA (Ambiguous Trap!)';
        testReason = 'Angle ∠$angV is NOT included between the two equal sides — this is the SSA Ambiguous Case!';
      }
    } else if (sides.length == 1 && angles.length == 2) {
      final String s = sides[0].leftPart;
      final bool includesBoth = s.contains(angles[0].leftPart) && s.contains(angles[1].leftPart);
      verdict = CongVerdict.congruent;
      testCode = includesBoth ? 'ASA' : 'AAS';
      testReason = includesBoth
          ? 'Two pairs of equal angles with the INCLUDED side ($s) between them!'
          : 'Two pairs of equal angles with a matching CORRESPONDING non-included side ($s)!';
    } else {
      verdict = CongVerdict.ambiguousTrap;
      testCode = 'AAA (Similar Only!)';
      testReason = 'Three equal angles prove SIMILARITY only — side lengths could be scaled differently!';
    }

    // Build correspondence rows + remaining 3 equal elements (for Ex. 14.2 #8!)
    final List<CongCorrespondenceRow> corrRows = [
      CongCorrespondenceRow(leftVertex: 'A', rightVertex: pA, reasonText: 'Matches vertex $pA in △$matchedTriName'),
      CongCorrespondenceRow(leftVertex: 'B', rightVertex: pB, reasonText: 'Matches vertex $pB in △$matchedTriName'),
      CongCorrespondenceRow(leftVertex: 'C', rightVertex: pC, reasonText: 'Matches vertex $pC in △$matchedTriName'),
    ];

    final Map<String, String> allSixPairs = {
      'AB': '|AB| = |$pA$pB|',
      'BC': '|BC| = |$pB$pC|',
      'AC': '|AC| = |$pA$pC|',
      'ANG_A': '\\hat{A} = \\hat{$pA}',
      'ANG_B': '\\hat{B} = \\hat{$pB}',
      'ANG_C': '\\hat{C} = \\hat{$pC}',
    };
    final List<String> remaining = [];
    if (verdict == CongVerdict.congruent) {
      for (final entry in allSixPairs.entries) {
        if (!leftKeys.contains(entry.key)) {
          remaining.add(entry.value);
        }
      }
    }

    steps.add(CongStep(
      stepNumber: 1,
      ruleUsed: 'List All 3 Given Equalities',
      title: 'Step 1: Classify the 3 Given Equalities (${sides.length} Side${sides.length == 1 ? "" : "s"}, ${angles.length} Angle${angles.length == 1 ? "" : "s"})',
      description: '• Given: **\$$givenTex\$**.\n• Count: **${sides.length} side equality(ies)** and **${angles.length} angle equality(ies)**.',
      mathLinesLaTeX: [givenTex],
      isRuleRecall: true,
    ));
    steps.add(CongStep(
      stepNumber: 2,
      ruleUsed: 'Match Vertices in Strictly Corresponding Order',
      title: 'Step 2: Map Vertices One-by-One → \$A \\leftrightarrow $pA\$, \$B \\leftrightarrow $pB\$, \$C \\leftrightarrow $pC\$!',
      description:
      '• Checking all 6 vertex orderings locks the exact correspondence: **\$A \\leftrightarrow $pA\$**, **\$B \\leftrightarrow $pB\$**, **\$C \\leftrightarrow $pC\$** (so **\$\\triangle ABC\$** lines up with **\$\\triangle $matchedTriName\$**)!',
      mathLinesLaTeX: ['A \\leftrightarrow $pA, \\qquad B \\leftrightarrow $pB, \\qquad C \\leftrightarrow $pC'],
    ));
    steps.add(CongStep(
      stepNumber: 3,
      ruleUsed: 'Congruence Test Verdict ($testCode)',
      title: verdict == CongVerdict.congruent
          ? 'Step 3: Apply the **$testCode** Test → \$\\triangle ABC \\equiv \\triangle $matchedTriName\$!'
          : 'Step 3: TRAP EXPOSED — **$testCode** Does NOT Guarantee Congruence!',
      description:
      '• **Reason:** $testReason${remaining.isNotEmpty ? '\n• **3 Remaining Equal Elements (CPCTC):** **\$${remaining.join(", \\; ")}\$**!' : ''}',
      mathLinesLaTeX: [
        verdict == CongVerdict.congruent
            ? '\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle $matchedTriName} \\quad (\\text{$testCode})'
            : '\\therefore \\; \\mathbf{\\text{NOT Necessarily Congruent } ($testCode)}',
        if (remaining.isNotEmpty) '\\text{Remaining 3 Equal Parts: } ${remaining.join(', \\; ')}',
      ],
    ));

    // Build side-by-side labelled dual triangle diagram reflecting matched ticks & arcs!
    const double ox = 4.2;
    final bool isRhsDraw = testCode == 'RHS';
    const double bx = 0.0, by = 0.0;
    const double cx = 3.0, cy = 0.0;
    final double ax = isRhsDraw ? 0.0 : 1.1;
    final double ay = 2.3;

    int tickFor(String normSide) {
      int tick = 1;
      for (final s in sides) {
        final String k = (s.leftPart.split('')..sort()).join();
        if (k == normSide) return tick;
        tick++;
      }
      return 0;
    }

    int arcFor(String v) {
      int idx = 1;
      for (final a in angles) {
        if (a.leftPart == v) return idx;
        idx++;
      }
      return 0;
    }

    final List<CongGeomArc> arcs = [];
    final List<CongGeomRightAngle> rAngles = [];
    final double angB = math.atan2(ay - by, ax - bx);
    final double angC = math.atan2(ay - cy, ax - cx);
    final double angAB = math.atan2(by - ay, bx - ax);
    final double angAC = math.atan2(cy - ay, cx - ax);

    void addAngleMark(String v, double vx, double vy, double st, double sw) {
      final int ac = arcFor(v);
      if (ac == 0) return;
      final bool isR = angles.any((a) => a.leftPart == v && a.isRightAngle);
      if (isR && isRhsDraw && v == 'B') {
        rAngles.add(CongGeomRightAngle(vx: vx, vy: vy, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.38, stepIndex: 1));
      } else {
        arcs.add(CongGeomArc(
          cx: vx,
          cy: vy,
          radius: 0.65,
          startAngleRad: st,
          sweepAngleRad: sw,
          stepIndex: 1,
          role: verdict == CongVerdict.congruent ? CongLayerRole.targetResult : CongLayerRole.warningTrap,
          arcCount: ac,
          label: isR ? '90°' : '',
        ));
      }
    }

    addAngleMark('B', bx, by, 0, angB);
    addAngleMark('B', bx + ox, by, 0, angB);
    addAngleMark('C', cx, cy, angC, math.pi - angC);
    addAngleMark('C', cx + ox, cy, angC, math.pi - angC);
    addAngleMark('A', ax, ay, angAB, angAC - angAB);
    addAngleMark('A', ax + ox, ay, angAB, angAC - angAB);

    final String hTex = verdict == CongVerdict.congruent
        ? '\\textbf{Congruence Verified ($testCode): } \\triangle ABC \\equiv \\triangle $matchedTriName'
        : '\\textbf{Congruence Check: } \\text{$testCode}';

    return CongResult(
      congMode: 1,
      verdict: verdict,
      ruleRecallTitle: 'Vertex-Order Rule: Match Every Letter to Its Exact Partner!',
      ruleRecallBody: 'Writing **\$\\triangle ABC \\equiv \\triangle $matchedTriName\$** immediately tells the examiner **\$A \\leftrightarrow $pA\$**, **\$B \\leftrightarrow $pB\$**, **\$C \\leftrightarrow $pC\$**!',
      correspondenceRows: corrRows,
      remainingEqualElementsLaTeX: remaining,
      finalAnswersLaTeX: {
        'Verdict': verdict == CongVerdict.congruent
            ? '\\mathbf{\\text{CONGRUENT ($testCode)}}'
            : '\\mathbf{\\text{NOT Necessarily Congruent}}',
        'Naming Order': verdict == CongVerdict.congruent
            ? '\\mathbf{\\triangle ABC \\equiv \\triangle $matchedTriName}'
            : '\\text{$testCode}',
        if (remaining.isNotEmpty) 'Remaining 3 Equal Parts': remaining.join(', \\; '),
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        verdict == CongVerdict.congruent
            ? '\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle $matchedTriName \\; (\\text{$testCode})}'
            : '\\therefore \\; \\mathbf{\\text{NOT Necessarily Congruent ($testCode)}}',
      ]),
      steps: steps,
      canvasData: CongCanvasData(
        totalSteps: steps.length,
        fills: verdict == CongVerdict.congruent
            ? [
          CongFilledRegion(vertices: [(x: ax, y: ay), (x: bx, y: by), (x: cx, y: cy)], stepIndex: 3, role: CongLayerRole.triangleOne),
          CongFilledRegion(vertices: [(x: ax + ox, y: ay), (x: bx + ox, y: by), (x: cx + ox, y: cy)], stepIndex: 3, role: CongLayerRole.triangleTwo),
        ]
            : const [],
        points: [
          CongGeomPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
          const CongGeomPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
          const CongGeomPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
          CongGeomPoint(x: ax + ox, y: ay, label: pA, stepIndex: 1, labelDx: 0, labelDy: -16),
          CongGeomPoint(x: bx + ox, y: by, label: pB, stepIndex: 1, labelDx: -14, labelDy: 14),
          CongGeomPoint(x: cx + ox, y: cy, label: pC, stepIndex: 1, labelDx: 14, labelDy: 14),
        ],
        lines: [
          CongGeomLine(x1: ax, y1: ay, x2: bx, y2: by, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: tickFor('AB')),
          CongGeomLine(x1: bx, y1: by, x2: cx, y2: cy, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: tickFor('BC')),
          CongGeomLine(x1: ax, y1: ay, x2: cx, y2: cy, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: tickFor('AC')),
          CongGeomLine(x1: ax + ox, y1: ay, x2: bx + ox, y2: by, stepIndex: 1, role: verdict == CongVerdict.congruent ? CongLayerRole.triangleTwo : CongLayerRole.warningTrap, equalTickMarks: tickFor('AB')),
          CongGeomLine(x1: bx + ox, y1: by, x2: cx + ox, y2: cy, stepIndex: 1, role: verdict == CongVerdict.congruent ? CongLayerRole.triangleTwo : CongLayerRole.warningTrap, equalTickMarks: tickFor('BC')),
          CongGeomLine(x1: ax + ox, y1: ay, x2: cx + ox, y2: cy, stepIndex: 1, role: verdict == CongVerdict.congruent ? CongLayerRole.triangleTwo : CongLayerRole.warningTrap, equalTickMarks: tickFor('AC')),
        ],
        arcs: arcs,
        rightAngles: rAngles,
        headerLaTeX: hTex,
        subHeaderLaTeX: givenTex,
        card1Title: 'Order',
        card1LaTeX: 'A\\leftrightarrow $pA, B\\leftrightarrow $pB, C\\leftrightarrow $pC',
        card2Title: 'Condition',
        card2LaTeX: '\\mathbf{\\text{$testCode}}',
        card3Title: 'Status',
        card3LaTeX: verdict == CongVerdict.congruent ? '\\text{Congruent } \\checkmark' : '\\text{Trap! } \\times',
        bottomSummaryLaTeX: verdict == CongVerdict.congruent
            ? '\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle $matchedTriName \\; (\\text{$testCode})}'
            : '\\text{$testCode — Not Necessarily Congruent!}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: SHARED-SIDE / OVERLAPPING COMPOSITE FIGURES (Ex. 8, Ex. 14.2 #2, #4, #6)
  // ===========================================================================
  static CongResult _solveCompositeFigures({required int variant}) {
    switch (variant) {
      case 0: // Example 8a (Fig. 14.37a): Altitude/Bisector Split △PQR ≡ △PTR (RHS / ASA!)
        const double qx = -2.2, qy = 0.0;
        const double rx = 0.0, ry = 0.0;
        const double tx = 2.2, ty = 0.0;
        const double px = 0.0, py = 2.8;
        final List<CongStep> steps = const [
          CongStep(
            stepNumber: 1,
            ruleUsed: 'Spot Hidden Shared Side & Straight-Line 90°!',
            title: 'Step 1: Identify Shared Side \$|PR|\$ & Both \$90^\\circ\$ Right Angles at \$R\$!',
            description:
            '• Along straight line **\$QRT\$**, since **\$\\hat{PRT} = 90^\\circ\$**, the adjacent angle **\$\\hat{PRQ} = 180^\\circ - 90^\\circ = 90^\\circ\$** too!\n'
                '• Vertical altitude **\$|PR| = |PR|\$** is a **common side** shared by BOTH **\$\\triangle PQR\$** and **\$\\triangle PTR\$**!',
            mathLinesLaTeX: ['\\hat{PRQ} = \\hat{PRT} = 90^\\circ, \\qquad |PR| = |PR| \\; (\\text{Common side})'],
            isRuleRecall: true,
          ),
          CongStep(
            stepNumber: 2,
            ruleUsed: 'Match Third Condition (ASA / RHS Symmetry!)',
            title: 'Step 2: Use Marked Equal Apex Halves (\$\\hat{QPR} = \\hat{TPR}\$) → \$\\triangle PQR \\equiv \\triangle PTR\$!',
            description:
            '• With **\$\\hat{QPR} = \\hat{TPR}\$** (marked at \$P\$), **\$|PR| = |PR|\$**, and **\$\\hat{PRQ} = \\hat{PRT} = 90^\\circ\$**, both triangles match by **ASA** — which ALSO gives **\$|PQ| = |PT|\$**, matching the textbook\'s **RHS** conclusion!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\triangle PQR \\equiv \\triangle PTR} \\quad (\\text{ASA / RHS})'],
          ),
        ];
        const String hTex = '\\textbf{Composite Figure (Ex. 8a): } \\triangle PQR \\equiv \\triangle PTR';
        return CongResult(
          congMode: 2,
          variant: 0,
          verdict: CongVerdict.congruent,
          ruleRecallTitle: 'Hidden Clues in Composite Figures: Always Look for Common Sides & Straight-Line 90°!',
          ruleRecallBody: 'Shared vertical line **\$|PR|\$** and supplementary **\$90^\\circ\$** angles immediately lock **\$\\triangle PQR \\equiv \\triangle PTR\$**!',
          correspondenceRows: const [
            CongCorrespondenceRow(leftVertex: 'P', rightVertex: 'P', reasonText: 'Shared top vertex (equal split angles)'),
            CongCorrespondenceRow(leftVertex: 'Q', rightVertex: 'T', reasonText: 'Symmetric outer base corners'),
            CongCorrespondenceRow(leftVertex: 'R', rightVertex: 'R', reasonText: 'Shared 90° right-angle foot'),
          ],
          remainingEqualElementsLaTeX: const ['|PQ| = |PT|', '|QR| = |TR|', '\\hat{Q} = \\hat{T}'],
          finalAnswersLaTeX: const {
            'Congruent Triangle': '\\mathbf{\\triangle PQR \\equiv \\triangle PTR}',
            'Condition': '\\mathbf{\\text{ASA / RHS}}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\triangle PQR \\equiv \\triangle PTR}']),
          steps: steps,
          canvasData: CongCanvasData(
            totalSteps: steps.length,
            fills: const [
              CongFilledRegion(vertices: [(x: px, y: py), (x: qx, y: qy), (x: rx, y: ry)], stepIndex: 2, role: CongLayerRole.triangleOne),
              CongFilledRegion(vertices: [(x: px, y: py), (x: tx, y: ty), (x: rx, y: ry)], stepIndex: 2, role: CongLayerRole.triangleTwo),
            ],
            points: const [
              CongGeomPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: 0, labelDy: -16),
              CongGeomPoint(x: qx, y: qy, label: 'Q', stepIndex: 1, labelDx: -14, labelDy: 14),
              CongGeomPoint(x: rx, y: ry, label: 'R', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
              CongGeomPoint(x: tx, y: ty, label: 'T', stepIndex: 1, labelDx: 14, labelDy: 14),
            ],
            lines: const [
              CongGeomLine(x1: qx, y1: qy, x2: tx, y2: ty, stepIndex: 1, role: CongLayerRole.triangleOne),
              CongGeomLine(x1: px, y1: py, x2: qx, y2: qy, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 1),
              CongGeomLine(x1: px, y1: py, x2: tx, y2: ty, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 1),
              CongGeomLine(x1: px, y1: py, x2: rx, y2: ry, stepIndex: 1, role: CongLayerRole.auxiliaryLine, isDashed: true, midLabel: 'Common PR', activeOnSteps: [1, 2]),
            ],
            rightAngles: const [
              CongGeomRightAngle(vx: rx, vy: ry, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.38, stepIndex: 1, activeOnSteps: [1]),
              CongGeomRightAngle(vx: rx, vy: ry, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: 0.38, stepIndex: 1, activeOnSteps: [1]),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '\\text{Common } |PR|, \\; \\hat{PRQ}=\\hat{PRT}=90^\\circ, \\; \\hat{QPR}=\\hat{TPR}',
            card1Title: 'Common Side',
            card1LaTeX: '|PR| = |PR|',
            card2Title: 'Order',
            card2LaTeX: '\\triangle PQR \\equiv \\triangle PTR',
            card3Title: 'Test',
            card3LaTeX: '\\mathbf{\\text{ASA / RHS}}',
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\triangle PQR \\equiv \\triangle PTR}',
          ),
        );

      case 1: // Example 8b (Fig. 14.37b): Overlapping △PQR ≡ △UQV (ASA!)
        const double qx = 0.0, qy = 0.0;
        const double vx = -2.4, vy = 2.6;
        const double px = -0.8, py = 2.6;
        const double ux = 0.8, uy = 2.6;
        const double rx = 2.4, ry = 2.6;

        final List<CongStep> steps = const [
          CongStep(
            stepNumber: 1,
            ruleUsed: 'Segment Addition for Overlapping Bases!',
            title: 'Step 1: Add Shared Middle Segment \$|PU|\$ to Equal Outer Parts (\$|VP| = |UR|\$) → \$|VU| = |PR|\$!',
            description:
            '• Given **\$|VP| = |UR|\$** (single ticks **`|`**).\n'
                '• Add the shared middle segment **\$|PU|\$** to both sides: **\$|VP| + |PU| = |PU| + |UR| \\implies |VU| = |PR|\$**!',
            mathLinesLaTeX: ['|VP| = |UR| \\implies |VP| + |PU| = |UR| + |PU| \\implies \\mathbf{|VU| = |PR|}'],
            isRuleRecall: true,
          ),
          CongStep(
            stepNumber: 2,
            ruleUsed: 'Angle Addition at Shared Vertex Q & ASA Match!',
            title: 'Step 2: Add Shared Middle Angle \$\\hat{PQU}\$ & Apply **ASA** → \$\\triangle PQR \\equiv \\triangle UQV\$!',
            description:
            '• Marked equal angles at **\$P\$** and **\$U\$**: **\$\\hat{QPR} = \\hat{QUV}\$**.\n'
                '• Adding shared **\$\\hat{PQU}\$** to equal outer angles **\$\\hat{VQP} = \\hat{UQR}\$** gives **\$\\hat{PQR} = \\hat{UQV}\$** (and by symmetry **\$\\hat{QRP} = \\hat{QVU}\$**)!\n'
                '• Therefore **\$\\triangle PQR \\equiv \\triangle UQV\$ (ASA)**!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\triangle PQR \\equiv \\triangle UQV} \\quad (\\text{ASA})'],
          ),
        ];
        const String hTex = '\\textbf{Overlapping Triangles (Ex. 8b): } \\triangle PQR \\equiv \\triangle UQV \\; (\\text{ASA})';
        return CongResult(
          congMode: 2,
          variant: 1,
          verdict: CongVerdict.congruent,
          ruleRecallTitle: 'Overlapping Triangles Trick: Add the Shared Middle Segment & Middle Angle!',
          ruleRecallBody: 'Adding **\$|PU|\$** to **\$|VP| = |UR|\$** creates equal full bases **\$|VU| = |PR|\$**!',
          correspondenceRows: const [
            CongCorrespondenceRow(leftVertex: 'P', rightVertex: 'U', reasonText: 'Marked equal top angles ∠QPR = ∠QUV'),
            CongCorrespondenceRow(leftVertex: 'Q', rightVertex: 'Q', reasonText: 'Shared bottom vertex (∠PQR = ∠UQV)'),
            CongCorrespondenceRow(leftVertex: 'R', rightVertex: 'V', reasonText: 'Symmetric outer top corners'),
          ],
          remainingEqualElementsLaTeX: const ['|PQ| = |UQ|', '|QR| = |QV|', '\\hat{R} = \\hat{V}'],
          finalAnswersLaTeX: const {
            'Congruent Triangle': '\\mathbf{\\triangle PQR \\equiv \\triangle UQV}',
            'Condition': '\\mathbf{\\text{ASA}}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\triangle PQR \\equiv \\triangle UQV \\; (\\text{ASA})}']),
          steps: steps,
          canvasData: CongCanvasData(
            totalSteps: steps.length,
            fills: const [
              CongFilledRegion(vertices: [(x: px, y: py), (x: qx, y: qy), (x: rx, y: ry)], stepIndex: 2, role: CongLayerRole.triangleOne),
              CongFilledRegion(vertices: [(x: ux, y: uy), (x: qx, y: qy), (x: vx, y: vy)], stepIndex: 2, role: CongLayerRole.triangleTwo),
            ],
            points: const [
              CongGeomPoint(x: vx, y: vy, label: 'V', stepIndex: 1, labelDx: -12, labelDy: -14),
              CongGeomPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: -4, labelDy: -16),
              CongGeomPoint(x: ux, y: uy, label: 'U', stepIndex: 1, labelDx: 4, labelDy: -16),
              CongGeomPoint(x: rx, y: ry, label: 'R', stepIndex: 1, labelDx: 12, labelDy: -14),
              CongGeomPoint(x: qx, y: qy, label: 'Q', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            ],
            lines: const [
              CongGeomLine(x1: vx, y1: vy, x2: px, y2: py, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 1, activeOnSteps: [1]),
              CongGeomLine(x1: px, y1: py, x2: ux, y2: uy, stepIndex: 1, role: CongLayerRole.auxiliaryLine, midLabel: 'Shared PU', activeOnSteps: [1]),
              CongGeomLine(x1: ux, y1: uy, x2: rx, y2: ry, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 1, activeOnSteps: [1]),
              CongGeomLine(x1: vx, y1: vy, x2: qx, y2: qy, stepIndex: 1, role: CongLayerRole.triangleTwo),
              CongGeomLine(x1: px, y1: py, x2: qx, y2: qy, stepIndex: 1, role: CongLayerRole.triangleOne),
              CongGeomLine(x1: ux, y1: uy, x2: qx, y2: qy, stepIndex: 1, role: CongLayerRole.triangleTwo),
              CongGeomLine(x1: rx, y1: ry, x2: qx, y2: qy, stepIndex: 1, role: CongLayerRole.triangleOne),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '|PR|=|UV|, \\; \\hat{QPR}=\\hat{QUV}, \\; \\hat{PQR}=\\hat{UQV} \\implies \\mathbf{\\text{ASA}}',
            card1Title: 'Base Addition',
            card1LaTeX: '|PR| = |UV|',
            card2Title: 'Order',
            card2LaTeX: '\\triangle PQR \\equiv \\triangle UQV',
            card3Title: 'Test',
            card3LaTeX: '\\mathbf{\\text{ASA}}',
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\triangle PQR \\equiv \\triangle UQV \\; (\\text{ASA})}',
          ),
        );

      case 2: // Ex. 14.2 #2a (Fig. 14.39a): Kite Shared Diagonal △ABC ≡ △ABY (SSS!)
        const double bx = 0.0, by = 0.0;
        const double ax = 4.2, ay = 0.0;
        const double cx = 1.6, cy = 1.8;
        const double yx = 1.6, yy = -1.8;
        final List<CongStep> steps = const [
          CongStep(
            stepNumber: 1,
            ruleUsed: 'Three Equal Sides (SSS) With Shared Diagonal AB!',
            title: 'Step 1: List All 3 Matching Side Pairs Between \$\\triangle ABC\$ and \$\\triangle ABY\$!',
            description:
            '• **1-tick pair:** **\$|BC| = |BY|\$** (`|`).\n'
                '• **2-tick pair:** **\$|AC| = |AY|\$** (`||`).\n'
                '• **Hidden 3rd side:** **\$|AB| = |AB|\$** *(common diagonal shared by BOTH triangles!)*',
            mathLinesLaTeX: ['|BC| = |BY|, \\qquad |AC| = |AY|, \\qquad |AB| = |AB| \\; (\\text{Common})'],
            isRuleRecall: true,
          ),
          CongStep(
            stepNumber: 2,
            ruleUsed: 'SSS Congruence & Exact Letter Order',
            title: 'Step 2: Conclude \$\\triangle ABC \\equiv \\triangle ABY\$ (SSS)!',
            description: '• Vertex order: **\$A \\leftrightarrow A\$**, **\$B \\leftrightarrow B\$**, **\$C \\leftrightarrow Y\$**!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle ABY} \\quad (\\text{SSS})'],
          ),
        ];
        const String hTex = '\\textbf{Kite Shared Diagonal: } \\triangle ABC \\equiv \\triangle ABY \\; (\\text{SSS})';
        return CongResult(
          congMode: 2,
          variant: 2,
          verdict: CongVerdict.congruent,
          ruleRecallTitle: 'Shared Diagonal = Free Equal Side!',
          ruleRecallBody: 'Two marked equal-side pairs PLUS common diagonal **\$|AB|\$** immediately give **SSS Congruence**!',
          correspondenceRows: const [
            CongCorrespondenceRow(leftVertex: 'A', rightVertex: 'A', reasonText: 'Shared right vertex (meeting 2-tick sides)'),
            CongCorrespondenceRow(leftVertex: 'B', rightVertex: 'B', reasonText: 'Shared left vertex (meeting 1-tick sides)'),
            CongCorrespondenceRow(leftVertex: 'C', rightVertex: 'Y', reasonText: 'Mirror-image top & bottom tips'),
          ],
          remainingEqualElementsLaTeX: const ['\\hat{CAB} = \\hat{YAB}', '\\hat{CBA} = \\hat{YBA}', '\\hat{C} = \\hat{Y}'],
          finalAnswersLaTeX: const {
            'Congruent to △ABC': '\\mathbf{\\triangle ABY}',
            'Condition': '\\mathbf{\\text{SSS}}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle ABY \\; (\\text{SSS})}']),
          steps: steps,
          canvasData: CongCanvasData(
            totalSteps: steps.length,
            fills: const [
              CongFilledRegion(vertices: [(x: ax, y: ay), (x: bx, y: by), (x: cx, y: cy)], stepIndex: 2, role: CongLayerRole.triangleOne),
              CongFilledRegion(vertices: [(x: ax, y: ay), (x: bx, y: by), (x: yx, y: yy)], stepIndex: 2, role: CongLayerRole.triangleTwo),
            ],
            points: const [
              CongGeomPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 4),
              CongGeomPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: 14, labelDy: 4),
              CongGeomPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 0, labelDy: -16),
              CongGeomPoint(x: yx, y: yy, label: 'Y', stepIndex: 1, labelDx: 0, labelDy: 16),
            ],
            lines: const [
              CongGeomLine(x1: bx, y1: by, x2: cx, y2: cy, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 1),
              CongGeomLine(x1: bx, y1: by, x2: yx, y2: yy, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 1),
              CongGeomLine(x1: ax, y1: ay, x2: cx, y2: cy, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 2),
              CongGeomLine(x1: ax, y1: ay, x2: yx, y2: yy, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 2),
              CongGeomLine(x1: bx, y1: by, x2: ax, y2: ay, stepIndex: 1, role: CongLayerRole.auxiliaryLine, isDashed: true, midLabel: 'Common AB', activeOnSteps: [1, 2]),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '|BC|=|BY|, \\; |AC|=|AY|, \\; |AB|=|AB| \\implies \\mathbf{\\text{SSS}}',
            card1Title: 'Common Side',
            card1LaTeX: '|AB| = |AB|',
            card2Title: 'Congruent Δ',
            card2LaTeX: '\\mathbf{\\triangle ABY}',
            card3Title: 'Test',
            card3LaTeX: '\\mathbf{\\text{SSS}}',
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle ABY \\; (\\text{SSS})}',
          ),
        );

      case 3: // Ex. 14.2 #2b (Fig. 14.39b): Parallelogram Strip △ABC ≡ △PQR (AAS / ASA!)
        final List<CongStep> steps = const [
          CongStep(
            stepNumber: 1,
            ruleUsed: 'Parallel Strip + Marked Equal Sides & Angles',
            title: 'Step 1: Match Both Equal Angle Pairs & Corresponding Side Between \$\\triangle ABC\$ & \$\\triangle PQR\$!',
            description:
            '• Marked equal sides: **\$|AC| = |PR|\$** (`||`).\n'
                '• Marked equal obtuse corners: **\$\\hat{ACB} = \\hat{PRQ}\$** (`|`).\n'
                '• Because **\$\\overline{RA} \\parallel \\overline{PC}\$**, alternate interior angles give **\$\\hat{CAB} = \\hat{RPQ}\$** (and **\$\\hat{ABC} = \\hat{PQR}\$**)!',
            mathLinesLaTeX: ['|AC| = |PR|, \\qquad \\hat{ACB} = \\hat{PRQ}, \\qquad \\hat{CAB} = \\hat{RPQ}'],
            isRuleRecall: true,
          ),
          CongStep(
            stepNumber: 2,
            ruleUsed: 'ASA / AAS Congruence & Exact Vertex Order',
            title: 'Step 2: Match Vertices Carefully → \$\\triangle ABC \\equiv \\triangle PQR\$ (ASA / AAS)!',
            description: '• Vertex order: **\$A \\leftrightarrow P\$**, **\$B \\leftrightarrow Q\$**, **\$C \\leftrightarrow R\$**!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle PQR} \\quad (\\text{ASA / AAS})'],
          ),
        ];
        const String hTex = '\\textbf{Parallelogram Strip (Ex. 14.2 \\#2b): } \\triangle ABC \\equiv \\triangle PQR';
        return CongResult(
          congMode: 2,
          variant: 3,
          verdict: CongVerdict.congruent,
          ruleRecallTitle: 'Flipped Triangles Inside a Parallel Strip — Watch the Reversed Order!',
          ruleRecallBody: 'Because one triangle points UP and the other points DOWN, **\$C \\leftrightarrow R\$** (obtuse corners) and **\$A \\leftrightarrow P\$** (acute tips)!',
          correspondenceRows: const [
            CongCorrespondenceRow(leftVertex: 'A', rightVertex: 'P', reasonText: 'Opposite acute tips (∠CAB = ∠RPQ)'),
            CongCorrespondenceRow(leftVertex: 'B', rightVertex: 'Q', reasonText: 'Inner slant corners (∠ABC = ∠PQR)'),
            CongCorrespondenceRow(leftVertex: 'C', rightVertex: 'R', reasonText: 'Marked obtuse corners (∠ACB = ∠PRQ)'),
          ],
          remainingEqualElementsLaTeX: const ['|AB| = |PQ|', '|BC| = |QR|', '\\hat{B} = \\hat{Q}'],
          finalAnswersLaTeX: const {
            'Congruent to △ABC': '\\mathbf{\\triangle PQR}',
            'Condition': '\\mathbf{\\text{ASA / AAS}}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle PQR}']),
          steps: steps,
          canvasData: CongCanvasData(
            totalSteps: steps.length,
            fills: const [
              CongFilledRegion(vertices: [(x: 0.0, y: 0.0), (x: 2.0, y: 2.4), (x: 0.8, y: 2.4)], stepIndex: 2, role: CongLayerRole.triangleTwo),
              CongFilledRegion(vertices: [(x: 4.4, y: 2.4), (x: 2.4, y: 0.0), (x: 3.6, y: 0.0)], stepIndex: 2, role: CongLayerRole.triangleOne),
            ],
            points: const [
              CongGeomPoint(x: 0.0, y: 0.0, label: 'P', stepIndex: 1, labelDx: -14, labelDy: 14),
              CongGeomPoint(x: 0.8, y: 2.4, label: 'R', stepIndex: 1, labelDx: -12, labelDy: -14),
              CongGeomPoint(x: 2.0, y: 2.4, label: 'Q', stepIndex: 1, labelDx: 0, labelDy: -16),
              CongGeomPoint(x: 4.4, y: 2.4, label: 'A', stepIndex: 1, labelDx: 14, labelDy: -14),
              CongGeomPoint(x: 3.6, y: 0.0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
              CongGeomPoint(x: 2.4, y: 0.0, label: 'B', stepIndex: 1, labelDx: 0, labelDy: 16),
            ],
            lines: const [
              CongGeomLine(x1: 0.8, y1: 2.4, x2: 4.4, y2: 2.4, stepIndex: 1, role: CongLayerRole.auxiliaryLine, parallelChevrons: 1),
              CongGeomLine(x1: 0.0, y1: 0.0, x2: 3.6, y2: 0.0, stepIndex: 1, role: CongLayerRole.auxiliaryLine, parallelChevrons: 1),
              CongGeomLine(x1: 0.0, y1: 0.0, x2: 0.8, y2: 2.4, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 2),
              CongGeomLine(x1: 0.0, y1: 0.0, x2: 2.0, y2: 2.4, stepIndex: 1, role: CongLayerRole.triangleTwo),
              CongGeomLine(x1: 3.6, y1: 0.0, x2: 4.4, y2: 2.4, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 2),
              CongGeomLine(x1: 2.4, y1: 0.0, x2: 4.4, y2: 2.4, stepIndex: 1, role: CongLayerRole.triangleOne),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '|AC|=|PR|, \\; \\hat{ACB}=\\hat{PRQ}, \\; \\hat{CAB}=\\hat{RPQ}',
            card1Title: 'Equal Sides',
            card1LaTeX: '|AC| = |PR|',
            card2Title: 'Congruent Δ',
            card2LaTeX: '\\mathbf{\\triangle PQR}',
            card3Title: 'Test',
            card3LaTeX: '\\mathbf{\\text{ASA / AAS}}',
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle PQR}',
          ),
        );

      case 4: // Ex. 14.2 #2c (Fig. 14.39c): Symmetric Tri-Split Triangle △ABC ≡ △AFC (SSS!)
        const double ax = 0.0, ay = 2.8;
        const double bx = -2.2, by = 0.0;
        const double fx = 2.2, fy = 0.0;
        const double cx = 0.0, cy = 0.8;

        final List<CongStep> steps = const [
          CongStep(
            stepNumber: 1,
            ruleUsed: 'Three Matching Sides With Common Middle Spine AC!',
            title: 'Step 1: List All 3 Side Equalities Between \$\\triangle ABC\$ & \$\\triangle AFC\$!',
            description:
            '• **1-tick outer sides:** **\$|AB| = |AF|\$** (`|`).\n'
                '• **2-tick inner legs:** **\$|BC| = |FC|\$** (`||`).\n'
                '• **Shared vertical spine:** **\$|AC| = |AC|\$** *(common side!)*',
            mathLinesLaTeX: ['|AB| = |AF|, \\qquad |BC| = |FC|, \\qquad |AC| = |AC| \\; (\\text{Common})'],
            isRuleRecall: true,
          ),
          CongStep(
            stepNumber: 2,
            ruleUsed: 'SSS Congruence',
            title: 'Step 2: Conclude \$\\triangle ABC \\equiv \\triangle AFC\$ (SSS)!',
            description: '• Vertex order: **\$A \\leftrightarrow A\$**, **\$B \\leftrightarrow F\$**, **\$C \\leftrightarrow C\$**!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle AFC} \\quad (\\text{SSS})'],
          ),
        ];
        const String hTex = '\\textbf{Symmetric Tri-Split (Ex. 14.2 \\#2c): } \\triangle ABC \\equiv \\triangle AFC \\; (\\text{SSS})';
        return CongResult(
          congMode: 2,
          variant: 4,
          verdict: CongVerdict.congruent,
          ruleRecallTitle: 'Mirror-Image Triangles Sharing Spine AC!',
          ruleRecallBody: 'Two marked side pairs plus shared spine **\$|AC|\$** prove **\$\\triangle ABC \\equiv \\triangle AFC\$ (SSS)**!',
          correspondenceRows: const [
            CongCorrespondenceRow(leftVertex: 'A', rightVertex: 'A', reasonText: 'Shared top apex'),
            CongCorrespondenceRow(leftVertex: 'B', rightVertex: 'F', reasonText: 'Mirror-image left & right base corners'),
            CongCorrespondenceRow(leftVertex: 'C', rightVertex: 'C', reasonText: 'Shared interior point'),
          ],
          remainingEqualElementsLaTeX: const ['\\hat{BAC} = \\hat{FAC}', '\\hat{ABC} = \\hat{AFC}', '\\hat{ACB} = \\hat{ACF}'],
          finalAnswersLaTeX: const {
            'Congruent to △ABC': '\\mathbf{\\triangle AFC}',
            'Condition': '\\mathbf{\\text{SSS}}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle AFC \\; (\\text{SSS})}']),
          steps: steps,
          canvasData: CongCanvasData(
            totalSteps: steps.length,
            fills: const [
              CongFilledRegion(vertices: [(x: ax, y: ay), (x: bx, y: by), (x: cx, y: cy)], stepIndex: 2, role: CongLayerRole.triangleOne),
              CongFilledRegion(vertices: [(x: ax, y: ay), (x: fx, y: fy), (x: cx, y: cy)], stepIndex: 2, role: CongLayerRole.triangleTwo),
            ],
            points: const [
              CongGeomPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
              CongGeomPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
              CongGeomPoint(x: fx, y: fy, label: 'F', stepIndex: 1, labelDx: 14, labelDy: 14),
              CongGeomPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 14, labelDy: -8, isHighlight: true),
            ],
            lines: const [
              CongGeomLine(x1: ax, y1: ay, x2: bx, y2: by, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 1),
              CongGeomLine(x1: ax, y1: ay, x2: fx, y2: fy, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 1),
              CongGeomLine(x1: bx, y1: by, x2: cx, y2: cy, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 2),
              CongGeomLine(x1: fx, y1: fy, x2: cx, y2: cy, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 2),
              CongGeomLine(x1: bx, y1: by, x2: fx, y2: fy, stepIndex: 1, role: CongLayerRole.guideline),
              CongGeomLine(x1: ax, y1: ay, x2: cx, y2: cy, stepIndex: 1, role: CongLayerRole.auxiliaryLine, isDashed: true, midLabel: 'Common AC', activeOnSteps: [1, 2]),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '|AB|=|AF|, \\; |BC|=|FC|, \\; |AC|=|AC| \\implies \\mathbf{\\text{SSS}}',
            card1Title: 'Common Spine',
            card1LaTeX: '|AC| = |AC|',
            card2Title: 'Congruent Δ',
            card2LaTeX: '\\mathbf{\\triangle AFC}',
            card3Title: 'Test',
            card3LaTeX: '\\mathbf{\\text{SSS}}',
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle AFC \\; (\\text{SSS})}',
          ),
        );

      case 5: // Ex. 14.2 #2d (Fig. 14.39d): Bowtie Diagonals △ABC ≡ △AST (SAS!)
        const double sx = -1.6, sy = 1.6;
        const double cx = 2.0, cy = 1.6;
        const double bx = 1.6, by = -1.6;
        const double tx = -2.0, ty = -1.6;
        const double ax = 0.0, ay = 0.0;

        final List<CongStep> steps = const [
          CongStep(
            stepNumber: 1,
            ruleUsed: 'Hidden Clue: Vertically Opposite Angles at Centre A!',
            title: 'Step 1: Spot Vertically Opposite Angles at \$A\$ Between Equal Bisected Diagonals!',
            description:
            '• **1-tick diagonal halves:** **\$|AB| = |AS|\$** (`|`).\n'
                '• **2-tick diagonal halves:** **\$|AC| = |AT|\$** (`||`).\n'
                '• **Included X-Shape Angles:** **\$\\hat{BAC} = \\hat{SAT}\$** *(vertically opposite angles at intersection **\$A\$**!)*',
            mathLinesLaTeX: ['|AB| = |AS|, \\qquad \\hat{BAC} = \\hat{SAT} \\; (\\text{Vert. opp.}), \\qquad |AC| = |AT|'],
            isRuleRecall: true,
          ),
          CongStep(
            stepNumber: 2,
            ruleUsed: 'SAS Congruence & Exact Vertex Order',
            title: 'Step 2: Conclude \$\\triangle ABC \\equiv \\triangle AST\$ (SAS)!',
            description: '• Vertex order: **\$A \\leftrightarrow A\$**, **\$B \\leftrightarrow S\$** (1-tick ends), **\$C \\leftrightarrow T\$** (2-tick ends)!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle AST} \\quad (\\text{SAS})'],
          ),
        ];
        const String hTex = '\\textbf{Bowtie Diagonals (Ex. 14.2 \\#2d): } \\triangle ABC \\equiv \\triangle AST \\; (\\text{SAS})';
        return CongResult(
          congMode: 2,
          variant: 5,
          verdict: CongVerdict.congruent,
          ruleRecallTitle: 'Whenever Two Lines Cross in an X-Shape, Vertically Opposite Angles Are FREE!',
          ruleRecallBody: 'Two bisected diagonals plus vertically opposite **\$\\hat{BAC} = \\hat{SAT}\$** prove **\$\\triangle ABC \\equiv \\triangle AST\$ (SAS)**!',
          correspondenceRows: const [
            CongCorrespondenceRow(leftVertex: 'A', rightVertex: 'A', reasonText: 'Shared crossing point (vertically opposite ∠s)'),
            CongCorrespondenceRow(leftVertex: 'B', rightVertex: 'S', reasonText: 'Endpoints of 1-tick halves AB ↔ AS'),
            CongCorrespondenceRow(leftVertex: 'C', rightVertex: 'T', reasonText: 'Endpoints of 2-tick halves AC ↔ AT'),
          ],
          remainingEqualElementsLaTeX: const ['|BC| = |ST|', '\\hat{ABC} = \\hat{AST}', '\\hat{ACB} = \\hat{ATS}'],
          finalAnswersLaTeX: const {
            'Congruent to △ABC': '\\mathbf{\\triangle AST}',
            'Condition': '\\mathbf{\\text{SAS}}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle AST \\; (\\text{SAS})}']),
          steps: steps,
          canvasData: CongCanvasData(
            totalSteps: steps.length,
            fills: const [
              CongFilledRegion(vertices: [(x: ax, y: ay), (x: bx, y: by), (x: cx, y: cy)], stepIndex: 2, role: CongLayerRole.triangleOne),
              CongFilledRegion(vertices: [(x: ax, y: ay), (x: sx, y: sy), (x: tx, y: ty)], stepIndex: 2, role: CongLayerRole.triangleTwo),
            ],
            points: const [
              CongGeomPoint(x: sx, y: sy, label: 'S', stepIndex: 1, labelDx: -14, labelDy: -12),
              CongGeomPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 14, labelDy: -12),
              CongGeomPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
              CongGeomPoint(x: tx, y: ty, label: 'T', stepIndex: 1, labelDx: -14, labelDy: 14),
              CongGeomPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -18, isHighlight: true),
            ],
            lines: const [
              CongGeomLine(x1: sx, y1: sy, x2: ax, y2: ay, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 1),
              CongGeomLine(x1: ax, y1: ay, x2: bx, y2: by, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 1),
              CongGeomLine(x1: tx, y1: ty, x2: ax, y2: ay, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 2),
              CongGeomLine(x1: ax, y1: ay, x2: cx, y2: cy, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 2),
              CongGeomLine(x1: bx, y1: by, x2: cx, y2: cy, stepIndex: 1, role: CongLayerRole.triangleOne),
              CongGeomLine(x1: sx, y1: sy, x2: tx, y2: ty, stepIndex: 1, role: CongLayerRole.triangleTwo),
              CongGeomLine(x1: sx, y1: sy, x2: cx, y2: cy, stepIndex: 1, role: CongLayerRole.guideline),
              CongGeomLine(x1: tx, y1: ty, x2: bx, y2: by, stepIndex: 1, role: CongLayerRole.guideline),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '|AB|=|AS|, \\; \\hat{BAC}=\\hat{SAT}, \\; |AC|=|AT| \\implies \\mathbf{\\text{SAS}}',
            card1Title: 'Hidden Angle',
            card1LaTeX: '\\text{Vert. Opp. at } A',
            card2Title: 'Congruent Δ',
            card2LaTeX: '\\mathbf{\\triangle AST}',
            card3Title: 'Test',
            card3LaTeX: '\\mathbf{\\text{SAS}}',
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle AST \\; (\\text{SAS})}',
          ),
        );

      case 6: // Ex. 14.2 #6 (Fig. 14.42): Rectangle Diagonal △ABC ≡ △CDA (RHS!)
        const double dx = 0.0, dy = 0.0;
        const double cx = 4.0, cy = 0.0;
        const double bx = 4.0, by = 2.4;
        const double ax = 0.0, ay = 2.4;
        final List<CongStep> steps = const [
          CongStep(
            stepNumber: 1,
            ruleUsed: 'RHS Conditions on Rectangle Diagonal AC!',
            title: 'Step 1: List All 3 RHS Conditions Between \$\\triangle ABC\$ and \$\\triangle CDA\$!',
            description:
            '• **Right Angles (R):** **\$\\hat{ABC} = \\hat{CDA} = 90^\\circ\$** (marked right angles!).\n'
                '• **Common Hypotenuse (H):** **\$|AC| = |CA|\$** *(shared diagonal opposite both \$90^\\circ\$ corners!)*.\n'
                '• **Equal Sides (S):** **\$|AB| = |CD|\$** *(marked `||` — opposite sides of rectangle!)*',
            mathLinesLaTeX: ['\\hat{B} = \\hat{D} = 90^\\circ \\; (\\text{R}), \\quad |AC| = |CA| \\; (\\text{H}), \\quad |AB| = |CD| \\; (\\text{S})'],
            isRuleRecall: true,
          ),
          CongStep(
            stepNumber: 2,
            ruleUsed: 'Exact Vertex-Order Alert! (△CDA, Not △ADC!)',
            title: 'Step 2: YES, Congruent by **RHS** — Write Strict Vertex Order \$\\triangle ABC \\equiv \\triangle CDA\$!',
            description:
            '• **Exam Naming Precision:** Because **\$|AB|\$** matches **\$|CD|\$** (not **\$|AD|\$**!), **\$A \\leftrightarrow C\$**, **\$B \\leftrightarrow D\$** (\$90^\\circ\$), and **\$C \\leftrightarrow A\$**!\n'
                '• Therefore the exact congruent order is **\$\\triangle ABC \\equiv \\triangle CDA\$ (RHS)**!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle CDA} \\quad (\\text{RHS})'],
          ),
        ];
        const String hTex = '\\textbf{Rectangle Diagonal (Ex. 14.2 \\#6): } \\triangle ABC \\equiv \\triangle CDA \\; (\\text{RHS})';
        return CongResult(
          congMode: 2,
          variant: 6,
          verdict: CongVerdict.congruent,
          ruleRecallTitle: 'Watch the Flipped Vertex Order Along a Diagonal!',
          ruleRecallBody: 'Yes, the two halves are congruent by **RHS**, and matching the equal sides carefully gives exact order **\$\\triangle ABC \\equiv \\triangle CDA\$**!',
          correspondenceRows: const [
            CongCorrespondenceRow(leftVertex: 'A', rightVertex: 'C', reasonText: 'End of 2-tick side AB ↔ CD'),
            CongCorrespondenceRow(leftVertex: 'B', rightVertex: 'D', reasonText: '90° right-angle corners ∠B = ∠D = 90°'),
            CongCorrespondenceRow(leftVertex: 'C', rightVertex: 'A', reasonText: 'Opposite end of shared hypotenuse AC ↔ CA'),
          ],
          remainingEqualElementsLaTeX: const ['|BC| = |DA|', '\\hat{BAC} = \\hat{DCA}', '\\hat{BCA} = \\hat{DAC}'],
          finalAnswersLaTeX: const {
            'Answer': '\\mathbf{\\text{YES — Congruent (RHS)}}',
            'Strict Order': '\\mathbf{\\triangle ABC \\equiv \\triangle CDA}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle CDA \\; (\\text{RHS})}']),
          steps: steps,
          canvasData: CongCanvasData(
            totalSteps: steps.length,
            fills: const [
              CongFilledRegion(vertices: [(x: ax, y: ay), (x: bx, y: by), (x: cx, y: cy)], stepIndex: 2, role: CongLayerRole.triangleOne),
              CongFilledRegion(vertices: [(x: cx, y: cy), (x: dx, y: dy), (x: ax, y: ay)], stepIndex: 2, role: CongLayerRole.triangleTwo),
            ],
            points: const [
              CongGeomPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: -14, labelDy: -12),
              CongGeomPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: 14, labelDy: -12),
              CongGeomPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
              CongGeomPoint(x: dx, y: dy, label: 'D', stepIndex: 1, labelDx: -14, labelDy: 14),
            ],
            lines: const [
              CongGeomLine(x1: ax, y1: ay, x2: bx, y2: by, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 2),
              CongGeomLine(x1: bx, y1: by, x2: cx, y2: cy, stepIndex: 1, role: CongLayerRole.triangleOne),
              CongGeomLine(x1: dx, y1: dy, x2: cx, y2: cy, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 2),
              CongGeomLine(x1: dx, y1: dy, x2: ax, y2: ay, stepIndex: 1, role: CongLayerRole.triangleTwo),
              CongGeomLine(x1: ax, y1: ay, x2: cx, y2: cy, stepIndex: 1, role: CongLayerRole.auxiliaryLine, isDashed: true, midLabel: 'Common Hyp AC', activeOnSteps: [1, 2]),
            ],
            rightAngles: const [
              CongGeomRightAngle(vx: bx, vy: by, angle1Rad: math.pi, angle2Rad: -math.pi / 2, sizeWorld: 0.36, stepIndex: 1, activeOnSteps: [1]),
              CongGeomRightAngle(vx: dx, vy: dy, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.36, stepIndex: 1, activeOnSteps: [1]),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '\\hat{B}=\\hat{D}=90^\\circ, \\; |AC|=|CA|, \\; |AB|=|CD| \\implies \\mathbf{\\text{RHS}}',
            card1Title: 'Common Hyp',
            card1LaTeX: '|AC| = |CA|',
            card2Title: 'Strict Order',
            card2LaTeX: '\\mathbf{\\triangle ABC \\equiv \\triangle CDA}',
            card3Title: 'Test',
            card3LaTeX: '\\mathbf{\\text{RHS}}',
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\triangle ABC \\equiv \\triangle CDA \\; (\\text{RHS})}',
          ),
        );

      default: // Variant 7: Ex. 14.2 #4 (Fig. 14.40) — Central-Star Hexagon
        final List<CongStep> steps = const [
          CongStep(
            stepNumber: 1,
            ruleUsed: 'Spot Equal Spokes & Vertically Opposite Angles Around Centre O!',
            title: 'Step 1: Compare Opposite Triangles Around Centre \$O\$ Using Equal Spokes & Vertically Opposite Angles!',
            description:
            '• Opposite radial spokes are equal (**\$|OA| = |OD|\$**, **\$|OB| = |OE|\$**, **\$|OC| = |OF|\$**) and angles directly across centre **\$O\$** are **vertically opposite**!\n'
                '• By **SAS Congruence**, opposite pairs match: **\$\\triangle OAB \\equiv \\triangle ODE\$**, **\$\\triangle OBC \\equiv \\triangle OEF\$**, and **\$\\triangle OAF \\equiv \\triangle ODC\$**!',
            mathLinesLaTeX: [
              '\\triangle OAB \\equiv \\triangle ODE \\; (\\text{SAS})',
              '\\triangle OBC \\equiv \\triangle OEF \\; (\\text{SAS})',
              '\\triangle OAF \\equiv \\triangle ODC \\; (\\text{SAS})',
            ],
            isRuleRecall: true,
          ),
        ];
        const String hTex = '\\textbf{Central-Star Hexagon (Ex. 14.2 \\#4): } \\text{Opposite } \\triangle\\text{s Congruent by SAS}';
        return CongResult(
          congMode: 2,
          variant: 7,
          verdict: CongVerdict.congruent,
          ruleRecallTitle: 'Central Symmetry Around O Produces 3 Opposite Congruent Pairs!',
          ruleRecallBody: 'Equal radial spokes on straight diameters + vertically opposite angles at **\$O\$** give **SAS** around the entire star!',
          finalAnswersLaTeX: const {
            'Pair 1': '\\triangle OAB \\equiv \\triangle ODE \\; (\\text{SAS})',
            'Pair 2': '\\triangle OBC \\equiv \\triangle OEF \\; (\\text{SAS})',
            'Pair 3': '\\triangle OAF \\equiv \\triangle ODC \\; (\\text{SAS})',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, const ['\\triangle OAB \\equiv \\triangle ODE, \\; \\triangle OBC \\equiv \\triangle OEF, \\; \\triangle OAF \\equiv \\triangle ODC']),
          steps: steps,
          canvasData: CongCanvasData(
            totalSteps: steps.length,
            fills: const [
              CongFilledRegion(vertices: [(x: 0, y: 0), (x: -2.0, y: -0.4), (x: -1.4, y: 1.8)], stepIndex: 1, role: CongLayerRole.triangleOne),
              CongFilledRegion(vertices: [(x: 0, y: 0), (x: 2.0, y: 0.4), (x: 1.4, y: -1.8)], stepIndex: 1, role: CongLayerRole.triangleTwo),
            ],
            points: const [
              CongGeomPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: 0, labelDy: -16, isHighlight: true),
              CongGeomPoint(x: -2.0, y: -0.4, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 6),
              CongGeomPoint(x: -1.4, y: 1.8, label: 'B', stepIndex: 1, labelDx: -14, labelDy: -10),
              CongGeomPoint(x: 0.8, y: 1.7, label: 'D', stepIndex: 1, labelDx: 10, labelDy: -12),
              CongGeomPoint(x: 2.0, y: 0.4, label: 'E', stepIndex: 1, labelDx: 14, labelDy: 4),
              CongGeomPoint(x: 0.4, y: -1.8, label: 'F', stepIndex: 1, labelDx: 10, labelDy: 14),
            ],
            lines: const [
              CongGeomLine(x1: -2.0, y1: -0.4, x2: 2.0, y2: 0.4, stepIndex: 1, role: CongLayerRole.auxiliaryLine),
              CongGeomLine(x1: -1.4, y1: 1.8, x2: 1.4, y2: -1.8, stepIndex: 1, role: CongLayerRole.auxiliaryLine),
              CongGeomLine(x1: -2.0, y1: -0.4, x2: -1.4, y2: 1.8, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 1),
              CongGeomLine(x1: -1.4, y1: 1.8, x2: 0.8, y2: 1.7, stepIndex: 1, role: CongLayerRole.guideline),
              CongGeomLine(x1: 0.8, y1: 1.7, x2: 2.0, y2: 0.4, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 1),
              CongGeomLine(x1: 2.0, y1: 0.4, x2: 0.4, y2: -1.8, stepIndex: 1, role: CongLayerRole.guideline),
              CongGeomLine(x1: 0.4, y1: -1.8, x2: -2.0, y2: -0.4, stepIndex: 1, role: CongLayerRole.guideline),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: '\\text{Opposite triangles around } O \\text{ match by SAS!}',
            card1Title: 'Equal Spokes',
            card1LaTeX: '|OA|=|OE|, \\; |OB|=|OF|',
            card2Title: 'Centre Angle',
            card2LaTeX: '\\text{Vert. Opp. at } O',
            card3Title: 'Test',
            card3LaTeX: '\\mathbf{\\text{SAS}}',
            bottomSummaryLaTeX: '\\triangle OAB \\equiv \\triangle ODE \\; (\\text{SAS})',
          ),
        );
    }
  }

  // ===========================================================================
  // MODE 3: WAEC ANGLE-SIDE-POSITION TRAP SOLVER (Ex. 14.2 #5 WAEC & #7)
  // ===========================================================================
  static CongResult _solveAngleSidePositionTrap({
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required int pos1,
    required String p4Raw,
    required String p5Raw,
    required String p6Raw,
    required int pos2,
  }) {
    final double t1a1 = _parsePos(p1Raw, 'Triangle 1 Angle 1 (°)');
    final double t1a2 = _parsePos(p2Raw, 'Triangle 1 Angle 2 (°)');
    final double s1 = _parsePos(p3Raw, 'Triangle 1 Side Length');
    final double t2a1 = _parsePos(p4Raw, 'Triangle 2 Angle 1 (°)');
    final double t2a2 = _parsePos(p5Raw, 'Triangle 2 Angle 2 (°)');
    final double s2 = _parsePos(p6Raw, 'Triangle 2 Side Length');

    if (t1a1 + t1a2 >= 180.0 - 1e-6) {
      throw const FormatException('Triangle 1 angles must sum to strictly less than 180°!');
    }
    if (t2a1 + t2a2 >= 180.0 - 1e-6) {
      throw const FormatException('Triangle 2 angles must sum to strictly less than 180°!');
    }

    final double t1a3 = 180.0 - (t1a1 + t1a2);
    final double t2a3 = 180.0 - (t2a1 + t2a2);

    // Determine the exact angle OPPOSITE the given side in each triangle!
    final double oppAng1 = pos1 == 0 ? t1a3 : (pos1 == 1 ? t1a1 : t1a2);
    final double oppAng2 = pos2 == 0 ? t2a3 : (pos2 == 1 ? t2a1 : t2a2);

    final List<double> sorted1 = [t1a1, t1a2, t1a3]..sort();
    final List<double> sorted2 = [t2a1, t2a2, t2a3]..sort();
    final bool anglesMatch = (sorted1[0] - sorted2[0]).abs() < 0.05 &&
        (sorted1[1] - sorted2[1]).abs() < 0.05 &&
        (sorted1[2] - sorted2[2]).abs() < 0.05;
    final bool lengthsMatch = (s1 - s2).abs() < 1e-5;
    final bool positionsMatch = (oppAng1 - oppAng2).abs() < 0.05;
    final bool isCong = anglesMatch && lengthsMatch && positionsMatch;

    final List<CongStep> steps = [
      CongStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Always Find the Missing 3rd Angle FIRST! (180°)',
        title: 'Step 1: Calculate the Missing 3rd Angle in BOTH Triangles!',
        description:
        '• **Triangle 1:** Third angle = **\$180^\\circ - (${fmt(t1a1)}^\\circ + ${fmt(t1a2)}^\\circ) = \\mathbf{${fmt(t1a3)}^\\circ}\$**.\n'
            '• **Triangle 2:** Third angle = **\$180^\\circ - (${fmt(t2a1)}^\\circ + ${fmt(t2a2)}^\\circ) = \\mathbf{${fmt(t2a3)}^\\circ}\$**.\n'
            '• **Angle Set Match?** ${anglesMatch ? "**YES!** Both triangles have the exact same 3 angles (**\$${fmt(sorted1[0])}^\\circ, ${fmt(sorted1[1])}^\\circ, ${fmt(sorted1[2])}^\\circ\$**)!" : "**NO!** The two triangles do not even share the same three angles!"}',
        mathLinesLaTeX: [
          '\\triangle 1: \\; ${fmt(t1a1)}^\\circ, \\; ${fmt(t1a2)}^\\circ, \\; \\mathbf{${fmt(t1a3)}^\\circ}',
          '\\triangle 2: \\; ${fmt(t2a1)}^\\circ, \\; ${fmt(t2a2)}^\\circ, \\; \\mathbf{${fmt(t2a3)}^\\circ}',
        ],
        isRuleRecall: true,
      ),
      CongStep(
        stepNumber: 2,
        ruleUsed: 'Map Which Angle Each Given Side Sits Directly OPPOSITE!',
        title: 'Step 2 (The WAEC Trap Detector!): Check Which Angle Each Side Sits Opposite!',
        description:
        '• In **Triangle 1**, side **\$${fmt(s1)}\\text{ cm}\$** sits directly opposite **\$\\mathbf{${fmt(oppAng1)}^\\circ}\$**!\n'
            '• In **Triangle 2**, side **\$${fmt(s2)}\\text{ cm}\$** sits directly opposite **\$\\mathbf{${fmt(oppAng2)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '\\triangle 1: \\; ${fmt(s1)}\\text{ cm is opposite } \\mathbf{${fmt(oppAng1)}^\\circ}',
          '\\triangle 2: \\; ${fmt(s2)}\\text{ cm is opposite } \\mathbf{${fmt(oppAng2)}^\\circ}',
        ],
      ),
      CongStep(
        stepNumber: 3,
        ruleUsed: isCong ? 'ASA / AAS Congruence Confirmed!' : 'WAEC Trap Exposed!',
        title: isCong
            ? 'Step 3: CONGRUENT (**ASA / AAS**) — Same Angles, Same Side Length, AND Same Opposite Position!'
            : 'Step 3: NOT CONGRUENT — ${!anglesMatch ? "Angles Differ!" : (!lengthsMatch ? "Side Lengths Differ (${fmt(s1)} cm ≠ ${fmt(s2)} cm)!" : "Position Trap! ${fmt(s1)} cm Sits Opposite ${fmt(oppAng1)}° in Δ1 vs ${fmt(oppAng2)}° in Δ2!")}',
        description: isCong
            ? '• Because all 3 angles match AND the equal **\$${fmt(s1)}\\text{ cm}\$** side sits opposite the **exact same \$${fmt(oppAng1)}^\\circ\$ angle** in BOTH triangles, they are **100% CONGRUENT (ASA / AAS)** ✓!'
            : (!lengthsMatch
            ? '• Even though both triangles have the same angles, **\$${fmt(s1)}\\text{ cm} \\neq ${fmt(s2)}\\text{ cm}\$** — they are **similar only, NOT congruent**!'
            : '• **Classic WAEC Trap!** Even though both triangles have the same angles and an **\$${fmt(s1)}\\text{ cm}\$** side, in Triangle 1 it faces **\$${fmt(oppAng1)}^\\circ\$** while in Triangle 2 it faces **\$${fmt(oppAng2)}^\\circ\$** — so the sides are NOT in corresponding positions (**similar only, NOT congruent**)!'),
        mathLinesLaTeX: [
          isCong
              ? '\\therefore \\; \\mathbf{\\triangle 1 \\equiv \\triangle 2 \\quad (\\text{ASA / AAS})}'
              : '\\therefore \\; \\mathbf{\\triangle 1 \\not\\equiv \\triangle 2} \\quad (\\text{NOT Congruent!})',
        ],
      ),
    ];

    // Draw side-by-side triangles highlighting the side & its opposite angle!
    const double ox = 4.2;
    const double baseW = 3.0;
    final double h1 = (baseW * math.sin(_degToRad(t1a1)) * math.sin(_degToRad(t1a2)) / math.sin(_degToRad(t1a3))).clamp(1.2, 2.6);
    final double topX1 = (h1 / math.tan(_degToRad(t1a1))).clamp(0.4, 2.6);

    final String hTex = isCong
        ? '\\textbf{WAEC Position Check: } \\text{CONGRUENT (ASA / AAS)}'
        : '\\textbf{WAEC Position Trap: } \\text{NOT Congruent!}';

    return CongResult(
      congMode: 3,
      verdict: isCong ? CongVerdict.congruent : CongVerdict.notCongruent,
      ruleRecallTitle: 'WAEC Golden Rule: Equal Side MUST Sit Opposite the EXACT SAME Angle!',
      ruleRecallBody: 'Never say "ASA/AAS" just because you see two equal angles and one equal number! Always compute the 3rd angle and check **which angle each side sits directly opposite**!',
      finalAnswersLaTeX: {
        'Triangle 1': '${fmt(s1)}\\text{ cm opp. } ${fmt(oppAng1)}^\\circ',
        'Triangle 2': '${fmt(s2)}\\text{ cm opp. } ${fmt(oppAng2)}^\\circ',
        'Verdict': isCong
            ? '\\mathbf{\\text{CONGRUENT (ASA / AAS)}}'
            : '\\mathbf{\\text{NOT CONGRUENT (Trap!)}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        isCong ? '\\therefore \\; \\mathbf{\\text{Congruent (ASA / AAS)}}' : '\\therefore \\; \\mathbf{\\text{Not Congruent}}',
      ]),
      steps: steps,
      canvasData: CongCanvasData(
        totalSteps: steps.length,
        fills: [
          CongFilledRegion(vertices: [(x: 0, y: 0), (x: baseW, y: 0), (x: topX1, y: h1)], stepIndex: 1, role: CongLayerRole.triangleOne),
          CongFilledRegion(vertices: [(x: ox, y: 0), (x: ox + baseW, y: 0), (x: ox + topX1, y: h1)], stepIndex: 1, role: isCong ? CongLayerRole.triangleTwo : CongLayerRole.warningTrap),
        ],
        points: [
          const CongGeomPoint(x: 0, y: 0, label: 'B₁', stepIndex: 1, labelDx: -14, labelDy: 14),
          const CongGeomPoint(x: baseW, y: 0, label: 'C₁', stepIndex: 1, labelDx: 14, labelDy: 14),
          CongGeomPoint(x: topX1, y: h1, label: 'A₁', stepIndex: 1, labelDx: 0, labelDy: -16),
          const CongGeomPoint(x: ox, y: 0, label: 'B₂', stepIndex: 1, labelDx: -14, labelDy: 14),
          const CongGeomPoint(x: ox + baseW, y: 0, label: 'C₂', stepIndex: 1, labelDx: 14, labelDy: 14),
          CongGeomPoint(x: ox + topX1, y: h1, label: 'A₂', stepIndex: 1, labelDx: 0, labelDy: -16),
        ],
        lines: [
          CongGeomLine(x1: 0, y1: 0, x2: baseW, y2: 0, stepIndex: 1, role: pos1 == 0 ? CongLayerRole.targetResult : CongLayerRole.triangleOne, midLabel: pos1 == 0 ? '${fmt(s1)} cm' : '', labelOffsetY: 16, activeOnSteps: pos1 == 0 ? const [2, 3] : const []),
          CongGeomLine(x1: baseW, y1: 0, x2: topX1, y2: h1, stepIndex: 1, role: pos1 == 1 ? CongLayerRole.targetResult : CongLayerRole.triangleOne, midLabel: pos1 == 1 ? '${fmt(s1)} cm' : '', activeOnSteps: pos1 == 1 ? const [2, 3] : const []),
          CongGeomLine(x1: 0, y1: 0, x2: topX1, y2: h1, stepIndex: 1, role: pos1 == 2 ? CongLayerRole.targetResult : CongLayerRole.triangleOne, midLabel: pos1 == 2 ? '${fmt(s1)} cm' : '', activeOnSteps: pos1 == 2 ? const [2, 3] : const []),
          CongGeomLine(x1: ox, y1: 0, x2: ox + baseW, y2: 0, stepIndex: 1, role: pos2 == 0 ? (isCong ? CongLayerRole.targetResult : CongLayerRole.warningTrap) : CongLayerRole.triangleTwo, midLabel: pos2 == 0 ? '${fmt(s2)} cm' : '', labelOffsetY: 16, activeOnSteps: pos2 == 0 ? const [2, 3] : const []),
          CongGeomLine(x1: ox + baseW, y1: 0, x2: ox + topX1, y2: h1, stepIndex: 1, role: pos2 == 1 ? (isCong ? CongLayerRole.targetResult : CongLayerRole.warningTrap) : CongLayerRole.triangleTwo, midLabel: pos2 == 1 ? '${fmt(s2)} cm' : '', activeOnSteps: pos2 == 1 ? const [2, 3] : const []),
          CongGeomLine(x1: ox, y1: 0, x2: ox + topX1, y2: h1, stepIndex: 1, role: pos2 == 2 ? (isCong ? CongLayerRole.targetResult : CongLayerRole.warningTrap) : CongLayerRole.triangleTwo, midLabel: pos2 == 2 ? '${fmt(s2)} cm' : '', activeOnSteps: pos2 == 2 ? const [2, 3] : const []),
        ],
        arcs: [
          CongGeomArc(cx: 0, cy: 0, radius: 0.62, startAngleRad: 0, sweepAngleRad: math.atan2(h1, topX1), stepIndex: 1, role: CongLayerRole.highlightMatch, label: '${fmt(t1a1)}°'),
          CongGeomArc(cx: baseW, cy: 0, radius: 0.62, startAngleRad: math.atan2(h1, topX1 - baseW), sweepAngleRad: math.pi - math.atan2(h1, topX1 - baseW), stepIndex: 1, role: CongLayerRole.highlightMatch, label: '${fmt(t1a2)}°'),
          CongGeomArc(cx: ox, cy: 0, radius: 0.62, startAngleRad: 0, sweepAngleRad: math.atan2(h1, topX1), stepIndex: 1, role: CongLayerRole.highlightMatch, label: '${fmt(t2a1)}°'),
          CongGeomArc(cx: ox + baseW, cy: 0, radius: 0.62, startAngleRad: math.atan2(h1, topX1 - baseW), sweepAngleRad: math.pi - math.atan2(h1, topX1 - baseW), stepIndex: 1, role: CongLayerRole.highlightMatch, label: '${fmt(t2a2)}°'),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\triangle 1: ${fmt(s1)}\\text{ opp. } ${fmt(oppAng1)}^\\circ \\quad | \\quad \\triangle 2: ${fmt(s2)}\\text{ opp. } ${fmt(oppAng2)}^\\circ',
        card1Title: 'Δ1 Opposite ∠',
        card1LaTeX: '${fmt(oppAng1)}^\\circ',
        card2Title: 'Δ2 Opposite ∠',
        card2LaTeX: '${fmt(oppAng2)}^\\circ',
        card3Title: 'Verdict',
        card3LaTeX: isCong ? '\\text{Congruent } \\checkmark' : '\\text{Trap! } \\times',
        bottomSummaryLaTeX: isCong
            ? '\\therefore \\; \\mathbf{\\text{CONGRUENT (ASA / AAS)}}'
            : '\\therefore \\; \\mathbf{\\text{NOT Congruent — Position/Length Mismatch!}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: FORMAL CONGRUENCE RIDER PROOFS (Ex. 14.2 #3 & #9)
  // ===========================================================================
  static CongResult _solveFormalRiders({required int variant}) {
    if (variant == 0) {
      // Ex. 14.2 #3: Straight lines ABC and AYZ meet at A; |AC| = |AZ|, |BC| = |YZ|. Prove ∠ACY = ∠AZB!
      const double ax = 0.0, ay = 0.0;
      final double bx = 2.0 * math.cos(_degToRad(50)), by = 2.0 * math.sin(_degToRad(50));
      final double cx = 3.8 * math.cos(_degToRad(50)), cy = 3.8 * math.sin(_degToRad(50));
      const double yx = 2.0, yy = 0.0;
      const double zx = 3.8, zy = 0.0;

      const proof = CongFormalProof(
        theoremTitle: 'Intersecting Straight-Lines Congruence Rider (Ex. 14.2 #3)',
        statementWords:
        'ABC and AYZ are two straight lines which meet at A. Given |AC| = |AZ| and |BC| = |YZ|, prove that ∠ACY = ∠AZB.',
        givenLaTeX: '\\text{Straight lines } ABC \\text{ and } AYZ \\text{ meeting at } A; \\; |AC| = |AZ|, \\; |BC| = |YZ|',
        toProveLaTeX: '\\hat{ACY} = \\hat{AZB}',
        constructionText: 'Join C to Y and Z to B to form overlapping triangles △ACY and △AZB.',
        proofRows: [
          CongProofRow(statementLaTeX: '|AB| = |AC| - |BC| = |AZ| - |YZ| = |AY|', reasonText: 'Subtract equal segments |BC| = |YZ| from equal totals |AC| = |AZ|!', stepIndex: 1),
          CongProofRow(statementLaTeX: '|AC| = |AZ|', reasonText: 'Given (Side S)', stepIndex: 2),
          CongProofRow(statementLaTeX: '\\hat{CAY} = \\hat{ZAB}', reasonText: 'Common (exact same shared angle at vertex A — Included Angle A!)', stepIndex: 2),
          CongProofRow(statementLaTeX: '|AY| = |AB|', reasonText: 'Proved in Step 1 above (Side S)', stepIndex: 2),
          CongProofRow(statementLaTeX: '\\therefore \\; \\triangle ACY \\equiv \\triangle AZB \\; (\\text{SAS})', reasonText: 'Two sides and included angle ∠A match identically!', stepIndex: 3),
          CongProofRow(statementLaTeX: '\\therefore \\; \\hat{ACY} = \\hat{AZB}', reasonText: 'Corresponding angles of congruent △ACY and △AZB! Q.E.D.', stepIndex: 3),
        ],
      );

      final List<CongStep> steps = const [
        CongStep(
          stepNumber: 1,
          ruleUsed: 'Segment Subtraction (Unlock |AB| = |AY|!)',
          title: 'Step 1: Subtract Equal Tails (\$|BC| = |YZ|\$) From Equal Totals (\$|AC| = |AZ|\$) → \$|AB| = |AY|\$!',
          description:
          '• Since **\$A, B, C\$** lie on a straight line, **\$|AB| = |AC| - |BC|\$**.\n'
              '• Since **\$A, Y, Z\$** lie on a straight line, **\$|AY| = |AZ| - |YZ|\$**.\n'
              '• Because **\$|AC| = |AZ|\$** and **\$|BC| = |YZ|\$**, subtracting gives **\$|AB| = |AY|\$**!',
          mathLinesLaTeX: ['|AB| = |AC| - |BC| = |AZ| - |YZ| = \\mathbf{|AY|}'],
          isRuleRecall: true,
        ),
        CongStep(
          stepNumber: 2,
          ruleUsed: 'Compare △ACY and △AZB (Shared Angle ∠A!)',
          title: 'Step 2: List All 3 SAS Conditions for Overlapping \$\\triangle ACY\$ and \$\\triangle AZB\$!',
          description:
          '• **Side 1:** **\$|AC| = |AZ|\$** *(given)*.\n'
              '• **Included Angle:** **\$\\hat{A} = \\hat{A}\$** *(shared angle at apex **\$A\$**)*.\n'
              '• **Side 2:** **\$|AY| = |AB|\$** *(proved in Step 1)*!',
          mathLinesLaTeX: ['|AC|=|AZ| \\; (\\text{S}), \\quad \\hat{A}=\\hat{A} \\; (\\text{A}), \\quad |AY|=|AB| \\; (\\text{S})'],
        ),
        CongStep(
          stepNumber: 3,
          ruleUsed: 'SAS Congruence → Corresponding Angles (Q.E.D.)',
          title: 'Step 3: Conclude \$\\triangle ACY \\equiv \\triangle AZB\$ (SAS) → Therefore \$\\hat{ACY} = \\hat{AZB}\$!',
          description:
          '• Because **\$C \\leftrightarrow Z\$** in congruent **\$\\triangle ACY \\equiv \\triangle AZB\$**, their corresponding angles are equal: **\$\\hat{ACY} = \\hat{AZB}\$** ✓ (**Q.E.D.**)!',
          mathLinesLaTeX: ['\\triangle ACY \\equiv \\triangle AZB \\; (\\text{SAS}) \\implies \\mathbf{\\hat{ACY} = \\hat{AZB}} \\; (\\text{Q.E.D.})'],
        ),
      ];

      const String hTex = '\\textbf{Congruence Rider Proof (Ex. 14.2 \\#3): } \\text{Prove } \\hat{ACY} = \\hat{AZB}';
      return CongResult(
        congMode: 4,
        variant: 0,
        verdict: CongVerdict.congruent,
        ruleRecallTitle: 'Overlapping-Triangle Rider Strategy: Subtract Equal Tails + Use Common Angle ∠A!',
        ruleRecallBody: 'Proving **\$|AB| = |AY|\$** first unlocks **SAS Congruence** cleanly on overlapping **\$\\triangle ACY\$** and **\$\\triangle AZB\$**!',
        formalProof: proof,
        correspondenceRows: const [
          CongCorrespondenceRow(leftVertex: 'A', rightVertex: 'A', reasonText: 'Shared apex angle ∠A'),
          CongCorrespondenceRow(leftVertex: 'C', rightVertex: 'Z', reasonText: 'Outer ends of equal lines AC ↔ AZ'),
          CongCorrespondenceRow(leftVertex: 'Y', rightVertex: 'B', reasonText: 'Inner points of equal segments AY ↔ AB'),
        ],
        finalAnswersLaTeX: const {
          'Congruent Pair': '\\triangle ACY \\equiv \\triangle AZB \\; (\\text{SAS})',
          'Proved Result': '\\mathbf{\\hat{ACY} = \\hat{AZB}} \\; (\\text{Q.E.D.})',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\hat{ACY} = \\hat{AZB}} \\; (\\text{Q.E.D.})']),
        steps: steps,
        canvasData: CongCanvasData(
          totalSteps: steps.length,
          fills: [
            CongFilledRegion(vertices: [(x: ax, y: ay), (x: cx, y: cy), (x: yx, y: yy)], stepIndex: 3, role: CongLayerRole.triangleOne, activeOnSteps: const [3]),
            CongFilledRegion(vertices: [(x: ax, y: ay), (x: zx, y: zy), (x: bx, y: by)], stepIndex: 3, role: CongLayerRole.triangleTwo, activeOnSteps: const [3]),
          ],
          points: [
            const CongGeomPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14, isHighlight: true),
            CongGeomPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: -14, labelDy: -6),
            CongGeomPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 0, labelDy: -16),
            const CongGeomPoint(x: yx, y: yy, label: 'Y', stepIndex: 1, labelDx: 0, labelDy: 16),
            const CongGeomPoint(x: zx, y: zy, label: 'Z', stepIndex: 1, labelDx: 14, labelDy: 14),
          ],
          lines: [
            CongGeomLine(x1: ax, y1: ay, x2: bx, y2: by, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 1, activeOnSteps: const [1, 2]),
            CongGeomLine(x1: bx, y1: by, x2: cx, y2: cy, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 2, activeOnSteps: const [1]),
            const CongGeomLine(x1: ax, y1: ay, x2: yx, y2: yy, stepIndex: 1, role: CongLayerRole.triangleOne, equalTickMarks: 1, activeOnSteps: [1, 2]),
            const CongGeomLine(x1: yx, y1: yy, x2: zx, y2: zy, stepIndex: 1, role: CongLayerRole.triangleTwo, equalTickMarks: 2, activeOnSteps: [1]),
            CongGeomLine(x1: cx, y1: cy, x2: yx, y2: yy, stepIndex: 2, role: CongLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: const [2, 3]),
            CongGeomLine(x1: zx, y1: zy, x2: bx, y2: by, stepIndex: 2, role: CongLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: const [2, 3]),
          ],
          arcs: [
            CongGeomArc(cx: ax, cy: ay, radius: 0.72, startAngleRad: 0, sweepAngleRad: _degToRad(50), stepIndex: 2, role: CongLayerRole.targetResult, label: 'Common ∠A', activeOnSteps: const [2]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '|AB|=|AY|, \\; |AC|=|AZ|, \\; \\text{common } \\hat{A} \\implies \\triangle ACY \\equiv \\triangle AZB \\; (\\text{SAS})',
          card1Title: 'Step 1',
          card1LaTeX: '|AB| = |AY|',
          card2Title: 'Congruence',
          card2LaTeX: '\\triangle ACY \\equiv \\triangle AZB',
          card3Title: 'Proved',
          card3LaTeX: '\\mathbf{\\hat{ACY} = \\hat{AZB}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\hat{ACY} = \\hat{AZB}} \\; (\\text{Q.E.D.})',
        ),
      );
    } else {
      // Variant 1: Ex. 14.2 #9 (Fig. 14.44) — Kite Perpendicular Bisector: Prove (a) |PQ| = |PS|, (b) ∠QRP = ∠SRP!
      const double px = -1.6, py = 0.0;
      const double tx = 0.0, ty = 0.0;
      const double rx = 3.2, ry = 0.0;
      const double qx = 0.0, qy = 1.5;
      const double sx = 0.0, sy = -1.5;

      const proof = CongFormalProof(
        theoremTitle: 'Kite Perpendicular-Bisector Rider (Ex. 14.2 #9)',
        statementWords:
        'In quadrilateral PQRS, diagonal PR intersects diagonal QS perpendicularly at T such that |QT| = |ST|. Prove that: (a) |PQ| = |PS|, and (b) ∠QRP = ∠SRP.',
        givenLaTeX: '\\overline{PR} \\perp \\overline{QS} \\text{ at } T \\text{ and } |QT| = |ST|',
        toProveLaTeX: '(a)\\; |PQ| = |PS| \\qquad (b)\\; \\hat{QRP} = \\hat{SRP}',
        constructionText: 'Label intersection of PR and QS as T. Notice straight line QTS and straight line PTR make all 4 centre angles 90°!',
        proofRows: [
          CongProofRow(statementLaTeX: '|QT| = |ST|', reasonText: 'Given (Side S — marked 1-tick |)', stepIndex: 1),
          CongProofRow(statementLaTeX: '\\hat{PTQ} = \\hat{PTS} = 90^\\circ', reasonText: 'Adjacent angles on straight line QTS (Included Angle A)', stepIndex: 1),
          CongProofRow(statementLaTeX: '|PT| = |PT|', reasonText: 'Common side of △PQT and △PST (Side S)', stepIndex: 1),
          CongProofRow(statementLaTeX: '\\therefore \\; \\triangle PQT \\equiv \\triangle PST \\; (\\text{SAS}) \\implies |PQ| = |PS|', reasonText: 'Corresponding sides of congruent triangles! Proves (a)!', stepIndex: 2),
          CongProofRow(statementLaTeX: '|QT|=|ST|, \\; \\hat{RTQ}=\\hat{RTS}=90^\\circ, \\; |RT|=|RT|', reasonText: 'Same SAS conditions in right-side △RQT and △RST!', stepIndex: 3),
          CongProofRow(statementLaTeX: '\\therefore \\; \\triangle RQT \\equiv \\triangle RST \\; (\\text{SAS}) \\implies \\hat{QRP} = \\hat{SRP}', reasonText: 'Corresponding angles ∠QRT = ∠SRT (i.e. ∠QRP = ∠SRP)! Proves (b)! Q.E.D.', stepIndex: 3),
        ],
      );

      final List<CongStep> steps = const [
        CongStep(
          stepNumber: 1,
          ruleUsed: 'SAS Conditions on Left Pair (△PQT & △PST)',
          title: 'Step 1 (Part a): Compare Left Triangles \$\\triangle PQT\$ & \$\\triangle PST\$!',
          description:
          '• **\$|QT| = |ST|\$** *(given `|`)*, **\$\\hat{PTQ} = \\hat{PTS} = 90^\\circ\$** *(straight line **\$QTS\$**)*, and **\$|PT| = |PT|\$** *(common side)*!',
          mathLinesLaTeX: ['|QT|=|ST|, \\quad \\hat{PTQ}=\\hat{PTS}=90^\\circ, \\quad |PT|=|PT|'],
          isRuleRecall: true,
        ),
        CongStep(
          stepNumber: 2,
          ruleUsed: 'SAS Congruence → Part (a) Proved!',
          title: 'Step 2: Conclude \$\\triangle PQT \\equiv \\triangle PST\$ (SAS) → Therefore \$|PQ| = |PS|\$!',
          description: '• Corresponding sides opposite the \$90^\\circ\$ corners match: **\$|PQ| = |PS|\$** ✓!',
          mathLinesLaTeX: ['\\triangle PQT \\equiv \\triangle PST \\; (\\text{SAS}) \\implies \\mathbf{|PQ| = |PS|}'],
        ),
        CongStep(
          stepNumber: 3,
          ruleUsed: 'SAS Congruence on Right Pair → Part (b) Proved!',
          title: 'Step 3 (Part b): Prove \$\\triangle RQT \\equiv \\triangle RST\$ (SAS) → Therefore \$\\hat{QRP} = \\hat{SRP}\$!',
          description:
          '• In right-side **\$\\triangle RQT\$** and **\$\\triangle RST\$**: **\$|QT| = |ST|\$**, **\$\\hat{RTQ} = \\hat{RTS} = 90^\\circ\$**, and **\$|RT| = |RT|\$** (common) → **\$\\triangle RQT \\equiv \\triangle RST\$ (SAS)**!\n'
              '• Corresponding angles at **\$R\$** match: **\$\\hat{QRT} = \\hat{SRT}\$**, which is **\$\\mathbf{\\hat{QRP} = \\hat{SRP}}\$** ✓ (**Q.E.D.**)!',
          mathLinesLaTeX: ['\\triangle RQT \\equiv \\triangle RST \\; (\\text{SAS}) \\implies \\mathbf{\\hat{QRP} = \\hat{SRP}} \\; (\\text{Q.E.D.})'],
        ),
      ];

      const String hTex = '\\textbf{Kite Rider Proof (Ex. 14.2 \\#9): } |PQ|=|PS| \\; \\& \\; \\hat{QRP}=\\hat{SRP}';
      return CongResult(
        congMode: 4,
        variant: 1,
        verdict: CongVerdict.congruent,
        ruleRecallTitle: 'Double-SAS Symmetry Along Kite Main Axis PR!',
        ruleRecallBody: 'The perpendicular bisector **\$PR\$** makes BOTH left halves (**\$\\triangle PQT \\equiv \\triangle PST\$**) AND right halves (**\$\\triangle RQT \\equiv \\triangle RST\$**) congruent by **SAS**!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Part (a)': '\\triangle PQT \\equiv \\triangle PST \\implies \\mathbf{|PQ|=|PS|}',
          'Part (b)': '\\triangle RQT \\equiv \\triangle RST \\implies \\mathbf{\\hat{QRP}=\\hat{SRP}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; (a)\\; |PQ|=|PS|, \\quad (b)\\; \\hat{QRP}=\\hat{SRP} \\; (\\text{Q.E.D.})']),
        steps: steps,
        canvasData: CongCanvasData(
          totalSteps: steps.length,
          fills: const [
            CongFilledRegion(vertices: [(x: px, y: py), (x: qx, y: qy), (x: tx, y: ty)], stepIndex: 2, role: CongLayerRole.triangleOne, activeOnSteps: [2]),
            CongFilledRegion(vertices: [(x: px, y: py), (x: sx, y: sy), (x: tx, y: ty)], stepIndex: 2, role: CongLayerRole.triangleTwo, activeOnSteps: [2]),
            CongFilledRegion(vertices: [(x: rx, y: ry), (x: qx, y: qy), (x: tx, y: ty)], stepIndex: 3, role: CongLayerRole.highlightMatch, activeOnSteps: [3]),
            CongFilledRegion(vertices: [(x: rx, y: ry), (x: sx, y: sy), (x: tx, y: ty)], stepIndex: 3, role: CongLayerRole.targetResult, activeOnSteps: [3]),
          ],
          points: const [
            CongGeomPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: -14, labelDy: 4),
            CongGeomPoint(x: qx, y: qy, label: 'Q', stepIndex: 1, labelDx: 0, labelDy: -16),
            CongGeomPoint(x: rx, y: ry, label: 'R', stepIndex: 1, labelDx: 14, labelDy: 4),
            CongGeomPoint(x: sx, y: sy, label: 'S', stepIndex: 1, labelDx: 0, labelDy: 16),
            CongGeomPoint(x: tx, y: ty, label: 'T', stepIndex: 1, labelDx: 12, labelDy: -12, isHighlight: true),
          ],
          lines: const [
            CongGeomLine(x1: px, y1: py, x2: qx, y2: qy, stepIndex: 1, role: CongLayerRole.triangleOne, activeOnSteps: [2]),
            CongGeomLine(x1: px, y1: py, x2: sx, y2: sy, stepIndex: 1, role: CongLayerRole.triangleTwo, activeOnSteps: [2]),
            CongGeomLine(x1: rx, y1: ry, x2: qx, y2: qy, stepIndex: 1, role: CongLayerRole.highlightMatch, activeOnSteps: [3]),
            CongGeomLine(x1: rx, y1: ry, x2: sx, y2: sy, stepIndex: 1, role: CongLayerRole.targetResult, activeOnSteps: [3]),
            CongGeomLine(x1: px, y1: py, x2: rx, y2: ry, stepIndex: 1, role: CongLayerRole.auxiliaryLine, isDashed: true),
            CongGeomLine(x1: tx, y1: ty, x2: qx, y2: qy, stepIndex: 1, role: CongLayerRole.auxiliaryLine, equalTickMarks: 1, activeOnSteps: [1, 3]),
            CongGeomLine(x1: tx, y1: ty, x2: sx, y2: sy, stepIndex: 1, role: CongLayerRole.auxiliaryLine, equalTickMarks: 1, activeOnSteps: [1, 3]),
          ],
          rightAngles: const [
            CongGeomRightAngle(vx: tx, vy: ty, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: 0.34, stepIndex: 1, activeOnSteps: [1]),
            CongGeomRightAngle(vx: tx, vy: ty, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.34, stepIndex: 3, activeOnSteps: [3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\triangle PQT \\equiv \\triangle PST \\; (\\text{SAS}) \\quad \\& \\quad \\triangle RQT \\equiv \\triangle RST \\; (\\text{SAS})',
          card1Title: 'Part (a)',
          card1LaTeX: '|PQ| = |PS|',
          card2Title: 'Part (b)',
          card2LaTeX: '\\hat{QRP} = \\hat{SRP}',
          card3Title: 'Test',
          card3LaTeX: '\\mathbf{\\text{SAS}}',
          bottomSummaryLaTeX: '\\therefore \\; (a)\\; |PQ|=|PS|, \\quad (b)\\; \\hat{QRP}=\\hat{SRP} \\; (\\text{Q.E.D.})',
        ),
      );
    }
  }
}