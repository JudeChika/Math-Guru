import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'quadratic_formula_models.dart';

class QuadraticFormulaLogic {
  static const double _eps = 1e-9;

  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 3.4 & Exercise 3e)
  // ===========================================================================
  static const List<QuadraticFormulaPreset> examPresets = [
    // Textbook Worked Example 9 & Complete Formula Derivation
    QuadraticFormulaPreset(
      chipLabel: "Example 9: 3x² − 5x − 7 = 0 → 2.57 or −0.91",
      toolMode: 0,
      varName: 'x',
      p1: "3",
      p2: "-5",
      p3: "-7",
    ),
    QuadraticFormulaPreset(
      chipLabel: "Formula Derivation: From ax² + bx + c = 0 (p. 38)",
      toolMode: 3,
    ),

    // Exercise 3e Q1–Q10 (Rational Roots + Automatic Factorisation Check!)
    QuadraticFormulaPreset(
      chipLabel: "Ex. 3e Q1: x² + 5x + 6 = 0 → −2 or −3",
      toolMode: 0,
      varName: 'x',
      p1: "1",
      p2: "5",
      p3: "6",
    ),
    QuadraticFormulaPreset(
      chipLabel: "Ex. 3e Q4: 2x² + 5x + 3 = 0 → −1 or −1½",
      toolMode: 0,
      varName: 'x',
      p1: "2",
      p2: "5",
      p3: "3",
    ),
    QuadraticFormulaPreset(
      chipLabel: "Ex. 3e Q6: 3x² − 5x − 2 = 0 → 2 or −⅓",
      toolMode: 0,
      varName: 'x',
      p1: "3",
      p2: "-5",
      p3: "-2",
    ),
    QuadraticFormulaPreset(
      chipLabel: "Ex. 3e Q9: 6x² + 13x + 6 = 0 → −⅔ or −1½",
      toolMode: 0,
      varName: 'x',
      p1: "6",
      p2: "13",
      p3: "6",
    ),
    QuadraticFormulaPreset(
      chipLabel: "Ex. 3e Q10: 3x² − 13x − 10 = 0 → 5 or −⅔",
      toolMode: 0,
      varName: 'x',
      p1: "3",
      p2: "-13",
      p3: "-10",
    ),

    // Exercise 3e Q11–Q20 (Irrational Roots — Surd Simplification & 2 d.p.)
    QuadraticFormulaPreset(
      chipLabel: "Ex. 3e Q11: x² + 3x + 1 = 0 → −0.38 or −2.62",
      toolMode: 0,
      varName: 'x',
      p1: "1",
      p2: "3",
      p3: "1",
    ),
    QuadraticFormulaPreset(
      chipLabel: "Ex. 3e Q12: x² − 2x − 4 = 0 → 1 ± √5 (3.24, −1.24)",
      toolMode: 0,
      varName: 'x',
      p1: "1",
      p2: "-2",
      p3: "-4",
    ),
    QuadraticFormulaPreset(
      chipLabel: "Ex. 3e Q13: 2x² + 7x − 3 = 0 → 0.39 or −3.89",
      toolMode: 0,
      varName: 'x',
      p1: "2",
      p2: "7",
      p3: "-3",
    ),
    QuadraticFormulaPreset(
      chipLabel: "Ex. 3e Q15: 5x² − 6x − 3 = 0 → 1.58 or −0.38",
      toolMode: 0,
      varName: 'x',
      p1: "5",
      p2: "-6",
      p3: "-3",
    ),
    QuadraticFormulaPreset(
      chipLabel: "Ex. 3e Q18: 3x² − 12x + 10 = 0 → 2.82 or 1.18",
      toolMode: 0,
      varName: 'x',
      p1: "3",
      p2: "-12",
      p3: "10",
    ),
    QuadraticFormulaPreset(
      chipLabel: "Ex. 3e Q20: 5x² + 3x − 3 = 0 → 0.53 or −1.13",
      toolMode: 0,
      varName: 'x',
      p1: "5",
      p2: "3",
      p3: "-3",
    ),

    // Rearrange, Repeated Root & No Real Roots Edge Cases
    QuadraticFormulaPreset(
      chipLabel: "Rearrange First: 3x² − 5x = 7 → 2.57 or −0.91",
      toolMode: 1,
      varName: 'x',
      p1: "3x^2 - 5x",
      p2: "7",
    ),
    QuadraticFormulaPreset(
      chipLabel: "Discriminant Δ = 0 (Equal Roots): 4x² − 12x + 9 = 0",
      toolMode: 2,
      varName: 'x',
      p1: "4",
      p2: "-12",
      p3: "9",
    ),
    QuadraticFormulaPreset(
      chipLabel: "Discriminant Δ < 0 (No Real Roots): 2x² + 3x + 5 = 0",
      toolMode: 2,
      varName: 'x',
      p1: "2",
      p2: "3",
      p3: "5",
    ),
  ];

  // ===========================================================================
  // FORMATTING, EXACT ARITHMETIC & FULL-STEP PROTOCOL HELPERS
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

  static String formatRounded(double value, int roundingOption) {
    if (value.abs() < 1e-10) return '0';
    switch (roundingOption) {
      case 1: // 1 decimal place
        return value.toStringAsFixed(1);
      case 2: // 3 significant figures
        final double absVal = value.abs();
        final int mag = (math.log(absVal) / math.ln10).floor();
        final int decimals = math.max(0, 2 - mag);
        return value.toStringAsFixed(decimals);
      case 0:
      default: // 2 decimal places (textbook default)
        return value.toStringAsFixed(2);
    }
  }

  static String roundingLabel(int roundingOption) {
    switch (roundingOption) {
      case 1:
        return '1 decimal place';
      case 2:
        return '3 significant figures';
      case 0:
      default:
        return '2 decimal places';
    }
  }

  static String _cleanVar(String raw) {
    final String s = raw.trim().replaceAll(RegExp(r'[^a-zA-Z]'), '');
    return s.isEmpty ? 'x' : s[0];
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
    // Support simple fractions like -3/2
    if (cleaned.contains('/')) {
      final parts = cleaned.split('/');
      if (parts.length == 2) {
        final double? n = double.tryParse(parts[0]);
        final double? d = double.tryParse(parts[1]);
        if (n != null && d != null && d.abs() > _eps) {
          return n / d;
        }
      }
    }
    final double? val = double.tryParse(cleaned);
    if (val == null || val.isNaN || val.isInfinite) {
      throw FormatException('"$raw" is not a valid number for $fieldName.');
    }
    return val;
  }

  /// Formats `a*v^2 + b*v + c` cleanly in LaTeX.
  static String formatQuadraticLaTeX(double a, double b, double c, String v) {
    final StringBuffer sb = StringBuffer();
    if (a.abs() > _eps) {
      if ((a - 1.0).abs() < _eps) {
        sb.write('$v^2');
      } else if ((a + 1.0).abs() < _eps) {
        sb.write('-$v^2');
      } else {
        sb.write('${fmt(a)}$v^2');
      }
    }
    if (b.abs() > _eps) {
      final String sign =
      b > 0 ? (sb.isEmpty ? '' : ' + ') : (sb.isEmpty ? '-' : ' - ');
      final double absB = b.abs();
      sb.write('$sign${(absB - 1.0).abs() < _eps ? "" : fmt(absB)}$v');
    }
    if (c.abs() > _eps) {
      final String sign =
      c > 0 ? (sb.isEmpty ? '' : ' + ') : (sb.isEmpty ? '-' : ' - ');
      sb.write('$sign${fmt(c.abs())}');
    }
    return sb.isEmpty ? '0' : sb.toString();
  }

  static String _formatLinearInt(int p, int q, String v) {
    final StringBuffer sb = StringBuffer();
    if (p != 0) {
      if (p == 1) {
        sb.write(v);
      } else if (p == -1) {
        sb.write('-$v');
      } else {
        sb.write('$p$v');
      }
    }
    if (q != 0) {
      final String sign =
      q > 0 ? (sb.isEmpty ? '' : ' + ') : (sb.isEmpty ? '-' : ' - ');
      sb.write('$sign${q.abs()}');
    }
    return sb.isEmpty ? '0' : sb.toString();
  }

  static String _wrapNeg(double v) => v < 0 ? '(${fmt(v)})' : fmt(v);

  /// Simplifies √n into `outside * √inside` for positive integer n.
  static ({int outside, int inside}) _simplifyIntSurd(int n) {
    int outside = 1;
    int inside = n;
    for (int f = 2; f * f <= inside; f++) {
      while (inside % (f * f) == 0) {
        outside *= f;
        inside ~/= (f * f);
      }
    }
    return (outside: outside, inside: inside);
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±|Δ)');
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
          case '∴':
            out.write('\\therefore ');
            break;
          case '±':
            out.write(' \\pm ');
            break;
          case 'Δ':
            out.write('\\Delta ');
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
        .replaceAll('Δ', '\\Delta ')
        .replaceAll('≠', ' \\neq ');
  }

  static String _ruleReasonToLaTeX(String reason) {
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±|Δ)');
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
        case '∴':
          out.write('\\therefore ');
          break;
        case '±':
          out.write(' \\pm ');
          break;
        case 'Δ':
          out.write('\\Delta ');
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
  /// Step Title, its Rule/Reason, and every indented LaTeX equation line by
  /// line so young SS2 students never miss a single sign or arithmetic step.
  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<QuadraticFormulaStep> steps,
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

  /// Parses one side of a polynomial expression in any single letter variable
  /// (e.g. `3x^2 - 5x`, `7`, `2.5x^2 + 3x - 1`).
  static ({double a, double b, double c, String detectedVar}) _parsePolySide(
      String raw,
      String fallbackVar,
      String sideLabel,
      ) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('²', '^2')
        .replaceAll('−', '-')
        .replaceAll(' ', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter the expression for $sideLabel.');
    }
    if (s == '0') {
      return (a: 0.0, b: 0.0, c: 0.0, detectedVar: fallbackVar);
    }

    final RegExpMatch? varMatch = RegExp(r'[a-zA-Z]').firstMatch(s);
    final String v = varMatch != null ? varMatch.group(0)! : fallbackVar;

    String tokenized = s.replaceAll('-', '+-');
    if (tokenized.startsWith('+')) {
      tokenized = tokenized.substring(1);
    }
    final List<String> terms =
    tokenized.split('+').where((t) => t.isNotEmpty).toList();

    double a = 0.0;
    double b = 0.0;
    double c = 0.0;

    for (final String term in terms) {
      if (term.endsWith('$v^2')) {
        final String prefix = term.substring(0, term.length - 3);
        if (prefix.isEmpty || prefix == '+') {
          a += 1.0;
        } else if (prefix == '-') {
          a -= 1.0;
        } else {
          final double? val = double.tryParse(prefix);
          if (val == null) {
            throw FormatException('Could not read "$term" in $sideLabel.');
          }
          a += val;
        }
      } else if (term.endsWith(v)) {
        final String prefix = term.substring(0, term.length - 1);
        if (prefix.isEmpty || prefix == '+') {
          b += 1.0;
        } else if (prefix == '-') {
          b -= 1.0;
        } else {
          final double? val = double.tryParse(prefix);
          if (val == null) {
            throw FormatException('Could not read "$term" in $sideLabel.');
          }
          b += val;
        }
      } else {
        final double? val = double.tryParse(term);
        if (val == null) {
          throw FormatException(
            'Could not read "$term" in $sideLabel. Use terms like 3x^2, -5x, or 7.',
          );
        }
        c += val;
      }
    }

    return (a: a, b: b, c: c, detectedVar: v);
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================

  static QuadraticFormulaResult solve({
    required int toolMode,
    int roundingOption = 0,
    String varNameRaw = 'x',
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
  }) {
    try {
      final String v = _cleanVar(varNameRaw);
      switch (toolMode) {
        case 0:
          return _solveWithFormula(
            a: _parseNumber(p1Raw, 'Coefficient of $v² (a)'),
            b: _parseNumber(p2Raw, 'Coefficient of $v (b)'),
            c: _parseNumber(p3Raw, 'Constant term (c)'),
            v: v,
            roundingOption: roundingOption,
            reportToolMode: 0,
          );
        case 1:
          return _solveRearrangeAndApplyFormula(
            lhsRaw: p1Raw,
            rhsRaw: p2Raw,
            fallbackVar: v,
            roundingOption: roundingOption,
          );
        case 2:
          return _solveWithFormula(
            a: _parseNumber(p1Raw, 'Coefficient of $v² (a)'),
            b: _parseNumber(p2Raw, 'Coefficient of $v (b)'),
            c: _parseNumber(p3Raw, 'Constant term (c)'),
            v: v,
            roundingOption: roundingOption,
            reportToolMode: 2,
            emphasizeDiscriminant: true,
          );
        case 3:
          return _solveFormulaDerivation();
        default:
          return QuadraticFormulaResult.error(
            toolMode: toolMode,
            message: 'Unknown Quadratic Formula tool mode.',
          );
      }
    } catch (e) {
      return QuadraticFormulaResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // CORE ZERO-SKIPPED-STEPS QUADRATIC FORMULA SOLVER (MODES 0, 1 & 2)
  // ===========================================================================

  static QuadraticFormulaResult _solveWithFormula({
    required double a,
    required double b,
    required double c,
    required String v,
    required int roundingOption,
    required int reportToolMode,
    bool emphasizeDiscriminant = false,
    List<QuadraticFormulaStep> prefixSteps = const [],
    List<String> extraGiven = const [],
  }) {
    if (a.abs() < _eps) {
      throw FormatException(
        'The coefficient of $v² (a) cannot be 0! When a = 0, dividing by 2a = 0 in the quadratic formula is undefined (the equation is linear, not quadratic).',
      );
    }

    final String eqTex = '${formatQuadraticLaTeX(a, b, c, v)} = 0';
    final List<String> given = [
      ...extraGiven,
      'Standard quadratic equation: ${eqTex.replaceAll('^2', '²')}',
      'Identified coefficients: a = ${fmt(a)}, b = ${fmt(b)}, c = ${fmt(c)}',
      'Target rounding: ${roundingLabel(roundingOption)}',
    ];

    final List<QuadraticFormulaStep> steps = List.of(prefixSteps);
    int stepNum = steps.length + 1;

    final int coeffStepIdx = stepNum;
    // Step 1: Compare with ax² + bx + c = 0 & State the Quadratic Formula
    steps.add(QuadraticFormulaStep(
      stepNumber: stepNum++,
      ruleUsed: 'Compare with General Form a$v² + b$v + c = 0 & Recall Formula',
      title: 'Step ${stepNum - 1}: Read **a = ${fmt(a)}**, **b = ${fmt(b)}**, **c = ${fmt(c)}** (With Their Signs!) and State the Formula!',
      description:
      '• Compare **\$$eqTex\$** directly with **\$a$v^2 + b$v + c = 0\$**.\n'
          '• **Crucial Sign Check:** Always include the **−** sign with any negative coefficient (here **\$a = ${fmt(a)}\$**, **\$b = ${fmt(b)}\$**, **\$c = ${fmt(c)}\$**).\n'
          '• Write down the **Quadratic Formula** before substituting any numbers:',
      mathLinesLaTeX: [
        'a = \\mathbf{${fmt(a)}}, \\qquad b = \\mathbf{${fmt(b)}}, \\qquad c = \\mathbf{${fmt(c)}}',
        '$v = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a} \\quad (\\text{The Quadratic Formula})',
      ],
      isRuleRecall: steps.isEmpty,
    ));

    // Step 2: Substitute a, b, c Into the Formula (With Protective Brackets!)
    final double negB = -b;
    final double bSq = b * b;
    final double fourAC = 4.0 * a * c;
    final double negFourAC = -fourAC;
    final double disc = bSq - fourAC;
    final double twoA = 2.0 * a;

    final String subLine =
        '$v = \\frac{-${_wrapNeg(b)} \\pm \\sqrt{${_wrapNeg(b)}^2 - 4 \\times ${_wrapNeg(a)} \\times ${_wrapNeg(c)}}}{2 \\times ${_wrapNeg(a)}}';

    steps.add(QuadraticFormulaStep(
      stepNumber: stepNum++,
      ruleUsed: 'Exact Substitution (Always Put Negative Numbers Inside Brackets!)',
      title: 'Step ${stepNum - 1}: Substitute **a = ${fmt(a)}**, **b = ${fmt(b)}**, **c = ${fmt(c)}** Into the Formula!',
      description:
      '• Always place brackets around substituted negative numbers so you never drop a minus sign:\n'
          '  – **\$-b = -${_wrapNeg(b)} = ${fmt(negB)}\$**\n'
          '  – **\$2a = 2 \\times ${_wrapNeg(a)} = ${fmt(twoA)}\$**',
      mathLinesLaTeX: [
        subLine,
        '-b = -${_wrapNeg(b)} = \\mathbf{${fmt(negB)}}, \\qquad 2a = 2 \\times ${_wrapNeg(a)} = \\mathbf{${fmt(twoA)}}',
      ],
    ));

    // Step 3: Evaluate the Discriminant Δ = b² - 4ac Carefully Sign-by-Sign!
    final int discStepIdx = stepNum;
    final bool allInts = _isExactInt(a) && _isExactInt(b) && _isExactInt(c);
    final int intA = a.round();
    final int intB = b.round();
    final int intC = c.round();
    final int intDisc = intB * intB - 4 * intA * intC;

    final bool isPerfectSquareInt = allInts &&
        intDisc >= 0 &&
        (math.sqrt(intDisc).round() * math.sqrt(intDisc).round() == intDisc);

    final DiscriminantNature nature;
    final String natureTextPlain;
    final String natureTextLaTeX;

    if (disc < -_eps) {
      nature = DiscriminantNature.noRealRoots;
      natureTextPlain = 'Δ < 0 → No Real Roots';
      natureTextLaTeX = '\\Delta < 0 \\implies \\text{No Real Roots}';
    } else if (disc.abs() <= _eps) {
      nature = DiscriminantNature.oneRepeatedReal;
      natureTextPlain = 'Δ = 0 → 1 Repeated (Equal) Real Root';
      natureTextLaTeX = '\\Delta = 0 \\implies \\text{Two Equal (Repeated) Real Roots}';
    } else if (isPerfectSquareInt) {
      nature = DiscriminantNature.twoDistinctRational;
      natureTextPlain = 'Δ > 0 (Perfect Square) → 2 Rational Roots';
      natureTextLaTeX =
      '\\Delta > 0 \\; (\\text{Perfect Square}) \\implies \\text{Two Distinct Rational Roots}';
    } else {
      nature = DiscriminantNature.twoDistinctIrrational;
      natureTextPlain = 'Δ > 0 (Non-Square) → 2 Irrational Roots';
      natureTextLaTeX =
      '\\Delta > 0 \\; (\\text{Not a Square}) \\implies \\text{Two Distinct Irrational Roots}';
    }

    final String fourACSignExplain = fourAC < 0
        ? '${fmt(bSq)} - (${fmt(fourAC)}) = ${fmt(bSq)} + ${fmt(negFourAC)} = \\mathbf{${fmt(disc)}}'
        : '${fmt(bSq)} - ${fmt(fourAC)} = \\mathbf{${fmt(disc)}}';

    steps.add(QuadraticFormulaStep(
      stepNumber: stepNum++,
      ruleUsed: 'Evaluate the Discriminant Δ = b² − 4ac (Determines the Nature of Roots!)',
      title: 'Step ${stepNum - 1}: Compute Discriminant **\$\\Delta = b^2 - 4ac = ${fmt(disc)}\$** ($natureTextPlain)!',
      description:
      '• Evaluate **\$b^2\$** and **\$4ac\$** separately before subtracting:\n'
          '  – **\$b^2 = ${_wrapNeg(b)}^2 = ${fmt(bSq)}\$** *(squaring any real number is always positive!)*\n'
          '  – **\$4ac = 4 \\times ${_wrapNeg(a)} \\times ${_wrapNeg(c)} = ${fmt(fourAC)}\$**'
          '${fourAC < 0 ? "\n  – Subtracting a negative turns into **addition**: **\$${fmt(bSq)} - (${fmt(fourAC)}) = ${fmt(bSq)} + ${fmt(negFourAC)} = ${fmt(disc)}\$**!" : "."}',
      mathLinesLaTeX: [
        '\\Delta = b^2 - 4ac = ${_wrapNeg(b)}^2 - 4 \\times ${_wrapNeg(a)} \\times ${_wrapNeg(c)}',
        '\\Delta = $fourACSignExplain',
        natureTextLaTeX,
      ],
    ));

    final double vertexX = -b / (2.0 * a);
    final double vertexY = a * vertexX * vertexX + b * vertexX + c;
    final String discPlainLine = fourAC < 0
        ? 'Δ = ${fmt(bSq)} + ${fmt(negFourAC)} = ${fmt(disc)}'
        : 'Δ = ${fmt(bSq)} − ${fmt(fourAC)} = ${fmt(disc)}';

    // -------------------------------------------------------------------------
    // CASE A: Δ < 0 (NO REAL ROOTS)
    // -------------------------------------------------------------------------
    if (disc < -_eps) {
      final int endStepIdx = stepNum;
      steps.add(QuadraticFormulaStep(
        stepNumber: stepNum++,
        ruleUsed: 'Square Root of a Negative Number Is Not a Real Number',
        title: 'Step ${stepNum - 1}: Since **\$\\Delta = ${fmt(disc)} < 0\$**, **\$\\sqrt{${fmt(disc)}}\$** Is Not Real → **No Real Roots**!',
        description:
        '• Substituting **\$\\Delta = ${fmt(disc)}\$** gives **\$$v = \\frac{${fmt(negB)} \\pm \\sqrt{${fmt(disc)}}}{${fmt(twoA)}}\$**.\n'
            '• Because no real number squared equals a negative number, the parabola **\$y = ${formatQuadraticLaTeX(a, b, c, v)}\$** lies completely ${a > 0 ? "above" : "below"} the **\$$v\$**-axis and never touches it!',
        mathLinesLaTeX: [
          '$v = \\frac{${fmt(negB)} \\pm \\sqrt{${fmt(disc)}}}{${fmt(twoA)}}',
          '\\therefore \\; \\mathbf{\\text{No real roots exist (since } \\Delta = ${fmt(disc)} < 0\\text{).}}',
        ],
      ));

      final String hTex =
          '\\textbf{Quadratic Formula: } $eqTex \\implies \\Delta = ${fmt(disc)} < 0 \\; (\\text{No Real Roots})';

      return QuadraticFormulaResult(
        toolMode: reportToolMode,
        ruleRecallTitle: 'Negative Discriminant (Δ < 0) Means No Real Roots!',
        ruleRecallBody:
        'Whenever **\$b^2 - 4ac < 0\$**, you cannot take the real square root of a negative number—so the equation has **no real solutions** and its parabola never crosses the **\$$v\$**-axis!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Discriminant (Δ = b² − 4ac)': '\\mathbf{${fmt(disc)}}',
          'Nature of Roots': '\\mathbf{\\text{No Real Roots}}',
          'Vertex': '(${fmt(vertexX)}, \\; ${fmt(vertexY)})',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; \\Delta = ${fmt(disc)} < 0 \\implies \\mathbf{\\text{No real roots exist.}}',
        ]),
        steps: steps,
        canvasData: QuadraticFormulaCanvasData(
          totalSteps: steps.length,
          visualKind: QuadraticFormulaVisualKind.discriminantAndParabolaBoard,
          nature: nature,
          variableSymbol: v,
          coeffA: a,
          coeffB: b,
          coeffC: c,
          discriminant: disc,
          vertexX: vertexX,
          vertexY: vertexY,
          hasRealRoots: false,
          root1Label: 'No Real Roots',
          root2Label: 'No Real Roots',
          coeffSummaryText: 'a = ${fmt(a)},   b = ${fmt(b)},   c = ${fmt(c)}',
          discFormulaText: discPlainLine,
          natureBadgeText: natureTextPlain,
          vertexLabelText: 'Vertex (${fmt(vertexX)}, ${fmt(vertexY)})',
          coeffHighlightSteps: [coeffStepIdx],
          discriminantHighlightSteps: [discStepIdx],
          rootEvalHighlightSteps: [endStepIdx],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '\\Delta = b^2 - 4ac = ${fmt(disc)} < 0 \\implies \\text{Parabola never crosses the } $v\\text{-axis}',
          card1Title: 'Discriminant Δ',
          card1LaTeX: '\\mathbf{${fmt(disc)}}',
          card2Title: 'Nature of Roots',
          card2LaTeX: '\\text{No Real Roots}',
          card3Title: 'Vertex',
          card3LaTeX: '(${fmt(vertexX)}, \\; ${fmt(vertexY)})',
          bottomSummaryLaTeX:
          '\\therefore \\; \\Delta = ${fmt(disc)} < 0 \\implies \\mathbf{\\text{No real roots}}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // CASE B: Δ = 0 (ONE REPEATED REAL ROOT)
    // -------------------------------------------------------------------------
    if (disc.abs() <= _eps) {
      final int evalStepIdx = stepNum;
      final double rootVal = negB / twoA;
      final String rootDisplayTex = allInts
          ? _ExactFrac.reduced(-intB, 2 * intA).fullDisplayLaTeX
          : formatRounded(rootVal, roundingOption);
      final String rootShortTex = allInts
          ? _ExactFrac.reduced(-intB, 2 * intA).compactOrMixedLaTeX
          : formatRounded(rootVal, roundingOption);
      final String rootPlain = allInts
          ? _ExactFrac.reduced(-intB, 2 * intA).plainLabel
          : formatRounded(rootVal, roundingOption);

      steps.add(QuadraticFormulaStep(
        stepNumber: stepNum++,
        ruleUsed: 'Zero Discriminant (Δ = 0) → Single Repeated Root x = −b / 2a',
        title: 'Step ${stepNum - 1}: Since **\$\\sqrt{0} = 0\$**, Evaluate Repeated Root **\$$v = $rootShortTex\$** (Twice) ✓!',
        description:
        '• Because **\$\\sqrt{\\Delta} = \\sqrt{0} = 0\$**, both the **+** and **−** branches give the exact same root **\$$v = \\frac{${fmt(negB)}}{${fmt(twoA)}}\$**:',
        mathLinesLaTeX: [
          '$v = \\frac{${fmt(negB)} \\pm \\sqrt{0}}{${fmt(twoA)}} = \\frac{${fmt(negB)} \\pm 0}{${fmt(twoA)}}',
          '$v = \\frac{${fmt(negB)}}{${fmt(twoA)}} = \\mathbf{$rootDisplayTex} \\; (\\text{twice / equal roots})',
        ],
      ));

      final String hTex =
          '\\textbf{Quadratic Formula: } $eqTex \\implies $v = \\mathbf{$rootShortTex} \\; (\\text{twice})';

      return QuadraticFormulaResult(
        toolMode: reportToolMode,
        ruleRecallTitle: 'Zero Discriminant (Δ = 0) Produces Two Equal (Repeated) Roots!',
        ruleRecallBody:
        'When **\$b^2 - 4ac = 0\$**, **\$\\pm\\sqrt{0} = 0\$**, so the formula simplifies to **\$$v = -\\frac{b}{2a}\$** and the parabola just touches the **\$$v\$**-axis at its vertex!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Discriminant (Δ)': '\\mathbf{0}',
          'Nature of Roots': '\\text{Equal / Repeated Real Root}',
          'Root ($v₁ = v₂)': '\\mathbf{$rootDisplayTex}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; $v = \\mathbf{$rootDisplayTex} \\; (\\text{repeated root})',
        ]),
        steps: steps,
        canvasData: QuadraticFormulaCanvasData(
          totalSteps: steps.length,
          visualKind: QuadraticFormulaVisualKind.discriminantAndParabolaBoard,
          nature: nature,
          variableSymbol: v,
          coeffA: a,
          coeffB: b,
          coeffC: c,
          discriminant: 0.0,
          vertexX: vertexX,
          vertexY: 0.0,
          hasRealRoots: true,
          root1Value: rootVal,
          root2Value: rootVal,
          root1Label: rootPlain,
          root2Label: rootPlain,
          coeffSummaryText: 'a = ${fmt(a)},   b = ${fmt(b)},   c = ${fmt(c)}',
          discFormulaText: discPlainLine,
          natureBadgeText: natureTextPlain,
          vertexLabelText: 'Vertex ($rootPlain, 0)',
          coeffHighlightSteps: [coeffStepIdx],
          discriminantHighlightSteps: [discStepIdx],
          rootEvalHighlightSteps: [evalStepIdx],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '\\Delta = 0 \\implies $v = \\frac{${fmt(negB)}}{${fmt(twoA)}} = \\mathbf{$rootShortTex} \\; (\\text{touches } $v\\text{-axis})',
          card1Title: 'Discriminant Δ',
          card1LaTeX: '\\mathbf{0}',
          card2Title: 'Nature',
          card2LaTeX: '\\text{Equal Roots}',
          card3Title: 'Repeated Root',
          card3LaTeX: '\\mathbf{$rootShortTex}',
          bottomSummaryLaTeX:
          '\\therefore \\; $v = \\mathbf{$rootDisplayTex} \\; (\\text{twice})',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // CASE C: Δ > 0 — TWO DISTINCT REAL ROOTS (RATIONAL OR IRRATIONAL!)
    // -------------------------------------------------------------------------
    final double sqrtDiscVal = math.sqrt(disc);
    final double root1Val = (negB + sqrtDiscVal) / twoA;
    final double root2Val = (negB - sqrtDiscVal) / twoA;

    final int evalStepIdx = stepNum;
    String exactSummaryTex;
    String roundedSummaryTex;
    String root1Plain;
    String root2Plain;
    final Map<String, String> answers = {
      'Discriminant (Δ = b² − 4ac)': '\\mathbf{${fmt(disc)}}',
    };

    if (isPerfectSquareInt) {
      // EXACT RATIONAL ROOTS (Exercise 3e Q1–Q10!)
      final int sqrtInt = math.sqrt(intDisc).round();
      final int numPlus = -intB + sqrtInt;
      final int numMinus = -intB - sqrtInt;
      final int den = 2 * intA;

      final _ExactFrac r1 = _ExactFrac.reduced(numPlus, den);
      final _ExactFrac r2 = _ExactFrac.reduced(numMinus, den);

      steps.add(QuadraticFormulaStep(
        stepNumber: stepNum++,
        ruleUsed: 'Evaluate Both Exact Rational Branches (+ and −)',
        title: 'Step ${stepNum - 1}: Take **\$\\sqrt{$intDisc} = $sqrtInt\$** and Split **±** → **\$$v = ${r1.compactOrMixedLaTeX}\$** or **\$$v = ${r2.compactOrMixedLaTeX}\$** ✓!',
        description:
        '• Because **\$\\Delta = $intDisc\$** is a **perfect square** (**\$\\sqrt{$intDisc} = $sqrtInt\$**), both roots are exact rational numbers.\n'
            '• Evaluate the **+** branch and the **−** branch separately:',
        mathLinesLaTeX: [
          '$v = \\frac{${-intB} \\pm \\sqrt{$intDisc}}{$den} = \\frac{${-intB} \\pm $sqrtInt}{$den}',
          '\\text{Branch 1 (+): } $v = \\frac{${-intB} + $sqrtInt}{$den} = \\frac{$numPlus}{$den} = \\mathbf{${r1.fullDisplayLaTeX}}',
          '\\text{Branch 2 (-): } $v = \\frac{${-intB} - $sqrtInt}{$den} = \\frac{$numMinus}{$den} = \\mathbf{${r2.fullDisplayLaTeX}}',
        ],
      ));

      // Exercise 3e Textbook Bonus: Automatic Factorisation Cross-Check!
      final int checkA = intA < 0 ? -intA : intA;
      final int checkB = intA < 0 ? -intB : intB;
      final int checkC = intA < 0 ? -intC : intC;
      final int gcf = _gcd(_gcd(checkA, checkB), checkC);
      final int sA = checkA ~/ gcf;
      final int sB = checkB ~/ gcf;
      final int sC = checkC ~/ gcf;
      final int sDisc = sB * sB - 4 * sA * sC;
      final int sSqrt = math.sqrt(sDisc).round();
      final int pSplit = (sB + sSqrt) ~/ 2;
      final int qSplit = (sB - sSqrt) ~/ 2;
      final int g1 = _gcd(sA, pSplit);
      final int innerA = sA ~/ g1;
      final int innerB = pSplit ~/ g1;
      final int g2 = qSplit ~/ innerA;

      final String f1Tex = _formatLinearInt(g1, g2, v);
      final String f2Tex = _formatLinearInt(innerA, innerB, v);
      final String prefixGcf = gcf > 1 ? '$gcf' : '';

      steps.add(QuadraticFormulaStep(
        stepNumber: stepNum++,
        ruleUsed: 'Textbook Factorisation Check (Exercise 3e Verification)',
        title: 'Step ${stepNum - 1}: Cross-Check by Factorisation → **\$$prefixGcf($f1Tex)($f2Tex) = 0\$** ✓!',
        description:
        '• Just as Exercise 3e asks, because **\$\\Delta = $intDisc\$** is a perfect square, we can confirm our Quadratic Formula answer by factorising directly:',
        mathLinesLaTeX: [
          '${formatQuadraticLaTeX(checkA.toDouble(), checkB.toDouble(), checkC.toDouble(), v)} = $prefixGcf($f1Tex)($f2Tex) = 0',
          '\\implies $f1Tex = 0 \\; \\text{or} \\; $f2Tex = 0 \\implies $v = \\mathbf{${r1.compactOrMixedLaTeX}} \\text{ or } \\mathbf{${r2.compactOrMixedLaTeX}} \\; \\checkmark',
        ],
      ));

      exactSummaryTex =
      '${r1.compactOrMixedLaTeX} \\text{ or } ${r2.compactOrMixedLaTeX}';
      roundedSummaryTex = exactSummaryTex;
      root1Plain = r1.plainLabel;
      root2Plain = r2.plainLabel;

      answers['Nature of Roots'] = '\\text{2 Rational Roots (Factorisable)}';
      answers['Root 1 (+ Branch)'] = '\\mathbf{${r1.fullDisplayLaTeX}}';
      answers['Root 2 (− Branch)'] = '\\mathbf{${r2.fullDisplayLaTeX}}';
    } else {
      // IRRATIONAL ROOTS (Example 9 & Exercise 3e Q11–Q20!)
      String exactSurdTex;
      final List<String> surdLines = [];

      if (allInts) {
        final int den = 2 * intA;
        final int negBInt = -intB;
        final surd = _simplifyIntSurd(intDisc);

        // Normalize denominator to be positive in display
        final int normNegB = den < 0 ? -negBInt : negBInt;
        final int normDen = den.abs();

        surdLines.add('$v = \\frac{$negBInt \\pm \\sqrt{$intDisc}}{$den}');
        if (surd.outside > 1) {
          final int sqPart = surd.outside * surd.outside;
          surdLines.add(
            '\\text{Simplify surd: } \\sqrt{$intDisc} = \\sqrt{$sqPart \\times ${surd.inside}} = ${surd.outside}\\sqrt{${surd.inside}}',
          );
          final int common = _gcd(_gcd(normNegB, surd.outside), normDen);
          if (common > 1) {
            final int redB = normNegB ~/ common;
            final int redOut = surd.outside ~/ common;
            final int redDen = normDen ~/ common;
            final String redSurd =
            redOut == 1 ? '\\sqrt{${surd.inside}}' : '$redOut\\sqrt{${surd.inside}}';
            exactSurdTex = redDen == 1
                ? '$redB \\pm $redSurd'
                : '\\frac{$redB \\pm $redSurd}{$redDen}';
            surdLines.add(
              '\\text{Divide numerator and denominator by } $common: \\quad $v = \\mathbf{$exactSurdTex}',
            );
          } else {
            exactSurdTex =
            '\\frac{$normNegB \\pm ${surd.outside}\\sqrt{${surd.inside}}}{$normDen}';
            surdLines.add('$v = \\mathbf{$exactSurdTex}');
          }
        } else {
          exactSurdTex = '\\frac{$normNegB \\pm \\sqrt{$intDisc}}{$normDen}';
        }
      } else {
        exactSurdTex = '\\frac{${fmt(negB)} \\pm \\sqrt{${fmt(disc)}}}{${fmt(twoA)}}';
        surdLines.add('$v = $exactSurdTex');
      }

      // Show Example 9 style decimal evaluation!
      final String sqrt4dp = fmt(sqrtDiscVal, decimals: 4);
      final double numPlusVal = negB + sqrtDiscVal;
      final double numMinusVal = negB - sqrtDiscVal;
      final String r1Round = formatRounded(root1Val, roundingOption);
      final String r2Round = formatRounded(root2Val, roundingOption);

      steps.add(QuadraticFormulaStep(
        stepNumber: stepNum++,
        ruleUsed: 'Simplify Exact Surd Form & Evaluate √Δ to 4 Decimal Places',
        title: 'Step ${stepNum - 1}: Evaluate **\$\\sqrt{${fmt(disc)}} \\approx $sqrt4dp\$** (Exact Surd: **\$$exactSurdTex\$**)!',
        description:
        '• Because **\$\\Delta = ${fmt(disc)}\$** is NOT a perfect square, the roots are **irrational**.\n'
            '• Keep extra decimal digits (**\$\\sqrt{${fmt(disc)}} \\approx $sqrt4dp\$**) during intermediate steps and only round at the very end to avoid rounding errors:',
        mathLinesLaTeX: [
          ...surdLines,
          '\\sqrt{${fmt(disc)}} \\approx $sqrt4dp',
          '$v \\approx \\frac{${fmt(negB)} \\pm $sqrt4dp}{${fmt(twoA)}}',
        ],
      ));

      steps.add(QuadraticFormulaStep(
        stepNumber: stepNum++,
        ruleUsed: 'Split ± Into Both Branches & Round to ${roundingLabel(roundingOption)}',
        title: 'Step ${stepNum - 1}: Final Roots **\$$v \\approx $r1Round\$** or **\$$v \\approx $r2Round\$** ✓!',
        description:
        '• Compute the **+** numerator and the **−** numerator separately, divide each by **\$2a = ${fmt(twoA)}\$**, and round to **${roundingLabel(roundingOption)}**:',
        mathLinesLaTeX: [
          '\\text{Branch 1 (+): } $v \\approx \\frac{${fmt(negB)} + $sqrt4dp}{${fmt(twoA)}} = \\frac{${fmt(numPlusVal, decimals: 4)}}{${fmt(twoA)}} = ${fmt(root1Val, decimals: 4)} \\approx \\mathbf{$r1Round}',
          '\\text{Branch 2 (-): } $v \\approx \\frac{${fmt(negB)} - $sqrt4dp}{${fmt(twoA)}} = \\frac{${fmt(numMinusVal, decimals: 4)}}{${fmt(twoA)}} = ${fmt(root2Val, decimals: 4)} \\approx \\mathbf{$r2Round}',
          '\\therefore \\; $v \\approx \\mathbf{$r1Round} \\quad \\text{or} \\quad \\mathbf{$r2Round} \\quad (\\text{to ${roundingLabel(roundingOption)}})',
        ],
      ));

      exactSummaryTex = exactSurdTex;
      roundedSummaryTex = '$r1Round \\text{ or } $r2Round';
      root1Plain = '≈ $r1Round';
      root2Plain = '≈ $r2Round';

      answers['Nature of Roots'] = '\\text{2 Irrational Roots}';
      answers['Exact Surd Form'] = '\\mathbf{$v = $exactSurdTex}';
      answers['Rounded (${roundingLabel(roundingOption)})'] =
      '\\mathbf{$r1Round} \\text{ or } \\mathbf{$r2Round}';
    }

    final String hTex =
        '\\textbf{Quadratic Formula: } $eqTex \\implies $v ${isPerfectSquareInt ? "=" : "\\approx"} \\mathbf{$roundedSummaryTex}';

    return QuadraticFormulaResult(
      toolMode: reportToolMode,
      ruleRecallTitle: emphasizeDiscriminant
          ? 'Discriminant Analysis (Δ = b² − 4ac): Predict the Roots Before Solving!'
          : 'The Quadratic Formula Solves EVERY Quadratic Equation — Rational or Irrational!',
      ruleRecallBody: emphasizeDiscriminant
          ? '• **\$\\Delta > 0\$** (perfect square) → 2 rational roots.  • **\$\\Delta > 0\$** (non-square) → 2 irrational roots.  • **\$\\Delta = 0\$** → 1 repeated root.  • **\$\\Delta < 0\$** → no real roots!'
          : 'Match **\$a, b, c\$** with their signs, compute **\$\\Delta = b^2 - 4ac\$** carefully (watch out for **\$-4 \\times a \\times (-c) = +4ac\$**!), and evaluate both **+** and **−** branches!',
      givenSummaryItems: given,
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        isPerfectSquareInt
            ? '\\therefore \\; $v = \\mathbf{$exactSummaryTex}'
            : '\\therefore \\; $v = \\mathbf{$exactSummaryTex} \\approx \\mathbf{$roundedSummaryTex} \\; (\\text{to ${roundingLabel(roundingOption)}})',
      ]),
      steps: steps,
      canvasData: QuadraticFormulaCanvasData(
        totalSteps: steps.length,
        visualKind: QuadraticFormulaVisualKind.discriminantAndParabolaBoard,
        nature: nature,
        variableSymbol: v,
        coeffA: a,
        coeffB: b,
        coeffC: c,
        discriminant: disc,
        vertexX: vertexX,
        vertexY: vertexY,
        hasRealRoots: true,
        root1Value: root1Val,
        root2Value: root2Val,
        root1Label: root1Plain,
        root2Label: root2Plain,
        coeffSummaryText: 'a = ${fmt(a)},   b = ${fmt(b)},   c = ${fmt(c)}',
        discFormulaText: discPlainLine,
        natureBadgeText: natureTextPlain,
        vertexLabelText: 'Vertex (${fmt(vertexX)}, ${fmt(vertexY)})',
        coeffHighlightSteps: [coeffStepIdx],
        discriminantHighlightSteps: [discStepIdx],
        rootEvalHighlightSteps: [evalStepIdx, steps.length],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\Delta = b^2 - 4ac = \\mathbf{${fmt(disc)}} \\implies $v = $exactSummaryTex',
        card1Title: 'Discriminant Δ',
        card1LaTeX: '\\mathbf{${fmt(disc)}}',
        card2Title: 'Exact Form',
        card2LaTeX: exactSummaryTex,
        card3Title: isPerfectSquareInt ? 'Roots' : 'Rounded Roots',
        card3LaTeX: '\\mathbf{$roundedSummaryTex}',
        bottomSummaryLaTeX: isPerfectSquareInt
            ? '\\therefore \\; $v = \\mathbf{$exactSummaryTex}'
            : '\\therefore \\; $v = $exactSummaryTex \\approx \\mathbf{$roundedSummaryTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: REARRANGE LHS = RHS INTO ax² + bx + c = 0 THEN APPLY FORMULA
  // ===========================================================================

  static QuadraticFormulaResult _solveRearrangeAndApplyFormula({
    required String lhsRaw,
    required String rhsRaw,
    required String fallbackVar,
    required int roundingOption,
  }) {
    final lhs = _parsePolySide(lhsRaw, fallbackVar, 'Left-Hand Side (LHS)');
    final rhs = _parsePolySide(rhsRaw, lhs.detectedVar, 'Right-Hand Side (RHS)');
    final String v = lhs.detectedVar;

    double netA = lhs.a - rhs.a;
    double netB = lhs.b - rhs.b;
    double netC = lhs.c - rhs.c;

    if (netA.abs() < _eps) {
      throw FormatException(
        'After moving all terms to one side, the $v² terms cancel out (a = 0)! Please enter a quadratic equation.',
      );
    }

    final bool flipForPosA = netA < 0;
    if (flipForPosA) {
      netA = -netA;
      netB = -netB;
      netC = -netC;
    }

    final String lhsTex = formatQuadraticLaTeX(lhs.a, lhs.b, lhs.c, v);
    final String rhsTex = formatQuadraticLaTeX(rhs.a, rhs.b, rhs.c, v);
    final String stdTex = '${formatQuadraticLaTeX(netA, netB, netC, v)} = 0';

    final QuadraticFormulaStep rearrangeStep = QuadraticFormulaStep(
      stepNumber: 1,
      ruleUsed: 'Rearrange into Standard Form a$v² + b$v + c = 0 (RHS Must Be 0!)',
      title: 'Step 1: Move All Terms to One Side → **\$$stdTex\$**!',
      description:
      '• **Important Guardrail:** Never read **a, b, c** until the equation is written as **\$a$v^2 + b$v + c = 0\$**.\n'
          '• Move every term onto ${flipForPosA ? "the side with the larger positive $v² term" : "the Left-Hand Side"}, flipping the sign of every term that crosses **=**:',
      mathLinesLaTeX: [
        '$lhsTex = $rhsTex',
        '\\mathbf{$stdTex}',
      ],
      isRuleRecall: true,
    );

    return _solveWithFormula(
      a: netA,
      b: netB,
      c: netC,
      v: v,
      roundingOption: roundingOption,
      reportToolMode: 1,
      prefixSteps: [rearrangeStep],
      extraGiven: [
        'Original equation: ${lhsTex.replaceAll('^2', '²')} = ${rhsTex.replaceAll('^2', '²')}',
      ],
    );
  }

  // ===========================================================================
  // MODE 3: STEP-BY-STEP DERIVATION OF THE QUADRATIC FORMULA (TEXTBOOK p. 38)
  // ===========================================================================

  static QuadraticFormulaResult _solveFormulaDerivation() {
    const List<String> given = [
      'General quadratic equation: ax² + bx + c = 0 (where a ≠ 0)',
      'Goal: Derive the Quadratic Formula x = (−b ± √(b² − 4ac)) / 2a by Completing the Square',
    ];

    const List<QuadraticFormulaStep> steps = [
      QuadraticFormulaStep(
        stepNumber: 1,
        ruleUsed: 'Divide Every Term Through by a (so Coefficient of x² Becomes 1)',
        title: 'Step 1: Divide Both Sides by **a** → **\$x^2 + \\frac{b}{a}x + \\frac{c}{a} = 0\$**!',
        description:
        '• To complete the square on **\$ax^2 + bx + c = 0\$**, first divide every term by **a** (valid because **\$a \\neq 0\$**):',
        mathLinesLaTeX: [
          'ax^2 + bx + c = 0',
          '\\frac{ax^2}{a} + \\frac{bx}{a} + \\frac{c}{a} = \\frac{0}{a}',
          'x^2 + \\frac{b}{a}x + \\frac{c}{a} = 0',
        ],
        isRuleRecall: true,
      ),
      QuadraticFormulaStep(
        stepNumber: 2,
        ruleUsed: 'Move the Constant Term c/a to the Right-Hand Side',
        title: 'Step 2: Subtract **\$\\frac{c}{a}\$** from Both Sides → **\$x^2 + \\frac{b}{a}x = -\\frac{c}{a}\$**!',
        description:
        '• Keep the **\$x^2\$** and **\$x\$** terms together on the Left-Hand Side by subtracting **\$\\frac{c}{a}\$** from both sides:',
        mathLinesLaTeX: [
          'x^2 + \\frac{b}{a}x = -\\frac{c}{a}',
        ],
      ),
      QuadraticFormulaStep(
        stepNumber: 3,
        ruleUsed: 'Complete the Square: Add the Square of Half of b/a to BOTH Sides',
        title: 'Step 3: Half of **\$\\frac{b}{a}\$** Is **\$\\frac{b}{2a}\$** → Add **\$\\left(\\frac{b}{2a}\\right)^2\$** to Both Sides!',
        description:
        '• Half of the coefficient **\$\\frac{b}{a}\$** is **\$\\frac{1}{2} \\times \\frac{b}{a} = \\frac{b}{2a}\$**.\n'
            '• Add its square **\$\\left(\\frac{b}{2a}\\right)^2 = \\frac{b^2}{4a^2}\$** to BOTH sides to keep the equation balanced:',
        mathLinesLaTeX: [
          'x^2 + \\frac{b}{a}x + \\left(\\frac{b}{2a}\\right)^2 = -\\frac{c}{a} + \\left(\\frac{b}{2a}\\right)^2',
          'x^2 + \\frac{b}{a}x + \\left(\\frac{b}{2a}\\right)^2 = -\\frac{c}{a} + \\frac{b^2}{4a^2}',
        ],
      ),
      QuadraticFormulaStep(
        stepNumber: 4,
        ruleUsed: 'Factorise LHS & Combine RHS Over Common Denominator 4a²',
        title: 'Step 4: Rewrite as **\$\\left(x + \\frac{b}{2a}\\right)^2 = \\frac{b^2 - 4ac}{4a^2}\$**!',
        description:
        '• The LHS factorises immediately into **\$\\left(x + \\frac{b}{2a}\\right)^2\$**.\n'
            '• On the RHS, multiply numerator and denominator of **\$-\\frac{c}{a}\$** by **\$4a\$** to get common denominator **\$4a^2\$**: **\$-\\frac{c}{a} = -\\frac{4ac}{4a^2}\$**.',
        mathLinesLaTeX: [
          '-\\frac{c}{a} + \\frac{b^2}{4a^2} = -\\frac{4ac}{4a^2} + \\frac{b^2}{4a^2} = \\frac{b^2 - 4ac}{4a^2}',
          '\\therefore \\; \\mathbf{\\left(x + \\frac{b}{2a}\\right)^2 = \\frac{b^2 - 4ac}{4a^2}}',
        ],
      ),
      QuadraticFormulaStep(
        stepNumber: 5,
        ruleUsed: 'Take the Square Root of Both Sides (± Rule!)',
        title: 'Step 5: Take **±√** of Both Sides → **\$x + \\frac{b}{2a} = \\pm\\frac{\\sqrt{b^2 - 4ac}}{2a}\$**!',
        description:
        '• Take the square root of numerator and denominator separately (since **\$\\sqrt{4a^2} = 2a\$**):',
        mathLinesLaTeX: [
          'x + \\frac{b}{2a} = \\pm\\sqrt{\\frac{b^2 - 4ac}{4a^2}}',
          'x + \\frac{b}{2a} = \\pm\\frac{\\sqrt{b^2 - 4ac}}{\\sqrt{4a^2}} = \\pm\\frac{\\sqrt{b^2 - 4ac}}{2a}',
        ],
      ),
      QuadraticFormulaStep(
        stepNumber: 6,
        ruleUsed: 'Isolate x & Combine Over Single Denominator 2a',
        title: 'Step 6: Subtract **\$\\frac{b}{2a}\$** from Both Sides → **\$x = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}\$** ✓!',
        description:
        '• Move **\$+\\frac{b}{2a}\$** to the RHS as **\$-\\frac{b}{2a}\$**. Since both fractions already share the exact same denominator **\$2a\$**, write them over one fraction bar:',
        mathLinesLaTeX: [
          'x = -\\frac{b}{2a} \\pm \\frac{\\sqrt{b^2 - 4ac}}{2a}',
          '\\therefore \\; \\mathbf{x = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}} \\quad (\\text{The Quadratic Formula — Proved!})',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Formula Derivation: } ax^2 + bx + c = 0 \\implies x = \\mathbf{\\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}}';

    return QuadraticFormulaResult(
      toolMode: 3,
      ruleRecallTitle: 'Where Does the Quadratic Formula Come From? Completing the Square!',
      ruleRecallBody:
      'The Quadratic Formula is simply the **result of completing the square once and for all** on the general equation **\$ax^2 + bx + c = 0\$** — memorize this 6-step derivation for SS2 exams and WAEC!',
      givenSummaryItems: given,
      finalAnswersLaTeX: const {
        'General Form': 'ax^2 + bx + c = 0 \\; (a \\neq 0)',
        'Discriminant': '\\Delta = b^2 - 4ac',
        'Quadratic Formula':
        '\\mathbf{x = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, const [
        '\\therefore \\; x = \\mathbf{\\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}} \\quad (\\text{Q.E.D.})',
      ]),
      steps: steps,
      canvasData: const QuadraticFormulaCanvasData(
        totalSteps: 6,
        visualKind: QuadraticFormulaVisualKind.derivationBlueprintBoard,
        coeffHighlightSteps: [1, 2],
        discriminantHighlightSteps: [3, 4],
        rootEvalHighlightSteps: [5, 6],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{6-Step Proof by Completing the Square on } ax^2 + bx + c = 0',
        card1Title: 'Start',
        card1LaTeX: 'ax^2 + bx + c = 0',
        card2Title: 'Completed Square',
        card2LaTeX: '\\left(x + \\frac{b}{2a}\\right)^2 = \\frac{b^2 - 4ac}{4a^2}',
        card3Title: 'Formula',
        card3LaTeX: '\\mathbf{\\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}}',
        bottomSummaryLaTeX:
        'x = \\mathbf{\\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}} \\quad (\\text{Works for ANY quadratic equation!})',
      ),
    );
  }
}

class _ExactFrac {
  final int num;
  final int den;

  const _ExactFrac(this.num, this.den);

  factory _ExactFrac.reduced(int n, int d) {
    if (d == 0 || n == 0) return const _ExactFrac(0, 1);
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
    return _ExactFrac(n ~/ a, d ~/ a);
  }

  String get compactOrMixedLaTeX {
    if (den == 1) return '$num';
    final String sign = num < 0 ? '-' : '';
    final int absN = num.abs();
    if (absN > den) {
      final int whole = absN ~/ den;
      final int rem = absN % den;
      return '$sign$whole\\frac{$rem}{$den}';
    }
    return '$sign\\frac{$absN}{$den}';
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
    final String sign = num < 0 ? '-' : '';
    final int absN = num.abs();
    if (absN > den) {
      final int whole = absN ~/ den;
      final int rem = absN % den;
      return '$sign$whole $rem/$den';
    }
    return '$num/$den';
  }
}