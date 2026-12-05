import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'sum_and_product_of_roots_models.dart';

class SumProductRootsLogic {
  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 3.5 & Exercise 3f)
  // ===========================================================================
  static const List<SumProductRootsPreset> examPresets = [
    // Textbook Worked Examples 10 & 11
    SumProductRootsPreset(
      chipLabel: "Example 10a: 5x² − 4x − 9 = 0 → 4/5 & −9/5",
      toolMode: 0,
      subOption: 0,
      varName: 'x',
      p1: "5",
      p2: "-4",
      p3: "-9",
    ),
    SumProductRootsPreset(
      chipLabel: "Example 10b: 2x² + 9x = 6 → −9/2 & −3",
      toolMode: 0,
      subOption: 1,
      varName: 'x',
      p1: "2x^2 + 9x",
      p2: "6",
    ),
    SumProductRootsPreset(
      chipLabel: "Example 11a: Sum = −5, Prod = 6 → x² + 5x + 6 = 0",
      toolMode: 1,
      varName: 'x',
      p1: "-5",
      p2: "6",
    ),
    SumProductRootsPreset(
      chipLabel: "Example 11b: Sum = 1.5, Prod = −1.2 → 10x² − 15x − 12 = 0",
      toolMode: 1,
      varName: 'x',
      p1: "1.5",
      p2: "-1.2",
    ),
    SumProductRootsPreset(
      chipLabel: "Derivation Guide: x² − (α + β)x + αβ = 0",
      toolMode: 4,
    ),

    // Exercise 3f Q1 (Find Sum & Product — Including Rearrangements!)
    SumProductRootsPreset(
      chipLabel: "Ex. 3f Q1a: 2x² − 10x + 7 = 0 → 5 & 7/2",
      toolMode: 0,
      subOption: 0,
      varName: 'x',
      p1: "2",
      p2: "-10",
      p3: "7",
    ),
    SumProductRootsPreset(
      chipLabel: "Ex. 3f Q1c: 4x² = 3x + 1 → 3/4 & −1/4",
      toolMode: 0,
      subOption: 1,
      varName: 'x',
      p1: "4x^2",
      p2: "3x + 1",
    ),
    SumProductRootsPreset(
      chipLabel: "Ex. 3f Q1d: y² + 5y = 1 → −5 & −1",
      toolMode: 0,
      subOption: 1,
      varName: 'y',
      p1: "y^2 + 5y",
      p2: "1",
    ),
    SumProductRootsPreset(
      chipLabel: "Ex. 3f Q1e: a(a − 1) = 5 → 1 & −5",
      toolMode: 0,
      subOption: 1,
      varName: 'a',
      p1: "a(a - 1)",
      p2: "5",
    ),
    SumProductRootsPreset(
      chipLabel: "Ex. 3f Q1f: x + 1/x = 3 → 3 & 1",
      toolMode: 0,
      subOption: 1,
      varName: 'x',
      p1: "x + 1/x",
      p2: "3",
    ),

    // Exercise 3f Q2 (Form Equations from Sum & Product)
    SumProductRootsPreset(
      chipLabel: "Ex. 3f Q2a: Sum = 3, Prod = 4 → x² − 3x + 4 = 0",
      toolMode: 1,
      varName: 'x',
      p1: "3",
      p2: "4",
    ),
    SumProductRootsPreset(
      chipLabel: "Ex. 3f Q2c: Sum = 3/2, Prod = −5/2 → 2x² − 3x − 5 = 0",
      toolMode: 1,
      varName: 'x',
      p1: "3/2",
      p2: "-5/2",
    ),
    SumProductRootsPreset(
      chipLabel: "Ex. 3f Q2d: Sum = −7/3, Prod = 0 → 3x² + 7x = 0",
      toolMode: 1,
      varName: 'x',
      p1: "-7/3",
      p2: "0",
    ),
    SumProductRootsPreset(
      chipLabel: "Ex. 3f Q2e: Sum = 0, Prod = −7 → x² − 7 = 0",
      toolMode: 1,
      varName: 'x',
      p1: "0",
      p2: "-7",
    ),
    SumProductRootsPreset(
      chipLabel: "Ex. 3f Q2f: Sum = 1.2, Prod = 0.8 → 5x² − 6x + 4 = 0",
      toolMode: 1,
      varName: 'x',
      p1: "1.2",
      p2: "0.8",
    ),

    // Mode 2 (Given Individual Roots α, β) & Mode 3 (WAEC Symmetric Functions)
    SumProductRootsPreset(
      chipLabel: "From Roots: α = 9, β = −1 → x² − 8x − 9 = 0",
      toolMode: 2,
      varName: 'x',
      p1: "9",
      p2: "-1",
    ),
    SumProductRootsPreset(
      chipLabel: "Fractional Roots: α = 2/3, β = −1/2 → 6x² − x − 2 = 0",
      toolMode: 2,
      varName: 'x',
      p1: "2/3",
      p2: "-1/2",
    ),
    SumProductRootsPreset(
      chipLabel: "WAEC Symmetric: 2x² − 5x + 1 = 0 → α² + β², 1/α + 1/β",
      toolMode: 3,
      varName: 'x',
      p1: "2",
      p2: "-5",
      p3: "1",
    ),
  ];

  // ===========================================================================
  // EXACT FRACTION PARSING, FORMATTING & FULL-STEP PROTOCOL HELPERS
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

  static int _lcm(int a, int b) => (a ~/ _gcd(a, b)) * b;

  static String _cleanVar(String raw) {
    final String s = raw.trim().replaceAll(RegExp(r'[^a-zA-Z]'), '');
    return s.isEmpty ? 'x' : s[0];
  }

  /// Parses an integer, common fraction (`3/2`, `-7/3`), mixed number
  /// (`1 1/2`), or finite decimal (`1.5`, `-1.2`, `0.8`) into an exact
  /// reduced [_Frac] while remembering its original display form so decimal or
  /// mixed-to-fraction conversion steps are printed explicitly!
  static _ParsedNum _parseExactNumber(String raw, String fieldName) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll('−', '-')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a value for $fieldName.');
    }

    // 1. Mixed number: e.g. "1 1/2", "-2 3/4"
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
      final _Frac f = _Frac.reduced(signedNum, denPart);
      final String origTex =
          '${isNeg ? "-" : ""}$wholeAbs\\frac{$numPart}{$denPart}';
      return _ParsedNum(
        frac: f,
        originalLaTeX: origTex,
        conversionLaTeX:
        '$origTex = ${isNeg ? "-" : ""}\\frac{$wholeAbs \\times $denPart + $numPart}{$denPart} = ${f.improperLaTeX}',
      );
    }

    // 2. Simple fraction: e.g. "3/2", "-5/2"
    final RegExp fracReg = RegExp(r'^([+-]?\d+)\s*/\s*([+-]?\d+)$');
    final RegExpMatch? fm = fracReg.firstMatch(s);
    if (fm != null) {
      final int n = int.parse(fm.group(1)!);
      final int d = int.parse(fm.group(2)!);
      if (d == 0) {
        throw FormatException('Denominator cannot be 0 in $fieldName.');
      }
      final _Frac f = _Frac.reduced(n, d);
      final bool reducedChanged = n.abs() != f.num.abs() || d.abs() != f.den;
      return _ParsedNum(
        frac: f,
        originalLaTeX: f.improperLaTeX,
        conversionLaTeX: reducedChanged
            ? '\\frac{$n}{$d} = ${f.improperLaTeX}'
            : null,
      );
    }

    // 3. Whole number
    final int? intVal = int.tryParse(s);
    if (intVal != null) {
      return _ParsedNum(
        frac: _Frac(intVal, 1),
        originalLaTeX: '$intVal',
      );
    }

    // 4. Finite decimal: e.g. "1.5", "-1.2", "0.8"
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
      final int signedRawNum = isNeg ? -numAbs : numAbs;
      final _Frac f = _Frac.reduced(signedRawNum, den);
      final String rawFracTex =
          '${isNeg ? "-" : ""}\\frac{$numAbs}{$den}';
      final String convTex = f.den == den
          ? '$s = ${f.improperLaTeX}'
          : '$s = $rawFracTex = ${f.improperLaTeX}';
      return _ParsedNum(
        frac: f,
        originalLaTeX: s,
        conversionLaTeX: convTex,
      );
    }

    throw FormatException(
      '"$raw" is not a valid number, fraction (e.g. 3/2), or decimal (e.g. 1.5) for $fieldName.',
    );
  }

  /// Formats `a*v^2 + b*v + c` cleanly in LaTeX for [_Frac] coefficients.
  static String formatQuadraticFracLaTeX(_Frac a, _Frac b, _Frac c, String v) {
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

  static String formatQuadraticFracPlain(_Frac a, _Frac b, _Frac c, String v) {
    final StringBuffer sb = StringBuffer();
    if (a.num != 0) {
      if (a.num == 1 && a.den == 1) {
        sb.write('$v²');
      } else if (a.num == -1 && a.den == 1) {
        sb.write('−$v²');
      } else {
        sb.write('${a.plainLabel}$v²');
      }
    }
    if (b.num != 0) {
      final String sign = b.num > 0
          ? (sb.isEmpty ? '' : ' + ')
          : (sb.isEmpty ? '−' : ' − ');
      final _Frac absB = b.abs();
      sb.write(
          '$sign${absB.num == 1 && absB.den == 1 ? "" : (absB.den > 1 ? "(${absB.plainLabel})" : absB.plainLabel)}$v');
    }
    if (c.num != 0) {
      final String sign = c.num > 0
          ? (sb.isEmpty ? '' : ' + ')
          : (sb.isEmpty ? '−' : ' − ');
      sb.write('$sign${c.abs().plainLabel}');
    }
    return sb.isEmpty ? '0' : sb.toString();
  }

  static String _buildFractionAddSubWork(_Frac a, _Frac b, bool isAdd) {
    final _Frac res = isAdd ? (a + b) : (a - b);
    final String op = isAdd ? '+' : '-';
    if (a.den == 1 && b.den == 1) {
      return '${a.num} $op (${b.num}) = \\mathbf{${res.fullDisplayLaTeX}}';
    }
    if (a.den == b.den) {
      final int topRes = isAdd ? (a.num + b.num) : (a.num - b.num);
      return '${a.improperLaTeX} $op \\left(${b.improperLaTeX}\\right) = \\frac{${a.num} $op (${b.num})}{${a.den}} = \\frac{$topRes}{${a.den}} = \\mathbf{${res.fullDisplayLaTeX}}';
    }
    final int lcd = _lcm(a.den, b.den);
    final int aScaled = a.num * (lcd ~/ a.den);
    final int bScaled = b.num * (lcd ~/ b.den);
    final int topRes = isAdd ? (aScaled + bScaled) : (aScaled - bScaled);
    return '${a.improperLaTeX} $op \\left(${b.improperLaTeX}\\right) = \\frac{$aScaled $op ($bScaled)}{$lcd} = \\frac{$topRes}{$lcd} = \\mathbf{${res.fullDisplayLaTeX}}';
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±|α|β)');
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
          case 'α':
            out.write('\\alpha ');
            break;
          case 'β':
            out.write('\\beta ');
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
        .replaceAll('α', '\\alpha ')
        .replaceAll('β', '\\beta ')
        .replaceAll('≠', ' \\neq ');
  }

  static String _ruleReasonToLaTeX(String reason) {
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±|α|β)');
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
        case 'α':
          out.write('\\alpha ');
          break;
        case 'β':
          out.write('\\beta ');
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
  /// line by line so young SS2 students can study every detail effortlessly.
  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<SumProductRootsStep> steps,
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

  // ===========================================================================
  // SMART REARRANGE PARSER (Handles 2x²+9x=6, a(a-1)=5, x+1/x=3, 4x²=3x+1!)
  // ===========================================================================

  static ({
  _Frac a,
  _Frac b,
  _Frac c,
  String v,
  List<SumProductRootsStep> rearrangeSteps,
  String origEquationPlain,
  }) _rearrangeEquationToStandard(
      String lhsRaw,
      String rhsRaw,
      String fallbackVar,
      ) {
    final String lhsClean = MathInputSanitizer.sanitize(lhsRaw)
        .replaceAll('²', '^2')
        .replaceAll('−', '-')
        .trim();
    final String rhsClean = MathInputSanitizer.sanitize(rhsRaw)
        .replaceAll('²', '^2')
        .replaceAll('−', '-')
        .trim();
    if (lhsClean.isEmpty || rhsClean.isEmpty) {
      throw const FormatException(
        'Please enter both the Left-Hand Side (LHS) and Right-Hand Side (RHS) of the equation.',
      );
    }

    final RegExpMatch? varMatch =
    RegExp(r'[a-zA-Z]').firstMatch('$lhsClean $rhsClean');
    final String v = varMatch != null ? varMatch.group(0)! : fallbackVar;

    final String lhsNoSpace = lhsClean.replaceAll(' ', '');
    final String rhsNoSpace = rhsClean.replaceAll(' ', '');

    // Special Textbook Pattern 1 (Ex. 3f Q1f): `x + k/x = m` or `p*x + k/x = m`
    final RegExp recipReg = RegExp(
      '^([+-]?\\d*)$v([+-]\\d+)/$v\$',
    );
    final RegExpMatch? rm = recipReg.firstMatch(lhsNoSpace);
    if (rm != null) {
      final String pStr = rm.group(1)!;
      final int pCoeff =
      (pStr.isEmpty || pStr == '+') ? 1 : (pStr == '-' ? -1 : int.parse(pStr));
      final int kConst = int.parse(rm.group(2)!);
      final _Frac rhsVal = _parseExactNumber(rhsClean, 'Right-Hand Side').frac;
      final _Frac a = _Frac(pCoeff, 1);
      final _Frac b = -rhsVal;
      final _Frac c = _Frac(kConst, 1);

      final String kSign = kConst >= 0 ? '+' : '-';
      final String origTex =
          '${pCoeff == 1 ? "" : "$pCoeff"}$v $kSign \\frac{${kConst.abs()}}{$v} = ${rhsVal.improperLaTeX}';
      final String mulTex =
          '${pCoeff == 1 ? "" : "$pCoeff"}$v^2 $kSign ${kConst.abs()} = ${rhsVal.improperLaTeX}$v';
      final String stdTex = '${formatQuadraticFracLaTeX(a, b, c, v)} = 0';

      return (
      a: a,
      b: b,
      c: c,
      v: v,
      origEquationPlain: '$lhsClean = $rhsClean',
      rearrangeSteps: [
        SumProductRootsStep(
          stepNumber: 1,
          ruleUsed: 'Clear the Denominator $v (Multiply Every Term by $v) & Make RHS = 0',
          title: 'Step 1: Multiply Through by **\$$v\$** and Rearrange → **\$$stdTex\$**!',
          description:
          '• Because **\$$v\$** appears in the denominator (**\$\\frac{${kConst.abs()}}{$v}\$**), multiply every single term on both sides by **\$$v\$** (noting **\$$v \\neq 0\$**).\n'
              '• Then move **\$${rhsVal.improperLaTeX}$v\$** across **=** so the Right-Hand Side is **0**:',
          mathLinesLaTeX: [
            origTex,
            '$v \\times \\left(${pCoeff == 1 ? "" : "$pCoeff"}$v\\right) $kSign $v \\times \\frac{${kConst.abs()}}{$v} = $v \\times ${rhsVal.improperLaTeX}',
            mulTex,
            '\\mathbf{$stdTex}',
          ],
          isRuleRecall: true,
        ),
      ],
      );
    }

    // Special Textbook Pattern 2 (Ex. 3f Q1e): `a(a - 1) = 5` or `m*v(p*v + q) = rhs`
    final RegExp factorReg = RegExp(
      '^([+-]?\\d*)$v\\(([+-]?\\d*)$v([+-]\\d+)\\)\$',
    );
    final RegExpMatch? fm = factorReg.firstMatch(lhsNoSpace);
    if (fm != null) {
      final String mStr = fm.group(1)!;
      final int mVal =
      (mStr.isEmpty || mStr == '+') ? 1 : (mStr == '-' ? -1 : int.parse(mStr));
      final String pStr = fm.group(2)!;
      final int pVal =
      (pStr.isEmpty || pStr == '+') ? 1 : (pStr == '-' ? -1 : int.parse(pStr));
      final int qVal = int.parse(fm.group(3)!);
      final _Frac rhsVal = _parseExactNumber(rhsClean, 'Right-Hand Side').frac;

      final _Frac a = _Frac(mVal * pVal, 1);
      final _Frac b = _Frac(mVal * qVal, 1);
      final _Frac c = -rhsVal;

      final String expandedLhs =
      formatQuadraticFracLaTeX(a, b, const _Frac(0, 1), v);
      final String stdTex = '${formatQuadraticFracLaTeX(a, b, c, v)} = 0';

      return (
      a: a,
      b: b,
      c: c,
      v: v,
      origEquationPlain: '$lhsClean = $rhsClean',
      rearrangeSteps: [
        SumProductRootsStep(
          stepNumber: 1,
          ruleUsed: 'Expand Brackets & Move All Terms to One Side (RHS = 0)',
          title: 'Step 1: Expand **$lhsClean** and Move **${rhsVal.plainLabel}** → **\$$stdTex\$**!',
          description:
          '• First expand the bracket on the Left-Hand Side by multiplying each term inside by **\$${mVal == 1 ? "" : "$mVal"}$v\$**.\n'
              '• Then move **\$${rhsVal.improperLaTeX}\$** to the LHS (flipping its sign) so RHS = **0**:',
          mathLinesLaTeX: [
            '$lhsClean = ${rhsVal.improperLaTeX}',
            '$expandedLhs = ${rhsVal.improperLaTeX}',
            '\\mathbf{$stdTex}',
          ],
          isRuleRecall: true,
        ),
      ],
      );
    }

    // General Polynomial Rearrangement: parse both LHS and RHS polynomials
    final lhsPoly = _parsePolySide(lhsNoSpace, v, 'Left-Hand Side (LHS)');
    final rhsPoly = _parsePolySide(rhsNoSpace, v, 'Right-Hand Side (RHS)');

    _Frac netA = lhsPoly.a - rhsPoly.a;
    _Frac netB = lhsPoly.b - rhsPoly.b;
    _Frac netC = lhsPoly.c - rhsPoly.c;

    if (netA.num == 0) {
      throw FormatException(
        'After moving all terms to one side, the $v² terms cancel out (a = 0)! Please enter a quadratic equation.',
      );
    }

    if (netA.num < 0) {
      netA = -netA;
      netB = -netB;
      netC = -netC;
    }

    final String lhsTex =
    formatQuadraticFracLaTeX(lhsPoly.a, lhsPoly.b, lhsPoly.c, v);
    final String rhsTex =
    formatQuadraticFracLaTeX(rhsPoly.a, rhsPoly.b, rhsPoly.c, v);
    final String stdTex = '${formatQuadraticFracLaTeX(netA, netB, netC, v)} = 0';

    return (
    a: netA,
    b: netB,
    c: netC,
    v: v,
    origEquationPlain: '$lhsClean = $rhsClean',
    rearrangeSteps: [
      SumProductRootsStep(
        stepNumber: 1,
        ruleUsed: 'Rearrange into Standard Form a$v² + b$v + c = 0 (RHS Must Be 0!)',
        title: 'Step 1: Move All Terms to One Side → **\$$stdTex\$**!',
        description:
        '• Before reading the sum and product of roots, every term must be on one side with **0** on the Right-Hand Side (and positive **\$$v^2\$** term):',
        mathLinesLaTeX: [
          '$lhsTex = $rhsTex',
          '\\mathbf{$stdTex}',
        ],
        isRuleRecall: true,
      ),
    ],
    );
  }

  static ({_Frac a, _Frac b, _Frac c}) _parsePolySide(
      String noSpace,
      String v,
      String label,
      ) {
    if (noSpace == '0') {
      return (
      a: const _Frac(0, 1),
      b: const _Frac(0, 1),
      c: const _Frac(0, 1),
      );
    }
    String tokenized = noSpace.replaceAll('-', '+-');
    if (tokenized.startsWith('+')) tokenized = tokenized.substring(1);
    final List<String> terms =
    tokenized.split('+').where((t) => t.isNotEmpty).toList();

    _Frac a = const _Frac(0, 1);
    _Frac b = const _Frac(0, 1);
    _Frac c = const _Frac(0, 1);

    for (final String term in terms) {
      if (term.endsWith('$v^2')) {
        final String pref = term.substring(0, term.length - 3);
        if (pref.isEmpty || pref == '+') {
          a = a + const _Frac(1, 1);
        } else if (pref == '-') {
          a = a - const _Frac(1, 1);
        } else {
          a = a + _parseExactNumber(pref, label).frac;
        }
      } else if (term.endsWith(v)) {
        final String pref = term.substring(0, term.length - 1);
        if (pref.isEmpty || pref == '+') {
          b = b + const _Frac(1, 1);
        } else if (pref == '-') {
          b = b - const _Frac(1, 1);
        } else {
          b = b + _parseExactNumber(pref, label).frac;
        }
      } else {
        c = c + _parseExactNumber(term, label).frac;
      }
    }
    return (a: a, b: b, c: c);
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================

  static SumProductRootsResult solve({
    required int toolMode,
    int subOption = 0,
    String varNameRaw = 'x',
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
  }) {
    try {
      final String v = _cleanVar(varNameRaw);
      switch (toolMode) {
        case 0:
          if (subOption == 1) {
            final rearranged =
            _rearrangeEquationToStandard(p1Raw, p2Raw, v);
            return _solveEquationToSumProduct(
              a: rearranged.a,
              b: rearranged.b,
              c: rearranged.c,
              v: rearranged.v,
              prefixSteps: rearranged.rearrangeSteps,
              extraGiven: ['Original equation: ${rearranged.origEquationPlain}'],
            );
          }
          return _solveEquationToSumProduct(
            a: _parseExactNumber(p1Raw, 'Coefficient of $v² (a)').frac,
            b: _parseExactNumber(p2Raw, 'Coefficient of $v (b)').frac,
            c: _parseExactNumber(p3Raw, 'Constant term (c)').frac,
            v: v,
          );
        case 1:
          return _solveSumProductToEquation(
            sumParsed: _parseExactNumber(p1Raw, 'Sum of roots (α + β)'),
            prodParsed: _parseExactNumber(p2Raw, 'Product of roots (αβ)'),
            v: v,
          );
        case 2:
          return _solveRootsToEquation(
            alphaParsed: _parseExactNumber(p1Raw, 'First root (α)'),
            betaParsed: _parseExactNumber(p2Raw, 'Second root (β)'),
            v: v,
          );
        case 3:
          return _solveSymmetricFunctions(
            a: _parseExactNumber(p1Raw, 'Coefficient of $v² (a)').frac,
            b: _parseExactNumber(p2Raw, 'Coefficient of $v (b)').frac,
            c: _parseExactNumber(p3Raw, 'Constant term (c)').frac,
            v: v,
          );
        case 4:
          return _solveConceptDerivationGuide();
        default:
          return SumProductRootsResult.error(
            toolMode: toolMode,
            message: 'Unknown Sum & Product of Roots tool mode.',
          );
      }
    } catch (e) {
      return SumProductRootsResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: EQUATION → FIND SUM (α + β) & PRODUCT (αβ) (EXAMPLE 10 & EX. 3f Q1)
  // ===========================================================================

  static SumProductRootsResult _solveEquationToSumProduct({
    required _Frac a,
    required _Frac b,
    required _Frac c,
    required String v,
    List<SumProductRootsStep> prefixSteps = const [],
    List<String> extraGiven = const [],
  }) {
    if (a.num == 0) {
      throw FormatException(
        'The coefficient of $v² (a) cannot be 0 in a quadratic equation!',
      );
    }

    final String stdEqTex = '${formatQuadraticFracLaTeX(a, b, c, v)} = 0';
    final String stdEqPlain = '${formatQuadraticFracPlain(a, b, c, v)} = 0';

    final _Frac bOverA = b / a;
    final _Frac cOverA = c / a;
    final _Frac sumRoots = -bOverA; // α + β = -b / a
    final _Frac prodRoots = cOverA; // αβ = c / a

    final String monicEqTex =
        '${formatQuadraticFracLaTeX(const _Frac(1, 1), bOverA, cOverA, v)} = 0';
    final String monicEqPlain =
        '${formatQuadraticFracPlain(const _Frac(1, 1), bOverA, cOverA, v)} = 0';

    final List<String> given = [
      ...extraGiven,
      'Standard quadratic equation: $stdEqPlain',
      'Coefficients: a = ${a.plainLabel}, b = ${b.plainLabel}, c = ${c.plainLabel}',
      'Target: Find sum of roots (α + β) and product of roots (αβ) without solving for individual roots',
    ];

    final List<SumProductRootsStep> steps = List.of(prefixSteps);
    int stepNum = steps.length + 1;

    // Step A: Divide throughout by a (exact Example 10 textbook method!)
    final int divStepIdx = stepNum;
    if (!(a.num == 1 && a.den == 1)) {
      steps.add(SumProductRootsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Textbook Method (Example 10): Divide Throughout by a = ${a.plainLabel}',
        title: 'Step ${stepNum - 1}: Divide Every Term by **\$${a.improperLaTeX}\$** → **\$$monicEqTex\$**!',
        description:
        '• To compare directly with the reference form **\$$v^2 - (\\alpha + \\beta)$v + \\alpha\\beta = 0\$**, the coefficient of **\$$v^2\$** MUST be **1**.\n'
            '• Divide every term on both sides by **\$a = ${a.improperLaTeX}\$**:',
        mathLinesLaTeX: [
          stdEqTex,
          '\\frac{${a.improperLaTeX}$v^2}{${a.improperLaTeX}} + \\frac{${b.improperLaTeX}$v}{${a.improperLaTeX}} + \\frac{${c.improperLaTeX}}{${a.improperLaTeX}} = \\frac{0}{${a.improperLaTeX}}',
          '\\mathbf{$monicEqTex}',
        ],
        isRuleRecall: steps.isEmpty,
      ));
    } else {
      steps.add(SumProductRootsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Coefficient of $v² Is Already 1 (Monic Form Ready!)',
        title: 'Step ${stepNum - 1}: Confirm Coefficient of **\$$v^2\$** Is **1** (**\$$monicEqTex\$**)!',
        description:
        '• Since **\$a = 1\$**, the equation is already in the monic form **\$$v^2 - (\\alpha + \\beta)$v + \\alpha\\beta = 0\$**!',
        mathLinesLaTeX: [
          '\\mathbf{$monicEqTex}',
        ],
        isRuleRecall: steps.isEmpty,
      ));
    }

    // Step B: Compare term-by-term with v² − (α + β)v + αβ = 0 (Watch the MINUS sign!)
    final int compareStepIdx = stepNum;
    steps.add(SumProductRootsStep(
      stepNumber: stepNum++,
      ruleUsed: 'Compare with $v² − (α + β)$v + αβ = 0 (Watch the Minus Sign!)',
      title: 'Step ${stepNum - 1}: Match Coefficients → **\$\\alpha + \\beta = ${sumRoots.improperLaTeX}\$** and **\$\\alpha\\beta = ${prodRoots.improperLaTeX}\$** ✓!',
      description:
      '• Match **\$$monicEqTex\$** term-by-term with **\$$v^2 - (\\alpha + \\beta)$v + \\alpha\\beta = 0\$**:\n'
          '  – **Coefficient of \$$v\$:** **\$-(\\alpha + \\beta) = ${bOverA.improperLaTeX}\$** → multiply by **−1** to flip the sign → **\$\\alpha + \\beta = ${sumRoots.fullDisplayLaTeX}\$**!\n'
          '  – **Constant term:** **\$\\alpha\\beta = ${prodRoots.fullDisplayLaTeX}\$** *(keeps its exact sign!)*',
      mathLinesLaTeX: [
        '\\text{Compare } $monicEqTex \\text{ with } $v^2 - (\\alpha + \\beta)$v + \\alpha\\beta = 0:',
        '-(\\alpha + \\beta) = ${bOverA.improperLaTeX} \\implies \\alpha + \\beta = -\\left(${bOverA.improperLaTeX}\\right) = \\mathbf{${sumRoots.fullDisplayLaTeX}}',
        '\\alpha\\beta = \\mathbf{${prodRoots.fullDisplayLaTeX}}',
      ],
    ));

    // Step C: Direct Formula Verification (Vieta's Formulas: α + β = -b/a, αβ = c/a)
    final int checkStepIdx = stepNum;
    steps.add(SumProductRootsStep(
      stepNumber: stepNum++,
      ruleUsed: 'Quick Formula Cross-Check: α + β = −b/a and αβ = c/a',
      title: 'Step ${stepNum - 1}: Verify Using Direct Formulas **\$\\alpha + \\beta = -\\frac{b}{a}\$** & **\$\\alpha\\beta = \\frac{c}{a}\$** ✓!',
      description:
      '• Double-check both answers immediately using the shortcut formulas with **\$a = ${a.improperLaTeX}, \\; b = ${b.improperLaTeX}, \\; c = ${c.improperLaTeX}\$**:',
      mathLinesLaTeX: [
        '\\text{Sum of roots: } \\alpha + \\beta = -\\frac{b}{a} = -\\frac{${b.improperLaTeX}}{${a.improperLaTeX}} = \\mathbf{${sumRoots.fullDisplayLaTeX}} \\; \\checkmark',
        '\\text{Product of roots: } \\alpha\\beta = \\frac{c}{a} = \\frac{${c.improperLaTeX}}{${a.improperLaTeX}} = \\mathbf{${prodRoots.fullDisplayLaTeX}} \\; \\checkmark',
      ],
    ));

    final String hTex =
        '\\textbf{Sum \\& Product of Roots: } $stdEqTex \\implies \\alpha + \\beta = \\mathbf{${sumRoots.improperLaTeX}}, \\; \\alpha\\beta = \\mathbf{${prodRoots.improperLaTeX}}';

    return SumProductRootsResult(
      toolMode: 0,
      ruleRecallTitle: 'Watch the Minus Sign in x² − (α + β)x + αβ = 0!',
      ruleRecallBody:
      'When comparing with **\$$v^2 - (\\alpha + \\beta)$v + \\alpha\\beta = 0\$** (or using **\$\\alpha + \\beta = -\\frac{b}{a}\$**), the **sum of roots** ALWAYS flips the sign of **\$\\frac{b}{a}\$**, while the **product of roots** (**\$\\frac{c}{a}\$**) keeps its sign!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Monic Form (÷ a)': monicEqTex,
        'Sum of Roots (α + β)': '\\mathbf{${sumRoots.fullDisplayLaTeX}}',
        'Product of Roots (αβ)': '\\mathbf{${prodRoots.fullDisplayLaTeX}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\text{Sum of roots } (\\alpha + \\beta) = \\mathbf{${sumRoots.fullDisplayLaTeX}}, \\quad \\text{Product of roots } (\\alpha\\beta) = \\mathbf{${prodRoots.fullDisplayLaTeX}}',
      ]),
      steps: steps,
      canvasData: SumProductCanvasData(
        totalSteps: steps.length,
        visualKind: SumProductVisualKind.equationToVietaBridgeBoard,
        variableSymbol: v,
        standardEqPlain: stdEqPlain,
        monicEqPlain: monicEqPlain,
        sumPlain: sumRoots.plainLabel,
        productPlain: prodRoots.plainLabel,
        stage1HighlightSteps: [1, divStepIdx],
        stage2HighlightSteps: [compareStepIdx],
        stage3HighlightSteps: [checkStepIdx],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Divide by } a = ${a.improperLaTeX} \\implies $monicEqTex \\implies \\alpha+\\beta = ${sumRoots.improperLaTeX}, \\; \\alpha\\beta = ${prodRoots.improperLaTeX}',
        card1Title: 'Monic Form',
        card1LaTeX: monicEqTex,
        card2Title: 'Sum (α + β)',
        card2LaTeX: '\\mathbf{${sumRoots.improperLaTeX}}',
        card3Title: 'Product (αβ)',
        card3LaTeX: '\\mathbf{${prodRoots.improperLaTeX}}',
        bottomSummaryLaTeX:
        '\\alpha + \\beta = \\mathbf{${sumRoots.fullDisplayLaTeX}} \\quad | \\quad \\alpha\\beta = \\mathbf{${prodRoots.fullDisplayLaTeX}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: GIVEN SUM (α + β) & PRODUCT (αβ) → FORM ax² + bx + c = 0 (EX. 11)
  // ===========================================================================

  static SumProductRootsResult _solveSumProductToEquation({
    required _ParsedNum sumParsed,
    required _ParsedNum prodParsed,
    required String v,
    List<SumProductRootsStep> prefixSteps = const [],
    List<String> extraGiven = const [],
    String alphaPlain = '',
    String betaPlain = '',
    int reportToolMode = 1,
  }) {
    final _Frac sumF = sumParsed.frac;
    final _Frac prodF = prodParsed.frac;

    final List<String> given = [
      ...extraGiven,
      'Sum of roots: (α + β) = ${sumF.plainLabel}',
      'Product of roots: αβ = ${prodF.plainLabel}',
      'Target: Form the quadratic equation in integer form a$v² + b$v + c = 0',
    ];

    final List<SumProductRootsStep> steps = List.of(prefixSteps);
    int stepNum = steps.length + 1;

    // Step 1 (optional): Convert decimals or mixed numbers into exact reduced fractions
    final List<String> convLines = [];
    if (sumParsed.conversionLaTeX != null) {
      convLines.add('\\alpha + \\beta: \\; ${sumParsed.conversionLaTeX}');
    }
    if (prodParsed.conversionLaTeX != null) {
      convLines.add('\\alpha\\beta: \\; ${prodParsed.conversionLaTeX}');
    }
    if (convLines.isNotEmpty) {
      steps.add(SumProductRootsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Convert Decimals / Mixed Numbers into Exact Reduced Fractions',
        title: 'Step ${stepNum - 1}: Express Sum & Product as Exact Fractions!',
        description:
        '• Writing decimals or mixed numbers as reduced fractions makes clearing denominators exact and error-free:',
        mathLinesLaTeX: convLines,
        isRuleRecall: steps.isEmpty,
      ));
    }

    // Step 2: Substitute (α + β) and αβ into v² − (α + β)v + αβ = 0
    final int subStepIdx = stepNum;
    final _Frac negSum = -sumF;
    final String rawSubTex =
        '$v^2 - \\left(${sumF.improperLaTeX}\\right)$v + \\left(${prodF.improperLaTeX}\\right) = 0';
    final String cleanMonicTex =
        '${formatQuadraticFracLaTeX(const _Frac(1, 1), negSum, prodF, v)} = 0';
    final String cleanMonicPlain =
        '${formatQuadraticFracPlain(const _Frac(1, 1), negSum, prodF, v)} = 0';

    steps.add(SumProductRootsStep(
      stepNumber: stepNum++,
      ruleUsed: 'Substitute Into Equation (1): $v² − (α + β)$v + αβ = 0',
      title: 'Step ${stepNum - 1}: Substitute Into **\$$v^2 - (\\alpha + \\beta)$v + \\alpha\\beta = 0\$** and Simplify Signs!',
      description:
      '• Put brackets around **\$(\\alpha + \\beta)\$** and **\$\\alpha\\beta\$** when substituting so negative signs are handled cleanly${sumF.num < 0 ? " (remember: **\$ -(-${sumF.abs().improperLaTeX}) = +${sumF.abs().improperLaTeX}\$**!)" : ""}:',
      mathLinesLaTeX: [
        '$v^2 - (\\alpha + \\beta)$v + \\alpha\\beta = 0',
        rawSubTex,
        '\\mathbf{$cleanMonicTex}',
      ],
      isRuleRecall: steps.isEmpty,
    ));

    // Step 3: Clear denominators by multiplying throughout by LCM(den1, den2)
    final int lcm = _lcm(negSum.den, prodF.den);
    final int intA = lcm;
    final int intB = negSum.num * (lcm ~/ negSum.den);
    final int intC = prodF.num * (lcm ~/ prodF.den);

    final String finalEqTex =
        '${formatQuadraticFracLaTeX(_Frac(intA, 1), _Frac(intB, 1), _Frac(intC, 1), v)} = 0';
    final String finalEqPlain =
        '${formatQuadraticFracPlain(_Frac(intA, 1), _Frac(intB, 1), _Frac(intC, 1), v)} = 0';

    final int clearStepIdx = stepNum;
    if (lcm > 1) {
      steps.add(SumProductRootsStep(
        stepNumber: stepNum++,
        ruleUsed: 'Clear Fractions by Multiplying Throughout by LCM = $lcm',
        title: 'Step ${stepNum - 1}: Multiply Every Term by **LCM = $lcm** → **\$$finalEqTex\$** ✓!',
        description:
        '• The denominators are **${negSum.den}** and **${prodF.den}**, whose Least Common Multiple (LCM) is **$lcm**.\n'
            '• Multiply every term on both sides by **$lcm** to obtain clean whole-number coefficients **\$a$v^2 + b$v + c = 0\$**:',
        mathLinesLaTeX: [
          '$lcm \\times $v^2 + $lcm \\times \\left(${negSum.improperLaTeX}$v\\right) + $lcm \\times \\left(${prodF.improperLaTeX}\\right) = $lcm \\times 0',
          '\\therefore \\; \\mathbf{$finalEqTex}',
        ],
      ));
    }

    // Step 4: Instant Reverse Check (Verify -b/a = α+β and c/a = αβ!)
    final int verifyStepIdx = stepNum;
    steps.add(SumProductRootsStep(
      stepNumber: stepNum++,
      ruleUsed: 'Verification Check: Confirm −b/a = α + β and c/a = αβ',
      title: 'Step ${stepNum - 1}: Verify **\$a = $intA, \\; b = $intB, \\; c = $intC\$** Reproduces the Exact Given Sum & Product ✓!',
      description:
      '• Quick exam verification — check both formulas on our final equation **\$$finalEqTex\$**:',
      mathLinesLaTeX: [
        '\\text{Check Sum: } -\\frac{b}{a} = -\\frac{$intB}{$intA} = ${sumF.improperLaTeX} \\; \\checkmark',
        '\\text{Check Product: } \\frac{c}{a} = \\frac{$intC}{$intA} = ${prodF.improperLaTeX} \\; \\checkmark',
      ],
    ));

    final String hTex =
        '\\textbf{Form Quadratic Equation: } \\alpha + \\beta = ${sumF.improperLaTeX}, \\; \\alpha\\beta = ${prodF.improperLaTeX} \\implies \\mathbf{$finalEqTex}';

    return SumProductRootsResult(
      toolMode: reportToolMode,
      ruleRecallTitle: 'Forming a Quadratic Equation: x² − (Sum)x + (Product) = 0!',
      ruleRecallBody:
      'Substitute **\$(\\alpha + \\beta)\$** and **\$\\alpha\\beta\$** inside brackets into **\$$v^2 - (\\alpha + \\beta)$v + \\alpha\\beta = 0\$**, simplify any double negatives, and multiply by the LCM of denominators to get integer form **\$a$v^2 + b$v + c = 0\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Monic Form': cleanMonicTex,
        'Integer Form (a$v² + b$v + c = 0)': '\\mathbf{$finalEqTex}',
        'Coefficients (a, b, c)': 'a = $intA, \\; b = $intB, \\; c = $intC',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\text{Required equation: } \\mathbf{$finalEqTex}',
      ]),
      steps: steps,
      canvasData: SumProductCanvasData(
        totalSteps: steps.length,
        visualKind: SumProductVisualKind.vietaToEquationBuilderBoard,
        variableSymbol: v,
        standardEqPlain: finalEqPlain,
        monicEqPlain: cleanMonicPlain,
        sumPlain: sumF.plainLabel,
        productPlain: prodF.plainLabel,
        rootAlphaPlain: alphaPlain,
        rootBetaPlain: betaPlain,
        lcmMultiplierPlain: lcm > 1 ? '× $lcm' : 'Already Integer',
        stage1HighlightSteps: [1, subStepIdx],
        stage2HighlightSteps: [clearStepIdx],
        stage3HighlightSteps: [verifyStepIdx],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '$cleanMonicTex ${lcm > 1 ? "\\xrightarrow{\\times $lcm} \\mathbf{$finalEqTex}" : ""}',
        card1Title: 'Sum (α + β)',
        card1LaTeX: sumF.improperLaTeX,
        card2Title: 'Product (αβ)',
        card2LaTeX: prodF.improperLaTeX,
        card3Title: 'Quadratic Equation',
        card3LaTeX: '\\mathbf{$finalEqTex}',
        bottomSummaryLaTeX:
        '\\therefore \\; \\mathbf{$finalEqTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: GIVEN TWO INDIVIDUAL ROOTS α & β → FORM ax² + bx + c = 0
  // ===========================================================================

  static SumProductRootsResult _solveRootsToEquation({
    required _ParsedNum alphaParsed,
    required _ParsedNum betaParsed,
    required String v,
  }) {
    final _Frac alpha = alphaParsed.frac;
    final _Frac beta = betaParsed.frac;
    final _Frac sumF = alpha + beta;
    final _Frac prodF = alpha * beta;

    final String sumWorkTex = _buildFractionAddSubWork(alpha, beta, true);
    final String prodWorkTex = (alpha.den == 1 && beta.den == 1)
        ? '(${alpha.num}) \\times (${beta.num}) = \\mathbf{${prodF.fullDisplayLaTeX}}'
        : '${alpha.improperLaTeX} \\times \\left(${beta.improperLaTeX}\\right) = \\frac{${alpha.num} \\times (${beta.num})}{${alpha.den} \\times ${beta.den}} = \\frac{${alpha.num * beta.num}}{${alpha.den * beta.den}} = \\mathbf{${prodF.fullDisplayLaTeX}}';

    final SumProductRootsStep calcStep = SumProductRootsStep(
      stepNumber: 1,
      ruleUsed: 'Compute Sum (α + β) and Product (αβ) from the Given Roots',
      title: 'Step 1: Compute **\$\\alpha + \\beta = ${sumF.improperLaTeX}\$** and **\$\\alpha\\beta = ${prodF.improperLaTeX}\$**!',
      description:
      '• Given individual roots **\$\\alpha = ${alpha.improperLaTeX}\$** and **\$\\beta = ${beta.improperLaTeX}\$**, add them to find **\$\\alpha + \\beta\$** and multiply them to find **\$\\alpha\\beta\$**:',
      mathLinesLaTeX: [
        if (alphaParsed.conversionLaTeX != null) alphaParsed.conversionLaTeX!,
        if (betaParsed.conversionLaTeX != null) betaParsed.conversionLaTeX!,
        '\\text{Sum } (\\alpha + \\beta) = $sumWorkTex',
        '\\text{Product } (\\alpha\\beta) = $prodWorkTex',
      ],
      isRuleRecall: true,
    );

    return _solveSumProductToEquation(
      sumParsed: _ParsedNum(
        frac: sumF,
        originalLaTeX: sumF.improperLaTeX,
      ),
      prodParsed: _ParsedNum(
        frac: prodF,
        originalLaTeX: prodF.improperLaTeX,
      ),
      v: v,
      prefixSteps: [calcStep],
      extraGiven: [
        'Given roots: α = ${alpha.plainLabel} and β = ${beta.plainLabel}',
      ],
      alphaPlain: alpha.plainLabel,
      betaPlain: beta.plainLabel,
      reportToolMode: 2,
    );
  }

  // ===========================================================================
  // MODE 3: SYMMETRIC FUNCTIONS OF ROOTS (WAEC EXTENSION)
  // ===========================================================================

  static SumProductRootsResult _solveSymmetricFunctions({
    required _Frac a,
    required _Frac b,
    required _Frac c,
    required String v,
  }) {
    if (a.num == 0) {
      throw FormatException(
        'The coefficient of $v² (a) cannot be 0 in a quadratic equation!',
      );
    }

    final _Frac s = -b / a; // α + β
    final _Frac p = c / a; // αβ
    final _Frac sSq = s * s; // (α + β)²
    final _Frac twoP = p * const _Frac(2, 1);
    final _Frac fourP = p * const _Frac(4, 1);

    final _Frac alphaSqPlusBetaSq = sSq - twoP; // α² + β² = (α + β)² - 2αβ
    final _Frac diffSq = sSq - fourP; // (α - β)² = (α + β)² - 4αβ
    final bool hasNonZeroProd = p.num != 0;
    final _Frac? recipSum = hasNonZeroProd ? (s / p) : null;
    final _Frac? ratioSum = hasNonZeroProd ? (alphaSqPlusBetaSq / p) : null;

    final String stdEqTex = '${formatQuadraticFracLaTeX(a, b, c, v)} = 0';
    final String stdEqPlain = '${formatQuadraticFracPlain(a, b, c, v)} = 0';

    final List<String> given = [
      'Quadratic equation: $stdEqPlain (with roots α and β)',
      'Coefficients: a = ${a.plainLabel}, b = ${b.plainLabel}, c = ${c.plainLabel}',
      'Goal: Evaluate symmetric expressions in α and β WITHOUT solving for α and β individually',
    ];

    final List<SumProductRootsStep> steps = [
      SumProductRootsStep(
        stepNumber: 1,
        ruleUsed: 'Vieta’s Formulas: α + β = −b/a and αβ = c/a',
        title: 'Step 1: Find Base Values **\$\\alpha + \\beta = ${s.improperLaTeX}\$** and **\$\\alpha\\beta = ${p.improperLaTeX}\$**!',
        description:
        '• Every symmetric function of **α** and **β** can be rewritten purely in terms of **\$(\\alpha + \\beta)\$** and **\$\\alpha\\beta\$**:',
        mathLinesLaTeX: [
          '\\alpha + \\beta = -\\frac{b}{a} = -\\frac{${b.improperLaTeX}}{${a.improperLaTeX}} = \\mathbf{${s.fullDisplayLaTeX}}',
          '\\alpha\\beta = \\frac{c}{a} = \\frac{${c.improperLaTeX}}{${a.improperLaTeX}} = \\mathbf{${p.fullDisplayLaTeX}}',
        ],
        isRuleRecall: true,
      ),
      SumProductRootsStep(
        stepNumber: 2,
        ruleUsed: 'Identity 1: α² + β² = (α + β)² − 2αβ',
        title: 'Step 2: Evaluate **\$\\alpha^2 + \\beta^2 = ${alphaSqPlusBetaSq.improperLaTeX}\$**!',
        description:
        '• Since **\$(\\alpha + \\beta)^2 = \\alpha^2 + 2\\alpha\\beta + \\beta^2\$**, subtracting **\$2\\alpha\\beta\$** from both sides isolates **\$\\alpha^2 + \\beta^2\$**:',
        mathLinesLaTeX: [
          '\\alpha^2 + \\beta^2 = (\\alpha + \\beta)^2 - 2\\alpha\\beta',
          '\\alpha^2 + \\beta^2 = \\left(${s.improperLaTeX}\\right)^2 - 2\\left(${p.improperLaTeX}\\right)',
          '\\alpha^2 + \\beta^2 = ${_buildFractionAddSubWork(sSq, twoP, false)}',
        ],
      ),
      SumProductRootsStep(
        stepNumber: 3,
        ruleUsed: 'Identity 2: (α − β)² = (α + β)² − 4αβ',
        title: 'Step 3: Evaluate **\$(\\alpha - \\beta)^2 = ${diffSq.improperLaTeX}\$**!',
        description:
        '• Expanding **\$(\\alpha - \\beta)^2 = \\alpha^2 - 2\\alpha\\beta + \\beta^2 = (\\alpha + \\beta)^2 - 4\\alpha\\beta\$**:',
        mathLinesLaTeX: [
          '(\\alpha - \\beta)^2 = (\\alpha + \\beta)^2 - 4\\alpha\\beta',
          '(\\alpha - \\beta)^2 = \\left(${s.improperLaTeX}\\right)^2 - 4\\left(${p.improperLaTeX}\\right)',
          '(\\alpha - \\beta)^2 = ${_buildFractionAddSubWork(sSq, fourP, false)}',
        ],
      ),
      if (hasNonZeroProd)
        SumProductRootsStep(
          stepNumber: 4,
          ruleUsed: 'Identities 3 & 4: Reciprocal Sum (1/α + 1/β) & Ratio Sum (α/β + β/α)',
          title: 'Step 4: Evaluate **\$\\frac{1}{\\alpha} + \\frac{1}{\\beta} = ${recipSum!.improperLaTeX}\$** and **\$\\frac{\\alpha}{\\beta} + \\frac{\\beta}{\\alpha} = ${ratioSum!.improperLaTeX}\$** ✓!',
          description:
          '• Combine each pair of fractions over the common denominator **\$\\alpha\\beta\$** and substitute our values from Steps 1 & 2:',
          mathLinesLaTeX: [
            '\\frac{1}{\\alpha} + \\frac{1}{\\beta} = \\frac{\\beta + \\alpha}{\\alpha\\beta} = \\frac{\\alpha + \\beta}{\\alpha\\beta} = \\frac{${s.improperLaTeX}}{${p.improperLaTeX}} = \\mathbf{${recipSum.fullDisplayLaTeX}}',
            '\\frac{\\alpha}{\\beta} + \\frac{\\beta}{\\alpha} = \\frac{\\alpha^2 + \\beta^2}{\\alpha\\beta} = \\frac{${alphaSqPlusBetaSq.improperLaTeX}}{${p.improperLaTeX}} = \\mathbf{${ratioSum.fullDisplayLaTeX}}',
          ],
        )
      else
        const SumProductRootsStep(
          stepNumber: 4,
          ruleUsed: 'Zero Product Guardrail (αβ = 0 → Division by Zero Undefined)',
          title: 'Step 4: Since **\$\\alpha\\beta = 0\$**, Reciprocal Sums Are Undefined!',
          description:
          '• Because **\$\\alpha\\beta = 0\$**, at least one root is **0**, so **\$\\frac{1}{\\alpha} + \\frac{1}{\\beta}\$** and **\$\\frac{\\alpha}{\\beta} + \\frac{\\beta}{\\alpha}\$** involve division by zero and are undefined.',
          mathLinesLaTeX: [
            '\\alpha\\beta = 0 \\implies \\frac{1}{\\alpha} + \\frac{1}{\\beta} \\text{ is undefined.}',
          ],
        ),
    ];

    final Map<String, String> answers = {
      'Sum (α + β)': '\\mathbf{${s.fullDisplayLaTeX}}',
      'Product (αβ)': '\\mathbf{${p.fullDisplayLaTeX}}',
      'α² + β²': '\\mathbf{${alphaSqPlusBetaSq.fullDisplayLaTeX}}',
      '(α − β)²': '\\mathbf{${diffSq.fullDisplayLaTeX}}',
      if (hasNonZeroProd) '1/α + 1/β': '\\mathbf{${recipSum!.fullDisplayLaTeX}}',
      if (hasNonZeroProd) 'α/β + β/α': '\\mathbf{${ratioSum!.fullDisplayLaTeX}}',
    };

    final String hTex =
        '\\textbf{Symmetric Functions of Roots: } $stdEqTex \\implies \\alpha^2 + \\beta^2 = \\mathbf{${alphaSqPlusBetaSq.improperLaTeX}}';

    return SumProductRootsResult(
      toolMode: 3,
      ruleRecallTitle: 'WAEC Shortcut: Express Every Symmetric Formula in Terms of (α + β) and αβ!',
      ruleRecallBody:
      'You NEVER need to find the messy surd roots **α** and **β** separately — just memorize **\$\\alpha^2 + \\beta^2 = (\\alpha + \\beta)^2 - 2\\alpha\\beta\$** and **\$\\frac{1}{\\alpha} + \\frac{1}{\\beta} = \\frac{\\alpha + \\beta}{\\alpha\\beta}\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\alpha^2 + \\beta^2 = \\mathbf{${alphaSqPlusBetaSq.improperLaTeX}}, \\quad (\\alpha - \\beta)^2 = \\mathbf{${diffSq.improperLaTeX}}'
            '${hasNonZeroProd ? ", \\quad \\frac{1}{\\alpha} + \\frac{1}{\\beta} = \\mathbf{${recipSum!.improperLaTeX}}" : ""}',
      ]),
      steps: steps,
      canvasData: SumProductCanvasData(
        totalSteps: steps.length,
        visualKind: SumProductVisualKind.symmetricIdentitiesBoard,
        variableSymbol: v,
        standardEqPlain: stdEqPlain,
        sumPlain: s.plainLabel,
        productPlain: p.plainLabel,
        sumSquaresPlain: alphaSqPlusBetaSq.plainLabel,
        sumReciprocalsPlain: hasNonZeroProd ? recipSum!.plainLabel : 'Undefined',
        diffSquaredPlain: diffSq.plainLabel,
        ratioSumPlain: hasNonZeroProd ? ratioSum!.plainLabel : 'Undefined',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2, 3],
        stage3HighlightSteps: const [4],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\alpha + \\beta = ${s.improperLaTeX}, \\; \\alpha\\beta = ${p.improperLaTeX}',
        card1Title: 'α² + β²',
        card1LaTeX: '\\mathbf{${alphaSqPlusBetaSq.improperLaTeX}}',
        card2Title: '(α − β)²',
        card2LaTeX: '\\mathbf{${diffSq.improperLaTeX}}',
        card3Title: '1/α + 1/β',
        card3LaTeX: hasNonZeroProd
            ? '\\mathbf{${recipSum!.improperLaTeX}}'
            : '\\text{Undefined}',
        bottomSummaryLaTeX:
        '\\alpha^2 + \\beta^2 = \\mathbf{${alphaSqPlusBetaSq.improperLaTeX}} \\quad | \\quad (\\alpha - \\beta)^2 = \\mathbf{${diffSq.improperLaTeX}}'
            '${hasNonZeroProd ? " \\quad | \\quad \\frac{1}{\\alpha} + \\frac{1}{\\beta} = \\mathbf{${recipSum!.improperLaTeX}}" : ""}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: CONCEPT GUIDE & DERIVATION OF x² − (α + β)x + αβ = 0 (PAGE 39)
  // ===========================================================================

  static SumProductRootsResult _solveConceptDerivationGuide() {
    const List<String> given = [
      'Suppose α and β are the two roots of a quadratic equation in x',
      'Goal: Derive Equation (1): x² − (α + β)x + αβ = 0 and Vieta’s formulas α + β = −b/a, αβ = c/a',
    ];

    const List<SumProductRootsStep> steps = [
      SumProductRootsStep(
        stepNumber: 1,
        ruleUsed: 'Reverse Zero-Product Principle: Roots α and β Give (x − α)(x − β) = 0',
        title: 'Step 1: Start from Factorised Form **\$(x - \\alpha)(x - \\beta) = 0\$** and Expand!',
        description:
        '• If **\$x = \\alpha\$** or **\$x = \\beta\$**, then **\$x - \\alpha = 0\$** or **\$x - \\beta = 0\$**.\n'
            '• Multiplying both brackets together and factoring **\$-x\$** out of the middle two terms yields Equation (1):',
        mathLinesLaTeX: [
          '(x - \\alpha)(x - \\beta) = 0',
          'x^2 - \\beta x - \\alpha x + \\alpha\\beta = 0',
          '\\mathbf{x^2 - (\\alpha + \\beta)x + \\alpha\\beta = 0} \\qquad \\dots \\; (1)',
        ],
        isRuleRecall: true,
      ),
      SumProductRootsStep(
        stepNumber: 2,
        ruleUsed: 'Compare General Form ax² + bx + c = 0 (Divided by a) with Equation (1)',
        title: 'Step 2: Divide **\$ax^2 + bx + c = 0\$** by **a** and Match Terms → **\$\\alpha + \\beta = -\\frac{b}{a}\$**, **\$\\alpha\\beta = \\frac{c}{a}\$** ✓!',
        description:
        '• Divide **\$ax^2 + bx + c = 0\$** throughout by **a** so both equations start with **\$1x^2\$**, then compare coefficients directly:',
        mathLinesLaTeX: [
          'ax^2 + bx + c = 0 \\xrightarrow{\\div a} x^2 + \\frac{b}{a}x + \\frac{c}{a} = 0',
          '-(\\alpha + \\beta) = \\frac{b}{a} \\implies \\mathbf{\\alpha + \\beta = -\\frac{b}{a}}',
          '\\mathbf{\\alpha\\beta = \\frac{c}{a}}',
        ],
      ),
      SumProductRootsStep(
        stepNumber: 3,
        ruleUsed: 'Avoid the #1 Exam Mistake: Always Keep the Minus Sign Before (α + β)x!',
        title: 'Step 3: Quick Sanity Check with **\$x^2 - 8x - 9 = 0\$** (Roots +9 and −1) ✓!',
        description:
        '• For **\$x^2 - 8x - 9 = 0\$**: **\$a = 1, \\; b = -8, \\; c = -9\$**.\n'
            '• Formula gives **\$\\alpha + \\beta = -(-8)/1 = +8\$** and **\$\\alpha\\beta = -9/1 = -9\$**, which matches **\$9 + (-1) = +8\$** and **\$9 \\times (-1) = -9\$**!',
        mathLinesLaTeX: [
          '\\alpha + \\beta = 9 + (-1) = +8 = -\\frac{-8}{1} \\; \\checkmark',
          '\\alpha\\beta = 9 \\times (-1) = -9 = \\frac{-9}{1} \\; \\checkmark',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Section 3.5 Derivation: } x^2 - (\\alpha + \\beta)x + \\alpha\\beta = 0 \\iff \\alpha + \\beta = -\\frac{b}{a}, \\; \\alpha\\beta = \\frac{c}{a}';

    return SumProductRootsResult(
      toolMode: 4,
      ruleRecallTitle: 'Master Equation (1): x² − (Sum of Roots)x + (Product of Roots) = 0!',
      ruleRecallBody:
      'This single identity lets you **read** the sum and product of roots straight from any equation, AND **build** a quadratic equation from any given sum and product!',
      givenSummaryItems: given,
      finalAnswersLaTeX: const {
        'Equation (1)': 'x^2 - (\\alpha + \\beta)x + \\alpha\\beta = 0',
        'Sum of Roots': '\\mathbf{\\alpha + \\beta = -\\frac{b}{a}}',
        'Product of Roots': '\\mathbf{\\alpha\\beta = \\frac{c}{a}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, const [
        'x^2 - (\\alpha + \\beta)x + \\alpha\\beta = 0 \\implies \\alpha + \\beta = -\\frac{b}{a}, \\quad \\alpha\\beta = \\frac{c}{a} \\; \\checkmark',
      ]),
      steps: steps,
      canvasData: const SumProductCanvasData(
        totalSteps: 3,
        visualKind: SumProductVisualKind.equationToVietaBridgeBoard,
        variableSymbol: 'x',
        standardEqPlain: 'ax² + bx + c = 0',
        monicEqPlain: 'x² + (b/a)x + (c/a) = 0',
        sumPlain: '−b/a',
        productPlain: 'c/a',
        stage1HighlightSteps: [1],
        stage2HighlightSteps: [2],
        stage3HighlightSteps: [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '(x - \\alpha)(x - \\beta) = 0 \\implies x^2 - (\\alpha + \\beta)x + \\alpha\\beta = 0',
        card1Title: 'Equation (1)',
        card1LaTeX: 'x^2 - (\\alpha+\\beta)x + \\alpha\\beta = 0',
        card2Title: 'Sum of Roots',
        card2LaTeX: '\\mathbf{-\\frac{b}{a}}',
        card3Title: 'Product of Roots',
        card3LaTeX: '\\mathbf{\\frac{c}{a}}',
        bottomSummaryLaTeX:
        '\\alpha + \\beta = \\mathbf{-\\frac{b}{a}} \\quad | \\quad \\alpha\\beta = \\mathbf{\\frac{c}{a}}',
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

class _ParsedNum {
  final _Frac frac;
  final String originalLaTeX;
  final String? conversionLaTeX;

  const _ParsedNum({
    required this.frac,
    required this.originalLaTeX,
    this.conversionLaTeX,
  });
}