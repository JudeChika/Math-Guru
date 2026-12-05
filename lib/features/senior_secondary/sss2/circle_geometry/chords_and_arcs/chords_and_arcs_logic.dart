import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'chords_and_arcs_models.dart';

class ChordsAndArcsLogic {
  static const double _eps = 1e-9;

  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 2.1 & Exercise 2a)
  // ===========================================================================
  static const List<ChordsAndArcsPreset> examPresets = [
    // Textbook Worked Examples & Theorems
    ChordsAndArcsPreset(
      chipLabel: "Example 1: Chord 12 cm, r = 10 cm → |OM| = 8 cm",
      toolMode: 0,
      subOption: 0,
      p1: "10",
      p2: "12",
    ),
    ChordsAndArcsPreset(
      chipLabel: "Example 2: r = 26 cm, |OM| = 10 cm → Chord = 48 cm",
      toolMode: 0,
      subOption: 1,
      p1: "26",
      p2: "10",
    ),
    ChordsAndArcsPreset(
      chipLabel: "Theorem 10 Proof: Mid-point of Chord = 90°",
      toolMode: 5,
      subOption: 2,
    ),
    ChordsAndArcsPreset(
      chipLabel: "Converse Rule 1 Proof: Perp. Bisects Chord",
      toolMode: 5,
      subOption: 3,
    ),
    ChordsAndArcsPreset(
      chipLabel: "Concept 2.1: Arcs, Chords & Segments",
      toolMode: 5,
      subOption: 5,
    ),

    // Exercise 2a Practice Variations
    ChordsAndArcsPreset(
      chipLabel: "Find Distance: r = 10 cm, Chord = 16 cm → 6 cm",
      toolMode: 0,
      subOption: 0,
      p1: "10",
      p2: "16",
    ),
    ChordsAndArcsPreset(
      chipLabel: "Find Chord: r = 5 cm, Distance = 4 cm → 6 cm",
      toolMode: 0,
      subOption: 1,
      p1: "5",
      p2: "4",
    ),
    ChordsAndArcsPreset(
      chipLabel: "Find Radius: Chord = 24 cm, Distance = 13 cm",
      toolMode: 0,
      subOption: 2,
      p1: "24",
      p2: "13",
    ),
    ChordsAndArcsPreset(
      chipLabel: "1 Sig. Fig.: r = 6 cm, Distance = 4 cm → 9 cm",
      toolMode: 0,
      subOption: 1,
      roundingOption: 2,
      p1: "6",
      p2: "4",
    ),
    ChordsAndArcsPreset(
      chipLabel: "1 Dec. Place: r = 12 cm, Chord = 16 cm → 8.9 cm",
      toolMode: 0,
      subOption: 0,
      roundingOption: 1,
      p1: "12",
      p2: "16",
    ),
    ChordsAndArcsPreset(
      chipLabel: "Parallel Chords (Opposite Sides): r = 13, 10 & 24 cm",
      toolMode: 1,
      subOption: 0,
      p1: "13",
      p2: "10",
      p3: "24",
    ),
    ChordsAndArcsPreset(
      chipLabel: "Parallel Chords (Both Cases): r = 10, 12 & 16 cm",
      toolMode: 1,
      subOption: 2,
      p1: "10",
      p2: "12",
      p3: "16",
    ),
    ChordsAndArcsPreset(
      chipLabel: "Compare Two Chords: r = 12 cm, 10 cm & 8 cm",
      toolMode: 2,
      p1: "12",
      p2: "10",
      p3: "8",
    ),
    ChordsAndArcsPreset(
      chipLabel: "Inscribed Isosceles △: Sides 13, 13 & Base 10 cm",
      toolMode: 3,
      roundingOption: 3,
      p1: "13",
      p2: "10",
    ),
    ChordsAndArcsPreset(
      chipLabel: "Inscribed Equilateral △: Side = 20 cm",
      toolMode: 4,
      p1: "20",
    ),
    ChordsAndArcsPreset(
      chipLabel: "Algebraic Formula: |AO| = r, |OM| = a → |AB|",
      toolMode: 5,
      subOption: 0,
      p1: "r",
      p2: "a",
    ),
  ];

  // ===========================================================================
  // FORMATTING, PROTOCOL & SURD SIMPLIFICATION HELPERS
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

  static String formatRounded(double value, int roundingOption) {
    switch (roundingOption) {
      case 1: // 1 decimal place
        return value.toStringAsFixed(1);
      case 2: // 1 significant figure
        if (value == 0) return '0';
        final double mag =
        math.pow(10, (math.log(value.abs()) / math.ln10).floor()).toDouble();
        final double rounded = (value / mag).round() * mag;
        return fmt(rounded, decimals: 4);
      case 3: // Nearest whole number
        return value.round().toString();
      case 0:
      default: // Exact + 2 d.p.
        return fmt(value, decimals: 2);
    }
  }

  static String roundingLabel(int roundingOption) {
    switch (roundingOption) {
      case 1:
        return '1 decimal place';
      case 2:
        return '1 significant figure';
      case 3:
        return 'nearest whole number';
      case 0:
      default:
        return '2 decimal places';
    }
  }

  static _SurdForm simplifyRadical(double radicand) {
    if (radicand <= 0) {
      return const _SurdForm(
        outside: 0,
        inside: 0,
        denominator: 1,
        latex: '0',
        isExactInteger: true,
        wasSimplified: false,
      );
    }

    if ((radicand - radicand.roundToDouble()).abs() < 1e-7) {
      final int n = radicand.round();
      int outside = 1;
      int inside = n;
      for (int factor = 2; factor * factor <= inside; factor++) {
        while (inside % (factor * factor) == 0) {
          outside *= factor;
          inside ~/= (factor * factor);
        }
      }
      if (inside == 1) {
        return _SurdForm(
          outside: outside,
          inside: 1,
          denominator: 1,
          latex: '$outside',
          isExactInteger: true,
          wasSimplified: true,
        );
      }
      final String latex =
      outside == 1 ? '\\sqrt{$inside}' : '$outside\\sqrt{$inside}';
      return _SurdForm(
        outside: outside,
        inside: inside,
        denominator: 1,
        latex: latex,
        isExactInteger: false,
        wasSimplified: outside > 1,
      );
    }

    final double times4 = radicand * 4.0;
    if ((times4 - times4.roundToDouble()).abs() < 1e-6) {
      final int num4 = times4.round();
      int outside = 1;
      int inside = num4;
      for (int factor = 2; factor * factor <= inside; factor++) {
        while (inside % (factor * factor) == 0) {
          outside *= factor;
          inside ~/= (factor * factor);
        }
      }
      int denom = 2;
      if (outside % 2 == 0) {
        outside ~/= 2;
        denom = 1;
      }
      if (inside == 1) {
        final String latex = denom == 1 ? '$outside' : '\\frac{$outside}{$denom}';
        return _SurdForm(
          outside: outside,
          inside: 1,
          denominator: denom,
          latex: latex,
          isExactInteger: denom == 1,
          wasSimplified: true,
        );
      }
      final String top =
      outside == 1 ? '\\sqrt{$inside}' : '$outside\\sqrt{$inside}';
      final String latex = denom == 1 ? top : '\\frac{$top}{$denom}';
      return _SurdForm(
        outside: outside,
        inside: inside,
        denominator: denom,
        latex: latex,
        isExactInteger: false,
        wasSimplified: true,
      );
    }

    return _SurdForm(
      outside: 1,
      inside: 0,
      denominator: 1,
      latex: '\\sqrt{${fmt(radicand, decimals: 4)}}',
      isExactInteger: false,
      wasSimplified: false,
    );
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

  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<ChordsAndArcsStep> steps,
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

  static double _parsePositive(String raw, String fieldName, {bool allowZero = false}) {
    final String cleaned = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll('cm', '')
        .replaceAll('m', '')
        .trim();
    if (cleaned.isEmpty) {
      throw FormatException('Please enter a value for $fieldName.');
    }
    final double? val = double.tryParse(cleaned);
    if (val == null || val.isNaN || val.isInfinite) {
      throw FormatException('"$raw" is not a valid number for $fieldName.');
    }
    if (allowZero ? val < 0 : val <= 0) {
      throw FormatException(
        '$fieldName must be ${allowZero ? "zero or greater" : "greater than 0"}.',
      );
    }
    return val;
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================

  static ChordsAndArcsResult solve({
    required int toolMode,
    int subOption = 0,
    int roundingOption = 0,
    bool useDiameter = false,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
  }) {
    try {
      switch (toolMode) {
        case 0:
          return _solveSingleChord(
            targetOption: subOption,
            roundingOption: roundingOption,
            useDiameter: useDiameter,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 1:
          return _solveParallelChords(
            sideOption: subOption,
            roundingOption: roundingOption,
            radiusRaw: p1Raw,
            chord1Raw: p2Raw,
            chord2Raw: p3Raw,
          );
        case 2:
          return _solveTwoSeparateChords(
            roundingOption: roundingOption,
            radiusRaw: p1Raw,
            chord1Raw: p2Raw,
            chord2Raw: p3Raw,
          );
        case 3:
          return _solveInscribedIsosceles(
            roundingOption: roundingOption,
            equalSideRaw: p1Raw,
            baseRaw: p2Raw,
          );
        case 4:
          return _solveInscribedEquilateral(
            roundingOption: roundingOption,
            sideRaw: p1Raw,
          );
        case 5:
          return _solveFormulaOrProof(
            variant: subOption,
            sym1Raw: p1Raw,
            sym2Raw: p2Raw,
          );
        default:
          return ChordsAndArcsResult.error(
            toolMode: toolMode,
            message: 'Unknown Chords & Arcs tool mode.',
          );
      }
    } catch (e) {
      return ChordsAndArcsResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: SINGLE CHORD, DISTANCE FROM CENTRE & RADIUS / DIAMETER
  // ===========================================================================

  static ChordsAndArcsResult _solveSingleChord({
    required int targetOption, // 0 = |OM|, 1 = |AB|, 2 = r
    required int roundingOption,
    required bool useDiameter,
    required String p1Raw,
    required String p2Raw,
  }) {
    final List<ChordsAndArcsStep> steps = [];
    final List<String> given = [];
    int stepNum = 1;

    // Target 0: Find Perpendicular Distance |OM| from Centre
    if (targetOption == 0) {
      final double rawRad = _parsePositive(
        p1Raw,
        useDiameter ? 'Diameter d' : 'Radius r',
      );
      final double chord = _parsePositive(p2Raw, 'Chord Length |AB|');

      double r = rawRad;
      if (useDiameter) {
        r = rawRad / 2.0;
        given.add('Diameter of circle, d = ${fmt(rawRad)} cm');
        steps.add(ChordsAndArcsStep(
          stepNumber: stepNum++,
          ruleUsed: 'Radius Is Half of Diameter (r = d ÷ 2)',
          title: 'Step 1: Convert Diameter **${fmt(rawRad)} cm** to Radius **\$r = ${fmt(r)}\\text{ cm}\$**!',
          description:
          '• The radius **\$|AO|\$** from the centre **O** to the circumference is half of the diameter:\n'
              '• **\$r = \\frac{${fmt(rawRad)}}{2} = \\mathbf{${fmt(r)}\\text{ cm}}\$**.',
          mathLinesLaTeX: [
            'r = |AO| = \\frac{d}{2} = \\frac{${fmt(rawRad)}}{2} = \\mathbf{${fmt(r)}\\text{ cm}}',
          ],
          isRuleRecall: true,
        ));
      } else {
        given.add('Radius of circle, |AO| = r = ${fmt(r)} cm');
      }
      given.add('Length of chord, |AB| = ${fmt(chord)} cm');

      final double diameter = 2.0 * r;
      if (chord > diameter + _eps) {
        throw FormatException(
          'Impossible geometry: A chord of ${fmt(chord)} cm cannot fit inside a circle of radius ${fmt(r)} cm because the longest possible chord (diameter) is 2 × ${fmt(r)} = ${fmt(diameter)} cm.',
        );
      }

      final double halfChord = chord / 2.0;

      steps.add(ChordsAndArcsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Theorem 10: Line from Centre to Mid-point ⊥ Chord (∠AMO = 90°)',
        title: 'Step ${stepNum - 1}: Join Radius **OA** & Bisect Chord **AB** at **M** (**\$|AM| = ${fmt(halfChord)}\\text{ cm}\$**)!',
        description:
        '• Let **M** be the mid-point of chord **AB** and join radius **\$|AO| = ${fmt(r)}\\text{ cm}\$**.\n'
            '• By **Theorem 10**, the line **OM** from centre **O** to mid-point **M** meets chord **AB** at right angles (**\$\\angle AMO = 90^\\circ\$**).\n'
            '• Since **M** bisects **AB**: **\$|AM| = |MB| = \\frac{${fmt(chord)}}{2} = \\mathbf{${fmt(halfChord)}\\text{ cm}}\$**.',
        mathLinesLaTeX: [
          'M \\text{ is the mid-point of } \\overline{AB} \\implies \\angle AMO = 90^\\circ',
          '|AM| = |MB| = \\frac{|AB|}{2} = \\frac{${fmt(chord)}}{2} = \\mathbf{${fmt(halfChord)}\\text{ cm}}',
        ],
        isRuleRecall: !useDiameter,
      ));

      final double rSq = r * r;
      final double amSq = halfChord * halfChord;
      final double omSq = math.max(0.0, rSq - amSq);
      final double om = math.sqrt(omSq);
      final _SurdForm surd = simplifyRadical(omSq);
      final String roundedOm = formatRounded(om, roundingOption);

      steps.add(ChordsAndArcsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Pythagoras’ Theorem in Right-Angled △AMO (Hypotenuse = |AO|)',
        title: 'Step ${stepNum - 1}: Set Up **\$|AO|^2 = |OM|^2 + |AM|^2\$** and Isolate **\$|OM|^2\$**!',
        description:
        '• In right-angled **\$\\triangle AMO\$**, the radius **AO** (**${fmt(r)} cm**) is opposite the **\$90^\\circ\$** angle, so **AO** is the hypotenuse.\n'
            '• Expand **\$${fmt(r)}^2 = ${fmt(rSq)}\$** and **\$${fmt(halfChord)}^2 = ${fmt(amSq)}\$**, then subtract **${fmt(amSq)}** from both sides:',
        mathLinesLaTeX: [
          '|AO|^2 = |OM|^2 + |AM|^2 \\quad (\\text{Pythagoras\' Theorem})',
          '${fmt(r)}^2 = |OM|^2 + ${fmt(halfChord)}^2 \\quad (\\text{Substitute } |AO| = ${fmt(r)}, \\; |AM| = ${fmt(halfChord)})',
          '${fmt(rSq)} = |OM|^2 + ${fmt(amSq)} \\quad (\\text{Since } ${fmt(r)}^2 = ${fmt(rSq)} \\text{ and } ${fmt(halfChord)}^2 = ${fmt(amSq)})',
          '|OM|^2 = ${fmt(rSq)} - ${fmt(amSq)} \\quad (\\text{Subtract } ${fmt(amSq)} \\text{ from both sides})',
          '|OM|^2 = \\mathbf{${fmt(omSq)}}',
        ],
      ));

      final String exactTex = surd.isExactInteger
          ? '${surd.latex}\\text{ cm}'
          : '${surd.latex}\\text{ cm} \\approx $roundedOm\\text{ cm}';

      steps.add(ChordsAndArcsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Positive Square Root of Both Sides',
        title: 'Step ${stepNum - 1}: Take Square Root → Distance **\$|OM| = $exactTex\$** ✓!',
        description:
        '• Since distance must be a positive length, take the positive square root of **${fmt(omSq)}**${surd.isExactInteger ? "." : " and round to **${roundingLabel(roundingOption)}**."}\n'
            '• **Distance from centre O to chord AB = \$\\mathbf{$exactTex}\$** ✓!',
        mathLinesLaTeX: [
          '|OM| = \\sqrt{${fmt(omSq)}}',
          if (!surd.isExactInteger && surd.wasSimplified)
            '|OM| = ${surd.latex}\\text{ cm} \\quad (\\text{Simplified surd form})',
          '|OM| = \\mathbf{$exactTex}',
        ],
      ));

      final String hTex =
          '\\textbf{Distance from Centre: } r = ${fmt(r)}\\text{ cm}, \\; |AB| = ${fmt(chord)}\\text{ cm} \\implies |OM| = \\mathbf{$exactTex}';

      return ChordsAndArcsResult(
        toolMode: 0,
        ruleRecallTitle: 'Theorem 10: Line from Centre to Mid-point of a Chord = 90°!',
        ruleRecallBody:
        'Joining centre **O** to the mid-point **M** of chord **AB** forms a **\$90^\\circ\$** right angle (**\$\\angle AMO = 90^\\circ\$**) and splits the chord into two equal halves (**\$|AM| = |MB| = \\frac{1}{2}|AB|\$**), creating right-angled **\$\\triangle AMO\$** with hypotenuse **\$r = |AO|\$**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Radius (r = |AO|)': '${fmt(r)}\\text{ cm}',
          'Half-Chord (|AM|)': '${fmt(halfChord)}\\text{ cm}',
          'Distance from Centre (|OM|)': '\\mathbf{$exactTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; \\text{Distance } |OM| = \\mathbf{$exactTex}',
        ]),
        steps: steps,
        canvasData: ChordsAndArcsCanvasData(
          totalSteps: steps.length,
          visualKind: ChordsAndArcsVisualKind.singleChordRightTriangleBoard,
          radius: r,
          chord1Length: chord,
          chord1Distance: om,
          radiusLabel: '${fmt(r)} cm',
          chord1Label: '${fmt(chord)} cm',
          distance1Label: '$roundedOm cm',
          halfChord1Label: '${fmt(halfChord)} cm',
          showRightAngle1: om > _eps,
          showEqualTicks1: true,
          showSecondRadius: true,
          chordHighlightSteps: const [1, 2],
          perpHighlightSteps: const [2, 4],
          radiiHighlightSteps: const [1, 3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '\\triangle AMO \\text{ is right-angled at } M: \\; |OM| = \\sqrt{${fmt(r)}^2 - ${fmt(halfChord)}^2} = \\mathbf{$exactTex}',
          card1Title: 'Radius |AO|',
          card1LaTeX: '${fmt(r)}\\text{ cm}',
          card2Title: 'Half-Chord |AM|',
          card2LaTeX: '${fmt(halfChord)}\\text{ cm}',
          card3Title: 'Distance |OM|',
          card3LaTeX: '\\mathbf{$exactTex}',
          bottomSummaryLaTeX:
          '\\therefore \\; |OM| = \\mathbf{$exactTex}',
        ),
      );
    }

    // Target 1: Find Chord Length |AB|
    if (targetOption == 1) {
      final double rawRad = _parsePositive(
        p1Raw,
        useDiameter ? 'Diameter d' : 'Radius r',
      );
      final double d = _parsePositive(
        p2Raw,
        'Distance from Centre |OM|',
        allowZero: true,
      );

      double r = rawRad;
      if (useDiameter) {
        r = rawRad / 2.0;
        given.add('Diameter of circle, d = ${fmt(rawRad)} cm');
        steps.add(ChordsAndArcsStep(
          stepNumber: stepNum++,
          ruleUsed: 'Radius Is Half of Diameter (r = d ÷ 2)',
          title: 'Step 1: Convert Diameter **${fmt(rawRad)} cm** to Radius **\$r = ${fmt(r)}\\text{ cm}\$**!',
          description:
          '• Divide the diameter by 2 to obtain the radius **\$|AO| = \\frac{${fmt(rawRad)}}{2} = \\mathbf{${fmt(r)}\\text{ cm}}\$**.',
          mathLinesLaTeX: [
            'r = |AO| = \\frac{${fmt(rawRad)}}{2} = \\mathbf{${fmt(r)}\\text{ cm}}',
          ],
          isRuleRecall: true,
        ));
      } else {
        given.add('Radius of circle, |AO| = r = ${fmt(r)} cm');
      }
      given.add('Distance of chord from centre, |OM| = ${fmt(d)} cm');

      if (d >= r - _eps) {
        throw FormatException(
          'Impossible geometry: The perpendicular distance from centre O (${fmt(d)} cm) must be strictly less than the radius (${fmt(r)} cm). At d = ${fmt(r)} cm, the line only touches the circle as a tangent.',
        );
      }

      steps.add(ChordsAndArcsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Converse Rule 1: Perpendicular from Centre Bisects Chord',
        title: 'Step ${stepNum - 1}: Drop Perpendicular **OM ⊥ AB** so **\$|AB| = 2|AM|\$**!',
        description:
        '• Let **OM** be the perpendicular from centre **O** to chord **AB** (**\$|OM| = ${fmt(d)}\\text{ cm}\$**, **\$\\angle AMO = 90^\\circ\$**), and join radius **\$|AO| = ${fmt(r)}\\text{ cm}\$**.\n'
            '• By **Converse Rule 1 of Theorem 10**, the perpendicular from the centre bisects the chord, so **\$|AM| = |MB|\$** and **\$|AB| = 2 \\times |AM|\$**.',
        mathLinesLaTeX: [
          '\\overline{OM} \\perp \\overline{AB} \\implies \\angle AMO = 90^\\circ \\text{ and } |AM| = |MB|',
          '|AB| = 2 \\times |AM|',
        ],
        isRuleRecall: !useDiameter,
      ));

      final double rSq = r * r;
      final double omSq = d * d;
      final double amSq = math.max(0.0, rSq - omSq);
      final double am = math.sqrt(amSq);
      final double ab = 2.0 * am;
      final _SurdForm amSurd = simplifyRadical(amSq);
      final _SurdForm abSurd = simplifyRadical(4.0 * amSq);
      final String roundedAb = formatRounded(ab, roundingOption);

      steps.add(ChordsAndArcsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Pythagoras’ Theorem in Right-Angled △AMO',
        title: 'Step ${stepNum - 1}: Solve for Half-Chord **\$|AM|^2 = ${fmt(amSq)}\$** and **\$|AM|\$**!',
        description:
        '• In right-angled **\$\\triangle AMO\$**, hypotenuse **\$|AO| = ${fmt(r)}\\text{ cm}\$** and perpendicular **\$|OM| = ${fmt(d)}\\text{ cm}\$**.\n'
            '• Expand **\$${fmt(r)}^2 = ${fmt(rSq)}\$** and **\$${fmt(d)}^2 = ${fmt(omSq)}\$**, subtract, and take the square root:',
        mathLinesLaTeX: [
          '|AO|^2 = |OM|^2 + |AM|^2 \\quad (\\text{Pythagoras\' Theorem})',
          '${fmt(r)}^2 = ${fmt(d)}^2 + |AM|^2 \\quad (\\text{Substitute } |AO| = ${fmt(r)}, \\; |OM| = ${fmt(d)})',
          '${fmt(rSq)} = ${fmt(omSq)} + |AM|^2 \\quad (\\text{Since } ${fmt(r)}^2 = ${fmt(rSq)} \\text{ and } ${fmt(d)}^2 = ${fmt(omSq)})',
          '|AM|^2 = ${fmt(rSq)} - ${fmt(omSq)} \\quad (\\text{Subtract } ${fmt(omSq)} \\text{ from both sides})',
          '|AM|^2 = ${fmt(amSq)}',
          amSurd.isExactInteger
              ? '|AM| = \\sqrt{${fmt(amSq)}} = \\mathbf{${amSurd.latex}\\text{ cm}}'
              : '|AM| = \\sqrt{${fmt(amSq)}} = ${amSurd.latex}\\text{ cm} \\approx ${fmt(am, decimals: 4)}\\text{ cm}',
        ],
      ));

      final String exactAbTex = abSurd.isExactInteger
          ? '${abSurd.latex}\\text{ cm}'
          : '${abSurd.latex}\\text{ cm} \\approx $roundedAb\\text{ cm}';

      steps.add(ChordsAndArcsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Double Half-Chord |AM| to Obtain Full Chord |AB|',
        title: 'Step ${stepNum - 1}: Multiply **\$|AM|\$** by 2 → Chord **\$|AB| = $exactAbTex\$** ✓!',
        description:
        '• Because **M** is the mid-point of **AB**, double **\$|AM|\$** to obtain the complete chord length **\$|AB|\$**${abSurd.isExactInteger ? "." : " (rounded to **${roundingLabel(roundingOption)}**)."}\n'
            '• **Length of chord AB = \$\\mathbf{$exactAbTex}\$** ✓!',
        mathLinesLaTeX: [
          '|AB| = 2 \\times |AM| \\quad (\\text{since } M \\text{ bisects } \\overline{AB})',
          '|AB| = 2 \\times ${amSurd.latex}\\text{ cm}',
          '|AB| = \\mathbf{$exactAbTex}',
        ],
      ));

      final String hTex =
          '\\textbf{Chord Length: } r = ${fmt(r)}\\text{ cm}, \\; |OM| = ${fmt(d)}\\text{ cm} \\implies |AB| = \\mathbf{$exactAbTex}';

      return ChordsAndArcsResult(
        toolMode: 0,
        ruleRecallTitle: 'Converse Rule 1: A Perpendicular from the Centre Bisects the Chord!',
        ruleRecallBody:
        'When **\$\\overline{OM} \\perp \\overline{AB}\$**, point **M** cuts chord **AB** into two equal halves (**\$|AM| = |MB|\$**). Find **\$|AM|\$** first using Pythagoras’ theorem, then **always multiply by 2** to get **\$|AB|\$**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Radius (r = |AO|)': '${fmt(r)}\\text{ cm}',
          'Half-Chord (|AM|)': amSurd.isExactInteger
              ? '${amSurd.latex}\\text{ cm}'
              : '${amSurd.latex}\\text{ cm}',
          'Full Chord Length (|AB|)': '\\mathbf{$exactAbTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; \\text{Length of chord } |AB| = \\mathbf{$exactAbTex}',
        ]),
        steps: steps,
        canvasData: ChordsAndArcsCanvasData(
          totalSteps: steps.length,
          visualKind: ChordsAndArcsVisualKind.singleChordRightTriangleBoard,
          radius: r,
          chord1Length: ab,
          chord1Distance: d,
          radiusLabel: '${fmt(r)} cm',
          chord1Label: '$roundedAb cm',
          distance1Label: '${fmt(d)} cm',
          halfChord1Label: fmt(am),
          showRightAngle1: d > _eps,
          showEqualTicks1: true,
          showSecondRadius: true,
          chordHighlightSteps: const [2, 4],
          perpHighlightSteps: const [2],
          radiiHighlightSteps: const [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '|AM| = \\sqrt{${fmt(r)}^2 - ${fmt(d)}^2} \\implies |AB| = 2|AM| = \\mathbf{$exactAbTex}',
          card1Title: 'Radius |AO|',
          card1LaTeX: '${fmt(r)}\\text{ cm}',
          card2Title: 'Distance |OM|',
          card2LaTeX: '${fmt(d)}\\text{ cm}',
          card3Title: 'Chord |AB|',
          card3LaTeX: '\\mathbf{$exactAbTex}',
          bottomSummaryLaTeX:
          '\\therefore \\; |AB| = \\mathbf{$exactAbTex}',
        ),
      );
    }

    // Target 2: Find Radius r = |AO| (and Diameter d)
    final double chord = _parsePositive(p1Raw, 'Chord Length |AB|');
    final double d = _parsePositive(
      p2Raw,
      'Distance from Centre |OM|',
      allowZero: true,
    );
    final double halfChord = chord / 2.0;

    given.add('Length of chord, |AB| = ${fmt(chord)} cm');
    given.add('Distance of chord from centre, |OM| = ${fmt(d)} cm');

    steps.add(ChordsAndArcsStep(
      stepNumber: stepNum++,
      ruleUsed: 'Converse Rule 1: Perpendicular from Centre Bisects Chord',
      title: 'Step 1: Bisect Chord **AB** at **M** to Get **\$|AM| = ${fmt(halfChord)}\\text{ cm}\$**!',
      description:
      '• Draw perpendicular **\$\\overline{OM} \\perp \\overline{AB}\$** (**\$|OM| = ${fmt(d)}\\text{ cm}\$**, **\$\\angle AMO = 90^\\circ\$**).\n'
          '• Because the perpendicular from centre **O** bisects chord **AB**, **\$|AM| = \\frac{${fmt(chord)}}{2} = \\mathbf{${fmt(halfChord)}\\text{ cm}}\$**.',
      mathLinesLaTeX: [
        '\\overline{OM} \\perp \\overline{AB} \\implies \\angle AMO = 90^\\circ',
        '|AM| = \\frac{|AB|}{2} = \\frac{${fmt(chord)}}{2} = \\mathbf{${fmt(halfChord)}\\text{ cm}}',
      ],
      isRuleRecall: true,
    ));

    final double omSq = d * d;
    final double amSq = halfChord * halfChord;
    final double rSq = omSq + amSq;
    final double rVal = math.sqrt(rSq);
    final double diamVal = 2.0 * rVal;
    final _SurdForm rSurd = simplifyRadical(rSq);
    final String roundedR = formatRounded(rVal, roundingOption);
    final String roundedD = formatRounded(diamVal, roundingOption);

    steps.add(ChordsAndArcsStep(
      stepNumber: stepNum++,
      ruleUsed: 'Pythagoras’ Theorem in Right-Angled △AMO (Solve for Hypotenuse r)',
      title: 'Step 2: Add Squares **\$|OM|^2 + |AM|^2\$** to Find **\$r^2 = ${fmt(rSq)}\$**!',
      description:
      '• In right-angled **\$\\triangle AMO\$**, the radius **r = |AO|** is the hypotenuse opposite **\$\\angle AMO = 90^\\circ\$**.\n'
          '• Square **\$|OM| = ${fmt(d)}\$** and **\$|AM| = ${fmt(halfChord)}\$**, then add:',
      mathLinesLaTeX: [
        'r^2 = |AO|^2 = |OM|^2 + |AM|^2 \\quad (\\text{Pythagoras\' Theorem})',
        'r^2 = ${fmt(d)}^2 + ${fmt(halfChord)}^2 \\quad (\\text{Substitute } |OM| = ${fmt(d)}, \\; |AM| = ${fmt(halfChord)})',
        'r^2 = ${fmt(omSq)} + ${fmt(amSq)} \\quad (\\text{Since } ${fmt(d)}^2 = ${fmt(omSq)} \\text{ and } ${fmt(halfChord)}^2 = ${fmt(amSq)})',
        'r^2 = \\mathbf{${fmt(rSq)}}',
      ],
    ));

    final String exactRTex = rSurd.isExactInteger
        ? '${rSurd.latex}\\text{ cm}'
        : '${rSurd.latex}\\text{ cm} \\approx $roundedR\\text{ cm}';

    steps.add(ChordsAndArcsStep(
      stepNumber: stepNum++,
      ruleUsed: 'Square Root & Diameter Relation (d = 2r)',
      title: 'Step 3: Take Square Root → Radius **\$r = $exactRTex\$** ✓!',
      description:
      '• Take the positive square root of **${fmt(rSq)}** to obtain the radius **r** (rounded to **${roundingLabel(roundingOption)}**), and double it if the diameter **d** is needed.',
      mathLinesLaTeX: [
        'r = \\sqrt{${fmt(rSq)}}',
        'r = \\mathbf{$exactRTex}',
        '\\text{Diameter } d = 2 \\times r = 2 \\times $roundedR \\approx \\mathbf{$roundedD\\text{ cm}}',
      ],
    ));

    final String hTex =
        '\\textbf{Circle Radius: } |AB| = ${fmt(chord)}\\text{ cm}, \\; |OM| = ${fmt(d)}\\text{ cm} \\implies r = \\mathbf{$exactRTex}';

    return ChordsAndArcsResult(
      toolMode: 0,
      ruleRecallTitle: 'Finding the Radius: Radius |AO| Is the Hypotenuse of △AMO!',
      ruleRecallBody:
      'After halving the chord (**\$|AM| = \\frac{|AB|}{2}\$**), apply Pythagoras’ theorem **\$r^2 = |OM|^2 + |AM|^2\$** and take the positive square root!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Half-Chord (|AM|)': '${fmt(halfChord)}\\text{ cm}',
        'Radius (r = |AO|)': '\\mathbf{$exactRTex}',
        'Diameter (d = 2r)': '$roundedD\\text{ cm}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\text{Radius } r = \\mathbf{$exactRTex}',
      ]),
      steps: steps,
      canvasData: ChordsAndArcsCanvasData(
        totalSteps: steps.length,
        visualKind: ChordsAndArcsVisualKind.singleChordRightTriangleBoard,
        radius: rVal,
        chord1Length: chord,
        chord1Distance: d,
        radiusLabel: '$roundedR cm',
        chord1Label: '${fmt(chord)} cm',
        distance1Label: '${fmt(d)} cm',
        halfChord1Label: '${fmt(halfChord)} cm',
        showRightAngle1: d > _eps,
        showEqualTicks1: true,
        showSecondRadius: true,
        chordHighlightSteps: const [1],
        perpHighlightSteps: const [1],
        radiiHighlightSteps: const [2, 3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'r = \\sqrt{${fmt(d)}^2 + ${fmt(halfChord)}^2} = \\mathbf{$exactRTex}',
        card1Title: 'Chord |AB|',
        card1LaTeX: '${fmt(chord)}\\text{ cm}',
        card2Title: 'Distance |OM|',
        card2LaTeX: '${fmt(d)}\\text{ cm}',
        card3Title: 'Radius r',
        card3LaTeX: '\\mathbf{$exactRTex}',
        bottomSummaryLaTeX:
        '\\therefore \\; r = \\mathbf{$exactRTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: TWO PARALLEL CHORDS IN A CIRCLE (EXERCISE 2a Q9 & EXTENSIONS)
  // ===========================================================================

  static ChordsAndArcsResult _solveParallelChords({
    required int sideOption, // 0 = opposite sides, 1 = same side, 2 = both cases
    required int roundingOption,
    required String radiusRaw,
    required String chord1Raw,
    required String chord2Raw,
  }) {
    final double r = _parsePositive(radiusRaw, 'Radius r');
    final double ab = _parsePositive(chord1Raw, 'First Chord |AB|');
    final double cd = _parsePositive(chord2Raw, 'Second Chord |CD|');
    final double diameter = 2.0 * r;

    if (ab > diameter + _eps || cd > diameter + _eps) {
      throw FormatException(
        'Each chord must be less than or equal to the diameter (2 × ${fmt(r)} = ${fmt(diameter)} cm).',
      );
    }

    final double am = ab / 2.0;
    final double cn = cd / 2.0;
    final double omSq = math.max(0.0, r * r - am * am);
    final double onSq = math.max(0.0, r * r - cn * cn);
    final double om = math.sqrt(omSq);
    final double on = math.sqrt(onSq);

    final _SurdForm omSurd = simplifyRadical(omSq);
    final _SurdForm onSurd = simplifyRadical(onSq);

    final double distOpp = om + on;
    final double distSame = (om - on).abs();
    final String roundedOpp = formatRounded(distOpp, roundingOption);
    final String roundedSame = formatRounded(distSame, roundingOption);

    final given = <String>[
      'Radius of circle, r = ${fmt(r)} cm',
      'First parallel chord, |AB| = ${fmt(ab)} cm',
      'Second parallel chord, |CD| = ${fmt(cd)} cm (AB ∥ CD)',
    ];

    final steps = <ChordsAndArcsStep>[
      ChordsAndArcsStep(
        stepNumber: 1,
        ruleUsed: 'Perpendicular Transversal Through O Bisects Both Parallel Chords',
        title: 'Step 1: Halve Both Parallel Chords (**\$|AM| = ${fmt(am)}\\text{ cm}\$**, **\$|CN| = ${fmt(cn)}\\text{ cm}\$**)!',
        description:
        '• Draw line **MON** through centre **O** perpendicular to **AB** at **M** and **CD** at **N** (since **\$\\overline{AB} \\parallel \\overline{CD}\$**).\n'
            '• By Converse Rule 1 of Theorem 10, **M** bisects **AB** and **N** bisects **CD**:',
        mathLinesLaTeX: [
          '|AM| = \\frac{|AB|}{2} = \\frac{${fmt(ab)}}{2} = \\mathbf{${fmt(am)}\\text{ cm}}',
          '|CN| = \\frac{|CD|}{2} = \\frac{${fmt(cd)}}{2} = \\mathbf{${fmt(cn)}\\text{ cm}}',
        ],
        isRuleRecall: true,
      ),
      ChordsAndArcsStep(
        stepNumber: 2,
        ruleUsed: 'Pythagoras’ Theorem in Right-Angled △OMA',
        title: 'Step 2: Calculate Distance **\$|OM|\$** of Chord **AB** from Centre **O**!',
        description:
        '• Join radius **\$|OA| = ${fmt(r)}\\text{ cm}\$** to form right-angled **\$\\triangle OMA\$** (**\$\\angle OMA = 90^\\circ\$**):',
        mathLinesLaTeX: [
          '|OA|^2 = |OM|^2 + |AM|^2 \\quad (\\text{Pythagoras\' Theorem})',
          '${fmt(r)}^2 = |OM|^2 + ${fmt(am)}^2',
          '|OM|^2 = ${fmt(r * r)} - ${fmt(am * am)} = ${fmt(omSq)}',
          omSurd.isExactInteger
              ? '|OM| = \\sqrt{${fmt(omSq)}} = \\mathbf{${omSurd.latex}\\text{ cm}}'
              : '|OM| = \\sqrt{${fmt(omSq)}} = ${omSurd.latex}\\text{ cm} \\approx ${fmt(om)}\\text{ cm}',
        ],
      ),
      ChordsAndArcsStep(
        stepNumber: 3,
        ruleUsed: 'Pythagoras’ Theorem in Right-Angled △ONC',
        title: 'Step 3: Calculate Distance **\$|ON|\$** of Chord **CD** from Centre **O**!',
        description:
        '• Join radius **\$|OC| = ${fmt(r)}\\text{ cm}\$** to form right-angled **\$\\triangle ONC\$** (**\$\\angle ONC = 90^\\circ\$**):',
        mathLinesLaTeX: [
          '|OC|^2 = |ON|^2 + |CN|^2 \\quad (\\text{Pythagoras\' Theorem})',
          '${fmt(r)}^2 = |ON|^2 + ${fmt(cn)}^2',
          '|ON|^2 = ${fmt(r * r)} - ${fmt(cn * cn)} = ${fmt(onSq)}',
          onSurd.isExactInteger
              ? '|ON| = \\sqrt{${fmt(onSq)}} = \\mathbf{${onSurd.latex}\\text{ cm}}'
              : '|ON| = \\sqrt{${fmt(onSq)}} = ${onSurd.latex}\\text{ cm} \\approx ${fmt(on)}\\text{ cm}',
        ],
      ),
    ];

    final Map<String, String> answers = {
      'Distance |OM| (Chord AB)': omSurd.isExactInteger
          ? '${omSurd.latex}\\text{ cm}'
          : '${fmt(om)}\\text{ cm}',
      'Distance |ON| (Chord CD)': onSurd.isExactInteger
          ? '${onSurd.latex}\\text{ cm}'
          : '${fmt(on)}\\text{ cm}',
    };

    String summaryLine;
    String card3Title;
    String card3Tex;

    if (sideOption == 0) {
      steps.add(ChordsAndArcsStep(
        stepNumber: 4,
        ruleUsed: 'Opposite Sides of Centre O → Add Distances (|MN| = |OM| + |ON|)',
        title: 'Step 4: Add **\$|OM| + |ON|\$** → Distance Between Chords = **\$$roundedOpp\\text{ cm}\$** ✓!',
        description:
        '• Because **AB** and **CD** lie on **opposite sides** of centre **O**, point **O** lies between **M** and **N**, so we add their distances from **O**:',
        mathLinesLaTeX: [
          '|MN| = |OM| + |ON| = ${fmt(om)} + ${fmt(on)} = \\mathbf{$roundedOpp\\text{ cm}}',
        ],
      ));
      answers['Distance Between Chords (Opposite Sides)'] =
      '\\mathbf{$roundedOpp\\text{ cm}}';
      summaryLine = '\\therefore \\; |MN| = \\mathbf{$roundedOpp\\text{ cm}}';
      card3Title = 'Distance |MN|';
      card3Tex = '\\mathbf{$roundedOpp\\text{ cm}}';
    } else if (sideOption == 1) {
      final double larger = math.max(om, on);
      final double smaller = math.min(om, on);
      steps.add(ChordsAndArcsStep(
        stepNumber: 4,
        ruleUsed: 'Same Side of Centre O → Subtract Distances (|MN| = ||OM| − |ON||)',
        title: 'Step 4: Subtract **\$|OM| - |ON|\$** → Distance Between Chords = **\$$roundedSame\\text{ cm}\$** ✓!',
        description:
        '• Because **AB** and **CD** lie on the **same side** of centre **O**, subtract the shorter distance from the longer distance:',
        mathLinesLaTeX: [
          '|MN| = ||OM| - |ON|| = ${fmt(larger)} - ${fmt(smaller)} = \\mathbf{$roundedSame\\text{ cm}}',
        ],
      ));
      answers['Distance Between Chords (Same Side)'] =
      '\\mathbf{$roundedSame\\text{ cm}}';
      summaryLine = '\\therefore \\; |MN| = \\mathbf{$roundedSame\\text{ cm}}';
      card3Title = 'Distance |MN|';
      card3Tex = '\\mathbf{$roundedSame\\text{ cm}}';
    } else {
      final double larger = math.max(om, on);
      final double smaller = math.min(om, on);
      steps.add(ChordsAndArcsStep(
        stepNumber: 4,
        ruleUsed: 'Compare Both Cases: Opposite Sides vs. Same Side of Centre O',
        title: 'Step 4: Opposite Sides = **\$$roundedOpp\\text{ cm}\$** | Same Side = **\$$roundedSame\\text{ cm}\$** ✓!',
        description:
        '• **Case 1 (Opposite sides of O):** Centre **O** lies between the chords, so **\$|MN| = |OM| + |ON|\$**.\n'
            '• **Case 2 (Same side of O):** Both chords lie on one side of **O**, so **\$|MN| = ||OM| - |ON||\$**.',
        mathLinesLaTeX: [
          '\\text{Opposite sides: } |MN| = ${fmt(om)} + ${fmt(on)} = \\mathbf{$roundedOpp\\text{ cm}}',
          '\\text{Same side: } |MN| = ${fmt(larger)} - ${fmt(smaller)} = \\mathbf{$roundedSame\\text{ cm}}',
        ],
      ));
      answers['Opposite Sides |MN|'] = '\\mathbf{$roundedOpp\\text{ cm}}';
      answers['Same Side |MN|'] = '\\mathbf{$roundedSame\\text{ cm}}';
      summaryLine =
      '\\text{Opposite: } \\mathbf{$roundedOpp\\text{ cm}} \\quad | \\quad \\text{Same Side: } \\mathbf{$roundedSame\\text{ cm}}';
      card3Title = 'Distance |MN|';
      card3Tex = '$roundedOpp \\text{ or } $roundedSame\\text{ cm}';
    }

    final String hTex =
        '\\textbf{Two Parallel Chords: } r = ${fmt(r)}\\text{ cm}, \\; |AB| = ${fmt(ab)}\\text{ cm}, \\; |CD| = ${fmt(cd)}\\text{ cm}';

    return ChordsAndArcsResult(
      toolMode: 1,
      ruleRecallTitle: 'Two Parallel Chords: Opposite Sides = Add, Same Side = Subtract!',
      ruleRecallBody:
      'Find the perpendicular distance of each chord from centre **O** separately (**\$|OM|\$** and **\$|ON|\$**). If the chords lie on **opposite sides** of **O**, add **\$|OM| + |ON|\$**; if on the **same side**, subtract **\$||OM| - |ON||\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, given, steps, [summaryLine]),
      steps: steps,
      canvasData: ChordsAndArcsCanvasData(
        totalSteps: steps.length,
        visualKind: ChordsAndArcsVisualKind.parallelChordsBoard,
        radius: r,
        chord1Length: ab,
        chord1Distance: om,
        radiusLabel: '${fmt(r)} cm',
        chord1Label: '${fmt(ab)} cm',
        distance1Label: '${fmt(om)} cm',
        chord2Length: cd,
        chord2Distance: on,
        chord2OppositeSide: sideOption != 1,
        chord2Label: '${fmt(cd)} cm',
        distance2Label: '${fmt(on)} cm',
        chordHighlightSteps: const [1],
        perpHighlightSteps: const [2, 4],
        secondChordHighlightSteps: const [3, 4],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '|OM| = ${fmt(om)}\\text{ cm}, \\; |ON| = ${fmt(on)}\\text{ cm} \\implies $summaryLine',
        card1Title: 'Distance |OM|',
        card1LaTeX: '${fmt(om)}\\text{ cm}',
        card2Title: 'Distance |ON|',
        card2LaTeX: '${fmt(on)}\\text{ cm}',
        card3Title: card3Title,
        card3LaTeX: card3Tex,
        bottomSummaryLaTeX: summaryLine,
      ),
    );
  }

  // ===========================================================================
  // MODE 2: COMPARE TWO INDEPENDENT CHORDS IN ONE CIRCLE (EXERCISE 2a Q11)
  // ===========================================================================

  static ChordsAndArcsResult _solveTwoSeparateChords({
    required int roundingOption,
    required String radiusRaw,
    required String chord1Raw,
    required String chord2Raw,
  }) {
    final double r = _parsePositive(radiusRaw, 'Radius r');
    final double ab = _parsePositive(chord1Raw, 'Chord |AB|');
    final double cd = _parsePositive(chord2Raw, 'Chord |CD|');
    final double diameter = 2.0 * r;

    if (ab > diameter + _eps || cd > diameter + _eps) {
      throw FormatException(
        'Each chord must be less than or equal to the diameter (${fmt(diameter)} cm).',
      );
    }

    final double am = ab / 2.0;
    final double cn = cd / 2.0;
    final double omSq = math.max(0.0, r * r - am * am);
    final double onSq = math.max(0.0, r * r - cn * cn);
    final double om = math.sqrt(omSq);
    final double on = math.sqrt(onSq);

    final _SurdForm omSurd = simplifyRadical(omSq);
    final _SurdForm onSurd = simplifyRadical(onSq);
    final String roundedOm = formatRounded(om, roundingOption);
    final String roundedOn = formatRounded(on, roundingOption);

    final given = <String>[
      'Radius of circle, r = ${fmt(r)} cm',
      'First chord, |AB| = ${fmt(ab)} cm',
      'Second chord, |CD| = ${fmt(cd)} cm',
    ];

    final String comparisonNote = (ab - cd).abs() < _eps
        ? 'Since |AB| = |CD| = ${fmt(ab)} cm, both chords are equidistant from centre O (|OM| = |ON| = $roundedOm cm).'
        : (ab > cd
        ? 'Chord AB (${fmt(ab)} cm) is longer than chord CD (${fmt(cd)} cm), so AB lies closer to centre O ($roundedOm cm < $roundedOn cm).'
        : 'Chord CD (${fmt(cd)} cm) is longer than chord AB (${fmt(ab)} cm), so CD lies closer to centre O ($roundedOn cm < $roundedOm cm).');

    final steps = <ChordsAndArcsStep>[
      ChordsAndArcsStep(
        stepNumber: 1,
        ruleUsed: 'Converse Rule 1: Perpendicular from Centre Bisects Each Chord',
        title: 'Step 1: Bisect Both Chords (**\$|AM| = ${fmt(am)}\\text{ cm}\$**, **\$|CN| = ${fmt(cn)}\\text{ cm}\$**)!',
        description:
        '• Draw **\$\\overline{OM} \\perp \\overline{AB}\$** and **\$\\overline{ON} \\perp \\overline{CD}\$** from centre **O**. Each perpendicular divides its chord into two equal halves:',
        mathLinesLaTeX: [
          '|AM| = \\frac{|AB|}{2} = \\frac{${fmt(ab)}}{2} = \\mathbf{${fmt(am)}\\text{ cm}}',
          '|CN| = \\frac{|CD|}{2} = \\frac{${fmt(cd)}}{2} = \\mathbf{${fmt(cn)}\\text{ cm}}',
        ],
        isRuleRecall: true,
      ),
      ChordsAndArcsStep(
        stepNumber: 2,
        ruleUsed: 'Pythagoras’ Theorem in Right-Angled △OMA',
        title: 'Step 2: Find Distance **\$|OM|\$** of Chord **AB** → **\$$roundedOm\\text{ cm}\$**!',
        description:
        '• In right-angled **\$\\triangle OMA\$**, hypotenuse **\$|OA| = ${fmt(r)}\\text{ cm}\$** and half-chord **\$|AM| = ${fmt(am)}\\text{ cm}\$**:',
        mathLinesLaTeX: [
          '|OA|^2 = |OM|^2 + |AM|^2 \\quad (\\text{Pythagoras\' Theorem})',
          '${fmt(r)}^2 = |OM|^2 + ${fmt(am)}^2',
          '|OM|^2 = ${fmt(r * r)} - ${fmt(am * am)} = ${fmt(omSq)}',
          '|OM| = \\sqrt{${fmt(omSq)}} = ${omSurd.latex}\\text{ cm} \\approx \\mathbf{$roundedOm\\text{ cm}}',
        ],
      ),
      ChordsAndArcsStep(
        stepNumber: 3,
        ruleUsed: 'Pythagoras’ Theorem in Right-Angled △ONC',
        title: 'Step 3: Find Distance **\$|ON|\$** of Chord **CD** → **\$$roundedOn\\text{ cm}\$** ✓!',
        description:
        '• In right-angled **\$\\triangle ONC\$**, hypotenuse **\$|OC| = ${fmt(r)}\\text{ cm}\$** and half-chord **\$|CN| = ${fmt(cn)}\\text{ cm}\$**.\n'
            '• $comparisonNote',
        mathLinesLaTeX: [
          '|OC|^2 = |ON|^2 + |CN|^2 \\quad (\\text{Pythagoras\' Theorem})',
          '${fmt(r)}^2 = |ON|^2 + ${fmt(cn)}^2',
          '|ON|^2 = ${fmt(r * r)} - ${fmt(cn * cn)} = ${fmt(onSq)}',
          '|ON| = \\sqrt{${fmt(onSq)}} = ${onSurd.latex}\\text{ cm} \\approx \\mathbf{$roundedOn\\text{ cm}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Distances of Chords from Centre: } r = ${fmt(r)}\\text{ cm}, \\; |AB| = ${fmt(ab)}\\text{ cm}, \\; |CD| = ${fmt(cd)}\\text{ cm}';

    return ChordsAndArcsResult(
      toolMode: 2,
      ruleRecallTitle: 'Equal Chords Are Equidistant from the Centre — Longer Chords Lie Closer!',
      ruleRecallBody:
      'In the same circle, equal chords are the exact same distance from centre **O**, while a longer chord always has a smaller perpendicular distance from **O**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Distance |OM| (Chord AB)':
        '${omSurd.latex}\\text{ cm} \\approx \\mathbf{$roundedOm\\text{ cm}}',
        'Distance |ON| (Chord CD)':
        '${onSurd.latex}\\text{ cm} \\approx \\mathbf{$roundedOn\\text{ cm}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; |OM| \\approx \\mathbf{$roundedOm\\text{ cm}}, \\quad |ON| \\approx \\mathbf{$roundedOn\\text{ cm}}',
      ]),
      steps: steps,
      canvasData: ChordsAndArcsCanvasData(
        totalSteps: steps.length,
        visualKind: ChordsAndArcsVisualKind.twoSeparateChordsBoard,
        radius: r,
        chord1Length: ab,
        chord1Distance: om,
        radiusLabel: '${fmt(r)} cm',
        chord1Label: '${fmt(ab)} cm',
        distance1Label: '$roundedOm cm',
        chord2Length: cd,
        chord2Distance: on,
        chord2Label: '${fmt(cd)} cm',
        distance2Label: '$roundedOn cm',
        chordHighlightSteps: const [1],
        perpHighlightSteps: const [2],
        secondChordHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '|OM| \\approx \\mathbf{$roundedOm\\text{ cm}}, \\quad |ON| \\approx \\mathbf{$roundedOn\\text{ cm}}',
        card1Title: 'Circle Radius r',
        card1LaTeX: '${fmt(r)}\\text{ cm}',
        card2Title: 'Distance |OM|',
        card2LaTeX: '\\mathbf{$roundedOm\\text{ cm}}',
        card3Title: 'Distance |ON|',
        card3LaTeX: '\\mathbf{$roundedOn\\text{ cm}}',
        bottomSummaryLaTeX:
        '|OM| \\approx \\mathbf{$roundedOm\\text{ cm}} \\quad | \\quad |ON| \\approx \\mathbf{$roundedOn\\text{ cm}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: INSCRIBED ISOSCELES TRIANGLE ABC (EXERCISE 2a Q6)
  // ===========================================================================

  static ChordsAndArcsResult _solveInscribedIsosceles({
    required int roundingOption,
    required String equalSideRaw,
    required String baseRaw,
  }) {
    final double s = _parsePositive(equalSideRaw, 'Equal Side |AB| = |BC|');
    final double b = _parsePositive(baseRaw, 'Base Chord |AC|');

    if (2.0 * s <= b + _eps) {
      throw FormatException(
        'Triangle inequality violated: The sum of the two equal sides (${fmt(2 * s)} cm) must be strictly greater than the base (${fmt(b)} cm).',
      );
    }

    final double halfBase = b / 2.0;
    final double hSq = s * s - halfBase * halfBase;
    final double h = math.sqrt(hSq);
    final _SurdForm hSurd = simplifyRadical(hSq);

    final double sSq = s * s;
    final double r = sSq / (2.0 * h);
    final double om = (h - r).abs();

    final String roundedH = formatRounded(h, roundingOption);
    final String roundedR = formatRounded(r, roundingOption);

    final given = <String>[
      'Inscribed isosceles △ABC with vertices A, B, C on the circle',
      'Equal sides: |AB| = |BC| = ${fmt(s)} cm',
      'Base chord: |AC| = ${fmt(b)} cm',
    ];

    final steps = <ChordsAndArcsStep>[
      ChordsAndArcsStep(
        stepNumber: 1,
        ruleUsed: 'Symmetry of Isosceles △ & Rule 2 (Perp. Bisector Passes Through O)',
        title: 'Step 1: Drop Altitude **BM ⊥ AC** (**\$|AM| = ${fmt(halfBase)}\\text{ cm}\$**) Passing Through Centre **O**!',
        description:
        '• Draw altitude **BM** from apex **B** perpendicular to base **AC** at **M**.\n'
            '• Because **\$\\triangle ABC\$** is isosceles (**\$|AB| = |BC|\$**), **BM** bisects **AC** (**\$|AM| = |MC| = ${fmt(halfBase)}\\text{ cm}\$**), and by **Rule 2 of Theorem 10**, the perpendicular bisector **BM** passes straight through centre **O**!',
        mathLinesLaTeX: [
          '\\overline{BM} \\perp \\overline{AC} \\implies |AM| = |MC| = \\frac{${fmt(b)}}{2} = \\mathbf{${fmt(halfBase)}\\text{ cm}}',
          '\\text{Centre } O \\text{ lies on line } \\overline{BM}.',
        ],
        isRuleRecall: true,
      ),
      ChordsAndArcsStep(
        stepNumber: 2,
        ruleUsed: 'Pythagoras’ Theorem in Right-Angled △ABM',
        title: 'Step 2 (Part a): Calculate Height **\$|BM| = $roundedH\\text{ cm}\$**!',
        description:
        '• In right-angled **\$\\triangle ABM\$** (**\$\\angle AMB = 90^\\circ\$**), hypotenuse **\$|AB| = ${fmt(s)}\\text{ cm}\$** and base **\$|AM| = ${fmt(halfBase)}\\text{ cm}\$**:',
        mathLinesLaTeX: [
          '|AB|^2 = |BM|^2 + |AM|^2',
          '${fmt(s)}^2 = |BM|^2 + ${fmt(halfBase)}^2',
          '|BM|^2 = ${fmt(sSq)} - ${fmt(halfBase * halfBase)} = ${fmt(hSq)}',
          hSurd.isExactInteger
              ? '|BM| = \\sqrt{${fmt(hSq)}} = \\mathbf{${hSurd.latex}\\text{ cm}}'
              : '|BM| = \\sqrt{${fmt(hSq)}} = ${hSurd.latex}\\text{ cm} \\approx \\mathbf{$roundedH\\text{ cm}}',
        ],
      ),
      ChordsAndArcsStep(
        stepNumber: 3,
        ruleUsed: 'Pythagoras’ Theorem in Right-Angled △AOM with |OM| = |BM| − r',
        title: 'Step 3 (Part b): Expand **\$r^2 = (${fmt(h)} - r)^2 + ${fmt(halfBase)}^2\$** to Find Radius **r** ✓!',
        description:
        '• Join radius **\$|OA| = r\$** and note **\$|OB| = r\$**, so **\$|OM| = |BM| - |OB| = ${fmt(h)} - r\$**.\n'
            '• Expand **\$(${fmt(h)} - r)^2 = ${fmt(hSq)} - ${fmt(2 * h)}r + r^2\$**, cancel **\$r^2\$** on both sides, and divide:',
        mathLinesLaTeX: [
          'r^2 = (${fmt(h)} - r)^2 + ${fmt(halfBase)}^2',
          'r^2 = ${fmt(hSq)} - ${fmt(2 * h)}r + r^2 + ${fmt(halfBase * halfBase)}',
          '${fmt(2 * h)}r = ${fmt(hSq)} + ${fmt(halfBase * halfBase)} = ${fmt(sSq)}',
          'r = \\frac{${fmt(sSq)}}{${fmt(2 * h)}} = ${fmt(r, decimals: 4)}\\text{ cm} \\approx \\mathbf{$roundedR\\text{ cm}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Inscribed Isosceles } \\triangle ABC: |AB|=|BC|=${fmt(s)}\\text{ cm}, \\; |AC|=${fmt(b)}\\text{ cm}';

    return ChordsAndArcsResult(
      toolMode: 3,
      ruleRecallTitle: 'Inscribed Isosceles △ABC: Altitude BM Passes Through Circle Centre O!',
      ruleRecallBody:
      'Because **\$|AB| = |BC|\$**, the perpendicular bisector **BM** of base chord **AC** passes right through centre **O**, giving **\$|OM| = |BM| - r\$** in right-angled **\$\\triangle AOM\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        '(a) Height |BM|': '\\mathbf{$roundedH\\text{ cm}}',
        '(b) Circle Radius r': '\\mathbf{$roundedR\\text{ cm}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\text{(a) } |BM| = \\mathbf{$roundedH\\text{ cm}}, \\quad \\text{(b) } r \\approx \\mathbf{$roundedR\\text{ cm}}',
      ]),
      steps: steps,
      canvasData: ChordsAndArcsCanvasData(
        totalSteps: steps.length,
        visualKind: ChordsAndArcsVisualKind.inscribedTriangleBoard,
        radius: r,
        chord1Length: b,
        chord1Distance: om,
        chord1StartLabel: 'A',
        chord1EndLabel: 'C',
        chord1MidLabel: 'M',
        apexLabel: 'B',
        radiusLabel: '$roundedR cm',
        sideLabel: '${fmt(s)} cm',
        baseLabel: '${fmt(b)} cm',
        heightLabel: '$roundedH cm',
        chordHighlightSteps: const [1],
        perpHighlightSteps: const [2],
        radiiHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{(a) Height } |BM| = \\mathbf{$roundedH\\text{ cm}} \\quad | \\quad \\text{(b) Radius } r \\approx \\mathbf{$roundedR\\text{ cm}}',
        card1Title: 'Half-Base |AM|',
        card1LaTeX: '${fmt(halfBase)}\\text{ cm}',
        card2Title: '(a) Height |BM|',
        card2LaTeX: '\\mathbf{$roundedH\\text{ cm}}',
        card3Title: '(b) Radius r',
        card3LaTeX: '\\mathbf{$roundedR\\text{ cm}}',
        bottomSummaryLaTeX:
        '\\text{(a) } |BM| = \\mathbf{$roundedH\\text{ cm}} \\quad | \\quad \\text{(b) } r \\approx \\mathbf{$roundedR\\text{ cm}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: INSCRIBED EQUILATERAL TRIANGLE (EXERCISE 2a Q10)
  // ===========================================================================

  static ChordsAndArcsResult _solveInscribedEquilateral({
    required int roundingOption,
    required String sideRaw,
  }) {
    final double s = _parsePositive(sideRaw, 'Equilateral Triangle Side s');
    final double halfS = s / 2.0;
    final double hSq = s * s - halfS * halfS;
    final double h = math.sqrt(hSq);
    final double om = h / 3.0;
    final double r = (2.0 * h) / 3.0;

    final String roundedOm = formatRounded(om, roundingOption);
    final String roundedR = formatRounded(r, roundingOption);

    final given = <String>[
      'Inscribed equilateral △ABC with all sides equal: |AB| = |BC| = |AC| = ${fmt(s)} cm',
      'All interior angles of △ABC equal 60°',
    ];

    final steps = <ChordsAndArcsStep>[
      ChordsAndArcsStep(
        stepNumber: 1,
        ruleUsed: 'Perpendicular from Centre Bisects Side & Radius Bisects 60° Angle',
        title: 'Step 1: Drop **OM ⊥ AC** (**\$|AM| = ${fmt(halfS)}\\text{ cm}\$**) and Join Radius **OA** (**\$\\angle OAM = 30^\\circ\$**)!',
        description:
        '• Draw **\$\\overline{OM} \\perp \\overline{AC}\$** from centre **O**. By Converse Rule 1 of Theorem 10, **M** bisects **AC** (**\$|AM| = ${fmt(s)} \\div 2 = ${fmt(halfS)}\\text{ cm}\$**).\n'
            '• By symmetry of an equilateral triangle, radius **OA** bisects the **\$60^\\circ\$** angle at **A**, giving **\$\\angle OAM = 30^\\circ\$**.',
        mathLinesLaTeX: [
          '|AM| = \\frac{${fmt(s)}}{2} = \\mathbf{${fmt(halfS)}\\text{ cm}}, \\quad \\angle OAM = \\frac{60^\\circ}{2} = 30^\\circ, \\quad \\angle AMO = 90^\\circ',
        ],
        isRuleRecall: true,
      ),
      ChordsAndArcsStep(
        stepNumber: 2,
        ruleUsed: 'Trigonometry in 30°-60°-90° △AMO (tan 30° = |OM| ÷ |AM|)',
        title: 'Step 2: Solve for Distance **\$|OM| = \\frac{${fmt(halfS)}\\sqrt{3}}{3}\\text{ cm} \\approx $roundedOm\\text{ cm}\$** ✓!',
        description:
        '• In right-angled **\$\\triangle AMO\$**, use **\$\\tan 30^\\circ = \\frac{|OM|}{|AM|} = \\frac{1}{\\sqrt{3}}\$** (equivalently **\$|OM| = \\frac{1}{3}|BM|\$** of the triangle’s altitude):',
        mathLinesLaTeX: [
          '\\tan 30^\\circ = \\frac{|OM|}{|AM|} \\implies |OM| = ${fmt(halfS)} \\times \\frac{1}{\\sqrt{3}} = \\frac{${fmt(halfS)}}{\\sqrt{3}}',
          '|OM| = \\frac{${fmt(halfS)}\\sqrt{3}}{3}\\text{ cm} \\approx \\mathbf{$roundedOm\\text{ cm}}',
          '\\text{Circle Radius } r = 2|OM| = \\frac{${fmt(s)}\\sqrt{3}}{3}\\text{ cm} \\approx $roundedR\\text{ cm}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Inscribed Equilateral } \\triangle ABC: \\text{Side } s = ${fmt(s)}\\text{ cm}';

    return ChordsAndArcsResult(
      toolMode: 4,
      ruleRecallTitle: 'Inscribed Equilateral △: Distance from Centre to Any Side = s√3 / 6!',
      ruleRecallBody:
      'Dropping **\$\\overline{OM} \\perp \\overline{AC}\$** creates a **\$30^\\circ\\text{-}60^\\circ\\text{-}90^\\circ\$** right triangle **\$\\triangle AMO\$** with **\$|AM| = \\frac{s}{2}\$** and **\$\\angle OAM = 30^\\circ\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Distance from Centre (|OM|)':
        '\\frac{${fmt(halfS)}\\sqrt{3}}{3}\\text{ cm} \\approx \\mathbf{$roundedOm\\text{ cm}}',
        'Circumradius (r = |OA|)':
        '\\frac{${fmt(s)}\\sqrt{3}}{3}\\text{ cm} \\approx $roundedR\\text{ cm}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; |OM| = \\frac{${fmt(halfS)}\\sqrt{3}}{3}\\text{ cm} \\approx \\mathbf{$roundedOm\\text{ cm}}',
      ]),
      steps: steps,
      canvasData: ChordsAndArcsCanvasData(
        totalSteps: steps.length,
        visualKind: ChordsAndArcsVisualKind.inscribedTriangleBoard,
        radius: r,
        chord1Length: s,
        chord1Distance: om,
        chord1StartLabel: 'A',
        chord1EndLabel: 'C',
        chord1MidLabel: 'M',
        apexLabel: 'B',
        radiusLabel: '$roundedR cm',
        sideLabel: '${fmt(s)} cm',
        baseLabel: '${fmt(s)} cm',
        heightLabel: '$roundedOm cm',
        chordHighlightSteps: const [1],
        perpHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '|OM| = ${fmt(halfS)} \\tan 30^\\circ = \\frac{${fmt(halfS)}\\sqrt{3}}{3}\\text{ cm} \\approx \\mathbf{$roundedOm\\text{ cm}}',
        card1Title: 'Side Length s',
        card1LaTeX: '${fmt(s)}\\text{ cm}',
        card2Title: 'Half-Side |AM|',
        card2LaTeX: '${fmt(halfS)}\\text{ cm}',
        card3Title: 'Distance |OM|',
        card3LaTeX: '\\mathbf{$roundedOm\\text{ cm}}',
        bottomSummaryLaTeX:
        '\\therefore \\; |OM| = \\frac{${fmt(halfS)}\\sqrt{3}}{3}\\text{ cm} \\approx \\mathbf{$roundedOm\\text{ cm}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 5: ALGEBRAIC EXPRESSIONS & FORMAL TEXTBOOK THEOREM PROOFS
  // ===========================================================================

  static ChordsAndArcsResult _solveFormulaOrProof({
    required int variant,
    required String sym1Raw,
    required String sym2Raw,
  }) {
    final String rSym = sym1Raw.trim().isEmpty ? 'r' : sym1Raw.trim();
    final String sSym = sym2Raw.trim().isEmpty
        ? (variant == 0 ? 'a' : 'c')
        : sym2Raw.trim();

    // Variant 0: Exercise 2a Q7 (Fig. 2.8) — |AO| = r, |OM| = a -> |AB|
    if (variant == 0) {
      final steps = <ChordsAndArcsStep>[
        ChordsAndArcsStep(
          stepNumber: 1,
          ruleUsed: 'Converse Rule 1: Perpendicular from Centre Bisects Chord',
          title: 'Step 1: Relate Full Chord **|AB|** to Half-Chord **|AM|** (**\$|AB| = 2|AM|\$**)!',
          description:
          '• Because **\$\\overline{OM} \\perp \\overline{AB}\$** from centre **O**, point **M** bisects chord **AB** (**\$|AM| = |MB|\$**):',
          mathLinesLaTeX: [
            '\\overline{OM} \\perp \\overline{AB} \\implies \\angle AMO = 90^\\circ \\text{ and } |AB| = 2|AM|',
          ],
          isRuleRecall: true,
        ),
        ChordsAndArcsStep(
          stepNumber: 2,
          ruleUsed: 'Pythagoras’ Theorem in Right-Angled △AMO',
          title: 'Step 2: Solve for **\$|AM| = \\sqrt{$rSym^2 - $sSym^2}\$**!',
          description:
          '• In right-angled **\$\\triangle AMO\$**, hypotenuse **\$|AO| = $rSym\$** and perpendicular **\$|OM| = $sSym\$**:',
          mathLinesLaTeX: [
            '|AO|^2 = |OM|^2 + |AM|^2',
            '$rSym^2 = $sSym^2 + |AM|^2',
            '|AM|^2 = $rSym^2 - $sSym^2',
            '|AM| = \\sqrt{$rSym^2 - $sSym^2}',
          ],
        ),
        ChordsAndArcsStep(
          stepNumber: 3,
          ruleUsed: 'Multiply by 2 for Full Chord Length',
          title: 'Step 3: Double **|AM|** → **\$|AB| = 2\\sqrt{$rSym^2 - $sSym^2}\$** ✓!',
          description:
          '• Substitute **\$|AM| = \\sqrt{$rSym^2 - $sSym^2}\$** into **\$|AB| = 2|AM|\$**:',
          mathLinesLaTeX: [
            '|AB| = 2|AM| = \\mathbf{2\\sqrt{$rSym^2 - $sSym^2}}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Algebraic Chord Formula: } |AO| = $rSym, \\; |OM| = $sSym \\implies |AB| = \\mathbf{2\\sqrt{$rSym^2 - $sSym^2}}';

      final List<String> givenAlg1 = [
        'Circle with centre O and chord AB',
        'Radius |AO| = $rSym and perpendicular |OM| = $sSym',
      ];

      return ChordsAndArcsResult(
        toolMode: 5,
        ruleRecallTitle: 'Symbolic Chord Formula: Expressing |AB| in Terms of r and a!',
        ruleRecallBody:
        'Apply Pythagoras’ theorem in **\$\\triangle AMO\$** first to get **\$|AM| = \\sqrt{$rSym^2 - $sSym^2}\$**, then multiply by **2** because **M** bisects **AB**!',
        givenSummaryItems: givenAlg1,
        finalAnswersLaTeX: {
          'Half-Chord |AM|': '\\sqrt{$rSym^2 - $sSym^2}',
          'Full Chord |AB|': '\\mathbf{2\\sqrt{$rSym^2 - $sSym^2}}',
        },
        workingsLaTeX: _buildProtocol(hTex, givenAlg1, steps, [
          '\\therefore \\; |AB| = \\mathbf{2\\sqrt{$rSym^2 - $sSym^2}}',
        ]),
        steps: steps,
        canvasData: ChordsAndArcsCanvasData(
          totalSteps: steps.length,
          visualKind: ChordsAndArcsVisualKind.singleChordRightTriangleBoard,
          radius: 10,
          chord1Length: 16,
          chord1Distance: 6,
          radiusLabel: rSym,
          chord1Label: '2√($rSym² - $sSym²)',
          distance1Label: sSym,
          halfChord1Label: '√($rSym² - $sSym²)',
          showSecondRadius: false,
          chordHighlightSteps: const [1, 3],
          radiiHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '|AM| = \\sqrt{$rSym^2 - $sSym^2} \\implies |AB| = \\mathbf{2\\sqrt{$rSym^2 - $sSym^2}}',
          card1Title: 'Radius |AO|',
          card1LaTeX: rSym,
          card2Title: 'Distance |OM|',
          card2LaTeX: sSym,
          card3Title: 'Chord |AB|',
          card3LaTeX: '\\mathbf{2\\sqrt{$rSym^2 - $sSym^2}}',
          bottomSummaryLaTeX:
          '\\therefore \\; |AB| = \\mathbf{2\\sqrt{$rSym^2 - $sSym^2}}',
        ),
      );
    }

    // Variant 1: Express Distance |OM| in Terms of Radius r and Chord c
    if (variant == 1) {
      final steps = <ChordsAndArcsStep>[
        ChordsAndArcsStep(
          stepNumber: 1,
          ruleUsed: 'Theorem 10: Mid-point M Gives |AM| = c / 2 & ∠AMO = 90°',
          title: 'Step 1: Halve Chord **$sSym** (**\$|AM| = \\frac{$sSym}{2}\$**) & Set Up Pythagoras!',
          description:
          '• Let **M** be the mid-point of chord **AB** (**\$|AB| = $sSym\$**). Then **\$|AM| = \\frac{$sSym}{2}\$** and **\$\\angle AMO = 90^\\circ\$**.',
          mathLinesLaTeX: [
            '|AM| = \\frac{$sSym}{2}, \\quad \\angle AMO = 90^\\circ',
            '$rSym^2 = |OM|^2 + \\left(\\frac{$sSym}{2}\\right)^2 = |OM|^2 + \\frac{$sSym^2}{4}',
          ],
          isRuleRecall: true,
        ),
        ChordsAndArcsStep(
          stepNumber: 2,
          ruleUsed: 'Isolate |OM| and Take Square Root',
          title: 'Step 2: Solve for **\$|OM| = \\frac{\\sqrt{4$rSym^2 - $sSym^2}}{2}\$** ✓!',
          description:
          '• Subtract **\$\\frac{$sSym^2}{4}\$** from **\$$rSym^2\$**, write over common denominator **4**, and take the positive square root:',
          mathLinesLaTeX: [
            '|OM|^2 = $rSym^2 - \\frac{$sSym^2}{4} = \\frac{4$rSym^2 - $sSym^2}{4}',
            '|OM| = \\sqrt{\\frac{4$rSym^2 - $sSym^2}{4}} = \\mathbf{\\frac{\\sqrt{4$rSym^2 - $sSym^2}}{2}}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Algebraic Distance Formula: } |AO| = $rSym, \\; |AB| = $sSym \\implies |OM| = \\mathbf{\\frac{\\sqrt{4$rSym^2 - $sSym^2}}{2}}';

      final List<String> givenAlg2 = [
        'Circle with centre O, radius |AO| = $rSym, and chord |AB| = $sSym',
      ];

      return ChordsAndArcsResult(
        toolMode: 5,
        ruleRecallTitle: 'Symbolic Distance Formula: Expressing |OM| in Terms of r and c!',
        ruleRecallBody:
        'Substitute **\$|AM| = \\frac{$sSym}{2}\$** into **\$r^2 = |OM|^2 + |AM|^2\$** and simplify the square root!',
        givenSummaryItems: givenAlg2,
        finalAnswersLaTeX: {
          'Distance |OM|':
          '\\mathbf{\\frac{\\sqrt{4$rSym^2 - $sSym^2}}{2}}',
        },
        workingsLaTeX: _buildProtocol(hTex, givenAlg2, steps, [
          '\\therefore \\; |OM| = \\mathbf{\\frac{\\sqrt{4$rSym^2 - $sSym^2}}{2}}',
        ]),
        steps: steps,
        canvasData: ChordsAndArcsCanvasData(
          totalSteps: steps.length,
          visualKind: ChordsAndArcsVisualKind.singleChordRightTriangleBoard,
          radius: 10,
          chord1Length: 16,
          chord1Distance: 6,
          radiusLabel: rSym,
          chord1Label: sSym,
          distance1Label: '½√(4$rSym² - $sSym²)',
          halfChord1Label: '$sSym/2',
          showSecondRadius: false,
          chordHighlightSteps: const [1],
          perpHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '|OM| = \\sqrt{$rSym^2 - \\left(\\frac{$sSym}{2}\\right)^2} = \\mathbf{\\frac{\\sqrt{4$rSym^2 - $sSym^2}}{2}}',
          card1Title: 'Radius |AO|',
          card1LaTeX: rSym,
          card2Title: 'Chord |AB|',
          card2LaTeX: sSym,
          card3Title: 'Distance |OM|',
          card3LaTeX: '\\mathbf{\\frac{\\sqrt{4$rSym^2 - $sSym^2}}{2}}',
          bottomSummaryLaTeX:
          '\\therefore \\; |OM| = \\mathbf{\\frac{\\sqrt{4$rSym^2 - $sSym^2}}{2}}',
        ),
      );
    }

    // Variant 2: Theorem 10 Formal Proof (SSS Congruence)
    if (variant == 2) {
      final steps = <ChordsAndArcsStep>[
        const ChordsAndArcsStep(
          stepNumber: 1,
          ruleUsed: 'Construction: Join Radii OA and OB',
          title: 'Step 1: Join **OA** and **OB** to Form **△AMO** and **△BMO**!',
          description:
          '• **Given:** Circle with centre **O**, chord **AB**, and point **M** on **AB** such that **\$|AM| = |MB|\$**.\n'
              '• **To Prove:** **\$\\angle AMO = \\angle BMO = 90^\\circ\$**.\n'
              '• **Construction:** Join radii **\$\\overline{OA}\$** and **\$\\overline{OB}\$**.',
          mathLinesLaTeX: [
            '\\text{Join } \\overline{OA} \\text{ and } \\overline{OB} \\text{ to form } \\triangle AMO \\text{ and } \\triangle BMO.',
          ],
          isRuleRecall: true,
        ),
        const ChordsAndArcsStep(
          stepNumber: 2,
          ruleUsed: 'SSS Congruence (Radii, Given Mid-point, Common Side)',
          title: 'Step 2: Prove **\$\\triangle AMO \\equiv \\triangle BMO\$** (SSS) → **\$\\angle AMO = \\angle BMO\$**!',
          description:
          '• Compare the three pairs of sides in **\$\\triangle AMO\$** and **\$\\triangle BMO\$**:\n'
              '  1. **\$|OA| = |OB|\$** *(radii of the same circle)*\n'
              '  2. **\$|AM| = |MB|\$** *(given: M is the mid-point of AB)*\n'
              '  3. **\$|OM| = |OM|\$** *(common side)*',
          mathLinesLaTeX: [
            '\\triangle AMO \\equiv \\triangle BMO \\quad (\\text{SSS})',
            '\\therefore \\; \\angle AMO = \\angle BMO \\quad (\\text{matching angles of congruent } \\triangle\\text{s})',
          ],
        ),
        const ChordsAndArcsStep(
          stepNumber: 3,
          ruleUsed: 'Adjacent Angles on a Straight Line Sum to 180°',
          title: 'Step 3: Use **\$\\angle AMO + \\angle BMO = 180^\\circ\$** → **\$90^\\circ\$** Each ✓!',
          description:
          '• Since **AMB** is a straight chord, **\$\\angle AMO + \\angle BMO = 180^\\circ\$** *(angles on a straight line)*. Because the two angles are equal, divide **\$180^\\circ\$** by **2**:',
          mathLinesLaTeX: [
            '\\angle AMO + \\angle BMO = 180^\\circ \\quad (\\text{angles on a straight line})',
            '\\therefore \\; \\angle AMO = \\angle BMO = \\frac{180^\\circ}{2} = \\mathbf{90^\\circ} \\quad (\\text{Proved})',
          ],
        ),
      ];

      const String hTex =
          '\\textbf{Theorem 10 Proof: } |AM| = |MB| \\implies \\angle AMO = \\angle BMO = \\mathbf{90^\\circ}';

      const List<String> givenThm10 = [
        'Given: Circle centre O, chord AB, and mid-point M (|AM| = |MB|)',
        'To Prove: ∠AMO = ∠BMO = 90°',
      ];

      return ChordsAndArcsResult(
        toolMode: 5,
        ruleRecallTitle: 'Theorem 10: Mid-point of a Chord',
        ruleRecallBody:
        'A straight line drawn from the centre of a circle to bisect a chord, which is not a diameter, is at right angles to the chord.',
        givenSummaryItems: givenThm10,
        finalAnswersLaTeX: const {
          'Congruence Used': '\\triangle AMO \\equiv \\triangle BMO \\; (\\text{SSS})',
          'Conclusion': '\\mathbf{\\angle AMO = \\angle BMO = 90^\\circ}',
        },
        workingsLaTeX: _buildProtocol(hTex, givenThm10, steps, const [
          '\\therefore \\; \\angle AMO = \\angle BMO = \\mathbf{90^\\circ} \\quad (\\text{Q.E.D.})',
        ]),
        steps: steps,
        canvasData: const ChordsAndArcsCanvasData(
          totalSteps: 3,
          visualKind: ChordsAndArcsVisualKind.singleChordRightTriangleBoard,
          radius: 10,
          chord1Length: 14,
          chord1Distance: 7.14,
          radiusLabel: 'r',
          chord1Label: 'chord AB',
          distance1Label: 'OM',
          halfChord1Label: 'AM = MB',
          radiiHighlightSteps: [1, 2],
          chordHighlightSteps: [2],
          perpHighlightSteps: [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '\\triangle AMO \\equiv \\triangle BMO \\; (\\text{SSS}) \\implies \\angle AMO = \\angle BMO = \\mathbf{90^\\circ}',
          card1Title: 'Given',
          card1LaTeX: '|AM| = |MB|',
          card2Title: 'Congruence',
          card2LaTeX: '\\text{SSS}',
          card3Title: 'Proved Angle',
          card3LaTeX: '\\mathbf{90^\\circ}',
          bottomSummaryLaTeX:
          '\\therefore \\; \\angle AMO = \\angle BMO = \\mathbf{90^\\circ}',
        ),
      );
    }

    // Variant 3: Converse Rule 1 Proof (RHS Congruence — Exercise 2a Q12)
    if (variant == 3) {
      final steps = <ChordsAndArcsStep>[
        const ChordsAndArcsStep(
          stepNumber: 1,
          ruleUsed: 'Construction: Join Radii OA and OB',
          title: 'Step 1: Join **OA** and **OB** to Form Right-Angled **△AMO** and **△BMO**!',
          description:
          '• **Given:** Circle centre **O**, chord **AB**, and line **OM ⊥ AB** (so **\$\\angle AMO = \\angle BMO = 90^\\circ\$**).\n'
              '• **To Prove:** **\$|AM| = |MB|\$** *(M bisects chord AB)*.\n'
              '• **Construction:** Join radii **\$\\overline{OA}\$** and **\$\\overline{OB}\$**.',
          mathLinesLaTeX: [
            '\\text{Join } \\overline{OA} \\text{ and } \\overline{OB}.',
          ],
          isRuleRecall: true,
        ),
        const ChordsAndArcsStep(
          stepNumber: 2,
          ruleUsed: 'RHS Congruence (Right Angle, Hypotenuse, Side)',
          title: 'Step 2: Prove **\$\\triangle AMO \\equiv \\triangle BMO\$** (RHS) → **\$|AM| = |MB|\$** ✓!',
          description:
          '• In right-angled **\$\\triangle AMO\$** and **\$\\triangle BMO\$**:\n'
              '  1. **R:** **\$\\angle AMO = \\angle BMO = 90^\\circ\$** *(given: OM ⊥ AB)*\n'
              '  2. **H:** **\$|OA| = |OB|\$** *(hypotenuses are radii of the same circle)*\n'
              '  3. **S:** **\$|OM| = |OM|\$** *(common side)*',
          mathLinesLaTeX: [
            '\\triangle AMO \\equiv \\triangle BMO \\quad (\\text{RHS})',
            '\\therefore \\; |AM| = |MB| = \\mathbf{\\frac{1}{2}|AB|} \\quad (\\text{Proved})',
          ],
        ),
      ];

      const String hTex =
          '\\textbf{Converse Rule 1 Proof: } \\overline{OM} \\perp \\overline{AB} \\implies |AM| = |MB|';

      const List<String> givenConv1 = [
        'Given: Circle centre O, chord AB, and OM ⊥ AB (∠AMO = ∠BMO = 90°)',
        'To Prove: |AM| = |MB|',
      ];

      return ChordsAndArcsResult(
        toolMode: 5,
        ruleRecallTitle: 'Converse Rule 1: Perpendicular from Centre Bisects the Chord',
        ruleRecallBody:
        'A straight line drawn from the centre of a circle perpendicular to a chord bisects the chord.',
        givenSummaryItems: givenConv1,
        finalAnswersLaTeX: const {
          'Congruence Used': '\\triangle AMO \\equiv \\triangle BMO \\; (\\text{RHS})',
          'Conclusion': '\\mathbf{|AM| = |MB|}',
        },
        workingsLaTeX: _buildProtocol(hTex, givenConv1, steps, const [
          '\\therefore \\; |AM| = |MB| \\quad (\\text{Q.E.D.})',
        ]),
        steps: steps,
        canvasData: const ChordsAndArcsCanvasData(
          totalSteps: 2,
          visualKind: ChordsAndArcsVisualKind.singleChordRightTriangleBoard,
          radius: 10,
          chord1Length: 14,
          chord1Distance: 7.14,
          radiusLabel: 'r',
          chord1Label: 'chord AB',
          distance1Label: 'OM ⊥ AB',
          halfChord1Label: 'AM = MB',
          radiiHighlightSteps: [1],
          chordHighlightSteps: [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '\\triangle AMO \\equiv \\triangle BMO \\; (\\text{RHS}) \\implies \\mathbf{|AM| = |MB|}',
          card1Title: 'Given',
          card1LaTeX: '\\overline{OM} \\perp \\overline{AB}',
          card2Title: 'Congruence',
          card2LaTeX: '\\text{RHS}',
          card3Title: 'Proved',
          card3LaTeX: '\\mathbf{|AM| = |MB|}',
          bottomSummaryLaTeX:
          '\\therefore \\; |AM| = |MB| \\quad (\\text{Proved})',
        ),
      );
    }

    // Variant 4: Converse Rule 2 (Perpendicular Bisector Passes Through Centre)
    if (variant == 4) {
      final steps = <ChordsAndArcsStep>[
        const ChordsAndArcsStep(
          stepNumber: 1,
          ruleUsed: 'Locus of Points Equidistant from Two Endpoints A and B',
          title: 'Step 1: Since **\$|OA| = |OB| = r\$**, Centre **O** Lies on the Perpendicular Bisector of **AB**!',
          description:
          '• Both endpoints **A** and **B** lie on the circumference, so **\$|OA| = |OB| = r\$** *(radii)*.\n'
              '• Any point equidistant from **A** and **B** lies on the perpendicular bisector of **AB**; hence centre **O** lies on that line.',
          mathLinesLaTeX: [
            '|OA| = |OB| = r \\implies O \\in \\text{Perpendicular Bisector of } \\overline{AB}',
          ],
          isRuleRecall: true,
        ),
        const ChordsAndArcsStep(
          stepNumber: 2,
          ruleUsed: 'Practical Construction: Locating the Centre of Any Circle',
          title: 'Step 2: Intersect Perpendicular Bisectors of Two Non-Parallel Chords **AB** & **CD** ✓!',
          description:
          '• Draw any two non-parallel chords **AB** and **CD** and construct their perpendicular bisectors. Their intersection point is the exact centre **O** of the circle!',
          mathLinesLaTeX: [
            '\\text{Perp. Bisector of } \\overline{AB} \\cap \\text{Perp. Bisector of } \\overline{CD} = \\{O\\}',
          ],
        ),
      ];

      const String hTex =
          '\\textbf{Rule 2: } \\text{Perpendicular Bisector of Any Chord Passes Through Centre } O';

      const List<String> givenConv2 = [
        'Two non-parallel chords AB and CD in a circle with centre O',
      ];

      return ChordsAndArcsResult(
        toolMode: 5,
        ruleRecallTitle: 'Rule 2: Perpendicular Bisector of a Chord Passes Through Centre O',
        ruleRecallBody:
        'The perpendicular bisector of a chord of a circle always passes through the centre of the circle.',
        givenSummaryItems: givenConv2,
        finalAnswersLaTeX: const {
          'Geometric Locus':
          'O \\in \\text{Perp. Bisector of } \\overline{AB}',
        },
        workingsLaTeX: _buildProtocol(hTex, givenConv2, steps, const [
          '\\therefore \\; \\text{The perpendicular bisector of any chord passes through } O.',
        ]),
        steps: steps,
        canvasData: const ChordsAndArcsCanvasData(
          totalSteps: 2,
          visualKind: ChordsAndArcsVisualKind.twoSeparateChordsBoard,
          radius: 10,
          chord1Length: 14,
          chord1Distance: 7.14,
          radiusLabel: 'r',
          chord1Label: 'chord AB',
          distance1Label: 'OM',
          chord2Length: 12,
          chord2Distance: 8,
          chord2Label: 'chord CD',
          distance2Label: 'ON',
          perpHighlightSteps: [1],
          secondChordHighlightSteps: [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '\\text{Perp. bisectors of chords } \\overline{AB} \\text{ and } \\overline{CD} \\text{ meet at } O',
          card1Title: 'Chord 1',
          card1LaTeX: '\\overline{OM} \\perp \\overline{AB}',
          card2Title: 'Chord 2',
          card2LaTeX: '\\overline{ON} \\perp \\overline{CD}',
          card3Title: 'Intersection',
          card3LaTeX: '\\mathbf{\\{O\\}}',
          bottomSummaryLaTeX:
          '\\text{Perp. Bisector of } \\overline{AB} \\cap \\text{Perp. Bisector of } \\overline{CD} = \\{O\\}',
        ),
      );
    }

    // Variant 5: Concept 2.1 — Chords, Diameters, Arcs & Segments
    final steps = <ChordsAndArcsStep>[
      const ChordsAndArcsStep(
        stepNumber: 1,
        ruleUsed: 'Definitions: Chord, Diameter, Minor Arc & Major Arc',
        title: 'Step 1: Chord **AB** Splits the Circumference into **Minor Arc** and **Major Arc**!',
        description:
        '• A **chord** is a line segment joining two points on the circumference; a **diameter** is a chord passing through centre **O** (**\$d = 2r\$**).\n'
            '• Any non-diameter chord divides the circumference into a shorter **minor arc** and a longer **major arc**.',
        mathLinesLaTeX: [
          '\\text{Circumference} = \\text{Minor Arc } AB + \\text{Major Arc } AB',
        ],
        isRuleRecall: true,
      ),
      const ChordsAndArcsStep(
        stepNumber: 2,
        ruleUsed: 'Major Segment, Minor Segment & Angles in the Same Segment',
        title: 'Step 2: Chord **AB** Divides the Circle into **Major Segment** & **Minor Segment** ✓!',
        description:
        '• Inside the circle, chord **AB** cuts off a smaller **minor segment** and a larger **major segment** (containing centre **O**).\n'
            '• Points **P** and **Q** on the major arc form angles **\$A\\hat{P}B\$** and **\$A\\hat{Q}B\$** subtended by chord **AB** in the **same major segment**.',
        mathLinesLaTeX: [
          '\\text{Circle Area} = \\text{Minor Segment} + \\text{Major Segment}',
          'A\\hat{P}B = A\\hat{Q}B \\quad (\\text{angles in the same segment})',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Concept 2.1: } \\text{Chords, Diameters, Minor/Major Arcs \\& Segments}';

    const List<String> givenConcept21 = [
      'Circle with centre O and chord AB (not passing through O)',
    ];

    return ChordsAndArcsResult(
      toolMode: 5,
      ruleRecallTitle: 'Concept 2.1: Fundamental Lines & Regions of a Circle',
      ruleRecallBody:
      'A non-diameter chord divides a circle’s boundary into a **minor arc** and **major arc**, and divides its interior into a **minor segment** and **major segment**.',
      givenSummaryItems: givenConcept21,
      finalAnswersLaTeX: const {
        'Arcs Formed': '\\text{Minor Arc } AB \\& \\text{ Major Arc } AB',
        'Segments Formed': '\\text{Minor Segment } \\& \\text{ Major Segment}',
      },
      workingsLaTeX: _buildProtocol(hTex, givenConcept21, steps, const [
        '\\text{A non-diameter chord creates 2 arcs (minor/major) and 2 segments (minor/major).}',
      ]),
      steps: steps,
      canvasData: const ChordsAndArcsCanvasData(
        totalSteps: 2,
        visualKind: ChordsAndArcsVisualKind.partsOfCircleBoard,
        radius: 10,
        chord1Length: 16,
        chord1Distance: 6,
        showRightAngle1: false,
        showEqualTicks1: false,
        showSecondRadius: false,
        shadeSegments: true,
        showSameSegmentAngles: true,
        chordHighlightSteps: [1],
        secondChordHighlightSteps: [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Minor/Major Arcs on Circumference } \\& \\text{ Minor/Major Segments Inside}',
        card1Title: 'Longest Chord',
        card1LaTeX: '\\text{Diameter } (2r)',
        card2Title: 'Arcs',
        card2LaTeX: '\\text{Minor \\& Major}',
        card3Title: 'Segments',
        card3LaTeX: '\\text{Minor \\& Major}',
        bottomSummaryLaTeX:
        'A\\hat{P}B = A\\hat{Q}B \\quad (\\text{angles subtended by chord } AB \\text{ in the same segment})',
      ),
    );
  }
}

class _SurdForm {
  final int outside;
  final int inside;
  final int denominator;
  final String latex;
  final bool isExactInteger;
  final bool wasSimplified;

  const _SurdForm({
    required this.outside,
    required this.inside,
    required this.denominator,
    required this.latex,
    required this.isExactInteger,
    required this.wasSimplified,
  });
}