import 'menstrual_arithmetic_models.dart';

class MenstrualArithmeticLogic {
  static const List<String> monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> monthShort = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  static const List<MenstrualPreset> examPresets = [
    MenstrualPreset(
      chipLabel: "6-Month Cycle Chart: Starts 5th July (28-Day Cycle, 5-Day Flow)",
      startMonth: 7,
      startDay: 5,
      flowDays: 5,
      cycleLength: 28,
      numCycles: 7,
      inclusiveDay1Counting: true,
    ),
    MenstrualPreset(
      chipLabel: "Ovulation Predictor: Starts 10th March (28-Day Cycle)",
      startMonth: 3,
      startDay: 10,
      flowDays: 5,
      cycleLength: 28,
      numCycles: 6,
      inclusiveDay1Counting: true,
    ),
    MenstrualPreset(
      chipLabel: "Custom 30-Day Cycle: Starts 1st January (4-Day Flow)",
      startMonth: 1,
      startDay: 1,
      flowDays: 4,
      cycleLength: 30,
      numCycles: 6,
      inclusiveDay1Counting: false,
    ),
  ];

  static String _ordinal(int d) {
    if (d % 100 >= 11 && d % 100 <= 13) return '${d}th';
    switch (d % 10) {
      case 1:
        return '${d}st';
      case 2:
        return '${d}nd';
      case 3:
        return '${d}rd';
      default:
        return '${d}th';
    }
  }

  static String formatShortDate(DateTime dt) =>
      '${_ordinal(dt.day)} ${monthNames[dt.month - 1]}';

  static int daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;

  // ===========================================================================
  // MASTER SOLVER (ZERO SKIPPED STEPS)
  // ===========================================================================
  static MenstrualResult solve({
    required int startMonth,
    required int startDay,
    required int flowDays,
    required int cycleLength,
    required int numCycles,
    bool inclusiveDay1Counting = true,
  }) {
    try {
      const int refYear = 2026; // Standard non-leap reference year (28 days in Feb)
      final int maxDayInMonth = daysInMonth(refYear, startMonth);
      if (startDay < 1 || startDay > maxDayInMonth) {
        throw FormatException(
          '${monthNames[startMonth - 1]} has only $maxDayInMonth days. Please select a valid day.',
        );
      }
      if (flowDays < 1 || flowDays > 10) {
        throw const FormatException('Flow duration must be between 1 and 10 days.');
      }
      if (cycleLength < 21 || cycleLength > 35) {
        throw const FormatException('Cycle length must be between 21 and 35 days.');
      }
      final int clampedCycles = numCycles.clamp(2, 8);

      // In standard SS1 inclusive cycle counting (Day 1 = start date, Day 28 = next start date),
      // the step between successive start dates is (cycleLength - 1) = 27 days,
      // and mid-cycle ovulation (14th day) is Start + (cycleLength ~/ 2 - 1) = Start + 13 days.
      final int stepDays = inclusiveDay1Counting ? (cycleLength - 1) : cycleLength;
      final int ovulationOffset = (cycleLength ~/ 2) - 1; // 13 days after Day 1 = 14th day!

      final List<MenstrualCycleEntry> cycles = [];
      final List<String> cycleStepLinesLaTeX = [];
      final List<String> cycleStepPlain = [];
      final List<String> ovulLinesLaTeX = [];
      final List<String> tableRows = [];

      DateTime curStart = DateTime(refYear, startMonth, startDay);

      for (int i = 0; i < clampedCycles; i++) {
        final DateTime pEnd = curStart.add(Duration(days: flowDays - 1));
        final DateTime ovul = curStart.add(Duration(days: ovulationOffset));
        final DateTime fertStart = ovul.subtract(const Duration(days: 3));
        final DateTime fertEnd = ovul.add(const Duration(days: 2));

        cycles.add(MenstrualCycleEntry(
          cycleNumber: i + 1,
          periodStart: curStart,
          periodEnd: pEnd,
          ovulationDay: ovul,
          fertileStart: fertStart,
          fertileEnd: fertEnd,
        ));

        final int mDays = daysInMonth(curStart.year, curStart.month);
        final int rawSum = curStart.day + stepDays;
        final DateTime nextStart = curStart.add(Duration(days: stepDays));

        if (i < clampedCycles - 1) {
          final String wrapExplain = rawSum > mDays
              ? "$rawSum - $mDays \\text{ (${monthNames[curStart.month - 1]} has $mDays days)} = \\mathbf{\\text{${formatShortDate(nextStart)}}}"
              : "\\mathbf{\\text{${formatShortDate(nextStart)}}}";

          cycleStepLinesLaTeX.add(
            "\\bullet \\text{ Cycle ${i + 1} } \\to \\text{ Cycle ${i + 2}}: \\; ${curStart.day} + $stepDays = $rawSum \\implies $wrapExplain",
          );
          cycleStepPlain.add(
            "• Cycle ${i + 1} (${formatShortDate(curStart)}) + $stepDays days = $rawSum${rawSum > mDays ? ' − $mDays (${monthNames[curStart.month - 1]} days)' : ''} → ${formatShortDate(nextStart)}.",
          );
        }

        ovulLinesLaTeX.add(
          "\\bullet \\text{ Cycle ${i + 1} Ovulation (14th day): } \\text{${formatShortDate(curStart)}} + $ovulationOffset \\text{ days} = \\mathbf{\\text{${formatShortDate(ovul)}}}",
        );

        tableRows.add(
          "\\text{Cycle ${i + 1}} & \\mathbf{\\text{${formatShortDate(curStart)}}} & \\text{${formatShortDate(pEnd)}} & \\mathbf{\\text{${formatShortDate(ovul)}}} & \\text{${formatShortDate(fertStart)} – ${formatShortDate(fertEnd)}} \\\\ \\hline ",
        );

        curStart = nextStart;
      }

      final String summaryTableLaTeX =
          "\\begin{array}{|c|c|c|c|c|} \\hline "
          "\\textbf{Cycle} & \\textbf{Period Start (○)} & \\textbf{Flow Ends} & \\textbf{Ovulation Day (□)} & \\textbf{Fertile Window} \\\\ \\hline "
          "${tableRows.join()}"
          "\\end{array}";

      final String first5Ovulations = cycles
          .take(5)
          .map((c) => formatShortDate(c.ovulationDay))
          .join(', ');

      return MenstrualResult(
        finalAnswersLaTeX: {
          "Cycle Length": "$cycleLength \\text{ days } (\\text{Step: } +$stepDays\\text{ d})",
          "1st Period Flow":
          "\\text{${formatShortDate(cycles.first.periodStart)} to ${formatShortDate(cycles.first.periodEnd)}}",
          "1st Ovulation Day":
          "\\mathbf{\\text{${formatShortDate(cycles.first.ovulationDay)}}}",
          "Next Period Starts":
          "\\mathbf{\\text{${formatShortDate(cycles[1].periodStart)}}}",
        },
        workingsLaTeX: [
          "\\textbf{Menstrual Arithmetic Projection ($cycleLength-Day Cycle, $flowDays-Day Flow)}",
          "\\text{Initial Period: } \\mathbf{\\text{${formatShortDate(cycles.first.periodStart)}}} \\text{ to } \\mathbf{\\text{${formatShortDate(cycles.first.periodEnd)}}}",
          "",
          "\\textbf{Step 1: Project Successive Period Start Dates (Month-Length Wrap-Around)}",
          ...cycleStepLinesLaTeX,
          "",
          "\\textbf{Step 2: Calculate Mid-Cycle Ovulation Days (14th Day = Start + $ovulationOffset Days)}",
          ...ovulLinesLaTeX,
          "",
          "\\textbf{Step 3: Complete Multi-Month Cycle Chart}",
          summaryTableLaTeX,
        ],
        steps: [
          MenstrualStep(
            title: "Step 1: Model the $cycleLength-Day Menstrual Cycle as a Circular Variable",
            description:
            "• Under normal conditions, the menstrual cycle repeats every $cycleLength days with a $flowDays-day flow period.\n"
                "• Counting Day 1 as ${formatShortDate(cycles.first.periodStart)}, Day $flowDays (flow ends) is ${formatShortDate(cycles.first.periodEnd)}, and each successive cycle advances by +$stepDays days.",
            mathLinesLaTeX: [
              "\\text{Flow Period: } \\text{${formatShortDate(cycles.first.periodStart)}} \\text{ to } \\text{${formatShortDate(cycles.first.periodEnd)}}",
            ],
          ),
          MenstrualStep(
            title: "Step 2: Compute Every Next Period Start Date Using Month Lengths",
            description: cycleStepPlain.join('\n'),
            mathLinesLaTeX: cycleStepLinesLaTeX,
          ),
          MenstrualStep(
            title: "Step 3: Calculate Every Ovulation Day (Mid-Cycle 14th Day)",
            description:
            "• Ovulation occurs midway through the cycle (the ${ovulationOffset + 1}th day = Start Date + $ovulationOffset days).\n"
                "• First 5 ovulation days: $first5Ovulations.",
            mathLinesLaTeX: [
              ...ovulLinesLaTeX,
              summaryTableLaTeX,
            ],
          ),
        ],
        canvasData: MenstrualCanvasData(
          cycles: cycles,
          headerLaTeX:
          "\\text{Menstrual Cycle Chart: Starts ${formatShortDate(cycles.first.periodStart)} ($cycleLength-Day Cycle)}",
          subHeaderLaTeX:
          "\\text{Circled (○) = Period Start} \\quad | \\quad \\text{Boxed (□) = Ovulation Day (14th Day)}",
          card1Title: "Cycle Length",
          card1LaTeX: "$cycleLength \\text{ days}",
          card2Title: "Flow Duration",
          card2LaTeX: "$flowDays \\text{ days}",
          card3Title: "1st Ovulation",
          card3LaTeX: "\\mathbf{\\text{${formatShortDate(cycles.first.ovulationDay)}}}",
          mainBoxLaTeX: summaryTableLaTeX,
          bottomSummaryLaTeX:
          "\\text{Next 5 Ovulation Days: } \\mathbf{\\text{$first5Ovulations}}",
        ),
      );
    } catch (e) {
      return MenstrualResult.error(
        message: e is FormatException
            ? e.message
            : 'Please check your date and cycle values and try again.',
      );
    }
  }
}