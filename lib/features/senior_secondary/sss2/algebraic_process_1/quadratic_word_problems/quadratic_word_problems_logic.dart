import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'quadratic_word_problems_models.dart';

class QuadraticWordProblemLogic {
  static const double _eps = 1e-9;

  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 3.6 & Exercise 3g)
  // ===========================================================================
  static const List<QuadraticWordProblemPreset> examPresets = [
    // Worked Examples 12 & 13 + Chapter 3 Summary
    QuadraticWordProblemPreset(
      chipLabel: "Example 12: Diff. = 5, Prod. = 266 → (14, 19) or (−19, −14)",
      toolMode: 0,
      subOption: 0,
      positiveOnly: false,
      p1: "5",
      p2: "266",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Example 13: Mother 4× Child, 5 yrs ago Prod. = 175 → 10 & 40",
      toolMode: 1,
      subOption: 0,
      p1: "4",
      p2: "-5",
      p3: "175",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Chapter 3 Master Summary: All Quadratic Methods (p. 41)",
      toolMode: 4,
    ),

    // Exercise 3g Number & Consecutive Problems
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q1: Two numbers differ by 4, Prod. = 45",
      toolMode: 0,
      subOption: 0,
      p1: "4",
      p2: "45",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q3: Diff. = 3, Sum of Squares = 89 → 5 & 8",
      toolMode: 0,
      subOption: 1,
      p1: "3",
      p2: "89",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q7: Number + Its Square = 90 → 9 or −10",
      toolMode: 0,
      subOption: 2,
      p1: "1",
      p2: "1",
      p3: "90",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q8: 2x² + 3x = 90 (Whole Number) → 6",
      toolMode: 0,
      subOption: 2,
      positiveOnly: true,
      p1: "2",
      p2: "3",
      p3: "90",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q13: Subtracted from 18 & 13, Prod. = 66 → 7 or 24",
      toolMode: 0,
      subOption: 3,
      p1: "18",
      p2: "13",
      p3: "66",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q14: Consecutive Numbers, Prod. = 156 → 12 & 13",
      toolMode: 0,
      subOption: 0,
      p1: "1",
      p2: "156",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q15: Consecutive Even Numbers, Prod. = 224 → 14 & 16",
      toolMode: 0,
      subOption: 0,
      p1: "2",
      p2: "224",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q19: 3x² − 2x = 133 (Whole Number) → 7",
      toolMode: 0,
      subOption: 2,
      positiveOnly: true,
      p1: "3",
      p2: "-2",
      p3: "133",
    ),

    // Exercise 3g Age Problems
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q5: Girl 6 yrs Younger than Brother, Prod. = 135",
      toolMode: 1,
      subOption: 1,
      p1: "6",
      p2: "135",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q6: Ages 11 & 8 → When Is Prod. = 208? (+5 yrs)",
      toolMode: 1,
      subOption: 2,
      p1: "11",
      p2: "8",
      p3: "208",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q12: Ages 37 & 8 → Years Ago Prod. = 96 (−5 yrs)",
      toolMode: 1,
      subOption: 2,
      p1: "37",
      p2: "8",
      p3: "96",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q18: Woman 3× Son, 8 yrs Ago Prod. = 112 → 12 & 36",
      toolMode: 1,
      subOption: 0,
      p1: "3",
      p2: "-8",
      p3: "112",
    ),

    // Exercise 3g Geometry & Area Problems
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q2: Classroom Width 4 m Less, Area = 45 m² → 9 m × 5 m",
      toolMode: 2,
      subOption: 0,
      p1: "4",
      p2: "45",
      unit: "m",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q4: Two Square Rooms (Diff. 3 m), Total = 89 m²",
      toolMode: 2,
      subOption: 1,
      p1: "3",
      p2: "89",
      unit: "m",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q9: Rectangle Length 11 cm More, Area = 60 cm²",
      toolMode: 2,
      subOption: 0,
      p1: "11",
      p2: "60",
      unit: "cm",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q20: Triangle Base 3 cm Longer, Area = 44 cm² → Base 11 cm",
      toolMode: 2,
      subOption: 2,
      p1: "3",
      p2: "44",
      unit: "cm",
    ),

    // Exercise 3g Path / Border / Strip Problems
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q10: Plot 12 m × 5 m + Path = 120 m² → Width 3 m",
      toolMode: 3,
      subOption: 0,
      p1: "12",
      p2: "5",
      p3: "120",
      unit: "m",
    ),
    QuadraticWordProblemPreset(
      chipLabel: "Ex. 3g Q11: Cardboard 17 cm × 14 cm − Strips = 108 cm² → 5 cm",
      toolMode: 3,
      subOption: 1,
      p1: "17",
      p2: "14",
      p3: "108",
      unit: "cm",
    ),
  ];

  // ===========================================================================
  // FORMATTING, EXACT QUADRATIC SOLVER & FULL-STEP PROTOCOL HELPERS
  // ===========================================================================

  static int _gcd(int a, int b) {
    a = a.abs();
    b = b.abs();
    while (b != 0) {
      final int t = b;
      b = a % b;
      a = t;
    }
    return a == 0 ? 1 : a;
  }

  static bool _isExactInt(double v) => (v - v.roundToDouble()).abs() < 1e-7;

  static String fmt(double value, {int decimals = 2}) {
    if (value.isNaN || value.isInfinite) return '0';
    if (value.abs() < 1e-10) return '0';
    if (_isExactInt(value)) return value.round().toString();
    String fixed = value.toStringAsFixed(decimals);
    if (fixed.contains('.')) {
      fixed = fixed.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return fixed;
  }

  static double _parseNumber(String raw, String fieldName) {
    final String cleaned = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll('−', '-')
        .replaceAll(' ', '')
        .trim();
    if (cleaned.isEmpty) {
      throw FormatException('Please enter a number for $fieldName.');
    }
    final double? val = double.tryParse(cleaned);
    if (val == null || val.isNaN || val.isInfinite) {
      throw FormatException('"$raw" is not a valid number for $fieldName.');
    }
    return val;
  }

  static double _parsePositive(String raw, String fieldName) {
    final double v = _parseNumber(raw, fieldName);
    if (v <= 0) {
      throw FormatException('$fieldName must be greater than 0.');
    }
    return v;
  }

  static String _formatQuadraticLaTeX(double a, double b, double c) {
    final StringBuffer sb = StringBuffer();
    if (a.abs() > _eps) {
      if ((a - 1.0).abs() < _eps) {
        sb.write('x^2');
      } else if ((a + 1.0).abs() < _eps) {
        sb.write('-x^2');
      } else {
        sb.write('${fmt(a)}x^2');
      }
    }
    if (b.abs() > _eps) {
      final String sign =
      b > 0 ? (sb.isEmpty ? '' : ' + ') : (sb.isEmpty ? '-' : ' - ');
      final double absB = b.abs();
      sb.write('$sign${(absB - 1.0).abs() < _eps ? "" : fmt(absB)}x');
    }
    if (c.abs() > _eps) {
      final String sign =
      c > 0 ? (sb.isEmpty ? '' : ' + ') : (sb.isEmpty ? '-' : ' - ');
      sb.write('$sign${fmt(c.abs())}');
    }
    return sb.isEmpty ? '0' : sb.toString();
  }

  static String _formatQuadraticPlain(double a, double b, double c) {
    return _formatQuadraticLaTeX(a, b, c)
        .replaceAll('^2', '²')
        .replaceAll(' - ', ' − ');
  }

  static String _formatLinearInt(int p, int q) {
    final StringBuffer sb = StringBuffer();
    if (p != 0) {
      if (p == 1) {
        sb.write('x');
      } else if (p == -1) {
        sb.write('-x');
      } else {
        sb.write('${p}x');
      }
    }
    if (q != 0) {
      final String sign =
      q > 0 ? (sb.isEmpty ? '' : ' + ') : (sb.isEmpty ? '-' : ' - ');
      sb.write('$sign${q.abs()}');
    }
    return sb.isEmpty ? '0' : sb.toString();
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|✗|∴|±)');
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
          case '✗':
            out.write(' \\times ');
            break;
          case '∴':
            out.write('\\therefore ');
            break;
          case '±':
            out.write(' \\pm ');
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
        .replaceAll('∴', '\\therefore ')
        .replaceAll('×', ' \\times ')
        .replaceAll('÷', ' \\div ')
        .replaceAll('≈', ' \\approx ')
        .replaceAll('−', '-')
        .replaceAll('±', '\\pm ')
        .replaceAll('≠', ' \\neq ');
  }

  static String _ruleReasonToLaTeX(String reason) {
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|✗|∴|±)');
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
        case '✗':
          out.write(' \\times ');
          break;
        case '∴':
          out.write('\\therefore ');
          break;
        case '±':
          out.write(' \\pm ');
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
  /// Step Title, its Rule/Reason, and every single indented LaTeX equation
  /// line by line so young SS2 students can follow every word-to-algebra step.
  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<QuadraticWordProblemStep> steps,
      List<String> summaryLines,
      ) {
    final List<String> lines = [
      _ensurePureLaTeX(headerTex),
    ];

    if (givenSummaryItems.isNotEmpty) {
      lines.add('');
      lines.add('\\textbf{Given Problem Setup:}');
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

  /// Shared zero-skipped-steps quadratic solver helper used by all word-problem
  /// builders. Automatically divides by any numeric HCF, uses AC-method
  /// factorisation when Δ is a perfect square, or falls back smoothly to the
  /// Quadratic Formula for irrational roots—always returning ordered roots
  /// (`r1 >= r2`) and full uncompressed LaTeX step cards!
  static _SolvedQuadratic _solveFormedQuadratic({
    required double aRaw,
    required double bRaw,
    required double cRaw,
    required int startStepNum,
  }) {
    double a = aRaw;
    double b = bRaw;
    double c = cRaw;
    final List<QuadraticWordProblemStep> solveSteps = [];
    int stepNum = startStepNum;

    if (a < 0) {
      a = -a;
      b = -b;
      c = -c;
    }

    // Divide by common numeric HCF if all integers and HCF > 1
    if (_isExactInt(a) && _isExactInt(b) && _isExactInt(c)) {
      final int ia = a.round();
      final int ib = b.round();
      final int ic = c.round();
      final int g = _gcd(_gcd(ia, ib), ic);
      if (g > 1) {
        final String beforeTex = '${_formatQuadraticLaTeX(a, b, c)} = 0';
        a = (ia ~/ g).toDouble();
        b = (ib ~/ g).toDouble();
        c = (ic ~/ g).toDouble();
        final String afterTex = '${_formatQuadraticLaTeX(a, b, c)} = 0';
        solveSteps.add(QuadraticWordProblemStep(
          stepNumber: stepNum++,
          ruleUsed: 'Divide Through by Common Factor (HCF = $g) to Simplify',
          title: 'Step ${stepNum - 1}: Divide Every Term by **$g** → **\$$afterTex\$**!',
          description:
          '• Every term is divisible by **$g**. Dividing both sides by **$g** keeps the exact same solutions with smaller numbers:',
          mathLinesLaTeX: [
            beforeTex,
            '\\frac{${_formatQuadraticLaTeX(ia.toDouble(), ib.toDouble(), ic.toDouble())}}{$g} = \\frac{0}{$g}',
            '\\mathbf{$afterTex}',
          ],
        ));
      }
    }

    final double disc = b * b - 4.0 * a * c;
    if (disc < -_eps) {
      throw FormatException(
        'No real solution exists for these values! The formed equation ${_formatQuadraticPlain(a, b, c)} = 0 has negative discriminant Δ = ${fmt(disc)} < 0. Please check the numbers in your word problem.',
      );
    }

    final bool allInts = _isExactInt(a) && _isExactInt(b) && _isExactInt(c);
    final int intA = a.round();
    final int intB = b.round();
    final int intC = c.round();
    final int intDisc = intB * intB - 4 * intA * intC;
    final int sqrtIntDisc = intDisc >= 0 ? math.sqrt(intDisc).round() : 0;
    final bool factorisable = allInts &&
        intDisc >= 0 &&
        sqrtIntDisc * sqrtIntDisc == intDisc;

    if (factorisable) {
      final int ac = intA * intC;
      final int pSplit = (intB + sqrtIntDisc) ~/ 2;
      final int qSplit = (intB - sqrtIntDisc) ~/ 2;

      final int g1 = _gcd(intA, pSplit);
      final int innerA = intA ~/ g1;
      final int innerB = pSplit ~/ g1;
      final int g2 = qSplit ~/ innerA;

      final String f1Tex = _formatLinearInt(g1, g2);
      final String f2Tex = _formatLinearInt(innerA, innerB);

      final _Frac rA = _Frac.reduced(-g2, g1);
      final _Frac rB = _Frac.reduced(-innerB, innerA);

      // Order so root1 >= root2 (puts the positive sensible root first!)
      final _Frac r1 = rA.asDouble >= rB.asDouble ? rA : rB;
      final _Frac r2 = rA.asDouble >= rB.asDouble ? rB : rA;

      final String stdEq = '${_formatQuadraticLaTeX(a, b, c)} = 0';
      final String pTerm = pSplit >= 0 ? '+ ${pSplit}x' : '- ${pSplit.abs()}x';
      final String qTerm = qSplit >= 0 ? '+ ${qSplit}x' : '- ${qSplit.abs()}x';
      final String cTerm = intC >= 0 ? '+ $intC' : '- ${intC.abs()}';

      solveSteps.add(QuadraticWordProblemStep(
        stepNumber: stepNum++,
        ruleUsed: 'Solve the Quadratic Equation by Factorisation (AC-Method)',
        title: 'Step ${stepNum - 1}: Factorise **\$$stdEq\$** → **\$($f1Tex)($f2Tex) = 0\$**!',
        description:
        '• Multiply **\$a \\times c = $intA \\times ($intC) = $ac\$**. Find two integers whose product is **$ac** and sum is **$intB**: **\$p = $pSplit\$** and **\$q = $qSplit\$** (**\$($pSplit) \\times ($qSplit) = $ac\$** and **\$($pSplit) + ($qSplit) = $intB\$**).\n'
            '• Split the middle term and factorise by grouping:',
        mathLinesLaTeX: [
          stdEq,
          '${intA == 1 ? "" : "$intA"}x^2 $pTerm $qTerm $cTerm = 0',
          '${g1 == 1 ? "" : "$g1"}x($f2Tex) ${g2 >= 0 ? "+ $g2" : "- ${g2.abs()}"}($f2Tex) = 0',
          '\\mathbf{($f1Tex)($f2Tex) = 0}',
        ],
      ));

      solveSteps.add(QuadraticWordProblemStep(
        stepNumber: stepNum++,
        ruleUsed: 'Zero-Product Principle: Set Each Bracket Equal to 0',
        title: 'Step ${stepNum - 1}: Find Both Candidate Roots → **\$x = ${r1.compactLaTeX}\$** or **\$x = ${r2.compactLaTeX}\$**!',
        description:
        '• Set each linear factor equal to **0** separately and solve for **x**:',
        mathLinesLaTeX: [
          '\\text{Either } $f1Tex = 0 \\quad \\text{or} \\quad $f2Tex = 0',
          '${g1 == 1 ? "" : "$g1"}x = ${-g2} \\quad \\text{or} \\quad ${innerA == 1 ? "" : "$innerA"}x = ${-innerB}',
          'x = \\mathbf{${r1.fullDisplayLaTeX}} \\quad \\text{or} \\quad x = \\mathbf{${r2.fullDisplayLaTeX}}',
        ],
      ));

      return _SolvedQuadratic(
        a: a,
        b: b,
        c: c,
        root1Val: r1.asDouble,
        root2Val: r2.asDouble,
        root1Tex: r1.compactLaTeX,
        root2Tex: r2.compactLaTeX,
        root1Plain: r1.plainLabel,
        root2Plain: r2.plainLabel,
        isExactRational: true,
        steps: solveSteps,
      );
    }

    // Fallback to Quadratic Formula for non-factorisable word problems
    final double sqrtD = math.sqrt(math.max(0.0, disc));
    final double rPlus = (-b + sqrtD) / (2.0 * a);
    final double rMinus = (-b - sqrtD) / (2.0 * a);
    final double r1 = math.max(rPlus, rMinus);
    final double r2 = math.min(rPlus, rMinus);
    final String r1Str = fmt(r1, decimals: 2);
    final String r2Str = fmt(r2, decimals: 2);

    solveSteps.add(QuadraticWordProblemStep(
      stepNumber: stepNum++,
      ruleUsed: 'Solve Using the Quadratic Formula (Non-Factorisable Discriminant)',
      title: 'Step ${stepNum - 1}: Apply the Quadratic Formula → **\$x \\approx $r1Str\$** or **\$x \\approx $r2Str\$**!',
      description:
      '• Since **\$\\Delta = b^2 - 4ac = ${fmt(disc)}\$** is not a perfect square, use **\$x = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}\$**:',
      mathLinesLaTeX: [
        'x = \\frac{-(${fmt(b)}) \\pm \\sqrt{(${fmt(b)})^2 - 4(${fmt(a)})(${fmt(c)})}}{2(${fmt(a)})}',
        'x = \\frac{${fmt(-b)} \\pm \\sqrt{${fmt(disc)}}}{${fmt(2 * a)}} \\approx \\frac{${fmt(-b)} \\pm ${fmt(sqrtD, decimals: 4)}}{${fmt(2 * a)}}',
        'x \\approx \\mathbf{$r1Str} \\quad \\text{or} \\quad x \\approx \\mathbf{$r2Str}',
      ],
    ));

    return _SolvedQuadratic(
      a: a,
      b: b,
      c: c,
      root1Val: r1,
      root2Val: r2,
      root1Tex: r1Str,
      root2Tex: r2Str,
      root1Plain: r1Str,
      root2Plain: r2Str,
      isExactRational: false,
      steps: solveSteps,
    );
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================

  static QuadraticWordProblemResult solve({
    required int toolMode,
    int subOption = 0,
    bool positiveOnly = false,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String unitRaw = 'm',
  }) {
    try {
      final String unit = unitRaw.trim().isEmpty ? 'm' : unitRaw.trim();
      switch (toolMode) {
        case 0:
          return _solveNumberWordProblem(
            subOption: subOption,
            positiveOnly: positiveOnly,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 1:
          return _solveAgeWordProblem(
            subOption: subOption,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 2:
          return _solveGeometryAreaProblem(
            subOption: subOption,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            unit: unit,
          );
        case 3:
          return _solveBorderPathStripProblem(
            subOption: subOption,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            unit: unit,
          );
        case 4:
          return _solveChapter3MasterSummary();
        default:
          return QuadraticWordProblemResult.error(
            toolMode: toolMode,
            message: 'Unknown Word Problem tool mode.',
          );
      }
    } catch (e) {
      return QuadraticWordProblemResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: NUMBER & CONSECUTIVE INTEGER WORD PROBLEMS (EX. 12, EX. 3g Q1,3,7,8,13-17,19)
  // ===========================================================================

  static QuadraticWordProblemResult _solveNumberWordProblem({
    required int subOption,
    required bool positiveOnly,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    // SubOption 0: Two numbers differ by d, product = P (Example 12, Ex. 3g Q1, Q14, Q15, Q16)
    if (subOption == 0) {
      final double d = _parsePositive(p1Raw, 'Difference between the two numbers (d)');
      final double prod = _parseNumber(p2Raw, 'Product of the two numbers (P)');

      final List<String> given = [
        'Two numbers differ by ${fmt(d)} (larger = smaller + ${fmt(d)})',
        'Their product equals ${fmt(prod)}',
        positiveOnly ? 'Constraint: Positive numbers only' : 'Both positive and negative pairs are checked (like Example 12)',
      ];

      final List<QuadraticWordProblemStep> steps = [
        QuadraticWordProblemStep(
          stepNumber: 1,
          ruleUsed: 'Define Unknown Variable x & Translate Every Phrase into Algebra',
          title: 'Step 1: Let Smaller Number = **x** → Larger Number = **x + ${fmt(d)}**!',
          description:
          '• Always begin a word problem with a clear **"Let ... = x"** statement.\n'
              '• Since the two numbers differ by **${fmt(d)}**, if the smaller number is **x**, then the larger number is **\$x + ${fmt(d)}\$**.\n'
              '• Their product is **\$x(x + ${fmt(d)}) = ${fmt(prod)}\$**.',
          mathLinesLaTeX: [
            '\\text{Let the smaller number be } x. \\quad \\text{Then the larger number is } x + ${fmt(d)}.',
            '\\text{Product: } x(x + ${fmt(d)}) = ${fmt(prod)}',
          ],
          isRuleRecall: true,
        ),
        QuadraticWordProblemStep(
          stepNumber: 2,
          ruleUsed: 'Expand Brackets & Rearrange into Standard Form ax² + bx + c = 0',
          title: 'Step 2: Expand **\$x(x + ${fmt(d)}) = ${fmt(prod)}\$** → **\$${_formatQuadraticLaTeX(1, d, -prod)} = 0\$**!',
          description:
          '• Multiply each term inside the bracket by **x**, then subtract **${fmt(prod)}** from both sides so the RHS equals **0**:',
          mathLinesLaTeX: [
            'x^2 + ${fmt(d)}x = ${fmt(prod)}',
            '\\mathbf{${_formatQuadraticLaTeX(1, d, -prod)} = 0}',
          ],
        ),
      ];

      final solved = _solveFormedQuadratic(
        aRaw: 1.0,
        bRaw: d,
        cRaw: -prod,
        startStepNum: 3,
      );
      steps.addAll(solved.steps);

      final double other1 = solved.root1Val + d;
      final double other2 = solved.root2Val + d;
      final bool acc1 = !positiveOnly || solved.root1Val > 0;
      final bool acc2 = !positiveOnly || solved.root2Val > 0;

      if (!acc1 && !acc2) {
        throw const FormatException(
          'Neither root is positive under the "Positive Only" filter. Uncheck Positive Only to see negative solutions.',
        );
      }

      final List<String> finalLines = [];
      final Map<String, String> answers = {
        'Formed Equation': '${_formatQuadraticLaTeX(1, d, -prod)} = 0',
      };

      if (acc1) {
        finalLines.add(
            '\\text{Pair 1: } x = ${solved.root1Tex} \\implies \\text{other} = ${solved.root1Tex} + ${fmt(d)} = ${fmt(other1)} \\quad (\\text{Check: } ${solved.root1Tex} \\times ${fmt(other1)} = ${fmt(prod)} \\; \\checkmark)');
        answers['Valid Pair 1'] =
        '\\mathbf{${solved.root1Tex} \\text{ and } ${fmt(other1)}}';
      }
      if (acc2 && (solved.root1Val - solved.root2Val).abs() > _eps) {
        finalLines.add(
            '\\text{Pair 2: } x = ${solved.root2Tex} \\implies \\text{other} = ${solved.root2Tex} + ${fmt(d)} = ${fmt(other2)} \\quad (\\text{Check: } (${solved.root2Tex}) \\times (${fmt(other2)}) = ${fmt(prod)} \\; \\checkmark)');
        answers['Valid Pair 2'] =
        '\\mathbf{${solved.root2Tex} \\text{ and } ${fmt(other2)}}';
      } else if (!acc2) {
        finalLines.add(
            '\\text{Reject } x = ${solved.root2Tex} \\; (\\text{negative root discarded since positive numbers were required}).');
      }

      steps.add(QuadraticWordProblemStep(
        stepNumber: steps.length + 1,
        ruleUsed: 'Interpret Roots in Words, Check Physical Sense & Verify Original Problem',
        title: 'Step ${steps.length + 1}: Find Both Numbers & Verify Their Product = **${fmt(prod)}** ✓!',
        description:
        '• Never stop at just **\$x\$**! The question asks for **both numbers**, so compute **\$x + ${fmt(d)}\$** for every valid root and check their product:',
        mathLinesLaTeX: finalLines,
      ));

      final String pairSummaryTex = (acc1 && acc2 && (solved.root1Val - solved.root2Val).abs() > _eps)
          ? '${solved.root1Tex} \\& ${fmt(other1)} \\text{ or } ${solved.root2Tex} \\& ${fmt(other2)}'
          : '${solved.root1Tex} \\text{ and } ${fmt(other1)}';

      final String hTex =
          '\\textbf{Number Word Problem: } x(x + ${fmt(d)}) = ${fmt(prod)} \\implies \\mathbf{$pairSummaryTex}';

      return QuadraticWordProblemResult(
        toolMode: 0,
        ruleRecallTitle: 'Worked Example 12 Pattern: Always Compute BOTH Numbers & Check Both Pairs!',
        ruleRecallBody:
        'Unless the question says "positive" or "whole" numbers, a negative pair like **−19 and −14** also satisfies **\$(-19) \\times (-14) = +266\$** with difference **5**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: answers,
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; \\text{The two numbers are } \\mathbf{$pairSummaryTex}',
        ]),
        steps: steps,
        canvasData: WordProblemCanvasData(
          totalSteps: steps.length,
          visualKind: WordProblemVisualKind.translationAndRootFilterBoard,
          scenarioTitle: 'Two Numbers: Difference = ${fmt(d)}, Product = ${fmt(prod)}',
          letVarText: 'Let smaller = x',
          expressionText: 'Larger = x + ${fmt(d)}',
          formedEquationText: '${_formatQuadraticPlain(1, d, -prod)} = 0',
          root1BadgeText:
          'x = ${solved.root1Plain} → (${solved.root1Plain}, ${fmt(other1)}) ${acc1 ? "✓ Valid" : "✗ Rejected"}',
          root2BadgeText:
          'x = ${solved.root2Plain} → (${solved.root2Plain}, ${fmt(other2)}) ${acc2 ? "✓ Valid" : "✗ Rejected"}',
          root1Accepted: acc1,
          root2Accepted: acc2,
          translateHighlightSteps: const [1],
          equationHighlightSteps: const [2],
          solveAndFilterHighlightSteps: [steps.length - 1, steps.length],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'x(x + ${fmt(d)}) = ${fmt(prod)} \\implies ${_formatQuadraticLaTeX(1, d, -prod)} = 0',
          card1Title: 'Formed Equation',
          card1LaTeX: '${_formatQuadraticLaTeX(1, d, -prod)} = 0',
          card2Title: 'Roots for x',
          card2LaTeX: '${solved.root1Tex} \\text{ or } ${solved.root2Tex}',
          card3Title: 'Answer Pairs',
          card3LaTeX: '\\mathbf{$pairSummaryTex}',
          bottomSummaryLaTeX:
          '\\therefore \\; \\text{The two numbers are } \\mathbf{$pairSummaryTex}',
        ),
      );
    }

    // SubOption 1: Two numbers differ by d, sum of their squares = S (Ex. 3g Q3)
    if (subOption == 1) {
      final double d = _parsePositive(p1Raw, 'Difference between the two numbers (d)');
      final double sumSq = _parsePositive(p2Raw, 'Sum of their squares (S)');

      final List<String> given = [
        'Two numbers have a difference of ${fmt(d)} (x and x + ${fmt(d)})',
        'The sum of their squares is ${fmt(sumSq)}: x² + (x + ${fmt(d)})² = ${fmt(sumSq)}',
      ];

      final double cNet = d * d - sumSq;
      final List<QuadraticWordProblemStep> steps = [
        QuadraticWordProblemStep(
          stepNumber: 1,
          ruleUsed: 'Define Unknowns & Translate Sum of Squares',
          title: 'Step 1: Let Smaller = **x**, Larger = **x + ${fmt(d)}** → **\$x^2 + (x + ${fmt(d)})^2 = ${fmt(sumSq)}\$**!',
          description:
          '• Square each number separately and add them together to equal **${fmt(sumSq)}**:',
          mathLinesLaTeX: [
            '\\text{Let smaller number} = x, \\quad \\text{larger number} = x + ${fmt(d)}',
            'x^2 + (x + ${fmt(d)})^2 = ${fmt(sumSq)}',
          ],
          isRuleRecall: true,
        ),
        QuadraticWordProblemStep(
          stepNumber: 2,
          ruleUsed: 'Expand (x + d)² = x² + 2dx + d² Carefully & Collect Like Terms',
          title: 'Step 2: Expand & Simplify → **\$${_formatQuadraticLaTeX(2, 2 * d, cNet)} = 0\$**!',
          description:
          '• **Watch Out:** **\$(x + ${fmt(d)})^2 = x^2 + ${fmt(2 * d)}x + ${fmt(d * d)}\$** (don’t forget the middle term **\$+${fmt(2 * d)}x\$**!).\n'
              '• Combine **\$x^2 + x^2 = 2x^2\$** and move **${fmt(sumSq)}** to the LHS:',
          mathLinesLaTeX: [
            'x^2 + \\left(x^2 + ${fmt(2 * d)}x + ${fmt(d * d)}\\right) = ${fmt(sumSq)}',
            '2x^2 + ${fmt(2 * d)}x + ${fmt(d * d)} - ${fmt(sumSq)} = 0',
            '\\mathbf{${_formatQuadraticLaTeX(2, 2 * d, cNet)} = 0}',
          ],
        ),
      ];

      final solved = _solveFormedQuadratic(
        aRaw: 2.0,
        bRaw: 2.0 * d,
        cRaw: cNet,
        startStepNum: 3,
      );
      steps.addAll(solved.steps);

      final double other1 = solved.root1Val + d;
      final double other2 = solved.root2Val + d;
      final bool acc1 = !positiveOnly || solved.root1Val > 0;
      final bool acc2 = !positiveOnly || solved.root2Val > 0;

      steps.add(QuadraticWordProblemStep(
        stepNumber: steps.length + 1,
        ruleUsed: 'State Both Number Pairs & Verify Sum of Squares',
        title: 'Step ${steps.length + 1}: Verify **\$${solved.root1Tex}^2 + ${fmt(other1)}^2 = ${fmt(sumSq)}\$** ✓!',
        description:
        '• Compute **\$x + ${fmt(d)}\$** for each valid solution and verify the sum of squares equals **${fmt(sumSq)}**:',
        mathLinesLaTeX: [
          if (acc1)
            '\\text{Pair 1: } ${solved.root1Tex} \\text{ and } ${fmt(other1)} \\quad (\\text{Check: } ${fmt(solved.root1Val * solved.root1Val)} + ${fmt(other1 * other1)} = ${fmt(sumSq)} \\; \\checkmark)',
          if (acc2)
            '\\text{Pair 2: } ${solved.root2Tex} \\text{ and } ${fmt(other2)} \\quad (\\text{Check: } ${fmt(solved.root2Val * solved.root2Val)} + ${fmt(other2 * other2)} = ${fmt(sumSq)} \\; \\checkmark)',
        ],
      ));

      final String pairTex = (acc1 && acc2)
          ? '${solved.root1Tex} \\& ${fmt(other1)} \\text{ or } ${solved.root2Tex} \\& ${fmt(other2)}'
          : '${solved.root1Tex} \\text{ and } ${fmt(other1)}';

      final String hTex =
          '\\textbf{Sum of Squares: } x^2 + (x + ${fmt(d)})^2 = ${fmt(sumSq)} \\implies \\mathbf{$pairTex}';

      return QuadraticWordProblemResult(
        toolMode: 0,
        ruleRecallTitle: 'Watch the Binomial Expansion: (x + d)² = x² + 2dx + d²!',
        ruleRecallBody:
        'When expanding **\$(x + ${fmt(d)})^2\$**, always include the middle term **\$2(${fmt(d)})x = ${fmt(2 * d)}x\$**, combine with the first **\$x^2\$** to get **\$2x^2\$**, and divide through by **2**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Simplified Equation': '${_formatQuadraticLaTeX(solved.a, solved.b, solved.c)} = 0',
          'Valid Numbers': '\\mathbf{$pairTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; \\text{The numbers are } \\mathbf{$pairTex}',
        ]),
        steps: steps,
        canvasData: WordProblemCanvasData(
          totalSteps: steps.length,
          visualKind: WordProblemVisualKind.translationAndRootFilterBoard,
          scenarioTitle: 'Difference = ${fmt(d)}, Sum of Squares = ${fmt(sumSq)}',
          letVarText: 'Let smaller = x',
          expressionText: 'Larger = x + ${fmt(d)}',
          formedEquationText:
          '${_formatQuadraticPlain(solved.a, solved.b, solved.c)} = 0',
          root1BadgeText:
          'x = ${solved.root1Plain} → (${solved.root1Plain}, ${fmt(other1)}) ✓',
          root2BadgeText:
          'x = ${solved.root2Plain} → (${solved.root2Plain}, ${fmt(other2)}) ${acc2 ? "✓" : "✗"}',
          root1Accepted: acc1,
          root2Accepted: acc2,
          translateHighlightSteps: const [1],
          equationHighlightSteps: const [2],
          solveAndFilterHighlightSteps: [steps.length - 1, steps.length],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'x^2 + (x + ${fmt(d)})^2 = ${fmt(sumSq)} \\implies ${_formatQuadraticLaTeX(solved.a, solved.b, solved.c)} = 0',
          card1Title: 'Equation',
          card1LaTeX: '${_formatQuadraticLaTeX(solved.a, solved.b, solved.c)} = 0',
          card2Title: 'Roots',
          card2LaTeX: '${solved.root1Tex} \\text{ or } ${solved.root2Tex}',
          card3Title: 'Number Pairs',
          card3LaTeX: '\\mathbf{$pairTex}',
          bottomSummaryLaTeX:
          '\\therefore \\; \\text{The numbers are } \\mathbf{$pairTex}',
        ),
      );
    }

    // SubOption 2: Square & Linear Relation a*x² + b*x = target (Ex. 3g Q7, Q8, Q17, Q19)
    if (subOption == 2) {
      final double a = _parseNumber(p1Raw, 'Multiplier of x² (a)');
      final double b = _parseNumber(p2Raw, 'Multiplier of x (b)');
      final double rhs = _parseNumber(p3Raw, 'Result / Right-Hand Side (R)');
      if (a.abs() < _eps) {
        throw const FormatException('The coefficient of x² (a) cannot be 0.');
      }

      final String rawEqTex =
          '${_formatQuadraticLaTeX(a, b, 0)} = ${fmt(rhs)}';
      final String stdEqTex = '${_formatQuadraticLaTeX(a, b, -rhs)} = 0';

      final List<String> given = [
        'Translated equation: ${rawEqTex.replaceAll('^2', '²')}',
        positiveOnly
            ? 'Constraint: Whole / positive number required (reject negative or fractional roots)'
            : 'All real solutions accepted',
      ];

      final List<QuadraticWordProblemStep> steps = [
        QuadraticWordProblemStep(
          stepNumber: 1,
          ruleUsed: 'Translate Word Statement Directly Into Algebra & Make RHS = 0',
          title: 'Step 1: Write **\$$rawEqTex\$** and Rearrange → **\$$stdEqTex\$**!',
          description:
          '• Let the unknown number be **x**.\n'
              '• Translating the sentence gives **\$$rawEqTex\$**. Move **${fmt(rhs)}** to the LHS so the RHS is **0**:',
          mathLinesLaTeX: [
            '\\text{Let the number be } x.',
            rawEqTex,
            '\\mathbf{$stdEqTex}',
          ],
          isRuleRecall: true,
        ),
      ];

      final solved = _solveFormedQuadratic(
        aRaw: a,
        bRaw: b,
        cRaw: -rhs,
        startStepNum: 2,
      );
      steps.addAll(solved.steps);

      final bool acc1 =
          !positiveOnly || (solved.root1Val > 0 && _isExactInt(solved.root1Val));
      final bool acc2 =
          !positiveOnly || (solved.root2Val > 0 && _isExactInt(solved.root2Val));

      final List<String> validRootsTex = [];
      if (acc1) validRootsTex.add(solved.root1Tex);
      if (acc2 && (solved.root1Val - solved.root2Val).abs() > _eps) {
        validRootsTex.add(solved.root2Tex);
      }

      if (validRootsTex.isEmpty) {
        throw const FormatException(
          'No positive whole-number root exists for these coefficients. Try unchecking "Whole / Positive Only".',
        );
      }

      steps.add(QuadraticWordProblemStep(
        stepNumber: steps.length + 1,
        ruleUsed: 'Check Conditions (Whole Number / Positive) & Verify',
        title: 'Step ${steps.length + 1}: Final Number = **\$${validRootsTex.join(" \\text{ or } ")}\$** ✓!',
        description:
        '• Check each candidate root against the wording of the problem and substitute back into **\$$rawEqTex\$**:',
        mathLinesLaTeX: [
          if (acc1)
            'x = \\mathbf{${solved.root1Tex}} \\; \\checkmark \\quad (\\text{Check: } ${fmt(a)}(${solved.root1Tex})^2 + (${fmt(b)})(${solved.root1Tex}) = ${fmt(rhs)})'
          else
            '\\text{Reject } x = ${solved.root1Tex} \\; (\\text{not a positive whole number})',
          if (acc2 && (solved.root1Val - solved.root2Val).abs() > _eps)
            'x = \\mathbf{${solved.root2Tex}} \\; \\checkmark \\quad (\\text{Check: } ${fmt(a)}(${solved.root2Tex})^2 + (${fmt(b)})(${solved.root2Tex}) = ${fmt(rhs)})'
          else if (!acc2)
            '\\text{Reject } x = ${solved.root2Tex} \\; (\\text{not a positive whole number})',
        ],
      ));

      final String ansTex = validRootsTex.join(' \\text{ or } ');
      final String hTex =
          '\\textbf{Number Relation: } $rawEqTex \\implies x = \\mathbf{$ansTex}';

      return QuadraticWordProblemResult(
        toolMode: 0,
        ruleRecallTitle: 'Check for Words Like "Whole Number" or "Positive" Before Finalising!',
        ruleRecallBody:
        'In questions like Exercise 3g Q8 and Q19 ("a certain **whole number**"), negative fractions such as **\$-\\frac{15}{2}\$** or **\$-6\\frac{1}{3}\$** MUST be explicitly rejected!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Standard Equation': stdEqTex,
          'Valid Number(s)': '\\mathbf{x = $ansTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; \\text{The number is } \\mathbf{$ansTex}',
        ]),
        steps: steps,
        canvasData: WordProblemCanvasData(
          totalSteps: steps.length,
          visualKind: WordProblemVisualKind.translationAndRootFilterBoard,
          scenarioTitle: 'Number Equation: ${_formatQuadraticPlain(a, b, 0)} = ${fmt(rhs)}',
          letVarText: 'Let the number = x',
          expressionText: '${_formatQuadraticPlain(a, b, 0)} = ${fmt(rhs)}',
          formedEquationText: '${_formatQuadraticPlain(solved.a, solved.b, solved.c)} = 0',
          root1BadgeText:
          'x = ${solved.root1Plain} ${acc1 ? "✓ Accepted" : "✗ Rejected"}',
          root2BadgeText:
          'x = ${solved.root2Plain} ${acc2 ? "✓ Accepted" : "✗ Rejected"}',
          root1Accepted: acc1,
          root2Accepted: acc2,
          translateHighlightSteps: const [1],
          equationHighlightSteps: const [2],
          solveAndFilterHighlightSteps: [steps.length],
          headerLaTeX: hTex,
          subHeaderLaTeX: '$stdEqTex \\implies x = \\mathbf{$ansTex}',
          card1Title: 'Equation',
          card1LaTeX: stdEqTex,
          card2Title: 'All Roots',
          card2LaTeX: '${solved.root1Tex}, \\; ${solved.root2Tex}',
          card3Title: 'Valid Answer',
          card3LaTeX: '\\mathbf{$ansTex}',
          bottomSummaryLaTeX: '\\therefore \\; x = \\mathbf{$ansTex}',
        ),
      );
    }

    // SubOption 3: Number x subtracted from A and from B, product = P (Ex. 3g Q13: 18 & 13, P=66)
    final double numA = _parseNumber(p1Raw, 'First number (A)');
    final double numB = _parseNumber(p2Raw, 'Second number (B)');
    final double prod = _parseNumber(p3Raw, 'Product of the two results (P)');

    final double bCoeff = -(numA + numB);
    final double cCoeff = numA * numB - prod;
    final String stdEqTex = '${_formatQuadraticLaTeX(1, bCoeff, cCoeff)} = 0';

    final List<String> given = [
      'A number x is subtracted from ${fmt(numA)} and from ${fmt(numB)}',
      'The two resulting numbers are (${fmt(numA)} − x) and (${fmt(numB)} − x)',
      'Their product is ${fmt(prod)}',
    ];

    final List<QuadraticWordProblemStep> steps = [
      QuadraticWordProblemStep(
        stepNumber: 1,
        ruleUsed: 'Translate "Subtracted From" Carefully: A − x (Not x − A!)',
        title: 'Step 1: Write **\$(${fmt(numA)} - x)(${fmt(numB)} - x) = ${fmt(prod)}\$**!',
        description:
        '• **"x is subtracted from ${fmt(numA)}"** means **\$${fmt(numA)} - x\$** (and from **${fmt(numB)}** means **\$${fmt(numB)} - x\$**).\n'
            '• Multiply both brackets together to equal **${fmt(prod)}**:',
        mathLinesLaTeX: [
          '\\text{Let the number be } x.',
          '(${fmt(numA)} - x)(${fmt(numB)} - x) = ${fmt(prod)}',
        ],
        isRuleRecall: true,
      ),
      QuadraticWordProblemStep(
        stepNumber: 2,
        ruleUsed: 'Expand Both Brackets (FOIL) & Rearrange to Standard Form = 0',
        title: 'Step 2: Expand & Simplify → **\$$stdEqTex\$**!',
        description:
        '• Expand **\$(${fmt(numA)} - x)(${fmt(numB)} - x)\$** term-by-term (remember **\$(-x)(-x) = +x^2\$**!) and subtract **${fmt(prod)}** from both sides:',
        mathLinesLaTeX: [
          '${fmt(numA * numB)} - ${fmt(numA)}x - ${fmt(numB)}x + x^2 = ${fmt(prod)}',
          'x^2 - ${fmt(numA + numB)}x + ${fmt(numA * numB)} - ${fmt(prod)} = 0',
          '\\mathbf{$stdEqTex}',
        ],
      ),
    ];

    final solved = _solveFormedQuadratic(
      aRaw: 1.0,
      bRaw: bCoeff,
      cRaw: cCoeff,
      startStepNum: 3,
    );
    steps.addAll(solved.steps);

    steps.add(QuadraticWordProblemStep(
      stepNumber: steps.length + 1,
      ruleUsed: 'Verify Both Roots in (${fmt(numA)} − x)(${fmt(numB)} − x) = ${fmt(prod)}',
      title: 'Step ${steps.length + 1}: Final Number = **\$${solved.root1Tex}\$** or **\$${solved.root2Tex}\$** ✓!',
      description:
      '• Check both solutions by substituting into the original sentence:',
      mathLinesLaTeX: [
        '\\text{At } x = ${solved.root1Tex}: \\; (${fmt(numA)} - ${solved.root1Tex})(${fmt(numB)} - ${solved.root1Tex}) = (${fmt(numA - solved.root1Val)})(${fmt(numB - solved.root1Val)}) = ${fmt(prod)} \\; \\checkmark',
        '\\text{At } x = ${solved.root2Tex}: \\; (${fmt(numA)} - ${solved.root2Tex})(${fmt(numB)} - ${solved.root2Tex}) = (${fmt(numA - solved.root2Val)})(${fmt(numB - solved.root2Val)}) = ${fmt(prod)} \\; \\checkmark',
      ],
    ));

    final String hTex =
        '\\textbf{Subtracted Number: } (${fmt(numA)} - x)(${fmt(numB)} - x) = ${fmt(prod)} \\implies x = \\mathbf{${solved.root2Tex} \\text{ or } ${solved.root1Tex}}';

    return QuadraticWordProblemResult(
      toolMode: 0,
      ruleRecallTitle: 'Watch the Word Order: "x Subtracted from 18" Means (18 − x)!',
      ruleRecallBody:
      'Expanding **\$(${fmt(numA)} - x)(${fmt(numB)} - x)\$** gives **\$+x^2\$** because negative times negative is positive!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Formed Equation': stdEqTex,
        'Valid Number(s)': '\\mathbf{${solved.root2Tex} \\text{ or } ${solved.root1Tex}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\text{The number is } \\mathbf{${solved.root2Tex}} \\text{ or } \\mathbf{${solved.root1Tex}}',
      ]),
      steps: steps,
      canvasData: WordProblemCanvasData(
        totalSteps: steps.length,
        visualKind: WordProblemVisualKind.translationAndRootFilterBoard,
        scenarioTitle: '(${fmt(numA)} − x)(${fmt(numB)} − x) = ${fmt(prod)}',
        letVarText: 'Let the number = x',
        expressionText: '(${fmt(numA)} − x) and (${fmt(numB)} − x)',
        formedEquationText: '${_formatQuadraticPlain(1, bCoeff, cCoeff)} = 0',
        root1BadgeText: 'x = ${solved.root2Plain} ✓ Valid',
        root2BadgeText: 'x = ${solved.root1Plain} ✓ Valid',
        root1Accepted: true,
        root2Accepted: true,
        translateHighlightSteps: const [1],
        equationHighlightSteps: const [2],
        solveAndFilterHighlightSteps: [steps.length],
        headerLaTeX: hTex,
        subHeaderLaTeX: '$stdEqTex \\implies x = ${solved.root2Tex} \\text{ or } ${solved.root1Tex}',
        card1Title: 'Equation',
        card1LaTeX: stdEqTex,
        card2Title: 'Root 1',
        card2LaTeX: '\\mathbf{${solved.root2Tex}}',
        card3Title: 'Root 2',
        card3LaTeX: '\\mathbf{${solved.root1Tex}}',
        bottomSummaryLaTeX:
        '\\therefore \\; x = \\mathbf{${solved.root2Tex}} \\text{ or } \\mathbf{${solved.root1Tex}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: AGE WORD PROBLEMS (EXAMPLE 13, EX. 3g Q5, Q6, Q12, Q18)
  // ===========================================================================

  static QuadraticWordProblemResult _solveAgeWordProblem({
    required int subOption,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    // SubOption 0: Parent is k times as old as child; shift t yrs (neg = ago, pos = future), product = P (Example 13 & Q18)
    if (subOption == 0) {
      final double k = _parsePositive(p1Raw, 'Age multiple (k times as old)');
      final double t = _parseNumber(p2Raw, 'Years shift (e.g. -5 for 5 years ago, +3 for 3 years ahead)');
      final double prod = _parsePositive(p3Raw, 'Product of their ages then (P)');

      final String shiftPhrase = t < 0
          ? '${fmt(t.abs())} years ago'
          : (t > 0 ? 'In ${fmt(t)} years\' time' : 'At present');
      String shiftExpr(String base) => t == 0
          ? base
          : (t < 0 ? '$base - ${fmt(t.abs())}' : '$base + ${fmt(t)}');

      final double a = k;
      final double b = (k + 1.0) * t;
      final double c = t * t - prod;
      final String stdEqTex = '${_formatQuadraticLaTeX(a, b, c)} = 0';

      final List<String> given = [
        'Parent is ${fmt(k)} times as old as child (if child = x, parent = ${fmt(k)}x)',
        '$shiftPhrase, the product of their ages is ${fmt(prod)}',
      ];

      final List<QuadraticWordProblemStep> steps = [
        QuadraticWordProblemStep(
          stepNumber: 1,
          ruleUsed: 'Define Present Ages & Apply Time Shift to BOTH People!',
          title: 'Step 1: Let Child = **x**, Parent = **${fmt(k)}x** → $shiftPhrase: **(${shiftExpr("x")})** & **(${shiftExpr("${fmt(k)}x")})**!',
          description:
          '• **Important Age Rule:** Time shifts apply equally to **BOTH** people ($shiftPhrase changes BOTH ages by **${t >= 0 ? "+${fmt(t)}" : fmt(t)}**).\n'
              '• Multiply their shifted ages together to equal **${fmt(prod)}**:',
          mathLinesLaTeX: [
            '\\text{Present ages: Child} = x \\text{ yrs}, \\quad \\text{Parent} = ${fmt(k)}x \\text{ yrs}',
            '\\text{$shiftPhrase: Child} = (${shiftExpr("x")}), \\quad \\text{Parent} = (${shiftExpr("${fmt(k)}x")})',
            '(${shiftExpr("x")})(${shiftExpr("${fmt(k)}x")}) = ${fmt(prod)}',
          ],
          isRuleRecall: true,
        ),
        QuadraticWordProblemStep(
          stepNumber: 2,
          ruleUsed: 'Expand Both Brackets Carefully & Rearrange to Standard Form = 0',
          title: 'Step 2: Expand & Rearrange → **\$$stdEqTex\$**!',
          description:
          '• Expand term-by-term (**\$x \\times ${fmt(k)}x = ${fmt(k)}x^2\$**, outer **\$${fmt(t)}x\$**, inner **\$${fmt(k * t)}x\$**, last **\$${fmt(t * t)}\$**) and subtract **${fmt(prod)}**:',
          mathLinesLaTeX: [
            '${fmt(k)}x^2 + (${fmt(t)} + ${fmt(k * t)})x + ${fmt(t * t)} = ${fmt(prod)}',
            '${fmt(k)}x^2 ${b >= 0 ? "+ ${fmt(b)}x" : "- ${fmt(b.abs())}x"} + ${fmt(t * t)} - ${fmt(prod)} = 0',
            '\\mathbf{$stdEqTex}',
          ],
        ),
      ];

      final solved = _solveFormedQuadratic(
        aRaw: a,
        bRaw: b,
        cRaw: c,
        startStepNum: 3,
      );
      steps.addAll(solved.steps);

      // Physical sense check: age must be > 0 AND shifted age (x + t) must be > 0!
      final bool acc1 = solved.root1Val > 0 && (solved.root1Val + t) > 0;
      final bool acc2 = solved.root2Val > 0 && (solved.root2Val + t) > 0;
      if (!acc1 && !acc2) {
        throw const FormatException(
          'Neither root gives realistic positive ages both now and at the shifted time. Please check the values.',
        );
      }

      final double validChild = acc1 ? solved.root1Val : solved.root2Val;
      final String validChildTex = acc1 ? solved.root1Tex : solved.root2Tex;
      final double validParent = k * validChild;
      final double shiftedChild = validChild + t;
      final double shiftedParent = validParent + t;

      steps.add(QuadraticWordProblemStep(
        stepNumber: steps.length + 1,
        ruleUsed: 'Reject Non-Sensible Roots (Ages Cannot Be Negative!) & Verify',
        title: 'Step ${steps.length + 1}: Child = **${fmt(validChild)} yrs**, Parent = **${fmt(validParent)} yrs** ✓!',
        description:
        '• **Physical Check (Like Example 13):** An age cannot be negative (and at **$shiftPhrase**, both people must already be born!).\n'
            '• Therefore we reject **\$x = ${acc1 ? solved.root2Tex : solved.root1Tex}\$** and accept **\$x = $validChildTex\$**:',
        mathLinesLaTeX: [
          '\\text{Reject } x = ${acc1 ? solved.root2Tex : solved.root1Tex} \\; (\\text{ages cannot be negative!})',
          '\\therefore \\; \\text{Child\'s present age} = \\mathbf{${fmt(validChild)}\\text{ years}}, \\quad \\text{Parent\'s present age} = ${fmt(k)} \\times ${fmt(validChild)} = \\mathbf{${fmt(validParent)}\\text{ years}}',
          '\\text{Check ($shiftPhrase): } ${fmt(shiftedParent)} \\times ${fmt(shiftedChild)} = ${fmt(prod)} \\; \\checkmark',
        ],
      ));

      final String hTex =
          '\\textbf{Age Word Problem: } (${shiftExpr("x")})(${shiftExpr("${fmt(k)}x")}) = ${fmt(prod)} \\implies \\text{Child} = \\mathbf{${fmt(validChild)}}, \\; \\text{Parent} = \\mathbf{${fmt(validParent)}}';

      return QuadraticWordProblemResult(
        toolMode: 1,
        ruleRecallTitle: 'Worked Example 13 Rule: Always Reject Negative Roots in Age Problems!',
        ruleRecallBody:
        'Apply the time shift (**${t < 0 ? "−${fmt(t.abs())}" : "+${fmt(t)}"}**) to **both** ages, solve the quadratic, and explicitly explain why the negative root is rejected!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Formed Equation': stdEqTex,
          'Child’s Present Age': '\\mathbf{${fmt(validChild)}\\text{ years}}',
          'Parent’s Present Age': '\\mathbf{${fmt(validParent)}\\text{ years}}',
          'Rejected Root': '${acc1 ? solved.root2Tex : solved.root1Tex} \\; (\\text{negative})',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; \\text{Present ages are } \\mathbf{${fmt(validChild)}\\text{ years}} \\text{ and } \\mathbf{${fmt(validParent)}\\text{ years}}',
        ]),
        steps: steps,
        canvasData: WordProblemCanvasData(
          totalSteps: steps.length,
          visualKind: WordProblemVisualKind.ageTimelineBoard,
          scenarioTitle: 'Present Multiple (${fmt(k)}×) & $shiftPhrase',
          presentAgesText: 'Child: ${fmt(validChild)} yrs   •   Parent: ${fmt(validParent)} yrs',
          shiftedAgesText:
          'Child: ${fmt(shiftedChild)} yrs   •   Parent: ${fmt(shiftedParent)} yrs   (Prod = ${fmt(prod)})',
          timeShiftLabel: shiftPhrase,
          formedEquationText: '${_formatQuadraticPlain(solved.a, solved.b, solved.c)} = 0',
          root1BadgeText: 'x = ${solved.root1Plain} ${acc1 ? "✓ Valid" : "✗ Rejected"}',
          root2BadgeText: 'x = ${solved.root2Plain} ${acc2 ? "✓ Valid" : "✗ Rejected"}',
          root1Accepted: acc1,
          root2Accepted: acc2,
          translateHighlightSteps: const [1],
          equationHighlightSteps: const [2],
          solveAndFilterHighlightSteps: [steps.length],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '$stdEqTex \\implies \\text{Child} = ${fmt(validChild)}\\text{ yrs}, \\; \\text{Parent} = ${fmt(validParent)}\\text{ yrs}',
          card1Title: 'Equation',
          card1LaTeX: stdEqTex,
          card2Title: 'Child’s Age',
          card2LaTeX: '\\mathbf{${fmt(validChild)}\\text{ yrs}}',
          card3Title: 'Parent’s Age',
          card3LaTeX: '\\mathbf{${fmt(validParent)}\\text{ yrs}}',
          bottomSummaryLaTeX:
          '\\text{Child} = \\mathbf{${fmt(validChild)}\\text{ yrs}} \\quad | \\quad \\text{Parent} = \\mathbf{${fmt(validParent)}\\text{ yrs}}',
        ),
      );
    }

    // SubOption 1: Two people differ in age by d, product of present ages = P (Ex. 3g Q5)
    if (subOption == 1) {
      final double d = _parsePositive(p1Raw, 'Age difference (d years)');
      final double prod = _parsePositive(p2Raw, 'Product of present ages (P)');

      final String stdEqTex = '${_formatQuadraticLaTeX(1, d, -prod)} = 0';
      final List<String> given = [
        'Younger person is ${fmt(d)} years younger than older person (x and x + ${fmt(d)})',
        'Product of their present ages = ${fmt(prod)}',
      ];

      final List<QuadraticWordProblemStep> steps = [
        QuadraticWordProblemStep(
          stepNumber: 1,
          ruleUsed: 'Define Younger Age = x, Older Age = x + ${fmt(d)}',
          title: 'Step 1: Translate Into **\$x(x + ${fmt(d)}) = ${fmt(prod)}\$** → **\$$stdEqTex\$**!',
          description:
          '• Let the younger person’s age be **x** years; then the older person’s age is **\$(x + ${fmt(d)})\$** years.\n'
              '• Expand **\$x(x + ${fmt(d)}) = ${fmt(prod)}\$** and bring **${fmt(prod)}** to the LHS:',
          mathLinesLaTeX: [
            '\\text{Younger} = x, \\quad \\text{Older} = x + ${fmt(d)}',
            'x(x + ${fmt(d)}) = ${fmt(prod)} \\implies x^2 + ${fmt(d)}x = ${fmt(prod)}',
            '\\mathbf{$stdEqTex}',
          ],
          isRuleRecall: true,
        ),
      ];

      final solved = _solveFormedQuadratic(
        aRaw: 1.0,
        bRaw: d,
        cRaw: -prod,
        startStepNum: 2,
      );
      steps.addAll(solved.steps);

      final double younger = solved.root1Val;
      final double older = younger + d;

      steps.add(QuadraticWordProblemStep(
        stepNumber: steps.length + 1,
        ruleUsed: 'Reject Negative Age & Verify Product',
        title: 'Step ${steps.length + 1}: Younger = **${fmt(younger)} yrs**, Older = **${fmt(older)} yrs** ✓!',
        description:
        '• Reject **\$x = ${solved.root2Tex}\$** because an age cannot be negative:',
        mathLinesLaTeX: [
          '\\text{Reject } x = ${solved.root2Tex} \\; (\\text{age cannot be negative})',
          '\\therefore \\; \\text{Younger} = \\mathbf{${fmt(younger)}\\text{ yrs}}, \\quad \\text{Older} = ${fmt(younger)} + ${fmt(d)} = \\mathbf{${fmt(older)}\\text{ yrs}}',
          '\\text{Check: } ${fmt(younger)} \\times ${fmt(older)} = ${fmt(prod)} \\; \\checkmark',
        ],
      ));

      final String hTex =
          '\\textbf{Age Difference Problem: } x(x + ${fmt(d)}) = ${fmt(prod)} \\implies \\mathbf{${fmt(younger)}\\text{ yrs \\& } ${fmt(older)}\\text{ yrs}}';

      return QuadraticWordProblemResult(
        toolMode: 1,
        ruleRecallTitle: 'Age Difference Problems Always Reject the Negative Root!',
        ruleRecallBody:
        'Set up **\$x(x + ${fmt(d)}) = ${fmt(prod)}\$**, solve for **x**, reject the negative root, and add **${fmt(d)}** to find the older person’s age!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Formed Equation': stdEqTex,
          'Younger Age': '\\mathbf{${fmt(younger)}\\text{ years}}',
          'Older Age': '\\mathbf{${fmt(older)}\\text{ years}}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; \\text{Their ages are } \\mathbf{${fmt(younger)}\\text{ years}} \\text{ and } \\mathbf{${fmt(older)}\\text{ years}}',
        ]),
        steps: steps,
        canvasData: WordProblemCanvasData(
          totalSteps: steps.length,
          visualKind: WordProblemVisualKind.ageTimelineBoard,
          scenarioTitle: 'Age Difference = ${fmt(d)} yrs, Product = ${fmt(prod)}',
          presentAgesText: 'Younger: ${fmt(younger)} yrs   •   Older: ${fmt(older)} yrs',
          shiftedAgesText: 'Check Product: ${fmt(younger)} × ${fmt(older)} = ${fmt(prod)} ✓',
          timeShiftLabel: 'Present Ages',
          formedEquationText: '${_formatQuadraticPlain(1, d, -prod)} = 0',
          root1BadgeText: 'x = ${solved.root1Plain} ✓ Valid',
          root2BadgeText: 'x = ${solved.root2Plain} ✗ Rejected (Negative)',
          root1Accepted: true,
          root2Accepted: false,
          translateHighlightSteps: const [1],
          equationHighlightSteps: const [2],
          solveAndFilterHighlightSteps: [steps.length],
          headerLaTeX: hTex,
          subHeaderLaTeX: '$stdEqTex \\implies ${fmt(younger)}\\text{ yrs and } ${fmt(older)}\\text{ yrs}',
          card1Title: 'Equation',
          card1LaTeX: stdEqTex,
          card2Title: 'Younger',
          card2LaTeX: '\\mathbf{${fmt(younger)}\\text{ yrs}}',
          card3Title: 'Older',
          card3LaTeX: '\\mathbf{${fmt(older)}\\text{ yrs}}',
          bottomSummaryLaTeX:
          '\\text{Younger} = \\mathbf{${fmt(younger)}\\text{ yrs}} \\quad | \\quad \\text{Older} = \\mathbf{${fmt(older)}\\text{ yrs}}',
        ),
      );
    }

    // SubOption 2: Given present ages A and B, in how many years (future) or how many years ago (past) is product = P? (Ex. 3g Q6 & Q12)
    final double ageA = _parsePositive(p1Raw, 'First person’s present age (A)');
    final double ageB = _parsePositive(p2Raw, 'Second person’s present age (B)');
    final double targetProd = _parsePositive(p3Raw, 'Target product of ages (P)');

    final double currentProd = ageA * ageB;
    final bool isPast = targetProd < currentProd;
    // If future: (A + x)(B + x) = P -> x² + (A+B)x + (AB - P) = 0
    // If past:   (A - x)(B - x) = P -> x² - (A+B)x + (AB - P) = 0
    final double bCoeff = isPast ? -(ageA + ageB) : (ageA + ageB);
    final double cCoeff = currentProd - targetProd;
    final String opSign = isPast ? '-' : '+';
    final String timeWord = isPast ? 'years ago' : 'years\' time';
    final String stdEqTex = '${_formatQuadraticLaTeX(1, bCoeff, cCoeff)} = 0';

    final List<String> given = [
      'Present ages: ${fmt(ageA)} years and ${fmt(ageB)} years (current product = ${fmt(currentProd)})',
      'Target product = ${fmt(targetProd)} → Since ${fmt(targetProd)} ${isPast ? "<" : ">"} ${fmt(currentProd)}, we look into the ${isPast ? "PAST (x years ago)" : "FUTURE (in x years’ time)"}',
    ];

    final List<QuadraticWordProblemStep> steps = [
      QuadraticWordProblemStep(
        stepNumber: 1,
        ruleUsed: 'Let Time Interval = x Years (${isPast ? "Subtract x from Both Ages" : "Add x to Both Ages"})',
        title: 'Step 1: Set Up **\$(${fmt(ageA)} $opSign x)(${fmt(ageB)} $opSign x) = ${fmt(targetProd)}\$** → **\$$stdEqTex\$**!',
        description:
        '• Let the required number of years be **x**.\n'
            '• ${isPast ? "x years ago" : "In x years’ time"}, their ages ${isPast ? "were" : "will be"} **\$(${fmt(ageA)} $opSign x)\$** and **\$(${fmt(ageB)} $opSign x)\$**.\n'
            '• Expand and rearrange into standard form:',
        mathLinesLaTeX: [
          '(${fmt(ageA)} $opSign x)(${fmt(ageB)} $opSign x) = ${fmt(targetProd)}',
          '${fmt(currentProd)} $opSign ${fmt(ageA + ageB)}x + x^2 = ${fmt(targetProd)}',
          '\\mathbf{$stdEqTex}',
        ],
        isRuleRecall: true,
      ),
    ];

    final solved = _solveFormedQuadratic(
      aRaw: 1.0,
      bRaw: bCoeff,
      cRaw: cCoeff,
      startStepNum: 2,
    );
    steps.addAll(solved.steps);

    // Physical filter:
    // Future: x > 0
    // Past:   0 < x < min(ageA, ageB) (cannot go back before the younger person was born!)
    final double minAge = math.min(ageA, ageB);
    final bool acc1 =
        solved.root1Val > 0 && (!isPast || solved.root1Val < minAge);
    final bool acc2 =
        solved.root2Val > 0 && (!isPast || solved.root2Val < minAge);

    if (!acc1 && !acc2) {
      throw const FormatException(
        'No realistic time interval exists for these ages and product. Please check the values.',
      );
    }

    final double validX = acc1 ? solved.root1Val : solved.root2Val;
    final String validXTex = acc1 ? solved.root1Tex : solved.root2Tex;
    final String rejectedXTex = acc1 ? solved.root2Tex : solved.root1Tex;
    final double shiftedA = isPast ? ageA - validX : ageA + validX;
    final double shiftedB = isPast ? ageB - validX : ageB + validX;

    steps.add(QuadraticWordProblemStep(
      stepNumber: steps.length + 1,
      ruleUsed: isPast
          ? 'Reject Root Larger Than Younger Person’s Age ($minAge yrs) & Verify'
          : 'Reject Negative Time Interval & Verify',
      title: 'Step ${steps.length + 1}: Required Time = **\$${validXTex}\$ $timeWord** ✓!',
      description: isPast
          ? '• Because the younger person is only **${fmt(minAge)} years old**, we cannot go back **$rejectedXTex years** (they were not yet born!). So reject **\$x = $rejectedXTex\$** and accept **\$x = $validXTex\$**:'
          : '• Time into the future must be positive, so reject **\$x = $rejectedXTex\$** and accept **\$x = $validXTex\$**:',
      mathLinesLaTeX: [
        '\\text{Reject } x = $rejectedXTex \\; (${isPast ? "\\text{exceeds younger age } ${fmt(minAge)}" : "\\text{time cannot be negative}"})',
        '\\therefore \\; x = \\mathbf{$validXTex\\text{ $timeWord}}',
        '\\text{Check: } ${fmt(shiftedA)} \\times ${fmt(shiftedB)} = ${fmt(targetProd)} \\; \\checkmark',
      ],
    ));

    final String hTex =
        '\\textbf{Time Shift Age Problem: } (${fmt(ageA)} $opSign x)(${fmt(ageB)} $opSign x) = ${fmt(targetProd)} \\implies x = \\mathbf{$validXTex\\text{ $timeWord}}';

    return QuadraticWordProblemResult(
      toolMode: 1,
      ruleRecallTitle: isPast
          ? 'Past-Age Guardrail: x Years Ago Must Be Less Than the Younger Person’s Age!'
          : 'Future-Age Guardrail: Years Ahead Must Be Positive!',
      ruleRecallBody:
      'Even when both roots are positive (like Exercise 3g Q12: **5** and **40**), a child aged **8** cannot have lived **40 years ago** — always check BOTH ages stay positive!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Formed Equation': stdEqTex,
        'Time Interval': '\\mathbf{$validXTex\\text{ $timeWord}}',
        'Ages Then': '${fmt(shiftedA)}\\text{ yrs \\& } ${fmt(shiftedB)}\\text{ yrs}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\mathbf{$validXTex\\text{ $timeWord}} \\; (\\text{when ages are } ${fmt(shiftedA)} \\text{ and } ${fmt(shiftedB)})',
      ]),
      steps: steps,
      canvasData: WordProblemCanvasData(
        totalSteps: steps.length,
        visualKind: WordProblemVisualKind.ageTimelineBoard,
        scenarioTitle: 'Present Ages ${fmt(ageA)} & ${fmt(ageB)} → Target Prod. = ${fmt(targetProd)}',
        presentAgesText: 'Now: ${fmt(ageA)} yrs  &  ${fmt(ageB)} yrs  (Prod = ${fmt(currentProd)})',
        shiftedAgesText:
        'Then: ${fmt(shiftedA)} yrs  &  ${fmt(shiftedB)} yrs  (Prod = ${fmt(targetProd)})',
        timeShiftLabel: '$validXTex $timeWord',
        formedEquationText: '${_formatQuadraticPlain(1, bCoeff, cCoeff)} = 0',
        root1BadgeText: 'x = ${solved.root1Plain} ${acc1 ? "✓ Valid" : "✗ Rejected"}',
        root2BadgeText: 'x = ${solved.root2Plain} ${acc2 ? "✓ Valid" : "✗ Rejected"}',
        root1Accepted: acc1,
        root2Accepted: acc2,
        translateHighlightSteps: const [1],
        equationHighlightSteps: const [2],
        solveAndFilterHighlightSteps: [steps.length],
        headerLaTeX: hTex,
        subHeaderLaTeX: '$stdEqTex \\implies x = \\mathbf{$validXTex\\text{ $timeWord}}',
        card1Title: 'Equation',
        card1LaTeX: stdEqTex,
        card2Title: 'Valid Time',
        card2LaTeX: '\\mathbf{$validXTex\\text{ yrs}}',
        card3Title: 'Ages Then',
        card3LaTeX: '${fmt(shiftedA)} \\& ${fmt(shiftedB)}',
        bottomSummaryLaTeX:
        '\\therefore \\; x = \\mathbf{$validXTex\\text{ $timeWord}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: AREA & GEOMETRY WORD PROBLEMS (EX. 3g Q2, Q4, Q9, Q20)
  // ===========================================================================

  static QuadraticWordProblemResult _solveGeometryAreaProblem({
    required int subOption,
    required String p1Raw,
    required String p2Raw,
    required String unit,
  }) {
    // SubOption 0: Rectangle — Length is d more than width, Area = A (Ex. 3g Q2 & Q9)
    if (subOption == 0) {
      final double d = _parsePositive(p1Raw, 'Difference between length and width (d)');
      final double area = _parsePositive(p2Raw, 'Area of rectangle (A)');
      final String stdEqTex = '${_formatQuadraticLaTeX(1, d, -area)} = 0';

      final List<String> given = [
        'Rectangle with length ${fmt(d)} $unit longer than width (width = x $unit, length = x + ${fmt(d)} $unit)',
        'Area of rectangle = ${fmt(area)} $unit²',
      ];

      final List<QuadraticWordProblemStep> steps = [
        QuadraticWordProblemStep(
          stepNumber: 1,
          ruleUsed: 'Area of a Rectangle = Length × Width',
          title: 'Step 1: Let Width = **x $unit**, Length = **(x + ${fmt(d)}) $unit** → **\$x(x + ${fmt(d)}) = ${fmt(area)}\$**!',
          description:
          '• Substitute **Width = x** and **Length = x + ${fmt(d)}** into **\$\\text{Area} = \\text{Length} \\times \\text{Width}\$**, expand, and rearrange to **= 0**:',
          mathLinesLaTeX: [
            '\\text{Area} = \\text{Width} \\times \\text{Length} \\implies x(x + ${fmt(d)}) = ${fmt(area)}',
            'x^2 + ${fmt(d)}x = ${fmt(area)}',
            '\\mathbf{$stdEqTex}',
          ],
          isRuleRecall: true,
        ),
      ];

      final solved = _solveFormedQuadratic(
        aRaw: 1.0,
        bRaw: d,
        cRaw: -area,
        startStepNum: 2,
      );
      steps.addAll(solved.steps);

      final double w = solved.root1Val;
      final double l = w + d;

      steps.add(QuadraticWordProblemStep(
        stepNumber: steps.length + 1,
        ruleUsed: 'Reject Negative Length & State Both Dimensions with Units ($unit)',
        title: 'Step ${steps.length + 1}: Width = **${fmt(w)} $unit**, Length = **${fmt(l)} $unit** ✓!',
        description:
        '• A physical length cannot be negative, so reject **\$x = ${solved.root2Tex}\$** and accept **\$x = ${solved.root1Tex}\$**:',
        mathLinesLaTeX: [
          '\\text{Reject } x = ${solved.root2Tex} \\; (\\text{length cannot be negative})',
          '\\therefore \\; \\text{Width} = \\mathbf{${fmt(w)}\\text{ $unit}}, \\quad \\text{Length} = ${fmt(w)} + ${fmt(d)} = \\mathbf{${fmt(l)}\\text{ $unit}}',
          '\\text{Check Area: } ${fmt(l)} \\times ${fmt(w)} = ${fmt(area)}\\text{ $unit}^2 \\; \\checkmark',
        ],
      ));

      final String hTex =
          '\\textbf{Rectangle Area: } x(x + ${fmt(d)}) = ${fmt(area)} \\implies \\mathbf{${fmt(l)}\\text{ $unit} \\times ${fmt(w)}\\text{ $unit}}';

      return QuadraticWordProblemResult(
        toolMode: 2,
        ruleRecallTitle: 'Geometry Guardrail: Lengths & Widths Must Always Be Positive!',
        ruleRecallBody:
        'Form **\$\\text{Width} \\times \\text{Length} = \\text{Area}\$**, reject the negative root, and always include units (**$unit** and **$unit²**)!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Formed Equation': stdEqTex,
          'Width': '\\mathbf{${fmt(w)}\\text{ $unit}}',
          'Length': '\\mathbf{${fmt(l)}\\text{ $unit}}',
          'Area Check': '${fmt(area)}\\text{ $unit}^2',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; \\text{Dimensions: } \\mathbf{${fmt(l)}\\text{ $unit} \\times ${fmt(w)}\\text{ $unit}}',
        ]),
        steps: steps,
        canvasData: WordProblemCanvasData(
          totalSteps: steps.length,
          visualKind: WordProblemVisualKind.geometryShapeBoard,
          shapeSubKind: 'rectangle',
          scenarioTitle: 'Rectangle Area = ${fmt(area)} $unit²',
          primaryDim1: l,
          primaryDim2: w,
          dim1Label: 'Length = x + ${fmt(d)} = ${fmt(l)} $unit',
          dim2Label: 'Width = x = ${fmt(w)} $unit',
          areaLabel: 'Area = ${fmt(area)} $unit²',
          unitLabel: unit,
          translateHighlightSteps: const [1],
          equationHighlightSteps: const [2],
          solveAndFilterHighlightSteps: [steps.length],
          headerLaTeX: hTex,
          subHeaderLaTeX: '$stdEqTex \\implies \\text{Width} = ${fmt(w)}\\text{ $unit}, \\; \\text{Length} = ${fmt(l)}\\text{ $unit}',
          card1Title: 'Equation',
          card1LaTeX: stdEqTex,
          card2Title: 'Width',
          card2LaTeX: '\\mathbf{${fmt(w)}\\text{ $unit}}',
          card3Title: 'Length',
          card3LaTeX: '\\mathbf{${fmt(l)}\\text{ $unit}}',
          bottomSummaryLaTeX:
          '\\text{Length} = \\mathbf{${fmt(l)}\\text{ $unit}} \\quad | \\quad \\text{Width} = \\mathbf{${fmt(w)}\\text{ $unit}}',
        ),
      );
    }

    // SubOption 1: Two square rooms, one is d longer each way, total floor area = A (Ex. 3g Q4)
    if (subOption == 1) {
      final double d = _parsePositive(p1Raw, 'Side difference between the two squares (d)');
      final double totalArea = _parsePositive(p2Raw, 'Total floor area of both rooms (A)');
      final double cNet = d * d - totalArea;
      final String rawStd = '${_formatQuadraticLaTeX(2, 2 * d, cNet)} = 0';

      final List<String> given = [
        'Two square rooms: smaller room side = x $unit, larger room side = (x + ${fmt(d)}) $unit',
        'Total floor area = ${fmt(totalArea)} $unit²',
      ];

      final List<QuadraticWordProblemStep> steps = [
        QuadraticWordProblemStep(
          stepNumber: 1,
          ruleUsed: 'Total Area = Area of Square 1 + Area of Square 2 = x² + (x + d)²',
          title: 'Step 1: Set Up **\$x^2 + (x + ${fmt(d)})^2 = ${fmt(totalArea)}\$** and Expand → **\$$rawStd\$**!',
          description:
          '• Area of smaller square room = **\$x^2\$**; area of larger square room = **\$(x + ${fmt(d)})^2\$**.\n'
              '• Expand **\$(x + ${fmt(d)})^2 = x^2 + ${fmt(2 * d)}x + ${fmt(d * d)}\$** and move **${fmt(totalArea)}** to LHS:',
          mathLinesLaTeX: [
            'x^2 + (x + ${fmt(d)})^2 = ${fmt(totalArea)}',
            'x^2 + x^2 + ${fmt(2 * d)}x + ${fmt(d * d)} = ${fmt(totalArea)}',
            '\\mathbf{$rawStd}',
          ],
          isRuleRecall: true,
        ),
      ];

      final solved = _solveFormedQuadratic(
        aRaw: 2.0,
        bRaw: 2.0 * d,
        cRaw: cNet,
        startStepNum: 2,
      );
      steps.addAll(solved.steps);

      final double s1 = solved.root1Val;
      final double s2 = s1 + d;

      steps.add(QuadraticWordProblemStep(
        stepNumber: steps.length + 1,
        ruleUsed: 'Reject Negative Side & State Dimensions of Both Square Rooms',
        title: 'Step ${steps.length + 1}: Rooms Are **${fmt(s1)} $unit × ${fmt(s1)} $unit** and **${fmt(s2)} $unit × ${fmt(s2)} $unit** ✓!',
        description:
        '• Reject **\$x = ${solved.root2Tex}\$** since room side lengths must be positive:',
        mathLinesLaTeX: [
          '\\text{Reject } x = ${solved.root2Tex} \\; (\\text{side length cannot be negative})',
          '\\text{Room 1: } \\mathbf{${fmt(s1)}\\text{ $unit} \\times ${fmt(s1)}\\text{ $unit}} \\; (${fmt(s1 * s1)}\\text{ $unit}^2)',
          '\\text{Room 2: } \\mathbf{${fmt(s2)}\\text{ $unit} \\times ${fmt(s2)}\\text{ $unit}} \\; (${fmt(s2 * s2)}\\text{ $unit}^2)',
          '\\text{Check Total: } ${fmt(s1 * s1)} + ${fmt(s2 * s2)} = ${fmt(totalArea)}\\text{ $unit}^2 \\; \\checkmark',
        ],
      ));

      final String hTex =
          '\\textbf{Two Square Rooms: } x^2 + (x + ${fmt(d)})^2 = ${fmt(totalArea)} \\implies \\mathbf{${fmt(s1)}\\text{ $unit \\& } ${fmt(s2)}\\text{ $unit}}';

      return QuadraticWordProblemResult(
        toolMode: 2,
        ruleRecallTitle: 'Two Square Rooms: Expand x² + (x + d)² and Divide Through by 2!',
        ruleRecallBody:
        'Adding the areas of two squares gives **\$2x^2 + 2dx + d^2 = A\$** — always reject the negative root for room dimensions!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Smaller Square Room': '\\mathbf{${fmt(s1)}\\text{ $unit} \\times ${fmt(s1)}\\text{ $unit}}',
          'Larger Square Room': '\\mathbf{${fmt(s2)}\\text{ $unit} \\times ${fmt(s2)}\\text{ $unit}}',
          'Total Area Check': '${fmt(totalArea)}\\text{ $unit}^2',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; \\text{Rooms are } \\mathbf{${fmt(s1)}\\text{ $unit}} \\text{ square and } \\mathbf{${fmt(s2)}\\text{ $unit}} \\text{ square}',
        ]),
        steps: steps,
        canvasData: WordProblemCanvasData(
          totalSteps: steps.length,
          visualKind: WordProblemVisualKind.geometryShapeBoard,
          shapeSubKind: 'twoSquares',
          scenarioTitle: 'Two Square Rooms: Total Area = ${fmt(totalArea)} $unit²',
          primaryDim1: s1,
          primaryDim2: s2,
          dim1Label: '${fmt(s1)} × ${fmt(s1)} $unit',
          dim2Label: '${fmt(s2)} × ${fmt(s2)} $unit',
          areaLabel: '${fmt(s1 * s1)} + ${fmt(s2 * s2)} = ${fmt(totalArea)} $unit²',
          unitLabel: unit,
          translateHighlightSteps: const [1],
          equationHighlightSteps: const [2],
          solveAndFilterHighlightSteps: [steps.length],
          headerLaTeX: hTex,
          subHeaderLaTeX: '${_formatQuadraticLaTeX(solved.a, solved.b, solved.c)} = 0 \\implies ${fmt(s1)}\\text{ $unit} \\text{ and } ${fmt(s2)}\\text{ $unit}',
          card1Title: 'Simplified Eq.',
          card1LaTeX: '${_formatQuadraticLaTeX(solved.a, solved.b, solved.c)} = 0',
          card2Title: 'Room 1 Side',
          card2LaTeX: '\\mathbf{${fmt(s1)}\\text{ $unit}}',
          card3Title: 'Room 2 Side',
          card3LaTeX: '\\mathbf{${fmt(s2)}\\text{ $unit}}',
          bottomSummaryLaTeX:
          '\\text{Room 1: } ${fmt(s1)}\\text{ $unit} \\times ${fmt(s1)}\\text{ $unit} \\quad | \\quad \\text{Room 2: } ${fmt(s2)}\\text{ $unit} \\times ${fmt(s2)}\\text{ $unit}',
        ),
      );
    }

    // SubOption 2: Triangle — Base is d longer than height, Area = A (Ex. 3g Q20)
    final double d = _parsePositive(p1Raw, 'Difference between base and height (d)');
    final double area = _parsePositive(p2Raw, 'Area of triangle (A)');
    final double twoArea = 2.0 * area;
    final String stdEqTex = '${_formatQuadraticLaTeX(1, d, -twoArea)} = 0';

    final List<String> given = [
      'Triangle with base ${fmt(d)} $unit longer than its corresponding height (height = x $unit, base = x + ${fmt(d)} $unit)',
      'Area of triangle = ${fmt(area)} $unit²',
    ];

    final List<QuadraticWordProblemStep> steps = [
      QuadraticWordProblemStep(
        stepNumber: 1,
        ruleUsed: 'Area of a Triangle = ½ × Base × Height (Multiply Both Sides by 2!)',
        title: 'Step 1: Substitute Into **\$\\frac{1}{2}bh = ${fmt(area)}\$** and Multiply by 2 → **\$$stdEqTex\$**!',
        description:
        '• Let the height be **x $unit**; then the base is **\$(x + ${fmt(d)})\$ $unit**.\n'
            '• Multiply both sides of **\$\\frac{1}{2}(x + ${fmt(d)})x = ${fmt(area)}\$** by **2** to clear the fraction **\$\\frac{1}{2}\$** first:',
        mathLinesLaTeX: [
          '\\text{Area} = \\frac{1}{2} \\times \\text{base} \\times \\text{height}',
          '\\frac{1}{2}(x + ${fmt(d)})x = ${fmt(area)}',
          'x(x + ${fmt(d)}) = 2 \\times ${fmt(area)} = ${fmt(twoArea)} \\quad (\\text{Multiply both sides by } 2)',
          'x^2 + ${fmt(d)}x = ${fmt(twoArea)} \\implies \\mathbf{$stdEqTex}',
        ],
        isRuleRecall: true,
      ),
    ];

    final solved = _solveFormedQuadratic(
      aRaw: 1.0,
      bRaw: d,
      cRaw: -twoArea,
      startStepNum: 2,
    );
    steps.addAll(solved.steps);

    final double h = solved.root1Val;
    final double base = h + d;

    steps.add(QuadraticWordProblemStep(
      stepNumber: steps.length + 1,
      ruleUsed: 'Reject Negative Height & Compute Base = h + ${fmt(d)}',
      title: 'Step ${steps.length + 1}: Height = **${fmt(h)} $unit**, Base = **${fmt(base)} $unit** ✓!',
      description:
      '• Reject **\$x = ${solved.root2Tex}\$** because height must be positive; then add **${fmt(d)}** to obtain the base:',
      mathLinesLaTeX: [
        '\\text{Reject } x = ${solved.root2Tex} \\; (\\text{height cannot be negative})',
        '\\text{Height} = \\mathbf{${fmt(h)}\\text{ $unit}}, \\qquad \\text{Base} = ${fmt(h)} + ${fmt(d)} = \\mathbf{${fmt(base)}\\text{ $unit}}',
        '\\text{Check Area: } \\frac{1}{2} \\times ${fmt(base)} \\times ${fmt(h)} = ${fmt(area)}\\text{ $unit}^2 \\; \\checkmark',
      ],
    ));

    final String hTex =
        '\\textbf{Triangle Area: } \\frac{1}{2}x(x + ${fmt(d)}) = ${fmt(area)} \\implies \\text{Base} = \\mathbf{${fmt(base)}\\text{ $unit}}, \\; \\text{Height} = \\mathbf{${fmt(h)}\\text{ $unit}}';

    return QuadraticWordProblemResult(
      toolMode: 2,
      ruleRecallTitle: 'Don’t Forget the ½ in Triangle Area: Always Multiply Area by 2 First!',
      ruleRecallBody:
      'From **\$\\frac{1}{2} \\times \\text{base} \\times \\text{height} = ${fmt(area)}\$**, multiplying both sides by **2** clears the fraction immediately: **\$x(x + ${fmt(d)}) = ${fmt(twoArea)}\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Formed Equation': stdEqTex,
        'Height': '\\mathbf{${fmt(h)}\\text{ $unit}}',
        'Base': '\\mathbf{${fmt(base)}\\text{ $unit}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\text{Base} = \\mathbf{${fmt(base)}\\text{ $unit}}, \\quad \\text{Height} = \\mathbf{${fmt(h)}\\text{ $unit}}',
      ]),
      steps: steps,
      canvasData: WordProblemCanvasData(
        totalSteps: steps.length,
        visualKind: WordProblemVisualKind.geometryShapeBoard,
        shapeSubKind: 'triangle',
        scenarioTitle: 'Triangle: Base = Height + ${fmt(d)} $unit, Area = ${fmt(area)} $unit²',
        primaryDim1: base,
        primaryDim2: h,
        dim1Label: 'Base = x + ${fmt(d)} = ${fmt(base)} $unit',
        dim2Label: 'Height = x = ${fmt(h)} $unit',
        areaLabel: 'Area = ½(${fmt(base)})(${fmt(h)}) = ${fmt(area)} $unit²',
        unitLabel: unit,
        translateHighlightSteps: const [1],
        equationHighlightSteps: const [2],
        solveAndFilterHighlightSteps: [steps.length],
        headerLaTeX: hTex,
        subHeaderLaTeX: '$stdEqTex \\implies \\text{Height} = ${fmt(h)}\\text{ $unit}, \\; \\text{Base} = ${fmt(base)}\\text{ $unit}',
        card1Title: 'Equation',
        card1LaTeX: stdEqTex,
        card2Title: 'Height',
        card2LaTeX: '\\mathbf{${fmt(h)}\\text{ $unit}}',
        card3Title: 'Base',
        card3LaTeX: '\\mathbf{${fmt(base)}\\text{ $unit}}',
        bottomSummaryLaTeX:
        '\\text{Base} = \\mathbf{${fmt(base)}\\text{ $unit}} \\quad | \\quad \\text{Height} = \\mathbf{${fmt(h)}\\text{ $unit}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: PATH / BORDER / STRIP OF CONSTANT WIDTH (EX. 3g Q10 & Q11)
  // ===========================================================================

  static QuadraticWordProblemResult _solveBorderPathStripProblem({
    required int subOption, // 0 = added path (L+x)(W+x) = A_new, 1 = cut strip (L-x)(W-x) = A_new
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String unit,
  }) {
    final double origL = _parsePositive(p1Raw, 'Original Length (L)');
    final double origW = _parsePositive(p2Raw, 'Original Width (W)');
    final double newArea = _parsePositive(p3Raw, 'New / Resulting Area (A)');
    final double origArea = origL * origW;
    final bool isAdded = subOption == 0;

    if (isAdded && newArea <= origArea + _eps) {
      throw FormatException(
        'When adding a path around a ${fmt(origL)} × ${fmt(origW)} plot (original area = ${fmt(origArea)} $unit²), the new total area must be strictly GREATER than ${fmt(origArea)} $unit².',
      );
    }
    if (!isAdded && newArea >= origArea - _eps) {
      throw FormatException(
        'When cutting strips off a ${fmt(origL)} × ${fmt(origW)} cardboard (original area = ${fmt(origArea)} $unit²), the remaining area must be strictly LESS than ${fmt(origArea)} $unit².',
      );
    }

    // Added path along ONE side and ONE end: (L + x)(W + x) = A_new -> x² + (L + W)x + (LW - A_new) = 0
    // Cut strip off ONE side and ONE end:    (L - x)(W - x) = A_new -> x² - (L + W)x + (LW - A_new) = 0
    final String sign = isAdded ? '+' : '-';
    final double bCoeff = isAdded ? (origL + origW) : -(origL + origW);
    final double cCoeff = origArea - newArea;
    final String stdEqTex = '${_formatQuadraticLaTeX(1, bCoeff, cCoeff)} = 0';

    final List<String> given = [
      'Original rectangle dimensions: ${fmt(origL)} $unit by ${fmt(origW)} $unit (original area = ${fmt(origArea)} $unit²)',
      isAdded
          ? 'Path of constant width x $unit added along ONE side and ONE end → new dimensions: (${fmt(origL)} + x) by (${fmt(origW)} + x)'
          : 'Strips of equal width x $unit cut off ONE side and ONE end → remaining dimensions: (${fmt(origL)} − x) by (${fmt(origW)} − x)',
      '${isAdded ? "Total area (plot + path)" : "Remaining cardboard area"} = ${fmt(newArea)} $unit²',
    ];

    final List<QuadraticWordProblemStep> steps = [
      QuadraticWordProblemStep(
        stepNumber: 1,
        ruleUsed: 'Sketch New Dimensions Along ONE Side & ONE End (Add/Subtract x Once!)',
        title: 'Step 1: Write New Dimensions **(${fmt(origL)} $sign x)** by **(${fmt(origW)} $sign x)** → Area = **${fmt(newArea)} $unit²**!',
        description:
        '• Notice the strip/path is along **ONE side and ONE end** (forming an L-shape), so the length changes by **x** (not 2x!) and the width changes by **x**.\n'
            '• Multiply the new length and new width together to equal **${fmt(newArea)}**:',
        mathLinesLaTeX: [
          '\\text{New Length} = (${fmt(origL)} $sign x)\\text{ $unit}, \\qquad \\text{New Width} = (${fmt(origW)} $sign x)\\text{ $unit}',
          '(${fmt(origL)} $sign x)(${fmt(origW)} $sign x) = ${fmt(newArea)}',
        ],
        isRuleRecall: true,
      ),
      QuadraticWordProblemStep(
        stepNumber: 2,
        ruleUsed: 'Expand Both Brackets (FOIL) & Rearrange to Standard Form = 0',
        title: 'Step 2: Expand & Simplify → **\$$stdEqTex\$**!',
        description:
        '• Expand **\$(${fmt(origL)} $sign x)(${fmt(origW)} $sign x)\$** term-by-term and subtract **${fmt(newArea)}** from both sides:',
        mathLinesLaTeX: [
          '${fmt(origArea)} $sign ${fmt(origL)}x $sign ${fmt(origW)}x + x^2 = ${fmt(newArea)}',
          'x^2 $sign ${fmt(origL + origW)}x + ${fmt(origArea)} - ${fmt(newArea)} = 0',
          '\\mathbf{$stdEqTex}',
        ],
      ),
    ];

    final solved = _solveFormedQuadratic(
      aRaw: 1.0,
      bRaw: bCoeff,
      cRaw: cCoeff,
      startStepNum: 3,
    );
    steps.addAll(solved.steps);

    final double minOrig = math.min(origL, origW);
    final bool acc1 =
        solved.root1Val > 0 && (isAdded || solved.root1Val < minOrig);
    final bool acc2 =
        solved.root2Val > 0 && (isAdded || solved.root2Val < minOrig);

    if (!acc1 && !acc2) {
      throw const FormatException(
        'No realistic strip width exists for these dimensions and area.',
      );
    }

    final double validX = acc1 ? solved.root1Val : solved.root2Val;
    final String validXTex = acc1 ? solved.root1Tex : solved.root2Tex;
    final String rejectedXTex = acc1 ? solved.root2Tex : solved.root1Tex;
    final double finalL = isAdded ? origL + validX : origL - validX;
    final double finalW = isAdded ? origW + validX : origW - validX;

    steps.add(QuadraticWordProblemStep(
      stepNumber: steps.length + 1,
      ruleUsed: isAdded
          ? 'Reject Negative Width & Verify Total Area'
          : 'Reject Strip Wider Than Original Cardboard (${fmt(minOrig)} $unit) & Verify',
      title: 'Step ${steps.length + 1}: Width of ${isAdded ? "Path" : "Strips"} = **\$$validXTex\\text{ $unit}\$** ✓!',
      description: isAdded
          ? '• A path width cannot be negative, so reject **\$x = $rejectedXTex\$** and accept **\$x = $validXTex\\text{ $unit}\$**:'
          : '• You cannot cut a **$rejectedXTex $unit** strip off a piece that is only **${fmt(minOrig)} $unit** wide! Reject **\$x = $rejectedXTex\$** and accept **\$x = $validXTex\\text{ $unit}\$**:',
      mathLinesLaTeX: [
        '\\text{Reject } x = $rejectedXTex \\; (${isAdded ? "\\text{width cannot be negative}" : "\\text{exceeds original width } ${fmt(minOrig)}\\text{ $unit}"})',
        '\\therefore \\; \\text{Width of ${isAdded ? "path" : "strips"}} = \\mathbf{$validXTex\\text{ $unit}}',
        '\\text{Check: } ${fmt(finalL)}\\text{ $unit} \\times ${fmt(finalW)}\\text{ $unit} = ${fmt(newArea)}\\text{ $unit}^2 \\; \\checkmark',
      ],
    ));

    final String hTex =
        '\\textbf{${isAdded ? "Plot + Path" : "Cardboard − Strips"}: } (${fmt(origL)} $sign x)(${fmt(origW)} $sign x) = ${fmt(newArea)} \\implies x = \\mathbf{$validXTex\\text{ $unit}}';

    return QuadraticWordProblemResult(
      toolMode: 3,
      ruleRecallTitle: isAdded
          ? 'L-Shaped Path Along One Side & One End: New Sides Are (L + x) & (W + x)!'
          : 'Cutting Strips Off One Side & One End: Reject Any Root Larger Than W!',
      ruleRecallBody:
      'Always sketch the rectangle first! Notice Exercise 3g Q11 gives two positive roots (**5** and **26**), yet **26 cm** is impossible to cut off a **14 cm** wide cardboard!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Formed Equation': stdEqTex,
        'Width of ${isAdded ? "Path" : "Strips"} (x)': '\\mathbf{$validXTex\\text{ $unit}}',
        'New Dimensions': '${fmt(finalL)}\\text{ $unit} \\times ${fmt(finalW)}\\text{ $unit}',
        'Rejected Root': '$rejectedXTex \\; (\\text{impossible})',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\text{Width } x = \\mathbf{$validXTex\\text{ $unit}}',
      ]),
      steps: steps,
      canvasData: WordProblemCanvasData(
        totalSteps: steps.length,
        visualKind: WordProblemVisualKind.borderPathStripBoard,
        shapeSubKind: isAdded ? 'addedPath' : 'cutStrip',
        scenarioTitle: isAdded
            ? 'Plot (${fmt(origL)} × ${fmt(origW)} $unit) + Path x = ${fmt(newArea)} $unit²'
            : 'Cardboard (${fmt(origL)} × ${fmt(origW)} $unit) − Strips x = ${fmt(newArea)} $unit²',
        primaryDim1: origL,
        primaryDim2: origW,
        stripWidth: validX,
        dim1Label: '${fmt(origL)} $unit',
        dim2Label: '${fmt(origW)} $unit',
        stripLabel: 'x = $validXTex $unit',
        areaLabel: '${fmt(finalL)} × ${fmt(finalW)} = ${fmt(newArea)} $unit²',
        unitLabel: unit,
        translateHighlightSteps: const [1],
        equationHighlightSteps: const [2],
        solveAndFilterHighlightSteps: [steps.length],
        headerLaTeX: hTex,
        subHeaderLaTeX: '$stdEqTex \\implies x = \\mathbf{$validXTex\\text{ $unit}}',
        card1Title: 'Equation',
        card1LaTeX: stdEqTex,
        card2Title: 'Width x',
        card2LaTeX: '\\mathbf{$validXTex\\text{ $unit}}',
        card3Title: 'New Size',
        card3LaTeX: '${fmt(finalL)} \\times ${fmt(finalW)}',
        bottomSummaryLaTeX:
        '\\therefore \\; \\text{Width } x = \\mathbf{$validXTex\\text{ $unit}} \\quad (${fmt(finalL)} \\times ${fmt(finalW)} = ${fmt(newArea)}\\text{ $unit}^2)',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: CHAPTER 3 MASTER SUMMARY REFERENCE (TEXTBOOK PAGE 41)
  // ===========================================================================

  static QuadraticWordProblemResult _solveChapter3MasterSummary() {
    const List<String> given = [
      'Complete Chapter 3 Master Reference: Algebraic Processes (1) — Quadratic Equations (Sections 3.1–3.6)',
    ];

    const List<QuadraticWordProblemStep> steps = [
      QuadraticWordProblemStep(
        stepNumber: 1,
        ruleUsed: 'Summary Point 1 — Solving by Factorisation (Section 3.1)',
        title: '1. Rearrange to **\$ax^2 + bx + c = 0\$**, Factorise LHS, & Apply Zero-Product Rule!',
        description:
        '• (i) Arrange the equation in standard form **\$ax^2 + bx + c = 0\$**.\n'
            '• (ii) Factorise the LHS completely if possible (Common factor or AC-Method).\n'
            '• (iii) Apply the Zero-Product Principle: if **\$pq = 0\$**, then either **\$p = 0\$** or **\$q = 0\$**.',
        mathLinesLaTeX: [
          'ax^2 + bx + c = 0 \\implies (px + q)(rx + s) = 0 \\implies x = -\\frac{q}{p} \\text{ or } -\\frac{s}{r}',
        ],
        isRuleRecall: true,
      ),
      QuadraticWordProblemStep(
        stepNumber: 2,
        ruleUsed: 'Summary Point 2 — When LHS Does Not Factorise (Sections 3.2, 3.3 & 3.4)',
        title: '2. Use **Completing the Square** or **The Quadratic Formula**!',
        description:
        '• **Completing the Square:** Make the coefficient of **\$x^2\$** equal to **1**, move constant to RHS, add **\$\\left(\\frac{b}{2}\\right)^2\$** to both sides, and take **\$\\pm\\sqrt{\\text{RHS}}\$**.\n'
            '• **Quadratic Formula:** Works on EVERY quadratic equation:',
        mathLinesLaTeX: [
          '\\text{Completing the Square: } x^2 + bx + \\left(\\frac{b}{2}\\right)^2 = \\left(x + \\frac{b}{2}\\right)^2',
          '\\text{Quadratic Formula: } x = \\mathbf{\\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}}',
        ],
      ),
      QuadraticWordProblemStep(
        stepNumber: 3,
        ruleUsed: 'Summary Point 3 — Sum & Product of Roots (Section 3.5)',
        title: '3. Read or Form Quadratic Equations via **\$x^2 - (\\alpha + \\beta)x + \\alpha\\beta = 0\$**!',
        description:
        '• Given **\$ax^2 + bx + c = 0\$**, the sum of roots is **\$\\alpha + \\beta = -\\frac{b}{a}\$** and the product of roots is **\$\\alpha\\beta = \\frac{c}{a}\$**.\n'
            '• Given sum and product, substitute into **\$x^2 - (\\alpha + \\beta)x + \\alpha\\beta = 0\$** and multiply by the LCM of denominators to clear fractions.',
        mathLinesLaTeX: [
          'x^2 - (\\alpha + \\beta)x + \\alpha\\beta = 0, \\qquad \\alpha + \\beta = -\\frac{b}{a}, \\qquad \\alpha\\beta = \\frac{c}{a}',
        ],
      ),
      QuadraticWordProblemStep(
        stepNumber: 4,
        ruleUsed: 'Summary Point 4 — Word Problems Leading to Quadratic Equations (Section 3.6)',
        title: '4. Define **x**, Translate, Solve, Reject Non-Sensible Roots & Verify ✓!',
        description:
        '• Express unknown quantities in terms of **x**, form and solve the quadratic equation, **discard any root that does not make physical sense** (negative ages, negative lengths, or strips wider than the cardboard), and check your final answer against the original problem statement!',
        mathLinesLaTeX: [
          '\\text{Word Statement} \\longrightarrow \\text{Let } x = \\dots \\longrightarrow ax^2 + bx + c = 0 \\longrightarrow \\text{Check \\& Reject Impossible Roots } \\checkmark',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Chapter 3 Master Summary: } \\text{All 6 Quadratic Equation Subtopics (Sections 3.1–3.6)}';

    return QuadraticWordProblemResult(
      toolMode: 4,
      ruleRecallTitle: 'SS2 Chapter 3 Complete! Master All 4 Quadratic Pillars for Exams & WAEC!',
      ruleRecallBody:
      'Factorisation, Completing the Square, the Quadratic Formula, Sum & Product of Roots, and Word Problems all connect into one unified toolkit!',
      givenSummaryItems: given,
      finalAnswersLaTeX: const {
        'Factorisation': 'pq = 0 \\implies p = 0 \\text{ or } q = 0',
        'Complete Square': 'x^2 + bx + (\\tfrac{b}{2})^2 = (x + \\tfrac{b}{2})^2',
        'Quadratic Formula': 'x = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}',
        'Sum & Product': 'x^2 - (\\alpha+\\beta)x + \\alpha\\beta = 0',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, const [
        '\\text{SS2 Chapter 3: Algebraic Processes (1) — Quadratic Equations Complete } \\checkmark',
      ]),
      steps: steps,
      canvasData: const WordProblemCanvasData(
        totalSteps: 4,
        visualKind: WordProblemVisualKind.translationAndRootFilterBoard,
        scenarioTitle: 'Chapter 3 Quadratic Equations Toolkit (Sections 3.1–3.6)',
        letVarText: '1. Factorise if Δ is a Square',
        expressionText: '2. Complete Square / Formula Always Works',
        formedEquationText: 'x = (−b ± √(b² − 4ac)) / 2a   &   x² − (α+β)x + αβ = 0',
        root1BadgeText: 'Valid Physical Root ✓ Keep & Verify',
        root2BadgeText: 'Negative Age / Length ✗ Discard',
        root1Accepted: true,
        root2Accepted: false,
        translateHighlightSteps: [1, 2],
        equationHighlightSteps: [3],
        solveAndFilterHighlightSteps: [4],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Factorisation } | \\text{ Irrational Roots } | \\text{ Completing Square } | \\text{ Formula } | \\text{ Vieta } | \\text{ Word Problems}',
        card1Title: 'Formula',
        card1LaTeX: '\\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}',
        card2Title: 'Vieta',
        card2LaTeX: 'x^2 - (\\alpha+\\beta)x + \\alpha\\beta = 0',
        card3Title: 'Word Problems',
        card3LaTeX: '\\text{Check \\& Verify}',
        bottomSummaryLaTeX:
        '\\text{Always check whether BOTH roots make sense in the original word problem!}',
      ),
    );
  }
}

class _Frac {
  final int num;
  final int den;

  const _Frac(this.num, this.den);

  factory _Frac.reduced(int n, int d) {
    if (d == 0 || n == 0) return const _Frac(0, 1);
    if (d < 0) {
      n = -n;
      d = -d;
    }
    int a = n.abs();
    int b = d;
    while (b != 0) {
      final int t = b;
      b = a % b;
      a = t;
    }
    return _Frac(n ~/ a, d ~/ a);
  }

  double get asDouble => num / den;

  String get compactLaTeX {
    if (den == 1) return '$num';
    final String sign = num < 0 ? '-' : '';
    return '$sign\\frac{${num.abs()}}{$den}';
  }

  String get fullDisplayLaTeX {
    if (den == 1) return '$num';
    final String sign = num < 0 ? '-' : '';
    final int absN = num.abs();
    final String frac = '$sign\\frac{$absN}{$den}';
    if (absN > den) {
      final int whole = absN ~/ den;
      final int rem = absN % den;
      return '$frac = $sign$whole\\frac{$rem}{$den}';
    }
    return frac;
  }

  String get plainLabel {
    if (den == 1) return '$num';
    return '$num/$den';
  }
}

class _SolvedQuadratic {
  final double a;
  final double b;
  final double c;
  final double root1Val;
  final double root2Val;
  final String root1Tex;
  final String root2Tex;
  final String root1Plain;
  final String root2Plain;
  final bool isExactRational;
  final List<QuadraticWordProblemStep> steps;

  const _SolvedQuadratic({
    required this.a,
    required this.b,
    required this.c,
    required this.root1Val,
    required this.root2Val,
    required this.root1Tex,
    required this.root2Tex,
    required this.root1Plain,
    required this.root2Plain,
    required this.isExactRational,
    required this.steps,
  });
}