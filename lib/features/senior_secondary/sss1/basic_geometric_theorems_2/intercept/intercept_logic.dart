import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'intercept_models.dart';

class InterceptLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC INTERCEPT THEOREM PRESETS (Zero textbook page numbers)
  // ===========================================================================
  static const List<InterceptPreset> examPresets = [
    // Mode 0: Theorem 11 Formal Proof Studio
    InterceptPreset(
      chipLabel: "Proof: Theorem 11 (Equal Intercept Theorem — AAS)",
      interceptMode: 0,
      variant: 0,
    ),

    // Mode 1: Equal-Intercept Counting & Segment Solver
    InterceptPreset(
      chipLabel: "Equal Intercepts: 3 Ticks = 7.5 cm → 2 Ticks |TS| = 5 cm",
      interceptMode: 1,
      variant: 0,
      p1: "3",
      p2: "7.5",
      p3: "2",
    ),
    InterceptPreset(
      chipLabel: "Triangle Equal Intercepts: 1 Tick |YZ|=10 → |XY|=20, |XZ|=30",
      interceptMode: 1,
      variant: 0,
      p1: "1",
      p2: "10",
      p3: "2",
    ),
    InterceptPreset(
      chipLabel: "Equal Strips: 1 Tick = 6 cm → Full 3 Ticks |AB| = 18 cm",
      interceptMode: 1,
      variant: 0,
      p1: "1",
      p2: "6",
      p3: "3",
    ),
    InterceptPreset(
      chipLabel: "Trapezium Strips: 1 Tick = 3.5 cm → Next Tick t = 3.5 cm",
      interceptMode: 1,
      variant: 0,
      p1: "1",
      p2: "3.5",
      p3: "1",
    ),

    // Mode 2: Triangle Parallel-Line Proportionality Solver
    InterceptPreset(
      chipLabel: "Triangle Side-Splitter: x, 8 cm vs 15, 10 cm → x = 12 cm",
      interceptMode: 2,
      variant: 0,
      p1: "",
      p2: "8",
      p3: "15",
      p4: "10",
    ),
    InterceptPreset(
      chipLabel: "Multi-Parallel ΔFGH: 16, x, 9 vs 12, 4, 12 → |PS| = 5.33 cm",
      interceptMode: 2,
      variant: 1,
      p1: "16",
      p2: "9",
      p3: "12",
      p4: "4",
      p5: "12",
    ),

    // Mode 3: Parallel Base-Ratio & Split-Trapezium Solver
    InterceptPreset(
      chipLabel: "WAEC Base-Ratio Trap!: Sides 5 & 3 → a : b = 5 : 8 (NOT 5:3!)",
      interceptMode: 3,
      variant: 0,
      p1: "5",
      p2: "3",
    ),
    InterceptPreset(
      chipLabel: "Split Right-Trapezium: Top=10, Slant=13, H=8 → v, w, x, y",
      interceptMode: 3,
      variant: 1,
      p1: "10",
      p2: "13",
      p3: "8",
    ),

    // Mode 4: Hourglass (Bowtie) Parallel-Intercept Ratios
    InterceptPreset(
      chipLabel: "Hourglass Bowtie: Arms 10 & 5 → Ratio x : y = 1 : 2",
      interceptMode: 4,
      variant: 0,
      p1: "10",
      p2: "5",
    ),
    InterceptPreset(
      chipLabel: "Extended Δ Hourglass: |RS|=5, |NP|=3 → |RM| : |RP| = 5 : 8",
      interceptMode: 4,
      variant: 1,
      p1: "5",
      p2: "3",
    ),

    // Mode 5: 3-Parallel Ratio Transfer & Trapezium Midsegment Proof
    InterceptPreset(
      chipLabel: "WAEC 3-Parallel Transfer: |RU|:|US| = 3:2 → |PQ|:|TQ| = 5:2",
      interceptMode: 5,
      variant: 0,
      p1: "3",
      p2: "2",
    ),
    InterceptPreset(
      chipLabel: "Formal Proof: Trapezium Midsegment |EG| = ½(|BC| + |AF|)",
      interceptMode: 5,
      variant: 1,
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

  static int _gcd(int a, int b) {
    int x = a.abs();
    int y = b.abs();
    while (y != 0) {
      final int t = x % y;
      x = y;
      y = t;
    }
    return x == 0 ? 1 : x;
  }

  /// Simplifies ratio `a : b` into lowest whole-number terms (handles 1-decimal inputs too).
  static ({int left, int right, int divisor}) _simplifyRatio(double a, double b) {
    final int ia = (a * 100).round();
    final int ib = (b * 100).round();
    final int g = _gcd(ia, ib);
    return (left: ia ~/ g, right: ib ~/ g, divisor: g);
  }

  /// Formats `sqrt(val)` as an exact integer or simplified surd.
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
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|=|≠|≡|∼|Δ|²|√)');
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
          case '≡':
            out.write(' \\equiv ');
            break;
          case '∼':
            out.write(' \\sim ');
            break;
          case 'Δ':
            out.write('\\triangle ');
            break;
          case '²':
            out.write('^{2}');
            break;
          case '√':
            out.write('\\sqrt{}');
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
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(',', '').trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a positive number for $name.');
    }
    final double? v = double.tryParse(s);
    if (v == null || v <= 0) {
      throw FormatException('$name must be a positive number greater than 0.');
    }
    return v;
  }

  static int _parsePosInt(String raw, String name) {
    final double v = _parsePos(raw, name);
    final int iv = v.round();
    if ((v - iv).abs() > 1e-6 || iv < 1 || iv > 12) {
      throw FormatException('$name must be a whole integer between 1 and 12.');
    }
    return iv;
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<InterceptStep> steps,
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
  static InterceptResult solve({
    required int interceptMode,
    int variant = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    String p5Raw = '',
  }) {
    try {
      switch (interceptMode) {
        case 0:
          return _solveTheorem11FormalProof();
        case 1:
          return _solveEqualInterceptCounting(
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 2:
          return _solveTriangleProportionality(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
            p5Raw: p5Raw,
          );
        case 3:
          return _solveParallelBaseAndTrapezium(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 4:
          return _solveHourglassRatios(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 5:
          return _solveTransferAndMidsegment(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        default:
          return InterceptResult.error(
            interceptMode: interceptMode,
            variant: variant,
            message: 'Unknown Intercept Theorem mode.',
          );
      }
    } catch (e) {
      return InterceptResult.error(
        interceptMode: interceptMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your intercept inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: THEOREM 11 FORMAL PROOF STUDIO (EQUAL INTERCEPT THEOREM — Fig. 14.46)
  // Explicitly names the exact parallel lines & transversals for b1=b2 & h1=h2!
  // ===========================================================================
  static InterceptResult _solveTheorem11FormalProof() {
    // 3 equally spaced horizontal parallel lines: yTop = 2.6, yMid = 1.3, yBot = 0.0
    const double yTop = 2.6, yMid = 1.3, yBot = 0.0;
    // Transversal UK slanting upward-right: slope dx/dy = +0.35
    const double fx = -2.2, fy = yBot;
    const double ex = -1.75, ey = yMid;
    const double dx = -1.3, dy = yTop;
    // Transversal MN slanting downward-right: slope dx/dy = -0.45
    const double gx = 1.4, gy = yTop;
    const double hx = 2.0, hy = yMid;
    const double ix = 2.6, iy = yBot;
    // Auxiliary lines GS ∥ UK (from G down to yMid) and HT ∥ UK (from H down to yBot)!
    // UK vector going down one strip: (-0.45, -1.3)
    const double sx = gx - 0.45, sy = yMid;
    const double tx = hx - 0.45, ty = yBot;

    final double angGS = math.atan2(sy - gy, sx - gx);
    final double angGH = math.atan2(hy - gy, hx - gx);

    const proof = InterceptFormalProof(
      theoremTitle: 'Theorem 11: Equal Intercept Theorem',
      statementWords:
      'If three or more parallel lines cut off equal intercepts on one transversal, then they cut off equal intercepts on any other transversal.',
      givenLaTeX:
      '\\text{Three parallel lines } \\overline{DG} \\parallel \\overline{EH} \\parallel \\overline{FI} \\text{ cutting equal intercepts } |DE| = |EF| \\text{ on transversal } UK',
      toProveLaTeX: '|GH| = |HI| \\quad (\\text{on transversal } MN)',
      constructionText:
      'Draw GS parallel to UK (meeting EH at S) and draw HT parallel to UK (meeting FI at T).',
      proofRows: [
        InterceptProofRow(statementLaTeX: '|GS| = |DE|', reasonText: 'Opposite sides of parallelogram DGSE (DG ∥ ES and GS ∥ DE)', stepIndex: 3),
        InterceptProofRow(statementLaTeX: '|HT| = |EF|', reasonText: 'Opposite sides of parallelogram EHTF (EH ∥ FT and HT ∥ EF)', stepIndex: 3),
        InterceptProofRow(statementLaTeX: '\\therefore \\; |GS| = |HT|', reasonText: 'Given |DE| = |EF|, so both equal segments match (Side S)!', stepIndex: 3),
        InterceptProofRow(statementLaTeX: 'b_1 = b_2 \\; (\\hat{SGH} = \\hat{THI})', reasonText: 'Corresponding angles: GS ∥ HT cut by transversal MN (F-Shape!)', stepIndex: 4),
        InterceptProofRow(statementLaTeX: 'h_1 = h_2 \\; (\\hat{GSH} = \\hat{HTI})', reasonText: 'Corresponding angles: EH ∥ FI cut by parallel shifts GS ∥ HT (and ∠SHG = ∠TIH on EH ∥ FI, transversal MN!)', stepIndex: 4),
        InterceptProofRow(statementLaTeX: '\\therefore \\; \\triangle GSH \\equiv \\triangle HTI \\; (\\text{AAS})', reasonText: 'Two equal angle pairs and corresponding equal side |GS| = |HT|!', stepIndex: 5),
        InterceptProofRow(statementLaTeX: '\\therefore \\; |GH| = |HI|', reasonText: 'Corresponding sides of congruent △GSH and △HTI! Q.E.D.', stepIndex: 5),
      ],
    );

    final List<InterceptStep> steps = const [
      InterceptStep(
        stepNumber: 1,
        ruleUsed: 'Definition of Intercept & Transversal',
        title: 'Step 1: Identify the 3 Parallel Lines, Both Transversals, & Equal Intercepts (\$|DE| = |EF|\$)!',
        description:
        '• A **transversal** is any straight line crossing two or more lines, and an **intercept** is the portion cut off between two parallels.\n'
            '• **Given:** **\$\\overline{DG} \\parallel \\overline{EH} \\parallel \\overline{FI}\$** (`>`) with **\$|DE| = |EF|\$** (`|`). **To Prove:** **\$|GH| = |HI|\$**!',
        mathLinesLaTeX: ['\\overline{DG} \\parallel \\overline{EH} \\parallel \\overline{FI}, \\qquad |DE| = |EF| \\implies \\text{Prove } |GH| = |HI|'],
        isRuleRecall: true,
      ),
      InterceptStep(
        stepNumber: 2,
        ruleUsed: 'Auxiliary Parallel Construction',
        title: 'Step 2: Draw Auxiliary Segments \$\\overline{GS} \\parallel \\overline{UK}\$ and \$\\overline{HT} \\parallel \\overline{UK}\$!',
        description:
        '• **Why draw these two dashed parallels?** They copy the exact equal lengths **\$|DE|\$** and **\$|EF|\$** horizontally across into two side-by-side triangles **\$\\triangle GSH\$** and **\$\\triangle HTI\$** right next to **\$GH\$** and **\$HI\$**!',
        mathLinesLaTeX: ['\\text{Construction: } \\overline{GS} \\parallel \\overline{UK} \\text{ and } \\overline{HT} \\parallel \\overline{UK}'],
      ),
      InterceptStep(
        stepNumber: 3,
        ruleUsed: 'Two Parallelograms Transfer Equal Lengths (Theorem 7!)',
        title: 'Step 3: Use Parallelograms \$DGSE\$ & \$EHTF\$ to Prove \$|GS| = |HT|\$!',
        description:
        '• **\$DGSE\$** is a parallelogram (**\$\\overline{DG} \\parallel \\overline{ES}\$** and **\$\\overline{GS} \\parallel \\overline{DE}\$**), so **\$|GS| = |DE|\$**.\n'
            '• **\$EHTF\$** is a parallelogram (**\$\\overline{EH} \\parallel \\overline{FT}\$** and **\$\\overline{HT} \\parallel \\overline{EF}\$**), so **\$|HT| = |EF|\$**.\n'
            '• Because **\$|DE| = |EF|\$** *(given)*, we get **\$|GS| = |HT|\$**!',
        mathLinesLaTeX: ['|GS| = |DE| = |EF| = |HT| \\implies \\mathbf{|GS| = |HT|}'],
      ),
      InterceptStep(
        stepNumber: 4,
        ruleUsed: 'EXPLICIT Parallel Lines & Transversals for b₁ = b₂ & h₁ = h₂!',
        title: 'Step 4: Match Two Pairs of Corresponding Angles Between \$\\triangle GSH\$ and \$\\triangle HTI\$!',
        description:
        '• **First F-Shape (\$b_1 = b_2\$):** Because **\$\\overline{GS} \\parallel \\overline{HT}\$** *(both drawn parallel to \$UK\$!)* cut by transversal **\$MN\$**, corresponding angles give **\$b_1 = b_2\$** (**\$\\hat{SGH} = \\hat{THI}\$**).\n'
            '• **Second F-Shape (\$h_1 = h_2\$):** Because **\$\\overline{EH} \\parallel \\overline{FI}\$** cut by transversal **\$MN\$**, corresponding angles give **\$\\hat{SHG} = \\hat{TIH}\$** (and **\$\\hat{GSH} = \\hat{HTI}\$**)!',
        mathLinesLaTeX: [
          'b_1 = b_2 \\; (\\overline{GS} \\parallel \\overline{HT}, \\text{ trans. } MN)',
          'h_1 = h_2 \\; (\\overline{EH} \\parallel \\overline{FI}, \\text{ trans. } MN)',
        ],
      ),
      InterceptStep(
        stepNumber: 5,
        ruleUsed: 'AAS Congruence → Equal Intercepts Proved! (Q.E.D.)',
        title: 'Step 5: Conclude \$\\triangle GSH \\equiv \\triangle HTI\$ (AAS) → Therefore \$|GH| = |HI|\$!',
        description:
        '• With **\$|GS| = |HT|\$**, **\$b_1 = b_2\$**, and **\$h_1 = h_2\$**, **\$\\triangle GSH \\equiv \\triangle HTI\$** (**AAS Congruence**).\n'
            '• Corresponding sides of congruent triangles are equal — therefore **\$|GH| = |HI|\$** ✓ (**Q.E.D.**)!',
        mathLinesLaTeX: [
          '\\triangle GSH \\equiv \\triangle HTI \\quad (\\text{AAS})',
          '\\therefore \\; \\mathbf{|GH| = |HI|} \\quad (\\text{Q.E.D.})',
        ],
      ),
    ];

    const String hTex = '\\textbf{Theorem 11 Formal Proof: } |DE| = |EF| \\implies |GH| = |HI|';
    return InterceptResult(
      interceptMode: 0,
      variant: 0,
      ruleRecallTitle: 'Theorem 11 — Equal Intercepts on One Transversal Force Equal Intercepts on EVERY Transversal!',
      ruleRecallBody: 'Auxiliary parallels **\$\\overline{GS}\$** and **\$\\overline{HT}\$** create two parallelograms + two congruent **AAS** triangles proving **\$|GH| = |HI|\$**!',
      formalProof: proof,
      finalAnswersLaTeX: const {
        'Parallelograms': 'DGSE \\& EHTF \\implies |GS| = |HT|',
        'Congruence': '\\triangle GSH \\equiv \\triangle HTI \\; (\\text{AAS})',
        'Proved Result': '\\mathbf{|GH| = |HI|} \\; (\\text{Q.E.D.})',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{|GH| = |HI|} \\; (\\text{Q.E.D.})']),
      steps: steps,
      canvasData: InterceptCanvasData(
        totalSteps: steps.length,
        fills: const [
          InterceptFilledRegion(vertices: [(x: gx, y: gy), (x: sx, y: sy), (x: hx, y: hy)], stepIndex: 5, role: InterceptLayerRole.highlightMatch, activeOnSteps: [5]),
          InterceptFilledRegion(vertices: [(x: hx, y: hy), (x: tx, y: ty), (x: ix, y: iy)], stepIndex: 5, role: InterceptLayerRole.targetResult, activeOnSteps: [5]),
        ],
        points: const [
          InterceptPoint(x: dx, y: dy, label: 'D', stepIndex: 1, labelDx: -14, labelDy: -12),
          InterceptPoint(x: ex, y: ey, label: 'E', stepIndex: 1, labelDx: -14, labelDy: -10),
          InterceptPoint(x: fx, y: fy, label: 'F', stepIndex: 1, labelDx: -14, labelDy: 14),
          InterceptPoint(x: gx, y: gy, label: 'G', stepIndex: 1, labelDx: 12, labelDy: -12),
          InterceptPoint(x: hx, y: hy, label: 'H', stepIndex: 1, labelDx: 14, labelDy: -8, isHighlight: true),
          InterceptPoint(x: ix, y: iy, label: 'I', stepIndex: 1, labelDx: 14, labelDy: 14),
          InterceptPoint(x: sx, y: sy, label: 'S', stepIndex: 2, labelDx: -12, labelDy: 14, isHighlight: true),
          InterceptPoint(x: tx, y: ty, label: 'T', stepIndex: 2, labelDx: -12, labelDy: 14, isHighlight: true),
        ],
        lines: const [
          // 3 parallel horizontal rails
          InterceptLine(x1: -3.2, y1: yTop, x2: 3.6, y2: yTop, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1),
          InterceptLine(x1: -3.2, y1: yMid, x2: 3.6, y2: yMid, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1, activeOnSteps: [4]),
          InterceptLine(x1: -3.2, y1: yBot, x2: 3.6, y2: yBot, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1, activeOnSteps: [4]),
          // Transversal UK with equal ticks on DE and EF
          InterceptLine(x1: -2.45, y1: -0.7, x2: fx, y2: fy, stepIndex: 1, role: InterceptLayerRole.transversal),
          InterceptLine(x1: fx, y1: fy, x2: ex, y2: ey, stepIndex: 1, role: InterceptLayerRole.transversal, equalTickMarks: 1, activeOnSteps: [1, 3]),
          InterceptLine(x1: ex, y1: ey, x2: dx, y2: dy, stepIndex: 1, role: InterceptLayerRole.transversal, equalTickMarks: 1, activeOnSteps: [1, 3]),
          InterceptLine(x1: dx, y1: dy, x2: -1.05, y2: 3.3, stepIndex: 1, role: InterceptLayerRole.transversal, midLabel: 'UK'),
          // Transversal MN
          InterceptLine(x1: 1.05, y1: 3.3, x2: gx, y2: gy, stepIndex: 1, role: InterceptLayerRole.transversal, midLabel: 'MN'),
          InterceptLine(x1: gx, y1: gy, x2: hx, y2: hy, stepIndex: 1, role: InterceptLayerRole.targetResult, equalTickMarks: 2, activeOnSteps: [4, 5]),
          InterceptLine(x1: hx, y1: hy, x2: ix, y2: iy, stepIndex: 1, role: InterceptLayerRole.targetResult, equalTickMarks: 2, activeOnSteps: [4, 5]),
          InterceptLine(x1: ix, y1: iy, x2: 2.95, y2: -0.7, stepIndex: 1, role: InterceptLayerRole.transversal),
          // Auxiliary parallels GS ∥ UK and HT ∥ UK
          InterceptLine(x1: gx, y1: gy, x2: sx, y2: sy, stepIndex: 2, role: InterceptLayerRole.auxiliaryLine, isDashed: true, equalTickMarks: 1, parallelChevrons: 2, activeOnSteps: [2, 3, 4]),
          InterceptLine(x1: hx, y1: hy, x2: tx, y2: ty, stepIndex: 2, role: InterceptLayerRole.auxiliaryLine, isDashed: true, equalTickMarks: 1, parallelChevrons: 2, activeOnSteps: [2, 3, 4]),
        ],
        arcs: [
          InterceptArc(cx: gx, cy: gy, radius: 0.52, startAngleRad: angGS, sweepAngleRad: angGH - angGS, stepIndex: 4, role: InterceptLayerRole.highlightMatch, label: 'b₁', activeOnSteps: const [4]),
          InterceptArc(cx: hx, cy: hy, radius: 0.52, startAngleRad: angGS, sweepAngleRad: angGH - angGS, stepIndex: 4, role: InterceptLayerRole.highlightMatch, label: 'b₂', activeOnSteps: const [4]),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\triangle GSH \\equiv \\triangle HTI \\; (\\text{AAS}) \\implies |GH| = |HI|',
        card1Title: 'Parallelograms',
        card1LaTeX: '|GS| = |HT|',
        card2Title: 'Congruence',
        card2LaTeX: '\\mathbf{\\text{AAS}}',
        card3Title: 'Proved',
        card3LaTeX: '\\mathbf{|GH| = |HI|}',
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{|GH| = |HI|} \\quad (\\text{Equal Intercept Theorem — Q.E.D.})',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: EQUAL-INTERCEPT COUNTING & SEGMENT SOLVER (Ex. 9, Ex. 14.3 #1a, #1b, #2, #8, #9)
  // Explicitly clarifies the Example 9 notation fix (unit belongs to Transversal 2)!
  // ===========================================================================
  static InterceptResult _solveEqualInterceptCounting({
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final int k1 = _parsePosInt(p1Raw, 'Known Ticks Count k₁');
    final double len1 = _parsePos(p2Raw, 'Known Segment Length L₁');
    final int k2 = _parsePosInt(p3Raw, 'Target Ticks Count k₂');

    final double unitOnT2 = len1 / k1;
    final double targetLen = k2 * unitOnT2;
    final double combinedLen = len1 + targetLen;
    final int totalTicks = k1 + k2;
    final ratio = _simplifyRatio(k2.toDouble(), k1.toDouble());

    final List<InterceptStep> steps = [
      InterceptStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 11 (Equal Intercepts Transfer Across Parallels!)',
        title: 'Step 1: Count Equal Intercepts — $k1 Equal Strip${k1 == 1 ? "" : "s"} Span \$${fmt(len1)}\\text{ cm}\$ on Transversal 2!',
        description:
        '• Because the slanted transversal carries equal tick marks (**`|`**), **Theorem 11** guarantees the parallel lines ALSO cut **equal intercept units** along the second transversal (the base)!\n'
            '• **Important Clarity Note:** Each equal unit on the *second* transversal has its own uniform size **\$u\$** (which may differ from the tick length on the slanted transversal!).',
        mathLinesLaTeX: ['$k1 \\text{ equal units on Transversal 2} = ${fmt(len1)}\\text{ cm}'],
        isRuleRecall: true,
      ),
      InterceptStep(
        stepNumber: 2,
        ruleUsed: 'Find 1 Equal Intercept Unit (u = L₁ ÷ k₁)',
        title: 'Step 2: Divide \$${fmt(len1)}\\text{ cm}\$ by $k1 to Find 1 Equal Intercept Unit (\$u = ${fmt(unitOnT2)}\\text{ cm}\$)!',
        description:
        '• **\$\\text{1 unit } u = \\frac{${fmt(len1)}}{${k1}} = \\mathbf{${fmt(unitOnT2)}\\text{ cm}}\$** on the target transversal!',
        mathLinesLaTeX: ['u = \\frac{${fmt(len1)}\\text{ cm}}{$k1} = \\mathbf{${fmt(unitOnT2)}\\text{ cm}}'],
      ),
      InterceptStep(
        stepNumber: 3,
        ruleUsed: 'Multiply by Target Ticks Count k₂ = $k2',
        title: 'Step 3: Multiply 1 Unit (\$${fmt(unitOnT2)}\\text{ cm}\$) by $k2 Ticks → Target Segment = \$${fmt(targetLen)}\\text{ cm}\$!',
        description:
        '• Target segment spans **$k2 equal intercept unit${k2 == 1 ? "" : "s"}**: **\$${k2} \\times ${fmt(unitOnT2)} = \\mathbf{${fmt(targetLen)}\\text{ cm}}\$**!\n'
            '• **Combined Total ($totalTicks ticks):** **\$${fmt(len1)} + ${fmt(targetLen)} = ${fmt(combinedLen)}\\text{ cm}\$**.\n'
            '• **Exact Ratio (Target : Known):** **\$${ratio.left} : ${ratio.right}\$**!',
        mathLinesLaTeX: [
          '\\text{Target Segment ($k2 ticks)} = $k2 \\times ${fmt(unitOnT2)}\\text{ cm} = \\mathbf{${fmt(targetLen)}\\text{ cm}}',
          '\\text{Combined Total ($totalTicks ticks)} = \\mathbf{${fmt(combinedLen)}\\text{ cm}}, \\qquad \\text{Ratio} = \\mathbf{${ratio.left} : ${ratio.right}}',
        ],
      ),
    ];

    // Draw clean Example 9 triangle-fan diagram with (k1 + k2) equal ticks along slanted arm!
    final int drawTot = totalTicks.clamp(2, 8);
    final int drawK1 = (drawTot * k1 / totalTicks).round().clamp(1, drawTot - 1);
    const double baseW = 5.0;
    const double apexX = 1.6, apexY = 3.0;
    final List<InterceptPoint> pts = [
      const InterceptPoint(x: 0, y: 0, label: 'S', stepIndex: 1, labelDx: -14, labelDy: 14),
      const InterceptPoint(x: baseW, y: 0, label: 'L', stepIndex: 1, labelDx: 14, labelDy: 14),
      const InterceptPoint(x: apexX, y: apexY, label: 'Q', stepIndex: 1, labelDx: -10, labelDy: -14),
    ];
    final List<InterceptLine> lines = [];

    // Split right slant Q-L into drawTot equal tick segments!
    for (int i = 0; i < drawTot; i++) {
      final double t0 = i / drawTot;
      final double t1 = (i + 1) / drawTot;
      final double x0 = baseW + t0 * (apexX - baseW);
      final double y0 = t0 * apexY;
      final double x1 = baseW + t1 * (apexX - baseW);
      final double y1 = t1 * apexY;
      lines.add(InterceptLine(
        x1: x0,
        y1: y0,
        x2: x1,
        y2: y1,
        stepIndex: 1,
        role: InterceptLayerRole.transversal,
        equalTickMarks: 1,
      ));
      // Draw parallel rays from division point down to horizontal base S-L (parallel to QS)!
      if (i > 0) {
        final double bx = baseW * (1.0 - t0);
        final bool isMainCut = i == drawK1;
        lines.add(InterceptLine(
          x1: x0,
          y1: y0,
          x2: bx,
          y2: 0,
          stepIndex: 1,
          role: isMainCut
              ? InterceptLayerRole.parallelRail
              : InterceptLayerRole.guideline,
          isDashed: !isMainCut,
          parallelChevrons: isMainCut ? 1 : 0,
          activeOnSteps: isMainCut ? const [1, 2, 3] : const [],
        ));
        if (isMainCut) {
          pts.add(InterceptPoint(x: x0, y: y0, label: 'O', stepIndex: 1, labelDx: 14, labelDy: -8, isHighlight: true));
          pts.add(InterceptPoint(x: bx, y: 0, label: 'T', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true));
        }
      }
    }

    final double cutBx = baseW * (1.0 - drawK1 / drawTot);
    lines.add(const InterceptLine(x1: apexX, y1: apexY, x2: 0, y2: 0, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1));
    lines.add(InterceptLine(x1: cutBx, y1: 0, x2: baseW, y2: 0, stepIndex: 1, role: InterceptLayerRole.highlightMatch, midLabel: '${fmt(len1)} cm ($k1 ticks)', labelOffsetY: 18, activeOnSteps: const [1, 2]));
    lines.add(InterceptLine(x1: 0, y1: 0, x2: cutBx, y2: 0, stepIndex: 1, role: InterceptLayerRole.targetResult, midLabel: '${fmt(targetLen)} cm ($k2 ticks)', labelOffsetY: 18, activeOnSteps: const [3]));

    final String hTex = '\\textbf{Equal Intercepts: } $k1\\text{ ticks}=${fmt(len1)}\\text{ cm} \\implies $k2\\text{ ticks}=${fmt(targetLen)}\\text{ cm}';
    return InterceptResult(
      interceptMode: 1,
      variant: 0,
      ruleRecallTitle: 'Equal-Intercept Unit Method (Find 1 Unit on Target Transversal First!)',
      ruleRecallBody: 'Divide known length **\$${fmt(len1)}\$** by **$k1** to find 1 equal unit (**\$${fmt(unitOnT2)}\\text{ cm}\$**) on the target transversal, then multiply by **$k2**!',
      finalAnswersLaTeX: {
        '1 Intercept Unit (u)': '\\mathbf{${fmt(unitOnT2)}\\text{ cm}}',
        'Target ($k2 ticks)': '\\mathbf{${fmt(targetLen)}\\text{ cm}}',
        'Combined ($totalTicks ticks)': '${fmt(combinedLen)}\\text{ cm}',
        'Ratio (Target : Known)': '\\mathbf{${ratio.left} : ${ratio.right}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; u = ${fmt(unitOnT2)}\\text{ cm}, \\quad \\mathbf{\\text{Target} = ${fmt(targetLen)}\\text{ cm}}',
      ]),
      steps: steps,
      canvasData: InterceptCanvasData(
        totalSteps: steps.length,
        points: pts,
        lines: lines,
        headerLaTeX: hTex,
        subHeaderLaTeX: 'u = ${fmt(len1)} \\div $k1 = ${fmt(unitOnT2)}\\text{ cm} \\implies $k2 u = ${fmt(targetLen)}\\text{ cm}',
        card1Title: '1 Unit (u)',
        card1LaTeX: '${fmt(unitOnT2)}\\text{ cm}',
        card2Title: 'Target ($k2 u)',
        card2LaTeX: '\\mathbf{${fmt(targetLen)}\\text{ cm}}',
        card3Title: 'Total ($totalTicks u)',
        card3LaTeX: '${fmt(combinedLen)}\\text{ cm}',
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Target Length} = ${fmt(targetLen)}\\text{ cm}} \\quad (\\text{Total} = ${fmt(combinedLen)}\\text{ cm})',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: TRIANGLE PARALLEL-LINE PROPORTIONALITY SOLVER (Ex. 10 & Ex. 14.3 #7)
  // ===========================================================================
  static InterceptResult _solveTriangleProportionality({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
    required String p5Raw,
  }) {
    final List<InterceptStep> steps = [];

    if (variant == 0) {
      // Example 10 (Fig. 14.48): 4-Segment Side Splitter (leave ANY 1 of a, b, c, d empty!)
      final bool ha = p1Raw.trim().isNotEmpty;
      final bool hb = p2Raw.trim().isNotEmpty;
      final bool hc = p3Raw.trim().isNotEmpty;
      final bool hd = p4Raw.trim().isNotEmpty;
      if ((ha ? 1 : 0) + (hb ? 1 : 0) + (hc ? 1 : 0) + (hd ? 1 : 0) != 3) {
        throw const FormatException(
          'Enter ANY 3 of the 4 side segments (Top-Left, Bottom-Left, Top-Right, Bottom-Right) and leave the 1 unknown box completely blank!',
        );
      }

      late double a, b, c, d;
      late double solvedX;
      late String targetSlotName;
      late String fullEqTex;
      late String reducedFracTex;

      if (!ha) {
        b = _parsePos(p2Raw, 'Bottom-Left b');
        c = _parsePos(p3Raw, 'Top-Right c');
        d = _parsePos(p4Raw, 'Bottom-Right d');
        a = (b * c) / d;
        solvedX = a;
        targetSlotName = 'Top-Left x';
        final simp = _simplifyRatio(c, c + d);
        reducedFracTex = '\\frac{${simp.left}}{${simp.right}}';
        fullEqTex = '\\frac{x}{x + ${fmt(b)}} = \\frac{${fmt(c)}}{${fmt(c + d)}} = $reducedFracTex';

        steps.add(InterceptStep(
          stepNumber: 1,
          ruleUsed: 'Method 1 (Textbook Full-Side Proportion: Top : Whole)',
          title: 'Step 1: Set Up the Full-Side Proportion \$x : (x + ${fmt(b)}) = ${fmt(c)} : (${fmt(c)} + ${fmt(d)})\$!',
          description:
          '• Because the middle line is **parallel (`>`)** to the base, it cuts both sides proportionally!\n'
              '• Whole left side = **\$x + ${fmt(b)}\$**, whole right side = **\$${fmt(c)} + ${fmt(d)} = ${fmt(c + d)}\$**, reducing cleanly to **\$$reducedFracTex\$**!',
          mathLinesLaTeX: [fullEqTex],
          isRuleRecall: true,
        ));
        steps.add(InterceptStep(
          stepNumber: 2,
          ruleUsed: 'Cross-Multiply & Expand Brackets (Zero Skipped Steps!)',
          title: 'Step 2: Cross-Multiply → \$${simp.right}x = ${simp.left}(x + ${fmt(b)})\$ & Expand!',
          description:
          '• Multiply **\$${simp.left}\$** into BOTH terms inside the bracket (**\$${simp.left} \\times x\$** and **\$${simp.left} \\times ${fmt(b)} = ${fmt(simp.left * b)}\$**)!',
          mathLinesLaTeX: [
            '${simp.right}x = ${simp.left}(x + ${fmt(b)})',
            '${simp.right}x = ${simp.left}x + ${fmt(simp.left * b)}',
          ],
        ));
        steps.add(InterceptStep(
          stepNumber: 3,
          ruleUsed: 'Collect Like Terms & Divide',
          title: 'Step 3: Subtract \$${simp.left}x\$ From Both Sides & Divide by \$${simp.right - simp.left}\$ → \$x = ${fmt(a)}\\text{ cm}\$!',
          description:
          '• **\$${simp.right}x - ${simp.left}x = ${fmt(simp.left * b)} \\implies ${simp.right - simp.left}x = ${fmt(simp.left * b)} \\implies x = \\mathbf{${fmt(a)}\\text{ cm}}\$**!\n'
              '• **Fast Cross-Check (Direct Side-Splitter):** **\$\\frac{x}{${fmt(b)}} = \\frac{${fmt(c)}}{${fmt(d)}} \\implies x = \\frac{${fmt(b)} \\times ${fmt(c)}}{${fmt(d)}} = \\mathbf{${fmt(a)}\\text{ cm}}\$** ✓!',
          mathLinesLaTeX: [
            '${simp.right - simp.left}x = ${fmt(simp.left * b)} \\implies x = \\mathbf{${fmt(a)}\\text{ cm}}',
            '\\text{Direct Cross-Check: } \\frac{x}{${fmt(b)}} = \\frac{${fmt(c)}}{${fmt(d)}} \\implies x = \\mathbf{${fmt(a)}\\text{ cm}} \\; \\checkmark',
          ],
        ));
      } else if (!hb) {
        a = _parsePos(p1Raw, 'Top-Left a');
        c = _parsePos(p3Raw, 'Top-Right c');
        d = _parsePos(p4Raw, 'Bottom-Right d');
        b = (a * d) / c;
        solvedX = b;
        targetSlotName = 'Bottom-Left x';
        steps.add(InterceptStep(
          stepNumber: 1,
          ruleUsed: 'Side-Splitter Proportionality Theorem',
          title: 'Step 1: Set Up the Proportionality Equation \$\\frac{${fmt(a)}}{x} = \\frac{${fmt(c)}}{${fmt(d)}}\$!',
          description: '• A line parallel to the base divides the two sides into proportional parts: **\$\\frac{\\text{Top-Left}}{\\text{Bottom-Left}} = \\frac{\\text{Top-Right}}{\\text{Bottom-Right}}\$**.',
          mathLinesLaTeX: ['\\frac{${fmt(a)}}{x} = \\frac{${fmt(c)}}{${fmt(d)}}'],
          isRuleRecall: true,
        ));
        steps.add(InterceptStep(
          stepNumber: 2,
          ruleUsed: 'Cross-Multiply & Divide',
          title: 'Step 2: Cross-Multiply (\$${fmt(c)}x = ${fmt(a * d)}\$) & Divide by \$${fmt(c)}\$ → \$x = ${fmt(b)}\\text{ cm}\$!',
          description: '• **\$x = \\frac{${fmt(a)} \\times ${fmt(d)}}{${fmt(c)}} = \\mathbf{${fmt(b)}\\text{ cm}}\$** ✓!',
          mathLinesLaTeX: ['${fmt(c)}x = ${fmt(a * d)} \\implies x = \\mathbf{${fmt(b)}\\text{ cm}}'],
        ));
      } else if (!hc) {
        a = _parsePos(p1Raw, 'Top-Left a');
        b = _parsePos(p2Raw, 'Bottom-Left b');
        d = _parsePos(p4Raw, 'Bottom-Right d');
        c = (a * d) / b;
        solvedX = c;
        targetSlotName = 'Top-Right x';
        steps.add(InterceptStep(
          stepNumber: 1,
          ruleUsed: 'Side-Splitter Proportionality Theorem',
          title: 'Step 1: Set Up the Proportionality Equation \$\\frac{${fmt(a)}}{${fmt(b)}} = \\frac{x}{${fmt(d)}}\$!',
          description: '• Equate left-side ratio to right-side ratio:',
          mathLinesLaTeX: ['\\frac{${fmt(a)}}{${fmt(b)}} = \\frac{x}{${fmt(d)}}'],
          isRuleRecall: true,
        ));
        steps.add(InterceptStep(
          stepNumber: 2,
          ruleUsed: 'Cross-Multiply & Divide',
          title: 'Step 2: Solve \$${fmt(b)}x = ${fmt(a * d)}\$ → \$x = ${fmt(c)}\\text{ cm}\$!',
          description: '• **\$x = \\frac{${fmt(a)} \\times ${fmt(d)}}{${fmt(b)}} = \\mathbf{${fmt(c)}\\text{ cm}}\$** ✓!',
          mathLinesLaTeX: ['${fmt(b)}x = ${fmt(a * d)} \\implies x = \\mathbf{${fmt(c)}\\text{ cm}}'],
        ));
      } else {
        a = _parsePos(p1Raw, 'Top-Left a');
        b = _parsePos(p2Raw, 'Bottom-Left b');
        c = _parsePos(p3Raw, 'Top-Right c');
        d = (b * c) / a;
        solvedX = d;
        targetSlotName = 'Bottom-Right x';
        steps.add(InterceptStep(
          stepNumber: 1,
          ruleUsed: 'Side-Splitter Proportionality Theorem',
          title: 'Step 1: Set Up the Proportionality Equation \$\\frac{${fmt(a)}}{${fmt(b)}} = \\frac{${fmt(c)}}{x}\$!',
          description: '• Equate left-side ratio to right-side ratio:',
          mathLinesLaTeX: ['\\frac{${fmt(a)}}{${fmt(b)}} = \\frac{${fmt(c)}}{x}'],
          isRuleRecall: true,
        ));
        steps.add(InterceptStep(
          stepNumber: 2,
          ruleUsed: 'Cross-Multiply & Divide',
          title: 'Step 2: Solve \$${fmt(a)}x = ${fmt(b * c)}\$ → \$x = ${fmt(d)}\\text{ cm}\$!',
          description: '• **\$x = \\frac{${fmt(b)} \\times ${fmt(c)}}{${fmt(a)}} = \\mathbf{${fmt(d)}\\text{ cm}}\$** ✓!',
          mathLinesLaTeX: ['${fmt(a)}x = ${fmt(b * c)} \\implies x = \\mathbf{${fmt(d)}\\text{ cm}}'],
        ));
      }

      // Draw exact proportional triangle (Fig. 14.48)!
      const double ax = 0.0, ay = 3.2;
      const double bx = -2.3, by = 0.0;
      const double cx = 2.3, cy = 0.0;
      final double frac = (a / (a + b)).clamp(0.22, 0.78);
      final double px = ax + frac * (bx - ax), py = ay + frac * (by - ay);
      final double qx = ax + frac * (cx - ax), qy = ay + frac * (cy - ay);

      final String hTex = '\\textbf{Triangle Side-Splitter: } \\frac{${fmt(a)}}{${fmt(b)}} = \\frac{${fmt(c)}}{${fmt(d)}} \\implies x = ${fmt(solvedX)}\\text{ cm}';
      return InterceptResult(
        interceptMode: 2,
        variant: 0,
        ruleRecallTitle: 'Triangle Proportionality Theorem (Both Full-Side & Direct Split Work!)',
        ruleRecallBody: 'A line parallel to one side of a triangle divides the other two sides in the **exact same ratio**: **\$\\frac{a}{b} = \\frac{c}{d}\$** AND **\$\\frac{a}{a+b} = \\frac{c}{c+d}\$**!',
        finalAnswersLaTeX: {
          targetSlotName: '\\mathbf{${fmt(solvedX)}\\text{ cm}}',
          'Left Side Total': '${fmt(a + b)}\\text{ cm}',
          'Right Side Total': '${fmt(c + d)}\\text{ cm}',
          'Ratio Check': '\\frac{${fmt(a)}}{${fmt(b)}} = \\frac{${fmt(c)}}{${fmt(d)}} \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x = ${fmt(solvedX)}\\text{ cm}}']),
        steps: steps,
        canvasData: InterceptCanvasData(
          totalSteps: steps.length,
          points: [
            const InterceptPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
            const InterceptPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
            const InterceptPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            InterceptPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: -16, labelDy: 0, isHighlight: true),
            InterceptPoint(x: qx, y: qy, label: 'Q', stepIndex: 1, labelDx: 16, labelDy: 0, isHighlight: true),
          ],
          lines: [
            InterceptLine(x1: ax, y1: ay, x2: px, y2: py, stepIndex: 1, role: !ha ? InterceptLayerRole.targetResult : InterceptLayerRole.transversal, midLabel: !ha ? 'x=${fmt(a)}' : '${fmt(a)}', labelOffsetX: -22, activeOnSteps: !ha ? const [2, 3] : const []),
            InterceptLine(x1: px, y1: py, x2: bx, y2: by, stepIndex: 1, role: !hb ? InterceptLayerRole.targetResult : InterceptLayerRole.transversal, midLabel: !hb ? 'x=${fmt(b)}' : '${fmt(b)}', labelOffsetX: -22, activeOnSteps: !hb ? const [2] : const []),
            InterceptLine(x1: ax, y1: ay, x2: qx, y2: qy, stepIndex: 1, role: !hc ? InterceptLayerRole.targetResult : InterceptLayerRole.transversal, midLabel: !hc ? 'x=${fmt(c)}' : '${fmt(c)}', labelOffsetX: 22, activeOnSteps: !hc ? const [2] : const []),
            InterceptLine(x1: qx, y1: qy, x2: cx, y2: cy, stepIndex: 1, role: !hd ? InterceptLayerRole.targetResult : InterceptLayerRole.transversal, midLabel: !hd ? 'x=${fmt(d)}' : '${fmt(d)}', labelOffsetX: 22, activeOnSteps: !hd ? const [2] : const []),
            InterceptLine(x1: px, y1: py, x2: qx, y2: qy, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1),
            const InterceptLine(x1: bx, y1: by, x2: cx, y2: cy, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\frac{${fmt(a)}}{${fmt(b)}} = \\frac{${fmt(c)}}{${fmt(d)}} \\implies x = ${fmt(solvedX)}\\text{ cm}',
          card1Title: 'Solved x',
          card1LaTeX: '\\mathbf{${fmt(solvedX)}\\text{ cm}}',
          card2Title: 'Left Total',
          card2LaTeX: '${fmt(a + b)}\\text{ cm}',
          card3Title: 'Right Total',
          card3LaTeX: '${fmt(c + d)}\\text{ cm}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = ${fmt(solvedX)}\\text{ cm}}',
        ),
      );
    } else {
      // Variant 1: Ex. 14.3 #7 (Fig. 14.55) — Multi-Parallel Chain inside △FGH (ST ∥ PQ ∥ HG)
      // Slant side: |FP|=a1 (16), |PS|=x, |SH|=a3 (9); Base side: |FQ|=b1 (12), |QT|=b2 (4), |TG|=b3 (12)
      final double a1 = _parsePos(p1Raw, 'First Slant Segment |FP|');
      final double a3 = p2Raw.trim().isEmpty ? 9.0 : _parsePos(p2Raw, 'Third Slant Segment |SH|');
      final double b1 = _parsePos(p3Raw, 'First Base Segment |FQ|');
      final double b2 = _parsePos(p4Raw, 'Middle Base Segment |QT|');
      final double b3 = p5Raw.trim().isEmpty ? 12.0 : _parsePos(p5Raw, 'Third Base Segment |TG|');

      final double x = (a1 * b2) / b1;
      final simp = _simplifyRatio(a1 * b2, b1);
      final String fracTex = simp.right == 1
          ? '${simp.left}'
          : '\\frac{${simp.left}}{${simp.right}}';

      steps.add(InterceptStep(
        stepNumber: 1,
        ruleUsed: 'Proportional Intercepts on Parallel Lines PQ ∥ ST',
        title: 'Step 1: Pair the First Two Strips (\$\\overline{PQ} \\parallel \\overline{ST}\$) Along Both Sides of \$\\triangle FST\$!',
        description:
        '• Because **\$\\overline{PQ} \\parallel \\overline{ST}\$**, segment **\$|PS| = x\$** corresponds to **\$|QT| = ${fmt(b2)}\\text{ cm}\$**, and **\$|FP| = ${fmt(a1)}\\text{ cm}\$** corresponds to **\$|FQ| = ${fmt(b1)}\\text{ cm}\$**!',
        mathLinesLaTeX: ['\\frac{|PS|}{|FP|} = \\frac{|QT|}{|FQ|} \\implies \\frac{x}{${fmt(a1)}} = \\frac{${fmt(b2)}}{${fmt(b1)}}'],
        isRuleRecall: true,
      ));
      steps.add(InterceptStep(
        stepNumber: 2,
        ruleUsed: 'Cross-Multiply & Simplify Fraction',
        title: 'Step 2: Multiply Both Sides by \$${fmt(a1)}\$ → \$|PS| = $fracTex \\approx ${fmt(x)}\\text{ cm}\$!',
        description:
        '• **\$x = \\frac{${fmt(a1)} \\times ${fmt(b2)}}{${fmt(b1)}} = \\frac{${fmt(a1 * b2)}}{${fmt(b1)}} = \\mathbf{$fracTex \\approx ${fmt(x)}\\text{ cm}}\$** ✓!\n'
            '• *(Note: In the textbook diagram, the 3rd strip ratio **\$${fmt(a3)} / ${fmt(b3)} = ${fmt(a3 / b3)}\$** is given as a distractor — always use the adjacent parallel pair **\$\\overline{PQ} \\parallel \\overline{ST}\$** directly framing **\$x\$**!)*',
        mathLinesLaTeX: [
          'x = \\frac{${fmt(a1)} \\times ${fmt(b2)}}{${fmt(b1)}} = \\mathbf{$fracTex} \\approx \\mathbf{${fmt(x)}\\text{ cm}}',
        ],
      ));

      final double totB = b1 + b2 + b3;
      const double drawW = 5.4, drawH = 3.0;
      final double qx = drawW * (b1 / totB);
      final double tx = drawW * ((b1 + b2) / totB);
      final double py = drawH * (b1 / totB);
      final double sy = drawH * ((b1 + b2) / totB);

      final String hTex = '\\textbf{Multi-Parallel } \\triangle FGH: \\; \\frac{x}{${fmt(a1)}} = \\frac{${fmt(b2)}}{${fmt(b1)}} \\implies |PS| = $fracTex';
      return InterceptResult(
        interceptMode: 2,
        variant: 1,
        ruleRecallTitle: 'Multi-Parallel Chain Rule: Match Each Strip Directly Across the Same Parallel Pair!',
        ruleRecallBody: 'Parallel lines **\$\\overline{PQ} \\parallel \\overline{ST}\$** directly lock **\$\\frac{|PS|}{|FP|} = \\frac{|QT|}{|FQ|}\$**!',
        finalAnswersLaTeX: {
          'Exact |PS| (x)': '\\mathbf{$fracTex\\text{ cm}}',
          'Decimal |PS|': '\\mathbf{${fmt(x)}\\text{ cm}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{|PS| = $fracTex \\approx ${fmt(x)}\\text{ cm}}']),
        steps: steps,
        canvasData: InterceptCanvasData(
          totalSteps: steps.length,
          points: [
            const InterceptPoint(x: 0, y: 0, label: 'F', stepIndex: 1, labelDx: -14, labelDy: 14),
            InterceptPoint(x: qx, y: 0, label: 'Q', stepIndex: 1, labelDx: 0, labelDy: 16),
            InterceptPoint(x: tx, y: 0, label: 'T', stepIndex: 1, labelDx: 0, labelDy: 16),
            const InterceptPoint(x: drawW, y: 0, label: 'G', stepIndex: 1, labelDx: 14, labelDy: 14),
            InterceptPoint(x: qx, y: py, label: 'P', stepIndex: 1, labelDx: -10, labelDy: -14, isHighlight: true),
            InterceptPoint(x: tx, y: sy, label: 'S', stepIndex: 1, labelDx: -10, labelDy: -14, isHighlight: true),
            const InterceptPoint(x: drawW, y: drawH, label: 'H', stepIndex: 1, labelDx: 12, labelDy: -12),
          ],
          lines: [
            InterceptLine(x1: 0, y1: 0, x2: qx, y2: 0, stepIndex: 1, role: InterceptLayerRole.highlightMatch, midLabel: '${fmt(b1)}', labelOffsetY: 16),
            InterceptLine(x1: qx, y1: 0, x2: tx, y2: 0, stepIndex: 1, role: InterceptLayerRole.highlightMatch, midLabel: '${fmt(b2)}', labelOffsetY: 16),
            InterceptLine(x1: tx, y1: 0, x2: drawW, y2: 0, stepIndex: 1, role: InterceptLayerRole.transversal, midLabel: '${fmt(b3)}', labelOffsetY: 16),
            InterceptLine(x1: 0, y1: 0, x2: qx, y2: py, stepIndex: 1, role: InterceptLayerRole.highlightMatch, midLabel: '${fmt(a1)}'),
            InterceptLine(x1: qx, y1: py, x2: tx, y2: sy, stepIndex: 1, role: InterceptLayerRole.targetResult, midLabel: 'x≈${fmt(x)}', activeOnSteps: const [1, 2]),
            InterceptLine(x1: tx, y1: sy, x2: drawW, y2: drawH, stepIndex: 1, role: InterceptLayerRole.transversal, midLabel: '${fmt(a3)}'),
            InterceptLine(x1: qx, y1: 0, x2: qx, y2: py, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1),
            InterceptLine(x1: tx, y1: 0, x2: tx, y2: sy, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1),
            const InterceptLine(x1: drawW, y1: 0, x2: drawW, y2: drawH, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '|PS| = \\frac{${fmt(a1)} \\times ${fmt(b2)}}{${fmt(b1)}} = $fracTex \\approx ${fmt(x)}\\text{ cm}',
          card1Title: 'Base Ratio',
          card1LaTeX: '${fmt(b2)} : ${fmt(b1)}',
          card2Title: 'Exact |PS|',
          card2LaTeX: '\\mathbf{$fracTex\\text{ cm}}',
          card3Title: 'Decimal',
          card3LaTeX: '\\mathbf{${fmt(x)}\\text{ cm}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{|PS| = $fracTex \\approx ${fmt(x)}\\text{ cm}}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 3: PARALLEL BASE-RATIO & SPLIT RIGHT-TRAPEZIUM SOLVER (Ex. 14.3 #1c & #3)
  // ===========================================================================
  static InterceptResult _solveParallelBaseAndTrapezium({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final List<InterceptStep> steps = [];

    if (variant == 0) {
      // Ex. 14.3 #3 (Fig. 14.51): Top slant m (5), Bottom slant n (3), Optional outer base b -> Ratio a : b = m : (m + n) = 5 : 8!
      final double m = _parsePos(p1Raw, 'Top Slanted Segment m');
      final double n = _parsePos(p2Raw, 'Bottom Slanted Segment n');
      final double whole = m + n;
      final simp = _simplifyRatio(m, whole);
      final double? outerBase = p3Raw.trim().isEmpty ? null : _parsePos(p3Raw, 'Outer Base Length b');
      final double? innerBase = outerBase == null ? null : (outerBase * m / whole);

      steps.add(InterceptStep(
        stepNumber: 1,
        ruleUsed: 'WAEC TRAP GUARDRAIL — Compare Small Δ to WHOLE Δ!',
        title: 'Step 1: Add \$m + n = ${fmt(m)} + ${fmt(n)} = ${fmt(whole)}\$ for the WHOLE Side of the Large Triangle!',
        description:
        '• **Classic WAEC Trap Alert!** NEVER write **\$a : b = ${fmt(m)} : ${fmt(n)}\$**! The bottom segment **\$${fmt(n)}\$** is NOT a triangle side — it belongs to a trapezium!\n'
            '• Because the two parallel bases sit inside **similar triangles** (small upper **\$\\triangle APQ \\sim\$** large outer **\$\\triangle ABC\$**), you MUST compare **Top Side (\$${fmt(m)}\$)** to **WHOLE Side (\$${fmt(m)} + ${fmt(n)} = ${fmt(whole)}\$)**!',
        mathLinesLaTeX: [
          '\\text{Small } \\triangle \\text{ Side} = ${fmt(m)}, \\qquad \\text{WHOLE } \\triangle \\text{ Side} = ${fmt(m)} + ${fmt(n)} = \\mathbf{${fmt(whole)}}',
        ],
        isRuleRecall: true,
      ));
      steps.add(InterceptStep(
        stepNumber: 2,
        ruleUsed: 'Similar-Triangle Base Ratio (a : b = m : (m + n))',
        title: 'Step 2: Write Exact Parallel Base Ratio → \$a : b = ${simp.left} : ${simp.right}\$!',
        description:
        '• **\$\\frac{a}{b} = \\frac{${fmt(m)}}{${fmt(whole)}} = \\mathbf{\\frac{${simp.left}}{${simp.right}}}\$** — so **\$a : b = \\mathbf{${simp.left} : ${simp.right}}\$** ✓!${innerBase != null ? '\n• With outer base **\$b = ${fmt(outerBase!)}\\text{ cm}\$**, inner parallel line **\$a = \\frac{${simp.left}}{${simp.right}} \\times ${fmt(outerBase)} = \\mathbf{${fmt(innerBase)}\\text{ cm}}\$**!' : ''}',
        mathLinesLaTeX: [
          '\\therefore \\; \\mathbf{a : b = ${simp.left} : ${simp.right}}',
          if (innerBase != null) 'a = \\frac{${simp.left}}{${simp.right}} \\times ${fmt(outerBase!)} = \\mathbf{${fmt(innerBase)}\\text{ cm}}',
        ],
      ));

      const double ax = 0.0, ay = 3.2;
      const double bx = -2.3, by = 0.0;
      const double cx = 2.3, cy = 0.0;
      final double frac = (m / whole).clamp(0.22, 0.78);
      final double px = ax + frac * (bx - ax), py = ay + frac * (by - ay);
      final double qx = ax + frac * (cx - ax), qy = ay + frac * (cy - ay);

      final String hTex = '\\textbf{Parallel Base Ratio (WAEC Trap): } a : b = ${fmt(m)} : (${fmt(m)} + ${fmt(n)}) = ${simp.left} : ${simp.right}';
      return InterceptResult(
        interceptMode: 3,
        variant: 0,
        ruleRecallTitle: 'WAEC TRAP GUARDRAIL: Parallel Base Ratio Is ALWAYS Top : WHOLE — Never Top : Bottom!',
        ruleRecallBody: 'Compare **small \$\\triangle APQ\$** to **whole \$\\triangle ABC\$**: **\$a : b = m : (m + n) = ${simp.left} : ${simp.right}\$** (NOT **\$${fmt(m)} : ${fmt(n)}\$**)!',
        finalAnswersLaTeX: {
          'Exact Ratio a : b': '\\mathbf{${simp.left} : ${simp.right}}',
          'Whole Side (m + n)': '${fmt(whole)}',
          if (innerBase != null) 'Inner Parallel a': '\\mathbf{${fmt(innerBase)}\\text{ cm}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{a : b = ${simp.left} : ${simp.right}}']),
        steps: steps,
        canvasData: InterceptCanvasData(
          totalSteps: steps.length,
          fills: [
            InterceptFilledRegion(vertices: [(x: ax, y: ay), (x: px, y: py), (x: qx, y: qy)], stepIndex: 1, role: InterceptLayerRole.highlightMatch, activeOnSteps: const [1, 2]),
          ],
          points: [
            const InterceptPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
            const InterceptPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
            const InterceptPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            InterceptPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: -16, labelDy: 0),
            InterceptPoint(x: qx, y: qy, label: 'Q', stepIndex: 1, labelDx: 16, labelDy: 0),
          ],
          lines: [
            InterceptLine(x1: ax, y1: ay, x2: px, y2: py, stepIndex: 1, role: InterceptLayerRole.highlightMatch, midLabel: 'm=${fmt(m)}', labelOffsetX: -24, activeOnSteps: const [1]),
            InterceptLine(x1: px, y1: py, x2: bx, y2: by, stepIndex: 1, role: InterceptLayerRole.warningTrap, midLabel: 'n=${fmt(n)}', labelOffsetX: -24, activeOnSteps: const [1]),
            InterceptLine(x1: ax, y1: ay, x2: cx, y2: cy, stepIndex: 1, role: InterceptLayerRole.transversal, midLabel: 'Whole=${fmt(0)}', labelOffsetX: 999), // hidden via empty label below
            InterceptLine(x1: px, y1: py, x2: qx, y2: qy, stepIndex: 1, role: InterceptLayerRole.targetResult, parallelChevrons: 1, midLabel: innerBase != null ? 'a=${fmt(innerBase)}' : 'a (${simp.left} parts)', activeOnSteps: const [2]),
            InterceptLine(x1: bx, y1: by, x2: cx, y2: cy, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1, midLabel: outerBase != null ? 'b=${fmt(outerBase)}' : 'b (${simp.right} parts)', labelOffsetY: 16, activeOnSteps: const [2]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\triangle APQ \\sim \\triangle ABC \\implies a : b = ${fmt(m)} : ${fmt(whole)} = ${simp.left} : ${simp.right}',
          card1Title: 'Top : Whole',
          card1LaTeX: '${fmt(m)} : ${fmt(whole)}',
          card2Title: 'Ratio a : b',
          card2LaTeX: '\\mathbf{${simp.left} : ${simp.right}}',
          card3Title: 'Trap Avoided',
          card3LaTeX: '\\neq ${fmt(m)}:${fmt(n)}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{a : b = ${simp.left} : ${simp.right}}',
        ),
      );
    } else {
      // Variant 1: Ex. 14.3 #1c (Fig. 14.49c) — Split Right-Trapezium (Top 10, Slant Half 13, Height Half 8 -> v, w, x, y!)
      final double topLen = _parsePos(p1Raw, 'Top Parallel Segment');
      final double slantHalf = _parsePos(p2Raw, 'Upper Slanted Side');
      final double hHalf = _parsePos(p3Raw, 'Vertical Strip Height');
      if (slantHalf <= hHalf) {
        throw FormatException('Upper slanted side (${fmt(slantHalf)}) must be strictly longer than vertical height (${fmt(hHalf)})!');
      }
      final double v = hHalf;
      final double w = slantHalf;
      final double triBaseSq = slantHalf * slantHalf - hHalf * hHalf;
      final double triBase = math.sqrt(triBaseSq);
      final String triSurd = _exactSqrtLaTeX(triBaseSq);
      final double xRect = topLen;
      final double midFull = topLen + triBase;
      final double yBottom = topLen + 2.0 * triBase;

      steps.add(InterceptStep(
        stepNumber: 1,
        ruleUsed: 'Rectangle Opposite Sides + Equal Intercept Theorem',
        title: 'Step 1: Unlock \$v = ${fmt(v)}\\text{ cm}\$, \$x_{\\text{rect}} = ${fmt(xRect)}\\text{ cm}\$, & \$w = ${fmt(w)}\\text{ cm}\$!',
        description:
        '• The top-right section is a **rectangle**, so opposite vertical side **\$v = \\mathbf{${fmt(v)}\\text{ cm}}\$** and opposite horizontal segment **\$x = \\mathbf{${fmt(xRect)}\\text{ cm}}\$**!\n'
            '• Because the 3 horizontal parallel lines cut **equal vertical intercepts** (**\$v = ${fmt(hHalf)}\$** and bottom **\$${fmt(hHalf)}\$**), **Theorem 11** guarantees they cut **equal slanted intercepts** on the left: **\$w = \\mathbf{${fmt(w)}\\text{ cm}}\$**!',
        mathLinesLaTeX: ['v = \\mathbf{${fmt(v)}\\text{ cm}}, \\qquad w = \\mathbf{${fmt(w)}\\text{ cm}}, \\qquad x_{\\text{rect}} = \\mathbf{${fmt(xRect)}\\text{ cm}}'],
        isRuleRecall: true,
      ));
      steps.add(InterceptStep(
        stepNumber: 2,
        ruleUsed: "Pythagoras + Midpoint Theorem for Full Bottom Base y!",
        title: 'Step 2: Use Pythagoras for the Left Triangle Base (\$d = $triSurd \\approx ${fmt(triBase)}\\text{ cm}\$) → Find Full \$y\$!',
        description:
        '• In the upper-left right-angled triangle (hypotenuse **\$${fmt(slantHalf)}\$**, vertical leg **\$${fmt(hHalf)}\$**):\n'
            '• Horizontal leg **\$d = \\sqrt{${fmt(slantHalf)}^2 - ${fmt(hHalf)}^2} = \\sqrt{${fmt(triBaseSq)}} = $triSurd \\approx ${fmt(triBase)}\\text{ cm}\$**.\n'
            '• By similar triangles (**ratio \$1 : 2\$**), the bottom overhang is **\$2d = 2$triSurd \\approx ${fmt(2 * triBase)}\\text{ cm}\$**!\n'
            '• Therefore full middle parallel width = **\$${fmt(topLen)} + ${fmt(triBase)} = ${fmt(midFull)}\\text{ cm}\$** and full bottom base **\$y = ${fmt(topLen)} + ${fmt(2 * triBase)} = \\mathbf{${fmt(yBottom)}\\text{ cm}}\$**!',
        mathLinesLaTeX: [
          'd = \\sqrt{${fmt(slantHalf)}^2 - ${fmt(hHalf)}^2} = $triSurd \\approx ${fmt(triBase)}\\text{ cm}',
          'y = ${fmt(topLen)} + 2($triSurd) \\approx \\mathbf{${fmt(yBottom)}\\text{ cm}}',
        ],
      ));

      const double hDraw = 1.4;
      const double topDraw = 2.4;
      const double dDraw = 1.1;
      final String hTex = '\\textbf{Split Right-Trapezium: } v=${fmt(v)}, \\; w=${fmt(w)}, \\; x=${fmt(xRect)}, \\; y\\approx ${fmt(yBottom)}';
      return InterceptResult(
        interceptMode: 3,
        variant: 1,
        ruleRecallTitle: 'Equal Intercepts + Pythagoras Combo on a Split Trapezium!',
        ruleRecallBody: 'Equal vertical strips (**\$${fmt(hHalf)} = ${fmt(hHalf)}\$**) force **\$w = ${fmt(slantHalf)}\$** by Theorem 11, while Pythagoras unlocks the exact left overhang!',
        finalAnswersLaTeX: {
          'v (Vertical)': '\\mathbf{${fmt(v)}\\text{ cm}}',
          'w (Slant)': '\\mathbf{${fmt(w)}\\text{ cm}}',
          'x (Rect / Full Mid)': '${fmt(xRect)} \\; / \\; ${fmt(midFull)}\\text{ cm}',
          'Full Bottom y': '\\mathbf{${fmt(yBottom)}\\text{ cm}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          'v=${fmt(v)}, \\; w=${fmt(w)}, \\; x_{\\text{rect}}=${fmt(xRect)}, \\; y=${fmt(topLen)}+2$triSurd \\approx ${fmt(yBottom)}\\text{ cm}',
        ]),
        steps: steps,
        canvasData: InterceptCanvasData(
          totalSteps: steps.length,
          points: const [
            InterceptPoint(x: 0, y: 2 * hDraw, label: 'A', stepIndex: 1, labelDx: -12, labelDy: -12),
            InterceptPoint(x: topDraw, y: 2 * hDraw, label: 'B', stepIndex: 1, labelDx: 12, labelDy: -12),
            InterceptPoint(x: -dDraw, y: hDraw, label: 'P', stepIndex: 1, labelDx: -14, labelDy: 0),
            InterceptPoint(x: topDraw, y: hDraw, label: 'Q', stepIndex: 1, labelDx: 14, labelDy: 0),
            InterceptPoint(x: -2 * dDraw, y: 0, label: 'D', stepIndex: 1, labelDx: -14, labelDy: 14),
            InterceptPoint(x: topDraw, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
          ],
          lines: [
            InterceptLine(x1: 0, y1: 2 * hDraw, x2: topDraw, y2: 2 * hDraw, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1, midLabel: '${fmt(topLen)}'),
            InterceptLine(x1: -dDraw, y1: hDraw, x2: topDraw, y2: hDraw, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1, midLabel: 'x=${fmt(xRect)}'),
            InterceptLine(x1: -2 * dDraw, y1: 0, x2: topDraw, y2: 0, stepIndex: 1, role: InterceptLayerRole.targetResult, parallelChevrons: 1, midLabel: 'y≈${fmt(yBottom)}', labelOffsetY: 16, activeOnSteps: const [2]),
            InterceptLine(x1: 0, y1: 2 * hDraw, x2: -dDraw, y2: hDraw, stepIndex: 1, role: InterceptLayerRole.transversal, equalTickMarks: 1, midLabel: '${fmt(slantHalf)}', labelOffsetX: -18),
            InterceptLine(x1: -dDraw, y1: hDraw, x2: -2 * dDraw, y2: 0, stepIndex: 1, role: InterceptLayerRole.targetResult, equalTickMarks: 1, midLabel: 'w=${fmt(w)}', labelOffsetX: -18, activeOnSteps: const [1]),
            InterceptLine(x1: 0, y1: 2 * hDraw, x2: 0, y2: hDraw, stepIndex: 1, role: InterceptLayerRole.auxiliaryLine, isDashed: true, midLabel: '${fmt(hHalf)}', labelOffsetX: 12),
            InterceptLine(x1: topDraw, y1: 2 * hDraw, x2: topDraw, y2: hDraw, stepIndex: 1, role: InterceptLayerRole.targetResult, equalTickMarks: 2, midLabel: 'v=${fmt(v)}', labelOffsetX: 20, activeOnSteps: const [1]),
            InterceptLine(x1: topDraw, y1: hDraw, x2: topDraw, y2: 0, stepIndex: 1, role: InterceptLayerRole.transversal, equalTickMarks: 2, midLabel: '${fmt(hHalf)}', labelOffsetX: 16),
          ],
          rightAngles: const [
            InterceptRightAngle(vx: 0, vy: hDraw, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: 0.28, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'v=${fmt(v)}, \\; w=${fmt(w)}, \\; d=$triSurd \\approx ${fmt(triBase)}, \\; y \\approx ${fmt(yBottom)}\\text{ cm}',
          card1Title: 'v & w',
          card1LaTeX: '${fmt(v)}, \\; ${fmt(w)}\\text{ cm}',
          card2Title: 'Rect x',
          card2LaTeX: '${fmt(xRect)}\\text{ cm}',
          card3Title: 'Full Base y',
          card3LaTeX: '\\mathbf{${fmt(yBottom)}\\text{ cm}}',
          bottomSummaryLaTeX: 'v=${fmt(v)}, \\; w=${fmt(w)}, \\; x=${fmt(xRect)}, \\; y \\approx \\mathbf{${fmt(yBottom)}\\text{ cm}}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 4: HOURGLASS (BOWTIE) PARALLEL-INTERCEPT RATIOS (Ex. 14.3 #4 & #10)
  // ===========================================================================
  static InterceptResult _solveHourglassRatios({
    required int variant,
    required String p1Raw,
    required String p2Raw,
  }) {
    final List<InterceptStep> steps = [];

    if (variant == 0) {
      // Ex. 14.3 #4 (Fig. 14.52): Top arm 10, Bottom arm 5 -> Find ratio x : y = 5 : 10 = 1 : 2!
      final double topArm = _parsePos(p1Raw, 'Top Crossing Segment (to y)');
      final double botArm = _parsePos(p2Raw, 'Bottom Crossing Segment (to x)');
      final simp = _simplifyRatio(botArm, topArm);

      steps.add(InterceptStep(
        stepNumber: 1,
        ruleUsed: 'Prove Similarity First (Z-Shape Alternate + X-Shape Vertically Opposite!)',
        title: 'Step 1: Prove Bottom \$\\triangle OAB \\sim\$ Top \$\\triangle OCD\$ (AAA Similarity)!',
        description:
        '• Because the two horizontal caps are **parallel (\$x \\parallel y\$ `>`)**:\n'
            '  – **Z-Shapes (Alternate ∠s):** **\$\\hat{OAB} = \\hat{OCD}\$** and **\$\\hat{OBA} = \\hat{ODC}\$**.\n'
            '  – **X-Shape (Vertically Opposite):** **\$\\hat{AOB} = \\hat{COD}\$** at centre **\$O\$**!\n'
            '• Therefore the two hourglass triangles are **similar** (**AAA**)!',
        mathLinesLaTeX: ['\\triangle OAB \\sim \\triangle OCD \\quad (\\text{Alternate \\& Vertically Opposite } \\angle\\text{s})'],
        isRuleRecall: true,
      ));
      steps.add(InterceptStep(
        stepNumber: 2,
        ruleUsed: 'Match Corresponding Sides Across the Crossing',
        title: 'Step 2: Set \$\\frac{x}{y} = \\frac{${fmt(botArm)}}{${fmt(topArm)}}\$ & Simplify to Lowest Terms → \$${simp.left} : ${simp.right}\$!',
        description:
        '• Notice **\$${fmt(botArm)}\$** and **\$${fmt(topArm)}\$** lie on the **EXACT SAME straight diagonal** passing through **\$O\$**, so they are corresponding sides!\n'
            '• Therefore **\$x : y = ${fmt(botArm)} : ${fmt(topArm)} = \\mathbf{${simp.left} : ${simp.right}}\$** ✓!',
        mathLinesLaTeX: [
          '\\frac{x}{y} = \\frac{${fmt(botArm)}}{${fmt(topArm)}} = \\mathbf{\\frac{${simp.left}}{${simp.right}}} \\implies \\mathbf{x : y = ${simp.left} : ${simp.right}}',
        ],
      ));

      final String hTex = '\\textbf{Hourglass Parallel Ratio: } x : y = ${fmt(botArm)} : ${fmt(topArm)} = ${simp.left} : ${simp.right}';
      return InterceptResult(
        interceptMode: 4,
        variant: 0,
        ruleRecallTitle: 'Hourglass (Bowtie) Rule: Match Segments Along the SAME Straight Crossing Line!',
        ruleRecallBody: 'Parallel caps (**\$x \\parallel y\$**) make the top and bottom triangles **similar**, so **\$x : y\$** equals the ratio of matching segments along either diagonal!',
        finalAnswersLaTeX: {
          'Ratio x : y': '\\mathbf{${simp.left} : ${simp.right}}',
          'Exact Fraction x / y': '\\mathbf{\\frac{${simp.left}}{${simp.right}}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x : y = ${simp.left} : ${simp.right}}']),
        steps: steps,
        canvasData: InterceptCanvasData(
          totalSteps: steps.length,
          fills: const [
            InterceptFilledRegion(vertices: [(x: 0, y: 0), (x: -2.2, y: 2.0), (x: 2.4, y: 2.0)], stepIndex: 1, role: InterceptLayerRole.highlightMatch),
            InterceptFilledRegion(vertices: [(x: 0, y: 0), (x: 1.1, y: -1.0), (x: -1.2, y: -1.0)], stepIndex: 1, role: InterceptLayerRole.targetResult),
          ],
          points: const [
            InterceptPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: 16, labelDy: 0, isHighlight: true),
            InterceptPoint(x: -2.2, y: 2.0, label: 'C', stepIndex: 1, labelDx: -14, labelDy: -10),
            InterceptPoint(x: 2.4, y: 2.0, label: 'D', stepIndex: 1, labelDx: 14, labelDy: -10),
            InterceptPoint(x: -1.2, y: -1.0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
            InterceptPoint(x: 1.1, y: -1.0, label: 'A', stepIndex: 1, labelDx: 14, labelDy: 14),
          ],
          lines: [
            const InterceptLine(x1: -2.2, y1: 2.0, x2: 2.4, y2: 2.0, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1, midLabel: 'y'),
            const InterceptLine(x1: -1.2, y1: -1.0, x2: 1.1, y2: -1.0, stepIndex: 1, role: InterceptLayerRole.targetResult, parallelChevrons: 1, midLabel: 'x', labelOffsetY: 16),
            InterceptLine(x1: -2.2, y1: 2.0, x2: 0, y2: 0, stepIndex: 1, role: InterceptLayerRole.highlightMatch, midLabel: '${fmt(topArm)}', labelOffsetX: -18, activeOnSteps: const [2]),
            InterceptLine(x1: 0, y1: 0, x2: 1.1, y2: -1.0, stepIndex: 1, role: InterceptLayerRole.targetResult, midLabel: '${fmt(botArm)}', labelOffsetX: 18, activeOnSteps: const [2]),
            const InterceptLine(x1: 2.4, y1: 2.0, x2: -1.2, y2: -1.0, stepIndex: 1, role: InterceptLayerRole.transversal),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\triangle OAB \\sim \\triangle OCD \\implies x : y = ${simp.left} : ${simp.right}',
          card1Title: 'Bottom Arm',
          card1LaTeX: '${fmt(botArm)}',
          card2Title: 'Top Arm',
          card2LaTeX: '${fmt(topArm)}',
          card3Title: 'Ratio x : y',
          card3LaTeX: '\\mathbf{${simp.left} : ${simp.right}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x : y = ${simp.left} : ${simp.right}}',
        ),
      );
    } else {
      // Variant 1: Ex. 14.3 #10 — Sides PM, NM of △PMN extended to R and S with RS ∥ NP, |RS|=5, |NP|=3 -> |RM|:|RP| = 5 : 8!
      final double rs = _parsePos(p1Raw, 'Parallel Cap |RS| (cm)');
      final double np = _parsePos(p2Raw, 'Base |NP| (cm)');
      final double whole = rs + np;
      final simpPart = _simplifyRatio(rs, np);
      final simpWhole = _simplifyRatio(rs, whole);

      steps.add(InterceptStep(
        stepNumber: 1,
        ruleUsed: 'Hourglass Similarity (RS ∥ NP)',
        title: 'Step 1: Prove \$\\triangle RMS \\sim \\triangle PMN\$ & Find \$|RM| : |MP| = ${simpPart.left} : ${simpPart.right}\$!',
        description:
        '• Extending **\$PM \\to R\$** and **\$NM \\to S\$** creates an hourglass crossing at **\$M\$** with **\$\\overline{RS} \\parallel \\overline{NP}\$** (`>`).\n'
            '• By Alternate & Vertically Opposite angles, **\$\\triangle RMS \\sim \\triangle PMN\$**, so **\$\\frac{|RM|}{|MP|} = \\frac{|RS|}{|NP|} = \\frac{${fmt(rs)}}{${fmt(np)}} = \\mathbf{\\frac{${simpPart.left}}{${simpPart.right}}}\$**!',
        mathLinesLaTeX: ['\\frac{|RM|}{|MP|} = \\frac{|RS|}{|NP|} = \\frac{${fmt(rs)}}{${fmt(np)}} = \\mathbf{\\frac{${simpPart.left}}{${simpPart.right}}}'],
        isRuleRecall: true,
      ));
      steps.add(InterceptStep(
        stepNumber: 2,
        ruleUsed: 'Add Collinear Ratio Parts Along Straight Line R–M–P!',
        title: 'Step 2: Add \$|RM| + |MP|\$ Along Straight Line \$RMP\$ → \$|RM| : |RP| = ${simpWhole.left} : ${simpWhole.right}\$!',
        description:
        '• **Careful Read!** The question asks for **\$|RM| : |RP|\$** (NOT **\$|RM| : |MP|\$**!).\n'
            '• Since **\$R, M, P\$** lie on ONE straight line, **\$|RP| = |RM| + |MP|\$** = **\$${simpPart.left} + ${simpPart.right} = ${simpPart.left + simpPart.right}\$ parts**!\n'
            '• Therefore **\$|RM| : |RP| = \\mathbf{${simpWhole.left} : ${simpWhole.right}}\$** ✓!',
        mathLinesLaTeX: [
          '|RM| : |RP| = ${simpPart.left} : (${simpPart.left} + ${simpPart.right}) = \\mathbf{${simpWhole.left} : ${simpWhole.right}}',
        ],
      ));

      final String hTex = '\\textbf{Extended } \\triangle PMN \\textbf{ Hourglass: } |RS|=${fmt(rs)}, \\; |NP|=${fmt(np)} \\implies |RM|:|RP| = ${simpWhole.left}:${simpWhole.right}';
      return InterceptResult(
        interceptMode: 4,
        variant: 1,
        ruleRecallTitle: 'Watch the Final Ratio Question: |RM| : |RP| Means Part : WHOLE!',
        ruleRecallBody: 'Hourglass similarity gives **\$|RM| : |MP| = ${simpPart.left} : ${simpPart.right}\$**, and adding along straight line **\$RMP\$** gives **\$|RM| : |RP| = ${simpWhole.left} : ${simpWhole.right}\$**!',
        finalAnswersLaTeX: {
          '|RM| : |MP|': '${simpPart.left} : ${simpPart.right}',
          'Required |RM| : |RP|': '\\mathbf{${simpWhole.left} : ${simpWhole.right}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{|RM| : |RP| = ${simpWhole.left} : ${simpWhole.right}}']),
        steps: steps,
        canvasData: InterceptCanvasData(
          totalSteps: steps.length,
          fills: const [
            InterceptFilledRegion(vertices: [(x: 0, y: 0), (x: -2.2, y: 2.0), (x: 2.2, y: 2.0)], stepIndex: 1, role: InterceptLayerRole.targetResult),
            InterceptFilledRegion(vertices: [(x: 0, y: 0), (x: 1.32, y: -1.2), (x: -1.32, y: -1.2)], stepIndex: 1, role: InterceptLayerRole.highlightMatch),
          ],
          points: const [
            InterceptPoint(x: 0, y: 0, label: 'M', stepIndex: 1, labelDx: 16, labelDy: 0, isHighlight: true),
            InterceptPoint(x: -2.2, y: 2.0, label: 'R', stepIndex: 1, labelDx: -14, labelDy: -10),
            InterceptPoint(x: 2.2, y: 2.0, label: 'S', stepIndex: 1, labelDx: 14, labelDy: -10),
            InterceptPoint(x: -1.32, y: -1.2, label: 'N', stepIndex: 1, labelDx: -14, labelDy: 14),
            InterceptPoint(x: 1.32, y: -1.2, label: 'P', stepIndex: 1, labelDx: 14, labelDy: 14),
          ],
          lines: [
            InterceptLine(x1: -2.2, y1: 2.0, x2: 2.2, y2: 2.0, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1, midLabel: '|RS|=${fmt(rs)}'),
            InterceptLine(x1: -1.32, y1: -1.2, x2: 1.32, y2: -1.2, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1, midLabel: '|NP|=${fmt(np)}', labelOffsetY: 16),
            InterceptLine(x1: -2.2, y1: 2.0, x2: 0, y2: 0, stepIndex: 1, role: InterceptLayerRole.targetResult, midLabel: '${simpPart.left} parts', labelOffsetX: -24, activeOnSteps: const [1, 2]),
            InterceptLine(x1: 0, y1: 0, x2: 1.32, y2: -1.2, stepIndex: 1, role: InterceptLayerRole.highlightMatch, midLabel: '${simpPart.right} parts', labelOffsetX: 24, activeOnSteps: const [1, 2]),
            const InterceptLine(x1: 2.2, y1: 2.0, x2: -1.32, y2: -1.2, stepIndex: 1, role: InterceptLayerRole.transversal),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '|RM|:|MP| = ${simpPart.left}:${simpPart.right} \\implies |RM|:|RP| = ${simpWhole.left}:${simpWhole.right}',
          card1Title: '|RM| : |MP|',
          card1LaTeX: '${simpPart.left} : ${simpPart.right}',
          card2Title: 'Whole |RP|',
          card2LaTeX: '${simpPart.left + simpPart.right} \\text{ parts}',
          card3Title: '|RM| : |RP|',
          card3LaTeX: '\\mathbf{${simpWhole.left} : ${simpWhole.right}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{|RM| : |RP| = ${simpWhole.left} : ${simpWhole.right}}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 5: 3-PARALLEL RATIO TRANSFER & TRAPEZIUM MIDSEGMENT PROOF (Ex. 14.3 #5 & #6)
  // ===========================================================================
  static InterceptResult _solveTransferAndMidsegment({
    required int variant,
    required String p1Raw,
    required String p2Raw,
  }) {
    final List<InterceptStep> steps = [];

    if (variant == 0) {
      // WAEC Ex. 14.3 #6 (Fig. 14.54): 3 parallel lines l, m, n; PTUR is a parallelogram; |RU| : |US| = m : n (3 : 2) -> |PQ| : |TQ| = 5 : 2!
      final double m = _parsePos(p1Raw, 'First Ratio Part m (|RU|)');
      final double n = _parsePos(p2Raw, 'Second Ratio Part n (|US|)');
      final simp = _simplifyRatio(m, n);
      final int tot = simp.left + simp.right;

      steps.add(InterceptStep(
        stepNumber: 1,
        ruleUsed: 'Generalized Intercept Theorem (Ratio Transfer Across 3 Parallels!)',
        title: 'Step 1: Transfer Ratio \$|RU| : |US| = ${simp.left} : ${simp.right}\$ Across Parallels \$\\ell \\parallel m \\parallel n\$ to \$|PT| : |TQ|\$!',
        description:
        '• Because **\$\\ell \\parallel m \\parallel n\$** (`>`), three parallel lines divide EVERY transversal in the **exact same ratio**!\n'
            '• Therefore **\$|PT| : |TQ| = |RU| : |US| = \\mathbf{${simp.left} : ${simp.right}}\$**! *(Notice parallelogram \$PTUR\$ also confirms **\$|PT| = |RU|\$**!)*',
        mathLinesLaTeX: ['|PT| : |TQ| = |RU| : |US| = \\mathbf{${simp.left} : ${simp.right}}'],
        isRuleRecall: true,
      ));
      steps.add(InterceptStep(
        stepNumber: 2,
        ruleUsed: 'Add Collinear Ratio Parts Along Transversal P–T–Q!',
        title: 'Step 2: Add \$|PT| + |TQ|\$ to Find Full Segment \$|PQ|\$ → \$|PQ| : |TQ| = $tot : ${simp.right}\$!',
        description:
        '• Along straight transversal **\$PTQ\$**: **\$|PQ| = |PT| + |TQ| = ${simp.left} + ${simp.right} = \\mathbf{$tot\\text{ parts}}\$**!\n'
            '• Comparing whole **\$|PQ|\$** to bottom **\$|TQ|\$** gives **\$|PQ| : |TQ| = \\mathbf{$tot : ${simp.right}}\$** ✓!',
        mathLinesLaTeX: ['\\therefore \\; |PQ| : |TQ| = (${simp.left} + ${simp.right}) : ${simp.right} = \\mathbf{$tot : ${simp.right}}'],
      ));

      final double frac = simp.left / tot;
      const double yTop = 2.6, yBot = 0.0;
      final double yMid = yTop - frac * (yTop - yBot);

      final String hTex = '\\textbf{WAEC 3-Parallel Transfer: } |RU|:|US|=${simp.left}:${simp.right} \\implies |PQ|:|TQ|=$tot:${simp.right}';
      return InterceptResult(
        interceptMode: 5,
        variant: 0,
        ruleRecallTitle: 'Generalized Intercept Theorem: Parallel Lines Preserve Ratios on ALL Transversals!',
        ruleRecallBody: 'Transfer **\$${simp.left} : ${simp.right}\$** straight across from **\$RS\$** to **\$PQ\$**, then add **\$${simp.left} + ${simp.right} = $tot\$** for **\$|PQ|\$**!',
        finalAnswersLaTeX: {
          'Transferred |PT| : |TQ|': '${simp.left} : ${simp.right}',
          'Required |PQ| : |TQ|': '\\mathbf{$tot : ${simp.right}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{|PQ| : |TQ| = $tot : ${simp.right}}']),
        steps: steps,
        canvasData: InterceptCanvasData(
          totalSteps: steps.length,
          points: [
            const InterceptPoint(x: -1.2, y: yTop, label: 'P', stepIndex: 1, labelDx: -14, labelDy: -12),
            InterceptPoint(x: -1.45, y: yMid, label: 'T', stepIndex: 1, labelDx: -14, labelDy: -8, isHighlight: true),
            const InterceptPoint(x: -1.7, y: yBot, label: 'Q', stepIndex: 1, labelDx: -14, labelDy: 14),
            const InterceptPoint(x: 1.6, y: yTop, label: 'R', stepIndex: 1, labelDx: 14, labelDy: -12),
            InterceptPoint(x: 1.35, y: yMid, label: 'U', stepIndex: 1, labelDx: 14, labelDy: -8, isHighlight: true),
            const InterceptPoint(x: 1.1, y: yBot, label: 'S', stepIndex: 1, labelDx: 14, labelDy: 14),
          ],
          lines: [
            const InterceptLine(x1: -2.8, y1: yTop, x2: 2.8, y2: yTop, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1, midLabel: 'ℓ'),
            InterceptLine(x1: -2.8, y1: yMid, x2: 2.8, y2: yMid, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1, midLabel: 'm'),
            const InterceptLine(x1: -2.8, y1: yBot, x2: 2.8, y2: yBot, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1, midLabel: 'n'),
            InterceptLine(x1: -1.2, y1: yTop, x2: -1.45, y2: yMid, stepIndex: 1, role: InterceptLayerRole.targetResult, midLabel: '${simp.left} parts', labelOffsetX: -28, activeOnSteps: const [1, 2]),
            InterceptLine(x1: -1.45, y1: yMid, x2: -1.7, y2: yBot, stepIndex: 1, role: InterceptLayerRole.targetResult, midLabel: '${simp.right} parts', labelOffsetX: -28, activeOnSteps: const [1, 2]),
            InterceptLine(x1: 1.6, y1: yTop, x2: 1.35, y2: yMid, stepIndex: 1, role: InterceptLayerRole.highlightMatch, midLabel: '${simp.left}', labelOffsetX: 16, activeOnSteps: const [1]),
            InterceptLine(x1: 1.35, y1: yMid, x2: 1.1, y2: yBot, stepIndex: 1, role: InterceptLayerRole.highlightMatch, midLabel: '${simp.right}', labelOffsetX: 16, activeOnSteps: const [1]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '|PT|:|TQ| = ${simp.left}:${simp.right} \\implies |PQ|:|TQ| = $tot:${simp.right}',
          card1Title: 'Given |RU|:|US|',
          card1LaTeX: '${simp.left} : ${simp.right}',
          card2Title: 'Total |PQ|',
          card2LaTeX: '$tot\\text{ parts}',
          card3Title: '|PQ| : |TQ|',
          card3LaTeX: '\\mathbf{$tot : ${simp.right}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{|PQ| : |TQ| = $tot : ${simp.right}}',
        ),
      );
    } else {
      // Variant 1: Ex. 14.3 #5 (Fig. 14.53) — Trapezium Midsegment Formal Proof: AF ∥ EG ∥ BC, |AE| = |EB| -> Prove |EG| = ½(|BC| + |AF|)!
      final bool hasNums = p1Raw.trim().isNotEmpty && p2Raw.trim().isNotEmpty;
      final double? afVal = hasNums ? _parsePos(p1Raw, 'Top Parallel |AF|') : null;
      final double? bcVal = hasNums ? _parsePos(p2Raw, 'Bottom Parallel |BC|') : null;
      final double? egVal = hasNums ? 0.5 * (afVal! + bcVal!) : null;

      const proof = InterceptFormalProof(
        theoremTitle: 'Trapezium Midsegment Theorem (Ex. 14.3 #5)',
        statementWords:
        'In trapezium ABCF, AF ∥ EG ∥ BC and |AE| = |EB|. Prove that |EG| = ½(|BC| + |AF|).',
        givenLaTeX: '\\overline{AF} \\parallel \\overline{EG} \\parallel \\overline{BC} \\quad \\text{and} \\quad |AE| = |EB|',
        toProveLaTeX: '|EG| = \\frac{1}{2}(|BC| + |AF|)',
        constructionText:
        'Draw diagonal AC joining A to C so that it cuts middle line EG at point D.',
        proofRows: [
          InterceptProofRow(statementLaTeX: '|AD| = |DC| \\text{ and } |FG| = |GC|', reasonText: 'Theorem 11 (3 parallels AF ∥ EG ∥ BC cut equal intercepts |AE| = |EB|, so they bisect AC at D and FC at G!)', stepIndex: 2),
          InterceptProofRow(statementLaTeX: '\\text{In } \\triangle ABC: \\; |ED| = \\frac{1}{2}|BC|', reasonText: 'Midpoint Theorem (E & D are midpoints of AB & AC, with ED ∥ BC!)', stepIndex: 3),
          InterceptProofRow(statementLaTeX: '\\text{In } \\triangle ACF: \\; |DG| = \\frac{1}{2}|AF|', reasonText: 'Midpoint Theorem (D & G are midpoints of AC & FC, with DG ∥ AF!)', stepIndex: 4),
          InterceptProofRow(statementLaTeX: '|EG| = |ED| + |DG| = \\frac{1}{2}|BC| + \\frac{1}{2}|AF|', reasonText: 'Add the two collinear segments along straight line EDG', stepIndex: 5),
          InterceptProofRow(statementLaTeX: '\\therefore \\; |EG| = \\frac{1}{2}(|BC| + |AF|)', reasonText: 'Factor out ½ cleanly! Q.E.D.', stepIndex: 5),
        ],
      );

      steps.addAll([
        const InterceptStep(
          stepNumber: 1,
          ruleUsed: 'Auxiliary Diagonal Construction (Join AC!)',
          title: 'Step 1: Draw Diagonal \$\\overline{AC}\$ Meeting \$\\overline{EG}\$ at \$D\$ → Splits Trapezium Into TWO Triangles!',
          description:
          '• Joining **\$A\$** to **\$C\$** splits trapezium **\$ABCF\$** into lower **\$\\triangle ABC\$** and inverted upper **\$\\triangle ACF\$**!\n'
              '• Notice middle line **\$|EG|\$** splits cleanly into **\$|ED| + |DG|\$**!',
          mathLinesLaTeX: ['\\text{Construction: Draw diagonal } \\overline{AC} \\text{ cutting } \\overline{EG} \\text{ at } D'],
          isRuleRecall: true,
        ),
        const InterceptStep(
          stepNumber: 2,
          ruleUsed: 'Theorem 11 (Equal Intercepts Bisect AC & FC!)',
          title: 'Step 2: Apply Theorem 11 → \$D\$ Is Midpoint of \$AC\$ & \$G\$ Is Midpoint of \$FC\$!',
          description:
          '• Because three parallel lines **\$\\overline{AF} \\parallel \\overline{EG} \\parallel \\overline{BC}\$** cut equal intercepts **\$|AE| = |EB|\$** on **\$AB\$**, **Theorem 11** guarantees they cut equal intercepts on **\$AC\$** (**\$|AD| = |DC|\$**) and **\$FC\$** (**\$|FG| = |GC|\$**)!',
          mathLinesLaTeX: ['|AD| = |DC| \\quad \\text{and} \\quad |FG| = |GC| \\quad (\\text{Theorem 11})'],
        ),
        const InterceptStep(
          stepNumber: 3,
          ruleUsed: 'Midpoint Theorem in Lower △ABC',
          title: 'Step 3: Inside Lower \$\\triangle ABC\$, Show \$|ED| = \\frac{1}{2}|BC|\$!',
          description:
          '• Since **\$E\$** and **\$D\$** are midpoints of **\$AB\$** and **\$AC\$** (and **\$\\overline{ED} \\parallel \\overline{BC}\$**), **\$\\triangle AED \\sim \\triangle ABC\$** with scale factor **\$1 : 2\$** → **\$|ED| = \\frac{1}{2}|BC|\$**!',
          mathLinesLaTeX: ['|ED| = \\frac{1}{2}|BC|'],
        ),
        const InterceptStep(
          stepNumber: 4,
          ruleUsed: 'Midpoint Theorem in Upper △ACF',
          title: 'Step 4: Inside Upper \$\\triangle ACF\$, Show \$|DG| = \\frac{1}{2}|AF|\$!',
          description:
          '• Similarly, **\$D\$** and **\$G\$** are midpoints of **\$AC\$** and **\$FC\$** (and **\$\\overline{DG} \\parallel \\overline{AF}\$**), so **\$\\triangle CDG \\sim \\triangle CAF\$** with scale factor **\$1 : 2\$** → **\$|DG| = \\frac{1}{2}|AF|\$**!',
          mathLinesLaTeX: ['|DG| = \\frac{1}{2}|AF|'],
        ),
        InterceptStep(
          stepNumber: 5,
          ruleUsed: 'Add Segments & Factor Out ½ (Q.E.D.)',
          title: 'Step 5: Add \$|ED| + |DG|\$ & Factor Out \$\\frac{1}{2}\$ → \$|EG| = \\frac{1}{2}(|BC| + |AF|)\$!',
          description:
          '• **\$|EG| = |ED| + |DG| = \\frac{1}{2}|BC| + \\frac{1}{2}|AF| = \\mathbf{\\frac{1}{2}(|BC| + |AF|)}\$** ✓ (**Q.E.D.**)!${egVal != null ? '\n• **Numeric Check:** **\$|EG| = \\frac{1}{2}(${fmt(bcVal!)} + ${fmt(afVal!)}) = \\mathbf{${fmt(egVal)}\\text{ cm}}\$**!' : ''}',
          mathLinesLaTeX: [
            '|EG| = \\frac{1}{2}|BC| + \\frac{1}{2}|AF| = \\mathbf{\\frac{1}{2}(|BC| + |AF|)} \\quad (\\text{Q.E.D.})',
            if (egVal != null) '\\text{Numeric Check: } |EG| = \\frac{1}{2}(${fmt(bcVal!)} + ${fmt(afVal!)}) = \\mathbf{${fmt(egVal)}\\text{ cm}}',
          ],
        ),
      ]);

      const double ax = 0.0, ay = 2.8;
      const double fx = 3.2, fy = 2.8;
      const double bx = 0.5, by = 0.0;
      const double cx = 2.9, cy = 0.0;
      const double ex = (ax + bx) / 2.0, ey = (ay + by) / 2.0;
      const double gx = (fx + cx) / 2.0, gy = (fy + cy) / 2.0;
      const double dx = (ax + cx) / 2.0, dy = (ay + cy) / 2.0;

      const String hTex = '\\textbf{Trapezium Midsegment Proof: } |EG| = \\frac{1}{2}(|BC| + |AF|)';
      return InterceptResult(
        interceptMode: 5,
        variant: 1,
        ruleRecallTitle: 'Trapezium Midsegment = Average of the Two Parallel Sides!',
        ruleRecallBody: 'Diagonal **\$\\overline{AC}\$** splits the trapezium into two triangles whose half-bases add straight up to **\$\\frac{1}{2}(|BC| + |AF|)\$**!',
        formalProof: proof,
        finalAnswersLaTeX: {
          'Proved Formula': '\\mathbf{|EG| = \\frac{1}{2}(|BC| + |AF|)}',
          if (egVal != null) 'Numeric |EG|': '\\mathbf{${fmt(egVal)}\\text{ cm}}',
          'Key Split': '|ED| = \\frac{1}{2}|BC|, \\; |DG| = \\frac{1}{2}|AF|',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{|EG| = \\frac{1}{2}(|BC| + |AF|)} \\; (\\text{Q.E.D.})']),
        steps: steps,
        canvasData: InterceptCanvasData(
          totalSteps: steps.length,
          fills: const [
            InterceptFilledRegion(vertices: [(x: ax, y: ay), (x: bx, y: by), (x: cx, y: cy)], stepIndex: 3, role: InterceptLayerRole.highlightMatch, activeOnSteps: [3]),
            InterceptFilledRegion(vertices: [(x: ax, y: ay), (x: fx, y: fy), (x: cx, y: cy)], stepIndex: 4, role: InterceptLayerRole.targetResult, activeOnSteps: [4]),
          ],
          points: const [
            InterceptPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: -14, labelDy: -12),
            InterceptPoint(x: fx, y: fy, label: 'F', stepIndex: 1, labelDx: 14, labelDy: -12),
            InterceptPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
            InterceptPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            InterceptPoint(x: ex, y: ey, label: 'E', stepIndex: 1, labelDx: -16, labelDy: 0),
            InterceptPoint(x: gx, y: gy, label: 'G', stepIndex: 1, labelDx: 16, labelDy: 0),
            InterceptPoint(x: dx, y: dy, label: 'D', stepIndex: 1, labelDx: 10, labelDy: -14, isHighlight: true),
          ],
          lines: const [
            InterceptLine(x1: ax, y1: ay, x2: fx, y2: fy, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1, activeOnSteps: [4]),
            InterceptLine(x1: bx, y1: by, x2: cx, y2: cy, stepIndex: 1, role: InterceptLayerRole.parallelRail, parallelChevrons: 1, activeOnSteps: [3]),
            InterceptLine(x1: ex, y1: ey, x2: dx, y2: dy, stepIndex: 1, role: InterceptLayerRole.highlightMatch, parallelChevrons: 1, midLabel: '½|BC|', activeOnSteps: [3, 5]),
            InterceptLine(x1: dx, y1: dy, x2: gx, y2: gy, stepIndex: 1, role: InterceptLayerRole.targetResult, parallelChevrons: 1, midLabel: '½|AF|', activeOnSteps: [4, 5]),
            InterceptLine(x1: ax, y1: ay, x2: ex, y2: ey, stepIndex: 1, role: InterceptLayerRole.transversal, equalTickMarks: 1),
            InterceptLine(x1: ex, y1: ey, x2: bx, y2: by, stepIndex: 1, role: InterceptLayerRole.transversal, equalTickMarks: 1),
            InterceptLine(x1: fx, y1: fy, x2: gx, y2: gy, stepIndex: 1, role: InterceptLayerRole.transversal, equalTickMarks: 2, activeOnSteps: [2]),
            InterceptLine(x1: gx, y1: gy, x2: cx, y2: cy, stepIndex: 1, role: InterceptLayerRole.transversal, equalTickMarks: 2, activeOnSteps: [2]),
            InterceptLine(x1: ax, y1: ay, x2: cx, y2: cy, stepIndex: 1, role: InterceptLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: [1, 2]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '|EG| = |ED| + |DG| = \\frac{1}{2}|BC| + \\frac{1}{2}|AF| = \\frac{1}{2}(|BC| + |AF|)',
          card1Title: 'In △ABC',
          card1LaTeX: '|ED| = \\frac{1}{2}|BC|',
          card2Title: 'In △ACF',
          card2LaTeX: '|DG| = \\frac{1}{2}|AF|',
          card3Title: 'Proved |EG|',
          card3LaTeX: egVal != null ? '\\mathbf{${fmt(egVal)}\\text{ cm}}' : '\\frac{1}{2}(|BC|+|AF|)',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{|EG| = \\frac{1}{2}(|BC| + |AF|)} \\; (\\text{Q.E.D.})',
        ),
      );
    }
  }
}