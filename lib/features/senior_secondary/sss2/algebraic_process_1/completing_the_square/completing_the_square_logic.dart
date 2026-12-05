import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'completing_the_square_models.dart';

class CompletingSquareLogic {
  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 3.3, Ex. 3c & 3d)
  // ===========================================================================
  static const List<CompletingSquarePreset> examPresets = [
    // Textbook Worked Examples 4–8
    CompletingSquarePreset(
      chipLabel: "Example 4: x² + 6x → Add 9 = (x + 3)²",
      toolMode: 0,
      varName: 'x',
      p1: "6",
    ),
    CompletingSquarePreset(
      chipLabel: "Example 5: d² − 5d → Add 25/4 = (d − 2½)²",
      toolMode: 0,
      varName: 'd',
      p1: "-5",
    ),
    CompletingSquarePreset(
      chipLabel: "Example 6: n² + 1½n → Add 9/16 = (n + ¾)²",
      toolMode: 0,
      varName: 'n',
      p1: "1 1/2",
    ),
    CompletingSquarePreset(
      chipLabel: "Example 7: x² − 8x + 3 = 0 → 4 ± √13",
      toolMode: 1,
      varName: 'x',
      p1: "-8",
      p2: "3",
    ),
    CompletingSquarePreset(
      chipLabel: "Example 8: a² + 3a − 2 = 0 → (−3 ± √17)/2",
      toolMode: 1,
      varName: 'a',
      p1: "3",
      p2: "-2",
    ),
    CompletingSquarePreset(
      chipLabel: "Concept Guide: Why (b/2)² Works & Factorisation Check",
      toolMode: 3,
    ),

    // Exercise 3c Practice Families (Fractions, Mixed Numbers & Two-Variable)
    CompletingSquarePreset(
      chipLabel: "Fraction b: u² − ½u → Add 1/16",
      toolMode: 0,
      varName: 'u',
      p1: "-1/2",
    ),
    CompletingSquarePreset(
      chipLabel: "Fraction b: h² + ⅔h → Add 1/9",
      toolMode: 0,
      varName: 'h',
      p1: "2/3",
    ),
    CompletingSquarePreset(
      chipLabel: "Mixed Number b: k² − 1⅓k → Add 4/9",
      toolMode: 0,
      varName: 'k',
      p1: "-1 1/3",
    ),
    CompletingSquarePreset(
      chipLabel: "Mixed Number b: g² − 4⅔g → Add 49/9",
      toolMode: 0,
      varName: 'g',
      p1: "-4 2/3",
    ),
    CompletingSquarePreset(
      chipLabel: "Two Variables: m² − 8mn → Add 16n²",
      toolMode: 0,
      varName: 'm',
      p1: "-8",
      p2: "n",
    ),
    CompletingSquarePreset(
      chipLabel: "Two Variables: m² + 3mn → Add (9/4)n²",
      toolMode: 0,
      varName: 'm',
      p1: "3",
      p2: "n",
    ),

    // Exercise 3d & Non-Monic Practice Families
    CompletingSquarePreset(
      chipLabel: "Rational Check: x² − 7x + 10 = 0 → 5 or 2",
      toolMode: 1,
      varName: 'x',
      p1: "-7",
      p2: "10",
    ),
    CompletingSquarePreset(
      chipLabel: "Irrational Roots: q² + 10q + 22 = 0 → −5 ± √3",
      toolMode: 1,
      varName: 'q',
      p1: "10",
      p2: "22",
    ),
    CompletingSquarePreset(
      chipLabel: "Repeated Root: t² − 6t + 9 = 0 → 3 (twice)",
      toolMode: 1,
      varName: 't',
      p1: "-6",
      p2: "9",
    ),
    CompletingSquarePreset(
      chipLabel: "Odd Coeff. b: m² − 7m + 11 = 0 → (7 ± √5)/2",
      toolMode: 1,
      varName: 'm',
      p1: "-7",
      p2: "11",
    ),
    CompletingSquarePreset(
      chipLabel: "Non-Monic (a ≠ 1): 2x² + 5x − 3 = 0 → ½ or −3",
      toolMode: 2,
      varName: 'x',
      p1: "2",
      p2: "5",
      p3: "-3",
    ),
    CompletingSquarePreset(
      chipLabel: "Non-Monic Irrational: 3x² − 5x − 7 = 0",
      toolMode: 2,
      varName: 'x',
      p1: "3",
      p2: "-5",
      p3: "-7",
    ),
  ];

  // ===========================================================================
  // FORMATTING, EXACT FRACTION PARSING & FULL-STEP PROTOCOL HELPERS
  // ===========================================================================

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

  static String _cleanVar(String raw, {String fallback = 'x'}) {
    final String s = raw.trim().replaceAll(RegExp(r'[^a-zA-Z]'), '');
    return s.isEmpty ? fallback : s[0];
  }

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

  static int _lcm(int a, int b) => (a ~/ _gcd(a, b)) * b;

  /// Parses an integer, common fraction (`-1/2`, `2/3`), mixed number
  /// (`1 1/2`, `-4 2/3`), or finite decimal (`1.5`) into an exact reduced [_Frac].
  static _ParsedNumber _parseExactNumber(String raw, String fieldName) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll('−', '-')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a value for $fieldName.');
    }

    // 1. Mixed number: e.g. "1 1/2", "-4 2/3"
    final RegExp mixedReg = RegExp(r'^([+-]?\d+)\s+(\d+)\s*/\s*(\d+)$');
    final RegExpMatch? mm = mixedReg.firstMatch(s);
    if (mm != null) {
      final String wholeStr = mm.group(1)!;
      final bool isNeg = wholeStr.startsWith('-');
      final int wholeAbs = int.parse(wholeStr).abs();
      final int numPart = int.parse(mm.group(2)!);
      final int denPart = int.parse(mm.group(3)!);
      if (denPart == 0) {
        throw FormatException('Denominator cannot be 0 in $fieldName.');
      }
      final int improperAbs = wholeAbs * denPart + numPart;
      final int signedNum = isNeg ? -improperAbs : improperAbs;
      final String origTex =
          '${isNeg ? "-" : ""}$wholeAbs\\frac{$numPart}{$denPart}';
      final String convTex =
          '$origTex = ${isNeg ? "-" : ""}\\frac{$wholeAbs \\times $denPart + $numPart}{$denPart} = ${isNeg ? "-" : ""}\\frac{$improperAbs}{$denPart}';
      return _ParsedNumber(
        frac: _Frac.reduced(signedNum, denPart),
        wasMixed: true,
        originalLaTeX: origTex,
        mixedConversionLaTeX: convTex,
      );
    }

    // 2. Simple fraction: e.g. "-1/2", "3/5"
    final RegExp fracReg = RegExp(r'^([+-]?\d+)\s*/\s*([+-]?\d+)$');
    final RegExpMatch? fm = fracReg.firstMatch(s);
    if (fm != null) {
      final int n = int.parse(fm.group(1)!);
      final int d = int.parse(fm.group(2)!);
      if (d == 0) {
        throw FormatException('Denominator cannot be 0 in $fieldName.');
      }
      final _Frac f = _Frac.reduced(n, d);
      return _ParsedNumber(
        frac: f,
        wasMixed: false,
        originalLaTeX: f.improperLaTeX,
      );
    }

    // 3. Whole number
    final int? intVal = int.tryParse(s);
    if (intVal != null) {
      return _ParsedNumber(
        frac: _Frac(intVal, 1),
        wasMixed: false,
        originalLaTeX: '$intVal',
      );
    }

    // 4. Finite decimal: e.g. "1.5", "-0.25"
    final RegExp decReg = RegExp(r'^([+-]?)(\d+)\.(\d+)$');
    final RegExpMatch? dm = decReg.firstMatch(s);
    if (dm != null) {
      final bool isNeg = dm.group(1) == '-';
      final String intPart = dm.group(2)!;
      final String fracPart = dm.group(3)!;
      if (fracPart.length > 6) {
        throw FormatException(
          'Please keep decimals to 6 decimal places or enter a fraction for $fieldName.',
        );
      }
      final int den = math.pow(10, fracPart.length).round();
      final int numAbs = int.parse(intPart) * den + int.parse(fracPart);
      final _Frac f = _Frac.reduced(isNeg ? -numAbs : numAbs, den);
      return _ParsedNumber(
        frac: f,
        wasMixed: false,
        originalLaTeX: s,
        mixedConversionLaTeX: '$s = ${f.improperLaTeX}',
      );
    }

    throw FormatException(
      '"$raw" is not a valid number, fraction (e.g. -1/2), or mixed number (e.g. 1 1/2) for $fieldName.',
    );
  }

  /// Simplifies `√(num / den)` exactly for any non-negative rational `q`.
  static _ExactRoot _simplifyExactSquareRoot(_Frac q) {
    if (q.num == 0) {
      return const _ExactRoot(
        coeff: _Frac(0, 1),
        radicand: 1,
        isRational: true,
        wasSurdSimplified: false,
        wasRationalized: false,
      );
    }

    final int sqrtN = math.sqrt(q.num).round();
    final int sqrtD = math.sqrt(q.den).round();
    if (sqrtN * sqrtN == q.num && sqrtD * sqrtD == q.den) {
      return _ExactRoot(
        coeff: _Frac.reduced(sqrtN, sqrtD),
        radicand: 1,
        isRational: true,
        wasSurdSimplified: false,
        wasRationalized: false,
      );
    }

    final int combined = q.num * q.den;
    int outside = 1;
    int inside = combined;
    for (int f = 2; f * f <= inside; f++) {
      while (inside % (f * f) == 0) {
        outside *= f;
        inside ~/= (f * f);
      }
    }

    final _Frac coeff = _Frac.reduced(outside, q.den);
    return _ExactRoot(
      coeff: coeff,
      radicand: inside,
      isRational: inside == 1,
      wasSurdSimplified: outside > 1 && q.den == 1,
      wasRationalized: q.den > 1,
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±|√)');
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
          case '√':
            out.write('\\sqrt{}');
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±)');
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
  /// line by line so young SS2 students never miss a single step.
  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<CompletingSquareStep> steps,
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

  /// Formats `a*v^2 + b*v + c` cleanly in LaTeX for fractional or integer coefficients.
  static String _formatQuadraticFracLaTeX(_Frac a, _Frac b, _Frac c, String v) {
    final StringBuffer sb = StringBuffer();
    if (a.num != 0) {
      if (a.num == 1 && a.den == 1) {
        sb.write('$v^2');
      } else if (a.num == -1 && a.den == 1) {
        sb.write('-$v^2');
      } else {
        sb.write('${a.improperLaTeX}$v^2');
      }
    }
    if (b.num != 0) {
      final String sign =
      b.num > 0 ? (sb.isEmpty ? '' : ' + ') : (sb.isEmpty ? '-' : ' - ');
      final _Frac absB = b.abs();
      sb.write(
          '$sign${absB.num == 1 && absB.den == 1 ? "" : absB.improperLaTeX}$v');
    }
    if (c.num != 0) {
      final String sign =
      c.num > 0 ? (sb.isEmpty ? '' : ' + ') : (sb.isEmpty ? '-' : ' - ');
      sb.write('$sign${c.abs().improperLaTeX}');
    }
    return sb.isEmpty ? '0' : sb.toString();
  }

  static String _formatBracketWithHalfB(_Frac halfB, String v, {String w = ''}) {
    if (halfB.num == 0) return v;
    final String sign = halfB.num > 0 ? ' + ' : ' - ';
    final _Frac absH = halfB.abs();
    final String coeff =
    (w.isNotEmpty && absH.num == 1 && absH.den == 1) ? '' : absH.improperLaTeX;
    return '$v$sign$coeff$w';
  }

  static String _formatBracketWithMixedHalfB(_Frac halfB, String v,
      {String w = ''}) {
    if (halfB.num == 0) return v;
    final String sign = halfB.num > 0 ? ' + ' : ' - ';
    final _Frac absH = halfB.abs();
    final String coeff = (w.isNotEmpty && absH.num == 1 && absH.den == 1)
        ? ''
        : absH.compactOrMixedLaTeX;
    return '$v$sign$coeff$w';
  }

  static String _buildFractionAddSubWork(_Frac a, _Frac b, bool isAdd) {
    final _Frac res = isAdd ? (a + b) : (a - b);
    final String op = isAdd ? '+' : '-';
    if (a.den == 1 && b.den == 1) {
      return '${a.num} $op ${b.num} = \\mathbf{${res.fullDisplayLaTeX}}';
    }
    if (a.den == b.den) {
      final int topRes = isAdd ? (a.num + b.num) : (a.num - b.num);
      return '${a.improperLaTeX} $op ${b.improperLaTeX} = \\frac{${a.num} $op ${b.num}}{${a.den}} = \\frac{$topRes}{${a.den}} = \\mathbf{${res.fullDisplayLaTeX}}';
    }
    final int lcd = _lcm(a.den, b.den);
    final int aScaled = a.num * (lcd ~/ a.den);
    final int bScaled = b.num * (lcd ~/ b.den);
    final int topRes = isAdd ? (aScaled + bScaled) : (aScaled - bScaled);
    return '${a.improperLaTeX} $op ${b.improperLaTeX} = \\frac{$aScaled $op $bScaled}{$lcd} = \\frac{$topRes}{$lcd} = \\mathbf{${res.fullDisplayLaTeX}}';
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================

  static CompletingSquareResult solve({
    required int toolMode,
    String varNameRaw = 'x',
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
  }) {
    try {
      final String v = _cleanVar(varNameRaw, fallback: 'x');
      switch (toolMode) {
        case 0:
          return _solveMakePerfectSquareExpression(
            bRaw: p1Raw,
            secondVarRaw: p2Raw,
            v: v,
          );
        case 1:
          return _solveQuadraticByCompletingSquare(
            aParsed: const _ParsedNumber(
                frac: _Frac(1, 1), wasMixed: false, originalLaTeX: '1'),
            bParsed: _parseExactNumber(p1Raw, 'Coefficient of $v (b)'),
            cParsed: _parseExactNumber(p2Raw, 'Constant term (c)'),
            v: v,
            reportToolMode: 1,
          );
        case 2:
          return _solveQuadraticByCompletingSquare(
            aParsed: _parseExactNumber(p1Raw, 'Coefficient of $v² (a)'),
            bParsed: _parseExactNumber(p2Raw, 'Coefficient of $v (b)'),
            cParsed: _parseExactNumber(p3Raw, 'Constant term (c)'),
            v: v,
            reportToolMode: 2,
          );
        case 3:
          return _solveConceptGuide();
        default:
          return CompletingSquareResult.error(
            toolMode: toolMode,
            message: 'Unknown Completing the Square tool mode.',
          );
      }
    } catch (e) {
      return CompletingSquareResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: MAKE A PERFECT SQUARE EXPRESSION (EXAMPLES 4–6 & EXERCISE 3c Q1–24)
  // ===========================================================================

  static CompletingSquareResult _solveMakePerfectSquareExpression({
    required String bRaw,
    required String secondVarRaw,
    required String v,
  }) {
    final _ParsedNumber bParsed = _parseExactNumber(bRaw, 'Coefficient of $v (b)');
    final _Frac b = bParsed.frac;
    if (b.num == 0) {
      throw FormatException(
        'The middle coefficient b cannot be 0 — $v² is already a perfect square ($v)²!',
      );
    }

    final String wClean = secondVarRaw.trim().replaceAll(RegExp(r'[^a-zA-Z]'), '');
    final String w = wClean.isEmpty ? '' : wClean[0];
    if (w.isNotEmpty && w == v) {
      throw FormatException(
        'The optional second variable must be different from "$v" (e.g. n for m² − 8mn, or leave blank).',
      );
    }

    final String bSign = b.num > 0 ? ' + ' : ' - ';
    final String bAbsOrig = bParsed.originalLaTeX.startsWith('-')
        ? bParsed.originalLaTeX.substring(1)
        : bParsed.originalLaTeX;
    final String bDisplayOrig = (b.abs().num == 1 && b.abs().den == 1)
        ? ''
        : bAbsOrig;
    final String origExprTex = '$v^2$bSign$bDisplayOrig$v$w';

    final _Frac halfB = b / const _Frac(2, 1);
    final _Frac termToAdd = halfB * halfB; // Always strictly positive!
    final String wSq = w.isEmpty ? '' : '$w^2';
    final String termToAddTex =
    (w.isNotEmpty && termToAdd.num == 1 && termToAdd.den == 1)
        ? wSq
        : '${termToAdd.improperLaTeX}$wSq';

    final String bracketImpTex = _formatBracketWithHalfB(halfB, v, w: w);
    final String bracketMixedTex = _formatBracketWithMixedHalfB(halfB, v, w: w);
    final bool hasDistinctMixed = bracketImpTex != bracketMixedTex;

    final List<String> given = [
      'Expression to complete: $v² ${b.num > 0 ? "+" : "−"} ${b.abs().num == 1 && b.abs().den == 1 ? "" : b.abs().plainLabel}$v$w',
      'Coefficient of $v: ${b.plainLabel}$w',
      'Goal: Find the term k to add so that the expression becomes a perfect square (v ± a)²',
    ];

    final List<CompletingSquareStep> steps = [];
    int stepNum = 1;

    // Step 1: Identify coefficient of v (and convert mixed number if entered)
    final List<String> step1Lines = [
      '\\text{Expression: } $origExprTex',
      if (bParsed.mixedConversionLaTeX != null) bParsed.mixedConversionLaTeX!,
      '\\text{Coefficient of } $v = \\mathbf{${b.improperLaTeX}$w}',
    ];

    steps.add(CompletingSquareStep(
      stepNumber: stepNum++,
      ruleUsed: 'Identify the Coefficient of $v\$ (Including Its + or − Sign!)',
      title: 'Step 1: Read the Coefficient of **\$$v\$** = **\$${b.improperLaTeX}$w\$**!',
      description:
      '• First check that the coefficient of **\$$v^2\$** is **1** (it is!).\n'
          '• ${bParsed.mixedConversionLaTeX != null ? "Convert the mixed number into an improper fraction first, then read" : "Read"} the exact coefficient of **\$$v\$** together with its sign: **\$${b.improperLaTeX}$w\$**.',
      mathLinesLaTeX: step1Lines,
      isRuleRecall: true,
    ));

    // Step 2: Take HALF of the coefficient of v
    final int halfStepIdx = stepNum;
    steps.add(CompletingSquareStep(
      stepNumber: stepNum++,
      ruleUsed: 'Rule: Take Half of the Coefficient of $v\$ (Multiply by ½)',
      title: 'Step 2: Halve **\$${b.improperLaTeX}$w\$** → **\$${halfB.improperLaTeX}$w\$**!',
      description:
      '• To match **\$($v + a)^2 = $v^2 + 2a$v + a^2\$**, we need **\$2a = ${b.improperLaTeX}$w\$**, which means **\$a\$** is **half** of the coefficient of **\$$v\$**.\n'
          '• Remember this value **\$${halfB.improperLaTeX}$w\$** — it goes straight inside the final squared bracket!',
      mathLinesLaTeX: [
        '\\frac{1}{2} \\times \\left(${b.improperLaTeX}$w\\right) = \\mathbf{${halfB.improperLaTeX}$w}',
        if (halfB.improperLaTeX != halfB.compactOrMixedLaTeX)
          '\\text{In mixed-number form: } ${halfB.improperLaTeX}$w = ${halfB.compactOrMixedLaTeX}$w',
      ],
    ));

    // Step 3: Square the half-coefficient to find the missing term to add
    final int cornerStepIdx = stepNum;
    final String halfBSqExpand = halfB.den == 1
        ? '\\left(${halfB.num}$w\\right)^2 = (${halfB.num}) \\times (${halfB.num})$wSq = \\mathbf{+$termToAddTex}'
        : '\\left(${halfB.improperLaTeX}$w\\right)^2 = \\frac{(${halfB.num})^2}{(${halfB.den})^2}$wSq = \\mathbf{+$termToAddTex}';

    steps.add(CompletingSquareStep(
      stepNumber: stepNum++,
      ruleUsed: 'Square Half of the Coefficient of $v\$ (Always Positive!)',
      title: 'Step 3: Square **\$${halfB.improperLaTeX}$w\$** → Term to Add = **\$+$termToAddTex\$**!',
      description:
      '• Square the half-coefficient from Step 2. Notice that squaring either a positive OR a negative number ALWAYS produces a **positive (+)** term to add:',
      mathLinesLaTeX: [
        halfBSqExpand,
        '\\therefore \\; \\mathbf{$termToAddTex} \\text{ must be added to } $origExprTex.',
      ],
    ));

    // Step 4: Write the Perfect Square Trinomial & Factorise into (v ± halfB)²
    final int factorStepIdx = stepNum;
    final String trinomialTex = '$origExprTex + $termToAddTex';
    steps.add(CompletingSquareStep(
      stepNumber: stepNum++,
      ruleUsed: 'Factorise into Square of a Bracketed Expression & Check by Expanding',
      title: 'Step 4: Factorise → **\$($bracketImpTex)^2\$**${hasDistinctMixed ? " = **\$($bracketMixedTex)^2\$**" : ""} ✓!',
      description:
      '• Add **\$$termToAddTex\$** to the original expression and write the result as the square of a bracket using the exact half-coefficient **\$${halfB.improperLaTeX}$w\$** from Step 2.\n'
          '• **Verification Check:** Expanding **\$($bracketImpTex)^2\$** reproduces **\$$trinomialTex\$** exactly!',
      mathLinesLaTeX: [
        '$trinomialTex = \\mathbf{($bracketImpTex)^2}',
        if (hasDistinctMixed)
          '\\text{Mixed-number form: } ($bracketImpTex)^2 = \\mathbf{($bracketMixedTex)^2}',
        '\\text{Check: } ($bracketImpTex)($bracketImpTex) = $v^2 + 2\\left(${halfB.improperLaTeX}$w\\right)$v + $termToAddTex = $trinomialTex \\; \\checkmark',
      ],
    ));

    final String finalFactorDisplay = hasDistinctMixed
        ? '($bracketImpTex)^2 = ($bracketMixedTex)^2'
        : '($bracketImpTex)^2';

    final String hTex =
        '\\textbf{Complete the Square: } $origExprTex + \\mathbf{$termToAddTex} = \\mathbf{($bracketImpTex)^2}';

    return CompletingSquareResult(
      toolMode: 0,
      ruleRecallTitle: 'Golden Rule: Add the Square of Half the Coefficient of $v\$!',
      ruleRecallBody:
      'To turn **\$$v^2 + b$v\$** into a perfect square: **1️⃣ Halve b** to get **\$\\frac{b}{2}\$**, **2️⃣ Square it** to get **\$+\\left(\\frac{b}{2}\\right)^2\$**, and **3️⃣ Factorise** directly into **\$\\left($v + \\frac{b}{2}\\right)^2\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Half of Coeff. of $v\$': '${halfB.improperLaTeX}$w',
        'Term to Add': '\\mathbf{+$termToAddTex}',
        'Perfect Square Form': '\\mathbf{$finalFactorDisplay}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\text{Add } \\mathbf{$termToAddTex} \\implies $trinomialTex = \\mathbf{$finalFactorDisplay}',
      ]),
      steps: steps,
      canvasData: CompletingSquareCanvasData(
        totalSteps: steps.length,
        visualKind: CompletingSquareVisualKind.geometricSquareTileBoard,
        variableSymbol: v,
        secondVarSymbol: w,
        mainSquareLabel: '$v²',
        stripLabel:
        '${halfB.num > 0 ? "+" : "−"}${halfB.abs().plainLabel}$v$w',
        cornerTileLabel: '+${termToAdd.plainLabel}$wSq',
        sideVarLabel: v,
        sideHalfBLabel:
        '${halfB.num > 0 ? "+" : "−"}${halfB.abs().plainLabel}$w',
        completedBracketLabel:
        '($v ${halfB.num > 0 ? "+" : "−"} ${halfB.abs().plainLabel}$w)²',
        isNegativeB: b.num < 0,
        isEquationMode: false,
        halfBHighlightSteps: [halfStepIdx],
        cornerTileHighlightSteps: [cornerStepIdx],
        factoriseHighlightSteps: [factorStepIdx],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Half of } ${b.improperLaTeX}$w = ${halfB.improperLaTeX}$w \\implies \\text{Add } \\left(${halfB.improperLaTeX}$w\\right)^2 = \\mathbf{$termToAddTex}',
        card1Title: 'Half Coeff.',
        card1LaTeX: '${halfB.improperLaTeX}$w',
        card2Title: 'Term to Add',
        card2LaTeX: '\\mathbf{+$termToAddTex}',
        card3Title: 'Perfect Square',
        card3LaTeX: '\\mathbf{($bracketImpTex)^2}',
        bottomSummaryLaTeX:
        '$origExprTex + \\mathbf{$termToAddTex} = \\mathbf{$finalFactorDisplay}',
      ),
    );
  }

  // ===========================================================================
  // MODES 1 & 2: SOLVE QUADRATIC EQUATION BY COMPLETING THE SQUARE (EX. 7 & 8)
  // ===========================================================================

  static CompletingSquareResult _solveQuadraticByCompletingSquare({
    required _ParsedNumber aParsed,
    required _ParsedNumber bParsed,
    required _ParsedNumber cParsed,
    required String v,
    required int reportToolMode,
  }) {
    final _Frac a = aParsed.frac;
    final _Frac bOrig = bParsed.frac;
    final _Frac cOrig = cParsed.frac;

    if (a.num == 0) {
      throw FormatException(
        'The coefficient of $v² (a) cannot be 0 in a quadratic equation!',
      );
    }

    final String origEqTex =
        '${_formatQuadraticFracLaTeX(a, bOrig, cOrig, v)} = 0';

    final List<String> given = [
      'Quadratic equation: ${origEqTex.replaceAll('^2', '²')}',
      'Coefficients: a = ${a.plainLabel}, b = ${bOrig.plainLabel}, c = ${cOrig.plainLabel}',
      'Method: Completing the Square (Section 3.3)',
    ];

    final List<CompletingSquareStep> steps = [];
    int stepNum = 1;

    // Step 1 (for Non-Monic a ≠ 1): Divide every term through by a so coeff of v² is +1
    _Frac b = bOrig;
    _Frac c = cOrig;
    if (!(a.num == 1 && a.den == 1)) {
      b = bOrig / a;
      c = cOrig / a;
      final String monicEqTex =
          '${_formatQuadraticFracLaTeX(const _Frac(1, 1), b, c, v)} = 0';

      steps.add(CompletingSquareStep(
        stepNumber: stepNum++,
        ruleUsed: 'Make the Coefficient of $v² Equal to +1 (Divide Through by a = ${a.plainLabel})',
        title: 'Step ${stepNum - 1}: Divide Every Term by **\$${a.improperLaTeX}\$** → **\$$monicEqTex\$**!',
        description:
        '• Completing the square requires the coefficient of **\$$v^2\$** to be **+1**.\n'
            '• Divide every single term on both sides of the equation by **\$${a.improperLaTeX}\$**:',
        mathLinesLaTeX: [
          origEqTex,
          '\\frac{${a.improperLaTeX}$v^2}{${a.improperLaTeX}} + \\frac{${bOrig.improperLaTeX}$v}{${a.improperLaTeX}} + \\frac{${cOrig.improperLaTeX}}{${a.improperLaTeX}} = \\frac{0}{${a.improperLaTeX}}',
          '\\mathbf{$monicEqTex}',
        ],
        isRuleRecall: true,
      ));
    }

    // Step 2: Move constant term c to the Right-Hand Side (RHS)
    final _Frac negC = -c;
    final String lhsNoConstTex =
    _formatQuadraticFracLaTeX(const _Frac(1, 1), b, const _Frac(0, 1), v);
    if (c.num != 0) {
      final String moveDesc = c.num > 0
          ? 'Subtract ${c.improperLaTeX} from both sides'
          : 'Add ${c.abs().improperLaTeX} to both sides';
      steps.add(CompletingSquareStep(
        stepNumber: stepNum++,
        ruleUsed: 'Rearrange: Move Constant Term to the Right-Hand Side',
        title: 'Step ${stepNum - 1}: Move Constant **\$${c.improperLaTeX}\$** to RHS → **\$$lhsNoConstTex = ${negC.improperLaTeX}\$**!',
        description:
        '• Separate the **\$$v^2\$** and **\$$v\$** terms on the Left-Hand Side (LHS) by moving the constant term to the Right-Hand Side (RHS):',
        mathLinesLaTeX: [
          '${_formatQuadraticFracLaTeX(const _Frac(1, 1), b, c, v)} = 0',
          '\\mathbf{$lhsNoConstTex = ${negC.improperLaTeX}} \\quad (\\text{$moveDesc})',
        ],
        isRuleRecall: steps.isEmpty,
      ));
    }

    // Step 3: Compute Half of b & Square It: (b/2)²
    final _Frac halfB = b / const _Frac(2, 1);
    final _Frac addTerm = halfB * halfB;
    final int halfStepIdx = stepNum;

    steps.add(CompletingSquareStep(
      stepNumber: stepNum++,
      ruleUsed: 'Find the Completing Term: Square of Half the Coefficient of $v\$',
      title: 'Step ${stepNum - 1}: Halve **\$${b.improperLaTeX}\$** (**\$${halfB.improperLaTeX}\$**) and Square It (**\$+${addTerm.improperLaTeX}\$**)!',
      description:
      '• The coefficient of **\$$v\$** is **\$${b.improperLaTeX}\$**.\n'
          '• Half of **\$${b.improperLaTeX}\$** is **\$${halfB.improperLaTeX}\$**, and its square is **\$\\left(${halfB.improperLaTeX}\\right)^2 = +${addTerm.improperLaTeX}\$**.',
      mathLinesLaTeX: [
        '\\text{Coefficient of } $v = ${b.improperLaTeX}',
        '\\text{Half of coefficient} = \\frac{1}{2} \\times \\left(${b.improperLaTeX}\\right) = \\mathbf{${halfB.improperLaTeX}}',
        '\\text{Square to add to BOTH sides} = \\left(${halfB.improperLaTeX}\\right)^2 = \\mathbf{${addTerm.improperLaTeX}}',
      ],
      isRuleRecall: steps.isEmpty,
    ));

    // Step 4: Add (b/2)² to BOTH Sides & Simplify RHS Over Common Denominator
    final _Frac rhsCombined = negC + addTerm;
    final int cornerStepIdx = stepNum;
    final String rhsWorkTex = _buildFractionAddSubWork(negC, addTerm, true);
    final String bracketImpTex = _formatBracketWithHalfB(halfB, v);

    steps.add(CompletingSquareStep(
      stepNumber: stepNum++,
      ruleUsed: 'Add (${halfB.plainLabel})² = ${addTerm.plainLabel} to BOTH Sides & Factorise LHS',
      title: 'Step ${stepNum - 1}: Add **\$${addTerm.improperLaTeX}\$** to Both Sides → **\$($bracketImpTex)^2 = ${rhsCombined.improperLaTeX}\$**!',
      description:
      '• To keep the equation balanced, add **\$${addTerm.improperLaTeX}\$** to **BOTH** the Left-Hand Side and the Right-Hand Side.\n'
          '• The LHS is now guaranteed to be the exact perfect square **\$($bracketImpTex)^2\$**!',
      mathLinesLaTeX: [
        '$lhsNoConstTex + ${addTerm.improperLaTeX} = ${negC.improperLaTeX} + ${addTerm.improperLaTeX}',
        '\\text{Simplify RHS: } $rhsWorkTex',
        '\\mathbf{($bracketImpTex)^2 = ${rhsCombined.improperLaTeX}}',
      ],
    ));

    // -------------------------------------------------------------------------
    // HANDLE NEGATIVE RHS (NO REAL ROOTS) PEDAGOGICALLY
    // -------------------------------------------------------------------------
    if (rhsCombined.num < 0) {
      final int noRootIdx = stepNum;
      steps.add(CompletingSquareStep(
        stepNumber: stepNum++,
        ruleUsed: 'Real Square Guardrail: A Real Square Cannot Be Negative!',
        title: 'Step ${stepNum - 1}: RHS Is Negative (**\$${rhsCombined.improperLaTeX} < 0\$**) → **No Real Roots**!',
        description:
        '• For every real number **\$$v\$**, the square **\$($bracketImpTex)^2\$** is always **greater than or equal to 0**.\n'
            '• Because the Right-Hand Side is **\$${rhsCombined.improperLaTeX} < 0\$**, no real number **\$$v\$** can satisfy this equation!',
        mathLinesLaTeX: [
          '($bracketImpTex)^2 = ${rhsCombined.improperLaTeX} < 0',
          '\\therefore \\; \\mathbf{\\text{No real roots exist (Discriminant } b^2 - 4ac < 0\\text{).}}',
        ],
      ));

      final String hTex =
          '\\textbf{Completing the Square: } $origEqTex \\implies ($bracketImpTex)^2 = ${rhsCombined.improperLaTeX} < 0 \\; (\\text{No Real Roots})';

      return CompletingSquareResult(
        toolMode: reportToolMode,
        ruleRecallTitle: 'No Real Roots: Completed Square Equals a Negative Number!',
        ruleRecallBody:
        'After completing the square, we reached **\$($bracketImpTex)^2 = ${rhsCombined.improperLaTeX}\$**. Since no real number squared can be negative, this equation has **no real roots**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Completed Square Form': '($bracketImpTex)^2 = ${rhsCombined.improperLaTeX}',
          'Conclusion': '\\mathbf{\\text{No Real Roots}}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; \\mathbf{\\text{No real roots exist.}}',
        ]),
        steps: steps,
        canvasData: CompletingSquareCanvasData(
          totalSteps: steps.length,
          visualKind: CompletingSquareVisualKind.tileAndEquationBalanceBoard,
          variableSymbol: v,
          mainSquareLabel: '$v²',
          stripLabel:
          '${halfB.num >= 0 ? "+" : "−"}${halfB.abs().plainLabel}$v',
          cornerTileLabel: '+${addTerm.plainLabel}',
          sideVarLabel: v,
          sideHalfBLabel:
          '${halfB.num >= 0 ? "+" : "−"}${halfB.abs().plainLabel}',
          completedBracketLabel: '($v ${halfB.num >= 0 ? "+" : "−"} ${halfB.abs().plainLabel})²',
          isNegativeB: b.num < 0,
          isEquationMode: true,
          hasRealRoots: false,
          lhsCompletedLabel: '($v ${halfB.num >= 0 ? "+" : "−"} ${halfB.abs().plainLabel})²',
          rhsValueLabel: '${rhsCombined.plainLabel} (< 0)',
          root1Label: 'No Real Roots',
          root2Label: 'Square ≥ 0 Always',
          halfBHighlightSteps: [halfStepIdx],
          cornerTileHighlightSteps: [cornerStepIdx],
          rootSolveHighlightSteps: [noRootIdx],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '($bracketImpTex)^2 = ${rhsCombined.improperLaTeX} < 0 \\implies \\text{No Real Roots}',
          card1Title: 'Term Added',
          card1LaTeX: '+${addTerm.improperLaTeX}',
          card2Title: 'Completed Square',
          card2LaTeX: '($bracketImpTex)^2 = ${rhsCombined.improperLaTeX}',
          card3Title: 'Real Roots',
          card3LaTeX: '\\text{None}',
          bottomSummaryLaTeX:
          '($bracketImpTex)^2 = ${rhsCombined.improperLaTeX} < 0 \\implies \\mathbf{\\text{No Real Roots}}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // STEP 5: TAKE SQUARE ROOT OF BOTH SIDES (±√RHS) & ISOLATE v
    // -------------------------------------------------------------------------
    final _ExactRoot rootRhs = _simplifyExactSquareRoot(rhsCombined);
    final _Frac negHalfB = -halfB;
    final double centerVal = negHalfB.asDouble;
    final double jumpVal = rootRhs.asDouble;
    final double rootPlusVal = centerVal + jumpVal;
    final double rootMinusVal = centerVal - jumpVal;

    final int sqrtStepIdx = stepNum;
    final List<String> sqrtLines = [];
    if (rhsCombined.num == 0) {
      sqrtLines.add('($bracketImpTex)^2 = 0');
      sqrtLines.add('$bracketImpTex = \\pm\\sqrt{0} = 0');
      sqrtLines.add(
          '\\therefore \\; $v = \\mathbf{${negHalfB.fullDisplayLaTeX}} \\; (\\text{repeated root})');
    } else if (rootRhs.isRational) {
      sqrtLines.add('($bracketImpTex)^2 = ${rhsCombined.improperLaTeX}');
      if (rhsCombined.den == 1) {
        sqrtLines.add(
            '$bracketImpTex = \\pm\\sqrt{${rhsCombined.num}} = \\mathbf{\\pm ${rootRhs.coeff.improperLaTeX}}');
      } else {
        sqrtLines.add(
            '$bracketImpTex = \\pm\\sqrt{\\frac{${rhsCombined.num}}{${rhsCombined.den}}} = \\pm\\frac{\\sqrt{${rhsCombined.num}}}{\\sqrt{${rhsCombined.den}}} = \\mathbf{\\pm ${rootRhs.coeff.improperLaTeX}}');
      }
      if (halfB.num != 0) {
        sqrtLines.add(
            '$v = ${negHalfB.improperLaTeX} \\pm ${rootRhs.coeff.improperLaTeX}');
      }
    } else {
      sqrtLines.add('($bracketImpTex)^2 = ${rhsCombined.improperLaTeX}');
      sqrtLines.add('$bracketImpTex = \\pm\\sqrt{${rhsCombined.improperLaTeX}}');
      if (rhsCombined.den > 1) {
        final int sqrtDen = math.sqrt(rhsCombined.den).round();
        if (sqrtDen * sqrtDen == rhsCombined.den) {
          sqrtLines.add(
              '$bracketImpTex = \\pm\\frac{\\sqrt{${rhsCombined.num}}}{\\sqrt{${rhsCombined.den}}} = \\mathbf{\\pm ${rootRhs.latex}}');
        } else {
          sqrtLines.add(
              '\\text{Rationalise: } \\pm\\sqrt{\\frac{${rhsCombined.num}}{${rhsCombined.den}}} = \\mathbf{\\pm ${rootRhs.latex}}');
        }
      } else if (rootRhs.wasSurdSimplified) {
        sqrtLines.add(
            '\\text{Simplify surd: } \\pm\\sqrt{${rhsCombined.num}} = \\mathbf{\\pm ${rootRhs.latex}}');
      }
      if (halfB.num != 0) {
        sqrtLines.add('$v = ${negHalfB.improperLaTeX} \\pm ${rootRhs.latex}');
      }
    }

    steps.add(CompletingSquareStep(
      stepNumber: stepNum++,
      ruleUsed: 'Square-Root Property: Take ±√ of Both Sides & Isolate $v\$',
      title: rhsCombined.num == 0
          ? 'Step ${stepNum - 1}: Take Square Root → Repeated Root **\$$v = ${negHalfB.improperLaTeX}\$** ✓!'
          : 'Step ${stepNum - 1}: Take **\$\\pm\\sqrt{${rhsCombined.improperLaTeX}}\$** of Both Sides and Move **\$${halfB.improperLaTeX}\$**!',
      description: rhsCombined.num == 0
          ? '• Because the RHS is **0**, the equation has one repeated root **\$$v = ${negHalfB.fullDisplayLaTeX}\$**.'
          : '• Take the square root of both sides (always write **\$\\pm\$**!), simplify the square root, and move **\$${halfB.improperLaTeX}\$** across **=** (flipping its sign to **\$${negHalfB.improperLaTeX}\$**):',
      mathLinesLaTeX: sqrtLines,
    ));

    // Step 6: Evaluate Final Exact Roots (+ Decimal Approximations if Irrational)
    final int finalRootStepIdx = stepNum;
    String combinedRootsTex;
    String root1Plain;
    String root2Plain;
    final Map<String, String> answers = {
      'Completed Square Form': '($bracketImpTex)^2 = ${rhsCombined.improperLaTeX}',
    };

    if (rhsCombined.num == 0) {
      combinedRootsTex = '${negHalfB.fullDisplayLaTeX} \\; (\\text{twice})';
      root1Plain = negHalfB.plainLabel;
      root2Plain = negHalfB.plainLabel;
      answers['Root Type'] = '\\text{Rational (Repeated)}';
      answers['Repeated Root ($v₁ = v₂)'] = '\\mathbf{${negHalfB.fullDisplayLaTeX}}';
    } else if (rootRhs.isRational) {
      final _Frac rPlus = negHalfB + rootRhs.coeff;
      final _Frac rMinus = negHalfB - rootRhs.coeff;
      final String addBranch =
      _buildFractionAddSubWork(negHalfB, rootRhs.coeff, true);
      final String subBranch =
      _buildFractionAddSubWork(negHalfB, rootRhs.coeff, false);

      steps.add(CompletingSquareStep(
        stepNumber: stepNum++,
        ruleUsed: 'Evaluate Both Rational Branches (+ and −)',
        title: 'Step ${stepNum - 1}: Exact Rational Roots → **\$$v = ${rPlus.compactOrMixedLaTeX}\$** or **\$$v = ${rMinus.compactOrMixedLaTeX}\$** ✓!',
        description:
        '• Because **\$${rhsCombined.improperLaTeX}\$** is a perfect square, both roots are exact rational numbers (meaning this equation could also have been solved by factorisation!):',
        mathLinesLaTeX: [
          '\\text{Branch 1 (+): } $v = $addBranch',
          '\\text{Branch 2 (-): } $v = $subBranch',
          '\\therefore \\; $v = \\mathbf{${rPlus.fullDisplayLaTeX}} \\quad \\text{or} \\quad $v = \\mathbf{${rMinus.fullDisplayLaTeX}}',
        ],
      ));

      combinedRootsTex =
      '${rPlus.compactOrMixedLaTeX} \\text{ or } ${rMinus.compactOrMixedLaTeX}';
      root1Plain = rPlus.plainLabel;
      root2Plain = rMinus.plainLabel;
      answers['Root Type'] = '\\text{Exact Rational Roots}';
      answers['Root 1 (+ Branch)'] = '\\mathbf{${rPlus.fullDisplayLaTeX}}';
      answers['Root 2 (− Branch)'] = '\\mathbf{${rMinus.fullDisplayLaTeX}}';
    } else {
      // Exact Irrational Surd Form (combining over common denominator just like Example 8!)
      final String exactSurdTex = _formatCombinedSurdRoot(negHalfB, rootRhs);
      final String plusExact =
      _formatSingleSurdRoot(negHalfB, rootRhs, isPlus: true);
      final String minusExact =
      _formatSingleSurdRoot(negHalfB, rootRhs, isPlus: false);

      steps.add(CompletingSquareStep(
        stepNumber: stepNum++,
        ruleUsed: 'Combine Over Common Denominator (Examples 7 & 8 Form) & 2 d.p. Check',
        title: 'Step ${stepNum - 1}: Final Exact Roots **\$$v = $exactSurdTex\$** (≈ **${fmtDouble(rootPlusVal)}** or **${fmtDouble(rootMinusVal)}**) ✓!',
        description:
        '• **Textbook Exact Form:** Leave irrational answers in exact surd form **\$$v = $exactSurdTex\$**.\n'
            '• **Decimal Approximation (to 2 d.p.):** Using **\$${rootRhs.latex} \\approx ${fmtDouble(jumpVal)}\$**:',
        mathLinesLaTeX: [
          '\\text{Exact Irrational Roots: } $v = \\mathbf{$exactSurdTex}',
          '\\text{Approx. (+): } $v = $plusExact \\approx ${fmtDouble(centerVal)} + ${fmtDouble(jumpVal)} = \\mathbf{${fmtDouble(rootPlusVal)}}',
          '\\text{Approx. (-): } $v = $minusExact \\approx ${fmtDouble(centerVal)} - ${fmtDouble(jumpVal)} = \\mathbf{${fmtDouble(rootMinusVal)}}',
        ],
      ));

      combinedRootsTex = exactSurdTex;
      root1Plain = '≈ ${fmtDouble(rootPlusVal)}';
      root2Plain = '≈ ${fmtDouble(rootMinusVal)}';
      answers['Root Type'] = '\\text{Irrational Surd Roots}';
      answers['Exact Form (Textbook)'] = '\\mathbf{$v = $exactSurdTex}';
      answers['Decimal Approx. (2 d.p.)'] =
      '\\mathbf{${fmtDouble(rootPlusVal)}} \\text{ or } \\mathbf{${fmtDouble(rootMinusVal)}}';
    }

    final String hTex =
        '\\textbf{Completing the Square: } $origEqTex \\implies $v = \\mathbf{$combinedRootsTex}';

    return CompletingSquareResult(
      toolMode: reportToolMode,
      ruleRecallTitle: '4-Step Completing-the-Square Pipeline (Works on EVERY Quadratic!)',
      ruleRecallBody:
      '1️⃣ Ensure **\$a = 1\$** (divide by **\$a\$** if needed).  2️⃣ Move **\$c\$** to RHS.  3️⃣ Add **\$\\left(\\frac{b}{2}\\right)^2\$** to **BOTH** sides.  4️⃣ Write **\$\\left($v + \\frac{b}{2}\\right)^2 = \\text{RHS}\$** and take **\$\\pm\\sqrt{\\text{RHS}}\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        rootRhs.isRational
            ? '\\therefore \\; $v = \\mathbf{$combinedRootsTex}'
            : '\\therefore \\; $v = \\mathbf{$combinedRootsTex} \\quad (\\approx \\mathbf{${fmtDouble(rootPlusVal)}} \\text{ or } \\mathbf{${fmtDouble(rootMinusVal)}})',
      ]),
      steps: steps,
      canvasData: CompletingSquareCanvasData(
        totalSteps: steps.length,
        visualKind: CompletingSquareVisualKind.tileAndEquationBalanceBoard,
        variableSymbol: v,
        mainSquareLabel: '$v²',
        stripLabel:
        '${halfB.num >= 0 ? "+" : "−"}${halfB.abs().plainLabel}$v',
        cornerTileLabel: '+${addTerm.plainLabel}',
        sideVarLabel: v,
        sideHalfBLabel:
        '${halfB.num >= 0 ? "+" : "−"}${halfB.abs().plainLabel}',
        completedBracketLabel:
        '($v ${halfB.num >= 0 ? "+" : "−"} ${halfB.abs().plainLabel})²',
        isNegativeB: b.num < 0,
        isEquationMode: true,
        hasRealRoots: true,
        lhsCompletedLabel:
        '($v ${halfB.num >= 0 ? "+" : "−"} ${halfB.abs().plainLabel})²',
        rhsValueLabel: rhsCombined.plainLabel,
        root1Label: root1Plain,
        root2Label: root2Plain,
        isRepeatedRoot: rhsCombined.num == 0,
        halfBHighlightSteps: [halfStepIdx],
        cornerTileHighlightSteps: [cornerStepIdx],
        factoriseHighlightSteps: [cornerStepIdx],
        rootSolveHighlightSteps: [sqrtStepIdx, finalRootStepIdx],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '($bracketImpTex)^2 = ${rhsCombined.improperLaTeX} \\implies $v = \\mathbf{$combinedRootsTex}',
        card1Title: 'Added to Both Sides',
        card1LaTeX: '+${addTerm.improperLaTeX}',
        card2Title: 'Completed Square',
        card2LaTeX: '($bracketImpTex)^2 = ${rhsCombined.improperLaTeX}',
        card3Title: 'Roots',
        card3LaTeX: '\\mathbf{$combinedRootsTex}',
        bottomSummaryLaTeX: rootRhs.isRational
            ? '\\therefore \\; $v = \\mathbf{$combinedRootsTex}'
            : '\\therefore \\; $v = \\mathbf{$combinedRootsTex} \\; (\\approx ${fmtDouble(rootPlusVal)} \\text{ or } ${fmtDouble(rootMinusVal)})',
      ),
    );
  }

  static String _formatCombinedSurdRoot(_Frac center, _ExactRoot root) {
    if (center.num == 0) return '\\pm ${root.latex}';
    if (center.den == root.coeff.den && center.den > 1) {
      final String surdTop = root.coeff.num == 1
          ? '\\sqrt{${root.radicand}}'
          : '${root.coeff.num}\\sqrt{${root.radicand}}';
      return '\\frac{${center.num} \\pm $surdTop}{${center.den}}';
    }
    return '${center.improperLaTeX} \\pm ${root.latex}';
  }

  static String _formatSingleSurdRoot(_Frac center, _ExactRoot root,
      {required bool isPlus}) {
    final String op = isPlus ? '+' : '-';
    if (center.num == 0) return isPlus ? root.latex : '-${root.latex}';
    if (center.den == root.coeff.den && center.den > 1) {
      final String surdTop = root.coeff.num == 1
          ? '\\sqrt{${root.radicand}}'
          : '${root.coeff.num}\\sqrt{${root.radicand}}';
      return '\\frac{${center.num} $op $surdTop}{${center.den}}';
    }
    return '${center.improperLaTeX} $op ${root.latex}';
  }

  // ===========================================================================
  // MODE 3: CONCEPT GUIDE (EXAMPLE 4 DERIVATION & FACTORISATION COMPARISON)
  // ===========================================================================

  static CompletingSquareResult _solveConceptGuide() {
    const List<String> given = [
      'Conceptual & Comparison Guide for Section 3.3: Completing the Square',
    ];

    const List<CompletingSquareStep> steps = [
      CompletingSquareStep(
        stepNumber: 1,
        ruleUsed: 'Example 4 Derivation: Compare x² + 6x + k with (x + a)²',
        title: '1. Why Must We Add the Square of Half the Coefficient of x?',
        description:
        '• Suppose **\$x^2 + 6x + k\$** is a perfect square equal to **\$(x + a)^2\$**.\n'
            '• Expanding **\$(x + a)^2\$** gives **\$x^2 + 2ax + a^2\$**.\n'
            '• Comparing coefficients of **x**: **\$2a = 6 \\implies a = \\frac{6}{2} = 3\$** (half of 6!).\n'
            '• Comparing constant terms: **\$k = a^2 = 3^2 = 9\$** (the square of half of 6!).',
        mathLinesLaTeX: [
          'x^2 + 6x + k = (x + a)^2 = x^2 + 2ax + a^2',
          '\\text{Compare } x \\text{ terms: } 2a = 6 \\implies a = 3',
          '\\text{Compare constants: } k = a^2 = 3^2 = \\mathbf{9}',
          '\\text{Check: } x^2 + 6x + 9 = \\mathbf{(x + 3)^2} \\; \\checkmark',
        ],
        isRuleRecall: true,
      ),
      CompletingSquareStep(
        stepNumber: 2,
        ruleUsed: 'General Formula for Any Monic Expression x² + bx',
        title: '2. In General: **\$x^2 + bx + \\left(\\frac{b}{2}\\right)^2 = \\left(x + \\frac{b}{2}\\right)^2\$**!',
        description:
        '• Visually, we split the **\$bx\$** rectangle into two equal strips of width **\$\\frac{b}{2}\$** and length **\$x\$** along two edges of the **\$x \\times x\$** square.\n'
            '• The missing square hole in the corner has dimensions **\$\\frac{b}{2} \\times \\frac{b}{2}\$**, so its area is **\$\\left(\\frac{b}{2}\\right)^2\$** — physically **completing the square**!',
        mathLinesLaTeX: [
          'x^2 + bx + \\left(\\frac{b}{2}\\right)^2 = \\mathbf{\\left(x + \\frac{b}{2}\\right)^2}',
        ],
      ),
      CompletingSquareStep(
        stepNumber: 3,
        ruleUsed: 'Textbook Tip (p. 37): Factorise First When Possible!',
        title: '3. Compare Both Methods on **\$x^2 - 7x + 10 = 0\$**!',
        description:
        '• If the LHS factorises easily, factorisation is much faster (**\$x^2 - 7x + 10 = (x - 5)(x - 2) = 0 \\implies x = 5 \\text{ or } 2\$**).\n'
            '• Completing the square ALWAYS gives the exact same answer (**\$(x - \\frac{7}{2})^2 = \\frac{9}{4} \\implies x = \\frac{7}{2} \\pm \\frac{3}{2} = 5 \\text{ or } 2\$**), AND works even when factorisation fails (irrational roots)!',
        mathLinesLaTeX: [
          '\\text{Factorisation (Fast): } x^2 - 7x + 10 = (x - 5)(x - 2) = 0 \\implies x = 5 \\text{ or } 2',
          '\\text{Completing Square: } \\left(x - \\frac{7}{2}\\right)^2 = -10 + \\frac{49}{4} = \\frac{9}{4} \\implies x = \\frac{7}{2} \\pm \\frac{3}{2} = 5 \\text{ or } 2 \\; \\checkmark',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Section 3.3 Guide: } x^2 + bx + \\left(\\frac{b}{2}\\right)^2 = \\left(x + \\frac{b}{2}\\right)^2';

    return CompletingSquareResult(
      toolMode: 3,
      ruleRecallTitle: 'Completing the Square: The Geometric Trick Behind the Quadratic Formula!',
      ruleRecallBody:
      'Adding **\$\\left(\\frac{b}{2}\\right)^2\$** physically fills in the missing corner of a square of side **\$x + \\frac{b}{2}\$** — and in Subtopic 4, applying this exact method to **\$ax^2 + bx + c = 0\$** derives the Quadratic Formula!',
      givenSummaryItems: given,
      finalAnswersLaTeX: const {
        'Term to Add': '+\\left(\\frac{b}{2}\\right)^2',
        'Perfect Square': '\\left(x + \\frac{b}{2}\\right)^2',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, const [
        'x^2 + bx + \\left(\\frac{b}{2}\\right)^2 = \\mathbf{\\left(x + \\frac{b}{2}\\right)^2} \\; \\checkmark',
      ]),
      steps: steps,
      canvasData: const CompletingSquareCanvasData(
        totalSteps: 3,
        visualKind: CompletingSquareVisualKind.geometricSquareTileBoard,
        variableSymbol: 'x',
        mainSquareLabel: 'x²',
        stripLabel: '+3x',
        cornerTileLabel: '+9',
        sideVarLabel: 'x',
        sideHalfBLabel: '+3',
        completedBracketLabel: '(x + 3)²',
        halfBHighlightSteps: [1],
        cornerTileHighlightSteps: [2],
        factoriseHighlightSteps: [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Example 4 Visual: } x^2 + 3x + 3x + 9 = (x + 3)^2',
        card1Title: 'Half Coeff.',
        card1LaTeX: '\\frac{b}{2}',
        card2Title: 'Corner Tile',
        card2LaTeX: '+\\left(\\frac{b}{2}\\right)^2',
        card3Title: 'Big Square',
        card3LaTeX: '\\left(x + \\frac{b}{2}\\right)^2',
        bottomSummaryLaTeX:
        'x^2 + bx + \\left(\\frac{b}{2}\\right)^2 = \\mathbf{\\left(x + \\frac{b}{2}\\right)^2}',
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

  _Frac operator -() => _Frac(-num, den);
  _Frac abs() => _Frac(num.abs(), den);

  _Frac operator +(_Frac other) =>
      _Frac.reduced(num * other.den + other.num * den, den * other.den);

  _Frac operator -(_Frac other) =>
      _Frac.reduced(num * other.den - other.num * den, den * other.den);

  _Frac operator *(_Frac other) =>
      _Frac.reduced(num * other.num, den * other.den);

  _Frac operator /(_Frac other) =>
      _Frac.reduced(num * other.den, den * other.num);

  String get improperLaTeX {
    if (den == 1) return '$num';
    final String sign = num < 0 ? '-' : '';
    return '$sign\\frac{${num.abs()}}{$den}';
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

class _ParsedNumber {
  final _Frac frac;
  final bool wasMixed;
  final String originalLaTeX;
  final String? mixedConversionLaTeX;

  const _ParsedNumber({
    required this.frac,
    required this.wasMixed,
    required this.originalLaTeX,
    this.mixedConversionLaTeX,
  });
}

class _ExactRoot {
  final _Frac coeff;
  final int radicand;
  final bool isRational;
  final bool wasSurdSimplified;
  final bool wasRationalized;

  const _ExactRoot({
    required this.coeff,
    required this.radicand,
    required this.isRational,
    required this.wasSurdSimplified,
    required this.wasRationalized,
  });

  double get asDouble => coeff.asDouble * math.sqrt(radicand);

  String get latex {
    if (isRational || radicand == 1) return coeff.improperLaTeX;
    final String top = coeff.num == 1
        ? '\\sqrt{$radicand}'
        : '${coeff.num}\\sqrt{$radicand}';
    return coeff.den == 1 ? top : '\\frac{$top}{${coeff.den}}';
  }
}