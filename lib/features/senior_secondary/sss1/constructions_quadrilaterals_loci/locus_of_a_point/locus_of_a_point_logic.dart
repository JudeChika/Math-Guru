import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'locus_of_a_point_models.dart';

class LocusOfAPointLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC LOCUS PRESETS (5 Core Loci + Combined WAEC Workbench)
  // ===========================================================================
  static const List<LocusPreset> examPresets = [
    // --- Mode A: 5 Golden Fundamental Loci ---
    LocusPreset(
      chipLabel: "Core 1: Circle (r = 4 cm From Point O)",
      locusMode: 0,
      coreLocusType: 0,
      labels: "O",
      p1: "4",
    ),
    LocusPreset(
      chipLabel: "Core 2: Parallel Pair (2.5 cm From Line AB)",
      locusMode: 0,
      coreLocusType: 1,
      labels: "A,B",
      p1: "7",
      p2: "2.5",
    ),
    LocusPreset(
      chipLabel: "Core 3: Equidistant From A & B (Perp. Bisector)",
      locusMode: 0,
      coreLocusType: 2,
      labels: "A,B",
      p1: "6",
    ),
    LocusPreset(
      chipLabel: "Core 4: Equidistant From 2 Lines (Angle Bisector 60°)",
      locusMode: 0,
      coreLocusType: 3,
      labels: "A,B,C",
      p1: "6",
      p2: "60",
    ),
    LocusPreset(
      chipLabel: "Core 5: 90°-Subtended Circle (Thales Diameter PQ=6 cm)",
      locusMode: 0,
      coreLocusType: 4,
      labels: "P,Q",
      p1: "6",
    ),

    // --- Mode B: Combined WAEC Multi-Locus Constructions ---
    LocusPreset(
      chipLabel: "WAEC Triangle: ΔXYZ (8, 6 cm, 60°) + l₁(PB) ∩ l₂(∠Y)",
      locusMode: 1,
      baseShapeType: 0,
      baseSubType: 0,
      labels: "Y,Z,X",
      p1: "8",
      p2: "6",
      p3: "60",
      enableL1: true,
      l1SideIndex: 0,
      enableL2: true,
      l2IsPerpBisector: false,
      l2TargetIndex: 0,
      enableL3: false,
    ),
    LocusPreset(
      chipLabel: "WAEC 3-Loci + Thales 90° Circle: ΔQPR (7, 6 cm, 60°) → |XY|",
      locusMode: 1,
      baseShapeType: 0,
      baseSubType: 0,
      labels: "Q,P,R",
      p1: "7",
      p2: "6",
      p3: "60",
      enableL1: true,
      l1SideIndex: 0,
      enableL2: true,
      l2IsPerpBisector: false,
      l2TargetIndex: 0,
      enableL3: true,
      l3Type: 1, // 90°-Subtended Circle on diameter QP!
      l3TargetIndex: 0,
    ),
    LocusPreset(
      chipLabel: "WAEC Scale Towns Water Tank: 16, 14 km (60°), r=12 km From Y",
      locusMode: 1,
      baseShapeType: 0,
      baseSubType: 0,
      labels: "X,Y,Z",
      p1: "16",
      p2: "14",
      p3: "60",
      useScale: true,
      realUnit: "km",
      scaleCmPerReal: "0.5",
      enableL1: true,
      l1SideIndex: 0,
      enableL2: false,
      enableL3: true,
      l3Type: 0,
      l3TargetIndex: 1, // Circle around Town Y!
      l3Radius: "12",
    ),
    LocusPreset(
      chipLabel: "WAEC Ratio 2:3 + Circle + PB: |AB|=10.2 cm, r=4 cm → |P₁P₂|",
      locusMode: 1,
      baseShapeType: 1,
      labels: "A,B",
      p1: "10.2",
      p2: "2",
      p3: "3",
      enableL1: true,
      l1SideIndex: 1, // Perp bisector of QB!
      enableL2: false,
      enableL3: true,
      l3Type: 0,
      l3TargetIndex: 2, // Circle centred at division point Q!
      l3Radius: "4",
    ),
    LocusPreset(
      chipLabel: "WAEC Circumcircle of ΔABC (SSS: 7, 6, 5 cm) → Centre T",
      locusMode: 1,
      baseShapeType: 0,
      baseSubType: 2,
      labels: "A,B,C",
      p1: "7",
      p2: "6",
      p3: "5",
      enableL1: true,
      l1SideIndex: 0, // PB of AB
      enableL2: true,
      l2IsPerpBisector: true,
      l2TargetIndex: 1, // PB of AC
      enableL3: true,
      l3Type: 2, // Circumcircle through A, B, C!
    ),
    LocusPreset(
      chipLabel: "WAEC Parallelogram + Loci: PQRS (7, 5 cm, 120°) + l₁, l₂, l₃",
      locusMode: 1,
      baseShapeType: 2,
      baseSubType: 0,
      labels: "P,Q,R,S",
      p1: "7",
      p2: "5",
      p3: "120",
      enableL1: true,
      l1SideIndex: 0,
      enableL2: true,
      l2IsPerpBisector: false,
      l2TargetIndex: 0,
      enableL3: true,
      l3Type: 0,
      l3TargetIndex: 0,
      l3Radius: "4.5",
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

  /// Parser-safe conversion of step titles containing inline `$...$` and math symbols.
  static String _richTitleToLaTeX(String title) {
    final String cleaned = title
        .replaceFirst(RegExp(r'^Step\s+\d+\s*:\s*'), '')
        .replaceFirst(RegExp(r'^Step\s+\d+\s+'), '')
        .trim();

    final RegExp mathReg = RegExp(r'\$([^$]+)\$');
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|∩)');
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
          case '∩':
            out.write(' \\cap ');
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
    if ((v - iv).abs() > 1e-6 || iv < 1 || iv > 16) {
      throw FormatException('$name must be a whole integer between 1 and 16.');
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

  static LocusGeomArc _arcThrough({
    required double cx,
    required double cy,
    required double tx,
    required double ty,
    required int stepIndex,
    double sweepDeg = 30.0,
    LocusLayerRole role = LocusLayerRole.guideline,
  }) {
    final double r = _dist(cx, cy, tx, ty);
    final double ang = math.atan2(ty - cy, tx - cx);
    final double sw = _degToRad(sweepDeg);
    return LocusGeomArc(
      cx: cx,
      cy: cy,
      radius: r,
      startAngleRad: ang - sw / 2,
      sweepAngleRad: sw,
      stepIndex: stepIndex,
      role: role,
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

  /// Exact infinite Line 1 (p1 -> p1+d1) ∩ Line 2 (p2 -> p2+d2).
  static ({double x, double y})? _lineLineIntersect(
      double x1,
      double y1,
      double dx1,
      double dy1,
      double x2,
      double y2,
      double dx2,
      double dy2,
      ) {
    final double det = dx1 * dy2 - dy1 * dx2;
    if (det.abs() < 1e-9) return null;
    final double t = ((x2 - x1) * dy2 - (y2 - y1) * dx2) / det;
    return (x: x1 + t * dx1, y: y1 + t * dy1);
  }

  /// Exact infinite Line (px, py) + t*(dx, dy) (unit vector) ∩ Circle (cx, cy, r).
  static List<({double x, double y, double t})> _lineCircleIntersect(
      double px,
      double py,
      double ux,
      double uy,
      double cx,
      double cy,
      double r,
      ) {
    final double fx = px - cx;
    final double fy = py - cy;
    final double b = 2.0 * (fx * ux + fy * uy);
    final double c = fx * fx + fy * fy - r * r;
    final double disc = b * b - 4.0 * c;
    if (disc < -1e-7) return const [];
    if (disc.abs() <= 1e-7) {
      final double t = -b / 2.0;
      return [(x: px + t * ux, y: py + t * uy, t: t)];
    }
    final double s = math.sqrt(disc);
    final double t1 = (-b - s) / 2.0;
    final double t2 = (-b + s) / 2.0;
    return [
      (x: px + t1 * ux, y: py + t1 * uy, t: t1),
      (x: px + t2 * ux, y: py + t2 * uy, t: t2),
    ];
  }

  static void _addPerpAtPointArcs({
    required double vx,
    required double vy,
    required double lineDirRad,
    required double perpDirRad,
    required double semiRadius,
    required int stepIndex,
    required List<LocusGeomArc> arcs,
    required List<LocusGeomCompassPin> pins,
    required String label,
  }) {
    final double ux = math.cos(lineDirRad);
    final double uy = math.sin(lineDirRad);
    final double px = math.cos(perpDirRad);
    final double py = math.sin(perpDirRad);
    final double lx = vx - semiRadius * ux;
    final double ly = vy - semiRadius * uy;
    final double rx = vx + semiRadius * ux;
    final double ry = vy + semiRadius * uy;

    final double crossSign = ux * py - uy * px;
    arcs.add(LocusGeomArc(
      cx: vx,
      cy: vy,
      radius: semiRadius,
      startAngleRad: math.atan2(ry - vy, rx - vx),
      sweepAngleRad: crossSign >= 0 ? math.pi : -math.pi,
      stepIndex: stepIndex,
    ));

    final double rC = semiRadius * 1.45;
    final double hC = math.sqrt(rC * rC - semiRadius * semiRadius);
    final double cx = vx + hC * px;
    final double cy = vy + hC * py;
    arcs.add(_arcThrough(cx: lx, cy: ly, tx: cx, ty: cy, stepIndex: stepIndex, sweepDeg: 26));
    arcs.add(_arcThrough(cx: rx, cy: ry, tx: cx, ty: cy, stepIndex: stepIndex, sweepDeg: 26));
    pins.add(LocusGeomCompassPin(x: vx, y: vy, pinLabel: 'Pin at $label (90°)', stepIndex: stepIndex));
  }

  static ({double mx, double my, double ux, double uy}) _addPerpBisector({
    required double x1,
    required double y1,
    required double x2,
    required double y2,
    required int stepIndex,
    required LocusLayerRole role,
    required List<LocusGeomArc> arcs,
    required List<LocusGeomSegment> segs,
    required List<LocusGeomRightAngle> rAngles,
    required List<LocusGeomCompassPin> pins,
    required String label1,
    required String label2,
    required String locusName,
    double extendFactor = 0.95,
  }) {
    final double dx = x2 - x1;
    final double dy = y2 - y1;
    final double len = math.sqrt(dx * dx + dy * dy);
    final double mx = (x1 + x2) / 2.0;
    final double my = (y1 + y2) / 2.0;
    final double nx = -dy / len;
    final double ny = dx / len;

    final double r = len * 0.66;
    final double h = math.sqrt(r * r - (len / 2) * (len / 2));
    final double topX = mx + h * nx;
    final double topY = my + h * ny;
    final double botX = mx - h * nx;
    final double botY = my - h * ny;

    arcs.add(_arcThrough(cx: x1, cy: y1, tx: topX, ty: topY, stepIndex: stepIndex, sweepDeg: 26));
    arcs.add(_arcThrough(cx: x2, cy: y2, tx: topX, ty: topY, stepIndex: stepIndex, sweepDeg: 26));
    arcs.add(_arcThrough(cx: x1, cy: y1, tx: botX, ty: botY, stepIndex: stepIndex, sweepDeg: 26));
    arcs.add(_arcThrough(cx: x2, cy: y2, tx: botX, ty: botY, stepIndex: stepIndex, sweepDeg: 26));

    final double halfSpan = math.max(h + 1.2, len * extendFactor);
    segs.add(LocusGeomSegment(
      x1: mx - halfSpan * nx,
      y1: my - halfSpan * ny,
      x2: mx + halfSpan * nx,
      y2: my + halfSpan * ny,
      stepIndex: stepIndex,
      role: role,
      isDashed: true,
      arrowStart: true,
      arrowEnd: true,
      midLabel: locusName,
    ));
    rAngles.add(LocusGeomRightAngle(
      vx: mx,
      vy: my,
      angle1Rad: math.atan2(dy, dx),
      angle2Rad: math.atan2(ny, nx),
      sizeWorld: math.min(0.38, len * 0.08),
      stepIndex: stepIndex,
    ));
    pins.add(LocusGeomCompassPin(
      x: x1,
      y: y1,
      pinLabel: 'Pin at $label1 & $label2 (PB of $label1$label2)',
      stepIndex: stepIndex,
    ));
    return (mx: mx, my: my, ux: nx, uy: ny);
  }

  static ({double ux, double uy, double halfDeg}) _addAngleBisector({
    required double vx,
    required double vy,
    required double ax,
    required double ay,
    required double bx,
    required double by,
    required int stepIndex,
    required LocusLayerRole role,
    required List<LocusGeomArc> arcs,
    required List<LocusGeomSegment> segs,
    required List<LocusGeomCompassPin> pins,
    required String vertexLabel,
    required String locusName,
    required double rayLength,
  }) {
    final double a1 = math.atan2(ay - vy, ax - vx);
    final double a2 = math.atan2(by - vy, bx - vx);
    double diff = a2 - a1;
    while (diff <= -math.pi) diff += 2 * math.pi;
    while (diff > math.pi) diff -= 2 * math.pi;

    final double bisAng = a1 + diff / 2.0;
    final double ux = math.cos(bisAng);
    final double uy = math.sin(bisAng);

    final double armMin = math.min(_dist(vx, vy, ax, ay), _dist(vx, vy, bx, by));
    final double r = math.min(armMin * 0.36, 1.55);
    final double p1x = vx + r * math.cos(a1);
    final double p1y = vy + r * math.sin(a1);
    final double p2x = vx + r * math.cos(a2);
    final double p2y = vy + r * math.sin(a2);

    arcs.add(LocusGeomArc(
      cx: vx,
      cy: vy,
      radius: r,
      startAngleRad: a1,
      sweepAngleRad: diff,
      stepIndex: stepIndex,
    ));
    final double crossDist = r * 1.45;
    final double cx = vx + crossDist * ux;
    final double cy = vy + crossDist * uy;
    arcs.add(_arcThrough(cx: p1x, cy: p1y, tx: cx, ty: cy, stepIndex: stepIndex, sweepDeg: 28));
    arcs.add(_arcThrough(cx: p2x, cy: p2y, tx: cx, ty: cy, stepIndex: stepIndex, sweepDeg: 28));

    segs.add(LocusGeomSegment(
      x1: vx,
      y1: vy,
      x2: vx + rayLength * ux,
      y2: vy + rayLength * uy,
      stepIndex: stepIndex,
      role: role,
      isDashed: true,
      arrowEnd: true,
      midLabel: locusName,
    ));
    pins.add(LocusGeomCompassPin(
      x: vx,
      y: vy,
      pinLabel: 'Pin at $vertexLabel (bisect ∠$vertexLabel)',
      stepIndex: stepIndex,
    ));

    return (ux: ux, uy: uy, halfDeg: _radToDeg(diff.abs() / 2.0));
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<LocusConstStep> steps,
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
  static LocusResult solve({
    required int locusMode,
    int coreLocusType = 0,
    int baseShapeType = 0,
    int baseSubType = 0,
    required String labelsRaw,
    required String p1Raw,
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    bool useScale = false,
    String realUnitRaw = 'km',
    String scaleCmPerRealRaw = '1',
    bool enableL1 = true,
    int l1SideIndex = 0,
    bool enableL2 = false,
    bool l2IsPerpBisector = false,
    int l2TargetIndex = 0,
    bool enableL3 = false,
    int l3Type = 0,
    int l3TargetIndex = 0,
    String l3RadiusRaw = '',
  }) {
    try {
      if (locusMode == 0) {
        return _solveCoreLocus(
          coreLocusType: coreLocusType,
          labelsRaw: labelsRaw,
          p1Raw: p1Raw,
          p2Raw: p2Raw,
        );
      } else {
        return _solveCombinedWorkbench(
          baseShapeType: baseShapeType,
          baseSubType: baseSubType,
          labelsRaw: labelsRaw,
          p1Raw: p1Raw,
          p2Raw: p2Raw,
          p3Raw: p3Raw,
          p4Raw: p4Raw,
          useScale: useScale,
          realUnitRaw: realUnitRaw,
          scaleCmPerRealRaw: scaleCmPerRealRaw,
          enableL1: enableL1,
          l1SideIndex: l1SideIndex,
          enableL2: enableL2,
          l2IsPerpBisector: l2IsPerpBisector,
          l2TargetIndex: l2TargetIndex,
          enableL3: enableL3,
          l3Type: l3Type,
          l3TargetIndex: l3TargetIndex,
          l3RadiusRaw: l3RadiusRaw,
        );
      }
    } catch (e) {
      return LocusResult.error(
        locusMode: locusMode,
        message: e is FormatException
            ? e.message
            : 'Please check your locus measurements and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE A: INTERACTIVE 5-CORE-LOCI EXPLORER
  // ===========================================================================
  static LocusResult _solveCoreLocus({
    required int coreLocusType,
    required String labelsRaw,
    required String p1Raw,
    required String p2Raw,
  }) {
    final List<LocusGeomPoint> pts = [];
    final List<LocusGeomSegment> segs = [];
    final List<LocusGeomArc> arcs = [];
    final List<LocusGeomRightAngle> rAngles = [];
    final List<LocusGeomCompassPin> pins = [];
    final List<LocusConstStep> steps = [];

    if (coreLocusType == 0) {
      // 1. Fixed Distance r From a Fixed Point O -> Circle
      final v = _parseLabels(labelsRaw, ['O']);
      final String oLbl = v[0];
      final double r = _parsePos(p1Raw, 'Fixed Distance (Radius r)');
      final double circ = 2 * math.pi * r;

      final dict = [
        (
        clue: 'Points at a fixed distance ${_fmt(r)} cm from fixed point $oLbl',
        meaning: 'Circle with centre $oLbl and radius r = ${_fmt(r)} cm',
        ),
      ];

      steps.add(LocusConstStep(
        stepNumber: 1,
        toolUsed: 'Locus Translation Dictionary',
        title: 'Step 1: Decode the Locus Clue Into Its Exact Geometric Path!',
        description:
        '• **Real-Life Picture:** Imagine students standing **exactly \$${_fmt(r)}\\text{ m}\$** from a flagpole at **\$$oLbl\$** — together they trace a perfect **circle**!\n'
            '• **Rule:** Fixed distance **\$r\$** from ONE fixed point **\$$oLbl\$** \$\\implies\$ **Circle (centre \$$oLbl\$, radius \$r\$)**.',
        mathLinesLaTeX: ['|P$oLbl| = ${_fmt(r)}\\text{ cm} \\implies \\text{Circle (centre } $oLbl, \\; r=${_fmt(r)}\\text{ cm)}'],
        isDictionaryStep: true,
      ));

      pts.add(LocusGeomPoint(x: 0, y: 0, label: oLbl, stepIndex: 2, labelDx: -14, labelDy: 12));
      steps.add(LocusConstStep(
        stepNumber: 2,
        toolUsed: 'Pencil & Ruler',
        title: 'Step 2: Mark Fixed Centre Point \$$oLbl\$ Clearly on Your Page',
        description: '• Mark a crisp dot **\$$oLbl\$** near the middle of your paper so the full circle fits comfortably.',
        mathLinesLaTeX: ['\\text{Fixed Point } $oLbl'],
      ));

      arcs.add(LocusGeomArc(
        cx: 0,
        cy: 0,
        radius: r,
        startAngleRad: 0,
        sweepAngleRad: 2 * math.pi,
        stepIndex: 3,
        role: LocusLayerRole.locus3Orange,
        isFullCircle: true,
      ));
      final double sx = r * math.cos(_degToRad(35));
      final double sy = r * math.sin(_degToRad(35));
      segs.add(LocusGeomSegment(
        x1: 0,
        y1: 0,
        x2: sx,
        y2: sy,
        stepIndex: 3,
        role: LocusLayerRole.targetMeasurement,
        isDashed: true,
        midLabel: 'r = ${_fmt(r)} cm',
      ));
      pts.add(LocusGeomPoint(x: sx, y: sy, label: 'P', stepIndex: 3, labelDx: 12, labelDy: -10, isIntersectionPin: true));
      pins.add(LocusGeomCompassPin(x: 0, y: 0, pinLabel: 'Pin at $oLbl (open r = ${_fmt(r)} cm)', stepIndex: 3));

      steps.add(LocusConstStep(
        stepNumber: 3,
        toolUsed: 'Pair of Compasses',
        title: 'Step 3: Open Compasses to \$r = ${_fmt(r)}\\text{ cm}\$ & Sweep the Full \$360^\\circ\$ Circle!',
        description:
        '• Measure **exact radius \$r = ${_fmt(r)}\\text{ cm}\$** on your ruler, plant the metal pin firmly at **\$$oLbl\$**, and rotate one clean smooth circle.\n'
            '• Every point **\$P\$** on the orange circumference satisfies **\$|P$oLbl| = ${_fmt(r)}\\text{ cm}\$**!',
        mathLinesLaTeX: [
          '\\text{Radius } r = \\mathbf{${_fmt(r)}\\text{ cm}}, \\qquad \\text{Diameter} = ${_fmt(2 * r)}\\text{ cm}',
          '\\text{Circumference} = 2\\pi r \\approx \\mathbf{${_fmt(circ)}\\text{ cm}}',
        ],
      ));

      final String hTex = '\\textbf{Core Locus 1: } \\text{Fixed Distance } ${_fmt(r)}\\text{ cm From Point } $oLbl';
      return LocusResult(
        locusMode: 0,
        decodedDictionary: dict,
        finalAnswersLaTeX: {
          'Locus Shape': '\\mathbf{\\text{Circle (Centre } $oLbl\\text{)}}',
          'Radius & Diameter': 'r=${_fmt(r)}\\text{ cm}, \\; d=${_fmt(2 * r)}\\text{ cm}',
          'Circumference': '2\\pi r \\approx ${_fmt(circ)}\\text{ cm}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\textbf{Locus: } \\text{Circle of centre } $oLbl \\text{ and radius } ${_fmt(r)}\\text{ cm}',
        ]),
        steps: steps,
        canvasData: LocusCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Every point } P \\text{ on the circle satisfies } |P$oLbl| = ${_fmt(r)}\\text{ cm}',
          card1Title: 'Locus Result',
          card1LaTeX: '\\mathbf{\\text{Circle}}',
          card2Title: 'Radius r',
          card2LaTeX: '${_fmt(r)}\\text{ cm}',
          card3Title: 'Diameter',
          card3LaTeX: '${_fmt(2 * r)}\\text{ cm}',
          bottomSummaryLaTeX: '\\text{Locus of } P \\text{ at distance } ${_fmt(r)}\\text{ cm from } $oLbl = \\mathbf{\\text{Circle}}',
        ),
      );
    } else if (coreLocusType == 1) {
      // 2. Fixed Distance d From a Straight Line AB -> PAIR of Parallel Lines!
      final v = _parseLabels(labelsRaw, ['A', 'B']);
      final String vA = v[0], vB = v[1];
      final double len = _parsePos(p1Raw, 'Line Length |$vA$vB|');
      final double d = _parsePos(p2Raw, 'Fixed Perpendicular Distance d');

      final dict = [
        (
        clue: 'Points at a fixed distance ${_fmt(d)} cm from straight line $vA$vB',
        meaning: 'PAIR of parallel lines — one ${_fmt(d)} cm ABOVE and one ${_fmt(d)} cm BELOW $vA$vB!',
        ),
      ];

      steps.add(LocusConstStep(
        stepNumber: 1,
        toolUsed: 'Locus Translation Dictionary',
        title: 'Step 1: Decode Clue — NEVER Forget BOTH Sides of the Straight Line!',
        description:
        '• **Exam Trap Alert!** A point can be **\$${_fmt(d)}\\text{ cm}\$** **ABOVE** line **\$\\overline{$vA$vB}\$** OR **\$${_fmt(d)}\\text{ cm}\$** **BELOW** line **\$\\overline{$vA$vB}\$**!\n'
            '• Therefore the locus is a **PAIR of parallel lines**, each **\$${_fmt(d)}\\text{ cm}\$** away from **\$\\overline{$vA$vB}\$** (total separation = **\$${_fmt(2 * d)}\\text{ cm}\$**)!',
        mathLinesLaTeX: ['\\text{Locus} = \\mathbf{\\text{Pair of Parallel Lines } l_1, l_2} \\text{ at } \\pm ${_fmt(d)}\\text{ cm}'],
        isDictionaryStep: true,
      ));

      segs.add(LocusGeomSegment(
        x1: 0,
        y1: 0,
        x2: len,
        y2: 0,
        stepIndex: 2,
        role: LocusLayerRole.baseShape,
        parallelChevrons: 1,
        midLabel: 'Line $vA$vB (${_fmt(len)} cm)',
      ));
      pts.add(LocusGeomPoint(x: 0, y: 0, label: vA, stepIndex: 2, labelDx: -14, labelDy: 6, showTick: true));
      pts.add(LocusGeomPoint(x: len, y: 0, label: vB, stepIndex: 2, labelDx: 14, labelDy: 6, showTick: true));
      steps.add(LocusConstStep(
        stepNumber: 2,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 2: Draw Straight Line \$\\overline{$vA$vB} = ${_fmt(len)}\\text{ cm}\$',
        description: '• Draw straight line **\$\\overline{$vA$vB} = ${_fmt(len)}\\text{ cm}\$** across the middle of your paper.',
        mathLinesLaTeX: ['|$vA$vB| = ${_fmt(len)}\\text{ cm}'],
      ));

      // Step 3: Erect 90° perpendiculars at two spaced points C and D on AB
      final double x1 = len * 0.22;
      final double x2 = len * 0.78;
      final double semiR = math.min(len * 0.14, 0.9);
      _addPerpAtPointArcs(vx: x1, vy: 0, lineDirRad: 0, perpDirRad: math.pi / 2, semiRadius: semiR, stepIndex: 3, arcs: arcs, pins: pins, label: 'M₁');
      _addPerpAtPointArcs(vx: x2, vy: 0, lineDirRad: 0, perpDirRad: math.pi / 2, semiRadius: semiR, stepIndex: 3, arcs: arcs, pins: pins, label: 'M₂');
      segs.add(LocusGeomSegment(x1: x1, y1: -(d + 0.7), x2: x1, y2: d + 0.7, stepIndex: 3, role: LocusLayerRole.guideline, isDashed: true));
      segs.add(LocusGeomSegment(x1: x2, y1: -(d + 0.7), x2: x2, y2: d + 0.7, stepIndex: 3, role: LocusLayerRole.guideline, isDashed: true));
      rAngles.add(LocusGeomRightAngle(vx: x1, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.35, stepIndex: 3));
      rAngles.add(LocusGeomRightAngle(vx: x2, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.35, stepIndex: 3));

      // Cut off d above and below on both perpendiculars!
      arcs.add(_arcThrough(cx: x1, cy: 0, tx: x1, ty: d, stepIndex: 3, sweepDeg: 32));
      arcs.add(_arcThrough(cx: x1, cy: 0, tx: x1, ty: -d, stepIndex: 3, sweepDeg: 32));
      arcs.add(_arcThrough(cx: x2, cy: 0, tx: x2, ty: d, stepIndex: 3, sweepDeg: 32));
      arcs.add(_arcThrough(cx: x2, cy: 0, tx: x2, ty: -d, stepIndex: 3, sweepDeg: 32));
      steps.add(LocusConstStep(
        stepNumber: 3,
        toolUsed: 'Pair of Compasses & Ruler',
        title: 'Step 3: Erect Two \$90^\\circ\$ Perpendiculars & Cut \$d = ${_fmt(d)}\\text{ cm}\$ BOTH Above and Below!',
        description:
        '• Erect two \$90^\\circ\$ perpendiculars along **\$\\overline{$vA$vB}\$**.\n'
            '• Open compasses to **\$d = ${_fmt(d)}\\text{ cm}\$** and mark **\$${_fmt(d)}\\text{ cm}\$** **above** AND **below** on both perpendiculars!',
        mathLinesLaTeX: ['\\text{Perpendicular Distance} = \\mathbf{${_fmt(d)}\\text{ cm}} \\text{ on BOTH sides}'],
      ));

      // Step 4: Draw BOTH parallel locus lines
      segs.add(LocusGeomSegment(
        x1: -0.5,
        y1: d,
        x2: len + 0.5,
        y2: d,
        stepIndex: 4,
        role: LocusLayerRole.locus1Purple,
        isDashed: true,
        arrowStart: true,
        arrowEnd: true,
        parallelChevrons: 1,
        midLabel: 'Locus l₁ (+${_fmt(d)} cm)',
      ));
      segs.add(LocusGeomSegment(
        x1: -0.5,
        y1: -d,
        x2: len + 0.5,
        y2: -d,
        stepIndex: 4,
        role: LocusLayerRole.locus1Purple,
        isDashed: true,
        arrowStart: true,
        arrowEnd: true,
        parallelChevrons: 1,
        midLabel: 'Locus l₂ (−${_fmt(d)} cm)',
      ));
      steps.add(LocusConstStep(
        stepNumber: 4,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 4: Join Upper Marks (\$l_1\$) & Lower Marks (\$l_2\$) to Form Both Parallel Locus Lines!',
        description:
        '• Join the two upper marks to draw **\$l_1 \\parallel \\overline{$vA$vB}\$** and join the two lower marks to draw **\$l_2 \\parallel \\overline{$vA$vB}\$**!\n'
            '• Every point on either purple dashed line is exactly **\$${_fmt(d)}\\text{ cm}\$** from **\$\\overline{$vA$vB}\$**!',
        mathLinesLaTeX: ['l_1 \\parallel \\overline{$vA$vB} \\parallel l_2, \\qquad \\text{Gap Between } l_1 \\text{ \\& } l_2 = \\mathbf{${_fmt(2 * d)}\\text{ cm}}'],
      ));

      final String hTex = '\\textbf{Core Locus 2: } \\text{Distance } ${_fmt(d)}\\text{ cm From Straight Line } \\overline{$vA$vB}';
      return LocusResult(
        locusMode: 0,
        decodedDictionary: dict,
        finalAnswersLaTeX: {
          'Locus Shape': '\\mathbf{\\text{Pair of Parallel Lines } (l_1, l_2)}',
          'Distance Each Side': '\\mathbf{${_fmt(d)}\\text{ cm}} \\text{ above \\& below}',
          'Total Separation': '${_fmt(2 * d)}\\text{ cm}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\textbf{Locus: } \\text{Two parallel lines, each } ${_fmt(d)}\\text{ cm from } \\overline{$vA$vB}',
        ]),
        steps: steps,
        canvasData: LocusCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Always draw BOTH sides: } +${_fmt(d)}\\text{ cm above \\& } -${_fmt(d)}\\text{ cm below!}',
          card1Title: 'Locus Result',
          card1LaTeX: '\\mathbf{\\text{2 Parallel Lines}}',
          card2Title: 'Distance d',
          card2LaTeX: '${_fmt(d)}\\text{ cm}',
          card3Title: 'Separation',
          card3LaTeX: '${_fmt(2 * d)}\\text{ cm}',
          bottomSummaryLaTeX: '\\text{Locus} = \\mathbf{\\text{Pair of Parallel Lines } l_1 \\parallel \\overline{$vA$vB} \\parallel l_2}',
        ),
      );
    } else if (coreLocusType == 2) {
      // 3. Equidistant From TWO Fixed Points A and B -> Perpendicular Bisector of AB!
      final v = _parseLabels(labelsRaw, ['A', 'B']);
      final String vA = v[0], vB = v[1];
      final double len = _parsePos(p1Raw, 'Distance |$vA$vB|');
      final double half = len / 2.0;

      final dict = [
        (
        clue: 'Points equidistant from TWO fixed points $vA and $vB',
        meaning: 'Perpendicular bisector of segment $vA$vB (every point P has |P$vA| = |P$vB|)',
        ),
      ];

      steps.add(LocusConstStep(
        stepNumber: 1,
        toolUsed: 'Locus Translation Dictionary',
        title: 'Step 1: Decode "Equidistant From TWO Points" → Perpendicular Bisector!',
        description:
        '• **Golden WAEC Rule:** Whenever a question says **"equidistant from points \$$vA\$ and \$$vB\$"**, immediately construct the **perpendicular bisector** of **\$\\overline{$vA$vB}\$**!\n'
            '• Every single point **\$P\$** on this line forms an isosceles triangle with **\$|P$vA| = |P$vB|\$**!',
        mathLinesLaTeX: ['|P$vA| = |P$vB| \\iff P \\text{ lies on the } \\mathbf{\\text{Perpendicular Bisector of } \\overline{$vA$vB}}'],
        isDictionaryStep: true,
      ));

      segs.add(LocusGeomSegment(x1: 0, y1: 0, x2: len, y2: 0, stepIndex: 2, role: LocusLayerRole.baseShape, midLabel: '${_fmt(len)} cm'));
      pts.add(LocusGeomPoint(x: 0, y: 0, label: vA, stepIndex: 2, labelDx: -14, labelDy: 6, showTick: true));
      pts.add(LocusGeomPoint(x: len, y: 0, label: vB, stepIndex: 2, labelDx: 14, labelDy: 6, showTick: true));
      steps.add(LocusConstStep(
        stepNumber: 2,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 2: Draw Segment \$\\overline{$vA$vB} = ${_fmt(len)}\\text{ cm}\$',
        description: '• Join fixed points **\$$vA\$** and **\$$vB\$** with a straight segment of **\$${_fmt(len)}\\text{ cm}\$**.',
        mathLinesLaTeX: ['|$vA$vB| = ${_fmt(len)}\\text{ cm}'],
      ));

      _addPerpBisector(
        x1: 0,
        y1: 0,
        x2: len,
        y2: 0,
        stepIndex: 3,
        role: LocusLayerRole.locus1Purple,
        arcs: arcs,
        segs: segs,
        rAngles: rAngles,
        pins: pins,
        label1: vA,
        label2: vB,
        locusName: 'Locus l₁ (PB of $vA$vB)',
        extendFactor: 0.75,
      );
      pts.add(LocusGeomPoint(x: half, y: 0, label: 'M', stepIndex: 3, labelDx: 12, labelDy: 14));

      // Illustrate a sample point P on the bisector showing |PA| = |PB|
      final double py = len * 0.55;
      final double distPA = _dist(half, py, 0, 0);
      pts.add(LocusGeomPoint(x: half, y: py, label: 'P', stepIndex: 4, labelDx: 14, labelDy: -6, isIntersectionPin: true));
      segs.add(LocusGeomSegment(x1: 0, y1: 0, x2: half, y2: py, stepIndex: 4, role: LocusLayerRole.targetMeasurement, isDashed: true, midLabel: '|P$vA|=${_fmt(distPA)}'));
      segs.add(LocusGeomSegment(x1: len, y1: 0, x2: half, y2: py, stepIndex: 4, role: LocusLayerRole.targetMeasurement, isDashed: true, midLabel: '|P$vB|=${_fmt(distPA)}'));

      steps.add(LocusConstStep(
        stepNumber: 3,
        toolUsed: 'Pair of Compasses & Ruler',
        title: 'Step 3: Open Compasses > Half (\$>${_fmt(half)}\\text{ cm}\$) & Draw Matching Crossing Arcs Above & Below!',
        description:
        '• Open compasses to more than half of **\$|$vA$vB|\$** (e.g. **\$${_fmt(len * 0.66)}\\text{ cm}\$**).\n'
            '• Swing arcs above and below from **\$$vA\$** and **\$$vB\$**, then join the crossings to draw **\$l_1\$** through midpoint **\$M\$** at **\$90^\\circ\$**!',
        mathLinesLaTeX: ['|$vA M| = |M$vB| = \\mathbf{${_fmt(half)}\\text{ cm}}, \\qquad l_1 \\perp \\overline{$vA$vB}'],
      ));
      steps.add(LocusConstStep(
        stepNumber: 4,
        toolUsed: 'Equidistance Verification',
        title: 'Step 4: Pick Any Point \$P\$ on \$l_1\$ & Verify \$|P$vA| = |P$vB|\$!',
        description:
        '• Check sample point **\$P\$** on the purple dashed locus: **\$|P$vA| = |P$vB| = ${_fmt(distPA)}\\text{ cm}\$** ✓ — every point on **\$l_1\$** is truly equidistant from **\$$vA\$** and **\$$vB\$**!',
        mathLinesLaTeX: ['|P$vA| = |P$vB| = \\mathbf{${_fmt(distPA)}\\text{ cm}} \\; \\checkmark'],
      ));

      final String hTex = '\\textbf{Core Locus 3: } \\text{Equidistant From } $vA \\text{ \\& } $vB \\; (|$vA$vB|=${_fmt(len)}\\text{ cm})';
      return LocusResult(
        locusMode: 0,
        decodedDictionary: dict,
        finalAnswersLaTeX: {
          'Locus Shape': '\\mathbf{\\text{Perpendicular Bisector of } \\overline{$vA$vB}}',
          'Midpoint Split': '|$vA M| = |M$vB| = ${_fmt(half)}\\text{ cm}',
          'Sample Check': '|P$vA| = |P$vB| = ${_fmt(distPA)}\\text{ cm} \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\textbf{Locus: } \\text{Perpendicular bisector of } \\overline{$vA$vB} \\text{ at midpoint } M (${_fmt(half)}\\text{ cm})',
        ]),
        steps: steps,
        canvasData: LocusCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Every point } P \\text{ on } l_1 \\text{ satisfies } |P$vA| = |P$vB|',
          card1Title: 'Locus Result',
          card1LaTeX: '\\mathbf{\\text{Perp. Bisector}}',
          card2Title: 'Midpoint M',
          card2LaTeX: '${_fmt(half)}\\text{ cm}',
          card3Title: 'Angle at M',
          card3LaTeX: '\\mathbf{90^\\circ}',
          bottomSummaryLaTeX: '\\text{Equidistant from } $vA \\text{ \\& } $vB \\implies \\mathbf{\\text{Perpendicular Bisector}}',
        ),
      );
    } else if (coreLocusType == 3) {
      // 4. Equidistant From TWO Intersecting Lines AB and AC -> Angle Bisector of ∠BAC!
      final v = _parseLabels(labelsRaw, ['A', 'B', 'C']);
      final String vA = v[0], vB = v[1], vC = v[2];
      final double arm = _parsePos(p1Raw, 'Arm Length');
      final double deg = _parsePos(p2Raw, 'Angle ∠$vB$vA$vC (°)');
      if (deg >= 179) {
        throw const FormatException('Angle between the two intersecting lines must be strictly less than 180°.');
      }
      final double rad = _degToRad(deg);
      final double cx = arm * math.cos(rad);
      final double cy = arm * math.sin(rad);
      final double halfDeg = deg / 2.0;

      final dict = [
        (
        clue: 'Points equidistant from TWO intersecting lines $vA$vB and $vA$vC',
        meaning: 'Angle bisector of ∠$vB$vA$vC (splits ${_fmt(deg)}° into ${_fmt(halfDeg)}° + ${_fmt(halfDeg)}°)',
        ),
      ];

      steps.add(LocusConstStep(
        stepNumber: 1,
        toolUsed: 'Locus Translation Dictionary',
        title: 'Step 1: Decode "Equidistant From TWO Lines" → Angle Bisector!',
        description:
        '• **Golden WAEC Rule:** Whenever a question says **"equidistant from lines \$$vA$vB\$ and \$$vA$vC\$"**, immediately construct the **angle bisector** of **\$\\angle $vB$vA$vC\$**!\n'
            '• Every point **\$P\$** on the angle bisector has **equal perpendicular distances** to both arms!',
        mathLinesLaTeX: ['\\text{Locus} = \\mathbf{\\text{Angle Bisector of } \\angle $vB$vA$vC} \\; (\\frac{${_fmt(deg)}^\\circ}{2} = \\mathbf{${_fmt(halfDeg)}^\\circ})'],
        isDictionaryStep: true,
      ));

      segs.add(LocusGeomSegment(x1: 0, y1: 0, x2: arm, y2: 0, stepIndex: 2, role: LocusLayerRole.baseShape, arrowEnd: true, midLabel: 'Arm $vA$vB'));
      segs.add(LocusGeomSegment(x1: 0, y1: 0, x2: cx, y2: cy, stepIndex: 2, role: LocusLayerRole.baseShape, arrowEnd: true, midLabel: 'Arm $vA$vC'));
      pts.add(LocusGeomPoint(x: 0, y: 0, label: vA, stepIndex: 2, labelDx: -14, labelDy: 10));
      pts.add(LocusGeomPoint(x: arm, y: 0, label: vB, stepIndex: 2, labelDx: 12, labelDy: 12));
      pts.add(LocusGeomPoint(x: cx, y: cy, label: vC, stepIndex: 2, labelDx: 10, labelDy: -12));
      steps.add(LocusConstStep(
        stepNumber: 2,
        toolUsed: 'Ruler & Compasses / Protractor',
        title: 'Step 2: Draw the Two Intersecting Lines \$\\overline{$vA$vB}\$ and \$\\overline{$vA$vC}\$ Forming \$\\angle $vA = ${_fmt(deg)}^\\circ\$',
        description: '• Draw arm **\$$vA$vB\$** and arm **\$$vA$vC\$** meeting at vertex **\$$vA\$** with **\$\\angle $vB$vA$vC = ${_fmt(deg)}^\\circ\$**.',
        mathLinesLaTeX: ['\\angle $vB$vA$vC = ${_fmt(deg)}^\\circ'],
      ));

      final bis = _addAngleBisector(
        vx: 0,
        vy: 0,
        ax: arm,
        ay: 0,
        bx: cx,
        by: cy,
        stepIndex: 3,
        role: LocusLayerRole.locus2Teal,
        arcs: arcs,
        segs: segs,
        pins: pins,
        vertexLabel: vA,
        locusName: 'Locus l₂ (Bisector)',
        rayLength: arm * 1.05,
      );

      // Show equal perpendicular feet from sample point P on bisector to both arms!
      final double pDist = arm * 0.68;
      final double px = pDist * bis.ux;
      final double py = pDist * bis.uy;
      final double perpDist = pDist * math.sin(_degToRad(halfDeg));
      final double f1x = px;
      final double f1y = 0.0;
      final double proj = px * math.cos(rad) + py * math.sin(rad);
      final double f2x = proj * math.cos(rad);
      final double f2y = proj * math.sin(rad);

      pts.add(LocusGeomPoint(x: px, y: py, label: 'P', stepIndex: 4, labelDx: 12, labelDy: -8, isIntersectionPin: true));
      segs.add(LocusGeomSegment(x1: px, y1: py, x2: f1x, y2: f1y, stepIndex: 4, role: LocusLayerRole.targetMeasurement, isDashed: true, midLabel: 'd=${_fmt(perpDist)}'));
      segs.add(LocusGeomSegment(x1: px, y1: py, x2: f2x, y2: f2y, stepIndex: 4, role: LocusLayerRole.targetMeasurement, isDashed: true, midLabel: 'd=${_fmt(perpDist)}'));
      rAngles.add(LocusGeomRightAngle(vx: f1x, vy: f1y, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.30, stepIndex: 4));

      steps.add(LocusConstStep(
        stepNumber: 3,
        toolUsed: 'Pair of Compasses & Ruler',
        title: 'Step 3: Construct the Angle Bisector of \$\\angle $vB$vA$vC\$ (\$${_fmt(halfDeg)}^\\circ\$ Each Side!)',
        description:
        '• Plant pin at **\$$vA\$** and swing an arc cutting both arms **\$$vA$vB\$** and **\$$vA$vC\$**.\n'
            '• From those two cuts, swing two equal intersecting arcs inside the angle and join **\$$vA\$** straight through the crossing!',
        mathLinesLaTeX: ['\\text{Each Half-Angle} = \\frac{${_fmt(deg)}^\\circ}{2} = \\mathbf{${_fmt(halfDeg)}^\\circ}'],
      ));
      steps.add(LocusConstStep(
        stepNumber: 4,
        toolUsed: 'Perpendicular-Distance Check',
        title: 'Step 4: Verify Equal Perpendicular Distances From \$P\$ to Both Arms!',
        description:
        '• Dropping perpendiculars from sample point **\$P\$** to both arms gives **exact equal distance \$d = ${_fmt(perpDist)}\\text{ cm}\$** to **\$$vA$vB\$** and **\$$vA$vC\$** ✓!',
        mathLinesLaTeX: ['d(P, \\overline{$vA$vB}) = d(P, \\overline{$vA$vC}) = \\mathbf{${_fmt(perpDist)}\\text{ cm}} \\; \\checkmark'],
      ));

      final String hTex = '\\textbf{Core Locus 4: } \\text{Equidistant From Lines } \\overline{$vA$vB} \\text{ \\& } \\overline{$vA$vC}';
      return LocusResult(
        locusMode: 0,
        decodedDictionary: dict,
        finalAnswersLaTeX: {
          'Locus Shape': '\\mathbf{\\text{Angle Bisector of } \\angle $vB$vA$vC}',
          'Each Half-Angle': '\\mathbf{${_fmt(halfDeg)}^\\circ}',
          'Equal Perp. Check': 'd_1 = d_2 = ${_fmt(perpDist)}\\text{ cm} \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\textbf{Locus: } \\text{Angle bisector of } \\angle $vB$vA$vC \\text{ (}${_fmt(halfDeg)}^\\circ \\text{ each)}',
        ]),
        steps: steps,
        canvasData: LocusCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Splits } ${_fmt(deg)}^\\circ \\text{ into two equal } ${_fmt(halfDeg)}^\\circ \\text{ angles}',
          card1Title: 'Locus Result',
          card1LaTeX: '\\mathbf{\\text{Angle Bisector}}',
          card2Title: 'Half-Angle',
          card2LaTeX: '${_fmt(halfDeg)}^\\circ',
          card3Title: 'Perp. Dist',
          card3LaTeX: '${_fmt(perpDist)}\\text{ cm}',
          bottomSummaryLaTeX: '\\text{Equidistant from 2 lines} \\implies \\mathbf{\\text{Angle Bisector}}',
        ),
      );
    } else {
      // 5. Segment PQ Subtends 90° at X -> Circle With Diameter PQ (Thales' Theorem!)
      final v = _parseLabels(labelsRaw, ['P', 'Q']);
      final String vP = v[0], vQ = v[1];
      final double diam = _parsePos(p1Raw, 'Diameter Segment |$vP$vQ|');
      final double r = diam / 2.0;

      final dict = [
        (
        clue: 'Points X where segment $vP$vQ subtends 90° (∠${vP}X$vQ = 90°)',
        meaning: "Circle with $vP$vQ as DIAMETER (Thales' Theorem: centre = midpoint O, radius = ${_fmt(r)} cm!)",
        ),
      ];

      steps.add(LocusConstStep(
        stepNumber: 1,
        toolUsed: 'Locus Translation Dictionary',
        title: "Step 1: Decode 'Subtends \$90^\\circ\$' Using Thales' Angle-in-a-Semicircle Theorem!",
        description:
        '• **Why a Circle?** By **Thales\' Theorem**, the angle in a semicircle is **ALWAYS exact \$90^\\circ\$**!\n'
            '• Therefore, every point **\$X\$** where **\$\\angle ${vP}X$vQ = 90^\\circ\$** lies on the **circle with \$\\overline{$vP$vQ}\$ as its exact DIAMETER** (centre = midpoint **\$O\$**, radius **\$r = \\frac{${_fmt(diam)}}{2} = ${_fmt(r)}\\text{ cm}\$**)!',
        mathLinesLaTeX: ['\\angle ${vP}X$vQ = 90^\\circ \\iff X \\text{ lies on Circle (Diameter } \\overline{$vP$vQ}, \\; r = \\mathbf{${_fmt(r)}\\text{ cm}})'],
        isDictionaryStep: true,
      ));

      segs.add(LocusGeomSegment(x1: 0, y1: 0, x2: diam, y2: 0, stepIndex: 2, role: LocusLayerRole.baseShape, midLabel: 'Diameter ${_fmt(diam)} cm'));
      pts.add(LocusGeomPoint(x: 0, y: 0, label: vP, stepIndex: 2, labelDx: -14, labelDy: 6, showTick: true));
      pts.add(LocusGeomPoint(x: diam, y: 0, label: vQ, stepIndex: 2, labelDx: 14, labelDy: 6, showTick: true));
      steps.add(LocusConstStep(
        stepNumber: 2,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 2: Draw Diameter Segment \$\\overline{$vP$vQ} = ${_fmt(diam)}\\text{ cm}\$',
        description: '• Draw segment **\$\\overline{$vP$vQ} = ${_fmt(diam)}\\text{ cm}\$** cleanly with a ruler.',
        mathLinesLaTeX: ['|$vP$vQ| = ${_fmt(diam)}\\text{ cm}'],
      ));

      _addPerpBisector(
        x1: 0,
        y1: 0,
        x2: diam,
        y2: 0,
        stepIndex: 3,
        role: LocusLayerRole.guideline,
        arcs: arcs,
        segs: segs,
        rAngles: rAngles,
        pins: pins,
        label1: vP,
        label2: vQ,
        locusName: '',
        extendFactor: 0.65,
      );
      pts.add(LocusGeomPoint(x: r, y: 0, label: 'O', stepIndex: 3, labelDx: 12, labelDy: 14));
      steps.add(LocusConstStep(
        stepNumber: 3,
        toolUsed: 'Pair of Compasses & Ruler',
        title: 'Step 3: Bisect \$\\overline{$vP$vQ}\$ to Pinpoint Exact Circle Centre \$O\$!',
        description: '• Construct the perpendicular bisector of **\$\\overline{$vP$vQ}\$** to locate its exact midpoint **\$O\$** so **\$|O$vP| = |O$vQ| = ${_fmt(r)}\\text{ cm}\$**.',
        mathLinesLaTeX: ['|O$vP| = |O$vQ| = \\frac{${_fmt(diam)}}{2} = \\mathbf{${_fmt(r)}\\text{ cm}}'],
      ));

      // Step 4: Draw Circle with centre O, radius r + verify 90° corner at X!
      arcs.add(LocusGeomArc(
        cx: r,
        cy: 0,
        radius: r,
        startAngleRad: 0,
        sweepAngleRad: 2 * math.pi,
        stepIndex: 4,
        role: LocusLayerRole.locus3Orange,
        isFullCircle: true,
      ));
      final double xAng = _degToRad(58);
      final double xx = r + r * math.cos(xAng);
      final double xy = r * math.sin(xAng);
      pts.add(LocusGeomPoint(x: xx, y: xy, label: 'X', stepIndex: 4, labelDx: 10, labelDy: -14, isIntersectionPin: true));
      segs.add(LocusGeomSegment(x1: 0, y1: 0, x2: xx, y2: xy, stepIndex: 4, role: LocusLayerRole.targetMeasurement, isDashed: true));
      segs.add(LocusGeomSegment(x1: diam, y1: 0, x2: xx, y2: xy, stepIndex: 4, role: LocusLayerRole.targetMeasurement, isDashed: true));
      rAngles.add(LocusGeomRightAngle(
        vx: xx,
        vy: xy,
        angle1Rad: math.atan2(-xy, -xx),
        angle2Rad: math.atan2(-xy, diam - xx),
        sizeWorld: math.min(0.42, r * 0.16),
        stepIndex: 4,
      ));
      pins.add(LocusGeomCompassPin(x: r, y: 0, pinLabel: 'Pin at O (radius |O$vP| = ${_fmt(r)} cm)', stepIndex: 4));

      steps.add(LocusConstStep(
        stepNumber: 4,
        toolUsed: 'Pair of Compasses',
        title: 'Step 4: Draw Circle (Centre \$O\$, Radius \$|O$vP| = ${_fmt(r)}\\text{ cm}\$) & Confirm \$\\angle ${vP}X$vQ = 90^\\circ\$!',
        description:
        '• Plant metal pin at **\$O\$**, open pencil to **\$$vP\$** (radius **\$${_fmt(r)}\\text{ cm}\$**), and draw the full circle passing cleanly through both **\$$vP\$** and **\$$vQ\$**.\n'
            '• Notice at ANY point **\$X\$** on the orange circle, **\$\\angle ${vP}X$vQ = \\mathbf{90^\\circ}\$** ✓!',
        mathLinesLaTeX: ['\\angle ${vP}X$vQ = \\mathbf{90^\\circ} \\text{ for EVERY point } X \\text{ on the circle } (X \\neq $vP, $vQ)'],
      ));

      final String hTex = '\\textbf{Core Locus 5 (Thales): } \\overline{$vP$vQ} \\text{ Subtends } 90^\\circ \\text{ at } X';
      return LocusResult(
        locusMode: 0,
        decodedDictionary: dict,
        finalAnswersLaTeX: {
          'Locus Shape': '\\mathbf{\\text{Circle (Diameter } \\overline{$vP$vQ}\\text{)}}',
          'Circle Radius': 'r = \\mathbf{${_fmt(r)}\\text{ cm}}',
          'Angle at X': '\\angle ${vP}X$vQ = \\mathbf{90^\\circ} \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\textbf{Thales Locus: } \\text{Circle with centre } O \\text{ (midpoint of } $vP$vQ\\text{) and radius } ${_fmt(r)}\\text{ cm}',
        ]),
        steps: steps,
        canvasData: LocusCanvasData(
          totalSteps: steps.length,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Thales Theorem: Angle in a semicircle is ALWAYS } 90^\\circ!',
          card1Title: 'Locus Result',
          card1LaTeX: '\\mathbf{\\text{Thales Circle}}',
          card2Title: 'Diameter',
          card2LaTeX: '${_fmt(diam)}\\text{ cm}',
          card3Title: 'Radius r',
          card3LaTeX: '\\mathbf{${_fmt(r)}\\text{ cm}}',
          bottomSummaryLaTeX: '\\angle ${vP}X$vQ = 90^\\circ \\implies \\mathbf{\\text{Circle With Diameter } \\overline{$vP$vQ}}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE B: WAEC COMBINED LOCI WORKBENCH (Base Shape + 1 to 3 Intersecting Loci!)
  // ===========================================================================
  static LocusResult _solveCombinedWorkbench({
    required int baseShapeType,
    required int baseSubType,
    required String labelsRaw,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
    required bool useScale,
    required String realUnitRaw,
    required String scaleCmPerRealRaw,
    required bool enableL1,
    required int l1SideIndex,
    required bool enableL2,
    required bool l2IsPerpBisector,
    required int l2TargetIndex,
    required bool enableL3,
    required int l3Type,
    required int l3TargetIndex,
    required String l3RadiusRaw,
  }) {
    if (!enableL1 && !enableL2 && !enableL3) {
      throw const FormatException('Please switch ON at least one locus layer (l₁, l₂, or l₃) to construct!');
    }

    final bool scaled = useScale && scaleCmPerRealRaw.trim().isNotEmpty;
    final double scaleFactor = scaled ? _parsePos(scaleCmPerRealRaw, 'Scale Factor (cm per real unit)') : 1.0;
    final String realUnit = realUnitRaw.trim().isEmpty ? 'km' : realUnitRaw.trim();
    double toPaper(double v) => v * scaleFactor;
    double toReal(double v) => v / scaleFactor;

    final List<LocusGeomPoint> pts = [];
    final List<LocusGeomSegment> segs = [];
    final List<LocusGeomArc> arcs = [];
    final List<LocusGeomRightAngle> rAngles = [];
    final List<LocusGeomCompassPin> pins = [];
    final List<LocusConstStep> steps = [];
    final List<({String clue, String meaning})> dict = [];

    // Canonical base vertices stored as list of (x, y, label)
    final List<({double x, double y, String label})> baseVerts = [];
    // Named candidate segments for perpendicular bisectors or 90°-diameters: (idxA, idxB, name)
    final List<({int a, int b, String name})> candidateSides = [];

    String baseTitleTex = '';
    String baseStepTitle = '';
    String baseStepDesc = '';
    List<String> baseStepMath = [];

    // -------------------------------------------------------------------------
    // BUILD BASE FIGURE GEOMETRY (Base Shape constructed at Step 2)
    // -------------------------------------------------------------------------
    const int baseStepIdx = 2;

    if (baseShapeType == 0) {
      // TRIANGLE (0: SAS, 1: ASA, 2: SSS)
      final v = _parseLabels(labelsRaw, ['A', 'B', 'C']);
      final String v0 = v[0], v1 = v[1], v2 = v[2];
      final double p1Real = _parsePos(p1Raw, 'Base Side |$v0$v1|');
      final double baseP = toPaper(p1Real);
      late double x2, y2;

      if (baseSubType == 0) {
        // SAS: Base, Left side, Included angle at v0
        final double sLeftReal = _parsePos(p2Raw, 'Left Side |$v0$v2|');
        final double ang0 = _parsePos(p3Raw, 'Included Angle ∠$v0 (°)');
        if (ang0 >= 179) throw const FormatException('Included angle must be strictly less than 180°.');
        final double leftP = toPaper(sLeftReal);
        x2 = leftP * math.cos(_degToRad(ang0));
        y2 = leftP * math.sin(_degToRad(ang0));
        baseTitleTex = '\\triangle $v0$v1$v2 \\; (\\text{SAS})';
        baseStepTitle = 'Step 2: Construct Base Triangle \$\\triangle $v0$v1$v2\$ (SAS${scaled ? ' at Scale 1 $realUnit = ${_fmt(scaleFactor)} cm' : ''})';
        baseStepDesc =
        '• Draw base **\$\\overline{$v0$v1} = ${_fmt(baseP)}\\text{ cm}\$**, construct **\$\\angle $v0 = ${_fmt(ang0)}^\\circ\$** (${_isSpecialAngle(ang0) ? 'with ruler & compasses' : 'with protractor'}), cut off **\$|$v0$v2| = ${_fmt(leftP)}\\text{ cm}\$**, and join **\$$v1$v2\$**!';
        baseStepMath = [
          '|$v0$v1| = ${_fmt(baseP)}\\text{ cm}, \\quad |$v0$v2| = ${_fmt(leftP)}\\text{ cm}, \\quad \\angle $v0 = ${_fmt(ang0)}^\\circ',
          if (scaled) '\\text{Scale: } 1\\text{ $realUnit} = ${_fmt(scaleFactor)}\\text{ cm} \\implies \\text{Real } |$v0$v1|=${_fmt(p1Real)}, \\; |$v0$v2|=${_fmt(sLeftReal)}\\text{ $realUnit}',
        ];
        arcs.add(LocusGeomArc(
          cx: 0,
          cy: 0,
          radius: math.min(math.min(baseP, leftP) * 0.28, 1.3),
          startAngleRad: 0,
          sweepAngleRad: _degToRad(ang0),
          stepIndex: baseStepIdx,
          isAngleMarker: true,
          label: '${_fmt(ang0)}°',
        ));
      } else if (baseSubType == 1) {
        // ASA: Base, Left angle, Right angle
        final double a0 = _parsePos(p2Raw, 'Left Angle ∠$v0 (°)');
        final double a1 = _parsePos(p3Raw, 'Right Angle ∠$v1 (°)');
        if (a0 + a1 >= 179.5) throw const FormatException('Base angles must sum to strictly less than 180°.');
        final double a2 = 180.0 - a0 - a1;
        final double leftP = baseP * math.sin(_degToRad(a1)) / math.sin(_degToRad(a2));
        x2 = leftP * math.cos(_degToRad(a0));
        y2 = leftP * math.sin(_degToRad(a0));
        baseTitleTex = '\\triangle $v0$v1$v2 \\; (\\text{ASA})';
        baseStepTitle = 'Step 2: Construct Base Triangle \$\\triangle $v0$v1$v2\$ (ASA)';
        baseStepDesc = '• Draw base **\$\\overline{$v0$v1} = ${_fmt(baseP)}\\text{ cm}\$**, construct **\$\\angle $v0 = ${_fmt(a0)}^\\circ\$** and **\$\\angle $v1 = ${_fmt(a1)}^\\circ\$** so the two rays meet at **\$$v2\$**!';
        baseStepMath = ['|$v0$v1|=${_fmt(baseP)}\\text{ cm}, \\; \\angle $v0=${_fmt(a0)}^\\circ, \\; \\angle $v1=${_fmt(a1)}^\\circ'];
      } else {
        // SSS: Base, Left side, Right side
        final double sLeftReal = _parsePos(p2Raw, 'Left Side |$v0$v2|');
        final double sRightReal = _parsePos(p3Raw, 'Right Side |$v1$v2|');
        final double leftP = toPaper(sLeftReal);
        final double rightP = toPaper(sRightReal);
        if (leftP + rightP <= baseP + 1e-6 || leftP + baseP <= rightP + 1e-6 || rightP + baseP <= leftP + 1e-6) {
          throw const FormatException('Impossible Triangle! Those three sides violate the Triangle Inequality.');
        }
        final apex = _circleCircleIntersect(0, 0, leftP, baseP, 0, rightP, pickUpper: true);
        x2 = apex.x;
        y2 = apex.y;
        arcs.add(_arcThrough(cx: 0, cy: 0, tx: x2, ty: y2, stepIndex: baseStepIdx, sweepDeg: 32));
        arcs.add(_arcThrough(cx: baseP, cy: 0, tx: x2, ty: y2, stepIndex: baseStepIdx, sweepDeg: 32));
        baseTitleTex = '\\triangle $v0$v1$v2 \\; (\\text{SSS})';
        baseStepTitle = 'Step 2: Construct Base Triangle \$\\triangle $v0$v1$v2\$ (SSS)';
        baseStepDesc = '• Draw base **\$\\overline{$v0$v1} = ${_fmt(baseP)}\\text{ cm}\$**, then swing compass arcs **\$r_1 = ${_fmt(leftP)}\\text{ cm}\$** from **\$$v0\$** and **\$r_2 = ${_fmt(rightP)}\\text{ cm}\$** from **\$$v1\$** to cross at **\$$v2\$**!';
        baseStepMath = ['|$v0$v1|=${_fmt(baseP)}, \\; |$v0$v2|=${_fmt(leftP)}, \\; |$v1$v2|=${_fmt(rightP)}\\text{ cm}'];
      }

      baseVerts.addAll([
        (x: 0.0, y: 0.0, label: v0),
        (x: baseP, y: 0.0, label: v1),
        (x: x2, y: y2, label: v2),
      ]);
      candidateSides.addAll([
        (a: 0, b: 1, name: '$v0$v1'),
        (a: 0, b: 2, name: '$v0$v2'),
        (a: 1, b: 2, name: '$v1$v2'),
      ]);

      segs.add(LocusGeomSegment(x1: 0, y1: 0, x2: baseP, y2: 0, stepIndex: baseStepIdx, role: LocusLayerRole.baseShape, midLabel: '${_fmt(baseP)} cm'));
      segs.add(LocusGeomSegment(x1: 0, y1: 0, x2: x2, y2: y2, stepIndex: baseStepIdx, role: LocusLayerRole.baseShape, midLabel: '${_fmt(_dist(0, 0, x2, y2))} cm'));
      segs.add(LocusGeomSegment(x1: baseP, y1: 0, x2: x2, y2: y2, stepIndex: baseStepIdx, role: LocusLayerRole.baseShape));
      pts.add(LocusGeomPoint(x: 0, y: 0, label: v0, stepIndex: baseStepIdx, labelDx: -14, labelDy: 14, showTick: true));
      pts.add(LocusGeomPoint(x: baseP, y: 0, label: v1, stepIndex: baseStepIdx, labelDx: 14, labelDy: 14, showTick: true));
      pts.add(LocusGeomPoint(x: x2, y: y2, label: v2, stepIndex: baseStepIdx, labelDy: -16));
    } else if (baseShapeType == 1) {
      // LINE SEGMENT WITH RATIO DIVISION m : n (Ex. 12.2 #8!)
      final v = _parseLabels(labelsRaw, ['A', 'B']);
      final String vA = v[0], vB = v[1];
      final double lenReal = _parsePos(p1Raw, 'Segment Length |$vA$vB|');
      final int m = _parsePosInt(p2Raw, 'Ratio Part m');
      final int n = _parsePosInt(p3Raw, 'Ratio Part n');
      final double lenP = toPaper(lenReal);
      final int tot = m + n;
      final double xQ = lenP * m / tot;

      baseVerts.addAll([
        (x: 0.0, y: 0.0, label: vA),
        (x: lenP, y: 0.0, label: vB),
        (x: xQ, y: 0.0, label: 'Q'),
      ]);
      candidateSides.addAll([
        (a: 0, b: 1, name: '$vA$vB'),
        (a: 2, b: 1, name: 'Q$vB'),
        (a: 0, b: 2, name: '${vA}Q'),
      ]);

      // Draw base segment + Thales ratio ray downward so student sees exact division at Q!
      segs.add(LocusGeomSegment(x1: 0, y1: 0, x2: lenP, y2: 0, stepIndex: baseStepIdx, role: LocusLayerRole.baseShape, midLabel: '|${vA}Q|=${_fmt(xQ)}, |Q$vB|=${_fmt(lenP - xQ)}'));
      final double rayAng = _degToRad(-32.0);
      final double stepU = math.max(lenP * 0.72 / tot, 0.55);
      segs.add(LocusGeomSegment(x1: 0, y1: 0, x2: (stepU * tot + 0.5) * math.cos(rayAng), y2: (stepU * tot + 0.5) * math.sin(rayAng), stepIndex: baseStepIdx, role: LocusLayerRole.guideline, arrowEnd: true));
      for (int i = 1; i <= tot; i++) {
        final double tx = stepU * i * math.cos(rayAng);
        final double ty = stepU * i * math.sin(rayAng);
        arcs.add(_arcThrough(cx: stepU * (i - 1) * math.cos(rayAng), cy: stepU * (i - 1) * math.sin(rayAng), tx: tx, ty: ty, stepIndex: baseStepIdx, sweepDeg: 34));
      }
      segs.add(LocusGeomSegment(x1: stepU * tot * math.cos(rayAng), y1: stepU * tot * math.sin(rayAng), x2: lenP, y2: 0, stepIndex: baseStepIdx, role: LocusLayerRole.guideline, isDashed: true, parallelChevrons: 1));
      segs.add(LocusGeomSegment(x1: stepU * m * math.cos(rayAng), y1: stepU * m * math.sin(rayAng), x2: xQ, y2: 0, stepIndex: baseStepIdx, role: LocusLayerRole.guideline, isDashed: true, parallelChevrons: 1));

      pts.add(LocusGeomPoint(x: 0, y: 0, label: vA, stepIndex: baseStepIdx, labelDx: -14, labelDy: -12, showTick: true));
      pts.add(LocusGeomPoint(x: lenP, y: 0, label: vB, stepIndex: baseStepIdx, labelDx: 14, labelDy: -12, showTick: true));
      pts.add(LocusGeomPoint(x: xQ, y: 0, label: 'Q', stepIndex: baseStepIdx, labelDx: -10, labelDy: -14, showTick: true));

      baseTitleTex = '\\overline{$vA$vB}=${_fmt(lenP)}\\text{ cm} \\text{ Divided } $m:$n \\text{ at } Q';
      baseStepTitle = 'Step 2: Draw \$\\overline{$vA$vB} = ${_fmt(lenP)}\\text{ cm}\$ & Divide in Ratio \$$m:$n\$ at \$Q\$ (Thales Parallel Ray)';
      baseStepDesc =
      '• Draw **\$\\overline{$vA$vB} = ${_fmt(lenP)}\\text{ cm}\$**, step off **\$$m + $n = $tot\$ equal arcs** along an acute ray from **\$$vA\$**, join **\$T_$tot\$** to **\$$vB\$**, and draw a parallel line from **\$T_$m\$** to locate **\$Q\$** (**\$|${vA}Q| = ${_fmt(xQ)}\\text{ cm}\$**, **\$|Q$vB| = ${_fmt(lenP - xQ)}\\text{ cm}\$**)!';
      baseStepMath = ['|${vA}Q| = ${_fmt(xQ)}\\text{ cm}, \\qquad |Q$vB| = ${_fmt(lenP - xQ)}\\text{ cm}'];
    } else {
      // PARALLELOGRAM (0) OR TRAPEZIUM (1) (Ex. 12.2 #3, #5, #9, #10)
      final v = _parseLabels(labelsRaw, ['P', 'Q', 'R', 'S']);
      final String v0 = v[0], v1 = v[1], v2 = v[2], v3 = v[3];
      final double aP = toPaper(_parsePos(p1Raw, 'Base Side |$v0$v1|'));
      final double bP = toPaper(_parsePos(p2Raw, baseSubType == 0 ? 'Slant Side |$v0$v3|' : 'Slant Side |$v0$v3|'));
      final double ang = _parsePos(p3Raw, 'Base Angle ∠$v0 (°)');
      if (ang >= 179) throw const FormatException('Base angle must be strictly less than 180°.');
      final double rad = _degToRad(ang);
      final double x3 = bP * math.cos(rad);
      final double y3 = bP * math.sin(rad);
      final double topLen = baseSubType == 0 ? aP : toPaper(_parsePos(p4Raw.isEmpty ? p2Raw : p4Raw, 'Top Parallel Side |$v3$v2|'));
      final double x2 = x3 + topLen;
      final double y2 = y3;

      baseVerts.addAll([
        (x: 0.0, y: 0.0, label: v0),
        (x: aP, y: 0.0, label: v1),
        (x: x3, y: y3, label: v3),
        (x: x2, y: y2, label: v2),
      ]);
      candidateSides.addAll([
        (a: 0, b: 1, name: '$v0$v1'),
        (a: 0, b: 2, name: '$v0$v3'),
        (a: 1, b: 3, name: '$v1$v2'),
      ]);

      segs.add(LocusGeomSegment(x1: 0, y1: 0, x2: aP, y2: 0, stepIndex: baseStepIdx, role: LocusLayerRole.baseShape, parallelChevrons: 1, midLabel: '${_fmt(aP)} cm'));
      segs.add(LocusGeomSegment(x1: 0, y1: 0, x2: x3, y2: y3, stepIndex: baseStepIdx, role: LocusLayerRole.baseShape, parallelChevrons: baseSubType == 0 ? 2 : 0, midLabel: '${_fmt(bP)} cm'));
      segs.add(LocusGeomSegment(x1: x3, y1: y3, x2: x2, y2: y2, stepIndex: baseStepIdx, role: LocusLayerRole.baseShape, parallelChevrons: 1));
      segs.add(LocusGeomSegment(x1: aP, y1: 0, x2: x2, y2: y2, stepIndex: baseStepIdx, role: LocusLayerRole.baseShape, parallelChevrons: baseSubType == 0 ? 2 : 0));

      pts.add(LocusGeomPoint(x: 0, y: 0, label: v0, stepIndex: baseStepIdx, labelDx: -14, labelDy: 14, showTick: true));
      pts.add(LocusGeomPoint(x: aP, y: 0, label: v1, stepIndex: baseStepIdx, labelDx: 14, labelDy: 14, showTick: true));
      pts.add(LocusGeomPoint(x: x3, y: y3, label: v3, stepIndex: baseStepIdx, labelDx: -12, labelDy: -14));
      pts.add(LocusGeomPoint(x: x2, y: y2, label: v2, stepIndex: baseStepIdx, labelDx: 12, labelDy: -14));

      final String qName = baseSubType == 0 ? 'Parallelogram' : 'Trapezium';
      baseTitleTex = '\\text{$qName } $v0$v1$v2$v3';
      baseStepTitle = 'Step 2: Construct Base $qName \$$v0$v1$v2$v3\$ (${_fmt(aP)}, ${_fmt(bP)} cm, ${_fmt(ang)}°)';
      baseStepDesc = '• Construct **$qName \$$v0$v1$v2$v3\$** with base **\$${_fmt(aP)}\\text{ cm}\$**, slant side **\$${_fmt(bP)}\\text{ cm}\$**, base angle **\$${_fmt(ang)}^\\circ\$**, and parallel top side **\$${_fmt(topLen)}\\text{ cm}\$**.';
      baseStepMath = ['|$v0$v1|=${_fmt(aP)}\\text{ cm}, \\quad |$v0$v3|=${_fmt(bP)}\\text{ cm}, \\quad \\angle $v0=${_fmt(ang)}^\\circ'];
    }

    // -------------------------------------------------------------------------
    // DECODE ALL ENABLED LOCUS CLUES (STEP 1 — LOCUS TRANSLATION DICTIONARY!)
    // -------------------------------------------------------------------------
    final int s1Idx = l1SideIndex.clamp(0, candidateSides.length - 1);
    final side1 = candidateSides[s1Idx];
    final p1A = baseVerts[side1.a];
    final p1B = baseVerts[side1.b];

    if (enableL1) {
      dict.add((
      clue: 'l₁: Equidistant from points ${p1A.label} and ${p1B.label}',
      meaning: 'Perpendicular bisector of ${p1A.label}${p1B.label} (Purple Dashed)',
      ));
    }

    // Locus l2 configuration
    final int l2Idx = l2TargetIndex.clamp(0, (l2IsPerpBisector ? candidateSides.length : math.min(baseVerts.length, 3)) - 1);
    if (enableL2) {
      if (l2IsPerpBisector || baseShapeType == 1) {
        final s2 = candidateSides[l2Idx.clamp(0, candidateSides.length - 1)];
        dict.add((
        clue: 'l₂: Equidistant from points ${baseVerts[s2.a].label} and ${baseVerts[s2.b].label}',
        meaning: 'Perpendicular bisector of ${baseVerts[s2.a].label}${baseVerts[s2.b].label} (Teal Dashed)',
        ));
      } else {
        final vCenter = baseVerts[l2Idx];
        final other1 = baseVerts[(l2Idx + 1) % 3];
        final other2 = baseVerts[(l2Idx + 2) % 3];
        dict.add((
        clue: 'l₂: Equidistant from lines ${vCenter.label}${other1.label} and ${vCenter.label}${other2.label}',
        meaning: 'Angle bisector of ∠${other1.label}${vCenter.label}${other2.label} (Teal Dashed)',
        ));
      }
    }

    // Locus l3 configuration
    double? l3RadiusPaper;
    double? l3RadiusReal;
    if (enableL3) {
      if (l3Type == 0) {
        final int cIdx = l3TargetIndex.clamp(0, baseVerts.length - 1);
        l3RadiusReal = _parsePos(l3RadiusRaw, 'Locus l₃ Circle Radius');
        l3RadiusPaper = toPaper(l3RadiusReal);
        dict.add((
        clue: 'l₃: At a constant distance ${_fmt(l3RadiusReal)} ${scaled ? realUnit : "cm"} from point ${baseVerts[cIdx].label}',
        meaning: 'Circle with centre ${baseVerts[cIdx].label} and radius ${_fmt(l3RadiusPaper)} cm (Orange)',
        ));
      } else if (l3Type == 1) {
        final int dIdx = l3TargetIndex.clamp(0, candidateSides.length - 1);
        final dSide = candidateSides[dIdx];
        dict.add((
        clue: 'l₃: Points where ${dSide.name} subtends 90°',
        meaning: "Circle with ${dSide.name} as DIAMETER — Thales' Theorem (Orange)",
        ));
      } else {
        dict.add((
        clue: 'l₃: Circle passing through all 3 vertices (Circumcircle)',
        meaning: 'Circle centred at T = l₁ ∩ l₂ passing through ${baseVerts[0].label}, ${baseVerts[1].label}, ${baseVerts[2].label} (Orange)',
        ));
      }
    }

    // Add Step 1 (Dictionary) & Step 2 (Base Shape)
    steps.add(LocusConstStep(
      stepNumber: 1,
      toolUsed: 'Locus Translation Dictionary',
      title: 'Step 1: Decode Every English Locus Clue Into Exact Geometric Shapes First!',
      description: dict.map((d) => '• **"${d.clue}"** \$\\longrightarrow\$ **${d.meaning}**').join('\n'),
      mathLinesLaTeX: [
        for (final d in dict) '\\text{${_escTexText(d.meaning)}}',
      ],
      isDictionaryStep: true,
    ));

    steps.add(LocusConstStep(
      stepNumber: 2,
      toolUsed: 'Ruler & Compasses',
      title: baseStepTitle,
      description: baseStepDesc,
      mathLinesLaTeX: baseStepMath,
    ));

    int nextStep = 3;

    // -------------------------------------------------------------------------
    // STEP 3+: CONSTRUCT LOCUS l1 (PURPLE DASHED), l2 (TEAL DASHED), l3 (ORANGE)
    // -------------------------------------------------------------------------
    ({double px, double py, double ux, double uy, String name})? line1;
    ({double px, double py, double ux, double uy, String name})? line2;
    ({double cx, double cy, double r, String name, bool isThales, bool isCircum})? circle3;

    if (enableL1) {
      final pb1 = _addPerpBisector(
        x1: p1A.x,
        y1: p1A.y,
        x2: p1B.x,
        y2: p1B.y,
        stepIndex: nextStep,
        role: LocusLayerRole.locus1Purple,
        arcs: arcs,
        segs: segs,
        rAngles: rAngles,
        pins: pins,
        label1: p1A.label,
        label2: p1B.label,
        locusName: 'l₁ (PB ${p1A.label}${p1B.label})',
        extendFactor: 0.95,
      );
      line1 = (px: pb1.mx, py: pb1.my, ux: pb1.ux, uy: pb1.uy, name: 'l₁');
      steps.add(LocusConstStep(
        stepNumber: nextStep,
        toolUsed: 'Pair of Compasses & Ruler',
        title: 'Step $nextStep: Construct Locus \$l_1\$ — Perpendicular Bisector of \$\\overline{${p1A.label}${p1B.label}}\$ (Purple Dashed)',
        description:
        '• Plant compass pin at **\$${p1A.label}\$** and **\$${p1B.label}\$** with radius greater than half of **\$|${p1A.label}${p1B.label}|\$** (**\$>${_fmt(_dist(p1A.x, p1A.y, p1B.x, p1B.y) / 2)}\\text{ cm}\$**).\n'
            '• Swing matching crossing arcs on both sides and draw purple dashed line **\$l_1\$**!',
        mathLinesLaTeX: ['l_1 \\perp \\overline{${p1A.label}${p1B.label}} \\text{ at exact midpoint}'],
      ));
      nextStep++;
    }

    if (enableL2) {
      if (l2IsPerpBisector || baseShapeType == 1) {
        final s2 = candidateSides[l2Idx.clamp(0, candidateSides.length - 1)];
        final qA = baseVerts[s2.a];
        final qB = baseVerts[s2.b];
        final pb2 = _addPerpBisector(
          x1: qA.x,
          y1: qA.y,
          x2: qB.x,
          y2: qB.y,
          stepIndex: nextStep,
          role: LocusLayerRole.locus2Teal,
          arcs: arcs,
          segs: segs,
          rAngles: rAngles,
          pins: pins,
          label1: qA.label,
          label2: qB.label,
          locusName: 'l₂ (PB ${qA.label}${qB.label})',
          extendFactor: 0.95,
        );
        line2 = (px: pb2.mx, py: pb2.my, ux: pb2.ux, uy: pb2.uy, name: 'l₂');
        steps.add(LocusConstStep(
          stepNumber: nextStep,
          toolUsed: 'Pair of Compasses & Ruler',
          title: 'Step $nextStep: Construct Locus \$l_2\$ — Perpendicular Bisector of \$\\overline{${qA.label}${qB.label}}\$ (Teal Dashed)',
          description: '• Construct the perpendicular bisector of **\$\\overline{${qA.label}${qB.label}}\$** with matching crossing arcs on both sides and draw teal dashed line **\$l_2\$**.',
          mathLinesLaTeX: ['l_2 \\perp \\overline{${qA.label}${qB.label}}'],
        ));
        nextStep++;
      } else {
        final vC = baseVerts[l2Idx];
        final v1 = baseVerts[(l2Idx + 1) % 3];
        final v2 = baseVerts[(l2Idx + 2) % 3];
        final double maxSpan = math.max(_dist(vC.x, vC.y, v1.x, v1.y), _dist(vC.x, vC.y, v2.x, v2.y)) * 1.35;
        final bis = _addAngleBisector(
          vx: vC.x,
          vy: vC.y,
          ax: v1.x,
          ay: v1.y,
          bx: v2.x,
          by: v2.y,
          stepIndex: nextStep,
          role: LocusLayerRole.locus2Teal,
          arcs: arcs,
          segs: segs,
          pins: pins,
          vertexLabel: vC.label,
          locusName: 'l₂ (∠${vC.label} Bisector)',
          rayLength: maxSpan,
        );
        line2 = (px: vC.x, py: vC.y, ux: bis.ux, uy: bis.uy, name: 'l₂');
        steps.add(LocusConstStep(
          stepNumber: nextStep,
          toolUsed: 'Pair of Compasses & Ruler',
          title: 'Step $nextStep: Construct Locus \$l_2\$ — Angle Bisector of \$\\angle ${vC.label}\$ (Teal Dashed)',
          description:
          '• Plant pin at **\$${vC.label}\$**, swing an arc cutting both adjacent sides, then cross two equal arcs inside **\$\\angle ${vC.label}\$** and draw teal dashed ray **\$l_2\$** (each half = **\$${_fmt(bis.halfDeg, maxDec: 1)}^\\circ\$**)!',
          mathLinesLaTeX: ['l_2 \\text{ bisects } \\angle ${vC.label} \\text{ into } \\mathbf{${_fmt(bis.halfDeg, maxDec: 1)}^\\circ} \\text{ each}'],
        ));
        nextStep++;
      }
    }

    if (enableL3) {
      if (l3Type == 0) {
        // Fixed-radius circle around chosen vertex / division point
        final cVert = baseVerts[l3TargetIndex.clamp(0, baseVerts.length - 1)];
        final double radP = l3RadiusPaper!;
        arcs.add(LocusGeomArc(
          cx: cVert.x,
          cy: cVert.y,
          radius: radP,
          startAngleRad: 0,
          sweepAngleRad: 2 * math.pi,
          stepIndex: nextStep,
          role: LocusLayerRole.locus3Orange,
          isFullCircle: true,
        ));
        pins.add(LocusGeomCompassPin(
          x: cVert.x,
          y: cVert.y,
          pinLabel: 'Pin at ${cVert.label} (circle r = ${_fmt(radP)} cm)',
          stepIndex: nextStep,
        ));
        circle3 = (cx: cVert.x, cy: cVert.y, r: radP, name: 'l₃', isThales: false, isCircum: false);
        steps.add(LocusConstStep(
          stepNumber: nextStep,
          toolUsed: 'Pair of Compasses',
          title: 'Step $nextStep: Construct Locus \$l_3\$ — Circle Centre \$${cVert.label}\$, Radius \$${_fmt(radP)}\\text{ cm}\$ (Orange)',
          description:
          '• Open compasses to **\$r = ${_fmt(radP)}\\text{ cm}\$**${scaled ? ' (representing **\$${_fmt(l3RadiusReal!)}\\text{ $realUnit}\$**)' : ''}, plant the pin at **\$${cVert.label}\$**, and sweep the full orange circle **\$l_3\$**!',
          mathLinesLaTeX: ['l_3: \\; \\text{Centre } ${cVert.label}, \\; r = \\mathbf{${_fmt(radP)}\\text{ cm}}'],
        ));
        nextStep++;
      } else if (l3Type == 1) {
        // 90°-Subtended Circle on chosen side as diameter (Thales' Theorem!)
        final dSide = candidateSides[l3TargetIndex.clamp(0, candidateSides.length - 1)];
        final dA = baseVerts[dSide.a];
        final dB = baseVerts[dSide.b];
        final double mx = (dA.x + dB.x) / 2.0;
        final double my = (dA.y + dB.y) / 2.0;
        final double r = _dist(dA.x, dA.y, dB.x, dB.y) / 2.0;
        arcs.add(LocusGeomArc(
          cx: mx,
          cy: my,
          radius: r,
          startAngleRad: 0,
          sweepAngleRad: 2 * math.pi,
          stepIndex: nextStep,
          role: LocusLayerRole.locus3Orange,
          isFullCircle: true,
        ));
        pts.add(LocusGeomPoint(x: mx, y: my, label: 'M', stepIndex: nextStep, labelDx: 10, labelDy: 14));
        pins.add(LocusGeomCompassPin(
          x: mx,
          y: my,
          pinLabel: 'Pin at midpoint M (Thales r = ${_fmt(r)} cm)',
          stepIndex: nextStep,
        ));
        circle3 = (cx: mx, cy: my, r: r, name: 'l₃', isThales: true, isCircum: false);
        steps.add(LocusConstStep(
          stepNumber: nextStep,
          toolUsed: 'Pair of Compasses',
          title: 'Step $nextStep: Construct Locus \$l_3\$ — Thales \$90^\\circ\$ Circle With Diameter \$\\overline{${dSide.name}}\$ (Orange)',
          description:
          '• Plant metal pin at midpoint **\$M\$** of **\$\\overline{${dSide.name}}\$**, open pencil to **\$${dA.label}\$** (radius **\$r = ${_fmt(r)}\\text{ cm}\$**), and draw the orange circle passing through both **\$${dA.label}\$** and **\$${dB.label}\$**!',
          mathLinesLaTeX: ['\\text{Thales Circle: Centre } M, \\; r = \\frac{|${dSide.name}|}{2} = \\mathbf{${_fmt(r)}\\text{ cm}}'],
        ));
        nextStep++;
      } else {
        // Circumcircle centred at intersection T of two perpendicular bisectors!
        ({double x, double y})? centerT;
        if (line1 != null && line2 != null) {
          centerT = _lineLineIntersect(line1.px, line1.py, line1.ux, line1.uy, line2.px, line2.py, line2.ux, line2.uy);
        }
        // Fallback: compute exact circumcentre of first 3 vertices directly
        if (centerT == null && baseVerts.length >= 3) {
          final ax = baseVerts[0].x, ay = baseVerts[0].y;
          final bx = baseVerts[1].x, by = baseVerts[1].y;
          final cx = baseVerts[2].x, cy = baseVerts[2].y;
          final d = 2 * (ax * (by - cy) + bx * (cy - ay) + cx * (ay - by));
          if (d.abs() > 1e-9) {
            final ux = ((ax * ax + ay * ay) * (by - cy) + (bx * bx + by * by) * (cy - ay) + (cx * cx + cy * cy) * (ay - by)) / d;
            final uy = ((ax * ax + ay * ay) * (cx - bx) + (bx * bx + by * by) * (ax - cx) + (cx * cx + cy * cy) * (bx - ax)) / d;
            centerT = (x: ux, y: uy);
          }
        }
        if (centerT == null) {
          throw const FormatException('Could not locate circumcentre T — ensure the 3 vertices are not collinear.');
        }
        final double rCirc = _dist(centerT.x, centerT.y, baseVerts[0].x, baseVerts[0].y);
        arcs.add(LocusGeomArc(
          cx: centerT.x,
          cy: centerT.y,
          radius: rCirc,
          startAngleRad: 0,
          sweepAngleRad: 2 * math.pi,
          stepIndex: nextStep,
          role: LocusLayerRole.locus3Orange,
          isFullCircle: true,
        ));
        pts.add(LocusGeomPoint(x: centerT.x, y: centerT.y, label: 'T', stepIndex: nextStep, labelDx: 12, labelDy: -10, isIntersectionPin: true));
        pins.add(LocusGeomCompassPin(
          x: centerT.x,
          y: centerT.y,
          pinLabel: 'Pin at Circumcentre T (R = ${_fmt(rCirc)} cm)',
          stepIndex: nextStep,
        ));
        circle3 = (cx: centerT.x, cy: centerT.y, r: rCirc, name: 'l₃', isThales: false, isCircum: true);
        steps.add(LocusConstStep(
          stepNumber: nextStep,
          toolUsed: 'Pair of Compasses',
          title: 'Step $nextStep: Draw Circumcircle \$l_3\$ Centred at \$T = l_1 \\cap l_2\$ Passing Through All Vertices!',
          description:
          '• Plant metal pin at **\$T = l_1 \\cap l_2\$**, open compasses to vertex **\$${baseVerts[0].label}\$** (circumradius **\$R = ${_fmt(rCirc)}\\text{ cm}\$**), and draw the orange circumcircle passing cleanly through **\$${baseVerts[0].label}, ${baseVerts[1].label}, ${baseVerts[2].label}\$**!',
          mathLinesLaTeX: ['\\text{Circumradius } R = |T${baseVerts[0].label}| = \\mathbf{${_fmt(rCirc)}\\text{ cm}}'],
        ));
        nextStep++;
      }
    }

    // -------------------------------------------------------------------------
    // FINAL STEP: AUTOMATIC EUCLIDEAN INTERSECTION & EXAM DISTANCE SOLVER!
    // -------------------------------------------------------------------------
    final Map<String, String> answers = {};
    final List<String> interBullets = [];
    final List<String> interMath = [];
    String card1Title = 'Base Figure';
    String card1Tex = baseTitleTex;
    String card2Title = 'Intersections';
    String card2Tex = '\\text{Located}';
    String card3Title = 'Exam Measure';
    String card3Tex = '\\checkmark';
    String bottomSummary = '\\text{All Loci \\& Intersections Verified } \\checkmark';

    // Case 1: Circumcircle mode
    if (circle3 != null && circle3.isCircum) {
      final double rP = circle3.r;
      final double rReal = toReal(rP);
      segs.add(LocusGeomSegment(
        x1: circle3.cx,
        y1: circle3.cy,
        x2: baseVerts[0].x,
        y2: baseVerts[0].y,
        stepIndex: nextStep,
        role: LocusLayerRole.targetMeasurement,
        isDashed: true,
        midLabel: 'R = ${_fmt(rP)} cm',
      ));
      answers['Circumradius R'] = scaled
          ? '\\mathbf{${_fmt(rReal)}\\text{ ${_escTexText(realUnit)}}} \\; (${_fmt(rP)}\\text{ cm})'
          : '\\mathbf{${_fmt(rP)}\\text{ cm}}';
      answers['Circumdiameter 2R'] = '\\mathbf{${_fmt(2 * rP)}\\text{ cm}}';
      interBullets.add('• Circumcentre **\$T = l_1 \\cap l_2\$** is equidistant from all 3 vertices with exact circumradius **\$R = ${_fmt(rP)}\\text{ cm}\$**!');
      interMath.add('|T${baseVerts[0].label}| = |T${baseVerts[1].label}| = |T${baseVerts[2].label}| = \\mathbf{${_fmt(rP)}\\text{ cm}}');
      card2Title = 'Circumcentre';
      card2Tex = 'T = l_1 \\cap l_2';
      card3Title = 'Radius R';
      card3Tex = '\\mathbf{${_fmt(rP)}\\text{ cm}}';
      bottomSummary = '\\text{Circumradius } R = \\mathbf{${_fmt(rP)}\\text{ cm}}, \\; \\text{Diameter} = ${_fmt(2 * rP)}\\text{ cm}';
    } else {
      // Compute Line 1 ∩ Line 2 (e.g. X or Q)
      ({double x, double y})? p12;
      if (line1 != null && line2 != null) {
        p12 = _lineLineIntersect(line1.px, line1.py, line1.ux, line1.uy, line2.px, line2.py, line2.ux, line2.uy);
        if (p12 != null) {
          final String lbl = circle3 != null ? 'X' : 'Q';
          pts.add(LocusGeomPoint(x: p12.x, y: p12.y, label: lbl, stepIndex: nextStep, labelDx: -14, labelDy: -12, isIntersectionPin: true));
          final double dToV0 = _dist(p12.x, p12.y, baseVerts[0].x, baseVerts[0].y);
          interBullets.add('• Intersection **\$$lbl = l_1 \\cap l_2\$** marked with a glowing green pin (**\$|$lbl${baseVerts[0].label}| \\approx ${_fmt(dToV0)}\\text{ cm}\$**${scaled ? ' = **\$${_fmt(toReal(dToV0))}\\text{ $realUnit}\$**' : ''})!');
          interMath.add('$lbl = l_1 \\cap l_2 \\implies |$lbl${baseVerts[0].label}| \\approx \\mathbf{${_fmt(dToV0)}\\text{ cm}}');
          answers['Intersection $lbl (l₁∩l₂)'] = '|$lbl${baseVerts[0].label}| \\approx \\mathbf{${_fmt(dToV0)}\\text{ cm}}';
          card2Title = 'Point $lbl';
          card2Tex = '$lbl = l_1 \\cap l_2';
          card3Title = '|$lbl${baseVerts[0].label}|';
          card3Tex = '\\mathbf{${_fmt(dToV0)}\\text{ cm}}';
          bottomSummary = '$lbl = l_1 \\cap l_2: \\; |$lbl${baseVerts[0].label}| \\approx \\mathbf{${_fmt(dToV0)}\\text{ cm}}';
        }
      }

      // Compute Line 2 ∩ Circle 3 (Example 9: Y = l2 ∩ l3 -> measure |XY|!)
      if (circle3 != null && line2 != null) {
        final hits = _lineCircleIntersect(line2.px, line2.py, line2.ux, line2.uy, circle3.cx, circle3.cy, circle3.r);
        // Filter out the origin vertex itself (t ≈ 0) for ray l2
        final validHits = hits.where((h) => h.t > 1e-4).toList();
        if (validHits.isNotEmpty) {
          final yPt = validHits.last;
          pts.add(LocusGeomPoint(x: yPt.x, y: yPt.y, label: 'Y', stepIndex: nextStep, labelDx: 14, labelDy: -12, isIntersectionPin: true));
          if (p12 != null) {
            final double xyP = _dist(p12.x, p12.y, yPt.x, yPt.y);
            segs.add(LocusGeomSegment(
              x1: p12.x,
              y1: p12.y,
              x2: yPt.x,
              y2: yPt.y,
              stepIndex: nextStep,
              role: LocusLayerRole.targetMeasurement,
              midLabel: '|XY| ≈ ${_fmt(xyP)} cm',
            ));
            interBullets.add('• Intersection **\$Y = l_2 \\cap l_3\$** marked! Measuring between **\$X\$** and **\$Y\$** gives **\$|XY| \\approx ${_fmt(xyP)}\\text{ cm}\$**${scaled ? ' (**\$${_fmt(toReal(xyP))}\\text{ $realUnit}\$**)' : ''}!');
            interMath.add('Y = l_2 \\cap l_3 \\implies \\mathbf{|XY| \\approx ${_fmt(xyP)}\\text{ cm}}');
            answers['Measured |XY|'] = scaled
                ? '\\mathbf{${_fmt(toReal(xyP))}\\text{ ${_escTexText(realUnit)}}} \\; (${_fmt(xyP)}\\text{ cm})'
                : '\\mathbf{${_fmt(xyP)}\\text{ cm}}';
            card3Title = 'Distance |XY|';
            card3Tex = '\\mathbf{${_fmt(xyP)}\\text{ cm}}';
            bottomSummary = '\\therefore \\; \\mathbf{|XY| \\approx ${_fmt(xyP)}\\text{ cm}}';
          }
        }
      }

      // Compute Line 1 ∩ Circle 3 (Ex. 12.2 #7 Water Tank T1, T2 AND Ex. 12.2 #8 P1, P2!)
      if (circle3 != null && line1 != null && line2 == null) {
        final hits = _lineCircleIntersect(line1.px, line1.py, line1.ux, line1.uy, circle3.cx, circle3.cy, circle3.r);
        if (hits.length == 2) {
          final h1 = hits[0];
          final h2 = hits[1];
          final bool isWaterTankScale = scaled && baseShapeType == 0;
          final String n1 = isWaterTankScale ? 'T₁' : 'P₁';
          final String n2 = isWaterTankScale ? 'T₂' : 'P₂';

          pts.add(LocusGeomPoint(x: h1.x, y: h1.y, label: n1, stepIndex: nextStep, labelDx: 14, labelDy: 10, isIntersectionPin: true));
          pts.add(LocusGeomPoint(x: h2.x, y: h2.y, label: n2, stepIndex: nextStep, labelDx: 14, labelDy: -12, isIntersectionPin: true));

          final double chordP = _dist(h1.x, h1.y, h2.x, h2.y);
          segs.add(LocusGeomSegment(
            x1: h1.x,
            y1: h1.y,
            x2: h2.x,
            y2: h2.y,
            stepIndex: nextStep,
            role: LocusLayerRole.targetMeasurement,
            midLabel: '|$n1$n2| ≈ ${_fmt(chordP)} cm',
          ));

          if (isWaterTankScale && baseVerts.length >= 3) {
            final townZ = baseVerts[2];
            final double d1P = _dist(h1.x, h1.y, townZ.x, townZ.y);
            final double d2P = _dist(h2.x, h2.y, townZ.x, townZ.y);
            final double d1R = toReal(d1P);
            final double d2R = toReal(d2P);
            segs.add(LocusGeomSegment(x1: h2.x, y1: h2.y, x2: townZ.x, y2: townZ.y, stepIndex: nextStep, role: LocusLayerRole.targetMeasurement, isDashed: true, midLabel: '${_fmt(d2R)} $realUnit'));

            interBullets.add('• **TWO possible locations** found where **\$l_1 \\cap l_3\$**: **\$T_1\$** and **\$T_2\$**!');
            interBullets.add('• Distance to **\$${townZ.label}\$**: **\$|T_1${townZ.label}| \\approx ${_fmt(d1P)}\\text{ cm} = \\mathbf{${_fmt(d1R)}\\text{ $realUnit}}\$** and **\$|T_2${townZ.label}| \\approx ${_fmt(d2P)}\\text{ cm} = \\mathbf{${_fmt(d2R)}\\text{ $realUnit}}\$**!');
            interMath.add('|T_1${townZ.label}| = ${_fmt(d1P)}\\text{ cm} \\implies \\mathbf{${_fmt(d1R)}\\text{ ${_escTexText(realUnit)}}}');
            interMath.add('|T_2${townZ.label}| = ${_fmt(d2P)}\\text{ cm} \\implies \\mathbf{${_fmt(d2R)}\\text{ ${_escTexText(realUnit)}}}');

            answers['Position T₁ to ${townZ.label}'] = '\\mathbf{${_fmt(d1R)}\\text{ ${_escTexText(realUnit)}}} \\; (${_fmt(d1P)}\\text{ cm})';
            answers['Position T₂ to ${townZ.label}'] = '\\mathbf{${_fmt(d2R)}\\text{ ${_escTexText(realUnit)}}} \\; (${_fmt(d2P)}\\text{ cm})';
            answers['Separation |T₁T₂|'] = '${_fmt(toReal(chordP))}\\text{ ${_escTexText(realUnit)}}';
            card2Title = '2 Solutions';
            card2Tex = 'T_1, \\; T_2';
            card3Title = 'To ${townZ.label}';
            card3Tex = '\\mathbf{${_fmt(d2R)}, \\; ${_fmt(d1R)}\\text{ ${_escTexText(realUnit)}}}';
            bottomSummary = '\\text{2 Tank Positions: } ${_fmt(d2R)}\\text{ ${_escTexText(realUnit)}} \\text{ or } ${_fmt(d1R)}\\text{ ${_escTexText(realUnit)}} \\text{ from } ${townZ.label}';
          } else {
            interBullets.add('• **\$l_1\$** cuts circle **\$l_3\$** cleanly at **TWO points**: **\$$n1\$** and **\$$n2\$**!');
            interBullets.add('• Laying your ruler between **\$$n1\$** and **\$$n2\$** gives exact chord length **\$|$n1$n2| \\approx ${_fmt(chordP)}\\text{ cm}\$**!');
            interMath.add('|$n1$n2| \\approx \\mathbf{${_fmt(chordP)}\\text{ cm}}');
            answers['Measured |$n1$n2|'] = '\\mathbf{${_fmt(chordP)}\\text{ cm}}';
            card2Title = 'Intersections';
            card2Tex = '$n1, \\; $n2';
            card3Title = 'Length |$n1$n2|';
            card3Tex = '\\mathbf{${_fmt(chordP)}\\text{ cm}}';
            bottomSummary = '\\therefore \\; \\mathbf{|$n1$n2| \\approx ${_fmt(chordP)}\\text{ cm}}';
          }
        } else if (hits.isEmpty) {
          interBullets.add('• Notice **\$l_1\$** and circle **\$l_3\$** do **NOT intersect** for this radius (**\$r\$** is too small to reach **\$l_1\$**). Try increasing the radius!');
          interMath.add('l_1 \\cap l_3 = \\varnothing \\; (\\text{radius too small to reach } l_1)');
          answers['Intersection'] = '\\text{None (Increase circle radius)}';
        }
      }

      // Single-locus fallback summary
      if (answers.isEmpty) {
        answers['Loci Drawn'] = '\\text{All requested loci constructed cleanly } \\checkmark';
        interBullets.add('• Your selected locus is cleanly constructed and labelled on the board above!');
        interMath.add('\\text{Construction Complete } \\checkmark');
      }
    }

    steps.add(LocusConstStep(
      stepNumber: nextStep,
      toolUsed: 'Ruler Measurement & Verification',
      title: 'Step $nextStep: Locate Glowing Green Intersection Pins & Measure Required Exam Distances!',
      description: interBullets.join('\n'),
      mathLinesLaTeX: interMath,
    ));

    final String headerTex = '\\textbf{WAEC Combined Loci on } $baseTitleTex';
    return LocusResult(
      locusMode: 1,
      decodedDictionary: dict,
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(headerTex, steps, interMath),
      steps: steps,
      canvasData: LocusCanvasData(
        totalSteps: steps.length,
        points: pts,
        segments: segs,
        arcs: arcs,
        rightAngles: rAngles,
        compassPins: pins,
        headerLaTeX: headerTex,
        subHeaderLaTeX: '\\text{Purple: } l_1 \\quad | \\quad \\text{Teal: } l_2 \\quad | \\quad \\text{Orange: } l_3 \\quad | \\quad \\text{Green: Intersections}',
        card1Title: card1Title,
        card1LaTeX: card1Tex,
        card2Title: card2Title,
        card2LaTeX: card2Tex,
        card3Title: card3Title,
        card3LaTeX: card3Tex,
        bottomSummaryLaTeX: bottomSummary,
      ),
    );
  }
}