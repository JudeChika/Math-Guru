import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'standard_form_lt_one_models.dart';

class StandardFormLtOneLogic {
  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Sections 1.1 & 1.3)
  // ===========================================================================
  static const List<StandardFormLtOnePreset> examPresets = [
    // Mode 0: Decimal < 1 -> Standard Form A × 10^-n
    StandardFormLtOnePreset(
      chipLabel: "Decimal → Standard Form: 0.005812 → 5.812 × 10⁻³",
      sfMode: 0,
      p1: "0.005812",
    ),
    StandardFormLtOnePreset(
      chipLabel: "Immediate First Digit: 0.23 → 2.3 × 10⁻¹",
      sfMode: 0,
      p1: "0.23",
    ),
    StandardFormLtOnePreset(
      chipLabel: "Small Measurement: 0.031 → 3.1 × 10⁻²",
      sfMode: 0,
      p1: "0.031",
    ),
    StandardFormLtOnePreset(
      chipLabel: "Microscopic Scale: 0.000000231 → 2.31 × 10⁻⁷",
      sfMode: 0,
      p1: "0.000000231",
    ),

    // Mode 1: Standard Form A × 10^-n -> Ordinary Decimal
    StandardFormLtOnePreset(
      chipLabel: "Expand to Decimal: 8.5 × 10⁻³ → 0.0085",
      sfMode: 1,
      p1: "8.5",
      p2: "3",
    ),
    StandardFormLtOnePreset(
      chipLabel: "Expand to Decimal: 4.07 × 10⁻⁴ → 0.000407",
      sfMode: 1,
      p1: "4.07",
      p2: "4",
    ),

    // Mode 2: Common Fraction -> Decimal -> Standard Form
    StandardFormLtOnePreset(
      chipLabel: "Fraction → Standard Form: 1/8 → 0.125 → 1.25 × 10⁻¹",
      sfMode: 2,
      p1: "1",
      p2: "8",
    ),
    StandardFormLtOnePreset(
      chipLabel: "Fraction → Standard Form: 3/400 → 0.0075 → 7.5 × 10⁻³",
      sfMode: 2,
      p1: "3",
      p2: "400",
    ),

    // Mode 3: Compare & Order Small Numbers
    StandardFormLtOnePreset(
      chipLabel: "Compare Small Numbers: 0.0058, 0.00092, 0.041",
      sfMode: 3,
      p1: "0.0058, 0.00092, 0.041",
    ),
  ];

  // ===========================================================================
  // PARSING & FORMATTING HELPERS
  // ===========================================================================
  /// Converts any signed integer exponent (e.g. `-7`, `-12`) into clean Unicode
  /// superscripts (`⁻⁷`, `⁻¹²`) for plain-text badges and canvas painters.
  static String toSuperscript(int value) {
    const Map<String, String> map = {
      '-': '⁻',
      '0': '⁰',
      '1': '¹',
      '2': '²',
      '3': '³',
      '4': '⁴',
      '5': '⁵',
      '6': '⁶',
      '7': '⁷',
      '8': '⁸',
      '9': '⁹',
    };
    return value.toString().split('').map((c) => map[c] ?? c).join();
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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|¯)');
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
          case '¯':
            out.write('\\bar{}');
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
      List<StandardFormLtOneStep> steps,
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

  /// Parses & converts a decimal string strictly inside `(0, 1)` into its
  /// exact standard-form components (`A`, `n` for `10^-n`, hop steps & place rows).
  static ({
  String cleanDecimal,
  String sigA,
  int nHops,
  String standardLaTeX,
  String standardPlain,
  String barCharLaTeX,
  List<DecimalHopStep> hops,
  List<SmallPlaceValueRow> placeRows,
  }) _analyzeSmallDecimal(String raw) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(' ', '')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw const FormatException(
        'Please enter a decimal less than 1 (e.g. 0.005812 or 0.23).',
      );
    }
    if (s.startsWith('-')) {
      throw const FormatException(
        'Please enter a positive decimal strictly between 0 and 1.',
      );
    }
    if (s.startsWith('.')) s = '0$s';
    if (!RegExp(r'^0\.\d+$').hasMatch(s)) {
      throw FormatException(
        '"$raw" is not a decimal strictly between 0 and 1 (e.g. enter 0.005812 or 0.031).',
      );
    }

    // Trim trailing zeros after the last non-zero digit
    final String fracRaw = s.substring(2);
    final int lastNonZeroIdx = fracRaw.lastIndexOf(RegExp(r'[1-9]'));
    if (lastNonZeroIdx == -1) {
      throw const FormatException(
        '0.0 is zero, not a positive number less than 1 — please enter a decimal with at least one non-zero digit (e.g. 0.005812).',
      );
    }
    if (lastNonZeroIdx > 14) {
      throw const FormatException(
        'Please keep fractional digits to 15 or fewer for clear place-value display.',
      );
    }

    final String cleanFrac = fracRaw.substring(0, lastNonZeroIdx + 1);
    final String cleanDec = '0.$cleanFrac';

    // Number of hops right = index of first non-zero digit + 1
    int firstNonZeroIdx = 0;
    while (firstNonZeroIdx < cleanFrac.length && cleanFrac[firstNonZeroIdx] == '0') {
      firstNonZeroIdx++;
    }
    final int nHops = firstNonZeroIdx + 1;

    // Build significand A with decimal point right after the first non-zero digit
    final String beforeDot = cleanFrac[firstNonZeroIdx];
    final String afterDot = cleanFrac.substring(firstNonZeroIdx + 1);
    final String sigA = afterDot.isEmpty ? beforeDot : '$beforeDot.$afterDot';

    // Build each decimal hop step
    final List<DecimalHopStep> hops = [];
    for (int h = 0; h < nHops; h++) {
      final int hopNum = h + 1;
      final String passed = cleanFrac[h];
      final String leftPart = cleanFrac.substring(0, hopNum);
      final String rightPart = cleanFrac.substring(hopNum);
      final String view = rightPart.isEmpty
          ? '0$leftPart.'
          : '0$leftPart.$rightPart';
      hops.add(DecimalHopStep(
        hopNumber: hopNum,
        passedDigit: passed,
        shiftedView: view,
        negativePowerLaTeX: '10^{-$hopNum}',
      ));
    }

    // Build place-value rows up to nHops (and all significant fractional digits)
    final int showCount = math.max(nHops, math.min(cleanFrac.length, 6));
    final List<SmallPlaceValueRow> placeRows = [];
    for (int k = 1; k <= showCount; k++) {
      final int pow10 = math.pow(10, k).round();
      final String decPlace = '0.${'0' * (k - 1)}1';
      final String dSym = k <= cleanFrac.length ? cleanFrac[k - 1] : '0';
      placeRows.add(SmallPlaceValueRow(
        negativePower: -k,
        powerLaTeX: '10^{-$k}',
        fractionLaTeX: '\\frac{1}{$pow10}',
        decimalPlace: decPlace,
        digitSymbol: dSym,
        termContributionLaTeX: '$dSym \\times 10^{-$k}',
      ));
    }

    final String stdTex = '$sigA \\times 10^{-$nHops}';
    final String stdPlain = '$sigA × 10${toSuperscript(-nHops)}';
    final String barTex = '\\bar{$nHops}';

    return (
    cleanDecimal: cleanDec,
    sigA: sigA,
    nHops: nHops,
    standardLaTeX: stdTex,
    standardPlain: stdPlain,
    barCharLaTeX: barTex,
    hops: hops,
    placeRows: placeRows,
    );
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static StandardFormLtOneResult solve({
    required int sfMode,
    String p1Raw = '',
    String p2Raw = '',
  }) {
    try {
      switch (sfMode) {
        case 0:
          return _solveDecimalToStandardForm(p1Raw);
        case 1:
          return _solveStandardFormToDecimal(
            sigRaw: p1Raw,
            negExpRaw: p2Raw,
          );
        case 2:
          return _solveFractionToStandardForm(
            numRaw: p1Raw,
            denRaw: p2Raw,
          );
        case 3:
          return _solveCompareSmallNumbers(p1Raw);
        default:
          return StandardFormLtOneResult.error(
            sfMode: sfMode,
            message: 'Unknown Standard Form (< 1) mode.',
          );
      }
    } catch (e) {
      return StandardFormLtOneResult.error(
        sfMode: sfMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: DECIMAL < 1 → STANDARD FORM A × 10⁻ⁿ
  // ===========================================================================
  static StandardFormLtOneResult _solveDecimalToStandardForm(String raw) {
    final info = _analyzeSmallDecimal(raw);
    final int n = info.nHops;

    final List<StandardFormLtOneStep> steps = [
      StandardFormLtOneStep(
        stepNumber: 1,
        ruleUsed: 'Standard Form Condition for Numbers < 1: A × 10⁻ⁿ (1 ≤ A < 10)',
        title: 'Step 1: Locate the First Non-Zero Digit (**${info.sigA[0]}**) & Count Rightward Decimal Hops ($n Hop${n > 1 ? "s" : ""})!',
        description:
        '• Standard form requires a single non-zero digit before the decimal point (**\$1 \\le A < 10\$**) multiplied by a negative power of **10** (**\$10^{-n}\$**).\n'
            '• Moving the decimal point **rightward** past **\$${n}\$** digit(s) gives **\$A = \\mathbf{${info.sigA}}\$** and **\$n = \\mathbf{$n}\$** (negative exponent **\$-${n}\$**)!',
        mathLinesLaTeX: [
          '${info.cleanDecimal} \\to A = \\mathbf{${info.sigA}}, \\quad n = \\mathbf{$n}',
          '\\text{Power of } 10 = \\mathbf{10^{-$n}}',
        ],
        isRuleRecall: true,
      ),
      StandardFormLtOneStep(
        stepNumber: 2,
        ruleUsed: 'Trace Every Rightward Decimal Hop',
        title: 'Step 2: Hop Across ${info.hops.length} Place-Value Column(s) to Reach **\$${info.standardLaTeX}\$**!',
        description:
        '• Each hop right multiplies by **10**, so we balance by multiplying by **\$10^{-1}\$** per hop:\n'
            '${info.hops.map((h) => '  – **Hop ${h.hopNumber}:** Pass digit **${h.passedDigit}** (**\$${h.negativePowerLaTeX}\$**) → **\$${h.shiftedView}\$**').join('\n')}',
        mathLinesLaTeX: [
          for (final h in info.hops)
            '\\text{Hop ${h.hopNumber} } (\\text{past } ${h.passedDigit}): \\; ${h.shiftedView} \\; (${h.negativePowerLaTeX})',
        ],
      ),
      StandardFormLtOneStep(
        stepNumber: 3,
        ruleUsed: 'Write Final Standard Form & Preview Logarithm Characteristic',
        title: 'Step 3: Final Standard Form = **\$${info.standardLaTeX}\$** → Log Characteristic = **\$${info.barCharLaTeX}\$** ✓!',
        description:
        '• **Standard Form:** **\$${info.cleanDecimal} = \\mathbf{${info.standardLaTeX}}\$**.\n'
            '• **Logarithm Bridge:** Because the exponent of 10 is **\$-${n}\$**, its logarithm in SS2 bar notation starts with characteristic **\$\\mathbf{${info.barCharLaTeX}}\$** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; ${info.cleanDecimal} = \\mathbf{${info.standardLaTeX}}',
          '\\text{Log Characteristic Preview: } \\mathbf{${info.barCharLaTeX}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Standard Form (< 1): } ${info.cleanDecimal} = \\mathbf{${info.standardLaTeX}}';
    return StandardFormLtOneResult(
      sfMode: 0,
      ruleRecallTitle: 'Numbers Less Than 1 Have NEGATIVE Powers of 10 (10⁻ⁿ)!',
      ruleRecallBody:
      'Count how many digits the decimal point moves **to the right** until it sits immediately after the **first non-zero digit** — that count **\$n\$** becomes the negative exponent **\$-${n}\$** (and the bar characteristic **\$\\bar{$n}\$** in logarithms)!',
      hopSteps: info.hops,
      placeRows: info.placeRows,
      finalAnswersLaTeX: {
        'Decimal Input': info.cleanDecimal,
        'Significand (A)': '\\mathbf{${info.sigA}}',
        'Standard Form': '\\mathbf{${info.standardLaTeX}}',
        'Log Characteristic': '\\mathbf{${info.barCharLaTeX}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; ${info.cleanDecimal} = \\mathbf{${info.standardLaTeX}}',
      ]),
      steps: steps,
      canvasData: StandardFormLtOneCanvasData(
        totalSteps: steps.length,
        visualKind: StandardFormLtOneVisualKind.hopAnimatorBoard,
        inputDisplay: info.cleanDecimal,
        significandText: info.sigA,
        exponentN: n,
        standardFormPlain: info.standardPlain,
        standardFormLaTeX: info.standardLaTeX,
        barCharLaTeX: info.barCharLaTeX,
        hopSteps: info.hops,
        placeRows: info.placeRows,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Moved } $n \\text{ place(s) right to } ${info.sigA} \\implies \\mathbf{${info.standardLaTeX}} \\; (\\text{Char: } ${info.barCharLaTeX})',
        card1Title: 'Significand A',
        card1LaTeX: '\\mathbf{${info.sigA}}',
        card2Title: 'Power of 10',
        card2LaTeX: '\\mathbf{10^{-$n}}',
        card3Title: 'Standard Form',
        card3LaTeX: '\\mathbf{${info.standardLaTeX}}',
        bottomSummaryLaTeX:
        '\\therefore \\; ${info.cleanDecimal} = \\mathbf{${info.standardLaTeX}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: STANDARD FORM A × 10⁻ⁿ → ORDINARY DECIMAL
  // ===========================================================================
  static StandardFormLtOneResult _solveStandardFormToDecimal({
    required String sigRaw,
    required String negExpRaw,
  }) {
    final String sClean = MathInputSanitizer.sanitize(sigRaw)
        .replaceAll(' ', '')
        .replaceAll(',', '')
        .trim();
    if (sClean.isEmpty || !RegExp(r'^\d+(\.\d+)?$').hasMatch(sClean)) {
      throw const FormatException(
        'Please enter a valid significand A (e.g. 8.5 or 4.07).',
      );
    }
    final double aVal = double.parse(sClean);
    if (aVal < 1.0 || aVal >= 10.0) {
      throw FormatException(
        'In standard form A × 10⁻ⁿ, A must satisfy 1 ≤ A < 10 (you entered $sClean).',
      );
    }

    final String expClean = MathInputSanitizer.sanitize(negExpRaw)
        .replaceAll('−', '-')
        .replaceAll(' ', '')
        .trim();
    final int? nRaw = int.tryParse(expClean);
    if (nRaw == null || nRaw.abs() == 0 || nRaw.abs() > 12) {
      throw const FormatException(
        'Please enter the exponent magnitude n (e.g. 3 or -3 for 10⁻³).',
      );
    }
    final int n = nRaw.abs();

    final List<String> parts = sClean.split('.');
    final String intPart = parts[0];
    final String fracPart = parts.length > 1 ? parts[1] : '';
    final String allDigits = '$intPart$fracPart';

    // Shifting decimal point `n` places left from right after `intPart`:
    // Need `n - 1` zeros between decimal point and the first digit of `allDigits`!
    final int leadingZerosAfterDot = math.max(0, n - intPart.length);
    final String ordinaryDec =
        '0.${'0' * leadingZerosAfterDot}$allDigits';

    final String stdTex = '$sClean \\times 10^{-$n}';
    final String stdPlain = '$sClean × 10${toSuperscript(-n)}';

    final List<StandardFormLtOneStep> steps = [
      StandardFormLtOneStep(
        stepNumber: 1,
        ruleUsed: 'Negative Exponent Meaning: 10⁻ⁿ = 1 ÷ 10ⁿ (Shift Left by n Places)',
        title: 'Step 1: Shift the Decimal Point of **\$${sClean}\$** **\$${n}\$** Place(s) to the **LEFT**!',
        description:
        '• Multiplying by **\$10^{-$n}\$** is the same as dividing by **\$10^{$n}\$**, which moves the decimal point **\$${n}\$** place(s) to the **LEFT**.\n'
            '• Since there is **${intPart.length}** digit before the point, insert **$leadingZerosAfterDot** zero(s) right after the decimal point → **\$\\mathbf{$ordinaryDec}\$** ✓!',
        mathLinesLaTeX: [
          '$stdTex = \\frac{$sClean}{10^{$n}} = \\mathbf{$ordinaryDec}',
        ],
        isRuleRecall: true,
      ),
    ];

    final String hTex =
        '\\textbf{Standard Form to Decimal: } $stdTex = \\mathbf{$ordinaryDec}';
    return StandardFormLtOneResult(
      sfMode: 1,
      ruleRecallTitle: 'Converting A × 10⁻ⁿ to Ordinary Decimal: Shift Left by n Places!',
      ruleRecallBody:
      'When converting **from** standard form with a negative exponent **\$-${n}\$** back to an ordinary decimal, move the decimal point **LEFT** (filling empty spaces with zeros)!',
      finalAnswersLaTeX: {
        'Standard Form': stdTex,
        'Zeros After Decimal Point': '$leadingZerosAfterDot',
        'Ordinary Decimal': '\\mathbf{$ordinaryDec}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $stdTex = \\mathbf{$ordinaryDec}',
      ]),
      steps: steps,
      canvasData: StandardFormLtOneCanvasData(
        totalSteps: 1,
        visualKind: StandardFormLtOneVisualKind.reverseShiftBoard,
        inputDisplay: ordinaryDec,
        significandText: sClean,
        exponentN: n,
        standardFormPlain: stdPlain,
        standardFormLaTeX: stdTex,
        barCharLaTeX: '\\bar{$n}',
        stage1HighlightSteps: const [1],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Shifted } $n \\text{ place(s) LEFT from } $sClean \\implies \\mathbf{$ordinaryDec}',
        card1Title: 'Standard Form',
        card1LaTeX: stdTex,
        card2Title: 'Shift Direction',
        card2LaTeX: '$n \\text{ Left}',
        card3Title: 'Ordinary Decimal',
        card3LaTeX: '\\mathbf{$ordinaryDec}',
        bottomSummaryLaTeX: '\\therefore \\; $stdTex = \\mathbf{$ordinaryDec}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: COMMON FRACTION a/b → DECIMAL → STANDARD FORM
  // ===========================================================================
  static StandardFormLtOneResult _solveFractionToStandardForm({
    required String numRaw,
    required String denRaw,
  }) {
    final String nStr = MathInputSanitizer.sanitize(numRaw).trim();
    final String dStr = MathInputSanitizer.sanitize(denRaw).trim();
    final int? num = int.tryParse(nStr);
    final int? den = int.tryParse(dStr);
    if (num == null || den == null || num <= 0 || den <= 0) {
      throw const FormatException(
        'Please enter positive whole numbers for numerator and denominator (e.g. 1 and 8, or 3 and 400).',
      );
    }
    if (num >= den) {
      throw FormatException(
        'Fraction $num/$den is ≥ 1! This module focuses on numbers strictly less than 1 (numerator < denominator).',
      );
    }

    final double decVal = num / den;
    String decStr = decVal.toStringAsFixed(12);
    decStr = decStr.replaceFirst(RegExp(r'0+$'), '');
    if (decStr.endsWith('.')) decStr = decStr.substring(0, decStr.length - 1);

    final sf = _analyzeSmallDecimal(decStr);

    final List<StandardFormLtOneStep> steps = [
      StandardFormLtOneStep(
        stepNumber: 1,
        ruleUsed: 'Divide Numerator by Denominator to Obtain Decimal',
        title: 'Step 1: Divide **\$$num \\div $den\$** → Decimal = **\$${sf.cleanDecimal}\$**!',
        description:
        '• **\$\\frac{$num}{$den} = $num \\div $den = \\mathbf{${sf.cleanDecimal}}\$**.',
        mathLinesLaTeX: ['\\frac{$num}{$den} = \\mathbf{${sf.cleanDecimal}}'],
        isRuleRecall: true,
      ),
      StandardFormLtOneStep(
        stepNumber: 2,
        ruleUsed: 'Express Decimal in Standard Form A × 10⁻ⁿ',
        title: 'Step 2: Move Decimal Point **${sf.nHops}** Place(s) Right → **\$${sf.standardLaTeX}\$** ✓!',
        description:
        '• First non-zero digit is **${sf.sigA[0]}** after **${sf.nHops}** rightward hop(s) → **\$\\mathbf{${sf.standardLaTeX}}\$** ✓!',
        mathLinesLaTeX: [
          '\\therefore \\; \\frac{$num}{$den} = ${sf.cleanDecimal} = \\mathbf{${sf.standardLaTeX}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Fraction to Standard Form: } \\frac{$num}{$den} = ${sf.cleanDecimal} = \\mathbf{${sf.standardLaTeX}}';
    return StandardFormLtOneResult(
      sfMode: 2,
      ruleRecallTitle: 'Fraction → Decimal → Standard Form: Divide First, Then Count Hops!',
      ruleRecallBody:
      'First convert **\$\\frac{a}{b}\$** into an ordinary decimal less than 1, then count rightward hops to write **\$A \\times 10^{-n}\$**!',
      hopSteps: sf.hops,
      placeRows: sf.placeRows,
      finalAnswersLaTeX: {
        'Fraction': '\\frac{$num}{$den}',
        'Decimal Form': '\\mathbf{${sf.cleanDecimal}}',
        'Standard Form': '\\mathbf{${sf.standardLaTeX}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\frac{$num}{$den} = \\mathbf{${sf.standardLaTeX}}',
      ]),
      steps: steps,
      canvasData: StandardFormLtOneCanvasData(
        totalSteps: steps.length,
        visualKind: StandardFormLtOneVisualKind.fractionBridgeBoard,
        inputDisplay: sf.cleanDecimal,
        significandText: sf.sigA,
        exponentN: sf.nHops,
        standardFormPlain: sf.standardPlain,
        standardFormLaTeX: sf.standardLaTeX,
        barCharLaTeX: sf.barCharLaTeX,
        hopSteps: sf.hops,
        placeRows: sf.placeRows,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\frac{$num}{$den} = ${sf.cleanDecimal} = \\mathbf{${sf.standardLaTeX}}',
        card1Title: 'Fraction',
        card1LaTeX: '\\frac{$num}{$den}',
        card2Title: 'Decimal',
        card2LaTeX: sf.cleanDecimal,
        card3Title: 'Standard Form',
        card3LaTeX: '\\mathbf{${sf.standardLaTeX}}',
        bottomSummaryLaTeX:
        '\\frac{$num}{$den} = ${sf.cleanDecimal} = \\mathbf{${sf.standardLaTeX}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: COMPARE & ORDER SMALL NUMBERS IN STANDARD FORM
  // ===========================================================================
  static StandardFormLtOneResult _solveCompareSmallNumbers(String rawList) {
    final List<String> tokens = MathInputSanitizer.sanitize(rawList)
        .split(RegExp(r'[,;\n]+'))
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.length < 2 || tokens.length > 6) {
      throw const FormatException(
        'Please enter between 2 and 6 small decimals separated by commas (e.g. 0.0058, 0.00092, 0.041).',
      );
    }

    final List<ComparedSmallNumber> items = [];
    for (int i = 0; i < tokens.length; i++) {
      final info = _analyzeSmallDecimal(tokens[i]);
      items.add(ComparedSmallNumber(
        label: 'Item ${i + 1}',
        originalDisplay: info.cleanDecimal,
        significandA: info.sigA,
        exponentN: -info.nHops,
        standardLaTeX: info.standardLaTeX,
        standardPlain: info.standardPlain,
        numericValue: double.parse(info.cleanDecimal),
      ));
    }

    final List<ComparedSmallNumber> asc = List.of(items)
      ..sort((a, b) => a.numericValue.compareTo(b.numericValue));

    final List<StandardFormLtOneStep> steps = [
      StandardFormLtOneStep(
        stepNumber: 1,
        ruleUsed: 'Convert All Numbers to Standard Form A × 10⁻ⁿ',
        title: 'Step 1: Rewrite Every Number in Standard Form to Compare Exponents First!',
        description: items
            .map((c) => '• **${c.originalDisplay}** = **\$${c.standardLaTeX}\$**')
            .join('\n'),
        mathLinesLaTeX: [
          for (final c in items) '${c.originalDisplay} = \\mathbf{${c.standardLaTeX}}',
        ],
        isRuleRecall: true,
      ),
      StandardFormLtOneStep(
        stepNumber: 2,
        ruleUsed: 'Compare Negative Exponents (−5 < −3 < −2): Larger Negative Power = Smaller Number!',
        title: 'Step 2: Smallest = **${asc.first.originalDisplay}** (**\$${asc.first.standardLaTeX}\$**), Largest = **${asc.last.originalDisplay}** (**\$${asc.last.standardLaTeX}\$**) ✓!',
        description:
        '• **Exam Guardrail:** **\$-5\$** is smaller than **\$-3\$**, so **\$10^{-5}\$** is much smaller than **\$10^{-3}\$**!\n'
            '• **Ascending Order (Smallest → Largest):** **${asc.map((c) => c.originalDisplay).join(' < ')}** ✓!',
        mathLinesLaTeX: [
          '\\text{Ascending: } ${asc.map((c) => c.standardLaTeX).join(" < ")}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Compare Small Numbers: } ${asc.first.originalDisplay} \\; (\\text{Smallest}) \\; \\dots \\; ${asc.last.originalDisplay} \\; (\\text{Largest})';
    return StandardFormLtOneResult(
      sfMode: 3,
      ruleRecallTitle: 'Comparing Small Numbers: Watch the Negative Sign on the Power of 10!',
      ruleRecallBody:
      'A more negative exponent like **\$10^{-6}\$** means **more leading zeros** (a smaller number), whereas **\$10^{-2}\$** is much larger!',
      comparedItems: asc,
      finalAnswersLaTeX: {
        'Smallest': '\\mathbf{${asc.first.standardLaTeX}}',
        'Largest': '\\mathbf{${asc.last.standardLaTeX}}',
        'Ascending Order': asc.map((c) => c.originalDisplay).join(' < '),
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{Ascending: } ${asc.map((c) => c.standardLaTeX).join(" < ")}',
      ]),
      steps: steps,
      canvasData: StandardFormLtOneCanvasData(
        totalSteps: steps.length,
        visualKind: StandardFormLtOneVisualKind.comparisonBoard,
        comparedItems: asc,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Sorted Smallest } \\to \\text{ Largest by Exact Value}',
        card1Title: 'Smallest',
        card1LaTeX: '\\mathbf{${asc.first.standardLaTeX}}',
        card2Title: 'Largest',
        card2LaTeX: '\\mathbf{${asc.last.standardLaTeX}}',
        card3Title: 'Items Compared',
        card3LaTeX: '${asc.length}',
        bottomSummaryLaTeX:
        '\\text{Order: } ${asc.map((c) => c.originalDisplay).join(" < ")}',
      ),
    );
  }
}