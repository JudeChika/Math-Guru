import 'truth_tables_models.dart';

class TruthTablesLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC TRUTH TABLE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<TruthTablePreset> examPresets = [
    TruthTablePreset(
      chipLabel: "Classic Negation: P = 'It is raining' (P, ~P)",
      varCount: 1,
      pText: "It is raining",
      selectedColKeys: ['notP'],
    ),
    TruthTablePreset(
      chipLabel: "Law of Double Negation: P, ~P, ~(~P)",
      varCount: 1,
      pText: "Abuja is the capital of Nigeria",
      selectedColKeys: ['notP', 'doubleNotP'],
    ),
    TruthTablePreset(
      chipLabel: "Conjunction (AND) Table: P, Q, P ∧ Q",
      varCount: 2,
      pText: "Accra is in Ghana",
      qText: "Lagos is in Nigeria",
      selectedColKeys: ['and'],
    ),
    TruthTablePreset(
      chipLabel: "Disjunction (OR) Table: P, Q, P ∨ Q",
      varCount: 2,
      pText: "3 + 8 = 11",
      qText: "4 is an even number",
      selectedColKeys: ['or'],
    ),
    TruthTablePreset(
      chipLabel: "Compare AND vs OR: P, Q, P ∧ Q, P ∨ Q",
      varCount: 2,
      pText: "It is sunny",
      qText: "The pitch is dry",
      selectedColKeys: ['and', 'or'],
    ),
    TruthTablePreset(
      chipLabel: "De Morgan's Law 1: ~(P ∧ Q) ≡ (~P) ∨ (~Q)",
      varCount: 2,
      pText: "Ada passed Maths",
      qText: "Ada passed English",
      selectedColKeys: ['notP', 'notQ', 'and', 'notAnd', 'notP_or_notQ'],
    ),
    TruthTablePreset(
      chipLabel: "De Morgan's Law 2: ~(P ∨ Q) ≡ (~P) ∧ (~Q)",
      varCount: 2,
      pText: "He took the bus",
      qText: "He took the train",
      selectedColKeys: ['notP', 'notQ', 'or', 'notOr', 'notP_and_notQ'],
    ),
  ];

  static const List<({String key, String label, String latex, String plain, bool twoVarOnly})>
  columnCatalog = [
    (key: 'notP', label: '~P (Not P)', latex: '\\sim P', plain: '~P', twoVarOnly: false),
    (key: 'doubleNotP', label: '~(~P) (Double Neg.)', latex: '\\sim(\\sim P)', plain: '~(~P)', twoVarOnly: false),
    (key: 'notQ', label: '~Q (Not Q)', latex: '\\sim Q', plain: '~Q', twoVarOnly: true),
    (key: 'and', label: 'P ∧ Q (P AND Q)', latex: 'P \\land Q', plain: 'P ∧ Q', twoVarOnly: true),
    (key: 'or', label: 'P ∨ Q (P OR Q)', latex: 'P \\lor Q', plain: 'P ∨ Q', twoVarOnly: true),
    (key: 'notAnd', label: '~(P ∧ Q)', latex: '\\sim(P \\land Q)', plain: '~(P ∧ Q)', twoVarOnly: true),
    (key: 'notOr', label: '~(P ∨ Q)', latex: '\\sim(P \\lor Q)', plain: '~(P ∨ Q)', twoVarOnly: true),
    (key: 'notP_and_notQ', label: '(~P) ∧ (~Q)', latex: '(\\sim P) \\land (\\sim Q)', plain: '(~P) ∧ (~Q)', twoVarOnly: true),
    (key: 'notP_or_notQ', label: '(~P) ∨ (~Q)', latex: '(\\sim P) \\lor (\\sim Q)', plain: '(~P) ∨ (~Q)', twoVarOnly: true),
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

  static bool _evalCol(String key, bool p, bool q) {
    switch (key) {
      case 'P':
        return p;
      case 'Q':
        return q;
      case 'notP':
        return !p;
      case 'doubleNotP':
        return !(!p);
      case 'notQ':
        return !q;
      case 'and':
        return p && q;
      case 'or':
        return p || q;
      case 'notAnd':
        return !(p && q);
      case 'notOr':
        return !(p || q);
      case 'notP_and_notQ':
        return (!p) && (!q);
      case 'notP_or_notQ':
        return (!p) || (!q);
      default:
        return p;
    }
  }

  static ({String latex, String plain, String meaning, String rule}) _colMeta(
      String key,
      String pTxt,
      String qTxt,
      ) {
    switch (key) {
      case 'P':
        return (
        latex: 'P',
        plain: 'P',
        meaning: '"$pTxt"',
        rule: 'Base statement column (filled half T, half F).',
        );
      case 'Q':
        return (
        latex: 'Q',
        plain: 'Q',
        meaning: '"$qTxt"',
        rule: 'Base statement column (alternating T, F, T, F).',
        );
      case 'notP':
        return (
        latex: '\\sim P',
        plain: '~P',
        meaning: 'Negation of P ("It is NOT true that $pTxt")',
        rule: '**Flip Rule:** Flip every value in column **\$P\$** (**T → F**, **F → T**).',
        );
      case 'doubleNotP':
        return (
        latex: '\\sim(\\sim P)',
        plain: '~(~P)',
        meaning: 'Negation of ~P ("Not (not P)")',
        rule: '**Double-Flip Rule:** Flip every value in column **\$\\sim P\$** a second time — watch it return right back to **\$P\$**!',
        );
      case 'notQ':
        return (
        latex: '\\sim Q',
        plain: '~Q',
        meaning: 'Negation of Q ("It is NOT true that $qTxt")',
        rule: '**Flip Rule:** Flip every value in column **\$Q\$** (**T → F**, **F → T**).',
        );
      case 'and':
        return (
        latex: 'P \\land Q',
        plain: 'P ∧ Q',
        meaning: '"$pTxt **AND** $qTxt"',
        rule: '**Strict AND Rule:** True (**T**) ONLY when **BOTH** \$P\$ and \$Q\$ are **T**! Every other row is **F**.',
        );
      case 'or':
        return (
        latex: 'P \\lor Q',
        plain: 'P ∨ Q',
        meaning: '"$pTxt **OR** $qTxt"',
        rule: '**Friendly OR Rule:** True (**T**) whenever **AT LEAST ONE** of \$P\$ or \$Q\$ is **T**! False (**F**) ONLY when BOTH are **F**.',
        );
      case 'notAnd':
        return (
        latex: '\\sim(P \\land Q)',
        plain: '~(P ∧ Q)',
        meaning: '"It is NOT true that (P AND Q)"',
        rule: '**Negate AND:** First evaluate \$P \\land Q\$, then flip every single row (**T → F**, **F → T**)!',
        );
      case 'notOr':
        return (
        latex: '\\sim(P \\lor Q)',
        plain: '~(P ∨ Q)',
        meaning: '"It is NOT true that (P OR Q)"',
        rule: '**Negate OR:** First evaluate \$P \\lor Q\$, then flip every single row (**T → F**, **F → T**)!',
        );
      case 'notP_and_notQ':
        return (
        latex: '(\\sim P) \\land (\\sim Q)',
        plain: '(~P) ∧ (~Q)',
        meaning: '"(Not P) **AND** (Not Q)"',
        rule: '**Strict AND on Flipped Columns:** True (**T**) ONLY when **BOTH** \$\\sim P\$ and \$\\sim Q\$ are **T**!',
        );
      default: // 'notP_or_notQ'
        return (
        latex: '(\\sim P) \\lor (\\sim Q)',
        plain: '(~P) ∨ (~Q)',
        meaning: '"(Not P) **OR** (Not Q)"',
        rule: '**Friendly OR on Flipped Columns:** True (**T**) whenever **AT LEAST ONE** of \$\\sim P\$ or \$\\sim Q\$ is **T**!',
        );
    }
  }

  /// Builds the exam-ready LaTeX Truth Table array.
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

  // ===========================================================================
  // MASTER SOLVER
  // ===========================================================================
  static TruthTableResult solve({
    required int varCount,
    required String pTextRaw,
    String qTextRaw = '',
    required List<String> selectedColKeys,
  }) {
    try {
      final int n = varCount == 2 ? 2 : 1;
      final String pTxt =
      pTextRaw.trim().isEmpty ? 'Statement P' : pTextRaw.trim();
      final String qTxt =
      qTextRaw.trim().isEmpty ? 'Statement Q' : qTextRaw.trim();

      // Filter selected derived columns valid for varCount
      final List<String> derived = [];
      for (final key in selectedColKeys) {
        final match = columnCatalog.where((c) => c.key == key);
        if (match.isEmpty) continue;
        if (n == 1 && match.first.twoVarOnly) continue;
        if (!derived.contains(key)) derived.add(key);
      }
      if (derived.isEmpty) {
        derived.add('notP');
      }

      // Ensure prerequisite intermediate columns are ordered logically for learning
      final List<String> allColKeys = n == 1
          ? ['P', ...derived]
          : ['P', 'Q', ...derived];

      final List<String> headersLaTeX = [];
      final List<String> headersPlain = [];
      for (final k in allColKeys) {
        final m = _colMeta(k, pTxt, qTxt);
        headersLaTeX.add(m.latex);
        headersPlain.add(m.plain);
      }

      // Generate base rows: 2^1 = 2 rows or 2^2 = 4 rows
      final List<({bool p, bool q})> baseInputs = n == 1
          ? const [(p: true, q: false), (p: false, q: false)]
          : const [
        (p: true, q: true),
        (p: true, q: false),
        (p: false, q: true),
        (p: false, q: false),
      ];

      final List<List<bool>> matrix = [];
      final List<String> scenarios = [];
      for (int r = 0; r < baseInputs.length; r++) {
        final inp = baseInputs[r];
        matrix.add(
          allColKeys.map((k) => _evalCol(k, inp.p, inp.q)).toList(),
        );
        if (n == 1) {
          scenarios.add(
            inp.p
                ? 'Row 1: "$pTxt" is TRUE (T)'
                : 'Row 2: "$pTxt" is FALSE (F)',
          );
        } else {
          scenarios.add(
            'Row ${r + 1}: P is ${inp.p ? 'T' : 'F'} and Q is ${inp.q ? 'T' : 'F'}',
          );
        }
      }

      final int rowCount = baseInputs.length;
      final String latexTable = _buildLatexArray(headersLaTeX, matrix);

      // -----------------------------------------------------------------------
      // DETECT LOGICAL EQUIVALENCES (Matching Columns!)
      // -----------------------------------------------------------------------
      final List<String> equivalences = [];
      for (int i = 0; i < allColKeys.length; i++) {
        for (int j = i + 1; j < allColKeys.length; j++) {
          bool identical = true;
          for (int r = 0; r < rowCount; r++) {
            if (matrix[r][i] != matrix[r][j]) {
              identical = false;
              break;
            }
          }
          if (identical) {
            equivalences.add('${headersLaTeX[i]} \\equiv ${headersLaTeX[j]}');
          }
        }
      }

      // -----------------------------------------------------------------------
      // BUILD ZERO-SKIPPED-STEP PEDAGOGICAL BREAKDOWN
      // -----------------------------------------------------------------------
      final List<TruthTableStep> steps = [];

      // Step 1: Golden Row Formula (2^n)
      steps.add(
        TruthTableStep(
          title: 'Step 1: Count Simple Statements (\$n = $n\$) & Calculate Number of Rows (\$2^n\$)',
          description:
          '• **Golden Row Formula:** With **\$$n\$** simple statement${n > 1 ? 's' : ''}, there are **\$2^$n = $rowCount\$** possible True/False combinations (rows)!\n'
              '• ${n == 1 ? 'Write **\$T\$** on Row 1 and **\$F\$** on Row 2 under column **\$P\$**.' : '**How to Fill Base Columns Without Missing Any Row:**\n  1. Under **\$P\$**, write half **T** then half **F** (**T, T, F, F**).\n  2. Under **\$Q\$**, alternate one by one (**T, F, T, F**).'}',
          mathLinesLaTeX: [
            'P : \\; \\text{${_esc(pTxt)}}',
            if (n == 2) 'Q : \\; \\text{${_esc(qTxt)}}',
            '\\text{Number of rows} = 2^$n = \\mathbf{$rowCount}',
          ],
        ),
      );

      // Step 2: Translate every derived column header into plain English
      final List<String> colMeaningLines = [];
      final StringBuffer meaningDesc = StringBuffer(
        '• Before filling in any **T** or **F**, make sure you know what every symbolic header means in plain English:\n',
      );
      for (final k in derived) {
        final m = _colMeta(k, pTxt, qTxt);
        meaningDesc.write('  • **\$${m.latex}\$**: ${m.meaning}\n');
        colMeaningLines.add('${m.latex} \\; \\longrightarrow \\; \\text{${_esc(m.plain)}}');
      }
      steps.add(
        TruthTableStep(
          title: 'Step 2: Understand What Every Derived Column Means',
          description: meaningDesc.toString().trim(),
          mathLinesLaTeX: colMeaningLines,
        ),
      );

      // Step 3+: Dedicated step for EACH derived column, walking row-by-row!
      int stepNo = 3;
      for (final k in derived) {
        final int colIdx = allColKeys.indexOf(k);
        final m = _colMeta(k, pTxt, qTxt);
        final List<String> rowWalkLines = [];
        for (int r = 0; r < rowCount; r++) {
          final bool pv = baseInputs[r].p;
          final bool qv = baseInputs[r].q;
          final bool res = matrix[r][colIdx];
          final String pC = pv ? 'T' : 'F';
          final String qC = qv ? 'T' : 'F';
          final String rC = res ? 'T' : 'F';

          if (n == 1) {
            rowWalkLines.add(
              '\\text{Row ${r + 1}: } P = $pC \\implies ${m.latex} = \\mathbf{$rC}',
            );
          } else {
            rowWalkLines.add(
              '\\text{Row ${r + 1}: } (P=$pC, \\; Q=$qC) \\implies ${m.latex} = \\mathbf{$rC}',
            );
          }
        }
        steps.add(
          TruthTableStep(
            title: 'Step $stepNo: Fill Column \$${m.latex}\$ Row-by-Row',
            description: '• ${m.rule}\n• Check every single row below:',
            mathLinesLaTeX: rowWalkLines,
          ),
        );
        stepNo++;
      }

      // Final Step: Complete Table + Logical Equivalence Discovery!
      final String eqNote = equivalences.isNotEmpty
          ? '• **Awesome Discovery (Logical Equivalence!):** Look closely at your finished table — these columns have the **EXACT SAME T/F pattern** on every single row: **\$${equivalences.join(', \\; ')}\$**! That proves they are **logically equivalent**!'
          : '• **Complete Check:** Every row has been filled systematically with zero skipped combinations. Compare the final column(s) with the colour-coded matrix above!';

      steps.add(
        TruthTableStep(
          title: 'Step $stepNo: Assemble the Complete Truth Table${equivalences.isNotEmpty ? ' & Spot Logical Equivalence!' : ''}',
          description: eqNote,
          mathLinesLaTeX: [
            latexTable,
            if (equivalences.isNotEmpty)
              '\\therefore \\; \\mathbf{${equivalences.join(', \\quad ')}}',
          ],
        ),
      );

      final String lastColHeader = headersLaTeX.last;
      final String lastColHeaderPlain = headersPlain.last;
      final String lastColSeq =
      matrix.map((r) => r.last ? 'T' : 'F').join(', ');

      final Map<String, String> finalAnswers = {
        'Statements (n)': 'n = $n \\; (2^$n = \\mathbf{$rowCount \\text{ rows}})',
        'Final Column ($lastColHeaderPlain)': '\\mathbf{[$lastColSeq]}',
        if (equivalences.isNotEmpty)
          'Logical Equivalence': '\\mathbf{${equivalences.first}}',
      };

      return TruthTableResult(
        varCount: n,
        finalAnswersLaTeX: finalAnswers,
        workingsLaTeX: [
          '\\textbf{Truth Table for } ${headersLaTeX.join(', \\; ')}',
          'P : \\; \\text{${_esc(pTxt)}}',
          if (n == 2) 'Q : \\; \\text{${_esc(qTxt)}}',
          '',
          latexTable,
          if (equivalences.isNotEmpty) '',
          if (equivalences.isNotEmpty)
            '\\textbf{Verified Equivalence: } \\mathbf{${equivalences.join(', \\quad ')}}',
        ],
        steps: steps,
        canvasData: TruthTableCanvasData(
          columnHeadersLaTeX: headersLaTeX,
          columnHeadersPlain: headersPlain,
          rows: matrix,
          rowScenarios: scenarios,
          headerLaTeX: '\\text{Truth Table: } ${headersLaTeX.join(' \\mid ')}',
          subHeaderLaTeX: equivalences.isNotEmpty
              ? '\\text{Equivalence Discovered: } \\mathbf{${equivalences.first}}'
              : 'n = $n \\implies 2^$n = $rowCount \\text{ rows (Green = True, Red = False)}',
          card1Title: 'Statements (n)',
          card1LaTeX: 'n = $n',
          card2Title: 'Total Rows (2ⁿ)',
          card2LaTeX: '\\mathbf{$rowCount}',
          card3Title: 'Columns',
          card3LaTeX: '${allColKeys.length}',
          bottomSummaryLaTeX: equivalences.isNotEmpty
              ? '\\therefore \\; \\mathbf{${equivalences.first}} \\; (\\text{Identical truth columns!})'
              : '\\text{Final column } $lastColHeader = \\mathbf{[$lastColSeq]}',
        ),
      );
    } catch (e) {
      return TruthTableResult.error(
        varCount: varCount,
        message: e is FormatException
            ? e.message
            : 'Please select at least one column to build your truth table.',
      );
    }
  }
}