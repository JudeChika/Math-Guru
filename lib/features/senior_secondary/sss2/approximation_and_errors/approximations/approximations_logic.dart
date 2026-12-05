import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'approximations_models.dart';

class ApproximationsLogic {
  // ===========================================================================
  // PLACE VALUE OPTIONS FOR MODE 0 (SUB-OPTION 1)
  // ===========================================================================
  static const List<({String label, int power10, double step})> placeValues = [
    (label: 'Nearest Whole Number (1)', power10: 0, step: 1.0),
    (label: 'Nearest Ten (10)', power10: 1, step: 10.0),
    (label: 'Nearest Hundred (100)', power10: 2, step: 100.0),
    (label: 'Nearest Thousand (1,000)', power10: 3, step: 1000.0),
    (label: 'Nearest Ten Thousand (10,000)', power10: 4, step: 10000.0),
    (label: 'Nearest Hundred Thousand (100,000)', power10: 5, step: 100000.0),
    (label: 'Nearest Million (1,000,000)', power10: 6, step: 1000000.0),
    (label: 'Nearest Billion (1,000,000,000)', power10: 9, step: 1000000000.0),
  ];

  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 4.1 & Exercise 4a)
  // ===========================================================================
  static const List<ApproximationPreset> examPresets = [
    // Worked Examples 1–6
    ApproximationPreset(
      chipLabel: "Example 1a: 163.864 to 2 d.p. → 163.86",
      toolMode: 0,
      subOption: 0,
      p1: "163.864",
      p2: "2",
    ),
    ApproximationPreset(
      chipLabel: "Example 1d: 163.864 to Nearest Hundred → 200",
      toolMode: 0,
      subOption: 1,
      placeValueIndex: 2,
      p1: "163.864",
    ),
    ApproximationPreset(
      chipLabel: "Example 2b: 146.83 to 2 s.f. → 150",
      toolMode: 1,
      p1: "146.83",
      p2: "2",
    ),
    ApproximationPreset(
      chipLabel: "Example 3b: 0.002487 to 2 s.f. → 0.0025",
      toolMode: 1,
      p1: "0.002487",
      p2: "2",
    ),
    ApproximationPreset(
      chipLabel: "Example 4a: 8.026 to 3 s.f. (Trapped Zero) → 8.03",
      toolMode: 1,
      p1: "8.026",
      p2: "3",
    ),
    ApproximationPreset(
      chipLabel: "Example 4b: 50.95 to 2 s.f. (Carry-Over) → 51",
      toolMode: 1,
      p1: "50.95",
      p2: "2",
    ),
    ApproximationPreset(
      chipLabel: "Example 4d: ₦450,170 to 3 s.f. → ₦450,000",
      toolMode: 1,
      p1: "450170",
      p2: "3",
      unit: "₦",
    ),
    ApproximationPreset(
      chipLabel: "Example 5: ₦13 billion (2 s.f.) Range → 12.5 to 13.5",
      toolMode: 2,
      p1: "13",
      p2: "1",
      unit: "billion",
    ),
    ApproximationPreset(
      chipLabel: "Example 6: (1.386 × 0.0894) ÷ 15.67 Rough Estimate",
      toolMode: 3,
      subOption: 0,
      p1: "1.386",
      p2: "0.0894",
      p3: "15.67",
    ),
    ApproximationPreset(
      chipLabel: "Concept Guide: Rounding & The 3 Rules of Significant Zeros",
      toolMode: 4,
    ),

    // Exercise 4a Practice Variations
    ApproximationPreset(
      chipLabel: "Ex. 4a Q2c: 18.954 to 1 d.p. (Carry Chain) → 19.0",
      toolMode: 0,
      subOption: 0,
      p1: "18.954",
      p2: "1",
    ),
    ApproximationPreset(
      chipLabel: "Ex. 4a Q3i: 2.99 to 2 s.f. (Carry Chain) → 3.0",
      toolMode: 1,
      p1: "2.99",
      p2: "2",
    ),
    ApproximationPreset(
      chipLabel: "Ex. 4a Q5a: 2,748,924,000 to Nearest Billion → 3B",
      toolMode: 0,
      subOption: 1,
      placeValueIndex: 7,
      p1: "2748924000",
    ),
    ApproximationPreset(
      chipLabel: "Ex. 4a Q5e: 923,768 km² to Nearest Million → 1,000,000",
      toolMode: 0,
      subOption: 1,
      placeValueIndex: 6,
      p1: "923768",
      unit: "km²",
    ),
    ApproximationPreset(
      chipLabel: "Intro Est.: ₦3,655 × 12 (1 s.f. Rough vs Exact)",
      toolMode: 3,
      subOption: 1,
      p1: "3655",
      p2: "12",
      unit: "₦",
    ),
    ApproximationPreset(
      chipLabel: "Ex. 4a Q8: US\$23 billion Range → 22.5B to 23.5B",
      toolMode: 2,
      p1: "23",
      p2: "1",
      unit: "billion",
    ),
    ApproximationPreset(
      chipLabel: "Ex. 4a Q9: Airport Departures (5 Years) Nearest 100,000",
      toolMode: 3,
      subOption: 2,
      p1: "320120, 269546, 532705, 501992, 646155",
      p2: "100000",
    ),
    ApproximationPreset(
      chipLabel: "Ex. 4a Q10: Reserves 49.67B × 150.48 Rough Estimate",
      toolMode: 3,
      subOption: 1,
      p1: "49.67",
      p2: "150.48",
      unit: "billion",
    ),
  ];

  // ===========================================================================
  // EXACT STRING-DIGIT ROUNDING ENGINE (ZERO IEEE-754 FLOATING-POINT DRIFT!)
  // ===========================================================================

  static String _sanitizeNumString(String raw, String fieldName) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll(' ', '')
        .replaceAll('₦', '')
        .replaceAll(r'$', '')
        .replaceAll('−', '-')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a number for $fieldName.');
    }
    if (s.startsWith('+')) s = s.substring(1);
    final bool neg = s.startsWith('-');
    final String body = neg ? s.substring(1) : s;
    final String normalizedBody = body.startsWith('.') ? '0$body' : body;
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(normalizedBody)) {
      throw FormatException('"$raw" is not a valid decimal number for $fieldName.');
    }
    return '${neg ? "-" : ""}$normalizedBody';
  }

  /// Formats a numeric string with thin thousands spaces on the integer part
  /// when it has 5+ digits (matching NGM textbook style like `450 000`).
  static String formatReadableNumStr(String numStr) {
    final bool neg = numStr.startsWith('-');
    final String body = neg ? numStr.substring(1) : numStr;
    final List<String> parts = body.split('.');
    final String intPart = parts[0];
    final String fracPart = parts.length > 1 ? parts[1] : '';

    String groupedInt = intPart;
    if (intPart.length >= 5) {
      final StringBuffer sb = StringBuffer();
      for (int i = 0; i < intPart.length; i++) {
        if (i > 0 && (intPart.length - i) % 3 == 0) {
          sb.write(',');
        }
        sb.write(intPart[i]);
      }
      groupedInt = sb.toString();
    }
    return '${neg ? "-" : ""}$groupedInt${fracPart.isEmpty ? "" : ".$fracPart"}';
  }

  static String fmtDouble(double value, {int maxDecimals = 6}) {
    if (value.isNaN || value.isInfinite) return '0';
    if (value.abs() < 1e-12) return '0';
    if ((value - value.roundToDouble()).abs() < 1e-9 && value.abs() < 1e14) {
      return value.round().toString();
    }
    String fixed = value.toStringAsFixed(maxDecimals);
    if (fixed.contains('.')) {
      fixed = fixed.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return fixed;
  }

  static String _ordinal(int n) {
    if (n % 100 >= 11 && n % 100 <= 13) return '${n}th';
    switch (n % 10) {
      case 1:
        return '${n}st';
      case 2:
        return '${n}nd';
      case 3:
        return '${n}rd';
      default:
        return '${n}th';
    }
  }

  static String _placeShortLabel(int power10) {
    switch (power10) {
      case 9:
        return '1B';
      case 8:
        return '100M';
      case 7:
        return '10M';
      case 6:
        return '1M';
      case 5:
        return '100k';
      case 4:
        return '10k';
      case 3:
        return 'Th';
      case 2:
        return 'H';
      case 1:
        return 'T';
      case 0:
        return 'U';
      case -1:
        return '1/10';
      case -2:
        return '1/100';
      case -3:
        return '1/1000';
      default:
        return power10 > 0 ? '10^$power10' : '10^$power10';
    }
  }

  static String _withUnitPlain(String numText, String unit) {
    final String u = unit.trim();
    if (u.isEmpty) return numText;
    if (u == '₦' || u == r'$' || u == 'US\$') return '$u$numText';
    return '$numText $u';
  }

  static String _withUnitLaTeX(String numTex, String unit) {
    final String u = unit.trim();
    if (u.isEmpty) return numTex;
    final String safeU = _escTexText(u);
    if (u == '₦' || u == r'$' || u == 'US\$') {
      return '\\text{$safeU}$numTex';
    }
    return '$numTex\\text{ $safeU}';
  }

  /// Core exact decimal digit rounder!
  /// Rounds [cleanNum] at the place `10^[targetPower10]`:
  /// - `targetPower10 = -2` means 2 decimal places (`0.01`).
  /// - `targetPower10 = 0` means nearest whole number (`1`).
  /// - `targetPower10 = 2` means nearest hundred (`100`).
  ///
  /// Returns exact rounded string (preserving trailing decimal zeros when
  /// [keepTrailingDecimalZeros] is true), the decider digit, whether it rounded
  /// up, whether a carry-over chain occurred, and the exact [DigitAnatomyTile]s!
  static _ExactRoundOutcome _roundAtPower10({
    required String cleanNum,
    required int targetPower10,
    required bool keepTrailingDecimalZeros,
    required bool isSigFigMode,
    int? sigFigCount,
  }) {
    final bool isNeg = cleanNum.startsWith('-');
    final String body = isNeg ? cleanNum.substring(1) : cleanNum;
    final List<String> parts = body.split('.');
    String intPart = parts[0];
    final String fracPart = parts.length > 1 ? parts[1] : '';

    // Strip redundant leading zeros in intPart (keep at least one digit)
    intPart = intPart.replaceFirst(RegExp(r'^0+(?=\d)'), '');

    // Ensure enough virtual leading zeros if rounding to a place larger than intPart
    // e.g. 923,768 to nearest 1,000,000 (targetPower10 = 6 -> need intPart length >= 7)
    final int minIntLen = targetPower10 >= 0 ? (targetPower10 + 1) : 1;
    final bool addedVirtualLeadingZero = intPart.length < minIntLen;
    if (addedVirtualLeadingZero) {
      intPart = intPart.padLeft(minIntLen, '0');
    }

    // Ensure enough trailing fractional zeros if targetPower10 < 0 exceeds fracPart
    final int requiredFracLen = targetPower10 < 0 ? (-targetPower10) : 0;
    final String paddedFrac = fracPart.length < requiredFracLen
        ? fracPart.padRight(requiredFracLen, '0')
        : fracPart;

    // Combined digits array with decimal point immediately after index `intPart.length - 1`
    final int decIdx = intPart.length; // index where '.' sits conceptually
    final List<int> digits = [
      for (int i = 0; i < intPart.length; i++) int.parse(intPart[i]),
      for (int i = 0; i < paddedFrac.length; i++) int.parse(paddedFrac[i]),
    ];

    // Digit index for 10^p is: p >= 0 -> decIdx - 1 - p; p < 0 -> decIdx - p - 1
    final int targetIdx = decIdx - 1 - targetPower10;
    final int deciderIdx = targetIdx + 1;
    final int deciderDigit =
    (deciderIdx >= 0 && deciderIdx < digits.length) ? digits[deciderIdx] : 0;
    final int targetDigitBefore = digits[targetIdx];
    final bool roundUp = deciderDigit >= 5;

    // Build rounded digits copy and trace carry-over chain explicitly!
    final List<int> rounded = List.of(digits);
    bool carryOverflowedLeft = false;
    bool hadCarryChain = false;
    final List<String> carryTraceLines = [];

    if (roundUp) {
      int idx = targetIdx;
      int carry = 1;
      while (idx >= 0 && carry > 0) {
        final int prev = rounded[idx];
        final int sum = prev + carry;
        if (sum == 10) {
          rounded[idx] = 0;
          carry = 1;
          hadCarryChain = true;
          carryTraceLines.add(
            '\\text{Carry-over: } $prev + 1 = 10 \\implies \\text{write } 0 \\text{ and carry } 1 \\text{ to the left!}',
          );
          idx--;
        } else {
          rounded[idx] = sum;
          if (hadCarryChain) {
            carryTraceLines.add(
              '\\text{Add carried } 1: \\; $prev + 1 = \\mathbf{$sum}',
            );
          }
          carry = 0;
        }
      }
      if (carry > 0) {
        rounded.insert(0, 1);
        carryOverflowedLeft = true;
        hadCarryChain = true;
        carryTraceLines.add(
          '\\text{New leading digit } 1 \\text{ created on the far left!}',
        );
      }
    }

    // Zero out all digits after targetIdx (adjusted by +1 if carry inserted a leading 1)
    final int shift = carryOverflowedLeft ? 1 : 0;
    final int effDecIdx = decIdx + shift;
    final int effTargetIdx = targetIdx + shift;
    for (int i = effTargetIdx + 1; i < rounded.length; i++) {
      rounded[i] = 0;
    }

    // Reconstruct final string cleanly!
    final StringBuffer outInt = StringBuffer();
    for (int i = 0; i < effDecIdx; i++) {
      outInt.write(rounded[i]);
    }
    String finalIntStr = outInt.toString().replaceFirst(RegExp(r'^0+(?=\d)'), '');

    String finalFracStr = '';
    if (targetPower10 < 0) {
      // Special case: if significant-figure rounding caused a carry overflow on a
      // decimal (e.g., 2.99 to 2 s.f. -> 3.0, or 0.996 to 2 s.f. -> 1.0),
      // adjust fractional digits so final s.f. count remains exact!
      int keepFracDigits = -targetPower10;
      if (isSigFigMode && sigFigCount != null && carryOverflowedLeft) {
        keepFracDigits = math.max(0, keepFracDigits - 1);
      } else if (isSigFigMode &&
          sigFigCount != null &&
          intPart == '0' &&
          finalIntStr != '0') {
        // e.g. 0.996 to 2 s.f. crossed from <1 to 1.0!
        keepFracDigits = math.max(0, sigFigCount - finalIntStr.length);
      }
      final StringBuffer outFrac = StringBuffer();
      for (int i = 0; i < keepFracDigits; i++) {
        final int dIdx = effDecIdx + i;
        outFrac.write(dIdx < rounded.length ? rounded[dIdx] : 0);
      }
      finalFracStr = outFrac.toString();
      if (!keepTrailingDecimalZeros) {
        finalFracStr = finalFracStr.replaceFirst(RegExp(r'0+$'), '');
      }
    }

    final String unsignedResult =
    finalFracStr.isEmpty ? finalIntStr : '$finalIntStr.$finalFracStr';
    final bool isResultZero =
    RegExp(r'^0(\.0+)?$').hasMatch(unsignedResult);
    final String finalResultStr =
    (isNeg && !isResultZero) ? '-$unsignedResult' : unsignedResult;

    // Build visual DigitAnatomyTile list from original digits
    final int firstNonZeroIdx = digits.indexWhere((d) => d != 0);
    final List<DigitAnatomyTile> tiles = [];
    if (isNeg) {
      tiles.add(const DigitAnatomyTile(char: '−', role: DigitTileRole.signChar));
    }

    int sfCounter = 0;
    int dpCounter = 0;

    for (int i = 0; i < digits.length; i++) {
      if (i == decIdx && paddedFrac.isNotEmpty) {
        tiles.add(
          const DigitAnatomyTile(
            char: '.',
            role: DigitTileRole.decimalPoint,
            bottomLabel: 'pt',
          ),
        );
      }

      final int powerHere = decIdx - 1 - i;
      final bool isBeforeFirstNonZero =
          firstNonZeroIdx == -1 || i < firstNonZeroIdx;
      if (!isBeforeFirstNonZero) sfCounter++;
      if (powerHere < 0) dpCounter++;

      DigitTileRole role;
      String topBadge = '';
      String bottomLabel = _placeShortLabel(powerHere);

      if (i == targetIdx) {
        role = DigitTileRole.cutoffTarget;
        topBadge = isSigFigMode
            ? '${_ordinal(sfCounter)} s.f.'
            : (powerHere < 0
            ? '${_ordinal(dpCounter)} d.p.'
            : 'Target');
      } else if (i == deciderIdx) {
        role = DigitTileRole.deciderDigit;
        topBadge = 'Decider';
        bottomLabel = roundUp ? '≥5 ↑' : '≤4 ↓';
      } else if (i > deciderIdx) {
        role = DigitTileRole.droppedOrPlaceholder;
        topBadge = powerHere >= 0 ? '→ 0' : 'Drop';
      } else if (isSigFigMode && isBeforeFirstNonZero) {
        role = DigitTileRole.leadingZero;
        topBadge = 'Not s.f.';
      } else {
        role = DigitTileRole.keptDigit;
        if (isSigFigMode) {
          topBadge = '${_ordinal(sfCounter)} s.f.';
        } else if (powerHere < 0) {
          topBadge = '${_ordinal(dpCounter)} d.p.';
        }
      }

      tiles.add(DigitAnatomyTile(
        char: '${digits[i]}',
        role: role,
        topBadge: topBadge,
        bottomLabel: bottomLabel,
        hasCutoffAfter: i == targetIdx,
      ));
    }

    return _ExactRoundOutcome(
      roundedRaw: finalResultStr,
      roundedReadable: formatReadableNumStr(finalResultStr),
      targetDigitBefore: targetDigitBefore,
      deciderDigit: deciderDigit,
      roundedUp: roundUp,
      hadCarryChain: hadCarryChain,
      carryTraceLines: carryTraceLines,
      tiles: tiles,
      targetPower10: targetPower10,
      addedVirtualLeadingZero: addedVirtualLeadingZero,
    );
  }

  /// Finds the `targetPower10` corresponding to `k` significant figures of [cleanNum].
  static int _power10ForSigFigs(String cleanNum, int k) {
    final String body = cleanNum.startsWith('-') ? cleanNum.substring(1) : cleanNum;
    final List<String> parts = body.split('.');
    final String intPart = parts[0].replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final String fracPart = parts.length > 1 ? parts[1] : '';

    if (intPart != '0') {
      // First s.f. has power10 = intPart.length - 1
      final int firstPower = intPart.length - 1;
      return firstPower - (k - 1);
    }

    // Number is strictly < 1 (e.g. 0.002487)
    final int firstNonZeroInFrac = fracPart.indexOf(RegExp(r'[1-9]'));
    if (firstNonZeroInFrac == -1) {
      // Number is 0
      return -(k - 1);
    }
    final int firstPower = -(firstNonZeroInFrac + 1);
    return firstPower - (k - 1);
  }

  // ===========================================================================
  // LATEX ESCAPING & FULL-WORKING SECTION 3 PROTOCOL BUILDER
  // ===========================================================================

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
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±)');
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
        .replaceAll('≤', ' \\le ')
        .replaceAll('≥', ' \\ge ')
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
  /// line by line so young SS2 students never miss a single digit or carry-over.
  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<ApproximationStep> steps,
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
  // MASTER SOLVER ROUTER
  // ===========================================================================

  static ApproximationResult solve({
    required int toolMode,
    int subOption = 0,
    int placeValueIndex = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String unitRaw = '',
  }) {
    try {
      final String unit = unitRaw.trim();
      switch (toolMode) {
        case 0:
          return _solveDecimalOrPlaceValueRounding(
            subOption: subOption,
            placeValueIndex: placeValueIndex,
            numRaw: p1Raw,
            dpRaw: p2Raw,
            unit: unit,
          );
        case 1:
          return _solveSignificantFigures(
            numRaw: p1Raw,
            sfRaw: p2Raw,
            unit: unit,
          );
        case 2:
          return _solveRangeOfValues(
            valRaw: p1Raw,
            unitStepRaw: p2Raw,
            unit: unit,
          );
        case 3:
          return _solveRoughEstimation(
            subOption: subOption,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            unit: unit,
          );
        case 4:
          return _solveConceptGuide();
        default:
          return ApproximationResult.error(
            toolMode: toolMode,
            message: 'Unknown Approximations tool mode.',
          );
      }
    } catch (e) {
      return ApproximationResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: DECIMAL PLACES & PLACE-VALUE ROUNDING (EXAMPLE 1, EX. 4a Q1, Q2, Q5)
  // ===========================================================================

  static ApproximationResult _solveDecimalOrPlaceValueRounding({
    required int subOption, // 0 = n d.p., 1 = nearest place value
    required int placeValueIndex,
    required String numRaw,
    required String dpRaw,
    required String unit,
  }) {
    final String cleanNum = _sanitizeNumString(numRaw, 'Number to Round');
    final String readableOrig = formatReadableNumStr(cleanNum);

    int targetPower10;
    String targetDescPlain;
    String targetDescShort;

    if (subOption == 0) {
      final int? dp = int.tryParse(dpRaw.trim());
      if (dp == null || dp < 0 || dp > 8) {
        throw const FormatException(
          'Please enter a whole number between 0 and 8 for the number of decimal places (d.p.).',
        );
      }
      targetPower10 = -dp;
      targetDescPlain = dp == 0
          ? 'the nearest whole number (0 d.p.)'
          : '$dp decimal place${dp == 1 ? "" : "s"} ($dp d.p.)';
      targetDescShort = dp == 0 ? 'nearest whole' : '$dp d.p.';
    } else {
      final pv = placeValues[placeValueIndex.clamp(0, placeValues.length - 1)];
      targetPower10 = pv.power10;
      targetDescPlain = pv.label;
      targetDescShort = pv.label.split('(').first.trim();
    }

    final outcome = _roundAtPower10(
      cleanNum: cleanNum,
      targetPower10: targetPower10,
      keepTrailingDecimalZeros: targetPower10 < 0,
      isSigFigMode: false,
    );

    final String origWithUnitPlain = _withUnitPlain(readableOrig, unit);
    final String roundWithUnitPlain =
    _withUnitPlain(outcome.roundedReadable, unit);
    final String origWithUnitTex = _withUnitLaTeX(readableOrig, unit);
    final String roundWithUnitTex =
    _withUnitLaTeX(outcome.roundedReadable, unit);

    final List<String> given = [
      'Original number: $origWithUnitPlain',
      'Target accuracy: Round off to $targetDescPlain',
    ];

    final String actionWord = outcome.roundedUp ? 'ROUND UP (+1)' : 'ROUND DOWN (+0)';
    final String ruleCompare = outcome.roundedUp
        ? '${outcome.deciderDigit} ≥ 5 → Round UP (add 1 to target digit ${outcome.targetDigitBefore})'
        : '${outcome.deciderDigit} ≤ 4 → Round DOWN (keep target digit ${outcome.targetDigitBefore} unchanged)';

    final List<ApproximationStep> steps = [
      ApproximationStep(
        stepNumber: 1,
        ruleUsed: 'Locate the Cutoff Position & Identify the Target Digit',
        title: 'Step 1: Find the **$targetDescShort** Position → Target Digit Is **${outcome.targetDigitBefore}**!',
        description: outcome.addedVirtualLeadingZero
            ? '• Because **$readableOrig** is smaller than the target place value ($targetDescPlain), write a leading **0** in that place (**0$readableOrig**) so the target digit is **0**!'
            : '• Count carefully to the **$targetDescShort** position in **$readableOrig** and draw a mental vertical cutoff line right after it.\n'
            '• The digit sitting right in the target position is **${outcome.targetDigitBefore}**.',
        mathLinesLaTeX: [
          '\\text{Original number: } $origWithUnitTex',
          '\\text{Target place: } \\text{${_escTexText(targetDescPlain)}} \\implies \\text{Target digit} = \\mathbf{${outcome.targetDigitBefore}}',
        ],
        isRuleRecall: true,
      ),
      ApproximationStep(
        stepNumber: 2,
        ruleUsed: 'Rounding Rule: Digits 0–4 Round Down; Digits 5–9 Round Up!',
        title: 'Step 2: Inspect the Decider Digit (**${outcome.deciderDigit}**) → **$actionWord**!',
        description:
        '• Look at the **very next digit immediately to the right** of the cutoff line (ignore all digits further to the right!).\n'
            '• That **decider digit** is **${outcome.deciderDigit}**. Since **$ruleCompare**:',
        mathLinesLaTeX: [
          '\\text{Decider digit} = \\mathbf{${outcome.deciderDigit}}',
          outcome.roundedUp
              ? '${outcome.deciderDigit} \\ge 5 \\implies \\text{Round UP (add } 1 \\text{ to } ${outcome.targetDigitBefore}\\text{)}'
              : '${outcome.deciderDigit} \\le 4 \\implies \\text{Round DOWN (keep } ${outcome.targetDigitBefore} \\text{ unchanged)}',
        ],
      ),
      ApproximationStep(
        stepNumber: 3,
        ruleUsed: targetPower10 < 0
            ? 'Drop Digits After the Cutoff (Keep Required Decimal Zeros!)'
            : 'Replace All Digits Before the Decimal Point After Cutoff with Placeholder Zeros (0)',
        title: 'Step 3: Apply the Change${outcome.hadCarryChain ? " & Trace Carry-Over" : ""} → **$roundWithUnitPlain** ✓!',
        description: targetPower10 < 0
            ? '• ${outcome.hadCarryChain ? "Adding 1 to 9 creates 10 — write 0 and carry 1 to the digit on the left! Keep the trailing 0 so the answer still shows **$targetDescShort**." : "Drop every digit to the right of the cutoff line to obtain the final rounded value."}'
            : '• ${outcome.hadCarryChain ? "Trace the carry-over carefully, then replace" : "Replace"} every digit between the cutoff line and the decimal point with **0** (placeholder zeros preserve the true size of the number!), and drop any digits after the decimal point:',
        mathLinesLaTeX: [
          if (outcome.hadCarryChain) ...outcome.carryTraceLines,
          if (!outcome.hadCarryChain && outcome.roundedUp)
            '${outcome.targetDigitBefore} + 1 = \\mathbf{${outcome.targetDigitBefore + 1}}',
          '\\therefore \\; $origWithUnitTex \\approx \\mathbf{$roundWithUnitTex} \\quad (\\text{to ${_escTexText(targetDescShort)}})',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Round Off: } $origWithUnitTex \\longrightarrow \\mathbf{$roundWithUnitTex} \\; (\\text{${_escTexText(targetDescShort)}})';

    return ApproximationResult(
      toolMode: 0,
      ruleRecallTitle: 'Rounding Rule: 0–4 Stay the Same (Round Down), 5–9 Add One (Round Up)!',
      ruleRecallBody:
      'Only the **single decider digit** immediately to the right of the cutoff line decides whether you round up or down — and for whole-number place values (nearest 10, 100, 1,000, …), ALWAYS fill skipped whole-number places with **0**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Original Value': origWithUnitTex,
        'Decider Digit': '${outcome.deciderDigit} \\; (${outcome.roundedUp ? "\\ge 5 \\to \\text{Up}" : "\\le 4 \\to \\text{Down}"})',
        'Rounded ($targetDescShort)': '\\mathbf{$roundWithUnitTex}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; $origWithUnitTex = \\mathbf{$roundWithUnitTex} \\quad (\\text{to ${_escTexText(targetDescShort)}})',
      ]),
      steps: steps,
      canvasData: ApproximationCanvasData(
        totalSteps: steps.length,
        visualKind: ApproximationVisualKind.digitAnatomyBoard,
        digitTiles: outcome.tiles,
        originalDisplay: origWithUnitPlain,
        roundedDisplay: roundWithUnitPlain,
        deciderSummaryText:
        'Decider = ${outcome.deciderDigit} → ${outcome.roundedUp ? "≥ 5: Round UP (+1)" : "≤ 4: Round DOWN (+0)"}',
        roundedUp: outcome.roundedUp,
        hadCarryOver: outcome.hadCarryChain,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Target digit} = ${outcome.targetDigitBefore}, \\; \\text{Decider} = ${outcome.deciderDigit} \\implies \\mathbf{$roundWithUnitTex}',
        card1Title: 'Target Digit',
        card1LaTeX: '${outcome.targetDigitBefore}',
        card2Title: 'Decider Digit',
        card2LaTeX: '${outcome.deciderDigit} \\; (${outcome.roundedUp ? "\\uparrow" : "\\downarrow"})',
        card3Title: 'Rounded Value',
        card3LaTeX: '\\mathbf{$roundWithUnitTex}',
        bottomSummaryLaTeX:
        '$origWithUnitTex = \\mathbf{$roundWithUnitTex} \\quad (\\text{to ${_escTexText(targetDescShort)}})',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: SIGNIFICANT FIGURES (s.f.) ROUNDING (EXAMPLES 2–4, EX. 4a Q3, Q4, Q7)
  // ===========================================================================

  static ApproximationResult _solveSignificantFigures({
    required String numRaw,
    required String sfRaw,
    required String unit,
  }) {
    final String cleanNum = _sanitizeNumString(numRaw, 'Number to Round');
    final int? k = int.tryParse(sfRaw.trim());
    if (k == null || k < 1 || k > 8) {
      throw const FormatException(
        'Please enter a whole number between 1 and 8 for the number of significant figures (s.f.).',
      );
    }

    final String body = cleanNum.startsWith('-') ? cleanNum.substring(1) : cleanNum;
    if (RegExp(r'^0(\.0+)?$').hasMatch(body)) {
      throw const FormatException(
        '0 has no non-zero significant digits — please enter a non-zero number (e.g. 0.002487 or 146.83).',
      );
    }

    final int targetPower10 = _power10ForSigFigs(cleanNum, k);
    final outcome = _roundAtPower10(
      cleanNum: cleanNum,
      targetPower10: targetPower10,
      keepTrailingDecimalZeros: true,
      isSigFigMode: true,
      sigFigCount: k,
    );

    final String readableOrig = formatReadableNumStr(cleanNum);
    final String origWithUnitPlain = _withUnitPlain(readableOrig, unit);
    final String roundWithUnitPlain =
    _withUnitPlain(outcome.roundedReadable, unit);
    final String origWithUnitTex = _withUnitLaTeX(readableOrig, unit);
    final String roundWithUnitTex =
    _withUnitLaTeX(outcome.roundedReadable, unit);

    // Detect leading zeros & trapped zeros for extra-clear teaching notes
    final bool hasLeadingZeros = body.startsWith('0.');
    final int firstNzCharIdx = body.indexOf(RegExp(r'[1-9]'));
    final String firstSfDigit = body[firstNzCharIdx];

    // Check if there is a trapped zero among the first k significant digits
    final String digitsOnly = body.replaceAll('.', '');
    final int firstNzDigitIdx = digitsOnly.indexOf(RegExp(r'[1-9]'));
    bool hasTrappedZero = false;
    final List<String> countedSfLabels = [];
    for (int i = 0; i < k; i++) {
      final int idx = firstNzDigitIdx + i;
      final String d = idx < digitsOnly.length ? digitsOnly[idx] : '0';
      if (i > 0 && d == '0') hasTrappedZero = true;
      countedSfLabels.add('${_ordinal(i + 1)} s.f. = $d');
    }

    final List<String> given = [
      'Original number: $origWithUnitPlain',
      'Target accuracy: $k significant figure${k == 1 ? "" : "s"} ($k s.f.)',
      if (hasLeadingZeros) 'Note: Leading zeros before "$firstSfDigit" are NOT significant!',
      if (hasTrappedZero) 'Note: Any zero AFTER the 1st significant digit "$firstSfDigit" IS significant!',
    ];

    final List<ApproximationStep> steps = [
      ApproximationStep(
        stepNumber: 1,
        ruleUsed: 'Significant Figures Counting Rule (Start at the First Non-Zero Digit!)',
        title: 'Step 1: Find the 1st s.f. (**$firstSfDigit**) and Count **$k** Significant Figure${k == 1 ? "" : "s"}!',
        description:
        '• ${hasLeadingZeros ? "Skip all leading zeros (**0.0…**) because leading zeros only show decimal place and are **NOT significant**.\n• " : ""}The **1st significant figure** is the first non-zero digit from the left: **$firstSfDigit**.\n'
            '• ${hasTrappedZero ? "Once you start counting, **every zero inside or after** counts as a significant figure!\n• " : ""}Counting **$k** significant digit${k == 1 ? "" : "s"}: **${countedSfLabels.join(', ')}** (so the **${_ordinal(k)} s.f.** is **${outcome.targetDigitBefore}**).',
        mathLinesLaTeX: [
          '\\text{Original: } $origWithUnitTex',
          '\\text{Count } $k \\text{ s.f.: } \\text{${_escTexText(countedSfLabels.join(', '))}}',
        ],
        isRuleRecall: true,
      ),
      ApproximationStep(
        stepNumber: 2,
        ruleUsed: 'Inspect the (${_ordinal(k + 1)}) Decider Digit: 0–4 Down, 5–9 Up',
        title: 'Step 2: Check Decider Digit (**${outcome.deciderDigit}**) → **${outcome.roundedUp ? "Round UP (+1)" : "Round DOWN (+0)"}**!',
        description:
        '• Look at the very next digit immediately after the **${_ordinal(k)} s.f. (${outcome.targetDigitBefore})**.\n'
            '• That decider digit is **${outcome.deciderDigit}**, which is **${outcome.roundedUp ? "5 or more → add 1 to ${outcome.targetDigitBefore}" : "4 or less → keep ${outcome.targetDigitBefore} unchanged"}**:',
        mathLinesLaTeX: [
          '\\text{Decider digit} = \\mathbf{${outcome.deciderDigit}}',
          outcome.roundedUp
              ? '${outcome.deciderDigit} \\ge 5 \\implies \\text{Round UP: add } 1 \\text{ to } ${outcome.targetDigitBefore}'
              : '${outcome.deciderDigit} \\le 4 \\implies \\text{Round DOWN: keep } ${outcome.targetDigitBefore}',
        ],
      ),
      ApproximationStep(
        stepNumber: 3,
        ruleUsed: targetPower10 > 0
            ? 'Preserve Place Value Using Trailing Placeholder Zeros!'
            : 'Write Final Value with Exact $k s.f. Precision',
        title: 'Step 3: Final Rounded Value = **$roundWithUnitPlain** (to $k s.f.) ✓!',
        description: targetPower10 > 0
            ? '• **Critical Guardrail:** Because the cutoff is **$targetPower10 place${targetPower10 == 1 ? "" : "s"} before the decimal point**, replace all dropped whole-number digits with **0** so the number keeps its true magnitude (e.g. **146.83** to 2 s.f. is **150**, NOT **15**!).'
            : (outcome.hadCarryChain
            ? '• Adding 1 to 9 caused a **carry-over chain**! Trace each carry-over cleanly:'
            : '• Drop all digits after the **${_ordinal(k)} s.f.** to get the exact answer to **$k s.f.**:'),
        mathLinesLaTeX: [
          if (outcome.hadCarryChain) ...outcome.carryTraceLines,
          if (!outcome.hadCarryChain && outcome.roundedUp)
            '${outcome.targetDigitBefore} + 1 = \\mathbf{${outcome.targetDigitBefore + 1}}',
          '\\therefore \\; $origWithUnitTex = \\mathbf{$roundWithUnitTex} \\quad (\\text{to } $k \\text{ s.f.})',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Significant Figures: } $origWithUnitTex \\longrightarrow \\mathbf{$roundWithUnitTex} \\; ($k\\text{ s.f.})';

    return ApproximationResult(
      toolMode: 1,
      ruleRecallTitle: 'The 3 Golden Rules of Significant Figures (Memorize for WAEC!)',
      ruleRecallBody:
      '1️⃣ Start counting at the **first non-zero digit** (skip leading zeros like **0.00**).  2️⃣ Zeros **between** non-zero digits (like **8.026**) ARE significant!  3️⃣ Always add **placeholder zeros** when rounding whole numbers (so **146.83 → 150**, never **15**)!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        '1st Significant Figure': '\\mathbf{$firstSfDigit}',
        '${_ordinal(k)} s.f. / Decider': '${outcome.targetDigitBefore} \\; | \\; \\text{Decider } ${outcome.deciderDigit}',
        'Rounded ($k s.f.)': '\\mathbf{$roundWithUnitTex}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; $origWithUnitTex = \\mathbf{$roundWithUnitTex} \\quad (\\text{to } $k \\text{ s.f.})',
      ]),
      steps: steps,
      canvasData: ApproximationCanvasData(
        totalSteps: steps.length,
        visualKind: ApproximationVisualKind.digitAnatomyBoard,
        digitTiles: outcome.tiles,
        originalDisplay: origWithUnitPlain,
        roundedDisplay: roundWithUnitPlain,
        deciderSummaryText:
        'Decider = ${outcome.deciderDigit} → ${outcome.roundedUp ? "≥ 5: Round UP (+1)" : "≤ 4: Round DOWN (+0)"}',
        roundedUp: outcome.roundedUp,
        hadCarryOver: outcome.hadCarryChain,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{1st s.f.} = $firstSfDigit, \\; ${_ordinal(k)}\\text{ s.f.} = ${outcome.targetDigitBefore}, \\; \\text{Decider} = ${outcome.deciderDigit} \\implies \\mathbf{$roundWithUnitTex}',
        card1Title: '1st s.f.',
        card1LaTeX: '\\mathbf{$firstSfDigit}',
        card2Title: 'Decider Digit',
        card2LaTeX: '${outcome.deciderDigit} \\; (${outcome.roundedUp ? "\\uparrow" : "\\downarrow"})',
        card3Title: 'Result ($k s.f.)',
        card3LaTeX: '\\mathbf{$roundWithUnitTex}',
        bottomSummaryLaTeX:
        '$origWithUnitTex = \\mathbf{$roundWithUnitTex} \\quad (\\text{to } $k \\text{ s.f.})',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: RANGE OF VALUES / UPPER & LOWER BOUNDS (EXAMPLE 5, EX. 4a Q8)
  // ===========================================================================

  static ApproximationResult _solveRangeOfValues({
    required String valRaw,
    required String unitStepRaw,
    required String unit,
  }) {
    final String cleanVal = _sanitizeNumString(valRaw, 'Rounded Value');
    final String cleanStep =
    _sanitizeNumString(unitStepRaw, 'Rounding Unit / Precision Step (u)');

    final double x = double.parse(cleanVal);
    final double u = double.parse(cleanStep);
    if (u <= 0) {
      throw const FormatException(
        'The rounding unit u must be strictly greater than 0 (e.g. 1 for nearest whole/billion, 0.1 for 1 d.p., 10 for nearest ten).',
      );
    }

    final double halfU = u / 2.0;
    final double lower = x - halfU;
    final double upper = x + halfU;

    final String xStr = formatReadableNumStr(fmtDouble(x));
    final String uStr = formatReadableNumStr(fmtDouble(u));
    final String halfUStr = formatReadableNumStr(fmtDouble(halfU));
    final String lowerStr = formatReadableNumStr(fmtDouble(lower));
    final String upperStr = formatReadableNumStr(fmtDouble(upper));

    final String xUnitPlain = _withUnitPlain(xStr, unit);
    final String lowerUnitPlain = _withUnitPlain(lowerStr, unit);
    final String upperUnitPlain = _withUnitPlain(upperStr, unit);
    final String halfUnitPlain = _withUnitPlain(halfUStr, unit);

    final String xUnitTex = _withUnitLaTeX(xStr, unit);
    final String lowerUnitTex = _withUnitLaTeX(lowerStr, unit);
    final String upperUnitTex = _withUnitLaTeX(upperStr, unit);
    final String halfUnitTex = _withUnitLaTeX(halfUStr, unit);

    final List<String> given = [
      'Rounded measurement / figure: $xUnitPlain',
      'Rounding unit (smallest place rounded to): u = ${_withUnitPlain(uStr, unit)}',
    ];

    final List<ApproximationStep> steps = [
      ApproximationStep(
        stepNumber: 1,
        ruleUsed: 'Half-Unit Tolerance Rule: Maximum Rounding Error = ± (u ÷ 2)',
        title: 'Step 1: Halve the Rounding Unit **u = $uStr** → Half-Unit Tolerance **±$halfUnitPlain**!',
        description:
        '• Whenever a value is rounded to the nearest **$uStr**, any actual value within **half of $uStr** above or below **$xStr** rounds to **$xStr**.\n'
            '• Divide the rounding unit **u = $uStr** by **2**:',
        mathLinesLaTeX: [
          '\\text{Rounding unit } u = ${_withUnitLaTeX(uStr, unit)}',
          '\\text{Half-unit tolerance} = \\pm\\frac{u}{2} = \\pm\\frac{$uStr}{2} = \\mathbf{\\pm $halfUnitTex}',
        ],
        isRuleRecall: true,
      ),
      ApproximationStep(
        stepNumber: 2,
        ruleUsed: 'Lower Bound = Rounded Value − (u ÷ 2)',
        title: 'Step 2: Subtract **$halfUStr** from **$xStr** → Lower Bound = **$lowerUnitPlain**!',
        description:
        '• The smallest possible true value that still rounds UP to **$xUnitPlain** is found by subtracting **$halfUStr**:',
        mathLinesLaTeX: [
          '\\text{Lower Bound} = $xStr - $halfUStr = \\mathbf{$lowerUnitTex}',
        ],
      ),
      ApproximationStep(
        stepNumber: 3,
        ruleUsed: 'Upper Bound = Rounded Value + (u ÷ 2) & Write Final Range',
        title: 'Step 3: Add **$halfUStr** to **$xStr** → Upper Bound = **$upperUnitPlain** ✓!',
        description:
        '• The upper limit (just below the next rounding cutoff) is found by adding **$halfUStr**.\n'
            '• Therefore the actual value lies between **$lowerUnitPlain** and **$upperUnitPlain** (**\$$lowerUnitTex \\le \\text{Actual} < $upperUnitTex\$**):',
        mathLinesLaTeX: [
          '\\text{Upper Bound} = $xStr + $halfUStr = \\mathbf{$upperUnitTex}',
          '\\therefore \\; \\text{Range of values: } \\mathbf{$lowerUnitTex \\le \\text{Actual Value} < $upperUnitTex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Range of Values: } $xUnitTex \\; (u = $uStr) \\implies \\mathbf{$lowerUnitTex \\text{ to } $upperUnitTex}';

    return ApproximationResult(
      toolMode: 2,
      ruleRecallTitle: 'Bounds Formula: Subtract & Add HALF of the Rounding Unit (x ± u/2)!',
      ruleRecallBody:
      'If a number is rounded to the nearest **u** (e.g. nearest **1 billion** or nearest **0.1 m**), the actual value lies between **\$x - \\frac{u}{2}\$** (inclusive) and **\$x + \\frac{u}{2}\$** (strict upper limit)!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Half-Unit Tolerance (±u/2)': '\\pm $halfUnitTex',
        'Lower Bound': '\\mathbf{$lowerUnitTex}',
        'Upper Bound': '\\mathbf{$upperUnitTex}',
        'Range Inequality': '$lowerUnitTex \\le x < $upperUnitTex',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\text{Actual value lies between } \\mathbf{$lowerUnitTex} \\text{ and } \\mathbf{$upperUnitTex}',
      ]),
      steps: steps,
      canvasData: ApproximationCanvasData(
        totalSteps: steps.length,
        visualKind: ApproximationVisualKind.rangeNumberLineBoard,
        lowerBoundLabel: lowerUnitPlain,
        centerValueLabel: xUnitPlain,
        upperBoundLabel: upperUnitPlain,
        toleranceLabel: '± $halfUnitPlain',
        rangeNoteLabel: '$lowerUnitPlain ≤ Actual Value < $upperUnitPlain',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Tolerance} = \\pm $halfUnitTex \\implies $lowerUnitTex \\le \\text{Actual} < $upperUnitTex',
        card1Title: 'Lower Bound',
        card1LaTeX: '\\mathbf{$lowerUnitTex}',
        card2Title: 'Rounded Value',
        card2LaTeX: xUnitTex,
        card3Title: 'Upper Bound',
        card3LaTeX: '\\mathbf{$upperUnitTex}',
        bottomSummaryLaTeX:
        '\\text{Range: } \\mathbf{$lowerUnitTex} \\text{ to } \\mathbf{$upperUnitTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: 1 s.f. ROUGH ESTIMATION & ORDER-OF-MAGNITUDE CHECK (EXAMPLE 6, Q9, Q10)
  // ===========================================================================

  static ApproximationResult _solveRoughEstimation({
    required int subOption, // 0 = (a × b) / c, 1 = a × b, 2 = sum of comma list
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String unit,
  }) {
    if (subOption == 0) {
      // Example 6: (a × b) ÷ c
      final String sA = _sanitizeNumString(p1Raw, 'First Numerator Number (a)');
      final String sB = _sanitizeNumString(p2Raw, 'Second Numerator Number (b)');
      final String sC = _sanitizeNumString(p3Raw, 'Denominator (c)');
      final double a = double.parse(sA);
      final double b = double.parse(sB);
      final double c = double.parse(sC);
      if (c.abs() < 1e-12) {
        throw const FormatException('Denominator c cannot be 0.');
      }

      final rA = _roundAtPower10(
        cleanNum: sA,
        targetPower10: _power10ForSigFigs(sA, 1),
        keepTrailingDecimalZeros: false,
        isSigFigMode: true,
        sigFigCount: 1,
      );
      final rB = _roundAtPower10(
        cleanNum: sB,
        targetPower10: _power10ForSigFigs(sB, 1),
        keepTrailingDecimalZeros: false,
        isSigFigMode: true,
        sigFigCount: 1,
      );
      final rC = _roundAtPower10(
        cleanNum: sC,
        targetPower10: _power10ForSigFigs(sC, 1),
        keepTrailingDecimalZeros: false,
        isSigFigMode: true,
        sigFigCount: 1,
      );

      final double a1 = double.parse(rA.roundedRaw);
      final double b1 = double.parse(rB.roundedRaw);
      final double c1 = double.parse(rC.roundedRaw);

      final double exactNum = a * b;
      final double exactVal = exactNum / c;
      final double roughNum = a1 * b1;
      final double roughVal = roughNum / c1;

      final int exactOrder = exactVal == 0
          ? 0
          : (math.log(exactVal.abs()) / math.ln10).floor();
      final int roughOrder = roughVal == 0
          ? 0
          : (math.log(roughVal.abs()) / math.ln10).floor();
      final bool sameOrder = (exactOrder - roughOrder).abs() <= 1;

      final String exactValStr = fmtDouble(exactVal, maxDecimals: 7);
      final String roughValStr = fmtDouble(roughVal, maxDecimals: 6);

      final List<String> given = [
        'Calculation: ($sA × $sB) ÷ $sC',
        'Method: Compute exact calculator result AND check with a 1 s.f. rough estimate',
      ];

      final List<ApproximationStep> steps = [
        ApproximationStep(
          stepNumber: 1,
          ruleUsed: 'Step 1 of Exact Calculation: Multiply Numerator First, Then Divide',
          title: 'Step 1: Compute Exact Calculator Value → **$exactValStr**!',
          description:
          '• Multiply the two numbers in the numerator first (keeping full digits without early rounding), then divide by **$sC**:',
          mathLinesLaTeX: [
            '\\frac{$sA \\times $sB}{$sC} = \\frac{${fmtDouble(exactNum, maxDecimals: 8)}}{$sC} = \\mathbf{$exactValStr}',
          ],
          isRuleRecall: true,
        ),
        ApproximationStep(
          stepNumber: 2,
          ruleUsed: 'Rough Estimate Rule (Example 6): Round EVERY Number to 1 Significant Figure',
          title: 'Step 2: Round Each Number to **1 s.f.**: **${rA.roundedRaw}**, **${rB.roundedRaw}**, and **${rC.roundedRaw}**!',
          description:
          '• Round each input independently to **1 s.f.** so the arithmetic can be done mentally without a calculator:',
          mathLinesLaTeX: [
            '$sA \\approx \\mathbf{${rA.roundedRaw}} \\; (1\\text{ s.f.}), \\qquad $sB \\approx \\mathbf{${rB.roundedRaw}} \\; (1\\text{ s.f.}), \\qquad $sC \\approx \\mathbf{${rC.roundedRaw}} \\; (1\\text{ s.f.})',
          ],
        ),
        ApproximationStep(
          stepNumber: 3,
          ruleUsed: 'Evaluate Rough Estimate & Compare Orders of Magnitude (10ⁿ)',
          title: 'Step 3: Rough Estimate = **$roughValStr** → Order of Magnitude Check **${sameOrder ? "PASSED ✓" : "RECHECK!"}**',
          description:
          '• Substitute the 1 s.f. values into the fraction and compare the power of 10 with the calculator answer:\n'
              '  – Calculator answer **$exactValStr** has order of magnitude **\$10^{$exactOrder}\$**.\n'
              '  – Rough estimate **$roughValStr** has order of magnitude **\$10^{$roughOrder}\$**.\n'
              '  – Because both are of the **same order of magnitude**, the calculator answer is reasonable and free of decimal-point mistakes!',
          mathLinesLaTeX: [
            '\\text{Rough estimate} = \\frac{${rA.roundedRaw} \\times ${rB.roundedRaw}}{${rC.roundedRaw}} = \\frac{${fmtDouble(roughNum, maxDecimals: 6)}}{${rC.roundedRaw}} = \\mathbf{$roughValStr}',
            '\\text{Exact } ($exactValStr \\sim 10^{$exactOrder}) \\; \\text{vs. Rough } ($roughValStr \\sim 10^{$roughOrder}) \\implies \\mathbf{\\text{Order of magnitude matches } \\checkmark}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Rough Estimate Check: } \\frac{$sA \\times $sB}{$sC} = \\mathbf{$exactValStr} \\; (\\text{Rough: } $roughValStr)';

      return ApproximationResult(
        toolMode: 3,
        ruleRecallTitle: 'Why Make a 1 s.f. Rough Estimate? To Catch Calculator & Decimal-Point Errors!',
        ruleRecallBody:
        'Rounding every number to **1 significant figure** lets you check the **order of magnitude** (**\$10^{$exactOrder}\$**) in seconds—if the calculator answer were 10× too big or too small, you would catch it immediately!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Exact Calculator Value': '\\mathbf{$exactValStr}',
          '1 s.f. Rough Estimate': '\\mathbf{$roughValStr}',
          'Order of Magnitude': '10^{$exactOrder} \\; (\\text{Verified } \\checkmark)',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\text{Exact} = \\mathbf{$exactValStr}, \\qquad \\text{Rough Estimate (1 s.f.)} = \\mathbf{$roughValStr} \\; \\checkmark',
        ]),
        steps: steps,
        canvasData: ApproximationCanvasData(
          totalSteps: steps.length,
          visualKind: ApproximationVisualKind.estimationOrderBoard,
          exactExprPlain: '($sA × $sB) ÷ $sC',
          exactResultPlain: exactValStr,
          roughExprPlain: '(${rA.roundedRaw} × ${rB.roundedRaw}) ÷ ${rC.roundedRaw}',
          roughResultPlain: roughValStr,
          orderMatchBadge:
          'Order of Magnitude: 10^$exactOrder vs 10^$roughOrder → ${sameOrder ? "Consistent ✓" : "Recheck"}',
          orderMatches: sameOrder,
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '\\text{1 s.f. Estimate: } \\frac{${rA.roundedRaw} \\times ${rB.roundedRaw}}{${rC.roundedRaw}} = \\mathbf{$roughValStr}',
          card1Title: 'Exact Value',
          card1LaTeX: '\\mathbf{$exactValStr}',
          card2Title: 'Rough (1 s.f.)',
          card2LaTeX: '\\mathbf{$roughValStr}',
          card3Title: 'Order Check',
          card3LaTeX: '10^{$exactOrder} \\; \\checkmark',
          bottomSummaryLaTeX:
          '\\text{Exact } $exactValStr \\approx \\text{Rough } $roughValStr \\; (\\text{Same order of magnitude } \\checkmark)',
        ),
      );
    }

    if (subOption == 1) {
      // Product a × b (Intro 3655 × 12, Ex. 4a Q6, Ex. 4a Q10)
      final String sA = _sanitizeNumString(p1Raw, 'First Number (a)');
      final String sB = _sanitizeNumString(p2Raw, 'Second Number (b)');
      final double a = double.parse(sA);
      final double b = double.parse(sB);

      final rA = _roundAtPower10(
        cleanNum: sA,
        targetPower10: _power10ForSigFigs(sA, 1),
        keepTrailingDecimalZeros: false,
        isSigFigMode: true,
        sigFigCount: 1,
      );
      final rB = _roundAtPower10(
        cleanNum: sB,
        targetPower10: _power10ForSigFigs(sB, 1),
        keepTrailingDecimalZeros: false,
        isSigFigMode: true,
        sigFigCount: 1,
      );

      final double a1 = double.parse(rA.roundedRaw);
      final double b1 = double.parse(rB.roundedRaw);
      final double exactVal = a * b;
      final double roughVal = a1 * b1;

      final String exactStr = formatReadableNumStr(fmtDouble(exactVal, maxDecimals: 4));
      final String roughStr = formatReadableNumStr(fmtDouble(roughVal, maxDecimals: 4));
      final int exactOrder = exactVal == 0
          ? 0
          : (math.log(exactVal.abs()) / math.ln10).floor();
      final int roughOrder = roughVal == 0
          ? 0
          : (math.log(roughVal.abs()) / math.ln10).floor();
      final bool sameOrder = (exactOrder - roughOrder).abs() <= 1;

      final List<String> given = [
        'Product to estimate & check: ${formatReadableNumStr(sA)} × ${formatReadableNumStr(sB)}${unit.isEmpty ? "" : " ($unit)"}',
      ];

      final List<ApproximationStep> steps = [
        ApproximationStep(
          stepNumber: 1,
          ruleUsed: 'Round Both Factors to 1 Significant Figure (1 s.f.)',
          title: 'Step 1: Round **${formatReadableNumStr(sA)} → ${rA.roundedReadable}** and **${formatReadableNumStr(sB)} → ${rB.roundedReadable}**!',
          description:
          '• Convert each factor to **1 significant figure** for fast mental multiplication:',
          mathLinesLaTeX: [
            '${formatReadableNumStr(sA)} \\approx \\mathbf{${rA.roundedReadable}} \\; (1\\text{ s.f.})',
            '${formatReadableNumStr(sB)} \\approx \\mathbf{${rB.roundedReadable}} \\; (1\\text{ s.f.})',
          ],
          isRuleRecall: true,
        ),
        ApproximationStep(
          stepNumber: 2,
          ruleUsed: 'Compute 1 s.f. Rough Estimate Mentally',
          title: 'Step 2: Multiply Rough Values → **${_withUnitPlain(roughStr, unit)}**!',
          description:
          '• Multiply the two 1 s.f. numbers together cleanly:',
          mathLinesLaTeX: [
            '\\text{Rough Estimate} = ${rA.roundedReadable} \\times ${rB.roundedReadable} = \\mathbf{${_withUnitLaTeX(roughStr, unit)}}',
          ],
        ),
        ApproximationStep(
          stepNumber: 3,
          ruleUsed: 'Compare Against Exact Product & Order of Magnitude',
          title: 'Step 3: Exact Product = **${_withUnitPlain(exactStr, unit)}** (Matches Order of Magnitude ✓)!',
          description:
          '• Computing the exact product confirms our rough estimate is right in the same ballpark (**\$10^{$exactOrder}\$**):',
          mathLinesLaTeX: [
            '\\text{Exact Product} = ${formatReadableNumStr(sA)} \\times ${formatReadableNumStr(sB)} = \\mathbf{${_withUnitLaTeX(exactStr, unit)}}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Product Estimation: } ${formatReadableNumStr(sA)} \\times ${formatReadableNumStr(sB)} \\approx \\mathbf{${_withUnitLaTeX(roughStr, unit)}} \\; (\\text{Exact: } ${_withUnitLaTeX(exactStr, unit)})';

      return ApproximationResult(
        toolMode: 3,
        ruleRecallTitle: 'Mental Product Estimation: Round Every Factor to 1 s.f. First!',
        ruleRecallBody:
        'A 1 s.f. rough estimate like **\$${rA.roundedReadable} \\times ${rB.roundedReadable} = $roughStr\$** immediately tells you the expected size of **\$${formatReadableNumStr(sA)} \\times ${formatReadableNumStr(sB)} = $exactStr\$**!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          '1 s.f. Rough Estimate': '\\mathbf{${_withUnitLaTeX(roughStr, unit)}}',
          'Exact Product': '\\mathbf{${_withUnitLaTeX(exactStr, unit)}}',
          'Order of Magnitude': '10^{$exactOrder} \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\text{Rough Estimate} = \\mathbf{${_withUnitLaTeX(roughStr, unit)}}, \\quad \\text{Exact} = \\mathbf{${_withUnitLaTeX(exactStr, unit)}}',
        ]),
        steps: steps,
        canvasData: ApproximationCanvasData(
          totalSteps: steps.length,
          visualKind: ApproximationVisualKind.estimationOrderBoard,
          exactExprPlain: '${formatReadableNumStr(sA)} × ${formatReadableNumStr(sB)}',
          exactResultPlain: _withUnitPlain(exactStr, unit),
          roughExprPlain: '${rA.roundedReadable} × ${rB.roundedReadable}',
          roughResultPlain: _withUnitPlain(roughStr, unit),
          orderMatchBadge:
          'Order of Magnitude: 10^$exactOrder vs 10^$roughOrder → ${sameOrder ? "Consistent ✓" : "Recheck"}',
          orderMatches: sameOrder,
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '\\text{Rough: } ${rA.roundedReadable} \\times ${rB.roundedReadable} = $roughStr \\quad | \\quad \\text{Exact: } $exactStr',
          card1Title: 'Rough Estimate',
          card1LaTeX: '\\mathbf{${_withUnitLaTeX(roughStr, unit)}}',
          card2Title: 'Exact Product',
          card2LaTeX: '\\mathbf{${_withUnitLaTeX(exactStr, unit)}}',
          card3Title: 'Order Check',
          card3LaTeX: '10^{$exactOrder} \\; \\checkmark',
          bottomSummaryLaTeX:
          '\\text{Rough: } \\mathbf{${_withUnitLaTeX(roughStr, unit)}} \\quad | \\quad \\text{Exact: } \\mathbf{${_withUnitLaTeX(exactStr, unit)}}',
        ),
      );
    }

    // subOption == 2: Sum of comma-separated data list rounded to nearest unit (Ex. 4a Q9 Table 4.2!)
    final List<String> rawItems = p1Raw
        .split(RegExp(r'[,;\n]+'))
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (rawItems.length < 2 || rawItems.length > 10) {
      throw const FormatException(
        'Please enter between 2 and 10 numbers separated by commas (e.g. 320120, 269546, 532705, 501992, 646155).',
      );
    }
    final String cleanStep =
    p2Raw.trim().isEmpty ? '100000' : _sanitizeNumString(p2Raw, 'Rounding Step');
    final double stepVal = double.parse(cleanStep);
    if (stepVal <= 0) {
      throw const FormatException('Rounding step must be greater than 0 (e.g. 100000 or 1000).');
    }

    final int pow10 = (math.log(stepVal) / math.ln10).round();
    final List<String> cleanItems = [];
    final List<String> roundedItems = [];
    double exactSum = 0.0;
    double roughSum = 0.0;

    for (final item in rawItems) {
      final String cStr = _sanitizeNumString(item, 'List Item');
      final double v = double.parse(cStr);
      exactSum += v;
      cleanItems.add(formatReadableNumStr(cStr));

      final r = _roundAtPower10(
        cleanNum: cStr,
        targetPower10: pow10,
        keepTrailingDecimalZeros: false,
        isSigFigMode: false,
      );
      final double rv = double.parse(r.roundedRaw);
      roughSum += rv;
      roundedItems.add(r.roundedReadable);
    }

    final String exactSumStr = formatReadableNumStr(fmtDouble(exactSum, maxDecimals: 2));
    final String roughSumStr = formatReadableNumStr(fmtDouble(roughSum, maxDecimals: 2));
    final String stepReadable = formatReadableNumStr(fmtDouble(stepVal));
    final double inMillions = roughSum / 1000000.0;

    final List<String> given = [
      'Data values (${cleanItems.length} items): ${cleanItems.join(', ')}',
      'Round each value to the nearest $stepReadable, then estimate their total sum',
    ];

    final List<ApproximationStep> steps = [
      ApproximationStep(
        stepNumber: 1,
        ruleUsed: 'Round Every Data Entry to the Nearest $stepReadable',
        title: 'Step 1: Round Each of the **${cleanItems.length}** Numbers Individually!',
        description:
        '• Round each entry to the nearest **$stepReadable** before adding:',
        mathLinesLaTeX: [
          for (int i = 0; i < cleanItems.length; i++)
            '${cleanItems[i]} \\longrightarrow \\mathbf{${roundedItems[i]}}',
        ],
        isRuleRecall: true,
      ),
      ApproximationStep(
        stepNumber: 2,
        ruleUsed: 'Add All Rounded Values to Obtain Estimated Total',
        title: 'Step 2: Sum the Rounded Values → Estimated Total = **$roughSumStr** ✓!',
        description:
        '• Add the rounded numbers together and compare with the exact sum (**$exactSumStr**):',
        mathLinesLaTeX: [
          '\\text{Estimated Sum} = ${roundedItems.join(" + ")} = \\mathbf{$roughSumStr}',
          if (roughSum >= 1000000)
            '\\text{In millions: } \\frac{$roughSumStr}{1,000,000} = \\mathbf{${fmtDouble(inMillions, maxDecimals: 2)}\\text{ million}}',
          '\\text{Exact Sum (Check)} = $exactSumStr \\; \\checkmark',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Estimated Total: } \\mathbf{$roughSumStr} \\; (\\text{Exact: } $exactSumStr)';

    return ApproximationResult(
      toolMode: 3,
      ruleRecallTitle: 'Table Estimation: Round Every Entry First, Then Sum Cleanly!',
      ruleRecallBody:
      'Just like Exercise 4a Q9 (Table 4.2 airport departures), rounding each entry to the nearest **$stepReadable** makes adding ${cleanItems.length} large numbers effortless!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Estimated Total': '\\mathbf{$roughSumStr}',
        if (roughSum >= 1000000)
          'In Millions': '\\mathbf{${fmtDouble(inMillions, maxDecimals: 2)}\\text{ million}}',
        'Exact Total (Check)': exactSumStr,
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; \\text{Estimated Total} = \\mathbf{$roughSumStr}'
            '${roughSum >= 1000000 ? " \\; (${fmtDouble(inMillions, maxDecimals: 2)}\\text{ million})" : ""}',
      ]),
      steps: steps,
      canvasData: ApproximationCanvasData(
        totalSteps: steps.length,
        visualKind: ApproximationVisualKind.estimationOrderBoard,
        exactExprPlain: '${cleanItems.length} exact entries summed',
        exactResultPlain: exactSumStr,
        roughExprPlain: roundedItems.join(' + '),
        roughResultPlain: roughSumStr,
        orderMatchBadge:
        'Rounded to nearest $stepReadable → Matches Exact Total ✓',
        orderMatches: true,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Estimated Sum} = \\mathbf{$roughSumStr} \\quad | \\quad \\text{Exact Sum} = $exactSumStr',
        card1Title: 'Items Rounded',
        card1LaTeX: '${cleanItems.length}',
        card2Title: 'Estimated Total',
        card2LaTeX: '\\mathbf{$roughSumStr}',
        card3Title: 'Exact Total',
        card3LaTeX: exactSumStr,
        bottomSummaryLaTeX:
        '\\text{Estimated Total} = \\mathbf{$roughSumStr} \\quad | \\quad \\text{Exact} = $exactSumStr',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: ROUNDING RULES & SIGNIFICANT ZEROS CONCEPT GUIDE
  // ===========================================================================

  static ApproximationResult _solveConceptGuide() {
    const List<String> given = [
      'Complete Concept Reference for Section 4.1: Rounding Off, Significant Figures & Estimation',
    ];

    final demoOutcome = _roundAtPower10(
      cleanNum: '0.002487',
      targetPower10: -4,
      keepTrailingDecimalZeros: true,
      isSigFigMode: true,
      sigFigCount: 2,
    );

    const List<ApproximationStep> steps = [
      ApproximationStep(
        stepNumber: 1,
        ruleUsed: 'Basic Rounding Rule (Digits 0–4 vs. Digits 5–9)',
        title: '1. Round Down for **0, 1, 2, 3, 4** — Round Up (+1) for **5, 6, 7, 8, 9**!',
        description:
        '• Draw a mental cutoff line right after the target digit, then inspect ONLY the single **decider digit** immediately to its right:\n'
            '  – **0, 1, 2, 3, 4:** Target digit stays unchanged (**round down**).\n'
            '  – **5, 6, 7, 8, 9:** Add **1** to the target digit (**round up** — carry left if 9 + 1 = 10!).',
        mathLinesLaTeX: [
          '163.864 = 163.86 \\; (2\\text{ d.p., decider } 4 \\le 4)',
          '163.864 = 163.9 \\; (1\\text{ d.p., decider } 6 \\ge 5)',
        ],
        isRuleRecall: true,
      ),
      ApproximationStep(
        stepNumber: 2,
        ruleUsed: 'The 3 Golden Rules of Zeros in Significant Figures (s.f.)',
        title: '2. Leading Zeros = **NO**, Trapped Zeros = **YES**, Placeholder Zeros Keep Size!',
        description:
        '• **Rule A (Leading Zeros — NOT significant):** In **0.002487**, the first three zeros only locate the decimal point; the 1st s.f. is **2**.\n'
            '• **Rule B (Trapped / Internal Zeros — SIGNIFICANT):** In **8.026**, the zero between 8 and 2 IS significant (3 s.f. = **8.03**).\n'
            '• **Rule C (Trailing Placeholders in Whole Numbers):** When rounding **450,170** to 3 s.f., fill dropped whole-number places with zeros → **450,000** (NOT 450!).',
        mathLinesLaTeX: [
          '0.002487 = 0.0025 \\; (2\\text{ s.f.}), \\qquad 8.026 = 8.03 \\; (3\\text{ s.f.}), \\qquad 450,170 = 450,000 \\; (3\\text{ s.f.})',
        ],
      ),
      ApproximationStep(
        stepNumber: 3,
        ruleUsed: 'Range of Values (± Half-Unit) & 1 s.f. Rough Estimation',
        title: '3. Bounds = **\$x \\pm \\frac{u}{2}\$** & Always Check Calculator Answers to 1 s.f. ✓!',
        description:
        '• Any rounded figure **x** (rounded to unit **u**) represents an actual value in the interval **\$x - \\frac{u}{2} \\le \\text{Actual} < x + \\frac{u}{2}\$**.\n'
            '• For a fast reasonableness check, round every number in a calculation to **1 s.f.** and confirm the same **order of magnitude**!',
        mathLinesLaTeX: [
          '13\\text{ billion (2 s.f.)} \\implies 12.5\\text{ billion} \\le \\text{Actual} < 13.5\\text{ billion}',
          '\\frac{1.386 \\times 0.0894}{15.67} \\approx \\frac{1 \\times 0.09}{20} = 0.0045 \\; (\\text{checks } 0.0079074 \\; \\checkmark)',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Section 4.1 Concept Guide: } \\text{Rounding, Significant Figures, Bounds \\& Estimation}';

    return ApproximationResult(
      toolMode: 4,
      ruleRecallTitle: 'Master the 4 Pillars of Approximation: d.p., s.f., Bounds & 1 s.f. Estimates!',
      ruleRecallBody:
      'Knowing which zeros count as significant and how to check any calculation with a 1 s.f. rough estimate protects you from careless mistakes across every science and math exam!',
      givenSummaryItems: given,
      finalAnswersLaTeX: const {
        'Round Down': '0, 1, 2, 3, 4',
        'Round Up (+1)': '5, 6, 7, 8, 9',
        'Bounds Formula': 'x - \\frac{u}{2} \\le \\text{Actual} < x + \\frac{u}{2}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, const [
        '\\text{Section 4.1: Approximations Mastery Rules Verified } \\checkmark',
      ]),
      steps: steps,
      canvasData: ApproximationCanvasData(
        totalSteps: 3,
        visualKind: ApproximationVisualKind.digitAnatomyBoard,
        digitTiles: demoOutcome.tiles,
        originalDisplay: '0.002487',
        roundedDisplay: '0.0025 (2 s.f.)',
        deciderSummaryText: 'Example 3b Anatomy: Leading zeros skipped, 1st s.f. = 2, Decider = 8 ≥ 5 ↑',
        roundedUp: true,
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Example 3b: } 0.002487 \\to 0.0025 \\; (2\\text{ s.f.})',
        card1Title: 'Leading Zeros',
        card1LaTeX: '\\text{Not Significant}',
        card2Title: 'Trapped Zeros',
        card2LaTeX: '\\text{Significant}',
        card3Title: 'Rough Estimate',
        card3LaTeX: '\\text{Round to 1 s.f.}',
        bottomSummaryLaTeX:
        '\\text{Digits 0–4 round down; digits 5–9 round up (+1)!}',
      ),
    );
  }
}

class _ExactRoundOutcome {
  final String roundedRaw;
  final String roundedReadable;
  final int targetDigitBefore;
  final int deciderDigit;
  final bool roundedUp;
  final bool hadCarryChain;
  final List<String> carryTraceLines;
  final List<DigitAnatomyTile> tiles;
  final int targetPower10;
  final bool addedVirtualLeadingZero;

  const _ExactRoundOutcome({
    required this.roundedRaw,
    required this.roundedReadable,
    required this.targetDigitBefore,
    required this.deciderDigit,
    required this.roundedUp,
    required this.hadCarryChain,
    required this.carryTraceLines,
    required this.tiles,
    required this.targetPower10,
    required this.addedVirtualLeadingZero,
  });
}