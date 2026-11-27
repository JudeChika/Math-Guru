import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'triangle_constructions_models.dart';

class TriangleConstructionsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC TRIANGLE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<TriConstPreset> examPresets = [
    // Mode 0: SSS
    TriConstPreset(
      chipLabel: "SSS: ΔPQR (|QR|=4.4, |PQ|=3.3, |PR|=3.2 cm)",
      triMode: 0,
      labels: "Q,R,P",
      p1: "4.4",
      p2: "3.3",
      p3: "3.2",
    ),
    TriConstPreset(
      chipLabel: "SSS + Locus O: ΔABC (5, 6, 9 cm; Bisect ∠B & Perp. Bisector of BC)",
      triMode: 0,
      labels: "B,C,A",
      p1: "9",
      p2: "5",
      p3: "6",
      followUpMode: 3,
    ),
    TriConstPreset(
      chipLabel: "Equilateral + Altitude: All Sides 6 cm (Measure Height)",
      triMode: 0,
      labels: "B,C,A",
      p1: "6",
      p2: "6",
      p3: "6",
      followUpMode: 1,
    ),
    TriConstPreset(
      chipLabel: "Impossible Triangle Guardrail!: Sides 10, 6, 3 cm (6 + 3 < 10!)",
      triMode: 0,
      labels: "A,C,B",
      p1: "10",
      p2: "6",
      p3: "3",
    ),

    // Mode 1: SAS
    TriConstPreset(
      chipLabel: "Scale Drawing + Height: Plot PQR (11m, 9m, 60°; 1m = 0.5cm)",
      triMode: 1,
      labels: "R,Q,P",
      p1: "11",
      p2: "9",
      p3: "60",
      useScale: true,
      realUnit: "m",
      scaleCmPerReal: "0.5",
      followUpMode: 1,
    ),
    TriConstPreset(
      chipLabel: "SAS Protractor + Bisector: ΔPQR (|PQ|=7, |QR|=5, ∠Q=55°)",
      triMode: 1,
      labels: "Q,P,R",
      p1: "7",
      p2: "5",
      p3: "55",
      followUpMode: 2,
    ),
    TriConstPreset(
      chipLabel: "Obtuse SAS (150°): ΔABC (|AB|=5, |AC|=3, ∠A=150°)",
      triMode: 1,
      labels: "A,B,C",
      p1: "5",
      p2: "3",
      p3: "150",
    ),
    TriConstPreset(
      chipLabel: "WAEC SAS + Perp & Parallel: ΔABC (7.4, 5.5, 120° → Find |SC|)",
      triMode: 1,
      labels: "B,C,A",
      p1: "7.4",
      p2: "5.5",
      p3: "120",
      followUpMode: 4,
    ),

    // Mode 2: ASA & AAS
    TriConstPreset(
      chipLabel: "ASA + Altitude: ΔABC (|AB|=4.8 cm, ∠A=60°, ∠B=75°)",
      triMode: 2,
      labels: "A,B,C",
      p1: "4.8",
      p2: "60",
      p3: "75",
      followUpMode: 1,
    ),
    TriConstPreset(
      chipLabel: "ASA Special Angles: ΔXYZ (|YZ|=7.5 cm, ∠Y=60°, ∠Z=45°)",
      triMode: 2,
      labels: "Y,Z,X",
      p1: "7.5",
      p2: "60",
      p3: "45",
    ),
    TriConstPreset(
      chipLabel: "AAS Auto-Bridge: ΔABC (|BC|=6 cm, ∠B=28°, Apex ∠A=38°)",
      triMode: 2,
      labels: "B,C,A",
      p1: "6",
      p2: "28",
      p3: "38",
      isAasMode: true,
    ),

    // Mode 3: RHS
    TriConstPreset(
      chipLabel: "RHS (Hyp + 15°): Longest Side = 10 cm, One Angle = 15°",
      triMode: 3,
      labels: "A,C,B",
      p1: "10",
      p2: "15",
      rhsUsesAngle: true,
    ),
    TriConstPreset(
      chipLabel: "RHS (Hyp + Leg): Hypotenuse = 10 cm, Base Leg = 6 cm",
      triMode: 3,
      labels: "B,C,A",
      p1: "10",
      p2: "6",
      rhsUsesAngle: false,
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
  /// text (including `&`, `°`, `→`, `∠`, `⊥`, `∥`, `½`, `−`) into valid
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
      if (expr.isNotEmpty) {
        out.write(expr);
      }
      lastEnd = m.end;
    }
    if (lastEnd < cleaned.length) {
      appendPlainChunk(cleaned.substring(lastEnd));
    }
    return out.toString();
  }

  static double _parsePos(String raw, String name) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(',', '').trim();
    if (s.isEmpty) throw FormatException('Please enter a positive number for $name.');
    final double? v = double.tryParse(s);
    if (v == null || v <= 0) {
      throw FormatException('$name must be a positive number greater than 0.');
    }
    return v;
  }

  static List<String> _parse3Labels(String raw) {
    final List<String> parts = raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    const defs = ['A', 'B', 'C'];
    return List.generate(
      3,
          (i) => i < parts.length ? parts[i][0].toUpperCase() : defs[i],
    );
  }

  static double _dist(double x1, double y1, double x2, double y2) =>
      math.sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1));

  static TriGeomArc _arcThrough({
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
    return TriGeomArc(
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

  /// Adds genuine ruler-and-compass construction arcs for any angle at vertex (vx, vy),
  /// measuring from direction `baseDirRad` (+1 = CCW from right, -1 = CW from left).
  static String _addAngleConstructionArcs({
    required double vx,
    required double vy,
    required double baseDirRad,
    required double deg,
    required int signDir, // +1 for Left vertex (CCW from +x), -1 for Right vertex (CW from -x)
    required double arcRadius,
    required int stepIndex,
    required List<TriGeomArc> arcs,
    required List<TriGeomCompassPin> pins,
    required String vertexLabel,
  }) {
    final double r = arcRadius;
    double angAt(double d) => baseDirRad + signDir * _degToRad(d);
    ({double x, double y}) ptOn(double d) =>
        (x: vx + r * math.cos(angAt(d)), y: vy + r * math.sin(angAt(d)));

    final bool isSpecial = _isSpecialAngle(deg);
    if (!isSpecial) {
      // Protractor arc
      arcs.add(
        TriGeomArc(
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
      return 'Place your **protractor** centre dot exactly on vertex **\$$vertexLabel\$**, line up the **\$0^\\circ\$** baseline along the base, read carefully from the **${signDir > 0 ? 'inner (right-zero)' : 'outer (left-zero)'} scale** to **\$${_fmt(deg)}^\\circ\$**, make a neat pencil tick, and draw the ray!';
    }

    // Special Ruler-and-Compass Construction Arcs!
    final bool needsSemi = deg >= 75 || deg == 45 || deg == 22.5;
    arcs.add(
      TriGeomArc(
        cx: vx,
        cy: vy,
        radius: r,
        startAngleRad: signDir > 0 ? baseDirRad - 0.05 : baseDirRad - math.pi - 0.05,
        sweepAngleRad: needsSemi ? (math.pi + 0.1) : _degToRad(math.max(deg + 25, 78)),
        stepIndex: stepIndex,
      ),
    );
    pins.add(
      TriGeomCompassPin(
        x: vx,
        y: vy,
        pinLabel: 'Pin at $vertexLabel (construct ${_fmt(deg)}°)',
        stepIndex: stepIndex,
      ),
    );

    final p0 = ptOn(0);
    final p60 = ptOn(60);
    final p120 = ptOn(120);
    final p180 = ptOn(180);

    // Add key arc ticks matching the exact angle recipe
    if ((deg - 60).abs() < 0.1) {
      arcs.add(_arcThrough(cx: p0.x, cy: p0.y, tx: p60.x, ty: p60.y, stepIndex: stepIndex, sweepDeg: 34));
      return 'Use **Ruler & Compasses ONLY**: swing a base arc from **\$$vertexLabel\$**, keep the **EXACT SAME radius**, move the pin to the base-arc cut, and swing an equilateral arc across it to mark exact **\$60^\\circ\$**!';
    }
    if ((deg - 120).abs() < 0.1) {
      arcs.add(_arcThrough(cx: p0.x, cy: p0.y, tx: p60.x, ty: p60.y, stepIndex: stepIndex, sweepDeg: 32));
      arcs.add(_arcThrough(cx: p60.x, cy: p60.y, tx: p120.x, ty: p120.y, stepIndex: stepIndex, sweepDeg: 32));
      return 'Use **Ruler & Compasses ONLY**: swing a semicircle from **\$$vertexLabel\$**, keep the **EXACT SAME radius**, step once to mark **\$60^\\circ\$**, then step a second time from that mark to locate **\$120^\\circ\$** (\$60^\\circ + 60^\\circ\$)!';
    }
    if ((deg - 90).abs() < 0.1) {
      final double r90 = r * 1.45;
      final c90 = _circleCircleIntersect(p0.x, p0.y, r90, p180.x, p180.y, r90, pickUpper: true);
      arcs.add(_arcThrough(cx: p0.x, cy: p0.y, tx: c90.x, ty: c90.y, stepIndex: stepIndex, sweepDeg: 28));
      arcs.add(_arcThrough(cx: p180.x, cy: p180.y, tx: c90.x, ty: c90.y, stepIndex: stepIndex, sweepDeg: 28));
      return 'Use **Ruler & Compasses ONLY**: swing a semicircle around **\$$vertexLabel\$**, open compass wider, and draw equal intersecting arcs from both ends of the semicircle to erect exact **\$90^\\circ\$**!';
    }
    if ((deg - 45).abs() < 0.1 || (deg - 135).abs() < 0.1) {
      final double r90 = r * 1.42;
      final c90 = _circleCircleIntersect(p0.x, p0.y, r90, p180.x, p180.y, r90, pickUpper: true);
      arcs.add(_arcThrough(cx: p0.x, cy: p0.y, tx: c90.x, ty: c90.y, stepIndex: stepIndex, sweepDeg: 24));
      arcs.add(_arcThrough(cx: p180.x, cy: p180.y, tx: c90.x, ty: c90.y, stepIndex: stepIndex, sweepDeg: 24));
      final p90 = ptOn(90);
      final pSide = (deg < 90) ? p0 : p180;
      final cross = _circleCircleIntersect(p90.x, p90.y, r * 1.15, pSide.x, pSide.y, r * 1.15, pickUpper: true);
      arcs.add(_arcThrough(cx: p90.x, cy: p90.y, tx: cross.x, ty: cross.y, stepIndex: stepIndex, sweepDeg: 26));
      arcs.add(_arcThrough(cx: pSide.x, cy: pSide.y, tx: cross.x, ty: cross.y, stepIndex: stepIndex, sweepDeg: 26));
      return deg < 90
          ? 'Use **Ruler & Compasses ONLY**: erect a light **\$90^\\circ\$** mark at **\$$vertexLabel\$**, then bisect the **\$0^\\circ\\text{–}90^\\circ\$** space with two equal arcs to construct exact **\$45^\\circ\$**!'
          : 'Use **Ruler & Compasses ONLY**: erect a light **\$90^\\circ\$** mark at **\$$vertexLabel\$**, then bisect the **\$90^\\circ\\text{–}180^\\circ\$** space to construct exact **\$135^\\circ\$** (\$90^\\circ + 45^\\circ\$)!';
    }
    if ((deg - 75).abs() < 0.1 || (deg - 105).abs() < 0.1) {
      final double r90 = r * 1.42;
      final c90 = _circleCircleIntersect(p0.x, p0.y, r90, p180.x, p180.y, r90, pickUpper: true);
      arcs.add(_arcThrough(cx: p0.x, cy: p0.y, tx: c90.x, ty: c90.y, stepIndex: stepIndex, sweepDeg: 22));
      arcs.add(_arcThrough(cx: p180.x, cy: p180.y, tx: c90.x, ty: c90.y, stepIndex: stepIndex, sweepDeg: 22));
      final p90 = ptOn(90);
      final pRef = deg < 90 ? p60 : p120;
      final pBase = deg < 90 ? p0 : p180;
      arcs.add(_arcThrough(cx: pBase.x, cy: pBase.y, tx: pRef.x, ty: pRef.y, stepIndex: stepIndex, sweepDeg: 28));
      final cross = _circleCircleIntersect(p90.x, p90.y, r * 0.85, pRef.x, pRef.y, r * 0.85, pickUpper: true);
      arcs.add(_arcThrough(cx: p90.x, cy: p90.y, tx: cross.x, ty: cross.y, stepIndex: stepIndex, sweepDeg: 26));
      arcs.add(_arcThrough(cx: pRef.x, cy: pRef.y, tx: cross.x, ty: cross.y, stepIndex: stepIndex, sweepDeg: 26));
      return deg < 90
          ? 'Use **Ruler & Compasses ONLY**: construct **\$90^\\circ\$** and **\$60^\\circ\$** marks on the semicircle around **\$$vertexLabel\$**, then bisect the **\$30^\\circ\$** gap between them (\$60^\\circ + 15^\\circ = \\mathbf{75^\\circ}\$)!'
          : 'Use **Ruler & Compasses ONLY**: construct **\$90^\\circ\$** and **\$120^\\circ\$** marks on the semicircle around **\$$vertexLabel\$**, then bisect the **\$30^\\circ\$** gap between them (\$90^\\circ + 15^\\circ = \\mathbf{105^\\circ}\$)!';
    }
    // 30°, 15°, 150°, 165°, 22.5°
    final pEnd = deg < 90 ? p0 : p180;
    final pSix = deg < 90 ? p60 : p120;
    arcs.add(_arcThrough(cx: pEnd.x, cy: pEnd.y, tx: pSix.x, ty: pSix.y, stepIndex: stepIndex, sweepDeg: 30));
    final pTarget = ptOn(deg);
    arcs.add(_arcThrough(cx: pEnd.x, cy: pEnd.y, tx: pTarget.x, ty: pTarget.y, stepIndex: stepIndex, sweepDeg: 24));
    arcs.add(_arcThrough(cx: pSix.x, cy: pSix.y, tx: pTarget.x, ty: pTarget.y, stepIndex: stepIndex, sweepDeg: 24));
    return 'Use **Ruler & Compasses ONLY**: step off **\$60^\\circ\$** on the arc around **\$$vertexLabel\$** and bisect to construct exact **\$${_fmt(deg)}^\\circ\$**!';
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static TriConstResult solve({
    required int triMode,
    required String labelsRaw,
    required String p1Raw,
    required String p2Raw,
    String p3Raw = '',
    bool isAasMode = false,
    bool rhsUsesAngle = true,
    bool useScale = false,
    String realUnitRaw = 'm',
    String scaleCmPerRealRaw = '1',
    int followUpMode = 0,
  }) {
    try {
      final List<String> v = _parse3Labels(labelsRaw);
      final String vL = v[0]; // Left base vertex (at origin (0,0))
      final String vR = v[1]; // Right base vertex (at (base, 0))
      final String vTop = v[2]; // Apex vertex (xTop, yTop)

      final bool scaled = useScale && scaleCmPerRealRaw.trim().isNotEmpty;
      final double scaleFactor = scaled
          ? _parsePos(scaleCmPerRealRaw, 'Scale Factor (cm per real unit)')
          : 1.0;
      final String realUnit =
      realUnitRaw.trim().isEmpty ? 'm' : realUnitRaw.trim();
      final String unitDisp = scaled ? realUnit : 'cm';

      double toPaper(double realVal) => realVal * scaleFactor;
      double toReal(double paperVal) => paperVal / scaleFactor;

      final List<TriGeomPoint> pts = [];
      final List<TriGeomSegment> segs = [];
      final List<TriGeomArc> arcs = [];
      final List<TriGeomRightAngle> rAngles = [];
      final List<TriGeomCompassPin> pins = [];
      final List<TriConstStep> steps = [];
      final List<String> workings = [];
      int stepNo = 1;

      late double basePaper;
      late double xTop;
      late double yTop;
      late String modeBadge;

      // -----------------------------------------------------------------------
      // MODE 0: SSS — THREE SIDES GIVEN
      // -----------------------------------------------------------------------
      if (triMode == 0) {
        modeBadge = 'SSS (3 Sides)';
        final double sBaseReal = _parsePos(p1Raw, 'Base Side |$vL$vR|');
        final double sLeftReal = _parsePos(p2Raw, 'Left Side |$vL$vTop|');
        final double sRightReal = _parsePos(p3Raw, 'Right Side |$vR$vTop|');

        // TRIANGLE INEQUALITY GUARDRAIL (Covers Ex 11.2 #4: 6, 3, 10 cm!)
        final bool ok1 = sLeftReal + sRightReal > sBaseReal + 1e-9;
        final bool ok2 = sBaseReal + sLeftReal > sRightReal + 1e-9;
        final bool ok3 = sBaseReal + sRightReal > sLeftReal + 1e-9;

        if (!ok1 || !ok2 || !ok3) {
          return _buildImpossibleSssProof(
            vL: vL,
            vR: vR,
            vTop: vTop,
            sBase: sBaseReal,
            sLeft: sLeftReal,
            sRight: sRightReal,
            unit: unitDisp,
          );
        }

        final double cP = toPaper(sBaseReal);
        final double bP = toPaper(sLeftReal);
        final double aP = toPaper(sRightReal);
        basePaper = cP;

        if (scaled) {
          steps.add(
            TriConstStep(
              stepNumber: stepNo,
              toolUsed: 'Scale Calculation',
              title: 'Step $stepNo: Convert Real Lengths ($realUnit) Into Drawing Lengths (cm)',
              description:
              '• **Scale:** **1 $realUnit = ${_fmt(scaleFactor)} cm** — multiply every real length by **${_fmt(scaleFactor)}** before opening your compasses!',
              mathLinesLaTeX: [
                '|$vL$vR| = ${_fmt(sBaseReal)} \\times ${_fmt(scaleFactor)} = \\mathbf{${_fmt(cP)}\\text{ cm}}',
                '|$vL$vTop| = ${_fmt(sLeftReal)} \\times ${_fmt(scaleFactor)} = \\mathbf{${_fmt(bP)}\\text{ cm}}',
                '|$vR$vTop| = ${_fmt(sRightReal)} \\times ${_fmt(scaleFactor)} = \\mathbf{${_fmt(aP)}\\text{ cm}}',
              ],
            ),
          );
          workings.add(
            '\\text{Scale (1 $realUnit = ${_fmt(scaleFactor)} cm): } |$vL$vR|=${_fmt(cP)}\\text{ cm}, \\; |$vL$vTop|=${_fmt(bP)}\\text{ cm}, \\; |$vR$vTop|=${_fmt(aP)}\\text{ cm}',
          );
          stepNo++;
        }

        // Exact apex coordinates via circle-circle intersection!
        final apex = _circleCircleIntersect(0, 0, bP, cP, 0, aP, pickUpper: true);
        xTop = apex.x;
        yTop = apex.y;

        // Step: Base line
        pts.add(TriGeomPoint(x: 0, y: 0, label: vL, stepIndex: stepNo, labelDx: -14, labelDy: 14, showTick: true));
        pts.add(TriGeomPoint(x: cP, y: 0, label: vR, stepIndex: stepNo, labelDx: 14, labelDy: 14, showTick: true));
        segs.add(TriGeomSegment(x1: 0, y1: 0, x2: cP, y2: 0, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: '${_fmt(cP)} cm'));
        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: 'Ruler & Compasses',
            title: 'Step $stepNo: Check Triangle Inequality & Draw Base \$\\overline{$vL$vR} = ${_fmt(cP)}\\text{ cm}\$',
            description:
            '• **Quick Check:** Sum of the two shorter sides **\$${_fmt(sLeftReal)} + ${_fmt(sRightReal)} = ${_fmt(sLeftReal + sRightReal)} > ${_fmt(sBaseReal)}\$** ✓ — so the arcs WILL meet!\n'
                '• Draw a straight base segment **\$\\overline{$vL$vR} = ${_fmt(cP)}\\text{ cm}\$** cleanly with a ruler and compass tick.',
            mathLinesLaTeX: ['|$vL$vR| = ${_fmt(cP)}\\text{ cm}'],
          ),
        );
        stepNo++;

        // Step: Arc from Left vertex
        arcs.add(_arcThrough(cx: 0, cy: 0, tx: xTop, ty: yTop, stepIndex: stepNo, sweepDeg: 38));
        pins.add(TriGeomCompassPin(x: 0, y: 0, pinLabel: 'Pin at $vL (r = ${_fmt(bP)} cm)', stepIndex: stepNo));
        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: 'Pair of Compasses',
            title: 'Step $stepNo: Open Compasses to \$${_fmt(bP)}\\text{ cm}\$ & Swing an Arc Above From \$$vL\$',
            description:
            '• Measure **exact radius \$r_1 = ${_fmt(bP)}\\text{ cm}\$** on your ruler.\n'
                '• Plant the metal pin firmly at **\$$vL\$** and sweep a clear arc above the base line.',
            mathLinesLaTeX: ['\\text{Centre } $vL, \\; r_1 = ${_fmt(bP)}\\text{ cm}'],
          ),
        );
        stepNo++;

        // Step: Arc from Right vertex crossing at Apex
        arcs.add(_arcThrough(cx: cP, cy: 0, tx: xTop, ty: yTop, stepIndex: stepNo, sweepDeg: 38));
        pts.add(TriGeomPoint(x: xTop, y: yTop, label: vTop, stepIndex: stepNo, labelDy: -16));
        pins.add(TriGeomCompassPin(x: cP, y: 0, pinLabel: 'Pin at $vR (r = ${_fmt(aP)} cm)', stepIndex: stepNo));
        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: 'Pair of Compasses',
            title: 'Step $stepNo: Open Compasses to \$${_fmt(aP)}\\text{ cm}\$ & Cross the First Arc From \$$vR\$ at \$$vTop\$',
            description:
            '• Measure **exact radius \$r_2 = ${_fmt(aP)}\\text{ cm}\$** on your ruler.\n'
                '• Plant the pin at **\$$vR\$** and swing an arc cutting the previous arc cleanly at **\$$vTop\$**!',
            mathLinesLaTeX: ['\\text{Centre } $vR, \\; r_2 = ${_fmt(aP)}\\text{ cm} \\implies \\text{arcs cross at } \\mathbf{$vTop}'],
          ),
        );
        stepNo++;

        // Step: Join sides to complete triangle
        segs.add(TriGeomSegment(x1: 0, y1: 0, x2: xTop, y2: yTop, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: '${_fmt(bP)} cm'));
        segs.add(TriGeomSegment(x1: cP, y1: 0, x2: xTop, y2: yTop, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: '${_fmt(aP)} cm'));
        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: 'Ruler & Pencil',
            title: 'Step $stepNo: Join \$$vL$vTop\$ and \$$vR$vTop\$ to Complete \$\\triangle $vL$vR$vTop\$!',
            description:
            '• Use your ruler to draw straight lines from **\$$vL\$** to **\$$vTop\$** and from **\$$vR\$** to **\$$vTop\$**.\n'
                '• Leave your compass arcs visible so your method is 100% clear!',
            mathLinesLaTeX: ['\\triangle $vL$vR$vTop \\text{ constructed completely!}'],
          ),
        );
        stepNo++;
      }

      // -----------------------------------------------------------------------
      // MODE 1: SAS — TWO SIDES & INCLUDED ANGLE AT LEFT VERTEX vL
      // -----------------------------------------------------------------------
      else if (triMode == 1) {
        modeBadge = 'SAS (2 Sides & Angle)';
        final double sBaseReal = _parsePos(p1Raw, 'Base Side |$vL$vR|');
        final double sLeftReal = _parsePos(p2Raw, 'Second Side |$vL$vTop|');
        final double incAngle = _parsePos(p3Raw, 'Included Angle ∠$vL (°)');
        if (incAngle >= 179) {
          throw const FormatException('Included angle must be strictly less than 180° (e.g. 60°, 120°, 150°).');
        }

        final double cP = toPaper(sBaseReal);
        final double bP = toPaper(sLeftReal);
        basePaper = cP;

        if (scaled) {
          steps.add(
            TriConstStep(
              stepNumber: stepNo,
              toolUsed: 'Scale Calculation',
              title: 'Step $stepNo: Convert Real Lengths ($realUnit) Into Paper Scale (cm)',
              description:
              '• **Scale Formula:** **1 $realUnit = ${_fmt(scaleFactor)} cm**! Notice **angles NEVER change** when you scale a drawing — **\$\\angle $vL\$** stays **\$${_fmt(incAngle)}^\\circ\$**!',
              mathLinesLaTeX: [
                '|$vL$vR| = ${_fmt(sBaseReal)} \\times ${_fmt(scaleFactor)} = \\mathbf{${_fmt(cP)}\\text{ cm}}',
                '|$vL$vTop| = ${_fmt(sLeftReal)} \\times ${_fmt(scaleFactor)} = \\mathbf{${_fmt(bP)}\\text{ cm}}',
                '\\angle $vTop$vL$vR = \\mathbf{${_fmt(incAngle)}^\\circ} \\; (\\text{angles stay unchanged!})',
              ],
            ),
          );
          workings.add(
            '\\text{Scale (1 $realUnit = ${_fmt(scaleFactor)} cm): } |$vL$vR| = ${_fmt(cP)}\\text{ cm}, \\; |$vL$vTop| = ${_fmt(bP)}\\text{ cm}',
          );
          stepNo++;
        }

        final double rad = _degToRad(incAngle);
        xTop = bP * math.cos(rad);
        yTop = bP * math.sin(rad);

        // Step: Draw base line (extend slightly left if obtuse so semicircle fits cleanly!)
        final double leftExt = incAngle >= 75 ? math.min(cP * 0.45, 2.2) : 0.4;
        pts.add(TriGeomPoint(x: 0, y: 0, label: vL, stepIndex: stepNo, labelDx: -10, labelDy: 16, showTick: true));
        pts.add(TriGeomPoint(x: cP, y: 0, label: vR, stepIndex: stepNo, labelDx: 10, labelDy: 16, showTick: true));
        if (leftExt > 0.5) {
          segs.add(TriGeomSegment(x1: -leftExt, y1: 0, x2: 0, y2: 0, stepIndex: stepNo, isGuideline: true));
        }
        segs.add(TriGeomSegment(x1: 0, y1: 0, x2: cP, y2: 0, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: '${_fmt(cP)} cm'));
        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: 'Ruler & Compasses',
            title: 'Step $stepNo: Draw Base \$\\overline{$vL$vR} = ${_fmt(cP)}\\text{ cm}\$',
            description:
            '• Draw a straight base segment **\$\\overline{$vL$vR} = ${_fmt(cP)}\\text{ cm}\$**${incAngle >= 75 ? ' (extending faintly to the left of **$vL** so our semicircle arc has room to sit on the straight line!)' : ''}.',
            mathLinesLaTeX: ['|$vL$vR| = ${_fmt(cP)}\\text{ cm}'],
          ),
        );
        stepNo++;

        // Step: Construct included angle at vL
        final double arcR = math.min(math.min(cP, bP) * 0.42, 1.85);
        final String angleGuide = _addAngleConstructionArcs(
          vx: 0,
          vy: 0,
          baseDirRad: 0,
          deg: incAngle,
          signDir: 1,
          arcRadius: arcR,
          stepIndex: stepNo,
          arcs: arcs,
          pins: pins,
          vertexLabel: vL,
        );
        final double rayLen = bP + 1.0;
        segs.add(TriGeomSegment(x1: 0, y1: 0, x2: rayLen * math.cos(rad), y2: rayLen * math.sin(rad), stepIndex: stepNo, isGuideline: true, arrowEnd: true));
        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: _isSpecialAngle(incAngle) ? 'Pair of Compasses & Ruler' : 'Protractor & Ruler',
            title: 'Step $stepNo: Construct Angle \$\\angle $vL = ${_fmt(incAngle)}^\\circ\$ at Vertex \$$vL\$',
            description: '• $angleGuide\n• Draw a light straight guideline ray upward at **\$${_fmt(incAngle)}^\\circ\$**.',
            mathLinesLaTeX: ['\\angle $vTop$vL$vR = \\mathbf{${_fmt(incAngle)}^\\circ}'],
          ),
        );
        stepNo++;

        // Step: Cut off side bP along the angled ray to locate vTop
        arcs.add(_arcThrough(cx: 0, cy: 0, tx: xTop, ty: yTop, stepIndex: stepNo, sweepDeg: 32));
        pts.add(TriGeomPoint(x: xTop, y: yTop, label: vTop, stepIndex: stepNo, labelDy: -16));
        pins.add(TriGeomCompassPin(x: 0, y: 0, pinLabel: 'Pin at $vL (cut r = ${_fmt(bP)} cm)', stepIndex: stepNo));
        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: 'Ruler & Pair of Compasses',
            title: 'Step $stepNo: Cut Off \$|$vL$vTop| = ${_fmt(bP)}\\text{ cm}\$ Along the Ray to Mark \$$vTop\$',
            description:
            '• Open your compasses to **exact radius \$${_fmt(bP)}\\text{ cm}\$** on your ruler.\n'
                '• Plant the pin at **\$$vL\$** and swing an arc across the angled ray to cut exact vertex **\$$vTop\$**!',
            mathLinesLaTeX: ['|$vL$vTop| = ${_fmt(bP)}\\text{ cm}'],
          ),
        );
        stepNo++;

        // Step: Join vTop to vR to close the triangle!
        final double thirdSideP = _dist(xTop, yTop, cP, 0);
        segs.add(TriGeomSegment(x1: 0, y1: 0, x2: xTop, y2: yTop, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: '${_fmt(bP)} cm'));
        segs.add(TriGeomSegment(x1: cP, y1: 0, x2: xTop, y2: yTop, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: '${_fmt(thirdSideP)} cm'));
        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: 'Ruler & Pencil',
            title: 'Step $stepNo: Join \$$vTop\$ to \$$vR\$ & Measure the Third Side \$|$vTop$vR|\$',
            description:
            '• Darken **\$\\overline{$vL$vTop}\$** and join **\$$vTop\$** straight to **\$$vR\$** with your ruler.\n'
                '• Measuring with your ruler gives **\$|$vTop$vR| \\approx ${_fmt(thirdSideP)}\\text{ cm}\$**${scaled ? ' → converting back to real life: **\$${_fmt(thirdSideP)} \\div ${_fmt(scaleFactor)} = ${_fmt(toReal(thirdSideP))}\\text{ $realUnit}\$**!' : '!'}',
            mathLinesLaTeX: [
              '|$vTop$vR| \\text{ (on paper)} \\approx \\mathbf{${_fmt(thirdSideP)}\\text{ cm}}',
              if (scaled)
                '\\text{Real } |$vTop$vR| = ${_fmt(thirdSideP)} \\div ${_fmt(scaleFactor)} \\approx \\mathbf{${_fmt(toReal(thirdSideP))}\\text{ $realUnit}}',
            ],
          ),
        );
        stepNo++;
      }

      // -----------------------------------------------------------------------
      // MODE 2: ASA / AAS — BASE SIDE & TWO ANGLES GIVEN
      // -----------------------------------------------------------------------
      else if (triMode == 2) {
        modeBadge = isAasMode ? 'AAS (Auto-Bridge to ASA)' : 'ASA (Side & 2 Angles)';
        final double sBaseReal = _parsePos(p1Raw, 'Base Side |$vL$vR|');
        final double angLeft = _parsePos(p2Raw, 'Left Base Angle ∠$vL (°)');
        final double secondAngInput = _parsePos(
          p3Raw,
          isAasMode ? 'Apex Angle ∠$vTop (°)' : 'Right Base Angle ∠$vR (°)',
        );

        if (angLeft + secondAngInput >= 180.0 - 1e-6) {
          throw FormatException(
            'Impossible Triangle! The two angles add up to ${_fmt(angLeft + secondAngInput)}° (≥ 180°). Because angles in a triangle must sum to 180°, the two rays would never meet!',
          );
        }

        final double angRight = isAasMode
            ? (180.0 - angLeft - secondAngInput)
            : secondAngInput;
        final double angApex = 180.0 - angLeft - angRight;

        if (isAasMode) {
          steps.add(
            TriConstStep(
              stepNumber: stepNo,
              toolUsed: 'Angle Sum of Triangle (180°)',
              title: 'Step $stepNo (AAS Auto-Bridge!): Find the Missing Base Angle \$\\angle $vR\$ First!',
              description:
              '• **Why calculate first?** We know base **\$$vL$vR\$** and **\$\\angle $vL = ${_fmt(angLeft)}^\\circ\$**, plus the **top apex angle \$\\angle $vTop = ${_fmt(secondAngInput)}^\\circ\$** — we need the angle at **\$$vR\$** before we can draw both rays from the base!\n'
                  '• Since angles in EVERY triangle add up to **\$180^\\circ\$**: **\$\\angle $vR = 180^\\circ - (${_fmt(angLeft)}^\\circ + ${_fmt(secondAngInput)}^\\circ) = ${_fmt(angRight)}^\\circ\$**!',
              mathLinesLaTeX: [
                '\\angle $vL + \\angle $vR + \\angle $vTop = 180^\\circ',
                '\\angle $vR = 180^\\circ - (${_fmt(angLeft)}^\\circ + ${_fmt(secondAngInput)}^\\circ) = \\mathbf{${_fmt(angRight)}^\\circ}',
              ],
            ),
          );
          workings.add(
            '\\text{Missing base angle: } \\angle $vR = 180^\\circ - (${_fmt(angLeft)}^\\circ + ${_fmt(secondAngInput)}^\\circ) = \\mathbf{${_fmt(angRight)}^\\circ}',
          );
          stepNo++;
        }

        final double cP = toPaper(sBaseReal);
        basePaper = cP;

        // Exact apex using Law of Sines: b / sin(R) = c / sin(Apex)
        final double bP = cP * math.sin(_degToRad(angRight)) / math.sin(_degToRad(angApex));
        final double aP = cP * math.sin(_degToRad(angLeft)) / math.sin(_degToRad(angApex));
        xTop = bP * math.cos(_degToRad(angLeft));
        yTop = bP * math.sin(_degToRad(angLeft));

        // Step: Draw base line
        final double padL = angLeft >= 75 ? math.min(cP * 0.35, 1.8) : 0.4;
        final double padR = angRight >= 75 ? math.min(cP * 0.35, 1.8) : 0.4;
        pts.add(TriGeomPoint(x: 0, y: 0, label: vL, stepIndex: stepNo, labelDx: -10, labelDy: 16, showTick: true));
        pts.add(TriGeomPoint(x: cP, y: 0, label: vR, stepIndex: stepNo, labelDx: 10, labelDy: 16, showTick: true));
        if (padL > 0.5) segs.add(TriGeomSegment(x1: -padL, y1: 0, x2: 0, y2: 0, stepIndex: stepNo, isGuideline: true));
        if (padR > 0.5) segs.add(TriGeomSegment(x1: cP, y1: 0, x2: cP + padR, y2: 0, stepIndex: stepNo, isGuideline: true));
        segs.add(TriGeomSegment(x1: 0, y1: 0, x2: cP, y2: 0, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: '${_fmt(cP)} cm'));
        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: 'Ruler & Compasses',
            title: 'Step $stepNo: Construct Base Line \$\\overline{$vL$vR} = ${_fmt(cP)}\\text{ cm}\$',
            description:
            '• Draw a straight base line **\$\\overline{$vL$vR} = ${_fmt(cP)}\\text{ cm}\$** (leaving faint extensions at the ends if you need a semicircle for \$75^\\circ\$ or \$90^\\circ\$!).',
            mathLinesLaTeX: ['|$vL$vR| = ${_fmt(cP)}\\text{ cm}'],
          ),
        );
        stepNo++;

        // Step: Construct Left Base Angle at vL
        final double arcR = math.min(cP * 0.32, 1.65);
        final String gL = _addAngleConstructionArcs(
          vx: 0,
          vy: 0,
          baseDirRad: 0,
          deg: angLeft,
          signDir: 1,
          arcRadius: arcR,
          stepIndex: stepNo,
          arcs: arcs,
          pins: pins,
          vertexLabel: vL,
        );
        final double rayL = bP + 0.85;
        segs.add(TriGeomSegment(x1: 0, y1: 0, x2: rayL * math.cos(_degToRad(angLeft)), y2: rayL * math.sin(_degToRad(angLeft)), stepIndex: stepNo, isGuideline: true, arrowEnd: true));
        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: _isSpecialAngle(angLeft) ? 'Compasses & Ruler' : 'Protractor & Ruler',
            title: 'Step $stepNo: Construct Left Base Angle \$\\angle $vL = ${_fmt(angLeft)}^\\circ\$ & Draw Long Ray',
            description: '• $gL\n• Extend the ray lightly upward so the second ray can cross it!',
            mathLinesLaTeX: ['\\angle $vTop$vL$vR = \\mathbf{${_fmt(angLeft)}^\\circ}'],
          ),
        );
        stepNo++;

        // Step: Construct Right Base Angle at vR
        final String gR = _addAngleConstructionArcs(
          vx: cP,
          vy: 0,
          baseDirRad: math.pi,
          deg: angRight,
          signDir: -1,
          arcRadius: arcR,
          stepIndex: stepNo,
          arcs: arcs,
          pins: pins,
          vertexLabel: vR,
        );
        final double rayR = aP + 0.85;
        final double dirR = math.pi - _degToRad(angRight);
        segs.add(TriGeomSegment(x1: cP, y1: 0, x2: cP + rayR * math.cos(dirR), y2: rayR * math.sin(dirR), stepIndex: stepNo, isGuideline: true, arrowEnd: true));
        pts.add(TriGeomPoint(x: xTop, y: yTop, label: vTop, stepIndex: stepNo, labelDy: -16));
        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: _isSpecialAngle(angRight) ? 'Compasses & Ruler' : 'Protractor & Ruler',
            title: 'Step $stepNo: Construct Right Base Angle \$\\angle $vR = ${_fmt(angRight)}^\\circ\$ — Rays Cross at \$$vTop\$!',
            description: '• $gR\n• Extend the ray from **\$$vR\$** until it crosses your first ray cleanly at apex **\$$vTop\$**!',
            mathLinesLaTeX: ['\\angle $vTop$vR$vL = \\mathbf{${_fmt(angRight)}^\\circ} \\implies \\text{rays meet at } \\mathbf{$vTop}'],
          ),
        );
        stepNo++;

        // Step: Darken final triangle sides
        segs.add(TriGeomSegment(x1: 0, y1: 0, x2: xTop, y2: yTop, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: '${_fmt(bP)} cm'));
        segs.add(TriGeomSegment(x1: cP, y1: 0, x2: xTop, y2: yTop, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: '${_fmt(aP)} cm'));
        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: 'Ruler & Pencil',
            title: 'Step $stepNo: Darken \$\\triangle $vL$vR$vTop\$ & Measure the Remaining Sides!',
            description:
            '• Darken sides **\$$vL$vTop\$** and **\$$vR$vTop\$** so the triangle stands out clearly.\n'
                '• Measured lengths: **\$|$vL$vTop| \\approx ${_fmt(bP)}\\text{ cm}\$** and **\$|$vR$vTop| \\approx ${_fmt(aP)}\\text{ cm}\$** (and apex **\$\\angle $vTop = ${_fmt(angApex)}^\\circ\$**)!',
            mathLinesLaTeX: [
              '|$vL$vTop| \\approx \\mathbf{${_fmt(bP)}\\text{ cm}}, \\qquad |$vR$vTop| \\approx \\mathbf{${_fmt(aP)}\\text{ cm}}',
            ],
          ),
        );
        stepNo++;
      }

      // -----------------------------------------------------------------------
      // MODE 3: RHS — RIGHT-ANGLED TRIANGLE (Hypotenuse + Acute Angle OR Leg)
      // Covers Ex 11.2 #3: Hyp = 10 cm, Angle = 15° -> find opposite side!
      // -----------------------------------------------------------------------
      else {
        final double hypReal = _parsePos(p1Raw, 'Hypotenuse (Longest Side)');
        final double hypP = toPaper(hypReal);

        if (rhsUsesAngle) {
          modeBadge = 'RHS (Hypotenuse + Angle)';
          final double acuteDeg = _parsePos(p2Raw, 'Acute Angle (°)');
          if (acuteDeg >= 89.5) {
            throw const FormatException(
              'The acute angle in a right-angled triangle must be strictly less than 90° (e.g. 15° or 30°).',
            );
          }
          final double compDeg = 90.0 - acuteDeg;
          final double oppP = hypP * math.sin(_degToRad(acuteDeg));
          final double adjP = hypP * math.cos(_degToRad(acuteDeg));

          // Put right-angle corner at vR = (adjP, 0), acute angle at vL = (0, 0), apex vTop = (adjP, oppP)!
          // Even better for textbook clarity: draw base = Hypotenuse? No — putting right angle at vR makes
          // constructing 90° and measuring opposite height super intuitive, OR constructing from Hypotenuse as base!
          // Putting Hypotenuse on the base (0,0) to (hypP,0) lets students draw Hypotenuse FIRST (Step 1 = 10 cm!),
          // then construct acuteDeg (15°) at vL and compDeg (75°) at vR so they meet at the 90° apex vTop!
          basePaper = hypP;
          xTop = adjP * math.cos(_degToRad(acuteDeg));
          yTop = adjP * math.sin(_degToRad(acuteDeg));

          steps.add(
            TriConstStep(
              stepNumber: stepNo,
              toolUsed: 'Angle Sum of Triangle (180°)',
              title: 'Step $stepNo: Find the Complementary Angle at the Other End of the Hypotenuse!',
              description:
              '• In ANY right-angled triangle, the right angle uses **\$90^\\circ\$**, so the two sharp (acute) angles at the ends of the **hypotenuse** ALWAYS add up to **\$90^\\circ\$**!\n'
                  '• Given one acute angle **\$\\angle $vL = ${_fmt(acuteDeg)}^\\circ\$**, the other acute angle is **\$\\angle $vR = 90^\\circ - ${_fmt(acuteDeg)}^\\circ = ${_fmt(compDeg)}^\\circ\$**!',
              mathLinesLaTeX: [
                '\\angle $vTop = 90^\\circ, \\qquad \\angle $vL = ${_fmt(acuteDeg)}^\\circ',
                '\\angle $vR = 90^\\circ - ${_fmt(acuteDeg)}^\\circ = \\mathbf{${_fmt(compDeg)}^\\circ}',
              ],
            ),
          );
          stepNo++;

          pts.add(TriGeomPoint(x: 0, y: 0, label: vL, stepIndex: stepNo, labelDx: -12, labelDy: 16, showTick: true));
          pts.add(TriGeomPoint(x: hypP, y: 0, label: vR, stepIndex: stepNo, labelDx: 12, labelDy: 16, showTick: true));
          segs.add(TriGeomSegment(x1: 0, y1: 0, x2: hypP, y2: 0, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: 'Hyp = ${_fmt(hypP)} cm'));
          steps.add(
            TriConstStep(
              stepNumber: stepNo,
              toolUsed: 'Ruler & Compasses',
              title: 'Step $stepNo: Draw the Hypotenuse (Longest Side) \$\\overline{$vL$vR} = ${_fmt(hypP)}\\text{ cm}\$',
              description:
              '• Draw the hypotenuse **\$\\overline{$vL$vR} = ${_fmt(hypP)}\\text{ cm}\$** cleanly as your base line.',
              mathLinesLaTeX: ['\\text{Hypotenuse } |$vL$vR| = ${_fmt(hypP)}\\text{ cm}'],
            ),
          );
          stepNo++;

          final double arcR = math.min(hypP * 0.25, 1.8);
          final String gL = _addAngleConstructionArcs(
            vx: 0,
            vy: 0,
            baseDirRad: 0,
            deg: acuteDeg,
            signDir: 1,
            arcRadius: arcR,
            stepIndex: stepNo,
            arcs: arcs,
            pins: pins,
            vertexLabel: vL,
          );
          segs.add(TriGeomSegment(x1: 0, y1: 0, x2: (adjP + 0.8) * math.cos(_degToRad(acuteDeg)), y2: (adjP + 0.8) * math.sin(_degToRad(acuteDeg)), stepIndex: stepNo, isGuideline: true));
          steps.add(
            TriConstStep(
              stepNumber: stepNo,
              toolUsed: _isSpecialAngle(acuteDeg) ? 'Compasses & Ruler' : 'Protractor & Ruler',
              title: 'Step $stepNo: Construct \$\\angle $vL = ${_fmt(acuteDeg)}^\\circ\$ at \$$vL\$',
              description: '• $gL',
              mathLinesLaTeX: ['\\angle $vL = ${_fmt(acuteDeg)}^\\circ'],
            ),
          );
          stepNo++;

          final String gR = _addAngleConstructionArcs(
            vx: hypP,
            vy: 0,
            baseDirRad: math.pi,
            deg: compDeg,
            signDir: -1,
            arcRadius: arcR,
            stepIndex: stepNo,
            arcs: arcs,
            pins: pins,
            vertexLabel: vR,
          );
          final double dirR = math.pi - _degToRad(compDeg);
          segs.add(TriGeomSegment(x1: hypP, y1: 0, x2: hypP + (oppP + 0.8) * math.cos(dirR), y2: (oppP + 0.8) * math.sin(dirR), stepIndex: stepNo, isGuideline: true));
          pts.add(TriGeomPoint(x: xTop, y: yTop, label: vTop, stepIndex: stepNo, labelDy: -16));
          rAngles.add(TriGeomRightAngle(
            vx: xTop,
            vy: yTop,
            angle1Rad: math.atan2(-yTop, -xTop),
            angle2Rad: math.atan2(-yTop, hypP - xTop),
            sizeWorld: math.min(0.45, oppP * 0.25),
            stepIndex: stepNo,
          ));
          steps.add(
            TriConstStep(
              stepNumber: stepNo,
              toolUsed: _isSpecialAngle(compDeg) ? 'Compasses & Ruler' : 'Protractor & Ruler',
              title: 'Step $stepNo: Construct \$\\angle $vR = ${_fmt(compDeg)}^\\circ\$ — Rays Meet at \$90^\\circ\$ Vertex \$$vTop\$!',
              description:
              '• $gR\n• Notice the two rays automatically meet at an **exact \$90^\\circ\$ right angle** at **\$$vTop\$**!',
              mathLinesLaTeX: ['\\angle $vR = ${_fmt(compDeg)}^\\circ \\implies \\angle $vTop = 90^\\circ'],
            ),
          );
          stepNo++;

          segs.add(TriGeomSegment(x1: 0, y1: 0, x2: xTop, y2: yTop, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: 'Adj ≈ ${_fmt(adjP)} cm'));
          segs.add(TriGeomSegment(x1: hypP, y1: 0, x2: xTop, y2: yTop, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: 'Opp ≈ ${_fmt(oppP)} cm'));
          steps.add(
            TriConstStep(
              stepNumber: stepNo,
              toolUsed: 'Ruler & Pencil',
              title: 'Step $stepNo: Measure the Side Opposite \$${_fmt(acuteDeg)}^\\circ\$ (and Verify via Trigonometry!)',
              description:
              '• Darken sides **\$$vL$vTop\$** and **\$$vR$vTop\$**.\n'
                  '• Measuring the side opposite **\$${_fmt(acuteDeg)}^\\circ\$** (**\$|$vR$vTop|\$**) with your ruler gives **\$${_fmt(oppP)}\\text{ cm}\$** (exact check: **\$${_fmt(hypP)} \\times \\sin(${_fmt(acuteDeg)}^\\circ) = ${_fmt(oppP)}\\text{ cm}\$** ✓)!',
              mathLinesLaTeX: [
                '\\text{Opposite Side } |$vR$vTop| = ${_fmt(hypP)} \\sin(${_fmt(acuteDeg)}^\\circ) \\approx \\mathbf{${_fmt(oppP)}\\text{ cm}}',
                '\\text{Adjacent Side } |$vL$vTop| = ${_fmt(hypP)} \\cos(${_fmt(acuteDeg)}^\\circ) \\approx \\mathbf{${_fmt(adjP)}\\text{ cm}}',
              ],
            ),
          );
          stepNo++;
        } else {
          // RHS: Hypotenuse + Base Leg!
          modeBadge = 'RHS (Hypotenuse + Leg)';
          final double legReal = _parsePos(p2Raw, 'Base Leg |$vL$vR|');
          if (legReal >= hypReal) {
            throw FormatException(
              'Impossible Right Triangle! The hypotenuse (${_fmt(hypReal)}) MUST be strictly longer than the leg (${_fmt(legReal)})!',
            );
          }
          final double legP = toPaper(legReal);
          final double heightP = math.sqrt(hypP * hypP - legP * legP);
          basePaper = legP;
          xTop = 0.0;
          yTop = heightP;

          pts.add(TriGeomPoint(x: 0, y: 0, label: vL, stepIndex: stepNo, labelDx: -12, labelDy: 16, showTick: true));
          pts.add(TriGeomPoint(x: legP, y: 0, label: vR, stepIndex: stepNo, labelDx: 12, labelDy: 16, showTick: true));
          segs.add(TriGeomSegment(x1: -math.min(legP * 0.35, 1.8), y1: 0, x2: 0, y2: 0, stepIndex: stepNo, isGuideline: true));
          segs.add(TriGeomSegment(x1: 0, y1: 0, x2: legP, y2: 0, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: '${_fmt(legP)} cm'));
          steps.add(
            TriConstStep(
              stepNumber: stepNo,
              toolUsed: 'Ruler & Compasses',
              title: 'Step $stepNo: Draw Base Leg \$\\overline{$vL$vR} = ${_fmt(legP)}\\text{ cm}\$',
              description: '• Draw base leg **\$\\overline{$vL$vR} = ${_fmt(legP)}\\text{ cm}\$** (with a faint extension left of **$vL** for the \$90^\\circ\$ semicircle).',
              mathLinesLaTeX: ['|$vL$vR| = ${_fmt(legP)}\\text{ cm}'],
            ),
          );
          stepNo++;

          _addAngleConstructionArcs(
            vx: 0,
            vy: 0,
            baseDirRad: 0,
            deg: 90,
            signDir: 1,
            arcRadius: math.min(legP * 0.32, 1.5),
            stepIndex: stepNo,
            arcs: arcs,
            pins: pins,
            vertexLabel: vL,
          );
          segs.add(TriGeomSegment(x1: 0, y1: 0, x2: 0, y2: heightP + 0.8, stepIndex: stepNo, isGuideline: true, arrowEnd: true));
          rAngles.add(TriGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.42, stepIndex: stepNo));
          steps.add(
            TriConstStep(
              stepNumber: stepNo,
              toolUsed: 'Compasses & Ruler',
              title: 'Step $stepNo: Erect a \$90^\\circ\$ Perpendicular Ray Upward at \$$vL\$',
              description: '• Construct a **\$90^\\circ\$** perpendicular ray vertically upward from **\$$vL\$** using ruler and compasses.',
              mathLinesLaTeX: ['\\angle $vTop$vL$vR = \\mathbf{90^\\circ}'],
            ),
          );
          stepNo++;

          arcs.add(_arcThrough(cx: legP, cy: 0, tx: 0, ty: heightP, stepIndex: stepNo, sweepDeg: 34));
          pts.add(TriGeomPoint(x: 0, y: heightP, label: vTop, stepIndex: stepNo, labelDx: -14, labelDy: -10));
          pins.add(TriGeomCompassPin(x: legP, y: 0, pinLabel: 'Pin at $vR (Hyp = ${_fmt(hypP)} cm)', stepIndex: stepNo));
          steps.add(
            TriConstStep(
              stepNumber: stepNo,
              toolUsed: 'Pair of Compasses',
              title: 'Step $stepNo: Plant Pin at \$$vR\$ (Radius = Hypotenuse \$${_fmt(hypP)}\\text{ cm}\$) & Cut Vertical Ray at \$$vTop\$',
              description:
              '• Open compasses to exact hypotenuse **\$${_fmt(hypP)}\\text{ cm}\$**, plant pin at **\$$vR\$**, and swing an arc cutting the vertical \$90^\\circ\$ ray at **\$$vTop\$**!',
              mathLinesLaTeX: ['|$vR$vTop| = ${_fmt(hypP)}\\text{ cm} \\implies |$vL$vTop| = \\sqrt{${_fmt(hypP)}^2 - ${_fmt(legP)}^2} = \\mathbf{${_fmt(heightP)}\\text{ cm}}'],
            ),
          );
          stepNo++;

          segs.add(TriGeomSegment(x1: 0, y1: 0, x2: 0, y2: heightP, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: '${_fmt(heightP)} cm'));
          segs.add(TriGeomSegment(x1: legP, y1: 0, x2: 0, y2: heightP, stepIndex: stepNo, isFinalTriangleSide: true, midLabel: '${_fmt(hypP)} cm'));
          steps.add(
            TriConstStep(
              stepNumber: stepNo,
              toolUsed: 'Ruler & Pencil',
              title: 'Step $stepNo: Join \$$vR\$ to \$$vTop\$ to Complete Right-Angled \$\\triangle $vL$vR$vTop\$!',
              description:
              '• Darken both legs and the hypotenuse. Notice the third side measures **exact \$${_fmt(heightP)}\\text{ cm}\$** (verified by Pythagoras: \$${_fmt(legP)}^2 + ${_fmt(heightP)}^2 = ${_fmt(hypP)}^2\$ ✓)!',
              mathLinesLaTeX: ['|$vL$vTop| = \\mathbf{${_fmt(heightP)}\\text{ cm}}'],
            ),
          );
          stepNo++;
        }
      }

      // =======================================================================
      // COMPUTE ALL 3 EXACT SIDES & ANGLES OF THE CONSTRUCTED TRIANGLE
      // =======================================================================
      final double sideBaseP = basePaper;
      final double sideLeftP = _dist(0, 0, xTop, yTop);
      final double sideRightP = _dist(basePaper, 0, xTop, yTop);

      final double angLDeg = _radToDeg(
        math.acos(((sideBaseP * sideBaseP + sideLeftP * sideLeftP - sideRightP * sideRightP) /
            (2 * sideBaseP * sideLeftP))
            .clamp(-1.0, 1.0)),
      );
      final double angRDeg = _radToDeg(
        math.acos(((sideBaseP * sideBaseP + sideRightP * sideRightP - sideLeftP * sideLeftP) /
            (2 * sideBaseP * sideRightP))
            .clamp(-1.0, 1.0)),
      );
      final double angTopDeg = 180.0 - angLDeg - angRDeg;

      final Map<String, String> finalAnswers = {
        'Sides (Paper cm)':
        '|$vL$vR|=${_fmt(sideBaseP)}, \\; |$vL$vTop|=${_fmt(sideLeftP)}, \\; |$vR$vTop|=${_fmt(sideRightP)}\\text{ cm}',
        'Interior Angles':
        '\\angle $vL=${_fmt(angLDeg, maxDec: 1)}^\\circ, \\; \\angle $vR=${_fmt(angRDeg, maxDec: 1)}^\\circ, \\; \\angle $vTop=${_fmt(angTopDeg, maxDec: 1)}^\\circ',
        'Angle Sum Check':
        '${_fmt(angLDeg, maxDec: 1)}^\\circ + ${_fmt(angRDeg, maxDec: 1)}^\\circ + ${_fmt(angTopDeg, maxDec: 1)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark',
      };
      if (scaled) {
        finalAnswers['Real Sides ($realUnit)'] =
        '|$vL$vR|=${_fmt(toReal(sideBaseP))}, \\; |$vL$vTop|=${_fmt(toReal(sideLeftP))}, \\; |$vR$vTop|=${_fmt(toReal(sideRightP))}\\text{ $realUnit}';
      }

      String followUpSummaryTex =
          '\\angle $vL + \\angle $vR + \\angle $vTop = 180^\\circ \\; \\checkmark';
      String card3Title = 'Apex ∠$vTop';
      String card3LaTeX = '\\mathbf{${_fmt(angTopDeg, maxDec: 1)}^\\circ}';

      // =======================================================================
      // OPTIONAL FOLLOW-UP CONSTRUCTIONS ON THE DRAWN TRIANGLE!
      // =======================================================================
      if (followUpMode == 1) {
        // 1. DROP PERPENDICULAR ALTITUDE FROM APEX vTop TO BASE vL-vR
        final double hPaper = yTop.abs();
        final double hReal = toReal(hPaper);
        final bool footOutside = xTop < 0 || xTop > basePaper;

        if (footOutside) {
          segs.add(
            TriGeomSegment(
              x1: math.min(0, xTop - 0.8),
              y1: 0,
              x2: math.max(basePaper, xTop + 0.8),
              y2: 0,
              stepIndex: stepNo,
              isDashed: true,
            ),
          );
        }

        final double span = math.max(hPaper * 0.45, 0.9);
        final double xC = xTop - span;
        final double xD = xTop + span;
        final double rBelow = span * 1.45;
        final double yQ = -math.sqrt(rBelow * rBelow - span * span);

        arcs.add(_arcThrough(cx: xTop, cy: yTop, tx: xC, ty: 0, stepIndex: stepNo, sweepDeg: 24));
        arcs.add(_arcThrough(cx: xTop, cy: yTop, tx: xD, ty: 0, stepIndex: stepNo, sweepDeg: 24));
        arcs.add(_arcThrough(cx: xC, cy: 0, tx: xTop, ty: yQ, stepIndex: stepNo, sweepDeg: 26));
        arcs.add(_arcThrough(cx: xD, cy: 0, tx: xTop, ty: yQ, stepIndex: stepNo, sweepDeg: 26));
        segs.add(
          TriGeomSegment(
            x1: xTop,
            y1: yTop,
            x2: xTop,
            y2: 0,
            stepIndex: stepNo,
            isFollowUpResult: true,
            midLabel: 'h = ${_fmt(hPaper)} cm',
          ),
        );
        segs.add(
          TriGeomSegment(
            x1: xTop,
            y1: 0,
            x2: xTop,
            y2: yQ,
            stepIndex: stepNo,
            isDashed: true,
          ),
        );
        pts.add(TriGeomPoint(x: xTop, y: 0, label: 'T', stepIndex: stepNo, labelDx: 12, labelDy: 14));
        rAngles.add(TriGeomRightAngle(vx: xTop, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(0.4, hPaper * 0.16), stepIndex: stepNo));
        pins.add(TriGeomCompassPin(x: xTop, y: yTop, pinLabel: 'Pin at $vTop (drop ⊥ to base)', stepIndex: stepNo));

        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: 'Compasses & Ruler',
            title: 'Step $stepNo (Follow-Up): Drop Perpendicular Height \$|$vTop T|\$ From \$$vTop\$ to Base \$$vL$vR\$',
            description:
            '• Plant pin at apex **\$$vTop\$**, swing an arc cutting base **\$$vL$vR\$**${footOutside ? ' (extended lightly)' : ''} at two symmetric points, then bisect those two marks below the line and join back to **\$$vTop\$** (meeting base at **\$T\$** at **\$90^\\circ\$**!).\n'
                '• **Measured Height (Paper):** **\$|$vTop T| = ${_fmt(hPaper)}\\text{ cm}\$**${scaled ? '\n• **Real Perpendicular Distance:** **\$${_fmt(hPaper)} \\div ${_fmt(scaleFactor)} = ${_fmt(hReal)}\\text{ $realUnit}\$**!' : '!'}',
            mathLinesLaTeX: [
              '\\text{Perpendicular Height } |$vTop T| = \\mathbf{${_fmt(hPaper)}\\text{ cm}}',
              if (scaled)
                '\\text{Real Height} = ${_fmt(hPaper)} \\div ${_fmt(scaleFactor)} = \\mathbf{${_fmt(hReal)}\\text{ $realUnit}}',
            ],
          ),
        );
        finalAnswers['Perpendicular Height |${vTop}T|'] = scaled
            ? '\\mathbf{${_fmt(hReal)}\\text{ ${_escTexText(realUnit)}}} \\; (${_fmt(hPaper)}\\text{ cm on paper})'
            : '\\mathbf{${_fmt(hPaper)}\\text{ cm}}';
        card3Title = 'Height |${vTop}T|';
        card3LaTeX = scaled
            ? '\\mathbf{${_fmt(hReal)}\\text{ ${_escTexText(realUnit)}}}'
            : '\\mathbf{${_fmt(hPaper)}\\text{ cm}}';
        followUpSummaryTex =
        '\\text{Height } |$vTop T| = \\mathbf{${scaled ? '${_fmt(hReal)}\\text{ ${_escTexText(realUnit)}}' : '${_fmt(hPaper)}\\text{ cm}'}}';
        stepNo++;
      } else if (followUpMode == 2) {
        // 2. BISECT LEFT BASE ANGLE ∠vL (Ex 11.3 #7!)
        final double halfDeg = angLDeg / 2.0;
        final double halfRad = _degToRad(halfDeg);
        final double rBis = math.min(sideBaseP, sideLeftP) * 0.36;
        final p1 = (x: rBis, y: 0.0);
        final p2 = (x: rBis * math.cos(_degToRad(angLDeg)), y: rBis * math.sin(_degToRad(angLDeg)));
        final cross = _circleCircleIntersect(p1.x, p1.y, rBis * 0.85, p2.x, p2.y, rBis * 0.85, pickUpper: true);

        // Intersect bisector ray from (0,0) with opposite side vR -> vTop
        final double dx = math.cos(halfRad);
        final double dy = math.sin(halfRad);
        final double sx = xTop - basePaper;
        final double sy = yTop;
        final double denom = dx * sy - dy * sx;
        final double tRay = denom.abs() > 1e-9 ? (basePaper * sy) / denom : sideBaseP * 0.7;
        final double ix = tRay * dx;
        final double iy = tRay * dy;

        arcs.add(TriGeomArc(cx: 0, cy: 0, radius: rBis, startAngleRad: -0.05, sweepAngleRad: _degToRad(angLDeg) + 0.1, stepIndex: stepNo));
        arcs.add(_arcThrough(cx: p1.x, cy: p1.y, tx: cross.x, ty: cross.y, stepIndex: stepNo, sweepDeg: 26));
        arcs.add(_arcThrough(cx: p2.x, cy: p2.y, tx: cross.x, ty: cross.y, stepIndex: stepNo, sweepDeg: 26));
        segs.add(TriGeomSegment(x1: 0, y1: 0, x2: ix, y2: iy, stepIndex: stepNo, isFollowUpResult: true, midLabel: '${_fmt(tRay)} cm'));
        pts.add(TriGeomPoint(x: ix, y: iy, label: 'D', stepIndex: stepNo, labelDx: 12, labelDy: -6));
        pins.add(TriGeomCompassPin(x: 0, y: 0, pinLabel: 'Pin at $vL (bisect ∠$vL)', stepIndex: stepNo));

        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: 'Compasses & Ruler',
            title: 'Step $stepNo (Follow-Up): Construct the Angle Bisector of \$\\angle $vL = ${_fmt(angLDeg, maxDec: 1)}^\\circ\$',
            description:
            '• Swing a small arc from **\$$vL\$** cutting both adjacent sides, then draw two equal intersecting arcs inside the triangle and draw ray **\$$vL D\$** to meet opposite side **\$$vR$vTop\$** at **\$D\$**.\n'
                '• Each bisected angle measures **exact \$${_fmt(halfDeg, maxDec: 1)}^\\circ\$** (and bisector length **\$|$vL D| \\approx ${_fmt(tRay)}\\text{ cm}\$**)!',
            mathLinesLaTeX: [
              '\\text{Each Half} = \\frac{${_fmt(angLDeg, maxDec: 1)}^\\circ}{2} = \\mathbf{${_fmt(halfDeg, maxDec: 1)}^\\circ}, \\quad |$vL D| \\approx ${_fmt(tRay)}\\text{ cm}',
            ],
          ),
        );
        finalAnswers['Bisected ∠$vL'] = '\\mathbf{${_fmt(halfDeg, maxDec: 1)}^\\circ} \\text{ each}';
        card3Title = 'Half ∠$vL';
        card3LaTeX = '\\mathbf{${_fmt(halfDeg, maxDec: 1)}^\\circ}';
        followUpSummaryTex = '\\text{Angle Bisector } $vL D \\text{ splits } \\angle $vL \\text{ into } \\mathbf{${_fmt(halfDeg, maxDec: 1)}^\\circ} \\text{ each}';
        stepNo++;
      } else if (followUpMode == 3) {
        // 3. LOCUS POINT O: Angle Bisector of ∠vL ∩ Perpendicular Bisector of Base vL-vR (Ex 11.2 #6!)
        final double halfDeg = angLDeg / 2.0;
        final double halfRad = _degToRad(halfDeg);
        final double midX = basePaper / 2.0;
        final double oy = midX * math.tan(halfRad);
        final double distOR = _dist(midX, oy, basePaper, 0);

        // Angle bisector arcs at vL
        final double rBis = math.min(sideBaseP, sideLeftP) * 0.34;
        final p1 = (x: rBis, y: 0.0);
        final p2 = (x: rBis * math.cos(_degToRad(angLDeg)), y: rBis * math.sin(_degToRad(angLDeg)));
        final crossBis = _circleCircleIntersect(p1.x, p1.y, rBis * 0.85, p2.x, p2.y, rBis * 0.85, pickUpper: true);
        arcs.add(TriGeomArc(cx: 0, cy: 0, radius: rBis, startAngleRad: -0.05, sweepAngleRad: _degToRad(angLDeg) + 0.1, stepIndex: stepNo));
        arcs.add(_arcThrough(cx: p1.x, cy: p1.y, tx: crossBis.x, ty: crossBis.y, stepIndex: stepNo, sweepDeg: 24));
        arcs.add(_arcThrough(cx: p2.x, cy: p2.y, tx: crossBis.x, ty: crossBis.y, stepIndex: stepNo, sweepDeg: 24));

        // Perpendicular bisector arcs of base vL-vR
        final double rPb = basePaper * 0.62;
        final double yPb = math.sqrt(rPb * rPb - midX * midX);
        arcs.add(_arcThrough(cx: 0, cy: 0, tx: midX, ty: yPb, stepIndex: stepNo, sweepDeg: 24));
        arcs.add(_arcThrough(cx: basePaper, cy: 0, tx: midX, ty: yPb, stepIndex: stepNo, sweepDeg: 24));
        arcs.add(_arcThrough(cx: 0, cy: 0, tx: midX, ty: -yPb * 0.75, stepIndex: stepNo, sweepDeg: 22));
        arcs.add(_arcThrough(cx: basePaper, cy: 0, tx: midX, ty: -yPb * 0.75, stepIndex: stepNo, sweepDeg: 22));

        // Draw both loci + highlight O and segment O-vR!
        segs.add(TriGeomSegment(x1: 0, y1: 0, x2: midX * 1.35, y2: oy * 1.35, stepIndex: stepNo, isDashed: true));
        segs.add(TriGeomSegment(x1: midX, y1: -yPb * 0.6, x2: midX, y2: math.max(yPb, oy + 0.8), stepIndex: stepNo, isDashed: true));
        segs.add(TriGeomSegment(x1: midX, y1: oy, x2: basePaper, y2: 0, stepIndex: stepNo, isFollowUpResult: true, midLabel: '|O$vR| ≈ ${_fmt(distOR)} cm'));
        pts.add(TriGeomPoint(x: midX, y: oy, label: 'O', stepIndex: stepNo, labelDx: -14, labelDy: -10));
        rAngles.add(TriGeomRightAngle(vx: midX, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.38, stepIndex: stepNo));

        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: 'Compasses & Ruler',
            title: 'Step $stepNo (Follow-Up Locus): Bisect \$\\angle $vL\$ & Construct Perp. Bisector of \$$vL$vR\$ → Point \$O\$!',
            description:
            '• Construct the **angle bisector** of **\$\\angle $vL\$** (\$${_fmt(halfDeg, maxDec: 1)}^\\circ\$) AND the **perpendicular bisector** of base **\$$vL$vR\$** (at midpoint \$${_fmt(midX)}\\text{ cm}\$).\n'
                '• Label their exact intersection point **\$O\$**, then lay your ruler from **\$O\$** to **\$$vR\$**: **\$|O$vR| \\approx ${_fmt(distOR)}\\text{ cm}\$** (and by symmetry **\$|O$vL| = |O$vR|\$** ✓)!',
            mathLinesLaTeX: [
              '\\text{Locus Intersection } O = (${_fmt(midX)}, \\; ${_fmt(oy)})',
              '\\therefore \\; \\mathbf{|O$vR| \\approx ${_fmt(distOR)}\\text{ cm}}',
            ],
          ),
        );
        finalAnswers['Distance |O$vR|'] = '\\mathbf{${_fmt(distOR)}\\text{ cm}}';
        card3Title = 'Distance |O$vR|';
        card3LaTeX = '\\mathbf{${_fmt(distOR)}\\text{ cm}}';
        followUpSummaryTex = '\\therefore \\; \\mathbf{|O$vR| \\approx ${_fmt(distOR)}\\text{ cm}}';
        stepNo++;
      } else if (followUpMode == 4) {
        // 4. WAEC Ex 11.2 #11: Drop ⊥ from vL to opposite side vTop-vR at Q, then draw QR ∥ Base meeting vL-vTop at S -> measure |S-vR|!
        final double vx = basePaper - xTop;
        final double vy = -yTop;
        final double vLenSq = vx * vx + vy * vy;
        final double tFoot = ((-xTop) * vx + (-yTop) * vy) / vLenSq;
        final double qx = xTop + tFoot * vx;
        final double qy = yTop + tFoot * vy;
        final double perpLen = _dist(0, 0, qx, qy);

        // Horizontal line y = qy parallel to base meets side vL-vTop at S!
        final double tS = yTop.abs() > 1e-9 ? (qy / yTop) : 0.5;
        final double sx = tS * xTop;
        final double sy = qy;
        final double scLen = _dist(sx, sy, basePaper, 0);

        segs.add(TriGeomSegment(x1: 0, y1: 0, x2: qx, y2: qy, stepIndex: stepNo, isDashed: true, midLabel: '⊥'));
        segs.add(TriGeomSegment(x1: sx - 0.3, y1: sy, x2: qx + 0.6, y2: qy, stepIndex: stepNo, isFollowUpResult: true, parallelChevron: true));
        segs.add(TriGeomSegment(x1: sx, y1: sy, x2: basePaper, y2: 0, stepIndex: stepNo, isFollowUpResult: true, midLabel: '|S$vR| ≈ ${_fmt(scLen)} cm'));
        pts.add(TriGeomPoint(x: qx, y: qy, label: 'Q', stepIndex: stepNo, labelDx: 12, labelDy: -10));
        pts.add(TriGeomPoint(x: sx, y: sy, label: 'S', stepIndex: stepNo, labelDx: -14, labelDy: -8));
        rAngles.add(TriGeomRightAngle(
          vx: qx,
          vy: qy,
          angle1Rad: math.atan2(-qy, -qx),
          angle2Rad: math.atan2(vy, vx),
          sizeWorld: 0.38,
          stepIndex: stepNo,
        ));

        steps.add(
          TriConstStep(
            stepNumber: stepNo,
            toolUsed: 'Compasses & Ruler',
            title: 'Step $stepNo (WAEC Follow-Up): Drop \$\\perp\$ From \$$vL\$ to \$$vTop$vR\$ at \$Q\$, Draw \$\\overline{QR} \\parallel \\overline{$vL$vR}\$ → Measure \$|S$vR|\$',
            description:
            '• Drop a perpendicular from **\$$vL\$** to opposite side **\$$vTop$vR\$** meeting it at **\$Q\$** (height **\$|$vL Q| \\approx ${_fmt(perpLen)}\\text{ cm}\$**).\n'
                '• Through **\$Q\$**, construct line **\$\\overline{QR}\$** parallel to base **\$\\overline{$vL$vR}\$** so it cuts side **\$$vL$vTop\$** at **\$S\$**.\n'
                '• Join **\$S\$** to **\$$vR\$** and measure with your ruler: **\$|S$vR| \\approx ${_fmt(scLen)}\\text{ cm}\$**!',
            mathLinesLaTeX: [
              '|$vL Q| \\approx ${_fmt(perpLen)}\\text{ cm} \\; (\\overline{$vL Q} \\perp \\overline{$vTop$vR})',
              '\\overline{QS} \\parallel \\overline{$vL$vR} \\implies \\mathbf{|S$vR| \\approx ${_fmt(scLen)}\\text{ cm}}',
            ],
          ),
        );
        finalAnswers['Perp. |${vL}Q|'] = '${_fmt(perpLen)}\\text{ cm}';
        finalAnswers['Measured |S$vR|'] = '\\mathbf{${_fmt(scLen)}\\text{ cm}}';
        card3Title = 'Length |S$vR|';
        card3LaTeX = '\\mathbf{${_fmt(scLen)}\\text{ cm}}';
        followUpSummaryTex = '\\therefore \\; \\mathbf{|S$vR| \\approx ${_fmt(scLen)}\\text{ cm}}';
        stepNo++;
      }

      final int totalSteps = stepNo - 1;
      final String modeBadgeTex = _escTexText(modeBadge);
      final List<String> fullWorkings = [
        '\\textbf{Construct } \\triangle $vL$vR$vTop \\; (\\text{$modeBadgeTex})',
        ...workings,
        for (final st in steps)
          '${st.stepNumber}. \\; ${_richTitleToLaTeX(st.title)}',
        '',
        '\\textbf{Verified Measurements: } |$vL$vR|=${_fmt(sideBaseP)}, \\; |$vL$vTop|=${_fmt(sideLeftP)}, \\; |$vR$vTop|=${_fmt(sideRightP)}\\text{ cm}',
        '\\angle $vL=${_fmt(angLDeg, maxDec: 1)}^\\circ, \\; \\angle $vR=${_fmt(angRDeg, maxDec: 1)}^\\circ, \\; \\angle $vTop=${_fmt(angTopDeg, maxDec: 1)}^\\circ \\; (\\text{Sum}=180^\\circ \\; \\checkmark)',
      ];

      return TriConstResult(
        triMode: triMode,
        finalAnswersLaTeX: finalAnswers,
        workingsLaTeX: fullWorkings,
        steps: steps,
        canvasData: TriConstCanvasData(
          totalSteps: totalSteps,
          points: pts,
          segments: segs,
          arcs: arcs,
          rightAngles: rAngles,
          compassPins: pins,
          headerLaTeX: '\\text{Construct } \\triangle $vL$vR$vTop \\; (\\text{$modeBadgeTex})',
          subHeaderLaTeX:
          '\\angle $vL=${_fmt(angLDeg, maxDec: 1)}^\\circ, \\; \\angle $vR=${_fmt(angRDeg, maxDec: 1)}^\\circ, \\; \\angle $vTop=${_fmt(angTopDeg, maxDec: 1)}^\\circ',
          card1Title: 'Base |$vL$vR|',
          card1LaTeX: '${_fmt(sideBaseP)}\\text{ cm}',
          card2Title: 'Other Sides',
          card2LaTeX: '${_fmt(sideLeftP)}, \\; ${_fmt(sideRightP)}\\text{ cm}',
          card3Title: card3Title,
          card3LaTeX: card3LaTeX,
          bottomSummaryLaTeX: followUpSummaryTex,
        ),
      );
    } catch (e) {
      return TriConstResult.error(
        triMode: triMode,
        message: e is FormatException
            ? e.message
            : 'Please check your triangle measurements and try again.',
      );
    }
  }

  // ===========================================================================
  // VISUAL IMPOSSIBLE-TRIANGLE PROOF BOARD (Ex 11.2 #4: 6 cm, 3 cm, 10 cm!)
  // Draws both compass arcs failing to touch each other with a visible red gap!
  // ===========================================================================
  static TriConstResult _buildImpossibleSssProof({
    required String vL,
    required String vR,
    required String vTop,
    required double sBase,
    required double sLeft,
    required double sRight,
    required String unit,
  }) {
    // Sort so the longest side sits on the base visually exposing the exact gap!
    final List<double> sorted = [sBase, sLeft, sRight]..sort();
    final double short1 = sorted[0];
    final double short2 = sorted[1];
    final double longest = sorted[2];
    final double gap = longest - (short1 + short2);

    final List<TriGeomPoint> pts = [
      TriGeomPoint(x: 0, y: 0, label: vL, stepIndex: 1, labelDx: -12, labelDy: 16, showTick: true),
      TriGeomPoint(x: longest, y: 0, label: vR, stepIndex: 1, labelDx: 12, labelDy: 16, showTick: true),
    ];
    final List<TriGeomSegment> segs = [
      TriGeomSegment(x1: 0, y1: 0, x2: longest, y2: 0, stepIndex: 1, isFinalTriangleSide: true, midLabel: 'Longest = ${_fmt(longest)} $unit'),
      if (gap > 1e-6)
        TriGeomSegment(
          x1: short2,
          y1: 0.25,
          x2: longest - short1,
          y2: 0.25,
          stepIndex: 2,
          isFollowUpResult: true,
          midLabel: 'GAP = ${_fmt(gap)} $unit!',
        ),
    ];
    final List<TriGeomArc> arcs = [
      TriGeomArc(cx: 0, cy: 0, radius: short2, startAngleRad: -0.1, sweepAngleRad: math.pi * 0.55, stepIndex: 2, isWarningArc: true),
      TriGeomArc(cx: longest, cy: 0, radius: short1, startAngleRad: math.pi * 0.45, sweepAngleRad: math.pi * 0.65, stepIndex: 2, isWarningArc: true),
    ];

    final String sumShortStr = _fmt(short1 + short2);
    return TriConstResult(
      triMode: 0,
      isImpossibleTriangle: true,
      finalAnswersLaTeX: {
        'Triangle Inequality': '${_fmt(short1)} + ${_fmt(short2)} = $sumShortStr \\le ${_fmt(longest)}',
        'Verdict': '\\mathbf{\\text{IMPOSSIBLE TRIANGLE } \\times}',
        'Missing Gap': gap > 0 ? '\\mathbf{${_fmt(gap)}\\text{ $unit short!}}' : '\\text{Flattens into a line!}',
      },
      workingsLaTeX: [
        '\\textbf{Triangle Inequality Check for Sides } ${_fmt(sBase)}, \\; ${_fmt(sLeft)}, \\; ${_fmt(sRight)}\\text{ $unit}',
        '\\text{Rule: Sum of the two shorter sides MUST be strictly greater than the longest side!}',
        '${_fmt(short1)} + ${_fmt(short2)} = \\mathbf{$sumShortStr} \\; \\le \\; \\mathbf{${_fmt(longest)}} \\quad (\\text{FAILS!})',
        '\\therefore \\; \\mathbf{\\text{No triangle can be constructed — the two compass arcs NEVER meet!}}',
      ],
      steps: [
        TriConstStep(
          stepNumber: 1,
          toolUsed: 'Triangle Inequality Test',
          title: 'Step 1: Test the Golden Triangle Inequality Rule!',
          description:
          '• **Golden Rule:** For ANY three sides to close into a triangle, the **sum of the two shorter sides** MUST be **strictly greater (`>`)** than the **longest side**!\n'
              '• Check your numbers: **\$${_fmt(short1)} + ${_fmt(short2)} = $sumShortStr\$**, which is **${gap > 0 ? 'LESS than' : 'EQUAL to'}** the longest side **\$${_fmt(longest)}\$**!',
          mathLinesLaTeX: ['${_fmt(short1)} + ${_fmt(short2)} = $sumShortStr \\le ${_fmt(longest)} \\; \\times'],
        ),
        TriConstStep(
          stepNumber: 2,
          toolUsed: 'Pair of Compasses (Visual Proof)',
          title: 'Step 2: See Why Both Compass Arcs Fail to Intersect on the Board Above!',
          description:
          '• Look at the red arcs above: swinging **\$${_fmt(short2)}\\text{ $unit}\$** from the left end and **\$${_fmt(short1)}\\text{ $unit}\$** from the right end leaves ${gap > 0 ? 'an empty **${_fmt(gap)} $unit gap** between them — they can NEVER cross!' : 'them touching flat right on the base line (zero height — just a flat straight line, NOT a triangle!)'}\n'
              '• **Exam Answer:** State *"The triangle CANNOT be constructed because \$${_fmt(short1)} + ${_fmt(short2)} \\le ${_fmt(longest)}\$ violates the Triangle Inequality!"*',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\text{Construction Impossible!}}'],
        ),
      ],
      canvasData: TriConstCanvasData(
        totalSteps: 2,
        isImpossibleTriangle: true,
        points: pts,
        segments: segs,
        arcs: arcs,
        headerLaTeX: '\\text{Triangle Inequality Guardrail: } ${_fmt(short1)} + ${_fmt(short2)} \\le ${_fmt(longest)}',
        subHeaderLaTeX: '\\text{Both compass arcs fall short — they NEVER intersect!}',
        card1Title: 'Two Shorter Sum',
        card1LaTeX: '$sumShortStr\\text{ $unit}',
        card2Title: 'Longest Side',
        card2LaTeX: '${_fmt(longest)}\\text{ $unit}',
        card3Title: 'Verdict',
        card3LaTeX: '\\mathbf{\\text{IMPOSSIBLE ×}}',
        bottomSummaryLaTeX: '\\text{Impossible Triangle: } ${_fmt(short1)} + ${_fmt(short2)} = $sumShortStr \\le ${_fmt(longest)}',
      ),
    );
  }
}