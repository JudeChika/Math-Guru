import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'graphs_sine_cosine_models.dart';

class GraphsSineCosineLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC SINE/COSINE GRAPH PRESETS (Zero textbook page numbers!)
  // ===========================================================================
  static const List<TrigGraphPreset> examPresets = [
    // Mode 0: Unit-Circle to Wave Animator
    TrigGraphPreset(
      chipLabel: "Animator: y = sin θ (0°–360°)",
      graphMode: 0,
      variant: 0,
      a1: "30",
    ),
    TrigGraphPreset(
      chipLabel: "Animator: y = cos θ (0°–360°)",
      graphMode: 0,
      variant: 1,
      a1: "60",
    ),
    TrigGraphPreset(
      chipLabel: "Compare Waves: y = sin θ & y = cos θ",
      graphMode: 0,
      variant: 2,
      a1: "45",
    ),

    // Mode 1: 30°-Interval Table Evaluator
    TrigGraphPreset(
      chipLabel: "Table Eval: sin 120° − 1",
      graphMode: 1,
      variant: 0,
      fn1: 0,
      a1: "1",
      k1: "120",
      c1: "-1",
    ),
    TrigGraphPreset(
      chipLabel: "Table Eval: sin 90° + sin 300°",
      graphMode: 1,
      variant: 1,
      fn1: 0,
      fn2: 0,
      a1: "1",
      k1: "90",
      b1: "1",
      m1: "300",
      c1: "0",
    ),
    TrigGraphPreset(
      chipLabel: "Table Eval: 3 cos 30°",
      graphMode: 1,
      variant: 0,
      fn1: 1,
      a1: "3",
      k1: "30",
      c1: "0",
    ),
    TrigGraphPreset(
      chipLabel: "Table Eval: 2 cos 120° + 1",
      graphMode: 1,
      variant: 0,
      fn1: 1,
      a1: "2",
      k1: "120",
      c1: "1",
    ),
    TrigGraphPreset(
      chipLabel: "Table Eval: 1 − cos 330°",
      graphMode: 1,
      variant: 0,
      fn1: 1,
      a1: "-1",
      k1: "330",
      c1: "1",
    ),

    // Mode 2: Single Curve Plotter & WAEC Table Builder
    TrigGraphPreset(
      chipLabel: "WAEC Curve: y = 3 sin 2θ − cos θ (0°–180°)",
      graphMode: 2,
      a1: "3",
      k1: "2",
      phi1: "0",
      b1: "-1",
      m1: "1",
      phi2: "0",
      c1: "0",
      thetaMin: "0",
      thetaMax: "180",
      thetaStep: "30",
    ),
    TrigGraphPreset(
      chipLabel: "Combined Wave: y = 2 cos θ + sin θ (0°–180°)",
      graphMode: 2,
      a1: "1",
      k1: "1",
      phi1: "0",
      b1: "2",
      m1: "1",
      phi2: "0",
      c1: "0",
      thetaMin: "0",
      thetaMax: "180",
      thetaStep: "30",
    ),
    TrigGraphPreset(
      chipLabel: "Symmetry Wave: y = cos 3θ (0°–120°)",
      graphMode: 2,
      b1: "1",
      m1: "3",
      phi2: "0",
      c1: "0",
      thetaMin: "0",
      thetaMax: "120",
      thetaStep: "20",
      typoNote:
      'Print-Slip Notice: Standard worksheets sometimes print "y = cos 3" (dropping θ/x). The intended function is y = cos 3θ on 0° ≤ θ ≤ 120°, which has exact line of symmetry θ = 60°!',
    ),
    TrigGraphPreset(
      chipLabel: "Shifted Sine: y = 2 sin θ − 1 (0°–360°)",
      graphMode: 2,
      a1: "2",
      k1: "1",
      phi1: "0",
      c1: "-1",
      thetaMin: "0",
      thetaMax: "360",
      thetaStep: "30",
    ),
    TrigGraphPreset(
      chipLabel: "Shifted Sine: y = 3 sin θ − 2 (0°–360°)",
      graphMode: 2,
      a1: "3",
      k1: "1",
      phi1: "0",
      c1: "-2",
      thetaMin: "0",
      thetaMax: "360",
      thetaStep: "30",
      typoNote:
      'Print-Slip Notice: Where a printed exercise reads "y = 3 sin θ = 2", the second "=" is a misprinted minus sign (y = 3 sin θ − 2). You can edit C to +2 if you want y = 3 sin θ + 2 instead!',
    ),

    // Mode 3: Dual-Curve Graphical Equation Solver
    TrigGraphPreset(
      chipLabel: "Dual Solver: 3 sin θ − 1 = 2 cos θ (0°–360°)",
      graphMode: 3,
      a1: "3",
      k1: "1",
      c1: "-1",
      b2: "2",
      m2: "1",
      thetaMin: "0",
      thetaMax: "360",
      thetaStep: "30",
    ),
    TrigGraphPreset(
      chipLabel: "Dual Solver: sin 2θ = cos 3θ (0°–180°)",
      graphMode: 3,
      a1: "1",
      k1: "2",
      b2: "1",
      m2: "3",
      thetaMin: "0",
      thetaMax: "180",
      thetaStep: "30",
    ),
    TrigGraphPreset(
      chipLabel: "Dual Solver: 2 sin θ = sin 3θ (0°–180°)",
      graphMode: 3,
      a1: "2",
      k1: "1",
      a2: "1",
      k2: "3",
      thetaMin: "0",
      thetaMax: "180",
      thetaStep: "30",
    ),
    TrigGraphPreset(
      chipLabel: "Phase Shift: cos(θ + 36°) = sin θ (0°–180°)",
      graphMode: 3,
      b1: "1",
      m1: "1",
      phi2: "36",
      a2: "1",
      k2: "1",
      thetaMin: "0",
      thetaMax: "180",
      thetaStep: "30",
    ),

    // Mode 4: Horizontal-Line Root Finder
    TrigGraphPreset(
      chipLabel: "Line Read-Off: sin θ = 0.5 (0°–360°)",
      graphMode: 4,
      a1: "1",
      k1: "1",
      targetY: "0.5",
      thetaMin: "0",
      thetaMax: "360",
      thetaStep: "30",
    ),
    TrigGraphPreset(
      chipLabel: "Line Read-Off: cos θ = −0.5 (0°–360°)",
      graphMode: 4,
      b1: "1",
      m1: "1",
      targetY: "-0.5",
      thetaMin: "0",
      thetaMax: "360",
      thetaStep: "30",
    ),
  ];

  // ===========================================================================
  // FORMATTING & PARSER HELPERS
  // ===========================================================================
  static double _degToRad(double d) => d * math.pi / 180.0;

  static String fmt(double v, {int maxDec = 2}) {
    if (v.abs() < 1e-9) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static String fmt2(double v) =>
      v.abs() < 1e-9 ? '0.00' : v.toStringAsFixed(2);

  static double _parseOpt(String raw, double fallback) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll('−', '-')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) return fallback;
    if (s.contains('/')) {
      final parts = s.split('/');
      if (parts.length == 2) {
        final double? a = double.tryParse(parts[0].trim());
        final double? b = double.tryParse(parts[1].trim());
        if (a != null && b != null && b != 0) return a / b;
      }
    }
    final double? v = double.tryParse(s);
    if (v == null) {
      throw FormatException('"$raw" is not a valid number.');
    }
    return v;
  }

  static double _parseReq(String raw, String name) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll('−', '-')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a number for $name.');
    }
    return _parseOpt(s, 0.0);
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
    final RegExp symReg = RegExp(r'(°|→|↔|≈|½|−|×|÷|=|≠|≤|≥|²|√|θ|α|φ)');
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
          case '↔':
            out.write(' \\leftrightarrow ');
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
          case 'θ':
            out.write('\\theta');
            break;
          case 'α':
            out.write('\\alpha');
            break;
          case 'φ':
            out.write('\\phi');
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
      List<TrigGraphStep> steps,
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

  /// Formats a single trig term `coeff * fn(freq * θ + phase)` cleanly into LaTeX
  /// (and plain text for graph-paper legends).
  static String _formatArgLaTeX(double freq, double phase) {
    final String kStr = (freq - 1.0).abs() < 1e-9
        ? '\\theta'
        : ((freq + 1.0).abs() < 1e-9 ? '-\\theta' : '${fmt(freq)}\\theta');
    if (phase.abs() < 1e-9) return kStr;
    final String sign = phase > 0 ? '+' : '-';
    return '($kStr $sign ${fmt(phase.abs())}^\\circ)';
  }

  static String _formatArgPlain(double freq, double phase) {
    final String kStr = (freq - 1.0).abs() < 1e-9
        ? 'θ'
        : ((freq + 1.0).abs() < 1e-9 ? '−θ' : '${fmt(freq)}θ');
    if (phase.abs() < 1e-9) return kStr;
    final String sign = phase > 0 ? '+' : '−';
    return '($kStr $sign ${fmt(phase.abs())}°)';
  }

  static String _curveFormulaLaTeX(TrigCurveSpec c) {
    final List<String> terms = [];
    void addTerm(double coeff, String body) {
      if (coeff.abs() < 1e-9) return;
      final bool neg = coeff < 0;
      final double mag = coeff.abs();
      final String magStr = (mag - 1.0).abs() < 1e-9 ? '' : fmt(mag);
      if (terms.isEmpty) {
        terms.add('${neg ? "-" : ""}$magStr$body');
      } else {
        terms.add('${neg ? "- " : "+ "}$magStr$body');
      }
    }

    addTerm(c.a, '\\sin ${_formatArgLaTeX(c.k, c.phi1)}');
    addTerm(c.b, '\\cos ${_formatArgLaTeX(c.m, c.phi2)}');
    if (c.c.abs() >= 1e-9) {
      if (terms.isEmpty) {
        terms.add(fmt(c.c));
      } else {
        terms.add(c.c > 0 ? '+ ${fmt(c.c)}' : '- ${fmt(c.c.abs())}');
      }
    }
    return terms.isEmpty ? '0' : terms.join(' ');
  }

  static String _curveFormulaPlain(TrigCurveSpec c) {
    final List<String> terms = [];
    void addTerm(double coeff, String body) {
      if (coeff.abs() < 1e-9) return;
      final bool neg = coeff < 0;
      final double mag = coeff.abs();
      final String magStr = (mag - 1.0).abs() < 1e-9 ? '' : fmt(mag);
      if (terms.isEmpty) {
        terms.add('${neg ? "−" : ""}$magStr$body');
      } else {
        terms.add('${neg ? "− " : "+ "}$magStr$body');
      }
    }

    addTerm(c.a, 'sin ${_formatArgPlain(c.k, c.phi1)}');
    addTerm(c.b, 'cos ${_formatArgPlain(c.m, c.phi2)}');
    if (c.c.abs() >= 1e-9) {
      if (terms.isEmpty) {
        terms.add(fmt(c.c));
      } else {
        terms.add(c.c > 0 ? '+ ${fmt(c.c)}' : '− ${fmt(c.c.abs())}');
      }
    }
    return terms.isEmpty ? '0' : terms.join(' ');
  }

  /// Returns exact surd LaTeX for sin/cos of any multiple of 30° or 45°, or null.
  static String? _exactSpecialTrigLaTeX(int fnIdx, double deg) {
    // Normalize to [0, 360)
    double p = deg % 360.0;
    if (p < 0) p += 360.0;
    if ((p - 360.0).abs() < 1e-6) p = 0.0;
    final double rounded = p.roundToDouble();
    if ((p - rounded).abs() > 1e-4) return null;
    final int d = rounded.round();
    if (d % 30 != 0 && d % 45 != 0) return null;

    final double val =
    fnIdx == 0 ? math.sin(_degToRad(d.toDouble())) : math.cos(_degToRad(d.toDouble()));
    if (val.abs() < 1e-6) return '0';
    final String sign = val < 0 ? '-' : '';
    final double mag = val.abs();
    if ((mag - 1.0).abs() < 1e-6) return '${sign}1';
    if ((mag - 0.5).abs() < 1e-6) return '$sign\\frac{1}{2}';
    if ((mag - math.sqrt(2) / 2).abs() < 1e-4) return '$sign\\frac{\\sqrt{2}}{2}';
    if ((mag - math.sqrt(3) / 2).abs() < 1e-4) return '$sign\\frac{\\sqrt{3}}{2}';
    return null;
  }

  // ===========================================================================
  // HIGH-PRECISION NUMERICAL SOLVERS (0.05° Scan + Bisection Refinement)
  // ===========================================================================

  /// Finds all roots of `f(θ) = 0` inside `[tMin, tMax]` accurately.
  /// Detects endpoint zeros, sign changes (via 30-step bisection), and tangent zeros.
  static List<double> _findRoots(
      double Function(double) f,
      double tMin,
      double tMax,
      ) {
    final List<double> roots = [];
    void addUnique(double r) {
      if (r < tMin - 1e-4 || r > tMax + 1e-4) return;
      final double clamped = r.clamp(tMin, tMax);
      for (final existing in roots) {
        if ((existing - clamped).abs() < 0.6) return;
      }
      roots.add(clamped);
    }

    const double step = 0.05;
    final int n = math.max(200, ((tMax - tMin) / step).ceil());
    final double h = (tMax - tMin) / n;

    double prevX = tMin;
    double prevY = f(prevX);
    if (prevY.abs() < 1e-5) addUnique(prevX);

    for (int i = 1; i <= n; i++) {
      final double curX = i == n ? tMax : tMin + i * h;
      final double curY = f(curX);

      if (curY.abs() < 1e-5) {
        addUnique(curX);
      } else if (prevY * curY < 0) {
        // Strict sign change -> refine with bisection to < 1e-8°
        double lo = prevX, hi = curX, fLo = prevY;
        for (int b = 0; b < 32; b++) {
          final double mid = 0.5 * (lo + hi);
          final double fMid = f(mid);
          if (fMid.abs() < 1e-10) {
            lo = hi = mid;
            break;
          }
          if (fLo * fMid < 0) {
            hi = mid;
          } else {
            lo = mid;
            fLo = fMid;
          }
        }
        addUnique(0.5 * (lo + hi));
      } else if (i >= 2) {
        // Check for tangent zero (near-zero local extremum)
        final double xPrev2 = tMin + (i - 2) * h;
        final double yPrev2 = f(xPrev2);
        if (prevY.abs() < 0.002 &&
            ((prevY <= yPrev2 && prevY <= curY) ||
                (prevY >= yPrev2 && prevY >= curY))) {
          addUnique(prevX);
        }
      }

      prevX = curX;
      prevY = curY;
    }

    roots.sort();
    return roots;
  }

  /// Scans `[tMin, tMax]` at 0.05° precision for global maximum and minimum.
  static ({
  double maxVal,
  List<double> maxAngles,
  double minVal,
  List<double> minAngles,
  }) _findExtrema(
      double Function(double) f,
      double tMin,
      double tMax,
      ) {
    const double step = 0.05;
    final int n = math.max(360, ((tMax - tMin) / step).ceil());
    final double h = (tMax - tMin) / n;

    double bestMax = -double.infinity;
    double bestMin = double.infinity;

    final List<double> xs = List<double>.generate(
      n + 1,
          (i) => i == n ? tMax : tMin + i * h,
    );
    final List<double> ys = xs.map(f).toList();

    for (final y in ys) {
      if (y > bestMax) bestMax = y;
      if (y < bestMin) bestMin = y;
    }

    final List<double> maxAngles = [];
    final List<double> minAngles = [];

    void addUnique(List<double> list, double deg) {
      for (final e in list) {
        if ((e - deg).abs() < 1.5) return;
      }
      list.add(deg);
    }

    for (int i = 0; i <= n; i++) {
      if ((ys[i] - bestMax).abs() < 0.0025) {
        // Pick local peak if interior
        final bool isPeak = (i == 0 || ys[i] >= ys[i - 1] - 1e-9) &&
            (i == n || ys[i] >= ys[i + 1] - 1e-9);
        if (isPeak) addUnique(maxAngles, xs[i]);
      }
      if ((ys[i] - bestMin).abs() < 0.0025) {
        final bool isTrough = (i == 0 || ys[i] <= ys[i - 1] + 1e-9) &&
            (i == n || ys[i] <= ys[i + 1] + 1e-9);
        if (isTrough) addUnique(minAngles, xs[i]);
      }
    }

    if (maxAngles.isEmpty) maxAngles.add(tMin);
    if (minAngles.isEmpty) minAngles.add(tMin);
    return (
    maxVal: bestMax,
    maxAngles: maxAngles,
    minVal: bestMin,
    minAngles: minAngles,
    );
  }

  /// Detects exact vertical lines of symmetry `θ = s` inside `(tMin, tMax)`.
  static List<double> _findSymmetryLines(
      double Function(double) f,
      double tMin,
      double tMax,
      ) {
    final List<double> candidates = [];
    final double span = tMax - tMin;
    if (span <= 1e-6) return candidates;

    // 1. Midpoint of the plotted interval is the primary WAEC symmetry axis
    final double mid = 0.5 * (tMin + tMax);
    bool checkGlobalSym(double s) {
      final double maxD = math.min(s - tMin, tMax - s);
      if (maxD < span * 0.45) return false;
      for (int i = 1; i <= 40; i++) {
        final double d = maxD * (i / 40.0);
        if ((f(s - d) - f(s + d)).abs() > 0.012) return false;
      }
      return true;
    }

    if (checkGlobalSym(mid)) {
      candidates.add(mid);
    } else {
      // Check key turning points at clean intervals (e.g. 90°, 180°, 270° on 0°–360°)
      for (double s = tMin + 15.0; s <= tMax - 15.0; s += 15.0) {
        final double maxD = math.min(s - tMin, tMax - s);
        if (maxD < span * 0.24) continue;
        bool sym = true;
        for (int i = 1; i <= 32; i++) {
          final double d = maxD * (i / 32.0);
          if ((f(s - d) - f(s + d)).abs() > 0.012) {
            sym = false;
            break;
          }
        }
        if (sym) {
          // Ensure non-constant curve
          if ((f(s) - f(s + maxD * 0.5)).abs() > 0.05) {
            candidates.add(s);
          }
        }
      }
    }
    return candidates;
  }

  /// Computes clean graph-paper Y bounds & major step matching WAEC scales.
  static ({double yMin, double yMax, double yStep}) _computeNiceYBounds(
      List<TrigCurveSpec> curves,
      double tMin,
      double tMax, {
        double? includeY,
      }) {
    double lo = includeY ?? 0.0;
    double hi = includeY ?? 0.0;
    for (final c in curves) {
      for (int i = 0; i <= 180; i++) {
        final double y = c.evaluate(tMin + (tMax - tMin) * i / 180.0);
        if (y < lo) lo = y;
        if (y > hi) hi = y;
      }
    }
    final double rawSpan = math.max(1.0, hi - lo);
    final double step = rawSpan <= 2.4
        ? 0.5
        : (rawSpan <= 7.5 ? 1.0 : (rawSpan <= 16.0 ? 2.0 : 5.0));

    final double yMin = ((lo - step * 0.35) / step).floor() * step;
    final double yMax = ((hi + step * 0.35) / step).ceil() * step;
    return (
    yMin: math.min(yMin, -step),
    yMax: math.max(yMax, step),
    yStep: step,
    );
  }

  static double _computeNiceThetaStep(double tMin, double tMax, double reqStep) {
    final double span = (tMax - tMin).abs();
    if (reqStep >= 5 && span / reqStep <= 14) return reqStep;
    if (span <= 120) return 20.0;
    if (span <= 240) return 30.0;
    if (span <= 420) return 30.0;
    return 60.0;
  }

  static List<double> _buildTableAngles(double tMin, double tMax, double step) {
    final List<double> out = [];
    final int maxCols = 25;
    double cur = tMin;
    while (cur <= tMax + 1e-6 && out.length < maxCols) {
      out.add(cur);
      cur += step;
    }
    if (out.isNotEmpty && (out.last - tMax).abs() > 1e-4 && out.length < maxCols) {
      out.add(tMax);
    }
    return out;
  }

  /// Builds a clean 2-d.p. row-by-row Table of Values showing EVERY intermediate
  /// term of a single curve `y = A sin(kθ + φ₁) + B cos(mθ + φ₂) + C`.
  static TrigValueTable _buildSingleCurveTable(
      TrigCurveSpec curve,
      List<double> angles,
      ) {
    final bool hasSin = curve.a.abs() > 1e-9;
    final bool hasCos = curve.b.abs() > 1e-9;
    final bool hasConst = curve.c.abs() > 1e-9;

    final List<String> rowHeaders = [];
    final bool showRawSin = hasSin && (curve.a - 1.0).abs() > 1e-9;
    final bool showRawCos = hasCos && (curve.b - 1.0).abs() > 1e-9;

    final String sinArgTex = _formatArgLaTeX(curve.k, curve.phi1);
    final String cosArgTex = _formatArgLaTeX(curve.m, curve.phi2);

    if (showRawSin) rowHeaders.add('\\sin $sinArgTex');
    if (hasSin) {
      final String aStr = (curve.a - 1.0).abs() < 1e-9
          ? ''
          : ((curve.a + 1.0).abs() < 1e-9 ? '-' : fmt(curve.a));
      rowHeaders.add('$aStr\\sin $sinArgTex');
    }
    if (showRawCos) rowHeaders.add('\\cos $cosArgTex');
    if (hasCos) {
      final String bStr = (curve.b - 1.0).abs() < 1e-9
          ? ''
          : ((curve.b + 1.0).abs() < 1e-9 ? '-' : fmt(curve.b));
      rowHeaders.add('$bStr\\cos $cosArgTex');
    }
    if (hasConst) {
      rowHeaders.add(curve.c > 0 ? '+${fmt(curve.c)}' : fmt(curve.c));
    }
    rowHeaders.add('y');

    final List<TrigTableColumn> cols = [];
    for (final deg in angles) {
      final List<String> vals = [];
      final double sRaw = math.sin(_degToRad(curve.k * deg + curve.phi1));
      final double cRaw = math.cos(_degToRad(curve.m * deg + curve.phi2));
      if (showRawSin) vals.add(fmt2(sRaw));
      if (hasSin) vals.add(fmt2(curve.a * sRaw));
      if (showRawCos) vals.add(fmt2(cRaw));
      if (hasCos) vals.add(fmt2(curve.b * cRaw));
      if (hasConst) vals.add(fmt2(curve.c));
      vals.add('\\mathbf{${fmt2(curve.evaluate(deg))}}');

      cols.add(TrigTableColumn(
        angleDeg: deg,
        angleHeaderLaTeX: '${fmt(deg)}^\\circ',
        rowValuesLaTeX: vals,
      ));
    }

    return TrigValueTable(
      title: 'Step-by-Step Table of Values (Cleanly Rounded to 2 d.p.):',
      subtitle:
      'Every intermediate row is calculated to 2 decimal places before summing to y (scroll horizontally to inspect all angles).',
      rowHeadersLaTeX: rowHeaders,
      columns: cols,
    );
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static TrigGraphResult solve({
    required int graphMode,
    int variant = 0,
    int fn1 = 0,
    int fn2 = 0,
    String a1Raw = '',
    String k1Raw = '',
    String phi1Raw = '',
    String b1Raw = '',
    String m1Raw = '',
    String phi2Raw = '',
    String c1Raw = '',
    String a2Raw = '',
    String k2Raw = '',
    String phi3Raw = '',
    String b2Raw = '',
    String m2Raw = '',
    String phi4Raw = '',
    String c2Raw = '',
    String thetaMinRaw = '0',
    String thetaMaxRaw = '180',
    String thetaStepRaw = '30',
    String targetYRaw = '',
    String typoNote = '',
  }) {
    try {
      switch (graphMode) {
        case 0:
          return _solveUnitCircleAnimator(
            variant: variant.clamp(0, 2),
            startDegRaw: a1Raw,
          );
        case 1:
          return _solveTableEvaluator(
            variant: variant.clamp(0, 1),
            fn1: fn1.clamp(0, 1),
            fn2: fn2.clamp(0, 1),
            a1Raw: a1Raw,
            k1Raw: k1Raw,
            b1Raw: b1Raw,
            m1Raw: m1Raw,
            c1Raw: c1Raw,
          );
        case 2:
          return _solveSingleCurvePlotter(
            a1Raw: a1Raw,
            k1Raw: k1Raw,
            phi1Raw: phi1Raw,
            b1Raw: b1Raw,
            m1Raw: m1Raw,
            phi2Raw: phi2Raw,
            c1Raw: c1Raw,
            thetaMinRaw: thetaMinRaw,
            thetaMaxRaw: thetaMaxRaw,
            thetaStepRaw: thetaStepRaw,
            typoNote: typoNote,
          );
        case 3:
          return _solveDualCurveSolver(
            a1Raw: a1Raw,
            k1Raw: k1Raw,
            phi1Raw: phi1Raw,
            b1Raw: b1Raw,
            m1Raw: m1Raw,
            phi2Raw: phi2Raw,
            c1Raw: c1Raw,
            a2Raw: a2Raw,
            k2Raw: k2Raw,
            phi3Raw: phi3Raw,
            b2Raw: b2Raw,
            m2Raw: m2Raw,
            phi4Raw: phi4Raw,
            c2Raw: c2Raw,
            thetaMinRaw: thetaMinRaw,
            thetaMaxRaw: thetaMaxRaw,
            thetaStepRaw: thetaStepRaw,
            typoNote: typoNote,
          );
        case 4:
          return _solveHorizontalLineRoots(
            a1Raw: a1Raw,
            k1Raw: k1Raw,
            phi1Raw: phi1Raw,
            b1Raw: b1Raw,
            m1Raw: m1Raw,
            phi2Raw: phi2Raw,
            c1Raw: c1Raw,
            targetYRaw: targetYRaw,
            thetaMinRaw: thetaMinRaw,
            thetaMaxRaw: thetaMaxRaw,
            thetaStepRaw: thetaStepRaw,
          );
        default:
          return TrigGraphResult.error(
            graphMode: graphMode,
            message: 'Unknown Graphs of Sine & Cosine mode.',
          );
      }
    } catch (e) {
      return TrigGraphResult.error(
        graphMode: graphMode,
        message: e is FormatException
            ? e.message
            : 'Please check your curve coefficients and interval bounds.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: UNIT-CIRCLE TO WAVE ANIMATOR (y = sin θ & y = cos θ, Table 16.5)
  // ===========================================================================
  static TrigGraphResult _solveUnitCircleAnimator({
    required int variant, // 0=sin, 1=cos, 2=both
    required String startDegRaw,
  }) {
    final double startDeg =
    _parseOpt(startDegRaw, variant == 1 ? 60.0 : 30.0).clamp(0.0, 360.0);
    final List<double> angles = [
      for (int d = 0; d <= 360; d += 30) d.toDouble(),
    ];

    final List<String> rowHeaders = [];
    if (variant == 0 || variant == 2) rowHeaders.add('\\sin\\theta');
    if (variant == 1 || variant == 2) rowHeaders.add('\\cos\\theta');

    final List<TrigTableColumn> cols = angles.map((deg) {
      final List<String> vals = [];
      if (variant == 0 || variant == 2) {
        vals.add(fmt2(math.sin(_degToRad(deg))));
      }
      if (variant == 1 || variant == 2) {
        vals.add(fmt2(math.cos(_degToRad(deg))));
      }
      return TrigTableColumn(
        angleDeg: deg,
        angleHeaderLaTeX: '${deg.round()}^\circ',
        rowValuesLaTeX: vals,
      );
    }).toList();

    final String waveTex = variant == 0
        ? 'y = \\sin\\theta'
        : (variant == 1
        ? 'y = \\cos\\theta'
        : 'y = \\sin\\theta \\; \\& \\; y = \\cos\\theta');

    final List<TrigGraphStep> steps = [
      TrigGraphStep(
        stepNumber: 1,
        ruleUsed: 'Unit Circle Definition (r = 1)',
        title: 'Step 1: Project Point \$P(\\cos\\theta, \\sin\\theta)\$ from the Unit Circle Directly Onto the Wave!',
        description:
        '• As radius **\$OP = 1\$** rotates anticlockwise from **\$0^\\circ\$** to **\$360^\\circ\$**:\n'
            '  – The **vertical height** of **\$P\$** traces **\$y = \\sin\\theta\$** (Crimson Red).\n'
            '  – The **horizontal projection** of **\$P\$** traces **\$y = \\cos\\theta\$** (Indigo Blue).\n'
            '• Drag the live angle slider OR tap any column in the 30° table above to watch the dashed projection line trace the smooth wave!',
        mathLinesLaTeX: [
          'P(x, y) = (\\cos\\theta, \\; \\sin\\theta) \\quad (r = 1)',
          '-1 \\le \\sin\\theta \\le +1, \\qquad -1 \\le \\cos\\theta \\le +1',
        ],
        isRuleRecall: true,
      ),
      TrigGraphStep(
        stepNumber: 2,
        ruleUsed: 'Turning Points & Zeros on 0° ≤ θ ≤ 360°',
        title: variant == 1
            ? 'Step 2: Locate Maximum (+1), Minimum (−1) & Zeros of \$y = \\cos\\theta\$!'
            : 'Step 2: Locate Maximum (+1), Minimum (−1) & Zeros of \$y = \\sin\\theta\$!',
        description: variant == 1
            ? '• **Starts at Peak (+1):** **\$\\cos 0^\\circ = +1\$** and **\$\\cos 360^\\circ = +1\$**.\n'
            '• **Zeros (Crosses θ-axis):** **\$\\theta = 90^\\circ\$** and **\$\\theta = 270^\\circ\$**.\n'
            '• **Lowest Trough (−1):** **\$\\cos 180^\\circ = -1\$** (exact symmetry axis at **\$\\theta = 180^\\circ\$**!).'
            : '• **Starts at Zero:** **\$\\sin 0^\\circ = 0\$**, crosses again at **\$180^\\circ\$** and **\$360^\\circ\$**.\n'
            '• **Highest Peak (+1):** **\$\\sin 90^\\circ = +1\$** (max amplitude).\n'
            '• **Lowest Trough (−1):** **\$\\sin 270^\\circ = -1\$** (min value).',
        mathLinesLaTeX: variant == 1
            ? [
          '\\max(\\cos\\theta) = +1 \\text{ at } 0^\\circ, 360^\\circ; \\quad \\min(\\cos\\theta) = -1 \\text{ at } 180^\\circ',
          '\\cos\\theta = 0 \\implies \\theta = 90^\\circ, \\; 270^\\circ',
        ]
            : [
          '\\max(\\sin\\theta) = +1 \\text{ at } 90^\\circ; \\quad \\min(\\sin\\theta) = -1 \\text{ at } 270^\\circ',
          '\\sin\\theta = 0 \\implies \\theta = 0^\\circ, \\; 180^\\circ, \\; 360^\\circ',
        ],
      ),
      TrigGraphStep(
        stepNumber: 3,
        ruleUsed: 'Period (360°), Amplitude (1) & 90° Phase Shift!',
        title: 'Step 3: Both Waves Repeat Every \$360^\\circ\$ — and Cosine Is Simply Sine Shifted Left by \$90^\\circ\$!',
        description:
        '• **Period = \$360^\\circ\$:** One full wave cycle completes every **\$360^\\circ\$** (**\$\\sin(\\theta + 360^\\circ) = \\sin\\theta\$** and **\$\\cos(\\theta + 360^\\circ) = \\cos\\theta\$**).\n'
            '• **Exact 90° Shift:** **\$\\cos\\theta = \\sin(\\theta + 90^\\circ)\$**, so both graphs have the EXACT same smooth S-curve shape!\n'
            '• **Where They Meet:** **\$\\sin\\theta = \\cos\\theta\$** at **\$\\theta = 45^\\circ\$** (**\$+0.71\$**) and **\$\\theta = 225^\\circ\$** (**\$-0.71\$**)!',
        mathLinesLaTeX: [
          '\\text{Period} = 360^\\circ, \\qquad \\text{Amplitude} = 1, \\qquad \\text{Range} = [-1, \\; 1]',
          '\\cos\\theta = \\sin(\\theta + 90^\\circ)',
        ],
      ),
    ];

    final String hTex = '\\textbf{Unit-Circle Wave Animator: } $waveTex';
    return TrigGraphResult(
      graphMode: 0,
      ruleRecallTitle: 'How the Unit Circle Generates Smooth Sine & Cosine Waves!',
      ruleRecallBody:
      'Never join plotted sine/cosine points with straight ruler segments! As point **\$P(\\cos\\theta, \\sin\\theta)\$** glides smoothly around the unit circle, its vertical (**\$\\sin\\theta\$**) and horizontal (**\$\\cos\\theta\$**) projections draw smooth periodic waves of **amplitude 1** and **period \$360^\\circ\$**.',
      valueTable: TrigValueTable(
        title: 'Fundamental 30°-Interval Table (Tap Any Angle Column to Animate!)',
        subtitle:
        'Tapping any column below snaps the live Unit Circle & Wave projection directly to that angle.',
        rowHeadersLaTeX: rowHeaders,
        columns: cols,
        tappableForAnimator: true,
      ),
      finalAnswersLaTeX: {
        'Wave Function': '\\mathbf{$waveTex}',
        'Range & Amplitude': '-1 \\le y \\le 1 \\; (\\text{Amp} = 1)',
        'Period': '\\mathbf{360^\\circ}',
        'At θ = ${startDeg.round()}°': variant == 0
            ? '\\sin ${startDeg.round()}^\\circ = \\mathbf{${fmt2(math.sin(_degToRad(startDeg)))}}'
            : (variant == 1
            ? '\\cos ${startDeg.round()}^\\circ = \\mathbf{${fmt2(math.cos(_degToRad(startDeg)))}}'
            : '\\sin = ${fmt2(math.sin(_degToRad(startDeg)))}, \\; \\cos = ${fmt2(math.cos(_degToRad(startDeg)))}'),
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{Range: } [-1, 1], \\quad \\text{Period: } 360^\\circ, \\quad \\cos\\theta = \\sin(\\theta + 90^\\circ)',
      ]),
      steps: steps,
      canvasData: TrigGraphCanvasData(
        totalSteps: steps.length,
        isUnitCircleAnimator: true,
        animatorWaveType: variant,
        defaultSliderDeg: startDeg,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{Drag Slider or Tap Any 30° Table Column to Trace the Wave Live!}',
        card1Title: 'Period',
        card1LaTeX: '\\mathbf{360^\\circ}',
        card2Title: 'Range',
        card2LaTeX: '[-1, \\; +1]',
        card3Title: 'Phase Shift',
        card3LaTeX: '\\cos\\theta = \\sin(\\theta + 90^\\circ)',
        bottomSummaryLaTeX:
        '\\text{Smooth Periodic Wave: } \\; \\text{Max} = +1, \\; \\text{Min} = -1, \\; \\text{Period} = 360^\\circ',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: 30°-INTERVAL TABLE EVALUATOR (Exercise 16.3 #1a–d & #2a–d)
  // ===========================================================================
  static TrigGraphResult _solveTableEvaluator({
    required int variant, // 0=single term, 1=two terms
    required int fn1, // 0=sin, 1=cos
    required int fn2, // 0=sin, 1=cos
    required String a1Raw,
    required String k1Raw,
    required String b1Raw,
    required String m1Raw,
    required String c1Raw,
  }) {
    final double a = _parseOpt(a1Raw, 1.0);
    final double ang1 = _parseReq(k1Raw, 'Angle θ₁ (°)');
    final double c = _parseOpt(c1Raw, 0.0);
    final bool twoTerms = variant == 1;
    final double b = twoTerms ? _parseOpt(b1Raw, 1.0) : 0.0;
    final double ang2 = twoTerms ? _parseReq(m1Raw, 'Angle θ₂ (°)') : 0.0;

    final String f1Tex = fn1 == 0 ? '\\sin' : '\\cos';
    final String f2Tex = fn2 == 0 ? '\\sin' : '\\cos';
    final double raw1 =
    fn1 == 0 ? math.sin(_degToRad(ang1)) : math.cos(_degToRad(ang1));
    final double raw2 = twoTerms
        ? (fn2 == 0 ? math.sin(_degToRad(ang2)) : math.cos(_degToRad(ang2)))
        : 0.0;

    final double term1 = a * raw1;
    final double term2 = b * raw2;
    final double total = term1 + term2 + c;

    final String? surd1 = _exactSpecialTrigLaTeX(fn1, ang1);
    final String? surd2 = twoTerms ? _exactSpecialTrigLaTeX(fn2, ang2) : null;

    String buildExprTex() {
      final List<String> parts = [];
      final String aMag = (a.abs() - 1.0).abs() < 1e-9 ? '' : fmt(a.abs());
      parts.add('${a < 0 ? "-" : ""}$aMag$f1Tex ${fmt(ang1)}^\\circ');
      if (twoTerms && b.abs() > 1e-9) {
        final String bMag = (b.abs() - 1.0).abs() < 1e-9 ? '' : fmt(b.abs());
        parts.add('${b < 0 ? "- " : "+ "}$bMag$f2Tex ${fmt(ang2)}^\\circ');
      }
      if (c.abs() > 1e-9) {
        parts.add(c > 0 ? '+ ${fmt(c)}' : '- ${fmt(c.abs())}');
      }
      return parts.join(' ');
    }

    final String exprTex = buildExprTex();
    final List<TrigGraphStep> steps = [
      TrigGraphStep(
        stepNumber: 1,
        ruleUsed: 'Read Each Trigonometric Ratio from the 30° Wave / Table',
        title: twoTerms
            ? 'Step 1: Read \$$f1Tex ${fmt(ang1)}^\\circ = ${fmt2(raw1)}\$ and \$$f2Tex ${fmt(ang2)}^\\circ = ${fmt2(raw2)}\$ from the Wave!'
            : 'Step 1: Read \$$f1Tex ${fmt(ang1)}^\\circ = ${fmt2(raw1)}\$ Directly from the Curve & 30° Table!',
        description: twoTerms
            ? '• Locate **\$${fmt(ang1)}^\\circ\$** on the **$f1Tex** curve: **\$$f1Tex ${fmt(ang1)}^\\circ = ${surd1 != null ? "$surd1 \\approx " : ""}\\mathbf{${fmt2(raw1)}}\$**.\n'
            '• Locate **\$${fmt(ang2)}^\\circ\$** on the **$f2Tex** curve: **\$$f2Tex ${fmt(ang2)}^\\circ = ${surd2 != null ? "$surd2 \\approx " : ""}\\mathbf{${fmt2(raw2)}}\$**.'
            : '• Locate **\$${fmt(ang1)}^\\circ\$** on the **$f1Tex** graph and trace horizontally to the \$y\$-axis:\n'
            '• **\$$f1Tex ${fmt(ang1)}^\\circ = ${surd1 != null ? "$surd1 \\approx " : ""}\\mathbf{${fmt2(raw1)}}\$**.',
        mathLinesLaTeX: [
          '$f1Tex ${fmt(ang1)}^\\circ = ${surd1 != null ? "$surd1 \\approx " : ""}\\mathbf{${fmt2(raw1)}}',
          if (twoTerms)
            '$f2Tex ${fmt(ang2)}^\\circ = ${surd2 != null ? "$surd2 \\approx " : ""}\\mathbf{${fmt2(raw2)}}',
        ],
        isRuleRecall: true,
      ),
      TrigGraphStep(
        stepNumber: 2,
        ruleUsed: 'Substitute Into the Expression & Simplify Step-by-Step',
        title: 'Step 2: Multiply by Coefficients and Combine Terms → **\$${fmt2(total)}\$**!',
        description:
        '• Substitute the table values carefully (watching negative signs!):\n'
            '  – First term: **\$${fmt(a)} \\times (${fmt2(raw1)}) = ${fmt2(term1)}\$**.\n'
            '${twoTerms ? '  – Second term: **\$${fmt(b)} \\times (${fmt2(raw2)}) = ${fmt2(term2)}\$**.\n' : ''}'
            '${c.abs() > 1e-9 ? '  – Constant term: **\$${c > 0 ? "+${fmt(c)}" : fmt(c)}\$**.\n' : ''}'
            '• Final Sum (2 d.p.): **\$${fmt2(total)}\$** ✓!',
        mathLinesLaTeX: [
          '$exprTex = ${fmt2(term1)}${twoTerms ? (term2 >= 0 ? " + ${fmt2(term2)}" : " - ${fmt2(term2.abs())}") : ""}${c.abs() > 1e-9 ? (c > 0 ? " + ${fmt(c)}" : " - ${fmt(c.abs())}") : ""}',
          '= \\mathbf{${fmt2(total)}}',
        ],
      ),
    ];

    // Build plotted wave curves & read-off pins on [0°, 360°]
    final List<TrigCurveSpec> curves = [];
    final bool needSin = fn1 == 0 || (twoTerms && fn2 == 0);
    final bool needCos = fn1 == 1 || (twoTerms && fn2 == 1);
    if (needSin) {
      curves.add(const TrigCurveSpec(
        a: 1,
        k: 1,
        labelLaTeX: 'y = \\sin\\theta',
        legendLabel: 'y = sin θ',
        isPrimary: true,
        stepIndex: 1,
      ));
    }
    if (needCos) {
      curves.add(TrigCurveSpec(
        b: 1,
        m: 1,
        labelLaTeX: 'y = \\cos\\theta',
        legendLabel: 'y = cos θ',
        isPrimary: !needSin,
        stepIndex: 1,
      ));
    }

    double normDeg(double d) {
      double p = d % 360.0;
      if (p < 0) p += 360.0;
      return p;
    }

    final List<TrigGraphMarker> markers = [
      TrigGraphMarker(
        thetaDeg: normDeg(ang1),
        yVal: raw1,
        label: '${fn1 == 0 ? "sin" : "cos"} ${fmt(ang1)}° = ${fmt2(raw1)}',
        kind: TrigMarkerKind.readOff,
        stepIndex: 1,
        dropVerticalLine: true,
        dropHorizontalLine: true,
        labelOffsetY: raw1 >= 0 ? -16 : 16,
        activeOnSteps: const [1, 2],
      ),
      if (twoTerms)
        TrigGraphMarker(
          thetaDeg: normDeg(ang2),
          yVal: raw2,
          label: '${fn2 == 0 ? "sin" : "cos"} ${fmt(ang2)}° = ${fmt2(raw2)}',
          kind: TrigMarkerKind.readOff,
          stepIndex: 1,
          dropVerticalLine: true,
          dropHorizontalLine: true,
          labelOffsetY: raw2 >= 0 ? -16 : 16,
          activeOnSteps: const [1, 2],
        ),
    ];

    // Focused 30°-interval reference table
    final List<double> refAngles = [for (int d = 0; d <= 360; d += 30) d.toDouble()];
    final List<String> refRows = [
      if (needSin) '\\sin\\theta',
      if (needCos) '\\cos\\theta',
    ];
    final List<TrigTableColumn> refCols = refAngles.map((d) {
      return TrigTableColumn(
        angleDeg: d,
        angleHeaderLaTeX: '${d.round()}^\\circ',
        rowValuesLaTeX: [
          if (needSin) fmt2(math.sin(_degToRad(d))),
          if (needCos) fmt2(math.cos(_degToRad(d))),
        ],
      );
    }).toList();

    final String hTex = '\\textbf{Table Evaluator: } $exprTex = ${fmt2(total)}';
    return TrigGraphResult(
      graphMode: 1,
      ruleRecallTitle: 'Reading Expressions Directly from the 30° Sine & Cosine Tables',
      ruleRecallBody:
      'First read each **\$\\sin\\theta\$** or **\$\\cos\\theta\$** value cleanly to **2 decimal places** (or exact surd), then apply **BODMAS**: multiply by coefficients before adding or subtracting constants!',
      valueTable: TrigValueTable(
        title: '30°-Interval Reference Table Used:',
        rowHeadersLaTeX: refRows,
        columns: refCols,
      ),
      finalAnswersLaTeX: {
        'Expression': exprTex,
        'Value (2 d.p.)': '\\mathbf{${fmt2(total)}}',
        if (surd1 != null && !twoTerms)
          'Exact Value': '${fmt(a)}($surd1)${c.abs() > 1e-9 ? (c > 0 ? " + ${fmt(c)}" : " - ${fmt(c.abs())}") : ""}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $exprTex = \\mathbf{${fmt2(total)}}',
      ]),
      steps: steps,
      canvasData: TrigGraphCanvasData(
        totalSteps: steps.length,
        thetaMin: 0,
        thetaMax: 360,
        thetaMajorStep: 30,
        yMin: -1.5,
        yMax: 1.5,
        yMajorStep: 0.5,
        curves: curves,
        markers: markers,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{Read-Off Pins Shown on True-Scale 0°–360° Wave}',
        card1Title: 'Term 1',
        card1LaTeX: fmt2(term1),
        card2Title: twoTerms ? 'Term 2' : 'Constant',
        card2LaTeX: twoTerms ? fmt2(term2) : fmt2(c),
        card3Title: 'Final Value',
        card3LaTeX: '\\mathbf{${fmt2(total)}}',
        bottomSummaryLaTeX: '\\therefore \\; $exprTex = \\mathbf{${fmt2(total)}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: SINGLE TRIG CURVE PLOTTER & WAEC TABLE BUILDER
  // ===========================================================================
  static TrigGraphResult _solveSingleCurvePlotter({
    required String a1Raw,
    required String k1Raw,
    required String phi1Raw,
    required String b1Raw,
    required String m1Raw,
    required String phi2Raw,
    required String c1Raw,
    required String thetaMinRaw,
    required String thetaMaxRaw,
    required String thetaStepRaw,
    String typoNote = '',
  }) {
    final double a = _parseOpt(a1Raw, 0.0);
    final double k = _parseOpt(k1Raw, 1.0);
    final double phi1 = _parseOpt(phi1Raw, 0.0);
    final double b = _parseOpt(b1Raw, 0.0);
    final double m = _parseOpt(m1Raw, 1.0);
    final double phi2 = _parseOpt(phi2Raw, 0.0);
    final double c = _parseOpt(c1Raw, 0.0);

    if (a.abs() < 1e-9 && b.abs() < 1e-9) {
      throw const FormatException(
        'Please enter at least one non-zero coefficient A (for sin) or B (for cos).',
      );
    }

    final double tMin = _parseOpt(thetaMinRaw, 0.0);
    final double tMax = _parseOpt(thetaMaxRaw, 180.0);
    final double tStep = _parseOpt(thetaStepRaw, 30.0);
    if (tMax <= tMin) {
      throw const FormatException('θ_max must be strictly greater than θ_min.');
    }
    if (tStep <= 0 || tStep > tMax - tMin) {
      throw const FormatException('Step Δθ must be positive and smaller than the interval width.');
    }

    final TrigCurveSpec rawCurve = TrigCurveSpec(
      a: a,
      k: k,
      phi1: phi1,
      b: b,
      m: m,
      phi2: phi2,
      c: c,
      isPrimary: true,
      stepIndex: 2,
    );
    final String fTex = _curveFormulaLaTeX(rawCurve);
    final String fPlain = _curveFormulaPlain(rawCurve);
    final TrigCurveSpec curve = TrigCurveSpec(
      a: a,
      k: k,
      phi1: phi1,
      b: b,
      m: m,
      phi2: phi2,
      c: c,
      labelLaTeX: 'y = $fTex',
      legendLabel: 'y = $fPlain',
      isPrimary: true,
      stepIndex: 2,
    );

    final List<double> tableAngles = _buildTableAngles(tMin, tMax, tStep);
    final TrigValueTable valueTable = _buildSingleCurveTable(curve, tableAngles);

    // High-precision numerical analysis
    final List<double> roots = _findRoots(curve.evaluate, tMin, tMax);
    final ext = _findExtrema(curve.evaluate, tMin, tMax);
    final List<double> symLines = _findSymmetryLines(curve.evaluate, tMin, tMax);

    final String rootsTex = roots.isEmpty
        ? '\\text{No roots on } [${fmt(tMin)}^\\circ, ${fmt(tMax)}^\\circ]'
        : roots.map((r) => '${r.round()}^\\circ \\; (${fmt(r, maxDec: 1)}^\\circ)').join(', \\; ');
    final String rootsShortTex = roots.isEmpty
        ? '\\text{None}'
        : roots.map((r) => '${r.round()}^\\circ').join(', \\; ');
    final String maxAngTex =
    ext.maxAngles.map((d) => '${d.round()}^\\circ').join(', \\; ');
    final String minAngTex =
    ext.minAngles.map((d) => '${d.round()}^\\circ').join(', \\; ');
    final String symTex = symLines.isEmpty
        ? '\\text{No global symmetry axis in } (${fmt(tMin)}^\\circ, ${fmt(tMax)}^\\circ)'
        : symLines.map((s) => '\\theta = ${fmt(s)}^\\circ').join(', \\; ');

    final List<TrigGraphStep> steps = [
      TrigGraphStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Build Complete 2-d.p. Table of Values',
        title: 'Step 1: Evaluate Each Component Row of \$y = $fTex\$ from \$${fmt(tMin)}^\\circ\$ to \$${fmt(tMax)}^\\circ\$ (Step \$${fmt(tStep)}^\\circ\$)',
        description:
        '• Always break compound waves into separate rows (sin term, cos term, constant) rounded cleanly to **2 decimal places** before adding down each column.\n'
            '• Inspect the full scrollable **Table of Values** directly above the graph — every purple dot on the board matches one table pair **\$(\\theta, y)\$**!',
        mathLinesLaTeX: [
          'y = $fTex \\quad (${fmt(tMin)}^\\circ \\le \\theta \\le ${fmt(tMax)}^\\circ, \\; \\Delta\\theta = ${fmt(tStep)}^\\circ)',
          '\\text{Start: } (${fmt(tMin)}^\\circ, \\; ${fmt2(curve.evaluate(tMin))}), \\qquad \\text{End: } (${fmt(tMax)}^\\circ, \\; ${fmt2(curve.evaluate(tMax))})',
        ],
        isRuleRecall: true,
      ),
      TrigGraphStep(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Plot Points & Draw Smooth Freehand Curve (NO Ruler!)',
        title: 'Step 2: Plot All ${tableAngles.length} Table Points on True-Scale Graph Paper & Join Smoothly!',
        description:
        '• Choose uniform WAEC graph-paper axes (**2 cm to ${fmt(_computeNiceThetaStep(tMin, tMax, tStep))}°** horizontally, uniform scale vertically with 5 subdivisions per major square).\n'
            '• Join consecutive points with ONE continuous, smooth curve (never jagged straight lines!).',
        mathLinesLaTeX: ['\\text{Smooth Curve Drawn: } \\; y = $fTex'],
      ),
      TrigGraphStep(
        stepNumber: 3,
        ruleUsed: 'Step 3 — Read Roots (y = 0) Where Curve Crosses θ-Axis',
        title: roots.isEmpty
            ? 'Step 3: Check \$y = 0\$ Interceptions → Curve Never Crosses the \$\\theta\$-Axis!'
            : 'Step 3: Pin All ${roots.length} Root(s) Where \$y = 0\$ → **\$$rootsShortTex\$** (Nearest Degree)!',
        description: roots.isEmpty
            ? '• Because **\$y_{\\min} = ${fmt2(ext.minVal)}\$** and **\$y_{\\max} = ${fmt2(ext.maxVal)}\$** stay strictly on one side of **\$y = 0\$**, the equation **\$$fTex = 0\$** has **no real roots** in this interval.'
            : '• Read the exact **\$\\theta\$**-coordinates where the crimson curve crosses the horizontal **\$y = 0\$** axis (marked with glowing green pins):\n'
            '• **\$\\theta \\approx $rootsTex\$** ✓!',
        mathLinesLaTeX: ['$fTex = 0 \\implies \\theta \\approx \\mathbf{$rootsTex}'],
      ),
      TrigGraphStep(
        stepNumber: 4,
        ruleUsed: 'Step 4 — Read Maximum, Minimum & Line(s) of Symmetry',
        title: 'Step 4: Maximum **\$y_{\\max} \\approx ${fmt2(ext.maxVal)}\$** at **\$$maxAngTex\$** • Minimum **\$y_{\\min} \\approx ${fmt2(ext.minVal)}\$** at **\$$minAngTex\$**!',
        description:
        '• **Highest Peak (Maximum):** **\$y_{\\max} \\approx ${fmt2(ext.maxVal)}\$** occurring at **\$\\theta \\approx $maxAngTex\$**.\n'
            '• **Lowest Trough (Minimum):** **\$y_{\\min} \\approx ${fmt2(ext.minVal)}\$** occurring at **\$\\theta \\approx $minAngTex\$**.\n'
            '• **Symmetry Analysis:** ${symLines.isEmpty ? 'The wave is NOT mirror-symmetric about a single vertical axis inside the plotted span.' : 'Exact vertical line of symmetry at **\$$symTex\$** (violet dashed line on graph paper)!' }',
        mathLinesLaTeX: [
          'y_{\\max} \\approx \\mathbf{${fmt2(ext.maxVal)}} \\text{ at } \\theta \\approx $maxAngTex',
          'y_{\\min} \\approx \\mathbf{${fmt2(ext.minVal)}} \\text{ at } \\theta \\approx $minAngTex',
          if (symLines.isNotEmpty) '\\text{Line of Symmetry: } \\; \\mathbf{$symTex}',
        ],
      ),
    ];

    // Assemble markers & symmetry lines
    final List<TrigGraphMarker> markers = [
      for (final deg in tableAngles)
        TrigGraphMarker(
          thetaDeg: deg,
          yVal: curve.evaluate(deg),
          label: '',
          kind: TrigMarkerKind.tablePoint,
          stepIndex: 1,
        ),
      for (int i = 0; i < roots.length; i++)
        TrigGraphMarker(
          thetaDeg: roots[i],
          yVal: 0.0,
          label: '${roots[i].round()}°',
          kind: TrigMarkerKind.root,
          stepIndex: 3,
          labelOffsetY: i.isEven ? -18.0 : 18.0,
          activeOnSteps: const [3],
        ),
      for (final d in ext.maxAngles)
        TrigGraphMarker(
          thetaDeg: d,
          yVal: ext.maxVal,
          label: 'Max (${d.round()}°, ${fmt2(ext.maxVal)})',
          kind: TrigMarkerKind.maximum,
          stepIndex: 4,
          dropHorizontalLine: true,
          labelOffsetY: -18.0,
          activeOnSteps: const [4],
        ),
      for (final d in ext.minAngles)
        TrigGraphMarker(
          thetaDeg: d,
          yVal: ext.minVal,
          label: 'Min (${d.round()}°, ${fmt2(ext.minVal)})',
          kind: TrigMarkerKind.minimum,
          stepIndex: 4,
          dropHorizontalLine: true,
          labelOffsetY: 18.0,
          activeOnSteps: const [4],
        ),
    ];

    final List<TrigSymmetryLine> symOverlays = [
      for (final s in symLines)
        TrigSymmetryLine(
          thetaDeg: s,
          label: 'Symmetry: θ = ${fmt(s)}°',
          stepIndex: 4,
          activeOnSteps: const [4],
        ),
    ];

    final yBounds = _computeNiceYBounds([curve], tMin, tMax);
    final double majorTheta = _computeNiceThetaStep(tMin, tMax, tStep);
    final String hTex = '\\textbf{Graph of } y = $fTex \\; (${fmt(tMin)}^\\circ \\le \\theta \\le ${fmt(tMax)}^\\circ)';

    return TrigGraphResult(
      graphMode: 2,
      ruleRecallTitle: 'WAEC & SS1 Trigonometric Graph Checklist',
      ruleRecallBody:
      '1. Compute each term row cleanly to **2 d.p.** 2. Plot on uniform graph paper & join with a **smooth freehand curve**. 3. Read **roots** where the curve cuts **\$y = 0\$**, and **max/min** at turning peaks & troughs!',
      typoNotice: typoNote,
      valueTable: valueTable,
      finalAnswersLaTeX: {
        'Roots (y = 0)': roots.isEmpty ? '\\text{None}' : '\\mathbf{$rootsShortTex}',
        'Maximum Value': 'y_{\\max} \\approx \\mathbf{${fmt2(ext.maxVal)}} \\; (\\theta \\approx $maxAngTex)',
        'Minimum Value': 'y_{\\min} \\approx \\mathbf{${fmt2(ext.minVal)}} \\; (\\theta \\approx $minAngTex)',
        'Line of Symmetry': symLines.isEmpty ? '\\text{None (Full Span)}' : '\\mathbf{$symTex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{Roots: } $rootsShortTex, \\quad y_{\\max} \\approx ${fmt2(ext.maxVal)}, \\quad y_{\\min} \\approx ${fmt2(ext.minVal)}',
      ]),
      steps: steps,
      canvasData: TrigGraphCanvasData(
        totalSteps: steps.length,
        thetaMin: tMin,
        thetaMax: tMax,
        thetaMajorStep: majorTheta,
        yMin: yBounds.yMin,
        yMax: yBounds.yMax,
        yMajorStep: yBounds.yStep,
        curves: [curve],
        markers: markers,
        symmetryLines: symOverlays,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{Max} \\approx ${fmt2(ext.maxVal)} \\; | \\; \\text{Min} \\approx ${fmt2(ext.minVal)} \\; | \\; \\text{Roots: } $rootsShortTex',
        card1Title: 'Roots (y = 0)',
        card1LaTeX: rootsShortTex,
        card2Title: 'Max Value',
        card2LaTeX: '\\mathbf{${fmt2(ext.maxVal)}}',
        card3Title: 'Min Value',
        card3LaTeX: '\\mathbf{${fmt2(ext.minVal)}}',
        bottomSummaryLaTeX:
        '\\text{Roots: } \\mathbf{$rootsShortTex} \\quad | \\quad y_{\\max} \\approx ${fmt2(ext.maxVal)} \\text{ at } $maxAngTex \\quad | \\quad y_{\\min} \\approx ${fmt2(ext.minVal)} \\text{ at } $minAngTex',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: DUAL-CURVE GRAPHICAL EQUATION SOLVER (y₁ = y₂ on [θ_min, θ_max])
  // ===========================================================================
  static TrigGraphResult _solveDualCurveSolver({
    required String a1Raw,
    required String k1Raw,
    required String phi1Raw,
    required String b1Raw,
    required String m1Raw,
    required String phi2Raw,
    required String c1Raw,
    required String a2Raw,
    required String k2Raw,
    required String phi3Raw,
    required String b2Raw,
    required String m2Raw,
    required String phi4Raw,
    required String c2Raw,
    required String thetaMinRaw,
    required String thetaMaxRaw,
    required String thetaStepRaw,
    String typoNote = '',
  }) {
    final double a1 = _parseOpt(a1Raw, 0.0);
    final double k1 = _parseOpt(k1Raw, 1.0);
    final double p1 = _parseOpt(phi1Raw, 0.0);
    final double b1 = _parseOpt(b1Raw, 0.0);
    final double m1 = _parseOpt(m1Raw, 1.0);
    final double p2 = _parseOpt(phi2Raw, 0.0);
    final double c1 = _parseOpt(c1Raw, 0.0);

    final double a2 = _parseOpt(a2Raw, 0.0);
    final double k2 = _parseOpt(k2Raw, 1.0);
    final double p3 = _parseOpt(phi3Raw, 0.0);
    final double b2 = _parseOpt(b2Raw, 0.0);
    final double m2 = _parseOpt(m2Raw, 1.0);
    final double p4 = _parseOpt(phi4Raw, 0.0);
    final double c2 = _parseOpt(c2Raw, 0.0);

    if (a1.abs() < 1e-9 && b1.abs() < 1e-9 && c1.abs() < 1e-9) {
      throw const FormatException('Please enter coefficients for Curve 1 (y₁).');
    }
    if (a2.abs() < 1e-9 && b2.abs() < 1e-9 && c2.abs() < 1e-9) {
      throw const FormatException('Please enter coefficients for Curve 2 (y₂).');
    }

    final double tMin = _parseOpt(thetaMinRaw, 0.0);
    final double tMax = _parseOpt(thetaMaxRaw, 180.0);
    final double tStep = _parseOpt(thetaStepRaw, 30.0);
    if (tMax <= tMin) {
      throw const FormatException('θ_max must be strictly greater than θ_min.');
    }

    final TrigCurveSpec raw1 = TrigCurveSpec(
      a: a1,
      k: k1,
      phi1: p1,
      b: b1,
      m: m1,
      phi2: p2,
      c: c1,
    );
    final TrigCurveSpec raw2 = TrigCurveSpec(
      a: a2,
      k: k2,
      phi1: p3,
      b: b2,
      m: m2,
      phi2: p4,
      c: c2,
    );

    final String f1Tex = _curveFormulaLaTeX(raw1);
    final String f2Tex = _curveFormulaLaTeX(raw2);
    final String f1Plain = _curveFormulaPlain(raw1);
    final String f2Plain = _curveFormulaPlain(raw2);

    final TrigCurveSpec curve1 = TrigCurveSpec(
      a: a1,
      k: k1,
      phi1: p1,
      b: b1,
      m: m1,
      phi2: p2,
      c: c1,
      labelLaTeX: 'y_1 = $f1Tex',
      legendLabel: 'y₁ = $f1Plain',
      isPrimary: true,
      stepIndex: 2,
    );
    final TrigCurveSpec curve2 = TrigCurveSpec(
      a: a2,
      k: k2,
      phi1: p3,
      b: b2,
      m: m2,
      phi2: p4,
      c: c2,
      labelLaTeX: 'y_2 = $f2Tex',
      legendLabel: 'y₂ = $f2Plain',
      isPrimary: false,
      stepIndex: 3,
    );

    final List<double> tableAngles = _buildTableAngles(tMin, tMax, tStep);
    final TrigValueTable dualTable = TrigValueTable(
      title: 'Dual-Curve Table of Values (Both Curves Rounded to 2 d.p.):',
      subtitle:
      'Compare y₁ and y₂ across every angle — wherever y₁ − y₂ changes sign, the two curves intersect!',
      rowHeadersLaTeX: ['y_1 = $f1Tex', 'y_2 = $f2Tex'],
      columns: tableAngles
          .map((deg) => TrigTableColumn(
        angleDeg: deg,
        angleHeaderLaTeX: '${fmt(deg)}^\\circ',
        rowValuesLaTeX: [
          fmt2(curve1.evaluate(deg)),
          fmt2(curve2.evaluate(deg)),
        ],
      ))
          .toList(),
    );

    // Intersections where y1(θ) - y2(θ) = 0
    final List<double> intersections = _findRoots(
          (deg) => curve1.evaluate(deg) - curve2.evaluate(deg),
      tMin,
      tMax,
    );
    final ext1 = _findExtrema(curve1.evaluate, tMin, tMax);

    final String interShortTex = intersections.isEmpty
        ? '\\text{No Intersections}'
        : intersections.map((d) => '${fmt(d, maxDec: 1)}^\\circ').join(', \\; ');
    final String interRoundTex = intersections.isEmpty
        ? '\\text{None}'
        : intersections.map((d) => '${d.round()}^\\circ').join(', \\; ');

    final List<TrigGraphStep> steps = [
      TrigGraphStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Split the Equation Into Two Curves y₁ and y₂',
        title: 'Step 1: Set \$y_1 = $f1Tex\$ & \$y_2 = $f2Tex\$ and Build the Combined 2-d.p. Table!',
        description:
        '• To solve **\$$f1Tex = $f2Tex\$** graphically, plot BOTH sides on the **exact same axes**.\n'
            '• Wherever the two smooth curves cross (**\$y_1 = y_2\$**), drop a vertical dashed line down to the **\$\\theta\$**-axis to read the solution!',
        mathLinesLaTeX: [
          '\\text{Curve 1 (Red): } \\; y_1 = $f1Tex',
          '\\text{Curve 2 (Blue): } \\; y_2 = $f2Tex',
        ],
        isRuleRecall: true,
      ),
      TrigGraphStep(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Plot Primary Curve y₁ (Crimson Red)',
        title: 'Step 2: Draw Smooth Curve \$y_1 = $f1Tex\$ (Max ≈ \$${fmt2(ext1.maxVal)}\$ at \$${ext1.maxAngles.first.round()}^\\circ\$)!',
        description:
        '• Plot all ${tableAngles.length} values of **\$y_1\$** from the table and draw a smooth crimson wave.\n'
            '• Note for follow-up questions: the maximum value of **\$y_1\$** on this interval is **\$${fmt2(ext1.maxVal)}\$** (at **\$\\theta \\approx ${ext1.maxAngles.map((d) => "${d.round()}^\\circ").join(", ")}\$**).',
        mathLinesLaTeX: [
          'y_1 = $f1Tex \\quad (\\max y_1 \\approx \\mathbf{${fmt2(ext1.maxVal)}})',
        ],
      ),
      TrigGraphStep(
        stepNumber: 3,
        ruleUsed: 'Step 3 — Superimpose Second Curve y₂ (Indigo Blue)',
        title: 'Step 3: Plot \$y_2 = $f2Tex\$ on the EXACT Same Axes!',
        description:
        '• Using the same horizontal and vertical scales, plot **\$y_2\$** in Indigo Blue directly over **\$y_1\$**.',
        mathLinesLaTeX: ['y_2 = $f2Tex'],
      ),
      TrigGraphStep(
        stepNumber: 4,
        ruleUsed: 'Step 4 — Pin Every Intersection & Drop Verticals to θ-Axis!',
        title: intersections.isEmpty
            ? 'Step 4: The Two Curves Never Intersect on \$[${fmt(tMin)}^\\circ, ${fmt(tMax)}^\\circ]\$!'
            : 'Step 4: Read All ${intersections.length} Intersection(s) → **\$\\theta \\approx $interShortTex\$**!',
        description: intersections.isEmpty
            ? '• No crossing point exists inside **\$[${fmt(tMin)}^\\circ, ${fmt(tMax)}^\\circ]\$**.'
            : '• Every glowing green pin marks an exact crossing where **\$y_1(\\theta) = y_2(\\theta)\$**:\n'
            '${intersections.map((d) => '  – **\$\\theta \\approx ${fmt(d, maxDec: 1)}^\\circ\$** (nearest degree: **\$${d.round()}^\\circ\$**, common height **\$y \\approx ${fmt2(curve1.evaluate(d))}\$**).').join('\n')}',
        mathLinesLaTeX: [
          if (intersections.isNotEmpty)
            '\\therefore \\; \\theta \\approx \\mathbf{$interShortTex} \\quad (\\text{Nearest deg: } $interRoundTex)',
        ],
      ),
    ];

    final List<TrigGraphMarker> markers = [
      for (int i = 0; i < intersections.length; i++)
        TrigGraphMarker(
          thetaDeg: intersections[i],
          yVal: curve1.evaluate(intersections[i]),
          label: '${fmt(intersections[i], maxDec: 1)}°',
          kind: TrigMarkerKind.intersection,
          stepIndex: 4,
          dropVerticalLine: true,
          labelOffsetY: i.isEven ? -18.0 : 18.0,
          activeOnSteps: const [4],
        ),
    ];

    final yBounds = _computeNiceYBounds([curve1, curve2], tMin, tMax);
    final double majorTheta = _computeNiceThetaStep(tMin, tMax, tStep);
    final String hTex = '\\textbf{Dual-Curve Solver: } $f1Tex = $f2Tex';

    return TrigGraphResult(
      graphMode: 3,
      ruleRecallTitle: 'Dual-Curve Graphical Method: Solutions = Intersection θ-Coordinates!',
      ruleRecallBody:
      'When solving **\$f(\\theta) = g(\\theta)\$** graphically, draw **\$y_1 = f(\\theta)\$** (Red) and **\$y_2 = g(\\theta)\$** (Blue) on the **same axes**. Every point where the two curves cross gives a root directly below on the **\$\\theta\$**-axis!',
      typoNotice: typoNote,
      valueTable: dualTable,
      finalAnswersLaTeX: {
        'Solutions (1 d.p.)': '\\mathbf{$interShortTex}',
        'Nearest Degree': '\\mathbf{$interRoundTex}',
        'Max of Curve 1 (y₁)':
        '\\mathbf{${fmt2(ext1.maxVal)}} \\text{ at } ${ext1.maxAngles.first.round()}^\\circ',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $f1Tex = $f2Tex \\implies \\theta \\approx \\mathbf{$interShortTex}',
      ]),
      steps: steps,
      canvasData: TrigGraphCanvasData(
        totalSteps: steps.length,
        thetaMin: tMin,
        thetaMax: tMax,
        thetaMajorStep: majorTheta,
        yMin: yBounds.yMin,
        yMax: yBounds.yMax,
        yMajorStep: yBounds.yStep,
        curves: [curve1, curve2],
        markers: markers,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{Red: } y_1 \\; | \\; \\text{Blue: } y_2 \\; | \\; \\text{Green Pins: } \\theta \\approx $interRoundTex',
        card1Title: 'Crossings Found',
        card1LaTeX: '\\mathbf{${intersections.length}}',
        card2Title: 'Max of y₁',
        card2LaTeX: '\\mathbf{${fmt2(ext1.maxVal)}}',
        card3Title: 'Solutions θ',
        card3LaTeX: '\\mathbf{$interRoundTex}',
        bottomSummaryLaTeX:
        '\\therefore \\; \\theta \\approx \\mathbf{$interShortTex} \\quad (${fmt(tMin)}^\\circ \\le \\theta \\le ${fmt(tMax)}^\\circ)',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: HORIZONTAL-LINE ROOT FINDER (f(θ) = targetY — Note 3, p. 225)
  // ===========================================================================
  static TrigGraphResult _solveHorizontalLineRoots({
    required String a1Raw,
    required String k1Raw,
    required String phi1Raw,
    required String b1Raw,
    required String m1Raw,
    required String phi2Raw,
    required String c1Raw,
    required String targetYRaw,
    required String thetaMinRaw,
    required String thetaMaxRaw,
    required String thetaStepRaw,
  }) {
    final double a = _parseOpt(a1Raw, 0.0);
    final double k = _parseOpt(k1Raw, 1.0);
    final double phi1 = _parseOpt(phi1Raw, 0.0);
    final double b = _parseOpt(b1Raw, 0.0);
    final double m = _parseOpt(m1Raw, 1.0);
    final double phi2 = _parseOpt(phi2Raw, 0.0);
    final double c = _parseOpt(c1Raw, 0.0);
    if (a.abs() < 1e-9 && b.abs() < 1e-9) {
      throw const FormatException(
        'Please enter at least one non-zero sin or cos coefficient.',
      );
    }

    final double targetY = _parseReq(targetYRaw, 'Target Horizontal Line y = k');
    final double tMin = _parseOpt(thetaMinRaw, 0.0);
    final double tMax = _parseOpt(thetaMaxRaw, 360.0);
    final double tStep = _parseOpt(thetaStepRaw, 30.0);
    if (tMax <= tMin) {
      throw const FormatException('θ_max must be strictly greater than θ_min.');
    }

    final TrigCurveSpec raw = TrigCurveSpec(
      a: a,
      k: k,
      phi1: phi1,
      b: b,
      m: m,
      phi2: phi2,
      c: c,
    );
    final String fTex = _curveFormulaLaTeX(raw);
    final String fPlain = _curveFormulaPlain(raw);
    final TrigCurveSpec curve = TrigCurveSpec(
      a: a,
      k: k,
      phi1: phi1,
      b: b,
      m: m,
      phi2: phi2,
      c: c,
      labelLaTeX: 'y = $fTex',
      legendLabel: 'y = $fPlain',
      isPrimary: true,
      stepIndex: 1,
    );

    final List<double> tableAngles = _buildTableAngles(tMin, tMax, tStep);
    final TrigValueTable valueTable = _buildSingleCurveTable(curve, tableAngles);

    final List<double> solutions =
    _findRoots((deg) => curve.evaluate(deg) - targetY, tMin, tMax);
    final ext = _findExtrema(curve.evaluate, tMin, tMax);

    final String solExactTex = solutions.isEmpty
        ? '\\text{No Real Solution on } [${fmt(tMin)}^\\circ, ${fmt(tMax)}^\\circ]'
        : solutions.map((d) => '${fmt(d, maxDec: 1)}^\\circ').join(', \\; ');
    final String solShortTex = solutions.isEmpty
        ? '\\text{None}'
        : solutions.map((d) => '${d.round()}^\\circ').join(', \\; ');

    final List<TrigGraphStep> steps = [
      TrigGraphStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Draw the Smooth Wave Curve y = f(θ)',
        title: 'Step 1: Plot \$y = $fTex\$ on \$${fmt(tMin)}^\\circ \\le \\theta \\le ${fmt(tMax)}^\\circ\$!',
        description:
        '• The wave ranges from **\$y_{\\min} \\approx ${fmt2(ext.minVal)}\$** up to **\$y_{\\max} \\approx ${fmt2(ext.maxVal)}\$**.',
        mathLinesLaTeX: ['y = $fTex \\quad (${fmt2(ext.minVal)} \\le y \\le ${fmt2(ext.maxVal)})'],
        isRuleRecall: true,
      ),
      TrigGraphStep(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Draw Horizontal Ruler Line y = ${fmt(targetY)} Across the Graph',
        title: 'Step 2: Draw the Horizontal Dashed Line \$y = ${fmt(targetY)}\$ Parallel to the \$\\theta\$-Axis!',
        description:
        '• Locate **\$y = ${fmt(targetY)}\$** on the vertical axis and draw a straight horizontal line right across the wave.\n'
            '• Notice how a horizontal line cuts a full sine or cosine wave **twice** per cycle (visually proving why there are **2 ASTC solutions** in **\$0^\\circ \\le \\theta \\le 360^\\circ\$**!).',
        mathLinesLaTeX: ['y = ${fmt(targetY)}'],
      ),
      TrigGraphStep(
        stepNumber: 3,
        ruleUsed: 'Step 3 — Drop Vertical Arrows From Every Crossing to the θ-Axis',
        title: solutions.isEmpty
            ? 'Step 3: Line \$y = ${fmt(targetY)}\$ Misses the Curve → **No Real Solution**!'
            : 'Step 3: Read All ${solutions.length} Root(s) Below the Crossings → **\$\\theta = $solExactTex\$**!',
        description: solutions.isEmpty
            ? '• Because **\$${fmt(targetY)}\$** lies outside the curve\'s vertical range **\$[${fmt2(ext.minVal)}, \\; ${fmt2(ext.maxVal)}]\$**, the horizontal line never touches the wave!'
            : '• Drop a vertical dashed line straight down from each glowing green intersection pin to the **\$\\theta\$**-axis:\n'
            '• **\$\\theta = $solExactTex\$** ✓!',
        mathLinesLaTeX: [
          '$fTex = ${fmt(targetY)} \\implies \\theta = \\mathbf{$solExactTex}',
        ],
      ),
    ];

    final List<TrigGraphMarker> markers = [
      for (int i = 0; i < solutions.length; i++)
        TrigGraphMarker(
          thetaDeg: solutions[i],
          yVal: targetY,
          label: '${fmt(solutions[i], maxDec: 1)}°',
          kind: TrigMarkerKind.root,
          stepIndex: 3,
          dropVerticalLine: true,
          labelOffsetY: i.isEven ? -18.0 : 18.0,
          activeOnSteps: const [3],
        ),
    ];

    final yBounds =
    _computeNiceYBounds([curve], tMin, tMax, includeY: targetY);
    final double majorTheta = _computeNiceThetaStep(tMin, tMax, tStep);
    final String hTex = '\\textbf{Horizontal-Line Read-Off: } $fTex = ${fmt(targetY)}';

    return TrigGraphResult(
      graphMode: 4,
      ruleRecallTitle: 'Why Basic Sine & Cosine Equations Have TWO Solutions in 0°–360°!',
      ruleRecallBody:
      'Drawing the horizontal line **\$y = k\$** across a wave shows immediately how many times the curve hits height **\$k\$** — for **\$-1 < k < +1\$**, a single wave cycle ALWAYS crosses twice!',
      valueTable: valueTable,
      finalAnswersLaTeX: {
        'Target Line': 'y = ${fmt(targetY)}',
        'Number of Roots': '\\mathbf{${solutions.length}}',
        'Solutions θ': '\\mathbf{$solExactTex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $fTex = ${fmt(targetY)} \\implies \\theta = \\mathbf{$solExactTex}',
      ]),
      steps: steps,
      canvasData: TrigGraphCanvasData(
        totalSteps: steps.length,
        thetaMin: tMin,
        thetaMax: tMax,
        thetaMajorStep: majorTheta,
        yMin: yBounds.yMin,
        yMax: yBounds.yMax,
        yMajorStep: yBounds.yStep,
        curves: [curve],
        markers: markers,
        horizontalTarget: TrigHorizontalTarget(
          yTarget: targetY,
          label: 'y = ${fmt(targetY)}',
          stepIndex: 2,
          activeOnSteps: const [2, 3],
        ),
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{Orange Line: } y = ${fmt(targetY)} \\; | \\; \\text{Roots: } \\theta = $solShortTex',
        card1Title: 'Target Line',
        card1LaTeX: 'y = ${fmt(targetY)}',
        card2Title: 'Crossings',
        card2LaTeX: '\\mathbf{${solutions.length}}',
        card3Title: 'Roots θ',
        card3LaTeX: '\\mathbf{$solShortTex}',
        bottomSummaryLaTeX:
        '\\therefore \\; $fTex = ${fmt(targetY)} \\implies \\theta = \\mathbf{$solExactTex}',
      ),
    );
  }
}