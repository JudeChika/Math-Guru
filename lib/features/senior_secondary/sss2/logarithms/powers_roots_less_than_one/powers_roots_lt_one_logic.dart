import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'powers_roots_lt_one_models.dart';

class PowersRootsLtOneLogic {
  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 1.5, pp. 21–23)
  // ===========================================================================
  static const List<PowersRootsPreset> examPresets = [
    // Mode 0: Bar-Notation Multiplication & Division Drill Studio
    PowersRootsPreset(
      chipLabel: "Bar Multiply: 2̄.7 × 4 → 6̄.8",
      prMode: 0,
      variant: 0,
      p1: "b2.7",
      p2: "4",
    ),
    PowersRootsPreset(
      chipLabel: "Bar Divide (Split): 4̄.7 ÷ 3 → 2̄.9",
      prMode: 0,
      variant: 1,
      p1: "b4.7",
      p2: "3",
    ),
    PowersRootsPreset(
      chipLabel: "Bar Divide (Split): 1̄.2 ÷ 4 → 1̄.8",
      prMode: 0,
      variant: 1,
      p1: "b1.2",
      p2: "4",
    ),
    PowersRootsPreset(
      chipLabel: "Bar Divide (Exact): 6̄.84 ÷ 3 → 2̄.28",
      prMode: 0,
      variant: 1,
      p1: "b6.84",
      p2: "3",
    ),

    // Mode 1: Powers of Numbers Less Than 1
    PowersRootsPreset(
      chipLabel: "Power < 1: (0.085)³ → 0.000614 (6.14 × 10⁻⁴)",
      prMode: 1,
      p1: "0.085",
      p2: "3",
    ),
    PowersRootsPreset(
      chipLabel: "Cube of Decimal: (0.6104)³ → 0.227",
      prMode: 1,
      p1: "0.6104",
      p2: "3",
    ),
    PowersRootsPreset(
      chipLabel: "Standard Form Power: (5.375 × 10⁻⁶)³ → 1.55 × 10⁻¹⁶",
      prMode: 1,
      p1: "5.375e-6",
      p2: "3",
    ),

    // Mode 2: Roots & Fractional Powers of Numbers Less Than 1
    PowersRootsPreset(
      chipLabel: "4th Root: ⁴√0.0007 → 0.163",
      prMode: 2,
      variant: 0,
      p1: "0.0007",
      p2: "4",
    ),
    PowersRootsPreset(
      chipLabel: "Cube Root: ³√0.3612 → 0.712",
      prMode: 2,
      variant: 0,
      p1: "0.3612",
      p2: "3",
    ),
    PowersRootsPreset(
      chipLabel: "Fractional Power: 0.07634^(3/4) → 0.145",
      prMode: 2,
      variant: 1,
      p1: "0.07634",
      p2: "3",
      p3: "4",
    ),

    // Mode 3: WAEC Compound Fractional Powers & Roots
    PowersRootsPreset(
      chipLabel: "WAEC 5th Root Fraction: ⁵√(6.231 ÷ 242.7) → 0.481",
      prMode: 3,
      variant: 0,
      p1: "6.231",
      p3: "242.7",
      outerExp: "5",
    ),
    PowersRootsPreset(
      chipLabel: "WAEC Square Root Fraction: √[2.067 ÷ (0.0348 × 0.538)] → 10.5",
      prMode: 3,
      variant: 0,
      p1: "2.067",
      p3: "0.0348",
      p4: "0.538",
      outerExp: "2",
    ),
    PowersRootsPreset(
      chipLabel: "Cube Root Fraction: ³√[(0.0845 × 1.92) ÷ 0.00674] → 2.89",
      prMode: 3,
      variant: 0,
      p1: "0.0845",
      p2: "1.92",
      p3: "0.00674",
      outerExp: "3",
    ),
  ];

  // ===========================================================================
  // AUTHENTIC 4-FIGURE LOG & ANTILOG TABLE LOOKUP ENGINE
  // ===========================================================================
  static double _log10(double x) => math.log(x) / math.ln10;

  static String formatSigFigs(double x, int sigFigs) {
    if (x == 0 || !x.isFinite) return '0';
    final bool neg = x < 0;
    final double ax = x.abs();
    final int exp = _log10(ax).floor();
    final double scale = math.pow(10.0, exp - (sigFigs - 1)).toDouble();
    final double rounded = (ax / scale).roundToDouble() * scale;
    final int decPlaces = math.max(0, (sigFigs - 1) - exp);

    if (decPlaces <= 9) {
      String s = rounded.toStringAsFixed(decPlaces);
      if (decPlaces > 0) {
        s = s.replaceFirst(RegExp(r'0+$'), '');
        if (s.endsWith('.')) s = s.substring(0, s.length - 1);
      }
      return neg ? '-$s' : s;
    }
    final sf = toStandardForm(rounded);
    return neg ? '-${sf.standardPlain}' : sf.standardPlain;
  }

  static ({
  double mantissaA,
  int charN,
  String standardLaTeX,
  String standardPlain,
  }) toStandardForm(double x) {
    int n = _log10(x).floor();
    double a = x / math.pow(10.0, n);
    if (a >= 9.999999999) {
      a = 1.0;
      n += 1;
    } else if (a < 1.0) {
      a *= 10.0;
      n -= 1;
    }
    String aStr = a.toStringAsFixed(4).replaceFirst(RegExp(r'0+$'), '');
    if (aStr.endsWith('.')) aStr = aStr.substring(0, aStr.length - 1);
    return (
    mantissaA: a,
    charN: n,
    standardLaTeX: '$aStr \\times 10^{$n}',
    standardPlain: '$aStr × 10^$n',
    );
  }

  static ({BarLog barLog, PowerRootFourFigTrace trace}) lookupLogAny(
      double x,
      String displayInput,
      ) {
    final sf = toStandardForm(x);
    int charN = sf.charN;
    int sig4 = (sf.mantissaA * 1000.0).round();
    if (sig4 >= 10000) {
      sig4 = 1000;
      charN += 1;
    }

    final String sig4Str = sig4.toString().padLeft(4, '0');
    final String rowKey = sig4Str.substring(0, 2);
    final int colIdx = int.parse(sig4Str[2]);
    final int diffIdx = int.parse(sig4Str[3]);

    final int threeDigitInt = int.parse(sig4Str.substring(0, 3));
    final int main4 = (_log10(threeDigitInt / 100.0) * 10000.0).round();
    final int full4 = (_log10(sig4 / 1000.0) * 10000.0).round();
    final int meanDiff = math.max(0, full4 - main4);

    final BarLog bLog = BarLog(characteristic: charN, mantissaInt: full4);
    return (
    barLog: bLog,
    trace: PowerRootFourFigTrace(
      isAntilog: false,
      inputDisplay: displayInput,
      fourSigDigits: sig4Str,
      rowKey: rowKey,
      colDigit: '$colIdx',
      diffDigit: '$diffIdx',
      mainEntry: main4.toString().padLeft(4, '0'),
      meanDiffAdd: meanDiff,
      combinedFourDigits: full4.toString().padLeft(4, '0'),
      characteristic: charN,
      standardFormLaTeX: sf.standardLaTeX,
      standardFormPlain: sf.standardPlain,
      finalDecimalPlain: displayInput,
    ),
    );
  }

  static ({double value, PowerRootFourFigTrace trace}) lookupAntilogBar(
      BarLog barLog) {
    final int charN = barLog.characteristic;
    final int mant4 = barLog.mantissaInt.clamp(0, 9999);
    final String mantStr = mant4.toString().padLeft(4, '0');
    final String rowKey = '.${mantStr.substring(0, 2)}';
    final int colIdx = int.parse(mantStr[2]);
    final int diffIdx = int.parse(mantStr[3]);

    final int first3Mant = int.parse(mantStr.substring(0, 3));
    final int mainSig4 =
    (math.pow(10.0, first3Mant / 1000.0) * 1000.0).round();
    final int fullSig4 = (math.pow(10.0, mant4 / 10000.0) * 1000.0).round();
    final int meanDiff = math.max(0, fullSig4 - mainSig4);

    final double sigA = fullSig4 / 1000.0;
    final double finalVal = sigA * math.pow(10.0, charN);
    final String finalStr = formatSigFigs(finalVal, 4);

    String aStr = sigA.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '');
    if (aStr.endsWith('.')) aStr = aStr.substring(0, aStr.length - 1);

    return (
    value: finalVal,
    trace: PowerRootFourFigTrace(
      isAntilog: true,
      inputDisplay: barLog.toPlain(),
      fourSigDigits: mantStr,
      rowKey: rowKey,
      colDigit: '$colIdx',
      diffDigit: '$diffIdx',
      mainEntry: '$mainSig4',
      meanDiffAdd: meanDiff,
      combinedFourDigits: '$fullSig4',
      characteristic: charN,
      standardFormLaTeX: '$aStr \\times 10^{$charN}',
      standardFormPlain: '$aStr × 10^$charN',
      finalDecimalPlain: finalStr,
    ),
    );
  }

  // ===========================================================================
  // BAR-NOTATION MULTIPLICATION & CHARACTERISTIC-SPLITTING DIVISION ENGINE
  // ===========================================================================
  static BarLog _addBarLogs(List<BarLog> ops) {
    int mSum = 0;
    int cSum = 0;
    for (final o in ops) {
      mSum += o.mantissaInt;
      cSum += o.characteristic;
    }
    return BarLog(
      characteristic: cSum + (mSum ~/ 10000),
      mantissaInt: mSum % 10000,
    );
  }

  static BarLog _subBarLogs(BarLog l1, BarLog l2) {
    int c1 = l1.characteristic;
    int m1 = l1.mantissaInt;
    if (m1 < l2.mantissaInt) {
      m1 += 10000;
      c1 -= 1;
    }
    return BarLog(
      characteristic: c1 - l2.characteristic,
      mantissaInt: m1 - l2.mantissaInt,
    );
  }

  /// Multiplies `inputLog` by a positive integer `k >= 1`, showing exact
  /// mantissa carry into the directed characteristic.
  static BarMulDivBreakdown multiplyBarLog(BarLog inputLog, int k) {
    final int c = inputLog.characteristic;
    final int m = inputLog.mantissaInt;
    final int prodMant = m * k;
    final int carry = prodMant ~/ 10000;
    final int remMant = prodMant % 10000;
    final int finalChar = (c * k) + carry;

    final BarLog res = BarLog(characteristic: finalChar, mantissaInt: remMant);
    final String prodDec = (prodMant / 10000.0).toStringAsFixed(4);
    final String mantPlain = carry > 0
        ? '0.${inputLog.mantissa4Digits} × $k = $prodDec → write .${res.mantissa4Digits}, carry +$carry'
        : '0.${inputLog.mantissa4Digits} × $k = 0.${res.mantissa4Digits} (no carry)';

    final String cStr = c < 0 ? '($c)' : '$c';
    final String carryPart = carry > 0 ? ' + $carry(carry)' : '';
    final String resNote =
    finalChar < 0 ? '$finalChar (${finalChar.abs()}\u0304)' : '$finalChar';
    final String charPlain = '($cStr × $k)$carryPart = $resNote';

    return BarMulDivBreakdown(
      isDivision: false,
      inputLog: inputLog,
      factor: k,
      resultLog: res,
      mantissaCarry: carry,
      mantissaProductPlain: mantPlain,
      charProductPlain: charPlain,
    );
  }

  /// Divides `inputLog` by a positive root index `r >= 1`, automatically
  /// finding the closest multiple of `r` below `characteristic` so the
  /// remainder added to the mantissa is ALWAYS non-negative!
  static BarMulDivBreakdown divideBarLog(BarLog inputLog, int r) {
    final int c = inputLog.characteristic;
    final int m = inputLog.mantissaInt;

    // Exact floor division: qChar * r <= c
    final int qChar = c >= 0 ? (c ~/ r) : -((-c + r - 1) ~/ r);
    final int splitMult = qChar * r;
    final int remChar = c - splitMult; // Guaranteed 0 <= remChar < r!
    final bool neededSplit = remChar != 0;

    final int combinedMant = remChar * 10000 + m;
    int finalMant = (combinedMant / r).round();
    int adjQChar = qChar;
    if (finalMant >= 10000) {
      finalMant -= 10000;
      adjQChar += 1;
    }

    final BarLog res = BarLog(characteristic: adjQChar, mantissaInt: finalMant);
    final String splitCharTex = splitMult < 0
        ? '\\bar{${splitMult.abs()}}'
        : '$splitMult';
    final String splitCharPlain = splitMult < 0
        ? '${splitMult.abs()}\u0304'
        : '$splitMult';

    final String combinedDecStr =
        '$remChar.${inputLog.mantissa4Digits}';
    final String splitTex = neededSplit
        ? '($splitCharTex + $combinedDecStr) \\div $r'
        : '${inputLog.toLaTeX()} \\div $r';
    final String splitPlain = neededSplit
        ? '($splitCharPlain + $combinedDecStr) ÷ $r'
        : '${inputLog.toPlain()} ÷ $r';

    return BarMulDivBreakdown(
      isDivision: true,
      inputLog: inputLog,
      factor: r,
      resultLog: res,
      neededCharSplit: neededSplit,
      splitMultipleChar: splitMult,
      remainderChar: remChar,
      splitExpressionLaTeX: splitTex,
      splitExpressionPlain: splitPlain,
    );
  }

  // ===========================================================================
  // PARSING & LATEX HELPERS
  // ===========================================================================
  static BarLog _parseBarLogInput(String raw, String label) {
    String s = raw
        .trim()
        .replaceAll(' ', '')
        .replaceAll('−', '-')
        .replaceAll('\u0304', '');
    if (s.isEmpty) {
      throw FormatException(
        'Please enter a bar logarithm for $label (e.g. b4.7 or b2.7).',
      );
    }
    bool isBarNeg = raw.contains('\u0304');
    final RegExp latexBar = RegExp(r'^\\bar\{(\d+)\}(\.\d+)?$');
    final RegExpMatch? ml = latexBar.firstMatch(s);
    if (ml != null) {
      isBarNeg = true;
      s = '${ml.group(1)}${ml.group(2) ?? ".0"}';
    } else if (s.toLowerCase().startsWith('bar')) {
      isBarNeg = true;
      s = s.substring(3);
    } else if (s.toLowerCase().startsWith('b')) {
      isBarNeg = true;
      s = s.substring(1);
    } else if (s.startsWith('-')) {
      isBarNeg = true;
      s = s.substring(1);
    }

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(s)) {
      throw FormatException(
        'Invalid bar logarithm "$raw" in $label! Use formats like "b4.7", "bar2.7", or "1.45".',
      );
    }
    final List<String> parts = s.split('.');
    final int charMag = int.parse(parts[0]);
    if (charMag > 20) {
      throw FormatException('Characteristic in $label must be ≤ 20.');
    }
    final int charSigned = isBarNeg ? -charMag : charMag;
    final String fracStr = parts.length > 1 ? parts[1] : '0';
    final int m4 = (double.parse('0.$fracStr') * 10000.0).round();
    if (m4 >= 10000) {
      return BarLog(characteristic: charSigned + 1, mantissaInt: 0);
    }
    return BarLog(characteristic: charSigned, mantissaInt: m4);
  }

  /// Parses either an ordinary positive decimal (`0.085`, `6.231`) OR a
  /// scientific-notation number (`5.375e-6`, `5.375 × 10^-6`, `5.375*10^-6`).
  static ({double value, String displayLaTeX, String displayPlain})
  _parsePositiveOrScientific(String raw, String label) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll('−', '-')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a positive number for $label.');
    }

    // Check scientific form: A * 10^n or A × 10^n or A e n
    final RegExp sciReg = RegExp(
      r'^(\d*\.?\d+)\s*(?:[xX×*]\s*10\^?\{?([+-]?\d+)\}?|[eE]([+-]?\d+))$',
    );
    final RegExpMatch? sm = sciReg.firstMatch(s);
    if (sm != null) {
      final double a = double.parse(sm.group(1)!);
      final int exp = int.parse(sm.group(2) ?? sm.group(3)!);
      if (a <= 0 || exp < -30 || exp > 30) {
        throw FormatException('$label is out of valid range.');
      }
      final double v = a * math.pow(10.0, exp);
      return (
      value: v,
      displayLaTeX: '$a \\times 10^{$exp}',
      displayPlain: '$a × 10^$exp',
      );
    }

    final String compact = s.replaceAll(' ', '');
    final String norm = compact.startsWith('.') ? '0$compact' : compact;
    final double? v = double.tryParse(norm);
    if (v == null || !v.isFinite || v <= 0) {
      throw FormatException(
        '"$raw" is not a valid positive number for $label.',
      );
    }
    if (v < 1e-30 || v > 1e30) {
      throw FormatException('$label is out of valid range.');
    }
    return (value: v, displayLaTeX: norm, displayPlain: norm);
  }

  static int _parseSmallPositiveInt(String raw, String label,
      {int minVal = 1, int maxVal = 12}) {
    final String s = MathInputSanitizer.sanitize(raw).trim();
    final int? v = int.tryParse(s);
    if (v == null || v < minVal || v > maxVal) {
      throw FormatException(
        '$label must be a whole number between $minVal and $maxVal.',
      );
    }
    return v;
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|√)');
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

  static List<String> _buildProtocol(
      String headerTex,
      List<PowersRootsLtOneStep> steps,
      List<String> summaryLines,
      ) {
    return [
      headerTex,
      for (final st in steps)
        '${st.stepNumber}. \\; ${_richTitleToLaTeX(st.title)}',
      '',
      ...summaryLines,
    ];
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static PowersRootsLtOneResult solve({
    required int prMode,
    int variant = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    String outerExpRaw = '2',
  }) {
    try {
      switch (prMode) {
        case 0:
          return _solveBarMulDivDrill(
            isDivision: variant == 1,
            logRaw: p1Raw,
            factorRaw: p2Raw,
          );
        case 1:
          return _solvePowerLtOne(
            baseNumRaw: p1Raw,
            powerRaw: p2Raw,
          );
        case 2:
          return _solveRootOrFracPowerLtOne(
            isFractional: variant == 1,
            baseNumRaw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 3:
          return _solveCompoundRootOrPower(
            isOuterPower: variant == 1,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
            outerExpRaw: outerExpRaw,
          );
        default:
          return PowersRootsLtOneResult.error(
            prMode: prMode,
            message: 'Unknown Powers & Roots (< 1) mode.',
          );
      }
    } catch (e) {
      return PowersRootsLtOneResult.error(
        prMode: prMode,
        message: e is FormatException
            ? e.message
            : 'Please check your inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: BAR-NOTATION MULTIPLICATION & DIVISION DRILL (Table 1.3 & Ex. 1h)
  // ===========================================================================
  static PowersRootsLtOneResult _solveBarMulDivDrill({
    required bool isDivision,
    required String logRaw,
    required String factorRaw,
  }) {
    final BarLog bLog = _parseBarLogInput(logRaw, 'Bar Logarithm');
    final int factor = _parseSmallPositiveInt(
      factorRaw,
      isDivision ? 'Root Divisor r' : 'Multiplier k',
      minVal: 2,
      maxVal: 12,
    );

    final BarMulDivBreakdown br =
    isDivision ? divideBarLog(bLog, factor) : multiplyBarLog(bLog, factor);
    final BarLog res = br.resultLog;

    final String exprTex = isDivision
        ? '${bLog.toLaTeX()} \\div $factor'
        : '${bLog.toLaTeX()} \\times $factor';

    final List<PowersRootsLtOneStep> steps = isDivision
        ? [
      PowersRootsLtOneStep(
        stepNumber: 1,
        ruleUsed: 'Characteristic Splitting Rule for Bar-Log Division',
        title: br.neededCharSplit
            ? 'Step 1: Rewrite Characteristic **\$${bLog.characteristic}\$** as Nearest Multiple of **$factor** Below It (\$${br.splitMultipleChar}\$) + Positive Remainder (**+${br.remainderChar}**)!'
            : 'Step 1: Characteristic **\$${bLog.characteristic}\$** Is Already Exactly Divisible by **$factor**!',
        description: br.neededCharSplit
            ? '• Because **\$${bLog.characteristic}\$** is not divisible by **$factor**, split it into **\$${br.splitMultipleChar} + ${br.remainderChar}\$** so the negative part divides cleanly without creating a negative decimal!\n'
            '• **Split Form:** **\$${bLog.toLaTeX()} \\div $factor = ${br.splitExpressionLaTeX}\$**.'
            : '• **\$${bLog.characteristic} \\div $factor = ${res.characteristic}\$** with zero remainder!',
        mathLinesLaTeX: [
          '${bLog.toLaTeX()} \\div $factor = ${br.splitExpressionLaTeX}',
        ],
        isRuleRecall: true,
      ),
      PowersRootsLtOneStep(
        stepNumber: 2,
        ruleUsed: 'Divide Split Characteristic & Positive Decimal Part Separately',
        title: 'Step 2: Divide Both Parts by **$factor** → **\$${res.toLaTeX()}\$** ✓!',
        description:
        '• **Characteristic:** **\$${br.splitMultipleChar} \\div $factor = ${res.characteristic}\$** (**\$${res.characteristic < 0 ? "\\bar{${res.characteristic.abs()}}" : "${res.characteristic}"}\$**).\n'
            '• **Positive Decimal Part:** **\$${br.remainderChar}.${bLog.mantissa4Digits} \\div $factor = 0.${res.mantissa4Digits}\$**.\n'
            '• **Combined Answer:** **\$\\mathbf{${res.toLaTeX()}}\$** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; $exprTex = \\mathbf{${res.toLaTeX()}}',
        ],
      ),
    ]
        : [
      PowersRootsLtOneStep(
        stepNumber: 1,
        ruleUsed: 'Multiply Positive Mantissa by $factor & Carry Whole Units Left',
        title: 'Step 1: Multiply Mantissa \$0.${bLog.mantissa4Digits} \\times $factor\$ → Write **.${res.mantissa4Digits}** & Carry **+${br.mantissaCarry}**!',
        description: '• **Mantissa Product:** ${br.mantissaProductPlain}.',
        mathLinesLaTeX: [
          '0.${bLog.mantissa4Digits} \\times $factor \\implies \\text{Mantissa } .${res.mantissa4Digits}, \\quad \\text{Carry } +${br.mantissaCarry}',
        ],
        isRuleRecall: true,
      ),
      PowersRootsLtOneStep(
        stepNumber: 2,
        ruleUsed: 'Multiply Directed Characteristic by $factor & Add Carry',
        title: 'Step 2: Multiply Characteristic by **$factor** & Add Carry → **\$${res.toLaTeX()}\$** ✓!',
        description:
        '• **Characteristic Product:** ${br.charProductPlain}.\n'
            '• **Combined Answer:** **\$\\mathbf{${res.toLaTeX()}}\$** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; $exprTex = \\mathbf{${res.toLaTeX()}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Bar-Log ${isDivision ? "Division" : "Multiplication"}: } $exprTex = \\mathbf{${res.toLaTeX()}}';
    return PowersRootsLtOneResult(
      prMode: 0,
      ruleRecallTitle: isDivision
          ? 'Bar-Log Division Trap: Split Characteristic Into Multiple of $factor + Positive Remainder!'
          : 'Bar-Log Multiplication Rule: Positive Mantissa Carries (+k) Add to Directed Characteristic!',
      ruleRecallBody: isDivision
          ? 'Never divide **\$\\bar{4}.7 \\div 3\$** directly as **\$-1.5667\$** — split **\$\\bar{4} = \\bar{6} + 2\$** first so the mantissa remains strictly positive (**\$\\bar{2}.9\$**)!'
          : 'Multiply the positive mantissa by **$factor**, carry any whole units **+\$factor_carry** into **\$(${bLog.characteristic} \\times $factor)\$**, and write in bar notation!',
      finalAnswersLaTeX: {
        'Expression': exprTex,
        if (isDivision) 'Split Form': br.splitExpressionLaTeX,
        'Result': '\\mathbf{${res.toLaTeX()}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $exprTex = \\mathbf{${res.toLaTeX()}}',
      ]),
      steps: steps,
      canvasData: PowersRootsCanvasData(
        totalSteps: steps.length,
        visualKind: PowersRootsVisualKind.barMulDivSplitBoard,
        mulDivBreakdown: br,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX: isDivision
            ? br.splitExpressionLaTeX
            : '\\text{Mantissa Carry } +${br.mantissaCarry} \\text{ added to } (${bLog.characteristic} \\times $factor)',
        card1Title: 'Input Bar Log',
        card1LaTeX: bLog.toLaTeX(),
        card2Title: isDivision ? 'Split / Carry' : 'Mantissa Carry',
        card2LaTeX: isDivision
            ? (br.neededCharSplit
            ? '\\bar{${br.splitMultipleChar.abs()}} + ${br.remainderChar}'
            : '\\text{Exact}')
            : '+${br.mantissaCarry}',
        card3Title: 'Result',
        card3LaTeX: '\\mathbf{${res.toLaTeX()}}',
        bottomSummaryLaTeX: '$exprTex = \\mathbf{${res.toLaTeX()}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: POWERS OF NUMBERS LESS THAN 1 (Examples 12a, 13, 15 & Exercise 1i)
  // ===========================================================================
  static PowersRootsLtOneResult _solvePowerLtOne({
    required String baseNumRaw,
    required String powerRaw,
  }) {
    final parsed = _parsePositiveOrScientific(baseNumRaw, 'Number');
    final int k = _parseSmallPositiveInt(powerRaw, 'Power Exponent k',
        minVal: 2, maxVal: 10);

    final logInfo = lookupLogAny(parsed.value, parsed.displayPlain);
    final BarMulDivBreakdown mulBr = multiplyBarLog(logInfo.barLog, k);
    final BarLog netLog = mulBr.resultLog;
    final anti = lookupAntilogBar(netLog);

    final String ans3Sf = formatSigFigs(anti.value, 3);
    final String exprTex = '(${parsed.displayLaTeX})^{$k}';

    final List<PowerRootTableRow> rows = [
      PowerRootTableRow(
        numberLaTeX: parsed.displayLaTeX,
        standardFormLaTeX: logInfo.trace.standardFormLaTeX,
        logLaTeX: logInfo.barLog.toLaTeX(),
        operationNote: 'Base Log',
      ),
      PowerRootTableRow(
        numberLaTeX: exprTex,
        logLaTeX: netLog.toLaTeX(),
        operationNote: '× $k',
        isSummaryRow: true,
      ),
    ];

    final List<PowersRootsLtOneStep> steps = [
      PowersRootsLtOneStep(
        stepNumber: 1,
        ruleUsed: 'Look Up 4-Figure Bar Logarithm of ${parsed.displayPlain}',
        title: 'Step 1: Write \$${parsed.displayLaTeX} = ${logInfo.trace.standardFormLaTeX}\$ → \$\\log = ${logInfo.barLog.toLaTeX()}\$!',
        description:
        '• **Standard Form:** **\$${parsed.displayLaTeX} = ${logInfo.trace.standardFormLaTeX}\$** → **\$\\log = \\mathbf{${logInfo.barLog.toLaTeX()}}\$**.',
        mathLinesLaTeX: [
          '\\log(${parsed.displayLaTeX}) = \\mathbf{${logInfo.barLog.toLaTeX()}}',
        ],
        isRuleRecall: true,
      ),
      PowersRootsLtOneStep(
        stepNumber: 2,
        ruleUsed: 'Power Law in Bar Notation: log(aᵏ) = k × log(a)',
        title: 'Step 2: Multiply \$${logInfo.barLog.toLaTeX()} \\times $k\$ → **\$${netLog.toLaTeX()}\$**!',
        description:
        '• **Mantissa:** ${mulBr.mantissaProductPlain}.\n'
            '• **Characteristic:** ${mulBr.charProductPlain}.\n'
            '• **Resulting Log:** **\$\\mathbf{${netLog.toLaTeX()}}\$**.',
        mathLinesLaTeX: [
          '${logInfo.barLog.toLaTeX()} \\times $k = \\mathbf{${netLog.toLaTeX()}}',
        ],
      ),
      PowersRootsLtOneStep(
        stepNumber: 3,
        ruleUsed: 'Look Up Antilogarithm in Standard & Ordinary Form',
        title: 'Step 3: Take Antilog(**\$${netLog.toLaTeX()}\$**) → **\$${anti.trace.standardFormLaTeX}\$** (**\$$ans3Sf\$** to 3 s.f.) ✓!',
        description:
        '• **Standard Form:** **\$\\mathbf{${anti.trace.standardFormLaTeX}}\$**.\n'
            '• **Rounded (3 s.f.):** **\$\\mathbf{$ans3Sf}\$** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; $exprTex = \\mathbf{${anti.trace.standardFormLaTeX}} \\approx \\mathbf{$ans3Sf}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Power of Number (< 1): } $exprTex = \\mathbf{${anti.trace.standardFormLaTeX}}';
    return PowersRootsLtOneResult(
      prMode: 1,
      ruleRecallTitle: 'Power Law With Bar Logarithms: Multiply Positive Mantissa First, Carry +c Left!',
      ruleRecallBody:
      'When raising a small number (including scientific notation like **\$5.375 \\times 10^{-6}\$**) to power **\$k\$**, multiply its bar logarithm by **\$k\$** and look up the antilogarithm!',
      numberLogRows: rows,
      finalAnswersLaTeX: {
        'Resulting Bar Log': '\\mathbf{${netLog.toLaTeX()}}',
        'Standard Form': '\\mathbf{${anti.trace.standardFormLaTeX}}',
        'Answer (3 s.f.)': '\\mathbf{$ans3Sf}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $exprTex = \\mathbf{${anti.trace.standardFormLaTeX}} \\approx \\mathbf{$ans3Sf}',
      ]),
      steps: steps,
      canvasData: PowersRootsCanvasData(
        totalSteps: steps.length,
        visualKind: PowersRootsVisualKind.powerOrRootPipelineBoard,
        mulDivBreakdown: mulBr,
        antilogTrace: anti.trace,
        innerLogPlain: logInfo.barLog.toPlain(),
        finalLogPlain: netLog.toPlain(),
        standardFormPlain: anti.trace.standardFormPlain,
        ordinaryDecimalPlain: anti.trace.finalDecimalPlain,
        rounded3SfPlain: ans3Sf,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '${logInfo.barLog.toLaTeX()} \\times $k = ${netLog.toLaTeX()} \\implies \\mathbf{${anti.trace.standardFormLaTeX}}',
        card1Title: 'Base Log',
        card1LaTeX: logInfo.barLog.toLaTeX(),
        card2Title: 'Multiplied Log',
        card2LaTeX: '\\mathbf{${netLog.toLaTeX()}}',
        card3Title: 'Standard Form',
        card3LaTeX: '\\mathbf{${anti.trace.standardFormLaTeX}}',
        bottomSummaryLaTeX:
        '$exprTex = \\mathbf{${anti.trace.standardFormLaTeX}} \\; (\\mathbf{$ans3Sf} \\text{ to 3 s.f.})',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: ROOTS & FRACTIONAL POWERS OF NUMBERS < 1 (Examples 12b, 14)
  // ===========================================================================
  static PowersRootsLtOneResult _solveRootOrFracPowerLtOne({
    required bool isFractional,
    required String baseNumRaw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final parsed = _parsePositiveOrScientific(baseNumRaw, 'Number');
    final int p = isFractional
        ? _parseSmallPositiveInt(p2Raw, 'Numerator Power p', minVal: 1, maxVal: 10)
        : 1;
    final int r = isFractional
        ? _parseSmallPositiveInt(p3Raw, 'Root Denominator r', minVal: 2, maxVal: 12)
        : _parseSmallPositiveInt(p2Raw, 'Root Index n', minVal: 2, maxVal: 12);

    final logInfo = lookupLogAny(parsed.value, parsed.displayPlain);
    final BarMulDivBreakdown? mulStep =
    p > 1 ? multiplyBarLog(logInfo.barLog, p) : null;
    final BarLog logBeforeDiv = mulStep != null ? mulStep.resultLog : logInfo.barLog;
    final BarMulDivBreakdown divStep = divideBarLog(logBeforeDiv, r);
    final BarLog netLog = divStep.resultLog;
    final anti = lookupAntilogBar(netLog);

    final String ans3Sf = formatSigFigs(anti.value, 3);
    final String exprTex = !isFractional
        ? (r == 2
        ? '\\sqrt{${parsed.displayLaTeX}}'
        : '\\sqrt[$r]{${parsed.displayLaTeX}}')
        : '(${parsed.displayLaTeX})^{$p/$r}';

    final List<PowerRootTableRow> rows = [
      PowerRootTableRow(
        numberLaTeX: parsed.displayLaTeX,
        standardFormLaTeX: logInfo.trace.standardFormLaTeX,
        logLaTeX: logInfo.barLog.toLaTeX(),
        operationNote: 'Base Log',
      ),
      if (mulStep != null)
        PowerRootTableRow(
          numberLaTeX: '(${parsed.displayLaTeX})^{$p}',
          logLaTeX: mulStep.resultLog.toLaTeX(),
          operationNote: '× $p',
        ),
      PowerRootTableRow(
        numberLaTeX: exprTex,
        logLaTeX: netLog.toLaTeX(),
        operationNote: '÷ $r (Split)',
        isSummaryRow: true,
      ),
    ];

    final List<PowersRootsLtOneStep> steps = [
      PowersRootsLtOneStep(
        stepNumber: 1,
        ruleUsed: 'Look Up 4-Figure Bar Logarithm of ${parsed.displayPlain}',
        title: 'Step 1: Write \$${parsed.displayLaTeX} = ${logInfo.trace.standardFormLaTeX}\$ → \$\\log = ${logInfo.barLog.toLaTeX()}\$!',
        description:
        '• **Base Logarithm:** **\$\\log(${parsed.displayLaTeX}) = \\mathbf{${logInfo.barLog.toLaTeX()}}\$**.',
        mathLinesLaTeX: [
          '\\log(${parsed.displayLaTeX}) = \\mathbf{${logInfo.barLog.toLaTeX()}}',
        ],
        isRuleRecall: true,
      ),
      PowersRootsLtOneStep(
        stepNumber: 2,
        ruleUsed: 'Split Characteristic Into Multiple of $r + Positive Remainder & Divide by $r',
        title: divStep.neededCharSplit
            ? 'Step 2: Split \$${divStep.splitExpressionLaTeX}\$ → **\$${netLog.toLaTeX()}\$**!'
            : 'Step 2: Divide \$${logBeforeDiv.toLaTeX()} \\div $r\$ → **\$${netLog.toLaTeX()}\$**!',
        description:
        '${mulStep != null ? '• **Multiply by Power $p:** **\$${logInfo.barLog.toLaTeX()} \\times $p = ${mulStep.resultLog.toLaTeX()}\$**.\n' : ''}'
            '${divStep.neededCharSplit ? '• **Characteristic Split:** Rewrite **\$${logBeforeDiv.characteristic}\$** as **\$${divStep.splitMultipleChar} + ${divStep.remainderChar}\$** (nearest multiple of **$r** below **\$${logBeforeDiv.characteristic}\$**).\n' : ''}'
            '• **Divide by $r:** **\$${divStep.splitExpressionLaTeX} = \\mathbf{${netLog.toLaTeX()}}\$**.',
        mathLinesLaTeX: [
          if (mulStep != null)
            '${logInfo.barLog.toLaTeX()} \\times $p = ${mulStep.resultLog.toLaTeX()}',
          '${divStep.splitExpressionLaTeX} = \\mathbf{${netLog.toLaTeX()}}',
        ],
      ),
      PowersRootsLtOneStep(
        stepNumber: 3,
        ruleUsed: 'Look Up Antilogarithm to Obtain Root / Fractional Power',
        title: 'Step 3: Take Antilog(**\$${netLog.toLaTeX()}\$**) → **\$$ans3Sf\$** (3 s.f.) ✓!',
        description:
        '• **Antilogarithm:** **\$\\text{Antilog}(${netLog.toLaTeX()}) = ${anti.trace.standardFormLaTeX} = \\mathbf{${anti.trace.finalDecimalPlain}}\$** (**\$\\mathbf{$ans3Sf}\$** to 3 s.f.) ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; $exprTex = \\mathbf{${anti.trace.finalDecimalPlain}} \\; (\\mathbf{$ans3Sf} \\text{ to 3 s.f.})',
        ],
      ),
    ];

    final String hTex = '\\textbf{Root / Fractional Power (< 1): } $exprTex = \\mathbf{$ans3Sf}';
    return PowersRootsLtOneResult(
      prMode: 2,
      ruleRecallTitle: 'Root Law With Bar Logarithms: Split Characteristic Into Multiple of $r + Positive Remainder!',
      ruleRecallBody:
      'To divide a bar logarithm by **$r\$**, rewrite the negative characteristic as the **closest multiple of $r\$ below it** plus a positive integer so the mantissa never turns negative!',
      numberLogRows: rows,
      finalAnswersLaTeX: {
        'Split Division': divStep.splitExpressionLaTeX,
        'Resulting Log': '\\mathbf{${netLog.toLaTeX()}}',
        'Answer (3 s.f.)': '\\mathbf{$ans3Sf}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $exprTex = \\mathbf{$ans3Sf} \\; (3\\text{ s.f.})',
      ]),
      steps: steps,
      canvasData: PowersRootsCanvasData(
        totalSteps: steps.length,
        visualKind: PowersRootsVisualKind.powerOrRootPipelineBoard,
        mulDivBreakdown: divStep,
        antilogTrace: anti.trace,
        innerLogPlain: logBeforeDiv.toPlain(),
        finalLogPlain: netLog.toPlain(),
        standardFormPlain: anti.trace.standardFormPlain,
        ordinaryDecimalPlain: anti.trace.finalDecimalPlain,
        rounded3SfPlain: ans3Sf,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '${divStep.splitExpressionLaTeX} = ${netLog.toLaTeX()} \\implies \\mathbf{$ans3Sf}',
        card1Title: 'Split Form',
        card1LaTeX: divStep.splitExpressionLaTeX,
        card2Title: 'Final Bar Log',
        card2LaTeX: '\\mathbf{${netLog.toLaTeX()}}',
        card3Title: 'Answer (3 s.f.)',
        card3LaTeX: '\\mathbf{$ans3Sf}',
        bottomSummaryLaTeX:
        '$exprTex = \\mathbf{$ans3Sf} \\; (3\\text{ s.f.})',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: WAEC COMPOUND FRACTIONAL POWERS & ROOTS (Examples 16–17, Ex. 1j)
  // ===========================================================================
  static PowersRootsLtOneResult _solveCompoundRootOrPower({
    required bool isOuterPower,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
    required String outerExpRaw,
  }) {
    final n1 = _parsePositiveOrScientific(p1Raw, 'Numerator 1');
    final bool hasN2 = p2Raw.trim().isNotEmpty;
    final n2 = hasN2 ? _parsePositiveOrScientific(p2Raw, 'Numerator 2') : null;

    final d1 = _parsePositiveOrScientific(p3Raw, 'Denominator 1');
    final bool hasD2 = p4Raw.trim().isNotEmpty;
    final d2 =
    hasD2 ? _parsePositiveOrScientific(p4Raw, 'Denominator 2') : null;

    final int outerVal = _parseSmallPositiveInt(
      outerExpRaw,
      isOuterPower ? 'Outer Power p' : 'Outer Root Index n',
      minVal: 2,
      maxVal: 12,
    );

    final logN1 = lookupLogAny(n1.value, n1.displayPlain);
    final logN2 = n2 != null ? lookupLogAny(n2.value, n2.displayPlain) : null;
    final logD1 = lookupLogAny(d1.value, d1.displayPlain);
    final logD2 = d2 != null ? lookupLogAny(d2.value, d2.displayPlain) : null;

    final BarLog numLog = logN2 != null
        ? _addBarLogs([logN1.barLog, logN2.barLog])
        : logN1.barLog;
    final BarLog denLog = logD2 != null
        ? _addBarLogs([logD1.barLog, logD2.barLog])
        : logD1.barLog;
    final BarLog innerLog = _subBarLogs(numLog, denLog);

    final BarMulDivBreakdown outerBr = isOuterPower
        ? multiplyBarLog(innerLog, outerVal)
        : divideBarLog(innerLog, outerVal);
    final BarLog finalLog = outerBr.resultLog;
    final anti = lookupAntilogBar(finalLog);

    final String tableAns = anti.trace.finalDecimalPlain;
    final String ans3Sf = formatSigFigs(anti.value, 3);

    final String numTex = n2 != null
        ? '${n1.displayLaTeX} \\times ${n2.displayLaTeX}'
        : n1.displayLaTeX;
    final String denTex = d2 != null
        ? '${d1.displayLaTeX} \\times ${d2.displayLaTeX}'
        : d1.displayLaTeX;
    final String fracTex = '\\frac{$numTex}{$denTex}';
    final String fullExpr = isOuterPower
        ? '\\left($fracTex\\right)^{$outerVal}'
        : (outerVal == 2
        ? '\\sqrt{$fracTex}'
        : '\\sqrt[$outerVal]{$fracTex}');

    final List<PowerRootTableRow> rows = [
      PowerRootTableRow(
        numberLaTeX: n1.displayLaTeX,
        standardFormLaTeX: logN1.trace.standardFormLaTeX,
        logLaTeX: logN1.barLog.toLaTeX(),
        operationNote: 'Num (+)',
      ),
      if (logN2 != null)
        PowerRootTableRow(
          numberLaTeX: n2!.displayLaTeX,
          standardFormLaTeX: logN2.trace.standardFormLaTeX,
          logLaTeX: logN2.barLog.toLaTeX(),
          operationNote: 'Num (+)',
        ),
      PowerRootTableRow(
        numberLaTeX: '\\textbf{Numerator Log}',
        logLaTeX: numLog.toLaTeX(),
        operationNote: 'Num Sum',
        isSummaryRow: true,
      ),
      PowerRootTableRow(
        numberLaTeX: d1.displayLaTeX,
        standardFormLaTeX: logD1.trace.standardFormLaTeX,
        logLaTeX: logD1.barLog.toLaTeX(),
        operationNote: 'Denom (+)',
        isDenominator: true,
      ),
      if (logD2 != null)
        PowerRootTableRow(
          numberLaTeX: d2!.displayLaTeX,
          standardFormLaTeX: logD2.trace.standardFormLaTeX,
          logLaTeX: logD2.barLog.toLaTeX(),
          operationNote: 'Denom (+)',
          isDenominator: true,
        ),
      PowerRootTableRow(
        numberLaTeX: '\\textbf{Denominator Log}',
        logLaTeX: denLog.toLaTeX(),
        operationNote: 'Den Sum',
        isDenominator: true,
        isSummaryRow: true,
      ),
      PowerRootTableRow(
        numberLaTeX: '\\textbf{Inner Fraction Log}',
        logLaTeX: innerLog.toLaTeX(),
        operationNote: 'Num − Den',
        isSummaryRow: true,
      ),
      PowerRootTableRow(
        numberLaTeX: fullExpr,
        logLaTeX: finalLog.toLaTeX(),
        operationNote: isOuterPower ? '× $outerVal' : '÷ $outerVal (Split)',
        isSummaryRow: true,
      ),
    ];

    final List<PowersRootsLtOneStep> steps = [
      PowersRootsLtOneStep(
        stepNumber: 1,
        ruleUsed: 'Stage 1 — Evaluate Inner Fraction Log (Numerator − Denominator)',
        title: 'Step 1 (Inner Fraction): \$\\log(\\text{Num}) = ${numLog.toLaTeX()}\$, \$\\log(\\text{Den}) = ${denLog.toLaTeX()}\$ → Inner Log = **\$${innerLog.toLaTeX()}\$**!',
        description:
        '• **Numerator Log:** **\$${numLog.toLaTeX()}\$**; **Denominator Log:** **\$${denLog.toLaTeX()}\$**.\n'
            '• **Subtract in Bar Notation:** **\$${numLog.toLaTeX()} - ${denLog.toLaTeX()} = \\mathbf{${innerLog.toLaTeX()}}\$**.',
        mathLinesLaTeX: [
          '\\log\\left($fracTex\\right) = ${numLog.toLaTeX()} - ${denLog.toLaTeX()} = \\mathbf{${innerLog.toLaTeX()}}',
        ],
        isRuleRecall: true,
      ),
      PowersRootsLtOneStep(
        stepNumber: 2,
        ruleUsed: isOuterPower
            ? 'Stage 2 — Multiply Inner Bar Log by Outer Power $outerVal'
            : 'Stage 2 — Split Inner Bar Log & Divide by Root Index $outerVal',
        title: isOuterPower
            ? 'Step 2 (Outer Power): Multiply \$${innerLog.toLaTeX()} \\times $outerVal\$ → **\$${finalLog.toLaTeX()}\$**!'
            : 'Step 2 (Outer Root): Split \$${outerBr.splitExpressionLaTeX}\$ → **\$${finalLog.toLaTeX()}\$**!',
        description: isOuterPower
            ? '• **Multiply by $outerVal:** **\$${innerLog.toLaTeX()} \\times $outerVal = \\mathbf{${finalLog.toLaTeX()}}\$**.'
            : '• **Split Characteristic & Divide by $outerVal:** **\$${outerBr.splitExpressionLaTeX} = \\mathbf{${finalLog.toLaTeX()}}\$**.',
        mathLinesLaTeX: [
          isOuterPower
              ? '${innerLog.toLaTeX()} \\times $outerVal = \\mathbf{${finalLog.toLaTeX()}}'
              : '${outerBr.splitExpressionLaTeX} = \\mathbf{${finalLog.toLaTeX()}}',
        ],
      ),
      PowersRootsLtOneStep(
        stepNumber: 3,
        ruleUsed: 'Stage 3 — Look Up Final Antilogarithm (3 s.f.)',
        title: 'Step 3: Take Antilog(**\$${finalLog.toLaTeX()}\$**) → **\$$tableAns\$** (**\$$ans3Sf\$** to 3 s.f.) ✓!',
        description:
        '• Look up mantissa **.${anti.trace.fourSigDigits}** in Antilog tables → **${anti.trace.standardFormLaTeX} = \$$tableAns\$** (**\$\\mathbf{$ans3Sf}\$** to 3 s.f.) ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; $fullExpr = \\mathbf{$tableAns} \\; (\\mathbf{$ans3Sf} \\text{ to 3 s.f.})',
        ],
      ),
    ];

    final String hTex = '\\textbf{WAEC Compound Root / Power: } $fullExpr = \\mathbf{$ans3Sf}';
    return PowersRootsLtOneResult(
      prMode: 3,
      ruleRecallTitle: 'WAEC Compound Root Recipe: Inner Fraction First → Characteristic Split → Final Antilog!',
      ruleRecallBody:
      'Complete the entire inner multiplication & division in the `Number | Bar Log` table first, then apply the outer root (**\$\\div n\$** with characteristic splitting) as your final log operation before taking the antilogarithm!',
      numberLogRows: rows,
      finalAnswersLaTeX: {
        'Inner Fraction Log': innerLog.toLaTeX(),
        'Final Bar Log': '\\mathbf{${finalLog.toLaTeX()}}',
        'Answer (3 s.f.)': '\\mathbf{$ans3Sf}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $fullExpr = \\mathbf{$ans3Sf} \\; (3\\text{ s.f.})',
      ]),
      steps: steps,
      canvasData: PowersRootsCanvasData(
        totalSteps: steps.length,
        visualKind: PowersRootsVisualKind.compoundRootBoard,
        mulDivBreakdown: outerBr,
        antilogTrace: anti.trace,
        innerLogPlain: innerLog.toPlain(),
        finalLogPlain: finalLog.toPlain(),
        standardFormPlain: anti.trace.standardFormPlain,
        ordinaryDecimalPlain: anti.trace.finalDecimalPlain,
        rounded3SfPlain: ans3Sf,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Inner } ${innerLog.toLaTeX()} \\to ${outerBr.splitExpressionLaTeX} = ${finalLog.toLaTeX()} \\implies \\mathbf{$ans3Sf}',
        card1Title: 'Inner Log',
        card1LaTeX: innerLog.toLaTeX(),
        card2Title: 'Final Bar Log',
        card2LaTeX: '\\mathbf{${finalLog.toLaTeX()}}',
        card3Title: 'Answer (3 s.f.)',
        card3LaTeX: '\\mathbf{$ans3Sf}',
        bottomSummaryLaTeX:
        '$fullExpr = \\mathbf{$ans3Sf} \\; (3\\text{ s.f.})',
      ),
    );
  }
}