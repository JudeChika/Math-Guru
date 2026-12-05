import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'irrational_roots_models.dart';

class IrrationalRootsLogic {
  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 3.2 & Exercise 3b)
  // ===========================================================================
  static const List<IrrationalRootsPreset> examPresets = [
    // Textbook Worked Examples & Intro
    IrrationalRootsPreset(
      chipLabel: "Example 3: (x + 3)² = 7 → −3 ± √7",
      toolMode: 0,
      varName: 'x',
      p1: "3",
      p2: "7",
    ),
    IrrationalRootsPreset(
      chipLabel: "Intro Example: (x − 3)² = 16 → 7 or −1",
      toolMode: 0,
      varName: 'x',
      p1: "-3",
      p2: "16",
    ),
    IrrationalRootsPreset(
      chipLabel: "Concept Guide: Rational vs. Irrational Roots",
      toolMode: 3,
    ),

    // Exercise 3b Practice Families (Integers, Fractions, Mixed Numbers & Surds)
    IrrationalRootsPreset(
      chipLabel: "Perfect Square: (x − 2)² = 9 → 5 or −1",
      toolMode: 0,
      varName: 'x',
      p1: "-2",
      p2: "9",
    ),
    IrrationalRootsPreset(
      chipLabel: "Irrational Root: (x − 1)² = 2 → 1 ± √2",
      toolMode: 0,
      varName: 'x',
      p1: "-1",
      p2: "2",
    ),
    IrrationalRootsPreset(
      chipLabel: "Fraction RHS: (x − 2)² = 1/4 → 2½ or 1½",
      toolMode: 0,
      varName: 'x',
      p1: "-2",
      p2: "1/4",
    ),
    IrrationalRootsPreset(
      chipLabel: "Fraction RHS: (x − 1)² = 9/25 → 1⅗ or ⅖",
      toolMode: 0,
      varName: 'x',
      p1: "-1",
      p2: "9/25",
    ),
    IrrationalRootsPreset(
      chipLabel: "Mixed Number RHS: (x + 1)² = 2 1/4 → ½ or −2½",
      toolMode: 0,
      varName: 'x',
      p1: "1",
      p2: "2 1/4",
    ),
    IrrationalRootsPreset(
      chipLabel: "Fraction Both Sides: (x + 1/3)² = 4/9 → ⅓ or −1",
      toolMode: 0,
      varName: 'x',
      p1: "1/3",
      p2: "4/9",
    ),
    IrrationalRootsPreset(
      chipLabel: "Mixed Both Sides: (x − 2 1/2)² = 6 1/4 → 5 or 0",
      toolMode: 0,
      varName: 'x',
      p1: "-2 1/2",
      p2: "6 1/4",
    ),
    IrrationalRootsPreset(
      chipLabel: "Simplify Surd: (x + 10)² = 8 → −10 ± 2√2",
      toolMode: 0,
      varName: 'x',
      p1: "10",
      p2: "8",
    ),
    IrrationalRootsPreset(
      chipLabel: "Mixed Number RHS: (x − 6)² = 2 7/9 → 7⅔ or 4⅓",
      toolMode: 0,
      varName: 'x',
      p1: "-6",
      p2: "2 7/9",
    ),
    IrrationalRootsPreset(
      chipLabel: "Mixed Both Sides: (x + 1 1/4)² = 1 9/16 → 0 or −2½",
      toolMode: 0,
      varName: 'x',
      p1: "1 1/4",
      p2: "1 9/16",
    ),
    IrrationalRootsPreset(
      chipLabel: "Scaled Bracket: 2(x − 3)² = 14 → 3 ± √7",
      toolMode: 1,
      varName: 'x',
      p1: "2",
      p2: "1",
      p3: "-3",
      p4: "14",
    ),
    IrrationalRootsPreset(
      chipLabel: "Inner Coeff.: (2x + 1)² = 5 → (−1 ± √5)/2",
      toolMode: 1,
      varName: 'x',
      p1: "1",
      p2: "2",
      p3: "1",
      p4: "5",
    ),
    IrrationalRootsPreset(
      chipLabel: "Pure Square: m² = 16 → ±4",
      toolMode: 2,
      varName: 'm',
      p1: "1",
      p2: "16",
    ),
    IrrationalRootsPreset(
      chipLabel: "Scaled Pure Square: 3x² = 15 → ±√5",
      toolMode: 2,
      varName: 'x',
      p1: "3",
      p2: "15",
    ),
  ];

  // ===========================================================================
  // FORMATTING, PARSING & FULL-STEP PROTOCOL HELPERS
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

  static String _cleanVar(String raw) {
    final String s = raw.trim().replaceAll(RegExp(r'[^a-zA-Z]'), '');
    return s.isEmpty ? 'x' : s[0];
  }

  /// Parses an integer, common fraction (`1/4`, `-2/3`), mixed number
  /// (`2 1/4`, `-2 1/2`, `1 9/16`), or finite decimal (`2.25`) into an exact
  /// reduced fraction [_Frac] while remembering whether it was originally typed
  /// as a mixed number so we can show the mixed-to-improper conversion step!
  static _ParsedNumber _parseExactNumber(String raw, String fieldName) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll('−', '-')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a value for $fieldName.');
    }

    // 1. Check mixed number pattern: e.g. "2 1/4", "-2 1/2", "+1 9/16"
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
      final String convStepTex =
          '$origTex = ${isNeg ? "-" : ""}\\frac{$wholeAbs \\times $denPart + $numPart}{$denPart} = ${isNeg ? "-" : ""}\\frac{$improperAbs}{$denPart}';
      return _ParsedNumber(
        frac: _Frac.reduced(signedNum, denPart),
        wasMixed: true,
        originalLaTeX: origTex,
        mixedConversionLaTeX: convStepTex,
      );
    }

    // 2. Check simple fraction pattern: e.g. "1/4", "-9/25"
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

    // 3. Check integer
    final int? intVal = int.tryParse(s);
    if (intVal != null) {
      final _Frac f = _Frac(intVal, 1);
      return _ParsedNumber(
        frac: f,
        wasMixed: false,
        originalLaTeX: '$intVal',
      );
    }

    // 4. Check finite decimal: e.g. "2.25", "-0.5"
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
      '"$raw" is not a valid number, fraction (e.g. 1/4), or mixed number (e.g. 2 1/4) for $fieldName.',
    );
  }

  /// Simplifies `√(num / den)` exactly for any non-negative rational `q = num / den`
  /// with rationalized denominator:
  /// `√(num / den) = √(num * den) / den = (k * √m) / d`.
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

    // Check if numerator and denominator are BOTH perfect squares directly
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

    // Otherwise rationalize denominator: √(n/d) = √(n*d) / d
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
  /// line by line so young SS2 students never miss a single operation.
  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<IrrationalRootsStep> steps,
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

  /// Formats `k*v + p` cleanly in LaTeX using either the original notation for `p`
  /// (e.g. `x - 2\frac{1}{2}`) or the improper fraction notation (`x - \frac{5}{2}`).
  static String _formatInsideBracket(
      _Frac k,
      _Frac p,
      String v, {
        String? pAbsOverrideTex,
      }) {
    final StringBuffer sb = StringBuffer();
    if (k.num == 1 && k.den == 1) {
      sb.write(v);
    } else if (k.num == -1 && k.den == 1) {
      sb.write('-$v');
    } else {
      sb.write('${k.improperLaTeX}$v');
    }
    if (p.num != 0) {
      final String sign = p.num > 0 ? ' + ' : ' - ';
      final String magTex = pAbsOverrideTex ?? p.abs().improperLaTeX;
      sb.write('$sign$magTex');
    }
    return sb.toString();
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================

  static IrrationalRootsResult solve({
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
        // Standard (v + p)² = q
          final pParsed = _parseExactNumber(p1Raw, 'Number inside bracket (p)');
          final qParsed = _parseExactNumber(p2Raw, 'Right-hand side (q)');
          return _solveGeneralPerfectSquare(
            aParsed: const _ParsedNumber(
                frac: _Frac(1, 1), wasMixed: false, originalLaTeX: '1'),
            kParsed: const _ParsedNumber(
                frac: _Frac(1, 1), wasMixed: false, originalLaTeX: '1'),
            pParsed: pParsed,
            qParsed: qParsed,
            v: v,
            reportToolMode: 0,
          );
        case 1:
        // Scaled bracket a(k*v + p)² = q
          final aParsed = p1Raw.trim().isEmpty
              ? const _ParsedNumber(
              frac: _Frac(1, 1), wasMixed: false, originalLaTeX: '1')
              : _parseExactNumber(p1Raw, 'Outside multiplier (a)');
          final kParsed = p2Raw.trim().isEmpty
              ? const _ParsedNumber(
              frac: _Frac(1, 1), wasMixed: false, originalLaTeX: '1')
              : _parseExactNumber(p2Raw, 'Inner $v-coefficient (k)');
          final pParsed = _parseExactNumber(p3Raw, 'Inner constant (p)');
          final qParsed = _parseExactNumber(p4Raw, 'Right-hand side (q)');
          return _solveGeneralPerfectSquare(
            aParsed: aParsed,
            kParsed: kParsed,
            pParsed: pParsed,
            qParsed: qParsed,
            v: v,
            reportToolMode: 1,
          );
        case 2:
        // Pure square a*v² = q
          final aParsed = p1Raw.trim().isEmpty
              ? const _ParsedNumber(
              frac: _Frac(1, 1), wasMixed: false, originalLaTeX: '1')
              : _parseExactNumber(p1Raw, 'Coefficient of $v² (a)');
          final qParsed = _parseExactNumber(p2Raw, 'Right-hand side (q)');
          return _solveGeneralPerfectSquare(
            aParsed: aParsed,
            kParsed: const _ParsedNumber(
                frac: _Frac(1, 1), wasMixed: false, originalLaTeX: '1'),
            pParsed: const _ParsedNumber(
                frac: _Frac(0, 1), wasMixed: false, originalLaTeX: '0'),
            qParsed: qParsed,
            v: v,
            reportToolMode: 2,
          );
        case 3:
          return _solveConceptGuide();
        default:
          return IrrationalRootsResult.error(
            toolMode: toolMode,
            message: 'Unknown Equations with Irrational Roots tool mode.',
          );
      }
    } catch (e) {
      return IrrationalRootsResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // UNIFIED ZERO-SKIPPED-STEPS SOLVER FOR a(k*v + p)² = q
  // ===========================================================================

  static IrrationalRootsResult _solveGeneralPerfectSquare({
    required _ParsedNumber aParsed,
    required _ParsedNumber kParsed,
    required _ParsedNumber pParsed,
    required _ParsedNumber qParsed,
    required String v,
    required int reportToolMode,
  }) {
    final _Frac a = aParsed.frac;
    final _Frac k = kParsed.frac;
    final _Frac p = pParsed.frac;
    final _Frac qOrig = qParsed.frac;

    if (a.num == 0) {
      throw const FormatException('The outside multiplier a cannot be 0.');
    }
    if (k.num == 0) {
      throw FormatException('The coefficient of $v (k) cannot be 0.');
    }

    // Build original equation display (preserving mixed-number look if entered)
    final String pAbsOrig = pParsed.originalLaTeX.startsWith('-')
        ? pParsed.originalLaTeX.substring(1)
        : pParsed.originalLaTeX;
    final String innerOrigTex =
    _formatInsideBracket(k, p, v, pAbsOverrideTex: pAbsOrig);
    final String innerImpTex = _formatInsideBracket(k, p, v);
    final String aPrefix = (a.num == 1 && a.den == 1)
        ? ''
        : (a.num == -1 && a.den == 1 ? '-' : aParsed.originalLaTeX);

    final String lhsOrigTex = (p.num == 0 && k.num == 1 && k.den == 1)
        ? '$aPrefix$v^2'
        : '$aPrefix($innerOrigTex)^2';
    final String origEqTex = '$lhsOrigTex = ${qParsed.originalLaTeX}';

    final List<String> given = [
      'Equation to solve: $origEqTex'.replaceAll(r'\frac', ''),
      'Target variable: $v',
    ];
    // Clean readable given string
    given[0] =
    'Equation: ${aPrefix.isEmpty ? "" : "${a.plainLabel}"} ${p.num == 0 && k.num == 1 && k.den == 1 ? "$v²" : "(${k.num == 1 && k.den == 1 ? v : "${k.plainLabel}$v"}${p.num == 0 ? "" : (p.num > 0 ? " + ${p.plainLabel}" : " − ${p.abs().plainLabel}")})²"} = ${qOrig.plainLabel}';

    final List<IrrationalRootsStep> steps = [];
    int stepNum = 1;

    // Step 1 (optional): Convert any mixed numbers or decimals into improper fractions
    final List<String> convLines = [];
    if (pParsed.mixedConversionLaTeX != null) {
      convLines.add(pParsed.mixedConversionLaTeX!);
    }
    if (qParsed.mixedConversionLaTeX != null) {
      convLines.add(qParsed.mixedConversionLaTeX!);
    }
    if (aParsed.mixedConversionLaTeX != null) {
      convLines.add(aParsed.mixedConversionLaTeX!);
    }
    if (kParsed.mixedConversionLaTeX != null) {
      convLines.add(kParsed.mixedConversionLaTeX!);
    }

    if (convLines.isNotEmpty) {
      final String lhsImp = (p.num == 0 && k.num == 1 && k.den == 1)
          ? '${a.num == 1 && a.den == 1 ? "" : a.improperLaTeX}$v^2'
          : '${a.num == 1 && a.den == 1 ? "" : a.improperLaTeX}($innerImpTex)^2';
      steps.add(IrrationalRootsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Convert Mixed Numbers / Decimals into Improper Fractions First',
        title: 'Step ${stepNum - 1}: Rewrite Mixed Numbers as Improper Fractions!',
        description:
        '• Never take the square root of a mixed number directly (e.g. **\$\\sqrt{2\\frac{1}{4}}\$** is NOT **\$\\sqrt{2}\\frac{1}{2}\$**!).\n'
            '• Always convert every mixed number into an **improper fraction** first using **\$\\text{Whole} \\times \\text{Denominator} + \\text{Numerator}\$**:',
        mathLinesLaTeX: [
          ...convLines,
          '\\text{Equation becomes: } \\mathbf{$lhsImp = ${qOrig.improperLaTeX}}',
        ],
        isRuleRecall: true,
      ));
    }

    // Step 2 (optional): Divide both sides by outside multiplier a ≠ 1
    final _Frac q = qOrig / a;
    final String sqTermTex = (p.num == 0 && k.num == 1 && k.den == 1)
        ? '$v^2'
        : '($innerImpTex)^2';

    if (!(a.num == 1 && a.den == 1)) {
      steps.add(IrrationalRootsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Isolate the Squared Term by Dividing Both Sides by ${a.plainLabel}',
        title: 'Step ${stepNum - 1}: Divide Both Sides by **\$${a.improperLaTeX}\$** → **\$$sqTermTex = ${q.improperLaTeX}\$**!',
        description:
        '• Before taking the square root, isolate the squared bracket on the Left-Hand Side by dividing both sides by **\$${a.improperLaTeX}\$**:',
        mathLinesLaTeX: [
          '${a.improperLaTeX}$sqTermTex = ${qOrig.improperLaTeX}',
          '$sqTermTex = \\frac{${qOrig.improperLaTeX}}{${a.improperLaTeX}} = \\mathbf{${q.improperLaTeX}}',
        ],
        isRuleRecall: steps.isEmpty,
      ));
    }

    // Geometric / Real-Number Guardrail: Check if q < 0
    if (q.num < 0) {
      throw FormatException(
        'No real roots exist! After isolating the square, $sqTermTex = ${q.plainLabel} is NEGATIVE. Because the square of any real number is always zero or positive (≥ 0), no real value of $v can satisfy this equation.',
      );
    }

    // Step 3: Take the Square Root of Both Sides (± Rule!)
    final _ExactRoot rootQ = _simplifyExactSquareRoot(q);
    final int sqrtStepIdx = stepNum;
    final double sqrtQDouble = math.sqrt(q.asDouble);

    final List<String> sqrtLines = [];
    if (q.num == 0) {
      sqrtLines.add('$sqTermTex = 0');
      sqrtLines.add('$innerImpTex = \\pm\\sqrt{0} = \\mathbf{0}');
    } else if (rootQ.isRational) {
      sqrtLines.add('$sqTermTex = ${q.improperLaTeX}');
      if (q.den == 1) {
        sqrtLines.add(
          '$innerImpTex = \\pm\\sqrt{${q.num}} = \\mathbf{\\pm ${rootQ.coeff.improperLaTeX}} \\quad (\\text{since } (+${rootQ.coeff.improperLaTeX})^2 = ${q.num} \\text{ and } (-${rootQ.coeff.improperLaTeX})^2 = ${q.num})',
        );
      } else {
        sqrtLines.add(
          '$innerImpTex = \\pm\\sqrt{\\frac{${q.num}}{${q.den}}} = \\pm\\frac{\\sqrt{${q.num}}}{\\sqrt{${q.den}}} = \\mathbf{\\pm ${rootQ.coeff.improperLaTeX}}',
        );
      }
    } else {
      sqrtLines.add('$sqTermTex = ${q.improperLaTeX}');
      sqrtLines.add('$innerImpTex = \\pm\\sqrt{${q.improperLaTeX}}');
      if (rootQ.wasRationalized) {
        sqrtLines.add(
          '\\text{Rationalise denominator: } \\sqrt{\\frac{${q.num}}{${q.den}}} = \\frac{\\sqrt{${q.num} \\times ${q.den}}}{${q.den}} = \\frac{\\sqrt{${q.num * q.den}}}{${q.den}} = \\mathbf{${rootQ.latex}}',
        );
      } else if (rootQ.wasSurdSimplified) {
        final int sqFactor = rootQ.coeff.num * rootQ.coeff.num;
        sqrtLines.add(
          '\\text{Simplify surd: } \\sqrt{${q.num}} = \\sqrt{$sqFactor \\times ${rootQ.radicand}} = \\sqrt{$sqFactor} \\times \\sqrt{${rootQ.radicand}} = \\mathbf{${rootQ.latex}}',
        );
      }
      sqrtLines.add(
        '\\therefore \\; $innerImpTex = \\mathbf{\\pm ${rootQ.latex}} \\quad (\\text{Decimal check: } \\pm ${rootQ.latex} \\approx \\pm ${fmtDouble(sqrtQDouble)})',
      );
    }

    steps.add(IrrationalRootsStep(
      stepNumber: stepNum++,
      ruleUsed: 'Square-Root Property: If m² = q, Then m = +√q or m = −√q (±√q)',
      title: q.num == 0
          ? 'Step ${stepNum - 1}: Take the Square Root of Both Sides → **\$$innerImpTex = 0\$**!'
          : (rootQ.isRational
          ? 'Step ${stepNum - 1}: Take Square Root of Both Sides (Perfect Square!) → **\$$innerImpTex = \\pm ${rootQ.coeff.improperLaTeX}\$**!'
          : 'Step ${stepNum - 1}: Take Square Root of Both Sides (Irrational Surd!) → **\$$innerImpTex = \\pm ${rootQ.latex}\$**!'),
      description: q.num == 0
          ? '• The square root of **0** is **0**, giving a single repeated root.'
          : (rootQ.isRational
          ? '• Taking the square root of both sides ALWAYS introduces **\$\\pm\$** (plus or minus) because squaring either a positive or a negative number produces a positive result!\n'
          '• Here **\$${q.improperLaTeX}\$** is a **perfect square**, so the roots are **rational numbers**.'
          : '• Taking the square root of both sides ALWAYS introduces **\$\\pm\$** (plus or minus).\n'
          '• Since **\$\\sqrt{${q.improperLaTeX}}\$** cannot be written as an exact fraction, the roots are **irrational** (exact surd: **\$\\pm ${rootQ.latex} \\approx \\pm ${fmtDouble(sqrtQDouble)}\$**).'),
      mathLinesLaTeX: sqrtLines,
      isRuleRecall: steps.isEmpty,
    ));

    // Step 4: Isolate v by moving p across = (and dividing by k if k ≠ 1)
    final _Frac negP = -p;
    final _Frac centerFrac = negP / k;
    final _Frac jumpCoeffFrac = rootQ.coeff / k.abs();
    final _ExactRoot jumpRoot = _ExactRoot(
      coeff: jumpCoeffFrac,
      radicand: rootQ.radicand,
      isRational: rootQ.isRational,
      wasSurdSimplified: rootQ.wasSurdSimplified,
      wasRationalized: rootQ.wasRationalized,
    );

    final int isolateStepIdx = stepNum;
    final List<String> isolateLines = [];

    if (p.num != 0) {
      final String moveVerb = p.num > 0
          ? 'Subtract ${p.improperLaTeX} from both sides'
          : 'Add ${p.abs().improperLaTeX} to both sides';
      final String kVarTex =
      (k.num == 1 && k.den == 1) ? v : '${k.improperLaTeX}$v';
      isolateLines.add(
        '$kVarTex = ${negP.improperLaTeX} \\pm ${rootQ.latex} \\quad (\\text{$moveVerb})',
      );
    }

    if (!(k.num == 1 && k.den == 1)) {
      if (rootQ.isRational) {
        isolateLines.add(
          '$v = \\frac{${negP.improperLaTeX} \\pm ${rootQ.coeff.improperLaTeX}}{${k.improperLaTeX}} = ${centerFrac.improperLaTeX} \\pm ${jumpRoot.coeff.improperLaTeX}',
        );
      } else {
        isolateLines.add(
          '$v = \\frac{${negP.improperLaTeX} \\pm ${rootQ.latex}}{${k.improperLaTeX}}',
        );
      }
    }

    if (isolateLines.isNotEmpty) {
      steps.add(IrrationalRootsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Isolate Variable $v on the Left-Hand Side',
        title: 'Step ${stepNum - 1}: Move Constant Across **=** to Express **\$$v\$**!',
        description:
        '• Move **\$${p.num > 0 ? "+${p.improperLaTeX}" : p.improperLaTeX}\$** to the right-hand side (flipping its sign to **\$${negP.improperLaTeX}\$**)${!(k.num == 1 && k.den == 1) ? " and divide through by **\$${k.improperLaTeX}\$**" : ""}:',
        mathLinesLaTeX: isolateLines,
      ));
    }

    // Step 5: Split ± Into Both Explicit Branches (Exact + Approximate!)
    final int branchStepIdx = stepNum;
    final double centerVal = centerFrac.asDouble;
    final double jumpVal = jumpRoot.asDouble;
    final double rootPlusVal = centerVal + jumpVal;
    final double rootMinusVal = centerVal - jumpVal;

    String combinedExactTex;
    String root1ExactTex;
    String root2ExactTex;
    String leftLabelPlain;
    String rightLabelPlain;
    final Map<String, String> answers = {};

    if (q.num == 0) {
      combinedExactTex = centerFrac.fullDisplayLaTeX;
      root1ExactTex = centerFrac.fullDisplayLaTeX;
      root2ExactTex = centerFrac.fullDisplayLaTeX;
      leftLabelPlain = centerFrac.plainLabel;
      rightLabelPlain = centerFrac.plainLabel;

      steps.add(IrrationalRootsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Repeated Rational Root (RHS = 0)',
        title: 'Step ${stepNum - 1}: Final Repeated Root **\$$v = ${centerFrac.improperLaTeX}\$** ✓!',
        description:
        '• Adding or subtracting **0** gives the exact same value **\$$v = ${centerFrac.fullDisplayLaTeX}\$**.',
        mathLinesLaTeX: [
          '\\therefore \\; $v = \\mathbf{${centerFrac.fullDisplayLaTeX}} \\; (\\text{repeated root})',
        ],
      ));
      answers['Root Type'] = '\\text{Rational (Repeated)}';
      answers['Repeated Root ($v₁ = v₂)'] = '\\mathbf{${centerFrac.fullDisplayLaTeX}}';
    } else if (jumpRoot.isRational) {
      // Exact Rational Roots! Show LCD addition and subtraction explicitly!
      final _Frac rPlus = centerFrac + jumpRoot.coeff;
      final _Frac rMinus = centerFrac - jumpRoot.coeff;

      final String addWork = _buildFractionAddSubWork(centerFrac, jumpRoot.coeff, true);
      final String subWork = _buildFractionAddSubWork(centerFrac, jumpRoot.coeff, false);

      steps.add(IrrationalRootsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Separate the ± Sign into Two Exact Rational Branches (+ and −)',
        title: 'Step ${stepNum - 1}: Compute Both Roots → **\$$v = ${rPlus.compactOrMixedLaTeX}\$** or **\$$v = ${rMinus.compactOrMixedLaTeX}\$** ✓!',
        description:
        '• Split the **\$\\pm\$** sign into two separate calculations — one with **+** and one with **−** — simplifying every fraction carefully:',
        mathLinesLaTeX: [
          '\\text{Branch 1 (+): } $v = $addWork',
          '\\text{Branch 2 (-): } $v = $subWork',
          '\\therefore \\; $v = \\mathbf{${rPlus.fullDisplayLaTeX}} \\quad \\text{or} \\quad $v = \\mathbf{${rMinus.fullDisplayLaTeX}}',
        ],
      ));

      combinedExactTex =
      '${rPlus.compactOrMixedLaTeX} \\text{ or } ${rMinus.compactOrMixedLaTeX}';
      root1ExactTex = rPlus.fullDisplayLaTeX;
      root2ExactTex = rMinus.fullDisplayLaTeX;
      leftLabelPlain = rMinus.plainLabel;
      rightLabelPlain = rPlus.plainLabel;

      answers['Root Type'] = '\\text{Exact Rational Roots}';
      answers['Root 1 (+ Branch)'] = '\\mathbf{${rPlus.fullDisplayLaTeX}}';
      answers['Root 2 (− Branch)'] = '\\mathbf{${rMinus.fullDisplayLaTeX}}';
    } else {
      // Irrational Surd Roots! Match Example 3 exact form + 2 d.p. decimal approximations!
      final String compactPlusMinus = _formatCenterPlusMinusSurd(
        centerFrac: centerFrac,
        jumpRoot: jumpRoot,
        negP: negP,
        k: k,
        rootQ: rootQ,
      );
      final String plusExact = _formatSingleSurdRoot(
        centerFrac: centerFrac,
        jumpRoot: jumpRoot,
        negP: negP,
        k: k,
        rootQ: rootQ,
        isPlus: true,
      );
      final String minusExact = _formatSingleSurdRoot(
        centerFrac: centerFrac,
        jumpRoot: jumpRoot,
        negP: negP,
        k: k,
        rootQ: rootQ,
        isPlus: false,
      );

      steps.add(IrrationalRootsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Exact Irrational Surd Form (Example 3 Style) & 2 d.p. Approximation',
        title: 'Step ${stepNum - 1}: Exact Roots **\$$v = $compactPlusMinus\$** (≈ **${fmtDouble(rootPlusVal)}** or **${fmtDouble(rootMinusVal)}**) ✓!',
        description:
        '• **Textbook Exact Form:** Leave the answer in exact surd form **\$$v = $compactPlusMinus\$** (do NOT combine a rational number with a surd).\n'
            '• **Approximate Decimal Form (2 d.p.):** Using **\$${jumpRoot.latex} \\approx ${fmtDouble(jumpVal)}\$**, evaluate both branches separately:',
        mathLinesLaTeX: [
          '\\text{Exact Irrational Form: } $v = \\mathbf{$compactPlusMinus}',
          '\\text{Approximate (+): } $v = $plusExact \\approx ${fmtDouble(centerVal)} + ${fmtDouble(jumpVal)} = \\mathbf{${fmtDouble(rootPlusVal)}} \\; (\\text{to 2 d.p.})',
          '\\text{Approximate (-): } $v = $minusExact \\approx ${fmtDouble(centerVal)} - ${fmtDouble(jumpVal)} = \\mathbf{${fmtDouble(rootMinusVal)}} \\; (\\text{to 2 d.p.})',
        ],
      ));

      combinedExactTex = compactPlusMinus;
      root1ExactTex = '$plusExact \\approx ${fmtDouble(rootPlusVal)}';
      root2ExactTex = '$minusExact \\approx ${fmtDouble(rootMinusVal)}';
      leftLabelPlain = '≈ ${fmtDouble(rootMinusVal)}';
      rightLabelPlain = '≈ ${fmtDouble(rootPlusVal)}';

      answers['Root Type'] = '\\text{Irrational Roots (Surd)}';
      answers['Exact Form (Textbook)'] = '\\mathbf{$v = $compactPlusMinus}';
      answers['Decimal Approx. (2 d.p.)'] =
      '\\mathbf{${fmtDouble(rootPlusVal)}} \\text{ or } \\mathbf{${fmtDouble(rootMinusVal)}}';
    }

    final String hTex =
        '\\textbf{Solve Square Equation: } $origEqTex \\implies $v = \\mathbf{$combinedExactTex}';

    return IrrationalRootsResult(
      toolMode: reportToolMode,
      ruleRecallTitle: jumpRoot.isRational
          ? 'Perfect Square RHS → Exact Rational Roots (Don’t Forget ±)!'
          : 'Non-Square RHS → Irrational Surd Roots (Leave Exact as a ± √b)!',
      ruleRecallBody: jumpRoot.isRational
          ? 'Whenever **\$m^2 = q\$** and **\$q\$** is a perfect square, taking the square root gives **\$m = \\pm\\sqrt{q}\$** — two exact rational branches (+ and −)!'
          : 'When **\$q\$** is NOT a perfect square, **\$\\sqrt{q}\$** is an **irrational number**. Write the exact answer with **\$\\pm\$** (e.g. **\$x = -3 \\pm \\sqrt{7}\$**) and evaluate to 2 d.p. when decimals are requested!',
      givenSummaryItems: given,
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        jumpRoot.isRational
            ? '\\therefore \\; $v = \\mathbf{$root1ExactTex} \\quad \\text{or} \\quad $v = \\mathbf{$root2ExactTex}'
            : '\\therefore \\; $v = \\mathbf{$combinedExactTex} \\quad (\\approx \\mathbf{${fmtDouble(rootPlusVal)}} \\text{ or } \\mathbf{${fmtDouble(rootMinusVal)}})',
      ]),
      steps: steps,
      canvasData: IrrationalRootsCanvasData(
        totalSteps: steps.length,
        visualKind: IrrationalRootsVisualKind.symmetricNumberLineBoard,
        variableSymbol: v,
        centerValue: centerVal,
        jumpDistance: jumpVal,
        leftRootValue: rootMinusVal,
        rightRootValue: rootPlusVal,
        centerLabel: centerFrac.plainLabel,
        jumpLabel: jumpRoot.isRational
            ? jumpRoot.coeff.plainLabel
            : '${jumpRoot.plainLabel} (≈${fmtDouble(jumpVal)})',
        leftRootLabel: leftLabelPlain,
        rightRootLabel: rightLabelPlain,
        isIrrational: !jumpRoot.isRational,
        isRepeatedRoot: q.num == 0,
        sqrtHighlightSteps: [sqrtStepIdx],
        centerHighlightSteps: [isolateStepIdx],
        rootBranchHighlightSteps: [branchStepIdx],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Symmetry Center } $v = ${centerFrac.improperLaTeX}, \\quad \\text{Jump } \\pm ${jumpRoot.latex}',
        card1Title: 'Center (−p/k)',
        card1LaTeX: centerFrac.improperLaTeX,
        card2Title: 'Square Root (±)',
        card2LaTeX: '\\pm ${jumpRoot.latex}',
        card3Title: 'Final Roots',
        card3LaTeX: '\\mathbf{$combinedExactTex}',
        bottomSummaryLaTeX: jumpRoot.isRational
            ? '\\therefore \\; $v = \\mathbf{$combinedExactTex}'
            : '\\therefore \\; $v = \\mathbf{$combinedExactTex} \\; (\\approx ${fmtDouble(rootPlusVal)} \\text{ or } ${fmtDouble(rootMinusVal)})',
      ),
    );
  }

  /// Builds step-by-step LCD fraction addition or subtraction:
  /// e.g. `-1 + \frac{3}{2} = \frac{-2 + 3}{2} = \frac{1}{2}`.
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

  static String _formatCenterPlusMinusSurd({
    required _Frac centerFrac,
    required _ExactRoot jumpRoot,
    required _Frac negP,
    required _Frac k,
    required _ExactRoot rootQ,
  }) {
    if (centerFrac.num == 0) {
      return '\\pm ${jumpRoot.latex}';
    }
    // If k != 1 and both share the same denominator, combine over one fraction bar e.g. (-1 ± √5)/2
    if (centerFrac.den == jumpRoot.coeff.den && centerFrac.den > 1) {
      final String surdTop = jumpRoot.coeff.num == 1
          ? '\\sqrt{${jumpRoot.radicand}}'
          : '${jumpRoot.coeff.num}\\sqrt{${jumpRoot.radicand}}';
      return '\\frac{${centerFrac.num} \\pm $surdTop}{${centerFrac.den}}';
    }
    return '${centerFrac.improperLaTeX} \\pm ${jumpRoot.latex}';
  }

  static String _formatSingleSurdRoot({
    required _Frac centerFrac,
    required _ExactRoot jumpRoot,
    required _Frac negP,
    required _Frac k,
    required _ExactRoot rootQ,
    required bool isPlus,
  }) {
    final String sign = isPlus ? '+' : '-';
    if (centerFrac.num == 0) {
      return isPlus ? jumpRoot.latex : '-${jumpRoot.latex}';
    }
    if (centerFrac.den == jumpRoot.coeff.den && centerFrac.den > 1) {
      final String surdTop = jumpRoot.coeff.num == 1
          ? '\\sqrt{${jumpRoot.radicand}}'
          : '${jumpRoot.coeff.num}\\sqrt{${jumpRoot.radicand}}';
      return '\\frac{${centerFrac.num} $sign $surdTop}{${centerFrac.den}}';
    }
    return '${centerFrac.improperLaTeX} $sign ${jumpRoot.latex}';
  }

  // ===========================================================================
  // MODE 3: RATIONAL VS. IRRATIONAL ROOTS CONCEPT GUIDE
  // ===========================================================================

  static IrrationalRootsResult _solveConceptGuide() {
    const List<String> given = [
      'Complete Reference Guide for Section 3.2: Equations with Irrational Roots',
    ];

    const List<IrrationalRootsStep> steps = [
      IrrationalRootsStep(
        stepNumber: 1,
        ruleUsed: 'Why Every Square Root Step Requires ± (Plus or Minus)',
        title: '1. If m² = 16, Both +4 and −4 Work — So m = ±4!',
        description:
        '• Because **\$(+4)^2 = +16\$** AND **\$(-4)^2 = +16\$**, forgetting the **−** sign loses half of your marks in exams!\n'
            '• Thus **\$(x - 3)^2 = 16 \\implies x - 3 = \\pm 4 \\implies x = 3 \\pm 4 = 7 \\text{ or } -1\$**.',
        mathLinesLaTeX: [
          'm^2 = 16 \\implies m = \\pm\\sqrt{16} = \\mathbf{\\pm 4}',
          '(x - 3)^2 = 16 \\implies x - 3 = \\pm 4 \\implies x = 3 + 4 = 7 \\; \\text{or} \\; x = 3 - 4 = -1',
        ],
        isRuleRecall: true,
      ),
      IrrationalRootsStep(
        stepNumber: 2,
        ruleUsed: 'Rational Perfect Squares vs. Irrational Surds',
        title: '2. Spot Perfect Squares vs. Irrational Roots (**\$\\sqrt{7}\$**, **\$\\sqrt{8} = 2\\sqrt{2}\$**)!',
        description:
        '• **Rational Roots:** When the RHS is a perfect square integer (4, 9, 16, 25, 36, 49) or a fraction of two perfect squares (**\$\\frac{1}{4}, \\frac{9}{25}, 2\\frac{1}{4} = \\frac{9}{4}, 2\\frac{7}{9} = \\frac{25}{9}\$**), the square root disappears completely.\n'
            '• **Irrational Roots:** When the RHS is NOT a perfect square (2, 3, 5, 6, 7, 8, 10), **\$\\sqrt{q}\$** is an irrational number. Leave your exact answer in surd form like **\$x = -3 \\pm \\sqrt{7}\$** (and simplify surds like **\$\\sqrt{8} = 2\\sqrt{2}\$**)!',
        mathLinesLaTeX: [
          '\\text{Example 3: } (x + 3)^2 = 7 \\implies x + 3 = \\pm\\sqrt{7} \\implies x = \\mathbf{-3 \\pm \\sqrt{7}} \\; (\\approx -0.35 \\text{ or } -5.65)',
          '\\text{Surd Simplification: } (x + 10)^2 = 8 \\implies x = -10 \\pm \\sqrt{8} = \\mathbf{-10 \\pm 2\\sqrt{2}}',
        ],
      ),
      IrrationalRootsStep(
        stepNumber: 3,
        ruleUsed: 'Mixed-Number Guardrail (Exercise 3b Q17, Q22, Q24, Q25)',
        title: '3. Always Convert Mixed Numbers to Improper Fractions BEFORE Taking √!',
        description:
        '• **Common Trap:** Students sometimes think **\$\\sqrt{2\\frac{1}{4}} = \\sqrt{2}\\frac{1}{2}\$** — that is **WRONG**!\n'
            '• Always convert first: **\$2\\frac{1}{4} = \\frac{9}{4}\$**, then **\$\\sqrt{\\frac{9}{4}} = \\frac{\\sqrt{9}}{\\sqrt{4}} = \\frac{3}{2} = 1\\frac{1}{2}\$**!',
        mathLinesLaTeX: [
          '2\\frac{1}{4} = \\frac{9}{4} \\implies \\sqrt{2\\frac{1}{4}} = \\sqrt{\\frac{9}{4}} = \\mathbf{\\frac{3}{2}} \\; \\checkmark',
          '1\\frac{9}{16} = \\frac{25}{16} \\implies \\sqrt{1\\frac{9}{16}} = \\sqrt{\\frac{25}{16}} = \\mathbf{\\frac{5}{4}} \\; \\checkmark',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Section 3.2 Guide: } \\text{Equations with Irrational Roots } (x + p)^2 = q';

    return IrrationalRootsResult(
      toolMode: 3,
      ruleRecallTitle: 'Square-Root Method: Convert Mixed Numbers → Take ±√ → Isolate x!',
      ruleRecallBody:
      'This exact technique is the final half of **Completing the Square** (Subtopic 3) and the **Quadratic Formula** (Subtopic 4)!',
      givenSummaryItems: given,
      finalAnswersLaTeX: const {
        'Formula': '(x + p)^2 = q \\implies x = -p \\pm \\sqrt{q}',
        'Rational Case': 'q \\text{ is a perfect square}',
        'Irrational Case': 'q > 0 \\text{ is not a perfect square}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, const [
        '(x + p)^2 = q \\implies x = \\mathbf{-p \\pm \\sqrt{q}} \\quad (q \\ge 0) \\; \\checkmark',
      ]),
      steps: steps,
      canvasData: const IrrationalRootsCanvasData(
        totalSteps: 3,
        visualKind: IrrationalRootsVisualKind.conceptComparisonBoard,
        variableSymbol: 'x',
        centerValue: -3.0,
        jumpDistance: 2.6458,
        leftRootValue: -5.6458,
        rightRootValue: -0.3542,
        centerLabel: '-3',
        jumpLabel: '√7 (≈2.65)',
        leftRootLabel: '-3 - √7 (≈-5.65)',
        rightRootLabel: '-3 + √7 (≈-0.35)',
        isIrrational: true,
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Example 3: } (x + 3)^2 = 7 \\implies x = -3 \\pm \\sqrt{7}',
        card1Title: 'Rule',
        card1LaTeX: '(x + p)^2 = q',
        card2Title: 'Square Root',
        card2LaTeX: 'x + p = \\pm\\sqrt{q}',
        card3Title: 'Solution',
        card3LaTeX: 'x = -p \\pm \\sqrt{q}',
        bottomSummaryLaTeX:
        '\\text{Always include } \\pm \\text{ when taking the square root of both sides!}',
      ),
    );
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
}

class _Frac {
  final int num;
  final int den;

  const _Frac(this.num, this.den);

  factory _Frac.reduced(int n, int d) {
    if (d == 0) return const _Frac(0, 1);
    if (n == 0) return const _Frac(0, 1);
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
  final _Frac coeff; // Always non-negative
  final int radicand; // Square-free positive integer (1 if rational)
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
    if (isRational || radicand == 1) {
      return coeff.improperLaTeX;
    }
    final String top = coeff.num == 1
        ? '\\sqrt{$radicand}'
        : '${coeff.num}\\sqrt{$radicand}';
    return coeff.den == 1 ? top : '\\frac{$top}{${coeff.den}}';
  }

  String get plainLabel {
    if (isRational || radicand == 1) {
      return coeff.plainLabel;
    }
    final String top =
    coeff.num == 1 ? '√$radicand' : '${coeff.num}√$radicand';
    return coeff.den == 1 ? top : '$top/${coeff.den}';
  }
}