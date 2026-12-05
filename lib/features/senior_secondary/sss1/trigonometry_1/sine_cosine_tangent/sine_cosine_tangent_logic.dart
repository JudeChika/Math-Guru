import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'sine_cosine_tangent_models.dart';

class SineCosineTangentLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC SINE, COSINE & TANGENT PRESETS (Zero page references)
  // ===========================================================================
  static const List<TrigRatioPreset> examPresets = [
    // Mode 0: SOH-CAH-TOA Labeller & Similarity Explorer
    TrigRatioPreset(
      chipLabel: "SOH-CAH-TOA Labeller: 6–8–10 cm (Ref ∠B)",
      sctMode: 0,
      variant: 0,
      refCorner: 0,
      p1: "6",
      p2: "8",
      p3: "10",
    ),
    TrigRatioPreset(
      chipLabel: "Swap Reference Corner!: 6–8–10 cm (Ref ∠C)",
      sctMode: 0,
      variant: 0,
      refCorner: 1,
      p1: "6",
      p2: "8",
      p3: "10",
    ),
    TrigRatioPreset(
      chipLabel: "Similarity Scale Demo: Nested △ABP, △ACQ, △ADR, △AES",
      sctMode: 0,
      variant: 1,
      p1: "3",
      p2: "2.8",
    ),

    // Mode 1: 4-Figure Trig Table & Obtuse Bridge
    TrigRatioPreset(
      chipLabel: "4-Fig Table (Acute): θ = 41° (sin, cos, tan)",
      sctMode: 1,
      p1: "41",
    ),
    TrigRatioPreset(
      chipLabel: "4-Fig Table (Diff Col!): θ = 81.3° (cos SUBTRACT diff!)",
      sctMode: 1,
      p1: "81.3",
    ),
    TrigRatioPreset(
      chipLabel: "4-Fig Table (Decimal): θ = 22.5°",
      sctMode: 1,
      p1: "22.5",
    ),
    TrigRatioPreset(
      chipLabel: "Obtuse Quadrant II Bridge!: θ = 135° (sin+, cos−, tan−)",
      sctMode: 1,
      p1: "135",
    ),
    TrigRatioPreset(
      chipLabel: "Obtuse Quadrant II Bridge!: θ = 108°",
      sctMode: 1,
      p1: "108",
    ),

    // Mode 2: Inverse Trig Angle Finder
    TrigRatioPreset(
      chipLabel: "Inverse All 3: Value = 0.6000 → sin⁻¹, cos⁻¹, tan⁻¹",
      sctMode: 2,
      variant: 0,
      p1: "0.6000",
    ),
    TrigRatioPreset(
      chipLabel: "Inverse All 3: Value = 0.9910 (Fixes 09910 Typo!)",
      sctMode: 2,
      variant: 0,
      p1: "0.9910",
    ),
    TrigRatioPreset(
      chipLabel: "Cosine → 3rd Angle: cos θ = 0.7 → Find 90° − θ",
      sctMode: 2,
      variant: 2,
      p1: "0.7",
    ),

    // Mode 3: Remaining Acute Angles From Sides (Smallest Angle Rule!)
    TrigRatioPreset(
      chipLabel: "Right Δ Angles: Legs 6 cm, 8 cm, Hyp 10 cm → ∠B, ∠C",
      sctMode: 3,
      p1: "6",
      p2: "8",
      p3: "10",
    ),
    TrigRatioPreset(
      chipLabel: "WAEC Smallest Angle: Legs 5 cm & 8 cm (90° Between) → 32°",
      sctMode: 3,
      p1: "5",
      p2: "8",
    ),
    TrigRatioPreset(
      chipLabel: "Smallest Angle: Adjacent Legs 18 cm & 25 cm → 35.75°",
      sctMode: 3,
      p1: "18",
      p2: "25",
    ),

    // Mode 4: Given One Ratio -> Unlock All Ratios & Evaluate Expressions
    TrigRatioPreset(
      chipLabel: "Given tan x = 1/2 → Evaluate (cos x + sin x)/(2sin x + cos x)",
      sctMode: 4,
      variant: 2,
      exprPreset: 1,
      p1: "1/2",
    ),
    TrigRatioPreset(
      chipLabel: "WAEC Given sin x = 0.6 → Evaluate 2cos x + 3sin x = 3.4",
      sctMode: 4,
      variant: 0,
      exprPreset: 2,
      p1: "0.6",
    ),
    TrigRatioPreset(
      chipLabel: "Given tan θ = 8/15 → (sin θ + cos θ) / [cos θ(1 − cos θ)]",
      sctMode: 4,
      variant: 2,
      exprPreset: 3,
      p1: "8/15",
    ),
    TrigRatioPreset(
      chipLabel: "Given tan θ = 8/15 → (sin θ − 1) / [cos θ(1 − cos θ)]",
      sctMode: 4,
      variant: 2,
      exprPreset: 4,
      p1: "8/15",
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

  /// Formats a trig ratio value to 4 decimal places (WAEC 4-figure table style).
  static String fmt4(double v) {
    if (v.abs() < 1e-9) return '0.0000';
    return v.toStringAsFixed(4);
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

  /// Formats a rational fraction `num/den` in lowest integer terms.
  static String _reducedFracLaTeX(int numVal, int denVal) {
    if (denVal == 0) return '\\text{Undefined}';
    int n = numVal;
    int d = denVal;
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final int g = _gcd(n, d);
    n ~/= g;
    d ~/= g;
    if (d == 1) return '$n';
    if (n < 0) return '-\\frac{${-n}}{$d}';
    return '\\frac{$n}{$d}';
  }

  /// Simplifies `sqrt(n)` into `(outCoeff, rem)` where `sqrt(n) = outCoeff * sqrt(rem)`.
  static ({int coeff, int rem}) _simplifyIntSqrt(int n) {
    int outCoeff = 1;
    int rem = n;
    for (int f = 2; f * f <= rem; f++) {
      while (rem % (f * f) == 0) {
        outCoeff *= f;
        rem ~/= (f * f);
      }
    }
    return (coeff: outCoeff, rem: rem);
  }

  static String _exactSqrtLaTeX(double sqVal) {
    final double root = math.sqrt(sqVal);
    if ((root - root.roundToDouble()).abs() < 1e-9) {
      return root.round().toString();
    }
    if ((sqVal - sqVal.roundToDouble()).abs() < 1e-9) {
      final s = _simplifyIntSqrt(sqVal.round());
      if (s.rem == 1) return '${s.coeff}';
      if (s.coeff == 1) return '\\sqrt{${s.rem}}';
      return '${s.coeff}\\sqrt{${s.rem}}';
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
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|=|≠|≤|≥|²|√|Δ|θ)');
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
    if (s.contains('/')) {
      final parts = s.split('/');
      if (parts.length == 2) {
        final double? a = double.tryParse(parts[0].trim());
        final double? b = double.tryParse(parts[1].trim());
        if (a != null && b != null && a > 0 && b > 0) return a / b;
      }
    }
    final double? v = double.tryParse(s);
    if (v == null || v <= 0) {
      throw FormatException('$name must be a positive number greater than 0.');
    }
    return v;
  }

  /// Parses a positive decimal OR fraction (e.g. `1/2`, `0.6`, `8/15`) into a reduced integer pair `(num, den)`.
  static ({int num, int den, double dec}) _parsePosFraction(
      String raw, String name) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(' ', '')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a positive fraction or decimal for $name.');
    }
    if (s.contains('/')) {
      final parts = s.split('/');
      if (parts.length != 2) {
        throw FormatException('Invalid fraction "$raw" for $name. Use format like 8/15 or 1/2.');
      }
      final double? nD = double.tryParse(parts[0]);
      final double? dD = double.tryParse(parts[1]);
      if (nD == null || dD == null || nD <= 0 || dD <= 0) {
        throw FormatException('$name must have positive numerator and denominator.');
      }
      final int nI = (nD * 1000).round();
      final int dI = (dD * 1000).round();
      final int g = _gcd(nI, dI);
      return (num: nI ~/ g, den: dI ~/ g, dec: nD / dD);
    }
    final double? v = double.tryParse(s);
    if (v == null || v <= 0) {
      throw FormatException('$name must be a positive number (e.g. 0.6 or 8/15).');
    }
    // Convert decimal string to exact reduced integer fraction!
    int scale = 1;
    if (s.contains('.')) {
      final int decPlaces = s.split('.')[1].length.clamp(1, 4);
      for (int i = 0; i < decPlaces; i++) {
        scale *= 10;
      }
    }
    final int nI = (v * scale).round();
    final int g = _gcd(nI, scale);
    return (num: nI ~/ g, den: scale ~/ g, dec: v);
  }

  static double _parseSignedOrZero(String raw, String name) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(',', '').trim();
    if (s.isEmpty) return 0.0;
    final double? v = double.tryParse(s);
    if (v == null) {
      throw FormatException('Please enter a valid number for $name.');
    }
    return v;
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<TrigRatioStep> steps,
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
  static TrigRatioResult solve({
    required int sctMode,
    int variant = 0,
    int refCorner = 0,
    int exprPreset = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    String p5Raw = '',
    String p6Raw = '',
  }) {
    try {
      switch (sctMode) {
        case 0:
          return _solveSohCahToaAndSimilarity(
            variant: variant,
            refCorner: refCorner,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 1:
          return _solveFourFigureTableAndObtuse(p1Raw: p1Raw);
        case 2:
          return _solveInverseTrigFinder(variant: variant, p1Raw: p1Raw);
        case 3:
          return _solveAnglesFromSides(
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 4:
          return _solveGivenRatioExpression(
            variant: variant,
            exprPreset: exprPreset,
            p1Raw: p1Raw,
            p4Raw: p4Raw,
            p5Raw: p5Raw,
            p6Raw: p6Raw,
          );
        default:
          return TrigRatioResult.error(
            sctMode: sctMode,
            variant: variant,
            message: 'Unknown Sine, Cosine & Tangent mode.',
          );
      }
    } catch (e) {
      return TrigRatioResult.error(
        sctMode: sctMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your trigonometry inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: SOH-CAH-TOA SIDE-LABELLER & SIMILARITY EXPLORER (Fig. 15.1 & 15.7)
  // ===========================================================================
  static TrigRatioResult _solveSohCahToaAndSimilarity({
    required int variant,
    required int refCorner,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final List<TrigRatioStep> steps = [];

    if (variant == 1) {
      // Activity 15.1 — Nested Similar Right Triangles (△ABP, △ACQ, △ADR, △AES)
      final double base1 = _parsePos(p1Raw, 'First Base |AB| (cm)');
      final double opp1 = _parsePos(p2Raw, 'First Height |BP| (cm)');
      final double hyp1 = math.sqrt(base1 * base1 + opp1 * opp1);
      final double sinVal = opp1 / hyp1;
      final double cosVal = base1 / hyp1;
      final double tanVal = opp1 / base1;
      final double angDeg = _radToDeg(math.atan2(opp1, base1));

      const List<({String name, String basePt, String topPt, double k})> scales = [
        (name: '△ABP', basePt: 'B', topPt: 'P', k: 1.0),
        (name: '△ACQ', basePt: 'C', topPt: 'Q', k: 1.5),
        (name: '△ADR', basePt: 'D', topPt: 'R', k: 2.0),
        (name: '△AES', basePt: 'E', topPt: 'S', k: 2.5),
      ];

      final List<SimilarTriTableRow> tableRows = [];
      final List<TrigGeomPoint> pts = [
        const TrigGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14, isHighlight: true),
      ];
      final List<TrigGeomLine> lines = [];
      final List<TrigGeomRightAngle> rAngles = [];

      final double maxBase = base1 * 2.5;
      final double maxOpp = opp1 * 2.5;
      lines.add(TrigGeomLine(x1: 0, y1: 0, x2: maxBase, y2: 0, stepIndex: 1, role: TrigLayerRole.adjacentSide, midLabel: 'Base Line AE', labelOffsetY: 16));
      lines.add(TrigGeomLine(x1: 0, y1: 0, x2: maxBase, y2: maxOpp, stepIndex: 1, role: TrigLayerRole.hypotenuseSide, midLabel: 'Hypotenuse AS'));

      for (int i = 0; i < scales.length; i++) {
        final sc = scales[i];
        final double b = base1 * sc.k;
        final double o = opp1 * sc.k;
        final double h = hyp1 * sc.k;
        final int stIdx = i == 0 ? 1 : 2;

        tableRows.add(SimilarTriTableRow(
          triangleName: sc.name,
          baseAdj: '${fmt(b)} cm',
          oppHeight: '${fmt(o)} cm',
          hypLength: '${fmt(h)} cm',
          sinVal: fmt4(o / h),
          cosVal: fmt4(b / h),
          tanVal: fmt4(o / b),
          stepIndex: stIdx,
        ));

        pts.add(TrigGeomPoint(x: b, y: 0, label: sc.basePt, stepIndex: stIdx, labelDx: 0, labelDy: 16));
        pts.add(TrigGeomPoint(x: b, y: o, label: sc.topPt, stepIndex: stIdx, labelDx: -10, labelDy: -14));
        lines.add(TrigGeomLine(
          x1: b,
          y1: 0,
          x2: b,
          y2: o,
          stepIndex: stIdx,
          role: i == scales.length - 1
              ? TrigLayerRole.targetResult
              : TrigLayerRole.oppositeSide,
          activeOnSteps: [stIdx],
        ));
        rAngles.add(TrigGeomRightAngle(
          vx: b,
          vy: 0,
          angle1Rad: math.pi,
          angle2Rad: math.pi / 2,
          sizeWorld: math.min(base1, opp1) * 0.14,
          stepIndex: stIdx,
        ));
      }

      steps.add(TrigRatioStep(
        stepNumber: 1,
        ruleUsed: 'Build Base Right Triangle △ABP',
        title: 'Step 1: Compute Hypotenuse & SOH-CAH-TOA Ratios of Innermost \$\\triangle ABP\$!',
        description:
        '• Base (Adjacent) **\$|AB| = ${fmt(base1)}\\text{ cm}\$**, Height (Opposite) **\$|BP| = ${fmt(opp1)}\\text{ cm}\$**.\n'
            '• By Pythagoras: **\$|AP| = \\sqrt{${fmt(base1)}^2 + ${fmt(opp1)}^2} = \\mathbf{${fmt(hyp1)}\\text{ cm}}\$**.\n'
            '• Ratios: **\$\\sin\\theta = ${fmt4(sinVal)}\$**, **\$\\cos\\theta = ${fmt4(cosVal)}\$**, **\$\\tan\\theta = ${fmt4(tanVal)}\$** (angle **\$\\theta \\approx ${fmt(angDeg, maxDec: 1)}^\\circ\$**)!',
        mathLinesLaTeX: [
          '|AP| = \\sqrt{${fmt(base1)}^2 + ${fmt(opp1)}^2} \\approx ${fmt(hyp1)}\\text{ cm}',
          '\\sin\\theta = \\mathbf{${fmt4(sinVal)}}, \\quad \\cos\\theta = \\mathbf{${fmt4(cosVal)}}, \\quad \\tan\\theta = \\mathbf{${fmt4(tanVal)}}',
        ],
        isRuleRecall: true,
      ));
      steps.add(TrigRatioStep(
        stepNumber: 2,
        ruleUsed: 'Scale Up to △ACQ (1.5×), △ADR (2×), & △AES (2.5×)!',
        title: 'Step 2: Multiply ALL 3 Sides by \$1.5\\times\$, \$2\\times\$, & \$2.5\\times\$ — Watch Every Scale Factor Cancel!',
        description:
        '• Look at the Similarity Table below: even when **\$\\triangle AES\$** is **\$2.5\\times\$ bigger** than **\$\\triangle ABP\$**, the scale factor cancels out of every fraction (**\$\\frac{2.5 \\times \\text{opp}}{2.5 \\times \\text{hyp}} = \\frac{\\text{opp}}{\\text{hyp}}\$**)!\n'
            '• **Golden Trigonometry Insight:** **\$\\sin\\theta, \\cos\\theta, \\tan\\theta\$** depend **ONLY on the angle \$\\theta\$** — NEVER on how big or small the right triangle is!',
        mathLinesLaTeX: [
          '\\frac{k \\cdot \\text{opp}}{k \\cdot \\text{hyp}} = \\frac{\\text{opp}}{\\text{hyp}} = \\mathbf{${fmt4(sinVal)}} \\quad (\\text{Constant for ALL } k > 0!)',
        ],
      ));

      final String hTex = '\\textbf{Similar Right Triangles (Activity 15.1): } \\theta \\approx ${fmt(angDeg, maxDec: 1)}^\\circ';
      return TrigRatioResult(
        sctMode: 0,
        variant: 1,
        ruleRecallTitle: 'Why Trig Ratios Never Change When You Zoom a Right Triangle!',
        ruleRecallBody: 'Because **\$\\triangle ABP \\sim \\triangle ACQ \\sim \\triangle ADR \\sim \\triangle AES\$** share angle **\$\\theta\$** and a **\$90^\\circ\$** corner, the scale factor **\$k\$** cancels in every ratio!',
        similarityTableRows: tableRows,
        finalAnswersLaTeX: {
          'Constant sin θ': '\\mathbf{${fmt4(sinVal)}}',
          'Constant cos θ': '\\mathbf{${fmt4(cosVal)}}',
          'Constant tan θ': '\\mathbf{${fmt4(tanVal)}}',
          'Shared Angle θ': '\\approx \\mathbf{${fmt(angDeg, maxDec: 1)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\text{All 4 nested triangles give identical } \\sin\\theta=${fmt4(sinVal)}, \\; \\cos\\theta=${fmt4(cosVal)}, \\; \\tan\\theta=${fmt4(tanVal)}',
        ]),
        steps: steps,
        canvasData: TrigCanvasData(
          totalSteps: steps.length,
          points: pts,
          lines: lines,
          arcs: [
            TrigGeomArc(
              cx: 0,
              cy: 0,
              radius: math.min(base1, opp1) * 0.45,
              startAngleRad: 0,
              sweepAngleRad: math.atan2(opp1, base1),
              stepIndex: 1,
              role: TrigLayerRole.targetResult,
              label: 'θ=${fmt(angDeg, maxDec: 1)}°',
            ),
          ],
          rightAngles: rAngles,
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\triangle ABP \\sim \\triangle ACQ \\sim \\triangle ADR \\sim \\triangle AES \\implies \\text{Identical Ratios!}',
          card1Title: 'Constant sin θ',
          card1LaTeX: '\\mathbf{${fmt4(sinVal)}}',
          card2Title: 'Constant cos θ',
          card2LaTeX: '\\mathbf{${fmt4(cosVal)}}',
          card3Title: 'Constant tan θ',
          card3LaTeX: '\\mathbf{${fmt4(tanVal)}}',
          bottomSummaryLaTeX: '\\text{Trig ratios depend ONLY on } \\theta \\; (\\text{never on triangle size!})',
        ),
      );
    }

    // Variant 0: Interactive SOH-CAH-TOA Right-Triangle Labeller (with ∠B vs ∠C toggle!)
    final bool hasA = p1Raw.trim().isNotEmpty; // Vertical leg AC
    final bool hasB = p2Raw.trim().isNotEmpty; // Horizontal leg AB
    final bool hasC = p3Raw.trim().isNotEmpty; // Hypotenuse BC
    final int filledCount = (hasA ? 1 : 0) + (hasB ? 1 : 0) + (hasC ? 1 : 0);
    if (filledCount < 2) {
      throw const FormatException(
        'Please enter at least 2 sides of right-angled △ABC (e.g. Vertical |AC| = 6 and Base |AB| = 8).',
      );
    }

    late double legAC, legAB, hypBC;
    if (hasA && hasB && hasC) {
      legAC = _parsePos(p1Raw, 'Vertical Leg |AC|');
      legAB = _parsePos(p2Raw, 'Horizontal Leg |AB|');
      hypBC = _parsePos(p3Raw, 'Hypotenuse |BC|');
      final double expectedHyp = math.sqrt(legAC * legAC + legAB * legAB);
      if ((hypBC - expectedHyp).abs() > 0.15) {
        throw FormatException(
          'Those 3 sides do not form a right-angled triangle! For legs ${fmt(legAC)} and ${fmt(legAB)}, the hypotenuse MUST be ${fmt(expectedHyp)} (leave Hypotenuse blank to auto-calculate!).',
        );
      }
    } else if (hasA && hasB) {
      legAC = _parsePos(p1Raw, 'Vertical Leg |AC|');
      legAB = _parsePos(p2Raw, 'Horizontal Leg |AB|');
      hypBC = math.sqrt(legAC * legAC + legAB * legAB);
    } else if (hasA && hasC) {
      legAC = _parsePos(p1Raw, 'Vertical Leg |AC|');
      hypBC = _parsePos(p3Raw, 'Hypotenuse |BC|');
      if (legAC >= hypBC) {
        throw const FormatException('Hypotenuse |BC| MUST be strictly longer than leg |AC|!');
      }
      legAB = math.sqrt(hypBC * hypBC - legAC * legAC);
    } else {
      legAB = _parsePos(p2Raw, 'Horizontal Leg |AB|');
      hypBC = _parsePos(p3Raw, 'Hypotenuse |BC|');
      if (legAB >= hypBC) {
        throw const FormatException('Hypotenuse |BC| MUST be strictly longer than leg |AB|!');
      }
      legAC = math.sqrt(hypBC * hypBC - legAB * legAB);
    }

    final bool isRefB = refCorner == 0;
    final String refName = isRefB ? 'B' : 'C';
    final double opp = isRefB ? legAC : legAB;
    final double adj = isRefB ? legAB : legAC;
    final double hyp = hypBC;
    final String oppSideName = isRefB ? '|AC|' : '|AB|';
    final String adjSideName = isRefB ? '|AB|' : '|AC|';

    final double sinV = opp / hyp;
    final double cosV = adj / hyp;
    final double tanV = opp / adj;
    final double thetaDeg = _radToDeg(math.atan2(opp, adj));
    final double otherDeg = 90.0 - thetaDeg;

    steps.add(TrigRatioStep(
      stepNumber: 1,
      ruleUsed: 'Step 1 — Lock HYP Opposite 90°, Then Label OPP & ADJ From ∠$refName!',
      title: 'Step 1: Stand at Reference Corner \$\\hat{$refName}\$ & Label All Three Sides (HYP, OPP, ADJ)!',
      description:
      '• **Hypotenuse (HYP):** ALWAYS sits directly across from the **\$90^\\circ\$** box at **\$A\$** → **\$|BC| = ${fmt(hyp)}\\text{ cm}\$** (NEVER changes!).\n'
          '• **Opposite (OPP):** Stand at corner **\$$refName\$** and look straight across the triangle → **\$$oppSideName = ${fmt(opp)}\\text{ cm}\$**.\n'
          '• **Adjacent (ADJ):** The side touching corner **\$$refName\$** next to the \$90^\\circ\$ box → **\$$adjSideName = ${fmt(adj)}\\text{ cm}\$**!',
      mathLinesLaTeX: [
        '\\text{From } \\hat{$refName}: \\quad \\text{OPP} = $oppSideName = \\mathbf{${fmt(opp)}}, \\quad \\text{ADJ} = $adjSideName = \\mathbf{${fmt(adj)}}, \\quad \\text{HYP} = |BC| = \\mathbf{${fmt(hyp)}}',
      ],
      isRuleRecall: true,
    ));

    steps.add(TrigRatioStep(
      stepNumber: 2,
      ruleUsed: 'SOH — Sine = Opposite ÷ Hypotenuse',
      title: 'Step 2 (SOH): Compute \$\\sin\\hat{$refName} = \\frac{\\text{OPP}}{\\text{HYP}} = ${fmt4(sinV)}\$!',
      description: '• Substitute **OPP = ${fmt(opp)}** and **HYP = ${fmt(hyp)}** into **SOH**:',
      mathLinesLaTeX: [
        '\\sin\\hat{$refName} = \\frac{\\text{OPP}}{\\text{HYP}} = \\frac{${fmt(opp)}}{${fmt(hyp)}} = \\mathbf{${fmt4(sinV)}}',
      ],
    ));

    steps.add(TrigRatioStep(
      stepNumber: 3,
      ruleUsed: 'CAH — Cosine = Adjacent ÷ Hypotenuse',
      title: 'Step 3 (CAH): Compute \$\\cos\\hat{$refName} = \\frac{\\text{ADJ}}{\\text{HYP}} = ${fmt4(cosV)}\$!',
      description: '• Substitute **ADJ = ${fmt(adj)}** and **HYP = ${fmt(hyp)}** into **CAH**:',
      mathLinesLaTeX: [
        '\\cos\\hat{$refName} = \\frac{\\text{ADJ}}{\\text{HYP}} = \\frac{${fmt(adj)}}{${fmt(hyp)}} = \\mathbf{${fmt4(cosV)}}',
      ],
    ));

    steps.add(TrigRatioStep(
      stepNumber: 4,
      ruleUsed: 'TOA — Tangent = Opposite ÷ Adjacent (+ Identity Check!)',
      title: 'Step 4 (TOA): Compute \$\\tan\\hat{$refName} = \\frac{\\text{OPP}}{\\text{ADJ}} = ${fmt4(tanV)}\$ & Verify Identities!',
      description:
      '• Substitute **OPP = ${fmt(opp)}** and **ADJ = ${fmt(adj)}** into **TOA**: **\$\\tan\\hat{$refName} = \\frac{${fmt(opp)}}{${fmt(adj)}} = ${fmt4(tanV)}\$**.\n'
          '• **Identity Cross-Check:** **\$\\sin^2\\hat{$refName} + \\cos^2\\hat{$refName} = ${fmt4(sinV * sinV)} + ${fmt4(cosV * cosV)} = \\mathbf{1.0000}\$** ✓ and **\$\\hat{$refName} \\approx ${fmt(thetaDeg, maxDec: 1)}^\\circ\$**!',
      mathLinesLaTeX: [
        '\\tan\\hat{$refName} = \\frac{\\text{OPP}}{\\text{ADJ}} = \\frac{${fmt(opp)}}{${fmt(adj)}} = \\mathbf{${fmt4(tanV)}}',
        '\\sin^2\\hat{$refName} + \\cos^2\\hat{$refName} = \\mathbf{1} \\; \\checkmark, \\qquad \\hat{$refName} \\approx \\mathbf{${fmt(thetaDeg, maxDec: 1)}^\\circ}',
      ],
    ));

    final double angB = math.atan2(legAC, legAB);
    final double angCB = math.atan2(-legAC, legAB);

    final String hTex = '\\textbf{SOH-CAH-TOA Labeller (Ref } \\hat{$refName} \\approx ${fmt(thetaDeg, maxDec: 1)}^\\circ\\textbf{)}';
    return TrigRatioResult(
      sctMode: 0,
      variant: 0,
      ruleRecallTitle: 'SOH-CAH-TOA Memory Code (Watch OPP & ADJ Swap When You Switch Corners!)',
      ruleRecallBody:
      '**S**in = **O**pp/**H**yp • **C**os = **A**dj/**H**yp • **T**an = **O**pp/**A**dj. Toggle **Ref ∠B ↔ Ref ∠C** above to watch **OPP** and **ADJ** swap colours live!',
      finalAnswersLaTeX: {
        'sin ∠$refName (OPP/HYP)': '\\mathbf{${fmt4(sinV)}}',
        'cos ∠$refName (ADJ/HYP)': '\\mathbf{${fmt4(cosV)}}',
        'tan ∠$refName (OPP/ADJ)': '\\mathbf{${fmt4(tanV)}}',
        'Angle ∠$refName & Partner': '\\hat{$refName}\\approx ${fmt(thetaDeg, maxDec: 1)}^\\circ, \\; \\text{Other}\\approx ${fmt(otherDeg, maxDec: 1)}^\\circ',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\sin\\hat{$refName}=${fmt4(sinV)}, \\quad \\cos\\hat{$refName}=${fmt4(cosV)}, \\quad \\tan\\hat{$refName}=${fmt4(tanV)}',
      ]),
      steps: steps,
      canvasData: TrigCanvasData(
        totalSteps: steps.length,
        fills: [
          TrigFilledRegion(
            vertices: [(x: 0, y: 0), (x: legAB, y: 0), (x: 0, y: legAC)],
            stepIndex: 1,
            role: TrigLayerRole.adjacentSide,
          ),
        ],
        points: [
          const TrigGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
          TrigGeomPoint(x: legAB, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14, isHighlight: isRefB),
          TrigGeomPoint(x: 0, y: legAC, label: 'C', stepIndex: 1, labelDx: -14, labelDy: -14, isHighlight: !isRefB),
        ],
        lines: [
          TrigGeomLine(
            x1: 0,
            y1: 0,
            x2: 0,
            y2: legAC,
            stepIndex: 1,
            role: isRefB ? TrigLayerRole.oppositeSide : TrigLayerRole.adjacentSide,
            midLabel: '${isRefB ? "OPP" : "ADJ"} = ${fmt(legAC)}',
            labelOffsetX: -36,
            labelOffsetY: 0,
            activeOnSteps: isRefB ? const [1, 2, 4] : const [1, 3, 4],
          ),
          TrigGeomLine(
            x1: 0,
            y1: 0,
            x2: legAB,
            y2: 0,
            stepIndex: 1,
            role: isRefB ? TrigLayerRole.adjacentSide : TrigLayerRole.oppositeSide,
            midLabel: '${isRefB ? "ADJ" : "OPP"} = ${fmt(legAB)}',
            labelOffsetY: 18,
            activeOnSteps: isRefB ? const [1, 3, 4] : const [1, 2, 4],
          ),
          TrigGeomLine(
            x1: 0,
            y1: legAC,
            x2: legAB,
            y2: 0,
            stepIndex: 1,
            role: TrigLayerRole.hypotenuseSide,
            midLabel: 'HYP = ${fmt(hypBC)}',
            labelOffsetX: 28,
            labelOffsetY: -12,
            activeOnSteps: const [1, 2, 3],
          ),
        ],
        arcs: [
          if (isRefB)
            TrigGeomArc(
              cx: legAB,
              cy: 0,
              radius: math.min(legAB, legAC) * 0.28,
              startAngleRad: math.pi - angB,
              sweepAngleRad: angB,
              stepIndex: 1,
              role: TrigLayerRole.targetResult,
              label: '∠B=${fmt(thetaDeg, maxDec: 1)}°',
              labelRadiusOffset: 0.65,
            )
          else
            TrigGeomArc(
              cx: 0,
              cy: legAC,
              radius: math.min(legAB, legAC) * 0.28,
              startAngleRad: -math.pi / 2,
              sweepAngleRad: angCB + math.pi / 2,
              stepIndex: 1,
              role: TrigLayerRole.targetResult,
              label: '∠C=${fmt(thetaDeg, maxDec: 1)}°',
              labelRadiusOffset: 0.65,
            ),
        ],
        rightAngles: [
          TrigGeomRightAngle(
            vx: 0,
            vy: 0,
            angle1Rad: 0,
            angle2Rad: math.pi / 2,
            sizeWorld: math.min(legAB, legAC) * 0.14,
            stepIndex: 1,
          ),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{OPP}=${fmt(opp)}, \\; \\text{ADJ}=${fmt(adj)}, \\; \\text{HYP}=${fmt(hyp)}',
        card1Title: 'sin ∠$refName',
        card1LaTeX: '\\mathbf{${fmt4(sinV)}}',
        card2Title: 'cos ∠$refName',
        card2LaTeX: '\\mathbf{${fmt4(cosV)}}',
        card3Title: 'tan ∠$refName',
        card3LaTeX: '\\mathbf{${fmt4(tanV)}}',
        bottomSummaryLaTeX: '\\sin\\hat{$refName}=${fmt4(sinV)}, \\; \\cos\\hat{$refName}=${fmt4(cosV)}, \\; \\tan\\hat{$refName}=${fmt4(tanV)}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: 4-FIGURE TRIG TABLE & OBTUSE QUADRANT II EVALUATOR (Ex. 1 & Ex. 15.1 #1)
  // ===========================================================================
  static TrigRatioResult _solveFourFigureTableAndObtuse({required String p1Raw}) {
    final double theta = _parsePos(p1Raw, 'Angle θ (°)');
    if (theta >= 180.0 - 1e-6) {
      throw const FormatException(
        'Please enter an angle strictly between 0° and 180° (e.g. 41°, 81.3°, 108°, or 135°).',
      );
    }

    final bool isRight = (theta - 90.0).abs() < 1e-6;
    final bool isObtuse = theta > 90.0 + 1e-6;
    final double acuteRef = isObtuse ? (180.0 - theta) : theta;
    final double rad = _degToRad(theta);
    final double sinV = math.sin(rad);
    final double cosV = isRight ? 0.0 : math.cos(rad);
    final double? tanV = isRight ? null : math.tan(rad);

    final int wholeDeg = acuteRef.floor();
    final double decPart = ((acuteRef - wholeDeg) * 10.0).round() / 10.0;
    final bool hasDiffCol = decPart > 1e-6;

    final List<TrigRatioStep> steps = [];
    int stepNo = 1;

    if (isObtuse) {
      steps.add(TrigRatioStep(
        stepNumber: stepNo++,
        ruleUsed: 'Quadrant II Supplementary Bridge (90° < θ < 180°!)',
        title: 'Step 1: Convert Obtuse Angle \$${fmt(theta)}^\\circ\$ Into Its Acute Reference Angle \$\\alpha = 180^\\circ - ${fmt(theta)}^\\circ = ${fmt(acuteRef)}^\\circ\$!',
        description:
        '• **Why?** Standard 4-figure tables ONLY list acute angles (**\$0^\\circ\\text{ to } 90^\\circ\$**)! For any obtuse angle in **Quadrant II**, the ray crosses into the **NEGATIVE \$x\$-axis** while staying on the **POSITIVE \$y\$-axis**!\n'
            '• **Quadrant II Sign Rules:** **\$\\sin\\theta = +\\sin\\alpha\$** (positive!), **\$\\cos\\theta = -\\cos\\alpha\$** (**NEGATIVE!**), and **\$\\tan\\theta = -\\tan\\alpha\$** (**NEGATIVE!**)!',
        mathLinesLaTeX: [
          '\\alpha = 180^\\circ - ${fmt(theta)}^\\circ = \\mathbf{${fmt(acuteRef)}^\\circ}',
          '\\sin(${fmt(theta)}^\\circ) = +\\sin(${fmt(acuteRef)}^\\circ), \\quad \\cos(${fmt(theta)}^\\circ) = -\\cos(${fmt(acuteRef)}^\\circ), \\quad \\tan(${fmt(theta)}^\\circ) = -\\tan(${fmt(acuteRef)}^\\circ)',
        ],
        isRuleRecall: true,
      ));
    }

    if (isRight) {
      steps.add(TrigRatioStep(
        stepNumber: stepNo++,
        ruleUsed: 'Boundary Angle 90°',
        title: 'Step $stepNo: Evaluate Boundary Angle \$90^\\circ\$ Directly!',
        description:
        '• At **\$90^\\circ\$**, **\$\\sin 90^\\circ = 1.0000\$**, **\$\\cos 90^\\circ = 0.0000\$**, and **\$\\tan 90^\\circ = \\frac{1}{0} = \\text{Undefined (}\\infty\\text{)}\$**!',
        mathLinesLaTeX: ['\\sin 90^\\circ = 1, \\qquad \\cos 90^\\circ = 0, \\qquad \\tan 90^\\circ = \\text{Undefined}'],
        isRuleRecall: true,
      ));
    } else {
      // Explicit 4-Figure Table Lookup Breakdown!
      final double baseSin = math.sin(_degToRad(wholeDeg.toDouble()));
      final double baseCos = math.cos(_degToRad(wholeDeg.toDouble()));
      final double baseTan = math.tan(_degToRad(wholeDeg.toDouble()));
      final double acuteSin = math.sin(_degToRad(acuteRef));
      final double acuteCos = math.cos(_degToRad(acuteRef));
      final double acuteTan = math.tan(_degToRad(acuteRef));

      steps.add(TrigRatioStep(
        stepNumber: stepNo++,
        ruleUsed: '4-Figure Mathematical Table Lookup Guide',
        title: hasDiffCol
            ? 'Step $stepNo: Read Row \$$wholeDeg^\\circ\$ & Column \$.${(decPart * 10).round()}\$ in the 4-Figure Tables (Cosine SUBTRACTS Differences!)'
            : 'Step $stepNo: Read Row \$$wholeDeg^\\circ\$ Column \$.0\$ Directly in the 4-Figure Sine, Cosine & Tangent Tables!',
        description: hasDiffCol
            ? '• Split **\$${fmt(acuteRef)}^\\circ = $wholeDeg^\\circ + ${fmt(decPart)}^\\circ\$**.\n'
            '• **Sine Table (ADD):** **\$\\sin $wholeDeg^\\circ = ${fmt4(baseSin)}\$** + difference **\$${fmt4(acuteSin - baseSin)}\$** = **\$${fmt4(acuteSin)}\$**.\n'
            '• **Cosine Table (SUBTRACT!):** Remember cosine DECREASES as angle grows! **\$\\cos $wholeDeg^\\circ = ${fmt4(baseCos)}\$** **−** difference **\$${fmt4(baseCos - acuteCos)}\$** = **\$${fmt4(acuteCos)}\$**!\n'
            '• **Tangent Table (ADD):** **\$\\tan $wholeDeg^\\circ = ${fmt4(baseTan)}\$** + difference **\$${fmt4(acuteTan - baseTan)}\$** = **\$${fmt4(acuteTan)}\$**.'
            : '• Read directly down row **\$$wholeDeg^\\circ\$**, column **\$.0\$**: **\$\\sin = ${fmt4(acuteSin)}\$**, **\$\\cos = ${fmt4(acuteCos)}\$**, **\$\\tan = ${fmt4(acuteTan)}\$**!',
        mathLinesLaTeX: [
          '\\sin(${fmt(theta)}^\\circ) = \\mathbf{${fmt4(sinV)}}',
          '\\cos(${fmt(theta)}^\\circ) = \\mathbf{${fmt4(cosV)}}',
          '\\tan(${fmt(theta)}^\\circ) = \\mathbf{${fmt4(tanV!)}}',
        ],
        isRuleRecall: !isObtuse,
      ));

      steps.add(TrigRatioStep(
        stepNumber: stepNo++,
        ruleUsed: 'Automatic Trig Identity Cross-Check!',
        title: 'Step $stepNo: Verify via \$\\sin^2\\theta + \\cos^2\\theta = 1\$ & \$\\tan\\theta = \\frac{\\sin\\theta}{\\cos\\theta}\$!',
        description:
        '• **Pythagorean Identity Check:** **\$(${fmt4(sinV)})^2 + (${fmt4(cosV)})^2 = ${fmt4(sinV * sinV + cosV * cosV)} \\approx 1\$** ✓!\n'
            '• **Quotient Identity Check:** **\$\\frac{\\sin\\theta}{\\cos\\theta} = \\frac{${fmt4(sinV)}}{${fmt4(cosV)}} = ${fmt4(sinV / cosV)} = \\tan\\theta\$** ✓!',
        mathLinesLaTeX: [
          '\\sin^2(${fmt(theta)}^\\circ) + \\cos^2(${fmt(theta)}^\\circ) = \\mathbf{1.0000} \\; \\checkmark',
          '\\frac{\\sin(${fmt(theta)}^\\circ)}{\\cos(${fmt(theta)}^\\circ)} = \\mathbf{${fmt4(tanV)}} \\; \\checkmark',
        ],
      ));
    }

    // Build Unit-Circle / Quadrant Coordinate Diagram!
    const double r = 2.6;
    final double px = r * math.cos(rad);
    final double py = r * math.sin(rad);

    final List<TrigGeomLine> lines = [
      // Coordinate axes
      const TrigGeomLine(x1: -3.4, y1: 0, x2: 3.4, y2: 0, stepIndex: 1, role: TrigLayerRole.guideline, arrowStart: true, arrowEnd: true),
      const TrigGeomLine(x1: 0, y1: -0.6, x2: 0, y2: 3.3, stepIndex: 1, role: TrigLayerRole.guideline, arrowEnd: true),
      // Terminal radius = 1
      TrigGeomLine(x1: 0, y1: 0, x2: px, y2: py, stepIndex: 1, role: TrigLayerRole.hypotenuseSide, midLabel: 'r = 1'),
      if (!isRight) ...[
        TrigGeomLine(x1: 0, y1: 0, x2: px, y2: 0, stepIndex: 1, role: TrigLayerRole.adjacentSide, midLabel: 'x = ${fmt4(cosV)}', labelOffsetY: 18, activeOnSteps: const [1, 2]),
        TrigGeomLine(x1: px, y1: 0, x2: px, y2: py, stepIndex: 1, role: TrigLayerRole.oppositeSide, midLabel: 'y = ${fmt4(sinV)}', labelOffsetX: isObtuse ? -44 : 44, labelOffsetY: 0, activeOnSteps: const [1, 2]),
      ],
    ];

    final String hTex = '\\textbf{4-Figure Trig Ratios: } \\theta = ${fmt(theta)}^\\circ${isObtuse ? " \\; (\\text{Quadrant II})" : ""}';
    return TrigRatioResult(
      sctMode: 1,
      ruleRecallTitle: isObtuse
          ? 'Quadrant II Obtuse Angle Rule (180° − θ Supplement!)'
          : '4-Figure Mathematical Tables Rule (Remember: Cosine SUBTRACTS Differences!)',
      ruleRecallBody: isObtuse
          ? 'In Quadrant II, the horizontal projection lies on the **negative \$x\$-axis**, so **\$\\cos\\theta\$** and **\$\\tan\\theta\$** are **NEGATIVE** while **\$\\sin\\theta\$** stays **POSITIVE**!'
          : 'When reading **4-figure tables** for a decimal angle like **\$81.3^\\circ\$**, **ADD** the difference column for Sine & Tangent, but **SUBTRACT** the difference column for Cosine!',
      finalAnswersLaTeX: {
        'sin ${fmt(theta)}°': '\\mathbf{${fmt4(sinV)}}',
        'cos ${fmt(theta)}°': '\\mathbf{${fmt4(cosV)}}',
        'tan ${fmt(theta)}°': tanV == null ? '\\mathbf{\\text{Undefined}}' : '\\mathbf{${fmt4(tanV)}}',
        if (isObtuse) 'Acute Ref α (180°−θ)': '${fmt(acuteRef)}^\\circ',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\sin(${fmt(theta)}^\\circ) = \\mathbf{${fmt4(sinV)}}, \\quad \\cos(${fmt(theta)}^\\circ) = \\mathbf{${fmt4(cosV)}}, \\quad \\tan(${fmt(theta)}^\\circ) = \\mathbf{${tanV == null ? "\\text{Undefined}" : fmt4(tanV)}}',
      ]),
      steps: steps,
      canvasData: TrigCanvasData(
        totalSteps: steps.length,
        fills: isRight
            ? const []
            : [
          TrigFilledRegion(
            vertices: [(x: 0, y: 0), (x: px, y: 0), (x: px, y: py)],
            stepIndex: 1,
            role: TrigLayerRole.adjacentSide,
          ),
        ],
        points: [
          const TrigGeomPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: -12, labelDy: 14),
          TrigGeomPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: isObtuse ? -14 : 14, labelDy: -12, isHighlight: true),
          if (!isRight)
            TrigGeomPoint(x: px, y: 0, label: 'M', stepIndex: 1, labelDx: 0, labelDy: 16),
        ],
        lines: lines,
        arcs: [
          TrigGeomArc(
            cx: 0,
            cy: 0,
            radius: 0.92,
            startAngleRad: 0,
            sweepAngleRad: rad,
            stepIndex: 1,
            role: TrigLayerRole.targetResult,
            label: 'θ=${fmt(theta)}°',
            labelRadiusOffset: 0.62,
          ),
          if (isObtuse)
            TrigGeomArc(
              cx: 0,
              cy: 0,
              radius: 0.72,
              startAngleRad: rad,
              sweepAngleRad: math.pi - rad,
              stepIndex: 1,
              role: TrigLayerRole.auxiliaryLine,
              label: 'α=${fmt(acuteRef)}°',
              labelRadiusOffset: 0.55,
            ),
        ],
        rightAngles: isRight
            ? const []
            : [
          TrigGeomRightAngle(
            vx: px,
            vy: 0,
            angle1Rad: isObtuse ? 0 : math.pi,
            angle2Rad: math.pi / 2,
            sizeWorld: 0.30,
            stepIndex: 1,
          ),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: isObtuse
            ? '\\alpha = 180^\\circ - ${fmt(theta)}^\\circ = ${fmt(acuteRef)}^\\circ \\; (\\sin +, \\; \\cos -, \\; \\tan -)'
            : '\\text{4-Figure Table Values Verified via } \\sin^2\\theta + \\cos^2\\theta = 1',
        card1Title: 'sin ${fmt(theta)}°',
        card1LaTeX: '\\mathbf{${fmt4(sinV)}}',
        card2Title: 'cos ${fmt(theta)}°',
        card2LaTeX: '\\mathbf{${fmt4(cosV)}}',
        card3Title: 'tan ${fmt(theta)}°',
        card3LaTeX: tanV == null ? '\\infty' : '\\mathbf{${fmt4(tanV)}}',
        bottomSummaryLaTeX: '\\sin=${fmt4(sinV)}, \\quad \\cos=${fmt4(cosV)}, \\quad \\tan=${tanV == null ? "\\text{Undefined}" : fmt4(tanV)}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: INVERSE TRIG ANGLE FINDER (sin⁻¹, cos⁻¹, tan⁻¹ — Ex. 15.1 #2 & #5)
  // ===========================================================================
  static TrigRatioResult _solveInverseTrigFinder({
    required int variant,
    required String p1Raw,
  }) {
    final double val = _parsePos(p1Raw, 'Trig Ratio Value');
    // Variant: 0 = All 3 Simultaneously, 1 = sin⁻¹ only, 2 = cos⁻¹ only, 3 = tan⁻¹ only
    if ((variant == 1 || variant == 2) && val > 1.0 + 1e-9) {
      throw FormatException(
        'Domain Guardrail! Neither sin θ nor cos θ can EVER exceed 1.0 (because the Hypotenuse is always the longest side of a right triangle)! Enter a value ≤ 1, or switch to tan⁻¹!',
      );
    }

    final bool canSinCos = val <= 1.0 + 1e-9;
    final double? sinAng = canSinCos ? _radToDeg(math.asin(val.clamp(0.0, 1.0))) : null;
    final double? cosAng = canSinCos ? _radToDeg(math.acos(val.clamp(0.0, 1.0))) : null;
    final double tanAng = _radToDeg(math.atan(val));

    // Primary angle drawn on the Euclidean triangle board!
    final double drawAng = variant == 1
        ? sinAng!
        : (variant == 2 ? cosAng! : (variant == 3 ? tanAng : (sinAng ?? tanAng)));
    final double compAng = 90.0 - drawAng;

    final List<TrigRatioStep> steps = [];
    final Map<String, String> answers = {};

    if (variant == 0) {
      // All 3 Simultaneously (matches Ex. 15.1 #2a–h!)
      steps.add(TrigRatioStep(
        stepNumber: 1,
        ruleUsed: 'Domain Check (0 ≤ sin θ, cos θ ≤ 1; tan θ > 0)',
        title: 'Step 1: Check Whether Ratio \$${fmt4(val)}\$ Lies Inside Each Function\'s Valid Domain!',
        description: canSinCos
            ? '• Since **\$${fmt4(val)} \\le 1\$**, ALL THREE inverse angles (**\$\\sin^{-1}\$**, **\$\\cos^{-1}\$**, and **\$\\tan^{-1}\$**) exist!'
            : '• Since **\$${fmt4(val)} > 1\$**, **\$\\sin^{-1}\$** and **\$\\cos^{-1}\$** do NOT exist (hypotenuse is always longest!), so only **\$\\tan^{-1}(${fmt4(val)})\$** exists!',
        mathLinesLaTeX: ['\\text{Given Ratio Value} = \\mathbf{${fmt4(val)}}'],
        isRuleRecall: true,
      ));
      steps.add(TrigRatioStep(
        stepNumber: 2,
        ruleUsed: 'Reverse 4-Figure Table Lookup (sin⁻¹, cos⁻¹, tan⁻¹)',
        title: 'Step 2: Locate \$${fmt4(val)}\$ Inside Each Table & Read Off All Matching Angles!',
        description:
        '• **From Sine Table:** ${sinAng != null ? "**\$\\sin^{-1}(${fmt4(val)}) = ${fmt(sinAng, maxDec: 2)}^\\circ \\approx \\mathbf{${fmt(sinAng, maxDec: 1)}^\\circ}\$**" : "Not defined (value > 1)"}.\n'
            '• **From Cosine Table:** ${cosAng != null ? "**\$\\cos^{-1}(${fmt4(val)}) = ${fmt(cosAng, maxDec: 2)}^\\circ \\approx \\mathbf{${fmt(cosAng, maxDec: 1)}^\\circ}\$** *(notice **\$\\sin^{-1} + \\cos^{-1} = 90^\\circ\$** ✓!)*" : "Not defined (value > 1)"}.\n'
            '• **From Tangent Table:** **\$\\tan^{-1}(${fmt4(val)}) = ${fmt(tanAng, maxDec: 2)}^\\circ \\approx \\mathbf{${fmt(tanAng, maxDec: 1)}^\\circ}\$**!',
        mathLinesLaTeX: [
          if (sinAng != null) '\\sin^{-1}(${fmt4(val)}) = \\mathbf{${fmt(sinAng, maxDec: 1)}^\\circ} \\; (${fmt(sinAng, maxDec: 2)}^\\circ)',
          if (cosAng != null) '\\cos^{-1}(${fmt4(val)}) = \\mathbf{${fmt(cosAng, maxDec: 1)}^\\circ} \\; (${fmt(cosAng, maxDec: 2)}^\\circ)',
          '\\tan^{-1}(${fmt4(val)}) = \\mathbf{${fmt(tanAng, maxDec: 1)}^\\circ} \\; (${fmt(tanAng, maxDec: 2)}^\\circ)',
        ],
      ));

      if (sinAng != null) answers['sin⁻¹(${fmt4(val)})'] = '\\mathbf{${fmt(sinAng, maxDec: 1)}^\\circ} \\; (${fmt(sinAng, maxDec: 2)}^\\circ)';
      if (cosAng != null) answers['cos⁻¹(${fmt4(val)})'] = '\\mathbf{${fmt(cosAng, maxDec: 1)}^\\circ} \\; (${fmt(cosAng, maxDec: 2)}^\\circ)';
      answers['tan⁻¹(${fmt4(val)})'] = '\\mathbf{${fmt(tanAng, maxDec: 1)}^\\circ} \\; (${fmt(tanAng, maxDec: 2)}^\\circ)';
    } else {
      final String fnName = variant == 1 ? 'sin' : (variant == 2 ? 'cos' : 'tan');
      steps.add(TrigRatioStep(
        stepNumber: 1,
        ruleUsed: 'Inverse $fnName Lookup ($fnName⁻¹)',
        title: 'Step 1: Find Angle \$\\theta = \\$fnName^{-1}(${fmt4(val)})\$ From Tables / Calculator!',
        description:
        '• Given **\$\\$fnName\\theta = ${fmt4(val)}\$**, apply inverse **\$\\$fnName^{-1}\$**:\n'
            '• **\$\\theta = \\$fnName^{-1}(${fmt4(val)}) = ${fmt(drawAng, maxDec: 2)}^\\circ \\approx \\mathbf{${fmt(drawAng, maxDec: 1)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\theta = \\$fnName^{-1}(${fmt4(val)}) = \\mathbf{${fmt(drawAng, maxDec: 1)}^\\circ} \\; (${fmt(drawAng, maxDec: 2)}^\\circ)'],
        isRuleRecall: true,
      ));
      steps.add(TrigRatioStep(
        stepNumber: 2,
        ruleUsed: 'Find the Complementary Third Angle (90° − θ!)',
        title: 'Step 2: Find the Third Angle of the Right Triangle (\$90^\\circ - ${fmt(drawAng, maxDec: 1)}^\\circ = ${fmt(compAng, maxDec: 1)}^\\circ\$)!',
        description:
        '• In ANY right-angled triangle, the two acute angles add up to **\$90^\\circ\$** (since \$180^\\circ - 90^\\circ = 90^\\circ\$)!\n'
            '• **Third Angle** = **\$90^\\circ - ${fmt(drawAng, maxDec: 2)}^\\circ = ${fmt(compAng, maxDec: 2)}^\\circ \\approx \\mathbf{${fmt(compAng, maxDec: 1)}^\\circ}\$** ✓!',
        mathLinesLaTeX: [
          '\\text{Third Angle} = 90^\\circ - ${fmt(drawAng, maxDec: 1)}^\\circ = \\mathbf{${fmt(compAng, maxDec: 1)}^\\circ}',
          '\\text{Check: } 90^\\circ + ${fmt(drawAng, maxDec: 1)}^\\circ + ${fmt(compAng, maxDec: 1)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark',
        ],
      ));

      answers['Angle θ ($fnName⁻¹)'] = '\\mathbf{${fmt(drawAng, maxDec: 1)}^\\circ} \\; (${fmt(drawAng, maxDec: 2)}^\\circ)';
      answers['Third Angle (90° − θ)'] = '\\mathbf{${fmt(compAng, maxDec: 1)}^\\circ} \\; (${fmt(compAng, maxDec: 2)}^\\circ)';
    }

    // Build true-proportion right triangle for drawAng!
    final double safeAng = drawAng.clamp(12.0, 78.0);
    const double drawHyp = 4.0;
    final double drawAdj = drawHyp * math.cos(_degToRad(safeAng));
    final double drawOpp = drawHyp * math.sin(_degToRad(safeAng));

    final String hTex = '\\textbf{Inverse Trig Finder: } \\text{Value} = ${fmt4(val)}';
    return TrigRatioResult(
      sctMode: 2,
      variant: variant,
      ruleRecallTitle: 'Inverse Trig (sin⁻¹, cos⁻¹, tan⁻¹) Converts a Ratio Back Into Degrees!',
      ruleRecallBody: 'Remember the domain guardrail: **\$\\sin\\theta\$** and **\$\\cos\\theta\$** can NEVER exceed **1**, while **\$\\tan\\theta\$** can be ANY positive number!',
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, steps, [
        if (variant == 0)
          '\\tan^{-1}=${fmt(tanAng, maxDec: 1)}^\\circ${sinAng != null ? ", \\; \\sin^{-1}=${fmt(sinAng, maxDec: 1)}^\\circ, \\; \\cos^{-1}=${fmt(cosAng!, maxDec: 1)}^\\circ" : ""}'
        else
          '\\theta = \\mathbf{${fmt(drawAng, maxDec: 1)}^\\circ}, \\quad \\text{Third Angle} = \\mathbf{${fmt(compAng, maxDec: 1)}^\\circ}',
      ]),
      steps: steps,
      canvasData: TrigCanvasData(
        totalSteps: steps.length,
        fills: [
          TrigFilledRegion(vertices: [(x: 0, y: 0), (x: drawAdj, y: 0), (x: 0, y: drawOpp)], stepIndex: 1),
        ],
        points: [
          const TrigGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
          TrigGeomPoint(x: drawAdj, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14, isHighlight: true),
          TrigGeomPoint(x: 0, y: drawOpp, label: 'C', stepIndex: 1, labelDx: -14, labelDy: -14),
        ],
        lines: [
          TrigGeomLine(x1: 0, y1: 0, x2: 0, y2: drawOpp, stepIndex: 1, role: TrigLayerRole.oppositeSide, midLabel: 'OPP'),
          TrigGeomLine(x1: 0, y1: 0, x2: drawAdj, y2: 0, stepIndex: 1, role: TrigLayerRole.adjacentSide, midLabel: 'ADJ', labelOffsetY: 16),
          TrigGeomLine(x1: 0, y1: drawOpp, x2: drawAdj, y2: 0, stepIndex: 1, role: TrigLayerRole.hypotenuseSide, midLabel: 'HYP'),
        ],
        arcs: [
          TrigGeomArc(
            cx: drawAdj,
            cy: 0,
            radius: math.min(drawAdj, drawOpp) * 0.35,
            startAngleRad: math.pi - _degToRad(safeAng),
            sweepAngleRad: _degToRad(safeAng),
            stepIndex: 1,
            role: TrigLayerRole.targetResult,
            label: 'θ=${fmt(drawAng, maxDec: 1)}°',
            labelRadiusOffset: 0.65,
          ),
        ],
        rightAngles: [
          TrigGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(drawAdj, drawOpp) * 0.16, stepIndex: 1),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\theta \\approx ${fmt(drawAng, maxDec: 1)}^\\circ, \\quad 90^\\circ - \\theta \\approx ${fmt(compAng, maxDec: 1)}^\\circ',
        card1Title: 'Ratio Given',
        card1LaTeX: fmt4(val),
        card2Title: 'Primary θ',
        card2LaTeX: '\\mathbf{${fmt(drawAng, maxDec: 1)}^\\circ}',
        card3Title: '3rd Angle',
        card3LaTeX: '\\mathbf{${fmt(compAng, maxDec: 1)}^\\circ}',
        bottomSummaryLaTeX: '\\theta = \\mathbf{${fmt(drawAng, maxDec: 1)}^\\circ}, \\qquad \\text{Complement } (90^\\circ - \\theta) = \\mathbf{${fmt(compAng, maxDec: 1)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: REMAINING ACUTE ANGLES FROM SIDES + SMALLEST ANGLE RULE!
  // (Example 2, Example 7 WAEC, Example 14)
  // ===========================================================================
  static TrigRatioResult _solveAnglesFromSides({
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final bool ha = p1Raw.trim().isNotEmpty;
    final bool hb = p2Raw.trim().isNotEmpty;
    final bool hc = p3Raw.trim().isNotEmpty;
    if ((ha ? 1 : 0) + (hb ? 1 : 0) + (hc ? 1 : 0) < 2) {
      throw const FormatException(
        'Please enter at least 2 sides (e.g. Leg 1 = 5 and Leg 2 = 8, OR Legs 6 & 8 with Hyp 10).',
      );
    }

    late double legA, legB, hypC;
    if (ha && hb && hc) {
      legA = _parsePos(p1Raw, 'Vertical Leg |AC|');
      legB = _parsePos(p2Raw, 'Horizontal Leg |AB|');
      hypC = _parsePos(p3Raw, 'Hypotenuse |BC|');
      final double expH = math.sqrt(legA * legA + legB * legB);
      if ((hypC - expH).abs() > 0.15) {
        throw FormatException(
          'Those 3 sides do not satisfy Pythagoras! For legs ${fmt(legA)} and ${fmt(legB)}, Hypotenuse must be ${fmt(expH)} (leave Hypotenuse blank to auto-calculate!).',
        );
      }
    } else if (ha && hb) {
      legA = _parsePos(p1Raw, 'Vertical Leg |AC|');
      legB = _parsePos(p2Raw, 'Horizontal Leg |AB|');
      hypC = math.sqrt(legA * legA + legB * legB);
    } else if (ha && hc) {
      legA = _parsePos(p1Raw, 'Vertical Leg |AC|');
      hypC = _parsePos(p3Raw, 'Hypotenuse |BC|');
      if (legA >= hypC) throw const FormatException('Hypotenuse MUST be strictly longer than leg |AC|!');
      legB = math.sqrt(hypC * hypC - legA * legA);
    } else {
      legB = _parsePos(p2Raw, 'Horizontal Leg |AB|');
      hypC = _parsePos(p3Raw, 'Hypotenuse |BC|');
      if (legB >= hypC) throw const FormatException('Hypotenuse MUST be strictly longer than leg |AB|!');
      legA = math.sqrt(hypC * hypC - legB * legB);
    }

    final double angB = _radToDeg(math.atan2(legA, legB)); // opposite legA
    final double angC = 90.0 - angB; // opposite legB
    final bool bIsSmallest = legA <= legB;
    final double smallestAng = bIsSmallest ? angB : angC;
    final double largestAcute = bIsSmallest ? angC : angB;
    final double smallestSide = math.min(legA, legB);
    final double otherLeg = math.max(legA, legB);
    final String smallCorner = bIsSmallest ? 'B' : 'C';
    final String otherCorner = bIsSmallest ? 'C' : 'B';

    // Choose cleanest SOH-CAH-TOA ratio directly from the given sides!
    late String chosenFn;
    late String ratioExpr;
    late double ratioVal;
    if (ha && hb) {
      chosenFn = 'tan';
      ratioExpr = '\\frac{${fmt(smallestSide)}}{${fmt(otherLeg)}}';
      ratioVal = smallestSide / otherLeg;
    } else if ((bIsSmallest && ha && hc) || (!bIsSmallest && hb && hc)) {
      chosenFn = 'sin';
      ratioExpr = '\\frac{${fmt(smallestSide)}}{${fmt(hypC)}}';
      ratioVal = smallestSide / hypC;
    } else {
      chosenFn = 'cos';
      ratioExpr = '\\frac{${fmt(otherLeg)}}{${fmt(hypC)}}';
      ratioVal = otherLeg / hypC;
    }

    final List<TrigRatioStep> steps = [
      TrigRatioStep(
        stepNumber: 1,
        ruleUsed: 'WAEC Smallest-Angle Rule (Smallest Angle Faces Smallest Side!)',
        title: 'Step 1: Spot the Smallest Side (\$${fmt(smallestSide)}\\text{ cm}\$) → Smallest Angle Is Opposite It at \$\\hat{$smallCorner}\$!',
        description:
        '• **Golden Geometry Rule:** In EVERY triangle, the **smallest angle** ALWAYS sits directly **opposite the shortest side** (**\$${fmt(smallestSide)}\\text{ cm}\$**)!\n'
            '• Therefore **\$\\hat{$smallCorner}\$** is the smallest angle (and **\$\\hat{A} = 90^\\circ\$** is the largest angle opposite hypotenuse **\$${fmt(hypC)}\\text{ cm}\$**)!',
        mathLinesLaTeX: [
          '\\text{Shortest Side} = ${fmt(smallestSide)}\\text{ cm} \\implies \\text{Smallest Angle is } \\mathbf{\\hat{$smallCorner}}',
        ],
        isRuleRecall: true,
      ),
      TrigRatioStep(
        stepNumber: 2,
        ruleUsed: 'Choose Cleanest SOH-CAH-TOA Ratio ($chosenFn)',
        title: 'Step 2: Apply \$\\$chosenFn\\hat{$smallCorner} = $ratioExpr = ${fmt4(ratioVal)}\$ & Take Inverse!',
        description:
        '• Using the directly given sides (zero intermediate rounding!), write **\$\\$chosenFn\\hat{$smallCorner} = $ratioExpr = ${fmt4(ratioVal)}\$**.\n'
            '• Take **\$\\$chosenFn^{-1}(${fmt4(ratioVal)}) = ${fmt(smallestAng, maxDec: 2)}^\\circ \\approx \\mathbf{${fmt(smallestAng, maxDec: 1)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '\\$chosenFn\\hat{$smallCorner} = $ratioExpr = ${fmt4(ratioVal)}',
          '\\hat{$smallCorner} = \\$chosenFn^{-1}(${fmt4(ratioVal)}) = \\mathbf{${fmt(smallestAng, maxDec: 2)}^\\circ} \\approx \\mathbf{${fmt(smallestAng, maxDec: 1)}^\\circ}',
        ],
      ),
      TrigRatioStep(
        stepNumber: 3,
        ruleUsed: 'Complementary Acute Angle (90° − θ) & 180° Check!',
        title: 'Step 3: Subtract From \$90^\\circ\$ to Find \$\\hat{$otherCorner} = ${fmt(largestAcute, maxDec: 1)}^\\circ\$ & Verify \$180^\\circ\$!',
        description:
        '• **\$\\hat{$otherCorner} = 90^\\circ - ${fmt(smallestAng, maxDec: 2)}^\\circ = ${fmt(largestAcute, maxDec: 2)}^\\circ \\approx \\mathbf{${fmt(largestAcute, maxDec: 1)}^\\circ}\$**!\n'
            '• **Triangle Sum Check:** **\$90^\\circ + ${fmt(smallestAng, maxDec: 1)}^\\circ + ${fmt(largestAcute, maxDec: 1)}^\\circ = 180^\\circ\$** ✓!',
        mathLinesLaTeX: [
          '\\hat{$otherCorner} = 90^\\circ - ${fmt(smallestAng, maxDec: 1)}^\\circ = \\mathbf{${fmt(largestAcute, maxDec: 1)}^\\circ}',
          '90^\\circ + ${fmt(smallestAng, maxDec: 1)}^\\circ + ${fmt(largestAcute, maxDec: 1)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark',
        ],
      ),
    ];

    final double angBRad = math.atan2(legA, legB);
    final double angCRad = math.atan2(-legA, legB);

    final String hTex = '\\textbf{Angles From Sides: } \\hat{$smallCorner} \\approx ${fmt(smallestAng, maxDec: 1)}^\\circ, \\; \\hat{$otherCorner} \\approx ${fmt(largestAcute, maxDec: 1)}^\\circ';
    return TrigRatioResult(
      sctMode: 3,
      ruleRecallTitle: 'Smallest-Angle Rule: Smallest Side Always Faces Smallest Angle!',
      ruleRecallBody: 'Compare the two perpendicular legs first — the **shorter leg** immediately pinpoints the **smallest angle**!',
      finalAnswersLaTeX: {
        'Smallest Angle ∠$smallCorner': '\\mathbf{${fmt(smallestAng, maxDec: 2)}^\\circ} \\; (\\approx ${fmt(smallestAng, maxDec: 1)}^\\circ)',
        'Other Acute ∠$otherCorner': '\\mathbf{${fmt(largestAcute, maxDec: 2)}^\\circ} \\; (\\approx ${fmt(largestAcute, maxDec: 1)}^\\circ)',
        'Hypotenuse |BC|': '${fmt(hypC)}\\text{ cm}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\hat{$smallCorner} \\approx \\mathbf{${fmt(smallestAng, maxDec: 2)}^\\circ}, \\quad \\hat{$otherCorner} \\approx \\mathbf{${fmt(largestAcute, maxDec: 2)}^\\circ}',
      ]),
      steps: steps,
      canvasData: TrigCanvasData(
        totalSteps: steps.length,
        fills: [
          TrigFilledRegion(vertices: [(x: 0, y: 0), (x: legB, y: 0), (x: 0, y: legA)], stepIndex: 1),
        ],
        points: [
          const TrigGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
          TrigGeomPoint(x: legB, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14, isHighlight: bIsSmallest),
          TrigGeomPoint(x: 0, y: legA, label: 'C', stepIndex: 1, labelDx: -14, labelDy: -14, isHighlight: !bIsSmallest),
        ],
        lines: [
          TrigGeomLine(x1: 0, y1: 0, x2: 0, y2: legA, stepIndex: 1, role: bIsSmallest ? TrigLayerRole.oppositeSide : TrigLayerRole.adjacentSide, midLabel: '${fmt(legA)} cm', labelOffsetX: -28, labelOffsetY: 0, activeOnSteps: const [1, 2]),
          TrigGeomLine(x1: 0, y1: 0, x2: legB, y2: 0, stepIndex: 1, role: bIsSmallest ? TrigLayerRole.adjacentSide : TrigLayerRole.oppositeSide, midLabel: '${fmt(legB)} cm', labelOffsetY: 18, activeOnSteps: const [1, 2]),
          TrigGeomLine(x1: 0, y1: legA, x2: legB, y2: 0, stepIndex: 1, role: TrigLayerRole.hypotenuseSide, midLabel: '${fmt(hypC)} cm', labelOffsetX: 26, labelOffsetY: -12),
        ],
        arcs: [
          TrigGeomArc(
            cx: legB,
            cy: 0,
            radius: math.min(legA, legB) * 0.30,
            startAngleRad: math.pi - angBRad,
            sweepAngleRad: angBRad,
            stepIndex: 2,
            role: bIsSmallest ? TrigLayerRole.targetResult : TrigLayerRole.auxiliaryLine,
            label: 'B=${fmt(angB, maxDec: 1)}°',
            labelRadiusOffset: 0.65,
            activeOnSteps: bIsSmallest ? const [2] : const [3],
          ),
          TrigGeomArc(
            cx: 0,
            cy: legA,
            radius: math.min(legA, legB) * 0.30,
            startAngleRad: -math.pi / 2,
            sweepAngleRad: angCRad + math.pi / 2,
            stepIndex: 3,
            role: !bIsSmallest ? TrigLayerRole.targetResult : TrigLayerRole.auxiliaryLine,
            label: 'C=${fmt(angC, maxDec: 1)}°',
            labelRadiusOffset: 0.65,
            activeOnSteps: !bIsSmallest ? const [2] : const [3],
          ),
        ],
        rightAngles: [
          TrigGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(legA, legB) * 0.14, stepIndex: 1),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{Smallest Angle } \\hat{$smallCorner} \\approx ${fmt(smallestAng, maxDec: 2)}^\\circ \\; (\\text{opposite } ${fmt(smallestSide)}\\text{ cm})',
        card1Title: 'Smallest ∠$smallCorner',
        card1LaTeX: '\\mathbf{${fmt(smallestAng, maxDec: 2)}^\\circ}',
        card2Title: 'Other ∠$otherCorner',
        card2LaTeX: '\\mathbf{${fmt(largestAcute, maxDec: 2)}^\\circ}',
        card3Title: 'Sum Check',
        card3LaTeX: '180^\\circ \\; \\checkmark',
        bottomSummaryLaTeX: '\\hat{$smallCorner} \\approx \\mathbf{${fmt(smallestAng, maxDec: 2)}^\\circ}, \\qquad \\hat{$otherCorner} \\approx \\mathbf{${fmt(largestAcute, maxDec: 2)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: GIVEN ONE TRIG RATIO -> UNLOCK ALL RATIOS & EVALUATE EXPRESSIONS!
  // (Example 13b: tan x = 1/2, WAEC Ex. 15.3 #7: sin x = 0.6, Ex. 15.4 #6: tan θ = 8/15)
  // ===========================================================================
  static TrigRatioResult _solveGivenRatioExpression({
    required int variant, // 0 = sin, 1 = cos, 2 = tan
    required int exprPreset, // 0..5
    required String p1Raw,
    required String p4Raw,
    required String p5Raw,
    required String p6Raw,
  }) {
    final String fnName = variant == 0 ? 'sin' : (variant == 1 ? 'cos' : 'tan');
    final frac = _parsePosFraction(p1Raw, 'Given $fnName θ');
    if ((variant == 0 || variant == 1) && frac.num >= frac.den) {
      throw FormatException(
        'For an acute angle, $fnName θ MUST be strictly less than 1 (Numerator < Denominator)!',
      );
    }

    // Build exact right triangle sides (opp, adj, hyp) as exact integers or exact √sq!
    late double opp, adj, hyp;
    late String oppTex, adjTex, hypTex;
    late bool oppExactInt, adjExactInt, hypExactInt;
    late int oppSq, adjSq, hypSq;

    if (variant == 0) {
      // sin θ = opp / hyp
      opp = frac.num.toDouble();
      hyp = frac.den.toDouble();
      oppSq = frac.num * frac.num;
      hypSq = frac.den * frac.den;
      adjSq = hypSq - oppSq;
      adj = math.sqrt(adjSq);
      oppExactInt = true;
      hypExactInt = true;
      adjExactInt = (adj - adj.roundToDouble()).abs() < 1e-9;
      oppTex = '${frac.num}';
      hypTex = '${frac.den}';
      adjTex = _exactSqrtLaTeX(adjSq.toDouble());
    } else if (variant == 1) {
      // cos θ = adj / hyp
      adj = frac.num.toDouble();
      hyp = frac.den.toDouble();
      adjSq = frac.num * frac.num;
      hypSq = frac.den * frac.den;
      oppSq = hypSq - adjSq;
      opp = math.sqrt(oppSq);
      adjExactInt = true;
      hypExactInt = true;
      oppExactInt = (opp - opp.roundToDouble()).abs() < 1e-9;
      adjTex = '${frac.num}';
      hypTex = '${frac.den}';
      oppTex = _exactSqrtLaTeX(oppSq.toDouble());
    } else {
      // tan θ = opp / adj
      opp = frac.num.toDouble();
      adj = frac.den.toDouble();
      oppSq = frac.num * frac.num;
      adjSq = frac.den * frac.den;
      hypSq = oppSq + adjSq;
      hyp = math.sqrt(hypSq);
      oppExactInt = true;
      adjExactInt = true;
      hypExactInt = (hyp - hyp.roundToDouble()).abs() < 1e-9;
      oppTex = '${frac.num}';
      adjTex = '${frac.den}';
      hypTex = _exactSqrtLaTeX(hypSq.toDouble());
    }

    final String sinFracTex = '\\frac{$oppTex}{$hypTex}';
    final String cosFracTex = '\\frac{$adjTex}{$hypTex}';
    final String tanFracTex = '\\frac{$oppTex}{$adjTex}';
    final double sinV = opp / hyp;
    final double cosV = adj / hyp;
    final double tanV = opp / adj;
    final double thetaDeg = _radToDeg(math.atan2(opp, adj));

    final List<TrigRatioStep> steps = [];
    final String fracReduced = _reducedFracLaTeX(frac.num, frac.den);

    steps.add(TrigRatioStep(
      stepNumber: 1,
      ruleUsed: 'Step 1 — Convert Ratio to Fraction & Draw Right Triangle!',
      title: 'Step 1: Write \$\\$fnName\\theta = $fracReduced\$ & Label the Two Known Sides!',
      description:
      '• Convert **\$${p1Raw.trim()}\$** into a reduced fraction: **\$\\$fnName\\theta = $fracReduced\$**.\n'
          '• By SOH-CAH-TOA: ${variant == 0 ? "**OPP = $oppTex** and **HYP = $hypTex**" : (variant == 1 ? "**ADJ = $adjTex** and **HYP = $hypTex**" : "**OPP = $oppTex** and **ADJ = $adjTex**")}.',
      mathLinesLaTeX: ['\\$fnName\\theta = $fracReduced'],
      isRuleRecall: true,
    ));

    final String missingRole = variant == 0 ? 'ADJ' : (variant == 1 ? 'OPP' : 'HYP');
    final String missingTex = variant == 0 ? adjTex : (variant == 1 ? oppTex : hypTex);
    final int missingSq = variant == 0 ? adjSq : (variant == 1 ? oppSq : hypSq);
    final String pythEq = variant == 2
        ? '\\text{HYP}^2 = $oppTex^2 + $adjTex^2 = $oppSq + $adjSq = $hypSq'
        : '$missingRole^2 = $hypTex^2 - ${variant == 0 ? oppTex : adjTex}^2 = $hypSq - ${variant == 0 ? oppSq : adjSq} = $missingSq';

    steps.add(TrigRatioStep(
      stepNumber: 2,
      ruleUsed: "Pythagoras' Theorem (Keep Exact Surds!)",
      title: 'Step 2: Find the Missing 3rd Side ($missingRole) by Pythagoras → \$$missingTex\$!',
      description:
      '• **Zero Premature Rounding:** Keep the exact integer or surd (**\$$missingTex\$**) so surds cancel cleanly in the final expression!',
      mathLinesLaTeX: [
        pythEq,
        '\\therefore \\; \\text{$missingRole} = \\sqrt{$missingSq} = \\mathbf{$missingTex}',
      ],
    ));

    steps.add(TrigRatioStep(
      stepNumber: 3,
      ruleUsed: 'Unlock All 3 Exact Trig Ratios!',
      title: 'Step 3: Read Off Exact \$\\sin\\theta\$, \$\\cos\\theta\$, and \$\\tan\\theta\$ From the Triangle!',
      description: '• Using **OPP = \$$oppTex\$**, **ADJ = \$$adjTex\$**, and **HYP = \$$hypTex\$**:',
      mathLinesLaTeX: [
        '\\sin\\theta = $sinFracTex, \\qquad \\cos\\theta = $cosFracTex, \\qquad \\tan\\theta = $tanFracTex',
      ],
    ));

    String exprTitleTex = '\\text{All 3 Exact Ratios}';
    String evalExactTex = '\\sin\\theta=$sinFracTex, \\; \\cos\\theta=$cosFracTex';
    double? evalDec;
    final Map<String, String> answers = {
      'sin θ': '$sinFracTex \\; (${fmt4(sinV)})',
      'cos θ': '$cosFracTex \\; (${fmt4(cosV)})',
      'tan θ': '$tanFracTex \\; (${fmt4(tanV)})',
    };

    // Evaluate selected WAEC expression with ZERO skipped algebra steps!
    if (exprPreset == 1) {
      // Example 13b: (cos x + sin x) / (2sin x + cos x)
      exprTitleTex = '\\frac{\\cos x + \\sin x}{2\\sin x + \\cos x}';
      evalDec = (cosV + sinV) / (2.0 * sinV + cosV);
      if (oppExactInt && adjExactInt) {
        final int oI = opp.round(), aI = adj.round();
        final int numI = aI + oI;
        final int denI = 2 * oI + aI;
        evalExactTex = _reducedFracLaTeX(numI, denI);
        steps.add(TrigRatioStep(
          stepNumber: 4,
          ruleUsed: 'Substitute Exact Fractions & Cancel Common Denominator ($hypTex)!',
          title: 'Step 4: Substitute Exact Ratios Into \$$exprTitleTex\$ & Cancel \$\\frac{1}{$hypTex}\$!',
          description:
          '• Notice BOTH the numerator and denominator share the exact same denominator **\$$hypTex\$** — it cancels out completely without needing decimals!',
          mathLinesLaTeX: [
            '$exprTitleTex = \\frac{$cosFracTex + $sinFracTex}{2\\left($sinFracTex\\right) + $cosFracTex}',
            '= \\frac{\\frac{$aI + $oI}{$hypTex}}{\\frac{${2 * oI} + $aI}{$hypTex}} = \\frac{$numI}{$denI} = \\mathbf{$evalExactTex} \\; (${fmt(evalDec)})',
          ],
        ));
      } else {
        evalExactTex = fmt(evalDec, maxDec: 4);
        steps.add(TrigRatioStep(
          stepNumber: 4,
          ruleUsed: 'Substitute & Simplify',
          title: 'Step 4: Evaluate \$$exprTitleTex\$!',
          description: '• Substitute exact ratios and simplify:',
          mathLinesLaTeX: ['$exprTitleTex = \\mathbf{$evalExactTex}'],
        ));
      }
      answers['Evaluated Expression'] = '\\mathbf{$evalExactTex} \\; (${fmt(evalDec, maxDec: 4)})';
    } else if (exprPreset == 2) {
      // WAEC Ex. 15.3 #7: 2cos x + 3sin x
      exprTitleTex = '2\\cos x + 3\\sin x';
      evalDec = 2.0 * cosV + 3.0 * sinV;
      if (oppExactInt && adjExactInt && hypExactInt) {
        final int oI = opp.round(), aI = adj.round(), hI = hyp.round();
        final int numI = 2 * aI + 3 * oI;
        evalExactTex = _reducedFracLaTeX(numI, hI);
        steps.add(TrigRatioStep(
          stepNumber: 4,
          ruleUsed: 'Substitute Exact Fractions & Combine Over LCD ($hI)!',
          title: 'Step 4: Evaluate \$2\\cos x + 3\\sin x = $evalExactTex = ${fmt(evalDec)}\$!',
          description:
          '• Substitute **\$\\cos x = $cosFracTex\$** and **\$\\sin x = $sinFracTex\$**, then add numerators over common denominator **\$$hI\$**!',
          mathLinesLaTeX: [
            '2\\cos x + 3\\sin x = 2\\left($cosFracTex\\right) + 3\\left($sinFracTex\\right)',
            '= \\frac{${2 * aI}}{$hI} + \\frac{${3 * oI}}{$hI} = \\frac{$numI}{$hI} = \\mathbf{$evalExactTex} = \\mathbf{${fmt(evalDec)}}',
          ],
        ));
      } else {
        evalExactTex = fmt(evalDec, maxDec: 4);
        steps.add(TrigRatioStep(
          stepNumber: 4,
          ruleUsed: 'Substitute & Evaluate',
          title: 'Step 4: Evaluate \$2\\cos x + 3\\sin x \\approx ${fmt(evalDec, maxDec: 4)}\$!',
          description: '• Substitute **\$\\cos x = ${fmt4(cosV)}\$** and **\$\\sin x = ${fmt4(sinV)}\$**:',
          mathLinesLaTeX: ['2(${fmt4(cosV)}) + 3(${fmt4(sinV)}) = \\mathbf{${fmt(evalDec, maxDec: 4)}}'],
        ));
      }
      answers['2cos x + 3sin x'] = '\\mathbf{$evalExactTex} \\; (${fmt(evalDec, maxDec: 4)})';
    } else if (exprPreset == 3 || exprPreset == 4) {
      // Ex. 15.4 #6a & #6b:
      // 3: (sin θ + cos θ) / [cos θ (1 - cos θ)]
      // 4: (sin θ - 1) / [cos θ (1 - cos θ)]
      final bool isPartA = exprPreset == 3;
      exprTitleTex = isPartA
          ? '\\frac{\\sin\\theta + \\cos\\theta}{\\cos\\theta(1 - \\cos\\theta)}'
          : '\\frac{\\sin\\theta - 1}{\\cos\\theta(1 - \\cos\\theta)}';
      evalDec = isPartA
          ? (sinV + cosV) / (cosV * (1.0 - cosV))
          : (sinV - 1.0) / (cosV * (1.0 - cosV));

      if (oppExactInt && adjExactInt && hypExactInt) {
        final int oI = opp.round(), aI = adj.round(), hI = hyp.round();
        final int topNum = isPartA ? (oI + aI) : (oI - hI);
        final int oneMinusCosNum = hI - aI;
        // (topNum / hI) / [(aI / hI) * (oneMinusCosNum / hI)] = (topNum * hI) / (aI * oneMinusCosNum)
        final int finalNum = topNum * hI;
        final int finalDen = aI * oneMinusCosNum;
        evalExactTex = _reducedFracLaTeX(finalNum, finalDen);
        steps.add(TrigRatioStep(
          stepNumber: 4,
          ruleUsed: 'Simplify Numerator & Denominator Separately, Then Invert & Multiply!',
          title: 'Step 4: Evaluate \$$exprTitleTex = $evalExactTex\$ Step-by-Step!',
          description:
          '• **Numerator:** ${isPartA ? "**\$\\frac{$oI}{$hI} + \\frac{$aI}{$hI} = \\frac{$topNum}{$hI}\$**" : "**\$\\frac{$oI}{$hI} - 1 = \\frac{$oI - $hI}{$hI} = \\frac{$topNum}{$hI}\$**"}.\n'
              '• **Denominator:** **\$1 - \\cos\\theta = 1 - \\frac{$aI}{$hI} = \\frac{$oneMinusCosNum}{$hI}\$**, so **\$\\cos\\theta(1 - \\cos\\theta) = \\frac{$aI}{$hI} \\times \\frac{$oneMinusCosNum}{$hI} = \\frac{${aI * oneMinusCosNum}}{${hI * hI}}\$**.\n'
              '• **Invert & Multiply:** **\$\\frac{$topNum}{$hI} \\times \\frac{${hI * hI}}{${aI * oneMinusCosNum}} = \\frac{$finalNum}{$finalDen} = \\mathbf{$evalExactTex} \\approx ${fmt(evalDec)}\$** ✓!',
          mathLinesLaTeX: [
            '\\text{Numerator} = \\frac{$topNum}{$hI}, \\qquad \\text{Denominator} = \\frac{${aI * oneMinusCosNum}}{${hI * hI}}',
            '$exprTitleTex = \\frac{$topNum}{$hI} \\times \\frac{${hI * hI}}{${aI * oneMinusCosNum}} = \\mathbf{$evalExactTex} \\approx \\mathbf{${fmt(evalDec)}}',
          ],
        ));
      } else {
        evalExactTex = fmt(evalDec, maxDec: 4);
        steps.add(TrigRatioStep(
          stepNumber: 4,
          ruleUsed: 'Substitute & Evaluate',
          title: 'Step 4: Evaluate \$$exprTitleTex \\approx $evalExactTex\$!',
          description: '• Compute numerator and denominator cleanly:',
          mathLinesLaTeX: ['$exprTitleTex \\approx \\mathbf{$evalExactTex}'],
        ));
      }
      answers['Evaluated Result'] = '\\mathbf{$evalExactTex} \\; (${fmt(evalDec, maxDec: 4)})';
    } else if (exprPreset == 5) {
      // Custom linear combination p*sin + q*cos + r*tan
      final double cp = _parseSignedOrZero(p4Raw, 'Coefficient p of sin θ');
      final double cq = _parseSignedOrZero(p5Raw, 'Coefficient q of cos θ');
      final double cr = _parseSignedOrZero(p6Raw, 'Coefficient r of tan θ');
      evalDec = cp * sinV + cq * cosV + cr * tanV;
      exprTitleTex = '${fmt(cp)}\\sin\\theta + ${fmt(cq)}\\cos\\theta + ${fmt(cr)}\\tan\\theta';
      evalExactTex = fmt(evalDec, maxDec: 4);
      steps.add(TrigRatioStep(
        stepNumber: 4,
        ruleUsed: 'Substitute Into Custom Expression',
        title: 'Step 4: Substitute Exact Ratios Into \$$exprTitleTex\$!',
        description:
        '• **\$${fmt(cp)}(${fmt4(sinV)}) + ${fmt(cq)}(${fmt4(cosV)}) + ${fmt(cr)}(${fmt4(tanV)}) = \\mathbf{$evalExactTex}\$**!',
        mathLinesLaTeX: [
          '${fmt(cp)}\\left($sinFracTex\\right) + ${fmt(cq)}\\left($cosFracTex\\right) + ${fmt(cr)}\\left($tanFracTex\\right) \\approx \\mathbf{$evalExactTex}',
        ],
      ));
      answers['Custom Value'] = '\\mathbf{$evalExactTex}';
    }

    final double drawScale = 3.2 / math.max(opp, adj);
    final double dOpp = opp * drawScale;
    final double dAdj = adj * drawScale;

    final String hTex = '\\textbf{Given } \\$fnName\\theta = $fracReduced \\implies $exprTitleTex';
    return TrigRatioResult(
      sctMode: 4,
      variant: variant,
      ruleRecallTitle: 'Golden WAEC Given-Ratio Method: Draw the Right Triangle & Use Exact Pythagoras!',
      ruleRecallBody: 'Never touch decimals too early! Draw the right triangle, solve the 3rd side with exact Pythagoras (**\$$missingTex\$**), and substitute clean fractions!',
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\sin\\theta=$sinFracTex, \\; \\cos\\theta=$cosFracTex, \\; \\tan\\theta=$tanFracTex${evalDec != null ? " \\implies \\mathbf{$evalExactTex}" : ""}',
      ]),
      steps: steps,
      canvasData: TrigCanvasData(
        totalSteps: steps.length,
        fills: [
          TrigFilledRegion(vertices: [(x: 0, y: 0), (x: dAdj, y: 0), (x: 0, y: dOpp)], stepIndex: 1),
        ],
        points: [
          const TrigGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
          TrigGeomPoint(x: dAdj, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14, isHighlight: true),
          TrigGeomPoint(x: 0, y: dOpp, label: 'C', stepIndex: 1, labelDx: -14, labelDy: -14),
        ],
        lines: [
          TrigGeomLine(x1: 0, y1: 0, x2: 0, y2: dOpp, stepIndex: 1, role: TrigLayerRole.oppositeSide, midLabel: 'OPP = $oppTex', labelOffsetX: -32, labelOffsetY: 0, activeOnSteps: variant == 1 ? const [2] : const [1]),
          TrigGeomLine(x1: 0, y1: 0, x2: dAdj, y2: 0, stepIndex: 1, role: TrigLayerRole.adjacentSide, midLabel: 'ADJ = $adjTex', labelOffsetY: 18, activeOnSteps: variant == 0 ? const [2] : const [1]),
          TrigGeomLine(x1: 0, y1: dOpp, x2: dAdj, y2: 0, stepIndex: 1, role: TrigLayerRole.hypotenuseSide, midLabel: 'HYP = $hypTex', labelOffsetX: 28, labelOffsetY: -12, activeOnSteps: variant == 2 ? const [2] : const [1]),
        ],
        arcs: [
          TrigGeomArc(
            cx: dAdj,
            cy: 0,
            radius: math.min(dAdj, dOpp) * 0.34,
            startAngleRad: math.pi - math.atan2(dOpp, dAdj),
            sweepAngleRad: math.atan2(dOpp, dAdj),
            stepIndex: 1,
            role: TrigLayerRole.targetResult,
            label: 'θ≈${fmt(thetaDeg, maxDec: 1)}°',
            labelRadiusOffset: 0.65,
          ),
        ],
        rightAngles: [
          TrigGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(dAdj, dOpp) * 0.16, stepIndex: 1),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{OPP}=$oppTex, \\; \\text{ADJ}=$adjTex, \\; \\text{HYP}=$hypTex',
        card1Title: '3rd Side ($missingRole)',
        card1LaTeX: '\\mathbf{$missingTex}',
        card2Title: 'Exact Ratios',
        card2LaTeX: '\\sin=$sinFracTex, \\; \\cos=$cosFracTex',
        card3Title: evalDec != null ? 'Final Value' : 'tan θ',
        card3LaTeX: evalDec != null ? '\\mathbf{$evalExactTex}' : '\\mathbf{$tanFracTex}',
        bottomSummaryLaTeX: evalDec != null
            ? '$exprTitleTex = \\mathbf{$evalExactTex} \\; (${fmt(evalDec, maxDec: 4)})'
            : '\\sin\\theta=$sinFracTex, \\; \\cos\\theta=$cosFracTex, \\; \\tan\\theta=$tanFracTex',
      ),
    );
  }
}