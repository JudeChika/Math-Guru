import 'venn_problems_models.dart';

class VennProblemsLogic {
  // ===========================================================================
  // CURATED PRACTICE & WAEC EXAMINATION PRESETS (No direct textbook page refs)
  // ===========================================================================
  static const List<VennProblemPreset> examPresets = [
    VennProblemPreset(
      chipLabel: "WAEC 2-Set: French (20) & History (23), Total 40, Neither 6",
      mode: 0,
      nameA: "French",
      nameB: "History",
      totalU: "40",
      nA: "20",
      nB: "23",
      nAB: "x",
      neither: "6",
    ),
    VennProblemPreset(
      chipLabel: "2-Set Survey: Chemistry (350) & Physics (200), Total 500, Neither 90",
      mode: 0,
      nameA: "Chemistry",
      nameB: "Physics",
      totalU: "500",
      nA: "350",
      nB: "200",
      nAB: "x",
      neither: "90",
    ),
    VennProblemPreset(
      chipLabel: "2-Set Unknown Total: Cap (46), Belt (28), Both (10), Neither (0)",
      mode: 0,
      nameA: "Cap",
      nameB: "Belt",
      totalU: "x",
      nA: "46",
      nB: "28",
      nAB: "10",
      neither: "0",
    ),
    VennProblemPreset(
      chipLabel: "Percentage Survey: Kaduna (25%), Calabar (20%), Both (5%), Find Neither",
      mode: 0,
      isPercentage: true,
      nameA: "Kaduna",
      nameB: "Calabar",
      totalU: "100",
      nA: "25",
      nB: "20",
      nAB: "5",
      neither: "x",
    ),
    VennProblemPreset(
      chipLabel: "3-Set Unknown Center: English (34), History (29), Geo (42), Total 80",
      mode: 1,
      nameA: "English",
      nameB: "History",
      nameC: "Geography",
      totalU: "80",
      nA: "34",
      nB: "29",
      nC: "42",
      nAB: "12",
      nAC: "8",
      nBC: "14",
      nABC: "x",
      neither: "4",
    ),
    VennProblemPreset(
      chipLabel: "3-Set Unknown Total (Party): Fanta (16), Coke (18), Sprite (17), All 3 = 5",
      mode: 1,
      nameA: "Fanta",
      nameB: "Coke",
      nameC: "Sprite",
      totalU: "x",
      nA: "16",
      nB: "18",
      nC: "17",
      nAB: "9",
      nAC: "7",
      nBC: "8",
      nABC: "5",
      neither: "4",
    ),
    VennProblemPreset(
      chipLabel: "WAEC 3-Set Survey (290): Daily Times (181), Guardian (142), Punch (117)",
      mode: 1,
      nameA: "Daily Times",
      nameB: "Guardian",
      nameC: "Punch",
      totalU: "290",
      nA: "181",
      nB: "142",
      nC: "117",
      nAB: "75",
      nAC: "60",
      nBC: "54",
      nABC: "x",
      neither: "0",
    ),
  ];

  static String _esc(String s) {
    return s
        .replaceAll('\\', '')
        .replaceAll('{', '')
        .replaceAll('}', '')
        .replaceAll('%', '\\%')
        .replaceAll('&', '\\&')
        .replaceAll('_', '\\_')
        .replaceAll('#', '\\#');
  }

  static String _shortSym(String fullName, String fallback) {
    final String letters = fullName.trim().replaceAll(RegExp(r'[^a-zA-Z]'), '');
    if (letters.isEmpty) return fallback;
    return letters[0].toUpperCase();
  }

  static int? _parseOptInt(String raw) {
    final String s = raw.trim().replaceAll('%', '').replaceAll(',', '').toLowerCase();
    if (s.isEmpty || s == 'x' || s == '?' || s == 'y') return null;
    final int? v = int.tryParse(s);
    if (v == null || v < 0) {
      throw FormatException("'$raw' must be a non-negative whole number (or leave blank / type 'x' for the unknown).");
    }
    return v;
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static VennProblemResult solve({
    required int mode,
    required bool isPercentage,
    required String nameA,
    required String nameB,
    String nameC = '',
    required String totalU,
    required String nA,
    required String nB,
    String nC = '',
    required String nAB,
    String nAC = '',
    String nBC = '',
    String nABC = '',
    required String neither,
  }) {
    try {
      if (mode == 0) {
        return _solveTwoSetProblem(
          isPct: isPercentage,
          nameA: nameA.trim().isEmpty ? 'Set A' : nameA.trim(),
          nameB: nameB.trim().isEmpty ? 'Set B' : nameB.trim(),
          uRaw: totalU,
          aRaw: nA,
          bRaw: nB,
          abRaw: nAB,
          neitherRaw: neither,
        );
      } else {
        return _solveThreeSetProblem(
          isPct: isPercentage,
          nameA: nameA.trim().isEmpty ? 'Set A' : nameA.trim(),
          nameB: nameB.trim().isEmpty ? 'Set B' : nameB.trim(),
          nameC: nameC.trim().isEmpty ? 'Set C' : nameC.trim(),
          uRaw: totalU,
          aRaw: nA,
          bRaw: nB,
          cRaw: nC,
          abRaw: nAB,
          acRaw: nAC,
          bcRaw: nBC,
          abcRaw: nABC,
          neitherRaw: neither,
        );
      }
    } catch (e) {
      return VennProblemResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your input numbers and leave exactly ONE field blank (or "x") to solve.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: 2-SET SURVEY WORD PROBLEM (METHOD 1 VENN + METHOD 2 FORMULA)
  // ===========================================================================
  static VennProblemResult _solveTwoSetProblem({
    required bool isPct,
    required String nameA,
    required String nameB,
    required String uRaw,
    required String aRaw,
    required String bRaw,
    required String abRaw,
    required String neitherRaw,
  }) {
    String symA = _shortSym(nameA, 'A');
    String symB = _shortSym(nameB, 'B');
    if (symA == symB) {
      symA = 'A';
      symB = 'B';
    }

    int? u = _parseOptInt(uRaw);
    int? a = _parseOptInt(aRaw);
    int? b = _parseOptInt(bRaw);
    int? ab = _parseOptInt(abRaw);
    int? neith = _parseOptInt(neitherRaw);

    // If percentage mode and U is omitted, default U = 100
    if (isPct && u == null && [a, b, ab, neith].where((v) => v == null).length == 1) {
      u = 100;
    }

    final List<String> missing = [];
    if (u == null) missing.add('total');
    if (a == null) missing.add('A');
    if (b == null) missing.add('B');
    if (ab == null) missing.add('both');
    if (neith == null) missing.add('neither');

    if (missing.length > 1) {
      throw const FormatException(
        'Please leave at most ONE field blank (or "x") for the unknown you want to solve for!',
      );
    }

    final String unknownKey = missing.isEmpty ? 'check' : missing.first;
    final String uSuf = isPct ? '\\%' : '';
    final String uSufPlain = isPct ? '%' : '';

    // Solve based on which quantity is unknown
    final List<String> method1Lines = [];
    final List<String> method2Lines = [];
    String step1Desc = '';
    String step2Desc = '';
    String regAOnlyLabel = '';
    String regBOnlyLabel = '';
    String regBothLabel = '';
    String regOutLabel = '';

    if (unknownKey == 'both') {
      // Classic WAEC Case: Unknown x = n(A ∩ B)
      final int constSum = a! + b! + neith!;
      ab = constSum - u!;
      if (ab < 0 || ab > a || ab > b) {
        throw FormatException(
          'Inconsistent values: solving gives n($symA ∩ $symB) = $ab, which is impossible for n($symA)=$a, n($symB)=$b, Total=$u, Neither=$neith.',
        );
      }
      final int aOnly = a - ab;
      final int bOnly = b - ab;

      regAOnlyLabel = '$a - x\n= $aOnly$uSufPlain';
      regBothLabel = 'x\n= $ab$uSufPlain';
      regBOnlyLabel = '$b - x\n= $bOnly$uSufPlain';
      regOutLabel = '$neith$uSufPlain';

      step1Desc =
      '• Let \$x\$ represent the number in BOTH $nameA and $nameB, i.e., \$n($symA \\cap $symB) = x\$.\n'
          '• Then $nameA ONLY is \$n($symA \\cap $symB\') = $a - x\$, $nameB ONLY is \$n($symA\' \\cap $symB) = $b - x\$, and neither is \$$neith\$.';
      step2Desc =
      '• Add all 4 disjoint regions inside the universal set rectangle and equate to \$n(\\mu) = $u\$:\n'
          '• Notice carefully: \$(-x) + x - x = -x\$, and \$$a + $b + $neith = $constSum\$.';

      method1Lines.addAll([
        '($a - x) + x + ($b - x) + $neith = $u',
        '\\text{Collect constants and } x\\text{-terms: } ($a + $b + $neith) + (-x + x - x) = $u',
        '$constSum - x = $u',
        'x = $constSum - $u = \\mathbf{$ab$uSuf}',
        '\\therefore \\; n($symA \\cap $symB) = \\mathbf{$ab$uSuf}',
      ]);
      method2Lines.addAll([
        'n($symA \\cup $symB) = n(\\mu) - n($symA \\cup $symB)\' = $u - $neith = ${u - neith}',
        'n($symA \\cup $symB) = n($symA) + n($symB) - n($symA \\cap $symB)',
        '${u - neith} = $a + $b - x \\implies ${u - neith} = ${a + b} - x',
        'x = ${a + b} - ${u - neith} = \\mathbf{$ab$uSuf} \\quad \\checkmark',
      ]);
    } else if (unknownKey == 'neither') {
      // Unknown y = n(A ∪ B)' (e.g. Kaduna 25%, Calabar 20%, Both 5%)
      final int aOnly = a! - ab!;
      final int bOnly = b! - ab;
      if (aOnly < 0 || bOnly < 0) {
        throw const FormatException('Intersection cannot be larger than an individual set!');
      }
      final int unionVal = aOnly + ab + bOnly;
      neith = u! - unionVal;
      if (neith < 0) {
        throw FormatException(
          'Inconsistent values: n($symA ∪ $symB) = $unionVal exceeds Total n(μ) = $u.',
        );
      }

      regAOnlyLabel = '$a - $ab\n= $aOnly$uSufPlain';
      regBothLabel = '$ab$uSufPlain';
      regBOnlyLabel = '$b - $ab\n= $bOnly$uSufPlain';
      regOutLabel = 'y = $neith$uSufPlain';

      step1Desc =
      '• Start at the center intersection: \$n($symA \\cap $symB) = $ab$uSuf\$.\n'
          '• Subtract $ab from each circle: $nameA only = \$$a - $ab = $aOnly$uSuf\$, $nameB only = \$$b - $ab = $bOnly$uSuf\$. Let neither = \$y\$.';
      step2Desc =
      '• Sum all 4 disjoint regions to equal \$n(\\mu) = $u$uSuf\$ and solve for \$y\$.';

      method1Lines.addAll([
        '$aOnly + $ab + $bOnly + y = $u',
        '$unionVal + y = $u',
        'y = $u - $unionVal = \\mathbf{$neith$uSuf}',
        '\\therefore \\; n($symA \\cup $symB)\' = \\mathbf{$neith$uSuf}',
      ]);
      method2Lines.addAll([
        'n($symA \\cup $symB) = n($symA) + n($symB) - n($symA \\cap $symB) = $a + $b - $ab = $unionVal$uSuf',
        'n($symA \\cup $symB)\' = n(\\mu) - n($symA \\cup $symB) = $u - $unionVal = \\mathbf{$neith$uSuf} \\quad \\checkmark',
      ]);
    } else if (unknownKey == 'total') {
      // Unknown Total n(μ) (e.g. Cap 46, Belt 28, Both 10, Neither 0)
      final int aOnly = a! - ab!;
      final int bOnly = b! - ab;
      if (aOnly < 0 || bOnly < 0) {
        throw const FormatException('Intersection cannot exceed an individual set!');
      }
      u = aOnly + ab + bOnly + neith!;

      regAOnlyLabel = '$a - $ab\n= $aOnly$uSufPlain';
      regBothLabel = '$ab$uSufPlain';
      regBOnlyLabel = '$b - $ab\n= $bOnly$uSufPlain';
      regOutLabel = '$neith$uSufPlain';

      step1Desc =
      '• Start from the intersection \$n($symA \\cap $symB) = $ab$uSuf\$.\n'
          '• $nameA only = \$$a - $ab = $aOnly$uSuf\$, and $nameB only = \$$b - $ab = $bOnly$uSuf\$.';
      step2Desc =
      '• Add all 4 disjoint regions together to find the total population \$n(\\mu)\$.';

      method1Lines.addAll([
        'n(\\mu) = ($a - $ab) + $ab + ($b - $ab) + $neith',
        'n(\\mu) = $aOnly + $ab + $bOnly + $neith = \\mathbf{$u$uSuf}',
      ]);
      method2Lines.addAll([
        'n($symA \\cup $symB) = n($symA) + n($symB) - n($symA \\cap $symB) = $a + $b - $ab = ${a + b - ab}$uSuf',
        'n(\\mu) = n($symA \\cup $symB) + n($symA \\cup $symB)\' = ${a + b - ab} + $neith = \\mathbf{$u$uSuf} \\quad \\checkmark',
      ]);
    } else if (unknownKey == 'A' || unknownKey == 'B') {
      final bool solvingA = unknownKey == 'A';
      final int knownSet = solvingA ? b! : a!;
      if (knownSet < ab!) {
        throw const FormatException(
          'Intersection n(A ∩ B) cannot be larger than an individual set.',
        );
      }
      final int unionVal = u! - neith!;
      if (unionVal < 0) {
        throw const FormatException(
          'Neither cannot exceed the total population n(μ).',
        );
      }
      final int solvedSet = unionVal - knownSet + ab;
      if (solvedSet < ab) {
        throw const FormatException('Inconsistent set counts — please check your values.');
      }
      if (solvingA) {
        a = solvedSet;
      } else {
        b = solvedSet;
      }
      final int aOnly = a! - ab;
      final int bOnly = b! - ab;
      regAOnlyLabel = '$aOnly$uSufPlain';
      regBothLabel = '$ab$uSufPlain';
      regBOnlyLabel = '$bOnly$uSufPlain';
      regOutLabel = '$neith$uSufPlain';

      final String unkSym = solvingA ? symA : symB;
      step1Desc = '• Let \$x = n($unkSym)\$. First find \$n($symA \\cup $symB) = $u - $neith = $unionVal\$.';
      step2Desc = '• Substitute into \$n($symA \\cup $symB) = n($symA) + n($symB) - n($symA \\cap $symB)\$ and solve for \$x\$.';
      method1Lines.addAll([
        'n($symA \\cup $symB) = $u - $neith = $unionVal',
        '$unionVal = x + $knownSet - $ab \\implies x = $unionVal - $knownSet + $ab = \\mathbf{$solvedSet$uSuf}',
      ]);
      method2Lines.addAll([
        '\\text{Check 4 regions: } $aOnly + $ab + $bOnly + $neith = $u \\quad \\checkmark',
      ]);
    } else {
      // All 5 fields entered -> verify consistency
      if (a! < ab! || b! < ab) {
        throw const FormatException(
          'Intersection n(A ∩ B) cannot exceed n(A) or n(B).',
        );
      }
      if (a + b - ab + neith! != u!) {
        throw FormatException(
          'Values do not balance: n($symA) + n($symB) − n($symA ∩ $symB) + Neither = ${a + b - ab + neith}, but Total = $u. Leave ONE field blank or "x" to solve for it!',
        );
      }
      final int aOnly = a - ab;
      final int bOnly = b - ab;
      regAOnlyLabel = '$aOnly$uSufPlain';
      regBothLabel = '$ab$uSufPlain';
      regBOnlyLabel = '$bOnly$uSufPlain';
      regOutLabel = '$neith$uSufPlain';
      step1Desc = '• All 5 quantities are given and balance cleanly.';
      step2Desc = '• Compute each disjoint region and verify the sum equals \$n(\\mu) = $u\$.';
      method1Lines.add('$aOnly + $ab + $bOnly + $neith = $u \\quad \\checkmark');
      method2Lines.add('n($symA \\cup $symB) = $a + $b - $ab = ${a + b - ab}');
    }

    // Derived WAEC sub-question metrics
    final int onlyA = a! - ab!;
    final int onlyB = b! - ab;
    final int onlyOne = onlyA + onlyB;
    final int atLeastOne = u! - neith!;

    final List<String> subQuestionsLaTeX = [
      '\\bullet \\text{ Both } \\text{${_esc(nameA)}} \\text{ and } \\text{${_esc(nameB)}}: \\; n($symA \\cap $symB) = \\mathbf{$ab$uSuf}',
      '\\bullet \\text{ ${_esc(nameA)} ONLY}: \\; n($symA \\cap $symB\') = $a - $ab = \\mathbf{$onlyA$uSuf}',
      '\\bullet \\text{ ${_esc(nameB)} ONLY}: \\; n($symA\' \\cap $symB) = $b - $ab = \\mathbf{$onlyB$uSuf}',
      '\\bullet \\text{ Only ONE (Exactly One)}: \\; $onlyA + $onlyB = \\mathbf{$onlyOne$uSuf}',
      '\\bullet \\text{ At least ONE}: \\; n($symA \\cup $symB) = $onlyA + $ab + $onlyB = $u - $neith = \\mathbf{$atLeastOne$uSuf}',
      '\\bullet \\text{ Neither}: \\; n($symA \\cup $symB)\' = \\mathbf{$neith$uSuf}',
    ];

    return VennProblemResult(
      mode: 0,
      finalAnswersLaTeX: {
        'Both ($symA ∩ $symB)': '\\mathbf{$ab$uSuf}',
        '$nameA Only': '\\mathbf{$onlyA$uSuf}',
        '$nameB Only': '\\mathbf{$onlyB$uSuf}',
        'Exactly One': '\\mathbf{$onlyOne$uSuf}',
        'At Least One': '\\mathbf{$atLeastOne$uSuf}',
        'Neither': '\\mathbf{$neith$uSuf}',
        'Total (μ)': '\\mathbf{$u$uSuf}',
      },
      workingsLaTeX: [
        '\\textbf{Given Data: } n(\\mu) = ${unknownKey == 'total' ? '?' : '$u$uSuf'}, \\; n($symA) = $a$uSuf, \\; n($symB) = $b$uSuf, \\; n($symA \\cap $symB) = ${unknownKey == 'both' ? 'x' : '$ab$uSuf'}, \\; n($symA \\cup $symB)\' = ${unknownKey == 'neither' ? 'y' : '$neith$uSuf'}',
        '',
        '\\textbf{METHOD 1: Venn Diagram Disjoint-Region Equation}',
        ...method1Lines,
        '',
        '\\textbf{METHOD 2: Formal Cardinality Formula Verification}',
        ...method2Lines,
        '',
        '\\textbf{Complete Breakdown of All Standard WAEC Questions:}',
        ...subQuestionsLaTeX,
      ],
      steps: [
        VennProblemStep(
          title: 'Step 1: Label Every Disjoint Region of the 2-Set Venn Diagram',
          description: step1Desc,
          mathLinesLaTeX: [
            'n($symA \\text{ only}) = ${unknownKey == 'both' ? '$a - x' : '$onlyA$uSuf'}, \\quad n($symA \\cap $symB) = ${unknownKey == 'both' ? 'x' : '$ab$uSuf'}, \\quad n($symB \\text{ only}) = ${unknownKey == 'both' ? '$b - x' : '$onlyB$uSuf'}',
          ],
        ),
        VennProblemStep(
          title: 'Step 2 (Method 1): Form the Total-Population Equation & Solve',
          description: step2Desc,
          mathLinesLaTeX: method1Lines,
        ),
        VennProblemStep(
          title: 'Step 3 (Method 2): Cross-Check with the Set Cardinality Formula',
          description:
          '• Using \$n($symA \\cup $symB) = n($symA) + n($symB) - n($symA \\cap $symB)\$ independently confirms our exact result!',
          mathLinesLaTeX: method2Lines,
        ),
        VennProblemStep(
          title: 'Step 4: Compute All Follow-Up Quantities ("Only One", "At Least One", etc.)',
          description:
          '• Substitute the solved value back into every region to answer every possible exam sub-question immediately.',
          mathLinesLaTeX: subQuestionsLaTeX,
        ),
      ],
      canvasData: VennProblemCanvasData(
        mode: 0,
        totalLabel: 'μ = $u$uSufPlain',
        unitSuffix: uSufPlain,
        set1Label: '$symA ($nameA)',
        set2Label: '$symB ($nameB)',
        regOnly1: regAOnlyLabel,
        reg12Only: regBothLabel,
        regOnly2: regBOnlyLabel,
        regOutside: regOutLabel,
        headerLaTeX: '\\text{2-Set Venn Diagram Problem: ${_esc(nameA)} \\& ${_esc(nameB)}}',
        subHeaderLaTeX:
        'n(\\mu) = $u$uSuf \\quad | \\quad \\text{Both} = \\mathbf{$ab$uSuf} \\quad | \\quad \\text{Only One} = \\mathbf{$onlyOne$uSuf}',
        card1Title: 'Both ($symA ∩ $symB)',
        card1LaTeX: '\\mathbf{$ab$uSuf}',
        card2Title: 'Only One',
        card2LaTeX: '\\mathbf{$onlyOne$uSuf}',
        card3Title: 'At Least One',
        card3LaTeX: '\\mathbf{$atLeastOne$uSuf}',
        bottomSummaryLaTeX:
        '\\text{Region Check: } $onlyA + $ab + $onlyB + $neith = \\mathbf{$u$uSuf = n(\\mu)} \\; \\checkmark',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: 3-SET SURVEY WORD PROBLEM (WAEC CORE — ZERO SKIPPED ALGEBRA STEPS!)
  // ===========================================================================
  static VennProblemResult _solveThreeSetProblem({
    required bool isPct,
    required String nameA,
    required String nameB,
    required String nameC,
    required String uRaw,
    required String aRaw,
    required String bRaw,
    required String cRaw,
    required String abRaw,
    required String acRaw,
    required String bcRaw,
    required String abcRaw,
    required String neitherRaw,
  }) {
    String sA = _shortSym(nameA, 'A');
    String sB = _shortSym(nameB, 'B');
    String sC = _shortSym(nameC, 'C');
    if (sA == sB || sA == sC || sB == sC) {
      sA = 'A';
      sB = 'B';
      sC = 'C';
    }

    int? u = _parseOptInt(uRaw);
    final int? a = _parseOptInt(aRaw);
    final int? b = _parseOptInt(bRaw);
    final int? c = _parseOptInt(cRaw);
    final int? ab = _parseOptInt(abRaw);
    final int? ac = _parseOptInt(acRaw);
    final int? bc = _parseOptInt(bcRaw);
    int? abc = _parseOptInt(abcRaw);
    int? neith = _parseOptInt(neitherRaw);

    if (isPct &&
        u == null &&
        [abc, neith].where((v) => v == null).length == 1) {
      u = 100;
    }

    if (a == null || b == null || c == null || ab == null || ac == null || bc == null) {
      throw const FormatException(
        'For 3-set problems, please enter all 3 individual totals (n(A), n(B), n(C)) and all 3 pairwise intersections (n(A∩B), n(A∩C), n(B∩C)), leaving only Total, All Three (x), or Neither blank.',
      );
    }

    final List<String> missing = [];
    if (u == null) missing.add('total');
    if (abc == null) missing.add('center');
    if (neith == null) missing.add('neither');

    if (missing.length > 1) {
      throw const FormatException(
        'Please leave at most ONE of Total (μ), All Three (x), or Neither blank (or "x").',
      );
    }

    final String unknownKey = missing.isEmpty ? 'check' : missing.first;
    final String uSuf = isPct ? '\\%' : '';
    final String uSufPlain = isPct ? '%' : '';

    final List<String> algebraLinesLaTeX = [];
    final List<String> algebraPlain = [];
    final List<String> solveEqLinesLaTeX = [];

    // Pre-compute algebraic constants for when center x = n(A ∩ B ∩ C) is unknown:
    // Only A = a - ((ab - x) + x + (ac - x)) = (a - ab - ac) + x
    final int kA = a - ab - ac;
    final int kB = b - ab - bc;
    final int kC = c - ac - bc;

    String regOnlyALabel = '';
    String regOnlyBLabel = '';
    String regOnlyCLabel = '';
    String regABOnlyLabel = '';
    String regACOnlyLabel = '';
    String regBCOnlyLabel = '';
    String regCenterLabel = '';
    String regOutLabel = '';

    if (unknownKey == 'center') {
      // Classic WAEC Case (Example 13 & Ex 6.3 #9): Unknown x = n(A ∩ B ∩ C)
      final int constTotal8 = kA + kB + kC + ab + ac + bc + neith!;
      // Notice: (kA + x) + (kB + x) + (kC + x) + (ab - x) + (ac - x) + (bc - x) + x + neith = constTotal8 + x = u!
      abc = u! - constTotal8;

      if (abc < 0) {
        throw FormatException(
          'Inconsistent counts: solving gives x = n($sA ∩ $sB ∩ $sC) = $abc (negative). Please double-check your numbers.',
        );
      }

      final int abOnly = ab - abc;
      final int acOnly = ac - abc;
      final int bcOnly = bc - abc;
      final int aOnly = kA + abc;
      final int bOnly = kB + abc;
      final int cOnly = kC + abc;

      if (abOnly < 0 || acOnly < 0 || bcOnly < 0 || aOnly < 0 || bOnly < 0 || cOnly < 0) {
        throw const FormatException(
          'Solving produces a negative Venn region! Please verify that the pairwise intersections and set totals are consistent.',
        );
      }

      String fmtPlusX(int k) =>
          k == 0 ? 'x' : (k > 0 ? '$k + x' : 'x - ${k.abs()}');

      regCenterLabel = 'x\n= $abc$uSufPlain';
      regABOnlyLabel = '$ab - x\n= $abOnly$uSufPlain';
      regACOnlyLabel = '$ac - x\n= $acOnly$uSufPlain';
      regBCOnlyLabel = '$bc - x\n= $bcOnly$uSufPlain';
      regOnlyALabel = '${fmtPlusX(kA)}\n= $aOnly$uSufPlain';
      regOnlyBLabel = '${fmtPlusX(kB)}\n= $bOnly$uSufPlain';
      regOnlyCLabel = '${fmtPlusX(kC)}\n= $cOnly$uSufPlain';
      regOutLabel = '$neith$uSufPlain';

      // ZERO SKIPPED STEPS: Show EVERY negative-bracket distribution clearly!
      algebraLinesLaTeX.addAll([
        '\\textbf{1. Center (All Three): } n($sA \\cap $sB \\cap $sC) = \\mathbf{x}',
        '\\textbf{2. Pairwise-Only Regions (Subtract } x\\textbf{):}',
        '\\bullet \\; n($sA \\cap $sB \\cap $sC\') = $ab - x, \\quad n($sA \\cap $sC \\cap $sB\') = $ac - x, \\quad n($sA\' \\cap $sB \\cap $sC) = $bc - x',
        '\\textbf{3. Single-Set-Only Regions (Explicit Bracket Expansion — Notice } -(-x) = +x\\textbf{!):}',
        '\\bullet \\; \\text{${_esc(nameA)} only} = $a - [($ab - x) + x + ($ac - x)] = $a - (${ab + ac} - x) = $a - ${ab + ac} + x = \\mathbf{${fmtPlusX(kA)}}',
        '\\bullet \\; \\text{${_esc(nameB)} only} = $b - [($ab - x) + x + ($bc - x)] = $b - (${ab + bc} - x) = $b - ${ab + bc} + x = \\mathbf{${fmtPlusX(kB)}}',
        '\\bullet \\; \\text{${_esc(nameC)} only} = $c - [($ac - x) + x + ($bc - x)] = $c - (${ac + bc} - x) = $c - ${ac + bc} + x = \\mathbf{${fmtPlusX(kC)}}',
      ]);

      algebraPlain.addAll([
        '• Let \$x\$ be the number in ALL THREE sets: \$n($sA \\cap $sB \\cap $sC) = x\$.',
        '• Pairwise-only regions: \$$ab - x\$, \$$ac - x\$, and \$$bc - x\$.',
        '• $nameA only: subtract \$($ab - x) + x + ($ac - x) = ${ab + ac} - x\$ from \$$a\$ to get \$${fmtPlusX(kA)}\$ (subtracting \$-x\$ gives \$+x\$!).',
        '• $nameB only: \$$b - (${ab + bc} - x) = ${fmtPlusX(kB)}\$.',
        '• $nameC only: \$$c - (${ac + bc} - x) = ${fmtPlusX(kC)}\$.',
      ]);

      solveEqLinesLaTeX.addAll([
        '\\text{Sum of all 8 disjoint regions} = n(\\mu) = $u',
        '(${fmtPlusX(kA)}) + (${fmtPlusX(kB)}) + (${fmtPlusX(kC)}) + ($ab - x) + ($ac - x) + ($bc - x) + x + $neith = $u',
        '\\text{Collect constants: } ($kA) + ($kB) + ($kC) + $ab + $ac + $bc + $neith = \\mathbf{$constTotal8}',
        '\\text{Collect } x\\text{-terms: } (x + x + x) - (x + x + x) + x = 3x - 3x + x = \\mathbf{+x}',
        '$constTotal8 + x = $u',
        'x = $u - $constTotal8 = \\mathbf{$abc$uSuf}',
      ]);
    } else if (unknownKey == 'total' || unknownKey == 'neither' || unknownKey == 'check') {
      // Center abc is KNOWN -> work numerically from center outward!
      final int abOnly = ab - abc!;
      final int acOnly = ac - abc;
      final int bcOnly = bc - abc;
      final int aOnly = a - (abOnly + abc + acOnly);
      final int bOnly = b - (abOnly + abc + bcOnly);
      final int cOnly = c - (acOnly + abc + bcOnly);

      if (abOnly < 0 || acOnly < 0 || bcOnly < 0 || aOnly < 0 || bOnly < 0 || cOnly < 0) {
        throw const FormatException(
          'A Venn region became negative! Make sure n(A∩B∩C) ≤ each pairwise intersection, and the overlaps fit inside n(A), n(B), and n(C).',
        );
      }

      final int insideUnion = aOnly + bOnly + cOnly + abOnly + acOnly + bcOnly + abc;

      if (unknownKey == 'total') {
        u = insideUnion + neith!;
      } else if (unknownKey == 'neither') {
        neith = u! - insideUnion;
        if (neith < 0) {
          throw FormatException(
            'Inconsistent counts: union of all 3 sets ($insideUnion) exceeds Total ($u).',
          );
        }
      } else if (insideUnion + neith! != u!) {
        throw FormatException(
          'Values do not balance: 8 regions sum to ${insideUnion + neith}, not Total = $u. Leave ONE field blank or "x" to solve.',
        );
      }

      regCenterLabel = '$abc$uSufPlain';
      regABOnlyLabel = '$ab - $abc\n= $abOnly$uSufPlain';
      regACOnlyLabel = '$ac - $abc\n= $acOnly$uSufPlain';
      regBCOnlyLabel = '$bc - $abc\n= $bcOnly$uSufPlain';
      regOnlyALabel = '$aOnly$uSufPlain';
      regOnlyBLabel = '$bOnly$uSufPlain';
      regOnlyCLabel = '$cOnly$uSufPlain';
      regOutLabel = '$neith$uSufPlain';

      algebraLinesLaTeX.addAll([
        '\\textbf{1. Center (All Three): } n($sA \\cap $sB \\cap $sC) = \\mathbf{$abc$uSuf}',
        '\\textbf{2. Pairwise-Only Regions (Subtract Center $abc):}',
        '\\bullet \\; n($sA \\cap $sB \\cap $sC\') = $ab - $abc = \\mathbf{$abOnly}, \\quad n($sA \\cap $sC \\cap $sB\') = $ac - $abc = \\mathbf{$acOnly}, \\quad n($sA\' \\cap $sB \\cap $sC) = $bc - $abc = \\mathbf{$bcOnly}',
        '\\textbf{3. Single-Set-Only Regions:}',
        '\\bullet \\; \\text{${_esc(nameA)} only} = $a - ($abOnly + $abc + $acOnly) = $a - ${abOnly + abc + acOnly} = \\mathbf{$aOnly}',
        '\\bullet \\; \\text{${_esc(nameB)} only} = $b - ($abOnly + $abc + $bcOnly) = $b - ${abOnly + abc + bcOnly} = \\mathbf{$bOnly}',
        '\\bullet \\; \\text{${_esc(nameC)} only} = $c - ($acOnly + $abc + $bcOnly) = $c - ${acOnly + abc + bcOnly} = \\mathbf{$cOnly}',
      ]);
      algebraPlain.addAll([
        '• Always fill from the center (\$n($sA \\cap $sB \\cap $sC) = $abc\$) outward:',
        '• Pairwise-only: \$$abOnly\$, \$$acOnly\$, \$$bcOnly\$.',
        '• Single-set-only: $nameA only = \$$aOnly\$, $nameB only = \$$bOnly\$, $nameC only = \$$cOnly\$.',
      ]);

      if (unknownKey == 'total') {
        solveEqLinesLaTeX.addAll([
          'n(\\mu) = $aOnly + $bOnly + $cOnly + $abOnly + $acOnly + $bcOnly + $abc + $neith',
          '\\therefore \\; n(\\mu) = \\mathbf{$u$uSuf}',
        ]);
      } else {
        solveEqLinesLaTeX.addAll([
          'n($sA \\cup $sB \\cup $sC) = $aOnly + $bOnly + $cOnly + $abOnly + $acOnly + $bcOnly + $abc = $insideUnion',
          'n($sA \\cup $sB \\cup $sC)\' = $u - $insideUnion = \\mathbf{$neith$uSuf}',
        ]);
      }
    }

    // Final verified 8 numeric regions & ALL WAEC follow-up answers!
    final int abOnly = ab - abc!;
    final int acOnly = ac - abc;
    final int bcOnly = bc - abc;
    final int aOnly = a - (abOnly + abc + acOnly);
    final int bOnly = b - (abOnly + abc + bcOnly);
    final int cOnly = c - (acOnly + abc + bcOnly);

    final int exactlyTwo = abOnly + acOnly + bcOnly;
    final int exactlyOne = aOnly + bOnly + cOnly;
    final int atLeastTwo = exactlyTwo + abc;
    final int atLeastOne = u! - neith!;

    final List<String> waecSummaryLaTeX = [
      '\\bullet \\text{ (i) All three } ($sA \\cap $sB \\cap $sC): \\; \\mathbf{$abc$uSuf}',
      '\\bullet \\text{ (ii) Exactly TWO (any combination of two only): } $abOnly + $acOnly + $bcOnly = \\mathbf{$exactlyTwo$uSuf}',
      '\\bullet \\text{ (iii) Exactly ONE: } $aOnly + $bOnly + $cOnly = \\mathbf{$exactlyOne$uSuf}',
      '\\bullet \\text{ (iv) Individual "Only" counts: } \\text{${_esc(nameA)} only} = \\mathbf{$aOnly}, \\; \\text{${_esc(nameB)} only} = \\mathbf{$bOnly}, \\; \\text{${_esc(nameC)} only} = \\mathbf{$cOnly}',
      '\\bullet \\text{ (v) At least TWO: } $exactlyTwo + $abc = \\mathbf{$atLeastTwo$uSuf} \\quad | \\quad \\text{At least ONE: } \\mathbf{$atLeastOne$uSuf}',
      '\\bullet \\text{ 8-Region Total Check: } $aOnly + $bOnly + $cOnly + $abOnly + $acOnly + $bcOnly + $abc + $neith = \\mathbf{$u$uSuf = n(\\mu)} \\; \\checkmark',
    ];

    return VennProblemResult(
      mode: 1,
      finalAnswersLaTeX: {
        'All Three ($sA∩$sB∩$sC)': '\\mathbf{$abc$uSuf}',
        'Exactly Two': '\\mathbf{$exactlyTwo$uSuf}',
        'Exactly One': '\\mathbf{$exactlyOne$uSuf}',
        '$nameA Only': '\\mathbf{$aOnly$uSuf}',
        '$nameB Only': '\\mathbf{$bOnly$uSuf}',
        '$nameC Only': '\\mathbf{$cOnly$uSuf}',
        'Total (μ)': '\\mathbf{$u$uSuf}',
      },
      workingsLaTeX: [
        '\\textbf{3-Set Venn Diagram Word Problem: ${_esc(nameA)}, ${_esc(nameB)} \\& ${_esc(nameC)}}',
        '',
        '\\textbf{Step 1: Express All 8 Disjoint Regions from the Center Outward}',
        ...algebraLinesLaTeX,
        '',
        '\\textbf{Step 2: Sum All 8 Disjoint Regions to Equal } n(\\mu) \\textbf{ \\& Solve}',
        ...solveEqLinesLaTeX,
        '',
        '\\textbf{Step 3: Substitute Back \\& Answer Every WAEC Sub-Question}',
        ...waecSummaryLaTeX,
      ],
      steps: [
        VennProblemStep(
          title: 'Step 1: Build All 8 Disjoint Regions from the Center Outward',
          description: algebraPlain.join('\n'),
          mathLinesLaTeX: algebraLinesLaTeX,
        ),
        VennProblemStep(
          title: 'Step 2: Add All 8 Regions & Solve the Equation',
          description: unknownKey == 'center'
              ? '• Add every single region inside the rectangle (including the outside value $neith) and set the sum equal to \$n(\\mu) = $u\$.\n'
              '• Collecting all constants gives \$${u - abc}\$, and collecting all \$x\$-terms gives \$3x - 3x + x = +x\$, so \$${u - abc} + x = $u \\implies x = $abc\$.'
              : '• Sum all 8 disjoint numeric regions carefully without skipping a single region.',
          mathLinesLaTeX: solveEqLinesLaTeX,
        ),
        VennProblemStep(
          title: 'Step 3: Compute Every WAEC Follow-Up Metric & Verify Sum = \$$u\$',
          description:
          '• Exactly two = \$$abOnly + $acOnly + $bcOnly = $exactlyTwo\$.\n'
              '• Exactly one = \$$aOnly + $bOnly + $cOnly = $exactlyOne\$.\n'
              '• Sum of all 8 regions equals \$$u = n(\\mu)\$ ✓.',
          mathLinesLaTeX: waecSummaryLaTeX,
        ),
      ],
      canvasData: VennProblemCanvasData(
        mode: 1,
        totalLabel: 'μ = $u$uSufPlain',
        unitSuffix: uSufPlain,
        set1Label: '$sA ($nameA)',
        set2Label: '$sB ($nameB)',
        set3Label: '$sC ($nameC)',
        regOnly1: regOnlyALabel,
        regOnly2: regOnlyBLabel,
        regOnly3: regOnlyCLabel,
        reg12Only: regABOnlyLabel,
        reg13Only: regACOnlyLabel,
        reg23Only: regBCOnlyLabel,
        regAll3: regCenterLabel,
        regOutside: regOutLabel,
        headerLaTeX:
        '\\text{3-Set Survey Venn Diagram: ${_esc(nameA)}, ${_esc(nameB)} \\& ${_esc(nameC)}}',
        subHeaderLaTeX:
        '\\text{All Three} = \\mathbf{$abc$uSuf} \\quad | \\quad \\text{Exactly Two} = \\mathbf{$exactlyTwo$uSuf} \\quad | \\quad \\text{Exactly One} = \\mathbf{$exactlyOne$uSuf}',
        card1Title: 'All Three',
        card1LaTeX: '\\mathbf{$abc$uSuf}',
        card2Title: 'Exactly Two',
        card2LaTeX: '\\mathbf{$exactlyTwo$uSuf}',
        card3Title: 'Exactly One',
        card3LaTeX: '\\mathbf{$exactlyOne$uSuf}',
        bottomSummaryLaTeX:
        '\\text{8-Region Check: } $aOnly + $bOnly + $cOnly + $abOnly + $acOnly + $bcOnly + $abc + $neith = \\mathbf{$u$uSuf} \\; \\checkmark',
      ),
    );
  }
}