import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'pythagoras_theorem_models.dart';

class PythagorasTheoremLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC PYTHAGORAS PRESETS (Zero textbook page references)
  // ===========================================================================
  static const List<PythPreset> examPresets = [
    // Mode 0: Formal Proofs Studio
    PythPreset(
      chipLabel: "Proof: Theorem 1 (Altitude & Cosine Proof: y² = x² + z²)",
      pythMode: 0,
      variant: 0,
    ),
    PythPreset(
      chipLabel: "Proof: Rectangle Diagonals (AC² + BD² = 2(AB² + BC²))",
      pythMode: 0,
      variant: 1,
    ),
    PythPreset(
      chipLabel: "Proof: Converse (m²−n², m²+n², 2mn Form a Right Δ!)",
      pythMode: 0,
      variant: 2,
    ),

    // Mode 1: Missing-Side Table & Converse Tester
    PythPreset(
      chipLabel: "Table Triple: Legs 12 cm & 5 cm → Hypotenuse = 13 cm",
      pythMode: 1,
      variant: 0,
      p1: "12",
      p2: "5",
      unit1: "cm",
    ),
    PythPreset(
      chipLabel: "Table Decimal: Leg 7.5 m, Hyp 8.5 m → Missing Leg = 4 m",
      pythMode: 1,
      variant: 0,
      p1: "7.5",
      p3: "8.5",
      unit1: "m",
    ),
    PythPreset(
      chipLabel: "Converse Test: Sides 7, 24, 25 → Right-Angled ✓!",
      pythMode: 1,
      variant: 1,
      p1: "7",
      p2: "24",
      p3: "25",
    ),
    PythPreset(
      chipLabel: "Converse Test: Sides 6, 8, 11 → Obtuse (NOT Right!)",
      pythMode: 1,
      variant: 1,
      p1: "6",
      p2: "8",
      p3: "11",
    ),

    // Mode 2: Composite & Joined Right-Triangle Solvers
    PythPreset(
      chipLabel: "Extended Base Δ: Height 12, Inner 5, Ext 4 → x=13, y=15",
      pythMode: 2,
      variant: 0,
      p1: "12",
      p2: "5",
      p3: "4",
      unit1: "cm",
    ),
    PythPreset(
      chipLabel: "WAEC Shared-Hyp Isosceles: Legs 7 & 1 vs k, k → k = 5 cm",
      pythMode: 2,
      variant: 1,
      p1: "7",
      p2: "1",
      unit1: "cm",
    ),
    PythPreset(
      chipLabel: "Double-Right Quad: Legs 12 & 5, Top 7 → y = 2√30 ≈ 11.0 cm",
      pythMode: 2,
      variant: 2,
      p1: "12",
      p2: "5",
      p3: "7",
      unit1: "cm",
    ),

    // Mode 3: Shapes & Diagonals Applications
    PythPreset(
      chipLabel: "Rhombus Diagonals: 18 cm & 12 cm → Side = 3√13 ≈ 10.82 cm",
      pythMode: 3,
      variant: 0,
      p1: "18",
      p2: "12",
      unit1: "cm",
    ),
    PythPreset(
      chipLabel: "Equilateral Δ Height: Side = 2 cm → Exact Height = √3 cm",
      pythMode: 3,
      variant: 1,
      p1: "2",
      unit1: "cm",
    ),
    PythPreset(
      chipLabel: "Rectangular Lawn: 1.6 m × 3 m → Diagonal = 3.4 m",
      pythMode: 3,
      variant: 2,
      p1: "3",
      p2: "1.6",
      unit1: "m",
    ),
    PythPreset(
      chipLabel: "Rectangular Plot: Diag 220 m, Width 70 m → Length 208.57 m",
      pythMode: 3,
      variant: 2,
      p2: "70",
      p3: "220",
      unit1: "m",
    ),
    PythPreset(
      chipLabel: "Square Diagonal: d = 36 cm → Side = 18√2 ≈ 25.46 cm",
      pythMode: 3,
      variant: 3,
      p1: "36",
      unit1: "cm",
    ),

    // Mode 4: Bearings & Cardinal Directions
    PythPreset(
      chipLabel: "WAEC Cardinal Points: 12 m North & 5 m East → |XY| = 13 m",
      pythMode: 4,
      variant: 0,
      p1: "12",
      unit1: "m",
      p2: "5",
      unit2: "m",
    ),
    PythPreset(
      chipLabel: "Unit Guardrail! Masts: 2 km N/S & 500 m East → 2061.55 m",
      pythMode: 4,
      variant: 0,
      p1: "2",
      unit1: "km",
      p2: "500",
      unit2: "m",
    ),
    PythPreset(
      chipLabel: "Two Helicopters Bearing: 218°(120) & 128°(80), 3 hrs → 432.7 km",
      pythMode: 4,
      variant: 1,
      p1: "218",
      p2: "120",
      p3: "128",
      p4: "80",
      p5: "3",
    ),
    PythPreset(
      chipLabel: "Jet Bearing Return: 96 km on 045°, Then South → 96√2 = 135.76 km",
      pythMode: 4,
      variant: 2,
      p1: "96",
      p2: "45",
      unit1: "km",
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

  /// Formats `val` to exact `sigFigs` significant figures (for WAEC 3 s.f. / 4 s.f. questions!).
  static String fmtSigFigs(double v, int sigFigs) {
    if (v.abs() < 1e-12) return '0';
    final int d = (math.log(v.abs()) / math.ln10).floor() + 1;
    final int dec = math.max(0, sigFigs - d);
    return v.toStringAsFixed(dec);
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
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|=|≠|²|³|⁴|√|Δ|θ)');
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
          case '²':
            out.write('^{2}');
            break;
          case '³':
            out.write('^{3}');
            break;
          case '⁴':
            out.write('^{4}');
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

  static List<String> _buildProtocol(
      String headerTex,
      List<PythStep> steps,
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

  /// Detects classic primitive & scaled Pythagorean triples for student delight!
  static String? _identifyTriple(double a, double b, double c) {
    final List<double> s = [a, b, c]..sort();
    if ((s[0] * s[0] + s[1] * s[1] - s[2] * s[2]).abs() > 1e-4) return null;
    const triples = [
      [3, 4, 5],
      [5, 12, 13],
      [7, 24, 25],
      [8, 15, 17],
      [9, 40, 41],
    ];
    for (final t in triples) {
      final double k = s[0] / t[0];
      if ((s[1] - k * t[1]).abs() < 1e-4 && (s[2] - k * t[2]).abs() < 1e-4) {
        return (k - 1.0).abs() < 1e-4
            ? '${t[0]}–${t[1]}–${t[2]} Triple!'
            : '${t[0]}–${t[1]}–${t[2]} Triple (×${fmt(k)})';
      }
    }
    return null;
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static PythResult solve({
    required int pythMode,
    int variant = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    String p5Raw = '',
    String unit1Raw = 'cm',
    String unit2Raw = 'cm',
  }) {
    final String u1 = unit1Raw.trim().isEmpty ? 'cm' : unit1Raw.trim();
    final String u2 = unit2Raw.trim().isEmpty ? u1 : unit2Raw.trim();
    try {
      switch (pythMode) {
        case 0:
          return _solveFormalProofStudio(variant: variant);
        case 1:
          return _solveTableAndConverse(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            u: u1,
          );
        case 2:
          return _solveCompositeTriangles(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            u: u1,
          );
        case 3:
          return _solveShapesAndDiagonals(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            u: u1,
          );
        case 4:
          return _solveBearingsAndCardinals(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
            p5Raw: p5Raw,
            u1: u1,
            u2: u2,
          );
        default:
          return PythResult.error(
            pythMode: pythMode,
            variant: variant,
            message: 'Unknown Pythagoras mode.',
          );
      }
    } catch (e) {
      return PythResult.error(
        pythMode: pythMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your Pythagoras inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: FORMAL PROOFS STUDIO (Theorem 1, Example 8 & Example 18 Converse!)
  // ===========================================================================
  static PythResult _solveFormalProofStudio({required int variant}) {
    if (variant == 0) {
      // THEOREM 1 (Fig. 15.8): △XYZ with ∠XYZ = 90°, |XY|=z, |YZ|=x, |XZ|=y, YP ⊥ XZ splitting y = r + s!
      const double yx = 0.0, yy = 0.0;
      const double xx = 0.0, xy = 3.0; // z = 3
      const double zx = 4.0, zy = 0.0; // x = 4, y = 5
      // Foot P of perpendicular from Y(0,0) to XZ: t = z^2 / y^2 = 9/25 = 0.36 from X toward Z
      const double px = 0.36 * zx; // 1.44
      const double py = (1.0 - 0.36) * xy; // 1.92

      final double angPY = math.atan2(yy - py, yx - px);
      final double angPX = math.atan2(xy - py, xx - px);

      const proof = PythFormalProof(
        theoremTitle: "Theorem 1: Pythagoras' Theorem (Cosine & Altitude Proof)",
        statementWords:
        'The square on the hypotenuse of a right-angled triangle is equal to the sum of the squares on the other two sides.',
        givenLaTeX:
        '\\triangle XYZ \\text{ with } \\hat{XYZ} = 90^\\circ, \\; |XY|=z, \\; |YZ|=x, \\; |XZ|=y',
        toProveLaTeX: 'y^2 = x^2 + z^2',
        constructionText:
        'Draw perpendicular altitude YP from right-angle corner Y to hypotenuse XZ (YP ⊥ XZ), dividing |XZ| = y into |XP| = r and |PZ| = s (so r + s = y).',
        proofRows: [
          PythProofRow(statementLaTeX: '\\cos\\hat{YXZ} = \\frac{z}{y} \\; (\\triangle XYZ) \\text{ and } \\cos\\hat{YXP} = \\frac{r}{z} \\; (\\triangle YXP)', reasonText: 'Same acute angle at X in two right triangles (CAH = Adj/Hyp — fixes textbook typo!)', stepIndex: 2),
          PythProofRow(statementLaTeX: '\\frac{z}{y} = \\frac{r}{z} \\implies z^2 = ry \\quad \\dots (\\text{V})', reasonText: 'Equate both cos X fractions & cross-multiply', stepIndex: 2),
          PythProofRow(statementLaTeX: '\\cos\\hat{YZX} = \\frac{x}{y} \\; (\\triangle XYZ) \\text{ and } \\cos\\hat{YZP} = \\frac{s}{x} \\; (\\triangle YZP)', reasonText: 'Same acute angle at Z in two right triangles (CAH = Adj/Hyp)', stepIndex: 3),
          PythProofRow(statementLaTeX: '\\frac{x}{y} = \\frac{s}{x} \\implies x^2 = sy \\quad \\dots (\\text{VI})', reasonText: 'Equate both cos Z fractions & cross-multiply', stepIndex: 3),
          PythProofRow(statementLaTeX: 'x^2 + z^2 = sy + ry = y(r + s)', reasonText: 'Add Equations (V) and (VI), then factor out common hypotenuse y', stepIndex: 4),
          PythProofRow(statementLaTeX: '\\text{Since } r + s = |XZ| = y \\implies x^2 + z^2 = y \\times y = y^2', reasonText: 'Substitute r + s = y cleanly! Q.E.D.', stepIndex: 4),
        ],
      );

      final List<PythStep> steps = const [
        PythStep(
          stepNumber: 1,
          ruleUsed: 'Auxiliary Altitude Construction (YP ⊥ XZ)',
          title: 'Step 1: Drop Perpendicular Altitude \$\\overline{YP} \\perp \\overline{XZ}\$ Splitting Hypotenuse \$y = r + s\$!',
          description:
          '• Drawing **\$\\overline{YP} \\perp \\overline{XZ}\$** cuts right **\$\\triangle XYZ\$** into two smaller right triangles (**\$\\triangle YXP\$** and **\$\\triangle YZP\$**) and splits hypotenuse **\$y\$** into **\$r + s = y\$**!',
          mathLinesLaTeX: ['\\overline{YP} \\perp \\overline{XZ}, \\qquad |XP| = r, \\quad |PZ| = s, \\quad r + s = y'],
          isRuleRecall: true,
        ),
        PythStep(
          stepNumber: 2,
          ruleUsed: 'Compare cos X in Large △XYZ & Upper △YXP',
          title: 'Step 2: Equate Both Expressions for \$\\cos X\$ → \$z^2 = ry\$!',
          description:
          '• Both **\$\\triangle XYZ\$** and **\$\\triangle YXP\$** share the **exact same acute angle at \$X\$**!\n'
              '• Using CAH (**Adj / Hyp**): **\$\\cos X = \\frac{z}{y}\$** in large **\$\\triangle XYZ\$**, and **\$\\cos X = \\frac{r}{z}\$** in small **\$\\triangle YXP\$**.\n'
              '• Cross-multiply **\$\\frac{z}{y} = \\frac{r}{z}\$** → **\$z^2 = ry\$**!',
          mathLinesLaTeX: ['\\frac{z}{y} = \\frac{r}{z} \\implies \\mathbf{z^2 = ry} \\qquad \\dots (\\text{V})'],
        ),
        PythStep(
          stepNumber: 3,
          ruleUsed: 'Compare cos Z in Large △XYZ & Lower △YZP',
          title: 'Step 3: Equate Both Expressions for \$\\cos Z\$ → \$x^2 = sy\$!',
          description:
          '• Both **\$\\triangle XYZ\$** and **\$\\triangle YZP\$** share the **exact same acute angle at \$Z\$**!\n'
              '• Using CAH: **\$\\cos Z = \\frac{x}{y}\$** in large **\$\\triangle XYZ\$**, and **\$\\cos Z = \\frac{s}{x}\$** in small **\$\\triangle YZP\$**.\n'
              '• Cross-multiply **\$\\frac{x}{y} = \\frac{s}{x}\$** → **\$x^2 = sy\$**!',
          mathLinesLaTeX: ['\\frac{x}{y} = \\frac{s}{x} \\implies \\mathbf{x^2 = sy} \\qquad \\dots (\\text{VI})'],
        ),
        PythStep(
          stepNumber: 4,
          ruleUsed: 'Add, Factor Out y, & Substitute r + s = y (Q.E.D.)',
          title: 'Step 4: Add Equations (V) & (VI), Factor Out \$y\$, & Replace \$(r + s)\$ With \$y\$!',
          description:
          '• **\$x^2 + z^2 = sy + ry = y(r + s)\$**.\n'
              '• Since **\$r + s = |XZ| = y\$**, substitute **\$y\$** in: **\$x^2 + z^2 = y \\times y = \\mathbf{y^2}\$** ✓ (**Q.E.D.**)!',
          mathLinesLaTeX: [
            'x^2 + z^2 = ry + sy = y(r + s) = y(y)',
            '\\therefore \\; \\mathbf{y^2 = x^2 + z^2} \\quad (\\text{Q.E.D.})',
          ],
        ),
      ];

      const String hTex = "\\textbf{Theorem 1 Formal Proof (Pythagoras): } y^2 = x^2 + z^2";
      return PythResult(
        pythMode: 0,
        variant: 0,
        ruleRecallTitle: "Theorem 1 — Cosine Proof of Pythagoras' Theorem (Fig. 15.8)",
        ruleRecallBody: 'Altitude **\$\\overline{YP} \\perp \\overline{XZ}\$** locks **\$z^2 = ry\$** and **\$x^2 = sy\$** via shared angles **\$\\hat{X}\$** and **\$\\hat{Z}\$**, summing cleanly to **\$y(r+s) = y^2\$**!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Upper Sub-Δ': 'z^2 = ry',
          'Lower Sub-Δ': 'x^2 = sy',
          'Proved Result': '\\mathbf{y^2 = x^2 + z^2} \\; (\\text{Q.E.D.})',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{y^2 = x^2 + z^2} \\; (\\text{Q.E.D.})']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: const [
            PythFilledRegion(vertices: [(x: xx, y: xy), (x: yx, y: yy), (x: px, y: py)], stepIndex: 2, role: PythLayerRole.legA, activeOnSteps: [2]),
            PythFilledRegion(vertices: [(x: zx, y: zy), (x: yx, y: yy), (x: px, y: py)], stepIndex: 3, role: PythLayerRole.legB, activeOnSteps: [3]),
          ],
          points: const [
            PythGeomPoint(x: yx, y: yy, label: 'Y', stepIndex: 1, labelDx: -14, labelDy: 14),
            PythGeomPoint(x: xx, y: xy, label: 'X', stepIndex: 1, labelDx: -14, labelDy: -14),
            PythGeomPoint(x: zx, y: zy, label: 'Z', stepIndex: 1, labelDx: 14, labelDy: 14),
            PythGeomPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: 14, labelDy: -12, isHighlight: true),
          ],
          lines: const [
            PythGeomLine(x1: yx, y1: yy, x2: xx, y2: xy, stepIndex: 1, role: PythLayerRole.legA, midLabel: 'z', labelOffsetX: -18, labelOffsetY: 0, activeOnSteps: [2, 4]),
            PythGeomLine(x1: yx, y1: yy, x2: zx, y2: zy, stepIndex: 1, role: PythLayerRole.legB, midLabel: 'x', labelOffsetY: 16, activeOnSteps: [3, 4]),
            PythGeomLine(x1: xx, y1: xy, x2: px, y2: py, stepIndex: 1, role: PythLayerRole.hypotenuse, midLabel: 'r', labelOffsetX: 14, activeOnSteps: [2, 4]),
            PythGeomLine(x1: px, y1: py, x2: zx, y2: zy, stepIndex: 1, role: PythLayerRole.hypotenuse, midLabel: 's', labelOffsetX: 16, activeOnSteps: [3, 4]),
            PythGeomLine(x1: yx, y1: yy, x2: px, y2: py, stepIndex: 1, role: PythLayerRole.auxiliaryLine, isDashed: true, midLabel: 't ⊥', activeOnSteps: [1]),
          ],
          rightAngles: [
            const PythGeomRightAngle(vx: yx, vy: yy, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.42, stepIndex: 1),
            PythGeomRightAngle(vx: px, vy: py, angle1Rad: angPY, angle2Rad: angPX, sizeWorld: 0.34, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'z^2 = ry \\; \\& \\; x^2 = sy \\implies x^2 + z^2 = y(r+s) = y^2',
          card1Title: 'cos X',
          card1LaTeX: 'z^2 = ry',
          card2Title: 'cos Z',
          card2LaTeX: 'x^2 = sy',
          card3Title: 'Proved',
          card3LaTeX: '\\mathbf{y^2 = x^2 + z^2}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{y^2 = x^2 + z^2} \\quad (\\text{Pythagoras Theorem — Q.E.D.})',
        ),
      );
    } else if (variant == 1) {
      // EXAMPLE 8 (Fig. 15.9): Rectangle ABCD -> Prove AC² + BD² = 2(AB² + BC²) AND clarify AC + BD = 2√(AB²+BC²)!
      const double w = 4.2, h = 2.6;
      const proof = PythFormalProof(
        theoremTitle: 'Rectangle Diagonals Identity (Example 8)',
        statementWords:
        'In rectangle ABCD, find an expression for the sum of the squares of its diagonals (and the sum of their lengths) in terms of sides AB and BC.',
        givenLaTeX: '\\text{Rectangle } ABCD \\text{ with diagonals } \\overline{AC} \\text{ and } \\overline{BD}',
        toProveLaTeX: 'AC^2 + BD^2 = 2(AB^2 + BC^2) \\quad \\text{and} \\quad |AC|+|BD| = 2\\sqrt{AB^2 + BC^2}',
        constructionText: 'Draw both diagonals AC and BD inside rectangle ABCD (all 4 corners = 90°).',
        proofRows: [
          PythProofRow(statementLaTeX: '|AB| = |CD| \\text{ and } |AD| = |BC|', reasonText: 'Opposite sides of rectangle ABCD are equal', stepIndex: 1),
          PythProofRow(statementLaTeX: 'AC^2 = AB^2 + BC^2 \\quad \\dots (\\text{I})', reasonText: 'Pythagoras in right-angled △ABC (∠B = 90°)', stepIndex: 2),
          PythProofRow(statementLaTeX: 'BD^2 = CD^2 + BC^2 \\quad \\dots (\\text{II})', reasonText: 'Pythagoras in right-angled △BCD (∠C = 90°)', stepIndex: 2),
          PythProofRow(statementLaTeX: 'AC^2 + BD^2 = AB^2 + CD^2 + BC^2 + BC^2', reasonText: 'Add Equations (I) and (II) together', stepIndex: 3),
          PythProofRow(statementLaTeX: '= 2AB^2 + 2BC^2 = 2(AB^2 + BC^2)', reasonText: 'Substitute |CD| = |AB| and factor out 2! Q.E.D.', stepIndex: 3),
          PythProofRow(statementLaTeX: '|AC| + |BD| = 2\\sqrt{AB^2 + BC^2}', reasonText: 'Clarification: Sum of diagonal LENGTHS (since |AC| = |BD|)!', stepIndex: 3),
        ],
      );

      final List<PythStep> steps = const [
        PythStep(
          stepNumber: 1,
          ruleUsed: 'Rectangle Properties (Opposite Sides Equal & 90° Corners)',
          title: 'Step 1: Recall Equal Opposite Sides (\$|AB| = |CD|\$) & Equal Diagonals (\$|AC| = |BD|\$)!',
          description: '• In rectangle **\$ABCD\$**, every corner is **\$90^\\circ\$**, **\$|AB| = |CD|\$**, and **\$|AD| = |BC|\$**.',
          mathLinesLaTeX: ['|AB| = |CD|, \\qquad |AD| = |BC|, \\qquad \\hat{B} = \\hat{C} = 90^\\circ'],
          isRuleRecall: true,
        ),
        PythStep(
          stepNumber: 2,
          ruleUsed: 'Pythagoras on Both Right Triangles △ABC & △BCD',
          title: 'Step 2: Write \$AC^2 = AB^2 + BC^2\$ (I) and \$BD^2 = CD^2 + BC^2\$ (II)!',
          description:
          '• In right **\$\\triangle ABC\$**: **\$AC^2 = AB^2 + BC^2\$**.\n'
              '• In right **\$\\triangle BCD\$**: **\$BD^2 = CD^2 + BC^2\$**.',
          mathLinesLaTeX: [
            'AC^2 = AB^2 + BC^2 \\qquad \\dots (\\text{I})',
            'BD^2 = CD^2 + BC^2 \\qquad \\dots (\\text{II})',
          ],
        ),
        PythStep(
          stepNumber: 3,
          ruleUsed: 'Add, Substitute |CD| = |AB|, & Clarify Textbook Wording!',
          title: 'Step 3: Add (I) + (II) → \$AC^2 + BD^2 = 2(AB^2 + BC^2)\$ & Note Sum of Lengths!',
          description:
          '• Adding (I) and (II) and substituting **\$CD = AB\$** gives **\$AC^2 + BD^2 = 2AB^2 + 2BC^2 = \\mathbf{2(AB^2 + BC^2)}\$** ✓!\n'
              '• **Helpful Textbook Clarification:** This proves the sum of the **squares** of the diagonals; if a question strictly asks for the sum of the **lengths** themselves, it is **\$|AC| + |BD| = 2\\sqrt{AB^2 + BC^2}\$**!',
          mathLinesLaTeX: [
            'AC^2 + BD^2 = \\mathbf{2(AB^2 + BC^2)}',
            '\\text{Sum of Lengths: } |AC| + |BD| = \\mathbf{2\\sqrt{AB^2 + BC^2}}',
          ],
        ),
      ];

      const String hTex = '\\textbf{Rectangle Diagonals Proof: } AC^2 + BD^2 = 2(AB^2 + BC^2)';
      return PythResult(
        pythMode: 0,
        variant: 1,
        ruleRecallTitle: 'Both Diagonal Expressions Clarified (Sum of Squares vs. Sum of Lengths!)',
        ruleRecallBody: 'Adding Pythagoras on **\$\\triangle ABC\$** and **\$\\triangle BCD\$** yields **\$AC^2 + BD^2 = 2(AB^2 + BC^2)\$**, while the sum of lengths is **\$2\\sqrt{AB^2 + BC^2}\$**!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Sum of Squares': '\\mathbf{AC^2 + BD^2 = 2(AB^2 + BC^2)}',
          'Sum of Lengths': '|AC| + |BD| = 2\\sqrt{AB^2 + BC^2}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; AC^2 + BD^2 = \\mathbf{2(AB^2 + BC^2)}']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: const [
            PythFilledRegion(vertices: [(x: 0, y: 0), (x: w, y: 0), (x: w, y: h), (x: 0, y: h)], stepIndex: 1),
          ],
          points: const [
            PythGeomPoint(x: 0, y: h, label: 'A', stepIndex: 1, labelDx: -14, labelDy: -14),
            PythGeomPoint(x: w, y: h, label: 'B', stepIndex: 1, labelDx: 14, labelDy: -14),
            PythGeomPoint(x: w, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            PythGeomPoint(x: 0, y: 0, label: 'D', stepIndex: 1, labelDx: -14, labelDy: 14),
          ],
          lines: const [
            PythGeomLine(x1: 0, y1: h, x2: w, y2: h, stepIndex: 1, role: PythLayerRole.legB, equalTickMarks: 1, midLabel: 'AB'),
            PythGeomLine(x1: 0, y1: 0, x2: w, y2: 0, stepIndex: 1, role: PythLayerRole.legB, equalTickMarks: 1, midLabel: 'CD = AB', labelOffsetY: 16),
            PythGeomLine(x1: w, y1: 0, x2: w, y2: h, stepIndex: 1, role: PythLayerRole.legA, equalTickMarks: 2, midLabel: 'BC', labelOffsetX: 18, labelOffsetY: 0),
            PythGeomLine(x1: 0, y1: 0, x2: 0, y2: h, stepIndex: 1, role: PythLayerRole.legA, equalTickMarks: 2),
            PythGeomLine(x1: 0, y1: h, x2: w, y2: 0, stepIndex: 2, role: PythLayerRole.targetResult, isDashed: true, midLabel: 'AC', activeOnSteps: [2, 3]),
            PythGeomLine(x1: w, y1: h, x2: 0, y2: 0, stepIndex: 2, role: PythLayerRole.auxiliaryLine, isDashed: true, midLabel: 'BD', activeOnSteps: [2, 3]),
          ],
          rightAngles: const [
            PythGeomRightAngle(vx: w, vy: h, angle1Rad: math.pi, angle2Rad: -math.pi / 2, sizeWorld: 0.38, stepIndex: 1),
            PythGeomRightAngle(vx: w, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: 0.38, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'AC^2 = AB^2+BC^2, \\; BD^2 = CD^2+BC^2 \\implies AC^2+BD^2 = 2(AB^2+BC^2)',
          card1Title: 'Eq (I)',
          card1LaTeX: 'AC^2=AB^2+BC^2',
          card2Title: 'Eq (II)',
          card2LaTeX: 'BD^2=AB^2+BC^2',
          card3Title: 'Sum of Squares',
          card3LaTeX: '\\mathbf{2(AB^2+BC^2)}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{AC^2 + BD^2 = 2(AB^2 + BC^2)}',
        ),
      );
    } else {
      // Variant 2: EXAMPLE 18 — Algebraic Converse of Pythagoras (m²-n², m²+n², 2mn) — NON-CIRCULAR PROOF!
      const proof = PythFormalProof(
        theoremTitle: 'Algebraic Converse of Pythagoras Proof (Example 18)',
        statementWords:
        'The sides of a triangle are (m² − n²), (m² + n²), and 2mn (where m > n > 0). Prove without assuming the conclusion that it is ALWAYS a right-angled triangle.',
        givenLaTeX: '\\text{Sides } a = m^2 - n^2, \\quad b = 2mn, \\quad c = m^2 + n^2 \\; (m > n > 0)',
        toProveLaTeX: 'a^2 + b^2 = c^2 \\implies \\text{Right-angled triangle (Converse of Pythagoras)}',
        constructionText: 'Identify longest side c = m² + n² (since m² + n² > m² − n²), then compute a² + b² from scratch!',
        proofRows: [
          PythProofRow(statementLaTeX: 'a^2 = (m^2 - n^2)^2 = m^4 - 2m^2n^2 + n^4', reasonText: 'Expand square of binomial: (A − B)² = A² − 2AB + B²', stepIndex: 2),
          PythProofRow(statementLaTeX: 'b^2 = (2mn)^2 = 4m^2n^2', reasonText: 'Square every factor inside the bracket: 2² · m² · n² = 4m²n²', stepIndex: 2),
          PythProofRow(statementLaTeX: 'a^2 + b^2 = m^4 - 2m^2n^2 + n^4 + 4m^2n^2 = m^4 + 2m^2n^2 + n^4', reasonText: 'Combine like middle terms: −2m²n² + 4m²n² = +2m²n²!', stepIndex: 3),
          PythProofRow(statementLaTeX: '= (m^2 + n^2)^2 = c^2', reasonText: 'Factor perfect square trinomial A² + 2AB + B² = (A + B)²!', stepIndex: 3),
          PythProofRow(statementLaTeX: '\\therefore \\; a^2 + b^2 = c^2 \\implies \\triangle \\text{ is right-angled!}', reasonText: 'By the Converse of Pythagoras Theorem! Q.E.D.', stepIndex: 4),
        ],
      );

      final List<PythStep> steps = const [
        PythStep(
          stepNumber: 1,
          ruleUsed: 'Non-Circular Proof Strategy (NEVER Assume a² + b² = c² First!)',
          title: 'Step 1: Spot Longest Side \$c = m^2 + n^2\$ & Start ONLY From \$a^2 + b^2\$!',
          description:
          '• **Why NOT write \$(m^2+n^2)^2 = (m^2-n^2)^2 + (2mn)^2\$ on line 1?** That would assume what we are trying to prove!\n'
              '• Instead, start strictly from the sum of the squares of the two shorter sides: **\$\\text{LHS} = (m^2 - n^2)^2 + (2mn)^2\$** and work forward until it turns into **\$(m^2 + n^2)^2\$**!',
          mathLinesLaTeX: ['\\text{Start From LHS} = (m^2 - n^2)^2 + (2mn)^2'],
          isRuleRecall: true,
        ),
        PythStep(
          stepNumber: 2,
          ruleUsed: 'Expand Both Squares Term-by-Term',
          title: 'Step 2: Expand \$(m^2 - n^2)^2 = m^4 - 2m^2n^2 + n^4\$ & \$(2mn)^2 = 4m^2n^2\$!',
          description:
          '• Use **\$(A - B)^2 = A^2 - 2AB + B^2\$** with **\$A = m^2, B = n^2\$**.\n'
              '• And square every factor in **\$(2mn)^2 = 2^2 m^2 n^2 = 4m^2n^2\$**!',
          mathLinesLaTeX: [
            '(m^2 - n^2)^2 = m^4 - 2m^2n^2 + n^4',
            '(2mn)^2 = 4m^2n^2',
          ],
        ),
        PythStep(
          stepNumber: 3,
          ruleUsed: 'Combine Like Terms & Factor Perfect Square!',
          title: 'Step 3: Combine \$-2m^2n^2 + 4m^2n^2 = +2m^2n^2\$ & Factor Back Into \$(m^2 + n^2)^2\$!',
          description:
          '• Watch the middle sign flip from **\$-2\$** to **\$+2\$**: **\$m^4 + 2m^2n^2 + n^4 = (m^2 + n^2)^2 = c^2\$**!',
          mathLinesLaTeX: [
            '\\text{LHS} = m^4 + (-2 + 4)m^2n^2 + n^4 = m^4 + 2m^2n^2 + n^4',
            '= \\mathbf{(m^2 + n^2)^2} = \\text{RHS} \\; (c^2)',
          ],
        ),
        PythStep(
          stepNumber: 4,
          ruleUsed: 'Converse of Pythagoras (Q.E.D. + Live Triple Check!)',
          title: 'Step 4: Conclude Right-Angled Triangle by the Converse of Pythagoras!',
          description:
          '• Because **\$a^2 + b^2 = c^2\$** holds identically, the **Converse of Pythagoras** proves the triangle is **ALWAYS right-angled** ✓!\n'
              '• *(Try \$m=2, n=1\$: sides are \$2^2-1^2=3\$, \$2(2)(1)=4\$, \$2^2+1^2=5\$ — Euclid\'s Pythagorean-triple generator!)*',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\text{The triangle is ALWAYS right-angled!}} \\quad (\\text{Q.E.D.})'],
        ),
      ];

      const String hTex = '\\textbf{Algebraic Converse Proof: } (m^2 - n^2)^2 + (2mn)^2 = (m^2 + n^2)^2';
      return PythResult(
        pythMode: 0,
        variant: 2,
        ruleRecallTitle: 'Euclid\'s Pythagorean-Triple Formula — Non-Circular Algebraic Proof!',
        ruleRecallBody: 'Always start strictly from **LHS = \$(m^2-n^2)^2 + (2mn)^2\$** and expand step-by-step until you factor out **\$(m^2+n^2)^2\$**!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Expanded LHS': 'm^4 + 2m^2n^2 + n^4',
          'Factored Result': '\\mathbf{(m^2 + n^2)^2} = c^2',
          'Verdict': '\\mathbf{\\text{Right-Angled } \\triangle \\; (\\text{Converse})}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; (m^2-n^2)^2 + (2mn)^2 = (m^2+n^2)^2 \\implies \\text{Right-angled } \\triangle \\; (\\text{Q.E.D.})']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: const [
            PythFilledRegion(vertices: [(x: 0, y: 0), (x: 4.0, y: 0), (x: 0, y: 3.0)], stepIndex: 1),
          ],
          points: const [
            PythGeomPoint(x: 0, y: 0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
            PythGeomPoint(x: 4.0, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            PythGeomPoint(x: 0, y: 3.0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: -14),
          ],
          lines: const [
            PythGeomLine(x1: 0, y1: 0, x2: 0, y2: 3.0, stepIndex: 1, role: PythLayerRole.legA, midLabel: 'm² − n²', labelOffsetX: -32, labelOffsetY: 0, activeOnSteps: [2]),
            PythGeomLine(x1: 0, y1: 0, x2: 4.0, y2: 0, stepIndex: 1, role: PythLayerRole.legB, midLabel: '2mn', labelOffsetY: 18, activeOnSteps: [2]),
            PythGeomLine(x1: 0, y1: 3.0, x2: 4.0, y2: 0, stepIndex: 1, role: PythLayerRole.targetResult, midLabel: 'm² + n² (Hyp)', labelOffsetX: 34, labelOffsetY: -12, activeOnSteps: [3, 4]),
          ],
          rightAngles: const [
            PythGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.42, stepIndex: 4, activeOnSteps: [4]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '-2m^2n^2 + 4m^2n^2 = +2m^2n^2 \\implies (m^2 + n^2)^2',
          card1Title: 'Legs',
          card1LaTeX: 'm^2-n^2, \\; 2mn',
          card2Title: 'Longest Side',
          card2LaTeX: 'm^2 + n^2',
          card3Title: 'Verdict',
          card3LaTeX: '\\mathbf{\\text{Right } \\triangle \\; \\checkmark}',
          bottomSummaryLaTeX: '\\therefore \\; (m^2 - n^2)^2 + (2mn)^2 = \\mathbf{(m^2 + n^2)^2} \\; (\\text{Q.E.D.})',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 1: MISSING-SIDE TABLE (Table 15.3) & CONVERSE RIGHT-ANGLE TESTER
  // ===========================================================================
  static PythResult _solveTableAndConverse({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String u,
  }) {
    final String uTex = _escTexText(u);
    final List<PythStep> steps = [];

    if (variant == 0) {
      // Missing-Side Table Solver (Table 15.3: leave any ONE of Leg a, Leg b, Hyp c empty!)
      final bool ha = p1Raw.trim().isNotEmpty;
      final bool hb = p2Raw.trim().isNotEmpty;
      final bool hc = p3Raw.trim().isNotEmpty;
      if ((ha ? 1 : 0) + (hb ? 1 : 0) + (hc ? 1 : 0) != 2) {
        throw const FormatException(
          'Enter ANY 2 sides (First Leg, Second Leg, or Hypotenuse) and leave the 1 unknown box blank!',
        );
      }

      late double a, b, c, targetSq, targetVal;
      late String targetName, surdTex;
      if (!hc) {
        a = _parsePos(p1Raw, 'First Side a');
        b = _parsePos(p2Raw, 'Second Side b');
        targetSq = a * a + b * b;
        c = math.sqrt(targetSq);
        targetVal = c;
        targetName = 'Hypotenuse c';
        surdTex = _exactSqrtLaTeX(targetSq);

        steps.add(PythStep(
          stepNumber: 1,
          ruleUsed: "Pythagoras (Finding Hypotenuse → ADD Squares!)",
          title: 'Step 1: Square Both Legs & ADD Them Together!',
          description:
          '• **\$${fmt(a)}^2 = ${fmt(a * a)}\$** and **\$${fmt(b)}^2 = ${fmt(b * b)}\$** → **\$c^2 = ${fmt(a * a)} + ${fmt(b * b)} = \\mathbf{${fmt(targetSq)}}\$**!',
          mathLinesLaTeX: ['c^2 = ${fmt(a)}^2 + ${fmt(b)}^2 = ${fmt(a * a)} + ${fmt(b * b)} = \\mathbf{${fmt(targetSq)}}'],
          isRuleRecall: true,
        ));
        steps.add(PythStep(
          stepNumber: 2,
          ruleUsed: 'Take Positive Square Root',
          title: 'Step 2: Take Square Root → \$c = $surdTex \\approx ${fmt(c)}\\text{ $uTex}\$!',
          description: '• **\$c = \\sqrt{${fmt(targetSq)}} = \\mathbf{$surdTex \\approx ${fmt(c)}\\text{ $uTex}}\$**!',
          mathLinesLaTeX: ['c = \\sqrt{${fmt(targetSq)}} = \\mathbf{$surdTex} \\approx \\mathbf{${fmt(c)}\\text{ $uTex}}'],
        ));
      } else {
        c = _parsePos(p3Raw, 'Hypotenuse c');
        final double known = ha ? _parsePos(p1Raw, 'First Side') : _parsePos(p2Raw, 'Second Side');
        if (known >= c) {
          throw FormatException('Hypotenuse (${fmt(c)}) MUST be strictly longer than leg (${fmt(known)})!');
        }
        targetSq = c * c - known * known;
        targetVal = math.sqrt(targetSq);
        if (!ha) {
          a = targetVal;
          b = known;
          targetName = 'First Side a';
        } else {
          a = known;
          b = targetVal;
          targetName = 'Second Side b';
        }
        surdTex = _exactSqrtLaTeX(targetSq);

        steps.add(PythStep(
          stepNumber: 1,
          ruleUsed: "Pythagoras (Finding Shorter Leg → SUBTRACT Squares!)",
          title: 'Step 1: Subtract Known Leg Squared From Hypotenuse Squared!',
          description:
          '• **\$${fmt(c)}^2 = ${fmt(c * c)}\$** and **\$${fmt(known)}^2 = ${fmt(known * known)}\$** → **\$\\text{Leg}^2 = ${fmt(c * c)} - ${fmt(known * known)} = \\mathbf{${fmt(targetSq)}}\$**!',
          mathLinesLaTeX: ['\\text{Leg}^2 = ${fmt(c)}^2 - ${fmt(known)}^2 = ${fmt(c * c)} - ${fmt(known * known)} = \\mathbf{${fmt(targetSq)}}'],
          isRuleRecall: true,
        ));
        steps.add(PythStep(
          stepNumber: 2,
          ruleUsed: 'Take Positive Square Root',
          title: 'Step 2: Take Square Root → \$$targetName = $surdTex \\approx ${fmt(targetVal)}\\text{ $uTex}\$!',
          description: '• **\$\\sqrt{${fmt(targetSq)}} = \\mathbf{$surdTex \\approx ${fmt(targetVal)}\\text{ $uTex}}\$**!',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\text{$targetName} = $surdTex \\approx ${fmt(targetVal)}\\text{ $uTex}}'],
        ));
      }

      final String? triple = _identifyTriple(a, b, c);
      final double dSc = 3.4 / math.max(a, b);
      final String hTex = '\\textbf{Pythagoras Table Solver: } ${fmt(a)}^2 + ${fmt(b)}^2 = ${fmt(c)}^2';
      return PythResult(
        pythMode: 1,
        variant: 0,
        ruleRecallTitle: triple != null ? 'Famous Pythagorean Triple Spotted: $triple' : 'ADD for Hypotenuse • SUBTRACT for Shorter Leg!',
        ruleRecallBody: 'Always check whether the missing side sits **opposite \$90^\\circ\$** (Hypotenuse → **ADD**) or **next to \$90^\\circ\$** (Leg → **SUBTRACT**)!',
        finalAnswersLaTeX: {
          targetName: '\\mathbf{$surdTex \\approx ${fmt(targetVal)}\\text{ $uTex}}',
          if (triple != null) 'Triple Bonus': '\\mathbf{\\text{${_escTexText(triple)}}}',
          'Check': '${fmt(a)}^2 + ${fmt(b)}^2 = ${fmt(c * c)} \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{\\text{$targetName} = $surdTex \\approx ${fmt(targetVal)}\\text{ $uTex}}']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: [PythFilledRegion(vertices: [(x: 0, y: 0), (x: b * dSc, y: 0), (x: 0, y: a * dSc)], stepIndex: 1)],
          points: [
            const PythGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            PythGeomPoint(x: b * dSc, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
            PythGeomPoint(x: 0, y: a * dSc, label: 'C', stepIndex: 1, labelDx: -14, labelDy: -14),
          ],
          lines: [
            PythGeomLine(x1: 0, y1: 0, x2: 0, y2: a * dSc, stepIndex: 1, role: !ha ? PythLayerRole.targetResult : PythLayerRole.legA, midLabel: 'a=${fmt(a)} $u', labelOffsetX: -32, labelOffsetY: 0),
            PythGeomLine(x1: 0, y1: 0, x2: b * dSc, y2: 0, stepIndex: 1, role: !hb ? PythLayerRole.targetResult : PythLayerRole.legB, midLabel: 'b=${fmt(b)} $u', labelOffsetY: 18),
            PythGeomLine(x1: 0, y1: a * dSc, x2: b * dSc, y2: 0, stepIndex: 1, role: !hc ? PythLayerRole.targetResult : PythLayerRole.hypotenuse, midLabel: 'c=${fmt(c)} $u', labelOffsetX: 30, labelOffsetY: -12),
          ],
          rightAngles: [PythGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(a, b) * dSc * 0.16, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: triple != null ? '\\text{${_escTexText(triple)}}' : '\\text{$targetName} = $surdTex \\approx ${fmt(targetVal)}\\text{ $uTex}',
          card1Title: 'Legs (a, b)',
          card1LaTeX: '${fmt(a)}, \\; ${fmt(b)}',
          card2Title: 'Hypotenuse c',
          card2LaTeX: '\\mathbf{${fmt(c)}}',
          card3Title: 'Exact Surd',
          card3LaTeX: '\\mathbf{$surdTex}',
          bottomSummaryLaTeX: '\\text{$targetName} = \\mathbf{$surdTex \\approx ${fmt(targetVal)}\\text{ $uTex}}',
        ),
      );
    } else {
      // Variant 1: Converse Right-Angle Tester (Corollary: compare c² vs a² + b²!)
      final double s1 = _parsePos(p1Raw, 'Side 1');
      final double s2 = _parsePos(p2Raw, 'Side 2');
      final double s3 = _parsePos(p3Raw, 'Side 3');
      final List<double> sorted = [s1, s2, s3]..sort();
      final double a = sorted[0], b = sorted[1], c = sorted[2];
      if (a + b <= c + 1e-9) {
        throw FormatException(
          'Impossible Triangle! Sum of two shorter sides (${fmt(a)} + ${fmt(b)} = ${fmt(a + b)}) must strictly exceed longest side (${fmt(c)})!',
        );
      }

      final double sumLegSq = a * a + b * b;
      final double hypSq = c * c;
      final bool isRight = (hypSq - sumLegSq).abs() < 1e-4;
      final bool isAcute = hypSq < sumLegSq - 1e-4;
      final String verdict = isRight
          ? 'RIGHT-ANGLED TRIANGLE ✓'
          : (isAcute ? 'ACUTE-ANGLED TRIANGLE (Not Right)' : 'OBTUSE-ANGLED TRIANGLE (Not Right)');
      final String cmpSym = isRight ? '=' : (isAcute ? '<' : '>');
      final double largestAngDeg = _radToDeg(math.acos(((a * a + b * b - c * c) / (2 * a * b)).clamp(-1.0, 1.0)));

      steps.add(PythStep(
        stepNumber: 1,
        ruleUsed: 'Identify Longest Side c First!',
        title: 'Step 1: Sort Sides to Identify Longest Side \$c = ${fmt(c)}\$ (Potential Hypotenuse)!',
        description: '• Sorted sides: **\$a = ${fmt(a)}\$**, **\$b = ${fmt(b)}\$**, and longest side **\$c = ${fmt(c)}\$**.',
        mathLinesLaTeX: ['a = ${fmt(a)}, \\qquad b = ${fmt(b)}, \\qquad c = \\mathbf{${fmt(c)}} \\; (\\text{longest})'],
        isRuleRecall: true,
      ));
      steps.add(PythStep(
        stepNumber: 2,
        ruleUsed: 'Compute c² and (a² + b²) Separately!',
        title: 'Step 2: Compare \$c^2 = ${fmt(hypSq)}\$ Against \$a^2 + b^2 = ${fmt(sumLegSq)}\$!',
        description:
        '• **Longest side squared:** **\$c^2 = ${fmt(c)}^2 = \\mathbf{${fmt(hypSq)}}\$**.\n'
            '• **Sum of other two squares:** **\$a^2 + b^2 = ${fmt(a)}^2 + ${fmt(b)}^2 = ${fmt(a * a)} + ${fmt(b * b)} = \\mathbf{${fmt(sumLegSq)}}\$**!',
        mathLinesLaTeX: [
          'c^2 = ${fmt(c)}^2 = \\mathbf{${fmt(hypSq)}}',
          'a^2 + b^2 = ${fmt(a * a)} + ${fmt(b * b)} = \\mathbf{${fmt(sumLegSq)}}',
        ],
      ));
      steps.add(PythStep(
        stepNumber: 3,
        ruleUsed: 'Converse of Pythagoras Verdict',
        title: 'Step 3: Since \$${fmt(hypSq)} $cmpSym ${fmt(sumLegSq)}\$ → **$verdict**!',
        description: isRight
            ? '• Because **\$c^2 = a^2 + b^2\$** exactly, the **Converse of Pythagoras** guarantees the largest angle (opposite **\$${fmt(c)}\$**) is **exact \$90^\\circ\$** ✓!'
            : '• Because **\$c^2 $cmpSym a^2 + b^2\$**, the triangle is **NOT right-angled** (its largest angle opposite **\$${fmt(c)}\$** measures **\$${fmt(largestAngDeg, maxDec: 1)}^\\circ\$**)!',
        mathLinesLaTeX: [
          'c^2 $cmpSym a^2 + b^2 \\implies \\mathbf{\\text{${_escTexText(verdict)}}} \\; (\\text{Max } \\angle = ${fmt(largestAngDeg, maxDec: 1)}^\\circ)',
        ],
      ));

      final double drawX = (b * b + c * c - a * a) / (2 * b);
      final double drawY = math.sqrt(math.max(0.01, c * c - drawX * drawX));
      final String hTex = '\\textbf{Converse of Pythagoras Test: } ${fmt(a)}, \\; ${fmt(b)}, \\; ${fmt(c)}';

      return PythResult(
        pythMode: 1,
        variant: 1,
        ruleRecallTitle: 'Converse of Pythagoras: c² = a²+b² (Right) • c² < a²+b² (Acute) • c² > a²+b² (Obtuse)',
        ruleRecallBody: 'Always square the **longest side** alone and compare it to the sum of squares of the two shorter sides!',
        finalAnswersLaTeX: {
          'c² vs a² + b²': '${fmt(hypSq)} $cmpSym ${fmt(sumLegSq)}',
          'Largest Angle': '\\mathbf{${fmt(largestAngDeg, maxDec: 1)}^\\circ}',
          'Verdict': '\\mathbf{\\text{${_escTexText(verdict)}}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['c^2 $cmpSym a^2 + b^2 \\implies \\mathbf{\\text{${_escTexText(verdict)}}}']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: [
            PythFilledRegion(
              vertices: [(x: 0, y: 0), (x: b, y: 0), (x: b - drawX, y: drawY)],
              stepIndex: 1,
              role: isRight ? PythLayerRole.targetResult : PythLayerRole.warningCheck,
            ),
          ],
          points: [
            const PythGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            PythGeomPoint(x: b, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14, isHighlight: true),
            PythGeomPoint(x: b - drawX, y: drawY, label: 'C', stepIndex: 1, labelDx: 0, labelDy: -16),
          ],
          lines: [
            PythGeomLine(x1: 0, y1: 0, x2: b, y2: 0, stepIndex: 1, role: PythLayerRole.legB, midLabel: 'b=${fmt(b)}', labelOffsetY: 16),
            PythGeomLine(x1: b, y1: 0, x2: b - drawX, y2: drawY, stepIndex: 1, role: PythLayerRole.legA, midLabel: 'a=${fmt(a)}', labelOffsetX: 20),
            PythGeomLine(x1: 0, y1: 0, x2: b - drawX, y2: drawY, stepIndex: 1, role: isRight ? PythLayerRole.targetResult : PythLayerRole.warningCheck, midLabel: 'c=${fmt(c)} (Longest)', labelOffsetX: -32),
          ],
          rightAngles: isRight
              ? [PythGeomRightAngle(vx: b, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: math.min(a, b) * 0.16, stepIndex: 3)]
              : const [],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'c^2 = ${fmt(hypSq)} $cmpSym a^2 + b^2 = ${fmt(sumLegSq)}',
          card1Title: 'Longest c²',
          card1LaTeX: '${fmt(hypSq)}',
          card2Title: 'a² + b²',
          card2LaTeX: '${fmt(sumLegSq)}',
          card3Title: 'Largest ∠',
          card3LaTeX: '\\mathbf{${fmt(largestAngDeg, maxDec: 1)}^\\circ}',
          bottomSummaryLaTeX: '\\mathbf{\\text{${_escTexText(verdict)}}}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 2: COMPOSITE & JOINED RIGHT TRIANGLES (Ex. 9, Ex. 10 WAEC, Ex. 15.4 #2e/#5)
  // ===========================================================================
  static PythResult _solveCompositeTriangles({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String u,
  }) {
    final String uTex = _escTexText(u);
    final List<PythStep> steps = [];

    if (variant == 0) {
      // Example 9 (Fig. 15.10): Height h (12), Inner Base b1 (5), Extension b2 (4) -> x = 13, y = 15!
      final double h = _parsePos(p1Raw, 'Vertical Height');
      final double b1 = _parsePos(p2Raw, 'Inner Base Segment');
      final double b2 = _parsePos(p3Raw, 'Base Extension');
      final double fullBase = b1 + b2;
      final double xSq = h * h + b1 * b1;
      final double ySq = h * h + fullBase * fullBase;
      final double x = math.sqrt(xSq);
      final double y = math.sqrt(ySq);
      final String xSurd = _exactSqrtLaTeX(xSq);
      final String ySurd = _exactSqrtLaTeX(ySq);

      steps.add(PythStep(
        stepNumber: 1,
        ruleUsed: 'Pythagoras in Inner Right Triangle → x',
        title: 'Step 1: Solve Inner Right Triangle (Legs \$${fmt(h)}\$ & \$${fmt(b1)}\$) → \$x = $xSurd \\approx ${fmt(x)}\\text{ $uTex}\$!',
        description: '• **\$x^2 = ${fmt(h)}^2 + ${fmt(b1)}^2 = ${fmt(h * h)} + ${fmt(b1 * b1)} = ${fmt(xSq)} \\implies x = \\mathbf{$xSurd \\approx ${fmt(x)}\\text{ $uTex}}\$**!',
        mathLinesLaTeX: ['x^2 = ${fmt(h)}^2 + ${fmt(b1)}^2 = ${fmt(xSq)} \\implies x = \\mathbf{$xSurd} \\approx \\mathbf{${fmt(x)}\\text{ $uTex}}'],
        isRuleRecall: true,
      ));
      steps.add(PythStep(
        stepNumber: 2,
        ruleUsed: 'Add Full Base First, Then Pythagoras in Outer Right Triangle → y!',
        title: 'Step 2: Add Full Base (\$${fmt(b1)} + ${fmt(b2)} = ${fmt(fullBase)}\$) → \$y = $ySurd \\approx ${fmt(y)}\\text{ $uTex}\$!',
        description:
        '• **Exam Trap Avoided:** Never use just **\$${fmt(b2)}\$** alone — the outer right triangle\'s full horizontal leg is **\$${fmt(b1)} + ${fmt(b2)} = \\mathbf{${fmt(fullBase)}\\text{ $uTex}}\$**!\n'
            '• **\$y^2 = ${fmt(h)}^2 + ${fmt(fullBase)}^2 = ${fmt(h * h)} + ${fmt(fullBase * fullBase)} = ${fmt(ySq)} \\implies y = \\mathbf{$ySurd \\approx ${fmt(y)}\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: [
          '\\text{Full Base} = ${fmt(b1)} + ${fmt(b2)} = ${fmt(fullBase)}\\text{ $uTex}',
          'y^2 = ${fmt(h)}^2 + ${fmt(fullBase)}^2 = ${fmt(ySq)} \\implies y = \\mathbf{$ySurd} \\approx \\mathbf{${fmt(y)}\\text{ $uTex}}',
        ],
      ));

      final String hTex = '\\textbf{Extended-Base Double Right } \\triangle: \\; h=${fmt(h)}, \\; b_1=${fmt(b1)}, \\; b_2=${fmt(b2)}';
      return PythResult(
        pythMode: 2,
        variant: 0,
        ruleRecallTitle: 'Always Use Full Base (b₁ + b₂) for the Outer Right Triangle!',
        ruleRecallBody: 'Apply Pythagoras to the **inner right triangle** for **\$x\$**, then add **\$b_1 + b_2\$** to get the full leg of the **outer right triangle** for **\$y\$**!',
        finalAnswersLaTeX: {
          'Inner Hypotenuse x': '\\mathbf{$xSurd \\approx ${fmt(x)}\\text{ $uTex}}',
          'Outer Hypotenuse y': '\\mathbf{$ySurd \\approx ${fmt(y)}\\text{ $uTex}}',
          'Full Base': '${fmt(fullBase)}\\text{ $uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; x = \\mathbf{$xSurd}, \\quad y = \\mathbf{$ySurd}']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: [PythFilledRegion(vertices: [(x: 0, y: 0), (x: fullBase, y: 0), (x: 0, y: h)], stepIndex: 1)],
          points: [
            const PythGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            PythGeomPoint(x: b1, y: 0, label: 'D', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            PythGeomPoint(x: fullBase, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            PythGeomPoint(x: 0, y: h, label: 'B', stepIndex: 1, labelDx: -14, labelDy: -14),
          ],
          lines: [
            PythGeomLine(x1: 0, y1: 0, x2: 0, y2: h, stepIndex: 1, role: PythLayerRole.legA, midLabel: '${fmt(h)} $u', labelOffsetX: -28, labelOffsetY: 0),
            PythGeomLine(x1: 0, y1: 0, x2: b1, y2: 0, stepIndex: 1, role: PythLayerRole.legB, midLabel: '${fmt(b1)} $u', labelOffsetY: 18),
            PythGeomLine(x1: b1, y1: 0, x2: fullBase, y2: 0, stepIndex: 1, role: PythLayerRole.auxiliaryLine, midLabel: '${fmt(b2)} $u', labelOffsetY: 18),
            PythGeomLine(x1: 0, y1: h, x2: b1, y2: 0, stepIndex: 1, role: PythLayerRole.auxiliaryLine, isDashed: true, midLabel: 'x=${fmt(x)}', activeOnSteps: const [1]),
            PythGeomLine(x1: 0, y1: h, x2: fullBase, y2: 0, stepIndex: 2, role: PythLayerRole.targetResult, midLabel: 'y=${fmt(y)}', labelOffsetX: 24, activeOnSteps: const [2]),
          ],
          rightAngles: [PythGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: h * 0.14, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'x = $xSurd \\approx ${fmt(x)}\\text{ $uTex}, \\quad y = $ySurd \\approx ${fmt(y)}\\text{ $uTex}',
          card1Title: 'Solved x',
          card1LaTeX: '\\mathbf{$xSurd}',
          card2Title: 'Full Base',
          card2LaTeX: '${fmt(fullBase)}\\text{ $uTex}',
          card3Title: 'Solved y',
          card3LaTeX: '\\mathbf{$ySurd}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = $xSurd \\; (${fmt(x)}\\text{ $uTex})}, \\quad \\mathbf{y = $ySurd \\; (${fmt(y)}\\text{ $uTex})}',
        ),
      );
    } else if (variant == 1) {
      // Example 10 WAEC (Fig. 15.11): Shared-Hypotenuse Isosceles Pair (Legs a=7, b=1 vs k, k -> 2k² = 50 -> k = 5 cm!)
      final double a = _parsePos(p1Raw, 'First Known Leg');
      final double b = _parsePos(p2Raw, 'Second Known Leg');
      final double hypSq = a * a + b * b;
      final double kSq = hypSq / 2.0;
      final double k = math.sqrt(kSq);
      final String kSurd = _exactSqrtLaTeX(kSq);
      final String hypSurd = _exactSqrtLaTeX(hypSq);

      steps.add(PythStep(
        stepNumber: 1,
        ruleUsed: 'Equate Both Expressions for the Shared Hypotenuse Squared!',
        title: 'Step 1: Write Shared Hypotenuse Squared From BOTH Right Triangles → \$k^2 + k^2 = ${fmt(a)}^2 + ${fmt(b)}^2\$!',
        description:
        '• Both right-angled triangles share the **EXACT SAME middle hypotenuse \$d\$**!\n'
            '• Upper-left isosceles right triangle: **\$d^2 = k^2 + k^2 = 2k^2\$**.\n'
            '• Lower-right triangle: **\$d^2 = ${fmt(a)}^2 + ${fmt(b)}^2 = ${fmt(a * a)} + ${fmt(b * b)} = \\mathbf{${fmt(hypSq)}}\$**!',
        mathLinesLaTeX: [
          'k^2 + k^2 = ${fmt(a)}^2 + ${fmt(b)}^2',
          '2k^2 = ${fmt(a * a)} + ${fmt(b * b)} = \\mathbf{${fmt(hypSq)}}',
        ],
        isRuleRecall: true,
      ));
      steps.add(PythStep(
        stepNumber: 2,
        ruleUsed: 'Divide by 2 & Take Positive Square Root!',
        title: 'Step 2: Divide by 2 (\$k^2 = ${fmt(kSq)}\$) & Take Square Root → \$k = $kSurd \\approx ${fmt(k)}\\text{ $uTex}\$!',
        description:
        '• **\$k^2 = \\frac{${fmt(hypSq)}}{2} = ${fmt(kSq)} \\implies k = \\sqrt{${fmt(kSq)}} = \\mathbf{$kSurd \\approx ${fmt(k)}\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: [
          'k^2 = \\frac{${fmt(hypSq)}}{2} = ${fmt(kSq)}',
          '\\therefore \\; k = \\sqrt{${fmt(kSq)}} = \\mathbf{$kSurd} \\approx \\mathbf{${fmt(k)}\\text{ $uTex}}',
        ],
      ));

      final double diag = math.sqrt(hypSq);
      final double rx = (a * a) / diag, ry = -(a * b) / diag;
      final double lx = diag / 2.0, ly = diag / 2.0;

      final String hTex = '\\textbf{WAEC Shared-Hypotenuse Pair: } 2k^2 = ${fmt(a)}^2 + ${fmt(b)}^2 \\implies k = $kSurd';
      return PythResult(
        pythMode: 2,
        variant: 1,
        ruleRecallTitle: 'WAEC Shared-Hypotenuse Trick: Equate d² Directly (Skip Unneeded Roots!)',
        ruleRecallBody: 'Set **\$k^2 + k^2 = a^2 + b^2\$** directly so you never deal with messy intermediate decimals!',
        finalAnswersLaTeX: {
          'Solved Side k': '\\mathbf{$kSurd \\approx ${fmt(k)}\\text{ $uTex}}',
          'Shared Hypotenuse': '$hypSurd \\approx ${fmt(diag)}\\text{ $uTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{k = $kSurd \\approx ${fmt(k)}\\text{ $uTex}}']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: [
            PythFilledRegion(vertices: [(x: 0, y: 0), (x: diag, y: 0), (x: lx, y: ly)], stepIndex: 1, role: PythLayerRole.targetResult),
            PythFilledRegion(vertices: [(x: 0, y: 0), (x: diag, y: 0), (x: rx, y: ry)], stepIndex: 1, role: PythLayerRole.legB),
          ],
          points: [
            const PythGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 4),
            PythGeomPoint(x: diag, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 4),
            PythGeomPoint(x: lx, y: ly, label: 'B', stepIndex: 1, labelDx: 0, labelDy: -16, isHighlight: true),
            PythGeomPoint(x: rx, y: ry, label: 'D', stepIndex: 1, labelDx: 12, labelDy: 14),
          ],
          lines: [
            PythGeomLine(x1: 0, y1: 0, x2: diag, y2: 0, stepIndex: 1, role: PythLayerRole.auxiliaryLine, isDashed: true, midLabel: 'Shared d=$hypSurd'),
            PythGeomLine(x1: 0, y1: 0, x2: lx, y2: ly, stepIndex: 1, role: PythLayerRole.targetResult, equalTickMarks: 1, midLabel: 'k=${fmt(k)}', labelOffsetX: -20, activeOnSteps: const [1, 2]),
            PythGeomLine(x1: lx, y1: ly, x2: diag, y2: 0, stepIndex: 1, role: PythLayerRole.targetResult, equalTickMarks: 1, midLabel: 'k=${fmt(k)}', labelOffsetX: 20, activeOnSteps: const [1, 2]),
            PythGeomLine(x1: 0, y1: 0, x2: rx, y2: ry, stepIndex: 1, role: PythLayerRole.legA, midLabel: '${fmt(a)} $u', labelOffsetY: 16),
            PythGeomLine(x1: rx, y1: ry, x2: diag, y2: 0, stepIndex: 1, role: PythLayerRole.legB, midLabel: '${fmt(b)} $u', labelOffsetX: 18, labelOffsetY: 12),
          ],
          rightAngles: [
            PythGeomRightAngle(vx: lx, vy: ly, angle1Rad: math.atan2(-ly, -lx), angle2Rad: math.atan2(-ly, diag - lx), sizeWorld: diag * 0.08, stepIndex: 1),
            PythGeomRightAngle(vx: rx, vy: ry, angle1Rad: math.atan2(-ry, -rx), angle2Rad: math.atan2(-ry, diag - rx), sizeWorld: diag * 0.08, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '2k^2 = ${fmt(hypSq)} \\implies k^2 = ${fmt(kSq)} \\implies k = $kSurd',
          card1Title: 'Shared d²',
          card1LaTeX: '${fmt(hypSq)}',
          card2Title: 'k² = d²/2',
          card2LaTeX: '${fmt(kSq)}',
          card3Title: 'Solved k',
          card3LaTeX: '\\mathbf{$kSurd}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{k = $kSurd \\approx ${fmt(k)}\\text{ $uTex}}',
        ),
      );
    } else {
      // Variant 2: Ex. 15.4 #2e & #5 (Fig. 15.28) — Double-Right Quadrilateral Bridge (12 & 5 -> 13 -> with 7 -> y = 2√30 ≈ 11.0 cm [3 s.f.]!)
      final double a = _parsePos(p1Raw, 'First Triangle Leg 1');
      final double b = _parsePos(p2Raw, 'First Triangle Leg 2');
      final double topLeg = _parsePos(p3Raw, 'Second Triangle Known Leg');
      final double diagSq = a * a + b * b;
      final double diag = math.sqrt(diagSq);
      if (topLeg >= diag) {
        throw FormatException(
          'Known leg of 2nd triangle (${fmt(topLeg)}) MUST be strictly shorter than shared diagonal (${fmt(diag)})!',
        );
      }
      final double ySq = diagSq - topLeg * topLeg;
      final double y = math.sqrt(ySq);
      final String diagSurd = _exactSqrtLaTeX(diagSq);
      final String ySurd = _exactSqrtLaTeX(ySq);
      final String y3sf = fmtSigFigs(y, 3);

      steps.add(PythStep(
        stepNumber: 1,
        ruleUsed: 'Pythagoras in Lower-Left Right Triangle → Shared Diagonal d!',
        title: 'Step 1: Find Shared Diagonal \$d\$ From Legs \$${fmt(a)}\$ & \$${fmt(b)}\$ → \$d = $diagSurd \\approx ${fmt(diag)}\\text{ $uTex}\$!',
        description:
        '• **\$d^2 = ${fmt(a)}^2 + ${fmt(b)}^2 = ${fmt(a * a)} + ${fmt(b * b)} = \\mathbf{${fmt(diagSq)}}\$** → **\$d = \\mathbf{$diagSurd \\approx ${fmt(diag)}\\text{ $uTex}}\$**!',
        mathLinesLaTeX: ['d^2 = ${fmt(a)}^2 + ${fmt(b)}^2 = ${fmt(diagSq)} \\implies d = \\mathbf{$diagSurd}'],
        isRuleRecall: true,
      ));
      steps.add(PythStep(
        stepNumber: 2,
        ruleUsed: 'Pythagoras in Upper-Right Triangle (Use Exact d²!)',
        title: 'Step 2: Subtract \$${fmt(topLeg)}^2\$ From Exact \$d^2 = ${fmt(diagSq)}\$ → \$y = $ySurd \\approx $y3sf\\text{ $uTex}\$ (3 s.f.)!',
        description:
        '• **\$y^2 = d^2 - ${fmt(topLeg)}^2 = ${fmt(diagSq)} - ${fmt(topLeg * topLeg)} = ${fmt(ySq)}\$**.\n'
            '• Exact surd: **\$y = \\sqrt{${fmt(ySq)}} = \\mathbf{$ySurd}\$** → **\$${fmt(y)}\\text{ $uTex}\$** (to 3 significant figures: **\$$y3sf\\text{ $uTex}\$**) ✓!',
        mathLinesLaTeX: [
          'y^2 = ${fmt(diagSq)} - ${fmt(topLeg * topLeg)} = ${fmt(ySq)}',
          '\\therefore \\; y = \\mathbf{$ySurd} \\approx \\mathbf{$y3sf\\text{ $uTex}} \\; (\\text{3 s.f.})',
        ],
      ));

      // Place vertical leg a on left (0,0)-(0,a), base b on bottom (0,0)-(b,0), shared diag from (0,a) to (b,0), 2nd triangle upper-right!
      final double ux = b / diag, uy = -a / diag; // unit vector from (0,a) to (b,0)
      final double nx = -uy, ny = ux; // outward normal pointing upper-right
      final double proj = (topLeg * topLeg) / diag;
      final double alt = (topLeg * y) / diag;
      final double topRx = proj * ux + alt * nx;
      final double topRy = a + proj * uy + alt * ny;

      final String hTex = '\\textbf{Double-Right Quad Bridge: } d=$diagSurd \\implies y=$ySurd \\approx $y3sf\\text{ $uTex}';
      return PythResult(
        pythMode: 2,
        variant: 2,
        ruleRecallTitle: '2-Triangle Diagonal Bridge (Keep Exact d² Between Steps!)',
        ruleRecallBody: 'Find exact **\$d^2 = ${fmt(diagSq)}\$** from the first right triangle, then subtract **\$${fmt(topLeg)}^2\$** in the second right triangle!',
        finalAnswersLaTeX: {
          'Shared Diagonal d': '$diagSurd \\approx ${fmt(diag)}\\text{ $uTex}',
          'Exact Surd y': '\\mathbf{$ySurd\\text{ $uTex}}',
          'y to 3 s.f.': '\\mathbf{$y3sf\\text{ $uTex}} \\; (${fmt(y, maxDec: 3)})',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{y = $ySurd \\approx $y3sf\\text{ $uTex}} \\; (\\text{3 s.f.})']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: [
            PythFilledRegion(vertices: [(x: 0, y: 0), (x: b, y: 0), (x: 0, y: a)], stepIndex: 1, role: PythLayerRole.legB),
            PythFilledRegion(vertices: [(x: 0, y: a), (x: b, y: 0), (x: topRx, y: topRy)], stepIndex: 2, role: PythLayerRole.targetResult),
          ],
          points: [
            const PythGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            PythGeomPoint(x: b, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
            PythGeomPoint(x: 0, y: a, label: 'D', stepIndex: 1, labelDx: -14, labelDy: -14),
            PythGeomPoint(x: topRx, y: topRy, label: 'C', stepIndex: 2, labelDx: 14, labelDy: -12, isHighlight: true),
          ],
          lines: [
            PythGeomLine(x1: 0, y1: 0, x2: 0, y2: a, stepIndex: 1, role: PythLayerRole.legA, midLabel: '${fmt(a)} $u', labelOffsetX: -28, labelOffsetY: 0),
            PythGeomLine(x1: 0, y1: 0, x2: b, y2: 0, stepIndex: 1, role: PythLayerRole.legB, midLabel: '${fmt(b)} $u', labelOffsetY: 18),
            PythGeomLine(x1: 0, y1: a, x2: b, y2: 0, stepIndex: 1, role: PythLayerRole.auxiliaryLine, isDashed: true, midLabel: 'd=$diagSurd', activeOnSteps: const [1, 2]),
            PythGeomLine(x1: 0, y1: a, x2: topRx, y2: topRy, stepIndex: 2, role: PythLayerRole.legB, midLabel: '${fmt(topLeg)} $u'),
            PythGeomLine(x1: topRx, y1: topRy, x2: b, y2: 0, stepIndex: 2, role: PythLayerRole.targetResult, midLabel: 'y≈$y3sf $u', labelOffsetX: 30, labelOffsetY: 0, activeOnSteps: const [2]),
          ],
          rightAngles: [
            PythGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(a, b) * 0.20, stepIndex: 1),
            PythGeomRightAngle(vx: topRx, vy: topRy, angle1Rad: math.atan2(a - topRy, -topRx), angle2Rad: math.atan2(-topRy, b - topRx), sizeWorld: math.min(a, b) * 0.20, stepIndex: 2),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'd^2=${fmt(diagSq)} \\implies y=\\sqrt{${fmt(ySq)}}=$ySurd \\approx $y3sf\\text{ $uTex}',
          card1Title: 'Diagonal d',
          card1LaTeX: '$diagSurd',
          card2Title: 'Exact Surd y',
          card2LaTeX: '\\mathbf{$ySurd}',
          card3Title: 'y (3 s.f.)',
          card3LaTeX: '\\mathbf{$y3sf\\text{ $uTex}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{y = $ySurd \\approx $y3sf\\text{ $uTex}} \\; (\\text{3 s.f.})',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 3: SHAPES & DIAGONALS APPLICATIONS (Ex. 15, Ex. 15.2 #2–#4, Ex. 15.3 #5, Ex. 15.4 #7)
  // ===========================================================================
  static PythResult _solveShapesAndDiagonals({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String u,
  }) {
    final String uTex = _escTexText(u);
    final List<PythStep> steps = [];

    if (variant == 0) {
      // Rhombus Diagonals -> Side (Ex. 15: 8 & 6 -> 5; Ex. 15.2 #2: 18 & 12 -> 3√13 ≈ 10.82 cm)
      final double d1 = _parsePos(p1Raw, 'First Diagonal d₁');
      final double d2 = _parsePos(p2Raw, 'Second Diagonal d₂');
      final double h1 = d1 / 2.0, h2 = d2 / 2.0;
      final double sSq = h1 * h1 + h2 * h2;
      final double s = math.sqrt(sSq);
      final String surd = _exactSqrtLaTeX(sSq);

      steps.add(PythStep(
        stepNumber: 1,
        ruleUsed: 'Rhombus Property: Diagonals Bisect at 90°!',
        title: 'Step 1: Halve BOTH Diagonals (\$${fmt(d1)} \\div 2 = ${fmt(h1)}\$ & \$${fmt(d2)} \\div 2 = ${fmt(h2)}\$)!',
        description: '• The two diagonals divide the rhombus into **4 congruent right-angled triangles** with legs **\$${fmt(h1)}\$** and **\$${fmt(h2)}\$**!',
        mathLinesLaTeX: ['\\frac{d_1}{2} = \\mathbf{${fmt(h1)}}, \\qquad \\frac{d_2}{2} = \\mathbf{${fmt(h2)}}'],
        isRuleRecall: true,
      ));
      steps.add(PythStep(
        stepNumber: 2,
        ruleUsed: "Pythagoras' Theorem → Rhombus Side s!",
        title: 'Step 2: Solve \$s = \\sqrt{${fmt(h1)}^2 + ${fmt(h2)}^2} = $surd \\approx ${fmt(s)}\\text{ $uTex}\$!',
        description: '• **\$s^2 = ${fmt(h1 * h1)} + ${fmt(h2 * h2)} = ${fmt(sSq)} \\implies s = \\mathbf{$surd \\approx ${fmt(s)}\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: ['s = \\sqrt{${fmt(sSq)}} = \\mathbf{$surd} \\approx \\mathbf{${fmt(s)}\\text{ $uTex}}'],
      ));

      final String hTex = '\\textbf{Rhombus Diagonals: } d_1=${fmt(d1)}, \\; d_2=${fmt(d2)}\\text{ $uTex}';
      return PythResult(
        pythMode: 3,
        variant: 0,
        ruleRecallTitle: 'Always Halve BOTH Rhombus Diagonals Before Applying Pythagoras!',
        ruleRecallBody: 'Half-diagonals **\$${fmt(h1)}\$** and **\$${fmt(h2)}\$** form the legs of a right-angled triangle whose hypotenuse is the rhombus side!',
        finalAnswersLaTeX: {
          'Side Length s': '\\mathbf{$surd \\approx ${fmt(s)}\\text{ $uTex}}',
          'Perimeter (4s)': '${fmt(4 * s)}\\text{ $uTex}',
          'Area (½ d₁ d₂)': '${fmt(0.5 * d1 * d2)}\\text{ $uTex}^2',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{s = $surd \\approx ${fmt(s)}\\text{ $uTex}}']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: [PythFilledRegion(vertices: [(x: -h1, y: 0), (x: 0, y: h2), (x: h1, y: 0), (x: 0, y: -h2)], stepIndex: 1)],
          points: [
            PythGeomPoint(x: -h1, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 4),
            PythGeomPoint(x: 0, y: h2, label: 'B', stepIndex: 1, labelDx: 0, labelDy: -16),
            PythGeomPoint(x: h1, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 4),
            PythGeomPoint(x: 0, y: -h2, label: 'D', stepIndex: 1, labelDx: 0, labelDy: 16),
            const PythGeomPoint(x: 0, y: 0, label: 'T', stepIndex: 1, labelDx: 12, labelDy: 14, isHighlight: true),
          ],
          lines: [
            PythGeomLine(x1: -h1, y1: 0, x2: h1, y2: 0, stepIndex: 1, role: PythLayerRole.legB, isDashed: true, midLabel: '½d₁=${fmt(h1)}', labelOffsetY: 16),
            PythGeomLine(x1: 0, y1: -h2, x2: 0, y2: h2, stepIndex: 1, role: PythLayerRole.legA, isDashed: true, midLabel: '½d₂=${fmt(h2)}'),
            PythGeomLine(x1: 0, y1: h2, x2: h1, y2: 0, stepIndex: 1, role: PythLayerRole.targetResult, equalTickMarks: 1, midLabel: 's≈${fmt(s)}', activeOnSteps: const [2]),
            PythGeomLine(x1: h1, y1: 0, x2: 0, y2: -h2, stepIndex: 1, role: PythLayerRole.hypotenuse, equalTickMarks: 1),
            PythGeomLine(x1: 0, y1: -h2, x2: -h1, y2: 0, stepIndex: 1, role: PythLayerRole.hypotenuse, equalTickMarks: 1),
            PythGeomLine(x1: -h1, y1: 0, x2: 0, y2: h2, stepIndex: 1, role: PythLayerRole.hypotenuse, equalTickMarks: 1),
          ],
          rightAngles: [PythGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(h1, h2) * 0.22, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: 's = \\sqrt{${fmt(h1)}^2 + ${fmt(h2)}^2} = $surd \\approx ${fmt(s)}\\text{ $uTex}',
          card1Title: 'Half-Diags',
          card1LaTeX: '${fmt(h1)}, \\; ${fmt(h2)}',
          card2Title: 'Exact Surd',
          card2LaTeX: '\\mathbf{$surd}',
          card3Title: 'Decimal Side',
          card3LaTeX: '\\mathbf{${fmt(s)}\\text{ $uTex}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Side } s = $surd \\approx ${fmt(s)}\\text{ $uTex}}',
        ),
      );
    } else if (variant == 1) {
      // Equilateral Triangle Height (Ex. 15.2 #3: Side = 2 cm -> Height = √3 ≈ 1.73 cm!)
      final double s = _parsePos(p1Raw, 'Equilateral Triangle Side');
      final double half = s / 2.0;
      final double hSq = s * s - half * half;
      final double h = math.sqrt(hSq);
      final String surdH = _exactSqrtLaTeX(hSq);

      steps.add(PythStep(
        stepNumber: 1,
        ruleUsed: 'Axis of Symmetry Bisects Base at 90°!',
        title: 'Step 1: Drop Altitude \$h\$ to Midpoint of Base → Half-Base = \$${fmt(half)}\\text{ $uTex}\$!',
        description: '• Altitude **\$h\$** splits the equilateral triangle into two right triangles with hypotenuse **\$${fmt(s)}\$** and base leg **\$${fmt(half)}\$**!',
        mathLinesLaTeX: ['\\text{Hyp} = ${fmt(s)}, \\qquad \\text{Half-Base} = \\frac{${fmt(s)}}{2} = \\mathbf{${fmt(half)}}'],
        isRuleRecall: true,
      ));
      steps.add(PythStep(
        stepNumber: 2,
        ruleUsed: "Pythagoras' Theorem → Exact Height!",
        title: 'Step 2: Solve \$h = \\sqrt{${fmt(s)}^2 - ${fmt(half)}^2} = $surdH \\approx ${fmt(h)}\\text{ $uTex}\$!',
        description: '• **\$h^2 = ${fmt(s * s)} - ${fmt(half * half)} = ${fmt(hSq)} \\implies h = \\mathbf{$surdH \\approx ${fmt(h)}\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: ['h = \\sqrt{${fmt(hSq)}} = \\mathbf{$surdH} \\approx \\mathbf{${fmt(h)}\\text{ $uTex}}'],
      ));

      final String hTex = '\\textbf{Equilateral Triangle Height: } s = ${fmt(s)}\\text{ $uTex} \\implies h = $surdH';
      return PythResult(
        pythMode: 3,
        variant: 1,
        ruleRecallTitle: 'Equilateral Height Formula: h = (s/2)√3!',
        ruleRecallBody: 'Halving the base turns any equilateral triangle into a **\$30^\\circ\\text{–}60^\\circ\\text{–}90^\\circ\$** right triangle!',
        finalAnswersLaTeX: {
          'Exact Height h': '\\mathbf{$surdH\\text{ $uTex}}',
          'Decimal Height': '\\mathbf{${fmt(h)}\\text{ $uTex}}',
          'Area (½ s h)': '${fmt(0.5 * s * h)}\\text{ $uTex}^2',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{h = $surdH \\approx ${fmt(h)}\\text{ $uTex}}']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: [PythFilledRegion(vertices: [(x: -half, y: 0), (x: half, y: 0), (x: 0, y: h)], stepIndex: 1)],
          points: [
            PythGeomPoint(x: -half, y: 0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
            PythGeomPoint(x: half, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            const PythGeomPoint(x: 0, y: 0, label: 'M', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            PythGeomPoint(x: 0, y: h, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
          ],
          lines: [
            PythGeomLine(x1: -half, y1: 0, x2: half, y2: 0, stepIndex: 1, role: PythLayerRole.legB, midLabel: '½s=${fmt(half)}', labelOffsetY: 16),
            PythGeomLine(x1: -half, y1: 0, x2: 0, y2: h, stepIndex: 1, role: PythLayerRole.hypotenuse, equalTickMarks: 1, midLabel: '${fmt(s)} $u'),
            PythGeomLine(x1: half, y1: 0, x2: 0, y2: h, stepIndex: 1, role: PythLayerRole.hypotenuse, equalTickMarks: 1, midLabel: '${fmt(s)} $u'),
            PythGeomLine(x1: 0, y1: 0, x2: 0, y2: h, stepIndex: 1, role: PythLayerRole.targetResult, isDashed: true, midLabel: 'h=$surdH', activeOnSteps: const [2]),
          ],
          rightAngles: [PythGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: half * 0.22, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'h = \\sqrt{${fmt(s)}^2 - ${fmt(half)}^2} = $surdH \\approx ${fmt(h)}\\text{ $uTex}',
          card1Title: 'Side s',
          card1LaTeX: '${fmt(s)}\\text{ $uTex}',
          card2Title: 'Exact Height',
          card2LaTeX: '\\mathbf{$surdH}',
          card3Title: 'Decimal',
          card3LaTeX: '\\mathbf{${fmt(h)}\\text{ $uTex}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{h = $surdH \\approx ${fmt(h)}\\text{ $uTex}}',
        ),
      );
    } else if (variant == 2) {
      // Rectangle Sides <-> Diagonal (Ex. 15.2 #4: 3 m & 1.6 m -> 3.4 m; Ex. 15.4 #7: Diag 220 m, Width 70 m -> Length!)
      final bool hL = p1Raw.trim().isNotEmpty;
      final bool hW = p2Raw.trim().isNotEmpty;
      final bool hD = p3Raw.trim().isNotEmpty;
      if ((hL ? 1 : 0) + (hW ? 1 : 0) + (hD ? 1 : 0) != 2) {
        throw const FormatException(
          'Enter ANY 2 of {Length, Width, Diagonal} and leave the 1 unknown box blank!',
        );
      }

      late double len, wid, diag, targetSq, targetVal;
      late String targetName, surdTex;
      if (!hD) {
        len = _parsePos(p1Raw, 'Length L');
        wid = _parsePos(p2Raw, 'Width W');
        targetSq = len * len + wid * wid;
        diag = math.sqrt(targetSq);
        targetVal = diag;
        targetName = 'Diagonal d';
        surdTex = _exactSqrtLaTeX(targetSq);
        steps.add(PythStep(
          stepNumber: 1,
          ruleUsed: 'Rectangle Diagonal = Hypotenuse of Right Triangle',
          title: 'Step 1: Compute \$d^2 = ${fmt(len)}^2 + ${fmt(wid)}^2 = ${fmt(targetSq)}\$ → \$d = ${fmt(diag)}\\text{ $uTex}\$!',
          description: '• **\$d = \\sqrt{${fmt(len * len)} + ${fmt(wid * wid)}} = \\sqrt{${fmt(targetSq)}} = \\mathbf{$surdTex \\approx ${fmt(diag)}\\text{ $uTex}}\$** ✓!',
          mathLinesLaTeX: ['d = \\sqrt{${fmt(targetSq)}} = \\mathbf{$surdTex} \\approx \\mathbf{${fmt(diag)}\\text{ $uTex}}'],
          isRuleRecall: true,
        ));
      } else {
        diag = _parsePos(p3Raw, 'Diagonal d');
        final double known = hL ? _parsePos(p1Raw, 'Length') : _parsePos(p2Raw, 'Width');
        if (known >= diag) {
          throw FormatException('Diagonal (${fmt(diag)}) MUST be strictly longer than side (${fmt(known)})!');
        }
        targetSq = diag * diag - known * known;
        targetVal = math.sqrt(targetSq);
        if (!hL) {
          len = targetVal;
          wid = known;
          targetName = 'Length L';
        } else {
          len = known;
          wid = targetVal;
          targetName = 'Width W';
        }
        surdTex = _exactSqrtLaTeX(targetSq);
        steps.add(PythStep(
          stepNumber: 1,
          ruleUsed: 'Rectangle Diagonal (Find Missing Side → SUBTRACT!)',
          title: 'Step 1: Subtract Known Side² From Diagonal² → \$$targetName = $surdTex \\approx ${fmt(targetVal)}\\text{ $uTex}\$!',
          description:
          '• **\$${fmt(diag)}^2 - ${fmt(known)}^2 = ${fmt(diag * diag)} - ${fmt(known * known)} = ${fmt(targetSq)}\$**.\n'
              '• **\$$targetName = \\sqrt{${fmt(targetSq)}} = \\mathbf{$surdTex \\approx ${fmt(targetVal)}\\text{ $uTex}}\$** ✓!',
          mathLinesLaTeX: ['\\text{$targetName} = \\sqrt{${fmt(targetSq)}} = \\mathbf{$surdTex} \\approx \\mathbf{${fmt(targetVal)}\\text{ $uTex}}'],
          isRuleRecall: true,
        ));
      }

      final double dSc = 3.6 / math.max(len, wid);
      final String hTex = '\\textbf{Rectangle Diagonal Solver: } L=${fmt(len)}, \\; W=${fmt(wid)}, \\; d=${fmt(diag)}\\text{ $uTex}';
      return PythResult(
        pythMode: 3,
        variant: 2,
        ruleRecallTitle: 'Every Rectangle Diagonal Forms Two Congruent Right Triangles!',
        ruleRecallBody: 'Use **\$L^2 + W^2 = d^2\$** cleanly — ADD to find diagonal, SUBTRACT to find length or width!',
        finalAnswersLaTeX: {
          targetName: '\\mathbf{$surdTex \\approx ${fmt(targetVal)}\\text{ $uTex}}',
          'Area (L × W)': '${fmt(len * wid)}\\text{ $uTex}^2',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{\\text{$targetName} = $surdTex \\approx ${fmt(targetVal)}\\text{ $uTex}}']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: [PythFilledRegion(vertices: [(x: 0, y: 0), (x: len * dSc, y: 0), (x: len * dSc, y: wid * dSc), (x: 0, y: wid * dSc)], stepIndex: 1)],
          points: [
            const PythGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            PythGeomPoint(x: len * dSc, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
            PythGeomPoint(x: len * dSc, y: wid * dSc, label: 'C', stepIndex: 1, labelDx: 14, labelDy: -14),
            PythGeomPoint(x: 0, y: wid * dSc, label: 'D', stepIndex: 1, labelDx: -14, labelDy: -14),
          ],
          lines: [
            PythGeomLine(x1: 0, y1: 0, x2: len * dSc, y2: 0, stepIndex: 1, role: !hL ? PythLayerRole.targetResult : PythLayerRole.legB, midLabel: 'L=${fmt(len)} $u', labelOffsetY: 18),
            PythGeomLine(x1: len * dSc, y1: 0, x2: len * dSc, y2: wid * dSc, stepIndex: 1, role: !hW ? PythLayerRole.targetResult : PythLayerRole.legA, midLabel: 'W=${fmt(wid)} $u', labelOffsetX: 34, labelOffsetY: 0),
            PythGeomLine(x1: len * dSc, y1: wid * dSc, x2: 0, y2: wid * dSc, stepIndex: 1, role: PythLayerRole.guideline),
            PythGeomLine(x1: 0, y1: wid * dSc, x2: 0, y2: 0, stepIndex: 1, role: PythLayerRole.guideline),
            PythGeomLine(x1: 0, y1: 0, x2: len * dSc, y2: wid * dSc, stepIndex: 1, role: !hD ? PythLayerRole.targetResult : PythLayerRole.hypotenuse, isDashed: true, midLabel: 'd=${fmt(diag)} $u'),
          ],
          rightAngles: [PythGeomRightAngle(vx: len * dSc, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: math.min(len, wid) * dSc * 0.16, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: '${fmt(len)}^2 + ${fmt(wid)}^2 = ${fmt(diag)}^2',
          card1Title: 'Length L',
          card1LaTeX: '${fmt(len)}\\text{ $uTex}',
          card2Title: 'Width W',
          card2LaTeX: '${fmt(wid)}\\text{ $uTex}',
          card3Title: 'Diagonal d',
          card3LaTeX: '\\mathbf{${fmt(diag)}\\text{ $uTex}}',
          bottomSummaryLaTeX: '\\text{$targetName} = \\mathbf{$surdTex \\approx ${fmt(targetVal)}\\text{ $uTex}}',
        ),
      );
    } else {
      // Variant 3: Square Diagonal -> Side & Area (Ex. 15.3 #5: d = 36 cm -> s = 18√2 ≈ 25.46 cm!)
      final double d = _parsePos(p1Raw, 'Square Diagonal d');
      final double sSq = (d * d) / 2.0;
      final double s = math.sqrt(sSq);
      final String surdS = _exactSqrtLaTeX(sSq);

      steps.add(PythStep(
        stepNumber: 1,
        ruleUsed: 'Square Has Equal Sides (s² + s² = d² → 2s² = d²)',
        title: 'Step 1: Set \$2s^2 = ${fmt(d)}^2 = ${fmt(d * d)}\$ & Divide by 2 → \$s^2 = ${fmt(sSq)}\$!',
        description:
        '• Because all 4 sides of a square are equal (**\$s\$**): **\$s^2 + s^2 = ${fmt(d)}^2 \\implies 2s^2 = ${fmt(d * d)} \\implies s^2 = \\mathbf{${fmt(sSq)}}\$** (which is also the exact Area!).',
        mathLinesLaTeX: ['2s^2 = ${fmt(d)}^2 = ${fmt(d * d)} \\implies s^2 = \\mathbf{${fmt(sSq)}}'],
        isRuleRecall: true,
      ));
      steps.add(PythStep(
        stepNumber: 2,
        ruleUsed: 'Take Square Root → Exact Side s!',
        title: 'Step 2: Take Square Root → \$s = $surdS \\approx ${fmt(s)}\\text{ $uTex}\$!',
        description: '• **\$s = \\sqrt{${fmt(sSq)}} = \\mathbf{$surdS \\approx ${fmt(s)}\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: ['\\therefore \\; s = \\sqrt{${fmt(sSq)}} = \\mathbf{$surdS} \\approx \\mathbf{${fmt(s)}\\text{ $uTex}}'],
      ));

      const double drawS = 3.0;
      final String hTex = '\\textbf{Square Diagonal: } d = ${fmt(d)}\\text{ $uTex} \\implies s = $surdS \\approx ${fmt(s)}\\text{ $uTex}';
      return PythResult(
        pythMode: 3,
        variant: 3,
        ruleRecallTitle: 'Square Diagonal Rule: s = d / √2 = (d√2)/2 & Area = d²/2!',
        ruleRecallBody: 'From **\$2s^2 = d^2\$**, dividing by 2 immediately gives Area **\$s^2 = ${fmt(sSq)}\$** and side **\$s = $surdS\$**!',
        finalAnswersLaTeX: {
          'Exact Side s': '\\mathbf{$surdS\\text{ $uTex}}',
          'Decimal Side s': '\\mathbf{${fmt(s)}\\text{ $uTex}}',
          'Area (s²)': '${fmt(sSq)}\\text{ $uTex}^2',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{s = $surdS \\approx ${fmt(s)}\\text{ $uTex}}']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: const [PythFilledRegion(vertices: [(x: 0, y: 0), (x: drawS, y: 0), (x: drawS, y: drawS), (x: 0, y: drawS)], stepIndex: 1)],
          points: const [
            PythGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            PythGeomPoint(x: drawS, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
            PythGeomPoint(x: drawS, y: drawS, label: 'C', stepIndex: 1, labelDx: 14, labelDy: -14),
            PythGeomPoint(x: 0, y: drawS, label: 'D', stepIndex: 1, labelDx: -14, labelDy: -14),
          ],
          lines: [
            PythGeomLine(x1: 0, y1: 0, x2: drawS, y2: 0, stepIndex: 1, role: PythLayerRole.targetResult, equalTickMarks: 1, midLabel: 's≈${fmt(s)} $u', labelOffsetY: 18, activeOnSteps: const [2]),
            PythGeomLine(x1: drawS, y1: 0, x2: drawS, y2: drawS, stepIndex: 1, role: PythLayerRole.targetResult, equalTickMarks: 1, activeOnSteps: const [2]),
            const PythGeomLine(x1: drawS, y1: drawS, x2: 0, y2: drawS, stepIndex: 1, role: PythLayerRole.legB, equalTickMarks: 1),
            const PythGeomLine(x1: 0, y1: drawS, x2: 0, y2: 0, stepIndex: 1, role: PythLayerRole.legB, equalTickMarks: 1),
            PythGeomLine(x1: 0, y1: 0, x2: drawS, y2: drawS, stepIndex: 1, role: PythLayerRole.hypotenuse, isDashed: true, midLabel: 'd=${fmt(d)} $u'),
          ],
          rightAngles: const [PythGeomRightAngle(vx: drawS, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: 0.40, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: '2s^2 = ${fmt(d * d)} \\implies s = $surdS \\approx ${fmt(s)}\\text{ $uTex}',
          card1Title: 'Diagonal d',
          card1LaTeX: '${fmt(d)}\\text{ $uTex}',
          card2Title: 'Exact Side',
          card2LaTeX: '\\mathbf{$surdS}',
          card3Title: 'Decimal Side',
          card3LaTeX: '\\mathbf{${fmt(s)}\\text{ $uTex}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{s = $surdS \\approx ${fmt(s)}\\text{ $uTex}}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 4: BEARINGS & CARDINAL DIRECTIONS PYTHAGORAS SOLVER
  // (Examples 12, 16, 17 WAEC, Ex. 15.2 #5, Ex. 15.3 #4 WITH UNIT GUARDRAIL!)
  // ===========================================================================
  static PythResult _solveBearingsAndCardinals({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
    required String p5Raw,
    required String u1,
    required String u2,
  }) {
    final List<PythStep> steps = [];

    if (variant == 0) {
      // Cardinal North/South & East/West + AUTOMATIC UNIT CONVERSION GUARDRAIL! (Ex. 17 WAEC, Ex. 15.2 #5, Ex. 15.3 #4!)
      final double rawNS = _parsePos(p1Raw, 'North/South Distance');
      final double rawEW = _parsePos(p2Raw, 'East/West Distance');
      final bool u1IsKm = u1.toLowerCase() == 'km';
      final bool u2IsKm = u2.toLowerCase() == 'km';
      final bool mixedUnits = u1IsKm != u2IsKm;

      // Convert both to metres if mixed!
      final double ns = mixedUnits ? (u1IsKm ? rawNS * 1000.0 : rawNS) : rawNS;
      final double ew = mixedUnits ? (u2IsKm ? rawEW * 1000.0 : rawEW) : rawEW;
      final String finalUnit = mixedUnits ? 'm' : u1;
      final String uTex = _escTexText(finalUnit);

      int stepNo = 1;
      if (mixedUnits) {
        steps.add(PythStep(
          stepNumber: stepNo++,
          ruleUsed: 'WAEC UNIT-CONVERSION GUARDRAIL (Never Mix km & m!)',
          title: 'Step 1: Convert BOTH Distances Into Metres (1 km = 1000 m) FIRST!',
          description:
          '• **Exam Trap Avoided!** You can NEVER add **km²** and **m²** together! Convert both to metres first:\n'
              '• North/South leg = **\$${fmt(ns)}\\text{ m}\$** and East/West leg = **\$${fmt(ew)}\\text{ m}\$**!',
          mathLinesLaTeX: [
            if (u1IsKm) '${fmt(rawNS)}\\text{ km} = ${fmt(rawNS)} \\times 1000 = \\mathbf{${fmt(ns)}\\text{ m}}',
            if (u2IsKm) '${fmt(rawEW)}\\text{ km} = ${fmt(rawEW)} \\times 1000 = \\mathbf{${fmt(ew)}\\text{ m}}',
          ],
          isRuleRecall: true,
        ));
      }

      final double dSq = ns * ns + ew * ew;
      final double dist = math.sqrt(dSq);
      final String surdD = _exactSqrtLaTeX(dSq);

      steps.add(PythStep(
        stepNumber: stepNo++,
        ruleUsed: 'North/South ⊥ East/West (Exact 90° Right Triangle!)',
        title: 'Step ${stepNo - 1}: Apply Pythagoras to Perpendicular Cardinal Legs (\$${fmt(ns)}\$ & \$${fmt(ew)}\\text{ $uTex}\$)!',
        description:
        '• Because Due North/South meets Due East/West at exact **\$90^\\circ\$**, the straight-line distance **\$|XY|\$** is the hypotenuse:\n'
            '• **\$|XY|^2 = ${fmt(ns)}^2 + ${fmt(ew)}^2 = ${fmt(ns * ns)} + ${fmt(ew * ew)} = \\mathbf{${fmt(dSq)}}\$**!',
        mathLinesLaTeX: ['|XY|^2 = ${fmt(ns)}^2 + ${fmt(ew)}^2 = ${fmt(ns * ns)} + ${fmt(ew * ew)} = \\mathbf{${fmt(dSq)}}'],
        isRuleRecall: !mixedUnits,
      ));
      steps.add(PythStep(
        stepNumber: stepNo++,
        ruleUsed: 'Take Positive Square Root',
        title: 'Step ${stepNo - 1}: Take Square Root → \$|XY| = $surdD \\approx ${fmt(dist)}\\text{ $uTex}\$!',
        description:
        '• **\$|XY| = \\sqrt{${fmt(dSq)}} = \\mathbf{$surdD \\approx ${fmt(dist)}\\text{ $uTex}}\$**${finalUnit == "m" && dist >= 1000 ? ' (**\$\\approx ${fmt(dist / 1000.0, maxDec: 3)}\\text{ km}\$**)' : ''} ✓!',
        mathLinesLaTeX: [
          '|XY| = \\sqrt{${fmt(dSq)}} = \\mathbf{$surdD} \\approx \\mathbf{${fmt(dist)}\\text{ $uTex}}',
          if (finalUnit == 'm' && dist >= 1000) '= \\mathbf{${fmt(dist / 1000.0, maxDec: 3)}\\text{ km}}',
        ],
      ));

      final double sc = 3.2 / math.max(ns, ew);
      final double dNS = ns * sc, dEW = ew * sc;
      final String hTex = '\\textbf{Cardinal Directions: } ${fmt(ns)}\\text{ $uTex N/S} \\; \\perp \\; ${fmt(ew)}\\text{ $uTex E/W}';
      return PythResult(
        pythMode: 4,
        variant: 0,
        ruleRecallTitle: 'North/South Always Meets East/West at Exact 90°!',
        ruleRecallBody: mixedUnits
            ? 'Unit Guardrail triggered: we converted **km → m** first so both legs share the exact same unit before squaring!'
            : 'Due North and Due East form a crisp **\$90^\\circ\$** corner at the starting point — making the direct distance the hypotenuse!',
        finalAnswersLaTeX: {
          'Direct Distance |XY|': '\\mathbf{${fmt(dist)}\\text{ $uTex}}',
          'Exact Surd': '$surdD\\text{ $uTex}',
          if (finalUnit == 'm' && dist >= 1000) 'In Kilometres': '\\mathbf{${fmt(dist / 1000.0, maxDec: 3)}\\text{ km}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{|XY| = $surdD \\approx ${fmt(dist)}\\text{ $uTex}}']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: [PythFilledRegion(vertices: [(x: 0, y: 0), (x: dEW, y: 0), (x: 0, y: dNS)], stepIndex: 1)],
          points: [
            const PythGeomPoint(x: 0, y: 0, label: 'Z (Start)', stepIndex: 1, labelDx: -20, labelDy: 16),
            PythGeomPoint(x: dEW, y: 0, label: 'Y (East)', stepIndex: 1, labelDx: 20, labelDy: 14),
            PythGeomPoint(x: 0, y: dNS, label: 'X (North)', stepIndex: 1, labelDx: -20, labelDy: -14),
          ],
          lines: [
            PythGeomLine(x1: 0, y1: 0, x2: 0, y2: dNS + 0.6, stepIndex: 1, role: PythLayerRole.guideline, isDashed: true, arrowEnd: true, midLabel: 'N↑', labelOffsetX: 16, labelOffsetY: -dNS * 0.4),
            PythGeomLine(x1: 0, y1: 0, x2: 0, y2: dNS, stepIndex: 1, role: PythLayerRole.legA, midLabel: '${fmt(ns)} $finalUnit', labelOffsetX: -36, labelOffsetY: 0),
            PythGeomLine(x1: 0, y1: 0, x2: dEW, y2: 0, stepIndex: 1, role: PythLayerRole.legB, midLabel: '${fmt(ew)} $finalUnit', labelOffsetY: 18),
            PythGeomLine(x1: 0, y1: dNS, x2: dEW, y2: 0, stepIndex: 1, role: PythLayerRole.targetResult, midLabel: '|XY|≈${fmt(dist)} $finalUnit', labelOffsetX: 38, labelOffsetY: -10, activeOnSteps: [steps.length]),
          ],
          rightAngles: [PythGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(dNS, dEW) * 0.16, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: '|XY| = \\sqrt{${fmt(ns)}^2 + ${fmt(ew)}^2} \\approx ${fmt(dist)}\\text{ $uTex}',
          card1Title: 'N/S Leg',
          card1LaTeX: '${fmt(ns)}\\text{ $uTex}',
          card2Title: 'E/W Leg',
          card2LaTeX: '${fmt(ew)}\\text{ $uTex}',
          card3Title: 'Distance |XY|',
          card3LaTeX: '\\mathbf{${fmt(dist)}\\text{ $uTex}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{|XY| = ${fmt(dist)}\\text{ $uTex}}',
        ),
      );
    } else if (variant == 1) {
      // Example 16 (Fig. 15.19): Two Helicopters Bearing + Speed × Time (218° @ 120 km/h, 128° @ 80 km/h, 3 hrs -> 432.7 km!)
      // ZERO SKIPPED STEPS: explicitly computes Time, Speed×Time distances, AND 218°−128° = 90° (plus 38°+52° = 90°)!
      final double b1 = _parsePos(p1Raw, 'Bearing 1 (°)');
      final double sp1 = _parsePos(p2Raw, 'Speed 1 (km/h)');
      final double b2 = _parsePos(p3Raw, 'Bearing 2 (°)');
      final double sp2 = _parsePos(p4Raw, 'Speed 2 (km/h)');
      final double hrs = _parsePos(p5Raw, 'Travel Time (hours)');

      double angleBetween = (b1 - b2).abs() % 360.0;
      if (angleBetween > 180.0) angleBetween = 360.0 - angleBetween;
      if ((angleBetween - 90.0).abs() > 0.25) {
        throw FormatException(
          'The angle between bearings ${fmt(b1)}° and ${fmt(b2)}° is ${fmt(angleBetween)}° (not 90°)! Pythagoras applies when |Bearing 1 − Bearing 2| = 90° (e.g. 218° and 128°).',
        );
      }

      final double d1 = sp1 * hrs;
      final double d2 = sp2 * hrs;
      final double sepSq = d1 * d1 + d2 * d2;
      final double sep = math.sqrt(sepSq);
      final String sep4sf = fmtSigFigs(sep, 4);

      // Compute South-line split when bearings straddle 180° (like 218° and 128° -> 38° + 52° = 90°!)
      final double bHi = math.max(b1, b2);
      final double bLo = math.min(b1, b2);
      final bool straddlesSouth = bHi > 180.0 && bLo < 180.0;
      final double southSplit1 = bHi - 180.0;
      final double southSplit2 = 180.0 - bLo;

      steps.add(PythStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Distance = Speed × Time (Zero Skipped Steps!)',
        title: 'Step 1: Calculate Each Craft\'s Distance Travelled in \$${fmt(hrs)}\$ Hours!',
        description:
        '• **Craft 1:** **\$\\text{Distance}_1 = ${fmt(sp1)}\\text{ km/h} \\times ${fmt(hrs)}\\text{ h} = \\mathbf{${fmt(d1)}\\text{ km}}\$** on bearing **\$${fmt(b1)}^\\circ\$**.\n'
            '• **Craft 2:** **\$\\text{Distance}_2 = ${fmt(sp2)}\\text{ km/h} \\times ${fmt(hrs)}\\text{ h} = \\mathbf{${fmt(d2)}\\text{ km}}\$** on bearing **\$${fmt(b2)}^\\circ\$**!',
        mathLinesLaTeX: [
          'd_1 = ${fmt(sp1)} \\times ${fmt(hrs)} = \\mathbf{${fmt(d1)}\\text{ km}}, \\qquad d_2 = ${fmt(sp2)} \\times ${fmt(hrs)} = \\mathbf{${fmt(d2)}\\text{ km}}',
        ],
        isRuleRecall: true,
      ));
      steps.add(PythStep(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Prove the Angle Between Bearings Is Exact 90°!',
        title: 'Step 2: Subtract Bearings → \$|${fmt(b1)}^\\circ - ${fmt(b2)}^\\circ| = 90^\\circ\$ (Right-Angled Triangle Confirmed!)',
        description: straddlesSouth
            ? '• **Direct Bearing Difference:** **\$${fmt(bHi)}^\\circ - ${fmt(bLo)}^\\circ = \\mathbf{90^\\circ}\$**!\n'
            '• **South-Line Split Check (as in diagram):** Craft 1 is **\$${fmt(bHi)}^\\circ - 180^\\circ = ${fmt(southSplit1)}^\\circ\$** West of South, and Craft 2 is **\$180^\\circ - ${fmt(bLo)}^\\circ = ${fmt(southSplit2)}^\\circ\$** East of South → **\$${fmt(southSplit1)}^\\circ + ${fmt(southSplit2)}^\\circ = \\mathbf{90^\\circ}\$** ✓!'
            : '• Angle between the two paths = **\$|${fmt(b1)}^\\circ - ${fmt(b2)}^\\circ| = \\mathbf{90^\\circ}\$** — proving a crisp right-angled triangle at the airport!',
        mathLinesLaTeX: [
          if (straddlesSouth)
            '(${fmt(bHi)}^\\circ - 180^\\circ) + (180^\\circ - ${fmt(bLo)}^\\circ) = ${fmt(southSplit1)}^\\circ + ${fmt(southSplit2)}^\\circ = \\mathbf{90^\\circ}',
          '|${fmt(b1)}^\\circ - ${fmt(b2)}^\\circ| = \\mathbf{90^\\circ} \\implies \\text{Apply Pythagoras!}',
        ],
      ));
      steps.add(PythStep(
        stepNumber: 3,
        ruleUsed: "Pythagoras' Theorem → Distance Apart P (4 s.f.)",
        title: 'Step 3: Apply Pythagoras → \$P = \\sqrt{${fmt(d1)}^2 + ${fmt(d2)}^2} = $sep4sf\\text{ km}\$ (4 s.f.)!',
        description:
        '• **\$P^2 = ${fmt(d1)}^2 + ${fmt(d2)}^2 = ${fmt(d1 * d1)} + ${fmt(d2 * d2)} = ${fmt(sepSq)}\$**.\n'
            '• Take positive square root: **\$P = \\sqrt{${fmt(sepSq)}} = ${sep.toStringAsFixed(3)}\\text{ km} \\approx \\mathbf{$sep4sf\\text{ km}}\$** (to 4 significant figures) ✓!',
        mathLinesLaTeX: [
          'P^2 = ${fmt(d1)}^2 + ${fmt(d2)}^2 = ${fmt(sepSq)}',
          '\\therefore \\; P = \\sqrt{${fmt(sepSq)}} = ${sep.toStringAsFixed(3)} \\approx \\mathbf{$sep4sf\\text{ km}} \\; (\\text{4 s.f.})',
        ],
      ));

      // Convert compass bearing B (clockwise from North) to math angle (CCW from +x): mathAng = 90° - B!
      final double sc = 3.2 / math.max(d1, d2);
      final double a1 = _degToRad(90.0 - b1);
      final double a2 = _degToRad(90.0 - b2);
      final double x1 = d1 * sc * math.cos(a1), y1 = d1 * sc * math.sin(a1);
      final double x2 = d2 * sc * math.cos(a2), y2 = d2 * sc * math.sin(a2);

      final String hTex = '\\textbf{Two-Bearing Separation: } ${fmt(b1)}^\\circ \\; \\& \\; ${fmt(b2)}^\\circ \\implies P = $sep4sf\\text{ km}';
      return PythResult(
        pythMode: 4,
        variant: 1,
        ruleRecallTitle: '3-Step WAEC Bearing Combo: Speed×Time → Prove 90° → Pythagoras!',
        ruleRecallBody: 'Always compute both **distances** first, show **\$|B_1 - B_2| = 90^\\circ\$** explicitly, and round ONLY at the final step!',
        finalAnswersLaTeX: {
          'Distance 1 (d₁)': '${fmt(d1)}\\text{ km}',
          'Distance 2 (d₂)': '${fmt(d2)}\\text{ km}',
          'Angle Between': '\\mathbf{90^\\circ} \\; \\checkmark',
          'Distance Apart (4 s.f.)': '\\mathbf{$sep4sf\\text{ km}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{P = $sep4sf\\text{ km}} \\; (\\text{4 s.f.})']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: [PythFilledRegion(vertices: [(x: 0, y: 0), (x: x1, y: y1), (x: x2, y: y2)], stepIndex: 2)],
          points: [
            const PythGeomPoint(x: 0, y: 0, label: 'Airport O', stepIndex: 1, labelDx: 0, labelDy: -18, isHighlight: true),
            PythGeomPoint(x: x1, y: y1, label: 'H₁', stepIndex: 1, labelDx: -14, labelDy: 14),
            PythGeomPoint(x: x2, y: y2, label: 'H₂', stepIndex: 1, labelDx: 14, labelDy: 14),
          ],
          lines: [
            const PythGeomLine(x1: 0, y1: -1.4, x2: 0, y2: 1.4, stepIndex: 1, role: PythLayerRole.guideline, isDashed: true, arrowEnd: true, midLabel: 'N↑', labelOffsetX: 14, labelOffsetY: -22),
            PythGeomLine(x1: 0, y1: 0, x2: x1, y2: y1, stepIndex: 1, role: PythLayerRole.legA, midLabel: '${fmt(d1)} km', labelOffsetX: -28),
            PythGeomLine(x1: 0, y1: 0, x2: x2, y2: y2, stepIndex: 1, role: PythLayerRole.legB, midLabel: '${fmt(d2)} km', labelOffsetX: 28),
            PythGeomLine(x1: x1, y1: y1, x2: x2, y2: y2, stepIndex: 3, role: PythLayerRole.targetResult, midLabel: 'P = $sep4sf km', labelOffsetY: 16, activeOnSteps: const [3]),
          ],
          rightAngles: [
            PythGeomRightAngle(vx: 0, vy: 0, angle1Rad: a1, angle2Rad: a2, sizeWorld: 0.42, stepIndex: 2, activeOnSteps: const [2]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'd_1=${fmt(d1)}\\text{ km}, \\; d_2=${fmt(d2)}\\text{ km}, \\; \\angle=90^\\circ \\implies P=$sep4sf\\text{ km}',
          card1Title: 'Distances',
          card1LaTeX: '${fmt(d1)}, \\; ${fmt(d2)}\\text{ km}',
          card2Title: 'Angle at O',
          card2LaTeX: '\\mathbf{90^\\circ}',
          card3Title: 'Apart (4 s.f.)',
          card3LaTeX: '\\mathbf{$sep4sf\\text{ km}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{P = $sep4sf\\text{ km}} \\; (\\text{4 significant figures})',
        ),
      );
    } else {
      // Variant 2: Example 12 (Fig. 15.15) — Jet Bearing 045° for d (96 km), then due South until d km from start -> k = d√2 = 135.76 km!
      final double d = _parsePos(p1Raw, 'Leg Distance d');
      final String uTex = _escTexText(u1);
      final double kSq = 2.0 * d * d;
      final double k = d * math.sqrt(2);
      final String kSurd = '${fmt(d)}\\sqrt{2}';

      steps.add(PythStep(
        stepNumber: 1,
        ruleUsed: 'Z-Shape Alternate Angles → 45°–45°–90° Isosceles Right Triangle!',
        title: 'Step 1: Prove the Flight Path Forms an Isosceles Right-Angled Triangle (\$45^\\circ, 45^\\circ, 90^\\circ\$)!',
        description:
        '• Bearing **\$045^\\circ\$** from North at start **\$A\$** gives alternate interior angle **\$45^\\circ\$** at turn point **\$B\$** (between **\$BA\$** and the due-South line **\$BC\$**).\n'
            '• Because **\$|AB| = |AC| = ${fmt(d)}\\text{ $uTex}\$**, the triangle is **isosceles** → **\$\\hat{C} = \\hat{B} = 45^\\circ\$**, which forces **\$\\hat{A} = 180^\\circ - (45^\\circ + 45^\\circ) = \\mathbf{90^\\circ}\$**!',
        mathLinesLaTeX: ['\\hat{B} = \\hat{C} = 45^\\circ \\implies \\hat{A} = \\mathbf{90^\\circ} \\quad (\\text{Isosceles Right } \\triangle)'],
        isRuleRecall: true,
      ));
      steps.add(PythStep(
        stepNumber: 2,
        ruleUsed: "Pythagoras' Theorem (and sin 45° Cross-Check!)",
        title: 'Step 2: Calculate Southward Distance \$k = \\sqrt{${fmt(d)}^2 + ${fmt(d)}^2} = $kSurd = ${fmt(k)}\\text{ $uTex}\$!',
        description:
        '• **By Pythagoras:** **\$k^2 = ${fmt(d)}^2 + ${fmt(d)}^2 = 2(${fmt(d)})^2 \\implies k = ${fmt(d)}\\sqrt{2} = \\mathbf{${fmt(k)}\\text{ $uTex}}\$**!\n'
            '• **Trig Cross-Check:** **\$\\sin 45^\\circ = \\frac{${fmt(d)}}{k} \\implies k = \\frac{${fmt(d)}}{1/\\sqrt{2}} = \\mathbf{$kSurd = ${fmt(k)}\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: [
          'k = \\sqrt{${fmt(kSq)}} = \\mathbf{$kSurd} \\approx \\mathbf{${fmt(k)}\\text{ $uTex}}',
        ],
      ));

      const double dDraw = 2.6;
      final double bx = dDraw * math.cos(_degToRad(45)), by = dDraw * math.sin(_degToRad(45));
      final double cy = by - dDraw * math.sqrt(2);

      final String hTex = '\\textbf{Isosceles Bearing Return: } d=${fmt(d)}\\text{ $uTex on } 045^\\circ \\implies k=$kSurd';
      return PythResult(
        pythMode: 4,
        variant: 2,
        ruleRecallTitle: '045° Bearing + Equal Return Leg Always Forms a 45°–45°–90° Triangle!',
        ruleRecallBody: 'Both Pythagoras (**\$\\sqrt{d^2+d^2}\$**) and **\$\\sin 45^\\circ\$** give exact Southward leg **\$k = d\\sqrt{2}\$**!',
        finalAnswersLaTeX: {
          'Exact South Dist k': '\\mathbf{$kSurd\\text{ $uTex}}',
          'Decimal Distance k': '\\mathbf{${fmt(k)}\\text{ $uTex}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{k = $kSurd \\approx ${fmt(k)}\\text{ $uTex}}']),
        steps: steps,
        canvasData: PythCanvasData(
          totalSteps: steps.length,
          fills: [PythFilledRegion(vertices: [(x: 0, y: 0), (x: bx, y: by), (x: bx, y: cy)], stepIndex: 1)],
          points: [
            const PythGeomPoint(x: 0, y: 0, label: 'Start A', stepIndex: 1, labelDx: -24, labelDy: 0, isHighlight: true),
            PythGeomPoint(x: bx, y: by, label: 'Turn B', stepIndex: 1, labelDx: 18, labelDy: -14),
            PythGeomPoint(x: bx, y: cy, label: 'End C', stepIndex: 1, labelDx: 18, labelDy: 14),
          ],
          lines: [
            const PythGeomLine(x1: 0, y1: -0.5, x2: 0, y2: 1.4, stepIndex: 1, role: PythLayerRole.guideline, isDashed: true, arrowEnd: true, midLabel: 'N↑', labelOffsetX: -14),
            PythGeomLine(x1: 0, y1: 0, x2: bx, y2: by, stepIndex: 1, role: PythLayerRole.legA, equalTickMarks: 1, midLabel: '${fmt(d)} $u1', labelOffsetX: -24),
            PythGeomLine(x1: 0, y1: 0, x2: bx, y2: cy, stepIndex: 1, role: PythLayerRole.legB, equalTickMarks: 1, midLabel: '${fmt(d)} $u1', labelOffsetX: -24, labelOffsetY: 12),
            PythGeomLine(x1: bx, y1: by, x2: bx, y2: cy, stepIndex: 1, role: PythLayerRole.targetResult, arrowEnd: true, midLabel: 'k≈${fmt(k)} $u1 (South)', labelOffsetX: 46, labelOffsetY: 0, activeOnSteps: const [2]),
          ],
          rightAngles: [
            PythGeomRightAngle(vx: 0, vy: 0, angle1Rad: _degToRad(45), angle2Rad: _degToRad(-45), sizeWorld: 0.36, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'k = ${fmt(d)}\\sqrt{2} \\approx ${fmt(k)}\\text{ $uTex}',
          card1Title: 'Equal Legs',
          card1LaTeX: '${fmt(d)}\\text{ $uTex}',
          card2Title: 'Exact k',
          card2LaTeX: '\\mathbf{$kSurd}',
          card3Title: 'Decimal k',
          card3LaTeX: '\\mathbf{${fmt(k)}\\text{ $uTex}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{k = $kSurd \\approx ${fmt(k)}\\text{ $uTex}}',
        ),
      );
    }
  }
}