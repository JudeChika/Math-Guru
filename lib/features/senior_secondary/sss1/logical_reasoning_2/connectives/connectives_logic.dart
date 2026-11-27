import 'connectives_models.dart';

class ConnectivesLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<ConnectivesPreset> examPresets = [
    ConnectivesPreset(
      chipLabel: "Conjunction True (T ∧ T): Nigeria is in Africa AND 7 is an odd number",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "Nigeria is in Africa",
      qText: "7 is an odd number",
    ),
    ConnectivesPreset(
      chipLabel: "Conjunction False (T ∧ F): Nigeria is in Africa AND 7 is an even number",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "Nigeria is in Africa",
      qText: "7 is an even number",
    ),
    ConnectivesPreset(
      chipLabel: "Conjunction False (F ∧ T): Nigeria is in Asia AND 7 is an odd number",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "Nigeria is in Asia",
      qText: "7 is an odd number",
    ),
    ConnectivesPreset(
      chipLabel: "Symbolic Negation (~P ∧ Q): Ayodeji Physics & Maths",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "Ayodeji attends physics class",
      qText: "Ayodeji passes mathematics",
      negP: true,
      pTruthChoice: "F",
      qTruthChoice: "T",
    ),
    ConnectivesPreset(
      chipLabel: "Math Conjunction: 2 + 5 = 7 AND 7 > 5",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "2 + 5 = 7",
      qText: "7 > 5",
    ),
    ConnectivesPreset(
      chipLabel: "Truth Table: K ∧ L (Standard Conjunction)",
      mode: 1,
      pSym: "K",
      qSym: "L",
      pText: "Ikeja is the capital of Lagos",
      qText: "2 + 5 = 7",
      tableKey: "and",
    ),
    ConnectivesPreset(
      chipLabel: "Truth Table: ~(P ∧ Q) (Negated Conjunction)",
      mode: 1,
      pSym: "P",
      qSym: "Q",
      pText: "The weather is cold",
      qText: "It is raining",
      tableKey: "notAnd",
    ),
    ConnectivesPreset(
      chipLabel: "Truth Table: ~P ∧ Q (Negated First Statement)",
      mode: 1,
      pSym: "P",
      qSym: "Q",
      pText: "Ayodeji attends physics class",
      qText: "Ayodeji passes mathematics",
      tableKey: "notP_and_Q",
    ),
    ConnectivesPreset(
      chipLabel: "Wallchart: All 6 Logical Connectives & Symbols",
      mode: 2,
      wallchartKey: "and",
    ),
  ];

  static const List<({String key, String name, String word, String symbolPlain, String symbolLaTeX, String rule, String example})>
  sixConnectives = [
    (
    key: 'and',
    name: 'Conjunction',
    word: 'and (or "but")',
    symbolPlain: '∧',
    symbolLaTeX: '\\land',
    rule: 'True (T) ONLY when BOTH substatements are True (T ∧ T = T). Otherwise False (F)!',
    example: 'P: John is tall, Q: John is handsome → P ∧ Q: John is tall and handsome.',
    ),
    (
    key: 'or',
    name: 'Disjunction',
    word: 'or',
    symbolPlain: '∨',
    symbolLaTeX: '\\lor',
    rule: 'Inclusive OR is False (F) ONLY when BOTH substatements are False (F ∨ F = F). Otherwise True (T)!',
    example: 'P: It is cold, Q: It is raining → P ∨ Q: It is cold or it is raining.',
    ),
    (
    key: 'not',
    name: 'Negation',
    word: 'not',
    symbolPlain: '~',
    symbolLaTeX: '\\sim',
    rule: 'Flips the truth value: if P is True (T), ~P is False (F); if P is False (F), ~P is True (T)!',
    example: 'P: Owerri is in Nigeria → ~P: Owerri is not in Nigeria.',
    ),
    (
    key: 'implies',
    name: 'Implication (Conditional)',
    word: 'if ... then / implies',
    symbolPlain: '⇒',
    symbolLaTeX: '\\Rightarrow',
    rule: 'False (F) ONLY when P is True and Q is False (T ⇒ F = F — a broken promise!). Otherwise True (T)!',
    example: 'S: Bayo studies hard, R: Bayo will pass → S ⇒ R: If Bayo studies hard, then he will pass.',
    ),
    (
    key: 'iff',
    name: 'Bi-implication (Biconditional)',
    word: 'if and only if',
    symbolPlain: '⇔',
    symbolLaTeX: '\\Leftrightarrow',
    rule: 'True (T) when BOTH P and Q have the SAME truth value (T ⇔ T or F ⇔ F). Otherwise False (F)!',
    example: 'P: Goats can fly, Q: Goats have wings → P ⇔ Q: Goats can fly if and only if goats have wings.',
    ),
    (
    key: 'equiv',
    name: 'Logical Equivalence',
    word: 'is equivalent to',
    symbolPlain: '≡',
    symbolLaTeX: '\\equiv',
    rule: 'Two compound statements are equivalent (≡) if their final truth-table columns are 100% identical on every row!',
    example: '~(P ∧ Q) ≡ (~P) ∨ (~Q)  and  P ⇒ Q ≡ ~Q ⇒ ~P.',
    ),
  ];

  static String _esc(String s) {
    return s
        .replaceAll('\\', '')
        .replaceAll('{', '\\{')
        .replaceAll('}', '\\}')
        .replaceAll('%', '\\%')
        .replaceAll('&', '\\&')
        .replaceAll('_', '\\_');
  }

  /// Auto-evaluates common SS1 curriculum factual and arithmetic statements for Mode 0!
  static ({bool isTrue, String proof}) _evaluateClause(
      String text,
      String manualChoice,
      ) {
    if (manualChoice == 'T') {
      return (isTrue: true, proof: 'Given / selected as **True (\$T\$)**.');
    }
    if (manualChoice == 'F') {
      return (isTrue: false, proof: 'Given / selected as **False (\$F\$)**.');
    }

    final String clean =
    text.trim().replaceAll(RegExp(r'[.?!]+$'), '').trim();
    final String low = clean.toLowerCase();

    // Known factual textbook statements
    final Map<String, ({bool ok, String why})> facts = {
      'nigeria is in africa': (
      ok: true,
      why: 'Geographically, Nigeria is a country in West Africa → **True (\$T\$)**.',
      ),
      'nigeria is in asia': (
      ok: false,
      why: 'Nigeria is in Africa, NOT Asia → **False (\$F\$)**.',
      ),
      'osogbo is the capital of osun state': (
      ok: true,
      why: 'Osogbo is the state capital of Osun State, Nigeria → **True (\$T\$)**.',
      ),
      'ikeja is the capital of lagos state': (
      ok: true,
      why: 'Ikeja is the capital of Lagos State → **True (\$T\$)**.',
      ),
      'ikeja is the capital of lagos': (
      ok: true,
      why: 'Ikeja is the capital of Lagos State → **True (\$T\$)**.',
      ),
      'squares are special rectangles': (
      ok: true,
      why: 'Every square has 4 right angles (\$90^\\circ\$) and equal parallel opposite sides, so it IS a special rectangle → **True (\$T\$)**.',
      ),
      'a rhombus is a special parallelogram': (
      ok: true,
      why: 'Every rhombus has two pairs of parallel opposite sides (plus all 4 sides equal) → **True (\$T\$)**.',
      ),
    };
    if (facts.containsKey(low)) {
      final f = facts[low]!;
      return (isTrue: f.ok, proof: f.why);
    }

    // Even / odd check: "7 is an odd number" / "7 is an even number"
    final Match? eo = RegExp(
      r'^(-?\d+)\s+is\s+(?:an?\s+)?(even|odd)(?:\s+number)?$',
    ).firstMatch(low);
    if (eo != null) {
      final int n = int.parse(eo.group(1)!);
      final bool wantEven = eo.group(2) == 'even';
      final int rem = n.abs() % 2;
      final bool isEven = rem == 0;
      final bool ok = wantEven ? isEven : !isEven;
      return (
      isTrue: ok,
      proof:
      'Divide \$$n \\div 2 = ${n ~/ 2}\$ remainder **$rem**, so \$$n\$ is **${isEven ? 'EVEN' : 'ODD'}** → **${ok ? 'True (\$T\$)' : 'False (\$F\$)'}**.',
      );
    }

    // Simple arithmetic relation: "2 + 5 = 7", "7 > 5"
    final Match? rel = RegExp(
      r'^(-?\d+)\s*([\+\-\*×/])?\s*(-?\d+)?\s*(=|≠|!=|>|<|≥|>=|≤|<=)\s*(-?\d+)$',
    ).firstMatch(clean);
    if (rel != null) {
      final double a = double.parse(rel.group(1)!);
      final String? opA = rel.group(2);
      final double? b = rel.group(3) != null ? double.parse(rel.group(3)!) : null;
      final String rOp = rel.group(4)!;
      final double rhs = double.parse(rel.group(5)!);
      double lhs = a;
      if (opA != null && b != null) {
        if (opA == '+') lhs = a + b;
        if (opA == '-') lhs = a - b;
        if (opA == '*' || opA == '×') lhs = a * b;
        if (opA == '/' && b != 0) lhs = a / b;
      }
      bool ok;
      if (rOp == '=') {
        ok = (lhs - rhs).abs() < 1e-9;
      } else if (rOp == '≠' || rOp == '!=') {
        ok = (lhs - rhs).abs() >= 1e-9;
      } else if (rOp == '>') {
        ok = lhs > rhs;
      } else if (rOp == '<') {
        ok = lhs < rhs;
      } else if (rOp == '≥' || rOp == '>=') {
        ok = lhs >= rhs - 1e-9;
      } else {
        ok = lhs <= rhs + 1e-9;
      }
      return (
      isTrue: ok,
      proof:
      'Evaluating LHS = **${lhs.round()}** and comparing with RHS = **${rhs.round()}** → **${ok ? 'True (\$T\$)' : 'False (\$F\$)'}**.',
      );
    }

    // Default if contextual sentence (like "John is tall" or "It is raining")
    return (
    isTrue: true,
    proof:
    'Assumed **True (\$T\$)** in this scenario *(tap the T / F toggle above to test when it is False!)*',
    );
  }

  static String _buildLatexArray(
      List<String> headersLaTeX,
      List<List<bool>> rows,
      ) {
    final String colSpec = '|${List.filled(headersLaTeX.length, 'c').join('|')}|';
    final StringBuffer sb = StringBuffer();
    sb.write('\\begin{array}{$colSpec} \\hline ');
    sb.write('${headersLaTeX.map((h) => '\\mathbf{$h}').join(' & ')} \\\\ \\hline ');
    for (final row in rows) {
      sb.write('${row.map((v) => v ? '\\mathbf{T}' : 'F').join(' & ')} \\\\ \\hline ');
    }
    sb.write('\\end{array}');
    return sb.toString();
  }

  // ===========================================================================
  // MODE 0: CONCRETE CONJUNCTION BUILDER & TRUTH EVALUATOR (Examples 2 & 3)
  // ===========================================================================
  static ConnectivesResult solveConjunctionCheck({
    required String pSymRaw,
    required String qSymRaw,
    required String pTextRaw,
    required String qTextRaw,
    bool negP = false,
    bool negQ = false,
    bool negWhole = false,
    String pTruthChoice = 'auto',
    String qTruthChoice = 'auto',
  }) {
    try {
      final String pSym = pSymRaw.trim().isEmpty ? 'P' : pSymRaw.trim()[0];
      final String qSym = qSymRaw.trim().isEmpty ? 'Q' : qSymRaw.trim()[0];
      final String pTxt = pTextRaw.trim().isEmpty
          ? 'Statement $pSym'
          : pTextRaw.trim().replaceAll(RegExp(r'\.$'), '');
      final String qTxt = qTextRaw.trim().isEmpty
          ? 'Statement $qSym'
          : qTextRaw.trim().replaceAll(RegExp(r'\.$'), '');

      final pEval = _evaluateClause(pTxt, pTruthChoice);
      final qEval = _evaluateClause(qTxt, qTruthChoice);

      final bool effP = negP ? !pEval.isTrue : pEval.isTrue;
      final bool effQ = negQ ? !qEval.isTrue : qEval.isTrue;
      final bool innerAnd = effP && effQ;
      final bool finalVal = negWhole ? !innerAnd : innerAnd;

      final String pPartTex = negP ? '\\sim $pSym' : pSym;
      final String qPartTex = negQ ? '\\sim $qSym' : qSym;
      final String innerTex = '$pPartTex \\land $qPartTex';
      final String fullFormulaTex = negWhole ? '\\sim($innerTex)' : innerTex;

      final String pPartPlain = negP ? '~$pSym' : pSym;
      final String qPartPlain = negQ ? '~$qSym' : qSym;
      final String innerPlain = '$pPartPlain ∧ $qPartPlain';
      final String fullFormulaPlain = negWhole ? '~($innerPlain)' : innerPlain;

      final String pC = pEval.isTrue ? 'T' : 'F';
      final String qC = qEval.isTrue ? 'T' : 'F';
      final String epC = effP ? 'T' : 'F';
      final String eqC = effQ ? 'T' : 'F';
      final String inC = innerAnd ? 'T' : 'F';
      final String finC = finalVal ? 'T' : 'F';
      final String verdictWord = finalVal ? 'True (T)' : 'False (F)';

      final String engP = negP ? 'It is NOT true that ($pTxt)' : pTxt;
      final String engQ = negQ ? 'it is NOT true that ($qTxt)' : qTxt;
      final String engCompound = negWhole
          ? 'It is NOT true that ($engP AND $engQ).'
          : '$engP and $engQ.';

      final List<ConnectivesStep> steps = [];
      int stepNo = 1;

      steps.add(
        ConnectivesStep(
          title: 'Step $stepNo: Identify Both Simple Statements & Their Truth Values',
          description:
          '• **Statement \$$pSym\$:** "$pTxt." → ${pEval.proof}\n'
              '• **Statement \$$qSym\$:** "$qTxt." → ${qEval.proof}',
          mathLinesLaTeX: [
            '$pSym : \\; \\text{${_esc(pTxt)}} \\implies \\mathbf{$pC}',
            '$qSym : \\; \\text{${_esc(qTxt)}} \\implies \\mathbf{$qC}',
          ],
        ),
      );
      stepNo++;

      if (negP || negQ) {
        steps.add(
          ConnectivesStep(
            title: 'Step $stepNo: Apply Inner Negation(s) BEFORE Combining With AND (\$\\land\$)',
            description:
            '• **Operator Precedence (Logic BODMAS):** Negation (**\$\\sim\$**) ALWAYS happens before **AND (\$\\land\$)**!\n'
                '${negP ? '• Since \$$pSym = $pC\$, flipping it gives **\$\\sim $pSym = $epC\$**.\n' : ''}'
                '${negQ ? '• Since \$$qSym = $qC\$, flipping it gives **\$\\sim $qSym = $eqC\$**.' : ''}',
            mathLinesLaTeX: [
              if (negP) '\\sim $pSym = \\sim($pC) = \\mathbf{$epC}',
              if (negQ) '\\sim $qSym = \\sim($qC) = \\mathbf{$eqC}',
            ],
          ),
        );
        stepNo++;
      }

      steps.add(
        ConnectivesStep(
          title: 'Step $stepNo: Combine Using the Strict Conjunction (AND) Rule (\$$innerTex\$)',
          description:
          '• **Strict AND Rule (Series Switches!):** Think of two switches connected in a single line — electricity reaches the bulb (**T**) ONLY when **BOTH** Switch 1 AND Switch 2 are **CLOSED (T)**!\n'
              '• Here we have **$epC ∧ $eqC** → ${innerAnd ? '**BOTH parts are True**, so **\$$innerTex = T\$**!' : '**At least one part is False**, which breaks the circuit, so **\$$innerTex = F\$**!'}',
          mathLinesLaTeX: [
            '$innerTex = $epC \\land $eqC = \\mathbf{$inC}',
          ],
        ),
      );
      stepNo++;

      if (negWhole) {
        steps.add(
          ConnectivesStep(
            title: 'Step $stepNo: Apply the Outer Negation (\$\\sim\$) to the Whole Bracket',
            description:
            '• Finally, flip the result of the bracket (**\$$inC\$**) using the outer negation **\$\\sim\$**: **\$\\sim($inC) = $finC\$** (**$verdictWord**)!',
            mathLinesLaTeX: [
              '$fullFormulaTex = \\sim($inC) = \\mathbf{$finC} \\; (\\mathbf{\\text{$verdictWord}})',
            ],
          ),
        );
      }

      return ConnectivesResult(
        mode: 0,
        highlightSuccess: finalVal,
        finalAnswersLaTeX: {
          'Symbolic Form': '\\mathbf{$fullFormulaTex}',
          'Compound Sentence': '\\text{${_esc(engCompound)}}',
          'Final Truth Value': '\\mathbf{\\text{$verdictWord}}',
        },
        workingsLaTeX: [
          '$pSym : \\; \\text{${_esc(pTxt)}} \\; ($pC)',
          '$qSym : \\; \\text{${_esc(qTxt)}} \\; ($qC)',
          '',
          if (negP) '\\sim $pSym = $epC',
          if (negQ) '\\sim $qSym = $eqC',
          '$innerTex = $epC \\land $eqC = $inC',
          if (negWhole) '$fullFormulaTex = \\sim($inC) = \\mathbf{$finC}',
          '\\therefore \\; $fullFormulaTex \\text{ is } \\mathbf{\\text{$verdictWord}}',
        ],
        steps: steps,
        canvasData: ConnectivesCanvasData(
          mode: 0,
          pSym: pSym,
          qSym: qSym,
          pLabelPlain: pPartPlain,
          qLabelPlain: qPartPlain,
          pVal: pEval.isTrue,
          qVal: qEval.isTrue,
          effPVal: effP,
          effQVal: effQ,
          negP: negP,
          negQ: negQ,
          negWhole: negWhole,
          finalResult: finalVal,
          formulaPlain: fullFormulaPlain,
          headerLaTeX: '\\text{Conjunction Series-Switch Truth Gate: } $fullFormulaTex',
          subHeaderLaTeX: '$epC \\land $eqC = $inC${negWhole ? ' \\xrightarrow{\\sim} \\mathbf{$finC}' : ''} \\; (\\mathbf{\\text{$verdictWord}})',
          card1Title: 'Switch 1 ($pPartPlain)',
          card1LaTeX: '\\mathbf{$epC}',
          card2Title: 'Switch 2 ($qPartPlain)',
          card2LaTeX: '\\mathbf{$eqC}',
          card3Title: 'Final ($fullFormulaPlain)',
          card3LaTeX: '\\mathbf{$finC}',
          bottomSummaryLaTeX: '\\therefore \\; $fullFormulaTex = \\mathbf{\\text{$verdictWord}}',
        ),
      );
    } catch (e) {
      return ConnectivesResult.error(
        mode: 0,
        message: e is FormatException
            ? e.message
            : 'Please check your conjunction statements and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 1: CONJUNCTION TRUTH TABLE BUILDER (Tables 10.1, 10.2 & Ex 10.1 #5, #7)
  // ===========================================================================
  static ConnectivesResult solveConjunctionTable({
    required String pSymRaw,
    required String qSymRaw,
    required String pTextRaw,
    required String qTextRaw,
    required String tableKey,
  }) {
    try {
      final String p = pSymRaw.trim().isEmpty ? 'P' : pSymRaw.trim()[0];
      final String q = qSymRaw.trim().isEmpty ? 'Q' : qSymRaw.trim()[0];
      final String pTxt =
      pTextRaw.trim().isEmpty ? 'Statement $p' : pTextRaw.trim();
      final String qTxt =
      qTextRaw.trim().isEmpty ? 'Statement $q' : qTextRaw.trim();

      const List<({bool p, bool q})> inputs = [
        (p: true, q: true),
        (p: true, q: false),
        (p: false, q: true),
        (p: false, q: false),
      ];

      late List<String> headersTex;
      late List<String> headersPlain;
      late List<List<bool>> rows;
      late String targetTex;
      late String targetPlain;
      late List<({String headerTex, String ruleDesc, int colIndex})> derivedMeta;

      if (tableKey == 'notAnd') {
        targetTex = '\\sim($p \\land $q)';
        targetPlain = '~($p ∧ $q)';
        headersTex = [p, q, '$p \\land $q', targetTex];
        headersPlain = [p, q, '$p ∧ $q', targetPlain];
        rows = inputs
            .map((r) => [r.p, r.q, r.p && r.q, !(r.p && r.q)])
            .toList();
        derivedMeta = [
          (
          headerTex: '$p \\land $q',
          ruleDesc: '**Strict AND Rule:** True (**T**) ONLY on Row 1 when BOTH \$$p\$ and \$$q\$ are **T**!',
          colIndex: 2,
          ),
          (
          headerTex: targetTex,
          ruleDesc: '**Negate the Whole Bracket:** Flip every single value from column **\$$p \\land $q\$** (**T → F**, **F → T**)!',
          colIndex: 3,
          ),
        ];
      } else if (tableKey == 'notP_and_Q') {
        targetTex = '\\sim $p \\land $q';
        targetPlain = '~$p ∧ $q';
        headersTex = [p, q, '\\sim $p', targetTex];
        headersPlain = [p, q, '~$p', targetPlain];
        rows = inputs
            .map((r) => [r.p, r.q, !r.p, (!r.p) && r.q])
            .toList();
        derivedMeta = [
          (
          headerTex: '\\sim $p',
          ruleDesc: '**Flip Column \$$p\$ First:** Turn every **T** into **F** and every **F** into **T** (**F, F, T, T**).',
          colIndex: 2,
          ),
          (
          headerTex: targetTex,
          ruleDesc: '**Combine \$\\sim $p\$ AND \$$q\$:** True (**T**) ONLY when **BOTH** \$\\sim $p\$ and \$$q\$ are **T** (watch Row 3: **T ∧ T = T**)!',
          colIndex: 3,
          ),
        ];
      } else if (tableKey == 'P_and_notQ') {
        targetTex = '$p \\land \\sim $q';
        targetPlain = '$p ∧ ~$q';
        headersTex = [p, q, '\\sim $q', targetTex];
        headersPlain = [p, q, '~$q', targetPlain];
        rows = inputs
            .map((r) => [r.p, r.q, !r.q, r.p && (!r.q)])
            .toList();
        derivedMeta = [
          (
          headerTex: '\\sim $q',
          ruleDesc: '**Flip Column \$$q\$ First:** Turn **T, F, T, F** into **F, T, F, T**.',
          colIndex: 2,
          ),
          (
          headerTex: targetTex,
          ruleDesc: '**Combine \$$p\$ AND \$\\sim $q\$:** True (**T**) ONLY on Row 2 where BOTH \$$p\$ and \$\\sim $q\$ are **T**!',
          colIndex: 3,
          ),
        ];
      } else if (tableKey == 'notP_and_notQ') {
        targetTex = '(\\sim $p) \\land (\\sim $q)';
        targetPlain = '(~$p) ∧ (~$q)';
        headersTex = [p, q, '\\sim $p', '\\sim $q', targetTex];
        headersPlain = [p, q, '~$p', '~$q', targetPlain];
        rows = inputs
            .map((r) => [r.p, r.q, !r.p, !r.q, (!r.p) && (!r.q)])
            .toList();
        derivedMeta = [
          (
          headerTex: '\\sim $p',
          ruleDesc: '**Flip Column \$$p\$:** **T, T, F, F** becomes **F, F, T, T**.',
          colIndex: 2,
          ),
          (
          headerTex: '\\sim $q',
          ruleDesc: '**Flip Column \$$q\$:** **T, F, T, F** becomes **F, T, F, T**.',
          colIndex: 3,
          ),
          (
          headerTex: targetTex,
          ruleDesc: '**Combine \$\\sim $p\$ AND \$\\sim $q\$:** True (**T**) ONLY on Row 4 where BOTH flipped columns are **T**!',
          colIndex: 4,
          ),
        ];
      } else {
        // Standard Conjunction P ∧ Q (Table 10.1)
        targetTex = '$p \\land $q';
        targetPlain = '$p ∧ $q';
        headersTex = [p, q, targetTex];
        headersPlain = [p, q, targetPlain];
        rows = inputs.map((r) => [r.p, r.q, r.p && r.q]).toList();
        derivedMeta = [
          (
          headerTex: targetTex,
          ruleDesc: '**Strict Conjunction Rule:** **\$$p \\land $q\$** is **True (T)** ONLY when **BOTH** \$$p\$ and \$$q\$ are **T** (Row 1); every other row is **False (F)**!',
          colIndex: 2,
          ),
        ];
      }

      final List<String> scenarios = [
        'Row 1: $p = T, $q = T',
        'Row 2: $p = T, $q = F',
        'Row 3: $p = F, $q = T',
        'Row 4: $p = F, $q = F',
      ];
      final String latexArr = _buildLatexArray(headersTex, rows);
      final String finalSeq = rows.map((r) => r.last ? 'T' : 'F').join(', ');
      final int trueCount = rows.where((r) => r.last).length;

      final List<ConnectivesStep> steps = [
        ConnectivesStep(
          title: 'Step 1: Set Up the 4 Base Rows (\$2^2 = 4\$ Combinations)',
          description:
          '• Because we have **2** simple statements (**\$$p\$** and **\$$q\$**), there are **\$2^2 = 4\$** rows:\n'
              '  1. Fill column **\$$p\$** with two **T**s then two **F**s (**T, T, F, F**).\n'
              '  2. Fill column **\$$q\$** alternating **T, F, T, F**.',
          mathLinesLaTeX: [
            '$p : \\; \\text{${_esc(pTxt)}}',
            '$q : \\; \\text{${_esc(qTxt)}}',
            '\\text{Total rows} = 2^2 = \\mathbf{4}',
          ],
        ),
      ];

      int stepNo = 2;
      for (final dm in derivedMeta) {
        final List<String> walkLines = [];
        for (int r = 0; r < 4; r++) {
          final String pC = inputs[r].p ? 'T' : 'F';
          final String qC = inputs[r].q ? 'T' : 'F';
          final String rC = rows[r][dm.colIndex] ? 'T' : 'F';
          walkLines.add(
            '\\text{Row ${r + 1}: } ($p=$pC, \\; $q=$qC) \\implies ${dm.headerTex} = \\mathbf{$rC}',
          );
        }
        steps.add(
          ConnectivesStep(
            title: 'Step $stepNo: Build Column \$${dm.headerTex}\$ Row-by-Row',
            description: '• ${dm.ruleDesc}',
            mathLinesLaTeX: walkLines,
          ),
        );
        stepNo++;
      }

      steps.add(
        ConnectivesStep(
          title: 'Step $stepNo: Complete Conjunction Truth Table',
          description:
          '• Notice that the final column **\$$targetTex\$** equals **[$finalSeq]** (**$trueCount True**, **${4 - trueCount} False**)!',
          mathLinesLaTeX: [latexArr],
        ),
      );

      return ConnectivesResult(
        mode: 1,
        highlightSuccess: true,
        finalAnswersLaTeX: {
          'Proposition': '\\mathbf{$targetTex}',
          'Final Column ($targetPlain)': '\\mathbf{[$finalSeq]}',
          'True Rows': '$trueCount \\text{ out of } 4',
        },
        workingsLaTeX: [
          '\\textbf{Truth Table for } $targetTex',
          '$p : \\; \\text{${_esc(pTxt)}}',
          '$q : \\; \\text{${_esc(qTxt)}}',
          '',
          latexArr,
        ],
        steps: steps,
        canvasData: ConnectivesCanvasData(
          mode: 1,
          colHeadersLaTeX: headersTex,
          colHeadersPlain: headersPlain,
          rows: rows,
          rowScenarios: scenarios,
          headerLaTeX: '\\text{Conjunction Truth Table: } $targetTex',
          subHeaderLaTeX: '\\text{Final column } $targetTex = \\mathbf{[$finalSeq]}',
          card1Title: 'Rows (2²)',
          card1LaTeX: '\\mathbf{4}',
          card2Title: 'Columns',
          card2LaTeX: '${headersTex.length}',
          card3Title: 'True Rows',
          card3LaTeX: '\\mathbf{$trueCount / 4}',
          bottomSummaryLaTeX: '\\therefore \\; $targetTex = \\mathbf{[$finalSeq]}',
        ),
      );
    } catch (e) {
      return ConnectivesResult.error(
        mode: 1,
        message: e is FormatException
            ? e.message
            : 'Please select a conjunction truth table to construct.',
      );
    }
  }

  // ===========================================================================
  // MODE 2: ALL 6 LOGICAL CONNECTIVES REFERENCE WALLCHART (p. 131 & Table 10.14)
  // ===========================================================================
  static ConnectivesResult solveWallchart(String selectedKey) {
    final active = sixConnectives.firstWhere(
          (c) => c.key == selectedKey,
      orElse: () => sixConnectives.first,
    );

    final StringBuffer tbl = StringBuffer();
    tbl.write(
      '\\begin{array}{|c|l|l|c|} \\hline '
          '\\textbf{\\#} & \\textbf{Connective} & \\textbf{English Word} & \\textbf{Symbol} \\\\ \\hline ',
    );
    for (int i = 0; i < sixConnectives.length; i++) {
      final c = sixConnectives[i];
      final bool isSel = c.key == active.key;
      if (isSel) {
        tbl.write(
          '\\mathbf{${i + 1}} & \\mathbf{\\text{${_esc(c.name)}}} & \\mathbf{\\text{${_esc(c.word)}}} & \\mathbf{${c.symbolLaTeX}} \\\\ \\hline ',
        );
      } else {
        tbl.write(
          '${i + 1} & \\text{${_esc(c.name)}} & \\text{${_esc(c.word)}} & ${c.symbolLaTeX} \\\\ \\hline ',
        );
      }
    }
    tbl.write('\\end{array}');
    final String wallchartTex = tbl.toString();

    return ConnectivesResult(
      mode: 2,
      highlightSuccess: true,
      finalAnswersLaTeX: {
        'Selected Connective': '\\mathbf{\\text{${_esc(active.name)}}}',
        'English Word(s)': '\\text{${_esc(active.word)}}',
        'Logical Symbol': '\\mathbf{${active.symbolLaTeX}}',
      },
      workingsLaTeX: [
        '\\textbf{Complete SS1 Logical Connectives Wallchart (All 6 Symbols):}',
        wallchartTex,
      ],
      steps: [
        ConnectivesStep(
          title: 'Spotlight: ${active.name} (${active.symbolPlain}) — "${active.word}"',
          description:
          '• **Golden Truth Rule:** ${active.rule}\n'
              '• **Worked SS1 Example:** ${active.example}',
          mathLinesLaTeX: [
            '\\text{${_esc(active.name)}} \\quad \\longleftrightarrow \\quad \\textbf{"${_esc(active.word)}"} \\quad \\longleftrightarrow \\quad \\mathbf{${active.symbolLaTeX}}',
          ],
        ),
        ConnectivesStep(
          title: 'Memory Trick to Never Confuse ∧ (AND) vs ∨ (OR)!',
          description:
          '• Look at the shape of **\$\\land\$** (Conjunction / **A**ND) — it looks just like a capital letter **A** without the crossbar!\n'
              '• Look at **\$\\lor\$** (Disjunction / **O**R) — it opens upward like a cup catching EITHER drop of water (just one True makes it True)!',
          mathLinesLaTeX: [
            '\\land \\; (\\text{looks like } \\mathbf{A}\\text{ND}), \\qquad \\lor \\; (\\text{cup for } \\mathbf{O}\\text{R})',
          ],
        ),
      ],
      canvasData: ConnectivesCanvasData(
        mode: 2,
        wallchartBoxLaTeX: wallchartTex,
        headerLaTeX: '\\text{All 6 Logical Connectives \\& Symbols Wallchart}',
        subHeaderLaTeX:
        '\\text{Highlighted: ${_esc(active.name)} } (${active.symbolLaTeX})',
        card1Title: 'Connective',
        card1LaTeX: '\\text{${_esc(active.name)}}',
        card2Title: 'Word',
        card2LaTeX: '\\text{${_esc(active.word)}}',
        card3Title: 'Symbol',
        card3LaTeX: '\\mathbf{${active.symbolLaTeX}}',
        bottomSummaryLaTeX:
        '\\text{${_esc(active.name)}: } \\mathbf{${active.symbolLaTeX}} \\; (\\text{"${_esc(active.word)}"})',
      ),
    );
  }
}