import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'isosceles_equilateral_models.dart';

/// Parsed linear expression of the form `a * v + b` (e.g. `x`, `4x`, `2x + 10`).
class _IsoLinearExpr {
  final double coeff;
  final double constant;
  final String? varName;
  final String displayRaw;

  const _IsoLinearExpr({
    required this.coeff,
    required this.constant,
    required this.varName,
    required this.displayRaw,
  });

  double evaluate(double xVal) => coeff * xVal + constant;

  String toLaTeX(String fallbackVar) {
    final String v = varName ?? fallbackVar;
    final bool hasVar = coeff.abs() > 1e-9;
    final bool hasConst = constant.abs() > 1e-9;
    if (!hasVar && !hasConst) return '0';

    final StringBuffer sb = StringBuffer();
    if (hasVar) {
      if ((coeff - 1.0).abs() < 1e-9) {
        sb.write(v);
      } else if ((coeff + 1.0).abs() < 1e-9) {
        sb.write('-$v');
      } else {
        sb.write('${IsoscelesEquilateralLogic.fmt(coeff)}$v');
      }
    }
    if (hasConst) {
      if (hasVar) {
        sb.write(constant > 0
            ? ' + ${IsoscelesEquilateralLogic.fmt(constant)}'
            : ' - ${IsoscelesEquilateralLogic.fmt(constant.abs())}');
      } else {
        sb.write(IsoscelesEquilateralLogic.fmt(constant));
      }
    }
    return sb.toString();
  }
}

class IsoscelesEquilateralLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC ISOSCELES & EQUILATERAL PRESETS (Zero page references)
  // ===========================================================================
  static const List<IsoEqPreset> examPresets = [
    // Mode 0: Formal Proofs Studio
    IsoEqPreset(
      chipLabel: "Proof: Theorem 6 (Base Angles Equal + Corollaries)",
      isoMode: 0,
      variant: 0,
    ),
    IsoEqPreset(
      chipLabel: "Proof: Equilateral Triangle (Every Angle = 60°)",
      isoMode: 0,
      variant: 1,
    ),

    // Mode 1: Single Isosceles Triangle Solver
    IsoEqPreset(
      chipLabel: "Base Extended: Base ∠J = 69° → Find Ext ∠HKL",
      isoMode: 1,
      variant: 1,
      p1: "69",
    ),
    IsoEqPreset(
      chipLabel: "Vertical Angle = 75° → Base & Exterior ∠ACD",
      isoMode: 1,
      variant: 0,
      p1: "75",
    ),
    IsoEqPreset(
      chipLabel: "Vertical Angle = 70° → Find Base Angles",
      isoMode: 1,
      variant: 0,
      p1: "70",
    ),
    IsoEqPreset(
      chipLabel: "Base Exterior = 136° → Find Base & Apex ∠",
      isoMode: 1,
      variant: 2,
      p1: "136",
    ),
    IsoEqPreset(
      chipLabel: "Base Exterior = 121° → Find Vertical ∠U",
      isoMode: 1,
      variant: 2,
      p1: "121",
    ),
    IsoEqPreset(
      chipLabel: "Apex Exterior = 126° → Find Base Angle B",
      isoMode: 1,
      variant: 3,
      p1: "126",
    ),

    // Mode 2: Converse Proof Checker
    IsoEqPreset(
      chipLabel: "Converse Proof: ∠B = 67°, ∠C = 46° → Prove |CA| = |CB|",
      isoMode: 2,
      variant: 0,
      p1: "67",
      p2: "46",
    ),

    // Mode 3: Isosceles Ratio & Linear Word Problems
    IsoEqPreset(
      chipLabel: "WAEC Ratio: Vertical ∠ = 4 × Base ∠ (→ 30°, 30°, 120°)",
      isoMode: 3,
      variant: 0,
      p1: "4",
    ),
    IsoEqPreset(
      chipLabel: "Ratio: Base ∠ = 4 × Vertical ∠ (→ 20°, 80°, 80°)",
      isoMode: 3,
      variant: 1,
      p1: "4",
    ),
    IsoEqPreset(
      chipLabel: "Algebraic Isosceles: Base = 2x−5°, Vertical = x+10°",
      isoMode: 3,
      variant: 2,
      p1: "2x - 5",
      p2: "x + 10",
    ),

    // Mode 4: Chained Isosceles & Equilateral WAEC Puzzles
    IsoEqPreset(
      chipLabel: "WAEC Chained Isosceles: |XY|=|YZ|, |XZ|=|ZH|, ∠Y=52° → ∠ZHX",
      isoMode: 4,
      variant: 0,
      p1: "52",
    ),
    IsoEqPreset(
      chipLabel: "WAEC Symbolic Proof: |AB|=|AC|=|CD|, 2x, x, y → Prove x = y",
      isoMode: 4,
      variant: 1,
    ),
    IsoEqPreset(
      chipLabel: "Nested Isosceles: |PR|=|PQ|, |QS|=|QR|, ∠P=40° → ∠PQS",
      isoMode: 4,
      variant: 2,
      p1: "40",
    ),
    IsoEqPreset(
      chipLabel: "Joined Isosceles: |AD|=|DB|=|BC|, 62° & 62° → ∠ABC",
      isoMode: 4,
      variant: 3,
      p1: "62",
      p2: "62",
    ),
    IsoEqPreset(
      chipLabel: "Equilateral + 2 Perps: △XYZ, XM⊥YZ, MN⊥XZ → ∠NMX",
      isoMode: 4,
      variant: 4,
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
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|=|≡|Δ)');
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

  static _IsoLinearExpr _parseLinearExpr(String raw, String slotName) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll(' ', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter an expression for $slotName.');
    }
    if (s.startsWith('(') && s.endsWith(')')) {
      s = s.substring(1, s.length - 1);
    }

    final RegExp termReg = RegExp(r'[+-]?[^+-]+');
    final List<String> tokens = termReg
        .allMatches(s)
        .map((m) => m.group(0)!)
        .where((t) => t.isNotEmpty)
        .toList();

    double coeff = 0.0;
    double constant = 0.0;
    String? varName;

    for (final String tok in tokens) {
      final RegExp varMatch = RegExp(r'^([+-]?\d*\.?\d*)([a-zA-Z])$');
      final Match? vm = varMatch.firstMatch(tok);
      if (vm != null) {
        final String numPart = vm.group(1)!;
        final String letter = vm.group(2)!;
        if (varName != null && varName != letter) {
          throw FormatException(
            'Use only ONE unknown letter (found "$varName" and "$letter").',
          );
        }
        varName = letter;
        if (numPart.isEmpty || numPart == '+') {
          coeff += 1.0;
        } else if (numPart == '-') {
          coeff -= 1.0;
        } else {
          final double? c = double.tryParse(numPart);
          if (c == null) {
            throw FormatException('Invalid coefficient "$tok" in $slotName.');
          }
          coeff += c;
        }
      } else {
        final double? c = double.tryParse(tok);
        if (c == null) {
          throw FormatException(
            'Invalid term "$tok" in $slotName. Use simple expressions like 2x - 5 or x + 10.',
          );
        }
        constant += c;
      }
    }

    return _IsoLinearExpr(
      coeff: coeff,
      constant: constant,
      varName: varName,
      displayRaw: raw.trim(),
    );
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<IsoEqStep> steps,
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
  static IsoEqResult solve({
    required int isoMode,
    int variant = 0,
    String p1Raw = '',
    String p2Raw = '',
  }) {
    try {
      switch (isoMode) {
        case 0:
          return _solveFormalProofStudio(variant: variant);
        case 1:
          return _solveSingleIsosceles(variant: variant, p1Raw: p1Raw);
        case 2:
          return _solveConverseChecker(p1Raw: p1Raw, p2Raw: p2Raw);
        case 3:
          return _solveIsoscelesRatio(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 4:
          return _solveChainedWaecPuzzles(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        default:
          return IsoEqResult.error(
            isoMode: isoMode,
            variant: variant,
            message: 'Unknown Isosceles & Equilateral mode.',
          );
      }
    } catch (e) {
      return IsoEqResult.error(
        isoMode: isoMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your triangle angle inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: FORMAL PROOF STUDIO (THEOREM 6 + COROLLARIES & EQUILATERAL 60°)
  // ===========================================================================
  static IsoEqResult _solveFormalProofStudio({required int variant}) {
    if (variant == 0) {
      // THEOREM 6: Base angles of an isosceles triangle are equal (Fig. 13.36)
      const double halfB = 2.4;
      const double h = 3.2;
      const double yx = -halfB, yy = 0.0;
      const double zx = halfB, zy = 0.0;
      const double tx = 0.0, ty = 0.0;
      const double xx = 0.0, xy = h;

      final double angY = math.atan2(xy - yy, xx - yx);
      final double angZ = math.atan2(xy - zy, xx - zx);
      final double angXY = math.atan2(yy - xy, yx - xx);
      final double angXT = -math.pi / 2.0;
      final double angXZ = math.atan2(zy - xy, zx - xx);

      const proof = IsoEqFormalProof(
        theoremTitle: 'Theorem 6: Base Angles of an Isosceles Triangle',
        statementWords:
        'The base angles of any isosceles triangle (opposite the two equal sides) are equal. Moreover, the bisector of the vertical angle is the axis of symmetry: it bisects the base at 90°.',
        givenLaTeX: '\\triangle XYZ \\text{ with } |XY| = |XZ|',
        toProveLaTeX: '\\hat{Y} = \\hat{Z} \\; (\\text{plus Corollaries: } |YT| = |ZT| \\text{ and } \\hat{XTY} = \\hat{XTZ} = 90^\\circ)',
        constructionText:
        'Draw the angle bisector of vertical angle ∠X to meet base YZ at T (splitting ∠X into two equal angles a = b).',
        proofRows: [
          IsoEqProofRow(statementLaTeX: '|XY| = |XZ|', reasonText: 'Given (two equal sides of isosceles △XYZ — Side S)', stepIndex: 3),
          IsoEqProofRow(statementLaTeX: 'a = b \\; (\\hat{YXT} = \\hat{ZXT})', reasonText: 'By construction (XT bisects vertical angle ∠X — Included Angle A)', stepIndex: 3),
          IsoEqProofRow(statementLaTeX: '|XT| = |XT|', reasonText: 'Common (shared) side of both halves — Side S', stepIndex: 3),
          IsoEqProofRow(statementLaTeX: '\\therefore \\; \\triangle XYT \\equiv \\triangle XZT \\; (\\text{SAS})', reasonText: 'Two sides & included angle match identically (Side-Angle-Side)!', stepIndex: 4),
          IsoEqProofRow(statementLaTeX: '\\therefore \\; \\hat{Y} = \\hat{Z}', reasonText: 'Corresponding angles of congruent triangles △XYT and △XZT (Q.E.D.)', stepIndex: 4),
          IsoEqProofRow(statementLaTeX: '|YT| = |ZT|', reasonText: 'Corollary (a): Corresponding base halves of congruent △XYT ≡ △XZT', stepIndex: 5),
          IsoEqProofRow(statementLaTeX: '\\hat{XTY} = \\hat{XTZ} \\text{ and } \\hat{XTY} + \\hat{XTZ} = 180^\\circ \\implies 90^\\circ', reasonText: 'Corollary (b): Equal adjacent angles on straight line YTZ must each be 90°!', stepIndex: 5),
        ],
      );

      final List<IsoEqStep> steps = const [
        IsoEqStep(
          stepNumber: 1,
          ruleUsed: 'Given & To Prove',
          title: 'Step 1: Identify Equal Sides (\$|XY| = |XZ|\$), Vertex \$X\$, & Base Angles \$\\hat{Y}, \\hat{Z}\$',
          description:
          '• **Given:** Isosceles **\$\\triangle XYZ\$** with equal sides **\$|XY| = |XZ|\$** (marked with single ticks **`|`**).\n'
              '• The corner where the two equal sides meet (**\$X\$**) is called the **vertex** (vertical angle **\$\\hat{X}\$**); the third side **\$\\overline{YZ}\$** is the **base**.\n'
              '• **To Prove:** Base angles **\$\\hat{Y} = \\hat{Z}\$**!',
          mathLinesLaTeX: ['\\text{Given: } |XY| = |XZ|, \\qquad \\text{To Prove: } \\hat{Y} = \\hat{Z}'],
          isRuleRecall: true,
        ),
        IsoEqStep(
          stepNumber: 2,
          ruleUsed: 'Axis of Symmetry Construction',
          title: 'Step 2: Draw the Angle Bisector \$\\overline{XT}\$ of Vertical Angle \$\\hat{X}\$ (So \$a = b\$)!',
          description:
          '• Draw line **\$\\overline{XT}\$** from vertex **\$X\$** cutting **\$\\hat{X}\$** exactly in half into **\$a = b\$** and meeting base **\$\\overline{YZ}\$** at **\$T\$**.\n'
              '• This splits **\$\\triangle XYZ\$** into two mirror-image triangles: **\$\\triangle XYT\$** (left) and **\$\\triangle XZT\$** (right)!',
          mathLinesLaTeX: ['\\text{Construction: } \\overline{XT} \\text{ bisects } \\hat{X} \\implies a = b'],
        ),
        IsoEqStep(
          stepNumber: 3,
          ruleUsed: 'Compare △XYT and △XZT (SAS Test)',
          title: 'Step 3: List the 3 Exact Matching Pairs in \$\\triangle XYT\$ and \$\\triangle XZT\$!',
          description:
          '• **1. Side (S):** **\$|XY| = |XZ|\$** *(given)*.\n'
              '• **2. Included Angle (A):** **\$a = b\$** *(by angle-bisector construction)*.\n'
              '• **3. Side (S):** **\$|XT| = |XT|\$** *(exact same shared middle line!)*',
          mathLinesLaTeX: ['|XY| = |XZ| \\; (\\text{S}), \\quad a = b \\; (\\text{A}), \\quad |XT| = |XT| \\; (\\text{S})'],
        ),
        IsoEqStep(
          stepNumber: 4,
          ruleUsed: 'Congruence (SAS) → Theorem 6 Proved!',
          title: 'Step 4: Conclude \$\\triangle XYT \\equiv \\triangle XZT\$ (SAS) → Therefore \$\\hat{Y} = \\hat{Z}\$!',
          description:
          '• Because two sides and the angle squeezed *between* them match identically, **\$\\triangle XYT \\equiv \\triangle XZT\$** (**SAS Congruence**).\n'
              '• Every matching corner of congruent triangles is equal — therefore **\$\\hat{Y} = \\hat{Z}\$** ✓ (**Q.E.D.**)!',
          mathLinesLaTeX: [
            '\\triangle XYT \\equiv \\triangle XZT \\; (\\text{SAS})',
            '\\therefore \\; \\mathbf{\\hat{Y} = \\hat{Z}} \\quad (\\text{Corresponding angles — Q.E.D.})',
          ],
        ),
        IsoEqStep(
          stepNumber: 5,
          ruleUsed: 'Two Bonus Symmetry Corollaries!',
          title: 'Step 5: Unlock Both Corollaries — \$|YT| = |ZT|\$ & \$\\hat{XTY} = \\hat{XTZ} = 90^\\circ\$!',
          description:
          '• **Corollary (a) — Base Bisected:** Corresponding base parts of congruent triangles are equal, so **\$|YT| = |ZT|\$** (double ticks **`||`**)!\n'
              '• **Corollary (b) — Perpendicular at \$90^\\circ\$:** Corresponding angles **\$\\hat{XTY} = \\hat{XTZ}\$** ALSO sit together on straight line **\$YTZ\$**, so **\$2\\hat{XTY} = 180^\\circ \\implies \\hat{XTY} = \\hat{XTZ} = \\mathbf{90^\\circ}\$**!\n'
              '• That proves **\$\\overline{XT}\$** is the exact **axis of symmetry**!',
          mathLinesLaTeX: [
            '\\text{(a) } |YT| = |ZT|, \\qquad \\text{(b) } \\hat{XTY} = \\hat{XTZ} = \\frac{180^\\circ}{2} = \\mathbf{90^\\circ}',
          ],
        ),
      ];

      const String hTex = '\\textbf{Theorem 6 Formal Proof: } |XY| = |XZ| \\implies \\hat{Y} = \\hat{Z}';
      return IsoEqResult(
        isoMode: 0,
        variant: 0,
        ruleRecallTitle: 'Theorem 6 & Axis of Symmetry of an Isosceles Triangle',
        ruleRecallBody:
        'In ANY isosceles triangle, the angles opposite the two equal sides are **ALWAYS equal**, and the vertical angle bisector **\$\\overline{XT}\$** cuts the base in half at exact **\$90^\\circ\$**!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Theorem 6': '\\mathbf{\\hat{Y} = \\hat{Z}} \\; (\\text{Base angles equal})',
          'Congruence Test': '\\triangle XYT \\equiv \\triangle XZT \\; (\\text{SAS})',
          'Corollaries': '|YT|=|ZT| \\text{ and } \\hat{XTY}=\\hat{XTZ}=90^\\circ',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const [
          '\\therefore \\; \\mathbf{\\hat{Y} = \\hat{Z}}, \\quad |YT| = |ZT|, \\quad \\hat{XTY} = \\hat{XTZ} = 90^\\circ',
        ]),
        steps: steps,
        canvasData: IsoEqCanvasData(
          totalSteps: steps.length,
          fills: const [
            IsoEqFilledRegion(
              vertices: [(x: xx, y: xy), (x: yx, y: yy), (x: tx, y: ty)],
              stepIndex: 4,
              role: IsoEqLayerRole.highlightShape,
              activeOnSteps: [4],
            ),
            IsoEqFilledRegion(
              vertices: [(x: xx, y: xy), (x: tx, y: ty), (x: zx, y: zy)],
              stepIndex: 4,
              role: IsoEqLayerRole.targetResult,
              activeOnSteps: [4],
            ),
          ],
          points: const [
            IsoEqGeomPoint(x: yx, y: yy, label: 'Y', stepIndex: 1, labelDx: -14, labelDy: 14),
            IsoEqGeomPoint(x: zx, y: zy, label: 'Z', stepIndex: 1, labelDx: 14, labelDy: 14),
            IsoEqGeomPoint(x: xx, y: xy, label: 'X', stepIndex: 1, labelDx: 0, labelDy: -16),
            IsoEqGeomPoint(x: tx, y: ty, label: 'T', stepIndex: 2, labelDx: 0, labelDy: 16, isHighlight: true),
          ],
          lines: const [
            IsoEqGeomLine(x1: yx, y1: yy, x2: xx, y2: xy, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1, activeOnSteps: [3]),
            IsoEqGeomLine(x1: zx, y1: zy, x2: xx, y2: xy, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1, activeOnSteps: [3]),
            IsoEqGeomLine(x1: yx, y1: yy, x2: tx, y2: ty, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 2, activeOnSteps: [5]),
            IsoEqGeomLine(x1: tx, y1: ty, x2: zx, y2: zy, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 2, activeOnSteps: [5]),
            IsoEqGeomLine(x1: xx, y1: xy, x2: tx, y2: ty, stepIndex: 2, role: IsoEqLayerRole.auxiliaryLine, isDashed: true, midLabel: 'Axis XT', activeOnSteps: [2, 3, 5]),
          ],
          arcs: [
            IsoEqGeomArc(cx: xx, cy: xy, radius: 0.78, startAngleRad: angXY, sweepAngleRad: angXT - angXY, stepIndex: 2, role: IsoEqLayerRole.highlightShape, label: 'a', activeOnSteps: const [2, 3]),
            IsoEqGeomArc(cx: xx, cy: xy, radius: 0.78, startAngleRad: angXT, sweepAngleRad: angXZ - angXT, stepIndex: 2, role: IsoEqLayerRole.highlightShape, label: 'b', activeOnSteps: const [2, 3]),
            IsoEqGeomArc(cx: yx, cy: yy, radius: 0.78, startAngleRad: 0, sweepAngleRad: angY, stepIndex: 4, role: IsoEqLayerRole.targetResult, isDoubleArc: true, label: '∠Y', activeOnSteps: const [4]),
            IsoEqGeomArc(cx: zx, cy: zy, radius: 0.78, startAngleRad: angZ, sweepAngleRad: math.pi - angZ, stepIndex: 4, role: IsoEqLayerRole.targetResult, isDoubleArc: true, label: '∠Z', activeOnSteps: const [4]),
          ],
          rightAngles: const [
            IsoEqGeomRightAngle(vx: tx, vy: ty, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.38, stepIndex: 5, activeOnSteps: [5]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\triangle XYT \\equiv \\triangle XZT \\; (\\text{SAS}) \\implies \\hat{Y} = \\hat{Z}, \\; |YT|=|ZT|, \\; 90^\\circ',
          card1Title: 'Congruence',
          card1LaTeX: '\\text{SAS } \\checkmark',
          card2Title: 'Base Angles',
          card2LaTeX: '\\mathbf{\\hat{Y} = \\hat{Z}}',
          card3Title: 'Corollaries',
          card3LaTeX: '|YT|=|ZT|, \\; 90^\\circ',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\hat{Y} = \\hat{Z}} \\; (\\text{Axis of Symmetry } \\overline{XT} \\perp \\overline{YZ})',
        ),
      );
    } else {
      // Variant 1: Formal Proof that Every Angle in an Equilateral Triangle Equals 60°!
      const double side = 4.2;
      final double h = side * math.sqrt(3) / 2.0;

      const proof = IsoEqFormalProof(
        theoremTitle: 'Equilateral Triangle Angle Proof (60° Each)',
        statementWords:
        'In any equilateral triangle (all three sides equal), all three interior angles are equal and each measures exactly 60°.',
        givenLaTeX: '\\triangle ABC \\text{ with } |AB| = |BC| = |CA|',
        toProveLaTeX: '\\hat{A} = \\hat{B} = \\hat{C} = 60^\\circ',
        constructionText: 'No extra construction line needed — apply Theorem 6 twice to two pairs of equal sides!',
        proofRows: [
          IsoEqProofRow(statementLaTeX: '|AB| = |AC| \\implies \\hat{B} = \\hat{C}', reasonText: 'Theorem 6 (Base angles opposite equal sides AB and AC)', stepIndex: 2),
          IsoEqProofRow(statementLaTeX: '|BA| = |BC| \\implies \\hat{A} = \\hat{C}', reasonText: 'Theorem 6 again (Base angles opposite equal sides BA and BC)', stepIndex: 2),
          IsoEqProofRow(statementLaTeX: '\\therefore \\; \\hat{A} = \\hat{B} = \\hat{C} = x', reasonText: 'All three interior angles are equal to the same size x', stepIndex: 3),
          IsoEqProofRow(statementLaTeX: 'x + x + x = 180^\\circ \\implies 3x = 180^\\circ', reasonText: 'Theorem 1 (Sum of angles of a triangle = 180°)', stepIndex: 3),
          IsoEqProofRow(statementLaTeX: '\\therefore \\; x = \\frac{180^\\circ}{3} = 60^\\circ', reasonText: 'Divide both sides by 3 — every angle is 60°! Q.E.D.', stepIndex: 3),
        ],
      );

      final List<IsoEqStep> steps = const [
        IsoEqStep(
          stepNumber: 1,
          ruleUsed: 'Definition of Equilateral Triangle',
          title: 'Step 1: Recall That an Equilateral Triangle Is a Special Isosceles Triangle!',
          description:
          '• An **equilateral triangle** has ALL THREE sides equal (**\$|AB| = |BC| = |CA|\$**, marked with matching single ticks **`|`**).\n'
              '• That means ANY pair of sides forms an isosceles triangle!',
          mathLinesLaTeX: ['|AB| = |BC| = |CA|'],
          isRuleRecall: true,
        ),
        IsoEqStep(
          stepNumber: 2,
          ruleUsed: 'Apply Theorem 6 Twice',
          title: 'Step 2: Use Theorem 6 Twice to Prove \$\\hat{A} = \\hat{B} = \\hat{C}\$!',
          description:
          '• Since **\$|AB| = |AC|\$**, Theorem 6 gives **\$\\hat{B} = \\hat{C}\$**.\n'
              '• Since **\$|BA| = |BC|\$**, Theorem 6 gives **\$\\hat{A} = \\hat{C}\$**.\n'
              '• Combining both: **\$\\hat{A} = \\hat{B} = \\hat{C}\$**!',
          mathLinesLaTeX: ['\\hat{B} = \\hat{C} \\text{ and } \\hat{A} = \\hat{C} \\implies \\mathbf{\\hat{A} = \\hat{B} = \\hat{C}}'],
        ),
        IsoEqStep(
          stepNumber: 3,
          ruleUsed: 'Theorem 1 (Triangle Sum = 180°)',
          title: 'Step 3: Let Each Equal Angle Be \$x\$ & Divide \$180^\\circ\$ by 3 → \$60^\\circ\$ Each!',
          description:
          '• **\$x + x + x = 180^\\circ \\implies 3x = 180^\\circ \\implies x = \\frac{180^\\circ}{3} = \\mathbf{60^\\circ}\$** ✓!',
          mathLinesLaTeX: ['3x = 180^\\circ \\implies \\mathbf{\\hat{A} = \\hat{B} = \\hat{C} = 60^\\circ} \\quad (\\text{Q.E.D.})'],
        ),
      ];

      const String hTex = '\\textbf{Equilateral Triangle Proof: } \\hat{A} = \\hat{B} = \\hat{C} = 60^\\circ';
      return IsoEqResult(
        isoMode: 0,
        variant: 1,
        ruleRecallTitle: 'Every Equilateral Triangle Has 3 Equal Sides AND Three 60° Angles!',
        ruleRecallBody: 'Because all 3 sides are equal, Theorem 6 forces all 3 angles to match (**\$180^\\circ \\div 3 = 60^\\circ\$** each)!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Each Interior ∠': '\\mathbf{60^\\circ}',
          'Each Exterior ∠': '180^\\circ - 60^\\circ = \\mathbf{120^\\circ}',
          'Axes of Symmetry': '\\mathbf{3 \\text{ axes}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const [
          '\\therefore \\; \\mathbf{\\hat{A} = \\hat{B} = \\hat{C} = 60^\\circ} \\quad (\\text{Q.E.D.})',
        ]),
        steps: steps,
        canvasData: IsoEqCanvasData(
          totalSteps: steps.length,
          fills: [
            IsoEqFilledRegion(
              vertices: [(x: 0, y: 0), (x: side, y: 0), (x: side / 2, y: h)],
              stepIndex: 1,
              role: IsoEqLayerRole.baseShape,
            ),
          ],
          points: [
            const IsoEqGeomPoint(x: 0, y: 0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
            const IsoEqGeomPoint(x: side, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            IsoEqGeomPoint(x: side / 2, y: h, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
          ],
          lines: [
            const IsoEqGeomLine(x1: 0, y1: 0, x2: side, y2: 0, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1),
            IsoEqGeomLine(x1: 0, y1: 0, x2: side / 2, y2: h, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1),
            IsoEqGeomLine(x1: side, y1: 0, x2: side / 2, y2: h, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1),
          ],
          arcs: [
            const IsoEqGeomArc(cx: 0, cy: 0, radius: 0.78, startAngleRad: 0, sweepAngleRad: math.pi / 3, stepIndex: 2, role: IsoEqLayerRole.targetResult, label: '60°', activeOnSteps: [2, 3]),
            const IsoEqGeomArc(cx: side, cy: 0, radius: 0.78, startAngleRad: 2 * math.pi / 3, sweepAngleRad: math.pi / 3, stepIndex: 2, role: IsoEqLayerRole.targetResult, label: '60°', activeOnSteps: [2, 3]),
            IsoEqGeomArc(cx: side / 2, cy: h, radius: 0.78, startAngleRad: 4 * math.pi / 3, sweepAngleRad: math.pi / 3, stepIndex: 2, role: IsoEqLayerRole.targetResult, label: '60°', activeOnSteps: [2, 3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '|AB| = |BC| = |CA| \\implies 3x = 180^\\circ \\implies x = 60^\\circ',
          card1Title: 'Equal Sides',
          card1LaTeX: '3 \\text{ sides}',
          card2Title: 'Each Interior',
          card2LaTeX: '\\mathbf{60^\\circ}',
          card3Title: 'Each Exterior',
          card3LaTeX: '120^\\circ',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\hat{A} = \\hat{B} = \\hat{C} = 60^\\circ}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 1: SINGLE ISOSCELES TRIANGLE SOLVER (Ex. 11, Ex. 13.5 #1, #2, #5, Ex. 13.2 #1)
  // ===========================================================================
  static IsoEqResult _solveSingleIsosceles({
    required int variant,
    required String p1Raw,
  }) {
    final List<IsoEqStep> steps = [];
    late double verticalAng;
    late double baseAng;
    late double baseExtAng;
    late double apexExtAng;

    if (variant == 0) {
      // Given Vertical (Apex) Angle V -> Base angles = (180 - V)/2 + Base Exterior = 180 - B
      verticalAng = _parsePos(p1Raw, 'Vertical (Apex) Angle (°)');
      if (verticalAng >= 180.0 - 1e-6) {
        throw const FormatException('Vertical angle must be strictly between 0° and 180°.');
      }
      baseAng = (180.0 - verticalAng) / 2.0;
      baseExtAng = 180.0 - baseAng;
      apexExtAng = 180.0 - verticalAng;

      steps.add(IsoEqStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 6 (Base Angles Are Equal)',
        title: 'Step 1: Label Both Equal Base Angles as \$x\$ & Write Triangle Sum = \$180^\\circ\$',
        description:
        '• Because the two legs are equal (**\$|HJ| = |HK|\$**), Theorem 6 tells us both base angles are equal: **\$\\hat{J} = \\hat{K} = x\$**!\n'
            '• Set up Theorem 1: **\$x + x + ${fmt(verticalAng)}^\\circ = 180^\\circ\$**.',
        mathLinesLaTeX: ['2x + ${fmt(verticalAng)}^\\circ = 180^\\circ'],
        isRuleRecall: true,
      ));
      steps.add(IsoEqStep(
        stepNumber: 2,
        ruleUsed: 'Subtract Vertical Angle & Divide by 2',
        title: 'Step 2: Subtract \$${fmt(verticalAng)}^\\circ\$ From \$180^\\circ\$, Then Divide by 2!',
        description:
        '• **\$2x = 180^\\circ - ${fmt(verticalAng)}^\\circ = ${fmt(180 - verticalAng)}^\\circ\$**.\n'
            '• Divide by 2: **\$x = \\frac{${fmt(180 - verticalAng)}^\\circ}{2} = \\mathbf{${fmt(baseAng)}^\\circ}\$** each!',
        mathLinesLaTeX: [
          '2x = ${fmt(180 - verticalAng)}^\\circ \\implies x = \\frac{${fmt(180 - verticalAng)}^\\circ}{2} = \\mathbf{${fmt(baseAng)}^\\circ}',
        ],
      ));
      steps.add(IsoEqStep(
        stepNumber: 3,
        ruleUsed: 'Extended Base Exterior Angle',
        title: 'Step 3: Find Exterior Angle at Extended Base (\$\\hat{HKL} = ${fmt(baseExtAng)}^\\circ\$) & Verify!',
        description:
        '• If base **\$\\overline{JK}\$** is extended to **\$L\$**, **\$\\hat{HKL} = 180^\\circ - ${fmt(baseAng)}^\\circ = \\mathbf{${fmt(baseExtAng)}^\\circ}\$** (also equals **\$${fmt(verticalAng)}^\\circ + ${fmt(baseAng)}^\\circ = ${fmt(baseExtAng)}^\\circ\$** by Theorem 2 ✓)!',
        mathLinesLaTeX: [
          '\\text{Base Exterior } \\hat{HKL} = 180^\\circ - ${fmt(baseAng)}^\\circ = \\mathbf{${fmt(baseExtAng)}^\\circ}',
          '\\text{Check: } ${fmt(verticalAng)}^\\circ + ${fmt(baseAng)}^\\circ + ${fmt(baseAng)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark',
        ],
      ));
    } else if (variant == 1) {
      // Given Base Angle B (Example 11: ∠J = 69° -> ∠HKL = 111°; Ex. 13.5 #1c: 70°)
      baseAng = _parsePos(p1Raw, 'Base Angle (°)');
      if (baseAng >= 90.0 - 1e-6) {
        throw const FormatException(
          'Impossible Isosceles Triangle! Each base angle MUST be strictly acute (< 90°), otherwise two base angles would already add up to ≥ 180°!',
        );
      }
      verticalAng = 180.0 - 2.0 * baseAng;
      baseExtAng = 180.0 - baseAng;
      apexExtAng = 180.0 - verticalAng;

      steps.add(IsoEqStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 6 (Base Angles Equal)',
        title: 'Step 1: Match Both Base Angles Immediately → \$\\hat{J} = \\hat{K} = ${fmt(baseAng)}^\\circ\$!',
        description:
        '• Because **\$|HJ| = |HK|\$**, Theorem 6 guarantees the other base angle is ALSO **\$\\hat{HKJ} = ${fmt(baseAng)}^\\circ\$**!',
        mathLinesLaTeX: ['\\hat{J} = \\hat{HKJ} = \\mathbf{${fmt(baseAng)}^\\circ} \\quad (\\text{Base angles of isosceles } \\triangle)'],
        isRuleRecall: true,
      ));
      steps.add(IsoEqStep(
        stepNumber: 2,
        ruleUsed: 'Straight Line (180°) → Exterior ∠HKL',
        title: 'Step 2: Find Exterior Angle at Extended Base \$\\hat{HKL} = 180^\\circ - ${fmt(baseAng)}^\\circ\$!',
        description:
        '• Angles **\$\\hat{HKJ}\$** and **\$\\hat{HKL}\$** sit side-by-side on straight line **\$JKL\$**:\n'
            '• **\$\\hat{HKL} = 180^\\circ - ${fmt(baseAng)}^\\circ = \\mathbf{${fmt(baseExtAng)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '\\hat{HKJ} + \\hat{HKL} = 180^\\circ \\quad (\\text{Angles on a straight line})',
          '\\hat{HKL} = 180^\\circ - ${fmt(baseAng)}^\\circ = \\mathbf{${fmt(baseExtAng)}^\\circ}',
        ],
      ));
      steps.add(IsoEqStep(
        stepNumber: 3,
        ruleUsed: 'Theorem 1 → Vertical (Apex) Angle',
        title: 'Step 3: Unlock the Vertical (Apex) Angle \$\\hat{H} = ${fmt(verticalAng)}^\\circ\$ & Cross-Check!',
        description:
        '• **\$\\hat{H} = 180^\\circ - (${fmt(baseAng)}^\\circ + ${fmt(baseAng)}^\\circ) = 180^\\circ - ${fmt(2 * baseAng)}^\\circ = \\mathbf{${fmt(verticalAng)}^\\circ}\$**!\n'
            '• **Theorem 2 Check:** **\$\\hat{H} + \\hat{J} = ${fmt(verticalAng)}^\\circ + ${fmt(baseAng)}^\\circ = ${fmt(baseExtAng)}^\\circ = \\hat{HKL}\$** ✓!',
        mathLinesLaTeX: ['\\hat{H} = 180^\\circ - 2(${fmt(baseAng)}^\\circ) = \\mathbf{${fmt(verticalAng)}^\\circ}'],
      ));
    } else if (variant == 2) {
      // Given Exterior Angle at Base (Ex. 13.5 #1b: 136°, #1d: 140°, #5: 121°)
      baseExtAng = _parsePos(p1Raw, 'Exterior Angle at Base (°)');
      if (baseExtAng <= 90.0 + 1e-6 || baseExtAng >= 180.0 - 1e-6) {
        throw const FormatException(
          'An exterior angle at the base of an isosceles triangle MUST be strictly obtuse (between 90° and 180°) because the interior base angle must be acute (< 90°)!',
        );
      }
      baseAng = 180.0 - baseExtAng;
      verticalAng = 180.0 - 2.0 * baseAng;
      apexExtAng = 180.0 - verticalAng;

      steps.add(IsoEqStep(
        stepNumber: 1,
        ruleUsed: 'Straight Line (180°)',
        title: 'Step 1: Find Adjacent Interior Base Angle From Straight Line (\$180^\\circ - ${fmt(baseExtAng)}^\\circ\$)!',
        description:
        '• The exterior angle **\$${fmt(baseExtAng)}^\\circ\$** and its adjacent interior base angle sit on a straight line:\n'
            '• **\$\\text{Base Angle} = 180^\\circ - ${fmt(baseExtAng)}^\\circ = \\mathbf{${fmt(baseAng)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\hat{K} = 180^\\circ - ${fmt(baseExtAng)}^\\circ = \\mathbf{${fmt(baseAng)}^\\circ}'],
        isRuleRecall: true,
      ));
      steps.add(IsoEqStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 6 (Base Angles Equal)',
        title: 'Step 2: Copy Equal Base Angle → Both Base Angles Are \$${fmt(baseAng)}^\\circ\$!',
        description: '• By **Theorem 6**, the other base angle is ALSO **\$\\hat{J} = \\hat{K} = ${fmt(baseAng)}^\\circ\$**!',
        mathLinesLaTeX: ['\\hat{J} = \\hat{K} = \\mathbf{${fmt(baseAng)}^\\circ}'],
      ));
      steps.add(IsoEqStep(
        stepNumber: 3,
        ruleUsed: 'Theorem 1 (Triangle Sum = 180°)',
        title: 'Step 3: Find Vertical (Apex) Angle \$\\hat{H} = 180^\\circ - 2(${fmt(baseAng)}^\\circ) = ${fmt(verticalAng)}^\\circ\$!',
        description:
        '• **\$\\hat{H} = 180^\\circ - ${fmt(2 * baseAng)}^\\circ = \\mathbf{${fmt(verticalAng)}^\\circ}\$**!\n'
            '• **Theorem 2 Check:** **\$${fmt(verticalAng)}^\\circ + ${fmt(baseAng)}^\\circ = ${fmt(baseExtAng)}^\\circ\$** ✓!',
        mathLinesLaTeX: ['\\hat{H} = 180^\\circ - ${fmt(2 * baseAng)}^\\circ = \\mathbf{${fmt(verticalAng)}^\\circ}'],
      ));
    } else {
      // Variant 3: Given Exterior Angle at Apex (Ex. 13.2 #1: 126° -> Base = 63°, Apex = 54°!)
      apexExtAng = _parsePos(p1Raw, 'Exterior Angle at Apex (°)');
      if (apexExtAng >= 180.0 - 1e-6) {
        throw const FormatException('Exterior angle at apex must be strictly between 0° and 180°.');
      }
      baseAng = apexExtAng / 2.0;
      verticalAng = 180.0 - apexExtAng;
      baseExtAng = 180.0 - baseAng;

      steps.add(IsoEqStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 2 + Theorem 6 (Fastest Exam Shortcut!)',
        title: 'Step 1: Set Sum of Both Equal Base Angles Equal to Apex Exterior Angle \$${fmt(apexExtAng)}^\\circ\$!',
        description:
        '• By **Theorem 2**, the exterior angle at apex **\$H\$** equals the sum of the two opposite interior base angles (**\$\\hat{J} + \\hat{K}\$**).\n'
            '• By **Theorem 6**, **\$\\hat{J} = \\hat{K}\$**, so **\$2\\hat{J} = ${fmt(apexExtAng)}^\\circ \\implies \\hat{J} = \\frac{${fmt(apexExtAng)}^\\circ}{2} = \\mathbf{${fmt(baseAng)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '\\hat{J} + \\hat{K} = ${fmt(apexExtAng)}^\\circ \\implies 2\\hat{J} = ${fmt(apexExtAng)}^\\circ',
          '\\therefore \\; \\hat{J} = \\hat{K} = \\frac{${fmt(apexExtAng)}^\\circ}{2} = \\mathbf{${fmt(baseAng)}^\\circ}',
        ],
        isRuleRecall: true,
      ));
      steps.add(IsoEqStep(
        stepNumber: 2,
        ruleUsed: 'Straight-Line Cross-Check',
        title: 'Step 2: Find Interior Vertical Angle \$\\hat{H} = 180^\\circ - ${fmt(apexExtAng)}^\\circ = ${fmt(verticalAng)}^\\circ\$ & Verify!',
        description:
        '• Interior vertical angle = **\$180^\\circ - ${fmt(apexExtAng)}^\\circ = ${fmt(verticalAng)}^\\circ\$**.\n'
            '• Triangle sum check: **\$${fmt(verticalAng)}^\\circ + ${fmt(baseAng)}^\\circ + ${fmt(baseAng)}^\\circ = 180^\\circ\$** ✓!',
        mathLinesLaTeX: [
          '\\hat{H} = 180^\\circ - ${fmt(apexExtAng)}^\\circ = \\mathbf{${fmt(verticalAng)}^\\circ}',
          '${fmt(verticalAng)}^\\circ + ${fmt(baseAng)}^\\circ + ${fmt(baseAng)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark',
        ],
      ));
    }

    // Build accurate Euclidean diagram of isosceles △HJK with extended base to L (or apex ext)!
    final double drawBaseAng = baseAng.clamp(22.0, 78.0);
    const double baseLen = 4.2;
    final double h = (baseLen / 2.0) * math.tan(_degToRad(drawBaseAng));
    final double hx = baseLen / 2.0, hy = h;
    final double angHJ = math.atan2(-hy, -hx);
    final double angHK = math.atan2(-hy, baseLen - hx);
    final double angKH = math.atan2(hy, hx - baseLen);

    final List<IsoEqGeomLine> lines = [
      const IsoEqGeomLine(x1: 0, y1: 0, x2: baseLen, y2: 0, stepIndex: 1, role: IsoEqLayerRole.baseShape),
      IsoEqGeomLine(x1: 0, y1: 0, x2: hx, y2: hy, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1),
      IsoEqGeomLine(x1: baseLen, y1: 0, x2: hx, y2: hy, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1),
      const IsoEqGeomLine(x1: baseLen, y1: 0, x2: baseLen + 2.0, y2: 0, stepIndex: 1, role: IsoEqLayerRole.auxiliaryLine, arrowEnd: true),
    ];

    final List<IsoEqGeomPoint> pts = [
      const IsoEqGeomPoint(x: 0, y: 0, label: 'J', stepIndex: 1, labelDx: -14, labelDy: 14),
      const IsoEqGeomPoint(x: baseLen, y: 0, label: 'K', stepIndex: 1, labelDx: 0, labelDy: 16),
      const IsoEqGeomPoint(x: baseLen + 2.0, y: 0, label: 'L', stepIndex: 1, labelDx: 14, labelDy: 14),
      IsoEqGeomPoint(x: hx, y: hy, label: 'H', stepIndex: 1, labelDx: 0, labelDy: -16, isHighlight: true),
    ];

    if (variant == 3) {
      // Extend side KH straight past H to show apex exterior angle!
      final double dx = hx - baseLen, dy = hy;
      final double dLen = math.sqrt(dx * dx + dy * dy);
      lines.add(IsoEqGeomLine(
        x1: hx,
        y1: hy,
        x2: hx + (dx / dLen) * 1.6,
        y2: hy + (dy / dLen) * 1.6,
        stepIndex: 1,
        role: IsoEqLayerRole.auxiliaryLine,
        arrowEnd: true,
      ));
    }

    final List<IsoEqGeomArc> arcs = [
      IsoEqGeomArc(cx: 0, cy: 0, radius: 0.78, startAngleRad: 0, sweepAngleRad: _degToRad(drawBaseAng), stepIndex: 1, role: IsoEqLayerRole.highlightShape, label: '${fmt(baseAng)}°'),
      IsoEqGeomArc(cx: baseLen, cy: 0, radius: 0.78, startAngleRad: angKH, sweepAngleRad: math.pi - angKH, stepIndex: 1, role: IsoEqLayerRole.highlightShape, label: '${fmt(baseAng)}°'),
      IsoEqGeomArc(cx: hx, cy: hy, radius: 0.78, startAngleRad: angHJ, sweepAngleRad: angHK - angHJ, stepIndex: 1, role: IsoEqLayerRole.baseShape, label: '${fmt(verticalAng)}°'),
      IsoEqGeomArc(cx: baseLen, cy: 0, radius: 0.92, startAngleRad: 0, sweepAngleRad: angKH, stepIndex: 1, role: IsoEqLayerRole.targetResult, label: 'Ext ${fmt(baseExtAng)}°', labelRadiusOffset: 0.62),
    ];

    final String hTex =
        '\\textbf{Isosceles } \\triangle HJK: \\; \\hat{H}=${fmt(verticalAng)}^\\circ, \\; \\hat{J}=\\hat{K}=${fmt(baseAng)}^\\circ';
    return IsoEqResult(
      isoMode: 1,
      variant: variant,
      ruleRecallTitle: 'One Angle Unlocks EVERY Angle of an Isosceles Triangle!',
      ruleRecallBody:
      'Because the two base angles are equal (**\$B + B + V = 180^\\circ\$**), knowing ANY single interior or exterior angle immediately unlocks all four angles!',
      finalAnswersLaTeX: {
        'Vertical (Apex) ∠': '\\mathbf{${fmt(verticalAng)}^\\circ}',
        'Each Base Angle': '\\mathbf{${fmt(baseAng)}^\\circ}',
        'Base Exterior ∠HKL': '\\mathbf{${fmt(baseExtAng)}^\\circ}',
        '180° Check': '${fmt(verticalAng)}^\\circ + ${fmt(baseAng)}^\\circ + ${fmt(baseAng)}^\\circ = 180^\\circ \\; \\checkmark',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{Vertical} = \\mathbf{${fmt(verticalAng)}^\\circ}, \\quad \\text{Base} = \\mathbf{${fmt(baseAng)}^\\circ} \\text{ each}, \\quad \\text{Base Ext} = \\mathbf{${fmt(baseExtAng)}^\\circ}',
      ]),
      steps: steps,
      canvasData: IsoEqCanvasData(
        totalSteps: steps.length,
        fills: [
          IsoEqFilledRegion(
            vertices: [(x: 0, y: 0), (x: baseLen, y: 0), (x: hx, y: hy)],
            stepIndex: 1,
            role: IsoEqLayerRole.baseShape,
          ),
        ],
        points: pts,
        lines: lines,
        arcs: arcs,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{Base Exterior } \\hat{HKL} = ${fmt(baseExtAng)}^\\circ, \\; \\text{Apex Exterior} = ${fmt(apexExtAng)}^\\circ',
        card1Title: 'Vertical ∠',
        card1LaTeX: '\\mathbf{${fmt(verticalAng)}^\\circ}',
        card2Title: 'Base ∠s',
        card2LaTeX: '\\mathbf{${fmt(baseAng)}^\\circ} \\text{ each}',
        card3Title: 'Base Ext ∠',
        card3LaTeX: '\\mathbf{${fmt(baseExtAng)}^\\circ}',
        bottomSummaryLaTeX: '\\text{Angles: } ${fmt(verticalAng)}^\\circ, \\; ${fmt(baseAng)}^\\circ, \\; ${fmt(baseAng)}^\\circ \\; | \\; \\text{Ext} = \\mathbf{${fmt(baseExtAng)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: CONVERSE PROOF CHECKER — PROVE A TRIANGLE IS ISOSCELES (Example 12)
  // ===========================================================================
  static IsoEqResult _solveConverseChecker({
    required String p1Raw,
    required String p2Raw,
  }) {
    final double angB = _parsePos(p1Raw, 'Angle ∠B (°)');
    final double angC = _parsePos(p2Raw, 'Angle ∠C (°)');
    if (angB + angC >= 180.0 - 1e-6) {
      throw FormatException(
        'Impossible Triangle! ∠B + ∠C = ${fmt(angB + angC)}° (≥ 180°).',
      );
    }
    final double angA = 180.0 - (angB + angC);

    final bool eqAB = (angA - angB).abs() < 1e-5;
    final bool eqBC = (angB - angC).abs() < 1e-5;
    final bool eqAC = (angA - angC).abs() < 1e-5;

    late String verdict;
    late String equalSidesTex;
    late String oppExplain;
    IsoEqFormalProof? proof;

    if (eqAB && eqBC) {
      verdict = 'Equilateral Triangle (All 3 Sides Equal!)';
      equalSidesTex = '|AB| = |BC| = |CA|';
      oppExplain = 'All three interior angles equal **\$60^\\circ\$**, so all three opposite sides are equal: **\$|AB| = |BC| = |CA|\$**!';
    } else if (eqAB) {
      verdict = 'Isosceles Triangle — Proved |CA| = |CB|!';
      equalSidesTex = '|CA| = |CB|';
      oppExplain = 'Side opposite **\$\\hat{A}\$** is **\$|CB|\$** and side opposite **\$\\hat{B}\$** is **\$|CA|\$**. Because **\$\\hat{A} = \\hat{B} = ${fmt(angA)}^\\circ\$**, the Converse of Theorem 6 proves **\$|CA| = |CB|\$**!';
    } else if (eqBC) {
      verdict = 'Isosceles Triangle — Proved |AB| = |AC|!';
      equalSidesTex = '|AB| = |AC|';
      oppExplain = 'Side opposite **\$\\hat{B}\$** is **\$|AC|\$** and side opposite **\$\\hat{C}\$** is **\$|AB|\$**. Because **\$\\hat{B} = \\hat{C} = ${fmt(angB)}^\\circ\$**, the Converse of Theorem 6 proves **\$|AB| = |AC|\$**!';
    } else if (eqAC) {
      verdict = 'Isosceles Triangle — Proved |BC| = |BA|!';
      equalSidesTex = '|BC| = |BA|';
      oppExplain = 'Side opposite **\$\\hat{A}\$** is **\$|BC|\$** and side opposite **\$\\hat{C}\$** is **\$|BA|\$**. Because **\$\\hat{A} = \\hat{C} = ${fmt(angA)}^\\circ\$**, the Converse of Theorem 6 proves **\$|BC| = |BA|\$**!';
    } else {
      verdict = 'Scalene Triangle (NOT Isosceles)';
      equalSidesTex = '|AB| \\neq |BC| \\neq |CA|';
      oppExplain = 'All three angles (**\$${fmt(angA)}^\\circ, ${fmt(angB)}^\\circ, ${fmt(angC)}^\\circ\$**) are completely different, so NO two sides can be equal — it is a **Scalene Triangle**!';
    }

    if (eqAB || eqBC || eqAC) {
      proof = IsoEqFormalProof(
        theoremTitle: 'Converse of Theorem 6 Proof',
        statementWords:
        'In △ABC with ∠B = ${fmt(angB)}° and ∠C = ${fmt(angC)}°, prove that ${equalSidesTex.replaceAll("|", "|")}.',
        givenLaTeX: '\\triangle ABC \\text{ with } \\hat{B} = ${fmt(angB)}^\\circ \\text{ and } \\hat{C} = ${fmt(angC)}^\\circ',
        toProveLaTeX: equalSidesTex,
        constructionText: 'No extra construction needed — calculate ∠A first using Theorem 1.',
        proofRows: [
          IsoEqProofRow(statementLaTeX: '\\hat{A} + \\hat{B} + \\hat{C} = 180^\\circ', reasonText: 'Theorem 1 (Sum of angles of a triangle = 180°)', stepIndex: 1),
          IsoEqProofRow(statementLaTeX: '\\hat{A} + ${fmt(angB)}^\\circ + ${fmt(angC)}^\\circ = 180^\\circ', reasonText: 'Substitute given values of ∠B and ∠C', stepIndex: 1),
          IsoEqProofRow(statementLaTeX: '\\hat{A} = 180^\\circ - ${fmt(angB + angC)}^\\circ = ${fmt(angA)}^\\circ', reasonText: 'Add known angles, then subtract from 180°', stepIndex: 2),
          IsoEqProofRow(statementLaTeX: '\\therefore \\; $equalSidesTex', reasonText: 'Sides opposite equal angles in a triangle are equal (Converse of Theorem 6 — Q.E.D.)', stepIndex: 3),
        ],
      );
    }

    final List<IsoEqStep> steps = [
      IsoEqStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 1 (Find Missing Third Angle ∠A)',
        title: 'Step 1: Set Up Triangle Angle Sum for \$\\triangle ABC\$',
        description:
        '• Before checking if a triangle is isosceles, we MUST find the missing third angle **\$\\hat{A}\$**!',
        mathLinesLaTeX: [
          '\\hat{A} + \\hat{B} + \\hat{C} = 180^\\circ',
          '\\hat{A} + ${fmt(angB)}^\\circ + ${fmt(angC)}^\\circ = 180^\\circ',
        ],
        isRuleRecall: true,
      ),
      IsoEqStep(
        stepNumber: 2,
        ruleUsed: 'Add & Subtract From 180°',
        title: 'Step 2: Calculate \$\\hat{A} = 180^\\circ - ${fmt(angB + angC)}^\\circ = ${fmt(angA)}^\\circ\$!',
        description:
        '• Add **\$${fmt(angB)}^\\circ + ${fmt(angC)}^\\circ = ${fmt(angB + angC)}^\\circ\$**, then subtract from **\$180^\\circ\$**: **\$\\hat{A} = \\mathbf{${fmt(angA)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\hat{A} = 180^\\circ - ${fmt(angB + angC)}^\\circ = \\mathbf{${fmt(angA)}^\\circ}'],
      ),
      IsoEqStep(
        stepNumber: 3,
        ruleUsed: 'Converse of Theorem 6 (Map Equal Angles → Opposite Sides!)',
        title: 'Step 3: Compare All Three Angles & Map Opposite Sides → $verdict',
        description: '• $oppExplain',
        mathLinesLaTeX: ['\\therefore \\; \\mathbf{$equalSidesTex}'],
      ),
    ];

    // True-angle triangle drawing!
    const double base = 4.6;
    final double leftLen = base * math.sin(_degToRad(angC)) / math.sin(_degToRad(angA));
    final double ax = leftLen * math.cos(_degToRad(angB));
    final double ay = leftLen * math.sin(_degToRad(angB));
    final double angAB = math.atan2(-ay, -ax);
    final double angAC = math.atan2(-ay, base - ax);
    final double angCA = math.atan2(ay, ax - base);

    final String hTex = '\\textbf{Converse Checker: } \\hat{B}=${fmt(angB)}^\\circ, \\; \\hat{C}=${fmt(angC)}^\\circ \\implies \\hat{A}=${fmt(angA)}^\\circ';
    return IsoEqResult(
      isoMode: 2,
      variant: 0,
      ruleRecallTitle: 'Converse of Theorem 6: Equal Angles Prove Equal Opposite Sides!',
      ruleRecallBody:
      'To match the right opposite side quickly: **cover up the angle\'s letter** in \$\\triangle ABC\$ — the two remaining letters name the opposite side (e.g., opposite **\$\\hat{A}\$** is **\$|BC|\$**, opposite **\$\\hat{B}\$** is **\$|AC|\$**)!',
      formalProof: proof,
      finalAnswersLaTeX: {
        'Calculated ∠A': '\\mathbf{${fmt(angA)}^\\circ}',
        'Equal Sides Proof': '\\mathbf{$equalSidesTex}',
        'Verdict': '\\mathbf{\\text{${_escTexText(verdict)}}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{$equalSidesTex}']),
      steps: steps,
      canvasData: IsoEqCanvasData(
        totalSteps: steps.length,
        fills: [
          IsoEqFilledRegion(
            vertices: [(x: 0, y: 0), (x: base, y: 0), (x: ax, y: ay)],
            stepIndex: 1,
            role: IsoEqLayerRole.baseShape,
          ),
        ],
        points: [
          const IsoEqGeomPoint(x: 0, y: 0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
          const IsoEqGeomPoint(x: base, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
          IsoEqGeomPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16, isHighlight: true),
        ],
        lines: [
          IsoEqGeomLine(x1: 0, y1: 0, x2: base, y2: 0, stepIndex: 1, role: (eqAB || eqAC) ? IsoEqLayerRole.targetResult : IsoEqLayerRole.baseShape, equalTickMarks: (eqAB || eqAC) ? 1 : 0, activeOnSteps: (eqAB || eqAC) ? const [3] : const []),
          IsoEqGeomLine(x1: 0, y1: 0, x2: ax, y2: ay, stepIndex: 1, role: (eqBC || eqAC) ? IsoEqLayerRole.targetResult : IsoEqLayerRole.baseShape, equalTickMarks: (eqBC || eqAC) ? 1 : 0, activeOnSteps: (eqBC || eqAC) ? const [3] : const []),
          IsoEqGeomLine(x1: base, y1: 0, x2: ax, y2: ay, stepIndex: 1, role: (eqAB || eqBC) ? IsoEqLayerRole.targetResult : IsoEqLayerRole.baseShape, equalTickMarks: (eqAB || eqBC) ? 1 : 0, activeOnSteps: (eqAB || eqBC) ? const [3] : const []),
        ],
        arcs: [
          IsoEqGeomArc(cx: 0, cy: 0, radius: 0.78, startAngleRad: 0, sweepAngleRad: _degToRad(angB), stepIndex: 1, role: (eqAB || eqBC) ? IsoEqLayerRole.targetResult : IsoEqLayerRole.highlightShape, label: 'B=${fmt(angB)}°'),
          IsoEqGeomArc(cx: base, cy: 0, radius: 0.78, startAngleRad: angCA, sweepAngleRad: math.pi - angCA, stepIndex: 1, role: (eqBC || eqAC) ? IsoEqLayerRole.targetResult : IsoEqLayerRole.highlightShape, label: 'C=${fmt(angC)}°'),
          IsoEqGeomArc(cx: ax, cy: ay, radius: 0.78, startAngleRad: angAB, sweepAngleRad: angAC - angAB, stepIndex: 2, role: (eqAB || eqAC) ? IsoEqLayerRole.targetResult : IsoEqLayerRole.highlightShape, label: 'A=${fmt(angA)}°', activeOnSteps: const [2, 3]),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '$equalSidesTex \\; (\\text{Converse of Theorem 6})',
        card1Title: 'Solved ∠A',
        card1LaTeX: '\\mathbf{${fmt(angA)}^\\circ}',
        card2Title: 'Equal Sides',
        card2LaTeX: '\\mathbf{$equalSidesTex}',
        card3Title: '180° Check',
        card3LaTeX: '180^\\circ \\; \\checkmark',
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$equalSidesTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: ISOSCELES ANGLE-RATIO & LINEAR WORD PROBLEMS (WAEC Ex. 13.5 #4 & #9)
  // ===========================================================================
  static IsoEqResult _solveIsoscelesRatio({
    required int variant,
    required String p1Raw,
    required String p2Raw,
  }) {
    final List<IsoEqStep> steps = [];
    late double baseAng;
    late double vertAng;
    late double solX;
    String varLbl = 'x';
    String headerTex = '';

    if (variant == 0) {
      // Vertical Angle = k * Base Angle (WAEC Ex. 13.5 #4: k = 4 -> Base 30°, Vertical 120°)
      final double k = _parsePos(p1Raw, 'Multiplier k (Vertical = k × Base)');
      final double totalCoeff = 2.0 + k;
      solX = 180.0 / totalCoeff;
      baseAng = solX;
      vertAng = k * solX;

      steps.add(IsoEqStep(
        stepNumber: 1,
        ruleUsed: 'Model Word Problem With Algebra',
        title: 'Step 1: Let Each Equal Base Angle Be \$x\$ → Then Vertical Angle = \$${fmt(k)}x\$!',
        description:
        '• In an isosceles triangle, BOTH base angles are equal (**\$x\$** and **\$x\$**).\n'
            '• Since the vertical angle is **\$${fmt(k)}\$ times** a base angle, write Vertical Angle = **\$${fmt(k)}x\$**!',
        mathLinesLaTeX: ['x + x + ${fmt(k)}x = 180^\\circ \\quad (\\text{Sum of angles of a } \\triangle)'],
        isRuleRecall: true,
      ));
      steps.add(IsoEqStep(
        stepNumber: 2,
        ruleUsed: 'Collect Like Terms & Divide',
        title: 'Step 2: Combine \$(1 + 1 + ${fmt(k)})x = ${fmt(totalCoeff)}x\$ & Divide \$180^\\circ\$ by \$${fmt(totalCoeff)}\$!',
        description:
        '• **\$${fmt(totalCoeff)}x = 180^\\circ \\implies x = \\frac{180^\\circ}{${fmt(totalCoeff)}} = \\mathbf{${fmt(baseAng)}^\\circ}\$**!\n'
            '• Vertical angle = **\$${fmt(k)} \\times ${fmt(baseAng)}^\\circ = \\mathbf{${fmt(vertAng)}^\\circ}\$**.\n'
            '• **Check:** **\$${fmt(baseAng)}^\\circ + ${fmt(baseAng)}^\\circ + ${fmt(vertAng)}^\\circ = 180^\\circ\$** ✓!',
        mathLinesLaTeX: [
          '${fmt(totalCoeff)}x = 180^\\circ \\implies x = \\mathbf{${fmt(baseAng)}^\\circ} \\; (\\text{each base } \\angle)',
          '\\text{Vertical } \\angle = ${fmt(k)} \\times ${fmt(baseAng)}^\\circ = \\mathbf{${fmt(vertAng)}^\\circ}',
        ],
      ));
      headerTex = '\\textbf{Isosceles Ratio: } \\text{Vertical} = ${fmt(k)} \\times \\text{Base}';
    } else if (variant == 1) {
      // Base Angle = k * Vertical Angle (Ex. 13.5 #9: k = 4 -> Vertical 20°, Base 80°, 80°)
      final double k = _parsePos(p1Raw, 'Multiplier k (Base = k × Vertical)');
      final double totalCoeff = 1.0 + 2.0 * k;
      solX = 180.0 / totalCoeff;
      vertAng = solX;
      baseAng = k * solX;

      steps.add(IsoEqStep(
        stepNumber: 1,
        ruleUsed: 'Model Word Problem With Algebra',
        title: 'Step 1: Let Vertical Angle Be \$x\$ → Then EACH Base Angle = \$${fmt(k)}x\$!',
        description:
        '• Let the vertical angle be **\$x\$**; then BOTH equal base angles are **\$${fmt(k)}x\$** and **\$${fmt(k)}x\$**!\n'
            '• *(Careful: never forget to add **BOTH** base angles!)*',
        mathLinesLaTeX: ['x + ${fmt(k)}x + ${fmt(k)}x = 180^\\circ'],
        isRuleRecall: true,
      ));
      steps.add(IsoEqStep(
        stepNumber: 2,
        ruleUsed: 'Collect Like Terms & Divide',
        title: 'Step 2: Combine \$(1 + ${fmt(k)} + ${fmt(k)})x = ${fmt(totalCoeff)}x\$ & Solve for All 3 Angles!',
        description:
        '• **\$${fmt(totalCoeff)}x = 180^\\circ \\implies x = \\frac{180^\\circ}{${fmt(totalCoeff)}} = \\mathbf{${fmt(vertAng)}^\\circ}\$**!\n'
            '• Each base angle = **\$${fmt(k)} \\times ${fmt(vertAng)}^\\circ = \\mathbf{${fmt(baseAng)}^\\circ}\$**.\n'
            '• **Check:** **\$${fmt(vertAng)}^\\circ + ${fmt(baseAng)}^\\circ + ${fmt(baseAng)}^\\circ = 180^\\circ\$** ✓!',
        mathLinesLaTeX: [
          '${fmt(totalCoeff)}x = 180^\\circ \\implies x = \\mathbf{${fmt(vertAng)}^\\circ} \\; (\\text{vertical } \\angle)',
          '\\text{Each Base } \\angle = ${fmt(k)} \\times ${fmt(vertAng)}^\\circ = \\mathbf{${fmt(baseAng)}^\\circ}',
        ],
      ));
      headerTex = '\\textbf{Isosceles Ratio: } \\text{Base} = ${fmt(k)} \\times \\text{Vertical}';
    } else {
      // Variant 2: General Algebraic Base & Vertical Expressions (2 * Base + Vertical = 180°)
      final eBase = _parseLinearExpr(p1Raw, 'Base Angle Expression');
      final eVert = _parseLinearExpr(p2Raw, 'Vertical Angle Expression');
      if (eBase.varName != null && eVert.varName != null && eBase.varName != eVert.varName) {
        throw FormatException('Use one variable letter only (found ${eBase.varName} and ${eVert.varName}).');
      }
      varLbl = eBase.varName ?? eVert.varName ?? 'x';
      final double totC = 2.0 * eBase.coeff + eVert.coeff;
      final double totK = 2.0 * eBase.constant + eVert.constant;
      if (totC.abs() < 1e-9) {
        throw const FormatException('Include a variable letter in at least one expression!');
      }
      final double rhs = 180.0 - totK;
      solX = rhs / totC;
      baseAng = eBase.evaluate(solX);
      vertAng = eVert.evaluate(solX);
      if (baseAng <= 0 || vertAng <= 0) {
        throw FormatException('Solving gives $varLbl = ${fmt(solX)}°, resulting in a non-positive triangle angle.');
      }

      steps.add(IsoEqStep(
        stepNumber: 1,
        ruleUsed: 'Isosceles Sum: 2(Base) + Vertical = 180°',
        title: 'Step 1: Add BOTH Equal Base Angles + Vertical Angle = \$180^\\circ\$!',
        description: '• Multiply the base expression by **2** (two equal base angles!) and add the vertical expression:',
        mathLinesLaTeX: ['2(${eBase.toLaTeX(varLbl)}) + (${eVert.toLaTeX(varLbl)}) = 180^\\circ'],
        isRuleRecall: true,
      ));
      steps.add(IsoEqStep(
        stepNumber: 2,
        ruleUsed: 'Expand, Collect Like Terms & Solve for $varLbl',
        title: 'Step 2: Expand Brackets, Group \$$varLbl\$-Terms & Solve!',
        description:
        '• **\$${fmt(totC)}$varLbl ${totK >= 0 ? "+ ${fmt(totK)}^\\circ" : "- ${fmt(totK.abs())}^\\circ"} = 180^\\circ \\implies ${fmt(totC)}$varLbl = ${fmt(rhs)}^\\circ \\implies $varLbl = \\mathbf{${fmt(solX)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '${fmt(totC)}$varLbl = ${fmt(rhs)}^\\circ \\implies $varLbl = \\mathbf{${fmt(solX)}^\\circ}',
          '\\text{Base} = \\mathbf{${fmt(baseAng)}^\\circ} \\text{ each}, \\qquad \\text{Vertical} = \\mathbf{${fmt(vertAng)}^\\circ}',
        ],
      ));
      headerTex = '\\textbf{Algebraic Isosceles: } 2(${eBase.toLaTeX(varLbl)}) + (${eVert.toLaTeX(varLbl)}) = 180^\\circ';
    }

    final double drawB = baseAng.clamp(22.0, 78.0);
    const double baseLen = 4.4;
    final double h = (baseLen / 2.0) * math.tan(_degToRad(drawB));
    final double ax = baseLen / 2.0, ay = h;

    return IsoEqResult(
      isoMode: 3,
      variant: variant,
      ruleRecallTitle: 'Isosceles Algebra Golden Formula: 2(Base Angle) + Vertical Angle = 180°',
      ruleRecallBody: 'Always double the base-angle expression because an isosceles triangle has **TWO** equal base angles!',
      finalAnswersLaTeX: {
        'Solved $varLbl': '\\mathbf{$varLbl = ${fmt(solX)}^\\circ}',
        'Each Base Angle': '\\mathbf{${fmt(baseAng)}^\\circ}',
        'Vertical Angle': '\\mathbf{${fmt(vertAng)}^\\circ}',
        '180° Check': '${fmt(vertAng)}^\\circ + ${fmt(baseAng)}^\\circ + ${fmt(baseAng)}^\\circ = 180^\\circ \\; \\checkmark',
      },
      workingsLaTeX: _buildProtocol(headerTex, steps, [
        '\\therefore \\; \\text{Angles are } \\mathbf{${fmt(vertAng)}^\\circ, \\; ${fmt(baseAng)}^\\circ, \\; ${fmt(baseAng)}^\\circ}',
      ]),
      steps: steps,
      canvasData: IsoEqCanvasData(
        totalSteps: steps.length,
        fills: [IsoEqFilledRegion(vertices: [(x: 0, y: 0), (x: baseLen, y: 0), (x: ax, y: ay)], stepIndex: 1, role: IsoEqLayerRole.baseShape)],
        points: [
          const IsoEqGeomPoint(x: 0, y: 0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
          const IsoEqGeomPoint(x: baseLen, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
          IsoEqGeomPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
        ],
        lines: [
          const IsoEqGeomLine(x1: 0, y1: 0, x2: baseLen, y2: 0, stepIndex: 1, role: IsoEqLayerRole.baseShape),
          IsoEqGeomLine(x1: 0, y1: 0, x2: ax, y2: ay, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1),
          IsoEqGeomLine(x1: baseLen, y1: 0, x2: ax, y2: ay, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1),
        ],
        arcs: [
          IsoEqGeomArc(cx: 0, cy: 0, radius: 0.78, startAngleRad: 0, sweepAngleRad: _degToRad(drawB), stepIndex: 2, role: IsoEqLayerRole.targetResult, label: '${fmt(baseAng)}°'),
          IsoEqGeomArc(cx: baseLen, cy: 0, radius: 0.78, startAngleRad: math.pi - _degToRad(drawB), sweepAngleRad: _degToRad(drawB), stepIndex: 2, role: IsoEqLayerRole.targetResult, label: '${fmt(baseAng)}°'),
          IsoEqGeomArc(cx: ax, cy: ay, radius: 0.78, startAngleRad: math.atan2(-ay, -ax), sweepAngleRad: math.atan2(-ay, baseLen - ax) - math.atan2(-ay, -ax), stepIndex: 2, role: IsoEqLayerRole.highlightShape, label: '${fmt(vertAng)}°'),
        ],
        headerLaTeX: headerTex,
        subHeaderLaTeX: '${fmt(vertAng)}^\\circ + ${fmt(baseAng)}^\\circ + ${fmt(baseAng)}^\\circ = 180^\\circ',
        card1Title: 'Solved $varLbl',
        card1LaTeX: '\\mathbf{${fmt(solX)}^\\circ}',
        card2Title: 'Each Base',
        card2LaTeX: '\\mathbf{${fmt(baseAng)}^\\circ}',
        card3Title: 'Vertical ∠',
        card3LaTeX: '\\mathbf{${fmt(vertAng)}^\\circ}',
        bottomSummaryLaTeX: '\\text{Angles: } \\mathbf{${fmt(vertAng)}^\\circ, \\; ${fmt(baseAng)}^\\circ, \\; ${fmt(baseAng)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: CHAINED ISOSCELES & EQUILATERAL WAEC PUZZLES (Ex. 13.5 #3, #6, #7, #8, #10)
  // ===========================================================================
  static IsoEqResult _solveChainedWaecPuzzles({
    required int variant,
    required String p1Raw,
    required String p2Raw,
  }) {
    final List<IsoEqStep> steps = [];

    if (variant == 0) {
      // WAEC Ex. 13.5 #3 (Fig. 13.40): |XY| = |YZ|, |XZ| = |ZH|, ∠XYZ = θ (52°) -> Find ∠ZHX (32°)!
      final double angY = _parsePos(p1Raw, 'Angle ∠XYZ (°)');
      if (angY >= 180.0 - 1e-6) {
        throw const FormatException('Angle ∠XYZ must be strictly between 0° and 180°.');
      }
      final double base1 = (180.0 - angY) / 2.0; // ∠YXZ = ∠YZX
      final double adjObtuse = 180.0 - base1; // ∠XZH
      final double zhx = base1 / 2.0; // ∠ZHX = ∠ZXH

      steps.add(IsoEqStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 6 in First Isosceles △XYZ',
        title: 'Step 1: Solve Upper Isosceles \$\\triangle XYZ\$ (\$|XY| = |YZ|\$) to Find \$\\hat{YZX}\$!',
        description:
        '• Since **\$|XY| = |YZ|\$** (single ticks **`|`**), vertex **\$Y\$** is the vertical angle (**\$${fmt(angY)}^\\circ\$**) and base angles **\$\\hat{YXZ} = \\hat{YZX}\$**!\n'
            '• **\$\\hat{YZX} = \\frac{180^\\circ - ${fmt(angY)}^\\circ}{2} = \\frac{${fmt(180 - angY)}^\\circ}{2} = \\mathbf{${fmt(base1)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\hat{YXZ} = \\hat{YZX} = \\frac{180^\\circ - ${fmt(angY)}^\\circ}{2} = \\mathbf{${fmt(base1)}^\\circ}'],
        isRuleRecall: true,
      ));
      steps.add(IsoEqStep(
        stepNumber: 2,
        ruleUsed: 'Straight Line YZH (180°)',
        title: 'Step 2: Bridge Across Straight Line \$YZH\$ to Unlock \$\\hat{XZH} = ${fmt(adjObtuse)}^\\circ\$!',
        description:
        '• Points **\$Y, Z, H\$** lie on a straight line, so **\$\\hat{XZH} = 180^\\circ - ${fmt(base1)}^\\circ = \\mathbf{${fmt(adjObtuse)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\hat{XZH} = 180^\\circ - ${fmt(base1)}^\\circ = \\mathbf{${fmt(adjObtuse)}^\\circ}'],
      ));
      steps.add(IsoEqStep(
        stepNumber: 3,
        ruleUsed: 'Theorem 6 in Second Isosceles △XZH (+ Theorem 2 Shortcut!)',
        title: 'Step 3: Solve Lower Isosceles \$\\triangle XZH\$ (\$|XZ| = |ZH|\$) → \$\\hat{ZHX} = ${fmt(zhx)}^\\circ\$!',
        description:
        '• Since **\$|XZ| = |ZH|\$** (double ticks **`||`**), **\$\\hat{ZXH} = \\hat{ZHX}\$**!\n'
            '• **\$\\hat{ZHX} = \\frac{180^\\circ - ${fmt(adjObtuse)}^\\circ}{2} = \\frac{${fmt(base1)}^\\circ}{2} = \\mathbf{${fmt(zhx)}^\\circ}\$**!\n'
            '• **Theorem 2 Fast Check:** Exterior angle **\$\\hat{YZX} = \\hat{ZXH} + \\hat{ZHX} = 2\\hat{ZHX} \\implies \\hat{ZHX} = \\frac{${fmt(base1)}^\\circ}{2} = \\mathbf{${fmt(zhx)}^\\circ}\$** ✓!',
        mathLinesLaTeX: ['\\therefore \\; \\hat{ZHX} = \\frac{${fmt(base1)}^\\circ}{2} = \\mathbf{${fmt(zhx)}^\\circ}'],
      ));

      // Draw vertical collinear Y-Z-H on right, X on left (matching Fig. 13.40!)
      const double yz = 2.6;
      final double yRad = _degToRad(angY.clamp(25.0, 130.0));
      const double zx = 0.0, zy = 0.0;
      const double yx = 0.0, yy = yz;
      final double xx = -yz * math.sin(yRad);
      final double xy = yz - yz * math.cos(yRad);
      final double xzLen = math.sqrt(xx * xx + xy * xy);
      const double hx = 0.0;
      final double hy = -xzLen;

      final String hTex = '\\textbf{WAEC Chained Isosceles: } \\hat{XYZ}=${fmt(angY)}^\\circ \\implies \\hat{ZHX}=${fmt(zhx)}^\\circ';
      return IsoEqResult(
        isoMode: 4,
        variant: 0,
        ruleRecallTitle: 'Chained Isosceles Propagation (Triangle 1 → Straight Line → Triangle 2)',
        ruleRecallBody: 'Solve the first isosceles triangle to get **\$\\hat{YZX}\$**, then notice **\$\\hat{YZX}\$** is the exterior angle of the second isosceles triangle (**\$2\\hat{ZHX} = \\hat{YZX}\$**)!',
        finalAnswersLaTeX: {
          '∠YZX (= ∠YXZ)': '${fmt(base1)}^\\circ',
          'Interior ∠XZH': '${fmt(adjObtuse)}^\\circ',
          'Required ∠ZHX': '\\mathbf{${fmt(zhx)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{\\hat{ZHX} = ${fmt(zhx)}^\\circ}']),
        steps: steps,
        canvasData: IsoEqCanvasData(
          totalSteps: steps.length,
          points: [
            const IsoEqGeomPoint(x: yx, y: yy, label: 'Y', stepIndex: 1, labelDx: 14, labelDy: -8),
            const IsoEqGeomPoint(x: zx, y: zy, label: 'Z', stepIndex: 1, labelDx: 14, labelDy: 4, isHighlight: true),
            IsoEqGeomPoint(x: hx, y: hy, label: 'H', stepIndex: 1, labelDx: 14, labelDy: 12),
            IsoEqGeomPoint(x: xx, y: xy, label: 'X', stepIndex: 1, labelDx: -14, labelDy: 0),
          ],
          lines: [
            IsoEqGeomLine(x1: yx, y1: yy, x2: xx, y2: xy, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1, activeOnSteps: const [1]),
            const IsoEqGeomLine(x1: yx, y1: yy, x2: zx, y2: zy, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1, activeOnSteps: [1, 2]),
            IsoEqGeomLine(x1: xx, y1: xy, x2: zx, y2: zy, stepIndex: 1, role: IsoEqLayerRole.auxiliaryLine, equalTickMarks: 2, activeOnSteps: const [1, 3]),
            IsoEqGeomLine(x1: zx, y1: zy, x2: hx, y2: hy, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 2, activeOnSteps: const [2, 3]),
            IsoEqGeomLine(x1: xx, y1: xy, x2: hx, y2: hy, stepIndex: 1, role: IsoEqLayerRole.targetResult, activeOnSteps: const [3]),
          ],
          arcs: [
            IsoEqGeomArc(cx: zx, cy: zy, radius: 0.65, startAngleRad: math.pi / 2, sweepAngleRad: math.atan2(xy, xx) - math.pi / 2, stepIndex: 1, role: IsoEqLayerRole.highlightShape, label: '${fmt(base1)}°', activeOnSteps: const [1, 2]),
            IsoEqGeomArc(cx: hx, cy: hy, radius: 0.78, startAngleRad: math.pi / 2, sweepAngleRad: math.atan2(xy - hy, xx - hx) - math.pi / 2, stepIndex: 3, role: IsoEqLayerRole.targetResult, label: '∠ZHX=${fmt(zhx)}°', activeOnSteps: const [3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\hat{YZX} = ${fmt(base1)}^\\circ \\implies \\hat{ZHX} = \\frac{${fmt(base1)}^\\circ}{2} = ${fmt(zhx)}^\\circ',
          card1Title: '∠YZX',
          card1LaTeX: '${fmt(base1)}^\\circ',
          card2Title: '∠XZH',
          card2LaTeX: '${fmt(adjObtuse)}^\\circ',
          card3Title: 'Solved ∠ZHX',
          card3LaTeX: '\\mathbf{${fmt(zhx)}^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\hat{ZHX} = ${fmt(zhx)}^\\circ}',
        ),
      );
    } else if (variant == 1) {
      // WAEC Ex. 13.5 #10 (Fig. 13.44): Symbolic Proof — |AB|=|AC|=|CD|, ∠ABC=2x°, ∠BAC=x°, ∠ADC=y° -> Prove x = y!
      const proof = IsoEqFormalProof(
        theoremTitle: 'WAEC Symbolic Proof: Prove x = y',
        statementWords:
        'In △ABC, |AB| = |AC| and base BC is extended to D such that |AC| = |CD|. If ∠ABC = 2x°, ∠BAC = x°, and ∠ADC = y°, prove that x = y.',
        givenLaTeX: '|AB| = |AC| = |CD|, \\; \\hat{ABC} = 2x^\\circ, \\; \\hat{BAC} = x^\\circ, \\; \\hat{ADC} = y^\\circ',
        toProveLaTeX: 'x = y',
        constructionText: 'No extra construction needed — link △ABC and △ACD through exterior angle ∠ACB!',
        proofRows: [
          IsoEqProofRow(statementLaTeX: '\\hat{ACB} = \\hat{ABC} = 2x^\\circ', reasonText: 'Theorem 6 in isosceles △ABC (|AB| = |AC|)', stepIndex: 1),
          IsoEqProofRow(statementLaTeX: '\\hat{CAD} = \\hat{ADC} = y^\\circ', reasonText: 'Theorem 6 in isosceles △ACD (|AC| = |CD|)', stepIndex: 2),
          IsoEqProofRow(statementLaTeX: '\\hat{ACB} = \\hat{CAD} + \\hat{ADC}', reasonText: 'Theorem 2 (Exterior angle of △ACD = sum of opposite interior angles)', stepIndex: 3),
          IsoEqProofRow(statementLaTeX: '2x^\\circ = y^\\circ + y^\\circ = 2y^\\circ', reasonText: 'Substitute ∠ACB = 2x° and ∠CAD = ∠ADC = y°', stepIndex: 3),
          IsoEqProofRow(statementLaTeX: '\\therefore \\; x = y', reasonText: 'Divide both sides cleanly by 2! Q.E.D.', stepIndex: 4),
          IsoEqProofRow(statementLaTeX: '\\text{Bonus: } 2x + 2x + x = 180^\\circ \\implies x = y = 36^\\circ', reasonText: 'Theorem 1 in △ABC unlocks exact values too!', stepIndex: 4),
        ],
      );

      steps.addAll(const [
        IsoEqStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 6 in △ABC (|AB| = |AC|)',
          title: 'Step 1: Match Base Angles of Left Isosceles \$\\triangle ABC\$ → \$\\hat{ACB} = 2x^\\circ\$!',
          description: '• Because **\$|AB| = |AC|\$**, base angles opposite them are equal: **\$\\hat{ACB} = \\hat{ABC} = 2x^\\circ\$**!',
          mathLinesLaTeX: ['\\hat{ACB} = \\hat{ABC} = \\mathbf{2x^\\circ}'],
          isRuleRecall: true,
        ),
        IsoEqStep(
          stepNumber: 2,
          ruleUsed: 'Theorem 6 in △ACD (|AC| = |CD|)',
          title: 'Step 2: Match Base Angles of Right Isosceles \$\\triangle ACD\$ → \$\\hat{CAD} = y^\\circ\$!',
          description: '• Because **\$|AC| = |CD|\$**, base angles opposite them are equal: **\$\\hat{CAD} = \\hat{ADC} = y^\\circ\$**!',
          mathLinesLaTeX: ['\\hat{CAD} = \\hat{ADC} = \\mathbf{y^\\circ}'],
        ),
        IsoEqStep(
          stepNumber: 3,
          ruleUsed: 'Theorem 2 (Exterior Angle of △ACD)',
          title: 'Step 3: Connect Both Triangles Using Exterior Angle \$\\hat{ACB}\$ → \$2x = 2y\$!',
          description:
          '• Notice **\$\\hat{ACB}\$** sits directly outside **\$\\triangle ACD\$** on straight line **\$BCD\$**!\n'
              '• By **Theorem 2**: **\$\\hat{ACB} = \\hat{CAD} + \\hat{ADC} \\implies 2x^\\circ = y^\\circ + y^\\circ = 2y^\\circ\$**!',
          mathLinesLaTeX: ['2x^\\circ = y^\\circ + y^\\circ = 2y^\\circ'],
        ),
        IsoEqStep(
          stepNumber: 4,
          ruleUsed: 'Divide by 2 (Q.E.D.) + Bonus Exact Value!',
          title: 'Step 4: Divide Both Sides by 2 → \$x = y\$ (Proved! And \$x = y = 36^\\circ\$)!',
          description:
          '• Divide **\$2x = 2y\$** by **2**: **\$\\mathbf{x = y}\$** ✓ (**Q.E.D.**)!\n'
              '• **Bonus Exact Value:** In **\$\\triangle ABC\$**, **\$2x + 2x + x = 180^\\circ \\implies 5x = 180^\\circ \\implies x = y = \\mathbf{36^\\circ}\$**!',
          mathLinesLaTeX: [
            '\\therefore \\; \\mathbf{x = y} \\quad (\\text{Q.E.D.})',
            '\\text{Bonus: } 5x = 180^\\circ \\implies x = y = \\mathbf{36^\\circ}',
          ],
        ),
      ]);

      // Exact golden triangle geometry (36°-72°-72° + 108°-36°-36°)!
      const double eqSide = 3.0;
      final double baseBC = 2 * eqSide * math.cos(_degToRad(72));
      final double ax = baseBC / 2.0;
      final double ay = eqSide * math.sin(_degToRad(72));
      final double dx = baseBC + eqSide;

      const String hTex = '\\textbf{WAEC Symbolic Proof: } |AB|=|AC|=|CD| \\implies \\text{Prove } x = y';
      return IsoEqResult(
        isoMode: 4,
        variant: 1,
        ruleRecallTitle: 'WAEC Master Bridge: Exterior Angle Connects Two Adjacent Isosceles Triangles!',
        ruleRecallBody: 'Using **\$\\hat{ACB} = 2x\$** as the exterior angle of **\$\\triangle ACD\$** immediately gives **\$2x = y + y = 2y \\implies x = y\$**!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Proved Result': '\\mathbf{x = y} \\; (\\text{Q.E.D.})',
          'Exact Value': 'x = y = \\mathbf{36^\\circ}',
          'Angles of △ABC': '36^\\circ, \\; 72^\\circ, \\; 72^\\circ',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{x = y} \\; (= 36^\\circ)']),
        steps: steps,
        canvasData: IsoEqCanvasData(
          totalSteps: steps.length,
          points: [
            const IsoEqGeomPoint(x: 0, y: 0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
            IsoEqGeomPoint(x: baseBC, y: 0, label: 'C', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            IsoEqGeomPoint(x: dx, y: 0, label: 'D', stepIndex: 1, labelDx: 14, labelDy: 14),
            IsoEqGeomPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
          ],
          lines: [
            IsoEqGeomLine(x1: 0, y1: 0, x2: ax, y2: ay, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 2, activeOnSteps: const [1]),
            IsoEqGeomLine(x1: baseBC, y1: 0, x2: ax, y2: ay, stepIndex: 1, role: IsoEqLayerRole.auxiliaryLine, equalTickMarks: 2, activeOnSteps: const [1, 2]),
            IsoEqGeomLine(x1: 0, y1: 0, x2: baseBC, y2: 0, stepIndex: 1, role: IsoEqLayerRole.baseShape),
            IsoEqGeomLine(x1: baseBC, y1: 0, x2: dx, y2: 0, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 2, activeOnSteps: const [2, 3]),
            IsoEqGeomLine(x1: ax, y1: ay, x2: dx, y2: 0, stepIndex: 1, role: IsoEqLayerRole.targetResult, activeOnSteps: const [2, 3]),
          ],
          arcs: [
            IsoEqGeomArc(cx: 0, cy: 0, radius: 0.62, startAngleRad: 0, sweepAngleRad: _degToRad(72), stepIndex: 1, role: IsoEqLayerRole.highlightShape, label: '2x', activeOnSteps: const [1]),
            IsoEqGeomArc(cx: baseBC, cy: 0, radius: 0.62, startAngleRad: _degToRad(108), sweepAngleRad: _degToRad(72), stepIndex: 1, role: IsoEqLayerRole.targetResult, label: '2x', activeOnSteps: const [1, 3]),
            IsoEqGeomArc(cx: dx, cy: 0, radius: 0.78, startAngleRad: _degToRad(144), sweepAngleRad: _degToRad(36), stepIndex: 2, role: IsoEqLayerRole.highlightShape, label: 'y', activeOnSteps: const [2, 3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '2x^\\circ = y^\\circ + y^\\circ \\implies \\mathbf{x = y} \\; (= 36^\\circ)',
          card1Title: 'In △ABC',
          card1LaTeX: '\\hat{ACB} = 2x^\\circ',
          card2Title: 'In △ACD',
          card2LaTeX: '\\hat{ACB} = 2y^\\circ',
          card3Title: 'Proved',
          card3LaTeX: '\\mathbf{x = y}',
          bottomSummaryLaTeX: '2x = 2y \\implies \\mathbf{x = y} \\; (\\text{Q.E.D.})',
        ),
      );
    } else if (variant == 2) {
      // Ex. 13.5 #7 (Fig. 13.42): Nested Isosceles |PR| = |PQ|, |QS| = |QR|, ∠RPQ = 40° -> Calculate ∠PQS (30°)!
      final double angP = _parsePos(p1Raw, 'Apex Angle ∠RPQ (°)');
      if (angP >= 60.0 - 1e-6) {
        throw const FormatException(
          'For nested point S to lie strictly on side PR with |QS| = |QR|, apex angle ∠RPQ MUST be strictly less than 60° (e.g. 40° or 36°)!',
        );
      }
      final double baseR = (180.0 - angP) / 2.0; // ∠R = ∠PQR
      final double angRQS = 180.0 - 2.0 * baseR; // equals angP!
      final double angPQS = baseR - angRQS;

      steps.add(IsoEqStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 6 in Outer Isosceles △PRQ (|PR| = |PQ|)',
        title: 'Step 1: Find Both Equal Base Angles of Outer \$\\triangle PRQ\$ (\$\\hat{R} = \\hat{PQR} = ${fmt(baseR)}^\\circ\$)!',
        description:
        '• Since **\$|PR| = |PQ|\$** and apex **\$\\hat{RPQ} = ${fmt(angP)}^\\circ\$**:\n'
            '• **\$\\hat{R} = \\hat{PQR} = \\frac{180^\\circ - ${fmt(angP)}^\\circ}{2} = \\mathbf{${fmt(baseR)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\hat{R} = \\hat{PQR} = \\frac{180^\\circ - ${fmt(angP)}^\\circ}{2} = \\mathbf{${fmt(baseR)}^\\circ}'],
        isRuleRecall: true,
      ));
      steps.add(IsoEqStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 6 in Inner Isosceles △QSR (|QS| = |QR|)',
        title: 'Step 2: Solve Inner Isosceles \$\\triangle QSR\$ → \$\\hat{QSR} = ${fmt(baseR)}^\\circ\$, \$\\hat{RQS} = ${fmt(angRQS)}^\\circ\$!',
        description:
        '• Inside lower **\$\\triangle QSR\$**, **\$|QS| = |QR|\$** (double ticks **`||`**), so **\$\\hat{QSR} = \\hat{R} = ${fmt(baseR)}^\\circ\$**!\n'
            '• By Theorem 1: **\$\\hat{RQS} = 180^\\circ - (${fmt(baseR)}^\\circ + ${fmt(baseR)}^\\circ) = \\mathbf{${fmt(angRQS)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '\\hat{QSR} = \\hat{R} = ${fmt(baseR)}^\\circ',
          '\\hat{RQS} = 180^\\circ - 2(${fmt(baseR)}^\\circ) = \\mathbf{${fmt(angRQS)}^\\circ}',
        ],
      ));
      steps.add(IsoEqStep(
        stepNumber: 3,
        ruleUsed: 'Subtract Adjacent Angles at Vertex Q',
        title: 'Step 3: Subtract \$\\hat{RQS}\$ From Full Corner \$\\hat{PQR}\$ to Unlock \$\\hat{PQS} = ${fmt(angPQS)}^\\circ\$!',
        description:
        '• Notice **\$\\hat{PQR} = \\hat{PQS} + \\hat{RQS}\$**!\n'
            '• Subtract: **\$\\hat{PQS} = ${fmt(baseR)}^\\circ - ${fmt(angRQS)}^\\circ = \\mathbf{${fmt(angPQS)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\therefore \\; \\hat{PQS} = ${fmt(baseR)}^\\circ - ${fmt(angRQS)}^\\circ = \\mathbf{${fmt(angPQS)}^\\circ}'],
      ));

      // Exact geometry: R=(0,0), Q=(base,0), P at apex, S on PR at distance base from Q!
      const double qr = 2.8;
      final double pr = qr / (2.0 * math.cos(_degToRad(baseR)));
      final double px = qr / 2.0;
      final double py = pr * math.sin(_degToRad(baseR));
      // Distance |RS| = 2 * qr * cos(baseR) along PR
      final double rs = 2.0 * qr * math.cos(_degToRad(baseR));
      final double sx = rs * math.cos(_degToRad(baseR));
      final double sy = rs * math.sin(_degToRad(baseR));

      final String hTex = '\\textbf{Nested Isosceles: } \\hat{RPQ}=${fmt(angP)}^\\circ \\implies \\hat{PQS}=${fmt(angPQS)}^\\circ';
      return IsoEqResult(
        isoMode: 4,
        variant: 2,
        ruleRecallTitle: 'Nested Isosceles Pattern (Outer Base ∠ Feeds Inner Isosceles Δ!)',
        ruleRecallBody: 'The shared corner **\$\\hat{R}\$** links outer **\$\\triangle PRQ\$** directly to inner **\$\\triangle QSR\$**!',
        finalAnswersLaTeX: {
          'Outer Base ∠PQR': '${fmt(baseR)}^\\circ',
          'Inner Apex ∠RQS': '${fmt(angRQS)}^\\circ',
          'Required ∠PQS': '\\mathbf{${fmt(angPQS)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{\\hat{PQS} = ${fmt(angPQS)}^\\circ}']),
        steps: steps,
        canvasData: IsoEqCanvasData(
          totalSteps: steps.length,
          points: [
            const IsoEqGeomPoint(x: 0, y: 0, label: 'R', stepIndex: 1, labelDx: -14, labelDy: 14),
            const IsoEqGeomPoint(x: qr, y: 0, label: 'Q', stepIndex: 1, labelDx: 14, labelDy: 14, isHighlight: true),
            IsoEqGeomPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: 0, labelDy: -16),
            IsoEqGeomPoint(x: sx, y: sy, label: 'S', stepIndex: 2, labelDx: -14, labelDy: -6),
          ],
          lines: [
            const IsoEqGeomLine(x1: 0, y1: 0, x2: qr, y2: 0, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 2, activeOnSteps: [2]),
            IsoEqGeomLine(x1: 0, y1: 0, x2: px, y2: py, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1, activeOnSteps: const [1]),
            IsoEqGeomLine(x1: qr, y1: 0, x2: px, y2: py, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1, activeOnSteps: const [1, 3]),
            IsoEqGeomLine(x1: qr, y1: 0, x2: sx, y2: sy, stepIndex: 2, role: IsoEqLayerRole.auxiliaryLine, equalTickMarks: 2, activeOnSteps: const [2, 3]),
          ],
          arcs: [
            IsoEqGeomArc(cx: px, cy: py, radius: 0.72, startAngleRad: math.atan2(-py, -px), sweepAngleRad: math.atan2(-py, qr - px) - math.atan2(-py, -px), stepIndex: 1, role: IsoEqLayerRole.highlightShape, label: '${fmt(angP)}°'),
            IsoEqGeomArc(cx: qr, cy: 0, radius: 0.92, startAngleRad: math.atan2(py, px - qr), sweepAngleRad: math.atan2(sy, sx - qr) - math.atan2(py, px - qr), stepIndex: 3, role: IsoEqLayerRole.targetResult, label: '∠PQS=${fmt(angPQS)}°', activeOnSteps: const [3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\hat{PQR}=${fmt(baseR)}^\\circ, \\; \\hat{RQS}=${fmt(angRQS)}^\\circ \\implies \\hat{PQS}=${fmt(angPQS)}^\\circ',
          card1Title: 'Full ∠PQR',
          card1LaTeX: '${fmt(baseR)}^\\circ',
          card2Title: 'Inner ∠RQS',
          card2LaTeX: '${fmt(angRQS)}^\\circ',
          card3Title: 'Solved ∠PQS',
          card3LaTeX: '\\mathbf{${fmt(angPQS)}^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\hat{PQS} = ${fmt(angPQS)}^\\circ}',
        ),
      );
    } else if (variant == 3) {
      // Ex. 13.5 #8 (Fig. 13.43): |AD| = |DB| = |BC|, ∠ADB = α (62°), ∠BDC = β (62°) -> Find ∠ABC (115°)!
      final double alpha = _parsePos(p1Raw, 'Angle ∠ADB (°)');
      final double beta = _parsePos(p2Raw, 'Angle ∠BDC (°)');
      if (alpha >= 180.0 - 1e-6 || beta >= 90.0 - 1e-6) {
        throw const FormatException(
          'Ensure ∠ADB < 180° and base angle ∠BDC < 90° (since △DBC has |DB| = |BC|, making ∠BDC a base angle)!',
        );
      }
      final double abd = (180.0 - alpha) / 2.0;
      final double dbc = 180.0 - 2.0 * beta;
      final double abc = abd + dbc;

      steps.add(IsoEqStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 6 in Left Isosceles △ADB (|AD| = |DB|)',
        title: 'Step 1: Find \$\\hat{ABD}\$ Inside Left Isosceles \$\\triangle ADB\$ (\$\\hat{ADB} = ${fmt(alpha)}^\\circ\$)!',
        description:
        '• Since **\$|AD| = |DB|\$**, vertex **\$D\$** is the vertical angle (**\$${fmt(alpha)}^\\circ\$**), so **\$\\hat{DAB} = \\hat{ABD}\$**!\n'
            '• **\$\\hat{ABD} = \\frac{180^\\circ - ${fmt(alpha)}^\\circ}{2} = \\mathbf{${fmt(abd)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\hat{ABD} = \\frac{180^\\circ - ${fmt(alpha)}^\\circ}{2} = \\mathbf{${fmt(abd)}^\\circ}'],
        isRuleRecall: true,
      ));
      steps.add(IsoEqStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 6 in Right Isosceles △DBC (|DB| = |BC|)',
        title: 'Step 2: Find \$\\hat{DBC}\$ Inside Right Isosceles \$\\triangle DBC\$ (\$\\hat{BDC} = ${fmt(beta)}^\\circ\$)!',
        description:
        '• Carefully spot which two sides are equal in **\$\\triangle DBC\$**: **\$|DB| = |BC|\$**! So **\$B\$** is the vertex and **\$\\hat{BCD} = \\hat{BDC} = ${fmt(beta)}^\\circ\$**!\n'
            '• **\$\\hat{DBC} = 180^\\circ - 2(${fmt(beta)}^\\circ) = 180^\\circ - ${fmt(2 * beta)}^\\circ = \\mathbf{${fmt(dbc)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '\\hat{BCD} = \\hat{BDC} = ${fmt(beta)}^\\circ',
          '\\hat{DBC} = 180^\\circ - ${fmt(2 * beta)}^\\circ = \\mathbf{${fmt(dbc)}^\\circ}',
        ],
      ));
      steps.add(IsoEqStep(
        stepNumber: 3,
        ruleUsed: 'Add Adjacent Angles at Vertex B',
        title: 'Step 3: Add \$\\hat{ABD} + \\hat{DBC}\$ to Compute Full Angle \$\\hat{ABC} = ${fmt(abc)}^\\circ\$!',
        description:
        '• Combine both parts meeting at corner **\$B\$**: **\$\\hat{ABC} = ${fmt(abd)}^\\circ + ${fmt(dbc)}^\\circ = \\mathbf{${fmt(abc)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\therefore \\; \\hat{ABC} = ${fmt(abd)}^\\circ + ${fmt(dbc)}^\\circ = \\mathbf{${fmt(abc)}^\\circ}'],
      ));

      // Exact geometry with |AD| = |DB| = |BC| = s!
      const double s = 3.0;
      const double ax = 0.0, ay = 0.0;
      final double dx = s * math.cos(_degToRad(abd));
      final double dy = s * math.sin(_degToRad(abd));
      final double bx = 2.0 * dx;
      const double by = 0.0;
      final double angBD = math.atan2(dy - by, dx - bx);
      final double angBC = angBD - _degToRad(dbc);
      final double cx = bx + s * math.cos(angBC);
      final double cy = by + s * math.sin(angBC);

      final String hTex = '\\textbf{Joined Isosceles Pair: } |AD|=|DB|=|BC| \\implies \\hat{ABC}=${fmt(abc)}^\\circ';
      return IsoEqResult(
        isoMode: 4,
        variant: 3,
        ruleRecallTitle: 'Spot Which Corner Is the Vertex in EACH Triangle!',
        ruleRecallBody: 'In **\$\\triangle ADB\$**, equal sides meet at **\$D\$** (vertical angle). In **\$\\triangle DBC\$**, equal sides meet at **\$B\$** (vertical angle)!',
        finalAnswersLaTeX: {
          '∠ABD (Left Δ)': '${fmt(abd)}^\\circ',
          '∠DBC (Right Δ)': '${fmt(dbc)}^\\circ',
          'Full ∠ABC': '\\mathbf{${fmt(abc)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{\\hat{ABC} = ${fmt(abc)}^\\circ}']),
        steps: steps,
        canvasData: IsoEqCanvasData(
          totalSteps: steps.length,
          points: [
            const IsoEqGeomPoint(x: ax, y: ay, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            IsoEqGeomPoint(x: bx, y: by, label: 'B', stepIndex: 1, labelDx: 10, labelDy: 16, isHighlight: true),
            IsoEqGeomPoint(x: dx, y: dy, label: 'D', stepIndex: 1, labelDx: -6, labelDy: -16),
            IsoEqGeomPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: 14, labelDy: -12),
          ],
          lines: [
            IsoEqGeomLine(x1: ax, y1: ay, x2: dx, y2: dy, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1, activeOnSteps: const [1]),
            IsoEqGeomLine(x1: dx, y1: dy, x2: bx, y2: by, stepIndex: 1, role: IsoEqLayerRole.auxiliaryLine, equalTickMarks: 1, activeOnSteps: const [1, 2]),
            IsoEqGeomLine(x1: ax, y1: ay, x2: bx, y2: by, stepIndex: 1, role: IsoEqLayerRole.baseShape),
            IsoEqGeomLine(x1: bx, y1: by, x2: cx, y2: cy, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1, activeOnSteps: const [2]),
            IsoEqGeomLine(x1: dx, y1: dy, x2: cx, y2: cy, stepIndex: 1, role: IsoEqLayerRole.baseShape),
          ],
          arcs: [
            IsoEqGeomArc(cx: bx, cy: by, radius: 0.85, startAngleRad: angBC, sweepAngleRad: math.pi - angBC, stepIndex: 3, role: IsoEqLayerRole.targetResult, label: '∠ABC=${fmt(abc)}°', labelRadiusOffset: 0.65, activeOnSteps: const [3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\hat{ABD}=${fmt(abd)}^\\circ, \\; \\hat{DBC}=${fmt(dbc)}^\\circ \\implies \\hat{ABC}=${fmt(abc)}^\\circ',
          card1Title: '∠ABD',
          card1LaTeX: '${fmt(abd)}^\\circ',
          card2Title: '∠DBC',
          card2LaTeX: '${fmt(dbc)}^\\circ',
          card3Title: 'Full ∠ABC',
          card3LaTeX: '\\mathbf{${fmt(abc)}^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\hat{ABC} = ${fmt(abc)}^\\circ}',
        ),
      );
    } else {
      // Variant 4: Ex. 13.5 #6 (Fig. 13.41) — Equilateral △XYZ, XM ⊥ YZ, MN ⊥ XZ -> Find ∠NMX (60°)!
      const double s = 4.4;
      final double h = s * math.sqrt(3) / 2.0;
      const double yx = 0.0, yy = 0.0;
      const double zx = s, zy = 0.0;
      const double mx = s / 2.0, my = 0.0;
      final double xx = s / 2.0, xy = h;
      // Foot N of perpendicular from M=(s/2, 0) to side XZ!
      // Vector Z->X = (-s/2, h), unit direction = (-0.5, √3/2).
      // Project M->Z = (s/2, 0) onto ZX: distance ZN = (s/2)*cos(60°) = s/4.
      final double nx = zx - (s / 4.0) * math.cos(_degToRad(60));
      final double ny = (s / 4.0) * math.sin(_degToRad(60));

      steps.addAll(const [
        IsoEqStep(
          stepNumber: 1,
          ruleUsed: 'Equilateral Triangle Angles = 60°',
          title: 'Step 1: Mark All Three Angles of Equilateral \$\\triangle XYZ\$ as \$60^\\circ\$',
          description: '• Because **\$\\triangle XYZ\$** is equilateral, **\$\\hat{X} = \\hat{Y} = \\hat{Z} = 60^\\circ\$**!',
          mathLinesLaTeX: ['\\hat{YXZ} = \\hat{Y} = \\hat{Z} = \\mathbf{60^\\circ}'],
          isRuleRecall: true,
        ),
        IsoEqStep(
          stepNumber: 2,
          ruleUsed: 'Symmetry Axis XM ⊥ YZ Halves Apex ∠X',
          title: 'Step 2: Altitude \$\\overline{XM} \\perp \\overline{YZ}\$ Bisects \$\\hat{YXZ}\$ → \$\\hat{MXZ} = 30^\\circ\$!',
          description:
          '• By Theorem 6\'s axis-of-symmetry property, altitude **\$\\overline{XM} \\perp \\overline{YZ}\$** cuts apex **\$60^\\circ\$** exactly in half: **\$\\hat{NXM} = \\frac{60^\\circ}{2} = \\mathbf{30^\\circ}\$**!',
          mathLinesLaTeX: ['\\hat{NXM} = \\frac{60^\\circ}{2} = \\mathbf{30^\\circ}'],
        ),
        IsoEqStep(
          stepNumber: 3,
          ruleUsed: 'Theorem 1 Inside Right △XNM (MN ⊥ XZ)',
          title: 'Step 3: Solve Right \$\\triangle XNM\$ (\$\\hat{XNM} = 90^\\circ\$) to Unlock \$\\hat{NMX} = 60^\\circ\$!',
          description:
          '• Inside right **\$\\triangle XNM\$**: **\$\\hat{NXM} = 30^\\circ\$** and **\$\\hat{XNM} = 90^\\circ\$**.\n'
              '• By Theorem 1: **\$\\hat{NMX} = 180^\\circ - (90^\\circ + 30^\\circ) = \\mathbf{60^\\circ}\$**!\n'
              '• **Alternative Cross-Check in \$\\triangle MZN\$:** **\$\\hat{Z} = 60^\\circ, \\hat{MNZ} = 90^\\circ \\implies \\hat{ZMN} = 30^\\circ \\implies \\hat{NMX} = 90^\\circ - 30^\\circ = \\mathbf{60^\\circ}\$** ✓!',
          mathLinesLaTeX: [
            '\\hat{NMX} = 180^\\circ - (90^\\circ + 30^\\circ) = \\mathbf{60^\\circ}',
            '\\text{Cross-Check: } \\hat{NMX} = 90^\\circ - \\hat{ZMN} = 90^\\circ - 30^\\circ = \\mathbf{60^\\circ} \\; \\checkmark',
          ],
        ),
      ]);

      const String hTex = '\\textbf{Equilateral + Double Perpendicular: } \\hat{NMX} = 60^\\circ';
      return IsoEqResult(
        isoMode: 4,
        variant: 4,
        ruleRecallTitle: 'Double-Method Verification in Equilateral △XYZ',
        ruleRecallBody: 'You can find **\$\\hat{NMX} = 60^\\circ\$** cleanly through **\$\\triangle XNM\$** (\$180^\\circ - 90^\\circ - 30^\\circ\$) OR through **\$\\triangle MZN\$** (\$90^\\circ - 30^\\circ\$)!',
        finalAnswersLaTeX: const {
          'Half-Apex ∠NXM': '30^\\circ',
          'Lower ∠ZMN': '30^\\circ',
          'Required ∠NMX': '\\mathbf{60^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\mathbf{\\hat{NMX} = 60^\\circ}']),
        steps: steps,
        canvasData: IsoEqCanvasData(
          totalSteps: steps.length,
          fills: [
            IsoEqFilledRegion(vertices: [(x: xx, y: xy), (x: nx, y: ny), (x: mx, y: my)], stepIndex: 3, role: IsoEqLayerRole.targetResult, activeOnSteps: const [3]),
          ],
          points: [
            const IsoEqGeomPoint(x: yx, y: yy, label: 'Y', stepIndex: 1, labelDx: -14, labelDy: 14),
            const IsoEqGeomPoint(x: zx, y: zy, label: 'Z', stepIndex: 1, labelDx: 14, labelDy: 14),
            IsoEqGeomPoint(x: xx, y: xy, label: 'X', stepIndex: 1, labelDx: 0, labelDy: -16),
            const IsoEqGeomPoint(x: mx, y: my, label: 'M', stepIndex: 2, labelDx: 0, labelDy: 16, isHighlight: true),
            IsoEqGeomPoint(x: nx, y: ny, label: 'N', stepIndex: 3, labelDx: 14, labelDy: -8, isHighlight: true),
          ],
          lines: [
            const IsoEqGeomLine(x1: yx, y1: yy, x2: zx, y2: zy, stepIndex: 1, role: IsoEqLayerRole.baseShape),
            IsoEqGeomLine(x1: yx, y1: yy, x2: xx, y2: xy, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1),
            IsoEqGeomLine(x1: zx, y1: zy, x2: xx, y2: xy, stepIndex: 1, role: IsoEqLayerRole.baseShape, equalTickMarks: 1),
            IsoEqGeomLine(x1: xx, y1: xy, x2: mx, y2: my, stepIndex: 2, role: IsoEqLayerRole.auxiliaryLine, activeOnSteps: const [2, 3]),
            IsoEqGeomLine(x1: mx, y1: my, x2: nx, y2: ny, stepIndex: 3, role: IsoEqLayerRole.targetResult, activeOnSteps: const [3]),
          ],
          arcs: [
            IsoEqGeomArc(cx: xx, cy: xy, radius: 0.78, startAngleRad: -math.pi / 2, sweepAngleRad: math.pi / 6, stepIndex: 2, role: IsoEqLayerRole.highlightShape, label: '30°', activeOnSteps: const [2, 3]),
            IsoEqGeomArc(cx: mx, cy: my, radius: 0.78, startAngleRad: math.atan2(ny - my, nx - mx), sweepAngleRad: math.pi / 2 - math.atan2(ny - my, nx - mx), stepIndex: 3, role: IsoEqLayerRole.targetResult, label: '∠NMX=60°', activeOnSteps: const [3]),
          ],
          rightAngles: [
            const IsoEqGeomRightAngle(vx: mx, vy: my, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: 0.36, stepIndex: 2),
            IsoEqGeomRightAngle(vx: nx, vy: ny, angle1Rad: math.atan2(my - ny, mx - nx), angle2Rad: math.atan2(xy - ny, xx - nx), sizeWorld: 0.34, stepIndex: 3, activeOnSteps: const [3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\hat{NXM} = 30^\\circ, \\; \\hat{XNM} = 90^\\circ \\implies \\hat{NMX} = 60^\\circ',
          card1Title: '∠NXM',
          card1LaTeX: '30^\\circ',
          card2Title: '∠XNM',
          card2LaTeX: '90^\\circ',
          card3Title: 'Solved ∠NMX',
          card3LaTeX: '\\mathbf{60^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\hat{NMX} = 60^\\circ}',
        ),
      );
    }
  }
}