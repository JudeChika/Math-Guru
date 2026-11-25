import 'set_notation_models.dart';

class SetNotationLogic {
  // ===========================================================================
  // CURATED PRACTICE & EXAM PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<SetNotationPreset> examPresets = [
    SetNotationPreset(
      chipLabel: "4-Way Set: Major Cities in Nigeria",
      mode: 0,
      input1: "C",
      input2: "Lagos, Abuja, Kano, Jos, Akure",
      input3: "Some major cities in Nigeria",
    ),
    SetNotationPreset(
      chipLabel: "4-Way Set: Telecom Operators in Nigeria",
      mode: 0,
      input1: "T",
      input2: "Globacom, Airtel, MTN, Starcomms, Etisalat, Visafone",
      input3: "Telecommunication operators in Nigeria",
    ),
    SetNotationPreset(
      chipLabel: "Infinite Listing: Odd Numbers Greater Than 0",
      mode: 0,
      input1: "N",
      input2: "1, 3, 5, 7, 9, ...",
      input3: "Odd numbers greater than 0",
    ),
    SetNotationPreset(
      chipLabel: "Rule Generator: Natural Numbers < 40 Divisible by 3",
      mode: 1,
      input1: "A",
      input2: "3",
      input3: "40",
      subOption: "divisible_by_one",
    ),
    SetNotationPreset(
      chipLabel: "Rule Generator: Positive Integers < 30 Divisible by 2 and 3",
      mode: 1,
      input1: "B",
      input2: "2, 3",
      input3: "30",
      subOption: "divisible_by_both",
    ),
    SetNotationPreset(
      chipLabel: "Rule Generator: Months of the Year Beginning with J",
      mode: 1,
      input1: "J",
      input2: "J",
      subOption: "months_letter",
    ),
    SetNotationPreset(
      chipLabel: "Rule Generator: All Days of the Week",
      mode: 1,
      input1: "D",
      subOption: "days_of_week",
    ),
    SetNotationPreset(
      chipLabel: "Rule Generator: Vowels in the English Alphabet",
      mode: 1,
      input1: "V",
      subOption: "vowels",
    ),
    SetNotationPreset(
      chipLabel: "Rule Generator: Perfect Squares Less Than 25",
      mode: 1,
      input1: "S",
      input3: "25",
      subOption: "squares",
    ),
    SetNotationPreset(
      chipLabel: "Odd-One-Out (Numbers): {14, 16, 17, 18, 20, 24, 30}",
      mode: 2,
      input1: "14, 16, 17, 18, 20, 24, 30",
    ),
    SetNotationPreset(
      chipLabel: "Odd-One-Out: {car, bicycle, truck, tyre}",
      mode: 2,
      input1: "car, bicycle, truck, tyre",
    ),
    SetNotationPreset(
      chipLabel: "Odd-One-Out: {Nigeria, Lagos, Ibadan, Jos, Jalingo}",
      mode: 2,
      input1: "Nigeria, Lagos, Ibadan, Jos, Jalingo",
    ),
    SetNotationPreset(
      chipLabel: "Odd-One-Out: {Egypt, Ghana, Kenya, Gambia, Ireland}",
      mode: 2,
      input1: "Egypt, Ghana, Kenya, Gambia, Ireland",
    ),
    SetNotationPreset(
      chipLabel: "Odd-One-Out: {cow, goat, dog, elephant, bird}",
      mode: 2,
      input1: "cow, goat, dog, elephant, bird",
    ),
    SetNotationPreset(
      chipLabel: "Common Property: {January, June, July}",
      mode: 2,
      input1: "January, June, July",
    ),
    SetNotationPreset(
      chipLabel: "Common Property: {kerosene, petrol, diesel}",
      mode: 2,
      input1: "kerosene, petrol, diesel",
    ),
  ];

  static const List<String> _allMonths = [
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

  static const List<String> _allDays = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  static const List<String> _allVowels = ['a', 'e', 'i', 'o', 'u'];

  static String _escTeX(String s) {
    return s
        .replaceAll('\\', '')
        .replaceAll('{', '')
        .replaceAll('}', '')
        .replaceAll('%', '\\%')
        .replaceAll('&', '\\&')
        .replaceAll('_', '\\_');
  }

  static String _formatSetRosterLaTeX(
      String setName,
      List<String> elements, {
        bool isInfinite = false,
      }) {
    if (elements.isEmpty) {
      return '$setName = \\{\\} = \\emptyset';
    }
    final List<String> formatted = elements.map((e) {
      final bool isNum = double.tryParse(e) != null;
      return isNum ? e : '\\text{${_escTeX(e)}}';
    }).toList();
    if (isInfinite) {
      formatted.add('\\dots');
    }
    return '$setName = \\{${formatted.join(', \\; ')}\\}';
  }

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

  static String _cleanSetName(String raw) {
    final String letters = raw.trim().replaceAll(RegExp(r'[^a-zA-Z]'), '');
    if (letters.isEmpty) return 'A';
    return letters[0].toUpperCase();
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static SetNotationResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String input3 = '',
    String subOption = '',
  }) {
    try {
      if (mode == 0) {
        return _solveFourWayConverter(input1, input2, input3);
      } else if (mode == 1) {
        return _solveRuleToListing(input1, input2, input3, subOption);
      } else {
        return _solveOddOneOutAndProperty(input1);
      }
    } catch (e) {
      return SetNotationResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your set inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: FOUR-WAY SET REPRESENTATION CONVERTER
  // ===========================================================================
  static SetNotationResult _solveFourWayConverter(
      String setNameRaw,
      String membersRaw,
      String wordDescRaw,
      ) {
    final String setName = _cleanSetName(setNameRaw);
    final bool wasLowercase = setNameRaw.trim().isNotEmpty &&
        setNameRaw.trim()[0] != setNameRaw.trim()[0].toUpperCase();

    final String cleanMembers = membersRaw
        .trim()
        .replaceAll('{', '')
        .replaceAll('}', '');
    if (cleanMembers.isEmpty) {
      throw const FormatException(
        'Please enter at least one element separated by commas (e.g. Lagos, Abuja, Kano, Jos).',
      );
    }

    final List<String> rawTokens = cleanMembers
        .split(RegExp(r'[,;\n]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    bool isInfinite = false;
    final List<String> distinctElements = [];
    final List<String> duplicatesRemoved = [];
    final Set<String> seenLower = {};

    for (final String tok in rawTokens) {
      if (tok == '...' || tok == '…' || tok.contains('..')) {
        isInfinite = true;
        continue;
      }
      final String key = tok.toLowerCase();
      if (seenLower.contains(key)) {
        duplicatesRemoved.add(tok);
      } else {
        seenLower.add(key);
        distinctElements.add(tok);
      }
    }

    if (distinctElements.isEmpty) {
      throw const FormatException(
        'Please enter at least one valid element besides "...".',
      );
    }

    final String wordDesc = wordDescRaw.trim().isNotEmpty
        ? wordDescRaw.trim()
        : 'Elements of set $setName';

    final String wordFormLaTeX = '$setName = \\{\\text{${_escTeX(wordDesc)}}\\}';
    final String rosterFormLaTeX = _formatSetRosterLaTeX(
      setName,
      distinctElements,
      isInfinite: isInfinite,
    );
    final String ruleFormLaTeX =
        '$setName = \\{x : x \\text{ belongs to } \\text{${_escTeX(wordDesc)}}\\}';

    final String summaryTableLaTeX =
        '\\begin{array}{|l|l|} \\hline '
        '\\textbf{Method} & \\textbf{Set Notation Representation} \\\\ \\hline '
        '\\textbf{1. Word Description} & $wordFormLaTeX \\\\ \\hline '
        '\\textbf{2. Listing (Roster)} & $rosterFormLaTeX \\\\ \\hline '
        '\\textbf{3. Stating a Rule} & $ruleFormLaTeX \\\\ \\hline '
        '\\textbf{4. Venn Diagram} & \\text{Oval labelled } $setName \\text{ enclosing all members} \\\\ \\hline '
        '\\end{array}';

    final List<String> workings = [
      '\\textbf{Four Ways of Describing Set } $setName:',
      '',
      '\\textbf{Rule 1 (Capital Letter Name): } \\text{A set is denoted by a capital letter: } \\mathbf{$setName}',
      '\\textbf{Rule 2 (Curly Brackets \\& Commas): } \\text{Enclose distinct members inside } \\{\\dots\\} \\text{ separated by commas.}',
      if (duplicatesRemoved.isNotEmpty)
        '\\textbf{Duplicate Check: } \\text{Removed repeated element(s): } ${duplicatesRemoved.map((e) => '\\text{${_escTeX(e)}}').join(', \\; ')} \\; (\\text{each element is listed only once})',
      '',
      '\\textbf{(i) Word Description: } $wordFormLaTeX',
      '\\textbf{(ii) Listing (Roster) Method: } $rosterFormLaTeX',
      '\\textbf{(iii) Rule / Set-Builder Notation: } $ruleFormLaTeX',
      '\\textbf{(iv) Venn Diagram: } \\text{See interactive oval diagram labelled } $setName \\text{ above.}',
    ];

    final List<SetNotationStep> steps = [
      SetNotationStep(
        title: 'Step 1: Name the Set with a Capital Letter (\$$setName\$)',
        description: wasLowercase
            ? '• By standard set notation, a set name must ALWAYS be a capital letter — so "${setNameRaw.trim()}" is capitalized to \$$setName\$.\n'
            '• Its elements are enclosed inside curly brackets \$\\{\\dots\\}\$ and separated by commas.'
            : '• Standard set notation uses a capital letter (\$$setName\$) to denote the set, with all members placed inside curly brackets \$\\{\\dots\\}\$ and separated by commas.',
        mathLinesLaTeX: ['\\text{Set Name} = \\mathbf{$setName}'],
      ),
      SetNotationStep(
        title: 'Step 2: Check for Duplicate Entries & Continuity Dots (\$\\dots\$)',
        description:
        '• ${duplicatesRemoved.isEmpty ? 'All ${distinctElements.length} entered elements are distinct — no duplicates to remove.' : 'Removed duplicate entry/entries (${duplicatesRemoved.join(', ')}) because a well-defined set lists each distinct member only once.'}\n'
            '• ${isInfinite ? 'The three dots (\$\\dots\$) indicate that the elements continue indefinitely (an infinite set).' : 'All ${distinctElements.length} elements are explicitly listed (a finite set with \$n($setName) = ${distinctElements.length}\$).'}',
        mathLinesLaTeX: [rosterFormLaTeX],
      ),
      SetNotationStep(
        title: 'Step 3: Express Set \$$setName\$ in All Four Standard Ways',
        description:
        '• A set can be described in four equivalent ways: (i) Word description, (ii) Listing/Roster, (iii) Stating a rule (set-builder), and (iv) Venn diagram (named after John Venn).',
        mathLinesLaTeX: [summaryTableLaTeX],
      ),
    ];

    return SetNotationResult(
      mode: 0,
      finalAnswersLaTeX: {
        'Word Description': wordFormLaTeX,
        'Listing (Roster)': rosterFormLaTeX,
        'Set-Builder Rule': ruleFormLaTeX,
        'Count / Type': isInfinite
            ? '\\text{Infinite Set } (\\dots)'
            : 'n($setName) = \\mathbf{${distinctElements.length}}',
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: SetNotationCanvasData(
        showVennDiagram: true,
        setName: setName,
        vennElements: distinctElements,
        isInfinite: isInfinite,
        headerLaTeX: '\\text{Venn Diagram \\& Four-Way Set Representation: } $setName',
        subHeaderLaTeX: rosterFormLaTeX,
        card1Title: 'Set Name',
        card1LaTeX: '\\mathbf{$setName}',
        card2Title: 'Distinct Members',
        card2LaTeX: isInfinite
            ? '${distinctElements.length}+ \\; (\\infty)'
            : 'n($setName) = ${distinctElements.length}',
        card3Title: 'Set Type',
        card3LaTeX: isInfinite ? '\\text{Infinite}' : '\\text{Finite}',
        mainBoxLaTeX: summaryTableLaTeX,
        bottomSummaryLaTeX: rosterFormLaTeX,
      ),
    );
  }

  // ===========================================================================
  // MODE 1: RULE-TO-LISTING GENERATOR (ZERO SKIPPED STEPS)
  // ===========================================================================
  static SetNotationResult _solveRuleToListing(
      String setNameRaw,
      String param1Raw,
      String limitRaw,
      String ruleTypeRaw,
      ) {
    final String setName = _cleanSetName(setNameRaw);
    final String ruleType =
    ruleTypeRaw.trim().isEmpty ? 'divisible_by_one' : ruleTypeRaw.trim();

    final List<String> members = [];
    final List<String> testStepsLaTeX = [];
    final List<String> testStepsPlain = [];
    String wordRule = '';
    String builderRule = '';

    if (ruleType == 'divisible_by_one') {
      final int? d = int.tryParse(param1Raw.trim());
      final int? limit = int.tryParse(limitRaw.trim());
      if (d == null || d < 1 || limit == null || limit < 2 || limit > 200) {
        throw const FormatException(
          'Enter a positive divisor (e.g. 3) and an upper limit between 2 and 200 (e.g. 40).',
        );
      }
      wordRule = 'Natural numbers less than $limit that are divisible by $d';
      builderRule =
      '$setName = \\{x : x \\in \\mathbb{N}, \\; x < $limit \\text{ and } $d \\mid x\\}';

      int k = 1;
      while (d * k < limit) {
        final int val = d * k;
        members.add('$val');
        testStepsLaTeX.add(
          '\\bullet \\text{ Multiple $k: } $d \\times $k = \\mathbf{$val} \\; (< $limit \\; \\checkmark)',
        );
        testStepsPlain.add('• Multiple $k: \$$d \\times $k = $val\$ (strictly less than $limit).');
        k++;
      }
      testStepsLaTeX.add(
        '\\bullet \\text{ Next multiple: } $d \\times $k = ${d * k} \\; (\\text{not } < $limit, \\text{ so stop!})',
      );
      testStepsPlain.add(
        '• Stop at \$$d \\times $k = ${d * k}\$ because ${d * k} is not strictly less than $limit.',
      );
    } else if (ruleType == 'divisible_by_both') {
      final List<int> divs = param1Raw
          .split(RegExp(r'[,;\s]+'))
          .where((s) => s.isNotEmpty)
          .map((s) {
        final int? v = int.tryParse(s);
        if (v == null || v < 1) {
          throw FormatException("'$s' is not a valid positive divisor.");
        }
        return v;
      }).toList();
      final int? limit = int.tryParse(limitRaw.trim());
      if (divs.length < 2 || limit == null || limit < 2 || limit > 300) {
        throw const FormatException(
          'Enter two divisors separated by a comma (e.g. 2, 3) and an upper limit (e.g. 30).',
        );
      }
      final int a = divs[0];
      final int b = divs[1];
      final int commonLcm = _lcm(a, b);
      wordRule = 'Positive integers less than $limit divisible by both $a and $b';
      builderRule =
      '$setName = \\{x : x \\in \\mathbb{Z}^+, \\; x < $limit, \\; $a \\mid x \\text{ and } $b \\mid x\\}';

      testStepsLaTeX.add(
        '\\bullet \\text{ A number divisible by BOTH } $a \\text{ and } $b \\text{ must be a multiple of } \\text{LCM}($a, $b) = \\mathbf{$commonLcm}',
      );
      testStepsPlain.add(
        '• First find \$\\text{LCM}($a, $b) = $commonLcm\$ — every valid member must be a multiple of $commonLcm.',
      );

      int k = 1;
      while (commonLcm * k < limit) {
        final int val = commonLcm * k;
        members.add('$val');
        testStepsLaTeX.add(
          '\\bullet \\; $commonLcm \\times $k = \\mathbf{$val} \\quad ($val \\div $a = ${val ~/ a}, \\; $val \\div $b = ${val ~/ b} \\; \\checkmark)',
        );
        testStepsPlain.add(
          '• \$$commonLcm \\times $k = $val\$ (check: \$$val \\div $a = ${val ~/ a}\$ and \$$val \\div $b = ${val ~/ b}\$).',
        );
        k++;
      }
      testStepsLaTeX.add(
        '\\bullet \\text{ Next multiple: } $commonLcm \\times $k = ${commonLcm * k} \\; (\\text{not } < $limit, \\text{ stop!})',
      );
    } else if (ruleType == 'months_letter') {
      final String letter =
      param1Raw.trim().isEmpty ? 'J' : param1Raw.trim()[0].toUpperCase();
      wordRule = 'Months of the year beginning with the letter $letter';
      builderRule =
      '$setName = \\{x : x \\text{ is a month beginning with } \\text{$letter}\\}';

      for (final String m in _allMonths) {
        final bool match = m.toUpperCase().startsWith(letter);
        if (match) members.add(m);
        testStepsLaTeX.add(
          '\\bullet \\text{ $m starts with ${m[0]} } ${match ? '\\implies \\mathbf{\\text{Include } \\checkmark}' : '\\; (\\neq $letter, \\text{ skip})'}',
        );
      }
      testStepsPlain.add(
        '• Scan all 12 months of the year from January to December and select every month whose first letter is "$letter": ${members.isEmpty ? 'None (Empty set ∅)' : members.join(', ')}.',
      );
    } else if (ruleType == 'days_of_week') {
      wordRule = 'All the days of the week';
      builderRule = '$setName = \\{x : x \\text{ is a day of the week}\\}';
      members.addAll(_allDays);
      testStepsLaTeX.add(
        '\\text{There are 7 days in a week: } ${members.map((d) => '\\text{$d}').join(', \\; ')}',
      );
      testStepsPlain.add(
        '• List all 7 days of the week in order from Sunday to Saturday.',
      );
    } else if (ruleType == 'vowels') {
      wordRule = 'Vowels in the English alphabet';
      builderRule =
      '$setName = \\{x : x \\text{ is a vowel in the English alphabet}\\}';
      members.addAll(_allVowels);
      testStepsLaTeX.add(
        '\\text{Out of 26 English letters, the 5 vowels are: } a, \\; e, \\; i, \\; o, \\; u',
      );
      testStepsPlain.add(
        '• Out of the 26 letters of the English alphabet, the 5 vowels are a, e, i, o, and u.',
      );
    } else if (ruleType == 'squares') {
      final int? limit = int.tryParse(limitRaw.trim());
      if (limit == null || limit < 2 || limit > 400) {
        throw const FormatException(
          'Enter an upper limit between 2 and 400 (e.g. 25 or 50).',
        );
      }
      wordRule = 'Perfect squares less than $limit';
      builderRule = '$setName = \\{n^2 : n \\in \\mathbb{N}, \\; n^2 < $limit\\}';
      int n = 1;
      while (n * n < limit) {
        final int sq = n * n;
        members.add('$sq');
        testStepsLaTeX.add(
          '\\bullet \\; ${n}^2 = $n \\times $n = \\mathbf{$sq} \\; (< $limit \\; \\checkmark)',
        );
        testStepsPlain.add('• \$${n}^2 = $sq\$ (< $limit).');
        n++;
      }
      testStepsLaTeX.add(
        '\\bullet \\; ${n}^2 = ${n * n} \\; (\\text{not } < $limit, \\text{ stop!})',
      );
    } else {
      // primes less than limit
      final int? limit = int.tryParse(limitRaw.trim());
      if (limit == null || limit < 3 || limit > 100) {
        throw const FormatException(
          'Enter an upper limit between 3 and 100 (e.g. 20 or 30).',
        );
      }
      wordRule = 'Prime numbers less than $limit';
      builderRule = '$setName = \\{x : x \\text{ is prime and } x < $limit\\}';
      for (int cand = 2; cand < limit; cand++) {
        bool isPrime = true;
        for (int f = 2; f * f <= cand; f++) {
          if (cand % f == 0) {
            isPrime = false;
            break;
          }
        }
        if (isPrime) {
          members.add('$cand');
          testStepsLaTeX.add(
            '\\bullet \\; \\mathbf{$cand} \\text{ has exactly 2 factors (1 and $cand)} \\; \\checkmark',
          );
        }
      }
      testStepsPlain.add(
        '• Test integers from 2 up to ${limit - 1} for numbers with exactly two factors (1 and themselves): ${members.join(', ')}.',
      );
    }

    final String rosterLaTeX = _formatSetRosterLaTeX(setName, members);
    final String wordLaTeX = '$setName = \\{\\text{${_escTeX(wordRule)}}\\}';

    final String summaryBox =
        '\\begin{array}{|l|l|} \\hline '
        '\\textbf{Word Description} & $wordLaTeX \\\\ \\hline '
        '\\textbf{Rule Notation} & $builderRule \\\\ \\hline '
        '\\textbf{Roster (Listed)} & \\mathbf{$rosterLaTeX} \\\\ \\hline '
        '\\textbf{Cardinality} & n($setName) = \\mathbf{${members.length}} \\\\ \\hline '
        '\\end{array}';

    return SetNotationResult(
      mode: 1,
      finalAnswersLaTeX: {
        'Rule': builderRule,
        'Listed Set': '\\mathbf{$rosterLaTeX}',
        'Number of Members': 'n($setName) = \\mathbf{${members.length}}',
      },
      workingsLaTeX: [
        '\\textbf{Problem: List all members of } $wordLaTeX',
        builderRule,
        '',
        '\\textbf{Step 1: Test Every Candidate Against the Defining Rule}',
        ...testStepsLaTeX,
        '',
        '\\textbf{Step 2: Write the Complete Set in Curly Brackets}',
        '\\therefore \\; \\mathbf{$rosterLaTeX}',
        '\\text{Total members found: } n($setName) = \\mathbf{${members.length}}',
      ],
      steps: [
        SetNotationStep(
          title: 'Step 1: Translate the Rule Carefully',
          description:
          '• Word description: "$wordRule".\n'
              '• Notice strict inequalities ("less than") exclude the upper boundary itself!',
          mathLinesLaTeX: [wordLaTeX, builderRule],
        ),
        SetNotationStep(
          title: 'Step 2: Generate & Verify Every Member Step-by-Step',
          description: testStepsPlain.join('\n'),
          mathLinesLaTeX: testStepsLaTeX,
        ),
        SetNotationStep(
          title: 'Step 3: Write the Listed Set & Draw Its Venn Diagram',
          description:
          '• Enclose all ${members.length} qualifying members inside curly brackets separated by commas, and place them inside the oval labelled \$$setName\$.',
          mathLinesLaTeX: [summaryBox],
        ),
      ],
      canvasData: SetNotationCanvasData(
        showVennDiagram: true,
        setName: setName,
        vennElements: members,
        isInfinite: false,
        headerLaTeX: '\\text{Rule-to-Listing Venn Diagram: } $setName',
        subHeaderLaTeX: wordLaTeX,
        card1Title: 'Set Name',
        card1LaTeX: '\\mathbf{$setName}',
        card2Title: 'Elements Found',
        card2LaTeX: 'n($setName) = ${members.length}',
        card3Title: 'Classification',
        card3LaTeX: members.isEmpty ? '\\text{Empty (}\\emptyset\\text{)}' : '\\text{Finite Set}',
        mainBoxLaTeX: summaryBox,
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$rosterLaTeX}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: ODD-ONE-OUT & COMMON DEFINING PROPERTY ANALYZER
  // ===========================================================================
  static SetNotationResult _solveOddOneOutAndProperty(String rawList) {
    final String clean = rawList.trim().replaceAll('{', '').replaceAll('}', '');
    final List<String> items = clean
        .split(RegExp(r'[,;\n]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (items.length < 3) {
      throw const FormatException(
        'Please enter at least 3 elements separated by commas (e.g. 14, 16, 17, 18, 20 or car, bicycle, truck, tyre).',
      );
    }

    // 1. Check if ALL elements are integers -> run strict mathematical pattern analyzer!
    final List<int?> parsedInts = items.map((s) => int.tryParse(s)).toList();
    if (parsedInts.every((v) => v != null)) {
      final List<int> nums = parsedInts.cast<int>();
      final List<int> evens = nums.where((x) => x.isEven).toList();
      final List<int> odds = nums.where((x) => x.isOdd).toList();

      String commonProp = '';
      String? outlier;
      String outlierReason = '';

      if (evens.length == nums.length - 1 && odds.length == 1) {
        outlier = '${odds.first}';
        commonProp = 'Even numbers (divisible by 2)';
        outlierReason =
        '${odds.first} is an ODD number (${odds.first} ÷ 2 leaves remainder 1), whereas every other member (${evens.join(', ')}) is an EVEN number.';
      } else if (odds.length == nums.length - 1 && evens.length == 1) {
        outlier = '${evens.first}';
        commonProp = 'Odd numbers (not divisible by 2)';
        outlierReason =
        '${evens.first} is an EVEN number, whereas every other member (${odds.join(', ')}) is an ODD number.';
      } else if (evens.length == nums.length) {
        commonProp = 'Even numbers';
      } else if (odds.length == nums.length) {
        commonProp = 'Odd numbers';
      } else {
        // Check perfect squares
        bool isSq(int x) {
          if (x < 0) return false;
          int r = 0;
          while (r * r < x) {
            r++;
          }
          return r * r == x;
        }

        final List<int> sqs = nums.where(isSq).toList();
        final List<int> nonSqs = nums.where((x) => !isSq(x)).toList();
        if (sqs.length == nums.length) {
          commonProp = 'Perfect squares (1², 2², 3², 4², …)';
        } else if (sqs.length == nums.length - 1 && nonSqs.length == 1) {
          outlier = '${nonSqs.first}';
          commonProp = 'Perfect squares';
          outlierReason =
          '${nonSqs.first} is NOT a perfect square, whereas all other members (${sqs.join(', ')}) are perfect squares.';
        } else {
          commonProp = 'Finite set of integers';
        }
      }

      final List<String> validMembers =
      outlier == null ? items : items.where((e) => e != outlier).toList();
      return _buildOddOneOutResult(
        allItems: items,
        validMembers: validMembers,
        outlier: outlier,
        commonProp: commonProp,
        outlierReason: outlierReason,
      );
    }

    // 2. Category / Word Knowledge Base (Covers every textbook & common SS1 category set!)
    final Map<String, Set<String>> categories = {
      'Vehicles / Means of transport': {
        'car',
        'bicycle',
        'truck',
        'bus',
        'peugeot',
        'honda',
        'toyota',
        'lorry',
        'van',
        'jeep',
      },
      'Food grains / Staple foods': {'beans', 'rice', 'garri', 'maize', 'yam', 'millet'},
      'Cities / Towns in Nigeria': {
        'lagos',
        'ibadan',
        'jos',
        'jalingo',
        'abuja',
        'kano',
        'akure',
        'kaduna',
        'yola',
        'enugu',
        'aba',
        'ikeja',
      },
      'Countries in Africa': {
        'egypt',
        'ghana',
        'kenya',
        'gambia',
        'nigeria',
        'chad',
        'sierra leone',
        'south africa',
        'cameroon',
      },
      'Four-footed mammals / Land animals': {
        'cow',
        'goat',
        'dog',
        'elephant',
        'cat',
        'sheep',
        'lion',
        'horse',
      },
      'Names of people (Human names)': {
        'uche',
        'musa',
        'ayo',
        'titi',
        'ngozi',
        'ada',
        'chidi',
        'bola',
      },
      'Fruits': {'banana', 'grape', 'orange', 'pawpaw', 'mango', 'apple', 'pineapple'},
      'Writing / Drawing instruments': {'biro', 'pencil', 'marker', 'crayon', 'pen', 'chalk'},
      'Parts / Fittings of a building': {'key', 'door', 'window', 'roof', 'gate'},
      'Four-wheeled motor cars': {'peugeot', 'honda', 'toyota', 'mercedes', 'nissan', 'volkswagen'},
      'Months of the year beginning with J': {'january', 'june', 'july'},
      'First three months of the year': {'january', 'february', 'march'},
      'Petroleum / Liquid fuels': {'kerosene', 'petrol', 'diesel'},
      'Domestic animals / Pets': {'dog', 'cat', 'goat', 'sheep', 'rabbit'},
      'People in a school community': {'student', 'teacher', 'principal', 'headmaster', 'pupil'},
      'Science subjects': {'mathematics', 'physics', 'chemistry', 'biology'},
      'Continents of the world': {'africa', 'african', 'europe', 'australia', 'asia', 'america'},
    };

    String bestCategory = 'Well-defined collection of related objects';
    int bestMatches = 0;
    List<String> bestMatchedItems = [];
    List<String> bestUnmatchedItems = [];

    categories.forEach((catName, wordSet) {
      final List<String> matched = [];
      final List<String> unmatched = [];
      for (final String item in items) {
        if (wordSet.contains(item.toLowerCase())) {
          matched.add(item);
        } else {
          unmatched.add(item);
        }
      }
      if (matched.length > bestMatches && matched.length >= items.length - 1) {
        bestMatches = matched.length;
        bestCategory = catName;
        bestMatchedItems = matched;
        bestUnmatchedItems = unmatched;
      }
    });

    if (bestMatches == items.length) {
      return _buildOddOneOutResult(
        allItems: items,
        validMembers: items,
        outlier: null,
        commonProp: bestCategory,
        outlierReason: '',
      );
    } else if (bestMatches == items.length - 1 && bestUnmatchedItems.length == 1) {
      final String out = bestUnmatchedItems.first;
      return _buildOddOneOutResult(
        allItems: items,
        validMembers: bestMatchedItems,
        outlier: out,
        commonProp: bestCategory,
        outlierReason:
        '"$out" does NOT share the common defining property ($bestCategory) held by ${bestMatchedItems.join(', ')}.',
      );
    }

    // Fallback when user inputs custom words: check shared first letter!
    final Map<String, List<String>> byFirstLetter = {};
    for (final String item in items) {
      final String first = item[0].toUpperCase();
      byFirstLetter.putIfAbsent(first, () => []).add(item);
    }
    if (byFirstLetter.length == 1) {
      final String ltr = byFirstLetter.keys.first;
      return _buildOddOneOutResult(
        allItems: items,
        validMembers: items,
        outlier: null,
        commonProp: 'Words beginning with the letter $ltr',
        outlierReason: '',
      );
    }

    return _buildOddOneOutResult(
      allItems: items,
      validMembers: items,
      outlier: null,
      commonProp: 'Custom well-defined set of ${items.length} elements',
      outlierReason: '',
    );
  }

  static SetNotationResult _buildOddOneOutResult({
    required List<String> allItems,
    required List<String> validMembers,
    required String? outlier,
    required String commonProp,
    required String outlierReason,
  }) {
    final String validRosterLaTeX = _formatSetRosterLaTeX('A', validMembers);
    final String propLaTeX = 'A = \\{\\text{${_escTeX(commonProp)}}\\}';
    final String outlierLaTeX = outlier != null
        ? '\\mathbf{\\text{${_escTeX(outlier)}}} \\notin A'
        : '\\text{All members belong to } A';

    final String tableLaTeX =
        '\\begin{array}{|l|l|} \\hline '
        '\\textbf{Common Defining Property} & \\text{${_escTeX(commonProp)}} \\\\ \\hline '
        '\\textbf{Valid Members (Inside Oval)} & $validRosterLaTeX \\\\ \\hline '
        '\\textbf{Out-of-Place Element} & $outlierLaTeX \\\\ \\hline '
        '\\end{array}';

    return SetNotationResult(
      mode: 2,
      finalAnswersLaTeX: {
        'Common Property': '\\text{${_escTeX(commonProp)}}',
        if (outlier != null) 'Odd One Out': '\\mathbf{\\text{${_escTeX(outlier)}}}',
        'Well-Defined Set': validRosterLaTeX,
      },
      workingsLaTeX: [
        '\\textbf{Given Collection: } \\{${allItems.map((e) => '\\text{${_escTeX(e)}}').join(', \\; ')}\\}',
        '',
        '\\textbf{Step 1: Identify the Common Defining Property}',
        propLaTeX,
        '',
        '\\textbf{Step 2: Test Every Member Against This Property}',
        for (final String item in allItems)
          item == outlier
              ? '\\bullet \\; \\mathbf{\\text{${_escTeX(item)}}} \\notin A \\; (\\text{Out of place!})'
              : '\\bullet \\; \\text{${_escTeX(item)}} \\in A \\; \\checkmark',
        '',
        if (outlier != null)
          '\\therefore \\; \\mathbf{\\text{${_escTeX(outlier)}}} \\text{ is out of place in the set.}'
        else
          '\\therefore \\; \\text{Every element satisfies the defining property: } \\mathbf{\\text{${_escTeX(commonProp)}}}.',
      ],
      steps: [
        SetNotationStep(
          title: 'Step 1: Find the Common Characteristic Shared by the Members',
          description:
          '• A set must be a well-defined collection of objects sharing a clear rule or property.\n'
              '• Inspecting the list shows the defining property is: **$commonProp**.',
          mathLinesLaTeX: [propLaTeX],
        ),
        SetNotationStep(
          title: outlier != null
              ? 'Step 2: Identify the Element That Does Not Belong ($outlier)'
              : 'Step 2: Confirm Every Element Satisfies the Defining Property',
          description: outlier != null
              ? '• $outlierReason\n• In the Venn diagram above, "$outlier" is placed OUTSIDE the oval (\$\\text{${_escTeX(outlier)}} \\notin A\$).'
              : '• Every single member satisfies "$commonProp", so there is no outlier and all ${validMembers.length} members sit cleanly inside the set oval.',
          mathLinesLaTeX: [tableLaTeX],
        ),
      ],
      canvasData: SetNotationCanvasData(
        showVennDiagram: true,
        setName: 'A',
        vennElements: validMembers,
        outlierElement: outlier,
        headerLaTeX: outlier != null
            ? '\\text{Odd-One-Out Analysis: } \\mathbf{\\text{${_escTeX(outlier)}}} \\notin A'
            : '\\text{Common Defining Property: } \\text{${_escTeX(commonProp)}}',
        subHeaderLaTeX: propLaTeX,
        card1Title: 'Valid Members',
        card1LaTeX: '${validMembers.length}',
        card2Title: 'Outlier',
        card2LaTeX: outlier != null ? '\\mathbf{\\text{${_escTeX(outlier)}}}' : '\\text{None}',
        card3Title: 'Rule',
        card3LaTeX: '\\text{Well-Defined}',
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX: outlier != null
            ? '\\therefore \\; \\mathbf{\\text{${_escTeX(outlier)}}} \\text{ does not belong (drawn outside oval } A\\text{)}'
            : '\\therefore \\; $propLaTeX',
      ),
    );
  }
}