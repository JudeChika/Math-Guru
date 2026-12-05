import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'graphical_representation_models.dart';

class GraphicalRepresentationLogic {
  // ===========================================================================
  // CURATED SS1, WAEC & JAMB GRAPHICAL REPRESENTATION PRESETS (Zero page nums!)
  // ===========================================================================
  static const List<GraphRepPreset> examPresets = [
    // Mode 0: Vertical & Horizontal Line Graphs
    GraphRepPreset(
      chipLabel: "Vertical Line Graph: Favourite Colours (30 Students)",
      chartMode: 0,
      variant: 0,
      xLabel: 'Colour',
      yLabel: 'Number of Students',
      dataRaw: 'White:2, Red:7, Blue:6, Green:7, Yellow:8',
    ),
    GraphRepPreset(
      chipLabel: "Horizontal Line Graph: Driver Licence Classes (20 Drivers)",
      chartMode: 0,
      variant: 1,
      xLabel: 'Class of Drivers',
      yLabel: 'Number of Drivers',
      dataRaw: 'A:3, B:6, C:7, D:4',
    ),
    GraphRepPreset(
      chipLabel: "WAEC Line Graph: Edo State Company Expenditure (₦'000)",
      chartMode: 0,
      variant: 0,
      connectTrendLine: true,
      xLabel: 'Description',
      yLabel: "Expenditure (₦'000)",
      dataRaw: 'Wages:25, Fuel:15, Raw Mat:65, Maint:5, Misc:10',
    ),

    // Mode 1: Vertical & Horizontal Bar Charts + WAEC Analytics
    GraphRepPreset(
      chipLabel: "WAEC Bar Chart Read-Off: English Marks (Pass ≥ 50% & 35–50%)",
      chartMode: 1,
      variant: 0,
      xLabel: '% Marks',
      yLabel: 'Number of Students',
      dataRaw: '20:20, 35:35, 40:40, 50:45, 65:25, 80:15',
      p1: '>= 50',
      p2: '35-50',
    ),
    GraphRepPreset(
      chipLabel: "Vertical Bar Chart: SS1 Shoe Sizes (30 Students)",
      chartMode: 1,
      variant: 0,
      xLabel: 'Shoe Sizes',
      yLabel: 'Number of Students',
      dataRaw: '5:3, 6:4, 7:6, 8:8, 9:6, 10:2, 11:1',
    ),
    GraphRepPreset(
      chipLabel: "Horizontal Bar Chart: Weekly Rainfall in July (mm)",
      chartMode: 1,
      variant: 1,
      xLabel: 'Day of Week',
      yLabel: 'Rainfall (mm)',
      dataRaw: 'Mon:20, Tue:25, Wed:29, Thu:35, Fri:24, Sat:40, Sun:15',
    ),

    // Mode 2: Equal-Width Histogram (True Class Boundaries)
    GraphRepPreset(
      chipLabel: "WAEC Histogram: 30 Iron Rods (45–49 ... 80–84, True Boundaries)",
      chartMode: 2,
      variant: 0,
      xLabel: 'Length (cm)',
      yLabel: 'Frequency',
      dataRaw:
      '45-49:1, 50-54:3, 55-59:6, 60-64:7, 65-69:6, 70-74:4, 75-79:2, 80-84:1',
      typoNote:
      'True-Boundary Fix: Textbook Fig. 19.5 labels the horizontal ticks 45, 50, 55... instead of true boundaries. Our histogram places every touching bar edge strictly on 44.5, 49.5, 54.5, ..., 84.5 with a clean x-axis scale break!',
    ),
    GraphRepPreset(
      chipLabel: "Exam Marks Histogram (50 Students, 10–19 ... 50–59)",
      chartMode: 2,
      variant: 0,
      xLabel: 'Marks',
      yLabel: 'Number of Students',
      dataRaw: '10-19:8, 20-29:8, 30-39:15, 40-49:12, 50-59:7',
    ),
    GraphRepPreset(
      chipLabel: "JAMB Histogram Read-Off: Scored Above 40% → 46.67%",
      chartMode: 2,
      variant: 0,
      xLabel: 'Marks (%)',
      yLabel: 'Number of Students',
      dataRaw: '0-20:6, 20-40:10, 40-60:8, 60-80:4, 80-100:2',
      p1: '> 40',
    ),
    GraphRepPreset(
      chipLabel: "Raw Data → Histogram: 40 Math Marks (0–9 ... 50–59)",
      chartMode: 2,
      variant: 0,
      xLabel: 'Marks',
      yLabel: 'Number of Pupils',
      dataRaw: '0-9:4, 10-19:5, 20-29:6, 30-39:12, 40-49:8, 50-59:5',
    ),

    // Mode 3: Unequal-Width Frequency-Density Histogram (Objective 4!)
    GraphRepPreset(
      chipLabel: "Unequal-Width Histogram: Frequency Density (Widths 10, 10, 20, 30)",
      chartMode: 3,
      xLabel: 'Score Interval',
      yLabel: 'Frequency Density (f ÷ w)',
      dataRaw: '0-9:5, 10-19:8, 20-39:24, 40-69:18',
    ),
    GraphRepPreset(
      chipLabel: "Unequal-Width Continuous Ages: Widths 5, 5, 10, 20",
      chartMode: 3,
      xLabel: 'Age Group (Years)',
      yLabel: 'Frequency Density (f ÷ w)',
      dataRaw: '0-5:6, 5-10:9, 10-20:16, 20-40:14',
    ),

    // Mode 4: Bar Chart vs. Histogram Visual Comparator (Objective 5!)
    GraphRepPreset(
      chipLabel: "Compare: Bar Chart vs. Histogram (5 Key Exam Differences)",
      chartMode: 4,
    ),
  ];

  // ===========================================================================
  // FORMATTING & PARSING HELPERS
  // ===========================================================================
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|%|Σ)');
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
          case '→':
            out.write(' \\to ');
            break;
          case '≈':
            out.write(' \\approx ');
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
          case '%':
            out.write('\\%');
            break;
          case 'Σ':
            out.write('\\sum ');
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
      List<GraphRepStep> steps,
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

  /// Parses `Category:Frequency` pairs like `White:2, Red:7, Blue:6` or `20:20, 35:35`.
  static List<DiscreteChartItem> _parseDiscretePairs(String raw) {
    final String cleaned = raw.replaceAll('−', '-').trim();
    if (cleaned.isEmpty) {
      throw const FormatException(
        'Please enter Category:Frequency pairs separated by commas (e.g. White:2, Red:7, Blue:6).',
      );
    }

    final List<String> entries = cleaned
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final List<({String label, double? numVal, double freq})> parsed = [];
    double maxF = 0.0;

    for (final entry in entries) {
      final int sep = entry.contains(':')
          ? entry.lastIndexOf(':')
          : entry.lastIndexOf('=');
      if (sep <= 0 || sep >= entry.length - 1) {
        throw FormatException(
          'Invalid entry "$entry". Use "Category:Frequency" format, e.g. "Red:7" or "50:45".',
        );
      }
      final String lbl = entry.substring(0, sep).trim();
      final String fStr = entry.substring(sep + 1).trim();
      final double? f = double.tryParse(fStr);
      if (f == null || !f.isFinite || f < 0) {
        throw FormatException('Invalid frequency "$fStr" in "$entry".');
      }
      if (f > maxF) maxF = f;
      final double? nv = double.tryParse(lbl.replaceAll('%', '').trim());
      parsed.add((label: lbl, numVal: nv, freq: f));
    }

    if (parsed.length < 2) {
      throw const FormatException('Please enter at least 2 categories to draw a chart.');
    }

    return parsed
        .map((p) => DiscreteChartItem(
      label: p.label,
      numericValue: p.numVal,
      frequency: p.freq,
      isModal: maxF > 0 && (p.freq - maxF).abs() < 1e-9,
    ))
        .toList();
  }

  /// Parses grouped `Lower-Upper:Frequency` pairs like `45-49:1, 50-54:3`
  /// OR continuous touching intervals like `0-20:6, 20-40:10`.
  /// Automatically computes exact True Class Boundaries!
  static List<HistogramBinData> _parseGroupedBins(String raw) {
    final String cleaned = raw
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll('−', '-')
        .trim();
    if (cleaned.isEmpty) {
      throw const FormatException(
        'Please enter Class:Frequency pairs separated by commas (e.g. 45-49:1, 50-54:3, 55-59:6).',
      );
    }

    final List<String> entries = cleaned
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final List<({double lo, double hi, double freq})> rawBins = [];
    for (final entry in entries) {
      final int sep = entry.contains(':')
          ? entry.lastIndexOf(':')
          : entry.lastIndexOf('=');
      if (sep <= 0 || sep >= entry.length - 1) {
        throw FormatException(
          'Invalid class entry "$entry". Use "Lower-Upper:Freq", e.g. "45-49:1".',
        );
      }
      final String rangeStr = entry.substring(0, sep).trim();
      final String fStr = entry.substring(sep + 1).trim();
      final double? f = double.tryParse(fStr);
      if (f == null || !f.isFinite || f < 0) {
        throw FormatException('Invalid frequency "$fStr" in "$entry".');
      }

      final RegExp rReg = RegExp(r'^([+-]?\d+\.?\d*)\s*-\s*([+-]?\d+\.?\d*)$');
      final RegExpMatch? m = rReg.firstMatch(rangeStr);
      if (m == null) {
        throw FormatException(
          'Invalid class interval "$rangeStr". Use "Lower-Upper", e.g. "10-19".',
        );
      }
      final double lo = double.parse(m.group(1)!);
      final double hi = double.parse(m.group(2)!);
      if (hi <= lo) {
        throw FormatException('Upper limit must exceed lower limit in "$rangeStr".');
      }
      rawBins.add((lo: lo, hi: hi, freq: f));
    }

    if (rawBins.length < 2) {
      throw const FormatException('Please enter at least 2 class intervals to draw a histogram.');
    }

    // Detect gap between adjacent classes (e.g. 49 -> 50 gives gap = 1, halfGap = 0.5;
    // continuous 20 -> 20 gives gap = 0, halfGap = 0.0!)
    double halfGap = 0.0;
    for (int i = 0; i < rawBins.length - 1; i++) {
      final double gap = rawBins[i + 1].lo - rawBins[i].hi;
      if (gap < -1e-6) {
        throw FormatException(
          'Class intervals overlap between ${fmt(rawBins[i].lo)}–${fmt(rawBins[i].hi)} and ${fmt(rawBins[i + 1].lo)}–${fmt(rawBins[i + 1].hi)}.',
        );
      }
      if (gap > 1e-6) {
        halfGap = gap / 2.0;
        break;
      }
    }

    final List<HistogramBinData> out = [];
    double maxF = 0.0;
    for (final b in rawBins) {
      if (b.freq > maxF) maxF = b.freq;
    }

    for (final b in rawBins) {
      final double bLo = b.lo - halfGap;
      final double bHi = b.hi + halfGap;
      final double width = bHi - bLo;
      final double mid = 0.5 * (bLo + bHi);
      final double fd = b.freq / width;

      out.add(HistogramBinData(
        classLabel: '${fmt(b.lo)}–${fmt(b.hi)}',
        boundaryLabel: '${fmt(bLo, maxDec: 1)}–${fmt(bHi, maxDec: 1)}',
        lowerBound: bLo,
        upperBound: bHi,
        width: width,
        midpoint: mid,
        frequency: b.freq,
        frequencyDensity: fd,
        isModal: maxF > 0 && (b.freq - maxF).abs() < 1e-9,
      ));
    }
    return out;
  }

  /// Builds equal-width HistogramBinData directly from raw observations + first interval.
  static List<HistogramBinData> _buildBinsFromRawData(
      String rawData,
      String firstLoRaw,
      String firstHiRaw,
      ) {
    final String cleaned = MathInputSanitizer.sanitize(rawData)
        .replaceAll('−', '-')
        .trim();
    if (cleaned.isEmpty) {
      throw const FormatException('Please enter raw observations separated by commas or spaces.');
    }
    final List<double> vals = cleaned
        .split(RegExp(r'[,;\s\n]+'))
        .where((t) => t.isNotEmpty)
        .map((t) {
      final v = double.tryParse(t);
      if (v == null || !v.isFinite) {
        throw FormatException('"$t" is not a valid number.');
      }
      return v;
    }).toList();
    if (vals.length < 2) {
      throw const FormatException('Please enter at least 2 observations.');
    }
    vals.sort();
    final double minV = vals.first;
    final double maxV = vals.last;

    double lo1;
    double hi1;
    if (firstLoRaw.trim().isEmpty || firstHiRaw.trim().isEmpty) {
      final double spread = maxV - minV;
      final double w = spread <= 25 ? 5.0 : (spread <= 60 ? 10.0 : 20.0);
      lo1 = (minV / w).floor() * w;
      hi1 = lo1 + w - 1.0;
    } else {
      lo1 = double.parse(MathInputSanitizer.sanitize(firstLoRaw).trim());
      hi1 = double.parse(MathInputSanitizer.sanitize(firstHiRaw).trim());
    }
    if (hi1 <= lo1) {
      throw const FormatException('First upper limit must exceed first lower limit.');
    }
    final double step = (hi1 - lo1) + 1.0;
    final List<({double lo, double hi, int freq})> rawBins = [];
    double cur = lo1;
    int guard = 0;
    while (cur <= maxV + 1e-6 && guard < 25) {
      final double curHi = cur + (hi1 - lo1);
      final double bLo = cur - 0.5;
      final double bHi = curHi + 0.5;
      int f = 0;
      for (final v in vals) {
        if (v >= bLo && v < bHi) {
          f++;
        } else if ((v - bHi).abs() < 1e-9 && curHi >= maxV) {
          f++;
        }
      }
      rawBins.add((lo: cur, hi: curHi, freq: f));
      cur += step;
      guard++;
    }

    int maxF = 0;
    for (final b in rawBins) {
      if (b.freq > maxF) maxF = b.freq;
    }

    return rawBins.map((b) {
      final double bLo = b.lo - 0.5;
      final double bHi = b.hi + 0.5;
      final double w = bHi - bLo;
      return HistogramBinData(
        classLabel: '${fmt(b.lo)}–${fmt(b.hi)}',
        boundaryLabel: '${fmt(bLo, maxDec: 1)}–${fmt(bHi, maxDec: 1)}',
        lowerBound: bLo,
        upperBound: bHi,
        width: w,
        midpoint: 0.5 * (bLo + bHi),
        frequency: b.freq.toDouble(),
        frequencyDensity: b.freq / w,
        isModal: maxF > 0 && b.freq == maxF,
      );
    }).toList();
  }

  /// Parses an optional query: `>= 50`, `> 40`, `<= 30`, `< 50`, or range `35-50`.
  static ({String kind, double a, double b, String tex})? _parseFilter(
      String raw) {
    final String s = raw
        .replaceAll('≥', '>=')
        .replaceAll('≤', '<=')
        .replaceAll('–', '-')
        .replaceAll('−', '-')
        .replaceAll('%', '')
        .trim();
    if (s.isEmpty) return null;

    final RegExp rangeReg = RegExp(r'^(\d+\.?\d*)\s*-\s*(\d+\.?\d*)$');
    final RegExpMatch? rm = rangeReg.firstMatch(s);
    if (rm != null) {
      final double a = double.parse(rm.group(1)!);
      final double b = double.parse(rm.group(2)!);
      return (kind: 'range', a: a, b: b, tex: '${fmt(a)} \\le x \\le ${fmt(b)}');
    }

    final RegExp cmpReg = RegExp(r'^(>=|<=|>|<|=)?\s*(\d+\.?\d*)$');
    final RegExpMatch? cm = cmpReg.firstMatch(s);
    if (cm != null) {
      final String op = cm.group(1) ?? '>=';
      final double a = double.parse(cm.group(2)!);
      final String opTex =
      op == '>=' ? '\\ge' : (op == '<=' ? '\\le' : op);
      return (kind: op, a: a, b: a, tex: 'x $opTex ${fmt(a)}');
    }
    return null;
  }

  static bool _matchesDiscrete(double val, String kind, double a, double b) {
    switch (kind) {
      case 'range':
        return val >= a - 1e-9 && val <= b + 1e-9;
      case '>=':
        return val >= a - 1e-9;
      case '>':
        return val > a + 1e-9;
      case '<=':
        return val <= a + 1e-9;
      case '<':
        return val < a - 1e-9;
      default:
        return (val - a).abs() < 1e-9;
    }
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static GraphRepResult solve({
    required int chartMode,
    int variant = 0,
    bool connectTrendLine = false,
    String xLabel = 'Category',
    String yLabel = 'Frequency',
    String dataRaw = '',
    String p1Raw = '',
    String p2Raw = '',
    String typoNote = '',
  }) {
    try {
      final String cleanX = xLabel.trim().isEmpty ? 'Category' : xLabel.trim();
      final String cleanY = yLabel.trim().isEmpty ? 'Frequency' : yLabel.trim();

      switch (chartMode) {
        case 0:
          return _solveLineGraph(
            isHorizontal: variant == 1,
            connectTrendLine: connectTrendLine,
            xLabel: cleanX,
            yLabel: cleanY,
            dataRaw: dataRaw,
          );
        case 1:
          return _solveBarChart(
            isHorizontal: variant == 1,
            xLabel: cleanX,
            yLabel: cleanY,
            dataRaw: dataRaw,
            query1Raw: p1Raw,
            query2Raw: p2Raw,
          );
        case 2:
          return _solveEqualWidthHistogram(
            fromRawData: variant == 1,
            xLabel: cleanX,
            yLabel: cleanY,
            dataRaw: dataRaw,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            typoNote: typoNote,
          );
        case 3:
          return _solveUnequalWidthHistogram(
            xLabel: cleanX,
            yLabel: cleanY,
            dataRaw: dataRaw,
          );
        case 4:
          return _solveBarVsHistogramComparator();
        default:
          return GraphRepResult.error(
            chartMode: chartMode,
            message: 'Unknown Graphical Representation mode.',
          );
      }
    } catch (e) {
      return GraphRepResult.error(
        chartMode: chartMode,
        message: e is FormatException
            ? e.message
            : 'Please check your chart data and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: VERTICAL & HORIZONTAL LINE GRAPH PLOTTER (Examples 5–6)
  // ===========================================================================
  static GraphRepResult _solveLineGraph({
    required bool isHorizontal,
    required bool connectTrendLine,
    required String xLabel,
    required String yLabel,
    required String dataRaw,
  }) {
    final List<DiscreteChartItem> items = _parseDiscretePairs(dataRaw);
    final double total = items.fold(0.0, (s, i) => s + i.frequency);
    final List<DiscreteChartItem> modalItems =
    items.where((i) => i.isModal).toList();
    final String modalStr = modalItems.map((i) => i.label).join(', ');
    final double maxF = modalItems.isEmpty ? 0.0 : modalItems.first.frequency;

    final String orient = isHorizontal ? 'Horizontal' : 'Vertical';
    final List<GraphRepStep> steps = [
      GraphRepStep(
        stepNumber: 1,
        ruleUsed: 'Choose Uniform Scale Starting Strictly From Zero Origin (0)',
        title: 'Step 1: Verify Total Frequency \$\\sum f = ${fmt(total)}\$ & Highest Frequency \$f_{\\max} = ${fmt(maxF)}\$ to Pick a Clean Graph-Paper Scale!',
        description:
        '• Sum all ${items.length} category frequencies: **\$${items.map((i) => fmt(i.frequency)).join(" + ")} = \\mathbf{${fmt(total)}}\$**.\n'
            '• Place **$xLabel** along the ${isHorizontal ? "vertical" : "horizontal"} axis at equal intervals, and **$yLabel** along the ${isHorizontal ? "horizontal" : "vertical"} axis starting from **0** up past **\$${fmt(maxF)}\$**!',
        mathLinesLaTeX: [
          '\\sum f = ${items.map((i) => fmt(i.frequency)).join(" + ")} = \\mathbf{${fmt(total)}}',
        ],
        isRuleRecall: true,
      ),
      GraphRepStep(
        stepNumber: 2,
        ruleUsed: 'Draw Crisp $orient Lines Strictly Proportional to Frequency',
        title: 'Step 2: Draw Each $orient Line Stem From 0 to Its Exact Value → Modal Category Is **$modalStr** (**\$${fmt(maxF)}\$**)!',
        description:
        '• Every line has length directly proportional to its frequency (marked with a glowing endpoint dot on the graph paper).\n'
            '• **Longest Line (Mode):** **$modalStr** at **\$${fmt(maxF)}\$**${connectTrendLine ? ' (with trend line connecting consecutive tips!)' : ''} ✓!',
        mathLinesLaTeX: [
          '\\text{Mode} = \\mathbf{\\text{${_escTexText(modalStr)}}} \\; (f = ${fmt(maxF)})',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{$orient Line Graph: } \\text{${_escTexText(xLabel)}} \\; (\\sum f = ${fmt(total)})';
    return GraphRepResult(
      chartMode: 0,
      ruleRecallTitle: 'Line Graph Construction Rule (Vertical vs. Horizontal)',
      ruleRecallBody:
      'A line graph uses **thin straight line segments** (zero width) spaced equally apart, with every line starting from **0** and extending to its exact frequency!',
      discreteTable: items,
      totalFrequency: total,
      finalAnswersLaTeX: {
        'Total Frequency (Σf)': '\\mathbf{${fmt(total)}}',
        'Categories Plotted': '\\mathbf{${items.length}}',
        'Highest (Mode)': '\\mathbf{\\text{${_escTexText(modalStr)}}} \\; (${fmt(maxF)})',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\sum f = ${fmt(total)}, \\qquad \\text{Mode} = \\text{${_escTexText(modalStr)}} \\; (${fmt(maxF)})',
      ]),
      steps: steps,
      canvasData: GraphRepCanvasData(
        totalSteps: steps.length,
        visualKind: isHorizontal
            ? GraphRepVisualKind.horizontalLineGraph
            : GraphRepVisualKind.verticalLineGraph,
        xAxisTitle: xLabel,
        yAxisTitle: yLabel,
        connectTrendLine: connectTrendLine,
        discreteItems: items,
        totalFrequency: total,
        modalHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\sum f = ${fmt(total)} \\; | \\; \\text{Mode: } \\text{${_escTexText(modalStr)}} \\; (${fmt(maxF)})',
        card1Title: 'Total Σf',
        card1LaTeX: '\\mathbf{${fmt(total)}}',
        card2Title: 'Mode',
        card2LaTeX: '\\mathbf{\\text{${_escTexText(modalStr)}}}',
        card3Title: 'Peak Value',
        card3LaTeX: '\\mathbf{${fmt(maxF)}}',
        bottomSummaryLaTeX:
        '$orient\\text{ Line Graph Verified: } \\sum f = ${fmt(total)}, \\quad \\text{Peak} = \\text{${_escTexText(modalStr)}} \\; (${fmt(maxF)})',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: VERTICAL & HORIZONTAL BAR CHART + WAEC ANALYTICS (Examples 7–8)
  // ===========================================================================
  static GraphRepResult _solveBarChart({
    required bool isHorizontal,
    required String xLabel,
    required String yLabel,
    required String dataRaw,
    required String query1Raw,
    required String query2Raw,
  }) {
    final List<DiscreteChartItem> baseItems = _parseDiscretePairs(dataRaw);
    final double total = baseItems.fold(0.0, (s, i) => s + i.frequency);

    final q1 = _parseFilter(query1Raw);
    final q2 = _parseFilter(query2Raw);

    double q1Sum = 0.0;
    final List<String> q1Parts = [];
    double q2Sum = 0.0;
    final List<String> q2Parts = [];

    final List<DiscreteChartItem> items = baseItems.map((it) {
      bool m1 = false;
      bool m2 = false;
      if (it.numericValue != null) {
        if (q1 != null && _matchesDiscrete(it.numericValue!, q1.kind, q1.a, q1.b)) {
          m1 = true;
          q1Sum += it.frequency;
          q1Parts.add(fmt(it.frequency));
        }
        if (q2 != null && _matchesDiscrete(it.numericValue!, q2.kind, q2.a, q2.b)) {
          m2 = true;
          q2Sum += it.frequency;
          q2Parts.add(fmt(it.frequency));
        }
      }
      return DiscreteChartItem(
        label: it.label,
        numericValue: it.numericValue,
        frequency: it.frequency,
        isModal: it.isModal,
        isQueryMatch: m1,
      );
    }).toList();

    final List<DiscreteChartItem> modalItems =
    items.where((i) => i.isModal).toList();
    final String modalStr = modalItems.map((i) => i.label).join(', ');
    final double maxF = modalItems.isEmpty ? 0.0 : modalItems.first.frequency;

    final double q1Pct = total > 0 ? (q1Sum * 100.0) / total : 0.0;
    final double q2Pct = total > 0 ? (q2Sum * 100.0) / total : 0.0;

    final String orient = isHorizontal ? 'Horizontal' : 'Vertical';
    final List<GraphRepStep> steps = [
      GraphRepStep(
        stepNumber: 1,
        ruleUsed: 'Bar Chart Rules: Equal Bar Widths + Equal Gaps Between Bars!',
        title: 'Step 1: Sum All Bar Heights (\$\\sum f = ${fmt(total)}\$) & Draw ${items.length} Equal-Width Bars With Equal Gaps!',
        description:
        '• Every rectangular bar has **equal width**, separated by **equal blank gaps** (because categories are discrete), and starts strictly from **0** on the frequency axis.\n'
            '• **Total Frequency:** **\$\\sum f = ${items.map((i) => fmt(i.frequency)).join(" + ")} = \\mathbf{${fmt(total)}}\$**.\n'
            '• **Tallest Bar (Mode):** **$modalStr** (**\$f = ${fmt(maxF)}\$**).',
        mathLinesLaTeX: [
          '\\sum f = ${items.map((i) => fmt(i.frequency)).join(" + ")} = \\mathbf{${fmt(total)}}',
        ],
        isRuleRecall: true,
      ),
      if (q1 != null)
        GraphRepStep(
          stepNumber: 2,
          ruleUsed: 'WAEC Bar-Chart Read-Off Query 1 (${q1.tex})',
          title: 'Step 2: Sum All Green Qualifying Bars for \$${q1.tex}\$ → **\$${fmt(q1Sum)}\$** (${fmt(q1Pct)}%)!',
          description:
          '• Read the height of each green bar matching **\$${q1.tex}\$** from the vertical axis and add:\n'
              '  – **Count:** **\$${q1Parts.isEmpty ? "0" : q1Parts.join(" + ")} = \\mathbf{${fmt(q1Sum)}}\$**.\n'
              '  – **Percentage:** **\$\\frac{${fmt(q1Sum)}}{${fmt(total)}} \\times 100\\% = \\mathbf{${fmt(q1Pct)}\\%}\$** ✓!',
          mathLinesLaTeX: [
            '\\text{Count}(${q1.tex}) = ${q1Parts.isEmpty ? "0" : q1Parts.join(" + ")} = \\mathbf{${fmt(q1Sum)}} \\quad (${fmt(q1Pct)}\\%)',
          ],
        ),
      if (q2 != null)
        GraphRepStep(
          stepNumber: q1 != null ? 3 : 2,
          ruleUsed: 'WAEC Bar-Chart Range Read-Off Query 2 (${q2.tex})',
          title: 'Step ${q1 != null ? 3 : 2}: Sum Bars in Range \$${q2.tex}\$ → **\$${fmt(q2Sum)}\$** out of **\$${fmt(total)}\$** = **\$${fmt(q2Pct)}\\%\$**!',
          description:
          '• **Sum of Frequencies in \$${q2.tex}\$:** **\$${q2Parts.isEmpty ? "0" : q2Parts.join(" + ")} = \\mathbf{${fmt(q2Sum)}}\$**.\n'
              '• **Exact Percentage:** **\$\\frac{${fmt(q2Sum)}}{${fmt(total)}} \\times 100\\% = \\mathbf{${fmt(q2Pct)}\\%}\$** ✓!',
          mathLinesLaTeX: [
            '\\frac{${q2Parts.isEmpty ? "0" : q2Parts.join(" + ")}}{${fmt(total)}} \\times 100\\% = \\frac{${fmt(q2Sum)}}{${fmt(total)}} \\times 100\\% = \\mathbf{${fmt(q2Pct)}\\%}',
          ],
        ),
    ];

    final String hTex =
        '\\textbf{$orient Bar Chart: } \\text{${_escTexText(xLabel)}} \\; (\\sum f = ${fmt(total)})';
    return GraphRepResult(
      chartMode: 1,
      ruleRecallTitle: 'Bar Chart Essentials: Equal Widths, Equal Gaps & Zero Frequency Origin',
      ruleRecallBody:
      'Unlike a histogram, a bar chart represents **ungrouped / discrete data** and MUST have **equal gaps** between equal-width rectangular bars!',
      discreteTable: items,
      totalFrequency: total,
      finalAnswersLaTeX: {
        'Total Frequency (Σf)': '\\mathbf{${fmt(total)}}',
        'Mode (Tallest Bar)': '\\mathbf{\\text{${_escTexText(modalStr)}}} \\; (${fmt(maxF)})',
        if (q1 != null)
          'Query 1 (${q1.tex})': '\\mathbf{${fmt(q1Sum)}} \\; (${fmt(q1Pct)}\\%)',
        if (q2 != null)
          'Query 2 (${q2.tex})': '\\mathbf{${fmt(q2Sum)}} \\; (${fmt(q2Pct)}\\%)',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\sum f = ${fmt(total)}${q1 != null ? ", \\quad \\text{Query 1} = \\mathbf{${fmt(q1Sum)}}" : ""}${q2 != null ? ", \\quad \\text{Query 2} = \\mathbf{${fmt(q2Pct)}\\%}" : ""}',
      ]),
      steps: steps,
      canvasData: GraphRepCanvasData(
        totalSteps: steps.length,
        visualKind: isHorizontal
            ? GraphRepVisualKind.horizontalBarChart
            : GraphRepVisualKind.verticalBarChart,
        xAxisTitle: xLabel,
        yAxisTitle: yLabel,
        discreteItems: items,
        totalFrequency: total,
        queryLegendText: q1 != null
            ? 'Green Bars = ${q1.tex} (${fmt(q1Sum)} of ${fmt(total)})'
            : '',
        modalHighlightSteps: const [1],
        queryHighlightSteps: const [2, 3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\sum f = ${fmt(total)} \\; | \\; \\text{Mode: } \\text{${_escTexText(modalStr)}}'
            '${q1 != null ? " \\; | \\; \\text{Query 1: } \\mathbf{${fmt(q1Sum)}}" : ""}',
        card1Title: 'Total Σf',
        card1LaTeX: '\\mathbf{${fmt(total)}}',
        card2Title: q1 != null ? 'Query 1 Count' : 'Mode',
        card2LaTeX: q1 != null
            ? '\\mathbf{${fmt(q1Sum)}}'
            : '\\mathbf{\\text{${_escTexText(modalStr)}}}',
        card3Title: q2 != null ? 'Query 2 %' : 'Peak Height',
        card3LaTeX: q2 != null ? '\\mathbf{${fmt(q2Pct)}\\%}' : '\\mathbf{${fmt(maxF)}}',
        bottomSummaryLaTeX:
        '\\sum f = ${fmt(total)}, \\quad \\text{Mode} = \\text{${_escTexText(modalStr)}}'
            '${q1 != null ? ", \\quad \\text{Matched} = \\mathbf{${fmt(q1Sum)}}" : ""}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: EQUAL-WIDTH HISTOGRAM PLOTTER — TRUE CLASS BOUNDARIES (Ex. 9 & 10)
  // ===========================================================================
  static GraphRepResult _solveEqualWidthHistogram({
    required bool fromRawData,
    required String xLabel,
    required String yLabel,
    required String dataRaw,
    required String p1Raw,
    required String p2Raw,
    String typoNote = '',
  }) {
    final List<HistogramBinData> rawBins = fromRawData
        ? _buildBinsFromRawData(dataRaw, p1Raw, p2Raw)
        : _parseGroupedBins(dataRaw);

    final double total = rawBins.fold(0.0, (s, b) => s + b.frequency);
    final double firstWidth = rawBins.first.width;

    // Optional threshold query (only when pre-grouped mode uses p1Raw e.g. "> 40")
    final query = fromRawData ? null : _parseFilter(p1Raw);
    double querySum = 0.0;
    final List<String> queryParts = [];

    final List<HistogramBinData> bins = rawBins.map((b) {
      bool matched = false;
      if (query != null) {
        if (query.kind == '>' || query.kind == '>=') {
          matched = b.lowerBound >= query.a - 1e-6;
        } else if (query.kind == '<' || query.kind == '<=') {
          matched = b.upperBound <= query.a + 1e-6;
        } else if (query.kind == 'range') {
          matched =
              b.lowerBound >= query.a - 1e-6 && b.upperBound <= query.b + 1e-6;
        }
        if (matched) {
          querySum += b.frequency;
          queryParts.add(fmt(b.frequency));
        }
      }
      return HistogramBinData(
        classLabel: b.classLabel,
        boundaryLabel: b.boundaryLabel,
        lowerBound: b.lowerBound,
        upperBound: b.upperBound,
        width: b.width,
        midpoint: b.midpoint,
        frequency: b.frequency,
        frequencyDensity: b.frequencyDensity,
        isModal: b.isModal,
        isQueryMatch: matched,
      );
    }).toList();

    final List<HistogramBinData> modals = bins.where((b) => b.isModal).toList();
    final String modalStr = modals.map((b) => b.classLabel).join(', ');
    final double maxF = modals.isEmpty ? 0.0 : modals.first.frequency;
    final double queryPct = total > 0 ? (querySum * 100.0) / total : 0.0;

    final bool hasZigzag = bins.first.lowerBound > 0.5;
    final List<GraphRepStep> steps = [
      GraphRepStep(
        stepNumber: 1,
        ruleUsed: 'Compute Exact True Class Boundaries (Zero Gaps Between Blocks!)',
        title: 'Step 1: Verify Uniform Class Width \$w = ${fmt(firstWidth)}\$ & Boundary Ticks From \$${fmt(bins.first.lowerBound, maxDec: 1)}\$ to \$${fmt(bins.last.upperBound, maxDec: 1)}\$!',
        description:
        '• A histogram plots **continuous grouped data**, so adjacent rectangular blocks MUST touch along their **True Class Boundaries** (**${bins.first.boundaryLabel}**, ..., **${bins.last.boundaryLabel}**).\n'
            '• ${hasZigzag ? 'Because the first boundary (**\$${fmt(bins.first.lowerBound, maxDec: 1)}\$**) is greater than 0, draw a crisp **zigzag scale break** on the horizontal axis while keeping the **vertical frequency axis strictly starting at 0**!' : 'Both axes start cleanly at **0**!'}',
        mathLinesLaTeX: [
          '\\text{Class Width } w = \\mathbf{${fmt(firstWidth)}}, \\qquad \\sum f = \\mathbf{${fmt(total)}}',
        ],
        isRuleRecall: true,
      ),
      GraphRepStep(
        stepNumber: 2,
        ruleUsed: 'Plot Touching Rectangular Blocks & Identify Modal Class',
        title: 'Step 2: Draw All ${bins.length} Touching Blocks Directly on Boundaries → Modal Class Is **$modalStr** (**\$f = ${fmt(maxF)}\$**)!',
        description:
        '• Because all class widths are equal (**\$w = ${fmt(firstWidth)}\$**), each bar\'s **height equals its frequency \$f\$**.\n'
            '• **Modal Class (Tallest Block — Orange):** **$modalStr** (True boundaries **${modals.first.boundaryLabel}**, frequency **\$${fmt(maxF)}\$**).',
        mathLinesLaTeX: [
          '\\text{Modal Class} = \\mathbf{\\text{$modalStr}} \\; (f = ${fmt(maxF)})',
        ],
      ),
      if (query != null)
        GraphRepStep(
          stepNumber: 3,
          ruleUsed: 'JAMB/WAEC Histogram Percentage Read-Off (${query.tex})',
          title: 'Step 3: Sum Qualifying Green Blocks for \$${query.tex}\$ → **\$${fmt(querySum)}\$** of **\$${fmt(total)}\$** = **\$${fmt(queryPct)}\\%\$**!',
          description:
          '• Add frequencies of all glowing green histogram blocks satisfying **\$${query.tex}\$**:\n'
              '  – **Count:** **\$${queryParts.isEmpty ? "0" : queryParts.join(" + ")} = \\mathbf{${fmt(querySum)}}\$**.\n'
              '  – **Percentage:** **\$\\frac{${fmt(querySum)}}{${fmt(total)}} \\times 100\\% = \\mathbf{${fmt(queryPct)}\\%}\$** ✓!',
          mathLinesLaTeX: [
            '\\frac{${fmt(querySum)}}{${fmt(total)}} \\times 100\\% = \\mathbf{${fmt(queryPct)}\\%}',
          ],
        ),
    ];

    final String hTex =
        '\\textbf{Equal-Width Histogram: } \\text{${_escTexText(xLabel)}} \\; (w = ${fmt(firstWidth)}, \\; \\sum f = ${fmt(total)})';
    return GraphRepResult(
      chartMode: 2,
      ruleRecallTitle: 'Histogram Rules: ZERO Gaps, True Class Boundaries & Mandatory Zero Y-Origin!',
      ruleRecallBody:
      'Plot bar edges strictly at **true class boundaries** (e.g. **44.5, 49.5, 54.5...**). The **vertical frequency axis MUST start at 0**, while the horizontal axis may use a **zigzag scale break**!',
      typoNotice: typoNote,
      histogramTable: bins,
      showFrequencyDensityCol: false,
      totalFrequency: total,
      finalAnswersLaTeX: {
        'Total Frequency (Σf)': '\\mathbf{${fmt(total)}}',
        'Uniform Class Width (w)': '\\mathbf{${fmt(firstWidth)}}',
        'Modal Class': '\\mathbf{\\text{$modalStr}} \\; (f = ${fmt(maxF)})',
        if (query != null)
          'Query (${query.tex})': '\\mathbf{${fmt(querySum)}} \\; (${fmt(queryPct)}\\%)',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'w = ${fmt(firstWidth)}, \\quad \\sum f = ${fmt(total)}, \\quad \\text{Modal Class: } \\text{$modalStr}${query != null ? ", \\quad \\text{Query: } \\mathbf{${fmt(queryPct)}\\%}" : ""}',
      ]),
      steps: steps,
      canvasData: GraphRepCanvasData(
        totalSteps: steps.length,
        visualKind: GraphRepVisualKind.equalHistogram,
        xAxisTitle: '$xLabel (True Boundaries)',
        yAxisTitle: yLabel,
        histogramBins: bins,
        totalFrequency: total,
        queryLegendText: query != null
            ? 'Green Blocks = ${query.tex} (${fmt(querySum)}/${fmt(total)} = ${fmt(queryPct)}%)'
            : '',
        boundaryHighlightSteps: const [1],
        modalHighlightSteps: const [2],
        queryHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Modal Class: } \\text{$modalStr} \\; | \\; \\sum f = ${fmt(total)}'
            '${query != null ? " \\; | \\; \\mathbf{${fmt(queryPct)}\\%}" : ""}',
        card1Title: 'Class Width w',
        card1LaTeX: '\\mathbf{${fmt(firstWidth)}}',
        card2Title: 'Modal Class',
        card2LaTeX: '\\mathbf{\\text{$modalStr}}',
        card3Title: query != null ? 'Query %' : 'Total Σf',
        card3LaTeX: query != null ? '\\mathbf{${fmt(queryPct)}\\%}' : '\\mathbf{${fmt(total)}}',
        bottomSummaryLaTeX:
        '\\text{Touching True Boundaries} \\; | \\; \\text{Modal Class: } \\text{$modalStr} \\; (f = ${fmt(maxF)})',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: UNEQUAL-WIDTH FREQUENCY-DENSITY HISTOGRAM STUDIO (OBJECTIVE 4!)
  // ===========================================================================
  static GraphRepResult _solveUnequalWidthHistogram({
    required String xLabel,
    required String yLabel,
    required String dataRaw,
  }) {
    final List<HistogramBinData> rawBins = _parseGroupedBins(dataRaw);
    final double total = rawBins.fold(0.0, (s, b) => s + b.frequency);

    // For unequal-width histograms, the Modal Class is the bar with the HIGHEST Frequency Density!
    double maxFD = 0.0;
    for (final b in rawBins) {
      if (b.frequencyDensity > maxFD) maxFD = b.frequencyDensity;
    }

    final List<HistogramBinData> bins = rawBins
        .map((b) => HistogramBinData(
      classLabel: b.classLabel,
      boundaryLabel: b.boundaryLabel,
      lowerBound: b.lowerBound,
      upperBound: b.upperBound,
      width: b.width,
      midpoint: b.midpoint,
      frequency: b.frequency,
      frequencyDensity: b.frequencyDensity,
      isModal: maxFD > 0 && (b.frequencyDensity - maxFD).abs() < 1e-9,
    ))
        .toList();

    final List<HistogramBinData> modals = bins.where((b) => b.isModal).toList();
    final String modalStr = modals.map((b) => b.classLabel).join(', ');

    final List<GraphRepStep> steps = [
      GraphRepStep(
        stepNumber: 1,
        ruleUsed: 'Compute Exact Class Width w = U_b − L_b for Every Interval',
        title: 'Step 1: Find Each Class Width → \$w = [${bins.map((b) => fmt(b.width)).join(", \\; ")}]\$ (Widths Are Unequal!)',
        description:
        '• **Exam Guardrail (Objective 4):** When class widths are **UNEQUAL**, plotting raw frequency on the y-axis would make wider bars look falsely huge!\n'
            '• In EVERY histogram, **Area of Bar = Frequency** (**\$w \\times h = f\$**), so we MUST calculate **Frequency Density**!',
        mathLinesLaTeX: [
          '\\text{Class Widths } w_i = U_{b,i} - L_{b,i} = ${bins.map((b) => fmt(b.width)).join(", \\; ")}',
        ],
        isRuleRecall: true,
      ),
      GraphRepStep(
        stepNumber: 2,
        ruleUsed: 'Frequency Density Formula: FD = Frequency ÷ Class Width',
        title: 'Step 2: Divide Every Frequency by Its Own Width → \$\\text{FD}_i = \\frac{f_i}{w_i}\$!',
        description:
        '• Compute bar height (**Frequency Density**) for each class:\n'
            '${bins.map((b) => '  – **${b.classLabel}** (width **\$${fmt(b.width)}\$**): **\$\\text{FD} = \\frac{${fmt(b.frequency)}}{${fmt(b.width)}} = \\mathbf{${fmt(b.frequencyDensity, maxDec: 3)}}\$**').join('\n')}',
        mathLinesLaTeX: [
          for (final b in bins)
            '\\text{FD}_{\\text{${b.classLabel}}} = \\frac{${fmt(b.frequency)}}{${fmt(b.width)}} = \\mathbf{${fmt(b.frequencyDensity, maxDec: 3)}}',
        ],
      ),
      GraphRepStep(
        stepNumber: 3,
        ruleUsed: 'Plot Proportional Bar Widths & Verify Area = Width × FD = Frequency',
        title: 'Step 3: Plot Frequency Density on Y-Axis → Highest Density Bar (Modal Class) Is **$modalStr** (**\$\\text{FD} = ${fmt(maxFD, maxDec: 3)}\$**)!',
        description:
        '• Notice inside each bar on the graph paper: **\$\\text{Area} = w \\times \\text{FD} = f\$** matches the exact class frequency!\n'
            '• **Total Area of All Bars:** **\$\\sum (w_i \\times \\text{FD}_i) = \\sum f_i = \\mathbf{${fmt(total)}}\$** ✓!',
        mathLinesLaTeX: [
          '\\text{Area of Each Bar} = w_i \\times \\text{FD}_i = f_i, \\qquad \\sum f = \\mathbf{${fmt(total)}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Unequal-Width Histogram: } \\text{FD} = \\frac{f}{w} \\; (\\sum f = ${fmt(total)})';
    return GraphRepResult(
      chartMode: 3,
      ruleRecallTitle: 'Unequal-Width Histograms (Objective 4): Height = Frequency Density = f ÷ w!',
      ruleRecallBody:
      'When class intervals have **unequal widths**, bar **AREA** represents frequency (**\$\\text{Area} = \\text{Width} \\times \\text{Height} = f\$**), so you MUST plot **\$\\text{Frequency Density} = \\frac{f}{w}\$** on the vertical axis!',
      histogramTable: bins,
      showFrequencyDensityCol: true,
      totalFrequency: total,
      finalAnswersLaTeX: {
        'Total Frequency (Σf)': '\\mathbf{${fmt(total)}}',
        'Max Frequency Density': '\\mathbf{${fmt(maxFD, maxDec: 3)}}',
        'Modal Class (Peak FD)': '\\mathbf{\\text{$modalStr}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{FD}_i = \\frac{f_i}{w_i}, \\qquad \\text{Modal Class (Highest FD): } \\text{$modalStr}',
      ]),
      steps: steps,
      canvasData: GraphRepCanvasData(
        totalSteps: steps.length,
        visualKind: GraphRepVisualKind.unequalHistogram,
        xAxisTitle: '$xLabel (True Boundaries)',
        yAxisTitle: 'Frequency Density (f ÷ w)',
        histogramBins: bins,
        totalFrequency: total,
        boundaryHighlightSteps: const [1],
        modalHighlightSteps: const [2, 3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Height} = \\text{FD} = f / w \\; | \\; \\text{Area} = f \\; | \\; \\text{Peak FD: } \\text{$modalStr}',
        card1Title: 'Total Area (Σf)',
        card1LaTeX: '\\mathbf{${fmt(total)}}',
        card2Title: 'Peak Density',
        card2LaTeX: '\\mathbf{${fmt(maxFD, maxDec: 3)}}',
        card3Title: 'Modal Class',
        card3LaTeX: '\\mathbf{\\text{$modalStr}}',
        bottomSummaryLaTeX:
        '\\text{Unequal Widths: } \\; \\text{Height} = \\frac{f}{w}, \\quad \\text{Bar Area} = f',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: BAR CHART VS. HISTOGRAM VISUAL COMPARATOR (OBJECTIVE 5!)
  // ===========================================================================
  static GraphRepResult _solveBarVsHistogramComparator() {
    const List<ChartComparisonRow> rows = [
      ChartComparisonRow(
        feature: '1. Gaps Between Bars',
        barChartRule: 'Equal blank gaps MUST separate every bar.',
        histogramRule: 'ZERO gaps — adjacent bars touch strictly along class boundaries.',
      ),
      ChartComparisonRow(
        feature: '2. Type of Data',
        barChartRule: 'Ungrouped discrete / categorical data (e.g. colours, shoe sizes).',
        histogramRule: 'Continuous grouped data arranged in class intervals (e.g. lengths, marks).',
      ),
      ChartComparisonRow(
        feature: '3. Horizontal Axis',
        barChartRule: 'Discrete categories or distinct numbers (order can vary for words).',
        histogramRule: 'Continuous true class boundaries (e.g. 44.5, 49.5, 54.5...) in strict order.',
      ),
      ChartComparisonRow(
        feature: '4. What Represents Frequency',
        barChartRule: 'Bar HEIGHT alone is proportional to frequency (widths are arbitrary & equal).',
        histogramRule: 'Bar AREA = Width × Height is proportional to frequency (use FD = f/w if widths differ!).',
      ),
      ChartComparisonRow(
        feature: '5. Zero Origin Rule',
        barChartRule: 'Vertical frequency axis starts at 0; horizontal axis holds discrete labels.',
        histogramRule: 'Vertical frequency/FD axis MUST start at 0; horizontal axis may use a zigzag break.',
      ),
    ];

    final List<GraphRepStep> steps = [
      const GraphRepStep(
        stepNumber: 1,
        ruleUsed: 'Visual Exam Check — Spot the 3 Instant Differences!',
        title: 'Step 1: Compare Discrete Bar Chart (Left — Equal Gaps) vs. Continuous Histogram (Right — Touching Boundaries)!',
        description:
        '• **Bar Chart (Left):** Separate equal-width bars with **equal blank gaps** for ungrouped discrete items.\n'
            '• **Histogram (Right):** **Touching rectangular blocks** sitting directly on **true class boundaries** with **zero gaps** and a mandatory **0** on the frequency axis!',
        mathLinesLaTeX: [
          '\\text{Bar Chart: Height} \\propto f \\; (\\text{Gaps}) \\qquad \\text{vs.} \\qquad \\text{Histogram: Area} \\propto f \\; (\\text{Zero Gaps})',
        ],
        isRuleRecall: true,
      ),
    ];

    const String hTex =
        '\\textbf{Bar Chart vs. Histogram: } \\text{5 Key WAEC / SS1 Differences}';
    return GraphRepResult(
      chartMode: 4,
      ruleRecallTitle: 'Never Confuse a Bar Chart With a Histogram in WAEC Exams!',
      ruleRecallBody:
      'Remember **G-D-A**: **G**aps (Bar Chart = Gaps, Histogram = Touching), **D**ata (Bar Chart = Ungrouped/Discrete, Histogram = Grouped/Continuous), **A**rea (Histogram Area ∝ Frequency)!',
      comparisonRows: rows,
      finalAnswersLaTeX: const {
        'Bar Chart': '\\text{Ungrouped Data • Equal Gaps}',
        'Histogram': '\\text{Grouped Data • Zero Gaps • Area } \\propto f',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, const [
        '\\text{Bar Chart} = \\text{Discrete + Gaps}, \\qquad \\text{Histogram} = \\text{Continuous + Touching Boundaries}',
      ]),
      steps: steps,
      canvasData: const GraphRepCanvasData(
        totalSteps: 1,
        visualKind: GraphRepVisualKind.barVsHistogramComparator,
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Left: Discrete Bar Chart (Equal Gaps)} \\quad | \\quad \\text{Right: Continuous Histogram (Touching Boundaries)}',
        card1Title: 'Bar Chart',
        card1LaTeX: '\\text{Equal Gaps}',
        card2Title: 'Histogram',
        card2LaTeX: '\\text{Zero Gaps}',
        card3Title: 'Area Rule',
        card3LaTeX: '\\text{Area} = w \\times \\text{FD} = f',
        bottomSummaryLaTeX:
        '\\text{Bar Chart (Discrete/Gaps)} \\quad \\neq \\quad \\text{Histogram (Continuous/Touching Boundaries)}',
      ),
    );
  }
}