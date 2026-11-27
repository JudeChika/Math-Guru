import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'simple_statements_models.dart';

/// Private recursive-descent BODMAS parser class so mutually recursive
/// `parseExpr`, `parseTerm`, `parsePow`, and `parseUnary` methods are always in scope.
class _SsBodmasParser {
  final String s;
  int pos = 0;

  _SsBodmasParser(this.s);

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
      if (op == '/' && r == 0) throw const FormatException('div0');
      v = op == '*' ? v * r : v / r;
    }
    return v;
  }

  double parsePow() {
    double v = parseUnary();
    if (pos < s.length && s[pos] == '^') {
      pos++;
      final double exp = parsePow();
      v = math.pow(v, exp).toDouble();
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
        throw const FormatException('paren');
      }
      pos++;
      return v;
    }
    final int start = pos;
    while (pos < s.length && RegExp(r'[0-9\.]').hasMatch(s[pos])) {
      pos++;
    }
    if (start == pos) throw const FormatException('num');
    return double.parse(s.substring(start, pos));
  }
}

/// Internal analysis record for a single expression/sentence.
class _SingleAnalysis {
  final String rawText;
  final String displayLaTeX;
  final bool isSentence;
  final bool isStatement;
  final String sentenceKind;
  final String gate1Note;
  final String gate2Reason;
  final String gate3Reason;
  final String truthLabel; // 'True (T)', 'False (F)', 'T or F (Depends on context)', 'N/A'
  final String truthCode; // 'T', 'F', 'T/F', '—'
  final String? mathEvalNote;

  const _SingleAnalysis({
    required this.rawText,
    required this.displayLaTeX,
    required this.isSentence,
    required this.isStatement,
    required this.sentenceKind,
    required this.gate1Note,
    required this.gate2Reason,
    required this.gate3Reason,
    required this.truthLabel,
    required this.truthCode,
    this.mathEvalNote,
  });
}

class SimpleStatementsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<SimpleStatementPreset> examPresets = [
    SimpleStatementPreset(
      chipLabel: "Statement (True): Osogbo is the capital of Osun State.",
      categoryTag: "Simple Statement",
      expression: "Osogbo is the capital of Osun State.",
      symbolLetter: "p",
    ),
    SimpleStatementPreset(
      chipLabel: "Statement (False!): 5 is greater than 7.",
      categoryTag: "False Statement",
      expression: "5 is greater than 7.",
      symbolLetter: "q",
    ),
    SimpleStatementPreset(
      chipLabel: "Math Relation: 7 + 5 ≠ 12",
      categoryTag: "Math Statement",
      expression: "7 + 5 ≠ 12",
      symbolLetter: "p",
    ),
    SimpleStatementPreset(
      chipLabel: "Math Inequality: 28 + 2 ≥ 26",
      categoryTag: "Math Statement",
      expression: "28 + 2 ≥ 26",
      symbolLetter: "r",
    ),
    SimpleStatementPreset(
      chipLabel: "False Claim (Still Statement!): Men can be pregnant.",
      categoryTag: "False Statement",
      expression: "Men can be pregnant.",
      symbolLetter: "p",
    ),
    SimpleStatementPreset(
      chipLabel: "Interrogative (Question): What is the value of π?",
      categoryTag: "Not a Statement",
      expression: "What is the value of π?",
      symbolLetter: "p",
    ),
    SimpleStatementPreset(
      chipLabel: "Imperative (Command): Sit down!",
      categoryTag: "Not a Statement",
      expression: "Sit down!",
      symbolLetter: "p",
    ),
    SimpleStatementPreset(
      chipLabel: "Optative (Wish): How I wish I was a mathematician.",
      categoryTag: "Not a Statement",
      expression: "How I wish I was a mathematician.",
      symbolLetter: "p",
    ),
    SimpleStatementPreset(
      chipLabel: "Exclamatory: What a good mathematician!",
      categoryTag: "Not a Statement",
      expression: "What a good mathematician!",
      symbolLetter: "p",
    ),
    SimpleStatementPreset(
      chipLabel: "Opinion: You are too good.",
      categoryTag: "Not a Statement",
      expression: "You are too good.",
      symbolLetter: "p",
    ),
    SimpleStatementPreset(
      chipLabel: "Phrase (Not a Sentence!): As good as gold.",
      categoryTag: "Phrase",
      expression: "As good as gold.",
      symbolLetter: "p",
    ),
    SimpleStatementPreset(
      chipLabel: "Context Statement: My brother is 25 years old.",
      categoryTag: "Context Statement",
      expression: "My brother is 25 years old.",
      symbolLetter: "p",
    ),
    SimpleStatementPreset(
      chipLabel: "Batch Exam Table (5 Mixed Expressions)",
      categoryTag: "Batch Table",
      isBatch: true,
      batchItems: [
        "My brother is 25 years old.",
        "Sit down!",
        "As good as gold.",
        "2 × 6 = 9",
        "Who is outside the gate?",
      ],
    ),
  ];

  static String _escapeTexText(String s) {
    return s
        .replaceAll('\\', '')
        .replaceAll('{', '\\{')
        .replaceAll('}', '\\}')
        .replaceAll('%', '\\%')
        .replaceAll('&', '\\&')
        .replaceAll('_', '\\_')
        .replaceAll('#', '\\#')
        .replaceAll('^', '')
        .replaceAll('π', 'pi');
  }

  /// Renders a sentence or math relation safely for Math.tex display.
  static String _exprToDisplayLaTeX(String raw) {
    final String t = raw.trim();
    if (t.isEmpty) return '\\square';

    // Pure math expression (numbers, operators, single letters, sets, pi)
    final bool looksPureMath = RegExp(
      r'^[0-9a-zA-Z\s\+\-\−\*×÷/\(\)\{\},\.=≠<>≤≥∈∉π²³!]+$',
    ).hasMatch(t) &&
        RegExp(r'[=≠<>≤≥∈∉]').hasMatch(t) &&
        !RegExp(r'\b[a-zA-Z]{3,}\b').hasMatch(
          t.replaceAll(RegExp(r'\bpi\b', caseSensitive: false), ''),
        );

    if (looksPureMath) {
      return t
          .replaceAll('×', ' \\times ')
          .replaceAll('*', ' \\times ')
          .replaceAll('÷', ' \\div ')
          .replaceAll('−', '-')
          .replaceAll('!=', ' \\neq ')
          .replaceAll('≠', ' \\neq ')
          .replaceAll('<=', ' \\le ')
          .replaceAll('≤', ' \\le ')
          .replaceAll('>=', ' \\ge ')
          .replaceAll('≥', ' \\ge ')
          .replaceAll('∈', ' \\in ')
          .replaceAll('∉', ' \\notin ')
          .replaceAll('π', '\\pi ')
          .replaceAll('²', '^2')
          .replaceAll('³', '^3')
          .replaceAll('{', '\\{')
          .replaceAll('}', '\\}');
    }
    return '\\text{${_escapeTexText(t)}}';
  }

  /// Safe BODMAS recursive-descent arithmetic evaluator for simple numeric expressions like "28 + 2", "7 + 5", "2 * 6".
  static double? _evalSimpleArithmetic(String raw) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(' ', '');
    if (s.isEmpty) return null;
    if (!RegExp(r'^[0-9\+\-\*/\.\(\)\^]+$').hasMatch(s)) return null;
    try {
      final _SsBodmasParser parser = _SsBodmasParser(s);
      final double res = parser.parseExpr();
      if (parser.pos != s.length || res.isNaN || res.isInfinite) return null;
      return res;
    } catch (_) {
      return null;
    }
  }

  static String _fmtNum(double v) {
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    return v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  /// Attempts to evaluate a mathematical statement like `7 + 5 ≠ 12`, `28 + 2 ≥ 26`,
  /// `5 is greater than 7`, or `17 is a factor of 51`.
  static ({bool isTrue, String proof})? _tryEvaluateMathStatement(String raw) {
    String s = raw.trim();
    if (s.endsWith('.')) s = s.substring(0, s.length - 1).trim();
    final String low = s.toLowerCase();

    // Word-form inequalities/equalities: "5 is greater than 7"
    final List<({String phrase, String sym})> wordOps = [
      (phrase: 'is greater than or equal to', sym: '>='),
      (phrase: 'is less than or equal to', sym: '<='),
      (phrase: 'is not equal to', sym: '!='),
      (phrase: 'is greater than', sym: '>'),
      (phrase: 'is less than', sym: '<'),
      (phrase: 'is equal to', sym: '='),
      (phrase: 'equals', sym: '='),
    ];
    for (final w in wordOps) {
      if (low.contains(w.phrase)) {
        final int idx = low.indexOf(w.phrase);
        final String lStr = s.substring(0, idx).trim();
        final String rStr = s.substring(idx + w.phrase.length).trim();
        final double? lv = _evalSimpleArithmetic(lStr);
        final double? rv = _evalSimpleArithmetic(rStr);
        if (lv != null && rv != null) {
          return _compareValues(lv, rv, w.sym);
        }
      }
    }

    // Symbolic math relations: !=, ≠, <=, ≤, >=, ≥, =, >, <
    final RegExp relReg = RegExp(r'^(.+?)\s*(!=|≠|<=|≤|>=|≥|=|>|<)\s*(.+)$');
    final Match? rm = relReg.firstMatch(s);
    if (rm != null) {
      final double? lv = _evalSimpleArithmetic(rm.group(1)!);
      final double? rv = _evalSimpleArithmetic(rm.group(3)!);
      if (lv != null && rv != null) {
        final String op = rm.group(2)!
            .replaceAll('≠', '!=')
            .replaceAll('≤', '<=')
            .replaceAll('≥', '>=');
        return _compareValues(lv, rv, op);
      }
    }

    // Factor / Multiple checks: "17 is a factor of 51"
    final Match? facMatch =
    RegExp(r'^(\d+)\s+is\s+a\s+factor\s+of\s+(\d+)$').firstMatch(low);
    if (facMatch != null) {
      final int a = int.parse(facMatch.group(1)!);
      final int b = int.parse(facMatch.group(2)!);
      if (a != 0) {
        final bool ok = b % a == 0;
        final int q = b ~/ a;
        final int rem = b % a;
        return (
        isTrue: ok,
        proof: ok
            ? '$b ÷ $a = $q with remainder 0 (exact!), so $a IS a factor of $b.'
            : '$b ÷ $a = $q remainder $rem (not 0), so $a is NOT a factor of $b.',
        );
      }
    }

    // Set of odd / even / prime numbers: "{4, 6, 8} is a set of odd numbers"
    final Match? setMatch = RegExp(
      r'^[\{\[]([\d\s,]+)[\}\]]\s+is\s+a\s+set\s+of\s+(odd|even|prime)\s+numbers$',
    ).firstMatch(low);
    if (setMatch != null) {
      final List<int> nums = setMatch
          .group(1)!
          .split(',')
          .map((e) => int.tryParse(e.trim()))
          .whereType<int>()
          .toList();
      final String kind = setMatch.group(2)!;
      if (nums.isNotEmpty) {
        if (kind == 'odd') {
          final List<int> fails = nums.where((n) => n % 2 == 0).toList();
          return (
          isTrue: fails.isEmpty,
          proof: fails.isEmpty
              ? 'Every number in {${nums.join(', ')}} leaves remainder 1 when divided by 2, so all are odd.'
              : 'Numbers like ${fails.join(', ')} are divisible by 2 (EVEN, not odd), so the statement is False!',
          );
        } else if (kind == 'even') {
          final List<int> fails = nums.where((n) => n % 2 != 0).toList();
          return (
          isTrue: fails.isEmpty,
          proof: fails.isEmpty
              ? 'Every number in {${nums.join(', ')}} is divisible by 2, so all are even.'
              : 'Numbers like ${fails.join(', ')} are ODD, not even, so the statement is False!',
          );
        } else {
          bool isPrime(int n) {
            if (n < 2) return false;
            for (int d = 2; d * d <= n; d++) {
              if (n % d == 0) return false;
            }
            return true;
          }
          final List<int> fails = nums.where((n) => !isPrime(n)).toList();
          return (
          isTrue: fails.isEmpty,
          proof: fails.isEmpty
              ? 'Every number in {${nums.join(', ')}} has exactly two factors (1 and itself), so all are prime.'
              : 'Notice ${fails.join(', ')} is NOT a prime number (remember: 1 is NOT prime!), so the statement is False!',
          );
        }
      }
    }

    return null;
  }

  static ({bool isTrue, String proof}) _compareValues(
      double l,
      double r,
      String op,
      ) {
    final String ls = _fmtNum(l);
    final String rs = _fmtNum(r);
    switch (op) {
      case '=':
        final bool ok = (l - r).abs() < 1e-9;
        return (
        isTrue: ok,
        proof: 'Evaluating LHS = $ls and RHS = $rs. Since $ls ${ok ? '=' : '≠'} $rs, the statement is ${ok ? 'True (T)' : 'False (F)'}.',
        );
      case '!=':
        final bool ok = (l - r).abs() >= 1e-9;
        return (
        isTrue: ok,
        proof: 'Evaluating LHS = $ls and RHS = $rs. The claim says "$ls is NOT equal to $rs", which is ${ok ? 'True (T)' : 'False (F) because $ls actually EQUALS $rs'}!',
        );
      case '>':
        final bool ok = l > r;
        return (
        isTrue: ok,
        proof: 'Evaluating LHS = $ls and RHS = $rs. Is $ls strictly greater than $rs? ${ok ? 'Yes → True (T)!' : 'No → False (F)!'}',
        );
      case '<':
        final bool ok = l < r;
        return (
        isTrue: ok,
        proof: 'Evaluating LHS = $ls and RHS = $rs. Is $ls strictly less than $rs? ${ok ? 'Yes → True (T)!' : 'No → False (F)!'}',
        );
      case '>=':
        final bool ok = l >= r - 1e-9;
        return (
        isTrue: ok,
        proof: 'Evaluating LHS = $ls and RHS = $rs. Since ≥ means "greater than OR equal to", $ls ≥ $rs is ${ok ? 'True (T)!' : 'False (F)!'}',
        );
      default: // '<='
        final bool ok = l <= r + 1e-9;
        return (
        isTrue: ok,
        proof: 'Evaluating LHS = $ls and RHS = $rs. Since ≤ means "less than OR equal to", $ls ≤ $rs is ${ok ? 'True (T)!' : 'False (F)!'}',
        );
    }
  }

  /// Core deterministic analyzer for any single English or mathematical input.
  static _SingleAnalysis _analyzeSingle(String raw) {
    final String text = raw.trim();
    final String low = text.toLowerCase();
    final String cleanLow = low.replaceAll(RegExp(r'[.?!]+$'), '').trim();
    final String dispLaTeX = _exprToDisplayLaTeX(text);

    // -------------------------------------------------------------------------
    // GATE 1: CHECK IF IT IS A COMPLETE SENTENCE OR MATHEMATICAL RELATION
    // -------------------------------------------------------------------------
    final bool hasMathRel = RegExp(r'(!=|≠|<=|≤|>=|≥|=|>|<|∈|∉)').hasMatch(text);

    // Known textbook phrases (not complete sentences — no finite verb!)
    final bool isKnownPhrase = cleanLow == 'as good as gold' ||
        cleanLow == 'the bold and beautiful' ||
        cleanLow.startsWith('as ') && cleanLow.contains(' as ') && !RegExp(r'\b(is|are|was|were|be|am)\b').hasMatch(cleanLow);

    // Verb/predicate check for English inputs without math symbols
    final bool hasVerb = RegExp(
      r'\b(is|are|am|was|were|be|been|has|have|had|do|does|did|can|could|will|would|shall|should|may|might|must|wish|leave|sit|stand|get|take|come|go|open|close|shut|stop|remember|born|studied|study|understand|eats|eat|loves|love|says|said|exceeds|differs|equals|greater|less|move|moving|raining|rain|live|lives|run|runs|read|write|keep|bring|give|look|listen|pass|win)\b',
    ).hasMatch(cleanLow);

    if (!hasMathRel && (isKnownPhrase || !hasVerb)) {
      return _SingleAnalysis(
        rawText: text,
        displayLaTeX: dispLaTeX,
        isSentence: false,
        isStatement: false,
        sentenceKind: 'Phrase (Incomplete Thought)',
        gate1Note: 'Missing a main verb — it is just a phrase, NOT a complete sentence!',
        gate2Reason: 'Since it is not even a complete sentence, it cannot make a True or False claim.',
        gate3Reason: 'You cannot ask "Is \'$text\' true or false?" because nothing is being claimed about it!',
        truthLabel: 'N/A (Not a Statement)',
        truthCode: '—',
      );
    }

    // -------------------------------------------------------------------------
    // GATE 2: CHECK THE 4 DISQUALIFYING SENTENCE TYPES + OPINIONS/PROMISES
    // -------------------------------------------------------------------------
    // 2A. Optative (Wishes, prayers, hopes, personal vows)
    if (cleanLow.contains('how i wish') ||
        cleanLow.startsWith('i wish') ||
        cleanLow.startsWith('if only') ||
        cleanLow.startsWith('may god') ||
        cleanLow.startsWith('i hope') ||
        cleanLow == 'i must pass mathematics') {
      return _SingleAnalysis(
        rawText: text,
        displayLaTeX: dispLaTeX,
        isSentence: true,
        isStatement: false,
        sentenceKind: 'Optative Sentence (Wish / Desire)',
        gate1Note: 'Yes — it is a complete English sentence.',
        gate2Reason:
        'It expresses a **wish, hope, or personal desire** (an **Optative** sentence), NOT a factual claim!',
        gate3Reason:
        'A wish or personal goal cannot be judged strictly True (\$T\$) or False (\$F\$).',
        truthLabel: 'N/A (Not a Statement)',
        truthCode: '—',
      );
    }

    // 2B. Interrogative (Questions)
    final bool startsQuestionWord = RegExp(
      r'^(what|who|where|when|why|which|whose|whom|how|is|are|am|was|were|do|does|did|can|could|will|would|shall|should|have|has)\b',
    ).hasMatch(cleanLow);
    final bool isExclamWhatHow =
        (cleanLow.startsWith('what a ') || cleanLow.startsWith('what an ') || cleanLow.startsWith('how ')) &&
            text.endsWith('!');

    if (text.endsWith('?') || (startsQuestionWord && !isExclamWhatHow && !hasMathRel)) {
      return _SingleAnalysis(
        rawText: text,
        displayLaTeX: dispLaTeX,
        isSentence: true,
        isStatement: false,
        sentenceKind: 'Interrogative Sentence (Question)',
        gate1Note: 'Yes — it is a complete English sentence.',
        gate2Reason:
        'It asks a **question** (an **Interrogative** sentence) instead of declaring a fact!',
        gate3Reason:
        'You answer a question with information — you CANNOT label a question itself as True (\$T\$) or False (\$F\$).',
        truthLabel: 'N/A (Not a Statement)',
        truthCode: '—',
      );
    }

    // 2C. Imperative (Commands / Orders / Requests — check BEFORE generic exclamation '!' so "Sit down!" is Imperative!)
    final bool startsCommand = RegExp(
      r'^(leave|sit|stand|get out|get up|take|come|go|open|close|shut|stop|be quiet|keep|write|bring|give|look|listen|do not|don\x27t|please|quiet)\b',
    ).hasMatch(cleanLow);
    if (startsCommand) {
      return _SingleAnalysis(
        rawText: text,
        displayLaTeX: dispLaTeX,
        isSentence: true,
        isStatement: false,
        sentenceKind: 'Imperative Sentence (Command / Order)',
        gate1Note: 'Yes — it is a complete English sentence (with implied subject "You").',
        gate2Reason:
        'It gives a **command, order, or instruction** (an **Imperative** sentence)!',
        gate3Reason:
        'A command can be obeyed or disobeyed, but it can NEVER be judged True (\$T\$) or False (\$F\$).',
        truthLabel: 'N/A (Not a Statement)',
        truthCode: '—',
      );
    }

    // 2D. Exclamatory (Sudden emotion / surprise)
    if (text.endsWith('!') || isExclamWhatHow || cleanLow.startsWith('what a ') || cleanLow.startsWith('what an ')) {
      return _SingleAnalysis(
        rawText: text,
        displayLaTeX: dispLaTeX,
        isSentence: true,
        isStatement: false,
        sentenceKind: 'Exclamatory Sentence (Emotion)',
        gate1Note: 'Yes — it is a complete English sentence.',
        gate2Reason:
        'It expresses **strong emotion, praise, or surprise** (an **Exclamatory** sentence)!',
        gate3Reason:
        'Feelings and exclamations cannot be tested as strictly True (\$T\$) or False (\$F\$).',
        truthLabel: 'N/A (Not a Statement)',
        truthCode: '—',
      );
    }

    // 2E. Subjective Opinion / Personal Feeling / Open Conditional Promise (from textbook Ex 2b, Ex 9.1 #6, Ex 9.4 #1g)
    if (cleanLow == 'you are too good' ||
        cleanLow.contains('too good') ||
        cleanLow.contains('i remember when') ||
        cleanLow.contains('are hard-working') ||
        cleanLow.contains('are hardworking') ||
        cleanLow.startsWith('if i come')) {
      return _SingleAnalysis(
        rawText: text,
        displayLaTeX: dispLaTeX,
        isSentence: true,
        isStatement: false,
        sentenceKind: 'Personal Feeling / Opinion / Open Promise',
        gate1Note: 'Yes — it is a grammatically complete sentence.',
        gate2Reason:
        'It expresses a **subjective opinion, personal memory, or unverified future promise** rather than an objective fact!',
        gate3Reason:
        'Different people could disagree (or it depends on an open "if"), so it cannot be given a strict logical truth value (\$T\$ or \$F\$).',
        truthLabel: 'N/A (Not a Statement)',
        truthCode: '—',
      );
    }

    // -------------------------------------------------------------------------
    // GATE 3: IT IS A LOGICAL STATEMENT! NOW DETERMINE ITS TRUTH VALUE (T / F)
    // -------------------------------------------------------------------------
    final mathEval = _tryEvaluateMathStatement(text);
    if (mathEval != null) {
      return _SingleAnalysis(
        rawText: text,
        displayLaTeX: dispLaTeX,
        isSentence: true,
        isStatement: true,
        sentenceKind: 'Declarative Mathematical Statement',
        gate1Note: 'Yes — it is a complete mathematical sentence with a relation symbol.',
        gate2Reason: 'It makes a clear mathematical declaration (not a question, command, wish, or exclamation).',
        gate3Reason: mathEval.proof,
        truthLabel: mathEval.isTrue ? 'True (T)' : 'False (F)',
        truthCode: mathEval.isTrue ? 'T' : 'F',
        mathEvalNote: mathEval.proof,
      );
    }

    // Known textbook & curriculum factual statements
    final Map<String, ({bool isTrue, String why})> knownFacts = {
      'all men are born by women': (
      isTrue: true,
      why: 'Biologically, every human male is born by a woman — so this declaration is **True (\$T\$)**.',
      ),
      'algebra is a branch of mathematics': (
      isTrue: true,
      why: 'Algebra is one of the core branches of mathematics — so this is **True (\$T\$)**.',
      ),
      'osogbo is the capital of osun state': (
      isTrue: true,
      why: 'Osogbo is indeed the capital city of Osun State in Nigeria — **True (\$T\$)**.',
      ),
      'men can be pregnant': (
      isTrue: false,
      why: 'Biologically, men cannot get pregnant. **Watch Out!** Even though this claim is **False (\$F\$)**, it is STILL a valid **logical statement**!',
      ),
      'all women are beautiful': (
      isTrue: true,
      why: 'In Chapter 9 textbook examples, this is treated as a simple declarative proposition (having a single truth value in context).',
      ),
      'π is an irrational number': (
      isTrue: true,
      why: 'The number \$\\pi = 3.14159265\\dots\$ cannot be written as an exact fraction of two integers — **True (\$T\$)**.',
      ),
      'pi is an irrational number': (
      isTrue: true,
      why: 'The number \$\\pi = 3.14159265\\dots\$ is irrational — **True (\$T\$)**.',
      ),
      'nigeria is in west africa': (
      isTrue: true,
      why: 'Geographically, Nigeria is located in West Africa — **True (\$T\$)**.',
      ),
      'nigeria is an african country': (
      isTrue: true,
      why: 'Nigeria is a country on the African continent — **True (\$T\$)**.',
      ),
      'logic is a way of reasoning': (
      isTrue: true,
      why: 'By definition, logic is the formal study and method of valid reasoning — **True (\$T\$)**.',
      ),
      'all rectangles are parallelograms': (
      isTrue: true,
      why: 'Every rectangle has two pairs of parallel opposite sides, which satisfies the exact definition of a parallelogram — **True (\$T\$)**.',
      ),
      'a square is a rectangle': (
      isTrue: true,
      why: 'Every square has 4 right angles (\$90^\\circ\$) and opposite sides equal and parallel — so mathematically, every square IS a special rectangle (**True (\$T\$)**)!',
      ),
      'base angles of an isosceles triangle are equal': (
      isTrue: true,
      why: 'By the Isosceles Triangle Theorem, the two angles opposite the two equal sides are always equal — **True (\$T\$)**.',
      ),
      'the earth is conical in shape': (
      isTrue: false,
      why: 'The Earth is roughly spherical (an oblate spheroid), NOT a cone! It is a **False (\$F\$)** statement — and remember, a false declaration is STILL a logical statement!',
      ),
      'abuja is the capital of ghana': (
      isTrue: false,
      why: 'Abuja is the capital of Nigeria (Ghana\'s capital is Accra) — so this is a **False (\$F\$)** logical statement!',
      ),
      'abuja is the capital of nigeria': (
      isTrue: true,
      why: 'Abuja is the Federal Capital Territory of Nigeria — **True (\$T\$)**.',
      ),
      'ibadan is the largest town in nigeria': (
      isTrue: true,
      why: 'Ibadan is historically famous as one of the largest cities by land area in Nigeria — it is a clear declarative statement.',
      ),
    };

    if (knownFacts.containsKey(cleanLow)) {
      final f = knownFacts[cleanLow]!;
      return _SingleAnalysis(
        rawText: text,
        displayLaTeX: dispLaTeX,
        isSentence: true,
        isStatement: true,
        sentenceKind: 'Declarative Simple Statement',
        gate1Note: 'Yes — it is a complete declarative sentence.',
        gate2Reason: 'It declares a clear claim (not a question, command, wish, or exclamation).',
        gate3Reason: f.why,
        truthLabel: f.isTrue ? 'True (T)' : 'False (F)',
        truthCode: f.isTrue ? 'T' : 'F',
      );
    }

    // Any other complete declarative sentence (e.g. "My brother is 25 years old.", "The object is hot.", "Your bearing from here is North.")
    return _SingleAnalysis(
      rawText: text,
      displayLaTeX: dispLaTeX,
      isSentence: true,
      isStatement: true,
      sentenceKind: 'Declarative Simple Statement',
      gate1Note: 'Yes — it is a complete declarative sentence with a subject and verb.',
      gate2Reason: 'It makes a definite claim (not a question, command, wish, or exclamation).',
      gate3Reason:
      'In real life at any given moment, this claim is either **True (\$T\$)** OR **False (\$F\$)** — and NEVER both at the same time! Therefore it IS a valid **simple logical statement**.',
      truthLabel: 'T or F (Depends on Real-World Fact)',
      truthCode: 'T/F',
    );
  }

  // ===========================================================================
  // MASTER SOLVER — SINGLE MODE
  // ===========================================================================
  static SimpleStatementResult solveSingle({
    required String expressionRaw,
    String symbolLetterRaw = 'p',
  }) {
    try {
      final String expr = expressionRaw.trim();
      if (expr.isEmpty) {
        throw const FormatException(
          'Please enter a sentence, phrase, or mathematical expression to classify!',
        );
      }
      final String sym =
      symbolLetterRaw.trim().isEmpty ? 'p' : symbolLetterRaw.trim()[0];

      final _SingleAnalysis a = _analyzeSingle(expr);

      final String formalLine = a.isStatement
          ? '$sym : \\; ${a.displayLaTeX} \\quad (\\text{Truth Value: } \\mathbf{${a.truthLabel}})'
          : '${a.displayLaTeX} \\quad \\implies \\quad \\mathbf{\\text{NOT a Logical Statement}}';

      final List<SimpleStatementStep> steps = [
        SimpleStatementStep(
          title: 'Step 1 (Gate 1): Is It a Complete Sentence or Mathematical Relation?',
          description:
          '• **Golden Rule:** *"Every statement is a sentence, but NOT every sentence is a statement."*\n'
              '• Check whether the input expresses a complete thought (with a verb or a math symbol like \$=, \\neq, >, <, \\ge, \\le\$).\n'
              '• **Result:** ${a.isSentence ? '**PASS ✓** — ${a.gate1Note}' : '**STOP ✗** — ${a.gate1Note}'}',
          mathLinesLaTeX: [
            '\\text{Input: } ${a.displayLaTeX}',
            '\\text{Complete Sentence? } \\mathbf{${a.isSentence ? 'YES \\; \\checkmark' : 'NO \\; \\times'}}',
          ],
        ),
        SimpleStatementStep(
          title: 'Step 2 (Gate 2): Check the 4 Disqualifying Sentence Types',
          description:
          '• Remember the **4 types of sentences that are NEVER logical statements**:\n'
              '  1. **Interrogative** (Questions — e.g. *"Who are you?"*)\n'
              '  2. **Imperative** (Commands — e.g. *"Sit down!"*)\n'
              '  3. **Optative** (Wishes — e.g. *"How I wish..."*)\n'
              '  4. **Exclamatory / Subjective Feelings** (e.g. *"What a surprise!"*)\n'
              '• **Classification of your input:** **${a.sentenceKind}**.\n'
              '• **Result:** ${a.isStatement ? '**PASS ✓** — ${a.gate2Reason}' : '**REJECTED ✗** — ${a.gate2Reason}'}',
          mathLinesLaTeX: [
            '\\text{Type: } \\mathbf{\\text{${_escapeTexText(a.sentenceKind)}}}',
          ],
        ),
        SimpleStatementStep(
          title: 'Step 3 (Gate 3): Apply the "Either True or False, NOT Both" Test',
          description:
          '• A **simple logical statement (proposition)** MUST be strictly **True (\$T\$)** OR strictly **False (\$F\$)**, never both!\n'
              '• ${a.gate3Reason}'
              '${(a.isStatement && a.truthCode == 'F') ? '\n• **Watch Out (Common Exam Trap!):** Many students think a **False** sentence is "not a statement". WRONG! As long as we can say *"That is definitely False!"*, it **IS** a logical statement with truth value **F**!' : ''}',
          mathLinesLaTeX: [
            if (a.mathEvalNote != null) '\\text{${_escapeTexText(a.mathEvalNote!)}}',
            '\\text{Logical Statement? } \\mathbf{${a.isStatement ? 'YES \\; \\checkmark' : 'NO \\; \\times'}}',
          ],
        ),
        SimpleStatementStep(
          title: 'Step 4: Write the Formal Notation & Final Verdict',
          description: a.isStatement
              ? '• In mathematical logic, we label simple statements with letters like **\$p, q, r\$** (or **\$P, Q, R\$**).\n'
              '• Here **\$$sym\$** is a **simple logical statement** with truth value **${a.truthLabel}**!'
              : '• Because it failed **${a.isSentence ? 'Gate 2 / Gate 3' : 'Gate 1'}**, we conclude that it is **NOT a logical statement** (and has no truth value \$T\$ or \$F\$).',
          mathLinesLaTeX: ['\\therefore \\; $formalLine'],
        ),
      ];

      final Map<String, String> finalAnswers = {
        'Is it a Sentence?': a.isSentence
            ? '\\mathbf{\\text{YES } \\checkmark}'
            : '\\mathbf{\\text{NO } \\times \\; (\\text{Phrase})}',
        'Is it a Logical Statement?': a.isStatement
            ? '\\mathbf{\\text{YES } \\checkmark}'
            : '\\mathbf{\\text{NO } \\times}',
        'Sentence Category': '\\text{${_escapeTexText(a.sentenceKind)}}',
        'Truth Value': '\\mathbf{\\text{${_escapeTexText(a.truthLabel)}}}',
      };

      return SimpleStatementResult(
        isBatchMode: false,
        finalAnswersLaTeX: finalAnswers,
        workingsLaTeX: [
          '\\textbf{Expression to Classify: } ${a.displayLaTeX}',
          '',
          '\\text{Gate 1 (Complete Sentence?): } \\mathbf{${a.isSentence ? 'YES' : 'NO'}}',
          '\\text{Gate 2 (Type): } \\mathbf{\\text{${_escapeTexText(a.sentenceKind)}}}',
          '\\text{Gate 3 (True or False, not both?): } \\mathbf{${a.isStatement ? 'YES' : 'NO'}}',
          '',
          '\\therefore \\; $formalLine',
        ],
        steps: steps,
        canvasData: SimpleStatementCanvasData(
          isBatchMode: false,
          inputPreviewPlain: expr,
          gate1Pass: a.isSentence,
          gate1Note: a.isSentence ? 'Sentence ✓' : 'Phrase ✗',
          gate2Pass: a.isStatement,
          gate2Category: a.sentenceKind,
          gate3Pass: a.isStatement,
          verdictBadge:
          a.isStatement ? 'LOGICAL STATEMENT ($sym)' : 'NOT A STATEMENT',
          truthValueBadge: a.truthLabel,
          headerLaTeX: '\\text{3-Gate Statement Filter: } ${a.displayLaTeX}',
          subHeaderLaTeX: a.isStatement
              ? '\\text{PASSED all 3 gates } \\implies \\text{Valid Simple Statement!}'
              : '\\text{STOPPED at ${a.isSentence ? 'Gate 2' : 'Gate 1'} } \\implies \\text{NOT a Logical Statement}',
          card1Title: 'Sentence?',
          card1LaTeX: a.isSentence ? '\\mathbf{\\text{YES } \\checkmark}' : '\\mathbf{\\text{NO } \\times}',
          card2Title: 'Statement?',
          card2LaTeX: a.isStatement ? '\\mathbf{\\text{YES } \\checkmark}' : '\\mathbf{\\text{NO } \\times}',
          card3Title: 'Truth Value',
          card3LaTeX: '\\mathbf{\\text{${a.truthCode}}}',
          bottomSummaryLaTeX: '\\therefore \\; $formalLine',
        ),
      );
    } catch (e) {
      return SimpleStatementResult.error(
        isBatchMode: false,
        message: e is FormatException
            ? e.message
            : 'Please enter a sentence or math expression to classify.',
      );
    }
  }

  // ===========================================================================
  // MASTER SOLVER — BATCH EXAM TABLE MODE (Matches Textbook Table 9.3!)
  // ===========================================================================
  static SimpleStatementResult solveBatch(List<String> rawItems) {
    try {
      final List<String> cleaned =
      rawItems.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      if (cleaned.isEmpty) {
        throw const FormatException(
          'Please enter at least one expression in the batch table.',
        );
      }

      final List<_SingleAnalysis> items = cleaned.map(_analyzeSingle).toList();
      final int stmtCount = items.where((i) => i.isStatement).length;
      final int nonStmtCount = items.length - stmtCount;

      final StringBuffer tbl = StringBuffer();
      tbl.write(
        '\\begin{array}{|c|l|c|c|c|} \\hline '
            '\\textbf{\\#} & \\textbf{Expression} & \\textbf{Sentence?} & \\textbf{Statement?} & \\textbf{T or F} \\\\ \\hline ',
      );
      for (int i = 0; i < items.length; i++) {
        final it = items[i];
        tbl.write(
          '${i + 1} & ${it.displayLaTeX} & ${it.isSentence ? '\\checkmark' : '\\times'} & ${it.isStatement ? '\\mathbf{\\checkmark}' : '\\times'} & \\mathbf{\\text{${it.truthCode}}} \\\\ \\hline ',
        );
      }
      tbl.write('\\end{array}');
      final String tableLaTeX = tbl.toString();

      final List<SimpleStatementStep> steps = [];
      for (int i = 0; i < items.length; i++) {
        final it = items[i];
        steps.add(
          SimpleStatementStep(
            title: 'Item ${i + 1}: "${it.rawText}" → ${it.isStatement ? 'Statement (${it.truthCode})' : 'Not a Statement'}',
            description:
            '• **Sentence?** ${it.isSentence ? 'YES ✓' : 'NO ✗ (incomplete phrase)'} — **Type:** ${it.sentenceKind}.\n'
                '• **Why?** ${it.isStatement ? it.gate3Reason : it.gate2Reason}',
            mathLinesLaTeX: [
              '${it.displayLaTeX} \\implies \\text{Sentence: } ${it.isSentence ? '\\checkmark' : '\\times'}, \\; \\text{Statement: } ${it.isStatement ? '\\checkmark' : '\\times'}, \\; \\text{Truth: } \\mathbf{\\text{${it.truthCode}}}',
            ],
          ),
        );
      }

      return SimpleStatementResult(
        isBatchMode: true,
        finalAnswersLaTeX: {
          'Total Checked': '\\mathbf{${items.length}}',
          'Logical Statements': '\\mathbf{$stmtCount}',
          'Non-Statements': '\\mathbf{$nonStmtCount}',
        },
        workingsLaTeX: [
          '\\textbf{Complete Sentence vs. Statement Classification Table:}',
          tableLaTeX,
        ],
        steps: steps,
        canvasData: SimpleStatementCanvasData(
          isBatchMode: true,
          batchTableLaTeX: tableLaTeX,
          headerLaTeX: '\\text{Batch Classification Matrix (Sentence vs. Statement)}',
          subHeaderLaTeX:
          '$stmtCount \\text{ Logical Statement(s)} \\quad | \\quad $nonStmtCount \\text{ Non-Statement(s)}',
          card1Title: 'Total Items',
          card1LaTeX: '${items.length}',
          card2Title: 'Statements',
          card2LaTeX: '\\mathbf{$stmtCount}',
          card3Title: 'Non-Statements',
          card3LaTeX: '\\mathbf{$nonStmtCount}',
          bottomSummaryLaTeX:
          '\\text{Remember: Every statement is a sentence, but NOT every sentence is a statement!}',
        ),
      );
    } catch (e) {
      return SimpleStatementResult.error(
        isBatchMode: true,
        message: e is FormatException
            ? e.message
            : 'Please enter valid expressions in your batch list.',
      );
    }
  }
}