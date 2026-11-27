import 'implicative_statements_models.dart';

/// AST Node for the recursive-descent Implication parser supporting ~, ∧, ∨, ⇒, ( ).
abstract class _ImpNode {
  String get plain;
  String get latex;
  bool eval(Map<String, bool> env);
  void collectSubExpressions(List<_ImpNode> out, Set<String> seen);
}

class _ImpVarNode extends _ImpNode {
  final String name;
  _ImpVarNode(this.name);

  @override
  String get plain => name;
  @override
  String get latex => name;
  @override
  bool eval(Map<String, bool> env) => env[name] ?? false;
  @override
  void collectSubExpressions(List<_ImpNode> out, Set<String> seen) {}
}

class _ImpNotNode extends _ImpNode {
  final _ImpNode child;
  _ImpNotNode(this.child);

  bool get _needsParens => child is _ImpBinNode;

  @override
  String get plain => _needsParens ? '~(${child.plain})' : '~${child.plain}';
  @override
  String get latex =>
      _needsParens ? '\\sim(${child.latex})' : '\\sim ${child.latex}';
  @override
  bool eval(Map<String, bool> env) => !child.eval(env);

  @override
  void collectSubExpressions(List<_ImpNode> out, Set<String> seen) {
    child.collectSubExpressions(out, seen);
    if (seen.add(plain)) out.add(this);
  }
}

class _ImpBinNode extends _ImpNode {
  final String op; // 'AND', 'OR', 'IMP'
  final _ImpNode left;
  final _ImpNode right;
  _ImpBinNode(this.op, this.left, this.right);

  String _wp(_ImpNode n) => n is _ImpBinNode ? '(${n.plain})' : n.plain;
  String _wl(_ImpNode n) => n is _ImpBinNode ? '(${n.latex})' : n.latex;

  @override
  String get plain {
    final String sym = op == 'AND' ? '∧' : (op == 'OR' ? '∨' : '⇒');
    return '${_wp(left)} $sym ${_wp(right)}';
  }

  @override
  String get latex {
    final String sym =
    op == 'AND' ? '\\land' : (op == 'OR' ? '\\lor' : '\\Rightarrow');
    return '${_wl(left)} $sym ${_wl(right)}';
  }

  @override
  bool eval(Map<String, bool> env) {
    final bool l = left.eval(env);
    final bool r = right.eval(env);
    if (op == 'AND') return l && r;
    if (op == 'OR') return l || r;
    return !l || r; // P ⇒ Q is False ONLY when l == true && r == false!
  }

  @override
  void collectSubExpressions(List<_ImpNode> out, Set<String> seen) {
    left.collectSubExpressions(out, seen);
    right.collectSubExpressions(out, seen);
    if (seen.add(plain)) out.add(this);
  }
}

/// Private recursive-descent logic parser (Precedence: ( ) > ~ > ∧ > ∨ > ⇒).
class _ImpExprParser {
  final List<String> tokens;
  int pos = 0;

  _ImpExprParser._(this.tokens);

  static _ImpNode parse(String raw) {
    final String norm = raw
        .trim()
        .replaceAll('[', '(')
        .replaceAll(']', ')')
        .replaceAll('=>', '⇒')
        .replaceAll('->', '⇒')
        .replaceAll('→', '⇒')
        .replaceAll('¬', '~')
        .replaceAll('−', '~')
        .replaceAll('-', '~')
        .replaceAll('!', '~')
        .replaceAll('&', '∧')
        .replaceAll('^', '∧')
        .replaceAll('|', '∨')
        .replaceAll(RegExp(r'\bNOT\b', caseSensitive: false), '~')
        .replaceAll(RegExp(r'\bAND\b', caseSensitive: false), '∧')
        .replaceAll(RegExp(r'\bOR\b', caseSensitive: false), '∨')
        .replaceAll(RegExp(r'\bIMPLIES\b', caseSensitive: false), '⇒');

    final List<String> toks = [];
    for (int i = 0; i < norm.length; i++) {
      final String ch = norm[i];
      if (ch.trim().isEmpty) continue;
      if ('()~∧∨⇒'.contains(ch)) {
        toks.add(ch);
      } else if (RegExp(r'[A-Za-z]').hasMatch(ch)) {
        toks.add(ch.toUpperCase());
      } else {
        throw FormatException(
          'Unrecognised symbol "$ch". Use letters (P, Q, R, S) and ~, ∧, ∨, ⇒, ( ).',
        );
      }
    }

    if (toks.isEmpty) {
      throw const FormatException('Please build an implication formula using the keypad.');
    }

    final parser = _ImpExprParser._(toks);
    final _ImpNode root = parser._parseImp();
    if (parser.pos != toks.length) {
      throw const FormatException(
        'Unexpected symbol or unmatched bracket in your implication formula.',
      );
    }
    return root;
  }

  _ImpNode _parseImp() {
    final _ImpNode left = _parseOr();
    if (pos < tokens.length && tokens[pos] == '⇒') {
      pos++;
      return _ImpBinNode('IMP', left, _parseImp()); // right-associative
    }
    return left;
  }

  _ImpNode _parseOr() {
    _ImpNode node = _parseAnd();
    while (pos < tokens.length && tokens[pos] == '∨') {
      pos++;
      node = _ImpBinNode('OR', node, _parseAnd());
    }
    return node;
  }

  _ImpNode _parseAnd() {
    _ImpNode node = _parseUnary();
    while (pos < tokens.length && tokens[pos] == '∧') {
      pos++;
      node = _ImpBinNode('AND', node, _parseUnary());
    }
    return node;
  }

  _ImpNode _parseUnary() {
    if (pos < tokens.length && tokens[pos] == '~') {
      pos++;
      return _ImpNotNode(_parseUnary());
    }
    return _parsePrimary();
  }

  _ImpNode _parsePrimary() {
    if (pos >= tokens.length) {
      throw const FormatException('Incomplete logic expression — missing a statement letter.');
    }
    final String tok = tokens[pos];
    if (tok == '(') {
      pos++;
      final _ImpNode inner = _parseImp();
      if (pos >= tokens.length || tokens[pos] != ')') {
        throw const FormatException('Missing closing bracket ")" in your formula.');
      }
      pos++;
      return inner;
    }
    if (RegExp(r'^[A-Z]$').hasMatch(tok)) {
      pos++;
      return _ImpVarNode(tok);
    }
    throw FormatException('Unexpected "$tok" where a statement letter (P, Q, R, S) was expected.');
  }

  static List<String> extractVars(_ImpNode node) {
    final List<String> vars = [];
    void walk(_ImpNode n) {
      if (n is _ImpVarNode) {
        if (!vars.contains(n.name)) vars.add(n.name);
      } else if (n is _ImpNotNode) {
        walk(n.child);
      } else if (n is _ImpBinNode) {
        walk(n.left);
        walk(n.right);
      }
    }
    walk(node);
    vars.sort();
    return vars;
  }
}

class ImplicativeStatementsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<ImplicativePreset> examPresets = [
    // Mode 0: Build & Evaluate P ⇒ Q (Examples 4–5, Ex 10.3 #1–#7, #9)
    ImplicativePreset(
      chipLabel: "Broken Promise (T ⇒ F = F!): If 2 + 3 = 5, then 3 + 4 > 9",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "2 + 3 = 5",
      qText: "3 + 4 > 9",
    ),
    ImplicativePreset(
      chipLabel: "Surprising True (F ⇒ F = T!): If dogs lay eggs, then men can be pregnant",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "Dogs lay eggs",
      qText: "Men can be pregnant",
    ),
    ImplicativePreset(
      chipLabel: "Vacuously True (F ⇒ T = T!): If Abuja is not in Nigeria, then 6 is even",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "Abuja is not in Nigeria",
      qText: "6 is an even integer",
    ),
    ImplicativePreset(
      chipLabel: "Promise Kept (T ⇒ T = T): If sugar is sweet, then roses are red",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "Sugar is sweet",
      qText: "Roses are red",
    ),
    ImplicativePreset(
      chipLabel: "Study Promise: If Bayo studies hard (S), then he will pass (R)",
      mode: 0,
      pSym: "S",
      qSym: "R",
      pText: "Bayo studies hard",
      qText: "Bayo will pass",
      pTruthChoice: "T",
      qTruthChoice: "T",
    ),
    ImplicativePreset(
      chipLabel: "Algebra Implication: x + 2 = 0 ⇒ x = −2",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "x + 2 = 0",
      qText: "x = -2",
      pTruthChoice: "T",
      qTruthChoice: "T",
    ),
    ImplicativePreset(
      chipLabel: "Geography Implication: Aba is in Nigeria ⇒ Aba is in Africa",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "Aba is a town in Nigeria",
      qText: "Aba is a town in Africa",
    ),

    // Mode 1: Converse, Inverse & Contrapositive Lab (Ex 10.3 #8 & #10)
    ImplicativePreset(
      chipLabel: "WAEC Contrapositive: Final-Year Student ⇒ Allowed to Wear White Shirt",
      mode: 1,
      pSym: "P",
      qSym: "Q",
      pText: "A student is in the final year",
      qText: "The student is allowed to wear a white shirt",
    ),
    ImplicativePreset(
      chipLabel: "Converse / Inverse / Contrapositive: Pass Exam ⇒ Admitted to University",
      mode: 1,
      pSym: "P",
      qSym: "Q",
      pText: "You pass the matriculation examination",
      qText: "You will be admitted into the university",
    ),
    ImplicativePreset(
      chipLabel: "Math Contrapositive: x > 5 ⇒ 2x + 3 > 13",
      mode: 1,
      pSym: "P",
      qSym: "Q",
      pText: "x > 5",
      qText: "2x + 3 > 13",
    ),

    // Mode 2: Custom Implication Truth Tables
    ImplicativePreset(
      chipLabel: "Standard Implication Table: S ⇒ R (Table 10.5)",
      mode: 2,
      exprRaw: "S ⇒ R",
    ),
    ImplicativePreset(
      chipLabel: "Negated Antecedent Table: ~P ⇒ Q",
      mode: 2,
      exprRaw: "~P ⇒ Q",
    ),
    ImplicativePreset(
      chipLabel: "Contrapositive Table: ~Q ⇒ ~P",
      mode: 2,
      exprRaw: "~Q ⇒ ~P",
    ),
    ImplicativePreset(
      chipLabel: "3-Var Implication (8 Rows!): (P ∧ Q) ⇒ R",
      mode: 2,
      exprRaw: "(P ∧ Q) ⇒ R",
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

  static String _capFirst(String s) {
    final String t = s.trim();
    if (t.isEmpty) return '';
    return '${t[0].toUpperCase()}${t.substring(1)}';
  }

  static String _lowerStart(String s) {
    final String t = s.trim();
    if (t.isEmpty) return '';
    if (t.startsWith('I ') ||
        t.startsWith('Bayo') ||
        t.startsWith('Abuja') ||
        t.startsWith('Aba') ||
        t.startsWith('Nigeria') ||
        t.startsWith('Jide')) {
      return t;
    }
    return '${t[0].toLowerCase()}${t.substring(1)}';
  }

  /// Clean English/math negator for Converse/Inverse/Contrapositive construction.
  static String _negateSentence(String raw) {
    final String core = raw.trim().replaceAll(RegExp(r'[.?!]+$'), '').trim();
    if (core.isEmpty) return 'it is not the case';

    // Math inequalities
    if (core.contains(' > ')) return core.replaceFirst(' > ', ' ≤ ');
    if (core.contains(' < ')) return core.replaceFirst(' < ', ' ≥ ');
    if (core.contains(' ≥ ')) return core.replaceFirst(' ≥ ', ' < ');
    if (core.contains(' ≤ ')) return core.replaceFirst(' ≤ ', ' > ');
    if (core.contains(' = ')) return core.replaceFirst(' = ', ' ≠ ');
    if (core.contains(' ≠ ')) return core.replaceFirst(' ≠ ', ' = ');

    final Match? auxNot = RegExp(
      r'\b(is|are|was|were|can|will|has|have)\s+not\b',
      caseSensitive: false,
    ).firstMatch(core);
    if (auxNot != null) {
      return core.replaceFirst(auxNot.group(0)!, auxNot.group(1)!);
    }

    final Match? aux = RegExp(
      r'\b(is|are|was|were|will|can)\b',
      caseSensitive: false,
    ).firstMatch(core);
    if (aux != null) {
      return core.replaceFirst(
        RegExp('\\b${aux.group(1)!}\\b', caseSensitive: false),
        '${aux.group(1)!} not',
      );
    }

    if (RegExp(r'\bpass\b', caseSensitive: false).hasMatch(core)) {
      return core.replaceFirst(
        RegExp(r'\bpass\b', caseSensitive: false),
        'do not pass',
      );
    }
    if (RegExp(r'\bstudies\b', caseSensitive: false).hasMatch(core)) {
      return core.replaceFirst(
        RegExp(r'\bstudies\b', caseSensitive: false),
        'does not study',
      );
    }
    return 'it is not true that ${_lowerStart(core)}';
  }

  static ({bool isTrue, String proof}) _evaluateClause(
      String raw,
      String manualChoice,
      ) {
    if (manualChoice == 'T') {
      return (isTrue: true, proof: 'Selected as **True (\$T\$)**.');
    }
    if (manualChoice == 'F') {
      return (isTrue: false, proof: 'Selected as **False (\$F\$)**.');
    }

    final String clean =
    raw.trim().replaceAll(RegExp(r'[.?!]+$'), '').trim();
    final String low = clean.toLowerCase();

    final Map<String, ({bool ok, String why})> facts = {
      'dogs lay eggs': (ok: false, why: 'Dogs are mammals (they give birth to live puppies, NOT eggs) → **False (\$F\$)**.'),
      'men can be pregnant': (ok: false, why: 'Biologically, men cannot get pregnant → **False (\$F\$)**.'),
      'sugar is sweet': (ok: true, why: 'Sugar tastes sweet → **True (\$T\$)**.'),
      'roses are red': (ok: true, why: 'Classic textbook fact (roses are red) → **True (\$T\$)**.'),
      'abuja is not in nigeria': (ok: false, why: 'Abuja IS the capital of Nigeria, so saying it is "not in Nigeria" is **False (\$F\$)**.'),
      '6 is an even integer': (ok: true, why: '\$6 \\div 2 = 3\$ remainder \$0\$, so 6 IS even → **True (\$T\$)**.'),
      '6 is an even number': (ok: true, why: '\$6 \\div 2 = 3\$ remainder \$0\$, so 6 IS even → **True (\$T\$)**.'),
      'aba is a town in nigeria': (ok: true, why: 'Aba is a major commercial city in Abia State, Nigeria → **True (\$T\$)**.'),
      'aba is a town in africa': (ok: true, why: 'Since Nigeria is in Africa, Aba is in Africa → **True (\$T\$)**.'),
    };
    if (facts.containsKey(low)) {
      final f = facts[low]!;
      return (isTrue: f.ok, proof: f.why);
    }

    // Simple arithmetic relation: "2 + 3 = 5", "3 + 4 > 9"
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
      proof: 'Evaluating LHS = **${lhs.round()}** vs RHS = **${rhs.round()}** → **${ok ? 'True (\$T\$)' : 'False (\$F\$)'}**.',
      );
    }

    return (
    isTrue: true,
    proof: 'Assumed **True (\$T\$)** in this scenario *(tap T / F above to test other combinations!)*',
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
  // MODE 0: BUILD & EVALUATE `IF P, THEN Q` (Examples 4–5, Ex 10.3 #1–#7, #9)
  // ===========================================================================
  static ImplicativeResult solveImplicationCheck({
    required String pSymRaw,
    required String qSymRaw,
    required String pTextRaw,
    required String qTextRaw,
    String pTruthChoice = 'auto',
    String qTruthChoice = 'auto',
  }) {
    try {
      final String p = pSymRaw.trim().isEmpty ? 'P' : pSymRaw.trim()[0];
      final String q = qSymRaw.trim().isEmpty ? 'Q' : qSymRaw.trim()[0];
      final String pTxt = pTextRaw.trim().replaceAll(RegExp(r'\.$'), '');
      final String qTxt = qTextRaw.trim().replaceAll(RegExp(r'\.$'), '');
      if (pTxt.isEmpty || qTxt.isEmpty) {
        throw const FormatException(
          'Please enter BOTH the Antecedent (If-clause) and Consequent (Then-clause)!',
        );
      }

      final pEval = _evaluateClause(pTxt, pTruthChoice);
      final qEval = _evaluateClause(qTxt, qTruthChoice);
      final bool impVal = !pEval.isTrue || qEval.isTrue;

      final String pC = pEval.isTrue ? 'T' : 'F';
      final String qC = qEval.isTrue ? 'T' : 'F';
      final String finC = impVal ? 'T' : 'F';
      final String verdict = impVal ? 'True (T)' : 'False (F)';

      final String ifThenEnglish =
          'If ${_lowerStart(pTxt)}, then ${_lowerStart(qTxt)}.';

      String promiseExplain;
      String promiseBadge;
      if (pEval.isTrue && qEval.isTrue) {
        promiseBadge = 'PROMISE KEPT ✓ (T ⇒ T = T)';
        promiseExplain =
        '• **Promise Analogy:** The *If*-condition happened (**$p = T**) AND the *Then*-result happened (**$q = T**).\n'
            '• The promise was **KEPT** → **TRUE (T)**!';
      } else if (pEval.isTrue && !qEval.isTrue) {
        promiseBadge = 'BROKEN PROMISE ✗ (T ⇒ F = F)';
        promiseExplain =
        '• **Promise Analogy (THE ONLY FALSE CASE!):** The *If*-condition happened (**$p = T**), yet the promised *Then*-result **FAILED** (**$q = F**).\n'
            '• The promise was **BROKEN** → **FALSE (F)**!';
      } else if (!pEval.isTrue && qEval.isTrue) {
        promiseBadge = 'VACUOUSLY TRUE ✓ (F ⇒ T = T)';
        promiseExplain =
        '• **Promise Analogy (Don\'t Get Tricked!):** The *If*-condition did **NOT** even happen (**$p = F**). Because the condition was never triggered, nobody broke the promise!\n'
            '• Whenever the antecedent is **F**, **\$F \\Rightarrow T = T\$** (**TRUE**)!';
      } else {
        promiseBadge = 'VACUOUSLY TRUE ✓ (F ⇒ F = T)';
        promiseExplain =
        '• **Promise Analogy (Classic Exam Surprise!):** Neither the *If*-condition (**$p = F**) nor the *Then*-result (**$q = F**) happened. Since the *If*-condition never happened, the promise was NEVER broken!\n'
            '• Therefore **\$F \\Rightarrow F = T\$** (**TRUE**)!';
      }

      final String table105 = _buildLatexArray(
        [p, q, '$p \\Rightarrow $q'],
        const [
          [true, true, true],
          [true, false, false],
          [false, true, true],
          [false, false, true],
        ],
      );

      final List<ImplicativeStep> steps = [
        ImplicativeStep(
          title: 'Step 1: Identify the Antecedent (\$$p\$) and Consequent (\$$q\$)',
          description:
          '• In a conditional statement **"If \$$p\$, then \$$q\$"** (written **\$$p \\Rightarrow $q\$**):\n'
              '  1. **Antecedent (\$$p\$ — the "If" hypothesis):** "$pTxt."\n'
              '  2. **Consequent (\$$q\$ — the "Then" conclusion):** "$qTxt."\n'
              '• **6 Valid Ways to Read \$$p \\Rightarrow $q\$ in Exams:** *"If $p, then $q"*, *"$p implies $q"*, *"$q if $p"*, *"$p only if $q"*, *"$p is sufficient for $q"*, and *"$q is necessary for $p"*!',
          mathLinesLaTeX: [
            '\\text{Antecedent } ($p): \\; \\text{${_esc(pTxt)}}',
            '\\text{Consequent } ($q): \\; \\text{${_esc(qTxt)}}',
            '$p \\Rightarrow $q : \\; \\text{${_esc(ifThenEnglish)}}',
          ],
        ),
        ImplicativeStep(
          title: 'Step 2: Check the Individual Truth Values of \$$p\$ and \$$q\$',
          description:
          '• **Antecedent (\$$p\$):** ${pEval.proof}\n'
              '• **Consequent (\$$q\$):** ${qEval.proof}',
          mathLinesLaTeX: ['$p = \\mathbf{$pC}, \\qquad $q = \\mathbf{$qC}'],
        ),
        ImplicativeStep(
          title: 'Step 3: Apply the Golden "Broken Promise" Rule for Implication',
          description:
          '• **Golden Rule of Implication:** **\$$p \\Rightarrow $q\$** is **FALSE (F)** ONLY when **\$$p = T\$** and **\$$q = F\$** (a broken promise)! All other 3 rows are **TRUE (T)**.\n'
              '$promiseExplain',
          mathLinesLaTeX: [
            '$p \\Rightarrow $q = $pC \\Rightarrow $qC = \\mathbf{$finC} \\; (\\mathbf{\\text{$verdict}})',
            table105,
          ],
        ),
      ];

      return ImplicativeResult(
        mode: 0,
        highlightSuccess: impVal,
        finalAnswersLaTeX: {
          'Antecedent ($p)': '\\text{${_esc(pTxt)}} \\; (\\mathbf{$pC})',
          'Consequent ($q)': '\\text{${_esc(qTxt)}} \\; (\\mathbf{$qC})',
          'Implication ($p ⇒ $q)': '\\mathbf{\\text{$verdict}}',
        },
        workingsLaTeX: [
          '\\textbf{Implicative Statement: } $p \\Rightarrow $q',
          '\\text{${_esc(ifThenEnglish)}}',
          '',
          '$p = $pC, \\quad $q = $qC',
          '$p \\Rightarrow $q = $pC \\Rightarrow $qC = \\mathbf{$finC} \\; (\\mathbf{\\text{$verdict}})',
        ],
        steps: steps,
        canvasData: ImplicativeCanvasData(
          mode: 0,
          pSym: p,
          qSym: q,
          pTextPlain: pTxt,
          qTextPlain: qTxt,
          pVal: pEval.isTrue,
          qVal: qEval.isTrue,
          finalVal: impVal,
          promiseStatusPlain: promiseBadge,
          headerLaTeX: '\\text{Broken-Promise Implication Checker: } $p \\Rightarrow $q',
          subHeaderLaTeX: '$pC \\Rightarrow $qC = \\mathbf{\\text{$verdict}}',
          card1Title: 'Antecedent ($p)',
          card1LaTeX: '\\mathbf{$pC}',
          card2Title: 'Consequent ($q)',
          card2LaTeX: '\\mathbf{$qC}',
          card3Title: '$p ⇒ $q',
          card3LaTeX: '\\mathbf{$finC}',
          bottomSummaryLaTeX: '\\therefore \\; $p \\Rightarrow $q \\text{ is } \\mathbf{\\text{$verdict}}',
        ),
      );
    } catch (e) {
      return ImplicativeResult.error(
        mode: 0,
        message: e is FormatException
            ? e.message
            : 'Please enter both Antecedent (P) and Consequent (Q).',
      );
    }
  }

  // ===========================================================================
  // MODE 1: CONVERSE, INVERSE & CONTRAPOSITIVE LAB (Ex 10.3 #8 & #10)
  // ===========================================================================
  static ImplicativeResult solveFourWayLab({
    required String pSymRaw,
    required String qSymRaw,
    required String pTextRaw,
    required String qTextRaw,
  }) {
    try {
      final String p = pSymRaw.trim().isEmpty ? 'P' : pSymRaw.trim()[0];
      final String q = qSymRaw.trim().isEmpty ? 'Q' : qSymRaw.trim()[0];
      final String pTxt = pTextRaw.trim().replaceAll(RegExp(r'\.$'), '');
      final String qTxt = qTextRaw.trim().replaceAll(RegExp(r'\.$'), '');
      if (pTxt.isEmpty || qTxt.isEmpty) {
        throw const FormatException(
          'Please enter BOTH Antecedent (P) and Consequent (Q) to generate Converse, Inverse & Contrapositive!',
        );
      }

      final String notP = _negateSentence(pTxt);
      final String notQ = _negateSentence(qTxt);

      final String origEng = 'If ${_lowerStart(pTxt)}, then ${_lowerStart(qTxt)}.';
      final String convEng = 'If ${_lowerStart(qTxt)}, then ${_lowerStart(pTxt)}.';
      final String invEng = 'If ${_lowerStart(notP)}, then ${_lowerStart(notQ)}.';
      final String contraEng = 'If ${_lowerStart(notQ)}, then ${_lowerStart(notP)}.';

      const List<({bool p, bool q})> inputs = [
        (p: true, q: true),
        (p: true, q: false),
        (p: false, q: true),
        (p: false, q: false),
      ];

      final List<String> headersTex = [
        p,
        q,
        '\\sim $p',
        '\\sim $q',
        '$p \\Rightarrow $q',
        '$q \\Rightarrow $p',
        '\\sim $p \\Rightarrow \\sim $q',
        '\\sim $q \\Rightarrow \\sim $p',
      ];
      final List<List<bool>> rows = inputs.map((r) {
        final bool np = !r.p;
        final bool nq = !r.q;
        return [
          r.p,
          r.q,
          np,
          nq,
          !r.p || r.q, // Original
          !r.q || r.p, // Converse
          !np || nq, // Inverse
          !nq || np, // Contrapositive
        ];
      }).toList();

      final String fullProofTable = _buildLatexArray(headersTex, rows);

      final List<ImplicativeStep> steps = [
        ImplicativeStep(
          title: 'Step 1: Label Original Statement (\$$p \\Rightarrow $q\$) & Form Negations (\$\\sim $p, \\; \\sim $q\$)',
          description:
          '• **Watch Out for "Q if P" Phrasing!** Remember that *"A student wears a white shirt **if** he is in final year"* means **"If** he is in final year (**\$$p\$**), **then** he wears a white shirt (**\$$q\$**)"!\n'
              '• Write both negations clearly:\n'
              '  • **\$\\sim $p\$:** "$notP"\n'
              '  • **\$\\sim $q\$:** "$notQ"',
          mathLinesLaTeX: [
            '$p : \\; \\text{${_esc(pTxt)}}, \\qquad \\sim $p : \\; \\text{${_esc(notP)}}',
            '$q : \\; \\text{${_esc(qTxt)}}, \\qquad \\sim $q : \\; \\text{${_esc(notQ)}}',
            '\\textbf{Original } ($p \\Rightarrow $q): \\; \\text{${_esc(origEng)}}',
          ],
        ),
        ImplicativeStep(
          title: 'Step 2: Form the Converse (\$$q \\Rightarrow $p\$) — Just SWAP!',
          description:
          '• **Rule for Converse:** **SWAP** the Antecedent and Consequent (do NOT negate them!).\n'
              '• **Warning:** The Converse is **NOT** logically equivalent to the original statement!',
          mathLinesLaTeX: [
            '\\textbf{Converse } ($q \\Rightarrow $p): \\; \\text{${_esc(convEng)}}',
          ],
        ),
        ImplicativeStep(
          title: 'Step 3: Form the Inverse (\$\\sim $p \\Rightarrow \\sim $q\$) — Just NEGATE!',
          description:
          '• **Rule for Inverse:** **NEGATE** both halves in place (do NOT swap them!).\n'
              '• **Warning:** The Inverse is **NOT** equivalent to the original statement either (it is equivalent to the Converse)!',
          mathLinesLaTeX: [
            '\\textbf{Inverse } (\\sim $p \\Rightarrow \\sim $q): \\; \\text{${_esc(invEng)}}',
          ],
        ),
        ImplicativeStep(
          title: 'Step 4: Form the Contrapositive (\$\\sim $q \\Rightarrow \\sim $p\$) — SWAP AND NEGATE!',
          description:
          '• **Rule for Contrapositive:** **BOTH swap AND negate** both halves!\n'
              '• **WAEC Golden Secret:** The **Contrapositive** is ALWAYS **100% logically equivalent** to the original implication (**\$$p \\Rightarrow $q \\equiv \\sim $q \\Rightarrow \\sim $p\$**)!',
          mathLinesLaTeX: [
            '\\textbf{Contrapositive } (\\sim $q \\Rightarrow \\sim $p): \\; \\text{${_esc(contraEng)}}',
          ],
        ),
        ImplicativeStep(
          title: 'Step 5: Prove Equivalence Using the Complete 4-Row Truth Table',
          description:
          '• Look closely at the truth table below:\n'
              '  1. **Original (\$$p \\Rightarrow $q\$)** = **[T, F, T, T]** and **Contrapositive (\$\\sim $q \\Rightarrow \\sim $p\$)** = **[T, F, T, T]** → **IDENTICAL ✓!**\n'
              '  2. **Converse (\$$q \\Rightarrow $p\$)** = **[T, T, F, T]** and **Inverse (\$\\sim $p \\Rightarrow \\sim $q\$)** = **[T, T, F, T]** → **IDENTICAL to each other, NOT to the original!**',
          mathLinesLaTeX: [
            fullProofTable,
            '\\therefore \\; \\mathbf{$p \\Rightarrow $q \\equiv \\sim $q \\Rightarrow \\sim $p} \\quad \\checkmark',
          ],
        ),
      ];

      return ImplicativeResult(
        mode: 1,
        highlightSuccess: true,
        finalAnswersLaTeX: {
          'Original ($p ⇒ $q)': '\\text{${_esc(origEng)}}',
          'Converse ($q ⇒ $p)': '\\text{${_esc(convEng)}}',
          'Inverse (~$p ⇒ ~$q)': '\\text{${_esc(invEng)}}',
          'Contrapositive (~$q ⇒ ~$p) ≡ Original ✓':
          '\\mathbf{\\text{${_esc(contraEng)}}}',
        },
        workingsLaTeX: [
          '\\textbf{Original } ($p \\Rightarrow $q): \\; \\text{${_esc(origEng)}}',
          '\\textbf{Converse } ($q \\Rightarrow $p): \\; \\text{${_esc(convEng)}}',
          '\\textbf{Inverse } (\\sim $p \\Rightarrow \\sim $q): \\; \\text{${_esc(invEng)}}',
          '\\textbf{Contrapositive } (\\sim $q \\Rightarrow \\sim $p): \\; \\mathbf{\\text{${_esc(contraEng)}}}',
          '',
          fullProofTable,
          '\\therefore \\; \\mathbf{$p \\Rightarrow $q \\equiv \\sim $q \\Rightarrow \\sim $p}',
        ],
        steps: steps,
        canvasData: ImplicativeCanvasData(
          mode: 1,
          pSym: p,
          qSym: q,
          originalPlain: '$p ⇒ $q\n$origEng',
          conversePlain: '$q ⇒ $p\n$convEng',
          inversePlain: '~$p ⇒ ~$q\n$invEng',
          contrapositivePlain: '~$q ⇒ ~$p\n$contraEng',
          headerLaTeX: '\\text{4-Way Conditional Compass: } $p \\Rightarrow $q \\equiv \\sim $q \\Rightarrow \\sim $p',
          subHeaderLaTeX:
          '\\text{Original \\& Contrapositive are ALWAYS logically equivalent [T, F, T, T]!}',
          card1Title: 'Original ≡ Contrapositive',
          card1LaTeX: '\\mathbf{[T, F, T, T]}',
          card2Title: 'Converse ≡ Inverse',
          card2LaTeX: '[T, T, F, T]',
          card3Title: 'Exam Rule',
          card3LaTeX: 'P \\Rightarrow Q \\equiv \\sim Q \\Rightarrow \\sim P',
          bottomSummaryLaTeX:
          '\\therefore \\; \\mathbf{$p \\Rightarrow $q \\equiv \\sim $q \\Rightarrow \\sim $p} \\; (\\text{Proven } \\checkmark)',
        ),
      );
    } catch (e) {
      return ImplicativeResult.error(
        mode: 1,
        message: e is FormatException
            ? e.message
            : 'Please fill in both Antecedent (P) and Consequent (Q).',
      );
    }
  }

  // ===========================================================================
  // MODE 2: CUSTOM IMPLICATION TRUTH TABLE BUILDER
  // ===========================================================================
  static ImplicativeResult solveImplicationTable(String exprRaw) {
    try {
      final String raw = exprRaw.trim();
      if (raw.isEmpty) {
        throw const FormatException(
          'Please build an implication formula using the keypad (e.g. ~P ⇒ Q or (P ∧ Q) ⇒ R).',
        );
      }

      final _ImpNode root = _ImpExprParser.parse(raw);
      final List<String> vars = _ImpExprParser.extractVars(root);
      if (vars.isEmpty || vars.length > 3) {
        throw const FormatException(
          'Please use 1, 2, or 3 statement letters (e.g. P, Q, R or S, R).',
        );
      }

      final List<_ImpNode> derived = [];
      final Set<String> seen = {};
      root.collectSubExpressions(derived, seen);

      final List<String> headersTex = [...vars, ...derived.map((n) => n.latex)];
      final List<String> headersPlain = [...vars, ...derived.map((n) => n.plain)];

      final int n = vars.length;
      final int rowCount = 1 << n;
      final List<List<bool>> matrix = [];
      final List<String> scenarios = [];
      int firstFalseRow = -1;

      for (int r = 0; r < rowCount; r++) {
        final Map<String, bool> env = {};
        final List<bool> rowVals = [];
        final List<String> scParts = [];
        for (int vi = 0; vi < n; vi++) {
          final int bit = (rowCount - 1 - r) >> (n - 1 - vi);
          final bool val = (bit & 1) == 1;
          env[vars[vi]] = val;
          rowVals.add(val);
          scParts.add('${vars[vi]}=${val ? 'T' : 'F'}');
        }
        for (final node in derived) {
          rowVals.add(node.eval(env));
        }
        if (!rowVals.last && firstFalseRow == -1) firstFalseRow = r;
        matrix.add(rowVals);
        scenarios.add('Row ${r + 1}: ${scParts.join(', ')}');
      }

      final String latexArr = _buildLatexArray(headersTex, matrix);
      final String finalSeq = matrix.map((r) => r.last ? 'T' : 'F').join(', ');
      final int trueCount = matrix.where((r) => r.last).length;

      final List<ImplicativeStep> steps = [
        ImplicativeStep(
          title: 'Step 1: Count Variables (\$n = $n\$) & Fill All $rowCount Base Rows',
          description:
          '• With **$n** statement letter${n == 1 ? '' : 's'} (**\$${vars.join(', \\; ')}\$**), there are **\$2^$n = $rowCount\$** rows.\n'
              '• Build intermediate columns from the inside out: **\$${headersTex.join(' \\; \\to \\; ')}\$**.',
          mathLinesLaTeX: ['\\text{Total rows} = 2^$n = \\mathbf{$rowCount}'],
        ),
      ];

      int stepNo = 2;
      for (int di = 0; di < derived.length; di++) {
        final node = derived[di];
        final int colIdx = n + di;
        String ruleDesc;
        if (node is _ImpNotNode) {
          ruleDesc =
          '**Negation Rule:** Flip every row of **\$${node.child.latex}\$** (**T → F**, **F → T**).';
        } else if (node is _ImpBinNode && node.op == 'AND') {
          ruleDesc =
          '**Strict AND Rule:** True (**T**) ONLY when BOTH **\$${node.left.latex}\$** and **\$${node.right.latex}\$** are **T**!';
        } else if (node is _ImpBinNode && node.op == 'OR') {
          ruleDesc =
          '**Friendly OR Rule:** True (**T**) whenever AT LEAST ONE of **\$${node.left.latex}\$** or **\$${node.right.latex}\$** is **T**!';
        } else {
          final b = node as _ImpBinNode;
          ruleDesc =
          '**Broken Promise Rule (\$\\Rightarrow\$):** **FALSE (F)** ONLY when Antecedent **\$${b.left.latex} = T\$** AND Consequent **\$${b.right.latex} = F\$**! Every other row is **TRUE (T)**!';
        }

        final List<String> rowLines = [];
        for (int r = 0; r < rowCount; r++) {
          final String rC = matrix[r][colIdx] ? 'T' : 'F';
          rowLines.add('\\text{${scenarios[r]}} \\implies ${node.latex} = \\mathbf{$rC}');
        }

        steps.add(
          ImplicativeStep(
            title: 'Step $stepNo: Evaluate Column \$${node.latex}\$ Row-by-Row',
            description: '• $ruleDesc',
            mathLinesLaTeX: rowLines,
          ),
        );
        stepNo++;
      }

      steps.add(
        ImplicativeStep(
          title: 'Step $stepNo: Complete Implication Truth Table',
          description:
          '• The final column **\$${root.latex}\$** has **$trueCount True** row(s) and **${rowCount - trueCount} False** row(s): **[$finalSeq]**!',
          mathLinesLaTeX: [latexArr],
        ),
      );

      return ImplicativeResult(
        mode: 2,
        highlightSuccess: true,
        finalAnswersLaTeX: {
          'Proposition': '\\mathbf{${root.latex}}',
          'Final Column (${root.plain})': '\\mathbf{[$finalSeq]}',
          'True Rows': '\\mathbf{$trueCount / $rowCount}',
        },
        workingsLaTeX: [
          '\\textbf{Implication Truth Table for: } ${root.latex}',
          '',
          latexArr,
        ],
        steps: steps,
        canvasData: ImplicativeCanvasData(
          mode: 2,
          colHeadersLaTeX: headersTex,
          colHeadersPlain: headersPlain,
          rows: matrix,
          rowScenarios: scenarios,
          brokenRowIdx: firstFalseRow,
          headerLaTeX: '\\text{Implication Truth Table: } ${root.latex}',
          subHeaderLaTeX: '\\text{Final column} = \\mathbf{[$finalSeq]}',
          card1Title: 'Rows (2ⁿ)',
          card1LaTeX: '\\mathbf{$rowCount}',
          card2Title: 'Columns',
          card2LaTeX: '${headersTex.length}',
          card3Title: 'True Rows',
          card3LaTeX: '\\mathbf{$trueCount / $rowCount}',
          bottomSummaryLaTeX: '\\therefore \\; ${root.latex} = \\mathbf{[$finalSeq]}',
        ),
      );
    } catch (e) {
      return ImplicativeResult.error(
        mode: 2,
        message: e is FormatException
            ? e.message
            : 'Please check your implication formula and try again.',
      );
    }
  }
}