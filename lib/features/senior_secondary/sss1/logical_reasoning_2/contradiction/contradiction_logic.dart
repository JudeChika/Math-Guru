import 'contradiction_models.dart';

/// AST Node for the full 5-connective Contradiction parser supporting ~, ∧, ∨, ⇒, ⇔, ( ), [ ].
abstract class _ContraNode {
  String get plain;
  String get latex;
  bool eval(Map<String, bool> env);
  void collectSubExpressions(List<_ContraNode> out, Set<String> seen);
}

class _ContraVarNode extends _ContraNode {
  final String name;
  _ContraVarNode(this.name);

  @override
  String get plain => name;
  @override
  String get latex => name;
  @override
  bool eval(Map<String, bool> env) => env[name] ?? false;
  @override
  void collectSubExpressions(List<_ContraNode> out, Set<String> seen) {}
}

class _ContraNotNode extends _ContraNode {
  final _ContraNode child;
  _ContraNotNode(this.child);

  bool get _needsParens => child is _ContraBinNode;

  @override
  String get plain => _needsParens ? '~(${child.plain})' : '~${child.plain}';
  @override
  String get latex =>
      _needsParens ? '\\sim(${child.latex})' : '\\sim ${child.latex}';
  @override
  bool eval(Map<String, bool> env) => !child.eval(env);

  @override
  void collectSubExpressions(List<_ContraNode> out, Set<String> seen) {
    child.collectSubExpressions(out, seen);
    if (seen.add(plain)) out.add(this);
  }
}

class _ContraBinNode extends _ContraNode {
  final String op; // 'AND', 'OR', 'IMP', 'IFF'
  final _ContraNode left;
  final _ContraNode right;
  _ContraBinNode(this.op, this.left, this.right);

  String _wp(_ContraNode n) => n is _ContraBinNode ? '(${n.plain})' : n.plain;
  String _wl(_ContraNode n) => n is _ContraBinNode ? '(${n.latex})' : n.latex;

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
  void collectSubExpressions(List<_ContraNode> out, Set<String> seen) {
    left.collectSubExpressions(out, seen);
    right.collectSubExpressions(out, seen);
    if (seen.add(plain)) out.add(this);
  }
}

/// Private recursive-descent propositional logic parser (zero forward-reference errors!).
/// Precedence: ( ) / [ ] > ~ > ∧ > ∨ > ⇒ > ⇔
class _ContraExprParser {
  final List<String> tokens;
  int pos = 0;

  _ContraExprParser._(this.tokens);

  static _ContraNode parse(String raw) {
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
        'Please build a logic formula using the keypad to test if it is a Contradiction!',
      );
    }

    final parser = _ContraExprParser._(toks);
    final _ContraNode root = parser._parseIff();
    if (parser.pos != toks.length) {
      throw const FormatException(
        'Unexpected symbol or unmatched bracket in your formula. Please check your parentheses!',
      );
    }
    return root;
  }

  _ContraNode _parseIff() {
    _ContraNode node = _parseImp();
    while (pos < tokens.length && tokens[pos] == '⇔') {
      pos++;
      node = _ContraBinNode('IFF', node, _parseImp());
    }
    return node;
  }

  _ContraNode _parseImp() {
    final _ContraNode left = _parseOr();
    if (pos < tokens.length && tokens[pos] == '⇒') {
      pos++;
      return _ContraBinNode('IMP', left, _parseImp());
    }
    return left;
  }

  _ContraNode _parseOr() {
    _ContraNode node = _parseAnd();
    while (pos < tokens.length && tokens[pos] == '∨') {
      pos++;
      node = _ContraBinNode('OR', node, _parseAnd());
    }
    return node;
  }

  _ContraNode _parseAnd() {
    _ContraNode node = _parseUnary();
    while (pos < tokens.length && tokens[pos] == '∧') {
      pos++;
      node = _ContraBinNode('AND', node, _parseUnary());
    }
    return node;
  }

  _ContraNode _parseUnary() {
    if (pos < tokens.length && tokens[pos] == '~') {
      pos++;
      return _ContraNotNode(_parseUnary());
    }
    return _parsePrimary();
  }

  _ContraNode _parsePrimary() {
    if (pos >= tokens.length) {
      throw const FormatException(
        'Incomplete formula — missing a statement letter after an operator.',
      );
    }
    final String tok = tokens[pos];
    if (tok == '(') {
      pos++;
      final _ContraNode inner = _parseIff();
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
      return _ContraVarNode(tok);
    }
    throw FormatException(
      'Unexpected "$tok" where a statement letter (P, Q, R) was expected.',
    );
  }

  static List<String> extractVars(_ContraNode node) {
    final List<String> vars = [];
    void walk(_ContraNode n) {
      if (n is _ContraVarNode) {
        if (!vars.contains(n.name)) vars.add(n.name);
      } else if (n is _ContraNotNode) {
        walk(n.child);
      } else if (n is _ContraBinNode) {
        walk(n.left);
        walk(n.right);
      }
    }
    walk(node);
    vars.sort();
    return vars;
  }
}

class ContradictionLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC CONTRADICTION PRESETS (No direct textbook page refs)
  // ===========================================================================
  static const List<ContradictionPreset> examPresets = [
    ContradictionPreset(
      chipLabel: "Classic SS1 Proof: (P ∧ Q) ∧ ~(P ∨ Q) (4 Rows)",
      exprRaw: "(P ∧ Q) ∧ ~(P ∨ Q)",
      plainEnglishHint:
      'It claims BOTH P and Q are true (P ∧ Q), while at the exact same time claiming NEITHER P nor Q is true (~(P ∨ Q)) — totally impossible!',
    ),
    ContradictionPreset(
      chipLabel: "Law of Non-Contradiction: P ∧ ~P (2 Rows)",
      exprRaw: "P ∧ ~P",
      plainEnglishHint:
      'A statement P and its exact opposite ~P can NEVER both be true at the same moment!',
    ),
    ContradictionPreset(
      chipLabel: "Duality (Negated Tautology): ~(Q ∨ ~Q)",
      exprRaw: "~(Q ∨ ~Q)",
      plainEnglishHint:
      'Golden Duality Rule: Because Q ∨ ~Q is ALWAYS True (a Tautology), negating it makes ~(Q ∨ ~Q) ALWAYS False (a Contradiction)!',
    ),
    ContradictionPreset(
      chipLabel: "Broken Promise Clash: (P ⇒ Q) ∧ (P ∧ ~Q)",
      exprRaw: "(P ⇒ Q) ∧ (P ∧ ~Q)",
      plainEnglishHint:
      'It claims "P implies Q" holds, while simultaneously claiming P happened and Q failed — a direct self-contradiction!',
    ),
    ContradictionPreset(
      chipLabel: "Opposite Biconditional: P ⇔ ~P (2 Rows)",
      exprRaw: "P ⇔ ~P",
      plainEnglishHint:
      'P and ~P always have opposite truth values, so they can NEVER be twins — P ⇔ ~P is ALWAYS False!',
    ),
    ContradictionPreset(
      chipLabel: "Negated Modus Ponens: ~([P ∧ (P ⇒ Q)] ⇒ Q)",
      exprRaw: "~([P ∧ (P ⇒ Q)] ⇒ Q)",
      plainEnglishHint:
      'Negating ANY tautology (like Modus Ponens) ALWAYS produces a Contradiction (all F)!',
    ),
    ContradictionPreset(
      chipLabel: "3-Var Contradiction (8 Rows!): (P ∧ Q ∧ R) ∧ ~P",
      exprRaw: "(P ∧ Q ∧ R) ∧ ~P",
      plainEnglishHint:
      'It demands P, Q, and R to all be True while also demanding P to be False (~P) — impossible across all 8 rows!',
    ),
    ContradictionPreset(
      chipLabel: "Non-Contradiction Test (Contingency): P ∧ Q",
      exprRaw: "P ∧ Q",
      plainEnglishHint:
      'Watch Row 1 (T ∧ T = T): because it CAN be True on at least one row, it is NOT a contradiction!',
    ),
    ContradictionPreset(
      chipLabel: "Non-Contradiction Test (Tautology): Q ∨ ~Q",
      exprRaw: "Q ∨ ~Q",
      plainEnglishHint:
      'Here EVERY row is True (T) — the exact opposite of a contradiction (it is a Tautology)!',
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

  static String _detectIntuition(String normalizedPlain, String presetHint) {
    if (presetHint.trim().isNotEmpty) return presetHint.trim();
    final String c = normalizedPlain.replaceAll(' ', '');
    if (c == 'P∧~P' || c == '~P∧P' || c == 'Q∧~Q') {
      return 'A statement and its exact opposite can NEVER both be true at the same time — so the conjunction is ALWAYS False!';
    }
    if (c.contains('(P∧Q)') && c.contains('~(P∨Q)')) {
      return 'It claims BOTH P and Q are true while also claiming NEITHER P nor Q is true — a 100% logical impossibility!';
    }
    return 'Under every single possible combination of True and False inputs, the compound statement clashes with itself and lands on False (F)!';
  }

  // ===========================================================================
  // MASTER SOLVER — CONTRADICTION PROOF ENGINE
  // ===========================================================================
  static ContradictionResult solve(
      String exprRaw, {
        String presetHint = '',
      }) {
    try {
      final String raw = exprRaw.trim();
      if (raw.isEmpty) {
        throw const FormatException(
          'Please enter or build a compound statement using the keypad (e.g. P ∧ ~P or (P ∧ Q) ∧ ~(P ∨ Q)).',
        );
      }

      final _ContraNode root = _ContraExprParser.parse(raw);
      final List<String> vars = _ContraExprParser.extractVars(root);
      if (vars.isEmpty || vars.length > 3) {
        throw const FormatException(
          'Please use 1, 2, or 3 statement letters (e.g. P, Q, R) so the proof table fits cleanly (2, 4, or 8 rows).',
        );
      }

      final List<_ContraNode> derived = [];
      final Set<String> seen = {};
      root.collectSubExpressions(derived, seen);

      final List<String> headersTex = [...vars, ...derived.map((n) => n.latex)];
      final List<String> headersPlain = [...vars, ...derived.map((n) => n.plain)];

      final int n = vars.length;
      final int rowCount = 1 << n;
      final List<List<bool>> matrix = [];
      final List<String> scenarios = [];
      final List<int> breakingRows = []; // Rows where final col == T (breaks contradiction!)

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
        if (rowVals.last) breakingRows.add(r);
        matrix.add(rowVals);
        scenarios.add('Row ${r + 1}: ${scParts.join(', ')}');
      }

      final int falseCount = rowCount - breakingRows.length;
      final bool isContradiction = breakingRows.isEmpty;
      final bool isTautology = falseCount == 0;
      final String classTag = isContradiction
          ? 'CONTRADICTION'
          : (isTautology ? 'TAUTOLOGY' : 'CONTINGENCY');

      final String latexTable = _buildLatexArray(headersTex, matrix);
      final String finalSeq = matrix.map((r) => r.last ? 'T' : 'F').join(', ');

      // -----------------------------------------------------------------------
      // ZERO-SKIPPED-STEP PEDAGOGICAL BREAKDOWN
      // -----------------------------------------------------------------------
      final List<ContradictionStep> steps = [];

      final String baseFillGuide = n == 1
          ? 'Write **T** on Row 1 and **F** on Row 2 under **\$${vars[0]}\$**.'
          : (n == 2
          ? 'Fill **\$${vars[0]}\$** as **T, T, F, F** and **\$${vars[1]}\$** alternating **T, F, T, F**.'
          : 'Fill **\$${vars[0]}\$** (4 T, 4 F), **\$${vars[1]}\$** (2 T, 2 F repeating), and **\$${vars[2]}\$** (T, F alternating).');

      steps.add(
        ContradictionStep(
          title: 'Step 1: State the Contradiction Test Goal & Count Rows (\$2^$n = $rowCount\$)',
          description:
          '• **What is a Contradiction (\$\\mathbf{F}\$)?** A compound statement whose **FINAL truth column is 100% False (`F`) on EVERY SINGLE ROW** — it can NEVER be True under any circumstance!\n'
              '• We have **$n** simple statement${n == 1 ? '' : 's'} (**\$${vars.join(', \\; ')}\$**), giving **\$2^$n = $rowCount\$** rows.\n'
              '• **Base Columns:** $baseFillGuide',
          mathLinesLaTeX: [
            '\\text{Formula to Test: } \\mathbf{${root.latex}}',
            '\\text{Total Rows} = 2^$n = \\mathbf{$rowCount}',
          ],
        ),
      );

      steps.add(
        ContradictionStep(
          title: 'Step 2: Break the Formula Into Intermediate Columns (Logic BODMAS)',
          description:
          '• Build the table cleanly one sub-expression at a time from the **innermost brackets outward**: **Brackets `( )` → Negation `~` → AND `∧` → OR `∨` → Implies `⇒` → Iff `⇔`**.\n'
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
        if (node is _ContraNotNode) {
          ruleDesc =
          '**Negation Flip Rule (\$\\sim\$):** Flip every single row of **\$${node.child.latex}\$** (**T → F**, **F → T**)!';
        } else if (node is _ContraBinNode && node.op == 'AND') {
          ruleDesc =
          '**Strict AND Rule (\$\\land\$):** **T** ONLY when BOTH **\$${node.left.latex}\$** and **\$${node.right.latex}\$** are **T**; otherwise **F**!';
        } else if (node is _ContraBinNode && node.op == 'OR') {
          ruleDesc =
          '**Friendly Inclusive OR Rule (\$\\lor\$):** **T** whenever AT LEAST ONE of **\$${node.left.latex}\$** or **\$${node.right.latex}\$** is **T**; **F** ONLY when both are **F**!';
        } else if (node is _ContraBinNode && node.op == 'IMP') {
          ruleDesc =
          '**Broken Promise Rule (\$\\Rightarrow\$):** **F** ONLY when **\$${node.left.latex} = T\$** AND **\$${node.right.latex} = F\$**; otherwise **T**!';
        } else {
          final b = node as _ContraBinNode;
          ruleDesc =
          '**Twins Rule (\$\\Leftrightarrow\$):** **T** when **\$${b.left.latex}\$** and **\$${b.right.latex}\$** match (`T ⇔ T` or `F ⇔ F`); **F** when they differ!';
        }

        final List<String> rowLines = [];
        for (int r = 0; r < rowCount; r++) {
          final String resC = matrix[r][colIdx] ? 'T' : 'F';
          if (node is _ContraBinNode) {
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
              '\\text{Row ${r + 1}: } $lC $opTex $rV = \\mathbf{$resC}${isFinalCol ? (!matrix[r][colIdx] ? ' \\; \\checkmark' : ' \\; \\times') : ''}',
            );
          } else if (node is _ContraNotNode) {
            final int cIdx = headersPlain.indexOf(node.child.plain);
            final String cV = (cIdx >= 0 && matrix[r][cIdx]) ? 'T' : 'F';
            rowLines.add(
              '\\text{Row ${r + 1}: } \\sim($cV) = \\mathbf{$resC}${isFinalCol ? (!matrix[r][colIdx] ? ' \\; \\checkmark' : ' \\; \\times') : ''}',
            );
          }
        }

        steps.add(
          ContradictionStep(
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
      if (isContradiction) {
        verdictDesc =
        '• **PROVEN CONTRADICTION (\$\\mathbf{F}\$) ✓!** Inspect the final column of the finished table — **ALL $rowCount out of $rowCount rows are `F`** (`[$finalSeq]`)!\n'
            '• **Why It Makes Sense:** $intuition\n'
            '• **Duality Bonus:** Putting **\$\\sim\$** in front of this contradiction would flip every `F` into `T`, turning it straight into a **Tautology (\$\\mathbf{T}\$)**!';
        verdictMath =
        '\\therefore \\; \\mathbf{${root.latex}} \\text{ is a } \\mathbf{\\text{CONTRADICTION } (\\mathbf{F})} \\; \\checkmark';
      } else if (isTautology) {
        verdictDesc =
        '• **NOT A CONTRADICTION ✗ — It Is a TAUTOLOGY (\$\\mathbf{T}\$)!**\n'
            '• Every single row in the final column evaluated to **True (`T`)** (`[$finalSeq]`) — the exact opposite of a contradiction!';
        verdictMath =
        '\\therefore \\; \\mathbf{${root.latex}} \\text{ is NOT a contradiction (it is a } \\mathbf{\\text{TAUTOLOGY } (T)}\\text{)}';
      } else {
        final String breakList = breakingRows
            .map((i) => 'Row ${i + 1} (${scenarios[i].split(': ').last})')
            .join(', ');
        verdictDesc =
        '• **NOT A CONTRADICTION ✗ — It Is a CONTINGENCY!**\n'
            '• A contradiction requires **100% `F`** with **zero** `T` rows. Look at the highlighted counterexample row(s): **$breakList**, where the final column gives **True (`T`)**!\n'
            '• Because it is sometimes True (**${breakingRows.length}/$rowCount**) and sometimes False (**$falseCount/$rowCount**), it is called a **Contingency**.';
        verdictMath =
        '\\therefore \\; \\mathbf{${root.latex}} \\text{ is NOT a contradiction (True at Row ${breakingRows.first + 1} } \\implies \\mathbf{\\text{Contingency}}\\text{)}';
      }

      steps.add(
        ContradictionStep(
          title: 'Step $stepNo: Inspect the Complete Truth Table & State Final Verdict',
          description: verdictDesc,
          mathLinesLaTeX: [latexTable, verdictMath],
        ),
      );

      final Map<String, String> finalAnswers = {
        'Formula Tested': '\\mathbf{${root.latex}}',
        'Final Column (${root.plain})': '\\mathbf{[$finalSeq]}',
        'Contradiction Verdict': isContradiction
            ? '\\mathbf{\\text{YES — CONTRADICTION } (F) \\; \\checkmark}'
            : '\\mathbf{\\text{NO — $classTag} \\; \\times}',
      };

      return ContradictionResult(
        isContradiction: isContradiction,
        finalAnswersLaTeX: finalAnswers,
        workingsLaTeX: [
          '\\textbf{Test for Contradiction: } ${root.latex}',
          '',
          latexTable,
          '',
          verdictMath,
        ],
        steps: steps,
        canvasData: ContradictionCanvasData(
          colHeadersLaTeX: headersTex,
          colHeadersPlain: headersPlain,
          rows: matrix,
          rowScenarios: scenarios,
          isContradiction: isContradiction,
          classificationTag: classTag,
          breakingRowIndices: breakingRows,
          headerLaTeX: '\\text{Contradiction Proof Table: } ${root.latex}',
          subHeaderLaTeX: isContradiction
              ? '\\text{Every row in the final column is F (} $rowCount/$rowCount \\text{) } \\implies \\mathbf{\\text{CONTRADICTION (F) ✓}}'
              : '\\text{Found ${breakingRows.length} True row(s) } \\implies \\mathbf{\\text{NOT a Contradiction ($classTag) ×}}',
          card1Title: 'Rows (2ⁿ)',
          card1LaTeX: '\\mathbf{$rowCount}',
          card2Title: 'False Rows',
          card2LaTeX: '\\mathbf{$falseCount / $rowCount}',
          card3Title: 'Verdict',
          card3LaTeX: isContradiction
              ? '\\mathbf{\\text{CONTRADICTION ✓}}'
              : '\\mathbf{\\text{$classTag ×}}',
          bottomSummaryLaTeX: verdictMath,
        ),
      );
    } catch (e) {
      return ContradictionResult.error(
        message: e is FormatException
            ? e.message
            : 'Please check your logic formula brackets and operators and try again.',
      );
    }
  }
}