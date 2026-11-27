import 'biconditional_statements_models.dart';

/// Full 5-connective AST Node supporting ~, ∧, ∨, ⇒, ⇔ and parentheses.
abstract class _BiconNode {
  String get plain;
  String get latex;
  bool eval(Map<String, bool> env);
  void collectSubExpressions(List<_BiconNode> out, Set<String> seen);
}

class _BiconVarNode extends _BiconNode {
  final String name;
  _BiconVarNode(this.name);

  @override
  String get plain => name;
  @override
  String get latex => name;
  @override
  bool eval(Map<String, bool> env) => env[name] ?? false;
  @override
  void collectSubExpressions(List<_BiconNode> out, Set<String> seen) {}
}

class _BiconNotNode extends _BiconNode {
  final _BiconNode child;
  _BiconNotNode(this.child);

  bool get _needsParens => child is _BiconBinNode;

  @override
  String get plain => _needsParens ? '~(${child.plain})' : '~${child.plain}';
  @override
  String get latex =>
      _needsParens ? '\\sim(${child.latex})' : '\\sim ${child.latex}';
  @override
  bool eval(Map<String, bool> env) => !child.eval(env);

  @override
  void collectSubExpressions(List<_BiconNode> out, Set<String> seen) {
    child.collectSubExpressions(out, seen);
    if (seen.add(plain)) out.add(this);
  }
}

class _BiconBinNode extends _BiconNode {
  final String op; // 'AND', 'OR', 'IMP', 'IFF'
  final _BiconNode left;
  final _BiconNode right;
  _BiconBinNode(this.op, this.left, this.right);

  String _wp(_BiconNode n) => n is _BiconBinNode ? '(${n.plain})' : n.plain;
  String _wl(_BiconNode n) => n is _BiconBinNode ? '(${n.latex})' : n.latex;

  @override
  String get plain {
    final String sym = op == 'AND'
        ? '∧'
        : (op == 'OR' ? '∨' : (op == 'IMP' ? '⇒' : '⇔'));
    return '${_wp(left)} $sym ${_wp(right)}';
  }

  @override
  String get latex {
    final String sym = op == 'AND'
        ? '\\land'
        : (op == 'OR'
        ? '\\lor'
        : (op == 'IMP' ? '\\Rightarrow' : '\\Leftrightarrow'));
    return '${_wl(left)} $sym ${_wl(right)}';
  }

  @override
  bool eval(Map<String, bool> env) {
    final bool l = left.eval(env);
    final bool r = right.eval(env);
    switch (op) {
      case 'AND':
        return l && r;
      case 'OR':
        return l || r;
      case 'IMP':
        return !l || r;
      default: // 'IFF'
        return l == r;
    }
  }

  @override
  void collectSubExpressions(List<_BiconNode> out, Set<String> seen) {
    left.collectSubExpressions(out, seen);
    right.collectSubExpressions(out, seen);
    if (seen.add(plain)) out.add(this);
  }
}

/// Private recursive-descent propositional logic parser covering all 5 connectives.
/// Precedence (highest to lowest): ( ) > ~ > ∧ > ∨ > ⇒ > ⇔
class _BiconExprParser {
  final List<String> tokens;
  int pos = 0;

  _BiconExprParser._(this.tokens);

  static _BiconNode parse(String raw) {
    final String norm = raw
        .trim()
        .replaceAll('[', '(')
        .replaceAll(']', ')')
        .replaceAll('<=>', '⇔')
        .replaceAll('<->', '⇔')
        .replaceAll('↔', '⇔')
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
        .replaceAll(RegExp(r'\bIFF\b', caseSensitive: false), '⇔')
        .replaceAll(RegExp(r'\bIMPLIES\b', caseSensitive: false), '⇒')
        .replaceAll(RegExp(r'\bNOT\b', caseSensitive: false), '~')
        .replaceAll(RegExp(r'\bAND\b', caseSensitive: false), '∧')
        .replaceAll(RegExp(r'\bOR\b', caseSensitive: false), '∨');

    final List<String> toks = [];
    for (int i = 0; i < norm.length; i++) {
      final String ch = norm[i];
      if (ch.trim().isEmpty) continue;
      if ('()~∧∨⇒⇔'.contains(ch)) {
        toks.add(ch);
      } else if (RegExp(r'[A-Za-z]').hasMatch(ch)) {
        toks.add(ch.toUpperCase());
      } else {
        throw FormatException(
          'Unrecognised symbol "$ch". Use letters (P, Q, R, K, L) and ~, ∧, ∨, ⇒, ⇔, ( ).',
        );
      }
    }

    if (toks.isEmpty) {
      throw const FormatException(
        'Please build a compound logic formula using the one-tap keypad.',
      );
    }

    final parser = _BiconExprParser._(toks);
    final _BiconNode root = parser._parseIff();
    if (parser.pos != toks.length) {
      throw const FormatException(
        'Unexpected symbol or unmatched bracket in your formula. Check your parentheses!',
      );
    }
    return root;
  }

  _BiconNode _parseIff() {
    _BiconNode node = _parseImp();
    while (pos < tokens.length && tokens[pos] == '⇔') {
      pos++;
      node = _BiconBinNode('IFF', node, _parseImp());
    }
    return node;
  }

  _BiconNode _parseImp() {
    final _BiconNode left = _parseOr();
    if (pos < tokens.length && tokens[pos] == '⇒') {
      pos++;
      return _BiconBinNode('IMP', left, _parseImp());
    }
    return left;
  }

  _BiconNode _parseOr() {
    _BiconNode node = _parseAnd();
    while (pos < tokens.length && tokens[pos] == '∨') {
      pos++;
      node = _BiconBinNode('OR', node, _parseAnd());
    }
    return node;
  }

  _BiconNode _parseAnd() {
    _BiconNode node = _parseUnary();
    while (pos < tokens.length && tokens[pos] == '∧') {
      pos++;
      node = _BiconBinNode('AND', node, _parseUnary());
    }
    return node;
  }

  _BiconNode _parseUnary() {
    if (pos < tokens.length && tokens[pos] == '~') {
      pos++;
      return _BiconNotNode(_parseUnary());
    }
    return _parsePrimary();
  }

  _BiconNode _parsePrimary() {
    if (pos >= tokens.length) {
      throw const FormatException(
        'Incomplete formula — missing a statement letter after an operator.',
      );
    }
    final String tok = tokens[pos];
    if (tok == '(') {
      pos++;
      final _BiconNode inner = _parseIff();
      if (pos >= tokens.length || tokens[pos] != ')') {
        throw const FormatException(
          'Missing closing bracket ")" in your formula.',
        );
      }
      pos++;
      return inner;
    }
    if (RegExp(r'^[A-Z]$').hasMatch(tok)) {
      pos++;
      return _BiconVarNode(tok);
    }
    throw FormatException(
      'Unexpected "$tok" where a statement letter (like P, Q, R) was expected.',
    );
  }

  static List<String> extractVars(_BiconNode node) {
    final List<String> vars = [];
    void walk(_BiconNode n) {
      if (n is _BiconVarNode) {
        if (!vars.contains(n.name)) vars.add(n.name);
      } else if (n is _BiconNotNode) {
        walk(n.child);
      } else if (n is _BiconBinNode) {
        walk(n.left);
        walk(n.right);
      }
    }
    walk(node);
    vars.sort();
    return vars;
  }
}

class BiconditionalStatementsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<BiconditionalPreset> examPresets = [
    // Mode 0: Concrete Biconditional Statements (Examples 6 & 7)
    BiconditionalPreset(
      chipLabel: "Twins Both False (F ⇔ F = T!): Goats can fly iff goats have wings",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "Goats can fly",
      qText: "Goats have wings",
    ),
    BiconditionalPreset(
      chipLabel: "Mismatch (F ⇔ T = F): Trees can walk iff men can walk",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "Trees can walk",
      qText: "Men can walk",
    ),
    BiconditionalPreset(
      chipLabel: "Language Link: John speaks English fluently ⇔ born & raised in England",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "John speaks English fluently",
      qText: "John was born and raised in England",
      pTruthChoice: "T",
      qTruthChoice: "F",
    ),
    BiconditionalPreset(
      chipLabel: "Twins Both True (T ⇔ T = T): 2 + 3 = 5 iff 10 ÷ 2 = 5",
      mode: 0,
      pSym: "K",
      qSym: "L",
      pText: "2 + 3 = 5",
      qText: "10 ÷ 2 = 5",
    ),
    BiconditionalPreset(
      chipLabel: "Geometry Iff (T ⇔ T = T): Triangle is equilateral iff all angles are 60°",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "A triangle is equilateral",
      qText: "All three angles are 60 degrees",
      pTruthChoice: "T",
      qTruthChoice: "T",
    ),

    // Mode 1: Complex Compound Truth Tables (Examples 8a, 8b, 8c & Proofs!)
    BiconditionalPreset(
      chipLabel: "Standard Biconditional Table: K ⇔ L",
      mode: 1,
      exprRaw: "K ⇔ L",
    ),
    BiconditionalPreset(
      chipLabel: "Compound Table 1: ~(P ∧ ~Q)",
      mode: 1,
      exprRaw: "~(P ∧ ~Q)",
    ),
    BiconditionalPreset(
      chipLabel: "Compound Table 2: ~P ⇒ Q",
      mode: 1,
      exprRaw: "~P ⇒ Q",
    ),
    BiconditionalPreset(
      chipLabel: "Complex Biconditional: (P ∨ Q) ⇔ (P ∨ ~Q)",
      mode: 1,
      exprRaw: "(P ∨ Q) ⇔ (P ∨ ~Q)",
    ),
    BiconditionalPreset(
      chipLabel: "Prove 2-Way Definition: (P ⇔ Q) ⇔ ((P ⇒ Q) ∧ (Q ⇒ P))",
      mode: 1,
      exprRaw: "(P ⇔ Q) ⇔ ((P ⇒ Q) ∧ (Q ⇒ P))",
    ),
    BiconditionalPreset(
      chipLabel: "Contrapositive Biconditional: (P ⇒ Q) ⇔ (~Q ⇒ ~P)",
      mode: 1,
      exprRaw: "(P ⇒ Q) ⇔ (~Q ⇒ ~P)",
    ),
    BiconditionalPreset(
      chipLabel: "3-Variable Biconditional (8 Rows!): (P ∧ Q) ⇔ R",
      mode: 1,
      exprRaw: "(P ∧ Q) ⇔ R",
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

  static String _lowerStart(String s) {
    final String t = s.trim();
    if (t.isEmpty) return '';
    if (t.startsWith('I ') ||
        t.startsWith('John') ||
        t.startsWith('Nigeria') ||
        t.startsWith('England')) {
      return t;
    }
    return '${t[0].toLowerCase()}${t.substring(1)}';
  }

  static String _capFirst(String s) {
    final String t = s.trim();
    if (t.isEmpty) return '';
    return '${t[0].toUpperCase()}${t.substring(1)}';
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

  /// Auto-evaluates well-known factual and simple arithmetic clauses for Mode 0!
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
      'goats can fly': (
      ok: false,
      why: 'Goats are land animals and cannot fly → **False (\$F\$)**.',
      ),
      'goats have wings': (
      ok: false,
      why: 'Goats have four legs, NOT wings → **False (\$F\$)**.',
      ),
      'trees can walk': (
      ok: false,
      why: 'Trees are rooted in the ground and cannot walk → **False (\$F\$)**.',
      ),
      'men can walk': (
      ok: true,
      why: 'Humans (men) can walk → **True (\$T\$)**.',
      ),
      'a triangle is equilateral': (
      ok: true,
      why: 'Assumed **True (\$T\$)** in the geometry definition check.',
      ),
      'all three angles are 60 degrees': (
      ok: true,
      why: 'In an equilateral triangle, \$180^\\circ \\div 3 = 60^\\circ\$ each → **True (\$T\$)**.',
      ),
    };
    if (facts.containsKey(low)) {
      final f = facts[low]!;
      return (isTrue: f.ok, proof: f.why);
    }

    // Simple arithmetic relation: "2 + 3 = 5", "10 ÷ 2 = 5"
    final Match? rel = RegExp(
      r'^(-?\d+)\s*([\+\-\*×÷/])?\s*(-?\d+)?\s*(=|≠|!=|>|<|≥|>=|≤|<=)\s*(-?\d+)$',
    ).firstMatch(clean);
    if (rel != null) {
      final double a = double.parse(rel.group(1)!);
      final String? opA = rel.group(2);
      final double? b =
      rel.group(3) != null ? double.parse(rel.group(3)!) : null;
      final String rOp = rel.group(4)!;
      final double rhs = double.parse(rel.group(5)!);
      double lhs = a;
      if (opA != null && b != null) {
        if (opA == '+') lhs = a + b;
        if (opA == '-') lhs = a - b;
        if (opA == '*' || opA == '×') lhs = a * b;
        if ((opA == '/' || opA == '÷') && b != 0) lhs = a / b;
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
      'Evaluating LHS = **${lhs.round()}** vs RHS = **${rhs.round()}** → **${ok ? 'True (\$T\$)' : 'False (\$F\$)'}**.',
      );
    }

    return (
    isTrue: true,
    proof:
    'Assumed **True (\$T\$)** *(tap the T / F pills above to test any combination!)*',
    );
  }

  // ===========================================================================
  // MODE 0: BICONDITIONAL BUILDER & TRUTH CHECKER (Examples 6 & 7)
  // ===========================================================================
  static BiconditionalResult solveBiconditionalCheck({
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
          'Please enter BOTH Statement 1 and Statement 2 to build the biconditional!',
        );
      }

      final pEval = _evaluateClause(pTxt, pTruthChoice);
      final qEval = _evaluateClause(qTxt, qTruthChoice);

      final bool fwd = !pEval.isTrue || qEval.isTrue; // P ⇒ Q
      final bool bwd = !qEval.isTrue || pEval.isTrue; // Q ⇒ P
      final bool iffVal = pEval.isTrue == qEval.isTrue; // P ⇔ Q

      final String pC = pEval.isTrue ? 'T' : 'F';
      final String qC = qEval.isTrue ? 'T' : 'F';
      final String fwdC = fwd ? 'T' : 'F';
      final String bwdC = bwd ? 'T' : 'F';
      final String finC = iffVal ? 'T' : 'F';
      final String verdict = iffVal ? 'True (T)' : 'False (F)';

      final String iffEnglish =
          '${_capFirst(pTxt)} if and only if ${_lowerStart(qTxt)}.';
      final String dir1Eng =
          'If ${_lowerStart(pTxt)}, then ${_lowerStart(qTxt)}.';
      final String dir2Eng =
          'If ${_lowerStart(qTxt)}, then ${_lowerStart(pTxt)}.';

      String twinsBadge;
      String twinsExplain;
      if (pEval.isTrue && qEval.isTrue) {
        twinsBadge = 'TWINS MATCH ✓ (T ⇔ T = T)';
        twinsExplain =
        '• **Twins Rule:** BOTH **$p = T** and **$q = T** have the **EXACT SAME** truth value! Since both directions hold (`T ⇒ T = T` AND `T ⇒ T = T`), **$p ⇔ $q** is **TRUE (T)**!';
      } else if (!pEval.isTrue && !qEval.isTrue) {
        twinsBadge = 'TWINS MATCH ✓ (F ⇔ F = T!)';
        twinsExplain =
        '• **WATCH OUT (Classic SS1 Surprise!):** BOTH **$p = F** and **$q = F** are **FALSE** — they have the **EXACT SAME** truth value (both twins match)!\n'
            '• Check both arrows: `F ⇒ F = T` AND `F ⇒ F = T`. Because **BOTH** arrows are True, **$p ⇔ $q** is **TRUE (T)**!';
      } else {
        twinsBadge = 'MISMATCH ✗ ($pC ⇔ $qC = F)';
        twinsExplain =
        '• **Mismatch!** **$p = $pC** and **$q = $qC** have **DIFFERENT** truth values!\n'
            '• One of the two arrows breaks its promise (**\$${!fwd ? '$p \\Rightarrow $q = T \\Rightarrow F = F' : '$q \\Rightarrow $p = T \\Rightarrow F = F'}\$**), so the two-way biconditional **$p ⇔ $q** is **FALSE (F)**!';
      }

      final String biconTable = _buildLatexArray(
        [p, q, '$p \\Rightarrow $q', '$q \\Rightarrow $p', '$p \\Leftrightarrow $q'],
        const [
          [true, true, true, true, true],
          [true, false, false, true, false],
          [false, true, true, false, false],
          [false, false, true, true, true],
        ],
      );

      final List<BiconditionalStep> steps = [
        BiconditionalStep(
          title: 'Step 1: Read the Biconditional (\$$p \\Leftrightarrow $q\$) as a Two-Way Street',
          description:
          '• **What does "\$if \\text{ and only if}\$" (**\$\\Leftrightarrow\$**, often written **"iff"**) mean?**\n'
              '• It combines **BOTH** arrows at the same time: **\$$p \\Rightarrow $q\$** **AND** **\$$q \\Rightarrow $p\$**!\n'
              '  1. **Forward (\$$p \\Rightarrow $q\$):** "$dir1Eng"\n'
              '  2. **Backward (\$$q \\Rightarrow $p\$):** "$dir2Eng"',
          mathLinesLaTeX: [
            '$p \\Leftrightarrow $q \\; \\equiv \\; ($p \\Rightarrow $q) \\land ($q \\Rightarrow $p)',
            '$p \\Leftrightarrow $q : \\; \\text{${_esc(iffEnglish)}}',
          ],
        ),
        BiconditionalStep(
          title: 'Step 2: Find the Truth Value of Each Simple Statement',
          description:
          '• **Statement \$$p\$:** "$pTxt." → ${pEval.proof}\n'
              '• **Statement \$$q\$:** "$qTxt." → ${qEval.proof}',
          mathLinesLaTeX: ['$p = \\mathbf{$pC}, \\qquad $q = \\mathbf{$qC}'],
        ),
        BiconditionalStep(
          title: 'Step 3: Check Both Arrows & Apply the "Twins Rule" for \$$p \\Leftrightarrow $q\$',
          description:
          '• **Forward Arrow:** \$$p \\Rightarrow $q = $pC \\Rightarrow $qC = \\mathbf{$fwdC}\$\n'
              '• **Backward Arrow:** \$$q \\Rightarrow $p = $qC \\Rightarrow $pC = \\mathbf{$bwdC}\$\n'
              '• **Combine with AND:** \$($fwdC) \\land ($bwdC) = \\mathbf{$finC}\$!\n'
              '$twinsExplain',
          mathLinesLaTeX: [
            '$p \\Rightarrow $q = $pC \\Rightarrow $qC = $fwdC, \\qquad $q \\Rightarrow $p = $qC \\Rightarrow $pC = $bwdC',
            '$p \\Leftrightarrow $q = $pC \\Leftrightarrow $qC = \\mathbf{$finC} \\; (\\mathbf{\\text{$verdict}})',
          ],
        ),
        BiconditionalStep(
          title: 'Step 4: Reference — Complete Biconditional Truth Table (\$$p \\Leftrightarrow $q\$)',
          description:
          '• Remember the **Twins Shortcut**: **\$$p \\Leftrightarrow $q\$** is **True (T)** on Rows 1 & 4 (**T, T** and **F, F** — same truth values) and **False (F)** on Rows 2 & 3 (**T, F** and **F, T** — different truth values)!',
          mathLinesLaTeX: [biconTable],
        ),
      ];

      return BiconditionalResult(
        mode: 0,
        highlightSuccess: iffVal,
        finalAnswersLaTeX: {
          'Biconditional ($p ⇔ $q)': '\\text{${_esc(iffEnglish)}}',
          'Both Directions':
          '$p \\Rightarrow $q = $fwdC, \\quad $q \\Rightarrow $p = $bwdC',
          'Truth Value': '\\mathbf{\\text{$verdict}}',
        },
        workingsLaTeX: [
          '\\textbf{Biconditional Statement: } $p \\Leftrightarrow $q',
          '\\text{${_esc(iffEnglish)}}',
          '',
          '$p = $pC, \\quad $q = $qC',
          '\\text{Forward: } $p \\Rightarrow $q = $fwdC, \\qquad \\text{Backward: } $q \\Rightarrow $p = $bwdC',
          '\\therefore \\; $p \\Leftrightarrow $q = ($fwdC \\land $bwdC) = \\mathbf{$finC} \\; (\\mathbf{\\text{$verdict}})',
        ],
        steps: steps,
        canvasData: BiconditionalCanvasData(
          mode: 0,
          pSym: p,
          qSym: q,
          pTextPlain: pTxt,
          qTextPlain: qTxt,
          pVal: pEval.isTrue,
          qVal: qEval.isTrue,
          fwdVal: fwd,
          bwdVal: bwd,
          finalVal: iffVal,
          twinsStatusPlain: twinsBadge,
          headerLaTeX: '\\text{Two-Way Biconditional Bridge: } $p \\Leftrightarrow $q',
          subHeaderLaTeX: '$pC \\Leftrightarrow $qC = \\mathbf{\\text{$verdict}}',
          card1Title: 'Statement $p',
          card1LaTeX: '\\mathbf{$pC}',
          card2Title: 'Statement $q',
          card2LaTeX: '\\mathbf{$qC}',
          card3Title: '$p ⇔ $q',
          card3LaTeX: '\\mathbf{$finC}',
          bottomSummaryLaTeX: '\\therefore \\; $p \\Leftrightarrow $q \\text{ is } \\mathbf{\\text{$verdict}}',
        ),
      );
    } catch (e) {
      return BiconditionalResult.error(
        mode: 0,
        message: e is FormatException
            ? e.message
            : 'Please enter both Statement 1 and Statement 2.',
      );
    }
  }

  // ===========================================================================
  // MODE 1: COMPLEX COMPOUND TRUTH TABLE BUILDER (Example 8a, 8b, 8c & Custom!)
  // ===========================================================================
  static BiconditionalResult solveComplexTable(String exprRaw) {
    try {
      final String raw = exprRaw.trim();
      if (raw.isEmpty) {
        throw const FormatException(
          'Please build a compound logic formula using the one-tap keypad (e.g. (P ∨ Q) ⇔ (P ∨ ~Q)).',
        );
      }

      final _BiconNode root = _BiconExprParser.parse(raw);
      final List<String> vars = _BiconExprParser.extractVars(root);
      if (vars.isEmpty || vars.length > 3) {
        throw const FormatException(
          'Please use 1, 2, or 3 statement letters (e.g. P, Q, R) so the truth table stays clean (2, 4, or 8 rows).',
        );
      }

      final List<_BiconNode> derived = [];
      final Set<String> seen = {};
      root.collectSubExpressions(derived, seen);

      final List<String> headersTex = [...vars, ...derived.map((n) => n.latex)];
      final List<String> headersPlain = [...vars, ...derived.map((n) => n.plain)];

      final int n = vars.length;
      final int rowCount = 1 << n;
      final List<List<bool>> matrix = [];
      final List<String> scenarios = [];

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
        matrix.add(rowVals);
        scenarios.add('Row ${r + 1}: ${scParts.join(', ')}');
      }

      // Classify final column: Tautology (all T), Contradiction (all F), or Contingency
      final int trueCount = matrix.where((r) => r.last).length;
      final bool isTaut = trueCount == rowCount;
      final bool isContra = trueCount == 0;
      final String classTag = isTaut
          ? 'TAUTOLOGY'
          : (isContra ? 'CONTRADICTION' : 'CONTINGENCY');
      final String classPretty = isTaut
          ? 'Tautology (Always True — T)'
          : (isContra
          ? 'Contradiction (Always False — F)'
          : 'Contingency ($trueCount T, ${rowCount - trueCount} F)');

      // Auto-discover any column equivalent to the final column (e.g. (P ∨ Q) ⇔ (P ∨ ~Q) ≡ P!)
      final int lastIdx = headersTex.length - 1;
      final List<String> matchesLast = [];
      for (int i = 0; i < lastIdx; i++) {
        bool same = true;
        for (int r = 0; r < rowCount; r++) {
          if (matrix[r][i] != matrix[r][lastIdx]) {
            same = false;
            break;
          }
        }
        if (same) {
          matchesLast.add('${headersTex[lastIdx]} \\equiv ${headersTex[i]}');
        }
      }

      final String latexArr = _buildLatexArray(headersTex, matrix);
      final String finalSeq = matrix.map((r) => r.last ? 'T' : 'F').join(', ');

      // Build zero-skipped-step explanation!
      final List<BiconditionalStep> steps = [
        BiconditionalStep(
          title: 'Step 1: Count Variables (\$n = $n\$) & Calculate Total Rows (\$2^$n = $rowCount\$)',
          description:
          '• **Statement letters:** **\$${vars.join(', \\; ')}\$** → **\$2^$n = $rowCount\$ rows**.\n'
              '• **Logic BODMAS (Column Order):** Always evaluate from the **innermost brackets outward** in precedence order: **Brackets `( )` → Negation `~` → AND `∧` → OR `∨` → Implies `⇒` → Iff `⇔`**.\n'
              '• Our step-by-step columns: **\$${headersTex.join(' \\; \\to \\; ')}\$**.',
          mathLinesLaTeX: [
            '\\text{Rows} = 2^$n = \\mathbf{$rowCount}',
            '\\text{Derived columns: } ${derived.map((d) => d.latex).join(', \\quad ')}',
          ],
        ),
      ];

      int stepNo = 2;
      for (int di = 0; di < derived.length; di++) {
        final node = derived[di];
        final int colIdx = n + di;
        String ruleTip;
        if (node is _BiconNotNode) {
          ruleTip =
          '**Negation Flip Rule (\$\\sim\$):** Flip every single row of **\$${node.child.latex}\$** (**T → F**, **F → T**)!';
        } else if (node is _BiconBinNode && node.op == 'AND') {
          ruleTip =
          '**Strict AND Rule (\$\\land\$):** True (**T**) ONLY when BOTH **\$${node.left.latex}\$** and **\$${node.right.latex}\$** are **T**!';
        } else if (node is _BiconBinNode && node.op == 'OR') {
          ruleTip =
          '**Friendly Inclusive OR Rule (\$\\lor\$):** True (**T**) whenever AT LEAST ONE of **\$${node.left.latex}\$** or **\$${node.right.latex}\$** is **T** (False ONLY when both are F)!';
        } else if (node is _BiconBinNode && node.op == 'IMP') {
          ruleTip =
          '**Broken Promise Rule (\$\\Rightarrow\$):** **FALSE (F)** ONLY when **\$${node.left.latex} = T\$** AND **\$${node.right.latex} = F\$**! *(Remember: `F ⇒ F = T` and `F ⇒ T = T`!)*';
        } else {
          final b = node as _BiconBinNode;
          ruleTip =
          '**Twins Rule (\$\\Leftrightarrow\$):** **TRUE (T)** whenever **\$${b.left.latex}\$** and **\$${b.right.latex}\$** have the **SAME** truth value (**T ⇔ T = T** and **F ⇔ F = T**); **FALSE (F)** when they disagree!';
        }

        final List<String> rowWalk = [];
        for (int r = 0; r < rowCount; r++) {
          final String resC = matrix[r][colIdx] ? 'T' : 'F';
          rowWalk.add(
            '\\text{${scenarios[r]}} \\implies ${node.latex} = \\mathbf{$resC}',
          );
        }

        steps.add(
          BiconditionalStep(
            title: 'Step $stepNo: Fill Column \$${node.latex}\$ Row-by-Row',
            description: '• $ruleTip',
            mathLinesLaTeX: rowWalk,
          ),
        );
        stepNo++;
      }

      steps.add(
        BiconditionalStep(
          title: 'Step $stepNo: Complete Truth Table & Final Classification',
          description:
          '• The last column (**\$${root.latex}\$**) determines the truth value of the entire compound statement: **[$finalSeq]**!\n'
              '• **Classification:** **$classPretty**.'
              '${matchesLast.isNotEmpty ? '\n• **Bonus Equivalence Spotted!** Notice the final column matches an earlier column identically on every row: **\$${matchesLast.join(', \\; ')}\$** ✓!' : ''}',
          mathLinesLaTeX: [
            latexArr,
            if (matchesLast.isNotEmpty)
              '\\text{Equivalence Discovered: } \\mathbf{${matchesLast.first}} \\; \\checkmark',
          ],
        ),
      );

      final Map<String, String> finalAnswers = {
        'Compound Formula': '\\mathbf{${root.latex}}',
        'Final Column (${root.plain})': '\\mathbf{[$finalSeq]}',
        'Classification': '\\text{$classPretty}',
        if (matchesLast.isNotEmpty)
          'Logical Equivalence': '\\mathbf{${matchesLast.first}}',
      };

      return BiconditionalResult(
        mode: 1,
        highlightSuccess: !isContra,
        finalAnswersLaTeX: finalAnswers,
        workingsLaTeX: [
          '\\textbf{Complete Truth Table for } ${root.latex}',
          '',
          latexArr,
          '',
          '\\textbf{Final Column: } \\mathbf{[$finalSeq]} \\quad (\\text{$classPretty})',
          if (matchesLast.isNotEmpty)
            '\\textbf{Bonus Equivalence: } \\mathbf{${matchesLast.first}}',
        ],
        steps: steps,
        canvasData: BiconditionalCanvasData(
          mode: 1,
          colHeadersLaTeX: headersTex,
          colHeadersPlain: headersPlain,
          rows: matrix,
          rowScenarios: scenarios,
          classificationTag: classTag,
          headerLaTeX: '\\text{Complex Truth Table: } ${root.latex}',
          subHeaderLaTeX: matchesLast.isNotEmpty
              ? '\\text{Equivalence Discovered: } \\mathbf{${matchesLast.first}}'
              : '\\text{Classification: } \\mathbf{\\text{$classPretty}}',
          card1Title: 'Rows (2ⁿ)',
          card1LaTeX: '\\mathbf{$rowCount}',
          card2Title: 'Columns',
          card2LaTeX: '${headersTex.length}',
          card3Title: 'Verdict',
          card3LaTeX: '\\mathbf{\\text{$classTag}}',
          bottomSummaryLaTeX: matchesLast.isNotEmpty
              ? '\\therefore \\; ${root.latex} = \\mathbf{[$finalSeq]} \\quad (\\mathbf{${matchesLast.first}})'
              : '\\therefore \\; ${root.latex} = \\mathbf{[$finalSeq]}',
        ),
      );
    } catch (e) {
      return BiconditionalResult.error(
        mode: 1,
        message: e is FormatException
            ? e.message
            : 'Please check your logic formula brackets and operators and try again.',
      );
    }
  }
}