import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'quadrilaterals_models.dart';

class QuadrilateralsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC QUADRILATERAL & RATIO PRESETS (Zero page references)
  // ===========================================================================
  static const List<QuadConstPreset> examPresets = [
    // Mode 0: Square & Rectangle
    QuadConstPreset(
      chipLabel: "Rectangle: PQRS (6 cm × 4 cm)",
      quadMode: 0,
      variant: 0,
      labels: "P,Q,R,S",
      p1: "6",
      p2: "4",
    ),
    QuadConstPreset(
      chipLabel: "Square: ABCD (Side 4 cm × 4 cm)",
      quadMode: 0,
      variant: 1,
      labels: "A,B,C,D",
      p1: "4",
    ),

    // Mode 1: Rhombus
    QuadConstPreset(
      chipLabel: "Rhombus (Diagonals): 6 cm & 4 cm",
      quadMode: 1,
      variant: 0,
      labels: "A,B,C,D",
      p1: "6",
      p2: "4",
    ),
    QuadConstPreset(
      chipLabel: "Rhombus (Side & Angle): 5 cm, 60°",
      quadMode: 1,
      variant: 1,
      labels: "A,B,C,D",
      p1: "5",
      p2: "60",
    ),

    // Mode 2: Parallelogram
    QuadConstPreset(
      chipLabel: "Parallelogram (Diagonals): 8 cm, 6 cm at 60°",
      quadMode: 2,
      variant: 0,
      labels: "P,Q,R,S",
      p1: "8",
      p2: "6",
      p3: "60",
    ),
    QuadConstPreset(
      chipLabel: "Parallelogram (2 Sides & Angle): 6.4, 4.7 cm, 120°",
      quadMode: 2,
      variant: 1,
      labels: "P,Q,R,S",
      p1: "6.4",
      p2: "4.7",
      p3: "120",
    ),

    // Mode 3: Kite
    QuadConstPreset(
      chipLabel: "Kite (Axis & Angles): |BD|=8 cm, ∠B=90°, ∠D=60°",
      quadMode: 3,
      variant: 0,
      labels: "A,B,C,D",
      p1: "8",
      p2: "90",
      p3: "60",
    ),
    QuadConstPreset(
      chipLabel: "Kite (Both Diagonals): 10 cm & 6 cm (Split at 3 cm)",
      quadMode: 3,
      variant: 1,
      labels: "A,B,C,D",
      p1: "10",
      p2: "6",
      p3: "3",
    ),

    // Mode 4: Trapezium
    QuadConstPreset(
      chipLabel: "Trapezium (Height): Parallel 5 & 2 cm, h=3 cm, 45°",
      quadMode: 4,
      variant: 0,
      labels: "P,Q,R,S",
      p1: "5",
      p2: "2",
      p3: "3",
      p4: "45",
    ),
    QuadConstPreset(
      chipLabel: "Trapezium (Slant Side): Parallel 8 & 4 cm, Slant 6 cm, 30°",
      quadMode: 4,
      variant: 1,
      labels: "P,Q,R,S",
      p1: "8",
      p2: "4",
      p3: "6",
      p4: "30",
    ),

    // Mode 5: Irregular / General Quadrilateral
    QuadConstPreset(
      chipLabel: "Irregular Quad (4 Sides + ∠): 8, 6, 60°, 6, 7 cm",
      quadMode: 5,
      variant: 0,
      labels: "S,R,Q,P",
      p1: "8",
      p2: "6",
      p3: "60",
      p4: "6",
      p5: "7",
    ),
    QuadConstPreset(
      chipLabel: "Irregular Quad (4 Sides + Diag): 11, 6, Diag 9, 5, 8 cm",
      quadMode: 5,
      variant: 1,
      labels: "O,P,M,N",
      p1: "11",
      p2: "6",
      p3: "9",
      p4: "5",
      p5: "8",
    ),
    QuadConstPreset(
      chipLabel: "Irregular Quad (Diag Angle): |AB|=4, ∠CAB=30°, 5, 3.5, 5 cm",
      quadMode: 5,
      variant: 2,
      labels: "A,B,C,D",
      p1: "4",
      p2: "30",
      p3: "5",
      p4: "3.5",
      p5: "5",
    ),

    // Mode 6: WAEC Line-Ratio Division
    QuadConstPreset(
      chipLabel: "WAEC Ratio 8:2 + Perp: ΔABC (8, 6 cm, 60°) → Find |DP|",
      quadMode: 6,
      variant: 0,
      labels: "B,C,A",
      p1: "8",
      p2: "6",
      p3: "60",
      p4: "8",
      p5: "2",
      includePerpInRatio: true,
    ),
    QuadConstPreset(
      chipLabel: "Divide Segment 10.2 cm in Ratio 2 : 3",
      quadMode: 6,
      variant: 1,
      labels: "A,B,C",
      p1: "10.2",
      p2: "2",
      p3: "3",
      includePerpInRatio: false,
    ),
  ];

  static const List<double> _compassSpecialAngles = [
    15,
    22.5,
    30,
    45,
    60,
    75,
    90,
    105,
    120,
    135,
    150,
    165,
  ];

  static bool _isSpecialAngle(double deg) =>
      _compassSpecialAngles.any((a) => (a - deg).abs() < 0.08);

  static double _degToRad(double d) => d * math.pi / 180.0;
  static double _radToDeg(double r) => r * 180.0 / math.pi;

  static String _fmt(double v, {int maxDec = 2}) {
    if (v.abs() < 1e-9) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static double _dist(double x1, double y1, double x2, double y2) =>
      math.sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1));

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

  /// Converts a step title containing inline `$...$` LaTeX segments and plain
  /// symbols (`&`, `°`, `→`, `∠`, `⊥`, `∥`, `½`, `−`, `×`, `÷`) into valid
  /// standalone LaTeX for Exam-Ready Construction Protocol rows.
  static String _richTitleToLaTeX(String title) {
    final String cleaned = title
        .replaceFirst(RegExp(r'^Step\s+\d+\s*:\s*'), '')
        .replaceFirst(RegExp(r'^Step\s+\d+\s+'), '')
        .trim();

    final RegExp mathReg = RegExp(r'\$([^$]+)\$');
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷)');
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
    if ((v - iv).abs() > 1e-6 || iv < 1) {
      throw FormatException('$name must be a whole positive integer (e.g. 2, 3, 8).');
    }
    if (iv > 20) {
      throw FormatException('$name is too large for a compass step-off (keep each ratio part ≤ 20).');
    }
    return iv;
  }

  static List<String> _parseLabels(String raw, List<String> defaults) {
    final List<String> parts = raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return List.generate(
      defaults.length,
          (i) => i < parts.length ? parts[i][0].toUpperCase() : defaults[i],
    );
  }

  static QuadGeomArc _arcThrough({
    required double cx,
    required double cy,
    required double tx,
    required double ty,
    required int stepIndex,
    double sweepDeg = 30.0,
    bool isWarning = false,
  }) {
    final double r = _dist(cx, cy, tx, ty);
    final double ang = math.atan2(ty - cy, tx - cx);
    final double sw = _degToRad(sweepDeg);
    return QuadGeomArc(
      cx: cx,
      cy: cy,
      radius: r,
      startAngleRad: ang - sw / 2,
      sweepAngleRad: sw,
      stepIndex: stepIndex,
      isWarningArc: isWarning,
    );
  }

  static ({double x, double y}) _circleCircleIntersect(
      double x1,
      double y1,
      double r1,
      double x2,
      double y2,
      double r2, {
        bool pickUpper = true,
      }) {
    final double dx = x2 - x1;
    final double dy = y2 - y1;
    final double d = math.sqrt(dx * dx + dy * dy);
    if (d < 1e-9) return (x: x1, y: y1 + r1);
    final double a = (r1 * r1 - r2 * r2 + d * d) / (2 * d);
    final double h = math.sqrt(math.max(0.0, r1 * r1 - a * a));
    final double mx = x1 + a * dx / d;
    final double my = y1 + a * dy / d;
    final double ax = mx - h * dy / d;
    final double ay = my + h * dx / d;
    final double bx = mx + h * dy / d;
    final double by = my - h * dx / d;
    if (pickUpper) return ay >= by ? (x: ax, y: ay) : (x: bx, y: by);
    return ay <= by ? (x: ax, y: ay) : (x: bx, y: by);
  }

  /// Adds genuine ruler-and-compass arcs to erect a 90° perpendicular at (vx, vy)
  /// along a line with direction `lineDirRad`, pointing toward `perpDirRad`.
  static void _addPerpendicularAtPointArcs({
    required double vx,
    required double vy,
    required double lineDirRad,
    required double perpDirRad,
    required double semiRadius,
    required int stepIndex,
    required List<QuadGeomArc> arcs,
    required List<QuadGeomCompassPin> pins,
    required String vertexLabel,
  }) {
    final double r = semiRadius;
    final double ux = math.cos(lineDirRad);
    final double uy = math.sin(lineDirRad);
    final double px = math.cos(perpDirRad);
    final double py = math.sin(perpDirRad);

    final double lx = vx - r * ux;
    final double ly = vy - r * uy;
    final double rx = vx + r * ux;
    final double ry = vy + r * uy;

    // Semicircle centred at vertex on the side of perpDirRad
    final double startAng = math.atan2(ry - vy, rx - vx);
    final double crossSign = ux * py - uy * px;
    final double sweep = crossSign >= 0 ? math.pi : -math.pi;

    arcs.add(
      QuadGeomArc(
        cx: vx,
        cy: vy,
        radius: r,
        startAngleRad: startAng,
        sweepAngleRad: sweep,
        stepIndex: stepIndex,
      ),
    );

    final double rCross = r * 1.45;
    final double hCross = math.sqrt(rCross * rCross - r * r);
    final double cx = vx + hCross * px;
    final double cy = vy + hCross * py;

    arcs.add(_arcThrough(cx: lx, cy: ly, tx: cx, ty: cy, stepIndex: stepIndex, sweepDeg: 28));
    arcs.add(_arcThrough(cx: rx, cy: ry, tx: cx, ty: cy, stepIndex: stepIndex, sweepDeg: 28));
    pins.add(
      QuadGeomCompassPin(
        x: vx,
        y: vy,
        pinLabel: 'Pin at $vertexLabel (erect 90°)',
        stepIndex: stepIndex,
      ),
    );
  }

  /// Adds genuine ruler-and-compass construction arcs for any angle at vertex (vx, vy),
  /// measuring from direction `baseDirRad` (`+1` = CCW, `-1` = CW).
  static String _addAngleConstructionArcs({
    required double vx,
    required double vy,
    required double baseDirRad,
    required double deg,
    required int signDir,
    required double arcRadius,
    required int stepIndex,
    required List<QuadGeomArc> arcs,
    required List<QuadGeomCompassPin> pins,
    required String vertexLabel,
  }) {
    final double r = arcRadius;
    double angAt(double d) => baseDirRad + signDir * _degToRad(d);
    ({double x, double y}) ptOn(double d) =>
        (x: vx + r * math.cos(angAt(d)), y: vy + r * math.sin(angAt(d)));

    final bool isSpecial = _isSpecialAngle(deg);
    if (!isSpecial) {
      arcs.add(
        QuadGeomArc(
          cx: vx,
          cy: vy,
          radius: r,
          startAngleRad: signDir > 0 ? baseDirRad : angAt(deg),
          sweepAngleRad: _degToRad(deg),
          stepIndex: stepIndex,
          isAngleMarker: true,
          label: '${_fmt(deg)}°',
        ),
      );
      return 'Place your **protractor** centre exactly on **\$$vertexLabel\$**, align the **\$0^\\circ\$** line with the base, mark **\$${_fmt(deg)}^\\circ\$**, and draw the ray.';
    }

    final bool needsSemi = deg >= 75 || (deg - 45).abs() < 0.1 || (deg - 22.5).abs() < 0.1;
    final double sweepMag = needsSemi ? (math.pi + 0.08) : _degToRad(math.max(deg + 22, 76));
    arcs.add(
      QuadGeomArc(
        cx: vx,
        cy: vy,
        radius: r,
        startAngleRad: signDir > 0 ? baseDirRad - 0.04 : baseDirRad + 0.04,
        sweepAngleRad: signDir * sweepMag,
        stepIndex: stepIndex,
      ),
    );
    pins.add(
      QuadGeomCompassPin(
        x: vx,
        y: vy,
        pinLabel: 'Pin at $vertexLabel (${_fmt(deg)}°)',
        stepIndex: stepIndex,
      ),
    );

    final p0 = ptOn(0);
    final p60 = ptOn(60);
    final p120 = ptOn(120);
    final p180 = ptOn(180);

    if ((deg - 60).abs() < 0.1) {
      arcs.add(_arcThrough(cx: p0.x, cy: p0.y, tx: p60.x, ty: p60.y, stepIndex: stepIndex, sweepDeg: 34));
      return 'Use **Ruler & Compasses ONLY**: swing an arc from **\$$vertexLabel\$**, keep the **same radius**, move the pin to the base-arc cut, and swing across to mark exact **\$60^\\circ\$**.';
    }
    if ((deg - 120).abs() < 0.1) {
      arcs.add(_arcThrough(cx: p0.x, cy: p0.y, tx: p60.x, ty: p60.y, stepIndex: stepIndex, sweepDeg: 30));
      arcs.add(_arcThrough(cx: p60.x, cy: p60.y, tx: p120.x, ty: p120.y, stepIndex: stepIndex, sweepDeg: 30));
      return 'Use **Ruler & Compasses ONLY**: swing a semicircle from **\$$vertexLabel\$**, step once with the same radius for **\$60^\\circ\$**, then step a second time for **\$120^\\circ\$** (\$60^\\circ + 60^\\circ\$).';
    }
    if ((deg - 90).abs() < 0.1) {
      final double r90 = r * 1.45;
      final p90Dir = angAt(90);
      final double h = math.sqrt(r90 * r90 - r * r);
      final c90 = (x: vx + h * math.cos(p90Dir), y: vy + h * math.sin(p90Dir));
      arcs.add(_arcThrough(cx: p0.x, cy: p0.y, tx: c90.x, ty: c90.y, stepIndex: stepIndex, sweepDeg: 28));
      arcs.add(_arcThrough(cx: p180.x, cy: p180.y, tx: c90.x, ty: c90.y, stepIndex: stepIndex, sweepDeg: 28));
      return 'Use **Ruler & Compasses ONLY**: swing a semicircle around **\$$vertexLabel\$**, open compasses wider, and draw two equal crossing arcs from both semicircle cuts to erect exact **\$90^\\circ\$**.';
    }
    if ((deg - 45).abs() < 0.1 || (deg - 135).abs() < 0.1) {
      final double r90 = r * 1.42;
      final p90Dir = angAt(90);
      final double h = math.sqrt(r90 * r90 - r * r);
      final c90 = (x: vx + h * math.cos(p90Dir), y: vy + h * math.sin(p90Dir));
      arcs.add(_arcThrough(cx: p0.x, cy: p0.y, tx: c90.x, ty: c90.y, stepIndex: stepIndex, sweepDeg: 22));
      arcs.add(_arcThrough(cx: p180.x, cy: p180.y, tx: c90.x, ty: c90.y, stepIndex: stepIndex, sweepDeg: 22));
      final p90 = ptOn(90);
      final pSide = deg < 90 ? p0 : p180;
      final pMid = ptOn(deg);
      final double mx = vx + r * 1.38 * math.cos(angAt(deg));
      final double my = vy + r * 1.38 * math.sin(angAt(deg));
      arcs.add(_arcThrough(cx: p90.x, cy: p90.y, tx: mx, ty: my, stepIndex: stepIndex, sweepDeg: 26));
      arcs.add(_arcThrough(cx: pSide.x, cy: pSide.y, tx: mx, ty: my, stepIndex: stepIndex, sweepDeg: 26));
      // Keep pMid referenced for clarity
      final _ = pMid;
      return deg < 90
          ? 'Use **Ruler & Compasses ONLY**: erect a light **\$90^\\circ\$** mark at **\$$vertexLabel\$**, then bisect the **\$0^\\circ\\text{–}90^\\circ\$** space with two equal arcs to construct exact **\$45^\\circ\$**!'
          : 'Use **Ruler & Compasses ONLY**: erect a light **\$90^\\circ\$** mark at **\$$vertexLabel\$**, then bisect the **\$90^\\circ\\text{–}180^\\circ\$** space to construct exact **\$135^\\circ\$** (\$90^\\circ + 45^\\circ\$)!';
    }
    if ((deg - 30).abs() < 0.1 || (deg - 150).abs() < 0.1) {
      final pEnd = deg < 90 ? p0 : p180;
      final pSix = deg < 90 ? p60 : p120;
      arcs.add(_arcThrough(cx: pEnd.x, cy: pEnd.y, tx: pSix.x, ty: pSix.y, stepIndex: stepIndex, sweepDeg: 28));
      final double mx = vx + r * 1.42 * math.cos(angAt(deg));
      final double my = vy + r * 1.42 * math.sin(angAt(deg));
      arcs.add(_arcThrough(cx: pEnd.x, cy: pEnd.y, tx: mx, ty: my, stepIndex: stepIndex, sweepDeg: 26));
      arcs.add(_arcThrough(cx: pSix.x, cy: pSix.y, tx: mx, ty: my, stepIndex: stepIndex, sweepDeg: 26));
      return deg < 90
          ? 'Use **Ruler & Compasses ONLY**: mark **\$60^\\circ\$** on the arc around **\$$vertexLabel\$**, then bisect the **\$0^\\circ\\text{–}60^\\circ\$** arc with two equal crossing arcs to construct exact **\$30^\\circ\$**!'
          : 'Use **Ruler & Compasses ONLY**: mark **\$120^\\circ\$** on the semicircle around **\$$vertexLabel\$**, then bisect the remaining **\$60^\\circ\$** gap to construct exact **\$150^\\circ\$**!';
    }
    // 15°, 22.5°, 75°, 105°, 165°
    final pEnd = deg < 90 ? p0 : p180;
    final pSix = deg < 90 ? p60 : p120;
    arcs.add(_arcThrough(cx: pEnd.x, cy: pEnd.y, tx: pSix.x, ty: pSix.y, stepIndex: stepIndex, sweepDeg: 28));
    final double mx = vx + r * 1.38 * math.cos(angAt(deg));
    final double my = vy + r * 1.38 * math.sin(angAt(deg));
    arcs.add(_arcThrough(cx: pEnd.x, cy: pEnd.y, tx: mx, ty: my, stepIndex: stepIndex, sweepDeg: 24));
    arcs.add(_arcThrough(cx: pSix.x, cy: pSix.y, tx: mx, ty: my, stepIndex: stepIndex, sweepDeg: 24));
    return 'Use **Ruler & Compasses ONLY**: build the reference special angle at **\$$vertexLabel\$** and bisect cleanly to obtain exact **\$${_fmt(deg)}^\\circ\$**!';
  }

  /// Adds perpendicular bisector arcs above and below segment (x1,y1)-(x2,y2).
  static ({double mx, double my, double ux, double uy}) _addPerpBisectorArcs({
    required double x1,
    required double y1,
    required double x2,
    required double y2,
    required int stepIndex,
    required List<QuadGeomArc> arcs,
    required List<QuadGeomCompassPin> pins,
    required String label1,
    required String label2,
  }) {
    final double dx = x2 - x1;
    final double dy = y2 - y1;
    final double len = math.sqrt(dx * dx + dy * dy);
    final double mx = (x1 + x2) / 2.0;
    final double my = (y1 + y2) / 2.0;
    final double nx = -dy / len;
    final double ny = dx / len;
    final double r = len * 0.65;
    final double h = math.sqrt(r * r - (len / 2) * (len / 2));

    final double topX = mx + h * nx;
    final double topY = my + h * ny;
    final double botX = mx - h * nx;
    final double botY = my - h * ny;

    arcs.add(_arcThrough(cx: x1, cy: y1, tx: topX, ty: topY, stepIndex: stepIndex, sweepDeg: 26));
    arcs.add(_arcThrough(cx: x2, cy: y2, tx: topX, ty: topY, stepIndex: stepIndex, sweepDeg: 26));
    arcs.add(_arcThrough(cx: x1, cy: y1, tx: botX, ty: botY, stepIndex: stepIndex, sweepDeg: 26));
    arcs.add(_arcThrough(cx: x2, cy: y2, tx: botX, ty: botY, stepIndex: stepIndex, sweepDeg: 26));

    pins.add(QuadGeomCompassPin(x: x1, y: y1, pinLabel: 'Pin at $label1 & $label2 (r > ½|$label1$label2|)', stepIndex: stepIndex));
    return (mx: mx, my: my, ux: nx, uy: ny);
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<QuadConstStep> steps,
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
  static QuadConstResult solve({
    required int quadMode,
    int variant = 0,
    required String labelsRaw,
    required String p1Raw,
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    String p5Raw = '',
    bool includePerpInRatio = true,
  }) {
    try {
      switch (quadMode) {
        case 0:
          return _solveRectangleOrSquare(
            variant: variant,
            labelsRaw: labelsRaw,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 1:
          return _solveRhombus(
            variant: variant,
            labelsRaw: labelsRaw,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 2:
          return _solveParallelogram(
            variant: variant,
            labelsRaw: labelsRaw,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 3:
          return _solveKite(
            variant: variant,
            labelsRaw: labelsRaw,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 4:
          return _solveTrapezium(
            variant: variant,
            labelsRaw: labelsRaw,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
          );
        case 5:
          return _solveIrregularQuad(
            variant: variant,
            labelsRaw: labelsRaw,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
            p5Raw: p5Raw,
          );
        case 6:
          return _solveLineRatioDivision(
            variant: variant,
            labelsRaw: labelsRaw,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
            p5Raw: p5Raw,
            includePerpInRatio: includePerpInRatio,
          );
        default:
          return QuadConstResult.error(
            quadMode: quadMode,
            variant: variant,
            message: 'Unknown quadrilateral construction mode.',
          );
      }
    } catch (e) {
      return QuadConstResult.error(
        quadMode: quadMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your measurements and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: SQUARE & RECTANGLE (Example 1)
  // ===========================================================================
  static QuadConstResult _solveRectangleOrSquare({
    required int variant,
    required String labelsRaw,
    required String p1Raw,
    required String p2Raw,
  }) {
    final bool isSquare = variant == 1;
    final v = _parseLabels(labelsRaw, isSquare ? ['A', 'B', 'C', 'D'] : ['P', 'Q', 'R', 'S']);
    final String v0 = v[0], v1 = v[1], v2 = v[2], v3 = v[3];

    final double len = _parsePos(p1Raw, isSquare ? 'Side Length' : 'Length L');
    final double brd = isSquare ? len : _parsePos(p2Raw, 'Breadth B');
    final double diag = math.sqrt(len * len + brd * brd);
    final double area = len * brd;
    final double perim = 2 * (len + brd);

    final List<QuadGeomPoint> pts = [];
    final List<QuadGeomSegment> segs = [];
    final List<QuadGeomArc> arcs = [];
    final List<QuadGeomRightAngle> rAngles = [];
    final List<QuadGeomCompassPin> pins = [];
    final List<QuadConstStep> steps = [];

    final String shapeName = isSquare ? 'Square' : 'Rectangle';
    final String propTitle = isSquare
        ? 'Secret Property of a Square'
        : 'Secret Property of a Rectangle';
    final String propBody = isSquare
        ? 'All **4 sides are equal** (\$L = B = ${_fmt(len)}\\text{ cm}\$) and **all 4 interior angles are exact \$90^\\circ\$**! Erecting \$90^\\circ\$ at both ends of the base lets us cut the exact height cleanly with compasses.'
        : 'Opposite sides are **equal and parallel**, and **all 4 interior angles are exact \$90^\\circ\$**! Erecting \$90^\\circ\$ perpendiculars at both ends of the base guarantees the top side closes perfectly.';

    // Step 1: Property Recall
    steps.add(
      QuadConstStep(
        stepNumber: 1,
        toolUsed: 'Property Recall',
        title: 'Step 1: Unlock the $shapeName Property Before Touching Your Compasses!',
        description: '• **Property:** $propBody',
        mathLinesLaTeX: [
          '\\angle $v0 = \\angle $v1 = \\angle $v2 = \\angle $v3 = \\mathbf{90^\\circ}',
          isSquare
              ? '|$v0$v1| = |$v1$v2| = |$v2$v3| = |$v3$v0| = \\mathbf{${_fmt(len)}\\text{ cm}}'
              : '|$v0$v1| = |$v3$v2| = ${_fmt(len)}\\text{ cm}, \\quad |$v0$v3| = |$v1$v2| = ${_fmt(brd)}\\text{ cm}',
        ],
        isPropertyRecall: true,
      ),
    );

    // Step 2: Draw base extended faintly past both endpoints
    final double ext = math.min(len * 0.35, 1.8);
    segs.add(QuadGeomSegment(x1: -ext, y1: 0, x2: 0, y2: 0, stepIndex: 2, isGuideline: true));
    segs.add(QuadGeomSegment(x1: len, y1: 0, x2: len + ext, y2: 0, stepIndex: 2, isGuideline: true));
    segs.add(QuadGeomSegment(
      x1: 0,
      y1: 0,
      x2: len,
      y2: 0,
      stepIndex: 2,
      isFinalShapeSide: true,
      parallelChevrons: 1,
      equalTickMarks: 1,
      midLabel: '${_fmt(len)} cm',
    ));
    pts.add(QuadGeomPoint(x: 0, y: 0, label: v0, stepIndex: 2, labelDx: -12, labelDy: 16, showTick: true));
    pts.add(QuadGeomPoint(x: len, y: 0, label: v1, stepIndex: 2, labelDx: 12, labelDy: 16, showTick: true));

    steps.add(
      QuadConstStep(
        stepNumber: 2,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 2: Draw Base \$\\overline{$v0$v1} = ${_fmt(len)}\\text{ cm}\$ With Faint Extensions',
        description:
        '• Draw a straight base line **\$\\overline{$v0$v1} = ${_fmt(len)}\\text{ cm}\$**.\n'
            '• **Pro Tip:** Extend the baseline lightly past **\$$v0\$** and **\$$v1\$** so both **\$90^\\circ\$** compass semicircles sit cleanly on the straight line!',
        mathLinesLaTeX: ['|$v0$v1| = \\mathbf{${_fmt(len)}\\text{ cm}}'],
      ),
    );

    // Step 3: Erect 90° perpendiculars at BOTH v0 and v1
    final double semiR = math.min(math.min(len, brd) * 0.3, 1.25);
    _addPerpendicularAtPointArcs(
      vx: 0,
      vy: 0,
      lineDirRad: 0,
      perpDirRad: math.pi / 2,
      semiRadius: semiR,
      stepIndex: 3,
      arcs: arcs,
      pins: pins,
      vertexLabel: v0,
    );
    _addPerpendicularAtPointArcs(
      vx: len,
      vy: 0,
      lineDirRad: 0,
      perpDirRad: math.pi / 2,
      semiRadius: semiR,
      stepIndex: 3,
      arcs: arcs,
      pins: pins,
      vertexLabel: v1,
    );
    segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: 0, y2: brd + 0.9, stepIndex: 3, isGuideline: true, arrowEnd: true));
    segs.add(QuadGeomSegment(x1: len, y1: 0, x2: len, y2: brd + 0.9, stepIndex: 3, isGuideline: true, arrowEnd: true));
    rAngles.add(QuadGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(0.45, semiR * 0.45), stepIndex: 3));
    rAngles.add(QuadGeomRightAngle(vx: len, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: math.min(0.45, semiR * 0.45), stepIndex: 3));

    steps.add(
      QuadConstStep(
        stepNumber: 3,
        toolUsed: 'Pair of Compasses & Ruler',
        title: 'Step 3: Construct \$90^\\circ\$ Perpendicular Rays Upward at BOTH \$$v0\$ and \$$v1\$',
        description:
        '• Plant pin at **\$$v0\$**, draw a semicircle cutting the extended baseline on both sides, open compass wider, and cross two equal arcs above **\$$v0\$** to erect a **\$90^\\circ\$** vertical ray.\n'
            '• Repeat the exact same **\$90^\\circ\$** compass construction at **\$$v1\$**!',
        mathLinesLaTeX: ['\\angle $v3$v0$v1 = 90^\\circ, \\qquad \\angle $v2$v1$v0 = 90^\\circ'],
      ),
    );

    // Step 4: Cut off breadth B on both vertical rays
    arcs.add(_arcThrough(cx: 0, cy: 0, tx: 0, ty: brd, stepIndex: 4, sweepDeg: 32));
    arcs.add(_arcThrough(cx: len, cy: 0, tx: len, ty: brd, stepIndex: 4, sweepDeg: 32));
    pts.add(QuadGeomPoint(x: 0, y: brd, label: v3, stepIndex: 4, labelDx: -14, labelDy: -10));
    pts.add(QuadGeomPoint(x: len, y: brd, label: v2, stepIndex: 4, labelDx: 14, labelDy: -10));
    pins.add(QuadGeomCompassPin(x: 0, y: 0, pinLabel: 'Pin at $v0 & $v1 (cut r = ${_fmt(brd)} cm)', stepIndex: 4));

    steps.add(
      QuadConstStep(
        stepNumber: 4,
        toolUsed: 'Pair of Compasses',
        title: 'Step 4: Set Compasses to \$${_fmt(brd)}\\text{ cm}\$ & Cut Vertices \$$v3\$ and \$$v2\$',
        description:
        '• Measure **exact radius \$${_fmt(brd)}\\text{ cm}\$** on your ruler.\n'
            '• Plant the pin at **\$$v0\$** and swing an arc cutting the left vertical ray at **\$$v3\$**.\n'
            '• Keep the same radius, plant at **\$$v1\$**, and cut the right vertical ray at **\$$v2\$**!',
        mathLinesLaTeX: ['|$v0$v3| = |$v1$v2| = \\mathbf{${_fmt(brd)}\\text{ cm}}'],
      ),
    );

    // Step 5: Join top side & measure diagonal
    segs.add(QuadGeomSegment(
      x1: 0,
      y1: 0,
      x2: 0,
      y2: brd,
      stepIndex: 5,
      isFinalShapeSide: true,
      parallelChevrons: 2,
      equalTickMarks: isSquare ? 1 : 2,
      midLabel: '${_fmt(brd)} cm',
    ));
    segs.add(QuadGeomSegment(
      x1: len,
      y1: 0,
      x2: len,
      y2: brd,
      stepIndex: 5,
      isFinalShapeSide: true,
      parallelChevrons: 2,
      equalTickMarks: isSquare ? 1 : 2,
      midLabel: '${_fmt(brd)} cm',
    ));
    segs.add(QuadGeomSegment(
      x1: 0,
      y1: brd,
      x2: len,
      y2: brd,
      stepIndex: 5,
      isFinalShapeSide: true,
      parallelChevrons: 1,
      equalTickMarks: 1,
      midLabel: '${_fmt(len)} cm',
    ));
    segs.add(QuadGeomSegment(
      x1: 0,
      y1: 0,
      x2: len,
      y2: brd,
      stepIndex: 5,
      isDiagonal: true,
      isDashed: true,
      midLabel: 'Diag ≈ ${_fmt(diag)} cm',
    ));

    steps.add(
      QuadConstStep(
        stepNumber: 5,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 5: Join \$$v3$v2\$ to Complete $shapeName \$$v0$v1$v2$v3\$ & Verify Diagonal!',
        description:
        '• Darken sides **\$$v0$v3\$**, **\$$v1$v2\$**, and join **\$$v3\$** to **\$$v2\$**.\n'
            '• **Ruler & Pythagoras Check:** Diagonal **\$|$v0$v2| = \\sqrt{${_fmt(len)}^2 + ${_fmt(brd)}^2} = \\mathbf{${_fmt(diag)}\\text{ cm}}\$**!',
        mathLinesLaTeX: [
          '\\text{Diagonal } |$v0$v2| = \\sqrt{${_fmt(len)}^2 + ${_fmt(brd)}^2} = \\mathbf{${_fmt(diag)}\\text{ cm}}',
          '\\text{Area} = ${_fmt(area)}\\text{ cm}^2, \\qquad \\text{Perimeter} = ${_fmt(perim)}\\text{ cm}',
        ],
      ),
    );

    final String headerTex =
        '\\textbf{Construct $shapeName } $v0$v1$v2$v3 \\; (${_fmt(len)}\\text{ cm} \\times ${_fmt(brd)}\\text{ cm})';

    return QuadConstResult(
      quadMode: 0,
      variant: variant,
      propertyRecallTitle: propTitle,
      propertyRecallBody: propBody,
      finalAnswersLaTeX: {
        'Shape Dimensions': '${_fmt(len)}\\text{ cm} \\times ${_fmt(brd)}\\text{ cm}',
        'Exact Diagonal |$v0$v2|': '\\mathbf{${_fmt(diag)}\\text{ cm}}',
        'Area & Perimeter': 'A=${_fmt(area)}\\text{ cm}^2, \\; P=${_fmt(perim)}\\text{ cm}',
      },
      workingsLaTeX: _buildProtocol(headerTex, steps, [
        '\\textbf{Verified Diagonal: } |$v0$v2| = |$v1$v3| = \\sqrt{${_fmt(len)}^2 + ${_fmt(brd)}^2} = \\mathbf{${_fmt(diag)}\\text{ cm}}',
      ]),
      steps: steps,
      canvasData: QuadConstCanvasData(
        totalSteps: steps.length,
        points: pts,
        segments: segs,
        arcs: arcs,
        rightAngles: rAngles,
        compassPins: pins,
        headerLaTeX: headerTex,
        subHeaderLaTeX: '\\angle $v0 = \\angle $v1 = \\angle $v2 = \\angle $v3 = 90^\\circ',
        card1Title: isSquare ? 'Side Length' : 'Length × Breadth',
        card1LaTeX: isSquare ? '${_fmt(len)}\\text{ cm}' : '${_fmt(len)} \\times ${_fmt(brd)}\\text{ cm}',
        card2Title: 'Diagonal |$v0$v2|',
        card2LaTeX: '\\mathbf{${_fmt(diag)}\\text{ cm}}',
        card3Title: 'Area',
        card3LaTeX: '${_fmt(area)}\\text{ cm}^2',
        bottomSummaryLaTeX: '$shapeName \\; $v0$v1$v2$v3: \\; \\text{Diagonal} = \\mathbf{${_fmt(diag)}\\text{ cm}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: RHOMBUS (Example 2 — Both Diagonals OR Side & Included Angle)
  // ===========================================================================
  static QuadConstResult _solveRhombus({
    required int variant,
    required String labelsRaw,
    required String p1Raw,
    required String p2Raw,
  }) {
    final v = _parseLabels(labelsRaw, ['A', 'B', 'C', 'D']);
    final String vA = v[0], vB = v[1], vC = v[2], vD = v[3];

    final List<QuadGeomPoint> pts = [];
    final List<QuadGeomSegment> segs = [];
    final List<QuadGeomArc> arcs = [];
    final List<QuadGeomRightAngle> rAngles = [];
    final List<QuadGeomCompassPin> pins = [];
    final List<QuadConstStep> steps = [];

    if (variant == 0) {
      // Variant A: Given Both Diagonals d1 (BD) & d2 (AC)
      final double d1 = _parsePos(p1Raw, 'First Diagonal |$vB$vD|');
      final double d2 = _parsePos(p2Raw, 'Second Diagonal |$vA$vC|');
      final double half1 = d1 / 2.0;
      final double half2 = d2 / 2.0;
      final double side = math.sqrt(half1 * half1 + half2 * half2);
      final double angB = 2.0 * _radToDeg(math.atan2(half2, half1));
      final double angA = 180.0 - angB;
      final double area = 0.5 * d1 * d2;

      const String propTitle = 'Secret Property of a Rhombus (Diagonals)';
      final String propBody =
          'The diagonals of a rhombus **bisect each other at exact \$90^\\circ\$**! So diagonal **\$$vA$vC\$** cuts **\$$vB$vD\$** right in half at midpoint **\$M\$**, extending **\$${_fmt(half2)}\\text{ cm}\$** above and **\$${_fmt(half2)}\\text{ cm}\$** below!';

      steps.add(
        QuadConstStep(
          stepNumber: 1,
          toolUsed: 'Property Recall',
          title: 'Step 1: Unlock the Rhombus Diagonal Property & Halve \$d_2\$!',
          description: '• **Property:** $propBody',
          mathLinesLaTeX: [
            '\\frac{|$vB$vD|}{2} = \\frac{${_fmt(d1)}}{2} = \\mathbf{${_fmt(half1)}\\text{ cm}}, \\qquad \\frac{|$vA$vC|}{2} = \\frac{${_fmt(d2)}}{2} = \\mathbf{${_fmt(half2)}\\text{ cm}}',
            '\\overline{$vA$vC} \\perp \\overline{$vB$vD} \\text{ at midpoint } M',
          ],
          isPropertyRecall: true,
        ),
      );

      // Step 2: Draw horizontal diagonal BD = d1
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: d1, y2: 0, stepIndex: 2, isDiagonal: true, midLabel: 'd₁ = ${_fmt(d1)} cm'));
      pts.add(QuadGeomPoint(x: 0, y: 0, label: vB, stepIndex: 2, labelDx: -14, labelDy: 4, showTick: true));
      pts.add(QuadGeomPoint(x: d1, y: 0, label: vD, stepIndex: 2, labelDx: 14, labelDy: 4, showTick: true));
      steps.add(
        QuadConstStep(
          stepNumber: 2,
          toolUsed: 'Ruler & Compasses',
          title: 'Step 2: Draw First Diagonal \$\\overline{$vB$vD} = ${_fmt(d1)}\\text{ cm}\$',
          description: '• Draw horizontal diagonal **\$\\overline{$vB$vD} = ${_fmt(d1)}\\text{ cm}\$** cleanly with a ruler.',
          mathLinesLaTeX: ['|$vB$vD| = ${_fmt(d1)}\\text{ cm}'],
        ),
      );

      // Step 3: Perpendicular bisector of BD
      _addPerpBisectorArcs(
        x1: 0,
        y1: 0,
        x2: d1,
        y2: 0,
        stepIndex: 3,
        arcs: arcs,
        pins: pins,
        label1: vB,
        label2: vD,
      );
      final double vertExt = math.max(half2 + 0.9, d1 * 0.45);
      segs.add(QuadGeomSegment(x1: half1, y1: -vertExt, x2: half1, y2: vertExt, stepIndex: 3, isGuideline: true));
      pts.add(QuadGeomPoint(x: half1, y: 0, label: 'M', stepIndex: 3, labelDx: 12, labelDy: 14));
      rAngles.add(QuadGeomRightAngle(vx: half1, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(0.4, half2 * 0.25), stepIndex: 3));
      steps.add(
        QuadConstStep(
          stepNumber: 3,
          toolUsed: 'Pair of Compasses & Ruler',
          title: 'Step 3: Construct the Perpendicular Bisector of \$\\overline{$vB$vD}\$ Through Midpoint \$M\$',
          description:
          '• Open compasses wider than **\$${_fmt(half1)}\\text{ cm}\$**.\n'
              '• Swing matching arcs **above and below** from **\$$vB\$** and **\$$vD\$**, then join the two arc crossings to form the **\$90^\\circ\$** perpendicular bisector passing through midpoint **\$M\$**!',
          mathLinesLaTeX: ['|$vB M| = |M$vD| = ${_fmt(half1)}\\text{ cm}, \\qquad \\angle $vA M$vD = 90^\\circ'],
        ),
      );

      // Step 4: Cut half2 above (A) and below (C) from M
      arcs.add(_arcThrough(cx: half1, cy: 0, tx: half1, ty: half2, stepIndex: 4, sweepDeg: 36));
      arcs.add(_arcThrough(cx: half1, cy: 0, tx: half1, ty: -half2, stepIndex: 4, sweepDeg: 36));
      pts.add(QuadGeomPoint(x: half1, y: half2, label: vA, stepIndex: 4, labelDy: -16));
      pts.add(QuadGeomPoint(x: half1, y: -half2, label: vC, stepIndex: 4, labelDy: 16));
      pins.add(QuadGeomCompassPin(x: half1, y: 0, pinLabel: 'Pin at M (cut ±${_fmt(half2)} cm)', stepIndex: 4));
      steps.add(
        QuadConstStep(
          stepNumber: 4,
          toolUsed: 'Pair of Compasses',
          title: 'Step 4: From Midpoint \$M\$, Cut Off \$${_fmt(half2)}\\text{ cm}\$ Upward (\$$vA\$) and Downward (\$$vC\$)',
          description:
          '• Set compasses to **half of the second diagonal**: **\$${_fmt(d2)} \\div 2 = ${_fmt(half2)}\\text{ cm}\$**.\n'
              '• Plant the metal pin at **\$M\$** and cut the vertical bisector **upward at \$$vA\$** and **downward at \$$vC\$**!',
          mathLinesLaTeX: ['|M$vA| = |M$vC| = ${_fmt(half2)}\\text{ cm} \\implies |$vA$vC| = ${_fmt(d2)}\\text{ cm}'],
        ),
      );

      // Step 5: Join all 4 sides
      segs.add(QuadGeomSegment(x1: half1, y1: -half2, x2: half1, y2: half2, stepIndex: 5, isDiagonal: true, isDashed: true));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: half1, y2: half2, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 1, parallelChevrons: 1, midLabel: '${_fmt(side)} cm'));
      segs.add(QuadGeomSegment(x1: half1, y1: half2, x2: d1, y2: 0, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 1, parallelChevrons: 2));
      segs.add(QuadGeomSegment(x1: d1, y1: 0, x2: half1, y2: -half2, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 1, parallelChevrons: 1));
      segs.add(QuadGeomSegment(x1: half1, y1: -half2, x2: 0, y2: 0, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 1, parallelChevrons: 2));
      steps.add(
        QuadConstStep(
          stepNumber: 5,
          toolUsed: 'Ruler & Pencil',
          title: 'Step 5: Join All 4 Sides to Complete Rhombus \$$vA$vB$vC$vD\$ & Verify Measurements!',
          description:
          '• Join **\$$vA$vB, $vB$vC, $vC$vD,\$** and **\$$vD$vA\$** cleanly.\n'
              '• **Exact Side Length:** **\$\\sqrt{${_fmt(half1)}^2 + ${_fmt(half2)}^2} = \\mathbf{${_fmt(side)}\\text{ cm}}\$** on all 4 sides!\n'
              '• **Interior Angles:** **\$\\angle $vB = \\angle $vD = ${_fmt(angB, maxDec: 1)}^\\circ\$** and **\$\\angle $vA = \\angle $vC = ${_fmt(angA, maxDec: 1)}^\\circ\$** (Sum = \$360^\\circ\$ ✓)!',
          mathLinesLaTeX: [
            '\\text{Each Side} = \\sqrt{${_fmt(half1)}^2 + ${_fmt(half2)}^2} \\approx \\mathbf{${_fmt(side)}\\text{ cm}}',
            '\\angle $vB = \\angle $vD = ${_fmt(angB, maxDec: 1)}^\\circ, \\quad \\angle $vA = \\angle $vC = ${_fmt(angA, maxDec: 1)}^\\circ',
          ],
        ),
      );

      final String headerTex =
          '\\textbf{Construct Rhombus } $vA$vB$vC$vD \\; (d_1=${_fmt(d1)}\\text{ cm}, \\; d_2=${_fmt(d2)}\\text{ cm})';
      return QuadConstResult(
        quadMode: 1,
        variant: 0,
        propertyRecallTitle: propTitle,
        propertyRecallBody: propBody,
        finalAnswersLaTeX: {
          'Each Side Length': '\\mathbf{${_fmt(side)}\\text{ cm}}',
          'Interior Angles': '${_fmt(angB, maxDec: 1)}^\\circ, \\; ${_fmt(angA, maxDec: 1)}^\\circ',
          'Area (½ d₁ d₂)': '\\mathbf{${_fmt(area)}\\text{ cm}^2}',
        },
        workingsLaTeX: _buildProtocol(headerTex, steps, [
          '\\textbf{Verified Side: } s = \\sqrt{${_fmt(half1)}^2 + ${_fmt(half2)}^2} \\approx \\mathbf{${_fmt(side)}\\text{ cm}}',
        ]),
        steps: steps,
        canvasData: QuadConstCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: headerTex,
          subHeaderLaTeX: '\\text{Diagonals bisect at } 90^\\circ \\implies \\text{Each Side } \\approx ${_fmt(side)}\\text{ cm}',
          card1Title: 'Diagonals',
          card1LaTeX: '${_fmt(d1)}\\text{ cm}, \\; ${_fmt(d2)}\\text{ cm}',
          card2Title: 'Side Length',
          card2LaTeX: '\\mathbf{${_fmt(side)}\\text{ cm}}',
          card3Title: 'Area',
          card3LaTeX: '${_fmt(area)}\\text{ cm}^2',
          bottomSummaryLaTeX: '\\text{Rhombus } $vA$vB$vC$vD: \\; s \\approx \\mathbf{${_fmt(side)}\\text{ cm}}, \\; A = ${_fmt(area)}\\text{ cm}^2',
        ),
      );
    } else {
      // Variant B: Given Side Length s & Included Angle θ
      final double s = _parsePos(p1Raw, 'Side Length s');
      final double theta = _parsePos(p2Raw, 'Included Angle ∠$vA (°)');
      if (theta >= 179) {
        throw const FormatException('Included angle must be strictly less than 180°.');
      }
      final double rad = _degToRad(theta);
      final double dx = s * math.cos(rad);
      final double dy = s * math.sin(rad);
      final double diag1 = _dist(0, 0, s + dx, dy);
      final double diag2 = _dist(s, 0, dx, dy);
      final double area = s * s * math.sin(rad);

      const String propTitle = 'Secret Property of a Rhombus (Equal Sides)';
      final String propBody =
          'Every single side of a rhombus has the **EXACT SAME length \$s = ${_fmt(s)}\\text{ cm}\$**! Once we build two adjacent sides with angle **\$${_fmt(theta)}^\\circ\$**, we simply swing two equal compass arcs of radius **\$${_fmt(s)}\\text{ cm}\$** to lock in the 4th corner!';

      steps.add(
        QuadConstStep(
          stepNumber: 1,
          toolUsed: 'Property Recall',
          title: 'Step 1: Unlock the Rhombus Equal-Side Property!',
          description: '• **Property:** $propBody',
          mathLinesLaTeX: [
            '|$vA$vB| = |$vB$vC| = |$vC$vD| = |$vD$vA| = \\mathbf{${_fmt(s)}\\text{ cm}}, \\quad \\angle $vA = ${_fmt(theta)}^\\circ',
          ],
          isPropertyRecall: true,
        ),
      );

      // Step 2: Draw base AB = s
      final double leftExt = theta >= 75 ? math.min(s * 0.35, 1.8) : 0.0;
      if (leftExt > 0) {
        segs.add(QuadGeomSegment(x1: -leftExt, y1: 0, x2: 0, y2: 0, stepIndex: 2, isGuideline: true));
      }
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: s, y2: 0, stepIndex: 2, isFinalShapeSide: true, equalTickMarks: 1, parallelChevrons: 1, midLabel: '${_fmt(s)} cm'));
      pts.add(QuadGeomPoint(x: 0, y: 0, label: vA, stepIndex: 2, labelDx: -12, labelDy: 16, showTick: true));
      pts.add(QuadGeomPoint(x: s, y: 0, label: vB, stepIndex: 2, labelDx: 12, labelDy: 16, showTick: true));
      steps.add(
        QuadConstStep(
          stepNumber: 2,
          toolUsed: 'Ruler & Compasses',
          title: 'Step 2: Draw Base Side \$\\overline{$vA$vB} = ${_fmt(s)}\\text{ cm}\$',
          description: '• Draw base segment **\$\\overline{$vA$vB} = ${_fmt(s)}\\text{ cm}\$**.',
          mathLinesLaTeX: ['|$vA$vB| = ${_fmt(s)}\\text{ cm}'],
        ),
      );

      // Step 3: Construct angle θ at A and cut off AD = s
      final double arcR = math.min(s * 0.38, 1.65);
      final String angDesc = _addAngleConstructionArcs(
        vx: 0,
        vy: 0,
        baseDirRad: 0,
        deg: theta,
        signDir: 1,
        arcRadius: arcR,
        stepIndex: 3,
        arcs: arcs,
        pins: pins,
        vertexLabel: vA,
      );
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: (s + 0.8) * math.cos(rad), y2: (s + 0.8) * math.sin(rad), stepIndex: 3, isGuideline: true, arrowEnd: true));
      arcs.add(_arcThrough(cx: 0, cy: 0, tx: dx, ty: dy, stepIndex: 3, sweepDeg: 30));
      pts.add(QuadGeomPoint(x: dx, y: dy, label: vD, stepIndex: 3, labelDx: -14, labelDy: -12));
      steps.add(
        QuadConstStep(
          stepNumber: 3,
          toolUsed: _isSpecialAngle(theta) ? 'Compasses & Ruler' : 'Protractor & Ruler',
          title: 'Step 3: Construct \$\\angle $vA = ${_fmt(theta)}^\\circ\$ & Cut Off \$|$vA$vD| = ${_fmt(s)}\\text{ cm}\$',
          description: '• $angDesc\n• Cut off exact length **\$|$vA$vD| = ${_fmt(s)}\\text{ cm}\$** along the ray to locate **\$$vD\$**.',
          mathLinesLaTeX: ['\\angle $vD$vA$vB = ${_fmt(theta)}^\\circ, \\qquad |$vA$vD| = ${_fmt(s)}\\text{ cm}'],
        ),
      );

      // Step 4: Swing two arcs of radius s from B and D to meet at C
      final double cx = s + dx;
      final double cy = dy;
      arcs.add(_arcThrough(cx: s, cy: 0, tx: cx, ty: cy, stepIndex: 4, sweepDeg: 34));
      arcs.add(_arcThrough(cx: dx, cy: dy, tx: cx, ty: cy, stepIndex: 4, sweepDeg: 34));
      pts.add(QuadGeomPoint(x: cx, y: cy, label: vC, stepIndex: 4, labelDx: 14, labelDy: -12));
      pins.add(QuadGeomCompassPin(x: dx, y: dy, pinLabel: 'Pin at $vB & $vD (r = ${_fmt(s)} cm)', stepIndex: 4));
      steps.add(
        QuadConstStep(
          stepNumber: 4,
          toolUsed: 'Pair of Compasses',
          title: 'Step 4: Swing Two Equal Arcs of Radius \$${_fmt(s)}\\text{ cm}\$ From \$$vB\$ and \$$vD\$ to Cross at \$$vC\$',
          description:
          '• Keep your compass opened to **\$${_fmt(s)}\\text{ cm}\$**.\n'
              '• Swing an arc from **\$$vB\$** and another arc from **\$$vD\$** so they intersect cleanly at the 4th corner **\$$vC\$**!',
          mathLinesLaTeX: ['|$vB$vC| = |$vD$vC| = ${_fmt(s)}\\text{ cm}'],
        ),
      );

      // Step 5: Complete sides & measure diagonals
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: dx, y2: dy, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 1, parallelChevrons: 2));
      segs.add(QuadGeomSegment(x1: s, y1: 0, x2: cx, y2: cy, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 1, parallelChevrons: 2));
      segs.add(QuadGeomSegment(x1: dx, y1: dy, x2: cx, y2: cy, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 1, parallelChevrons: 1));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: cx, y2: cy, stepIndex: 5, isDiagonal: true, isDashed: true, midLabel: '${_fmt(diag1)} cm'));
      segs.add(QuadGeomSegment(x1: s, y1: 0, x2: dx, y2: dy, stepIndex: 5, isDiagonal: true, isDashed: true));
      steps.add(
        QuadConstStep(
          stepNumber: 5,
          toolUsed: 'Ruler & Pencil',
          title: 'Step 5: Join \$$vB$vC\$ and \$$vD$vC\$ & Measure Both Diagonals!',
          description:
          '• Darken all four equal sides of rhombus **\$$vA$vB$vC$vD\$**.\n'
              '• Measured diagonals: **\$|$vA$vC| \\approx ${_fmt(diag1)}\\text{ cm}\$** and **\$|$vB$vD| \\approx ${_fmt(diag2)}\\text{ cm}\$**!',
          mathLinesLaTeX: [
            '|$vA$vC| \\approx \\mathbf{${_fmt(diag1)}\\text{ cm}}, \\qquad |$vB$vD| \\approx \\mathbf{${_fmt(diag2)}\\text{ cm}}',
          ],
        ),
      );

      final String headerTex =
          '\\textbf{Construct Rhombus } $vA$vB$vC$vD \\; (s=${_fmt(s)}\\text{ cm}, \\; \\angle $vA=${_fmt(theta)}^\\circ)';
      return QuadConstResult(
        quadMode: 1,
        variant: 1,
        propertyRecallTitle: propTitle,
        propertyRecallBody: propBody,
        finalAnswersLaTeX: {
          'Side & Angle': 's=${_fmt(s)}\\text{ cm}, \\; \\angle $vA=${_fmt(theta)}^\\circ',
          'Diagonals': '|$vA$vC|=${_fmt(diag1)}, \\; |$vB$vD|=${_fmt(diag2)}\\text{ cm}',
          'Area': '\\mathbf{${_fmt(area)}\\text{ cm}^2}',
        },
        workingsLaTeX: _buildProtocol(headerTex, steps, [
          '\\textbf{Diagonals: } |$vA$vC| \\approx ${_fmt(diag1)}\\text{ cm}, \\; |$vB$vD| \\approx ${_fmt(diag2)}\\text{ cm}',
        ]),
        steps: steps,
        canvasData: QuadConstCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: headerTex,
          subHeaderLaTeX: '\\text{All 4 sides} = ${_fmt(s)}\\text{ cm}, \\; \\angle $vB = ${_fmt(180 - theta)}^\\circ',
          card1Title: 'Side Length',
          card1LaTeX: '${_fmt(s)}\\text{ cm}',
          card2Title: 'Diagonals',
          card2LaTeX: '${_fmt(diag1)}, \\; ${_fmt(diag2)}\\text{ cm}',
          card3Title: 'Area',
          card3LaTeX: '${_fmt(area)}\\text{ cm}^2',
          bottomSummaryLaTeX: '\\text{Rhombus } $vA$vB$vC$vD: \\; d_1=${_fmt(diag1)}, \\; d_2=${_fmt(diag2)}\\text{ cm}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 2: PARALLELOGRAM (Example 3 & Ex 12.2 #9)
  // ===========================================================================
  static QuadConstResult _solveParallelogram({
    required int variant,
    required String labelsRaw,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final v = _parseLabels(labelsRaw, ['P', 'Q', 'R', 'S']);
    final String vP = v[0], vQ = v[1], vR = v[2], vS = v[3];

    final List<QuadGeomPoint> pts = [];
    final List<QuadGeomSegment> segs = [];
    final List<QuadGeomArc> arcs = [];
    final List<QuadGeomRightAngle> rAngles = [];
    final List<QuadGeomCompassPin> pins = [];
    final List<QuadConstStep> steps = [];

    if (variant == 0) {
      // Variant A: Given Both Diagonals (d1 = PR, d2 = QS) & Angle θ Between Them
      final double d1 = _parsePos(p1Raw, 'First Diagonal |$vP$vR|');
      final double d2 = _parsePos(p2Raw, 'Second Diagonal |$vQ$vS|');
      final double theta = p3Raw.trim().isEmpty ? 60.0 : _parsePos(p3Raw, 'Angle Between Diagonals (°)');
      if (theta >= 179) {
        throw const FormatException('Angle between diagonals must be strictly less than 180°.');
      }

      final double h1 = d1 / 2.0;
      final double h2 = d2 / 2.0;
      final double rad = _degToRad(theta);

      // P=(0,0), R=(d1,0), M=(h1,0)
      final double sx = h1 + h2 * math.cos(rad);
      final double sy = h2 * math.sin(rad);
      final double qx = h1 - h2 * math.cos(rad);
      final double qy = -h2 * math.sin(rad);

      final double sidePQ = _dist(0, 0, qx, qy);
      final double sideQR = _dist(qx, qy, d1, 0);
      final double area = 0.5 * d1 * d2 * math.sin(rad);

      const String propTitle = 'Secret Property of a Parallelogram (Diagonals)';
      final String propBody =
          'The diagonals of a parallelogram **bisect each other** at midpoint **\$M\$** (at any chosen angle **\$${_fmt(theta)}^\\circ\$**, NOT necessarily \$90^\\circ\$)! So we split **\$$vP$vR\$** into **\$${_fmt(h1)}\\text{ cm}\$** halves and **\$$vQ$vS\$** into **\$${_fmt(h2)}\\text{ cm}\$** halves!';

      steps.add(
        QuadConstStep(
          stepNumber: 1,
          toolUsed: 'Property Recall',
          title: 'Step 1: Unlock the Parallelogram Diagonal Property & Halve Both Diagonals!',
          description: '• **Property:** $propBody',
          mathLinesLaTeX: [
            '|$vP M| = |M$vR| = \\frac{${_fmt(d1)}}{2} = \\mathbf{${_fmt(h1)}\\text{ cm}}, \\quad |M$vS| = |M$vQ| = \\frac{${_fmt(d2)}}{2} = \\mathbf{${_fmt(h2)}\\text{ cm}}',
          ],
          isPropertyRecall: true,
        ),
      );

      // Step 2: Draw PR = d1
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: d1, y2: 0, stepIndex: 2, isDiagonal: true, midLabel: 'd₁ = ${_fmt(d1)} cm'));
      pts.add(QuadGeomPoint(x: 0, y: 0, label: vP, stepIndex: 2, labelDx: -14, labelDy: 4, showTick: true));
      pts.add(QuadGeomPoint(x: d1, y: 0, label: vR, stepIndex: 2, labelDx: 14, labelDy: 4, showTick: true));
      steps.add(
        QuadConstStep(
          stepNumber: 2,
          toolUsed: 'Ruler & Compasses',
          title: 'Step 2: Draw First Diagonal \$\\overline{$vP$vR} = ${_fmt(d1)}\\text{ cm}\$',
          description: '• Draw straight horizontal diagonal **\$\\overline{$vP$vR} = ${_fmt(d1)}\\text{ cm}\$**.',
          mathLinesLaTeX: ['|$vP$vR| = ${_fmt(d1)}\\text{ cm}'],
        ),
      );

      // Step 3: Perpendicular bisector to locate midpoint M
      _addPerpBisectorArcs(x1: 0, y1: 0, x2: d1, y2: 0, stepIndex: 3, arcs: arcs, pins: pins, label1: vP, label2: vR);
      final double pbH = d1 * 0.42;
      segs.add(QuadGeomSegment(x1: h1, y1: -pbH, x2: h1, y2: pbH, stepIndex: 3, isGuideline: true, isDashed: true));
      pts.add(QuadGeomPoint(x: h1, y: 0, label: 'M', stepIndex: 3, labelDx: 12, labelDy: 14));
      steps.add(
        QuadConstStep(
          stepNumber: 3,
          toolUsed: 'Pair of Compasses & Ruler',
          title: 'Step 3: Bisect \$\\overline{$vP$vR}\$ to Locate Exact Midpoint \$M\$',
          description:
          '• Construct the light perpendicular bisector of **\$\\overline{$vP$vR}\$** to pin down exact midpoint **\$M\$** so **\$|$vP M| = |M$vR| = ${_fmt(h1)}\\text{ cm}\$**.',
          mathLinesLaTeX: ['|$vP M| = |M$vR| = ${_fmt(h1)}\\text{ cm}'],
        ),
      );

      // Step 4: Construct slanted line through M at angle θ
      final double arcR = math.min(math.min(h1, h2) * 0.55, 1.5);
      final String angDesc = _addAngleConstructionArcs(
        vx: h1,
        vy: 0,
        baseDirRad: 0,
        deg: theta,
        signDir: 1,
        arcRadius: arcR,
        stepIndex: 4,
        arcs: arcs,
        pins: pins,
        vertexLabel: 'M',
      );
      final double extL = h2 + 0.85;
      segs.add(QuadGeomSegment(
        x1: h1 - extL * math.cos(rad),
        y1: -extL * math.sin(rad),
        x2: h1 + extL * math.cos(rad),
        y2: extL * math.sin(rad),
        stepIndex: 4,
        isGuideline: true,
      ));
      steps.add(
        QuadConstStep(
          stepNumber: 4,
          toolUsed: _isSpecialAngle(theta) ? 'Compasses & Ruler' : 'Protractor & Ruler',
          title: 'Step 4: Draw a Slanted Line Through \$M\$ at \$${_fmt(theta)}^\\circ\$ to \$\\overline{$vP$vR}\$',
          description: '• $angDesc\n• Extend the slanted line straight through **\$M\$** both above and below **\$\\overline{$vP$vR}\$**.',
          mathLinesLaTeX: ['\\angle $vS M$vR = \\mathbf{${_fmt(theta)}^\\circ}'],
        ),
      );

      // Step 5: Cut off h2 above (S) and below (Q)
      arcs.add(_arcThrough(cx: h1, cy: 0, tx: sx, ty: sy, stepIndex: 5, sweepDeg: 34));
      arcs.add(_arcThrough(cx: h1, cy: 0, tx: qx, ty: qy, stepIndex: 5, sweepDeg: 34));
      pts.add(QuadGeomPoint(x: sx, y: sy, label: vS, stepIndex: 5, labelDx: 10, labelDy: -14));
      pts.add(QuadGeomPoint(x: qx, y: qy, label: vQ, stepIndex: 5, labelDx: -10, labelDy: 16));
      pins.add(QuadGeomCompassPin(x: h1, y: 0, pinLabel: 'Pin at M (cut ±${_fmt(h2)} cm)', stepIndex: 5));
      steps.add(
        QuadConstStep(
          stepNumber: 5,
          toolUsed: 'Pair of Compasses',
          title: 'Step 5: With Centre \$M\$ and Radius \$${_fmt(h2)}\\text{ cm}\$, Cut \$$vS\$ Above & \$$vQ\$ Below',
          description:
          '• Open compasses to **\$${_fmt(d2)} \\div 2 = ${_fmt(h2)}\\text{ cm}\$**.\n'
              '• Plant at **\$M\$** and cut the slanted line above at **\$$vS\$** and below at **\$$vQ\$**!',
          mathLinesLaTeX: ['|M$vS| = |M$vQ| = ${_fmt(h2)}\\text{ cm} \\implies |$vQ$vS| = ${_fmt(d2)}\\text{ cm}'],
        ),
      );

      // Step 6: Join PQRS with parallel chevrons
      segs.add(QuadGeomSegment(x1: qx, y1: qy, x2: sx, y2: sy, stepIndex: 6, isDiagonal: true, isDashed: true));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: qx, y2: qy, stepIndex: 6, isFinalShapeSide: true, parallelChevrons: 1, equalTickMarks: 1, midLabel: '${_fmt(sidePQ)} cm'));
      segs.add(QuadGeomSegment(x1: qx, y1: qy, x2: d1, y2: 0, stepIndex: 6, isFinalShapeSide: true, parallelChevrons: 2, equalTickMarks: 2, midLabel: '${_fmt(sideQR)} cm'));
      segs.add(QuadGeomSegment(x1: d1, y1: 0, x2: sx, y2: sy, stepIndex: 6, isFinalShapeSide: true, parallelChevrons: 1, equalTickMarks: 1));
      segs.add(QuadGeomSegment(x1: sx, y1: sy, x2: 0, y2: 0, stepIndex: 6, isFinalShapeSide: true, parallelChevrons: 2, equalTickMarks: 2));
      steps.add(
        QuadConstStep(
          stepNumber: 6,
          toolUsed: 'Ruler & Pencil',
          title: 'Step 6: Join \$$vP$vQ$vR$vS\$ & Mark Parallel Opposite Sides!',
          description:
          '• Join **\$$vP$vQ, $vQ$vR, $vR$vS,\$** and **\$$vS$vP\$**.\n'
              '• Notice opposite sides are automatically equal and parallel: **\$|$vP$vQ| = |$vS$vR| \\approx ${_fmt(sidePQ)}\\text{ cm}\$** and **\$|$vQ$vR| = |$vP$vS| \\approx ${_fmt(sideQR)}\\text{ cm}\$**!',
          mathLinesLaTeX: [
            '|$vP$vQ| = |$vR$vS| \\approx \\mathbf{${_fmt(sidePQ)}\\text{ cm}}, \\qquad |$vQ$vR| = |$vP$vS| \\approx \\mathbf{${_fmt(sideQR)}\\text{ cm}}',
          ],
        ),
      );

      final String headerTex =
          '\\textbf{Construct Parallelogram } $vP$vQ$vR$vS \\; (d_1=${_fmt(d1)}, \\; d_2=${_fmt(d2)}\\text{ cm}, \\; ${ _fmt(theta)}^\\circ)';
      return QuadConstResult(
        quadMode: 2,
        variant: 0,
        propertyRecallTitle: propTitle,
        propertyRecallBody: propBody,
        finalAnswersLaTeX: {
          'Side Pair 1': '|$vP$vQ|=|$vR$vS| \\approx \\mathbf{${_fmt(sidePQ)}\\text{ cm}}',
          'Side Pair 2': '|$vQ$vR|=|$vP$vS| \\approx \\mathbf{${_fmt(sideQR)}\\text{ cm}}',
          'Area': '\\mathbf{${_fmt(area)}\\text{ cm}^2}',
        },
        workingsLaTeX: _buildProtocol(headerTex, steps, [
          '\\textbf{Sides: } ${_fmt(sidePQ)}\\text{ cm} \\text{ and } ${_fmt(sideQR)}\\text{ cm}, \\quad \\text{Area} = ${_fmt(area)}\\text{ cm}^2',
        ]),
        steps: steps,
        canvasData: QuadConstCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: headerTex,
          subHeaderLaTeX: '\\text{Diagonals bisect at } M \\; (\\angle = ${_fmt(theta)}^\\circ)',
          card1Title: 'Diagonals',
          card1LaTeX: '${_fmt(d1)}, \\; ${_fmt(d2)}\\text{ cm}',
          card2Title: 'Adjacent Sides',
          card2LaTeX: '${_fmt(sidePQ)}, \\; ${_fmt(sideQR)}\\text{ cm}',
          card3Title: 'Area',
          card3LaTeX: '${_fmt(area)}\\text{ cm}^2',
          bottomSummaryLaTeX: '\\text{Parallelogram } $vP$vQ$vR$vS: \\; \\text{Sides } ${_fmt(sidePQ)}, \\; ${_fmt(sideQR)}\\text{ cm}',
        ),
      );
    } else {
      // Variant B: Given 2 Adjacent Sides (a, b) & Included Angle θ
      final double a = _parsePos(p1Raw, 'Base Side |$vP$vQ|');
      final double b = _parsePos(p2Raw, 'Slant Side |$vP$vS|');
      final double theta = _parsePos(p3Raw, 'Included Angle ∠$vP (°)');
      if (theta >= 179) {
        throw const FormatException('Included angle must be strictly less than 180°.');
      }

      final double rad = _degToRad(theta);
      final double sx = b * math.cos(rad);
      final double sy = b * math.sin(rad);
      final double rx = a + sx;
      final double ry = sy;
      final double diagPR = _dist(0, 0, rx, ry);
      final double diagQS = _dist(a, 0, sx, sy);
      final double area = a * b * math.sin(rad);

      const String propTitle = 'Secret Property of a Parallelogram (Opposite Sides)';
      final String propBody =
          'Opposite sides of a parallelogram are **equal and parallel** (**\$|$vS$vR| = |$vP$vQ| = ${_fmt(a)}\\text{ cm}\$** and **\$|$vQ$vR| = |$vP$vS| = ${_fmt(b)}\\text{ cm}\$**)! Swinging an arc of radius **\$${_fmt(a)}\\text{ cm}\$** from **\$$vS\$** and **\$${_fmt(b)}\\text{ cm}\$** from **\$$vQ\$** locks in **\$$vR\$** automatically!';

      steps.add(
        QuadConstStep(
          stepNumber: 1,
          toolUsed: 'Property Recall',
          title: 'Step 1: Unlock the Parallelogram Equal-Opposite-Sides Property!',
          description: '• **Property:** $propBody',
          mathLinesLaTeX: [
            '|$vP$vQ| = |$vS$vR| = ${_fmt(a)}\\text{ cm}, \\qquad |$vP$vS| = |$vQ$vR| = ${_fmt(b)}\\text{ cm}',
          ],
          isPropertyRecall: true,
        ),
      );

      final double leftExt = theta >= 75 ? math.min(a * 0.35, 2.0) : 0.0;
      if (leftExt > 0) {
        segs.add(QuadGeomSegment(x1: -leftExt, y1: 0, x2: 0, y2: 0, stepIndex: 2, isGuideline: true));
      }
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: a, y2: 0, stepIndex: 2, isFinalShapeSide: true, parallelChevrons: 1, equalTickMarks: 1, midLabel: '${_fmt(a)} cm'));
      pts.add(QuadGeomPoint(x: 0, y: 0, label: vP, stepIndex: 2, labelDx: -12, labelDy: 16, showTick: true));
      pts.add(QuadGeomPoint(x: a, y: 0, label: vQ, stepIndex: 2, labelDx: 12, labelDy: 16, showTick: true));
      steps.add(
        QuadConstStep(
          stepNumber: 2,
          toolUsed: 'Ruler & Compasses',
          title: 'Step 2: Draw Base Side \$\\overline{$vP$vQ} = ${_fmt(a)}\\text{ cm}\$',
          description: '• Draw base **\$\\overline{$vP$vQ} = ${_fmt(a)}\\text{ cm}\$**${leftExt > 0 ? ' (extending lightly left of $vP so the semicircle fits cleanly)' : ''}.',
          mathLinesLaTeX: ['|$vP$vQ| = ${_fmt(a)}\\text{ cm}'],
        ),
      );

      final double arcR = math.min(math.min(a, b) * 0.38, 1.7);
      final String angDesc = _addAngleConstructionArcs(
        vx: 0,
        vy: 0,
        baseDirRad: 0,
        deg: theta,
        signDir: 1,
        arcRadius: arcR,
        stepIndex: 3,
        arcs: arcs,
        pins: pins,
        vertexLabel: vP,
      );
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: (b + 0.85) * math.cos(rad), y2: (b + 0.85) * math.sin(rad), stepIndex: 3, isGuideline: true, arrowEnd: true));
      arcs.add(_arcThrough(cx: 0, cy: 0, tx: sx, ty: sy, stepIndex: 3, sweepDeg: 30));
      pts.add(QuadGeomPoint(x: sx, y: sy, label: vS, stepIndex: 3, labelDx: -14, labelDy: -12));
      steps.add(
        QuadConstStep(
          stepNumber: 3,
          toolUsed: _isSpecialAngle(theta) ? 'Compasses & Ruler' : 'Protractor & Ruler',
          title: 'Step 3: Construct \$\\angle $vP = ${_fmt(theta)}^\\circ\$ & Cut Off \$|$vP$vS| = ${_fmt(b)}\\text{ cm}\$',
          description: '• $angDesc\n• With pin at **\$$vP\$** and radius **\$${_fmt(b)}\\text{ cm}\$**, cut the ray at **\$$vS\$**.',
          mathLinesLaTeX: ['\\angle $vS$vP$vQ = ${_fmt(theta)}^\\circ, \\qquad |$vP$vS| = ${_fmt(b)}\\text{ cm}'],
        ),
      );

      arcs.add(_arcThrough(cx: sx, cy: sy, tx: rx, ty: ry, stepIndex: 4, sweepDeg: 32));
      arcs.add(_arcThrough(cx: a, cy: 0, tx: rx, ty: ry, stepIndex: 4, sweepDeg: 32));
      pts.add(QuadGeomPoint(x: rx, y: ry, label: vR, stepIndex: 4, labelDx: 14, labelDy: -12));
      pins.add(QuadGeomCompassPin(x: sx, y: sy, pinLabel: 'Pin at $vS (r=${_fmt(a)}) & $vQ (r=${_fmt(b)})', stepIndex: 4));
      steps.add(
        QuadConstStep(
          stepNumber: 4,
          toolUsed: 'Pair of Compasses',
          title: 'Step 4: Swing Arc \$r=${_fmt(a)}\\text{ cm}\$ From \$$vS\$ & Arc \$r=${_fmt(b)}\\text{ cm}\$ From \$$vQ\$ to Cross at \$$vR\$',
          description:
          '• Open compasses to **\$${_fmt(a)}\\text{ cm}\$**, pin at **\$$vS\$**, and swing an arc to the right.\n'
              '• Open compasses to **\$${_fmt(b)}\\text{ cm}\$**, pin at **\$$vQ\$**, and cross the previous arc cleanly at **\$$vR\$**!',
          mathLinesLaTeX: ['|$vS$vR| = ${_fmt(a)}\\text{ cm}, \\qquad |$vQ$vR| = ${_fmt(b)}\\text{ cm}'],
        ),
      );

      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: sx, y2: sy, stepIndex: 5, isFinalShapeSide: true, parallelChevrons: 2, equalTickMarks: 2, midLabel: '${_fmt(b)} cm'));
      segs.add(QuadGeomSegment(x1: a, y1: 0, x2: rx, y2: ry, stepIndex: 5, isFinalShapeSide: true, parallelChevrons: 2, equalTickMarks: 2));
      segs.add(QuadGeomSegment(x1: sx, y1: sy, x2: rx, y2: ry, stepIndex: 5, isFinalShapeSide: true, parallelChevrons: 1, equalTickMarks: 1));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: rx, y2: ry, stepIndex: 5, isDiagonal: true, isDashed: true, midLabel: '${_fmt(diagPR)} cm'));
      segs.add(QuadGeomSegment(x1: a, y1: 0, x2: sx, y2: sy, stepIndex: 5, isDiagonal: true, isDashed: true));
      steps.add(
        QuadConstStep(
          stepNumber: 5,
          toolUsed: 'Ruler & Pencil',
          title: 'Step 5: Join \$$vQ$vR\$ & \$$vS$vR\$ to Complete Parallelogram \$$vP$vQ$vR$vS\$!',
          description:
          '• Darken all 4 sides with matching parallel arrows (`>` and `>>`).\n'
              '• Measured diagonals: **\$|$vP$vR| \\approx ${_fmt(diagPR)}\\text{ cm}\$** and **\$|$vQ$vS| \\approx ${_fmt(diagQS)}\\text{ cm}\$**!',
          mathLinesLaTeX: [
            '|$vP$vR| \\approx \\mathbf{${_fmt(diagPR)}\\text{ cm}}, \\qquad |$vQ$vS| \\approx \\mathbf{${_fmt(diagQS)}\\text{ cm}}',
          ],
        ),
      );

      final String headerTex =
          '\\textbf{Construct Parallelogram } $vP$vQ$vR$vS \\; (${_fmt(a)}, \\; ${_fmt(b)}\\text{ cm}, \\; ${_fmt(theta)}^\\circ)';
      return QuadConstResult(
        quadMode: 2,
        variant: 1,
        propertyRecallTitle: propTitle,
        propertyRecallBody: propBody,
        finalAnswersLaTeX: {
          'Diagonals': '|$vP$vR|=${_fmt(diagPR)}, \\; |$vQ$vS|=${_fmt(diagQS)}\\text{ cm}',
          'Interior Angles': '\\angle $vP=\\angle $vR=${_fmt(theta)}^\\circ, \\; \\angle $vQ=\\angle $vS=${_fmt(180 - theta)}^\\circ',
          'Area': '\\mathbf{${_fmt(area)}\\text{ cm}^2}',
        },
        workingsLaTeX: _buildProtocol(headerTex, steps, [
          '\\textbf{Diagonals: } |$vP$vR| \\approx ${_fmt(diagPR)}\\text{ cm}, \\; |$vQ$vS| \\approx ${_fmt(diagQS)}\\text{ cm}',
        ]),
        steps: steps,
        canvasData: QuadConstCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: headerTex,
          subHeaderLaTeX: '\\angle $vP=${_fmt(theta)}^\\circ, \\; \\angle $vQ=${_fmt(180 - theta)}^\\circ',
          card1Title: 'Adjacent Sides',
          card1LaTeX: '${_fmt(a)}, \\; ${_fmt(b)}\\text{ cm}',
          card2Title: 'Diagonals',
          card2LaTeX: '${_fmt(diagPR)}, \\; ${_fmt(diagQS)}\\text{ cm}',
          card3Title: 'Area',
          card3LaTeX: '${_fmt(area)}\\text{ cm}^2',
          bottomSummaryLaTeX: '\\text{Parallelogram } $vP$vQ$vR$vS: \\; d_1=${_fmt(diagPR)}, \\; d_2=${_fmt(diagQS)}\\text{ cm}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 3: KITE (Example 4 — Axis + Opposite Angles OR Both Diagonals + Split)
  // ===========================================================================
  static QuadConstResult _solveKite({
    required int variant,
    required String labelsRaw,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final v = _parseLabels(labelsRaw, ['A', 'B', 'C', 'D']);
    final String vA = v[0], vB = v[1], vC = v[2], vD = v[3];

    final List<QuadGeomPoint> pts = [];
    final List<QuadGeomSegment> segs = [];
    final List<QuadGeomArc> arcs = [];
    final List<QuadGeomRightAngle> rAngles = [];
    final List<QuadGeomCompassPin> pins = [];
    final List<QuadConstStep> steps = [];

    if (variant == 0) {
      // Variant A: Main Axis d (BD) + Opposite Angles α (at B) & β (at D)
      final double d = _parsePos(p1Raw, 'Main Axis |$vB$vD|');
      final double alpha = _parsePos(p2Raw, 'Angle ∠$vB (°)');
      final double beta = _parsePos(p3Raw, 'Angle ∠$vD (°)');
      final double halfA = alpha / 2.0;
      final double halfB = beta / 2.0;
      if (halfA >= 179 || halfB >= 179 || halfA + halfB >= 179.5) {
        throw FormatException(
          'Impossible Kite! Half-angles (${_fmt(halfA)}° + ${_fmt(halfB)}° = ${_fmt(halfA + halfB)}°) must sum to strictly less than 180° so the rays meet!',
        );
      }

      final double sideAng = 180.0 - halfA - halfB;
      final double sinS = math.sin(_degToRad(sideAng));
      final double lenBA = d * math.sin(_degToRad(halfB)) / sinS;
      final double lenDA = d * math.sin(_degToRad(halfA)) / sinS;
      final double ax = lenBA * math.cos(_degToRad(halfA));
      final double ay = lenBA * math.sin(_degToRad(halfA));
      final double minorDiag = 2.0 * ay;
      final double area = 0.5 * d * minorDiag;

      const String propTitle = 'Secret Property of a Kite (Line of Symmetry!)';
      final String propBody =
          'The main axis **\$\\overline{$vB$vD}\$** of a kite is its **exact line of symmetry**, so it cuts **BOTH opposite angles exactly in half**: **\$\\frac{${_fmt(alpha)}^\\circ}{2} = ${_fmt(halfA)}^\\circ\$** at **\$$vB\$** and **\$\\frac{${_fmt(beta)}^\\circ}{2} = ${_fmt(halfB)}^\\circ\$** at **\$$vD\$** on BOTH sides of the axis!';

      steps.add(
        QuadConstStep(
          stepNumber: 1,
          toolUsed: 'Property Recall',
          title: 'Step 1: Unlock Kite Symmetry & Compute Both Half-Angles!',
          description: '• **Property:** $propBody',
          mathLinesLaTeX: [
            '\\text{At } $vB: \\; \\frac{${_fmt(alpha)}^\\circ}{2} = \\mathbf{${_fmt(halfA)}^\\circ} \\text{ above \\& below}',
            '\\text{At } $vD: \\; \\frac{${_fmt(beta)}^\\circ}{2} = \\mathbf{${_fmt(halfB)}^\\circ} \\text{ above \\& below}',
          ],
          isPropertyRecall: true,
        ),
      );

      // Step 2: Draw main symmetry axis BD = d
      final double pad = math.min(d * 0.25, 1.5);
      segs.add(QuadGeomSegment(x1: -pad, y1: 0, x2: 0, y2: 0, stepIndex: 2, isGuideline: true));
      segs.add(QuadGeomSegment(x1: d, y1: 0, x2: d + pad, y2: 0, stepIndex: 2, isGuideline: true));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: d, y2: 0, stepIndex: 2, isDiagonal: true, isDashed: true, midLabel: 'Axis |$vB$vD| = ${_fmt(d)} cm'));
      pts.add(QuadGeomPoint(x: 0, y: 0, label: vB, stepIndex: 2, labelDx: -14, labelDy: 4, showTick: true));
      pts.add(QuadGeomPoint(x: d, y: 0, label: vD, stepIndex: 2, labelDx: 14, labelDy: 4, showTick: true));
      steps.add(
        QuadConstStep(
          stepNumber: 2,
          toolUsed: 'Ruler & Pencil',
          title: 'Step 2: Draw Symmetry Axis \$\\overline{$vB$vD} = ${_fmt(d)}\\text{ cm}\$',
          description: '• Draw the main axis **\$\\overline{$vB$vD} = ${_fmt(d)}\\text{ cm}\$** horizontally across the centre of your page, leaving room above and below.',
          mathLinesLaTeX: ['|$vB$vD| = ${_fmt(d)}\\text{ cm}'],
        ),
      );

      // Step 3: Construct halfA above and below BD at B
      final double arcR = math.min(d * 0.24, 1.45);
      final String gB = _addAngleConstructionArcs(
        vx: 0,
        vy: 0,
        baseDirRad: 0,
        deg: halfA,
        signDir: 1,
        arcRadius: arcR,
        stepIndex: 3,
        arcs: arcs,
        pins: pins,
        vertexLabel: vB,
      );
      _addAngleConstructionArcs(
        vx: 0,
        vy: 0,
        baseDirRad: 0,
        deg: halfA,
        signDir: -1,
        arcRadius: arcR,
        stepIndex: 3,
        arcs: arcs,
        pins: pins,
        vertexLabel: vB,
      );
      final double rLenB = lenBA + 0.9;
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: rLenB * math.cos(_degToRad(halfA)), y2: rLenB * math.sin(_degToRad(halfA)), stepIndex: 3, isGuideline: true, arrowEnd: true));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: rLenB * math.cos(_degToRad(halfA)), y2: -rLenB * math.sin(_degToRad(halfA)), stepIndex: 3, isGuideline: true, arrowEnd: true));
      steps.add(
        QuadConstStep(
          stepNumber: 3,
          toolUsed: _isSpecialAngle(halfA) ? 'Compasses & Ruler' : 'Protractor & Ruler',
          title: 'Step 3: At \$$vB\$, Construct \$${_fmt(halfA)}^\\circ\$ on BOTH Sides of Axis \$\\overline{$vB$vD}\$',
          description:
          '• $gB\n'
              '• Repeat symmetrically **below** **\$\\overline{$vB$vD}\$** so the full angle at **\$$vB\$** is **\$${_fmt(halfA)}^\\circ + ${_fmt(halfA)}^\\circ = ${_fmt(alpha)}^\\circ\$**!',
          mathLinesLaTeX: ['\\angle $vA$vB$vD = \\angle $vC$vB$vD = ${_fmt(halfA)}^\\circ \\implies \\angle $vA$vB$vC = \\mathbf{${_fmt(alpha)}^\\circ}'],
        ),
      );

      // Step 4: Construct halfB above and below BD at D to intersect at A and C
      final String gD = _addAngleConstructionArcs(
        vx: d,
        vy: 0,
        baseDirRad: math.pi,
        deg: halfB,
        signDir: -1,
        arcRadius: arcR,
        stepIndex: 4,
        arcs: arcs,
        pins: pins,
        vertexLabel: vD,
      );
      _addAngleConstructionArcs(
        vx: d,
        vy: 0,
        baseDirRad: math.pi,
        deg: halfB,
        signDir: 1,
        arcRadius: arcR,
        stepIndex: 4,
        arcs: arcs,
        pins: pins,
        vertexLabel: vD,
      );
      final double rLenD = lenDA + 0.9;
      final double dirUp = math.pi - _degToRad(halfB);
      final double dirDn = math.pi + _degToRad(halfB);
      segs.add(QuadGeomSegment(x1: d, y1: 0, x2: d + rLenD * math.cos(dirUp), y2: rLenD * math.sin(dirUp), stepIndex: 4, isGuideline: true, arrowEnd: true));
      segs.add(QuadGeomSegment(x1: d, y1: 0, x2: d + rLenD * math.cos(dirDn), y2: rLenD * math.sin(dirDn), stepIndex: 4, isGuideline: true, arrowEnd: true));
      pts.add(QuadGeomPoint(x: ax, y: ay, label: vA, stepIndex: 4, labelDy: -16));
      pts.add(QuadGeomPoint(x: ax, y: -ay, label: vC, stepIndex: 4, labelDy: 16));
      steps.add(
        QuadConstStep(
          stepNumber: 4,
          toolUsed: _isSpecialAngle(halfB) ? 'Compasses & Ruler' : 'Protractor & Ruler',
          title: 'Step 4: At \$$vD\$, Construct \$${_fmt(halfB)}^\\circ\$ on BOTH Sides — Rays Meet at \$$vA\$ and \$$vC\$!',
          description:
          '• $gD\n'
              '• Repeat symmetrically **below** **\$\\overline{$vB$vD}\$**! The upper rays meet cleanly at **\$$vA\$** and the lower rays meet at **\$$vC\$**!',
          mathLinesLaTeX: ['\\angle $vA$vD$vB = \\angle $vC$vD$vB = ${_fmt(halfB)}^\\circ \\implies \\angle $vA$vD$vC = \\mathbf{${_fmt(beta)}^\\circ}'],
        ),
      );

      // Step 5: Darken kite ABCD & verify equal pairs
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: ax, y2: ay, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 1, midLabel: '${_fmt(lenBA)} cm'));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: ax, y2: -ay, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 1));
      segs.add(QuadGeomSegment(x1: d, y1: 0, x2: ax, y2: ay, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 2, midLabel: '${_fmt(lenDA)} cm'));
      segs.add(QuadGeomSegment(x1: d, y1: 0, x2: ax, y2: -ay, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 2));
      segs.add(QuadGeomSegment(x1: ax, y1: -ay, x2: ax, y2: ay, stepIndex: 5, isDiagonal: true, isDashed: true));
      rAngles.add(QuadGeomRightAngle(vx: ax, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(0.38, ay * 0.2), stepIndex: 5));
      steps.add(
        QuadConstStep(
          stepNumber: 5,
          toolUsed: 'Ruler & Pencil',
          title: 'Step 5: Darken Kite \$$vA$vB$vC$vD\$ & Verify Equal Adjacent Pairs!',
          description:
          '• Darken sides **\$$vB$vA, $vB$vC, $vD$vA,\$** and **\$$vD$vC\$**.\n'
              '• **Symmetry Verification:** **\$|$vB$vA| = |$vB$vC| \\approx ${_fmt(lenBA)}\\text{ cm}\$**, **\$|$vD$vA| = |$vD$vC| \\approx ${_fmt(lenDA)}\\text{ cm}\$**, and minor diagonal **\$|$vA$vC| \\approx ${_fmt(minorDiag)}\\text{ cm}\$**!',
          mathLinesLaTeX: [
            '|$vB$vA| = |$vB$vC| \\approx \\mathbf{${_fmt(lenBA)}\\text{ cm}}, \\qquad |$vD$vA| = |$vD$vC| \\approx \\mathbf{${_fmt(lenDA)}\\text{ cm}}',
            '\\text{Minor Diagonal } |$vA$vC| \\approx \\mathbf{${_fmt(minorDiag)}\\text{ cm}}, \\qquad \\angle $vA = \\angle $vC = ${_fmt(sideAng, maxDec: 1)}^\\circ',
          ],
        ),
      );

      final String headerTex =
          '\\textbf{Construct Kite } $vA$vB$vC$vD \\; (|$vB$vD|=${_fmt(d)}\\text{ cm}, \\; \\angle $vB=${_fmt(alpha)}^\\circ, \\; \\angle $vD=${_fmt(beta)}^\\circ)';
      return QuadConstResult(
        quadMode: 3,
        variant: 0,
        propertyRecallTitle: propTitle,
        propertyRecallBody: propBody,
        finalAnswersLaTeX: {
          'Short/Left Pair': '|$vB$vA|=|$vB$vC| \\approx \\mathbf{${_fmt(lenBA)}\\text{ cm}}',
          'Long/Right Pair': '|$vD$vA|=|$vD$vC| \\approx \\mathbf{${_fmt(lenDA)}\\text{ cm}}',
          'Minor Diagonal |$vA$vC|': '\\mathbf{${_fmt(minorDiag)}\\text{ cm}}',
        },
        workingsLaTeX: _buildProtocol(headerTex, steps, [
          '\\textbf{Verified Kite Sides: } ${_fmt(lenBA)}\\text{ cm} \\text{ and } ${_fmt(lenDA)}\\text{ cm}, \\quad \\text{Area} = ${_fmt(area)}\\text{ cm}^2',
        ]),
        steps: steps,
        canvasData: QuadConstCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: headerTex,
          subHeaderLaTeX: '\\text{Half-angles: } ${_fmt(halfA)}^\\circ \\text{ at } $vB, \\; ${_fmt(halfB)}^\\circ \\text{ at } $vD',
          card1Title: '|$vB$vA| = |$vB$vC|',
          card1LaTeX: '${_fmt(lenBA)}\\text{ cm}',
          card2Title: '|$vD$vA| = |$vD$vC|',
          card2LaTeX: '${_fmt(lenDA)}\\text{ cm}',
          card3Title: 'Minor |$vA$vC|',
          card3LaTeX: '\\mathbf{${_fmt(minorDiag)}\\text{ cm}}',
          bottomSummaryLaTeX: '\\text{Kite } $vA$vB$vC$vD: \\; |$vA$vC| \\approx \\mathbf{${_fmt(minorDiag)}\\text{ cm}}, \\; A = ${_fmt(area)}\\text{ cm}^2',
        ),
      );
    } else {
      // Variant B: Main Axis d1 + Minor Axis d2 + Split Distance k from B
      final double d1 = _parsePos(p1Raw, 'Main Axis |$vB$vD|');
      final double d2 = _parsePos(p2Raw, 'Minor Axis |$vA$vC|');
      final double k = _parsePos(p3Raw, 'Intersection Position k From $vB');
      if (k >= d1) {
        throw FormatException('Intersection position k (${_fmt(k)} cm) must be strictly less than main axis (${_fmt(d1)} cm).');
      }

      final double half2 = d2 / 2.0;
      final double side1 = math.sqrt(k * k + half2 * half2);
      final double side2 = math.sqrt((d1 - k) * (d1 - k) + half2 * half2);
      final double area = 0.5 * d1 * d2;

      const String propTitle = 'Secret Property of a Kite (Perpendicular Diagonals)';
      final String propBody =
          'The diagonals of a kite intersect at **exact \$90^\\circ\$**, and the main axis **bisects ONLY the minor axis** into **\$${_fmt(half2)}\\text{ cm}\$** above and **\$${_fmt(half2)}\\text{ cm}\$** below at position **\$k = ${_fmt(k)}\\text{ cm}\$**!';

      steps.add(
        QuadConstStep(
          stepNumber: 1,
          toolUsed: 'Property Recall',
          title: 'Step 1: Unlock the Kite Diagonal-Intersection Property!',
          description: '• **Property:** $propBody',
          mathLinesLaTeX: ['|M$vA| = |M$vC| = \\frac{${_fmt(d2)}}{2} = \\mathbf{${_fmt(half2)}\\text{ cm}}, \\qquad \\overline{$vA$vC} \\perp \\overline{$vB$vD}'],
          isPropertyRecall: true,
        ),
      );

      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: d1, y2: 0, stepIndex: 2, isDiagonal: true, midLabel: 'Main = ${_fmt(d1)} cm'));
      pts.add(QuadGeomPoint(x: 0, y: 0, label: vB, stepIndex: 2, labelDx: -14, labelDy: 4, showTick: true));
      pts.add(QuadGeomPoint(x: d1, y: 0, label: vD, stepIndex: 2, labelDx: 14, labelDy: 4, showTick: true));
      pts.add(QuadGeomPoint(x: k, y: 0, label: 'M', stepIndex: 2, labelDx: 10, labelDy: 14, showTick: true));
      steps.add(
        QuadConstStep(
          stepNumber: 2,
          toolUsed: 'Ruler & Compasses',
          title: 'Step 2: Draw Main Axis \$\\overline{$vB$vD} = ${_fmt(d1)}\\text{ cm}\$ & Mark \$M\$ at \$${_fmt(k)}\\text{ cm}\$ From \$$vB\$',
          description: '• Draw **\$\\overline{$vB$vD} = ${_fmt(d1)}\\text{ cm}\$** and mark point **\$M\$** at **\$|$vB M| = ${_fmt(k)}\\text{ cm}\$**.',
          mathLinesLaTeX: ['|$vB M| = ${_fmt(k)}\\text{ cm}, \\qquad |M$vD| = ${_fmt(d1 - k)}\\text{ cm}'],
        ),
      );

      final double semiR = math.min(math.min(k, d1 - k) * 0.6, 1.3);
      _addPerpendicularAtPointArcs(
        vx: k,
        vy: 0,
        lineDirRad: 0,
        perpDirRad: math.pi / 2,
        semiRadius: semiR,
        stepIndex: 3,
        arcs: arcs,
        pins: pins,
        vertexLabel: 'M',
      );
      segs.add(QuadGeomSegment(x1: k, y1: -(half2 + 0.8), x2: k, y2: half2 + 0.8, stepIndex: 3, isGuideline: true));
      rAngles.add(QuadGeomRightAngle(vx: k, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(0.4, half2 * 0.2), stepIndex: 3));
      steps.add(
        QuadConstStep(
          stepNumber: 3,
          toolUsed: 'Pair of Compasses & Ruler',
          title: 'Step 3: Construct a \$90^\\circ\$ Perpendicular Line Through \$M\$ Extending Above & Below',
          description: '• Erect a **\$90^\\circ\$** perpendicular at **\$M\$** and extend it cleanly both above and below **\$\\overline{$vB$vD}\$**.',
          mathLinesLaTeX: ['\\angle $vA M$vD = 90^\\circ'],
        ),
      );

      arcs.add(_arcThrough(cx: k, cy: 0, tx: k, ty: half2, stepIndex: 4, sweepDeg: 34));
      arcs.add(_arcThrough(cx: k, cy: 0, tx: k, ty: -half2, stepIndex: 4, sweepDeg: 34));
      pts.add(QuadGeomPoint(x: k, y: half2, label: vA, stepIndex: 4, labelDy: -16));
      pts.add(QuadGeomPoint(x: k, y: -half2, label: vC, stepIndex: 4, labelDy: 16));
      pins.add(QuadGeomCompassPin(x: k, y: 0, pinLabel: 'Pin at M (cut ±${_fmt(half2)} cm)', stepIndex: 4));
      steps.add(
        QuadConstStep(
          stepNumber: 4,
          toolUsed: 'Pair of Compasses',
          title: 'Step 4: Cut Off \$${_fmt(half2)}\\text{ cm}\$ Upward (\$$vA\$) and Downward (\$$vC\$) From \$M\$',
          description: '• With pin at **\$M\$** and radius **\$${_fmt(half2)}\\text{ cm}\$**, cut the perpendicular above at **\$$vA\$** and below at **\$$vC\$**.',
          mathLinesLaTeX: ['|M$vA| = |M$vC| = ${_fmt(half2)}\\text{ cm}'],
        ),
      );

      segs.add(QuadGeomSegment(x1: k, y1: -half2, x2: k, y2: half2, stepIndex: 5, isDiagonal: true, isDashed: true));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: k, y2: half2, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 1, midLabel: '${_fmt(side1)} cm'));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: k, y2: -half2, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 1));
      segs.add(QuadGeomSegment(x1: d1, y1: 0, x2: k, y2: half2, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 2, midLabel: '${_fmt(side2)} cm'));
      segs.add(QuadGeomSegment(x1: d1, y1: 0, x2: k, y2: -half2, stepIndex: 5, isFinalShapeSide: true, equalTickMarks: 2));
      steps.add(
        QuadConstStep(
          stepNumber: 5,
          toolUsed: 'Ruler & Pencil',
          title: 'Step 5: Join All 4 Sides to Complete Kite \$$vA$vB$vC$vD\$!',
          description:
          '• Join **\$$vB$vA, $vB$vC, $vD$vA,\$** and **\$$vD$vC\$**.\n'
              '• Verified sides: **\$|$vB$vA| = |$vB$vC| = ${_fmt(side1)}\\text{ cm}\$** and **\$|$vD$vA| = |$vD$vC| = ${_fmt(side2)}\\text{ cm}\$**!',
          mathLinesLaTeX: [
            '|$vB$vA| = |$vB$vC| = \\mathbf{${_fmt(side1)}\\text{ cm}}, \\qquad |$vD$vA| = |$vD$vC| = \\mathbf{${_fmt(side2)}\\text{ cm}}',
          ],
        ),
      );

      final String headerTex =
          '\\textbf{Construct Kite } $vA$vB$vC$vD \\; (d_1=${_fmt(d1)}, \\; d_2=${_fmt(d2)}\\text{ cm}, \\; k=${_fmt(k)}\\text{ cm})';
      return QuadConstResult(
        quadMode: 3,
        variant: 1,
        propertyRecallTitle: propTitle,
        propertyRecallBody: propBody,
        finalAnswersLaTeX: {
          'Adjacent Pair 1': '\\mathbf{${_fmt(side1)}\\text{ cm}}',
          'Adjacent Pair 2': '\\mathbf{${_fmt(side2)}\\text{ cm}}',
          'Area (½ d₁ d₂)': '\\mathbf{${_fmt(area)}\\text{ cm}^2}',
        },
        workingsLaTeX: _buildProtocol(headerTex, steps, [
          '\\textbf{Kite Sides: } ${_fmt(side1)}\\text{ cm} \\text{ and } ${_fmt(side2)}\\text{ cm}, \\quad \\text{Area} = ${_fmt(area)}\\text{ cm}^2',
        ]),
        steps: steps,
        canvasData: QuadConstCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: headerTex,
          subHeaderLaTeX: '\\text{Diagonals meet at } 90^\\circ \\text{ at } M',
          card1Title: 'Pair 1',
          card1LaTeX: '${_fmt(side1)}\\text{ cm}',
          card2Title: 'Pair 2',
          card2LaTeX: '${_fmt(side2)}\\text{ cm}',
          card3Title: 'Area',
          card3LaTeX: '${_fmt(area)}\\text{ cm}^2',
          bottomSummaryLaTeX: '\\text{Kite } $vA$vB$vC$vD: \\; s_1=${_fmt(side1)}, \\; s_2=${_fmt(side2)}\\text{ cm}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 4: TRAPEZIUM (Example 5, Ex 12.1 #3, #5)
  // ===========================================================================
  static QuadConstResult _solveTrapezium({
    required int variant,
    required String labelsRaw,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
  }) {
    final v = _parseLabels(labelsRaw, ['P', 'Q', 'R', 'S']);
    final String vP = v[0], vQ = v[1], vR = v[2], vS = v[3];

    final List<QuadGeomPoint> pts = [];
    final List<QuadGeomSegment> segs = [];
    final List<QuadGeomArc> arcs = [];
    final List<QuadGeomRightAngle> rAngles = [];
    final List<QuadGeomCompassPin> pins = [];
    final List<QuadConstStep> steps = [];

    final double a = _parsePos(p1Raw, 'Bottom Parallel Side |$vP$vQ|');
    final double b = _parsePos(p2Raw, 'Top Parallel Side |$vR$vS|');
    final double theta = _parsePos(p4Raw, 'Base Angle ∠$vQ (°)');
    if (theta >= 179) {
      throw const FormatException('Base angle must be strictly less than 180°.');
    }

    if (variant == 0) {
      // Variant A: Parallel Sides (a, b) + Height (h) + Base Angle θ at Q (Example 5)
      final double h = _parsePos(p3Raw, 'Perpendicular Height h');
      final double rad = _degToRad(theta);
      final double rx = a - h / math.tan(rad);
      final double ry = h;
      final double sx = rx - b;
      final double sy = h;
      final double slantQR = h / math.sin(rad);
      final double sidePS = _dist(0, 0, sx, sy);
      final double area = 0.5 * (a + b) * h;

      const String propTitle = 'Secret Property of a Trapezium (Parallel Height)';
      final String propBody =
          'A trapezium has **ONE pair of opposite parallel sides** (**\$\\overline{$vS$vR} \\parallel \\overline{$vP$vQ}\$**) separated everywhere by the **exact perpendicular height \$h = ${_fmt(h)}\\text{ cm}\$**! Erecting \$90^\\circ\$ at **\$$vQ\$** to height **\$T\$** and then another \$90^\\circ\$ at **\$T\$** guarantees a perfectly parallel top line!';

      steps.add(
        QuadConstStep(
          stepNumber: 1,
          toolUsed: 'Property Recall',
          title: 'Step 1: Unlock the Trapezium Parallel-Height Property!',
          description: '• **Property:** $propBody',
          mathLinesLaTeX: [
            '\\overline{$vS$vR} \\parallel \\overline{$vP$vQ}, \\qquad \\text{Height } h = ${_fmt(h)}\\text{ cm}, \\qquad \\angle $vP$vQ$vR = ${_fmt(theta)}^\\circ',
          ],
          isPropertyRecall: true,
        ),
      );

      // Step 2: Draw base PQ = a
      final double rightExt = math.min(a * 0.35, 1.8);
      segs.add(QuadGeomSegment(x1: a, y1: 0, x2: a + rightExt, y2: 0, stepIndex: 2, isGuideline: true));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: a, y2: 0, stepIndex: 2, isFinalShapeSide: true, parallelChevrons: 1, midLabel: '${_fmt(a)} cm'));
      pts.add(QuadGeomPoint(x: 0, y: 0, label: vP, stepIndex: 2, labelDx: -12, labelDy: 16, showTick: true));
      pts.add(QuadGeomPoint(x: a, y: 0, label: vQ, stepIndex: 2, labelDx: 12, labelDy: 16, showTick: true));
      steps.add(
        QuadConstStep(
          stepNumber: 2,
          toolUsed: 'Ruler & Pencil',
          title: 'Step 2: Draw Base \$\\overline{$vP$vQ} = ${_fmt(a)}\\text{ cm}\$ (Extended Faintly Past \$$vQ\$)',
          description: '• Draw base **\$\\overline{$vP$vQ} = ${_fmt(a)}\\text{ cm}\$**, extending lightly past **\$$vQ\$** so our **\$90^\\circ\$** semicircle sits cleanly on the line.',
          mathLinesLaTeX: ['|$vP$vQ| = ${_fmt(a)}\\text{ cm}'],
        ),
      );

      // Step 3: Erect 90° at Q and cut off height QT = h
      final double semiR = math.min(math.min(a, h) * 0.32, 1.25);
      _addPerpendicularAtPointArcs(
        vx: a,
        vy: 0,
        lineDirRad: 0,
        perpDirRad: math.pi / 2,
        semiRadius: semiR,
        stepIndex: 3,
        arcs: arcs,
        pins: pins,
        vertexLabel: vQ,
      );
      segs.add(QuadGeomSegment(x1: a, y1: 0, x2: a, y2: h + 0.9, stepIndex: 3, isGuideline: true, isDashed: true, midLabel: 'h=${_fmt(h)}'));
      arcs.add(_arcThrough(cx: a, cy: 0, tx: a, ty: h, stepIndex: 3, sweepDeg: 30));
      pts.add(QuadGeomPoint(x: a, y: h, label: 'T', stepIndex: 3, labelDx: 14, labelDy: -6));
      rAngles.add(QuadGeomRightAngle(vx: a, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: math.min(0.4, h * 0.16), stepIndex: 3));
      steps.add(
        QuadConstStep(
          stepNumber: 3,
          toolUsed: 'Pair of Compasses & Ruler',
          title: 'Step 3: Construct \$90^\\circ\$ Perpendicular at \$$vQ\$ & Cut Height \$|$vQ T| = ${_fmt(h)}\\text{ cm}\$',
          description: '• Erect a **\$90^\\circ\$** perpendicular ray upward at **\$$vQ\$**, then set compasses to **\$h = ${_fmt(h)}\\text{ cm}\$** and mark point **\$T\$**.',
          mathLinesLaTeX: ['|$vQ T| = \\mathbf{${_fmt(h)}\\text{ cm}} \\; (\\overline{$vQ T} \\perp \\overline{$vP$vQ})'],
        ),
      );

      // Step 4: Construct base angle θ at Q inward (ray QR)
      final double arcR = math.min(math.min(a, h) * 0.38, 1.4);
      final String angDesc = _addAngleConstructionArcs(
        vx: a,
        vy: 0,
        baseDirRad: math.pi,
        deg: theta,
        signDir: -1,
        arcRadius: arcR,
        stepIndex: 4,
        arcs: arcs,
        pins: pins,
        vertexLabel: vQ,
      );
      final double rayDir = math.pi - rad;
      final double rayLen = slantQR + 0.85;
      segs.add(QuadGeomSegment(x1: a, y1: 0, x2: a + rayLen * math.cos(rayDir), y2: rayLen * math.sin(rayDir), stepIndex: 4, isGuideline: true, arrowEnd: true));
      steps.add(
        QuadConstStep(
          stepNumber: 4,
          toolUsed: _isSpecialAngle(theta) ? 'Compasses & Ruler' : 'Protractor & Ruler',
          title: 'Step 4: Construct Base Angle \$\\angle $vP$vQ$vR = ${_fmt(theta)}^\\circ\$ & Draw Slant Ray',
          description: '• $angDesc\n• Draw the slant guideline ray upward-left from **\$$vQ\$**.',
          mathLinesLaTeX: ['\\angle $vP$vQ$vR = \\mathbf{${_fmt(theta)}^\\circ}'],
        ),
      );

      // Step 5: Construct top parallel line through T (90° at T!) -> meets slant ray at R
      _addPerpendicularAtPointArcs(
        vx: a,
        vy: h,
        lineDirRad: math.pi / 2,
        perpDirRad: math.pi,
        semiRadius: math.min(semiR, 1.0),
        stepIndex: 5,
        arcs: arcs,
        pins: pins,
        vertexLabel: 'T',
      );
      final double leftMost = math.min(0.0, sx) - 0.8;
      segs.add(QuadGeomSegment(x1: a + 0.5, y1: h, x2: leftMost, y2: h, stepIndex: 5, isGuideline: true, arrowEnd: true));
      rAngles.add(QuadGeomRightAngle(vx: a, vy: h, angle1Rad: -math.pi / 2, angle2Rad: math.pi, sizeWorld: math.min(0.38, h * 0.15), stepIndex: 5));
      pts.add(QuadGeomPoint(x: rx, y: ry, label: vR, stepIndex: 5, labelDx: 6, labelDy: -16));
      steps.add(
        QuadConstStep(
          stepNumber: 5,
          toolUsed: 'Pair of Compasses & Ruler',
          title: 'Step 5: Construct a Parallel Line Through \$T\$ (\$90^\\circ\$ at \$T\$) — Cuts Slant Ray at \$$vR\$!',
          description:
          '• Because two lines perpendicular to the same vertical line **\$\\overline{$vQ T}\$** are **guaranteed parallel**, erect **\$90^\\circ\$** leftward at **\$T\$**!\n'
              '• Mark vertex **\$$vR\$** where this parallel line crosses your **\$${_fmt(theta)}^\\circ\$** slant ray!',
          mathLinesLaTeX: ['\\overline{T$vR} \\parallel \\overline{$vP$vQ} \\implies |$vQ$vR| \\approx \\mathbf{${_fmt(slantQR)}\\text{ cm}}'],
        ),
      );

      // Step 6: Cut off top parallel side RS = b from R
      arcs.add(_arcThrough(cx: rx, cy: ry, tx: sx, ty: sy, stepIndex: 6, sweepDeg: 32));
      pts.add(QuadGeomPoint(x: sx, y: sy, label: vS, stepIndex: 6, labelDx: -10, labelDy: -16));
      pins.add(QuadGeomCompassPin(x: rx, y: ry, pinLabel: 'Pin at $vR (cut b = ${_fmt(b)} cm)', stepIndex: 6));
      steps.add(
        QuadConstStep(
          stepNumber: 6,
          toolUsed: 'Pair of Compasses',
          title: 'Step 6: Cut Off Top Parallel Side \$|$vR$vS| = ${_fmt(b)}\\text{ cm}\$ Along the Parallel Line',
          description: '• Set compasses to **\$${_fmt(b)}\\text{ cm}\$**, plant pin at **\$$vR\$**, and cut leftward along the top parallel line to locate **\$$vS\$**!',
          mathLinesLaTeX: ['|$vR$vS| = \\mathbf{${_fmt(b)}\\text{ cm}}'],
        ),
      );

      // Step 7: Join PS and darken trapezium
      segs.add(QuadGeomSegment(x1: a, y1: 0, x2: rx, y2: ry, stepIndex: 7, isFinalShapeSide: true, midLabel: '${_fmt(slantQR)} cm'));
      segs.add(QuadGeomSegment(x1: sx, y1: sy, x2: rx, y2: ry, stepIndex: 7, isFinalShapeSide: true, parallelChevrons: 1, midLabel: '${_fmt(b)} cm'));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: sx, y2: sy, stepIndex: 7, isFinalShapeSide: true, midLabel: '${_fmt(sidePS)} cm'));
      steps.add(
        QuadConstStep(
          stepNumber: 7,
          toolUsed: 'Ruler & Pencil',
          title: 'Step 7: Join \$$vP$vS\$ to Complete Trapezium \$$vP$vQ$vR$vS\$ & Measure Unknown Sides!',
          description:
          '• Join **\$$vP\$** to **\$$vS\$** and darken all 4 sides.\n'
              '• **Verified Measurements:** **\$|$vQ$vR| \\approx ${_fmt(slantQR)}\\text{ cm}\$**, **\$|$vP$vS| \\approx ${_fmt(sidePS)}\\text{ cm}\$**, and Area **\$= \\frac{1}{2}(${_fmt(a)} + ${_fmt(b)})(${_fmt(h)}) = ${_fmt(area)}\\text{ cm}^2\$**!',
          mathLinesLaTeX: [
            '|$vP$vS| \\approx \\mathbf{${_fmt(sidePS)}\\text{ cm}}, \\qquad |$vQ$vR| \\approx \\mathbf{${_fmt(slantQR)}\\text{ cm}}',
            '\\text{Area} = \\frac{1}{2}(${_fmt(a)}+${_fmt(b)}) \\times ${_fmt(h)} = \\mathbf{${_fmt(area)}\\text{ cm}^2}',
          ],
        ),
      );

      final String headerTex =
          '\\textbf{Construct Trapezium } $vP$vQ$vR$vS \\; (a=${_fmt(a)}, \\; b=${_fmt(b)}, \\; h=${_fmt(h)}\\text{ cm}, \\; ${_fmt(theta)}^\\circ)';
      return QuadConstResult(
        quadMode: 4,
        variant: 0,
        propertyRecallTitle: propTitle,
        propertyRecallBody: propBody,
        finalAnswersLaTeX: {
          'Slant |$vQ$vR|': '\\mathbf{${_fmt(slantQR)}\\text{ cm}}',
          'Side |$vP$vS|': '\\mathbf{${_fmt(sidePS)}\\text{ cm}}',
          'Area': '\\mathbf{${_fmt(area)}\\text{ cm}^2}',
        },
        workingsLaTeX: _buildProtocol(headerTex, steps, [
          '\\textbf{Measured Sides: } |$vP$vS| \\approx ${_fmt(sidePS)}\\text{ cm}, \\; |$vQ$vR| \\approx ${_fmt(slantQR)}\\text{ cm}',
        ]),
        steps: steps,
        canvasData: QuadConstCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: headerTex,
          subHeaderLaTeX: '\\overline{$vS$vR} \\parallel \\overline{$vP$vQ}, \\; h = ${_fmt(h)}\\text{ cm}',
          card1Title: 'Parallel Sides',
          card1LaTeX: '${_fmt(a)}, \\; ${_fmt(b)}\\text{ cm}',
          card2Title: '|$vP$vS| & |$vQ$vR|',
          card2LaTeX: '${_fmt(sidePS)}, \\; ${_fmt(slantQR)}\\text{ cm}',
          card3Title: 'Area',
          card3LaTeX: '${_fmt(area)}\\text{ cm}^2',
          bottomSummaryLaTeX: '\\text{Trapezium } $vP$vQ$vR$vS: \\; |$vP$vS| \\approx \\mathbf{${_fmt(sidePS)}\\text{ cm}}',
        ),
      );
    } else {
      // Variant B: Parallel Sides (a, b) + Slant Side (s) + Base Angle θ at Q
      final double s = _parsePos(p3Raw, 'Slant Side |$vQ$vR|');
      final double rad = _degToRad(theta);
      final double h = s * math.sin(rad);
      final double rx = a - s * math.cos(rad);
      final double ry = h;
      final double sx = rx - b;
      final double sy = h;
      final double sidePS = _dist(0, 0, sx, sy);
      final double diagPR = _dist(0, 0, rx, ry);
      final double area = 0.5 * (a + b) * h;

      const String propTitle = 'Secret Property of a Trapezium (Alternate Angles)';
      final String propBody =
          'Because **\$\\overline{$vS$vR} \\parallel \\overline{$vP$vQ}\$**, the alternate interior angle at **\$$vR\$** equals the base angle **\$${_fmt(theta)}^\\circ\$** (or supplementary **\$${_fmt(180 - theta)}^\\circ\$**)! Copying the angle at **\$$vR\$** creates the exact parallel top side!';

      steps.add(
        QuadConstStep(
          stepNumber: 1,
          toolUsed: 'Property Recall',
          title: 'Step 1: Unlock the Trapezium Parallel-Angle Property!',
          description: '• **Property:** $propBody',
          mathLinesLaTeX: ['\\overline{$vS$vR} \\parallel \\overline{$vP$vQ}, \\quad |$vQ$vR| = ${_fmt(s)}\\text{ cm}, \\quad \\angle $vQ = ${_fmt(theta)}^\\circ'],
          isPropertyRecall: true,
        ),
      );

      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: a, y2: 0, stepIndex: 2, isFinalShapeSide: true, parallelChevrons: 1, midLabel: '${_fmt(a)} cm'));
      pts.add(QuadGeomPoint(x: 0, y: 0, label: vP, stepIndex: 2, labelDx: -12, labelDy: 16, showTick: true));
      pts.add(QuadGeomPoint(x: a, y: 0, label: vQ, stepIndex: 2, labelDx: 12, labelDy: 16, showTick: true));
      steps.add(
        QuadConstStep(
          stepNumber: 2,
          toolUsed: 'Ruler & Compasses',
          title: 'Step 2: Draw Base Side \$\\overline{$vP$vQ} = ${_fmt(a)}\\text{ cm}\$',
          description: '• Draw base **\$\\overline{$vP$vQ} = ${_fmt(a)}\\text{ cm}\$** cleanly with a ruler.',
          mathLinesLaTeX: ['|$vP$vQ| = ${_fmt(a)}\\text{ cm}'],
        ),
      );

      final double arcR = math.min(math.min(a, s) * 0.34, 1.5);
      final String angDesc = _addAngleConstructionArcs(
        vx: a,
        vy: 0,
        baseDirRad: math.pi,
        deg: theta,
        signDir: -1,
        arcRadius: arcR,
        stepIndex: 3,
        arcs: arcs,
        pins: pins,
        vertexLabel: vQ,
      );
      final double rayDir = math.pi - rad;
      segs.add(QuadGeomSegment(x1: a, y1: 0, x2: a + (s + 0.8) * math.cos(rayDir), y2: (s + 0.8) * math.sin(rayDir), stepIndex: 3, isGuideline: true, arrowEnd: true));
      arcs.add(_arcThrough(cx: a, cy: 0, tx: rx, ty: ry, stepIndex: 3, sweepDeg: 30));
      pts.add(QuadGeomPoint(x: rx, y: ry, label: vR, stepIndex: 3, labelDx: 10, labelDy: -14));
      steps.add(
        QuadConstStep(
          stepNumber: 3,
          toolUsed: _isSpecialAngle(theta) ? 'Compasses & Ruler' : 'Protractor & Ruler',
          title: 'Step 3: Construct \$\\angle $vQ = ${_fmt(theta)}^\\circ\$ & Cut Off Slant Side \$|$vQ$vR| = ${_fmt(s)}\\text{ cm}\$',
          description: '• $angDesc\n• Open compasses to **\$${_fmt(s)}\\text{ cm}\$** and cut the ray from **\$$vQ\$** to locate **\$$vR\$**.',
          mathLinesLaTeX: ['\\angle $vP$vQ$vR = ${_fmt(theta)}^\\circ, \\qquad |$vQ$vR| = ${_fmt(s)}\\text{ cm}'],
        ),
      );

      // Step 4: Copy angle at R to draw parallel line through R, then cut RS = b
      arcs.add(QuadGeomArc(
        cx: rx,
        cy: ry,
        radius: arcR * 0.85,
        startAngleRad: math.pi,
        sweepAngleRad: _degToRad(180 - theta),
        stepIndex: 4,
        isAngleMarker: true,
        label: '${_fmt(180 - theta)}°',
      ));
      segs.add(QuadGeomSegment(x1: rx, y1: ry, x2: sx - 0.8, y2: sy, stepIndex: 4, isGuideline: true, arrowEnd: true));
      arcs.add(_arcThrough(cx: rx, cy: ry, tx: sx, ty: sy, stepIndex: 4, sweepDeg: 30));
      pts.add(QuadGeomPoint(x: sx, y: sy, label: vS, stepIndex: 4, labelDx: -12, labelDy: -14));
      pins.add(QuadGeomCompassPin(x: rx, y: ry, pinLabel: 'Pin at $vR (parallel + cut b=${_fmt(b)})', stepIndex: 4));
      steps.add(
        QuadConstStep(
          stepNumber: 4,
          toolUsed: 'Pair of Compasses & Ruler',
          title: 'Step 4: Construct Parallel Line Through \$$vR\$ & Cut Top Side \$|$vR$vS| = ${_fmt(b)}\\text{ cm}\$',
          description:
          '• Through **\$$vR\$**, construct a line **parallel** to **\$\\overline{$vP$vQ}\$** (interior angle **\$\\angle $vS$vR$vQ = 180^\\circ - ${_fmt(theta)}^\\circ = ${_fmt(180 - theta)}^\\circ\$**).\n'
              '• Cut off **\$|$vR$vS| = ${_fmt(b)}\\text{ cm}\$** along this parallel line to mark **\$$vS\$**!',
          mathLinesLaTeX: ['\\overline{$vS$vR} \\parallel \\overline{$vP$vQ}, \\qquad |$vR$vS| = ${_fmt(b)}\\text{ cm}'],
        ),
      );

      // Step 5: Complete PS + show height & diagonal
      segs.add(QuadGeomSegment(x1: a, y1: 0, x2: rx, y2: ry, stepIndex: 5, isFinalShapeSide: true, midLabel: '${_fmt(s)} cm'));
      segs.add(QuadGeomSegment(x1: sx, y1: sy, x2: rx, y2: ry, stepIndex: 5, isFinalShapeSide: true, parallelChevrons: 1, midLabel: '${_fmt(b)} cm'));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: sx, y2: sy, stepIndex: 5, isFinalShapeSide: true, midLabel: '${_fmt(sidePS)} cm'));
      segs.add(QuadGeomSegment(x1: rx, y1: ry, x2: rx, y2: 0, stepIndex: 5, isDashed: true, isFollowUpResult: true, midLabel: 'h=${_fmt(h)}'));
      rAngles.add(QuadGeomRightAngle(vx: rx, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(0.38, h * 0.16), stepIndex: 5));
      steps.add(
        QuadConstStep(
          stepNumber: 5,
          toolUsed: 'Ruler & Pencil',
          title: 'Step 5: Join \$$vP$vS\$ & Measure Height \$h\$, Side \$|$vP$vS|\$, and Diagonal \$|$vP$vR|\$',
          description:
          '• Join **\$$vP\$** to **\$$vS\$** to complete trapezium **\$$vP$vQ$vR$vS\$**.\n'
              '• **Verified Results:** Height **\$h = ${_fmt(s)}\\sin(${_fmt(theta)}^\\circ) = ${_fmt(h)}\\text{ cm}\$**, **\$|$vP$vS| \\approx ${_fmt(sidePS)}\\text{ cm}\$**, and diagonal **\$|$vP$vR| \\approx ${_fmt(diagPR)}\\text{ cm}\$**!',
          mathLinesLaTeX: [
            'h = \\mathbf{${_fmt(h)}\\text{ cm}}, \\quad |$vP$vS| \\approx \\mathbf{${_fmt(sidePS)}\\text{ cm}}, \\quad |$vP$vR| \\approx \\mathbf{${_fmt(diagPR)}\\text{ cm}}',
          ],
        ),
      );

      final String headerTex =
          '\\textbf{Construct Trapezium } $vP$vQ$vR$vS \\; (a=${_fmt(a)}, \\; b=${_fmt(b)}, \\; s=${_fmt(s)}\\text{ cm}, \\; ${_fmt(theta)}^\\circ)';
      return QuadConstResult(
        quadMode: 4,
        variant: 1,
        propertyRecallTitle: propTitle,
        propertyRecallBody: propBody,
        finalAnswersLaTeX: {
          'Height h': '\\mathbf{${_fmt(h)}\\text{ cm}}',
          'Side |$vP$vS|': '\\mathbf{${_fmt(sidePS)}\\text{ cm}}',
          'Diagonal |$vP$vR|': '\\mathbf{${_fmt(diagPR)}\\text{ cm}}',
        },
        workingsLaTeX: _buildProtocol(headerTex, steps, [
          '\\textbf{Results: } h = ${_fmt(h)}\\text{ cm}, \\; |$vP$vS| \\approx ${_fmt(sidePS)}\\text{ cm}, \\; \\text{Area} = ${_fmt(area)}\\text{ cm}^2',
        ]),
        steps: steps,
        canvasData: QuadConstCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: headerTex,
          subHeaderLaTeX: 'h = ${_fmt(h)}\\text{ cm}, \\; \\text{Area} = ${_fmt(area)}\\text{ cm}^2',
          card1Title: 'Height h',
          card1LaTeX: '\\mathbf{${_fmt(h)}\\text{ cm}}',
          card2Title: 'Side |$vP$vS|',
          card2LaTeX: '${_fmt(sidePS)}\\text{ cm}',
          card3Title: 'Area',
          card3LaTeX: '${_fmt(area)}\\text{ cm}^2',
          bottomSummaryLaTeX: '\\text{Trapezium } $vP$vQ$vR$vS: \\; h=${_fmt(h)}, \\; |$vP$vS|=${_fmt(sidePS)}\\text{ cm}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 5: IRREGULAR / GENERAL QUADRILATERAL (Example 6, Ex 12.1 #1, #9)
  // ===========================================================================
  static QuadConstResult _solveIrregularQuad({
    required int variant,
    required String labelsRaw,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
    required String p5Raw,
  }) {
    final List<QuadGeomPoint> pts = [];
    final List<QuadGeomSegment> segs = [];
    final List<QuadGeomArc> arcs = [];
    final List<QuadGeomRightAngle> rAngles = [];
    final List<QuadGeomCompassPin> pins = [];
    final List<QuadConstStep> steps = [];

    if (variant == 0) {
      // Variant A: 4 Sides + 1 Corner Angle (Ex 12.1 #1)
      // v0 (bottom-left), v1 (bottom-right), v2 (top-right), v3 (top-left)
      final v = _parseLabels(labelsRaw, ['S', 'R', 'Q', 'P']);
      final String v0 = v[0], v1 = v[1], v2 = v[2], v3 = v[3];

      final double sBase = _parsePos(p1Raw, 'Base |$v0$v1|');
      final double sLeft = _parsePos(p2Raw, 'Left Side |$v0$v3|');
      final double ang0 = _parsePos(p3Raw, 'Corner Angle ∠$v0 (°)');
      final double sTop = _parsePos(p4Raw, 'Top Side |$v3$v2|');
      final double sRight = _parsePos(p5Raw, 'Right Side |$v1$v2|');
      if (ang0 >= 179) {
        throw const FormatException('Corner angle must be strictly less than 180°.');
      }

      final double rad = _degToRad(ang0);
      final double x3 = sLeft * math.cos(rad);
      final double y3 = sLeft * math.sin(rad);
      final double diag13 = _dist(sBase, 0, x3, y3);

      if (sTop + sRight <= diag13 + 1e-6 || (sTop - sRight).abs() >= diag13 - 1e-6) {
        throw FormatException(
          'Impossible Quadrilateral! Distance |$v1$v3| = ${_fmt(diag13)} cm, so arcs of radius ${_fmt(sTop)} cm and ${_fmt(sRight)} cm cannot intersect!',
        );
      }

      final p2 = _circleCircleIntersect(x3, y3, sTop, sBase, 0, sRight, pickUpper: true);
      final double x2 = p2.x, y2 = p2.y;
      final double diag02 = _dist(0, 0, x2, y2);

      const String propTitle = 'The Secret Split Trick (Two Triangles!)';
      final String propBody =
          'To construct ANY irregular quadrilateral, **split it into TWO triangles**! Build Triangle 1 (**\$\\triangle $v0$v1$v3\$**) first using **SAS**, then lock in the 4th corner **\$$v2\$** using **SSS** (two crossing compass arcs from **\$$v3\$** and **\$$v1\$**)!';

      steps.add(
        QuadConstStep(
          stepNumber: 1,
          toolUsed: 'Property Recall',
          title: 'Step 1: Split the Irregular Quadrilateral Into Two Triangles (SAS + SSS)!',
          description: '• **Strategy:** $propBody',
          mathLinesLaTeX: [
            '\\text{Triangle 1 (SAS): } |$v0$v1|=${_fmt(sBase)}, \\; |$v0$v3|=${_fmt(sLeft)}, \\; \\angle $v0=${_fmt(ang0)}^\\circ',
            '\\text{Triangle 2 (SSS): } |$v3$v2|=${_fmt(sTop)}, \\; |$v1$v2|=${_fmt(sRight)}',
          ],
          isPropertyRecall: true,
        ),
      );

      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: sBase, y2: 0, stepIndex: 2, isFinalShapeSide: true, midLabel: '${_fmt(sBase)} cm'));
      pts.add(QuadGeomPoint(x: 0, y: 0, label: v0, stepIndex: 2, labelDx: -12, labelDy: 16, showTick: true));
      pts.add(QuadGeomPoint(x: sBase, y: 0, label: v1, stepIndex: 2, labelDx: 12, labelDy: 16, showTick: true));
      steps.add(
        QuadConstStep(
          stepNumber: 2,
          toolUsed: 'Ruler & Compasses',
          title: 'Step 2: Draw Base Side \$\\overline{$v0$v1} = ${_fmt(sBase)}\\text{ cm}\$',
          description: '• Draw base **\$\\overline{$v0$v1} = ${_fmt(sBase)}\\text{ cm}\$** cleanly with your ruler.',
          mathLinesLaTeX: ['|$v0$v1| = ${_fmt(sBase)}\\text{ cm}'],
        ),
      );

      final double arcR = math.min(math.min(sBase, sLeft) * 0.34, 1.55);
      final String angDesc = _addAngleConstructionArcs(
        vx: 0,
        vy: 0,
        baseDirRad: 0,
        deg: ang0,
        signDir: 1,
        arcRadius: arcR,
        stepIndex: 3,
        arcs: arcs,
        pins: pins,
        vertexLabel: v0,
      );
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: (sLeft + 0.8) * math.cos(rad), y2: (sLeft + 0.8) * math.sin(rad), stepIndex: 3, isGuideline: true, arrowEnd: true));
      arcs.add(_arcThrough(cx: 0, cy: 0, tx: x3, ty: y3, stepIndex: 3, sweepDeg: 30));
      pts.add(QuadGeomPoint(x: x3, y: y3, label: v3, stepIndex: 3, labelDx: -14, labelDy: -12));
      steps.add(
        QuadConstStep(
          stepNumber: 3,
          toolUsed: _isSpecialAngle(ang0) ? 'Compasses & Ruler' : 'Protractor & Ruler',
          title: 'Step 3: Construct \$\\angle $v0 = ${_fmt(ang0)}^\\circ\$ & Cut Side \$|$v0$v3| = ${_fmt(sLeft)}\\text{ cm}\$',
          description: '• $angDesc\n• Open compasses to **\$${_fmt(sLeft)}\\text{ cm}\$** and cut the ray at **\$$v3\$**.',
          mathLinesLaTeX: ['\\angle $v3$v0$v1 = ${_fmt(ang0)}^\\circ, \\qquad |$v0$v3| = ${_fmt(sLeft)}\\text{ cm}'],
        ),
      );

      arcs.add(_arcThrough(cx: x3, cy: y3, tx: x2, ty: y2, stepIndex: 4, sweepDeg: 34));
      arcs.add(_arcThrough(cx: sBase, cy: 0, tx: x2, ty: y2, stepIndex: 4, sweepDeg: 34));
      pts.add(QuadGeomPoint(x: x2, y: y2, label: v2, stepIndex: 4, labelDx: 14, labelDy: -12));
      pins.add(QuadGeomCompassPin(x: x3, y: y3, pinLabel: 'Pin at $v3 (r=${_fmt(sTop)}) & $v1 (r=${_fmt(sRight)})', stepIndex: 4));
      steps.add(
        QuadConstStep(
          stepNumber: 4,
          toolUsed: 'Pair of Compasses',
          title: 'Step 4: Swing Arc \$r=${_fmt(sTop)}\\text{ cm}\$ From \$$v3\$ & \$r=${_fmt(sRight)}\\text{ cm}\$ From \$$v1\$ → Cross at \$$v2\$!',
          description:
          '• Plant pin at **\$$v3\$** with radius **\$${_fmt(sTop)}\\text{ cm}\$** and swing an arc.\n'
              '• Plant pin at **\$$v1\$** with radius **\$${_fmt(sRight)}\\text{ cm}\$** and cross the previous arc cleanly at **\$$v2\$**!',
          mathLinesLaTeX: ['|$v3$v2| = ${_fmt(sTop)}\\text{ cm}, \\qquad |$v1$v2| = ${_fmt(sRight)}\\text{ cm}'],
        ),
      );

      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: x3, y2: y3, stepIndex: 5, isFinalShapeSide: true, midLabel: '${_fmt(sLeft)} cm'));
      segs.add(QuadGeomSegment(x1: x3, y1: y3, x2: x2, y2: y2, stepIndex: 5, isFinalShapeSide: true, midLabel: '${_fmt(sTop)} cm'));
      segs.add(QuadGeomSegment(x1: sBase, y1: 0, x2: x2, y2: y2, stepIndex: 5, isFinalShapeSide: true, midLabel: '${_fmt(sRight)} cm'));
      segs.add(QuadGeomSegment(x1: sBase, y1: 0, x2: x3, y2: y3, stepIndex: 5, isDiagonal: true, isDashed: true, midLabel: '${_fmt(diag13)} cm'));
      steps.add(
        QuadConstStep(
          stepNumber: 5,
          toolUsed: 'Ruler & Pencil',
          title: 'Step 5: Join \$$v3$v2\$ & \$$v1$v2\$ to Complete Quadrilateral \$$v0$v1$v2$v3\$ & Measure Diagonals!',
          description:
          '• Darken all 4 sides cleanly.\n'
              '• Verified diagonals: **\$|$v1$v3| \\approx ${_fmt(diag13)}\\text{ cm}\$** and **\$|$v0$v2| \\approx ${_fmt(diag02)}\\text{ cm}\$**!',
          mathLinesLaTeX: [
            '|$v1$v3| \\approx \\mathbf{${_fmt(diag13)}\\text{ cm}}, \\qquad |$v0$v2| \\approx \\mathbf{${_fmt(diag02)}\\text{ cm}}',
          ],
        ),
      );

      final String headerTex =
          '\\textbf{Construct Quadrilateral } $v0$v1$v2$v3 \\; (\\text{4 Sides + } \\angle $v0=${_fmt(ang0)}^\\circ)';
      return QuadConstResult(
        quadMode: 5,
        variant: 0,
        propertyRecallTitle: propTitle,
        propertyRecallBody: propBody,
        finalAnswersLaTeX: {
          'Diagonal |$v1$v3|': '\\mathbf{${_fmt(diag13)}\\text{ cm}}',
          'Diagonal |$v0$v2|': '\\mathbf{${_fmt(diag02)}\\text{ cm}}',
          'Perimeter': '${_fmt(sBase + sLeft + sTop + sRight)}\\text{ cm}',
        },
        workingsLaTeX: _buildProtocol(headerTex, steps, [
          '\\textbf{Diagonals: } |$v1$v3| \\approx ${_fmt(diag13)}\\text{ cm}, \\; |$v0$v2| \\approx ${_fmt(diag02)}\\text{ cm}',
        ]),
        steps: steps,
        canvasData: QuadConstCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: headerTex,
          subHeaderLaTeX: '\\text{Built as 2 Triangles (SAS + SSS)}',
          card1Title: 'Diagonal |$v1$v3|',
          card1LaTeX: '\\mathbf{${_fmt(diag13)}\\text{ cm}}',
          card2Title: 'Diagonal |$v0$v2|',
          card2LaTeX: '\\mathbf{${_fmt(diag02)}\\text{ cm}}',
          card3Title: 'Perimeter',
          card3LaTeX: '${_fmt(sBase + sLeft + sTop + sRight)}\\text{ cm}',
          bottomSummaryLaTeX: '\\text{Quad } $v0$v1$v2$v3: \\; |$v1$v3|=${_fmt(diag13)}, \\; |$v0$v2|=${_fmt(diag02)}\\text{ cm}',
        ),
      );
    } else if (variant == 1) {
      // Variant B: 4 Sides + 1 Diagonal (SSS + SSS, Ex 12.1 #9)
      final v = _parseLabels(labelsRaw, ['O', 'P', 'M', 'N']);
      final String v0 = v[0], v1 = v[1], v2 = v[2], v3 = v[3];

      final double sBase = _parsePos(p1Raw, 'Base |$v0$v1|');
      final double sRight = _parsePos(p2Raw, 'Side |$v1$v2|');
      final double sDiag = _parsePos(p3Raw, 'Diagonal |$v0$v2|');
      final double sLeft = _parsePos(p4Raw, 'Side |$v0$v3|');
      final double sTop = _parsePos(p5Raw, 'Side |$v2$v3|');

      if (sBase + sRight <= sDiag + 1e-6 || sBase + sDiag <= sRight + 1e-6 || sRight + sDiag <= sBase + 1e-6) {
        throw const FormatException('Impossible Triangle 1! Base, right side, and diagonal violate the Triangle Inequality.');
      }
      if (sDiag + sLeft <= sTop + 1e-6 || sDiag + sTop <= sLeft + 1e-6 || sLeft + sTop <= sDiag + 1e-6) {
        throw const FormatException('Impossible Triangle 2! Diagonal, left side, and top side violate the Triangle Inequality.');
      }

      final p2 = _circleCircleIntersect(0, 0, sDiag, sBase, 0, sRight, pickUpper: true);
      final double x2 = p2.x, y2 = p2.y;
      final p3 = _circleCircleIntersect(0, 0, sLeft, x2, y2, sTop, pickUpper: true);
      final double x3 = p3.x, y3 = p3.y;
      final double otherDiag = _dist(sBase, 0, x3, y3);

      const String propTitle = 'The Secret Split Trick (SSS + SSS!)';
      final String propBody =
          'A diagonal divides the quadrilateral into **TWO SSS triangles** sharing diagonal **\$\\overline{$v0$v2} = ${_fmt(sDiag)}\\text{ cm}\$**! Build **\$\\triangle $v0$v1$v2\$** first using compass arcs, then build **\$\\triangle $v0$v2$v3\$** on top of the diagonal!';

      steps.add(
        QuadConstStep(
          stepNumber: 1,
          toolUsed: 'Property Recall',
          title: 'Step 1: Split Into Two SSS Triangles Along Diagonal \$\\overline{$v0$v2}\$!',
          description: '• **Strategy:** $propBody',
          mathLinesLaTeX: [
            '\\triangle $v0$v1$v2: \\; ${_fmt(sBase)}, \\; ${_fmt(sRight)}, \\; ${_fmt(sDiag)}\\text{ cm}',
            '\\triangle $v0$v2$v3: \\; ${_fmt(sDiag)}, \\; ${_fmt(sLeft)}, \\; ${_fmt(sTop)}\\text{ cm}',
          ],
          isPropertyRecall: true,
        ),
      );

      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: sBase, y2: 0, stepIndex: 2, isFinalShapeSide: true, midLabel: '${_fmt(sBase)} cm'));
      pts.add(QuadGeomPoint(x: 0, y: 0, label: v0, stepIndex: 2, labelDx: -12, labelDy: 16, showTick: true));
      pts.add(QuadGeomPoint(x: sBase, y: 0, label: v1, stepIndex: 2, labelDx: 12, labelDy: 16, showTick: true));
      steps.add(
        QuadConstStep(
          stepNumber: 2,
          toolUsed: 'Ruler & Compasses',
          title: 'Step 2: Draw Base Side \$\\overline{$v0$v1} = ${_fmt(sBase)}\\text{ cm}\$',
          description: '• Draw base **\$\\overline{$v0$v1} = ${_fmt(sBase)}\\text{ cm}\$** cleanly with your ruler.',
          mathLinesLaTeX: ['|$v0$v1| = ${_fmt(sBase)}\\text{ cm}'],
        ),
      );

      arcs.add(_arcThrough(cx: 0, cy: 0, tx: x2, ty: y2, stepIndex: 3, sweepDeg: 34));
      arcs.add(_arcThrough(cx: sBase, cy: 0, tx: x2, ty: y2, stepIndex: 3, sweepDeg: 34));
      pts.add(QuadGeomPoint(x: x2, y: y2, label: v2, stepIndex: 3, labelDx: 14, labelDy: -10));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: x2, y2: y2, stepIndex: 3, isDiagonal: true, isDashed: true, midLabel: 'Diag ${_fmt(sDiag)}'));
      pins.add(QuadGeomCompassPin(x: 0, y: 0, pinLabel: 'Pin at $v0 (r=${_fmt(sDiag)}) & $v1 (r=${_fmt(sRight)})', stepIndex: 3));
      steps.add(
        QuadConstStep(
          stepNumber: 3,
          toolUsed: 'Pair of Compasses',
          title: 'Step 3: Construct Triangle 1 (\$\\triangle $v0$v1$v2\$) via SSS to Locate \$$v2\$!',
          description:
          '• Swing arc radius **\$${_fmt(sDiag)}\\text{ cm}\$** from **\$$v0\$** and arc radius **\$${_fmt(sRight)}\\text{ cm}\$** from **\$$v1\$** to intersect at **\$$v2\$**.\n'
              '• Join diagonal **\$\\overline{$v0$v2}\$** lightly!',
          mathLinesLaTeX: ['|$v0$v2| = ${_fmt(sDiag)}\\text{ cm}, \\qquad |$v1$v2| = ${_fmt(sRight)}\\text{ cm}'],
        ),
      );

      arcs.add(_arcThrough(cx: 0, cy: 0, tx: x3, ty: y3, stepIndex: 4, sweepDeg: 34));
      arcs.add(_arcThrough(cx: x2, cy: y2, tx: x3, ty: y3, stepIndex: 4, sweepDeg: 34));
      pts.add(QuadGeomPoint(x: x3, y: y3, label: v3, stepIndex: 4, labelDx: -14, labelDy: -12));
      pins.add(QuadGeomCompassPin(x: x2, y: y2, pinLabel: 'Pin at $v0 (r=${_fmt(sLeft)}) & $v2 (r=${_fmt(sTop)})', stepIndex: 4));
      steps.add(
        QuadConstStep(
          stepNumber: 4,
          toolUsed: 'Pair of Compasses',
          title: 'Step 4: Construct Triangle 2 (\$\\triangle $v0$v2$v3\$) Above Diagonal to Locate \$$v3\$!',
          description:
          '• Swing arc radius **\$${_fmt(sLeft)}\\text{ cm}\$** from **\$$v0\$** and arc radius **\$${_fmt(sTop)}\\text{ cm}\$** from **\$$v2\$** above the diagonal to cross cleanly at **\$$v3\$**!',
          mathLinesLaTeX: ['|$v0$v3| = ${_fmt(sLeft)}\\text{ cm}, \\qquad |$v2$v3| = ${_fmt(sTop)}\\text{ cm}'],
        ),
      );

      segs.add(QuadGeomSegment(x1: sBase, y1: 0, x2: x2, y2: y2, stepIndex: 5, isFinalShapeSide: true, midLabel: '${_fmt(sRight)} cm'));
      segs.add(QuadGeomSegment(x1: x2, y1: y2, x2: x3, y2: y3, stepIndex: 5, isFinalShapeSide: true, midLabel: '${_fmt(sTop)} cm'));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: x3, y2: y3, stepIndex: 5, isFinalShapeSide: true, midLabel: '${_fmt(sLeft)} cm'));
      steps.add(
        QuadConstStep(
          stepNumber: 5,
          toolUsed: 'Ruler & Pencil',
          title: 'Step 5: Join All 4 Sides of \$$v0$v1$v2$v3\$ & Measure the Other Diagonal \$|$v1$v3|\$!',
          description:
          '• Darken sides **\$$v1$v2, $v2$v3,\$** and **\$$v0$v3\$**.\n'
              '• Measured second diagonal: **\$|$v1$v3| \\approx ${_fmt(otherDiag)}\\text{ cm}\$**!',
          mathLinesLaTeX: ['\\text{Second Diagonal } |$v1$v3| \\approx \\mathbf{${_fmt(otherDiag)}\\text{ cm}}'],
        ),
      );

      final String headerTex =
          '\\textbf{Construct Quadrilateral } $v0$v1$v2$v3 \\; (\\text{4 Sides + Diagonal } ${_fmt(sDiag)}\\text{ cm})';
      return QuadConstResult(
        quadMode: 5,
        variant: 1,
        propertyRecallTitle: propTitle,
        propertyRecallBody: propBody,
        finalAnswersLaTeX: {
          'Given Diagonal |$v0$v2|': '${_fmt(sDiag)}\\text{ cm}',
          'Other Diagonal |$v1$v3|': '\\mathbf{${_fmt(otherDiag)}\\text{ cm}}',
          'Perimeter': '${_fmt(sBase + sRight + sTop + sLeft)}\\text{ cm}',
        },
        workingsLaTeX: _buildProtocol(headerTex, steps, [
          '\\textbf{Measured Diagonal: } |$v1$v3| \\approx \\mathbf{${_fmt(otherDiag)}\\text{ cm}}',
        ]),
        steps: steps,
        canvasData: QuadConstCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: headerTex,
          subHeaderLaTeX: '\\text{Two SSS Triangles Sharing Diagonal } |$v0$v2|=${_fmt(sDiag)}\\text{ cm}',
          card1Title: 'Given Diagonal',
          card1LaTeX: '${_fmt(sDiag)}\\text{ cm}',
          card2Title: 'Other Diagonal',
          card2LaTeX: '\\mathbf{${_fmt(otherDiag)}\\text{ cm}}',
          card3Title: 'Perimeter',
          card3LaTeX: '${_fmt(sBase + sRight + sTop + sLeft)}\\text{ cm}',
          bottomSummaryLaTeX: '\\text{Quad } $v0$v1$v2$v3: \\; |$v1$v3| \\approx \\mathbf{${_fmt(otherDiag)}\\text{ cm}}',
        ),
      );
    } else {
      // Variant C: 4 Sides + Angle With Diagonal (Example 6 — Zero-Skipped-Step Fill-In!)
      final v = _parseLabels(labelsRaw, ['A', 'B', 'C', 'D']);
      final String vA = v[0], vB = v[1], vC = v[2], vD = v[3];

      final double sAB = _parsePos(p1Raw, 'Base |$vA$vB|');
      final double angCAB = _parsePos(p2Raw, 'Diagonal Angle ∠$vC$vA$vB (°)');
      final double sBC = _parsePos(p3Raw, 'Side |$vB$vC|');
      final double sAD = _parsePos(p4Raw, 'Side |$vA$vD|');
      final double sCD = _parsePos(p5Raw, 'Side |$vC$vD|');
      if (angCAB >= 179) {
        throw const FormatException('Diagonal angle must be strictly less than 180°.');
      }

      // Ray from A(0,0) at angle angCAB: P(t) = (t cos θ, t sin θ).
      // Solve |P(t) - B(sAB, 0)|^2 = sBC^2 -> t^2 - 2 t sAB cos θ + (sAB^2 - sBC^2) = 0
      final double rad = _degToRad(angCAB);
      final double bCoeff = -2.0 * sAB * math.cos(rad);
      final double cCoeff = sAB * sAB - sBC * sBC;
      final double disc = bCoeff * bCoeff - 4.0 * cCoeff;
      if (disc < 0) {
        throw FormatException(
          'Impossible Shape! An arc of radius ${_fmt(sBC)} cm from $vB cannot reach the ${_fmt(angCAB)}° ray from $vA!',
        );
      }
      final double t1 = (-bCoeff + math.sqrt(disc)) / 2.0;
      final double t2 = (-bCoeff - math.sqrt(disc)) / 2.0;
      final double diagAC = t1 > 1e-6 ? t1 : t2;
      if (diagAC <= 1e-6) {
        throw const FormatException('No valid positive intersection along the diagonal ray.');
      }

      final double cx = diagAC * math.cos(rad);
      final double cy = diagAC * math.sin(rad);

      if (sAD + sCD <= diagAC + 1e-6 || (sAD - sCD).abs() >= diagAC - 1e-6) {
        throw FormatException(
          'Impossible Upper Triangle! Diagonal |$vA$vC| = ${_fmt(diagAC)} cm cannot close with sides ${_fmt(sAD)} cm and ${_fmt(sCD)} cm.',
        );
      }

      final pD = _circleCircleIntersect(0, 0, sAD, cx, cy, sCD, pickUpper: true);
      final double dx = pD.x, dy = pD.y;

      const String propTitle = 'Zero-Skipped-Step Strategy (Angle With Diagonal!)';
      final String propBody =
          'We are given angle **\$\\angle $vC$vA$vB = ${_fmt(angCAB)}^\\circ\$** with the **diagonal \$\\overline{$vA$vC}\$**! First draw the **\$${_fmt(angCAB)}^\\circ\$** ray from **\$$vA\$**, cut it with an arc of radius **\$|$vB$vC| = ${_fmt(sBC)}\\text{ cm}\$** from **\$$vB\$** to find **\$$vC\$**, and then locate **\$$vD\$** above **\$\\overline{$vA$vC}\$** using two compass arcs!';

      steps.add(
        QuadConstStep(
          stepNumber: 1,
          toolUsed: 'Property Recall',
          title: 'Step 1: Plan the 2-Triangle Construction Using Diagonal Ray \$\\overrightarrow{$vA$vC}\$!',
          description: '• **Strategy:** $propBody',
          mathLinesLaTeX: [
            '\\text{Find } $vC: \\; \\angle $vC$vA$vB = ${_fmt(angCAB)}^\\circ \\text{ cut by } r = |$vB$vC| = ${_fmt(sBC)}\\text{ cm}',
            '\\text{Find } $vD: \\; r_1 = |$vA$vD| = ${_fmt(sAD)}\\text{ cm}, \\; r_2 = |$vC$vD| = ${_fmt(sCD)}\\text{ cm}',
          ],
          isPropertyRecall: true,
        ),
      );

      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: sAB, y2: 0, stepIndex: 2, isFinalShapeSide: true, midLabel: '${_fmt(sAB)} cm'));
      pts.add(QuadGeomPoint(x: 0, y: 0, label: vA, stepIndex: 2, labelDx: -12, labelDy: 16, showTick: true));
      pts.add(QuadGeomPoint(x: sAB, y: 0, label: vB, stepIndex: 2, labelDx: 12, labelDy: 16, showTick: true));
      steps.add(
        QuadConstStep(
          stepNumber: 2,
          toolUsed: 'Ruler & Compasses',
          title: 'Step 2: Draw Base Side \$\\overline{$vA$vB} = ${_fmt(sAB)}\\text{ cm}\$',
          description: '• Draw base **\$\\overline{$vA$vB} = ${_fmt(sAB)}\\text{ cm}\$** neatly with your ruler.',
          mathLinesLaTeX: ['|$vA$vB| = ${_fmt(sAB)}\\text{ cm}'],
        ),
      );

      final double arcR = math.min(sAB * 0.42, 1.5);
      final String angDesc = _addAngleConstructionArcs(
        vx: 0,
        vy: 0,
        baseDirRad: 0,
        deg: angCAB,
        signDir: 1,
        arcRadius: arcR,
        stepIndex: 3,
        arcs: arcs,
        pins: pins,
        vertexLabel: vA,
      );
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: (diagAC + 1.0) * math.cos(rad), y2: (diagAC + 1.0) * math.sin(rad), stepIndex: 3, isGuideline: true, arrowEnd: true));
      steps.add(
        QuadConstStep(
          stepNumber: 3,
          toolUsed: _isSpecialAngle(angCAB) ? 'Compasses & Ruler' : 'Protractor & Ruler',
          title: 'Step 3: Construct Diagonal Ray at \$\\angle $vC$vA$vB = ${_fmt(angCAB)}^\\circ\$ From \$$vA\$',
          description: '• $angDesc\n• Extend the diagonal guideline ray well outward so the arc from **\$$vB\$** can cross it!',
          mathLinesLaTeX: ['\\angle $vC$vA$vB = \\mathbf{${_fmt(angCAB)}^\\circ}'],
        ),
      );

      arcs.add(_arcThrough(cx: sAB, cy: 0, tx: cx, ty: cy, stepIndex: 4, sweepDeg: 38));
      pts.add(QuadGeomPoint(x: cx, y: cy, label: vC, stepIndex: 4, labelDx: 14, labelDy: -6));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: cx, y2: cy, stepIndex: 4, isDiagonal: true, isDashed: true, midLabel: 'Diag ≈ ${_fmt(diagAC)}'));
      pins.add(QuadGeomCompassPin(x: sAB, y: 0, pinLabel: 'Pin at $vB (r = ${_fmt(sBC)} cm)', stepIndex: 4));
      steps.add(
        QuadConstStep(
          stepNumber: 4,
          toolUsed: 'Pair of Compasses',
          title: 'Step 4: Swing Radius \$${_fmt(sBC)}\\text{ cm}\$ From \$$vB\$ to Cut the Ray at \$$vC\$!',
          description:
          '• Open compasses to **\$${_fmt(sBC)}\\text{ cm}\$**, plant pin at **\$$vB\$**, and swing an arc cutting the **\$${_fmt(angCAB)}^\\circ\$** ray at **\$$vC\$**!\n'
              '• This automatically forms diagonal **\$|$vA$vC| \\approx ${_fmt(diagAC)}\\text{ cm}\$**!',
          mathLinesLaTeX: ['|$vB$vC| = ${_fmt(sBC)}\\text{ cm} \\implies |$vA$vC| \\approx \\mathbf{${_fmt(diagAC)}\\text{ cm}}'],
        ),
      );

      arcs.add(_arcThrough(cx: 0, cy: 0, tx: dx, ty: dy, stepIndex: 5, sweepDeg: 34));
      arcs.add(_arcThrough(cx: cx, cy: cy, tx: dx, ty: dy, stepIndex: 5, sweepDeg: 34));
      pts.add(QuadGeomPoint(x: dx, y: dy, label: vD, stepIndex: 5, labelDx: -12, labelDy: -14));
      pins.add(QuadGeomCompassPin(x: cx, y: cy, pinLabel: 'Pin at $vA (r=${_fmt(sAD)}) & $vC (r=${_fmt(sCD)})', stepIndex: 5));
      steps.add(
        QuadConstStep(
          stepNumber: 5,
          toolUsed: 'Pair of Compasses',
          title: 'Step 5: Swing \$r=${_fmt(sAD)}\\text{ cm}\$ From \$$vA\$ & \$r=${_fmt(sCD)}\\text{ cm}\$ From \$$vC\$ Above Diagonal → \$$vD\$!',
          description:
          '• With pin at **\$$vA\$** and radius **\$${_fmt(sAD)}\\text{ cm}\$**, swing an arc above **\$\\overline{$vA$vC}\$**.\n'
              '• With pin at **\$$vC\$** and radius **\$${_fmt(sCD)}\\text{ cm}\$**, cross that arc cleanly at **\$$vD\$**!',
          mathLinesLaTeX: ['|$vA$vD| = ${_fmt(sAD)}\\text{ cm}, \\qquad |$vC$vD| = ${_fmt(sCD)}\\text{ cm}'],
        ),
      );

      segs.add(QuadGeomSegment(x1: sAB, y1: 0, x2: cx, y2: cy, stepIndex: 6, isFinalShapeSide: true, midLabel: '${_fmt(sBC)} cm'));
      segs.add(QuadGeomSegment(x1: cx, y1: cy, x2: dx, y2: dy, stepIndex: 6, isFinalShapeSide: true, midLabel: '${_fmt(sCD)} cm'));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: dx, y2: dy, stepIndex: 6, isFinalShapeSide: true, midLabel: '${_fmt(sAD)} cm'));
      steps.add(
        QuadConstStep(
          stepNumber: 6,
          toolUsed: 'Ruler & Pencil',
          title: 'Step 6: Join \$$vB$vC, $vC$vD,\$ and \$$vA$vD\$ & Measure Diagonal \$|$vA$vC|\$!',
          description:
          '• Darken all 4 outer sides of quadrilateral **\$$vA$vB$vC$vD\$**.\n'
              '• **Verified Measurement:** Diagonal **\$|$vA$vC| \\approx ${_fmt(diagAC)}\\text{ cm}\$**!',
          mathLinesLaTeX: ['\\text{Diagonal } |$vA$vC| \\approx \\mathbf{${_fmt(diagAC)}\\text{ cm}}'],
        ),
      );

      final String headerTex =
          '\\textbf{Construct Quadrilateral } $vA$vB$vC$vD \\; (\\angle $vC$vA$vB=${_fmt(angCAB)}^\\circ)';
      return QuadConstResult(
        quadMode: 5,
        variant: 2,
        propertyRecallTitle: propTitle,
        propertyRecallBody: propBody,
        finalAnswersLaTeX: {
          'Diagonal |$vA$vC|': '\\mathbf{${_fmt(diagAC)}\\text{ cm}}',
          'Diagonal |$vB$vD|': '\\mathbf{${_fmt(_dist(sAB, 0, dx, dy))}\\text{ cm}}',
          'Perimeter': '${_fmt(sAB + sBC + sCD + sAD)}\\text{ cm}',
        },
        workingsLaTeX: _buildProtocol(headerTex, steps, [
          '\\textbf{Measured Diagonal: } |$vA$vC| \\approx \\mathbf{${_fmt(diagAC)}\\text{ cm}}',
        ]),
        steps: steps,
        canvasData: QuadConstCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: headerTex,
          subHeaderLaTeX: '\\text{Complete Zero-Skipped-Step Construction}',
          card1Title: 'Diagonal |$vA$vC|',
          card1LaTeX: '\\mathbf{${_fmt(diagAC)}\\text{ cm}}',
          card2Title: 'Diagonal |$vB$vD|',
          card2LaTeX: '${_fmt(_dist(sAB, 0, dx, dy))}\\text{ cm}',
          card3Title: 'Perimeter',
          card3LaTeX: '${_fmt(sAB + sBC + sCD + sAD)}\\text{ cm}',
          bottomSummaryLaTeX: '\\text{Quad } $vA$vB$vC$vD: \\; |$vA$vC| \\approx \\mathbf{${_fmt(diagAC)}\\text{ cm}}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 6: WAEC LINE-RATIO DIVISION m : n + PERPENDICULAR INSIDE TRIANGLE
  // (Example 7 & Ex 12.2 #8b, #10b — Zero-Skipped-Step Thales' Parallel-Ray!)
  // ===========================================================================
  static QuadConstResult _solveLineRatioDivision({
    required int variant,
    required String labelsRaw,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
    required String p5Raw,
    required bool includePerpInRatio,
  }) {
    final bool isTriangleMode = variant == 0;
    final v = _parseLabels(labelsRaw, isTriangleMode ? ['B', 'C', 'A'] : ['A', 'B', 'C']);
    final String vL = v[0], vR = v[1], vTop = v[2];

    final double baseLen = _parsePos(p1Raw, 'Segment Length |$vL$vR|');
    final double leftSide = isTriangleMode ? _parsePos(p2Raw, 'Left Side |$vL$vTop|') : 0.0;
    final double angL = isTriangleMode ? _parsePos(p3Raw, 'Included Angle ∠$vL (°)') : 0.0;
    final int m = _parsePosInt(isTriangleMode ? p4Raw : p2Raw, 'First Ratio Part m');
    final int n = _parsePosInt(isTriangleMode ? p5Raw : p3Raw, 'Second Ratio Part n');
    if (isTriangleMode && angL >= 179) {
      throw const FormatException('Included angle must be strictly less than 180°.');
    }

    final int totalParts = m + n;
    final double seg1Len = baseLen * m / totalParts;
    final double seg2Len = baseLen * n / totalParts;

    final List<QuadGeomPoint> pts = [];
    final List<QuadGeomSegment> segs = [];
    final List<QuadGeomArc> arcs = [];
    final List<QuadGeomRightAngle> rAngles = [];
    final List<QuadGeomCompassPin> pins = [];
    final List<QuadConstStep> steps = [];
    int stepNo = 1;

    const String propTitle = "Thales' Intercept Theorem (Parallel-Ray Ratio Trick!)";
    final String propBody =
        'To divide **\$\\overline{$vL$vR}\$** in exact ratio **\$$m : $n\$** WITHOUT dividing awkward decimals on a ruler, add the parts **\$$m + $n = $totalParts\$**, step off **$totalParts equal compass arcs** along an acute ray from **\$$vL\$**, join the last mark **\$T_{$totalParts}\$** to **\$$vR\$**, and draw a **parallel line** from **\$T_$m\$**!';

    steps.add(
      QuadConstStep(
        stepNumber: stepNo++,
        toolUsed: 'Property Recall',
        title: 'Step 1: Add Ratio Parts (\$m + n = $totalParts\$) & Unlock Thales\' Parallel-Ray Trick!',
        description: '• **Why This Works:** $propBody',
        mathLinesLaTeX: [
          '\\text{Total Equal Compass Steps} = $m + $n = \\mathbf{$totalParts}',
          '|$vL D| = \\frac{$m}{$totalParts} \\times ${_fmt(baseLen)} = \\mathbf{${_fmt(seg1Len)}\\text{ cm}}, \\quad |D$vR| = \\frac{$n}{$totalParts} \\times ${_fmt(baseLen)} = \\mathbf{${_fmt(seg2Len)}\\text{ cm}}',
        ],
        isPropertyRecall: true,
      ),
    );

    // Optional Triangle SAS Base Construction (Step 2)
    double xTop = 0.0;
    double yTop = 0.0;
    if (isTriangleMode) {
      final double rad = _degToRad(angL);
      xTop = leftSide * math.cos(rad);
      yTop = leftSide * math.sin(rad);

      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: baseLen, y2: 0, stepIndex: stepNo, isFinalShapeSide: true, midLabel: '${_fmt(baseLen)} cm'));
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: xTop, y2: yTop, stepIndex: stepNo, isFinalShapeSide: true, midLabel: '${_fmt(leftSide)} cm'));
      segs.add(QuadGeomSegment(x1: baseLen, y1: 0, x2: xTop, y2: yTop, stepIndex: stepNo, isFinalShapeSide: true));
      pts.add(QuadGeomPoint(x: 0, y: 0, label: vL, stepIndex: stepNo, labelDx: -14, labelDy: 8, showTick: true));
      pts.add(QuadGeomPoint(x: baseLen, y: 0, label: vR, stepIndex: stepNo, labelDx: 14, labelDy: 8, showTick: true));
      pts.add(QuadGeomPoint(x: xTop, y: yTop, label: vTop, stepIndex: stepNo, labelDy: -16));
      _addAngleConstructionArcs(
        vx: 0,
        vy: 0,
        baseDirRad: 0,
        deg: angL,
        signDir: 1,
        arcRadius: math.min(math.min(baseLen, leftSide) * 0.3, 1.4),
        stepIndex: stepNo,
        arcs: arcs,
        pins: pins,
        vertexLabel: vL,
      );
      steps.add(
        QuadConstStep(
          stepNumber: stepNo++,
          toolUsed: 'Ruler & Compasses',
          title: 'Step 2: Construct Base Triangle \$\\triangle $vTop$vL$vR\$ (SAS: \$${_fmt(baseLen)}, ${_fmt(leftSide)}\\text{ cm}, ${_fmt(angL)}^\\circ\$)',
          description:
          '• Draw base **\$\\overline{$vL$vR} = ${_fmt(baseLen)}\\text{ cm}\$**, construct **\$\\angle $vL = ${_fmt(angL)}^\\circ\$**, cut off **\$|$vL$vTop| = ${_fmt(leftSide)}\\text{ cm}\$**, and join **\$$vTop$vR\$**.',
          mathLinesLaTeX: ['|$vL$vR|=${_fmt(baseLen)}\\text{ cm}, \\; |$vL$vTop|=${_fmt(leftSide)}\\text{ cm}, \\; \\angle $vL=${_fmt(angL)}^\\circ'],
        ),
      );
    } else {
      segs.add(QuadGeomSegment(x1: 0, y1: 0, x2: baseLen, y2: 0, stepIndex: stepNo, isFinalShapeSide: true, midLabel: '${_fmt(baseLen)} cm'));
      pts.add(QuadGeomPoint(x: 0, y: 0, label: vL, stepIndex: stepNo, labelDx: -14, labelDy: -10, showTick: true));
      pts.add(QuadGeomPoint(x: baseLen, y: 0, label: vR, stepIndex: stepNo, labelDx: 14, labelDy: -10, showTick: true));
      steps.add(
        QuadConstStep(
          stepNumber: stepNo++,
          toolUsed: 'Ruler & Pencil',
          title: 'Step 2: Draw Line Segment \$\\overline{$vL$vR} = ${_fmt(baseLen)}\\text{ cm}\$',
          description: '• Draw straight line segment **\$\\overline{$vL$vR} = ${_fmt(baseLen)}\\text{ cm}\$** cleanly.',
          mathLinesLaTeX: ['|$vL$vR| = ${_fmt(baseLen)}\\text{ cm}'],
        ),
      );
    }

    // Step: Draw auxiliary acute ray downward from vL & step off totalParts equal compass marks!
    final double rayAng = _degToRad(-34.0);
    final double stepUnit = math.max(baseLen * 0.88 / totalParts, 0.45);
    final double totalRayLen = stepUnit * totalParts + 0.7;

    segs.add(QuadGeomSegment(
      x1: 0,
      y1: 0,
      x2: totalRayLen * math.cos(rayAng),
      y2: totalRayLen * math.sin(rayAng),
      stepIndex: stepNo,
      isGuideline: true,
      arrowEnd: true,
    ));

    for (int i = 1; i <= totalParts; i++) {
      final double prevX = stepUnit * (i - 1) * math.cos(rayAng);
      final double prevY = stepUnit * (i - 1) * math.sin(rayAng);
      final double tx = stepUnit * i * math.cos(rayAng);
      final double ty = stepUnit * i * math.sin(rayAng);
      arcs.add(_arcThrough(cx: prevX, cy: prevY, tx: tx, ty: ty, stepIndex: stepNo, sweepDeg: 38));
      final bool labelIt = i == 1 || i == m || i == totalParts || totalParts <= 6;
      pts.add(QuadGeomPoint(
        x: tx,
        y: ty,
        label: labelIt ? 'T$i' : '',
        stepIndex: stepNo,
        labelDx: -12,
        labelDy: 14,
      ));
    }
    pins.add(QuadGeomCompassPin(x: 0, y: 0, pinLabel: 'Step $totalParts equal arcs along ray', stepIndex: stepNo));

    steps.add(
      QuadConstStep(
        stepNumber: stepNo++,
        toolUsed: 'Ruler & Pair of Compasses',
        title: 'Step $stepNo: Draw Acute Auxiliary Ray & Step Off $totalParts Equal Compass Arcs (\$T_1 \\dots T_{$totalParts}\$)',
        description:
        '• Draw a light acute ray downward from **\$$vL\$**.\n'
            '• Keep ONE fixed small compass opening and walk **$totalParts equal steps** along the ray: **\$T_1, T_2, \\dots, T_$m, \\dots, T_{$totalParts}\$**!',
        mathLinesLaTeX: ['|$vL T_1| = |T_1 T_2| = \\dots = |T_{${totalParts - 1}} T_{$totalParts}|'],
      ),
    );

    // Step: Join T_total to vR, then draw parallel line from T_m cutting base at D!
    final double xTN = stepUnit * totalParts * math.cos(rayAng);
    final double yTN = stepUnit * totalParts * math.sin(rayAng);
    final double xTm = stepUnit * m * math.cos(rayAng);
    final double yTm = stepUnit * m * math.sin(rayAng);
    final double xD = seg1Len;

    segs.add(QuadGeomSegment(x1: xTN, y1: yTN, x2: baseLen, y2: 0, stepIndex: stepNo, isGuideline: true, parallelChevrons: 1));
    segs.add(QuadGeomSegment(x1: xTm, y1: yTm, x2: xD, y2: 0, stepIndex: stepNo, isFollowUpResult: true, parallelChevrons: 1));

    // Show angle-copy arcs at T_N and T_m proving parallel lines!
    final double copyR = math.min(stepUnit * 0.85, 0.9);
    final double angToEnd = math.atan2(0 - yTN, baseLen - xTN);
    final double rayBack = rayAng + math.pi;
    arcs.add(QuadGeomArc(cx: xTN, cy: yTN, radius: copyR, startAngleRad: angToEnd, sweepAngleRad: rayBack - angToEnd, stepIndex: stepNo));
    arcs.add(QuadGeomArc(cx: xTm, cy: yTm, radius: copyR, startAngleRad: angToEnd, sweepAngleRad: rayBack - angToEnd, stepIndex: stepNo));
    pts.add(QuadGeomPoint(x: xD, y: 0, label: 'D', stepIndex: stepNo, labelDx: 0, labelDy: -16, isHighlightPoint: true));
    pins.add(QuadGeomCompassPin(x: xTm, y: yTm, pinLabel: 'Copy ∠ at T$m → Parallel to T$totalParts$vR', stepIndex: stepNo));

    steps.add(
      QuadConstStep(
        stepNumber: stepNo++,
        toolUsed: 'Pair of Compasses & Ruler',
        title: 'Step $stepNo: Join \$T_{$totalParts}\$ to \$$vR\$ & Draw a Parallel Line From \$T_$m\$ to Cut \$$vL$vR\$ at \$D\$!',
        description:
        '• Join the last mark **\$T_{$totalParts}\$** to endpoint **\$$vR\$**.\n'
            '• Copy the exact angle at **\$T_{$totalParts}\$** onto **\$T_$m\$** using your compasses to draw **\$\\overline{T_$m D} \\parallel \\overline{T_{$totalParts}$vR}\$**!\n'
            '• Point **\$D\$** divides **\$\\overline{$vL$vR}\$** in exact ratio **\$$m : $n\$** (**\$|$vL D| = ${_fmt(seg1Len)}\\text{ cm}\$**, **\$|D$vR| = ${_fmt(seg2Len)}\\text{ cm}\$**)!',
        mathLinesLaTeX: [
          '\\overline{T_$m D} \\parallel \\overline{T_{$totalParts}$vR} \\implies |$vL D| : |D$vR| = \\mathbf{$m : $n}',
          '|$vL D| = \\mathbf{${_fmt(seg1Len)}\\text{ cm}}, \\qquad |D$vR| = \\mathbf{${_fmt(seg2Len)}\\text{ cm}}',
        ],
      ),
    );

    // Optional Step: Erect 90° perpendicular l1 at D meeting opposite triangle side at P!
    double? dpLen;
    String hitEdgeName = '$vTop$vR';
    if (isTriangleMode && includePerpInRatio) {
      // Intersect vertical line x = xD with upper triangle sides (vL-vTop or vTop-vR)
      double yP = 0.0;
      if (xD <= xTop && xTop > 1e-6) {
        yP = yTop * (xD / xTop);
        hitEdgeName = '$vL$vTop';
      } else if ((baseLen - xTop).abs() > 1e-6) {
        yP = yTop * ((baseLen - xD) / (baseLen - xTop));
        hitEdgeName = '$vTop$vR';
      }
      if (yP > 1e-6) {
        dpLen = yP;
        _addPerpendicularAtPointArcs(
          vx: xD,
          vy: 0,
          lineDirRad: 0,
          perpDirRad: math.pi / 2,
          semiRadius: math.min(math.min(seg1Len, seg2Len) * 0.5, 1.0),
          stepIndex: stepNo,
          arcs: arcs,
          pins: pins,
          vertexLabel: 'D',
        );
        segs.add(QuadGeomSegment(
          x1: xD,
          y1: 0,
          x2: xD,
          y2: yP,
          stepIndex: stepNo,
          isFollowUpResult: true,
          midLabel: '|DP| ≈ ${_fmt(yP)} cm',
        ));
        pts.add(QuadGeomPoint(x: xD, y: yP, label: 'P', stepIndex: stepNo, labelDx: 12, labelDy: -12, isHighlightPoint: true));
        rAngles.add(QuadGeomRightAngle(vx: xD, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(0.36, yP * 0.25), stepIndex: stepNo));

        steps.add(
          QuadConstStep(
            stepNumber: stepNo++,
            toolUsed: 'Pair of Compasses & Ruler',
            title: 'Step $stepNo: Erect \$90^\\circ\$ Perpendicular \$l_1\$ at \$D\$ Meeting \$$hitEdgeName\$ at \$P\$ & Measure \$|DP|\$',
            description:
            '• Construct a **\$90^\\circ\$** perpendicular line **\$l_1\$** vertically upward from division point **\$D\$** until it meets side **\$\\overline{$hitEdgeName}\$** at **\$P\$**.\n'
                '• Measuring with your ruler gives **\$|DP| \\approx ${_fmt(yP)}\\text{ cm}\$**!',
            mathLinesLaTeX: ['\\overline{DP} \\perp \\overline{$vL$vR} \\implies \\mathbf{|DP| \\approx ${_fmt(yP)}\\text{ cm}}'],
          ),
        );
      }
    }

    // Fix step numbers cleanly (1..N)
    final List<QuadConstStep> numberedSteps = [
      for (int i = 0; i < steps.length; i++)
        QuadConstStep(
          stepNumber: i + 1,
          toolUsed: steps[i].toolUsed,
          title: steps[i].title.replaceFirst(RegExp(r'^Step\s+\d+'), 'Step ${i + 1}'),
          description: steps[i].description,
          mathLinesLaTeX: steps[i].mathLinesLaTeX,
          isPropertyRecall: steps[i].isPropertyRecall,
        ),
    ];

    final String headerTex = isTriangleMode
        ? '\\textbf{Divide } |$vL$vR|=${_fmt(baseLen)}\\text{ cm} \\text{ in Ratio } $m:$n \\text{ Inside } \\triangle $vTop$vL$vR'
        : '\\textbf{Divide Segment } |$vL$vR|=${_fmt(baseLen)}\\text{ cm} \\text{ in Ratio } $m:$n';

    final Map<String, String> answers = {
      'First Part |$vL D|': '\\mathbf{${_fmt(seg1Len)}\\text{ cm}}',
      'Second Part |D$vR|': '\\mathbf{${_fmt(seg2Len)}\\text{ cm}}',
      if (dpLen != null) 'Perpendicular |DP|': '\\mathbf{${_fmt(dpLen)}\\text{ cm}}',
      if (dpLen == null) 'Ratio Check': '${_fmt(seg1Len)} : ${_fmt(seg2Len)} = \\mathbf{$m : $n} \\; \\checkmark',
    };

    return QuadConstResult(
      quadMode: 6,
      variant: variant,
      propertyRecallTitle: propTitle,
      propertyRecallBody: propBody,
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(headerTex, numberedSteps, [
        '\\textbf{Division Lengths: } |$vL D| = ${_fmt(seg1Len)}\\text{ cm}, \\; |D$vR| = ${_fmt(seg2Len)}\\text{ cm}',
        if (dpLen != null) '\\textbf{Perpendicular Distance: } |DP| \\approx \\mathbf{${_fmt(dpLen)}\\text{ cm}}',
      ]),
      steps: numberedSteps,
      canvasData: QuadConstCanvasData(
        totalSteps: numberedSteps.length,
        points: pts,
        segments: segs,
        arcs: arcs,
        rightAngles: rAngles,
        compassPins: pins,
        headerLaTeX: headerTex,
        subHeaderLaTeX: '\\text{Thales Parallel-Ray: } $m + $n = $totalParts \\text{ equal arcs}',
        card1Title: '|$vL D| ($m parts)',
        card1LaTeX: '\\mathbf{${_fmt(seg1Len)}\\text{ cm}}',
        card2Title: '|D$vR| ($n parts)',
        card2LaTeX: '\\mathbf{${_fmt(seg2Len)}\\text{ cm}}',
        card3Title: dpLen != null ? 'Perp. |DP|' : 'Total Steps',
        card3LaTeX: dpLen != null ? '\\mathbf{${_fmt(dpLen)}\\text{ cm}}' : '$totalParts\\text{ arcs}',
        bottomSummaryLaTeX: dpLen != null
            ? '|$vL D|=${_fmt(seg1Len)}, \\; |D$vR|=${_fmt(seg2Len)}, \\; \\mathbf{|DP| \\approx ${_fmt(dpLen)}\\text{ cm}}'
            : '|$vL D| : |D$vR| = ${_fmt(seg1Len)} : ${_fmt(seg2Len)} = \\mathbf{$m : $n}',
      ),
    );
  }
}