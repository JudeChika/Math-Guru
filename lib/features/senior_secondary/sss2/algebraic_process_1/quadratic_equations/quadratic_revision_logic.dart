import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'quadratic_revision_models.dart';

class QuadraticRevisionLogic {
  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 3.1 & Exercise 3a)
  // ===========================================================================
  static const List<QuadraticRevisionPreset> examPresets = [
    // Textbook Worked Examples
    QuadraticRevisionPreset(
      chipLabel: "Example 1: (x − 4)(x + 9) = 0 → 4 or −9",
      toolMode: 1,
      varName: 'x',
      p1: "1",
      p2: "-4",
      p3: "1",
      p4: "9",
    ),
    QuadraticRevisionPreset(
      chipLabel: "Example 2: 2x² + 13x = 15 → −7½ or 1",
      toolMode: 3,
      varName: 'x',
      p1: "2x^2 + 13x",
      p2: "15",
    ),
    QuadraticRevisionPreset(
      chipLabel: "Zero-Product Principle & Factorisation Guide",
      toolMode: 4,
    ),

    // Exercise 3a Practice Families
    QuadraticRevisionPreset(
      chipLabel: "Two Brackets: (2x − 9)(x + 8) = 0",
      toolMode: 1,
      varName: 'x',
      p1: "2",
      p2: "-9",
      p3: "1",
      p4: "8",
    ),
    QuadraticRevisionPreset(
      chipLabel: "Reversed Brackets: (5 − b)(12 − 5b) = 0",
      toolMode: 1,
      varName: 'b',
      p1: "-1",
      p2: "5",
      p3: "-5",
      p4: "12",
    ),
    QuadraticRevisionPreset(
      chipLabel: "Repeated Root: (2y + 7)² = 0 → −3½",
      toolMode: 2,
      varName: 'y',
      p1: "2",
      p2: "7",
    ),
    QuadraticRevisionPreset(
      chipLabel: "Common Factor: c² + 10c = 0 → 0 or −10",
      toolMode: 0,
      varName: 'c',
      p1: "1",
      p2: "10",
      p3: "0",
    ),
    QuadraticRevisionPreset(
      chipLabel: "Rearrange + Common Factor: 6z = 5z²",
      toolMode: 3,
      varName: 'z',
      p1: "6z",
      p2: "5z^2",
    ),
    QuadraticRevisionPreset(
      chipLabel: "Monic Trinomial: d² − 5d + 6 = 0 → 2 or 3",
      toolMode: 0,
      varName: 'd',
      p1: "1",
      p2: "-5",
      p3: "6",
    ),
    QuadraticRevisionPreset(
      chipLabel: "Negative x² Term: 15 − 2e − e² = 0",
      toolMode: 0,
      varName: 'e',
      p1: "-1",
      p2: "-2",
      p3: "15",
    ),
    QuadraticRevisionPreset(
      chipLabel: "Large Constant: f² + 25f + 150 = 0",
      toolMode: 0,
      varName: 'f',
      p1: "1",
      p2: "25",
      p3: "150",
    ),
    QuadraticRevisionPreset(
      chipLabel: "Non-Monic AC-Method: 2h² − 5h + 3 = 0",
      toolMode: 0,
      varName: 'h',
      p1: "2",
      p2: "-5",
      p3: "3",
    ),
    QuadraticRevisionPreset(
      chipLabel: "Negative Leading a: 35 + 18u − 5u² = 0",
      toolMode: 0,
      varName: 'u',
      p1: "-5",
      p2: "18",
      p3: "35",
    ),
    QuadraticRevisionPreset(
      chipLabel: "Rearrange Non-Monic: 10m² = 41m + 45",
      toolMode: 3,
      varName: 'm',
      p1: "10m^2",
      p2: "41m + 45",
    ),
    QuadraticRevisionPreset(
      chipLabel: "Rearrange Both Sides: 21v = 8v² − 9",
      toolMode: 3,
      varName: 'v',
      p1: "21v",
      p2: "8v^2 - 9",
    ),
  ];

  // ===========================================================================
  // EXACT RATIONAL ARITHMETIC, FORMATTING & FULL-STEP PROTOCOL HELPERS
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

  static String fmtDouble(double value, {int decimals = 2}) {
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

  static int _parseInt(String raw, String fieldName) {
    final String cleaned = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll(' ', '')
        .trim();
    if (cleaned.isEmpty) {
      throw FormatException('Please enter a whole number for $fieldName.');
    }
    final int? val = int.tryParse(cleaned);
    if (val == null) {
      throw FormatException(
        '"$raw" is not a valid whole number for $fieldName. (For decimals or fractions, multiply through by the LCD first.)',
      );
    }
    return val;
  }

  static String _cleanVar(String raw) {
    final String s = raw.trim().replaceAll(RegExp(r'[^a-zA-Z]'), '');
    return s.isEmpty ? 'x' : s[0];
  }

  /// Formats `a*x^2 + b*x + c` cleanly in LaTeX (e.g. `2x^2 + 13x - 15`).
  static String formatQuadraticLaTeX(int a, int b, int c, String v) {
    final StringBuffer sb = StringBuffer();
    if (a != 0) {
      if (a == 1) {
        sb.write('$v^2');
      } else if (a == -1) {
        sb.write('-$v^2');
      } else {
        sb.write('$a$v^2');
      }
    }
    if (b != 0) {
      final String sign = b > 0 ? (sb.isEmpty ? '' : ' + ') : (sb.isEmpty ? '-' : ' - ');
      final int absB = b.abs();
      sb.write('$sign${absB == 1 ? "" : "$absB"}$v');
    }
    if (c != 0) {
      final String sign = c > 0 ? (sb.isEmpty ? '' : ' + ') : (sb.isEmpty ? '-' : ' - ');
      sb.write('$sign${c.abs()}');
    }
    return sb.isEmpty ? '0' : sb.toString();
  }

  /// Formats linear expression `p*v + q` cleanly in LaTeX.
  /// If `p < 0` and `q > 0` (like `5 - b`), writes `5 - b` when `preferPositiveFirst` is true.
  static String formatLinearLaTeX(
      int p,
      int q,
      String v, {
        bool preferPositiveFirst = false,
      }) {
    if (preferPositiveFirst && p < 0 && q > 0) {
      final int absP = p.abs();
      return '$q - ${absP == 1 ? "" : "$absP"}$v';
    }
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
      final String sign = q > 0 ? (sb.isEmpty ? '' : ' + ') : (sb.isEmpty ? '-' : ' - ');
      sb.write('$sign${q.abs()}');
    }
    return sb.isEmpty ? '0' : sb.toString();
  }

  static String formatSignedTermPlain(int coeff, String suffix) {
    if (coeff == 0) return '0';
    final String sign = coeff > 0 ? '+' : '−';
    final int absC = coeff.abs();
    if (suffix.isEmpty) return '$sign$absC';
    return '$sign${absC == 1 ? "" : "$absC"}$suffix';
  }

  static String formatSignedTermLaTeX(int coeff, String suffix, {bool first = false}) {
    if (coeff == 0) return '0';
    final String sign = coeff > 0 ? (first ? '' : ' + ') : (first ? '-' : ' - ');
    final int absC = coeff.abs();
    if (suffix.isEmpty) return '$sign$absC';
    return '$sign${absC == 1 ? "" : "$absC"}$suffix';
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴)');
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
        .replaceAll('≠', ' \\neq ');
  }

  static String _ruleReasonToLaTeX(String reason) {
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴)');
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
  /// line by line so young SS2 students never miss an algebraic step.
  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<QuadraticRevisionStep> steps,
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
  /// (e.g. `2x^2 + 13x`, `8v^2 - 9`, `35 + 18u - 5u^2`, `6z`, `15`).
  static ({int a, int b, int c, String detectedVar}) _parseQuadraticSide(
      String raw,
      String fallbackVar,
      String sideLabel,
      ) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('²', '^2')
        .replaceAll(' ', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter the expression for $sideLabel.');
    }
    if (s == '0') {
      return (a: 0, b: 0, c: 0, detectedVar: fallbackVar);
    }

    // Detect single letter variable if present
    final RegExpMatch? varMatch = RegExp(r'[a-zA-Z]').firstMatch(s);
    final String v = varMatch != null ? varMatch.group(0)! : fallbackVar;

    // Normalize minus signs into +- tokens for splitting
    String tokenized = s.replaceAll('-', '+-');
    if (tokenized.startsWith('+')) {
      tokenized = tokenized.substring(1);
    }
    final List<String> terms =
    tokenized.split('+').where((t) => t.isNotEmpty).toList();

    int a = 0;
    int b = 0;
    int c = 0;

    for (final String term in terms) {
      if (term.endsWith('$v^2')) {
        final String prefix = term.substring(0, term.length - 3);
        if (prefix.isEmpty || prefix == '+') {
          a += 1;
        } else if (prefix == '-') {
          a -= 1;
        } else {
          final int? val = int.tryParse(prefix);
          if (val == null) {
            throw FormatException('Could not read "$term" in $sideLabel.');
          }
          a += val;
        }
      } else if (term.endsWith(v)) {
        final String prefix = term.substring(0, term.length - 1);
        if (prefix.isEmpty || prefix == '+') {
          b += 1;
        } else if (prefix == '-') {
          b -= 1;
        } else {
          final int? val = int.tryParse(prefix);
          if (val == null) {
            throw FormatException('Could not read "$term" in $sideLabel.');
          }
          b += val;
        }
      } else {
        final int? val = int.tryParse(term);
        if (val == null) {
          throw FormatException(
            'Could not read "$term" in $sideLabel. Use terms like 2x^2, -5x, or 15.',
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

  static QuadraticRevisionResult solve({
    required int toolMode,
    String varNameRaw = 'x',
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
  }) {
    try {
      final String v = _cleanVar(varNameRaw);
      switch (toolMode) {
        case 0:
          return _solveStandardQuadratic(
            a: _parseInt(p1Raw, 'Coefficient of $v² (a)'),
            b: _parseInt(p2Raw, 'Coefficient of $v (b)'),
            c: _parseInt(p3Raw, 'Constant term (c)'),
            v: v,
          );
        case 1:
          return _solveFactorisedBrackets(
            p: _parseInt(p1Raw, 'First bracket $v-coeff (p)'),
            q: _parseInt(p2Raw, 'First bracket constant (q)'),
            r: _parseInt(p3Raw, 'Second bracket $v-coeff (r)'),
            s: _parseInt(p4Raw, 'Second bracket constant (s)'),
            v: v,
          );
        case 2:
          return _solveRepeatedSquare(
            p: _parseInt(p1Raw, 'Bracket $v-coeff (p)'),
            q: _parseInt(p2Raw, 'Bracket constant (q)'),
            v: v,
          );
        case 3:
          return _solveRearrangeAndFactorise(
            lhsRaw: p1Raw,
            rhsRaw: p2Raw,
            fallbackVar: v,
          );
        case 4:
          return _solveZeroProductConceptGuide();
        default:
          return QuadraticRevisionResult.error(
            toolMode: toolMode,
            message: 'Unknown Quadratic Equations tool mode.',
          );
      }
    } catch (e) {
      return QuadraticRevisionResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // CORE ENGINE: SOLVE ANY STANDARD QUADRATIC a*v² + b*v + c = 0 BY FACTORISATION
  // ===========================================================================

  static QuadraticRevisionResult _solveStandardQuadratic({
    required int a,
    required int b,
    required int c,
    required String v,
    List<QuadraticRevisionStep> prefixSteps = const [],
    List<String> extraGiven = const [],
    int reportToolMode = 0,
  }) {
    if (a == 0) {
      throw FormatException(
        'The coefficient of $v² (a) cannot be 0 in a quadratic equation! (When a = 0, the equation is linear, not quadratic.)',
      );
    }

    final List<QuadraticRevisionStep> steps = List.of(prefixSteps);
    final List<String> given = [
      ...extraGiven,
      'Standard form equation: ${formatQuadraticLaTeX(a, b, c, v).replaceAll('^2', '²')} = 0',
      'Coefficients: a = $a, b = $b, c = $c',
    ];
    int stepNum = steps.length + 1;

    int curA = a;
    int curB = b;
    int curC = c;

    // Step A: If leading coefficient a < 0, multiply every term by -1 so a > 0
    if (curA < 0) {
      final String beforeEq = '${formatQuadraticLaTeX(curA, curB, curC, v)} = 0';
      curA = -curA;
      curB = -curB;
      curC = -curC;
      final String afterEq = '${formatQuadraticLaTeX(curA, curB, curC, v)} = 0';

      steps.add(QuadraticRevisionStep(
        stepNumber: stepNum++,
        ruleUsed: 'Make Leading Coefficient Positive (Multiply Both Sides by −1)',
        title: 'Step ${stepNum - 1}: Multiply Every Term by **−1** so the **\$$v^2\$** Term Is Positive!',
        description:
        '• Factorising is much easier and less error-prone when the coefficient of **\$$v^2\$** is **positive**.\n'
            '• Multiply every term on both sides by **−1** (every sign flips, and **\$0 \\times (-1) = 0\$**):',
        mathLinesLaTeX: [
          beforeEq,
          '(-1) \\times (${formatQuadraticLaTeX(a, b, c, v)}) = (-1) \\times 0',
          '\\mathbf{$afterEq}',
        ],
        isRuleRecall: steps.isEmpty,
      ));
    }

    // Step B: Pull out any common numeric HCF > 1 across a, b, c
    final int numGcf = _gcd(_gcd(curA, curB), curC);
    if (numGcf > 1) {
      final String beforeEq = '${formatQuadraticLaTeX(curA, curB, curC, v)} = 0';
      curA ~/= numGcf;
      curB ~/= numGcf;
      curC ~/= numGcf;
      final String afterEq = '${formatQuadraticLaTeX(curA, curB, curC, v)} = 0';

      steps.add(QuadraticRevisionStep(
        stepNumber: stepNum++,
        ruleUsed: 'Divide Through by Highest Common Factor (HCF = $numGcf)',
        title: 'Step ${stepNum - 1}: Divide Every Term by **HCF = $numGcf** to Simplify!',
        description:
        '• Every coefficient is divisible by **$numGcf**. Dividing both sides by **$numGcf** keeps the exact same roots with smaller numbers:',
        mathLinesLaTeX: [
          beforeEq,
          '\\frac{${formatQuadraticLaTeX(curA * numGcf, curB * numGcf, curC * numGcf, v)}}{$numGcf} = \\frac{0}{$numGcf}',
          '\\mathbf{$afterEq}',
        ],
      ));
    }

    // -------------------------------------------------------------------------
    // CASE 1: COMMON FACTOR QUADRATIC (c = 0, e.g. c² + 10c = 0 or 5z² - 6z = 0)
    // -------------------------------------------------------------------------
    if (curC == 0) {
      final _ExactFrac root1 = const _ExactFrac(0, 1);
      final _ExactFrac root2 = _ExactFrac.reduced(-curB, curA);
      final String bracketTex = formatLinearLaTeX(curA, curB, v);

      steps.add(QuadraticRevisionStep(
        stepNumber: stepNum++,
        ruleUsed: 'Common Factor Factorisation (No Constant Term: c = 0)',
        title: 'Step ${stepNum - 1}: Factor Out the Common Variable **\$$v\$** → **\$$v($bracketTex) = 0\$**!',
        description:
        '• Notice there is no constant term (**\$c = 0\$**). Both **\$${formatQuadraticLaTeX(curA, 0, 0, v)}\$** and **\$${formatLinearLaTeX(curB, 0, v)}\$** share a common factor **\$$v\$**.\n'
            '• Pull **\$$v\$** outside a bracket (check by expanding back: **\$$v \\times ${formatLinearLaTeX(curA, 0, v)} = ${formatQuadraticLaTeX(curA, 0, 0, v)}\$** and **\$$v \\times (${curB}) = ${formatLinearLaTeX(curB, 0, v)}\$**):',
        mathLinesLaTeX: [
          '${formatQuadraticLaTeX(curA, curB, 0, v)} = 0',
          '\\mathbf{$v($bracketTex) = 0}',
        ],
        isRuleRecall: steps.isEmpty,
      ));

      steps.add(QuadraticRevisionStep(
        stepNumber: stepNum++,
        ruleUsed: 'Zero-Product Principle: If A × B = 0, Either A = 0 or B = 0',
        title: 'Step ${stepNum - 1}: Set Each Factor Equal to **0** and Solve for **\$$v\$** ✓!',
        description:
        '• **Warning:** Never divide both sides by **\$$v\$** (dividing by **\$$v\$** loses the root **\$$v = 0\$**!).\n'
            '• Instead, apply the **Zero-Product Principle**: either **\$$v = 0\$** or **\$$bracketTex = 0\$**:',
        mathLinesLaTeX: [
          '\\text{Either } $v = 0 \\quad \\text{or} \\quad $bracketTex = 0',
          if (curB != 0)
            '${formatLinearLaTeX(curA, 0, v)} = ${-curB} \\quad (\\text{Move } ${curB > 0 ? "+$curB" : "$curB"} \\text{ to the RHS})',
          if (curA != 1 && curB != 0)
            '$v = \\frac{${-curB}}{$curA} = \\mathbf{${root2.fullDisplayLaTeX}}',
          '\\therefore \\; $v = \\mathbf{0} \\quad \\text{or} \\quad $v = \\mathbf{${root2.fullDisplayLaTeX}}',
        ],
      ));

      final String hTex =
          '\\textbf{Common Factor Quadratic: } ${formatQuadraticLaTeX(a, b, c, v)} = 0 \\implies $v = \\mathbf{0} \\text{ or } \\mathbf{${root2.compactLaTeX}}';

      return QuadraticRevisionResult(
        toolMode: reportToolMode,
        ruleRecallTitle: 'Common Factor Rule (c = 0): Always Factor Out $v — Never Divide by $v!',
        ruleRecallBody:
        'When the constant term is **0**, factor out **\$$v\$** to get **\$$v($bracketTex) = 0\$**. Dividing by **\$$v\$** would illegally throw away the valid root **\$$v = 0\$**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Factorised Form': '$v($bracketTex) = 0',
          'Root 1 ($v₁)': '\\mathbf{0}',
          'Root 2 ($v₂)': '\\mathbf{${root2.fullDisplayLaTeX}}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; $v = \\mathbf{0} \\quad \\text{or} \\quad $v = \\mathbf{${root2.fullDisplayLaTeX}}',
        ]),
        steps: steps,
        canvasData: QuadraticRevisionCanvasData(
          totalSteps: steps.length,
          visualKind: QuadraticRevisionVisualKind.commonFactorAndConceptBoard,
          coeffA: curA.toDouble(),
          coeffB: curB.toDouble(),
          coeffC: 0.0,
          variableSymbol: v,
          root1Value: root1.asDouble,
          root2Value: root2.asDouble,
          root1Label: '0',
          root2Label: root2.plainLabel,
          isRepeatedRoot: curB == 0,
          factor1Label: '$v = 0',
          factor2Label: '${bracketTex.replaceAll(' ', '')} = 0',
          factorBoxHighlightSteps: const [1],
          zeroProductHighlightSteps: [steps.length],
          rootPlotHighlightSteps: [steps.length],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '$v($bracketTex) = 0 \\implies $v = 0 \\text{ or } ${root2.compactLaTeX}',
          card1Title: 'Common Factor',
          card1LaTeX: '$v($bracketTex)',
          card2Title: 'Root 1 ($v₁)',
          card2LaTeX: '\\mathbf{0}',
          card3Title: 'Root 2 ($v₂)',
          card3LaTeX: '\\mathbf{${root2.compactLaTeX}}',
          bottomSummaryLaTeX:
          '\\therefore \\; $v = \\mathbf{0} \\quad \\text{or} \\quad $v = \\mathbf{${root2.fullDisplayLaTeX}}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // CHECK DISCRIMINANT Δ = b² - 4ac FOR RATIONAL FACTORISABILITY
    // -------------------------------------------------------------------------
    final int disc = curB * curB - 4 * curA * curC;
    if (disc < 0) {
      throw FormatException(
        'Cannot factorise over real numbers: Discriminant Δ = b² − 4ac = ($curB)² − 4($curA)($curC) = $disc < 0, so this equation has no real roots.',
      );
    }
    final int sqrtDisc = math.sqrt(disc).round();
    if (sqrtDisc * sqrtDisc != disc) {
      throw FormatException(
        'This quadratic does not factorise neatly with whole numbers because b² − 4ac = $disc is not a perfect square! Use Completing the Square (Subtopic 3) or the Quadratic Formula (Subtopic 4) to find its irrational roots.',
      );
    }

    // -------------------------------------------------------------------------
    // CASE 2: GENERAL FACTORISABLE TRINOMIAL (AC-METHOD — ZERO SKIPPED STEPS)
    // -------------------------------------------------------------------------
    final int ac = curA * curC;
    // Exact integer pair (pSplit, qSplit) where pSplit + qSplit = curB and pSplit * qSplit = ac
    final int pSplit = (curB + sqrtDisc) ~/ 2;
    final int qSplit = (curB - sqrtDisc) ~/ 2;

    steps.add(QuadraticRevisionStep(
      stepNumber: stepNum++,
      ruleUsed: 'AC-Method: Find Two Numbers Whose Product = a × c and Sum = b',
      title: 'Step ${stepNum - 1}: Find Factor Pair **($pSplit, $qSplit)** with Product **$ac** and Sum **$curB**!',
      description:
      '• Identify **\$a = $curA\$**, **\$b = $curB\$**, and **\$c = $curC\$**.\n'
          '• Multiply **\$a \\times c = $curA \\times ($curC) = $ac\$**.\n'
          '• We need two integers **\$p\$** and **\$q\$** such that **\$p \\times q = $ac\$** AND **\$p + q = $curB\$**.\n'
          '• Testing factor pairs of **$ac** gives **\$p = $pSplit\$** and **\$q = $qSplit\$**:',
      mathLinesLaTeX: [
        'a = $curA, \\quad b = $curB, \\quad c = $curC',
        '\\text{Product } (a \\times c) = $curA \\times ($curC) = \\mathbf{$ac}, \\qquad \\text{Sum } (b) = \\mathbf{$curB}',
        '\\text{Check Product: } ($pSplit) \\times ($qSplit) = $ac \\; \\checkmark',
        '\\text{Check Sum: } ($pSplit) + ($qSplit) = $curB \\; \\checkmark',
      ],
      isRuleRecall: steps.isEmpty,
    ));

    // Compute exact factorised brackets (f1A*v + f1B)(f2A*v + f2B) = 0
    // Grouping: (curA*v^2 + pSplit*v) + (qSplit*v + curC) = 0
    final int g1 = _gcd(curA, pSplit); // Always positive since curA > 0
    final int innerA = curA ~/ g1;
    final int innerB = pSplit ~/ g1;

    // Second group factor g2 has the same sign as qSplit (or ensures g2 * innerA == qSplit)
    final int g2 = qSplit ~/ innerA;

    final String innerBracketTex = formatLinearLaTeX(innerA, innerB, v);
    final String outerBracketTex = formatLinearLaTeX(g1, g2, v);
    final String splitExprTex =
        '${formatQuadraticLaTeX(curA, 0, 0, v)}${formatSignedTermLaTeX(pSplit, v)}${formatSignedTermLaTeX(qSplit, v)}${formatSignedTermLaTeX(curC, "")} = 0';

    steps.add(QuadraticRevisionStep(
      stepNumber: stepNum++,
      ruleUsed: 'Split Middle Term & Factorise by Grouping in Pairs',
      title: 'Step ${stepNum - 1}: Split **\$${formatLinearLaTeX(curB, 0, v)}\$** into **\$${formatLinearLaTeX(pSplit, 0, v)}${formatSignedTermLaTeX(qSplit, v)}\$** and Group!',
      description:
      '• Replace the middle term **\$${formatLinearLaTeX(curB, 0, v)}\$** with **\$${formatLinearLaTeX(pSplit, 0, v)}${formatSignedTermLaTeX(qSplit, v)}\$**.\n'
          '• Group the first two terms and factor out **\$${formatLinearLaTeX(g1, 0, v)}\$**; group the last two terms and factor out **\$${g2 >= 0 ? "+$g2" : "$g2"}\$**.\n'
          '• Notice the matching common bracket **\$($innerBracketTex)\$** appears in both groups — pull it to the front:',
      mathLinesLaTeX: [
        '${formatQuadraticLaTeX(curA, curB, curC, v)} = 0',
        splitExprTex,
        '(${formatQuadraticLaTeX(curA, pSplit, 0, v)}) + (${formatLinearLaTeX(qSplit, curC, v)}) = 0',
        '${formatLinearLaTeX(g1, 0, v)}($innerBracketTex) ${g2 >= 0 ? "+ $g2" : "- ${g2.abs()}"}($innerBracketTex) = 0',
        if (g1 == innerA && g2 == innerB)
          '\\mathbf{($outerBracketTex)^2 = 0}'
        else
          '\\mathbf{($outerBracketTex)($innerBracketTex) = 0}',
      ],
    ));

    // Solve both linear factors with Zero-Product Principle
    final _ExactFrac r1 = _ExactFrac.reduced(-g2, g1);
    final _ExactFrac r2 = _ExactFrac.reduced(-innerB, innerA);
    final bool isRepeated = r1 == r2;

    steps.add(QuadraticRevisionStep(
      stepNumber: stepNum++,
      ruleUsed: 'Zero-Product Principle: If A × B = 0, Either A = 0 or B = 0',
      title: isRepeated
          ? 'Step ${stepNum - 1}: Solve **\$$outerBracketTex = 0\$** → Repeated Root **\$$v = ${r1.compactLaTeX}\$** ✓!'
          : 'Step ${stepNum - 1}: Set Each Bracket to **0** → **\$$v = ${r1.compactLaTeX}\$** or **\$$v = ${r2.compactLaTeX}\$** ✓!',
      description:
      '• Since the product of the two brackets equals **0**, set each bracket equal to **0** separately and solve step-by-step:',
      mathLinesLaTeX: [
        '\\text{Either } $outerBracketTex = 0 \\quad \\text{or} \\quad $innerBracketTex = 0',
        '${formatLinearLaTeX(g1, 0, v)} = ${-g2} \\quad \\text{or} \\quad ${formatLinearLaTeX(innerA, 0, v)} = ${-innerB}',
        if (g1 != 1 || innerA != 1)
          '$v = \\frac{${-g2}}{$g1} \\quad \\text{or} \\quad $v = \\frac{${-innerB}}{$innerA}',
        isRepeated
            ? '\\therefore \\; $v = \\mathbf{${r1.fullDisplayLaTeX}} \\; (\\text{twice / repeated root})'
            : '\\therefore \\; $v = \\mathbf{${r1.fullDisplayLaTeX}} \\quad \\text{or} \\quad $v = \\mathbf{${r2.fullDisplayLaTeX}}',
      ],
    ));

    // Verification Check Step
    steps.add(QuadraticRevisionStep(
      stepNumber: stepNum++,
      ruleUsed: 'Verification Check: Substitute Roots Back into Original Equation',
      title: 'Step ${stepNum - 1}: Verify Both Roots Satisfy **\$${formatQuadraticLaTeX(curA, curB, curC, v)} = 0\$** ✓!',
      description:
      '• Always double-check in exams by plugging your roots back into the factorised form (or original equation) to confirm you get **0**:',
      mathLinesLaTeX: [
        '\\text{At } $v = ${r1.compactLaTeX}: \\; (${g1}(${r1.compactLaTeX}) ${g2 >= 0 ? "+ $g2" : "- ${g2.abs()}"}) = 0 \\implies 0 \\times (\\dots) = 0 \\; \\checkmark',
        if (!isRepeated)
          '\\text{At } $v = ${r2.compactLaTeX}: \\; (${innerA}(${r2.compactLaTeX}) ${innerB >= 0 ? "+ $innerB" : "- ${innerB.abs()}"}) = 0 \\implies (\\dots) \\times 0 = 0 \\; \\checkmark',
      ],
    ));

    final String factorisedEqTex = isRepeated
        ? '($outerBracketTex)^2 = 0'
        : '($outerBracketTex)($innerBracketTex) = 0';

    final String rootsShortTex = isRepeated
        ? '$v = \\mathbf{${r1.compactLaTeX}} \\; (\\text{twice})'
        : '$v = \\mathbf{${r1.compactLaTeX}} \\text{ or } \\mathbf{${r2.compactLaTeX}}';

    final String hTex =
        '\\textbf{Solve by Factorisation: } ${formatQuadraticLaTeX(a, b, c, v)} = 0 \\implies $rootsShortTex';

    return QuadraticRevisionResult(
      toolMode: reportToolMode,
      ruleRecallTitle: 'Zero-Product Principle: Rearrange to = 0, Factorise, Then Set Each Bracket to 0!',
      ruleRecallBody:
      'If the product of two expressions is **0** (**\$A \\times B = 0\$**), then either **\$A = 0\$** or **\$B = 0\$**. Always make the right-hand side **0** first before factorising!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Factorised Form': factorisedEqTex,
        'Root 1 ($v₁)': '\\mathbf{${r1.fullDisplayLaTeX}}',
        'Root 2 ($v₂)': isRepeated
            ? '\\mathbf{${r1.fullDisplayLaTeX}} \\; (\\text{repeated})'
            : '\\mathbf{${r2.fullDisplayLaTeX}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        isRepeated
            ? '\\therefore \\; $v = \\mathbf{${r1.fullDisplayLaTeX}} \\; (\\text{repeated root})'
            : '\\therefore \\; $v = \\mathbf{${r1.fullDisplayLaTeX}} \\quad \\text{or} \\quad $v = \\mathbf{${r2.fullDisplayLaTeX}}',
      ]),
      steps: steps,
      canvasData: QuadraticRevisionCanvasData(
        totalSteps: steps.length,
        visualKind:
        QuadraticRevisionVisualKind.factorisationBoxAndParabolaBoard,
        coeffA: curA.toDouble(),
        coeffB: curB.toDouble(),
        coeffC: curC.toDouble(),
        variableSymbol: v,
        root1Value: r1.asDouble,
        root2Value: r2.asDouble,
        root1Label: r1.plainLabel,
        root2Label: r2.plainLabel,
        isRepeatedRoot: isRepeated,
        boxTopHeader1: '${innerA == 1 ? "" : "$innerA"}$v',
        boxTopHeader2: formatSignedTermPlain(innerB, ''),
        boxLeftHeader1: '${g1 == 1 ? "" : "$g1"}$v',
        boxLeftHeader2: formatSignedTermPlain(g2, ''),
        boxCellTL: '${curA == 1 ? "" : "$curA"}$v²',
        boxCellTR: formatSignedTermPlain(pSplit, v),
        boxCellBL: formatSignedTermPlain(qSplit, v),
        boxCellBR: formatSignedTermPlain(curC, ''),
        factor1Label: '${outerBracketTex.replaceAll(' ', '')} = 0',
        factor2Label: '${innerBracketTex.replaceAll(' ', '')} = 0',
        rearrangeHighlightSteps: const [1],
        factorBoxHighlightSteps: [math.max(1, steps.length - 2)],
        zeroProductHighlightSteps: [math.max(1, steps.length - 1)],
        rootPlotHighlightSteps: [steps.length],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '$factorisedEqTex \\implies $rootsShortTex',
        card1Title: 'Factor Pair (p, q)',
        card1LaTeX: '($pSplit, \\; $qSplit)',
        card2Title: 'Factorised Form',
        card2LaTeX: factorisedEqTex,
        card3Title: 'Roots',
        card3LaTeX: rootsShortTex,
        bottomSummaryLaTeX: isRepeated
            ? '\\therefore \\; $v = \\mathbf{${r1.fullDisplayLaTeX}} \\; (\\text{repeated})'
            : '\\therefore \\; $v = \\mathbf{${r1.fullDisplayLaTeX}} \\quad \\text{or} \\quad $v = \\mathbf{${r2.fullDisplayLaTeX}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: ALREADY FACTORISED (p*v + q)(r*v + s) = 0 (EXAMPLE 1, EX. 3a Q1–Q3)
  // ===========================================================================

  static QuadraticRevisionResult _solveFactorisedBrackets({
    required int p,
    required int q,
    required int r,
    required int s,
    required String v,
  }) {
    if (p == 0 || r == 0) {
      throw FormatException(
        'Both brackets must contain the variable $v (so p ≠ 0 and r ≠ 0).',
      );
    }

    final String b1Tex =
    formatLinearLaTeX(p, q, v, preferPositiveFirst: p < 0 && q > 0);
    final String b2Tex =
    formatLinearLaTeX(r, s, v, preferPositiveFirst: r < 0 && s > 0);

    final _ExactFrac root1 = _ExactFrac.reduced(-q, p);
    final _ExactFrac root2 = _ExactFrac.reduced(-s, r);
    final bool isRepeated = root1 == root2;

    final int expA = p * r;
    final int expB = p * s + q * r;
    final int expC = q * s;

    final given = <String>[
      'Factorised quadratic equation: ($b1Tex)($b2Tex) = 0',
      'Right-hand side is already 0, so we apply the Zero-Product Principle directly!',
    ];

    final steps = <QuadraticRevisionStep>[
      QuadraticRevisionStep(
        stepNumber: 1,
        ruleUsed: 'Zero-Product Principle: If A × B = 0, Either A = 0 or B = 0',
        title: 'Step 1: Split Into Two Separate Linear Equations (**\$$b1Tex = 0\$** or **\$$b2Tex = 0\$**)!',
        description:
        '• **Do NOT expand the brackets!** The equation is already factorised with **0** on the right-hand side.\n'
            '• By the **Zero-Product Principle**, if two brackets multiply to **0**, then at least one bracket must equal **0**:',
        mathLinesLaTeX: [
          '($b1Tex)($b2Tex) = 0',
          '\\text{Either } $b1Tex = 0 \\quad \\text{or} \\quad $b2Tex = 0',
        ],
        isRuleRecall: true,
      ),
      QuadraticRevisionStep(
        stepNumber: 2,
        ruleUsed: 'Solve the First Linear Equation ($b1Tex = 0)',
        title: 'Step 2: Solve First Bracket **\$$b1Tex = 0\$** → **\$$v = ${root1.compactLaTeX}\$**!',
        description:
        '• Isolate the **\$$v\$** term and divide by its coefficient step-by-step:',
        mathLinesLaTeX: [
          '$b1Tex = 0',
          if (p < 0 && q > 0) ...[
            '$q = ${p.abs() == 1 ? "" : "${p.abs()}"}$v \\quad (\\text{Add } ${p.abs() == 1 ? "" : "${p.abs()}"}$v \\text{ to both sides})',
            if (p.abs() != 1) '$v = \\frac{$q}{${p.abs()}} = \\mathbf{${root1.fullDisplayLaTeX}}'
            else '$v = \\mathbf{${root1.fullDisplayLaTeX}}',
          ] else ...[
            '${formatLinearLaTeX(p, 0, v)} = ${-q} \\quad (\\text{Move } ${q >= 0 ? "+$q" : "$q"} \\text{ to the RHS})',
            if (p != 1) '$v = \\frac{${-q}}{$p} = \\mathbf{${root1.fullDisplayLaTeX}}'
            else '$v = \\mathbf{${root1.fullDisplayLaTeX}}',
          ],
        ],
      ),
      QuadraticRevisionStep(
        stepNumber: 3,
        ruleUsed: 'Solve the Second Linear Equation ($b2Tex = 0)',
        title: 'Step 3: Solve Second Bracket **\$$b2Tex = 0\$** → **\$$v = ${root2.compactLaTeX}\$** ✓!',
        description:
        '• Now isolate **\$$v\$** in the second bracket using the exact same method:',
        mathLinesLaTeX: [
          '$b2Tex = 0',
          if (r < 0 && s > 0) ...[
            '$s = ${r.abs() == 1 ? "" : "${r.abs()}"}$v \\quad (\\text{Add } ${r.abs() == 1 ? "" : "${r.abs()}"}$v \\text{ to both sides})',
            if (r.abs() != 1) '$v = \\frac{$s}{${r.abs()}} = \\mathbf{${root2.fullDisplayLaTeX}}'
            else '$v = \\mathbf{${root2.fullDisplayLaTeX}}',
          ] else ...[
            '${formatLinearLaTeX(r, 0, v)} = ${-s} \\quad (\\text{Move } ${s >= 0 ? "+$s" : "$s"} \\text{ to the RHS})',
            if (r != 1) '$v = \\frac{${-s}}{$r} = \\mathbf{${root2.fullDisplayLaTeX}}'
            else '$v = \\mathbf{${root2.fullDisplayLaTeX}}',
          ],
          isRepeated
              ? '\\therefore \\; $v = \\mathbf{${root1.fullDisplayLaTeX}} \\; (\\text{repeated root})'
              : '\\therefore \\; $v = \\mathbf{${root1.fullDisplayLaTeX}} \\quad \\text{or} \\quad $v = \\mathbf{${root2.fullDisplayLaTeX}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Factorised Equation: } ($b1Tex)($b2Tex) = 0 \\implies $v = \\mathbf{${root1.compactLaTeX}} \\text{ or } \\mathbf{${root2.compactLaTeX}}';

    return QuadraticRevisionResult(
      toolMode: 1,
      ruleRecallTitle: 'Never Expand an Already-Factorised Quadratic Equal to Zero!',
      ruleRecallBody:
      'When an equation is already written as **\$($b1Tex)($b2Tex) = 0\$**, go straight to setting each bracket equal to **0**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'First Root ($v₁)': '\\mathbf{${root1.fullDisplayLaTeX}}',
        'Second Root ($v₂)': isRepeated
            ? '\\mathbf{${root1.fullDisplayLaTeX}} \\; (\\text{repeated})'
            : '\\mathbf{${root2.fullDisplayLaTeX}}',
        'Expanded Form (Check)': '${formatQuadraticLaTeX(expA, expB, expC, v)} = 0',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        isRepeated
            ? '\\therefore \\; $v = \\mathbf{${root1.fullDisplayLaTeX}} \\; (\\text{twice})'
            : '\\therefore \\; $v = \\mathbf{${root1.fullDisplayLaTeX}} \\quad \\text{or} \\quad $v = \\mathbf{${root2.fullDisplayLaTeX}}',
      ]),
      steps: steps,
      canvasData: QuadraticRevisionCanvasData(
        totalSteps: steps.length,
        visualKind: QuadraticRevisionVisualKind.zeroProductSplitBoard,
        coeffA: expA.toDouble(),
        coeffB: expB.toDouble(),
        coeffC: expC.toDouble(),
        variableSymbol: v,
        root1Value: root1.asDouble,
        root2Value: root2.asDouble,
        root1Label: root1.plainLabel,
        root2Label: root2.plainLabel,
        isRepeatedRoot: isRepeated,
        factor1Label: '${b1Tex.replaceAll(' ', '')} = 0',
        factor2Label: '${b2Tex.replaceAll(' ', '')} = 0',
        zeroProductHighlightSteps: const [1],
        factorBoxHighlightSteps: const [2],
        rootPlotHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Either } $b1Tex = 0 \\; (\\to ${root1.compactLaTeX}) \\quad \\text{or} \\quad $b2Tex = 0 \\; (\\to ${root2.compactLaTeX})',
        card1Title: 'Bracket 1',
        card1LaTeX: '$b1Tex = 0',
        card2Title: 'Bracket 2',
        card2LaTeX: '$b2Tex = 0',
        card3Title: 'Roots',
        card3LaTeX: '${root1.compactLaTeX}, \\; ${root2.compactLaTeX}',
        bottomSummaryLaTeX:
        '\\therefore \\; $v = \\mathbf{${root1.fullDisplayLaTeX}} \\quad \\text{or} \\quad $v = \\mathbf{${root2.fullDisplayLaTeX}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: REPEATED PERFECT SQUARE (p*v + q)² = 0 (EXERCISE 3a Q4)
  // ===========================================================================

  static QuadraticRevisionResult _solveRepeatedSquare({
    required int p,
    required int q,
    required String v,
  }) {
    if (p == 0) {
      throw FormatException('The coefficient of $v (p) cannot be 0.');
    }

    final String bTex =
    formatLinearLaTeX(p, q, v, preferPositiveFirst: p < 0 && q > 0);
    final _ExactFrac root = _ExactFrac.reduced(-q, p);

    final given = <String>[
      'Repeated perfect-square equation: ($bTex)² = 0',
    ];

    final steps = <QuadraticRevisionStep>[
      QuadraticRevisionStep(
        stepNumber: 1,
        ruleUsed: 'Meaning of Squaring a Bracket: A² = A × A',
        title: 'Step 1: Rewrite **\$($bTex)^2 = 0\$** as **\$($bTex)($bTex) = 0\$**!',
        description:
        '• Squaring a bracket means multiplying it by itself. Since both brackets are identical, both give the exact same equation **\$$bTex = 0\$**:',
        mathLinesLaTeX: [
          '($bTex)^2 = 0',
          '($bTex)($bTex) = 0',
          '\\therefore \\; $bTex = 0 \\quad (\\text{twice})',
        ],
        isRuleRecall: true,
      ),
      QuadraticRevisionStep(
        stepNumber: 2,
        ruleUsed: 'Solve the Linear Equation for the Repeated Root',
        title: 'Step 2: Isolate **\$$v\$** → **\$$v = ${root.fullDisplayLaTeX}\$** (Twice) ✓!',
        description:
        '• Move the constant term to the right-hand side and divide by the coefficient of **\$$v\$**:',
        mathLinesLaTeX: [
          '${formatLinearLaTeX(p, 0, v)} = ${-q}',
          if (p != 1) '$v = \\frac{${-q}}{$p} = \\mathbf{${root.fullDisplayLaTeX}}'
          else '$v = \\mathbf{${root.fullDisplayLaTeX}}',
          '\\therefore \\; $v = \\mathbf{${root.fullDisplayLaTeX}} \\; (\\text{repeated / equal roots})',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Perfect Square Equation: } ($bTex)^2 = 0 \\implies $v = \\mathbf{${root.compactLaTeX}} \\; (\\text{twice})';

    return QuadraticRevisionResult(
      toolMode: 2,
      ruleRecallTitle: 'Perfect Square = 0 Always Produces One Repeated (Equal) Root!',
      ruleRecallBody:
      'Because **\$($bTex)^2 = ($bTex)($bTex) = 0\$**, both brackets yield the exact same solution **\$$v = ${root.compactLaTeX}\$** (called a **repeated root** — the parabola just touches the x-axis at one point)!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Repeated Root ($v₁ = v₂)': '\\mathbf{${root.fullDisplayLaTeX}}',
        'Expanded Form':
        '${formatQuadraticLaTeX(p * p, 2 * p * q, q * q, v)} = 0',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; $v = \\mathbf{${root.fullDisplayLaTeX}} \\; (\\text{twice})',
      ]),
      steps: steps,
      canvasData: QuadraticRevisionCanvasData(
        totalSteps: steps.length,
        visualKind: QuadraticRevisionVisualKind.zeroProductSplitBoard,
        coeffA: (p * p).toDouble(),
        coeffB: (2 * p * q).toDouble(),
        coeffC: (q * q).toDouble(),
        variableSymbol: v,
        root1Value: root.asDouble,
        root2Value: root.asDouble,
        root1Label: root.plainLabel,
        root2Label: root.plainLabel,
        isRepeatedRoot: true,
        factor1Label: '${bTex.replaceAll(' ', '')} = 0',
        factor2Label: '${bTex.replaceAll(' ', '')} = 0',
        zeroProductHighlightSteps: const [1],
        rootPlotHighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '($bTex)($bTex) = 0 \\implies $v = \\mathbf{${root.fullDisplayLaTeX}} \\; (\\text{twice})',
        card1Title: 'Identical Factors',
        card1LaTeX: '($bTex)^2 = 0',
        card2Title: 'Linear Equation',
        card2LaTeX: '$bTex = 0',
        card3Title: 'Repeated Root',
        card3LaTeX: '\\mathbf{${root.compactLaTeX}}',
        bottomSummaryLaTeX:
        '\\therefore \\; $v = \\mathbf{${root.fullDisplayLaTeX}} \\; (\\text{equal / repeated roots})',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: REARRANGE & FACTORISE LHS = RHS (EXAMPLE 2, EX. 3a Q6, Q13–Q20)
  // ===========================================================================

  static QuadraticRevisionResult _solveRearrangeAndFactorise({
    required String lhsRaw,
    required String rhsRaw,
    required String fallbackVar,
  }) {
    final lhs = _parseQuadraticSide(lhsRaw, fallbackVar, 'Left-Hand Side (LHS)');
    final rhs = _parseQuadraticSide(rhsRaw, lhs.detectedVar, 'Right-Hand Side (RHS)');
    final String v = lhs.detectedVar;

    final int netA = lhs.a - rhs.a;
    final int netB = lhs.b - rhs.b;
    final int netC = lhs.c - rhs.c;

    if (netA == 0) {
      throw FormatException(
        'After moving all terms to one side, the $v² terms cancel out (a = 0)! Please enter a quadratic equation.',
      );
    }

    final String lhsTex = formatQuadraticLaTeX(lhs.a, lhs.b, lhs.c, v);
    final String rhsTex = formatQuadraticLaTeX(rhs.a, rhs.b, rhs.c, v);

    // Choose direction that naturally gives a positive leading a > 0 when moving terms
    final bool moveToRhs = netA < 0;
    final int finalA = moveToRhs ? -netA : netA;
    final int finalB = moveToRhs ? -netB : netB;
    final int finalC = moveToRhs ? -netC : netC;
    final String standardTex = '${formatQuadraticLaTeX(finalA, finalB, finalC, v)} = 0';

    final List<String> moveExplain = [];
    if (!moveToRhs) {
      if (rhs.a != 0) moveExplain.add('${formatQuadraticLaTeX(rhs.a, 0, 0, v)} becomes ${formatQuadraticLaTeX(-rhs.a, 0, 0, v)}');
      if (rhs.b != 0) moveExplain.add('${formatLinearLaTeX(rhs.b, 0, v)} becomes ${formatLinearLaTeX(-rhs.b, 0, v)}');
      if (rhs.c != 0) moveExplain.add('${rhs.c} becomes ${-rhs.c}');
    } else {
      if (lhs.a != 0) moveExplain.add('${formatQuadraticLaTeX(lhs.a, 0, 0, v)} becomes ${formatQuadraticLaTeX(-lhs.a, 0, 0, v)}');
      if (lhs.b != 0) moveExplain.add('${formatLinearLaTeX(lhs.b, 0, v)} becomes ${formatLinearLaTeX(-lhs.b, 0, v)}');
      if (lhs.c != 0) moveExplain.add('${lhs.c} becomes ${-lhs.c}');
    }

    final QuadraticRevisionStep rearrangeStep = QuadraticRevisionStep(
      stepNumber: 1,
      ruleUsed: 'Rearrange into Standard Form a$v² + b$v + c = 0 (Make RHS = 0 First!)',
      title: 'Step 1: Collect All Terms to One Side → **\$$standardTex\$**!',
      description:
      '• **Crucial Rule:** Before factorising, one side of the equation MUST equal **0**.\n'
          '• Move every term to the ${moveToRhs ? "side with the larger positive $v² term (RHS → swap sides)" : "Left-Hand Side (LHS)"}, flipping the sign of every term that crosses the **=** sign'
          '${moveExplain.isEmpty ? "." : " (${moveExplain.join(', ')})."}',
      mathLinesLaTeX: [
        '$lhsTex = $rhsTex',
        if (moveToRhs)
          '0 = ${formatQuadraticLaTeX(finalA, finalB, finalC, v)}'
        else
          '${formatQuadraticLaTeX(finalA, finalB, finalC, v)} = 0',
        '\\mathbf{$standardTex}',
      ],
      isRuleRecall: true,
    );

    return _solveStandardQuadratic(
      a: finalA,
      b: finalB,
      c: finalC,
      v: v,
      prefixSteps: [rearrangeStep],
      extraGiven: [
        'Original equation: ${lhsTex.replaceAll('^2', '²')} = ${rhsTex.replaceAll('^2', '²')}',
      ],
      reportToolMode: 3,
    );
  }

  // ===========================================================================
  // MODE 4: ZERO-PRODUCT PRINCIPLE & FACTORISATION METHOD GUIDE
  // ===========================================================================

  static QuadraticRevisionResult _solveZeroProductConceptGuide() {
    const List<String> given = [
      'Fundamental Revision Guide for Section 3.1: Solving Quadratic Equations by Factorisation',
    ];

    const List<QuadraticRevisionStep> steps = [
      QuadraticRevisionStep(
        stepNumber: 1,
        ruleUsed: 'The Zero-Product Principle (Why RHS Must Be 0!)',
        title: '1. If a × b = 0, Then Either a = 0 or b = 0 (or Both = 0)!',
        description:
        '• The ONLY number with this special property is **0**: if two numbers multiply to give **15**, they could be **3 × 5**, **1 × 15**, or **2 × 7.5** — infinitely many possibilities!\n'
            '• But if two expressions multiply to **0**, at least one of them **must** be **0**. That is why we ALWAYS rearrange the equation so that **\$ax^2 + bx + c = 0\$** first!',
        mathLinesLaTeX: [
          'a \\times b = 0 \\iff a = 0 \\quad \\text{or} \\quad b = 0',
          '(x - 4)(x + 9) = 0 \\implies x - 4 = 0 \\; \\text{or} \\; x + 9 = 0 \\implies x = 4 \\; \\text{or} \\; -9',
        ],
        isRuleRecall: true,
      ),
      QuadraticRevisionStep(
        stepNumber: 2,
        ruleUsed: 'Choosing the Fastest Factorisation Method',
        title: '2. Match the Pattern: Common Factor vs. Monic vs. AC-Method!',
        description:
        '• **Pattern A (No constant term, c = 0):** Factor out the common variable **x** (e.g. **\$x^2 + 10x = 0 \\to x(x + 10) = 0\$**). Never divide by **x**!\n'
            '• **Pattern B (a = 1):** Find two numbers that multiply to **c** and add to **b** (e.g. **\$d^2 - 5d + 6 = (d - 2)(d - 3) = 0\$**).\n'
            '• **Pattern C (a ≠ 1):** Use the **AC-Method** — multiply **\$a \\times c\$**, find two numbers whose product is **ac** and sum is **b**, split the middle term **bx**, and factorise in pairs!',
        mathLinesLaTeX: [
          '\\text{Common Factor: } c^2 + 10c = 0 \\implies c(c + 10) = 0 \\implies c = 0 \\text{ or } -10',
          '\\text{AC-Method: } 2x^2 + 13x - 15 = 0 \\implies 2x^2 + 15x - 2x - 15 = 0 \\implies (2x + 15)(x - 1) = 0',
        ],
      ),
      QuadraticRevisionStep(
        stepNumber: 3,
        ruleUsed: 'What If a Quadratic Expression Does Not Factorise?',
        title: '3. Check the Discriminant **\$b^2 - 4ac\$**!',
        description:
        '• A quadratic with integer coefficients factorises neatly over rationals **if and only if** **\$b^2 - 4ac\$** is a **perfect square** (0, 1, 4, 9, 16, 25, …).\n'
            '• If **\$b^2 - 4ac\$** is positive but not a perfect square, the roots are **irrational** — solve it using **Completing the Square** (Subtopic 3) or the **Quadratic Formula** (Subtopic 4)!',
        mathLinesLaTeX: [
          'b^2 - 4ac \\in \\{0, 1, 4, 9, 16, 25, \\dots\\} \\iff \\text{Factorises over rationals!}',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Section 3.1 Guide: } \\text{Zero-Product Principle \\& Quadratic Factorisation}';

    return QuadraticRevisionResult(
      toolMode: 4,
      ruleRecallTitle: '3 Golden Steps to Solve Any Factorisable Quadratic Equation!',
      ruleRecallBody:
      '1️⃣ Rearrange into **\$ax^2 + bx + c = 0\$** (with **\$a > 0\$**).  2️⃣ Factorise the LHS completely.  3️⃣ Set each factor to **0** and solve!',
      givenSummaryItems: given,
      finalAnswersLaTeX: const {
        'Step 1': 'ax^2 + bx + c = 0',
        'Step 2': '(px + q)(rx + s) = 0',
        'Step 3': 'x = -\\frac{q}{p} \\text{ or } -\\frac{s}{r}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, const [
        '\\text{If } a \\times b = 0, \\text{ then either } a = 0 \\text{ or } b = 0 \\; \\checkmark',
      ]),
      steps: steps,
      canvasData: const QuadraticRevisionCanvasData(
        totalSteps: 3,
        visualKind: QuadraticRevisionVisualKind.commonFactorAndConceptBoard,
        coeffA: 1.0,
        coeffB: 5.0,
        coeffC: -36.0,
        variableSymbol: 'x',
        root1Value: 4.0,
        root2Value: -9.0,
        root1Label: '4',
        root2Label: '-9',
        factor1Label: 'x - 4 = 0',
        factor2Label: 'x + 9 = 0',
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Rearrange to } = 0 \\longrightarrow \\text{Factorise LHS} \\longrightarrow \\text{Set Each Bracket to } 0',
        card1Title: 'Rule',
        card1LaTeX: 'A \\times B = 0',
        card2Title: 'Deduction',
        card2LaTeX: 'A = 0 \\text{ or } B = 0',
        card3Title: 'Example',
        card3LaTeX: 'x = 4 \\text{ or } -9',
        bottomSummaryLaTeX:
        '\\text{Zero-Product Principle: } A \\times B = 0 \\iff A = 0 \\text{ or } B = 0',
      ),
    );
  }
}

/// Exact reduced rational number `num / den` (with `den > 0`), supporting
/// improper fraction, textbook mixed-number form (e.g. `-7½`), and decimal display.
class _ExactFrac {
  final int num;
  final int den;

  const _ExactFrac(this.num, this.den);

  factory _ExactFrac.reduced(int n, int d) {
    if (d == 0) return const _ExactFrac(0, 1);
    if (n == 0) return const _ExactFrac(0, 1);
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

  double get asDouble => num / den;

  bool get isInteger => den == 1;

  String get compactLaTeX {
    if (den == 1) return '$num';
    final String sign = num < 0 ? '-' : '';
    return '$sign\\frac{${num.abs()}}{$den}';
  }

  /// Includes textbook mixed-number form when `|num| > den` (e.g. `-15/2 = -7½`).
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

  @override
  bool operator ==(Object other) =>
      other is _ExactFrac && other.num == num && other.den == den;

  @override
  int get hashCode => Object.hash(num, den);
}