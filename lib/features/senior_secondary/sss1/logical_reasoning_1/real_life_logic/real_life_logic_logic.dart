import 'real_life_logic_models.dart';

class RealLifeLogicLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC REAL-LIFE LOGIC PRESETS (No direct textbook page refs)
  // ===========================================================================
  static const List<RealLifeLogicPreset> examPresets = [
    // Mode 0: Elimination Grids
    RealLifeLogicPreset(
      chipLabel: "Pizza Puzzle (3 Options): Badrat, Oyindamola & Tolani",
      mode: 0,
      people: ['Badrat', 'Oyindamola', 'Tolani'],
      items: ['Pepperoni', 'Cheese', 'Sausage'],
      grid: [
        [true, true, false], // Badrat: double letters -> Pe(pp)eroni, Ch(ee)se
        [true, false, true], // Oyindamola: no heavy dairy -> no Cheese
        [true, true, true], // Tolani: settles for whatever is left
      ],
      clues: [
        'Badrat only eats pizza spelled with a double letter (Pe-pp-eroni ✓, Ch-ee-se ✓, Sausage ✗).',
        'Oyindamola cannot eat anything with too much dairy (Cheese ✗).',
        'Tolani will settle for whatever kind is left (all 3 allowed ✓).',
      ],
      distinctChoices: true,
    ),
    RealLifeLogicPreset(
      chipLabel: "School Electives (Unique Solution): Chidi, Zainab & Tunde",
      mode: 0,
      people: ['Chidi', 'Zainab', 'Tunde'],
      items: ['Physics', 'Economics', 'Fine Art'],
      grid: [
        [true, false, false], // Chidi only takes Physics
        [true, true, false], // Zainab does not take Fine Art
        [true, true, true], // Tunde takes whichever subject remains
      ],
      clues: [
        'Chidi wants to study Engineering and must pick Physics (only Physics ✓).',
        'Zainab is not enrolled in Fine Art (Fine Art ✗).',
        'Tunde is open to any remaining elective (all 3 allowed ✓).',
      ],
      distinctChoices: true,
    ),
    RealLifeLogicPreset(
      chipLabel: "Sports Events (2 Options): Bola, Musa & Ngozi",
      mode: 0,
      people: ['Bola', 'Musa', 'Ngozi'],
      items: ['100m Sprint', 'High Jump', 'Shot Put'],
      grid: [
        [true, true, false], // Bola avoids Shot Put
        [false, true, true], // Musa does not run 100m Sprint
        [true, false, true], // Ngozi does not do High Jump
      ],
      clues: [
        'Bola does not compete in Shot Put (Shot Put ✗).',
        'Musa is not a sprinter (100m Sprint ✗).',
        'Ngozi avoids High Jump (High Jump ✗).',
      ],
      distinctChoices: true,
    ),
    RealLifeLogicPreset(
      chipLabel: "Contradiction Grid (0 Options): Spot an Impossible Puzzle",
      mode: 0,
      people: ['Ada', 'Emeka', 'Sadiq'],
      items: ['Jollof', 'Fried Rice', 'Pounded Yam'],
      grid: [
        [true, false, false], // Ada only wants Jollof
        [true, false, false], // Emeka ALSO only wants Jollof -> Clash!
        [true, true, true],
      ],
      clues: [
        'Ada eats only Jollof (only Jollof ✓).',
        'Emeka also insists on eating only Jollof (only Jollof ✓).',
        'Sadiq accepts any remaining meal — but Ada & Emeka clash under distinct choices!',
      ],
      distinctChoices: true,
    ),

    // Mode 1: Deductive Syllogisms (From p. 123 & WAEC Real-Life Logic!)
    RealLifeLogicPreset(
      chipLabel: "Valid Syllogism: Science Students → Further Maths (Adewuyi)",
      mode: 1,
      isAllRule: true,
      groupA: "Science students",
      groupB: "Further Maths students",
      subjectX: "Adewuyi",
      premise2Key: "isA",
      conclusionKey: "isB",
    ),
    RealLifeLogicPreset(
      chipLabel: "Fallacy Trap!: No Medical Doctor Is Wealthy (Chief Adesanya)",
      mode: 1,
      isAllRule: false,
      groupA: "Medical doctors",
      groupB: "Wealthy people",
      subjectX: "Chief Adesanya",
      premise2Key: "notA",
      conclusionKey: "isB",
    ),
    RealLifeLogicPreset(
      chipLabel: "Valid Math Logic: Multiples of 4 → Even Numbers (28)",
      mode: 1,
      isAllRule: true,
      groupA: "Multiples of 4",
      groupB: "Even numbers",
      subjectX: "28",
      premise2Key: "isA",
      conclusionKey: "isB",
    ),
    RealLifeLogicPreset(
      chipLabel: "Valid Prime Logic: Primes > 2 → Odd Numbers (17)",
      mode: 1,
      isAllRule: true,
      groupA: "Primes greater than 2",
      groupB: "Odd numbers",
      subjectX: "17",
      premise2Key: "isA",
      conclusionKey: "isB",
    ),
    RealLifeLogicPreset(
      chipLabel: "Valid Modus Tollens: All Squares Are Rectangles (Not a Rectangle)",
      mode: 1,
      isAllRule: true,
      groupA: "Squares",
      groupB: "Rectangles",
      subjectX: "Shape K",
      premise2Key: "notB",
      conclusionKey: "notA",
    ),
    RealLifeLogicPreset(
      chipLabel: "Converse Fallacy: All Dogs Are Animals (Whiskers Is an Animal)",
      mode: 1,
      isAllRule: true,
      groupA: "Dogs",
      groupB: "Animals",
      subjectX: "Whiskers",
      premise2Key: "isB",
      conclusionKey: "isA",
    ),
    RealLifeLogicPreset(
      chipLabel: "Valid Disjoint Rule: No Reptile Is a Mammal (Lizard)",
      mode: 1,
      isAllRule: false,
      groupA: "Reptiles",
      groupB: "Mammals",
      subjectX: "A lizard",
      premise2Key: "isA",
      conclusionKey: "notB",
    ),
  ];

  static String _esc(String s) {
    return s
        .replaceAll('\\', '')
        .replaceAll('{', '\\{')
        .replaceAll('}', '\\}')
        .replaceAll('%', '\\%')
        .replaceAll('&', '\\&')
        .replaceAll('_', '\\_')
        .replaceAll('#', '\\#');
  }

  static String _buildGridLatex(
      List<String> people,
      List<String> items,
      List<List<bool>> grid,
      ) {
    final StringBuffer sb = StringBuffer();
    sb.write('\\begin{array}{|l|c|c|c|} \\hline ');
    sb.write(
      '\\textbf{Person} & ${items.map((it) => '\\textbf{${_esc(it)}}').join(' & ')} \\\\ \\hline ',
    );
    for (int r = 0; r < people.length; r++) {
      final String rowCells = List.generate(
        items.length,
            (c) => grid[r][c] ? '\\mathbf{\\checkmark}' : '\\times',
      ).join(' & ');
      sb.write('\\text{${_esc(people[r])}} & $rowCells \\\\ \\hline ');
    }
    sb.write('\\end{array}');
    return sb.toString();
  }

  // ===========================================================================
  // MODE 0: 3×3 LOGIC ELIMINATION GRID & "IF... THEN..." BRANCHING SOLVER
  // ===========================================================================
  static RealLifeLogicResult solveEliminationGrid({
    required List<String> peopleRaw,
    required List<String> itemsRaw,
    required List<List<bool>> allowedGrid,
    List<String> cluesRaw = const [],
    bool distinctChoices = true,
  }) {
    try {
      if (peopleRaw.length != 3 ||
          itemsRaw.length != 3 ||
          allowedGrid.length != 3 ||
          allowedGrid.any((r) => r.length != 3)) {
        throw const FormatException(
          'Please provide exactly 3 people and 3 options for the 3×3 Logic Elimination Grid.',
        );
      }

      final List<String> people = List.generate(
        3,
            (i) => peopleRaw[i].trim().isEmpty ? 'Person ${i + 1}' : peopleRaw[i].trim(),
      );
      final List<String> items = List.generate(
        3,
            (i) => itemsRaw[i].trim().isEmpty ? 'Option ${i + 1}' : itemsRaw[i].trim(),
      );

      // Compute allowed option counts per person to pick "Best Clue First" (most restricted!)
      final List<int> counts = List.generate(
        3,
            (r) => allowedGrid[r].where((v) => v).length,
      );
      final List<int> order = [0, 1, 2]
        ..sort((a, b) => counts[a].compareTo(counts[b]));
      final int bestFirst = order[0];
      final int secondIdx = order[1];
      final int thirdIdx = order[2];

      // Backtrack in order of most restricted -> least restricted to find ALL valid assignments!
      final List<List<int>> validAssignments = [];
      final List<int> current = [-1, -1, -1];
      final List<String> branchTraceLines = [];
      final StringBuffer branchNarrative = StringBuffer();

      void search(int depth) {
        if (depth == 3) {
          validAssignments.add(List<int>.from(current));
          return;
        }
        final int pIdx = order[depth];
        for (int c = 0; c < 3; c++) {
          if (!allowedGrid[pIdx][c]) continue;
          if (distinctChoices && current.contains(c)) continue;
          current[pIdx] = c;
          search(depth + 1);
          current[pIdx] = -1;
        }
      }

      search(0);

      // Build explicit "IF ... THEN ..." narrative tracing each choice of the most restricted person!
      int optionCounter = 0;
      if (counts[bestFirst] == 0) {
        branchNarrative.write(
          '• **Immediate Contradiction!** **${people[bestFirst]}** has **0 allowed choices** (every box in their row is marked ✗), so NO solution can exist!',
        );
        branchTraceLines.add(
          '\\text{${_esc(people[bestFirst])} has } 0 \\text{ allowed choices } \\implies \\mathbf{\\text{Impossible (0 Options)}}',
        );
      } else {
        for (int c1 = 0; c1 < 3; c1++) {
          if (!allowedGrid[bestFirst][c1]) continue;
          final List<int> c2Avail = [];
          for (int c2 = 0; c2 < 3; c2++) {
            if (!allowedGrid[secondIdx][c2]) continue;
            if (distinctChoices && c2 == c1) continue;
            c2Avail.add(c2);
          }

          if (c2Avail.isEmpty) {
            branchNarrative.write(
              '• **IF** **${people[bestFirst]}** chooses **${items[c1]}**, **THEN** **${people[secondIdx]}** has **NO** allowed option left → **Dead End ✗**!\n',
            );
            branchTraceLines.add(
              '\\text{If ${_esc(people[bestFirst])} = ${_esc(items[c1])} } \\implies \\text{${_esc(people[secondIdx])} has no choice (Dead End } \\times\\text{)}',
            );
          } else {
            for (final int c2 in c2Avail) {
              final List<int> c3Avail = [];
              for (int c3 = 0; c3 < 3; c3++) {
                if (!allowedGrid[thirdIdx][c3]) continue;
                if (distinctChoices && (c3 == c1 || c3 == c2)) continue;
                c3Avail.add(c3);
              }
              if (c3Avail.isEmpty) {
                branchNarrative.write(
                  '• **IF** **${people[bestFirst]}** picks **${items[c1]}** and **${people[secondIdx]}** picks **${items[c2]}**, **THEN** **${people[thirdIdx]}** has **NO** allowed option left → **Dead End ✗**!\n',
                );
                branchTraceLines.add(
                  '\\text{If ${_esc(people[bestFirst])} = ${_esc(items[c1])}, ${_esc(people[secondIdx])} = ${_esc(items[c2])} } \\implies \\text{${_esc(people[thirdIdx])} blocked (} \\times\\text{)}',
                );
              } else {
                for (final int c3 in c3Avail) {
                  optionCounter++;
                  final Map<int, int> assign = {
                    bestFirst: c1,
                    secondIdx: c2,
                    thirdIdx: c3,
                  };
                  branchNarrative.write(
                    '• **Option $optionCounter:** **IF** **${people[bestFirst]}** picks **${items[c1]}**, **THEN** **${people[secondIdx]}** can pick **${items[c2]}**, which ${distinctChoices ? 'forces' : 'allows'} **${people[thirdIdx]}** to pick **${items[c3]}** ✓!\n',
                  );
                  if (optionCounter <= 9) {
                    branchTraceLines.add(
                      '\\textbf{Option $optionCounter: } \\text{${_esc(people[0])} = ${_esc(items[assign[0]!])}, \\; ${_esc(people[1])} = ${_esc(items[assign[1]!])}, \\; ${_esc(people[2])} = ${_esc(items[assign[2]!])}}',
                    );
                  }
                }
              }
            }
          }
        }
      }

      final String gridLaTeX = _buildGridLatex(people, items, allowedGrid);

      // Step 2: Explicit row-by-row clue summary
      final StringBuffer clueSummary = StringBuffer();
      final List<String> rowSummaryLines = [];
      for (int r = 0; r < 3; r++) {
        final List<String> yesItems = [];
        final List<String> noItems = [];
        for (int c = 0; c < 3; c++) {
          if (allowedGrid[r][c]) {
            yesItems.add(items[c]);
          } else {
            noItems.add(items[c]);
          }
        }
        final String customClue = (r < cluesRaw.length && cluesRaw[r].trim().isNotEmpty)
            ? ' *(${cluesRaw[r].trim()})*'
            : '';
        clueSummary.write(
          '• **${people[r]}:** Allowed = **${yesItems.isEmpty ? 'None' : yesItems.join(', ')}** (${counts[r]} ✓); Eliminated = **${noItems.isEmpty ? 'None' : noItems.join(', ')}**.$customClue\n',
        );
        rowSummaryLines.add(
          '\\text{${_esc(people[r])}: } ${counts[r]} \\text{ allowed } (${yesItems.isEmpty ? '\\text{None}' : yesItems.map((e) => '\\text{${_esc(e)}}').join(', \\; ')})',
        );
      }

      final List<RealLifeLogicStep> steps = [
        RealLifeLogicStep(
          title: 'Step 1: List the People, Choices & Rules of the Puzzle',
          description:
          '• **People:** **${people.join(', ')}**\n'
              '• **Choices:** **${items.join(', ')}**\n'
              '• **Matching Rule:** ${distinctChoices ? 'Each person MUST select a **DIFFERENT** choice (no two people can pick the same item — 1-to-1 matching!).' : 'People are allowed to pick the same item if their clues allow it.'}',
          mathLinesLaTeX: [
            '\\text{People: } \\{${people.map((e) => '\\text{${_esc(e)}}').join(', \\; ')}\\}',
            '\\text{Choices: } \\{${items.map((e) => '\\text{${_esc(e)}}').join(', \\; ')}\\}',
          ],
        ),
        RealLifeLogicStep(
          title: 'Step 2: Apply Every Clue One-by-One to Build the Elimination Grid',
          description:
          '• Put a green tick (**✓**) for every allowed option and a red cross (**✗**) for every eliminated option:\n'
              '${clueSummary.toString().trim()}',
          mathLinesLaTeX: [gridLaTeX, ...rowSummaryLines],
        ),
        RealLifeLogicStep(
          title: 'Step 3: Golden Strategy — Pick the "Best Clue First" (Most Restricted Person!)',
          description:
          '• **Why not start randomly?** In logical reasoning, NEVER start with someone who has all 3 options open! Always start with the person who has the **FEWEST checkmarks (✓)** so the puzzle narrows down immediately.\n'
              '• Comparing counts: **${people[bestFirst]}** has only **${counts[bestFirst]}** option(s), **${people[secondIdx]}** has **${counts[secondIdx]}**, and **${people[thirdIdx]}** has **${counts[thirdIdx]}**.\n'
              '• Therefore, we start our **"If... Then..."** reasoning with **${people[bestFirst]}**!',
          mathLinesLaTeX: [
            '\\text{Best order: } \\mathbf{\\text{${_esc(people[bestFirst])}}} \\; (${counts[bestFirst]}) \\longrightarrow \\text{${_esc(people[secondIdx])}} \\; (${counts[secondIdx]}) \\longrightarrow \\text{${_esc(people[thirdIdx])}} \\; (${counts[thirdIdx]})',
          ],
        ),
        RealLifeLogicStep(
          title: 'Step 4: Trace Every "If... Then..." Branch Using Process of Elimination',
          description: branchNarrative.toString().trim(),
          mathLinesLaTeX: branchTraceLines,
        ),
        RealLifeLogicStep(
          title: 'Step 5: Final Summary & Clue Verification Check',
          description: validAssignments.isEmpty
              ? '• **Result: 0 Valid Solutions!** Under the distinct-choice rule, the clues contradict each other — at least two people are forced to fight over the exact same option!'
              : '• We found **${validAssignments.length} valid option${validAssignments.length == 1 ? '' : 's'}** in total!\n'
              '• **Double-Check:** In ${validAssignments.length == 1 ? 'this solution' : 'every single option above'}, every person receives an allowed **✓** choice${distinctChoices ? ' and no two people share the same item' : ''} (`✓`).',
          mathLinesLaTeX: [
            if (validAssignments.isEmpty)
              '\\therefore \\; \\mathbf{\\text{No Valid Solution (Contradiction)}}'
            else
              '\\therefore \\; \\mathbf{${validAssignments.length} \\text{ Valid Option${validAssignments.length == 1 ? '' : 's'} Found } \\checkmark}',
          ],
        ),
      ];

      final Map<String, String> finalAnswers = {
        'Valid Options Found': '\\mathbf{${validAssignments.length}}',
        'Best Clue First': '\\text{${_esc(people[bestFirst])} (${counts[bestFirst]} ✓)}',
      };
      for (int i = 0; i < validAssignments.length && i < 3; i++) {
        final a = validAssignments[i];
        finalAnswers['Option ${i + 1}'] =
        '\\text{${_esc(people[0])}: ${_esc(items[a[0]])}, \\; ${_esc(people[1])}: ${_esc(items[a[1]])}, \\; ${_esc(people[2])}: ${_esc(items[a[2]])}}';
      }
      if (validAssignments.length > 3) {
        finalAnswers['More Options'] =
        '\\text{+ ${validAssignments.length - 3} more valid combinations}';
      }

      final List<String> workings = [
        '\\textbf{Elimination Grid (Table of Allowed Choices):}',
        gridLaTeX,
        '',
        '\\textbf{Deductive "If... Then..." Solutions (${validAssignments.length} Found):}',
        ...branchTraceLines,
      ];

      return RealLifeLogicResult(
        mode: 0,
        isSuccessVerdict: validAssignments.isNotEmpty,
        finalAnswersLaTeX: finalAnswers,
        workingsLaTeX: workings,
        steps: steps,
        canvasData: RealLifeLogicCanvasData(
          mode: 0,
          people: people,
          items: items,
          allowedGrid: allowedGrid,
          validAssignments: validAssignments,
          startPersonIdx: bestFirst,
          headerLaTeX:
          '\\text{Elimination Grid \\& "If... Then..." Branching Tree}',
          subHeaderLaTeX: validAssignments.isEmpty
              ? '\\text{Contradiction Detected: 0 valid distinct solutions!}'
              : '\\text{Start with ${_esc(people[bestFirst])} } \\implies \\mathbf{${validAssignments.length} \\text{ Valid Option${validAssignments.length == 1 ? '' : 's'}}}',
          card1Title: 'Best Clue First',
          card1LaTeX: '\\text{${_esc(people[bestFirst])}}',
          card2Title: 'Matching Rule',
          card2LaTeX: distinctChoices ? '\\text{1-to-1 Distinct}' : '\\text{Repeats OK}',
          card3Title: 'Valid Options',
          card3LaTeX: '\\mathbf{${validAssignments.length}}',
          bottomSummaryLaTeX: validAssignments.isEmpty
              ? '\\therefore \\; \\mathbf{\\text{0 Valid Solutions (Clues Contradict!)}}'
              : '\\therefore \\; \\mathbf{${validAssignments.length} \\text{ Valid Solution${validAssignments.length == 1 ? '' : 's'} Verified } \\checkmark}',
        ),
      );
    } catch (e) {
      return RealLifeLogicResult.error(
        mode: 0,
        message: e is FormatException
            ? e.message
            : 'Please check your 3×3 elimination grid inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 1: DEDUCTIVE ARGUMENT & SYLLOGISM VALIDATOR (Venn / Euler Proof!)
  // ===========================================================================
  static String _factSentence(String subj, String key, String gA, String gB) {
    switch (key) {
      case 'isA':
        return '$subj belongs to "$gA"';
      case 'notA':
        return '$subj does NOT belong to "$gA"';
      case 'isB':
        return '$subj belongs to "$gB"';
      default: // 'notB'
        return '$subj does NOT belong to "$gB"';
    }
  }

  static RealLifeLogicResult solveSyllogism({
    required bool isAllRule,
    required String groupARaw,
    required String groupBRaw,
    required String subjectXRaw,
    required String premise2Key,
    required String conclusionKey,
  }) {
    try {
      final String gA = groupARaw.trim();
      final String gB = groupBRaw.trim();
      final String subj = subjectXRaw.trim();
      if (gA.isEmpty || gB.isEmpty || subj.isEmpty) {
        throw const FormatException(
          'Please fill in Group A, Group B, and the Subject (X) to test the deductive argument!',
        );
      }

      // Regions of our Euler/Venn universe:
      // For "All A are B" (A ⊂ B):
      //   R1 = inside A (automatically inside B too!)
      //   R2 = inside B, outside A
      //   R3 = outside B (automatically outside A too!)
      //
      // For "No A is B" (A ∩ B = ∅):
      //   R1 = inside A (automatically outside B!)
      //   R2 = inside B (automatically outside A!)
      //   R3 = outside BOTH A and B!
      Set<String> allowedRegionsFor(String factKey) {
        if (isAllRule) {
          switch (factKey) {
            case 'isA':
              return {'R1'};
            case 'notA':
              return {'R2', 'R3'};
            case 'isB':
              return {'R1', 'R2'};
            default: // 'notB'
              return {'R3'};
          }
        } else {
          switch (factKey) {
            case 'isA':
              return {'R1'};
            case 'notA':
              return {'R2', 'R3'};
            case 'isB':
              return {'R2'};
            default: // 'notB'
              return {'R1', 'R3'};
          }
        }
      }

      final Set<String> premiseRegions = allowedRegionsFor(premise2Key);
      final Set<String> conclusionRegions = allowedRegionsFor(conclusionKey);

      // Argument is LOGICALLY VALID iff EVERY region permitted by Premise 2 is contained inside Conclusion!
      final Set<String> counterRegions =
      premiseRegions.difference(conclusionRegions);
      final bool isValid = counterRegions.isEmpty;

      // Also determine the exact logical name of the pattern / fallacy!
      String ruleLabel;
      String counterExplain = '';
      if (isValid) {
        if (premise2Key == conclusionKey) {
          ruleLabel = 'Direct Restatement (Trivially Valid)';
        } else if (isAllRule && premise2Key == 'isA' && conclusionKey == 'isB') {
          ruleLabel = 'Valid Deduction (Modus Ponens: A ⊂ B)';
        } else if (isAllRule && premise2Key == 'notB' && conclusionKey == 'notA') {
          ruleLabel = 'Valid Deduction (Modus Tollens: Contrapositive)';
        } else if (!isAllRule && premise2Key == 'isA' && conclusionKey == 'notB') {
          ruleLabel = 'Valid Disjoint Exclusion (A ∩ B = ∅)';
        } else {
          ruleLabel = 'Valid Disjoint Exclusion (B ∩ A = ∅)';
        }
      } else {
        if (isAllRule && premise2Key == 'isB' && conclusionKey == 'isA') {
          ruleLabel = 'Logical Fallacy (Converse Error)';
          counterExplain =
          '• **Counterexample on the Diagram!** Look at the red pin in the outer ring of **"$gB"** (inside *"$gB"* but **OUTSIDE** *"$gA"*): **$subj** can sit there — making BOTH premises 100% true while the conclusion fails!';
        } else if (isAllRule && premise2Key == 'notA' && conclusionKey == 'notB') {
          ruleLabel = 'Logical Fallacy (Inverse Error)';
          counterExplain =
          '• **Counterexample on the Diagram!** Just because **$subj** is outside **"$gA"** does NOT force **$subj** outside **"$gB"**! **$subj** could still stand inside **"$gB"** (in the ring around "$gA")!';
        } else if (!isAllRule && premise2Key == 'notA' && conclusionKey == 'isB') {
          ruleLabel = 'Logical Fallacy (False Dichotomy!)';
          counterExplain =
          '• **WATCH OUT (Classic Textbook Fallacy!):** Being **OUTSIDE "$gA"** does **NOT** automatically force **$subj** into **"$gB"**! Look at the big empty space OUTSIDE BOTH circles — **$subj** could easily stand out there (neither in "$gA" NOR in "$gB")!';
        } else if (!isAllRule && premise2Key == 'notB' && conclusionKey == 'isA') {
          ruleLabel = 'Logical Fallacy (False Dichotomy!)';
          counterExplain =
          '• **Counterexample!** Being outside **"$gB"** leaves TWO legal places for **$subj**: inside **"$gA"** OR completely outside BOTH circles! So we CANNOT conclude that **$subj** must be in **"$gA"**!';
        } else {
          ruleLabel = 'Invalid Argument (Contradicts the Diagram!)';
          counterExplain =
          '• Look at the circle diagram: the conclusion directly clashes with where Premise 2 places **$subj**!';
        }
      }

      final String p1Sentence = isAllRule
          ? 'Every / All "$gA" are "$gB".'
          : 'No "$gA" is "$gB".';
      final String p2Sentence = '${_factSentence(subj, premise2Key, gA, gB)}.';
      final String cSentence =
          'Therefore, ${_factSentence(subj, conclusionKey, gA, gB)}.';

      final String setRuleTex = isAllRule
          ? 'A \\subset B \\quad (\\text{Circle } A \\text{ sits completely INSIDE Circle } B)'
          : 'A \\cap B = \\emptyset \\quad (\\text{Circle } A \\text{ and Circle } B \\text{ do NOT overlap})';

      String regionWords(String r) {
        if (isAllRule) {
          if (r == 'R1') return 'inside Circle A (which is also inside Circle B)';
          if (r == 'R2') return 'inside Circle B, but outside Circle A';
          return 'outside BOTH Circle A and Circle B';
        } else {
          if (r == 'R1') return 'inside Circle A (outside Circle B)';
          if (r == 'R2') return 'inside Circle B (outside Circle A)';
          return 'outside BOTH Circle A and Circle B';
        }
      }

      final String allowedRegionList =
      premiseRegions.map(regionWords).join(' **OR** ');

      final List<RealLifeLogicStep> steps = [
        RealLifeLogicStep(
          title: 'Step 1: Separate the Argument Into Premise 1, Premise 2 & Conclusion',
          description:
          '• Every deductive argument has **givens (Premises)** and a claimed result (**Conclusion**, usually starting with *"Therefore..."*):\n'
              '  1. **Premise 1 (General Rule):** $p1Sentence\n'
              '  2. **Premise 2 (Specific Fact):** $p2Sentence\n'
              '  3. **Proposed Conclusion:** $cSentence',
          mathLinesLaTeX: [
            '\\text{Premise 1: } \\text{${_esc(p1Sentence)}}',
            '\\text{Premise 2: } \\text{${_esc(p2Sentence)}}',
            '\\text{Conclusion: } \\text{${_esc(cSentence)}}',
          ],
        ),
        RealLifeLogicStep(
          title: 'Step 2: Draw the Euler / Venn Circles for Premise 1',
          description: isAllRule
              ? '• Because **ALL "$gA" are "$gB"**, draw the small circle **\$A\$ ("$gA")** completely **INSIDE** the bigger circle **\$B\$ ("$gB")**!'
              : '• Because **NO "$gA" is "$gB"**, draw circle **\$A\$ ("$gA")** and circle **\$B\$ ("$gB")** completely **SEPARATE** (not touching at all!) inside the big Universe box!',
          mathLinesLaTeX: [setRuleTex],
        ),
        RealLifeLogicStep(
          title: 'Step 3: Place "$subj" on the Diagram Using Premise 2',
          description:
          '• Premise 2 tells us: **$p2Sentence**\n'
              '• Looking at our circles, **$subj** is legally allowed to stand: **$allowedRegionList**!',
          mathLinesLaTeX: [
            '\\text{Legal spot(s) for ${_esc(subj)}: } \\mathbf{${premiseRegions.length} \\text{ region${premiseRegions.length == 1 ? '' : 's'}}}',
          ],
        ),
        RealLifeLogicStep(
          title: 'Step 4: Test Whether the Conclusion Is 100% Forced (Validity Verdict!)',
          description: isValid
              ? '• **LOGICALLY VALID ✓ ($ruleLabel)!**\n'
              '• There is **NO escape** on the circle diagram — EVERY spot allowed by Premise 2 automatically satisfies **"$cSentence"**! Therefore the conclusion MUST follow from the premises!'
              : '• **LOGICALLY INVALID ✗ ($ruleLabel)!**\n'
              '$counterExplain\n'
              '• **Golden Rule of Logic:** If even **ONE** counterexample makes the premises true and the conclusion false, the entire argument is **INVALID**!',
          mathLinesLaTeX: [
            '\\therefore \\; \\mathbf{\\text{${isValid ? 'VALID ARGUMENT ✓' : 'INVALID — LOGICAL FALLACY ×'}}}',
            '\\text{Pattern: ${_esc(ruleLabel)}}',
          ],
        ),
      ];

      final String verdictShort =
      isValid ? 'VALID ✓' : 'INVALID (FALLACY) ×';

      return RealLifeLogicResult(
        mode: 1,
        isSuccessVerdict: isValid,
        finalAnswersLaTeX: {
          'Argument Verdict': '\\mathbf{\\text{$verdictShort}}',
          'Logical Pattern': '\\text{${_esc(ruleLabel)}}',
          'Set Relationship': isAllRule ? 'A \\subset B' : 'A \\cap B = \\emptyset',
        },
        workingsLaTeX: [
          '\\textbf{Deductive Argument Analysis:}',
          '\\text{Premise 1: ${_esc(p1Sentence)}} \\quad (${isAllRule ? 'A \\subset B' : 'A \\cap B = \\emptyset'})',
          '\\text{Premise 2: ${_esc(p2Sentence)}}',
          '\\text{Conclusion: ${_esc(cSentence)}}',
          '',
          '\\therefore \\; \\mathbf{\\text{$verdictShort}} \\; (\\text{${_esc(ruleLabel)}})',
        ],
        steps: steps,
        canvasData: RealLifeLogicCanvasData(
          mode: 1,
          isAllRule: isAllRule,
          groupA: gA,
          groupB: gB,
          subjectX: subj,
          premise2Key: premise2Key,
          conclusionKey: conclusionKey,
          isArgumentValid: isValid,
          forcedRegionTag: premiseRegions.first,
          counterexampleRegionTag:
          counterRegions.isNotEmpty ? counterRegions.first : '',
          headerLaTeX: '\\text{Venn / Euler Deduction Proof: ${_esc(subj)}}',
          subHeaderLaTeX: isValid
              ? '\\text{Conclusion is 100\\% forced by the circles } \\implies \\mathbf{\\text{VALID ✓}}'
              : '\\text{Counterexample exists on the diagram } \\implies \\mathbf{\\text{FALLACY ×}}',
          card1Title: 'Premise 1',
          card1LaTeX: isAllRule ? 'A \\subset B' : 'A \\cap B = \\emptyset',
          card2Title: 'Subject (X)',
          card2LaTeX: '\\text{${_esc(subj)}}',
          card3Title: 'Verdict',
          card3LaTeX: '\\mathbf{\\text{${isValid ? 'VALID ✓' : 'INVALID ×'}}}',
          bottomSummaryLaTeX:
          '\\therefore \\; \\mathbf{\\text{$verdictShort — ${_esc(ruleLabel)}}}',
        ),
      );
    } catch (e) {
      return RealLifeLogicResult.error(
        mode: 1,
        message: e is FormatException
            ? e.message
            : 'Please fill in Group A, Group B, and Subject X to test your argument.',
      );
    }
  }
}