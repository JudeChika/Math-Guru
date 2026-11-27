import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'quadratic_graphs_models.dart';

class QuadraticGraphsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC GRAPH PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<QuadGraphPreset> examPresets = [
    QuadGraphPreset(
      chipLabel: "U-Shaped Parabola: y = x² + 2x − 5 (−4 to +3)",
      a: "1",
      signB: "+",
      b: "2",
      signC: "-",
      c: "5",
      xFrom: "-4",
      xTo: "3",
    ),
    QuadGraphPreset(
      chipLabel: "Full Graph Analysis + Line: y = 2x² − x − 10 (y=−5 & 2x²−x−6=0)",
      a: "2",
      signB: "-",
      b: "1",
      signC: "-",
      c: "10",
      xFrom: "-3",
      xTo: "3",
      queryY: "-5",
      relA: "2",
      relSignB: "-",
      relB: "1",
      relSignC: "-",
      relC: "6",
    ),
    QuadGraphPreset(
      chipLabel: "Coincident Root (Touches x-axis): y = x² − 4x + 4 (−1 to 5)",
      a: "1",
      signB: "-",
      b: "4",
      signC: "+",
      c: "4",
      xFrom: "-1",
      xTo: "5",
    ),
    QuadGraphPreset(
      chipLabel: "WAEC Rearranged Cap-Shape: y − 1 = 4x − x² (−2 to 6)",
      a: "-1",
      signB: "+",
      b: "4",
      signC: "+",
      c: "0",
      yShift: "-1",
      xFrom: "-2",
      xTo: "6",
    ),
    QuadGraphPreset(
      chipLabel: "WAEC Table & Roots: y = 3x² − 5x − 7 (−3 to 4)",
      a: "3",
      signB: "-",
      b: "5",
      signC: "-",
      c: "7",
      xFrom: "-3",
      xTo: "4",
    ),
    QuadGraphPreset(
      chipLabel: "Related Line Intersect: y = 2x² + 3x − 8 (Solve 2x²+3x−14=0)",
      a: "2",
      signB: "+",
      b: "3",
      signC: "-",
      c: "8",
      xFrom: "-4",
      xTo: "2",
      relA: "2",
      relSignB: "+",
      relB: "3",
      relSignC: "-",
      relC: "14",
    ),
    QuadGraphPreset(
      chipLabel: "Cap-Shape & y > 0 Range: y = −4x² + 4x + 3.5 (−2 to 3)",
      a: "-4",
      signB: "+",
      b: "4",
      signC: "+",
      c: "3.5",
      xFrom: "-2",
      xTo: "3",
      stepSize: "0.5",
      inequalityMode: 1,
    ),
    QuadGraphPreset(
      chipLabel: "Decimal Step (0.5): y = 2x² − 3 (−2.5 to +2.5)",
      a: "2",
      signB: "+",
      b: "0",
      signC: "-",
      c: "3",
      xFrom: "-2.5",
      xTo: "2.5",
      stepSize: "0.5",
    ),
    QuadGraphPreset(
      chipLabel: "Imaginary Roots (No x-Cut): y = x² + 2x + 3 (−4 to 2)",
      a: "1",
      signB: "+",
      b: "2",
      signC: "+",
      c: "3",
      xFrom: "-4",
      xTo: "2",
    ),
  ];

  static double _parseNum(String raw, {double def = 0.0}) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(',', '').trim();
    if (s.isEmpty) return def;
    if (s.contains('/')) {
      final List<String> p = s.split('/');
      if (p.length == 2) {
        final double n = double.parse(p[0].trim());
        final double d = double.parse(p[1].trim());
        if (d == 0) throw const FormatException('Denominator cannot be zero.');
        return n / d;
      }
    }
    return double.parse(s);
  }

  static double _parseSigned(String raw, String sign, {double def = 0.0}) {
    final String s = MathInputSanitizer.sanitize(raw).trim();
    if (s.isEmpty) return def;
    final double val = _parseNum(s);
    if (s.startsWith('-') || s.startsWith('+')) return val;
    return sign == '-' ? -val : val;
  }

  static String _fmt(double v, {int maxDec = 2}) {
    if (v.abs() < 1e-9) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static String _termTex(double c, String sym, {bool isFirst = true}) {
    if (c.abs() < 1e-9) return '';
    final String sign = c < 0 ? (isFirst ? '-' : ' - ') : (isFirst ? '' : ' + ');
    final double ac = c.abs();
    if (sym.isEmpty) return '$sign${_fmt(ac)}';
    if ((ac - 1.0).abs() < 1e-9) return '$sign$sym';
    return '$sign${_fmt(ac)}$sym';
  }

  static String _polyTex(double a, double b, double c) {
    final StringBuffer sb = StringBuffer();
    bool first = true;
    if (a.abs() >= 1e-9) {
      sb.write(_termTex(a, 'x^2', isFirst: first));
      first = false;
    }
    if (b.abs() >= 1e-9) {
      sb.write(_termTex(b, 'x', isFirst: first));
      first = false;
    }
    if (c.abs() >= 1e-9) {
      sb.write(_termTex(c, '', isFirst: first));
      first = false;
    }
    return first ? '0' : sb.toString();
  }

  static String _lineTex(double m, double k) {
    final StringBuffer sb = StringBuffer();
    bool first = true;
    if (m.abs() >= 1e-9) {
      sb.write(_termTex(m, 'x', isFirst: first));
      first = false;
    }
    if (k.abs() >= 1e-9 || first) {
      sb.write(_termTex(k, '', isFirst: first));
    }
    return sb.toString();
  }

  static String _linePlain(double m, double k) {
    if (m.abs() < 1e-9) return 'y = ${_fmt(k)}';
    final String mStr = (m.abs() - 1.0).abs() < 1e-9
        ? (m < 0 ? '−x' : 'x')
        : '${_fmt(m)}x';
    if (k.abs() < 1e-9) return 'y = $mStr';
    return 'y = $mStr ${k < 0 ? '− ${_fmt(k.abs())}' : '+ ${_fmt(k)}'}';
  }

  /// Builds the exact textbook Row-by-Row Table of Values (matching Tables 8.1 & 8.2!).
  static String _buildTextbookTableLaTeX({
    required double a,
    required double b,
    required double c,
    required List<({double x, double ax2, double bx, double c, double y})> rows,
  }) {
    final String colSpec = '|c|${List.filled(rows.length, 'c').join('|')}|';
    final String ax2Lbl = _termTex(a, 'x^2', isFirst: true);
    final String bxLbl = _termTex(b, 'x', isFirst: true);
    final bool hasB = b.abs() >= 1e-9;
    final bool hasC = c.abs() >= 1e-9;

    final StringBuffer sb = StringBuffer();
    sb.write('\\begin{array}{$colSpec} \\hline ');
    sb.write('\\textbf{x} & ${rows.map((r) => '\\textbf{${_fmt(r.x)}}').join(' & ')} \\\\ \\hline ');
    sb.write('$ax2Lbl & ${rows.map((r) => _fmt(r.ax2)).join(' & ')} \\\\ \\hline ');
    if (hasB) {
      sb.write('$bxLbl & ${rows.map((r) => _fmt(r.bx)).join(' & ')} \\\\ \\hline ');
    }
    if (hasC) {
      sb.write('${_fmt(c)} & ${rows.map((r) => _fmt(r.c)).join(' & ')} \\\\ \\hline ');
    }
    sb.write('\\mathbf{y} & ${rows.map((r) => '\\mathbf{${_fmt(r.y)}}').join(' & ')} \\\\ \\hline ');
    sb.write('\\end{array}');
    return sb.toString();
  }

  static List<double> _solveRealQuad(double a, double b, double c) {
    final double disc = b * b - 4 * a * c;
    if (disc < -1e-9) return [];
    if (disc.abs() <= 1e-9) return [-b / (2 * a)];
    final double sd = math.sqrt(disc);
    final double r1 = (-b - sd) / (2 * a);
    final double r2 = (-b + sd) / (2 * a);
    final List<double> out = [r1, r2]..sort();
    return out;
  }

  // ===========================================================================
  // MASTER SOLVER
  // ===========================================================================
  static QuadGraphResult solve({
    required String aRaw,
    String signB = '+',
    required String bRaw,
    String signC = '+',
    required String cRaw,
    String yShiftRaw = '',
    required String xFromRaw,
    required String xToRaw,
    String stepSizeRaw = '1',
    String queryYRaw = '',
    String relARaw = '',
    String relSignB = '+',
    String relBRaw = '',
    String relSignC = '+',
    String relCRaw = '',
    int inequalityMode = 0,
  }) {
    try {
      final double a = _parseNum(aRaw, def: 1.0);
      if (a.abs() < 1e-9) {
        throw const FormatException(
          'Coefficient a (of x²) cannot be 0 in a quadratic graph!',
        );
      }
      final double b = _parseSigned(bRaw, signB, def: 0.0);
      final double cInput = _parseSigned(cRaw, signC, def: 0.0);
      final double yShift = yShiftRaw.trim().isEmpty
          ? 0.0
          : _parseNum(yShiftRaw, def: 0.0);

      // If input was y + yShift = a*x^2 + b*x + cInput, then y = a*x^2 + b*x + (cInput - yShift)
      final bool hasYShift = yShift.abs() >= 1e-9;
      final double c = cInput - yShift;

      final double xStart = _parseNum(xFromRaw, def: -3.0);
      final double xEnd = _parseNum(xToRaw, def: 3.0);
      final double step = _parseNum(stepSizeRaw, def: 1.0);
      if (step <= 0) {
        throw const FormatException('Step size must be a positive number (e.g. 1 or 0.5).');
      }
      if (xEnd <= xStart) {
        throw const FormatException(
          'The ending x value ("To x") must be greater than the starting x value ("From x").',
        );
      }

      final int count = ((xEnd - xStart) / step).round() + 1;
      if (count > 21) {
        throw const FormatException(
          'Too many table columns (max 21). Please narrow the x-range or use Step Size = 1.',
        );
      }

      // Generate complete Table of Values
      final List<({double x, double ax2, double bx, double c, double y})> tableRows = [];
      final List<({double x, double y})> plotPoints = [];
      for (int i = 0; i < count; i++) {
        final double x = double.parse((xStart + i * step).toStringAsFixed(4));
        final double ax2 = a * x * x;
        final double bx = b * x;
        final double y = ax2 + bx + c;
        tableRows.add((x: x, ax2: ax2, bx: bx, c: c, y: y));
        plotPoints.add((x: x, y: y));
      }

      final String polyLaTeX = _polyTex(a, b, c);
      final String curveEqLaTeX = 'y = $polyLaTeX';
      final bool isUShape = a > 0;
      final String shapeName =
      isUShape ? 'U-shaped (cup-shaped)' : '∩-shaped (cap-shaped)';
      final String extremumWord = isUShape ? 'Minimum' : 'Maximum';

      // Turning Point (Vertex) & Axis of Symmetry
      final double symX = -b / (2 * a);
      final double vertexY = a * symX * symX + b * symX + c;
      final String symXStr = _fmt(symX, maxDec: 2);
      final String vertYStr = _fmt(vertexY, maxDec: 2);
      final String rangeLaTeX =
      isUShape ? 'y \\ge $vertYStr' : 'y \\le $vertYStr';

      // Roots (y = 0) & Discriminant
      final double disc = b * b - 4 * a * c;
      final List<double> roots = _solveRealQuad(a, b, c);
      String rootNaturePlain;
      String rootsLaTeX;
      if (roots.length == 2) {
        rootNaturePlain =
        'Two distinct real roots (the curve **cuts** the x-axis at 2 points!)';
        rootsLaTeX =
        'x \\approx ${_fmt(roots[0], maxDec: 1)} \\text{ or } ${_fmt(roots[1], maxDec: 1)}';
      } else if (roots.length == 1) {
        rootNaturePlain =
        'Coincident / repeated root (the curve just **touches** the x-axis at 1 point!)';
        rootsLaTeX = 'x = ${_fmt(roots[0], maxDec: 2)} \\; (\\text{twice})';
      } else {
        rootNaturePlain =
        'Imaginary / No real roots (the curve stays completely ${isUShape ? 'above' : 'below'} the x-axis and NEVER touches it!)';
        rootsLaTeX = '\\text{No real roots (Imaginary)}';
      }

      // Recommended WAEC Graph Paper Scale
      final double yMinData = tableRows.map((r) => r.y).reduce(math.min);
      final double yMaxData = tableRows.map((r) => r.y).reduce(math.max);
      final double ySpan = math.max(yMaxData - yMinData, 4.0);
      final int yUnitPer2Cm = ySpan <= 16 ? 2 : (ySpan <= 40 ? 5 : 10);
      final String scaleNote =
          'Recommended Scale: 2 cm = ${_fmt(step)} unit on x-axis, 2 cm = $yUnitPer2Cm units on y-axis';

      final List<QuadGraphStep> steps = [];
      final List<String> workings = [
        '\\textbf{Graph of Quadratic Function: } $curveEqLaTeX \\quad (${_fmt(xStart)} \\le x \\le ${_fmt(xEnd)})',
        '',
      ];
      int stepNo = 1;

      // -----------------------------------------------------------------------
      // STEP 1: REARRANGE (IF NEEDED) & PREDICT THE PARABOLA SHAPE
      // -----------------------------------------------------------------------
      final String origRelLaTeX = hasYShift
          ? 'y ${yShift < 0 ? '- ${_fmt(yShift.abs())}' : '+ ${_fmt(yShift)}'} = ${_polyTex(a, b, cInput)}'
          : curveEqLaTeX;

      steps.add(
        QuadGraphStep(
          title: 'Step $stepNo: ${hasYShift ? 'Make \$y\$ the Subject & ' : ''}Predict the Shape of the Curve',
          description:
          '${hasYShift ? '• **Rearrange First:** Move **\$${yShift < 0 ? '- ${_fmt(yShift.abs())}' : '+ ${_fmt(yShift)}'}\$** across to the RHS (flipping its sign!) so \$y\$ stands alone: **\$$curveEqLaTeX\$**.\n' : ''}'
              '• Compare with \$y = ax^2 + bx + c\$: here **\$a = ${_fmt(a)}\$**, **\$b = ${_fmt(b)}\$**, and **\$c = ${_fmt(c)}\$**.\n'
              '• **Shape Rule:** Because **\$a = ${_fmt(a)}\$** is **${isUShape ? 'POSITIVE (> 0)' : 'NEGATIVE (< 0)'}**, the parabola opens **${isUShape ? 'UPWARD — $shapeName' : 'DOWNWARD — $shapeName'}**, so it has a **$extremumWord** value!',
          mathLinesLaTeX: [
            if (hasYShift) origRelLaTeX,
            curveEqLaTeX,
            'a = ${_fmt(a)} ${isUShape ? '> 0 \\implies \\text{U-shape (Minimum)}' : '< 0 \\implies \\cap\\text{-shape (Maximum)}'}',
          ],
        ),
      );
      workings.addAll([
        if (hasYShift) '$origRelLaTeX \\implies $curveEqLaTeX',
        'a = ${_fmt(a)}, \\quad b = ${_fmt(b)}, \\quad c = ${_fmt(c)} \\quad (${isUShape ? '\\text{U-shaped, Minimum}' : '\\cap\\text{-shaped, Maximum}'})',
        '',
      ]);
      stepNo++;

      // -----------------------------------------------------------------------
      // STEP 2: WORKED SAMPLE TABLE CALCULATIONS (SIGN-TRAP PROTECTION!)
      // -----------------------------------------------------------------------
      final sampleFirst = tableRows.first;
      final sampleLast = tableRows.last;
      final sampleZero = tableRows.firstWhere(
            (r) => r.x.abs() < 1e-9,
        orElse: () => tableRows[tableRows.length ~/ 2],
      );

      String sampleCalcLine(({double x, double ax2, double bx, double c, double y}) r) {
        final String xs = _fmt(r.x);
        final String xSqVal = _fmt(r.x * r.x);
        final String bTermStr = b.abs() < 1e-9
            ? ''
            : ' ${b < 0 ? '- ${_fmt(b.abs())}' : '+ ${_fmt(b)}'}($xs)';
        final String cTermStr =
        c.abs() < 1e-9 ? '' : ' ${c < 0 ? '- ${_fmt(c.abs())}' : '+ ${_fmt(c)}'}';
        final String evalStr =
            '${_fmt(r.ax2)}${b.abs() < 1e-9 ? '' : (r.bx < 0 ? ' - ${_fmt(r.bx.abs())}' : ' + ${_fmt(r.bx)}')}${c.abs() < 1e-9 ? '' : (r.c < 0 ? ' - ${_fmt(r.c.abs())}' : ' + ${_fmt(r.c)}')}';
        return '\\text{When } x = $xs: \\; y = ${_fmt(a)}($xs)^2$bTermStr$cTermStr = ${_fmt(a)}($xSqVal)$bTermStr$cTermStr = $evalStr = \\mathbf{${_fmt(r.y)}}';
      }

      steps.add(
        QuadGraphStep(
          title: 'Step $stepNo: Sample Calculations for the Table of Values (Watch Negative Signs!)',
          description:
          '• **Watch Out (Biggest Graph Table Mistake!):** When substituting a **negative** \$x\$ (like \$x = ${_fmt(sampleFirst.x)}\$), squaring it ALWAYS gives a **POSITIVE** number: **\$(${_fmt(sampleFirst.x)})^2 = +${_fmt(sampleFirst.x * sampleFirst.x)}\$**!\n'
              '• Follow **BODMAS**: square \$x\$ FIRST, then multiply by \$a\$, then add \$bx\$ and \$c\$. Here are 3 sample rows worked out completely:',
          mathLinesLaTeX: [
            sampleCalcLine(sampleFirst),
            if (sampleZero.x != sampleFirst.x && sampleZero.x != sampleLast.x)
              sampleCalcLine(sampleZero),
            sampleCalcLine(sampleLast),
          ],
        ),
      );
      stepNo++;

      // -----------------------------------------------------------------------
      // STEP 3: COMPLETE TEXTBOOK TABLE OF VALUES
      // -----------------------------------------------------------------------
      final String tableLaTeX = _buildTextbookTableLaTeX(
        a: a,
        b: b,
        c: c,
        rows: tableRows,
      );

      steps.add(
        QuadGraphStep(
          title: 'Step $stepNo: Complete Row-by-Row Table of Values & Choose Graph Scale',
          description:
          '• Fill each row carefully, then **add downwards** in every column to get the bottom **\$y\$** row!\n'
              '• **$scaleNote.** Plot each \$(x, y)\$ pair as a small cross/dot and join them with one **smooth freehand curve** (never use a ruler between points!).',
          mathLinesLaTeX: [tableLaTeX],
        ),
      );
      workings.addAll([
        '\\textbf{Table of Values for } $curveEqLaTeX:',
        tableLaTeX,
        '',
      ]);
      stepNo++;

      // -----------------------------------------------------------------------
      // STEP 4: AXIS OF SYMMETRY, MINIMUM/MAXIMUM VALUE & RANGE
      // -----------------------------------------------------------------------
      steps.add(
        QuadGraphStep(
          title: 'Step $stepNo: Find Axis of Symmetry, $extremumWord Value & Range',
          description:
          '• **Axis of Symmetry:** The vertical mirror line cutting the parabola into two identical halves is given by **\$x = \\frac{-b}{2a}\$**.\n'
              '• **$extremumWord Value:** Plug **\$x = $symXStr\$** into \$$curveEqLaTeX\$ to get the exact ${isUShape ? 'lowest' : 'highest'} point on the curve: **\$y = $vertYStr\$**!\n'
              '• **Range of the Function:** Since the curve NEVER goes ${isUShape ? 'below' : 'above'} **\$$vertYStr\$**, every output value satisfies **\$$rangeLaTeX\$**!',
          mathLinesLaTeX: [
            '\\text{Axis of Symmetry: } x = \\frac{-b}{2a} = \\frac{-(${_fmt(b)})}{2(${_fmt(a)})} = \\mathbf{$symXStr}',
            '\\text{$extremumWord } y = ${_fmt(a)}($symXStr)^2 ${b < 0 ? '- ${_fmt(b.abs())}' : '+ ${_fmt(b)}'}($symXStr) ${c < 0 ? '- ${_fmt(c.abs())}' : '+ ${_fmt(c)}'} = \\mathbf{$vertYStr}',
            '\\text{Turning Point (Vertex)} = \\mathbf{($symXStr, \\; $vertYStr)}, \\qquad \\text{Range: } \\mathbf{$rangeLaTeX}',
          ],
        ),
      );
      workings.addAll([
        '\\text{Axis of Symmetry: } x = \\frac{-b}{2a} = \\mathbf{$symXStr}',
        '\\text{$extremumWord Value: } y = \\mathbf{$vertYStr} \\quad \\implies \\quad \\text{Range: } \\mathbf{$rangeLaTeX}',
        '',
      ]);
      stepNo++;

      // -----------------------------------------------------------------------
      // STEP 5: READING ROOTS (y = 0) & y-INTERCEPT (x = 0) FROM THE GRAPH
      // -----------------------------------------------------------------------
      steps.add(
        QuadGraphStep(
          title: 'Step $stepNo: Read the Roots (\$y = 0\$) & \$y\$-Intercept (\$x = 0\$)',
          description:
          '• **\$y\$-Intercept (When \$x = 0\$):** Putting \$x = 0\$ leaves **\$y = ${_fmt(c)}\$**, so the curve crosses the vertical \$y\$-axis at **\$(0, ${_fmt(c)})\$**.\n'
              '• **Roots of \$$polyLaTeX = 0\$:** Look along the horizontal **\$x\$-axis** (where \$y = 0\$) and read the exact \$x\$-values where the curve meets it!\n'
              '• **Classification:** Discriminant \$\\Delta = b^2 - 4ac = ${_fmt(disc)}\$ → $rootNaturePlain',
          mathLinesLaTeX: [
            '\\text{When } x = 0: \\quad y = \\mathbf{${_fmt(c)}} \\; (\\text{y-intercept})',
            '\\Delta = (${_fmt(b)})^2 - 4(${_fmt(a)})(${_fmt(c)}) = ${_fmt(disc)}',
            '\\text{Roots of } $polyLaTeX = 0: \\quad \\mathbf{$rootsLaTeX}',
          ],
        ),
      );
      workings.addAll([
        '\\text{y-intercept (at } x = 0\\text{)}: \\; y = \\mathbf{${_fmt(c)}}',
        '\\text{Roots (where curve cuts x-axis)}: \\; \\mathbf{$rootsLaTeX}',
      ]);
      stepNo++;

      final Map<String, String> finalAnswers = {
        'Turning Point ($extremumWord)':
        '\\mathbf{y = $vertYStr} \\; \\text{at } x = $symXStr',
        'Axis of Symmetry': '\\mathbf{x = $symXStr}',
        'Range': '\\mathbf{$rangeLaTeX}',
        'Roots ($polyLaTeX = 0)': '\\mathbf{$rootsLaTeX}',
      };

      // -----------------------------------------------------------------------
      // STEP 6 (OPTIONAL): FIND x WHEN y = queryY
      // -----------------------------------------------------------------------
      double? qYVal;
      List<double> qYRoots = [];
      if (queryYRaw.trim().isNotEmpty) {
        qYVal = _parseNum(queryYRaw);
        qYRoots = _solveRealQuad(a, b, c - qYVal);
        final String qYStr = _fmt(qYVal);
        final String qYAnsTex = qYRoots.isEmpty
            ? '\\text{No real } x \\text{ (line } y = $qYStr \\text{ misses curve)}'
            : (qYRoots.length == 1
            ? 'x = ${_fmt(qYRoots[0], maxDec: 2)}'
            : 'x \\approx ${_fmt(qYRoots[0], maxDec: 1)} \\text{ and } ${_fmt(qYRoots[1], maxDec: 1)}');

        steps.add(
          QuadGraphStep(
            title: 'Step $stepNo: Read the Values of \$x\$ When \$y = $qYStr\$',
            description:
            '• **How to Read From Your Graph:** Locate **\$y = $qYStr\$** on the vertical \$y\$-axis, draw a horizontal dashed line across until it hits the curve, then drop vertically to the \$x\$-axis to read off the \$x\$-value(s)!\n'
                '• ${qYRoots.isEmpty ? 'Because **\$$qYStr\$** lies outside the range **\$$rangeLaTeX\$**, the line does NOT touch the curve!' : 'Reading both intersection points gives **\$$qYAnsTex\$**!'}',
            mathLinesLaTeX: [
              '$polyLaTeX = $qYStr',
              '\\therefore \\; \\mathbf{$qYAnsTex}',
            ],
          ),
        );
        workings.addAll([
          '',
          '\\textbf{Values of } x \\textbf{ when } y = $qYStr: \\; \\mathbf{$qYAnsTex}',
        ]);
        finalAnswers['x when y = $qYStr'] = '\\mathbf{$qYAnsTex}';
        stepNo++;
      }

      // -----------------------------------------------------------------------
      // STEP 7 (OPTIONAL): SOLVE RELATED EQUATION USING THE DRAWN GRAPH!
      // Example 16c: Curve y = 2x² - x - 10; solve 2x² - x - 6 = 0 -> subtract 4 -> y = -4!
      // Also supports slanted line y = mx + k if relB != b (when relA / a = scale s)!
      // -----------------------------------------------------------------------
      bool hasRelatedLine = false;
      double relM = 0.0;
      double relK = 0.0;
      String relLineLabel = '';
      List<({double x, double y})> relIntersections = [];

      if (relARaw.trim().isNotEmpty) {
        final double rA = _parseNum(relARaw);
        final double rB = _parseSigned(relBRaw, relSignB, def: 0.0);
        final double rC = _parseSigned(relCRaw, relSignC, def: 0.0);
        if (rA.abs() < 1e-9) {
          throw const FormatException(
            'Related equation must have a non-zero x² coefficient.',
          );
        }

        // Scale related equation so its x² coefficient matches the plotted curve's `a`:
        // (a/rA) * (rA*x² + rB*x + rC) = 0  =>  a*x² + sB*x + sC = 0
        // Rewrite as:  a*x² + b*x + c = (b - sB)*x + (c - sC)  =>  y = relM*x + relK
        final double scale = a / rA;
        final double sB = rB * scale;
        final double sC = rC * scale;
        relM = b - sB;
        relK = c - sC;
        hasRelatedLine = true;
        relLineLabel = _linePlain(relM, relK);

        final List<double> rRoots = _solveRealQuad(rA, rB, rC);
        for (final double rx in rRoots) {
          relIntersections.add((x: rx, y: a * rx * rx + b * rx + c));
        }

        final String relEqTex = '${_polyTex(rA, rB, rC)} = 0';
        final String lineTex = 'y = ${_lineTex(relM, relK)}';
        final String rRootsTex = rRoots.isEmpty
            ? '\\text{No real roots (line misses curve)}'
            : (rRoots.length == 1
            ? 'x = ${_fmt(rRoots[0], maxDec: 2)}'
            : 'x \\approx ${_fmt(rRoots[0], maxDec: 1)} \\text{ and } ${_fmt(rRoots[1], maxDec: 1)}');

        final String diffVerb = relM.abs() < 1e-9
            ? (relK < 0
            ? 'Subtract **\$${_fmt(relK.abs())}\$** from'
            : 'Add **\$${_fmt(relK)}\$** to')
            : 'Add **\$${_lineTex(relM, relK)}\$** to';

        steps.add(
          QuadGraphStep(
            title: 'Step $stepNo: Solve Related Equation \$$relEqTex\$ Using Your Graph',
            description:
            '• **The Golden Graph-Line Trick:** Never draw a brand new parabola! Instead, adjust **BOTH** sides of \$$relEqTex\$ until the Left-Hand Side looks **100% identical** to our plotted curve **\$$polyLaTeX\$**!\n'
                '• ${(scale - 1.0).abs() > 1e-9 ? 'First scale the equation by **\$${_fmt(scale)}\$** so the \$x^2\$ terms match, then ' : ''}$diffVerb **BOTH** sides — the Right-Hand Side immediately tells you the straight line to draw on your graph: **\$$lineTex\$**!\n'
                '• Draw the red dashed line **\$$lineTex\$** across your graph and read the \$x\$-values where it meets the parabola: **\$$rRootsTex\$**!',
            mathLinesLaTeX: [
              '\\text{Target Equation: } $relEqTex',
              '\\text{Make LHS match } $polyLaTeX:',
              '$polyLaTeX = ${_lineTex(relM, relK)}',
              '\\implies \\text{Draw the straight line } \\mathbf{$lineTex}',
              '\\therefore \\; \\mathbf{$rRootsTex}',
            ],
          ),
        );
        workings.addAll([
          '',
          '\\textbf{Solving Related Equation } $relEqTex \\textbf{ Graphically:}',
          '$polyLaTeX = ${_lineTex(relM, relK)} \\implies \\text{Draw } $lineTex',
          '\\therefore \\; \\mathbf{$rRootsTex}',
        ]);
        finalAnswers['Related ($relEqTex)'] = '\\mathbf{$rRootsTex}';
        stepNo++;
      }

      // -----------------------------------------------------------------------
      // STEP 8 (OPTIONAL): RANGE OF x WHERE y > 0 OR y < 0
      // -----------------------------------------------------------------------
      if (inequalityMode == 1 || inequalityMode == 2) {
        final bool wantPositive = inequalityMode == 1;
        final String ineqSym = wantPositive ? '>' : '<';
        final String posWord = wantPositive ? 'ABOVE' : 'BELOW';
        String intervalLaTeX;

        if (roots.length == 2) {
          final String r1S = _fmt(roots[0], maxDec: 1);
          final String r2S = _fmt(roots[1], maxDec: 1);
          // U-shape (a > 0): y < 0 is BETWEEN roots, y > 0 is OUTSIDE roots.
          // Cap-shape (a < 0): y > 0 is BETWEEN roots, y < 0 is OUTSIDE roots.
          final bool isBetween = (isUShape && !wantPositive) || (!isUShape && wantPositive);
          intervalLaTeX = isBetween
              ? '$r1S < x < $r2S'
              : 'x < $r1S \\text{ or } x > $r2S';
        } else if (roots.length == 1) {
          final String rS = _fmt(roots[0], maxDec: 2);
          final bool alwaysMatches = (isUShape && wantPositive) || (!isUShape && !wantPositive);
          intervalLaTeX = alwaysMatches
              ? '\\text{All real } x \\neq $rS'
              : '\\text{No real values of } x';
        } else {
          final bool alwaysMatches = (isUShape && wantPositive) || (!isUShape && !wantPositive);
          intervalLaTeX = alwaysMatches
              ? '\\text{All real values of } x'
              : '\\text{No real values of } x';
        }

        steps.add(
          QuadGraphStep(
            title: 'Step $stepNo: Read the Range of \$x\$ Where \$$polyLaTeX $ineqSym 0\$',
            description:
            '• **Visual Meaning:** Asking where **\$y $ineqSym 0\$** simply means: *"For which values of \$x\$ does the curve sit **$posWord** the horizontal \$x\$-axis?"*\n'
                '• Look at the shaded region along the \$x\$-axis on the graph: **\$$intervalLaTeX\$**!',
            mathLinesLaTeX: [
              '$polyLaTeX $ineqSym 0',
              '\\therefore \\; \\mathbf{$intervalLaTeX}',
            ],
          ),
        );
        finalAnswers['Range ($polyLaTeX $ineqSym 0)'] = '\\mathbf{$intervalLaTeX}';
      }

      return QuadGraphResult(
        finalAnswersLaTeX: finalAnswers,
        workingsLaTeX: workings,
        steps: steps,
        canvasData: QuadGraphCanvasData(
          a: a,
          b: b,
          c: c,
          xMin: xStart,
          xMax: xEnd,
          tablePoints: plotPoints,
          axisOfSymmetry: symX,
          vertexY: vertexY,
          roots: roots,
          queryY: qYVal,
          queryYIntersections: qYRoots,
          hasRelatedLine: hasRelatedLine,
          relLineM: relM,
          relLineK: relK,
          relLineLabelPlain: relLineLabel,
          relIntersections: relIntersections,
          inequalityMode: inequalityMode,
          recommendedScaleNote: scaleNote,
          headerLaTeX: '\\text{Quadratic Graph: } $curveEqLaTeX',
          subHeaderLaTeX:
          '\\text{Vertex: } ($symXStr, \\; $vertYStr) \\quad | \\quad \\text{Roots: } $rootsLaTeX',
          card1Title: 'Axis of Sym.',
          card1LaTeX: 'x = $symXStr',
          card2Title: '$extremumWord Value',
          card2LaTeX: 'y = $vertYStr',
          card3Title: 'y-Intercept',
          card3LaTeX: '(0, \\; ${_fmt(c)})',
          bottomSummaryLaTeX:
          '\\text{Range: } $rangeLaTeX \\quad | \\quad \\text{Roots: } \\mathbf{$rootsLaTeX}',
        ),
      );
    } catch (e) {
      return QuadGraphResult.error(
        message: e is FormatException
            ? e.message
            : 'Please check your quadratic coefficients and x-range and try again.',
      );
    }
  }
}