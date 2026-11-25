import 'dart:math' as math;
import 'capital_markets_models.dart';

class CapitalMarketsLogic {
  // ===========================================================================
  // CURATED CAPITAL MARKET & EXAM PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<CapitalMarketsPreset> examPresets = [
    CapitalMarketsPreset(
      chipLabel: "Investment Time: ₦90,000 earns ₦27,337.50 at 6 3/4%",
      mode: 0,
      input1: "90000",
      input2: "27337.50",
      input3: "6 3/4",
      currency: "₦",
    ),
    CapitalMarketsPreset(
      chipLabel: "Share Trading Profit: 2,650 shares @ ₦1.44 → sold @ ₦1.564",
      mode: 1,
      input1: "2650",
      input2: "1.44",
      input3: "1.564",
      input4: "0",
      currency: "₦",
    ),
    CapitalMarketsPreset(
      chipLabel: "Gifted Shares Profit/Loss: 55,500 @ ₦1.78, 1/3 gifted, rest @ ₦3.70",
      mode: 1,
      input1: "55500",
      input2: "1.78",
      input3: "3.70",
      input4: "1/3",
      currency: "₦",
    ),
    CapitalMarketsPreset(
      chipLabel: "Stock Exchange Value: 478,900 shares @ ₦23.50 (to 3 s.f.)",
      mode: 1,
      input1: "478900",
      input2: "23.50",
      input3: "",
      input4: "0",
      currency: "₦",
    ),
    CapitalMarketsPreset(
      chipLabel: "Shares & Dividend: ₦2,400 @ ₦1.50/share, 50k (₦0.50) dividend",
      mode: 2,
      input1: "2400",
      input2: "1.50",
      input3: "0.50",
      currency: "₦",
    ),
    CapitalMarketsPreset(
      chipLabel: "Debenture Stock: ₦600 of 16% Debenture Stock at ₦105",
      mode: 3,
      input1: "600",
      input2: "16",
      input3: "105",
      currency: "₦",
    ),
  ];

  // ===========================================================================
  // 4-FIGURE LOG & FORMATTING HELPERS
  // ===========================================================================
  static double _log4(double v) =>
      double.parse((math.log(v) / math.ln10).toStringAsFixed(4));

  static String _fmtLog(double v) => v.toStringAsFixed(4);

  static String _fmtMoney(double v, String curr, {bool nearestUnit = false}) {
    final bool neg = v < 0;
    final double absV = v.abs();
    String numStr = nearestUnit
        ? absV.round().toString()
        : ((absV - absV.roundToDouble()).abs() < 1e-6
        ? absV.round().toString()
        : absV.toStringAsFixed(2));

    final List<String> p = numStr.split('.');
    final String withCommas = p[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    );
    final String joined = p.length > 1 ? '$withCommas.${p[1]}' : withCommas;
    return '${neg ? '-' : ''}$curr$joined';
  }

  static String _fmtCleanNum(double v, {int maxDec = 4}) {
    if ((v - v.roundToDouble()).abs() < 1e-8) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static String _roundTo3Sf(double v) {
    if (v == 0) return '0';
    final int mag = (math.log(v.abs()) / math.ln10).floor();
    final double scale = math.pow(10.0, mag - 2).toDouble();
    final double rounded = (v / scale).round() * scale;
    if (mag >= 2) {
      return rounded.round().toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]},',
      );
    }
    return rounded.toStringAsFixed(2 - mag);
  }

  /// Parses mixed fraction (e.g. "6 3/4"), simple fraction ("1/3"), or decimal ("6.75").
  static ({int num, int den, double value, String latex, bool isFrac})
  _parseMixedOrDecimal(String raw) {
    final String s = raw.trim().replaceAll('%', '').trim();
    if (s.isEmpty) {
      return (num: 0, den: 1, value: 0.0, latex: '0', isFrac: false);
    }

    // Mixed fraction e.g. "6 3/4"
    final RegExp mixedReg = RegExp(r'^(\d+)\s+(\d+)\s*/\s*(\d+)$');
    final Match? mm = mixedReg.firstMatch(s);
    if (mm != null) {
      final int w = int.parse(mm.group(1)!);
      final int n = int.parse(mm.group(2)!);
      final int d = int.parse(mm.group(3)!);
      if (d == 0) throw const FormatException('Denominator cannot be zero.');
      final int impNum = w * d + n;
      return (
      num: impNum,
      den: d,
      value: impNum / d,
      latex: '$w\\frac{$n}{$d}',
      isFrac: true,
      );
    }

    // Simple fraction e.g. "1/3"
    final RegExp fracReg = RegExp(r'^(\d+)\s*/\s*(\d+)$');
    final Match? fm = fracReg.firstMatch(s);
    if (fm != null) {
      final int n = int.parse(fm.group(1)!);
      final int d = int.parse(fm.group(2)!);
      if (d == 0) throw const FormatException('Denominator cannot be zero.');
      return (
      num: n,
      den: d,
      value: n / d,
      latex: '\\frac{$n}{$d}',
      isFrac: true,
      );
    }

    final double? dv = double.tryParse(s);
    if (dv == null) throw FormatException("Invalid number '$raw'.");
    return (
    num: dv.round(),
    den: 1,
    value: dv,
    latex: _fmtCleanNum(dv),
    isFrac: false,
    );
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static CapitalMarketsResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String input3 = '',
    String input4 = '',
    String currency = '₦',
  }) {
    try {
      if (mode == 0) {
        return _solveInvestmentTime(input1, input2, input3, currency);
      } else if (mode == 1) {
        return _solveShareTrading(input1, input2, input3, input4, currency);
      } else if (mode == 2) {
        return _solveSharesAndDividend(input1, input2, input3, currency);
      } else {
        return _solveDebentureStock(input1, input2, input3, currency);
      }
    } catch (e) {
      return CapitalMarketsResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your financial values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: INVESTMENT TIME VIA SIMPLE INTEREST & LOG TABLES (T = 100I / PR)
  // ===========================================================================
  static CapitalMarketsResult _solveInvestmentTime(
      String pStr,
      String iStr,
      String rStr,
      String curr,
      ) {
    final double? p = double.tryParse(pStr.trim().replaceAll(',', ''));
    final double? interest = double.tryParse(iStr.trim().replaceAll(',', ''));
    if (p == null || p <= 0 || interest == null || interest <= 0) {
      throw const FormatException(
        'Please enter positive values for Principal (P) and Interest (I).',
      );
    }

    final rParsed = _parseMixedOrDecimal(rStr);
    if (rParsed.value <= 0) {
      throw const FormatException(
        'Please enter a positive annual rate (e.g. 6 3/4 or 6.75).',
      );
    }

    // Simplify T = (100 * I) / (P * R)
    // If R = rNum / rDen, multiply numerator and denominator by rDen, and cancel 100 into P if divisible!
    final double numFactor1 = interest;
    final double numFactor2 = rParsed.isFrac ? rParsed.den.toDouble() : 100.0;
    final double denFactor1 = rParsed.isFrac ? (p / 100.0) : p;
    final double denFactor2 = rParsed.isFrac ? rParsed.num.toDouble() : rParsed.value;

    final double logN1 = _log4(numFactor1);
    final double logN2 = _log4(numFactor2);
    final double numLogSum = double.parse((logN1 + logN2).toStringAsFixed(4));

    final double logD1 = _log4(denFactor1);
    final double logD2 = _log4(denFactor2);
    final double denLogSum = double.parse((logD1 + logD2).toStringAsFixed(4));

    final double diffLog = double.parse((numLogSum - denLogSum).toStringAsFixed(4));
    final double exactTime = (100.0 * interest) / (p * rParsed.value);
    final String timeClean = _fmtCleanNum(exactTime, maxDec: 2);
    final String timeMixed = ((exactTime * 2) - (exactTime * 2).round()).abs() < 1e-4 &&
        (exactTime - exactTime.round()).abs() > 1e-4
        ? '${exactTime.floor()}\\frac{1}{2}'
        : timeClean;

    final String noLogTable =
        "\\begin{array}{l|r|r} \\textbf{No.} & \\textbf{Log} & \\textbf{Work} \\\\ \\hline "
        "${_fmtCleanNum(numFactor1, maxDec: 2)} & ${_fmtLog(logN1)} & \\\\ "
        "${_fmtCleanNum(numFactor2, maxDec: 2)} & +\\;${_fmtLog(logN2)} & \\\\ \\hline "
        "\\textbf{Numerator} & ${_fmtLog(numLogSum)} & ${_fmtLog(numLogSum)} \\\\ \\hline "
        "${_fmtCleanNum(denFactor1, maxDec: 2)} & ${_fmtLog(logD1)} & - \\\\ "
        "${_fmtCleanNum(denFactor2, maxDec: 2)} & +\\;${_fmtLog(logD2)} & \\\\ \\hline "
        "\\textbf{Denominator} & ${_fmtLog(denLogSum)} & ${_fmtLog(denLogSum)} \\\\ \\hline "
        "\\textbf{Antilog } ($timeClean) & & \\mathbf{${_fmtLog(diffLog)}} \\\\ \\hline \\end{array}";

    return CapitalMarketsResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Formula": "T = \\frac{100I}{PR}",
        "Resulting Log": _fmtLog(diffLog),
        "Investment Time": "\\mathbf{$timeMixed \\text{ years}}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Find the Time } T \\textbf{ for } \\text{${_fmtMoney(p, curr)}} \\textbf{ to Earn } \\text{${_fmtMoney(interest, curr)}} \\textbf{ at } ${rParsed.latex}\\% \\textbf{ p.a.}",
        "",
        "\\textbf{Step 1: State the Simple Interest Formula \\& Make } T \\textbf{ the Subject}",
        "I = \\frac{PRT}{100} \\implies T = \\frac{100I}{PR}",
        if (rParsed.isFrac)
          "R = ${rParsed.latex}\\% = \\frac{${rParsed.num}}{${rParsed.den}}\\%",
        "T = \\frac{100 \\times ${_fmtCleanNum(interest, maxDec: 2)}}{${_fmtCleanNum(p)} \\times ${rParsed.isFrac ? '\\frac{${rParsed.num}}{${rParsed.den}}' : _fmtCleanNum(rParsed.value)}} = \\frac{${_fmtCleanNum(numFactor1, maxDec: 2)} \\times ${_fmtCleanNum(numFactor2)}}{${_fmtCleanNum(denFactor1)} \\times ${_fmtCleanNum(denFactor2)}}",
        "",
        "\\textbf{Step 2: Evaluate Using the } \\mathbf{\\text{No. } | \\text{ Log}} \\textbf{ Table}",
        noLogTable,
        "",
        "\\textbf{Step 3: Take the Antilogarithm}",
        "\\text{antilog}(${_fmtLog(diffLog)}) = \\mathbf{$timeClean}",
        "\\therefore \\; \\text{It will take } \\mathbf{$timeMixed \\text{ years}}.",
      ],
      steps: [
        CapitalMarketsStep(
          title: "Step 1: Rearrange \$I = \\frac{PRT}{100}\$ for Time (\$T\$) & Clear Fractions",
          description: rParsed.isFrac
              ? "• Convert the mixed rate \$${rParsed.latex}\\% = \\frac{${rParsed.num}}{${rParsed.den}}\\%\$, substitute into \$T = \\frac{100I}{PR}\$, and simplify by multiplying top and bottom by ${rParsed.den} and cancelling 100."
              : "• Substitute \$P\$, \$I\$, and \$R\$ into \$T = \\frac{100I}{PR}\$.",
          mathLinesLaTeX: [
            "T = \\frac{${_fmtCleanNum(numFactor1, maxDec: 2)} \\times ${_fmtCleanNum(numFactor2)}}{${_fmtCleanNum(denFactor1)} \\times ${_fmtCleanNum(denFactor2)}}",
          ],
        ),
        CapitalMarketsStep(
          title: "Step 2: Evaluate Numerator & Denominator Using a No. | Log Table",
          description:
          "• Add the logs in the numerator (\$${_fmtLog(numLogSum)}\$), add the logs in the denominator (\$${_fmtLog(denLogSum)}\$), and subtract: \$${_fmtLog(numLogSum)} - ${_fmtLog(denLogSum)} = ${_fmtLog(diffLog)}\$.",
          mathLinesLaTeX: [noLogTable],
        ),
        CapitalMarketsStep(
          title: "Step 3: Find the Antilogarithm of \$${_fmtLog(diffLog)}\$",
          description:
          "• Taking the antilog gives \$$timeClean\$ years (i.e., \$$timeMixed\$ years).",
          mathLinesLaTeX: [
            "\\therefore \\; T = \\mathbf{$timeMixed \\text{ years}}",
          ],
        ),
      ],
      canvasData: CapitalMarketsCanvasData(
        headerLaTeX:
        "\\text{Capital Markets Investment Time: } T = \\frac{100I}{PR}",
        subHeaderLaTeX:
        "\\text{Log}(T) = ${_fmtLog(numLogSum)} - ${_fmtLog(denLogSum)} = ${_fmtLog(diffLog)} \\implies \\mathbf{$timeMixed \\text{ years}}",
        card1Title: "Principal (P)",
        card1LaTeX: "\\text{${_fmtMoney(p, curr)}}",
        card2Title: "Rate (R)",
        card2LaTeX: "${rParsed.latex}\\%",
        card3Title: "Time (T)",
        card3LaTeX: "\\mathbf{$timeMixed \\text{ yrs}}",
        mainBoxLaTeX: noLogTable,
        bottomSummaryLaTeX: "\\therefore \\; \\text{It will take } \\mathbf{$timeMixed \\text{ years}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: SHARE TRADING — TOTAL VALUE, PROFIT/LOSS & GIFTED SHARES
  // ===========================================================================
  static CapitalMarketsResult _solveShareTrading(
      String sharesStr,
      String buyPriceStr,
      String sellPriceStr,
      String giftedFracStr,
      String curr,
      ) {
    final double? totalShares =
    double.tryParse(sharesStr.trim().replaceAll(',', ''));
    final double? buyPrice =
    double.tryParse(buyPriceStr.trim().replaceAll(',', ''));

    if (totalShares == null || totalShares <= 0 || buyPrice == null || buyPrice <= 0) {
      throw const FormatException(
        'Enter positive values for Number of Shares and Share Price.',
      );
    }

    // Subcase A: Total Value of Traded Shares Only (sellPrice is blank)
    if (sellPriceStr.trim().isEmpty) {
      final double logS = _log4(totalShares);
      final double logP = _log4(buyPrice);
      final double sumLog = double.parse((logS + logP).toStringAsFixed(4));
      final double exactTotal = totalShares * buyPrice;
      final String total3sf = _roundTo3Sf(exactTotal);

      final String noLogTable =
          "\\begin{array}{l|r} \\textbf{No.} & \\textbf{Log} \\\\ \\hline "
          "${_fmtCleanNum(totalShares)} & ${_fmtLog(logS)} \\\\ "
          "${_fmtCleanNum(buyPrice, maxDec: 3)} & +\\;${_fmtLog(logP)} \\\\ \\hline "
          "\\textbf{Antilog (Total Value)} & \\mathbf{${_fmtLog(sumLog)}} \\\\ \\hline \\end{array}";

      return CapitalMarketsResult(
        mode: 1,
        finalAnswersLaTeX: {
          "Total Shares": _fmtCleanNum(totalShares),
          "Exact Value": "\\text{${_fmtMoney(exactTotal, curr)}}",
          "To 3 Significant Figures": "\\mathbf{\\text{$curr$total3sf}}",
        },
        workingsLaTeX: [
          "\\textbf{Problem: Calculate Total Value of } ${_fmtCleanNum(totalShares)} \\textbf{ Shares at } \\text{${_fmtMoney(buyPrice, curr)}} \\textbf{ Each}",
          "\\text{Total Value} = \\text{Number of Shares} \\times \\text{Price per Share}",
          noLogTable,
          "\\text{antilog}(${_fmtLog(sumLog)}) \\approx \\mathbf{\\text{${_fmtMoney(exactTotal, curr, nearestUnit: true)}}}",
          "\\therefore \\; \\text{To 3 significant figures: } \\mathbf{\\text{$curr$total3sf}}",
        ],
        steps: [
          CapitalMarketsStep(
            title: "Step 1: Multiply Number of Shares by Share Price Using Log Tables",
            description:
            "• Add \$\\log(${_fmtCleanNum(totalShares)}) = ${_fmtLog(logS)}\$ and \$\\log(${_fmtCleanNum(buyPrice, maxDec: 3)}) = ${_fmtLog(logP)}\$ to obtain \$${_fmtLog(sumLog)}\$.",
            mathLinesLaTeX: [noLogTable],
          ),
          CapitalMarketsStep(
            title: "Step 2: Take the Antilogarithm & Round to 3 Significant Figures",
            description:
            "• The total traded share value is ${_fmtMoney(exactTotal, curr, nearestUnit: true)}, which rounds to **$curr$total3sf** (3 s.f.).",
            mathLinesLaTeX: [
              "\\therefore \\; \\text{Total Value} = \\mathbf{\\text{$curr$total3sf}} \\; (3\\text{ s.f.})",
            ],
          ),
        ],
        canvasData: CapitalMarketsCanvasData(
          headerLaTeX:
          "\\text{Stock Exchange Traded Value: } ${_fmtCleanNum(totalShares)} \\times \\text{${_fmtMoney(buyPrice, curr)}}",
          subHeaderLaTeX:
          "\\text{Log Sum} = ${_fmtLog(sumLog)} \\implies \\mathbf{\\text{$curr$total3sf}} \\; (3\\text{ s.f.})",
          card1Title: "Shares Traded",
          card1LaTeX: _fmtCleanNum(totalShares),
          card2Title: "Unit Price",
          card2LaTeX: "\\text{${_fmtMoney(buyPrice, curr)}}",
          card3Title: "Value (3 s.f.)",
          card3LaTeX: "\\mathbf{\\text{$curr$total3sf}}",
          mainBoxLaTeX: noLogTable,
          bottomSummaryLaTeX:
          "\\therefore \\; \\text{Total Value} = \\mathbf{\\text{$curr$total3sf}} \\; (3\\text{ s.f.})",
        ),
      );
    }

    // Subcase B: Buy & Sell Profit / Loss (with Optional Gifted Fraction)
    final double? sellPrice =
    double.tryParse(sellPriceStr.trim().replaceAll(',', ''));
    if (sellPrice == null || sellPrice <= 0) {
      throw const FormatException('Please enter a valid positive selling price per share.');
    }

    final gifted = _parseMixedOrDecimal(giftedFracStr);
    if (gifted.value < 0 || gifted.value >= 1.0) {
      throw const FormatException(
        'Gifted/kept fraction must be between 0 and less than 1 (e.g. 0 or 1/3).',
      );
    }

    final double sharesGifted = totalShares * gifted.value;
    final double sharesSold = totalShares - sharesGifted;

    // Cost Price via Log Table
    final double logBuyShares = _log4(totalShares);
    final double logBuyPrice = _log4(buyPrice);
    final double logCostSum =
    double.parse((logBuyShares + logBuyPrice).toStringAsFixed(4));
    final double totalCost = totalShares * buyPrice;

    // Selling Proceeds via Log Table
    final double logSoldShares = _log4(sharesSold);
    final double logSellPrice = _log4(sellPrice);
    final double logProceedsSum =
    double.parse((logSoldShares + logSellPrice).toStringAsFixed(4));
    final double totalProceeds = sharesSold * sellPrice;

    final double netDiff = totalProceeds - totalCost;
    final bool isProfit = netDiff >= 0;
    final String outcomeWord = isProfit ? 'Profit' : 'Loss';
    final double absDiff = netDiff.abs();

    final String tableLaTeX =
        "\\begin{array}{l|r|r} \\textbf{Transaction} & \\textbf{Log Calculation} & \\textbf{Amount ($curr)} \\\\ \\hline "
        "\\textbf{Initial Cost} & ${_fmtLog(logBuyShares)} + ${_fmtLog(logBuyPrice)} = ${_fmtLog(logCostSum)} & \\text{${_fmtMoney(totalCost, curr)}} \\\\ \\hline "
        "\\textbf{Sales Proceeds} & ${_fmtLog(logSoldShares)} + ${_fmtLog(logSellPrice)} = ${_fmtLog(logProceedsSum)} & \\text{${_fmtMoney(totalProceeds, curr)}} \\\\ \\hline "
        "\\textbf{Net $outcomeWord} & \\text{Proceeds} - \\text{Cost} & \\mathbf{\\text{${_fmtMoney(absDiff, curr, nearestUnit: true)}}} \\\\ \\hline \\end{array}";

    return CapitalMarketsResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Initial Outlay (Cost)": "\\text{${_fmtMoney(totalCost, curr)}}",
        "Total Sales Proceeds": "\\text{${_fmtMoney(totalProceeds, curr)}}",
        "Net $outcomeWord (Nearest Unit)":
        "\\mathbf{\\text{$outcomeWord of ${_fmtMoney(absDiff, curr, nearestUnit: true)}}}",
      },
      workingsLaTeX: [
        "\\textbf{Share Trading Profit \\& Loss Analysis Using Logarithm Tables}",
        "",
        "\\textbf{Step 1: Calculate Initial Outlay (Total Cost of ${_fmtCleanNum(totalShares)} Shares at ${_fmtMoney(buyPrice, curr)})}",
        "\\log(\\text{Cost}) = \\log(${_fmtCleanNum(totalShares)}) + \\log(${_fmtCleanNum(buyPrice, maxDec: 3)}) = ${_fmtLog(logBuyShares)} + ${_fmtLog(logBuyPrice)} = \\mathbf{${_fmtLog(logCostSum)}}",
        "\\text{Initial Cost} = \\text{antilog}(${_fmtLog(logCostSum)}) = \\mathbf{\\text{${_fmtMoney(totalCost, curr)}}}",
        "",
        if (sharesGifted > 0) ...[
          "\\textbf{Step 2: Deduct Gifted Shares } (${gifted.latex} \\text{ of } ${_fmtCleanNum(totalShares)})",
          "\\text{Shares given away} = ${gifted.latex} \\times ${_fmtCleanNum(totalShares)} = \\mathbf{${_fmtCleanNum(sharesGifted)}}",
          "\\text{Shares remaining to sell} = ${_fmtCleanNum(totalShares)} - ${_fmtCleanNum(sharesGifted)} = \\mathbf{${_fmtCleanNum(sharesSold)}}",
          "",
        ],
        "\\textbf{Step ${sharesGifted > 0 ? 3 : 2}: Calculate Total Sales Proceeds (${_fmtCleanNum(sharesSold)} Shares at ${_fmtMoney(sellPrice, curr)})}",
        "\\log(\\text{Proceeds}) = \\log(${_fmtCleanNum(sharesSold)}) + \\log(${_fmtCleanNum(sellPrice, maxDec: 3)}) = ${_fmtLog(logSoldShares)} + ${_fmtLog(logSellPrice)} = \\mathbf{${_fmtLog(logProceedsSum)}}",
        "\\text{Total Proceeds} = \\text{antilog}(${_fmtLog(logProceedsSum)}) = \\mathbf{\\text{${_fmtMoney(totalProceeds, curr)}}}",
        "",
        "\\textbf{Step ${sharesGifted > 0 ? 4 : 3}: Determine Profit or Loss}",
        tableLaTeX,
        "\\text{$outcomeWord} = |\\text{${_fmtMoney(totalProceeds, curr)}} - \\text{${_fmtMoney(totalCost, curr)}}| = \\mathbf{\\text{${_fmtMoney(absDiff, curr)}}} \\approx \\mathbf{\\text{${_fmtMoney(absDiff, curr, nearestUnit: true)}}} \\; (\\text{nearest unit})",
      ],
      steps: [
        CapitalMarketsStep(
          title: "Step 1: Find Initial Outlay (Total Purchase Cost) Using Log Tables",
          description:
          "• Multiply ${_fmtCleanNum(totalShares)} shares by ${_fmtMoney(buyPrice, curr)} using logarithms (\$${_fmtLog(logBuyShares)} + ${_fmtLog(logBuyPrice)} = ${_fmtLog(logCostSum)}\$) → **${_fmtMoney(totalCost, curr)}**.",
          mathLinesLaTeX: [
            "\\text{Initial Cost} = \\mathbf{\\text{${_fmtMoney(totalCost, curr)}}}",
          ],
        ),
        if (sharesGifted > 0)
          CapitalMarketsStep(
            title: "Step 2: Subtract the Gifted Shares (\$${gifted.latex}\$ of Total)",
            description:
            "• Gifted shares = \$${gifted.latex} \\times ${_fmtCleanNum(totalShares)} = ${_fmtCleanNum(sharesGifted)}\$, leaving **${_fmtCleanNum(sharesSold)} shares** to sell.",
            mathLinesLaTeX: [
              "\\text{Remaining Shares} = ${_fmtCleanNum(totalShares)} - ${_fmtCleanNum(sharesGifted)} = \\mathbf{${_fmtCleanNum(sharesSold)}}",
            ],
          ),
        CapitalMarketsStep(
          title:
          "Step ${sharesGifted > 0 ? 3 : 2}: Find Sales Proceeds & Compare with Cost",
          description:
          "• Selling ${_fmtCleanNum(sharesSold)} shares at ${_fmtMoney(sellPrice, curr)} yields **${_fmtMoney(totalProceeds, curr)}**.\n"
              "• Since Proceeds are ${isProfit ? 'greater than' : 'less than'} Cost, the investor made a **$outcomeWord of ${_fmtMoney(absDiff, curr, nearestUnit: true)}** (to the nearest unit).",
          mathLinesLaTeX: [tableLaTeX],
        ),
      ],
      canvasData: CapitalMarketsCanvasData(
        headerLaTeX:
        "\\text{Share Trading Analysis: } \\mathbf{\\text{$outcomeWord of ${_fmtMoney(absDiff, curr, nearestUnit: true)}}}",
        subHeaderLaTeX:
        "\\text{Cost: ${_fmtMoney(totalCost, curr)}} \\quad | \\quad \\text{Proceeds: ${_fmtMoney(totalProceeds, curr)}}",
        card1Title: "Total Cost",
        card1LaTeX: "\\text{${_fmtMoney(totalCost, curr)}}",
        card2Title: "Sales Proceeds",
        card2LaTeX: "\\text{${_fmtMoney(totalProceeds, curr)}}",
        card3Title: "Net $outcomeWord",
        card3LaTeX: "\\mathbf{\\text{${_fmtMoney(absDiff, curr, nearestUnit: true)}}}",
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; \\text{Net $outcomeWord} = \\mathbf{\\text{${_fmtMoney(absDiff, curr, nearestUnit: true)}}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 2: SHARES PURCHASED & TOTAL DIVIDEND RECEIVED
  // ===========================================================================
  static CapitalMarketsResult _solveSharesAndDividend(
      String amountPaidStr,
      String sharePriceStr,
      String dividendPerShareStr,
      String curr,
      ) {
    final double? paid =
    double.tryParse(amountPaidStr.trim().replaceAll(',', ''));
    final double? price =
    double.tryParse(sharePriceStr.trim().replaceAll(',', ''));
    final double? divPerShare =
    double.tryParse(dividendPerShareStr.trim().replaceAll(',', ''));

    if (paid == null || paid <= 0 || price == null || price <= 0) {
      throw const FormatException(
        'Enter positive values for Total Amount Paid and Market Price per Share.',
      );
    }

    final double numShares = paid / price;
    final double logPaid = _log4(paid);
    final double logPrice = _log4(price);
    final double logShares = double.parse((logPaid - logPrice).toStringAsFixed(4));

    final bool hasDiv = divPerShare != null && divPerShare > 0;
    final double totalDividend = hasDiv ? (numShares * divPerShare) : 0.0;

    final String tableLaTeX =
        "\\begin{array}{l|c|c} \\textbf{Quantity} & \\textbf{Formula / Log Work} & \\textbf{Result} \\\\ \\hline "
        "\\textbf{(a) Shares Bought} & \\frac{${_fmtCleanNum(paid)}}{${_fmtCleanNum(price, maxDec: 2)}} \\; (${_fmtLog(logPaid)} - ${_fmtLog(logPrice)} = ${_fmtLog(logShares)}) & \\mathbf{${_fmtCleanNum(numShares)} \\text{ shares}} \\\\ \\hline "
        "${hasDiv ? '\\textbf{(b) Total Dividend} & ${_fmtCleanNum(numShares)} \\times \\text{${_fmtMoney(divPerShare, curr)}} & \\mathbf{\\text{${_fmtMoney(totalDividend, curr)}}} \\\\ \\hline ' : ''}"
        "\\end{array}";

    return CapitalMarketsResult(
      mode: 2,
      finalAnswersLaTeX: {
        "(a) Shares Purchased": "\\mathbf{${_fmtCleanNum(numShares)} \\text{ shares}}",
        if (hasDiv)
          "(b) Total Dividend": "\\mathbf{\\text{${_fmtMoney(totalDividend, curr)}}}",
      },
      workingsLaTeX: [
        "\\textbf{(a) Calculate Number of Shares Purchased:}",
        "\\text{Number of Shares} = \\frac{\\text{Total Amount Paid}}{\\text{Market Price per Share}} = \\frac{${_fmtCleanNum(paid)}}{${_fmtCleanNum(price, maxDec: 2)}}",
        "\\log(\\text{Shares}) = ${_fmtLog(logPaid)} - ${_fmtLog(logPrice)} = ${_fmtLog(logShares)} \\implies \\mathbf{${_fmtCleanNum(numShares)} \\text{ shares}}",
        if (hasDiv) ...[
          "",
          "\\textbf{(b) Calculate Total Dividend Received:}",
          "\\text{Total Dividend} = \\text{Number of Shares} \\times \\text{Dividend per Share}",
          "= ${_fmtCleanNum(numShares)} \\times \\text{${_fmtMoney(divPerShare, curr)}} = \\mathbf{\\text{${_fmtMoney(totalDividend, curr)}}}",
        ],
      ],
      steps: [
        CapitalMarketsStep(
          title: "Step 1: Divide Amount Paid by Market Price per Share",
          description:
          "• Number of shares = \$\\frac{${_fmtCleanNum(paid)}}{${_fmtCleanNum(price, maxDec: 2)}} = ${_fmtCleanNum(numShares)}\$ shares.",
          mathLinesLaTeX: [
            "\\text{Shares} = \\frac{${_fmtCleanNum(paid)}}{${_fmtCleanNum(price, maxDec: 2)}} = \\mathbf{${_fmtCleanNum(numShares)}}",
          ],
        ),
        if (hasDiv)
          CapitalMarketsStep(
            title: "Step 2: Multiply Number of Shares by Dividend per Share",
            description:
            "• Total dividend = \$${_fmtCleanNum(numShares)} \\times ${_fmtMoney(divPerShare, curr)} = ${_fmtMoney(totalDividend, curr)}\$.",
            mathLinesLaTeX: [tableLaTeX],
          ),
      ],
      canvasData: CapitalMarketsCanvasData(
        headerLaTeX: "\\text{Shares \\& Dividend Calculator}",
        subHeaderLaTeX:
        "\\text{Shares} = ${_fmtCleanNum(numShares)} ${hasDiv ? '\\quad | \\quad \\text{Dividend} = \\text{${_fmtMoney(totalDividend, curr)}}' : ''}",
        card1Title: "Amount Paid",
        card1LaTeX: "\\text{${_fmtMoney(paid, curr)}}",
        card2Title: "Shares Bought",
        card2LaTeX: "\\mathbf{${_fmtCleanNum(numShares)}}",
        card3Title: "Total Dividend",
        card3LaTeX:
        hasDiv ? "\\mathbf{\\text{${_fmtMoney(totalDividend, curr)}}}" : "-",
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; \\mathbf{${_fmtCleanNum(numShares)} \\text{ shares}}${hasDiv ? ', \\; \\text{Dividend} = \\mathbf{\\text{${_fmtMoney(totalDividend, curr)}}}' : ''}",
      ),
    );
  }

  // ===========================================================================
  // MODE 3: DEBENTURE STOCK COST & ANNUAL RETURN
  // ===========================================================================
  static CapitalMarketsResult _solveDebentureStock(
      String nominalStr,
      String rateStr,
      String marketPricePer100Str,
      String curr,
      ) {
    final double? nominal =
    double.tryParse(nominalStr.trim().replaceAll(',', ''));
    final double? rate = double.tryParse(rateStr.trim().replaceAll('%', ''));
    final double? pricePer100 =
    double.tryParse(marketPricePer100Str.trim().replaceAll(',', ''));

    if (nominal == null ||
        nominal <= 0 ||
        rate == null ||
        rate <= 0 ||
        pricePer100 == null ||
        pricePer100 <= 0) {
      throw const FormatException(
        'Enter positive values for Nominal Stock Value (e.g. 600), Interest Rate % (e.g. 16), and Market Price per 100 (e.g. 105).',
      );
    }

    final double cost = (nominal / 100.0) * pricePer100;
    final double annualReturn = (rate / 100.0) * nominal;
    final double yieldPct = (annualReturn / cost) * 100.0;

    final String tableLaTeX =
        "\\begin{array}{l|c|c} \\textbf{Metric} & \\textbf{Calculation} & \\textbf{Value} \\\\ \\hline "
        "\\textbf{Cost of Stock} & \\frac{${_fmtCleanNum(nominal)}}{100} \\times ${_fmtCleanNum(pricePer100)} & \\mathbf{\\text{${_fmtMoney(cost, curr)}}} \\\\ \\hline "
        "\\textbf{Annual Return} & \\frac{${_fmtCleanNum(rate)}}{100} \\times ${_fmtCleanNum(nominal)} & \\mathbf{\\text{${_fmtMoney(annualReturn, curr)}}} \\\\ \\hline "
        "\\textbf{Effective Yield} & \\frac{${_fmtCleanNum(annualReturn)}}{${_fmtCleanNum(cost)}} \\times 100\\% & \\mathbf{${yieldPct.toStringAsFixed(2)}\\%} \\\\ \\hline \\end{array}";

    return CapitalMarketsResult(
      mode: 3,
      finalAnswersLaTeX: {
        "Cost of Debenture Stock": "\\mathbf{\\text{${_fmtMoney(cost, curr)}}}",
        "Annual Return": "\\mathbf{\\text{${_fmtMoney(annualReturn, curr)}}}",
        "Effective Yield": "${yieldPct.toStringAsFixed(2)}\\%",
      },
      workingsLaTeX: [
        "\\textbf{Debenture Stock: } \\text{${_fmtMoney(nominal, curr)}} \\text{ of } ${_fmtCleanNum(rate)}\\% \\text{ Stock at } \\text{${_fmtMoney(pricePer100, curr)}} \\text{ per } \\text{${_fmtMoney(100, curr)}}",
        "",
        "\\textbf{Step 1: Calculate Cost of the Debenture Stock}",
        "\\text{Cost} = \\frac{\\text{Nominal Value}}{100} \\times \\text{Market Price} = \\frac{${_fmtCleanNum(nominal)}}{100} \\times ${_fmtCleanNum(pricePer100)} = ${_fmtCleanNum(nominal / 100)} \\times ${_fmtCleanNum(pricePer100)} = \\mathbf{\\text{${_fmtMoney(cost, curr)}}}",
        "",
        "\\textbf{Step 2: Calculate the Annual Interest Return (Always Based on Nominal Value!)}",
        "\\text{Return} = \\frac{${_fmtCleanNum(rate)}}{100} \\times ${_fmtCleanNum(nominal)} = \\mathbf{\\text{${_fmtMoney(annualReturn, curr)}}}",
        "",
        tableLaTeX,
      ],
      steps: [
        CapitalMarketsStep(
          title: "Step 1: Calculate the Purchase Cost of the Stock",
          description:
          "• Since each ${_fmtMoney(100, curr)} of nominal stock costs ${_fmtMoney(pricePer100, curr)}, the cost of ${_fmtMoney(nominal, curr)} nominal stock is \$\\frac{${_fmtCleanNum(nominal)}}{100} \\times ${_fmtCleanNum(pricePer100)} = ${_fmtMoney(cost, curr)}\$.",
          mathLinesLaTeX: [
            "\\text{Cost} = \\frac{${_fmtCleanNum(nominal)}}{100} \\times ${_fmtCleanNum(pricePer100)} = \\mathbf{\\text{${_fmtMoney(cost, curr)}}}",
          ],
        ),
        CapitalMarketsStep(
          title: "Step 2: Calculate the Annual Return (${_fmtCleanNum(rate)}% of Nominal Value)",
          description:
          "• Debenture interest is ALWAYS paid on the nominal (par) value: \$\\frac{${_fmtCleanNum(rate)}}{100} \\times ${_fmtCleanNum(nominal)} = ${_fmtMoney(annualReturn, curr)}\$.",
          mathLinesLaTeX: [tableLaTeX],
        ),
      ],
      canvasData: CapitalMarketsCanvasData(
        headerLaTeX:
        "\\text{Debenture Stock: ${_fmtMoney(nominal, curr)} at ${_fmtCleanNum(rate)}\\% (Price ${_fmtMoney(pricePer100, curr)})}",
        subHeaderLaTeX:
        "\\text{Cost} = \\mathbf{\\text{${_fmtMoney(cost, curr)}}} \\quad | \\quad \\text{Return} = \\mathbf{\\text{${_fmtMoney(annualReturn, curr)}}}",
        card1Title: "Nominal Stock",
        card1LaTeX: "\\text{${_fmtMoney(nominal, curr)}}",
        card2Title: "Purchase Cost",
        card2LaTeX: "\\mathbf{\\text{${_fmtMoney(cost, curr)}}}",
        card3Title: "Annual Return",
        card3LaTeX: "\\mathbf{\\text{${_fmtMoney(annualReturn, curr)}}}",
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; \\text{Cost} = \\mathbf{\\text{${_fmtMoney(cost, curr)}}}, \\quad \\text{Return} = \\mathbf{\\text{${_fmtMoney(annualReturn, curr)}}}",
      ),
    );
  }
}