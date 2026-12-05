import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'frequency_distribution_tables_models.dart';

class FrequencyDisributionTablesLogic {
  // ===========================================================================
  // CURATED SS1, WAEC & JAMB FREQUENCY TABLE PRESETS (Zero textbook page numbers!)
  // ===========================================================================
  static const List<FreqTablePreset> examPresets = [
    // Mode 0: Ungrouped Tally & Frequency Table Builder
    FreqTablePreset(
      chipLabel: "WAEC Die Throws (30 Rolls) → Tally Table",
      tableMode: 0,
      dataLabel: 'Die Outcome',
      rawOrPairs:
      '4, 1, 2, 3, 5, 5, 4, 6, 3, 3, 2, 3, 1, 4, 6, 2, 4, 3, 5, 6, 6, 4, 5, 2, 4, 1, 5, 2, 3, 4',
    ),
    FreqTablePreset(
      chipLabel: "Children per Family (40 Families) → Tally Table",
      tableMode: 0,
      dataLabel: 'Children',
      rawOrPairs:
      '4, 5, 6, 0, 2, 3, 5, 4, 2, 1, 8, 4, 9, 6, 3, 2, 2, 3, 1, 0, 4, 4, 5, 6, 3, 4, 2, 1, 5, 2, 7, 6, 6, 5, 4, 3, 2, 3, 2, 0',
    ),
    FreqTablePreset(
      chipLabel: "SS1 Shoe Sizes (30 Students) → Tally & Mean",
      tableMode: 0,
      dataLabel: 'Shoe Size',
      rawOrPairs:
      '7, 9, 6, 10, 8, 8, 9, 11, 8, 7, 9, 6, 8, 10, 9, 8, 7, 7, 8, 9, 5, 6, 7, 8, 9, 8, 7, 5, 5, 6',
    ),

    // Mode 1: Grouped Frequency Table, Class Boundaries & Midpoints
    FreqTablePreset(
      chipLabel: "WAEC Iron Rods (30 Lengths, 45–49) → Class Boundaries",
      tableMode: 1,
      dataLabel: 'Length (cm)',
      rawOrPairs:
      '45, 55, 65, 60, 61, 68, 59, 54, 64, 50, 68, 72, 68, 80, 67, 70, 62, 79, 64, 63, 71, 59, 64, 53, 57, 74, 55, 76, 67, 57',
      p1: '45',
      p2: '49',
    ),
    FreqTablePreset(
      chipLabel: "Exam Marks (50 Students, 10–19) → Boundaries & Midpoints",
      tableMode: 1,
      dataLabel: 'Exam Marks',
      rawOrPairs:
      '30, 45, 48, 55, 39, 25, 31, 12, 18, 54, 59, 51, 33, 43, 44, 10, 38, 19, 35, 37, 41, 46, 33, 51, 37, 58, 48, 29, 38, 57, 36, 35, 44, 23, 41, 19, 22, 31, 47, 34, 18, 15, 17, 43, 27, 21, 26, 26, 43, 31',
      p1: '10',
      p2: '19',
    ),
    FreqTablePreset(
      chipLabel: "WAEC Subject Marks (40 Students, 0–19 Auto-Extended!)",
      tableMode: 1,
      dataLabel: 'Marks',
      rawOrPairs:
      '38, 74, 28, 32, 10, 31, 49, 34, 50, 30, 92, 50, 42, 38, 64, 24, 65, 9, 18, 35, 12, 87, 41, 27, 8, 90, 22, 42, 43, 52, 59, 72, 70, 90, 91, 29, 19, 77, 21, 28',
      p1: '0',
      p2: '19',
      typoNote:
      'Class-Extension Guardrail: The printed exercise lists "0–19, 20–39, 40–59" without an ellipsis even though scores reach 92. Our builder automatically continues uniform width-20 classes (60–79 and 80–99) so all 40 marks are captured!',
    ),

    // Mode 2: Missing Frequency Given Total Σf (Ex. 19.2 #4 WAEC)
    FreqTablePreset(
      chipLabel: "WAEC Missing x (Total = 260): Days Absent ≥ 4",
      tableMode: 2,
      dataLabel: 'Days Absent',
      rawOrPairs: '1:20, 2:2x, 3:60, 4:40, 5:x, 6:50',
      p1: '260',
      p2: '>= 4',
    ),

    // Mode 3: Missing Frequency Given Mean x̄ (Ex. 19.2 #10 WAEC)
    FreqTablePreset(
      chipLabel: "WAEC Missing k (Mean = 6): Solve k, Median & P(x < 6)",
      tableMode: 3,
      dataLabel: 'Test Score',
      rawOrPairs: '1:1, 2:1, 3:5, 4:3, 5:k, 6:6, 7:2, 8:2, 9:3, 10:4',
      p1: '6',
      p2: '< 6',
      typoNote:
      'Answer-Key Correction: The printed answer key writes "k = l" (lowercase letter l) by typographical slip — solving the exact mean equation gives k = 1, Median = 6, and P(score < 6) = 11/28!',
    ),

    // Mode 4: Pre-Built Frequency Table Analytics (Ex. 19.2 #6–#8 JAMB/WAEC)
    FreqTablePreset(
      chipLabel: "JAMB Pass/Fail Table: Pass Mark = 5 → Failed Count",
      tableMode: 4,
      dataLabel: 'Marks',
      rawOrPairs: '2:3, 3:1, 4:5, 5:2, 6:4, 7:2, 8:3',
      p1: '5',
    ),
    FreqTablePreset(
      chipLabel: "Class Test Table: Find Total N & Mean Mark (3.3)",
      tableMode: 4,
      dataLabel: 'Mark',
      rawOrPairs: '1:2, 2:2, 3:8, 4:4, 5:4',
      p1: '3',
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
      List<FreqTableStep> steps,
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

  static List<double> _parseRawNumbers(String raw) {
    final String cleaned = MathInputSanitizer.sanitize(raw)
        .replaceAll('−', '-')
        .trim();
    if (cleaned.isEmpty) {
      throw const FormatException(
        'Please enter raw numerical data separated by commas or spaces.',
      );
    }
    final List<String> tokens = cleaned
        .split(RegExp(r'[,;\s\n]+'))
        .where((t) => t.isNotEmpty)
        .toList();
    final List<double> out = [];
    for (final t in tokens) {
      final double? v = double.tryParse(t);
      if (v == null || !v.isFinite) {
        throw FormatException('"$t" is not a valid number in the raw dataset.');
      }
      out.add(v);
    }
    if (out.length < 2) {
      throw const FormatException('Please enter at least 2 observations.');
    }
    if (out.length > 200) {
      throw const FormatException('Please keep raw datasets to 200 observations or fewer.');
    }
    return out;
  }

  static double _parseNumber(String raw, String name) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('−', '-')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a number for $name.');
    }
    final double? v = double.tryParse(s);
    if (v == null || !v.isFinite) {
      throw FormatException('"$raw" is not a valid number for $name.');
    }
    return v;
  }

  /// Parses `score:freqExpr` pairs like `1:20, 2:2x, 3:60, 4:40, 5:x, 6:50`
  /// or `1:1, 2:1, 5:k`. Returns (score, constPart, varCoeff, rawExpr, varName).
  static List<({
  double score,
  double constFreq,
  double varCoeff,
  String rawExpr,
  String varName,
  })> _parsePairEntries(String raw) {
    final String cleaned = raw.replaceAll('−', '-').trim();
    if (cleaned.isEmpty) {
      throw const FormatException(
        'Please enter Score:Frequency pairs separated by commas (e.g. 1:2, 2:5, 3:8).',
      );
    }
    final List<String> entries = cleaned
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final List<({
    double score,
    double constFreq,
    double varCoeff,
    String rawExpr,
    String varName,
    })> out = [];

    for (final entry in entries) {
      final List<String> parts = entry.split(RegExp(r'[:=]'));
      if (parts.length != 2) {
        throw FormatException(
          'Invalid pair "$entry". Use "Value:Frequency" format, e.g. "2:2x" or "5:k".',
        );
      }
      final double? sc = double.tryParse(parts[0].trim());
      if (sc == null || !sc.isFinite) {
        throw FormatException('Invalid value "${parts[0].trim()}" in pair "$entry".');
      }
      final String expr = parts[1].replaceAll(' ', '').trim();
      if (expr.isEmpty) {
        throw FormatException('Missing frequency in pair "$entry".');
      }

      // Check if purely numeric
      final double? pureNum = double.tryParse(expr);
      if (pureNum != null) {
        if (pureNum < 0) {
          throw FormatException('Frequency cannot be negative ("$entry").');
        }
        out.add((
        score: sc,
        constFreq: pureNum,
        varCoeff: 0.0,
        rawExpr: expr,
        varName: '',
        ));
        continue;
      }

      // Parse linear variable expression: e.g. "x", "2x", "k", "2x+3", "x-1"
      final RegExp linReg =
      RegExp(r'^([+-]?\d*\.?\d*)([a-zA-Z])([+-]\d+\.?\d*)?$');
      final RegExpMatch? m = linReg.firstMatch(expr);
      if (m == null) {
        throw FormatException(
          'Could not understand frequency "$expr" in "$entry". Use numbers or expressions like "x", "2x", "k", or "x+2".',
        );
      }
      final String cStr = m.group(1) ?? '';
      final String vName = m.group(2)!;
      final String tailStr = m.group(3) ?? '';
      final double vCoeff = (cStr.isEmpty || cStr == '+')
          ? 1.0
          : (cStr == '-' ? -1.0 : double.parse(cStr));
      final double cPart = tailStr.isEmpty ? 0.0 : double.parse(tailStr);

      out.add((
      score: sc,
      constFreq: cPart,
      varCoeff: vCoeff,
      rawExpr: expr,
      varName: vName,
      ));
    }

    if (out.length < 2) {
      throw const FormatException('Please enter at least 2 Score:Frequency pairs.');
    }
    return out;
  }

  /// Parses an optional query string such as `>= 4`, `< 6`, `<= 3`, `> 5`, or `4`.
  static ({String op, double threshold, String displayTex})? _parseQuery(
      String raw) {
    final String s = raw
        .replaceAll('≥', '>=')
        .replaceAll('≤', '<=')
        .replaceAll('−', '-')
        .trim();
    if (s.isEmpty) return null;

    final RegExp r = RegExp(r'^(>=|<=|>|<|=)?\s*([+-]?\d+\.?\d*)$');
    final RegExpMatch? m = r.firstMatch(s);
    if (m == null) return null;
    final String op = m.group(1) ?? '>=';
    final double val = double.parse(m.group(2)!);
    final String texOp = op == '>='
        ? '\\ge'
        : (op == '<=' ? '\\le' : (op == '=' ? '=' : op));
    return (op: op, threshold: val, displayTex: 'x $texOp ${fmt(val)}');
  }

  static bool _matchesQuery(double val, String op, double k) {
    switch (op) {
      case '>=':
        return val >= k - 1e-9;
      case '>':
        return val > k + 1e-9;
      case '<=':
        return val <= k + 1e-9;
      case '<':
        return val < k - 1e-9;
      default:
        return (val - k).abs() < 1e-9;
    }
  }

  /// Computes exact Median from an ordered ungrouped frequency table with total N.
  static ({double median, String positionNote}) _computeUngroupedMedian(
      List<({double score, int freq})> sortedPairs,
      int totalN,
      ) {
    double valueAtRank(int rank) {
      int cum = 0;
      for (final p in sortedPairs) {
        cum += p.freq;
        if (cum >= rank) return p.score;
      }
      return sortedPairs.last.score;
    }

    if (totalN.isOdd) {
      final int pos = (totalN + 1) ~/ 2;
      final double med = valueAtRank(pos);
      return (
      median: med,
      positionNote:
      'Odd \$N = $totalN\$ → middle rank is \$\\frac{$totalN + 1}{2} = $pos\\text{th}\$ item → **\$${fmt(med)}\$**',
      );
    } else {
      final int p1 = totalN ~/ 2;
      final int p2 = p1 + 1;
      final double v1 = valueAtRank(p1);
      final double v2 = valueAtRank(p2);
      final double med = 0.5 * (v1 + v2);
      return (
      median: med,
      positionNote:
      'Even \$N = $totalN\$ → average of \$${p1}\\text{th}\$ (\$${fmt(v1)}\$) & \$${p2}\\text{th}\$ (\$${fmt(v2)}\$) items → **\$\\frac{${fmt(v1)} + ${fmt(v2)}}{2} = ${fmt(med)}\$**',
      );
    }
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static FreqTableResult solve({
    required int tableMode,
    String dataLabel = 'Scores',
    String rawOrPairs = '',
    String p1Raw = '',
    String p2Raw = '',
    String typoNote = '',
  }) {
    try {
      final String cleanLabel =
      dataLabel.trim().isEmpty ? 'Scores' : dataLabel.trim();

      switch (tableMode) {
        case 0:
          return _solveUngroupedTallyTable(
            dataLabel: cleanLabel,
            rawData: rawOrPairs,
          );
        case 1:
          return _solveGroupedFrequencyTable(
            dataLabel: cleanLabel,
            rawData: rawOrPairs,
            firstLowerRaw: p1Raw,
            firstUpperRaw: p2Raw,
            typoNote: typoNote,
          );
        case 2:
          return _solveMissingFreqGivenTotal(
            dataLabel: cleanLabel,
            pairsRaw: rawOrPairs,
            totalNRaw: p1Raw,
            queryRaw: p2Raw,
          );
        case 3:
          return _solveMissingFreqGivenMean(
            dataLabel: cleanLabel,
            pairsRaw: rawOrPairs,
            meanRaw: p1Raw,
            queryRaw: p2Raw,
            typoNote: typoNote,
          );
        case 4:
          return _solveTableAnalytics(
            dataLabel: cleanLabel,
            pairsRaw: rawOrPairs,
            passMarkRaw: p1Raw,
          );
        default:
          return FreqTableResult.error(
            tableMode: tableMode,
            message: 'Unknown Frequency Table mode.',
          );
      }
    } catch (e) {
      return FreqTableResult.error(
        tableMode: tableMode,
        message: e is FormatException
            ? e.message
            : 'Please check your data entries and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: UNGROUPED TALLY & FREQUENCY TABLE BUILDER (Examples 3–4, Ex. 19.1)
  // ===========================================================================
  static FreqTableResult _solveUngroupedTallyTable({
    required String dataLabel,
    required String rawData,
  }) {
    final List<double> raw = _parseRawNumbers(rawData);
    final List<double> asc = List<double>.from(raw)..sort();
    final int n = raw.length;

    final Map<double, int> counts = {};
    for (final v in asc) {
      counts[v] = (counts[v] ?? 0) + 1;
    }

    int maxF = 0;
    for (final f in counts.values) {
      if (f > maxF) maxF = f;
    }

    final List<FreqTableRowData> rows = [];
    final List<({double score, int freq})> sortedPairs = [];
    final List<double> modes = [];
    int runningCum = 0;
    double sumFx = 0.0;

    for (final entry in counts.entries) {
      final double x = entry.key;
      final int f = entry.value;
      runningCum += f;
      final double fx = f * x;
      sumFx += fx;
      final bool isModal = maxF > 1 && f == maxF;
      if (isModal) modes.add(x);

      sortedPairs.add((score: x, freq: f));
      rows.add(FreqTableRowData(
        label: fmt(x),
        midpoint: x,
        frequency: f,
        rawFreqExpr: '$f',
        cumulativeFreq: runningCum,
        fxProduct: fx,
        isModal: isModal,
      ));
    }

    final double mean = sumFx / n;
    final medInfo = _computeUngroupedMedian(sortedPairs, n);
    final String modeTex = modes.isEmpty
        ? '\\text{No mode}'
        : '${modes.map((m) => fmt(m)).join(", \\; ")} \\; (f = $maxF)';

    final List<FreqTableStep> steps = [
      FreqTableStep(
        stepNumber: 1,
        ruleUsed: 'Identify All Distinct Outcomes in Ascending Order',
        title: 'Step 1: Count Total Observations (\$N = $n\$) & List All ${rows.length} Distinct Outcomes from \$${fmt(asc.first)}\$ to \$${fmt(asc.last)}\$!',
        description:
        '• Always arrange the distinct values in **ascending order** in the first column so no value is skipped.\n'
            '• Here **\$N = $n\$** observations span from **\$${fmt(asc.first)}\$** to **\$${fmt(asc.last)}\$**.',
        mathLinesLaTeX: [
          'N = \\mathbf{$n}, \\qquad \\text{Outcomes: } ${rows.map((r) => r.label).join(", \\; ")}',
        ],
        isRuleRecall: true,
      ),
      FreqTableStep(
        stepNumber: 2,
        ruleUsed: 'Strike Off Each Value Using 5-Stroke Crossed Tally Bundles',
        title: 'Step 2: Record Authentic 5-Bundle Tallies & Verify Total Frequency \$\\sum f = $n\$!',
        description:
        '• Draw 4 vertical strokes and cross diagonally with the **5th stroke** to form clean bundles of 5 (shown in vector form inside the table above!).\n'
            '• **Mandatory Verification Check:** Sum every frequency in the column:\n'
            '  – **\$\\sum f = ${rows.map((r) => "${r.frequency}").join(" + ")} = \\mathbf{$n} = N\$** ✓ — zero observations missed!',
        mathLinesLaTeX: [
          '\\sum f = ${rows.map((r) => "${r.frequency}").join(" + ")} = \\mathbf{$n} \\; \\checkmark',
        ],
      ),
      FreqTableStep(
        stepNumber: 3,
        ruleUsed: 'Compute Mode, Median & Mean (x̄ = Σfx ÷ Σf) From the Table',
        title: 'Step 3: Read Mode (**\$$modeTex\$**), Median (**\$${fmt(medInfo.median)}\$**) & Mean (**\$\\bar{x} = \\frac{${fmt(sumFx)}}{$n} = ${fmt(mean)}\$**)!',
        description:
        '• **Mode (Highest Frequency):** **\$$modeTex\$** (glowing orange bar on the chart).\n'
            '• **Median (Using Cumulative Frequency):** ${medInfo.positionNote}.\n'
            '• **Mean:** **\$\\bar{x} = \\frac{\\sum fx}{\\sum f} = \\frac{${fmt(sumFx)}}{$n} = \\mathbf{${fmt(mean)}}\$** ✓!',
        mathLinesLaTeX: [
          '\\text{Mode} = \\mathbf{$modeTex}, \\qquad \\text{Median} = \\mathbf{${fmt(medInfo.median)}}',
          '\\bar{x} = \\frac{\\sum fx}{\\sum f} = \\frac{${fmt(sumFx)}}{$n} = \\mathbf{${fmt(mean)}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Ungrouped Frequency Table: } \\text{${_escTexText(dataLabel)}} \\; (\\sum f = $n)';
    return FreqTableResult(
      tableMode: 0,
      ruleRecallTitle: 'Golden Rule of Tally Tables: ALWAYS Verify Σf = Total Raw Count N!',
      ruleRecallBody:
      'Every **5th tally stroke** crosses the previous 4 diagonally so you can count rapidly in 5s — and summing the frequency column MUST equal the exact number of raw observations!',
      isGrouped: false,
      showTallies: true,
      tableRows: rows,
      totalFrequency: n,
      sumFx: sumFx,
      finalAnswersLaTeX: {
        'Total Frequency (Σf)': '\\mathbf{$n}',
        'Mode': '\\mathbf{$modeTex}',
        'Median': '\\mathbf{${fmt(medInfo.median)}}',
        'Mean (Σfx ÷ Σf)': '\\mathbf{${fmt(mean)}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\sum f = $n, \\quad \\text{Mode} = $modeTex, \\quad \\text{Median} = ${fmt(medInfo.median)}, \\quad \\bar{x} = \\mathbf{${fmt(mean)}}',
      ]),
      steps: steps,
      canvasData: FreqTableCanvasData(
        totalSteps: steps.length,
        visualKind: FreqTableVisualKind.ungroupedOverview,
        dataLabel: dataLabel,
        isGrouped: false,
        rows: rows,
        totalFrequency: n,
        sumFx: sumFx,
        meanVal: mean,
        modalHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\sum f = $n \\; | \\; \\text{Mode} = $modeTex \\; | \\; \\text{Mean} = ${fmt(mean)}',
        card1Title: 'Total Σf',
        card1LaTeX: '\\mathbf{$n}',
        card2Title: 'Mode',
        card2LaTeX: '\\mathbf{$modeTex}',
        card3Title: 'Mean x̄',
        card3LaTeX: '\\mathbf{${fmt(mean)}}',
        bottomSummaryLaTeX:
        '\\sum f = $n \\; \\checkmark \\quad | \\quad \\text{Median} = ${fmt(medInfo.median)}, \\quad \\bar{x} = \\mathbf{${fmt(mean)}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: GROUPED FREQUENCY TABLE, CLASS BOUNDARIES & MIDPOINTS (Ex. 9 & 10)
  // ===========================================================================
  static FreqTableResult _solveGroupedFrequencyTable({
    required String dataLabel,
    required String rawData,
    required String firstLowerRaw,
    required String firstUpperRaw,
    String typoNote = '',
  }) {
    final List<double> raw = _parseRawNumbers(rawData);
    final List<double> asc = List<double>.from(raw)..sort();
    final int n = raw.length;
    final double minVal = asc.first;
    final double maxVal = asc.last;

    // Determine starting lower & upper integer limits
    double lower1;
    double upper1;
    if (firstLowerRaw.trim().isEmpty || firstUpperRaw.trim().isEmpty) {
      // Auto-select neat width 5 or 10 based on spread
      final double spread = maxVal - minVal;
      final double autoWidth = spread <= 25 ? 5.0 : (spread <= 60 ? 10.0 : 20.0);
      lower1 = (minVal / autoWidth).floor() * autoWidth;
      upper1 = lower1 + autoWidth - 1.0;
    } else {
      lower1 = _parseNumber(firstLowerRaw, 'First Lower Class Limit');
      upper1 = _parseNumber(firstUpperRaw, 'First Upper Class Limit');
    }

    if (upper1 <= lower1) {
      throw const FormatException(
        'First Upper Class Limit must be strictly greater than First Lower Class Limit (e.g. 45 and 49).',
      );
    }

    // Standard integer class step = (upper1 - lower1) + 1  (e.g. 49 - 45 + 1 = 5; 19 - 10 + 1 = 10)
    final double gapHalf = 0.5;
    final double classWidth = (upper1 - lower1) + 1.0;

    if (minVal < lower1 - gapHalf) {
      throw FormatException(
        'Smallest observation (${fmt(minVal)}) falls below your first lower limit (${fmt(lower1)}). Lower the starting limit to at most ${fmt(minVal.floorToDouble())}.',
      );
    }

    // Generate consecutive classes automatically until maxVal is covered!
    final List<({double lo, double hi, double bLo, double bHi, double mid, int freq})>
    rawClasses = [];
    double curLo = lower1;
    int safety = 0;
    while (curLo <= maxVal + 1e-6 && safety < 25) {
      final double curHi = curLo + (upper1 - lower1);
      final double bLo = curLo - gapHalf;
      final double bHi = curHi + gapHalf;
      final double mid = 0.5 * (curLo + curHi);

      int f = 0;
      for (final v in asc) {
        if (v >= bLo && v < bHi) {
          f++;
        } else if ((v - bHi).abs() < 1e-9 && curHi >= maxVal) {
          f++;
        }
      }
      rawClasses.add((lo: curLo, hi: curHi, bLo: bLo, bHi: bHi, mid: mid, freq: f));
      curLo += classWidth;
      safety++;
    }

    int maxF = 0;
    for (final c in rawClasses) {
      if (c.freq > maxF) maxF = c.freq;
    }

    final List<FreqTableRowData> rows = [];
    final List<String> modalClasses = [];
    int runningCum = 0;
    double sumFx = 0.0;

    for (final c in rawClasses) {
      runningCum += c.freq;
      final double fx = c.freq * c.mid;
      sumFx += fx;
      final String lbl = '${fmt(c.lo)}–${fmt(c.hi)}';
      final String bLbl = '${fmt(c.bLo, maxDec: 1)}–${fmt(c.bHi, maxDec: 1)}';
      final bool isModal = maxF > 0 && c.freq == maxF;
      if (isModal) modalClasses.add(lbl);

      rows.add(FreqTableRowData(
        label: lbl,
        boundaryLabel: bLbl,
        midpoint: c.mid,
        frequency: c.freq,
        rawFreqExpr: '${c.freq}',
        cumulativeFreq: runningCum,
        fxProduct: fx,
        isModal: isModal,
      ));
    }

    final double estMean = sumFx / n;
    final String modalStr = modalClasses.join(', ');
    final String firstBoundaryProof =
        '\\frac{${fmt(rawClasses.first.hi)} + ${fmt(rawClasses.first.hi + 1)}}{2} = ${fmt(rawClasses.first.bHi, maxDec: 1)}';

    final List<FreqTableStep> steps = [
      FreqTableStep(
        stepNumber: 1,
        ruleUsed: 'Determine Uniform Class Width & Consecutive Class Intervals',
        title: 'Step 1: Starting From \$${fmt(lower1)}–${fmt(upper1)}\$ (Width \$w = ${fmt(classWidth)}\$), Build ${rows.length} Uniform Classes Covering Up to \$\\text{Max} = ${fmt(maxVal)}\$!',
        description:
        '• **Class Width:** **\$w = (${fmt(upper1)} - ${fmt(lower1)}) + 1 = \\mathbf{${fmt(classWidth)}}\$**.\n'
            '• Extend consecutive non-overlapping intervals until the highest value (**\$${fmt(maxVal)}\$**) is included: **${rows.first.label}, ..., ${rows.last.label}**.',
        mathLinesLaTeX: [
          '\\text{Class Width } w = (${fmt(upper1)} - ${fmt(lower1)}) + 1 = \\mathbf{${fmt(classWidth)}}',
        ],
        isRuleRecall: true,
      ),
      FreqTableStep(
        stepNumber: 2,
        ruleUsed: 'Derive True Class Boundaries (Eliminate Gaps for Histograms!)',
        title: 'Step 2: Apply Midpoint Rule \$$firstBoundaryProof\$ → Subtract 0.5 From Lower Limit & Add 0.5 to Upper Limit!',
        description:
        '• Between consecutive limits (**\$${fmt(rawClasses.first.hi)}\$** and **\$${fmt(rawClasses.first.hi + 1)}\$**), the midpoint is **\$${fmt(rawClasses.first.bHi, maxDec: 1)}\$**.\n'
            '• Therefore every integer class **\$[L, U]\$** has **True Class Boundaries \$[L - 0.5, \\; U + 0.5]\$** (e.g., **${rows.first.label} → ${rows.first.boundaryLabel}**) and **Class Midpoint \$x_m = \\frac{L + U}{2}\$**!',
        mathLinesLaTeX: [
          '\\text{True Boundary} = \\left[L - 0.5, \\; U + 0.5\\right], \\qquad x_m = \\frac{L + U}{2}',
        ],
      ),
      FreqTableStep(
        stepNumber: 3,
        ruleUsed: 'Tally Every Raw Observation Into Its Class & Verify Σf = N',
        title: 'Step 3: Count Tallies Per Class → Verify \$\\sum f = $runningCum = N\$ & Identify Modal Class (**$modalStr**)!',
        description:
        '• **Frequency Check:** **\$\\sum f = ${rows.map((r) => "${r.frequency}").join(" + ")} = \\mathbf{$runningCum}\$** ✓!\n'
            '• **Modal Class (Highest Frequency \$f = $maxF\$):** **$modalStr**.\n'
            '• **Estimated Grouped Mean:** **\$\\bar{x} \\approx \\frac{\\sum f x_m}{\\sum f} = \\frac{${fmt(sumFx)}}{$runningCum} = \\mathbf{${fmt(estMean)}}\$** ✓!',
        mathLinesLaTeX: [
          '\\sum f = \\mathbf{$runningCum} \\; \\checkmark, \\qquad \\bar{x} \\approx \\frac{${fmt(sumFx)}}{$runningCum} = \\mathbf{${fmt(estMean)}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Grouped Frequency Table: } \\text{${_escTexText(dataLabel)}} \\; (w = ${fmt(classWidth)}, \\; N = $runningCum)';
    return FreqTableResult(
      tableMode: 1,
      ruleRecallTitle: 'True Class Boundaries Eliminate the Gap Between Adjacent Classes!',
      ruleRecallBody:
      'Add the upper limit of one class to the lower limit of the next and divide by 2: for integer data, subtract **0.5** from each lower limit and add **0.5** to each upper limit (**\$45\\text{–}49 \\to 44.5\\text{–}49.5\$**)!',
      typoNotice: typoNote,
      isGrouped: true,
      showTallies: true,
      tableRows: rows,
      totalFrequency: runningCum,
      sumFx: sumFx,
      finalAnswersLaTeX: {
        'Total Frequency (Σf)': '\\mathbf{$runningCum}',
        'Class Width (w)': '\\mathbf{${fmt(classWidth)}}',
        'Modal Class': '\\mathbf{\\text{$modalStr}} \\; (f = $maxF)',
        'Estimated Mean (x̄)': '\\mathbf{${fmt(estMean)}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'w = ${fmt(classWidth)}, \\quad \\sum f = $runningCum, \\quad \\text{Modal Class: } \\text{$modalStr}, \\quad \\bar{x} \\approx \\mathbf{${fmt(estMean)}}',
      ]),
      steps: steps,
      canvasData: FreqTableCanvasData(
        totalSteps: steps.length,
        visualKind: FreqTableVisualKind.groupedOverview,
        dataLabel: dataLabel,
        isGrouped: true,
        rows: rows,
        totalFrequency: runningCum,
        sumFx: sumFx,
        meanVal: estMean,
        modalHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Modal Class: } \\text{$modalStr} \\; (f=$maxF) \\; | \\; \\sum f = $runningCum \\; | \\; \\bar{x} \\approx ${fmt(estMean)}',
        card1Title: 'Class Width w',
        card1LaTeX: '\\mathbf{${fmt(classWidth)}}',
        card2Title: 'Modal Class',
        card2LaTeX: '\\mathbf{\\text{$modalStr}}',
        card3Title: 'Est. Mean x̄',
        card3LaTeX: '\\mathbf{${fmt(estMean)}}',
        bottomSummaryLaTeX:
        '\\sum f = $runningCum \\; \\checkmark \\quad | \\quad \\text{Modal Class: } \\text{$modalStr}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: ALGEBRAIC MISSING-FREQUENCY SOLVER GIVEN TOTAL Σf (Ex. 19.2 #4 WAEC)
  // ===========================================================================
  static FreqTableResult _solveMissingFreqGivenTotal({
    required String dataLabel,
    required String pairsRaw,
    required String totalNRaw,
    required String queryRaw,
  }) {
    final entries = _parsePairEntries(pairsRaw);
    final double totalN = _parseNumber(totalNRaw, 'Total Frequency N');
    if (totalN <= 0) {
      throw const FormatException('Total Frequency N must be positive.');
    }

    double constSum = 0.0;
    double coeffSum = 0.0;
    String varName = 'x';
    for (final e in entries) {
      constSum += e.constFreq;
      coeffSum += e.varCoeff;
      if (e.varName.isNotEmpty) varName = e.varName;
    }

    if (coeffSum.abs() < 1e-9) {
      throw const FormatException(
        'No unknown variable (like x or 2x) was found in the frequency pairs. Include at least one algebraic frequency (e.g. "2:2x, 5:x").',
      );
    }

    final double rhs = totalN - constSum;
    final double solvedVal = rhs / coeffSum;
    if (solvedVal < 0) {
      throw FormatException(
        'Solving ${fmt(coeffSum)}$varName + ${fmt(constSum)} = ${fmt(totalN)} gives a negative $varName = ${fmt(solvedVal)}. Please check the given Total N.',
      );
    }

    final query = _parseQuery(queryRaw);
    final List<FreqTableRowData> rows = [];
    final List<({double score, int freq})> sortedPairs = [];
    int runningCum = 0;
    double sumFx = 0.0;
    int maxF = 0;
    int queryCount = 0;
    final List<int> queryParts = [];

    // Compute exact integer frequencies first
    final List<int> freqs = entries
        .map((e) => (e.constFreq + e.varCoeff * solvedVal).round())
        .toList();
    for (final f in freqs) {
      if (f > maxF) maxF = f;
    }

    for (int i = 0; i < entries.length; i++) {
      final e = entries[i];
      final int f = freqs[i];
      runningCum += f;
      final double fx = f * e.score;
      sumFx += fx;
      final bool matched =
          query != null && _matchesQuery(e.score, query.op, query.threshold);
      if (matched) {
        queryCount += f;
        queryParts.add(f);
      }
      sortedPairs.add((score: e.score, freq: f));
      rows.add(FreqTableRowData(
        label: fmt(e.score),
        midpoint: e.score,
        frequency: f,
        rawFreqExpr: e.varCoeff.abs() > 1e-9 ? '${e.rawExpr} = $f' : '$f',
        cumulativeFreq: runningCum,
        fxProduct: fx,
        isModal: f == maxF,
        isSolvedUnknown: e.varCoeff.abs() > 1e-9,
        isQueryMatch: matched,
      ));
    }

    final double mean = sumFx / runningCum;
    final List<FreqTableStep> steps = [
      FreqTableStep(
        stepNumber: 1,
        ruleUsed: 'Form Equation From Sum of All Frequencies = Total N',
        title: 'Step 1: Add All Known Frequencies (${fmt(constSum)}) & Variable Terms (${fmt(coeffSum)}$varName) → \$${fmt(coeffSum)}$varName + ${fmt(constSum)} = ${fmt(totalN)}\$!',
        description:
        '• Sum every frequency in the table and equate to **\$N = ${fmt(totalN)}\$**:\n'
            '  – **\$${entries.map((e) => e.rawExpr).join(" + ")} = ${fmt(totalN)}\$**.\n'
            '• Group numbers and **$varName**-terms: **\$${fmt(coeffSum)}$varName + ${fmt(constSum)} = ${fmt(totalN)}\$**.',
        mathLinesLaTeX: [
          '${entries.map((e) => e.rawExpr).join(" + ")} = ${fmt(totalN)}',
          '${fmt(coeffSum)}$varName + ${fmt(constSum)} = ${fmt(totalN)}',
        ],
        isRuleRecall: true,
      ),
      FreqTableStep(
        stepNumber: 2,
        ruleUsed: 'Isolate & Solve for Unknown $varName',
        title: 'Step 2: Subtract \$${fmt(constSum)}\$ & Divide by \$${fmt(coeffSum)}\$ → **\$$varName = ${fmt(solvedVal)}\$**!',
        description:
        '• **\$${fmt(coeffSum)}$varName = ${fmt(totalN)} - ${fmt(constSum)} = ${fmt(rhs)}\$**.\n'
            '• **\$$varName = \\frac{${fmt(rhs)}}{${fmt(coeffSum)}} = \\mathbf{${fmt(solvedVal)}}\$**!\n'
            '• Substituting back fills every missing frequency (highlighted in orange in the table & chart!).',
        mathLinesLaTeX: [
          '${fmt(coeffSum)}$varName = ${fmt(rhs)} \\implies $varName = \\frac{${fmt(rhs)}}{${fmt(coeffSum)}} = \\mathbf{${fmt(solvedVal)}}',
        ],
      ),
      if (query != null)
        FreqTableStep(
          stepNumber: 3,
          ruleUsed: 'Answer Threshold Query Using Completed Frequency Table',
          title: 'Step 3: Sum Frequencies Satisfying \$${query.displayTex}\$ → **\$$queryCount\$** (${fmt((queryCount * 100.0) / runningCum)}%)!',
          description:
          '• Add the frequencies of every glowing green bar matching **\$${query.displayTex}\$**:\n'
              '  – **\$${queryParts.join(" + ")} = \\mathbf{$queryCount}\$** out of **$runningCum** (**\$${fmt((queryCount * 100.0) / runningCum)}\\%\$**) ✓!',
          mathLinesLaTeX: [
            '\\text{Count } (${query.displayTex}) = ${queryParts.isEmpty ? "0" : queryParts.join(" + ")} = \\mathbf{$queryCount}',
          ],
        ),
    ];

    final String hTex =
        '\\textbf{Missing Frequency (Given Total): } ${fmt(coeffSum)}$varName + ${fmt(constSum)} = ${fmt(totalN)}';
    return FreqTableResult(
      tableMode: 2,
      ruleRecallTitle: 'WAEC Missing-Frequency Recipe: Sum All Frequencies = Total N!',
      ruleRecallBody:
      'Combine all constant frequencies and all **\$$varName\$**-terms carefully, solve the linear equation for **\$$varName\$**, and substitute back before answering follow-up questions!',
      isGrouped: false,
      showTallies: false,
      tableRows: rows,
      totalFrequency: runningCum,
      sumFx: sumFx,
      finalAnswersLaTeX: {
        'Solved Value ($varName)': '\\mathbf{$varName = ${fmt(solvedVal)}}',
        'Verified Total (Σf)': '\\mathbf{$runningCum}',
        if (query != null) 'Query (${query.displayTex})': '\\mathbf{$queryCount}',
        'Mean (x̄)': fmt(mean),
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '$varName = \\mathbf{${fmt(solvedVal)}}${query != null ? ", \\qquad \\text{Count}(${query.displayTex}) = \\mathbf{$queryCount}" : ""}',
      ]),
      steps: steps,
      canvasData: FreqTableCanvasData(
        totalSteps: steps.length,
        visualKind: FreqTableVisualKind.algebraicMissing,
        dataLabel: dataLabel,
        isGrouped: false,
        rows: rows,
        totalFrequency: runningCum,
        sumFx: sumFx,
        meanVal: mean,
        queryLegendText: query != null ? '${query.displayTex} → $queryCount' : '',
        unknownHighlightSteps: const [2],
        queryHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '$varName = \\mathbf{${fmt(solvedVal)}}${query != null ? " \\; | \\; \\text{Query: } \\mathbf{$queryCount}" : ""}',
        card1Title: 'Solved $varName',
        card1LaTeX: '\\mathbf{${fmt(solvedVal)}}',
        card2Title: 'Total Σf',
        card2LaTeX: '\\mathbf{$runningCum}',
        card3Title: query != null ? 'Query Count' : 'Mean x̄',
        card3LaTeX: query != null ? '\\mathbf{$queryCount}' : fmt(mean),
        bottomSummaryLaTeX:
        '$varName = \\mathbf{${fmt(solvedVal)}}${query != null ? " \\quad | \\quad \\text{Count}(${query.displayTex}) = \\mathbf{$queryCount}" : ""}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: ALGEBRAIC MISSING-FREQUENCY SOLVER GIVEN MEAN x̄ (Ex. 19.2 #10 WAEC)
  // ===========================================================================
  static FreqTableResult _solveMissingFreqGivenMean({
    required String dataLabel,
    required String pairsRaw,
    required String meanRaw,
    required String queryRaw,
    String typoNote = '',
  }) {
    final entries = _parsePairEntries(pairsRaw);
    final double targetMean = _parseNumber(meanRaw, 'Given Mean x̄');

    double fConst = 0.0;
    double fVar = 0.0;
    double fxConst = 0.0;
    double fxVar = 0.0;
    String varName = 'k';

    for (final e in entries) {
      fConst += e.constFreq;
      fVar += e.varCoeff;
      fxConst += e.constFreq * e.score;
      fxVar += e.varCoeff * e.score;
      if (e.varName.isNotEmpty) varName = e.varName;
    }

    if (fVar.abs() < 1e-9) {
      throw const FormatException(
        'Please include an unknown frequency variable (e.g. "5:k") in one of the Score:Frequency pairs.',
      );
    }

    // (fxConst + fxVar * k) / (fConst + fVar * k) = targetMean
    // => (fxVar - targetMean * fVar) * k = targetMean * fConst - fxConst
    final double denom = fxVar - targetMean * fVar;
    final double numer = targetMean * fConst - fxConst;
    if (denom.abs() < 1e-9) {
      throw const FormatException(
        'The unknown variable cancels out because its score equals the target mean — k cannot be uniquely determined!',
      );
    }
    final double solvedK = numer / denom;
    if (solvedK < 0) {
      throw FormatException(
        'Solving the mean equation gives a negative frequency $varName = ${fmt(solvedK)}. Please verify the given Mean x̄.',
      );
    }

    final query = _parseQuery(queryRaw);
    final List<FreqTableRowData> rows = [];
    final List<({double score, int freq})> sortedPairs = [];
    int runningCum = 0;
    double sumFx = 0.0;
    int maxF = 0;
    int queryCount = 0;

    final List<int> freqs = entries
        .map((e) => (e.constFreq + e.varCoeff * solvedK).round())
        .toList();
    for (final f in freqs) {
      if (f > maxF) maxF = f;
    }

    for (int i = 0; i < entries.length; i++) {
      final e = entries[i];
      final int f = freqs[i];
      runningCum += f;
      final double fx = f * e.score;
      sumFx += fx;
      final bool matched =
          query != null && _matchesQuery(e.score, query.op, query.threshold);
      if (matched) queryCount += f;

      sortedPairs.add((score: e.score, freq: f));
      rows.add(FreqTableRowData(
        label: fmt(e.score),
        midpoint: e.score,
        frequency: f,
        rawFreqExpr: e.varCoeff.abs() > 1e-9 ? '${e.rawExpr} = $f' : '$f',
        cumulativeFreq: runningCum,
        fxProduct: fx,
        isModal: f == maxF,
        isSolvedUnknown: e.varCoeff.abs() > 1e-9,
        isQueryMatch: matched,
      ));
    }

    sortedPairs.sort((a, b) => a.score.compareTo(b.score));
    final medInfo = _computeUngroupedMedian(sortedPairs, runningCum);

    String probTex = '';
    if (query != null) {
      final int g = _gcd(queryCount, runningCum);
      probTex = queryCount == 0
          ? '0'
          : (g > 1
          ? '\\frac{$queryCount}{$runningCum} = \\frac{${queryCount ~/ g}}{${runningCum ~/ g}}'
          : '\\frac{$queryCount}{$runningCum}');
    }

    final List<FreqTableStep> steps = [
      FreqTableStep(
        stepNumber: 1,
        ruleUsed: 'Express Both Σf and Σfx in Terms of Unknown $varName',
        title: 'Step 1: Sum Frequencies (\$\\sum f = ${fmt(fConst)} + ${fmt(fVar)}$varName\$) & Sum Products (\$\\sum fx = ${fmt(fxConst)} + ${fmt(fxVar)}$varName\$)!',
        description:
        '• **Total Frequency:** **\$\\sum f = ${fmt(fConst)} + ${fmt(fVar)}$varName\$**.\n'
            '• **Sum of \$f \\times x\$:** **\$\\sum fx = ${fmt(fxConst)} + ${fmt(fxVar)}$varName\$**.',
        mathLinesLaTeX: [
          '\\sum f = ${fmt(fConst)} + ${fmt(fVar)}$varName, \\qquad \\sum fx = ${fmt(fxConst)} + ${fmt(fxVar)}$varName',
        ],
        isRuleRecall: true,
      ),
      FreqTableStep(
        stepNumber: 2,
        ruleUsed: 'Substitute Into Mean Formula (Σfx ÷ Σf = x̄) & Cross-Multiply!',
        title: 'Step 2: Cross-Multiply \$\\frac{${fmt(fxConst)} + ${fmt(fxVar)}$varName}{${fmt(fConst)} + ${fmt(fVar)}$varName} = ${fmt(targetMean)}\$ → **\$$varName = ${fmt(solvedK)}\$**!',
        description:
        '• Cross-multiply cleanly:\n'
            '  – **\$${fmt(fxConst)} + ${fmt(fxVar)}$varName = ${fmt(targetMean)}(${fmt(fConst)} + ${fmt(fVar)}$varName) = ${fmt(targetMean * fConst)} + ${fmt(targetMean * fVar)}$varName\$**.\n'
            '• Collect like terms: **\$${fmt(denom)}$varName = ${fmt(numer)} \\implies $varName = \\frac{${fmt(numer)}}{${fmt(denom)}} = \\mathbf{${fmt(solvedK)}}\$** ✓!',
        mathLinesLaTeX: [
          '${fmt(fxConst)} + ${fmt(fxVar)}$varName = ${fmt(targetMean * fConst)} + ${fmt(targetMean * fVar)}$varName',
          '$varName = \\frac{${fmt(numer)}}{${fmt(denom)}} = \\mathbf{${fmt(solvedK)}}',
        ],
      ),
      FreqTableStep(
        stepNumber: 3,
        ruleUsed: 'Use Completed Table (Σf = $runningCum) for Median & Probability',
        title: query != null
            ? 'Step 3: Completed Total \$\\sum f = $runningCum\$ → Median = **\$${fmt(medInfo.median)}\$** & \$P(${query.displayTex}) = $probTex\$!'
            : 'Step 3: Completed Total \$\\sum f = $runningCum\$ → Median = **\$${fmt(medInfo.median)}\$**!',
        description:
        '• **Median:** ${medInfo.positionNote}.\n'
            '${query != null ? '• **Probability \$P(${query.displayTex})\$:** Count matching frequencies (**$queryCount**) divided by total **$runningCum** → **\$$probTex\$** ✓!' : ''}',
        mathLinesLaTeX: [
          '\\text{Median} = \\mathbf{${fmt(medInfo.median)}}${query != null ? ", \\qquad P(${query.displayTex}) = \\mathbf{$probTex}" : ""}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Missing Frequency (Given Mean } \\bar{x} = ${fmt(targetMean)}\\textbf{): } $varName = \\mathbf{${fmt(solvedK)}}';
    return FreqTableResult(
      tableMode: 3,
      ruleRecallTitle: 'WAEC Missing-k Mean Formula: Cross-Multiply (Σfx) / (Σf) = x̄!',
      ruleRecallBody:
      'Never forget that the unknown frequency **\$$varName\$** appears in **BOTH** the numerator (**\$\\sum fx\$**) AND the denominator (**\$\\sum f\$**)!',
      typoNotice: typoNote,
      isGrouped: false,
      showTallies: false,
      tableRows: rows,
      totalFrequency: runningCum,
      sumFx: sumFx,
      finalAnswersLaTeX: {
        'Solved Value ($varName)': '\\mathbf{$varName = ${fmt(solvedK)}}',
        'Total Frequency (Σf)': '\\mathbf{$runningCum}',
        'Median': '\\mathbf{${fmt(medInfo.median)}}',
        if (query != null) 'P(${query.displayTex})': '\\mathbf{$probTex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '$varName = \\mathbf{${fmt(solvedK)}}, \\quad \\text{Median} = \\mathbf{${fmt(medInfo.median)}}${query != null ? ", \\quad P(${query.displayTex}) = \\mathbf{$probTex}" : ""}',
      ]),
      steps: steps,
      canvasData: FreqTableCanvasData(
        totalSteps: steps.length,
        visualKind: FreqTableVisualKind.algebraicMissing,
        dataLabel: dataLabel,
        isGrouped: false,
        rows: rows,
        totalFrequency: runningCum,
        sumFx: sumFx,
        meanVal: targetMean,
        queryLegendText: query != null ? 'P(${query.displayTex}) = $queryCount/$runningCum' : '',
        unknownHighlightSteps: const [2],
        queryHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '$varName = \\mathbf{${fmt(solvedK)}} \\; | \\; \\text{Median} = \\mathbf{${fmt(medInfo.median)}}${query != null ? " \\; | \\; P = $probTex" : ""}',
        card1Title: 'Solved $varName',
        card1LaTeX: '\\mathbf{${fmt(solvedK)}}',
        card2Title: 'Median',
        card2LaTeX: '\\mathbf{${fmt(medInfo.median)}}',
        card3Title: query != null ? 'Probability' : 'Total Σf',
        card3LaTeX: query != null ? '\\mathbf{$probTex}' : '\\mathbf{$runningCum}',
        bottomSummaryLaTeX:
        '$varName = \\mathbf{${fmt(solvedK)}}, \\quad \\text{Median} = \\mathbf{${fmt(medInfo.median)}}${query != null ? ", \\quad P(${query.displayTex}) = \\mathbf{$probTex}" : ""}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: FREQUENCY TABLE ANALYTICS CALCULATOR (Ex. 19.2 #6–#8 JAMB/WAEC)
  // ===========================================================================
  static FreqTableResult _solveTableAnalytics({
    required String dataLabel,
    required String pairsRaw,
    required String passMarkRaw,
  }) {
    final entries = _parsePairEntries(pairsRaw);
    for (final e in entries) {
      if (e.varCoeff.abs() > 1e-9) {
        throw const FormatException(
          'Found an algebraic variable in Analytics Mode. Switch to Mode 2 (Missing x) or Mode 3 (Missing k) to solve for unknowns!',
        );
      }
    }

    final double? passMark = passMarkRaw.trim().isEmpty
        ? null
        : _parseNumber(passMarkRaw, 'Pass Mark');

    final List<FreqTableRowData> rows = [];
    final List<({double score, int freq})> sortedPairs = [];
    int runningCum = 0;
    double sumFx = 0.0;
    int maxF = 0;
    int passCount = 0;
    int failCount = 0;

    for (final e in entries) {
      final int f = e.constFreq.round();
      if (f > maxF) maxF = f;
    }

    final List<double> modes = [];
    for (final e in entries) {
      final int f = e.constFreq.round();
      runningCum += f;
      final double fx = f * e.score;
      sumFx += fx;
      final bool isModal = maxF > 0 && f == maxF;
      if (isModal) modes.add(e.score);

      bool isPassed = false;
      if (passMark != null) {
        if (e.score >= passMark - 1e-9) {
          passCount += f;
          isPassed = true;
        } else {
          failCount += f;
        }
      }

      sortedPairs.add((score: e.score, freq: f));
      rows.add(FreqTableRowData(
        label: fmt(e.score),
        midpoint: e.score,
        frequency: f,
        rawFreqExpr: '$f',
        cumulativeFreq: runningCum,
        fxProduct: fx,
        isModal: isModal,
        isQueryMatch: isPassed,
      ));
    }

    sortedPairs.sort((a, b) => a.score.compareTo(b.score));
    final double mean = sumFx / runningCum;
    final medInfo = _computeUngroupedMedian(sortedPairs, runningCum);
    final String modeTex = modes.map((m) => fmt(m)).join(', \\; ');

    final List<FreqTableStep> steps = [
      FreqTableStep(
        stepNumber: 1,
        ruleUsed: 'Sum Total Frequency (Σf) & Products (Σfx)',
        title: 'Step 1: Compute Total Frequency \$\\sum f = $runningCum\$ and Sum of Products \$\\sum fx = ${fmt(sumFx)}\$!',
        description:
        '• **Total Observations:** **\$\\sum f = ${rows.map((r) => "${r.frequency}").join(" + ")} = \\mathbf{$runningCum}\$**.\n'
            '• **Sum of \$f \\times x\$:** **\$\\sum fx = ${rows.map((r) => fmt(r.fxProduct)).join(" + ")} = \\mathbf{${fmt(sumFx)}}\$**.',
        mathLinesLaTeX: [
          '\\sum f = \\mathbf{$runningCum}, \\qquad \\sum fx = \\mathbf{${fmt(sumFx)}}',
        ],
        isRuleRecall: true,
      ),
      FreqTableStep(
        stepNumber: 2,
        ruleUsed: 'Mean (x̄ = Σfx ÷ Σf), Median & Mode',
        title: 'Step 2: Mean \$\\bar{x} = \\frac{${fmt(sumFx)}}{$runningCum} = ${fmt(mean)}\$, Median = **\$${fmt(medInfo.median)}\$**, Mode = **\$$modeTex\$**!',
        description:
        '• **Mean:** **\$\\bar{x} = \\frac{${fmt(sumFx)}}{$runningCum} = \\mathbf{${fmt(mean)}}\$**.\n'
            '• **Median:** ${medInfo.positionNote}.\n'
            '• **Mode:** **\$$modeTex\$** (highest frequency **\$f = $maxF\$**).',
        mathLinesLaTeX: [
          '\\bar{x} = \\frac{${fmt(sumFx)}}{$runningCum} = \\mathbf{${fmt(mean)}}, \\qquad \\text{Median} = \\mathbf{${fmt(medInfo.median)}}',
        ],
      ),
      if (passMark != null)
        FreqTableStep(
          stepNumber: 3,
          ruleUsed: 'Pass vs. Fail Breakdown (Pass Mark = ${fmt(passMark)})',
          title: 'Step 3: Passed (\$x \\ge ${fmt(passMark)}\$) = **$passCount** (${fmt((passCount * 100.0) / runningCum)}%) • Failed (\$x < ${fmt(passMark)}\$) = **$failCount** (${fmt((failCount * 100.0) / runningCum)}%)!',
          description:
          '• **Students Who Passed (Green Bars, \$x \\ge ${fmt(passMark)}\$):** **$passCount** out of **$runningCum** (**\$${fmt((passCount * 100.0) / runningCum)}\\%\$**).\n'
              '• **Students Who Failed (\$x < ${fmt(passMark)}\$):** **$failCount** out of **$runningCum** (**\$${fmt((failCount * 100.0) / runningCum)}\\%\$**) ✓!',
          mathLinesLaTeX: [
            '\\text{Passed } (\\ge ${fmt(passMark)}) = \\mathbf{$passCount}, \\qquad \\text{Failed } (< ${fmt(passMark)}) = \\mathbf{$failCount}',
          ],
        ),
    ];

    final String hTex =
        '\\textbf{Frequency Table Analytics: } \\sum f = $runningCum, \\; \\bar{x} = \\mathbf{${fmt(mean)}}';
    return FreqTableResult(
      tableMode: 4,
      ruleRecallTitle: 'Frequency Table Analytics: Mean = Σfx ÷ Σf • Pass (≥ p) vs. Fail (< p)',
      ruleRecallBody:
      'Multiply each score by its frequency (**\$fx\$**) before dividing by total frequency **\$\\sum f\$**. Remember: failing a pass mark **\$p\$** means scoring **strictly less than \$p\$** (**\$x < p\$**)!',
      isGrouped: false,
      showTallies: false,
      tableRows: rows,
      totalFrequency: runningCum,
      sumFx: sumFx,
      finalAnswersLaTeX: {
        'Total Frequency (Σf)': '\\mathbf{$runningCum}',
        'Mean (x̄)': '\\mathbf{${fmt(mean)}}',
        'Median': '\\mathbf{${fmt(medInfo.median)}}',
        'Mode': '\\mathbf{$modeTex}',
        if (passMark != null)
          'Failed (< ${fmt(passMark)})': '\\mathbf{$failCount}',
        if (passMark != null)
          'Passed (≥ ${fmt(passMark)})': '\\mathbf{$passCount}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\sum f = $runningCum, \\quad \\bar{x} = \\mathbf{${fmt(mean)}}, \\quad \\text{Median} = ${fmt(medInfo.median)}${passMark != null ? ", \\quad \\text{Failed} = \\mathbf{$failCount}" : ""}',
      ]),
      steps: steps,
      canvasData: FreqTableCanvasData(
        totalSteps: steps.length,
        visualKind: passMark != null
            ? FreqTableVisualKind.thresholdAnalytics
            : FreqTableVisualKind.ungroupedOverview,
        dataLabel: dataLabel,
        isGrouped: false,
        rows: rows,
        totalFrequency: runningCum,
        sumFx: sumFx,
        meanVal: mean,
        queryLegendText: passMark != null
            ? 'Green = Passed (≥ ${fmt(passMark)}): $passCount | Grey = Failed: $failCount'
            : '',
        modalHighlightSteps: const [2],
        queryHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\bar{x} = ${fmt(mean)} \\; | \\; \\text{Median} = ${fmt(medInfo.median)}${passMark != null ? " \\; | \\; \\text{Passed} = $passCount, \\; \\text{Failed} = $failCount" : ""}',
        card1Title: 'Total Σf',
        card1LaTeX: '\\mathbf{$runningCum}',
        card2Title: 'Mean x̄',
        card2LaTeX: '\\mathbf{${fmt(mean)}}',
        card3Title: passMark != null ? 'Failed (<${fmt(passMark)})' : 'Mode',
        card3LaTeX: passMark != null ? '\\mathbf{$failCount}' : '\\mathbf{$modeTex}',
        bottomSummaryLaTeX:
        '\\sum f = $runningCum, \\quad \\bar{x} = \\mathbf{${fmt(mean)}}${passMark != null ? ", \\quad \\text{Passed} = $passCount, \\; \\text{Failed} = $failCount" : ""}',
      ),
    );
  }
}