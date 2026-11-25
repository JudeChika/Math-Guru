import 'set_operations_models.dart';

class _ParsedSet {
  final List<String> elements;
  final String expansionNoteLaTeX;
  final String expansionNotePlain;
  final bool wasRule;

  const _ParsedSet({
    required this.elements,
    required this.expansionNoteLaTeX,
    required this.expansionNotePlain,
    required this.wasRule,
  });
}

class SetOperationsLogic {
  // ===========================================================================
  // CURATED PRACTICE & WAEC EXAMINATION PRESETS (No direct textbook page refs)
  // ===========================================================================
  static const List<SetOperationsPreset> examPresets = [
    SetOperationsPreset(
      chipLabel: "2-Set Full Venn: μ={1..19}, Even < 18, Primes < 15",
      mode: 0,
      universalInput: "1..19",
      set1Input: "2, 4, 6, 8, 10, 12, 14, 16",
      set2Input: "2, 3, 5, 7, 11, 13",
      setNames: "A,B",
    ),
    SetOperationsPreset(
      chipLabel: "Union & Intersection: A={3,4,5,6}, B={3,5,7,9,11}",
      mode: 0,
      universalInput: "",
      set1Input: "3, 4, 5, 6",
      set2Input: "3, 5, 7, 9, 11",
      setNames: "A,B",
    ),
    SetOperationsPreset(
      chipLabel: "Letters Intersection: A={a..f}, B={a,e,i,o,u}",
      mode: 0,
      universalInput: "",
      set1Input: "a, b, c, d, e, f",
      set2Input: "a, e, i, o, u",
      setNames: "A,B",
    ),
    SetOperationsPreset(
      chipLabel: "Disjoint Sets: {11,12,13,14} ∩ {w,x,y,z} = ∅",
      mode: 0,
      universalInput: "",
      set1Input: "11, 12, 13, 14",
      set2Input: "w, x, y, z",
      setNames: "A,B",
    ),
    SetOperationsPreset(
      chipLabel: "Complements & De Morgan: μ={a..h}, A={a..d}, B={b,d,f,h}",
      mode: 0,
      universalInput: "a, b, c, d, e, f, g, h",
      set1Input: "a, b, c, d",
      set2Input: "b, d, f, h",
      setNames: "A,B",
    ),
    SetOperationsPreset(
      chipLabel: "Inequality Complements: μ={0..15}, A={3≤x≤7}, B={8≤x≤10}",
      mode: 0,
      universalInput: "0 <= x <= 15",
      set1Input: "3 <= x <= 7",
      set2Input: "8 <= x <= 10",
      setNames: "A,B",
    ),
    SetOperationsPreset(
      chipLabel: "3-Set 8-Region Venn: μ={1..12}, P, Q, R",
      mode: 1,
      universalInput: "1..12",
      set1Input: "2, 4, 5, 7",
      set2Input: "1, 2, 5, 6, 8",
      set3Input: "1, 2, 4, 6, 9",
      setNames: "P,Q,R",
    ),
    SetOperationsPreset(
      chipLabel: "3-Set Union: A={a,b,c,d}, B={1,2,3,4}, C={g,b,c,e}",
      mode: 1,
      universalInput: "",
      set1Input: "a, b, c, d",
      set2Input: "1, 2, 3, 4",
      set3Input: "g, b, c, e",
      setNames: "A,B,C",
    ),
    SetOperationsPreset(
      chipLabel: "WAEC 3-Set Odd μ={1,3..21}: A, B, C Operations",
      mode: 1,
      universalInput: "1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21",
      set1Input: "1, 7, 11, 21",
      set2Input: "3, 7, 9, 11, 15, 21",
      set3Input: "1, 5, 9, 11, 21",
      setNames: "A,B,C",
    ),
    SetOperationsPreset(
      chipLabel: "3-Set Compound: P={1,2,3,4}, Q={2,4,5,6,8}, R={1,3,4,5,8,9}",
      mode: 1,
      universalInput: "1..9",
      set1Input: "1, 2, 3, 4",
      set2Input: "2, 4, 5, 6, 8",
      set3Input: "1, 3, 4, 5, 8, 9",
      setNames: "P,Q,R",
    ),
    SetOperationsPreset(
      chipLabel: "Set-Builder Inequality: μ={2≤x<5}, A={1<x<4}, B={-1≤x<3}",
      mode: 2,
      universalInput: "2 <= x < 5",
      set1Input: "1 < x < 4",
      set2Input: "-1 <= x < 3",
      set3Input: "",
      setNames: "A,B,C",
    ),
    SetOperationsPreset(
      chipLabel: "WAEC Distributive Proof: A ∩ (B ∪ C) = (A ∩ B) ∪ (A ∩ C)",
      mode: 2,
      universalInput: "-4 <= x <= 9",
      set1Input: "-4, -2, 0, 2, 4, 6, 8",
      set2Input: "0 <= x <= 9",
      set3Input: "-4 <= x <= 0",
      setNames: "A,B,C",
    ),
    SetOperationsPreset(
      chipLabel: "Quadratic Roots Set: B={x : x² − 5x + 6 = 0} vs A={2, 3, 5}",
      mode: 2,
      universalInput: "1..6",
      set1Input: "2, 3, 5",
      set2Input: "x^2 - 5x + 6 = 0",
      set3Input: "1, 3, 4",
      setNames: "A,B,C",
    ),
  ];

  // ===========================================================================
  // SMART SET PARSER (ROSTER, RANGE a..b, INEQUALITIES, QUADRATIC ROOTS)
  // ===========================================================================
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

  static String _fmtSet(String name, List<String> elems) {
    if (elems.isEmpty) return '$name = \\{\\} = \\emptyset';
    return '$name = \\{${elems.map(_fmtElem).join(', \\; ')}\\}';
  }

  static String _fmtBraces(List<String> elems) {
    if (elems.isEmpty) return '\\emptyset \\; (\\{\\})';
    return '\\{${elems.map(_fmtElem).join(', \\; ')}\\}';
  }

  static _ParsedSet _parseSmartSet(String rawInput, String setLabel) {
    final String raw = rawInput.trim().replaceAll('−', '-');
    if (raw.isEmpty) {
      return const _ParsedSet(
        elements: [],
        expansionNoteLaTeX: '',
        expansionNotePlain: '',
        wasRule: false,
      );
    }

    final String inner = raw.replaceAll('{', '').replaceAll('}', '').trim();

    // 1. Check for integer range shorthand: "a..b" (e.g. "1..19", "1..12")
    final RegExp dotsReg = RegExp(r'^([+-]?\d+)\s*\.\.\s*([+-]?\d+)$');
    final Match? dm = dotsReg.firstMatch(inner);
    if (dm != null) {
      final int start = int.parse(dm.group(1)!);
      final int end = int.parse(dm.group(2)!);
      if (end < start || (end - start) > 60) {
        throw const FormatException(
          'Integer range a..b must have a ≤ b and span at most 60 elements.',
        );
      }
      final List<String> elems = [for (int x = start; x <= end; x++) '$x'];
      return _ParsedSet(
        elements: elems,
        expansionNoteLaTeX:
        '\\bullet \\; $setLabel = \\{$start, ${start + 1}, \\dots, $end\\} = ${_fmtBraces(elems)}',
        expansionNotePlain:
        '• Expand range \$$start \\dots $end\$ into ${elems.length} integers for $setLabel.',
        wasRule: true,
      );
    }

    // 2. Check for compound inequality: "a <= x < b", "a < x <= b", "a <= x <= b", "a < x < b"
    final RegExp ineqReg = RegExp(
      r'^([+-]?\d+)\s*(<=|≤|<)\s*[a-zA-Z]\s*(<=|≤|<)\s*([+-]?\d+)$',
    );
    final Match? im = ineqReg.firstMatch(inner);
    if (im != null) {
      final int a = int.parse(im.group(1)!);
      final String op1 = im.group(2)!;
      final String op2 = im.group(3)!;
      final int b = int.parse(im.group(4)!);

      final bool incLeft = op1 == '<=' || op1 == '≤';
      final bool incRight = op2 == '<=' || op2 == '≤';
      final int first = incLeft ? a : a + 1;
      final int last = incRight ? b : b - 1;

      if (last - first > 60) {
        throw const FormatException(
          'Inequality integer range is too large (keep span ≤ 60).',
        );
      }
      final List<String> elems =
      first <= last ? [for (int x = first; x <= last; x++) '$x'] : [];

      final String op1TeX = incLeft ? '\\le' : '<';
      final String op2TeX = incRight ? '\\le' : '<';
      return _ParsedSet(
        elements: elems,
        expansionNoteLaTeX:
        '\\bullet \\; $setLabel = \\{x \\in \\mathbb{Z} : $a $op1TeX x $op2TeX $b\\} \\; (${incLeft ? 'includes $a' : 'excludes $a'}, \\; ${incRight ? 'includes $b' : 'excludes $b'}) \\implies ${_fmtBraces(elems)}',
        expansionNotePlain:
        '• Rule \$$a $op1TeX x $op2TeX $b\$ (${incLeft ? 'includes $a' : 'excludes $a'}, ${incRight ? 'includes $b' : 'excludes $b'}) gives \$$setLabel = ${_fmtBraces(elems)}\$.',
        wasRule: true,
      );
    }

    // 3. Check for quadratic equation root set: "x^2 - 5x + 6 = 0" or "x^2 - 5x - 6 = 0"
    final RegExp quadReg = RegExp(
      r'^x\^2\s*([+-]\s*\d*)x\s*([+-]\s*\d+)\s*=\s*0$',
      caseSensitive: false,
    );
    final Match? qm = quadReg.firstMatch(inner.replaceAll(' ', ''));
    if (qm != null) {
      final String bStr = qm.group(1)!;
      final int b = bStr == '+' ? 1 : (bStr == '-' ? -1 : int.parse(bStr));
      final int c = int.parse(qm.group(2)!);
      final int disc = b * b - 4 * c;
      final List<String> roots = [];
      String factorNote = '';
      if (disc >= 0) {
        int s = 0;
        while (s * s < disc) {
          s++;
        }
        if (s * s == disc) {
          if ((-b - s) % 2 == 0) {
            final int r1 = (-b - s) ~/ 2;
            final int r2 = (-b + s) ~/ 2;
            roots.add('$r1');
            if (r2 != r1) roots.add('$r2');
            final String f1 = r1 >= 0 ? '(x - $r1)' : '(x + ${r1.abs()})';
            final String f2 = r2 >= 0 ? '(x - $r2)' : '(x + ${r2.abs()})';
            factorNote = '$f1$f2 = 0 \\implies x = ${roots.join(' \\text{ or } ')}';
          }
        }
      }
      return _ParsedSet(
        elements: roots,
        expansionNoteLaTeX:
        '\\bullet \\; $setLabel = \\{x : x^2 ${b >= 0 ? '+ ${b}x' : '- ${b.abs()}x'} ${c >= 0 ? '+ $c' : '- ${c.abs()}'} = 0\\} \\implies $factorNote \\implies ${_fmtBraces(roots)}',
        expansionNotePlain:
        '• Factorise the quadratic equation: \$$factorNote\$, giving \$$setLabel = ${_fmtBraces(roots)}\$.',
        wasRule: true,
      );
    }

    // 4. Standard comma-separated roster (with automatic deduplication)
    final List<String> rawTokens = inner
        .split(RegExp(r'[,;\n]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final List<String> distinct = [];
    final Set<String> seen = {};
    for (final String t in rawTokens) {
      if (seen.add(t.toLowerCase())) {
        distinct.add(t);
      }
    }

    return _ParsedSet(
      elements: distinct,
      expansionNoteLaTeX: '\\bullet \\; ${_fmtSet(setLabel, distinct)}',
      expansionNotePlain: '• Listed set: \$$setLabel = ${_fmtBraces(distinct)}\$.',
      wasRule: false,
    );
  }

  // ===========================================================================
  // SET ALGEBRA HELPERS (PRESERVING ORIGINAL CASE & CLEAN ORDER)
  // ===========================================================================
  static List<String> _union(List<String> a, List<String> b) {
    final List<String> res = List<String>.from(a);
    final Set<String> keys = a.map((e) => e.toLowerCase()).toSet();
    for (final String x in b) {
      if (keys.add(x.toLowerCase())) {
        res.add(x);
      }
    }
    return _sortClean(res);
  }

  static List<String> _intersect(List<String> a, List<String> b) {
    final Set<String> keysB = b.map((e) => e.toLowerCase()).toSet();
    return _sortClean(
      a.where((x) => keysB.contains(x.toLowerCase())).toList(),
    );
  }

  static List<String> _diff(List<String> a, List<String> b) {
    final Set<String> keysB = b.map((e) => e.toLowerCase()).toSet();
    return _sortClean(
      a.where((x) => !keysB.contains(x.toLowerCase())).toList(),
    );
  }

  static List<String> _sortClean(List<String> list) {
    final List<String> copy = List<String>.from(list);
    if (copy.every((e) => double.tryParse(e) != null)) {
      copy.sort((x, y) => double.parse(x).compareTo(double.parse(y)));
    }
    return copy;
  }

  static bool _setsEqual(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    final Set<String> ka = a.map((e) => e.toLowerCase()).toSet();
    final Set<String> kb = b.map((e) => e.toLowerCase()).toSet();
    return ka.length == kb.length && ka.every(kb.contains);
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static SetOperationsResult solve({
    required int mode,
    required String universalInput,
    required String set1Input,
    required String set2Input,
    String set3Input = '',
    String setNamesRaw = 'A,B,C',
  }) {
    try {
      final List<String> names = setNamesRaw
          .split(',')
          .map((s) => s.trim().toUpperCase())
          .where((s) => s.isNotEmpty)
          .toList();
      final String n1 = names.isNotEmpty ? names[0][0] : 'A';
      final String n2 = names.length > 1 ? names[1][0] : 'B';
      final String n3 = names.length > 2 ? names[2][0] : 'C';

      if (mode == 0) {
        return _solveTwoSetOperations(universalInput, set1Input, set2Input, n1, n2);
      } else if (mode == 1) {
        return _solveThreeSetOperations(
            universalInput, set1Input, set2Input, set3Input, n1, n2, n3);
      } else {
        return _solveSetBuilderAndIdentities(
            universalInput, set1Input, set2Input, set3Input, n1, n2, n3);
      }
    } catch (e) {
      return SetOperationsResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your set inputs (use commas or inequality format like 2 <= x < 5).',
      );
    }
  }

  // ===========================================================================
  // MODE 0: 2-SET OPERATIONS (UNION, INTERSECTION, DISJOINT, COMPLEMENTS & DE MORGAN)
  // ===========================================================================
  static SetOperationsResult _solveTwoSetOperations(
      String uRaw,
      String aRaw,
      String bRaw,
      String nA,
      String nB,
      ) {
    final _ParsedSet pA = _parseSmartSet(aRaw, nA);
    final _ParsedSet pB = _parseSmartSet(bRaw, nB);

    if (pA.elements.isEmpty && pB.elements.isEmpty) {
      throw const FormatException(
        'Please enter elements (or an inequality rule) for Set A and Set B.',
      );
    }

    final bool hasExplicitU = uRaw.trim().isNotEmpty;
    final _ParsedSet pU = hasExplicitU
        ? _parseSmartSet(uRaw, '\\mu')
        : _ParsedSet(
      elements: _union(pA.elements, pB.elements),
      expansionNoteLaTeX: '',
      expansionNotePlain: '',
      wasRule: false,
    );

    // Ensure universal set contains all elements of A and B for Venn rendering
    final List<String> mu =
    hasExplicitU ? _union(pU.elements, _union(pA.elements, pB.elements)) : pU.elements;
    final List<String> setA = pA.elements;
    final List<String> setB = pB.elements;

    final List<String> aUnionB = _union(setA, setB);
    final List<String> aInterB = _intersect(setA, setB);
    final bool isDisjoint = aInterB.isEmpty;

    final List<String> onlyA = _diff(setA, setB);
    final List<String> onlyB = _diff(setB, setA);
    final List<String> outsideBoth = _diff(mu, aUnionB);

    final List<String> aComp = _diff(mu, setA);
    final List<String> bComp = _diff(mu, setB);
    final List<String> unionComp = _diff(mu, aUnionB);
    final List<String> interComp = _diff(mu, aInterB);
    final List<String> aCompInterBComp = _intersect(aComp, bComp);
    final List<String> aCompUnionBComp = _union(aComp, bComp);

    final String opsTableLaTeX =
        '\\begin{array}{|l|l|c|} \\hline '
        '\\textbf{Operation} & \\textbf{Resulting Set} & \\textbf{Count} \\\\ \\hline '
        '$nA \\cup $nB & ${_fmtBraces(aUnionB)} & ${aUnionB.length} \\\\ \\hline '
        '$nA \\cap $nB & ${_fmtBraces(aInterB)}${isDisjoint ? ' \\; (\\text{Disjoint!})' : ''} & ${aInterB.length} \\\\ \\hline '
        '${nA}\' = \\mu \\setminus $nA & ${_fmtBraces(aComp)} & ${aComp.length} \\\\ \\hline '
        '${nB}\' = \\mu \\setminus $nB & ${_fmtBraces(bComp)} & ${bComp.length} \\\\ \\hline '
        '($nA \\cup $nB)\' = ${nA}\' \\cap ${nB}\' & ${_fmtBraces(unionComp)} & ${unionComp.length} \\\\ \\hline '
        '($nA \\cap $nB)\' = ${nA}\' \\cup ${nB}\' & ${_fmtBraces(interComp)} & ${interComp.length} \\\\ \\hline '
        '\\end{array}';

    final List<String> workings = [
      '\\textbf{Step 1: List All Elements of } \\mu, \\; $nA, \\text{ and } $nB',
      if (hasExplicitU) pU.expansionNoteLaTeX else '\\bullet \\; \\mu = $nA \\cup $nB = ${_fmtBraces(mu)}',
      pA.expansionNoteLaTeX,
      pB.expansionNoteLaTeX,
      '\\text{Cardinalities: } n(\\mu) = ${mu.length}, \\quad n($nA) = ${setA.length}, \\quad n($nB) = ${setB.length}',
      '',
      '\\textbf{Step 2: Union } ($nA \\cup $nB) \\textbf{ — Combine All Elements Without Repetition}',
      '$nA \\cup $nB = \\mathbf{${_fmtBraces(aUnionB)}} \\quad (n($nA \\cup $nB) = ${aUnionB.length})',
      if (aInterB.isNotEmpty)
        '\\text{Note: Common element(s) } ${_fmtBraces(aInterB)} \\text{ appear in both sets, so each is listed only ONCE!}',
      '',
      '\\textbf{Step 3: Intersection } ($nA \\cap $nB) \\textbf{ — Elements Common to Both Sets}',
      if (isDisjoint) ...[
        '$nA \\cap $nB = \\mathbf{\\emptyset} \\; (\\{\\})',
        '\\text{Since } $nA \\cap $nB = \\emptyset, \\text{ sets } $nA \\text{ and } $nB \\text{ are \\textbf{DISJOINT SETS}!}',
      ] else
        '$nA \\cap $nB = \\mathbf{${_fmtBraces(aInterB)}} \\quad (n($nA \\cap $nB) = ${aInterB.length})',
      '',
      '\\textbf{Step 4: Complements } (${nA}\', \\; ${nB}\') \\textbf{ \\& De Morgan\'s Laws (Inside } \\mu\\textbf{)}',
      '\\bullet \\; ${nA}\' = \\mu \\setminus $nA = \\mathbf{${_fmtBraces(aComp)}}',
      '\\bullet \\; ${nB}\' = \\mu \\setminus $nB = \\mathbf{${_fmtBraces(bComp)}}',
      '\\bullet \\; ($nA \\cup $nB)\' = \\mu \\setminus ($nA \\cup $nB) = \\mathbf{${_fmtBraces(unionComp)}}',
      '\\bullet \\; ${nA}\' \\cap ${nB}\' = \\mathbf{${_fmtBraces(aCompInterBComp)}} \\; \\implies ($nA \\cup $nB)\' = ${nA}\' \\cap ${nB}\' \\; \\checkmark',
      '\\bullet \\; ($nA \\cap $nB)\' = \\mu \\setminus ($nA \\cap $nB) = \\mathbf{${_fmtBraces(interComp)}}',
      '\\bullet \\; ${nA}\' \\cup ${nB}\' = \\mathbf{${_fmtBraces(aCompUnionBComp)}} \\; \\implies ($nA \\cap $nB)\' = ${nA}\' \\cup ${nB}\' \\; \\checkmark',
    ];

    final List<SetOperationsStep> steps = [
      SetOperationsStep(
        title: 'Step 1: List the Universal Set (\$\\mu\$), Set \$$nA\$, and Set \$$nB\$',
        description:
        '${hasExplicitU ? '${pU.expansionNotePlain}\n' : '• No separate universal set was entered, so we take \$\\mu = $nA \\cup $nB\$.\n'}${pA.expansionNotePlain}\n${pB.expansionNotePlain}\n• Cardinalities: \$n(\\mu) = ${mu.length}\$, \$n($nA) = ${setA.length}\$, \$n($nB) = ${setB.length}\$.',
        mathLinesLaTeX: [
          _fmtSet('\\mu', mu),
          _fmtSet(nA, setA),
          _fmtSet(nB, setB),
        ],
      ),
      SetOperationsStep(
        title: 'Step 2: Find the Union (\$$nA \\cup $nB\$)',
        description:
        '• The **union** (\$$nA \\cup $nB\$) collects EVERY element in \$$nA\$, in \$$nB\$, or in both — listing each distinct element ONLY ONCE.\n'
            '• ${aInterB.isEmpty ? 'No elements overlap, so we combine all elements directly.' : 'Shared element(s) \$${_fmtBraces(aInterB)}\$ are not repeated.'}',
        mathLinesLaTeX: ['$nA \\cup $nB = \\mathbf{${_fmtBraces(aUnionB)}}'],
      ),
      SetOperationsStep(
        title: 'Step 3: Find the Intersection (\$$nA \\cap $nB\$) & Check Disjointness',
        description: isDisjoint
            ? '• Comparing every element of \$$nA\$ with \$$nB\$ shows **no common elements**.\n• Because \$$nA \\cap $nB = \\emptyset\$, sets \$$nA\$ and \$$nB\$ are called **DISJOINT SETS** (drawn as separated circles in the Venn diagram!).'
            : '• The **intersection** (\$$nA \\cap $nB\$) contains ONLY the elements that appear in BOTH \$$nA\$ and \$$nB\$: \$${_fmtBraces(aInterB)}\$.',
        mathLinesLaTeX: [
          '$nA \\cap $nB = \\mathbf{${_fmtBraces(aInterB)}}',
        ],
      ),
      SetOperationsStep(
        title: 'Step 4: Find Complements (\$${nA}\', ${nB}\'\$) & Verify De Morgan\'s Laws',
        description:
        '• The **complement** \$${nA}\'\$ (also written \$${nA}^c\$) contains all elements in the universal set \$\\mu\$ that are NOT in \$$nA\$.\n'
            '• Removing \$$nA\$ from \$\\mu\$ gives \$${nA}\' = ${_fmtBraces(aComp)}\$, and removing \$$nB\$ from \$\\mu\$ gives \$${nB}\' = ${_fmtBraces(bComp)}\$.\n'
            '• Notice that De Morgan\'s Laws hold identically: \$($nA \\cup $nB)\' = ${nA}\' \\cap ${nB}\'\$ and \$($nA \\cap $nB)\' = ${nA}\' \\cup ${nB}\'\$.',
        mathLinesLaTeX: [opsTableLaTeX],
      ),
    ];

    return SetOperationsResult(
      mode: 0,
      finalAnswersLaTeX: {
        'Union ($nA ∪ $nB)': '\\mathbf{${_fmtBraces(aUnionB)}}',
        'Intersection ($nA ∩ $nB)':
        '\\mathbf{${_fmtBraces(aInterB)}}${isDisjoint ? ' \\; (\\text{Disjoint})' : ''}',
        'Complement (${nA}\')': '\\mathbf{${_fmtBraces(aComp)}}',
        'Complement (${nB}\')': '\\mathbf{${_fmtBraces(bComp)}}',
        '($nA ∪ $nB)\'': '\\mathbf{${_fmtBraces(unionComp)}}',
        '($nA ∩ $nB)\'': '\\mathbf{${_fmtBraces(interComp)}}',
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: SetOperationsCanvasData(
        vennType: 0,
        set1Name: nA,
        set2Name: nB,
        only1: onlyA,
        only2: onlyB,
        both12: aInterB,
        outsideAll: outsideBoth,
        headerLaTeX: '\\text{2-Set Venn Diagram in } \\mu: \\; n(\\mu) = ${mu.length}',
        subHeaderLaTeX: isDisjoint
            ? '$nA \\cap $nB = \\emptyset \\; (\\text{Disjoint Sets}) \\quad | \\quad n($nA \\cup $nB) = ${aUnionB.length}'
            : '$nA \\cap $nB = ${_fmtBraces(aInterB)} \\quad | \\quad n($nA \\cup $nB) = ${aUnionB.length}',
        card1Title: '$nA ∪ $nB',
        card1LaTeX: 'n = ${aUnionB.length}',
        card2Title: '$nA ∩ $nB',
        card2LaTeX: isDisjoint ? '\\emptyset \\; (\\text{Disjoint})' : 'n = ${aInterB.length}',
        card3Title: 'Outside ($nA∪$nB)\'',
        card3LaTeX: 'n = ${outsideBoth.length}',
        mainBoxLaTeX: opsTableLaTeX,
        bottomSummaryLaTeX:
        '\\text{4 Disjoint Regions Sum Check: } ${onlyA.length} + ${aInterB.length} + ${onlyB.length} + ${outsideBoth.length} = \\mathbf{${mu.length} = n(\\mu)} \\; \\checkmark',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: 3-SET OPERATIONS & 8-REGION DECOMPOSITION (μ, P, Q, R)
  // ===========================================================================
  static SetOperationsResult _solveThreeSetOperations(
      String uRaw,
      String s1Raw,
      String s2Raw,
      String s3Raw,
      String n1,
      String n2,
      String n3,
      ) {
    final _ParsedSet p1 = _parseSmartSet(s1Raw, n1);
    final _ParsedSet p2 = _parseSmartSet(s2Raw, n2);
    final _ParsedSet p3 = _parseSmartSet(s3Raw, n3);

    if (p1.elements.isEmpty && p2.elements.isEmpty && p3.elements.isEmpty) {
      throw FormatException(
        'Please enter elements for Sets $n1, $n2, and $n3.',
      );
    }

    final List<String> s1 = p1.elements;
    final List<String> s2 = p2.elements;
    final List<String> s3 = p3.elements;

    final List<String> unionAll = _union(_union(s1, s2), s3);
    final bool hasExplicitU = uRaw.trim().isNotEmpty;
    final _ParsedSet pU = hasExplicitU
        ? _parseSmartSet(uRaw, '\\mu')
        : _ParsedSet(
      elements: unionAll,
      expansionNoteLaTeX: '',
      expansionNotePlain: '',
      wasRule: false,
    );
    final List<String> mu =
    hasExplicitU ? _union(pU.elements, unionAll) : unionAll;

    // Pairwise & triple intersections
    final List<String> inter12 = _intersect(s1, s2);
    final List<String> inter13 = _intersect(s1, s3);
    final List<String> inter23 = _intersect(s2, s3);
    final List<String> allThree = _intersect(inter12, s3);

    // 8 Disjoint Regions (Always computed from center outward!)
    final List<String> only12Not3 = _diff(inter12, allThree);
    final List<String> only13Not2 = _diff(inter13, allThree);
    final List<String> only23Not1 = _diff(inter23, allThree);
    final List<String> only1 = _diff(s1, _union(s2, s3));
    final List<String> only2 = _diff(s2, _union(s1, s3));
    final List<String> only3 = _diff(s3, _union(s1, s2));
    final List<String> outsideAll = _diff(mu, unionAll);

    // Common WAEC combined 3-set expressions
    final List<String> union12 = _union(s1, s2);
    final List<String> union23 = _union(s2, s3);
    final List<String> union13 = _union(s1, s3);
    final List<String> n1InterU23 = _intersect(s1, union23);
    final List<String> n3UnionI12 = _union(s3, inter12);
    final List<String> u12InterU23 = _intersect(union12, union23);

    final String regionsTableLaTeX =
        '\\begin{array}{|l|l|c|} \\hline '
        '\\textbf{Disjoint Region} & \\textbf{Elements} & \\textbf{Count} \\\\ \\hline '
        '\\textbf{1. Center (Blue): } $n1 \\cap $n2 \\cap $n3 & ${_fmtBraces(allThree)} & ${allThree.length} \\\\ \\hline '
        '\\textbf{2. Only $n1 \\& $n2: } $n1 \\cap $n2 \\cap ${n3}\' & ${_fmtBraces(only12Not3)} & ${only12Not3.length} \\\\ \\hline '
        '\\textbf{3. Only $n1 \\& $n3: } $n1 \\cap $n3 \\cap ${n2}\' & ${_fmtBraces(only13Not2)} & ${only13Not2.length} \\\\ \\hline '
        '\\textbf{4. Only $n2 \\& $n3: } ${n1}\' \\cap $n2 \\cap $n3 & ${_fmtBraces(only23Not1)} & ${only23Not1.length} \\\\ \\hline '
        '\\textbf{5. Only $n1: } $n1 \\cap ${n2}\' \\cap ${n3}\' & ${_fmtBraces(only1)} & ${only1.length} \\\\ \\hline '
        '\\textbf{6. Only $n2: } ${n1}\' \\cap $n2 \\cap ${n3}\' & ${_fmtBraces(only2)} & ${only2.length} \\\\ \\hline '
        '\\textbf{7. Only $n3: } ${n1}\' \\cap ${n2}\' \\cap $n3 & ${_fmtBraces(only3)} & ${only3.length} \\\\ \\hline '
        '\\textbf{8. Outside: } ($n1 \\cup $n2 \\cup $n3)\' & ${_fmtBraces(outsideAll)} & ${outsideAll.length} \\\\ \\hline '
        '\\end{array}';

    final int sum8 = allThree.length +
        only12Not3.length +
        only13Not2.length +
        only23Not1.length +
        only1.length +
        only2.length +
        only3.length +
        outsideAll.length;

    final List<String> workings = [
      '\\textbf{Step 1: List } \\mu, \\; $n1, \\; $n2, \\text{ and } $n3',
      _fmtSet('\\mu', mu),
      _fmtSet(n1, s1),
      _fmtSet(n2, s2),
      _fmtSet(n3, s3),
      '',
      '\\textbf{Step 2: Decompose into All 8 Disjoint Venn Regions (Center Outward!)}',
      regionsTableLaTeX,
      '\\text{8-Region Total Check: } ${allThree.length} + ${only12Not3.length} + ${only13Not2.length} + ${only23Not1.length} + ${only1.length} + ${only2.length} + ${only3.length} + ${outsideAll.length} = \\mathbf{$sum8 = n(\\mu)} \\; \\checkmark',
      '',
      '\\textbf{Step 3: Standard 3-Set Operations (Unions, Intersections \\& Combined Expressions)}',
      '\\bullet \\; $n1 \\cup $n2 = ${_fmtBraces(union12)}, \\quad $n2 \\cup $n3 = ${_fmtBraces(union23)}, \\quad $n1 \\cup $n3 = ${_fmtBraces(union13)}',
      '\\bullet \\; $n1 \\cup $n2 \\cup $n3 = \\mathbf{${_fmtBraces(unionAll)}}',
      '\\bullet \\; $n1 \\cap $n2 = ${_fmtBraces(inter12)}, \\quad $n2 \\cap $n3 = ${_fmtBraces(inter23)}, \\quad $n1 \\cap $n3 = ${_fmtBraces(inter13)}',
      '\\bullet \\; $n1 \\cap $n2 \\cap $n3 = \\mathbf{${_fmtBraces(allThree)}}',
      '\\bullet \\; $n1 \\cap ($n2 \\cup $n3) = \\mathbf{${_fmtBraces(n1InterU23)}}',
      '\\bullet \\; $n3 \\cup ($n1 \\cap $n2) = \\mathbf{${_fmtBraces(n3UnionI12)}}',
      '\\bullet \\; ($n1 \\cup $n2) \\cap ($n2 \\cup $n3) = \\mathbf{${_fmtBraces(u12InterU23)}}',
    ];

    final List<SetOperationsStep> steps = [
      SetOperationsStep(
        title: 'Step 1: Always Start From the Very Center (\$$n1 \\cap $n2 \\cap $n3\$)',
        description:
        '• When filling a 3-circle Venn diagram, ALWAYS find the triple intersection first so no element is double-counted!\n'
            '• Elements appearing in ALL three sets: \$$n1 \\cap $n2 \\cap $n3 = ${_fmtBraces(allThree)}\$.',
        mathLinesLaTeX: ['$n1 \\cap $n2 \\cap $n3 = \\mathbf{${_fmtBraces(allThree)}}'],
      ),
      SetOperationsStep(
        title: 'Step 2: Fill the Three Pairwise-Only Regions (Subtracting the Center)',
        description:
        '• Remove the center elements from each pairwise intersection:\n'
            '  - \$$n1 \\cap $n2 \\cap ${n3}\' = ${_fmtBraces(only12Not3)}\$\n'
            '  - \$$n1 \\cap $n3 \\cap ${n2}\' = ${_fmtBraces(only13Not2)}\$\n'
            '  - \$${n1}\' \\cap $n2 \\cap $n3 = ${_fmtBraces(only23Not1)}\$',
        mathLinesLaTeX: [
          '$n1 \\cap $n2 \\cap ${n3}\' = ${_fmtBraces(only12Not3)}',
          '$n1 \\cap $n3 \\cap ${n2}\' = ${_fmtBraces(only13Not2)}',
          '${n1}\' \\cap $n2 \\cap $n3 = ${_fmtBraces(only23Not1)}',
        ],
      ),
      SetOperationsStep(
        title: 'Step 3: Fill the Three "Only-One-Set" Regions & Outside Region',
        description:
        '• Subtract all overlapping elements from each circle to find the elements belonging exclusively to \$$n1\$ (\$${_fmtBraces(only1)}\$), \$$n2\$ (\$${_fmtBraces(only2)}\$), and \$$n3\$ (\$${_fmtBraces(only3)}\$).\n'
            '• Any remaining elements of \$\\mu\$ go outside all 3 circles: \$($n1 \\cup $n2 \\cup $n3)\' = ${_fmtBraces(outsideAll)}\$.',
        mathLinesLaTeX: [regionsTableLaTeX],
      ),
      SetOperationsStep(
        title: 'Step 4: Evaluate Combined WAEC 3-Set Expressions',
        description:
        '• Always evaluate expressions inside brackets first before applying the outer \$\\cup\$ or \$\\cap\$ operation.',
        mathLinesLaTeX: [
          '$n1 \\cap ($n2 \\cup $n3) = \\mathbf{${_fmtBraces(n1InterU23)}}',
          '$n3 \\cup ($n1 \\cap $n2) = \\mathbf{${_fmtBraces(n3UnionI12)}}',
          '($n1 \\cup $n2) \\cap ($n2 \\cup $n3) = \\mathbf{${_fmtBraces(u12InterU23)}}',
        ],
      ),
    ];

    return SetOperationsResult(
      mode: 1,
      finalAnswersLaTeX: {
        '$n1 ∪ $n2 ∪ $n3': '\\mathbf{${_fmtBraces(unionAll)}}',
        '$n1 ∩ $n2 ∩ $n3': '\\mathbf{${_fmtBraces(allThree)}}',
        '($n1 ∪ $n2 ∪ $n3)\'': '\\mathbf{${_fmtBraces(outsideAll)}}',
        '$n1 ∩ ($n2 ∪ $n3)': '\\mathbf{${_fmtBraces(n1InterU23)}}',
        '$n3 ∪ ($n1 ∩ $n2)': '\\mathbf{${_fmtBraces(n3UnionI12)}}',
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: SetOperationsCanvasData(
        vennType: 1,
        set1Name: n1,
        set2Name: n2,
        set3Name: n3,
        only1: only1,
        only2: only2,
        only3: only3,
        only12Not3: only12Not3,
        only13Not2: only13Not2,
        only23Not1: only23Not1,
        allThree: allThree,
        outsideAll: outsideAll,
        headerLaTeX: '\\text{3-Set 8-Region Venn Diagram in } \\mu \\; (n(\\mu) = ${mu.length})',
        subHeaderLaTeX:
        '\\text{Center } ($n1 \\cap $n2 \\cap $n3) = ${_fmtBraces(allThree)} \\quad | \\quad \\text{Outside} = ${_fmtBraces(outsideAll)}',
        card1Title: 'Center (All 3)',
        card1LaTeX: _fmtBraces(allThree),
        card2Title: 'Union ($n1∪$n2∪$n3)',
        card2LaTeX: 'n = ${unionAll.length}',
        card3Title: 'Outside (All 3)\'',
        card3LaTeX: 'n = ${outsideAll.length}',
        mainBoxLaTeX: regionsTableLaTeX,
        bottomSummaryLaTeX:
        '\\text{All 8 Regions Verified: Sum} = $sum8 = n(\\mu) \\; \\checkmark',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: SET-BUILDER INEQUALITY / QUADRATIC RULES & DISTRIBUTIVE LAW VERIFIER
  // ===========================================================================
  static SetOperationsResult _solveSetBuilderAndIdentities(
      String uRaw,
      String aRaw,
      String bRaw,
      String cRaw,
      String nA,
      String nB,
      String nC,
      ) {
    final _ParsedSet pA = _parseSmartSet(aRaw, nA);
    final _ParsedSet pB = _parseSmartSet(bRaw, nB);
    final bool hasC = cRaw.trim().isNotEmpty;
    final _ParsedSet pC =
    hasC ? _parseSmartSet(cRaw, nC) : const _ParsedSet(elements: [], expansionNoteLaTeX: '', expansionNotePlain: '', wasRule: false);

    if (pA.elements.isEmpty && pB.elements.isEmpty) {
      throw const FormatException(
        'Enter set-builder inequalities (e.g. 1 < x < 4), quadratic root rules (x^2 - 5x + 6 = 0), or rosters.',
      );
    }

    final bool hasExplicitU = uRaw.trim().isNotEmpty;
    final _ParsedSet pU = hasExplicitU
        ? _parseSmartSet(uRaw, '\\mu')
        : _ParsedSet(
      elements: _union(_union(pA.elements, pB.elements), pC.elements),
      expansionNoteLaTeX: '',
      expansionNotePlain: '',
      wasRule: false,
    );

    // If only 2 sets (e.g. μ={2≤x<5}, A={1<x<4}, B={-1≤x<3}), compute intersection & De Morgan!
    if (!hasC) {
      final List<String> aInterB = _intersect(pA.elements, pB.elements);
      final List<String> aUnionB = _union(pA.elements, pB.elements);
      final List<String> mu = _union(pU.elements, aUnionB);
      final List<String> aComp = _diff(mu, pA.elements);
      final List<String> bComp = _diff(mu, pB.elements);
      final List<String> lhsDeMorgan = _diff(mu, aUnionB);
      final List<String> rhsDeMorgan = _intersect(aComp, bComp);
      final bool dmHolds = _setsEqual(lhsDeMorgan, rhsDeMorgan);

      final String box =
          '\\begin{array}{|l|l|} \\hline '
          '\\textbf{Expanded } \\mu & ${_fmtBraces(pU.elements)} \\\\ \\hline '
          '\\textbf{Expanded } $nA & ${_fmtBraces(pA.elements)} \\\\ \\hline '
          '\\textbf{Expanded } $nB & ${_fmtBraces(pB.elements)} \\\\ \\hline '
          '\\textbf{Intersection } ($nA \\cap $nB) & \\mathbf{${_fmtBraces(aInterB)}} \\\\ \\hline '
          '\\textbf{De Morgan Check} & ($nA \\cup $nB)\' = ${nA}\' \\cap ${nB}\' = \\mathbf{${_fmtBraces(lhsDeMorgan)}} \\; ${dmHolds ? '\\checkmark' : '\\times'} \\\\ \\hline '
          '\\end{array}';

      return SetOperationsResult(
        mode: 2,
        finalAnswersLaTeX: {
          '$nA (Listed)': _fmtBraces(pA.elements),
          '$nB (Listed)': _fmtBraces(pB.elements),
          '$nA ∩ $nB': '\\mathbf{${_fmtBraces(aInterB)}}',
          'De Morgan Law': dmHolds ? '\\mathbf{\\text{Verified } \\checkmark}' : '\\text{Check}',
        },
        workingsLaTeX: [
          '\\textbf{Step 1: Convert Every Set-Builder Inequality / Rule into a Listed Roster}',
          if (hasExplicitU) pU.expansionNoteLaTeX,
          pA.expansionNoteLaTeX,
          pB.expansionNoteLaTeX,
          '',
          '\\textbf{Step 2: Evaluate } $nA \\cap $nB, \\; $nA \\cup $nB \\textbf{ \\& Verify De Morgan\'s Law}',
          '$nA \\cap $nB = \\mathbf{${_fmtBraces(aInterB)}}',
          '$nA \\cup $nB = \\mathbf{${_fmtBraces(aUnionB)}}',
          '\\text{LHS: } ($nA \\cup $nB)\' = \\mathbf{${_fmtBraces(lhsDeMorgan)}}',
          '\\text{RHS: } ${nA}\' \\cap ${nB}\' = ${_fmtBraces(aComp)} \\cap ${_fmtBraces(bComp)} = \\mathbf{${_fmtBraces(rhsDeMorgan)}}',
          '\\therefore \\; \\text{LHS} = \\text{RHS} \\implies ($nA \\cup $nB)\' = ${nA}\' \\cap ${nB}\' \\quad \\checkmark',
        ],
        steps: [
          SetOperationsStep(
            title: 'Step 1: Expand All Set-Builder Rules into Explicit Lists',
            description:
            '${hasExplicitU ? '${pU.expansionNotePlain}\n' : ''}${pA.expansionNotePlain}\n${pB.expansionNotePlain}',
            mathLinesLaTeX: [
              if (hasExplicitU) pU.expansionNoteLaTeX,
              pA.expansionNoteLaTeX,
              pB.expansionNoteLaTeX,
            ],
          ),
          SetOperationsStep(
            title: 'Step 2: Compute \$$nA \\cap $nB\$ & Verify De Morgan\'s Identity',
            description:
            '• Common elements: \$$nA \\cap $nB = ${_fmtBraces(aInterB)}\$.\n'
                '• Both \$($nA \\cup $nB)\'\$ and \$${nA}\' \\cap ${nB}\'\$ equal \$${_fmtBraces(lhsDeMorgan)}\$, confirming De Morgan\'s Law!',
            mathLinesLaTeX: [box],
          ),
        ],
        canvasData: SetOperationsCanvasData(
          vennType: 0,
          set1Name: nA,
          set2Name: nB,
          only1: _diff(pA.elements, pB.elements),
          only2: _diff(pB.elements, pA.elements),
          both12: aInterB,
          outsideAll: _diff(mu, aUnionB),
          headerLaTeX: '\\text{Set-Builder Rule Expansion \\& Operations}',
          subHeaderLaTeX: '$nA \\cap $nB = \\mathbf{${_fmtBraces(aInterB)}}',
          card1Title: 'Set $nA',
          card1LaTeX: 'n = ${pA.elements.length}',
          card2Title: 'Set $nB',
          card2LaTeX: 'n = ${pB.elements.length}',
          card3Title: '$nA ∩ $nB',
          card3LaTeX: '\\mathbf{${_fmtBraces(aInterB)}}',
          mainBoxLaTeX: box,
          bottomSummaryLaTeX: '\\therefore \\; $nA \\cap $nB = \\mathbf{${_fmtBraces(aInterB)}}',
        ),
      );
    }

    // 3-Set WAEC Distributive Law Verifier: A ∩ (B ∪ C) = (A ∩ B) ∪ (A ∩ C)
    final List<String> sA = pA.elements;
    final List<String> sB = pB.elements;
    final List<String> sC = pC.elements;

    final List<String> bUnionC = _union(sB, sC);
    final List<String> lhsDist = _intersect(sA, bUnionC);

    final List<String> aInterB = _intersect(sA, sB);
    final List<String> aInterC = _intersect(sA, sC);
    final List<String> rhsDist = _union(aInterB, aInterC);

    final bool distHolds = _setsEqual(lhsDist, rhsDist);
    final List<String> bInterC = _intersect(sB, sC);
    final List<String> mu = _union(pU.elements, _union(_union(sA, sB), sC));

    final String proofTable =
        '\\begin{array}{|l|l|} \\hline '
        '\\textbf{Step (LHS 1): } $nB \\cup $nC & ${_fmtBraces(bUnionC)} \\\\ \\hline '
        '\\textbf{Step (LHS 2): } $nA \\cap ($nB \\cup $nC) & \\mathbf{${_fmtBraces(lhsDist)}} \\\\ \\hline '
        '\\textbf{Step (RHS 1): } $nA \\cap $nB & ${_fmtBraces(aInterB)} \\\\ \\hline '
        '\\textbf{Step (RHS 2): } $nA \\cap $nC & ${_fmtBraces(aInterC)} \\\\ \\hline '
        '\\textbf{Step (RHS 3): } ($nA \\cap $nB) \\cup ($nA \\cap $nC) & \\mathbf{${_fmtBraces(rhsDist)}} \\\\ \\hline '
        '\\textbf{Conclusion} & \\mathbf{\\text{LHS} = \\text{RHS } (${distHolds ? '\\text{PROVEN } \\checkmark' : '\\times'})} \\\\ \\hline '
        '\\end{array}';

    return SetOperationsResult(
      mode: 2,
      finalAnswersLaTeX: {
        '$nB ∩ $nC': _fmtBraces(bInterC),
        'LHS: $nA ∩ ($nB ∪ $nC)': '\\mathbf{${_fmtBraces(lhsDist)}}',
        'RHS: ($nA∩$nB) ∪ ($nA∩$nC)': '\\mathbf{${_fmtBraces(rhsDist)}}',
        'Distributive Law': '\\mathbf{\\text{LHS = RHS (Proven } \\checkmark\\text{)}}',
      },
      workingsLaTeX: [
        '\\textbf{WAEC Proof: Show that } $nA \\cap ($nB \\cup $nC) = ($nA \\cap $nB) \\cup ($nA \\cap $nC)',
        '',
        '\\textbf{Step 1: List All Elements of } $nA, \\; $nB, \\text{ and } $nC',
        pA.expansionNoteLaTeX,
        pB.expansionNoteLaTeX,
        pC.expansionNoteLaTeX,
        '',
        '\\textbf{Step 2: Evaluate the Left-Hand Side (LHS)}',
        '\\bullet \\; $nB \\cup $nC = ${_fmtBraces(bUnionC)}',
        '\\bullet \\; \\text{LHS} = $nA \\cap ($nB \\cup $nC) = \\mathbf{${_fmtBraces(lhsDist)}}',
        '',
        '\\textbf{Step 3: Evaluate the Right-Hand Side (RHS)}',
        '\\bullet \\; $nA \\cap $nB = ${_fmtBraces(aInterB)}',
        '\\bullet \\; $nA \\cap $nC = ${_fmtBraces(aInterC)}',
        '\\bullet \\; \\text{RHS} = ($nA \\cap $nB) \\cup ($nA \\cap $nC) = \\mathbf{${_fmtBraces(rhsDist)}}',
        '',
        '\\textbf{Step 4: Compare LHS and RHS}',
        '\\text{Since } \\text{LHS} = ${_fmtBraces(lhsDist)} = \\text{RHS}, \\; \\mathbf{$nA \\cap ($nB \\cup $nC) = ($nA \\cap $nB) \\cup ($nA \\cap $nC)} \\text{ is proven! } \\checkmark',
      ],
      steps: [
        SetOperationsStep(
          title: 'Step 1: Expand Any Set-Builder Rules into Listed Sets',
          description:
          '${pA.expansionNotePlain}\n${pB.expansionNotePlain}\n${pC.expansionNotePlain}',
          mathLinesLaTeX: [
            pA.expansionNoteLaTeX,
            pB.expansionNoteLaTeX,
            pC.expansionNoteLaTeX,
          ],
        ),
        SetOperationsStep(
          title: 'Step 2: Evaluate LHS = \$$nA \\cap ($nB \\cup $nC)\$',
          description:
          '• First find the union inside the brackets: \$$nB \\cup $nC = ${_fmtBraces(bUnionC)}\$.\n'
              '• Next intersect with \$$nA\$: \$$nA \\cap ($nB \\cup $nC) = ${_fmtBraces(lhsDist)}\$.',
          mathLinesLaTeX: [
            '$nB \\cup $nC = ${_fmtBraces(bUnionC)}',
            '\\text{LHS} = $nA \\cap ($nB \\cup $nC) = \\mathbf{${_fmtBraces(lhsDist)}}',
          ],
        ),
        SetOperationsStep(
          title: 'Step 3: Evaluate RHS = \$($nA \\cap $nB) \\cup ($nA \\cap $nC)\$ & Conclude',
          description:
          '• Find \$$nA \\cap $nB = ${_fmtBraces(aInterB)}\$ and \$$nA \\cap $nC = ${_fmtBraces(aInterC)}\$.\n'
              '• Take their union: \$${_fmtBraces(rhsDist)}\$. Since **LHS = RHS**, the distributive identity is proven!',
          mathLinesLaTeX: [proofTable],
        ),
      ],
      canvasData: SetOperationsCanvasData(
        vennType: 2,
        headerLaTeX:
        '\\text{Distributive Law Proof: } $nA \\cap ($nB \\cup $nC) = ($nA \\cap $nB) \\cup ($nA \\cap $nC)',
        subHeaderLaTeX:
        '\\text{LHS} = ${_fmtBraces(lhsDist)} = \\text{RHS} \\quad \\checkmark',
        card1Title: 'LHS',
        card1LaTeX: '\\mathbf{${_fmtBraces(lhsDist)}}',
        card2Title: 'RHS',
        card2LaTeX: '\\mathbf{${_fmtBraces(rhsDist)}}',
        card3Title: 'Status',
        card3LaTeX: '\\mathbf{\\text{PROVEN } \\checkmark}',
        mainBoxLaTeX: proofTable,
        bottomSummaryLaTeX:
        '\\therefore \\; $nA \\cap ($nB \\cup $nC) = ($nA \\cap $nB) \\cup ($nA \\cap $nC) = \\mathbf{${_fmtBraces(lhsDist)}}',
      ),
    );
  }
}