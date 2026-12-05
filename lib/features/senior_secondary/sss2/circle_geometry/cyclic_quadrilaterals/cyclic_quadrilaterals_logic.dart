import '../../../../../core/widgets/math_input_kit.dart';
import 'cyclic_quadrilaterals_models.dart';

class CyclicQuadLogic {
  static const double _eps = 1e-9;

  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 2.3, Ex. 2d & p. 34)
  // ===========================================================================
  static const List<CyclicQuadPreset> examPresets = [
    // Worked Examples, Formal Proofs & Chapter 2 Summary
    CyclicQuadPreset(
      chipLabel: "Example 5: Diameter CE, A^BC = 127° → AĈE = 37°",
      toolMode: 2,
      subOption: 0,
      p1: "127",
    ),
    CyclicQuadPreset(
      chipLabel: "Example 6: Ext. X^PS = 77°, PŜO = 68° → P^QO = 35°",
      toolMode: 1,
      subOption: 1,
      p1: "77",
      p2: "68",
    ),
    CyclicQuadPreset(
      chipLabel: "Theorem 14 Proof: Opposite Angles = 180°",
      toolMode: 5,
      subOption: 0,
    ),
    CyclicQuadPreset(
      chipLabel: "Exterior Angle Corollary Proof: BĈX = BÂD",
      toolMode: 5,
      subOption: 1,
    ),
    CyclicQuadPreset(
      chipLabel: "Chapter 2 Summary: All 5 Circle Theorems (p. 34)",
      toolMode: 5,
      subOption: 2,
    ),

    // Exercise 2d Practice Variations
    CyclicQuadPreset(
      chipLabel: "Opposite & Ext. Angle: BÂD = 82° → BĈD = 98°, Ext. = 82°",
      toolMode: 0,
      subOption: 0,
      p1: "82",
    ),
    CyclicQuadPreset(
      chipLabel: "Produced Side △ADE: A^BC = 102°, AÊD = 47° → EÂD = 31°",
      toolMode: 0,
      subOption: 1,
      p1: "102",
      p2: "47",
    ),
    CyclicQuadPreset(
      chipLabel: "Exterior Triangle Apex: Opp. Angles 62° & 85° → Apex = 33°",
      toolMode: 0,
      subOption: 2,
      p1: "62",
      p2: "85",
    ),
    CyclicQuadPreset(
      chipLabel: "Central Angle BÔD = 126° → A = 63°, C = 117°",
      toolMode: 1,
      subOption: 0,
      p1: "126",
    ),
    CyclicQuadPreset(
      chipLabel: "Semicircle Cyclic Quad: Diameter AB, A^BD = 16° → BĈD = 106°",
      toolMode: 2,
      subOption: 1,
      p1: "16",
    ),
    CyclicQuadPreset(
      chipLabel: "Cyclic Trapezium (AB ∥ DC): AĈD = 35°, D^BC = 72°",
      toolMode: 3,
      p1: "35",
      p2: "72",
    ),
    CyclicQuadPreset(
      chipLabel: "Algebraic Opp. Angles: (3x + 15)° + (2x + 35)° = 180°",
      toolMode: 4,
      subOption: 0,
      p1: "3x + 15",
      p2: "2x + 35",
    ),
    CyclicQuadPreset(
      chipLabel: "WAEC Exterior Triangle: Â = 2x°, Ext. B = 60°, Ê = x° → x = 40°",
      toolMode: 4,
      subOption: 1,
      p1: "2x + x",
      p2: "120",
    ),
  ];

  // ===========================================================================
  // FORMATTING & FULL-STEP PROTOCOL HELPERS
  // ===========================================================================

  static String fmt(double value, {int decimals = 2}) {
    if (value.isNaN || value.isInfinite) return '0';
    if ((value - value.roundToDouble()).abs() < 1e-7) {
      return value.round().toString();
    }
    String fixed = value.toStringAsFixed(decimals);
    if (fixed.contains('.')) {
      fixed = fixed.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return fixed;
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
        .replaceAll('**', '')
        .trim();

    final RegExp mathReg = RegExp(r'\$([^$]+)\$');
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|°|∠|⊥|∥|△|≡|∴)');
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
          case '✓':
            out.write(' \\checkmark ');
            break;
          case '°':
            out.write('^\\circ');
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
          case '△':
            out.write('\\triangle ');
            break;
          case '≡':
            out.write(' \\equiv ');
            break;
          case '∴':
            out.write('\\therefore ');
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

  static String _ensurePureLaTeX(String tex) {
    return tex
        .replaceAll('°', '^\\circ')
        .replaceAll('∠', '\\angle ')
        .replaceAll('⊥', ' \\perp ')
        .replaceAll('∥', ' \\parallel ')
        .replaceAll('△', '\\triangle ')
        .replaceAll('≡', ' \\equiv ')
        .replaceAll('∴', '\\therefore ')
        .replaceAll('×', ' \\times ')
        .replaceAll('÷', ' \\div ')
        .replaceAll('≈', ' \\approx ')
        .replaceAll('−', '-');
  }

  static String _ruleReasonToLaTeX(String reason) {
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|°|∠|⊥|∥|△|≡|∴)');
    final StringBuffer out = StringBuffer();
    int p = 0;
    for (final RegExpMatch sm in symReg.allMatches(reason)) {
      if (sm.start > p) {
        final String sub = reason.substring(p, sm.start);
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
        case '✓':
          out.write(' \\checkmark ');
          break;
        case '°':
          out.write('^\\circ');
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
        case '△':
          out.write('\\triangle ');
          break;
        case '≡':
          out.write(' \\equiv ');
          break;
        case '∴':
          out.write('\\therefore ');
          break;
      }
      p = sm.end;
    }
    if (p < reason.length) {
      final String tail = reason.substring(p);
      if (tail.isNotEmpty) out.write('\\text{${_escTexText(tail)}}');
    }
    return out.toString();
  }

  /// Builds the complete, unabridged mathematical working for Section 3
  /// ("Exam-Ready Solution Protocol"), printing Given Information, every
  /// Step Title, its Rule/Reason, and every indented mathematical equation
  /// line by line so young SS2 students can follow effortlessly.
  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<CyclicQuadStep> steps,
      List<String> summaryLines,
      ) {
    final List<String> lines = [
      _ensurePureLaTeX(headerTex),
    ];

    if (givenSummaryItems.isNotEmpty) {
      lines.add('');
      lines.add('\\textbf{Given Information:}');
      for (final g in givenSummaryItems) {
        lines.add('\\bullet \\; ${_ruleReasonToLaTeX(g)}');
      }
    }

    for (final st in steps) {
      lines.add('');
      lines.add(
        '\\textbf{Step ${st.stepNumber}:} \\; ${_richTitleToLaTeX(st.title)}',
      );
      lines.add(
        '\\quad \\textit{Rule / Reason: } ${_ruleReasonToLaTeX(st.ruleUsed)}',
      );
      for (final mLine in st.mathLinesLaTeX) {
        final String trimmed = mLine.trim();
        if (trimmed.isNotEmpty) {
          lines.add('\\qquad ${_ensurePureLaTeX(trimmed)}');
        }
      }
    }

    lines.add('');
    for (final sLine in summaryLines) {
      if (sLine.trim().isNotEmpty) {
        lines.add(_ensurePureLaTeX(sLine.trim()));
      }
    }
    return lines;
  }

  static double _parseAngle(
      String raw,
      String fieldName, {
        double minExclusive = 0.0,
        double maxExclusive = 180.0,
      }) {
    final String cleaned = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll('deg', '')
        .replaceAll(',', '')
        .trim();
    if (cleaned.isEmpty) {
      throw FormatException('Please enter a value in degrees for $fieldName.');
    }
    final double? val = double.tryParse(cleaned);
    if (val == null || val.isNaN || val.isInfinite) {
      throw FormatException('"$raw" is not a valid angle for $fieldName.');
    }
    if (val <= minExclusive + _eps || val >= maxExclusive - _eps) {
      throw FormatException(
        '$fieldName must be strictly between ${fmt(minExclusive)}° and ${fmt(maxExclusive)}° (you entered ${fmt(val)}°).',
      );
    }
    return val;
  }

  static ({double a, double b, String cleanTex}) _parseLinearExpr(
      String raw,
      String label,
      ) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll('(', '')
        .replaceAll(')', '')
        .replaceAll(' ', '')
        .toLowerCase();
    if (s.isEmpty) {
      throw FormatException('Please enter an expression in x for $label.');
    }
    if (s.contains('x^') || s.contains('x²')) {
      throw FormatException(
        'Please enter a linear expression in x (e.g. 3x + 15) for $label.',
      );
    }

    s = s.replaceAll('-', '+-');
    final List<String> terms =
    s.split('+').where((t) => t.trim().isNotEmpty).toList();

    double a = 0.0;
    double b = 0.0;
    for (final t in terms) {
      if (t.endsWith('x')) {
        final String coeffPart = t.substring(0, t.length - 1);
        if (coeffPart.isEmpty || coeffPart == '+') {
          a += 1.0;
        } else if (coeffPart == '-') {
          a -= 1.0;
        } else {
          final double? c = double.tryParse(coeffPart);
          if (c == null) {
            throw FormatException('Could not parse term "$t" in $label.');
          }
          a += c;
        }
      } else {
        final double? c = double.tryParse(t);
        if (c == null) {
          throw FormatException('Could not parse term "$t" in $label.');
        }
        b += c;
      }
    }

    final String aStr = (a - 1.0).abs() < _eps
        ? 'x'
        : ((a + 1.0).abs() < _eps
        ? '-x'
        : (a.abs() < _eps ? '' : '${fmt(a)}x'));
    String cleanTex;
    if (aStr.isEmpty) {
      cleanTex = fmt(b);
    } else if (b.abs() < _eps) {
      cleanTex = aStr;
    } else if (b > 0) {
      cleanTex = '$aStr + ${fmt(b)}';
    } else {
      cleanTex = '$aStr - ${fmt(b.abs())}';
    }

    return (a: a, b: b, cleanTex: cleanTex);
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================

  static CyclicQuadResult solve({
    required int toolMode,
    int subOption = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
  }) {
    try {
      switch (toolMode) {
        case 0:
          return _solveOppositeAndExterior(
            variant: subOption,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 1:
          return _solveCyclicWithCentre(
            variant: subOption,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 2:
          return _solveCyclicWithSemicircle(
            variant: subOption,
            p1Raw: p1Raw,
          );
        case 3:
          return _solveCyclicTrapezium(
            acdRaw: p1Raw,
            dbcRaw: p2Raw,
          );
        case 4:
          return _solveAlgebraicCyclicQuad(
            variant: subOption,
            expr1Raw: p1Raw,
            expr2Raw: p2Raw,
          );
        case 5:
          return _solveProofOrSummary(variant: subOption);
        default:
          return CyclicQuadResult.error(
            toolMode: toolMode,
            message: 'Unknown Cyclic Quadrilaterals tool mode.',
          );
      }
    } catch (e) {
      return CyclicQuadResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: OPPOSITE ANGLES & EXTERIOR ANGLE OF A CYCLIC QUADRILATERAL
  // ===========================================================================

  static CyclicQuadResult _solveOppositeAndExterior({
    required int variant, // 0 = single interior angle BÂD, 1 = Ex. 2d Q4 (produced side + △ADE), 2 = Ex. 2d Q3c (two adjacent angles + exterior apex)
    required String p1Raw,
    required String p2Raw,
  }) {
    if (variant == 0) {
      final double bad = _parseAngle(
        p1Raw,
        'Interior Angle (BÂD)',
        minExclusive: 0.0,
        maxExclusive: 180.0,
      );
      final double bcd = 180.0 - bad;
      final double bcx = 180.0 - bcd; // = bad

      final given = <String>[
        'Cyclic quadrilateral ABCD with side DC produced to X',
        'Interior angle at A: BÂD = ${fmt(bad)}°',
      ];

      final steps = <CyclicQuadStep>[
        CyclicQuadStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 14: Opposite Angles of a Cyclic Quadrilateral = 180°',
          title: 'Step 1: Subtract **${fmt(bad)}°** from **180°** → Opposite Angle **\$B\\hat{C}D = ${fmt(bcd)}^\\circ\$**!',
          description:
          '• In cyclic quadrilateral **ABCD**, angles **\$B\\hat{A}D\$** and **\$B\\hat{C}D\$** are opposite angles, so they are supplementary (sum to **\$180^\\circ\$**):',
          mathLinesLaTeX: [
            'B\\hat{A}D + B\\hat{C}D = 180^\\circ \\quad (\\text{opp. angles of cyclic quad. are supplementary})',
            'B\\hat{C}D = 180^\\circ - B\\hat{A}D = 180^\\circ - ${fmt(bad)}^\\circ = \\mathbf{${fmt(bcd)}^\\circ}',
          ],
          isRuleRecall: true,
        ),
        CyclicQuadStep(
          stepNumber: 2,
          ruleUsed: 'Exterior Angle of Cyclic Quad = Interior Opposite Angle (Straight Line = 180°)',
          title: 'Step 2: Find Exterior Angle **\$B\\hat{C}X = ${fmt(bcx)}^\\circ\$** (Equal to **\$B\\hat{A}D\$**) ✓!',
          description:
          '• Along straight line **DCX**, **\$B\\hat{C}X + B\\hat{C}D = 180^\\circ\$** *(angles on a straight line)*, confirming that the exterior angle **\$B\\hat{C}X\$** equals the interior opposite angle **\$B\\hat{A}D\$**:',
          mathLinesLaTeX: [
            'B\\hat{C}X = 180^\\circ - B\\hat{C}D = 180^\\circ - ${fmt(bcd)}^\\circ = \\mathbf{${fmt(bcx)}^\\circ}',
            '\\therefore \\; B\\hat{C}X = B\\hat{A}D = \\mathbf{${fmt(bcx)}^\\circ} \\quad (\\text{ext. angle of cyclic quad.} = \\text{int. opp. angle})',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Cyclic Quad: } B\\hat{A}D = ${fmt(bad)}^\\circ \\implies B\\hat{C}D = \\mathbf{${fmt(bcd)}^\\circ}, \\; B\\hat{C}X = \\mathbf{${fmt(bcx)}^\\circ}';

      return CyclicQuadResult(
        toolMode: 0,
        ruleRecallTitle: 'Theorem 14 & Corollary: Opposite Angles = 180° & Exterior Angle = Interior Opposite!',
        ruleRecallBody:
        'Opposite angles of a cyclic quadrilateral add up to **\$180^\\circ\$**, and producing any side creates an **exterior angle** equal to the **interior opposite angle**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Opposite Interior Angle (BĈD)': '\\mathbf{${fmt(bcd)}^\\circ}',
          'Exterior Angle (BĈX)': '\\mathbf{${fmt(bcx)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; B\\hat{C}D = \\mathbf{${fmt(bcd)}^\\circ}, \\quad B\\hat{C}X = \\mathbf{${fmt(bcx)}^\\circ}',
        ]),
        steps: steps,
        canvasData: CyclicQuadCanvasData(
          totalSteps: steps.length,
          visualKind: CyclicQuadVisualKind.standardCyclicQuadBoard,
          v1AngleLabel: '${fmt(bad)}°',
          v3AngleLabel: '${fmt(bcd)}°',
          extAngleLabel: '${fmt(bcx)}°',
          showProducedSide: true,
          oppAnglesHighlightSteps: const [1],
          extAngleHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'B\\hat{C}D = 180^\\circ - ${fmt(bad)}^\\circ = ${fmt(bcd)}^\\circ \\quad | \\quad B\\hat{C}X = B\\hat{A}D = ${fmt(bcx)}^\\circ',
          card1Title: 'Given BÂD',
          card1LaTeX: '${fmt(bad)}^\\circ',
          card2Title: 'Opp. BĈD',
          card2LaTeX: '\\mathbf{${fmt(bcd)}^\\circ}',
          card3Title: 'Exterior BĈX',
          card3LaTeX: '\\mathbf{${fmt(bcx)}^\\circ}',
          bottomSummaryLaTeX:
          'B\\hat{C}D = \\mathbf{${fmt(bcd)}^\\circ} \\quad | \\quad B\\hat{C}X = \\mathbf{${fmt(bcx)}^\\circ}',
        ),
      );
    }

    if (variant == 1) {
      // Exercise 2d Q4 (Fig. 2.30): Cyclic quad ABCD with CD produced to E, A^BC = 102°, A^ED = 47° -> E^AD = 31°
      final double abc = _parseAngle(
        p1Raw,
        'Interior Opposite Angle (A^BC)',
        minExclusive: 0.0,
        maxExclusive: 179.0,
      );
      final double aed = _parseAngle(
        p2Raw,
        'Exterior Triangle Angle (AÊD)',
        minExclusive: 0.0,
        maxExclusive: 180.0 - abc,
      );
      final double adc = 180.0 - abc;
      final double ade = abc; // ext. angle of cyclic quad ABCD = interior opposite A^BC
      final double ead = 180.0 - ade - aed;

      final given = <String>[
        'Cyclic quadrilateral ABCD with side CD produced to E',
        'A^BC = ${fmt(abc)}° and AÊD = ${fmt(aed)}°',
      ];

      final steps = <CyclicQuadStep>[
        CyclicQuadStep(
          stepNumber: 1,
          ruleUsed: 'Exterior Angle of a Cyclic Quadrilateral = Interior Opposite Angle',
          title: 'Step 1: Deduce **\$A\\hat{D}E = A\\hat{B}C = ${fmt(ade)}^\\circ\$** (and **\$A\\hat{D}C = ${fmt(adc)}^\\circ\$**)!',
          description:
          '• Side **CD** of cyclic quadrilateral **ABCD** is produced to **E**, forming exterior angle **\$A\\hat{D}E\$**.\n'
              '• Since the exterior angle of a cyclic quadrilateral equals the interior opposite angle **\$A\\hat{B}C\$**:',
          mathLinesLaTeX: [
            'A\\hat{D}E = A\\hat{B}C = \\mathbf{${fmt(ade)}^\\circ} \\quad (\\text{ext. angle of cyclic quad.} = \\text{int. opp. angle})',
            '\\text{Also, } A\\hat{D}C = 180^\\circ - ${fmt(abc)}^\\circ = ${fmt(adc)}^\\circ \\quad (\\text{opp. angles of cyclic quad.})',
          ],
          isRuleRecall: true,
        ),
        CyclicQuadStep(
          stepNumber: 2,
          ruleUsed: 'Angle Sum of a Triangle = 180° (in △ADE)',
          title: 'Step 2: Subtract **${fmt(ade)}°** and **${fmt(aed)}°** from **180°** → **\$E\\hat{A}D = ${fmt(ead)}^\\circ\$** ✓!',
          description:
          '• In **\$\\triangle ADE\$**, the three interior angles sum to **\$180^\\circ\$**:',
          mathLinesLaTeX: [
            'E\\hat{A}D + A\\hat{D}E + A\\hat{E}D = 180^\\circ \\quad (\\text{angle sum of } \\triangle ADE = 180^\\circ)',
            'E\\hat{A}D = 180^\\circ - ${fmt(ade)}^\\circ - ${fmt(aed)}^\\circ',
            'E\\hat{A}D = 180^\\circ - ${fmt(ade + aed)}^\\circ = \\mathbf{${fmt(ead)}^\\circ}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Produced Side } \\triangle ADE: A\\hat{B}C = ${fmt(abc)}^\\circ, \\; A\\hat{E}D = ${fmt(aed)}^\\circ \\implies E\\hat{A}D = \\mathbf{${fmt(ead)}^\\circ}';

      return CyclicQuadResult(
        toolMode: 0,
        ruleRecallTitle: 'Exterior Angle Shortcut: Jump Directly from A^BC to Exterior Angle A^DE!',
        ruleRecallBody:
        'Producing **CD** to **E** makes **\$A\\hat{D}E\$** an exterior angle of cyclic quadrilateral **ABCD**, so **\$A\\hat{D}E = A\\hat{B}C\$** immediately—then use **\$180^\\circ\$** in **\$\\triangle ADE\$**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Interior Angle (A^DC)': '${fmt(adc)}^\\circ',
          'Exterior Angle (A^DE)': '\\mathbf{${fmt(ade)}^\\circ}',
          'Target Angle (EÂD)': '\\mathbf{${fmt(ead)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; A\\hat{D}E = \\mathbf{${fmt(ade)}^\\circ}, \\quad E\\hat{A}D = \\mathbf{${fmt(ead)}^\\circ}',
        ]),
        steps: steps,
        canvasData: CyclicQuadCanvasData(
          totalSteps: steps.length,
          visualKind: CyclicQuadVisualKind.standardCyclicQuadBoard,
          v2AngleLabel: '${fmt(abc)}°',
          v4AngleLabel: '${fmt(adc)}°',
          extAngleLabel: '${fmt(ade)}°',
          v1AngleLabel: 'EÂD=${fmt(ead)}°',
          showProducedSide: true,
          showExteriorTriangle: true,
          extAngleHighlightSteps: const [1],
          triangleHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'A\\hat{D}E = A\\hat{B}C = ${fmt(ade)}^\\circ \\implies E\\hat{A}D = 180^\\circ - ${fmt(ade)}^\\circ - ${fmt(aed)}^\\circ = \\mathbf{${fmt(ead)}^\\circ}',
          card1Title: 'Ext. Angle A^DE',
          card1LaTeX: '\\mathbf{${fmt(ade)}^\\circ}',
          card2Title: 'Given AÊD',
          card2LaTeX: '${fmt(aed)}^\\circ',
          card3Title: 'Angle EÂD',
          card3LaTeX: '\\mathbf{${fmt(ead)}^\\circ}',
          bottomSummaryLaTeX:
          'A\\hat{D}E = \\mathbf{${fmt(ade)}^\\circ} \\quad | \\quad E\\hat{A}D = \\mathbf{${fmt(ead)}^\\circ}',
        ),
      );
    }

    // variant == 2: Exercise 2d Q3c (Fig. 2.29c — Two opposite angles 62° & 85° -> exterior triangle apex)
    final double angD = _parseAngle(
      p1Raw,
      'First Interior Angle (A^DC)',
      minExclusive: 0.0,
      maxExclusive: 179.0,
    );
    final double angC = _parseAngle(
      p2Raw,
      'Adjacent Interior Angle (BĈD)',
      minExclusive: 0.0,
      maxExclusive: 180.0 - angD,
    );

    final double angB = 180.0 - angD;
    final double angA = 180.0 - angC;
    final double extAtB = angD; // 180 - angB = angD
    final double extAtC = angA; // 180 - angC = angA
    final double apexE = 180.0 - extAtB - extAtC;

    final given = <String>[
      'Cyclic quadrilateral ABCD with AB and DC produced to meet at exterior point E',
      'A^DC = ${fmt(angD)}° and BĈD = ${fmt(angC)}°',
    ];

    final steps = <CyclicQuadStep>[
      CyclicQuadStep(
        stepNumber: 1,
        ruleUsed: 'Exterior Angle of a Cyclic Quadrilateral = Interior Opposite Angle',
        title: 'Step 1: Find Both Exterior Angles at **B** (**${fmt(extAtB)}°**) and **C** (**${fmt(extAtC)}°**)!',
        description:
        '• In cyclic quadrilateral **ABCD**:\n'
            '  – Exterior angle **\$C\\hat{B}E = A\\hat{D}C = ${fmt(extAtB)}^\\circ\$** *(ext. angle = int. opp. angle)*\n'
            '  – Opposite angle **\$B\\hat{A}D = 180^\\circ - ${fmt(angC)}^\\circ = ${fmt(angA)}^\\circ\$**, so exterior angle **\$B\\hat{C}E = B\\hat{A}D = ${fmt(extAtC)}^\\circ\$**.',
        mathLinesLaTeX: [
          'C\\hat{B}E = A\\hat{D}C = \\mathbf{${fmt(extAtB)}^\\circ} \\quad (\\text{ext. angle of cyclic quad.})',
          'B\\hat{A}D = 180^\\circ - ${fmt(angC)}^\\circ = ${fmt(angA)}^\\circ \\implies B\\hat{C}E = B\\hat{A}D = \\mathbf{${fmt(extAtC)}^\\circ}',
        ],
        isRuleRecall: true,
      ),
      CyclicQuadStep(
        stepNumber: 2,
        ruleUsed: 'Angle Sum of a Triangle = 180° (in Exterior △BCE)',
        title: 'Step 2: Solve Exterior Apex Angle **\$B\\hat{E}C = 180^\\circ - ${fmt(extAtB)}^\\circ - ${fmt(extAtC)}^\\circ = ${fmt(apexE)}^\\circ\$** ✓!',
        description:
        '• In exterior **\$\\triangle BCE\$**, subtract both base angles from **\$180^\\circ\$**:',
        mathLinesLaTeX: [
          'B\\hat{E}C = 180^\\circ - C\\hat{B}E - B\\hat{C}E \\quad (\\text{angle sum of } \\triangle BCE = 180^\\circ)',
          'B\\hat{E}C = 180^\\circ - ${fmt(extAtB)}^\\circ - ${fmt(extAtC)}^\\circ = \\mathbf{${fmt(apexE)}^\\circ}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Exterior Triangle Apex: } A\\hat{D}C = ${fmt(angD)}^\\circ, \\; B\\hat{C}D = ${fmt(angC)}^\\circ \\implies B\\hat{E}C = \\mathbf{${fmt(apexE)}^\\circ}';

    return CyclicQuadResult(
      toolMode: 0,
      ruleRecallTitle: 'Two Produced Sides Meeting Outside a Circle Form △BCE!',
      ruleRecallBody:
      'Find the two base angles of the exterior triangle using **\$\\text{exterior angle} = \\text{interior opposite angle}\$**, then subtract both from **\$180^\\circ\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Opp. Angle BÂD': '${fmt(angA)}^\\circ',
        'Opp. Angle A^BC': '${fmt(angB)}^\\circ',
        'Exterior Apex (BÊC)': '\\mathbf{${fmt(apexE)}^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; B\\hat{A}D = ${fmt(angA)}^\\circ, \\quad A\\hat{B}C = ${fmt(angB)}^\\circ, \\quad B\\hat{E}C = \\mathbf{${fmt(apexE)}^\\circ}',
      ]),
      steps: steps,
      canvasData: CyclicQuadCanvasData(
        totalSteps: steps.length,
        visualKind: CyclicQuadVisualKind.standardCyclicQuadBoard,
        v1AngleLabel: '${fmt(angA)}°',
        v2AngleLabel: '${fmt(angB)}°',
        v3AngleLabel: '${fmt(angC)}°',
        v4AngleLabel: '${fmt(angD)}°',
        extAngleLabel: 'Apex=${fmt(apexE)}°',
        showProducedSide: true,
        showExteriorTriangle: true,
        oppAnglesHighlightSteps: const [1],
        triangleHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'C\\hat{B}E = ${fmt(extAtB)}^\\circ, \\; B\\hat{C}E = ${fmt(extAtC)}^\\circ \\implies B\\hat{E}C = \\mathbf{${fmt(apexE)}^\\circ}',
        card1Title: 'Base C^BE',
        card1LaTeX: '${fmt(extAtB)}^\\circ',
        card2Title: 'Base BĈE',
        card2LaTeX: '${fmt(extAtC)}^\\circ',
        card3Title: 'Apex BÊC',
        card3LaTeX: '\\mathbf{${fmt(apexE)}^\\circ}',
        bottomSummaryLaTeX:
        '\\therefore \\; B\\hat{E}C = \\mathbf{${fmt(apexE)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: CYCLIC QUADRILATERAL + CENTRE O (CENTRAL ANGLE & WORKED EX. 6)
  // ===========================================================================

  static CyclicQuadResult _solveCyclicWithCentre({
    required int variant, // 0 = given central angle BÔD (Ex. 2d Q3f), 1 = Worked Example 6 (X^PS & PŜO -> P^QO)
    required String p1Raw,
    required String p2Raw,
  }) {
    if (variant == 0) {
      // e.g. Ex. 2d Q3f (Fig. 2.29f): Central angle BÔD = 126° -> BÂD = 63° -> BĈD = 117°
      final double bod = _parseAngle(
        p1Raw,
        'Central Angle (BÔD)',
        minExclusive: 0.0,
        maxExclusive: 180.0,
      );
      final double bad = bod / 2.0;
      final double bcd = 180.0 - bad;
      final double reflexBod = 360.0 - bod;

      final given = <String>[
        'Cyclic quadrilateral ABCD with circle centre O',
        'Central angle subtended by arc BD: BÔD = ${fmt(bod)}°',
      ];

      final steps = <CyclicQuadStep>[
        CyclicQuadStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 11: Angle at Circumference = ½ × Angle at Centre',
          title: 'Step 1: Halve Central Angle **${fmt(bod)}°** → Circumference Angle **\$B\\hat{A}D = ${fmt(bad)}^\\circ\$**!',
          description:
          '• Arc **BD** subtends **\$B\\hat{O}D = ${fmt(bod)}^\\circ\$** at centre **O** and **\$B\\hat{A}D\$** at the circumference:',
          mathLinesLaTeX: [
            'B\\hat{A}D = \\frac{1}{2} \\times B\\hat{O}D = \\frac{${fmt(bod)}^\\circ}{2} = \\mathbf{${fmt(bad)}^\\circ} \\quad (\\text{angle at centre} = 2 \\times \\text{angle at circumference})',
          ],
          isRuleRecall: true,
        ),
        CyclicQuadStep(
          stepNumber: 2,
          ruleUsed: 'Theorem 14: Opposite Angles of a Cyclic Quadrilateral = 180°',
          title: 'Step 2: Subtract **${fmt(bad)}°** from **180°** → Opposite Angle **\$B\\hat{C}D = ${fmt(bcd)}^\\circ\$** ✓!',
          description:
          '• In cyclic quadrilateral **ABCD**, **\$B\\hat{A}D\$** and **\$B\\hat{C}D\$** are opposite angles:',
          mathLinesLaTeX: [
            'B\\hat{A}D + B\\hat{C}D = 180^\\circ \\quad (\\text{opp. angles of cyclic quad.})',
            'B\\hat{C}D = 180^\\circ - ${fmt(bad)}^\\circ = \\mathbf{${fmt(bcd)}^\\circ}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Cyclic Quad + Centre } O: B\\hat{O}D = ${fmt(bod)}^\\circ \\implies B\\hat{A}D = \\mathbf{${fmt(bad)}^\\circ}, \\; B\\hat{C}D = \\mathbf{${fmt(bcd)}^\\circ}';

      return CyclicQuadResult(
        toolMode: 1,
        ruleRecallTitle: 'Combine Theorem 11 (Centre O) with Theorem 14 (Cyclic Quadrilateral)!',
        ruleRecallBody:
        'First divide the central angle **\$B\\hat{O}D\$** by **2** to get **\$B\\hat{A}D\$**, then subtract from **\$180^\\circ\$** to get the opposite vertex **\$B\\hat{C}D\$**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Major-Arc Angle (BÂD)': '\\mathbf{${fmt(bad)}^\\circ}',
          'Opposite Cyclic Angle (BĈD)': '\\mathbf{${fmt(bcd)}^\\circ}',
          'Reflex Central Angle': '${fmt(reflexBod)}^\\circ',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; B\\hat{A}D = \\mathbf{${fmt(bad)}^\\circ}, \\quad B\\hat{C}D = \\mathbf{${fmt(bcd)}^\\circ}',
        ]),
        steps: steps,
        canvasData: CyclicQuadCanvasData(
          totalSteps: steps.length,
          visualKind: CyclicQuadVisualKind.cyclicQuadWithCentreBoard,
          v1AngleLabel: '${fmt(bad)}°',
          v3AngleLabel: '${fmt(bcd)}°',
          centralAngleLabel: '${fmt(bod)}°',
          reflexAngleLabel: '${fmt(reflexBod)}°',
          showCentreRadii: true,
          showReflexArc: true,
          centreOrDiameterHighlightSteps: const [1],
          oppAnglesHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'B\\hat{A}D = \\frac{${fmt(bod)}^\\circ}{2} = ${fmt(bad)}^\\circ \\implies B\\hat{C}D = 180^\\circ - ${fmt(bad)}^\\circ = \\mathbf{${fmt(bcd)}^\\circ}',
          card1Title: 'Central BÔD',
          card1LaTeX: '${fmt(bod)}^\\circ',
          card2Title: 'Vertex BÂD',
          card2LaTeX: '\\mathbf{${fmt(bad)}^\\circ}',
          card3Title: 'Opposite BĈD',
          card3LaTeX: '\\mathbf{${fmt(bcd)}^\\circ}',
          bottomSummaryLaTeX:
          'B\\hat{A}D = \\mathbf{${fmt(bad)}^\\circ} \\quad | \\quad B\\hat{C}D = \\mathbf{${fmt(bcd)}^\\circ}',
        ),
      );
    }

    // variant == 1: Worked Example 6 (p. 31–32, Fig. 2.26)
    // P, Q, R, S on circle centre O. QP produced to X. Given X^PS = 77° and PŜO = 68°, find P^QO.
    final double xps = _parseAngle(
      p1Raw,
      'Exterior Angle (X^PS)',
      minExclusive: 0.0,
      maxExclusive: 90.0,
    );
    final double pso = _parseAngle(
      p2Raw,
      'Interior Quad Angle (PŜO)',
      minExclusive: 0.0,
      maxExclusive: 180.0,
    );

    final double qrs = xps; // = ext. angle of cyclic quad PQRS
    final double qos = 2.0 * qrs; // angle at centre = 2 × angle at circumference
    final double qps = 180.0 - xps; // straight angle along QPX
    final double pqo = 360.0 - qos - qps - pso;

    if (pqo <= 0 || pqo >= 180) {
      throw FormatException(
        'With X^PS = ${fmt(xps)}° and PŜO = ${fmt(pso)}°, quadrilateral PQOS gives P^QO = ${fmt(pqo)}°, which must be strictly between 0° and 180°. Try X^PS = 77° and PŜO = 68°.',
      );
    }

    final given = <String>[
      'Points P, Q, R, S lie on a circle with centre O (PQRS is a cyclic quadrilateral)',
      'Side QP is produced to X with exterior angle X^PS = ${fmt(xps)}°',
      'Angle PŜO = ${fmt(pso)}°',
    ];

    final steps = <CyclicQuadStep>[
      CyclicQuadStep(
        stepNumber: 1,
        ruleUsed: 'Exterior Angle of a Cyclic Quadrilateral = Interior Opposite Angle',
        title: 'Step 1: Equate **\$Q\\hat{R}S = X\\hat{P}S = ${fmt(qrs)}^\\circ\$**!',
        description:
        '• In cyclic quadrilateral **PQRS**, producing **QP** to **X** gives exterior angle **\$X\\hat{P}S = ${fmt(xps)}^\\circ\$**, which equals the interior opposite angle **\$Q\\hat{R}S\$**:',
        mathLinesLaTeX: [
          'Q\\hat{R}S = X\\hat{P}S = \\mathbf{${fmt(qrs)}^\\circ} \\quad (= \\text{ext. angle of cyclic quad. } PQRS)',
        ],
        isRuleRecall: true,
      ),
      CyclicQuadStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 11: Angle at Centre = 2 × Angle at Circumference',
        title: 'Step 2: Double **\$Q\\hat{R}S = ${fmt(qrs)}^\\circ\$** → Central Angle **\$Q\\hat{O}S = ${fmt(qos)}^\\circ\$**!',
        description:
        '• Arc **QPS** subtends **\$Q\\hat{O}S\$** at centre **O** and **\$Q\\hat{R}S = ${fmt(qrs)}^\\circ\$** at the circumference:',
        mathLinesLaTeX: [
          'Q\\hat{O}S = 2 \\times Q\\hat{R}S \\quad (\\text{angle at centre} = 2 \\times \\text{angle at circumference})',
          'Q\\hat{O}S = 2 \\times ${fmt(qrs)}^\\circ = \\mathbf{${fmt(qos)}^\\circ}',
        ],
      ),
      CyclicQuadStep(
        stepNumber: 3,
        ruleUsed: 'Adjacent Angles on a Straight Line Sum to 180°',
        title: 'Step 3: Find Interior Angle **\$Q\\hat{P}S = 180^\\circ - ${fmt(xps)}^\\circ = ${fmt(qps)}^\\circ\$**!',
        description:
        '• Since **QPX** is a straight line, subtract **\$X\\hat{P}S = ${fmt(xps)}^\\circ\$** from **\$180^\\circ\$**:',
        mathLinesLaTeX: [
          'Q\\hat{P}S = 180^\\circ - X\\hat{P}S \\quad (\\text{straight angle along } QPX)',
          'Q\\hat{P}S = 180^\\circ - ${fmt(xps)}^\\circ = \\mathbf{${fmt(qps)}^\\circ}',
        ],
      ),
      CyclicQuadStep(
        stepNumber: 4,
        ruleUsed: 'Angle Sum of Any Quadrilateral = 360° (in Non-Cyclic Quad. PQOS)',
        title: 'Step 4: Subtract All Three Angles from **360°** → **\$P\\hat{Q}O = ${fmt(pqo)}^\\circ\$** ✓!',
        description:
        '• Note that **PQOS** is a 4-sided quadrilateral (with **O** at the centre), so its four interior angles sum to **\$360^\\circ\$**:',
        mathLinesLaTeX: [
          'P\\hat{Q}O + Q\\hat{O}S + Q\\hat{P}S + P\\hat{S}O = 360^\\circ \\quad (\\text{angle sum of quad. } PQOS = 360^\\circ)',
          'P\\hat{Q}O = 360^\\circ - ${fmt(qos)}^\\circ - ${fmt(qps)}^\\circ - ${fmt(pso)}^\\circ',
          'P\\hat{Q}O = 360^\\circ - ${fmt(qos + qps + pso)}^\\circ = \\mathbf{${fmt(pqo)}^\\circ}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Worked Example 6: } X\\hat{P}S = ${fmt(xps)}^\\circ, \\; P\\hat{S}O = ${fmt(pso)}^\\circ \\implies P\\hat{Q}O = \\mathbf{${fmt(pqo)}^\\circ}';

    return CyclicQuadResult(
      toolMode: 1,
      ruleRecallTitle: '4-Theorem Chain: Exterior Angle → Centre Angle → Straight Line → 360° Quad Sum!',
      ruleRecallBody:
      'Even though **PQOS** is not cyclic (vertex **O** is at the centre, not on the circumference), it is still a 4-sided quadrilateral whose interior angles add up to **\$360^\\circ\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Q^RS (= Ext. Angle)': '${fmt(qrs)}^\\circ',
        'Central Angle (QÔS)': '${fmt(qos)}^\\circ',
        'Interior Angle (Q^PS)': '${fmt(qps)}^\\circ',
        'Target Angle (P^QO)': '\\mathbf{${fmt(pqo)}^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; P\\hat{Q}O = \\mathbf{${fmt(pqo)}^\\circ}',
      ]),
      steps: steps,
      canvasData: CyclicQuadCanvasData(
        totalSteps: steps.length,
        visualKind: CyclicQuadVisualKind.cyclicQuadWithCentreBoard,
        v1Label: 'Q',
        v2Label: 'P',
        v3Label: 'S',
        v4Label: 'R',
        extPointLabel: 'X',
        v1AngleLabel: 'P^QO=${fmt(pqo)}°',
        v2AngleLabel: '${fmt(qps)}°',
        v3AngleLabel: 'PŜO=${fmt(pso)}°',
        v4AngleLabel: '${fmt(qrs)}°',
        extAngleLabel: '${fmt(xps)}°',
        centralAngleLabel: '${fmt(qos)}°',
        showProducedSide: true,
        showCentreRadii: true,
        extAngleHighlightSteps: const [1, 3],
        centreOrDiameterHighlightSteps: const [2],
        triangleHighlightSteps: const [4],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'Q\\hat{R}S = ${fmt(qrs)}^\\circ \\to Q\\hat{O}S = ${fmt(qos)}^\\circ, \\; Q\\hat{P}S = ${fmt(qps)}^\\circ \\implies P\\hat{Q}O = \\mathbf{${fmt(pqo)}^\\circ}',
        card1Title: 'Central QÔS',
        card1LaTeX: '${fmt(qos)}^\\circ',
        card2Title: 'Interior Q^PS',
        card2LaTeX: '${fmt(qps)}^\\circ',
        card3Title: 'Target P^QO',
        card3LaTeX: '\\mathbf{${fmt(pqo)}^\\circ}',
        bottomSummaryLaTeX:
        '\\therefore \\; P\\hat{Q}O = 360^\\circ - ${fmt(qos)}^\\circ - ${fmt(qps)}^\\circ - ${fmt(pso)}^\\circ = \\mathbf{${fmt(pqo)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: CYCLIC QUADRILATERAL + DIAMETER / SEMICIRCLE (EX. 5 & EX. 2d Q2)
  // ===========================================================================

  static CyclicQuadResult _solveCyclicWithSemicircle({
    required int variant, // 0 = Worked Example 5 (diameter CE, A^BC = 127° -> AĈE = 37°), 1 = Ex. 2d Q2 (diameter AB, A^BD = 16° -> BĈD = 106°)
    required String p1Raw,
  }) {
    if (variant == 0) {
      // Worked Example 5 (p. 31, Fig. 2.25): CE is a diameter of circle ABCDE. Given A^BC = 127°, find AĈE.
      final double abc = _parseAngle(
        p1Raw,
        'Obtuse Cyclic Angle (A^BC)',
        minExclusive: 90.0,
        maxExclusive: 180.0,
      );
      final double adc = 180.0 - abc;
      const double edc = 90.0; // angle in semicircle on diameter CE
      final double eda = edc - adc;
      final double ace = eda; // angles in same segment on arc AE

      final given = <String>[
        'Points A, B, C, D, E lie on a circle where CE is a diameter',
        'Obtuse angle in cyclic quadrilateral ABCD: A^BC = ${fmt(abc)}°',
      ];

      final steps = <CyclicQuadStep>[
        CyclicQuadStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 14: Opposite Angles of a Cyclic Quadrilateral = 180°',
          title: 'Step 1: Find Opposite Angle **\$A\\hat{D}C = 180^\\circ - ${fmt(abc)}^\\circ = ${fmt(adc)}^\\circ\$**!',
          description:
          '• In cyclic quadrilateral **ABCD**, **\$A\\hat{B}C\$** and **\$A\\hat{D}C\$** are opposite angles:',
          mathLinesLaTeX: [
            'A\\hat{D}C = 180^\\circ - A\\hat{B}C \\quad (\\text{opp. angles of cyclic quad. } ABCD)',
            'A\\hat{D}C = 180^\\circ - ${fmt(abc)}^\\circ = \\mathbf{${fmt(adc)}^\\circ}',
          ],
          isRuleRecall: true,
        ),
        CyclicQuadStep(
          stepNumber: 2,
          ruleUsed: 'Theorem 13: The Angle in a Semicircle Is a Right Angle (90°)',
          title: 'Step 2: Identify **\$E\\hat{D}C = 90^\\circ\$** (Subtended by Diameter CE)!',
          description:
          '• Because **\$\\overline{CE}\$** is a diameter of the circle, the angle it subtends at **D** is **\$90^\\circ\$**:',
          mathLinesLaTeX: [
            'E\\hat{D}C = \\mathbf{90^\\circ} \\quad (\\text{angle in a semicircle on diameter } \\overline{CE})',
          ],
        ),
        CyclicQuadStep(
          stepNumber: 3,
          ruleUsed: 'Subtract Adjacent Angles at Vertex D',
          title: 'Step 3: Subtract **\$E\\hat{D}A = E\\hat{D}C - A\\hat{D}C = 90^\\circ - ${fmt(adc)}^\\circ = ${fmt(eda)}^\\circ\$**!',
          description:
          '• Since **\$E\\hat{D}C = E\\hat{D}A + A\\hat{D}C = 90^\\circ\$**, subtract **\$A\\hat{D}C = ${fmt(adc)}^\\circ\$** from **\$90^\\circ\$**:',
          mathLinesLaTeX: [
            'E\\hat{D}A = E\\hat{D}C - A\\hat{D}C = 90^\\circ - ${fmt(adc)}^\\circ = \\mathbf{${fmt(eda)}^\\circ}',
          ],
        ),
        CyclicQuadStep(
          stepNumber: 4,
          ruleUsed: 'Theorem 12: Angles in the Same Segment Are Equal',
          title: 'Step 4: Equate **\$A\\hat{C}E = E\\hat{D}A = ${fmt(ace)}^\\circ\$** (Subtended by Arc AE) ✓!',
          description:
          '• Both **\$A\\hat{C}E\$** and **\$E\\hat{D}A\$** stand on the same arc **AE** in the same segment:',
          mathLinesLaTeX: [
            'A\\hat{C}E = E\\hat{D}A = \\mathbf{${fmt(ace)}^\\circ} \\quad (\\text{angles in the same segment as } E\\hat{D}A)',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Worked Example 5: } \\text{Diameter } \\overline{CE}, \\; A\\hat{B}C = ${fmt(abc)}^\\circ \\implies A\\hat{C}E = \\mathbf{${fmt(ace)}^\\circ}';

      return CyclicQuadResult(
        toolMode: 2,
        ruleRecallTitle: 'Worked Example 5 Strategy: Cyclic Quad (180°) + Semicircle (90°) + Same Segment!',
        ruleRecallBody:
        'Use **ABCD** to get **\$A\\hat{D}C\$**, subtract from the **\$90^\\circ\$** semicircle angle **\$E\\hat{D}C\$** to find **\$E\\hat{D}A\$**, and jump across arc **AE** to **\$A\\hat{C}E\$**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Angle A^DC': '${fmt(adc)}^\\circ',
          'Semicircle Angle E^DC': '90^\\circ',
          'Angle E^DA': '${fmt(eda)}^\\circ',
          'Target Angle AĈE': '\\mathbf{${fmt(ace)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; A\\hat{C}E = \\mathbf{${fmt(ace)}^\\circ}',
        ]),
        steps: steps,
        canvasData: CyclicQuadCanvasData(
          totalSteps: steps.length,
          visualKind: CyclicQuadVisualKind.cyclicQuadSemicircleBoard,
          v1Label: 'A',
          v2Label: 'B',
          v3Label: 'C',
          v4Label: 'D',
          fifthPointLabel: 'E',
          v2AngleLabel: '${fmt(abc)}°',
          v4AngleLabel: 'A^DC=${fmt(adc)}°',
          v3AngleLabel: 'AĈE=${fmt(ace)}°',
          showDiameterLine: true,
          showSemicircleRightAngle: true,
          oppAnglesHighlightSteps: const [1],
          centreOrDiameterHighlightSteps: const [2, 3],
          triangleHighlightSteps: const [4],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'A\\hat{D}C = ${fmt(adc)}^\\circ, \\; E\\hat{D}C = 90^\\circ \\implies E\\hat{D}A = ${fmt(eda)}^\\circ \\implies A\\hat{C}E = \\mathbf{${fmt(ace)}^\\circ}',
          card1Title: 'Angle A^DC',
          card1LaTeX: '${fmt(adc)}^\\circ',
          card2Title: 'Angle E^DA',
          card2LaTeX: '${fmt(eda)}^\\circ',
          card3Title: 'Target AĈE',
          card3LaTeX: '\\mathbf{${fmt(ace)}^\\circ}',
          bottomSummaryLaTeX:
          '\\therefore \\; A\\hat{C}E = E\\hat{D}A = \\mathbf{${fmt(ace)}^\\circ}',
        ),
      );
    }

    // variant == 1: Exercise 2d Q2 (Fig. 2.28): AB is a diameter of semicircle ABCD. Given A^BD = 16°, find BĈD.
    final double abd = _parseAngle(
      p1Raw,
      'Acute Angle at Diameter End (A^BD)',
      minExclusive: 0.0,
      maxExclusive: 90.0,
    );
    final double bad = 90.0 - abd;
    final double bcd = 180.0 - bad;

    final given = <String>[
      'AB is a diameter of semicircle ABCD (ABCD is a cyclic quadrilateral)',
      'Acute angle A^BD = ${fmt(abd)}°',
    ];

    final steps = <CyclicQuadStep>[
      CyclicQuadStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 13: Angle in a Semicircle = 90° & Triangle Angle Sum = 180°',
        title: 'Step 1: Use **\$A\\hat{D}B = 90^\\circ\$** (Semicircle) → Find **\$B\\hat{A}D = 90^\\circ - ${fmt(abd)}^\\circ = ${fmt(bad)}^\\circ\$**!',
        description:
        '• Because **\$\\overline{AB}\$** is a diameter, **\$A\\hat{D}B = 90^\\circ\$** *(angle in a semicircle)*.\n'
            '• In right-angled **\$\\triangle ABD\$**, the remaining acute angle **\$B\\hat{A}D\$** is:',
        mathLinesLaTeX: [
          'A\\hat{D}B = 90^\\circ \\quad (\\text{angle in a semicircle on diameter } \\overline{AB})',
          'B\\hat{A}D = 180^\\circ - 90^\\circ - ${fmt(abd)}^\\circ = \\mathbf{${fmt(bad)}^\\circ} \\quad (\\text{angle sum of } \\triangle ABD)',
        ],
        isRuleRecall: true,
      ),
      CyclicQuadStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 14: Opposite Angles of a Cyclic Quadrilateral = 180°',
        title: 'Step 2: Subtract **${fmt(bad)}°** from **180°** → **\$B\\hat{C}D = ${fmt(bcd)}^\\circ\$** ✓!',
        description:
        '• In cyclic quadrilateral **ABCD**, **\$B\\hat{A}D\$** and **\$B\\hat{C}D\$** are opposite angles:',
        mathLinesLaTeX: [
          'B\\hat{A}D + B\\hat{C}D = 180^\\circ \\quad (\\text{opp. angles of cyclic quad. } ABCD)',
          'B\\hat{C}D = 180^\\circ - ${fmt(bad)}^\\circ = \\mathbf{${fmt(bcd)}^\\circ}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Semicircle Cyclic Quad: } \\text{Diameter } \\overline{AB}, \\; A\\hat{B}D = ${fmt(abd)}^\\circ \\implies B\\hat{C}D = \\mathbf{${fmt(bcd)}^\\circ}';

    return CyclicQuadResult(
      toolMode: 2,
      ruleRecallTitle: 'Diameter in a Cyclic Quadrilateral Creates a 90° Right Triangle!',
      ruleRecallBody:
      'First find **\$B\\hat{A}D = 90^\\circ - A\\hat{B}D\$** inside the semicircle right triangle **\$\\triangle ABD\$**, then subtract from **\$180^\\circ\$** to find the opposite angle **\$B\\hat{C}D\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Semicircle Angle (A^DB)': '90^\\circ',
        'Angle BÂD': '${fmt(bad)}^\\circ',
        'Opposite Angle (BĈD)': '\\mathbf{${fmt(bcd)}^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; B\\hat{A}D = ${fmt(bad)}^\\circ, \\quad B\\hat{C}D = \\mathbf{${fmt(bcd)}^\\circ}',
      ]),
      steps: steps,
      canvasData: CyclicQuadCanvasData(
        totalSteps: steps.length,
        visualKind: CyclicQuadVisualKind.cyclicQuadSemicircleBoard,
        v1Label: 'A',
        v2Label: 'D',
        v3Label: 'C',
        v4Label: 'B',
        fifthPointLabel: '',
        v1AngleLabel: 'BÂD=${fmt(bad)}°',
        v3AngleLabel: 'BĈD=${fmt(bcd)}°',
        v4AngleLabel: '${fmt(abd)}°',
        showDiameterLine: false,
        showSemicircleRightAngle: true,
        centreOrDiameterHighlightSteps: const [1],
        oppAnglesHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'A\\hat{D}B = 90^\\circ \\implies B\\hat{A}D = ${fmt(bad)}^\\circ \\implies B\\hat{C}D = 180^\\circ - ${fmt(bad)}^\\circ = \\mathbf{${fmt(bcd)}^\\circ}',
        card1Title: 'Semicircle A^DB',
        card1LaTeX: '90^\\circ',
        card2Title: 'Angle BÂD',
        card2LaTeX: '${fmt(bad)}^\\circ',
        card3Title: 'Target BĈD',
        card3LaTeX: '\\mathbf{${fmt(bcd)}^\\circ}',
        bottomSummaryLaTeX:
        '\\therefore \\; B\\hat{C}D = \\mathbf{${fmt(bcd)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: CYCLIC TRAPEZIUM WITH PARALLEL SIDES AB ∥ DC (EXERCISE 2d Q5)
  // ===========================================================================

  static CyclicQuadResult _solveCyclicTrapezium({
    required String acdRaw,
    required String dbcRaw,
  }) {
    final double acd = _parseAngle(
      acdRaw,
      'Diagonal Angle (AĈD)',
      minExclusive: 0.0,
      maxExclusive: 90.0,
    );
    final double dbc = _parseAngle(
      dbcRaw,
      'Diagonal Angle (D^BC)',
      minExclusive: 0.0,
      maxExclusive: 180.0 - 2.0 * acd,
    );

    final double bac = acd; // alt. angles, AB ∥ DC
    final double bdc = bac; // angles in same segment on arc BC
    final double bcd = 180.0 - dbc - bdc; // angle sum of △BCD
    final double dab = 180.0 - bcd; // opp. angles of cyclic quad ABCD
    final double adc = bcd; // isosceles cyclic trapezium (180 - dab)
    final double abc = dab; // 180 - adc

    final given = <String>[
      'Cyclic trapezium ABCD with parallel sides AB ∥ DC',
      'Diagonals AC and BD intersect inside ABCD with AĈD = ${fmt(acd)}° and D^BC = ${fmt(dbc)}°',
    ];

    final steps = <CyclicQuadStep>[
      CyclicQuadStep(
        stepNumber: 1,
        ruleUsed: 'Alternate Angles (AB ∥ DC) & Theorem 12 (Angles in Same Segment)',
        title: 'Step 1: Deduce **\$B\\hat{A}C = ${fmt(bac)}^\\circ\$** (Alternate) and **\$B\\hat{D}C = ${fmt(bdc)}^\\circ\$** (Same Segment)!',
        description:
        '• Since **\$\\overline{AB} \\parallel \\overline{DC}\$**, alternate angles are equal: **\$B\\hat{A}C = A\\hat{C}D = ${fmt(bac)}^\\circ\$**.\n'
            '• Both **\$B\\hat{D}C\$** and **\$B\\hat{A}C\$** are subtended by the same arc **BC**, so **\$B\\hat{D}C = B\\hat{A}C = ${fmt(bdc)}^\\circ\$**.',
        mathLinesLaTeX: [
          'B\\hat{A}C = A\\hat{C}D = \\mathbf{${fmt(bac)}^\\circ} \\quad (\\text{alternate angles, } \\overline{AB} \\parallel \\overline{DC})',
          'B\\hat{D}C = B\\hat{A}C = \\mathbf{${fmt(bdc)}^\\circ} \\quad (\\text{angles in the same segment on arc } BC)',
        ],
        isRuleRecall: true,
      ),
      CyclicQuadStep(
        stepNumber: 2,
        ruleUsed: 'Angle Sum of a Triangle = 180° (in △BCD)',
        title: 'Step 2: Calculate Corner Angle **\$B\\hat{C}D = 180^\\circ - ${fmt(dbc)}^\\circ - ${fmt(bdc)}^\\circ = ${fmt(bcd)}^\\circ\$**!',
        description:
        '• In **\$\\triangle BCD\$**, the three interior angles sum to **\$180^\\circ\$**:',
        mathLinesLaTeX: [
          'B\\hat{C}D = 180^\\circ - D\\hat{B}C - B\\hat{D}C \\quad (\\text{angle sum of } \\triangle BCD = 180^\\circ)',
          'B\\hat{C}D = 180^\\circ - ${fmt(dbc)}^\\circ - ${fmt(bdc)}^\\circ = \\mathbf{${fmt(bcd)}^\\circ}',
        ],
      ),
      CyclicQuadStep(
        stepNumber: 3,
        ruleUsed: 'Theorem 14 (Opposite Angles = 180°) & Co-Interior Angles (AB ∥ DC)',
        title: 'Step 3: Find All Four Angles of Trapezium **ABCD**: **${fmt(dab)}°, ${fmt(abc)}°, ${fmt(bcd)}°, ${fmt(adc)}°** ✓!',
        description:
        '• By **Theorem 14**, opposite angles of cyclic quadrilateral **ABCD** sum to **\$180^\\circ\$**, and co-interior angles between parallel lines **\$\\overline{AB} \\parallel \\overline{DC}\$** also sum to **\$180^\\circ\$**:',
        mathLinesLaTeX: [
          'D\\hat{A}B = 180^\\circ - B\\hat{C}D = 180^\\circ - ${fmt(bcd)}^\\circ = \\mathbf{${fmt(dab)}^\\circ} \\quad (\\text{opp. angles of cyclic quad.})',
          'A\\hat{D}C = 180^\\circ - D\\hat{A}B = 180^\\circ - ${fmt(dab)}^\\circ = \\mathbf{${fmt(adc)}^\\circ} \\quad (\\text{co-interior angles, } \\overline{AB} \\parallel \\overline{DC})',
          'A\\hat{B}C = 180^\\circ - A\\hat{D}C = 180^\\circ - ${fmt(adc)}^\\circ = \\mathbf{${fmt(abc)}^\\circ} \\quad (\\text{opp. angles of cyclic quad.})',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Cyclic Trapezium } (\\overline{AB} \\parallel \\overline{DC}): \\hat{A} = \\hat{B} = \\mathbf{${fmt(dab)}^\\circ}, \\; \\hat{C} = \\hat{D} = \\mathbf{${fmt(bcd)}^\\circ}';

    return CyclicQuadResult(
      toolMode: 3,
      ruleRecallTitle: 'Every Cyclic Trapezium Is Symmetrical (Isosceles Trapezium)!',
      ruleRecallBody:
      'Combining **parallel lines** (**\$\\overline{AB} \\parallel \\overline{DC}\$**) with **cyclic quadrilateral** rules always makes the base angles equal (**\$\\hat{A} = \\hat{B}\$** and **\$\\hat{C} = \\hat{D}\$**, with **\$\\hat{A} + \\hat{D} = 180^\\circ\$**)!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Angle DÂB (Â)': '\\mathbf{${fmt(dab)}^\\circ}',
        'Angle A^BC (B̂)': '\\mathbf{${fmt(abc)}^\\circ}',
        'Angle BĈD (Ĉ)': '\\mathbf{${fmt(bcd)}^\\circ}',
        'Angle A^DC (D̂)': '\\mathbf{${fmt(adc)}^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\hat{A} = \\mathbf{${fmt(dab)}^\\circ}, \\quad \\hat{B} = \\mathbf{${fmt(abc)}^\\circ}, \\quad \\hat{C} = \\mathbf{${fmt(bcd)}^\\circ}, \\quad \\hat{D} = \\mathbf{${fmt(adc)}^\\circ}',
      ]),
      steps: steps,
      canvasData: CyclicQuadCanvasData(
        totalSteps: steps.length,
        visualKind: CyclicQuadVisualKind.cyclicTrapeziumBoard,
        v1AngleLabel: 'Â=${fmt(dab)}°',
        v2AngleLabel: 'B̂=${fmt(abc)}°',
        v3AngleLabel: 'Ĉ=${fmt(bcd)}°',
        v4AngleLabel: 'D̂=${fmt(adc)}°',
        showParallelArrows: true,
        showDiagonals: true,
        centreOrDiameterHighlightSteps: const [1],
        triangleHighlightSteps: const [2],
        oppAnglesHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'B\\hat{D}C = B\\hat{A}C = ${fmt(bdc)}^\\circ \\implies \\hat{C} = \\hat{D} = ${fmt(bcd)}^\\circ, \\; \\hat{A} = \\hat{B} = ${fmt(dab)}^\\circ',
        card1Title: 'Angles Â & B̂',
        card1LaTeX: '\\mathbf{${fmt(dab)}^\\circ}',
        card2Title: 'Angles Ĉ & D̂',
        card2LaTeX: '\\mathbf{${fmt(bcd)}^\\circ}',
        card3Title: 'Sum Â + Ĉ',
        card3LaTeX: '180^\\circ',
        bottomSummaryLaTeX:
        '\\hat{A} = \\mathbf{${fmt(dab)}^\\circ}, \\quad \\hat{B} = \\mathbf{${fmt(abc)}^\\circ}, \\quad \\hat{C} = \\mathbf{${fmt(bcd)}^\\circ}, \\quad \\hat{D} = \\mathbf{${fmt(adc)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: ALGEBRAIC CYCLIC QUADRILATERAL EQUATIONS (SOLVE FOR x)
  // ===========================================================================

  static CyclicQuadResult _solveAlgebraicCyclicQuad({
    required int variant, // 0 = opposite angles sum to 180°, 1 = exterior angle = interior opposite angle (or linear eq = 180°)
    required String expr1Raw,
    required String expr2Raw,
  }) {
    if (variant == 0) {
      // Opposite angles (a1*x + b1)° + (a2*x + b2)° = 180°
      final e1 = _parseLinearExpr(expr1Raw, 'First Opposite Angle BÂD');
      final e2 = _parseLinearExpr(expr2Raw, 'Second Opposite Angle BĈD');

      final double sumA = e1.a + e2.a;
      final double sumB = e1.b + e2.b;
      final double rhs = 180.0 - sumB;

      if (sumA.abs() < _eps) {
        throw const FormatException(
          'The variable x cancels out when adding both expressions! Please enter two expressions whose x terms do not cancel.',
        );
      }

      final double xVal = rhs / sumA;
      final double angA = e1.a * xVal + e1.b;
      final double angC = e2.a * xVal + e2.b;

      if (angA <= 0 || angC <= 0 || angA >= 180 || angC >= 180) {
        throw FormatException(
          'These expressions give x = ${fmt(xVal)}, producing angles ${fmt(angA)}° and ${fmt(angC)}° which must each be between 0° and 180°.',
        );
      }

      final given = <String>[
        'Cyclic quadrilateral ABCD',
        'Opposite interior angles: BÂD = (${e1.cleanTex})° and BĈD = (${e2.cleanTex})°',
      ];

      final steps = <CyclicQuadStep>[
        CyclicQuadStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 14: Opposite Angles of a Cyclic Quadrilateral = 180°',
          title: 'Step 1: Set Up **\$(${e1.cleanTex}) + (${e2.cleanTex}) = 180\$** and Combine Like Terms!',
          description:
          '• Because **\$B\\hat{A}D\$** and **\$B\\hat{C}D\$** are opposite angles of cyclic quadrilateral **ABCD**, their sum is **\$180^\\circ\$**:',
          mathLinesLaTeX: [
            'B\\hat{A}D + B\\hat{C}D = 180^\\circ \\quad (\\text{opp. angles of cyclic quad.})',
            '(${e1.cleanTex}) + (${e2.cleanTex}) = 180',
            '${fmt(sumA)}x ${sumB >= 0 ? "+ ${fmt(sumB)}" : "- ${fmt(sumB.abs())}"} = 180',
          ],
          isRuleRecall: true,
        ),
        CyclicQuadStep(
          stepNumber: 2,
          ruleUsed: 'Solve Linear Equation for x',
          title: 'Step 2: Isolate **x** → **\$x = ${fmt(xVal)}\$**!',
          description:
          '• Move **${fmt(sumB)}** to the right-hand side and divide by **${fmt(sumA)}**:',
          mathLinesLaTeX: [
            '${fmt(sumA)}x = 180 - (${fmt(sumB)}) = ${fmt(rhs)}',
            'x = \\frac{${fmt(rhs)}}{${fmt(sumA)}} = \\mathbf{${fmt(xVal)}}',
          ],
        ),
        CyclicQuadStep(
          stepNumber: 3,
          ruleUsed: 'Substitute x Back to Evaluate Both Angles & Verify Sum = 180°',
          title: 'Step 3: Substitute **\$x = ${fmt(xVal)}\$** → **\$B\\hat{A}D = ${fmt(angA)}^\\circ\$**, **\$B\\hat{C}D = ${fmt(angC)}^\\circ\$** ✓!',
          description:
          '• Substitute **\$x = ${fmt(xVal)}\$** into each expression and confirm **\$${fmt(angA)}^\\circ + ${fmt(angC)}^\\circ = 180^\\circ\$**:',
          mathLinesLaTeX: [
            'B\\hat{A}D = ${e1.cleanTex} = ${fmt(e1.a)}(${fmt(xVal)}) + (${fmt(e1.b)}) = \\mathbf{${fmt(angA)}^\\circ}',
            'B\\hat{C}D = ${e2.cleanTex} = ${fmt(e2.a)}(${fmt(xVal)}) + (${fmt(e2.b)}) = \\mathbf{${fmt(angC)}^\\circ}',
            '\\text{Check: } ${fmt(angA)}^\\circ + ${fmt(angC)}^\\circ = 180^\\circ \\; \\checkmark',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Algebraic Opp. Angles: } (${e1.cleanTex}) + (${e2.cleanTex}) = 180 \\implies x = \\mathbf{${fmt(xVal)}}';

      return CyclicQuadResult(
        toolMode: 4,
        ruleRecallTitle: 'Opposite Angles of a Cyclic Quad Add Up to 180° (Not Equal Unless 90° Each)!',
        ruleRecallBody:
        'Add the two opposite angle expressions together and set their sum equal to **\$180^\\circ\$**, then solve for **x**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Value of x': '\\mathbf{${fmt(xVal)}}',
          'Angle BÂD': '\\mathbf{${fmt(angA)}^\\circ}',
          'Angle BĈD': '\\mathbf{${fmt(angC)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; x = \\mathbf{${fmt(xVal)}}, \\quad B\\hat{A}D = \\mathbf{${fmt(angA)}^\\circ}, \\quad B\\hat{C}D = \\mathbf{${fmt(angC)}^\\circ}',
        ]),
        steps: steps,
        canvasData: CyclicQuadCanvasData(
          totalSteps: steps.length,
          visualKind: CyclicQuadVisualKind.standardCyclicQuadBoard,
          v1AngleLabel: '${fmt(angA)}°',
          v3AngleLabel: '${fmt(angC)}°',
          oppAnglesHighlightSteps: const [1, 3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'x = \\mathbf{${fmt(xVal)}} \\implies B\\hat{A}D = \\mathbf{${fmt(angA)}^\\circ}, \\; B\\hat{C}D = \\mathbf{${fmt(angC)}^\\circ}',
          card1Title: 'Solved x',
          card1LaTeX: '\\mathbf{${fmt(xVal)}}',
          card2Title: 'Angle BÂD',
          card2LaTeX: '\\mathbf{${fmt(angA)}^\\circ}',
          card3Title: 'Angle BĈD',
          card3LaTeX: '\\mathbf{${fmt(angC)}^\\circ}',
          bottomSummaryLaTeX:
          'x = \\mathbf{${fmt(xVal)}} \\quad | \\quad B\\hat{A}D = \\mathbf{${fmt(angA)}^\\circ} \\quad | \\quad B\\hat{C}D = \\mathbf{${fmt(angC)}^\\circ}',
        ),
      );
    }

    // variant == 1: Exterior angle = Interior opposite angle: (a1*x + b1)° = (a2*x + b2)°
    final eExt = _parseLinearExpr(expr1Raw, 'Exterior Angle / LHS Expression');
    final eOpp =
    _parseLinearExpr(expr2Raw, 'Interior Opposite Angle / RHS Expression');
    final double netA = eExt.a - eOpp.a;
    final double netB = eOpp.b - eExt.b;

    if (netA.abs() < _eps) {
      throw const FormatException(
        'The variable x cancels out! Please enter two expressions with different coefficients of x.',
      );
    }

    final double xVal = netB / netA;
    final double valDeg = eExt.a * xVal + eExt.b;

    if (valDeg <= 0 || valDeg >= 180) {
      throw FormatException(
        'These expressions give x = ${fmt(xVal)}, producing ${fmt(valDeg)}° which must be strictly between 0° and 180°.',
      );
    }

    final given = <String>[
      'Cyclic quadrilateral ABCD with side DC produced to X',
      'LHS = (${eExt.cleanTex})° and RHS = (${eOpp.cleanTex})°',
    ];

    final steps = <CyclicQuadStep>[
      CyclicQuadStep(
        stepNumber: 1,
        ruleUsed: 'Exterior Angle of Cyclic Quad = Interior Opposite Angle (or Triangle Sum = 180°)',
        title: 'Step 1: Equate **\$${eExt.cleanTex} = ${eOpp.cleanTex}\$** and Solve for **\$x = ${fmt(xVal)}\$**!',
        description:
        '• Setting the two equal expressions equal gives a linear equation in **x**:',
        mathLinesLaTeX: [
          '${eExt.cleanTex} = ${eOpp.cleanTex}',
          '${fmt(netA)}x = ${fmt(netB)}',
          'x = \\frac{${fmt(netB)}}{${fmt(netA)}} = \\mathbf{${fmt(xVal)}}',
        ],
        isRuleRecall: true,
      ),
      CyclicQuadStep(
        stepNumber: 2,
        ruleUsed: 'Substitute x Back to Verify Both Sides',
        title: 'Step 2: Substitute **\$x = ${fmt(xVal)}\$** → Angle = **\$${fmt(valDeg)}^\\circ\$** ✓!',
        description:
        '• Substitute **\$x = ${fmt(xVal)}\$** back into the expressions:',
        mathLinesLaTeX: [
          '\\text{Evaluated Angle} = ${fmt(eExt.a)}(${fmt(xVal)}) + (${fmt(eExt.b)}) = \\mathbf{${fmt(valDeg)}^\\circ}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Algebraic Cyclic Equation: } ${eExt.cleanTex} = ${eOpp.cleanTex} \\implies x = \\mathbf{${fmt(xVal)}}';

    return CyclicQuadResult(
      toolMode: 4,
      ruleRecallTitle: 'Exterior Angle = Interior Opposite Angle → Set Both Expressions Equal!',
      ruleRecallBody:
      'Unlike opposite interior angles (which sum to **\$180^\\circ\$**), an **exterior angle** and its **interior opposite angle** are **equal**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Value of x': '\\mathbf{${fmt(xVal)}}',
        'Angle Value': '\\mathbf{${fmt(valDeg)}^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; x = \\mathbf{${fmt(xVal)}}, \\quad \\text{Angle} = \\mathbf{${fmt(valDeg)}^\\circ}',
      ]),
      steps: steps,
      canvasData: CyclicQuadCanvasData(
        totalSteps: steps.length,
        visualKind: CyclicQuadVisualKind.standardCyclicQuadBoard,
        v1AngleLabel: '${fmt(valDeg)}°',
        v3AngleLabel: '${fmt(180 - valDeg)}°',
        extAngleLabel: '${fmt(valDeg)}°',
        showProducedSide: true,
        extAngleHighlightSteps: const [1, 2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'x = \\mathbf{${fmt(xVal)}} \\implies B\\hat{C}X = B\\hat{A}D = \\mathbf{${fmt(valDeg)}^\\circ}',
        card1Title: 'Solved x',
        card1LaTeX: '\\mathbf{${fmt(xVal)}}',
        card2Title: 'Exterior BĈX',
        card2LaTeX: '\\mathbf{${fmt(valDeg)}^\\circ}',
        card3Title: 'Int. Opp. BÂD',
        card3LaTeX: '\\mathbf{${fmt(valDeg)}^\\circ}',
        bottomSummaryLaTeX:
        'x = \\mathbf{${fmt(xVal)}} \\quad | \\quad B\\hat{C}X = B\\hat{A}D = \\mathbf{${fmt(valDeg)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 5: FORMAL PROOFS (THEOREM 14 & EXTERIOR ANGLE) & CHAPTER 2 SUMMARY
  // ===========================================================================

  static CyclicQuadResult _solveProofOrSummary({required int variant}) {
    // Variant 0: Theorem 14 Formal Proof (p. 31, Fig. 2.23)
    if (variant == 0) {
      final steps = <CyclicQuadStep>[
        const CyclicQuadStep(
          stepNumber: 1,
          ruleUsed: 'Construction: Join Radii OB and OD to Centre O',
          title: 'Step 1: Join **B** and **D** to Centre **O** and Label **\$B\\hat{A}D = x\$**, **\$B\\hat{C}D = y\$**!',
          description:
          '• **Given:** A cyclic quadrilateral **ABCD**.\n'
              '• **To Prove:** **\$B\\hat{A}D + B\\hat{C}D = 180^\\circ\$**.\n'
              '• **Construction:** Join **B** and **D** to the centre **O** of circle **ABCD**.',
          mathLinesLaTeX: [
            '\\text{Let } B\\hat{A}D = x \\text{ and } B\\hat{C}D = y. \\text{ Join } \\overline{OB} \\text{ and } \\overline{OD}.',
          ],
          isRuleRecall: true,
        ),
        const CyclicQuadStep(
          stepNumber: 2,
          ruleUsed: 'Theorem 11: Angle at Centre = 2 × Angle at Circumference',
          title: 'Step 2: Express **\$B\\hat{O}D = 2y\$** and **\$\\text{reflex } B\\hat{O}D = 2x\$**!',
          description:
          '• Minor arc **BCD** subtends **\$B\\hat{O}D\$** at centre **O** and **\$B\\hat{A}D = x\$** at the circumference, while major arc **BAD** subtends **\$\\text{reflex } B\\hat{O}D\$** at **O** and **\$B\\hat{C}D = y\$** at the circumference:',
          mathLinesLaTeX: [
            'B\\hat{O}D = 2y \\quad (\\text{angle at centre} = 2 \\times \\text{angle at circumference})',
            '\\text{reflex } B\\hat{O}D = 2x \\quad (\\text{same reason})',
          ],
        ),
        const CyclicQuadStep(
          stepNumber: 3,
          ruleUsed: 'Angles at a Point Sum to 360°',
          title: 'Step 3: Add **\$2x + 2y = 360^\\circ\$** and Divide by 2 → **\$B\\hat{A}D + B\\hat{C}D = 180^\\circ\$** ✓!',
          description:
          '• Around centre **O**, **\$B\\hat{O}D\$** and **\$\\text{reflex } B\\hat{O}D\$** form a complete turn of **\$360^\\circ\$**:',
          mathLinesLaTeX: [
            '2x + 2y = 360^\\circ \\quad (\\text{angles at a point sum to } 360^\\circ)',
            '\\therefore \\; x + y = \\frac{360^\\circ}{2} = 180^\\circ',
            '\\therefore \\; B\\hat{A}D + B\\hat{C}D = \\mathbf{180^\\circ} \\quad (\\text{Proved})',
          ],
        ),
      ];

      const String hTex =
          '\\textbf{Theorem 14 Proof: } B\\hat{A}D + B\\hat{C}D = \\mathbf{180^\\circ}';

      const List<String> givenThm14 = [
        'Given: A cyclic quadrilateral ABCD',
        'To Prove: BÂD + BĈD = 180°',
      ];

      return CyclicQuadResult(
        toolMode: 5,
        ruleRecallTitle: 'Theorem 14: Opposite Angles of a Cyclic Quadrilateral Are Supplementary',
        ruleRecallBody:
        'The opposite angles of a cyclic quadrilateral are supplementary (or angles in opposite segments are supplementary: **\$B\\hat{A}D + B\\hat{C}D = 180^\\circ\$**).',
        givenSummaryItems: givenThm14,
        finalAnswersLaTeX: const {
          'Theorem 14': '\\mathbf{B\\hat{A}D + B\\hat{C}D = 180^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, givenThm14, steps, const [
          '\\therefore \\; B\\hat{A}D + B\\hat{C}D = \\mathbf{180^\\circ} \\quad (\\text{Q.E.D.})',
        ]),
        steps: steps,
        canvasData: const CyclicQuadCanvasData(
          totalSteps: 3,
          visualKind: CyclicQuadVisualKind.cyclicQuadWithCentreBoard,
          v1AngleLabel: 'x',
          v3AngleLabel: 'y',
          centralAngleLabel: '2y',
          reflexAngleLabel: '2x',
          showCentreRadii: true,
          showReflexArc: true,
          centreOrDiameterHighlightSteps: [1, 2],
          oppAnglesHighlightSteps: [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '2x + 2y = 360^\\circ \\implies x + y = 180^\\circ \\implies \\mathbf{B\\hat{A}D + B\\hat{C}D = 180^\\circ}',
          card1Title: 'Construction',
          card1LaTeX: '\\text{Join } \\overline{OB}, \\overline{OD}',
          card2Title: 'At Centre O',
          card2LaTeX: '2x + 2y = 360^\\circ',
          card3Title: 'Proved',
          card3LaTeX: '\\mathbf{x + y = 180^\\circ}',
          bottomSummaryLaTeX:
          '\\therefore \\; B\\hat{A}D + B\\hat{C}D = \\mathbf{180^\\circ} \\quad (\\text{Proved})',
        ),
      );
    }

    // Variant 1: Exterior Angle Corollary Formal Proof (p. 31, Fig. 2.24)
    if (variant == 1) {
      final steps = <CyclicQuadStep>[
        const CyclicQuadStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 14 (Opposite Angles = 180°) & Straight Angle = 180°',
          title: 'Step 1: Write **\$x_1 + y = 180^\\circ\$** (Cyclic Quad.) and **\$x_2 + y = 180^\\circ\$** (Straight Line)!',
          description:
          '• **Given:** Cyclic quadrilateral **ABCD** with side **DC** produced to **X**. Let **\$B\\hat{A}D = x_1\$**, **\$B\\hat{C}D = y\$**, and exterior angle **\$B\\hat{C}X = x_2\$**.\n'
              '• Both **\$x_1\$** and **\$x_2\$** add up with **\$y\$** to give **\$180^\\circ\$**:',
          mathLinesLaTeX: [
            'x_1 + y = 180^\\circ \\quad (\\text{opp. angles of cyclic quad. } ABCD)',
            'x_2 + y = 180^\\circ \\quad (\\text{straight angle along } DCX)',
          ],
          isRuleRecall: true,
        ),
        const CyclicQuadStep(
          stepNumber: 2,
          ruleUsed: 'Equate Both Expressions for 180° − y',
          title: 'Step 2: Conclude **\$x_1 = x_2\$** → **\$B\\hat{C}X = B\\hat{A}D\$** ✓!',
          description:
          '• Subtracting **\$y\$** from **\$180^\\circ\$** in both equations gives **\$x_1 = 180^\\circ - y\$** and **\$x_2 = 180^\\circ - y\$**:',
          mathLinesLaTeX: [
            '\\therefore \\; x_1 = x_2 \\; (= 180^\\circ - y)',
            '\\therefore \\; B\\hat{C}X = \\mathbf{B\\hat{A}D} \\quad (\\text{Proved})',
          ],
        ),
      ];

      const String hTex =
          '\\textbf{Exterior Angle Proof: } B\\hat{C}X = \\mathbf{B\\hat{A}D}';

      const List<String> givenExt = [
        'Given: Cyclic quadrilateral ABCD with side DC produced to X',
        'To Prove: Exterior angle BĈX = Interior opposite angle BÂD',
      ];

      return CyclicQuadResult(
        toolMode: 5,
        ruleRecallTitle: 'Corollary to Theorem 14: Exterior Angle of a Cyclic Quadrilateral',
        ruleRecallBody:
        'The exterior angle of a cyclic quadrilateral is equal to the interior opposite angle (**\$B\\hat{C}X = B\\hat{A}D\$**).',
        givenSummaryItems: givenExt,
        finalAnswersLaTeX: const {
          'Exterior Angle Corollary': '\\mathbf{B\\hat{C}X = B\\hat{A}D}',
        },
        workingsLaTeX: _buildProtocol(hTex, givenExt, steps, const [
          '\\therefore \\; B\\hat{C}X = \\mathbf{B\\hat{A}D} \\quad (\\text{Q.E.D.})',
        ]),
        steps: steps,
        canvasData: const CyclicQuadCanvasData(
          totalSteps: 2,
          visualKind: CyclicQuadVisualKind.standardCyclicQuadBoard,
          v1AngleLabel: 'x₁',
          v3AngleLabel: 'y',
          extAngleLabel: 'x₂',
          showProducedSide: true,
          oppAnglesHighlightSteps: [1],
          extAngleHighlightSteps: [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'x_1 + y = 180^\\circ \\text{ and } x_2 + y = 180^\\circ \\implies x_1 = x_2 \\implies \\mathbf{B\\hat{C}X = B\\hat{A}D}',
          card1Title: 'Cyclic Quad',
          card1LaTeX: 'x_1 + y = 180^\\circ',
          card2Title: 'Straight Line',
          card2LaTeX: 'x_2 + y = 180^\\circ',
          card3Title: 'Proved',
          card3LaTeX: '\\mathbf{B\\hat{C}X = B\\hat{A}D}',
          bottomSummaryLaTeX:
          '\\therefore \\; B\\hat{C}X = \\mathbf{B\\hat{A}D} \\quad (\\text{Proved})',
        ),
      );
    }

    // Variant 2: Complete Chapter 2 Summary of All 5 Circle Theorems (p. 34)
    final steps = <CyclicQuadStep>[
      const CyclicQuadStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 10 — Mid-point of a Chord',
        title: '1. Straight Line from Centre Bisecting a Chord Is at Right Angles to the Chord',
        description:
        '• A straight line from the centre **O** of a circle that bisects a chord (which is not a diameter) is perpendicular to the chord:\n'
            '• Conversely, a perpendicular from the centre bisects the chord, and the perpendicular bisector of any chord passes through centre **O**.',
        mathLinesLaTeX: [
          '|AM| = |MB| \\iff \\angle OMA = \\angle OMB = \\mathbf{90^\\circ}',
        ],
        isRuleRecall: true,
      ),
      const CyclicQuadStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 11 — Angle at Centre vs. Angle at Circumference',
        title: '2. Angle Subtended at the Centre = 2 × Angle Subtended at the Circumference',
        description:
        '• The angle subtended by an arc at centre **O** is twice the angle it subtends at any point on the remaining circumference (including reflex central angles for minor-arc points):',
        mathLinesLaTeX: [
          'A\\hat{O}B = \\mathbf{2 \\times A\\hat{P}B}, \\qquad \\text{reflex } A\\hat{O}B = \\mathbf{2 \\times A\\hat{Q}B}',
        ],
      ),
      const CyclicQuadStep(
        stepNumber: 3,
        ruleUsed: 'Theorem 12 — Angles in the Same Segment',
        title: '3. Angles in the Same Segment of a Circle Are Equal',
        description:
        '• Any two circumference angles subtended by the same chord or arc in the same segment (major or minor) are equal:',
        mathLinesLaTeX: [
          'A\\hat{P}B = \\mathbf{A\\hat{Q}B}, \\qquad P\\hat{A}Q = \\mathbf{P\\hat{B}Q}',
        ],
      ),
      const CyclicQuadStep(
        stepNumber: 4,
        ruleUsed: 'Theorem 13 — Angle in a Semicircle',
        title: '4. The Angle in a Semicircle Is a Right Angle (90°)',
        description:
        '• Any angle subtended at the circumference by a diameter **AB** (passing through centre **O**) equals **\$90^\\circ\$**:',
        mathLinesLaTeX: [
          '\\overline{AB} \\text{ is a diameter} \\implies A\\hat{X}B = \\mathbf{90^\\circ}',
        ],
      ),
      const CyclicQuadStep(
        stepNumber: 5,
        ruleUsed: 'Theorem 14 & Corollary — Cyclic Quadrilaterals',
        title: '5. Opposite Angles of a Cyclic Quad = 180° & Exterior Angle = Interior Opposite',
        description:
        '• When all four vertices **A, B, C, D** lie on the circumference, opposite angles are supplementary and any exterior angle equals the interior opposite angle:',
        mathLinesLaTeX: [
          'B\\hat{A}D + B\\hat{C}D = \\mathbf{180^\\circ}, \\qquad A\\hat{B}C + A\\hat{D}C = \\mathbf{180^\\circ}',
          '\\text{Exterior } B\\hat{C}X = \\mathbf{B\\hat{A}D}',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Chapter 2 Summary: } \\text{All 5 Circle Geometry Theorems (Theorems 10–14)}';

    const List<String> givenSummary = [
      'Complete reference guide for SS2 Chapter 2: Circle Geometry 1 (Chords, Arcs, Angles & Cyclic Quadrilaterals)',
    ];

    return CyclicQuadResult(
      toolMode: 5,
      ruleRecallTitle: 'Chapter 2 Master Summary: Remember These 5 Circle Theorems!',
      ruleRecallBody:
      'Every SS2 and WAEC circle geometry problem is solved by chaining one or more of these **5 core theorems** (plus equal radii **\$|OA| = |OB|\$** and **\$180^\\circ\$** triangle angle sums)!',
      givenSummaryItems: givenSummary,
      finalAnswersLaTeX: const {
        'Theorem 10': '\\angle OMA = \\angle OMB = 90^\\circ',
        'Theorem 11': 'A\\hat{O}B = 2A\\hat{P}B',
        'Theorem 12': 'A\\hat{P}B = A\\hat{Q}B',
        'Theorem 13': '\\text{Semicircle } A\\hat{X}B = 90^\\circ',
        'Theorem 14': 'B\\hat{A}D + B\\hat{C}D = 180^\\circ',
      },
      workingsLaTeX: _buildProtocol(hTex, givenSummary, steps, const [
        '\\text{All 5 Circle Geometry 1 Theorems (Theorems 10–14) Verified } \\checkmark',
      ]),
      steps: steps,
      canvasData: const CyclicQuadCanvasData(
        totalSteps: 5,
        visualKind: CyclicQuadVisualKind.standardCyclicQuadBoard,
        v1AngleLabel: 'A',
        v2AngleLabel: 'B',
        v3AngleLabel: 'C',
        v4AngleLabel: 'D',
        extAngleLabel: 'Ext = Â',
        showProducedSide: true,
        oppAnglesHighlightSteps: [5],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Theorems 10–14: Chords, Centre Angles, Same Segment, Semicircle 90}^\\circ \\text{ \\& Cyclic Quads}',
        card1Title: 'Chords & Semicircle',
        card1LaTeX: '90^\\circ',
        card2Title: 'Centre Angle',
        card2LaTeX: '2 \\times \\text{Circ.}',
        card3Title: 'Cyclic Quad',
        card3LaTeX: '180^\\circ',
        bottomSummaryLaTeX:
        '\\text{Chords } (90^\\circ) \\; | \\; \\text{Centre } (2\\theta) \\; | \\; \\text{Same Seg. } (=) \\; | \\; \\text{Semicircle } (90^\\circ) \\; | \\; \\text{Cyclic Quad } (180^\\circ)',
      ),
    );
  }
}