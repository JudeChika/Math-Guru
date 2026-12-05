import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'elementary_theorems_models.dart';

/// Parsed linear expression of the form `a * v + b` (e.g. `2x`, `x - 10`, `4x`, `90`).
class _ElemLinearExpr {
  final double coeff;
  final double constant;
  final String? varName;
  final String displayRaw;

  const _ElemLinearExpr({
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
        sb.write('${ElementaryTheoremsLogic.fmt(coeff)}$v');
      }
    }
    if (hasConst) {
      if (hasVar) {
        sb.write(constant > 0
            ? ' + ${ElementaryTheoremsLogic.fmt(constant)}'
            : ' - ${ElementaryTheoremsLogic.fmt(constant.abs())}');
      } else {
        sb.write(ElementaryTheoremsLogic.fmt(constant));
      }
    }
    return sb.toString();
  }
}

class ElementaryTheoremsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC ELEMENTARY THEOREMS PRESETS (Zero page references)
  // ===========================================================================
  static const List<ElemTheoremPreset> examPresets = [
    // Mode 0: Formal Proofs Studio
    ElemTheoremPreset(
      chipLabel: "Proof: Theorem 1 (Triangle Sum = 180°)",
      theoremMode: 0,
      variant: 0,
    ),
    ElemTheoremPreset(
      chipLabel: "Proof: Theorem 2 (Exterior ∠ = Sum of Opp. Int.)",
      theoremMode: 0,
      variant: 1,
    ),
    ElemTheoremPreset(
      chipLabel: "Proof: Theorem 3 (Pythagoras: x² = y² + z²)",
      theoremMode: 0,
      variant: 2,
    ),

    // Mode 1: Triangle Angle Sum & Classification
    ElemTheoremPreset(
      chipLabel: "Triangle Sum: 62° & 51° → Find P",
      theoremMode: 1,
      variant: 0,
      p1: "62",
      p2: "51",
    ),
    ElemTheoremPreset(
      chipLabel: "Algebraic Δ Angles: 2x, 3x, 4x",
      theoremMode: 1,
      variant: 1,
      p1: "2x",
      p2: "3x",
      p3: "4x",
    ),
    ElemTheoremPreset(
      chipLabel: "Algebraic Right Δ: x, x − 10, 90°",
      theoremMode: 1,
      variant: 1,
      p1: "x",
      p2: "x - 10",
      p3: "90",
    ),
    ElemTheoremPreset(
      chipLabel: "Right Δ Acute Diff: One Acute ∠ is 40° Greater",
      theoremMode: 1,
      variant: 2,
      p1: "40",
    ),

    // Mode 2: Exterior Angle & Double-Extended Base
    ElemTheoremPreset(
      chipLabel: "Double-Extended Base: 110° & 163° → Find ∠BPC",
      theoremMode: 2,
      variant: 1,
      p1: "110",
      p2: "163",
    ),
    ElemTheoremPreset(
      chipLabel: "Algebraic Extended Base: Ext 4x, Ext 3x, Apex x",
      theoremMode: 2,
      variant: 1,
      p1: "4x",
      p2: "3x",
      p3: "x",
    ),
    ElemTheoremPreset(
      chipLabel: "Parallel + Triangle Combo: 65° & Ext 132° → d, f, g, e",
      theoremMode: 2,
      variant: 2,
      p1: "65",
      p2: "132",
    ),
    ElemTheoremPreset(
      chipLabel: "3 Exterior Angles: 112° & 98° → Find 3rd Ext ∠",
      theoremMode: 2,
      variant: 3,
      p1: "112",
      p2: "98",
    ),

    // Mode 3: Special Triangle Angle Puzzles
    ElemTheoremPreset(
      chipLabel: "Boomerang / Arrowhead: ∠Y=90°, 33°, 22° → Find m",
      theoremMode: 3,
      variant: 0,
      p1: "90",
      p2: "33",
      p3: "22",
    ),
    ElemTheoremPreset(
      chipLabel: "Split Triangle: 70°, 50°, 28° → Find y & z",
      theoremMode: 3,
      variant: 1,
      p1: "70",
      p2: "50",
      p3: "28",
    ),
    ElemTheoremPreset(
      chipLabel: "Interior Angle Bisectors: ∠P = 76° → Find ∠QSR",
      theoremMode: 3,
      variant: 2,
      p1: "76",
    ),

    // Mode 4: Pythagoras Core & Algebraic Proofs
    ElemTheoremPreset(
      chipLabel: "Pythagoras Ratio Proof: |AB| = 2|AC| → |BC|² = 5|AC|²",
      theoremMode: 4,
      variant: 1,
      p1: "2",
    ),
    ElemTheoremPreset(
      chipLabel: "Pythagoras Proof: |BC|² − |BX|² = |AC|² − |AX|²",
      theoremMode: 4,
      variant: 2,
    ),

    // Mode 5: WAEC Pythagoras Geometry Applications
    ElemTheoremPreset(
      chipLabel: "WAEC Rhombus Diagonals: 8 cm & 6 cm → Side",
      theoremMode: 5,
      variant: 0,
      p1: "8",
      p2: "6",
    ),
    ElemTheoremPreset(
      chipLabel: "WAEC Isosceles Height: Sides 5, 5, Base 6 → |AM|",
      theoremMode: 5,
      variant: 1,
      p1: "5",
      p2: "6",
    ),
    ElemTheoremPreset(
      chipLabel: "Double Right Δ: Height 8, Hyps 10 & 17 → x & y",
      theoremMode: 5,
      variant: 2,
      p1: "8",
      p2: "10",
      p3: "17",
    ),
    ElemTheoremPreset(
      chipLabel: "Right Trapezium: Top 4, Left 6, Right 13 → x & y",
      theoremMode: 5,
      variant: 3,
      p1: "4",
      p2: "6",
      p3: "13",
    ),
    ElemTheoremPreset(
      chipLabel: "WAEC Circle Chord: Radius 5 cm, Dist 3 cm → Chord",
      theoremMode: 5,
      variant: 4,
      p1: "5",
      p2: "3",
    ),
    ElemTheoremPreset(
      chipLabel: "WAEC 2-Chord Circle: |HL|=10 (d=4), |HK|=12 → d₂",
      theoremMode: 5,
      variant: 4,
      p1: "10",
      p2: "4",
      p3: "12",
    ),
    ElemTheoremPreset(
      chipLabel: "WAEC Square Diagonal: d = 8 cm → Area",
      theoremMode: 5,
      variant: 5,
      p1: "8",
    ),
    ElemTheoremPreset(
      chipLabel: "WAEC Double-Right Quad: |PQ|=13, |QR|=10, |PS|=2.5",
      theoremMode: 5,
      variant: 6,
      p1: "13",
      p2: "10",
      p3: "2.5",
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

  /// Formats `sqrt(val)` as an exact integer, simplified surd (e.g. `4\sqrt{2}`),
  /// or `\sqrt{val}` for clean textbook display.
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
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|=|²|³|√|Δ)');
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
          case '³':
            out.write('^{3}');
            break;
          case '√':
            out.write('\\sqrt{}');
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

  static bool _containsLetter(String raw) => RegExp(r'[a-zA-Z]').hasMatch(raw);

  static _ElemLinearExpr _parseLinearExpr(String raw, String slotName) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll(' ', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter an angle or expression for $slotName.');
    }
    final RegExp parenReg = RegExp(r'^([+-]?\d*\.?\d*)\(([^()]+)\)$');
    final Match? pm = parenReg.firstMatch(s);
    if (pm != null) {
      final String kStr = pm.group(1)!;
      final double k = (kStr.isEmpty || kStr == '+')
          ? 1.0
          : (kStr == '-' ? -1.0 : double.tryParse(kStr) ?? 1.0);
      final _ElemLinearExpr inner = _parseLinearExpr(pm.group(2)!, slotName);
      return _ElemLinearExpr(
        coeff: inner.coeff * k,
        constant: inner.constant * k,
        varName: inner.varName,
        displayRaw: raw.trim(),
      );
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
            'Use only ONE variable letter across the equation (found "$varName" and "$letter").',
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
            'Invalid term "$tok" in $slotName. Use simple expressions like 2x, x - 10, or 90.',
          );
        }
        constant += c;
      }
    }

    return _ElemLinearExpr(
      coeff: coeff,
      constant: constant,
      varName: varName,
      displayRaw: raw.trim(),
    );
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<ElemTheoremStep> steps,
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

  static ({String angleClass, String sideClass}) _classifyTriangle(
      double a,
      double b,
      double c,
      ) {
    final List<double> angs = [a, b, c]..sort();
    final String angleClass = (angs[2] - 90.0).abs() < 0.05
        ? 'Right-Angled'
        : (angs[2] > 90.0 ? 'Obtuse-Angled' : 'Acute-Angled');
    final bool ab = (angs[0] - angs[1]).abs() < 0.05;
    final bool bc = (angs[1] - angs[2]).abs() < 0.05;
    final String sideClass = (ab && bc)
        ? 'Equilateral'
        : ((ab || bc) ? 'Isosceles' : 'Scalene');
    return (angleClass: angleClass, sideClass: sideClass);
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static ElemTheoremResult solve({
    required int theoremMode,
    int variant = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
  }) {
    try {
      switch (theoremMode) {
        case 0:
          return _solveFormalProofStudio(variant: variant);
        case 1:
          return _solveTriangleAngleSum(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 2:
          return _solveExteriorAngleModes(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 3:
          return _solveSpecialAnglePuzzles(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 4:
          return _solvePythagorasCore(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 5:
          return _solvePythagorasApplications(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        default:
          return ElemTheoremResult.error(
            theoremMode: theoremMode,
            variant: variant,
            message: 'Unknown Elementary Theorems mode.',
          );
      }
    } catch (e) {
      return ElemTheoremResult.error(
        theoremMode: theoremMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: FORMAL PROOFS STUDIO (THEOREMS 1, 2 & 3 — 4-PART WAEC LAYOUT)
  // ===========================================================================
  static ElemTheoremResult _solveFormalProofStudio({required int variant}) {
    if (variant == 0) {
      // THEOREM 1: The sum of angles of a triangle is 180° (Fig. 13.10)
      const double qx = 0.0, qy = 0.0;
      const double rx = 4.2, ry = 0.0;
      const double px = 1.6, py = 3.2;
      const double tx = 6.6, ty = 0.0;
      // RS parallel to QP: direction (px - qx, py - qy) = (1.6, 3.2)
      const double sx = rx + 1.6, sy = ry + 3.2;

      final double angQP = math.atan2(py - qy, px - qx);
      final double angRP = math.atan2(py - ry, px - rx);
      final double angPQ = math.atan2(qy - py, qx - px);
      final double angPR = math.atan2(ry - py, rx - px);

      final List<ElemGeomPoint> pts = [
        const ElemGeomPoint(x: qx, y: qy, label: 'Q', stepIndex: 1, labelDx: -14, labelDy: 14),
        const ElemGeomPoint(x: rx, y: ry, label: 'R', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
        const ElemGeomPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: 0, labelDy: -16),
        const ElemGeomPoint(x: tx, y: ty, label: 'T', stepIndex: 2, labelDx: 14, labelDy: 14),
        const ElemGeomPoint(x: sx, y: sy, label: 'S', stepIndex: 2, labelDx: 10, labelDy: -14),
      ];

      final List<ElemGeomLine> lines = [
        const ElemGeomLine(x1: qx, y1: qy, x2: rx, y2: ry, stepIndex: 1, role: ElemLayerRole.baseShape),
        const ElemGeomLine(x1: qx, y1: qy, x2: px, y2: py, stepIndex: 1, role: ElemLayerRole.baseShape, parallelChevrons: 1, activeOnSteps: [2, 3, 4]),
        const ElemGeomLine(x1: px, y1: py, x2: rx, y2: ry, stepIndex: 1, role: ElemLayerRole.baseShape, activeOnSteps: [4]),
        // Construction lines at Step 2
        const ElemGeomLine(x1: rx, y1: ry, x2: tx, y2: ty, stepIndex: 2, role: ElemLayerRole.auxiliaryLine, isDashed: true, arrowEnd: true, activeOnSteps: [2, 3, 5]),
        const ElemGeomLine(x1: rx, y1: ry, x2: sx, y2: sy, stepIndex: 2, role: ElemLayerRole.auxiliaryLine, parallelChevrons: 1, arrowEnd: true, activeOnSteps: [2, 3, 4]),
      ];

      final List<ElemGeomArc> arcs = [
        // q1 at Q
        ElemGeomArc(cx: qx, cy: qy, radius: 0.95, startAngleRad: 0, sweepAngleRad: angQP, stepIndex: 1, role: ElemLayerRole.highlightShape, label: 'q₁', activeOnSteps: const [3, 6]),
        // q2 at R (between RT and RS) — Corresponding to q1!
        ElemGeomArc(cx: rx, cy: ry, radius: 0.95, startAngleRad: 0, sweepAngleRad: angQP, stepIndex: 3, role: ElemLayerRole.highlightShape, label: 'q₂', activeOnSteps: const [3, 5, 6]),
        // p1 at P
        ElemGeomArc(cx: px, cy: py, radius: 0.90, startAngleRad: angPQ, sweepAngleRad: angPR - angPQ, stepIndex: 1, role: ElemLayerRole.targetResult, isDoubleArc: true, label: 'p₁', activeOnSteps: const [4, 6]),
        // p2 at R (between RS and RP) — Alternate to p1!
        ElemGeomArc(cx: rx, cy: ry, radius: 1.05, startAngleRad: angQP, sweepAngleRad: angRP - angQP, stepIndex: 4, role: ElemLayerRole.targetResult, isDoubleArc: true, label: 'p₂', activeOnSteps: const [4, 5, 6]),
        // r at R (interior angle PRQ)
        ElemGeomArc(cx: rx, cy: ry, radius: 0.85, startAngleRad: angRP, sweepAngleRad: math.pi - angRP, stepIndex: 1, role: ElemLayerRole.baseShape, label: 'r', activeOnSteps: const [5, 6]),
      ];

      const proof = ElemFormalProof(
        theoremTitle: 'Theorem 1: Sum of Angles of a Triangle',
        statementWords: 'The sum of the interior angles of any triangle is 180° (two right angles).',
        givenLaTeX: '\\triangle PQR',
        toProveLaTeX: '\\hat{P} + \\hat{Q} + \\hat{R} = 180^\\circ',
        constructionText: 'Produce (extend) base QR straight to point T, and draw ray RS parallel to side QP (RS ∥ QP).',
        proofRows: [
          ElemProofRow(statementLaTeX: 'q_1 = q_2', reasonText: 'Corresponding angles (RS ∥ QP, transversal QRT — F-Shape)', stepIndex: 3),
          ElemProofRow(statementLaTeX: 'p_1 = p_2', reasonText: 'Alternate interior angles (RS ∥ QP, transversal PR — Z-Shape)', stepIndex: 4),
          ElemProofRow(statementLaTeX: 'r + p_2 + q_2 = 180^\\circ', reasonText: 'Angles standing together on straight line QRT', stepIndex: 5),
          ElemProofRow(statementLaTeX: 'r + p_1 + q_1 = 180^\\circ', reasonText: 'Substitute p₂ = p₁ and q₂ = q₁ into the line equation', stepIndex: 6),
          ElemProofRow(statementLaTeX: '\\therefore \\; \\hat{P} + \\hat{Q} + \\hat{R} = 180^\\circ', reasonText: 'Q.E.D. (Proved!)', stepIndex: 6),
        ],
      );

      final List<ElemTheoremStep> steps = [
        const ElemTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Given & To Prove',
          title: 'Step 1: State What Is Given (\$\\triangle PQR\$) & What We Must Prove',
          description:
          '• **Given:** Any triangle **\$\\triangle PQR\$** with interior angles labelled **\$p_1\$** (at \$P\$), **\$q_1\$** (at \$Q\$), and **\$r\$** (at \$R\$).\n'
              '• **To Prove:** **\$\\hat{P} + \\hat{Q} + \\hat{R} = 180^\\circ\$** (without using a protractor — pure logical proof!).',
          mathLinesLaTeX: ['\\text{To Prove: } p_1 + q_1 + r = 180^\\circ'],
          isRuleRecall: true,
        ),
        const ElemTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Auxiliary Construction',
          title: 'Step 2: Extend \$\\overline{QR}\$ to \$T\$ & Draw Auxiliary Line \$\\overline{RS} \\parallel \\overline{QP}\$',
          description:
          '• **Why this construction?** We want to bring ALL THREE triangle angles together onto a **single straight line** at vertex **\$R\$**!\n'
              '• Extend **\$\\overline{QR}\$** straight out to **\$T\$**, and draw **\$\\overline{RS} \\parallel \\overline{QP}\$** (notice matching **`>`** arrows!).',
          mathLinesLaTeX: ['\\text{Construction: Produce } \\overline{QR} \\to T, \\quad \\overline{RS} \\parallel \\overline{QP}'],
        ),
        const ElemTheoremStep(
          stepNumber: 3,
          ruleUsed: 'F-Shape (Corresponding Angles)',
          title: 'Step 3: Copy Angle \$q_1\$ to Vertex \$R\$ → \$q_1 = q_2\$ (Corresponding Angles!)',
          description:
          '• Look at the glowing **F-shape** formed by parallel lines **\$\\overline{QP} \\parallel \\overline{RS}\$** along straight transversal **\$QRT\$**.\n'
              '• Because corresponding angles are equal, **\$q_1 = q_2\$**!',
          mathLinesLaTeX: ['q_1 = q_2 \\quad (\\text{Corresponding angles, } \\overline{QP} \\parallel \\overline{RS})'],
        ),
        const ElemTheoremStep(
          stepNumber: 4,
          ruleUsed: 'Z-Shape (Alternate Angles)',
          title: 'Step 4: Copy Angle \$p_1\$ to Vertex \$R\$ → \$p_1 = p_2\$ (Alternate Angles!)',
          description:
          '• Look at the glowing **Z-shape** zig-zagging along **\$Q \\to P \\to R \\to S\$** with transversal **\$\\overline{PR}\$**.\n'
              '• Because alternate interior angles are equal, **\$p_1 = p_2\$**!',
          mathLinesLaTeX: ['p_1 = p_2 \\quad (\\text{Alternate angles, } \\overline{QP} \\parallel \\overline{RS})'],
        ),
        const ElemTheoremStep(
          stepNumber: 5,
          ruleUsed: 'Angles on a Straight Line (180°)',
          title: 'Step 5: Sum All Three Adjacent Angles at \$R\$ Along Straight Line \$QRT\$',
          description:
          '• Angles **\$r\$**, **\$p_2\$**, and **\$q_2\$** sit side-by-side on straight line **\$QRT\$**, so they MUST add up to **\$180^\\circ\$**!',
          mathLinesLaTeX: ['r + p_2 + q_2 = 180^\\circ \\quad (\\text{Angles on straight line } QRT)'],
        ),
        const ElemTheoremStep(
          stepNumber: 6,
          ruleUsed: 'Substitution & Conclusion (Q.E.D.)',
          title: 'Step 6: Substitute \$p_2 = p_1\$ & \$q_2 = q_1\$ to Complete the Proof!',
          description:
          '• Replace **\$p_2\$** with **\$p_1\$** and **\$q_2\$** with **\$q_1\$** inside **\$r + p_2 + q_2 = 180^\\circ\$**:\n'
              '• We get **\$r + p_1 + q_1 = 180^\\circ\$**, which proves **\$\\hat{P} + \\hat{Q} + \\hat{R} = 180^\\circ\$** for EVERY triangle!',
          mathLinesLaTeX: [
            'r + p_1 + q_1 = 180^\\circ',
            '\\therefore \\; \\mathbf{\\hat{P} + \\hat{Q} + \\hat{R} = 180^\\circ} \\quad (\\text{Q.E.D.})',
          ],
        ),
      ];

      const String hTex = '\\textbf{Theorem 1 Formal Proof: } \\hat{P} + \\hat{Q} + \\hat{R} = 180^\\circ';
      return ElemTheoremResult(
        theoremMode: 0,
        variant: 0,
        ruleRecallTitle: 'Formal Proof Strategy (4 WAEC Steps)',
        ruleRecallBody:
        'Every formal geometry proof follows 4 clear headings: **(1) Given**, **(2) To Prove**, **(3) Construction**, and **(4) Formal Proof (Statement + Reason)**.',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Theorem 1 Result': '\\mathbf{\\hat{P} + \\hat{Q} + \\hat{R} = 180^\\circ}',
          'Key Construction': '\\overline{RS} \\parallel \\overline{QP}',
          'Rules Used': '\\text{F-Shape, Z-Shape, Straight Line } 180^\\circ',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const [
          '\\therefore \\; \\mathbf{\\hat{P} + \\hat{Q} + \\hat{R} = 180^\\circ} \\quad (\\text{Proved!})',
        ]),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: pts,
          lines: lines,
          arcs: arcs,
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Parallel line } \\overline{RS} \\parallel \\overline{QP} \\text{ brings all 3 angles onto straight line } QRT!',
          card1Title: 'F-Shape (Corr.)',
          card1LaTeX: 'q_1 = q_2',
          card2Title: 'Z-Shape (Alt.)',
          card2LaTeX: 'p_1 = p_2',
          card3Title: 'Straight Line',
          card3LaTeX: 'r + p_2 + q_2 = 180^\\circ',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\hat{P} + \\hat{Q} + \\hat{R} = 180^\\circ} \\; (\\text{Q.E.D.})',
        ),
      );
    } else if (variant == 1) {
      // THEOREM 2: An exterior angle of a triangle equals the sum of the two opposite interior angles (Fig. 13.19)
      const double qx = 0.0, qy = 0.0;
      const double rx = 4.2, ry = 0.0;
      const double px = 1.7, py = 3.1;
      const double sx = 6.7, sy = 0.0;

      final double angQP = math.atan2(py - qy, px - qx);
      final double angRP = math.atan2(py - ry, px - rx);
      final double angPQ = math.atan2(qy - py, qx - px);
      final double angPR = math.atan2(ry - py, rx - px);

      final List<ElemGeomPoint> pts = [
        const ElemGeomPoint(x: qx, y: qy, label: 'Q', stepIndex: 1, labelDx: -14, labelDy: 14),
        const ElemGeomPoint(x: rx, y: ry, label: 'R', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
        const ElemGeomPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: 0, labelDy: -16),
        const ElemGeomPoint(x: sx, y: sy, label: 'S', stepIndex: 1, labelDx: 14, labelDy: 14),
      ];

      final List<ElemGeomLine> lines = [
        const ElemGeomLine(x1: qx, y1: qy, x2: rx, y2: ry, stepIndex: 1, role: ElemLayerRole.baseShape),
        const ElemGeomLine(x1: qx, y1: qy, x2: px, y2: py, stepIndex: 1, role: ElemLayerRole.baseShape),
        const ElemGeomLine(x1: px, y1: py, x2: rx, y2: ry, stepIndex: 1, role: ElemLayerRole.baseShape),
        const ElemGeomLine(x1: rx, y1: ry, x2: sx, y2: sy, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, arrowEnd: true, activeOnSteps: [1, 2, 4]),
      ];

      final List<ElemGeomArc> arcs = [
        ElemGeomArc(cx: px, cy: py, radius: 0.90, startAngleRad: angPQ, sweepAngleRad: angPR - angPQ, stepIndex: 1, role: ElemLayerRole.highlightShape, label: '∠P', activeOnSteps: const [3, 4]),
        ElemGeomArc(cx: qx, cy: qy, radius: 0.95, startAngleRad: 0, sweepAngleRad: angQP, stepIndex: 1, role: ElemLayerRole.highlightShape, label: '∠Q', activeOnSteps: const [3, 4]),
        ElemGeomArc(cx: rx, cy: ry, radius: 0.85, startAngleRad: angRP, sweepAngleRad: math.pi - angRP, stepIndex: 1, role: ElemLayerRole.baseShape, label: '∠PRQ', activeOnSteps: const [2, 3]),
        ElemGeomArc(cx: rx, cy: ry, radius: 1.10, startAngleRad: 0, sweepAngleRad: angRP, stepIndex: 2, role: ElemLayerRole.targetResult, isDoubleArc: true, label: 'Ext ∠PRS', labelRadiusOffset: 0.68, activeOnSteps: const [2, 4]),
      ];

      const proof = ElemFormalProof(
        theoremTitle: 'Theorem 2: Exterior Angle of a Triangle',
        statementWords: 'An exterior angle of any triangle is equal to the sum of the two opposite interior angles.',
        givenLaTeX: '\\triangle PQR \\text{ with side } \\overline{QR} \\text{ extended straight to } S',
        toProveLaTeX: '\\hat{PRS} = \\hat{P} + \\hat{Q}',
        constructionText: 'No extra construction line is needed — side QR is already produced straight to S.',
        proofRows: [
          ElemProofRow(statementLaTeX: '\\hat{PRS} + \\hat{PRQ} = 180^\\circ', reasonText: 'Adjacent angles on straight line QRS', stepIndex: 2),
          ElemProofRow(statementLaTeX: '\\therefore \\; \\hat{PRS} = 180^\\circ - \\hat{PRQ} \\quad \\dots (\\text{i})', reasonText: 'Subtract ∠PRQ from both sides', stepIndex: 2),
          ElemProofRow(statementLaTeX: '\\hat{P} + \\hat{Q} + \\hat{PRQ} = 180^\\circ', reasonText: 'Sum of angles in △PQR (Theorem 1)', stepIndex: 3),
          ElemProofRow(statementLaTeX: '\\therefore \\; \\hat{P} + \\hat{Q} = 180^\\circ - \\hat{PRQ} \\quad \\dots (\\text{ii})', reasonText: 'Subtract ∠PRQ from both sides', stepIndex: 3),
          ElemProofRow(statementLaTeX: '\\therefore \\; \\hat{PRS} = \\hat{P} + \\hat{Q}', reasonText: 'Equate Equations (i) and (ii) — both equal 180° − ∠PRQ! Q.E.D.', stepIndex: 4),
        ],
      );

      final List<ElemTheoremStep> steps = [
        const ElemTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Given & To Prove',
          title: 'Step 1: Identify the Exterior Angle (\$\\hat{PRS}\$) & Its Two Opposite Interior Angles (\$\\hat{P}, \\hat{Q}\$)',
          description:
          '• **Given:** **\$\\triangle PQR\$** with base **\$\\overline{QR}\$** produced straight to **\$S\$**.\n'
              '• Notice **\$\\hat{PRQ}\$** is the *adjacent* interior angle, while **\$\\hat{P}\$** and **\$\\hat{Q}\$** are the **two opposite (remote) interior angles**!',
          mathLinesLaTeX: ['\\text{To Prove: } \\hat{PRS} = \\hat{P} + \\hat{Q}'],
          isRuleRecall: true,
        ),
        const ElemTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Straight Line QRS (180°)',
          title: 'Step 2: Express Exterior Angle \$\\hat{PRS}\$ Using Straight Line \$QRS\$',
          description:
          '• Because **\$QRS\$** is a straight line: **\$\\hat{PRS} + \\hat{PRQ} = 180^\\circ\$**.\n'
              '• Move **\$\\hat{PRQ}\$** to the right side to get **Equation (i)**: **\$\\hat{PRS} = 180^\\circ - \\hat{PRQ}\$**!',
          mathLinesLaTeX: [
            '\\hat{PRS} + \\hat{PRQ} = 180^\\circ',
            '\\hat{PRS} = 180^\\circ - \\hat{PRQ} \\qquad \\dots (\\text{i})',
          ],
        ),
        const ElemTheoremStep(
          stepNumber: 3,
          ruleUsed: 'Triangle Angle Sum (Theorem 1)',
          title: 'Step 3: Express \$\\hat{P} + \\hat{Q}\$ Using Theorem 1 Inside \$\\triangle PQR\$',
          description:
          '• By Theorem 1: **\$\\hat{P} + \\hat{Q} + \\hat{PRQ} = 180^\\circ\$**.\n'
              '• Move **\$\\hat{PRQ}\$** to the right side to get **Equation (ii)**: **\$\\hat{P} + \\hat{Q} = 180^\\circ - \\hat{PRQ}\$**!',
          mathLinesLaTeX: [
            '\\hat{P} + \\hat{Q} + \\hat{PRQ} = 180^\\circ',
            '\\hat{P} + \\hat{Q} = 180^\\circ - \\hat{PRQ} \\qquad \\dots (\\text{ii})',
          ],
        ),
        const ElemTheoremStep(
          stepNumber: 4,
          ruleUsed: 'Equate Both Expressions (Q.E.D.)',
          title: 'Step 4: Compare Equations (i) & (ii) — Both Equal \$180^\\circ - \\hat{PRQ}\$!',
          description:
          '• Look closely: **\$\\hat{PRS}\$** equals **\$180^\\circ - \\hat{PRQ}\$**, AND **\$\\hat{P} + \\hat{Q}\$** ALSO equals **\$180^\\circ - \\hat{PRQ}\$**!\n'
              '• Two quantities equal to the exact same expression MUST be equal to each other: **\$\\hat{PRS} = \\hat{P} + \\hat{Q}\$** ✓!',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\hat{PRS} = \\hat{P} + \\hat{Q}} \\quad (\\text{Q.E.D.})'],
        ),
      ];

      const String hTex = '\\textbf{Theorem 2 Formal Proof: } \\hat{PRS} = \\hat{P} + \\hat{Q}';
      return ElemTheoremResult(
        theoremMode: 0,
        variant: 1,
        ruleRecallTitle: 'Theorem 2: Exterior Angle = Sum of Two Opposite Interior Angles',
        ruleRecallBody:
        'Whenever ANY side of a triangle is extended straight out, the outside (exterior) angle equals the sum of the two far-away (opposite) interior angles!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Theorem 2 Result': '\\mathbf{\\hat{PRS} = \\hat{P} + \\hat{Q}}',
          'Bridge Expression': '180^\\circ - \\hat{PRQ}',
          'Key Shortcut': '\\text{Skip finding } \\hat{PRQ} \\text{ in exams!}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const [
          '\\therefore \\; \\mathbf{\\hat{PRS} = \\hat{P} + \\hat{Q}} \\quad (\\text{Proved!})',
        ]),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: pts,
          lines: lines,
          arcs: arcs,
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Both } \\hat{PRS} \\text{ and } (\\hat{P} + \\hat{Q}) \\text{ equal } 180^\\circ - \\hat{PRQ}!',
          card1Title: 'Equation (i)',
          card1LaTeX: '\\hat{PRS} = 180^\\circ - \\hat{PRQ}',
          card2Title: 'Equation (ii)',
          card2LaTeX: '\\hat{P}+\\hat{Q} = 180^\\circ - \\hat{PRQ}',
          card3Title: 'Conclusion',
          card3LaTeX: '\\mathbf{\\hat{PRS} = \\hat{P} + \\hat{Q}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\hat{PRS} = \\hat{P} + \\hat{Q}} \\; (\\text{Q.E.D.})',
        ),
      );
    } else {
      // THEOREM 3: Pythagoras' Theorem x² = y² + z² via Altitude XT (Fig. 13.27)
      // Right triangle with hypotenuse YZ = x = 5, z = XY = 3, y = XZ = 4 -> u = 1.8, v = 3.2, h = 2.4!
      const double yx = 0.0, yy = 0.0;
      const double zx = 5.0, zy = 0.0;
      const double tx = 1.8, ty = 0.0;
      const double xx = 1.8, xy = 2.4;

      final double angXY = math.atan2(yy - xy, yx - xx);
      final double angXZ = math.atan2(zy - xy, zx - xx);
      final double angYX = math.atan2(xy - yy, xx - yx);
      final double angZX = math.atan2(xy - zy, xx - zx);

      final List<ElemGeomPoint> pts = [
        const ElemGeomPoint(x: yx, y: yy, label: 'Y', stepIndex: 1, labelDx: -14, labelDy: 14),
        const ElemGeomPoint(x: zx, y: zy, label: 'Z', stepIndex: 1, labelDx: 14, labelDy: 14),
        const ElemGeomPoint(x: xx, y: xy, label: 'X', stepIndex: 1, labelDx: 0, labelDy: -16),
        const ElemGeomPoint(x: tx, y: ty, label: 'T', stepIndex: 2, labelDx: 0, labelDy: 16, isHighlight: true),
      ];

      final List<ElemGeomLine> lines = [
        // Base YZ split into u and v at Step 2
        const ElemGeomLine(x1: yx, y1: yy, x2: tx, y2: ty, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: 'u', labelOffsetY: 14, activeOnSteps: [3, 5]),
        const ElemGeomLine(x1: tx, y1: ty, x2: zx, y2: zy, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: 'v', labelOffsetY: 14, activeOnSteps: [4, 5]),
        const ElemGeomLine(x1: yx, y1: yy, x2: xx, y2: xy, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: 'z', activeOnSteps: [3, 5]),
        const ElemGeomLine(x1: xx, y1: xy, x2: zx, y2: zy, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: 'y', activeOnSteps: [4, 5]),
        // Auxiliary altitude XT ⊥ YZ at Step 2
        const ElemGeomLine(x1: xx, y1: xy, x2: tx, y2: ty, stepIndex: 2, role: ElemLayerRole.auxiliaryLine, isDashed: true, midLabel: '⊥', activeOnSteps: [2, 3, 4]),
      ];

      final List<ElemGeomRightAngle> rAngles = [
        ElemGeomRightAngle(vx: xx, vy: xy, angle1Rad: angXY, angle2Rad: angXZ, sizeWorld: 0.42, stepIndex: 1, activeOnSteps: const [1, 3, 4]),
        const ElemGeomRightAngle(vx: tx, vy: ty, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: 0.36, stepIndex: 2, activeOnSteps: [2, 3]),
        const ElemGeomRightAngle(vx: tx, vy: ty, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.36, stepIndex: 2, activeOnSteps: [2, 4]),
      ];

      final List<ElemGeomArc> arcs = [
        ElemGeomArc(cx: yx, cy: yy, radius: 0.75, startAngleRad: 0, sweepAngleRad: angYX, stepIndex: 3, role: ElemLayerRole.highlightShape, label: '∠Y', activeOnSteps: const [3]),
        ElemGeomArc(cx: zx, cy: zy, radius: 0.75, startAngleRad: angZX, sweepAngleRad: math.pi - angZX, stepIndex: 4, role: ElemLayerRole.targetResult, label: '∠Z', activeOnSteps: const [4]),
      ];

      const proof = ElemFormalProof(
        theoremTitle: "Theorem 3: Pythagoras' Theorem",
        statementWords: 'In any right-angled triangle, the square of the hypotenuse equals the sum of the squares of the other two sides.',
        givenLaTeX: '\\triangle XYZ \\text{ with } \\hat{X}=90^\\circ, \\; |YZ|=x, \\; |XZ|=y, \\; |XY|=z',
        toProveLaTeX: 'x^2 = y^2 + z^2',
        constructionText: 'Draw a perpendicular altitude from right-angle vertex X to meet hypotenuse YZ at T (XT ⊥ YZ), splitting |YZ| = x into |YT| = u and |TZ| = v.',
        proofRows: [
          ElemProofRow(statementLaTeX: '\\cos Y = \\frac{z}{x} \\; (\\triangle XYZ) \\text{ and } \\cos Y = \\frac{u}{z} \\; (\\triangle XYT)', reasonText: 'Same acute ∠Y in two right triangles (Adj / Hyp)', stepIndex: 3),
          ElemProofRow(statementLaTeX: '\\frac{z}{x} = \\frac{u}{z} \\implies z^2 = ux \\quad \\dots (\\text{i})', reasonText: 'Equate both cos Y expressions & cross-multiply', stepIndex: 3),
          ElemProofRow(statementLaTeX: '\\cos Z = \\frac{y}{x} \\; (\\triangle XZY) \\text{ and } \\cos Z = \\frac{v}{y} \\; (\\triangle XZT)', reasonText: 'Same acute ∠Z in two right triangles (Adj / Hyp)', stepIndex: 4),
          ElemProofRow(statementLaTeX: '\\frac{y}{x} = \\frac{v}{y} \\implies y^2 = vx \\quad \\dots (\\text{ii})', reasonText: 'Equate both cos Z expressions & cross-multiply', stepIndex: 4),
          ElemProofRow(statementLaTeX: 'y^2 + z^2 = vx + ux = x(v + u)', reasonText: 'Add Equations (i) and (ii), then factor out x', stepIndex: 5),
          ElemProofRow(statementLaTeX: '\\text{Since } |YZ| = x = u + v \\implies y^2 + z^2 = x \\times x = x^2', reasonText: 'Substitute u + v = x. Q.E.D.!', stepIndex: 5),
        ],
      );

      final List<ElemTheoremStep> steps = [
        const ElemTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Given & To Prove',
          title: 'Step 1: Label Right-Angled \$\\triangle XYZ\$ (\$\\hat{X} = 90^\\circ\$) & Hypotenuse \$x\$',
          description:
          '• **Given:** **\$\\triangle XYZ\$** with right angle at **\$X\$** (**\$\\hat{X} = 90^\\circ\$**), hypotenuse **\$|YZ| = x\$**, and legs **\$|XZ| = y\$** and **\$|XY| = z\$**.\n'
              '• **To Prove:** **\$x^2 = y^2 + z^2\$**.',
          mathLinesLaTeX: ['\\text{To Prove: } x^2 = y^2 + z^2'],
          isRuleRecall: true,
        ),
        const ElemTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Altitude Construction (XT ⊥ YZ)',
          title: 'Step 2: Drop Perpendicular Altitude \$\\overline{XT} \\perp \\overline{YZ}\$ Splitting \$x = u + v\$',
          description:
          '• Draw perpendicular **\$\\overline{XT}\$** from **\$X\$** down to hypotenuse **\$\\overline{YZ}\$**.\n'
              '• This splits the big right triangle into **two smaller right triangles** (**\$\\triangle XYT\$** and **\$\\triangle XZT\$**), and splits hypotenuse **\$x\$** into **\$|YT| = u\$** and **\$|TZ| = v\$** (so **\$u + v = x\$**)!',
          mathLinesLaTeX: ['\\overline{XT} \\perp \\overline{YZ}, \\qquad |YZ| = x = u + v'],
        ),
        const ElemTheoremStep(
          stepNumber: 3,
          ruleUsed: 'SOH-CAH-TOA / Similar Right Triangles (∠Y)',
          title: 'Step 3: Compare \$\\cos Y\$ in Large \$\\triangle XYZ\$ & Left \$\\triangle XYT\$ → \$z^2 = ux\$!',
          description:
          '• Both **\$\\triangle XYZ\$** and **\$\\triangle XYT\$** are right-angled triangles sharing the **EXACT SAME acute angle \$Y\$** (so they are similar!).\n'
              '• Recall **\$\\cos(\\theta) = \\frac{\\text{Adjacent}}{\\text{Hypotenuse}}\$**:\n'
              '• In large **\$\\triangle XYZ\$**: **\$\\cos Y = \\frac{|XY|}{|YZ|} = \\frac{z}{x}\$**.\n'
              '• In small **\$\\triangle XYT\$**: **\$\\cos Y = \\frac{|YT|}{|XY|} = \\frac{u}{z}\$**.\n'
              '• Equate & cross-multiply: **\$\\frac{z}{x} = \\frac{u}{z} \\implies z^2 = ux\$** — **Equation (i)**!',
          mathLinesLaTeX: [
            '\\cos Y = \\frac{z}{x} = \\frac{u}{z}',
            '\\implies \\mathbf{z^2 = ux} \\qquad \\dots (\\text{i})',
          ],
        ),
        const ElemTheoremStep(
          stepNumber: 4,
          ruleUsed: 'SOH-CAH-TOA / Similar Right Triangles (∠Z)',
          title: 'Step 4: Compare \$\\cos Z\$ in Large \$\\triangle XZY\$ & Right \$\\triangle XZT\$ → \$y^2 = vx\$!',
          description:
          '• Now do the exact same match for shared acute angle **\$Z\$**:\n'
              '• In large **\$\\triangle XZY\$**: **\$\\cos Z = \\frac{|XZ|}{|YZ|} = \\frac{y}{x}\$**.\n'
              '• In small **\$\\triangle XZT\$**: **\$\\cos Z = \\frac{|TZ|}{|XZ|} = \\frac{v}{y}\$**.\n'
              '• Equate & cross-multiply: **\$\\frac{y}{x} = \\frac{v}{y} \\implies y^2 = vx\$** — **Equation (ii)**!',
          mathLinesLaTeX: [
            '\\cos Z = \\frac{y}{x} = \\frac{v}{y}',
            '\\implies \\mathbf{y^2 = vx} \\qquad \\dots (\\text{ii})',
          ],
        ),
        const ElemTheoremStep(
          stepNumber: 5,
          ruleUsed: 'Add, Factor & Substitute u + v = x',
          title: 'Step 5: Add Equations (i) & (ii), Factor Out \$x\$, & Substitute \$u + v = x\$!',
          description:
          '• Add left sides and right sides: **\$y^2 + z^2 = vx + ux\$**.\n'
              '• Factor out the common hypotenuse **\$x\$**: **\$y^2 + z^2 = x(v + u)\$**.\n'
              '• Since the whole base is **\$|YZ| = x = u + v\$**, replace **\$(v + u)\$** with **\$x\$**: **\$y^2 + z^2 = x \\times x = x^2\$** ✓!',
          mathLinesLaTeX: [
            'y^2 + z^2 = ux + vx = x(u + v)',
            '\\text{Since } |YZ| = x = u + v \\implies y^2 + z^2 = x \\times x',
            '\\therefore \\; \\mathbf{x^2 = y^2 + z^2} \\quad (\\text{Q.E.D.})',
          ],
        ),
      ];

      const String hTex = "\\textbf{Theorem 3 Formal Proof (Pythagoras): } x^2 = y^2 + z^2";
      return ElemTheoremResult(
        theoremMode: 0,
        variant: 2,
        ruleRecallTitle: "Theorem 3: Pythagoras' Theorem (Altitude & Cosine Proof)",
        ruleRecallBody:
        'Dropping altitude **\$\\overline{XT} \\perp \\overline{YZ}\$** creates two smaller right triangles that share acute angles **\$Y\$** and **\$Z\$** with the big triangle — giving **\$z^2 = ux\$** and **\$y^2 = vx\$** cleanly!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Equation (i)': 'z^2 = ux',
          'Equation (ii)': 'y^2 = vx',
          'Final Result': '\\mathbf{x^2 = y^2 + z^2} \\; (\\text{Q.E.D.})',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const [
          '\\therefore \\; \\mathbf{x^2 = y^2 + z^2} \\quad (\\text{Proved!})',
        ]),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: pts,
          lines: lines,
          arcs: arcs,
          rightAngles: rAngles,
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Drop } \\overline{XT} \\perp \\overline{YZ} \\implies z^2 = ux \\text{ and } y^2 = vx',
          card1Title: 'Left △XYT',
          card1LaTeX: 'z^2 = ux',
          card2Title: 'Right △XZT',
          card2LaTeX: 'y^2 = vx',
          card3Title: 'Sum (u+v=x)',
          card3LaTeX: '\\mathbf{x^2 = y^2 + z^2}',
          bottomSummaryLaTeX: 'y^2 + z^2 = x(u + v) = \\mathbf{x^2} \\; (\\text{Q.E.D.})',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 1: TRIANGLE ANGLE SUM & CLASSIFICATION (Examples 1–2, Ex. 13.1 #1–#5)
  // ===========================================================================
  static ElemTheoremResult _solveTriangleAngleSum({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    late double a1, a2, a3;
    final List<ElemTheoremStep> steps = [];
    String headerTex = '';
    String? varLbl;
    double? solX;

    if (variant == 0) {
      // 2 Known Angles -> Find 3rd + Classify
      a1 = _parsePos(p1Raw, 'First Angle');
      a2 = _parsePos(p2Raw, 'Second Angle');
      if (a1 + a2 >= 180.0 - 1e-6) {
        throw FormatException(
          'Impossible Triangle! The two given angles already sum to ${fmt(a1 + a2)}° (≥ 180°).',
        );
      }
      final double sum12 = a1 + a2;
      a3 = 180.0 - sum12;
      final cls = _classifyTriangle(a1, a2, a3);

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 1 (Sum of ∠s in a Δ = 180°)',
        title: 'Step 1: State Theorem 1 & Set Up the Triangle Equation',
        description:
        '• By **Theorem 1**, all three interior angles of ANY triangle add up to **\$180^\\circ\$**.\n'
            '• Let the missing third angle be **\$P\$**: **\$P + ${fmt(a1)}^\\circ + ${fmt(a2)}^\\circ = 180^\\circ\$**.',
        mathLinesLaTeX: ['P + ${fmt(a1)}^\\circ + ${fmt(a2)}^\\circ = 180^\\circ'],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Add Known Angles',
        title: 'Step 2: Add the Two Known Angles First',
        description: '• Combine **\$${fmt(a1)}^\\circ + ${fmt(a2)}^\\circ = ${fmt(sum12)}^\\circ\$** cleanly.',
        mathLinesLaTeX: ['P + ${fmt(sum12)}^\\circ = 180^\\circ'],
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Subtract From 180°',
        title: 'Step 3: Subtract \$${fmt(sum12)}^\\circ\$ From Both Sides to Find \$P\$!',
        description: '• **\$P = 180^\\circ - ${fmt(sum12)}^\\circ = ${fmt(a3)}^\\circ\$**!',
        mathLinesLaTeX: ['P = 180^\\circ - ${fmt(sum12)}^\\circ = \\mathbf{${fmt(a3)}^\\circ}'],
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 4,
        ruleUsed: 'Verify & Classify Triangle',
        title: 'Step 4: Verify Sum = \$180^\\circ\$ & Name the Type of Triangle!',
        description:
        '• **Sum Check:** **\$${fmt(a1)}^\\circ + ${fmt(a2)}^\\circ + ${fmt(a3)}^\\circ = 180^\\circ\$** ✓!\n'
            '• **By Angles:** **${cls.angleClass}** triangle.\n'
            '• **By Sides:** **${cls.sideClass}** triangle (${cls.sideClass == "Equilateral" ? "all 3 angles = 60°" : (cls.sideClass == "Isosceles" ? "two equal angles" : "all 3 angles are different")}).',
        mathLinesLaTeX: [
          '${fmt(a1)}^\\circ + ${fmt(a2)}^\\circ + ${fmt(a3)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark',
          '\\text{Type: } \\mathbf{\\text{${cls.angleClass} ${cls.sideClass} Triangle}}',
        ],
      ));
      headerTex = '\\textbf{Triangle Angle Sum: } P + ${fmt(a1)}^\\circ + ${fmt(a2)}^\\circ = 180^\\circ';
    } else if (variant == 1) {
      // Algebraic Triangle Angles (Example 2: 2x, 3x, 4x; Ex 13.1 #5: x, x-10, 90)
      final e1 = _parseLinearExpr(p1Raw, 'Angle 1');
      final e2 = _parseLinearExpr(p2Raw, 'Angle 2');
      final e3 = _parseLinearExpr(p3Raw, 'Angle 3');
      final exprs = [e1, e2, e3];

      for (final e in exprs) {
        if (e.varName != null) {
          if (varLbl != null && varLbl != e.varName) {
            throw FormatException('Use only one unknown letter across all 3 angles (found $varLbl and ${e.varName}).');
          }
          varLbl = e.varName;
        }
      }
      final String v = varLbl ?? 'x';
      final double totC = e1.coeff + e2.coeff + e3.coeff;
      final double totK = e1.constant + e2.constant + e3.constant;
      if (totC.abs() < 1e-9) {
        throw const FormatException('Include a variable like x in at least one angle expression (e.g. 2x, 3x, 4x).');
      }
      final double rhs = 180.0 - totK;
      solX = rhs / totC;
      a1 = e1.evaluate(solX);
      a2 = e2.evaluate(solX);
      a3 = e3.evaluate(solX);
      if (a1 <= 1e-6 || a2 <= 1e-6 || a3 <= 1e-6) {
        throw FormatException('Solving gives $v = ${fmt(solX)}°, producing a non-positive angle (${fmt(a1)}°, ${fmt(a2)}°, ${fmt(a3)}°).');
      }
      final cls = _classifyTriangle(a1, a2, a3);
      final String eqRaw = exprs.map((e) => '(${e.toLaTeX(v)})^\\circ').join(' + ');
      final String grouped = totK.abs() < 1e-9
          ? '${fmt(totC)}$v'
          : (totK > 0 ? '${fmt(totC)}$v + ${fmt(totK)}^\\circ' : '${fmt(totC)}$v - ${fmt(totK.abs())}^\\circ');

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 1 (Sum of ∠s in a Δ = 180°)',
        title: 'Step 1: Set Sum of All Three Algebraic Angles Equal to \$180^\\circ\$',
        description: '• By **Theorem 1**, add all three angle expressions together and set their sum equal to **\$180^\\circ\$**.',
        mathLinesLaTeX: ['$eqRaw = 180^\\circ'],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Collect Like Terms',
        title: 'Step 2: Group \$$v\$-Terms Together & Constant Numbers Together!',
        description: '• Add the coefficients of **\$$v\$** (**\$${fmt(totC)}$v\$**) and combine all constants (**\$${fmt(totK)}^\\circ\$**).',
        mathLinesLaTeX: [
          '$grouped = 180^\\circ',
          if (totK.abs() > 1e-9)
            '${fmt(totC)}$v = 180^\\circ ${totK > 0 ? "- ${fmt(totK)}^\\circ" : "+ ${fmt(totK.abs())}^\\circ"} = \\mathbf{${fmt(rhs)}^\\circ}',
        ],
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Divide by Coefficient',
        title: 'Step 3: Divide Both Sides by \$${fmt(totC)}\$ to Find \$$v\$!',
        description: '• Divide cleanly: **\$$v = \\frac{${fmt(rhs)}^\\circ}{${fmt(totC)}} = ${fmt(solX)}^\\circ\$**!',
        mathLinesLaTeX: ['$v = \\frac{${fmt(rhs)}^\\circ}{${fmt(totC)}} = \\mathbf{${fmt(solX)}^\\circ}'],
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 4,
        ruleUsed: 'Substitute Back & Classify (Zero Skipped Steps!)',
        title: 'Step 4: Substitute \$$v = ${fmt(solX)}^\\circ\$ Back Into EVERY Angle & Classify the Triangle!',
        description:
        '• Never stop at just **\$$v\$** — compute all three actual angles and verify they sum to **\$180^\\circ\$** ✓!\n'
            '• Triangle classification: **${cls.angleClass} ${cls.sideClass} Triangle**!',
        mathLinesLaTeX: [
          '\\angle 1 = ${e1.toLaTeX(v)} = \\mathbf{${fmt(a1)}^\\circ}, \\quad \\angle 2 = ${e2.toLaTeX(v)} = \\mathbf{${fmt(a2)}^\\circ}, \\quad \\angle 3 = ${e3.toLaTeX(v)} = \\mathbf{${fmt(a3)}^\\circ}',
          '\\text{Check: } ${fmt(a1)}^\\circ + ${fmt(a2)}^\\circ + ${fmt(a3)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark',
        ],
      ));
      headerTex = '\\textbf{Algebraic Triangle Angles: } $eqRaw = 180^\\circ';
    } else {
      // Variant 2: Right-Angled Triangle Acute Difference (Ex 13.1 #4)
      final double diff = _parsePos(p1Raw, 'Difference Between Acute Angles (°)');
      if (diff >= 90.0 - 1e-6) {
        throw const FormatException('The difference between two acute angles of a right triangle must be strictly less than 90°.');
      }
      final double smaller = (90.0 - diff) / 2.0;
      final double larger = smaller + diff;
      a1 = smaller;
      a2 = larger;
      a3 = 90.0;
      varLbl = 'x';
      solX = smaller;

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Model Word Problem With Algebra',
        title: 'Step 1: Let the Smaller Acute Angle Be \$x\$ & the Larger Be \$x + ${fmt(diff)}^\\circ\$',
        description:
        '• A right-angled triangle already has one **\$90^\\circ\$** corner.\n'
            '• Let the smaller acute angle be **\$x\$**; then the larger acute angle ("\$${fmt(diff)}^\\circ\$ greater") is **\$x + ${fmt(diff)}^\\circ\$**!',
        mathLinesLaTeX: ['x + (x + ${fmt(diff)}^\\circ) + 90^\\circ = 180^\\circ'],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Collect Like Terms',
        title: 'Step 2: Group \$x\$-Terms & Move Constants to the Right Side!',
        description:
        '• Notice the two acute angles sum to **\$180^\\circ - 90^\\circ = 90^\\circ\$**!\n'
            '• Combine **\$x + x = 2x\$**: **\$2x + ${fmt(diff)}^\\circ = 90^\\circ \\implies 2x = 90^\\circ - ${fmt(diff)}^\\circ = ${fmt(90 - diff)}^\\circ\$**.',
        mathLinesLaTeX: [
          '2x + ${fmt(diff)}^\\circ = 90^\\circ',
          '2x = 90^\\circ - ${fmt(diff)}^\\circ = \\mathbf{${fmt(90 - diff)}^\\circ}',
        ],
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Divide & Find All 3 Angles',
        title: 'Step 3: Divide by 2 to Find \$x\$ & Compute All Three Angles!',
        description:
        '• **\$x = \\frac{${fmt(90 - diff)}^\\circ}{2} = ${fmt(smaller)}^\\circ\$**.\n'
            '• Larger acute angle = **\$${fmt(smaller)}^\\circ + ${fmt(diff)}^\\circ = ${fmt(larger)}^\\circ\$**.\n'
            '• Verification: **\$${fmt(smaller)}^\\circ + ${fmt(larger)}^\\circ + 90^\\circ = 180^\\circ\$** ✓!',
        mathLinesLaTeX: [
          'x = \\mathbf{${fmt(smaller)}^\\circ}, \\qquad x + ${fmt(diff)}^\\circ = \\mathbf{${fmt(larger)}^\\circ}, \\qquad 90^\\circ',
          '\\text{Check: } ${fmt(smaller)}^\\circ + ${fmt(larger)}^\\circ + 90^\\circ = \\mathbf{180^\\circ} \\; \\checkmark',
        ],
      ));
      headerTex = '\\textbf{Right Triangle Acute Difference: } x + (x + ${fmt(diff)}^\\circ) + 90^\\circ = 180^\\circ';
    }

    // Build true-angle Euclidean triangle drawing!
    final double base = 4.6;
    final double r1 = _degToRad(a1);
    final double r2 = _degToRad(a2);
    final double r3 = _degToRad(a3);
    final double leftLen = base * math.sin(r2) / math.sin(r3);
    final double px = leftLen * math.cos(r1);
    final double py = leftLen * math.sin(r1);

    final double angPQ = math.atan2(-py, -px);
    final double angPR = math.atan2(-py, base - px);
    final double angRP = math.atan2(py, px - base);

    final cls = _classifyTriangle(a1, a2, a3);
    final List<ElemGeomPoint> pts = [
      const ElemGeomPoint(x: 0, y: 0, label: 'Q', stepIndex: 1, labelDx: -14, labelDy: 14),
      ElemGeomPoint(x: base, y: 0, label: 'R', stepIndex: 1, labelDx: 14, labelDy: 14),
      ElemGeomPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: 0, labelDy: -16, isHighlight: true),
    ];
    final List<ElemGeomLine> lines = [
      ElemGeomLine(x1: 0, y1: 0, x2: base, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape),
      ElemGeomLine(x1: 0, y1: 0, x2: px, y2: py, stepIndex: 1, role: ElemLayerRole.baseShape),
      ElemGeomLine(x1: base, y1: 0, x2: px, y2: py, stepIndex: 1, role: ElemLayerRole.baseShape),
    ];
    final double arcR = math.min(0.85, math.min(base, leftLen) * 0.28);
    final List<ElemGeomArc> arcs = [
      ElemGeomArc(cx: 0, cy: 0, radius: arcR, startAngleRad: 0, sweepAngleRad: r1, stepIndex: 1, role: ElemLayerRole.highlightShape, label: '${fmt(a1)}°', activeOnSteps: const [2, 4]),
      ElemGeomArc(cx: base, cy: 0, radius: arcR, startAngleRad: angRP, sweepAngleRad: math.pi - angRP, stepIndex: 1, role: ElemLayerRole.highlightShape, label: '${fmt(a2)}°', activeOnSteps: const [2, 4]),
      ElemGeomArc(cx: px, cy: py, radius: arcR, startAngleRad: angPQ, sweepAngleRad: angPR - angPQ, stepIndex: 1, role: ElemLayerRole.targetResult, label: 'P = ${fmt(a3)}°', activeOnSteps: const [3, 4]),
    ];

    final Map<String, String> answers = {
      if (solX != null && varLbl != null) 'Solved $varLbl': '\\mathbf{$varLbl = ${fmt(solX)}^\\circ}',
      'All 3 Angles': '${fmt(a1)}^\\circ, \\; ${fmt(a2)}^\\circ, \\; \\mathbf{${fmt(a3)}^\\circ}',
      'Triangle Type': '\\mathbf{\\text{${cls.angleClass} ${cls.sideClass}}}',
      '180° Check': '${fmt(a1)}^\\circ + ${fmt(a2)}^\\circ + ${fmt(a3)}^\\circ = 180^\\circ \\; \\checkmark',
    };

    return ElemTheoremResult(
      theoremMode: 1,
      variant: variant,
      ruleRecallTitle: 'Theorem 1: Sum of Interior Angles of Any Triangle = 180°',
      ruleRecallBody:
      'No matter how stretched or tilted a triangle is, its three interior angles ALWAYS add up to **\$180^\\circ\$**!',
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(headerTex, steps, [
        '\\textbf{Angles: } ${fmt(a1)}^\\circ, \\; ${fmt(a2)}^\\circ, \\; ${fmt(a3)}^\\circ \\quad (\\text{${cls.angleClass} ${cls.sideClass}})',
      ]),
      steps: steps,
      canvasData: ElemCanvasData(
        totalSteps: steps.length,
        points: pts,
        lines: lines,
        arcs: arcs,
        headerLaTeX: headerTex,
        subHeaderLaTeX: '${fmt(a1)}^\\circ + ${fmt(a2)}^\\circ + ${fmt(a3)}^\\circ = 180^\\circ \\; (\\text{${cls.angleClass} ${cls.sideClass}})',
        card1Title: solX != null ? 'Solved $varLbl' : 'Known Sum',
        card1LaTeX: solX != null ? '\\mathbf{${fmt(solX)}^\\circ}' : '${fmt(a1 + a2)}^\\circ',
        card2Title: 'Third Angle',
        card2LaTeX: '\\mathbf{${fmt(a3)}^\\circ}',
        card3Title: 'Triangle Type',
        card3LaTeX: '\\text{${cls.angleClass}}',
        bottomSummaryLaTeX: '\\text{Angles: } \\mathbf{${fmt(a1)}^\\circ, \\; ${fmt(a2)}^\\circ, \\; ${fmt(a3)}^\\circ} \\; (\\text{Sum}=180^\\circ \\; \\checkmark)',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: EXTERIOR ANGLE & DOUBLE-EXTENDED BASE (Examples 4–5, Ex. 13.1/13.2)
  // ===========================================================================
  static ElemTheoremResult _solveExteriorAngleModes({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final List<ElemTheoremStep> steps = [];

    if (variant == 0) {
      // Standard / Algebraic Exterior Angle: Int1 + Int2 = Ext
      final bool isAlg = _containsLetter(p1Raw) || _containsLetter(p2Raw) || _containsLetter(p3Raw);
      late double i1, i2, ext;
      String? varLbl;
      double? solX;

      if (isAlg) {
        final e1 = _parseLinearExpr(p1Raw, 'Opposite Interior ∠1');
        final e2 = _parseLinearExpr(p2Raw, 'Opposite Interior ∠2');
        final e3 = _parseLinearExpr(p3Raw, 'Exterior Angle');
        for (final e in [e1, e2, e3]) {
          if (e.varName != null) {
            if (varLbl != null && varLbl != e.varName) {
              throw FormatException('Use one variable letter only (found $varLbl and ${e.varName}).');
            }
            varLbl = e.varName;
          }
        }
        final String v = varLbl ?? 'x';
        final double lC = e1.coeff + e2.coeff;
        final double lK = e1.constant + e2.constant;
        final double netC = lC - e3.coeff;
        final double netK = e3.constant - lK;
        if (netC.abs() < 1e-9) {
          throw const FormatException('Variable cancels out! Please check your exterior-angle equation.');
        }
        solX = netK / netC;
        i1 = e1.evaluate(solX);
        i2 = e2.evaluate(solX);
        ext = e3.evaluate(solX);
        if (i1 <= 0 || i2 <= 0 || ext >= 180) {
          throw FormatException('Solving gives $v = ${fmt(solX)}°, resulting in impossible triangle angles.');
        }
        steps.add(ElemTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 2 (Exterior ∠ = Sum of Opp. Int.)',
          title: 'Step 1: Equate Sum of Opposite Interior Angles to the Exterior Angle!',
          description: '• By **Theorem 2**, add the two opposite interior expressions and set equal to the exterior angle!',
          mathLinesLaTeX: ['(${e1.toLaTeX(v)}) + (${e2.toLaTeX(v)}) = ${e3.toLaTeX(v)}'],
          isRuleRecall: true,
        ));
        steps.add(ElemTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Collect Like Terms',
          title: 'Step 2: Group \$$v\$-Terms & Constants Cleanly!',
          description: '• Combine LHS first, then move \$$v\$-terms left and numbers right:',
          mathLinesLaTeX: [
            '${fmt(lC)}$v ${lK >= 0 ? "+ ${fmt(lK)}" : "- ${fmt(lK.abs())}"} = ${e3.toLaTeX(v)}',
            '${fmt(netC)}$v = ${fmt(netK)} \\implies $v = \\mathbf{${fmt(solX)}^\\circ}',
          ],
        ));
        steps.add(ElemTheoremStep(
          stepNumber: 3,
          ruleUsed: 'Substitute & Verify',
          title: 'Step 3: Substitute \$$v = ${fmt(solX)}^\\circ\$ Back Into All Angles!',
          description: '• Check: **\$${fmt(i1)}^\\circ + ${fmt(i2)}^\\circ = ${fmt(ext)}^\\circ\$** ✓ and adjacent interior angle = **\$180^\\circ - ${fmt(ext)}^\\circ = ${fmt(180 - ext)}^\\circ\$**!',
          mathLinesLaTeX: [
            '\\text{Int}_1 = \\mathbf{${fmt(i1)}^\\circ}, \\quad \\text{Int}_2 = \\mathbf{${fmt(i2)}^\\circ}, \\quad \\text{Ext} = \\mathbf{${fmt(ext)}^\\circ}',
          ],
        ));
      } else {
        final bool h1 = p1Raw.trim().isNotEmpty;
        final bool h2 = p2Raw.trim().isNotEmpty;
        final bool h3 = p3Raw.trim().isNotEmpty;
        if ((h1 ? 1 : 0) + (h2 ? 1 : 0) + (h3 ? 1 : 0) != 2) {
          throw const FormatException('Enter ANY 2 of the 3 values (leave the unknown box empty) — OR fill all 3 with algebra like 2x+10, x+20, 4x-15!');
        }
        if (!h3) {
          i1 = _parsePos(p1Raw, 'Opposite Interior ∠1');
          i2 = _parsePos(p2Raw, 'Opposite Interior ∠2');
          ext = i1 + i2;
          if (ext >= 180) throw const FormatException('Sum of two interior angles must be strictly less than 180°.');
          steps.add(ElemTheoremStep(
            stepNumber: 1,
            ruleUsed: 'Theorem 2 (Exterior Angle)',
            title: 'Step 1: Apply Theorem 2 Directly (Exterior ∠ = Int₁ + Int₂)',
            description: '• Add the two opposite interior angles directly to unlock the exterior angle!',
            mathLinesLaTeX: ['\\text{Ext} = ${fmt(i1)}^\\circ + ${fmt(i2)}^\\circ = \\mathbf{${fmt(ext)}^\\circ}'],
            isRuleRecall: true,
          ));
        } else if (!h1) {
          i2 = _parsePos(p2Raw, 'Opposite Interior ∠2');
          ext = _parsePos(p3Raw, 'Exterior Angle');
          if (ext <= i2 || ext >= 180) throw const FormatException('Exterior angle must be greater than the interior angle and less than 180°.');
          i1 = ext - i2;
          steps.add(ElemTheoremStep(
            stepNumber: 1,
            ruleUsed: 'Theorem 2 (Exterior Angle)',
            title: 'Step 1: Set Up Theorem 2 & Subtract to Find Missing Interior Angle!',
            description: '• Since **\$\\text{Int}_1 + ${fmt(i2)}^\\circ = ${fmt(ext)}^\\circ\$**, subtract **\$${fmt(i2)}^\\circ\$** from **\$${fmt(ext)}^\\circ\$**!',
            mathLinesLaTeX: ['\\text{Int}_1 = ${fmt(ext)}^\\circ - ${fmt(i2)}^\\circ = \\mathbf{${fmt(i1)}^\\circ}'],
            isRuleRecall: true,
          ));
        } else {
          i1 = _parsePos(p1Raw, 'Opposite Interior ∠1');
          ext = _parsePos(p3Raw, 'Exterior Angle');
          if (ext <= i1 || ext >= 180) throw const FormatException('Exterior angle must be greater than the interior angle and less than 180°.');
          i2 = ext - i1;
          steps.add(ElemTheoremStep(
            stepNumber: 1,
            ruleUsed: 'Theorem 2 (Exterior Angle)',
            title: 'Step 1: Set Up Theorem 2 & Subtract to Find Missing Interior Angle!',
            description: '• Since **\$${fmt(i1)}^\\circ + \\text{Int}_2 = ${fmt(ext)}^\\circ\$**, subtract **\$${fmt(i1)}^\\circ\$** from **\$${fmt(ext)}^\\circ\$**!',
            mathLinesLaTeX: ['\\text{Int}_2 = ${fmt(ext)}^\\circ - ${fmt(i1)}^\\circ = \\mathbf{${fmt(i2)}^\\circ}'],
            isRuleRecall: true,
          ));
        }
        final double adjInt = 180.0 - ext;
        steps.add(ElemTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Straight-Line & 180° Cross-Check',
          title: 'Step 2: Find Adjacent Interior Angle & Double-Check Triangle Sum = \$180^\\circ\$!',
          description: '• Adjacent interior angle = **\$180^\\circ - ${fmt(ext)}^\\circ = ${fmt(adjInt)}^\\circ\$**.\n• Check: **\$${fmt(i1)}^\\circ + ${fmt(i2)}^\\circ + ${fmt(adjInt)}^\\circ = 180^\\circ\$** ✓!',
          mathLinesLaTeX: ['\\text{Adjacent Int} = 180^\\circ - ${fmt(ext)}^\\circ = \\mathbf{${fmt(adjInt)}^\\circ}'],
        ));
      }

      final double adjInt = 180.0 - ext;
      final double base = 4.2;
      final double leftLen = base * math.sin(_degToRad(adjInt)) / math.sin(_degToRad(i1));
      final double px = leftLen * math.cos(_degToRad(i2));
      final double py = leftLen * math.sin(_degToRad(i2));
      final double angRP = math.atan2(py, px - base);
      final double angPQ = math.atan2(-py, -px);
      final double angPR = math.atan2(-py, base - px);

      const String hTex = '\\textbf{Theorem 2 Application: } \\text{Ext } \\angle = \\text{Int}_1 + \\text{Int}_2';
      return ElemTheoremResult(
        theoremMode: 2,
        variant: 0,
        ruleRecallTitle: 'Theorem 2: Exterior Angle = Sum of Two Opposite Interior Angles',
        ruleRecallBody: 'An exterior angle of a triangle ALWAYS equals the sum of its two opposite interior angles!',
        finalAnswersLaTeX: {
          if (solX != null && varLbl != null) 'Solved $varLbl': '\\mathbf{$varLbl = ${fmt(solX)}^\\circ}',
          'Opposite Interior ∠s': '${fmt(i1)}^\\circ, \\; ${fmt(i2)}^\\circ',
          'Exterior Angle': '\\mathbf{${fmt(ext)}^\\circ}',
          'Adjacent Interior ∠': '${fmt(adjInt)}^\\circ',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '${fmt(i1)}^\\circ + ${fmt(i2)}^\\circ = \\mathbf{${fmt(ext)}^\\circ} \\quad (\\text{Adj. Int} = ${fmt(adjInt)}^\\circ)',
        ]),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            const ElemGeomPoint(x: 0, y: 0, label: 'Q', stepIndex: 1, labelDx: -14, labelDy: 14),
            ElemGeomPoint(x: base, y: 0, label: 'R', stepIndex: 1, labelDx: 0, labelDy: 16),
            ElemGeomPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: 0, labelDy: -16),
            ElemGeomPoint(x: base + 2.2, y: 0, label: 'S', stepIndex: 1, labelDx: 14, labelDy: 14),
          ],
          lines: [
            ElemGeomLine(x1: 0, y1: 0, x2: base, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: 0, y1: 0, x2: px, y2: py, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: base, y1: 0, x2: px, y2: py, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: base, y1: 0, x2: base + 2.2, y2: 0, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, arrowEnd: true),
          ],
          arcs: [
            ElemGeomArc(cx: px, cy: py, radius: 0.78, startAngleRad: angPQ, sweepAngleRad: angPR - angPQ, stepIndex: 1, role: ElemLayerRole.highlightShape, label: '${fmt(i1)}°'),
            ElemGeomArc(cx: 0, cy: 0, radius: 0.78, startAngleRad: 0, sweepAngleRad: _degToRad(i2), stepIndex: 1, role: ElemLayerRole.highlightShape, label: '${fmt(i2)}°'),
            ElemGeomArc(cx: base, cy: 0, radius: 0.92, startAngleRad: 0, sweepAngleRad: angRP, stepIndex: 1, role: ElemLayerRole.targetResult, label: 'Ext ${fmt(ext)}°'),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '${fmt(i1)}^\\circ + ${fmt(i2)}^\\circ = ${fmt(ext)}^\\circ',
          card1Title: 'Opp. Interiors',
          card1LaTeX: '${fmt(i1)}^\\circ, \\; ${fmt(i2)}^\\circ',
          card2Title: 'Exterior Angle',
          card2LaTeX: '\\mathbf{${fmt(ext)}^\\circ}',
          card3Title: 'Adj. Interior',
          card3LaTeX: '${fmt(adjInt)}^\\circ',
          bottomSummaryLaTeX: '${fmt(i1)}^\\circ + ${fmt(i2)}^\\circ = \\mathbf{${fmt(ext)}^\\circ} \\; \\checkmark',
        ),
      );
    } else if (variant == 1) {
      // Double-Extended Base (Example 5: 110° & 163° -> 93°, AND Algebraic Ex. 13.2 #4: 4x, 3x, x!)
      final bool isAlg = _containsLetter(p1Raw) || _containsLetter(p2Raw) || _containsLetter(p3Raw);
      late double extL, extR, intB, intC, apexP;
      String? varLbl;
      double? solX;

      if (isAlg) {
        final eL = _parseLinearExpr(p1Raw, 'Left Exterior Angle');
        final eR = _parseLinearExpr(p2Raw, 'Right Exterior Angle');
        final eP = _parseLinearExpr(p3Raw, 'Apex Angle');
        for (final e in [eL, eR, eP]) {
          if (e.varName != null) {
            if (varLbl != null && varLbl != e.varName) {
              throw FormatException('Use only one letter (found $varLbl and ${e.varName}).');
            }
            varLbl = e.varName;
          }
        }
        final String v = varLbl ?? 'x';
        // IntB = 180 - eL, IntC = 180 - eR; IntB + IntC + eP = 180 => eL + eR - eP = 180!
        final double netC = eL.coeff + eR.coeff - eP.coeff;
        final double netK = eL.constant + eR.constant - eP.constant;
        if (netC.abs() < 1e-9) {
          throw const FormatException('Variable cancels out! Check your expressions.');
        }
        final double rhs = 180.0 - netK;
        solX = rhs / netC;
        extL = eL.evaluate(solX);
        extR = eR.evaluate(solX);
        apexP = eP.evaluate(solX);
        intB = 180.0 - extL;
        intC = 180.0 - extR;
        if (intB <= 0 || intC <= 0 || apexP <= 0) {
          throw FormatException('Solving gives $v = ${fmt(solX)}°, resulting in invalid triangle angles.');
        }

        steps.add(ElemTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Straight-Line Supplements (180°)',
          title: 'Step 1: Convert Both Exterior Base Angles Into Interior Base Angles!',
          description:
          '• Left interior base angle: **\$\\angle B = 180^\\circ - (${eL.toLaTeX(v)})\$**.\n'
              '• Right interior base angle: **\$\\angle C = 180^\\circ - (${eR.toLaTeX(v)})\$**.',
          mathLinesLaTeX: [
            '\\angle B = 180^\\circ - (${eL.toLaTeX(v)}), \\qquad \\angle C = 180^\\circ - (${eR.toLaTeX(v)})',
          ],
          isRuleRecall: true,
        ));
        steps.add(ElemTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Theorem 1 (Triangle Sum = 180°)',
          title: 'Step 2: Sum All Three Interior Angles to \$180^\\circ\$ & Expand Carefully!',
          description:
          '• Add **\$\\angle B + \\angle C + \\angle P = 180^\\circ\$** and simplify step-by-step without skipping a single sign!',
          mathLinesLaTeX: [
            '(180^\\circ - ${eL.toLaTeX(v)}) + (180^\\circ - ${eR.toLaTeX(v)}) + (${eP.toLaTeX(v)}) = 180^\\circ',
            '360^\\circ - (${fmt(netC)}$v ${netK >= 0 ? "+ ${fmt(netK)}" : "- ${fmt(netK.abs())}"}) = 180^\\circ',
            '${fmt(netC)}$v = ${fmt(rhs)}^\\circ \\implies $v = \\mathbf{${fmt(solX)}^\\circ}',
          ],
        ));
        steps.add(ElemTheoremStep(
          stepNumber: 3,
          ruleUsed: 'Substitute & Verify',
          title: 'Step 3: Substitute \$$v = ${fmt(solX)}^\\circ\$ Back to Unlock Every Marked Angle!',
          description:
          '• Exterior angles: **\$${fmt(extL)}^\\circ\$** and **\$${fmt(extR)}^\\circ\$**.\n'
              '• Interior angles: **\$\\angle P = ${fmt(apexP)}^\\circ\$**, **\$\\angle B = ${fmt(intB)}^\\circ\$**, **\$\\angle C = ${fmt(intC)}^\\circ\$** (Sum = **\$180^\\circ\$** ✓)!',
          mathLinesLaTeX: [
            '\\text{Ext}_L = \\mathbf{${fmt(extL)}^\\circ}, \\quad \\text{Ext}_R = \\mathbf{${fmt(extR)}^\\circ}, \\quad \\angle P = \\mathbf{${fmt(apexP)}^\\circ}',
            '\\text{Interior Check: } ${fmt(intB)}^\\circ + ${fmt(intC)}^\\circ + ${fmt(apexP)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark',
          ],
        ));
      } else {
        extL = _parsePos(p1Raw, 'Left Exterior Angle ∠ABP');
        extR = _parsePos(p2Raw, 'Right Exterior Angle ∠DCP');
        if (extL >= 180 || extR >= 180) {
          throw const FormatException('Each exterior angle must be strictly less than 180°.');
        }
        intB = 180.0 - extL;
        intC = 180.0 - extR;
        apexP = extR - intB;
        if (apexP <= 1e-6) {
          throw FormatException(
            'Impossible Triangle! Interior base angles (${fmt(intB)}° + ${fmt(intC)}° = ${fmt(intB + intC)}°) already reach or exceed 180°.',
          );
        }

        steps.add(ElemTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Angles on a Straight Line (180°)',
          title: 'Step 1: Find Interior Base Angle \$\\hat{PBC}\$ Using Straight Line \$ABCD\$',
          description:
          '• Angles **\$\\hat{ABP}\$** and **\$\\hat{PBC}\$** sit together on straight line **\$ABCD\$**, so they sum to **\$180^\\circ\$**!\n'
              '• **\$\\hat{PBC} = 180^\\circ - ${fmt(extL)}^\\circ = ${fmt(intB)}^\\circ\$**.',
          mathLinesLaTeX: [
            '\\hat{ABP} + \\hat{PBC} = 180^\\circ \\quad (\\text{Angles on a straight line})',
            '\\hat{PBC} = 180^\\circ - ${fmt(extL)}^\\circ = \\mathbf{${fmt(intB)}^\\circ}',
          ],
          isRuleRecall: true,
        ));
        steps.add(ElemTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Theorem 2 (Exterior Angle of ΔPBC)',
          title: 'Step 2: Apply Theorem 2 to Exterior Angle \$\\hat{PCD} = ${fmt(extR)}^\\circ\$ to Find \$\\hat{BPC}\$!',
          description:
          '• By **Theorem 2**, exterior angle **\$\\hat{PCD}\$** equals the sum of opposite interior angles **\$\\hat{PBC} + \\hat{BPC}\$**!\n'
              '• Subtract **\$${fmt(intB)}^\\circ\$** from **\$${fmt(extR)}^\\circ\$**: **\$\\hat{BPC} = ${fmt(extR)}^\\circ - ${fmt(intB)}^\\circ = ${fmt(apexP)}^\\circ\$**!',
          mathLinesLaTeX: [
            '\\hat{PBC} + \\hat{BPC} = \\hat{PCD} \\quad (\\text{Exterior angle of a } \\triangle)',
            '${fmt(intB)}^\\circ + \\hat{BPC} = ${fmt(extR)}^\\circ \\implies \\mathbf{\\hat{BPC} = ${fmt(apexP)}^\\circ}',
          ],
        ));
        steps.add(ElemTheoremStep(
          stepNumber: 3,
          ruleUsed: '180° Cross-Check',
          title: 'Step 3: Cross-Check via \$\\hat{PCB} = 180^\\circ - ${fmt(extR)}^\\circ = ${fmt(intC)}^\\circ\$!',
          description:
          '• Check interior angles of **\$\\triangle PBC\$**: **\$${fmt(intB)}^\\circ + ${fmt(apexP)}^\\circ + ${fmt(intC)}^\\circ = 180^\\circ\$** ✓ — 100% verified!',
          mathLinesLaTeX: ['${fmt(intB)}^\\circ + ${fmt(apexP)}^\\circ + ${fmt(intC)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark'],
        ));
      }

      // Draw double-extended base ABCD with apex P!
      const double base = 4.2;
      final double leftLen = base * math.sin(_degToRad(intC)) / math.sin(_degToRad(apexP));
      final double px = leftLen * math.cos(_degToRad(intB));
      final double py = leftLen * math.sin(_degToRad(intB));
      final double angPB = math.atan2(-py, -px);
      final double angPC = math.atan2(-py, base - px);
      final double angCP = math.atan2(py, px - base);

      final String hTex = '\\textbf{Double-Extended Base: } \\hat{ABP}=${fmt(extL)}^\\circ, \\; \\hat{PCD}=${fmt(extR)}^\\circ';
      return ElemTheoremResult(
        theoremMode: 2,
        variant: 1,
        ruleRecallTitle: 'Double-Extended Base Trick (Straight Line + Theorem 2)',
        ruleRecallBody:
        'Convert the left exterior angle into an interior angle (**\$180^\\circ - \\text{Ext}_L\$**), then apply **Theorem 2** on the right exterior angle to unlock apex **\$\\hat{BPC}\$** immediately!',
        finalAnswersLaTeX: {
          if (solX != null && varLbl != null) 'Solved $varLbl': '\\mathbf{$varLbl = ${fmt(solX)}^\\circ}',
          'Apex ∠BPC': '\\mathbf{${fmt(apexP)}^\\circ}',
          'Interior Base ∠s': '\\angle B=${fmt(intB)}^\\circ, \\; \\angle C=${fmt(intC)}^\\circ',
          '180° Check': '${fmt(intB)}^\\circ + ${fmt(apexP)}^\\circ + ${fmt(intC)}^\\circ = 180^\\circ \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\mathbf{\\hat{BPC} = ${fmt(apexP)}^\\circ} \\quad (\\text{Check: } ${fmt(intB)}^\\circ+${fmt(apexP)}^\\circ+${fmt(intC)}^\\circ=180^\\circ \\; \\checkmark)',
        ]),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            const ElemGeomPoint(x: -1.8, y: 0, label: 'A', stepIndex: 1, labelDx: -12, labelDy: 14),
            const ElemGeomPoint(x: 0, y: 0, label: 'B', stepIndex: 1, labelDx: 0, labelDy: 16),
            const ElemGeomPoint(x: base, y: 0, label: 'C', stepIndex: 1, labelDx: 0, labelDy: 16),
            const ElemGeomPoint(x: base + 1.8, y: 0, label: 'D', stepIndex: 1, labelDx: 12, labelDy: 14),
            ElemGeomPoint(x: px, y: py, label: 'P', stepIndex: 1, labelDx: 0, labelDy: -16, isHighlight: true),
          ],
          lines: [
            const ElemGeomLine(x1: -1.8, y1: 0, x2: 0, y2: 0, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, arrowStart: true),
            const ElemGeomLine(x1: 0, y1: 0, x2: base, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape),
            const ElemGeomLine(x1: base, y1: 0, x2: base + 1.8, y2: 0, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, arrowEnd: true),
            ElemGeomLine(x1: 0, y1: 0, x2: px, y2: py, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: base, y1: 0, x2: px, y2: py, stepIndex: 1, role: ElemLayerRole.baseShape),
          ],
          arcs: [
            ElemGeomArc(cx: 0, cy: 0, radius: 0.85, startAngleRad: _degToRad(intB), sweepAngleRad: math.pi - _degToRad(intB), stepIndex: 1, role: ElemLayerRole.highlightShape, label: '${fmt(extL)}°'),
            ElemGeomArc(cx: 0, cy: 0, radius: 0.72, startAngleRad: 0, sweepAngleRad: _degToRad(intB), stepIndex: 1, role: ElemLayerRole.baseShape, label: '${fmt(intB)}°', activeOnSteps: const [1, 2]),
            ElemGeomArc(cx: base, cy: 0, radius: 0.85, startAngleRad: 0, sweepAngleRad: angCP, stepIndex: 1, role: ElemLayerRole.highlightShape, label: '${fmt(extR)}°', activeOnSteps: const [2]),
            ElemGeomArc(cx: px, cy: py, radius: 0.82, startAngleRad: angPB, sweepAngleRad: angPC - angPB, stepIndex: 2, role: ElemLayerRole.targetResult, label: 'P=${fmt(apexP)}°', activeOnSteps: const [2, 3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\hat{PBC} = ${fmt(intB)}^\\circ \\implies \\hat{BPC} = ${fmt(extR)}^\\circ - ${fmt(intB)}^\\circ = ${fmt(apexP)}^\\circ',
          card1Title: 'Interior ∠B',
          card1LaTeX: '${fmt(intB)}^\\circ',
          card2Title: 'Apex ∠BPC',
          card2LaTeX: '\\mathbf{${fmt(apexP)}^\\circ}',
          card3Title: 'Interior ∠C',
          card3LaTeX: '${fmt(intC)}^\\circ',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\hat{BPC} = ${fmt(apexP)}^\\circ}',
        ),
      );
    } else if (variant == 2) {
      // Parallel Line + Triangle Combo (Example 4: Fig. 13.20 — 65° & Ext 132° -> d, f, g, e!)
      final double topCorr = _parsePos(p1Raw, 'Top Corresponding Angle (°)');
      final double extRight = _parsePos(p2Raw, 'Bottom-Right Exterior Angle (°)');
      if (topCorr >= 180 || extRight >= 180) {
        throw const FormatException('Both given angles must be strictly less than 180°.');
      }
      if (extRight <= topCorr) {
        throw FormatException(
          'Impossible Configuration! The exterior angle (${fmt(extRight)}°) MUST be strictly greater than the corresponding angle (${fmt(topCorr)}°).',
        );
      }

      final double d = topCorr;
      final double f = extRight - d;
      final double g = 180.0 - (f + topCorr);
      final double e = g;

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'F-Shape (Corresponding Angles Equal)',
        title: 'Step 1: Unlock \$d\$ Using Corresponding Angles on the Parallel Lines!',
        description:
        '• The top horizontal ray and bottom horizontal line are **parallel (`>`)**.\n'
            '• By the **F-shape** rule, **\$d\$** sits in the matching corresponding corner to **\$${fmt(topCorr)}^\\circ\$**, so **\$d = ${fmt(d)}^\\circ\$**!',
        mathLinesLaTeX: ['d = \\mathbf{${fmt(d)}^\\circ} \\quad (\\text{Corresponding angles})'],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 2 (Exterior Angle of Triangle)',
        title: 'Step 2: Unlock \$f\$ Using Theorem 2 on Exterior Angle \$${fmt(extRight)}^\\circ\$!',
        description:
        '• Inside the triangle, exterior angle **\$${fmt(extRight)}^\\circ\$** equals the sum of opposite interior angles **\$d + f\$**!\n'
            '• Substitute **\$d = ${fmt(d)}^\\circ\$**: **\$${fmt(d)}^\\circ + f = ${fmt(extRight)}^\\circ \\implies f = ${fmt(extRight)}^\\circ - ${fmt(d)}^\\circ = ${fmt(f)}^\\circ\$**!',
        mathLinesLaTeX: [
          'd + f = ${fmt(extRight)}^\\circ \\quad (\\text{Exterior angle of a } \\triangle)',
          'f = ${fmt(extRight)}^\\circ - ${fmt(d)}^\\circ = \\mathbf{${fmt(f)}^\\circ}',
        ],
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Angles on a Straight Line (180°)',
        title: 'Step 3: Unlock \$g\$ Using Straight-Line Sum Along the Left Transversal!',
        description:
        '• At the top vertex, **\$f\$**, **\$g\$**, and **\$${fmt(topCorr)}^\\circ\$** lie together on the straight slanted line:\n'
            '• **\$g = 180^\\circ - (${fmt(f)}^\\circ + ${fmt(topCorr)}^\\circ) = 180^\\circ - ${fmt(f + topCorr)}^\\circ = ${fmt(g)}^\\circ\$**!',
        mathLinesLaTeX: [
          'f + g + ${fmt(topCorr)}^\\circ = 180^\\circ \\quad (\\text{Angles on a straight line})',
          'g = 180^\\circ - ${fmt(f + topCorr)}^\\circ = \\mathbf{${fmt(g)}^\\circ}',
        ],
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 4,
        ruleUsed: 'Z-Shape (Alternate Angles) & Straight-Line Check',
        title: 'Step 4: Unlock \$e = g = ${fmt(e)}^\\circ\$ (Alternate Angles) & Double-Check!',
        description:
        '• By the **Z-shape** between the parallel lines, **\$e = g = ${fmt(e)}^\\circ\$**!\n'
            '• **Double-Check on bottom straight line:** **\$e + ${fmt(extRight)}^\\circ = ${fmt(e)}^\\circ + ${fmt(extRight)}^\\circ = 180^\\circ\$** ✓ — matches BOTH ways!',
        mathLinesLaTeX: [
          'e = g = \\mathbf{${fmt(e)}^\\circ} \\quad (\\text{Alternate angles})',
          '\\text{Check: } e + ${fmt(extRight)}^\\circ = ${fmt(e)}^\\circ + ${fmt(extRight)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark',
        ],
      ));

      // Draw Fig. 13.20 accurately!
      const double h = 2.8;
      final double dxLeft = h / math.tan(_degToRad(d));
      final double dxRight = h / math.tan(_degToRad(e));
      final double bx = dxLeft + dxRight;

      final List<ElemGeomLine> lines = [
        ElemGeomLine(x1: 0, y1: 0, x2: bx + 1.8, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape, arrowEnd: true, parallelChevrons: 1),
        ElemGeomLine(x1: dxLeft, y1: h, x2: bx + 1.8, y2: h, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, arrowEnd: true, parallelChevrons: 1, activeOnSteps: const [1, 4]),
        ElemGeomLine(x1: 0, y1: 0, x2: dxLeft + 0.7 * math.cos(_degToRad(d)), y2: h + 0.7 * math.sin(_degToRad(d)), stepIndex: 1, role: ElemLayerRole.baseShape, activeOnSteps: const [1, 3]),
        ElemGeomLine(x1: dxLeft, y1: h, x2: bx, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape, activeOnSteps: const [2, 4]),
      ];

      final double angSlantDown = math.atan2(-h, dxRight);
      final double angBackLeft = math.atan2(-h, -dxLeft);

      final List<ElemGeomArc> arcs = [
        ElemGeomArc(cx: dxLeft, cy: h, radius: 0.72, startAngleRad: 0, sweepAngleRad: _degToRad(d), stepIndex: 1, role: ElemLayerRole.highlightShape, label: '${fmt(topCorr)}°', activeOnSteps: const [1, 3]),
        ElemGeomArc(cx: 0, cy: 0, radius: 0.75, startAngleRad: 0, sweepAngleRad: _degToRad(d), stepIndex: 1, role: ElemLayerRole.targetResult, label: 'd=${fmt(d)}°', activeOnSteps: const [1, 2]),
        ElemGeomArc(cx: dxLeft, cy: h, radius: 0.75, startAngleRad: angBackLeft, sweepAngleRad: angSlantDown - angBackLeft, stepIndex: 2, role: ElemLayerRole.targetResult, label: 'f=${fmt(f)}°', activeOnSteps: const [2, 3]),
        ElemGeomArc(cx: dxLeft, cy: h, radius: 0.85, startAngleRad: angSlantDown, sweepAngleRad: -angSlantDown, stepIndex: 3, role: ElemLayerRole.highlightShape, label: 'g=${fmt(g)}°', activeOnSteps: const [3, 4]),
        ElemGeomArc(cx: bx, cy: 0, radius: 0.78, startAngleRad: math.pi - _degToRad(e), sweepAngleRad: _degToRad(e), stepIndex: 4, role: ElemLayerRole.targetResult, label: 'e=${fmt(e)}°', activeOnSteps: const [4]),
        ElemGeomArc(cx: bx, cy: 0, radius: 0.85, startAngleRad: 0, sweepAngleRad: math.pi - _degToRad(e), stepIndex: 1, role: ElemLayerRole.baseShape, label: '${fmt(extRight)}°', activeOnSteps: const [2, 4]),
      ];

      final String hTex = '\\textbf{Parallel + Triangle Combo: } ${fmt(topCorr)}^\\circ \\; \\& \\; \\text{Ext } ${fmt(extRight)}^\\circ';
      return ElemTheoremResult(
        theoremMode: 2,
        variant: 2,
        ruleRecallTitle: 'Chaining Parallel Rules (F, Z) + Theorem 2',
        ruleRecallBody:
        'Combine **Corresponding (F)** → **Exterior Angle (Theorem 2)** → **Straight Line (180°)** → **Alternate (Z)** to unlock every single lettered angle cleanly!',
        finalAnswersLaTeX: {
          'd (Corresponding)': '\\mathbf{${fmt(d)}^\\circ}',
          'f (Exterior ∠)': '\\mathbf{${fmt(f)}^\\circ}',
          'g (Straight Line)': '\\mathbf{${fmt(g)}^\\circ}',
          'e (Alternate ∠)': '\\mathbf{${fmt(e)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; d=${fmt(d)}^\\circ, \\; f=${fmt(f)}^\\circ, \\; g=${fmt(g)}^\\circ, \\; e=${fmt(e)}^\\circ',
        ]),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            const ElemGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -12, labelDy: 14),
            ElemGeomPoint(x: bx, y: 0, label: 'B', stepIndex: 1, labelDx: 0, labelDy: 16),
            ElemGeomPoint(x: dxLeft, y: h, label: 'C', stepIndex: 1, labelDx: -14, labelDy: -10),
          ],
          lines: lines,
          arcs: arcs,
          headerLaTeX: hTex,
          subHeaderLaTeX: 'd=${fmt(d)}^\\circ, \\; f=${fmt(f)}^\\circ, \\; g=${fmt(g)}^\\circ, \\; e=${fmt(e)}^\\circ',
          card1Title: 'd & f',
          card1LaTeX: '${fmt(d)}^\\circ, \\; ${fmt(f)}^\\circ',
          card2Title: 'g & e',
          card2LaTeX: '\\mathbf{${fmt(g)}^\\circ, \\; ${fmt(e)}^\\circ}',
          card3Title: 'Δ Sum Check',
          card3LaTeX: '180^\\circ \\; \\checkmark',
          bottomSummaryLaTeX: 'd=${fmt(d)}^\\circ, \\; f=${fmt(f)}^\\circ, \\; g=${fmt(g)}^\\circ, \\; e=${fmt(e)}^\\circ',
        ),
      );
    } else {
      // Variant 3: Three Exterior Angles of a Triangle (Ex. 13.2 #5: 112°, 98° -> 150°)
      final double e1 = _parsePos(p1Raw, 'First Exterior Angle');
      final double e2 = _parsePos(p2Raw, 'Second Exterior Angle');
      if (e1 >= 180 || e2 >= 180 || e1 + e2 >= 360 || e1 + e2 <= 180) {
        throw const FormatException(
          'Impossible Exterior Angles! Each must be < 180° and their sum must lie strictly between 180° and 360°.',
        );
      }
      final double e3 = 360.0 - (e1 + e2);
      final double i1 = 180.0 - e1;
      final double i2 = 180.0 - e2;
      final double i3 = 180.0 - e3;

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Sum of Exterior Angles of Any Triangle = 360°',
        title: 'Step 1: Recall WHY the 3 Exterior Angles of Any Triangle Sum to \$360^\\circ\$!',
        description:
        '• Each of the 3 corners forms a **\$180^\\circ\$** straight line (**\$3 \\times 180^\\circ = 540^\\circ\$** total).\n'
            '• Subtracting the 3 interior angles (**\$180^\\circ\$**) leaves **\$540^\\circ - 180^\\circ = \\mathbf{360^\\circ}\$** for the 3 exterior angles!',
        mathLinesLaTeX: ['e_1 + e_2 + e_3 = 360^\\circ'],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Solve for 3rd Exterior Angle',
        title: 'Step 2: Add \$${fmt(e1)}^\\circ + ${fmt(e2)}^\\circ\$ & Subtract From \$360^\\circ\$!',
        description: '• **\$${fmt(e1)}^\\circ + ${fmt(e2)}^\\circ = ${fmt(e1 + e2)}^\\circ\$**, so **\$e_3 = 360^\\circ - ${fmt(e1 + e2)}^\\circ = ${fmt(e3)}^\\circ\$**!',
        mathLinesLaTeX: ['e_3 = 360^\\circ - (${fmt(e1)}^\\circ + ${fmt(e2)}^\\circ) = \\mathbf{${fmt(e3)}^\\circ}'],
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Bonus: Unlock All 3 Interior Angles',
        title: 'Step 3: Verify Using All 3 Interior Angles (Sum = \$180^\\circ\$)!',
        description:
        '• Interior angles: **\$180^\\circ - ${fmt(e1)}^\\circ = ${fmt(i1)}^\\circ\$**, **\$180^\\circ - ${fmt(e2)}^\\circ = ${fmt(i2)}^\\circ\$**, and **\$180^\\circ - ${fmt(e3)}^\\circ = ${fmt(i3)}^\\circ\$**.\n'
            '• Check: **\$${fmt(i1)}^\\circ + ${fmt(i2)}^\\circ + ${fmt(i3)}^\\circ = 180^\\circ\$** ✓!',
        mathLinesLaTeX: ['\\text{Interiors: } ${fmt(i1)}^\\circ + ${fmt(i2)}^\\circ + ${fmt(i3)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark'],
      ));

      final double base = 4.2;
      final double leftLen = base * math.sin(_degToRad(i2)) / math.sin(_degToRad(i3));
      final double px = leftLen * math.cos(_degToRad(i1));
      final double py = leftLen * math.sin(_degToRad(i1));

      final String hTex = '\\textbf{3 Exterior Angles of a Triangle: } ${fmt(e1)}^\\circ + ${fmt(e2)}^\\circ + e_3 = 360^\\circ';
      return ElemTheoremResult(
        theoremMode: 2,
        variant: 3,
        ruleRecallTitle: 'Exterior Angles of Any Triangle Always Sum to 360°',
        ruleRecallBody: 'Walking cyclically around all 3 vertices of ANY triangle turns a full **\$360^\\circ\$**!',
        finalAnswersLaTeX: {
          '3rd Exterior Angle': '\\mathbf{${fmt(e3)}^\\circ}',
          'All 3 Exterior ∠s': '${fmt(e1)}^\\circ, \\; ${fmt(e2)}^\\circ, \\; \\mathbf{${fmt(e3)}^\\circ}',
          'All 3 Interior ∠s': '${fmt(i1)}^\\circ, \\; ${fmt(i2)}^\\circ, \\; ${fmt(i3)}^\\circ',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\mathbf{e_3 = ${fmt(e3)}^\\circ}',
        ]),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            const ElemGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            ElemGeomPoint(x: base, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
            ElemGeomPoint(x: px, y: py, label: 'C', stepIndex: 1, labelDx: 0, labelDy: -16),
          ],
          lines: [
            ElemGeomLine(x1: -1.5, y1: 0, x2: base + 1.5, y2: 0, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, arrowEnd: true),
            ElemGeomLine(x1: 0, y1: 0, x2: base, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: 0, y1: 0, x2: px, y2: py, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: base, y1: 0, x2: px, y2: py, stepIndex: 1, role: ElemLayerRole.baseShape),
          ],
          arcs: [
            ElemGeomArc(cx: 0, cy: 0, radius: 0.78, startAngleRad: _degToRad(i1), sweepAngleRad: math.pi - _degToRad(i1), stepIndex: 1, role: ElemLayerRole.highlightShape, label: 'e₁=${fmt(e1)}°'),
            ElemGeomArc(cx: base, cy: 0, radius: 0.78, startAngleRad: 0, sweepAngleRad: math.pi - _degToRad(i2), stepIndex: 1, role: ElemLayerRole.highlightShape, label: 'e₂=${fmt(e2)}°'),
            ElemGeomArc(cx: px, cy: py, radius: 0.80, startAngleRad: math.atan2(-py, -px), sweepAngleRad: math.atan2(-py, base - px) - math.atan2(-py, -px), stepIndex: 2, role: ElemLayerRole.targetResult, label: 'i₃=${fmt(i3)}°'),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'e_3 = 360^\\circ - ${fmt(e1 + e2)}^\\circ = ${fmt(e3)}^\\circ',
          card1Title: 'Given Ext Sum',
          card1LaTeX: '${fmt(e1 + e2)}^\\circ',
          card2Title: '3rd Exterior',
          card2LaTeX: '\\mathbf{${fmt(e3)}^\\circ}',
          card3Title: '360° Check',
          card3LaTeX: '360^\\circ \\; \\checkmark',
          bottomSummaryLaTeX: 'e_3 = \\mathbf{${fmt(e3)}^\\circ} \\quad (\\text{Interiors: } ${fmt(i1)}^\\circ, ${fmt(i2)}^\\circ, ${fmt(i3)}^\\circ)',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 3: SPECIAL TRIANGLE ANGLE PUZZLES (Example 3, Ex. 13.1 #6, #10)
  // ===========================================================================
  static ElemTheoremResult _solveSpecialAnglePuzzles({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final List<ElemTheoremStep> steps = [];

    if (variant == 0) {
      // Concave Boomerang / Arrowhead XYCZ (Example 3: ∠Y=90°, ∠YXC=33°, ∠YZC=22° -> m=145°)
      final double angY = _parsePos(p1Raw, 'Outer Corner ∠Y (°)');
      final double angX = _parsePos(p2Raw, 'Top Tip ∠YXC (°)');
      final double angZ = _parsePos(p3Raw, 'Right Tip ∠YZC (°)');
      final double m = angY + angX + angZ;
      if (m >= 180.0 - 1e-6) {
        throw FormatException(
          'The sum ∠Y + ∠YXC + ∠YZC = ${fmt(m)}° must be strictly less than 180° for an interior concave arrowhead angle m!',
        );
      }

      // Draw crisp arrowhead matching Fig. 13.12 (Y at origin, X straight up, Z along +x if 90°)
      const double yx = 0.0, yy = 0.0;
      const double xx = 0.0, xy = 3.8;
      final double zRad = _degToRad(90.0 - angY);
      final double zx = 4.6 * math.cos(zRad);
      final double zy = 4.6 * math.sin(zRad);
      // Place C cleanly inside △XYZ
      final double cx = zx * 0.34;
      final double cy = xy * 0.30 + zy * 0.25;

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Auxiliary Chord Construction',
        title: 'Step 1: Join Point \$X\$ to Point \$Z\$ & Label the Split Angles \$a\$ and \$b\$!',
        description:
        '• **Why draw dashed chord \$\\overline{XZ}\$?** The boomerang shape **\$XYCZ\$** is NOT a single triangle yet — joining **\$X\$** to **\$Z\$** creates **TWO clean triangles**: outer **\$\\triangle XYZ\$** and inner **\$\\triangle XCZ\$**!\n'
            '• Let the small angles created inside **\$\\triangle XCZ\$** be **\$a\$** (at \$X\$) and **\$b\$** (at \$Z\$), so the full angles of outer **\$\\triangle XYZ\$** become **\$\\hat{X} = ${fmt(angX)}^\\circ + a\$** and **\$\\hat{Z} = ${fmt(angZ)}^\\circ + b\$**!',
        mathLinesLaTeX: ['\\text{Construction: Join } \\overline{XZ}, \\quad \\hat{X} = ${fmt(angX)}^\\circ + a, \\quad \\hat{Z} = ${fmt(angZ)}^\\circ + b'],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 1 on Outer △XYZ',
        title: 'Step 2: Apply Theorem 1 to Outer Triangle \$\\triangle XYZ\$ → Equation (i)',
        description: '• Sum all 3 angles of large **\$\\triangle XYZ\$** to **\$180^\\circ\$**:',
        mathLinesLaTeX: [
          '\\hat{X} + \\hat{Y} + \\hat{Z} = 180^\\circ',
          '${fmt(angX)}^\\circ + a + ${fmt(angY)}^\\circ + ${fmt(angZ)}^\\circ + b = 180^\\circ \\qquad \\dots (\\text{i})',
        ],
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Theorem 1 on Inner △XCZ',
        title: 'Step 3: Apply Theorem 1 to Inner Triangle \$\\triangle XCZ\$ → Equation (ii)',
        description: '• Now sum all 3 angles of inner **\$\\triangle XCZ\$** to **\$180^\\circ\$**:',
        mathLinesLaTeX: ['a + b + m = 180^\\circ \\qquad \\dots (\\text{ii})'],
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 4,
        ruleUsed: 'Equate & Cancel a and b Explicitly!',
        title: 'Step 4: Equate (i) & (ii) — Watch \$a - a = 0\$ and \$b - b = 0\$ Cancel Cleanly!',
        description:
        '• Since BOTH Equation (i) and Equation (ii) equal **\$180^\\circ\$**, set them equal to each other!\n'
            '• Subtract **\$a\$** and **\$b\$** from both sides — they cancel out completely (**\$a - a = 0\$**, **\$b - b = 0\$**), leaving **\$m\$** all alone!\n'
            '• **Boomerang Shortcut Check:** **\$m = ${fmt(angX)}^\\circ + ${fmt(angY)}^\\circ + ${fmt(angZ)}^\\circ = \\mathbf{${fmt(m)}^\\circ}\$** ✓!',
        mathLinesLaTeX: [
          '${fmt(angX)}^\\circ + a + ${fmt(angY)}^\\circ + ${fmt(angZ)}^\\circ + b = a + b + m',
          '${fmt(angX)}^\\circ + (a - a) + ${fmt(angY)}^\\circ + ${fmt(angZ)}^\\circ + (b - b) = m',
          '\\therefore \\; m = ${fmt(angX)}^\\circ + ${fmt(angY)}^\\circ + ${fmt(angZ)}^\\circ = \\mathbf{${fmt(m)}^\\circ}',
        ],
      ));

      final double angCX = math.atan2(xy - cy, xx - cx);
      final double angCZ = math.atan2(zy - cy, zx - cx);
      double sweepM = angCX - angCZ;
      if (sweepM < 0) sweepM += 2 * math.pi;

      final String hTex = '\\textbf{Boomerang / Arrowhead Puzzle: } m = ${fmt(angX)}^\\circ + ${fmt(angY)}^\\circ + ${fmt(angZ)}^\\circ';
      return ElemTheoremResult(
        theoremMode: 3,
        variant: 0,
        ruleRecallTitle: 'Boomerang (Arrowhead) Theorem — Auxiliary Chord Proof',
        ruleRecallBody:
        'Joining the two sharp tips with dashed chord **\$\\overline{XZ}\$** turns the arrowhead into two overlapping triangles whose extra angles **\$a\$** and **\$b\$** cancel out cleanly!',
        finalAnswersLaTeX: {
          'Angle m': '\\mathbf{${fmt(m)}^\\circ}',
          'Reflex Partner': '${fmt(360 - m)}^\\circ',
          'Boomerang Check': '${fmt(angX)}^\\circ + ${fmt(angY)}^\\circ + ${fmt(angZ)}^\\circ = ${fmt(m)}^\\circ \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\mathbf{m = ${fmt(m)}^\\circ}',
        ]),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            const ElemGeomPoint(x: yx, y: yy, label: 'Y', stepIndex: 1, labelDx: -14, labelDy: 14),
            const ElemGeomPoint(x: xx, y: xy, label: 'X', stepIndex: 1, labelDx: -12, labelDy: -12),
            ElemGeomPoint(x: zx, y: zy, label: 'Z', stepIndex: 1, labelDx: 14, labelDy: 14),
            ElemGeomPoint(x: cx, y: cy, label: 'C', stepIndex: 1, labelDx: -12, labelDy: 14, isHighlight: true),
          ],
          lines: [
            const ElemGeomLine(x1: yx, y1: yy, x2: xx, y2: xy, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: yx, y1: yy, x2: zx, y2: zy, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: xx, y1: xy, x2: cx, y2: cy, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: cx, y1: cy, x2: zx, y2: zy, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: xx, y1: xy, x2: zx, y2: zy, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: const [1, 2, 3]),
          ],
          arcs: [
            ElemGeomArc(cx: cx, cy: cy, radius: 0.72, startAngleRad: angCZ, sweepAngleRad: sweepM, stepIndex: 3, role: ElemLayerRole.targetResult, label: 'm=${fmt(m)}°', activeOnSteps: const [3, 4]),
          ],
          rightAngles: (angY - 90.0).abs() < 0.1
              ? [const ElemGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.45, stepIndex: 1)]
              : const [],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'a \\text{ and } b \\text{ cancel out } \\implies m = ${fmt(m)}^\\circ',
          card1Title: 'Outer ∠Y',
          card1LaTeX: '${fmt(angY)}^\\circ',
          card2Title: 'Tip Angles',
          card2LaTeX: '${fmt(angX)}^\\circ, \\; ${fmt(angZ)}^\\circ',
          card3Title: 'Solved m',
          card3LaTeX: '\\mathbf{${fmt(m)}^\\circ}',
          bottomSummaryLaTeX: 'm = ${fmt(angX)}^\\circ + ${fmt(angY)}^\\circ + ${fmt(angZ)}^\\circ = \\mathbf{${fmt(m)}^\\circ}',
        ),
      );
    } else if (variant == 1) {
      // Split Triangle (Ex. 13.1 #6: Fig. 13.15 — 70°, 50°, 28° -> y = 120°, z = 32°!)
      final double baseL = _parsePos(p1Raw, 'Left Base Angle (°)');
      final double apexL = _parsePos(p2Raw, 'Left Apex Angle (°)');
      final double baseR = _parsePos(p3Raw, 'Right Base Angle (°)');
      final double y = baseL + apexL;
      final double innerMid = 180.0 - y;
      final double z = 180.0 - (y + baseR);
      if (innerMid <= 0 || z <= 0) {
        throw FormatException('Impossible Split Triangle! Ensure Left Base + Left Apex + Right Base < 180° (currently ${fmt(y + baseR)}°).');
      }

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 2 (Exterior Angle Shortcut!)',
        title: 'Step 1: Find \$y\$ Immediately as the Exterior Angle of the Left Sub-Triangle!',
        description:
        '• Look at the left sub-triangle with base angle **\$${fmt(baseL)}^\\circ\$** and apex angle **\$${fmt(apexL)}^\\circ\$**.\n'
            '• Angle **\$y\$** sits right outside it on the extended base, so by **Theorem 2**: **\$y = ${fmt(baseL)}^\\circ + ${fmt(apexL)}^\\circ = ${fmt(y)}^\\circ\$**!\n'
            '• *(Alternative check: inner middle angle = \$180^\\circ - (${fmt(baseL)}^\\circ + ${fmt(apexL)}^\\circ) = ${fmt(innerMid)}^\\circ\$, then straight line \$y = 180^\\circ - ${fmt(innerMid)}^\\circ = ${fmt(y)}^\\circ\$ ✓!)*',
        mathLinesLaTeX: ['y = ${fmt(baseL)}^\\circ + ${fmt(apexL)}^\\circ = \\mathbf{${fmt(y)}^\\circ}'],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 1 on Right Sub-Triangle',
        title: 'Step 2: Apply Theorem 1 to the Right Sub-Triangle to Find \$z\$!',
        description:
        '• Now inside the right sub-triangle, we know **\$y = ${fmt(y)}^\\circ\$** and **\$${fmt(baseR)}^\\circ\$**:\n'
            '• **\$z = 180^\\circ - (${fmt(y)}^\\circ + ${fmt(baseR)}^\\circ) = 180^\\circ - ${fmt(y + baseR)}^\\circ = ${fmt(z)}^\\circ\$**!',
        mathLinesLaTeX: [
          'z + ${fmt(y)}^\\circ + ${fmt(baseR)}^\\circ = 180^\\circ',
          'z = 180^\\circ - ${fmt(y + baseR)}^\\circ = \\mathbf{${fmt(z)}^\\circ}',
        ],
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Full Outer Triangle Verification',
        title: 'Step 3: Double-Check the Whole Outer Triangle Adds Up to \$180^\\circ\$!',
        description:
        '• Full apex angle = **\$${fmt(apexL)}^\\circ + ${fmt(z)}^\\circ = ${fmt(apexL + z)}^\\circ\$**.\n'
            '• Outer triangle check: **\$${fmt(baseL)}^\\circ + ${fmt(apexL + z)}^\\circ + ${fmt(baseR)}^\\circ = 180^\\circ\$** ✓!',
        mathLinesLaTeX: ['${fmt(baseL)}^\\circ + (${fmt(apexL)}^\\circ + ${fmt(z)}^\\circ) + ${fmt(baseR)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark'],
      ));

      // Draw true geometry
      const double h = 3.2;
      final double ax = h / math.tan(_degToRad(baseL));
      final double dx = ax + h / math.tan(_degToRad(innerMid));
      final double cx = ax + h / math.tan(_degToRad(baseR));

      final String hTex = '\\textbf{Split Triangle Puzzle: } y = ${fmt(y)}^\\circ, \\; z = ${fmt(z)}^\\circ';
      return ElemTheoremResult(
        theoremMode: 3,
        variant: 1,
        ruleRecallTitle: 'Split-Triangle Chain (Theorem 2 → Theorem 1)',
        ruleRecallBody: 'Solve the left sub-triangle first to find shared exterior angle **\$y\$**, then step directly into the right sub-triangle to unlock **\$z\$**!',
        finalAnswersLaTeX: {
          'Angle y': '\\mathbf{${fmt(y)}^\\circ}',
          'Angle z': '\\mathbf{${fmt(z)}^\\circ}',
          'Outer Δ Check': '${fmt(baseL)}^\\circ + ${fmt(apexL + z)}^\\circ + ${fmt(baseR)}^\\circ = 180^\\circ \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\mathbf{y = ${fmt(y)}^\\circ}, \\quad \\mathbf{z = ${fmt(z)}^\\circ}',
        ]),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            const ElemGeomPoint(x: 0, y: 0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
            ElemGeomPoint(x: dx, y: 0, label: 'D', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            ElemGeomPoint(x: cx, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            ElemGeomPoint(x: ax, y: h, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
          ],
          lines: [
            ElemGeomLine(x1: 0, y1: 0, x2: cx, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: 0, y1: 0, x2: ax, y2: h, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: ax, y1: h, x2: cx, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: ax, y1: h, x2: dx, y2: 0, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, activeOnSteps: const [1, 2]),
          ],
          arcs: [
            ElemGeomArc(cx: 0, cy: 0, radius: 0.72, startAngleRad: 0, sweepAngleRad: _degToRad(baseL), stepIndex: 1, role: ElemLayerRole.highlightShape, label: '${fmt(baseL)}°'),
            ElemGeomArc(cx: dx, cy: 0, radius: 0.78, startAngleRad: 0, sweepAngleRad: _degToRad(y), stepIndex: 1, role: ElemLayerRole.targetResult, label: 'y=${fmt(y)}°', activeOnSteps: const [1, 2]),
            ElemGeomArc(cx: cx, cy: 0, radius: 0.85, startAngleRad: math.pi - _degToRad(baseR), sweepAngleRad: _degToRad(baseR), stepIndex: 2, role: ElemLayerRole.highlightShape, label: '${fmt(baseR)}°'),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'y = ${fmt(baseL)}^\\circ + ${fmt(apexL)}^\\circ = ${fmt(y)}^\\circ, \\; z = ${fmt(z)}^\\circ',
          card1Title: 'Angle y',
          card1LaTeX: '\\mathbf{${fmt(y)}^\\circ}',
          card2Title: 'Angle z',
          card2LaTeX: '\\mathbf{${fmt(z)}^\\circ}',
          card3Title: 'Check Sum',
          card3LaTeX: '180^\\circ \\; \\checkmark',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{y = ${fmt(y)}^\\circ}, \\quad \\mathbf{z = ${fmt(z)}^\\circ}',
        ),
      );
    } else {
      // Variant 2: Interior Angle Bisectors (Ex. 13.1 #10: Fig. 13.18 — ∠P = 76° -> ∠QSR = 128°!)
      final double angP = _parsePos(p1Raw, 'Apex Angle ∠P (°)');
      if (angP >= 180.0 - 1e-6) {
        throw const FormatException('Apex angle ∠P must be strictly between 0° and 180°.');
      }
      final double sumQR = 180.0 - angP;
      final double halfSum = sumQR / 2.0;
      final double qsr = 180.0 - halfSum;

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 1 on Outer △PQR',
        title: 'Step 1: Find the Combined Sum \$\\hat{Q} + \\hat{R}\$ in Outer \$\\triangle PQR\$',
        description:
        '• Even though we do NOT know **\$\\hat{Q}\$** and **\$\\hat{R}\$** individually, Theorem 1 gives their exact **combined sum**:\n'
            '• **\$\\hat{Q} + \\hat{R} = 180^\\circ - ${fmt(angP)}^\\circ = ${fmt(sumQR)}^\\circ\$**!',
        mathLinesLaTeX: [
          '\\hat{P} + \\hat{Q} + \\hat{R} = 180^\\circ',
          '\\hat{Q} + \\hat{R} = 180^\\circ - ${fmt(angP)}^\\circ = \\mathbf{${fmt(sumQR)}^\\circ}',
        ],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Angle Bisectors Halve Both Angles',
        title: 'Step 2: Divide Both Sides by 2 to Find \$\\hat{SQR} + \\hat{SRQ}\$!',
        description:
        '• Since **\$\\overline{QS}\$** bisects **\$\\hat{Q}\$** and **\$\\overline{RS}\$** bisects **\$\\hat{R}\$**, the two base angles of inner **\$\\triangle QSR\$** are **\$\\frac{1}{2}\\hat{Q}\$** and **\$\\frac{1}{2}\\hat{R}\$**!\n'
            '• Add them together: **\$\\frac{1}{2}\\hat{Q} + \\frac{1}{2}\\hat{R} = \\frac{1}{2}(\\hat{Q} + \\hat{R}) = \\frac{${fmt(sumQR)}^\\circ}{2} = ${fmt(halfSum)}^\\circ\$**!',
        mathLinesLaTeX: [
          '\\hat{SQR} + \\hat{SRQ} = \\frac{1}{2}(\\hat{Q} + \\hat{R}) = \\frac{${fmt(sumQR)}^\\circ}{2} = \\mathbf{${fmt(halfSum)}^\\circ}',
        ],
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Theorem 1 on Inner △QSR',
        title: 'Step 3: Apply Theorem 1 to Inner \$\\triangle QSR\$ to Unlock \$\\hat{QSR}\$!',
        description:
        '• Inside **\$\\triangle QSR\$**: **\$\\hat{QSR} = 180^\\circ - (\\hat{SQR} + \\hat{SRQ}) = 180^\\circ - ${fmt(halfSum)}^\\circ = ${fmt(qsr)}^\\circ\$**!\n'
            '• **Master Formula Check:** **\$90^\\circ + \\frac{1}{2}\\hat{P} = 90^\\circ + ${fmt(angP / 2)}^\\circ = \\mathbf{${fmt(qsr)}^\\circ}\$** ✓!',
        mathLinesLaTeX: [
          '\\hat{QSR} = 180^\\circ - ${fmt(halfSum)}^\\circ = \\mathbf{${fmt(qsr)}^\\circ}',
          '\\text{Shortcut Check: } 90^\\circ + \\frac{${fmt(angP)}^\\circ}{2} = \\mathbf{${fmt(qsr)}^\\circ} \\; \\checkmark',
        ],
      ));

      // Draw symmetric clean △PQR with bisectors meeting at incenter S
      const double base = 4.8;
      final double baseAng = (180.0 - angP) / 2.0;
      final double hP = (base / 2.0) * math.tan(_degToRad(baseAng));
      final double hS = (base / 2.0) * math.tan(_degToRad(baseAng / 2.0));
      final double angSQ = math.atan2(-hS, -base / 2.0);
      final double angSR = math.atan2(-hS, base / 2.0);

      final String hTex = '\\textbf{Interior Angle Bisectors: } \\hat{P} = ${fmt(angP)}^\\circ \\implies \\hat{QSR} = ${fmt(qsr)}^\\circ';
      return ElemTheoremResult(
        theoremMode: 3,
        variant: 2,
        ruleRecallTitle: 'Clever Combined-Sum Trick (No Need for Individual ∠Q or ∠R!)',
        ruleRecallBody:
        'You never need **\$\\hat{Q}\$** or **\$\\hat{R}\$** separately — find their sum **\$(\\hat{Q}+\\hat{R})\$**, halve it for the bisectors, and subtract from **\$180^\\circ\$**!',
        finalAnswersLaTeX: {
          '∠Q + ∠R': '${fmt(sumQR)}^\\circ',
          '½(∠Q + ∠R)': '${fmt(halfSum)}^\\circ',
          'Solved ∠QSR': '\\mathbf{${fmt(qsr)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\mathbf{\\hat{QSR} = ${fmt(qsr)}^\\circ}',
        ]),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            const ElemGeomPoint(x: 0, y: 0, label: 'Q', stepIndex: 1, labelDx: -14, labelDy: 14),
            const ElemGeomPoint(x: base, y: 0, label: 'R', stepIndex: 1, labelDx: 14, labelDy: 14),
            ElemGeomPoint(x: base / 2, y: hP, label: 'P', stepIndex: 1, labelDx: 0, labelDy: -16),
            ElemGeomPoint(x: base / 2, y: hS, label: 'S', stepIndex: 2, labelDx: 0, labelDy: -16, isHighlight: true),
          ],
          lines: [
            const ElemGeomLine(x1: 0, y1: 0, x2: base, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: 0, y1: 0, x2: base / 2, y2: hP, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: base, y1: 0, x2: base / 2, y2: hP, stepIndex: 1, role: ElemLayerRole.baseShape),
            ElemGeomLine(x1: 0, y1: 0, x2: base / 2, y2: hS, stepIndex: 2, role: ElemLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: const [2, 3]),
            ElemGeomLine(x1: base, y1: 0, x2: base / 2, y2: hS, stepIndex: 2, role: ElemLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: const [2, 3]),
          ],
          arcs: [
            ElemGeomArc(cx: base / 2, cy: hS, radius: 0.72, startAngleRad: angSQ, sweepAngleRad: angSR - angSQ, stepIndex: 3, role: ElemLayerRole.targetResult, label: '∠QSR=${fmt(qsr)}°', activeOnSteps: const [3]),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\hat{QSR} = 90^\\circ + \\frac{1}{2}\\hat{P} = ${fmt(qsr)}^\\circ',
          card1Title: '∠Q + ∠R',
          card1LaTeX: '${fmt(sumQR)}^\\circ',
          card2Title: '½(∠Q + ∠R)',
          card2LaTeX: '${fmt(halfSum)}^\\circ',
          card3Title: 'Solved ∠QSR',
          card3LaTeX: '\\mathbf{${fmt(qsr)}^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\hat{QSR} = ${fmt(qsr)}^\\circ}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 4: PYTHAGORAS CORE & ALGEBRAIC PROOFS (Example 6, Ex. 13.3 #8)
  // ===========================================================================
  static ElemTheoremResult _solvePythagorasCore({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final List<ElemTheoremStep> steps = [];

    if (variant == 0) {
      // Find Missing Side of a Right Triangle (leave any ONE of a, b, c blank!)
      final bool ha = p1Raw.trim().isNotEmpty;
      final bool hb = p2Raw.trim().isNotEmpty;
      final bool hc = p3Raw.trim().isNotEmpty;
      if ((ha ? 1 : 0) + (hb ? 1 : 0) + (hc ? 1 : 0) != 2) {
        throw const FormatException('Please enter ANY 2 sides (leave the 1 unknown side completely blank!).');
      }

      late double a, b, c;
      late double targetSq;
      late String targetName;
      late String surdTex;

      if (!hc) {
        a = _parsePos(p1Raw, 'Leg a');
        b = _parsePos(p2Raw, 'Leg b');
        targetSq = a * a + b * b;
        c = math.sqrt(targetSq);
        targetName = 'Hypotenuse c';
        surdTex = _exactSqrtLaTeX(targetSq);

        steps.add(ElemTheoremStep(
          stepNumber: 1,
          ruleUsed: "Theorem 3 (Pythagoras' Theorem)",
          title: 'Step 1: Identify Hypotenuse \$c\$ (Opposite \$90^\\circ\$) & Write Pythagoras Formula',
          description: '• Because **\$c\$** sits directly opposite the **\$90^\\circ\$** corner, it is the **hypotenuse** (longest side): **\$c^2 = a^2 + b^2\$**.',
          mathLinesLaTeX: ['c^2 = a^2 + b^2 = ${fmt(a)}^2 + ${fmt(b)}^2'],
          isRuleRecall: true,
        ));
        steps.add(ElemTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Square & Add',
          title: 'Step 2: Square Both Legs Separately & Add Them Together',
          description: '• **\$${fmt(a)}^2 = ${fmt(a * a)}\$** and **\$${fmt(b)}^2 = ${fmt(b * b)}\$**.\n• Adding gives **\$c^2 = ${fmt(a * a)} + ${fmt(b * b)} = ${fmt(targetSq)}\$**!',
          mathLinesLaTeX: ['c^2 = ${fmt(a * a)} + ${fmt(b * b)} = \\mathbf{${fmt(targetSq)}}'],
        ));
        steps.add(ElemTheoremStep(
          stepNumber: 3,
          ruleUsed: 'Take Square Root',
          title: 'Step 3: Take the Positive Square Root to Find \$c\$!',
          description: '• **\$c = \\sqrt{${fmt(targetSq)}} = $surdTex \\approx \\mathbf{${fmt(c)}}\$**!',
          mathLinesLaTeX: ['c = \\sqrt{${fmt(targetSq)}} = \\mathbf{$surdTex} \\approx \\mathbf{${fmt(c)}}'],
        ));
      } else {
        c = _parsePos(p3Raw, 'Hypotenuse c');
        final double knownLeg = ha ? _parsePos(p1Raw, 'Leg a') : _parsePos(p2Raw, 'Leg b');
        if (knownLeg >= c) {
          throw FormatException('Impossible Right Triangle! Hypotenuse (${fmt(c)}) MUST be strictly longer than leg (${fmt(knownLeg)}).');
        }
        targetSq = c * c - knownLeg * knownLeg;
        final double missingLeg = math.sqrt(targetSq);
        if (!ha) {
          a = missingLeg;
          b = knownLeg;
          targetName = 'Leg a';
        } else {
          a = knownLeg;
          b = missingLeg;
          targetName = 'Leg b';
        }
        surdTex = _exactSqrtLaTeX(targetSq);
        final String mSym = !ha ? 'a' : 'b';

        steps.add(ElemTheoremStep(
          stepNumber: 1,
          ruleUsed: "Theorem 3 (Pythagoras' Theorem)",
          title: 'Step 1: Rearrange Pythagoras to Subtract the Known Leg Squared From \$c^2\$!',
          description: '• Since we are finding a **shorter leg** (**\$$mSym\$**), **SUBTRACT** instead of adding: **\$$mSym^2 = c^2 - ${fmt(knownLeg)}^2\$**!',
          mathLinesLaTeX: ['$mSym^2 = ${fmt(c)}^2 - ${fmt(knownLeg)}^2'],
          isRuleRecall: true,
        ));
        steps.add(ElemTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Square & Subtract',
          title: 'Step 2: Compute Both Squares & Subtract Cleanly',
          description: '• **\$${fmt(c)}^2 = ${fmt(c * c)}\$** and **\$${fmt(knownLeg)}^2 = ${fmt(knownLeg * knownLeg)}\$**.\n• Subtract: **\$$mSym^2 = ${fmt(c * c)} - ${fmt(knownLeg * knownLeg)} = ${fmt(targetSq)}\$**!',
          mathLinesLaTeX: ['$mSym^2 = ${fmt(c * c)} - ${fmt(knownLeg * knownLeg)} = \\mathbf{${fmt(targetSq)}}'],
        ));
        steps.add(ElemTheoremStep(
          stepNumber: 3,
          ruleUsed: 'Take Square Root',
          title: 'Step 3: Take the Positive Square Root to Find \$$mSym\$!',
          description: '• **\$$mSym = \\sqrt{${fmt(targetSq)}} = $surdTex \\approx \\mathbf{${fmt(missingLeg)}}\$**!',
          mathLinesLaTeX: ['$mSym = \\sqrt{${fmt(targetSq)}} = \\mathbf{$surdTex} \\approx \\mathbf{${fmt(missingLeg)}}'],
        ));
      }

      final String hTex = '\\textbf{Pythagoras Core Solver: } a^2 + b^2 = c^2';
      return ElemTheoremResult(
        theoremMode: 4,
        variant: 0,
        ruleRecallTitle: "Pythagoras' Theorem: Hypotenuse² = Leg₁² + Leg₂²",
        ruleRecallBody: 'Finding the **hypotenuse** → **ADD** squares; finding a **shorter leg** → **SUBTRACT** squares!',
        finalAnswersLaTeX: {
          targetName: '\\mathbf{$surdTex \\approx ${fmt(math.sqrt(targetSq))}}',
          'Exact Check': '${fmt(a)}^2 + ${fmt(b)}^2 = ${fmt(c)}^2 \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\mathbf{\\text{$targetName} = $surdTex \\approx ${fmt(math.sqrt(targetSq))}}',
        ]),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            const ElemGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            ElemGeomPoint(x: b, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
            ElemGeomPoint(x: 0, y: a, label: 'C', stepIndex: 1, labelDx: -14, labelDy: -12),
          ],
          lines: [
            ElemGeomLine(x1: 0, y1: 0, x2: b, y2: 0, stepIndex: 1, role: !hb ? ElemLayerRole.targetResult : ElemLayerRole.baseShape, midLabel: 'b = ${fmt(b)}', labelOffsetY: 16),
            ElemGeomLine(x1: 0, y1: 0, x2: 0, y2: a, stepIndex: 1, role: !ha ? ElemLayerRole.targetResult : ElemLayerRole.baseShape, midLabel: 'a = ${fmt(a)}'),
            ElemGeomLine(x1: 0, y1: a, x2: b, y2: 0, stepIndex: 1, role: !hc ? ElemLayerRole.targetResult : ElemLayerRole.baseShape, midLabel: 'c = ${fmt(c)}'),
          ],
          rightAngles: [
            ElemGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(a, b) * 0.16, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '${fmt(a)}^2 + ${fmt(b)}^2 = ${fmt(c * c)} = ${fmt(c)}^2',
          card1Title: 'Legs (a, b)',
          card1LaTeX: '${fmt(a)}, \\; ${fmt(b)}',
          card2Title: 'Hypotenuse c',
          card2LaTeX: '\\mathbf{${fmt(c)}}',
          card3Title: 'Exact Surd',
          card3LaTeX: '\\mathbf{$surdTex}',
          bottomSummaryLaTeX: '\\text{$targetName} = \\mathbf{$surdTex \\approx ${fmt(math.sqrt(targetSq))}}',
        ),
      );
    } else if (variant == 1) {
      // Algebraic Ratio Proof (Example 6: |AB| = k|AC| -> |BC|² = (1 + k²)|AC|²)
      final double k = _parsePos(p1Raw, 'Ratio Multiplier k (for |AB| = k|AC|)');
      final double kSq = k * k;
      final double totalCoeff = 1.0 + kSq;

      final proof = ElemFormalProof(
        theoremTitle: 'Pythagoras Algebraic Proof (Side Ratio)',
        statementWords: 'In right-angled △ABC (∠A = 90°) with |AB| = ${fmt(k)}|AC|, prove that |BC|² = ${fmt(totalCoeff)}|AC|².',
        givenLaTeX: '\\triangle ABC \\text{ with } \\hat{A} = 90^\\circ \\text{ and } |AB| = ${fmt(k)}|AC|',
        toProveLaTeX: '|BC|^2 = ${fmt(totalCoeff)}|AC|^2',
        constructionText: 'No extra line needed — draw right-angled △ABC clearly with 90° at A.',
        proofRows: [
          const ElemProofRow(statementLaTeX: '|BC|^2 = |AC|^2 + |AB|^2', reasonText: "Pythagoras' Theorem (|BC| is hypotenuse opposite 90° at A)", stepIndex: 1),
          ElemProofRow(statementLaTeX: '|BC|^2 = |AC|^2 + (${fmt(k)}|AC|)^2', reasonText: 'Substitute given |AB| = ${fmt(k)}|AC| inside brackets', stepIndex: 2),
          ElemProofRow(statementLaTeX: '|BC|^2 = |AC|^2 + ${fmt(kSq)}|AC|^2', reasonText: 'Square BOTH factors: (${fmt(k)})² = ${fmt(kSq)} and |AC|²', stepIndex: 3),
          ElemProofRow(statementLaTeX: '\\therefore \\; |BC|^2 = ${fmt(totalCoeff)}|AC|^2', reasonText: 'Combine like terms: 1|AC|² + ${fmt(kSq)}|AC|² = ${fmt(totalCoeff)}|AC|² (Q.E.D.)', stepIndex: 3),
        ],
      );

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: "Pythagoras' Theorem",
        title: 'Step 1: Identify Hypotenuse \$|BC|\$ Opposite \$\\hat{A} = 90^\\circ\$ & Write Pythagoras',
        description: '• Since **\$\\hat{A} = 90^\\circ\$**, side **\$|BC|\$** is the **hypotenuse**!',
        mathLinesLaTeX: ['|BC|^2 = |AC|^2 + |AB|^2'],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Careful Bracket Substitution',
        title: 'Step 2: Substitute \$|AB| = ${fmt(k)}|AC|\$ INSIDE Brackets!',
        description:
        '• **Common Exam Mistake Alert:** NEVER write **\$${fmt(k)}|AC|^2\$** — wrap the ENTIRE expression in brackets **\$(${fmt(k)}|AC|)^2\$** so you remember to square the **\$${fmt(k)}\$** too!',
        mathLinesLaTeX: ['|BC|^2 = |AC|^2 + (${fmt(k)}|AC|)^2'],
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Expand Square & Collect Like Terms',
        title: 'Step 3: Expand \$(${fmt(k)}|AC|)^2 = ${fmt(kSq)}|AC|^2\$ & Add Like Terms!',
        description:
        '• Square BOTH parts inside the bracket: **\$${fmt(k)}^2 = ${fmt(kSq)}\$** and **\$|AC|^2\$**.\n'
            '• Remember **\$|AC|^2 = 1|AC|^2\$**, so **\$1|AC|^2 + ${fmt(kSq)}|AC|^2 = \\mathbf{${fmt(totalCoeff)}|AC|^2}\$** ✓ (Proved)!',
        mathLinesLaTeX: [
          '|BC|^2 = 1|AC|^2 + ${fmt(kSq)}|AC|^2',
          '\\therefore \\; \\mathbf{|BC|^2 = ${fmt(totalCoeff)}|AC|^2} \\quad (\\text{Q.E.D.})',
        ],
      ));

      final double drawH = 2.6;
      final double drawW = (drawH * k).clamp(1.6, 6.2);
      final String hTex = '\\textbf{Algebraic Proof: } |AB|=${fmt(k)}|AC| \\implies |BC|^2=${fmt(totalCoeff)}|AC|^2';
      return ElemTheoremResult(
        theoremMode: 4,
        variant: 1,
        ruleRecallTitle: 'Bracket-Squaring Rule in Geometric Proofs',
        ruleRecallBody: 'Whenever you substitute **\$k|AC|\$** into a squared term, ALWAYS square the number **\$k\$** as well: **\$(k|AC|)^2 = k^2|AC|^2\$**!',
        formalProof: proof,
        finalAnswersLaTeX: {
          'Proved Identity': '\\mathbf{|BC|^2 = ${fmt(totalCoeff)}|AC|^2}',
          'Exact Hypotenuse': '|BC| = ${_exactSqrtLaTeX(totalCoeff)}|AC|',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\mathbf{|BC|^2 = ${fmt(totalCoeff)}|AC|^2} \\quad (\\text{Q.E.D.})',
        ]),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            const ElemGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            ElemGeomPoint(x: drawW, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
            ElemGeomPoint(x: 0, y: drawH, label: 'C', stepIndex: 1, labelDx: -14, labelDy: -12),
          ],
          lines: [
            ElemGeomLine(x1: 0, y1: 0, x2: drawW, y2: 0, stepIndex: 1, role: ElemLayerRole.highlightShape, midLabel: '|AB| = ${fmt(k)}|AC|', labelOffsetY: 16, activeOnSteps: const [2, 3]),
            ElemGeomLine(x1: 0, y1: 0, x2: 0, y2: drawH, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: '|AC|'),
            ElemGeomLine(x1: 0, y1: drawH, x2: drawW, y2: 0, stepIndex: 1, role: ElemLayerRole.targetResult, midLabel: '|BC|', activeOnSteps: const [1, 3]),
          ],
          rightAngles: [const ElemGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.42, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: '(|AC|)^2 + (${fmt(k)}|AC|)^2 = ${fmt(totalCoeff)}|AC|^2',
          card1Title: 'Given Ratio',
          card1LaTeX: '|AB| = ${fmt(k)}|AC|',
          card2Title: 'Expanded |AB|²',
          card2LaTeX: '${fmt(kSq)}|AC|^2',
          card3Title: 'Proved |BC|²',
          card3LaTeX: '\\mathbf{${fmt(totalCoeff)}|AC|^2}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{|BC|^2 = ${fmt(totalCoeff)}|AC|^2} \\; (\\text{Q.E.D.})',
        ),
      );
    } else {
      // Variant 2: Ex. 13.3 #8 — ΔABC right-angled at B, X any point on BC -> Prove |BC|² - |BX|² = |AC|² - |AX|²
      const proof = ElemFormalProof(
        theoremTitle: 'Shared-Side Pythagoras Proof',
        statementWords: '△ABC is right-angled at B and X is any point on side BC. Prove that |BC|² − |BX|² = |AC|² − |AX|².',
        givenLaTeX: '\\triangle ABC \\text{ with } \\hat{B}=90^\\circ, \\; X \\text{ on } \\overline{BC}',
        toProveLaTeX: '|BC|^2 - |BX|^2 = |AC|^2 - |AX|^2',
        constructionText: 'Join A to X to form smaller right-angled △ABX sharing vertical side AB with △ABC.',
        proofRows: [
          ElemProofRow(statementLaTeX: '|AC|^2 = |AB|^2 + |BC|^2 \\implies |AB|^2 = |AC|^2 - |BC|^2', reasonText: "Pythagoras in large right △ABC — isolate shared |AB|² (Eq. i)", stepIndex: 2),
          ElemProofRow(statementLaTeX: '|AX|^2 = |AB|^2 + |BX|^2 \\implies |AB|^2 = |AX|^2 - |BX|^2', reasonText: "Pythagoras in small right △ABX — isolate shared |AB|² (Eq. ii)", stepIndex: 3),
          ElemProofRow(statementLaTeX: '|AC|^2 - |BC|^2 = |AX|^2 - |BX|^2', reasonText: 'Equate Equations (i) and (ii) (both equal |AB|²)', stepIndex: 4),
          ElemProofRow(statementLaTeX: '\\therefore \\; |BC|^2 - |BX|^2 = |AC|^2 - |AX|^2', reasonText: 'Rearrange terms cleanly across the equals sign! Q.E.D.', stepIndex: 4),
        ],
      );

      steps.add(const ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Spot the Shared Side (|AB|)',
        title: 'Step 1: Join \$A\$ to \$X\$ & Spot Shared Side \$|AB|\$ in Both Right Triangles!',
        description: '• Notice BOTH **\$\\triangle ABC\$** and **\$\\triangle ABX\$** have a **\$90^\\circ\$** corner at **\$B\$** and share vertical leg **\$|AB|\$**!',
        mathLinesLaTeX: ['\\text{Shared Leg: } |AB| \\text{ in } \\triangle ABC \\text{ and } \\triangle ABX'],
        isRuleRecall: true,
      ));
      steps.add(const ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Pythagoras in Large △ABC',
        title: 'Step 2: Isolate \$|AB|^2\$ in Large \$\\triangle ABC\$ → Equation (i)',
        description: '• From **\$|AC|^2 = |AB|^2 + |BC|^2\$**, subtract **\$|BC|^2\$** from both sides:',
        mathLinesLaTeX: ['|AB|^2 = |AC|^2 - |BC|^2 \\qquad \\dots (\\text{i})'],
      ));
      steps.add(const ElemTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Pythagoras in Small △ABX',
        title: 'Step 3: Isolate \$|AB|^2\$ in Small \$\\triangle ABX\$ → Equation (ii)',
        description: '• From **\$|AX|^2 = |AB|^2 + |BX|^2\$**, subtract **\$|BX|^2\$** from both sides:',
        mathLinesLaTeX: ['|AB|^2 = |AX|^2 - |BX|^2 \\qquad \\dots (\\text{ii})'],
      ));
      steps.add(const ElemTheoremStep(
        stepNumber: 4,
        ruleUsed: 'Equate & Rearrange (Q.E.D.)',
        title: 'Step 4: Equate (i) & (ii) and Move Terms to Match the Target Identity!',
        description:
        '• Setting **\$|AC|^2 - |BC|^2 = |AX|^2 - |BX|^2\$**, move **\$-|AX|^2\$** left and **\$+|BC|^2\$** right:\n'
            '• **\$|AC|^2 - |AX|^2 = |BC|^2 - |BX|^2\$** ✓ (Q.E.D.)!',
        mathLinesLaTeX: [
          '|AC|^2 - |BC|^2 = |AX|^2 - |BX|^2',
          '\\therefore \\; \\mathbf{|BC|^2 - |BX|^2 = |AC|^2 - |AX|^2} \\quad (\\text{Q.E.D.})',
        ],
      ));

      const String hTex = '\\textbf{Shared-Side Proof: } |BC|^2 - |BX|^2 = |AC|^2 - |AX|^2';
      return ElemTheoremResult(
        theoremMode: 4,
        variant: 2,
        ruleRecallTitle: 'Shared-Side Elimination Proof Technique',
        ruleRecallBody: 'When a side (**\$|AB|\$**) does NOT appear in the final proof target, isolate **\$|AB|^2\$** in BOTH right triangles and equate them to eliminate it cleanly!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Eliminated Side': '|AB|^2',
          'Proved Identity': '\\mathbf{|BC|^2 - |BX|^2 = |AC|^2 - |AX|^2}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const [
          '\\therefore \\; \\mathbf{|BC|^2 - |BX|^2 = |AC|^2 - |AX|^2} \\quad (\\text{Q.E.D.})',
        ]),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: const [
            ElemGeomPoint(x: 0, y: 0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
            ElemGeomPoint(x: 2.3, y: 0, label: 'X', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            ElemGeomPoint(x: 4.8, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            ElemGeomPoint(x: 0, y: 3.1, label: 'A', stepIndex: 1, labelDx: -14, labelDy: -12),
          ],
          lines: const [
            ElemGeomLine(x1: 0, y1: 0, x2: 0, y2: 3.1, stepIndex: 1, role: ElemLayerRole.highlightShape, midLabel: 'Shared |AB|', activeOnSteps: [1, 2, 3]),
            ElemGeomLine(x1: 0, y1: 0, x2: 4.8, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: '|BC|', labelOffsetY: 16),
            ElemGeomLine(x1: 0, y1: 3.1, x2: 4.8, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: '|AC|', activeOnSteps: [2]),
            ElemGeomLine(x1: 0, y1: 3.1, x2: 2.3, y2: 0, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, isDashed: true, midLabel: '|AX|', activeOnSteps: [1, 3]),
          ],
          rightAngles: const [ElemGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.42, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Eliminate shared leg } |AB|^2 \\text{ between } \\triangle ABC \\text{ and } \\triangle ABX',
          card1Title: 'From △ABC',
          card1LaTeX: '|AB|^2=|AC|^2-|BC|^2',
          card2Title: 'From △ABX',
          card2LaTeX: '|AB|^2=|AX|^2-|BX|^2',
          card3Title: 'Proved',
          card3LaTeX: '\\text{Q.E.D. } \\checkmark',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{|BC|^2 - |BX|^2 = |AC|^2 - |AX|^2}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 5: WAEC PYTHAGORAS GEOMETRY APPLICATIONS (Ex. 13.3 #1–#7)
  // ===========================================================================
  static ElemTheoremResult _solvePythagorasApplications({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final List<ElemTheoremStep> steps = [];

    if (variant == 0) {
      // Ex 13.3 #1: Rhombus Diagonals -> Side Length
      final double d1 = _parsePos(p1Raw, 'First Diagonal d₁');
      final double d2 = _parsePos(p2Raw, 'Second Diagonal d₂');
      final double h1 = d1 / 2.0;
      final double h2 = d2 / 2.0;
      final double sSq = h1 * h1 + h2 * h2;
      final double s = math.sqrt(sSq);
      final String surd = _exactSqrtLaTeX(sSq);

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Rhombus Property (Diagonals Bisect at 90°)',
        title: 'Step 1: Halve BOTH Diagonals to Form 4 Identical Right Triangles!',
        description:
        '• The diagonals of a rhombus **bisect each other at \$90^\\circ\$** at centre **\$O\$**.\n'
            '• Half-diagonals: **\$${fmt(d1)} \\div 2 = ${fmt(h1)}\$** and **\$${fmt(d2)} \\div 2 = ${fmt(h2)}\$**!',
        mathLinesLaTeX: ['\\frac{d_1}{2} = \\mathbf{${fmt(h1)}}, \\qquad \\frac{d_2}{2} = \\mathbf{${fmt(h2)}}'],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: "Pythagoras' Theorem",
        title: 'Step 2: Apply Pythagoras to One Right Triangle to Find Side \$s\$!',
        description: '• Side **\$s\$** is the hypotenuse opposite **\$90^\\circ\$** at **\$O\$**:',
        mathLinesLaTeX: [
          's^2 = ${fmt(h1)}^2 + ${fmt(h2)}^2 = ${fmt(h1 * h1)} + ${fmt(h2 * h2)} = ${fmt(sSq)}',
          's = \\sqrt{${fmt(sSq)}} = \\mathbf{$surd} \\approx \\mathbf{${fmt(s)}\\text{ cm}}',
        ],
      ));

      final String hTex = '\\textbf{WAEC Rhombus Diagonals: } d_1=${fmt(d1)}, \\; d_2=${fmt(d2)}\\text{ cm}';
      return ElemTheoremResult(
        theoremMode: 5,
        variant: 0,
        ruleRecallTitle: 'Rhombus Diagonals Always Bisect Each Other at 90°',
        ruleRecallBody: 'Always divide BOTH diagonals by 2 BEFORE applying Pythagoras!',
        finalAnswersLaTeX: {
          'Side Length s': '\\mathbf{$surd \\approx ${fmt(s)}\\text{ cm}}',
          'Perimeter (4s)': '${fmt(4 * s)}\\text{ cm}',
          'Area (½ d₁ d₂)': '${fmt(0.5 * d1 * d2)}\\text{ cm}^2',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{s = $surd \\approx ${fmt(s)}\\text{ cm}}']),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            ElemGeomPoint(x: -h1, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 4),
            ElemGeomPoint(x: 0, y: h2, label: 'B', stepIndex: 1, labelDx: 0, labelDy: -16),
            ElemGeomPoint(x: h1, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 4),
            ElemGeomPoint(x: 0, y: -h2, label: 'D', stepIndex: 1, labelDx: 0, labelDy: 16),
            const ElemGeomPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: 10, labelDy: 14, isHighlight: true),
          ],
          lines: [
            ElemGeomLine(x1: -h1, y1: 0, x2: 0, y2: h2, stepIndex: 1, role: ElemLayerRole.baseShape, equalTickMarks: 1),
            ElemGeomLine(x1: 0, y1: h2, x2: h1, y2: 0, stepIndex: 1, role: ElemLayerRole.targetResult, equalTickMarks: 1, midLabel: 's = ${fmt(s)}', activeOnSteps: const [2]),
            ElemGeomLine(x1: h1, y1: 0, x2: 0, y2: -h2, stepIndex: 1, role: ElemLayerRole.baseShape, equalTickMarks: 1),
            ElemGeomLine(x1: 0, y1: -h2, x2: -h1, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape, equalTickMarks: 1),
            ElemGeomLine(x1: -h1, y1: 0, x2: h1, y2: 0, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, isDashed: true, midLabel: '½d₁=${fmt(h1)}', labelOffsetY: 14),
            ElemGeomLine(x1: 0, y1: -h2, x2: 0, y2: h2, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, isDashed: true, midLabel: '½d₂=${fmt(h2)}'),
          ],
          rightAngles: [ElemGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(h1, h2) * 0.22, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: 's = \\sqrt{${fmt(h1)}^2 + ${fmt(h2)}^2} = $surd \\approx ${fmt(s)}\\text{ cm}',
          card1Title: 'Half-Diagonals',
          card1LaTeX: '${fmt(h1)}, \\; ${fmt(h2)}\\text{ cm}',
          card2Title: 'Side Length s',
          card2LaTeX: '\\mathbf{${fmt(s)}\\text{ cm}}',
          card3Title: 'Area',
          card3LaTeX: '${fmt(0.5 * d1 * d2)}\\text{ cm}^2',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Side } s = $surd \\approx ${fmt(s)}\\text{ cm}}',
        ),
      );
    } else if (variant == 1) {
      // Ex 13.3 #2: Isosceles Triangle -> Median / Height |AM|
      final double eqSide = _parsePos(p1Raw, 'Equal Side |AB| = |AC|');
      final double base = _parsePos(p2Raw, 'Base |BC|');
      final double halfB = base / 2.0;
      if (halfB >= eqSide) {
        throw FormatException('Impossible Isosceles Triangle! Equal side (${fmt(eqSide)}) must be strictly greater than half-base (${fmt(halfB)}).');
      }
      final double hSq = eqSide * eqSide - halfB * halfB;
      final double h = math.sqrt(hSq);
      final String surd = _exactSqrtLaTeX(hSq);

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Axis of Symmetry of Isosceles Triangle',
        title: 'Step 1: Join Apex \$A\$ to Base Midpoint \$M\$ → Forms \$90^\\circ\$ Right Triangle \$\\triangle AMB\$!',
        description:
        '• In an isosceles triangle, the line from apex **\$A\$** to midpoint **\$M\$** of base **\$\\overline{BC}\$** meets **\$\\overline{BC}\$** at exact **\$90^\\circ\$**!\n'
            '• Half-base: **\$|BM| = \\frac{${fmt(base)}}{2} = ${fmt(halfB)}\\text{ cm}\$**.',
        mathLinesLaTeX: ['|BM| = |MC| = \\frac{${fmt(base)}}{2} = \\mathbf{${fmt(halfB)}\\text{ cm}}, \\quad \\angle AMB = 90^\\circ'],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: "Pythagoras' Theorem (Find Leg |AM|)",
        title: 'Step 2: Apply Pythagoras in Right \$\\triangle AMB\$ to Calculate \$|AM|\$!',
        description: '• Equal side **\$|AB| = ${fmt(eqSide)}\$** is the hypotenuse, so subtract **\$|BM|^2\$** from **\$|AB|^2\$**:',
        mathLinesLaTeX: [
          '|AM|^2 = |AB|^2 - |BM|^2 = ${fmt(eqSide)}^2 - ${fmt(halfB)}^2 = ${fmt(eqSide * eqSide)} - ${fmt(halfB * halfB)} = ${fmt(hSq)}',
          '|AM| = \\sqrt{${fmt(hSq)}} = \\mathbf{$surd} \\approx \\mathbf{${fmt(h)}\\text{ cm}}',
        ],
      ));

      final String hTex = '\\textbf{Isosceles Triangle Height: } |AB|=|AC|=${fmt(eqSide)}, \\; |BC|=${fmt(base)}\\text{ cm}';
      return ElemTheoremResult(
        theoremMode: 5,
        variant: 1,
        ruleRecallTitle: 'Median of an Isosceles Triangle Is Always Perpendicular to the Base!',
        ruleRecallBody: 'Halve the base first (**\$|BM| = \\frac{1}{2}|BC|\$**), then apply Pythagoras to find height **\$|AM|\$**.',
        finalAnswersLaTeX: {
          'Height |AM|': '\\mathbf{$surd \\approx ${fmt(h)}\\text{ cm}}',
          'Area (½ × BC × AM)': '${fmt(0.5 * base * h)}\\text{ cm}^2',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{|AM| = $surd \\approx ${fmt(h)}\\text{ cm}}']),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            ElemGeomPoint(x: -halfB, y: 0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
            ElemGeomPoint(x: halfB, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            const ElemGeomPoint(x: 0, y: 0, label: 'M', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            ElemGeomPoint(x: 0, y: h, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16),
          ],
          lines: [
            ElemGeomLine(x1: -halfB, y1: 0, x2: halfB, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: '|BC|=${fmt(base)}', labelOffsetY: 16),
            ElemGeomLine(x1: -halfB, y1: 0, x2: 0, y2: h, stepIndex: 1, role: ElemLayerRole.baseShape, equalTickMarks: 1, midLabel: '${fmt(eqSide)}'),
            ElemGeomLine(x1: halfB, y1: 0, x2: 0, y2: h, stepIndex: 1, role: ElemLayerRole.baseShape, equalTickMarks: 1, midLabel: '${fmt(eqSide)}'),
            ElemGeomLine(x1: 0, y1: 0, x2: 0, y2: h, stepIndex: 1, role: ElemLayerRole.targetResult, isDashed: true, midLabel: '|AM|=${fmt(h)}', activeOnSteps: const [2]),
          ],
          rightAngles: [ElemGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(halfB, h) * 0.2, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: '|BM| = ${fmt(halfB)}\\text{ cm} \\implies |AM| = $surd \\approx ${fmt(h)}\\text{ cm}',
          card1Title: 'Half-Base |BM|',
          card1LaTeX: '${fmt(halfB)}\\text{ cm}',
          card2Title: 'Height |AM|',
          card2LaTeX: '\\mathbf{${fmt(h)}\\text{ cm}}',
          card3Title: 'Area',
          card3LaTeX: '${fmt(0.5 * base * h)}\\text{ cm}^2',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{|AM| = $surd \\approx ${fmt(h)}\\text{ cm}}',
        ),
      );
    } else if (variant == 2) {
      // Ex 13.3 #3a: Composite Double Right Triangle (Height 8, Inner Hyp 10, Outer Hyp 17 -> x=6, y=9)
      final double h = _parsePos(p1Raw, 'Shared Vertical Height');
      final double hyp1 = _parsePos(p2Raw, 'Inner Hypotenuse');
      final double hyp2 = _parsePos(p3Raw, 'Outer Hypotenuse');
      if (hyp1 <= h || hyp2 <= hyp1) {
        throw const FormatException('Ensure Outer Hypotenuse > Inner Hypotenuse > Shared Height!');
      }
      final double xSq = hyp1 * hyp1 - h * h;
      final double x = math.sqrt(xSq);
      final double fullBaseSq = hyp2 * hyp2 - h * h;
      final double fullBase = math.sqrt(fullBaseSq);
      final double y = fullBase - x;

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Solve Inner Right Triangle First',
        title: 'Step 1: Apply Pythagoras to the Inner Right Triangle to Find \$x\$!',
        description: '• Using vertical leg **\$${fmt(h)}\$** and inner hypotenuse **\$${fmt(hyp1)}\$**:',
        mathLinesLaTeX: [
          'x^2 = ${fmt(hyp1)}^2 - ${fmt(h)}^2 = ${fmt(hyp1 * hyp1)} - ${fmt(h * h)} = ${fmt(xSq)}',
          'x = \\sqrt{${fmt(xSq)}} = \\mathbf{${fmt(x)}}',
        ],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Solve Full Outer Right Triangle',
        title: 'Step 2: Apply Pythagoras to the Full Outer Right Triangle for \$(x + y)\$!',
        description: '• Using vertical leg **\$${fmt(h)}\$** and outer hypotenuse **\$${fmt(hyp2)}\$**:',
        mathLinesLaTeX: [
          '(x + y)^2 = ${fmt(hyp2)}^2 - ${fmt(h)}^2 = ${fmt(hyp2 * hyp2)} - ${fmt(h * h)} = ${fmt(fullBaseSq)}',
          'x + y = \\sqrt{${fmt(fullBaseSq)}} = \\mathbf{${fmt(fullBase)}}',
        ],
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Subtract x From Full Base',
        title: 'Step 3: Subtract \$x = ${fmt(x)}\$ From \$x + y = ${fmt(fullBase)}\$ to Unlock \$y\$!',
        description: '• **\$y = ${fmt(fullBase)} - ${fmt(x)} = \\mathbf{${fmt(y)}}\$**!',
        mathLinesLaTeX: ['y = ${fmt(fullBase)} - ${fmt(x)} = \\mathbf{${fmt(y)}}'],
      ));

      final String hTex = '\\textbf{Double Right Triangle: } h=${fmt(h)}, \\; \\text{Hyps } ${fmt(hyp1)} \\& ${fmt(hyp2)}';
      return ElemTheoremResult(
        theoremMode: 5,
        variant: 2,
        ruleRecallTitle: 'Two-Step Composite Strategy: Inner Right Δ → Full Outer Right Δ',
        ruleRecallBody: 'Never apply Pythagoras to the non-right slanted triangle on the right — ALWAYS use the two **right-angled triangles** that share the \$90^\\circ\$ corner!',
        finalAnswersLaTeX: {
          'Solved x': '\\mathbf{${fmt(x)}}',
          'Full Base (x + y)': '${fmt(fullBase)}',
          'Solved y': '\\mathbf{${fmt(y)}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x = ${fmt(x)}}, \\quad \\mathbf{y = ${fmt(y)}}']),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            const ElemGeomPoint(x: 0, y: 0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
            ElemGeomPoint(x: x, y: 0, label: 'D', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            ElemGeomPoint(x: fullBase, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            ElemGeomPoint(x: 0, y: h, label: 'A', stepIndex: 1, labelDx: -14, labelDy: -12),
          ],
          lines: [
            ElemGeomLine(x1: 0, y1: 0, x2: 0, y2: h, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: '${fmt(h)}'),
            ElemGeomLine(x1: 0, y1: 0, x2: x, y2: 0, stepIndex: 1, role: ElemLayerRole.highlightShape, midLabel: 'x=${fmt(x)}', labelOffsetY: 16, activeOnSteps: const [1]),
            ElemGeomLine(x1: x, y1: 0, x2: fullBase, y2: 0, stepIndex: 2, role: ElemLayerRole.targetResult, midLabel: 'y=${fmt(y)}', labelOffsetY: 16, activeOnSteps: const [2, 3]),
            ElemGeomLine(x1: 0, y1: h, x2: x, y2: 0, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, midLabel: '${fmt(hyp1)}', activeOnSteps: const [1]),
            ElemGeomLine(x1: 0, y1: h, x2: fullBase, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: '${fmt(hyp2)}', activeOnSteps: const [2]),
          ],
          rightAngles: [ElemGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: h * 0.14, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'x = ${fmt(x)}, \\; x+y = ${fmt(fullBase)} \\implies y = ${fmt(y)}',
          card1Title: 'Solved x',
          card1LaTeX: '\\mathbf{${fmt(x)}}',
          card2Title: 'Full Base',
          card2LaTeX: '${fmt(fullBase)}',
          card3Title: 'Solved y',
          card3LaTeX: '\\mathbf{${fmt(y)}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = ${fmt(x)}}, \\quad \\mathbf{y = ${fmt(y)}}',
        ),
      );
    } else if (variant == 3) {
      // Ex 13.3 #3b: Right Trapezium (Top 4, Left 6, Right 13 -> x=7, y=√65 ≈ 8.06)
      final double w = _parsePos(p1Raw, 'Top Width');
      final double shortH = _parsePos(p2Raw, 'Short Vertical Side');
      final double longH = _parsePos(p3Raw, 'Long Vertical Side');
      if (longH <= shortH) {
        throw const FormatException('Long vertical side must be strictly greater than short vertical side!');
      }
      final double x = longH - shortH;
      final double ySq = w * w + x * x;
      final double y = math.sqrt(ySq);
      final String surd = _exactSqrtLaTeX(ySq);

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Split Into Rectangle + Right Triangle',
        title: 'Step 1: Draw Horizontal Dashed Cut to Find \$x = ${fmt(longH)} - ${fmt(shortH)} = ${fmt(x)}\$!',
        description:
        '• Cutting across horizontally creates an upper **rectangle** (**\$${fmt(w)} \\times ${fmt(shortH)}\$**) and a lower **right-angled triangle**!\n'
            '• Remaining vertical leg: **\$x = ${fmt(longH)} - ${fmt(shortH)} = \\mathbf{${fmt(x)}}\$**, and horizontal leg = **\$${fmt(w)}\$**!',
        mathLinesLaTeX: ['x = ${fmt(longH)} - ${fmt(shortH)} = \\mathbf{${fmt(x)}}'],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: "Pythagoras' Theorem on Lower Right Triangle",
        title: 'Step 2: Apply Pythagoras to Find Slanted Hypotenuse \$y\$!',
        description: '• With legs **\$${fmt(w)}\$** and **\$${fmt(x)}\$**:',
        mathLinesLaTeX: [
          'y^2 = ${fmt(w)}^2 + ${fmt(x)}^2 = ${fmt(w * w)} + ${fmt(x * x)} = ${fmt(ySq)}',
          'y = \\sqrt{${fmt(ySq)}} = \\mathbf{$surd} \\approx \\mathbf{${fmt(y)}\\text{ cm}}',
        ],
      ));

      final String hTex = '\\textbf{Right Trapezium Split: } w=${fmt(w)}, \\; h_1=${fmt(shortH)}, \\; h_2=${fmt(longH)}';
      return ElemTheoremResult(
        theoremMode: 5,
        variant: 3,
        ruleRecallTitle: 'Right-Trapezium Split Trick',
        ruleRecallBody: 'Always slice a right trapezium into a **rectangle** + a **right-angled triangle**!',
        finalAnswersLaTeX: {
          'Vertical Leg x': '\\mathbf{${fmt(x)}\\text{ cm}}',
          'Slanted Side y': '\\mathbf{$surd \\approx ${fmt(y)}\\text{ cm}}',
          'Area': '${fmt(0.5 * (shortH + longH) * w)}\\text{ cm}^2',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x = ${fmt(x)}}, \\quad \\mathbf{y = $surd \\approx ${fmt(y)}}']),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            ElemGeomPoint(x: 0, y: longH, label: 'A', stepIndex: 1, labelDx: -14, labelDy: -10),
            ElemGeomPoint(x: w, y: longH, label: 'B', stepIndex: 1, labelDx: 14, labelDy: -10),
            ElemGeomPoint(x: 0, y: x, label: 'D', stepIndex: 1, labelDx: -14, labelDy: 6),
            ElemGeomPoint(x: w, y: x, label: 'E', stepIndex: 1, labelDx: 14, labelDy: 4, isHighlight: true),
            ElemGeomPoint(x: w, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
          ],
          lines: [
            ElemGeomLine(x1: 0, y1: longH, x2: w, y2: longH, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: '${fmt(w)} cm'),
            ElemGeomLine(x1: 0, y1: longH, x2: 0, y2: x, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: '${fmt(shortH)}'),
            ElemGeomLine(x1: w, y1: longH, x2: w, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: 'x=${fmt(x)}'),
            ElemGeomLine(x1: 0, y1: x, x2: w, y2: x, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, isDashed: true, activeOnSteps: const [1, 2]),
            ElemGeomLine(x1: 0, y1: x, x2: w, y2: 0, stepIndex: 1, role: ElemLayerRole.targetResult, midLabel: 'y=${fmt(y)}', activeOnSteps: const [2]),
          ],
          rightAngles: [ElemGeomRightAngle(vx: w, vy: x, angle1Rad: math.pi, angle2Rad: -math.pi / 2, sizeWorld: math.min(w, x) * 0.2, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'x = ${fmt(x)}\\text{ cm}, \\; y = $surd \\approx ${fmt(y)}\\text{ cm}',
          card1Title: 'Solved x',
          card1LaTeX: '\\mathbf{${fmt(x)}\\text{ cm}}',
          card2Title: 'Solved y',
          card2LaTeX: '\\mathbf{${fmt(y)}\\text{ cm}}',
          card3Title: 'Exact Surd',
          card3LaTeX: '\\mathbf{$surd}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = ${fmt(x)}}, \\quad \\mathbf{y = $surd \\approx ${fmt(y)}}',
        ),
      );
    } else if (variant == 4) {
      // Ex 13.3 #4 (1-Chord: r, d -> chord) OR Ex 13.3 #6 (2-Chord Shared-Radius Bridge: chord1, d1, chord2 -> d2!)
      final bool isTwoChord = p3Raw.trim().isNotEmpty;
      if (!isTwoChord) {
        final double r = _parsePos(p1Raw, 'Circle Radius r');
        final double d = _parsePos(p2Raw, 'Perpendicular Distance From Centre');
        if (d >= r) {
          throw FormatException('Distance from centre (${fmt(d)}) MUST be strictly less than circle radius (${fmt(r)})!');
        }
        final double halfSq = r * r - d * d;
        final double halfChord = math.sqrt(halfSq);
        final double fullChord = 2.0 * halfChord;
        final String surdHalf = _exactSqrtLaTeX(halfSq);

        steps.add(ElemTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Perpendicular From Centre Bisects Chord',
          title: 'Step 1: Draw Radius \$r = ${fmt(r)}\$ & Perpendicular \$d = ${fmt(d)}\$ to Form a Right Triangle!',
          description:
          '• A perpendicular dropped from circle centre **\$O\$** to any chord **\$\\overline{AB}\$** ALWAYS cuts the chord **exactly in half** at midpoint **\$M\$**!\n'
              '• In right **\$\\triangle OMA\$**, radius **\$|OA| = ${fmt(r)}\$** is the hypotenuse and **\$|OM| = ${fmt(d)}\$** is one leg.',
          mathLinesLaTeX: ['|AM|^2 = r^2 - d^2 = ${fmt(r)}^2 - ${fmt(d)}^2'],
          isRuleRecall: true,
        ));
        steps.add(ElemTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Find Half-Chord & DOUBLE It!',
          title: 'Step 2: Solve for Half-Chord \$|AM|\$, Then Multiply by 2 for Full Chord \$|AB|\$!',
          description:
          '• **\$|AM| = \\sqrt{${fmt(halfSq)}} = $surdHalf \\approx ${fmt(halfChord)}\\text{ cm}\$**.\n'
              '• **Never forget to double!** Full chord **\$|AB| = 2 \\times ${fmt(halfChord)} = \\mathbf{${fmt(fullChord)}\\text{ cm}}\$**!',
          mathLinesLaTeX: [
            '|AM| = \\sqrt{${fmt(halfSq)}} = $surdHalf \\approx ${fmt(halfChord)}\\text{ cm}',
            '\\therefore \\; \\mathbf{|AB| = 2 \\times |AM| = ${fmt(fullChord)}\\text{ cm}}',
          ],
        ));

        final String hTex = '\\textbf{WAEC Circle Chord: } r=${fmt(r)}\\text{ cm}, \\; d=${fmt(d)}\\text{ cm}';
        return ElemTheoremResult(
          theoremMode: 5,
          variant: 4,
          ruleRecallTitle: 'Circle Chord Rule: Perpendicular From Centre Bisects the Chord',
          ruleRecallBody: 'Find **half** the chord using Pythagoras, then **multiply by 2** to get the full chord length!',
          finalAnswersLaTeX: {
            'Half-Chord |AM|': '$surdHalf \\approx ${fmt(halfChord)}\\text{ cm}',
            'Full Chord |AB|': '\\mathbf{${fmt(fullChord)}\\text{ cm}}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{\\text{Chord } |AB| = ${fmt(fullChord)}\\text{ cm}}']),
          steps: steps,
          canvasData: ElemCanvasData(
            totalSteps: steps.length,
            points: [
              const ElemGeomPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: 0, labelDy: -16, isHighlight: true),
              ElemGeomPoint(x: -halfChord, y: -d, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 10),
              ElemGeomPoint(x: halfChord, y: -d, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 10),
              ElemGeomPoint(x: 0, y: -d, label: 'M', stepIndex: 1, labelDx: 0, labelDy: 16),
            ],
            circles: [ElemGeomCircle(cx: 0, cy: 0, radius: r, stepIndex: 1)],
            lines: [
              ElemGeomLine(x1: -halfChord, y1: -d, x2: halfChord, y2: -d, stepIndex: 1, role: ElemLayerRole.targetResult, midLabel: 'Chord=${fmt(fullChord)}', labelOffsetY: 16, activeOnSteps: const [2]),
              ElemGeomLine(x1: 0, y1: 0, x2: 0, y2: -d, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, isDashed: true, midLabel: 'd=${fmt(d)}'),
              ElemGeomLine(x1: 0, y1: 0, x2: -halfChord, y2: -d, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: 'r=${fmt(r)}'),
            ],
            rightAngles: [ElemGeomRightAngle(vx: 0, vy: -d, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: r * 0.12, stepIndex: 1)],
            headerLaTeX: hTex,
            subHeaderLaTeX: '|AM| = ${fmt(halfChord)}\\text{ cm} \\implies |AB| = ${fmt(fullChord)}\\text{ cm}',
            card1Title: 'Radius r',
            card1LaTeX: '${fmt(r)}\\text{ cm}',
            card2Title: 'Half-Chord',
            card2LaTeX: '${fmt(halfChord)}\\text{ cm}',
            card3Title: 'Full Chord',
            card3LaTeX: '\\mathbf{${fmt(fullChord)}\\text{ cm}}',
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Chord Length} = ${fmt(fullChord)}\\text{ cm}}',
          ),
        );
      } else {
        // Ex 13.3 #6: 2-Chord Shared-Radius Bridge (|HL|=10, d1=4, |HK|=12 -> r²=41 -> d2=√5 ≈ 2.24 cm!)
        final double c1 = _parsePos(p1Raw, 'First Chord |HL|');
        final double d1 = _parsePos(p2Raw, 'Perp. Dist From O to First Chord');
        final double c2 = _parsePos(p3Raw, 'Second Chord |HK|');
        final double half1 = c1 / 2.0;
        final double half2 = c2 / 2.0;
        final double rSq = half1 * half1 + d1 * d1;
        final double r = math.sqrt(rSq);
        if (half2 >= r) {
          throw FormatException('Impossible Circle! Half of second chord (${fmt(half2)}) exceeds circle radius (${fmt(r)})!');
        }
        final double d2Sq = rSq - half2 * half2;
        final double d2 = math.sqrt(d2Sq);
        final String surdR = _exactSqrtLaTeX(rSq);
        final String surdD2 = _exactSqrtLaTeX(d2Sq);

        steps.add(ElemTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Bridge Step: Find Circle Radius r From Chord 1!',
          title: 'Step 1: Halve Chord 1 (\$|HL| = ${fmt(c1)}\$) & Find Shared Radius \$r^2\$!',
          description:
          '• Half of first chord = **\$${fmt(c1)} \\div 2 = ${fmt(half1)}\\text{ cm}\$**, distance from centre = **\$${fmt(d1)}\\text{ cm}\$**.\n'
              '• By Pythagoras: **\$r^2 = ${fmt(half1)}^2 + ${fmt(d1)}^2 = ${fmt(half1 * half1)} + ${fmt(d1 * d1)} = \\mathbf{${fmt(rSq)}}\$** (so **\$r = $surdR \\approx ${fmt(r)}\\text{ cm}\$**)!',
          mathLinesLaTeX: ['r^2 = ${fmt(half1)}^2 + ${fmt(d1)}^2 = \\mathbf{${fmt(rSq)}} \\implies r = $surdR \\approx ${fmt(r)}\\text{ cm}'],
          isRuleRecall: true,
        ));
        steps.add(ElemTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Apply Same Radius r to Chord 2',
          title: 'Step 2: Halve Chord 2 (\$|HK| = ${fmt(c2)}\$) & Solve for Perpendicular Distance \$d_2\$!',
          description:
          '• Half of second chord = **\$${fmt(c2)} \\div 2 = ${fmt(half2)}\\text{ cm}\$**.\n'
              '• Using the exact same **\$r^2 = ${fmt(rSq)}\$**: **\$d_2^2 = ${fmt(rSq)} - ${fmt(half2)}^2 = ${fmt(rSq)} - ${fmt(half2 * half2)} = ${fmt(d2Sq)}\$**!',
          mathLinesLaTeX: [
            'd_2^2 = r^2 - ${fmt(half2)}^2 = ${fmt(rSq)} - ${fmt(half2 * half2)} = ${fmt(d2Sq)}',
            '\\therefore \\; d_2 = \\sqrt{${fmt(d2Sq)}} = \\mathbf{$surdD2} \\approx \\mathbf{${fmt(d2)}\\text{ cm}}',
          ],
        ));

        final String hTex = '\\textbf{WAEC 2-Chord Circle Bridge: } |HL|=${fmt(c1)} (d_1=${fmt(d1)}), \\; |HK|=${fmt(c2)}';
        return ElemTheoremResult(
          theoremMode: 5,
          variant: 4,
          ruleRecallTitle: '2-Chord Shared-Radius Bridge (All Radii of a Circle Are Equal!)',
          ruleRecallBody: 'Use Chord 1 to unlock the circle\'s **\$r^2\$** first, then plug that exact **\$r^2\$** into Chord 2!',
          finalAnswersLaTeX: {
            'Circle Radius r': '$surdR \\approx ${fmt(r)}\\text{ cm}',
            'Perp. Dist to Chord 2': '\\mathbf{$surdD2 \\approx ${fmt(d2)}\\text{ cm}}',
          },
          workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{d_2 = $surdD2 \\approx ${fmt(d2)}\\text{ cm}}']),
          steps: steps,
          canvasData: ElemCanvasData(
            totalSteps: steps.length,
            points: [
              const ElemGeomPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: 10, labelDy: 14, isHighlight: true),
              ElemGeomPoint(x: -half1, y: d1, label: 'H', stepIndex: 1, labelDx: -14, labelDy: -10),
              ElemGeomPoint(x: half1, y: d1, label: 'L', stepIndex: 1, labelDx: 14, labelDy: -10),
              ElemGeomPoint(x: -d2, y: -half2, label: 'K', stepIndex: 2, labelDx: -14, labelDy: 14),
            ],
            circles: [ElemGeomCircle(cx: 0, cy: 0, radius: r, stepIndex: 1)],
            lines: [
              ElemGeomLine(x1: -half1, y1: d1, x2: half1, y2: d1, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: '|HL|=${fmt(c1)}'),
              ElemGeomLine(x1: 0, y1: 0, x2: 0, y2: d1, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, isDashed: true, midLabel: 'd₁=${fmt(d1)}', activeOnSteps: const [1]),
              ElemGeomLine(x1: -d2, y1: half2, x2: -d2, y2: -half2, stepIndex: 2, role: ElemLayerRole.baseShape, midLabel: '|HK|=${fmt(c2)}'),
              ElemGeomLine(x1: 0, y1: 0, x2: -d2, y2: 0, stepIndex: 2, role: ElemLayerRole.targetResult, isDashed: true, midLabel: 'd₂=${fmt(d2)}', activeOnSteps: const [2]),
            ],
            rightAngles: [
              ElemGeomRightAngle(vx: 0, vy: d1, angle1Rad: 0, angle2Rad: -math.pi / 2, sizeWorld: r * 0.11, stepIndex: 1),
              ElemGeomRightAngle(vx: -d2, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: r * 0.11, stepIndex: 2),
            ],
            headerLaTeX: hTex,
            subHeaderLaTeX: 'r^2 = ${fmt(rSq)} \\implies d_2 = $surdD2 \\approx ${fmt(d2)}\\text{ cm}',
            card1Title: 'Shared r²',
            card1LaTeX: '${fmt(rSq)}',
            card2Title: 'Exact d₂',
            card2LaTeX: '\\mathbf{$surdD2}',
            card3Title: 'Decimal d₂',
            card3LaTeX: '\\mathbf{${fmt(d2)}\\text{ cm}}',
            bottomSummaryLaTeX: '\\therefore \\; \\mathbf{d_2 = $surdD2 \\approx ${fmt(d2)}\\text{ cm}}',
          ),
        );
      }
    } else if (variant == 5) {
      // Ex 13.3 #5: Square Diagonal -> Side & Area (d = 8 cm -> Area = 32 cm²)
      final double d = _parsePos(p1Raw, 'Diagonal of Square d');
      final double area = (d * d) / 2.0;
      final double side = math.sqrt(area);
      final String surdS = _exactSqrtLaTeX(area);

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Square Properties + Pythagoras',
        title: 'Step 1: Apply Pythagoras to Two Equal Sides \$s\$ & Diagonal \$d = ${fmt(d)}\$!',
        description:
        '• All 4 sides of a square are equal (**\$s\$**) and every corner is **\$90^\\circ\$**!\n'
            '• By Pythagoras: **\$s^2 + s^2 = d^2 \\implies 2s^2 = ${fmt(d)}^2 = ${fmt(d * d)}\$**!',
        mathLinesLaTeX: ['s^2 + s^2 = ${fmt(d)}^2 \\implies 2s^2 = ${fmt(d * d)}'],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Area of Square = s²!',
        title: 'Step 2: Divide by 2 — Notice \$s^2\$ IS Directly the Area of the Square!',
        description:
        '• Divide both sides by **2**: **\$s^2 = \\frac{${fmt(d * d)}}{2} = \\mathbf{${fmt(area)}\\text{ cm}^2}\$**!\n'
            '• Because **\$\\text{Area} = s \\times s = s^2\$**, you don\'t even need a square root to get the exact area — and each side is **\$s = $surdS \\approx ${fmt(side)}\\text{ cm}\$**!',
        mathLinesLaTeX: [
          '\\text{Area} = s^2 = \\frac{${fmt(d * d)}}{2} = \\mathbf{${fmt(area)}\\text{ cm}^2}',
          '\\text{Side } s = \\sqrt{${fmt(area)}} = $surdS \\approx ${fmt(side)}\\text{ cm}',
        ],
      ));

      final String hTex = '\\textbf{WAEC Square Diagonal: } d = ${fmt(d)}\\text{ cm} \\to \\text{Area}';
      return ElemTheoremResult(
        theoremMode: 5,
        variant: 5,
        ruleRecallTitle: 'Clever Square Shortcut: Area = s² = d² / 2!',
        ruleRecallBody: 'Since **\$2s^2 = d^2\$** and Area = **\$s^2\$**, simply square the diagonal and divide by 2!',
        finalAnswersLaTeX: {
          'Area of Square': '\\mathbf{${fmt(area)}\\text{ cm}^2}',
          'Side Length s': '$surdS \\approx ${fmt(side)}\\text{ cm}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{\\text{Area} = ${fmt(area)}\\text{ cm}^2}']),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            const ElemGeomPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            ElemGeomPoint(x: side, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14),
            ElemGeomPoint(x: side, y: side, label: 'C', stepIndex: 1, labelDx: 14, labelDy: -12),
            ElemGeomPoint(x: 0, y: side, label: 'D', stepIndex: 1, labelDx: -14, labelDy: -12),
          ],
          lines: [
            ElemGeomLine(x1: 0, y1: 0, x2: side, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape, equalTickMarks: 1, midLabel: 's=${fmt(side)}', labelOffsetY: 16),
            ElemGeomLine(x1: side, y1: 0, x2: side, y2: side, stepIndex: 1, role: ElemLayerRole.baseShape, equalTickMarks: 1),
            ElemGeomLine(x1: side, y1: side, x2: 0, y2: side, stepIndex: 1, role: ElemLayerRole.baseShape, equalTickMarks: 1),
            ElemGeomLine(x1: 0, y1: side, x2: 0, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape, equalTickMarks: 1),
            ElemGeomLine(x1: 0, y1: 0, x2: side, y2: side, stepIndex: 1, role: ElemLayerRole.targetResult, isDashed: true, midLabel: 'd=${fmt(d)} cm', activeOnSteps: const [1, 2]),
          ],
          rightAngles: [ElemGeomRightAngle(vx: side, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: side * 0.14, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: '2s^2 = ${fmt(d)}^2 = ${fmt(d * d)} \\implies \\text{Area} = ${fmt(area)}\\text{ cm}^2',
          card1Title: 'Diagonal d',
          card1LaTeX: '${fmt(d)}\\text{ cm}',
          card2Title: 'Side s',
          card2LaTeX: '$surdS',
          card3Title: 'Area (s²)',
          card3LaTeX: '\\mathbf{${fmt(area)}\\text{ cm}^2}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Area} = ${fmt(area)}\\text{ cm}^2}',
        ),
      );
    } else {
      // Variant 6: Ex 13.3 #7 — Double-Right Quadrilateral PQRS (∠PQR=∠PSR=90°, |PQ|=13, |QR|=10, |PS|=2.5 -> |PR|=16.40, |SR|=16.21)
      final double pq = _parsePos(p1Raw, 'Side |PQ|');
      final double qr = _parsePos(p2Raw, 'Side |QR|');
      final double ps = _parsePos(p3Raw, 'Side |PS|');
      final double prSq = pq * pq + qr * qr;
      final double pr = math.sqrt(prSq);
      if (ps >= pr) {
        throw FormatException('Impossible Quadrilateral! Side |PS| (${fmt(ps)}) must be strictly less than shared diagonal |PR| (${fmt(pr)}).');
      }
      final double srSq = prSq - ps * ps;
      final double sr = math.sqrt(srSq);

      steps.add(ElemTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Pythagoras in Right △PQR',
        title: 'Step 1: Find Shared Diagonal (Hypotenuse) \$|PR|\$ Inside Right \$\\triangle PQR\$!',
        description:
        '• Because **\$\\hat{PQR} = 90^\\circ\$**, diagonal **\$|PR|\$** is the hypotenuse of **\$\\triangle PQR\$**:\n'
            '• **\$|PR|^2 = ${fmt(pq)}^2 + ${fmt(qr)}^2 = ${fmt(pq * pq)} + ${fmt(qr * qr)} = ${fmt(prSq)}\$** → **\$|PR| = ${pr.toStringAsFixed(2)}\\text{ cm}\$**!',
        mathLinesLaTeX: [
          '|PR|^2 = ${fmt(pq)}^2 + ${fmt(qr)}^2 = ${fmt(prSq)}',
          '|PR| = \\sqrt{${fmt(prSq)}} \\approx \\mathbf{${pr.toStringAsFixed(2)}\\text{ cm}} \\; (\\text{2 d.p.})',
        ],
        isRuleRecall: true,
      ));
      steps.add(ElemTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Pythagoras in Right △PSR (Use Exact |PR|²!)',
        title: 'Step 2: Use Exact \$|PR|^2 = ${fmt(prSq)}\$ Inside Right \$\\triangle PSR\$ to Find \$|SR|\$!',
        description:
        '• **Exam Accuracy Tip:** Plug the **exact unrounded \$|PR|^2 = ${fmt(prSq)}\$** into **\$\\triangle PSR\$** (where **\$\\hat{PSR} = 90^\\circ\$**) so you avoid rounding errors!\n'
            '• **\$|SR|^2 = ${fmt(prSq)} - ${fmt(ps)}^2 = ${fmt(prSq)} - ${fmt(ps * ps)} = ${fmt(srSq)}\$** → **\$|SR| = ${sr.toStringAsFixed(2)}\\text{ cm}\$**!',
        mathLinesLaTeX: [
          '|SR|^2 = |PR|^2 - |PS|^2 = ${fmt(prSq)} - ${fmt(ps * ps)} = ${fmt(srSq)}',
          '\\therefore \\; |SR| = \\sqrt{${fmt(srSq)}} \\approx \\mathbf{${sr.toStringAsFixed(2)}\\text{ cm}} \\; (\\text{2 d.p.})',
        ],
      ));

      // Place P=(0,0), R=(pr,0), Q below PR, S above PR via exact right-triangle altitude!
      final double qx = (pq * pq) / pr;
      final double qy = -(pq * qr) / pr;
      final double sx = (ps * ps) / pr;
      final double sy = (ps * sr) / pr;

      final String hTex = '\\textbf{WAEC Double-Right Quad PQRS: } |PQ|=${fmt(pq)}, \\; |QR|=${fmt(qr)}, \\; |PS|=${fmt(ps)}';
      return ElemTheoremResult(
        theoremMode: 5,
        variant: 6,
        ruleRecallTitle: 'Two Right Triangles Sharing One Diagonal Hypotenuse |PR|',
        ruleRecallBody: 'Use **\$\\triangle PQR\$** to compute exact **\$|PR|^2\$**, then pass it straight into **\$\\triangle PSR\$** without intermediate rounding!',
        finalAnswersLaTeX: {
          'Diagonal |PR| (2 d.p.)': '\\mathbf{${pr.toStringAsFixed(2)}\\text{ cm}}',
          'Side |SR| (2 d.p.)': '\\mathbf{${sr.toStringAsFixed(2)}\\text{ cm}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\mathbf{|PR| = ${pr.toStringAsFixed(2)}\\text{ cm}}, \\quad \\mathbf{|SR| = ${sr.toStringAsFixed(2)}\\text{ cm}}',
        ]),
        steps: steps,
        canvasData: ElemCanvasData(
          totalSteps: steps.length,
          points: [
            const ElemGeomPoint(x: 0, y: 0, label: 'P', stepIndex: 1, labelDx: -14, labelDy: 4),
            ElemGeomPoint(x: pr, y: 0, label: 'R', stepIndex: 1, labelDx: 14, labelDy: 4),
            ElemGeomPoint(x: qx, y: qy, label: 'Q', stepIndex: 1, labelDx: 0, labelDy: 16),
            ElemGeomPoint(x: sx, y: sy, label: 'S', stepIndex: 2, labelDx: -10, labelDy: -14, isHighlight: true),
          ],
          lines: [
            ElemGeomLine(x1: 0, y1: 0, x2: qx, y2: qy, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: '${fmt(pq)}'),
            ElemGeomLine(x1: qx, y1: qy, x2: pr, y2: 0, stepIndex: 1, role: ElemLayerRole.baseShape, midLabel: '${fmt(qr)}'),
            ElemGeomLine(x1: 0, y1: 0, x2: pr, y2: 0, stepIndex: 1, role: ElemLayerRole.auxiliaryLine, isDashed: true, midLabel: '|PR|=${pr.toStringAsFixed(2)}', activeOnSteps: const [1, 2]),
            ElemGeomLine(x1: 0, y1: 0, x2: sx, y2: sy, stepIndex: 2, role: ElemLayerRole.baseShape, midLabel: '${fmt(ps)}'),
            ElemGeomLine(x1: sx, y1: sy, x2: pr, y2: 0, stepIndex: 2, role: ElemLayerRole.targetResult, midLabel: '|SR|=${sr.toStringAsFixed(2)}', activeOnSteps: const [2]),
          ],
          rightAngles: [
            ElemGeomRightAngle(vx: qx, vy: qy, angle1Rad: math.atan2(-qy, -qx), angle2Rad: math.atan2(-qy, pr - qx), sizeWorld: pr * 0.08, stepIndex: 1),
            ElemGeomRightAngle(vx: sx, vy: sy, angle1Rad: math.atan2(-sy, -sx), angle2Rad: math.atan2(-sy, pr - sx), sizeWorld: pr * 0.08, stepIndex: 2),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: '|PR| = ${pr.toStringAsFixed(2)}\\text{ cm}, \\; |SR| = ${sr.toStringAsFixed(2)}\\text{ cm}',
          card1Title: 'Exact |PR|²',
          card1LaTeX: '${fmt(prSq)}',
          card2Title: '|PR| (2 d.p.)',
          card2LaTeX: '\\mathbf{${pr.toStringAsFixed(2)}\\text{ cm}}',
          card3Title: '|SR| (2 d.p.)',
          card3LaTeX: '\\mathbf{${sr.toStringAsFixed(2)}\\text{ cm}}',
          bottomSummaryLaTeX: '|PR| = \\mathbf{${pr.toStringAsFixed(2)}\\text{ cm}}, \\quad |SR| = \\mathbf{${sr.toStringAsFixed(2)}\\text{ cm}}',
        ),
      );
    }
  }
}