import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'pie_chart_models.dart';

class PieChartLogic {
  // ===========================================================================
  // CURATED SS1, WAEC & JAMB PIE CHART PRESETS (Zero textbook page numbers!)
  // ===========================================================================
  static const List<PieChartPreset> examPresets = [
    // Mode 0: Frequency-to-Pie-Chart Builder
    PieChartPreset(
      chipLabel: "Exam Grades (A–E, N = 180) → Exact Angles",
      pieMode: 0,
      chartTitle: 'Examination Grades Distribution',
      dataRaw: 'Grade A:34, Grade B:42, Grade C:30, Grade D:40, Grade E:34',
    ),
    PieChartPreset(
      chipLabel: "JAMB Company Assets → Stocks Angle (95°)",
      pieMode: 0,
      chartTitle: 'Company Assets (₦ million)',
      dataRaw:
      'Debenture:24, Stocks:29, Property:24, Gov Sec:19, Misc:14',
      p1: 'Stocks',
    ),
    PieChartPreset(
      chipLabel: "University Science Faculty (N = 840) by State",
      pieMode: 0,
      chartTitle: 'Science Students by State of Origin',
      dataRaw: 'Edo:45, Kwara:410, Ogun:105, Ondo:126, Oyo:154',
    ),
    PieChartPreset(
      chipLabel: "WAEC Population Chart (N = 2,700) → Grown-up Girls (26.7°)",
      pieMode: 0,
      chartTitle: 'Population Distribution',
      dataRaw:
      'Others:1400, Married Women:550, Married Men:400, Grown-up Girls:200, Bachelors:150',
      p1: 'Grown-up Girls',
      typoNote:
      'Figure Alignment Note: The population counts (1400, 550, 400, 200, 150) sum to 2,700. Pairing Grown-up Girls = 200 yields 200/2700 × 360° = 26.7°, and Married (550 + 400 = 950) yields 950/2700 × 100% = 35.2%!',
    ),
    PieChartPreset(
      chipLabel: "WAEC Weekly Lesson Periods (N = 36)",
      pieMode: 0,
      chartTitle: 'Weekly Lesson Periods',
      dataRaw:
      'English:10, Maths:7, Biology:3, Statistics:4, Igbo:3, Others:9',
    ),

    // Mode 1: Percentage-to-Pie-Chart & Real-Value Expenditure Solver
    PieChartPreset(
      chipLabel: "WAEC Salary Pie Chart (%) → ₦10,800 Pension & Tax",
      pieMode: 1,
      chartTitle: 'Monthly Salary Expenditure (%)',
      dataRaw:
      'Pension:5, Income Tax:25, Food:40, Transport:10, Rent:12.5, Others:7.5',
      p1: '10800',
      p2: '₦',
    ),

    // Mode 2: Reverse Pie-Chart Interpreter (Angles → Exact Counts)
    PieChartPreset(
      chipLabel: "JAMB Grocery Fruits (Total 400) → Missing Apple Angle & Count (50)",
      pieMode: 2,
      variant: 0,
      chartTitle: 'Grocery Store Fruits (400 Total)',
      dataRaw: 'Pawpaw:100, Apple:x, Orange:100, Banana:115',
      p1: '400',
    ),
    PieChartPreset(
      chipLabel: "Reverse From One Slice: Grade A = 60° Has 15 Students → Find All",
      pieMode: 2,
      variant: 1,
      chartTitle: 'Class Grade Pie Chart',
      dataRaw: 'Grade A:60, Grade B:120, Grade C:100, Grade D:80',
      p2: 'Grade A',
      p3: '15',
    ),

    // Mode 3: Algebraic Linear-Angle Pie-Chart Solver
    PieChartPreset(
      chipLabel: "JAMB Algebraic Pie Chart (Total 60) → Solve x = 42° & Further Maths (10)",
      pieMode: 3,
      chartTitle: 'Subjects Studied (60 Students)',
      dataRaw:
      'Further Maths:2x-24, Geography:3x-18, French:x+12, History:2x+12, Biology:x',
      p1: '60',
      p2: 'Further Maths',
    ),

    // Mode 4: Remaining-Angles Ratio Pie-Chart Solver
    PieChartPreset(
      chipLabel: "JAMB Remaining Ratio: 30°, 45°, 60°, 90° & Ratio 2:1 → 45°",
      pieMode: 4,
      chartTitle: 'Six-Sector Ratio Pie Chart',
      dataRaw: '30, 45, 60, 90',
      p1: '2:1',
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
    final RegExp symReg = RegExp(r'(°|→|≈|−|×|÷|=|≠|≤|≥|%|Σ)');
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
      List<PieChartStep> steps,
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

  static double _parsePos(String raw, String name) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll('%', '')
        .replaceAll('−', '-')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a positive number for $name.');
    }
    final double? v = double.tryParse(s);
    if (v == null || !v.isFinite || v <= 0) {
      throw FormatException('$name must be a positive number greater than 0.');
    }
    return v;
  }

  /// Parses `Label:Number` pairs like `Grade A:34, Grade B:42` or `Pension:5, Food:40`.
  static List<({String label, double value})> _parseLabelValuePairs(String raw) {
    final String cleaned = raw.replaceAll('−', '-').trim();
    if (cleaned.isEmpty) {
      throw const FormatException(
        'Please enter Category:Value pairs separated by commas (e.g. Grade A:34, Grade B:42, Grade C:30).',
      );
    }

    final List<String> entries = cleaned
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final List<({String label, double value})> out = [];
    for (final entry in entries) {
      final int sep = entry.contains(':')
          ? entry.lastIndexOf(':')
          : entry.lastIndexOf('=');
      if (sep <= 0 || sep >= entry.length - 1) {
        throw FormatException(
          'Invalid entry "$entry". Use "Category:Value" format, e.g. "Food:40".',
        );
      }
      final String lbl = entry.substring(0, sep).trim();
      final String vStr = entry
          .substring(sep + 1)
          .replaceAll('%', '')
          .replaceAll('°', '')
          .trim();
      final double? v = double.tryParse(vStr);
      if (v == null || !v.isFinite || v <= 0) {
        throw FormatException('Value "$vStr" in "$entry" must be a positive number.');
      }
      out.add((label: lbl, value: v));
    }

    if (out.length < 2) {
      throw const FormatException('Please enter at least 2 sectors to build a pie chart.');
    }
    if (out.length > 16) {
      throw const FormatException('Please keep pie charts to 16 sectors or fewer.');
    }
    return out;
  }

  /// Parses `Label:LinearExpr` pairs like `Further Maths:2x-24, Biology:x`.
  static List<({
  String label,
  double varCoeff,
  double constTerm,
  String rawExpr,
  String varName,
  })> _parseAlgebraicAnglePairs(String raw) {
    final String cleaned = raw.replaceAll('−', '-').replaceAll('°', '').trim();
    if (cleaned.isEmpty) {
      throw const FormatException(
        'Please enter Label:Expression pairs (e.g. Further Maths:2x-24, Geography:3x-18, Biology:x).',
      );
    }

    final List<String> entries = cleaned
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final List<({
    String label,
    double varCoeff,
    double constTerm,
    String rawExpr,
    String varName,
    })> out = [];

    for (final entry in entries) {
      final int sep = entry.contains(':')
          ? entry.lastIndexOf(':')
          : entry.lastIndexOf('=');
      if (sep <= 0 || sep >= entry.length - 1) {
        throw FormatException(
          'Invalid entry "$entry". Use "Label:Expression", e.g. "French:x+12".',
        );
      }
      final String lbl = entry.substring(0, sep).trim();
      final String rawExpr = entry.substring(sep + 1).trim();
      final String compact = rawExpr.replaceAll(' ', '');

      final double? pureNum = double.tryParse(compact);
      if (pureNum != null) {
        out.add((
        label: lbl,
        varCoeff: 0.0,
        constTerm: pureNum,
        rawExpr: rawExpr,
        varName: '',
        ));
        continue;
      }

      // Match ax+b or ax-b or b+ax or b-ax
      final RegExp axPlusB =
      RegExp(r'^([+-]?\d*\.?\d*)([a-zA-Z])([+-]\d+\.?\d*)?$');
      final RegExp bPlusAx =
      RegExp(r'^([+-]?\d+\.?\d*)([+-]\d*\.?\d*)([a-zA-Z])$');

      final RegExpMatch? m1 = axPlusB.firstMatch(compact);
      if (m1 != null) {
        final String aStr = m1.group(1) ?? '';
        final String vName = m1.group(2)!;
        final String bStr = m1.group(3) ?? '';
        final double a = (aStr.isEmpty || aStr == '+')
            ? 1.0
            : (aStr == '-' ? -1.0 : double.parse(aStr));
        final double b = bStr.isEmpty ? 0.0 : double.parse(bStr);
        out.add((
        label: lbl,
        varCoeff: a,
        constTerm: b,
        rawExpr: rawExpr,
        varName: vName,
        ));
        continue;
      }

      final RegExpMatch? m2 = bPlusAx.firstMatch(compact);
      if (m2 != null) {
        final double b = double.parse(m2.group(1)!);
        final String aStr = m2.group(2)!;
        final String vName = m2.group(3)!;
        final double a = aStr == '+'
            ? 1.0
            : (aStr == '-' ? -1.0 : double.parse(aStr));
        out.add((
        label: lbl,
        varCoeff: a,
        constTerm: b,
        rawExpr: rawExpr,
        varName: vName,
        ));
        continue;
      }

      throw FormatException(
        'Could not parse angle expression "$rawExpr" in "$entry". Use linear forms like "2x-24", "x+12", "x", or "90".',
      );
    }

    if (out.length < 2) {
      throw const FormatException('Please enter at least 2 sectors.');
    }
    return out;
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static PieChartResult solve({
    required int pieMode,
    int variant = 0,
    String chartTitle = 'Pie Chart',
    String dataRaw = '',
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String typoNote = '',
  }) {
    try {
      final String title =
      chartTitle.trim().isEmpty ? 'Pie Chart' : chartTitle.trim();

      switch (pieMode) {
        case 0:
          return _solveFrequencyToPieChart(
            chartTitle: title,
            dataRaw: dataRaw,
            highlightLabel: p1Raw.trim(),
            typoNote: typoNote,
          );
        case 1:
          return _solvePercentageToPieChart(
            chartTitle: title,
            dataRaw: dataRaw,
            totalAmountRaw: p1Raw,
            currencyPrefix: p2Raw.trim(),
          );
        case 2:
          return _solveReversePieChart(
            variant: variant.clamp(0, 1),
            chartTitle: title,
            dataRaw: dataRaw,
            totalRaw: p1Raw,
            knownLabelRaw: p2Raw,
            knownCountRaw: p3Raw,
          );
        case 3:
          return _solveAlgebraicPieChart(
            chartTitle: title,
            dataRaw: dataRaw,
            totalRaw: p1Raw,
            targetLabelRaw: p2Raw,
          );
        case 4:
          return _solveRemainingRatioPieChart(
            chartTitle: title,
            knownAnglesRaw: dataRaw,
            ratioRaw: p1Raw,
          );
        default:
          return PieChartResult.error(
            pieMode: pieMode,
            message: 'Unknown Pie Chart mode.',
          );
      }
    } catch (e) {
      return PieChartResult.error(
        pieMode: pieMode,
        message: e is FormatException
            ? e.message
            : 'Please check your pie chart inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: FREQUENCY-TO-PIE-CHART BUILDER (Example 1, Ex. 20.1 #1, #2, #4–#8)
  // ===========================================================================
  static PieChartResult _solveFrequencyToPieChart({
    required String chartTitle,
    required String dataRaw,
    required String highlightLabel,
    String typoNote = '',
  }) {
    final pairs = _parseLabelValuePairs(dataRaw);
    final double total = pairs.fold(0.0, (s, p) => s + p.value);
    final double degPerUnit = 360.0 / total;

    final List<PieSectorData> sectors = [];
    double cumAngle = 0.0;
    double maxVal = 0.0;
    for (final p in pairs) {
      if (p.value > maxVal) maxVal = p.value;
    }

    int defaultExploded = -1;
    PieSectorData? targetSector;

    for (int i = 0; i < pairs.length; i++) {
      final p = pairs[i];
      final double ang = (p.value / total) * 360.0;
      final double pct = (p.value / total) * 100.0;
      final double startA = cumAngle;
      cumAngle += ang;
      final bool isTarget = highlightLabel.isNotEmpty &&
          p.label.toLowerCase().contains(highlightLabel.toLowerCase());
      final bool isLargest = (p.value - maxVal).abs() < 1e-9;

      final String workTex =
          '\\frac{${fmt(p.value)}}{${fmt(total)}} \\times 360^\\circ = \\mathbf{${fmt(ang, maxDec: 1)}^\\circ}';

      final sector = PieSectorData(
        index: i,
        label: p.label,
        rawInputExpr: fmt(p.value),
        frequencyOrAmount: p.value,
        percentage: pct,
        angleDeg: ang,
        startAngleDeg: startA,
        endAngleDeg: cumAngle,
        workingLaTeX: workTex,
        isHighlight: isTarget || (highlightLabel.isEmpty && isLargest),
      );
      sectors.add(sector);
      if (isTarget) {
        targetSector = sector;
        defaultExploded = i;
      }
    }

    if (defaultExploded == -1) {
      defaultExploded = sectors.indexWhere((s) => s.isHighlight);
    }

    // Check rounded integer sum reconciliation note
    final int roundedSum = sectors.fold(0, (s, sec) => s + sec.angleDeg.round());
    final bool hasDecimalAngles =
    sectors.any((sec) => (sec.angleDeg - sec.angleDeg.round()).abs() > 0.01);

    final PieSectorData modal =
    sectors.reduce((a, b) => a.angleDeg >= b.angleDeg ? a : b);

    final List<PieChartStep> steps = [
      PieChartStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Sum Total Frequency N = Σf & Degrees Per Unit',
        title: 'Step 1: Add All ${sectors.length} Frequencies → Total \$N = ${fmt(total)}\$ (Each Unit = \$\\frac{360^\\circ}{${fmt(total)}} = ${fmt(degPerUnit, maxDec: 2)}^\\circ\$)!',
        description:
        '• **Exam Guardrail:** Never skip finding the exact total first!\n'
            '• **Total Frequency:** **\$N = ${pairs.map((p) => fmt(p.value)).join(" + ")} = \\mathbf{${fmt(total)}}\$**.\n'
            '• **Scale Factor:** **\$1\\text{ unit} = \\frac{360^\\circ}{${fmt(total)}} = \\mathbf{${fmt(degPerUnit, maxDec: 2)}^\\circ}\$**.',
        mathLinesLaTeX: [
          'N = ${pairs.map((p) => fmt(p.value)).join(" + ")} = \\mathbf{${fmt(total)}}',
          '\\text{Sector Angle Formula: } \\; \\theta_i = \\frac{f_i}{${fmt(total)}} \\times 360^\\circ',
        ],
        isRuleRecall: true,
      ),
      PieChartStep(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Calculate Every Sectorial Angle (θ_i = f_i / N × 360°)',
        title: 'Step 2: Multiply Each Frequency Fraction by \$360^\\circ\$ to Obtain Every Sector Angle!',
        description:
        '• **Sector-by-Sector Breakdown:**\n'
            '${sectors.map((s) => '  – **${s.label}:** **\$\\frac{${fmt(s.frequencyOrAmount!)}}{${fmt(total)}} \\times 360^\\circ = \\mathbf{${fmt(s.angleDeg, maxDec: 1)}^\\circ}\$** (*${fmt(s.percentage, maxDec: 1)}%*).').join('\n')}',
        mathLinesLaTeX: [
          for (final s in sectors)
            '\\text{${_escTexText(s.label)}}: \\; ${s.workingLaTeX}',
        ],
      ),
      PieChartStep(
        stepNumber: 3,
        ruleUsed: 'Step 3 — Verify Sum = 360° & Mark Cumulative Protractor Angles!',
        title: 'Step 3: Verify \$\\sum \\theta_i = 360^\\circ\$ & Read Cumulative Protractor Marks (${sectors.map((s) => "${fmt(s.endAngleDeg, maxDec: 1)}°").join(" → ")})!',
        description:
        '• **Mandatory Verification Check:** **\$${sectors.map((s) => "${fmt(s.angleDeg, maxDec: 1)}^\\circ").join(" + ")} = \\mathbf{360^\\circ}\$** ✓!'
            '${hasDecimalAngles ? '\n• *(Nearest-degree rounded sum = **$roundedSum°**; use 1 decimal place on a physical protractor for exact closure at 360°!)*' : ''}'
            '\n• Toggle the **360° Protractor Rim** on the diagram to see the exact cumulative marks where each radius is drawn from **\$0^\\circ\$**!',
        mathLinesLaTeX: [
          '\\sum \\theta_i = \\mathbf{360^\\circ} \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Pie Chart: } \\text{${_escTexText(chartTitle)}} \\; (N = ${fmt(total)})';
    return PieChartResult(
      pieMode: 0,
      ruleRecallTitle: 'Pie Chart Sector Formula: θ = (Frequency ÷ Total) × 360° (Sectors, NOT Segments!)',
      ruleRecallBody:
      'Each slice of a pie chart is a **sector** (bounded by two radii and an arc — never call it a "segment"!). Always check that all sector angles sum to **\$360^\\circ\$**!',
      typoNotice: typoNote,
      sectors: sectors,
      showAmountColumn: true,
      grandTotalAmount: total,
      sumAnglesDeg: cumAngle,
      finalAnswersLaTeX: {
        'Total Frequency (N)': '\\mathbf{${fmt(total)}}',
        if (targetSector != null)
          '${targetSector.label} Angle':
          '\\mathbf{${fmt(targetSector.angleDeg, maxDec: 1)}^\\circ} \\; (${targetSector.angleDeg.round()}^\\circ)',
        if (targetSector != null)
          '${targetSector.label} %': '\\mathbf{${fmt(targetSector.percentage, maxDec: 1)}\\%}',
        'Largest Sector':
        '\\mathbf{\\text{${_escTexText(modal.label)}}} \\; (${fmt(modal.angleDeg, maxDec: 1)}^\\circ)',
        'Angle Sum Check': '\\mathbf{360^\\circ} \\; \\checkmark',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'N = ${fmt(total)}, \\qquad \\sum \\theta_i = \\mathbf{360^\\circ} \\; \\checkmark',
      ]),
      steps: steps,
      canvasData: PieChartCanvasData(
        totalSteps: steps.length,
        chartTitle: chartTitle,
        sectors: sectors,
        grandTotalAmount: total,
        showValuesInSlices: true,
        defaultExplodedIndex: defaultExploded,
        headerLaTeX: hTex,
        subHeaderLaTeX: targetSector != null
            ? '\\text{Spotlight: ${targetSector.label}} = \\mathbf{${fmt(targetSector.angleDeg, maxDec: 1)}^\\circ} \\; (${fmt(targetSector.percentage, maxDec: 1)}\\%)'
            : '\\text{Largest Sector: ${modal.label}} = \\mathbf{${fmt(modal.angleDeg, maxDec: 1)}^\\circ} \\; | \\; \\sum \\theta = 360^\\circ',
        card1Title: 'Total N',
        card1LaTeX: '\\mathbf{${fmt(total)}}',
        card2Title: 'Deg / Unit',
        card2LaTeX: '${fmt(degPerUnit, maxDec: 2)}^\\circ',
        card3Title: targetSector != null ? targetSector.label : 'Largest Slice',
        card3LaTeX: targetSector != null
            ? '\\mathbf{${fmt(targetSector.angleDeg, maxDec: 1)}^\\circ}'
            : '\\mathbf{${fmt(modal.angleDeg, maxDec: 1)}^\\circ}',
        bottomSummaryLaTeX:
        '\\sum f = ${fmt(total)} \\quad \\implies \\quad \\sum \\theta = \\mathbf{360^\\circ} \\; \\checkmark',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: PERCENTAGE-TO-PIE-CHART & REAL-VALUE EXPENDITURE (Example 2 WAEC)
  // ===========================================================================
  static PieChartResult _solvePercentageToPieChart({
    required String chartTitle,
    required String dataRaw,
    required String totalAmountRaw,
    required String currencyPrefix,
  }) {
    final pairs = _parseLabelValuePairs(dataRaw);
    final double sumPct = pairs.fold(0.0, (s, p) => s + p.value);
    if ((sumPct - 100.0).abs() > 0.25) {
      throw FormatException(
        'Your percentages sum to ${fmt(sumPct)}%, not 100%! Please verify every item percentage so the total equals 100%.',
      );
    }

    final bool hasTotal = totalAmountRaw.trim().isNotEmpty;
    final double? totalAmount =
    hasTotal ? _parsePos(totalAmountRaw, 'Total Amount / Quantity') : null;
    final String cur = currencyPrefix;

    final List<PieSectorData> sectors = [];
    double cumAngle = 0.0;
    double maxPct = 0.0;
    for (final p in pairs) {
      if (p.value > maxPct) maxPct = p.value;
    }

    for (int i = 0; i < pairs.length; i++) {
      final p = pairs[i];
      final double ang = (p.value / 100.0) * 360.0;
      final double? realAmt =
      totalAmount != null ? (p.value / 100.0) * totalAmount : null;
      final double startA = cumAngle;
      cumAngle += ang;

      final String workTex =
          '\\frac{${fmt(p.value)}}{100} \\times 360^\\circ = \\mathbf{${fmt(ang, maxDec: 1)}^\\circ}';

      sectors.add(PieSectorData(
        index: i,
        label: p.label,
        rawInputExpr: '${fmt(p.value)}%',
        frequencyOrAmount: realAmt,
        percentage: p.value,
        angleDeg: ang,
        startAngleDeg: startA,
        endAngleDeg: cumAngle,
        workingLaTeX: workTex,
        isHighlight: (p.value - maxPct).abs() < 1e-9,
      ));
    }

    final PieSectorData largest =
    sectors.reduce((a, b) => a.percentage >= b.percentage ? a : b);

    final List<PieChartStep> steps = [
      PieChartStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Verify Percentages Sum to 100% (1% = 3.6°)',
        title: 'Step 1: Verify Total Percentage = **\$100\\%\$** & Recall \$1\\% = \\frac{360^\\circ}{100} = 3.6^\\circ\$!',
        description:
        '• **Sum Check:** **\$${pairs.map((p) => "${fmt(p.value)}\\%").join(" + ")} = \\mathbf{${fmt(sumPct)}\\%}\$** ✓!\n'
            '• Because **\$100\\%\$** fills the whole **\$360^\\circ\$** circle, every **\$1\\%\$** equals exactly **\$3.6^\\circ\$**!',
        mathLinesLaTeX: [
          '\\sum p_i = \\mathbf{100\\%} \\; \\checkmark, \\qquad \\theta_i = \\frac{p_i}{100} \\times 360^\\circ = 3.6^\\circ \\times p_i',
        ],
        isRuleRecall: true,
      ),
      PieChartStep(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Convert Every Percentage to Sectorial Degrees',
        title: 'Step 2: Multiply Every Percentage by \$3.6^\\circ\$ → Verify \$\\sum \\theta_i = 360^\\circ\$!',
        description:
        '• **Angle Breakdown:**\n'
            '${sectors.map((s) => '  – **${s.label} (${fmt(s.percentage)}%):** **\$\\frac{${fmt(s.percentage)}}{100} \\times 360^\\circ = \\mathbf{${fmt(s.angleDeg, maxDec: 1)}^\\circ}\$**').join('\n')}\n'
            '• **Sum Check:** **\$${sectors.map((s) => "${fmt(s.angleDeg, maxDec: 1)}^\\circ").join(" + ")} = \\mathbf{360^\\circ}\$** ✓!',
        mathLinesLaTeX: [
          for (final s in sectors)
            '\\text{${_escTexText(s.label)}}: \\; ${s.workingLaTeX}',
        ],
      ),
      if (totalAmount != null)
        PieChartStep(
          stepNumber: 3,
          ruleUsed: 'Step 3 — Compute Exact Real Amount for Every Category (T × % ÷ 100)',
          title: 'Step 3: Multiply Each Percentage by Total Amount **$cur${fmt(totalAmount)}**!',
          description:
          '• **Exact Real Values (Out of $cur${fmt(totalAmount)}):**\n'
              '${sectors.map((s) => '  – **${s.label} (${fmt(s.percentage)}%):** **\$\\frac{${fmt(s.percentage)}}{100} \\times ${fmt(totalAmount)} = \\mathbf{$cur${fmt(s.frequencyOrAmount!)}}\$**').join('\n')}\n'
              '• **Sum Verification:** **\$${sectors.map((s) => fmt(s.frequencyOrAmount!)).join(" + ")} = \\mathbf{$cur${fmt(totalAmount)}}\$** ✓!',
          mathLinesLaTeX: [
            for (final s in sectors)
              '\\text{${_escTexText(s.label)}} = \\frac{${fmt(s.percentage)}}{100} \\times ${fmt(totalAmount)} = \\mathbf{\\text{${_escTexText(cur)}}${fmt(s.frequencyOrAmount!)}}',
          ],
        ),
    ];

    final String hTex =
        '\\textbf{Percentage Pie Chart: } \\text{${_escTexText(chartTitle)}}'
        '${totalAmount != null ? " \\; (\\text{Total} = \\text{${_escTexText(cur)}}${fmt(totalAmount)})" : ""}';
    return PieChartResult(
      pieMode: 1,
      ruleRecallTitle: 'Percentage-to-Angle Speed Rule: 1% = 3.6° (Always Verify Σ% = 100%!)',
      ruleRecallBody:
      'Multiply every percentage by **\$\\frac{360^\\circ}{100} = 3.6^\\circ\$** to draw the pie chart, and multiply by **\$\\frac{\\text{Total}}{100}\$** to recover exact naira/unit amounts!',
      sectors: sectors,
      showAmountColumn: totalAmount != null,
      amountPrefix: cur,
      grandTotalAmount: totalAmount,
      sumAnglesDeg: cumAngle,
      finalAnswersLaTeX: {
        'Percentage Sum': '\\mathbf{100\\%} \\; \\checkmark',
        'Angle Sum': '\\mathbf{360^\\circ} \\; \\checkmark',
        'Largest Sector':
        '\\mathbf{\\text{${_escTexText(largest.label)}}} \\; (${fmt(largest.angleDeg, maxDec: 1)}^\\circ)',
        if (totalAmount != null)
          '${sectors.first.label} Value':
          '\\mathbf{\\text{${_escTexText(cur)}}${fmt(sectors.first.frequencyOrAmount!)}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\sum p_i = 100\\%, \\qquad \\sum \\theta_i = \\mathbf{360^\\circ}',
      ]),
      steps: steps,
      canvasData: PieChartCanvasData(
        totalSteps: steps.length,
        chartTitle: chartTitle,
        sectors: sectors,
        grandTotalAmount: totalAmount,
        amountPrefix: cur,
        showValuesInSlices: totalAmount != null,
        defaultExplodedIndex: largest.index,
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '1\\% = 3.6^\\circ \\; | \\; \\text{Largest: ${largest.label}} = ${fmt(largest.angleDeg, maxDec: 1)}^\\circ',
        card1Title: 'Total %',
        card1LaTeX: '\\mathbf{100\\%}',
        card2Title: 'Total Angle',
        card2LaTeX: '\\mathbf{360^\\circ}',
        card3Title: totalAmount != null ? 'Total Amount' : 'Largest Angle',
        card3LaTeX: totalAmount != null
            ? '\\mathbf{\\text{${_escTexText(cur)}}${fmt(totalAmount)}}'
            : '\\mathbf{${fmt(largest.angleDeg, maxDec: 1)}^\\circ}',
        bottomSummaryLaTeX:
        '100\\% \\leftrightarrow 360^\\circ \\quad | \\quad \\text{Largest: ${largest.label}} \\; (${fmt(largest.angleDeg, maxDec: 1)}^\\circ)',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: REVERSE PIE-CHART INTERPRETER (Angles → Counts — Rev. Ex. #9 JAMB)
  // ===========================================================================
  static PieChartResult _solveReversePieChart({
    required int variant, // 0 = Total T Given (+ optional 1 missing x°), 1 = One Slice Count Given
    required String chartTitle,
    required String dataRaw,
    required String totalRaw,
    required String knownLabelRaw,
    required String knownCountRaw,
  }) {
    final algPairs = _parseAlgebraicAnglePairs(dataRaw);
    double knownAngleSum = 0.0;
    int missingIdx = -1;
    String missingVar = 'x';

    for (int i = 0; i < algPairs.length; i++) {
      final p = algPairs[i];
      if (p.varCoeff.abs() > 1e-9) {
        if (missingIdx != -1) {
          throw const FormatException(
            'More than one algebraic angle was found! Switch to Mode 3 (Algebraic Pie-Chart Solver) to solve multi-variable equations like 2x − 24.',
          );
        }
        missingIdx = i;
        missingVar = p.varName.isEmpty ? 'x' : p.varName;
      } else {
        if (p.constTerm <= 0) {
          throw FormatException('Sector angle for "${p.label}" must be positive.');
        }
        knownAngleSum += p.constTerm;
      }
    }

    final List<({String label, double angle, bool isMissing})> resolvedAngles =
    [];
    double? missingAngle;
    if (missingIdx != -1) {
      final double rem = 360.0 - knownAngleSum;
      if (rem <= 0) {
        throw FormatException(
          'Known sector angles already sum to ${fmt(knownAngleSum)}° (≥ 360°), leaving no room for the missing angle!',
        );
      }
      missingAngle = rem;
      for (int i = 0; i < algPairs.length; i++) {
        resolvedAngles.add((
        label: algPairs[i].label,
        angle: i == missingIdx ? rem : algPairs[i].constTerm,
        isMissing: i == missingIdx,
        ));
      }
    } else {
      if ((knownAngleSum - 360.0).abs() > 0.5) {
        throw FormatException(
          'The entered sector angles sum to ${fmt(knownAngleSum)}°, not 360°. (Mark an unknown slice with "x", e.g. "Apple:x", to solve it automatically!)',
        );
      }
      for (final p in algPairs) {
        resolvedAngles.add((label: p.label, angle: p.constTerm, isMissing: false));
      }
    }

    late double grandTotal;
    int knownSliceIdx = -1;
    double knownSliceCount = 0.0;

    if (variant == 0) {
      grandTotal = _parsePos(totalRaw, 'Grand Total Quantity T');
    } else {
      final String targetName = knownLabelRaw.trim();
      knownSliceCount = _parsePos(knownCountRaw, 'Known Slice Count');
      if (targetName.isEmpty) {
        knownSliceIdx = 0;
      } else {
        knownSliceIdx = resolvedAngles.indexWhere(
              (r) => r.label.toLowerCase().contains(targetName.toLowerCase()),
        );
        if (knownSliceIdx == -1) {
          throw FormatException(
            'Could not find sector "$targetName" in your pie chart list.',
          );
        }
      }
      final double sliceAng = resolvedAngles[knownSliceIdx].angle;
      grandTotal = knownSliceCount * (360.0 / sliceAng);
    }

    final List<PieSectorData> sectors = [];
    double cumAngle = 0.0;
    for (int i = 0; i < resolvedAngles.length; i++) {
      final r = resolvedAngles[i];
      final double count = (r.angle / 360.0) * grandTotal;
      final double pct = (r.angle / 360.0) * 100.0;
      final double startA = cumAngle;
      cumAngle += r.angle;

      sectors.add(PieSectorData(
        index: i,
        label: r.label,
        rawInputExpr: r.isMissing
            ? '$missingVar = ${fmt(r.angle, maxDec: 1)}°'
            : '${fmt(r.angle, maxDec: 1)}°',
        frequencyOrAmount: count,
        percentage: pct,
        angleDeg: r.angle,
        startAngleDeg: startA,
        endAngleDeg: cumAngle,
        workingLaTeX:
        '\\frac{${fmt(r.angle, maxDec: 1)}^\\circ}{360^\\circ} \\times ${fmt(grandTotal)} = \\mathbf{${fmt(count)}}',
        isHighlight: r.isMissing || i == knownSliceIdx,
      ));
    }

    final List<PieChartStep> steps = [];
    if (missingAngle != null) {
      final String mLabel = resolvedAngles[missingIdx].label;
      steps.add(PieChartStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Angles at the Centre of a Pie Chart Sum to 360°',
        title: 'Step 1: Subtract Known Angles (${fmt(knownAngleSum)}°) From \$360^\\circ\$ → **$mLabel** Angle = **\$${fmt(missingAngle, maxDec: 1)}^\\circ\$**!',
        description:
        '• Sum of known angles: **\$${fmt(knownAngleSum)}^\\circ\$**.\n'
            '• **Missing Sector ($mLabel):** **\$$missingVar = 360^\\circ - ${fmt(knownAngleSum)}^\\circ = \\mathbf{${fmt(missingAngle, maxDec: 1)}^\\circ}\$**!',
        mathLinesLaTeX: [
          '$missingVar = 360^\\circ - ${fmt(knownAngleSum)}^\\circ = \\mathbf{${fmt(missingAngle, maxDec: 1)}^\\circ}',
        ],
        isRuleRecall: true,
      ));
    }

    if (variant == 1) {
      final knownSec = sectors[knownSliceIdx];
      steps.add(PieChartStep(
        stepNumber: steps.length + 1,
        ruleUsed: 'Recover Grand Total T = Count_k × (360° ÷ θ_k)',
        title: 'Step ${steps.length + 1}: Recover Grand Total From **${knownSec.label}** (${fmt(knownSliceCount)} at ${fmt(knownSec.angleDeg, maxDec: 1)}°) → \$T = ${fmt(grandTotal)}\$!',
        description:
        '• Because **\$\\frac{${fmt(knownSec.angleDeg, maxDec: 1)}^\\circ}{360^\\circ} \\times T = ${fmt(knownSliceCount)}\$**:\n'
            '• **\$T = ${fmt(knownSliceCount)} \\times \\frac{360^\\circ}{${fmt(knownSec.angleDeg, maxDec: 1)}^\\circ} = \\mathbf{${fmt(grandTotal)}}\$**!',
        mathLinesLaTeX: [
          'T = ${fmt(knownSliceCount)} \\times \\frac{360^\\circ}{${fmt(knownSec.angleDeg, maxDec: 1)}^\\circ} = \\mathbf{${fmt(grandTotal)}}',
        ],
        isRuleRecall: steps.isEmpty,
      ));
    }

    steps.add(PieChartStep(
      stepNumber: steps.length + 1,
      ruleUsed: 'Convert Every Sector Angle to Exact Count: n_i = (θ_i / 360°) × T',
      title: 'Step ${steps.length + 1}: Compute Every Sector\'s Exact Quantity From Grand Total \$T = ${fmt(grandTotal)}\$!',
      description:
      '• **Category Counts:**\n'
          '${sectors.map((s) => '  – **${s.label} (${fmt(s.angleDeg, maxDec: 1)}°):** **\$\\frac{${fmt(s.angleDeg, maxDec: 1)}^\\circ}{360^\\circ} \\times ${fmt(grandTotal)} = \\mathbf{${fmt(s.frequencyOrAmount!)}}\$** (*${fmt(s.percentage, maxDec: 1)}%*).').join('\n')}',
      mathLinesLaTeX: [
        for (final s in sectors)
          '\\text{${_escTexText(s.label)}}: \\; ${s.workingLaTeX}',
      ],
      isRuleRecall: steps.isEmpty,
    ));

    final int spotlightIdx = missingIdx != -1
        ? missingIdx
        : (knownSliceIdx != -1 ? knownSliceIdx : 0);
    final PieSectorData spotlight = sectors[spotlightIdx];

    final String hTex =
        '\\textbf{Reverse Pie Chart: } \\text{${_escTexText(chartTitle)}} \\; (T = ${fmt(grandTotal)})';
    return PieChartResult(
      pieMode: 2,
      ruleRecallTitle: 'Reverse Pie Chart Formula: Quantity = (θ ÷ 360°) × Total',
      ruleRecallBody:
      'If one angle is missing, subtract known angles from **\$360^\\circ\$** first. If the total is missing, recover **\$T = \\text{Known Count} \\times \\frac{360^\\circ}{\\text{Known Angle}}\$**!',
      sectors: sectors,
      showAmountColumn: true,
      grandTotalAmount: grandTotal,
      sumAnglesDeg: cumAngle,
      finalAnswersLaTeX: {
        'Grand Total (T)': '\\mathbf{${fmt(grandTotal)}}',
        if (missingAngle != null)
          'Solved Missing Angle ($missingVar)':
          '\\mathbf{${fmt(missingAngle, maxDec: 1)}^\\circ}',
        '${spotlight.label} Count':
        '\\mathbf{${fmt(spotlight.frequencyOrAmount!)}}',
        '${spotlight.label} %': '\\mathbf{${fmt(spotlight.percentage, maxDec: 1)}\\%}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        if (missingAngle != null)
          '$missingVar = \\mathbf{${fmt(missingAngle, maxDec: 1)}^\\circ}, \\qquad \\text{${_escTexText(spotlight.label)}} = \\mathbf{${fmt(spotlight.frequencyOrAmount!)}}'
        else
          'T = \\mathbf{${fmt(grandTotal)}}',
      ]),
      steps: steps,
      canvasData: PieChartCanvasData(
        totalSteps: steps.length,
        chartTitle: chartTitle,
        sectors: sectors,
        grandTotalAmount: grandTotal,
        showValuesInSlices: true,
        defaultExplodedIndex: spotlightIdx,
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{${_escTexText(spotlight.label)}} = ${fmt(spotlight.angleDeg, maxDec: 1)}^\\circ \\implies \\mathbf{${fmt(spotlight.frequencyOrAmount!)}} \\text{ out of } ${fmt(grandTotal)}',
        card1Title: 'Grand Total T',
        card1LaTeX: '\\mathbf{${fmt(grandTotal)}}',
        card2Title: '${spotlight.label} Angle',
        card2LaTeX: '\\mathbf{${fmt(spotlight.angleDeg, maxDec: 1)}^\\circ}',
        card3Title: '${spotlight.label} Count',
        card3LaTeX: '\\mathbf{${fmt(spotlight.frequencyOrAmount!)}}',
        bottomSummaryLaTeX:
        '\\text{${_escTexText(spotlight.label)}}: \\; \\frac{${fmt(spotlight.angleDeg, maxDec: 1)}^\\circ}{360^\\circ} \\times ${fmt(grandTotal)} = \\mathbf{${fmt(spotlight.frequencyOrAmount!)}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: ALGEBRAIC LINEAR-ANGLE PIE-CHART SOLVER (Rev. Ex. 19–20 #6 JAMB)
  // ===========================================================================
  static PieChartResult _solveAlgebraicPieChart({
    required String chartTitle,
    required String dataRaw,
    required String totalRaw,
    required String targetLabelRaw,
  }) {
    final pairs = _parseAlgebraicAnglePairs(dataRaw);
    double sumCoeff = 0.0;
    double sumConst = 0.0;
    String vName = 'x';

    for (final p in pairs) {
      sumCoeff += p.varCoeff;
      sumConst += p.constTerm;
      if (p.varName.isNotEmpty) vName = p.varName;
    }

    if (sumCoeff.abs() < 1e-9) {
      throw const FormatException(
        'No algebraic variable (like x) was found! Enter expressions such as "Further Maths:2x-24, Geography:3x-18, Biology:x".',
      );
    }

    final double rhs = 360.0 - sumConst;
    final double solvedX = rhs / sumCoeff;

    final bool hasTotal = totalRaw.trim().isNotEmpty;
    final double? totalT =
    hasTotal ? _parsePos(totalRaw, 'Total Population T') : null;

    final List<PieSectorData> sectors = [];
    double cumAngle = 0.0;
    int targetIdx = -1;

    for (int i = 0; i < pairs.length; i++) {
      final p = pairs[i];
      final double ang = p.varCoeff * solvedX + p.constTerm;
      if (ang <= 0) {
        throw FormatException(
          'Substituting $vName = ${fmt(solvedX)}° makes sector "${p.label}" (${p.rawExpr}) non-positive (${fmt(ang)}°). Please check the expressions.',
        );
      }
      final double pct = (ang / 360.0) * 100.0;
      final double? count = totalT != null ? (ang / 360.0) * totalT : null;
      final double startA = cumAngle;
      cumAngle += ang;

      final bool isTarget = targetLabelRaw.trim().isNotEmpty &&
          p.label.toLowerCase().contains(targetLabelRaw.trim().toLowerCase());
      if (isTarget) targetIdx = i;

      sectors.add(PieSectorData(
        index: i,
        label: p.label,
        rawInputExpr: '(${p.rawExpr})°',
        frequencyOrAmount: count,
        percentage: pct,
        angleDeg: ang,
        startAngleDeg: startA,
        endAngleDeg: cumAngle,
        workingLaTeX: count != null
            ? '${fmt(ang, maxDec: 1)}^\\circ \\implies \\frac{${fmt(ang, maxDec: 1)}^\\circ}{360^\\circ}\\times ${fmt(totalT!)} = \\mathbf{${fmt(count)}}'
            : '(${p.rawExpr}) = \\mathbf{${fmt(ang, maxDec: 1)}^\\circ}',
        isHighlight: isTarget,
      ));
    }

    if (targetIdx == -1) targetIdx = 0;
    final PieSectorData target = sectors[targetIdx];

    final String constPartTex = sumConst.abs() < 1e-9
        ? ''
        : (sumConst > 0 ? ' + ${fmt(sumConst)}' : ' - ${fmt(sumConst.abs())}');

    final List<PieChartStep> steps = [
      PieChartStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Equate Sum of All Algebraic Angles to 360°',
        title: 'Step 1: Collect All \$$vName\$-Terms (${fmt(sumCoeff)}$vName) & Constants ($constPartTex) → \$${fmt(sumCoeff)}$vName$constPartTex = 360^\\circ\$!',
        description:
        '• Sum every sector expression around the centre of the pie chart:\n'
            '  – **\$${pairs.map((p) => "(${p.rawExpr})").join(" + ")} = 360^\\circ\$**.\n'
            '• Collecting like terms cleanly yields **\$${fmt(sumCoeff)}$vName$constPartTex = 360^\\circ\$**.',
        mathLinesLaTeX: [
          '${pairs.map((p) => "(${p.rawExpr})").join(" + ")} = 360^\\circ',
          '${fmt(sumCoeff)}$vName$constPartTex = 360^\\circ',
        ],
        isRuleRecall: true,
      ),
      PieChartStep(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Solve Linear Equation for $vName',
        title: 'Step 2: Isolate \$$vName\$ → \$${fmt(sumCoeff)}$vName = ${fmt(rhs)}^\\circ \\implies $vName = \\frac{${fmt(rhs)}^\\circ}{${fmt(sumCoeff)}} = ${fmt(solvedX)}^\\circ\$!',
        description:
        '• Move **\$${fmt(sumConst)}\$** to the right side: **\$${fmt(sumCoeff)}$vName = 360 ${sumConst >= 0 ? "- ${fmt(sumConst)}" : "+ ${fmt(sumConst.abs())}"} = ${fmt(rhs)}^\\circ\$**.\n'
            '• Divide by **\$${fmt(sumCoeff)}\$**: **\$$vName = \\mathbf{${fmt(solvedX)}^\\circ}\$** ✓!',
        mathLinesLaTeX: [
          '$vName = \\frac{${fmt(rhs)}^\\circ}{${fmt(sumCoeff)}} = \\mathbf{${fmt(solvedX)}^\\circ}',
        ],
      ),
      PieChartStep(
        stepNumber: 3,
        ruleUsed: 'Step 3 — Substitute $vName = ${fmt(solvedX)}° Into Every Sector & Compute Counts',
        title: totalT != null
            ? 'Step 3: Evaluate All Sector Angles (Sum = \$360^\\circ\$) & Counts → **${target.label}** = **\$${fmt(target.frequencyOrAmount!)}\$**!'
            : 'Step 3: Substitute \$$vName = ${fmt(solvedX)}^\\circ\$ Into Every Sector → Verify \$\\sum \\theta_i = 360^\\circ\$!',
        description:
        '• **Evaluated Sectors:**\n'
            '${sectors.map((s) => '  – **${s.label} ${s.rawInputExpr}:** **\$\\mathbf{${fmt(s.angleDeg, maxDec: 1)}^\\circ}\$**${s.frequencyOrAmount != null ? ' → **\$\\mathbf{${fmt(s.frequencyOrAmount!)}}\$**' : ''}').join('\n')}',
        mathLinesLaTeX: [
          for (final s in sectors)
            '\\text{${_escTexText(s.label)}}: \\; ${s.workingLaTeX}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Algebraic Pie Chart: } ${fmt(sumCoeff)}$vName$constPartTex = 360^\\circ \\implies $vName = \\mathbf{${fmt(solvedX)}^\\circ}';
    return PieChartResult(
      pieMode: 3,
      ruleRecallTitle: 'JAMB/WAEC Algebraic Pie Chart Recipe: Collect x-Terms → Solve = 360° → Substitute Back!',
      ruleRecallBody:
      'Add all **\$$vName\$**-coefficients and constant terms separately, solve **\$a$vName + b = 360^\\circ\$**, substitute back into every sector, and verify **\$\\sum \\theta = 360^\\circ\$**!',
      sectors: sectors,
      showAmountColumn: totalT != null,
      grandTotalAmount: totalT,
      sumAnglesDeg: cumAngle,
      finalAnswersLaTeX: {
        'Solved Value ($vName)': '\\mathbf{$vName = ${fmt(solvedX)}^\\circ}',
        '${target.label} Angle': '\\mathbf{${fmt(target.angleDeg, maxDec: 1)}^\\circ}',
        if (totalT != null)
          '${target.label} Count': '\\mathbf{${fmt(target.frequencyOrAmount!)}}',
        'Angle Sum Check': '\\mathbf{360^\\circ} \\; \\checkmark',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '$vName = \\mathbf{${fmt(solvedX)}^\\circ}${totalT != null ? ", \\qquad \\text{${_escTexText(target.label)}} = \\mathbf{${fmt(target.frequencyOrAmount!)}}" : ""}',
      ]),
      steps: steps,
      canvasData: PieChartCanvasData(
        totalSteps: steps.length,
        chartTitle: chartTitle,
        sectors: sectors,
        grandTotalAmount: totalT,
        showValuesInSlices: totalT != null,
        defaultExplodedIndex: targetIdx,
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '$vName = ${fmt(solvedX)}^\\circ \\; | \\; \\text{${_escTexText(target.label)}} = ${fmt(target.angleDeg, maxDec: 1)}^\\circ'
            '${totalT != null ? " \\implies \\mathbf{${fmt(target.frequencyOrAmount!)}}" : ""}',
        card1Title: 'Solved $vName',
        card1LaTeX: '\\mathbf{${fmt(solvedX)}^\\circ}',
        card2Title: '${target.label} Angle',
        card2LaTeX: '\\mathbf{${fmt(target.angleDeg, maxDec: 1)}^\\circ}',
        card3Title: totalT != null ? '${target.label} Count' : 'Angle Sum',
        card3LaTeX: totalT != null
            ? '\\mathbf{${fmt(target.frequencyOrAmount!)}}'
            : '\\mathbf{360^\\circ}',
        bottomSummaryLaTeX:
        '$vName = \\mathbf{${fmt(solvedX)}^\\circ}${totalT != null ? " \\quad | \\quad \\text{${_escTexText(target.label)}} = \\mathbf{${fmt(target.frequencyOrAmount!)}}" : ""}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: REMAINING-ANGLES RATIO PIE-CHART SOLVER (Ex. 20.1 #3 JAMB)
  // ===========================================================================
  static PieChartResult _solveRemainingRatioPieChart({
    required String chartTitle,
    required String knownAnglesRaw,
    required String ratioRaw,
  }) {
    final List<double> knownAngles = knownAnglesRaw
        .replaceAll('°', '')
        .split(RegExp(r'[,;\s\n]+'))
        .where((t) => t.isNotEmpty)
        .map((t) => _parsePos(t, 'Known Angle'))
        .toList();
    if (knownAngles.isEmpty) {
      throw const FormatException(
        'Please enter the known sector angles separated by commas (e.g. 30, 45, 60, 90).',
      );
    }

    final List<double> ratioParts = ratioRaw
        .split(RegExp(r'[:;,\s]+'))
        .where((t) => t.isNotEmpty)
        .map((t) => _parsePos(t, 'Ratio Part'))
        .toList();
    if (ratioParts.length < 2) {
      throw const FormatException(
        'Please enter at least 2 ratio parts separated by a colon (e.g. 2:1 or 3:2:1).',
      );
    }

    final double knownSum = knownAngles.fold(0.0, (a, b) => a + b);
    if (knownSum >= 360.0 - 1e-6) {
      throw FormatException(
        'Known angles already sum to ${fmt(knownSum)}° (≥ 360°), leaving no remaining angle!',
      );
    }

    final double remainingAngle = 360.0 - knownSum;
    final double sumRatio = ratioParts.fold(0.0, (a, b) => a + b);
    final double degPerPart = remainingAngle / sumRatio;

    final List<double> unknownAngles =
    ratioParts.map((r) => r * degPerPart).toList();
    final double smallestUnknown = unknownAngles.reduce(math.min);
    final double largestUnknown = unknownAngles.reduce(math.max);

    final List<PieSectorData> sectors = [];
    double cumAngle = 0.0;
    for (int i = 0; i < knownAngles.length; i++) {
      final double a = knownAngles[i];
      sectors.add(PieSectorData(
        index: sectors.length,
        label: 'Known ${i + 1}',
        rawInputExpr: '${fmt(a)}°',
        percentage: (a / 360.0) * 100.0,
        angleDeg: a,
        startAngleDeg: cumAngle,
        endAngleDeg: cumAngle + a,
        workingLaTeX: '${fmt(a)}^\\circ \\; (\\text{Given})',
        isHighlight: false,
      ));
      cumAngle += a;
    }

    int smallestIdx = -1;
    for (int j = 0; j < ratioParts.length; j++) {
      final double r = ratioParts[j];
      final double a = unknownAngles[j];
      final bool isSmallest = (a - smallestUnknown).abs() < 1e-9;
      if (isSmallest && smallestIdx == -1) smallestIdx = sectors.length;
      sectors.add(PieSectorData(
        index: sectors.length,
        label: 'Ratio ${fmt(r)}',
        rawInputExpr: 'Part ${fmt(r)}/${fmt(sumRatio)}',
        percentage: (a / 360.0) * 100.0,
        angleDeg: a,
        startAngleDeg: cumAngle,
        endAngleDeg: cumAngle + a,
        workingLaTeX:
        '\\frac{${fmt(r)}}{${fmt(sumRatio)}} \\times ${fmt(remainingAngle)}^\\circ = \\mathbf{${fmt(a, maxDec: 1)}^\\circ}',
        isHighlight: true,
      ));
      cumAngle += a;
    }

    final List<PieChartStep> steps = [
      PieChartStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Subtract Sum of Known Angles From 360°',
        title: 'Step 1: Sum Known Angles (${knownAngles.map((a) => "${fmt(a)}°").join(" + ")} = ${fmt(knownSum)}°) → Remaining Angle = **\$${fmt(remainingAngle)}^\\circ\$**!',
        description:
        '• **Sum of Known Sectors:** **\$${knownAngles.map((a) => "${fmt(a)}^\\circ").join(" + ")} = ${fmt(knownSum)}^\\circ\$**.\n'
            '• **Remaining Angle Pool:** **\$360^\\circ - ${fmt(knownSum)}^\\circ = \\mathbf{${fmt(remainingAngle)}^\\circ}\$**.',
        mathLinesLaTeX: [
          '\\text{Remaining Angle} = 360^\\circ - ${fmt(knownSum)}^\\circ = \\mathbf{${fmt(remainingAngle)}^\\circ}',
        ],
        isRuleRecall: true,
      ),
      PieChartStep(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Share Remaining Angle in Ratio ${ratioParts.map((r) => fmt(r)).join(" : ")}',
        title: 'Step 2: Sum Ratio Parts (${ratioParts.map((r) => fmt(r)).join(" + ")} = ${fmt(sumRatio)}) → 1 Part = \$\\frac{${fmt(remainingAngle)}^\\circ}{${fmt(sumRatio)}} = ${fmt(degPerPart, maxDec: 1)}^\\circ\$!',
        description:
        '• **Total Ratio Parts:** **\$${ratioParts.map((r) => fmt(r)).join(" + ")} = \\mathbf{${fmt(sumRatio)}}\$**.\n'
            '• **Value of 1 Part:** **\$\\frac{${fmt(remainingAngle)}^\\circ}{${fmt(sumRatio)}} = \\mathbf{${fmt(degPerPart, maxDec: 1)}^\\circ}\$**.\n'
            '• **Remaining Sector Angles:** **\$${unknownAngles.map((a) => "${fmt(a, maxDec: 1)}^\\circ").join(", \\; ")}\$** (Smallest = **\$${fmt(smallestUnknown, maxDec: 1)}^\\circ\$**, Largest = **\$${fmt(largestUnknown, maxDec: 1)}^\\circ\$**) ✓!',
        mathLinesLaTeX: [
          for (int j = 0; j < ratioParts.length; j++)
            '\\text{Part ${fmt(ratioParts[j])}}: \\; \\frac{${fmt(ratioParts[j])}}{${fmt(sumRatio)}} \\times ${fmt(remainingAngle)}^\\circ = \\mathbf{${fmt(unknownAngles[j], maxDec: 1)}^\\circ}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Remaining-Angle Ratio Pie Chart: } ${fmt(remainingAngle)}^\\circ \\text{ in ratio } ${ratioParts.map((r) => fmt(r)).join(" : ")}';
    return PieChartResult(
      pieMode: 4,
      ruleRecallTitle: 'Sharing Remaining Pie-Chart Angles in a Given Ratio',
      ruleRecallBody:
      'First find **Remaining Angle = \$360^\\circ - \\sum(\\text{known})\$**, then multiply each ratio part by **\$\\frac{\\text{Remaining Angle}}{\\text{Sum of Ratio Parts}}\$**!',
      sectors: sectors,
      showAmountColumn: false,
      sumAnglesDeg: cumAngle,
      finalAnswersLaTeX: {
        'Remaining Angle': '\\mathbf{${fmt(remainingAngle)}^\\circ}',
        'Smallest Unknown': '\\mathbf{${fmt(smallestUnknown, maxDec: 1)}^\\circ}',
        'Largest Unknown': '\\mathbf{${fmt(largestUnknown, maxDec: 1)}^\\circ}',
        'All Remaining Angles':
        '\\mathbf{${unknownAngles.map((a) => "${fmt(a, maxDec: 1)}^\\circ").join(", \\; ")}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{Remaining Angles} = \\mathbf{${unknownAngles.map((a) => "${fmt(a, maxDec: 1)}^\\circ").join(", \\; ")}}',
      ]),
      steps: steps,
      canvasData: PieChartCanvasData(
        totalSteps: steps.length,
        chartTitle: chartTitle,
        sectors: sectors,
        defaultExplodedIndex: smallestIdx,
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Remaining} = ${fmt(remainingAngle)}^\\circ \\implies ${unknownAngles.map((a) => "${fmt(a, maxDec: 1)}^\\circ").join(", \\; ")}',
        card1Title: 'Remaining Pool',
        card1LaTeX: '\\mathbf{${fmt(remainingAngle)}^\\circ}',
        card2Title: 'Smallest Slice',
        card2LaTeX: '\\mathbf{${fmt(smallestUnknown, maxDec: 1)}^\\circ}',
        card3Title: 'Largest Slice',
        card3LaTeX: '\\mathbf{${fmt(largestUnknown, maxDec: 1)}^\\circ}',
        bottomSummaryLaTeX:
        '\\text{Remaining Angles} = \\mathbf{${unknownAngles.map((a) => "${fmt(a, maxDec: 1)}^\\circ").join(", \\; ")}}',
      ),
    );
  }
}