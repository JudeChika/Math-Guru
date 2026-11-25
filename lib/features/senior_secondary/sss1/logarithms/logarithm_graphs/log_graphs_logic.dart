import 'dart:math' as math;
import 'log_graphs_models.dart';

class LogGraphsLogic {
  // Standard reference table points for y = 10^x (0 <= x <= 1)
  static const List<({double x, double y1dp})> referencePoints = [
    (x: 0.0, y1dp: 1.0),
    (x: 0.1, y1dp: 1.3),
    (x: 0.2, y1dp: 1.6),
    (x: 0.3, y1dp: 2.0),
    (x: 0.4, y1dp: 2.5),
    (x: 0.5, y1dp: 3.2),
    (x: 0.6, y1dp: 4.0),
    (x: 0.7, y1dp: 5.0),
    (x: 0.8, y1dp: 6.3),
    (x: 0.9, y1dp: 7.9),
    (x: 1.0, y1dp: 10.0),
  ];

  // ===========================================================================
  // CURATED PRACTICE & EXAM PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<LogGraphPreset> examPresets = [
    LogGraphPreset(
      chipLabel: "Find log₁₀ 2 from Graph",
      mode: 0,
      valueInput: "2",
    ),
    LogGraphPreset(
      chipLabel: "Find log₁₀ 4 from Graph",
      mode: 0,
      valueInput: "4",
    ),
    LogGraphPreset(
      chipLabel: "Find log₁₀ 5 from Graph",
      mode: 0,
      valueInput: "5",
    ),
    LogGraphPreset(
      chipLabel: "Find log₁₀ 8 from Graph",
      mode: 0,
      valueInput: "8",
    ),
    LogGraphPreset(
      chipLabel: "Find log₁₀ 9 from Graph",
      mode: 0,
      valueInput: "9",
    ),
    LogGraphPreset(
      chipLabel: "Find Antilog (10^0.3) from Graph",
      mode: 1,
      valueInput: "0.3",
    ),
    LogGraphPreset(
      chipLabel: "Find Antilog (10^0.5) from Graph",
      mode: 1,
      valueInput: "0.5",
    ),
    LogGraphPreset(
      chipLabel: "Find Antilog (10^0.6) from Graph",
      mode: 1,
      valueInput: "0.6",
    ),
    LogGraphPreset(
      chipLabel: "Find Antilog (10^0.8) from Graph",
      mode: 1,
      valueInput: "0.8",
    ),
    LogGraphPreset(
      chipLabel: "Find Antilog (10^0.9) from Graph",
      mode: 1,
      valueInput: "0.9",
    ),
  ];

  static String _cleanDouble(double v, {int maxDec = 4}) {
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static String get _referenceTableLaTeX {
    final String xCells =
    referencePoints.map((p) => _cleanDouble(p.x, maxDec: 1)).join(' & ');
    final String yCells =
    referencePoints.map((p) => _cleanDouble(p.y1dp, maxDec: 1)).join(' & ');
    return "\\begin{array}{|c|c|c|c|c|c|c|c|c|c|c|c|} \\hline "
        "\\mathbf{x} & $xCells \\\\ \\hline "
        "\\mathbf{10^x} & $yCells \\\\ \\hline "
        "\\end{array}";
  }

  // ===========================================================================
  // MASTER SOLVER
  // ===========================================================================
  static LogGraphResult solve({
    required int mode,
    required String valueStr,
  }) {
    try {
      final double? val = double.tryParse(valueStr.trim());
      if (val == null) {
        throw const FormatException('Please enter a valid decimal number.');
      }

      if (mode == 0) {
        // Find log10(y) for y in [1, 10]
        if (val < 1.0 || val > 10.0) {
          throw const FormatException(
            'For the standard graph of y = 10^x (0 ≤ x ≤ 1), please enter a y-value between 1 and 10 (e.g. 2, 4, 5, 8, or 9).',
          );
        }

        final double exactX = math.log(val) / math.ln10;
        final String yClean = _cleanDouble(val, maxDec: 2);
        final String x1dp = exactX.toStringAsFixed(1);
        final String x2dp = exactX.toStringAsFixed(2);
        final String x4dp = exactX.toStringAsFixed(4);

        return LogGraphResult(
          mode: 0,
          finalAnswersLaTeX: {
            "Graph Reading (1 d.p.)": "\\log_{10} $yClean \\approx \\mathbf{$x1dp}",
            "To 2 d.p.": "\\mathbf{$x2dp}",
            "Exact (4-Figure)": "\\mathbf{$x4dp}",
          },
          workingsLaTeX: [
            "\\textbf{Problem: Use the Graph of } y = 10^x \\; (0 \\le x \\le 1) \\textbf{ to Find } \\log_{10} $yClean",
            "",
            "\\textbf{Step 1: Table of Values for Plotting } y = 10^x",
            _referenceTableLaTeX,
            "",
            "\\textbf{Step 2: Recall the Relationship } y = 10^x \\iff x = \\log_{10} y",
            "\\text{We want the value of } x \\text{ on the horizontal axis where } 10^x = $yClean.",
            "",
            "\\textbf{Step 3: Read Horizontally from } y = $yClean \\textbf{ to the Curve, Then Vertically Down to } x",
            "\\bullet \\text{ Graph reading (1 d.p.): } \\log_{10} $yClean \\approx \\mathbf{$x1dp}",
            "\\bullet \\text{ Graph reading (2 d.p.): } \\log_{10} $yClean \\approx \\mathbf{$x2dp}",
            "\\bullet \\text{ Exact 4-figure check: } \\log_{10} $yClean = \\mathbf{$x4dp} \\quad (10^{$x4dp} = $yClean)",
          ],
          steps: [
            LogGraphStep(
              title: "Step 1: Plot the Curve \$y = 10^x\$ for \$0 \\le x \\le 1\$",
              description:
              "• Plot all 11 coordinate pairs from \$(0, 1.0)\$ to \$(1.0, 10.0)\$ and join them with a smooth exponential curve.",
              mathLinesLaTeX: [_referenceTableLaTeX],
            ),
            LogGraphStep(
              title: "Step 2: Locate \$y = $yClean\$ on the Vertical (\$y\$) Axis",
              description:
              "• Because \$y = 10^x \\iff x = \\log_{10} y\$, start at \$y = $yClean\$ on the vertical axis.\n"
                  "• Draw a horizontal dashed line across until it touches the red curve \$y = 10^x\$.",
              mathLinesLaTeX: [
                "y = $yClean \\implies 10^x = $yClean \\iff x = \\log_{10} $yClean",
              ],
            ),
            LogGraphStep(
              title: "Step 3: Drop Straight Down to the Horizontal (\$x\$) Axis",
              description:
              "• From the point of intersection on the curve, drop a vertical dashed line straight down to the \$x\$-axis.\n"
                  "• Reading off the horizontal scale gives \$\\log_{10} $yClean \\approx $x1dp\$ (1 d.p.), \$\\approx $x2dp\$ (2 d.p.), and exact 4-figure value \$$x4dp\$.",
              mathLinesLaTeX: [
                "\\therefore \\; \\log_{10} $yClean \\approx \\mathbf{$x1dp} \\; (1\\text{ d.p.}) = \\mathbf{$x2dp} \\; (2\\text{ d.p.})",
              ],
            ),
          ],
          canvasData: LogGraphCanvasData(
            mode: 0,
            targetX: exactX,
            targetY: val,
            headerLaTeX:
            "\\text{Graph of } y = 10^x \\; (0 \\le x \\le 1): \\; \\text{Find } \\log_{10} $yClean",
            subHeaderLaTeX:
            "\\text{Trace } y = $yClean \\longrightarrow \\text{Curve} \\longrightarrow x \\approx \\mathbf{$x1dp} \\; ($x2dp)",
            card1Title: "Input (y-axis)",
            card1LaTeX: "y = $yClean",
            card2Title: "Graph Reading",
            card2LaTeX: "\\mathbf{$x1dp} \\; (1\\text{ d.p.})",
            card3Title: "2 d.p. / Exact",
            card3LaTeX: "$x2dp \\; ($x4dp)",
            bottomSummaryLaTeX:
            "\\therefore \\; \\log_{10} $yClean \\approx \\mathbf{$x1dp} \\; (1\\text{ d.p.}) \\quad | \\quad \\mathbf{$x2dp} \\; (2\\text{ d.p.})",
          ),
        );
      } else {
        // Mode 1: Find antilog(x) = 10^x for x in [0, 1]
        if (val < 0.0 || val > 1.0) {
          throw const FormatException(
            'For the graph of y = 10^x (0 ≤ x ≤ 1), please enter an x-value between 0 and 1 (e.g. 0.3, 0.5, 0.6, 0.8, or 0.9).',
          );
        }

        final double exactY = math.pow(10.0, val).toDouble();
        final String xClean = _cleanDouble(val, maxDec: 3);
        final String y1dp = exactY.toStringAsFixed(1);
        final String y2dp = exactY.toStringAsFixed(2);
        final String y4sf = exactY.toStringAsFixed(3);

        return LogGraphResult(
          mode: 1,
          finalAnswersLaTeX: {
            "Antilog (1 d.p.)": "10^{$xClean} \\approx \\mathbf{$y1dp}",
            "To 2 d.p.": "\\mathbf{$y2dp}",
            "More Exact": "\\mathbf{$y4sf}",
          },
          workingsLaTeX: [
            "\\textbf{Problem: Use the Graph of } y = 10^x \\; (0 \\le x \\le 1) \\textbf{ to Find } \\text{antilog}($xClean) = 10^{$xClean}",
            "",
            "\\textbf{Step 1: Table of Values for Plotting } y = 10^x",
            _referenceTableLaTeX,
            "",
            "\\textbf{Step 2: Trace Vertically Up from } x = $xClean \\textbf{ to the Curve, Then Horizontally to } y",
            "\\bullet \\text{ Graph reading (1 d.p.): } \\text{antilog}($xClean) = 10^{$xClean} \\approx \\mathbf{$y1dp}",
            "\\bullet \\text{ To 2 decimal places: } 10^{$xClean} \\approx \\mathbf{$y2dp}",
            "\\bullet \\text{ Exact check: } 10^{$xClean} = \\mathbf{$y4sf}",
          ],
          steps: [
            LogGraphStep(
              title: "Step 1: Locate \$x = $xClean\$ on the Horizontal (\$x\$) Axis",
              description:
              "• Finding the antilogarithm of \$$xClean\$ means evaluating \$y = 10^{$xClean}\$.\n"
                  "• Start at \$x = $xClean\$ on the horizontal axis and trace straight UP with a vertical dashed line until it meets the curve \$y = 10^x\$.",
              mathLinesLaTeX: ["\\text{antilog}($xClean) = 10^{$xClean}"],
            ),
            LogGraphStep(
              title: "Step 2: Trace Horizontally Left to the Vertical (\$y\$) Axis",
              description:
              "• From the intersection point on the curve, move horizontally across to the \$y\$-axis.\n"
                  "• Reading the vertical scale gives \$10^{$xClean} \\approx $y1dp\$ (to 1 d.p.) and \$\\approx $y2dp\$ (to 2 d.p.).",
              mathLinesLaTeX: [
                "\\therefore \\; \\text{antilog}($xClean) = 10^{$xClean} \\approx \\mathbf{$y1dp} \\; (1\\text{ d.p.})",
              ],
            ),
          ],
          canvasData: LogGraphCanvasData(
            mode: 1,
            targetX: val,
            targetY: exactY,
            headerLaTeX:
            "\\text{Graph of } y = 10^x \\; (0 \\le x \\le 1): \\; \\text{Find } \\text{antilog}($xClean) = 10^{$xClean}",
            subHeaderLaTeX:
            "\\text{Trace } x = $xClean \\longrightarrow \\text{Curve} \\longrightarrow y \\approx \\mathbf{$y1dp}",
            card1Title: "Input (x-axis)",
            card1LaTeX: "x = $xClean",
            card2Title: "Graph Reading",
            card2LaTeX: "\\mathbf{$y1dp} \\; (1\\text{ d.p.})",
            card3Title: "2 d.p. / Exact",
            card3LaTeX: "$y2dp \\; ($y4sf)",
            bottomSummaryLaTeX:
            "\\therefore \\; \\text{antilog}($xClean) = 10^{$xClean} \\approx \\mathbf{$y1dp} \\; (1\\text{ d.p.})",
          ),
        );
      }
    } catch (e) {
      return LogGraphResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your input value and try again.',
      );
    }
  }
}