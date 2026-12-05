import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'ratios_0_to_360_models.dart';

class Ratios0To360Logic {
  // ===========================================================================
  // FIXED INTERACTIVE TABLE 16.4 (Special Angles in All 4 Quadrants!)
  // Explicitly fixes the textbook's Q3 column header (`θ - 180°` -> `180° + θ`).
  // ===========================================================================
  static const List<SpecialQuadRow> table164Rows = [
    // 30° family (30°, 150°, 210°, 330°)
    SpecialQuadRow(
      label: 'sin',
      baseAngleDeg: 30,
      q1LaTeX: '+\\frac{1}{2}',
      q2LaTeX: '+\\frac{1}{2}',
      q3LaTeX: '-\\frac{1}{2}',
      q4LaTeX: '-\\frac{1}{2}',
    ),
    SpecialQuadRow(
      label: 'cos',
      baseAngleDeg: 30,
      q1LaTeX: '+\\frac{\\sqrt{3}}{2}',
      q2LaTeX: '-\\frac{\\sqrt{3}}{2}',
      q3LaTeX: '-\\frac{\\sqrt{3}}{2}',
      q4LaTeX: '+\\frac{\\sqrt{3}}{2}',
    ),
    SpecialQuadRow(
      label: 'tan',
      baseAngleDeg: 30,
      q1LaTeX: '+\\frac{1}{\\sqrt{3}} = \\frac{\\sqrt{3}}{3}',
      q2LaTeX: '-\\frac{1}{\\sqrt{3}} = -\\frac{\\sqrt{3}}{3}',
      q3LaTeX: '+\\frac{1}{\\sqrt{3}} = \\frac{\\sqrt{3}}{3}',
      q4LaTeX: '-\\frac{1}{\\sqrt{3}} = -\\frac{\\sqrt{3}}{3}',
    ),
    // 60° family (60°, 120°, 240°, 300°)
    SpecialQuadRow(
      label: 'sin',
      baseAngleDeg: 60,
      q1LaTeX: '+\\frac{\\sqrt{3}}{2}',
      q2LaTeX: '+\\frac{\\sqrt{3}}{2}',
      q3LaTeX: '-\\frac{\\sqrt{3}}{2}',
      q4LaTeX: '-\\frac{\\sqrt{3}}{2}',
    ),
    SpecialQuadRow(
      label: 'cos',
      baseAngleDeg: 60,
      q1LaTeX: '+\\frac{1}{2}',
      q2LaTeX: '-\\frac{1}{2}',
      q3LaTeX: '-\\frac{1}{2}',
      q4LaTeX: '+\\frac{1}{2}',
    ),
    SpecialQuadRow(
      label: 'tan',
      baseAngleDeg: 60,
      q1LaTeX: '+\\sqrt{3}',
      q2LaTeX: '-\\sqrt{3}',
      q3LaTeX: '+\\sqrt{3}',
      q4LaTeX: '-\\sqrt{3}',
    ),
    // 45° family (45°, 135°, 225°, 315°)
    SpecialQuadRow(
      label: 'sin',
      baseAngleDeg: 45,
      q1LaTeX: '+\\frac{1}{\\sqrt{2}} = \\frac{\\sqrt{2}}{2}',
      q2LaTeX: '+\\frac{1}{\\sqrt{2}} = \\frac{\\sqrt{2}}{2}',
      q3LaTeX: '-\\frac{1}{\\sqrt{2}} = -\\frac{\\sqrt{2}}{2}',
      q4LaTeX: '-\\frac{1}{\\sqrt{2}} = -\\frac{\\sqrt{2}}{2}',
    ),
    SpecialQuadRow(
      label: 'cos',
      baseAngleDeg: 45,
      q1LaTeX: '+\\frac{1}{\\sqrt{2}} = \\frac{\\sqrt{2}}{2}',
      q2LaTeX: '-\\frac{1}{\\sqrt{2}} = -\\frac{\\sqrt{2}}{2}',
      q3LaTeX: '-\\frac{1}{\\sqrt{2}} = -\\frac{\\sqrt{2}}{2}',
      q4LaTeX: '+\\frac{1}{\\sqrt{2}} = \\frac{\\sqrt{2}}{2}',
    ),
    SpecialQuadRow(
      label: 'tan',
      baseAngleDeg: 45,
      q1LaTeX: '+1',
      q2LaTeX: '-1',
      q3LaTeX: '+1',
      q4LaTeX: '-1',
    ),
  ];

  // ===========================================================================
  // CURATED SS1, WAEC & COWBELL MATHS PRESETS (Zero textbook page numbers)
  // ===========================================================================
  static const List<Ratios360Preset> examPresets = [
    // Mode 0: Projection & ASTC Proof Studio
    Ratios360Preset(
      chipLabel: "ASTC Proof Q1: All Positive (+x, +y)",
      ratioMode: 0,
      variant: 0,
    ),
    Ratios360Preset(
      chipLabel: "ASTC Proof Q2: Sine Only Positive (−x, +y)",
      ratioMode: 0,
      variant: 1,
    ),
    Ratios360Preset(
      chipLabel: "ASTC Proof Q3: Tangent Only Positive (−x, −y)",
      ratioMode: 0,
      variant: 2,
    ),
    Ratios360Preset(
      chipLabel: "ASTC Proof Q4: Cosine Only Positive (+x, −y)",
      ratioMode: 0,
      variant: 3,
    ),

    // Mode 1: Acute Equivalent & 4-Figure Evaluator (Examples 3 & 4)
    Ratios360Preset(
      chipLabel: "Acute Equiv (Q2): 120° → sin 60°, −cos 60°, −tan 60°",
      ratioMode: 1,
      variant: 0,
      p1: "120",
    ),
    Ratios360Preset(
      chipLabel: "Acute Equiv (Q3): 260° → −sin 80°, −cos 80°, +tan 80°",
      ratioMode: 1,
      variant: 0,
      p1: "260",
    ),
    Ratios360Preset(
      chipLabel: "Table Eval: cos 115° = −cos 65° = −0.4226",
      ratioMode: 1,
      variant: 2,
      p1: "115",
    ),
    Ratios360Preset(
      chipLabel: "Table Eval: sin 251° = −sin 71° = −0.9455",
      ratioMode: 1,
      variant: 1,
      p1: "251",
    ),
    Ratios360Preset(
      chipLabel: "Fixed Ex. 4c: cos(−154°) = cos 206° = −cos 26° = −0.8988",
      ratioMode: 1,
      variant: 2,
      p1: "-154",
    ),
    Ratios360Preset(
      chipLabel: "Table Eval: tan(−45°) = −tan 45° = −1",
      ratioMode: 1,
      variant: 3,
      p1: "-45",
    ),

    // Mode 2: Special Angles in All 4 Quadrants (Fixed Table 16.4)
    Ratios360Preset(
      chipLabel: "Table 16.4 (Fixed): Explore 30°/45°/60° in All 4 Quadrants!",
      ratioMode: 2,
      p1: "210",
    ),

    // Mode 3: Given One Ratio -> Exact Ratios & Expressions (Examples 5–6 & Ex. 16.1 #5–#10)
    Ratios360Preset(
      chipLabel: "Acute Ratio: sin θ = 3/5 → cos θ = 4/5, tan θ = 3/4",
      ratioMode: 3,
      variant: 0,
      domainMode: 0,
      exprPreset: 0,
      p1: "3/5",
    ),
    Ratios360Preset(
      chipLabel: "Decimal → Surd: cos x = 0.125 = 1/8 → Opp = 3√7",
      ratioMode: 3,
      variant: 1,
      domainMode: 0,
      exprPreset: 0,
      p1: "0.125",
    ),
    Ratios360Preset(
      chipLabel: "Negative Full-Circle!: sin x = −√3/2 → Q3 (240°) & Q4 (300°)",
      ratioMode: 3,
      variant: 0,
      domainMode: 1,
      exprPreset: 0,
      p1: "-√3/2",
    ),
    Ratios360Preset(
      chipLabel: "TRICK Question!: sin θ = cos θ → tan 2θ = tan 90° = ∞!",
      ratioMode: 3,
      variant: 2,
      domainMode: 1,
      exprPreset: 4,
      p1: "1",
    ),
    Ratios360Preset(
      chipLabel: "Given tan x = 2.5 → Find sin x & cos 2x",
      ratioMode: 3,
      variant: 2,
      domainMode: 0,
      exprPreset: 1,
      p1: "2.5",
    ),
    Ratios360Preset(
      chipLabel: "Given tan x = 0.4415 → Evaluate sin x + cos 2x",
      ratioMode: 3,
      variant: 2,
      domainMode: 0,
      exprPreset: 2,
      p1: "0.4415",
    ),
    Ratios360Preset(
      chipLabel: "Given cos θ = 0.6781 → Evaluate sin θ + tan θ (3 s.f.)",
      ratioMode: 3,
      variant: 1,
      domainMode: 0,
      exprPreset: 3,
      p1: "0.6781",
    ),

    // Mode 4: Cross-Ratio Equation Solver (Example 8 Cowbell Maths)
    Ratios360Preset(
      chipLabel: "Cowbell Maths: cos x = tan 39° → x ≈ 36° (and 324°)",
      ratioMode: 4,
      variant: 1,
      rhsFn: 2,
      p1: "39",
    ),
    Ratios360Preset(
      chipLabel: "Cross-Ratio: sin x = cos 60° → x = 30° & 150°",
      ratioMode: 4,
      variant: 0,
      rhsFn: 1,
      p1: "60",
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

  static String fmt4(double v) =>
      v.abs() < 1e-9 ? '0.0000' : v.toStringAsFixed(4);

  static String fmtSigFigs(double v, int sigFigs) {
    if (v.abs() < 1e-9) return '0';
    final double av = v.abs();
    final int d = (math.log(av) / math.ln10).floor() + 1;
    final int dec = math.max(0, sigFigs - d);
    return v.toStringAsFixed(dec);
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

  static String _exactSqrtLaTeX(int sqVal) {
    if (sqVal <= 0) return '0';
    int outC = 1, rem = sqVal;
    for (int f = 2; f * f <= rem; f++) {
      while (rem % (f * f) == 0) {
        outC *= f;
        rem ~/= (f * f);
      }
    }
    if (rem == 1) return '$outC';
    if (outC == 1) return '\\sqrt{$rem}';
    return '$outC\\sqrt{$rem}';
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
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|=|≠|≤|≥|²|√|Δ|θ|α|∞)');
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
          case 'α':
            out.write('\\alpha');
            break;
          case '∞':
            out.write('\\infty');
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

  static double _parseAngle(String raw, String name) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll('−', '-')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter an angle in degrees for $name.');
    }
    final double? v = double.tryParse(s);
    if (v == null) {
      throw FormatException('"$raw" is not a valid angle in degrees.');
    }
    if (v < -1080.0 || v > 1080.0) {
      throw const FormatException('Please keep angles between −1080° and +1080°.');
    }
    return v;
  }

  /// Parses signed numeric, fraction, OR surd ratio (e.g. `-√3/2`, `3/5`, `0.125`, `2.5`, `-1/√2`).
  static ({double value, bool isExactSurd, String rawTex, int? numInt, int? denInt})
  _parseSignedTrigRatio(String raw, String name) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('−', '-')
        .replaceAll(' ', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a ratio value for $name (e.g. 3/5, 0.125, or -√3/2).');
    }

    int sign = 1;
    if (s.startsWith('-')) {
      sign = -1;
      s = s.substring(1);
    } else if (s.startsWith('+')) {
      s = s.substring(1);
    }

    // Special surd shortcuts: √3/2, 1/√2, √2/2, 1/√3, √3/3, √3
    final String signStr = sign < 0 ? '-' : '';
    if (s == 'sqrt(3)/2') {
      return (value: sign * math.sqrt(3) / 2.0, isExactSurd: true, rawTex: '$signStr\\frac{\\sqrt{3}}{2}', numInt: null, denInt: null);
    }
    if (s == 'sqrt(2)/2' || s == '1/sqrt(2)') {
      return (value: sign * math.sqrt(2) / 2.0, isExactSurd: true, rawTex: '$signStr\\frac{\\sqrt{2}}{2}', numInt: null, denInt: null);
    }
    if (s == '1/sqrt(3)' || s == 'sqrt(3)/3') {
      return (value: sign * math.sqrt(3) / 3.0, isExactSurd: true, rawTex: '$signStr\\frac{\\sqrt{3}}{3}', numInt: null, denInt: null);
    }
    if (s == 'sqrt(3)') {
      return (value: sign * math.sqrt(3), isExactSurd: true, rawTex: '$signStr\\sqrt{3}', numInt: null, denInt: null);
    }

    // Standard rational fraction a/b
    if (s.contains('/')) {
      final parts = s.split('/');
      if (parts.length == 2) {
        final double? a = double.tryParse(parts[0]);
        final double? b = double.tryParse(parts[1]);
        if (a != null && b != null && a > 0 && b > 0) {
          final int nI = (a * 1000).round();
          final int dI = (b * 1000).round();
          final int g = _gcd(nI, dI);
          final int rn = nI ~/ g, rd = dI ~/ g;
          return (
          value: sign * (a / b),
          isExactSurd: false,
          rawTex: rd == 1 ? '$signStr$rn' : '$signStr\\frac{$rn}{$rd}',
          numInt: rn,
          denInt: rd,
          );
        }
      }
      throw FormatException('Could not parse fraction "$raw". Use format like 3/5 or -√3/2.');
    }

    // Decimal or whole number
    final double? v = double.tryParse(s);
    if (v == null || v <= 0) {
      throw FormatException('"$raw" must be a non-zero number, fraction, or surd.');
    }
    int scale = 1;
    if (s.contains('.')) {
      final int decs = s.split('.')[1].length.clamp(1, 4);
      for (int i = 0; i < decs; i++) {
        scale *= 10;
      }
    }
    final int nI = (v * scale).round();
    final int g = _gcd(nI, scale);
    final int rn = nI ~/ g, rd = scale ~/ g;
    return (
    value: sign * v,
    isExactSurd: false,
    rawTex: '$signStr$s',
    numInt: (rd <= 200) ? rn : null,
    denInt: (rd <= 200) ? rd : null,
    );
  }

  static ({
  int turns,
  double principalDeg,
  int quadrant,
  String quadName,
  double acuteDeg,
  String acuteEqLaTeX,
  String astcLabel,
  }) _analyzeAngle(double theta) {
    final int turns = (theta / 360.0).floor();
    double p = theta - turns * 360.0;
    if ((p - 360.0).abs() < 1e-7 || p.abs() < 1e-7) p = 0.0;

    if ((p - 0.0).abs() < 1e-6) {
      return (turns: turns, principalDeg: 0, quadrant: 0, quadName: 'Positive x-Axis (0°)', acuteDeg: 0, acuteEqLaTeX: '\\alpha = 0^\\circ', astcLabel: 'Axis Boundary');
    }
    if ((p - 90.0).abs() < 1e-6) {
      return (turns: turns, principalDeg: 90, quadrant: 0, quadName: 'Positive y-Axis (90°)', acuteDeg: 90, acuteEqLaTeX: '\\alpha = 90^\\circ', astcLabel: 'Axis Boundary');
    }
    if ((p - 180.0).abs() < 1e-6) {
      return (turns: turns, principalDeg: 180, quadrant: 0, quadName: 'Negative x-Axis (180°)', acuteDeg: 0, acuteEqLaTeX: '\\alpha = 0^\\circ', astcLabel: 'Axis Boundary');
    }
    if ((p - 270.0).abs() < 1e-6) {
      return (turns: turns, principalDeg: 270, quadrant: 0, quadName: 'Negative y-Axis (270°)', acuteDeg: 90, acuteEqLaTeX: '\\alpha = 90^\\circ', astcLabel: 'Axis Boundary');
    }

    if (p < 90.0) {
      return (
      turns: turns,
      principalDeg: p,
      quadrant: 1,
      quadName: '1st Quadrant (0°–90°)',
      acuteDeg: p,
      acuteEqLaTeX: '\\alpha = ${fmt(p)}^\\circ',
      astcLabel: 'All (+sin, +cos, +tan)',
      );
    } else if (p < 180.0) {
      final double a = 180.0 - p;
      return (
      turns: turns,
      principalDeg: p,
      quadrant: 2,
      quadName: '2nd Quadrant (90°–180°)',
      acuteDeg: a,
      acuteEqLaTeX: '\\alpha = 180^\\circ - ${fmt(p)}^\\circ = \\mathbf{${fmt(a)}^\\circ}',
      astcLabel: 'Sine Only (+sin, −cos, −tan)',
      );
    } else if (p < 270.0) {
      final double a = p - 180.0;
      return (
      turns: turns,
      principalDeg: p,
      quadrant: 3,
      quadName: '3rd Quadrant (180°–270°)',
      acuteDeg: a,
      acuteEqLaTeX: '\\alpha = ${fmt(p)}^\\circ - 180^\\circ = \\mathbf{${fmt(a)}^\\circ}',
      astcLabel: 'Tangent Only (−sin, −cos, +tan)',
      );
    } else {
      final double a = 360.0 - p;
      return (
      turns: turns,
      principalDeg: p,
      quadrant: 4,
      quadName: '4th Quadrant (270°–360°)',
      acuteDeg: a,
      acuteEqLaTeX: '\\alpha = 360^\\circ - ${fmt(p)}^\\circ = \\mathbf{${fmt(a)}^\\circ}',
      astcLabel: 'Cosine Only (−sin, +cos, −tan)',
      );
    }
  }

  static String? _exactSpecialLaTeX(String fn, double principalDeg) {
    final double r = principalDeg % 360.0;
    final int? exactInt = (r - r.roundToDouble()).abs() < 1e-6 ? r.round() : null;
    if (exactInt == null) return null;
    final int norm = exactInt % 360;
    if (norm % 30 != 0 && norm % 45 != 0) return null;
    if (norm == 0) return fn == 'cos' ? '1' : '0';
    if (norm == 90) return fn == 'sin' ? '1' : (fn == 'cos' ? '0' : '\\infty');
    if (norm == 180) return fn == 'cos' ? '-1' : '0';
    if (norm == 270) return fn == 'sin' ? '-1' : (fn == 'cos' ? '0' : '\\infty');

    final info = _analyzeAngle(norm.toDouble());
    final int alpha = info.acuteDeg.round();
    final int q = info.quadrant;
    final bool isPos = q == 1 ||
        (q == 2 && fn == 'sin') ||
        (q == 3 && fn == 'tan') ||
        (q == 4 && fn == 'cos');
    final String sign = isPos ? '' : '-';
    late String mag;
    if (alpha == 30) {
      mag = fn == 'sin' ? '\\frac{1}{2}' : (fn == 'cos' ? '\\frac{\\sqrt{3}}{2}' : '\\frac{\\sqrt{3}}{3}');
    } else if (alpha == 45) {
      mag = fn == 'tan' ? '1' : '\\frac{\\sqrt{2}}{2}';
    } else {
      mag = fn == 'sin' ? '\\frac{\\sqrt{3}}{2}' : (fn == 'cos' ? '\\frac{1}{2}' : '\\sqrt{3}');
    }
    return '$sign$mag';
  }

  /// Builds a rich Cartesian projection scene showing P(x, y), horizontal OR = ±x,
  /// vertical OQ = ±y, dashed rectangle PR & PQ, and optional second ray OP₂!
  static Ratios360CanvasData _buildProjectionScene({
    required double primaryRawDeg,
    double? secondaryDeg,
    required int totalSteps,
    required String headerLaTeX,
    required String subHeaderLaTeX,
    required String card1Title,
    required String card1LaTeX,
    required String card2Title,
    required String card2LaTeX,
    required String card3Title,
    required String card3LaTeX,
    required String bottomSummaryLaTeX,
    bool symbolicCoords = false,
  }) {
    final info1 = _analyzeAngle(primaryRawDeg);
    final double pRad = _degToRad(info1.principalDeg);
    final double px = math.cos(pRad);
    final double py = math.sin(pRad);

    final List<int> hlQuads = [
      if (info1.quadrant > 0) info1.quadrant,
    ];
    final List<Ratios360FilledRegion> fills = [];
    final List<Ratios360Point> pts = [
      const Ratios360Point(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: -12, labelDy: 14),
      Ratios360Point(
        x: px,
        y: py,
        label: symbolicCoords
            ? 'P(${px >= 0 ? "+x" : "−x"}, ${py >= 0 ? "+y" : "−y"})'
            : (secondaryDeg != null ? 'P₁' : 'P'),
        stepIndex: 1,
        labelDx: px >= 0 ? 22 : -22,
        labelDy: py >= 0 ? -14 : 16,
        isHighlight: true,
      ),
    ];

    final List<Ratios360Line> lines = [
      Ratios360Line(
        x1: 0,
        y1: 0,
        x2: px,
        y2: py,
        stepIndex: 1,
        role: Ratios360LayerRole.radiusOp,
        arrowEnd: true,
        midLabel: 'r > 0',
        labelOffsetX: px >= 0 ? -16 : 16,
        labelOffsetY: py >= 0 ? -12 : 12,
        activeOnSteps: const [1, 2],
      ),
    ];

    final List<Ratios360Spiral> spirals = [
      Ratios360Spiral(
        startRadius: 0.20,
        endRadius: primaryRawDeg.abs() > 360 ? 0.52 : 0.36,
        totalSweepDeg: primaryRawDeg,
        stepIndex: 1,
        role: Ratios360LayerRole.angleArc,
        label: '${fmt(primaryRawDeg)}°',
        activeOnSteps: const [1],
      ),
    ];

    final List<Ratios360Arc> arcs = [];
    final List<Ratios360RightAngle> rAngles = [];

    if (info1.quadrant >= 1 && info1.quadrant <= 4) {
      fills.add(Ratios360FilledRegion(
        vertices: [(x: 0, y: 0), (x: px, y: 0), (x: px, y: py)],
        stepIndex: 1,
        role: Ratios360LayerRole.projX,
        activeOnSteps: const [2, 3],
      ));
      pts.add(Ratios360Point(x: px, y: 0, label: 'R', stepIndex: 1, labelDx: 0, labelDy: py >= 0 ? 16 : -16));
      pts.add(Ratios360Point(x: 0, y: py, label: 'Q', stepIndex: 1, labelDx: px >= 0 ? -14 : 14, labelDy: 0));

      // Horizontal projection OR = ±x & vertical projection PR = ±y (and dashed PQ to y-axis!)
      lines.add(Ratios360Line(
        x1: 0,
        y1: 0,
        x2: px,
        y2: 0,
        stepIndex: 1,
        role: Ratios360LayerRole.projX,
        midLabel: symbolicCoords ? (px >= 0 ? '+x' : '−x') : 'x=${fmt4(px)}',
        labelOffsetY: py >= 0 ? 18 : -16,
        activeOnSteps: const [2],
      ));
      lines.add(Ratios360Line(
        x1: px,
        y1: 0,
        x2: px,
        y2: py,
        stepIndex: 1,
        role: Ratios360LayerRole.projY,
        isDashed: true,
        midLabel: symbolicCoords ? (py >= 0 ? '+y' : '−y') : 'y=${fmt4(py)}',
        labelOffsetX: px >= 0 ? 34 : -34,
        labelOffsetY: 0,
        activeOnSteps: const [2],
      ));
      lines.add(Ratios360Line(
        x1: 0,
        y1: py,
        x2: px,
        y2: py,
        stepIndex: 1,
        role: Ratios360LayerRole.guideline,
        isDashed: true,
      ));
      rAngles.add(Ratios360RightAngle(
        vx: px,
        vy: 0,
        angle1Rad: px >= 0 ? math.pi : 0.0,
        angle2Rad: py >= 0 ? math.pi / 2 : -math.pi / 2,
        sizeWorld: 0.13,
        stepIndex: 1,
      ));

      final double alphaRad = _degToRad(info1.acuteDeg);
      final double startA = info1.quadrant == 1
          ? 0.0
          : (info1.quadrant == 2
          ? math.pi - alphaRad
          : (info1.quadrant == 3 ? math.pi : 2 * math.pi - alphaRad));
      arcs.add(Ratios360Arc(
        cx: 0,
        cy: 0,
        radius: 0.50,
        startAngleRad: startA,
        sweepAngleRad: alphaRad,
        stepIndex: 1,
        role: Ratios360LayerRole.angleArc,
        label: 'α=${fmt(info1.acuteDeg)}°',
        labelRadiusOffset: 0.24,
        activeOnSteps: const [2, 3],
      ));
    }

    // Optional second solution ray (e.g. Mode 3 Full-Circle or Mode 4 Cross-Ratio!)
    if (secondaryDeg != null) {
      final info2 = _analyzeAngle(secondaryDeg);
      if (info2.quadrant > 0 && !hlQuads.contains(info2.quadrant)) {
        hlQuads.add(info2.quadrant);
      }
      final double r2 = _degToRad(info2.principalDeg);
      final double p2x = math.cos(r2), p2y = math.sin(r2);
      lines.add(Ratios360Line(
        x1: 0,
        y1: 0,
        x2: p2x,
        y2: p2y,
        stepIndex: math.min(totalSteps, 3),
        role: Ratios360LayerRole.secondRay,
        arrowEnd: true,
        activeOnSteps: [math.min(totalSteps, 3), totalSteps],
      ));
      lines.add(Ratios360Line(
        x1: p2x,
        y1: p2y,
        x2: p2x,
        y2: 0,
        stepIndex: math.min(totalSteps, 3),
        role: Ratios360LayerRole.secondRay,
        isDashed: true,
      ));
      pts.add(Ratios360Point(
        x: p2x,
        y: p2y,
        label: 'P₂ (${fmt(info2.principalDeg, maxDec: 1)}°)',
        stepIndex: math.min(totalSteps, 3),
        labelDx: p2x >= 0 ? 28 : -28,
        labelDy: p2y >= 0 ? -14 : 16,
        isHighlight: true,
      ));
    }

    return Ratios360CanvasData(
      totalSteps: totalSteps,
      highlightQuadrants: hlQuads,
      showAstcBadges: true,
      fills: fills,
      points: pts,
      lines: lines,
      spirals: spirals,
      arcs: arcs,
      rightAngles: rAngles,
      headerLaTeX: headerLaTeX,
      subHeaderLaTeX: subHeaderLaTeX,
      card1Title: card1Title,
      card1LaTeX: card1LaTeX,
      card2Title: card2Title,
      card2LaTeX: card2LaTeX,
      card3Title: card3Title,
      card3LaTeX: card3LaTeX,
      bottomSummaryLaTeX: bottomSummaryLaTeX,
    );
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<Ratios360Step> steps,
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
  static Ratios360Result solve({
    required int ratioMode,
    int variant = 0,
    int domainMode = 0,
    int exprPreset = 0,
    int rhsFn = 2,
    String p1Raw = '',
  }) {
    try {
      switch (ratioMode) {
        case 0:
          return _solveProjectionAstcStudio(variant: variant, p1Raw: p1Raw);
        case 1:
          return _solveAcuteEquivEvaluator(variant: variant, p1Raw: p1Raw);
        case 2:
          return _solveTable164Explorer(p1Raw: p1Raw);
        case 3:
          return _solveGivenOneRatio(
            variant: variant,
            domainMode: domainMode,
            exprPreset: exprPreset,
            p1Raw: p1Raw,
          );
        case 4:
          return _solveCrossRatioEquation(
            lhsFn: variant,
            rhsFn: rhsFn,
            p1Raw: p1Raw,
          );
        default:
          return Ratios360Result.error(
            ratioMode: ratioMode,
            variant: variant,
            message: 'Unknown Ratios 0° to 360° mode.',
          );
      }
    } catch (e) {
      return Ratios360Result.error(
        ratioMode: ratioMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your angle or trig ratio input and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: UNIT-CIRCLE PROJECTION & ASTC SIGN PROOF STUDIO (Figs. 16.7–16.10, Table 16.3)
  // ===========================================================================
  static Ratios360Result _solveProjectionAstcStudio({
    required int variant, // 0=Q1, 1=Q2, 2=Q3, 3=Q4
    required String p1Raw,
  }) {
    final List<double> defaultDegs = const [38.0, 142.0, 218.0, 322.0];
    final double theta = p1Raw.trim().isEmpty
        ? defaultDegs[variant.clamp(0, 3)]
        : _parseAngle(p1Raw, 'Angle θ (°)');
    final info = _analyzeAngle(theta);
    final int q = info.quadrant == 0 ? (variant + 1).clamp(1, 4) : info.quadrant;

    final bool xPos = q == 1 || q == 4;
    final bool yPos = q == 1 || q == 2;
    final String xSym = xPos ? '+x' : '-x';
    final String ySym = yPos ? '+y' : '-y';
    final String sinSign = yPos ? '+' : '-';
    final String cosSign = xPos ? '+' : '-';
    final String tanSign = (xPos == yPos) ? '+' : '-';

    final String tanProof = (q == 3)
        ? '\\tan\\theta = \\frac{-y}{-x} = +\\frac{y}{x} = +\\tan\\alpha \\; (\\text{Minus } \\div \\text{ Minus} = +!)'
        : '\\tan\\theta = \\frac{$ySym}{$xSym} = $tanSign\\frac{y}{x} = $tanSign\\tan\\alpha';

    final List<Ratios360Step> steps = [
      Ratios360Step(
        stepNumber: 1,
        ruleUsed: 'Cartesian Projections (OR on Ox, OQ on Oy, Radius r > 0 Always!)',
        title: 'Step 1: Read the Signs of Projections \$x\$ and \$y\$ in **Quadrant $q**!',
        description:
        '• Radius **\$r = |OP|\$** is a pure distance from the origin, so **\$r\$ is ALWAYS POSITIVE (\$r > 0\$)**!\n'
            '• In **Quadrant $q**, point **\$P($xSym, $ySym)\$** has horizontal projection **\$OR = $xSym\$** (${xPos ? "right of origin" : "left of origin"}) and vertical projection **\$OQ = $ySym\$** (${yPos ? "above x-axis" : "below x-axis"})!\n'
            '• *(Clarity Fix: we call the full angle **\$\\theta = ${fmt(info.principalDeg)}^\\circ\$** and the acute triangle angle **\$\\alpha = ${fmt(info.acuteDeg)}^\\circ\$** so they never get mixed up!)*',
        mathLinesLaTeX: [
          '\\text{Point } P($xSym, $ySym), \\qquad r > 0 \\text{ (always positive!)}',
          info.acuteEqLaTeX,
        ],
        isRuleRecall: true,
      ),
      Ratios360Step(
        stepNumber: 2,
        ruleUsed: 'Derive Exact Signs of sin θ, cos θ & tan θ From (x, y, r)!',
        title: 'Step 2: Substitute \$$xSym, $ySym\$ Into \$\\sin\\theta=\\frac{y}{r}, \\; \\cos\\theta=\\frac{x}{r}, \\; \\tan\\theta=\\frac{y}{x}\$!',
        description:
        '• **Sine:** **\$\\sin\\theta = \\frac{$ySym}{r} = $sinSign\\sin\\alpha\$** → **${yPos ? "POSITIVE (+)" : "NEGATIVE (−)"}**.\n'
            '• **Cosine:** **\$\\cos\\theta = \\frac{$xSym}{r} = $cosSign\\cos\\alpha\$** → **${xPos ? "POSITIVE (+)" : "NEGATIVE (−)"}**.\n'
            '• **Tangent:** **\$$tanProof\$** → **${xPos == yPos ? "POSITIVE (+)" : "NEGATIVE (−)"}**!',
        mathLinesLaTeX: [
          '\\sin\\theta = \\frac{$ySym}{r} = \\mathbf{$sinSign\\sin\\alpha}',
          '\\cos\\theta = \\frac{$xSym}{r} = \\mathbf{$cosSign\\cos\\alpha}',
          tanProof,
        ],
      ),
      Ratios360Step(
        stepNumber: 3,
        ruleUsed: 'ASTC Master Memory Map (Table 16.3)',
        title: 'Step 3: Lock In the Quadrant $q ASTC Rule — **${info.astcLabel}**!',
        description:
        '• Reading anticlockwise from Q1 → Q2 → Q3 → Q4 gives **A – S – T – C** (*"All Students Take Coffee"* / *"Add Sugar To Coffee"*):\n'
            '  – **Q1 (A):** **All** positive • **Q2 (S):** **Sin** only • **Q3 (T):** **Tan** only • **Q4 (C):** **Cos** only!',
        mathLinesLaTeX: ['\\text{Quadrant $q Summary: } \\mathbf{\\text{${_escTexText(info.astcLabel)}}}'],
      ),
    ];

    final String hTex = '\\textbf{Projection \\& ASTC Proof (Q$q): } P($xSym, $ySym), \\; \\theta = ${fmt(info.principalDeg)}^\\circ';
    return Ratios360Result(
      ratioMode: 0,
      variant: q - 1,
      ruleRecallTitle: 'Why ASTC Works: r Is Always Positive, So Only x and y Flip Signs!',
      ruleRecallBody:
      'Because **\$\\sin\\theta = \\frac{y}{r}\$**, **\$\\cos\\theta = \\frac{x}{r}\$**, and **\$\\tan\\theta = \\frac{y}{x}\$**, the sign of every trig ratio comes straight from the **\$+ / -\$** sign of **\$x\$** and **\$y\$** in that quadrant!',
      showTable163Astc: true,
      finalAnswersLaTeX: {
        'Coordinates P(x, y)': '($xSym, \\; $ySym)',
        'sin θ': '\\mathbf{$sinSign\\sin(${fmt(info.acuteDeg)}^\\circ)}',
        'cos θ': '\\mathbf{$cosSign\\cos(${fmt(info.acuteDeg)}^\\circ)}',
        'tan θ': '\\mathbf{$tanSign\\tan(${fmt(info.acuteDeg)}^\\circ)}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{Q$q: } \\sin\\theta=$sinSign\\sin\\alpha, \\; \\cos\\theta=$cosSign\\cos\\alpha, \\; \\tan\\theta=$tanSign\\tan\\alpha',
      ]),
      steps: steps,
      canvasData: _buildProjectionScene(
        primaryRawDeg: theta,
        totalSteps: steps.length,
        symbolicCoords: true,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{${_escTexText(info.astcLabel)}}',
        card1Title: 'sin θ = y/r',
        card1LaTeX: '\\mathbf{$sinSign\\sin\\alpha}',
        card2Title: 'cos θ = x/r',
        card2LaTeX: '\\mathbf{$cosSign\\cos\\alpha}',
        card3Title: 'tan θ = y/x',
        card3LaTeX: '\\mathbf{$tanSign\\tan\\alpha}',
        bottomSummaryLaTeX: '\\text{Quadrant $q: } \\mathbf{\\text{${_escTexText(info.astcLabel)}}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: ACUTE EQUIVALENT & 4-FIGURE TABLE EVALUATOR (Examples 3 & 4)
  // Fixes Example 3b & Example 4c textbook slips cleanly!
  // ===========================================================================
  static Ratios360Result _solveAcuteEquivEvaluator({
    required int variant, // 0=All 3, 1=sin, 2=cos, 3=tan
    required String p1Raw,
  }) {
    final double theta = _parseAngle(p1Raw, 'Angle θ (°)');
    final info = _analyzeAngle(theta);
    final double rad = _degToRad(theta);
    final bool tanUndef = (info.principalDeg - 90.0).abs() < 1e-6 ||
        (info.principalDeg - 270.0).abs() < 1e-6;

    final double sinV = math.sin(rad);
    final double cosV = tanUndef ? 0.0 : math.cos(rad);
    final double? tanV = tanUndef ? null : math.tan(rad);

    final String sinSign = (info.quadrant == 1 || info.quadrant == 2) ? '+' : '-';
    final String cosSign = (info.quadrant == 1 || info.quadrant == 4) ? '+' : '-';
    final String tanSign = (info.quadrant == 1 || info.quadrant == 3) ? '+' : '-';

    final String? sinEx = _exactSpecialLaTeX('sin', info.principalDeg);
    final String? cosEx = _exactSpecialLaTeX('cos', info.principalDeg);
    final String? tanEx = _exactSpecialLaTeX('tan', info.principalDeg);

    final List<Ratios360Step> steps = [
      Ratios360Step(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Principal Angle [0°, 360°) & Quadrant',
        title: 'Step 1: ${info.turns != 0 ? "Convert \$${fmt(theta)}^\\circ\$ to Principal \$\\theta_p = ${fmt(info.principalDeg)}^\\circ\$ & " : ""}Identify **${info.quadName}**!',
        description: info.turns == 0
            ? '• **\$${fmt(theta)}^\\circ\$** sits in **${info.quadName}** (**${info.astcLabel}**).'
            : '• Adjust by full **\$360^\\circ\$** turn(s): **\$${fmt(theta)}^\\circ ${info.turns < 0 ? "+ ${-info.turns * 360}^\\circ" : "- ${info.turns * 360}^\\circ"} = \\mathbf{${fmt(info.principalDeg)}^\\circ}\$** (**${info.quadName}**)!',
        mathLinesLaTeX: [
          if (info.turns != 0)
            '\\theta_p = ${fmt(theta)}^\\circ ${info.turns < 0 ? "+ ${-info.turns * 360}^\\circ" : "- ${info.turns * 360}^\\circ"} = \\mathbf{${fmt(info.principalDeg)}^\\circ}',
          '\\text{Location: } \\mathbf{\\text{${_escTexText(info.quadName)}}}',
        ],
        isRuleRecall: true,
      ),
      Ratios360Step(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Exact Related Acute Angle α (Always to x-Axis!)',
        title: 'Step 2: Calculate Related Acute Angle \$\\alpha = ${fmt(info.acuteDeg)}^\\circ\$!',
        description:
        '• Subtract from **\$180^\\circ\$** or **\$360^\\circ\$** (whichever horizontal axis is closest!) so there is zero confusion:',
        mathLinesLaTeX: [info.acuteEqLaTeX],
      ),
    ];

    final List<String> step3Lines = [];
    final StringBuffer step3Desc = StringBuffer();
    final Map<String, String> answers = {};

    if (variant == 0 || variant == 1) {
      final String eq = info.quadrant > 0
          ? '\\sin(${fmt(theta)}^\\circ) = $sinSign\\sin(${fmt(info.acuteDeg)}^\\circ) = ${sinEx != null ? "$sinEx \\approx " : ""}\\mathbf{${fmt4(sinV)}}'
          : '\\sin(${fmt(theta)}^\\circ) = \\mathbf{${sinEx ?? fmt4(sinV)}}';
      step3Lines.add(eq);
      step3Desc.writeln('• **\$$eq\$**');
      answers['sin(${fmt(theta)}°)'] = sinEx != null
          ? '\\mathbf{$sinEx} \\; (${fmt4(sinV)})'
          : '$sinSign\\sin ${fmt(info.acuteDeg)}^\\circ = \\mathbf{${fmt4(sinV)}}';
    }
    if (variant == 0 || variant == 2) {
      final String eq = info.quadrant > 0
          ? '\\cos(${fmt(theta)}^\\circ) = $cosSign\\cos(${fmt(info.acuteDeg)}^\\circ) = ${cosEx != null ? "$cosEx \\approx " : ""}\\mathbf{${fmt4(cosV)}}'
          : '\\cos(${fmt(theta)}^\\circ) = \\mathbf{${cosEx ?? fmt4(cosV)}}';
      step3Lines.add(eq);
      step3Desc.writeln('• **\$$eq\$**');
      answers['cos(${fmt(theta)}°)'] = cosEx != null
          ? '\\mathbf{$cosEx} \\; (${fmt4(cosV)})'
          : '$cosSign\\cos ${fmt(info.acuteDeg)}^\\circ = \\mathbf{${fmt4(cosV)}}';
    }
    if (variant == 0 || variant == 3) {
      final String eq = tanV == null
          ? '\\tan(${fmt(theta)}^\\circ) = \\mathbf{\\infty \\; (\\text{Undefined})}'
          : (info.quadrant > 0
          ? '\\tan(${fmt(theta)}^\\circ) = $tanSign\\tan(${fmt(info.acuteDeg)}^\\circ) = ${tanEx != null ? "$tanEx \\approx " : ""}\\mathbf{${fmt4(tanV)}}'
          : '\\tan(${fmt(theta)}^\\circ) = \\mathbf{${tanEx ?? fmt4(tanV)}}');
      step3Lines.add(eq);
      step3Desc.writeln('• **\$$eq\$**');
      answers['tan(${fmt(theta)}°)'] = tanV == null
          ? '\\mathbf{\\infty \\; (\\text{Undefined})}'
          : (tanEx != null
          ? '\\mathbf{$tanEx} \\; (${fmt4(tanV)})'
          : '$tanSign\\tan ${fmt(info.acuteDeg)}^\\circ = \\mathbf{${fmt4(tanV)}}');
    }

    steps.add(Ratios360Step(
      stepNumber: 3,
      ruleUsed: 'Step 3 — Attach ASTC Sign & Evaluate From 4-Figure Tables!',
      title: 'Step 3: Write Exact Acute Equivalent & Evaluate to 4 Decimal Places!',
      description: step3Desc.toString().trim(),
      mathLinesLaTeX: step3Lines,
    ));

    final String hTex = '\\textbf{Acute Equivalent \\& Table Eval: } \\theta = ${fmt(theta)}^\\circ';
    return Ratios360Result(
      ratioMode: 1,
      variant: variant,
      ruleRecallTitle: '3-Step Universal Recipe: (1) Quadrant → (2) Acute α → (3) ASTC Sign & Table!',
      ruleRecallBody:
      'Never skip writing the acute equivalent first (e.g. **\$\\cos 115^\\circ = -\\cos(180^\\circ - 115^\\circ) = -\\cos 65^\\circ\$**) before looking up the 4-figure table!',
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, steps, step3Lines),
      steps: steps,
      canvasData: _buildProjectionScene(
        primaryRawDeg: theta,
        totalSteps: steps.length,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\theta_p = ${fmt(info.principalDeg)}^\\circ \\; (\\text{${_escTexText(info.quadName)}}), \\; \\alpha = ${fmt(info.acuteDeg)}^\\circ',
        card1Title: 'Quadrant',
        card1LaTeX: info.quadrant > 0 ? '\\mathbf{Q${info.quadrant}}' : '\\text{Axis}',
        card2Title: 'Acute α',
        card2LaTeX: '\\mathbf{${fmt(info.acuteDeg)}^\\circ}',
        card3Title: variant == 0 ? 'ASTC' : 'Value',
        card3LaTeX: variant == 1
            ? '\\mathbf{${sinEx ?? fmt4(sinV)}}'
            : (variant == 2
            ? '\\mathbf{${cosEx ?? fmt4(cosV)}}'
            : (variant == 3
            ? (tanV == null ? '\\infty' : '\\mathbf{${tanEx ?? fmt4(tanV)}}')
            : '\\text{${_escTexText(info.astcLabel.split(' ').first)}}')),
        bottomSummaryLaTeX: step3Lines.first,
      ),
    );
  }

  // ===========================================================================
  // MODE 2: SPECIAL ANGLES IN ALL 4 QUADRANTS EXPLORER (Example 7 — Fixed Table 16.4!)
  // ===========================================================================
  static Ratios360Result _solveTable164Explorer({required String p1Raw}) {
    int focusDeg = 210;
    if (p1Raw.trim().isNotEmpty) {
      final double? parsed = double.tryParse(p1Raw.trim().replaceAll('°', ''));
      if (parsed != null) focusDeg = parsed.round();
    }
    const List<int> validSpecials = [30, 45, 60, 120, 135, 150, 210, 225, 240, 300, 315, 330];
    if (!validSpecials.contains(focusDeg)) focusDeg = 210;

    final Ratios360Result detail =
    _solveAcuteEquivEvaluator(variant: 0, p1Raw: '$focusDeg');

    return Ratios360Result(
      ratioMode: 2,
      ruleRecallTitle: 'Interactive Table 16.4 (Header Typo Fixed: Q3 Is 180° + θ, NOT θ − 180°!)',
      ruleRecallBody:
      'Tap ANY angle column (**30°/150°/210°/330°**, **60°/120°/240°/300°**, or **45°/135°/225°/315°**) in Table 16.4 below to spotlight its exact quadrant triangle & surd proof!',
      table164Rows: table164Rows,
      selectedSpecialDeg: focusDeg,
      finalAnswersLaTeX: detail.finalAnswersLaTeX,
      workingsLaTeX: detail.workingsLaTeX,
      steps: detail.steps,
      canvasData: detail.canvasData,
    );
  }

  // ===========================================================================
  // MODE 3: GIVEN ONE RATIO → MULTI-QUADRANT EXACT RATIOS & EXPRESSIONS
  // Covers Examples 5, 6 & Exercise 16.1 #5, #6 (undefined trick!), #7, #8, #9, #10!
  // ===========================================================================
  static Ratios360Result _solveGivenOneRatio({
    required int variant, // 0=sin, 1=cos, 2=tan
    required int domainMode, // 0=Acute Q1 only, 1=Full Circle 0°..360°
    required int exprPreset, // 0=Other 2, 1=sin x & cos 2x, 2=sin x + cos 2x, 3=sin θ + tan θ (3sf), 4=sin θ = cos θ -> tan 2θ!
    required String p1Raw,
  }) {
    // Special Trick Preset 4: Ex. 16.1 #6 — If sin θ = cos θ, evaluate tan 2θ!
    if (exprPreset == 4) {
      final List<Ratios360Step> steps = const [
        Ratios360Step(
          stepNumber: 1,
          ruleUsed: 'Divide Both Sides by cos θ (Since cos θ ≠ 0)',
          title: 'Step 1: Rewrite \$\\sin\\theta = \\cos\\theta\$ as \$\\tan\\theta = 1\$!',
          description:
          '• Divide both sides by **\$\\cos\\theta\$**: **\$\\frac{\\sin\\theta}{\\cos\\theta} = 1 \\implies \\tan\\theta = +1\$**!\n'
              '• By **ASTC**, tangent is positive in **Q1** (**\$\\theta = 45^\\circ\$**) and **Q3** (**\$\\theta = 180^\\circ + 45^\\circ = 225^\\circ\$**)!',
          mathLinesLaTeX: ['\\tan\\theta = 1 \\implies \\theta = \\mathbf{45^\\circ} \\text{ (Q1)} \\quad \\text{or} \\quad \\theta = \\mathbf{225^\\circ} \\text{ (Q3)}'],
          isRuleRecall: true,
        ),
        Ratios360Step(
          stepNumber: 2,
          ruleUsed: 'Multiply by 2 & Catch the Asymptote Guardrail!',
          title: 'Step 2: Double \$\\theta\$ → \$2\\theta = 90^\\circ\$ (or \$450^\\circ\$) → \$\\tan 2\\theta = \\tan 90^\\circ = \\text{UNDEFINED (}\\infty\\text{)}\$!',
          description:
          '• For **\$\\theta = 45^\\circ\$**: **\$2\\theta = 90^\\circ \\implies \\tan 2\\theta = \\tan 90^\\circ = \\frac{1}{0} = \\mathbf{\\text{Undefined } (\\infty)}\$**!\n'
              '• For **\$\\theta = 225^\\circ\$**: **\$2\\theta = 450^\\circ \\equiv 90^\\circ \\implies \\tan 450^\\circ = \\mathbf{\\text{Undefined } (\\infty)}\$** too!\n'
              '• **Exam Trap Guardrail:** Never write a giant calculator overflow number — the exact mathematical answer is **Undefined (\$\\infty\$)**!',
          mathLinesLaTeX: ['\\tan 2\\theta = \\tan 90^\\circ = \\frac{1}{0} = \\mathbf{\\text{Undefined } (\\infty)}'],
        ),
      ];
      const String hTex = '\\textbf{Trick Question (Ex. 16.1 \\#6): } \\sin\\theta = \\cos\\theta \\implies \\tan 2\\theta = \\infty';
      return Ratios360Result(
        ratioMode: 3,
        variant: 2,
        ruleRecallTitle: 'Exercise 16.1 #6 Guardrail: tan 90° Is Undefined (Division by 0)!',
        ruleRecallBody: 'When **\$\\sin\\theta = \\cos\\theta\$**, **\$\\theta = 45^\\circ\$** (or **\$225^\\circ\$**), making **\$2\\theta = 90^\\circ\$** where **\$\\cos 90^\\circ = 0\$**!',
        finalAnswersLaTeX: const {
          'Angles θ in [0°, 360°]': '\\mathbf{45^\\circ \\text{ (Q1)} \\; \\& \\; 225^\\circ \\text{ (Q3)}}',
          'Double Angle 2θ': '90^\\circ \\; (\\text{or } 450^\\circ \\equiv 90^\\circ)',
          'Value of tan 2θ': '\\mathbf{\\text{Undefined } (\\infty)}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\therefore \\; \\tan 2\\theta = \\tan 90^\\circ = \\mathbf{\\text{Undefined } (\\infty)}']),
        steps: steps,
        canvasData: _buildProjectionScene(
          primaryRawDeg: 45,
          secondaryDeg: 225,
          totalSteps: steps.length,
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\theta = 45^\\circ, \\; 225^\\circ \\implies \\tan 2\\theta = \\tan 90^\\circ = \\infty',
          card1Title: 'tan θ',
          card1LaTeX: '+1',
          card2Title: 'θ Solutions',
          card2LaTeX: '45^\\circ, \\; 225^\\circ',
          card3Title: 'tan 2θ',
          card3LaTeX: '\\mathbf{\\infty \\; (\\text{Undef.})}',
          bottomSummaryLaTeX: '\\therefore \\; \\tan 2\\theta = \\tan 90^\\circ = \\mathbf{\\text{Undefined } (\\infty)}',
        ),
      );
    }

    final String fn = variant == 0 ? 'sin' : (variant == 1 ? 'cos' : 'tan');
    final parsed = _parseSignedTrigRatio(p1Raw, 'Given $fn θ');
    final double val = parsed.value;
    final double absVal = val.abs();
    final bool isNeg = val < 0;

    if ((variant == 0 || variant == 1) && absVal >= 1.0 - 1e-9) {
      throw FormatException(
        'For a non-boundary angle, |$fn θ| must be strictly less than 1 (currently ${fmt4(absVal)})!',
      );
    }
    if (isNeg && domainMode == 0) {
      // Automatically upgrade to Full Circle when user enters a negative ratio (like -√3/2)!
      domainMode = 1;
    }

    // Determine valid quadrants via ASTC!
    final List<int> validQuads = [];
    if (domainMode == 0) {
      validQuads.add(1);
    } else {
      if (variant == 0) {
        validQuads.addAll(isNeg ? [3, 4] : [1, 2]);
      } else if (variant == 1) {
        validQuads.addAll(isNeg ? [2, 3] : [1, 4]);
      } else {
        validQuads.addAll(isNeg ? [2, 4] : [1, 3]);
      }
    }

    // Acute reference angle α and triangle side magnitudes (exact integer/surd when possible!)
    final double alphaDeg = variant == 0
        ? _radToDeg(math.asin(absVal))
        : (variant == 1 ? _radToDeg(math.acos(absVal)) : _radToDeg(math.atan(absVal)));
    final double sinMag = math.sin(_degToRad(alphaDeg));
    final double cosMag = math.cos(_degToRad(alphaDeg));
    final double tanMag = math.tan(_degToRad(alphaDeg));

    // Exact surd / integer triangle construction if rational!
    String? oppExactTex, adjExactTex, hypExactTex;
    String? pythStepTex;
    if (parsed.numInt != null && parsed.denInt != null) {
      final int n = parsed.numInt!, d = parsed.denInt!;
      if (variant == 0) {
        final int adjSq = d * d - n * n;
        oppExactTex = '$n';
        hypExactTex = '$d';
        adjExactTex = _exactSqrtLaTeX(adjSq);
        pythStepTex = 'a^2 = $d^2 - $n^2 = ${d * d} - ${n * n} = $adjSq \\implies a = \\mathbf{$adjExactTex}';
      } else if (variant == 1) {
        final int oppSq = d * d - n * n;
        adjExactTex = '$n';
        hypExactTex = '$d';
        oppExactTex = _exactSqrtLaTeX(oppSq);
        pythStepTex = 'o^2 = $d^2 - $n^2 = ${d * d} - ${n * n} = $oppSq \\implies o = \\mathbf{$oppExactTex}';
      } else {
        final int hypSq = n * n + d * d;
        oppExactTex = '$n';
        adjExactTex = '$d';
        hypExactTex = _exactSqrtLaTeX(hypSq);
        pythStepTex = 'h^2 = $n^2 + $d^2 = ${n * n} + ${d * d} = $hypSq \\implies h = \\mathbf{$hypExactTex}';
      }
    } else if (parsed.isExactSurd && (alphaDeg - 60.0).abs() < 0.05) {
      oppExactTex = '\\sqrt{3}';
      adjExactTex = '1';
      hypExactTex = '2';
      pythStepTex = '\\text{Special } 60^\\circ \\text{ Reference Triangle: } \\text{OPP}=\\sqrt{3}, \\; \\text{ADJ}=1, \\; \\text{HYP}=2';
    } else if (parsed.isExactSurd && (alphaDeg - 45.0).abs() < 0.05) {
      oppExactTex = '1';
      adjExactTex = '1';
      hypExactTex = '\\sqrt{2}';
      pythStepTex = '\\text{Special } 45^\\circ \\text{ Reference Triangle: } \\text{OPP}=1, \\; \\text{ADJ}=1, \\; \\text{HYP}=\\sqrt{2}';
    } else if (parsed.isExactSurd && (alphaDeg - 30.0).abs() < 0.05) {
      oppExactTex = '1';
      adjExactTex = '\\sqrt{3}';
      hypExactTex = '2';
      pythStepTex = '\\text{Special } 30^\\circ \\text{ Reference Triangle: } \\text{OPP}=1, \\; \\text{ADJ}=\\sqrt{3}, \\; \\text{HYP}=2';
    }

    final String sinMagTex = (oppExactTex != null && hypExactTex != null)
        ? '\\frac{$oppExactTex}{$hypExactTex}'
        : fmt4(sinMag);
    final String cosMagTex = (adjExactTex != null && hypExactTex != null)
        ? '\\frac{$adjExactTex}{$hypExactTex}'
        : fmt4(cosMag);
    final String tanMagTex = (oppExactTex != null && adjExactTex != null)
        ? (adjExactTex == '1' ? oppExactTex : '\\frac{$oppExactTex}{$adjExactTex}')
        : fmt4(tanMag);

    final List<double> quadAngles = validQuads.map((q) {
      if (q == 1) return alphaDeg;
      if (q == 2) return 180.0 - alphaDeg;
      if (q == 3) return 180.0 + alphaDeg;
      return 360.0 - alphaDeg;
    }).toList();

    final List<Ratios360Step> steps = [
      Ratios360Step(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Locate Valid Quadrant(s) via ASTC & Find Acute α!',
        title: 'Step 1: Since \$\\$fn\\theta = ${parsed.rawTex}\$ (${isNeg ? "NEGATIVE" : "POSITIVE"}), Identify Valid Quadrant(s): ${validQuads.map((q) => "Q$q").join(" & ")}!',
        description:
        '• ${parsed.numInt != null && parsed.denInt != null && p1Raw.contains(".") ? "Convert decimal to reduced fraction first: **\$${p1Raw.trim()} = \\frac{${parsed.numInt}}{${parsed.denInt}}\$**!\n• " : ""}'
            'Related acute angle **\$\\alpha = \\$fn^{-1}(${fmt4(absVal)}) = \\mathbf{${fmt(alphaDeg, maxDec: 2)}^\\circ}\$**.\n'
            '• In ${domainMode == 0 ? "Acute Q1 only" : "the full circle \$0^\\circ \\le \\theta \\le 360^\\circ\$"}, **\$\\$fn\\theta\$** is ${isNeg ? "negative" : "positive"} in **${validQuads.map((q) => "Q$q (${fmt(quadAngles[validQuads.indexOf(q)], maxDec: 1)}°)").join(" and ")}**!',
        mathLinesLaTeX: [
          '\\alpha = \\$fn^{-1}(${fmt4(absVal)}) = \\mathbf{${fmt(alphaDeg, maxDec: 2)}^\\circ}',
          '\\text{Valid Angle(s): } ${quadAngles.map((a) => '\\mathbf{${fmt(a, maxDec: 1)}^\\circ}').join(', \\; ')}',
        ],
        isRuleRecall: true,
      ),
      Ratios360Step(
        stepNumber: 2,
        ruleUsed: "Step 2 — Pythagoras' Theorem on Reference Right Triangle!",
        title: 'Step 2: Solve the Missing 3rd Side of the Reference Right Triangle!',
        description: pythStepTex != null
            ? '• Using exact sides (**OPP = \$$oppExactTex\$**, **ADJ = \$$adjExactTex\$**, **HYP = \$$hypExactTex\$**):'
            : '• Compute the exact reference magnitudes: **\$\\sin\\alpha = ${fmt4(sinMag)}\$**, **\$\\cos\\alpha = ${fmt4(cosMag)}\$**, **\$\\tan\\alpha = ${fmt4(tanMag)}\$**.',
        mathLinesLaTeX: [
          if (pythStepTex != null) pythStepTex,
          '|\\sin\\theta| = $sinMagTex \\; (${fmt4(sinMag)}), \\quad |\\cos\\theta| = $cosMagTex \\; (${fmt4(cosMag)}), \\quad |\\tan\\theta| = $tanMagTex \\; (${fmt4(tanMag)})',
        ],
      ),
    ];

    final Map<String, String> answers = {};
    final List<String> quadSummaryLines = [];
    final StringBuffer step3Desc = StringBuffer();

    for (int i = 0; i < validQuads.length; i++) {
      final int q = validQuads[i];
      final double angQ = quadAngles[i];
      final String sSign = (q == 1 || q == 2) ? '+' : '-';
      final String cSign = (q == 1 || q == 4) ? '+' : '-';
      final String tSign = (q == 1 || q == 3) ? '+' : '-';
      final double sNum = (q == 1 || q == 2) ? sinMag : -sinMag;
      final double cNum = (q == 1 || q == 4) ? cosMag : -cosMag;
      final double tNum = (q == 1 || q == 3) ? tanMag : -tanMag;

      final String line =
          '\\text{Q$q } (${fmt(angQ, maxDec: 1)}^\\circ): \\; \\sin=$sSign$sinMagTex, \\; \\cos=$cSign$cosMagTex, \\; \\tan=$tSign$tanMagTex';
      quadSummaryLines.add(line);
      step3Desc.writeln(
          '• **In Q$q (\$${fmt(angQ, maxDec: 1)}^\\circ\$):** **\$\\sin = $sSign$sinMagTex (${fmt4(sNum)})\$**, **\$\\cos = $cSign$cosMagTex (${fmt4(cNum)})\$**, **\$\\tan = $tSign$tanMagTex (${fmt4(tNum)})\$**.');

      if (validQuads.length == 1) {
        answers['sin θ'] = '\\mathbf{$sSign$sinMagTex} \\; (${fmt4(sNum)})';
        answers['cos θ'] = '\\mathbf{$cSign$cosMagTex} \\; (${fmt4(cNum)})';
        answers['tan θ'] = '\\mathbf{$tSign$tanMagTex} \\; (${fmt4(tNum)})';
      } else {
        answers['Q$q (${fmt(angQ, maxDec: 1)}°)'] =
        '\\sin=$sSign$sinMagTex, \\; \\cos=$cSign$cosMagTex, \\; \\tan=$tSign$tanMagTex';
      }
    }

    steps.add(Ratios360Step(
      stepNumber: 3,
      ruleUsed: 'Step 3 — Attach Quadrant ASTC Signs to Unlock Every Ratio!',
      title: 'Step 3: Apply ASTC Signs in ${validQuads.map((q) => "Q$q").join(" & ")}!',
      description: step3Desc.toString().trim(),
      mathLinesLaTeX: quadSummaryLines,
    ));

    // Optional follow-up expression evaluation (Ex. 16.1 #8, #9, #10!)
    String extraSummary = quadSummaryLines.first;
    if (exprPreset == 1) {
      // Ex. 16.1 #8: Find sin x and cos 2x (uses double-angle cos 2x = 1 - 2sin²x = cos²x - sin²x!)
      final double cos2x = cosMag * cosMag - sinMag * sinMag;
      steps.add(Ratios360Step(
        stepNumber: 4,
        ruleUsed: 'Double-Angle Cosine (cos 2x = cos²x − sin²x)',
        title: 'Step 4: Evaluate \$\\cos 2x = \\cos(${fmt(2 * alphaDeg, maxDec: 2)}^\\circ) = ${fmt4(cos2x)}\$!',
        description:
        '• Since **\$x \\approx ${fmt(alphaDeg, maxDec: 2)}^\\circ\$**, **\$2x \\approx ${fmt(2 * alphaDeg, maxDec: 2)}^\\circ\$** (Quadrant ${2 * alphaDeg > 90 ? "2, so cosine is NEGATIVE!" : "1"}).\n'
            '• **\$\\cos 2x = \\cos^2 x - \\sin^2 x = (${fmt4(cosMag)})^2 - (${fmt4(sinMag)})^2 = \\mathbf{${fmt4(cos2x)}}\$** ✓!',
        mathLinesLaTeX: [
          '\\sin x = \\mathbf{${fmt4(sinMag)}}, \\qquad \\cos 2x = \\cos(${fmt(2 * alphaDeg, maxDec: 2)}^\\circ) = \\mathbf{${fmt4(cos2x)}}',
        ],
      ));
      answers['cos 2x'] = '\\mathbf{${fmt4(cos2x)}}';
      extraSummary = '\\sin x = \\mathbf{${fmt4(sinMag)}}, \\quad \\cos 2x = \\mathbf{${fmt4(cos2x)}}';
    } else if (exprPreset == 2) {
      // Ex. 16.1 #9: sin x + cos 2x
      final double cos2x = cosMag * cosMag - sinMag * sinMag;
      final double total = sinMag + cos2x;
      steps.add(Ratios360Step(
        stepNumber: 4,
        ruleUsed: 'Evaluate sin x + cos 2x',
        title: 'Step 4: Compute \$\\sin x + \\cos 2x = ${fmt4(sinMag)} + ${fmt4(cos2x)} = ${fmt4(total)}\$!',
        description:
        '• With **\$x \\approx ${fmt(alphaDeg, maxDec: 2)}^\\circ\$**, **\$2x \\approx ${fmt(2 * alphaDeg, maxDec: 2)}^\\circ\$**, **\$\\sin x = ${fmt4(sinMag)}\$**, and **\$\\cos 2x = ${fmt4(cos2x)}\$**.\n'
            '• Add cleanly: **\$\\sin x + \\cos 2x = \\mathbf{${fmt4(total)}}\$** ✓!',
        mathLinesLaTeX: ['\\sin x + \\cos 2x = ${fmt4(sinMag)} + (${fmt4(cos2x)}) = \\mathbf{${fmt4(total)}}'],
      ));
      answers['sin x + cos 2x'] = '\\mathbf{${fmt4(total)}}';
      extraSummary = '\\sin x + \\cos 2x = \\mathbf{${fmt4(total)}}';
    } else if (exprPreset == 3) {
      // Ex. 16.1 #10: sin θ + tan θ (correct to 3 significant figures!)
      final double total = sinMag + tanMag;
      final String sf3 = fmtSigFigs(total, 3);
      steps.add(Ratios360Step(
        stepNumber: 4,
        ruleUsed: 'Evaluate sin θ + tan θ (Correct to 3 s.f.!)',
        title: 'Step 4: Add \$\\sin\\theta + \\tan\\theta = ${fmt4(sinMag)} + ${fmt4(tanMag)} = $sf3\$ (3 s.f.)!',
        description:
        '• **\$\\sin\\theta + \\tan\\theta = ${fmt4(sinMag)} + ${fmt4(tanMag)} = ${fmt4(total)} \\approx \\mathbf{$sf3}\$** (to 3 significant figures) ✓!',
        mathLinesLaTeX: ['\\sin\\theta + \\tan\\theta = ${fmt4(total)} \\approx \\mathbf{$sf3} \\; (\\text{3 s.f.})'],
      ));
      answers['sin θ + tan θ (3 s.f.)'] = '\\mathbf{$sf3} \\; (${fmt4(total)})';
      extraSummary = '\\sin\\theta + \\tan\\theta \\approx \\mathbf{$sf3} \\; (\\text{3 s.f.})';
    }

    final String hTex = '\\textbf{Given } \\$fn\\theta = ${parsed.rawTex} \\; (${validQuads.map((q) => "Q$q").join(" & ")})';
    return Ratios360Result(
      ratioMode: 3,
      variant: variant,
      ruleRecallTitle: validQuads.length == 2
          ? 'Full-Circle Alert: TWO Quadrants Match (${validQuads.map((q) => "Q$q").join(" & ")})!'
          : 'Acute Reference Triangle + Exact Pythagoras (Zero Premature Rounding!)',
      ruleRecallBody: validQuads.length == 2
          ? 'In **\$0^\\circ \\le \\theta \\le 360^\\circ\$**, EVERY non-zero trig ratio occurs in **TWO quadrants** — always state the signs for BOTH!'
          : 'Convert decimals to reduced fractions when possible, solve the 3rd side by Pythagoras, and keep exact surds!',
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, steps, [extraSummary]),
      steps: steps,
      canvasData: _buildProjectionScene(
        primaryRawDeg: quadAngles.first,
        secondaryDeg: quadAngles.length > 1 ? quadAngles[1] : null,
        totalSteps: steps.length,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\alpha \\approx ${fmt(alphaDeg, maxDec: 1)}^\\circ \\implies \\theta = ${quadAngles.map((a) => "${fmt(a, maxDec: 1)}^\\circ").join(", \\; ")}',
        card1Title: 'Quadrant(s)',
        card1LaTeX: '\\mathbf{${validQuads.map((q) => "Q$q").join(", \\; ")}}',
        card2Title: 'Acute α',
        card2LaTeX: '${fmt(alphaDeg, maxDec: 1)}^\\circ',
        card3Title: '3rd Side / Val',
        card3LaTeX: variant == 0
            ? (adjExactTex ?? fmt4(cosMag))
            : (variant == 1 ? (oppExactTex ?? fmt4(sinMag)) : (hypExactTex ?? fmt4(sinMag))),
        bottomSummaryLaTeX: extraSummary,
      ),
    );
  }

  // ===========================================================================
  // MODE 4: CROSS-RATIO EQUATION SOLVER (Example 8 Cowbell Maths!)
  // Solves sin/cos/tan(x) = sin/cos/tan(β°) for nearest whole degree + 2nd solution!
  // ===========================================================================
  static Ratios360Result _solveCrossRatioEquation({
    required int lhsFn, // 0=sin x, 1=cos x, 2=tan x
    required int rhsFn, // 0=sin β, 1=cos β, 2=tan β
    required String p1Raw,
  }) {
    final double beta = _parseAngle(p1Raw, 'Known Angle β (°)');
    final String lName = lhsFn == 0 ? 'sin' : (lhsFn == 1 ? 'cos' : 'tan');
    final String rName = rhsFn == 0 ? 'sin' : (rhsFn == 1 ? 'cos' : 'tan');
    final double bRad = _degToRad(beta);

    if (rhsFn == 2 &&
        ((beta % 180.0 - 90.0).abs() < 1e-6 || (beta % 180.0 + 90.0).abs() < 1e-6)) {
      throw FormatException('tan ${fmt(beta)}° is undefined (∞)! Choose a different angle.');
    }

    final double rhsVal = rhsFn == 0
        ? math.sin(bRad)
        : (rhsFn == 1 ? math.cos(bRad) : math.tan(bRad));

    if ((lhsFn == 0 || lhsFn == 1) && rhsVal.abs() > 1.0 + 1e-9) {
      throw FormatException(
        'No Real Solution! $rName(${fmt(beta)}°) = ${fmt4(rhsVal)}, which lies outside [−1, +1] — so $lName x can NEVER equal ${fmt4(rhsVal)}!',
      );
    }

    final double absRhs = rhsVal.abs().clamp(0.0, 1.0);
    final double acuteAlpha = lhsFn == 0
        ? _radToDeg(math.asin(absRhs))
        : (lhsFn == 1 ? _radToDeg(math.acos(absRhs)) : _radToDeg(math.atan(rhsVal.abs())));

    final bool isNeg = rhsVal < -1e-9;
    final List<int> quads = lhsFn == 0
        ? (isNeg ? [3, 4] : [1, 2])
        : (lhsFn == 1 ? (isNeg ? [2, 3] : [1, 4]) : (isNeg ? [2, 4] : [1, 3]));
    final List<double> sols = quads.map((q) {
      if (q == 1) return acuteAlpha;
      if (q == 2) return 180.0 - acuteAlpha;
      if (q == 3) return 180.0 + acuteAlpha;
      return 360.0 - acuteAlpha;
    }).toList();

    final double principalX = sols.first;
    final double secondX = sols.last;

    final List<Ratios360Step> steps = [
      Ratios360Step(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Evaluate Known Right-Hand Side to 4 d.p.',
        title: 'Step 1: Look Up \$\\$rName(${fmt(beta)}^\\circ) = ${fmt4(rhsVal)}\$ From 4-Figure Tables!',
        description:
        '• Evaluate the known right-hand side first: **\$\\$rName(${fmt(beta)}^\\circ) = \\mathbf{${fmt4(rhsVal)}}\$**.\n'
            '• So the equation simplifies cleanly to **\$\\$lName x = ${fmt4(rhsVal)}\$**!',
        mathLinesLaTeX: [
          '\\$rName(${fmt(beta)}^\\circ) = \\mathbf{${fmt4(rhsVal)}}',
          '\\therefore \\; \\$lName x = ${fmt4(rhsVal)}',
        ],
        isRuleRecall: true,
      ),
      Ratios360Step(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Take Inverse Trig for Principal Angle x!',
        title: 'Step 2: Apply \$\\$lName^{-1}(${fmt4(rhsVal.abs())})\$ → Principal \$x = ${fmt(principalX, maxDec: 2)}^\\circ \\approx ${principalX.round()}^\\circ\$!',
        description:
        '• Related acute angle: **\$\\alpha = \\$lName^{-1}(${fmt4(rhsVal.abs())}) = ${fmt(acuteAlpha, maxDec: 2)}^\\circ\$**.\n'
            '• First solution (Q${quads[0]}): **\$x_1 = ${fmt(principalX, maxDec: 2)}^\\circ \\approx \\mathbf{${principalX.round()}^\\circ}\$** (to the nearest whole degree)!',
        mathLinesLaTeX: [
          'x_1 = ${fmt(principalX, maxDec: 2)}^\\circ \\approx \\mathbf{${principalX.round()}^\\circ} \\quad (\\text{Nearest whole degree})',
        ],
      ),
      Ratios360Step(
        stepNumber: 3,
        ruleUsed: 'Step 3 — Bonus Second Solution in 0° ≤ x ≤ 360° (ASTC!)',
        title: 'Step 3 (Full Circle Bonus): Second Solution in Q${quads[1]} → \$x_2 = ${fmt(secondX, maxDec: 2)}^\\circ \\approx ${secondX.round()}^\\circ\$!',
        description:
        '• Because **\$\\$lName x\$** is ${isNeg ? "negative" : "positive"} in BOTH **Q${quads[0]}** and **Q${quads[1]}**, the second solution in **\$[0^\\circ, 360^\\circ]\$** is **\$x_2 = ${fmt(secondX, maxDec: 2)}^\\circ \\approx \\mathbf{${secondX.round()}^\\circ}\$** ✓!',
        mathLinesLaTeX: [
          'x_2 = ${fmt(secondX, maxDec: 2)}^\\circ \\approx \\mathbf{${secondX.round()}^\\circ} \\quad (\\text{Q${quads[1]}})',
        ],
      ),
    ];

    final String hTex = '\\textbf{Cross-Ratio Equation: } \\$lName x = \\$rName(${fmt(beta)}^\\circ)';
    return Ratios360Result(
      ratioMode: 4,
      variant: lhsFn,
      ruleRecallTitle: '2-Step Cross-Ratio Method: Evaluate Known Side → Take Inverse Trig!',
      ruleRecallBody:
      'Whenever two different trig functions are equal (like **\$\\cos x = \\tan 39^\\circ\$**), evaluate the known side to 4 d.p. first, then apply inverse trig!',
      finalAnswersLaTeX: {
        'RHS Value': '\\$rName(${fmt(beta)}^\\circ) = ${fmt4(rhsVal)}',
        'Nearest Whole Degree': '\\mathbf{x = ${principalX.round()}^\\circ} \\; (${fmt(principalX, maxDec: 2)}^\\circ)',
        '2nd Solution (0°–360°)': '\\mathbf{${secondX.round()}^\\circ} \\; (\\text{Q${quads[1]}})',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; x \\approx \\mathbf{${principalX.round()}^\\circ} \\; (\\text{and } ${secondX.round()}^\\circ \\text{ in } [0^\\circ, 360^\\circ])',
      ]),
      steps: steps,
      canvasData: _buildProjectionScene(
        primaryRawDeg: principalX,
        secondaryDeg: secondX,
        totalSteps: steps.length,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\$lName x = ${fmt4(rhsVal)} \\implies x_1 \\approx ${principalX.round()}^\\circ, \\; x_2 \\approx ${secondX.round()}^\\circ',
        card1Title: 'RHS Value',
        card1LaTeX: fmt4(rhsVal),
        card2Title: 'Principal x',
        card2LaTeX: '\\mathbf{${principalX.round()}^\\circ}',
        card3Title: '2nd Solution',
        card3LaTeX: '${secondX.round()}^\\circ',
        bottomSummaryLaTeX: '\\therefore \\; x \\approx \\mathbf{${principalX.round()}^\\circ} \\; (\\text{Q${quads[0]}}) \\quad \\& \\quad \\mathbf{${secondX.round()}^\\circ} \\; (\\text{Q${quads[1]}})',
      ),
    );
  }
}