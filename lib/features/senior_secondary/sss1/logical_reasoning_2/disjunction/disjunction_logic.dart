import 'disjunction_models.dart';

/// AST Node for the recursive-descent propositional logic parser supporting ~, ∧, ∨, ( ).
abstract class _DisjNode {
  String get plain;
  String get latex;
  bool eval(Map<String, bool> env);
  void collectSubExpressions(List<_DisjNode> out, Set<String> seen);
}

class _DisjVarNode extends _DisjNode {
  final String name;
  _DisjVarNode(this.name);

  @override
  String get plain => name;
  @override
  String get latex => name;
  @override
  bool eval(Map<String, bool> env) => env[name] ?? false;
  @override
  void collectSubExpressions(List<_DisjNode> out, Set<String> seen) {}
}

class _DisjNotNode extends _DisjNode {
  final _DisjNode child;
  _DisjNotNode(this.child);

  bool get _needsParens => child is _DisjBinNode;

  @override
  String get plain => _needsParens ? '~(${child.plain})' : '~${child.plain}';
  @override
  String get latex =>
      _needsParens ? '\\sim(${child.latex})' : '\\sim ${child.latex}';
  @override
  bool eval(Map<String, bool> env) => !child.eval(env);

  @override
  void collectSubExpressions(List<_DisjNode> out, Set<String> seen) {
    child.collectSubExpressions(out, seen);
    if (seen.add(plain)) out.add(this);
  }
}

class _DisjBinNode extends _DisjNode {
  final String op; // 'AND' or 'OR'
  final _DisjNode left;
  final _DisjNode right;
  _DisjBinNode(this.op, this.left, this.right);

  String _wrapPlain(_DisjNode n) => n is _DisjBinNode ? '(${n.plain})' : n.plain;
  String _wrapLatex(_DisjNode n) => n is _DisjBinNode ? '(${n.latex})' : n.latex;

  @override
  String get plain {
    final String sym = op == 'AND' ? '∧' : '∨';
    return '${_wrapPlain(left)} $sym ${_wrapPlain(right)}';
  }

  @override
  String get latex {
    final String sym = op == 'AND' ? '\\land' : '\\lor';
    return '${_wrapLatex(left)} $sym ${_wrapLatex(right)}';
  }

  @override
  bool eval(Map<String, bool> env) {
    final bool l = left.eval(env);
    final bool r = right.eval(env);
    return op == 'AND' ? (l && r) : (l || r);
  }

  @override
  void collectSubExpressions(List<_DisjNode> out, Set<String> seen) {
    left.collectSubExpressions(out, seen);
    right.collectSubExpressions(out, seen);
    if (seen.add(plain)) out.add(this);
  }
}

/// Private recursive-descent logic parser (clean class methods — zero forward-reference errors!).
/// Precedence: ( ) > ~ > ∧ > ∨
class _DisjExprParser {
  final List<String> tokens;
  int pos = 0;

  _DisjExprParser._(this.tokens);

  static _DisjNode parse(String raw) {
    final String norm = raw
        .trim()
        .replaceAll('[', '(')
        .replaceAll(']', ')')
        .replaceAll('¬', '~')
        .replaceAll('-', '~')
        .replaceAll('−', '~')
        .replaceAll('!', '~')
        .replaceAll('&', '∧')
        .replaceAll('^', '∧')
        .replaceAll('|', '∨')
        .replaceAll('v', '∨')
        .replaceAll(RegExp(r'\bNOT\b', caseSensitive: false), '~')
        .replaceAll(RegExp(r'\bAND\b', caseSensitive: false), '∧')
        .replaceAll(RegExp(r'\bOR\b', caseSensitive: false), '∨');

    final List<String> toks = [];
    for (int i = 0; i < norm.length; i++) {
      final String ch = norm[i];
      if (ch.trim().isEmpty) continue;
      if ('()~∧∨'.contains(ch)) {
        toks.add(ch);
      } else if (RegExp(r'[A-Za-z]').hasMatch(ch)) {
        toks.add(ch.toUpperCase());
      } else {
        throw FormatException(
          'Unrecognised symbol "$ch" in logic formula. Use letters (P, Q, R, A, B, C) and ~, ∧, ∨, ( ).',
        );
      }
    }

    if (toks.isEmpty) {
      throw const FormatException('Please enter a logical formula using the keypad.');
    }

    final parser = _DisjExprParser._(toks);
    final _DisjNode root = parser._parseOr();
    if (parser.pos != toks.length) {
      throw const FormatException(
        'Unexpected symbol or unmatched bracket in your formula. Please check your parentheses!',
      );
    }
    return root;
  }

  _DisjNode _parseOr() {
    _DisjNode node = _parseAnd();
    while (pos < tokens.length && tokens[pos] == '∨') {
      pos++;
      node = _DisjBinNode('OR', node, _parseAnd());
    }
    return node;
  }

  _DisjNode _parseAnd() {
    _DisjNode node = _parseUnary();
    while (pos < tokens.length && tokens[pos] == '∧') {
      pos++;
      node = _DisjBinNode('AND', node, _parseUnary());
    }
    return node;
  }

  _DisjNode _parseUnary() {
    if (pos < tokens.length && tokens[pos] == '~') {
      pos++;
      return _DisjNotNode(_parseUnary());
    }
    return _parsePrimary();
  }

  _DisjNode _parsePrimary() {
    if (pos >= tokens.length) {
      throw const FormatException('Incomplete logic expression — missing a letter after an operator.');
    }
    final String tok = tokens[pos];
    if (tok == '(') {
      pos++;
      final _DisjNode inner = _parseOr();
      if (pos >= tokens.length || tokens[pos] != ')') {
        throw const FormatException('Missing closing bracket ")" in your formula.');
      }
      pos++;
      return inner;
    }
    if (RegExp(r'^[A-Z]$').hasMatch(tok)) {
      pos++;
      return _DisjVarNode(tok);
    }
    throw FormatException('Unexpected "$tok" where a statement letter (like P, Q, A, B) was expected.');
  }

  static List<String> extractVars(_DisjNode node) {
    final List<String> vars = [];
    void walk(_DisjNode n) {
      if (n is _DisjVarNode) {
        if (!vars.contains(n.name)) vars.add(n.name);
      } else if (n is _DisjNotNode) {
        walk(n.child);
      } else if (n is _DisjBinNode) {
        walk(n.left);
        walk(n.right);
      }
    }
    walk(node);
    vars.sort();
    return vars;
  }
}

class DisjunctionLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<DisjunctionPreset> examPresets = [
    // Mode 0: Inclusive vs Exclusive
    DisjunctionPreset(
      chipLabel: "Inclusive OR: It is cold OR it is raining",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "It is cold",
      qText: "It is raining",
      disjKind: "inclusive",
    ),
    DisjunctionPreset(
      chipLabel: "Exclusive OR: Jide goes to Abuja OR London (Not Both!)",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "Jide will go to Abuja",
      qText: "Jide will go to London",
      disjKind: "exclusive",
    ),
    DisjunctionPreset(
      chipLabel: "Compare Inclusive vs Exclusive Side-by-Side (Pastor Preaches/Prays)",
      mode: 0,
      pSym: "P",
      qSym: "Q",
      pText: "Pastor preaches",
      qText: "Pastor prays",
      disjKind: "compare",
    ),

    // Mode 1: English ↔ Symbol Translation (Ex 10.2 #1, #2, #7, #8, #9, #10)
    DisjunctionPreset(
      chipLabel: "Translate (~P ∨ Q): The leader is not humane OR is weak",
      mode: 1,
      pSym: "P",
      qSym: "Q",
      pText: "The leader is humane",
      qText: "The leader is weak",
      patternKey: "notP_or_Q",
    ),
    DisjunctionPreset(
      chipLabel: "WAEC Trap (Neither... Nor): Neither careless driving is dangerous nor...",
      mode: 1,
      pSym: "X",
      qSym: "Y",
      pText: "Careless driving is dangerous",
      qText: "Careful driving is rewarding",
      patternKey: "neither_nor",
    ),
    DisjunctionPreset(
      chipLabel: "Either ... Or: Either the cost of living is high or standard is low",
      mode: 1,
      pSym: "X",
      qSym: "Y",
      pText: "The cost of living is high",
      qText: "The standard of living is low",
      patternKey: "either_or",
    ),
    DisjunctionPreset(
      chipLabel: "Translate (P ∨ ~Q): He is handsome OR he is not brilliant",
      mode: 1,
      pSym: "P",
      qSym: "Q",
      pText: "He is handsome",
      qText: "He is brilliant",
      patternKey: "P_or_notQ",
    ),
    DisjunctionPreset(
      chipLabel: "Translate (~d ∨ l): It is not dark OR the light is on",
      mode: 1,
      pSym: "d",
      qSym: "l",
      pText: "It is dark",
      qText: "The light is on",
      patternKey: "notP_or_Q",
    ),

    // Mode 2: 2-Var & 3-Var Truth Tables & Law Proofs (Ex 10.2 #3, #5, #6)
    DisjunctionPreset(
      chipLabel: "2-Var Table: ~P ∨ ~Q (4 Rows)",
      mode: 2,
      exprLhs: "~P ∨ ~Q",
    ),
    DisjunctionPreset(
      chipLabel: "3-Var Table (8 Rows!): (P ∧ Q) ∨ (R ∧ P)",
      mode: 2,
      exprLhs: "(P ∧ Q) ∨ (R ∧ P)",
    ),
    DisjunctionPreset(
      chipLabel: "Prove Law: A ∨ B ≡ ~(~A ∧ ~B) (4 Rows)",
      mode: 2,
      exprLhs: "A ∨ B",
      exprRhs: "~(~A ∧ ~B)",
    ),
    DisjunctionPreset(
      chipLabel: "Prove De Morgan's Law: ~(A ∨ B) ≡ ~A ∧ ~B",
      mode: 2,
      exprLhs: "~(A ∨ B)",
      exprRhs: "~A ∧ ~B",
    ),
    DisjunctionPreset(
      chipLabel: "Prove Associative OR (8 Rows!): (A ∨ B) ∨ C ≡ A ∨ (B ∨ C)",
      mode: 2,
      exprLhs: "(A ∨ B) ∨ C",
      exprRhs: "A ∨ (B ∨ C)",
    ),
    DisjunctionPreset(
      chipLabel: "Prove Associative AND (8 Rows!): (A ∧ B) ∧ C ≡ A ∧ (B ∧ C)",
      mode: 2,
      exprLhs: "(A ∧ B) ∧ C",
      exprRhs: "A ∧ (B ∧ C)",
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

  /// Simple clean English negator for translator mode.
  static String _negateClause(String raw) {
    final String core = raw.trim().replaceAll(RegExp(r'[.?!]+$'), '').trim();
    if (core.isEmpty) return 'it is not the case';
    final Match? auxNot = RegExp(
      r'\b(is|are|was|were|can|will|has|have)\s+not\b',
      caseSensitive: false,
    ).firstMatch(core);
    if (auxNot != null) {
      return core.replaceFirst(auxNot.group(0)!, auxNot.group(1)!);
    }
    final Match? aux = RegExp(
      r'\b(is|are|was|were|can|will)\b',
      caseSensitive: false,
    ).firstMatch(core);
    if (aux != null) {
      return core.replaceFirst(
        RegExp('\\b${aux.group(1)!}\\b', caseSensitive: false),
        '${aux.group(1)!} not',
      );
    }
    if (RegExp(r'\bhas\b', caseSensitive: false).hasMatch(core)) {
      return core.replaceFirst(
        RegExp(r'\bhas\b', caseSensitive: false),
        'does not have',
      );
    }
    return 'it is not true that ${core[0].toLowerCase()}${core.substring(1)}';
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
        t.startsWith('Jide') ||
        t.startsWith('Kunle') ||
        t.startsWith('Abuja') ||
        t.startsWith('London')) {
      return t;
    }
    return '${t[0].toLowerCase()}${t.substring(1)}';
  }

  // ===========================================================================
  // MODE 0: INCLUSIVE vs. EXCLUSIVE DISJUNCTION COMPARATOR (Tables 10.3 & 10.4)
  // ===========================================================================
  static DisjunctionResult solveInclusiveVsExclusive({
    required String pSymRaw,
    required String qSymRaw,
    required String pTextRaw,
    required String qTextRaw,
    required String disjKind, // 'inclusive', 'exclusive', 'compare'
  }) {
    try {
      final String p = pSymRaw.trim().isEmpty ? 'P' : pSymRaw.trim()[0];
      final String q = qSymRaw.trim().isEmpty ? 'Q' : qSymRaw.trim()[0];
      final String pTxt =
      pTextRaw.trim().isEmpty ? 'Statement $p' : pTextRaw.trim().replaceAll(RegExp(r'\.$'), '');
      final String qTxt =
      qTextRaw.trim().isEmpty ? 'Statement $q' : qTextRaw.trim().replaceAll(RegExp(r'\.$'), '');

      const List<({bool p, bool q})> inputs = [
        (p: true, q: true),
        (p: true, q: false),
        (p: false, q: true),
        (p: false, q: false),
      ];

      final List<String> scenarios = [
        'Row 1 (BOTH True!): $p = T, $q = T',
        'Row 2 (Only $p True): $p = T, $q = F',
        'Row 3 (Only $q True): $p = F, $q = T',
        'Row 4 (BOTH False): $p = F, $q = F',
      ];

      late List<String> headersTex;
      late List<String> headersPlain;
      late List<List<bool>> rows;
      late String modeTitle;
      late String row1Note;

      if (disjKind == 'inclusive') {
        modeTitle = 'Inclusive Disjunction (P or Q or BOTH)';
        headersTex = [p, q, '$p \\lor $q \\; (\\text{Incl.})'];
        headersPlain = [p, q, '$p ∨ $q (Incl.)'];
        rows = inputs.map((r) => [r.p, r.q, r.p || r.q]).toList();
        row1Note =
        '• **Inclusive OR Rule (Standard in SS1 Maths!):** "$pTxt **OR** $qTxt (**or BOTH**)".\n'
            '• **Row 1 (T, T) = TRUE (T)!** It is completely possible for both to happen at the same time.\n'
            '• Inclusive **\$$p \\lor $q\$** is **FALSE (F)** ONLY on **Row 4** when **BOTH** \$$p\$ and \$$q\$ are False!';
      } else if (disjKind == 'exclusive') {
        modeTitle = 'Exclusive Disjunction (P or Q, NOT BOTH!)';
        headersTex = [p, q, '$p \\underline{\\lor} $q \\; (\\text{Excl.})'];
        headersPlain = [p, q, '$p ⊻ $q (Excl.)'];
        rows = inputs.map((r) => [r.p, r.q, r.p != r.q]).toList();
        row1Note =
        '• **Exclusive OR Rule:** "$pTxt **OR** $qTxt, **but NOT BOTH** at the same time!"\n'
            '• **Watch Row 1 (T, T) = FALSE (F)!** Because both cannot happen simultaneously, Row 1 flips to **False (F)**!\n'
            '• Exclusive OR is **TRUE (T)** ONLY on Rows 2 & 3 (when **exactly ONE** of them is True)!';
      } else {
        modeTitle = 'Side-by-Side: Inclusive OR vs. Exclusive OR';
        headersTex = [
          p,
          q,
          '$p \\lor $q \\; (\\text{Incl.})',
          '$p \\underline{\\lor} $q \\; (\\text{Excl.})',
        ];
        headersPlain = [p, q, '$p ∨ $q (Incl.)', '$p ⊻ $q (Excl.)'];
        rows = inputs
            .map((r) => [r.p, r.q, r.p || r.q, r.p != r.q])
            .toList();
        row1Note =
        '• **Spot the ONLY Difference (Glowing Amber Row 1!):** Look down both columns — Rows 2, 3, and 4 are **100% IDENTICAL** (`T, T, F`)!\n'
            '• ONLY **Row 1 (T, T)** disagrees:\n'
            '  1. **Inclusive OR** allows BOTH to happen → **T**\n'
            '  2. **Exclusive OR** forbids BOTH at once → **F**!\n'
            '• **Exam Rule:** Unless a question specifically says *"exclusive"* (or the two events are physically impossible together), mathematical logic ALWAYS uses **Inclusive OR** (**\$$p \\lor $q\$**)!';
      }

      final String latexArr = _buildLatexArray(headersTex, rows);
      final String combinedSentence = '$pTxt or ${_lowerStart(qTxt)}.';

      final List<DisjunctionStep> steps = [
        DisjunctionStep(
          title: 'Step 1: Label Both Substatements & Ask the "Both at Once?" Test',
          description:
          '• **Statement \$$p\$:** "$pTxt."\n'
              '• **Statement \$$q\$:** "$qTxt."\n'
              '• **Key Question:** *"In real life, can BOTH \$$p\$ and \$$q\$ be true at the exact same moment?"*\n'
              '  • If **YES** (e.g. cold AND raining) → **Inclusive Disjunction**.\n'
              '  • If **NO** (e.g. going to Abuja AND London at the same moment) → **Exclusive Disjunction**.',
          mathLinesLaTeX: [
            '$p : \\; \\text{${_esc(pTxt)}}',
            '$q : \\; \\text{${_esc(qTxt)}}',
            '$p \\lor $q : \\; \\text{${_esc(combinedSentence)}}',
          ],
        ),
        DisjunctionStep(
          title: 'Step 2: Apply the Disjunction Rule (Watch Row 1!)',
          description: row1Note,
          mathLinesLaTeX: [
            '\\text{Row 1 } (T, T): \\; \\text{Inclusive} = \\mathbf{T}, \\quad \\text{Exclusive} = \\mathbf{F}',
            '\\text{Rows 2 \\& 3 } (T, F \\text{ or } F, T): \\; \\text{Both} = \\mathbf{T}',
            '\\text{Row 4 } (F, F): \\; \\text{Both} = \\mathbf{F}',
          ],
        ),
        DisjunctionStep(
          title: 'Step 3: Complete Disjunction Truth Table',
          description:
          '• Compare every row in the finished table below!',
          mathLinesLaTeX: [latexArr],
        ),
      ];

      return DisjunctionResult(
        mode: 0,
        highlightSuccess: true,
        finalAnswersLaTeX: {
          'Disjunction Sentence': '\\text{${_esc(combinedSentence)}}',
          'Inclusive OR ($p ∨ $q)': '\\mathbf{[T, T, T, F]}',
          'Exclusive OR ($p ⊻ $q)': '\\mathbf{[F, T, T, F]}',
        },
        workingsLaTeX: [
          '\\textbf{$modeTitle}',
          '$p : \\; \\text{${_esc(pTxt)}}, \\quad $q : \\; \\text{${_esc(qTxt)}}',
          '',
          latexArr,
        ],
        steps: steps,
        canvasData: DisjunctionCanvasData(
          mode: 0,
          colHeadersLaTeX: headersTex,
          colHeadersPlain: headersPlain,
          rows: rows,
          rowScenarios: scenarios,
          highlightRowIdx: 0, // Highlight Row 1 (T, T)
          headerLaTeX: '\\text{$modeTitle}',
          subHeaderLaTeX:
          '\\text{Row 1 (T, T) is the ONLY row where Inclusive (T) and Exclusive (F) differ!}',
          card1Title: 'Inclusive OR',
          card1LaTeX: '\\mathbf{[T, T, T, F]}',
          card2Title: 'Exclusive OR',
          card2LaTeX: '\\mathbf{[F, T, T, F]}',
          card3Title: 'Exam Default',
          card3LaTeX: '\\text{Inclusive (}\\lor\\text{)}',
          bottomSummaryLaTeX:
          '\\text{Inclusive: False ONLY at (F, F)} \\quad | \\quad \\text{Exclusive: False at (T, T) and (F, F)}',
        ),
      );
    } catch (e) {
      return DisjunctionResult.error(
        mode: 0,
        message: e is FormatException
            ? e.message
            : 'Please check your statements and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 1: ENGLISH ↔ SYMBOL TRANSLATOR (Ex 10.2 #1, #2, #4, #7–#10)
  // ===========================================================================
  static DisjunctionResult solveTranslator({
    required String pSymRaw,
    required String qSymRaw,
    required String pTextRaw,
    required String qTextRaw,
    required String patternKey,
  }) {
    try {
      final String p = pSymRaw.trim().isEmpty ? 'P' : pSymRaw.trim()[0];
      final String q = qSymRaw.trim().isEmpty ? 'Q' : qSymRaw.trim()[0];
      final String pTxt = pTextRaw.trim().isEmpty
          ? 'Statement $p'
          : pTextRaw.trim().replaceAll(RegExp(r'\.$'), '');
      final String qTxt = qTextRaw.trim().isEmpty
          ? 'Statement $q'
          : qTextRaw.trim().replaceAll(RegExp(r'\.$'), '');

      final String notPTxt = _negateClause(pTxt);
      final String notQTxt = _negateClause(qTxt);

      late String symLaTeX;
      late String symPlain;
      late String patternTitle;
      late String englishSentence;
      late String step2Explain;
      String trapNote = '';

      switch (patternKey) {
        case 'notP_or_Q':
          symLaTeX = '\\sim $p \\lor $q';
          symPlain = '~$p ∨ $q';
          patternTitle = 'Negated First OR Second';
          englishSentence = '${_capFirst(notPTxt)} or ${_lowerStart(qTxt)}.';
          step2Explain =
          '• Negate **\$$p\$** first (giving **\$\\sim $p\$**: *"$notPTxt"*), keep **\$$q\$** positive (*"$qTxt"*), and join them with **OR (\$\\lor\$)**!';
          break;
        case 'P_or_notQ':
          symLaTeX = '$p \\lor \\sim $q';
          symPlain = '$p ∨ ~$q';
          patternTitle = 'First OR Negated Second';
          englishSentence = '${_capFirst(pTxt)} or ${_lowerStart(notQTxt)}.';
          step2Explain =
          '• Keep **\$$p\$** positive (*"$pTxt"*), negate **\$$q\$** (giving **\$\\sim $q\$**: *"$notQTxt"*), and join them with **OR (\$\\lor\$)**!';
          break;
        case 'notP_or_notQ':
          symLaTeX = '\\sim $p \\lor \\sim $q';
          symPlain = '~$p ∨ ~$q';
          patternTitle = 'Negated First OR Negated Second';
          englishSentence = '${_capFirst(notPTxt)} or ${_lowerStart(notQTxt)}.';
          step2Explain =
          '• Negate **BOTH** simple statements first (**\$\\sim $p\$** and **\$\\sim $q\$**), then join them with **OR (\$\\lor\$)**!';
          break;
        case 'either_or':
          symLaTeX = '$p \\lor $q';
          symPlain = '$p ∨ $q';
          patternTitle = 'Either P or Q (Disjunction)';
          englishSentence = 'Either ${_lowerStart(pTxt)} or ${_lowerStart(qTxt)}.';
          step2Explain =
          '• Adding **"Either ..."** at the front is simply clear English phrasing for **Disjunction (\$\\lor\$)** → **\$$p \\lor $q\$**!';
          break;
        case 'neither_nor':
          symLaTeX = '\\sim $p \\land \\sim $q';
          symPlain = '~$p ∧ ~$q';
          patternTitle = 'Neither P nor Q (WAEC Trap!)';
          englishSentence = 'Neither ${_lowerStart(pTxt)} nor ${_lowerStart(qTxt)}.';
          trapNote = 'WAEC Trap: Neither...nor = ~P ∧ ~Q (AND, NOT OR!)';
          step2Explain =
          '• **WATCH OUT (Top WAEC Exam Trap!):** Students often pick \$\\sim $p \\lor \\sim $q\$ because "nor" sounds like "or". **WRONG!**\n'
              '• Think carefully: *"Neither $p nor $q"* means **"$p is FALSE"** **AND** **"$q is FALSE"** at the exact same time!\n'
              '• Therefore **"Neither $p nor $q"** is ALWAYS **\$\\sim $p \\land \\sim $q\$** (which by De Morgan\'s Law also equals **\$\\sim($p \\lor $q)\$**)!';
          break;
        default: // 'or'
          symLaTeX = '$p \\lor $q';
          symPlain = '$p ∨ $q';
          patternTitle = 'Standard Disjunction (P or Q)';
          englishSentence = '${_capFirst(pTxt)} or ${_lowerStart(qTxt)}.';
          step2Explain =
          '• Join **\$$p\$** and **\$$q\$** directly using the word **"or"** (**\$\\lor\$**) → **\$$p \\lor $q\$**!';
          break;
      }

      final List<DisjunctionStep> steps = [
        DisjunctionStep(
          title: 'Step 1: Write Down Both Simple Statements & Their Negations',
          description:
          '• Always write out positive AND negated forms first so translating becomes effortless:\n'
              '  • **\$$p\$:** "$pTxt"  →  **\$\\sim $p\$:** "$notPTxt"\n'
              '  • **\$$q\$:** "$qTxt"  →  **\$\\sim $q\$:** "$notQTxt"',
          mathLinesLaTeX: [
            '$p : \\; \\text{${_esc(pTxt)}}, \\qquad \\sim $p : \\; \\text{${_esc(notPTxt)}}',
            '$q : \\; \\text{${_esc(qTxt)}}, \\qquad \\sim $q : \\; \\text{${_esc(notQTxt)}}',
          ],
        ),
        DisjunctionStep(
          title: 'Step 2: Match the Pattern ($patternTitle)',
          description: step2Explain,
          mathLinesLaTeX: [
            '\\text{Symbolic Form: } \\mathbf{$symLaTeX}',
            if (patternKey == 'neither_nor')
              '\\text{Equivalent De Morgan Form: } \\mathbf{\\sim($p \\lor $q)}',
          ],
        ),
        DisjunctionStep(
          title: 'Step 3: Read the Final Translation Both Ways (Symbols ↔ English)',
          description:
          '• **Symbolic Form:** **\$$symLaTeX\$**\n'
              '• **Natural English:** **"$englishSentence"**',
          mathLinesLaTeX: [
            '\\therefore \\; \\mathbf{$symLaTeX} \\; \\Longleftrightarrow \\; \\text{${_esc(englishSentence)}}',
          ],
        ),
      ];

      return DisjunctionResult(
        mode: 1,
        highlightSuccess: true,
        finalAnswersLaTeX: {
          'Symbolic Form': '\\mathbf{$symLaTeX}',
          if (patternKey == 'neither_nor')
            'Equivalent Form': '\\mathbf{\\sim($p \\lor $q)}',
          'English Sentence': '\\text{${_esc(englishSentence)}}',
        },
        workingsLaTeX: [
          '$p : \\; \\text{${_esc(pTxt)}}',
          '$q : \\; \\text{${_esc(qTxt)}}',
          '',
          '\\text{Pattern: ${_esc(patternTitle)}}',
          '\\therefore \\; \\mathbf{$symLaTeX} : \\; \\text{${_esc(englishSentence)}}',
        ],
        steps: steps,
        canvasData: DisjunctionCanvasData(
          mode: 1,
          pSym: p,
          qSym: q,
          pTextPlain: pTxt,
          qTextPlain: qTxt,
          patternNamePlain: patternTitle,
          translatedEnglishPlain: englishSentence,
          symbolicPlain: symPlain,
          trapNotePlain: trapNote,
          headerLaTeX: '\\text{English } \\leftrightarrow \\text{ Symbol Translator: } \\mathbf{$symLaTeX}',
          subHeaderLaTeX: '\\text{${_esc(englishSentence)}}',
          card1Title: 'Pattern',
          card1LaTeX: '\\text{${_esc(patternTitle.split('(').first.trim())}}',
          card2Title: 'Symbol',
          card2LaTeX: '\\mathbf{$symLaTeX}',
          card3Title: 'Connective',
          card3LaTeX: patternKey == 'neither_nor' ? '\\land \\; (\\text{AND!})' : '\\lor \\; (\\text{OR})',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$symLaTeX} \\; \\equiv \\; \\text{${_esc(englishSentence)}}',
        ),
      );
    } catch (e) {
      return DisjunctionResult.error(
        mode: 1,
        message: e is FormatException
            ? e.message
            : 'Please check your statements and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 2: 2-VAR (4-ROW) & 3-VAR (8-ROW) TRUTH TABLE & LAW PROVER (Ex 10.2 #3, #5, #6)
  // ===========================================================================
  static DisjunctionResult solveTableOrProof({
    required String lhsRaw,
    String rhsRaw = '',
  }) {
    try {
      final String lhsStr = lhsRaw.trim();
      final String rhsStr = rhsRaw.trim();
      if (lhsStr.isEmpty) {
        throw const FormatException(
          'Please build a disjunction/conjunction formula using the keypad (e.g. (P ∧ Q) ∨ (R ∧ P)).',
        );
      }

      final _DisjNode lhsNode = _DisjExprParser.parse(lhsStr);
      final bool isProof = rhsStr.isNotEmpty;
      final _DisjNode? rhsNode = isProof ? _DisjExprParser.parse(rhsStr) : null;

      // Collect unique base variables sorted alphabetically
      final List<String> vars = _DisjExprParser.extractVars(lhsNode);
      if (rhsNode != null) {
        for (final v in _DisjExprParser.extractVars(rhsNode)) {
          if (!vars.contains(v)) vars.add(v);
        }
        vars.sort();
      }
      if (vars.isEmpty || vars.length > 3) {
        throw const FormatException(
          'Please use 1, 2, or 3 statement letters (e.g. P, Q, R or A, B, C) so the truth table fits neatly (2, 4, or 8 rows).',
        );
      }

      // Collect all intermediate sub-expressions in bottom-up dependency order!
      final List<_DisjNode> derivedNodes = [];
      final Set<String> seen = {};
      lhsNode.collectSubExpressions(derivedNodes, seen);
      if (rhsNode != null) {
        rhsNode.collectSubExpressions(derivedNodes, seen);
      }

      // Build complete column list
      final List<String> headersTex = [...vars, ...derivedNodes.map((n) => n.latex)];
      final List<String> headersPlain = [...vars, ...derivedNodes.map((n) => n.plain)];

      final int n = vars.length;
      final int rowCount = 1 << n; // 2, 4, or 8 rows!

      final List<List<bool>> matrix = [];
      final List<String> scenarios = [];
      for (int r = 0; r < rowCount; r++) {
        final Map<String, bool> env = {};
        final List<bool> rowVals = [];
        final List<String> scParts = [];
        for (int vi = 0; vi < n; vi++) {
          // Standard textbook ordering: highest bit flips slowest (T first, then F)
          final int bit = (rowCount - 1 - r) >> (n - 1 - vi);
          final bool val = (bit & 1) == 1;
          env[vars[vi]] = val;
          rowVals.add(val);
          scParts.add('${vars[vi]}=${val ? 'T' : 'F'}');
        }
        for (final node in derivedNodes) {
          rowVals.add(node.eval(env));
        }
        matrix.add(rowVals);
        scenarios.add('Row ${r + 1}: ${scParts.join(', ')}');
      }

      // Check equivalence if Proof Mode
      int lhsColIdx = headersPlain.indexOf(lhsNode.plain);
      int rhsColIdx = rhsNode != null ? headersPlain.indexOf(rhsNode.plain) : -1;
      bool proofPassed = false;
      int firstMismatchRow = -1;
      if (isProof && lhsColIdx >= 0 && rhsColIdx >= 0) {
        proofPassed = true;
        for (int r = 0; r < rowCount; r++) {
          if (matrix[r][lhsColIdx] != matrix[r][rhsColIdx]) {
            proofPassed = false;
            firstMismatchRow = r;
            break;
          }
        }
      }

      final String latexTable = _buildLatexArray(headersTex, matrix);

      // -----------------------------------------------------------------------
      // BUILD ZERO-SKIPPED-STEP EXPLANATION
      // -----------------------------------------------------------------------
      final List<DisjunctionStep> steps = [];
      final String baseFillGuide = n == 1
          ? 'Write **T, F** under **\$${vars[0]}\$**.'
          : (n == 2
          ? 'Fill **\$${vars[0]}\$** with **T, T, F, F** (2 T\'s, 2 F\'s) and **\$${vars[1]}\$** with **T, F, T, F**.'
          : 'Fill **\$${vars[0]}\$** with **4 T\'s, 4 F\'s**, **\$${vars[1]}\$** with **T, T, F, F, T, T, F, F**, and **\$${vars[2]}\$** alternating **T, F, T, F, T, F, T, F**!');

      steps.add(
        DisjunctionStep(
          title: 'Step 1: Count Variables (\$n = $n\$) & Calculate Total Rows (\$2^$n = $rowCount\$)',
          description:
          '• **Variables spotted:** **\$${vars.join(', \\; ')}\$** ($n statement${n == 1 ? '' : 's'}).\n'
              '• **Row Count Formula:** \$2^$n = $rowCount\$ rows!\n'
              '• **Foolproof Fill Pattern:** $baseFillGuide',
          mathLinesLaTeX: [
            '\\text{Variables: } ${vars.join(', \\; ')} \\implies \\text{Rows} = 2^$n = \\mathbf{$rowCount}',
          ],
        ),
      );

      steps.add(
        DisjunctionStep(
          title: 'Step 2: Plan the Intermediate Columns Using Logic BODMAS',
          description:
          '• Always work from the **inside brackets outward** following Logic Operator Precedence: **Brackets `( )` → Negation `~` → Conjunction `∧` → Disjunction `∨`**.\n'
              '• Our step-by-step columns will be: **\$${headersTex.join(' \\; \\to \\; ')}\$**.',
          mathLinesLaTeX: [
            '\\text{Build order: } ${derivedNodes.map((d) => d.latex).join(', \\quad ')}',
          ],
        ),
      );

      int stepNo = 3;
      for (int di = 0; di < derivedNodes.length; di++) {
        final node = derivedNodes[di];
        final int colIdx = n + di;
        String ruleTip;
        if (node is _DisjNotNode) {
          ruleTip =
          '**Negation Flip Rule:** Flip every value of **\$${node.child.latex}\$** (**T → F**, **F → T**)!';
        } else if (node is _DisjBinNode && node.op == 'AND') {
          ruleTip =
          '**Strict AND Rule (\$\\land\$):** True (**T**) ONLY when BOTH **\$${node.left.latex}\$** and **\$${node.right.latex}\$** are **T**!';
        } else {
          final b = node as _DisjBinNode;
          ruleTip =
          '**Friendly Inclusive OR Rule (\$\\lor\$):** True (**T**) whenever AT LEAST ONE of **\$${b.left.latex}\$** or **\$${b.right.latex}\$** is **T** (False ONLY when both are F)!';
        }

        final List<String> rowLines = [];
        for (int r = 0; r < rowCount; r++) {
          final String resC = matrix[r][colIdx] ? 'T' : 'F';
          rowLines.add(
            '\\text{${scenarios[r]}} \\implies ${node.latex} = \\mathbf{$resC}',
          );
        }

        steps.add(
          DisjunctionStep(
            title: 'Step $stepNo: Fill Column \$${node.latex}\$ Across All $rowCount Rows',
            description: '• $ruleTip',
            mathLinesLaTeX: rowLines,
          ),
        );
        stepNo++;
      }

      if (isProof && rhsNode != null) {
        final String lhsSeq = matrix.map((r) => r[lhsColIdx] ? 'T' : 'F').join(', ');
        final String rhsSeq = matrix.map((r) => r[rhsColIdx] ? 'T' : 'F').join(', ');
        steps.add(
          DisjunctionStep(
            title: 'Step $stepNo: Compare LHS Column vs. RHS Column on Every Single Row!',
            description: proofPassed
                ? '• **PROVEN EQUIVALENT ✓!** Compare every row of **\$${lhsNode.latex}\$** against **\$${rhsNode.latex}\$** — ALL **$rowCount out of $rowCount** rows match 100% identically (**[$lhsSeq]** = **[$rhsSeq]**)!\n'
                '• Therefore **\$${lhsNode.latex} \\equiv ${rhsNode.latex}\$** is **PROVEN**!'
                : '• **NOT EQUIVALENT ✗!** Look at **Row ${firstMismatchRow + 1}**: **\$${lhsNode.latex}\$** gives **${matrix[firstMismatchRow][lhsColIdx] ? 'T' : 'F'}**, while **\$${rhsNode.latex}\$** gives **${matrix[firstMismatchRow][rhsColIdx] ? 'T' : 'F'}**!\n'
                '• Just ONE mismatching row proves the two statements are NOT logically equivalent.',
            mathLinesLaTeX: [
              latexTable,
              proofPassed
                  ? '\\therefore \\; \\mathbf{${lhsNode.latex} \\equiv ${rhsNode.latex}} \\; (\\text{Verified on all $rowCount rows } \\checkmark)'
                  : '\\therefore \\; \\mathbf{${lhsNode.latex} \\not\\equiv ${rhsNode.latex}} \\; (\\text{Mismatch at Row ${firstMismatchRow + 1}})',
            ],
          ),
        );
      } else {
        final String finalSeq = matrix.map((r) => r.last ? 'T' : 'F').join(', ');
        steps.add(
          DisjunctionStep(
            title: 'Step $stepNo: Complete $rowCount-Row Truth Table',
            description:
            '• The final column **\$${lhsNode.latex}\$** is **[$finalSeq]** across all **$rowCount rows**!',
            mathLinesLaTeX: [latexTable],
          ),
        );
      }

      final String lastSeq = matrix.map((r) => r[lhsColIdx] ? 'T' : 'F').join(', ');
      final Map<String, String> finalAnswers = {
        'Variables & Rows': 'n = $n \\; (2^$n = \\mathbf{$rowCount \\text{ rows}})',
        if (!isProof) 'Final Column (${lhsNode.plain})': '\\mathbf{[$lastSeq]}',
        if (isProof && rhsNode != null)
          'Equivalence Proof': proofPassed
              ? '\\mathbf{${lhsNode.latex} \\equiv ${rhsNode.latex} \\; (\\text{PROVEN } \\checkmark)}'
              : '\\mathbf{${lhsNode.latex} \\not\\equiv ${rhsNode.latex} \\; (\\text{NOT Equivalent } \\times)}',
      };

      return DisjunctionResult(
        mode: 2,
        highlightSuccess: !isProof || proofPassed,
        finalAnswersLaTeX: finalAnswers,
        workingsLaTeX: [
          isProof && rhsNode != null
              ? '\\textbf{Truth Table Proof: } ${lhsNode.latex} \\stackrel{?}{\\equiv} ${rhsNode.latex}'
              : '\\textbf{Truth Table for: } ${lhsNode.latex}',
          '',
          latexTable,
          if (isProof && rhsNode != null) '',
          if (isProof && rhsNode != null)
            proofPassed
                ? '\\therefore \\; \\mathbf{${lhsNode.latex} \\equiv ${rhsNode.latex}} \\; (\\text{Identical columns } \\checkmark)'
                : '\\therefore \\; \\mathbf{${lhsNode.latex} \\not\\equiv ${rhsNode.latex}}',
        ],
        steps: steps,
        canvasData: DisjunctionCanvasData(
          mode: 2,
          colHeadersLaTeX: headersTex,
          colHeadersPlain: headersPlain,
          rows: matrix,
          rowScenarios: scenarios,
          highlightRowIdx: (!isProof || proofPassed) ? -1 : firstMismatchRow,
          isProofMode: isProof,
          proofPassed: proofPassed,
          lhsColIdx: lhsColIdx,
          rhsColIdx: rhsColIdx,
          headerLaTeX: isProof && rhsNode != null
              ? '\\text{Equivalence Proof: } ${lhsNode.latex} \\equiv ${rhsNode.latex}'
              : '\\text{Disjunction Truth Table: } ${lhsNode.latex}',
          subHeaderLaTeX: isProof && rhsNode != null
              ? (proofPassed
              ? '\\text{All $rowCount rows match identically } \\implies \\mathbf{\\text{PROVEN ✓}}'
              : '\\text{Mismatch at Row ${firstMismatchRow + 1}} \\implies \\mathbf{\\text{NOT EQUIVALENT ×}}')
              : 'n = $n \\text{ variables} \\implies 2^$n = $rowCount \\text{ rows}',
          card1Title: 'Rows (2ⁿ)',
          card1LaTeX: '\\mathbf{$rowCount}',
          card2Title: 'Columns',
          card2LaTeX: '${headersTex.length}',
          card3Title: isProof ? 'Proof Verdict' : 'True Rows',
          card3LaTeX: isProof
              ? (proofPassed ? '\\mathbf{\\text{PROVEN ✓}}' : '\\mathbf{\\text{FAILED ×}}')
              : '\\mathbf{${matrix.where((r) => r[lhsColIdx]).length} / $rowCount}',
          bottomSummaryLaTeX: isProof && rhsNode != null
              ? (proofPassed
              ? '\\therefore \\; \\mathbf{${lhsNode.latex} \\equiv ${rhsNode.latex}} \\; \\checkmark'
              : '\\therefore \\; \\mathbf{${lhsNode.latex} \\not\\equiv ${rhsNode.latex}}')
              : '\\therefore \\; ${lhsNode.latex} = \\mathbf{[$lastSeq]}',
        ),
      );
    } catch (e) {
      return DisjunctionResult.error(
        mode: 2,
        message: e is FormatException
            ? e.message
            : 'Please check your logic formula brackets and operators and try again.',
      );
    }
  }
}