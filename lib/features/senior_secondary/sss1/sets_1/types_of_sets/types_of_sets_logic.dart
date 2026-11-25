import 'dart:math' as math;
import 'types_of_sets_models.dart';

class TypesOfSetsLogic {
  // ===========================================================================
  // CURATED PRACTICE & EXAM PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<TypesOfSetsPreset> examPresets = [
    TypesOfSetsPreset(
      chipLabel: "Equal Sets (Order Ignores): {a, b, c, d} vs {d, c, a, b}",
      mode: 0,
      input1: "a, b, c, d",
      input2: "d, c, a, b",
    ),
    TypesOfSetsPreset(
      chipLabel: "Equal Sets: {3, 9, 18} vs {9, 18, 3}",
      mode: 0,
      input1: "3, 9, 18",
      input2: "9, 18, 3",
    ),
    TypesOfSetsPreset(
      chipLabel: "Equivalent Only: {boy, girl, man} vs {a, b, c}",
      mode: 0,
      input1: "boy, girl, man",
      input2: "a, b, c",
    ),
    TypesOfSetsPreset(
      chipLabel: "Equivalent Only (n=5): {v, w, x, y, z} vs 5 Languages",
      mode: 0,
      input1: "v, w, x, y, z",
      input2: "English, French, Hausa, Igbo, Yoruba",
    ),
    TypesOfSetsPreset(
      chipLabel: "Neither Equal Nor Equivalent: {a, b, c, d} vs 5 Cities",
      mode: 0,
      input1: "a, b, c, d",
      input2: "Lagos, Ibadan, Ikeja, Aba, Akure",
    ),
    TypesOfSetsPreset(
      chipLabel: "Subset Venn: B = {Kano, Kaduna} ⊂ A = {Jos, Kano, Kaduna, Yola}",
      mode: 1,
      input1: "Jos, Kano, Kaduna, Yola",
      input2: "Kano, Kaduna",
      subOption: "roster",
    ),
    TypesOfSetsPreset(
      chipLabel: "Subset Test (True): B = {b, c, d} ⊂ A = {a, b, c, d}",
      mode: 1,
      input1: "a, b, c, d",
      input2: "b, c, d",
      subOption: "roster",
    ),
    TypesOfSetsPreset(
      chipLabel: "Subset Test (False): C = {b, c, d, e} ⊄ A = {a, b, c, d}",
      mode: 1,
      input1: "a, b, c, d",
      input2: "b, c, d, e",
      subOption: "roster",
    ),
    TypesOfSetsPreset(
      chipLabel: "Geometry Hierarchy: Squares ⊂ Rectangles ⊂ Quadrilaterals",
      mode: 1,
      input1: "rectangle",
      input2: "square",
      subOption: "geometry",
    ),
    TypesOfSetsPreset(
      chipLabel: "Geometry Test (False): Rectangles ⊄ Rhombuses",
      mode: 1,
      input1: "rhombus",
      input2: "rectangle",
      subOption: "geometry",
    ),
    TypesOfSetsPreset(
      chipLabel: "Power Set (n=2): All Subsets of A = {a, b}",
      mode: 2,
      input1: "a, b",
      input2: "A",
    ),
    TypesOfSetsPreset(
      chipLabel: "Power Set (n=3): All Subsets of N = {9, 10, 11}",
      mode: 2,
      input1: "9, 10, 11",
      input2: "N",
    ),
    TypesOfSetsPreset(
      chipLabel: "Power Set (n=4): All 16 Subsets of A = {c, d, e, f}",
      mode: 2,
      input1: "c, d, e, f",
      input2: "A",
    ),
    TypesOfSetsPreset(
      chipLabel: "Classify Empty Set: Months Beginning with K",
      mode: 3,
      input1: "K",
      subOption: "universal_months",
    ),
    TypesOfSetsPreset(
      chipLabel: "Universal Set μ (Months): Subsets Beginning with A",
      mode: 3,
      input1: "A",
      subOption: "universal_months",
    ),
    TypesOfSetsPreset(
      chipLabel: "Classify Infinite Set: {2, 4, 6, ...}",
      mode: 3,
      input1: "2, 4, 6, ...",
      subOption: "custom_classify",
    ),
    TypesOfSetsPreset(
      chipLabel: "Classify Empty Rule: {x : x is both odd and even}",
      mode: 3,
      input1: "odd_and_even",
      subOption: "special_rule",
    ),
    TypesOfSetsPreset(
      chipLabel: "Classify Infinite Rule: {Fractions between 0 and 1}",
      mode: 3,
      input1: "fractions_0_1",
      subOption: "special_rule",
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

  static String _escTeX(String s) {
    return s
        .replaceAll('\\', '')
        .replaceAll('{', '')
        .replaceAll('}', '')
        .replaceAll('%', '\\%')
        .replaceAll('&', '\\&')
        .replaceAll('_', '\\_');
  }

  static String _fmtElem(String e) {
    return double.tryParse(e) != null ? e : '\\text{${_escTeX(e)}}';
  }

  static String _fmtSet(String name, List<String> elems, {bool isInf = false}) {
    if (elems.isEmpty) return '$name = \\{\\} = \\emptyset';
    final List<String> body = elems.map(_fmtElem).toList();
    if (isInf) body.add('\\dots');
    return '$name = \\{${body.join(', \\; ')}\\}';
  }

  static ({List<String> distinct, bool isInfinite, List<String> removedDups})
  _parseRoster(String raw) {
    final String cleaned = raw.trim().replaceAll('{', '').replaceAll('}', '');
    if (cleaned.isEmpty) {
      return (distinct: const [], isInfinite: false, removedDups: const []);
    }

    final List<String> tokens = cleaned
        .split(RegExp(r'[,;\n]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    bool isInf = false;
    final List<String> distinct = [];
    final List<String> dups = [];
    final Set<String> seen = {};

    for (final String t in tokens) {
      if (t == '...' || t == '…' || t.contains('..')) {
        isInf = true;
        continue;
      }
      final String k = t.toLowerCase();
      if (seen.add(k)) {
        distinct.add(t);
      } else {
        dups.add(t);
      }
    }
    return (distinct: distinct, isInfinite: isInf, removedDups: dups);
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static TypesOfSetsResult solve({
    required int mode,
    required String input1,
    String input2 = '',
    String input3 = '',
    String subOption = '',
  }) {
    try {
      if (mode == 0) {
        return _solveEqualVsEquivalent(input1, input2);
      } else if (mode == 1) {
        if (subOption == 'geometry') {
          return _solveGeometrySubset(input1, input2);
        }
        return _solveSubsetChecker(input1, input2);
      } else if (mode == 2) {
        return _solvePowerSetGenerator(input1, input2);
      } else {
        return _solveSetClassifier(input1, subOption);
      }
    } catch (e) {
      return TypesOfSetsResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your set inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: EQUAL SETS (=) VS. EQUIVALENT SETS (↔) COMPARATOR
  // ===========================================================================
  static TypesOfSetsResult _solveEqualVsEquivalent(
      String rawA, String rawB) {
    final pA = _parseRoster(rawA);
    final pB = _parseRoster(rawB);

    if (pA.distinct.isEmpty || pB.distinct.isEmpty) {
      throw const FormatException(
        'Please enter elements for both Set A and Set B separated by commas.',
      );
    }

    final int nA = pA.distinct.length;
    final int nB = pB.distinct.length;

    final Set<String> keysA = pA.distinct.map((e) => e.toLowerCase()).toSet();
    final Set<String> keysB = pB.distinct.map((e) => e.toLowerCase()).toSet();

    final bool sameCardinality = (nA == nB);
    final bool exactSameElements =
        sameCardinality && keysA.every((k) => keysB.contains(k));

    final List<String> onlyA =
    pA.distinct.where((e) => !keysB.contains(e.toLowerCase())).toList();
    final List<String> both =
    pA.distinct.where((e) => keysB.contains(e.toLowerCase())).toList();
    final List<String> onlyB =
    pB.distinct.where((e) => !keysA.contains(e.toLowerCase())).toList();

    final String setALaTeX = _fmtSet('A', pA.distinct);
    final String setBLaTeX = _fmtSet('B', pB.distinct);

    // One-to-one correspondence pairing rows when equivalent
    final List<String> pairRows = [];
    if (sameCardinality) {
      for (int i = 0; i < nA; i++) {
        pairRows.add(
          '${_fmtElem(pA.distinct[i])} \\longleftrightarrow ${_fmtElem(pB.distinct[i])}',
        );
      }
    }

    String relationshipSummary;
    String relationshipLaTeX;
    if (exactSameElements) {
      relationshipSummary =
      'Equal Sets (A = B) — and therefore ALSO Equivalent!';
      relationshipLaTeX =
      '\\mathbf{A = B} \\; (\\text{Equal \\& Equivalent Sets})';
    } else if (sameCardinality) {
      relationshipSummary =
      'Equivalent Sets (n(A) = n(B) = $nA), but NOT Equal (A ≠ B)';
      relationshipLaTeX =
      '\\mathbf{A \\leftrightarrow B} \\; (\\text{Equivalent Only, } A \\neq B)';
    } else {
      relationshipSummary = 'Neither Equal Nor Equivalent (n(A) ≠ n(B))';
      relationshipLaTeX =
      '\\mathbf{A \\neq B} \\; \\text{and} \\; \\mathbf{n(A) \\neq n(B)}';
    }

    final String compTableLaTeX =
        '\\begin{array}{|l|c|c|} \\hline '
        '\\textbf{Check} & \\textbf{Set } A & \\textbf{Set } B \\\\ \\hline '
        '\\textbf{Cardinality} & n(A) = \\mathbf{$nA} & n(B) = \\mathbf{$nB} \\\\ \\hline '
        '\\textbf{Same Cardinality? (Equivalent)} & \\multicolumn{2}{c|}{${sameCardinality ? '\\mathbf{\\text{YES } (n(A) = n(B) = $nA) \\; \\checkmark}' : '\\mathbf{\\text{NO } ($nA \\neq $nB) \\; \\times}'}} \\\\ \\hline '
        '\\textbf{Exact Same Elements? (Equal)} & \\multicolumn{2}{c|}{${exactSameElements ? '\\mathbf{\\text{YES } (A = B) \\; \\checkmark}' : '\\mathbf{\\text{NO } (A \\neq B) \\; \\times}'}} \\\\ \\hline '
        '\\end{array}';

    return TypesOfSetsResult(
      mode: 0,
      finalAnswersLaTeX: {
        'Cardinalities': 'n(A) = $nA, \\quad n(B) = $nB',
        'Equal Sets?': exactSameElements
            ? '\\mathbf{\\text{YES } (A = B)}'
            : '\\mathbf{\\text{NO } (A \\neq B)}',
        'Equivalent Sets?': sameCardinality
            ? '\\mathbf{\\text{YES } (A \\leftrightarrow B)}'
            : '\\mathbf{\\text{NO}}',
      },
      workingsLaTeX: [
        '\\textbf{Problem: Compare Set } A \\textbf{ and Set } B \\textbf{ for Equality \\& Equivalence}',
        setALaTeX,
        setBLaTeX,
        '',
        '\\textbf{Step 1: Find the Cardinality of Each Set}',
        'n(A) = \\mathbf{$nA}, \\quad n(B) = \\mathbf{$nB}',
        '',
        '\\textbf{Step 2: Check for Equivalence (One-to-One Correspondence: } n(A) = n(B)\\textbf{)}',
        if (sameCardinality) ...[
          '\\text{Since } n(A) = n(B) = $nA, \\text{ we can pair every element one-to-one:}',
          pairRows.join(', \\quad '),
          '\\implies A \\text{ and } B \\text{ are \\textbf{EQUIVALENT} } (A \\leftrightarrow B).',
        ] else
          '\\text{Since } n(A) = $nA \\neq $nB = n(B), \\text{ they are \\textbf{NOT equivalent}.}',
        '',
        '\\textbf{Step 3: Check for Equality (Exact Same Elements, Order Does NOT Matter)}',
        if (exactSameElements)
          '\\text{Every element of } A \\text{ is in } B \\text{ and vice versa (order of listing does not matter)} \\implies \\mathbf{A = B}.'
        else
          '\\text{The elements are not identical } (${onlyA.isNotEmpty ? 'only in A: ${onlyA.map(_fmtElem).join(', ')}' : ''}${onlyA.isNotEmpty && onlyB.isNotEmpty ? '; ' : ''}${onlyB.isNotEmpty ? 'only in B: ${onlyB.map(_fmtElem).join(', ')}' : ''}) \\implies \\mathbf{A \\neq B}.',
        '',
        compTableLaTeX,
      ],
      steps: [
        TypesOfSetsStep(
          title: 'Step 1: Count Distinct Elements in Each Set (\$n(A)\$ and \$n(B)\$)',
          description:
          '• Set \$A\$ has \$n(A) = $nA\$ distinct elements, and Set \$B\$ has \$n(B) = $nB\$ distinct elements.',
          mathLinesLaTeX: [setALaTeX, setBLaTeX, 'n(A) = $nA, \\quad n(B) = $nB'],
        ),
        TypesOfSetsStep(
          title: 'Step 2: Test Equivalence (\$n(A) = n(B)\$)',
          description: sameCardinality
              ? '• Two sets are **equivalent** if they have the exact same cardinal number (one-to-one correspondence).\n'
              '• Since \$n(A) = n(B) = $nA\$, sets \$A\$ and \$B\$ are **equivalent** (\$A \\leftrightarrow B\$).'
              : '• Because \$n(A) = $nA \\neq $nB = n(B)\$, there is no one-to-one correspondence — sets \$A\$ and \$B\$ are **NOT equivalent**.',
          mathLinesLaTeX: [
            if (sameCardinality) pairRows.join(', \\quad ') else 'n(A) \\neq n(B)',
          ],
        ),
        TypesOfSetsStep(
          title: 'Step 3: Test Equality (Exact Same Elements Regardless of Order)',
          description: exactSameElements
              ? '• Two sets are **equal** (\$A = B\$) if they contain the exact same elements — the order in which elements are written does NOT matter!\n'
              '• Remember: Every pair of equal sets is automatically equivalent.'
              : '• Although ${sameCardinality ? 'both sets have the same cardinality ($nA)' : 'the sets differ in size'}, their elements are NOT identical, so \$A \\neq B\$.\n'
              '• Key Exam Tip: Equivalent sets do NOT have to be equal!',
          mathLinesLaTeX: [compTableLaTeX, '\\therefore \\; $relationshipLaTeX'],
        ),
      ],
      canvasData: TypesOfSetsCanvasData(
        showSubsetVenn: true,
        setAName: 'A',
        setBName: 'B',
        onlyAElements: onlyA,
        bothElements: both,
        onlyBElements: onlyB,
        bIsSubsetOfA: onlyB.isEmpty,
        aEqualsB: exactSameElements,
        headerLaTeX: '\\text{Equal vs. Equivalent Comparison: } $relationshipLaTeX',
        subHeaderLaTeX: 'n(A) = $nA \\quad | \\quad n(B) = $nB',
        card1Title: 'Set A Count',
        card1LaTeX: 'n(A) = $nA',
        card2Title: 'Set B Count',
        card2LaTeX: 'n(B) = $nB',
        card3Title: 'Relationship',
        card3LaTeX: exactSameElements
            ? '\\mathbf{A = B}'
            : (sameCardinality ? '\\mathbf{A \\leftrightarrow B}' : '\\mathbf{A \\neq B}'),
        mainBoxLaTeX: compTableLaTeX,
        bottomSummaryLaTeX: '\\therefore \\; \\text{$relationshipSummary}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1A: SUBSET CHECKER (B ⊂ A vs B ⊄ A) + LIVE NESTED VENN DIAGRAM
  // ===========================================================================
  static TypesOfSetsResult _solveSubsetChecker(String rawA, String rawB) {
    final pA = _parseRoster(rawA);
    final pB = _parseRoster(rawB);

    if (pA.distinct.isEmpty) {
      throw const FormatException(
        'Please enter elements for the outer/parent Set A (e.g. Jos, Kano, Kaduna, Yola).',
      );
    }

    final Set<String> keysA = pA.distinct.map((e) => e.toLowerCase()).toSet();
    final Set<String> keysB = pB.distinct.map((e) => e.toLowerCase()).toSet();

    final List<String> onlyA =
    pA.distinct.where((e) => !keysB.contains(e.toLowerCase())).toList();
    final List<String> both =
    pB.distinct.where((e) => keysA.contains(e.toLowerCase())).toList();
    final List<String> onlyB =
    pB.distinct.where((e) => !keysA.contains(e.toLowerCase())).toList();

    final bool bIsSubset = onlyB.isEmpty;
    final bool isEqual = bIsSubset && onlyA.isEmpty;
    final bool isProperSubset = bIsSubset && !isEqual && pB.distinct.isNotEmpty;

    final List<String> checkLinesLaTeX = [];
    final List<String> checkPlain = [];

    if (pB.distinct.isEmpty) {
      checkLinesLaTeX.add(
        '\\bullet \\; B = \\emptyset \\text{ (Empty set is ALWAYS a subset of every set: } \\emptyset \\subset A \\text{)}',
      );
      checkPlain.add(
        '• Set B is the empty set (\$\\emptyset\$), and the empty set is a subset of EVERY set.',
      );
    } else {
      for (final String elem in pB.distinct) {
        final bool inA = keysA.contains(elem.toLowerCase());
        checkLinesLaTeX.add(
          '\\bullet \\; ${_fmtElem(elem)} \\in B: \\quad ${inA ? '${_fmtElem(elem)} \\in A \\; \\mathbf{\\checkmark}' : '${_fmtElem(elem)} \\notin A \\; \\mathbf{\\times \\; (\\text{Counterexample!})}'}',
        );
        checkPlain.add(
          inA
              ? '• Test "$elem": found inside Set A (\$${_fmtElem(elem)} \\in A\$) ✓'
              : '• Test "$elem": NOT found inside Set A (\$${_fmtElem(elem)} \\notin A\$) ✗',
        );
      }
    }

    final String setALaTeX = _fmtSet('A', pA.distinct);
    final String setBLaTeX = _fmtSet('B', pB.distinct);
    final String verdictLaTeX = bIsSubset
        ? (isEqual
        ? '\\mathbf{B \\subset A} \\; (\\text{Improper Subset, since } B = A)'
        : (pB.distinct.isEmpty
        ? '\\mathbf{B \\subset A} \\; (\\text{Improper Subset: } \\emptyset \\subset A)'
        : '\\mathbf{B \\subset A} \\; (\\text{Proper Subset } \\checkmark)'))
        : '\\mathbf{B \\not\\subset A} \\; (\\text{NOT a Subset } \\times)';

    final String tableLaTeX =
        '\\begin{array}{|l|c|} \\hline '
        '\\textbf{Parent Set } A & $setALaTeX \\\\ \\hline '
        '\\textbf{Tested Set } B & $setBLaTeX \\\\ \\hline '
        '\\textbf{Elements in Both } (A \\cap B) & ${both.isEmpty ? '\\emptyset' : '\\{${both.map(_fmtElem).join(', ')}\\}'} \\\\ \\hline '
        '\\textbf{Elements in } B \\textbf{ Missing from } A & ${onlyB.isEmpty ? '\\text{None } (\\emptyset)' : '\\mathbf{\\{${onlyB.map(_fmtElem).join(', ')}\\}}'} \\\\ \\hline '
        '\\textbf{Verdict} & $verdictLaTeX \\\\ \\hline '
        '\\end{array}';

    return TypesOfSetsResult(
      mode: 1,
      finalAnswersLaTeX: {
        'Subset Relation': bIsSubset ? '\\mathbf{B \\subset A}' : '\\mathbf{B \\not\\subset A}',
        'Subset Type': bIsSubset
            ? (isProperSubset ? '\\text{Proper Subset}' : '\\text{Improper Subset}')
            : '\\text{Not a Subset}',
        'Venn Layout': bIsSubset
            ? '\\text{Oval } B \\text{ nested inside Oval } A'
            : (both.isEmpty ? '\\text{Disjoint Ovals}' : '\\text{Overlapping Ovals}'),
      },
      workingsLaTeX: [
        '\\textbf{Problem: Determine whether } B \\subset A \\textbf{ and Draw the Venn Diagram}',
        setALaTeX,
        setBLaTeX,
        '',
        '\\textbf{Step 1: Check Every Single Element of Set } B \\textbf{ Against Set } A',
        ...checkLinesLaTeX,
        '',
        '\\textbf{Step 2: Conclusion}',
        '\\therefore \\; $verdictLaTeX',
      ],
      steps: [
        TypesOfSetsStep(
          title: 'Step 1: Recall the Definition of a Subset (\$B \\subset A\$)',
          description:
          '• Set \$B\$ is a **subset** of set \$A\$ (\$B \\subset A\$) if and only if EVERY single element of \$B\$ is also an element of \$A\$.',
          mathLinesLaTeX: [setALaTeX, setBLaTeX],
        ),
        TypesOfSetsStep(
          title: 'Step 2: Test Every Element of \$B\$ One-by-One',
          description: checkPlain.join('\n'),
          mathLinesLaTeX: checkLinesLaTeX,
        ),
        TypesOfSetsStep(
          title: 'Step 3: Classify & Draw the Nested Venn Diagram',
          description: bIsSubset
              ? '• Because every member of \$B\$ lies inside \$A\$, we draw the oval for \$B\$ completely INSIDE the oval for \$A\$ (putting ${onlyA.isEmpty ? 'no extra elements' : onlyA.join(', ')} in the outer ring of \$A\$).\n'
              '• Type: **${isProperSubset ? 'Proper Subset' : 'Improper Subset'}**.'
              : '• Because ${onlyB.join(', ')} belong(s) to \$B\$ but NOT to \$A\$, \$B\$ cannot sit inside \$A\$, so \$B \\not\\subset A\$.',
          mathLinesLaTeX: [tableLaTeX],
        ),
      ],
      canvasData: TypesOfSetsCanvasData(
        showSubsetVenn: true,
        setAName: 'A',
        setBName: 'B',
        onlyAElements: onlyA,
        bothElements: both,
        onlyBElements: onlyB,
        bIsSubsetOfA: bIsSubset,
        aEqualsB: isEqual,
        headerLaTeX: '\\text{Subset Venn Diagram: } $verdictLaTeX',
        subHeaderLaTeX: bIsSubset
            ? '\\text{Every element of } B \\text{ lies completely inside } A'
            : '\\text{Counterexample(s) outside } A: \\; ${onlyB.map(_fmtElem).join(', ')}',
        card1Title: 'Only in A',
        card1LaTeX: '${onlyA.length}',
        card2Title: 'In Both (A ∩ B)',
        card2LaTeX: '${both.length}',
        card3Title: 'Verdict',
        card3LaTeX: bIsSubset ? '\\mathbf{B \\subset A \\; \\checkmark}' : '\\mathbf{B \\not\\subset A \\; \\times}',
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX: '\\therefore \\; $verdictLaTeX',
      ),
    );
  }

  // ===========================================================================
  // MODE 1B: GEOMETRIC SHAPE HIERARCHY SUBSETS (SQUARE, RECTANGLE, RHOMBUS, QUAD)
  // ===========================================================================
  static TypesOfSetsResult _solveGeometrySubset(
      String parentShapeRaw, String childShapeRaw) {
    final String p = parentShapeRaw.trim().toLowerCase();
    final String c = childShapeRaw.trim().toLowerCase();

    const Map<String, String> labels = {
      'square': 'A = {Squares}',
      'rectangle': 'B = {Rectangles}',
      'rhombus': 'C = {Rhombuses}',
      'quadrilateral': 'D = {Quadrilaterals}',
    };

    const Map<String, String> shortNames = {
      'square': 'Square',
      'rectangle': 'Rectangle',
      'rhombus': 'Rhombus',
      'quadrilateral': 'Quadrilateral',
    };

    const Map<String, Set<String>> supersetsOf = {
      'square': {'square', 'rectangle', 'rhombus', 'quadrilateral'},
      'rectangle': {'rectangle', 'quadrilateral'},
      'rhombus': {'rhombus', 'quadrilateral'},
      'quadrilateral': {'quadrilateral'},
    };

    final bool isSubset = (supersetsOf[c] ?? {}).contains(p);
    final String childTitle = shortNames[c] ?? c;
    final String parentTitle = shortNames[p] ?? p;

    String reasonPlain;
    if (c == p) {
      reasonPlain = 'Every $childTitle is obviously a $parentTitle (every set is a subset of itself).';
    } else if (c == 'square' && p == 'rectangle') {
      reasonPlain = 'Every square has 4 right angles (90°) and opposite sides equal, which satisfies the definition of a rectangle! Therefore, {Squares} ⊂ {Rectangles}.';
    } else if (c == 'square' && p == 'rhombus') {
      reasonPlain = 'Every square has all 4 sides equal in length, which satisfies the definition of a rhombus! Therefore, {Squares} ⊂ {Rhombuses}.';
    } else if (p == 'quadrilateral') {
      reasonPlain = 'Every $childTitle is a 4-sided polygon (a quadrilateral), so {${childTitle}s} ⊂ {Quadrilaterals}.';
    } else if (c == 'rectangle' && p == 'rhombus') {
      reasonPlain = 'A rectangle (e.g. 6 cm × 2 cm) does NOT necessarily have all 4 sides equal, so not every rectangle is a rhombus! Therefore, {Rectangles} ⊄ {Rhombuses}.';
    } else if (c == 'rhombus' && p == 'rectangle') {
      reasonPlain = 'A rhombus does NOT necessarily have 90° corner angles, so not every rhombus is a rectangle! Therefore, {Rhombuses} ⊄ {Rectangles}.';
    } else {
      reasonPlain = 'Not every $childTitle satisfies the stricter properties of a $parentTitle (e.g. a general $childTitle may not have all sides equal and all angles 90°). Therefore, {${childTitle}s} ⊄ {${parentTitle}s}.';
    }

    final String relSym = isSubset ? '\\subset' : '\\not\\subset';
    final String statementLaTeX =
        '\\{\\text{${childTitle}s}\\} $relSym \\{\\text{${parentTitle}s}\\}';

    final String hierarchyTable =
        '\\begin{array}{|l|c|} \\hline '
        '\\textbf{Hierarchy Chain 1} & \\{\\text{Squares}\\} \\subset \\{\\text{Rectangles}\\} \\subset \\{\\text{Quadrilaterals}\\} \\\\ \\hline '
        '\\textbf{Hierarchy Chain 2} & \\{\\text{Squares}\\} \\subset \\{\\text{Rhombuses}\\} \\subset \\{\\text{Quadrilaterals}\\} \\\\ \\hline '
        '\\textbf{Tested Claim} & $statementLaTeX \\implies \\mathbf{${isSubset ? '\\text{TRUE } \\checkmark' : '\\text{FALSE } \\times'}} \\\\ \\hline '
        '\\end{array}';

    return TypesOfSetsResult(
      mode: 1,
      finalAnswersLaTeX: {
        'Tested Statement': statementLaTeX,
        'Verdict': isSubset ? '\\mathbf{\\text{TRUE } \\checkmark}' : '\\mathbf{\\text{FALSE } \\times}',
      },
      workingsLaTeX: [
        '\\textbf{Geometric Shape Set Hierarchy Test: } $statementLaTeX',
        '\\bullet \\; \\text{${labels[c] ?? childTitle}} \\quad \\text{vs.} \\quad \\text{${labels[p] ?? parentTitle}}',
        '',
        hierarchyTable,
      ],
      steps: [
        TypesOfSetsStep(
          title: 'Step 1: Compare the Geometric Properties of $childTitle vs. $parentTitle',
          description: '• $reasonPlain',
          mathLinesLaTeX: [statementLaTeX],
        ),
        TypesOfSetsStep(
          title: 'Step 2: Complete Quadrilateral Subset Chains',
          description:
          '• Notice that **Squares** sit at the very center of BOTH chains because a square is both a special rectangle AND a special rhombus!',
          mathLinesLaTeX: [hierarchyTable],
        ),
      ],
      canvasData: TypesOfSetsCanvasData(
        showSubsetVenn: true,
        setAName: '${parentTitle}s',
        setBName: '${childTitle}s',
        onlyAElements: isSubset && c != p ? ['Other ${parentTitle}s'] : ['Non-${childTitle} ${parentTitle}s'],
        bothElements: isSubset ? ['All ${childTitle}s'] : (c == 'rectangle' && p == 'rhombus' || c == 'rhombus' && p == 'rectangle' ? ['Squares'] : ['All ${parentTitle}s']),
        onlyBElements: isSubset ? [] : ['Other ${childTitle}s'],
        bIsSubsetOfA: isSubset,
        aEqualsB: c == p,
        headerLaTeX: '\\text{Geometric Subset Hierarchy: } $statementLaTeX',
        subHeaderLaTeX: isSubset
            ? '\\text{Every $childTitle is a $parentTitle } \\implies \\mathbf{\\text{TRUE } \\checkmark}'
            : '\\text{Not every $childTitle is a $parentTitle } \\implies \\mathbf{\\text{FALSE } \\times}',
        card1Title: 'Child Set',
        card1LaTeX: '\\text{${childTitle}s}',
        card2Title: 'Parent Set',
        card2LaTeX: '\\text{${parentTitle}s}',
        card3Title: 'Result',
        card3LaTeX: isSubset ? '\\mathbf{\\subset \\; (\\text{TRUE})}' : '\\mathbf{\\not\\subset \\; (\\text{FALSE})}',
        mainBoxLaTeX: hierarchyTable,
        bottomSummaryLaTeX: '\\therefore \\; $statementLaTeX \\; (${isSubset ? '\\text{TRUE}' : '\\text{FALSE}'})',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: ALL SUBSETS & POWER SET GENERATOR (P(S), COUNT = 2^n)
  // ===========================================================================
  static TypesOfSetsResult _solvePowerSetGenerator(
      String rawSet, String setNameRaw) {
    final parsed = _parseRoster(rawSet);
    final List<String> elems = parsed.distinct;
    final String setName = setNameRaw.trim().isEmpty
        ? 'S'
        : setNameRaw.trim().replaceAll(RegExp(r'[^a-zA-Z]'), '')[0].toUpperCase();

    if (elems.length > 5) {
      throw const FormatException(
        'Please enter up to 5 distinct elements (since 2⁶ = 64 subsets is too large for one screen).',
      );
    }

    final int n = elems.length;
    final int totalSubsets = math.pow(2, n).toInt();

    // Generate all 2^n subsets grouped systematically by subset size k = 0..n
    final Map<int, List<List<String>>> bySize = {};
    for (int k = 0; k <= n; k++) {
      bySize[k] = [];
    }

    final int maskLimit = 1 << n;
    for (int mask = 0; mask < maskLimit; mask++) {
      final List<String> sub = [];
      for (int i = 0; i < n; i++) {
        if ((mask & (1 << i)) != 0) sub.add(elems[i]);
      }
      bySize[sub.length]!.add(sub);
    }

    String fmtSubset(List<String> s) {
      if (s.isEmpty) return '\\emptyset';
      return '\\{${s.map(_fmtElem).join(', ')}\\}';
    }

    final List<String> sizeGroupRows = [];
    final List<String> sizeGroupLinesLaTeX = [];
    final List<String> sizeGroupPlain = [];
    final List<String> allSubsetsLaTeXList = [];

    for (int k = 0; k <= n; k++) {
      final List<List<String>> group = bySize[k]!;
      final List<String> formattedGroup = group.map(fmtSubset).toList();
      allSubsetsLaTeXList.addAll(formattedGroup);

      final String label = k == 0
          ? '0 elements (Empty set)'
          : (k == 1
          ? '1 element (Singletons)'
          : (k == n ? '$k elements (Set $setName itself)' : '$k elements'));
      final String statusTag =
      (k == 0 || k == n) ? '\\text{Improper}' : '\\text{Proper}';

      sizeGroupRows.add(
        '\\text{$label} & ${group.length} & ${formattedGroup.join(', \\; ')} & $statusTag \\\\ \\hline ',
      );
      sizeGroupLinesLaTeX.add(
        '\\bullet \\text{ $label (${group.length}): } ${formattedGroup.join(', \\; ')}',
      );
      sizeGroupPlain.add(
        '• Size $k (${group.length} subset${group.length == 1 ? '' : 's'}): ${group.map((s) => s.isEmpty ? '∅' : '{${s.join(', ')}}').join(', ')}',
      );
    }

    final String tableLaTeX =
        '\\begin{array}{|l|c|l|c|} \\hline '
        '\\textbf{Subset Size} & \\textbf{Count} & \\textbf{Listed Subsets} & \\textbf{Textbook Label} \\\\ \\hline '
        '${sizeGroupRows.join()}'
        '\\textbf{Total Power Set } \\mathcal{P}($setName) & \\mathbf{2^{$n} = $totalSubsets} & \\text{All } $totalSubsets \\text{ subsets listed!} & - \\\\ \\hline '
        '\\end{array}';

    final String repMult = n == 0
        ? '2^0 = 1'
        : '2^{$n} = ${List.filled(n, '2').join(' \\times ')} = \\mathbf{$totalSubsets}';

    final int properCountStrict = totalSubsets - 1;
    final int nonTrivialProperCount = math.max(0, totalSubsets - 2);

    return TypesOfSetsResult(
      mode: 2,
      finalAnswersLaTeX: {
        'Cardinality': 'n($setName) = $n',
        'Number of Subsets': '\\mathbf{2^{$n} = $totalSubsets}',
        'Improper Subsets': '\\emptyset \\text{ and } $setName',
        'Proper Subsets': '$nonTrivialProperCount \\; (\\text{or } $properCountStrict \\text{ incl. } \\emptyset)',
      },
      workingsLaTeX: [
        '\\textbf{Problem: Find All Subsets \\& Power Set } \\mathcal{P}($setName) \\textbf{ of } ${_fmtSet(setName, elems)}',
        '',
        '\\textbf{Step 1: Count Elements \\& Apply the Power Set Formula } (2^n)',
        'n($setName) = \\mathbf{$n}',
        '\\text{Number of subsets} = $repMult',
        '',
        '\\textbf{Step 2: List Every Subset Systematically by Size (0 to $n Elements)}',
        ...sizeGroupLinesLaTeX,
        '',
        '\\textbf{Step 3: Complete Power Set } \\mathcal{P}($setName) \\textbf{ Summary Table}',
        tableLaTeX,
      ],
      steps: [
        TypesOfSetsStep(
          title: 'Step 1: Compute the Total Number of Subsets Using \$2^n\$',
          description:
          '• First count the number of distinct elements in \$$setName\$: \$n($setName) = $n\$.\n'
              '• A finite set with \$n\$ elements always has exactly \$2^n\$ possible subsets: \$$repMult\$.',
          mathLinesLaTeX: [
            _fmtSet(setName, elems),
            '\\text{Total Subsets} = $repMult',
          ],
        ),
        TypesOfSetsStep(
          title: 'Step 2: List Every Single Subset Grouped by Size (Zero Missed!)',
          description: sizeGroupPlain.join('\n'),
          mathLinesLaTeX: sizeGroupLinesLaTeX,
        ),
        TypesOfSetsStep(
          title: 'Step 3: Distinguish Improper Subsets vs. Proper Subsets & Form \$\\mathcal{P}($setName)\$',
          description:
          '• The empty set (\$\\emptyset\$) and the set itself (\$$setName\$) are always subsets of \$$setName\$ (called **improper subsets** in the curriculum text; the remaining $nonTrivialProperCount non-empty smaller subsets are **proper subsets**, or \$2^n - 1 = $properCountStrict\$ if counting \$\\emptyset\$ as proper).\n'
              '• The collection of all $totalSubsets subsets enclosed together is the **Power Set** \$\\mathcal{P}($setName)\$.',
          mathLinesLaTeX: [tableLaTeX],
        ),
      ],
      canvasData: TypesOfSetsCanvasData(
        showSubsetVenn: false,
        headerLaTeX:
        '\\text{Power Set Generator: } \\mathcal{P}($setName) \\text{ Has } 2^{$n} = \\mathbf{$totalSubsets} \\text{ Subsets}',
        subHeaderLaTeX: _fmtSet(setName, elems),
        card1Title: 'Elements (n)',
        card1LaTeX: 'n($setName) = $n',
        card2Title: 'Power Set Size',
        card2LaTeX: '2^{$n} = \\mathbf{$totalSubsets}',
        card3Title: 'Proper Subsets',
        card3LaTeX: '$nonTrivialProperCount',
        mainBoxLaTeX: tableLaTeX,
        bottomSummaryLaTeX:
        '\\therefore \\; n(\\mathcal{P}($setName)) = 2^{$n} = \\mathbf{$totalSubsets} \\text{ subsets}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: SET CLASSIFIER (EMPTY / SINGLETON / FINITE / INFINITE / UNIVERSAL μ)
  // ===========================================================================
  static TypesOfSetsResult _solveSetClassifier(String rawInput, String subOption) {
    final String kind = subOption.isEmpty ? 'custom_classify' : subOption;

    if (kind == 'universal_months') {
      final String letter =
      rawInput.trim().isEmpty ? 'A' : rawInput.trim()[0].toUpperCase();
      final List<String> matched =
      _allMonths.where((m) => m.startsWith(letter)).toList();
      final bool isEmpty = matched.isEmpty;
      final bool isSingleton = matched.length == 1;
      final String setClass = isEmpty
          ? 'Empty (Null / Void) Set (∅)'
          : (isSingleton ? 'Singleton (Unit) Set (n = 1)' : 'Finite Proper Subset of μ');

      final String rosterLaTeX = _fmtSet('M_{$letter}', matched);
      final String tableLaTeX =
          '\\begin{array}{|l|l|} \\hline '
          '\\textbf{Universal Set } (\\mu) & \\{\\text{All 12 months of the year}\\}, \\; n(\\mu) = 12 \\\\ \\hline '
          '\\textbf{Subset Rule} & \\{\\text{Months beginning with } \\text{$letter}\\} \\\\ \\hline '
          '\\textbf{Listed Subset} & \\mathbf{$rosterLaTeX} \\\\ \\hline '
          '\\textbf{Cardinality} & n(M_{$letter}) = \\mathbf{${matched.length}} \\\\ \\hline '
          '\\textbf{Classification} & \\mathbf{\\text{$setClass}} \\\\ \\hline '
          '\\end{array}';

      return TypesOfSetsResult(
        mode: 3,
        finalAnswersLaTeX: {
          'Universal Set (μ)': 'n(\\mu) = 12 \\text{ months}',
          'Subset': '\\mathbf{$rosterLaTeX}',
          'Classification': '\\mathbf{\\text{$setClass}}',
        },
        workingsLaTeX: [
          '\\textbf{Universal Set } \\mu = \\{\\text{January, February, March, \\dots, December}\\}',
          '',
          '\\textbf{Step 1: Filter All 12 Months Starting with Letter "$letter"}',
          for (final String m in _allMonths)
            '\\bullet \\text{ $m} ${m.startsWith(letter) ? '\\implies \\mathbf{\\text{Include } \\checkmark}' : '\\; (\\text{skip})'}',
          '',
          '\\textbf{Step 2: Classify the Resulting Subset of } \\mu',
          tableLaTeX,
        ],
        steps: [
          TypesOfSetsStep(
            title: 'Step 1: Define the Universal Set (\$\\mu\$ or \$\\xi\$)',
            description:
            '• The **Universal Set** (\$\\mu\$) is the umbrella set containing all elements under consideration — here, all 12 months of the year (\$n(\\mu) = 12\$).',
            mathLinesLaTeX: [
              '\\mu = \\{\\text{All 12 months of the year}\\}, \\quad M_{$letter} \\subset \\mu',
            ],
          ),
          TypesOfSetsStep(
            title: 'Step 2: List Matching Months & Classify the Set',
            description: isEmpty
                ? '• No month in the English calendar begins with "$letter", so \$M_{$letter} = \\{\\} = \\emptyset\$ — an **Empty (Null / Void) Set** with cardinality 0!'
                : '• Matching month(s): ${matched.join(', ')} (\$n = ${matched.length}\$), which is a **$setClass**.',
            mathLinesLaTeX: [tableLaTeX],
          ),
        ],
        canvasData: TypesOfSetsCanvasData(
          showSubsetVenn: true,
          setAName: 'μ',
          setBName: 'M',
          onlyAElements: _allMonths.where((m) => !m.startsWith(letter)).take(5).toList()..add('...'),
          bothElements: matched,
          onlyBElements: const [],
          bIsSubsetOfA: true,
          headerLaTeX: '\\text{Universal Set } \\mu \\text{ (Months of Year)} \\longrightarrow \\text{Letter "$letter"}',
          subHeaderLaTeX: rosterLaTeX,
          card1Title: 'Universal Set',
          card1LaTeX: 'n(\\mu) = 12',
          card2Title: 'Subset Count',
          card2LaTeX: 'n = ${matched.length}',
          card3Title: 'Type',
          card3LaTeX: isEmpty ? '\\mathbf{\\text{Empty } (\\emptyset)}' : (isSingleton ? '\\mathbf{\\text{Singleton}}' : '\\mathbf{\\text{Finite}}'),
          mainBoxLaTeX: tableLaTeX,
          bottomSummaryLaTeX: '\\therefore \\; $rosterLaTeX \\quad (\\text{$setClass})',
        ),
      );
    }

    if (kind == 'special_rule') {
      String ruleTitle;
      String classification;
      String explanation;
      String notationLaTeX;

      if (rawInput == 'odd_and_even') {
        ruleTitle = '{x : x is both odd and even}';
        classification = 'Empty (Null / Void) Set (∅)';
        explanation =
        'No integer can simultaneously be divisible by 2 (even) and leave remainder 1 when divided by 2 (odd). Therefore, the set contains zero elements: ∅.';
        notationLaTeX = 'A = \\{\\} = \\emptyset, \\quad n(A) = 0';
      } else if (rawInput == 'fractions_0_1') {
        ruleTitle = '{A fraction between 0 and 1}';
        classification = 'Infinite Set';
        explanation =
        'Between 0 and 1 there are infinitely many fractions (e.g. 1/2, 1/3, 1/4, 2/5, 3/7, ...); it is impossible to finish listing them all.';
        notationLaTeX = 'A = \\left\\{\\frac{1}{2}, \\frac{1}{3}, \\frac{2}{3}, \\frac{1}{4}, \\dots\\right\\} \\; (\\text{Infinite})';
      } else if (rawInput == 'counting_numbers') {
        ruleTitle = '{x : x is a counting number}';
        classification = 'Infinite Set';
        explanation =
        'Counting (natural) numbers {1, 2, 3, 4, 5, ...} go on forever with no largest number.';
        notationLaTeX = '\\mathbb{N} = \\{1, 2, 3, 4, \\dots\\} \\; (\\text{Infinite})';
      } else {
        ruleTitle = '{Positive whole numbers less than 10}';
        classification = 'Finite Set (n = 9)';
        explanation =
        'All elements can be listed completely from 1 to 9: {1, 2, 3, 4, 5, 6, 7, 8, 9}, so the set is finite with cardinality 9.';
        notationLaTeX = 'A = \\{1, 2, 3, 4, 5, 6, 7, 8, 9\\}, \\quad n(A) = 9';
      }

      final String box =
          '\\begin{array}{|l|l|} \\hline '
          '\\textbf{Given Set} & \\text{${_escTeX(ruleTitle)}} \\\\ \\hline '
          '\\textbf{Representation} & $notationLaTeX \\\\ \\hline '
          '\\textbf{Set Type} & \\mathbf{\\text{$classification}} \\\\ \\hline '
          '\\end{array}';

      return TypesOfSetsResult(
        mode: 3,
        finalAnswersLaTeX: {
          'Set Type': '\\mathbf{\\text{$classification}}',
          'Notation': notationLaTeX,
        },
        workingsLaTeX: [
          '\\textbf{Set Classification Analysis: } \\text{${_escTeX(ruleTitle)}}',
          box,
        ],
        steps: [
          TypesOfSetsStep(
            title: 'Step 1: Test Whether Elements Exist & Can Be Counted Completely',
            description: '• $explanation',
            mathLinesLaTeX: [box],
          ),
        ],
        canvasData: TypesOfSetsCanvasData(
          showSubsetVenn: false,
          headerLaTeX: '\\text{Set Type Classification}',
          subHeaderLaTeX: notationLaTeX,
          card1Title: 'Rule',
          card1LaTeX: '\\text{Analyzed}',
          card2Title: 'Countable End?',
          card2LaTeX: classification.contains('Infinite') ? '\\text{No } (\\infty)' : '\\text{Yes}',
          card3Title: 'Classification',
          card3LaTeX: '\\mathbf{\\text{$classification}}',
          mainBoxLaTeX: box,
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{$classification}}',
        ),
      );
    }

    // Default: Classify custom roster list
    final parsed = _parseRoster(rawInput);
    final int count = parsed.distinct.length;
    String classification;
    if (parsed.isInfinite) {
      classification = 'Infinite Set';
    } else if (count == 0) {
      classification = 'Empty (Null / Void) Set (∅)';
    } else if (count == 1) {
      classification = 'Singleton (Unit) Set (n = 1)';
    } else {
      classification = 'Finite Set (n = $count)';
    }

    final String rosterLaTeX =
    _fmtSet('A', parsed.distinct, isInf: parsed.isInfinite);
    final String box =
        '\\begin{array}{|l|c|} \\hline '
        '\\textbf{Set} & $rosterLaTeX \\\\ \\hline '
        '\\textbf{Cardinality} & ${parsed.isInfinite ? '\\infty \\text{ (Uncountable end)}' : 'n(A) = $count'} \\\\ \\hline '
        '\\textbf{Classification} & \\mathbf{\\text{$classification}} \\\\ \\hline '
        '\\end{array}';

    return TypesOfSetsResult(
      mode: 3,
      finalAnswersLaTeX: {
        'Set': rosterLaTeX,
        'Classification': '\\mathbf{\\text{$classification}}',
      },
      workingsLaTeX: [
        '\\textbf{Classify the Given Set: } $rosterLaTeX',
        box,
      ],
      steps: [
        TypesOfSetsStep(
          title: 'Step 1: Inspect the Elements & Continuity Dots (\$\\dots\$)',
          description: parsed.isInfinite
              ? '• The continuity dots (\$\\dots\$) show that the elements go on without end, making this an **Infinite Set**.'
              : (count == 0
              ? '• The braces contain no elements (\$n(A) = 0\$), making this an **Empty (Null / Void) Set** denoted by \$\\emptyset\$ or \$\\{\\}\$.'
              : (count == 1
              ? '• The set contains exactly 1 element (\$n(A) = 1\$), making it a **Singleton (Unit) Set**.'
              : '• All $count distinct elements can be listed and counted completely, making this a **Finite Set** with \$n(A) = $count\$.')),
          mathLinesLaTeX: [box],
        ),
      ],
      canvasData: TypesOfSetsCanvasData(
        showSubsetVenn: false,
        headerLaTeX: '\\text{Set Classification: } \\mathbf{\\text{$classification}}',
        subHeaderLaTeX: rosterLaTeX,
        card1Title: 'Count',
        card1LaTeX: parsed.isInfinite ? '\\infty' : '$count',
        card2Title: 'Dots (...)?',
        card2LaTeX: parsed.isInfinite ? '\\text{Yes}' : '\\text{No}',
        card3Title: 'Set Type',
        card3LaTeX: '\\mathbf{\\text{$classification}}',
        mainBoxLaTeX: box,
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{$classification}}',
      ),
    );
  }
}