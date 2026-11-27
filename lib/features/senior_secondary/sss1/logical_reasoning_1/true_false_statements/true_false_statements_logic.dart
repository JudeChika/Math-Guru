import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'true_false_statements_models.dart';

/// Private recursive-descent BODMAS parser class so mutually recursive
/// `parseExpr`, `parseTerm`, `parsePow`, and `parseUnary` methods are always in scope.
class _TfBodmasParser {
  final String s;
  int pos = 0;

  _TfBodmasParser(this.s);

  double parseExpr() {
    double v = parseTerm();
    while (pos < s.length && (s[pos] == '+' || s[pos] == '-')) {
      final String op = s[pos++];
      final double r = parseTerm();
      v = op == '+' ? v + r : v - r;
    }
    return v;
  }

  double parseTerm() {
    double v = parsePow();
    while (pos < s.length && (s[pos] == '*' || s[pos] == '/')) {
      final String op = s[pos++];
      final double r = parsePow();
      if (op == '/' && r == 0) {
        throw const FormatException('Cannot divide by zero.');
      }
      v = op == '*' ? v * r : v / r;
    }
    return v;
  }

  double parsePow() {
    double v = parseUnary();
    if (pos < s.length && s[pos] == '^') {
      pos++;
      v = math.pow(v, parsePow()).toDouble();
    }
    return v;
  }

  double parseUnary() {
    if (pos < s.length && s[pos] == '+') {
      pos++;
      return parseUnary();
    }
    if (pos < s.length && s[pos] == '-') {
      pos++;
      return -parseUnary();
    }
    if (pos < s.length && s[pos] == '(') {
      pos++;
      final double v = parseExpr();
      if (pos >= s.length || s[pos] != ')') {
        throw const FormatException('Mismatched bracket.');
      }
      pos++;
      return v;
    }
    final int start = pos;
    while (pos < s.length && RegExp(r'[0-9\.]').hasMatch(s[pos])) {
      pos++;
    }
    if (start == pos) throw const FormatException('Invalid number.');
    return double.parse(s.substring(start, pos));
  }
}

class TrueFalseStatementsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<TrueFalsePreset> examPresets = [
    TrueFalsePreset(
      chipLabel: "Arithmetic: 3 × 7 = 20",
      shapeType: 0,
      f1: "3 × 7",
      opKey: "=",
      f2: "20",
    ),
    TrueFalsePreset(
      chipLabel: "Inequality: 34 > 5 × 7",
      shapeType: 0,
      f1: "34",
      opKey: ">",
      f2: "5 × 7",
    ),
    TrueFalsePreset(
      chipLabel: "Greater-or-Equal: 2 + 5 ≥ 7",
      shapeType: 0,
      f1: "2 + 5",
      opKey: "≥",
      f2: "7",
    ),
    TrueFalsePreset(
      chipLabel: "Prime Check: 51 is a prime number",
      shapeType: 1,
      f1: "51",
      opKey: "prime",
    ),
    TrueFalsePreset(
      chipLabel: "Multiple Check: 85 is a multiple of 7",
      shapeType: 1,
      f1: "85",
      opKey: "multiple",
      f2: "7",
    ),
    TrueFalsePreset(
      chipLabel: "Factor Check: 17 is a factor of 51",
      shapeType: 1,
      f1: "17",
      opKey: "factor",
      f2: "51",
    ),
    TrueFalsePreset(
      chipLabel: "Roman Numerals: 1974 is MCMLXXIV",
      shapeType: 2,
      f1: "1974",
      f2: "MCMLXXIV",
    ),
    TrueFalsePreset(
      chipLabel: "Set Membership: 3 ∈ {2, 4, 6, 8}",
      shapeType: 3,
      f1: "3",
      opKey: "in",
      f2: "2, 4, 6, 8",
    ),
    TrueFalsePreset(
      chipLabel: "Trig Check (False): If tan θ = 3/5, then sin θ = 4/5",
      shapeType: 4,
      f1: "3",
      f2: "5",
      f3: "4",
      f4: "5",
      opKey: "sin",
    ),
    TrueFalsePreset(
      chipLabel: "Trig Check (True): If tan θ = 3/4, then sin θ = 3/5",
      shapeType: 4,
      f1: "3",
      f2: "4",
      f3: "3",
      f4: "5",
      opKey: "sin",
    ),
    TrueFalsePreset(
      chipLabel: "Compound AND: Accra is in Ghana AND Lagos is in Nigeria",
      shapeType: 5,
      f1: "Accra is in Ghana",
      opKey: "AND",
      f2: "Lagos is in Nigeria",
    ),
    TrueFalsePreset(
      chipLabel: "Compound OR: 3 + 8 = 12 OR 4 is an odd number",
      shapeType: 5,
      f1: "3 + 8 = 12",
      opKey: "OR",
      f2: "4 is an odd number",
    ),
    TrueFalsePreset(
      chipLabel: "Compound OR (True): 3 + 8 = 11 OR 3 is an even number",
      shapeType: 5,
      f1: "3 + 8 = 11",
      opKey: "OR",
      f2: "3 is an even number",
    ),
    TrueFalsePreset(
      chipLabel: "Algebra Trap: (x − y)² = (x − y)(x + y)",
      shapeType: 6,
      opKey: "alg_diff_sq",
    ),
    TrueFalsePreset(
      chipLabel: "Geometry: A square is a rectangle",
      shapeType: 6,
      opKey: "geo_square_rect",
    ),
    TrueFalsePreset(
      chipLabel: "Geometry: A scalene triangle has only two sides equal",
      shapeType: 6,
      opKey: "geo_scalene",
    ),
    TrueFalsePreset(
      chipLabel: "Calendar: There are 31 days in April",
      shapeType: 6,
      opKey: "cal_april",
    ),
    TrueFalsePreset(
      chipLabel: "Prime Counterexample: Prime numbers are not even numbers",
      shapeType: 6,
      opKey: "num_prime_even",
    ),
  ];

  static const List<({String key, String label})> knowledgeOptions = [
    (key: 'geo_square_rect', label: 'A square is a rectangle.'),
    (key: 'geo_trap_rect', label: 'A trapezium is a rectangle.'),
    (key: 'geo_circle_rad', label: 'Every circle has a radius.'),
    (key: 'cal_april', label: 'There are 31 days in April.'),
    (key: 'num_prime_even', label: 'Prime numbers are not even numbers.'),
    (key: 'geo_scalene', label: 'A scalene triangle has only two sides equal.'),
    (key: 'geo_equilateral', label: 'An equilateral triangle has all its angles equal.'),
    (key: 'geo_angles_deg', label: 'Angles can be measured in degrees.'),
    (key: 'alg_diff_sq', label: '(x − y)² = (x − y)(x + y).'),
    (key: 'geo_kite_adj', label: 'The pair of adjacent sides are equal in a kite.'),
    (key: 'geo_rhombus_opp', label: 'The opposite angles of a rhombus are equal.'),
  ];

  static String _fmt(double v, {int maxDec = 3}) {
    if (v.abs() < 1e-9) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static String _esc(String s) {
    return s
        .replaceAll('\\', '')
        .replaceAll('{', '\\{')
        .replaceAll('}', '\\}')
        .replaceAll('%', '\\%')
        .replaceAll('&', '\\&')
        .replaceAll('_', '\\_');
  }

  /// Safe BODMAS recursive-descent arithmetic evaluator.
  static double? _evalArithmetic(String raw) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(' ', '');
    if (s.isEmpty) return null;
    if (!RegExp(r'^[0-9\+\-\*/\.\(\)\^]+$').hasMatch(s)) return null;
    try {
      final _TfBodmasParser parser = _TfBodmasParser(s);
      final double res = parser.parseExpr();
      if (parser.pos != s.length || res.isNaN || res.isInfinite) return null;
      return res;
    } catch (_) {
      return null;
    }
  }

  static String _arithToTex(String raw) {
    return raw
        .trim()
        .replaceAll('*', ' \\times ')
        .replaceAll('×', ' \\times ')
        .replaceAll('÷', ' \\div ')
        .replaceAll('−', '-')
        .replaceAll('²', '^2')
        .replaceAll('³', '^3');
  }

  static String _relToTex(String op) {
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
      default:
        return op;
    }
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static TrueFalseResult solve({
    required int shapeType,
    String f1 = '',
    String f2 = '',
    String f3 = '',
    String f4 = '',
    String opKey = '',
  }) {
    try {
      switch (shapeType) {
        case 0:
          return _solveArithmeticRelation(f1, opKey, f2);
        case 1:
          return _solveNumberProperty(f1, opKey, f2);
        case 2:
          return _solveRomanNumerals(f1, f2);
        case 3:
          return _solveSetMembership(f1, opKey, f2);
        case 4:
          return _solveTrigRatio(f1, f2, f3, f4, opKey);
        case 5:
          return _solveCompoundAndOr(f1, opKey, f2);
        default:
          return _solveKnowledgeFact(opKey, f1);
      }
    } catch (e) {
      return TrueFalseResult.error(
        shapeType: shapeType,
        message: e is FormatException
            ? e.message
            : 'Please check your statement inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // SHAPE 0: ARITHMETIC / INEQUALITY TRUTH CHECK
  // ===========================================================================
  static TrueFalseResult _solveArithmeticRelation(
      String lhsRaw,
      String relRaw,
      String rhsRaw,
      ) {
    if (lhsRaw.trim().isEmpty || rhsRaw.trim().isEmpty) {
      throw const FormatException(
        'Please enter both the Left-Hand Side and Right-Hand Side expressions.',
      );
    }
    final double? lv = _evalArithmetic(lhsRaw);
    final double? rv = _evalArithmetic(rhsRaw);
    if (lv == null || rv == null) {
      throw const FormatException(
        'Both sides must be valid numeric expressions (e.g. 3 × 7 and 20, or 34 and 5 × 7).',
      );
    }

    final String op = relRaw.isEmpty ? '=' : relRaw;
    final String opTex = _relToTex(op);
    final String lhsTex = _arithToTex(lhsRaw);
    final String rhsTex = _arithToTex(rhsRaw);
    final String ls = _fmt(lv);
    final String rs = _fmt(rv);

    bool isTrue;
    String meaningPlain;
    String compareExplain;
    if (op == '=') {
      isTrue = (lv - rv).abs() < 1e-9;
      meaningPlain = '"equals" (both sides must have the exact same value)';
      compareExplain = isTrue
          ? 'Both sides equal **$ls**, so **$ls = $rs** is **TRUE (T)**!'
          : 'The LHS equals **$ls**, whereas the RHS equals **$rs** ($ls ≠ $rs), so the statement is **FALSE (F)**!';
    } else if (op == '≠' || op == '!=') {
      isTrue = (lv - rv).abs() >= 1e-9;
      meaningPlain = '"is NOT equal to"';
      compareExplain = isTrue
          ? 'Since **$ls** and **$rs** are indeed different, **$ls ≠ $rs** is **TRUE (T)**!'
          : 'Watch Out! **$ls** actually EQUALS **$rs**, so claiming "$ls ≠ $rs" is **FALSE (F)**!';
    } else if (op == '>') {
      isTrue = lv > rv;
      meaningPlain = '"is strictly greater than"';
      compareExplain = isTrue
          ? 'Since **$ls** is bigger than **$rs**, **$ls > $rs** is **TRUE (T)**!'
          : 'Since **$ls** is NOT bigger than **$rs** ($ls ${lv < rv ? '<' : '='} $rs), the statement is **FALSE (F)**!';
    } else if (op == '<') {
      isTrue = lv < rv;
      meaningPlain = '"is strictly less than"';
      compareExplain = isTrue
          ? 'Since **$ls** is smaller than **$rs**, **$ls < $rs** is **TRUE (T)**!'
          : 'Since **$ls** is NOT smaller than **$rs**, the statement is **FALSE (F)**!';
    } else if (op == '≥' || op == '>=') {
      isTrue = lv >= rv - 1e-9;
      meaningPlain = '"is greater than OR equal to"';
      compareExplain = isTrue
          ? '${(lv - rv).abs() < 1e-9 ? '**Watch Out!** Even though $ls is not strictly greater than $rs, the symbol **\$\\ge\$** means *"greater than **OR** equal to"*. Because **$ls = $rs**, the statement is **TRUE (T)**!' : 'Since **$ls** is greater than **$rs**, **$ls ≥ $rs** is **TRUE (T)**!'}'
          : 'Since **$ls** is smaller than **$rs**, it is neither greater than nor equal to $rs — **FALSE (F)**!';
    } else {
      isTrue = lv <= rv + 1e-9;
      meaningPlain = '"is less than OR equal to"';
      compareExplain = isTrue
          ? '${(lv - rv).abs() < 1e-9 ? '**Watch Out!** Because **\$\\le\$** means *"less than **OR** equal to"* and **$ls = $rs**, the statement is **TRUE (T)**!' : 'Since **$ls** is less than **$rs**, **$ls ≤ $rs** is **TRUE (T)**!'}'
          : 'Since **$ls** is bigger than **$rs**, **$ls ≤ $rs** is **FALSE (F)**!';
    }

    final String stmtTex = '$lhsTex $opTex $rhsTex';
    final String verdictCode = isTrue ? 'True (T)' : 'False (F)';

    return TrueFalseResult(
      shapeType: 0,
      isTrue: isTrue,
      finalAnswersLaTeX: {
        'Evaluated LHS': '\\mathbf{$ls}',
        'Evaluated RHS': '\\mathbf{$rs}',
        'Truth Value': '\\mathbf{\\text{$verdictCode}}',
      },
      workingsLaTeX: [
        '\\textbf{Statement to Test: } $stmtTex',
        '',
        '\\text{LHS} = $lhsTex = \\mathbf{$ls}',
        '\\text{RHS} = $rhsTex = \\mathbf{$rs}',
        '\\text{Compare: Is } $ls $opTex $rs \\text{? } \\implies \\mathbf{\\text{${isTrue ? 'YES — True (T)' : 'NO — False (F)'}}}',
      ],
      steps: [
        TrueFalseStep(
          title: 'Step 1: Evaluate the Left-Hand Side (LHS) Using BODMAS',
          description:
          '• Always simplify the Left-Hand Side completely first (Brackets → Orders/Powers → Division & Multiplication → Addition & Subtraction).',
          mathLinesLaTeX: ['\\text{LHS} = $lhsTex = \\mathbf{$ls}'],
        ),
        TrueFalseStep(
          title: 'Step 2: Evaluate the Right-Hand Side (RHS) Using BODMAS',
          description:
          '• Next simplify the Right-Hand Side completely so we have two plain numbers to compare!',
          mathLinesLaTeX: ['\\text{RHS} = $rhsTex = \\mathbf{$rs}'],
        ),
        TrueFalseStep(
          title: 'Step 3: Compare LHS and RHS Against the Symbol \$$opTex\$',
          description:
          '• Remember: the symbol **\$$opTex\$** means $meaningPlain.\n'
              '• $compareExplain',
          mathLinesLaTeX: [
            '\\text{Check: } $ls $opTex $rs',
            '\\therefore \\; \\text{Truth Value} = \\mathbf{\\text{$verdictCode}}',
          ],
        ),
      ],
      canvasData: TrueFalseCanvasData(
        diagramMode: 0,
        isTrue: isTrue,
        lhsLabel: lhsRaw.trim(),
        lhsVal: ls,
        rhsLabel: rhsRaw.trim(),
        rhsVal: rs,
        relSymbol: op,
        headerLaTeX: '\\text{Arithmetic Truth Verification: } $stmtTex',
        subHeaderLaTeX: '\\text{LHS} = $ls \\quad | \\quad \\text{RHS} = $rs',
        card1Title: 'LHS Value',
        card1LaTeX: '\\mathbf{$ls}',
        card2Title: 'RHS Value',
        card2LaTeX: '\\mathbf{$rs}',
        card3Title: 'Truth Value',
        card3LaTeX: '\\mathbf{\\text{${isTrue ? 'T (True)' : 'F (False)'}}}',
        bottomSummaryLaTeX: '\\therefore \\; $stmtTex \\text{ is } \\mathbf{\\text{$verdictCode}}',
      ),
    );
  }

  // ===========================================================================
  // SHAPE 1: NUMBER PROPERTY CHECK (Prime, Multiple, Factor, Even, Odd, Square)
  // ===========================================================================
  static TrueFalseResult _solveNumberProperty(
      String nRaw,
      String propKey,
      String kRaw,
      ) {
    final int? n = int.tryParse(nRaw.trim());
    if (n == null) {
      throw const FormatException('Please enter a whole number to test (e.g. 51 or 85).');
    }

    late String stmtText;
    late bool isTrue;
    late List<TrueFalseStep> steps;
    late List<String> workings;
    late String proofTable;

    if (propKey == 'prime') {
      stmtText = '$n is a prime number.';
      final List<int> factors = [];
      if (n > 0) {
        for (int d = 1; d <= n; d++) {
          if (n % d == 0) factors.add(d);
        }
      }
      isTrue = n >= 2 && factors.length == 2;
      final int? firstDiv = (n >= 4 && !isTrue) ? factors[1] : null;
      final String sumDigitsNote = (n > 9 && n % 3 == 0)
          ? '\n• **Divisibility Shortcut (Rule of 3):** Add the digits of $n — their sum is divisible by **3**, so **3** divides cleanly into $n: **\$$n = 3 \\times ${n ~/ 3}\$**!'
          : '';

      steps = [
        const TrueFalseStep(
          title: 'Step 1: Recall the Exact Definition of a Prime Number',
          description:
          '• A **prime number** is a whole number greater than 1 that has **EXACTLY TWO factors**: **1** and **itself**.\n'
              '• **Watch Out!** The number **1** is NOT prime (it only has 1 factor), and **2** IS prime (the ONLY even prime number!).',
          mathLinesLaTeX: ['\\text{Prime} \\iff \\text{Exactly 2 factors: } \\{1, \\; n\\}'],
        ),
        TrueFalseStep(
          title: 'Step 2: Test Divisibility & List All Factors of \$$n\$',
          description: n < 2
              ? '• Because **\$$n\$** is less than 2, it fails the definition immediately!'
              : '• Check small prime divisors (2, 3, 5, 7, ...) up to \$\\sqrt{$n} \\approx ${math.sqrt(n).toStringAsFixed(1)}\$.$sumDigitsNote\n'
              '• All positive factors of **\$$n\$**: **\$\\{${factors.join(', ')}\\}\$** (${factors.length} factors in total).',
          mathLinesLaTeX: [
            if (firstDiv != null) '$n = $firstDiv \\times ${n ~/ firstDiv}',
            '\\text{Factors of } $n = \\{${factors.join(', ')}\\}',
          ],
        ),
        TrueFalseStep(
          title: 'Step 3: Final Truth Value Verdict',
          description: isTrue
              ? '• Because **\$$n\$** has **only 2 factors** (1 and $n\$), it IS a prime number → **TRUE (T)**!'
              : '• Because **\$$n\$** has **${factors.length} factors** (NOT 2), it is a **composite number**, NOT prime → **FALSE (F)**!',
          mathLinesLaTeX: ['\\therefore \\; \\text{Truth Value} = \\mathbf{\\text{${isTrue ? 'True (T)' : 'False (F)'}}}'],
        ),
      ];
      workings = [
        '\\textbf{Statement: } \\text{$stmtText}',
        if (firstDiv != null) '$n = $firstDiv \\times ${n ~/ firstDiv}',
        '\\text{Factors of } $n = \\{${factors.join(', ')}\\} \\; (${factors.length} \\text{ factors})',
        '\\therefore \\; \\mathbf{\\text{${isTrue ? 'True (T)' : 'False (F)'}}}',
      ];
      proofTable =
      '\\begin{array}{|l|c|} \\hline \\textbf{Number Tested} & $n \\\\ \\hline \\textbf{Factors} & \\{${factors.take(8).join(', ')}${factors.length > 8 ? ', \\dots' : ''}\\} \\\\ \\hline \\textbf{Prime?} & \\mathbf{\\text{${isTrue ? 'YES (True — T)' : 'NO (False — F)'}}} \\\\ \\hline \\end{array}';
    } else if (propKey == 'multiple' || propKey == 'factor') {
      final int? k = int.tryParse(kRaw.trim());
      if (k == null || k == 0) {
        throw const FormatException('Please enter a non-zero second whole number (e.g. 7 or 51).');
      }
      final bool isMultCheck = propKey == 'multiple';
      final int dividend = isMultCheck ? n : k;
      final int divisor = isMultCheck ? k : n;
      if (divisor == 0) {
        throw const FormatException('Cannot divide by zero!');
      }
      final int q = dividend ~/ divisor;
      final int rem = dividend % divisor;
      isTrue = rem == 0;
      stmtText = isMultCheck
          ? '$n is a multiple of $k.'
          : '$n is a factor of $k.';

      steps = [
        TrueFalseStep(
          title: 'Step 1: Translate "${isMultCheck ? 'Multiple' : 'Factor'}" Into a Division Test',
          description: isMultCheck
              ? '• **\$$n\$ is a multiple of \$$k\$** means **\$$k\$ divides into \$$n\$ with ZERO remainder** (\$$n \\div $k\$ gives a whole number!).'
              : '• **\$$n\$ is a factor of \$$k\$** means **\$$n\$ divides into \$$k\$ with ZERO remainder** (\$$k \\div $n\$ gives a whole number!).',
          mathLinesLaTeX: ['\\text{Test Division: } $dividend \\div $divisor'],
        ),
        TrueFalseStep(
          title: 'Step 2: Perform Exact Division & Check the Remainder',
          description:
          '• Divide **\$$dividend\$** by **\$$divisor\$**: **\$$divisor \\times $q = ${divisor * q}\$**, leaving remainder **\$$dividend - ${divisor * q} = $rem\$**!\n'
              '• ${isTrue ? 'The remainder is **0** — exact division!' : 'Because the remainder is **$rem** (NOT 0), it does NOT divide evenly!'}',
          mathLinesLaTeX: [
            '$dividend = ($divisor \\times $q) + $rem',
            '\\text{Quotient} = $q, \\qquad \\text{Remainder} = \\mathbf{$rem}',
          ],
        ),
        TrueFalseStep(
          title: 'Step 3: State the Final Truth Value',
          description: isTrue
              ? '• Remainder \$= 0 \\implies\$ **$stmtText** is **TRUE (T)**!'
              : '• Remainder \$= $rem \\neq 0 \\implies\$ **$stmtText** is **FALSE (F)**!',
          mathLinesLaTeX: ['\\therefore \\; \\text{Truth Value} = \\mathbf{\\text{${isTrue ? 'True (T)' : 'False (F)'}}}'],
        ),
      ];
      workings = [
        '\\textbf{Statement: } \\text{$stmtText}',
        '$dividend \\div $divisor = $q \\text{ remainder } $rem',
        '\\therefore \\; \\mathbf{\\text{${isTrue ? 'True (T)' : 'False (F)'}}}',
      ];
      proofTable =
      '\\begin{array}{|l|c|} \\hline \\textbf{Division Test} & $dividend \\div $divisor \\\\ \\hline \\textbf{Quotient \\& Remainder} & $q \\text{ rem } $rem \\\\ \\hline \\textbf{Truth Value} & \\mathbf{\\text{${isTrue ? 'True (T)' : 'False (F)'}}} \\\\ \\hline \\end{array}';
    } else if (propKey == 'even' || propKey == 'odd') {
      final bool wantEven = propKey == 'even';
      final int q = n ~/ 2;
      final int rem = n.abs() % 2;
      isTrue = wantEven ? (rem == 0) : (rem == 1);
      stmtText = '$n is an ${wantEven ? 'even' : 'odd'} number.';
      steps = [
        TrueFalseStep(
          title: 'Step 1: Divide \$$n\$ by \$2\$ and Check the Remainder',
          description:
          '• **Even numbers** leave remainder **0** when divided by 2; **odd numbers** leave remainder **1**.\n'
              '• Here **\$$n = 2($q) + $rem\$**, so **\$$n\$ is ${rem == 0 ? 'EVEN' : 'ODD'}**!',
          mathLinesLaTeX: [
            '$n \\div 2 = $q \\text{ remainder } $rem',
            '\\therefore \\; \\text{Truth Value} = \\mathbf{\\text{${isTrue ? 'True (T)' : 'False (F)'}}}',
          ],
        ),
      ];
      workings = [
        '\\textbf{Statement: } \\text{$stmtText}',
        '$n \\div 2 = $q \\text{ rem } $rem \\implies \\mathbf{\\text{${isTrue ? 'True (T)' : 'False (F)'}}}',
      ];
      proofTable =
      '\\begin{array}{|l|c|} \\hline \\textbf{Test} & $n \\div 2 \\\\ \\hline \\textbf{Remainder} & $rem \\; (\\text{${rem == 0 ? 'Even' : 'Odd'}}) \\\\ \\hline \\textbf{Truth Value} & \\mathbf{\\text{${isTrue ? 'True (T)' : 'False (F)'}}} \\\\ \\hline \\end{array}';
    } else {
      // Perfect Square
      stmtText = '$n is a perfect square.';
      final int r = n >= 0 ? math.sqrt(n).round() : -1;
      isTrue = n >= 0 && r * r == n;
      steps = [
        TrueFalseStep(
          title: 'Step 1: Check Whether a Whole Number Squares to \$$n\$',
          description: isTrue
              ? '• Since **\$$r \\times $r = $r^2 = $n\$**, **\$$n\$ IS a perfect square** → **TRUE (T)**!'
              : '• Since no whole number multiplied by itself equals **\$$n\$**${n > 0 ? ' (notice \$${math.sqrt(n).floor()}^2 = ${math.sqrt(n).floor() * math.sqrt(n).floor()}\$ and \$${math.sqrt(n).ceil()}^2 = ${math.sqrt(n).ceil() * math.sqrt(n).ceil()}\$)' : ''}, **\$$n\$ is NOT a perfect square** → **FALSE (F)**!',
          mathLinesLaTeX: [
            if (isTrue) '$r^2 = $n \\implies \\sqrt{$n} = $r',
            '\\therefore \\; \\text{Truth Value} = \\mathbf{\\text{${isTrue ? 'True (T)' : 'False (F)'}}}',
          ],
        ),
      ];
      workings = [
        '\\textbf{Statement: } \\text{$stmtText}',
        '\\therefore \\; \\mathbf{\\text{${isTrue ? 'True (T)' : 'False (F)'}}}',
      ];
      proofTable =
      '\\begin{array}{|l|c|} \\hline \\textbf{Statement} & \\text{$stmtText} \\\\ \\hline \\textbf{Truth Value} & \\mathbf{\\text{${isTrue ? 'True (T)' : 'False (F)'}}} \\\\ \\hline \\end{array}';
    }

    final String verdict = isTrue ? 'True (T)' : 'False (F)';
    return TrueFalseResult(
      shapeType: 1,
      isTrue: isTrue,
      finalAnswersLaTeX: {
        'Statement': '\\text{$stmtText}',
        'Truth Value': '\\mathbf{\\text{$verdict}}',
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: TrueFalseCanvasData(
        diagramMode: 2,
        isTrue: isTrue,
        headerLaTeX: '\\text{Number Property Check: $stmtText}',
        subHeaderLaTeX: '\\text{Verified Verdict: } \\mathbf{\\text{$verdict}}',
        card1Title: 'Number',
        card1LaTeX: '$n',
        card2Title: 'Property',
        card2LaTeX: '\\text{${propKey.toUpperCase()}}',
        card3Title: 'Truth Value',
        card3LaTeX: '\\mathbf{\\text{${isTrue ? 'T' : 'F'}}}',
        mainBoxLaTeX: proofTable,
        bottomSummaryLaTeX: '\\therefore \\; \\text{$stmtText is } \\mathbf{\\text{$verdict}}',
      ),
    );
  }

  // ===========================================================================
  // SHAPE 2: ROMAN NUMERAL VERIFICATION (e.g. 1974 is MCMLXXIV)
  // ===========================================================================
  static TrueFalseResult _solveRomanNumerals(String numRaw, String claimRaw) {
    final int? n = int.tryParse(numRaw.trim());
    final String claimed = claimRaw.trim().toUpperCase();
    if (n == null || n < 1 || n > 3999) {
      throw const FormatException(
        'Enter a whole number between 1 and 3999 (e.g. 1974).',
      );
    }
    if (claimed.isEmpty) {
      throw const FormatException(
        'Enter the claimed Roman numeral (e.g. MCMLXXIV).',
      );
    }

    const List<(int, String)> romans = [
      (1000, 'M'),
      (900, 'CM'),
      (500, 'D'),
      (400, 'CD'),
      (100, 'C'),
      (90, 'XC'),
      (50, 'L'),
      (40, 'XL'),
      (10, 'X'),
      (9, 'IX'),
      (5, 'V'),
      (4, 'IV'),
      (1, 'I'),
    ];

    // Expand by place value: Thousands, Hundreds, Tens, Ones
    final int th = (n ~/ 1000) * 1000;
    final int hu = ((n % 1000) ~/ 100) * 100;
    final int te = ((n % 100) ~/ 10) * 10;
    final int on = n % 10;

    String toRoman(int val) {
      int rem = val;
      final StringBuffer sb = StringBuffer();
      for (final r in romans) {
        while (rem >= r.$1) {
          sb.write(r.$2);
          rem -= r.$1;
        }
      }
      return sb.toString();
    }

    final List<({int val, String rom})> parts = [
      if (th > 0) (val: th, rom: toRoman(th)),
      if (hu > 0) (val: hu, rom: toRoman(hu)),
      if (te > 0) (val: te, rom: toRoman(te)),
      if (on > 0) (val: on, rom: toRoman(on)),
    ];
    final String actualRoman = parts.map((p) => p.rom).join('');
    final bool isTrue = claimed == actualRoman;
    final String verdict = isTrue ? 'True (T)' : 'False (F)';

    final String breakdownLine =
        '$n = ${parts.map((p) => '${p.val}').join(' + ')}';
    final String romanLine =
        '= ${parts.map((p) => '\\text{${p.rom}}').join(' + ')} = \\mathbf{\\text{$actualRoman}}';

    final String tableBox =
        '\\begin{array}{|l|c|} \\hline '
        '\\textbf{Place-Value Expansion} & $breakdownLine \\\\ \\hline '
        '\\textbf{Correct Roman Numeral} & \\mathbf{\\text{$actualRoman}} \\\\ \\hline '
        '\\textbf{Claimed Roman Numeral} & \\text{$claimed} \\\\ \\hline '
        '\\textbf{Exact Match?} & \\mathbf{\\text{${isTrue ? 'YES — True (T)' : 'NO — False (F)'}}} \\\\ \\hline '
        '\\end{array}';

    return TrueFalseResult(
      shapeType: 2,
      isTrue: isTrue,
      finalAnswersLaTeX: {
        'Correct Roman': '\\mathbf{\\text{$actualRoman}}',
        'Claimed Roman': '\\text{$claimed}',
        'Truth Value': '\\mathbf{\\text{$verdict}}',
      },
      workingsLaTeX: [
        '\\textbf{Statement: } $n \\text{ in Roman numerals is } \\text{$claimed}',
        '',
        breakdownLine,
        romanLine,
        '\\text{Compare } \\text{$claimed} \\text{ vs } \\text{$actualRoman} \\implies \\mathbf{\\text{$verdict}}',
      ],
      steps: [
        TrueFalseStep(
          title: 'Step 1: Break \$$n\$ Into Place-Value Chunks',
          description:
          '• Separate **\$$n\$** into Thousands, Hundreds, Tens, and Units so each chunk converts cleanly without mistakes!',
          mathLinesLaTeX: [breakdownLine],
        ),
        TrueFalseStep(
          title: 'Step 2: Convert Each Chunk to Roman Numerals & Join Them',
          description:
          '• Key Roman building blocks: **M = 1000, CM = 900, D = 500, CD = 400, C = 100, XC = 90, L = 50, XL = 40, X = 10, IX = 9, V = 5, IV = 4, I = 1**.\n'
              '• Joining every chunk gives **\$\\text{$actualRoman}\$**!',
          mathLinesLaTeX: [
            for (final p in parts) '${p.val} \\longrightarrow \\text{${p.rom}}',
            romanLine,
          ],
        ),
        TrueFalseStep(
          title: 'Step 3: Compare Letter-by-Letter With the Claimed String',
          description: isTrue
              ? '• Claimed **"$claimed"** matches our exact conversion **"$actualRoman"** 100% → **TRUE (T)**!'
              : '• Claimed **"$claimed"** does NOT match the true Roman numeral **"$actualRoman"** → **FALSE (F)**!',
          mathLinesLaTeX: ['\\therefore \\; \\text{Truth Value} = \\mathbf{\\text{$verdict}}'],
        ),
      ],
      canvasData: TrueFalseCanvasData(
        diagramMode: 2,
        isTrue: isTrue,
        headerLaTeX: '\\text{Roman Numeral Check: } $n \\stackrel{?}{=} \\text{$claimed}',
        subHeaderLaTeX: '\\text{Correct Conversion: } \\mathbf{\\text{$actualRoman}}',
        card1Title: 'Arabic Number',
        card1LaTeX: '$n',
        card2Title: 'Actual Roman',
        card2LaTeX: '\\mathbf{\\text{$actualRoman}}',
        card3Title: 'Truth Value',
        card3LaTeX: '\\mathbf{\\text{${isTrue ? 'T' : 'F'}}}',
        mainBoxLaTeX: tableBox,
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{$verdict}}',
      ),
    );
  }

  // ===========================================================================
  // SHAPE 3: SET MEMBERSHIP (e.g. 3 ∈ {2, 4, 6, 8})
  // ===========================================================================
  static TrueFalseResult _solveSetMembership(
      String elemRaw,
      String opKey,
      String setRaw,
      ) {
    final String elem = elemRaw.trim();
    final List<String> members = setRaw
        .replaceAll('{', '')
        .replaceAll('}', '')
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (elem.isEmpty || members.isEmpty) {
      throw const FormatException(
        'Enter an element (e.g. 3) and a comma-separated list of set elements (e.g. 2, 4, 6, 8).',
      );
    }

    final bool wantIn = opKey != 'notin';
    final bool found = members.any((m) => m.toLowerCase() == elem.toLowerCase());
    final bool isTrue = wantIn ? found : !found;
    final String symTex = wantIn ? '\\in' : '\\notin';
    final String setTex = '\\{${members.map(_esc).join(', ')}\\}';
    final String stmtTex = '${_esc(elem)} $symTex $setTex';
    final String verdict = isTrue ? 'True (T)' : 'False (F)';

    final String tableBox =
        '\\begin{array}{|l|c|} \\hline '
        '\\textbf{Element Searched} & ${_esc(elem)} \\\\ \\hline '
        '\\textbf{Set Members} & $setTex \\\\ \\hline '
        '\\textbf{Found Inside Set?} & \\mathbf{\\text{${found ? 'YES ✓' : 'NO ×'}}} \\\\ \\hline '
        '\\textbf{Statement } ($symTex) & \\mathbf{\\text{$verdict}} \\\\ \\hline '
        '\\end{array}';

    return TrueFalseResult(
      shapeType: 3,
      isTrue: isTrue,
      finalAnswersLaTeX: {
        'Statement': stmtTex,
        'Found in Set?': found ? '\\text{Yes } \\checkmark' : '\\text{No } \\times',
        'Truth Value': '\\mathbf{\\text{$verdict}}',
      },
      workingsLaTeX: [
        '\\textbf{Set Membership Check: } $stmtTex',
        '\\text{Members inside the set: } $setTex',
        '\\text{Is } ${_esc(elem)} \\text{ listed? } \\mathbf{\\text{${found ? 'YES' : 'NO'}}}',
        '\\therefore \\; $stmtTex \\text{ is } \\mathbf{\\text{$verdict}}',
      ],
      steps: [
        TrueFalseStep(
          title: 'Step 1: Recall the Meaning of the Set Symbol \$$symTex\$',
          description: wantIn
              ? '• The symbol **\$\\in\$** means **"is a member (element) of"**.'
              : '• The symbol **\$\\notin\$** means **"is NOT a member (element) of"**.',
          mathLinesLaTeX: [stmtTex],
        ),
        TrueFalseStep(
          title: 'Step 2: Scan Every Member Inside \$$setTex\$',
          description:
          '• Check each element in the set one by one: **${members.join(', ')}**.\n'
              '• ${found ? 'We **FOUND** **\$$elem\$** inside the set!' : '**\$$elem\$** does **NOT** appear anywhere inside the set!'}',
          mathLinesLaTeX: [
            '\\text{Found } ${_esc(elem)} \\text{? } \\mathbf{\\text{${found ? 'YES \\; \\checkmark' : 'NO \\; \\times'}}}',
          ],
        ),
        TrueFalseStep(
          title: 'Step 3: State the Final Truth Value',
          description:
          '• Since the claim uses **\$$symTex\$** and the element was **${found ? 'found' : 'NOT found'}**, the statement is **${isTrue ? 'TRUE (T)' : 'FALSE (F)'}**!',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{\\text{$verdict}}'],
        ),
      ],
      canvasData: TrueFalseCanvasData(
        diagramMode: 2,
        isTrue: isTrue,
        headerLaTeX: '\\text{Set Membership Test: } $stmtTex',
        subHeaderLaTeX: '\\text{Verdict: } \\mathbf{\\text{$verdict}}',
        card1Title: 'Target Element',
        card1LaTeX: _esc(elem),
        card2Title: 'In Set?',
        card2LaTeX: found ? '\\mathbf{\\text{YES}}' : '\\mathbf{\\text{NO}}',
        card3Title: 'Truth Value',
        card3LaTeX: '\\mathbf{\\text{${isTrue ? 'T' : 'F'}}}',
        mainBoxLaTeX: tableBox,
        bottomSummaryLaTeX: '\\therefore \\; $stmtTex \\text{ is } \\mathbf{\\text{$verdict}}',
      ),
    );
  }

  // ===========================================================================
  // SHAPE 4: TRIGONOMETRIC RATIO CHECK (Exercise 9.2 #1a: tan θ = 3/5 => sin θ = 4/5)
  // ===========================================================================
  static TrueFalseResult _solveTrigRatio(
      String oppRaw,
      String adjRaw,
      String claimNumRaw,
      String claimDenRaw,
      String targetRatio,
      ) {
    final int? opp = int.tryParse(oppRaw.trim());
    final int? adj = int.tryParse(adjRaw.trim());
    final int? cNum = int.tryParse(claimNumRaw.trim());
    final int? cDen = int.tryParse(claimDenRaw.trim());
    if (opp == null || adj == null || cNum == null || cDen == null || opp <= 0 || adj <= 0 || cNum <= 0 || cDen <= 0) {
      throw const FormatException(
        'Enter positive whole numbers for both fractions (e.g. tan θ = 3/5 and sin θ = 4/5).',
      );
    }

    final bool wantSin = targetRatio != 'cos';
    final String ratioName = wantSin ? '\\sin\\theta' : '\\cos\\theta';
    final String ratioPlain = wantSin ? 'sin θ' : 'cos θ';

    final int hypSq = opp * opp + adj * adj;
    final int hypInt = math.sqrt(hypSq).round();
    final bool hypIsExactInt = hypInt * hypInt == hypSq;
    final double hypDouble = math.sqrt(hypSq);

    final String hypTex = hypIsExactInt ? '$hypInt' : '\\sqrt{$hypSq}';
    final String hypPlain = hypIsExactInt ? '$hypInt' : '√$hypSq';

    final int actualNum = wantSin ? opp : adj;
    final double actualVal = actualNum / hypDouble;
    final double claimedVal = cNum / cDen;
    final bool isTrue = (actualVal - claimedVal).abs() < 1e-6;

    final String actualRatioTex = '\\frac{$actualNum}{$hypTex}';
    final String claimedRatioTex = '\\frac{$cNum}{$cDen}';
    final String verdict = isTrue ? 'True (T)' : 'False (F)';

    return TrueFalseResult(
      shapeType: 4,
      isTrue: isTrue,
      finalAnswersLaTeX: {
        'Computed Hypotenuse': '\\mathbf{$hypTex}',
        'Actual $ratioPlain': '\\mathbf{$actualRatioTex}',
        'Claimed $ratioPlain': claimedRatioTex,
        'Truth Value': '\\mathbf{\\text{$verdict}}',
      },
      workingsLaTeX: [
        '\\textbf{Statement: If } \\tan\\theta = \\frac{$opp}{$adj}, \\textbf{ then } $ratioName = $claimedRatioTex',
        '',
        '\\tan\\theta = \\frac{\\text{Opposite}}{\\text{Adjacent}} = \\frac{$opp}{$adj} \\implies \\text{Opp} = $opp, \\; \\text{Adj} = $adj',
        '\\text{Pythagoras: } \\text{Hyp}^2 = \\text{Opp}^2 + \\text{Adj}^2 = $opp^2 + $adj^2 = ${opp * opp} + ${adj * adj} = $hypSq',
        '\\text{Hyp} = \\sqrt{$hypSq}${hypIsExactInt ? ' = \\mathbf{$hypInt}' : ' \\approx ${hypDouble.toStringAsFixed(2)}'}',
        '\\text{Actual } $ratioName = \\frac{\\text{${wantSin ? 'Opposite' : 'Adjacent'}}}{\\text{Hypotenuse}} = \\mathbf{$actualRatioTex}',
        '\\text{Compare } $actualRatioTex \\text{ vs } $claimedRatioTex \\implies \\mathbf{\\text{$verdict}}',
      ],
      steps: [
        TrueFalseStep(
          title: 'Step 1: Label the Right-Angled Triangle Using SOH-CAH-TOA',
          description:
          '• Remember **TOA**: **\$\\tan\\theta = \\frac{\\text{Opposite}}{\\text{Adjacent}}\$**!\n'
              '• From \$\\tan\\theta = \\frac{$opp}{$adj}\$, we immediately know **Opposite = \$$opp\$** and **Adjacent = \$$adj\$**.',
          mathLinesLaTeX: [
            '\\tan\\theta = \\frac{\\text{Opp}}{\\text{Adj}} = \\frac{$opp}{$adj}',
            '\\text{Opposite} = $opp, \\qquad \\text{Adjacent} = $adj',
          ],
        ),
        TrueFalseStep(
          title: 'Step 2: Find the Hypotenuse Using Pythagoras\' Theorem',
          description:
          '• To find **\$$ratioName\$**, we MUST know the **Hypotenuse** (the longest side, opposite the \$90^\\circ\$ right angle)!\n'
              '• Apply **\$\\text{Hyp}^2 = \\text{Opp}^2 + \\text{Adj}^2\$**: \$($opp)^2 + ($adj)^2 = ${opp * opp} + ${adj * adj} = $hypSq\$.\n'
              '• Take the square root: **\$\\text{Hypotenuse} = $hypTex\$**${!hypIsExactInt ? ' (**Watch Out!** It is \$\\sqrt{$hypSq} \\approx ${hypDouble.toStringAsFixed(2)}\$, NOT $cDen!)' : '!'}.',
          mathLinesLaTeX: [
            '\\text{Hyp}^2 = $opp^2 + $adj^2 = ${opp * opp} + ${adj * adj} = $hypSq',
            '\\text{Hypotenuse} = \\mathbf{$hypTex}',
          ],
        ),
        TrueFalseStep(
          title: 'Step 3: Compute the True Value of \$$ratioName\$ & Compare With the Claim',
          description:
          '• By **${wantSin ? 'SOH' : 'CAH'}**, **\$$ratioName = \\frac{\\text{${wantSin ? 'Opposite' : 'Adjacent'}}}{\\text{Hypotenuse}} = $actualRatioTex\$**.\n'
              '• ${isTrue ? 'This matches the claimed **\$$claimedRatioTex\$** exactly → **TRUE (T)**!' : 'The claimed ratio **\$$claimedRatioTex\$** does **NOT** equal the true ratio **\$$actualRatioTex\$** → **FALSE (F)**!'}',
          mathLinesLaTeX: [
            '\\text{Actual } $ratioName = $actualRatioTex \\; (\\approx ${actualVal.toStringAsFixed(3)})',
            '\\text{Claimed } $ratioName = $claimedRatioTex \\; (\\approx ${claimedVal.toStringAsFixed(3)})',
            '\\therefore \\; \\text{Truth Value} = \\mathbf{\\text{$verdict}}',
          ],
        ),
      ],
      canvasData: TrueFalseCanvasData(
        diagramMode: 1,
        isTrue: isTrue,
        oppLabel: 'Opp = $opp',
        adjLabel: 'Adj = $adj',
        hypLabel: 'Hyp = $hypPlain',
        givenRatioLabel: 'tan θ = $opp/$adj',
        claimedRatioLabel: 'Claimed $ratioPlain = $cNum/$cDen',
        actualRatioLabel: 'Actual $ratioPlain = $actualNum/$hypPlain',
        headerLaTeX: '\\text{Right-Triangle Proof: If } \\tan\\theta = \\frac{$opp}{$adj}, \\; $ratioName \\stackrel{?}{=} $claimedRatioTex',
        subHeaderLaTeX: '\\text{Actual } $ratioName = $actualRatioTex \\implies \\mathbf{\\text{$verdict}}',
        card1Title: 'Hypotenuse',
        card1LaTeX: '\\mathbf{$hypTex}',
        card2Title: 'Actual $ratioPlain',
        card2LaTeX: '\\mathbf{$actualRatioTex}',
        card3Title: 'Truth Value',
        card3LaTeX: '\\mathbf{\\text{${isTrue ? 'T' : 'F'}}}',
        bottomSummaryLaTeX: '\\therefore \\; \\text{The statement is } \\mathbf{\\text{$verdict}}',
      ),
    );
  }

  // ===========================================================================
  // SHAPE 5: SIMPLE COMPOUND `AND` / `OR` STATEMENTS (Exercise 9.2 #2 & #3)
  // ===========================================================================
  static ({bool isTrue, String proof}) _evalSubClause(String raw) {
    final String s = raw.trim().replaceAll(RegExp(r'\.$'), '');
    final String low = s.toLowerCase();

    // Check arithmetic equality/inequality
    final RegExp relReg = RegExp(r'^(.+?)\s*(!=|≠|<=|≤|>=|≥|=|>|<)\s*(.+)$');
    final Match? rm = relReg.firstMatch(s);
    if (rm != null) {
      final double? lv = _evalArithmetic(rm.group(1)!);
      final double? rv = _evalArithmetic(rm.group(3)!);
      if (lv != null && rv != null) {
        final String op = rm.group(2)!;
        bool ok;
        if (op == '=') {
          ok = (lv - rv).abs() < 1e-9;
        } else if (op == '≠' || op == '!=') {
          ok = (lv - rv).abs() >= 1e-9;
        } else if (op == '>') {
          ok = lv > rv;
        } else if (op == '<') {
          ok = lv < rv;
        } else if (op == '≥' || op == '>=') {
          ok = lv >= rv - 1e-9;
        } else {
          ok = lv <= rv + 1e-9;
        }
        return (
        isTrue: ok,
        proof: 'LHS = ${_fmt(lv)}, RHS = ${_fmt(rv)} → ${ok ? 'True (T)' : 'False (F)'}',
        );
      }
    }

    // Even / odd check: "4 is an even number" / "3 is an odd number"
    final Match? eo =
    RegExp(r'^(-?\d+)\s+is\s+(?:an?\s+)?(even|odd)(?:\s+number)?$').firstMatch(low);
    if (eo != null) {
      final int n = int.parse(eo.group(1)!);
      final bool wantEven = eo.group(2) == 'even';
      final bool isEven = n.abs() % 2 == 0;
      final bool ok = wantEven ? isEven : !isEven;
      return (
      isTrue: ok,
      proof: '$n is ${isEven ? 'even' : 'odd'} → ${ok ? 'True (T)' : 'False (F)'}',
      );
    }

    // Known West African geography facts (Exercise 9.2 #2)
    final Map<String, ({bool ok, String why})> geo = {
      'accra is in ghana': (ok: true, why: 'Accra is the capital city of Ghana → True (T)'),
      'lagos is in nigeria': (ok: true, why: 'Lagos is a major city in Nigeria → True (T)'),
      'accra is in nigeria': (ok: false, why: 'Accra is in Ghana, NOT Nigeria → False (F)'),
      'lagos is in ghana': (ok: false, why: 'Lagos is in Nigeria, NOT Ghana → False (F)'),
      'abuja is in nigeria': (ok: true, why: 'Abuja is the capital of Nigeria → True (T)'),
      'abuja is in ghana': (ok: false, why: 'Abuja is in Nigeria, NOT Ghana → False (F)'),
    };
    if (geo.containsKey(low)) {
      final g = geo[low]!;
      return (isTrue: g.ok, proof: g.why);
    }

    // Explicit T / F shortcuts
    if (low == 'true' || low == 't') return (isTrue: true, proof: 'Given as True (T)');
    if (low == 'false' || low == 'f') return (isTrue: false, proof: 'Given as False (F)');

    throw FormatException(
      'Could not automatically verify "$s". Try a math clause (like "3 + 8 = 11", "4 is an even number") or geography fact (like "Accra is in Ghana"), or type "True"/"False".',
    );
  }

  static TrueFalseResult _solveCompoundAndOr(
      String pRaw,
      String connKey,
      String qRaw,
      ) {
    if (pRaw.trim().isEmpty || qRaw.trim().isEmpty) {
      throw const FormatException(
        'Please enter both Statement 1 (P) and Statement 2 (Q).',
      );
    }
    final bool isAnd = connKey.toUpperCase() == 'AND';
    final pEval = _evalSubClause(pRaw);
    final qEval = _evalSubClause(qRaw);
    final bool isTrue =
    isAnd ? (pEval.isTrue && qEval.isTrue) : (pEval.isTrue || qEval.isTrue);

    final String sym = isAnd ? '\\land' : '\\lor';
    final String word = isAnd ? 'AND' : 'OR';
    final String pCode = pEval.isTrue ? 'T' : 'F';
    final String qCode = qEval.isTrue ? 'T' : 'F';
    final String resCode = isTrue ? 'T' : 'F';
    final String verdict = isTrue ? 'True (T)' : 'False (F)';

    final String ruleDesc = isAnd
        ? '• **Strict AND Rule (\$P \\land Q\$):** An **AND** statement is **TRUE** ONLY when **BOTH** parts are True! If even ONE part is False, the whole statement becomes **FALSE (F)**.'
        : '• **Friendly OR Rule (\$P \\lor Q\$):** An **OR** statement is **TRUE** whenever **AT LEAST ONE** part is True! It is **FALSE (F)** ONLY when **BOTH** parts are False.';

    final String tableBox =
        '\\begin{array}{|c|c|c|} \\hline '
        '\\textbf{Part 1 } (P) & \\textbf{Part 2 } (Q) & \\textbf{Result } (P $sym Q) \\\\ \\hline '
        '\\mathbf{$pCode} & \\mathbf{$qCode} & \\mathbf{$resCode} \\; (\\text{$verdict}) \\\\ \\hline '
        '\\end{array}';

    return TrueFalseResult(
      shapeType: 5,
      isTrue: isTrue,
      finalAnswersLaTeX: {
        'Part 1 (P)': '\\mathbf{\\text{${pEval.isTrue ? 'True (T)' : 'False (F)'}}}',
        'Part 2 (Q)': '\\mathbf{\\text{${qEval.isTrue ? 'True (T)' : 'False (F)'}}}',
        'Combined ($word)': '\\mathbf{\\text{$verdict}}',
      },
      workingsLaTeX: [
        '\\textbf{Compound Statement: } \\text{${_esc(pRaw.trim())}} \\; \\textbf{$word} \\; \\text{${_esc(qRaw.trim())}}',
        '',
        'P : \\; \\text{${_esc(pRaw.trim())}} \\implies \\mathbf{$pCode}',
        'Q : \\; \\text{${_esc(qRaw.trim())}} \\implies \\mathbf{$qCode}',
        'P $sym Q = $pCode $sym $qCode = \\mathbf{$resCode} \\; (\\mathbf{\\text{$verdict}})',
      ],
      steps: [
        TrueFalseStep(
          title: 'Step 1: Split Into Two Simple Statements (\$P\$ and \$Q\$)',
          description:
          '• Always break a compound sentence at the connecting word (**$word**) and test each half on its own!',
          mathLinesLaTeX: [
            'P : \\; \\text{${_esc(pRaw.trim())}}',
            'Q : \\; \\text{${_esc(qRaw.trim())}}',
          ],
        ),
        TrueFalseStep(
          title: 'Step 2: Find the Truth Value of Each Half Independently',
          description:
          '• **Part 1 (\$P\$):** ${pEval.proof}\n'
              '• **Part 2 (\$Q\$):** ${qEval.proof}',
          mathLinesLaTeX: ['P = \\mathbf{$pCode}, \\qquad Q = \\mathbf{$qCode}'],
        ),
        TrueFalseStep(
          title: 'Step 3: Combine \$P\$ and \$Q\$ Using the $word Rule (\$P $sym Q\$)',
          description:
          '$ruleDesc\n'
              '• Combining **$pCode $word $qCode** gives **\$$resCode\$ ($verdict)**!',
          mathLinesLaTeX: [tableBox],
        ),
      ],
      canvasData: TrueFalseCanvasData(
        diagramMode: 2,
        isTrue: isTrue,
        headerLaTeX: '\\text{Compound $word Evaluation: } P $sym Q',
        subHeaderLaTeX: '$pCode $sym $qCode = \\mathbf{\\text{$verdict}}',
        card1Title: 'Part 1 (P)',
        card1LaTeX: '\\mathbf{$pCode}',
        card2Title: 'Part 2 (Q)',
        card2LaTeX: '\\mathbf{$qCode}',
        card3Title: 'Combined',
        card3LaTeX: '\\mathbf{$resCode}',
        mainBoxLaTeX: tableBox,
        bottomSummaryLaTeX: '\\therefore \\; P $sym Q \\text{ is } \\mathbf{\\text{$verdict}}',
      ),
    );
  }

  // ===========================================================================
  // SHAPE 6: GEOMETRY, ALGEBRA & GENERAL KNOWLEDGE FACTS (Ex 5c, Ex 9.2 #1)
  // ===========================================================================
  static TrueFalseResult _solveKnowledgeFact(String key, String customFallback) {
    final Map<
        String,
        ({
        String stmt,
        bool isTrue,
        String concept,
        String proofDesc,
        List<String> proofLines,
        })> db = {
      'geo_square_rect': (
      stmt: 'A square is a rectangle.',
      isTrue: true,
      concept: 'Quadrilateral Hierarchy',
      proofDesc:
      '• **Definition of a Rectangle:** Any 4-sided shape (quadrilateral) whose **4 interior angles are all \$90^\\circ\$** (and opposite sides are equal & parallel).\n'
          '• Does a **square** have 4 right angles (\$90^\\circ\$) and equal parallel opposite sides? **YES!** (It just has the extra bonus that *all 4* sides are equal!)\n'
          '• **Mathematically Exact Verdict:** Every square IS a special kind of rectangle → **TRUE (T)**! *(Note: the reverse — "A rectangle is a square" — is False!)*',
      proofLines: [
        '\\text{Square angles} = 90^\\circ, 90^\\circ, 90^\\circ, 90^\\circ \\; \\checkmark',
        '\\text{Square} \\subset \\text{Rectangles} \\implies \\mathbf{\\text{True (T)}}',
      ],
      ),
      'geo_trap_rect': (
      stmt: 'A trapezium is a rectangle.',
      isTrue: false,
      concept: 'Quadrilateral Properties',
      proofDesc:
      '• A **trapezium** only requires **ONE pair** of parallel sides (its angles do NOT have to be \$90^\\circ\$!).\n'
          '• A **rectangle** requires **TWO pairs** of parallel sides AND **four \$90^\\circ\$ angles**.\n'
          '• Because most trapeziums fail those requirements, "A trapezium is a rectangle" is **FALSE (F)**!',
      proofLines: [
        '\\text{Trapezium: only 1 pair of parallel sides (angles need not be } 90^\\circ\\text{)}',
        '\\therefore \\; \\mathbf{\\text{False (F)}}',
      ],
      ),
      'geo_circle_rad': (
      stmt: 'Every circle has a radius.',
      isTrue: true,
      concept: 'Definition of a Circle',
      proofDesc:
      '• By definition, a **circle** is the set of all points at a fixed positive distance (**the radius \$r\$**) from a fixed centre.\n'
          '• Therefore, every circle MUST have a radius → **TRUE (T)**!',
      proofLines: ['r > 0 \\text{ defines every circle} \\implies \\mathbf{\\text{True (T)}}'],
      ),
      'cal_april': (
      stmt: 'There are 31 days in April.',
      isTrue: false,
      concept: 'Calendar Facts',
      proofDesc:
      '• Remember the famous rhyme: *"30 days hath September, **April**, June, and November; all the rest have 31 (except February)!"*\n'
          '• April has only **30 days**, NOT 31 → **FALSE (F)**!',
      proofLines: ['\\text{Days in April} = 30 \\neq 31 \\implies \\mathbf{\\text{False (F)}}'],
      ),
      'num_prime_even': (
      stmt: 'Prime numbers are not even numbers.',
      isTrue: false,
      concept: 'Counterexample Proof',
      proofDesc:
      '• **Watch Out (Famous WAEC Trap!):** Almost all prime numbers are odd (3, 5, 7, 11, 13, ...) — EXCEPT ONE!\n'
          '• **Counterexample: The number 2!** Its factors are \$\\{1, 2\\}\$ (so **2 IS prime**) AND \$2 \\div 2 = 1\$ rem \$0\$ (so **2 IS even**)!\n'
          '• One single counterexample disproves the entire claim → **FALSE (F)**!',
      proofLines: [
        '\\text{Counterexample: } 2 \\text{ is BOTH prime and even!}',
        '\\therefore \\; \\mathbf{\\text{False (F)}}',
      ],
      ),
      'geo_scalene': (
      stmt: 'A scalene triangle has only two sides equal.',
      isTrue: false,
      concept: 'Types of Triangles',
      proofDesc:
      '• Compare the 3 triangle types carefully:\n'
          '  1. **Equilateral:** ALL 3 sides equal.\n'
          '  2. **Isosceles:** **TWO** sides equal.\n'
          '  3. **Scalene:** **NO** sides equal (all 3 sides have different lengths!).\n'
          '• Saying a scalene triangle has two equal sides mixes it up with an isosceles triangle → **FALSE (F)**!',
      proofLines: [
        '\\text{Scalene} \\implies \\text{0 equal sides (Isosceles has 2)}',
        '\\therefore \\; \\mathbf{\\text{False (F)}}',
      ],
      ),
      'geo_equilateral': (
      stmt: 'An equilateral triangle has all its angles equal.',
      isTrue: true,
      concept: 'Equilateral Triangles',
      proofDesc:
      '• In an **equilateral triangle**, all 3 sides are equal, so all 3 interior angles are equal too!\n'
          '• Since the angles in a triangle sum to \$180^\\circ\$, each angle equals **\$180^\\circ \\div 3 = 60^\\circ\$** → **TRUE (T)**!',
      proofLines: [
        '\\text{Each angle} = \\frac{180^\\circ}{3} = 60^\\circ \\implies \\mathbf{\\text{True (T)}}',
      ],
      ),
      'geo_angles_deg': (
      stmt: 'Angles can be measured in degrees.',
      isTrue: true,
      concept: 'Measurement of Angles',
      proofDesc:
      '• Degrees (\$^\\circ\$) are the standard unit on a protractor for measuring angles (a full turn = \$360^\\circ\$) → **TRUE (T)**!',
      proofLines: ['1 \\text{ full revolution} = 360^\\circ \\implies \\mathbf{\\text{True (T)}}'],
      ),
      'alg_diff_sq': (
      stmt: '(x − y)² = (x − y)(x + y).',
      isTrue: false,
      concept: 'Algebraic Expansion vs. Difference of Squares',
      proofDesc:
      '• **Expand Both Sides to Catch the Trap!**\n'
          '  1. **LHS:** \$(x - y)^2 = (x - y)(x - y) = x^2 - 2xy + y^2\$.\n'
          '  2. **RHS:** \$(x - y)(x + y) = x^2 - y^2\$ (Difference of Two Squares!).\n'
          '• **Number Counterexample (\$x = 5, y = 2\$):** LHS \$= (5 - 2)^2 = 3^2 = 9\$, while RHS \$= (5 - 2)(5 + 2) = 3 \\times 7 = 21\$ (\$9 \\neq 21\$)!\n'
          '• Therefore the algebraic identity is **FALSE (F)**!',
      proofLines: [
        '\\text{LHS} = (x - y)^2 = x^2 - 2xy + y^2',
        '\\text{RHS} = (x - y)(x + y) = x^2 - y^2',
        '\\text{Test } x = 5, y = 2: \\; \\text{LHS} = 9 \\neq 21 = \\text{RHS} \\implies \\mathbf{\\text{False (F)}}',
      ],
      ),
      'geo_kite_adj': (
      stmt: 'The pair of adjacent sides are equal in a kite.',
      isTrue: true,
      concept: 'Properties of a Kite',
      proofDesc:
      '• By definition, a **kite** is a quadrilateral with **two distinct pairs of equal adjacent sides** (sides that touch each other at a vertex) → **TRUE (T)**!',
      proofLines: ['\\text{Kite has two pairs of equal adjacent sides} \\implies \\mathbf{\\text{True (T)}}'],
      ),
      'geo_rhombus_opp': (
      stmt: 'The opposite angles of a rhombus are equal.',
      isTrue: true,
      concept: 'Properties of a Rhombus',
      proofDesc:
      '• Every **rhombus** is a special parallelogram (with all 4 sides equal), and in EVERY parallelogram, **opposite angles are always equal** → **TRUE (T)**!',
      proofLines: ['\\text{Rhombus is a parallelogram} \\implies \\text{opposite angles equal} \\implies \\mathbf{\\text{True (T)}}'],
      ),
    };

    final rec = db[key] ?? db['geo_square_rect']!;
    final String verdict = rec.isTrue ? 'True (T)' : 'False (F)';
    final String tableBox =
        '\\begin{array}{|l|c|} \\hline '
        '\\textbf{Topic Concept} & \\text{${rec.concept}} \\\\ \\hline '
        '\\textbf{Verified Verdict} & \\mathbf{\\text{$verdict}} \\\\ \\hline '
        '\\end{array}';

    return TrueFalseResult(
      shapeType: 6,
      isTrue: rec.isTrue,
      finalAnswersLaTeX: {
        'Concept Tested': '\\text{${rec.concept}}',
        'Truth Value': '\\mathbf{\\text{$verdict}}',
      },
      workingsLaTeX: [
        '\\textbf{Statement: } \\text{${_esc(rec.stmt)}}',
        '',
        ...rec.proofLines,
      ],
      steps: [
        TrueFalseStep(
          title: 'Step 1: Identify the Mathematical Concept (${rec.concept})',
          description:
          '• Read the claim carefully: **"${rec.stmt}"**.\n'
              '• To decide whether a statement is True or False, we always check the **exact mathematical definition** or search for a **counterexample**!',
          mathLinesLaTeX: ['\\text{${_esc(rec.stmt)}}'],
        ),
        TrueFalseStep(
          title: 'Step 2: Check Definition, Expansion, or Counterexample',
          description: rec.proofDesc,
          mathLinesLaTeX: rec.proofLines,
        ),
      ],
      canvasData: TrueFalseCanvasData(
        diagramMode: 2,
        isTrue: rec.isTrue,
        headerLaTeX: '\\text{Concept Truth Check: ${_esc(rec.stmt)}}',
        subHeaderLaTeX: '\\text{Verdict: } \\mathbf{\\text{$verdict}}',
        card1Title: 'Concept',
        card1LaTeX: '\\text{${rec.concept}}',
        card2Title: 'Code',
        card2LaTeX: '\\mathbf{\\text{${rec.isTrue ? 'T' : 'F'}}}',
        card3Title: 'Verdict',
        card3LaTeX: '\\mathbf{\\text{$verdict}}',
        mainBoxLaTeX: tableBox,
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{$verdict}}',
      ),
    );
  }
}