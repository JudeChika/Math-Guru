import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'angles_in_a_circle_models.dart';

class AnglesInCircleLogic {
  static const double _eps = 1e-9;

  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 2.2, Ex. 2b & 2c)
  // ===========================================================================
  static const List<AnglesInCirclePreset> examPresets = [
    // Worked Examples & Formal Proofs
    AnglesInCirclePreset(
      chipLabel: "Example 3: XŴZ = 33° → XÔZ = 66° & XŶZ = 147°",
      toolMode: 0,
      subOption: 0,
      p1: "33",
    ),
    AnglesInCirclePreset(
      chipLabel: "Example 4: Diameter PQ, PQM = 63° → QNM = 27°",
      toolMode: 3,
      subOption: 0,
      p1: "63",
    ),
    AnglesInCirclePreset(
      chipLabel: "Theorem 11 Proof: Angle at Centre = 2 × Circumference",
      toolMode: 5,
      subOption: 0,
    ),
    AnglesInCirclePreset(
      chipLabel: "Theorem 12 Proof: Angles in Same Segment Equal",
      toolMode: 5,
      subOption: 1,
    ),
    AnglesInCirclePreset(
      chipLabel: "Theorem 13 Proof: Angle in a Semicircle = 90°",
      toolMode: 5,
      subOption: 2,
    ),

    // Exercise 2b & 2c Variations
    AnglesInCirclePreset(
      chipLabel: "Centre Angle: Circ. = 41° → q = 82°",
      toolMode: 0,
      subOption: 0,
      p1: "41",
    ),
    AnglesInCirclePreset(
      chipLabel: "Circumference Angle: Centre = 106° → r = 53°",
      toolMode: 0,
      subOption: 1,
      p1: "106",
    ),
    AnglesInCirclePreset(
      chipLabel: "Obtuse Circ. Angle: 126° → Reflex Centre = 252°",
      toolMode: 0,
      subOption: 0,
      p1: "126",
    ),
    AnglesInCirclePreset(
      chipLabel: "Obtuse + Acute Pair: Circ. = 119° → y = 238°, x = 122°, z = 61°",
      toolMode: 0,
      subOption: 0,
      p1: "119",
    ),
    AnglesInCirclePreset(
      chipLabel: "WAEC Reflex Pair: PÔR = 150° → Reflex = 210°, PŜR = 105°",
      toolMode: 0,
      subOption: 1,
      p1: "150",
    ),
    AnglesInCirclePreset(
      chipLabel: "WAEC Isosceles Radii: O^PQ = 36° → PÔQ = 108°, P^RQ = 54°",
      toolMode: 1,
      subOption: 0,
      p1: "36",
    ),
    AnglesInCirclePreset(
      chipLabel: "Exterior Circ. 134° → Int. 46°, Centre f = 92°, Base = 44°",
      toolMode: 1,
      subOption: 2,
      p1: "46",
    ),
    AnglesInCirclePreset(
      chipLabel: "WAEC Symbolic Radii: N^MO = a, N^LO = b → MÔL = 2(a + b)",
      toolMode: 1,
      subOption: 3,
      p1: "a",
      p2: "b",
    ),
    AnglesInCirclePreset(
      chipLabel: "Same Segment + Centre: 32° → w = 32°, v = 64°",
      toolMode: 2,
      subOption: 0,
      p1: "32",
    ),
    AnglesInCirclePreset(
      chipLabel: "Bow-Tie Intersecting Chords: 40° & 32° → a, b, c",
      toolMode: 2,
      subOption: 1,
      p1: "40",
      p2: "32",
    ),
    AnglesInCirclePreset(
      chipLabel: "Semicircle + Chords: Diameter = 13 cm, Chord = 5 cm",
      toolMode: 3,
      subOption: 1,
      p1: "13",
      p2: "5",
    ),
    AnglesInCirclePreset(
      chipLabel: "Algebraic Equation: Centre (4x + 20)° = 2 × Circ. (3x − 10)°",
      toolMode: 4,
      subOption: 0,
      p1: "4x + 20",
      p2: "3x - 10",
    ),
    AnglesInCirclePreset(
      chipLabel: "Algebraic Same Segment: (3x + 14)° = (5x − 18)°",
      toolMode: 4,
      subOption: 1,
      p1: "3x + 14",
      p2: "5x - 18",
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

  /// Builds the full, unabridged mathematical working for Section 3
  /// ("Exam-Ready Solution Protocol"), printing Given Information, every
  /// Step Title, its Rule/Reason, and every indented mathematical equation
  /// line by line so young SS2 students can follow effortlessly.
  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<AnglesInCircleStep> steps,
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

  static double _parsePositive(String raw, String fieldName) {
    final String cleaned = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll('cm', '')
        .replaceAll('m', '')
        .trim();
    if (cleaned.isEmpty) {
      throw FormatException('Please enter a value for $fieldName.');
    }
    final double? val = double.tryParse(cleaned);
    if (val == null || val.isNaN || val.isInfinite || val <= 0) {
      throw FormatException('$fieldName must be a number greater than 0.');
    }
    return val;
  }

  /// Parses simple linear expressions in `x` such as `"4x + 20"`, `"3x - 10"`,
  /// `"2x"`, `"x + 15"`, or `"110"` into `(coeffA, constB)` representing `a*x + b`.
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
        'Please enter a linear expression in x (e.g. 4x + 20) for $label.',
      );
    }

    // Tokenize into signed terms by inserting '+' before '-'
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

  static AnglesInCircleResult solve({
    required int toolMode,
    int subOption = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
  }) {
    try {
      switch (toolMode) {
        case 0:
          return _solveCentreAndCircumference(
            givenType: subOption,
            angleRaw: p1Raw,
          );
        case 1:
          return _solveIsoscelesRadii(
            variant: subOption,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 2:
          return _solveSameSegment(
            variant: subOption,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 3:
          return _solveSemicircle(
            variant: subOption,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 4:
          return _solveAlgebraicCircleAngle(
            variant: subOption,
            expr1Raw: p1Raw,
            expr2Raw: p2Raw,
          );
        case 5:
          return _solveTheoremProof(variant: subOption);
        default:
          return AnglesInCircleResult.error(
            toolMode: toolMode,
            message: 'Unknown Angles in a Circle tool mode.',
          );
      }
    } catch (e) {
      return AnglesInCircleResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: ANGLE AT CENTRE = 2 × ANGLE AT CIRCUMFERENCE (THEOREM 11 & EX. 3)
  // ===========================================================================

  static AnglesInCircleResult _solveCentreAndCircumference({
    required int givenType, // 0 = given circ angle, 1 = given central, 2 = given reflex central
    required String angleRaw,
  }) {
    final List<AnglesInCircleStep> steps = [];
    final List<String> given = [];

    if (givenType == 0) {
      // Given Angle at Circumference X^WZ (0° < angle < 180°)
      final double circ = _parseAngle(
        angleRaw,
        'Angle at Circumference (XŴZ)',
        minExclusive: 0.0,
        maxExclusive: 180.0,
      );

      given.add('Circle WXYZ with centre O');
      given.add('Angle at circumference, XŴZ = ${fmt(circ)}°');

      if (circ < 90.0 - _eps) {
        // Standard acute circumference angle (Worked Example 3: X^WZ = 33° -> XÔZ = 66°, reflex XÔZ = 294°, X^YZ = 147°)
        final double central = 2.0 * circ;
        final double reflex = 360.0 - central;
        final double minorCirc = reflex / 2.0;

        steps.add(AnglesInCircleStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 11: Angle at Centre = 2 × Angle at Circumference',
          title: 'Step 1: Multiply Circumference Angle **${fmt(circ)}°** by 2 → Central Angle **\$X\\hat{O}Z = ${fmt(central)}^\\circ\$**!',
          description:
          '• Minor arc **XZ** subtends **\$X\\hat{O}Z\$** at centre **O** and **\$X\\hat{W}Z = ${fmt(circ)}^\\circ\$** at the circumference.\n'
              '• By **Theorem 11**, the angle at the centre is twice the angle at the circumference:',
          mathLinesLaTeX: [
            'X\\hat{O}Z = 2 \\times X\\hat{W}Z \\quad (\\text{angle at centre} = 2 \\times \\text{angle at circumference})',
            'X\\hat{O}Z = 2 \\times ${fmt(circ)}^\\circ \\quad (\\text{Substitute } X\\hat{W}Z = ${fmt(circ)}^\\circ)',
            'X\\hat{O}Z = \\mathbf{${fmt(central)}^\\circ}',
          ],
          isRuleRecall: true,
        ));

        steps.add(AnglesInCircleStep(
          stepNumber: 2,
          ruleUsed: 'Angles at a Point Sum to 360°',
          title: 'Step 2: Subtract **${fmt(central)}°** from **360°** → **\$\\text{reflex } X\\hat{O}Z = ${fmt(reflex)}^\\circ\$**!',
          description:
          '• Around centre **O**, the acute central angle **\$X\\hat{O}Z\$** and the **reflex angle** **\$X\\hat{O}Z\$** make a complete turn of **\$360^\\circ\$**.',
          mathLinesLaTeX: [
            '\\text{reflex } X\\hat{O}Z + X\\hat{O}Z = 360^\\circ \\quad (\\text{angles at a point sum to } 360^\\circ)',
            '\\text{reflex } X\\hat{O}Z = 360^\\circ - ${fmt(central)}^\\circ',
            '\\text{reflex } X\\hat{O}Z = \\mathbf{${fmt(reflex)}^\\circ}',
          ],
        ));

        steps.add(AnglesInCircleStep(
          stepNumber: 3,
          ruleUsed: 'Theorem 11 Applied to Major Arc XWZ (Angle at Centre = 2 × Angle at Circumference)',
          title: 'Step 3: Divide **\$\\text{reflex } X\\hat{O}Z = ${fmt(reflex)}^\\circ\$** by 2 → **\$X\\hat{Y}Z = ${fmt(minorCirc)}^\\circ\$** ✓!',
          description:
          '• Major arc **XWZ** subtends **\$\\text{reflex } X\\hat{O}Z = ${fmt(reflex)}^\\circ\$** at centre **O** and **\$X\\hat{Y}Z\$** on the minor arc.\n'
              '• Therefore **\$\\text{reflex } X\\hat{O}Z = 2 \\times X\\hat{Y}Z\$**, so divide **\$${fmt(reflex)}^\\circ\$** by **2**:',
          mathLinesLaTeX: [
            '\\text{reflex } X\\hat{O}Z = 2 \\times X\\hat{Y}Z \\quad (\\text{angle at centre} = 2 \\times \\text{angle at circumference})',
            'X\\hat{Y}Z = \\frac{1}{2} \\times \\text{reflex } X\\hat{O}Z',
            'X\\hat{Y}Z = \\frac{${fmt(reflex)}^\\circ}{2} = \\mathbf{${fmt(minorCirc)}^\\circ}',
          ],
        ));

        final String hTex =
            '\\textbf{Theorem 11: } X\\hat{W}Z = ${fmt(circ)}^\\circ \\implies X\\hat{O}Z = \\mathbf{${fmt(central)}^\\circ}, \\; \\text{reflex } X\\hat{O}Z = \\mathbf{${fmt(reflex)}^\\circ}, \\; X\\hat{Y}Z = \\mathbf{${fmt(minorCirc)}^\\circ}';

        return AnglesInCircleResult(
          toolMode: 0,
          ruleRecallTitle: 'Theorem 11: Angle at Centre = 2 × Angle at Circumference!',
          ruleRecallBody:
          'An arc subtends an angle at the centre **O** that is **twice** the angle it subtends at any point on the remaining circumference—and around **O**, **\$\\text{acute } X\\hat{O}Z + \\text{reflex } X\\hat{O}Z = 360^\\circ\$**!',
          givenSummaryItems: given,
          finalAnswersLaTeX: {
            'Central Angle (XÔZ)': '\\mathbf{${fmt(central)}^\\circ}',
            'Reflex Central Angle': '\\mathbf{${fmt(reflex)}^\\circ}',
            'Minor-Arc Angle (XŶZ)': '\\mathbf{${fmt(minorCirc)}^\\circ}',
          },
          workingsLaTeX: _buildProtocol(hTex, given, steps, [
            '\\therefore \\; X\\hat{O}Z = \\mathbf{${fmt(central)}^\\circ}, \\quad \\text{reflex } X\\hat{O}Z = \\mathbf{${fmt(reflex)}^\\circ}, \\quad X\\hat{Y}Z = \\mathbf{${fmt(minorCirc)}^\\circ}',
          ]),
          steps: steps,
          canvasData: AnglesInCircleCanvasData(
            totalSteps: steps.length,
            visualKind: AnglesInCircleVisualKind.centreAndCircumferenceBoard,
            centralAngleDeg: central,
            reflexCentralAngleDeg: reflex,
            circumferenceAngleDeg: circ,
            minorCircumferenceAngleDeg: minorCirc,
            leftVertexLabel: 'X',
            rightVertexLabel: 'Z',
            topVertexLabel: 'W',
            bottomVertexLabel: 'Y',
            centralAngleLabel: '${fmt(central)}°',
            reflexAngleLabel: '${fmt(reflex)}°',
            topAngleLabel: '${fmt(circ)}°',
            bottomAngleLabel: '${fmt(minorCirc)}°',
            showReflexArc: true,
            showBottomVertex: true,
            circAngleHighlightSteps: const [1],
            centralAngleHighlightSteps: const [1, 2],
            sameSegmentHighlightSteps: const [3],
            headerLaTeX: hTex,
            subHeaderLaTeX:
            'X\\hat{O}Z = 2(${fmt(circ)}^\\circ) = ${fmt(central)}^\\circ \\implies \\text{reflex } X\\hat{O}Z = ${fmt(reflex)}^\\circ \\implies X\\hat{Y}Z = ${fmt(minorCirc)}^\\circ',
            card1Title: 'Central Angle XÔZ',
            card1LaTeX: '\\mathbf{${fmt(central)}^\\circ}',
            card2Title: 'Reflex XÔZ',
            card2LaTeX: '\\mathbf{${fmt(reflex)}^\\circ}',
            card3Title: 'Minor-Arc XŶZ',
            card3LaTeX: '\\mathbf{${fmt(minorCirc)}^\\circ}',
            bottomSummaryLaTeX:
            'X\\hat{O}Z = \\mathbf{${fmt(central)}^\\circ} \\quad | \\quad \\text{reflex } X\\hat{O}Z = \\mathbf{${fmt(reflex)}^\\circ} \\quad | \\quad X\\hat{Y}Z = \\mathbf{${fmt(minorCirc)}^\\circ}',
          ),
        );
      } else {
        // Obtuse circumference angle on minor arc (e.g., Ex. 2b Q1c 126°, Q1d 135°, Q1f 119°)
        final double reflex = 2.0 * circ;
        final double acuteCentral = 360.0 - reflex;
        final double majorCirc = acuteCentral / 2.0;

        steps.add(AnglesInCircleStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 11 (Fig. 2.9b): Reflex Central Angle = 2 × Obtuse Circumference Angle',
          title: 'Step 1: Multiply Obtuse Angle **${fmt(circ)}°** by 2 → **\$\\text{reflex } A\\hat{O}B = ${fmt(reflex)}^\\circ\$**!',
          description:
          '• Because **\$A\\hat{Q}B = ${fmt(circ)}^\\circ\$** is obtuse (greater than **\$90^\\circ\$**), it lies on the **minor arc** and is subtended by the **major arc**, so twice this angle gives the **reflex central angle**:',
          mathLinesLaTeX: [
            '\\text{reflex } A\\hat{O}B = 2 \\times A\\hat{Q}B \\quad (\\text{angle at centre} = 2 \\times \\text{angle at circumference})',
            '\\text{reflex } A\\hat{O}B = 2 \\times ${fmt(circ)}^\\circ = \\mathbf{${fmt(reflex)}^\\circ}',
          ],
          isRuleRecall: true,
        ));

        steps.add(AnglesInCircleStep(
          stepNumber: 2,
          ruleUsed: 'Angles at a Point Sum to 360°',
          title: 'Step 2: Subtract **${fmt(reflex)}°** from **360°** → Acute Central Angle **\$A\\hat{O}B = ${fmt(acuteCentral)}^\\circ\$**!',
          description:
          '• Subtract the reflex central angle from **\$360^\\circ\$** around centre **O**:',
          mathLinesLaTeX: [
            'A\\hat{O}B = 360^\\circ - \\text{reflex } A\\hat{O}B \\quad (\\text{angles at a point sum to } 360^\\circ)',
            'A\\hat{O}B = 360^\\circ - ${fmt(reflex)}^\\circ = \\mathbf{${fmt(acuteCentral)}^\\circ}',
          ],
        ));

        steps.add(AnglesInCircleStep(
          stepNumber: 3,
          ruleUsed: 'Theorem 11 Applied to Minor Arc AB',
          title: 'Step 3: Divide Acute **\$A\\hat{O}B = ${fmt(acuteCentral)}^\\circ\$** by 2 → Major-Arc Angle **\$A\\hat{P}B = ${fmt(majorCirc)}^\\circ\$** ✓!',
          description:
          '• On the major arc, **\$A\\hat{P}B\$** is half of the acute central angle **\$A\\hat{O}B\$**:',
          mathLinesLaTeX: [
            'A\\hat{P}B = \\frac{1}{2} \\times A\\hat{O}B = \\frac{${fmt(acuteCentral)}^\\circ}{2} = \\mathbf{${fmt(majorCirc)}^\\circ}',
          ],
        ));

        final String hTex =
            '\\textbf{Obtuse Circumference Angle: } A\\hat{Q}B = ${fmt(circ)}^\\circ \\implies \\text{reflex } A\\hat{O}B = \\mathbf{${fmt(reflex)}^\\circ}, \\; A\\hat{O}B = \\mathbf{${fmt(acuteCentral)}^\\circ}, \\; A\\hat{P}B = \\mathbf{${fmt(majorCirc)}^\\circ}';

        return AnglesInCircleResult(
          toolMode: 0,
          ruleRecallTitle: 'Obtuse Angle at the Circumference (> 90°) Pairs with the Reflex Central Angle!',
          ruleRecallBody:
          'When a point **Q** lies on the minor arc, **\$A\\hat{Q}B > 90^\\circ\$** and **\$2 \\times A\\hat{Q}B = \\text{reflex } A\\hat{O}B\$** (between **\$180^\\circ\$** and **\$360^\\circ\$**)!',
          givenSummaryItems: given,
          finalAnswersLaTeX: {
            'Reflex Central Angle': '\\mathbf{${fmt(reflex)}^\\circ}',
            'Acute Central Angle (AÔB)': '\\mathbf{${fmt(acuteCentral)}^\\circ}',
            'Major-Arc Angle (A^PB)': '\\mathbf{${fmt(majorCirc)}^\\circ}',
          },
          workingsLaTeX: _buildProtocol(hTex, given, steps, [
            '\\therefore \\; \\text{reflex } A\\hat{O}B = \\mathbf{${fmt(reflex)}^\\circ}, \\quad A\\hat{O}B = \\mathbf{${fmt(acuteCentral)}^\\circ}, \\quad A\\hat{P}B = \\mathbf{${fmt(majorCirc)}^\\circ}',
          ]),
          steps: steps,
          canvasData: AnglesInCircleCanvasData(
            totalSteps: steps.length,
            visualKind: AnglesInCircleVisualKind.centreAndCircumferenceBoard,
            centralAngleDeg: acuteCentral,
            reflexCentralAngleDeg: reflex,
            circumferenceAngleDeg: majorCirc,
            minorCircumferenceAngleDeg: circ,
            leftVertexLabel: 'A',
            rightVertexLabel: 'B',
            topVertexLabel: 'P',
            bottomVertexLabel: 'Q',
            centralAngleLabel: '${fmt(acuteCentral)}°',
            reflexAngleLabel: '${fmt(reflex)}°',
            topAngleLabel: '${fmt(majorCirc)}°',
            bottomAngleLabel: '${fmt(circ)}°',
            showReflexArc: true,
            showBottomVertex: true,
            circAngleHighlightSteps: const [1, 3],
            centralAngleHighlightSteps: const [1, 2],
            headerLaTeX: hTex,
            subHeaderLaTeX:
            '\\text{reflex } A\\hat{O}B = 2(${fmt(circ)}^\\circ) = ${fmt(reflex)}^\\circ \\implies A\\hat{O}B = ${fmt(acuteCentral)}^\\circ \\implies A\\hat{P}B = ${fmt(majorCirc)}^\\circ',
            card1Title: 'Reflex Central',
            card1LaTeX: '\\mathbf{${fmt(reflex)}^\\circ}',
            card2Title: 'Acute Central',
            card2LaTeX: '\\mathbf{${fmt(acuteCentral)}^\\circ}',
            card3Title: 'Major-Arc A^PB',
            card3LaTeX: '\\mathbf{${fmt(majorCirc)}^\\circ}',
            bottomSummaryLaTeX:
            '\\text{reflex } A\\hat{O}B = \\mathbf{${fmt(reflex)}^\\circ} \\quad | \\quad A\\hat{O}B = \\mathbf{${fmt(acuteCentral)}^\\circ} \\quad | \\quad A\\hat{P}B = \\mathbf{${fmt(majorCirc)}^\\circ}',
          ),
        );
      }
    }

    if (givenType == 1) {
      // Given Central Angle PÔR (0° < angle < 180°, e.g. Ex. 2b Q1b 106° or Q2 PÔR = 150° -> P^SR = 105°)
      final double central = _parseAngle(
        angleRaw,
        'Angle at Centre (PÔR)',
        minExclusive: 0.0,
        maxExclusive: 180.0,
      );
      final double majorCirc = central / 2.0;
      final double reflex = 360.0 - central;
      final double minorCirc = reflex / 2.0;

      given.add('Circle with centre O');
      given.add('Angle at centre, PÔR = ${fmt(central)}°');

      steps.add(AnglesInCircleStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 11: Angle at Circumference = ½ × Angle at Centre',
        title: 'Step 1: Divide Central Angle **${fmt(central)}°** by 2 → Major-Arc Angle **\$P\\hat{Q}R = ${fmt(majorCirc)}^\\circ\$**!',
        description:
        '• Minor arc **PR** subtends **\$P\\hat{O}R = ${fmt(central)}^\\circ\$** at centre **O** and **\$P\\hat{Q}R\$** on the major arc:',
        mathLinesLaTeX: [
          'P\\hat{O}R = 2 \\times P\\hat{Q}R \\quad (\\text{angle at centre} = 2 \\times \\text{angle at circumference})',
          'P\\hat{Q}R = \\frac{1}{2} \\times P\\hat{O}R = \\frac{${fmt(central)}^\\circ}{2} = \\mathbf{${fmt(majorCirc)}^\\circ}',
        ],
        isRuleRecall: true,
      ));

      steps.add(AnglesInCircleStep(
        stepNumber: 2,
        ruleUsed: 'Angles at a Point Sum to 360°',
        title: 'Step 2: Find **\$\\text{reflex } P\\hat{O}R = 360^\\circ - ${fmt(central)}^\\circ = ${fmt(reflex)}^\\circ\$**!',
        description:
        '• Subtract **\$P\\hat{O}R = ${fmt(central)}^\\circ\$** from **\$360^\\circ\$** around centre **O**:',
        mathLinesLaTeX: [
          '\\text{reflex } P\\hat{O}R = 360^\\circ - P\\hat{O}R \\quad (\\text{angles at a point sum to } 360^\\circ)',
          '\\text{reflex } P\\hat{O}R = 360^\\circ - ${fmt(central)}^\\circ = \\mathbf{${fmt(reflex)}^\\circ}',
        ],
      ));

      steps.add(AnglesInCircleStep(
        stepNumber: 3,
        ruleUsed: 'Theorem 11 Applied to Reflex Central Angle',
        title: 'Step 3: Divide **\$\\text{reflex } P\\hat{O}R = ${fmt(reflex)}^\\circ\$** by 2 → Minor-Arc Angle **\$P\\hat{S}R = ${fmt(minorCirc)}^\\circ\$** ✓!',
        description:
        '• Major arc **PQR** subtends **\$\\text{reflex } P\\hat{O}R = ${fmt(reflex)}^\\circ\$** at centre **O** and **\$P\\hat{S}R\$** on the minor arc:',
        mathLinesLaTeX: [
          'P\\hat{S}R = \\frac{1}{2} \\times \\text{reflex } P\\hat{O}R',
          'P\\hat{S}R = \\frac{${fmt(reflex)}^\\circ}{2} = \\mathbf{${fmt(minorCirc)}^\\circ}',
        ],
      ));

      final String hTex =
          '\\textbf{Given Central Angle: } P\\hat{O}R = ${fmt(central)}^\\circ \\implies P\\hat{Q}R = \\mathbf{${fmt(majorCirc)}^\\circ}, \\; P\\hat{S}R = \\mathbf{${fmt(minorCirc)}^\\circ}';

      return AnglesInCircleResult(
        toolMode: 0,
        ruleRecallTitle: 'Angle at Circumference = Half of the Subtending Central Angle!',
        ruleRecallBody:
        'Divide the acute central angle by **2** for the major-arc angle, or subtract from **\$360^\\circ\$** first and divide by **2** for the minor-arc angle (**\$P\\hat{S}R\$**)!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Major-Arc Angle (P^QR)': '\\mathbf{${fmt(majorCirc)}^\\circ}',
          'Reflex Central Angle': '\\mathbf{${fmt(reflex)}^\\circ}',
          'Minor-Arc Angle (PŜR)': '\\mathbf{${fmt(minorCirc)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; P\\hat{Q}R = \\mathbf{${fmt(majorCirc)}^\\circ}, \\quad \\text{reflex } P\\hat{O}R = \\mathbf{${fmt(reflex)}^\\circ}, \\quad P\\hat{S}R = \\mathbf{${fmt(minorCirc)}^\\circ}',
        ]),
        steps: steps,
        canvasData: AnglesInCircleCanvasData(
          totalSteps: steps.length,
          visualKind: AnglesInCircleVisualKind.centreAndCircumferenceBoard,
          centralAngleDeg: central,
          reflexCentralAngleDeg: reflex,
          circumferenceAngleDeg: majorCirc,
          minorCircumferenceAngleDeg: minorCirc,
          leftVertexLabel: 'P',
          rightVertexLabel: 'R',
          topVertexLabel: 'Q',
          bottomVertexLabel: 'S',
          centralAngleLabel: '${fmt(central)}°',
          reflexAngleLabel: '${fmt(reflex)}°',
          topAngleLabel: '${fmt(majorCirc)}°',
          bottomAngleLabel: '${fmt(minorCirc)}°',
          showReflexArc: true,
          showBottomVertex: true,
          centralAngleHighlightSteps: const [1, 2],
          circAngleHighlightSteps: const [1],
          sameSegmentHighlightSteps: const [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'P\\hat{Q}R = \\frac{${fmt(central)}^\\circ}{2} = ${fmt(majorCirc)}^\\circ \\quad | \\quad P\\hat{S}R = \\frac{${fmt(reflex)}^\\circ}{2} = ${fmt(minorCirc)}^\\circ',
          card1Title: 'Major-Arc P^QR',
          card1LaTeX: '\\mathbf{${fmt(majorCirc)}^\\circ}',
          card2Title: 'Reflex PÔR',
          card2LaTeX: '\\mathbf{${fmt(reflex)}^\\circ}',
          card3Title: 'Minor-Arc PŜR',
          card3LaTeX: '\\mathbf{${fmt(minorCirc)}^\\circ}',
          bottomSummaryLaTeX:
          'P\\hat{Q}R = \\mathbf{${fmt(majorCirc)}^\\circ} \\quad | \\quad P\\hat{S}R = \\mathbf{${fmt(minorCirc)}^\\circ}',
        ),
      );
    }

    // givenType == 2: Given Reflex Central Angle (180° < reflex < 360°)
    final double reflex = _parseAngle(
      angleRaw,
      'Reflex Central Angle (reflex AÔB)',
      minExclusive: 180.0,
      maxExclusive: 360.0,
    );
    final double minorCirc = reflex / 2.0;
    final double acuteCentral = 360.0 - reflex;
    final double majorCirc = acuteCentral / 2.0;

    given.add('Circle with centre O');
    given.add('Reflex angle at centre, reflex AÔB = ${fmt(reflex)}°');

    steps.add(AnglesInCircleStep(
      stepNumber: 1,
      ruleUsed: 'Theorem 11: Minor-Arc Circumference Angle = ½ × Reflex Central Angle',
      title: 'Step 1: Divide **\$\\text{reflex } A\\hat{O}B = ${fmt(reflex)}^\\circ\$** by 2 → **\$A\\hat{Q}B = ${fmt(minorCirc)}^\\circ\$**!',
      description:
      '• Major arc **APB** subtends **\$\\text{reflex } A\\hat{O}B = ${fmt(reflex)}^\\circ\$** at centre **O** and **\$A\\hat{Q}B\$** on the minor arc:',
      mathLinesLaTeX: [
        'A\\hat{Q}B = \\frac{1}{2} \\times \\text{reflex } A\\hat{O}B = \\frac{${fmt(reflex)}^\\circ}{2} = \\mathbf{${fmt(minorCirc)}^\\circ}',
      ],
      isRuleRecall: true,
    ));

    steps.add(AnglesInCircleStep(
      stepNumber: 2,
      ruleUsed: 'Angles at a Point Sum to 360° & Theorem 11',
      title: 'Step 2: Find Acute **\$A\\hat{O}B = ${fmt(acuteCentral)}^\\circ\$** and Major-Arc **\$A\\hat{P}B = ${fmt(majorCirc)}^\\circ\$** ✓!',
      description:
      '• Subtract **\$${fmt(reflex)}^\\circ\$** from **\$360^\\circ\$** to get acute **\$A\\hat{O}B\$**, then halve it for **\$A\\hat{P}B\$**:',
      mathLinesLaTeX: [
        'A\\hat{O}B = 360^\\circ - ${fmt(reflex)}^\\circ = \\mathbf{${fmt(acuteCentral)}^\\circ}',
        'A\\hat{P}B = \\frac{${fmt(acuteCentral)}^\\circ}{2} = \\mathbf{${fmt(majorCirc)}^\\circ}',
      ],
    ));

    final String hTex =
        '\\textbf{Given Reflex Central Angle: } \\text{reflex } A\\hat{O}B = ${fmt(reflex)}^\\circ \\implies A\\hat{Q}B = \\mathbf{${fmt(minorCirc)}^\\circ}, \\; A\\hat{P}B = \\mathbf{${fmt(majorCirc)}^\\circ}';

    return AnglesInCircleResult(
      toolMode: 0,
      ruleRecallTitle: 'Reflex Angle at Centre = 2 × Obtuse Angle on Minor Arc!',
      ruleRecallBody:
      'Divide the reflex central angle by **2** to find the obtuse circumference angle **\$A\\hat{Q}B\$**, and subtract from **\$360^\\circ\$** to find the acute central angle **\$A\\hat{O}B\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Minor-Arc Angle (A^QB)': '\\mathbf{${fmt(minorCirc)}^\\circ}',
        'Acute Central Angle (AÔB)': '\\mathbf{${fmt(acuteCentral)}^\\circ}',
        'Major-Arc Angle (A^PB)': '\\mathbf{${fmt(majorCirc)}^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; A\\hat{Q}B = \\mathbf{${fmt(minorCirc)}^\\circ}, \\quad A\\hat{O}B = \\mathbf{${fmt(acuteCentral)}^\\circ}, \\quad A\\hat{P}B = \\mathbf{${fmt(majorCirc)}^\\circ}',
      ]),
      steps: steps,
      canvasData: AnglesInCircleCanvasData(
        totalSteps: steps.length,
        visualKind: AnglesInCircleVisualKind.centreAndCircumferenceBoard,
        centralAngleDeg: acuteCentral,
        reflexCentralAngleDeg: reflex,
        circumferenceAngleDeg: majorCirc,
        minorCircumferenceAngleDeg: minorCirc,
        centralAngleLabel: '${fmt(acuteCentral)}°',
        reflexAngleLabel: '${fmt(reflex)}°',
        topAngleLabel: '${fmt(majorCirc)}°',
        bottomAngleLabel: '${fmt(minorCirc)}°',
        showReflexArc: true,
        showBottomVertex: true,
        centralAngleHighlightSteps: const [1, 2],
        circAngleHighlightSteps: const [1, 2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'A\\hat{Q}B = \\frac{${fmt(reflex)}^\\circ}{2} = ${fmt(minorCirc)}^\\circ \\quad | \\quad A\\hat{O}B = ${fmt(acuteCentral)}^\\circ \\implies A\\hat{P}B = ${fmt(majorCirc)}^\\circ',
        card1Title: 'Minor-Arc A^QB',
        card1LaTeX: '\\mathbf{${fmt(minorCirc)}^\\circ}',
        card2Title: 'Acute AÔB',
        card2LaTeX: '\\mathbf{${fmt(acuteCentral)}^\\circ}',
        card3Title: 'Major-Arc A^PB',
        card3LaTeX: '\\mathbf{${fmt(majorCirc)}^\\circ}',
        bottomSummaryLaTeX:
        'A\\hat{Q}B = \\mathbf{${fmt(minorCirc)}^\\circ} \\quad | \\quad A\\hat{P}B = \\mathbf{${fmt(majorCirc)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: ISOSCELES RADII TRIANGLE △OAB + CIRCLE ANGLES (EX. 2b Q3, Q4 & Q5)
  // ===========================================================================

  static AnglesInCircleResult _solveIsoscelesRadii({
    required int variant, // 0 = given base angle, 1 = given central, 2 = given circ, 3 = dual radii △MNO & △LNO
    required String p1Raw,
    required String p2Raw,
  }) {
    if (variant == 0) {
      // Given Base Angle O^PQ (e.g. Ex. 2b Q3: O^PQ = 36° -> O^QP = 36° -> PÔQ = 108° -> P^RQ = 54°)
      final double base = _parseAngle(
        p1Raw,
        'Base Angle (O^PQ)',
        minExclusive: 0.0,
        maxExclusive: 90.0,
      );
      final double central = 180.0 - 2.0 * base;
      final double circ = central / 2.0;

      final given = <String>[
        'Circle PQR with centre O (radii |OP| = |OQ| = r)',
        'Base angle in △OPQ: O^PQ = ${fmt(base)}°',
      ];

      final steps = <AnglesInCircleStep>[
        AnglesInCircleStep(
          stepNumber: 1,
          ruleUsed: 'Radii of Same Circle Are Equal (|OP| = |OQ|) → Isosceles △OPQ',
          title: 'Step 1: Deduce Equal Base Angle **\$O\\hat{Q}P = O\\hat{P}Q = ${fmt(base)}^\\circ\$**!',
          description:
          '• Because **O** is the centre of the circle, **\$|OP| = |OQ| = r\$** *(radii of the same circle)*.\n'
              '• Hence **\$\\triangle OPQ\$** is isosceles, so its base angles opposite the equal radii are equal:',
          mathLinesLaTeX: [
            '|OP| = |OQ| \\quad (\\text{radii of the same circle})',
            '\\therefore \\; O\\hat{Q}P = O\\hat{P}Q = \\mathbf{${fmt(base)}^\\circ} \\quad (\\text{base angles of isosceles } \\triangle OPQ)',
          ],
          isRuleRecall: true,
        ),
        AnglesInCircleStep(
          stepNumber: 2,
          ruleUsed: 'Angle Sum of a Triangle = 180°',
          title: 'Step 2: Calculate Central Angle **\$P\\hat{O}Q = 180^\\circ - ${fmt(base)}^\\circ - ${fmt(base)}^\\circ = ${fmt(central)}^\\circ\$**!',
          description:
          '• The three interior angles of **\$\\triangle OPQ\$** sum to **\$180^\\circ\$**. Subtract both base angles from **\$180^\\circ\$**:',
          mathLinesLaTeX: [
            'P\\hat{O}Q + O\\hat{P}Q + O\\hat{Q}P = 180^\\circ \\quad (\\text{angle sum of } \\triangle OPQ = 180^\\circ)',
            'P\\hat{O}Q = 180^\\circ - ${fmt(base)}^\\circ - ${fmt(base)}^\\circ',
            'P\\hat{O}Q = 180^\\circ - ${fmt(2 * base)}^\\circ = \\mathbf{${fmt(central)}^\\circ}',
          ],
        ),
        AnglesInCircleStep(
          stepNumber: 3,
          ruleUsed: 'Theorem 11: Angle at Centre = 2 × Angle at Circumference',
          title: 'Step 3: Halve **\$P\\hat{O}Q = ${fmt(central)}^\\circ\$** → Circumference Angle **\$P\\hat{R}Q = ${fmt(circ)}^\\circ\$** ✓!',
          description:
          '• Arc **PQ** subtends **\$P\\hat{O}Q = ${fmt(central)}^\\circ\$** at centre **O** and **\$P\\hat{R}Q\$** at the circumference:',
          mathLinesLaTeX: [
            'P\\hat{R}Q = \\frac{1}{2} \\times P\\hat{O}Q \\quad (\\text{angle at centre} = 2 \\times \\text{angle at circumference})',
            'P\\hat{R}Q = \\frac{${fmt(central)}^\\circ}{2} = \\mathbf{${fmt(circ)}^\\circ}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Isosceles Radii } \\triangle OPQ: O\\hat{P}Q = ${fmt(base)}^\\circ \\implies P\\hat{O}Q = \\mathbf{${fmt(central)}^\\circ}, \\; P\\hat{R}Q = \\mathbf{${fmt(circ)}^\\circ}';

      return AnglesInCircleResult(
        toolMode: 1,
        ruleRecallTitle: 'Spot the Hidden Isosceles Triangle: Two Radii Always Have Equal Base Angles!',
        ruleRecallBody:
        'Whenever two sides of a triangle are **radii** (**\$|OP| = |OQ|\$**), the triangle is **isosceles**—so its base angles are equal (**\$O\\hat{P}Q = O\\hat{Q}P\$**) and sum with the central angle to **\$180^\\circ\$**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Base Angle (O^QP)': '\\mathbf{${fmt(base)}^\\circ}',
          'Central Angle (PÔQ)': '\\mathbf{${fmt(central)}^\\circ}',
          'Circumference Angle (P^RQ)': '\\mathbf{${fmt(circ)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; O\\hat{Q}P = \\mathbf{${fmt(base)}^\\circ}, \\quad P\\hat{O}Q = \\mathbf{${fmt(central)}^\\circ}, \\quad P\\hat{R}Q = \\mathbf{${fmt(circ)}^\\circ}',
        ]),
        steps: steps,
        canvasData: AnglesInCircleCanvasData(
          totalSteps: steps.length,
          visualKind: AnglesInCircleVisualKind.isoscelesRadiiTriangleBoard,
          centralAngleDeg: central,
          circumferenceAngleDeg: circ,
          baseAngleDeg: base,
          leftVertexLabel: 'P',
          rightVertexLabel: 'Q',
          topVertexLabel: 'R',
          centralAngleLabel: '${fmt(central)}°',
          topAngleLabel: '${fmt(circ)}°',
          leftAngleLabel: '${fmt(base)}°',
          rightAngleLabel: '${fmt(base)}°',
          showRadiiTicks: true,
          radiiHighlightSteps: const [1],
          centralAngleHighlightSteps: const [2],
          circAngleHighlightSteps: const [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'O\\hat{P}Q = O\\hat{Q}P = ${fmt(base)}^\\circ \\implies P\\hat{O}Q = ${fmt(central)}^\\circ \\implies P\\hat{R}Q = ${fmt(circ)}^\\circ',
          card1Title: 'Base Angles',
          card1LaTeX: '${fmt(base)}^\\circ',
          card2Title: 'Central PÔQ',
          card2LaTeX: '\\mathbf{${fmt(central)}^\\circ}',
          card3Title: 'Circ. P^RQ',
          card3LaTeX: '\\mathbf{${fmt(circ)}^\\circ}',
          bottomSummaryLaTeX:
          'P\\hat{O}Q = \\mathbf{${fmt(central)}^\\circ} \\quad | \\quad P\\hat{R}Q = \\mathbf{${fmt(circ)}^\\circ}',
        ),
      );
    }

    if (variant == 1) {
      // Given Central Angle AÔB -> Find Base Angles O^AB = O^BA and Circ. Angle A^PB
      final double central = _parseAngle(
        p1Raw,
        'Central Angle (AÔB)',
        minExclusive: 0.0,
        maxExclusive: 180.0,
      );
      final double base = (180.0 - central) / 2.0;
      final double circ = central / 2.0;

      final given = <String>[
        'Circle APB with centre O (radii |OA| = |OB| = r)',
        'Central angle, AÔB = ${fmt(central)}°',
      ];

      final steps = <AnglesInCircleStep>[
        AnglesInCircleStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 11: Angle at Circumference = ½ × Angle at Centre',
          title: 'Step 1: Find Circumference Angle **\$A\\hat{P}B = \\frac{${fmt(central)}^\\circ}{2} = ${fmt(circ)}^\\circ\$**!',
          description:
          '• Arc **AB** subtends **\$A\\hat{O}B = ${fmt(central)}^\\circ\$** at centre **O** and **\$A\\hat{P}B\$** at the circumference:',
          mathLinesLaTeX: [
            'A\\hat{P}B = \\frac{1}{2} \\times A\\hat{O}B = \\frac{${fmt(central)}^\\circ}{2} = \\mathbf{${fmt(circ)}^\\circ}',
          ],
          isRuleRecall: true,
        ),
        AnglesInCircleStep(
          stepNumber: 2,
          ruleUsed: 'Isosceles △OAB (|OA| = |OB|) & Triangle Angle Sum = 180°',
          title: 'Step 2: Calculate Equal Base Angles **\$O\\hat{A}B = O\\hat{B}A = ${fmt(base)}^\\circ\$** ✓!',
          description:
          '• Since **\$|OA| = |OB|\$** *(radii)*, **\$O\\hat{A}B = O\\hat{B}A\$**. Subtract **\$A\\hat{O}B = ${fmt(central)}^\\circ\$** from **\$180^\\circ\$** and divide by **2**:',
          mathLinesLaTeX: [
            'O\\hat{A}B + O\\hat{B}A + A\\hat{O}B = 180^\\circ \\quad (\\text{angle sum of } \\triangle OAB)',
            '2 \\times O\\hat{A}B = 180^\\circ - ${fmt(central)}^\\circ = ${fmt(180 - central)}^\\circ',
            'O\\hat{A}B = O\\hat{B}A = \\frac{${fmt(180 - central)}^\\circ}{2} = \\mathbf{${fmt(base)}^\\circ}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Isosceles } \\triangle OAB: A\\hat{O}B = ${fmt(central)}^\\circ \\implies O\\hat{A}B = O\\hat{B}A = \\mathbf{${fmt(base)}^\\circ}, \\; A\\hat{P}B = \\mathbf{${fmt(circ)}^\\circ}';

      return AnglesInCircleResult(
        toolMode: 1,
        ruleRecallTitle: 'Base Angles of Isosceles △OAB = (180° − Central Angle) ÷ 2!',
        ruleRecallBody:
        'Because **\$|OA| = |OB|\$** *(radii)*, subtracting the central angle from **\$180^\\circ\$** leaves the sum of the two equal base angles!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Circumference Angle (A^PB)': '\\mathbf{${fmt(circ)}^\\circ}',
          'Base Angles (O^AB = O^BA)': '\\mathbf{${fmt(base)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; A\\hat{P}B = \\mathbf{${fmt(circ)}^\\circ}, \\quad O\\hat{A}B = O\\hat{B}A = \\mathbf{${fmt(base)}^\\circ}',
        ]),
        steps: steps,
        canvasData: AnglesInCircleCanvasData(
          totalSteps: steps.length,
          visualKind: AnglesInCircleVisualKind.isoscelesRadiiTriangleBoard,
          centralAngleDeg: central,
          circumferenceAngleDeg: circ,
          baseAngleDeg: base,
          centralAngleLabel: '${fmt(central)}°',
          topAngleLabel: '${fmt(circ)}°',
          leftAngleLabel: '${fmt(base)}°',
          rightAngleLabel: '${fmt(base)}°',
          showRadiiTicks: true,
          centralAngleHighlightSteps: const [1],
          circAngleHighlightSteps: const [1],
          radiiHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'A\\hat{P}B = ${fmt(circ)}^\\circ \\quad | \\quad O\\hat{A}B = O\\hat{B}A = \\frac{180^\\circ - ${fmt(central)}^\\circ}{2} = ${fmt(base)}^\\circ',
          card1Title: 'Central AÔB',
          card1LaTeX: '${fmt(central)}^\\circ',
          card2Title: 'Circ. A^PB',
          card2LaTeX: '\\mathbf{${fmt(circ)}^\\circ}',
          card3Title: 'Base Angles',
          card3LaTeX: '\\mathbf{${fmt(base)}^\\circ}',
          bottomSummaryLaTeX:
          'A\\hat{P}B = \\mathbf{${fmt(circ)}^\\circ} \\quad | \\quad O\\hat{A}B = O\\hat{B}A = \\mathbf{${fmt(base)}^\\circ}',
        ),
      );
    }

    if (variant == 2) {
      // Given Circumference Angle A^PB -> Central AÔB = 2 * A^PB -> Base Angles = (180 - AÔB)/2 (Ex. 2b Q4b)
      final double circ = _parseAngle(
        p1Raw,
        'Circumference Angle (A^PB)',
        minExclusive: 0.0,
        maxExclusive: 90.0,
      );
      final double central = 2.0 * circ;
      final double base = (180.0 - central) / 2.0;

      final given = <String>[
        'Circle APB with centre O (radii |OA| = |OB| = r)',
        'Circumference angle, A^PB = ${fmt(circ)}°',
      ];

      final steps = <AnglesInCircleStep>[
        AnglesInCircleStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 11: Angle at Centre = 2 × Angle at Circumference',
          title: 'Step 1: Find Central Angle **\$A\\hat{O}B = 2 \\times ${fmt(circ)}^\\circ = ${fmt(central)}^\\circ\$**!',
          description:
          '• By **Theorem 11**, the central angle **\$A\\hat{O}B\$** is twice the circumference angle **\$A\\hat{P}B = ${fmt(circ)}^\\circ\$**:',
          mathLinesLaTeX: [
            'A\\hat{O}B = 2 \\times A\\hat{P}B = 2 \\times ${fmt(circ)}^\\circ = \\mathbf{${fmt(central)}^\\circ}',
          ],
          isRuleRecall: true,
        ),
        AnglesInCircleStep(
          stepNumber: 2,
          ruleUsed: 'Isosceles △OAB (|OA| = |OB|) & Triangle Angle Sum = 180°',
          title: 'Step 2: Calculate Equal Base Angles **\$O\\hat{A}B = O\\hat{B}A = ${fmt(base)}^\\circ\$** ✓!',
          description:
          '• Since **\$|OA| = |OB|\$** *(radii)*, **\$O\\hat{A}B = O\\hat{B}A\$**:',
          mathLinesLaTeX: [
            'O\\hat{A}B + O\\hat{B}A + A\\hat{O}B = 180^\\circ \\quad (\\text{angle sum of } \\triangle OAB)',
            '2 \\times O\\hat{A}B = 180^\\circ - ${fmt(central)}^\\circ = ${fmt(180 - central)}^\\circ',
            'O\\hat{A}B = O\\hat{B}A = \\frac{${fmt(180 - central)}^\\circ}{2} = \\mathbf{${fmt(base)}^\\circ}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Circ. to Radii Triangle: } A\\hat{P}B = ${fmt(circ)}^\\circ \\implies A\\hat{O}B = \\mathbf{${fmt(central)}^\\circ}, \\; O\\hat{A}B = O\\hat{B}A = \\mathbf{${fmt(base)}^\\circ}';

      return AnglesInCircleResult(
        toolMode: 1,
        ruleRecallTitle: 'Two-Step Chain: Circumference Angle → Central Angle → Isosceles Base Angles!',
        ruleRecallBody:
        'Double the circumference angle to find **\$A\\hat{O}B\$**, then use **\$|OA| = |OB|\$** and the **\$180^\\circ\$** triangle angle sum to find **\$O\\hat{A}B\$** and **\$O\\hat{B}A\$**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Central Angle (AÔB)': '\\mathbf{${fmt(central)}^\\circ}',
          'Base Angles (O^AB = O^BA)': '\\mathbf{${fmt(base)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; A\\hat{O}B = \\mathbf{${fmt(central)}^\\circ}, \\quad O\\hat{A}B = O\\hat{B}A = \\mathbf{${fmt(base)}^\\circ}',
        ]),
        steps: steps,
        canvasData: AnglesInCircleCanvasData(
          totalSteps: steps.length,
          visualKind: AnglesInCircleVisualKind.isoscelesRadiiTriangleBoard,
          centralAngleDeg: central,
          circumferenceAngleDeg: circ,
          baseAngleDeg: base,
          centralAngleLabel: '${fmt(central)}°',
          topAngleLabel: '${fmt(circ)}°',
          leftAngleLabel: '${fmt(base)}°',
          rightAngleLabel: '${fmt(base)}°',
          showRadiiTicks: true,
          circAngleHighlightSteps: const [1],
          centralAngleHighlightSteps: const [1],
          radiiHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'A\\hat{O}B = 2(${fmt(circ)}^\\circ) = ${fmt(central)}^\\circ \\implies O\\hat{A}B = O\\hat{B}A = ${fmt(base)}^\\circ',
          card1Title: 'Circ. A^PB',
          card1LaTeX: '${fmt(circ)}^\\circ',
          card2Title: 'Central AÔB',
          card2LaTeX: '\\mathbf{${fmt(central)}^\\circ}',
          card3Title: 'Base Angles',
          card3LaTeX: '\\mathbf{${fmt(base)}^\\circ}',
          bottomSummaryLaTeX:
          'A\\hat{O}B = \\mathbf{${fmt(central)}^\\circ} \\quad | \\quad O\\hat{A}B = O\\hat{B}A = \\mathbf{${fmt(base)}^\\circ}',
        ),
      );
    }

    // variant == 3: Dual Isosceles Radii Triangles △MNO & △LNO (Ex. 2b Q5 symbolic a & b, or numeric!)
    final String rawA = p1Raw.trim().isEmpty ? 'a' : p1Raw.trim();
    final String rawB = p2Raw.trim().isEmpty ? 'b' : p2Raw.trim();
    final double? numA = double.tryParse(rawA.replaceAll('°', ''));
    final double? numB = double.tryParse(rawB.replaceAll('°', ''));

    if (numA != null && numB != null) {
      if (numA <= 0 || numB <= 0 || numA + numB >= 90.0 - _eps) {
        throw const FormatException(
          'In △MNL, the sum a + b must be strictly between 0° and 90° so that obtuse MÔL = 2(a + b) is less than 180°.',
        );
      }
      final double mnl = numA + numB;
      final double mol = 2.0 * mnl;

      final given = <String>[
        'Circle MNL with centre O (radii |OM| = |ON| = |OL| = r)',
        'N^MO = ${fmt(numA)}° and N^LO = ${fmt(numB)}°',
      ];

      final steps = <AnglesInCircleStep>[
        AnglesInCircleStep(
          stepNumber: 1,
          ruleUsed: 'Construction: Join Radius ON to Form Two Isosceles Triangles △MNO & △LNO',
          title: 'Step 1: Join **ON** → **\$M\\hat{N}O = ${fmt(numA)}^\\circ\$** and **\$L\\hat{N}O = ${fmt(numB)}^\\circ\$**!',
          description:
          '• Join radius **ON**. Because **\$|OM| = |ON| = |OL|\$** *(radii)*, both **\$\\triangle MNO\$** and **\$\\triangle LNO\$** are isosceles:\n'
              '  – In **\$\\triangle MNO\$**: **\$M\\hat{N}O = N\\hat{M}O = ${fmt(numA)}^\\circ\$**\n'
              '  – In **\$\\triangle LNO\$**: **\$L\\hat{N}O = N\\hat{L}O = ${fmt(numB)}^\\circ\$**',
          mathLinesLaTeX: [
            'M\\hat{N}O = N\\hat{M}O = ${fmt(numA)}^\\circ \\quad (\\text{radii } |OM| = |ON|)',
            'L\\hat{N}O = N\\hat{L}O = ${fmt(numB)}^\\circ \\quad (\\text{radii } |OL| = |ON|)',
            '\\therefore \\; M\\hat{N}L = M\\hat{N}O + L\\hat{N}O = ${fmt(numA)}^\\circ + ${fmt(numB)}^\\circ = \\mathbf{${fmt(mnl)}^\\circ}',
          ],
          isRuleRecall: true,
        ),
        AnglesInCircleStep(
          stepNumber: 2,
          ruleUsed: 'Theorem 11: Angle at Centre = 2 × Angle at Circumference',
          title: 'Step 2: Double **\$M\\hat{N}L = ${fmt(mnl)}^\\circ\$** → **\$M\\hat{O}L = ${fmt(mol)}^\\circ\$** ✓!',
          description:
          '• By **Theorem 11**, the angle at centre **O** is twice the circumference angle **\$M\\hat{N}L\$**:',
          mathLinesLaTeX: [
            'M\\hat{O}L = 2 \\times M\\hat{N}L = 2 \\times ${fmt(mnl)}^\\circ = \\mathbf{${fmt(mol)}^\\circ}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Dual Radii Triangles: } N\\hat{M}O = ${fmt(numA)}^\\circ, \\; N\\hat{L}O = ${fmt(numB)}^\\circ \\implies M\\hat{O}L = \\mathbf{${fmt(mol)}^\\circ}';

      return AnglesInCircleResult(
        toolMode: 1,
        ruleRecallTitle: 'Join Radius ON to Split M^NL into Two Isosceles Radii Triangles!',
        ruleRecallBody:
        'Joining **O** to **N** creates two isosceles triangles (**\$|OM| = |ON| = |OL|\$**), so **\$M\\hat{N}L = ${fmt(numA)}^\\circ + ${fmt(numB)}^\\circ\$** and **\$M\\hat{O}L = 2(M\\hat{N}L)\$**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Circumference Angle (M^NL)': '\\mathbf{${fmt(mnl)}^\\circ}',
          'Obtuse Central Angle (MÔL)': '\\mathbf{${fmt(mol)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; M\\hat{N}L = \\mathbf{${fmt(mnl)}^\\circ}, \\quad M\\hat{O}L = \\mathbf{${fmt(mol)}^\\circ}',
        ]),
        steps: steps,
        canvasData: AnglesInCircleCanvasData(
          totalSteps: steps.length,
          visualKind: AnglesInCircleVisualKind.isoscelesRadiiTriangleBoard,
          centralAngleDeg: mol,
          circumferenceAngleDeg: mnl,
          leftVertexLabel: 'M',
          rightVertexLabel: 'L',
          topVertexLabel: 'N',
          centralAngleLabel: '${fmt(mol)}°',
          topAngleLabel: '${fmt(mnl)}°',
          leftAngleLabel: '${fmt(numA)}°',
          rightAngleLabel: '${fmt(numB)}°',
          showRadiiTicks: true,
          showDualRadiiTriangles: true,
          radiiHighlightSteps: const [1],
          centralAngleHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'M\\hat{N}L = ${fmt(numA)}^\\circ + ${fmt(numB)}^\\circ = ${fmt(mnl)}^\\circ \\implies M\\hat{O}L = 2(${fmt(mnl)}^\\circ) = ${fmt(mol)}^\\circ',
          card1Title: 'Given Angles',
          card1LaTeX: '${fmt(numA)}^\\circ, \\; ${fmt(numB)}^\\circ',
          card2Title: 'Circ. M^NL',
          card2LaTeX: '\\mathbf{${fmt(mnl)}^\\circ}',
          card3Title: 'Central MÔL',
          card3LaTeX: '\\mathbf{${fmt(mol)}^\\circ}',
          bottomSummaryLaTeX:
          'M\\hat{O}L = 2(${fmt(numA)}^\\circ + ${fmt(numB)}^\\circ) = \\mathbf{${fmt(mol)}^\\circ}',
        ),
      );
    }

    // Symbolic Mode (Ex. 2b Q5: N^MO = a, N^LO = b -> MÔL = 2(a + b))
    final String symA = rawA.replaceAll('°', '');
    final String symB = rawB.replaceAll('°', '');

    final given = <String>[
      'Circle MNL with centre O (radii |OM| = |ON| = |OL| = r)',
      'N^MO = $symA and N^LO = $symB',
    ];

    final steps = <AnglesInCircleStep>[
      AnglesInCircleStep(
        stepNumber: 1,
        ruleUsed: 'Construction: Join Radius ON & Use Base Angles of Isosceles △s',
        title: 'Step 1: Join **ON** → **\$M\\hat{N}O = $symA\$** and **\$L\\hat{N}O = $symB\$**, so **\$M\\hat{N}L = $symA + $symB\$**!',
        description:
        '• Join radius **ON**. Since **\$|OM| = |ON| = |OL|\$** *(radii)*, both **\$\\triangle MNO\$** and **\$\\triangle LNO\$** are isosceles:\n'
            '  – **\$M\\hat{N}O = N\\hat{M}O = $symA\$** *(base angles of isosceles **\$\\triangle MNO\$**)*\n'
            '  – **\$L\\hat{N}O = N\\hat{L}O = $symB\$** *(base angles of isosceles **\$\\triangle LNO\$**)*',
        mathLinesLaTeX: [
          'M\\hat{N}O = N\\hat{M}O = $symA \\quad (\\text{radii } |OM| = |ON|)',
          'L\\hat{N}O = N\\hat{L}O = $symB \\quad (\\text{radii } |OL| = |ON|)',
          '\\therefore \\; M\\hat{N}L = M\\hat{N}O + L\\hat{N}O = \\mathbf{$symA + $symB}',
        ],
        isRuleRecall: true,
      ),
      AnglesInCircleStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 11: Angle at Centre = 2 × Angle at Circumference',
        title: 'Step 2: Multiply **\$M\\hat{N}L\$** by 2 → **\$M\\hat{O}L = 2($symA + $symB)\$** ✓!',
        description:
        '• By **Theorem 11**, the obtuse angle **\$M\\hat{O}L\$** at centre **O** is twice the circumference angle **\$M\\hat{N}L\$**:',
        mathLinesLaTeX: [
          'M\\hat{O}L = 2 \\times M\\hat{N}L \\quad (\\text{angle at centre} = 2 \\times \\text{angle at circumference})',
          'M\\hat{O}L = \\mathbf{2($symA + $symB)} \\quad (\\text{or } 2$symA + 2$symB)',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{WAEC Symbolic Radii: } N\\hat{M}O = $symA, \\; N\\hat{L}O = $symB \\implies M\\hat{O}L = \\mathbf{2($symA + $symB)}';

    return AnglesInCircleResult(
      toolMode: 1,
      ruleRecallTitle: 'WAEC Classic Proof: Join Radius ON to Express MÔL in Terms of a and b!',
      ruleRecallBody:
      'Drawing radius **ON** splits **\$M\\hat{N}L\$** into **\$$symA + $symB\$** using two isosceles radii triangles, and **Theorem 11** doubles it to **\$2($symA + $symB)\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Circumference Angle (M^NL)': '$symA + $symB',
        'Obtuse Central Angle (MÔL)': '\\mathbf{2($symA + $symB)}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; M\\hat{O}L = \\mathbf{2($symA + $symB)}',
      ]),
      steps: steps,
      canvasData: AnglesInCircleCanvasData(
        totalSteps: steps.length,
        visualKind: AnglesInCircleVisualKind.isoscelesRadiiTriangleBoard,
        centralAngleDeg: 130,
        circumferenceAngleDeg: 65,
        leftVertexLabel: 'M',
        rightVertexLabel: 'L',
        topVertexLabel: 'N',
        centralAngleLabel: '2($symA+$symB)',
        topAngleLabel: '$symA+$symB',
        leftAngleLabel: symA,
        rightAngleLabel: symB,
        showRadiiTicks: true,
        showDualRadiiTriangles: true,
        radiiHighlightSteps: const [1],
        centralAngleHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'M\\hat{N}L = $symA + $symB \\implies M\\hat{O}L = \\mathbf{2($symA + $symB)}',
        card1Title: 'Given Angles',
        card1LaTeX: '$symA, \\; $symB',
        card2Title: 'Circ. M^NL',
        card2LaTeX: '$symA + $symB',
        card3Title: 'Central MÔL',
        card3LaTeX: '\\mathbf{2($symA + $symB)}',
        bottomSummaryLaTeX:
        '\\therefore \\; M\\hat{O}L = \\mathbf{2($symA + $symB)}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: ANGLES IN THE SAME SEGMENT (THEOREM 12 & BOW-TIE CHORDS)
  // ===========================================================================

  static AnglesInCircleResult _solveSameSegment({
    required int variant, // 0 = direct same-segment + centre, 1 = bow-tie intersecting chords
    required String p1Raw,
    required String p2Raw,
  }) {
    if (variant == 0) {
      // e.g. Ex. 2b Q1e: Given A^PB = 32° -> w = A^QB = 32°, central v = AÔB = 64°
      final double angleP = _parseAngle(
        p1Raw,
        'Angle at Circumference (A^PB)',
        minExclusive: 0.0,
        maxExclusive: 90.0,
      );
      final double central = 2.0 * angleP;

      final given = <String>[
        'Circle APQB with centre O',
        'Angle subtended by chord AB at circumference: A^PB = ${fmt(angleP)}°',
      ];

      final steps = <AnglesInCircleStep>[
        AnglesInCircleStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 12: Angles in the Same Segment Are Equal',
          title: 'Step 1: Equate Same-Segment Angle **\$A\\hat{Q}B = A\\hat{P}B = ${fmt(angleP)}^\\circ\$**!',
          description:
          '• Both **\$A\\hat{P}B\$** and **\$A\\hat{Q}B\$** are subtended by the same chord/arc **AB** in the same segment.\n'
              '• By **Theorem 12**, angles in the same segment of a circle are equal:',
          mathLinesLaTeX: [
            'A\\hat{Q}B = A\\hat{P}B \\quad (\\text{angles in the same segment are equal})',
            'A\\hat{Q}B = \\mathbf{${fmt(angleP)}^\\circ}',
          ],
          isRuleRecall: true,
        ),
        AnglesInCircleStep(
          stepNumber: 2,
          ruleUsed: 'Theorem 11: Angle at Centre = 2 × Angle at Circumference',
          title: 'Step 2: Multiply **${fmt(angleP)}°** by 2 → Central Angle **\$A\\hat{O}B = ${fmt(central)}^\\circ\$** ✓!',
          description:
          '• Arc **AB** subtends **\$A\\hat{O}B\$** at centre **O** and **\$A\\hat{P}B = ${fmt(angleP)}^\\circ\$** at the circumference:',
          mathLinesLaTeX: [
            'A\\hat{O}B = 2 \\times A\\hat{P}B \\quad (\\text{angle at centre} = 2 \\times \\text{angle at circumference})',
            'A\\hat{O}B = 2 \\times ${fmt(angleP)}^\\circ = \\mathbf{${fmt(central)}^\\circ}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Same Segment \\& Centre: } A\\hat{P}B = ${fmt(angleP)}^\\circ \\implies A\\hat{Q}B = \\mathbf{${fmt(angleP)}^\\circ}, \\; A\\hat{O}B = \\mathbf{${fmt(central)}^\\circ}';

      return AnglesInCircleResult(
        toolMode: 2,
        ruleRecallTitle: 'Theorem 12: Angles in the Same Segment of a Circle Are Equal!',
        ruleRecallBody:
        'Whenever two circumference angles stand on the **same chord or arc** in the same segment, they are **equal** (**\$A\\hat{P}B = A\\hat{Q}B\$**), and the central angle on that arc is **twice** either of them!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Same-Segment Angle (A^QB)': '\\mathbf{${fmt(angleP)}^\\circ}',
          'Central Angle (AÔB)': '\\mathbf{${fmt(central)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; A\\hat{Q}B = \\mathbf{${fmt(angleP)}^\\circ}, \\quad A\\hat{O}B = \\mathbf{${fmt(central)}^\\circ}',
        ]),
        steps: steps,
        canvasData: AnglesInCircleCanvasData(
          totalSteps: steps.length,
          visualKind: AnglesInCircleVisualKind.sameSegmentBowTieBoard,
          centralAngleDeg: central,
          circumferenceAngleDeg: angleP,
          secondSegmentAngleDeg: angleP,
          topAngleLabel: '${fmt(angleP)}°',
          bottomAngleLabel: '${fmt(angleP)}°',
          centralAngleLabel: '${fmt(central)}°',
          showSameSegmentSecondVertex: true,
          sameSegmentHighlightSteps: const [1],
          centralAngleHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'A\\hat{Q}B = A\\hat{P}B = ${fmt(angleP)}^\\circ \\quad | \\quad A\\hat{O}B = 2(${fmt(angleP)}^\\circ) = ${fmt(central)}^\\circ',
          card1Title: 'Given A^PB',
          card1LaTeX: '${fmt(angleP)}^\\circ',
          card2Title: 'Same Seg. A^QB',
          card2LaTeX: '\\mathbf{${fmt(angleP)}^\\circ}',
          card3Title: 'Central AÔB',
          card3LaTeX: '\\mathbf{${fmt(central)}^\\circ}',
          bottomSummaryLaTeX:
          'A\\hat{Q}B = \\mathbf{${fmt(angleP)}^\\circ} \\quad | \\quad A\\hat{O}B = \\mathbf{${fmt(central)}^\\circ}',
        ),
      );
    }

    // variant == 1: Bow-Tie Intersecting Chords AC & BD meeting at X (Ex. 2c Q1: 40° & 32°)
    final double angA = _parseAngle(
      p1Raw,
      'First Circumference Angle (BÂD)',
      minExclusive: 0.0,
      maxExclusive: 179.0,
    );
    final double angD = _parseAngle(
      p2Raw,
      'Second Circumference Angle (A^DC)',
      minExclusive: 0.0,
      maxExclusive: 180.0 - angA,
    );

    final double angC = angA; // B^CD = B^AD (subtended by arc BD)
    final double angB = angD; // A^BC = A^DC (subtended by arc AC)
    final double axd = 180.0 - angA - angD;
    final double axb = 180.0 - axd; // = angA + angD

    final given = <String>[
      'Cyclic bow-tie chords AC and BD intersecting at point X',
      'BÂD = ${fmt(angA)}° and A^DC = ${fmt(angD)}°',
    ];

    final steps = <AnglesInCircleStep>[
      AnglesInCircleStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 12: Angles Subtended by Same Arc BD Are Equal',
        title: 'Step 1: Equate **\$B\\hat{C}D = B\\hat{A}D = ${fmt(angC)}^\\circ\$** (Same Arc BD)!',
        description:
        '• Both **\$B\\hat{A}D\$** and **\$B\\hat{C}D\$** stand on the same chord/arc **BD** in the same segment:',
        mathLinesLaTeX: [
          'B\\hat{C}D = B\\hat{A}D = \\mathbf{${fmt(angC)}^\\circ} \\quad (\\text{angles in the same segment on arc } BD)',
        ],
        isRuleRecall: true,
      ),
      AnglesInCircleStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 12: Angles Subtended by Same Arc AC Are Equal',
        title: 'Step 2: Equate **\$A\\hat{B}C = A\\hat{D}C = ${fmt(angB)}^\\circ\$** (Same Arc AC)!',
        description:
        '• Both **\$A\\hat{D}C\$** and **\$A\\hat{B}C\$** stand on the same chord/arc **AC** in the same segment:',
        mathLinesLaTeX: [
          'A\\hat{B}C = A\\hat{D}C = \\mathbf{${fmt(angB)}^\\circ} \\quad (\\text{angles in the same segment on arc } AC)',
        ],
      ),
      AnglesInCircleStep(
        stepNumber: 3,
        ruleUsed: 'Triangle Angle Sum = 180° & Straight Line Angles = 180°',
        title: 'Step 3: Solve Intersection Angles **\$A\\hat{X}D = ${fmt(axd)}^\\circ\$** and **\$A\\hat{X}B = ${fmt(axb)}^\\circ\$** ✓!',
        description:
        '• In **\$\\triangle AXD\$**, the interior angles sum to **\$180^\\circ\$**; along straight chord **BD**, **\$A\\hat{X}B + A\\hat{X}D = 180^\\circ\$**:',
        mathLinesLaTeX: [
          'A\\hat{X}D = 180^\\circ - ${fmt(angA)}^\\circ - ${fmt(angD)}^\\circ = \\mathbf{${fmt(axd)}^\\circ} \\quad (\\text{angle sum of } \\triangle AXD)',
          'A\\hat{X}B = 180^\\circ - ${fmt(axd)}^\\circ = \\mathbf{${fmt(axb)}^\\circ} \\quad (\\text{angles on straight line } BD)',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Bow-Tie Chords: } B\\hat{A}D = ${fmt(angA)}^\\circ, \\; A\\hat{D}C = ${fmt(angD)}^\\circ \\implies B\\hat{C}D = \\mathbf{${fmt(angC)}^\\circ}, \\; A\\hat{B}C = \\mathbf{${fmt(angB)}^\\circ}';

    return AnglesInCircleResult(
      toolMode: 2,
      ruleRecallTitle: 'Bow-Tie Chords Rule: Opposite Corners on the Same Arc Are Equal!',
      ruleRecallBody:
      'When two chords **AC** and **BD** cross inside a circle, **\$B\\hat{A}D = B\\hat{C}D\$** *(arc BD)* and **\$A\\hat{D}C = A\\hat{B}C\$** *(arc AC)*!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'BĈD (on arc BD)': '\\mathbf{${fmt(angC)}^\\circ}',
        'A^BC (on arc AC)': '\\mathbf{${fmt(angB)}^\\circ}',
        'Intersection A^XD': '\\mathbf{${fmt(axd)}^\\circ}',
        'Exterior A^XB': '\\mathbf{${fmt(axb)}^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; B\\hat{C}D = \\mathbf{${fmt(angC)}^\\circ}, \\quad A\\hat{B}C = \\mathbf{${fmt(angB)}^\\circ}, \\quad A\\hat{X}D = \\mathbf{${fmt(axd)}^\\circ}',
      ]),
      steps: steps,
      canvasData: AnglesInCircleCanvasData(
        totalSteps: steps.length,
        visualKind: AnglesInCircleVisualKind.sameSegmentBowTieBoard,
        circumferenceAngleDeg: angA,
        secondSegmentAngleDeg: angD,
        leftVertexLabel: 'A',
        rightVertexLabel: 'B',
        topVertexLabel: 'D',
        bottomVertexLabel: 'C',
        leftAngleLabel: '${fmt(angA)}°',
        topAngleLabel: '${fmt(angD)}°',
        rightAngleLabel: '${fmt(angB)}°',
        bottomAngleLabel: '${fmt(angC)}°',
        showSameSegmentSecondVertex: false,
        sameSegmentHighlightSteps: const [1, 2],
        circAngleHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'B\\hat{C}D = ${fmt(angC)}^\\circ, \\quad A\\hat{B}C = ${fmt(angB)}^\\circ, \\quad A\\hat{X}D = ${fmt(axd)}^\\circ',
        card1Title: 'BĈD (Arc BD)',
        card1LaTeX: '\\mathbf{${fmt(angC)}^\\circ}',
        card2Title: 'A^BC (Arc AC)',
        card2LaTeX: '\\mathbf{${fmt(angB)}^\\circ}',
        card3Title: 'Angle A^XD',
        card3LaTeX: '\\mathbf{${fmt(axd)}^\\circ}',
        bottomSummaryLaTeX:
        'B\\hat{C}D = \\mathbf{${fmt(angC)}^\\circ} \\quad | \\quad A\\hat{B}C = \\mathbf{${fmt(angB)}^\\circ} \\quad | \\quad A\\hat{X}D = \\mathbf{${fmt(axd)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: ANGLE IN A SEMICIRCLE = 90° (THEOREM 13 & WORKED EXAMPLE 4)
  // ===========================================================================

  static AnglesInCircleResult _solveSemicircle({
    required int variant, // 0 = Example 4 angle deduction, 1 = diameter & chords Pythagoras
    required String p1Raw,
    required String p2Raw,
  }) {
    if (variant == 0) {
      // Worked Example 4 (p. 30, Fig. 2.19): Diameter PQ, P^QM = 63° -> P^MQ = 90° -> Q^PM = 27° -> Q^NM = 27°
      final double angleQ = _parseAngle(
        p1Raw,
        'Acute Angle at Diameter End (P^QM)',
        minExclusive: 0.0,
        maxExclusive: 90.0,
      );
      final double angleP = 180.0 - 90.0 - angleQ;

      final given = <String>[
        'Circle PMQN with centre O and diameter PQ',
        'Acute angle at diameter endpoint: P^QM = ${fmt(angleQ)}°',
      ];

      final steps = <AnglesInCircleStep>[
        AnglesInCircleStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 13: The Angle in a Semicircle Is a Right Angle (90°)',
          title: 'Step 1: Identify **\$P\\hat{M}Q = 90^\\circ\$** (Subtended by Diameter PQ)!',
          description:
          '• Because **\$\\overline{PQ}\$** passes through centre **O**, **PQ** is a **diameter** dividing the circle into two semicircles.\n'
              '• By **Theorem 13**, the angle subtended by diameter **PQ** at point **M** on the circumference is a right angle:',
          mathLinesLaTeX: [
            'P\\hat{M}Q = \\mathbf{90^\\circ} \\quad (\\text{angle in a semicircle})',
          ],
          isRuleRecall: true,
        ),
        AnglesInCircleStep(
          stepNumber: 2,
          ruleUsed: 'Angle Sum of a Triangle = 180°',
          title: 'Step 2: Subtract **90°** and **${fmt(angleQ)}°** from **180°** → **\$Q\\hat{P}M = ${fmt(angleP)}^\\circ\$**!',
          description:
          '• In right-angled **\$\\triangle QPM\$**, the three interior angles sum to **\$180^\\circ\$**:',
          mathLinesLaTeX: [
            'Q\\hat{P}M + P\\hat{M}Q + P\\hat{Q}M = 180^\\circ \\quad (\\text{angle sum of } \\triangle QPM)',
            'Q\\hat{P}M = 180^\\circ - 90^\\circ - ${fmt(angleQ)}^\\circ',
            'Q\\hat{P}M = 90^\\circ - ${fmt(angleQ)}^\\circ = \\mathbf{${fmt(angleP)}^\\circ}',
          ],
        ),
        AnglesInCircleStep(
          stepNumber: 3,
          ruleUsed: 'Theorem 12: Angles in the Same Segment Are Equal',
          title: 'Step 3: Equate Same-Segment Angle **\$Q\\hat{N}M = Q\\hat{P}M = ${fmt(angleP)}^\\circ\$** ✓!',
          description:
          '• Both **\$Q\\hat{N}M\$** and **\$Q\\hat{P}M\$** are subtended by the same chord/arc **QM** in the same segment:',
          mathLinesLaTeX: [
            'Q\\hat{N}M = Q\\hat{P}M \\quad (\\text{angles in the same segment as } Q\\hat{P}M)',
            'Q\\hat{N}M = \\mathbf{${fmt(angleP)}^\\circ}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Angle in Semicircle: } \\text{Diameter } PQ, \\; P\\hat{Q}M = ${fmt(angleQ)}^\\circ \\implies P\\hat{M}Q = 90^\\circ, \\; Q\\hat{P}M = Q\\hat{N}M = \\mathbf{${fmt(angleP)}^\\circ}';

      return AnglesInCircleResult(
        toolMode: 3,
        ruleRecallTitle: 'Theorem 13: Any Angle Subtended by a Diameter at the Circumference = 90°!',
        ruleRecallBody:
        'Whenever a chord passes through centre **O** (a **diameter**), the triangle formed with any circumference point **M** is a **right-angled triangle** (**\$P\\hat{M}Q = 90^\\circ\$**), so the two acute angles add up to **\$90^\\circ\$**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Semicircle Angle (P^MQ)': '\\mathbf{90^\\circ}',
          'Acute Angle (Q^PM)': '\\mathbf{${fmt(angleP)}^\\circ}',
          'Same-Segment Angle (Q^NM)': '\\mathbf{${fmt(angleP)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; P\\hat{M}Q = \\mathbf{90^\\circ}, \\quad Q\\hat{P}M = \\mathbf{${fmt(angleP)}^\\circ}, \\quad Q\\hat{N}M = \\mathbf{${fmt(angleP)}^\\circ}',
        ]),
        steps: steps,
        canvasData: AnglesInCircleCanvasData(
          totalSteps: steps.length,
          visualKind: AnglesInCircleVisualKind.semicircleRightAngleBoard,
          circumferenceAngleDeg: angleQ,
          secondSegmentAngleDeg: angleP,
          leftVertexLabel: 'P',
          rightVertexLabel: 'Q',
          topVertexLabel: 'M',
          bottomVertexLabel: 'N',
          leftAngleLabel: '${fmt(angleP)}°',
          rightAngleLabel: '${fmt(angleQ)}°',
          bottomAngleLabel: '${fmt(angleP)}°',
          showSemicircleRightAngle: true,
          showBottomVertex: true,
          centralAngleHighlightSteps: const [1],
          circAngleHighlightSteps: const [2],
          sameSegmentHighlightSteps: const [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'P\\hat{M}Q = 90^\\circ \\implies Q\\hat{P}M = 90^\\circ - ${fmt(angleQ)}^\\circ = ${fmt(angleP)}^\\circ \\implies Q\\hat{N}M = ${fmt(angleP)}^\\circ',
          card1Title: 'Semicircle P^MQ',
          card1LaTeX: '\\mathbf{90^\\circ}',
          card2Title: 'Angle Q^PM',
          card2LaTeX: '\\mathbf{${fmt(angleP)}^\\circ}',
          card3Title: 'Same Seg. Q^NM',
          card3LaTeX: '\\mathbf{${fmt(angleP)}^\\circ}',
          bottomSummaryLaTeX:
          'P\\hat{M}Q = \\mathbf{90^\\circ} \\quad | \\quad Q\\hat{P}M = Q\\hat{N}M = \\mathbf{${fmt(angleP)}^\\circ}',
        ),
      );
    }

    // variant == 1: Diameter d & Known Chord a -> Find Second Chord b & Radius r
    final double d = _parsePositive(p1Raw, 'Diameter |AB| (cm)');
    final double a = _parsePositive(p2Raw, 'Known Chord |AX| (cm)');
    if (a >= d - _eps) {
      throw FormatException(
        'Chord |AX| (${fmt(a)} cm) must be strictly shorter than the diameter |AB| (${fmt(d)} cm).',
      );
    }
    final double bSq = d * d - a * a;
    final double b = math.sqrt(bSq);
    final double r = d / 2.0;

    final given = <String>[
      'Circle AXB with centre O and diameter |AB| = ${fmt(d)} cm',
      'Chord |AX| = ${fmt(a)} cm',
    ];

    final steps = <AnglesInCircleStep>[
      AnglesInCircleStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 13: Angle in a Semicircle = 90°',
        title: 'Step 1: Establish **\$A\\hat{X}B = 90^\\circ\$** so **\$\\triangle AXB\$** Is Right-Angled at **X**!',
        description:
        '• Since **AB** is a diameter through centre **O**, **\$A\\hat{X}B = 90^\\circ\$** *(angle in a semicircle)*, making hypotenuse **\$|AB| = ${fmt(d)}\\text{ cm}\$**.',
        mathLinesLaTeX: [
          'A\\hat{X}B = 90^\\circ \\quad (\\text{angle in a semicircle})',
          '\\text{Radius } r = \\frac{|AB|}{2} = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}\\text{ cm}}',
        ],
        isRuleRecall: true,
      ),
      AnglesInCircleStep(
        stepNumber: 2,
        ruleUsed: 'Pythagoras’ Theorem in Right-Angled △AXB',
        title: 'Step 2: Solve for Second Chord **\$|BX| = \\sqrt{${fmt(bSq)}} = ${fmt(b)}\\text{ cm}\$** ✓!',
        description:
        '• Apply Pythagoras’ theorem in right-angled **\$\\triangle AXB\$**:',
        mathLinesLaTeX: [
          '|AB|^2 = |AX|^2 + |BX|^2 \\quad (\\text{Pythagoras\' Theorem})',
          '${fmt(d)}^2 = ${fmt(a)}^2 + |BX|^2',
          '|BX|^2 = ${fmt(d * d)} - ${fmt(a * a)} = ${fmt(bSq)}',
          '|BX| = \\sqrt{${fmt(bSq)}} = \\mathbf{${fmt(b)}\\text{ cm}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Semicircle Right Triangle: } |AB| = ${fmt(d)}\\text{ cm}, \\; |AX| = ${fmt(a)}\\text{ cm} \\implies |BX| = \\mathbf{${fmt(b)}\\text{ cm}}';

    return AnglesInCircleResult(
      toolMode: 3,
      ruleRecallTitle: 'Diameter Hypotenuse: Angle in a Semicircle Gives a 90° Right Triangle!',
      ruleRecallBody:
      'Because **\$A\\hat{X}B = 90^\\circ\$**, the diameter **AB** is the hypotenuse of right-angled **\$\\triangle AXB\$** (**\$|AB|^2 = |AX|^2 + |BX|^2\$**)!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Semicircle Angle (A^XB)': '\\mathbf{90^\\circ}',
        'Second Chord (|BX|)': '\\mathbf{${fmt(b)}\\text{ cm}}',
        'Circle Radius (r)': '\\mathbf{${fmt(r)}\\text{ cm}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; |BX| = \\mathbf{${fmt(b)}\\text{ cm}}, \\quad r = \\mathbf{${fmt(r)}\\text{ cm}}',
      ]),
      steps: steps,
      canvasData: AnglesInCircleCanvasData(
        totalSteps: steps.length,
        visualKind: AnglesInCircleVisualKind.semicircleRightAngleBoard,
        leftVertexLabel: 'A',
        rightVertexLabel: 'B',
        topVertexLabel: 'X',
        leftAngleLabel: '${fmt(a)} cm',
        rightAngleLabel: '${fmt(b)} cm',
        showSemicircleRightAngle: true,
        showBottomVertex: false,
        centralAngleHighlightSteps: const [1],
        circAngleHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'A\\hat{X}B = 90^\\circ \\implies |BX| = \\sqrt{${fmt(d)}^2 - ${fmt(a)}^2} = \\mathbf{${fmt(b)}\\text{ cm}}',
        card1Title: 'Diameter |AB|',
        card1LaTeX: '${fmt(d)}\\text{ cm}',
        card2Title: 'Second Chord |BX|',
        card2LaTeX: '\\mathbf{${fmt(b)}\\text{ cm}}',
        card3Title: 'Radius r',
        card3LaTeX: '\\mathbf{${fmt(r)}\\text{ cm}}',
        bottomSummaryLaTeX:
        '|BX| = \\mathbf{${fmt(b)}\\text{ cm}} \\quad | \\quad r = \\mathbf{${fmt(r)}\\text{ cm}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: ALGEBRAIC CIRCLE ANGLE EQUATIONS (SOLVE FOR x)
  // ===========================================================================

  static AnglesInCircleResult _solveAlgebraicCircleAngle({
    required int variant, // 0 = central = 2 * circ, 1 = same segment equal
    required String expr1Raw,
    required String expr2Raw,
  }) {
    if (variant == 0) {
      // Central angle = (a1*x + b1)°, Circumference angle = (a2*x + b2)°
      final eCentre = _parseLinearExpr(expr1Raw, 'Central Angle AÔB');
      final eCirc = _parseLinearExpr(expr2Raw, 'Circumference Angle A^PB');

      // Equation: a1*x + b1 = 2*(a2*x + b2) = 2*a2*x + 2*b2
      final double rhsA = 2.0 * eCirc.a;
      final double rhsB = 2.0 * eCirc.b;
      final double netA = eCentre.a - rhsA;
      final double netB = rhsB - eCentre.b;

      if (netA.abs() < _eps) {
        throw const FormatException(
          'The variable x cancels out! Please enter two expressions with different coefficients of x.',
        );
      }

      final double xVal = netB / netA;
      final double centreDeg = eCentre.a * xVal + eCentre.b;
      final double circDeg = eCirc.a * xVal + eCirc.b;

      if (circDeg <= 0 || centreDeg <= 0 || centreDeg >= 360) {
        throw FormatException(
          'These expressions give x = ${fmt(xVal)}, producing non-geometric angles (AÔB = ${fmt(centreDeg)}°, A^PB = ${fmt(circDeg)}°). Please adjust the coefficients.',
        );
      }

      final given = <String>[
        'Circle APB with centre O',
        'Angle at centre: AÔB = (${eCentre.cleanTex})°',
        'Angle at circumference: A^PB = (${eCirc.cleanTex})°',
      ];

      final steps = <AnglesInCircleStep>[
        AnglesInCircleStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 11: Angle at Centre = 2 × Angle at Circumference',
          title: 'Step 1: Set Up **\$${eCentre.cleanTex} = 2(${eCirc.cleanTex})\$** and Expand Brackets!',
          description:
          '• By **Theorem 11**, the central angle **\$A\\hat{O}B\$** equals twice the circumference angle **\$A\\hat{P}B\$**:',
          mathLinesLaTeX: [
            'A\\hat{O}B = 2 \\times A\\hat{P}B \\quad (\\text{angle at centre} = 2 \\times \\text{angle at circumference})',
            '${eCentre.cleanTex} = 2(${eCirc.cleanTex})',
            '${eCentre.cleanTex} = ${fmt(rhsA)}x ${rhsB >= 0 ? "+ ${fmt(rhsB)}" : "- ${fmt(rhsB.abs())}"}',
          ],
          isRuleRecall: true,
        ),
        AnglesInCircleStep(
          stepNumber: 2,
          ruleUsed: 'Collect Like Terms & Solve Linear Equation for x',
          title: 'Step 2: Collect **x** Terms and Constants → **\$x = ${fmt(xVal)}\$**!',
          description:
          '• Group all **x** terms on one side and constant numbers on the other side, then divide by **${fmt(netA)}**:',
          mathLinesLaTeX: [
            '(${fmt(eCentre.a)} - ${fmt(rhsA)})x = ${fmt(rhsB)} - (${fmt(eCentre.b)})',
            '${fmt(netA)}x = ${fmt(netB)}',
            'x = \\frac{${fmt(netB)}}{${fmt(netA)}} = \\mathbf{${fmt(xVal)}}',
          ],
        ),
        AnglesInCircleStep(
          stepNumber: 3,
          ruleUsed: 'Substitute x Back to Evaluate Both Angles',
          title: 'Step 3: Substitute **\$x = ${fmt(xVal)}\$** → **\$A\\hat{P}B = ${fmt(circDeg)}^\\circ\$**, **\$A\\hat{O}B = ${fmt(centreDeg)}^\\circ\$** ✓!',
          description:
          '• Substitute **\$x = ${fmt(xVal)}\$** into both original expressions and verify **\$A\\hat{O}B = 2 \\times A\\hat{P}B\$**:',
          mathLinesLaTeX: [
            'A\\hat{P}B = ${eCirc.cleanTex} = ${fmt(eCirc.a)}(${fmt(xVal)}) + (${fmt(eCirc.b)}) = \\mathbf{${fmt(circDeg)}^\\circ}',
            'A\\hat{O}B = ${eCentre.cleanTex} = ${fmt(eCentre.a)}(${fmt(xVal)}) + (${fmt(eCentre.b)}) = \\mathbf{${fmt(centreDeg)}^\\circ}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Algebraic Circle Angles: } ${eCentre.cleanTex} = 2(${eCirc.cleanTex}) \\implies x = \\mathbf{${fmt(xVal)}}';

      return AnglesInCircleResult(
        toolMode: 4,
        ruleRecallTitle: 'Algebraic Circle Geometry: Always Double the Circumference Expression!',
        ruleRecallBody:
        'A common exam mistake is setting the two expressions equal—remember **\$\\text{Central Angle} = 2 \\times (\\text{Circumference Angle})\$**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Value of x': '\\mathbf{${fmt(xVal)}}',
          'Circumference Angle (A^PB)': '\\mathbf{${fmt(circDeg)}^\\circ}',
          'Central Angle (AÔB)': '\\mathbf{${fmt(centreDeg)}^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; x = \\mathbf{${fmt(xVal)}}, \\quad A\\hat{P}B = \\mathbf{${fmt(circDeg)}^\\circ}, \\quad A\\hat{O}B = \\mathbf{${fmt(centreDeg)}^\\circ}',
        ]),
        steps: steps,
        canvasData: AnglesInCircleCanvasData(
          totalSteps: steps.length,
          visualKind: AnglesInCircleVisualKind.centreAndCircumferenceBoard,
          centralAngleDeg: centreDeg.clamp(10.0, 170.0),
          circumferenceAngleDeg: circDeg.clamp(5.0, 85.0),
          centralAngleLabel: '${fmt(centreDeg)}°',
          topAngleLabel: '${fmt(circDeg)}°',
          centralAngleHighlightSteps: const [1, 3],
          circAngleHighlightSteps: const [2, 3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'x = \\mathbf{${fmt(xVal)}} \\implies A\\hat{P}B = \\mathbf{${fmt(circDeg)}^\\circ}, \\; A\\hat{O}B = \\mathbf{${fmt(centreDeg)}^\\circ}',
          card1Title: 'Solved x',
          card1LaTeX: '\\mathbf{${fmt(xVal)}}',
          card2Title: 'Circ. A^PB',
          card2LaTeX: '\\mathbf{${fmt(circDeg)}^\\circ}',
          card3Title: 'Central AÔB',
          card3LaTeX: '\\mathbf{${fmt(centreDeg)}^\\circ}',
          bottomSummaryLaTeX:
          'x = \\mathbf{${fmt(xVal)}} \\quad | \\quad A\\hat{P}B = \\mathbf{${fmt(circDeg)}^\\circ} \\quad | \\quad A\\hat{O}B = \\mathbf{${fmt(centreDeg)}^\\circ}',
        ),
      );
    }

    // variant == 1: Angles in the same segment equal: A^PB = A^QB
    final e1 = _parseLinearExpr(expr1Raw, 'First Angle A^PB');
    final e2 = _parseLinearExpr(expr2Raw, 'Second Angle A^QB');
    final double netA = e1.a - e2.a;
    final double netB = e2.b - e1.b;

    if (netA.abs() < _eps) {
      throw const FormatException(
        'The variable x cancels out! Please enter two expressions with different coefficients of x.',
      );
    }

    final double xVal = netB / netA;
    final double angleDeg = e1.a * xVal + e1.b;
    final double centralDeg = 2.0 * angleDeg;

    if (angleDeg <= 0 || angleDeg >= 180) {
      throw FormatException(
        'These expressions give x = ${fmt(xVal)}, producing an invalid angle of ${fmt(angleDeg)}°. Please check your expressions.',
      );
    }

    final given = <String>[
      'Circle APQB with centre O',
      'Angles subtended by chord AB in the same segment: A^PB = (${e1.cleanTex})° and A^QB = (${e2.cleanTex})°',
    ];

    final steps = <AnglesInCircleStep>[
      AnglesInCircleStep(
        stepNumber: 1,
        ruleUsed: 'Theorem 12: Angles in the Same Segment Are Equal',
        title: 'Step 1: Equate **\$${e1.cleanTex} = ${e2.cleanTex}\$** and Solve for **\$x = ${fmt(xVal)}\$**!',
        description:
        '• Because **\$A\\hat{P}B\$** and **\$A\\hat{Q}B\$** lie in the same segment subtended by arc **AB**, they are equal:',
        mathLinesLaTeX: [
          'A\\hat{P}B = A\\hat{Q}B \\quad (\\text{angles in the same segment are equal})',
          '${e1.cleanTex} = ${e2.cleanTex}',
          '${fmt(netA)}x = ${fmt(netB)} \\implies x = \\frac{${fmt(netB)}}{${fmt(netA)}} = \\mathbf{${fmt(xVal)}}',
        ],
        isRuleRecall: true,
      ),
      AnglesInCircleStep(
        stepNumber: 2,
        ruleUsed: 'Substitute x Back & Find Central Angle AÔB',
        title: 'Step 2: Evaluate **\$A\\hat{P}B = A\\hat{Q}B = ${fmt(angleDeg)}^\\circ\$** and **\$A\\hat{O}B = ${fmt(centralDeg)}^\\circ\$** ✓!',
        description:
        '• Substitute **\$x = ${fmt(xVal)}\$** back into the expressions and double for central angle **\$A\\hat{O}B\$**:',
        mathLinesLaTeX: [
          'A\\hat{P}B = A\\hat{Q}B = ${fmt(e1.a)}(${fmt(xVal)}) + (${fmt(e1.b)}) = \\mathbf{${fmt(angleDeg)}^\\circ}',
          'A\\hat{O}B = 2 \\times ${fmt(angleDeg)}^\\circ = \\mathbf{${fmt(centralDeg)}^\\circ}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Algebraic Same Segment: } ${e1.cleanTex} = ${e2.cleanTex} \\implies x = \\mathbf{${fmt(xVal)}}';

    return AnglesInCircleResult(
      toolMode: 4,
      ruleRecallTitle: 'Angles in the Same Segment Are Equal → Set Their Expressions Equal!',
      ruleRecallBody:
      'When two algebraic angle expressions stand on the **same chord/arc** in the same segment, set **\$\\text{Expr}_1 = \\text{Expr}_2\$** to solve for **x**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Value of x': '\\mathbf{${fmt(xVal)}}',
        'Circumference Angles': '\\mathbf{${fmt(angleDeg)}^\\circ}',
        'Central Angle (AÔB)': '\\mathbf{${fmt(centralDeg)}^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; x = \\mathbf{${fmt(xVal)}}, \\quad A\\hat{P}B = A\\hat{Q}B = \\mathbf{${fmt(angleDeg)}^\\circ}, \\quad A\\hat{O}B = \\mathbf{${fmt(centralDeg)}^\\circ}',
      ]),
      steps: steps,
      canvasData: AnglesInCircleCanvasData(
        totalSteps: steps.length,
        visualKind: AnglesInCircleVisualKind.sameSegmentBowTieBoard,
        centralAngleDeg: centralDeg.clamp(10.0, 170.0),
        circumferenceAngleDeg: angleDeg.clamp(5.0, 85.0),
        secondSegmentAngleDeg: angleDeg.clamp(5.0, 85.0),
        topAngleLabel: '${fmt(angleDeg)}°',
        bottomAngleLabel: '${fmt(angleDeg)}°',
        centralAngleLabel: '${fmt(centralDeg)}°',
        showSameSegmentSecondVertex: true,
        sameSegmentHighlightSteps: const [1],
        centralAngleHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'x = \\mathbf{${fmt(xVal)}} \\implies A\\hat{P}B = A\\hat{Q}B = \\mathbf{${fmt(angleDeg)}^\\circ}',
        card1Title: 'Solved x',
        card1LaTeX: '\\mathbf{${fmt(xVal)}}',
        card2Title: 'Same Segment',
        card2LaTeX: '\\mathbf{${fmt(angleDeg)}^\\circ}',
        card3Title: 'Central AÔB',
        card3LaTeX: '\\mathbf{${fmt(centralDeg)}^\\circ}',
        bottomSummaryLaTeX:
        'x = \\mathbf{${fmt(xVal)}} \\quad | \\quad A\\hat{P}B = A\\hat{Q}B = \\mathbf{${fmt(angleDeg)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 5: FORMAL TEXTBOOK THEOREM PROOFS (THEOREMS 11, 12 & 13)
  // ===========================================================================

  static AnglesInCircleResult _solveTheoremProof({required int variant}) {
    // Variant 0: Theorem 11 Proof (Fig. 2.9a, 2.9b, 2.9c)
    if (variant == 0) {
      final steps = <AnglesInCircleStep>[
        const AnglesInCircleStep(
          stepNumber: 1,
          ruleUsed: 'Construction: Join PO and Produce It to Any Point Q',
          title: 'Step 1: Draw Line **POQ** Through Centre **O** to Split the Angles!',
          description:
          '• **Given:** A circle **APB** with centre **O**.\n'
              '• **To Prove:** **\$A\\hat{O}B = 2 \\times A\\hat{P}B\$**.\n'
              '• **Construction:** Join **\$\\overline{PO}\$** and produce it straight through centre **O** to any point **Q**.',
          mathLinesLaTeX: [
            '\\text{Join } \\overline{PO} \\text{ and produce to } Q, \\text{ forming } \\triangle AOP \\text{ and } \\triangle BOP.',
          ],
          isRuleRecall: true,
        ),
        const AnglesInCircleStep(
          stepNumber: 2,
          ruleUsed: 'Isosceles Radii Triangle △AOP & Exterior Angle of a Triangle',
          title: 'Step 2: Prove **\$A\\hat{O}Q = 2x_2\$** Using **\$|OA| = |OP|\$** and Exterior Angle!',
          description:
          '• In **\$\\triangle AOP\$**, **\$|OA| = |OP|\$** *(radii of the same circle)*, so base angles **\$x_1 = x_2\$**.\n'
              '• Exterior angle **\$A\\hat{O}Q\$** equals the sum of the two opposite interior angles **\$x_1 + x_2\$**:',
          mathLinesLaTeX: [
            '|OA| = |OP| \\quad (\\text{radii}) \\implies x_1 = x_2 \\quad (\\text{base angles of isosceles } \\triangle)',
            'A\\hat{O}Q = x_1 + x_2 \\quad (\\text{exterior angle of } \\triangle AOP)',
            '\\therefore \\; A\\hat{O}Q = x_2 + x_2 = \\mathbf{2x_2}',
          ],
        ),
        const AnglesInCircleStep(
          stepNumber: 3,
          ruleUsed: 'Combine Both Triangles (Fig. 2.9a, 2.9b Reflex, and Fig. 2.9c)',
          title: 'Step 3: Combine **\$A\\hat{O}Q\$** and **\$B\\hat{O}Q\$** → **\$A\\hat{O}B = 2 \\times A\\hat{P}B\$** ✓!',
          description:
          '• Similarly in **\$\\triangle BOP\$**, **\$|OB| = |OP|\$** *(radii)* gives **\$B\\hat{O}Q = 2y_2\$**.\n'
              '• Adding (Fig. 2.9a & Fig. 2.9b reflex) or subtracting (Fig. 2.9c) gives **\$A\\hat{O}B = 2 \\times A\\hat{P}B\$** in every case:',
          mathLinesLaTeX: [
            '\\text{Similarly, } B\\hat{O}Q = 2y_2',
            '\\text{In Fig. 2.9a (and Fig. 2.9b reflex): } A\\hat{O}B = A\\hat{O}Q + B\\hat{O}Q = 2x_2 + 2y_2 = 2(x_2 + y_2) = \\mathbf{2 \\times A\\hat{P}B}',
            '\\text{In Fig. 2.9c: } A\\hat{O}B = B\\hat{O}Q - A\\hat{O}Q = 2y_2 - 2x_2 = 2(y_2 - x_2) = \\mathbf{2 \\times A\\hat{P}B}',
          ],
        ),
      ];

      const String hTex =
          '\\textbf{Theorem 11 Proof: } A\\hat{O}B = \\mathbf{2 \\times A\\hat{P}B}';

      const List<String> givenThm11 = [
        'Given: A circle APB with centre O',
        'To Prove: AÔB = 2 × A^PB',
      ];

      return AnglesInCircleResult(
        toolMode: 5,
        ruleRecallTitle: 'Theorem 11: Angle at Centre = 2 × Angle at Circumference',
        ruleRecallBody:
        'The angle that an arc of a circle subtends at the centre is twice that which it subtends at any point on the remaining part of the circumference.',
        givenSummaryItems: givenThm11,
        finalAnswersLaTeX: const {
          'Theorem 11': '\\mathbf{A\\hat{O}B = 2 \\times A\\hat{P}B}',
        },
        workingsLaTeX: _buildProtocol(hTex, givenThm11, steps, const [
          '\\therefore \\; \\text{In every case, } A\\hat{O}B = \\mathbf{2 \\times A\\hat{P}B} \\quad (\\text{Q.E.D.})',
        ]),
        steps: steps,
        canvasData: const AnglesInCircleCanvasData(
          totalSteps: 3,
          visualKind: AnglesInCircleVisualKind.centreAndCircumferenceBoard,
          centralAngleDeg: 84,
          circumferenceAngleDeg: 42,
          centralAngleLabel: '2x₂ + 2y₂',
          topAngleLabel: 'x₂ + y₂',
          radiiHighlightSteps: [1, 2],
          centralAngleHighlightSteps: [3],
          circAngleHighlightSteps: [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'A\\hat{O}Q = 2x_2, \\; B\\hat{O}Q = 2y_2 \\implies A\\hat{O}B = 2(x_2 + y_2) = \\mathbf{2 \\times A\\hat{P}B}',
          card1Title: 'Construction',
          card1LaTeX: '\\text{Produce } \\overline{PO} \\text{ to } Q',
          card2Title: 'Key Property',
          card2LaTeX: '\\text{Ext. } \\angle \\text{ of Isos. } \\triangle',
          card3Title: 'Proved',
          card3LaTeX: '\\mathbf{A\\hat{O}B = 2A\\hat{P}B}',
          bottomSummaryLaTeX:
          '\\therefore \\; A\\hat{O}B = \\mathbf{2 \\times A\\hat{P}B} \\quad (\\text{Proved})',
        ),
      );
    }

    // Variant 1: Theorem 12 Proof (Fig. 2.16)
    if (variant == 1) {
      final steps = <AnglesInCircleStep>[
        const AnglesInCircleStep(
          stepNumber: 1,
          ruleUsed: 'Construction: Join Radii OA and OB to Centre O',
          title: 'Step 1: Join **A** and **B** to Centre **O**!',
          description:
          '• **Given:** **P** and **Q** are any two points on the major arc of circle **APQB**.\n'
              '• **To Prove:** **\$A\\hat{P}B = A\\hat{Q}B\$**.\n'
              '• **Construction:** Join **A** and **B** to **O**, the centre of the circle.',
          mathLinesLaTeX: [
            '\\text{Join radii } \\overline{OA} \\text{ and } \\overline{OB}.',
          ],
          isRuleRecall: true,
        ),
        const AnglesInCircleStep(
          stepNumber: 2,
          ruleUsed: 'Theorem 11 Applied Twice to Central Angle AÔB',
          title: 'Step 2: Express **\$A\\hat{O}B = 2x_1\$** and **\$A\\hat{O}B = 2x_2\$** → **\$x_1 = x_2\$** ✓!',
          description:
          '• Let **\$A\\hat{P}B = x_1\$** and **\$A\\hat{Q}B = x_2\$**. By **Theorem 11**, both are half of the same central angle **\$A\\hat{O}B\$**:',
          mathLinesLaTeX: [
            'A\\hat{O}B = 2x_1 \\quad (\\text{angle at centre} = 2 \\times \\text{angle at circumference})',
            'A\\hat{O}B = 2x_2 \\quad (\\text{same reason})',
            '\\therefore \\; 2x_1 = 2x_2 \\implies x_1 = x_2 \\; (= \\tfrac{1}{2}A\\hat{O}B)',
            '\\therefore \\; A\\hat{P}B = \\mathbf{A\\hat{Q}B} \\quad (\\text{Proved})',
          ],
        ),
      ];

      const String hTex =
          '\\textbf{Theorem 12 Proof: } A\\hat{P}B = \\mathbf{A\\hat{Q}B}';

      const List<String> givenThm12 = [
        'Given: P and Q are any points on the major arc of circle APQB',
        'To Prove: A^PB = A^QB',
      ];

      return AnglesInCircleResult(
        toolMode: 5,
        ruleRecallTitle: 'Theorem 12: Angles in the Same Segment Are Equal',
        ruleRecallBody:
        'Angles in the same segment of a circle are equal (true for both major segments and minor segments).',
        givenSummaryItems: givenThm12,
        finalAnswersLaTeX: const {
          'Theorem 12': '\\mathbf{A\\hat{P}B = A\\hat{Q}B}',
        },
        workingsLaTeX: _buildProtocol(hTex, givenThm12, steps, const [
          '\\therefore \\; A\\hat{P}B = \\mathbf{A\\hat{Q}B} \\quad (\\text{Q.E.D.})',
        ]),
        steps: steps,
        canvasData: const AnglesInCircleCanvasData(
          totalSteps: 2,
          visualKind: AnglesInCircleVisualKind.sameSegmentBowTieBoard,
          centralAngleDeg: 80,
          circumferenceAngleDeg: 40,
          secondSegmentAngleDeg: 40,
          topAngleLabel: 'x₁',
          bottomAngleLabel: 'x₂',
          centralAngleLabel: '2x₁ = 2x₂',
          showSameSegmentSecondVertex: true,
          centralAngleHighlightSteps: [1],
          sameSegmentHighlightSteps: [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'A\\hat{O}B = 2x_1 \\text{ and } A\\hat{O}B = 2x_2 \\implies x_1 = x_2 \\implies \\mathbf{A\\hat{P}B = A\\hat{Q}B}',
          card1Title: 'Construction',
          card1LaTeX: '\\text{Join } \\overline{OA}, \\overline{OB}',
          card2Title: 'Both Equal',
          card2LaTeX: '\\tfrac{1}{2}A\\hat{O}B',
          card3Title: 'Proved',
          card3LaTeX: '\\mathbf{A\\hat{P}B = A\\hat{Q}B}',
          bottomSummaryLaTeX:
          '\\therefore \\; A\\hat{P}B = \\mathbf{A\\hat{Q}B} \\quad (\\text{Proved})',
        ),
      );
    }

    // Variant 2: Theorem 13 Proof (Fig. 2.18)
    final steps = <AnglesInCircleStep>[
      const AnglesInCircleStep(
        stepNumber: 1,
        ruleUsed: 'Straight Angle on Diameter AOB = 180°',
        title: 'Step 1: Note That Diameter **AOB** Forms Straight Angle **\$A\\hat{O}B = 180^\\circ\$**!',
        description:
        '• **Given:** **\$\\overline{AB}\$** is a diameter of a circle, centre **O**; **X** is any point on the circumference.\n'
            '• **To Prove:** **\$A\\hat{X}B = 90^\\circ\$**.\n'
            '• Because **AOB** is a straight line through centre **O**, **\$A\\hat{O}B = 180^\\circ\$** *(straight angle)*.',
        mathLinesLaTeX: [
          'A\\hat{O}B = 180^\\circ \\quad (\\text{straight angle along diameter } \\overline{AB})',
        ],
        isRuleRecall: true,
      ),
      const AnglesInCircleStep(
        stepNumber: 2,
        ruleUsed: 'Theorem 11: Angle at Centre = 2 × Angle at Circumference',
        title: 'Step 2: Apply **\$A\\hat{O}B = 2 \\times A\\hat{X}B\$** → **\$A\\hat{X}B = 90^\\circ\$** ✓!',
        description:
        '• By **Theorem 11**, the central angle **\$A\\hat{O}B\$** is twice the circumference angle **\$A\\hat{X}B\$**:',
        mathLinesLaTeX: [
          'A\\hat{O}B = 2 \\times A\\hat{X}B \\quad (\\text{angle at centre} = 2 \\times \\text{angle at circumference})',
          '\\therefore \\; 2 \\times A\\hat{X}B = 180^\\circ',
          '\\therefore \\; A\\hat{X}B = \\frac{180^\\circ}{2} = \\mathbf{90^\\circ} \\quad (\\text{Proved})',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Theorem 13 Proof: } \\text{Angle in a Semicircle } A\\hat{X}B = \\mathbf{90^\\circ}';

    const List<String> givenThm13 = [
      'Given: AB is a diameter of a circle, centre O; X is any point on the circumference',
      'To Prove: A^XB = 90°',
    ];

    return AnglesInCircleResult(
      toolMode: 5,
      ruleRecallTitle: 'Theorem 13: The Angle in a Semicircle Is a Right Angle (90°)',
      ruleRecallBody:
      'This is a direct special case of Theorem 11 where the central angle along diameter **AB** is a straight angle (**\$180^\\circ\$**)!',
      givenSummaryItems: givenThm13,
      finalAnswersLaTeX: const {
        'Theorem 13': '\\mathbf{A\\hat{X}B = 90^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, givenThm13, steps, const [
        '\\therefore \\; A\\hat{X}B = \\mathbf{90^\\circ} \\quad (\\text{Q.E.D.})',
      ]),
      steps: steps,
      canvasData: const AnglesInCircleCanvasData(
        totalSteps: 2,
        visualKind: AnglesInCircleVisualKind.semicircleRightAngleBoard,
        leftVertexLabel: 'A',
        rightVertexLabel: 'B',
        topVertexLabel: 'X',
        centralAngleLabel: '180°',
        showSemicircleRightAngle: true,
        showBottomVertex: false,
        centralAngleHighlightSteps: [1],
        circAngleHighlightSteps: [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'A\\hat{O}B = 180^\\circ \\text{ and } A\\hat{O}B = 2A\\hat{X}B \\implies A\\hat{X}B = \\mathbf{90^\\circ}',
        card1Title: 'Diameter Angle',
        card1LaTeX: 'A\\hat{O}B = 180^\\circ',
        card2Title: 'Theorem 11',
        card2LaTeX: '2A\\hat{X}B = 180^\\circ',
        card3Title: 'Proved',
        card3LaTeX: '\\mathbf{A\\hat{X}B = 90^\\circ}',
        bottomSummaryLaTeX:
        '\\therefore \\; A\\hat{X}B = \\mathbf{90^\\circ} \\quad (\\text{Proved})',
      ),
    );
  }
}