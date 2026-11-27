import 'tautology_models.dart';

/// AST Node for the full 5-connective Tautology parser supporting ~, ∧, ∨, ⇒, ⇔, ( ), [ ].
abstract class _TautNode {
  String get plain;
  String get latex;
  bool eval(Map<String, bool> env);
  void collectSubExpressions(List<_TautNode> out, Set<String> seen);
}

class _TautVarNode extends _TautNode {
  final String name;
  _TautVarNode(this.name);

  @override
  String get plain => name;
  @override
  String get latex => name;
  @override
  bool eval(Map<String, bool> env) => env[name] ?? false;
  @override
  void collectSubExpressions(List<_TautNode> out, Set<String> seen) {}
}

class _TautNotNode extends _TautNode {
  final _TautNode child;
  _TautNotNode(this.child);

  bool get _needsParens => child is _TautBinNode;

  @override
  String get plain => _needsParens ? '~(${child.plain})' : '~${child.plain}';
  @override
  String get latex =>
      _needsParens ? '\\sim(${child.latex})' : '\\sim ${child.latex}';
  @override
  bool eval(Map<String, bool> env) => !child.eval(env);

  @override
  void collectSubExpressions(List<_TautNode> out, Set<String> seen) {
    child.collectSubExpressions(out, seen);
    if (seen.add(plain)) out.add(this);
  }
}

class _TautBinNode extends _TautNode {
  final String op; // 'AND', 'OR', 'IMP', 'IFF'
  final _TautNode left;
  final _TautNode right;
  _TautBinNode(this.op, this.left, this.right);

  String _wp(_TautNode n) => n is _TautBinNode ? '(${n.plain})' : n.plain;
  String _wl(_TautNode n) => n is _TautBinNode ? '(${n.latex})' : n.latex;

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
  void collectSubExpressions(List<_TautNode> out, Set<String> seen) {
    left.collectSubExpressions(out, seen);
    right.collectSubExpressions(out, seen);
    if (seen.add(plain)) out.add(this);
  }
}

/// Private recursive-descent propositional logic parser (clean class methods — zero forward-reference errors!).
/// Precedence: ( ) / [ ] > ~ > ∧ > ∨ > ⇒ > ⇔
class _TautExprParser {
  final List<String> tokens;
  int pos = 0;

  _TautExprParser._(this.tokens);

  static _TautNode parse(String raw) {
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
          'Unrecognised symbol "$ch". Use letters (P, Q, R) and ~, ∧, ∨, ⇒, ⇔, ( ).',
        );
      }
    }

    if (toks.isEmpty) {
      throw const FormatException(
        'Please build a logic formula using the one-tap keypad to test if it is a Tautology!',
      );
    }

    final parser = _TautExprParser._(toks);
    final _TautNode root = parser._parseIff();
    if (parser.pos != toks.length) {
      throw const FormatException(
        'Unexpected symbol or unmatched bracket in your formula. Please check your parentheses!',
      );
    }
    return root;
  }

  _TautNode _parseIff() {
    _TautNode node = _parseImp();
    while (pos < tokens.length && tokens[pos] == '⇔') {
      pos++;
      node = _TautBinNode('IFF', node, _parseImp());
    }
    return node;
  }

  _TautNode _parseImp() {
    final _TautNode left = _parseOr();
    if (pos < tokens.length && tokens[pos] == '⇒') {
      pos++;
      return _TautBinNode('IMP', left, _parseImp());
    }
    return left;
  }

  _TautNode _parseOr() {
    _TautNode node = _parseAnd();
    while (pos < tokens.length && tokens[pos] == '∨') {
      pos++;
      node = _TautBinNode('OR', node, _parseAnd());
    }
    return node;
  }

  _TautNode _parseAnd() {
    _TautNode node = _parseUnary();
    while (pos < tokens.length && tokens[pos] == '∧') {
      pos++;
      node = _TautBinNode('AND', node, _parseUnary());
    }
    return node;
  }

  _TautNode _parseUnary() {
    if (pos < tokens.length && tokens[pos] == '~') {
      pos++;
      return _TautNotNode(_parseUnary());
    }
    return _parsePrimary();
  }

  _TautNode _parsePrimary() {
    if (pos >= tokens.length) {
      throw const FormatException(
        'Incomplete formula — missing a statement letter after an operator.',
      );
    }
    final String tok = tokens[pos];
    if (tok == '(') {
      pos++;
      final _TautNode inner = _parseIff();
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
      return _TautVarNode(tok);
    }
    throw FormatException(
      'Unexpected "$tok" where a statement letter (P, Q, R) was expected.',
    );
  }

  static List<String> extractVars(_TautNode node) {
    final List<String> vars = [];
    void walk(_TautNode n) {
      if (n is _TautVarNode) {
        if (!vars.contains(n.name)) vars.add(n.name);
      } else if (n is _TautNotNode) {
        walk(n.child);
      } else if (n is _TautBinNode) {
        walk(n.left);
        walk(n.right);
      }
    }
    walk(node);
    vars.sort();
    return vars;
  }
}

class TautologyLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC TAUTOLOGY PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<TautologyPreset> examPresets = [
    TautologyPreset(
      chipLabel: "Law of Excluded Middle: Q ∨ ~Q (2 Rows)",
      exprRaw: "Q ∨ ~Q",
      plainEnglishHint:
      'Either statement Q is true OR its opposite ~Q is true — there is no third option, so Q ∨ ~Q is ALWAYS True!',
    ),
    TautologyPreset(
      chipLabel: "Classic SS1 Proof: [~P ∧ (P ∨ Q)] ⇒ Q (4 Rows)",
      exprRaw: "[~P ∧ (P ∨ Q)] ⇒ Q",
      plainEnglishHint:
      'Think about it in plain English: if AT LEAST ONE of P or Q is true (P ∨ Q), AND we know P is NOT true (~P), then Q MUST be true!',
    ),
    TautologyPreset(
      chipLabel: "Modus Ponens: [P ∧ (P ⇒ Q)] ⇒ Q",
      exprRaw: "[P ∧ (P ⇒ Q)] ⇒ Q",
      plainEnglishHint:
      'If P is true AND "P implies Q" is true, then Q is forced to be true every single time!',
    ),
    TautologyPreset(
      chipLabel: "Modus Tollens: [~Q ∧ (P ⇒ Q)] ⇒ ~P",
      exprRaw: "[~Q ∧ (P ⇒ Q)] ⇒ ~P",
      plainEnglishHint:
      'If "P implies Q" holds, and Q did NOT happen (~Q), then P could NOT have happened (~P)!',
    ),
    TautologyPreset(
      chipLabel: "Contrapositive Law: (P ⇒ Q) ⇔ (~Q ⇒ ~P)",
      exprRaw: "(P ⇒ Q) ⇔ (~Q ⇒ ~P)",
      plainEnglishHint:
      'An implication and its contrapositive always share the exact same truth value, so their biconditional is ALWAYS True!',
    ),
    TautologyPreset(
      chipLabel: "De Morgan's Law: ~(P ∧ Q) ⇔ (~P ∨ ~Q)",
      exprRaw: "~(P ∧ Q) ⇔ (~P ∨ ~Q)",
      plainEnglishHint:
      'Saying "NOT both P and Q" always means the exact same thing as "either not P or not Q"!',
    ),
    TautologyPreset(
      chipLabel: "3-Var Transitive Law (8 Rows!): [(P ⇒ Q) ∧ (Q ⇒ R)] ⇒ (P ⇒ R)",
      exprRaw: "[(P ⇒ Q) ∧ (Q ⇒ R)] ⇒ (P ⇒ R)",
      plainEnglishHint:
      'Chain Rule of Logic: if P leads to Q, and Q leads to R, then P automatically leads to R!',
    ),
    TautologyPreset(
      chipLabel: "Non-Tautology Test (Contingency): P ∨ Q",
      exprRaw: "P ∨ Q",
      plainEnglishHint:
      'Watch what happens when even ONE row gives False (Row 4: F ∨ F = F) — it is NOT a tautology!',
    ),
    TautologyPreset(
      chipLabel: "Non-Tautology Test (Contradiction): P ∧ ~P",
      exprRaw: "P ∧ ~P",
      plainEnglishHint:
      'Here EVERY row gives False (F) — the exact opposite of a tautology (it is a Contradiction)!',
    ),
  ];

  static String _buildLatexArray(
      List<String> headersLaTeX,
      List<List<bool>> rows,
      ) {
    final String colSpec = '|${List.filled(headersLaTeX.length, 'c').join('|')}|';
    final StringBuffer sb = StringBuffer();
    sb.write('\\begin{array}{$colSpec} \\hline ');
    sb.write(
      '${headersLaTeX.map((h) => '\\mathbf{$h}').join(' & ')} \\\\ \\hline ',
    );
    for (final row in rows) {
      sb.write(
        '${row.map((v) => v ? '\\mathbf{T}' : 'F').join(' & ')} \\\\ \\hline ',
      );
    }
    sb.write('\\end{array}');
    return sb.toString();
  }

  /// Provides friendly plain-English intuition for well-known tautology shapes.
  static String _detectIntuition(String normalizedPlain, String presetHint) {
    if (presetHint.trim().isNotEmpty) return presetHint.trim();
    final String c = normalizedPlain.replaceAll(' ', '');
    if (c == 'Q∨~Q' || c == 'P∨~P' || c == '~Q∨Q' || c == '~P∨P') {
      return 'Either a statement is true OR its negation is true — one of the two MUST happen, leaving zero chance of False!';
    }
    if (c.contains('~P∧(P∨Q)') && c.endsWith('⇒Q')) {
      return 'If either P or Q is true (P ∨ Q), and P is ruled out (~P), then Q is 100% forced to be true!';
    }
    return 'No matter which combination of True and False you pick for the base statements, the final logic rule always lands on True (T)!';
  }

  // ===========================================================================
  // MASTER SOLVER — TAUTOLOGY PROOF ENGINE
  // ===========================================================================
  static TautologyResult solve(
      String exprRaw, {
        String presetHint = '',
      }) {
    try {
      final String raw = exprRaw.trim();
      if (raw.isEmpty) {
        throw const FormatException(
          'Please enter or build a compound statement using the keypad (e.g. Q ∨ ~Q or [~P ∧ (P ∨ Q)] ⇒ Q).',
        );
      }

      final _TautNode root = _TautExprParser.parse(raw);
      final List<String> vars = _TautExprParser.extractVars(root);
      if (vars.isEmpty || vars.length > 3) {
        throw const FormatException(
          'Please use 1, 2, or 3 statement letters (e.g. P, Q, R) so the proof table stays readable (2, 4, or 8 rows).',
        );
      }

      // Collect all intermediate sub-expressions in bottom-up dependency order
      final List<_TautNode> derived = [];
      final Set<String> seen = {};
      root.collectSubExpressions(derived, seen);

      final List<String> headersTex = [...vars, ...derived.map((n) => n.latex)];
      final List<String> headersPlain = [...vars, ...derived.map((n) => n.plain)];

      final int n = vars.length;
      final int rowCount = 1 << n;
      final List<List<bool>> matrix = [];
      final List<String> scenarios = [];
      final List<int> failingRows = [];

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
        if (!rowVals.last) failingRows.add(r);
        matrix.add(rowVals);
        scenarios.add('Row ${r + 1}: ${scParts.join(', ')}');
      }

      final int trueCount = rowCount - failingRows.length;
      final bool isTautology = failingRows.isEmpty;
      final bool isContradiction = trueCount == 0;
      final String classTag = isTautology
          ? 'TAUTOLOGY'
          : (isContradiction ? 'CONTRADICTION' : 'CONTINGENCY');

      final String latexTable = _buildLatexArray(headersTex, matrix);
      final String finalSeq = matrix.map((r) => r.last ? 'T' : 'F').join(', ');

      // -----------------------------------------------------------------------
      // ZERO-SKIPPED-STEP PEDAGOGICAL BREAKDOWN
      // -----------------------------------------------------------------------
      final List<TautologyStep> steps = [];

      final String baseFillGuide = n == 1
          ? 'Write **T** on Row 1 and **F** on Row 2 under **\$${vars[0]}\$**.'
          : (n == 2
          ? 'Fill **\$${vars[0]}\$** as **T, T, F, F** and **\$${vars[1]}\$** alternating **T, F, T, F**.'
          : 'Fill **\$${vars[0]}\$** (4 T, 4 F), **\$${vars[1]}\$** (2 T, 2 F repeating), and **\$${vars[2]}\$** (T, F alternating).');

      steps.add(
        TautologyStep(
          title: 'Step 1: State the Tautology Test Goal & Count Rows (\$2^$n = $rowCount\$)',
          description:
          '• **What is a Tautology (\$\\mathbf{T}\$)?** A compound statement whose **FINAL truth column is 100% True (`T`) on EVERY SINGLE ROW** — not even ONE `F` is allowed!\n'
              '• We have **$n** simple statement${n == 1 ? '' : 's'} (**\$${vars.join(', \\; ')}\$**), so we need **\$2^$n = $rowCount\$** rows.\n'
              '• **Base Columns:** $baseFillGuide',
          mathLinesLaTeX: [
            '\\text{Formula to Test: } \\mathbf{${root.latex}}',
            '\\text{Total Rows} = 2^$n = \\mathbf{$rowCount}',
          ],
        ),
      );

      steps.add(
        TautologyStep(
          title: 'Step 2: Break the Formula Into Intermediate Columns (Logic BODMAS)',
          description:
          '• Never try to jump straight to the final column in your head! Build one small column at a time from the **innermost brackets outward**:\n'
              '• **Precedence Order:** **Brackets `( )` → Negation `~` → AND `∧` → OR `∨` → Implies `⇒` → Iff `⇔`**.\n'
              '• Our step-by-step columns: **\$${headersTex.join(' \\; \\to \\; ')}\$**.',
          mathLinesLaTeX: [
            '\\text{Derived Columns: } ${derived.map((d) => d.latex).join(', \\quad ')}',
          ],
        ),
      );

      int stepNo = 3;
      for (int di = 0; di < derived.length; di++) {
        final node = derived[di];
        final int colIdx = n + di;
        final bool isFinalCol = di == derived.length - 1;

        String ruleDesc;
        if (node is _TautNotNode) {
          ruleDesc =
          '**Negation Flip Rule (\$\\sim\$):** Flip every single row of **\$${node.child.latex}\$** (**T → F**, **F → T**)!';
        } else if (node is _TautBinNode && node.op == 'AND') {
          ruleDesc =
          '**Strict AND Rule (\$\\land\$):** **T** ONLY when BOTH **\$${node.left.latex}\$** and **\$${node.right.latex}\$** are **T**; otherwise **F**!';
        } else if (node is _TautBinNode && node.op == 'OR') {
          ruleDesc =
          '**Friendly Inclusive OR Rule (\$\\lor\$):** **T** whenever AT LEAST ONE of **\$${node.left.latex}\$** or **\$${node.right.latex}\$** is **T**; **F** ONLY when both are **F**!';
        } else if (node is _TautBinNode && node.op == 'IMP') {
          ruleDesc =
          '**Broken Promise Rule (\$\\Rightarrow\$):** **F** ONLY when Antecedent **\$${node.left.latex} = T\$** AND Consequent **\$${node.right.latex} = F\$**! *(Remember: `F ⇒ T = T` and `F ⇒ F = T`!)*';
        } else {
          final b = node as _TautBinNode;
          ruleDesc =
          '**Twins Rule (\$\\Leftrightarrow\$):** **T** whenever **\$${b.left.latex}\$** and **\$${b.right.latex}\$** have the **SAME** truth value (`T ⇔ T = T` and `F ⇔ F = T`); **F** when they differ!';
        }

        final List<String> rowLines = [];
        for (int r = 0; r < rowCount; r++) {
          final String resC = matrix[r][colIdx] ? 'T' : 'F';
          if (node is _TautBinNode) {
            final int lIdx = headersPlain.indexOf(node.left.plain);
            final int rIdx = headersPlain.indexOf(node.right.plain);
            final String lC = (lIdx >= 0 && matrix[r][lIdx]) ? 'T' : 'F';
            final String rV = (rIdx >= 0 && matrix[r][rIdx]) ? 'T' : 'F';
            final String opTex = node.op == 'AND'
                ? '\\land'
                : (node.op == 'OR'
                ? '\\lor'
                : (node.op == 'IMP' ? '\\Rightarrow' : '\\Leftrightarrow'));
            rowLines.add(
              '\\text{Row ${r + 1}: } $lC $opTex $rV = \\mathbf{$resC}${isFinalCol ? (matrix[r][colIdx] ? ' \\; \\checkmark' : ' \\; \\times') : ''}',
            );
          } else if (node is _TautNotNode) {
            final int cIdx = headersPlain.indexOf(node.child.plain);
            final String cV = (cIdx >= 0 && matrix[r][cIdx]) ? 'T' : 'F';
            rowLines.add(
              '\\text{Row ${r + 1}: } \\sim($cV) = \\mathbf{$resC}${isFinalCol ? (matrix[r][colIdx] ? ' \\; \\checkmark' : ' \\; \\times') : ''}',
            );
          }
        }

        steps.add(
          TautologyStep(
            title: isFinalCol
                ? 'Step $stepNo: Evaluate the FINAL Column \$${node.latex}\$ Across All $rowCount Rows!'
                : 'Step $stepNo: Fill Intermediate Column \$${node.latex}\$ Row-by-Row',
            description: '• $ruleDesc',
            mathLinesLaTeX: rowLines,
          ),
        );
        stepNo++;
      }

      // Final Step: Inspection & Verdict
      final String intuition = _detectIntuition(root.plain, presetHint);
      String verdictDesc;
      String verdictMath;
      if (isTautology) {
        verdictDesc =
        '• **PROVEN TAUTOLOGY (\$\\mathbf{T}\$) ✓!** Inspect the final column of the completed table — **ALL $rowCount out of $rowCount rows are `T`** (`[$finalSeq]`)!\n'
            '• **Why It Makes Sense:** $intuition';
        verdictMath =
        '\\therefore \\; \\mathbf{${root.latex}} \\text{ is a } \\mathbf{\\text{TAUTOLOGY } (\\mathbf{T})} \\; \\checkmark';
      } else if (isContradiction) {
        verdictDesc =
        '• **NOT A TAUTOLOGY ✗ — It Is a CONTRADICTION (\$\\mathbf{F}\$)!**\n'
            '• Every single row in the final column evaluated to **False (`F`)** (`[$finalSeq]`) — the exact opposite of a tautology!';
        verdictMath =
        '\\therefore \\; \\mathbf{${root.latex}} \\text{ is NOT a tautology (it is a } \\mathbf{\\text{CONTRADICTION } (F)}\\text{)}';
      } else {
        final String failList =
        failingRows.map((i) => 'Row ${i + 1} (${scenarios[i].split(': ').last})').join(', ');
        verdictDesc =
        '• **NOT A TAUTOLOGY ✗ — It Is a CONTINGENCY!**\n'
            '• A tautology requires **100% `T`** with **zero** `F` rows. Look at the red highlighted counterexample row(s): **$failList**, where the final column gives **False (`F`)**!\n'
            '• Because it is sometimes True (**$trueCount/$rowCount**) and sometimes False (**${failingRows.length}/$rowCount**), it is called a **Contingency**.';
        verdictMath =
        '\\therefore \\; \\mathbf{${root.latex}} \\text{ is NOT a tautology (fails at Row ${failingRows.first + 1} } \\implies \\mathbf{\\text{Contingency}}\\text{)}';
      }

      steps.add(
        TautologyStep(
          title: 'Step $stepNo: Inspect the Complete Truth Table & State Final Verdict',
          description: verdictDesc,
          mathLinesLaTeX: [latexTable, verdictMath],
        ),
      );

      final Map<String, String> finalAnswers = {
        'Formula Tested': '\\mathbf{${root.latex}}',
        'Final Column (${root.plain})': '\\mathbf{[$finalSeq]}',
        'Tautology Verdict': isTautology
            ? '\\mathbf{\\text{YES — TAUTOLOGY } (T) \\; \\checkmark}'
            : '\\mathbf{\\text{NO — $classTag} \\; \\times}',
      };

      return TautologyResult(
        isTautology: isTautology,
        finalAnswersLaTeX: finalAnswers,
        workingsLaTeX: [
          '\\textbf{Test for Tautology: } ${root.latex}',
          '',
          latexTable,
          '',
          verdictMath,
        ],
        steps: steps,
        canvasData: TautologyCanvasData(
          colHeadersLaTeX: headersTex,
          colHeadersPlain: headersPlain,
          rows: matrix,
          rowScenarios: scenarios,
          isTautology: isTautology,
          classificationTag: classTag,
          failingRowIndices: failingRows,
          headerLaTeX: '\\text{Tautology Proof Table: } ${root.latex}',
          subHeaderLaTeX: isTautology
              ? '\\text{Every row in the final column is T (} $rowCount/$rowCount \\text{) } \\implies \\mathbf{\\text{TAUTOLOGY (T) ✓}}'
              : '\\text{Found ${failingRows.length} False row(s) } \\implies \\mathbf{\\text{NOT a Tautology ($classTag) ×}}',
          card1Title: 'Rows (2ⁿ)',
          card1LaTeX: '\\mathbf{$rowCount}',
          card2Title: 'True Rows',
          card2LaTeX: '\\mathbf{$trueCount / $rowCount}',
          card3Title: 'Verdict',
          card3LaTeX: isTautology
              ? '\\mathbf{\\text{TAUTOLOGY ✓}}'
              : '\\mathbf{\\text{$classTag ×}}',
          bottomSummaryLaTeX: verdictMath,
        ),
      );
    } catch (e) {
      return TautologyResult.error(
        message: e is FormatException
            ? e.message
            : 'Please check your logic formula brackets and operators and try again.',
      );
    }
  }
}