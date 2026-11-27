import '../../../../../core/widgets/math_input_kit.dart';
import 'negation_statements_models.dart';

class NegationStatementsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<NegationPreset> examPresets = [
    NegationPreset(
      chipLabel: "Verb 'is': Owerri is in Nigeria",
      mode: 0,
      symbolLetter: "P",
      statementText: "Owerri is in Nigeria.",
    ),
    NegationPreset(
      chipLabel: "Verb 'has': Osogbo has an international airport",
      mode: 0,
      symbolLetter: "Q",
      statementText: "Osogbo has an international airport.",
    ),
    NegationPreset(
      chipLabel: "Quantifier Trap ('All'): All women are beautiful",
      mode: 0,
      symbolLetter: "S",
      statementText: "All women are beautiful.",
    ),
    NegationPreset(
      chipLabel: "Quantifier ('All'): All science students study Further Maths",
      mode: 0,
      symbolLetter: "P",
      statementText: "All the science students in SSS 1 study further mathematics.",
    ),
    NegationPreset(
      chipLabel: "WAEC Double Negative: y is not a perfect square",
      mode: 0,
      symbolLetter: "P",
      statementText: "y is not a perfect square.",
    ),
    NegationPreset(
      chipLabel: "Remove 'does not': Joy does not understand mathematics",
      mode: 0,
      symbolLetter: "P",
      statementText: "Joy does not understand mathematics.",
    ),
    NegationPreset(
      chipLabel: "Past Tense Verb: Femi studied Microbiology in the university",
      mode: 0,
      symbolLetter: "P",
      statementText: "Femi studied Microbiology in the university.",
    ),
    NegationPreset(
      chipLabel: "Inequality Complement (Number Line): x > 5",
      mode: 1,
      symbolLetter: "S",
      mathLhs: "x",
      mathOp: ">",
      mathRhs: "5",
    ),
    NegationPreset(
      chipLabel: "Linear Inequality: x + 1 ≥ 4",
      mode: 1,
      symbolLetter: "R",
      mathLhs: "x + 1",
      mathOp: "≥",
      mathRhs: "4",
    ),
    NegationPreset(
      chipLabel: "Not-Equal Flip: x + 2 ≠ 5 (if x = 3)",
      mode: 1,
      symbolLetter: "P",
      mathLhs: "x + 2",
      mathOp: "≠",
      mathRhs: "5",
      mathCondition: "if x = 3",
    ),
    NegationPreset(
      chipLabel: "Equality Flip: 3 + 7 = 8",
      mode: 1,
      symbolLetter: "Q",
      mathLhs: "3 + 7",
      mathOp: "=",
      mathRhs: "8",
    ),
    NegationPreset(
      chipLabel: "Avoid 'not' (Odd/Even): The product of their ages forms an odd number",
      mode: 0,
      symbolLetter: "P",
      statementText: "The product of their ages forms an odd number.",
      avoidNot: true,
    ),
    NegationPreset(
      chipLabel: "Avoid 'not' (Variable): The speed of the car is a variable",
      mode: 0,
      symbolLetter: "P",
      statementText: "The speed of the car is a variable.",
      avoidNot: true,
    ),
    NegationPreset(
      chipLabel: "Avoid 'not' (Absent): The principal was absent from the service",
      mode: 0,
      symbolLetter: "P",
      statementText: "The principal was absent from the valedictory service.",
      avoidNot: true,
    ),
    NegationPreset(
      chipLabel: "Avoid 'not' (Illegible): Tunde has illegible handwriting",
      mode: 0,
      symbolLetter: "P",
      statementText: "Tunde has illegible handwriting.",
      avoidNot: true,
    ),
    NegationPreset(
      chipLabel: "Avoid 'not' (Superlative Trap): She is the shortest girl in the class",
      mode: 0,
      symbolLetter: "P",
      statementText: "She is the shortest girl in the class.",
      avoidNot: true,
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

  static String _fmtNum(double v) {
    if (v.abs() < 1e-9) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    return v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static String _mathExprToTex(String raw) {
    return raw
        .trim()
        .replaceAll('×', ' \\times ')
        .replaceAll('*', ' \\times ')
        .replaceAll('÷', ' \\div ')
        .replaceAll('−', '-')
        .replaceAll('²', '^2')
        .replaceAll('³', '^3')
        .replaceAll('{', '\\{')
        .replaceAll('}', '\\}');
  }

  static String _opToTex(String op) {
    switch (op) {
      case '≠':
      case '!=':
        return '\\neq';
      case '≥':
      case '>=':
        return '\\ge';
      case '≤':
      case '<=':
        return '\\le';
      case '∈':
        return '\\in';
      case '∉':
        return '\\notin';
      default:
        return op;
    }
  }

  static String _opToWords(String op) {
    switch (op) {
      case '=':
        return 'is equal to';
      case '≠':
      case '!=':
        return 'is NOT equal to';
      case '>':
        return 'is strictly greater than';
      case '<':
        return 'is strictly less than';
      case '≥':
      case '>=':
        return 'is greater than OR equal to';
      case '≤':
      case '<=':
        return 'is less than OR equal to';
      case '∈':
        return 'is an element of';
      default:
        return 'is NOT an element of';
    }
  }

  static String _flipOp(String op) {
    switch (op) {
      case '=':
        return '≠';
      case '≠':
      case '!=':
        return '=';
      case '>':
        return '≤';
      case '<':
        return '≥';
      case '≥':
      case '>=':
        return '<';
      case '≤':
      case '<=':
        return '>';
      case '∈':
        return '∉';
      case '∉':
        return '∈';
      default:
        return '≠';
    }
  }

  /// Tries to reduce a simple linear inequality like `x > 5` or `x + 1 >= 4` or `2x - 2 < 6`
  /// to `x op boundary` so we can plot the exact Number-Line Complement Diagram!
  static ({String varSym, double boundary, String solvedOrig, String solvedNeg, String solveStepTex})?
  _trySolveLinearBoundary(String lhsRaw, String op, String rhsRaw) {
    if (!['>', '<', '≥', '≤'].contains(op)) return null;
    final String lhs = MathInputSanitizer.sanitize(lhsRaw).replaceAll(' ', '');
    final double? rVal = double.tryParse(MathInputSanitizer.sanitize(rhsRaw).trim());
    if (rVal == null) return null;

    // Pattern 1: plain variable e.g. "x"
    if (RegExp(r'^[a-zA-Z]$').hasMatch(lhs)) {
      final String flipped = _flipOp(op);
      return (
      varSym: lhs,
      boundary: rVal,
      solvedOrig: '$lhs $op ${_fmtNum(rVal)}',
      solvedNeg: '$lhs $flipped ${_fmtNum(rVal)}',
      solveStepTex: '',
      );
    }

    // Pattern 2: variable ± const e.g. "x+1" or "x-3"
    final Match? mAdd = RegExp(r'^([a-zA-Z])([+-])(\d+(?:\.\d+)?)$').firstMatch(lhs);
    if (mAdd != null) {
      final String v = mAdd.group(1)!;
      final String sgn = mAdd.group(2)!;
      final double c = double.parse(mAdd.group(3)!);
      final double bound = sgn == '+' ? (rVal - c) : (rVal + c);
      final String flipped = _flipOp(op);
      return (
      varSym: v,
      boundary: bound,
      solvedOrig: '$v $op ${_fmtNum(bound)}',
      solvedNeg: '$v $flipped ${_fmtNum(bound)}',
      solveStepTex:
      '$lhs ${_opToTex(op)} ${_fmtNum(rVal)} \\implies $v ${_opToTex(op)} ${_fmtNum(bound)} \\quad \\text{and} \\quad \\sim: \\; $v ${_opToTex(flipped)} ${_fmtNum(bound)}',
      );
    }

    // Pattern 3: a*x ± c e.g. "2x-4" (positive a)
    final Match? mLin = RegExp(r'^(\d+(?:\.\d+)?)([a-zA-Z])(?:([+-])(\d+(?:\.\d+)?))?$').firstMatch(lhs);
    if (mLin != null) {
      final double a = double.parse(mLin.group(1)!);
      final String v = mLin.group(2)!;
      final String? sgn = mLin.group(3);
      final double c = mLin.group(4) != null ? double.parse(mLin.group(4)!) : 0.0;
      if (a > 0) {
        final double rhsAdj = sgn == '+' ? (rVal - c) : (sgn == '-' ? (rVal + c) : rVal);
        final double bound = rhsAdj / a;
        final String flipped = _flipOp(op);
        return (
        varSym: v,
        boundary: bound,
        solvedOrig: '$v $op ${_fmtNum(bound)}',
        solvedNeg: '$v $flipped ${_fmtNum(bound)}',
        solveStepTex:
        '$lhs ${_opToTex(op)} ${_fmtNum(rVal)} \\implies $v ${_opToTex(op)} ${_fmtNum(bound)} \\quad \\text{and} \\quad \\sim: \\; $v ${_opToTex(flipped)} ${_fmtNum(bound)}',
        );
      }
    }

    return null;
  }

  // ===========================================================================
  // MODE 1: MATHEMATICAL RELATION & INEQUALITY NEGATION
  // ===========================================================================
  static NegationResult solveMathRelation({
    required String symbolLetterRaw,
    required String lhsRaw,
    required String opRaw,
    required String rhsRaw,
    String conditionRaw = '',
  }) {
    try {
      final String sym =
      symbolLetterRaw.trim().isEmpty ? 'P' : symbolLetterRaw.trim()[0];
      final String lhs = lhsRaw.trim();
      final String rhs = rhsRaw.trim();
      final String op = opRaw.trim().isEmpty ? '=' : opRaw.trim();
      final String cond = conditionRaw.trim();

      if (lhs.isEmpty || rhs.isEmpty) {
        throw const FormatException(
          'Please enter both the Left Side and Right Side of your mathematical statement.',
        );
      }

      final String negOp = _flipOp(op);
      final String lhsTex = _mathExprToTex(lhs);
      final String rhsTex = _mathExprToTex(rhs);
      final String opTex = _opToTex(op);
      final String negOpTex = _opToTex(negOp);
      final String condTex = cond.isEmpty ? '' : ', \\; \\text{${_esc(cond)}}';
      final String condPlain = cond.isEmpty ? '' : ', $cond';

      final String origMathTex = '$lhsTex $opTex $rhsTex$condTex';
      final String negMathTex = '$lhsTex $negOpTex $rhsTex$condTex';
      final String origPlain = '$lhs $op $rhs$condPlain';
      final String negPlain = '$lhs $negOp $rhs$condPlain';

      final bool isInequality = ['>', '<', '≥', '≤'].contains(op);
      final linearInfo = _trySolveLinearBoundary(lhs, op, rhs);

      // Step 2 explanation tailored to Inequalities vs Equalities vs Set Membership
      String trapTitle;
      String trapDesc;
      if (isInequality) {
        final bool origIncludes = op == '≥' || op == '≤';
        trapTitle = 'Step 2: Watch the Boundary-Number Trap! (Why \$$opTex\$ Flips to \$$negOpTex\$)';
        trapDesc = origIncludes
            ? '• **Why does \$$opTex\$ flip to \$$negOpTex\$ (and lose the equals bar)?**\n'
            '• Because **\$$opTex\$** ("${_opToWords(op)}") ALREADY includes equality (\$=\$), its opposite **MUST exclude equality** — leaving strict **\$$negOpTex\$** ("${_opToWords(negOp)}")!\n'
            '• Check on the number line: every single real number belongs to EITHER \$$sym\$ OR \$\\sim $sym\$, with **zero overlap and zero gaps**!'
            : '• **WATCH OUT (Classic Exam Trap!):** Students often wrongly flip **\$$opTex\$** to **\$${op == '>' ? '<' : '>'}\$**!\n'
            '• **Test the Boundary Number!** Ask: *"What happens when $lhs **EQUALS** $rhs?"* Is that allowed in \$$lhsTex $opTex $rhsTex\$? **NO!**\n'
            '• So the boundary number MUST belong to the negation **\$\\sim $sym\$**! That is why **\$$opTex\$** flips to **\$$negOpTex\$** ("${_opToWords(negOp)}")!';
      } else if (op == '=' || op == '≠') {
        trapTitle = 'Step 2: Flip the Equality Symbol (\$$opTex \\longleftrightarrow $negOpTex\$)';
        trapDesc = op == '='
            ? '• The opposite of **"equals (\$=\$)"** is simply **"does NOT equal (\$\\neq\$)"**.\n'
            '• Notice we do NOT change the numbers on either side — we only flip **\$=\$** to **\$\\neq\$**!'
            : '• **Double-Negative Rule!** Since the original statement ALREADY says **"is NOT equal to (\$\\neq\$)"**, negating it removes the "not" — flipping **\$\\neq\$** straight back to **\$=\$**!';
      } else {
        trapTitle = 'Step 2: Flip the Set Membership Symbol (\$$opTex \\longleftrightarrow $negOpTex\$)';
        trapDesc = op == '∈'
            ? '• The opposite of **"is a member of (\$\\in\$)"** is **"is NOT a member of (\$\\notin\$)"**!'
            : '• Since the statement ALREADY says **"is NOT a member of (\$\\notin\$)"**, negating it flips **\$\\notin\$** cleanly back to **\$\\in\$**!';
      }

      final String miniTruthTable =
          '\\begin{array}{|c|c|} \\hline '
          '\\textbf{$sym} & \\textbf{$sym\\text{ Negated } (\\sim $sym)} \\\\ \\hline '
          'T & F \\\\ \\hline '
          'F & T \\\\ \\hline '
          '\\end{array}';

      final List<NegationStep> steps = [
        NegationStep(
          title: 'Step 1: Label the Original Statement (\$$sym\$) & Spot Its Relation Symbol',
          description:
          '• In logic, we denote the negation of **\$$sym\$** as **\$\\sim $sym\$** (read *"not $sym"* — also written \$\\neg $sym\$ or \$${sym}\'\$).\n'
              '• In **\$$origMathTex\$**, the key relation symbol is **\$$opTex\$** (*"${_opToWords(op)}"*).',
          mathLinesLaTeX: ['$sym : \\; $origMathTex'],
        ),
        NegationStep(
          title: trapTitle,
          description: trapDesc,
          mathLinesLaTeX: [
            '$opTex \\quad \\xrightarrow{\\text{negate}} \\quad \\mathbf{$negOpTex}',
            if (linearInfo != null && linearInfo.solveStepTex.isNotEmpty)
              linearInfo.solveStepTex,
          ],
        ),
        NegationStep(
          title: 'Step 3: Write the Complete Negation (\$\\sim $sym\$) in Symbols & Words',
          description:
          '• Replacing **\$$opTex\$** with **\$$negOpTex\$** gives **\$\\sim $sym : \\; $negMathTex\$**.\n'
              '• **In Words:** *"$lhs ${_opToWords(negOp)} $rhs$condPlain"* (or *"It is false that $lhs ${_opToWords(op)} $rhs$condPlain"*).',
          mathLinesLaTeX: [
            '\\therefore \\; \\mathbf{\\sim $sym : \\; $negMathTex}',
            '\\text{In words: } \\text{${_esc('$lhs ${_opToWords(negOp)} $rhs$condPlain')}}',
          ],
        ),
        NegationStep(
          title: 'Step 4: Truth-Value Flip Check',
          description:
          '• Whenever **\$$sym\$** is **True (\$T\$)**, **\$\\sim $sym\$** MUST be **False (\$F\$)** — and whenever **\$$sym\$** is **False (\$F\$)**, **\$\\sim $sym\$** MUST be **True (\$T\$)**!',
          mathLinesLaTeX: [miniTruthTable],
        ),
      ];

      final bool canShowLine = linearInfo != null;
      return NegationResult(
        mode: 1,
        finalAnswersLaTeX: {
          'Original ($sym)': origMathTex,
          'Flipped Symbol': '$opTex \\longrightarrow \\mathbf{$negOpTex}',
          'Negation (~$sym)': '\\mathbf{\\sim $sym : \\; $negMathTex}',
        },
        workingsLaTeX: [
          '\\textbf{Given Statement: } $sym : \\; $origMathTex',
          '',
          '\\text{Rule: Negation of } ($opTex) \\text{ is } ($negOpTex)',
          if (linearInfo != null && linearInfo.solveStepTex.isNotEmpty)
            linearInfo.solveStepTex,
          '\\therefore \\; \\mathbf{\\sim $sym : \\; $negMathTex}',
          '\\text{Prefix form: It is false that } $origMathTex',
        ],
        steps: steps,
        canvasData: NegationCanvasData(
          showNumberLine: canShowLine,
          boundaryValue: linearInfo?.boundary ?? 0.0,
          varSymbol: linearInfo?.varSym ?? 'x',
          origInequalityPlain: linearInfo?.solvedOrig ?? origPlain,
          negInequalityPlain: linearInfo?.solvedNeg ?? negPlain,
          origShadeRight: op == '>' || op == '≥',
          origIncludeBoundary: op == '≥' || op == '≤',
          symbolLetter: sym,
          origStatementPlain: origPlain,
          negStatementPlain: negPlain,
          ruleBadgePlain: 'Flip $op  →  $negOp',
          origTruthCode: 'T / F',
          negTruthCode: 'F / T',
          headerLaTeX: canShowLine
              ? '\\text{Number-Line Complement: } $sym : $origMathTex \\; \\text{vs} \\; \\sim $sym : $negMathTex'
              : '\\text{Negation Mirror: } $sym : $origMathTex',
          subHeaderLaTeX:
          '\\text{Flip } $opTex \\longrightarrow $negOpTex \\quad \\implies \\quad \\mathbf{\\sim $sym : \\; $negMathTex}',
          card1Title: 'Original ($sym)',
          card1LaTeX: origMathTex,
          card2Title: 'Symbol Flip',
          card2LaTeX: '$opTex \\to \\mathbf{$negOpTex}',
          card3Title: 'Negation (~$sym)',
          card3LaTeX: '\\mathbf{$negMathTex}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\sim $sym : \\; $negMathTex}',
        ),
      );
    } catch (e) {
      return NegationResult.error(
        mode: 1,
        message: e is FormatException
            ? e.message
            : 'Please check your mathematical relation and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: ENGLISH / VERBAL STATEMENT NEGATION (Standard, Quantifiers, Avoid-'Not')
  // ===========================================================================
  static NegationResult solveVerbalStatement({
    required String symbolLetterRaw,
    required String statementRaw,
    bool avoidNot = false,
  }) {
    try {
      final String sym =
      symbolLetterRaw.trim().isEmpty ? 'P' : symbolLetterRaw.trim()[0];
      String stmt = statementRaw.trim();
      if (stmt.isEmpty) {
        throw const FormatException(
          'Please enter a statement to negate (e.g. "Owerri is in Nigeria." or "All women are beautiful.").',
        );
      }

      final bool hadPeriod = stmt.endsWith('.');
      final String core = hadPeriod ? stmt.substring(0, stmt.length - 1).trim() : stmt;
      final String low = core.toLowerCase();

      // Auto-detect word inequalities like "the set of numbers greater than 5" or "8 is greater than 15"
      if (low.contains('greater than') ||
          low.contains('less than') ||
          low.contains('is equal to')) {
        final Match? setGt = RegExp(
          r'^(?:the\s+)?set\s+of\s+(?:all\s+)?numbers\s+(greater than|less than|greater than or equal to|less than or equal to)\s+(-?\d+(?:\.\d+)?)$',
        ).firstMatch(low);
        if (setGt != null) {
          final String phrase = setGt.group(1)!;
          final String numStr = setGt.group(2)!;
          final String op = phrase == 'greater than'
              ? '>'
              : (phrase == 'less than'
              ? '<'
              : (phrase == 'greater than or equal to' ? '≥' : '≤'));
          return solveMathRelation(
            symbolLetterRaw: sym,
            lhsRaw: 'x',
            opRaw: op,
            rhsRaw: numStr,
          );
        }
      }

      late String naturalNeg;
      late String ruleCategory;
      late String trapTitle;
      late String trapDesc;
      String? bonusAltForm;
      String origTruth = 'T / F';
      String negTruth = 'F / T';

      // Quick truth-value lookup for well-known factual textbook statements
      if (low == 'owerri is in nigeria' ||
          low == 'abuja is the capital of nigeria' ||
          low == '3 + 2 is equal to 5') {
        origTruth = 'T';
        negTruth = 'F';
      } else if (low == 'port harcourt is the capital of nigeria' ||
          low == 'abuja is the capital of ghana' ||
          low == '8 is greater than 15') {
        origTruth = 'F';
        negTruth = 'T';
      }

      // -----------------------------------------------------------------------
      // RULE A: AVOID THE WORD "NOT" (Antonyms / Opposite Mathematical Concepts)
      // -----------------------------------------------------------------------
      if (avoidNot) {
        final List<({RegExp pat, String rep, String fromWord, String toWord, String note})>
        antonyms = [
          (
          pat: RegExp(r'\ban\s+odd\b', caseSensitive: false),
          rep: 'an even',
          fromWord: 'an odd',
          toWord: 'an even',
          note: 'Every whole number is EITHER **odd** OR **even** (never both!). So replacing *"odd"* with *"even"* gives an exact logical negation without using *"not"*!',
          ),
          (
          pat: RegExp(r'\ban\s+even\b', caseSensitive: false),
          rep: 'an odd',
          fromWord: 'an even',
          toWord: 'an odd',
          note: 'Every whole number is EITHER **even** OR **odd**, so replacing *"even"* with *"odd"* negates the statement cleanly!',
          ),
          (
          pat: RegExp(r'\ba\s+variable\b', caseSensitive: false),
          rep: 'a constant',
          fromWord: 'a variable',
          toWord: 'a constant',
          note: 'In mathematics & physics, a quantity is EITHER changing (**a variable**) OR unchanging (**a constant**)!',
          ),
          (
          pat: RegExp(r'\ba\s+constant\b', caseSensitive: false),
          rep: 'a variable',
          fromWord: 'a constant',
          toWord: 'a variable',
          note: 'The opposite of staying fixed (**a constant**) is changing (**a variable**)!',
          ),
          (
          pat: RegExp(r'\babsent\s+from\b', caseSensitive: false),
          rep: 'present at',
          fromWord: 'absent from',
          toWord: 'present at',
          note: 'You are EITHER **absent from** an event OR **present at** it — swapping *"absent from"* to *"present at"* negates the statement cleanly without *"not"*!',
          ),
          (
          pat: RegExp(r'\bpresent\s+at\b', caseSensitive: false),
          rep: 'absent from',
          fromWord: 'present at',
          toWord: 'absent from',
          note: 'The exact opposite of **present at** is **absent from**!',
          ),
          (
          pat: RegExp(r'\billegible\b', caseSensitive: false),
          rep: 'legible',
          fromWord: 'illegible',
          toWord: 'legible',
          note: 'The prefix **"il-"** means *"not"*. Removing it turns **illegible** (unreadable) into **legible** (readable)!',
          ),
          (
          pat: RegExp(r'\blegible\b', caseSensitive: false),
          rep: 'illegible',
          fromWord: 'legible',
          toWord: 'illegible',
          note: 'Adding the opposite prefix turns **legible** into **illegible**!',
          ),
          (
          pat: RegExp(r'\ba\s+bad\b', caseSensitive: false),
          rep: 'a good',
          fromWord: 'a bad',
          toWord: 'a good',
          note: 'In textbook exercises avoiding *"not"*, *"bad"* is replaced by its direct opposite **"good"**.',
          ),
          (
          pat: RegExp(r'\bin\s+a\s+bad\s+state\b', caseSensitive: false),
          rep: 'in a good state',
          fromWord: 'in a bad state',
          toWord: 'in a good state',
          note: 'Replacing **"bad state"** with **"good state"** avoids the word *"not"* as requested.',
          ),
          (
          pat: RegExp(r'\ban\s+ugly\b', caseSensitive: false),
          rep: 'a handsome',
          fromWord: 'an ugly',
          toWord: 'a handsome',
          note: 'Replacing **"an ugly"** with **"a handsome"** (or *"an attractive"*) avoids the word *"not"* as requested.',
          ),
          (
          pat: RegExp(r'\bthe\s+shortest\b', caseSensitive: false),
          rep: 'taller than at least one',
          fromWord: 'the shortest',
          toWord: 'taller than at least one',
          note: '**WATCH OUT (Superlative Trap!):** The true logical opposite of *"the shortest girl in the class"* is **NOT** *"the tallest girl"* (she could be middle height!). Saying she is **"taller than at least one other girl in the class"** avoids *"not"* AND stays 100% logically exact!',
          ),
          (
          pat: RegExp(r'\bthe\s+least\s+mark\b', caseSensitive: false),
          rep: 'a mark higher than the least mark',
          fromWord: 'the least mark',
          toWord: 'a mark higher than the least mark',
          note: '**WATCH OUT (Superlative Trap!):** The true logical opposite of *"obtained the least mark"* is **NOT** *"obtained the highest mark"* (he could have scored in the middle!). Writing **"obtained a mark higher than the least mark"** avoids *"not"* AND is 100% logically accurate!',
          ),
        ];

        bool matchedAntonym = false;
        for (final ant in antonyms) {
          if (ant.pat.hasMatch(core)) {
            naturalNeg = core.replaceFirst(ant.pat, ant.rep);
            // Fix tiny grammar quirk if "taller than at least one girl"
            naturalNeg = naturalNeg.replaceAll(
              'taller than at least one girl',
              'taller than at least one other girl',
            );
            ruleCategory = 'Negation Without "Not" (Opposite Concept)';
            trapTitle = 'Step 2: Swap "${ant.fromWord}" With Its Opposite "${ant.toWord}"';
            trapDesc = '• ${ant.note}';
            bonusAltForm = 'It is false that ${core[0].toLowerCase()}${core.substring(1)}.';
            matchedAntonym = true;
            break;
          }
        }

        if (!matchedAntonym) {
          // Fallback to standard negation + explain
          final std = _standardVerbNegation(core);
          naturalNeg = std.negated;
          ruleCategory = std.ruleName;
          trapTitle = std.trapTitle;
          trapDesc =
          '${std.trapDesc}\n• *(Note: No single-word antonym was detected, so we used the clean standard negation form and prefix form!)*';
          bonusAltForm = 'It is false that ${core[0].toLowerCase()}${core.substring(1)}.';
        }
      } else {
        final std = _standardVerbNegation(core);
        naturalNeg = std.negated;
        ruleCategory = std.ruleName;
        trapTitle = std.trapTitle;
        trapDesc = std.trapDesc;
        bonusAltForm = std.bonusAlt;
      }

      if (!naturalNeg.endsWith('.')) naturalNeg = '$naturalNeg.';
      final String origFull = '$core.';
      final String prefixForm =
          'It is false that ${core[0].toLowerCase()}${core.substring(1)}.';

      final String miniTruthTable =
          '\\begin{array}{|c|c|} \\hline '
          '\\textbf{$sym} & \\textbf{\\sim $sym} \\\\ \\hline '
          'T & F \\\\ \\hline '
          'F & T \\\\ \\hline '
          '\\end{array}';

      final List<NegationStep> steps = [
        NegationStep(
          title: 'Step 1: Read the Original Statement (\$$sym\$) & Spot Its Key Words',
          description:
          '• **Goal:** Form the **negation** **\$\\sim $sym\$** (read *"not $sym"*), which always has the **exact opposite truth value** of **\$$sym\$**!\n'
              '• Check carefully for: **quantifiers** (*All / Every*), an **existing "not"** (double-negative trap!), or the **main verb** (*is, was, has, studied, ...*).',
          mathLinesLaTeX: ['$sym : \\; \\text{${_esc(origFull)}}'],
        ),
        NegationStep(
          title: trapTitle,
          description: trapDesc,
          mathLinesLaTeX: [
            '\\text{Rule Applied: } \\mathbf{\\text{${_esc(ruleCategory)}}}',
          ],
        ),
        NegationStep(
          title: 'Step 3: Write the Complete Negation (\$\\sim $sym\$)',
          description:
          '• **Natural Classroom Form:** **"$naturalNeg"**\n'
              '${bonusAltForm != null ? '• **Alternative Valid Form:** *"$bonusAltForm"*\n' : ''}'
              '• **Universal Prefix Form (Always Valid in Exams!):** *"$prefixForm"*',
          mathLinesLaTeX: [
            '\\therefore \\; \\mathbf{\\sim $sym : \\; \\text{${_esc(naturalNeg)}}}',
            if (bonusAltForm != null)
              '\\text{Or: } \\text{${_esc(bonusAltForm)}}',
          ],
        ),
        NegationStep(
          title: 'Step 4: Truth-Value Flip Verification',
          description:
          '• Remember the golden law of negation: if **\$$sym\$** is **True (\$T\$)**, then **\$\\sim $sym\$** is **False (\$F\$)**; if **\$$sym\$** is **False (\$F\$)**, then **\$\\sim $sym\$** is **True (\$T\$)**!',
          mathLinesLaTeX: [miniTruthTable],
        ),
      ];

      return NegationResult(
        mode: 0,
        finalAnswersLaTeX: {
          'Rule Used': '\\text{${_esc(ruleCategory)}}',
          'Negation (~$sym)': '\\mathbf{\\sim $sym : \\; \\text{${_esc(naturalNeg)}}}',
          'Universal Prefix Form': '\\text{${_esc(prefixForm)}}',
        },
        workingsLaTeX: [
          '\\textbf{Given Statement: } $sym : \\; \\text{${_esc(origFull)}}',
          '',
          '\\text{Rule: } \\text{${_esc(ruleCategory)}}',
          '\\therefore \\; \\mathbf{\\sim $sym : \\; \\text{${_esc(naturalNeg)}}}',
          if (bonusAltForm != null)
            '\\text{Alternative form: } \\text{${_esc(bonusAltForm)}}',
          '\\text{Prefix form: } \\text{${_esc(prefixForm)}}',
        ],
        steps: steps,
        canvasData: NegationCanvasData(
          showNumberLine: false,
          symbolLetter: sym,
          origStatementPlain: origFull,
          negStatementPlain: naturalNeg,
          ruleBadgePlain: ruleCategory,
          origTruthCode: origTruth,
          negTruthCode: negTruth,
          headerLaTeX: '\\text{Truth-Flip Negation Mirror (} $sym \\longleftrightarrow \\sim $sym \\text{)}',
          subHeaderLaTeX: '\\text{Rule: ${_esc(ruleCategory)}}',
          card1Title: 'Symbol',
          card1LaTeX: '\\sim $sym \\; (\\text{or } ${sym}\' )',
          card2Title: 'Truth Flip',
          card2LaTeX: '$origTruth \\longrightarrow \\mathbf{$negTruth}',
          card3Title: 'Category',
          card3LaTeX: '\\text{${_esc(ruleCategory.split('(').first.trim())}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\sim $sym : \\; \\text{${_esc(naturalNeg)}}}',
        ),
      );
    } catch (e) {
      return NegationResult.error(
        mode: 0,
        message: e is FormatException
            ? e.message
            : 'Please enter a clear logical statement to negate.',
      );
    }
  }

  /// Deterministic English negation engine covering:
  /// 1. Quantifiers ("All ..." / "Every ...")
  /// 2. Double-negative removal ("is not", "does not", "did not", "cannot")
  /// 3. Auxiliary verbs ("is", "are", "was", "were", "can", "will")
  /// 4. "has" / "have"
  /// 5. Past tense ("studied") & Present simple verbs ("older than", etc.)
  static ({
  String negated,
  String ruleName,
  String trapTitle,
  String trapDesc,
  String? bonusAlt,
  }) _standardVerbNegation(String core) {
    final String low = core.toLowerCase();

    // 1. QUANTIFIER NEGATION: "All ..." or "Every ..."
    if (low.startsWith('all ') || low.startsWith('every ')) {
      final String loweredRest = '${core[0].toLowerCase()}${core.substring(1)}';
      final String neg = 'Not $loweredRest';
      String? someForm;
      if (low.startsWith('all ') && RegExp(r'\bare\b', caseSensitive: false).hasMatch(core)) {
        someForm =
        'Some ${core.substring(4).replaceFirst(RegExp(r'\bare\b', caseSensitive: false), 'are not')}.';
      } else if (low.startsWith('all the ')) {
        someForm = 'Some of the ${core.substring(8)} (do not).';
      }
      return (
      negated: neg,
      ruleName: 'Quantifier Negation (All / Every)',
      trapTitle: 'Step 2: Watch the "All" Trap! (Never Change "All" to "No"!)',
      trapDesc:
      '• **WATCH OUT (Most Common WAEC Trap!):** Students often wrongly change *"All ..."* to *"No ..."*!\n'
          '• **Why is "No..." WRONG?** Imagine a class of 30 students. If even **ONE** student disagrees, *"All students..."* is already FALSE! You don\'t need ALL 30 to disagree!\n'
          '• Therefore, the exact logical negation of **"All ..."** is **"Not all ..."** (or **"Some ... are not ..."**)!',
      bonusAlt: someForm,
      );
    }

    // 2. DOUBLE-NEGATIVE REMOVAL: "does not <verb>"
    final Match? doesNot =
    RegExp(r'\bdoes not\s+([a-zA-Z]+)\b', caseSensitive: false).firstMatch(core);
    if (doesNot != null) {
      final String baseVerb = doesNot.group(1)!;
      final String thirdPerson = baseVerb.endsWith('s') ||
          baseVerb.endsWith('sh') ||
          baseVerb.endsWith('ch') ||
          baseVerb.endsWith('x')
          ? '${baseVerb}es'
          : (baseVerb == 'have' ? 'has' : '${baseVerb}s');
      final String neg = core.replaceFirst(doesNot.group(0)!, thirdPerson);
      return (
      negated: neg,
      ruleName: 'Double-Negative Removal ("does not")',
      trapTitle: 'Step 2: Catch the Double Negative — Remove "does not"!',
      trapDesc:
      '• **WATCH OUT!** This statement ALREADY contains **"does not"**!\n'
          '• Just like **\$-(-5) = +5\$** in algebra, negating a negative statement turns it **POSITIVE**!\n'
          '• Remove **"does not"** and restore the verb **"$baseVerb"** to **"$thirdPerson"**!',
      bonusAlt: null,
      );
    }

    // 3. DOUBLE-NEGATIVE REMOVAL: "is not", "are not", "was not", "were not", "cannot"
    final Match? auxNot = RegExp(
      r'\b(is|are|was|were|will|can|should|would|has|have)\s+not\b',
      caseSensitive: false,
    ).firstMatch(core);
    if (auxNot != null) {
      final String aux = auxNot.group(1)!;
      final String neg = core.replaceFirst(auxNot.group(0)!, aux);
      return (
      negated: neg,
      ruleName: 'Double-Negative Removal ("$aux not")',
      trapTitle: 'Step 2: Catch the Double Negative — Remove "not"!',
      trapDesc:
      '• **WAEC Favorite Trap!** Notice the statement ALREADY contains **"$aux not"**!\n'
          '• Never write *"$aux not not"*! Removing the word **"not"** cleanly flips the statement from negative back to positive!',
      bonusAlt: null,
      );
    }

    // 4. AUXILIARY VERBS: "is", "are", "was", "were", "will", "can" -> insert "not" right after!
    final Match? aux = RegExp(
      r'\b(is|are|was|were|will|can|shall|should|would)\b',
      caseSensitive: false,
    ).firstMatch(core);
    if (aux != null) {
      final String verb = aux.group(1)!;
      final String neg = core.replaceFirst(
        RegExp('\\b$verb\\b', caseSensitive: false),
        '$verb not',
      );
      return (
      negated: neg,
      ruleName: 'Auxiliary Verb Insertion ("$verb not")',
      trapTitle: 'Step 2: Spot the Helping Verb "$verb" & Insert "not" Right After It',
      trapDesc:
      '• When a statement contains a helping/linking verb (**is, are, was, were, can, will**), forming the negation is super clean: simply insert **"not"** immediately after **"$verb"** → **"$verb not"**!',
      bonusAlt: null,
      );
    }

    // 5. MAIN VERB "has" / "have" -> "does not have" / "do not have"
    if (RegExp(r'\bhas\b', caseSensitive: false).hasMatch(core)) {
      final String neg = core.replaceFirst(
        RegExp(r'\bhas\b', caseSensitive: false),
        'does not have',
      );
      return (
      negated: neg,
      ruleName: 'Main Verb Negation ("has" → "does not have")',
      trapTitle: 'Step 2: Change "has" to "does not have" (Watch Grammar!)',
      trapDesc:
      '• **Grammar Tip:** In *"Osogbo has an airport"*, **"has"** is a main verb showing possession (not a helping verb).\n'
          '• Instead of writing awkward *"has not"*, proper English negation changes **"has"** to **"does not have"**!',
      bonusAlt: null,
      );
    }
    if (RegExp(r'\bhave\b', caseSensitive: false).hasMatch(core)) {
      final String neg = core.replaceFirst(
        RegExp(r'\bhave\b', caseSensitive: false),
        'do not have',
      );
      return (
      negated: neg,
      ruleName: 'Main Verb Negation ("have" → "do not have")',
      trapTitle: 'Step 2: Change "have" to "do not have"',
      trapDesc:
      '• Replace the possession verb **"have"** with **"do not have"** to form a crisp, grammatical negation!',
      bonusAlt: null,
      );
    }

    // 6. PAST TENSE VERBS (e.g. "studied" -> "did not study", "went" -> "did not go", "-ed" -> "did not ...")
    if (RegExp(r'\bstudied\b', caseSensitive: false).hasMatch(core)) {
      final String neg = core.replaceFirst(
        RegExp(r'\bstudied\b', caseSensitive: false),
        'did not study',
      );
      return (
      negated: neg,
      ruleName: 'Past Tense Verb Negation ("did not ...")',
      trapTitle: 'Step 2: Negate the Past Tense Verb ("studied" → "did not study")',
      trapDesc:
      '• **Watch Out (Past Tense Rule!):** When a sentence is in the past tense (**"studied"**), insert **"did not"** AND change the verb back to its base form (**"study"** — NOT *"did not studied"*!).',
      bonusAlt: null,
      );
    }
    final Match? edVerb = RegExp(r'\b([a-zA-Z]{3,})ed\b').firstMatch(core);
    if (edVerb != null) {
      final String full = edVerb.group(0)!;
      final String stem = edVerb.group(1)!;
      final String base = stem.endsWith('i')
          ? '${stem.substring(0, stem.length - 1)}y'
          : stem;
      final String neg = core.replaceFirst(full, 'did not $base');
      return (
      negated: neg,
      ruleName: 'Past Tense Verb Negation ("did not ...")',
      trapTitle: 'Step 2: Negate the Past Tense Verb ("$full" → "did not $base")',
      trapDesc:
      '• For a past-tense action verb, place **"did not"** before the base form of the verb!',
      bonusAlt: null,
      );
    }

    // 7. UNIVERSAL SAFE FALLBACK: "It is not true that ..."
    final String lowered = '${core[0].toLowerCase()}${core.substring(1)}';
    return (
    negated: 'It is not true that $lowered',
    ruleName: 'Universal Prefix Negation',
    trapTitle: 'Step 2: Apply the Universal Negation Prefix ("It is not true that...")',
    trapDesc:
    '• **Universal Exam Lifesaver:** Putting **"It is false that..."** or **"It is not true that..."** in front of ANY simple statement ALWAYS produces a 100% logically valid negation!',
    bonusAlt: null,
    );
  }
}