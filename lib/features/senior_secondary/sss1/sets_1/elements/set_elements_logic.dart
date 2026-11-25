import 'dart:math' as math;
import 'set_elements_models.dart';

class SetElementsLogic {
  // ===========================================================================
  // CURATED PRACTICE & EXAM PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<SetElementsPreset> examPresets = [
    SetElementsPreset(
      chipLabel: "Membership Test: 6 ∈ {Even numbers}",
      mode: 0,
      input1: "6",
      input2: "even",
      input3: "in",
      subOption: "rule",
    ),
    SetElementsPreset(
      chipLabel: "Expression Test: (3 × 5) ∈ {Even numbers}?",
      mode: 0,
      input1: "3 * 5",
      input2: "even",
      input3: "in",
      subOption: "rule",
    ),
    SetElementsPreset(
      chipLabel: "Expression Test: (103 − 3) ∉ {Even numbers}?",
      mode: 0,
      input1: "103 - 3",
      input2: "even",
      input3: "notin",
      subOption: "rule",
    ),
    SetElementsPreset(
      chipLabel: "Power Test: 2³ ∈ {Even numbers}?",
      mode: 0,
      input1: "2^3",
      input2: "even",
      input3: "in",
      subOption: "rule",
    ),
    SetElementsPreset(
      chipLabel: "Factor Test: 3 ∈ {Factors of 117}?",
      mode: 0,
      input1: "3",
      input2: "factors:117",
      input3: "in",
      subOption: "rule",
    ),
    SetElementsPreset(
      chipLabel: "Roster Membership: Abuja in {Lagos, Kano, Jos, Enugu}",
      mode: 0,
      input1: "Abuja",
      input2: "Lagos, Kano, Jos, Enugu",
      input3: "in",
      subOption: "roster",
    ),
    SetElementsPreset(
      chipLabel: "Cardinality (Strict Range): 11 < x < 19",
      mode: 1,
      input1: "11",
      input2: "19",
      input3: "S",
      subOption: "range_strict",
    ),
    SetElementsPreset(
      chipLabel: "Cardinality (Inclusive Range): 11 ≤ x ≤ 19",
      mode: 1,
      input1: "11",
      input2: "19",
      input3: "S",
      subOption: "range_inclusive",
    ),
    SetElementsPreset(
      chipLabel: "Cardinality (With Duplicates): {a, b, a, c, d, b}",
      mode: 1,
      input1: "a, b, a, c, d, b",
      input3: "A",
      subOption: "roster",
    ),
    SetElementsPreset(
      chipLabel: "Cardinality (Distinct Word Letters): MATHEMATICS",
      mode: 1,
      input1: "MATHEMATICS",
      input3: "M",
      subOption: "word_letters",
    ),
    SetElementsPreset(
      chipLabel: "Translate: B is a member of set A",
      mode: 2,
      input1: "B",
      input2: "A",
      subOption: "in",
    ),
    SetElementsPreset(
      chipLabel: "Translate: Abuja is not a member of set S",
      mode: 2,
      input1: "Abuja",
      input2: "S",
      subOption: "notin",
    ),
    SetElementsPreset(
      chipLabel: "Translate: 7 belongs to the set of prime numbers P",
      mode: 2,
      input1: "7",
      input2: "P",
      subOption: "in",
    ),
    SetElementsPreset(
      chipLabel: "Translate: A set J does not contain n",
      mode: 2,
      input1: "n",
      input2: "J",
      subOption: "notin",
    ),
  ];

  static String _escTeX(String s) {
    return s
        .replaceAll('\\', '')
        .replaceAll('{', '')
        .replaceAll('}', '')
        .replaceAll('%', '\\%')
        .replaceAll('&', '\\&')
        .replaceAll('_', '\\_');
  }

  /// Evaluates simple arithmetic expressions like "3 * 5", "103 - 3", "2^3", "492 - 482", or plain integer "6".
  static ({int? value, String evalStepLaTeX, String exprLaTeX, bool wasExpr})
  _evalArithmeticExpr(String raw) {
    final String s = raw
        .trim()
        .replaceAll('×', '*')
        .replaceAll('−', '-')
        .replaceAll('(', '')
        .replaceAll(')', '')
        .replaceAll(' ', '');

    if (s.isEmpty) {
      return (value: null, evalStepLaTeX: '', exprLaTeX: '', wasExpr: false);
    }

    // Power a^b
    final RegExp powReg = RegExp(r'^([+-]?\d+)\^(\d+)$');
    final Match? pm = powReg.firstMatch(s);
    if (pm != null) {
      final int b = int.parse(pm.group(1)!);
      final int e = int.parse(pm.group(2)!);
      if (e <= 12) {
        final int val = math.pow(b, e).toInt();
        final String expand =
        e <= 5 && e > 1 ? ' = ${List.filled(e, '$b').join(' \\times ')}' : '';
        return (
        value: val,
        evalStepLaTeX: '${b}^{$e}$expand = \\mathbf{$val}',
        exprLaTeX: '${b}^{$e}',
        wasExpr: true,
        );
      }
    }

    // Binary +, -, *
    final RegExp binReg = RegExp(r'^([+-]?\d+)([+\-*])(\d+)$');
    final Match? bm = binReg.firstMatch(s);
    if (bm != null) {
      final int a = int.parse(bm.group(1)!);
      final String op = bm.group(2)!;
      final int b = int.parse(bm.group(3)!);
      final int val = op == '+' ? (a + b) : (op == '-' ? (a - b) : (a * b));
      final String opLaTeX = op == '*' ? '\\times' : op;
      return (
      value: val,
      evalStepLaTeX: '($a $opLaTeX $b) = \\mathbf{$val}',
      exprLaTeX: '($a $opLaTeX $b)',
      wasExpr: true,
      );
    }

    final int? plainInt = int.tryParse(s);
    if (plainInt != null) {
      return (
      value: plainInt,
      evalStepLaTeX: '$plainInt',
      exprLaTeX: '$plainInt',
      wasExpr: false,
      );
    }

    return (
    value: null,
    evalStepLaTeX: '\\text{${_escTeX(raw.trim())}}',
    exprLaTeX: '\\text{${_escTeX(raw.trim())}}',
    wasExpr: false,
    );
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static SetElementsResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String input3 = '',
    String subOption = '',
  }) {
    try {
      if (mode == 0) {
        return _solveMembership(input1, input2, input3, subOption);
      } else if (mode == 1) {
        return _solveCardinality(input1, input2, input3, subOption);
      } else {
        return _solveNotationTranslator(input1, input2, subOption);
      }
    } catch (e) {
      return SetElementsResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: MEMBERSHIP CHECKER (∈ vs ∉) + ARITHMETIC EXPRESSION EVALUATOR
  // ===========================================================================
  static SetElementsResult _solveMembership(
      String elemRaw,
      String setRaw,
      String claimedRelation, // 'in' or 'notin'
      String subOption, // 'rule' or 'roster'
      ) {
    final String cleanElem = elemRaw.trim();
    if (cleanElem.isEmpty) {
      throw const FormatException(
        'Please enter an element or arithmetic expression to test (e.g. 6, 3 * 5, 2^3, or Abuja).',
      );
    }

    final eval = _evalArithmeticExpr(cleanElem);
    final bool claimIsIn = claimedRelation != 'notin';
    final String claimSym = claimIsIn ? '\\in' : '\\notin';

    // Determine whether we are testing against a rule or a direct roster list
    final String cleanSet = setRaw.trim();
    final bool isRuleMode = subOption == 'rule' ||
        cleanSet.toLowerCase() == 'even' ||
        cleanSet.toLowerCase() == 'odd' ||
        cleanSet.toLowerCase() == 'prime' ||
        cleanSet.toLowerCase().startsWith('factors:');

    bool actualIsMember = false;
    String setName = 'E';
    String setDisplayLaTeX = '';
    String testReasonLaTeX = '';
    String testReasonPlain = '';
    List<String> previewMembers = [];

    if (isRuleMode) {
      final String ruleLower = cleanSet.toLowerCase();
      if (eval.value == null) {
        throw FormatException(
          "'$cleanElem' must evaluate to an integer to test against the numeric set rule '$cleanSet'.",
        );
      }
      final int v = eval.value!;

      if (ruleLower == 'even') {
        setName = 'E';
        setDisplayLaTeX = 'E = \\{\\text{Even numbers}\\} = \\{\\dots, -2, 0, 2, 4, 6, 8, \\dots\\}';
        previewMembers = ['2', '4', '6', '8', '10', '...'];
        actualIsMember = v % 2 == 0;
        testReasonLaTeX =
        '$v \\div 2 = ${v ~/ 2} \\text{ remainder } \\mathbf{${v.abs() % 2}} \\implies $v \\text{ is ${actualIsMember ? 'EVEN' : 'ODD'}}';
        testReasonPlain = actualIsMember
            ? '• Divide $v by 2: \$$v \\div 2 = ${v ~/ 2}\$ with remainder 0, so $v IS an even number.'
            : '• Divide $v by 2: \$$v \\div 2 = ${v ~/ 2}\$ with remainder 1, so $v is ODD (NOT an even number).';
      } else if (ruleLower == 'odd') {
        setName = 'O';
        setDisplayLaTeX = 'O = \\{\\text{Odd numbers}\\} = \\{1, 3, 5, 7, 9, \\dots\\}';
        previewMembers = ['1', '3', '5', '7', '9', '...'];
        actualIsMember = v.abs() % 2 == 1;
        testReasonLaTeX =
        '$v \\div 2 = ${v ~/ 2} \\text{ remainder } \\mathbf{${v.abs() % 2}} \\implies $v \\text{ is ${actualIsMember ? 'ODD' : 'EVEN'}}';
        testReasonPlain = actualIsMember
            ? '• \$$v \\div 2\$ leaves remainder 1, so $v IS an odd number.'
            : '• \$$v \\div 2\$ leaves remainder 0, so $v is even (NOT an odd number).';
      } else if (ruleLower == 'prime') {
        setName = 'P';
        setDisplayLaTeX = 'P = \\{\\text{Prime numbers}\\} = \\{2, 3, 5, 7, 11, 13, \\dots\\}';
        previewMembers = ['2', '3', '5', '7', '11', '...'];
        bool prime = v >= 2;
        int? factorFound;
        for (int f = 2; f * f <= v; f++) {
          if (v % f == 0) {
            prime = false;
            factorFound = f;
            break;
          }
        }
        actualIsMember = prime;
        testReasonLaTeX = prime
            ? '$v \\text{ has exactly two distinct factors: } 1 \\text{ and } $v \\implies \\text{Prime}'
            : (v < 2
            ? '$v < 2 \\implies \\text{Not prime (primes are } \\ge 2\\text{)}'
            : '$v = $factorFound \\times ${v ~/ factorFound!} \\implies \\text{Composite (not prime)}');
        testReasonPlain = prime
            ? '• $v has only two factors (1 and $v), so $v IS a prime number.'
            : (factorFound != null
            ? '• $v is divisible by $factorFound (\$$v = $factorFound \\times ${v ~/ factorFound}\$), so $v is NOT prime.'
            : '• Prime numbers must be whole numbers greater than 1, so $v is NOT prime.');
      } else if (ruleLower.startsWith('factors:')) {
        final int? targetN = int.tryParse(ruleLower.split(':')[1].trim());
        if (targetN == null || targetN < 1) {
          throw const FormatException('Invalid factor target number (use factors:117).');
        }
        setName = 'F';
        setDisplayLaTeX = 'F = \\{\\text{Factors of } $targetN\\}';
        final List<String> allFactors = [];
        for (int d = 1; d <= targetN; d++) {
          if (targetN % d == 0) allFactors.add('$d');
        }
        previewMembers = allFactors.take(8).toList();
        actualIsMember = v > 0 && targetN % v == 0;
        testReasonLaTeX = v > 0
            ? '$targetN \\div $v = ${targetN ~/ v} \\text{ remainder } \\mathbf{${targetN % v}} \\implies $v \\text{ ${actualIsMember ? 'IS' : 'is NOT'} a factor of } $targetN'
            : '$v \\le 0 \\implies \\text{not a positive factor of } $targetN';
        testReasonPlain = actualIsMember
            ? '• Divide $targetN by $v: \$$targetN \\div $v = ${targetN ~/ v}\$ with remainder 0, so $v IS a factor of $targetN.'
            : '• Dividing $targetN by $v leaves a non-zero remainder (${v > 0 ? targetN % v : 'N/A'}), so $v is NOT a factor of $targetN.';
      } else {
        throw FormatException("Unknown set rule '$cleanSet'.");
      }
    } else {
      // Direct Roster Check
      final List<String> members = cleanSet
          .replaceAll('{', '')
          .replaceAll('}', '')
          .split(RegExp(r'[,;\n]+'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (members.isEmpty) {
        throw const FormatException(
          'Please enter the elements of the set separated by commas (e.g. Lagos, Kano, Jos, Enugu).',
        );
      }
      setName = 'S';
      previewMembers = members;
      final String targetCompare =
      eval.value != null ? '${eval.value}' : cleanElem.toLowerCase();
      actualIsMember = members.any((m) => m.toLowerCase() == targetCompare);
      setDisplayLaTeX =
      'S = \\{${members.map((e) => '\\text{${_escTeX(e)}}').join(', \\; ')}\\}';
      testReasonLaTeX = actualIsMember
          ? '\\text{${_escTeX(cleanElem)}} \\text{ appears in the list } S \\implies \\mathbf{\\text{Member } (\\in)}'
          : '\\text{${_escTeX(cleanElem)}} \\text{ does NOT appear in } S \\implies \\mathbf{\\text{Non-Member } (\\notin)}';
      testReasonPlain = actualIsMember
          ? '• Inspecting every member of set $setName shows "${eval.value ?? cleanElem}" IS listed inside $setName.'
          : '• Inspecting every member of set $setName shows "${eval.value ?? cleanElem}" does NOT appear inside $setName.';
    }

    final String actualSym = actualIsMember ? '\\in' : '\\notin';
    final String trueStatementLaTeX = '${eval.exprLaTeX} $actualSym $setName';
    final String claimedStatementLaTeX = '${eval.exprLaTeX} $claimSym $setName';
    final bool claimIsTrue = (claimIsIn == actualIsMember);

    final String testedLabel = eval.wasExpr
        ? '$cleanElem = ${eval.value}'
        : cleanElem;

    final String summaryBox =
        '\\begin{array}{|l|c|} \\hline '
        '\\textbf{Tested Element} & ${eval.evalStepLaTeX} \\\\ \\hline '
        '\\textbf{True Relationship} & \\mathbf{$trueStatementLaTeX} \\\\ \\hline '
        '\\textbf{Claim Checked} & $claimedStatementLaTeX \\implies \\mathbf{${claimIsTrue ? '\\text{TRUE } \\checkmark' : '\\text{FALSE } \\times'}} \\\\ \\hline '
        '\\end{array}';

    return SetElementsResult(
      mode: 0,
      finalAnswersLaTeX: {
        if (eval.wasExpr) 'Evaluated Expression': eval.evalStepLaTeX,
        'True Relation': '\\mathbf{$trueStatementLaTeX}',
        'Claim ($claimedStatementLaTeX)':
        claimIsTrue ? '\\mathbf{\\text{TRUE } \\checkmark}' : '\\mathbf{\\text{FALSE } \\times}',
      },
      workingsLaTeX: [
        '\\textbf{Problem: Determine whether } $claimedStatementLaTeX \\textbf{ is True or False}',
        setDisplayLaTeX,
        if (eval.wasExpr) ...[
          '',
          '\\textbf{Step 1: Evaluate the Arithmetic Expression First}',
          eval.evalStepLaTeX,
        ],
        '',
        '\\textbf{Step ${eval.wasExpr ? 2 : 1}: Test Membership Against Set } $setName',
        testReasonLaTeX,
        '\\text{Therefore, the true statement is: } \\mathbf{$trueStatementLaTeX}',
        '',
        '\\textbf{Step ${eval.wasExpr ? 3 : 2}: Judge the Claimed Statement } ($claimedStatementLaTeX)',
        claimIsTrue
            ? '\\therefore \\; $claimedStatementLaTeX \\text{ is \\textbf{TRUE} } \\checkmark'
            : '\\therefore \\; $claimedStatementLaTeX \\text{ is \\textbf{FALSE} } \\times \\; (\\text{correct notation: } $trueStatementLaTeX)',
      ],
      steps: [
        if (eval.wasExpr)
          SetElementsStep(
            title: 'Step 1: Evaluate the Arithmetic Expression First',
            description:
            '• Before testing set membership, always simplify the arithmetic expression completely: \$${eval.evalStepLaTeX}\$.',
            mathLinesLaTeX: [eval.evalStepLaTeX],
          ),
        SetElementsStep(
          title:
          'Step ${eval.wasExpr ? 2 : 1}: Check Whether the Element Belongs to Set \$$setName\$',
          description: testReasonPlain,
          mathLinesLaTeX: [testReasonLaTeX, '\\mathbf{$trueStatementLaTeX}'],
        ),
        SetElementsStep(
          title: 'Step ${eval.wasExpr ? 3 : 2}: Compare with Claimed Symbol (\$$claimSym\$)',
          description: claimIsTrue
              ? '• The statement \$$claimedStatementLaTeX\$ matches our result, so it is **TRUE**.'
              : '• Because the true relationship is \$$trueStatementLaTeX\$, the claimed statement \$$claimedStatementLaTeX\$ is **FALSE**.',
          mathLinesLaTeX: [summaryBox],
        ),
      ],
      canvasData: SetElementsCanvasData(
        showMembershipVenn: true,
        setName: setName,
        setPreviewElements: previewMembers,
        testedElementLabel: testedLabel,
        isMember: actualIsMember,
        headerLaTeX: '\\text{Membership Check: } $claimedStatementLaTeX',
        subHeaderLaTeX:
        '\\text{True Relation: } \\mathbf{$trueStatementLaTeX} \\quad | \\quad \\text{Claim is } \\mathbf{${claimIsTrue ? 'TRUE' : 'FALSE'}}',
        card1Title: 'Tested Element',
        card1LaTeX: eval.value != null ? '${eval.value}' : eval.exprLaTeX,
        card2Title: 'True Symbol',
        card2LaTeX: actualIsMember ? '\\mathbf{\\in \\; (\\text{Member})}' : '\\mathbf{\\notin \\; (\\text{Not Member})}',
        card3Title: 'Verdict',
        card3LaTeX: claimIsTrue ? '\\mathbf{\\text{TRUE } \\checkmark}' : '\\mathbf{\\text{FALSE } \\times}',
        mainBoxLaTeX: summaryBox,
        bottomSummaryLaTeX:
        '\\therefore \\; \\mathbf{$trueStatementLaTeX} \\quad (\\text{Claim } $claimedStatementLaTeX \\text{ is ${claimIsTrue ? 'TRUE' : 'FALSE'}})',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: CARDINALITY CALCULATOR n(A) (ROSTER, STRICT/INCLUSIVE RANGE & WORD)
  // ===========================================================================
  static SetElementsResult _solveCardinality(
      String input1,
      String input2,
      String setNameRaw,
      String subOption,
      ) {
    final String setName = setNameRaw.trim().isEmpty
        ? 'S'
        : setNameRaw.trim().replaceAll(RegExp(r'[^a-zA-Z]'), '')[0].toUpperCase();
    final String kind = subOption.isEmpty ? 'roster' : subOption;

    final List<String> distinctMembers = [];
    final List<String> prepLinesLaTeX = [];
    final List<String> prepPlain = [];
    String givenDescLaTeX = '';

    if (kind == 'range_strict' || kind == 'range_inclusive') {
      final int? low = int.tryParse(input1.trim());
      final int? high = int.tryParse(input2.trim());
      if (low == null || high == null || low >= high) {
        throw const FormatException(
          'Enter two integers with Lower Bound < Upper Bound (e.g. 11 and 19).',
        );
      }
      if (high - low > 60) {
        throw const FormatException(
          'Please keep the range span ≤ 60 so every single element can be listed and counted clearly.',
        );
      }

      final bool inclusive = kind == 'range_inclusive';
      final int firstVal = inclusive ? low : low + 1;
      final int lastVal = inclusive ? high : high - 1;

      givenDescLaTeX = inclusive
          ? '$setName = \\{x \\in \\mathbb{Z} : $low \\le x \\le $high\\}'
          : '$setName = \\{x \\in \\mathbb{Z} : $low < x < $high\\}';

      prepLinesLaTeX.add(
        inclusive
            ? '\\text{Inclusive bounds } ($low \\le x \\le $high): \\text{ BOTH } $low \\text{ and } $high \\text{ are INCLUDED.}'
            : '\\text{Strict bounds } ($low < x < $high): \\text{ BOTH } $low \\text{ and } $high \\text{ are EXCLUDED!}',
      );
      prepPlain.add(
        inclusive
            ? '• Because the inequality is inclusive (\$$low \\le x \\le $high\$), we start at $firstVal and stop at $lastVal.'
            : '• Because the phrase says "greater than $low and less than $high" (\$$low < x < $high\$), neither $low nor $high is included — so we start at $firstVal and stop at $lastVal.',
      );

      for (int x = firstVal; x <= lastVal; x++) {
        distinctMembers.add('$x');
      }
    } else if (kind == 'word_letters') {
      final String word = input1.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
      if (word.isEmpty) {
        throw const FormatException('Please enter a word (e.g. MATHEMATICS).');
      }
      givenDescLaTeX = '$setName = \\{\\text{Distinct letters in the word "$word"}\\}';
      final Set<String> seen = {};
      final List<String> dups = [];
      for (int i = 0; i < word.length; i++) {
        final String ch = word[i];
        if (seen.add(ch)) {
          distinctMembers.add(ch);
        } else {
          dups.add(ch);
        }
      }
      prepLinesLaTeX.add(
        '\\text{Word "$word" has } ${word.length} \\text{ total letters; removing repeated letter(s) } (${dups.isEmpty ? '\\text{none}' : dups.join(', ')}) \\text{ leaves } \\mathbf{${distinctMembers.length}} \\text{ distinct letters.}',
      );
      prepPlain.add(
        '• Scan "$word" letter by letter and list each distinct letter ONCE (removing duplicates: ${dups.isEmpty ? 'none' : dups.join(', ')}).',
      );
    } else {
      // Direct roster
      final String clean = input1.trim().replaceAll('{', '').replaceAll('}', '');
      final List<String> raw = clean.isEmpty
          ? []
          : clean
          .split(RegExp(r'[,;\n]+'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final Set<String> seen = {};
      final List<String> dups = [];
      for (final String r in raw) {
        if (seen.add(r.toLowerCase())) {
          distinctMembers.add(r);
        } else {
          dups.add(r);
        }
      }
      givenDescLaTeX =
      '$setName = \\{${raw.map((e) => '\\text{${_escTeX(e)}}').join(', \\; ')}\\}';
      if (dups.isNotEmpty) {
        prepLinesLaTeX.add(
          '\\text{Important Set Rule: Remove duplicate element(s) } (${dups.map((e) => '\\text{${_escTeX(e)}}').join(', ')}) \\text{ before counting!}',
        );
        prepPlain.add(
          '• Removed duplicate entries (${dups.join(', ')}) because repeated elements are only counted once in a set.',
        );
      } else {
        prepPlain.add('• All elements in set $setName are distinct.');
      }
    }

    final int card = distinctMembers.length;
    final String setType = card == 0
        ? 'Empty (Null / Void) Set'
        : (card == 1 ? 'Singleton (Unit) Set' : 'Finite Set');

    final String listedLaTeX = distinctMembers.isEmpty
        ? '$setName = \\{\\} = \\emptyset'
        : '$setName = \\{${distinctMembers.map((e) => double.tryParse(e) != null ? e : '\\text{${_escTeX(e)}}').join(', \\; ')}\\}';

    // Numbered counting table (1-by-1)
    final int showN = math.min(card, 12);
    final String colSpec = showN == 0 ? 'c' : List.filled(showN, 'c').join('|');
    final String countTableLaTeX = showN == 0
        ? '\\begin{array}{|c|} \\hline \\text{No Elements } (\\emptyset) \\\\ \\hline n($setName) = \\mathbf{0} \\\\ \\hline \\end{array}'
        : '\\begin{array}{|l|$colSpec|} \\hline '
        '\\textbf{Count} & ${List.generate(showN, (i) => '${i + 1}').join(' & ')} \\\\ \\hline '
        '\\textbf{Element} & ${distinctMembers.take(showN).map((e) => '\\mathbf{\\text{${_escTeX(e)}}}').join(' & ')} \\\\ \\hline '
        '\\end{array}';

    return SetElementsResult(
      mode: 1,
      finalAnswersLaTeX: {
        'Listed Set': listedLaTeX,
        'Cardinality': '\\mathbf{n($setName) = $card}',
        'Classification': '\\text{$setType}',
      },
      workingsLaTeX: [
        '\\textbf{Problem: Find the Cardinality } n($setName) \\textbf{ of } $givenDescLaTeX',
        '',
        '\\textbf{Step 1: List All Distinct Members of Set } $setName',
        ...prepLinesLaTeX,
        listedLaTeX,
        '',
        '\\textbf{Step 2: Count Every Distinct Element One-by-One}',
        countTableLaTeX,
        '\\therefore \\; \\mathbf{n($setName) = $card} \\quad (\\text{$setType})',
      ],
      steps: [
        SetElementsStep(
          title: 'Step 1: List Every Distinct Element of Set \$$setName\$',
          description: prepPlain.join('\n'),
          mathLinesLaTeX: [...prepLinesLaTeX, listedLaTeX],
        ),
        SetElementsStep(
          title: 'Step 2: Count the Elements One-by-One to Find \$n($setName)\$',
          description:
          '• Counting each distinct element gives \$n($setName) = $card\$.\n'
              '• Classification: **$setType** ${card == 0 ? '(cardinality 0)' : (card == 1 ? '(cardinality 1)' : '(countable finite number of members)')}.',
          mathLinesLaTeX: [
            countTableLaTeX,
            '\\therefore \\; \\mathbf{n($setName) = $card}',
          ],
        ),
      ],
      canvasData: SetElementsCanvasData(
        showMembershipVenn: false,
        headerLaTeX: '\\text{Cardinality of Set } $setName: \\; \\mathbf{n($setName) = $card}',
        subHeaderLaTeX: listedLaTeX,
        card1Title: 'Set Name',
        card1LaTeX: '\\mathbf{$setName}',
        card2Title: 'Cardinality',
        card2LaTeX: '\\mathbf{n($setName) = $card}',
        card3Title: 'Set Type',
        card3LaTeX: '\\text{$setType}',
        mainBoxLaTeX: countTableLaTeX,
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{n($setName) = $card} \\; (\\text{$setType})',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: ENGLISH STATEMENT <-> SYMBOLIC SET NOTATION TRANSLATOR
  // ===========================================================================
  static SetElementsResult _solveNotationTranslator(
      String elementRaw,
      String setRaw,
      String relation, // 'in' or 'notin'
      ) {
    final String elem = elementRaw.trim();
    final String setLabel = setRaw.trim();
    if (elem.isEmpty || setLabel.isEmpty) {
      throw const FormatException(
        'Please enter both the element (e.g. Abuja or 7) and the set name (e.g. S or P).',
      );
    }

    final bool isMember = relation != 'notin';
    final String symLaTeX = isMember ? '\\in' : '\\notin';
    final String elemLaTeX =
    elem.length == 1 || double.tryParse(elem) != null
        ? elem
        : '\\text{${_escTeX(elem)}}';
    final String setLaTeX =
    setLabel.length == 1 ? setLabel.toUpperCase() : '\\text{${_escTeX(setLabel)}}';

    final String symbolicLaTeX = '$elemLaTeX $symLaTeX $setLaTeX';
    final String englishPhrase1 = isMember
        ? '"$elem is a member (element) of set $setLabel."'
        : '"$elem is NOT a member (element) of set $setLabel."';
    final String englishPhrase2 = isMember
        ? '"$elem belongs to set $setLabel" / "Set $setLabel contains $elem."'
        : '"$elem does not belong to set $setLabel" / "Set $setLabel does not contain $elem."';

    final String box =
        '\\begin{array}{|l|c|} \\hline '
        '\\textbf{Symbolic Set Notation} & \\mathbf{$symbolicLaTeX} \\\\ \\hline '
        '\\textbf{Symbol Meaning} & $symLaTeX \\text{ means "${isMember ? 'is a member of' : 'is NOT a member of'}"} \\\\ \\hline '
        '\\textbf{Element (Left of Symbol)} & $elemLaTeX \\\\ \\hline '
        '\\textbf{Set Name (Right of Symbol)} & $setLaTeX \\\\ \\hline '
        '\\end{array}';

    return SetElementsResult(
      mode: 2,
      finalAnswersLaTeX: {
        'Symbolic Notation': '\\mathbf{$symbolicLaTeX}',
        'English Reading': '\\text{${_escTeX(isMember ? '$elem is a member of $setLabel' : '$elem is not a member of $setLabel')}}',
      },
      workingsLaTeX: [
        '\\textbf{Set Membership Notation Translation}',
        box,
        '',
        '\\textbf{Key Rule (Order Matters!):}',
        '\\text{Always write the ELEMENT on the left and the SET NAME on the right: } \\mathbf{$symbolicLaTeX}',
      ],
      steps: [
        SetElementsStep(
          title: 'Step 1: Choose the Correct Membership Symbol (\$$symLaTeX\$)',
          description: isMember
              ? '• Use the symbol \$\\in\$ ("is an element of" / "belongs to") for membership.'
              : '• Use the slashed symbol \$\\notin\$ ("is NOT an element of" / "does not belong to") for non-membership.',
          mathLinesLaTeX: [
            isMember
                ? '\\in \\; \\longleftrightarrow \\text{ "is a member of / belongs to"}'
                : '\\notin \\; \\longleftrightarrow \\text{ "is NOT a member of / does not belong to"}',
          ],
        ),
        SetElementsStep(
          title: 'Step 2: Place Element on the Left & Set on the Right',
          description:
          '• Even if the sentence says "Set $setLabel ${isMember ? 'contains' : 'does not contain'} $elem", in symbolic notation the element ALWAYS goes on the left: \$$symbolicLaTeX\$.\n'
              '• Equivalent English readings:\n  - $englishPhrase1\n  - $englishPhrase2',
          mathLinesLaTeX: [box],
        ),
      ],
      canvasData: SetElementsCanvasData(
        showMembershipVenn: true,
        setName: setLabel.length == 1 ? setLabel.toUpperCase() : setLabel,
        setPreviewElements: isMember ? [elem, '...'] : ['...'],
        testedElementLabel: elem,
        isMember: isMember,
        headerLaTeX: '\\text{Set Notation Translation: } \\mathbf{$symbolicLaTeX}',
        subHeaderLaTeX: '\\text{Element } ($elemLaTeX) \\; $symLaTeX \\; \\text{Set } ($setLaTeX)',
        card1Title: 'Element',
        card1LaTeX: elemLaTeX,
        card2Title: 'Symbol',
        card2LaTeX: '\\mathbf{$symLaTeX}',
        card3Title: 'Set',
        card3LaTeX: setLaTeX,
        mainBoxLaTeX: box,
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$symbolicLaTeX}',
      ),
    );
  }
}