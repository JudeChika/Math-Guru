import 'dart:math' as math;
import 'indices_and_logs_models.dart';

/// Exact rational number helper for fractional/decimal bases, numbers, and exponents.
class _LogRat {
  final int num;
  final int den;

  const _LogRat(this.num, [this.den = 1]);

  static int gcd(int a, int b) {
    a = a.abs();
    b = b.abs();
    while (b != 0) {
      final int t = b;
      b = a % b;
      a = t;
    }
    return a == 0 ? 1 : a;
  }

  factory _LogRat.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _LogRat(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _LogRat(sign * (an ~/ g), ad ~/ g);
  }

  factory _LogRat.parse(String raw) {
    final String s =
    raw.trim().replaceAll('−', '-').replaceAll('(', '').replaceAll(')', '');
    if (s.isEmpty) throw const FormatException('Empty number.');
    if (s.contains('/')) {
      final List<String> p = s.split('/');
      return _LogRat.from(int.parse(p[0].trim()), int.parse(p[1].trim()));
    }
    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0]) * d + int.parse(p[1]);
      return _LogRat.from(neg ? -n : n, d);
    }
    return _LogRat.from(int.parse(s), 1);
  }

  _LogRat operator +(_LogRat o) =>
      _LogRat.from(num * o.den + o.num * den, den * o.den);
  _LogRat operator -(_LogRat o) =>
      _LogRat.from(num * o.den - o.num * den, den * o.den);
  _LogRat operator *(_LogRat o) => _LogRat.from(num * o.num, den * o.den);
  _LogRat operator /(_LogRat o) {
    if (o.num == 0) throw const FormatException('Cannot divide by zero.');
    return _LogRat.from(num * o.den, den * o.num);
  }

  double get toDouble => num / den;
  bool get isInt => den == 1;
  bool get isOne => num == 1 && den == 1;
  bool get isNeg => num < 0;

  String toLaTeX() {
    if (num == 0) return '0';
    final String sign = num < 0 ? '-' : '';
    final int an = num.abs();
    if (den == 1) return '$sign$an';
    return '$sign\\frac{$an}{$den}';
  }

  String toMixedLaTeX() {
    if (den == 1 || num.abs() < den) return toLaTeX();
    final String sign = num < 0 ? '-' : '';
    final int an = num.abs();
    final int w = an ~/ den;
    final int r = an % den;
    if (r == 0) return '$sign$w';
    return '$sign$w\\frac{$r}{$den}';
  }
}

class IndicesAndLogsLogic {
  // ===========================================================================
  // CURATED PRACTICE & EXAM PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<IndicesAndLogsPreset> examPresets = [
    IndicesAndLogsPreset(
      chipLabel: "Index Forms of 64: 8² = 4³ = 2⁶",
      mode: 0,
      input1: "64",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Index Forms of 81: 9² = 3⁴",
      mode: 0,
      input1: "81",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Index → Log: 2³ = 8",
      mode: 1,
      input1: "2",
      input2: "3",
      input3: "8",
      subOption: "index_to_log",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Index → Log (Zero Power): 10⁰ = 1",
      mode: 1,
      input1: "10",
      input2: "0",
      input3: "1",
      subOption: "index_to_log",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Index → Log (Symbolic): x⁵ = 243",
      mode: 1,
      input1: "x",
      input2: "5",
      input3: "243",
      subOption: "index_to_log",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Log → Index: log₄ 8 = 3/2",
      mode: 1,
      input1: "4",
      input2: "8",
      input3: "3/2",
      subOption: "log_to_index",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Log → Index (Negative): log₀.₂ 25 = −2",
      mode: 1,
      input1: "0.2",
      input2: "25",
      input3: "-2",
      subOption: "log_to_index",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Log → Index (Fraction): log₉ (1/27) = −3/2",
      mode: 1,
      input1: "9",
      input2: "1/27",
      input3: "-3/2",
      subOption: "log_to_index",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Evaluate: log₁₀ 100",
      mode: 2,
      input1: "10",
      input2: "100",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Evaluate: log₃ 81",
      mode: 2,
      input1: "3",
      input2: "81",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Evaluate Fraction: log₃ (1/27)",
      mode: 2,
      input1: "3",
      input2: "1/27",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Evaluate Decimal Base: log₀.₅ 32",
      mode: 2,
      input1: "0.5",
      input2: "32",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Evaluate Decimal Number: log₈ 0.0625",
      mode: 2,
      input1: "8",
      input2: "0.0625",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Evaluate Decimal Number: log₄ 0.125",
      mode: 2,
      input1: "4",
      input2: "0.125",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Solve Unknown Number: log₉ y = 1/2",
      mode: 3,
      input1: "9",
      input2: "y",
      input3: "1/2",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Solve Unknown Number: log₁₀ x = −1",
      mode: 3,
      input1: "10",
      input2: "x",
      input3: "-1",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Solve Unknown Base: logₓ 9 = 2",
      mode: 3,
      input1: "x",
      input2: "9",
      input3: "2",
    ),
    IndicesAndLogsPreset(
      chipLabel: "Solve Linear RHS: log₄ 8 = x − 1",
      mode: 3,
      input1: "4",
      input2: "8",
      input3: "x - 1",
    ),
  ];

  static String _cleanDouble(double v, {int maxDec = 5}) {
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static String _formatTokenLaTeX(String raw) {
    final String s = raw.trim().replaceAll('−', '-');
    if (s.contains('/')) {
      final List<String> p = s.split('/');
      if (p.length == 2) {
        final String numStr = p[0].trim();
        final String denStr = p[1].trim();
        if (numStr.startsWith('-')) {
          return '-\\frac{${numStr.substring(1)}}{$denStr}';
        }
        return '\\frac{$numStr}{$denStr}';
      }
    }
    return s;
  }

  static int? _logBaseInt(_LogRat r, int base) {
    if (r.num <= 0) return null;
    if (r.isOne) return 0;
    if (r.den == 1) {
      int cur = r.num;
      int k = 0;
      while (cur > 1) {
        if (cur % base != 0) return null;
        cur ~/= base;
        k++;
      }
      return k;
    }
    if (r.num == 1) {
      int cur = r.den;
      int k = 0;
      while (cur > 1) {
        if (cur % base != 0) return null;
        cur ~/= base;
        k++;
      }
      return -k;
    }
    return null;
  }

  static int? _findCommonBase(_LogRat a, _LogRat b) {
    final List<int> candidates = [2, 3, 5, 7, 10, 11, 13, 6, 4, 8, 9, 12];
    for (final int p in candidates) {
      if (_logBaseInt(a, p) != null && _logBaseInt(b, p) != null) {
        return p;
      }
    }
    return null;
  }

  static int? _exactIntRoot(int n, int q) {
    if (n < 0) return null;
    if (n == 0) return 0;
    if (n == 1 || q == 1) return n;
    final int approx = math.pow(n, 1.0 / q).round();
    for (int cand = math.max(1, approx - 2); cand <= approx + 2; cand++) {
      int p = 1;
      for (int i = 0; i < q; i++) {
        p *= cand;
      }
      if (p == n) return cand;
    }
    return null;
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static IndicesAndLogsResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String input3 = '',
    String subOption = '',
  }) {
    try {
      if (mode == 0) {
        return _solveExpressInIndexForm(input1);
      } else if (mode == 1) {
        return _solveConvertIndexLog(
          input1,
          input2,
          input3,
          subOption == 'log_to_index',
        );
      } else if (mode == 2) {
        return _solveEvaluateLog(input1, input2);
      } else {
        return _solveSimpleLogEquation(input1, input2, input3);
      }
    } catch (e) {
      return IndicesAndLogsResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: EXPRESS A NUMBER IN ALL POSSIBLE INDEX & LOGARITHM FORMS
  // ===========================================================================
  static IndicesAndLogsResult _solveExpressInIndexForm(String rawNum) {
    final int? n = int.tryParse(rawNum.trim().replaceAll(',', ''));
    if (n == null || n < 2 || n > 10000000) {
      throw const FormatException(
        'Please enter a whole number between 2 and 10,000,000 (e.g. 64, 81, 125, or 1000).',
      );
    }

    final List<({int base, int exp})> forms = [];
    for (int e = 2; e <= 24; e++) {
      final int? b = _exactIntRoot(n, e);
      if (b != null && b >= 2) {
        forms.add((base: b, exp: e));
      }
    }

    final List<String> rows = [];
    final List<String> linesLaTeX = [];
    final List<String> linesPlain = [];
    final Map<String, String> answers = {};

    if (forms.isEmpty) {
      rows.add("${n}^1 = $n & \\log_{$n} $n = 1 \\\\ \\hline ");
      linesLaTeX.add(
        "\\bullet \\; $n = ${n}^{1} \\iff \\log_{$n} $n = \\mathbf{1} \\; (\\text{no integer power } e \\ge 2)",
      );
      linesPlain.add(
        "• $n cannot be written as an exact power \$b^e\$ with \$e \\ge 2\$, so its simplest index form is \$${n}^1 = $n\$ (\$\\log_{$n} $n = 1\$).",
      );
      answers["Index Form"] = "${n}^{1}";
      answers["Logarithm Form"] = "\\log_{$n} $n = 1";
    } else {
      for (int i = 0; i < forms.length; i++) {
        final f = forms[i];
        final String rep = f.exp <= 6
            ? '${List.filled(f.exp, '${f.base}').join(' \\times ')} = '
            : '';
        rows.add(
          "$rep\\mathbf{${f.base}^{${f.exp}}} = $n & \\mathbf{\\log_{${f.base}} $n = ${f.exp}} \\\\ \\hline ",
        );
        linesLaTeX.add(
          "\\bullet \\; $n = $rep\\mathbf{${f.base}^{${f.exp}}} \\iff \\mathbf{\\log_{${f.base}} $n = ${f.exp}}",
        );
        linesPlain.add(
          "• Using base ${f.base}: \$$n = ${f.base}^{${f.exp}}\$, so \$\\log_{${f.base}} $n = ${f.exp}\$.",
        );
        answers["Base ${f.base}"] =
        "${f.base}^{${f.exp}} = $n \\iff \\log_{${f.base}} $n = ${f.exp}";
      }
    }

    final String tableLaTeX =
        "\\begin{array}{|c|c|} \\hline "
        "\\textbf{Index Form } (a^x = N) & \\textbf{Equivalent Logarithm Form } (\\log_a N = x) \\\\ \\hline "
        "${rows.join()}"
        "\\end{array}";

    return IndicesAndLogsResult(
      mode: 0,
      finalAnswersLaTeX: answers,
      workingsLaTeX: [
        "\\textbf{Problem: Express } $n \\textbf{ in Index Form \\& Equivalent Logarithm Form}",
        "\\text{Fundamental Equivalence: } a^x = N \\iff \\log_a N = x",
        "",
        ...linesLaTeX,
        "",
        tableLaTeX,
      ],
      steps: [
        IndicesAndLogsStep(
          title: "Step 1: Factorise $n\$ into Repeated Equal Factors",
          description:
          "• Check every integer base \$b \\ge 2\$ that multiplies by itself \$e\$ times to equal $n\$.\n"
              "${linesPlain.join('\n')}",
          mathLinesLaTeX: linesLaTeX,
        ),
        IndicesAndLogsStep(
          title: "Step 2: Write the Equivalent Logarithm Statement for Each Form",
          description:
          "• By definition, if \$a^x = N\$, then \$\\log_a N = x\$ (the logarithm is simply the power/index to which the base is raised).",
          mathLinesLaTeX: [tableLaTeX],
        ),
      ],
      canvasData: IndicesAndLogsCanvasData(
        headerLaTeX: "\\text{Index \\& Logarithm Representations of } \\mathbf{$n}",
        subHeaderLaTeX: "a^x = N \\iff \\log_a N = x",
        card1Title: "Number (N)",
        card1LaTeX: "$n",
        card2Title: "Exact Forms Found",
        card2LaTeX: "${forms.isEmpty ? 1 : forms.length}",
        card3Title: "Smallest Prime Base",
        card3LaTeX: forms.isEmpty
            ? "${n}^1"
            : "\\mathbf{${forms.last.base}^{${forms.last.exp}}}",
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX: forms.isEmpty
            ? "$n = ${n}^1 \\iff \\log_{$n} $n = 1"
            : "$n = ${forms.map((f) => '${f.base}^{${f.exp}}').join(' = ')}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: CONVERT BETWEEN INDEX FORM & LOGARITHM FORM (a^x = N <-> log_a N = x)
  // ===========================================================================
  static IndicesAndLogsResult _solveConvertIndexLog(
      String in1,
      String in2,
      String in3,
      bool isLogToIndex,
      ) {
    final String s1 = in1.trim();
    final String s2 = in2.trim();
    final String s3 = in3.trim();

    if (s1.isEmpty || s2.isEmpty || s3.isEmpty) {
      throw const FormatException(
        'Please fill in all three fields (Base, Index/Logarithm, and Number).',
      );
    }

    // If Index -> Log: in1 = Base (a), in2 = Index (x), in3 = Number (N)
    // If Log -> Index: in1 = Base (a), in2 = Number (N), in3 = Logarithm (x)
    final String baseRaw = s1;
    final String indexRaw = isLogToIndex ? s3 : s2;
    final String numberRaw = isLogToIndex ? s2 : s3;

    final String aLaTeX = _formatTokenLaTeX(baseRaw);
    final String xLaTeX = _formatTokenLaTeX(indexRaw);
    final String nLaTeX = _formatTokenLaTeX(numberRaw);

    final String indexFormLaTeX =
    (baseRaw.contains('/') || baseRaw.contains('.'))
        ? "\\left($aLaTeX\\right)^{$xLaTeX} = $nLaTeX"
        : "${aLaTeX}^{$xLaTeX} = $nLaTeX";
    final String logFormLaTeX = numberRaw.contains('/')
        ? "\\log_{$aLaTeX}\\left($nLaTeX\\right) = $xLaTeX"
        : "\\log_{$aLaTeX} $nLaTeX = $xLaTeX";

    final String mappingTable =
        "\\begin{array}{|l|c|c|} \\hline "
        "\\textbf{Role} & \\textbf{Symbol} & \\textbf{Value in This Problem} \\\\ \\hline "
        "\\text{Base} & a & \\mathbf{$aLaTeX} \\\\ \\hline "
        "\\text{Index / Logarithm (Power)} & x & \\mathbf{$xLaTeX} \\\\ \\hline "
        "\\text{Ordinary Number} & N & \\mathbf{$nLaTeX} \\\\ \\hline "
        "\\end{array}";

    return IndicesAndLogsResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Given": isLogToIndex ? logFormLaTeX : indexFormLaTeX,
        isLogToIndex ? "Index Notation" : "Logarithm Form":
        "\\mathbf{${isLogToIndex ? indexFormLaTeX : logFormLaTeX}}",
      },
      workingsLaTeX: [
        "\\textbf{Fundamental Equivalence Rule:}",
        "a^x = N \\iff \\log_a N = x",
        "",
        "\\textbf{Step 1: Identify Base ($aLaTeX), Power/Logarithm ($xLaTeX) \\& Number ($nLaTeX)}",
        mappingTable,
        "",
        "\\textbf{Step 2: Rewrite in ${isLogToIndex ? 'Index' : 'Logarithm'} Form}",
        isLogToIndex
            ? "$logFormLaTeX \\implies \\mathbf{$indexFormLaTeX}"
            : "$indexFormLaTeX \\implies \\mathbf{$logFormLaTeX}",
      ],
      steps: [
        IndicesAndLogsStep(
          title: "Step 1: Recall the Definition Linking Indices and Logarithms",
          description:
          "• The logarithm of a number \$N\$ to base \$a\$ is the power \$x\$ to which the base \$a\$ must be raised to obtain \$N\$: \$a^x = N \\iff \\log_a N = x\$.",
          mathLinesLaTeX: ["a^x = N \\iff \\log_a N = x"],
        ),
        IndicesAndLogsStep(
          title: "Step 2: Map Each Component into Its Exact Position",
          description:
          "• Base \$a = $aLaTeX\$, Power / Logarithm \$x = $xLaTeX\$, and Ordinary Number \$N = $nLaTeX\$.\n"
              "• Notice that the base \$a\$ stays the base in both forms!",
          mathLinesLaTeX: [mappingTable],
        ),
        IndicesAndLogsStep(
          title: "Step 3: Write the Final ${isLogToIndex ? 'Index' : 'Logarithm'} Statement",
          description: isLogToIndex
              ? "• Raise the base \$$aLaTeX\$ to the power \$$xLaTeX\$ and set it equal to \$$nLaTeX\$: \$$indexFormLaTeX\$."
              : "• Write \"log to base \$$aLaTeX\$ of \$$nLaTeX\$ equals \$$xLaTeX\$\": \$$logFormLaTeX\$.",
          mathLinesLaTeX: [
            "\\therefore \\; \\mathbf{${isLogToIndex ? indexFormLaTeX : logFormLaTeX}}",
          ],
        ),
      ],
      canvasData: IndicesAndLogsCanvasData(
        headerLaTeX: isLogToIndex
            ? "\\text{Logarithm Form } \\longrightarrow \\text{ Index Form}"
            : "\\text{Index Form } \\longrightarrow \\text{ Logarithm Form}",
        subHeaderLaTeX: "$indexFormLaTeX \\iff $logFormLaTeX",
        card1Title: "Base (a)",
        card1LaTeX: aLaTeX,
        card2Title: "Power / Log (x)",
        card2LaTeX: xLaTeX,
        card3Title: "Number (N)",
        card3LaTeX: nLaTeX,
        mainBoxLaTeX: mappingTable,
        bottomSummaryLaTeX:
        "\\therefore \\; \\mathbf{${isLogToIndex ? indexFormLaTeX : logFormLaTeX}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 2: EVALUATE / SIMPLIFY log_a N WITHOUT TABLES (ZERO SKIPPED STEPS)
  // ===========================================================================
  static IndicesAndLogsResult _solveEvaluateLog(
      String baseRaw, String numRaw) {
    final String bClean = baseRaw.trim();
    final String nClean = numRaw.trim();
    if (bClean.isEmpty || nClean.isEmpty) {
      throw const FormatException(
        'Please enter both the Base (a) and the Number (N) (e.g. Base = 0.5, Number = 32).',
      );
    }

    final _LogRat a = _LogRat.parse(bClean);
    final _LogRat n = _LogRat.parse(nClean);

    if (a.num <= 0 || a.isOne) {
      throw const FormatException(
        'The logarithm base must be a positive number not equal to 1 (a > 0, a ≠ 1).',
      );
    }
    if (n.num <= 0) {
      throw const FormatException(
        'The logarithm of zero or a negative number is undefined in real numbers (N > 0).',
      );
    }

    final String aDisp = _formatTokenLaTeX(bClean);
    final String nDisp = _formatTokenLaTeX(nClean);
    final String givenLogLaTeX = nClean.contains('/')
        ? "\\log_{$aDisp}\\left($nDisp\\right)"
        : "\\log_{$aDisp} $nDisp";

    final int? commonP = _findCommonBase(a, n);
    if (commonP == null) {
      // Fall back to exact decimal value using change of base
      final double decVal = math.log(n.toDouble) / math.log(a.toDouble);
      final String decStr = _cleanDouble(decVal, maxDec: 4);
      final String box =
          "\\begin{array}{|l|c|} \\hline \\textbf{Expression} & $givenLogLaTeX \\\\ \\hline \\textbf{Decimal Evaluation} & \\frac{\\log_{10} $nDisp}{\\log_{10} $aDisp} \\approx \\mathbf{$decStr} \\\\ \\hline \\end{array}";
      return IndicesAndLogsResult(
        mode: 2,
        finalAnswersLaTeX: {
          "Expression": givenLogLaTeX,
          "Value": "\\mathbf{\\approx $decStr}",
        },
        workingsLaTeX: [
          "\\textbf{Problem: Evaluate } $givenLogLaTeX",
          "\\text{Since } $aDisp \\text{ and } $nDisp \\text{ do not share an exact integer prime base, use the change-of-base formula:}",
          "$givenLogLaTeX = \\frac{\\log_{10} $nDisp}{\\log_{10} $aDisp} \\approx \\mathbf{$decStr}",
        ],
        steps: [
          IndicesAndLogsStep(
            title: "Step 1: Apply the Change-of-Base Formula",
            description:
            "• Because \$$aDisp\$ and \$$nDisp\$ cannot be written as exact integer powers of a single prime base, compute \$\\frac{\\log_{10} $nDisp}{\\log_{10} $aDisp} \\approx $decStr\$.",
            mathLinesLaTeX: [box],
          ),
        ],
        canvasData: IndicesAndLogsCanvasData(
          headerLaTeX: "\\text{Evaluate Logarithm: } $givenLogLaTeX",
          subHeaderLaTeX: "$givenLogLaTeX \\approx \\mathbf{$decStr}",
          card1Title: "Base (a)",
          card1LaTeX: aDisp,
          card2Title: "Number (N)",
          card2LaTeX: nDisp,
          card3Title: "Value",
          card3LaTeX: "\\approx $decStr",
          mainBoxLaTeX: box,
          bottomSummaryLaTeX: "\\therefore \\; $givenLogLaTeX \\approx \\mathbf{$decStr}",
        ),
      );
    }

    // Exact common prime base P found!
    final int mPow = _logBaseInt(a, commonP)!; // a = P^mPow
    final int kPow = _logBaseInt(n, commonP)!; // N = P^kPow
    final _LogRat ansRat = _LogRat.from(kPow, mPow);
    final String ansExactLaTeX = ansRat.toLaTeX();
    final String ansMixedLaTeX = ansRat.toMixedLaTeX();
    final String ansDecStr = _cleanDouble(ansRat.toDouble, maxDec: 4);

    final List<String> prepLines = [];
    final List<String> prepPlain = [];
    if (bClean.contains('.')) {
      prepLines.add(
        "\\bullet \\text{ Convert decimal base to fraction: } $bClean = ${a.toLaTeX()} = \\mathbf{${commonP}^{$mPow}}",
      );
      prepPlain.add("• Convert decimal base \$$bClean = ${a.toLaTeX()} = ${commonP}^{$mPow}\$.");
    } else if (!a.isInt || a.num != commonP) {
      prepLines.add(
        "\\bullet \\text{ Rewrite base in terms of } $commonP: \\; ${a.toLaTeX()} = \\mathbf{${commonP}^{$mPow}}",
      );
      prepPlain.add("• Rewrite base \$${a.toLaTeX()} = ${commonP}^{$mPow}\$.");
    }

    if (nClean.contains('.')) {
      prepLines.add(
        "\\bullet \\text{ Convert decimal number to fraction: } $nClean = ${n.toLaTeX()} = \\mathbf{${commonP}^{$kPow}}",
      );
      prepPlain.add("• Convert decimal number \$$nClean = ${n.toLaTeX()} = ${commonP}^{$kPow}\$.");
    } else {
      prepLines.add(
        "\\bullet \\text{ Rewrite number in terms of } $commonP: \\; ${n.toLaTeX()} = \\mathbf{${commonP}^{$kPow}}",
      );
      prepPlain.add("• Rewrite number \$${n.toLaTeX()} = ${commonP}^{$kPow}\$.");
    }

    final String lhsBaseExpr = (bClean.contains('.') || bClean.contains('/'))
        ? "\\left($aDisp\\right)^y"
        : "${aDisp}^y";

    final List<String> solveLines = [
      "\\text{Let } $givenLogLaTeX = y",
      "\\text{Convert to index form: } $lhsBaseExpr = $nDisp",
      "\\left(${commonP}^{$mPow}\\right)^y = ${commonP}^{$kPow}",
      "${commonP}^{${mPow == 1 ? '' : (mPow == -1 ? '-' : '$mPow')}y} = ${commonP}^{$kPow}",
      "\\text{Since the bases are equal (both Base $commonP), equate the powers:}",
      "${mPow == 1 ? '' : (mPow == -1 ? '-' : '$mPow')}y = $kPow",
      if (mPow != 1)
        "y = \\frac{$kPow}{$mPow} = \\mathbf{$ansExactLaTeX}${ansMixedLaTeX != ansExactLaTeX ? ' = \\mathbf{$ansMixedLaTeX}' : ''}",
      "\\therefore \\; $givenLogLaTeX = \\mathbf{$ansMixedLaTeX}${!ansRat.isInt ? ' \\; ($ansDecStr)' : ''}",
    ];

    final String summaryBox =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Let } $givenLogLaTeX = y & $lhsBaseExpr = $nDisp \\\\ \\hline "
        "\\textbf{Common Prime Base ($commonP)} & (${commonP}^{$mPow})^y = ${commonP}^{$kPow} \\\\ \\hline "
        "\\textbf{Equate Powers} & ${mPow}y = $kPow \\\\ \\hline "
        "\\textbf{Exact Value} & \\mathbf{y = $ansMixedLaTeX} \\\\ \\hline "
        "\\end{array}";

    return IndicesAndLogsResult(
      mode: 2,
      finalAnswersLaTeX: {
        "Expression": givenLogLaTeX,
        "Common Base": "P = $commonP",
        "Final Answer":
        "\\mathbf{$ansMixedLaTeX}${!ansRat.isInt ? ' \\; ($ansDecStr)' : ''}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Evaluate } $givenLogLaTeX \\textbf{ Without Using Tables}",
        "",
        "\\textbf{Step 1: Let the Unknown Logarithm Equal } y \\textbf{ \\& Convert to Index Form}",
        "\\text{Let } $givenLogLaTeX = y \\implies $lhsBaseExpr = $nDisp",
        "",
        "\\textbf{Step 2: Express Both Sides as Powers of the Common Base } ($commonP)",
        ...prepLines,
        "",
        "\\textbf{Step 3: Apply Product Law, Equate Indices \\& Solve for } y",
        ...solveLines.skip(2),
      ],
      steps: [
        IndicesAndLogsStep(
          title: "Step 1: Introduce an Unknown (\$y\$) & Rewrite in Index Form",
          description:
          "• Set \$$givenLogLaTeX = y\$ and rewrite it in index notation using \$\\log_a N = y \\iff a^y = N\$: \$$lhsBaseExpr = $nDisp\$.",
          mathLinesLaTeX: ["$givenLogLaTeX = y \\implies $lhsBaseExpr = $nDisp"],
        ),
        IndicesAndLogsStep(
          title: "Step 2: Convert Any Decimals/Fractions & Match Common Base ($commonP)",
          description: prepPlain.join('\n'),
          mathLinesLaTeX: prepLines,
        ),
        IndicesAndLogsStep(
          title: "Step 3: Equate Exponents & Solve for \$y\$",
          description:
          "• By the product law of indices, \$(${commonP}^{$mPow})^y = ${commonP}^{${mPow}y}\$.\n"
              "• Since both sides now have Base $commonP, equate the exponents: \$${mPow}y = $kPow \\implies y = $ansMixedLaTeX\$.",
          mathLinesLaTeX: [...solveLines.skip(3), summaryBox],
        ),
      ],
      canvasData: IndicesAndLogsCanvasData(
        headerLaTeX: "\\text{Evaluate Logarithm Without Tables: } $givenLogLaTeX",
        subHeaderLaTeX:
        "$lhsBaseExpr = $nDisp \\implies (${commonP}^{$mPow})^y = ${commonP}^{$kPow} \\implies y = \\mathbf{$ansMixedLaTeX}",
        card1Title: "Common Base",
        card1LaTeX: "P = $commonP",
        card2Title: "Index Equation",
        card2LaTeX: "${mPow}y = $kPow",
        card3Title: "Exact Value",
        card3LaTeX: "\\mathbf{$ansMixedLaTeX}",
        mainBoxLaTeX: summaryBox,
        bottomSummaryLaTeX:
        "\\therefore \\; $givenLogLaTeX = \\mathbf{$ansMixedLaTeX}",
      ),
    );
  }

  // ===========================================================================
  // MODE 3: SOLVE SIMPLE UNKNOWN IN LOG EQUATION: log_base(number) = rhs
  // ===========================================================================
  static IndicesAndLogsResult _solveSimpleLogEquation(
      String baseRaw,
      String numRaw,
      String rhsRaw,
      ) {
    final String bStr = baseRaw.trim();
    final String nStr = numRaw.trim();
    final String rStr = rhsRaw.trim();

    if (bStr.isEmpty || nStr.isEmpty || rStr.isEmpty) {
      throw const FormatException(
        'Please fill in Base, Number, and RHS (put the unknown letter x or y in one of the three fields).',
      );
    }

    final bool baseHasVar = RegExp(r'[a-zA-Z]').hasMatch(bStr);
    final bool numHasVar = RegExp(r'[a-zA-Z]').hasMatch(nStr);
    final bool rhsHasVar = RegExp(r'[a-zA-Z]').hasMatch(rStr);

    final int varCount =
        (baseHasVar ? 1 : 0) + (numHasVar ? 1 : 0) + (rhsHasVar ? 1 : 0);
    if (varCount != 1) {
      throw const FormatException(
        'Place the unknown variable (e.g. x, y, or p) in exactly ONE of the three fields.',
      );
    }

    // CASE A: Unknown is the Number (e.g. log_9 y = 1/2, log_10 x = -1)
    if (numHasVar) {
      final String v = RegExp(r'[a-zA-Z]').firstMatch(nStr)!.group(0)!.toLowerCase();
      final _LogRat a = _LogRat.parse(bStr);
      final _LogRat exp = _LogRat.parse(rStr);
      if (a.num <= 0 || a.isOne) {
        throw const FormatException('Base must be positive and not equal to 1.');
      }

      final String eqLaTeX = "\\log_{${a.toLaTeX()}} $v = ${exp.toLaTeX()}";
      final String idxFormLaTeX = "$v = \\left(${a.toLaTeX()}\\right)^{${exp.toLaTeX()}}";

      // Evaluate a ^ exp exactly if possible
      _LogRat workBase = a;
      int p = exp.num;
      final int q = exp.den;
      if (p < 0) {
        workBase = _LogRat.from(a.den, a.num);
        p = p.abs();
      }
      final int? rN = _exactIntRoot(workBase.num, q);
      final int? rD = _exactIntRoot(workBase.den, q);

      String ansLaTeX;
      String decStr;
      if (rN != null && rD != null) {
        final _LogRat exact = _LogRat.from(
          math.pow(rN, p).toInt(),
          math.pow(rD, p).toInt(),
        );
        ansLaTeX = exact.toLaTeX();
        decStr = _cleanDouble(exact.toDouble);
      } else {
        decStr = _cleanDouble(math.pow(workBase.toDouble, p / q).toDouble());
        ansLaTeX = decStr;
      }

      final String box =
          "\\begin{array}{|l|c|} \\hline "
          "\\textbf{Logarithm Equation} & $eqLaTeX \\\\ \\hline "
          "\\textbf{Index Form} & $idxFormLaTeX \\\\ \\hline "
          "\\textbf{Evaluated Solution} & \\mathbf{$v = $ansLaTeX}${decStr != ansLaTeX ? ' \\; ($decStr)' : ''} \\\\ \\hline "
          "\\end{array}";

      return IndicesAndLogsResult(
        mode: 3,
        finalAnswersLaTeX: {
          "Equation": eqLaTeX,
          "Index Form": idxFormLaTeX,
          "Solution": "\\mathbf{$v = $ansLaTeX}${decStr != ansLaTeX ? ' \\; ($decStr)' : ''}",
        },
        workingsLaTeX: [
          "\\textbf{Problem: Find the value of } $v \\textbf{ in } $eqLaTeX",
          "",
          "\\textbf{Step 1: Convert from Logarithm Form to Index Form } (\\log_a N = x \\iff a^x = N)",
          "$eqLaTeX \\implies $idxFormLaTeX",
          "",
          "\\textbf{Step 2: Evaluate the Power Using Laws of Indices}",
          if (exp.isNeg)
            "$v = \\frac{1}{\\left(${a.toLaTeX()}\\right)^{${exp.num.abs()}/${exp.den}}} = \\mathbf{$ansLaTeX}"
          else if (q > 1)
            "$v = \\left(\\sqrt${q == 2 ? '' : '[$q]'}{${workBase.toLaTeX()}}\\right)^{$p} = \\mathbf{$ansLaTeX}"
          else
            "$v = \\mathbf{$ansLaTeX}",
          "\\therefore \\; \\mathbf{$v = $ansLaTeX}${decStr != ansLaTeX ? ' \\; ($decStr)' : ''}",
        ],
        steps: [
          IndicesAndLogsStep(
            title: "Step 1: Convert \$$eqLaTeX\$ to Index Form",
            description:
            "• Using \$\\log_a N = x \\iff N = a^x\$, rewrite the equation as \$$idxFormLaTeX\$.",
            mathLinesLaTeX: [idxFormLaTeX],
          ),
          IndicesAndLogsStep(
            title: "Step 2: Simplify the Index Expression to Find \$$v\$",
            description:
            "• Evaluate the power (applying fractional or negative index laws) to obtain \$$v = $ansLaTeX\$.",
            mathLinesLaTeX: [box],
          ),
        ],
        canvasData: IndicesAndLogsCanvasData(
          headerLaTeX: "\\text{Solve Logarithm Equation: } $eqLaTeX",
          subHeaderLaTeX: "$idxFormLaTeX \\implies \\mathbf{$v = $ansLaTeX}",
          card1Title: "Unknown Role",
          card1LaTeX: "\\text{Number } ($v)",
          card2Title: "Index Form",
          card2LaTeX: idxFormLaTeX,
          card3Title: "Solution",
          card3LaTeX: "\\mathbf{$v = $ansLaTeX}",
          mainBoxLaTeX: box,
          bottomSummaryLaTeX: "\\therefore \\; \\mathbf{$v = $ansLaTeX}",
        ),
      );
    }

    // CASE B: Unknown is the Base (e.g. log_x 9 = 2, log_y 100 = 2)
    if (baseHasVar) {
      final String v = RegExp(r'[a-zA-Z]').firstMatch(bStr)!.group(0)!.toLowerCase();
      final _LogRat n = _LogRat.parse(nStr);
      final _LogRat exp = _LogRat.parse(rStr);
      if (n.num <= 0 || exp.num == 0) {
        throw const FormatException('Number must be positive and RHS non-zero.');
      }

      final String eqLaTeX = "\\log_{$v} ${n.toLaTeX()} = ${exp.toLaTeX()}";
      final String idxFormLaTeX = "${v}^{${exp.toLaTeX()}} = ${n.toLaTeX()}";
      final _LogRat recip = _LogRat.from(exp.den, exp.num);

      _LogRat workN = n;
      int p = recip.num;
      final int q = recip.den;
      if (p < 0) {
        workN = _LogRat.from(n.den, n.num);
        p = p.abs();
      }
      final int? rN = _exactIntRoot(workN.num, q);
      final int? rD = _exactIntRoot(workN.den, q);
      String ansLaTeX;
      if (rN != null && rD != null) {
        ansLaTeX = _LogRat.from(
          math.pow(rN, p).toInt(),
          math.pow(rD, p).toInt(),
        ).toLaTeX();
      } else {
        ansLaTeX = _cleanDouble(math.pow(workN.toDouble, p / q).toDouble());
      }

      final String box =
          "\\begin{array}{|l|c|} \\hline "
          "\\textbf{Logarithm Equation} & $eqLaTeX \\\\ \\hline "
          "\\textbf{Index Form} & $idxFormLaTeX \\\\ \\hline "
          "\\textbf{Positive Base Rule} & $v > 0, \\; $v \\ne 1 \\implies \\mathbf{$v = $ansLaTeX} \\\\ \\hline "
          "\\end{array}";

      return IndicesAndLogsResult(
        mode: 3,
        finalAnswersLaTeX: {
          "Equation": eqLaTeX,
          "Index Form": idxFormLaTeX,
          "Valid Base": "\\mathbf{$v = $ansLaTeX}",
        },
        workingsLaTeX: [
          "\\textbf{Problem: Find the unknown base } $v \\textbf{ in } $eqLaTeX",
          "",
          "\\textbf{Step 1: Convert to Index Form}",
          "$eqLaTeX \\implies $idxFormLaTeX",
          "",
          "\\textbf{Step 2: Raise Both Sides to the Reciprocal Power } \\left(${recip.toLaTeX()}\\right)",
          "$v = \\left(${n.toLaTeX()}\\right)^{${recip.toLaTeX()}} = \\mathbf{$ansLaTeX}",
          "\\text{Note: A logarithm base must be positive } ($v > 0, \\; $v \\ne 1), \\text{ so we take only the positive root } \\mathbf{$v = $ansLaTeX}.",
        ],
        steps: [
          IndicesAndLogsStep(
            title: "Step 1: Rewrite \$$eqLaTeX\$ in Index Form",
            description:
            "• Converting to index notation gives \$$idxFormLaTeX\$.",
            mathLinesLaTeX: [idxFormLaTeX],
          ),
          IndicesAndLogsStep(
            title: "Step 2: Solve for \$$v\$ & Keep the Positive Base",
            description:
            "• Take the reciprocal power \$${recip.toLaTeX()}\$ of both sides to get \$$v = $ansLaTeX\$ (rejecting any negative root because a logarithm base must be strictly positive).",
            mathLinesLaTeX: [box],
          ),
        ],
        canvasData: IndicesAndLogsCanvasData(
          headerLaTeX: "\\text{Solve for Unknown Base: } $eqLaTeX",
          subHeaderLaTeX: "$idxFormLaTeX \\implies \\mathbf{$v = $ansLaTeX}",
          card1Title: "Unknown Role",
          card1LaTeX: "\\text{Base } ($v)",
          card2Title: "Index Form",
          card2LaTeX: idxFormLaTeX,
          card3Title: "Valid Base",
          card3LaTeX: "\\mathbf{$v = $ansLaTeX}",
          mainBoxLaTeX: box,
          bottomSummaryLaTeX: "\\therefore \\; \\mathbf{$v = $ansLaTeX}",
        ),
      );
    }

    // CASE C: Unknown is on the RHS (e.g. log_4 64 = x, log_8 0.0625 = p, log_4 8 = x - 1)
    final IndicesAndLogsResult evalRes = _solveEvaluateLog(bStr, nStr);
    if (!evalRes.valid) return evalRes;

    final String v = RegExp(r'[a-zA-Z]').firstMatch(rStr)!.group(0)!.toLowerCase();
    final _LogRat a = _LogRat.parse(bStr);
    final _LogRat n = _LogRat.parse(nStr);
    final int? commonP = _findCommonBase(a, n);

    final _LogRat logVal = commonP != null
        ? _LogRat.from(_logBaseInt(n, commonP)!, _logBaseInt(a, commonP)!)
        : _LogRat.parse(_cleanDouble(math.log(n.toDouble) / math.log(a.toDouble), maxDec: 4));

    // Parse linear RHS: coeff*v + offset = logVal
    final String cleanRhs = rStr.replaceAll('−', '-').replaceAll(' ', '');
    final RegExp linReg = RegExp(
      r'^([+-]?\d*)' + v + r'([+-]\d+)?$',
      caseSensitive: false,
    );
    final Match? lm = linReg.firstMatch(cleanRhs);
    if (lm == null) {
      throw const FormatException(
        'For RHS with an unknown, use linear form like "x", "p", "x - 1", or "2x + 1".',
      );
    }

    final String cStr = lm.group(1) ?? '';
    final int coeff = cStr.isEmpty || cStr == '+'
        ? 1
        : (cStr == '-' ? -1 : int.parse(cStr));
    final int offset = lm.group(2) != null ? int.parse(lm.group(2)!) : 0;

    final _LogRat moved = logVal - _LogRat(offset, 1);
    final _LogRat sol = moved / _LogRat(coeff, 1);
    final String solLaTeX = sol.toMixedLaTeX();
    final String solDec = _cleanDouble(sol.toDouble);

    final String eqLaTeX =
        "\\log_{${_formatTokenLaTeX(bStr)}} ${_formatTokenLaTeX(nStr)} = $rStr";

    final String box =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Logarithm Equation} & $eqLaTeX \\\\ \\hline "
        "\\textbf{Evaluated LHS} & ${logVal.toLaTeX()} = $rStr \\\\ \\hline "
        "\\textbf{Solved Value} & \\mathbf{$v = $solLaTeX}${!sol.isInt ? ' \\; ($solDec)' : ''} \\\\ \\hline "
        "\\end{array}";

    return IndicesAndLogsResult(
      mode: 3,
      finalAnswersLaTeX: {
        "Equation": eqLaTeX,
        "Evaluated Log": logVal.toLaTeX(),
        "Solution": "\\mathbf{$v = $solLaTeX}${!sol.isInt ? ' \\; ($solDec)' : ''}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Solve } $eqLaTeX",
        "",
        "\\textbf{Step 1: Evaluate the Logarithm on the Left-Hand Side}",
        "\\log_{${_formatTokenLaTeX(bStr)}} ${_formatTokenLaTeX(nStr)} = \\mathbf{${logVal.toLaTeX()}}",
        "",
        "\\textbf{Step 2: Equate to the Right-Hand Side \\& Solve for } $v",
        "$rStr = ${logVal.toLaTeX()}",
        if (offset != 0)
          "${coeff == 1 ? '' : '$coeff'}$v = ${logVal.toLaTeX()} ${offset > 0 ? '- $offset' : '+ ${offset.abs()}'} = ${moved.toLaTeX()}",
        if (coeff != 1) "$v = \\frac{${moved.toLaTeX()}}{$coeff}",
        "\\therefore \\; \\mathbf{$v = $solLaTeX}${!sol.isInt ? ' \\; ($solDec)' : ''}",
      ],
      steps: [
        IndicesAndLogsStep(
          title: "Step 1: Evaluate the Logarithm on the Left-Hand Side",
          description:
          "• Using common-base powers, \$\\log_{${_formatTokenLaTeX(bStr)}} ${_formatTokenLaTeX(nStr)} = ${logVal.toLaTeX()}\$.",
          mathLinesLaTeX: evalRes.workingsLaTeX.take(7).toList(),
        ),
        IndicesAndLogsStep(
          title: "Step 2: Solve the Resulting Linear Equation for \$$v\$",
          description:
          "• Set \$$rStr = ${logVal.toLaTeX()}\$ and isolate \$$v\$ to obtain \$$v = $solLaTeX\$.",
          mathLinesLaTeX: [box],
        ),
      ],
      canvasData: IndicesAndLogsCanvasData(
        headerLaTeX: "\\text{Solve Logarithm Equation: } $eqLaTeX",
        subHeaderLaTeX: "$rStr = ${logVal.toLaTeX()} \\implies \\mathbf{$v = $solLaTeX}",
        card1Title: "Evaluated LHS",
        card1LaTeX: logVal.toLaTeX(),
        card2Title: "Linear Eq",
        card2LaTeX: "$rStr = ${logVal.toLaTeX()}",
        card3Title: "Solution",
        card3LaTeX: "\\mathbf{$v = $solLaTeX}",
        mainBoxLaTeX: box,
        bottomSummaryLaTeX: "\\therefore \\; \\mathbf{$v = $solLaTeX}",
      ),
    );
  }
}