import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'real_life_logic_logic.dart';
import 'real_life_logic_models.dart';

class RealLifeLogicScreen extends StatefulWidget {
  const RealLifeLogicScreen({super.key});

  @override
  State<RealLifeLogicScreen> createState() => _RealLifeLogicScreenState();
}

class _RealLifeLogicScreenState extends State<RealLifeLogicScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Builder
  int _mode = 0; // 0: 3×3 Elimination Grid, 1: Deductive Syllogism Validator

  // Mode 0 State (All text boxes initialized EMPTY on launch!)
  final List<TextEditingController> _personCtrls = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];
  final List<TextEditingController> _itemCtrls = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];
  List<List<bool>> _grid = [
    [true, true, true],
    [true, true, true],
    [true, true, true],
  ];
  List<String> _loadedClues = const [];
  bool _distinctChoices = true;

  // Mode 1 State (All text boxes initialized EMPTY on launch!)
  bool _isAllRule = true;
  final TextEditingController _groupACtrl = TextEditingController();
  final TextEditingController _groupBCtrl = TextEditingController();
  final TextEditingController _subjectXCtrl = TextEditingController();
  String _premise2Key = 'isA';
  String _conclusionKey = 'isB';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  RealLifeLogicResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    for (final c in _personCtrls) {
      c.dispose();
    }
    for (final c in _itemCtrls) {
      c.dispose();
    }
    _groupACtrl.dispose();
    _groupBCtrl.dispose();
    _subjectXCtrl.dispose();
    _aiController.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _applyPreset(RealLifeLogicPreset p) {
    setState(() {
      _mode = p.mode;
      if (p.mode == 0) {
        for (int i = 0; i < 3; i++) {
          _personCtrls[i].text = p.people[i];
          _itemCtrls[i].text = p.items[i];
        }
        _grid = p.grid.map((row) => List<bool>.from(row)).toList();
        _loadedClues = p.clues;
        _distinctChoices = p.distinctChoices;
      } else {
        _isAllRule = p.isAllRule;
        _groupACtrl.text = p.groupA;
        _groupBCtrl.text = p.groupB;
        _subjectXCtrl.text = p.subjectX;
        _premise2Key = p.premise2Key;
        _conclusionKey = p.conclusionKey;
      }
    });
    _solveManual();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) setState(() => _selectedImage = image);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to pick image.')),
        );
      }
    }
  }

  Future<void> _solveWithAI() async {
    FocusScope.of(context).unfocus();
    final String inputText = _aiController.text.trim();
    if (inputText.isEmpty && _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a real-life logic puzzle or syllogism, or upload an image.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLoadingAI = true;
      _result = null;
    });

    try {
      const apiKey = 'AQ.Ab8RN6KkjCtOzLWqngmHJauciZcFBcOm0yrBvlw5O_-NEU_A9w';
      final model = GenerativeModel(model: 'gemini-3.5-flash', apiKey: apiKey);

      final promptText = '''
      You are a strict JSON extractor for SS1 Real-Life Logical Reasoning.
      Choose mode:
      - mode 0: 3x3 Elimination Grid Puzzle (3 people, 3 options, 3x3 boolean allowed grid where true=allowed and false=eliminated, distinctChoices=true, clues=[]).
      - mode 1: Deductive Syllogism (isAllRule: true for "All/Every A are B", false for "No A is B"; groupA, groupB, subjectX; premise2Key & conclusionKey in ["isA","notA","isB","notB"]).

      Return ONLY valid JSON. Example for mode 1:
      {"mode": 1, "isAllRule": false, "groupA": "Medical doctors", "groupB": "Wealthy people", "subjectX": "Chief Adesanya", "premise2Key": "notA", "conclusionKey": "isB"}
      User Prompt: "$inputText"
      ''';

      final List<Part> parts = [TextPart(promptText)];
      if (_selectedImage != null) {
        final bytes = await _selectedImage!.readAsBytes();
        parts.add(DataPart('image/jpeg', bytes));
      }

      final response = await model.generateContent([Content.multi(parts)]);
      final String rawOutput = (response.text ?? '')
          .trim()
          .replaceAll(RegExp(r'^```[a-zA-Z]*\n'), '')
          .replaceAll(RegExp(r'\n```$'), '')
          .trim();

      final Map<String, dynamic> jsonMap = json.decode(rawOutput);
      if (!mounted) return;

      final int m = ((jsonMap['mode'] as num?)?.toInt() ?? 0).clamp(0, 1);
      setState(() {
        _mode = m;
        if (m == 0) {
          final List<dynamic> ps = (jsonMap['people'] as List?) ?? [];
          final List<dynamic> its = (jsonMap['items'] as List?) ?? [];
          final List<dynamic> gr = (jsonMap['grid'] as List?) ?? [];
          for (int i = 0; i < 3; i++) {
            _personCtrls[i].text =
            i < ps.length ? ps[i].toString() : 'Person ${i + 1}';
            _itemCtrls[i].text =
            i < its.length ? its[i].toString() : 'Option ${i + 1}';
          }
          if (gr.length == 3) {
            _grid = List.generate(
              3,
                  (r) => List.generate(
                3,
                    (c) => (gr[r] as List).length > c && (gr[r] as List)[c] == true,
              ),
            );
          }
          _distinctChoices = jsonMap['distinctChoices'] != false;
          _loadedClues = ((jsonMap['clues'] as List?) ?? [])
              .map((e) => e.toString())
              .toList();
        } else {
          _isAllRule = jsonMap['isAllRule'] != false;
          _groupACtrl.text = (jsonMap['groupA'] ?? '').toString();
          _groupBCtrl.text = (jsonMap['groupB'] ?? '').toString();
          _subjectXCtrl.text = (jsonMap['subjectX'] ?? '').toString();
          const validKeys = ['isA', 'notA', 'isB', 'notB'];
          final String p2 = (jsonMap['premise2Key'] ?? 'isA').toString();
          final String cc = (jsonMap['conclusionKey'] ?? 'isB').toString();
          if (validKeys.contains(p2)) _premise2Key = p2;
          if (validKeys.contains(cc)) _conclusionKey = cc;
        }
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please tap a preset or use the Visual Builder.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingAI = false);
    }
  }

  void _solveManual() {
    FocusScope.of(context).unfocus();
    setState(() {
      if (_mode == 0) {
        _result = RealLifeLogicLogic.solveEliminationGrid(
          peopleRaw: _personCtrls.map((c) => c.text).toList(),
          itemsRaw: _itemCtrls.map((c) => c.text).toList(),
          allowedGrid: _grid,
          cluesRaw: _loadedClues,
          distinctChoices: _distinctChoices,
        );
      } else {
        _result = RealLifeLogicLogic.solveSyllogism(
          isAllRule: _isAllRule,
          groupARaw: _groupACtrl.text,
          groupBRaw: _groupBCtrl.text,
          subjectXRaw: _subjectXCtrl.text,
          premise2Key: _premise2Key,
          conclusionKey: _conclusionKey,
        );
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_result != null && _result!.valid) {
        _canvasTransformController.value = Matrix4.identity();
      }
    });
  }

  String _buildLivePreviewLaTeX() {
    if (_mode == 0) {
      int allowedCount = 0;
      for (final row in _grid) {
        for (final v in row) {
          if (v) allowedCount++;
        }
      }
      return '\\text{3×3 Elimination Grid: } \\mathbf{$allowedCount/9} \\text{ cells allowed (}\\checkmark\\text{)}';
    }
    final String gA = _groupACtrl.text.trim().isEmpty ? 'A' : _groupACtrl.text.trim();
    final String gB = _groupBCtrl.text.trim().isEmpty ? 'B' : _groupBCtrl.text.trim();
    return _isAllRule
        ? '\\text{Rule: All "$gA" are "$gB" } (A \\subset B)'
        : '\\text{Rule: No "$gA" is "$gB" } (A \\cap B = \\emptyset)';
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.deepPurple,
        fontSize: 14,
      ),
    );
  }

  /// Renders rich pedagogical text supporting inline LaTeX (`$...$`),
  /// bold callouts (`**...**`), and italic emphasis (`*...*`), including
  /// inline LaTeX nested inside bold or italic spans.
  Widget _buildRichMathText(
      String text, {
        required TextStyle style,
        TextStyle? mathStyle,
      }) {
    final List<InlineSpan> spans = _parseInlineSpans(
      text,
      style: style,
      mathStyle: mathStyle,
    );
    if (spans.length == 1 && spans.first is TextSpan) {
      return Text(text, style: style);
    }
    return Text.rich(TextSpan(children: spans));
  }

  List<InlineSpan> _parseInlineSpans(
      String text, {
        required TextStyle style,
        TextStyle? mathStyle,
      }) {
    final RegExp tokenReg = RegExp(
      r'(\$[^$]+\$|\*\*[\s\S]+?\*\*|\*(?!\s)[^*\n]+?(?<!\s)\*)',
    );
    final Iterable<RegExpMatch> matches = tokenReg.allMatches(text);
    if (matches.isEmpty) {
      return [TextSpan(text: text, style: style)];
    }

    final List<InlineSpan> spans = [];
    int lastEnd = 0;
    for (final RegExpMatch m in matches) {
      if (m.start > lastEnd) {
        spans.add(
          TextSpan(text: text.substring(lastEnd, m.start), style: style),
        );
      }
      final String token = m.group(0)!;
      if (token.startsWith(r'$') && token.endsWith(r'$')) {
        final String latexExpr = token.substring(1, token.length - 1).trim();
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.0),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Math.tex(
                  latexExpr,
                  textStyle: mathStyle ??
                      style.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                  onErrorFallback: (FlutterMathException e) => Text(
                    latexExpr,
                    style: mathStyle ??
                        style.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                  ),
                ),
              ),
            ),
          ),
        );
      } else if (token.startsWith('**') && token.endsWith('**')) {
        final String inner = token.substring(2, token.length - 2);
        spans.addAll(
          _parseInlineSpans(
            inner,
            style: style.copyWith(fontWeight: FontWeight.bold),
            mathStyle: mathStyle,
          ),
        );
      } else if (token.startsWith('*') && token.endsWith('*')) {
        final String inner = token.substring(1, token.length - 1);
        spans.addAll(
          _parseInlineSpans(
            inner,
            style: style.copyWith(fontStyle: FontStyle.italic),
            mathStyle: mathStyle,
          ),
        );
      }
      lastEnd = m.end;
    }
    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd), style: style));
    }
    return spans;
  }

  Widget _buildPresetsBar() {
    const presets = RealLifeLogicLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & Real-Life Logic Examples (1-Tap):",
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: presets.map((p) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ActionChip(
                  avatar: Icon(
                    p.mode == 0
                        ? Icons.grid_on_rounded
                        : Icons.psychology_outlined,
                    size: 16,
                    color: Colors.deepPurple,
                  ),
                  label: Text(
                    p.chipLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.deepPurple,
                    ),
                  ),
                  backgroundColor: Colors.deepPurple.shade50,
                  side: BorderSide(color: Colors.deepPurple.shade200),
                  onPressed: () => _applyPreset(p),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildInteractiveGridEditor() {
    final List<String> pNames = List.generate(
      3,
          (i) => _personCtrls[i].text.trim().isEmpty
          ? 'Person ${i + 1}'
          : _personCtrls[i].text.trim(),
    );
    final List<String> iNames = List.generate(
      3,
          (i) => _itemCtrls[i].text.trim().isEmpty
          ? 'Item ${i + 1}'
          : _itemCtrls[i].text.trim(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("2. Name Your 3 People and 3 Options:"),
        const SizedBox(height: 8),
        Row(
          children: [
            for (int i = 0; i < 3; i++) ...[
              Expanded(
                child: MathSlotBox(
                  controller: _personCtrls[i],
                  label: 'Person ${i + 1}',
                  hint: ['Badrat', 'Oyindamola', 'Tolani'][i],
                  onChanged: () => setState(() => _loadedClues = const []),
                ),
              ),
              if (i < 2) const SizedBox(width: 6),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (int i = 0; i < 3; i++) ...[
              Expanded(
                child: MathSlotBox(
                  controller: _itemCtrls[i],
                  label: 'Option ${i + 1}',
                  hint: ['Pepperoni', 'Cheese', 'Sausage'][i],
                  onChanged: () => setState(() => _loadedClues = const []),
                ),
              ),
              if (i < 2) const SizedBox(width: 6),
            ],
          ],
        ),
        const SizedBox(height: 14),
        _buildSectionTitle("3. Tap Any Cell to Toggle Allowed (✓) vs Eliminated (✗):"),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.deepPurple.shade200, width: 1.5),
          ),
          child: Table(
            border: TableBorder.symmetric(
              inside: BorderSide(color: Colors.deepPurple.shade100),
            ),
            columnWidths: const {
              0: FlexColumnWidth(1.3),
              1: FlexColumnWidth(1.0),
              2: FlexColumnWidth(1.0),
              3: FlexColumnWidth(1.0),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(
                  color: Colors.deepPurple.shade50,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(9),
                  ),
                ),
                children: [
                  const Padding(
                    padding: EdgeInsets.all(10),
                    child: Text(
                      'Person \\ Choice',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11.5,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                  for (final item in iNames)
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        item,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11.5,
                          color: Colors.deepPurple,
                        ),
                      ),
                    ),
                ],
              ),
              for (int r = 0; r < 3; r++)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 14,
                      ),
                      child: Text(
                        pNames[r],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    for (int c = 0; c < 3; c++)
                      InkWell(
                        onTap: () {
                          setState(() {
                            _grid[r][c] = !_grid[r][c];
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          color: _grid[r][c]
                              ? Colors.green.shade50
                              : Colors.red.shade50,
                          alignment: Alignment.center,
                          child: Icon(
                            _grid[r][c]
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: _grid[r][c]
                                ? Colors.green.shade700
                                : Colors.red.shade600,
                            size: 24,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Checkbox(
              value: _distinctChoices,
              activeColor: Colors.deepPurple,
              onChanged: (v) => setState(() => _distinctChoices = v ?? true),
            ),
            const Expanded(
              child: Text(
                'Each person selects a DIFFERENT option (1-to-1 matching)',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.deepPurple,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSyllogismEditor() {
    final String gA = _groupACtrl.text.trim().isEmpty ? 'A' : _groupACtrl.text.trim();
    final String gB = _groupBCtrl.text.trim().isEmpty ? 'B' : _groupBCtrl.text.trim();
    final String subj =
    _subjectXCtrl.text.trim().isEmpty ? 'X' : _subjectXCtrl.text.trim();

    final List<({String k, String l})> factOpts = [
      (k: 'isA', l: '$subj IS in "$gA"'),
      (k: 'notA', l: '$subj is NOT in "$gA"'),
      (k: 'isB', l: '$subj IS in "$gB"'),
      (k: 'notB', l: '$subj is NOT in "$gB"'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("2. Premise 1 (General Rule):"),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: Text(
                'All / Every A are B (A ⊂ B)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _isAllRule ? Colors.white : Colors.deepPurple,
                ),
              ),
              selected: _isAllRule,
              selectedColor: Colors.deepPurple,
              backgroundColor: Colors.white,
              showCheckmark: false,
              onSelected: (_) => setState(() => _isAllRule = true),
            ),
            ChoiceChip(
              label: Text(
                'No A is B (A ∩ B = ∅)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: !_isAllRule ? Colors.white : Colors.deepOrange,
                ),
              ),
              selected: !_isAllRule,
              selectedColor: Colors.deepOrange,
              backgroundColor: Colors.white,
              showCheckmark: false,
              onSelected: (_) => setState(() => _isAllRule = false),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: MathSlotBox(
                controller: _groupACtrl,
                label: 'Group A',
                hint: 'e.g. Science students',
                onChanged: () => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MathSlotBox(
                controller: _groupBCtrl,
                label: 'Group B',
                hint: 'e.g. Further Maths',
                onChanged: () => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        MathSlotBox(
          controller: _subjectXCtrl,
          label: 'Person / Number / Item (Subject X)',
          hint: 'e.g. Adewuyi, Chief Adesanya, or 28',
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 14),
        _buildSectionTitle("3. Premise 2 (Specific Fact Given About $subj):"),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: factOpts.map((o) {
            final bool sel = _premise2Key == o.k;
            return ChoiceChip(
              visualDensity: VisualDensity.compact,
              label: Text(
                o.l,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: sel ? Colors.white : Colors.deepPurple,
                ),
              ),
              selected: sel,
              selectedColor: Colors.deepPurple,
              backgroundColor: Colors.white,
              showCheckmark: false,
              onSelected: (_) => setState(() => _premise2Key = o.k),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        _buildSectionTitle("4. Proposed Conclusion ('Therefore...'):"),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: factOpts.map((o) {
            final bool sel = _conclusionKey == o.k;
            return ChoiceChip(
              visualDensity: VisualDensity.compact,
              label: Text(
                o.l,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: sel ? Colors.white : Colors.teal.shade800,
                ),
              ),
              selected: sel,
              selectedColor: Colors.teal.shade700,
              backgroundColor: Colors.white,
              showCheckmark: false,
              onSelected: (_) => setState(() => _conclusionKey = o.k),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildVisualBuilder() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.deepPurple.shade100, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LiveMathPreviewBanner(
            label: 'Live Real-Life Reasoning Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote: _mode == 0
                ? 'Tap cells in the grid to mark allowed (✓) or eliminated (✗) choices!'
                : 'Uses Venn / Euler circles to prove whether an argument is Valid or a Fallacy!',
          ),
          const SizedBox(height: 12),
          _buildSectionTitle("1. Pick Real-Life Reasoning Tool:"),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                avatar: Icon(
                  Icons.grid_on_rounded,
                  size: 16,
                  color: _mode == 0 ? Colors.white : Colors.deepPurple,
                ),
                label: Text(
                  '3×3 Elimination Grid (If... Then...)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _mode == 0 ? Colors.white : Colors.deepPurple,
                  ),
                ),
                selected: _mode == 0,
                selectedColor: Colors.deepPurple,
                backgroundColor: Colors.white,
                showCheckmark: false,
                onSelected: (_) => setState(() => _mode = 0),
              ),
              ChoiceChip(
                avatar: Icon(
                  Icons.psychology_outlined,
                  size: 16,
                  color: _mode == 1 ? Colors.white : Colors.deepPurple,
                ),
                label: Text(
                  'Deductive Argument / Syllogism Tester',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _mode == 1 ? Colors.white : Colors.deepPurple,
                  ),
                ),
                selected: _mode == 1,
                selectedColor: Colors.deepPurple,
                backgroundColor: Colors.white,
                showCheckmark: false,
                onSelected: (_) => setState(() => _mode = 1),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_mode == 0)
            _buildInteractiveGridEditor()
          else
            _buildSyllogismEditor(),
        ],
      ),
    );
  }

  Widget _buildInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          child: CupertinoSlidingSegmentedControl<int>(
            groupValue: _inputMode,
            thumbColor: Colors.deepPurple.shade100,
            backgroundColor: Colors.grey.shade200,
            children: const {
              0: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  "📷 AI Photo / Text",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
              1: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  "🧩 Logic Builder",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
            },
            onValueChanged: (int? value) {
              if (value != null) setState(() => _inputMode = value);
            },
          ),
        ),
        const SizedBox(height: 16),
        if (_inputMode == 0) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber.shade200),
            ),
            child: const Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.amber),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Snap a photo or type any logic grid puzzle (like Freeza's Pizzas) or deductive argument!",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text("Gallery"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple.shade50,
                    foregroundColor: Colors.deepPurple,
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera),
                  label: const Text("Camera"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple.shade50,
                    foregroundColor: Colors.deepPurple,
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
          if (_selectedImage != null) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, color: Colors.green),
                const SizedBox(width: 8),
                const Text(
                  "Image Attached",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _selectedImage = null),
                  child: const Text(
                    "Remove",
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          TextField(
            controller: _aiController,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: "Real-Life Logic Puzzle or Argument",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. No medical doctor is wealthy. Chief Adesanya is not a medical doctor. Therefore, Chief Adesanya is wealthy.",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_isLoadingAI)
            const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple),
            )
          else
            ElevatedButton.icon(
              onPressed: _solveWithAI,
              icon: const Icon(Icons.auto_awesome, color: Colors.white),
              label: const Text(
                "Extract & Deduce Step-by-Step",
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: Colors.deepPurple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
        ] else ...[
          _buildPresetsBar(),
          const SizedBox(height: 14),
          _buildVisualBuilder(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: Icon(
              _mode == 0 ? Icons.account_tree_rounded : Icons.psychology_rounded,
              color: Colors.white,
            ),
            label: Text(
              _mode == 0
                  ? "Solve Elimination Grid & Draw Branching Tree"
                  : "Test Argument Validity With Circle Diagram",
              style: const TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
              backgroundColor: Colors.deepPurple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMathCard({
    required String title,
    required String latex,
    required Color bgColor,
    required Color borderColor,
    required Color titleColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1.8),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Math.tex(
              latex,
              textStyle: const TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualizerArea(
      RealLifeLogicCanvasData cd,
      double canvasWidth,
      double canvasHeight,
      bool isSuccess,
      ) {
    return Container(
      width: canvasWidth,
      height: canvasHeight,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Math.tex(
              cd.headerLaTeX,
              textStyle: const TextStyle(
                fontSize: 15.0,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Math.tex(
              cd.subHeaderLaTeX,
              textStyle: TextStyle(
                fontSize: 13.0,
                fontWeight: FontWeight.bold,
                color: isSuccess ? Colors.green.shade800 : Colors.red.shade800,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _buildMathCard(
                  title: cd.card1Title,
                  latex: cd.card1LaTeX,
                  bgColor: Colors.deepPurple.shade50,
                  borderColor: Colors.deepPurple.shade300,
                  titleColor: Colors.deepPurple.shade900,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMathCard(
                  title: cd.card2Title,
                  latex: cd.card2LaTeX,
                  bgColor: Colors.amber.shade50,
                  borderColor: Colors.orange.shade800,
                  titleColor: Colors.orange.shade900,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMathCard(
                  title: cd.card3Title,
                  latex: cd.card3LaTeX,
                  bgColor: isSuccess ? Colors.green.shade50 : Colors.red.shade50,
                  borderColor:
                  isSuccess ? Colors.green.shade700 : Colors.red.shade700,
                  titleColor:
                  isSuccess ? Colors.green.shade900 : Colors.red.shade900,
                ),
              ),
            ],
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: cd.mode == 0
                  ? CustomPaint(
                painter: _EliminationTreePainter(data: cd),
                size: Size.infinite,
              )
                  : CustomPaint(
                painter: _SyllogismEulerPainter(data: cd),
                size: Size.infinite,
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
            decoration: BoxDecoration(
              color: isSuccess ? Colors.green.shade800 : Colors.red.shade800,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Math.tex(
                  cd.bottomSummaryLaTeX,
                  textStyle: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultView() {
    if (_result == null) return const SizedBox.shrink();
    if (!_result!.valid) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Center(
          child: Text(
            _result!.errorMessage ?? "Invalid input.",
            style: const TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final RealLifeLogicCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
    const double canvasHeight = 490.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                cd.mode == 0
                    ? "1. Elimination Grid & 'If... Then...' Decision Tree:"
                    : "1. Interactive Venn / Euler Circle Proof:",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                  fontSize: 17.5,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              "💡 Pan & Zoom",
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: canvasHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.deepPurple.shade200, width: 2),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: InteractiveViewer(
              transformationController: _canvasTransformController,
              constrained: false,
              boundaryMargin: const EdgeInsets.all(140),
              minScale: 0.35,
              maxScale: 3.5,
              child: _buildVisualizerArea(
                cd,
                canvasWidth,
                canvasHeight,
                _result!.isSuccessVerdict,
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          "2. Final Deduced Results:",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _result!.finalAnswersLaTeX.entries.map((entry) {
            final bool highlightRed = !_result!.isSuccessVerdict &&
                (entry.key == 'Argument Verdict' ||
                    entry.key == 'Valid Options Found');
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: highlightRed ? Colors.red.shade50 : Colors.green.shade50,
                border: Border.all(
                  color: highlightRed
                      ? Colors.red.shade400
                      : Colors.green.shade300,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    entry.key,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Math.tex(
                      entry.value,
                      textStyle: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: highlightRed
                            ? Colors.red.shade900
                            : Colors.green.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 28),
        const Text(
          "3. Structured Deductive Workings:",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          color: Colors.deepPurple.shade50,
          elevation: 0.5,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 20.0,
              horizontal: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < _result!.workingsLaTeX.length; i++)
                  if (_result!.workingsLaTeX[i].isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      child: Divider(
                        color: Colors.deepPurple.shade100,
                        thickness: 1.2,
                        height: 1,
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5.5),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Math.tex(
                          _result!.workingsLaTeX[i],
                          textStyle: const TextStyle(
                            fontSize: 14.5,
                            color: Colors.deepPurple,
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          "4. Step-by-Step Breakdown:",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.asMap().entries.map((e) {
          final List<String> mathLines = e.value.mathLinesLaTeX
              .map((String l) => l.trim())
              .where((String l) => l.isNotEmpty)
              .toList();

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 16,
              ),
              leading: CircleAvatar(
                backgroundColor: Colors.deepPurple.shade100,
                foregroundColor: Colors.deepPurple,
                child: Text(
                  '${e.key + 1}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              title: _buildRichMathText(
                e.value.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Colors.deepPurple,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
                  _buildRichMathText(
                    e.value.description,
                    style: TextStyle(
                      color: Colors.grey.shade800,
                      fontSize: 14,
                      height: 1.55,
                    ),
                    mathStyle: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  if (mathLines.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.deepPurple.shade100),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final String mLine in mathLines)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 5.0,
                              ),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Math.tex(
                                  mLine,
                                  textStyle: const TextStyle(
                                    fontSize: 14.5,
                                    color: Colors.deepPurple,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 40),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Real-Life Logic Applications',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.deepPurple),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildInputSection(),
            _buildResultView(),
          ],
        ),
      ),
    );
  }
}

/// CustomPainter drawing Side-by-Side:
/// LEFT: Styled 3×3 Check/Cross Elimination Table (Table 9.4)
/// RIGHT: "If... Then..." Branching Tree tracing every valid option (Options 1, 2, 3...)!
class _EliminationTreePainter extends CustomPainter {
  final RealLifeLogicCanvasData data;

  const _EliminationTreePainter({required this.data});

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 10.5,
        Color color = Colors.black87,
        double maxWidth = 140,
      }) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 300 || h < 120 || data.people.length != 3 || data.items.length != 3) {
      return;
    }

    // -------------------------------------------------------------------------
    // LEFT HALF: 3×3 Elimination Grid (Table 9.4)
    // -------------------------------------------------------------------------
    final double tblLeft = 10.0;
    final double tblW = w * 0.44;
    final double tblTop = 24.0;
    final double tblH = h - 36.0;
    final double colW = tblW / 4.0;
    final double rowH = tblH / 4.0;

    _drawText(
      canvas,
      'Elimination Grid',
      Offset(tblLeft + tblW / 2, 10),
      fontSize: 11.5,
      color: Colors.deepPurple.shade900,
    );

    // Header row fill
    canvas.drawRect(
      Rect.fromLTWH(tblLeft, tblTop, tblW, rowH),
      Paint()..color = Colors.deepPurple.shade100,
    );

    // Cell fills & icons
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        final Rect cell = Rect.fromLTWH(
          tblLeft + (c + 1) * colW,
          tblTop + (r + 1) * rowH,
          colW,
          rowH,
        );
        final bool ok = data.allowedGrid[r][c];
        canvas.drawRect(
          cell,
          Paint()..color = ok ? Colors.green.shade50 : Colors.red.shade50,
        );
        _drawText(
          canvas,
          ok ? '✓' : '✗',
          cell.center,
          fontSize: 16.0,
          color: ok ? Colors.green.shade800 : Colors.red.shade700,
          maxWidth: colW - 4,
        );
      }
    }

    // Grid border lines
    final Paint gridP = Paint()
      ..color = Colors.deepPurple.shade300
      ..strokeWidth = 1.3;
    for (int i = 0; i <= 4; i++) {
      canvas.drawLine(
        Offset(tblLeft + i * colW, tblTop),
        Offset(tblLeft + i * colW, tblTop + tblH),
        gridP,
      );
      canvas.drawLine(
        Offset(tblLeft, tblTop + i * rowH),
        Offset(tblLeft + tblW, tblTop + i * rowH),
        gridP,
      );
    }

    // Header & row labels
    _drawText(
      canvas,
      'Person',
      Offset(tblLeft + colW / 2, tblTop + rowH / 2),
      fontSize: 9.5,
      color: Colors.deepPurple.shade900,
      maxWidth: colW - 4,
    );
    for (int c = 0; c < 3; c++) {
      _drawText(
        canvas,
        data.items[c],
        Offset(tblLeft + (c + 1.5) * colW, tblTop + rowH / 2),
        fontSize: 9.5,
        color: Colors.deepPurple.shade900,
        maxWidth: colW - 4,
      );
    }
    for (int r = 0; r < 3; r++) {
      _drawText(
        canvas,
        data.people[r],
        Offset(tblLeft + colW / 2, tblTop + (r + 1.5) * rowH),
        fontSize: 9.5,
        color: Colors.black87,
        maxWidth: colW - 4,
      );
    }

    // -------------------------------------------------------------------------
    // RIGHT HALF: "If... Then..." Branching Tree of Valid Options!
    // -------------------------------------------------------------------------
    final double treeLeft = w * 0.49;
    final double treeW = w * 0.49;

    _drawText(
      canvas,
      '"If... Then..." Valid Option Branches',
      Offset(treeLeft + treeW / 2, 10),
      fontSize: 11.5,
      color: Colors.green.shade900,
      maxWidth: treeW,
    );

    if (data.validAssignments.isEmpty) {
      final Rect errBox = Rect.fromCenter(
        center: Offset(treeLeft + treeW / 2, h * 0.54),
        width: treeW - 24,
        height: 68,
      );
      final RRect rr = RRect.fromRectAndRadius(errBox, const Radius.circular(10));
      canvas.drawRRect(rr, Paint()..color = Colors.red.shade50);
      canvas.drawRRect(
        rr,
        Paint()
          ..color = Colors.red.shade600
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      _drawText(
        canvas,
        '✗ CONTRADICTION!\nNo 1-to-1 assignment satisfies every clue.',
        errBox.center,
        fontSize: 11.5,
        color: Colors.red.shade900,
        maxWidth: errBox.width - 14,
      );
      return;
    }

    // Root node on left of tree showing "Start: Best Clue Person"
    final Rect rootNode = Rect.fromCenter(
      center: Offset(treeLeft + 48, h * 0.54),
      width: 84,
      height: 44,
    );
    final RRect rootRR =
    RRect.fromRectAndRadius(rootNode, const Radius.circular(8));
    canvas.drawRRect(rootRR, Paint()..color = Colors.amber.shade100);
    canvas.drawRRect(
      rootRR,
      Paint()
        ..color = Colors.orange.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    _drawText(
      canvas,
      'Start:\n${data.people[data.startPersonIdx]}',
      rootNode.center,
      fontSize: 10.0,
      color: Colors.orange.shade900,
      maxWidth: 78,
    );

    // Draw up to 4 option leaf cards cleanly fanned out on the right
    final int showCount = math.min(data.validAssignments.length, 4);
    final double leafLeft = treeLeft + 108;
    final double leafW = treeW - 114;
    final double availH = h - 34.0;
    final double slotH = availH / showCount;

    for (int i = 0; i < showCount; i++) {
      final a = data.validAssignments[i];
      final double cy = 26.0 + (i + 0.5) * slotH;
      final Rect leaf = Rect.fromCenter(
        center: Offset(leafLeft + leafW / 2, cy),
        width: leafW,
        height: math.min(slotH - 8, 46.0),
      );

      // Curved branch line from root node to leaf
      final Path branch = Path()
        ..moveTo(rootNode.right, rootNode.center.dy)
        ..cubicTo(
          rootNode.right + 16,
          rootNode.center.dy,
          leaf.left - 16,
          cy,
          leaf.left,
          cy,
        );
      canvas.drawPath(
        branch,
        Paint()
          ..color = Colors.green.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );

      final RRect lrr = RRect.fromRectAndRadius(leaf, const Radius.circular(8));
      canvas.drawRRect(lrr, Paint()..color = Colors.green.shade50);
      canvas.drawRRect(
        lrr,
        Paint()
          ..color = Colors.green.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );

      final String summary =
          'Opt ${i + 1}: ${data.people[0]}→${data.items[a[0]]}, ${data.people[1]}→${data.items[a[1]]}, ${data.people[2]}→${data.items[a[2]]}';
      _drawText(
        canvas,
        summary,
        leaf.center,
        fontSize: 9.5,
        color: Colors.green.shade900,
        maxWidth: leaf.width - 10,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EliminationTreePainter oldDelegate) => true;
}

/// CustomPainter drawing the Venn / Euler Circle Proof for Deductive Syllogisms:
/// - "All A are B": Circle A nested completely inside Circle B!
/// - "No A is B": Circle A and Circle B completely separated (disjoint)!
/// Plots Subject X directly inside its forced region (green ✓) AND plots a red
/// counterexample pin (✗) whenever the argument is a Logical Fallacy!
class _SyllogismEulerPainter extends CustomPainter {
  final RealLifeLogicCanvasData data;

  const _SyllogismEulerPainter({required this.data});

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.0,
        Color color = Colors.black87,
        double maxWidth = 150,
      }) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  void _drawSubjectPin(
      Canvas canvas,
      Offset pos,
      String label,
      Color fill,
      Color border,
      ) {
    canvas.drawCircle(pos, 7.0, Paint()..color = fill);
    canvas.drawCircle(
      pos,
      7.0,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    _drawText(
      canvas,
      label,
      Offset(pos.dx, pos.dy + 17),
      fontSize: 10.0,
      color: border,
      maxWidth: 145,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 260 || h < 120) return;

    // Outer Universe Box (Everyone / Everything)
    final Rect univ = Rect.fromLTWH(10, 8, w - 20, h - 16);
    final RRect univRR = RRect.fromRectAndRadius(univ, const Radius.circular(10));
    canvas.drawRRect(univRR, Paint()..color = Colors.grey.shade50);
    canvas.drawRRect(
      univRR,
      Paint()
        ..color = Colors.grey.shade400
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    _drawText(
      canvas,
      'Universe (All Cases)',
      Offset(univ.left + 68, univ.top + 12),
      fontSize: 9.5,
      color: Colors.grey.shade700,
    );

    late Offset r1Pos;
    late Offset r2Pos;
    late Offset r3Pos;

    if (data.isAllRule) {
      // NESTED CIRCLES: A inside B
      final Offset centerB = Offset(w * 0.42, h * 0.53);
      final double radB = math.min(h * 0.40, w * 0.24);
      final Offset centerA = Offset(centerB.dx - radB * 0.22, centerB.dy + 6);
      final double radA = radB * 0.54;

      canvas.drawCircle(
        centerB,
        radB,
        Paint()..color = Colors.teal.shade50,
      );
      canvas.drawCircle(
        centerB,
        radB,
        Paint()
          ..color = Colors.teal.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      _drawText(
        canvas,
        'B: ${data.groupB}',
        Offset(centerB.dx + radB * 0.25, centerB.dy - radB + 18),
        fontSize: 10.5,
        color: Colors.teal.shade900,
        maxWidth: radB * 1.4,
      );

      canvas.drawCircle(
        centerA,
        radA,
        Paint()..color = Colors.deepPurple.shade100.withOpacity(0.75),
      );
      canvas.drawCircle(
        centerA,
        radA,
        Paint()
          ..color = Colors.deepPurple
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      _drawText(
        canvas,
        'A: ${data.groupA}',
        Offset(centerA.dx, centerA.dy - radA * 0.45),
        fontSize: 10.0,
        color: Colors.deepPurple.shade900,
        maxWidth: radA * 1.8,
      );

      r1Pos = Offset(centerA.dx, centerA.dy + 10);
      r2Pos = Offset(centerB.dx + radB * 0.58, centerB.dy + 8);
      r3Pos = Offset(w * 0.80, h * 0.54);
    } else {
      // DISJOINT CIRCLES: A on left, B on right (zero overlap!)
      final double rad = math.min(h * 0.34, w * 0.16);
      final Offset centerA = Offset(w * 0.24, h * 0.48);
      final Offset centerB = Offset(w * 0.58, h * 0.48);

      canvas.drawCircle(centerA, rad, Paint()..color = Colors.deepPurple.shade50);
      canvas.drawCircle(
        centerA,
        rad,
        Paint()
          ..color = Colors.deepPurple
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      _drawText(
        canvas,
        'A: ${data.groupA}',
        Offset(centerA.dx, centerA.dy - rad + 18),
        fontSize: 10.0,
        color: Colors.deepPurple.shade900,
        maxWidth: rad * 1.8,
      );

      canvas.drawCircle(centerB, rad, Paint()..color = Colors.teal.shade50);
      canvas.drawCircle(
        centerB,
        rad,
        Paint()
          ..color = Colors.teal.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      _drawText(
        canvas,
        'B: ${data.groupB}',
        Offset(centerB.dx, centerB.dy - rad + 18),
        fontSize: 10.0,
        color: Colors.teal.shade900,
        maxWidth: rad * 1.8,
      );

      r1Pos = Offset(centerA.dx, centerA.dy + 12);
      r2Pos = Offset(centerB.dx, centerB.dy + 12);
      r3Pos = Offset(w * 0.84, h * 0.56);
    }

    Offset posFor(String tag) {
      if (tag == 'R1') return r1Pos;
      if (tag == 'R2') return r2Pos;
      return r3Pos;
    }

    // Plot Subject X!
    if (data.isArgumentValid) {
      _drawSubjectPin(
        canvas,
        posFor(data.forcedRegionTag),
        '${data.subjectX} ✓\n(Forced Here!)',
        Colors.green.shade600,
        Colors.green.shade900,
      );
    } else {
      // Show counterexample pin in red so the student SEES why the conclusion fails!
      if (data.counterexampleRegionTag.isNotEmpty) {
        _drawSubjectPin(
          canvas,
          posFor(data.counterexampleRegionTag),
          '${data.subjectX} ✗\n(Counterexample!)',
          Colors.red.shade500,
          Colors.red.shade900,
        );
      }
      if (data.forcedRegionTag.isNotEmpty &&
          data.forcedRegionTag != data.counterexampleRegionTag) {
        _drawSubjectPin(
          canvas,
          posFor(data.forcedRegionTag),
          '${data.subjectX}?\n(Also Possible)',
          Colors.amber.shade600,
          Colors.orange.shade900,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SyllogismEulerPainter oldDelegate) => true;
}