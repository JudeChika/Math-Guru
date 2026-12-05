import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'allied_angles_models.dart';

class AlliedAnglesLogic {
  static const List<String> fnNames = [
    'sin',
    'cos',
    'tan',
    'cosec',
    'sec',
    'cot',
  ];

  static const List<String> fnLaTeX = [
    '\\sin',
    '\\cos',
    '\\tan',
    '\\text{cosec }',
    '\\sec',
    '\\cot',
  ];

  static const List<({
  int index,
  String label,
  String argLaTeX,
  int targetQuad, // quadrant assuming 0 < θ < 90°
  bool isVerticalAnchor, // true for 90°/270° (SWAP!), false for 180°/360°/0° (KEEP!)
  double baseAnchorDeg,
  int signOfTheta, // +1 for (anchor + θ), -1 for (anchor - θ)
  })> anchors = [
    (index: 0, label: '90° − θ', argLaTeX: '90^\\circ - \\theta', targetQuad: 1, isVerticalAnchor: true, baseAnchorDeg: 90, signOfTheta: -1),
    (index: 1, label: '90° + θ', argLaTeX: '90^\\circ + \\theta', targetQuad: 2, isVerticalAnchor: true, baseAnchorDeg: 90, signOfTheta: 1),
    (index: 2, label: '180° − θ', argLaTeX: '180^\\circ - \\theta', targetQuad: 2, isVerticalAnchor: false, baseAnchorDeg: 180, signOfTheta: -1),
    (index: 3, label: '180° + θ', argLaTeX: '180^\\circ + \\theta', targetQuad: 3, isVerticalAnchor: false, baseAnchorDeg: 180, signOfTheta: 1),
    (index: 4, label: '270° − θ', argLaTeX: '270^\\circ - \\theta', targetQuad: 3, isVerticalAnchor: true, baseAnchorDeg: 270, signOfTheta: -1),
    (index: 5, label: '270° + θ', argLaTeX: '270^\\circ + \\theta', targetQuad: 4, isVerticalAnchor: true, baseAnchorDeg: 270, signOfTheta: 1),
    (index: 6, label: '360° − θ', argLaTeX: '360^\\circ - \\theta', targetQuad: 4, isVerticalAnchor: false, baseAnchorDeg: 360, signOfTheta: -1),
    (index: 7, label: '360° + θ', argLaTeX: '360^\\circ + \\theta', targetQuad: 1, isVerticalAnchor: false, baseAnchorDeg: 360, signOfTheta: 1),
    (index: 8, label: '−θ', argLaTeX: '-\\theta', targetQuad: 4, isVerticalAnchor: false, baseAnchorDeg: 0, signOfTheta: -1),
  ];

  // ===========================================================================
  // CURATED SS1 & WAEC ALLIED ANGLES & EQUATIONS PRESETS (Zero page numbers)
  // ===========================================================================
  static const List<AlliedAnglePreset> examPresets = [
    // Mode 0: 2-Rule Allied-Angle Machine
    AlliedAnglePreset(
      chipLabel: "Machine (Swap!): cos(90° + θ) = −sin θ",
      alliedMode: 0,
      fnIndex: 1,
      anchorIndex: 1,
      p1: "25",
    ),
    AlliedAnglePreset(
      chipLabel: "Machine (Swap!): sin(270° + θ) = −cos θ",
      alliedMode: 0,
      fnIndex: 0,
      anchorIndex: 5,
      p1: "25",
    ),
    AlliedAnglePreset(
      chipLabel: "Machine (Keep!): tan(180° + θ) = +tan θ",
      alliedMode: 0,
      fnIndex: 2,
      anchorIndex: 3,
      p1: "30",
    ),
    AlliedAnglePreset(
      chipLabel: "Machine (Neg!): cos(−θ) = +cos θ (Even)",
      alliedMode: 0,
      fnIndex: 1,
      anchorIndex: 8,
      p1: "35",
    ),

    // Mode 1: Dual-Path Multi-Turn & General Evaluator (Ex. 16.2 #1 & #4)
    AlliedAnglePreset(
      chipLabel: "Multi-Turn: cos 780° = cos 60° = ½ (0.5000)",
      alliedMode: 1,
      fnIndex: 1,
      p1: "780",
    ),
    AlliedAnglePreset(
      chipLabel: "Dual-Path Q4: cos 294° = +cos 66° = +sin 24° = 0.4067",
      alliedMode: 1,
      fnIndex: 1,
      p1: "294",
    ),
    AlliedAnglePreset(
      chipLabel: "Dual-Path Q3: sin 198° = −sin 18° = −cos 72° = −0.3090",
      alliedMode: 1,
      fnIndex: 0,
      p1: "198",
    ),
    AlliedAnglePreset(
      chipLabel: "Multi-Turn: sin 380° = sin 20° = 0.3420",
      alliedMode: 1,
      fnIndex: 0,
      p1: "380",
    ),
    AlliedAnglePreset(
      chipLabel: "Dual-Path Q4: sin 326° = −sin 34° = −cos 56° = −0.5592",
      alliedMode: 1,
      fnIndex: 0,
      p1: "326",
    ),

    // Mode 2: Trig Equations in 0° ≤ θ ≤ 360° (Ex. 16.2 #2, #3, #5, #6, #7, #8)
    AlliedAnglePreset(
      chipLabel: "Solve: 10 sin θ = 8 → θ = 53.1° & 126.9°",
      alliedMode: 2,
      eqVariant: 0,
      fnIndex: 0,
      p1: "10",
      p2: "0",
      p3: "8",
    ),
    AlliedAnglePreset(
      chipLabel: "Solve: 3 cos θ − 1 = 0 → θ = 70.5° & 289.5°",
      alliedMode: 2,
      eqVariant: 0,
      fnIndex: 1,
      p1: "3",
      p2: "-1",
      p3: "0",
    ),
    AlliedAnglePreset(
      chipLabel: "Solve: cos θ = 0.40 → θ = 66.4° & 293.6°",
      alliedMode: 2,
      eqVariant: 0,
      fnIndex: 1,
      p1: "1",
      p2: "0",
      p3: "0.40",
    ),
    AlliedAnglePreset(
      chipLabel: "Negative Eq: 2 sin θ + 1 = 0 → θ = 210° & 330°",
      alliedMode: 2,
      eqVariant: 0,
      fnIndex: 0,
      p1: "2",
      p2: "1",
      p3: "0",
    ),
    AlliedAnglePreset(
      chipLabel: "Homogeneous: 3 sin θ = 2 cos θ → θ = 33.7° & 213.7°",
      alliedMode: 2,
      eqVariant: 1,
      p1: "3",
      p2: "2",
    ),
    AlliedAnglePreset(
      chipLabel: "Homogeneous: sin θ = cos θ → θ = 45° & 225°",
      alliedMode: 2,
      eqVariant: 1,
      p1: "1",
      p2: "1",
    ),
    AlliedAnglePreset(
      chipLabel: "Co-Function Eq: sin θ = cos 60° → θ = 30° & 150°",
      alliedMode: 2,
      eqVariant: 2,
      fnIndex: 0,
      p1: "60",
    ),

    // Mode 3: Interactive 42-Identity Reference Matrix
    AlliedAnglePreset(
      chipLabel: "42-Identity Matrix: Browse All 4 Quadrants (Tap Any Cell!)",
      alliedMode: 3,
      matrixQuad: 1,
    ),
  ];

  static double _degToRad(double d) => d * math.pi / 180.0;
  static double _radToDeg(double r) => r * 180.0 / math.pi;

  static String fmt(double v, {int maxDec = 2}) {
    if (v.abs() < 1e-9) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static String fmt4(double v) =>
      v.abs() < 1e-9 ? '0.0000' : v.toStringAsFixed(4);

  static int _gcd(int a, int b) {
    int x = a.abs(), y = b.abs();
    while (y != 0) {
      final int t = x % y;
      x = y;
      y = t;
    }
    return x == 0 ? 1 : x;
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
    final RegExp symReg = RegExp(r'(°|→|↔|∠|⊥|∥|½|−|×|÷|=|≠|≤|≥|²|√|Δ|θ|α|β|∞)');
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
          case 'Δ':
            out.write('\\triangle ');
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
          case '∞':
            out.write('\\infty');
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

  static double _parseNumber(String raw, String name, {bool allowZero = true}) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll('−', '-')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      if (allowZero) return 0.0;
      throw FormatException('Please enter a number for $name.');
    }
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
      throw FormatException('"$raw" is not a valid number for $name.');
    }
    if (!allowZero && v.abs() < 1e-9) {
      throw FormatException('$name cannot be 0.');
    }
    return v;
  }

  /// Co-function mapping for vertical anchors (90° and 270°):
  /// sin ↔ cos, tan ↔ cot, cosec ↔ sec.
  static int _coFnIndex(int fnIndex) {
    switch (fnIndex) {
      case 0:
        return 1; // sin -> cos
      case 1:
        return 0; // cos -> sin
      case 2:
        return 5; // tan -> cot
      case 3:
        return 4; // cosec -> sec
      case 4:
        return 3; // sec -> cosec
      default:
        return 2; // cot -> tan
    }
  }

  /// Returns true if ORIGINAL function `fnIndex` is POSITIVE in `quad` (1..4) by ASTC!
  static bool _isOriginalPositiveInQuad(int fnIndex, int quad) {
    if (quad == 1) return true;
    if (quad == 2) return fnIndex == 0 || fnIndex == 3; // sin, cosec
    if (quad == 3) return fnIndex == 2 || fnIndex == 5; // tan, cot
    return fnIndex == 1 || fnIndex == 4; // cos, sec
  }

  static double _evalFnDeg(int fnIndex, double deg) {
    final double r = _degToRad(deg);
    switch (fnIndex) {
      case 0:
        return math.sin(r);
      case 1:
        return math.cos(r);
      case 2:
        return math.tan(r);
      case 3:
        return 1.0 / math.sin(r);
      case 4:
        return 1.0 / math.cos(r);
      default:
        return 1.0 / math.tan(r);
    }
  }

  static String _astcDesc(int q) {
    switch (q) {
      case 1:
        return 'Q1 (A — All 6 functions POSITIVE)';
      case 2:
        return 'Q2 (S — ONLY sin & cosec positive)';
      case 3:
        return 'Q3 (T — ONLY tan & cot positive)';
      default:
        return 'Q4 (C — ONLY cos & sec positive)';
    }
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<AlliedAngleStep> steps,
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
  static AlliedAngleResult solve({
    required int alliedMode,
    int fnIndex = 0,
    int anchorIndex = 0,
    int eqVariant = 0,
    int matrixQuad = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
  }) {
    try {
      switch (alliedMode) {
        case 0:
          return _solveAlliedMachine(
            fnIndex: fnIndex.clamp(0, 5),
            anchorIndex: anchorIndex.clamp(0, anchors.length - 1),
            testThetaRaw: p1Raw,
          );
        case 1:
          return _solveDualPathEvaluator(
            fnIndex: fnIndex.clamp(0, 2),
            angleRaw: p1Raw,
          );
        case 2:
          return _solveTrigEquation360(
            eqVariant: eqVariant.clamp(0, 2),
            fnIndex: fnIndex.clamp(0, 2),
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 3:
          return _solveReferenceMatrix(matrixQuad: matrixQuad.clamp(0, 3));
        default:
          return AlliedAngleResult.error(
            alliedMode: alliedMode,
            message: 'Unknown Allied Angles mode.',
          );
      }
    } catch (e) {
      return AlliedAngleResult.error(
        alliedMode: alliedMode,
        message: e is FormatException
            ? e.message
            : 'Please check your allied-angle input and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: THE 2-RULE ALLIED-ANGLE DERIVATION MACHINE (ALL 42+ IDENTITIES!)
  // ===========================================================================
  static AlliedAngleResult _solveAlliedMachine({
    required int fnIndex,
    required int anchorIndex,
    required String testThetaRaw,
  }) {
    double testTheta = 25.0;
    if (testThetaRaw.trim().isNotEmpty) {
      testTheta = _parseNumber(testThetaRaw, 'Test Acute Angle θ', allowZero: false);
      if (testTheta <= 0 || testTheta >= 90) {
        throw const FormatException(
          'Test angle θ must be strictly acute (between 0° and 90°), e.g. 25° or 30°!',
        );
      }
    }

    final anc = anchors[anchorIndex];
    final String origTex = fnLaTeX[fnIndex];
    final String origName = fnNames[fnIndex];
    final int outFnIdx = anc.isVerticalAnchor ? _coFnIndex(fnIndex) : fnIndex;
    final String outTex = fnLaTeX[outFnIdx];
    final String outName = fnNames[outFnIdx];

    final bool isPos = _isOriginalPositiveInQuad(fnIndex, anc.targetQuad);
    final String signStr = isPos ? '+' : '-';
    final String signedOutTex = '${isPos ? "" : "-"}$outTex\\theta';
    final String identityTex = '$origTex(${anc.argLaTeX}) = $signedOutTex';

    final double alliedTestDeg = anc.baseAnchorDeg + anc.signOfTheta * testTheta;
    final double lhsVal = _evalFnDeg(fnIndex, alliedTestDeg);
    final double rhsVal = (isPos ? 1.0 : -1.0) * _evalFnDeg(outFnIdx, testTheta);

    final List<AlliedAngleStep> steps = [
      AlliedAngleStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Treat θ as Acute & Locate Target Quadrant!',
        title: 'Step 1: Place Test Angle \$\\theta = ${fmt(testTheta)}^\\circ\$ in Q1 → Allied Angle \$(${anc.argLaTeX}) = ${fmt(alliedTestDeg)}^\\circ\$ Lands in **Quadrant ${anc.targetQuad}**!',
        description:
        '• Always picture **\$\\theta\$** as a small acute angle (here **\$${fmt(testTheta)}^\\circ\$**, teal ray in Q1).\n'
            '• Then **\$${anc.label}\$** evaluates to **\$${fmt(alliedTestDeg)}^\\circ\$**, which lands cleanly in **${_astcDesc(anc.targetQuad)}**!',
        mathLinesLaTeX: [
          '\\theta = ${fmt(testTheta)}^\\circ \\implies ${anc.argLaTeX} = \\mathbf{${fmt(alliedTestDeg)}^\\circ} \\quad (\\text{Quadrant ${anc.targetQuad}})',
        ],
        isRuleRecall: true,
      ),
      AlliedAngleStep(
        stepNumber: 2,
        ruleUsed: 'RULE 1 (ASTC Sign) — ALWAYS Check the ORIGINAL Function!',
        title: 'Step 2 (Rule 1): Check Sign of ORIGINAL Function **\$\\text{$origName}\$** in Q${anc.targetQuad} → **${isPos ? "POSITIVE (+)" : "NEGATIVE (−)"}**!',
        description:
        '• **Exam Guardrail:** ALWAYS check ASTC for the **ORIGINAL** function on the left (**\$\\text{$origName}\$**) — NEVER the swapped function on the right!\n'
            '• In **${_astcDesc(anc.targetQuad)}**, **\$\\text{$origName}\$** is **${isPos ? "POSITIVE (+)" : "NEGATIVE (−)"}**!',
        mathLinesLaTeX: [
          '\\text{Sign of } $origTex \\text{ in Q${anc.targetQuad}} = \\mathbf{$signStr}',
        ],
      ),
      AlliedAngleStep(
        stepNumber: 3,
        ruleUsed: anc.isVerticalAnchor
            ? 'RULE 2 (Vertical Axis 90°/270° → SWAP to Co-Function!)'
            : 'RULE 2 (Horizontal Axis 180°/360°/0° → KEEP Same Function!)',
        title: anc.isVerticalAnchor
            ? 'Step 3 (Rule 2): Anchor Is VERTICAL (\$${fmt(anc.baseAnchorDeg)}^\\circ\$ on Oy) → SWAP **\$\\text{$origName} \\leftrightarrow \\text{$outName}\$**!'
            : 'Step 3 (Rule 2): Anchor Is HORIZONTAL (\$${fmt(anc.baseAnchorDeg)}^\\circ\$ on Ox) → KEEP **\$\\text{$origName}\$** Unchanged!',
        description: anc.isVerticalAnchor
            ? '• Because **\$${fmt(anc.baseAnchorDeg)}^\\circ\$** sits on the **vertical \$y\$-axis**, the horizontal & vertical triangle legs swap roles — so **\$\\text{$origName}\$** swaps to its co-function **\$\\text{$outName}\$**!\n'
            '• Combining Rule 1 (**\$$signStr\$**) + Rule 2 (**\$\\text{$outName}\$**): **\$$identityTex\$** ✓!'
            : '• Because **\$${fmt(anc.baseAnchorDeg)}^\\circ\$** sits on the **horizontal \$x\$-axis**, the reference triangle keeps its exact horizontal/vertical orientation — so **\$\\text{$origName}\$** stays **\$\\text{$outName}\$**!\n'
            '• Combining Rule 1 (**\$$signStr\$**) + Rule 2 (**\$\\text{$outName}\$**): **\$$identityTex\$** ✓!',
        mathLinesLaTeX: ['\\therefore \\; \\mathbf{$identityTex}'],
      ),
      AlliedAngleStep(
        stepNumber: 4,
        ruleUsed: 'Live 4-d.p. Numeric Verification (θ = ${fmt(testTheta)}°)',
        title: 'Step 4: Plug In \$\\theta = ${fmt(testTheta)}^\\circ\$ to Verify LHS = RHS to 4 Decimal Places!',
        description:
        '• **Left-Hand Side:** **\$$origTex(${fmt(alliedTestDeg)}^\\circ) = \\mathbf{${fmt4(lhsVal)}}\$**.\n'
            '• **Right-Hand Side:** **\$${isPos ? "" : "-"}$outTex(${fmt(testTheta)}^\\circ) = \\mathbf{${fmt4(rhsVal)}}\$** ✓ — 100% identical!',
        mathLinesLaTeX: [
          '\\text{LHS} = $origTex(${fmt(alliedTestDeg)}^\\circ) = \\mathbf{${fmt4(lhsVal)}}',
          '\\text{RHS} = ${isPos ? "" : "-"}$outTex(${fmt(testTheta)}^\\circ) = \\mathbf{${fmt4(rhsVal)}} \\; \\checkmark',
        ],
      ),
    ];

    // Build Unit Circle showing BOTH reference ray θ (Q1) & allied ray + highlighted anchor axis!
    final double r1 = _degToRad(testTheta);
    final double r2 = _degToRad(alliedTestDeg);
    final double p1x = math.cos(r1), p1y = math.sin(r1);
    final double p2x = math.cos(r2), p2y = math.sin(r2);

    final List<AlliedGeomLine> lines = [
      // Highlight anchor axis (Vertical Oy for 90°/270°, Horizontal Ox for 180°/360°/0°)
      if (anc.isVerticalAnchor)
        const AlliedGeomLine(x1: 0, y1: -1.18, x2: 0, y2: 1.18, stepIndex: 3, role: AlliedLayerRole.anchorAxis, midLabel: 'Vertical Axis = SWAP!', labelOffsetX: 54, labelOffsetY: -66, activeOnSteps: [3])
      else
        const AlliedGeomLine(x1: -1.18, y1: 0, x2: 1.18, y2: 0, stepIndex: 3, role: AlliedLayerRole.anchorAxis, midLabel: 'Horizontal Axis = KEEP!', labelOffsetX: 0, labelOffsetY: 54, activeOnSteps: [3]),
      // Reference acute ray θ in Q1
      AlliedGeomLine(x1: 0, y1: 0, x2: p1x, y2: p1y, stepIndex: 1, role: AlliedLayerRole.referenceRay, arrowEnd: true, activeOnSteps: const [1, 4]),
      AlliedGeomLine(x1: p1x, y1: p1y, x2: p1x, y2: 0, stepIndex: 1, role: AlliedLayerRole.guideline, isDashed: true),
      // Target allied angle ray
      AlliedGeomLine(x1: 0, y1: 0, x2: p2x, y2: p2y, stepIndex: 1, role: AlliedLayerRole.alliedRay, arrowEnd: true, activeOnSteps: const [1, 2, 3, 4]),
      AlliedGeomLine(x1: p2x, y1: p2y, x2: p2x, y2: 0, stepIndex: 1, role: AlliedLayerRole.guideline, isDashed: true),
    ];

    final String hTex = '\\textbf{2-Rule Allied Machine: } $identityTex';
    return AlliedAngleResult(
      alliedMode: 0,
      ruleRecallTitle: 'Never Memorise 42 Formulas — Master Just TWO Rules!',
      ruleRecallBody:
      '**Rule 1 (ASTC Sign):** Find the sign of the **ORIGINAL** function in the target quadrant. **Rule 2 (Keep vs. Swap):** Horizontal anchor (**\$180^\\circ, 360^\\circ, 0^\\circ\$**) → **KEEP**; Vertical anchor (**\$90^\\circ, 270^\\circ\$**) → **SWAP** (`sin↔cos`, `tan↔cot`, `sec↔cosec`)!',
      finalAnswersLaTeX: {
        'Proved Identity': '\\mathbf{$identityTex}',
        'Rule 1 (ASTC in Q${anc.targetQuad})': isPos ? '\\mathbf{+} \\; (\\text{Positive})' : '\\mathbf{-} \\; (\\text{Negative})',
        'Rule 2 (${fmt(anc.baseAnchorDeg)}° Anchor)': anc.isVerticalAnchor
            ? '\\mathbf{\\text{SWAP}} \\; ($origName \\to $outName)'
            : '\\mathbf{\\text{KEEP}} \\; ($origName)',
        'Live Check (θ=${fmt(testTheta)}°)': '\\mathbf{${fmt4(lhsVal)}} \\; \\checkmark',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\mathbf{$identityTex} \\quad (\\text{Check at } ${fmt(testTheta)}^\\circ: ${fmt4(lhsVal)} = ${fmt4(rhsVal)} \\; \\checkmark)',
      ]),
      steps: steps,
      canvasData: AlliedCanvasData(
        totalSteps: steps.length,
        highlightQuadrants: [anc.targetQuad],
        fills: [
          AlliedFilledRegion(vertices: [(x: 0, y: 0), (x: p1x, y: 0), (x: p1x, y: p1y)], stepIndex: 1, role: AlliedLayerRole.referenceRay),
          AlliedFilledRegion(vertices: [(x: 0, y: 0), (x: p2x, y: 0), (x: p2x, y: p2y)], stepIndex: 1, role: AlliedLayerRole.alliedRay, activeOnSteps: const [2, 3]),
        ],
        points: [
          const AlliedGeomPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: -12, labelDy: 14),
          AlliedGeomPoint(x: p1x, y: p1y, label: 'θ=${fmt(testTheta)}°', stepIndex: 1, labelDx: 24, labelDy: -10),
          AlliedGeomPoint(x: p2x, y: p2y, label: '${fmt(alliedTestDeg)}°', stepIndex: 1, labelDx: p2x >= 0 ? 22 : -22, labelDy: p2y >= 0 ? -14 : 14, isHighlight: true),
        ],
        lines: lines,
        spirals: [
          AlliedGeomSpiral(
            startRadius: 0.24,
            endRadius: 0.40,
            totalSweepDeg: alliedTestDeg,
            stepIndex: 1,
            role: AlliedLayerRole.angleArc,
            label: anc.label,
            activeOnSteps: const [1, 2],
          ),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{Q${anc.targetQuad} Sign } ($signStr) \\; + \\; \\text{${anc.isVerticalAnchor ? "Vertical SWAP" : "Horizontal KEEP"}} \\implies $signedOutTex',
        card1Title: 'Rule 1: Sign',
        card1LaTeX: '\\mathbf{$signStr} \\; (\\text{Q${anc.targetQuad}})',
        card2Title: 'Rule 2: Axis',
        card2LaTeX: anc.isVerticalAnchor ? '\\mathbf{\\text{SWAP}}' : '\\mathbf{\\text{KEEP}}',
        card3Title: 'Identity',
        card3LaTeX: '\\mathbf{$signedOutTex}',
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$identityTex} \\quad (\\text{4-d.p. Check: } ${fmt4(lhsVal)} \\; \\checkmark)',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: DUAL-PATH MULTI-TURN & GENERAL EVALUATOR (Ex. 16.2 #1 & #4)
  // Shows BOTH Horizontal (180°/360° KEEP) AND Vertical (90°/270° SWAP) paths!
  // ===========================================================================
  static AlliedAngleResult _solveDualPathEvaluator({
    required int fnIndex, // 0=sin, 1=cos, 2=tan
    required String angleRaw,
  }) {
    final double theta = _parseNumber(angleRaw, 'Angle θ (°)', allowZero: true);
    if (theta < -1080 || theta > 1080) {
      throw const FormatException('Please keep angles between −1080° and +1080°.');
    }

    final int turns = (theta / 360.0).floor();
    double p = theta - turns * 360.0;
    if ((p - 360.0).abs() < 1e-7 || p.abs() < 1e-7) p = 0.0;

    final bool isBoundary = (p % 90.0).abs() < 1e-6;
    final String origTex = fnLaTeX[fnIndex];
    final int coIdx = _coFnIndex(fnIndex);
    final String coTex = fnLaTeX[coIdx];

    if (isBoundary) {
      final bool isUndef = fnIndex == 2 && ((p - 90.0).abs() < 1e-6 || (p - 270.0).abs() < 1e-6);
      final double val = isUndef ? 0.0 : _evalFnDeg(fnIndex, p);
      final String valStr = isUndef ? '\\infty \\; (\\text{Undefined})' : fmt4(val);
      final List<AlliedAngleStep> steps = [
        AlliedAngleStep(
          stepNumber: 1,
          ruleUsed: 'Coterminal Boundary Angle',
          title: 'Step 1: Reduce \$${fmt(theta)}^\\circ\$ to Axis Boundary \$${fmt(p)}^\\circ\$ → \$$valStr\$!',
          description: '• **\$${fmt(theta)}^\\circ\$** lands directly on the **\$${fmt(p)}^\\circ\$** axis boundary: **\$$origTex(${fmt(theta)}^\\circ) = $origTex(${fmt(p)}^\\circ) = \\mathbf{$valStr}\$**!',
          mathLinesLaTeX: ['$origTex(${fmt(theta)}^\\circ) = \\mathbf{$valStr}'],
          isRuleRecall: true,
        ),
      ];
      final String hTex = '\\textbf{Boundary Angle: } $origTex(${fmt(theta)}^\\circ) = $valStr';
      return AlliedAngleResult(
        alliedMode: 1,
        ruleRecallTitle: 'Axis Boundary Angle (0°, 90°, 180°, 270°)',
        ruleRecallBody: 'Multiples of **\$90^\\circ\$** sit directly on the Cartesian axes.',
        finalAnswersLaTeX: {'Exact Value': '\\mathbf{$valStr}'},
        workingsLaTeX: _buildProtocol(hTex, steps, ['$origTex(${fmt(theta)}^\\circ) = \\mathbf{$valStr}']),
        steps: steps,
        canvasData: AlliedCanvasData(
          totalSteps: 1,
          points: [
            const AlliedGeomPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: -12, labelDy: 14),
            AlliedGeomPoint(x: math.cos(_degToRad(p)), y: math.sin(_degToRad(p)), label: '${fmt(p)}°', stepIndex: 1, labelDx: 16, labelDy: -12, isHighlight: true),
          ],
          lines: [
            AlliedGeomLine(x1: 0, y1: 0, x2: math.cos(_degToRad(p)), y2: math.sin(_degToRad(p)), stepIndex: 1, role: AlliedLayerRole.alliedRay, arrowEnd: true),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\theta_p = ${fmt(p)}^\\circ',
          card1Title: 'Principal',
          card1LaTeX: '${fmt(p)}^\\circ',
          card2Title: 'Location',
          card2LaTeX: '\\text{Axis}',
          card3Title: 'Value',
          card3LaTeX: '\\mathbf{$valStr}',
          bottomSummaryLaTeX: '$origTex(${fmt(theta)}^\\circ) = \\mathbf{$valStr}',
        ),
      );
    }

    final int q = p < 90 ? 1 : (p < 180 ? 2 : (p < 270 ? 3 : 4));
    final bool isPos = _isOriginalPositiveInQuad(fnIndex, q);
    final String signStr = isPos ? '+' : '-';

    // Horizontal (KEEP) decomposition: relative to 0°/180°/360°
    late double horizAcute;
    late String horizExprTex;
    // Vertical (SWAP) decomposition: relative to 90°/270°
    late double vertAcute;
    late String vertExprTex;

    if (q == 1) {
      horizAcute = p;
      horizExprTex = '${fmt(p)}^\\circ';
      vertAcute = 90.0 - p;
      vertExprTex = '90^\\circ - ${fmt(vertAcute)}^\\circ';
    } else if (q == 2) {
      horizAcute = 180.0 - p;
      horizExprTex = '180^\\circ - ${fmt(horizAcute)}^\\circ';
      vertAcute = p - 90.0;
      vertExprTex = '90^\\circ + ${fmt(vertAcute)}^\\circ';
    } else if (q == 3) {
      horizAcute = p - 180.0;
      horizExprTex = '180^\\circ + ${fmt(horizAcute)}^\\circ';
      vertAcute = 270.0 - p;
      vertExprTex = '270^\\circ - ${fmt(vertAcute)}^\\circ';
    } else {
      horizAcute = 360.0 - p;
      horizExprTex = '360^\\circ - ${fmt(horizAcute)}^\\circ';
      vertAcute = p - 270.0;
      vertExprTex = '270^\\circ + ${fmt(vertAcute)}^\\circ';
    }

    final double exactVal = _evalFnDeg(fnIndex, p);
    final String horizFormTex = '$signStr$origTex(${fmt(horizAcute)}^\\circ)';
    final String vertFormTex = '$signStr$coTex(${fmt(vertAcute)}^\\circ)';

    final List<AlliedAngleStep> steps = [
      AlliedAngleStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Strip Full 360° Turns & Locate Quadrant',
        title: turns != 0
            ? 'Step 1: Strip $turns Full \$360^\\circ\$ Turn(s) → Principal Angle \$\\theta_p = ${fmt(p)}^\\circ\$ (**Q$q**)'
            : 'Step 1: Locate \$${fmt(p)}^\\circ\$ in **${_astcDesc(q)}**!',
        description: turns != 0
            ? '• **\$${fmt(theta)}^\\circ ${turns > 0 ? "- $turns(360^\\circ)" : "+ ${-turns}(360^\\circ)"} = \\mathbf{${fmt(p)}^\\circ}\$** (**${_astcDesc(q)}**).\n'
            '• Because **\$\\text{${fnNames[fnIndex]}}\$** in Q$q is **${isPos ? "POSITIVE (+)" : "NEGATIVE (−)"}**, BOTH allied paths below carry the **$signStr** sign!'
            : '• **\$${fmt(p)}^\\circ\$** sits in **${_astcDesc(q)}**, so **\$\\text{${fnNames[fnIndex]}}\$** is **${isPos ? "POSITIVE (+)" : "NEGATIVE (−)"}**!',
        mathLinesLaTeX: [
          if (turns != 0) '$origTex(${fmt(theta)}^\\circ) = $origTex(${fmt(p)}^\\circ)',
          '\\text{Quadrant: Q$q} \\implies \\text{Sign of } $origTex = \\mathbf{$signStr}',
        ],
        isRuleRecall: true,
      ),
      AlliedAngleStep(
        stepNumber: 2,
        ruleUsed: 'Path A — Horizontal Anchor (KEEP Same Function!)',
        title: 'Step 2 (Path A — Horizontal KEEP): Write \$${fmt(p)}^\\circ = $horizExprTex\$ → \$$horizFormTex = ${fmt4(exactVal)}\$!',
        description:
        '• Using the horizontal x-axis anchor keeps **\$\\text{${fnNames[fnIndex]}}\$** unchanged:\n'
            '• **\$$origTex(${fmt(p)}^\\circ) = $origTex($horizExprTex) = $horizFormTex = \\mathbf{${fmt4(exactVal)}}\$**!',
        mathLinesLaTeX: ['$origTex($horizExprTex) = $horizFormTex = \\mathbf{${fmt4(exactVal)}}'],
      ),
      AlliedAngleStep(
        stepNumber: 3,
        ruleUsed: 'Path B — Vertical Anchor (SWAP to Co-Function!)',
        title: 'Step 3 (Path B — Vertical SWAP): Write \$${fmt(p)}^\\circ = $vertExprTex\$ → \$$vertFormTex = ${fmt4(exactVal)}\$!',
        description:
        '• Using the vertical y-axis anchor (**\$90^\\circ / 270^\\circ\$**) swaps **\$\\text{${fnNames[fnIndex]}} \\to \\text{${fnNames[coIdx]}}\$** (still using Q$q sign **$signStr**!):\n'
            '• **\$$origTex(${fmt(p)}^\\circ) = $origTex($vertExprTex) = $vertFormTex = \\mathbf{${fmt4(exactVal)}}\$** ✓ — notice BOTH paths give the exact same 4-d.p. answer!',
        mathLinesLaTeX: [
          '$origTex($vertExprTex) = $vertFormTex = \\mathbf{${fmt4(exactVal)}} \\; \\checkmark',
        ],
      ),
    ];

    final double pRad = _degToRad(p);
    final double px = math.cos(pRad), py = math.sin(pRad);
    final String hTex = '\\textbf{Dual-Path Allied Evaluator: } $origTex(${fmt(theta)}^\\circ) = ${fmt4(exactVal)}';

    return AlliedAngleResult(
      alliedMode: 1,
      ruleRecallTitle: 'Two Allied Paths, ONE Exact Answer (Horizontal KEEP = Vertical SWAP!)',
      ruleRecallBody:
      'Every non-axis angle can be reduced from the **x-axis (KEEP)** OR from the **y-axis (SWAP)** — and both ALWAYS match to 4 decimal places!',
      finalAnswersLaTeX: {
        'Path A (Horizontal KEEP)': '$horizFormTex = \\mathbf{${fmt4(exactVal)}}',
        'Path B (Vertical SWAP)': '$vertFormTex = \\mathbf{${fmt4(exactVal)}}',
        'Final 4-d.p. Value': '\\mathbf{${fmt4(exactVal)}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '$origTex(${fmt(theta)}^\\circ) = $horizFormTex = $vertFormTex = \\mathbf{${fmt4(exactVal)}}',
      ]),
      steps: steps,
      canvasData: AlliedCanvasData(
        totalSteps: steps.length,
        highlightQuadrants: [q],
        fills: [
          AlliedFilledRegion(vertices: [(x: 0, y: 0), (x: px, y: 0), (x: px, y: py)], stepIndex: 2, role: AlliedLayerRole.referenceRay),
        ],
        points: [
          const AlliedGeomPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: -12, labelDy: 14),
          AlliedGeomPoint(x: px, y: py, label: 'P (${fmt(p)}°)', stepIndex: 1, labelDx: px >= 0 ? 24 : -24, labelDy: py >= 0 ? -14 : 14, isHighlight: true),
        ],
        lines: [
          AlliedGeomLine(x1: 0, y1: 0, x2: px, y2: py, stepIndex: 1, role: AlliedLayerRole.alliedRay, arrowEnd: true),
          AlliedGeomLine(x1: px, y1: py, x2: px, y2: 0, stepIndex: 2, role: AlliedLayerRole.guideline, isDashed: true, activeOnSteps: const [2]),
          AlliedGeomLine(x1: px, y1: py, x2: 0, y2: py, stepIndex: 3, role: AlliedLayerRole.anchorAxis, isDashed: true, activeOnSteps: const [3]),
        ],
        spirals: [
          AlliedGeomSpiral(
            startRadius: 0.20,
            endRadius: theta.abs() > 360 ? 0.56 : 0.38,
            totalSweepDeg: theta,
            stepIndex: 1,
            role: AlliedLayerRole.angleArc,
            label: '${fmt(theta)}°',
            activeOnSteps: const [1],
          ),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '$horizFormTex = $vertFormTex = ${fmt4(exactVal)}',
        card1Title: 'Horizontal KEEP',
        card1LaTeX: horizFormTex,
        card2Title: 'Vertical SWAP',
        card2LaTeX: vertFormTex,
        card3Title: '4-d.p. Value',
        card3LaTeX: '\\mathbf{${fmt4(exactVal)}}',
        bottomSummaryLaTeX: '$origTex(${fmt(theta)}^\\circ) = \\mathbf{${fmt4(exactVal)}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: LINEAR TRIG EQUATION SOLVER IN 0° ≤ θ ≤ 360° (Ex. 16.2 #2, #3, #5–#8)
  // ===========================================================================
  static AlliedAngleResult _solveTrigEquation360({
    required int eqVariant, // 0=Single a*fn(θ)+b=c, 1=Homogeneous a*sin=b*cos, 2=Co-Function sin θ=cos β
    required int fnIndex, // 0=sin, 1=cos, 2=tan
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final List<AlliedAngleStep> steps = [];
    late int targetFn; // 0=sin, 1=cos, 2=tan
    late double rhsRatio;
    late String eqHeaderTex;

    if (eqVariant == 0) {
      // a * fn(θ) + b = c
      targetFn = fnIndex.clamp(0, 2);
      final double a = _parseNumber(p1Raw, 'Coefficient a', allowZero: false);
      final double b = _parseNumber(p2Raw, 'Constant b', allowZero: true);
      final double c = _parseNumber(p3Raw, 'Right-Hand Side c', allowZero: true);
      final double rhsNum = c - b;
      rhsRatio = rhsNum / a;
      final String fTex = fnLaTeX[targetFn];
      final String lhsTerm = (a - 1.0).abs() < 1e-9
          ? '$fTex\\theta'
          : ((a + 1.0).abs() < 1e-9 ? '-$fTex\\theta' : '${fmt(a)}$fTex\\theta');
      final String lhsFull = b.abs() < 1e-9
          ? lhsTerm
          : (b > 0 ? '$lhsTerm + ${fmt(b)}' : '$lhsTerm - ${fmt(b.abs())}');
      eqHeaderTex = '$lhsFull = ${fmt(c)}';

      // Exact reduced fraction if clean integers!
      String exactRatioStr = fmt4(rhsRatio);
      if ((rhsNum - rhsNum.roundToDouble()).abs() < 1e-6 &&
          (a - a.roundToDouble()).abs() < 1e-6) {
        int rn = rhsNum.round(), rd = a.round();
        if (rd < 0) {
          rn = -rn;
          rd = -rd;
        }
        final int g = _gcd(rn, rd);
        rn ~/= g;
        rd ~/= g;
        if (rd > 1) {
          exactRatioStr =
          '${rn < 0 ? "-" : ""}\\frac{${rn.abs()}}{$rd} = ${fmt4(rhsRatio)}';
        }
      }

      steps.add(AlliedAngleStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Isolate the Trigonometric Ratio First!',
        title: 'Step 1: Rearrange \$$eqHeaderTex\$ to Isolate \$$fTex\\theta = ${fmt4(rhsRatio)}\$!',
        description:
        '• ${b.abs() > 1e-9 ? 'Move **\$${fmt(b)}\$** to the right side: **\$$lhsTerm = ${fmt(c)} ${b > 0 ? "- ${fmt(b)}" : "+ ${fmt(b.abs())}"} = ${fmt(rhsNum)}\$**.\n• ' : ''}'
            '${(a - 1.0).abs() > 1e-9 ? 'Divide both sides by **\$${fmt(a)}\$**: ' : ''}'
            '**\$$fTex\\theta = $exactRatioStr\$**!',
        mathLinesLaTeX: ['$fTex\\theta = \\mathbf{$exactRatioStr}'],
        isRuleRecall: true,
      ));
    } else if (eqVariant == 1) {
      // Homogeneous: a sin θ = b cos θ -> divide both sides by cos θ -> tan θ = b / a! (Ex. 16.2 #7!)
      targetFn = 2; // tan
      final double a = _parseNumber(p1Raw, 'Coefficient a of sin θ', allowZero: false);
      final double b = _parseNumber(p2Raw, 'Coefficient b of cos θ', allowZero: false);
      rhsRatio = b / a;
      final String aStr = (a - 1.0).abs() < 1e-9 ? '' : fmt(a);
      final String bStr = (b - 1.0).abs() < 1e-9 ? '' : fmt(b);
      eqHeaderTex = '$aStr\\sin\\theta = $bStr\\cos\\theta';

      steps.add(AlliedAngleStep(
        stepNumber: 1,
        ruleUsed: 'Divide Both Sides by cos θ (cos θ ≠ 0) → Convert to tan θ!',
        title: 'Step 1: Divide Both Sides of \$$eqHeaderTex\$ by \$\\cos\\theta\$ → \$\\tan\\theta = ${fmt4(rhsRatio)}\$!',
        description:
        '• Check **\$\\cos\\theta = 0\$** first: if **\$\\cos\\theta = 0\$**, then **\$\\sin\\theta = \\pm 1 \\neq 0\$**, so **\$\\cos\\theta = 0\$** is NOT a solution — safe to divide both sides by **\$\\cos\\theta\$**!\n'
            '• Using **\$\\frac{\\sin\\theta}{\\cos\\theta} = \\tan\\theta\$**: **\$${fmt(a)}\\tan\\theta = ${fmt(b)} \\implies \\tan\\theta = \\frac{${fmt(b)}}{${fmt(a)}} = \\mathbf{${fmt4(rhsRatio)}}\$**!',
        mathLinesLaTeX: [
          '\\frac{${fmt(a)}\\sin\\theta}{\\cos\\theta} = ${fmt(b)} \\implies ${fmt(a)}\\tan\\theta = ${fmt(b)}',
          '\\tan\\theta = \\frac{${fmt(b)}}{${fmt(a)}} = \\mathbf{${fmt4(rhsRatio)}}',
        ],
        isRuleRecall: true,
      ));
    } else {
      // Variant 2: Co-Function Constant Eq — sin θ = cos β (Ex. 16.2 #6a: sin θ = cos 60°!) OR cos θ = sin β
      targetFn = fnIndex == 1 ? 1 : 0; // 0: sin θ = cos β, 1: cos θ = sin β
      final double beta = _parseNumber(p1Raw, 'Known Angle β (°)', allowZero: true);
      final String lTex = targetFn == 0 ? '\\sin' : '\\cos';
      final String rTex = targetFn == 0 ? '\\cos' : '\\sin';
      rhsRatio = targetFn == 0 ? math.cos(_degToRad(beta)) : math.sin(_degToRad(beta));
      eqHeaderTex = '$lTex\\theta = $rTex(${fmt(beta)}^\\circ)';

      steps.add(AlliedAngleStep(
        stepNumber: 1,
        ruleUsed: 'Evaluate Known Co-Function Side ($rTex ${fmt(beta)}°)',
        title: 'Step 1: Evaluate \$\\text{RHS} = $rTex(${fmt(beta)}^\\circ) = ${fmt4(rhsRatio)}\$!',
        description:
        '• Look up (or use special-angle triangle for) **\$$rTex(${fmt(beta)}^\\circ) = \\mathbf{${fmt4(rhsRatio)}}\$**.\n'
            '• Now solve **\$$lTex\\theta = ${fmt4(rhsRatio)}\$** for ALL angles in **\$0^\\circ \\le \\theta \\le 360^\\circ\$**!',
        mathLinesLaTeX: ['$lTex\\theta = $rTex(${fmt(beta)}^\\circ) = \\mathbf{${fmt4(rhsRatio)}}'],
        isRuleRecall: true,
      ));
    }

    // Domain guardrail for sin and cos!
    if ((targetFn == 0 || targetFn == 1) && rhsRatio.abs() > 1.0 + 1e-9) {
      throw FormatException(
        'No Real Solution! ${fnNames[targetFn]} θ = ${fmt4(rhsRatio)} lies outside [−1, +1] — sine and cosine can NEVER exceed 1 or drop below −1!',
      );
    }

    final String fTex = fnLaTeX[targetFn];
    final double absVal = rhsRatio.abs();
    final List<double> solutions = [];
    final List<int> solQuads = [];

    if (rhsRatio.abs() < 1e-9) {
      // Exact zero boundary solutions!
      if (targetFn == 0 || targetFn == 2) {
        solutions.addAll([0.0, 180.0, 360.0]);
      } else {
        solutions.addAll([90.0, 270.0]);
      }
      steps.add(AlliedAngleStep(
        stepNumber: 2,
        ruleUsed: 'Axis Boundary Zeros in [0°, 360°]',
        title: 'Step 2: Read All Axis Zeros of \$$fTex\\theta = 0\$ in \$0^\\circ \\le \\theta \\le 360^\\circ\$!',
        description: '• Exact boundary solutions: **\$\\theta = ${solutions.map((s) => "${fmt(s)}^\\circ").join(", \\; ")}\$**!',
        mathLinesLaTeX: ['\\theta = ${solutions.map((s) => "\\mathbf{${fmt(s)}^\\circ}").join(", \\; ")}'],
      ));
    } else if ((targetFn == 0 || targetFn == 1) && (absVal - 1.0).abs() < 1e-9) {
      final double sol = targetFn == 0
          ? (rhsRatio > 0 ? 90.0 : 270.0)
          : (rhsRatio > 0 ? 0.0 : 180.0);
      solutions.add(sol);
      if (targetFn == 1 && rhsRatio > 0) solutions.add(360.0);
      steps.add(AlliedAngleStep(
        stepNumber: 2,
        ruleUsed: 'Axis Boundary Extremum (±1)',
        title: 'Step 2: Locate Exact Axis Solution(s) Where \$$fTex\\theta = ${rhsRatio > 0 ? "+1" : "-1"}\$!',
        description: '• Exact solution(s): **\$\\theta = ${solutions.map((s) => "${fmt(s)}^\\circ").join(", \\; ")}\$**!',
        mathLinesLaTeX: ['\\theta = ${solutions.map((s) => "\\mathbf{${fmt(s)}^\\circ}").join(", \\; ")}'],
      ));
    } else {
      final double alphaDeg = targetFn == 0
          ? _radToDeg(math.asin(absVal))
          : (targetFn == 1
          ? _radToDeg(math.acos(absVal))
          : _radToDeg(math.atan(absVal)));
      final bool isNeg = rhsRatio < 0;

      if (targetFn == 0) {
        solQuads.addAll(isNeg ? [3, 4] : [1, 2]);
      } else if (targetFn == 1) {
        solQuads.addAll(isNeg ? [2, 3] : [1, 4]);
      } else {
        solQuads.addAll(isNeg ? [2, 4] : [1, 3]);
      }

      for (final int q in solQuads) {
        if (q == 1) solutions.add(alphaDeg);
        if (q == 2) solutions.add(180.0 - alphaDeg);
        if (q == 3) solutions.add(180.0 + alphaDeg);
        if (q == 4) solutions.add(360.0 - alphaDeg);
      }

      final String qFormula1 = solQuads[0] == 1
          ? '\\theta_1 = \\alpha = \\mathbf{${fmt(solutions[0], maxDec: 1)}^\\circ}'
          : (solQuads[0] == 2
          ? '\\theta_1 = 180^\\circ - ${fmt(alphaDeg, maxDec: 2)}^\\circ = \\mathbf{${fmt(solutions[0], maxDec: 1)}^\\circ}'
          : '\\theta_1 = 180^\\circ + ${fmt(alphaDeg, maxDec: 2)}^\\circ = \\mathbf{${fmt(solutions[0], maxDec: 1)}^\\circ}');
      final String qFormula2 = solQuads[1] == 2
          ? '\\theta_2 = 180^\\circ - ${fmt(alphaDeg, maxDec: 2)}^\\circ = \\mathbf{${fmt(solutions[1], maxDec: 1)}^\\circ}'
          : (solQuads[1] == 3
          ? '\\theta_2 = 180^\\circ + ${fmt(alphaDeg, maxDec: 2)}^\\circ = \\mathbf{${fmt(solutions[1], maxDec: 1)}^\\circ}'
          : '\\theta_2 = 360^\\circ - ${fmt(alphaDeg, maxDec: 2)}^\\circ = \\mathbf{${fmt(solutions[1], maxDec: 1)}^\\circ}');

      steps.add(AlliedAngleStep(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Find Related Acute Angle α (Ignore Minus Sign First!)',
        title: 'Step 2: Take Inverse of Positive Magnitude \$|${fmt4(rhsRatio)}|\$ → Acute \$\\alpha = ${fmt(alphaDeg, maxDec: 2)}^\\circ\$!',
        description:
        '• Always take the inverse of the **POSITIVE magnitude** first so you get a clean acute angle: **\$\\alpha = $fTex^{-1}(${fmt4(absVal)}) = \\mathbf{${fmt(alphaDeg, maxDec: 2)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\alpha = $fTex^{-1}(${fmt4(absVal)}) = \\mathbf{${fmt(alphaDeg, maxDec: 2)}^\\circ}'],
      ));

      steps.add(AlliedAngleStep(
        stepNumber: 3,
        ruleUsed: 'Step 3 — Pick BOTH Valid ASTC Quadrants (Q${solQuads[0]} & Q${solQuads[1]}) & Verify!',
        title: 'Step 3: Apply ASTC (${isNeg ? "NEGATIVE" : "POSITIVE"} in Q${solQuads[0]} & Q${solQuads[1]}) → \$\\theta = ${fmt(solutions[0], maxDec: 1)}^\\circ\$ and \$${fmt(solutions[1], maxDec: 1)}^\\circ\$!',
        description:
        '• Because **\$$fTex\\theta\$** is **${isNeg ? "negative" : "positive"}**, solutions live in **Q${solQuads[0]}** and **Q${solQuads[1]}**:\n'
            '  – **Q${solQuads[0]}:** **\$$qFormula1\$** *(4-d.p. check: **\$$fTex(${fmt(solutions[0], maxDec: 1)}^\\circ) = ${fmt4(_evalFnDeg(targetFn, solutions[0]))}\$** ✓)*\n'
            '  – **Q${solQuads[1]}:** **\$$qFormula2\$** *(4-d.p. check: **\$$fTex(${fmt(solutions[1], maxDec: 1)}^\\circ) = ${fmt4(_evalFnDeg(targetFn, solutions[1]))}\$** ✓)*',
        mathLinesLaTeX: [
          qFormula1,
          qFormula2,
          '\\therefore \\; \\theta = \\mathbf{${fmt(solutions[0], maxDec: 1)}^\\circ} \\quad \\text{or} \\quad \\mathbf{${fmt(solutions[1], maxDec: 1)}^\\circ}',
        ],
      ));
    }

    // Build Unit Circle plotting BOTH solution rays!
    final List<AlliedGeomPoint> pts = [
      const AlliedGeomPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: -12, labelDy: 14),
    ];
    final List<AlliedGeomLine> lines = [];
    final List<AlliedGeomSpiral> spirals = [];

    for (int i = 0; i < math.min(solutions.length, 2); i++) {
      final double deg = solutions[i];
      final double r = _degToRad(deg);
      final double px = math.cos(r), py = math.sin(r);
      final AlliedLayerRole role =
      i == 0 ? AlliedLayerRole.alliedRay : AlliedLayerRole.secondRay;
      lines.add(AlliedGeomLine(x1: 0, y1: 0, x2: px, y2: py, stepIndex: math.min(steps.length, 3), role: role, arrowEnd: true, activeOnSteps: [steps.length]));
      lines.add(AlliedGeomLine(x1: px, y1: py, x2: px, y2: 0, stepIndex: math.min(steps.length, 3), role: AlliedLayerRole.guideline, isDashed: true));
      pts.add(AlliedGeomPoint(
        x: px,
        y: py,
        label: 'θ${i + 1}=${fmt(deg, maxDec: 1)}°',
        stepIndex: math.min(steps.length, 3),
        labelDx: px >= 0 ? 28 : -28,
        labelDy: py >= 0 ? -14 : 16,
        isHighlight: true,
      ));
      spirals.add(AlliedGeomSpiral(
        startRadius: 0.20 + i * 0.14,
        endRadius: 0.28 + i * 0.14,
        totalSweepDeg: deg,
        stepIndex: math.min(steps.length, 3),
        role: i == 0 ? AlliedLayerRole.angleArc : AlliedLayerRole.secondRay,
      ));
    }

    final String solJoin = solutions.map((s) => '${fmt(s, maxDec: 1)}^\\circ').join(', \\; ');
    final String hTex = '\\textbf{Solve (0° ≤ θ ≤ 360°): } $eqHeaderTex';
    return AlliedAngleResult(
      alliedMode: 2,
      ruleRecallTitle: 'Universal 0°–360° Trig Equation Recipe: Isolate → Positive α → TWO ASTC Quadrants!',
      ruleRecallBody:
      'Never stop after pressing `sin⁻¹` / `cos⁻¹` / `tan⁻¹`! Every trig equation in **\$0^\\circ \\le \\theta \\le 360^\\circ\$** has **TWO quadrant solutions** determined by ASTC!',
      finalAnswersLaTeX: {
        'Isolated Ratio': '$fTex\\theta = ${fmt4(rhsRatio)}',
        'Valid Quadrants': solQuads.isEmpty ? '\\text{Axis Boundary}' : '\\mathbf{${solQuads.map((q) => "Q$q").join(" \\& ")}}',
        'Solutions (1 d.p.)': '\\mathbf{\\theta = $solJoin}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{\\theta = $solJoin}']),
      steps: steps,
      canvasData: AlliedCanvasData(
        totalSteps: steps.length,
        highlightQuadrants: solQuads,
        points: pts,
        lines: lines,
        spirals: spirals,
        headerLaTeX: hTex,
        subHeaderLaTeX: '$fTex\\theta = ${fmt4(rhsRatio)} \\implies \\theta = $solJoin',
        card1Title: 'Isolated Ratio',
        card1LaTeX: fmt4(rhsRatio),
        card2Title: 'Quadrants',
        card2LaTeX: solQuads.isEmpty ? '\\text{Axis}' : solQuads.map((q) => 'Q$q').join(', \\; '),
        card3Title: 'Solutions θ',
        card3LaTeX: '\\mathbf{$solJoin}',
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\theta = $solJoin} \\quad (0^\\circ \\le \\theta \\le 360^\\circ)',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: INTERACTIVE 4-QUADRANT ALLIED-ANGLE REFERENCE MATRIX (ALL 42+!)
  // ===========================================================================
  static AlliedAngleResult _solveReferenceMatrix({required int matrixQuad}) {
    final int q = matrixQuad.clamp(0, 3) + 1; // 1..4
    late List<int> quadAnchors;
    if (q == 1) {
      quadAnchors = const [0, 7]; // 90°-θ, 360°+θ
    } else if (q == 2) {
      quadAnchors = const [1, 2]; // 90°+θ, 180°-θ
    } else if (q == 3) {
      quadAnchors = const [3, 4]; // 180°+θ, 270°-θ
    } else {
      quadAnchors = const [5, 6, 8]; // 270°+θ, 360°-θ, -θ
    }

    final List<String> headers = [
      for (final aIdx in quadAnchors) anchors[aIdx].label,
    ];
    final List<AlliedMatrixRow> rows = [];

    for (int f = 0; f < 6; f++) {
      final List<({int anchorIndex, String exprLaTeX, String resultLaTeX})> cells = [];
      for (final aIdx in quadAnchors) {
        final anc = anchors[aIdx];
        final bool isPos = _isOriginalPositiveInQuad(f, anc.targetQuad);
        final int outIdx = anc.isVerticalAnchor ? _coFnIndex(f) : f;
        final String sign = isPos ? '+' : '-';
        cells.add((
        anchorIndex: aIdx,
        exprLaTeX: '${fnLaTeX[f]}(${anc.argLaTeX})',
        resultLaTeX: '$sign${fnLaTeX[outIdx]}\\theta',
        ));
      }
      rows.add(AlliedMatrixRow(
        fnIndex: f,
        fnLabel: fnNames[f],
        cells: cells,
      ));
    }

    // Build a live spotlight on the first identity of this quadrant!
    final AlliedAngleResult spotlight = _solveAlliedMachine(
      fnIndex: 0,
      anchorIndex: quadAnchors.first,
      testThetaRaw: '25',
    );

    return AlliedAngleResult(
      alliedMode: 3,
      matrixQuad: matrixQuad,
      ruleRecallTitle: 'Quadrant $q Allied-Angle Reference Matrix — Tap ANY Cell to Prove It Live!',
      ruleRecallBody:
      'In **${_astcDesc(q)}**, every horizontal anchor (**180°/360°/0°**) **KEEPS** the function while every vertical anchor (**90°/270°**) **SWAPS** to its co-function!',
      matrixHeaders: headers,
      matrixRows: rows,
      finalAnswersLaTeX: spotlight.finalAnswersLaTeX,
      workingsLaTeX: spotlight.workingsLaTeX,
      steps: spotlight.steps,
      canvasData: spotlight.canvasData,
    );
  }
}