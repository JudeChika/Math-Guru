import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'statistics_intro_models.dart';

class StatisticsIntroLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC INTRODUCTION TO STATISTICS PRESETS (Zero page numbers!)
  // ===========================================================================
  static const List<StatIntroPreset> examPresets = [
    // Mode 0: Raw Data to Sorted Array Builder
    StatIntroPreset(
      chipLabel: "SS1 Shoe Sizes (40 Students) → Ascending Array",
      introMode: 0,
      variant: 0,
      dataLabel: 'Shoe Sizes',
      rawData:
      '6, 7, 7, 5, 4, 6, 8, 9, 10, 11, 5, 6, 6, 5, 7, 7, 8, 7, 9, 10, 7, 8, 9, 8, 6, 7, 8, 9, 7, 10, 10, 9, 8, 7, 6, 5, 5, 6, 7, 7',
    ),
    StatIntroPreset(
      chipLabel: "Math Test Marks (20 Students) → Both Orders",
      introMode: 0,
      variant: 2,
      dataLabel: 'Test Marks (out of 10)',
      rawData: '8, 9, 0, 5, 4, 3, 2, 1, 7, 4, 6, 4, 3, 3, 2, 8, 4, 6, 6, 5',
    ),
    StatIntroPreset(
      chipLabel: "30 Students Marks → Descending Array",
      introMode: 0,
      variant: 1,
      dataLabel: 'Marks (out of 10)',
      rawData:
      '4, 5, 7, 2, 3, 6, 5, 5, 8, 9, 5, 4, 2, 3, 7, 9, 8, 7, 7, 7, 3, 4, 5, 5, 2, 3, 6, 7, 7, 2',
    ),

    // Mode 1: Array Query & Threshold Filter Studio
    StatIntroPreset(
      chipLabel: "Query: How Many Scored At Least 5 (≥ 5)?",
      introMode: 1,
      variant: 0,
      dataLabel: 'Test Marks',
      rawData: '8, 9, 0, 5, 4, 3, 2, 1, 7, 4, 6, 4, 3, 3, 2, 8, 4, 6, 6, 5',
      k1: '5',
    ),
    StatIntroPreset(
      chipLabel: "Query: Shoe Sizes Between 6 and 8 (6 ≤ x ≤ 8)",
      introMode: 1,
      variant: 4,
      dataLabel: 'Shoe Sizes',
      rawData:
      '6, 7, 7, 5, 4, 6, 8, 9, 10, 11, 5, 6, 6, 5, 7, 7, 8, 7, 9, 10, 7, 8, 9, 8, 6, 7, 8, 9, 7, 10, 10, 9, 8, 7, 6, 5, 5, 6, 7, 7',
      k1: '6',
      k2: '8',
    ),
    StatIntroPreset(
      chipLabel: "Query: Scores Below Pass Mark (< 5)",
      introMode: 1,
      variant: 3,
      dataLabel: 'Test Marks',
      rawData:
      '4, 5, 7, 2, 3, 6, 5, 5, 8, 9, 5, 4, 2, 3, 7, 9, 8, 7, 7, 7, 3, 4, 5, 5, 2, 3, 6, 7, 7, 2',
      k1: '5',
    ),

    // Mode 2: Interactive Dot-Plot Visualizer
    StatIntroPreset(
      chipLabel: "Dot Plot: 30 Die Throws (Outcomes 1 to 6)",
      introMode: 2,
      dataLabel: 'Die Outcomes',
      rawData:
      '4, 1, 2, 3, 5, 5, 4, 6, 3, 3, 2, 3, 1, 4, 6, 2, 4, 3, 5, 6, 6, 4, 5, 2, 4, 1, 5, 2, 3, 4',
    ),
    StatIntroPreset(
      chipLabel: "Dot Plot: SS1 Ages (30 Students)",
      introMode: 2,
      dataLabel: 'Ages (Years)',
      rawData:
      '14, 15, 13, 16, 14, 15, 13, 14, 16, 14, 15, 13, 14, 13, 15, 14, 13, 12, 13, 14, 16, 17, 13, 14, 15, 15, 16, 13, 14, 15',
    ),

    // Mode 3: Data Types & Statistical Vocabulary Explorer
    StatIntroPreset(
      chipLabel: "Vocabulary Explorer: Raw Data, Array, Discrete & Continuous",
      introMode: 3,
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|%)');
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
      List<StatIntroStep> steps,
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

  /// Parses flexible comma-, space-, semicolon-, or newline-separated numeric data.
  static List<double> parseDataset(String raw) {
    final String cleaned = MathInputSanitizer.sanitize(raw)
        .replaceAll('−', '-')
        .trim();
    if (cleaned.isEmpty) {
      throw const FormatException(
        'Please enter a list of raw numbers separated by commas or spaces (e.g. 8, 9, 0, 5, 4, 3).',
      );
    }

    final List<String> tokens = cleaned
        .split(RegExp(r'[,;\s\n]+'))
        .where((t) => t.isNotEmpty)
        .toList();

    final List<double> values = [];
    for (final tok in tokens) {
      final double? v = double.tryParse(tok);
      if (v == null || !v.isFinite) {
        throw FormatException(
          '"$tok" is not a valid number. Separate observations with commas or spaces.',
        );
      }
      values.add(v);
    }

    if (values.length < 2) {
      throw const FormatException(
        'Please enter at least 2 numerical observations to form a statistical dataset.',
      );
    }
    if (values.length > 120) {
      throw const FormatException(
        'Please keep datasets to 120 observations or fewer for clean visual display.',
      );
    }
    return values;
  }

  static double _parseSingleNumber(String raw, String fieldName) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('−', '-')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a number for $fieldName.');
    }
    final double? v = double.tryParse(s);
    if (v == null || !v.isFinite) {
      throw FormatException('"$raw" is not a valid number for $fieldName.');
    }
    return v;
  }

  /// Groups sorted ascending values into distinct buckets and flags Mode, Min & Max.
  static ({
  List<StatValueBucket> buckets,
  List<double> modes,
  int maxFreq,
  }) _buildBuckets(List<double> sortedAsc) {
    final Map<double, int> counts = {};
    for (final v in sortedAsc) {
      counts[v] = (counts[v] ?? 0) + 1;
    }

    int maxF = 0;
    for (final c in counts.values) {
      if (c > maxF) maxF = c;
    }

    final double minV = sortedAsc.first;
    final double maxV = sortedAsc.last;
    final List<double> modes = [];
    final List<StatValueBucket> buckets = [];

    for (final entry in counts.entries) {
      final bool isMode = maxF > 1 && entry.value == maxF;
      if (isMode) modes.add(entry.key);
      buckets.add(StatValueBucket(
        value: entry.key,
        label: fmt(entry.key),
        count: entry.value,
        isMode: isMode,
        isMin: (entry.key - minV).abs() < 1e-9,
        isMax: (entry.key - maxV).abs() < 1e-9,
      ));
    }

    return (buckets: buckets, modes: modes, maxFreq: maxF);
  }

  /// Splits a long sorted list into clean LaTeX lines (max 10 items per line)
  /// so `Math.tex` lines remain readable and never feel cramped.
  static List<String> _arrayToLaTeXRows(List<double> vals, {int perRow = 10}) {
    final List<String> rows = [];
    for (int i = 0; i < vals.length; i += perRow) {
      final int end = math.min(i + perRow, vals.length);
      final String chunk = vals.sublist(i, end).map((v) => fmt(v)).join(', \\; ');
      rows.add(chunk);
    }
    return rows;
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static StatIntroResult solve({
    required int introMode,
    int variant = 0,
    String dataLabel = 'Values',
    String rawData = '',
    String k1Raw = '',
    String k2Raw = '',
  }) {
    try {
      final String cleanLabel =
      dataLabel.trim().isEmpty ? 'Values' : dataLabel.trim();

      switch (introMode) {
        case 0:
          return _solveArrayBuilder(
            variant: variant.clamp(0, 2),
            dataLabel: cleanLabel,
            rawData: rawData,
          );
        case 1:
          return _solveThresholdFilter(
            variant: variant.clamp(0, 5),
            dataLabel: cleanLabel,
            rawData: rawData,
            k1Raw: k1Raw,
            k2Raw: k2Raw,
          );
        case 2:
          return _solveDotPlotVisualizer(
            dataLabel: cleanLabel,
            rawData: rawData,
          );
        case 3:
          return _solveVocabExplorer();
        default:
          return StatIntroResult.error(
            introMode: introMode,
            message: 'Unknown Statistics Introduction mode.',
          );
      }
    } catch (e) {
      return StatIntroResult.error(
        introMode: introMode,
        message: e is FormatException
            ? e.message
            : 'Please check your raw data list and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: RAW DATA TO SORTED ARRAY BUILDER (Examples 1–2 & Ex. 19.1 #1a)
  // ===========================================================================
  static StatIntroResult _solveArrayBuilder({
    required int variant, // 0 = Ascending, 1 = Descending, 2 = Both Side-by-Side
    required String dataLabel,
    required String rawData,
  }) {
    final List<double> raw = parseDataset(rawData);
    final List<double> asc = List<double>.from(raw)..sort();
    final List<double> desc = asc.reversed.toList();
    final int n = raw.length;
    final double minV = asc.first;
    final double maxV = asc.last;
    final double range = maxV - minV;

    final bucketInfo = _buildBuckets(asc);
    final int distinctCount = bucketInfo.buckets.length;
    final String modeTex = bucketInfo.modes.isEmpty
        ? '\\text{No mode (all unique)}'
        : '${bucketInfo.modes.map((m) => fmt(m)).join(", \\; ")} \\; (${bucketInfo.maxFreq}\\text{ times})';

    final bool isDesc = variant == 1;
    final String orderName = variant == 0
        ? 'Ascending Order (Smallest → Largest)'
        : (variant == 1
        ? 'Descending Order (Largest → Smallest)'
        : 'Both Ascending & Descending Orders');

    final List<StatIntroStep> steps = [
      StatIntroStep(
        stepNumber: 1,
        ruleUsed: 'Count Total Raw Observations (N) Before Sorting',
        title: 'Step 1: Count Every Raw Observation Carefully → Total \$N = $n\$ $dataLabel!',
        description:
        '• **Raw Data** is numerical information exactly as collected, in unsorted order.\n'
            '• Always count total entries first (**\$N = \\mathbf{$n}\$**) so you can verify after sorting that **not a single number was dropped or duplicated**!',
        mathLinesLaTeX: [
          '\\text{Total Observations } N = \\mathbf{$n}',
        ],
        isRuleRecall: true,
      ),
      StatIntroStep(
        stepNumber: 2,
        ruleUsed: 'Scan Raw Data for Minimum, Maximum & Range (Max − Min)',
        title: 'Step 2: Locate Smallest Value (\$\\text{Min} = ${fmt(minV)}\$) & Largest Value (\$\\text{Max} = ${fmt(maxV)}\$) → Range = **\$${fmt(range)}\$**!',
        description:
        '• Scanning across all $n raw entries:\n'
            '  – **Smallest Value (Minimum):** **\$${fmt(minV)}\$** (highlighted in blue on the board).\n'
            '  – **Largest Value (Maximum):** **\$${fmt(maxV)}\$** (highlighted in crimson on the board).\n'
            '  – **Range (Spread):** **\$\\text{Max} - \\text{Min} = ${fmt(maxV)} - ${fmt(minV)} = \\mathbf{${fmt(range)}}\$**.',
        mathLinesLaTeX: [
          '\\text{Min} = \\mathbf{${fmt(minV)}}, \\qquad \\text{Max} = \\mathbf{${fmt(maxV)}}, \\qquad \\text{Range} = ${fmt(maxV)} - ${fmt(minV)} = \\mathbf{${fmt(range)}}',
        ],
      ),
      StatIntroStep(
        stepNumber: 3,
        ruleUsed: 'Organise Into a Clean Sorted Array ($orderName)',
        title: 'Step 3: Arrange All $n Values in $orderName (Keeping Every Repeated Value!)',
        description:
        '• **Exam Guardrail:** Never drop repeated numbers when writing an array! If **\$7\$** appears 10 times in raw data, write **\$7\$** all 10 times in the array.\n'
            '• Verify the final count: our sorted array still contains exactly **\$$n\$** entries across **$distinctCount** distinct values ✓!',
        mathLinesLaTeX: variant == 2
            ? [
          '\\textbf{Ascending (Smallest } \\to \\textbf{ Largest):}',
          ..._arrayToLaTeXRows(asc),
          '\\textbf{Descending (Largest } \\to \\textbf{ Smallest):}',
          ..._arrayToLaTeXRows(desc),
        ]
            : [
          isDesc
              ? '\\textbf{Descending Array (Largest } \\to \\textbf{ Smallest):}'
              : '\\textbf{Ascending Array (Smallest } \\to \\textbf{ Largest):}',
          ..._arrayToLaTeXRows(isDesc ? desc : asc),
        ],
      ),
      StatIntroStep(
        stepNumber: 4,
        ruleUsed: 'Instant Insights Revealed by the Sorted Array',
        title: 'Step 4: Read Distinct Values ($distinctCount) & Most Frequent Value Directly From the Grouped Array!',
        description:
        '• Because identical values now sit side-by-side in colour bands, you can immediately spot:\n'
            '  – **Distinct Values Count:** **$distinctCount** unique values.\n'
            '  – **Most Frequent Value (Mode):** **\$$modeTex\$** ✓!',
        mathLinesLaTeX: [
          '\\text{Distinct Values} = \\mathbf{$distinctCount}, \\qquad \\text{Mode} = \\mathbf{$modeTex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Raw Data to Array: } N = $n \\; \\text{${_escTexText(dataLabel)}}';
    return StatIntroResult(
      introMode: 0,
      ruleRecallTitle: 'Raw Data vs. Sorted Array (And the #1 Exam Mistake to Avoid!)',
      ruleRecallBody:
      '**Raw data** is unorganised. Arranging it in **ascending** (smallest → largest) or **descending** (largest → smallest) order creates an **array** — ALWAYS keep every repeated value and verify the final count equals **\$N\$**!',
      finalAnswersLaTeX: {
        'Total Count (N)': '\\mathbf{$n}',
        'Minimum & Maximum': '\\text{Min} = ${fmt(minV)}, \\; \\text{Max} = ${fmt(maxV)}',
        'Range (Max − Min)': '\\mathbf{${fmt(range)}}',
        'Most Frequent (Mode)': '\\mathbf{$modeTex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'N = $n, \\quad \\text{Min} = ${fmt(minV)}, \\quad \\text{Max} = ${fmt(maxV)}, \\quad \\text{Range} = \\mathbf{${fmt(range)}}',
      ]),
      steps: steps,
      canvasData: StatIntroCanvasData(
        totalSteps: steps.length,
        visualKind: StatIntroVisualKind.arrayBoard,
        dataLabel: dataLabel,
        rawValues: raw,
        sortedValues: isDesc ? desc : asc,
        isDescendingDisplay: isDesc,
        minVal: minV,
        maxVal: maxV,
        rangeVal: range,
        buckets: bucketInfo.buckets,
        rawHighlightSteps: const [1],
        extremesHighlightSteps: const [2],
        sortedHighlightSteps: const [3, 4],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Min} = ${fmt(minV)} \\; | \\; \\text{Max} = ${fmt(maxV)} \\; | \\; \\text{Range} = ${fmt(range)} \\; | \\; \\text{Order: } \\text{${isDesc ? "Descending" : "Ascending"}}',
        card1Title: 'Total Count N',
        card1LaTeX: '\\mathbf{$n}',
        card2Title: 'Range (Max−Min)',
        card2LaTeX: '\\mathbf{${fmt(range)}}',
        card3Title: 'Distinct Values',
        card3LaTeX: '\\mathbf{$distinctCount}',
        bottomSummaryLaTeX:
        '\\text{Verified Array Count} = $n \\; \\checkmark \\quad | \\quad \\text{Min} = ${fmt(minV)}, \\; \\text{Max} = ${fmt(maxV)}, \\; \\text{Range} = ${fmt(range)}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: ARRAY QUERY & THRESHOLD FILTER STUDIO
  // ===========================================================================
  static StatIntroResult _solveThresholdFilter({
    required int variant, // 0: >= k, 1: > k, 2: <= k, 3: < k, 4: a <= x <= b, 5: == k
    required String dataLabel,
    required String rawData,
    required String k1Raw,
    required String k2Raw,
  }) {
    final List<double> raw = parseDataset(rawData);
    final List<double> asc = List<double>.from(raw)..sort();
    final int n = asc.length;
    final double minV = asc.first;
    final double maxV = asc.last;

    final double k1 = _parseSingleNumber(k1Raw, variant == 4 ? 'Lower Bound a' : 'Threshold k');
    double k2 = k1;
    if (variant == 4) {
      k2 = _parseSingleNumber(k2Raw, 'Upper Bound b');
      if (k2 < k1) {
        throw const FormatException('Upper bound b must be greater than or equal to lower bound a.');
      }
    }

    final Set<int> matchedIdx = {};
    final List<double> matchedVals = [];
    for (int i = 0; i < asc.length; i++) {
      final double v = asc[i];
      bool ok = false;
      switch (variant) {
        case 0:
          ok = v >= k1 - 1e-9;
          break;
        case 1:
          ok = v > k1 + 1e-9;
          break;
        case 2:
          ok = v <= k1 + 1e-9;
          break;
        case 3:
          ok = v < k1 - 1e-9;
          break;
        case 4:
          ok = v >= k1 - 1e-9 && v <= k2 + 1e-9;
          break;
        default:
          ok = (v - k1).abs() < 1e-9;
          break;
      }
      if (ok) {
        matchedIdx.add(i);
        matchedVals.add(v);
      }
    }

    final int mCount = matchedVals.length;
    final int g = _gcd(mCount, n);
    final String fracTex = mCount == 0
        ? '0'
        : (mCount == n
        ? '1'
        : (g > 1
        ? '\\frac{$mCount}{$n} = \\frac{${mCount ~/ g}}{${n ~/ g}}'
        : '\\frac{$mCount}{$n}'));
    final double pct = (mCount * 100.0) / n;

    late String condTex;
    late String condPlain;
    switch (variant) {
      case 0:
        condTex = 'x \\ge ${fmt(k1)}';
        condPlain = 'At least ${fmt(k1)} (≥ ${fmt(k1)})';
        break;
      case 1:
        condTex = 'x > ${fmt(k1)}';
        condPlain = 'Strictly greater than ${fmt(k1)} (> ${fmt(k1)})';
        break;
      case 2:
        condTex = 'x \\le ${fmt(k1)}';
        condPlain = 'At most ${fmt(k1)} (≤ ${fmt(k1)})';
        break;
      case 3:
        condTex = 'x < ${fmt(k1)}';
        condPlain = 'Strictly less than ${fmt(k1)} (< ${fmt(k1)})';
        break;
      case 4:
        condTex = '${fmt(k1)} \\le x \\le ${fmt(k2)}';
        condPlain = 'Between ${fmt(k1)} and ${fmt(k2)} inclusive';
        break;
      default:
        condTex = 'x = ${fmt(k1)}';
        condPlain = 'Exactly equal to ${fmt(k1)}';
        break;
    }

    final List<StatIntroStep> steps = [
      StatIntroStep(
        stepNumber: 1,
        ruleUsed: 'Sort Raw Data Into an Ascending Array First',
        title: 'Step 1: Sort All \$N = $n\$ Observations in Ascending Order So Matching Values Group Together!',
        description:
        '• Sorting places every observation satisfying **\$$condTex\$** into one single contiguous block — making counting error-free!',
        mathLinesLaTeX: [
          '\\textbf{Sorted Array } (N = $n):',
          ..._arrayToLaTeXRows(asc),
        ],
        isRuleRecall: true,
      ),
      StatIntroStep(
        stepNumber: 2,
        ruleUsed: 'Spotlight & Count Matching Entries ($condPlain)',
        title: 'Step 2: Count All Green Highlighted Tiles Satisfying \$$condTex\$ → **\$$mCount\$** out of **\$$n\$**!',
        description: mCount == 0
            ? '• Zero observations satisfy **\$$condTex\$**.'
            : '• **Matching Values ($mCount tiles glowing emerald green on the board):**\n'
            '  – **\$${matchedVals.map((v) => fmt(v)).join(", \\; ")}\$**.',
        mathLinesLaTeX: [
          '\\text{Count satisfying } ($condTex) = \\mathbf{$mCount} \\text{ out of } $n',
        ],
      ),
      StatIntroStep(
        stepNumber: 3,
        ruleUsed: 'Convert Count to Reduced Fraction & Percentage',
        title: 'Step 3: Express as Fraction (\$$fracTex\$) and Percentage (\$\\frac{$mCount}{$n} \\times 100\\% = ${fmt(pct)}\\%\$)!',
        description:
        '• **Fraction:** **\$$fracTex\$**.\n'
            '• **Percentage:** **\$\\frac{$mCount}{$n} \\times 100\\% = \\mathbf{${fmt(pct)}\\%}\$** ✓!',
        mathLinesLaTeX: [
          '\\text{Fraction} = $fracTex, \\qquad \\text{Percentage} = \\frac{$mCount}{$n} \\times 100\\% = \\mathbf{${fmt(pct)}\\%}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Array Query: } $condTex \\; (\\text{${_escTexText(dataLabel)}}, \\; N = $n)';
    return StatIntroResult(
      introMode: 1,
      ruleRecallTitle: 'Why Sorting Makes Threshold Counting Instant & Error-Free!',
      ruleRecallBody:
      'Watch wording carefully in WAEC exams: **"at least \$k\$"** means **\$x \\ge k\$** (includes \$k\$!), **"at most \$k\$"** means **\$x \\le k\$** (includes \$k\$!), while **"below / less than \$k\$"** means **\$x < k\$** (excludes \$k\$!).',
      finalAnswersLaTeX: {
        'Condition': condTex,
        'Matching Count': '\\mathbf{$mCount} \\; \\text{out of } $n',
        'Reduced Fraction': '\\mathbf{$fracTex}',
        'Percentage': '\\mathbf{${fmt(pct)}\\%}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{Count} = \\mathbf{$mCount}, \\qquad \\text{Fraction} = $fracTex, \\qquad \\text{Percentage} = \\mathbf{${fmt(pct)}\\%}',
      ]),
      steps: steps,
      canvasData: StatIntroCanvasData(
        totalSteps: steps.length,
        visualKind: StatIntroVisualKind.filterArrayBoard,
        dataLabel: dataLabel,
        rawValues: raw,
        sortedValues: asc,
        minVal: minV,
        maxVal: maxV,
        rangeVal: maxV - minV,
        matchedSortedIndices: matchedIdx,
        filterBadgeText: '$condPlain → $mCount / $n (${fmt(pct)}%)',
        sortedHighlightSteps: const [2, 3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Matched: } \\mathbf{$mCount / $n} \\quad | \\quad \\mathbf{${fmt(pct)}\\%}',
        card1Title: 'Matching Count',
        card1LaTeX: '\\mathbf{$mCount}',
        card2Title: 'Fraction',
        card2LaTeX: fracTex,
        card3Title: 'Percentage',
        card3LaTeX: '\\mathbf{${fmt(pct)}\\%}',
        bottomSummaryLaTeX:
        '\\text{Query } ($condTex): \\; \\mathbf{$mCount} \\text{ of } $n \\; ($fracTex = \\mathbf{${fmt(pct)}\\%})',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: INTERACTIVE DOT-PLOT VISUALIZER (Bridge to Frequency Tables!)
  // ===========================================================================
  static StatIntroResult _solveDotPlotVisualizer({
    required String dataLabel,
    required String rawData,
  }) {
    final List<double> raw = parseDataset(rawData);
    final List<double> asc = List<double>.from(raw)..sort();
    final int n = asc.length;
    final double minV = asc.first;
    final double maxV = asc.last;
    final double range = maxV - minV;

    final bucketInfo = _buildBuckets(asc);
    final String modeTex = bucketInfo.modes.isEmpty
        ? '\\text{No mode}'
        : '${bucketInfo.modes.map((m) => fmt(m)).join(", \\; ")} \\; (${bucketInfo.maxFreq}\\text{ dots})';

    final String bucketBreakdown = bucketInfo.buckets
        .map((b) => '**\$${b.label}\$** → **${b.count}**')
        .join(',  ');

    final List<StatIntroStep> steps = [
      StatIntroStep(
        stepNumber: 1,
        ruleUsed: 'Sort Array & Group Identical Observations',
        title: 'Step 1: Sort All \$N = $n\$ Observations and Count Dots for Each Distinct Value!',
        description:
        '• **Counts per distinct value:** $bucketBreakdown.\n'
            '• Check sum of all dots: **\$${bucketInfo.buckets.map((b) => "${b.count}").join(" + ")} = \\mathbf{$n}\$** ✓!',
        mathLinesLaTeX: [
          '\\sum(\\text{dots}) = ${bucketInfo.buckets.map((b) => "${b.count}").join(" + ")} = \\mathbf{$n}',
        ],
        isRuleRecall: true,
      ),
      StatIntroStep(
        stepNumber: 2,
        ruleUsed: 'Stack One Dot Per Observation Above the Number Line',
        title: 'Step 2: Plot Each Dot Vertically — Tallest Column Immediately Reveals the Mode (**\$$modeTex\$**)!',
        description:
        '• A **Dot Plot** is the visual bridge between a **sorted array** and a **frequency table / bar chart**:\n'
            '  – Every dot equals **1 raw observation**.\n'
            '  – The **height of each column** equals its **frequency \$f\$**!\n'
            '  – The glowing orange column(s) show the **Mode**: **\$$modeTex\$** ✓!',
        mathLinesLaTeX: [
          '\\text{Range} = ${fmt(maxV)} - ${fmt(minV)} = \\mathbf{${fmt(range)}}, \\qquad \\text{Mode} = \\mathbf{$modeTex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Dot Plot Visualizer: } N = $n \\; \\text{${_escTexText(dataLabel)}}';
    return StatIntroResult(
      introMode: 2,
      ruleRecallTitle: 'Dot Plot = Visual Bridge From Sorted Array to Frequency Table!',
      ruleRecallBody:
      'Stacking one dot per observation above its value on a number line shows **shape, spread (range), clusters, and the mode (tallest stack)** at a single glance!',
      finalAnswersLaTeX: {
        'Total Dots (N)': '\\mathbf{$n}',
        'Distinct Columns': '${bucketInfo.buckets.length}',
        'Tallest Stack (Mode)': '\\mathbf{$modeTex}',
        'Range (Max − Min)': '\\mathbf{${fmt(range)}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'N = $n, \\quad \\text{Range} = ${fmt(range)}, \\quad \\text{Mode} = \\mathbf{$modeTex}',
      ]),
      steps: steps,
      canvasData: StatIntroCanvasData(
        totalSteps: steps.length,
        visualKind: StatIntroVisualKind.dotPlotBoard,
        dataLabel: dataLabel,
        rawValues: raw,
        sortedValues: asc,
        minVal: minV,
        maxVal: maxV,
        rangeVal: range,
        buckets: bucketInfo.buckets,
        sortedHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Total Dots} = $n \\; | \\; \\text{Mode} = $modeTex \\; | \\; \\text{Range} = ${fmt(range)}',
        card1Title: 'Total Dots N',
        card1LaTeX: '\\mathbf{$n}',
        card2Title: 'Mode (Tallest)',
        card2LaTeX: '\\mathbf{$modeTex}',
        card3Title: 'Range',
        card3LaTeX: '\\mathbf{${fmt(range)}}',
        bottomSummaryLaTeX:
        '\\text{Dot Plot Verified: } \\sum(\\text{dots}) = $n, \\quad \\text{Mode} = $modeTex',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: DATA TYPES & STATISTICAL VOCABULARY EXPLORER
  // ===========================================================================
  static StatIntroResult _solveVocabExplorer() {
    const List<StatVocabRow> rows = [
      StatVocabRow(
        term: 'Raw Data',
        definition: 'Numerical information exactly as collected before any sorting or grouping.',
        classroomExample: '40 SS1 shoe sizes written in roll-call order (6, 7, 7, 5, 4, ...)',
        sampleData: '6, 7, 7, 5, 4, 6, 8, 9, 10, 11, 5, 6, 6, 5, 7, 7, 8, 7, 9, 10',
        targetMode: 0,
      ),
      StatVocabRow(
        term: 'Array',
        definition: 'Raw data arranged neatly in ascending (smallest → largest) or descending order.',
        classroomExample: '20 math marks sorted: 0, 1, 2, 2, 3, 3, 3, 4, 4, 4, 4, 5, 5, 6, 6, 6, 7, 8, 8, 9',
        sampleData: '8, 9, 0, 5, 4, 3, 2, 1, 7, 4, 6, 4, 3, 3, 2, 8, 4, 6, 6, 5',
        targetMode: 0,
      ),
      StatVocabRow(
        term: 'Discrete Data',
        definition: 'Countable numerical values that take exact separate values (often whole numbers).',
        classroomExample: 'Number of children per family (0, 1, 2, 3, ...), die outcomes (1–6), goals scored',
        sampleData: '4, 1, 2, 3, 5, 5, 4, 6, 3, 3, 2, 3, 1, 4, 6, 2, 4, 3, 5, 6',
        targetMode: 2,
      ),
      StatVocabRow(
        term: 'Continuous Data',
        definition: 'Measured numerical values that can take ANY value within a range (decimals allowed).',
        classroomExample: 'Lengths of iron rods (45.2 cm), students\' heights (164.5 cm), weights (58.4 kg)',
        sampleData: '45.2, 55.0, 64.5, 60.1, 61.8, 68.3, 59.0, 54.4, 64.0, 50.5',
        targetMode: 0,
      ),
      StatVocabRow(
        term: 'Qualitative Data',
        definition: 'Non-numerical categories or labels describing qualities (counted by frequency).',
        classroomExample: 'Favourite colours (White, Red, Blue, Green, Yellow), Driver classes (A, B, C, D)',
        sampleData: '2, 7, 6, 7, 8',
        targetMode: 2,
      ),
      StatVocabRow(
        term: 'Range',
        definition: 'Measure of total spread: Largest observation minus Smallest observation (Max − Min).',
        classroomExample: 'Marks from 0 to 9 have Range = 9 − 0 = 9',
        sampleData: '8, 9, 0, 5, 4, 3, 2, 1, 7, 4, 6, 4, 3, 3, 2, 8, 4, 6, 6, 5',
        targetMode: 0,
      ),
    ];

    final StatIntroResult spotlight = _solveArrayBuilder(
      variant: 0,
      dataLabel: 'Math Test Marks',
      rawData: '8, 9, 0, 5, 4, 3, 2, 1, 7, 4, 6, 4, 3, 3, 2, 8, 4, 6, 6, 5',
    );

    return StatIntroResult(
      introMode: 3,
      ruleRecallTitle: 'Core SS1 Statistics Vocabulary — Tap Any Term Below to Launch Live Demo!',
      ruleRecallBody:
      'Understanding **Raw Data vs. Array** and **Discrete vs. Continuous** is essential before constructing frequency tables and histograms!',
      vocabRows: rows,
      finalAnswersLaTeX: spotlight.finalAnswersLaTeX,
      workingsLaTeX: spotlight.workingsLaTeX,
      steps: spotlight.steps,
      canvasData: spotlight.canvasData,
    );
  }
}