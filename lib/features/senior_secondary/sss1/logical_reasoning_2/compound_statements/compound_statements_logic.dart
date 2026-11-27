import 'compound_statements_models.dart';

class CompoundStatementsLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC PRACTICE PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<CompoundStatementPreset> examPresets = [
    CompoundStatementPreset(
      chipLabel: "Split 'and': Mark is fat and Joy is slim.",
      mode: 0,
      sentence: "Mark is fat and Joy is slim.",
      sym1: "P",
      sym2: "Q",
    ),
    CompoundStatementPreset(
      chipLabel: "Split 'but' (= AND!): Bidemi is rich but Adeleke is poor.",
      mode: 0,
      sentence: "Bidemi is rich but Adeleke is poor.",
      sym1: "P",
      sym2: "Q",
    ),
    CompoundStatementPreset(
      chipLabel: "Implied Subject ('or'): She is not intelligent or does not study.",
      mode: 0,
      sentence: "She is not intelligent or does not study.",
      sym1: "P",
      sym2: "Q",
    ),
    CompoundStatementPreset(
      chipLabel: "Split 'If... then': If Bayo studies hard, then he will pass.",
      mode: 0,
      sentence: "If Bayo studies hard, then he will pass.",
      sym1: "S",
      sym2: "R",
    ),
    CompoundStatementPreset(
      chipLabel: "Split 'if and only if': Goats can fly if and only if goats have wings.",
      mode: 0,
      sentence: "Goats can fly if and only if goats have wings.",
      sym1: "P",
      sym2: "Q",
    ),
    CompoundStatementPreset(
      chipLabel: "Split 'Neither... nor': Neither careless driving is safe nor speeding is wise.",
      mode: 0,
      sentence: "Neither careless driving is safe nor speeding is wise.",
      sym1: "X",
      sym2: "Y",
    ),
    CompoundStatementPreset(
      chipLabel: "Simple Statement Check: Abuja is the capital of Nigeria.",
      mode: 0,
      sentence: "Abuja is the capital of Nigeria.",
      sym1: "P",
      sym2: "Q",
    ),
    CompoundStatementPreset(
      chipLabel: "Combine (Same Subject): John is tall + John is handsome",
      mode: 1,
      sub1: "John is tall",
      sub2: "John is handsome",
      connectiveKey: "and",
      sym1: "P",
      sym2: "Q",
    ),
    CompoundStatementPreset(
      chipLabel: "Combine ('or'): It is cold + It is raining",
      mode: 1,
      sub1: "It is cold",
      sub2: "It is raining",
      connectiveKey: "or",
      sym1: "P",
      sym2: "Q",
    ),
    CompoundStatementPreset(
      chipLabel: "Combine ('If... then'): Jide is a youth corper + He has a degree",
      mode: 1,
      sub1: "Jide is a youth corper",
      sub2: "He has a degree",
      connectiveKey: "implies",
      sym1: "P",
      sym2: "Q",
    ),
  ];

  static String _esc(String s) {
    return s
        .replaceAll('\\', '')
        .replaceAll('{', '\\{')
        .replaceAll('}', '\\}')
        .replaceAll('%', '\\%')
        .replaceAll('&', '\\&')
        .replaceAll('_', '\\_')
        .replaceAll('#', '\\#');
  }

  static String _capFirst(String s) {
    final String t = s.trim();
    if (t.isEmpty) return '';
    return '${t[0].toUpperCase()}${t.substring(1)}';
  }

  static String _lowerFirst(String s) {
    final String t = s.trim();
    if (t.isEmpty) return '';
    // Keep proper nouns or single-letter "I" capitalized if obvious
    if (t.startsWith('I ') || t.startsWith('Nigeria') || t.startsWith('Abuja') ||
        t.startsWith('Lagos') || t.startsWith('Osogbo') || t.startsWith('Ikeja') ||
        t.startsWith('John') || t.startsWith('Mary') || t.startsWith('Mark') ||
        t.startsWith('Joy') || t.startsWith('Bidemi') || t.startsWith('Adeleke') ||
        t.startsWith('Bayo') || t.startsWith('Jide') || t.startsWith('Ayodeji')) {
      return t;
    }
    return '${t[0].toLowerCase()}${t.substring(1)}';
  }

  static String _stripEndPunct(String s) =>
      s.trim().replaceAll(RegExp(r'[.?!]+$'), '').trim();

  /// Checks whether the second clause starts directly with a verb/auxiliary (meaning its subject was omitted/implied!).
  static ({String restoredClause, String? restoredSubject}) _restoreImpliedSubject(
      String firstClause,
      String secondClause,
      ) {
    final String c2 = secondClause.trim();
    final String c2Low = c2.toLowerCase();

    final bool missingSubject = RegExp(
      r'^(is|are|was|were|has|have|had|does|do|did|can|cannot|will|would|not|never|plays|play|studies|study|prays|pray|preaches|works|passes|fails|failed)\b',
    ).hasMatch(c2Low);

    if (!missingSubject) {
      return (restoredClause: _capFirst(c2), restoredSubject: null);
    }

    // Extract the subject phrase before the main verb of clause 1
    final Match? subjMatch = RegExp(
      r'^(.+?)\s+(?:is|are|was|were|has|have|had|does|do|did|can|cannot|will|would|studies|study|plays|play|preaches|prays)\b',
      caseSensitive: false,
    ).firstMatch(firstClause.trim());

    if (subjMatch != null) {
      final String subj = subjMatch.group(1)!.trim();
      if (subj.isNotEmpty) {
        return (
        restoredClause: _capFirst('$subj $c2'),
        restoredSubject: subj,
        );
      }
    }

    // Fallback: take the first word of clause 1 (e.g. "She", "John", "He")
    final List<String> words = firstClause.trim().split(RegExp(r'\s+'));
    if (words.isNotEmpty) {
      final String subj = words.first;
      return (
      restoredClause: _capFirst('$subj $c2'),
      restoredSubject: subj,
      );
    }
    return (restoredClause: _capFirst(c2), restoredSubject: null);
  }

  // ===========================================================================
  // MODE 0: DECOMPOSE (SPLIT) ANY SENTENCE INTO SIMPLE vs. COMPOUND
  // ===========================================================================
  static CompoundStatementResult decompose({
    required String sentenceRaw,
    String sym1Raw = 'P',
    String sym2Raw = 'Q',
  }) {
    try {
      final String raw = sentenceRaw.trim();
      if (raw.isEmpty) {
        throw const FormatException(
          'Please enter a sentence to inspect and split into substatements.',
        );
      }
      final String s1 = sym1Raw.trim().isEmpty ? 'P' : sym1Raw.trim()[0];
      final String s2 = sym2Raw.trim().isEmpty ? 'Q' : sym2Raw.trim()[0];
      final String core = _stripEndPunct(raw);
      final String low = core.toLowerCase();

      // Guardrail: reject questions / commands / exclamations
      if (raw.endsWith('?') || raw.endsWith('!')) {
        throw const FormatException(
          'Watch Out! Questions (?) and exclamations (!) are NOT logical statements at all. Enter a declarative sentence (either simple or compound)!',
        );
      }

      String? foundWord;
      String? connName;
      String? connSymLaTeX;
      String? connSymPlain;
      String? rawLeft;
      String? rawRight;
      String? formulaLaTeX;
      String? formulaPlain;
      String? specialNote;

      // 1. Check "if and only if" (Bi-implication ⇔) FIRST so it isn't caught by "if"!
      final RegExp iffReg = RegExp(r'\bif\s+and\s+only\s+if\b', caseSensitive: false);
      final Match? iffM = iffReg.firstMatch(core);
      if (iffM != null) {
        foundWord = 'if and only if';
        connName = 'Bi-implication (Biconditional)';
        connSymLaTeX = '\\Leftrightarrow';
        connSymPlain = '⇔';
        rawLeft = core.substring(0, iffM.start).trim();
        rawRight = core.substring(iffM.end).trim();
        formulaLaTeX = '$s1 \\Leftrightarrow $s2';
        formulaPlain = '$s1 ⇔ $s2';
        specialNote =
        '**"if and only if"** (often shortened to **iff**) creates a two-way logical bridge (**\$\\Leftrightarrow\$**): both parts imply each other!';
      }

      // 2. Check "Neither ... nor ..." (Negated conjunction: ~P ∧ ~Q)
      if (foundWord == null) {
        final Match? nnM = RegExp(
          r'^neither\s+(.+?)\s+nor\s+(.+)$',
          caseSensitive: false,
        ).firstMatch(core);
        if (nnM != null) {
          foundWord = 'neither ... nor';
          connName = 'Joint Negation (AND of Negatives)';
          connSymLaTeX = '\\land';
          connSymPlain = '∧';
          rawLeft = nnM.group(1)!.trim();
          rawRight = nnM.group(2)!.trim();
          formulaLaTeX = '(\\sim $s1) \\land (\\sim $s2)';
          formulaPlain = '(~$s1) ∧ (~$s2)';
          specialNote =
          '**Watch Out (WAEC Classic!):** *"Neither $s1 nor $s2"* means **"NOT $s1 AND NOT $s2"** (**\$(\\sim $s1) \\land (\\sim $s2)\$**) — BOTH simple statements are denied!';
        }
      }

      // 3. Check "If ..., then ..." or "If ..., ..." (Implication ⇒)
      if (foundWord == null) {
        final Match? ifThenM = RegExp(
          r'^if\s+(.+?)(?:,\s*then\s+|\s+then\s+|,\s+)(.+)$',
          caseSensitive: false,
        ).firstMatch(core);
        if (ifThenM != null) {
          foundWord = 'if ... then';
          connName = 'Implication (Conditional)';
          connSymLaTeX = '\\Rightarrow';
          connSymPlain = '⇒';
          rawLeft = ifThenM.group(1)!.trim();
          rawRight = ifThenM.group(2)!.trim();
          formulaLaTeX = '$s1 \\Rightarrow $s2';
          formulaPlain = '$s1 ⇒ $s2';
          specialNote =
          'In **"If ..., then ..."**, the first substatement (**\$$s1\$**) is the **Antecedent (condition)** and the second (**\$$s2\$**) is the **Consequent (result)**!';
        }
      }

      // 4. Check "Either ... or ..." (Disjunction ∨)
      if (foundWord == null) {
        final Match? eoM = RegExp(
          r'^either\s+(.+?)\s+or\s+(.+)$',
          caseSensitive: false,
        ).firstMatch(core);
        if (eoM != null) {
          foundWord = 'either ... or';
          connName = 'Disjunction (OR)';
          connSymLaTeX = '\\lor';
          connSymPlain = '∨';
          rawLeft = eoM.group(1)!.trim();
          rawRight = eoM.group(2)!.trim();
          formulaLaTeX = '$s1 \\lor $s2';
          formulaPlain = '$s1 ∨ $s2';
          specialNote =
          '**"Either ... or ..."** joins two simple statements using **Disjunction (\$\\lor\$)**!';
        }
      }

      // 5. Check "but" (Logical Conjunction ∧ — Textbook Example 1b!)
      if (foundWord == null) {
        final Match? butM = RegExp(r'\s+but\s+', caseSensitive: false).firstMatch(core);
        if (butM != null) {
          foundWord = 'but';
          connName = 'Conjunction (AND — via "but")';
          connSymLaTeX = '\\land';
          connSymPlain = '∧';
          rawLeft = core.substring(0, butM.start).replaceAll(RegExp(r',$'), '').trim();
          rawRight = core.substring(butM.end).trim();
          formulaLaTeX = '$s1 \\land $s2';
          formulaPlain = '$s1 ∧ $s2';
          specialNote =
          '**Key Logic Rule:** In English grammar, **"but"** shows contrast — yet in **Mathematical Logic**, *"A but B"* still claims **BOTH A and B are true**, so **"but"** works identically to **"and"** (**\$\\land\$**)!';
        }
      }

      // 6. Check "and" (Conjunction ∧)
      if (foundWord == null) {
        final Match? andM = RegExp(r'\s+and\s+', caseSensitive: false).firstMatch(core);
        if (andM != null) {
          foundWord = 'and';
          connName = 'Conjunction (AND)';
          connSymLaTeX = '\\land';
          connSymPlain = '∧';
          rawLeft = core.substring(0, andM.start).replaceAll(RegExp(r',$'), '').trim();
          rawRight = core.substring(andM.end).trim();
          formulaLaTeX = '$s1 \\land $s2';
          formulaPlain = '$s1 ∧ $s2';
          specialNote =
          'The connective **"and"** combines both simple statements into a **Conjunction (\$\\land\$)**!';
        }
      }

      // 7. Check "or" (Disjunction ∨)
      if (foundWord == null) {
        final Match? orM = RegExp(r'\s+or\s+', caseSensitive: false).firstMatch(core);
        if (orM != null) {
          foundWord = 'or';
          connName = 'Disjunction (OR)';
          connSymLaTeX = '\\lor';
          connSymPlain = '∨';
          rawLeft = core.substring(0, orM.start).replaceAll(RegExp(r',$'), '').trim();
          rawRight = core.substring(orM.end).trim();
          formulaLaTeX = '$s1 \\lor $s2';
          formulaPlain = '$s1 ∨ $s2';
          specialNote =
          'The connective **"or"** combines both simple statements into a **Disjunction (\$\\lor\$)**!';
        }
      }

      // 8. Check "implies" (Implication ⇒)
      if (foundWord == null) {
        final Match? impM = RegExp(r'\s+implies\s+', caseSensitive: false).firstMatch(core);
        if (impM != null) {
          foundWord = 'implies';
          connName = 'Implication (Conditional)';
          connSymLaTeX = '\\Rightarrow';
          connSymPlain = '⇒';
          rawLeft = core.substring(0, impM.start).trim();
          rawRight = core.substring(impM.end).trim();
          formulaLaTeX = '$s1 \\Rightarrow $s2';
          formulaPlain = '$s1 ⇒ $s2';
          specialNote =
          'The connective **"implies"** is written symbolically with the arrow **\$\\Rightarrow\$**!';
        }
      }

      // -----------------------------------------------------------------------
      // IF NO CONNECTIVE FOUND -> IT IS A SIMPLE STATEMENT!
      // -----------------------------------------------------------------------
      if (foundWord == null || rawLeft == null || rawRight == null) {
        final String cleanFull = '${_capFirst(core)}.';
        return CompoundStatementResult(
          mode: 0,
          isCompound: false,
          finalAnswersLaTeX: {
            'Classification': '\\mathbf{\\text{SIMPLE Statement (NOT Compound)}}',
            'Connective Found': '\\text{None}',
            'Symbolic Form': '$s1 : \\; \\text{${_esc(cleanFull)}}',
          },
          workingsLaTeX: [
            '\\textbf{Sentence Inspected: } \\text{${_esc(cleanFull)}}',
            '\\text{Connective words found (and, but, or, if...then, iff): } \\mathbf{\\text{None}}',
            '\\therefore \\; \\text{Contains only ONE simple idea } \\implies \\mathbf{\\text{Simple Statement } ($s1)}',
          ],
          steps: [
            CompoundStatementStep(
              title: 'Step 1: Scan the Sentence for Logical Connective Words',
              description:
              '• We carefully checked **"${_capFirst(core)}."** for all logical connectives: **and, but, or, either...or, neither...nor, if...then, implies, if and only if**.\n'
                  '• **Result:** ZERO connective words were found!',
              mathLinesLaTeX: ['\\text{${_esc(cleanFull)}}'],
            ),
            CompoundStatementStep(
              title: 'Step 2: Count the Number of Independent Ideas',
              description:
              '• Because the sentence cannot be broken into two or more separate simple statements, it expresses **only ONE single idea**.\n'
                  '• Therefore, it is a **SIMPLE Statement** (represented by a single letter like **\$$s1\$**), NOT a compound statement!',
              mathLinesLaTeX: ['\\therefore \\; \\mathbf{$s1 : \\; \\text{${_esc(cleanFull)}}}'],
            ),
          ],
          canvasData: CompoundStatementCanvasData(
            isCompound: false,
            fullSentencePlain: cleanFull,
            connectiveWordPlain: 'None',
            connectiveSymbolPlain: '—',
            connectiveNamePlain: 'Simple Statement',
            sub1Symbol: s1,
            sub1Plain: cleanFull,
            symbolicFormulaPlain: s1,
            headerLaTeX: '\\text{Simple vs. Compound Analyzer}',
            subHeaderLaTeX: '\\text{Only ONE simple idea found } \\implies \\mathbf{\\text{Simple Statement}}',
            card1Title: 'Classification',
            card1LaTeX: '\\mathbf{\\text{Simple}}',
            card2Title: 'Connective',
            card2LaTeX: '\\text{None}',
            card3Title: 'Symbol',
            card3LaTeX: '\\mathbf{$s1}',
            bottomSummaryLaTeX: '\\therefore \\; \\text{Simple Statement } \\mathbf{$s1}',
          ),
        );
      }

      // -----------------------------------------------------------------------
      // COMPOUND STATEMENT DETECTED -> RESTORE IMPLIED SUBJECTS & BUILD STEPS!
      // -----------------------------------------------------------------------
      final String sub1Clean = '${_capFirst(rawLeft)}.';
      final restored = _restoreImpliedSubject(rawLeft, rawRight);
      final String sub2Clean = '${restored.restoredClause}.';
      final bool didRestore = restored.restoredSubject != null;

      // Also check for shorthand like "John is tall and handsome" (second half is just an adjective!)
      String finalSub2 = sub2Clean;
      String? restoredPhrase = restored.restoredSubject;
      if (!didRestore && rawRight.split(RegExp(r'\s+')).length <= 2) {
        final Match? subjVerb = RegExp(
          r'^(.+?\s+(?:is|are|was|were))\s+',
          caseSensitive: false,
        ).firstMatch(rawLeft);
        if (subjVerb != null) {
          restoredPhrase = subjVerb.group(1)!.trim();
          finalSub2 = '${_capFirst('$restoredPhrase $rawRight')}.';
        }
      }

      final String cleanFull = '${_capFirst(core)}.';
      final bool hasRestoredAnything = restoredPhrase != null;

      final List<CompoundStatementStep> steps = [
        CompoundStatementStep(
          title: 'Step 1: Spot the Logical Connective Word ("$foundWord")',
          description:
          '• Scan the full sentence for words that glue two separate ideas together.\n'
              '• **Connective Spotted:** **"$foundWord"** → **$connName** (symbol: **\$$connSymLaTeX\$**).\n'
              '• $specialNote',
          mathLinesLaTeX: [
            '\\text{Full Sentence: } \\text{${_esc(cleanFull)}}',
            '\\text{Connective: } \\textbf{"${_esc(foundWord)}"} \\longrightarrow \\mathbf{$connSymLaTeX}',
          ],
        ),
        CompoundStatementStep(
          title: 'Step 2: Split Into Two Substatements${hasRestoredAnything ? ' & Restore the Implied Subject!' : ''}',
          description: hasRestoredAnything
              ? '• Cutting at **"$foundWord"** initially gives **"$rawLeft"** and **"$rawRight"**.\n'
              '• **Watch Out (Implicit Compound Statement!):** Notice the second piece **"$rawRight"** does NOT stand as a full sentence on its own because its subject/verb (**"$restoredPhrase"**) was understood from the first half!\n'
              '• **Restore "$restoredPhrase"** in front of the second piece so **BOTH** halves are complete, independent simple statements:\n'
              '  1. **Substatement 1 (\$$s1\$):** "$sub1Clean"\n'
              '  2. **Substatement 2 (\$$s2\$):** "$finalSub2"'
              : '• Cut the sentence right at the connective **"$foundWord"** to reveal its two independent simple statements (substatements):\n'
              '  1. **Substatement 1 (\$$s1\$):** "$sub1Clean"\n'
              '  2. **Substatement 2 (\$$s2\$):** "$finalSub2"',
          mathLinesLaTeX: [
            '$s1 : \\; \\text{${_esc(sub1Clean)}}',
            '$s2 : \\; \\text{${_esc(finalSub2)}}',
          ],
        ),
        CompoundStatementStep(
          title: 'Step 3: Verify Both Substatements & Write Symbolic Form',
          description:
          '• Check: Can **\$$s1\$** be judged True or False on its own? **YES ✓**.\n'
              '• Check: Can **\$$s2\$** be judged True or False on its own? **YES ✓**.\n'
              '• **Fundamental Property:** The truth value of the whole compound statement **\$$formulaLaTeX\$** depends completely on the truth values of **\$$s1\$** and **\$$s2\$** together with the connective **\$$connSymLaTeX\$**!',
          mathLinesLaTeX: [
            '\\text{Classification: } \\mathbf{\\text{COMPOUND (Composite) Statement}}',
            '\\therefore \\; \\text{Symbolic Form} = \\mathbf{$formulaLaTeX}',
          ],
        ),
      ];

      return CompoundStatementResult(
        mode: 0,
        isCompound: true,
        finalAnswersLaTeX: {
          'Classification': '\\mathbf{\\text{COMPOUND Statement}}',
          'Connective': '\\text{${_esc(foundWord)}} \\; (\\mathbf{$connSymLaTeX})',
          'Substatement $s1': '\\text{${_esc(sub1Clean)}}',
          'Substatement $s2': '\\text{${_esc(finalSub2)}}',
          'Symbolic Form': '\\mathbf{$formulaLaTeX}',
        },
        workingsLaTeX: [
          '\\textbf{Compound Statement: } \\text{${_esc(cleanFull)}}',
          '',
          '\\text{Connective identified: } \\textbf{"${_esc(foundWord)}"} \\; ($connSymLaTeX)',
          '$s1 : \\; \\text{${_esc(sub1Clean)}}',
          '$s2 : \\; \\text{${_esc(finalSub2)}}${hasRestoredAnything ? ' \\quad (\\text{implied "${_esc(restoredPhrase)}" restored!})' : ''}',
          '',
          '\\therefore \\; \\text{Symbolic Representation: } \\mathbf{$formulaLaTeX}',
        ],
        steps: steps,
        canvasData: CompoundStatementCanvasData(
          isCompound: true,
          fullSentencePlain: cleanFull,
          connectiveWordPlain: foundWord,
          connectiveSymbolPlain: connSymPlain!,
          connectiveNamePlain: connName!,
          sub1Symbol: s1,
          sub1Plain: sub1Clean,
          sub2Symbol: s2,
          sub2Plain: finalSub2,
          restoredSubjectNote: hasRestoredAnything
              ? 'Implied "$restoredPhrase" restored!'
              : '',
          symbolicFormulaPlain: formulaPlain!,
          headerLaTeX: '\\text{Compound Statement Splitter: } \\mathbf{$formulaLaTeX}',
          subHeaderLaTeX:
          '\\text{Connective: "${_esc(foundWord)}" } ($connSymLaTeX) \\quad | \\quad \\text{2 Independent Substatements}',
          card1Title: 'Type',
          card1LaTeX: '\\mathbf{\\text{Compound}}',
          card2Title: 'Connective',
          card2LaTeX: '\\mathbf{$connSymLaTeX}',
          card3Title: 'Symbolic Form',
          card3LaTeX: '\\mathbf{$formulaLaTeX}',
          bottomSummaryLaTeX: '\\therefore \\; \\text{Symbolic Form: } \\mathbf{$formulaLaTeX}',
        ),
      );
    } catch (e) {
      return CompoundStatementResult.error(
        mode: 0,
        message: e is FormatException
            ? e.message
            : 'Please enter a valid sentence to decompose.',
      );
    }
  }

  // ===========================================================================
  // MODE 1: COMBINE TWO SIMPLE STATEMENTS INTO A COMPOUND STATEMENT
  // ===========================================================================
  static CompoundStatementResult combine({
    required String sub1Raw,
    required String sub2Raw,
    required String connectiveKey, // 'and', 'but', 'or', 'implies', 'iff'
    String sym1Raw = 'P',
    String sym2Raw = 'Q',
  }) {
    try {
      final String c1 = _stripEndPunct(sub1Raw);
      final String c2 = _stripEndPunct(sub2Raw);
      if (c1.isEmpty || c2.isEmpty) {
        throw const FormatException(
          'Please enter BOTH Simple Statement 1 and Simple Statement 2 to combine them!',
        );
      }

      final String s1 = sym1Raw.trim().isEmpty ? 'P' : sym1Raw.trim()[0];
      final String s2 = sym2Raw.trim().isEmpty ? 'Q' : sym2Raw.trim()[0];

      final String pFull = '${_capFirst(c1)}.';
      final String qFull = '${_capFirst(c2)}.';

      late String connWord;
      late String connName;
      late String symTex;
      late String symPlain;
      late String combinedFull;
      String? shortenedForm;

      // Smart subject-merge helper for natural English (e.g. "John is tall" + "John is handsome" -> "John is tall and handsome.")
      String? tryMergeSameSubject(String linkWord) {
        final Match? m1 =
        RegExp(r'^(.+?\s+(?:is|are|was|were))\s+(.+)$', caseSensitive: false)
            .firstMatch(c1);
        final Match? m2 =
        RegExp(r'^(.+?\s+(?:is|are|was|were))\s+(.+)$', caseSensitive: false)
            .firstMatch(c2);
        if (m1 != null &&
            m2 != null &&
            m1.group(1)!.trim().toLowerCase() ==
                m2.group(1)!.trim().toLowerCase()) {
          return '${_capFirst(m1.group(1)!.trim())} ${m1.group(2)!.trim()} $linkWord ${m2.group(2)!.trim()}.';
        }
        return null;
      }

      switch (connectiveKey) {
        case 'but':
          connWord = 'but';
          connName = 'Conjunction (AND — via "but")';
          symTex = '\\land';
          symPlain = '∧';
          combinedFull = '${_capFirst(c1)}, but ${_lowerFirst(c2)}.';
          shortenedForm = tryMergeSameSubject('but');
          break;
        case 'or':
          connWord = 'or';
          connName = 'Disjunction (OR)';
          symTex = '\\lor';
          symPlain = '∨';
          combinedFull = '${_capFirst(c1)} or ${_lowerFirst(c2)}.';
          shortenedForm = tryMergeSameSubject('or');
          break;
        case 'implies':
          connWord = 'if ... then';
          connName = 'Implication (Conditional)';
          symTex = '\\Rightarrow';
          symPlain = '⇒';
          combinedFull = 'If ${_lowerFirst(c1)}, then ${_lowerFirst(c2)}.';
          break;
        case 'iff':
          connWord = 'if and only if';
          connName = 'Bi-implication (Biconditional)';
          symTex = '\\Leftrightarrow';
          symPlain = '⇔';
          combinedFull = '${_capFirst(c1)} if and only if ${_lowerFirst(c2)}.';
          break;
        default: // 'and'
          connWord = 'and';
          connName = 'Conjunction (AND)';
          symTex = '\\land';
          symPlain = '∧';
          combinedFull = '${_capFirst(c1)} and ${_lowerFirst(c2)}.';
          shortenedForm = tryMergeSameSubject('and');
          break;
      }

      final String formulaTex = '$s1 $symTex $s2';
      final String formulaPlain = '$s1 $symPlain $s2';
      final String bestEnglish = shortenedForm ?? combinedFull;

      final List<CompoundStatementStep> steps = [
        CompoundStatementStep(
          title: 'Step 1: Label Both Simple Statements Clearly',
          description:
          '• We start with two separate simple statements (each holding ONE clear idea):\n'
              '  1. **\$$s1\$:** "$pFull"\n'
              '  2. **\$$s2\$:** "$qFull"',
          mathLinesLaTeX: [
            '$s1 : \\; \\text{${_esc(pFull)}}',
            '$s2 : \\; \\text{${_esc(qFull)}}',
          ],
        ),
        CompoundStatementStep(
          title: 'Step 2: Choose the Connective Word & Logical Symbol',
          description:
          '• Joining **\$$s1\$** and **\$$s2\$** with **"$connWord"** creates a **$connName** written symbolically as **\$$formulaTex\$**!',
          mathLinesLaTeX: [
            '\\text{Connective: "${_esc(connWord)}"} \\longrightarrow \\mathbf{$symTex}',
            '\\text{Symbolic Form: } \\mathbf{$formulaTex}',
          ],
        ),
        CompoundStatementStep(
          title: 'Step 3: Write the Combined Compound Sentence in Natural English',
          description: shortenedForm != null
              ? '• Joining them word-for-word gives: *"$combinedFull"*.\n'
              '• **Natural English Polish:** Since both statements share the exact same subject and verb, we can merge them neatly into: **"$shortenedForm"**!'
              : '• Combine both simple statements smoothly using **"$connWord"**: **"$combinedFull"**!',
          mathLinesLaTeX: [
            '\\therefore \\; \\mathbf{$formulaTex : \\; \\text{${_esc(bestEnglish)}}}',
            if (shortenedForm != null)
              '\\text{Full unmerged form: } \\text{${_esc(combinedFull)}}',
          ],
        ),
      ];

      return CompoundStatementResult(
        mode: 1,
        isCompound: true,
        finalAnswersLaTeX: {
          'Symbolic Form': '\\mathbf{$formulaTex}',
          'Compound Sentence': '\\mathbf{\\text{${_esc(bestEnglish)}}}',
          'Connective Type': '\\text{${_esc(connName)}}',
        },
        workingsLaTeX: [
          '$s1 : \\; \\text{${_esc(pFull)}}',
          '$s2 : \\; \\text{${_esc(qFull)}}',
          '',
          '\\text{Combining with "${_esc(connWord)}" } ($symTex):',
          '\\therefore \\; \\mathbf{$formulaTex : \\; \\text{${_esc(bestEnglish)}}}',
        ],
        steps: steps,
        canvasData: CompoundStatementCanvasData(
          isCompound: true,
          fullSentencePlain: bestEnglish,
          connectiveWordPlain: connWord,
          connectiveSymbolPlain: symPlain,
          connectiveNamePlain: connName,
          sub1Symbol: s1,
          sub1Plain: pFull,
          sub2Symbol: s2,
          sub2Plain: qFull,
          restoredSubjectNote:
          shortenedForm != null ? 'Same subject merged neatly!' : '',
          symbolicFormulaPlain: formulaPlain,
          headerLaTeX: '\\text{Compound Statement Builder: } \\mathbf{$formulaTex}',
          subHeaderLaTeX: '\\text{${_esc(bestEnglish)}}',
          card1Title: 'Statement $s1',
          card1LaTeX: '\\text{Simple 1}',
          card2Title: 'Connective',
          card2LaTeX: '\\mathbf{$symTex}',
          card3Title: 'Result',
          card3LaTeX: '\\mathbf{$formulaTex}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$formulaTex : \\; \\text{${_esc(bestEnglish)}}}',
        ),
      );
    } catch (e) {
      return CompoundStatementResult.error(
        mode: 1,
        message: e is FormatException
            ? e.message
            : 'Please enter both simple statements to combine.',
      );
    }
  }
}