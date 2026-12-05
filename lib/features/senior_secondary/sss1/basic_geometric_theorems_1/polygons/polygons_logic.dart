import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'polygons_models.dart';

/// Parsed linear expression of the form `a * v + b` (e.g. `2y + 5`, `x + 15`, `2A + 1`, `108`).
class _PolyLinearExpr {
  final double coeff;
  final double constant;
  final String? varName;
  final String displayRaw;

  const _PolyLinearExpr({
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
        sb.write('${PolygonsLogic.fmt(coeff)}$v');
      }
    }
    if (hasConst) {
      if (hasVar) {
        sb.write(constant > 0
            ? ' + ${PolygonsLogic.fmt(constant)}'
            : ' - ${PolygonsLogic.fmt(constant.abs())}');
      } else {
        sb.write(PolygonsLogic.fmt(constant));
      }
    }
    return sb.toString();
  }
}

class PolygonsLogic {
  // ===========================================================================
  // TABLE 13.1: COMPLETE POLYGON NAMES (n = 3..20 & general n-gon)
  // ===========================================================================
  static const Map<int, String> polygonNames = {
    3: 'Triangle',
    4: 'Quadrilateral',
    5: 'Pentagon',
    6: 'Hexagon',
    7: 'Heptagon',
    8: 'Octagon',
    9: 'Nonagon',
    10: 'Decagon',
    11: 'Undecagon',
    12: 'Dodecagon',
    13: 'Tridecagon',
    14: 'Tetradecagon',
    15: 'Pentedecagon',
    16: 'Hexadecagon',
    17: 'Heptadecagon',
    18: 'Octodecagon',
    19: 'Nonadecagon',
    20: 'Icosagon',
  };

  static String nameOfPolygon(int n) => polygonNames[n] ?? '$n-sided polygon';

  // ===========================================================================
  // CURATED SS1 & WAEC POLYGON PRESETS (Zero textbook page references)
  // ===========================================================================
  static const List<PolyPreset> examPresets = [
    // Mode 0: Explorer
    PolyPreset(
      chipLabel: "Explore: Regular Hexagon (n = 6)",
      polyMode: 0,
      variant: 0,
      p1: "6",
    ),
    PolyPreset(
      chipLabel: "Explore: Re-entrant (Concave) Polygon Demo",
      polyMode: 0,
      variant: 1,
      p1: "6",
    ),

    // Mode 1: Formal Proofs Studio
    PolyPreset(
      chipLabel: "Proof: Theorem 4 (Interior Sum = (2n − 4) × 90°)",
      polyMode: 1,
      variant: 0,
    ),
    PolyPreset(
      chipLabel: "Proof: Theorem 5 (Exterior Sum = 4 Right ∠s = 360°)",
      polyMode: 1,
      variant: 1,
    ),

    // Mode 2: Interior Sum <-> Sides
    PolyPreset(
      chipLabel: "Interior Sum: Dodecagon (n = 12 → 1800°)",
      polyMode: 2,
      variant: 0,
      p1: "12",
    ),
    PolyPreset(
      chipLabel: "Interior Sum: Icosagon (n = 20 → 3240°)",
      polyMode: 2,
      variant: 0,
      p1: "20",
    ),
    PolyPreset(
      chipLabel: "WAEC Find n: Interior Sum = 900° → Heptagon",
      polyMode: 2,
      variant: 1,
      p1: "900",
    ),
    PolyPreset(
      chipLabel: "Find n: Regular Polygon Sum = 2520° → 16 Sides",
      polyMode: 2,
      variant: 1,
      p1: "2520",
    ),

    // Mode 3: Regular Polygon Angle <-> Sides
    PolyPreset(
      chipLabel: "Regular Interior = 156° → Find n (15 Sides)",
      polyMode: 3,
      variant: 0,
      p1: "156",
    ),
    PolyPreset(
      chipLabel: "Regular Interior = 150° → Find n (12 Sides)",
      polyMode: 3,
      variant: 0,
      p1: "150",
    ),
    PolyPreset(
      chipLabel: "Algebraic Sides: (2A + 1) Sides, Interior 140° → Find A",
      polyMode: 3,
      variant: 2,
      p1: "2A + 1",
      p2: "140",
    ),

    // Mode 4: Algebraic Interior / Exterior Polygon Angles
    PolyPreset(
      chipLabel: "Exterior Algebra (Quad): y, 2y+5, y+15, 2y+10",
      polyMode: 4,
      variant: 1,
      p1: "y",
      p2: "2y + 5",
      p3: "y + 15",
      p4: "2y + 10",
    ),
    PolyPreset(
      chipLabel: "Exterior Algebra (Pent): x, x+5, x+10, x+15, x+20",
      polyMode: 4,
      variant: 1,
      p1: "x",
      p2: "x + 5",
      p3: "x + 10",
      p4: "x + 15",
      p5: "x + 20",
    ),
    PolyPreset(
      chipLabel: "Interior Algebra (Quad): x, x+10, x+20, x+30",
      polyMode: 4,
      variant: 0,
      p1: "x",
      p2: "x + 10",
      p3: "x + 20",
      p4: "x + 30",
    ),
    PolyPreset(
      chipLabel: "Interior Algebra (Pent): 108°, 2x, 2x, x, x",
      polyMode: 4,
      variant: 0,
      p1: "108",
      p2: "2x",
      p3: "2x",
      p4: "x",
      p5: "x",
    ),

    // Mode 5: Partially Equal Angles & Exterior Bridge
    PolyPreset(
      chipLabel: "Octagon: One Angle 156°, Rest Equal → 132°",
      polyMode: 5,
      variant: 0,
      p1: "8",
      p2: "156",
    ),
    PolyPreset(
      chipLabel: "WAEC Pentagon: One Angle 120°, Rest Equal → 105°",
      polyMode: 5,
      variant: 0,
      p1: "5",
      p2: "120",
    ),
    PolyPreset(
      chipLabel: "4th Angle Exterior Bridge: Quad 98°, 72°, 105° → 95°",
      polyMode: 5,
      variant: 1,
      p1: "98",
      p2: "72",
      p3: "105",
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
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|=|²|³|Δ)');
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

  static int _parseSides(String raw) {
    final String cleaned = raw.trim().toLowerCase();
    // Allow typing a polygon name like "dodecagon" or "octagon" too!
    for (final entry in polygonNames.entries) {
      if (entry.value.toLowerCase() == cleaned) return entry.key;
    }
    final double v = _parsePos(raw, 'Number of Sides n');
    final int n = v.round();
    if ((v - n).abs() > 1e-6 || n < 3) {
      throw const FormatException(
        'A polygon must have a whole number of sides n ≥ 3 (e.g. 5, 8, 12, 20).',
      );
    }
    if (n > 100) {
      throw const FormatException('Please keep n ≤ 100 sides.');
    }
    return n;
  }

  static _PolyLinearExpr _parseLinearExpr(String raw, String slotName) {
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
      final _PolyLinearExpr inner = _parseLinearExpr(pm.group(2)!, slotName);
      return _PolyLinearExpr(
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
            'Use only ONE unknown letter across the equation (found "$varName" and "$letter").',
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
            'Invalid term "$tok" in $slotName. Use simple expressions like 2y + 5, x + 15, or 108.',
          );
        }
        constant += c;
      }
    }

    return _PolyLinearExpr(
      coeff: coeff,
      constant: constant,
      varName: varName,
      displayRaw: raw.trim(),
    );
  }

  /// Generates clean regular n-gon vertices centred at (0, 0) with flat bottom edge.
  static List<({double x, double y})> _regularPolygonVerts(
      int n, {
        double radius = 3.2,
      }) {
    final int drawN = n.clamp(3, 20);
    // Rotate so bottom edge is nicely horizontal!
    final double startAng = -math.pi / 2.0 - math.pi / drawN;
    return List.generate(drawN, (i) {
      final double a = startAng + (2.0 * math.pi * i) / drawN;
      return (x: radius * math.cos(a), y: radius * math.sin(a));
    });
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<PolyTheoremStep> steps,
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
  static PolyTheoremResult solve({
    required int polyMode,
    int variant = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    String p5Raw = '',
    String p6Raw = '',
  }) {
    try {
      switch (polyMode) {
        case 0:
          return _solvePolygonExplorer(variant: variant, p1Raw: p1Raw);
        case 1:
          return _solveFormalProofStudio(variant: variant);
        case 2:
          return _solveInteriorSumAndSides(variant: variant, p1Raw: p1Raw);
        case 3:
          return _solveRegularAngleAndSides(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 4:
          return _solveAlgebraicPolygonAngles(
            variant: variant,
            rawList: [p1Raw, p2Raw, p3Raw, p4Raw, p5Raw, p6Raw],
          );
        case 5:
          return _solvePartiallyEqualOrBridge(
            variant: variant,
            rawList: [p1Raw, p2Raw, p3Raw, p4Raw, p5Raw, p6Raw],
          );
        default:
          return PolyTheoremResult.error(
            polyMode: polyMode,
            variant: variant,
            message: 'Unknown Polygons mode.',
          );
      }
    } catch (e) {
      return PolyTheoremResult.error(
        polyMode: polyMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your polygon inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: POLYGON NAME, CLASSIFICATION & TRIANGULATION EXPLORER (Table 13.1)
  // ===========================================================================
  static PolyTheoremResult _solvePolygonExplorer({
    required int variant,
    required String p1Raw,
  }) {
    if (variant == 1) {
      // Re-entrant (Concave) Polygon Demo (Fig. 13.32) — Interior reflex angle > 180°!
      final List<({double x, double y})> verts = const [
        (x: -2.4, y: -2.4),
        (x: 1.8, y: -2.8),
        (x: 0.3, y: 0.0), // Reflex inward dent!
        (x: 1.8, y: 2.8),
        (x: -2.4, y: 2.4),
        (x: -3.5, y: 0.0),
      ];
      const labels = ['A', 'B', 'C', 'D', 'E', 'F'];

      final List<PolyGeomPoint> pts = [];
      final List<PolyGeomLine> lines = [];
      for (int i = 0; i < verts.length; i++) {
        final a = verts[i];
        final b = verts[(i + 1) % verts.length];
        pts.add(PolyGeomPoint(
          x: a.x,
          y: a.y,
          label: labels[i],
          stepIndex: 1,
          labelDx: i == 2 ? -18 : (a.x >= 0 ? 14 : -14),
          labelDy: a.y >= 0 ? -12 : 14,
          isHighlight: i == 2,
        ));
        lines.add(PolyGeomLine(
          x1: a.x,
          y1: a.y,
          x2: b.x,
          y2: b.y,
          stepIndex: 1,
          role: (i == 1 || i == 2)
              ? PolyLayerRole.targetResult
              : PolyLayerRole.polygonEdge,
          activeOnSteps: (i == 1 || i == 2) ? const [2] : const [],
        ));
      }

      // Reflex interior angle at C = (0.3, 0.0) between CB and CD!
      final double angCD = math.atan2(verts[3].y - verts[2].y, verts[3].x - verts[2].x);
      final double angCB = math.atan2(verts[1].y - verts[2].y, verts[1].x - verts[2].x);
      double reflexSweep = (angCB - angCD);
      if (reflexSweep < 0) reflexSweep += 2 * math.pi;
      final double reflexDeg = reflexSweep * 180.0 / math.pi;

      final List<PolyGeomArc> arcs = [
        PolyGeomArc(
          cx: verts[2].x,
          cy: verts[2].y,
          radius: 1.05,
          startAngleRad: angCD,
          sweepAngleRad: reflexSweep,
          stepIndex: 2,
          role: PolyLayerRole.targetResult,
          label: 'Reflex ≈ ${fmt(reflexDeg, maxDec: 0)}° (>180°)',
          labelRadiusOffset: 0.85,
          activeOnSteps: const [2],
        ),
      ];

      final List<PolyTheoremStep> steps = [
        const PolyTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Convex vs. Re-entrant (Concave) Polygons',
          title: 'Step 1: Compare Convex Polygons vs. Re-entrant (Concave) Polygons!',
          description:
          '• **Convex Polygon:** EVERY interior angle is strictly less than **\$180^\\circ\$** (all corners point outward!).\n'
              '• **Re-entrant (Concave) Polygon:** At least ONE interior angle is a **reflex angle (\$> 180^\\circ\$)** — creating an inward "cave" or dent at vertex **\$C\$**!',
          mathLinesLaTeX: [
            '\\text{Convex: every interior } \\angle < 180^\\circ',
            '\\text{Re-entrant: at least one interior } \\angle > 180^\\circ \\; (\\text{Reflex})',
          ],
          isRuleRecall: true,
        ),
        PolyTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Identify Reflex Interior Corner',
          title: 'Step 2: Spot the Reflex Interior Angle at Vertex \$C\$ (\$\\approx ${fmt(reflexDeg, maxDec: 0)}^\\circ > 180^\\circ\$)!',
          description:
          '• Look at glowing vertex **\$C\$** pushing inward into the hexagon.\n'
              '• Its interior angle measures **\$\\approx ${fmt(reflexDeg, maxDec: 0)}^\\circ\$** (**\$> 180^\\circ\$**), which immediately classifies **\$ABCDEF\$** as a **Re-entrant (Concave) Hexagon**!\n'
              '• *(Fun fact: even in a re-entrant hexagon, the sum of all 6 interior angles is STILL **\$(6 - 2) \\times 180^\\circ = 720^\\circ\$**!)*',
          mathLinesLaTeX: [
            '\\angle BCD \\approx \\mathbf{${fmt(reflexDeg, maxDec: 0)}^\\circ} > 180^\\circ \\implies \\mathbf{\\text{Re-entrant Polygon}}',
          ],
        ),
      ];

      const String hTex = '\\textbf{Polygon Classification: } \\text{Re-entrant (Concave) Hexagon}';
      return PolyTheoremResult(
        polyMode: 0,
        variant: 1,
        ruleRecallTitle: 'Three Core Polygon Classifications (Convex, Re-entrant, Regular)',
        ruleRecallBody:
        '1) **Convex:** all interior angles **\$< 180^\\circ\$**. 2) **Re-entrant:** at least one interior angle is **reflex (\$> 180^\\circ\$)**. 3) **Regular:** ALL sides equal AND ALL angles equal!',
        finalAnswersLaTeX: {
          'Classification': '\\mathbf{\\text{Re-entrant (Concave) Hexagon}}',
          'Reflex Corner ∠C': '\\approx \\mathbf{${fmt(reflexDeg, maxDec: 0)}^\\circ} \\; (> 180^\\circ)',
          'Interior Sum': '(6 - 2) \\times 180^\\circ = 720^\\circ',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\text{Vertex } C \\text{ has reflex interior angle } > 180^\\circ \\implies \\mathbf{\\text{Re-entrant Polygon}}',
        ]),
        steps: steps,
        canvasData: PolyCanvasData(
          totalSteps: steps.length,
          fills: [PolyFilledRegion(vertices: verts, stepIndex: 1, role: PolyLayerRole.highlightShape)],
          points: pts,
          lines: lines,
          arcs: arcs,
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Vertex } C \\text{ bends inward with a reflex angle } (> 180^\\circ)',
          card1Title: 'Sides (n)',
          card1LaTeX: '6 \\; (\\text{Hexagon})',
          card2Title: 'Corner ∠C',
          card2LaTeX: '\\mathbf{${fmt(reflexDeg, maxDec: 0)}^\\circ}',
          card3Title: 'Class',
          card3LaTeX: '\\mathbf{\\text{Re-entrant}}',
          bottomSummaryLaTeX: '\\text{Re-entrant Polygon: Contains a reflex interior angle } (> 180^\\circ)',
        ),
      );
    }

    // Variant 0: Regular / Convex Polygon Explorer & Triangulation (Table 13.1!)
    final int n = _parseSides(p1Raw);
    final String name = nameOfPolygon(n);
    final int vertexTris = n - 2;
    final int rightAnglesCount = 2 * n - 4;
    final double sumDeg = vertexTris * 180.0;
    final double eachInt = sumDeg / n;
    final double eachExt = 360.0 / n;

    final verts = _regularPolygonVerts(n);
    final int drawN = verts.length;
    final List<PolyGeomPoint> pts = [];
    final List<PolyGeomLine> lines = [];
    final List<PolyGeomArc> arcs = [];

    for (int i = 0; i < drawN; i++) {
      final a = verts[i];
      final b = verts[(i + 1) % drawN];
      final String vLbl = n <= 12 ? String.fromCharCode(65 + i) : (i == 0 ? 'V₁' : (i == drawN - 1 ? 'Vₙ' : ''));
      pts.add(PolyGeomPoint(
        x: a.x,
        y: a.y,
        label: vLbl,
        stepIndex: 1,
        labelDx: a.x >= 0 ? 12 : -12,
        labelDy: a.y >= 0 ? -12 : 14,
      ));
      lines.add(PolyGeomLine(
        x1: a.x,
        y1: a.y,
        x2: b.x,
        y2: b.y,
        stepIndex: 1,
        role: PolyLayerRole.polygonEdge,
        equalTickMarks: n <= 12 ? 1 : 0,
      ));
    }

    // Step 2: Diagonals from vertex 0 splitting into (n - 2) triangles!
    for (int i = 2; i < drawN - 1; i++) {
      lines.add(PolyGeomLine(
        x1: verts[0].x,
        y1: verts[0].y,
        x2: verts[i].x,
        y2: verts[i].y,
        stepIndex: 2,
        role: PolyLayerRole.auxiliaryLine,
        isDashed: true,
        activeOnSteps: const [2],
      ));
    }

    // Step 3: Show interior angle & extended exterior angle at vertex 1!
    final v0 = verts[0];
    final v1 = verts[1];
    final v2 = verts[2 % drawN];
    final double extDx = v1.x - v0.x;
    final double extDy = v1.y - v0.y;
    final double extLen = math.sqrt(extDx * extDx + extDy * extDy);
    final double ex2 = v1.x + (extDx / extLen) * 1.9;
    final double ey2 = v1.y + (extDy / extLen) * 1.9;
    lines.add(PolyGeomLine(
      x1: v1.x,
      y1: v1.y,
      x2: ex2,
      y2: ey2,
      stepIndex: 3,
      role: PolyLayerRole.targetResult,
      isDashed: true,
      arrowEnd: true,
      activeOnSteps: const [3],
    ));

    final double angToV2 = math.atan2(v2.y - v1.y, v2.x - v1.x);
    final double angToV0 = math.atan2(v0.y - v1.y, v0.x - v1.x);
    double intSweep = angToV0 - angToV2;
    while (intSweep < 0) intSweep += 2 * math.pi;
    final double angExt = math.atan2(ey2 - v1.y, ex2 - v1.x);
    double extSweep = angToV2 - angExt;
    while (extSweep < 0) extSweep += 2 * math.pi;

    arcs.add(PolyGeomArc(
      cx: v1.x,
      cy: v1.y,
      radius: 0.78,
      startAngleRad: angToV2,
      sweepAngleRad: intSweep,
      stepIndex: 3,
      role: PolyLayerRole.highlightShape,
      label: 'Int ${fmt(eachInt)}°',
      activeOnSteps: const [3],
    ));
    arcs.add(PolyGeomArc(
      cx: v1.x,
      cy: v1.y,
      radius: 0.92,
      startAngleRad: angExt,
      sweepAngleRad: extSweep,
      stepIndex: 3,
      role: PolyLayerRole.targetResult,
      label: 'Ext ${fmt(eachExt)}°',
      labelRadiusOffset: 0.62,
      activeOnSteps: const [3],
    ));

    final List<PolyTheoremStep> steps = [
      PolyTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Polygon Naming Table (n = 3 to 20)',
        title: 'Step 1: Name the $n-Sided Polygon → **$name**!',
        description:
        '• A polygon with **\$n = $n\$** sides is called a **$name**.\n'
            '• When all $n\$ sides are equal and all $n\$ interior angles are equal, it is a **Regular $name**!',
        mathLinesLaTeX: ['n = $n \\implies \\mathbf{\\text{$name}}'],
        isRuleRecall: true,
      ),
      PolyTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Triangulation From One Vertex (n − 2 Triangles)',
        title: 'Step 2: Draw All Diagonals From One Corner → Splits Into \$(n - 2) = $vertexTris\$ Triangles!',
        description:
        '• Drawing non-crossing diagonals from one vertex splits ANY convex $n\$-gon into **\$n - 2 = $n - 2 = $vertexTris\$ triangles** (matching the textbook Table!).\n'
            '• Since each triangle holds **\$180^\\circ\$** (2 right angles), the total interior angle sum is **\$$vertexTris \\times 180^\\circ = ${fmt(sumDeg)}^\\circ\$** (which equals **\$$rightAnglesCount\$ right angles**)!',
        mathLinesLaTeX: [
          '\\text{Triangles} = n - 2 = $n - 2 = \\mathbf{$vertexTris}',
          '\\text{Interior Sum} = $vertexTris \\times 180^\\circ = $rightAnglesCount \\times 90^\\circ = \\mathbf{${fmt(sumDeg)}^\\circ}',
        ],
      ),
      PolyTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Regular Interior & Exterior Angles',
        title: 'Step 3: Divide Evenly by \$n = $n\$ to Find Each Regular Interior & Exterior Angle!',
        description:
        '• **Each Regular Interior Angle:** **\$\\frac{${fmt(sumDeg)}^\\circ}{$n} = ${fmt(eachInt)}^\\circ\$**.\n'
            '• **Each Regular Exterior Angle:** **\$\\frac{360^\\circ}{$n} = ${fmt(eachExt)}^\\circ\$**.\n'
            '• **Straight-Line Check:** **\$${fmt(eachInt)}^\\circ + ${fmt(eachExt)}^\\circ = 180^\\circ\$** ✓!',
        mathLinesLaTeX: [
          '\\text{Each Interior} = \\mathbf{${fmt(eachInt)}^\\circ}, \\qquad \\text{Each Exterior} = \\mathbf{${fmt(eachExt)}^\\circ}',
          '${fmt(eachInt)}^\\circ + ${fmt(eachExt)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark',
        ],
      ),
    ];

    final String hTex = '\\textbf{Polygon Explorer: } \\text{Regular $name } (n = $n)';
    return PolyTheoremResult(
      polyMode: 0,
      variant: 0,
      ruleRecallTitle: 'Table of Polygons & Triangulation Formula',
      ruleRecallBody:
      'Every convex $n\$-gon splits into **\$(n - 2)\$ triangles** from one vertex — giving interior sum **\$(n - 2) \\times 180^\\circ = (2n - 4) \\times 90^\\circ\$**!',
      finalAnswersLaTeX: {
        'Polygon Name': '\\mathbf{\\text{$name}} \\; (n=$n)',
        'Triangles (n − 2)': '\\mathbf{$vertexTris \\text{ triangles}}',
        'Interior Sum': '\\mathbf{${fmt(sumDeg)}^\\circ} \\; ($rightAnglesCount \\text{ right } \\angle\\text{s})',
        'Regular Int / Ext': '${fmt(eachInt)}^\\circ \\; / \\; ${fmt(eachExt)}^\\circ',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\textbf{$name ($n sides): } \\text{Sum} = ${fmt(sumDeg)}^\\circ, \\; \\text{Int} = ${fmt(eachInt)}^\\circ, \\; \\text{Ext} = ${fmt(eachExt)}^\\circ',
      ]),
      steps: steps,
      canvasData: PolyCanvasData(
        totalSteps: steps.length,
        fills: [PolyFilledRegion(vertices: verts, stepIndex: 1, role: PolyLayerRole.polygonEdge)],
        points: pts,
        lines: lines,
        arcs: arcs,
        headerLaTeX: hTex,
        subHeaderLaTeX: 'n - 2 = $vertexTris \\text{ triangles} \\implies \\text{Interior Sum} = ${fmt(sumDeg)}^\\circ',
        card1Title: 'Triangles',
        card1LaTeX: '$vertexTris',
        card2Title: 'Interior Sum',
        card2LaTeX: '\\mathbf{${fmt(sumDeg)}^\\circ}',
        card3Title: 'Each Int / Ext',
        card3LaTeX: '${fmt(eachInt)}^\\circ / ${fmt(eachExt)}^\\circ',
        bottomSummaryLaTeX: '\\text{$name } (n=$n): \\; \\text{Sum} = \\mathbf{${fmt(sumDeg)}^\\circ}, \\; \\text{Int} = ${fmt(eachInt)}^\\circ',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: FORMAL PROOFS STUDIO (THEOREMS 4 & 5 — 4-PART WAEC LAYOUT)
  // ===========================================================================
  static PolyTheoremResult _solveFormalProofStudio({required int variant}) {
    if (variant == 0) {
      // THEOREM 4: Sum of interior angles of an n-sided convex polygon = (2n - 4) right angles
      // Visualized on an octagon with interior point U joined to all n vertices (Fig. 13.33)!
      const int demoN = 8;
      final verts = _regularPolygonVerts(demoN, radius: 3.1);
      const labels = ['V', 'W', 'X', 'Y', 'Z', 'P', 'Q', 'R'];

      final List<PolyGeomPoint> pts = [
        const PolyGeomPoint(x: 0, y: 0, label: 'U', stepIndex: 2, labelDx: 0, labelDy: -18, isHighlight: true),
      ];
      final List<PolyGeomLine> lines = [];
      final List<PolyGeomArc> arcs = [];

      for (int i = 0; i < demoN; i++) {
        final a = verts[i];
        final b = verts[(i + 1) % demoN];
        pts.add(PolyGeomPoint(
          x: a.x,
          y: a.y,
          label: labels[i],
          stepIndex: 1,
          labelDx: a.x >= 0 ? 12 : -12,
          labelDy: a.y >= 0 ? -12 : 14,
        ));
        lines.add(PolyGeomLine(
          x1: a.x,
          y1: a.y,
          x2: b.x,
          y2: b.y,
          stepIndex: 1,
          role: PolyLayerRole.polygonEdge,
        ));
        // Spokes from interior point U to every vertex at Step 2!
        lines.add(PolyGeomLine(
          x1: 0,
          y1: 0,
          x2: a.x,
          y2: a.y,
          stepIndex: 2,
          role: PolyLayerRole.auxiliaryLine,
          isDashed: true,
          activeOnSteps: const [2, 3],
        ));
      }

      // Full 360° circle around U at Step 4 (subtract 4 right angles at U!)
      arcs.add(const PolyGeomArc(
        cx: 0,
        cy: 0,
        radius: 0.95,
        startAngleRad: 0,
        sweepAngleRad: 2 * math.pi,
        stepIndex: 4,
        role: PolyLayerRole.targetResult,
        label: '360° at U (4 Right ∠s)',
        labelRadiusOffset: 0.75,
        activeOnSteps: [4, 5],
      ));

      const proof = PolyFormalProof(
        theoremTitle: 'Theorem 4: Sum of Interior Angles of Any n-Sided Convex Polygon',
        statementWords: 'The sum of the interior angles of any n-sided convex polygon is (2n − 4) right angles, which equals (n − 2) × 180°.',
        givenLaTeX: '\\text{A convex polygon } VWXYZ\\dots \\text{ with } n \\text{ sides}',
        toProveLaTeX: '\\hat{V} + \\hat{W} + \\hat{X} + \\hat{Y} + \\dots = (2n - 4)\\text{ right angles}',
        constructionText: 'Pick any point U strictly inside the polygon and join U to every vertex V, W, X, Y, Z, ...',
        proofRows: [
          PolyProofRow(statementLaTeX: '\\text{Number of } \\triangle\\text{s formed around } U = n', reasonText: 'Each of the n sides forms one triangle with vertex U', stepIndex: 2),
          PolyProofRow(statementLaTeX: '\\text{Sum of angles of } 1 \\; \\triangle = 180^\\circ = 2\\text{ right angles}', reasonText: 'Theorem 1 (Sum of angles in a triangle)', stepIndex: 3),
          PolyProofRow(statementLaTeX: '\\therefore \\; \\text{Sum of angles of } n \\; \\triangle\\text{s} = 2n\\text{ right angles}', reasonText: 'Multiply 2 right angles by all n triangles', stepIndex: 3),
          PolyProofRow(statementLaTeX: '\\text{Sum of angles around point } U = 360^\\circ = 4\\text{ right angles}', reasonText: 'Angles at a point U are NOT polygon corner angles!', stepIndex: 4),
          PolyProofRow(statementLaTeX: '\\hat{V}+\\hat{W}+\\dots = 2n\\text{ right }\\angle\\text{s} - 4\\text{ right }\\angle\\text{s} = (2n - 4)\\text{ right }\\angle\\text{s}', reasonText: 'Subtract angles at U from total angles of all n triangles (Q.E.D.)', stepIndex: 5),
          PolyProofRow(statementLaTeX: '(2n - 4) \\times 90^\\circ = 2(n - 2) \\times 90^\\circ = (n - 2) \\times 180^\\circ', reasonText: 'Algebraic Bridge: Factor out 2 to match the (n − 2) triangles table!', stepIndex: 6),
        ],
      );

      final List<PolyTheoremStep> steps = const [
        PolyTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Given & To Prove',
          title: 'Step 1: State What Is Given (\$n\$-Sided Convex Polygon) & What We Must Prove',
          description:
          '• **Given:** Any convex polygon **\$VWXYZ\\dots\$** having **\$n\$** sides (and **\$n\$** vertices).\n'
              '• **To Prove:** The sum of all **\$n\$** interior angles equals **\$(2n - 4)\$ right angles**!',
          mathLinesLaTeX: ['\\text{To Prove: } \\hat{V} + \\hat{W} + \\hat{X} + \\dots = (2n - 4)\\text{ right angles}'],
          isRuleRecall: true,
        ),
        PolyTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Interior Point U Construction',
          title: 'Step 2: Pick Any Point \$U\$ Inside & Join \$U\$ to Every Vertex → Forms \$n\$ Triangles!',
          description:
          '• Place dot **\$U\$** inside the polygon and draw straight spokes from **\$U\$** to every corner **\$V, W, X, Y, Z, \\dots\$**.\n'
              '• Because each of the **\$n\$** sides serves as the base of one triangle meeting at **\$U\$**, this creates **EXACTLY \$n\$ triangles** (**\$\\triangle UVW, \\triangle UWX, \\dots\$**)!',
          mathLinesLaTeX: ['\\text{Total Triangles Inside Polygon} = \\mathbf{n}'],
        ),
        PolyTheoremStep(
          stepNumber: 3,
          ruleUsed: 'Theorem 1 × n Triangles',
          title: 'Step 3: Count ALL Angles Inside All \$n\$ Triangles = \$2n\$ Right Angles!',
          description:
          '• By Theorem 1, every single triangle has angle sum **\$180^\\circ = 2\\text{ right angles}\$**.\n'
              '• Therefore, all **\$n\$** triangles combined hold **\$n \\times 2 = \\mathbf{2n\\text{ right angles}}\$**!',
          mathLinesLaTeX: ['\\text{Total of } n \\text{ triangles} = n \\times 2\\text{ right angles} = \\mathbf{2n\\text{ right angles}}'],
        ),
        PolyTheoremStep(
          stepNumber: 4,
          ruleUsed: 'Angles at a Point U (360°)',
          title: 'Step 4: Spot the Extra Angles Clustered Around Centre \$U\$ = \$4\$ Right Angles!',
          description:
          '• Notice that **\$2n\$ right angles** includes ALL the polygon\'s outer corner angles PLUS the ring of angles meeting right around centre **\$U\$**!\n'
              '• Because the angles around point **\$U\$** make a full revolution, they sum to **\$360^\\circ = 4 \\times 90^\\circ = \\mathbf{4\\text{ right angles}}\$**.',
          mathLinesLaTeX: ['\\text{Sum of angles around } U = 360^\\circ = \\mathbf{4\\text{ right angles}}'],
        ),
        PolyTheoremStep(
          stepNumber: 5,
          ruleUsed: 'Subtract Centre Angles (Q.E.D.)',
          title: 'Step 5: Subtract the \$4\$ Right Angles at \$U\$ From \$2n\$ Right Angles!',
          description:
          '• Remove the extra angles at **\$U\$** so ONLY the polygon\'s own interior angles remain:\n'
              '• **\$\\text{Polygon Interior Sum} = (2n - 4)\\text{ right angles}\$** ✓ (Q.E.D.)!',
          mathLinesLaTeX: ['\\hat{V} + \\hat{W} + \\hat{X} + \\dots = \\mathbf{(2n - 4)\\text{ right angles}}'],
        ),
        PolyTheoremStep(
          stepNumber: 6,
          ruleUsed: 'Algebraic Bridge (Zero Skipped Steps!)',
          title: 'Step 6: Prove WHY \$(2n - 4) \\times 90^\\circ\$ Is Identical to \$(n - 2) \\times 180^\\circ\$!',
          description:
          '• Many students wonder why Table 13.1 uses **\$(n - 2)\$ triangles** while Theorem 4 proves **\$(2n - 4)\$ right angles**!\n'
              '• Watch: factor **\$2\$** out of **\$(2n - 4)\$** → **\$2(n - 2) \\times 90^\\circ = (n - 2) \\times (2 \\times 90^\\circ) = \\mathbf{(n - 2) \\times 180^\\circ}\$**! They are the **EXACT SAME formula**!',
          mathLinesLaTeX: [
            '(2n - 4) \\times 90^\\circ = 2(n - 2) \\times 90^\\circ = \\mathbf{(n - 2) \\times 180^\\circ} \\; \\checkmark',
          ],
        ),
      ];

      const String hTex = '\\textbf{Theorem 4 Formal Proof: } \\text{Interior Sum} = (2n - 4)\\text{ right }\\angle\\text{s}';
      return PolyTheoremResult(
        polyMode: 1,
        variant: 0,
        ruleRecallTitle: 'Theorem 4: Interior Angle Sum of Any n-Sided Convex Polygon',
        ruleRecallBody:
        'Both **\$(2n - 4) \\times 90^\\circ\$** and **\$(n - 2) \\times 180^\\circ\$** are identical! Knowing the **interior point \$U\$** proof unlocks full WAEC formal-proof marks.',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'In Right Angles': '\\mathbf{(2n - 4)\\text{ right angles}}',
          'In Degrees': '\\mathbf{(n - 2) \\times 180^\\circ}',
          'Algebraic Link': '(2n-4)\\times 90^\\circ = (n-2)\\times 180^\\circ',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const [
          '\\therefore \\; \\mathbf{\\text{Sum of Interior Angles} = (2n - 4)\\text{ right angles} = (n - 2)\\times 180^\\circ}',
        ]),
        steps: steps,
        canvasData: PolyCanvasData(
          totalSteps: steps.length,
          fills: [PolyFilledRegion(vertices: verts, stepIndex: 1, role: PolyLayerRole.polygonEdge)],
          points: pts,
          lines: lines,
          arcs: arcs,
          headerLaTeX: hTex,
          subHeaderLaTeX: 'n \\text{ triangles around } U \\; (2n \\text{ right }\\angle\\text{s}) - 4 \\text{ right }\\angle\\text{s at } U = (2n - 4)\\text{ right }\\angle\\text{s}',
          card1Title: 'n Triangles',
          card1LaTeX: '2n\\text{ right }\\angle\\text{s}',
          card2Title: 'At Point U',
          card2LaTeX: '-4\\text{ right }\\angle\\text{s}',
          card3Title: 'Proved Sum',
          card3LaTeX: '\\mathbf{(2n-4)\\times 90^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Interior Sum} = (2n - 4)\\text{ right angles} = (n - 2)\\times 180^\\circ}',
        ),
      );
    } else {
      // THEOREM 5: Sum of exterior angles of any convex polygon = 4 right angles (360°) (Fig. 13.34)
      const int demoN = 6;
      final verts = _regularPolygonVerts(demoN, radius: 2.5);
      const vLabels = ['V', 'W', 'X', 'Y', 'Z', 'N'];
      const extLabels = ['a', 'b', 'c', 'd', 'e', 'f'];

      final List<PolyGeomPoint> pts = [];
      final List<PolyGeomLine> lines = [];
      final List<PolyGeomArc> arcs = [];

      for (int i = 0; i < demoN; i++) {
        final prev = verts[(i - 1 + demoN) % demoN];
        final cur = verts[i];
        final nxt = verts[(i + 1) % demoN];
        pts.add(PolyGeomPoint(
          x: cur.x,
          y: cur.y,
          label: vLabels[i],
          stepIndex: 1,
          labelDx: cur.x >= 0 ? -14 : 14,
          labelDy: cur.y >= 0 ? 14 : -14,
        ));
        lines.add(PolyGeomLine(
          x1: cur.x,
          y1: cur.y,
          x2: nxt.x,
          y2: nxt.y,
          stepIndex: 1,
          role: PolyLayerRole.polygonEdge,
        ));

        // Extend edge (prev -> cur) straight past cur!
        final double dx = cur.x - prev.x;
        final double dy = cur.y - prev.y;
        final double len = math.sqrt(dx * dx + dy * dy);
        final double ex = cur.x + (dx / len) * 1.55;
        final double ey = cur.y + (dy / len) * 1.55;
        lines.add(PolyGeomLine(
          x1: cur.x,
          y1: cur.y,
          x2: ex,
          y2: ey,
          stepIndex: 2,
          role: PolyLayerRole.auxiliaryLine,
          arrowEnd: true,
          activeOnSteps: const [2, 3],
        ));

        final double angExt = math.atan2(ey - cur.y, ex - cur.x);
        final double angNext = math.atan2(nxt.y - cur.y, nxt.x - cur.x);
        double sw = angNext - angExt;
        while (sw < 0) sw += 2 * math.pi;
        arcs.add(PolyGeomArc(
          cx: cur.x,
          cy: cur.y,
          radius: 0.72,
          startAngleRad: angExt,
          sweepAngleRad: sw,
          stepIndex: 2,
          role: PolyLayerRole.targetResult,
          label: extLabels[i],
          labelRadiusOffset: 0.42,
          activeOnSteps: const [2, 3, 5],
        ));
      }

      const proof = PolyFormalProof(
        theoremTitle: 'Theorem 5: Sum of Exterior Angles of Any Convex Polygon',
        statementWords: 'The sum of the exterior angles of any convex polygon (taking one at each vertex in order) is 4 right angles (360°).',
        givenLaTeX: '\\text{Any convex } n\\text{-sided polygon } VWXYZ\\dots N \\text{ with each side extended}',
        toProveLaTeX: 'a + b + c + \\dots = 4\\text{ right angles } (360^\\circ)',
        constructionText: 'Produce (extend) every side of the polygon cyclically in the same direction to form exterior angles a, b, c, ... corresponding to interior angles V, W, X, ...',
        proofRows: [
          PolyProofRow(statementLaTeX: 'a + \\hat{V} = 2\\text{ right angles}, \\; b + \\hat{W} = 2\\text{ right angles}, \\; \\dots', reasonText: 'Adjacent angles on a straight line (180° = 2 right angles) at each of the n vertices', stepIndex: 3),
          PolyProofRow(statementLaTeX: '(a + b + c + \\dots) + (\\hat{V} + \\hat{W} + \\hat{X} + \\dots) = 2n\\text{ right angles}', reasonText: 'Add all n straight-line equations together (n × 2 = 2n right angles)', stepIndex: 3),
          PolyProofRow(statementLaTeX: '\\hat{V} + \\hat{W} + \\hat{X} + \\dots = (2n - 4)\\text{ right angles}', reasonText: 'Theorem 4 (Sum of interior angles of an n-sided convex polygon)', stepIndex: 4),
          PolyProofRow(statementLaTeX: 'a + b + c + \\dots = 2n - (2n - 4)\\text{ right angles}', reasonText: 'Subtract the interior sum from 2n right angles', stepIndex: 5),
          PolyProofRow(statementLaTeX: '= 2n - 2n + 4 = 4\\text{ right angles} = 360^\\circ', reasonText: 'Carefully expand minus bracket: −(−4) = +4! Notice 2n − 2n = 0! Q.E.D.', stepIndex: 5),
        ],
      );

      final List<PolyTheoremStep> steps = const [
        PolyTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Given & To Prove',
          title: 'Step 1: State What Is Given (\$n\$-Sided Convex Polygon) & What We Must Prove',
          description:
          '• **Given:** Any convex polygon with **\$n\$** sides and interior angles **\$\\hat{V}, \\hat{W}, \\hat{X}, \\dots\$**.\n'
              '• **To Prove:** The exterior angles **\$a + b + c + \\dots = 4\\text{ right angles} = 360^\\circ\$** (NO MATTER how many sides \$n\$ it has!).',
          mathLinesLaTeX: ['\\text{To Prove: } a + b + c + \\dots = 4\\text{ right angles } (360^\\circ)'],
          isRuleRecall: true,
        ),
        PolyTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Cyclic Side Extension',
          title: 'Step 2: Extend Every Side in Order Around the Polygon to Create Exterior Angles \$a, b, c, \\dots\$',
          description:
          '• Extend each side straight out in the **same cyclic direction** (like pinwheel blades!).\n'
              '• Each vertex now has one interior angle (**\$\\hat{V}, \\hat{W}, \\dots\$**) and one exterior angle (**\$a, b, \\dots\$**) sitting side-by-side on a straight line!',
          mathLinesLaTeX: ['\\text{At all } n \\text{ vertices: } \\text{Exterior} + \\text{Interior} = 180^\\circ = 2\\text{ right angles}'],
        ),
        PolyTheoremStep(
          stepNumber: 3,
          ruleUsed: 'Sum All n Straight-Line Pairs',
          title: 'Step 3: Add All \$n\$ Straight-Line Equations Together → \$2n\$ Right Angles!',
          description:
          '• Since **\$a + \\hat{V} = 2\\text{ right angles}\$**, **\$b + \\hat{W} = 2\\text{ right angles}\$**, ..., up to **\$n\$** equations:\n'
              '• Adding all **\$n\$** equations gives **\$(a + b + \\dots) + (\\hat{V} + \\hat{W} + \\dots) = 2n\\text{ right angles}\$**!',
          mathLinesLaTeX: ['(\\text{Sum of Exteriors}) + (\\text{Sum of Interiors}) = \\mathbf{2n\\text{ right angles}}'],
        ),
        PolyTheoremStep(
          stepNumber: 4,
          ruleUsed: 'Substitute Theorem 4',
          title: 'Step 4: Replace Sum of Interior Angles With \$(2n - 4)\$ Right Angles (Theorem 4)!',
          description:
          '• From **Theorem 4**, we already proved **\$\\hat{V} + \\hat{W} + \\dots = (2n - 4)\\text{ right angles}\$**.\n'
              '• Subtract **\$(2n - 4)\\text{ right angles}\$** from both sides (KEEP THE BRACKETS around **\$2n - 4\$**!):',
          mathLinesLaTeX: ['a + b + c + \\dots = 2n\\text{ right angles} - (2n - 4)\\text{ right angles}'],
        ),
        PolyTheoremStep(
          stepNumber: 5,
          ruleUsed: 'Expand Minus Bracket Cleanly! (Q.E.D.)',
          title: 'Step 5: Expand \$-(2n - 4) = -2n + 4\$ — Watch \$2n - 2n = 0\$ Cancel!',
          description:
          '• **Sign-Flip Alert (Zero Skipped Steps!):** Subtracting **\$(2n - 4)\$** flips **BOTH** signs inside the bracket: **\$-(+2n) = -2n\$** and **\$-(-4) = +4\$**!\n'
              '• Now **\$2n - 2n = 0\$** completely disappears (that is WHY the answer does NOT depend on \$n\$!), leaving **\$+4\\text{ right angles} = \\mathbf{360^\\circ}\$** ✓ (Q.E.D.)!',
          mathLinesLaTeX: [
            'a + b + c + \\dots = (2n - 2n + 4)\\text{ right angles}',
            '\\therefore \\; \\mathbf{a + b + c + \\dots = 4\\text{ right angles} = 360^\\circ} \\quad (\\text{Q.E.D.})',
          ],
        ),
      ];

      const String hTex = '\\textbf{Theorem 5 Formal Proof: } a + b + c + \\dots = 4\\text{ right }\\angle\\text{s} = 360^\\circ';
      return PolyTheoremResult(
        polyMode: 1,
        variant: 1,
        ruleRecallTitle: 'Theorem 5: Exterior Angle Sum Is ALWAYS 360° (For ANY Convex Polygon!)',
        ruleRecallBody:
        'Whether a convex polygon has 3 sides, 8 sides, or 100 sides, its exterior angles ALWAYS cancel out **\$2n - 2n\$** and sum to **\$4\\text{ right angles} = 360^\\circ\$**!',
        formalProof: proof,
        finalAnswersLaTeX: const {
          'Exterior Sum': '\\mathbf{4\\text{ right angles} = 360^\\circ}',
          'Key Cancellation': '2n - (2n - 4) = 2n - 2n + 4 = 4',
          'Independent of n': '\\text{True for EVERY convex } n\\text{-gon!}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const [
          '\\therefore \\; \\mathbf{a + b + c + \\dots = 4\\text{ right angles} = 360^\\circ} \\quad (\\text{Q.E.D.})',
        ]),
        steps: steps,
        canvasData: PolyCanvasData(
          totalSteps: steps.length,
          fills: [PolyFilledRegion(vertices: verts, stepIndex: 1, role: PolyLayerRole.polygonEdge)],
          points: pts,
          lines: lines,
          arcs: arcs,
          headerLaTeX: hTex,
          subHeaderLaTeX: '2n\\text{ right }\\angle\\text{s} - (2n - 4)\\text{ right }\\angle\\text{s} = 4\\text{ right }\\angle\\text{s} = 360^\\circ',
          card1Title: 'n Straight Pairs',
          card1LaTeX: '2n\\text{ right }\\angle\\text{s}',
          card2Title: 'Minus Interiors',
          card2LaTeX: '-(2n - 4)',
          card3Title: 'Proved Result',
          card3LaTeX: '\\mathbf{360^\\circ}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{a + b + c + \\dots = 4\\text{ right angles} = 360^\\circ}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 2: INTERIOR ANGLE SUM <-> NUMBER OF SIDES (Example 7, Ex. 13.4 #1–#3)
  // ===========================================================================
  static PolyTheoremResult _solveInteriorSumAndSides({
    required int variant,
    required String p1Raw,
  }) {
    final List<PolyTheoremStep> steps = [];
    late int n;
    late double sumDeg;

    if (variant == 0) {
      // Given n (or polygon name) -> Find Interior Angle Sum
      n = _parseSides(p1Raw);
      final String name = nameOfPolygon(n);
      final int twoN = 2 * n;
      final int rightAngs = twoN - 4;
      sumDeg = rightAngs * 90.0;

      steps.add(PolyTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Identify Number of Sides n',
        title: 'Step 1: State Number of Sides \$n = $n\$ ($name) & Write Theorem 4 Formula',
        description:
        '• A **$name** has **\$n = $n\$** sides.\n'
            '• By **Theorem 4**, Sum of interior angles **\$= (2n - 4) \\times 90^\\circ\$** (equivalently **\$(n - 2) \\times 180^\\circ\$**)!',
        mathLinesLaTeX: ['\\text{Sum of Interior Angles} = (2n - 4) \\times 90^\\circ'],
        isRuleRecall: true,
      ));
      steps.add(PolyTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Substitute n = $n & Multiply Inside Bracket First',
        title: 'Step 2: Substitute \$n = $n\$, Multiply \$2 \\times $n = $twoN\$, Then Subtract 4!',
        description:
        '• **Zero-Skipped-Step Order (BODMAS):** Multiply **\$2 \\times $n = $twoN\$** FIRST, then subtract **\$4\$** to get **\$$rightAngs\$ right angles**!',
        mathLinesLaTeX: [
          '= (2 \\times $n - 4) \\times 90^\\circ',
          '= ($twoN - 4) \\times 90^\\circ = \\mathbf{$rightAngs \\times 90^\\circ}',
        ],
      ));
      steps.add(PolyTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Final Multiplication & Alternative Formula Check',
        title: 'Step 3: Multiply \$$rightAngs \\times 90^\\circ = ${fmt(sumDeg)}^\\circ\$ & Cross-Check With \$(n - 2) \\times 180^\\circ\$!',
        description:
        '• **\$$rightAngs \\times 90^\\circ = \\mathbf{${fmt(sumDeg)}^\\circ}\$**!\n'
            '• **Fast Cross-Check:** **\$($n - 2) \\times 180^\\circ = ${n - 2} \\times 180^\\circ = \\mathbf{${fmt(sumDeg)}^\\circ}\$** ✓ — exact match!',
        mathLinesLaTeX: [
          '\\text{Sum} = $rightAngs \\times 90^\\circ = \\mathbf{${fmt(sumDeg)}^\\circ}',
          '\\text{Check: } ($n - 2) \\times 180^\\circ = ${n - 2} \\times 180^\\circ = \\mathbf{${fmt(sumDeg)}^\\circ} \\; \\checkmark',
        ],
      ));
    } else {
      // Variant 1: Given Interior Sum S° -> Find Number of Sides n (Ex. 13.4 #2, #3)
      sumDeg = _parsePos(p1Raw, 'Sum of Interior Angles (°)');
      if (sumDeg < 180.0 - 1e-6) {
        throw const FormatException(
          'Impossible Polygon! The smallest polygon is a triangle with interior angle sum 180°.',
        );
      }
      final double rightAngs = sumDeg / 90.0;
      final double nDouble = (rightAngs + 4.0) / 2.0;
      if ((nDouble - nDouble.roundToDouble()).abs() > 1e-6) {
        throw FormatException(
          'No convex polygon can have an interior angle sum of ${fmt(sumDeg)}°! The sum MUST be a multiple of 180° (e.g. 540°, 720°, 900°, 1080°, 2520°).',
        );
      }
      n = nDouble.round();
      final String name = nameOfPolygon(n);

      steps.add(PolyTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 4 Reverse Equation',
        title: 'Step 1: Set Theorem 4 Formula Equal to \$${fmt(sumDeg)}^\\circ\$',
        description:
        '• Write the interior angle sum formula and equate it to the given sum **\$${fmt(sumDeg)}^\\circ\$**:',
        mathLinesLaTeX: ['(2n - 4) \\times 90^\\circ = ${fmt(sumDeg)}^\\circ'],
        isRuleRecall: true,
      ));
      steps.add(PolyTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Divide Both Sides by 90°',
        title: 'Step 2: Divide Both Sides by \$90^\\circ\$ to Remove the Outer Multiplier!',
        description:
        '• Divide cleanly: **\$\\frac{${fmt(sumDeg)}^\\circ}{90^\\circ} = ${fmt(rightAngs)}\$** right angles!',
        mathLinesLaTeX: [
          '2n - 4 = \\frac{${fmt(sumDeg)}^\\circ}{90^\\circ} = \\mathbf{${fmt(rightAngs)}}',
        ],
      ));
      steps.add(PolyTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Add 4 & Divide by 2',
        title: 'Step 3: Add 4 to Both Sides, Then Divide by 2 to Unlock \$n = $n\$ ($name)!',
        description:
        '• Add **4** to both sides: **\$2n = ${fmt(rightAngs)} + 4 = ${fmt(rightAngs + 4)}\$**.\n'
            '• Divide by **2**: **\$n = \\frac{${fmt(rightAngs + 4)}}{2} = \\mathbf{$n}\$** sides (**$name**)!',
        mathLinesLaTeX: [
          '2n = ${fmt(rightAngs)} + 4 = ${fmt(rightAngs + 4)}',
          '\\therefore \\; n = \\frac{${fmt(rightAngs + 4)}}{2} = \\mathbf{$n\\text{ sides}} \\; (\\text{$name})',
        ],
      ));
    }

    final String name = nameOfPolygon(n);
    final verts = _regularPolygonVerts(n);
    final List<PolyGeomLine> lines = [];
    final List<PolyGeomPoint> pts = [];
    for (int i = 0; i < verts.length; i++) {
      final a = verts[i];
      final b = verts[(i + 1) % verts.length];
      lines.add(PolyGeomLine(x1: a.x, y1: a.y, x2: b.x, y2: b.y, stepIndex: 1, role: PolyLayerRole.polygonEdge));
      if (verts.length <= 12) {
        pts.add(PolyGeomPoint(
          x: a.x,
          y: a.y,
          label: String.fromCharCode(65 + i),
          stepIndex: 1,
          labelDx: a.x >= 0 ? 12 : -12,
          labelDy: a.y >= 0 ? -12 : 14,
        ));
      }
    }
    for (int i = 2; i < verts.length - 1; i++) {
      lines.add(PolyGeomLine(
        x1: verts[0].x,
        y1: verts[0].y,
        x2: verts[i].x,
        y2: verts[i].y,
        stepIndex: 2,
        role: PolyLayerRole.auxiliaryLine,
        isDashed: true,
      ));
    }

    final String hTex = variant == 0
        ? '\\textbf{Interior Sum of $name: } n = $n \\implies ${fmt(sumDeg)}^\\circ'
        : '\\textbf{Find Sides From Interior Sum: } S = ${fmt(sumDeg)}^\\circ \\implies n = $n';

    return PolyTheoremResult(
      polyMode: 2,
      variant: variant,
      ruleRecallTitle: 'Interior Sum Formula: (2n − 4) × 90° = (n − 2) × 180°',
      ruleRecallBody:
      'Forward: plug in **\$n\$** to find the total interior sum. Reverse: divide the sum by **\$90^\\circ\$**, add **4**, and divide by **2** to recover **\$n\$** cleanly!',
      finalAnswersLaTeX: {
        'Polygon Name': '\\mathbf{\\text{$name}}',
        'Number of Sides n': '\\mathbf{n = $n}',
        'Interior Sum': '\\mathbf{${fmt(sumDeg)}^\\circ}',
        'Right Angles': '${2 * n - 4} \\times 90^\\circ',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; n = \\mathbf{$n} \\; (\\text{$name}), \\quad \\text{Interior Sum} = \\mathbf{${fmt(sumDeg)}^\\circ}',
      ]),
      steps: steps,
      canvasData: PolyCanvasData(
        totalSteps: steps.length,
        fills: [PolyFilledRegion(vertices: verts, stepIndex: 1, role: PolyLayerRole.polygonEdge)],
        points: pts,
        lines: lines,
        headerLaTeX: hTex,
        subHeaderLaTeX: '($n - 2) \\times 180^\\circ = ${n - 2} \\times 180^\\circ = ${fmt(sumDeg)}^\\circ',
        card1Title: 'Sides (n)',
        card1LaTeX: '\\mathbf{$n}',
        card2Title: 'Triangles',
        card2LaTeX: '${n - 2}',
        card3Title: 'Interior Sum',
        card3LaTeX: '\\mathbf{${fmt(sumDeg)}^\\circ}',
        bottomSummaryLaTeX: '\\text{$name } (n = $n): \\; \\text{Interior Sum} = \\mathbf{${fmt(sumDeg)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: REGULAR POLYGON ANGLE <-> SIDES (Example 9, Ex. 13.4 #7, #10)
  // ===========================================================================
  static PolyTheoremResult _solveRegularAngleAndSides({
    required int variant,
    required String p1Raw,
    required String p2Raw,
  }) {
    final List<PolyTheoremStep> steps = [];
    late int n;
    late double eachInt;
    late double eachExt;
    String? algVar;
    double? algVal;
    String algExprTex = '';

    if (variant == 0) {
      // Given Each Interior Angle θ -> Find n (Example 9: 156° -> 15 sides; Ex. 13.4 #7: 150° -> 12 sides)
      eachInt = _parsePos(p1Raw, 'Each Interior Angle (°)');
      if (eachInt < 60.0 - 1e-6 || eachInt >= 180.0 - 1e-6) {
        throw const FormatException(
          'Each interior angle of a regular polygon must be at least 60° (equilateral triangle) and strictly less than 180°.',
        );
      }
      eachExt = 180.0 - eachInt;
      final double nDouble = 360.0 / eachExt;
      if ((nDouble - nDouble.roundToDouble()).abs() > 1e-5) {
        throw FormatException(
          'No regular polygon has each interior angle equal to ${fmt(eachInt)}° because exterior angle ${fmt(eachExt)}° does not divide 360° evenly (360 ÷ ${fmt(eachExt)} = ${fmt(nDouble)}).',
        );
      }
      n = nDouble.round();
      final String name = nameOfPolygon(n);

      steps.add(PolyTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Fast Exterior-Angle Shortcut (Straight Line 180°)',
        title: 'Step 1: Find Each Exterior Angle Using Straight Line (\$180^\\circ - ${fmt(eachInt)}^\\circ\$)!',
        description:
        '• At EVERY vertex of a regular polygon, **Interior Angle + Exterior Angle = \$180^\\circ\$**.\n'
            '• Subtract: **\$\\text{Each Exterior Angle} = 180^\\circ - ${fmt(eachInt)}^\\circ = \\mathbf{${fmt(eachExt)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\text{Exterior Angle} = 180^\\circ - ${fmt(eachInt)}^\\circ = \\mathbf{${fmt(eachExt)}^\\circ}'],
        isRuleRecall: true,
      ));
      steps.add(PolyTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 5 (Sum of EXTERIOR Angles = 360°)',
        title: 'Step 2: Divide \$360^\\circ\$ by Exterior Angle \$${fmt(eachExt)}^\\circ\$ to Find \$n = $n\$!',
        description:
        '• Remember **Theorem 5**: the sum of ALL **exterior** angles of ANY convex polygon is **\$360^\\circ\$**.\n'
            '• Because the polygon is regular, all $n\$ exterior angles are equal, so **\$n = \\frac{360^\\circ}{${fmt(eachExt)}^\\circ} = \\mathbf{$n\\text{ sides}}\$** (**$name**)!',
        mathLinesLaTeX: ['n = \\frac{360^\\circ}{${fmt(eachExt)}^\\circ} = \\mathbf{$n\\text{ sides}} \\; (\\text{$name})'],
      ));
      steps.add(PolyTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Alternative Interior-Formula Verification',
        title: 'Step 3: Cross-Check Using the Interior-Angle Formula \$\\frac{(n - 2)\\times 180^\\circ}{n}\$!',
        description:
        '• Plug **\$n = $n\$** back into **\$\\frac{($n - 2) \\times 180^\\circ}{$n} = \\frac{${(n - 2) * 180}^\\circ}{$n} = \\mathbf{${fmt(eachInt)}^\\circ}\$** ✓ — 100% verified!',
        mathLinesLaTeX: ['\\text{Check: } \\frac{($n - 2) \\times 180^\\circ}{$n} = \\frac{${(n - 2) * 180}^\\circ}{$n} = \\mathbf{${fmt(eachInt)}^\\circ} \\; \\checkmark'],
      ));
    } else if (variant == 1) {
      // Given Each Exterior Angle e -> Find n & Interior Angle
      eachExt = _parsePos(p1Raw, 'Each Exterior Angle (°)');
      if (eachExt > 120.0 + 1e-6) {
        throw const FormatException(
          'Each exterior angle of a regular polygon cannot exceed 120° (equilateral triangle).',
        );
      }
      final double nDouble = 360.0 / eachExt;
      if ((nDouble - nDouble.roundToDouble()).abs() > 1e-5) {
        throw FormatException(
          'Exterior angle ${fmt(eachExt)}° does not divide 360° into a whole number of sides (${fmt(nDouble)}).',
        );
      }
      n = nDouble.round();
      eachInt = 180.0 - eachExt;
      final String name = nameOfPolygon(n);

      steps.add(PolyTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 5 (Sum of Exterior Angles = 360°)',
        title: 'Step 1: Divide \$360^\\circ\$ by Exterior Angle \$${fmt(eachExt)}^\\circ\$ to Find \$n = $n\$!',
        description:
        '• Since all $n\$ exterior angles of a regular polygon are equal and sum to **\$360^\\circ\$**: **\$n = \\frac{360^\\circ}{${fmt(eachExt)}^\\circ} = $n\$** (**$name**)!',
        mathLinesLaTeX: ['n = \\frac{360^\\circ}{${fmt(eachExt)}^\\circ} = \\mathbf{$n\\text{ sides}} \\; (\\text{$name})'],
        isRuleRecall: true,
      ));
      steps.add(PolyTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Straight-Line Supplement (180°)',
        title: 'Step 2: Find Each Interior Angle & Total Interior Sum!',
        description:
        '• Each interior angle = **\$180^\\circ - ${fmt(eachExt)}^\\circ = ${fmt(eachInt)}^\\circ\$**.\n'
            '• Total interior sum = **\$$n \\times ${fmt(eachInt)}^\\circ = ${fmt(n * eachInt)}^\\circ\$**!',
        mathLinesLaTeX: [
          '\\text{Each Interior} = 180^\\circ - ${fmt(eachExt)}^\\circ = \\mathbf{${fmt(eachInt)}^\\circ}',
          '\\text{Interior Sum} = $n \\times ${fmt(eachInt)}^\\circ = \\mathbf{${fmt(n * eachInt)}^\\circ}',
        ],
      ));
    } else {
      // Variant 2: Ex. 13.4 #10 — Regular Polygon of (2A + 1) sides has Interior Angle 140° -> Find A!
      final sideExpr = _parseLinearExpr(p1Raw, 'Side-Count Expression (e.g. 2A + 1)');
      if (sideExpr.coeff.abs() < 1e-9 || sideExpr.varName == null) {
        throw const FormatException(
          'Please enter a linear expression for the number of sides (e.g. 2A + 1 or 3k - 2).',
        );
      }
      algVar = sideExpr.varName!;
      algExprTex = sideExpr.toLaTeX(algVar);
      eachInt = _parsePos(p2Raw, 'Each Interior Angle (°)');
      if (eachInt < 60.0 || eachInt >= 180.0) {
        throw const FormatException('Interior angle must be between 60° and 180°.');
      }
      eachExt = 180.0 - eachInt;
      final double nDouble = 360.0 / eachExt;
      if ((nDouble - nDouble.roundToDouble()).abs() > 1e-5) {
        throw FormatException(
          'Interior angle ${fmt(eachInt)}° gives exterior angle ${fmt(eachExt)}°, which does not divide 360° evenly!',
        );
      }
      n = nDouble.round();
      algVal = (n - sideExpr.constant) / sideExpr.coeff;
      final String name = nameOfPolygon(n);

      steps.add(PolyTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Find Exterior Angle First',
        title: 'Step 1: Convert Interior Angle \$${fmt(eachInt)}^\\circ\$ Into Exterior Angle \$${fmt(eachExt)}^\\circ\$!',
        description:
        '• Rather than wrestling with fractions right away, find each exterior angle first: **\$180^\\circ - ${fmt(eachInt)}^\\circ = ${fmt(eachExt)}^\\circ\$**!',
        mathLinesLaTeX: ['\\text{Each Exterior Angle} = 180^\\circ - ${fmt(eachInt)}^\\circ = \\mathbf{${fmt(eachExt)}^\\circ}'],
        isRuleRecall: true,
      ));
      steps.add(PolyTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Find Exact Number of Sides n',
        title: 'Step 2: Divide \$360^\\circ\$ by \$${fmt(eachExt)}^\\circ\$ to Find Exact Number of Sides \$n = $n\$!',
        description: '• **\$n = \\frac{360^\\circ}{${fmt(eachExt)}^\\circ} = \\mathbf{$n\\text{ sides}}\$** (**$name**)!',
        mathLinesLaTeX: ['n = \\frac{360^\\circ}{${fmt(eachExt)}^\\circ} = \\mathbf{$n}'],
      ));
      steps.add(PolyTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Solve Linear Equation for $algVar',
        title: 'Step 3: Equate \$$algExprTex = $n\$ & Solve Step-by-Step for \$$algVar\$!',
        description:
        '• Set the given side-count expression equal to **\$$n\$**: **\$$algExprTex = $n\$**.\n'
            '• Move the constant to RHS and divide by **\$${fmt(sideExpr.coeff)}\$** to unlock **\$$algVar = ${fmt(algVal)}\$**!',
        mathLinesLaTeX: [
          '$algExprTex = $n',
          '${fmt(sideExpr.coeff)}$algVar = $n ${sideExpr.constant >= 0 ? "- ${fmt(sideExpr.constant)}" : "+ ${fmt(sideExpr.constant.abs())}"} = ${fmt(n - sideExpr.constant)}',
          '\\therefore \\; $algVar = \\frac{${fmt(n - sideExpr.constant)}}{${fmt(sideExpr.coeff)}} = \\mathbf{${fmt(algVal)}}',
        ],
      ));
    }

    final String name = nameOfPolygon(n);
    final verts = _regularPolygonVerts(n);
    final List<PolyGeomLine> lines = [];
    for (int i = 0; i < verts.length; i++) {
      final a = verts[i];
      final b = verts[(i + 1) % verts.length];
      lines.add(PolyGeomLine(
        x1: a.x,
        y1: a.y,
        x2: b.x,
        y2: b.y,
        stepIndex: 1,
        role: PolyLayerRole.polygonEdge,
        equalTickMarks: n <= 12 ? 1 : 0,
      ));
    }
    // Extend side 0->1 to highlight exterior angle!
    final v0 = verts[0], v1 = verts[1], v2 = verts[2 % verts.length];
    final double dx = v1.x - v0.x, dy = v1.y - v0.y;
    final double l = math.sqrt(dx * dx + dy * dy);
    final double ex = v1.x + (dx / l) * 1.9;
    final double ey = v1.y + (dy / l) * 1.9;
    lines.add(PolyGeomLine(x1: v1.x, y1: v1.y, x2: ex, y2: ey, stepIndex: 1, role: PolyLayerRole.auxiliaryLine, isDashed: true, arrowEnd: true));

    final double angV2 = math.atan2(v2.y - v1.y, v2.x - v1.x);
    final double angV0 = math.atan2(v0.y - v1.y, v0.x - v1.x);
    double swInt = angV0 - angV2;
    while (swInt < 0) swInt += 2 * math.pi;
    final double angExt = math.atan2(ey - v1.y, ex - v1.x);
    double swExt = angV2 - angExt;
    while (swExt < 0) swExt += 2 * math.pi;

    final List<PolyGeomArc> arcs = [
      PolyGeomArc(cx: v1.x, cy: v1.y, radius: 0.78, startAngleRad: angV2, sweepAngleRad: swInt, stepIndex: 1, role: PolyLayerRole.highlightShape, label: '${fmt(eachInt)}°'),
      PolyGeomArc(cx: v1.x, cy: v1.y, radius: 0.92, startAngleRad: angExt, sweepAngleRad: swExt, stepIndex: 1, role: PolyLayerRole.targetResult, label: 'Ext ${fmt(eachExt)}°', labelRadiusOffset: 0.58),
    ];

    final String hTex = algVar != null
        ? '\\textbf{Regular Polygon ($algExprTex sides): } \\text{Int}=${fmt(eachInt)}^\\circ \\implies $algVar=${fmt(algVal!)}'
        : '\\textbf{Regular Polygon: } \\text{Int}=${fmt(eachInt)}^\\circ, \\; \\text{Ext}=${fmt(eachExt)}^\\circ \\implies n=$n';

    final Map<String, String> answers = {
      if (algVar != null && algVal != null) 'Solved $algVar': '\\mathbf{$algVar = ${fmt(algVal)}}',
      'Number of Sides n': '\\mathbf{n = $n} \\; (\\text{$name})',
      'Each Interior ∠': '${fmt(eachInt)}^\\circ',
      'Each Exterior ∠': '${fmt(eachExt)}^\\circ',
    };

    return PolyTheoremResult(
      polyMode: 3,
      variant: variant,
      ruleRecallTitle: 'Fast Regular-Polygon Shortcut: n = 360° ÷ Exterior Angle!',
      ruleRecallBody:
      'Whenever you know each **interior angle** of a regular polygon, subtract from **\$180^\\circ\$** to get the **exterior angle**, then divide **\$360^\\circ\$** by that exterior angle to get **\$n\$** in two seconds!',
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, steps, [
        if (algVar != null && algVal != null) '\\therefore \\; \\mathbf{$algVar = ${fmt(algVal)}} \\quad (n = $n\\text{ sides})',
        if (algVar == null) '\\therefore \\; \\mathbf{n = $n\\text{ sides}} \\; (\\text{$name})',
      ]),
      steps: steps,
      canvasData: PolyCanvasData(
        totalSteps: steps.length,
        fills: [PolyFilledRegion(vertices: verts, stepIndex: 1, role: PolyLayerRole.polygonEdge)],
        lines: lines,
        arcs: arcs,
        headerLaTeX: hTex,
        subHeaderLaTeX: 'n = 360^\\circ \\div ${fmt(eachExt)}^\\circ = $n \\; (\\text{$name})',
        card1Title: 'Exterior ∠',
        card1LaTeX: '${fmt(eachExt)}^\\circ',
        card2Title: 'Sides (n)',
        card2LaTeX: '\\mathbf{$n}',
        card3Title: algVar != null ? 'Solved $algVar' : 'Polygon',
        card3LaTeX: algVar != null ? '\\mathbf{${fmt(algVal!)}}' : '\\text{$name}',
        bottomSummaryLaTeX: algVar != null
            ? '$algExprTex = $n \\implies \\mathbf{$algVar = ${fmt(algVal!)}}'
            : '\\text{Regular $name: } \\mathbf{n = $n\\text{ sides}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: ALGEBRAIC INTERIOR / EXTERIOR POLYGON ANGLES (Ex. 8, Ex. 13.4 #4, #6, #9)
  // ===========================================================================
  static PolyTheoremResult _solveAlgebraicPolygonAngles({
    required int variant,
    required List<String> rawList,
  }) {
    final bool isExterior = variant == 1;
    final List<String> nonEmpty = rawList.where((s) => s.trim().isNotEmpty).toList();
    if (nonEmpty.length < 3) {
      throw const FormatException(
        'Please enter at least 3 angle expressions (a polygon has at least 3 sides!).',
      );
    }

    final int n = nonEmpty.length;
    final String name = nameOfPolygon(n);
    final List<_PolyLinearExpr> exprs = [
      for (int i = 0; i < n; i++) _parseLinearExpr(nonEmpty[i], 'Angle ${i + 1}'),
    ];

    String? vLetter;
    for (final e in exprs) {
      if (e.varName != null) {
        if (vLetter != null && vLetter != e.varName) {
          throw FormatException(
            'Use only ONE variable letter across all angles (found "$vLetter" and "${e.varName}").',
          );
        }
        vLetter = e.varName;
      }
    }
    final String v = vLetter ?? 'x';

    final double totC = exprs.fold(0.0, (s, e) => s + e.coeff);
    final double totK = exprs.fold(0.0, (s, e) => s + e.constant);
    if (totC.abs() < 1e-9) {
      throw const FormatException(
        'Include an unknown letter (like x or y) in at least one angle expression!',
      );
    }

    final double targetSum = isExterior ? 360.0 : (n - 2) * 180.0;
    final double rhs = targetSum - totK;
    final double solX = rhs / totC;
    final List<double> evals = exprs.map((e) => e.evaluate(solX)).toList();

    for (int i = 0; i < n; i++) {
      if (evals[i] <= 1e-6) {
        throw FormatException(
          'Solving gives $v = ${fmt(solX)}°, which makes Angle ${i + 1} = ${fmt(evals[i])}° (≤ 0°). Please check your expressions!',
        );
      }
    }

    final String eqRaw = exprs.map((e) => '(${e.toLaTeX(v)})^\\circ').join(' + ');
    final String groupedLeft = totK.abs() < 1e-9
        ? '${fmt(totC)}$v'
        : (totK > 0 ? '${fmt(totC)}$v + ${fmt(totK)}^\\circ' : '${fmt(totC)}$v - ${fmt(totK.abs())}^\\circ');

    final List<PolyTheoremStep> steps = [];
    steps.add(PolyTheoremStep(
      stepNumber: 1,
      ruleUsed: isExterior
          ? 'Theorem 5 (Exterior Sum = 360°)'
          : 'Theorem 4 (Interior Sum = (2n − 4) × 90°)',
      title: isExterior
          ? 'Step 1: Count Sides (\$n = $n\$, $name) & Set Exterior Sum Equal to \$360^\\circ\$!'
          : 'Step 1: Count Sides (\$n = $n\$, $name) & Calculate Target Interior Sum = \$${fmt(targetSum)}^\\circ\$!',
      description: isExterior
          ? '• There are **\$n = $n\$ exterior angles** ($name). By **Theorem 5**, the sum of exterior angles of ANY convex polygon is **\$4 \\times 90^\\circ = 360^\\circ\$**!'
          : '• There are **\$n = $n\$ interior angles** ($name). By **Theorem 4**, total interior sum = **\$(2($n) - 4) \\times 90^\\circ = ${2 * n - 4} \\times 90^\\circ = \\mathbf{${fmt(targetSum)}^\\circ}\$**!',
      mathLinesLaTeX: [
        if (!isExterior) '\\text{Target Sum} = (2 \\times $n - 4) \\times 90^\\circ = \\mathbf{${fmt(targetSum)}^\\circ}',
        '$eqRaw = ${fmt(targetSum)}^\\circ',
      ],
      isRuleRecall: true,
    ));

    steps.add(PolyTheoremStep(
      stepNumber: 2,
      ruleUsed: 'Remove Brackets & Collect Like Terms',
      title: 'Step 2: Group All \$$v\$-Terms Together & All Constant Numbers Together!',
      description:
      '• Combine the coefficients of **\$$v\$** (**\$${fmt(totC)}$v\$**) and combine all constants (**\$${fmt(totK)}^\\circ\$**):',
      mathLinesLaTeX: [
        '$groupedLeft = ${fmt(targetSum)}^\\circ',
        if (totK.abs() > 1e-9)
          '${fmt(totC)}$v = ${fmt(targetSum)}^\\circ ${totK > 0 ? "- ${fmt(totK)}^\\circ" : "+ ${fmt(totK.abs())}^\\circ"} = \\mathbf{${fmt(rhs)}^\\circ}',
      ],
    ));

    steps.add(PolyTheoremStep(
      stepNumber: 3,
      ruleUsed: 'Divide by Coefficient',
      title: 'Step 3: Divide Both Sides by \$${fmt(totC)}\$ to Solve for \$$v\$!',
      description: '• Divide cleanly: **\$$v = \\frac{${fmt(rhs)}^\\circ}{${fmt(totC)}} = \\mathbf{${fmt(solX)}^\\circ}\$**!',
      mathLinesLaTeX: ['$v = \\frac{${fmt(rhs)}^\\circ}{${fmt(totC)}} = \\mathbf{${fmt(solX)}^\\circ}'],
    ));

    final List<String> subLines = [
      for (int i = 0; i < n; i++)
        '\\angle ${i + 1}: \\; ${exprs[i].toLaTeX(v)} = \\mathbf{${fmt(evals[i])}^\\circ}',
      '\\text{Check Sum: } ${evals.map((a) => '${fmt(a)}^\\circ').join(' + ')} = \\mathbf{${fmt(targetSum)}^\\circ} \\; \\checkmark',
    ];
    steps.add(PolyTheoremStep(
      stepNumber: 4,
      ruleUsed: 'Substitute Back & Verify Every Angle!',
      title: 'Step 4: Substitute \$$v = ${fmt(solX)}^\\circ\$ Into EVERY Angle & Verify Total = \$${fmt(targetSum)}^\\circ\$!',
      description: '• Substitute **\$$v = ${fmt(solX)}^\\circ\$** back into each expression so you have every single angle ready for full exam marks!',
      mathLinesLaTeX: subLines,
    ));

    // Draw labelled polygon diagram showing every solved angle!
    final verts = _regularPolygonVerts(n, radius: 2.8);
    final List<PolyGeomPoint> pts = [];
    final List<PolyGeomLine> lines = [];
    final List<PolyGeomArc> arcs = [];

    for (int i = 0; i < n; i++) {
      final prev = verts[(i - 1 + n) % n];
      final cur = verts[i];
      final nxt = verts[(i + 1) % n];
      lines.add(PolyGeomLine(x1: cur.x, y1: cur.y, x2: nxt.x, y2: nxt.y, stepIndex: 1, role: PolyLayerRole.polygonEdge));
      pts.add(PolyGeomPoint(
        x: cur.x,
        y: cur.y,
        label: String.fromCharCode(65 + i),
        stepIndex: 1,
        labelDx: cur.x >= 0 ? 12 : -12,
        labelDy: cur.y >= 0 ? -12 : 14,
      ));

      if (isExterior) {
        final double dx = cur.x - prev.x, dy = cur.y - prev.y;
        final double l = math.sqrt(dx * dx + dy * dy);
        final double ex = cur.x + (dx / l) * 1.45;
        final double ey = cur.y + (dy / l) * 1.45;
        lines.add(PolyGeomLine(x1: cur.x, y1: cur.y, x2: ex, y2: ey, stepIndex: 1, role: PolyLayerRole.auxiliaryLine, arrowEnd: true));
        final double angExt = math.atan2(ey - cur.y, ex - cur.x);
        final double angNxt = math.atan2(nxt.y - cur.y, nxt.x - cur.x);
        double sw = angNxt - angExt;
        while (sw < 0) sw += 2 * math.pi;
        arcs.add(PolyGeomArc(
          cx: cur.x,
          cy: cur.y,
          radius: 0.68,
          startAngleRad: angExt,
          sweepAngleRad: sw,
          stepIndex: 1,
          role: PolyLayerRole.targetResult,
          label: '${fmt(evals[i])}°',
          labelRadiusOffset: 0.45,
          activeOnSteps: const [4],
        ));
      } else {
        final double angNxt = math.atan2(nxt.y - cur.y, nxt.x - cur.x);
        final double angPrv = math.atan2(prev.y - cur.y, prev.x - cur.x);
        double sw = angPrv - angNxt;
        while (sw < 0) sw += 2 * math.pi;
        arcs.add(PolyGeomArc(
          cx: cur.x,
          cy: cur.y,
          radius: 0.72,
          startAngleRad: angNxt,
          sweepAngleRad: sw,
          stepIndex: 1,
          role: PolyLayerRole.highlightShape,
          label: '${fmt(evals[i])}°',
          labelRadiusOffset: 0.42,
          activeOnSteps: const [4],
        ));
      }
    }

    final String kind = isExterior ? 'Exterior' : 'Interior';
    final String hTex = '\\textbf{$name $kind Algebra: } $groupedLeft = ${fmt(targetSum)}^\\circ';
    return PolyTheoremResult(
      polyMode: 4,
      variant: variant,
      ruleRecallTitle: '$name ($n Sides) — $kind Angle Equation',
      ruleRecallBody: isExterior
          ? 'All $n\$ exterior angles sum to **\$360^\\circ\$** (Theorem 5). Group like terms, solve for **\$$v\$**, and substitute back!'
          : 'All $n\$ interior angles of a $name sum to **\$($n - 2) \\times 180^\\circ = ${fmt(targetSum)}^\\circ\$** (Theorem 4).',
      finalAnswersLaTeX: {
        'Solved $v': '\\mathbf{$v = ${fmt(solX)}^\\circ}',
        'All $n Angles': evals.map((a) => '${fmt(a)}^\\circ').join(', \\; '),
        'Sum Check': '\\mathbf{${fmt(targetSum)}^\\circ} \\; \\checkmark',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\mathbf{$v = ${fmt(solX)}^\\circ}',
        ...subLines,
      ]),
      steps: steps,
      canvasData: PolyCanvasData(
        totalSteps: steps.length,
        fills: [PolyFilledRegion(vertices: verts, stepIndex: 1, role: PolyLayerRole.polygonEdge)],
        points: pts,
        lines: lines,
        arcs: arcs,
        headerLaTeX: hTex,
        subHeaderLaTeX: '$v = ${fmt(solX)}^\\circ \\implies ${evals.map((a) => '${fmt(a)}^\\circ').join(', \\; ')}',
        card1Title: 'Polygon',
        card1LaTeX: '\\text{$name } ($n)',
        card2Title: 'Target Sum',
        card2LaTeX: '${fmt(targetSum)}^\\circ',
        card3Title: 'Solved $v',
        card3LaTeX: '\\mathbf{${fmt(solX)}^\\circ}',
        bottomSummaryLaTeX: '$v = \\mathbf{${fmt(solX)}^\\circ} \\quad (\\text{Total} = ${fmt(targetSum)}^\\circ \\; \\checkmark)',
      ),
    );
  }

  // ===========================================================================
  // MODE 5: PARTIALLY EQUAL ANGLES & MISSING-EXTERIOR BRIDGE (Ex. 10, Ex. 13.4 #5, #8)
  // ===========================================================================
  static PolyTheoremResult _solvePartiallyEqualOrBridge({
    required int variant,
    required List<String> rawList,
  }) {
    final List<PolyTheoremStep> steps = [];

    if (variant == 0) {
      // Example 10 & WAEC Ex. 13.4 #8: n-gon with 1 known angle + remaining (n - 1) equal angles!
      final int n = _parseSides(rawList[0]);
      final double knownAng = _parsePos(rawList[1], 'One Known Interior Angle (°)');
      final String name = nameOfPolygon(n);
      final int remCount = n - 1;
      final double totalSum = (n - 2) * 180.0;
      if (knownAng >= totalSum - 1e-6) {
        throw FormatException('Known angle (${fmt(knownAng)}°) must be strictly less than the polygon interior sum (${fmt(totalSum)}°).');
      }
      final double remSum = totalSum - knownAng;
      final double eachEqual = remSum / remCount;

      steps.add(PolyTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Model Remaining Equal Angles',
        title: 'Step 1: Let Each of the Remaining \$$remCount\$ Equal Angles Be \$x\$ & Find Total Sum of the $name!',
        description:
        '• A **$name** has **\$n = $n\$** sides and **$n\$** angles: ONE angle is **\$${fmt(knownAng)}^\\circ\$**, leaving **\$$n - 1 = $remCount\$ equal angles** (call each **\$x\$**).\n'
            '• By **Theorem 4**, total interior sum = **\$(2 \\times $n - 4) \\times 90^\\circ = ${2 * n - 4} \\times 90^\\circ = \\mathbf{${fmt(totalSum)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '${remCount}x + ${fmt(knownAng)}^\\circ = (2 \\times $n - 4) \\times 90^\\circ',
          '${remCount}x + ${fmt(knownAng)}^\\circ = \\mathbf{${fmt(totalSum)}^\\circ}',
        ],
        isRuleRecall: true,
      ));
      steps.add(PolyTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Subtract Known Angle',
        title: 'Step 2: Subtract \$${fmt(knownAng)}^\\circ\$ From \$${fmt(totalSum)}^\\circ\$!',
        description:
        '• Subtract **\$${fmt(knownAng)}^\\circ\$** from both sides: **\$${remCount}x = ${fmt(totalSum)}^\\circ - ${fmt(knownAng)}^\\circ = ${fmt(remSum)}^\\circ\$**!',
        mathLinesLaTeX: ['${remCount}x = ${fmt(totalSum)}^\\circ - ${fmt(knownAng)}^\\circ = \\mathbf{${fmt(remSum)}^\\circ}'],
      ));
      steps.add(PolyTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Divide by (n − 1) = $remCount',
        title: 'Step 3: Divide by \$$remCount\$ to Find Each Equal Angle \$x = ${fmt(eachEqual)}^\\circ\$!',
        description:
        '• Divide cleanly: **\$x = \\frac{${fmt(remSum)}^\\circ}{$remCount} = \\mathbf{${fmt(eachEqual)}^\\circ}\$**!\n'
            '• **Verification:** **\$${fmt(knownAng)}^\\circ + $remCount(${fmt(eachEqual)}^\\circ) = ${fmt(totalSum)}^\\circ\$** ✓!',
        mathLinesLaTeX: [
          'x = \\frac{${fmt(remSum)}^\\circ}{$remCount} = \\mathbf{${fmt(eachEqual)}^\\circ}',
          '\\text{Check: } ${fmt(knownAng)}^\\circ + $remCount \\times ${fmt(eachEqual)}^\\circ = \\mathbf{${fmt(totalSum)}^\\circ} \\; \\checkmark',
        ],
      ));

      final verts = _regularPolygonVerts(n, radius: 2.9);
      final List<PolyGeomLine> lines = [];
      final List<PolyGeomArc> arcs = [];
      for (int i = 0; i < verts.length; i++) {
        final prev = verts[(i - 1 + verts.length) % verts.length];
        final cur = verts[i];
        final nxt = verts[(i + 1) % verts.length];
        lines.add(PolyGeomLine(x1: cur.x, y1: cur.y, x2: nxt.x, y2: nxt.y, stepIndex: 1, role: PolyLayerRole.polygonEdge));
        if (verts.length <= 10) {
          final double angNxt = math.atan2(nxt.y - cur.y, nxt.x - cur.x);
          final double angPrv = math.atan2(prev.y - cur.y, prev.x - cur.x);
          double sw = angPrv - angNxt;
          while (sw < 0) sw += 2 * math.pi;
          arcs.add(PolyGeomArc(
            cx: cur.x,
            cy: cur.y,
            radius: 0.68,
            startAngleRad: angNxt,
            sweepAngleRad: sw,
            stepIndex: 1,
            role: i == 0 ? PolyLayerRole.highlightShape : PolyLayerRole.targetResult,
            label: i == 0 ? '${fmt(knownAng)}°' : '${fmt(eachEqual)}°',
            labelRadiusOffset: 0.42,
            activeOnSteps: i == 0 ? const [2] : const [3],
          ));
        }
      }

      final String hTex = '\\textbf{$name ($n sides): } ${remCount}x + ${fmt(knownAng)}^\\circ = ${fmt(totalSum)}^\\circ';
      return PolyTheoremResult(
        polyMode: 5,
        variant: 0,
        ruleRecallTitle: 'Partially Equal Polygon Angles Strategy',
        ruleRecallBody:
        'Find the total interior sum **\$(2n - 4) \\times 90^\\circ\$**, subtract the one different angle, and divide evenly by the remaining **\$(n - 1)\$** equal angles!',
        finalAnswersLaTeX: {
          'Each Remaining Angle x': '\\mathbf{${fmt(eachEqual)}^\\circ}',
          'Total Interior Sum': '${fmt(totalSum)}^\\circ',
          'Check': '${fmt(knownAng)}^\\circ + $remCount(${fmt(eachEqual)}^\\circ) = ${fmt(totalSum)}^\\circ \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\mathbf{x = ${fmt(eachEqual)}^\\circ}',
        ]),
        steps: steps,
        canvasData: PolyCanvasData(
          totalSteps: steps.length,
          fills: [PolyFilledRegion(vertices: verts, stepIndex: 1, role: PolyLayerRole.polygonEdge)],
          lines: lines,
          arcs: arcs,
          headerLaTeX: hTex,
          subHeaderLaTeX: '${remCount}x = ${fmt(remSum)}^\\circ \\implies x = ${fmt(eachEqual)}^\\circ',
          card1Title: 'Total Sum',
          card1LaTeX: '${fmt(totalSum)}^\\circ',
          card2Title: 'Remaining ($remCount∠s)',
          card2LaTeX: '${fmt(remSum)}^\\circ',
          card3Title: 'Each Equal x',
          card3LaTeX: '\\mathbf{${fmt(eachEqual)}^\\circ}',
          bottomSummaryLaTeX: '\\text{Each of the } $remCount \\text{ equal angles} = \\mathbf{${fmt(eachEqual)}^\\circ}',
        ),
      );
    } else {
      // Variant 1: (n - 1) Known Interior Angles -> Find Missing Interior Angle & Its Exterior Angle (Ex. 13.4 #5!)
      final List<String> nonEmpty = rawList.where((s) => s.trim().isNotEmpty).toList();
      if (nonEmpty.length < 2) {
        throw const FormatException(
          'Please enter at least 2 known interior angles (e.g. 98, 72, 105 for a quadrilateral).',
        );
      }
      final List<double> known = [
        for (int i = 0; i < nonEmpty.length; i++)
          _parsePos(nonEmpty[i], 'Known Angle ${i + 1}'),
      ];
      final int n = known.length + 1;
      final String name = nameOfPolygon(n);
      final double totalSum = (n - 2) * 180.0;
      final double knownSum = known.fold(0.0, (a, b) => a + b);
      if (knownSum >= totalSum - 1e-6) {
        throw FormatException(
          'Impossible $name! Known angles already sum to ${fmt(knownSum)}° (≥ ${fmt(totalSum)}°).',
        );
      }
      final double missingInt = totalSum - knownSum;
      final double missingExt = 180.0 - missingInt;
      final String knownEq = known.map((a) => '${fmt(a)}^\\circ').join(' + ');

      steps.add(PolyTheoremStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 4 ($name Interior Sum)',
        title: 'Step 1: Find Total Interior Sum of the $n-Sided $name = \$${fmt(totalSum)}^\\circ\$!',
        description:
        '• With **${known.length} known angles** plus **1 missing angle**, this polygon has **\$n = $n\$** sides (**$name**).\n'
            '• Total interior sum = **\$($n - 2) \\times 180^\\circ = \\mathbf{${fmt(totalSum)}^\\circ}\$**!',
        mathLinesLaTeX: ['$knownEq + \\text{Missing Int} = ${fmt(totalSum)}^\\circ'],
        isRuleRecall: true,
      ));
      steps.add(PolyTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Add Known Angles & Subtract',
        title: 'Step 2: Add the Known Angles (\$${fmt(knownSum)}^\\circ\$) & Subtract From \$${fmt(totalSum)}^\\circ\$!',
        description:
        '• Sum of known angles = **\$$knownEq = ${fmt(knownSum)}^\\circ\$**.\n'
            '• Missing interior angle = **\$${fmt(totalSum)}^\\circ - ${fmt(knownSum)}^\\circ = \\mathbf{${fmt(missingInt)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '\\text{Missing Interior Angle} = ${fmt(totalSum)}^\\circ - ${fmt(knownSum)}^\\circ = \\mathbf{${fmt(missingInt)}^\\circ}',
        ],
      ));
      steps.add(PolyTheoremStep(
        stepNumber: 3,
        ruleUsed: 'Straight-Line Bridge to Exterior Angle (180°)',
        title: 'Step 3: Subtract Missing Interior Angle From \$180^\\circ\$ to Find Its Exterior Angle!',
        description:
        '• Because an interior angle and its adjacent exterior angle form a **straight line (\$180^\\circ\$)**:\n'
            '• **\$\\text{Exterior Angle} = 180^\\circ - ${fmt(missingInt)}^\\circ = \\mathbf{${fmt(missingExt)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '\\text{Exterior Angle} = 180^\\circ - ${fmt(missingInt)}^\\circ = \\mathbf{${fmt(missingExt)}^\\circ}',
        ],
      ));

      final verts = _regularPolygonVerts(n, radius: 2.8);
      final List<PolyGeomLine> lines = [];
      final List<PolyGeomArc> arcs = [];
      for (int i = 0; i < n; i++) {
        final cur = verts[i];
        final nxt = verts[(i + 1) % n];
        lines.add(PolyGeomLine(x1: cur.x, y1: cur.y, x2: nxt.x, y2: nxt.y, stepIndex: 1, role: PolyLayerRole.polygonEdge));
      }
      // Highlight missing vertex 1 with both interior & extended exterior angle!
      final v0 = verts[0], v1 = verts[1], v2 = verts[2 % n];
      final double dx = v1.x - v0.x, dy = v1.y - v0.y;
      final double l = math.sqrt(dx * dx + dy * dy);
      final double ex = v1.x + (dx / l) * 1.9;
      final double ey = v1.y + (dy / l) * 1.9;
      lines.add(PolyGeomLine(x1: v1.x, y1: v1.y, x2: ex, y2: ey, stepIndex: 3, role: PolyLayerRole.auxiliaryLine, isDashed: true, arrowEnd: true, activeOnSteps: const [3]));

      final double angV2 = math.atan2(v2.y - v1.y, v2.x - v1.x);
      final double angV0 = math.atan2(v0.y - v1.y, v0.x - v1.x);
      double swInt = angV0 - angV2;
      while (swInt < 0) swInt += 2 * math.pi;
      final double angExt = math.atan2(ey - v1.y, ex - v1.x);
      double swExt = angV2 - angExt;
      while (swExt < 0) swExt += 2 * math.pi;

      arcs.add(PolyGeomArc(cx: v1.x, cy: v1.y, radius: 0.78, startAngleRad: angV2, sweepAngleRad: swInt, stepIndex: 2, role: PolyLayerRole.highlightShape, label: 'Int ${fmt(missingInt)}°', activeOnSteps: const [2]));
      arcs.add(PolyGeomArc(cx: v1.x, cy: v1.y, radius: 0.92, startAngleRad: angExt, sweepAngleRad: swExt, stepIndex: 3, role: PolyLayerRole.targetResult, label: 'Ext ${fmt(missingExt)}°', labelRadiusOffset: 0.58, activeOnSteps: const [3]));

      final String hTex = '\\textbf{Missing Interior \\& Exterior Bridge ($name): } ${fmt(missingInt)}^\\circ \\to ${fmt(missingExt)}^\\circ';
      return PolyTheoremResult(
        polyMode: 5,
        variant: 1,
        ruleRecallTitle: '2-Step Exam Bridge: Find Missing Interior First → Subtract From 180°!',
        ruleRecallBody:
        'Always read the final exam question carefully! Once you find the missing **interior** angle, subtract it from **\$180^\\circ\$** if the question asks for its **exterior** angle.',
        finalAnswersLaTeX: {
          'Missing Interior ∠': '\\mathbf{${fmt(missingInt)}^\\circ}',
          'Its Exterior ∠': '\\mathbf{${fmt(missingExt)}^\\circ}',
          'Known Sum': '${fmt(knownSum)}^\\circ \\; (\\text{Total } ${fmt(totalSum)}^\\circ)',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\text{Missing Interior} = \\mathbf{${fmt(missingInt)}^\\circ}, \\quad \\text{Exterior Angle} = \\mathbf{${fmt(missingExt)}^\\circ}',
        ]),
        steps: steps,
        canvasData: PolyCanvasData(
          totalSteps: steps.length,
          fills: [PolyFilledRegion(vertices: verts, stepIndex: 1, role: PolyLayerRole.polygonEdge)],
          lines: lines,
          arcs: arcs,
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Interior} = ${fmt(missingInt)}^\\circ \\implies \\text{Exterior} = 180^\\circ - ${fmt(missingInt)}^\\circ = ${fmt(missingExt)}^\\circ',
          card1Title: 'Known Sum',
          card1LaTeX: '${fmt(knownSum)}^\\circ',
          card2Title: 'Missing Int',
          card2LaTeX: '\\mathbf{${fmt(missingInt)}^\\circ}',
          card3Title: 'Exterior ∠',
          card3LaTeX: '\\mathbf{${fmt(missingExt)}^\\circ}',
          bottomSummaryLaTeX: '\\text{Missing Interior} = ${fmt(missingInt)}^\\circ, \\quad \\mathbf{\\text{Exterior Angle} = ${fmt(missingExt)}^\\circ}',
        ),
      );
    }
  }
}