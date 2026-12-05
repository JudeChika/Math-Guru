import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'frequency_polygons_models.dart';

class FrequencyPolygonsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC FREQUENCY POLYGON PRESETS (Zero textbook page numbers!)
  // ===========================================================================
  static const List<FreqPolygonPreset> examPresets = [
    // Mode 0: Method 1 — Histogram + Frequency Polygon Overlay
    FreqPolygonPreset(
      chipLabel: "Pay-Phone Calls (80 Calls, 0–9 … 50–59) → Hist + Polygon",
      polyMode: 0,
      showHistogramDefault: true,
      xLabel: 'Minutes',
      yLabel: 'Number of Calls',
      dataRaw: '0-9:5, 10-19:18, 20-29:23, 30-39:17, 40-49:14, 50-59:3',
      typoNote:
      'Exact Midpoints & Closure Fix: For integer classes 0–9, 10–19, …, 50–59, the true class midpoints are exactly 4.5, 14.5, 24.5, 34.5, 44.5, 54.5 with zero-frequency closure anchors at −5.5 and 64.5 so that Area(Frequency Polygon) = Area(Histogram) identically!',
    ),
    FreqPolygonPreset(
      chipLabel: "Exam Scores (50 Students, 10–19 … 50–59) → Hist + Polygon",
      polyMode: 0,
      showHistogramDefault: true,
      xLabel: 'Marks',
      yLabel: 'Number of Students',
      dataRaw: '10-19:8, 20-29:8, 30-39:15, 40-49:12, 50-59:7',
    ),
    FreqPolygonPreset(
      chipLabel: "Weekly Pocket Money (60 Pupils, 50–59 … 100–109)",
      polyMode: 0,
      showHistogramDefault: true,
      xLabel: 'Allowance (₦)',
      yLabel: 'Number of Pupils',
      dataRaw: '50-59:4, 60-69:11, 70-79:18, 80-89:13, 90-99:8, 100-109:6',
    ),

    // Mode 1: Method 2 — Direct Midpoint Coordinate Plotter
    FreqPolygonPreset(
      chipLabel: "WAEC Cocoa Bags (Pre-Anchored 0-End, 50–59 … 100–109)",
      polyMode: 1,
      showHistogramDefault: false,
      xLabel: 'Bags of Cocoa',
      yLabel: 'Number of Farmers',
      dataRaw: '50-59:3, 60-69:10, 70-79:16, 80-89:11, 90-99:5, 100-109:0',
    ),
    FreqPolygonPreset(
      chipLabel: "Workers' Weights (60 Staff, 40–49 … 80–89) → Direct Midpoints",
      polyMode: 1,
      showHistogramDefault: false,
      xLabel: 'Weight (kg)',
      yLabel: 'Number of Workers',
      dataRaw: '40-49:6, 50-59:14, 60-69:22, 70-79:12, 80-89:6',
    ),

    // Mode 2: Raw Data → Grouped Table (with 5-Bundle Tallies) → Polygon
    FreqPolygonPreset(
      chipLabel: "Raw → Polygon: 30 Girls' Exam Marks (10–19 Intervals)",
      polyMode: 2,
      showHistogramDefault: true,
      xLabel: 'Exam Marks',
      yLabel: 'Number of Girls',
      dataRaw:
      '24, 38, 42, 15, 31, 47, 52, 36, 29, 44, 18, 33, 39, 55, 62, 27, 41, 35, 49, 22, 37, 45, 58, 32, 26, 40, 51, 34, 46, 64',
      p1: '10',
      p2: '19',
    ),
    FreqPolygonPreset(
      chipLabel: "Raw → Polygon: 30 Students' Masses (kg, 45–49 Intervals)",
      polyMode: 2,
      showHistogramDefault: true,
      xLabel: 'Mass (kg)',
      yLabel: 'Number of Students',
      dataRaw:
      '46, 54, 62, 58, 60, 67, 57, 53, 63, 51, 66, 71, 65, 78, 64, 69, 61, 75, 63, 59, 70, 56, 64, 52, 55, 73, 58, 74, 66, 59',
      p1: '45',
      p2: '49',
    ),
    FreqPolygonPreset(
      chipLabel: "Raw → Polygon: 40 Teachers' Ages (25–29 Intervals)",
      polyMode: 2,
      showHistogramDefault: false,
      xLabel: 'Age (Years)',
      yLabel: 'Number of Teachers',
      dataRaw:
      '26, 32, 38, 41, 29, 35, 44, 48, 31, 37, 42, 51, 34, 39, 45, 28, 36, 40, 46, 53, 33, 38, 43, 49, 56, 30, 35, 41, 47, 52, 27, 34, 39, 44, 50, 36, 42, 48, 54, 38',
      p1: '25',
      p2: '29',
    ),

    // Mode 3: Dual Frequency Polygon Comparator
    FreqPolygonPreset(
      chipLabel: "Compare Two Classes: SS1A vs. SS1B Math Marks",
      polyMode: 3,
      showHistogramDefault: false,
      xLabel: 'Math Marks',
      yLabel: 'Number of Students',
      dataRaw:
      '0-9:2:4, 10-19:5:8, 20-29:12:14, 30-39:15:10, 40-49:10:9, 50-59:6:5',
      p1: 'SS1A',
      p2: 'SS1B',
    ),
    FreqPolygonPreset(
      chipLabel: "Compare Distributions: Boys vs. Girls Physics Scores",
      polyMode: 3,
      showHistogramDefault: false,
      xLabel: 'Physics Marks',
      yLabel: 'Students',
      dataRaw: '10-19:3:2, 20-29:8:6, 30-39:14:11, 40-49:11:15, 50-59:4:6',
      p1: 'Boys',
      p2: 'Girls',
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
      List<FreqPolygonStep> steps,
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

  /// Parses single-series `Lower-Upper:Freq` pairs into uniform [PolygonBinRow]s.
  static List<PolygonBinRow> _parseSingleGroupedTable(String raw) {
    final String cleaned = raw
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll('−', '-')
        .trim();
    if (cleaned.isEmpty) {
      throw const FormatException(
        'Please enter Class:Frequency pairs separated by commas (e.g. 0-9:5, 10-19:18, 20-29:23).',
      );
    }

    final List<String> entries = cleaned
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final List<({double lo, double hi, double freq})> parsed = [];
    for (final entry in entries) {
      final int sep = entry.contains(':')
          ? entry.lastIndexOf(':')
          : entry.lastIndexOf('=');
      if (sep <= 0 || sep >= entry.length - 1) {
        throw FormatException(
          'Invalid entry "$entry". Use "Lower-Upper:Frequency" format, e.g. "0-9:5".',
        );
      }
      final String rangeStr = entry.substring(0, sep).trim();
      final String fStr = entry.substring(sep + 1).trim();
      final double? f = double.tryParse(fStr);
      if (f == null || !f.isFinite || f < 0) {
        throw FormatException('Frequency "$fStr" in "$entry" must be 0 or positive.');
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
      parsed.add((lo: lo, hi: hi, freq: f));
    }

    if (parsed.length < 2) {
      throw const FormatException(
        'Please enter at least 2 class intervals to construct a frequency polygon.',
      );
    }

    // Detect uniform class gap (e.g. 9 -> 10 gives halfGap = 0.5; continuous 10 -> 10 gives 0.0)
    double halfGap = 0.0;
    for (int i = 0; i < parsed.length - 1; i++) {
      final double gap = parsed[i + 1].lo - parsed[i].hi;
      if (gap < -1e-6) {
        throw FormatException(
          'Overlapping classes between ${fmt(parsed[i].lo)}–${fmt(parsed[i].hi)} and ${fmt(parsed[i + 1].lo)}–${fmt(parsed[i + 1].hi)}.',
        );
      }
      if (gap > 1e-6) {
        halfGap = gap / 2.0;
        break;
      }
    }

    double maxF = 0.0;
    for (final p in parsed) {
      if (p.freq > maxF) maxF = p.freq;
    }

    return parsed.map((p) {
      final double bLo = p.lo - halfGap;
      final double bHi = p.hi + halfGap;
      final double width = bHi - bLo;
      final double mid = 0.5 * (bLo + bHi);
      return PolygonBinRow(
        classLabel: '${fmt(p.lo)}–${fmt(p.hi)}',
        boundaryLabel: '${fmt(bLo, maxDec: 1)}–${fmt(bHi, maxDec: 1)}',
        lowerBound: bLo,
        upperBound: bHi,
        width: width,
        midpoint: mid,
        frequency1: p.freq,
        fx1: p.freq * mid,
        isModal1: maxF > 0 && (p.freq - maxF).abs() < 1e-9,
      );
    }).toList();
  }

  /// Parses dual-series `Lower-Upper:f1:f2` (or `Lower-Upper:f1|f2` or `f1/f2`) pairs.
  static List<PolygonBinRow> _parseDualGroupedTable(String raw) {
    final String cleaned = raw
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll('−', '-')
        .trim();
    if (cleaned.isEmpty) {
      throw const FormatException(
        'Please enter dual Class:Freq1:Freq2 entries (e.g. 0-9:2:4, 10-19:5:8, 20-29:12:14).',
      );
    }

    final List<String> entries = cleaned
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final List<({double lo, double hi, double f1, double f2})> parsed = [];
    for (final entry in entries) {
      // Split into interval + two frequencies supporting ":" or "|" or "/"
      final List<String> parts = entry
          .split(RegExp(r'[:|/=]'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (parts.length != 3) {
        throw FormatException(
          'Invalid dual entry "$entry". Use "Lower-Upper:Freq1:Freq2", e.g. "20-29:12:14".',
        );
      }

      final RegExp rReg = RegExp(r'^([+-]?\d+\.?\d*)\s*-\s*([+-]?\d+\.?\d*)$');
      final RegExpMatch? m = rReg.firstMatch(parts[0]);
      if (m == null) {
        throw FormatException('Invalid class interval "${parts[0]}" in "$entry".');
      }
      final double lo = double.parse(m.group(1)!);
      final double hi = double.parse(m.group(2)!);
      if (hi <= lo) {
        throw FormatException('Upper limit must exceed lower limit in "${parts[0]}".');
      }
      final double? f1 = double.tryParse(parts[1]);
      final double? f2 = double.tryParse(parts[2]);
      if (f1 == null || f2 == null || f1 < 0 || f2 < 0) {
        throw FormatException('Both frequencies in "$entry" must be non-negative numbers.');
      }
      parsed.add((lo: lo, hi: hi, f1: f1, f2: f2));
    }

    if (parsed.length < 2) {
      throw const FormatException('Please enter at least 2 shared class intervals.');
    }

    double halfGap = 0.0;
    for (int i = 0; i < parsed.length - 1; i++) {
      final double gap = parsed[i + 1].lo - parsed[i].hi;
      if (gap < -1e-6) {
        throw const FormatException('Class intervals cannot overlap.');
      }
      if (gap > 1e-6) {
        halfGap = gap / 2.0;
        break;
      }
    }

    double maxF1 = 0.0, maxF2 = 0.0;
    for (final p in parsed) {
      if (p.f1 > maxF1) maxF1 = p.f1;
      if (p.f2 > maxF2) maxF2 = p.f2;
    }

    return parsed.map((p) {
      final double bLo = p.lo - halfGap;
      final double bHi = p.hi + halfGap;
      final double width = bHi - bLo;
      final double mid = 0.5 * (bLo + bHi);
      return PolygonBinRow(
        classLabel: '${fmt(p.lo)}–${fmt(p.hi)}',
        boundaryLabel: '${fmt(bLo, maxDec: 1)}–${fmt(bHi, maxDec: 1)}',
        lowerBound: bLo,
        upperBound: bHi,
        width: width,
        midpoint: mid,
        frequency1: p.f1,
        frequency2: p.f2,
        fx1: p.f1 * mid,
        fx2: p.f2 * mid,
        isModal1: maxF1 > 0 && (p.f1 - maxF1).abs() < 1e-9,
        isModal2: maxF2 > 0 && (p.f2 - maxF2).abs() < 1e-9,
      );
    }).toList();
  }

  /// Builds uniform grouped [PolygonBinRow]s directly from raw unsorted data.
  static ({List<PolygonBinRow> bins, int rawCount, double minV, double maxV})
  _buildBinsFromRawData(
      String rawData,
      String firstLoRaw,
      String firstHiRaw,
      ) {
    final String cleaned = MathInputSanitizer.sanitize(rawData)
        .replaceAll('−', '-')
        .trim();
    if (cleaned.isEmpty) {
      throw const FormatException(
        'Please enter raw numerical data separated by commas or spaces.',
      );
    }
    final List<double> vals = cleaned
        .split(RegExp(r'[,;\s\n]+'))
        .where((t) => t.isNotEmpty)
        .map((t) {
      final double? v = double.tryParse(t);
      if (v == null || !v.isFinite) {
        throw FormatException('"$t" is not a valid number.');
      }
      return v;
    }).toList();
    if (vals.length < 2) {
      throw const FormatException('Please enter at least 2 raw observations.');
    }
    if (vals.length > 200) {
      throw const FormatException('Please keep raw datasets to 200 observations or fewer.');
    }

    vals.sort();
    final double minV = vals.first;
    final double maxV = vals.last;

    double lo1;
    double hi1;
    if (firstLoRaw.trim().isEmpty || firstHiRaw.trim().isEmpty) {
      final double spread = maxV - minV;
      final double autoW = spread <= 25 ? 5.0 : (spread <= 60 ? 10.0 : 20.0);
      lo1 = (minV / autoW).floor() * autoW;
      hi1 = lo1 + autoW - 1.0;
    } else {
      lo1 = double.parse(MathInputSanitizer.sanitize(firstLoRaw).trim());
      hi1 = double.parse(MathInputSanitizer.sanitize(firstHiRaw).trim());
    }
    if (hi1 <= lo1) {
      throw const FormatException(
        'First Upper Limit must be strictly greater than First Lower Limit (e.g. 10 and 19).',
      );
    }

    final double step = (hi1 - lo1) + 1.0;
    if (minV < lo1 - 0.5) {
      throw FormatException(
        'Smallest observation (${fmt(minV)}) falls below your first lower limit (${fmt(lo1)}).',
      );
    }

    final List<({double lo, double hi, int freq})> rawClasses = [];
    double curLo = lo1;
    int guard = 0;
    while (curLo <= maxV + 1e-6 && guard < 25) {
      final double curHi = curLo + (hi1 - lo1);
      final double bLo = curLo - 0.5;
      final double bHi = curHi + 0.5;
      int f = 0;
      for (final v in vals) {
        if (v >= bLo && v < bHi) {
          f++;
        } else if ((v - bHi).abs() < 1e-9 && curHi >= maxV) {
          f++;
        }
      }
      rawClasses.add((lo: curLo, hi: curHi, freq: f));
      curLo += step;
      guard++;
    }

    int maxF = 0;
    for (final c in rawClasses) {
      if (c.freq > maxF) maxF = c.freq;
    }

    final List<PolygonBinRow> bins = rawClasses.map((c) {
      final double bLo = c.lo - 0.5;
      final double bHi = c.hi + 0.5;
      final double w = bHi - bLo;
      final double mid = 0.5 * (bLo + bHi);
      return PolygonBinRow(
        classLabel: '${fmt(c.lo)}–${fmt(c.hi)}',
        boundaryLabel: '${fmt(bLo, maxDec: 1)}–${fmt(bHi, maxDec: 1)}',
        lowerBound: bLo,
        upperBound: bHi,
        width: w,
        midpoint: mid,
        frequency1: c.freq.toDouble(),
        fx1: c.freq * mid,
        isModal1: maxF > 0 && c.freq == maxF,
      );
    }).toList();

    return (bins: bins, rawCount: vals.length, minV: minV, maxV: maxV);
  }

  /// Generates the ordered list of closed polygon vertices, smartly inserting
  /// zero-frequency closure anchors ONLY where the first/last class does not
  /// already have frequency 0!
  static List<PolygonVertex> _buildClosedVertices(
      List<PolygonBinRow> bins, {
        required bool useSeries2,
      }) {
    final List<PolygonVertex> verts = [];
    if (bins.isEmpty) return verts;

    final double firstFreq =
    useSeries2 ? (bins.first.frequency2 ?? 0.0) : bins.first.frequency1;
    final double lastFreq =
    useSeries2 ? (bins.last.frequency2 ?? 0.0) : bins.last.frequency1;

    // Left zero-frequency closure anchor
    if (firstFreq > 1e-9) {
      final double leftAnchorX = bins.first.midpoint - bins.first.width;
      verts.add(PolygonVertex(
        x: leftAnchorX,
        y: 0.0,
        coordLabel: '(${fmt(leftAnchorX, maxDec: 1)}, 0)',
        isAnchor: true,
      ));
    }

    for (final b in bins) {
      final double f = useSeries2 ? (b.frequency2 ?? 0.0) : b.frequency1;
      final bool isMod = useSeries2 ? b.isModal2 : b.isModal1;
      verts.add(PolygonVertex(
        x: b.midpoint,
        y: f,
        coordLabel: '(${fmt(b.midpoint, maxDec: 1)}, ${fmt(f)})',
        isAnchor: f.abs() < 1e-9,
        isModal: isMod,
      ));
    }

    // Right zero-frequency closure anchor
    if (lastFreq > 1e-9) {
      final double rightAnchorX = bins.last.midpoint + bins.last.width;
      verts.add(PolygonVertex(
        x: rightAnchorX,
        y: 0.0,
        coordLabel: '(${fmt(rightAnchorX, maxDec: 1)}, 0)',
        isAnchor: true,
      ));
    }

    return verts;
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static FreqPolygonResult solve({
    required int polyMode,
    bool showHistogramDefault = true,
    String xLabel = 'Class Midpoint',
    String yLabel = 'Frequency',
    String dataRaw = '',
    String p1Raw = '',
    String p2Raw = '',
    String typoNote = '',
  }) {
    try {
      final String cleanX =
      xLabel.trim().isEmpty ? 'Class Midpoint' : xLabel.trim();
      final String cleanY =
      yLabel.trim().isEmpty ? 'Frequency' : yLabel.trim();

      switch (polyMode) {
        case 0:
          return _solveSingleSeriesPolygon(
            polyMode: 0,
            defaultShowHistogram: true,
            xLabel: cleanX,
            yLabel: cleanY,
            bins: _parseSingleGroupedTable(dataRaw),
            showTallies: false,
            typoNote: typoNote,
          );
        case 1:
          return _solveSingleSeriesPolygon(
            polyMode: 1,
            defaultShowHistogram: false,
            xLabel: cleanX,
            yLabel: cleanY,
            bins: _parseSingleGroupedTable(dataRaw),
            showTallies: false,
            typoNote: typoNote,
          );
        case 2:
          final rawBuilt = _buildBinsFromRawData(dataRaw, p1Raw, p2Raw);
          return _solveSingleSeriesPolygon(
            polyMode: 2,
            defaultShowHistogram: showHistogramDefault,
            xLabel: cleanX,
            yLabel: cleanY,
            bins: rawBuilt.bins,
            showTallies: true,
            rawMinV: rawBuilt.minV,
            rawMaxV: rawBuilt.maxV,
            typoNote: typoNote,
          );
        case 3:
          return _solveDualPolygonComparator(
            xLabel: cleanX,
            yLabel: cleanY,
            dataRaw: dataRaw,
            series1Name: p1Raw.trim().isEmpty ? 'Series 1' : p1Raw.trim(),
            series2Name: p2Raw.trim().isEmpty ? 'Series 2' : p2Raw.trim(),
          );
        default:
          return FreqPolygonResult.error(
            polyMode: polyMode,
            message: 'Unknown Frequency Polygon mode.',
          );
      }
    } catch (e) {
      return FreqPolygonResult.error(
        polyMode: polyMode,
        message: e is FormatException
            ? e.message
            : 'Please check your frequency polygon inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODES 0, 1 & 2: SINGLE-SERIES FREQUENCY POLYGON
  // (Method 1: Histogram + Polygon, Method 2: Direct Midpoints, Mode 2: Raw→Polygon)
  // ===========================================================================
  static FreqPolygonResult _solveSingleSeriesPolygon({
    required int polyMode,
    required bool defaultShowHistogram,
    required String xLabel,
    required String yLabel,
    required List<PolygonBinRow> bins,
    required bool showTallies,
    double? rawMinV,
    double? rawMaxV,
    String typoNote = '',
  }) {
    final double totalF = bins.fold(0.0, (s, b) => s + b.frequency1);
    final double sumFx = bins.fold(0.0, (s, b) => s + b.fx1);
    final double estMean = totalF > 0 ? sumFx / totalF : 0.0;
    final double w = bins.first.width;
    final double totalArea = bins.fold(0.0, (s, b) => s + b.width * b.frequency1);

    final List<PolygonVertex> verts =
    _buildClosedVertices(bins, useSeries2: false);
    final List<PolygonBinRow> modals = bins.where((b) => b.isModal1).toList();
    final String modalStr = modals.map((b) => b.classLabel).join(', ');
    final double peakF = modals.isEmpty ? 0.0 : modals.first.frequency1;

    final PolygonVertex leftAnchor = verts.first;
    final PolygonVertex rightAnchor = verts.last;
    final bool wasRightPreAnchored = bins.last.frequency1.abs() < 1e-9;

    final List<FreqPolygonStep> steps = [];

    if (showTallies) {
      steps.add(FreqPolygonStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Group Raw Data With Authentic 5-Bundle Tallies',
        title: 'Step 1: Sort & Tally All \$N = ${fmt(totalF)}\$ Raw Values (Min \$${fmt(rawMinV!)}\$ to Max \$${fmt(rawMaxV!)}\$) Into ${bins.length} Width-\$${fmt(w)}\$ Classes!',
        description:
        '• Inspect the full grouped table above with **5-stroke crossed tally bundles**.\n'
            '• **Verification Check:** **\$\\sum f = ${bins.map((b) => fmt(b.frequency1)).join(" + ")} = \\mathbf{${fmt(totalF)}}\$** ✓!',
        mathLinesLaTeX: [
          '\\sum f = \\mathbf{${fmt(totalF)}} \\; \\checkmark, \\qquad \\text{Class Width } w = \\mathbf{${fmt(w)}}',
        ],
        isRuleRecall: true,
      ));
    }

    steps.add(FreqPolygonStep(
      stepNumber: steps.length + 1,
      ruleUsed: 'Compute Exact Class Midpoints (x_m = (L + U) ÷ 2)',
      title: 'Step ${steps.length + 1}: Calculate Exact Class Midpoint \$x_m = \\frac{L + U}{2}\$ for All ${bins.length} Classes (Width \$w = ${fmt(w)}\$)!',
      description:
      '• Every plotted vertex sits horizontally at its exact **class mark (midpoint)** **\$x_m = \\frac{L + U}{2} = \\frac{L_b + U_b}{2}\$**:\n'
          '  – **Midpoints:** **\$${bins.map((b) => fmt(b.midpoint, maxDec: 1)).join(", \\; ")}\$**.\n'
          '  – **Plotted Points \$(x_m, f)\$:** ${bins.map((b) => '(${fmt(b.midpoint, maxDec: 1)}, ${fmt(b.frequency1)})').join(', ')}.',
      mathLinesLaTeX: [
        'x_m = \\frac{L + U}{2} \\implies \\text{Midpoints: } ${bins.map((b) => fmt(b.midpoint, maxDec: 1)).join(", \\; ")}',
      ],
      isRuleRecall: steps.isEmpty,
    ));

    steps.add(FreqPolygonStep(
      stepNumber: steps.length + 1,
      ruleUsed: 'Anchor Both Ends on Horizontal Axis (Zero-Frequency Closure)',
      title: 'Step ${steps.length + 1}: Anchor Left End at **\$${leftAnchor.coordLabel}\$** & Right End at **\$${rightAnchor.coordLabel}\$**!',
      description:
      '• A **polygon** MUST be a **closed figure** on the horizontal axis!\n'
          '  – **Left Closure Anchor:** Step one class width **\$w = ${fmt(w)}\$** left of the first midpoint → **\$${leftAnchor.coordLabel}\$**.\n'
          '  – **Right Closure Anchor:** ${wasRightPreAnchored ? 'Your last class (${bins.last.classLabel}) already has **\$f = 0\$**, naturally closing the polygon at **\$${rightAnchor.coordLabel}\$**!' : 'Step one class width **\$w = ${fmt(w)}\$** right of the last midpoint → **\$${rightAnchor.coordLabel}\$**.'}',
      mathLinesLaTeX: [
        '\\text{Closure Anchors: } \\; \\mathbf{${leftAnchor.coordLabel}} \\quad \\& \\quad \\mathbf{${rightAnchor.coordLabel}}',
      ],
    ));

    steps.add(FreqPolygonStep(
      stepNumber: steps.length + 1,
      ruleUsed: defaultShowHistogram
          ? 'Join Top-Centres of Histogram Bars With Straight Ruler Segments!'
          : 'Join Consecutive Midpoint Vertices With Straight Ruler Segments!',
      title: 'Step ${steps.length + 1}: Join All ${verts.length} Vertices With Straight Lines → Modal Peak **$modalStr** (\$f = ${fmt(peakF)}\$), Est. Mean **\$\\bar{x} \\approx ${fmt(estMean)}\$**!',
      description:
      '• Always connect consecutive dots with **straight ruler segments** (never a freehand curved line!).\n'
          '• **Equal-Area Property:** Notice visually how each triangular piece cut off a histogram bar is matched by an equal triangle outside it — proving **\$\\text{Area(Polygon)} = \\text{Area(Histogram)} = ${fmt(totalArea)}\$**!\n'
          '• **Estimated Grouped Mean:** **\$\\bar{x} = \\frac{\\sum f x_m}{\\sum f} = \\frac{${fmt(sumFx)}}{${fmt(totalF)}} = \\mathbf{${fmt(estMean)}}\$** ✓!',
      mathLinesLaTeX: [
        '\\text{Modal Class} = \\mathbf{\\text{$modalStr}} \\; (f = ${fmt(peakF)}), \\qquad \\bar{x} \\approx \\frac{${fmt(sumFx)}}{${fmt(totalF)}} = \\mathbf{${fmt(estMean)}}',
      ],
    ));

    final String modeName = polyMode == 0
        ? 'Method 1 (Histogram + Polygon)'
        : (polyMode == 1
        ? 'Method 2 (Direct Midpoints)'
        : 'Raw Data → Frequency Polygon');
    final String hTex =
        '\\textbf{$modeName: } \\text{${_escTexText(xLabel)}} \\; (\\sum f = ${fmt(totalF)})';

    return FreqPolygonResult(
      polyMode: polyMode,
      ruleRecallTitle: defaultShowHistogram
          ? 'Method 1: Join the Top-Centre Midpoints of Adjacent Histogram Bars & Close on the X-Axis!'
          : 'Method 2: Plot (Midpoint, Frequency) Directly & Close With Zero-Frequency Anchors!',
      ruleRecallBody:
      'A **frequency polygon** uses **straight ruler lines** joining **\$(\\text{Midpoint } x_m, \\; \\text{Frequency } f)\$**, anchored at **\$y = 0\$** one class width before the first class and one class width after the last class so **Area(Polygon) = Area(Histogram)**!',
      typoNotice: typoNote,
      isDualSeries: false,
      showTallies: showTallies,
      bins: bins,
      totalFreq1: totalF,
      sumFx1: sumFx,
      finalAnswersLaTeX: {
        'Total Frequency (Σf)': '\\mathbf{${fmt(totalF)}}',
        'Class Width (w)': '\\mathbf{${fmt(w)}}',
        'Modal Class (Peak)': '\\mathbf{\\text{$modalStr}} \\; (f = ${fmt(peakF)})',
        'Estimated Mean (x̄)': '\\mathbf{${fmt(estMean)}}',
        'Closure Anchors':
        '\\mathbf{${leftAnchor.coordLabel}} \\; \\& \\; \\mathbf{${rightAnchor.coordLabel}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\sum f = ${fmt(totalF)}, \\quad \\text{Modal Class: } \\text{$modalStr}, \\quad \\bar{x} \\approx \\mathbf{${fmt(estMean)}}',
      ]),
      steps: steps,
      canvasData: FreqPolygonCanvasData(
        totalSteps: steps.length,
        isDualSeries: false,
        defaultShowHistogram: defaultShowHistogram,
        xAxisTitle: xLabel,
        yAxisTitle: yLabel,
        classWidth: w,
        bins: bins,
        series1Vertices: verts,
        histogramHighlightSteps: showTallies ? const [1] : const [1],
        midpointHighlightSteps: showTallies ? const [2] : const [1],
        anchorHighlightSteps: showTallies ? const [3] : const [2],
        polygonHighlightSteps: [steps.length],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Modal Peak: } \\text{$modalStr} \\; (f=${fmt(peakF)}) \\; | \\; \\bar{x} \\approx \\mathbf{${fmt(estMean)}}',
        card1Title: 'Total Σf',
        card1LaTeX: '\\mathbf{${fmt(totalF)}}',
        card2Title: 'Modal Class',
        card2LaTeX: '\\mathbf{\\text{$modalStr}}',
        card3Title: 'Est. Mean x̄',
        card3LaTeX: '\\mathbf{${fmt(estMean)}}',
        bottomSummaryLaTeX:
        '\\text{Closed Polygon Area} = \\text{Histogram Area} = ${fmt(totalArea)} \\quad | \\quad \\bar{x} \\approx \\mathbf{${fmt(estMean)}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: DUAL FREQUENCY POLYGON COMPARATOR (Overlay Two Distributions!)
  // ===========================================================================
  static FreqPolygonResult _solveDualPolygonComparator({
    required String xLabel,
    required String yLabel,
    required String dataRaw,
    required String series1Name,
    required String series2Name,
  }) {
    final List<PolygonBinRow> bins = _parseDualGroupedTable(dataRaw);
    final double total1 = bins.fold(0.0, (s, b) => s + b.frequency1);
    final double total2 = bins.fold(0.0, (s, b) => s + (b.frequency2 ?? 0.0));
    final double sumFx1 = bins.fold(0.0, (s, b) => s + b.fx1);
    final double sumFx2 = bins.fold(0.0, (s, b) => s + (b.fx2 ?? 0.0));
    final double mean1 = total1 > 0 ? sumFx1 / total1 : 0.0;
    final double mean2 = total2 > 0 ? sumFx2 / total2 : 0.0;
    final double w = bins.first.width;

    final List<PolygonVertex> v1 =
    _buildClosedVertices(bins, useSeries2: false);
    final List<PolygonVertex> v2 =
    _buildClosedVertices(bins, useSeries2: true);

    final String modal1 =
    bins.where((b) => b.isModal1).map((b) => b.classLabel).join(', ');
    final String modal2 =
    bins.where((b) => b.isModal2).map((b) => b.classLabel).join(', ');

    final String higherMeanName = mean1 > mean2 + 1e-6
        ? series1Name
        : (mean2 > mean1 + 1e-6 ? series2Name : 'Both Equal');

    final List<FreqPolygonStep> steps = [
      FreqPolygonStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Shared Class Midpoints & Zero Closure Anchors',
        title: 'Step 1: Compute Shared Class Midpoints (\$${bins.map((b) => fmt(b.midpoint, maxDec: 1)).join(", \\; ")}\$) for Both **$series1Name** and **$series2Name**!',
        description:
        '• Both distributions share the exact same horizontal class midpoints (width **\$w = ${fmt(w)}\$**).\n'
            '• **Totals:** **$series1Name** has **\$\\sum f_1 = ${fmt(total1)}\$**; **$series2Name** has **\$\\sum f_2 = ${fmt(total2)}\$**.',
        mathLinesLaTeX: [
          '\\sum f_1 = \\mathbf{${fmt(total1)}}, \\qquad \\sum f_2 = \\mathbf{${fmt(total2)}}',
        ],
        isRuleRecall: true,
      ),
      FreqPolygonStep(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Superimpose Both Polygons (Red vs. Blue) & Compare Means!',
        title: 'Step 2: Compare **$series1Name** (Red: **\$\\bar{x}_1 \\approx ${fmt(mean1)}\$**, Peak **$modal1**) vs. **$series2Name** (Blue: **\$\\bar{x}_2 \\approx ${fmt(mean2)}\$**, Peak **$modal2**)!',
        description:
        '• **Why Frequency Polygons Beat Histograms for Comparison:** Overlapping solid histogram bars hide each other, whereas two frequency polygons (**Crimson Red** vs. **Indigo Blue**) display shape, shift, and spread cleanly on the exact same axes!\n'
            '• **Higher Average Performance:** **$higherMeanName** (**\$\\bar{x}_1 = ${fmt(mean1)}\$** vs. **\$\\bar{x}_2 = ${fmt(mean2)}\$**) ✓!',
        mathLinesLaTeX: [
          '\\bar{x}_{\\text{${_escTexText(series1Name)}}} \\approx \\mathbf{${fmt(mean1)}}, \\qquad \\bar{x}_{\\text{${_escTexText(series2Name)}}} \\approx \\mathbf{${fmt(mean2)}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Dual Polygon Comparator: } \\text{${_escTexText(series1Name)}} \\; \\text{vs.} \\; \\text{${_escTexText(series2Name)}}';
    return FreqPolygonResult(
      polyMode: 3,
      ruleRecallTitle: 'The #1 Advantage of Frequency Polygons: Comparing Two Distributions on One Graph!',
      ruleRecallBody:
      'Unlike overlapping histogram rectangles that block each other, plotting two closed frequency polygons (**Crimson Red** vs. **Indigo Blue**) on the same midpoint axis makes comparing peaks and overall performance effortless!',
      isDualSeries: true,
      showTallies: false,
      series1Name: series1Name,
      series2Name: series2Name,
      bins: bins,
      totalFreq1: total1,
      totalFreq2: total2,
      sumFx1: sumFx1,
      sumFx2: sumFx2,
      finalAnswersLaTeX: {
        '$series1Name Est. Mean': '\\mathbf{${fmt(mean1)}} \\; (N = ${fmt(total1)})',
        '$series2Name Est. Mean': '\\mathbf{${fmt(mean2)}} \\; (N = ${fmt(total2)})',
        '$series1Name Peak': '\\text{$modal1}',
        '$series2Name Peak': '\\text{$modal2}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\bar{x}_1 \\approx \\mathbf{${fmt(mean1)}}, \\qquad \\bar{x}_2 \\approx \\mathbf{${fmt(mean2)}}',
      ]),
      steps: steps,
      canvasData: FreqPolygonCanvasData(
        totalSteps: steps.length,
        isDualSeries: true,
        defaultShowHistogram: false,
        xAxisTitle: xLabel,
        yAxisTitle: yLabel,
        series1Name: series1Name,
        series2Name: series2Name,
        classWidth: w,
        bins: bins,
        series1Vertices: v1,
        series2Vertices: v2,
        midpointHighlightSteps: const [1],
        polygonHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Red ($series1Name): } \\bar{x}_1 \\approx ${fmt(mean1)} \\quad | \\quad \\text{Blue ($series2Name): } \\bar{x}_2 \\approx ${fmt(mean2)}',
        card1Title: '$series1Name Mean',
        card1LaTeX: '\\mathbf{${fmt(mean1)}}',
        card2Title: '$series2Name Mean',
        card2LaTeX: '\\mathbf{${fmt(mean2)}}',
        card3Title: 'Higher Mean',
        card3LaTeX: '\\mathbf{\\text{${_escTexText(higherMeanName)}}}',
        bottomSummaryLaTeX:
        '\\text{$series1Name: } \\bar{x}_1 \\approx ${fmt(mean1)} \\quad \\text{vs.} \\quad \\text{$series2Name: } \\bar{x}_2 \\approx ${fmt(mean2)}',
      ),
    );
  }
}