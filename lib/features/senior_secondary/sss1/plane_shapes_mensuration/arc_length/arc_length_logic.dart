import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'arc_length_models.dart';

class ArcLengthLogic {
  static const List<String> units = ['cm', 'm', 'mm'];

  // ===========================================================================
  // CURATED SS1 & WAEC ARC LENGTH PRESETS (Zero textbook page numbers!)
  // ===========================================================================
  static const List<ArcLengthPreset> examPresets = [
    // Mode 0: Forward Arc Length Calculator
    ArcLengthPreset(
      chipLabel: "Find Arc l: r = 14 cm, θ = 135° → 33 cm",
      arcMode: 0,
      piMode: 0,
      unit: 'cm',
      p1: "14",
      p2: "135",
    ),
    ArcLengthPreset(
      chipLabel: "Find Arc l: r = 10.5 cm, θ = 120° → 22 cm",
      arcMode: 0,
      piMode: 0,
      unit: 'cm',
      p1: "10.5",
      p2: "120",
    ),
    ArcLengthPreset(
      chipLabel: "WAEC Arc l: r = 4 cm, θ = 70° → 4.89 cm",
      arcMode: 0,
      piMode: 0,
      unit: 'cm',
      p1: "4",
      p2: "70",
    ),
    ArcLengthPreset(
      chipLabel: "Find Arc l: r = 5 cm, θ = 85° → 7.42 cm",
      arcMode: 0,
      piMode: 0,
      unit: 'cm',
      p1: "5",
      p2: "85",
    ),

    // Mode 1: Reverse Angle Solver
    ArcLengthPreset(
      chipLabel: "Find Angle θ: r = 28 cm, l = 44 cm → 90°",
      arcMode: 1,
      piMode: 0,
      unit: 'cm',
      p1: "44",
      p2: "28",
    ),
    ArcLengthPreset(
      chipLabel: "WAEC Angle θ: Diameter = 7 cm, l = 5.5 cm → 90°",
      arcMode: 1,
      useDiameter: true,
      piMode: 0,
      unit: 'cm',
      p1: "5.5",
      p2: "7",
    ),
    ArcLengthPreset(
      chipLabel: "Find Angle θ: r = 6.2 cm, l = 18.5 cm → 170.9°",
      arcMode: 1,
      piMode: 0,
      unit: 'cm',
      p1: "18.5",
      p2: "6.2",
    ),

    // Mode 2: Reverse Radius Solver
    ArcLengthPreset(
      chipLabel: "Find Radius r: l = 90 cm, θ = 240° → 21.5 cm",
      arcMode: 2,
      piMode: 0,
      unit: 'cm',
      p1: "90",
      p2: "240",
    ),
    ArcLengthPreset(
      chipLabel: "Find Radius r: l = 230 cm, θ = 160° → 82.33 cm",
      arcMode: 2,
      piMode: 0,
      unit: 'cm',
      p1: "230",
      p2: "160",
    ),
    ArcLengthPreset(
      chipLabel: "Find Radius r: l = 24 cm, θ = 300° → 4.58 cm",
      arcMode: 2,
      piMode: 0,
      unit: 'cm',
      p1: "24",
      p2: "300",
    ),

    // Mode 3: Proportional Arc & Circle Anatomy Lab
    ArcLengthPreset(
      chipLabel: "Proportional Arc Lab: l / 2πr = θ / 360° (r = 14 cm)",
      arcMode: 3,
      piMode: 0,
      unit: 'cm',
      p1: "14",
      p2: "90",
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

  static int _gcd(int a, int b) {
    int x = a.abs(), y = b.abs();
    while (y != 0) {
      final int t = x % y;
      x = y;
      y = t;
    }
    return x == 0 ? 1 : x;
  }

  /// Reduces `theta / 360` to lowest terms `(num, den)` when `theta` is a
  /// clean integer or half-degree, otherwise returns `(0, 0)`.
  static ({int num, int den}) _reduceAngleFraction(double deg) {
    if ((deg - deg.roundToDouble()).abs() < 1e-6) {
      final int n = deg.round();
      final int g = _gcd(n, 360);
      return (num: n ~/ g, den: 360 ~/ g);
    }
    if ((deg * 2 - (deg * 2).roundToDouble()).abs() < 1e-6) {
      final int n = (deg * 2).round();
      final int g = _gcd(n, 720);
      return (num: n ~/ g, den: 720 ~/ g);
    }
    return (num: 0, den: 0);
  }

  static double _piVal(int piMode) =>
      piMode == 0 ? 22.0 / 7.0 : (piMode == 1 ? 3.142 : math.pi);

  static String _piTex(int piMode) =>
      piMode == 0 ? '\\frac{22}{7}' : (piMode == 1 ? '3.142' : '\\pi');

  static String _fmtPiQty(double coeff, int piMode, {int maxDec = 2}) {
    if (piMode == 2) {
      if (coeff.abs() < 1e-9) return '0';
      if ((coeff - 1.0).abs() < 1e-9) return '\\pi';
      return '${fmt(coeff, maxDec: maxDec)}\\pi';
    }
    return fmt(coeff * _piVal(piMode), maxDec: maxDec);
  }

  static double _parsePos(String raw, String name) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll('−', '-')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a positive number for $name.');
    }
    double? v;
    if (s.contains('/')) {
      final parts = s.split('/');
      if (parts.length == 2) {
        final double? a = double.tryParse(parts[0].trim());
        final double? b = double.tryParse(parts[1].trim());
        if (a != null && b != null && b != 0) v = a / b;
      }
    } else {
      v = double.tryParse(s);
    }
    if (v == null || v <= 0) {
      throw FormatException('$name must be a positive number greater than 0.');
    }
    return v;
  }

  static double _parseOpt(String raw, double fallback) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll('−', '-')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) return fallback;
    return _parsePos(s, 'Value');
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
    final RegExp symReg = RegExp(r'(°|→|≈|½|−|×|÷|=|≠|≤|≥|²|√|π|θ)');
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
          case '≈':
            out.write(' \\approx ');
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
          case 'π':
            out.write('\\pi');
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

  static List<String> _buildProtocol(
      String headerTex,
      List<ArcLengthStep> steps,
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
  static ArcLengthResult solve({
    required int arcMode,
    bool useDiameter = false,
    int piMode = 0,
    String unit = 'cm',
    String p1Raw = '',
    String p2Raw = '',
  }) {
    try {
      switch (arcMode) {
        case 0:
          return _solveForwardArcLength(
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            radOrDiamRaw: p1Raw,
            angleRaw: p2Raw,
          );
        case 1:
          return _solveReverseAngle(
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            arcLenRaw: p1Raw,
            radOrDiamRaw: p2Raw,
          );
        case 2:
          return _solveReverseRadius(
            piMode: piMode.clamp(0, 2),
            u: unit,
            arcLenRaw: p1Raw,
            angleRaw: p2Raw,
          );
        case 3:
          return _solveProportionalLab(
            piMode: piMode.clamp(0, 2),
            u: unit,
            radiusRaw: p1Raw,
            angleRaw: p2Raw,
          );
        default:
          return ArcLengthResult.error(
            arcMode: arcMode,
            message: 'Unknown Arc Length mode.',
          );
      }
    } catch (e) {
      return ArcLengthResult.error(
        arcMode: arcMode,
        message: e is FormatException
            ? e.message
            : 'Please check your arc length inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: FORWARD ARC LENGTH CALCULATOR (Find l given r/d & θ)
  // ===========================================================================
  static ArcLengthResult _solveForwardArcLength({
    required bool useDiameter,
    required int piMode,
    required String u,
    required String radOrDiamRaw,
    required String angleRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final double rawDim = _parsePos(
      radOrDiamRaw,
      useDiameter ? 'Diameter d ($u)' : 'Radius r ($u)',
    );
    final double theta = _parsePos(angleRaw, 'Central Angle θ (°)');
    if (theta >= 360.0) {
      throw const FormatException(
        'Central angle θ must be strictly less than 360° (use 360° for a full circle).',
      );
    }

    final double r = useDiameter ? rawDim / 2.0 : rawDim;
    final double d = 2.0 * r;
    final double pi = _piVal(piMode);
    final double circ = 2.0 * pi * r;
    final double minorArc = (theta / 360.0) * circ;
    final double majorArc = circ - minorArc;

    final frac = _reduceAngleFraction(theta);
    final bool hasReducedFrac = frac.den > 0 && frac.den < 360;
    final String fracTex = hasReducedFrac
        ? '\\frac{${frac.num}}{${frac.den}}'
        : '\\frac{${fmt(theta)}^\\circ}{360^\\circ}';

    final String minorDisp = _fmtPiQty((theta / 360.0) * 2.0 * r, piMode);
    final String majorDisp =
    _fmtPiQty(((360.0 - theta) / 360.0) * 2.0 * r, piMode);
    final String circDisp = _fmtPiQty(2.0 * r, piMode);

    final List<ArcLengthStep> steps = [
      ArcLengthStep(
        stepNumber: 1,
        ruleUsed: 'Proportional Arc Formula: l = (θ / 360°) × 2πr',
        title: useDiameter
            ? 'Step 1: Halve Diameter \$d = ${fmt(d)}$uTex\$ to Get Radius \$r = ${fmt(r)}$uTex\$ & Recall \$l = \\frac{\\theta}{360^\\circ} \\times 2\\pi r\$!'
            : 'Step 1: Identify \$r = ${fmt(r)}$uTex\$, \$\\theta = ${fmt(theta)}^\\circ\$ & Recall \$l = \\frac{\\theta}{360^\\circ} \\times 2\\pi r\$!',
        description:
        '${useDiameter ? '• Convert diameter to radius first: **\$r = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.\n' : ''}'
            '• An arc is simply the fraction **\$\\frac{\\theta}{360^\\circ}\$** of the full circumference **\$C = 2\\pi r\$**:\n'
            '• **\$l = \\frac{\\theta}{360^\\circ} \\times 2\\pi r\$** (using **\$\\pi = ${_piTex(piMode)}\$**).',
        mathLinesLaTeX: [
          if (useDiameter) 'r = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}$uTex}',
          'l = \\frac{\\theta}{360^\\circ} \\times 2\\pi r \\quad (\\pi = ${_piTex(piMode)})',
        ],
        isRuleRecall: true,
      ),
      ArcLengthStep(
        stepNumber: 2,
        ruleUsed: 'Reduce Angle Fraction θ / 360° & Find Circumference 2πr',
        title: hasReducedFrac
            ? 'Step 2: Simplify \$\\frac{${fmt(theta)}^\\circ}{360^\\circ} = \\frac{${frac.num}}{${frac.den}}\$ and Compute Circumference \$2\\pi r = $circDisp$uTex\$!'
            : 'Step 2: Compute Full Circumference \$2\\pi r = 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = $circDisp$uTex\$!',
        description:
        '${hasReducedFrac ? '• Divide numerator and denominator of **\$\\frac{${fmt(theta)}}{360}\$** by their HCF: **\$\\frac{${fmt(theta)}^\\circ}{360^\\circ} = \\mathbf{\\frac{${frac.num}}{${frac.den}}}\$**.\n' : ''}'
            '• **Full Circumference:** **\$2\\pi r = 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = \\mathbf{$circDisp$uTex}\$**.',
        mathLinesLaTeX: [
          if (hasReducedFrac)
            '\\frac{${fmt(theta)}^\\circ}{360^\\circ} = \\mathbf{\\frac{${frac.num}}{${frac.den}}}',
          '2\\pi r = 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = \\mathbf{$circDisp$uTex}',
        ],
      ),
      ArcLengthStep(
        stepNumber: 3,
        ruleUsed: 'Multiply Fraction by Circumference → Arc Length l',
        title: 'Step 3: Multiply \$l = $fracTex \\times $circDisp = $minorDisp$uTex\$ (Major Arc = \$$majorDisp$uTex\$)!',
        description:
        '• **Target Arc Length:** **\$l = $fracTex \\times $circDisp = \\mathbf{$minorDisp$uTex}\$**.\n'
            '• **Complementary (${theta <= 180 ? "Major" : "Minor"}) Arc:** **\$l_{\\text{other}} = $circDisp - $minorDisp = \\mathbf{$majorDisp$uTex}\$** ✓!',
        mathLinesLaTeX: [
          'l = $fracTex \\times 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = \\mathbf{$minorDisp$uTex}',
          'l_{\\text{other}} = $circDisp - $minorDisp = \\mathbf{$majorDisp$uTex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Arc Length: } r = ${fmt(r)}$uTex, \\; \\theta = ${fmt(theta)}^\\circ';
    return ArcLengthResult(
      arcMode: 0,
      ruleRecallTitle: 'Arc Length Formula: l = (θ / 360°) × 2πr',
      ruleRecallBody:
      'Reduce the fraction **\$\\frac{\\theta}{360^\\circ}\$** to lowest terms first, then cancel **\$7\$** into **\$r\$** whenever **\$\\pi = \\frac{22}{7}\$**!',
      finalAnswersLaTeX: {
        'Arc Length (l)': '\\mathbf{$minorDisp$uTex}',
        'Complementary Arc': '$majorDisp$uTex',
        'Circumference (2πr)': '$circDisp$uTex',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; l = \\mathbf{$minorDisp$uTex}',
      ]),
      steps: steps,
      canvasData: ArcLengthCanvasData(
        totalSteps: steps.length,
        radiusVal: r,
        angleDeg: theta,
        minorArcVal: minorArc,
        majorArcVal: majorArc,
        circumferenceVal: circ,
        unit: u,
        isDiameterGiven: useDiameter,
        headerLaTeX: hTex,
        subHeaderLaTeX: 'l = $fracTex \\times 2\\pi r = \\mathbf{$minorDisp$uTex}',
        card1Title: 'Radius r',
        card1LaTeX: '${fmt(r)}$uTex',
        card2Title: 'Central Angle',
        card2LaTeX: '${fmt(theta)}^\\circ',
        card3Title: 'Arc Length l',
        card3LaTeX: '\\mathbf{$minorDisp$uTex}',
        bottomSummaryLaTeX:
        '\\text{Arc Length } l = \\mathbf{$minorDisp$uTex} \\quad (\\text{Other Arc} = $majorDisp$uTex)',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: REVERSE ANGLE SOLVER (Find θ given l and r/d)
  // ===========================================================================
  static ArcLengthResult _solveReverseAngle({
    required bool useDiameter,
    required int piMode,
    required String u,
    required String arcLenRaw,
    required String radOrDiamRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final double l = _parsePos(arcLenRaw, 'Arc Length l ($u)');
    final double rawDim = _parsePos(
      radOrDiamRaw,
      useDiameter ? 'Diameter d ($u)' : 'Radius r ($u)',
    );
    final double r = useDiameter ? rawDim / 2.0 : rawDim;
    final double d = 2.0 * r;
    final double pi = _piVal(piMode == 2 ? 0 : piMode);
    final String piTex = _piTex(piMode == 2 ? 0 : piMode);
    final double circ = 2.0 * pi * r;

    if (l > circ + 1e-6) {
      throw FormatException(
        'Arc length l (${fmt(l)} $u) cannot exceed the full circumference 2πr (${fmt(circ)} $u) for a single circle turn!',
      );
    }

    final double theta = (l * 360.0) / circ;
    final double majorArc = circ - l;

    final List<ArcLengthStep> steps = [
      ArcLengthStep(
        stepNumber: 1,
        ruleUsed: 'Convert Diameter to Radius & Find Circumference 2πr',
        title: useDiameter
            ? 'Step 1: Halve Diameter \$d = ${fmt(d)}$uTex\$ → \$r = ${fmt(r)}$uTex\$, Circumference \$2\\pi r = ${fmt(circ)}$uTex\$!'
            : 'Step 1: Compute Full Circumference \$2\\pi r = 2 \\times $piTex \\times ${fmt(r)} = ${fmt(circ)}$uTex\$!',
        description:
        '${useDiameter ? '• **Radius:** **\$r = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.\n' : ''}'
            '• **Full Circumference:** **\$2\\pi r = 2 \\times $piTex \\times ${fmt(r)} = \\mathbf{${fmt(circ)}$uTex}\$**.',
        mathLinesLaTeX: [
          if (useDiameter) 'r = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}$uTex}',
          '2\\pi r = 2 \\times $piTex \\times ${fmt(r)} = \\mathbf{${fmt(circ)}$uTex}',
        ],
        isRuleRecall: true,
      ),
      ArcLengthStep(
        stepNumber: 2,
        ruleUsed: 'Substitute Into l = (θ / 360°) × 2πr & Cross-Multiply',
        title: 'Step 2: Substitute \$l = ${fmt(l)}\$ and \$2\\pi r = ${fmt(circ)}\$ → \$\\theta = \\frac{${fmt(l)} \\times 360^\\circ}{${fmt(circ)}}\$!',
        description:
        '• Start from **\$\\frac{\\theta}{360^\\circ} = \\frac{l}{2\\pi r}\$**.\n'
            '• Multiply both sides by **\$360^\\circ\$**: **\$\\theta = \\frac{${fmt(l)} \\times 360^\\circ}{2 \\times $piTex \\times ${fmt(r)}}\$**.',
        mathLinesLaTeX: [
          '${fmt(l)} = \\frac{\\theta}{360^\\circ} \\times ${fmt(circ)}',
          '\\theta = \\frac{${fmt(l)} \\times 360^\\circ}{${fmt(circ)}}',
        ],
      ),
      ArcLengthStep(
        stepNumber: 3,
        ruleUsed: 'Simplify to Obtain Central Angle θ (°)',
        title: 'Step 3: Divide & Simplify → Central Angle \$\\theta = ${fmt(theta, maxDec: 1)}^\\circ\$!',
        description:
        '• **\$\\theta = \\frac{${fmt(l * 360.0)}}{${fmt(circ)}} = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ}\$** (nearest whole degree: **\$${theta.round()}^\\circ\$**) ✓!',
        mathLinesLaTeX: [
          '\\theta = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Find Central Angle θ: } l = ${fmt(l)}$uTex, \\; r = ${fmt(r)}$uTex';
    return ArcLengthResult(
      arcMode: 1,
      ruleRecallTitle: 'Making θ the Subject: θ = (l × 360°) ÷ (2πr)',
      ruleRecallBody:
      'Because **\$\\frac{\\theta}{360^\\circ} = \\frac{l}{2\\pi r}\$**, multiplying both sides by **\$360^\\circ\$** immediately gives **\$\\theta = \\frac{360^\\circ \\cdot l}{2\\pi r}\$**!',
      finalAnswersLaTeX: {
        'Central Angle (θ)': '\\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
        'Nearest Degree': '\\mathbf{${theta.round()}^\\circ}',
        'Circumference (2πr)': '${fmt(circ)}$uTex',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\theta = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
      ]),
      steps: steps,
      canvasData: ArcLengthCanvasData(
        totalSteps: steps.length,
        radiusVal: r,
        angleDeg: theta,
        minorArcVal: l,
        majorArcVal: majorArc,
        circumferenceVal: circ,
        unit: u,
        isDiameterGiven: useDiameter,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\theta = \\frac{${fmt(l)} \\times 360^\\circ}{${fmt(circ)}} = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
        card1Title: 'Arc Length l',
        card1LaTeX: '${fmt(l)}$uTex',
        card2Title: 'Radius r',
        card2LaTeX: '${fmt(r)}$uTex',
        card3Title: 'Angle θ',
        card3LaTeX: '\\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
        bottomSummaryLaTeX:
        '\\theta = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ} \\quad (l = ${fmt(l)}$uTex, \\; r = ${fmt(r)}$uTex)',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: REVERSE RADIUS SOLVER (Find r & d given l and θ)
  // ===========================================================================
  static ArcLengthResult _solveReverseRadius({
    required int piMode,
    required String u,
    required String arcLenRaw,
    required String angleRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final double l = _parsePos(arcLenRaw, 'Arc Length l ($u)');
    final double theta = _parsePos(angleRaw, 'Central Angle θ (°)');
    if (theta >= 360.0) {
      throw const FormatException('Central angle θ must be strictly less than 360°.');
    }

    final double pi = _piVal(piMode == 2 ? 0 : piMode);
    final String piTex = _piTex(piMode == 2 ? 0 : piMode);
    final double r = (l * 360.0) / (2.0 * pi * theta);
    final double d = 2.0 * r;
    final double circ = 2.0 * pi * r;
    final double majorArc = circ - l;

    final frac = _reduceAngleFraction(theta);
    final bool hasReducedFrac = frac.den > 0 && frac.den < 360;

    final List<ArcLengthStep> steps = [
      ArcLengthStep(
        stepNumber: 1,
        ruleUsed: 'Substitute Known l and θ Into l = (θ / 360°) × 2πr',
        title: hasReducedFrac
            ? 'Step 1: Reduce \$\\frac{${fmt(theta)}^\\circ}{360^\\circ} = \\frac{${frac.num}}{${frac.den}}\$ & Substitute \$l = ${fmt(l)}$uTex\$!'
            : 'Step 1: Substitute \$l = ${fmt(l)}$uTex\$, \$\\theta = ${fmt(theta)}^\\circ\$ & \$\\pi = $piTex\$!',
        description:
        '• **\$${fmt(l)} = ${hasReducedFrac ? "\\frac{${frac.num}}{${frac.den}}" : "\\frac{${fmt(theta)}}{360}"} \\times 2 \\times $piTex \\times r\$**.',
        mathLinesLaTeX: [
          '${fmt(l)} = ${hasReducedFrac ? "\\frac{${frac.num}}{${frac.den}}" : "\\frac{${fmt(theta)}^\\circ}{360^\\circ}"} \\times 2 \\times $piTex \\times r',
        ],
        isRuleRecall: true,
      ),
      ArcLengthStep(
        stepNumber: 2,
        ruleUsed: 'Cross-Multiply & Isolate Radius r',
        title: 'Step 2: Make \$r\$ the Subject → \$r = \\frac{${fmt(l)} \\times 360^\\circ}{2 \\times $piTex \\times ${fmt(theta)}^\\circ}\$!',
        description: piMode == 0
            ? '• Multiply both sides by **\$360 \\times 7\$** and divide by **\$${fmt(theta)} \\times 2 \\times 22\$**:\n'
            '• **\$r = \\frac{${fmt(l)} \\times 360 \\times 7}{${fmt(theta)} \\times 44} = \\mathbf{${fmt(r)}$uTex}\$**!'
            : '• **\$r = \\frac{${fmt(l)} \\times 360}{2 \\times $piTex \\times ${fmt(theta)}} = \\mathbf{${fmt(r)}$uTex}\$**!',
        mathLinesLaTeX: [
          if (piMode == 0)
            'r = \\frac{${fmt(l)} \\times 360 \\times 7}{${fmt(theta)} \\times 2 \\times 22} = \\mathbf{${fmt(r)}$uTex}'
          else
            'r = \\frac{${fmt(l)} \\times 360}{2 \\times $piTex \\times ${fmt(theta)}} = \\mathbf{${fmt(r)}$uTex}',
        ],
      ),
      ArcLengthStep(
        stepNumber: 3,
        ruleUsed: 'Diameter d = 2r & Full Circumference Check',
        title: 'Step 3: Compute Diameter \$d = 2(${fmt(r)}) = ${fmt(d)}$uTex\$!',
        description:
        '• **Diameter:** **\$d = 2r = 2(${fmt(r)}) = \\mathbf{${fmt(d)}$uTex}\$** (Full circumference **\$C = ${fmt(circ)}$uTex\$**) ✓!',
        mathLinesLaTeX: [
          'r = \\mathbf{${fmt(r)}$uTex}, \\qquad d = 2r = \\mathbf{${fmt(d)}$uTex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Find Radius r: } l = ${fmt(l)}$uTex, \\; \\theta = ${fmt(theta)}^\\circ';
    return ArcLengthResult(
      arcMode: 2,
      ruleRecallTitle: 'Making r the Subject: r = (l × 360°) ÷ (2πθ)',
      ruleRecallBody:
      'When **\$\\pi = \\frac{22}{7}\$**, remember that **\$7\$** moves to the **numerator** when dividing by **\$\\pi\$**: **\$r = \\frac{l \\times 360 \\times 7}{\\theta \\times 2 \\times 22}\$**!',
      finalAnswersLaTeX: {
        'Radius (r)': '\\mathbf{${fmt(r)}$uTex}',
        'Diameter (d)': '${fmt(d)}$uTex',
        'Circumference (2πr)': '${fmt(circ)}$uTex',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; r = \\mathbf{${fmt(r)}$uTex}, \\qquad d = \\mathbf{${fmt(d)}$uTex}',
      ]),
      steps: steps,
      canvasData: ArcLengthCanvasData(
        totalSteps: steps.length,
        radiusVal: r,
        angleDeg: theta,
        minorArcVal: l,
        majorArcVal: majorArc,
        circumferenceVal: circ,
        unit: u,
        headerLaTeX: hTex,
        subHeaderLaTeX: 'r = \\frac{${fmt(l)} \\times 360^\\circ}{2\\pi(${fmt(theta)}^\\circ)} = \\mathbf{${fmt(r)}$uTex}',
        card1Title: 'Arc Length l',
        card1LaTeX: '${fmt(l)}$uTex',
        card2Title: 'Angle θ',
        card2LaTeX: '${fmt(theta)}^\\circ',
        card3Title: 'Radius r',
        card3LaTeX: '\\mathbf{${fmt(r)}$uTex}',
        bottomSummaryLaTeX:
        'r = \\mathbf{${fmt(r)}$uTex}, \\quad d = \\mathbf{${fmt(d)}$uTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: PROPORTIONAL ARC & CIRCLE ANATOMY LAB (Example 1 & Activity 17.1)
  // ===========================================================================
  static ArcLengthResult _solveProportionalLab({
    required int piMode,
    required String u,
    required String radiusRaw,
    required String angleRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final double r = _parseOpt(radiusRaw, 14.0);
    final double theta = _parseOpt(angleRaw, 90.0).clamp(15.0, 345.0);
    final double pi = _piVal(piMode);
    final double circ = 2.0 * pi * r;
    final double minorArc = (theta / 360.0) * circ;
    final double majorArc = circ - minorArc;

    final List<ArcLengthStep> steps = [
      ArcLengthStep(
        stepNumber: 1,
        ruleUsed: 'Fundamental Proportionality of Arcs & Central Angles',
        title: 'Step 1: Verify That \$\\frac{\\text{Arc } PQ}{\\text{Circumference } 2\\pi r} = \\frac{\\theta}{360^\\circ}\$!',
        description:
        '• Drag the **Live Central Angle Slider** above the circle to sweep point **\$Q\$** around the circumference:\n'
            '  – **Minor Arc \$PQ\$** (Crimson Red) grows in direct proportion to **\$\\theta\$**.\n'
            '  – **Major Arc \$PXQ\$** (Indigo Blue) covers the remaining **\$360^\\circ - \\theta\$**.\n'
            '  – **Chord \$PQ\$** (Dashed Teal) cuts straight across the circle inside the arc!',
        mathLinesLaTeX: [
          '\\frac{l}{2\\pi r} = \\frac{\\theta}{360^\\circ} \\implies l = \\frac{\\theta}{360^\\circ} \\times 2\\pi r',
          'l_{\\text{minor}} + l_{\\text{major}} = 2\\pi r',
        ],
        isRuleRecall: true,
      ),
    ];

    final String hTex =
        '\\textbf{Proportional Arc Lab: } r = ${fmt(r)}$uTex \\; (2\\pi r = ${fmt(circ)}$uTex)';
    return ArcLengthResult(
      arcMode: 3,
      ruleRecallTitle: 'Why Arc Length Is Proportional to Central Angle (Activity 17.1)',
      ruleRecallBody:
      'Doubling the central angle **\$\\theta\$** doubles the arc length **\$l\$**! Use the live slider above the circle to watch **Minor Arc**, **Major Arc**, and **Chord** respond in real time.',
      finalAnswersLaTeX: {
        'Circumference (2πr)': '${fmt(circ)}$uTex',
        'Default Minor Arc': '${fmt(minorArc)}$uTex',
        'Default Major Arc': '${fmt(majorArc)}$uTex',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\frac{l}{2\\pi r} = \\frac{\\theta}{360^\\circ}, \\qquad l_{\\text{minor}} + l_{\\text{major}} = 2\\pi r',
      ]),
      steps: steps,
      canvasData: ArcLengthCanvasData(
        totalSteps: 1,
        radiusVal: r,
        angleDeg: theta,
        minorArcVal: minorArc,
        majorArcVal: majorArc,
        circumferenceVal: circ,
        unit: u,
        isInteractiveLab: true,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{Drag the Slider Above the Circle to Sweep Central Angle } \\theta',
        card1Title: 'Radius r',
        card1LaTeX: '${fmt(r)}$uTex',
        card2Title: 'Circumference',
        card2LaTeX: '${fmt(circ)}$uTex',
        card3Title: 'Identity',
        card3LaTeX: '\\frac{l}{2\\pi r} = \\frac{\\theta}{360^\\circ}',
        bottomSummaryLaTeX:
        '\\text{Crimson = Minor Arc } l, \\quad \\text{Indigo = Major Arc}, \\quad \\text{Dashed Teal = Chord } PQ',
      ),
    );
  }
}