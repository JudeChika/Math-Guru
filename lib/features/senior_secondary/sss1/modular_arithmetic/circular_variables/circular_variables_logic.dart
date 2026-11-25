import 'circular_variables_models.dart';

class CircularVariablesLogic {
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

  // ===========================================================================
  // CURATED PRACTICE & EXAM PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<CircularVarPreset> examPresets = [
    CircularVarPreset(
      chipLabel: "Clock Arithmetic: 6 hours after 7:00 a.m.",
      mode: 0,
      input1: "7",
      input2: "a.m.",
      input3: "6",
    ),
    CircularVarPreset(
      chipLabel: "Clock Arithmetic: 14 hours after 7:00 a.m.",
      mode: 0,
      input1: "7",
      input2: "a.m.",
      input3: "14",
    ),
    CircularVarPreset(
      chipLabel: "Clock Arithmetic: 20 hours after 7:00 a.m.",
      mode: 0,
      input1: "7",
      input2: "a.m.",
      input3: "20",
    ),
    CircularVarPreset(
      chipLabel: "Days of Week: 18 days after Sunday",
      mode: 1,
      input1: "Sunday",
      input2: "18",
    ),
    CircularVarPreset(
      chipLabel: "Days of Week: 24 days after Sunday",
      mode: 1,
      input1: "Sunday",
      input2: "24",
    ),
    CircularVarPreset(
      chipLabel: "Modulo Elements: Integers in mod 6",
      mode: 2,
      input1: "6",
    ),
    CircularVarPreset(
      chipLabel: "Modulo Elements: Integers in mod 12",
      mode: 2,
      input1: "12",
    ),
    CircularVarPreset(
      chipLabel: "Simplify Modulo: 26 (mod 7)",
      mode: 3,
      input1: "26",
      input2: "",
      input3: "7",
    ),
    CircularVarPreset(
      chipLabel: "Simplify Modulo: 128 (mod 12)",
      mode: 3,
      input1: "128",
      input2: "",
      input3: "12",
    ),
    CircularVarPreset(
      chipLabel: "Compare Pair (Congruent): 26 and 74 (mod 12)",
      mode: 3,
      input1: "26",
      input2: "74",
      input3: "12",
    ),
    CircularVarPreset(
      chipLabel: "Compare Pair (Not Congruent): 47 and 56 (mod 13)",
      mode: 3,
      input1: "47",
      input2: "56",
      input3: "13",
    ),
    CircularVarPreset(
      chipLabel: "Compare Pair: 29 and 69 (mod 5)",
      mode: 3,
      input1: "29",
      input2: "69",
      input3: "5",
    ),
  ];

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static CircularVarResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String input3 = '',
  }) {
    try {
      if (mode == 0) {
        return _solveClockArithmetic(input1, input2, input3);
      } else if (mode == 1) {
        return _solveDayOfWeek(input1, input2);
      } else if (mode == 2) {
        return _solveModuloSet(input1);
      } else {
        return _solveSimplifyOrCompare(input1, input2, input3);
      }
    } catch (e) {
      return CircularVarResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: 12-HOUR CLOCK ARITHMETIC (EXPLICIT a.m. / p.m. FLIP TRACKING)
  // ===========================================================================
  static CircularVarResult _solveClockArithmetic(
      String startHourStr,
      String startPeriodRaw,
      String hoursElapsedStr,
      ) {
    final int? startHour = int.tryParse(startHourStr.trim());
    if (startHour == null || startHour < 1 || startHour > 12) {
      throw const FormatException(
        'Please enter a valid starting clock hour between 1 and 12.',
      );
    }
    final int? elapsed = int.tryParse(hoursElapsedStr.trim());
    if (elapsed == null) {
      throw const FormatException(
        'Please enter a whole number of hours elapsed (e.g. 6, 14, or 20; negative for earlier).',
      );
    }

    final bool startIsPm = startPeriodRaw.toLowerCase().contains('p');
    final String startPeriod = startIsPm ? 'p.m.' : 'a.m.';

    // Convert to 24-hour clock reference (0..23) so a.m./p.m. tracking is 100% mathematically exact!
    final int start24 = (startHour % 12) + (startIsPm ? 12 : 0);
    final int rawSum12 = startHour + elapsed;

    // 24-hour arithmetic for exact a.m./p.m.
    final int end24 = ((start24 + elapsed) % 24 + 24) % 24;
    final bool endIsPm = end24 >= 12;
    final String endPeriod = endIsPm ? 'p.m.' : 'a.m.';
    final int endHour12 = end24 % 12 == 0 ? 12 : end24 % 12;

    // Decompose rawSum12 into multiples of 12 (matching textbook style: e.g. 7 + 20 = 27 = 24 + 3 = 3:00 a.m.)
    final int full12Cycles = (startHour % 12 + elapsed) >= 0
        ? (startHour % 12 + elapsed) ~/ 12
        : -((( -(startHour % 12 + elapsed) - 1) ~/ 12) + 1);
    final int rem12 = ((rawSum12 % 12) + 12) % 12;
    final int displayRem = rem12 == 0 ? 12 : rem12;
    final int mult12 = full12Cycles.abs() * 12;

    final String startTimeStr = '$startHour:00 $startPeriod';
    final String endTimeStr = '$endHour12:00 $endPeriod';
    final String directionWord = elapsed >= 0 ? 'later' : 'earlier';
    final int absElapsed = elapsed.abs();

    final int flips = full12Cycles.abs();
    final String flipExplanationLaTeX = flips == 0
        ? "\\text{No 12-hour boundary crossed} \\implies \\text{stays } \\mathbf{\\text{$endPeriod}}"
        : "\\text{Crossed } $flips \\text{ half-day (12-hour) cycle(s) } (${flips.isOdd ? '\\text{odd flips: $startPeriod} \\to \\text{$endPeriod}' : '\\text{even flips: stays $endPeriod}'})";

    final List<String> workings = [
      "\\textbf{Problem: Find the time } $absElapsed \\textbf{ hours $directionWord than } $startTimeStr",
      "",
      "\\textbf{Step 1: Add the Elapsed Hours to the Reference Hour (Modulo 12)}",
      "\\text{Reference time} = $startTimeStr, \\quad \\text{Change} = ${elapsed >= 0 ? '+' : ''}$elapsed \\text{ hours}",
      "\\text{Total hours} = $startHour ${elapsed >= 0 ? '+' : '-'} $absElapsed = \\mathbf{$rawSum12 \\text{ hours}}",
      "",
      "\\textbf{Step 2: Divide by 12 to Separate Complete Half-Day Cycles}",
      if (rawSum12 >= 12)
        "$rawSum12 = ${rawSum12 ~/ 12} \\times 12 + ${rawSum12 % 12} = ${(rawSum12 ~/ 12) * 12} + ${rawSum12 % 12}"
      else
        "$rawSum12 \\equiv $displayRem \\pmod{12}",
      "\\text{Clock hand points to: } \\mathbf{$endHour12\\text{:00}}",
      "",
      "\\textbf{Step 3: Track a.m. / p.m. Transitions (Every 12 Hours Flips a.m. } \\leftrightarrow \\textbf{ p.m.)}",
      flipExplanationLaTeX,
      "\\therefore \\; \\text{New Time} = \\mathbf{\\text{$endTimeStr}}",
    ];

    final List<CircularVarStep> steps = [
      CircularVarStep(
        title: "Step 1: Combine the Reference Hour and Elapsed Hours",
        description:
        "• A standard clock face is a cyclic variable of modulus 12.\n"
            "• Starting from $startTimeStr, compute \$$startHour ${elapsed >= 0 ? '+' : '-'} $absElapsed = $rawSum12\$ hours.",
        mathLinesLaTeX: [
          "$startHour ${elapsed >= 0 ? '+' : '-'} $absElapsed = \\mathbf{$rawSum12 \\text{ hours}}",
        ],
      ),
      CircularVarStep(
        title: "Step 2: Reduce Modulo 12 (Remove Full 12-Hour Revolutions)",
        description:
        "• Every complete 12-hour revolution returns the hour hand to the exact same position on the clock face.\n"
            "• Dividing by 12 leaves hour \$$endHour12\$ (since \$${rawSum12} \\equiv $rem12 \\pmod{12}\$, and remainder 0 on a clock is 12:00).",
        mathLinesLaTeX: [
          if (mult12 > 0) "$rawSum12 = $mult12 + ${rawSum12 - mult12}",
          "\\text{Clock reading} = \\mathbf{$endHour12\\text{:00}}",
        ],
      ),
      CircularVarStep(
        title: "Step 3: Determine Whether It Is a.m. or p.m.",
        description:
        "• Each 12-hour crossing toggles between a.m. and p.m. (an odd number of crossings flips it; an even number keeps it the same).\n"
            "• Here, $flips half-day crossing(s) occur, so $startPeriod becomes $endPeriod.",
        mathLinesLaTeX: [
          flipExplanationLaTeX,
          "\\therefore \\; \\text{Time $absElapsed hours $directionWord} = \\mathbf{\\text{$endTimeStr}}",
        ],
      ),
    ];

    return CircularVarResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Reference Time": "\\text{$startTimeStr}",
        "Hours Elapsed": "${elapsed >= 0 ? '+' : ''}$elapsed \\text{ hrs}",
        "New Clock Time": "\\mathbf{\\text{$endTimeStr}}",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: CircularVarCanvasData(
        visualType: 0,
        startIndex: startHour,
        endIndex: endHour12,
        startLabel: startTimeStr,
        endLabel: endTimeStr,
        stepsMoved: elapsed,
        headerLaTeX:
        "\\text{Clock Arithmetic (Mod 12): } $startTimeStr ${elapsed >= 0 ? '+' : '-'} $absElapsed \\text{ hrs}",
        subHeaderLaTeX:
        "$startHour ${elapsed >= 0 ? '+' : '-'} $absElapsed = $rawSum12 \\implies \\mathbf{\\text{$endTimeStr}}",
        card1Title: "Start Time",
        card1LaTeX: "\\text{$startTimeStr}",
        card2Title: "12-Hr Cycles",
        card2LaTeX: "$flips \\text{ flip(s)}",
        card3Title: "Final Time",
        card3LaTeX: "\\mathbf{\\text{$endTimeStr}}",
        bottomSummaryLaTeX:
        "\\therefore \\; $absElapsed \\text{ hours $directionWord than $startTimeStr is } \\mathbf{\\text{$endTimeStr}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: DAYS OF THE WEEK CYCLIC WHEEL (MODULO 7)
  // ===========================================================================
  static CircularVarResult _solveDayOfWeek(String refDayRaw, String daysStr) {
    final int refIdx = weekDays.indexWhere(
          (d) => d.toLowerCase() == refDayRaw.trim().toLowerCase(),
    );
    if (refIdx == -1) {
      throw const FormatException('Please select a valid reference day of the week.');
    }

    final int? days = int.tryParse(daysStr.trim());
    if (days == null) {
      throw const FormatException(
        'Please enter a whole number of days (e.g. 6, 18, 24, or -5).',
      );
    }

    final int fullWeeks = days ~/ 7;
    final int rem = ((days % 7) + 7) % 7;
    final int endIdx = (refIdx + rem) % 7;

    final String refDay = weekDays[refIdx];
    final String endDay = weekDays[endIdx];
    final String dirWord = days >= 0 ? 'after' : 'before';
    final int absDays = days.abs();

    // Build explicit day-by-day counting chain for the remainder steps
    final List<String> countChain = [refDay];
    for (int s = 1; s <= rem; s++) {
      countChain.add(weekDays[(refIdx + s) % 7]);
    }

    final List<String> workings = [
      "\\textbf{Problem: Find the day } $absDays \\textbf{ days $dirWord $refDay (Modulo 7)}",
      "",
      "\\textbf{Step 1: Divide the Number of Days by 7 (Days in One Week)}",
      "$days = 7($fullWeeks) + ${days - 7 * fullWeeks}",
      "\\text{Least non-negative remainder modulo 7: } $days \\equiv \\mathbf{$rem} \\pmod 7",
      "",
      "\\textbf{Step 2: Count Forward $rem Day(s) Around the 7-Day Wheel from $refDay}",
      "\\text{Every complete week of 7 days returns to $refDay.}",
      "\\text{Counting $rem step(s) forward: } ${countChain.map((d) => '\\text{$d}').join(' \\to ')}",
      "\\therefore \\; $absDays \\text{ days $dirWord $refDay is } \\mathbf{\\text{$endDay}}",
    ];

    final List<CircularVarStep> steps = [
      CircularVarStep(
        title: "Step 1: Express $days Days in Terms of Complete 7-Day Weeks",
        description:
        "• A week is a circular variable with 7 days (modulus 7).\n"
            "• Divide $days by 7: \$$days = 7($fullWeeks) + ${days - 7 * fullWeeks}\$, leaving remainder \$$rem\$ (mod 7).",
        mathLinesLaTeX: [
          "$days = 7($fullWeeks) + ${days - 7 * fullWeeks} \\equiv \\mathbf{$rem} \\pmod 7",
        ],
      ),
      CircularVarStep(
        title: "Step 2: Move $rem Step(s) Around the Week Wheel from $refDay",
        description:
        "• Full weeks bring us straight back to $refDay, so we only move $rem day(s) forward: ${countChain.join(' → ')}.",
        mathLinesLaTeX: [
          "${countChain.map((d) => '\\text{$d}').join(' \\to ')}",
          "\\therefore \\; \\mathbf{\\text{$endDay}}",
        ],
      ),
    ];

    return CircularVarResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Reference Day": "\\text{$refDay}",
        "Remainder (mod 7)": "$days \\equiv \\mathbf{$rem} \\pmod 7",
        "Target Day": "\\mathbf{\\text{$endDay}}",
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: CircularVarCanvasData(
        visualType: 1,
        startIndex: refIdx,
        endIndex: endIdx,
        startLabel: refDay,
        endLabel: endDay,
        stepsMoved: rem,
        headerLaTeX: "\\text{Week Cycle (Mod 7): } $absDays \\text{ days $dirWord $refDay}",
        subHeaderLaTeX: "$days = 7($fullWeeks) + ${days - 7 * fullWeeks} \\implies \\text{Move $rem step(s)} \\implies \\mathbf{\\text{$endDay}}",
        card1Title: "Start Day",
        card1LaTeX: "\\text{$refDay}",
        card2Title: "Complete Weeks",
        card2LaTeX: "${fullWeeks.abs()} \\text{ wk(s)}",
        card3Title: "Landing Day",
        card3LaTeX: "\\mathbf{\\text{$endDay}}",
        bottomSummaryLaTeX:
        "\\therefore \\; $absDays \\text{ days $dirWord $refDay is } \\mathbf{\\text{$endDay}}",
      ),
    );
  }

  // ===========================================================================
  // MODE 2: SET OF INTEGERS IN MODULO m (Z_m) & EQUIVALENCE CLASSES
  // ===========================================================================
  static CircularVarResult _solveModuloSet(String modStr) {
    final int? m = int.tryParse(modStr.trim());
    if (m == null || m < 2 || m > 30) {
      throw const FormatException(
        'Please enter a valid modulus between 2 and 30 (e.g. 5, 6, 7, 10, or 12).',
      );
    }

    final List<int> elements = List.generate(m, (i) => i);
    final String setStr = "\\{${elements.join(', \\; ')}\\}";

    // Show equivalence classes for the first few residues
    final int sampleCount = m < 5 ? m : 4;
    final List<String> equivRows = [];
    for (int r = 0; r < sampleCount; r++) {
      final List<int> members = [r, r + m, r + 2 * m, r + 3 * m];
      equivRows.add(
        "\\mathbf{$r} & ${members.join(', \\; ')}, \\dots \\\\ \\hline ",
      );
    }

    final String tableLaTeX =
        "\\begin{array}{|c|l|} \\hline "
        "\\textbf{Remainder (mod $m)} & \\textbf{Equivalent / Congruent Integers} \\\\ \\hline "
        "${equivRows.join()}"
        "\\end{array}";

    return CircularVarResult(
      mode: 2,
      finalAnswersLaTeX: {
        "Modulus (m)": "$m",
        "Number of Elements": "$m \\text{ remainders}",
        "Integers in mod $m": "\\mathbf{$setStr}",
      },
      workingsLaTeX: [
        "\\textbf{Find the Set of Integers (Elements) in Modulo $m}",
        "\\text{When any integer is divided by $m\$, the only possible remainders are whole numbers from } 0 \\text{ to } ($m - 1).",
        "\\{\\text{Integers in mod } $m\\} = \\mathbb{Z}_{$m} = \\mathbf{$setStr}",
        "",
        "\\textbf{Examples of Equivalent (Congruent) Integers in Modulo $m:}",
        tableLaTeX,
      ],
      steps: [
        CircularVarStep(
          title: "Step 1: Apply the Division Remainder Rule for Modulus $m",
          description:
          "• Modular arithmetic represents any integer by its remainder when divided by a fixed positive integer called the modulus (\$m = $m\$).\n"
              "• Every possible remainder \$r\$ satisfies \$0 \\le r < $m\$ (from 0 up to \$${m - 1}\$).",
          mathLinesLaTeX: [
            "\\{\\text{Integers in mod } $m\\} = \\mathbf{$setStr}",
          ],
        ),
        CircularVarStep(
          title: "Step 2: Understand Equivalent & Congruent Integers",
          description:
          "• Two integers are congruent modulo $m\$ when they leave the exact same remainder after dividing by $m\$ (adding or subtracting multiples of $m\$ stays in the same class).",
          mathLinesLaTeX: [tableLaTeX],
        ),
      ],
      canvasData: CircularVarCanvasData(
        visualType: 2,
        headerLaTeX: "\\text{Set of Integers in Modulo } $m \\; (\\mathbb{Z}_{$m})",
        subHeaderLaTeX: "\\text{All possible remainders when dividing by } $m: \\; 0 \\le r \\le ${m - 1}",
        card1Title: "Modulus",
        card1LaTeX: "m = $m",
        card2Title: "Smallest / Largest",
        card2LaTeX: "0 \\text{ to } ${m - 1}",
        card3Title: "Total Elements",
        card3LaTeX: "$m",
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX: "\\{\\text{Integers in mod } $m\\} = \\mathbf{$setStr}",
      ),
    );
  }

  // ===========================================================================
  // MODE 3: SIMPLIFY a (mod m) OR COMPARE TWO INTEGERS a AND b (mod m)
  // ===========================================================================
  static CircularVarResult _solveSimplifyOrCompare(
      String num1Str,
      String num2Str,
      String modStr,
      ) {
    final int? m = int.tryParse(modStr.trim());
    if (m == null || m < 2) {
      throw const FormatException(
        'Please enter a valid positive modulus m ≥ 2 (e.g. 5, 7, 9, or 12).',
      );
    }

    final int? a = int.tryParse(num1Str.trim());
    if (a == null) {
      throw const FormatException('Please enter a valid integer to simplify.');
    }

    int modPos(int x, int mod) => ((x % mod) + mod) % mod;
    int floorDiv(int x, int mod) => (x - modPos(x, mod)) ~/ mod;

    final int remA = modPos(a, m);
    final int qA = floorDiv(a, m);

    // Single number simplification
    if (num2Str.trim().isEmpty) {
      final String tableLaTeX =
          "\\begin{array}{|l|c|} \\hline "
          "\\textbf{Division Statement} & $a = ($qA \\times $m) + \\mathbf{$remA} \\\\ \\hline "
          "\\textbf{Quotient (Complete Cycles)} & $qA \\\\ \\hline "
          "\\textbf{Remainder (Modular Value)} & \\mathbf{$remA \\pmod{$m}} \\\\ \\hline "
          "\\end{array}";

      return CircularVarResult(
        mode: 3,
        finalAnswersLaTeX: {
          "Given": "$a \\pmod{$m}",
          "Division Form": "$a = $qA \\times $m + $remA",
          "Simplified Value": "\\mathbf{$remA \\pmod{$m}}",
        },
        workingsLaTeX: [
          "\\textbf{Problem: Simplify } $a \\pmod{$m}",
          "",
          "\\textbf{Step 1: Divide } $a \\textbf{ by the Modulus } $m",
          "$a \\div $m = $qA \\text{ remainder } \\mathbf{$remA}",
          "$a = ($qA \\times $m) + $remA = ${qA * m} + $remA",
          "",
          "\\textbf{Step 2: Write the Least Non-Negative Remainder}",
          "\\therefore \\; $a \\equiv \\mathbf{$remA \\pmod{$m}}",
        ],
        steps: [
          CircularVarStep(
            title: "Step 1: Divide $a by $m to Find the Quotient and Remainder",
            description:
            "• Find how many complete groups of $m fit into $a: \$$qA \\times $m = ${qA * m}\$.\n"
                "• Subtract to find the remainder: \$$a - ${qA * m} = $remA\$.",
            mathLinesLaTeX: [
              "$a = ($qA \\times $m) + $remA",
            ],
          ),
          CircularVarStep(
            title: "Step 2: State the Modular Equivalent",
            description:
            "• Since \$0 \\le $remA < $m\$, the simplified value is \$$remA \\pmod{$m}\$.",
            mathLinesLaTeX: [
              "\\therefore \\; $a \\equiv \\mathbf{$remA \\pmod{$m}}",
            ],
          ),
        ],
        canvasData: CircularVarCanvasData(
          visualType: 2,
          headerLaTeX: "\\text{Modular Simplification: } $a \\pmod{$m}",
          subHeaderLaTeX: "$a = $qA \\times $m + $remA \\implies \\mathbf{$remA \\pmod{$m}}",
          card1Title: "Integer",
          card1LaTeX: "$a",
          card2Title: "Modulus",
          card2LaTeX: "$m",
          card3Title: "Remainder",
          card3LaTeX: "\\mathbf{$remA \\pmod{$m}}",
          mainBoxLaTeX: tableLaTeX,
          bottomSummaryLaTeX: "\\therefore \\; $a \\equiv \\mathbf{$remA \\pmod{$m}}",
        ),
      );
    }

    // Compare Pair of Integers a and b (mod m)
    final int? b = int.tryParse(num2Str.trim());
    if (b == null) {
      throw const FormatException('Second value must be a valid integer.');
    }

    final int remB = modPos(b, m);
    final int qB = floorDiv(b, m);
    final bool areCongruent = remA == remB;
    final int diff = (a - b).abs();

    final String compTableLaTeX =
        "\\begin{array}{|c|c|c|} \\hline "
        "\\textbf{Number} & \\textbf{Division by } $m & \\textbf{Remainder (mod $m)} \\\\ \\hline "
        "$a & $a = ($qA \\times $m) + $remA & \\mathbf{$remA} \\\\ \\hline "
        "$b & $b = ($qB \\times $m) + $remB & \\mathbf{$remB} \\\\ \\hline "
        "\\end{array}";

    final String verdictLaTeX = areCongruent
        ? "$a \\equiv $b \\pmod{$m} \\quad (\\textbf{Congruent / Equivalent } \\checkmark)"
        : "$a \\not\\equiv $b \\pmod{$m} \\quad (\\textbf{Not Congruent } \\times)";

    return CircularVarResult(
      mode: 3,
      finalAnswersLaTeX: {
        "$a (mod $m)": "$remA \\pmod{$m}",
        "$b (mod $m)": "$remB \\pmod{$m}",
        "Comparison Verdict": areCongruent
            ? "\\mathbf{\\text{Congruent (Equivalent)}}"
            : "\\mathbf{\\text{Not Congruent}}",
      },
      workingsLaTeX: [
        "\\textbf{Problem: Compare } $a \\textbf{ and } $b \\pmod{$m}",
        "",
        "\\textbf{Step 1: Reduce Both Numbers Modulo $m}",
        "\\bullet \\; $a = ($qA \\times $m) + $remA \\equiv \\mathbf{$remA} \\pmod{$m}",
        "\\bullet \\; $b = ($qB \\times $m) + $remB \\equiv \\mathbf{$remB} \\pmod{$m}",
        compTableLaTeX,
        "",
        "\\textbf{Step 2: Difference Check (Alternative Test)}",
        "|$a - $b| = $diff; \\quad $diff \\div $m = ${diff ~/ m} \\text{ rem } ${diff % m} \\; (${diff % m == 0 ? '\\text{divisible by $m}' : '\\text{not divisible by $m}'})",
        "",
        "\\textbf{Step 3: Conclusion}",
        verdictLaTeX,
      ],
      steps: [
        CircularVarStep(
          title: "Step 1: Find the Remainder of Each Integer Modulo $m",
          description:
          "• Divide both $a and $b by $m:\n"
              "• \$$a = ($qA \\times $m) + $remA \\implies $a \\equiv $remA \\pmod{$m}\$.\n"
              "• \$$b = ($qB \\times $m) + $remB \\implies $b \\equiv $remB \\pmod{$m}\$.",
          mathLinesLaTeX: [compTableLaTeX],
        ),
        CircularVarStep(
          title: "Step 2: Compare Their Remainders & Check Their Difference",
          description: areCongruent
              ? "• Both numbers leave the exact same remainder ($remA), and their difference (\$$diff\$) is exactly divisible by $m\$. Therefore they are CONGRUENT (equivalent) modulo $m\$."
              : "• Their remainders are different (\$$remA \\ne $remB\$), and their difference (\$$diff\$) is not divisible by $m\$. Therefore they are NOT congruent modulo $m\$.",
          mathLinesLaTeX: [verdictLaTeX],
        ),
      ],
      canvasData: CircularVarCanvasData(
        visualType: 2,
        headerLaTeX: "\\text{Congruence Comparison: } $a \\text{ and } $b \\pmod{$m}",
        subHeaderLaTeX: verdictLaTeX,
        card1Title: "$a (mod $m)",
        card1LaTeX: "\\mathbf{$remA}",
        card2Title: "$b (mod $m)",
        card2LaTeX: "\\mathbf{$remB}",
        card3Title: "Verdict",
        card3LaTeX: areCongruent
            ? "\\mathbf{\\text{Congruent } \\checkmark}"
            : "\\mathbf{\\text{Not Equal } \\times}",
        mainBoxLaTeX: compTableLaTeX,
        bottomSummaryLaTeX: verdictLaTeX,
      ),
    );
  }
}