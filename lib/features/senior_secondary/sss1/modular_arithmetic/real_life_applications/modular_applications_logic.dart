import 'modular_applications_models.dart';

class ModularApplicationsLogic {
  static const List<String> weekDays = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  static const List<String> weekDaysShort = [
    'SUN',
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
  ];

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

  // ===========================================================================
  // CURATED REAL-LIFE & WAEC EXAMINATION PRESETS (No direct textbook page refs)
  // ===========================================================================
  static const List<ModularAppPreset> examPresets = [
    ModularAppPreset(
      chipLabel: "4 Company Drivers: Musa starts Tuesday (Every 4 Days)",
      mode: 0,
      input1: "4",
      input2: "Tuesday",
      input3: "7",
    ),
    ModularAppPreset(
      chipLabel: "3 Security Men: Rotational Duty (Every 3 Days from Mon)",
      mode: 0,
      input1: "3",
      input2: "Monday",
      input3: "7",
    ),
    ModularAppPreset(
      chipLabel: "Doctor Call Duty (5-Day Workweek, Every 2nd Day)",
      mode: 0,
      input1: "2",
      input2: "Monday",
      input3: "5",
    ),
    ModularAppPreset(
      chipLabel: "Wukari Yam Market: Every 6 Days (First = Wednesday)",
      mode: 1,
      input1: "Wednesday",
      input2: "6",
      subOption: "forward",
    ),
    ModularAppPreset(
      chipLabel: "Ochanja Market: Every 5 Days (Next = Saturday, Find Last)",
      mode: 1,
      input1: "Saturday",
      input2: "5",
      subOption: "backward",
    ),
    ModularAppPreset(
      chipLabel: "FEC Wednesday Meetings: 7th = Feb 20 (Find 1st, 10th, 20th)",
      mode: 1,
      input1: "2026-02-20",
      input2: "7",
      input3: "1, 10, 20",
      subOption: "meetings",
    ),
    ModularAppPreset(
      chipLabel: "Circular Track: 900 m Run on a 440 m Track",
      mode: 2,
      input1: "440",
      input2: "900",
    ),
    ModularAppPreset(
      chipLabel: "WAEC Mod-6 Disc: 2 + 5 (mod 6)",
      mode: 3,
      input1: "2 + 5",
      input2: "6",
    ),
    ModularAppPreset(
      chipLabel: "WAEC Mod-6 Disc: 1 − 5 (mod 6)",
      mode: 3,
      input1: "1 - 5",
      input2: "6",
    ),
    ModularAppPreset(
      chipLabel: "WAEC Mod-6 Disc: 5 + 4 − 1 (mod 6)",
      mode: 3,
      input1: "5 + 4 - 1",
      input2: "6",
    ),
    ModularAppPreset(
      chipLabel: "Birth Year: 20 Years Old in 2011",
      mode: 4,
      input1: "2011",
      input2: "20",
    ),
  ];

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

  static int _lcm(int a, int b) => (a * b).abs() ~/ _gcd(a, b);

  static int _modPos(int x, int m) => ((x % m) + m) % m;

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

  static String _formatDate(DateTime dt) {
    return '${_ordinal(dt.day)} ${monthNames[dt.month - 1]} ${dt.year}';
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static ModularAppResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String input3 = '',
    String input4 = '',
    String subOption = '',
  }) {
    try {
      if (mode == 0) {
        return _solveRotationalDuty(input1, input2, input3);
      } else if (mode == 1) {
        if (subOption == 'meetings') {
          return _solveRecurringMeetings(input1, input2, input3);
        }
        return _solveMarketDay(input1, input2, subOption == 'backward');
      } else if (mode == 2) {
        return _solveCircularTrack(input1, input2);
      } else if (mode == 3) {
        return _solveModularDisc(input1, input2);
      } else {
        return _solveAgeBirthYear(input1, input2);
      }
    } catch (e) {
      return ModularAppResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: ROTATIONAL DUTY / SHIFT SCHEDULE (WITH STAR CYCLE DIAGRAM)
  // ===========================================================================
  static ModularAppResult _solveRotationalDuty(
      String workersStr,
      String startDayRaw,
      String workweekDaysStr,
      ) {
    final int? interval = int.tryParse(workersStr.trim());
    if (interval == null || interval < 2 || interval > 20) {
      throw const FormatException(
        'Please enter the number of workers / shift interval between 2 and 20 (e.g. 4 drivers).',
      );
    }

    final int cycleLen = int.tryParse(workweekDaysStr.trim()) ?? 7;
    if (cycleLen < 2 || cycleLen > 7) {
      throw const FormatException('Workweek length must be between 2 and 7 days.');
    }

    final int startIdx = weekDays.indexWhere(
          (d) => d.toLowerCase() == startDayRaw.trim().toLowerCase(),
    );
    if (startIdx == -1) {
      throw const FormatException('Please select a valid starting day of the week.');
    }

    final int totalDaysToRepeat = _lcm(interval, cycleLen);
    final int stepsToRepeat = totalDaysToRepeat ~/ interval;
    final int weeksElapsed = totalDaysToRepeat ~/ cycleLen;
    final int returnWeekNumber = weeksElapsed + 1;

    final List<int> visitedIndices = [];
    final List<String> turnRows = [];
    final List<String> turnNames = [];

    for (int step = 0; step <= stepsToRepeat; step++) {
      final int dayOffset = step * interval;
      final int dayIdx = (startIdx + dayOffset) % cycleLen;
      final int displayWeekDayIdx =
      cycleLen == 7 ? dayIdx : ((1 + dayIdx) % 7); // Mon..Fri for 5-day week
      visitedIndices.add(displayWeekDayIdx);

      final String dName = weekDays[displayWeekDayIdx];
      turnNames.add(dName);
      final int dayNumber = dayOffset + 1;
      final int weekNo = (dayOffset ~/ cycleLen) + 1;
      turnRows.add(
        "\\text{Turn ${step + 1}} & \\text{Day } $dayNumber & \\text{Week } $weekNo & \\mathbf{\\text{$dName}}${step == stepsToRepeat ? ' \\; (\\text{Repeats!})' : ''} \\\\ \\hline ",
      );
    }

    final String scheduleTableLaTeX =
        "\\begin{array}{|c|c|c|l|} \\hline "
        "\\textbf{Duty Turn} & \\textbf{Day Count} & \\textbf{Week} & \\textbf{Day of Week} \\\\ \\hline "
        "${turnRows.join()}"
        "\\end{array}";

    final String startDay = weekDays[visitedIndices.first];
    final String chainText = turnNames.join(' → ');

    final List<String> workings = [
      "\\textbf{Rotational Shift Problem: Interval = } $interval \\textbf{ days, Cycle = } $cycleLen \\textbf{ days/week}",
      "",
      "\\textbf{Step 1: Find the Least Common Multiple (LCM) of $interval and $cycleLen}",
      "\\gcd($interval, $cycleLen) = ${_gcd(interval, cycleLen)}",
      "\\text{LCM}($interval, $cycleLen) = \\frac{$interval \\times $cycleLen}{${_gcd(interval, cycleLen)}} = \\mathbf{$totalDaysToRepeat \\text{ days}}",
      "",
      "\\textbf{Step 2: Calculate Number of Turns \\& Weeks Until Repeat}",
      "\\bullet \\text{ Number of duty steps} = \\frac{$totalDaysToRepeat}{$interval} = \\mathbf{$stepsToRepeat \\text{ steps}}",
      "\\bullet \\text{ Complete weeks elapsed} = \\frac{$totalDaysToRepeat}{$cycleLen} = \\mathbf{$weeksElapsed \\text{ full weeks}}",
      "\\bullet \\text{ Returns on $startDay of the } \\mathbf{\\text{${_ordinal(returnWeekNumber)} week}}",
      "",
      "\\textbf{Step 3: Full Duty Roster Showing Every Turn}",
      scheduleTableLaTeX,
    ];

    final List<ModularAppStep> steps = [
      ModularAppStep(
        title: "Step 1: Model the Rotation with Modular Arithmetic & LCM",
        description:
        "• Each person takes a turn every $interval days while the week repeats every $cycleLen days.\n"
            "• The cycle repeats on the exact same day of the week after \$\\text{LCM}($interval, $cycleLen) = $totalDaysToRepeat\$ days.",
        mathLinesLaTeX: [
          "\\text{LCM}($interval, $cycleLen) = \\mathbf{$totalDaysToRepeat \\text{ days}}",
        ],
      ),
      ModularAppStep(
        title: "Step 2: Trace Every Turn Around the $cycleLen-Day Wheel",
        description:
        "• Starting on $startDay and advancing by +$interval days each turn:\n"
            "• $chainText.",
        mathLinesLaTeX: [scheduleTableLaTeX],
      ),
      ModularAppStep(
        title: "Step 3: State the Exact Number of Weeks",
        description:
        "• It takes $stepsToRepeat steps ($totalDaysToRepeat days = $weeksElapsed full weeks) to return to $startDay, which falls on $startDay of the ${_ordinal(returnWeekNumber)} week.",
        mathLinesLaTeX: [
          "\\therefore \\; \\mathbf{$weeksElapsed \\text{ full weeks } (\\text{$startDay of the ${_ordinal(returnWeekNumber)} week})}",
        ],
      ),
    ];

    return ModularAppResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Days to Repeat": "\\mathbf{$totalDaysToRepeat \\text{ days}}",
        "Duty Steps": "$stepsToRepeat \\text{ steps}",
        "Return Week":
        "\\mathbf{\\text{$startDay of ${_ordinal(returnWeekNumber)} week}} \\; ($weeksElapsed \\text{ wks})",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: ModularAppCanvasData(
        visualType: cycleLen == 7 ? 0 : 3,
        visitedDayIndices: visitedIndices,
        headerLaTeX:
        "\\text{Rotational Shift Cycle: Every } $interval \\text{ Days (Start: $startDay)}",
        subHeaderLaTeX:
        "\\text{LCM}($interval, $cycleLen) = $totalDaysToRepeat \\text{ days} = $stepsToRepeat \\text{ steps} \\implies \\text{${_ordinal(returnWeekNumber)} week}",
        card1Title: "Repeat Period",
        card1LaTeX: "$totalDaysToRepeat \\text{ days}",
        card2Title: "Turns Taken",
        card2LaTeX: "$stepsToRepeat \\text{ steps}",
        card3Title: "Returns On",
        card3LaTeX: "\\text{${_ordinal(returnWeekNumber)} week}",
        mainBoxLaTeX: scheduleTableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; \\text{Returns on $startDay of the } \\mathbf{\\text{${_ordinal(returnWeekNumber)} week}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1A: MARKET DAY CALCULATOR (FORWARD & BACKWARD IN MODULO 7)
  // ===========================================================================
  static ModularAppResult _solveMarketDay(
      String refDayRaw,
      String intervalStr,
      bool isBackward,
      ) {
    final int refIdx = weekDays.indexWhere(
          (d) => d.toLowerCase() == refDayRaw.trim().toLowerCase(),
    );
    if (refIdx == -1) {
      throw const FormatException('Please select a valid day of the week.');
    }

    final int? interval = int.tryParse(intervalStr.trim());
    if (interval == null || interval < 1) {
      throw const FormatException('Please enter a valid positive market interval in days.');
    }

    // 1-indexed day number (Sunday = 1, Monday = 2, ..., Saturday = 7) matching textbook convention!
    final int dayNum = refIdx + 1;
    final int signedDelta = isBackward ? -interval : interval;
    final int rawSum = dayNum + signedDelta;
    final int targetIdx = _modPos(refIdx + signedDelta, 7);
    final int targetDayNum = targetIdx + 1;

    final String refDay = weekDays[refIdx];
    final String targetDay = weekDays[targetIdx];
    final String dirLabel = isBackward ? 'previous (last)' : 'next';

    final String tableLaTeX =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Day Indexing (Sun = 1)} & \\text{$refDay} = \\text{Day } $dayNum \\\\ \\hline "
        "\\textbf{Market Interval} & ${isBackward ? '-' : '+'}$interval \\text{ days} \\\\ \\hline "
        "\\textbf{Modular Computation (mod 7)} & ($dayNum ${isBackward ? '-' : '+'} $interval) = $rawSum \\equiv \\mathbf{$targetDayNum} \\pmod 7 \\\\ \\hline "
        "\\textbf{Resulting Day} & \\mathbf{\\text{$targetDay}} \\\\ \\hline "
        "\\end{array}";

    return ModularAppResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Reference Day": "\\text{$refDay (Day $dayNum)}",
        "Interval": "${isBackward ? '-' : '+'}$interval \\text{ days}",
        "${isBackward ? 'Last' : 'Next'} Market Day": "\\mathbf{\\text{$targetDay}}",
      },
      workingsLaTeX: [
        "\\textbf{Market Day Problem: Market held every } $interval \\textbf{ days}",
        "\\text{Assign Day 1 = Sunday, Day 2 = Monday, Day 3 = Tuesday, Day 4 = Wednesday, Day 5 = Thursday, Day 6 = Friday, Day 7 = Saturday.}",
        "",
        "\\textbf{Step 1: Convert Reference Day ($refDay) to Its Day Number}",
        "\\text{$refDay} = \\text{Day } \\mathbf{$dayNum}",
        "",
        "\\textbf{Step 2: ${isBackward ? 'Subtract' : 'Add'} $interval Days \\& Reduce Modulo 7}",
        "\\text{${isBackward ? 'Last' : 'Next'} market day} = $dayNum ${isBackward ? '-' : '+'} $interval = $rawSum",
        if (rawSum <= 0)
          "$rawSum + 7 = \\mathbf{$targetDayNum} \\; (\\text{Day $targetDayNum of the week})"
        else
          "$rawSum = ${rawSum ~/ 7} \\times 7 + ${rawSum % 7} \\implies \\text{Day } \\mathbf{$targetDayNum} \\text{ of the week}",
        "\\therefore \\; \\text{The $dirLabel market day is } \\mathbf{\\text{$targetDay}}",
      ],
      steps: [
        ModularAppStep(
          title: "Step 1: Number the 7 Days of the Week (Sunday = 1 to Saturday = 7)",
          description:
          "• Using Sunday as Day 1, $refDay is Day $dayNum.",
          mathLinesLaTeX: ["\\text{$refDay} = \\text{Day } $dayNum"],
        ),
        ModularAppStep(
          title:
          "Step 2: ${isBackward ? 'Subtract' : 'Add'} $interval Days Modulo 7",
          description: isBackward
              ? "• Moving $interval days backward from Day $dayNum gives \$$dayNum - $interval = $rawSum\$. Wrapping modulo 7 gives Day $targetDayNum, which is $targetDay."
              : "• Moving $interval days forward from Day $dayNum gives \$$dayNum + $interval = $rawSum\$. Dividing by 7 leaves Day $targetDayNum, which is $targetDay.",
          mathLinesLaTeX: [
            tableLaTeX,
            "\\therefore \\; \\mathbf{\\text{$targetDay}}",
          ],
        ),
      ],
      canvasData: ModularAppCanvasData(
        visualType: 3,
        headerLaTeX:
        "\\text{Market Day Cycle (Mod 7): Every } $interval \\text{ Days}",
        subHeaderLaTeX:
        "\\text{$refDay (Day $dayNum)} ${isBackward ? '-' : '+'} $interval \\text{ days} \\implies \\mathbf{\\text{$targetDay}}",
        card1Title: "Reference Day",
        card1LaTeX: "\\text{$refDay}",
        card2Title: "Interval",
        card2LaTeX: "${isBackward ? '-' : '+'}$interval \\text{ days}",
        card3Title: "${isBackward ? 'Last' : 'Next'} Market",
        card3LaTeX: "\\mathbf{\\text{$targetDay}}",
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; \\text{The $dirLabel market day is } \\mathbf{\\text{$targetDay}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1B: RECURRING WEEKLY MEETINGS (e.g. FEC MEETINGS — EXACT CALENDAR DATES)
  // ===========================================================================
  static ModularAppResult _solveRecurringMeetings(
      String knownDateStr,
      String knownMeetingNoStr,
      String targetMeetingsStr,
      ) {
    final DateTime? knownDate = DateTime.tryParse(knownDateStr.trim());
    if (knownDate == null) {
      throw const FormatException(
        'Enter the known meeting date in YYYY-MM-DD format (e.g. 2026-02-20).',
      );
    }

    final int? knownNo = int.tryParse(knownMeetingNoStr.trim());
    if (knownNo == null || knownNo < 1) {
      throw const FormatException('Enter a valid positive meeting number (e.g. 7).');
    }

    final List<int> targets = targetMeetingsStr
        .split(RegExp(r'[,;\s]+'))
        .where((s) => s.isNotEmpty)
        .map((s) {
      final int? v = int.tryParse(s);
      if (v == null || v < 1) {
        throw FormatException("'$s' is not a valid target meeting number.");
      }
      return v;
    }).toList();

    if (targets.isEmpty) {
      throw const FormatException(
        'Enter target meeting numbers separated by commas (e.g. 1, 10, 20).',
      );
    }

    final List<String> rows = [];
    final List<String> linesLaTeX = [];
    final List<String> linesPlain = [];
    final Map<String, String> answers = {
      "Known (${_ordinal(knownNo)} Meeting)": "\\text{${_formatDate(knownDate)}}",
    };

    for (final int t in targets) {
      final int diffWeeks = t - knownNo;
      final int diffDays = diffWeeks * 7;
      final DateTime targetDate = knownDate.add(Duration(days: diffDays));
      final String formatted = _formatDate(targetDate);

      rows.add(
        "\\text{${_ordinal(t)} Meeting} & ($t - $knownNo) = ${diffWeeks >= 0 ? '+$diffWeeks' : '$diffWeeks'} \\text{ wks} & ${diffDays >= 0 ? '+$diffDays' : '$diffDays'} \\text{ days} & \\mathbf{\\text{$formatted}} \\\\ \\hline ",
      );
      linesLaTeX.add(
        "\\bullet \\; \\textbf{${_ordinal(t)} Meeting}: \\; ($t - $knownNo) \\times 7 = ${diffDays >= 0 ? '+$diffDays' : '$diffDays'} \\text{ days from ${_formatDate(knownDate)}} \\implies \\mathbf{\\text{$formatted}}",
      );
      linesPlain.add(
        "• ${_ordinal(t)} Meeting: \$($t - $knownNo) \\times 7 = ${diffDays >= 0 ? '+$diffDays' : '$diffDays'}\$ days -> $formatted.",
      );
      answers["${_ordinal(t)} Meeting"] = "\\mathbf{\\text{$formatted}}";
    }

    final String tableLaTeX =
        "\\begin{array}{|c|c|c|l|} \\hline "
        "\\textbf{Target} & \\textbf{Week Shift} & \\textbf{Day Shift (Mod 7)} & \\textbf{Exact Calendar Date} \\\\ \\hline "
        "${rows.join()}"
        "\\end{array}";

    return ModularAppResult(
      mode: 1,
      finalAnswersLaTeX: answers,
      workingsLaTeX: [
        "\\textbf{Recurring Weekly Meeting Schedule (Every 7 Days)}",
        "\\text{Known: ${_ordinal(knownNo)} meeting was held on } \\mathbf{\\text{${_formatDate(knownDate)}}}",
        "",
        "\\textbf{Step 1: Compute Week \\& Day Shifts } (\\Delta\\text{days} = (k - $knownNo) \\times 7)",
        ...linesLaTeX,
        "",
        "\\textbf{Step 2: Summary Schedule Table}",
        tableLaTeX,
      ],
      steps: [
        ModularAppStep(
          title: "Step 1: Find the Exact Number of Weeks & Days Between Meetings",
          description:
          "• Since the meeting is held every week (every 7 days), the \$k\$-th meeting occurs \$7(k - $knownNo)\$ days from the ${_ordinal(knownNo)} meeting (${_formatDate(knownDate)}).",
          mathLinesLaTeX: [
            "\\Delta\\text{days} = 7 \\times (k - $knownNo)",
          ],
        ),
        ModularAppStep(
          title: "Step 2: Apply Calendar Month Lengths to Find Each Date",
          description: linesPlain.join('\n'),
          mathLinesLaTeX: [tableLaTeX],
        ),
      ],
      canvasData: ModularAppCanvasData(
        visualType: 3,
        headerLaTeX:
        "\\text{Weekly Meeting Dates: ${_ordinal(knownNo)} Meeting = ${_formatDate(knownDate)}}",
        subHeaderLaTeX:
        "\\text{Weekly period} = 7 \\text{ days} \\implies \\text{Shift} = 7(k - $knownNo) \\text{ days}",
        card1Title: "Reference",
        card1LaTeX: "\\text{${_ordinal(knownNo)} Meeting}",
        card2Title: "Period",
        card2LaTeX: "7 \\text{ days}",
        card3Title: "Computed",
        card3LaTeX: "${targets.length} \\text{ date(s)}",
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX: "\\text{All target meeting dates calculated accurately } \\checkmark",
      ),
    );
  }

  // ===========================================================================
  // MODE 2: CIRCULAR TRACK DISTANCE MODULO PROBLEM (WITH TRACK PAINTER)
  // ===========================================================================
  static ModularAppResult _solveCircularTrack(
      String trackLenStr, String distRunStr) {
    final double? trackLen = double.tryParse(trackLenStr.trim());
    final double? distRun = double.tryParse(distRunStr.trim());

    if (trackLen == null || trackLen <= 0 || distRun == null || distRun < 0) {
      throw const FormatException(
        'Please enter a positive circular track length (e.g. 440) and a non-negative distance run (e.g. 900).',
      );
    }

    final int fullLaps = distRun ~/ trackLen;
    final double remAhead = distRun - fullLaps * trackLen;
    final double remBehind = trackLen - remAhead;
    final double shortestArc = remAhead <= remBehind ? remAhead : remBehind;

    String fmt(double v) =>
        (v - v.roundToDouble()).abs() < 1e-6 ? '${v.round()}' : v.toStringAsFixed(2);

    final String sTrack = fmt(trackLen);
    final String sDist = fmt(distRun);
    final String sAhead = fmt(remAhead);
    final String sBehind = fmt(remBehind);
    final String sShort = fmt(shortestArc);

    final String tableLaTeX =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Track Circumference (Modulus)} & $sTrack \\text{ m} \\\\ \\hline "
        "\\textbf{Total Distance Run} & $sDist \\text{ m} \\\\ \\hline "
        "\\textbf{Division Statement} & $sDist = ($fullLaps \\times $sTrack) + \\mathbf{$sAhead} \\\\ \\hline "
        "\\textbf{Distance Past Starting Point} & \\mathbf{$sAhead \\text{ m}} \\\\ \\hline "
        "\\end{array}";

    return ModularAppResult(
      mode: 2,
      finalAnswersLaTeX: {
        "Complete Laps": "$fullLaps \\text{ full lap(s)}",
        "Distance Past Start": "\\mathbf{$sAhead \\text{ m}}",
        "Shortest Arc to Start": "\\mathbf{$sShort \\text{ m}}",
      },
      workingsLaTeX: [
        "\\textbf{Circular Track Problem: Track = } $sTrack\\text{ m}, \\; \\textbf{Distance Run = } $sDist\\text{ m}",
        "",
        "\\textbf{Step 1: Divide Total Distance by Track Length (Modulus $sTrack)}",
        "$sDist \\div $sTrack = \\mathbf{$fullLaps} \\text{ full lap(s), remainder } \\mathbf{$sAhead \\text{ m}}",
        "$sDist = ($fullLaps \\times $sTrack) + $sAhead",
        "",
        "\\textbf{Step 2: Interpret the Remainder}",
        "\\bullet \\text{ After } $fullLaps \\text{ complete lap(s), the runner is back at the starting point.}",
        "\\bullet \\text{ The runner then covers an extra } \\mathbf{$sAhead \\text{ m}} \\text{ past the starting point.}",
        if (remBehind < remAhead)
          "\\bullet \\text{ Shortest arc back to start (going backward): } $sTrack - $sAhead = \\mathbf{$sBehind \\text{ m}}",
      ],
      steps: [
        ModularAppStep(
          title: "Step 1: Model the Circular Track as Modulo $sTrack",
          description:
          "• Every complete lap of $sTrack m returns the runner to the starting line (0 m).\n"
              "• Divide the total distance run ($sDist m) by $sTrack m: \$$sDist = ($fullLaps \\times $sTrack) + $sAhead\$.",
          mathLinesLaTeX: [
            "$sDist = ($fullLaps \\times $sTrack) + \\mathbf{$sAhead}",
          ],
        ),
        ModularAppStep(
          title: "Step 2: State the Distance from the Starting Point",
          description:
          "• The remainder shows the runner stopped \$$sAhead\\text{ m}\$ past the starting point (and \$$sBehind\\text{ m}\$ short of completing the next lap).",
          mathLinesLaTeX: [tableLaTeX],
        ),
      ],
      canvasData: ModularAppCanvasData(
        visualType: 1,
        trackLength: trackLen,
        distanceRun: distRun,
        headerLaTeX:
        "\\text{Circular Track (Mod $sTrack): } $sDist\\text{ m} = ($fullLaps \\times $sTrack) + \\mathbf{$sAhead\\text{ m}}",
        subHeaderLaTeX:
        "\\text{Completed } $fullLaps \\text{ lap(s)} \\implies \\mathbf{$sAhead\\text{ m}} \\text{ past starting point}",
        card1Title: "Track Length",
        card1LaTeX: "$sTrack \\text{ m}",
        card2Title: "Complete Laps",
        card2LaTeX: "$fullLaps",
        card3Title: "From Start",
        card3LaTeX: "\\mathbf{$sAhead \\text{ m}}",
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX:
        "\\therefore \\; \\text{Distance from starting point} = \\mathbf{$sAhead \\text{ m}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 3: CLOCKWISE / ANTICLOCKWISE MODULAR DISC (WAEC FIG. 2.4)
  // ===========================================================================
  static ModularAppResult _solveModularDisc(String rawExpr, String modStr) {
    final int? m = int.tryParse(modStr.trim());
    if (m == null || m < 2 || m > 16) {
      throw const FormatException('Modulus for the disc must be between 2 and 16 (e.g. 6).');
    }

    final String noSpace =
    rawExpr.trim().replaceAll('−', '-').replaceAll(' ', '');
    final RegExp tokReg = RegExp(r'([+-]?)(\d+)');
    final List<({int sign, int val})> terms = [];
    int pos = 0;
    for (final RegExpMatch match in tokReg.allMatches(noSpace)) {
      if (match.group(0)!.isEmpty) continue;
      if (match.start != pos) {
        throw const FormatException('Enter integers separated by + or − (e.g. 5 + 4 - 1).');
      }
      terms.add((
      sign: match.group(1) == '-' ? -1 : 1,
      val: int.parse(match.group(2)!),
      ));
      pos = match.end;
    }

    if (terms.length < 2 || pos != noSpace.length) {
      throw const FormatException(
        'Enter at least two integers with + or − (e.g. 2 + 5, 1 - 5, or 5 + 4 - 1).',
      );
    }

    int currentPos = _modPos(terms[0].sign * terms[0].val, m);
    final int startPos = currentPos;
    final List<String> moveStepsLaTeX = [
      "\\bullet \\text{ Start on the mod-$m disc at position } \\mathbf{$startPos}",
    ];
    final List<String> moveStepsPlain = [
      "• Start on the disc at position $startPos.",
    ];

    final StringBuffer exprSb = StringBuffer();
    for (int i = 0; i < terms.length; i++) {
      final String sgn = i == 0
          ? (terms[i].sign < 0 ? '-' : '')
          : (terms[i].sign < 0 ? ' - ' : ' + ');
      exprSb.write('$sgn${terms[i].val}');
    }
    final String exprLaTeX = exprSb.toString();

    for (int i = 1; i < terms.length; i++) {
      final bool isAdd = terms[i].sign > 0;
      final int delta = terms[i].val;
      final int prev = currentPos;
      currentPos = _modPos(prev + (isAdd ? delta : -delta), m);
      final String dir = isAdd ? 'clockwise (+)' : 'anticlockwise (−)';

      moveStepsLaTeX.add(
        "\\bullet \\text{ Move } $delta \\text{ step(s) $dir from } $prev: \\; $prev ${isAdd ? '+' : '-'} $delta = ${isAdd ? prev + delta : prev - delta} \\equiv \\mathbf{$currentPos} \\pmod{$m}",
      );
      moveStepsPlain.add(
        "• Move $delta step(s) $dir from $prev -> lands on $currentPos (mod $m).",
      );
    }

    return ModularAppResult(
      mode: 3,
      finalAnswersLaTeX: {
        "Disc Expression": "$exprLaTeX \\pmod{$m}",
        "Start Position": "$startPos",
        "Final Landing Position": "\\mathbf{$currentPos \\pmod{$m}}",
      },
      workingsLaTeX: [
        "\\textbf{Modular Disc Operation (Mod $m): } $exprLaTeX \\pmod{$m}",
        "\\text{Rule: Addition (+) moves \\textbf{clockwise}; Subtraction (−) moves \\textbf{anticlockwise}.}",
        "",
        ...moveStepsLaTeX,
        "\\therefore \\; $exprLaTeX \\equiv \\mathbf{$currentPos \\pmod{$m}}",
      ],
      steps: [
        ModularAppStep(
          title: "Step 1: Recall the Modular Disc Direction Rule (Mod $m)",
          description:
          "• On a circular mod-$m disc labelled \$0, 1, \\dots, ${m - 1}\$ clockwise:\n"
              "  - Adding (+) rotates CLOCKWISE.\n"
              "  - Subtracting (−) rotates ANTICLOCKWISE.",
          mathLinesLaTeX: ["$exprLaTeX \\pmod{$m}"],
        ),
        ModularAppStep(
          title: "Step 2: Trace Every Rotation Around the Disc",
          description: moveStepsPlain.join('\n'),
          mathLinesLaTeX: [
            ...moveStepsLaTeX,
            "\\therefore \\; \\mathbf{$currentPos \\pmod{$m}}",
          ],
        ),
      ],
      canvasData: ModularAppCanvasData(
        visualType: 2,
        discModulus: m,
        discStart: startPos,
        discEnd: currentPos,
        headerLaTeX: "\\text{Mod-$m Disc: } $exprLaTeX \\equiv \\mathbf{$currentPos \\pmod{$m}}",
        subHeaderLaTeX: "\\text{Clockwise = Add (+)} \\quad | \\quad \\text{Anticlockwise = Subtract (−)}",
        card1Title: "Start On Disc",
        card1LaTeX: "$startPos",
        card2Title: "Modulus",
        card2LaTeX: "m = $m",
        card3Title: "Final Position",
        card3LaTeX: "\\mathbf{$currentPos \\pmod{$m}}",
        bottomSummaryLaTeX: "\\therefore \\; $exprLaTeX \\equiv \\mathbf{$currentPos \\pmod{$m}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 4: AGE & BIRTH YEAR DIFFERENCE
  // ===========================================================================
  static ModularAppResult _solveAgeBirthYear(String refYearStr, String ageStr) {
    final int? refYear = int.tryParse(refYearStr.trim());
    final int? age = int.tryParse(ageStr.trim());
    if (refYear == null || age == null || age < 0) {
      throw const FormatException(
        'Please enter a valid reference year (e.g. 2011) and non-negative age (e.g. 20).',
      );
    }

    final int birthYear = refYear - age;
    final String box =
        "\\begin{array}{|l|c|} \\hline "
        "\\textbf{Reference Year} & $refYear \\\\ \\hline "
        "\\textbf{Age in That Year} & $age \\text{ years} \\\\ \\hline "
        "\\textbf{Birth Year} & $refYear - $age = \\mathbf{$birthYear} \\\\ \\hline "
        "\\end{array}";

    return ModularAppResult(
      mode: 4,
      finalAnswersLaTeX: {
        "Reference Year": "$refYear",
        "Age": "$age \\text{ years}",
        "Year of Birth": "\\mathbf{$birthYear}",
      },
      workingsLaTeX: [
        "\\textbf{Birth Year Calculation:}",
        "\\text{Year of Birth} = \\text{Reference Year} - \\text{Age}",
        "= $refYear - $age = \\mathbf{$birthYear}",
      ],
      steps: [
        ModularAppStep(
          title: "Step 1: Subtract the Age from the Reference Year",
          description:
          "• Every complete 365-day (1-year) cycle adds 1 year to a person's age.\n"
              "• Subtracting $age years from $refYear gives \$$refYear - $age = $birthYear\$.",
          mathLinesLaTeX: [box],
        ),
      ],
      canvasData: ModularAppCanvasData(
        visualType: 3,
        headerLaTeX: "\\text{Annual Age Cycle: Born in } \\mathbf{$birthYear}",
        subHeaderLaTeX: "$refYear - $age = \\mathbf{$birthYear}",
        card1Title: "Reference Year",
        card1LaTeX: "$refYear",
        card2Title: "Age",
        card2LaTeX: "$age \\text{ yrs}",
        card3Title: "Birth Year",
        card3LaTeX: "\\mathbf{$birthYear}",
        mainBoxLaTeX: box,
        bottomSummaryLaTeX: "\\therefore \\; \\text{Born in the year } \\mathbf{$birthYear}",
      ),
    );
  }
}