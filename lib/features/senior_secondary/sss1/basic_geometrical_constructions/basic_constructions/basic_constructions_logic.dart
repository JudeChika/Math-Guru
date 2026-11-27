import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'basic_constructions_models.dart';

class BasicConstructionsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC CONSTRUCTION PRESETS (No direct textbook page refs)
  // ===========================================================================
  static const List<BasicConstPreset> examPresets = [
    // Shape 0: Line Segments
    BasicConstPreset(
      chipLabel: "Line Segment: |PQ| = 4.7 cm",
      shapeType: 0,
      param1: "4.7",
      labels: "P,Q",
    ),
    BasicConstPreset(
      chipLabel: "Line Segment: |AB| = 8.0 cm",
      shapeType: 0,
      param1: "8",
      labels: "A,B",
    ),
    // Shape 1: Parallel Lines
    BasicConstPreset(
      chipLabel: "Parallel Lines (Transversal Copy): PQ ∥ AB on CE",
      shapeType: 1,
      subMode: "transversal",
      param1: "60",
      labels: "A,B",
    ),
    BasicConstPreset(
      chipLabel: "Parallel Lines (Fixed Gap): |MN| = 6 cm, 2.5 cm Apart",
      shapeType: 1,
      subMode: "distance",
      param1: "6",
      param2: "2.5",
      labels: "P,Q",
    ),
    // Shape 2: Perpendicular Lines (All 3 Variants)
    BasicConstPreset(
      chipLabel: "Perpendicular Bisector: |AB| = 6.0 cm (Exact Midpoint)",
      shapeType: 2,
      subMode: "bisector",
      param1: "6",
      labels: "A,B",
    ),
    BasicConstPreset(
      chipLabel: "Perpendicular From Point Outside: P is 1.5 cm Above 2 cm Mark on 3 cm Line",
      shapeType: 2,
      subMode: "outside",
      param1: "3",
      param2: "2",
      param3: "1.5",
      labels: "A,B",
    ),
    BasicConstPreset(
      chipLabel: "Perpendicular At Point On Line: |XY| = 8 cm, N at 3.5 cm, |ZN| = 6 cm",
      shapeType: 2,
      subMode: "on_line",
      param1: "8",
      param2: "3.5",
      param3: "6",
      labels: "X,Y",
    ),
    // Shape 3: Angle Bisector
    BasicConstPreset(
      chipLabel: "Bisect Angle: ∠ABC = 60° (→ 30° & 30°)",
      shapeType: 3,
      param1: "60",
      labels: "A,B,C",
    ),
    BasicConstPreset(
      chipLabel: "Bisect Obtuse Angle: ∠ABC = 105° (→ 52.5° each)",
      shapeType: 3,
      param1: "105",
      labels: "A,B,C",
    ),
    // Shape 4: Copy Equivalent Angle
    BasicConstPreset(
      chipLabel: "Copy Angle: Transfer 95° Without a Protractor",
      shapeType: 4,
      param1: "95",
    ),
    // Shape 5: Special & Compound Angles (Ruler & Compass ONLY!)
    BasicConstPreset(
      chipLabel: "Special Angle: 60° (Equilateral Arc)",
      shapeType: 5,
      param1: "60",
    ),
    BasicConstPreset(
      chipLabel: "Special Angle: 30° (Bisect 60°)",
      shapeType: 5,
      param1: "30",
    ),
    BasicConstPreset(
      chipLabel: "Special Angle: 15° (Bisect 60° → 30° → 15°)",
      shapeType: 5,
      param1: "15",
    ),
    BasicConstPreset(
      chipLabel: "Special Angle: 90° (Perpendicular at P)",
      shapeType: 5,
      param1: "90",
    ),
    BasicConstPreset(
      chipLabel: "Special Angle: 45° (Bisect 90°)",
      shapeType: 5,
      param1: "45",
    ),
    BasicConstPreset(
      chipLabel: "Special Angle: 22.5° (22½° = Bisect 45°)",
      shapeType: 5,
      param1: "22.5",
    ),
    BasicConstPreset(
      chipLabel: "Compound Angle: 75° (Bisect 60°–90°)",
      shapeType: 5,
      param1: "75",
    ),
    BasicConstPreset(
      chipLabel: "Compound Angle: 105° (Bisect 90°–120°)",
      shapeType: 5,
      param1: "105",
    ),
    BasicConstPreset(
      chipLabel: "Compound Angle: 120° (Two 60° Steps)",
      shapeType: 5,
      param1: "120",
    ),
    BasicConstPreset(
      chipLabel: "Compound Angle: 135° (180° − 45°)",
      shapeType: 5,
      param1: "135",
    ),
    BasicConstPreset(
      chipLabel: "Compound Angle: 150° (180° − 30°)",
      shapeType: 5,
      param1: "150",
    ),
    BasicConstPreset(
      chipLabel: "Compound Angle: 165° (180° − 15°)",
      shapeType: 5,
      param1: "165",
    ),
  ];

  static const List<double> supportedSpecialAngles = [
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

  static double _degToRad(double deg) => deg * math.pi / 180.0;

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

  /// Converts a step title or recipe containing inline `$...$` LaTeX and plain
  /// text (including `&`, `°`, `→`, `∠`, `⊥`, `∥`, `½`, `−`, `÷`) into valid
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

  static double _parsePositive(String raw, {required String fieldName}) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(',', '').trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a positive number for $fieldName.');
    }
    final double? v = double.tryParse(s);
    if (v == null || v <= 0) {
      throw FormatException('$fieldName must be a positive number greater than 0.');
    }
    return v;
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

  /// Exact Euclidean circle-circle intersection (returns upper or lower point cleanly).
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
    final double hSq = math.max(0.0, r1 * r1 - a * a);
    final double h = math.sqrt(hSq);
    final double mx = x1 + a * dx / d;
    final double my = y1 + a * dy / d;

    final double ax = mx - h * dy / d;
    final double ay = my + h * dx / d;
    final double bx = mx + h * dy / d;
    final double by = my - h * dx / d;

    if (pickUpper) {
      return (ay > by || ((ay - by).abs() < 1e-6 && ax >= bx))
          ? (x: ax, y: ay)
          : (x: bx, y: by);
    } else {
      return (ay < by || ((ay - by).abs() < 1e-6 && ax <= bx))
          ? (x: ax, y: ay)
          : (x: bx, y: by);
    }
  }

  /// Creates a crisp short compass arc centered at (cx, cy) sweeping smoothly through (tx, ty).
  static GeomArc _arcThrough({
    required double cx,
    required double cy,
    required double tx,
    required double ty,
    required int stepIndex,
    double sweepDeg = 32.0,
    String label = '',
  }) {
    final double r = math.sqrt((tx - cx) * (tx - cx) + (ty - cy) * (ty - cy));
    final double ang = math.atan2(ty - cy, tx - cx);
    final double sw = _degToRad(sweepDeg);
    return GeomArc(
      cx: cx,
      cy: cy,
      radius: r,
      startAngleRad: ang - sw / 2,
      sweepAngleRad: sw,
      stepIndex: stepIndex,
      label: label,
    );
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static BasicConstResult solve({
    required int shapeType,
    String subMode = '',
    String param1 = '',
    String param2 = '',
    String param3 = '',
    String labels = 'A,B',
  }) {
    try {
      switch (shapeType) {
        case 0:
          return _solveLineSegment(param1, labels);
        case 1:
          return subMode == 'distance'
              ? _solveParallelFixedDistance(param1, param2, labels)
              : _solveParallelTransversal(param1, labels);
        case 2:
          if (subMode == 'outside') {
            return _solvePerpFromOutside(param1, param2, param3, labels);
          } else if (subMode == 'on_line') {
            return _solvePerpAtPointOnLine(param1, param2, param3, labels);
          }
          return _solvePerpBisector(param1, labels);
        case 3:
          return _solveAngleBisector(param1, labels);
        case 4:
          return _solveCopyAngle(param1);
        default:
          return _solveSpecialAngle(param1);
      }
    } catch (e) {
      return BasicConstResult.error(
        shapeType: shapeType,
        message: e is FormatException
            ? e.message
            : 'Please check your construction measurements and try again.',
      );
    }
  }

  // ===========================================================================
  // SHAPE 0: LINE SEGMENT |PQ| = L cm (Example 1, Ex 11.1 #1, #7, Ex 11.3 #1)
  // ===========================================================================
  static BasicConstResult _solveLineSegment(String lenRaw, String labelsRaw) {
    final double len = _parsePositive(lenRaw, fieldName: 'Segment Length (cm)');
    if (len > 30) {
      throw const FormatException(
        'Please enter a notebook-friendly length up to 30 cm (e.g. 4.7 cm).',
      );
    }
    final List<String> lbls = _parseLabels(labelsRaw, ['P', 'Q']);
    final String p = lbls[0];
    final String q = lbls[1];
    final String lStr = _fmt(len);
    final double rayExtra = math.max(1.5, len * 0.28);

    final List<GeomPoint> pts = [
      GeomPoint(x: 0, y: 0, label: p, stepIndex: 2, labelDy: 16, showTick: true),
      GeomPoint(x: len, y: 0, label: q, stepIndex: 4, labelDy: 16),
    ];

    final List<GeomSegment> segs = [
      GeomSegment(
        x1: -rayExtra * 0.4,
        y1: 0,
        x2: len + rayExtra,
        y2: 0,
        stepIndex: 1,
        isGuideline: true,
        arrowEnd: true,
      ),
      GeomSegment(
        x1: 0,
        y1: 0,
        x2: len,
        y2: 0,
        stepIndex: 5,
        isFinalResult: true,
        midLabel: '$lStr cm',
      ),
    ];

    final List<GeomArc> arcs = [
      _arcThrough(
        cx: 0,
        cy: 0,
        tx: len,
        ty: 0,
        stepIndex: 4,
        sweepDeg: 34,
      ),
    ];

    final List<GeomCompassPin> pins = [
      GeomCompassPin(
        x: 0,
        y: 0,
        pinLabel: 'Pin at $p (r = $lStr cm)',
        stepIndex: 4,
      ),
    ];

    final List<BasicConstStep> steps = [
      BasicConstStep(
        stepNumber: 1,
        toolUsed: 'Ruler & Sharp Pencil',
        title: 'Step 1: Draw a Faint Straight Guideline Longer Than \$$lStr\\text{ cm}\$',
        description:
        '• Place your ruler flat on your paper and draw a light, straight horizontal line longer than **$lStr cm** (about **${_fmt(len + 2)} cm**).\n'
            '• **Why draw it longer first?** In geometrical constructions, we NEVER stop drawing at a ruler dot — we draw a longer ray and cut off the exact length with a compass arc!',
        mathLinesLaTeX: ['\\text{Draw guideline ray longer than } $lStr\\text{ cm}'],
      ),
      BasicConstStep(
        stepNumber: 2,
        toolUsed: 'Sharp Pencil',
        title: 'Step 2: Mark & Label the Starting Point \$$p\$',
        description:
        '• Near the left side of your guideline, make a tiny, neat vertical cross-tick and label it **\$$p\$**.',
        mathLinesLaTeX: ['\\text{Mark point } \\mathbf{$p} \\text{ on the line}'],
      ),
      BasicConstStep(
        stepNumber: 3,
        toolUsed: 'Ruler & Pair of Compasses',
        title: 'Step 3: Open Your Pair of Compasses to Exactly \$$lStr\\text{ cm}\$',
        description:
        '• Lay your ruler flat. Place the **sharp metal pin** strictly on the **\$0.0\\text{ cm}\$** mark (NOT the plastic edge of the ruler!).\n'
            '• Carefully stretch the pencil leg until the pencil tip rests right on the **\$$lStr\\text{ cm}\$** mark.\n'
            '• **Watch Out!** Hold the compass ONLY by its top hinge so the legs do not slip!',
        mathLinesLaTeX: ['\\text{Set compass radius } r = \\mathbf{$lStr\\text{ cm}}'],
      ),
      BasicConstStep(
        stepNumber: 4,
        toolUsed: 'Pair of Compasses',
        title: 'Step 4: Plant Pin at \$$p\$ & Swing an Arc to Cut the Line at \$$q\$',
        description:
        '• Plant the metal pin firmly on point **\$$p\$**.\n'
            '• Swing a clean, light arc across your guideline. Mark the exact intersection point as **\$$q\$**!\n'
            '• **WAEC Rule:** NEVER erase your compass arc — examiners award method marks for visible construction arcs!',
        mathLinesLaTeX: ['\\text{Centre } $p, \\; r = $lStr\\text{ cm} \\implies \\text{arc cuts line at } \\mathbf{$q}'],
      ),
      BasicConstStep(
        stepNumber: 5,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 5: Thicken the Required Line Segment \$\\overline{$p$q} = $lStr\\text{ cm}\$',
        description:
        '• Darken the straight segment strictly between **\$$p\$** and **\$$q\$** so the final answer stands out clearly from the faint guideline.\n'
            '• **Double-Check:** Lay your ruler from **$p\$** to **$q\$** — it measures **exact $lStr cm** (`✓`)!',
        mathLinesLaTeX: ['\\therefore \\; \\mathbf{|\\overline{$p$q}| = $lStr\\text{ cm}}'],
      ),
    ];

    return BasicConstResult(
      shapeType: 0,
      finalAnswersLaTeX: {
        'Constructed Segment': '\\mathbf{\\overline{$p$q}}',
        'Exact Length': '\\mathbf{$lStr\\text{ cm}}',
        'Tools Used': '\\text{Ruler \\& Pair of Compasses}',
      },
      workingsLaTeX: [
        '\\textbf{Construction Protocol: Line Segment } |\\overline{$p$q}| = $lStr\\text{ cm}',
        '1. \\; \\text{Draw a straight guideline ray longer than } $lStr\\text{ cm}.',
        '2. \\; \\text{Mark starting point } $p \\text{ on the line.}',
        '3. \\; \\text{Set compasses to radius } r = $lStr\\text{ cm using a ruler.}',
        '4. \\; \\text{With centre } $p, \\text{ draw an arc cutting the line at } $q.',
        '5. \\; \\text{Darken } \\mathbf{\\overline{$p$q} = $lStr\\text{ cm}} \\text{ (keep arc visible!).}',
      ],
      steps: steps,
      canvasData: BasicConstCanvasData(
        totalSteps: 5,
        points: pts,
        segments: segs,
        arcs: arcs,
        compassPins: pins,
        headerLaTeX: '\\text{Construct Line Segment: } |\\overline{$p$q}| = $lStr\\text{ cm}',
        subHeaderLaTeX: '\\text{Step-by-step compass transfer (keep arc visible!)}',
        card1Title: 'Segment',
        card1LaTeX: '\\overline{$p$q}',
        card2Title: 'Compass Radius',
        card2LaTeX: 'r = $lStr\\text{ cm}',
        card3Title: 'Verified Length',
        card3LaTeX: '\\mathbf{$lStr\\text{ cm}}',
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{|\\overline{$p$q}| = $lStr\\text{ cm}}',
      ),
    );
  }

  // ===========================================================================
  // SHAPE 1A: PARALLEL LINES VIA TRANSVERSAL ANGLE COPY (Example 2, Fig. 11.2)
  // ===========================================================================
  static BasicConstResult _solveParallelTransversal(
      String angleRaw,
      String labelsRaw,
      ) {
    final double angDeg =
    angleRaw.trim().isEmpty ? 60.0 : _parsePositive(angleRaw, fieldName: 'Transversal Angle');
    if (angDeg < 25 || angDeg > 140) {
      throw const FormatException('Choose a transversal angle between 25° and 140° (e.g. 60°).');
    }

    final double rad = _degToRad(angDeg);
    final String angStr = _fmt(angDeg);

    // Transversal CE along y = 0: C at (1.5, 0), D at (5.5, 0), E at (8.0, 0)
    const double cx = 1.5;
    const double dx = 5.5;
    const double rArc = 1.45;

    final double mx = cx + rArc * math.cos(rad);
    final double my = rArc * math.sin(rad);
    final double nx = cx + rArc;
    const double ny = 0.0;

    final double chordW = math.sqrt((mx - nx) * (mx - nx) + (my - ny) * (my - ny));
    final double kx = dx + rArc;
    const double ky = 0.0;
    final double lx = dx + rArc * math.cos(rad);
    final double ly = rArc * math.sin(rad);

    // Line AB through C at angle rad, and parallel line PQ through D at angle rad
    final double cCos = math.cos(rad);
    final double cSin = math.sin(rad);

    final List<GeomPoint> pts = [
      const GeomPoint(x: cx, y: 0, label: 'C', stepIndex: 1, labelDy: 16),
      GeomPoint(x: cx + 2.8 * cCos, y: 2.8 * cSin, label: 'B', stepIndex: 1, labelDx: 12),
      GeomPoint(x: cx - 1.2 * cCos, y: -1.2 * cSin, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 6),
      const GeomPoint(x: dx, y: 0, label: 'D', stepIndex: 2, labelDy: 16),
      const GeomPoint(x: 8.2, y: 0, label: 'E', stepIndex: 1, labelDy: 16),
      GeomPoint(x: mx, y: my, label: 'M', stepIndex: 3, labelDx: -14, labelDy: -8),
      GeomPoint(x: nx, y: ny, label: 'N', stepIndex: 3, labelDy: 16),
      GeomPoint(x: kx, y: ky, label: 'K', stepIndex: 4, labelDy: 16),
      GeomPoint(x: lx, y: ly, label: 'L', stepIndex: 5, labelDx: 14, labelDy: -8),
      GeomPoint(x: dx + 2.8 * cCos, y: 2.8 * cSin, label: 'Q', stepIndex: 6, labelDx: 12),
      GeomPoint(x: dx - 1.2 * cCos, y: -1.2 * cSin, label: 'P', stepIndex: 6, labelDx: -14, labelDy: 6),
    ];

    final List<GeomSegment> segs = [
      // Transversal CE
      const GeomSegment(x1: 0.0, y1: 0, x2: 8.4, y2: 0, stepIndex: 1, isGuideline: true),
      // Given line AB
      GeomSegment(
        x1: cx - 1.3 * cCos,
        y1: -1.3 * cSin,
        x2: cx + 2.9 * cCos,
        y2: 2.9 * cSin,
        stepIndex: 1,
        parallelChevron: true,
      ),
      // Final parallel line PQ through D and L
      GeomSegment(
        x1: dx - 1.3 * cCos,
        y1: -1.3 * cSin,
        x2: dx + 2.9 * cCos,
        y2: 2.9 * cSin,
        stepIndex: 6,
        isFinalResult: true,
        parallelChevron: true,
      ),
    ];

    final List<GeomArc> arcs = [
      // Step 3: Arc at C cutting CB at M and CE at N
      GeomArc(
        cx: cx,
        cy: 0,
        radius: rArc,
        startAngleRad: -0.15,
        sweepAngleRad: rad + 0.30,
        stepIndex: 3,
      ),
      // Step 4: Identical arc at D cutting DE at K
      GeomArc(
        cx: dx,
        cy: 0,
        radius: rArc,
        startAngleRad: -0.15,
        sweepAngleRad: rad + 0.30,
        stepIndex: 4,
      ),
      // Step 5: Chord transfer arc from K cutting at L
      _arcThrough(cx: kx, cy: ky, tx: lx, ty: ly, stepIndex: 5, sweepDeg: 36),
    ];

    final List<GeomCompassPin> pins = [
      const GeomCompassPin(x: cx, y: 0, pinLabel: 'Pin at C (any convenient r)', stepIndex: 3),
      const GeomCompassPin(x: dx, y: 0, pinLabel: 'Pin at D (SAME radius r!)', stepIndex: 4),
      GeomCompassPin(
        x: kx,
        y: ky,
        pinLabel: 'Pin at K (radius = chord |MN| = ${_fmt(chordW)} cm)',
        stepIndex: 5,
      ),
    ];

    final List<BasicConstStep> steps = [
      BasicConstStep(
        stepNumber: 1,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 1: Draw the Transversal Line \$\\overline{CE}\$ and Given Line \$\\overline{AB}\$',
        description:
        '• Draw the horizontal transversal line **\$\\overline{CE}\$** and the given slanted line **\$\\overline{AB}\$** crossing it at point **\$C\$** (forming angle **\$\\angle BCD = $angStr^\\circ\$**).',
        mathLinesLaTeX: ['\\text{Given: } \\overline{AB} \\text{ crosses transversal } \\overline{CE} \\text{ at } C'],
      ),
      const BasicConstStep(
        stepNumber: 2,
        toolUsed: 'Sharp Pencil',
        title: 'Step 2: Mark Point \$D\$ on the Transversal Where the Parallel Line Will Pass',
        description:
        '• Mark point **\$D\$** along **\$\\overline{CE}\$** where we want our new parallel line **\$\\overline{PQ}\$** to cross.',
        mathLinesLaTeX: ['\\text{Target: Construct } \\overline{PQ} \\text{ through } D \\text{ with } \\overline{PQ} \\parallel \\overline{AB}'],
      ),
      const BasicConstStep(
        stepNumber: 3,
        toolUsed: 'Pair of Compasses',
        title: 'Step 3: Swing a Reference Arc From Centre \$C\$',
        description:
        '• Plant the compass pin at **\$C\$** with any comfortable radius (about 1.5 cm) and swing an arc cutting **\$\\overline{CB}\$** at **\$M\$** and **\$\\overline{CE}\$** at **\$N\$**.',
        mathLinesLaTeX: ['\\text{Centre } C \\implies \\text{arc cuts } \\overline{CB} \\text{ at } M \\text{ and } \\overline{CE} \\text{ at } N'],
      ),
      const BasicConstStep(
        stepNumber: 4,
        toolUsed: 'Pair of Compasses (DO NOT CHANGE WIDTH!)',
        title: 'Step 4: Move Pin to \$D\$ & Swing an IDENTICAL Arc',
        description:
        '• **Watch Out!** Keeping the **EXACT SAME radius** as in Step 3, plant the pin at **\$D\$** and swing a matching arc cutting **\$\\overline{DE}\$** at **\$K\$**.',
        mathLinesLaTeX: ['\\text{Centre } D, \\text{ same radius} \\implies \\text{arc cuts } \\overline{DE} \\text{ at } K'],
      ),
      BasicConstStep(
        stepNumber: 5,
        toolUsed: 'Pair of Compasses',
        title: 'Step 5: Copy the Exact Chord Width \$|MN|\$ From \$K\$ to Locate \$L\$',
        description:
        '• Place the metal pin on **\$N\$** and adjust the pencil tip so it touches **\$M\$** — your compass now holds the exact mouth-width of angle **\$\\angle BCD\$**!\n'
            '• Without changing this width, move the pin to **\$K\$** and swing a small crossing arc to cut the Step 4 arc at **\$L\$**.',
        mathLinesLaTeX: ['|KL| = |MN| \\implies \\triangle DKL \\cong \\triangle CNM \\; (\\text{SSS})'],
      ),
      BasicConstStep(
        stepNumber: 6,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 6: Draw Line \$\\overline{PQ}\$ Through \$D\$ and \$L\$ — Proving \$\\overline{PQ} \\parallel \\overline{AB}\$',
        description:
        '• Line up your ruler through **\$D\$** and **\$L\$** and draw **\$\\overline{PQ}\$** cleanly with matching parallel arrows (**>**) on both lines!\n'
            '• **Why It Works:** Because corresponding angles are equal (**\$\\angle QDE = \\angle BCD = $angStr^\\circ\$**), the two lines NEVER meet and are **100% parallel**!',
        mathLinesLaTeX: [
          '\\angle QDE = \\angle BCD = $angStr^\\circ \\; (\\text{Corresponding Angles Equal})',
          '\\therefore \\; \\mathbf{\\overline{PQ} \\parallel \\overline{AB}}',
        ],
      ),
    ];

    return BasicConstResult(
      shapeType: 1,
      finalAnswersLaTeX: {
        'Constructed Relation': '\\mathbf{\\overline{PQ} \\parallel \\overline{AB}}',
        'Geometric Proof': '\\angle QDE = \\angle BCD = $angStr^\\circ',
        'Method': '\\text{Corresponding-Angle Copy}',
      },
      workingsLaTeX: [
        '\\textbf{Construct } \\overline{PQ} \\parallel \\overline{AB} \\textbf{ on Transversal } \\overline{CE}',
        '1. \\; \\text{Draw transversal } \\overline{CE} \\text{ and given line } \\overline{AB} \\text{ meeting at } C.',
        '2. \\; \\text{With centre } C, \\text{ draw an arc cutting } \\overline{CB} \\text{ at } M \\text{ and } \\overline{CE} \\text{ at } N.',
        '3. \\; \\text{With the same radius and centre } D, \\text{ draw an arc cutting } \\overline{DE} \\text{ at } K.',
        '4. \\; \\text{Set compass width to chord } |MN|; \\text{ from } K, \\text{ cut the arc at } L.',
        '5. \\; \\text{Draw } \\overline{PQ} \\text{ through } D \\text{ and } L. \\; \\angle QDE = \\angle BCD \\implies \\mathbf{\\overline{PQ} \\parallel \\overline{AB}}.',
      ],
      steps: steps,
      canvasData: BasicConstCanvasData(
        totalSteps: 6,
        points: pts,
        segments: segs,
        arcs: arcs,
        compassPins: pins,
        headerLaTeX: '\\text{Parallel Lines via Transversal: } \\overline{PQ} \\parallel \\overline{AB}',
        subHeaderLaTeX: '\\text{Equal corresponding angles } (\\angle QDE = \\angle BCD = $angStr^\\circ)',
        card1Title: 'Base Angle',
        card1LaTeX: '\\angle BCD = $angStr^\\circ',
        card2Title: 'Copied Angle',
        card2LaTeX: '\\angle QDE = $angStr^\\circ',
        card3Title: 'Result',
        card3LaTeX: '\\mathbf{\\overline{PQ} \\parallel \\overline{AB}}',
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\overline{PQ} \\parallel \\overline{AB}} \\; (\\text{Corresponding Angles Equal})',
      ),
    );
  }

  // ===========================================================================
  // SHAPE 1B: PARALLEL LINE AT FIXED DISTANCE d cm APART (Ex 11.1 #2c, Ex 11.3 #2)
  // ===========================================================================
  static BasicConstResult _solveParallelFixedDistance(
      String lenRaw,
      String gapRaw,
      String labelsRaw,
      ) {
    final double len =
    lenRaw.trim().isEmpty ? 6.0 : _parsePositive(lenRaw, fieldName: 'Line Length (cm)');
    final double gap =
    gapRaw.trim().isEmpty ? 2.5 : _parsePositive(gapRaw, fieldName: 'Parallel Distance (cm)');
    if (len > 25 || gap > 15) {
      throw const FormatException('Please keep length ≤ 25 cm and distance apart ≤ 15 cm.');
    }

    final List<String> lbls = _parseLabels(labelsRaw, ['P', 'Q']);
    final String p = lbls[0];
    final String q = lbls[1];
    final String lStr = _fmt(len);
    final String gStr = _fmt(gap);

    // Base line XY from x = 0 to x = len. Erect two perpendiculars at xA and xB!
    final double xA = len * 0.16;
    final double xB = len * 0.84;
    final double rSmall = math.min(len * 0.12, 0.85);
    final double rCross = rSmall * 1.45;
    final double yCross = math.sqrt(rCross * rCross - rSmall * rSmall);
    final double topY = math.max(gap + 0.8, yCross + 0.5);

    final List<GeomPoint> pts = [
      GeomPoint(x: 0, y: 0, label: 'X', stepIndex: 1, labelDy: 16, showTick: true),
      GeomPoint(x: len, y: 0, label: 'Y', stepIndex: 1, labelDy: 16, showTick: true),
      GeomPoint(x: xA, y: 0, label: 'A', stepIndex: 2, labelDy: 16),
      GeomPoint(x: xB, y: 0, label: 'B', stepIndex: 2, labelDy: 16),
      GeomPoint(x: xA, y: gap, label: p, stepIndex: 4, labelDx: -14, labelDy: -10),
      GeomPoint(x: xB, y: gap, label: q, stepIndex: 4, labelDx: 14, labelDy: -10),
    ];

    final List<GeomSegment> segs = [
      GeomSegment(
        x1: -0.6,
        y1: 0,
        x2: len + 0.6,
        y2: 0,
        stepIndex: 1,
        parallelChevron: true,
        midLabel: '$lStr cm',
      ),
      // Perpendicular at A
      GeomSegment(
        x1: xA,
        y1: 0,
        x2: xA,
        y2: topY,
        stepIndex: 3,
        isDashed: true,
        midLabel: '$gStr cm',
      ),
      // Perpendicular at B
      GeomSegment(
        x1: xB,
        y1: 0,
        x2: xB,
        y2: topY,
        stepIndex: 3,
        isDashed: true,
      ),
      // Final parallel line PQ (length len, centered symmetrically)
      GeomSegment(
        x1: 0,
        y1: gap,
        x2: len,
        y2: gap,
        stepIndex: 5,
        isFinalResult: true,
        parallelChevron: true,
      ),
    ];

    final List<GeomArc> arcs = [
      // Semicircle ticks at A & B (Step 2)
      GeomArc(cx: xA, cy: 0, radius: rSmall, startAngleRad: -0.15, sweepAngleRad: math.pi + 0.3, stepIndex: 2),
      GeomArc(cx: xB, cy: 0, radius: rSmall, startAngleRad: -0.15, sweepAngleRad: math.pi + 0.3, stepIndex: 2),
      // 90° crossing arcs above A & B (Step 3)
      _arcThrough(cx: xA - rSmall, cy: 0, tx: xA, ty: yCross, stepIndex: 3, sweepDeg: 28),
      _arcThrough(cx: xA + rSmall, cy: 0, tx: xA, ty: yCross, stepIndex: 3, sweepDeg: 28),
      _arcThrough(cx: xB - rSmall, cy: 0, tx: xB, ty: yCross, stepIndex: 3, sweepDeg: 28),
      _arcThrough(cx: xB + rSmall, cy: 0, tx: xB, ty: yCross, stepIndex: 3, sweepDeg: 28),
      // Cut off exact height gap = d cm on both perpendiculars (Step 4)
      _arcThrough(cx: xA, cy: 0, tx: xA, ty: gap, stepIndex: 4, sweepDeg: 32),
      _arcThrough(cx: xB, cy: 0, tx: xB, ty: gap, stepIndex: 4, sweepDeg: 32),
    ];

    final List<GeomRightAngle> rAngles = [
      GeomRightAngle(vx: xA, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(0.4, gap * 0.2), stepIndex: 3),
      GeomRightAngle(vx: xB, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(0.4, gap * 0.2), stepIndex: 3),
    ];

    final List<GeomCompassPin> pins = [
      GeomCompassPin(x: xA, y: 0, pinLabel: 'Pin at A & B (90° arcs)', stepIndex: 2),
      GeomCompassPin(x: xA, y: 0, pinLabel: 'Pin at A & B (r = $gStr cm)', stepIndex: 4),
    ];

    final List<BasicConstStep> steps = [
      BasicConstStep(
        stepNumber: 1,
        toolUsed: 'Ruler & Compasses',
        title: 'Step 1: Draw the Base Line \$\\overline{XY} = $lStr\\text{ cm}\$',
        description:
        '• Draw a neat horizontal base line **\$\\overline{XY}\$** of length **$lStr cm**.',
        mathLinesLaTeX: ['|\\overline{XY}| = $lStr\\text{ cm}'],
      ),
      const BasicConstStep(
        stepNumber: 2,
        toolUsed: 'Pair of Compasses',
        title: 'Step 2: Pick Two Spaced Points \$A\$ & \$B\$ on \$\\overline{XY}\$ and Swing Small Semicircles',
        description:
        '• Mark two well-spaced points **\$A\$** and **\$B\$** on **\$\\overline{XY}\$**.\n'
            '• **Why TWO points?** Two points separated far apart guarantee your parallel line stays perfectly level (zero tilting!).\n'
            '• Swing a small semicircle around **\$A\$** and another around **\$B\$**.',
        mathLinesLaTeX: ['\\text{Prepare } 90^\\circ \\text{ perpendiculars at both } A \\text{ and } B'],
      ),
      const BasicConstStep(
        stepNumber: 3,
        toolUsed: 'Compasses & Ruler',
        title: 'Step 3: Erect Perpendiculars (\$90^\\circ\$) Upward at \$A\$ and \$B\$',
        description:
        '• From the two edges of each semicircle, swing equal crossing arcs above **\$A\$** and above **\$B\$**.\n'
            '• Draw straight dashed vertical lines upward through both intersections — both meet **\$\\overline{XY}\$** at exactly **\$90^\\circ\$**!',
        mathLinesLaTeX: ['\\text{Perpendiculars erected at } A \\text{ and } B \\; (90^\\circ)'],
      ),
      BasicConstStep(
        stepNumber: 4,
        toolUsed: 'Ruler & Pair of Compasses',
        title: 'Step 4: Measure Exact Gap \$$gStr\\text{ cm}\$ Up Both Perpendiculars',
        description:
        '• Open your compasses on your ruler to **exact radius \$r = $gStr\\text{ cm}\$**.\n'
            '• Plant the pin at **\$A\$** and cut its vertical line at **\$$p\$**; move the pin to **\$B\$** and cut its vertical line at **\$$q\$**!',
        mathLinesLaTeX: ['|$p A| = |$q B| = \\mathbf{$gStr\\text{ cm}}'],
      ),
      BasicConstStep(
        stepNumber: 5,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 5: Join \$$p\$ and \$$q\$ With a Ruler to Complete the Parallel Line!',
        description:
        '• Draw a bold straight line passing straight through **\$$p\$** and **\$$q\$** (extending to length **$lStr cm** if required) and add matching parallel arrows (**>**).\n'
            '• **Why It Works:** Because the perpendicular distance stays **exact $gStr cm** at every point, **\$\\overline{$p$q} \\parallel \\overline{XY}\$**!',
        mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\overline{$p$q} \\parallel \\overline{XY}} \\quad (\\text{distance apart} = $gStr\\text{ cm})'],
      ),
    ];

    return BasicConstResult(
      shapeType: 1,
      finalAnswersLaTeX: {
        'Constructed Relation': '\\mathbf{\\overline{$p$q} \\parallel \\overline{XY}}',
        'Constant Distance': '\\mathbf{$gStr\\text{ cm}}',
        'Base Length': '$lStr\\text{ cm}',
      },
      workingsLaTeX: [
        '\\textbf{Construct } \\overline{$p$q} \\parallel \\overline{XY} \\textbf{ at Distance } $gStr\\text{ cm} \\textbf{ Apart}',
        '1. \\; \\text{Draw base line } \\overline{XY} = $lStr\\text{ cm and mark two points } A, B \\text{ on it.}',
        '2. \\; \\text{Construct } 90^\\circ \\text{ perpendiculars upward at } A \\text{ and } B.',
        '3. \\; \\text{Set compasses to } $gStr\\text{ cm and mark } $p \\text{ on perp. } A \\text{ and } $q \\text{ on perp. } B.',
        '4. \\; \\text{Join } $p \\text{ to } $q \\implies \\mathbf{\\overline{$p$q} \\parallel \\overline{XY}} \\text{ everywhere } $gStr\\text{ cm apart.}',
      ],
      steps: steps,
      canvasData: BasicConstCanvasData(
        totalSteps: 5,
        points: pts,
        segments: segs,
        arcs: arcs,
        rightAngles: rAngles,
        compassPins: pins,
        headerLaTeX: '\\text{Parallel Line at Fixed Distance: } \\overline{$p$q} \\parallel \\overline{XY} \\; ($gStr\\text{ cm})',
        subHeaderLaTeX: '\\text{Two equal } 90^\\circ \\text{ heights guarantee constant gap } $gStr\\text{ cm}!',
        card1Title: 'Base Line',
        card1LaTeX: '$lStr\\text{ cm}',
        card2Title: 'Gap Apart',
        card2LaTeX: '\\mathbf{$gStr\\text{ cm}}',
        card3Title: 'Result',
        card3LaTeX: '\\mathbf{\\overline{$p$q} \\parallel \\overline{XY}}',
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\overline{$p$q} \\parallel \\overline{XY}} \\; ($gStr\\text{ cm apart})',
      ),
    );
  }

  // ===========================================================================
  // SHAPE 2A: PERPENDICULAR BISECTOR OF SEGMENT AB (Figs. 11.9–11.10, Ex 11.1 #2b)
  // ===========================================================================
  static BasicConstResult _solvePerpBisector(String lenRaw, String labelsRaw) {
    final double len = _parsePositive(lenRaw, fieldName: 'Segment Length (cm)');
    if (len > 25) {
      throw const FormatException('Please enter a segment length up to 25 cm (e.g. 6 cm or 3.5 cm).');
    }
    final List<String> lbls = _parseLabels(labelsRaw, ['A', 'B']);
    final String a = lbls[0];
    final String b = lbls[1];
    final double half = len / 2.0;
    final double r = len * 0.72; // STRICTLY > half!
    final double yInt = math.sqrt(r * r - half * half);

    final String lStr = _fmt(len);
    final String halfStr = _fmt(half);
    final String rStr = _fmt(r, maxDec: 1);

    final List<GeomPoint> pts = [
      GeomPoint(x: 0, y: 0, label: a, stepIndex: 1, labelDx: -14, labelDy: 6, showTick: true),
      GeomPoint(x: len, y: 0, label: b, stepIndex: 1, labelDx: 14, labelDy: 6, showTick: true),
      GeomPoint(x: half, y: yInt, label: 'P', stepIndex: 3, labelDy: -16),
      GeomPoint(x: half, y: -yInt, label: 'Q', stepIndex: 3, labelDy: 16),
      GeomPoint(x: half, y: 0, label: 'R', stepIndex: 4, labelDx: -14, labelDy: 14),
    ];

    final List<GeomSegment> segs = [
      GeomSegment(x1: 0, y1: 0, x2: len, y2: 0, stepIndex: 1, midLabel: '$lStr cm'),
      GeomSegment(
        x1: half,
        y1: -yInt - 0.5,
        x2: half,
        y2: yInt + 0.5,
        stepIndex: 4,
        isFinalResult: true,
      ),
    ];

    final List<GeomArc> arcs = [
      // Step 2: Arcs from A above & below
      _arcThrough(cx: 0, cy: 0, tx: half, ty: yInt, stepIndex: 2, sweepDeg: 32),
      _arcThrough(cx: 0, cy: 0, tx: half, ty: -yInt, stepIndex: 2, sweepDeg: 32),
      // Step 3: Arcs from B above & below (SAME radius r!)
      _arcThrough(cx: len, cy: 0, tx: half, ty: yInt, stepIndex: 3, sweepDeg: 32),
      _arcThrough(cx: len, cy: 0, tx: half, ty: -yInt, stepIndex: 3, sweepDeg: 32),
    ];

    final List<GeomRightAngle> rAngles = [
      GeomRightAngle(
        vx: half,
        vy: 0,
        angle1Rad: 0,
        angle2Rad: math.pi / 2,
        sizeWorld: math.min(0.45, len * 0.1),
        stepIndex: 4,
      ),
    ];

    final List<GeomCompassPin> pins = [
      GeomCompassPin(x: 0, y: 0, pinLabel: 'Pin at $a (r ≈ $rStr cm > ½$a$b)', stepIndex: 2),
      GeomCompassPin(x: len, y: 0, pinLabel: 'Pin at $b (SAME radius r!)', stepIndex: 3),
    ];

    final List<BasicConstStep> steps = [
      BasicConstStep(
        stepNumber: 1,
        toolUsed: 'Ruler & Compasses',
        title: 'Step 1: Construct the Given Line Segment \$\\overline{$a$b} = $lStr\\text{ cm}\$',
        description:
        '• Draw the straight line segment **\$\\overline{$a$b} = $lStr\\text{ cm}\$** cleanly with endpoints **\$$a\$** and **\$$b\$**.',
        mathLinesLaTeX: ['|\\overline{$a$b}| = $lStr\\text{ cm}'],
      ),
      BasicConstStep(
        stepNumber: 2,
        toolUsed: 'Pair of Compasses',
        title: 'Step 2: Open Compasses MORE Than Half of \$$a$b\$ & Swing Arcs From \$$a\$',
        description:
        '• **CRITICAL RULE (Why More Than Half?):** Half of $lStr cm is **$halfStr cm**. You **MUST** open your compasses to **MORE than $halfStr cm** (e.g. about **$rStr cm**) — if you open less than half, the arcs from $a and $b will NEVER touch each other!\n'
            '• Plant the metal pin at **\$$a\$** and swing one arc **above** and one arc **below** line **\$$a$b\$**.',
        mathLinesLaTeX: ['r \\approx $rStr\\text{ cm} > \\frac{1}{2}|$a$b| = $halfStr\\text{ cm}'],
      ),
      BasicConstStep(
        stepNumber: 3,
        toolUsed: 'Pair of Compasses (DO NOT CHANGE WIDTH!)',
        title: 'Step 3: Move Pin to \$$b\$ (Same Radius!) & Cross Both Arcs at \$P\$ and \$Q\$',
        description:
        '• Keeping the **EXACT SAME compass width**, plant the pin firmly at **\$$b\$**.\n'
            '• Swing an arc above and an arc below line **\$$a$b\$** to cross the Step 2 arcs cleanly at **\$P\$** (top) and **\$Q\$** (bottom)!',
        mathLinesLaTeX: ['\\text{Same radius } r \\implies |{$a}P| = |{$b}P| \\text{ and } |{$a}Q| = |{$b}Q|'],
      ),
      BasicConstStep(
        stepNumber: 4,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 4: Join \$P\$ to \$Q\$ — Exact Perpendicular Bisector Cutting at Midpoint \$R\$!',
        description:
        '• Place your ruler carefully along **\$P\$** and **\$Q\$** and draw the straight line **\$\\overline{PQ}\$** cutting **\$$a$b\$** at **\$R\$**.\n'
            '• **4 Proven Properties (Memorise for WAEC!):**\n'
            '  1. **Exact Midpoint:** \$|$a R| = |R $b| = $halfStr\\text{ cm}\$\n'
            '  2. **Right Angles:** \$\\angle PR$a = \\angle PR$b = 90^\\circ\$\n'
            '  3. **Equal Distances Above:** \$|$a P| = |$b P|\$\n'
            '  4. **Equal Distances Below:** \$|$a Q| = |$b Q|\$',
        mathLinesLaTeX: [
          '|$a R| = |R $b| = \\mathbf{$halfStr\\text{ cm}}',
          '\\angle PR$a = \\angle PR$b = \\mathbf{90^\\circ}',
        ],
      ),
    ];

    return BasicConstResult(
      shapeType: 2,
      finalAnswersLaTeX: {
        'Bisector Line': '\\mathbf{\\overline{PQ} \\perp \\overline{$a$b}}',
        'Each Half': '|$a R| = |R $b| = \\mathbf{$halfStr\\text{ cm}}',
        'Angle Formed': '\\mathbf{90^\\circ}',
      },
      workingsLaTeX: [
        '\\textbf{Perpendicular Bisector of } \\overline{$a$b} = $lStr\\text{ cm}',
        '1. \\; \\text{Draw } \\overline{$a$b} = $lStr\\text{ cm.}',
        '2. \\; \\text{Open compasses to } r > \\frac{1}{2}|$a$b| \\; (r \\approx $rStr\\text{ cm} > $halfStr\\text{ cm}).',
        '3. \\; \\text{From centres } $a \\text{ and } $b, \\text{ draw equal arcs intersecting above at } P \\text{ and below at } Q.',
        '4. \\; \\text{Join } PQ \\text{ meeting } $a$b \\text{ at } R: \\; |$a R| = |R $b| = $halfStr\\text{ cm and } \\angle PR$a = 90^\\circ.',
      ],
      steps: steps,
      canvasData: BasicConstCanvasData(
        totalSteps: 4,
        points: pts,
        segments: segs,
        arcs: arcs,
        rightAngles: rAngles,
        compassPins: pins,
        headerLaTeX: '\\text{Perpendicular Bisector of } \\overline{$a$b} = $lStr\\text{ cm}',
        subHeaderLaTeX: '\\text{Midpoint } R \\text{ splits } $a$b \\text{ into } $halfStr\\text{ cm} + $halfStr\\text{ cm at } 90^\\circ',
        card1Title: 'Total Length',
        card1LaTeX: '$lStr\\text{ cm}',
        card2Title: 'Each Half',
        card2LaTeX: '\\mathbf{$halfStr\\text{ cm}}',
        card3Title: 'Angle at R',
        card3LaTeX: '\\mathbf{90^\\circ}',
        bottomSummaryLaTeX: '\\therefore \\; \\overline{PQ} \\perp \\overline{$a$b} \\text{ and } |$a R| = |R $b| = \\mathbf{$halfStr\\text{ cm}}',
      ),
    );
  }

  // ===========================================================================
  // SHAPE 2B: PERPENDICULAR FROM A POINT P OUTSIDE LINE AB (Figs. 11.3–11.5, Ex 11.3 #3)
  // ===========================================================================
  static BasicConstResult _solvePerpFromOutside(
      String baseRaw,
      String xPosRaw,
      String heightRaw,
      String labelsRaw,
      ) {
    final double base =
    baseRaw.trim().isEmpty ? 6.0 : _parsePositive(baseRaw, fieldName: 'Base Length (cm)');
    final double xp = xPosRaw.trim().isEmpty
        ? base / 2.0
        : _parsePositive(xPosRaw, fieldName: 'Horizontal Position of P (cm)');
    final double hp = heightRaw.trim().isEmpty
        ? 2.0
        : _parsePositive(heightRaw, fieldName: 'Height of P Above Line (cm)');

    final List<String> lbls = _parseLabels(labelsRaw, ['A', 'B']);
    final String a = lbls[0];
    final String b = lbls[1];

    // Step 2: Radius from P that cuts line y = 0 symmetrically at C and D!
    final double halfSpan = math.max(base * 0.24, hp * 0.72);
    final double r1 = math.sqrt(hp * hp + halfSpan * halfSpan);
    final double xC = xp - halfSpan;
    final double xD = xp + halfSpan;

    // Step 3 & 4: Arcs from C and D below line y = 0 intersecting at Q
    final double r2 = halfSpan * 1.45; // strictly > halfSpan!
    final double yQ = -math.sqrt(r2 * r2 - halfSpan * halfSpan);

    final double lineLeft = math.min(0.0, xC - 0.6);
    final double lineRight = math.max(base, xD + 0.6);

    final List<GeomPoint> pts = [
      GeomPoint(x: 0, y: 0, label: a, stepIndex: 1, labelDy: 16, showTick: true),
      GeomPoint(x: base, y: 0, label: b, stepIndex: 1, labelDy: 16, showTick: true),
      GeomPoint(x: xp, y: hp, label: 'P', stepIndex: 1, labelDy: -16),
      GeomPoint(x: xC, y: 0, label: 'C', stepIndex: 2, labelDx: -10, labelDy: 16),
      GeomPoint(x: xD, y: 0, label: 'D', stepIndex: 2, labelDx: 10, labelDy: 16),
      GeomPoint(x: xp, y: yQ, label: 'Q', stepIndex: 4, labelDy: 16),
      GeomPoint(x: xp, y: 0, label: 'T', stepIndex: 5, labelDx: 14, labelDy: 14),
    ];

    final List<GeomSegment> segs = [
      GeomSegment(x1: lineLeft, y1: 0, x2: lineRight, y2: 0, stepIndex: 1),
      GeomSegment(
        x1: xp,
        y1: hp + 0.35,
        x2: xp,
        y2: yQ - 0.35,
        stepIndex: 5,
        isFinalResult: true,
        midLabel: '${_fmt(hp)} cm',
      ),
    ];

    final List<GeomArc> arcs = [
      _arcThrough(cx: xp, cy: hp, tx: xC, ty: 0, stepIndex: 2, sweepDeg: 28),
      _arcThrough(cx: xp, cy: hp, tx: xD, ty: 0, stepIndex: 2, sweepDeg: 28),
      _arcThrough(cx: xC, cy: 0, tx: xp, ty: yQ, stepIndex: 3, sweepDeg: 32),
      _arcThrough(cx: xD, cy: 0, tx: xp, ty: yQ, stepIndex: 4, sweepDeg: 32),
    ];

    final List<GeomRightAngle> rAngles = [
      GeomRightAngle(
        vx: xp,
        vy: 0,
        angle1Rad: 0,
        angle2Rad: math.pi / 2,
        sizeWorld: math.min(0.4, hp * 0.22),
        stepIndex: 5,
      ),
    ];

    final List<GeomCompassPin> pins = [
      GeomCompassPin(x: xp, y: hp, pinLabel: 'Pin at P (r ≈ ${_fmt(r1, maxDec: 1)} cm)', stepIndex: 2),
      GeomCompassPin(x: xC, y: 0, pinLabel: 'Pin at C (r > ½|CD|)', stepIndex: 3),
      GeomCompassPin(x: xD, y: 0, pinLabel: 'Pin at D (SAME radius!)', stepIndex: 4),
    ];

    final List<BasicConstStep> steps = [
      BasicConstStep(
        stepNumber: 1,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 1: Draw Line \$\\overline{$a$b}\$ and Mark External Point \$P\$ Above It',
        description:
        '• Draw line **\$\\overline{$a$b} = ${_fmt(base)}\\text{ cm}\$** (extending lightly if needed) and mark point **\$P\$** at **${_fmt(hp)} cm** above the **${_fmt(xp)} cm** mark.',
        mathLinesLaTeX: ['\\text{Given: Line } \\overline{$a$b} \\text{ and external point } P \\text{ at height } ${_fmt(hp)}\\text{ cm}'],
      ),
      BasicConstStep(
        stepNumber: 2,
        toolUsed: 'Pair of Compasses',
        title: 'Step 2: Plant Pin at \$P\$ & Swing an Arc Cutting Line \$$a$b\$ at TWO Points (\$C\$ & \$D\$)',
        description:
        '• Open your compasses slightly wider than the height of **\$P\$** above the line (about **${_fmt(r1, maxDec: 1)} cm**).\n'
            '• Plant the pin firmly on **\$P\$** and swing arcs across line **\$$a$b\$** to cut it at two symmetric points **\$C\$** and **\$D\$** (so **\$|PC| = |PD|\$**!).',
        mathLinesLaTeX: ['|PC| = |PD| \\approx ${_fmt(r1, maxDec: 1)}\\text{ cm}'],
      ),
      BasicConstStep(
        stepNumber: 3,
        toolUsed: 'Pair of Compasses',
        title: 'Step 3: With Centre \$C\$ & Radius \$> \\frac{1}{2}|CD|\$, Swing an Arc Below the Line',
        description:
        '• Open your compasses strictly **more than half** of **\$|CD|\$** (about **${_fmt(r2, maxDec: 1)} cm**).\n'
            '• Plant the pin at **\$C\$** and swing a clear arc **below** line **\$$a$b\$**.',
        mathLinesLaTeX: ['\\text{Centre } C, \\; r_2 > \\frac{1}{2}|CD| \\implies \\text{arc below } \\overline{$a$b}'],
      ),
      const BasicConstStep(
        stepNumber: 4,
        toolUsed: 'Pair of Compasses (SAME WIDTH!)',
        title: 'Step 4: Move Pin to \$D\$ (Same Radius!) & Cross the Arc at \$Q\$',
        description:
        '• Keeping the **EXACT SAME radius** from Step 3, plant the pin at **\$D\$** and swing an arc below line **\$AB\$** to intersect the Step 3 arc cleanly at **\$Q\$**!',
        mathLinesLaTeX: ['\\text{Centre } D, \\text{ same } r_2 \\implies \\text{arcs intersect at } \\mathbf{Q}'],
      ),
      BasicConstStep(
        stepNumber: 5,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 5: Join \$P\$ to \$Q\$ — Dropped Perpendicular Meets \$$a$b\$ at \$T\$ (\$90^\\circ\$)!',
        description:
        '• Lay your ruler through **\$P\$** and **\$Q\$** and draw the straight perpendicular line meeting **\$$a$b\$** at foot **\$T\$**.\n'
            '• **Why It Works:** Because \$|PC| = |PD|\$ and \$|QC| = |QD|\$, line **\$PQ\$** is the exact perpendicular bisector of **\$CD\$**, guaranteeing **\$\\angle PT$b = 90^\\circ\$**!',
        mathLinesLaTeX: [
          '\\therefore \\; \\mathbf{\\overline{PQ} \\perp \\overline{$a$b}} \\quad \\text{at foot } T \\; (|PT| = ${_fmt(hp)}\\text{ cm})',
        ],
      ),
    ];

    return BasicConstResult(
      shapeType: 2,
      finalAnswersLaTeX: {
        'Perpendicular Line': '\\mathbf{\\overline{PQ} \\perp \\overline{$a$b}}',
        'Perpendicular Height': '|PT| = \\mathbf{${_fmt(hp)}\\text{ cm}}',
        'Angle at Foot T': '\\mathbf{90^\\circ}',
      },
      workingsLaTeX: [
        '\\textbf{Drop Perpendicular From External Point } P \\textbf{ to } \\overline{$a$b}',
        '1. \\; \\text{With centre } P, \\text{ swing an arc cutting } \\overline{$a$b} \\text{ at } C \\text{ and } D.',
        '2. \\; \\text{With centres } C \\text{ and } D \\text{ (same radius } > \\frac{1}{2}|CD|\\text{), draw arcs intersecting below at } Q.',
        '3. \\; \\text{Join } P \\text{ to } Q \\text{ cutting } \\overline{$a$b} \\text{ at } T \\implies \\mathbf{\\overline{PT} \\perp \\overline{$a$b}} \\; (90^\\circ).',
      ],
      steps: steps,
      canvasData: BasicConstCanvasData(
        totalSteps: 5,
        points: pts,
        segments: segs,
        arcs: arcs,
        rightAngles: rAngles,
        compassPins: pins,
        headerLaTeX: '\\text{Perpendicular From External Point } P \\text{ to } \\overline{$a$b}',
        subHeaderLaTeX: '\\text{Perpendicular height } |PT| = ${_fmt(hp)}\\text{ cm at } 90^\\circ',
        card1Title: 'Base Line',
        card1LaTeX: '${_fmt(base)}\\text{ cm}',
        card2Title: 'Height |PT|',
        card2LaTeX: '\\mathbf{${_fmt(hp)}\\text{ cm}}',
        card3Title: 'Angle at T',
        card3LaTeX: '\\mathbf{90^\\circ}',
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\overline{PQ} \\perp \\overline{$a$b}} \\; (\\angle PT$b = 90^\\circ)',
      ),
    );
  }

  // ===========================================================================
  // SHAPE 2C: PERPENDICULAR AT POINT T ON LINE AB (Figs. 11.6–11.8, Ex 11.1 #2a, #8a-b, Ex 11.2 #10)
  // ===========================================================================
  static BasicConstResult _solvePerpAtPointOnLine(
      String baseRaw,
      String posRaw,
      String perpHeightRaw,
      String labelsRaw,
      ) {
    final double base =
    baseRaw.trim().isEmpty ? 7.0 : _parsePositive(baseRaw, fieldName: 'Base Length (cm)');
    final double xT = posRaw.trim().isEmpty
        ? base / 2.0
        : _parsePositive(posRaw, fieldName: 'Position of Point on Line (cm)');
    if (xT >= base) {
      throw FormatException(
        'The point on the line (${_fmt(xT)} cm) must sit inside the base length (${_fmt(base)} cm)!',
      );
    }
    final bool hasTargetHeight = perpHeightRaw.trim().isNotEmpty;
    final double hTarget = hasTargetHeight
        ? _parsePositive(perpHeightRaw, fieldName: 'Perpendicular Height (cm)')
        : math.max(3.0, base * 0.55);

    final List<String> lbls = _parseLabels(labelsRaw, ['X', 'Y']);
    final String a = lbls[0];
    final String b = lbls[1];

    // Step 2: Equal arcs on both sides of T cutting at C and D
    final double rSmall = math.min(math.min(xT, base - xT) * 0.72, base * 0.22);
    final double xC = xT - rSmall;
    final double xD = xT + rSmall;
    // Step 3 & 4: Crossing arcs above T at Q
    final double rCross = rSmall * 1.55;
    final double yQ = math.sqrt(rCross * rCross - rSmall * rSmall);
    final double topY = math.max(hTarget, yQ) + 0.5;

    final List<GeomPoint> pts = [
      GeomPoint(x: 0, y: 0, label: a, stepIndex: 1, labelDy: 16, showTick: true),
      GeomPoint(x: base, y: 0, label: b, stepIndex: 1, labelDy: 16, showTick: true),
      GeomPoint(x: xT, y: 0, label: 'N', stepIndex: 1, labelDy: 16),
      GeomPoint(x: xC, y: 0, label: 'C', stepIndex: 2, labelDx: -8, labelDy: 16),
      GeomPoint(x: xD, y: 0, label: 'D', stepIndex: 2, labelDx: 8, labelDy: 16),
      GeomPoint(x: xT, y: yQ, label: 'Q', stepIndex: 4, labelDx: 14, labelDy: -8),
      if (hasTargetHeight)
        GeomPoint(x: xT, y: hTarget, label: 'Z', stepIndex: 6, labelDx: 14, labelDy: -10),
    ];

    final List<GeomSegment> segs = [
      GeomSegment(x1: -0.4, y1: 0, x2: base + 0.4, y2: 0, stepIndex: 1, midLabel: '${_fmt(base)} cm'),
      GeomSegment(
        x1: xT,
        y1: 0,
        x2: xT,
        y2: topY,
        stepIndex: 5,
        isDashed: hasTargetHeight,
        isFinalResult: !hasTargetHeight,
      ),
      if (hasTargetHeight)
        GeomSegment(
          x1: xT,
          y1: 0,
          x2: xT,
          y2: hTarget,
          stepIndex: 6,
          isFinalResult: true,
          midLabel: '${_fmt(hTarget)} cm',
        ),
    ];

    final List<GeomArc> arcs = [
      _arcThrough(cx: xT, cy: 0, tx: xC, ty: 0, stepIndex: 2, sweepDeg: 36),
      _arcThrough(cx: xT, cy: 0, tx: xD, ty: 0, stepIndex: 2, sweepDeg: 36),
      _arcThrough(cx: xC, cy: 0, tx: xT, ty: yQ, stepIndex: 3, sweepDeg: 30),
      _arcThrough(cx: xD, cy: 0, tx: xT, ty: yQ, stepIndex: 4, sweepDeg: 30),
      if (hasTargetHeight)
        _arcThrough(cx: xT, cy: 0, tx: xT, ty: hTarget, stepIndex: 6, sweepDeg: 32),
    ];

    final List<GeomRightAngle> rAngles = [
      GeomRightAngle(
        vx: xT,
        vy: 0,
        angle1Rad: 0,
        angle2Rad: math.pi / 2,
        sizeWorld: math.min(0.45, rSmall * 0.45),
        stepIndex: 5,
      ),
    ];

    final List<GeomCompassPin> pins = [
      GeomCompassPin(x: xT, y: 0, pinLabel: 'Pin at N (equal cuts C & D)', stepIndex: 2),
      GeomCompassPin(x: xC, y: 0, pinLabel: 'Pin at C (r > |CN|)', stepIndex: 3),
      GeomCompassPin(x: xD, y: 0, pinLabel: 'Pin at D (SAME radius!)', stepIndex: 4),
      if (hasTargetHeight)
        GeomCompassPin(x: xT, y: 0, pinLabel: 'Pin at N (cut height ${_fmt(hTarget)} cm)', stepIndex: 6),
    ];

    final int totalSteps = hasTargetHeight ? 6 : 5;
    final List<BasicConstStep> steps = [
      BasicConstStep(
        stepNumber: 1,
        toolUsed: 'Ruler & Compasses',
        title: 'Step 1: Draw \$\\overline{$a$b} = ${_fmt(base)}\\text{ cm}\$ & Mark Point \$N\$ at \$${_fmt(xT)}\\text{ cm}\$ From \$$a\$',
        description:
        '• Construct segment **\$\\overline{$a$b} = ${_fmt(base)}\\text{ cm}\$** and measure **${_fmt(xT)} cm** from **\$$a\$** to mark point **\$N\$**.',
        mathLinesLaTeX: ['|$a$b| = ${_fmt(base)}\\text{ cm}, \\qquad |$a N| = ${_fmt(xT)}\\text{ cm}'],
      ),
      BasicConstStep(
        stepNumber: 2,
        toolUsed: 'Pair of Compasses',
        title: 'Step 2: Plant Pin at \$N\$ & Cut Equal Marks \$C\$ and \$D\$ on Both Sides',
        description:
        '• Choose a small radius (smaller than the shorter side **${_fmt(math.min(xT, base - xT))} cm**, e.g. **${_fmt(rSmall, maxDec: 1)} cm**).\n'
            '• Plant the pin at **\$N\$** and swing arcs cutting line **\$$a$b\$** to the left at **\$C\$** and to the right at **\$D\$** — now **\$N\$** is the EXACT midpoint of **\$CD\$**!',
        mathLinesLaTeX: ['|CN| = |ND| \\approx ${_fmt(rSmall, maxDec: 1)}\\text{ cm}'],
      ),
      const BasicConstStep(
        stepNumber: 3,
        toolUsed: 'Pair of Compasses',
        title: 'Step 3: Open Compasses Wider & Swing an Arc Above \$N\$ From Centre \$C\$',
        description:
        '• Stretch your compasses wider than **\$|CN|\$** (strictly more than half of **\$CD\$**!).\n'
            '• Plant the pin at **\$C\$** and swing a neat arc directly above **\$N\$**.',
        mathLinesLaTeX: ['\\text{Centre } C, \\; r_2 > |CN| \\implies \\text{arc above } N'],
      ),
      const BasicConstStep(
        stepNumber: 4,
        toolUsed: 'Pair of Compasses (SAME WIDTH!)',
        title: 'Step 4: Move Pin to \$D\$ (Same Radius!) & Cross the First Arc at \$Q\$',
        description:
        '• Keeping the **EXACT SAME radius**, plant the pin at **\$D\$** and swing an arc to cross the Step 3 arc cleanly at **\$Q\$**!',
        mathLinesLaTeX: ['\\text{Centre } D, \\text{ same } r_2 \\implies \\text{arcs cross at } \\mathbf{Q}'],
      ),
      BasicConstStep(
        stepNumber: 5,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 5: Draw the Perpendicular Line Through \$N\$ and \$Q\$ (\$90^\\circ\$)',
        description:
        '• Line up your ruler through **\$N\$** and **\$Q\$** and draw the perpendicular ray upward — it meets **\$\\overline{$a$b}\$** at **exact \$90^\\circ\$**!',
        mathLinesLaTeX: ['\\overline{NQ} \\perp \\overline{$a$b} \\quad (\\angle QN$b = 90^\\circ)'],
      ),
      if (hasTargetHeight)
        BasicConstStep(
          stepNumber: 6,
          toolUsed: 'Ruler & Compasses',
          title: 'Step 6: Cut Off Exact Height \$|ZN| = ${_fmt(hTarget)}\\text{ cm}\$ Along the Perpendicular',
          description:
          '• Open your compasses to **exact ${_fmt(hTarget)} cm** on your ruler.\n'
              '• Plant the pin at **\$N\$** and swing an arc across the perpendicular ray to mark exact endpoint **\$Z\$**, then darken **\$\\overline{ZN}\$**!',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{|ZN| = ${_fmt(hTarget)}\\text{ cm}} \\text{ and } \\mathbf{\\overline{ZN} \\perp \\overline{$a$b}}'],
        ),
    ];

    return BasicConstResult(
      shapeType: 2,
      finalAnswersLaTeX: {
        'Perpendicular': hasTargetHeight
            ? '\\mathbf{\\overline{ZN} \\perp \\overline{$a$b}}'
            : '\\mathbf{\\overline{NQ} \\perp \\overline{$a$b}}',
        'Point Position': '|$a N| = ${_fmt(xT)}\\text{ cm}',
        if (hasTargetHeight) 'Exact Height': '|ZN| = \\mathbf{${_fmt(hTarget)}\\text{ cm}}',
        'Angle at N': '\\mathbf{90^\\circ}',
      },
      workingsLaTeX: [
        '\\textbf{Construct Perpendicular at Point } N \\textbf{ on } \\overline{$a$b} = ${_fmt(base)}\\text{ cm}',
        '1. \\; \\text{Draw } \\overline{$a$b} = ${_fmt(base)}\\text{ cm and mark } N \\text{ at } ${_fmt(xT)}\\text{ cm from } $a.',
        '2. \\; \\text{With centre } N, \\text{ cut equal arcs on both sides at } C \\text{ and } D.',
        '3. \\; \\text{With centres } C \\text{ and } D \\; (r > |CN|), \\text{ draw arcs intersecting at } Q.',
        '4. \\; \\text{Draw perpendicular ray through } N \\text{ and } Q \\; (90^\\circ).',
        if (hasTargetHeight)
          '5. \\; \\text{From centre } N \\text{ with } r = ${_fmt(hTarget)}\\text{ cm, cut ray at } Z \\implies \\mathbf{|ZN| = ${_fmt(hTarget)}\\text{ cm}}.',
      ],
      steps: steps,
      canvasData: BasicConstCanvasData(
        totalSteps: totalSteps,
        points: pts,
        segments: segs,
        arcs: arcs,
        rightAngles: rAngles,
        compassPins: pins,
        headerLaTeX: '\\text{Perpendicular at Point } N \\text{ on } \\overline{$a$b}',
        subHeaderLaTeX: hasTargetHeight
            ? '|ZN| = ${_fmt(hTarget)}\\text{ cm} \\perp \\overline{$a$b} \\text{ at } |$a N| = ${_fmt(xT)}\\text{ cm}'
            : '\\overline{NQ} \\perp \\overline{$a$b} \\text{ at } 90^\\circ',
        card1Title: 'Base |$a$b|',
        card1LaTeX: '${_fmt(base)}\\text{ cm}',
        card2Title: 'Point N',
        card2LaTeX: '${_fmt(xT)}\\text{ cm}',
        card3Title: hasTargetHeight ? 'Height |ZN|' : 'Angle',
        card3LaTeX: hasTargetHeight ? '\\mathbf{${_fmt(hTarget)}\\text{ cm}}' : '\\mathbf{90^\\circ}',
        bottomSummaryLaTeX: hasTargetHeight
            ? '\\therefore \\; \\mathbf{|ZN| = ${_fmt(hTarget)}\\text{ cm} \\perp \\overline{$a$b}}'
            : '\\therefore \\; \\mathbf{\\overline{NQ} \\perp \\overline{$a$b}} \\; (90^\\circ)',
      ),
    );
  }

  // ===========================================================================
  // SHAPE 3: BISECT ANY GIVEN ANGLE ∠ABC = θ (Fig. 11.11, Ex 11.1 #5, Ex 11.3 #5)
  // ===========================================================================
  static BasicConstResult _solveAngleBisector(String angRaw, String labelsRaw) {
    final double theta = _parsePositive(angRaw, fieldName: 'Given Angle (°)');
    if (theta < 10 || theta > 175) {
      throw const FormatException('Please enter an angle between 10° and 175° (e.g. 60°, 85°, 105°).');
    }

    final List<String> lbls = _parseLabels(labelsRaw, ['A', 'B', 'C']);
    final String a = lbls[0];
    final String b = lbls[1];
    final String c = lbls[2];

    final double halfDeg = theta / 2.0;
    final double rad = _degToRad(theta);
    final double halfRad = rad / 2.0;

    const double armLen = 5.2;
    const double r1 = 2.2;
    final double mx = r1;
    const double my = 0.0;
    final double nx = r1 * math.cos(rad);
    final double ny = r1 * math.sin(rad);

    // Choose r2 strictly > 0.5 * |MN| so arcs cross cleanly outside r1 along the bisector!
    final double chordMN = math.sqrt((mx - nx) * (mx - nx) + (my - ny) * (my - ny));
    final double r2 = math.max(chordMN * 0.72, 1.85);
    final dPt = _circleCircleIntersect(mx, my, r2, nx, ny, r2, pickUpper: true);
    // Ensure D is the OUTER intersection (farther from origin B!)
    final dPtAlt = _circleCircleIntersect(mx, my, r2, nx, ny, r2, pickUpper: false);
    final double distA = dPt.x * dPt.x + dPt.y * dPt.y;
    final double distB = dPtAlt.x * dPtAlt.x + dPtAlt.y * dPtAlt.y;
    final ({double x, double y}) d = distA >= distB ? dPt : dPtAlt;

    final double rayLen = math.max(armLen, math.sqrt(d.x * d.x + d.y * d.y) + 0.9);

    final List<GeomPoint> pts = [
      GeomPoint(x: 0, y: 0, label: b, stepIndex: 1, labelDx: -14, labelDy: 12),
      GeomPoint(x: armLen, y: 0, label: c, stepIndex: 1, labelDy: 16),
      GeomPoint(x: armLen * math.cos(rad), y: armLen * math.sin(rad), label: a, stepIndex: 1, labelDx: -12, labelDy: -12),
      GeomPoint(x: mx, y: my, label: 'M', stepIndex: 2, labelDy: 16),
      GeomPoint(x: nx, y: ny, label: 'N', stepIndex: 2, labelDx: -14, labelDy: -6),
      GeomPoint(x: d.x, y: d.y, label: 'D', stepIndex: 4, labelDx: 14, labelDy: -6),
    ];

    final List<GeomSegment> segs = [
      GeomSegment(x1: 0, y1: 0, x2: armLen, y2: 0, stepIndex: 1),
      GeomSegment(x1: 0, y1: 0, x2: armLen * math.cos(rad), y2: armLen * math.sin(rad), stepIndex: 1),
      GeomSegment(
        x1: 0,
        y1: 0,
        x2: rayLen * math.cos(halfRad),
        y2: rayLen * math.sin(halfRad),
        stepIndex: 5,
        isFinalResult: true,
        arrowEnd: true,
      ),
    ];

    final List<GeomArc> arcs = [
      GeomArc(cx: 0, cy: 0, radius: r1, startAngleRad: -0.10, sweepAngleRad: rad + 0.20, stepIndex: 2),
      _arcThrough(cx: mx, cy: my, tx: d.x, ty: d.y, stepIndex: 3, sweepDeg: 30),
      _arcThrough(cx: nx, cy: ny, tx: d.x, ty: d.y, stepIndex: 4, sweepDeg: 30),
      // Angle half-markers on Step 5
      GeomArc(
        cx: 0,
        cy: 0,
        radius: 1.15,
        startAngleRad: 0,
        sweepAngleRad: halfRad,
        stepIndex: 5,
        isAngleMarker: true,
        label: '${_fmt(halfDeg)}°',
      ),
      GeomArc(
        cx: 0,
        cy: 0,
        radius: 1.35,
        startAngleRad: halfRad,
        sweepAngleRad: halfRad,
        stepIndex: 5,
        isAngleMarker: true,
        label: '${_fmt(halfDeg)}°',
      ),
    ];

    final List<GeomCompassPin> pins = [
      GeomCompassPin(x: 0, y: 0, pinLabel: 'Pin at vertex $b (cut both arms)', stepIndex: 2),
      GeomCompassPin(x: mx, y: my, pinLabel: 'Pin at M (swing arc inside)', stepIndex: 3),
      GeomCompassPin(x: nx, y: ny, pinLabel: 'Pin at N (SAME radius!)', stepIndex: 4),
    ];

    final List<BasicConstStep> steps = [
      BasicConstStep(
        stepNumber: 1,
        toolUsed: 'Ruler & Protractor / Compass',
        title: 'Step 1: Draw the Given Angle \$\\angle $a$b$c = ${_fmt(theta)}^\\circ\$',
        description:
        '• Draw base arm **\$\\overline{$b$c}\$** and upper arm **\$\\overline{$b$a}\$** meeting at vertex **\$$b\$** with **\$\\angle $a$b$c = ${_fmt(theta)}^\\circ\$**.',
        mathLinesLaTeX: ['\\text{Given Angle: } \\angle $a$b$c = ${_fmt(theta)}^\\circ'],
      ),
      BasicConstStep(
        stepNumber: 2,
        toolUsed: 'Pair of Compasses',
        title: 'Step 2: Plant Pin at Vertex \$$b\$ & Swing One Arc Cutting BOTH Arms at \$M\$ and \$N\$',
        description:
        '• Plant the sharp metal pin directly at vertex **\$$b\$**.\n'
            '• With any convenient radius (about 2 cm), draw a single smooth arc cutting arm **\$$b$c\$** at **\$M\$** and arm **\$$b$a\$** at **\$N\$** (so **\$|$b M| = |$b N|\$**!).',
        mathLinesLaTeX: ['|$b M| = |$b N| \\quad (\\text{equal radii from vertex } $b)'],
      ),
      const BasicConstStep(
        stepNumber: 3,
        toolUsed: 'Pair of Compasses',
        title: 'Step 3: Move Pin to \$M\$ & Swing an Arc Inside the Angle',
        description:
        '• Open your compasses wider than half of the gap **\$|MN|\$**.\n'
            '• Plant the pin at **\$M\$** and draw a neat arc out in the open space inside the angle.',
        mathLinesLaTeX: ['\\text{Centre } M, \\; r_2 > \\frac{1}{2}|MN|'],
      ),
      const BasicConstStep(
        stepNumber: 4,
        toolUsed: 'Pair of Compasses (SAME WIDTH!)',
        title: 'Step 4: Move Pin to \$N\$ (Same Radius!) & Cross the Arc at \$D\$',
        description:
        '• Keeping the **EXACT SAME radius** from Step 3, plant the pin at **\$N\$** and swing an arc to intersect the Step 3 arc cleanly at **\$D\$**!',
        mathLinesLaTeX: ['|MD| = |ND| \\implies \\text{intersection point } \\mathbf{D}'],
      ),
      BasicConstStep(
        stepNumber: 5,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 5: Join Vertex \$$b\$ to \$D\$ — Exact Angle Bisector (${_fmt(halfDeg)}° Each!)',
        description:
        '• Draw a straight ray from vertex **\$$b\$** straight through **\$D\$**.\n'
            '• **Why It Works (SSS Proof):** Triangles **\$\\triangle $b MD\$** and **\$\\triangle $b ND\$** have 3 equal sides (**\$|$b M|=|$b N|\$**, **\$|MD|=|ND|\$**, shared **\$|$b D|\$**), so they are identical! That forces **\$\\angle $a$b D = \\angle $c$b D = \\frac{${_fmt(theta)}^\\circ}{2} = ${_fmt(halfDeg)}^\\circ\$**!',
        mathLinesLaTeX: [
          '\\angle $a$b D = \\angle $c$b D = \\frac{${_fmt(theta)}^\\circ}{2} = \\mathbf{${_fmt(halfDeg)}^\\circ}',
          '\\text{Check: } ${_fmt(halfDeg)}^\\circ + ${_fmt(halfDeg)}^\\circ = ${_fmt(theta)}^\\circ \\; \\checkmark',
        ],
      ),
    ];

    return BasicConstResult(
      shapeType: 3,
      finalAnswersLaTeX: {
        'Original Angle': '\\angle $a$b$c = ${_fmt(theta)}^\\circ',
        'Angle Bisector': '\\mathbf{\\text{Ray } $b D}',
        'Each Bisected Half': '\\mathbf{${_fmt(halfDeg)}^\\circ}',
      },
      workingsLaTeX: [
        '\\textbf{Bisect Angle } \\angle $a$b$c = ${_fmt(theta)}^\\circ',
        '1. \\; \\text{With centre } $b, \\text{ draw an arc cutting } $b$c \\text{ at } M \\text{ and } $b$a \\text{ at } N.',
        '2. \\; \\text{With centres } M \\text{ and } N \\text{ (same radius } > \\frac{1}{2}|MN|\\text{), draw intersecting arcs at } D.',
        '3. \\; \\text{Join } $b D \\implies \\angle $a$b D = \\angle $c$b D = \\mathbf{${_fmt(halfDeg)}^\\circ}.',
      ],
      steps: steps,
      canvasData: BasicConstCanvasData(
        totalSteps: 5,
        points: pts,
        segments: segs,
        arcs: arcs,
        compassPins: pins,
        headerLaTeX: '\\text{Angle Bisector of } \\angle $a$b$c = ${_fmt(theta)}^\\circ',
        subHeaderLaTeX: '\\text{Ray } $b D \\text{ divides } ${_fmt(theta)}^\\circ \\text{ into two exact } \\mathbf{${_fmt(halfDeg)}^\\circ} \\text{ angles!}',
        card1Title: 'Original Angle',
        card1LaTeX: '${_fmt(theta)}^\\circ',
        card2Title: 'Bisector Ray',
        card2LaTeX: '\\mathbf{$b D}',
        card3Title: 'Each Half',
        card3LaTeX: '\\mathbf{${_fmt(halfDeg)}^\\circ}',
        bottomSummaryLaTeX: '\\therefore \\; \\angle $a$b D = \\angle $c$b D = \\mathbf{${_fmt(halfDeg)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // SHAPE 4: COPY AN EQUIVALENT ANGLE (Ex 11.1 #4, Fig. 11.17: 30°, 15°, 95°)
  // ===========================================================================
  static BasicConstResult _solveCopyAngle(String angRaw) {
    final double theta = _parsePositive(angRaw, fieldName: 'Angle to Copy (°)');
    if (theta < 10 || theta > 170) {
      throw const FormatException('Please enter an angle between 10° and 170° (e.g. 30°, 15°, 95°).');
    }

    final double rad = _degToRad(theta);
    const double arm = 3.4;
    const double r = 1.85;
    const double qx = 5.4; // Copy drawn neatly to the right of original!

    final double mx = r;
    const double my = 0.0;
    final double nx = r * math.cos(rad);
    final double ny = r * math.sin(rad);

    final double sx = qx + r;
    const double sy = 0.0;
    final double tx = qx + r * math.cos(rad);
    final double ty = r * math.sin(rad);

    final double chordW = math.sqrt((mx - nx) * (mx - nx) + (my - ny) * (my - ny));
    final String tStr = _fmt(theta);

    final List<GeomPoint> pts = [
      const GeomPoint(x: 0, y: 0, label: 'B', stepIndex: 1, labelDx: -12, labelDy: 14),
      const GeomPoint(x: arm, y: 0, label: 'C', stepIndex: 1, labelDy: 16),
      GeomPoint(x: arm * math.cos(rad), y: arm * math.sin(rad), label: 'A', stepIndex: 1, labelDx: -12, labelDy: -10),
      const GeomPoint(x: qx, y: 0, label: 'Q', stepIndex: 1, labelDx: -12, labelDy: 14),
      const GeomPoint(x: qx + arm, y: 0, label: 'R', stepIndex: 1, labelDy: 16),
      GeomPoint(x: mx, y: my, label: 'M', stepIndex: 2, labelDy: 16),
      GeomPoint(x: nx, y: ny, label: 'N', stepIndex: 2, labelDx: -12, labelDy: -8),
      GeomPoint(x: sx, y: sy, label: 'S', stepIndex: 3, labelDy: 16),
      GeomPoint(x: tx, y: ty, label: 'T', stepIndex: 5, labelDx: 14, labelDy: -6),
      GeomPoint(x: qx + arm * math.cos(rad), y: arm * math.sin(rad), label: 'P', stepIndex: 6, labelDx: 10, labelDy: -10),
    ];

    final List<GeomSegment> segs = [
      // Original Angle ABC
      const GeomSegment(x1: 0, y1: 0, x2: arm, y2: 0, stepIndex: 1),
      GeomSegment(x1: 0, y1: 0, x2: arm * math.cos(rad), y2: arm * math.sin(rad), stepIndex: 1),
      // New Base Ray QR
      const GeomSegment(x1: qx, y1: 0, x2: qx + arm, y2: 0, stepIndex: 1),
      // Dashed chord MN showing exact compass measurement in Step 4
      GeomSegment(x1: mx, y1: my, x2: nx, y2: ny, stepIndex: 4, isDashed: true, midLabel: 'chord'),
      // Final Copied Arm QP through T
      GeomSegment(
        x1: qx,
        y1: 0,
        x2: qx + arm * math.cos(rad),
        y2: arm * math.sin(rad),
        stepIndex: 6,
        isFinalResult: true,
        arrowEnd: true,
      ),
    ];

    final List<GeomArc> arcs = [
      GeomArc(cx: 0, cy: 0, radius: r, startAngleRad: -0.10, sweepAngleRad: rad + 0.20, stepIndex: 2),
      GeomArc(cx: qx, cy: 0, radius: r, startAngleRad: -0.10, sweepAngleRad: rad + 0.25, stepIndex: 3),
      _arcThrough(cx: sx, cy: sy, tx: tx, ty: ty, stepIndex: 5, sweepDeg: 34),
      GeomArc(cx: 0, cy: 0, radius: 0.95, startAngleRad: 0, sweepAngleRad: rad, stepIndex: 1, isAngleMarker: true, label: '$tStr°'),
      GeomArc(cx: qx, cy: 0, radius: 0.95, startAngleRad: 0, sweepAngleRad: rad, stepIndex: 6, isAngleMarker: true, label: '$tStr°'),
    ];

    final List<GeomCompassPin> pins = [
      const GeomCompassPin(x: 0, y: 0, pinLabel: 'Pin at B (reference arc)', stepIndex: 2),
      const GeomCompassPin(x: qx, y: 0, pinLabel: 'Pin at Q (SAME radius!)', stepIndex: 3),
      GeomCompassPin(x: mx, y: my, pinLabel: 'Measure chord |MN|', stepIndex: 4),
      GeomCompassPin(x: sx, y: sy, pinLabel: 'Pin at S (radius = |MN| = ${_fmt(chordW)} cm)', stepIndex: 5),
    ];

    final List<BasicConstStep> steps = [
      BasicConstStep(
        stepNumber: 1,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 1: Draw a Fresh Base Ray \$\\overline{QR}\$ Beside Original \$\\angle ABC = $tStr^\\circ\$',
        description:
        '• We want to copy **\$\\angle ABC = $tStr^\\circ\$** onto a new vertex **\$Q\$** using **ONLY a ruler and pair of compasses** (no protractor!).\n'
            '• Draw a fresh straight base ray **\$\\overline{QR}\$**.',
        mathLinesLaTeX: ['\\text{Given: } \\angle ABC = $tStr^\\circ, \\quad \\text{Target: } \\angle PQR = $tStr^\\circ'],
      ),
      const BasicConstStep(
        stepNumber: 2,
        toolUsed: 'Pair of Compasses',
        title: 'Step 2: Swing a Reference Arc From Original Vertex \$B\$',
        description:
        '• Plant the pin at **\$B\$** with any comfortable radius (about 2 cm) and swing an arc cutting both arms at **\$M\$** and **\$N\$**.',
        mathLinesLaTeX: ['|BM| = |BN| = r'],
      ),
      const BasicConstStep(
        stepNumber: 3,
        toolUsed: 'Pair of Compasses (DO NOT CHANGE WIDTH!)',
        title: 'Step 3: Move Pin to New Vertex \$Q\$ & Swing an IDENTICAL Arc',
        description:
        '• Keeping the **EXACT SAME radius \$r\$**, plant the pin at **\$Q\$** and swing a matching arc cutting ray **\$\\overline{QR}\$** at **\$S\$**.',
        mathLinesLaTeX: ['|QS| = r = |BM|'],
      ),
      BasicConstStep(
        stepNumber: 4,
        toolUsed: 'Pair of Compasses',
        title: 'Step 4: Measure the Exact Chord Opening \$|MN|\$ on the Original Angle',
        description:
        '• Place the metal pin on **\$M\$** and adjust the pencil tip until it lands right on **\$N\$**.\n'
            '• Your compass now holds the exact mouth-width **\$|MN| \\approx ${_fmt(chordW)}\\text{ cm}\$** of the original angle!',
        mathLinesLaTeX: ['\\text{Set compass width } = |MN|'],
      ),
      const BasicConstStep(
        stepNumber: 5,
        toolUsed: 'Pair of Compasses',
        title: 'Step 5: Transfer That Chord Width to \$S\$ & Cross the Arc at \$T\$',
        description:
        '• Without moving the compass legs, plant the pin at **\$S\$** and swing a small arc cutting the Step 3 arc cleanly at **\$T\$**!',
        mathLinesLaTeX: ['|ST| = |MN|'],
      ),
      BasicConstStep(
        stepNumber: 6,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 6: Draw Ray \$\\overline{QP}\$ Through \$T\$ — Exact Copy Proved by SSS!',
        description:
        '• Join **\$Q\$** through **\$T\$** to form ray **\$\\overline{QP}\$**.\n'
            '• **Why It Works:** Triangles **\$\\triangle BMN\$** and **\$\\triangle QST\$** have all 3 sides equal (**SSS Congruence**), so **\$\\angle PQR = \\angle ABC = $tStr^\\circ\$** 100% identically!',
        mathLinesLaTeX: ['\\triangle QST \\cong \\triangle BMN \\; (\\text{SSS}) \\implies \\mathbf{\\angle PQR = $tStr^\\circ}'],
      ),
    ];

    return BasicConstResult(
      shapeType: 4,
      finalAnswersLaTeX: {
        'Original Angle': '\\angle ABC = $tStr^\\circ',
        'Copied Angle': '\\mathbf{\\angle PQR = $tStr^\\circ}',
        'Congruence Proof': '\\triangle QST \\cong \\triangle BMN \\; (\\text{SSS})',
      },
      workingsLaTeX: [
        '\\textbf{Copy Equivalent Angle } \\angle ABC = $tStr^\\circ \\textbf{ to } \\angle PQR',
        '1. \\; \\text{Draw new base ray } \\overline{QR}.',
        '2. \\; \\text{Swing equal radius } r \\text{ from } B \\text{ (cuts } M, N\\text{) and from } Q \\text{ (cuts } S\\text{).}',
        '3. \\; \\text{Measure chord } |MN| \\text{ with compasses; transfer from } S \\text{ to cut arc at } T.',
        '4. \\; \\text{Join } Q \\text{ through } T \\text{ to } P \\implies \\mathbf{\\angle PQR = \\angle ABC = $tStr^\\circ}.',
      ],
      steps: steps,
      canvasData: BasicConstCanvasData(
        totalSteps: 6,
        points: pts,
        segments: segs,
        arcs: arcs,
        compassPins: pins,
        headerLaTeX: '\\text{Copy Equivalent Angle (Ruler \\& Compass): } $tStr^\\circ',
        subHeaderLaTeX: '\\text{SSS Congruence proves } \\angle PQR = \\angle ABC = $tStr^\\circ',
        card1Title: 'Given Angle',
        card1LaTeX: '$tStr^\\circ',
        card2Title: 'Copied Angle',
        card2LaTeX: '\\mathbf{$tStr^\\circ}',
        card3Title: 'Proof',
        card3LaTeX: '\\text{SSS } \\checkmark',
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\angle PQR = \\angle ABC = $tStr^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // SHAPE 5: SPECIAL & COMPOUND ANGLES (ALL 12 TEXTBOOK ANGLES — ZERO SKIPPED ARCS!)
  // Supported: 15°, 22.5°, 30°, 45°, 60°, 75°, 90°, 105°, 120°, 135°, 150°, 165°
  // ===========================================================================
  static BasicConstResult _solveSpecialAngle(String angRaw) {
    final String cleaned = angRaw.trim().replaceAll('½', '.5').replaceAll('°', '');
    final double? parsed = double.tryParse(cleaned);
    if (parsed == null) {
      throw const FormatException(
        'Please tap one of the 12 Special/Compound Angle chips (e.g. 60°, 30°, 45°, 75°, 105°, 135°, 165°).',
      );
    }

    // Snap to closest supported special angle (within 0.1°)
    double? matched;
    for (final a in supportedSpecialAngles) {
      if ((a - parsed).abs() < 0.1) {
        matched = a;
        break;
      }
    }
    if (matched == null) {
      throw FormatException(
        '${_fmt(parsed)}° is not a standard Ruler-and-Compass special angle (multiples of 15° or 22.5°). Pick one of the 12 special angle chips above, or use "Bisect Any Angle" / "Copy Angle"!',
      );
    }

    final double targetDeg = matched;
    final double suppDeg = 180.0 - targetDeg;
    final String tStr = targetDeg == 22.5 ? '22\\frac{1}{2}' : _fmt(targetDeg);
    final String tPlain = targetDeg == 22.5 ? '22.5°' : '${_fmt(targetDeg)}°';
    final String sStr = suppDeg == 157.5 ? '157\\frac{1}{2}' : _fmt(suppDeg);

    // Base line APB along y = 0: A at (-4.2, 0), P (vertex) at (0, 0), B at (+4.2, 0)
    const double r = 2.4; // Base semicircle / main arc radius
    const double rayLen = 4.4;

    final List<GeomPoint> pts = [
      const GeomPoint(x: -4.2, y: 0, label: 'A', stepIndex: 1, labelDy: 16),
      const GeomPoint(x: 0, y: 0, label: 'P', stepIndex: 1, labelDy: 16),
      const GeomPoint(x: 4.2, y: 0, label: 'B', stepIndex: 1, labelDy: 16),
    ];
    final List<GeomSegment> segs = [
      const GeomSegment(x1: -4.4, y1: 0, x2: 4.4, y2: 0, stepIndex: 1),
    ];
    final List<GeomArc> arcs = [];
    final List<GeomRightAngle> rAngles = [];
    final List<GeomCompassPin> pins = [];
    final List<BasicConstStep> steps = [];

    // Helper: point on base semicircle of radius r at angle deg
    ({double x, double y}) onSemi(double deg) =>
        (x: r * math.cos(_degToRad(deg)), y: r * math.sin(_degToRad(deg)));

    // Helper: bisect two points p1, p2 on base semicircle (angles a1, a2) -> returns outer intersection point
    ({double x, double y}) addBisectArcs({
      required double a1Deg,
      required double a2Deg,
      required String l1,
      required String l2,
      required String crossLabel,
      required int stepIndex,
      double radiusScale = 0.85,
    }) {
      final p1 = onSemi(a1Deg);
      final p2 = onSemi(a2Deg);
      final double chord =
      math.sqrt((p1.x - p2.x) * (p1.x - p2.x) + (p1.y - p2.y) * (p1.y - p2.y));
      final double rBis = math.max(chord * radiusScale, 1.45);
      final cA = _circleCircleIntersect(p1.x, p1.y, rBis, p2.x, p2.y, rBis, pickUpper: true);
      final cB = _circleCircleIntersect(p1.x, p1.y, rBis, p2.x, p2.y, rBis, pickUpper: false);
      final double dA = cA.x * cA.x + cA.y * cA.y;
      final double dB = cB.x * cB.x + cB.y * cB.y;
      final cross = dA >= dB ? cA : cB;

      arcs.add(_arcThrough(cx: p1.x, cy: p1.y, tx: cross.x, ty: cross.y, stepIndex: stepIndex, sweepDeg: 28));
      arcs.add(_arcThrough(cx: p2.x, cy: p2.y, tx: cross.x, ty: cross.y, stepIndex: stepIndex, sweepDeg: 28));
      pts.add(GeomPoint(x: cross.x, y: cross.y, label: crossLabel, stepIndex: stepIndex, labelDx: 12, labelDy: -10));
      pins.add(GeomCompassPin(
        x: p1.x,
        y: p1.y,
        pinLabel: 'Pin at $l1 & $l2 (bisect to $crossLabel)',
        stepIndex: stepIndex,
      ));
      return cross;
    }

    // Step 1 (UNIVERSAL): Draw straight base line AB and mark vertex P!
    steps.add(
      const BasicConstStep(
        stepNumber: 1,
        toolUsed: 'Ruler & Pencil',
        title: 'Step 1: Draw a Straight Base Line \$\\overline{AB}\$ & Mark Vertex \$P\$',
        description:
        '• Draw a neat horizontal line **\$\\overline{AB}\$** and mark the angle vertex **\$P\$** near the middle.\n'
            '• **Remember:** All angles are measured counter-clockwise starting from ray **\$\\overline{PB}\$** on the right (**\$0^\\circ\$**), with ray **\$\\overline{PA}\$** on the left at **\$180^\\circ\$**!',
        mathLinesLaTeX: ['\\text{Draw straight line } \\overline{AB} \\text{ with vertex } P \\text{ on it}'],
      ),
    );

    // Step 2 (UNIVERSAL): Draw main arc / semicircle centered at P!
    final bool needsFullSemicircle =
        targetDeg >= 45 || targetDeg == 22.5; // 90°, 45°, 22.5°, 75°, 105°, 120°, 135°, 150°, 165°
    arcs.add(
      GeomArc(
        cx: 0,
        cy: 0,
        radius: r,
        startAngleRad: -0.05,
        sweepAngleRad: needsFullSemicircle ? (math.pi + 0.10) : _degToRad(85),
        stepIndex: 2,
      ),
    );
    pts.add(const GeomPoint(x: r, y: 0, label: 'Y', stepIndex: 2, labelDy: 16));
    if (needsFullSemicircle) {
      pts.add(const GeomPoint(x: -r, y: 0, label: 'X', stepIndex: 2, labelDy: 16));
    }
    pins.add(const GeomCompassPin(x: 0, y: 0, pinLabel: 'Pin at P (base arc radius r)', stepIndex: 2));
    steps.add(
      BasicConstStep(
        stepNumber: 2,
        toolUsed: 'Pair of Compasses',
        title: needsFullSemicircle
            ? 'Step 2: Plant Pin at \$P\$ & Draw a Semicircle Cutting \$\\overline{AB}\$ at \$X\$ and \$Y\$'
            : 'Step 2: Plant Pin at \$P\$ & Draw a Base Arc Cutting \$\\overline{PB}\$ at \$Y\$',
        description: needsFullSemicircle
            ? '• Plant the metal pin at **\$P\$** with a comfortable radius **\$r\$** (about 2.5 cm) and sweep a semicircle cutting **\$\\overline{PA}\$** at **\$X\$** (\$180^\\circ\$) and **\$\\overline{PB}\$** at **\$Y\$** (\$0^\\circ\$).'
            : '• Plant the metal pin at **\$P\$** with a comfortable radius **\$r\$** (about 2.5 cm) and sweep a smooth arc cutting **\$\\overline{PB}\$** at **\$Y\$** (\$0^\\circ\$). **Keep this exact radius \$r\$!**',
        mathLinesLaTeX: [
          needsFullSemicircle
              ? '\\text{Semicircle (centre } P, \\; r\\text{)} \\implies X \\; (180^\\circ) \\text{ and } Y \\; (0^\\circ)'
              : '\\text{Base arc (centre } P, \\; r\\text{)} \\implies Y \\; (0^\\circ)',
        ],
      ),
    );

    int stepNo = 3;
    late String recipeShort;

    // -------------------------------------------------------------------------
    // BUILD EXACT ARCS FOR EACH OF THE 12 SPECIAL / COMPOUND ANGLES!
    // -------------------------------------------------------------------------
    if (targetDeg == 60 || targetDeg == 30 || targetDeg == 15) {
      // Step 3: Cut 60° point K using SAME radius r from Y!
      final k60 = onSemi(60);
      arcs.add(_arcThrough(cx: r, cy: 0, tx: k60.x, ty: k60.y, stepIndex: stepNo, sweepDeg: 34));
      pts.add(GeomPoint(x: k60.x, y: k60.y, label: 'K', stepIndex: stepNo, labelDx: 10, labelDy: -12));
      pins.add(GeomCompassPin(x: r, y: 0, pinLabel: 'Pin at Y (SAME radius r → 60°!)', stepIndex: stepNo));
      if (targetDeg != 60) {
        segs.add(GeomSegment(x1: 0, y1: 0, x2: rayLen * math.cos(_degToRad(60)), y2: rayLen * math.sin(_degToRad(60)), stepIndex: stepNo, isDashed: true));
      }
      steps.add(
        BasicConstStep(
          stepNumber: stepNo,
          toolUsed: 'Pair of Compasses (SAME RADIUS r!)',
          title: 'Step $stepNo: Move Pin to \$Y\$ (Same Radius \$r\$!) & Cut the Arc at \$K\$ (\$60^\\circ\$!)',
          description:
          '• **Magic of Equilateral Triangles!** Without changing the compass width **\$r\$**, move the pin to **\$Y\$** and cut the base arc at **\$K\$**.\n'
              '• Because **\$|PY| = |PK| = |YK| = r\$**, triangle **\$\\triangle PYK\$** is equilateral — guaranteeing **\$\\angle KPB = 60^\\circ\$**!',
          mathLinesLaTeX: ['|PY| = |PK| = |YK| = r \\implies \\angle KPB = \\mathbf{60^\\circ}'],
        ),
      );
      stepNo++;

      if (targetDeg == 60) {
        recipeShort = 'Equilateral Arc (60°)';
      } else {
        // Step 4: Bisect 0° (Y) and 60° (K) -> 30°!
        addBisectArcs(a1Deg: 0, a2Deg: 60, l1: 'Y', l2: 'K', crossLabel: 'M', stepIndex: stepNo, radiusScale: 0.9);
        if (targetDeg == 15) {
          final m30 = onSemi(30);
          pts.add(GeomPoint(x: m30.x, y: m30.y, label: 'J', stepIndex: stepNo, labelDx: 10, labelDy: 8));
          segs.add(GeomSegment(x1: 0, y1: 0, x2: rayLen * math.cos(_degToRad(30)), y2: rayLen * math.sin(_degToRad(30)), stepIndex: stepNo, isDashed: true));
        }
        steps.add(
          BasicConstStep(
            stepNumber: stepNo,
            toolUsed: 'Pair of Compasses',
            title: 'Step $stepNo: Bisect \$60^\\circ\$ (Centres \$Y\$ & \$K\$) to Locate \$30^\\circ\$ (\$M\$)',
            description:
            '• With centres **\$Y\$** (\$0^\\circ\$) and **\$K\$** (\$60^\\circ\$) and the same radius, draw intersecting arcs at **\$M\$**.\n'
                '• Half of **\$60^\\circ\$** is **\$30^\\circ\$**!${targetDeg == 15 ? ' Draw a faint dashed guideline through **\$M\$** cutting the base arc at **\$J\$** (\$30^\\circ\$).' : ''}',
            mathLinesLaTeX: ['\\frac{60^\\circ}{2} = \\mathbf{30^\\circ}'],
          ),
        );
        stepNo++;

        if (targetDeg == 30) {
          recipeShort = '60° ÷ 2 = 30°';
        } else {
          // Step 5: Bisect 0° (Y) and 30° (J) -> 15°!
          addBisectArcs(a1Deg: 0, a2Deg: 30, l1: 'Y', l2: 'J', crossLabel: 'N', stepIndex: stepNo, radiusScale: 1.15);
          steps.add(
            BasicConstStep(
              stepNumber: stepNo,
              toolUsed: 'Pair of Compasses',
              title: 'Step $stepNo: Bisect \$30^\\circ\$ (Centres \$Y\$ & \$J\$) to Locate \$15^\\circ\$ (\$N\$)',
              description:
              '• With centres **\$Y\$** (\$0^\\circ\$) and **\$J\$** (\$30^\\circ\$) and the same radius, swing intersecting arcs to meet at **\$N\$**!\n'
                  '• Half of **\$30^\\circ\$** gives exact **\$15^\\circ\$**!',
              mathLinesLaTeX: ['\\frac{30^\\circ}{2} = \\mathbf{15^\\circ}'],
            ),
          );
          stepNo++;
          recipeShort = '60° → 30° → 15°';
        }
      }
    } else if (targetDeg == 90 || targetDeg == 45 || targetDeg == 22.5 || targetDeg == 135) {
      // Step 3: Construct 90° from X (180°) and Y (0°) -> C (and mark Z on semicircle at 90°)
      final c90 = addBisectArcs(a1Deg: 0, a2Deg: 180, l1: 'Y', l2: 'X', crossLabel: 'C', stepIndex: stepNo, radiusScale: 0.72);
      final z90 = onSemi(90);
      pts.add(GeomPoint(x: z90.x, y: z90.y, label: 'Z', stepIndex: stepNo, labelDx: -14, labelDy: -8));
      segs.add(GeomSegment(x1: 0, y1: 0, x2: 0, y2: math.max(rayLen, c90.y + 0.5), stepIndex: stepNo, isDashed: targetDeg != 90, isFinalResult: targetDeg == 90));
      rAngles.add(GeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.42, stepIndex: stepNo));
      steps.add(
        BasicConstStep(
          stepNumber: stepNo,
          toolUsed: 'Compasses & Ruler',
          title: 'Step $stepNo: Erect \$90^\\circ\$ at \$P\$ (Equal Arcs From \$X\$ & \$Y\$ Meeting at \$C\$)',
          description:
          '• Open your compasses **wider than \$r\$** (more than half of **\$|XY|\$**).\n'
              '• Swing equal arcs from **\$X\$** and **\$Y\$** to intersect above **\$P\$** at **\$C\$**, and draw the vertical **\$90^\\circ\$** line **\$PC\$** crossing the semicircle at **\$Z\$** (\$90^\\circ\$)!',
          mathLinesLaTeX: ['\\angle CPB = \\mathbf{90^\\circ} \\quad (\\text{bisecting straight line } 180^\\circ)'],
        ),
      );
      stepNo++;

      if (targetDeg == 90) {
        recipeShort = '180° ÷ 2 = 90°';
      } else if (targetDeg == 135) {
        // Bisect LEFT quadrant between Z (90°) and X (180°) -> 135°!
        addBisectArcs(a1Deg: 90, a2Deg: 180, l1: 'Z', l2: 'X', crossLabel: 'Q', stepIndex: stepNo, radiusScale: 0.72);
        steps.add(
          BasicConstStep(
            stepNumber: stepNo,
            toolUsed: 'Pair of Compasses',
            title: 'Step $stepNo: Bisect the Left \$90^\\circ\$ Space (\$Z\$ to \$X\$) to Locate \$135^\\circ\$ (\$Q\$)',
            description:
            '• With centres **\$Z\$** (\$90^\\circ\$) and **\$X\$** (\$180^\\circ\$) and the same radius, draw intersecting arcs at **\$Q\$**!\n'
                '• Adding half of \$90^\\circ\$ (**\$45^\\circ\$**) onto **\$90^\\circ\$** lands cleanly at **\$90^\\circ + 45^\\circ = 135^\\circ\$** (which also equals **\$180^\\circ - 45^\\circ\$**)!',
            mathLinesLaTeX: ['90^\\circ + \\frac{90^\\circ}{2} = 90^\\circ + 45^\\circ = \\mathbf{135^\\circ}'],
          ),
        );
        stepNo++;
        recipeShort = '90° + 45° = 135°';
      } else {
        // Bisect RIGHT quadrant between Y (0°) and Z (90°) -> 45°!
        addBisectArcs(a1Deg: 0, a2Deg: 90, l1: 'Y', l2: 'Z', crossLabel: 'Q', stepIndex: stepNo, radiusScale: 0.72);
        if (targetDeg == 22.5) {
          final m45 = onSemi(45);
          pts.add(GeomPoint(x: m45.x, y: m45.y, label: 'M', stepIndex: stepNo, labelDx: 10, labelDy: -10));
          segs.add(GeomSegment(x1: 0, y1: 0, x2: rayLen * math.cos(_degToRad(45)), y2: rayLen * math.sin(_degToRad(45)), stepIndex: stepNo, isDashed: true));
        }
        steps.add(
          BasicConstStep(
            stepNumber: stepNo,
            toolUsed: 'Pair of Compasses',
            title: 'Step $stepNo: Bisect \$90^\\circ\$ (Centres \$Y\$ & \$Z\$) to Locate \$45^\\circ\$ (\$Q\$)',
            description:
            '• With centres **\$Y\$** (\$0^\\circ\$) and **\$Z\$** (\$90^\\circ\$) and the same radius, draw intersecting arcs at **\$Q\$**!\n'
                '• Half of **\$90^\\circ\$** gives exact **\$45^\\circ\$**!${targetDeg == 22.5 ? ' Draw a faint dashed ray through **\$Q\$** cutting the semicircle at **\$M\$** (\$45^\\circ\$).' : ''}',
            mathLinesLaTeX: ['\\frac{90^\\circ}{2} = \\mathbf{45^\\circ}'],
          ),
        );
        stepNo++;

        if (targetDeg == 45) {
          recipeShort = '90° ÷ 2 = 45°';
        } else {
          // Bisect 0° (Y) and 45° (M) -> 22.5°!
          addBisectArcs(a1Deg: 0, a2Deg: 45, l1: 'Y', l2: 'M', crossLabel: 'N', stepIndex: stepNo, radiusScale: 1.0);
          steps.add(
            BasicConstStep(
              stepNumber: stepNo,
              toolUsed: 'Pair of Compasses',
              title: 'Step $stepNo: Bisect \$45^\\circ\$ (Centres \$Y\$ & \$M\$) to Locate \$22\\frac{1}{2}^\\circ\$ (\$N\$)',
              description:
              '• With centres **\$Y\$** (\$0^\\circ\$) and **\$M\$** (\$45^\\circ\$) and the same radius, draw intersecting arcs at **\$N\$**!\n'
                  '• Half of **\$45^\\circ\$** gives **exact \$22\\frac{1}{2}^\\circ\$ (\$22.5^\\circ\$)**!',
              mathLinesLaTeX: ['\\frac{45^\\circ}{2} = \\mathbf{22\\frac{1}{2}^\\circ} \\; (22.5^\\circ)'],
            ),
          );
          stepNo++;
          recipeShort = '90° → 45° → 22½°';
        }
      }
    } else if (targetDeg == 75 || targetDeg == 105) {
      // Step 3: Construct 90° (Z on semicircle)
      final c90 = addBisectArcs(a1Deg: 0, a2Deg: 180, l1: 'Y', l2: 'X', crossLabel: 'C', stepIndex: stepNo, radiusScale: 0.72);
      final z90 = onSemi(90);
      pts.add(GeomPoint(x: z90.x, y: z90.y, label: 'Z', stepIndex: stepNo, labelDx: -14, labelDy: -8));
      segs.add(GeomSegment(x1: 0, y1: 0, x2: 0, y2: math.max(rayLen * 0.92, c90.y + 0.3), stepIndex: stepNo, isDashed: true));
      rAngles.add(GeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.4, stepIndex: stepNo));
      steps.add(
        BasicConstStep(
          stepNumber: stepNo,
          toolUsed: 'Compasses & Ruler',
          title: 'Step $stepNo: First Erect the Dashed \$90^\\circ\$ Guideline (Mark \$Z\$ on Semicircle)',
          description:
          '• Open compasses wider than **\$r\$**, swing equal arcs from **\$X\$** and **\$Y\$** meeting at **\$C\$**, and draw a faint dashed vertical **\$90^\\circ\$** line cutting the semicircle at **\$Z\$** (\$90^\\circ\$).',
          mathLinesLaTeX: ['\\angle ZPB = 90^\\circ'],
        ),
      );
      stepNo++;

      // Step 4: Mark 60° (from Y for 75°) OR 120° (from X for 105°)!
      if (targetDeg == 75) {
        final k60 = onSemi(60);
        arcs.add(_arcThrough(cx: r, cy: 0, tx: k60.x, ty: k60.y, stepIndex: stepNo, sweepDeg: 32));
        pts.add(GeomPoint(x: k60.x, y: k60.y, label: 'K', stepIndex: stepNo, labelDx: 12, labelDy: -8));
        segs.add(GeomSegment(x1: 0, y1: 0, x2: rayLen * 0.9 * math.cos(_degToRad(60)), y2: rayLen * 0.9 * math.sin(_degToRad(60)), stepIndex: stepNo, isDashed: true));
        pins.add(GeomCompassPin(x: r, y: 0, pinLabel: 'Pin at Y (original radius r → 60°)', stepIndex: stepNo));
        steps.add(
          BasicConstStep(
            stepNumber: stepNo,
            toolUsed: 'Pair of Compasses',
            title: 'Step $stepNo: Mark \$60^\\circ\$ (\$K\$) on the Semicircle Using Original Radius \$r\$ From \$Y\$',
            description:
            '• Set your compasses back to the **original semicircle radius \$r = |PY|\$**, plant the pin at **\$Y\$**, and cut the semicircle at **\$K\$** (\$60^\\circ\$).\n'
                '• Look at the gap between **\$K\$** (\$60^\\circ\$) and **\$Z\$** (\$90^\\circ\$): it equals **\$90^\\circ - 60^\\circ = 30^\\circ\$**!',
            mathLinesLaTeX: ['\\angle KPB = 60^\\circ \\implies \\text{Gap } \\angle ZPK = 90^\\circ - 60^\\circ = 30^\\circ'],
          ),
        );
        stepNo++;

        // Step 5: Bisect 60° (K) and 90° (Z) -> 75°!
        addBisectArcs(a1Deg: 60, a2Deg: 90, l1: 'K', l2: 'Z', crossLabel: 'R', stepIndex: stepNo, radiusScale: 1.25);
        steps.add(
          BasicConstStep(
            stepNumber: stepNo,
            toolUsed: 'Pair of Compasses',
            title: 'Step $stepNo: Bisect the \$30^\\circ\$ Space Between \$K\$ (\$60^\\circ\$) and \$Z\$ (\$90^\\circ\$) at \$R\$!',
            description:
            '• Plant the pin at **\$K\$** and **\$Z\$** with equal radius to draw crossing arcs at **\$R\$**.\n'
                '• Half of that \$30^\\circ\$ gap is **\$15^\\circ\$**, so **\$60^\\circ + 15^\\circ = 75^\\circ\$** (exact)!',
            mathLinesLaTeX: ['60^\\circ + \\frac{90^\\circ - 60^\\circ}{2} = 60^\\circ + 15^\\circ = \\mathbf{75^\\circ}'],
          ),
        );
        stepNo++;
        recipeShort = '60° + (30° ÷ 2) = 75°';
      } else {
        // 105° = bisect between Z (90°) and S (120°, stepped r from X at 180°)!
        final s120 = onSemi(120);
        arcs.add(_arcThrough(cx: -r, cy: 0, tx: s120.x, ty: s120.y, stepIndex: stepNo, sweepDeg: 32));
        pts.add(GeomPoint(x: s120.x, y: s120.y, label: 'S', stepIndex: stepNo, labelDx: -12, labelDy: -8));
        segs.add(GeomSegment(x1: 0, y1: 0, x2: rayLen * 0.9 * math.cos(_degToRad(120)), y2: rayLen * 0.9 * math.sin(_degToRad(120)), stepIndex: stepNo, isDashed: true));
        pins.add(GeomCompassPin(x: -r, y: 0, pinLabel: 'Pin at X (original radius r → 120°)', stepIndex: stepNo));
        steps.add(
          BasicConstStep(
            stepNumber: stepNo,
            toolUsed: 'Pair of Compasses',
            title: 'Step $stepNo: Mark \$120^\\circ\$ (\$S\$) on the Semicircle Using Radius \$r\$ From \$X\$',
            description:
            '• Set your compasses back to **original radius \$r = |PX|\$**, plant the pin at **\$X\$** (\$180^\\circ\$), and step \$60^\\circ\$ back to mark **\$S\$** (\$180^\\circ - 60^\\circ = 120^\\circ\$).\n'
                '• Now the gap between **\$Z\$** (\$90^\\circ\$) and **\$S\$** (\$120^\\circ\$) is **\$30^\\circ\$**!',
            mathLinesLaTeX: ['\\angle SPB = 180^\\circ - 60^\\circ = 120^\\circ \\implies \\text{Gap } \\angle SPZ = 30^\\circ'],
          ),
        );
        stepNo++;

        addBisectArcs(a1Deg: 90, a2Deg: 120, l1: 'Z', l2: 'S', crossLabel: 'R', stepIndex: stepNo, radiusScale: 1.25);
        steps.add(
          BasicConstStep(
            stepNumber: stepNo,
            toolUsed: 'Pair of Compasses',
            title: 'Step $stepNo: Bisect the \$30^\\circ\$ Space Between \$Z\$ (\$90^\\circ\$) and \$S\$ (\$120^\\circ\$) at \$R\$!',
            description:
            '• With centres **\$Z\$** and **\$S\$** and equal radius, draw crossing arcs at **\$R\$**.\n'
                '• Adding half of \$30^\\circ\$ (**\$15^\\circ\$**) onto **\$90^\\circ\$** gives exact **\$90^\\circ + 15^\\circ = 105^\\circ\$**!',
            mathLinesLaTeX: ['90^\\circ + \\frac{120^\\circ - 90^\\circ}{2} = 90^\\circ + 15^\\circ = \\mathbf{105^\\circ}'],
          ),
        );
        stepNo++;
        recipeShort = '90° + (30° ÷ 2) = 105°';
      }
    } else {
      // 120°, 150°, 165° — Step 60° from X (180°) to S (120°) (or 2 steps from Y!)
      final s120 = onSemi(120);
      final k60 = onSemi(60);
      if (targetDeg == 120) {
        arcs.add(_arcThrough(cx: r, cy: 0, tx: k60.x, ty: k60.y, stepIndex: stepNo, sweepDeg: 32));
        pts.add(GeomPoint(x: k60.x, y: k60.y, label: 'K', stepIndex: stepNo, labelDx: 10, labelDy: -10));
        pins.add(GeomCompassPin(x: r, y: 0, pinLabel: 'Pin at Y (same r → 60° at K)', stepIndex: stepNo));
        steps.add(
          BasicConstStep(
            stepNumber: stepNo,
            toolUsed: 'Pair of Compasses (SAME RADIUS r!)',
            title: 'Step $stepNo: Step One Radius \$r\$ From \$Y\$ to Mark \$60^\\circ\$ (\$K\$)',
            description:
            '• Keeping the **exact semicircle radius \$r\$**, plant the pin at **\$Y\$** and cut the semicircle at **\$K\$** (\$60^\\circ\$).',
            mathLinesLaTeX: ['\\angle KPB = 60^\\circ'],
          ),
        );
        stepNo++;

        arcs.add(_arcThrough(cx: k60.x, cy: k60.y, tx: s120.x, ty: s120.y, stepIndex: stepNo, sweepDeg: 32));
        pts.add(GeomPoint(x: s120.x, y: s120.y, label: 'S', stepIndex: stepNo, labelDx: -12, labelDy: -10));
        pins.add(GeomCompassPin(x: k60.x, y: k60.y, pinLabel: 'Pin at K (same r → 120° at S!)', stepIndex: stepNo));
        steps.add(
          BasicConstStep(
            stepNumber: stepNo,
            toolUsed: 'Pair of Compasses (SAME RADIUS r!)',
            title: 'Step $stepNo: Step a Second Radius \$r\$ From \$K\$ to Mark \$120^\\circ\$ (\$S\$)',
            description:
            '• Move the pin to **\$K\$** (still keeping **exact radius \$r\$**) and cut the semicircle again at **\$S\$**.\n'
                '• Two \$60^\\circ\$ equilateral steps give **\$60^\\circ + 60^\\circ = 120^\\circ\$**!',
            mathLinesLaTeX: ['60^\\circ + 60^\\circ = \\mathbf{120^\\circ}'],
          ),
        );
        stepNo++;
        recipeShort = '60° + 60° = 120°';
      } else {
        // 150° or 165°: Step 60° from X (180°) to S (120°), bisect 120°–180° -> 150°, then optionally 150°–180° -> 165°!
        arcs.add(_arcThrough(cx: -r, cy: 0, tx: s120.x, ty: s120.y, stepIndex: stepNo, sweepDeg: 32));
        pts.add(GeomPoint(x: s120.x, y: s120.y, label: 'S', stepIndex: stepNo, labelDx: -10, labelDy: -12));
        segs.add(GeomSegment(x1: 0, y1: 0, x2: rayLen * 0.9 * math.cos(_degToRad(120)), y2: rayLen * 0.9 * math.sin(_degToRad(120)), stepIndex: stepNo, isDashed: true));
        pins.add(GeomCompassPin(x: -r, y: 0, pinLabel: 'Pin at X (same r → 60° from left)', stepIndex: stepNo));
        steps.add(
          BasicConstStep(
            stepNumber: stepNo,
            toolUsed: 'Pair of Compasses (SAME RADIUS r!)',
            title: 'Step $stepNo: Plant Pin at \$X\$ (\$180^\\circ\$) & Cut \$60^\\circ\$ From the Left at \$S\$ (\$120^\\circ\$)',
            description:
            '• **Smart Obtuse Angle Shortcut:** Keeping the exact semicircle radius **\$r\$**, plant the pin at **\$X\$** (the left side) and cut the semicircle at **\$S\$**.\n'
                '• That gives **\$\\angle SPA = 60^\\circ\$** on the left, which means **\$\\angle SPB = 180^\\circ - 60^\\circ = 120^\\circ\$** from the right!',
            mathLinesLaTeX: ['180^\\circ - 60^\\circ = 120^\\circ \\quad (\\text{Left space } \\angle SPA = 60^\\circ)'],
          ),
        );
        stepNo++;

        // Bisect 120° (S) and 180° (X) -> 150°!
        addBisectArcs(a1Deg: 120, a2Deg: 180, l1: 'S', l2: 'X', crossLabel: 'M', stepIndex: stepNo, radiusScale: 0.9);
        if (targetDeg == 165) {
          final j150 = onSemi(150);
          pts.add(GeomPoint(x: j150.x, y: j150.y, label: 'J', stepIndex: stepNo, labelDx: -12, labelDy: 8));
          segs.add(GeomSegment(x1: 0, y1: 0, x2: rayLen * 0.9 * math.cos(_degToRad(150)), y2: rayLen * 0.9 * math.sin(_degToRad(150)), stepIndex: stepNo, isDashed: true));
        }
        steps.add(
          BasicConstStep(
            stepNumber: stepNo,
            toolUsed: 'Pair of Compasses',
            title: 'Step $stepNo: Bisect the Left \$60^\\circ\$ Space (\$S\$ to \$X\$) to Locate \$150^\\circ\$ (\$M\$)',
            description:
            '• With centres **\$S\$** (\$120^\\circ\$) and **\$X\$** (\$180^\\circ\$) and the same radius, draw crossing arcs at **\$M\$**.\n'
                '• That leaves **\$30^\\circ\$** on the left — so from the right, **\$180^\\circ - 30^\\circ = 150^\\circ\$**!${targetDeg == 165 ? ' Draw a faint dashed ray through **\$M\$** cutting the semicircle at **\$J\$** (\$150^\\circ\$).' : ''}',
            mathLinesLaTeX: ['180^\\circ - \\frac{60^\\circ}{2} = 180^\\circ - 30^\\circ = \\mathbf{150^\\circ}'],
          ),
        );
        stepNo++;

        if (targetDeg == 150) {
          recipeShort = '180° − 30° = 150°';
        } else {
          // Bisect 150° (J) and 180° (X) -> 165°!
          addBisectArcs(a1Deg: 150, a2Deg: 180, l1: 'J', l2: 'X', crossLabel: 'N', stepIndex: stepNo, radiusScale: 1.15);
          steps.add(
            BasicConstStep(
              stepNumber: stepNo,
              toolUsed: 'Pair of Compasses',
              title: 'Step $stepNo: Bisect the Left \$30^\\circ\$ Space (\$J\$ to \$X\$) to Locate \$165^\\circ\$ (\$N\$)',
              description:
              '• With centres **\$J\$** (\$150^\\circ\$) and **\$X\$** (\$180^\\circ\$) and equal radius, draw crossing arcs at **\$N\$**!\n'
                  '• Half of \$30^\\circ\$ is **\$15^\\circ\$** on the left, so from ray **\$PB\$** on the right we get **\$180^\\circ - 15^\\circ = 165^\\circ\$**!',
              mathLinesLaTeX: ['180^\\circ - \\frac{30^\\circ}{2} = 180^\\circ - 15^\\circ = \\mathbf{165^\\circ}'],
            ),
          );
          stepNo++;
          recipeShort = '180° − 15° = 165°';
        }
      }
    }

    // FINAL STEP (UNIVERSAL): Draw bold final ray at targetDeg (unless already drawn for 90°) + angle arc marker!
    final double tRad = _degToRad(targetDeg);
    if (targetDeg != 90) {
      segs.add(
        GeomSegment(
          x1: 0,
          y1: 0,
          x2: rayLen * math.cos(tRad),
          y2: rayLen * math.sin(tRad),
          stepIndex: stepNo,
          isFinalResult: true,
          arrowEnd: true,
        ),
      );
      pts.add(
        GeomPoint(
          x: rayLen * math.cos(tRad),
          y: rayLen * math.sin(tRad),
          label: 'T',
          stepIndex: stepNo,
          labelDx: 10,
          labelDy: -10,
        ),
      );
      arcs.add(
        GeomArc(
          cx: 0,
          cy: 0,
          radius: 1.15,
          startAngleRad: 0,
          sweepAngleRad: tRad,
          stepIndex: stepNo,
          isAngleMarker: true,
          label: tPlain,
        ),
      );
      steps.add(
        BasicConstStep(
          stepNumber: stepNo,
          toolUsed: 'Ruler & Pencil',
          title: 'Step $stepNo: Draw the Final Ray \$\\overline{PT}\$ — Exact Angle \$\\angle TPB = $tStr^\\circ\$!',
          description:
          '• Place your ruler carefully from vertex **\$P\$** through your final arc intersection and draw the bold ray **\$\\overline{PT}\$**.\n'
              '• **Bonus Supplementary Angle:** Notice the angle on the left side of the straight line **\$\\overline{AB}\$** automatically equals **\$\\angle TPA = 180^\\circ - $tStr^\\circ = $sStr^\\circ\$**!\n'
              '• **WAEC Check:** Never erase any of your construction arcs — every single arc proves you used ruler & compasses!',
          mathLinesLaTeX: [
            '\\therefore \\; \\mathbf{\\angle TPB = $tStr^\\circ}',
            '\\text{Supplementary partner on left: } \\angle TPA = 180^\\circ - $tStr^\\circ = $sStr^\\circ',
          ],
        ),
      );
    } else {
      // For 90°, stepNo was already incremented after step 3!
      stepNo--;
    }

    final String recipeLaTeX = _richTitleToLaTeX(recipeShort);

    return BasicConstResult(
      shapeType: 5,
      finalAnswersLaTeX: {
        'Constructed Angle': '\\mathbf{$tStr^\\circ}',
        'Compass Recipe': recipeLaTeX,
        'Supplementary Partner': '$sStr^\\circ \\; (180^\\circ - $tStr^\\circ)',
      },
      workingsLaTeX: [
        '\\textbf{Ruler-\\&-Compass Construction of } \\mathbf{$tStr^\\circ} \\quad ($recipeLaTeX)',
        for (final st in steps)
          '${st.stepNumber}. \\; ${_richTitleToLaTeX(st.title)}',
        '\\therefore \\; \\mathbf{\\angle TPB = $tStr^\\circ} \\quad (\\text{and } \\angle TPA = $sStr^\\circ)',
      ],
      steps: steps,
      canvasData: BasicConstCanvasData(
        totalSteps: stepNo,
        points: pts,
        segments: segs,
        arcs: arcs,
        rightAngles: rAngles,
        compassPins: pins,
        headerLaTeX: '\\text{Special Angle Construction (Ruler \\& Compass): } \\mathbf{$tStr^\\circ}',
        subHeaderLaTeX: '\\text{Recipe: } $recipeLaTeX \\quad | \\quad \\text{Left partner: } $sStr^\\circ',
        card1Title: 'Target Angle',
        card1LaTeX: '\\mathbf{$tStr^\\circ}',
        card2Title: 'Compass Recipe',
        card2LaTeX: recipeLaTeX,
        card3Title: 'Supplement',
        card3LaTeX: '$sStr^\\circ',
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\angle TPB = $tStr^\\circ} \\; (\\text{Keep all compass arcs visible!})',
      ),
    );
  }
}