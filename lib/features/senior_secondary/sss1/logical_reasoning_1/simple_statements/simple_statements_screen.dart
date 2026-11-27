import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'simple_statements_logic.dart';
import 'simple_statements_models.dart';

class SimpleStatementsScreen extends StatefulWidget {
  const SimpleStatementsScreen({super.key});

  @override
  State<SimpleStatementsScreen> createState() => _SimpleStatementsScreenState();
}

class _SimpleStatementsScreenState extends State<SimpleStatementsScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Classifier
  bool _isBatchMode = false;
  String _symbolLetter = 'p';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _exprCtrl = TextEditingController();
  final List<TextEditingController> _batchCtrls = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];

  SimpleStatementResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _exprCtrl.dispose();
    for (final c in _batchCtrls) {
      c.dispose();
    }
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _applyPreset(SimpleStatementPreset p) {
    setState(() {
      _isBatchMode = p.isBatch;
      if (p.isBatch) {
        while (_batchCtrls.length < p.batchItems.length) {
          _batchCtrls.add(TextEditingController());
        }
        while (_batchCtrls.length > p.batchItems.length) {
          _batchCtrls.removeLast().dispose();
        }
        for (int i = 0; i < p.batchItems.length; i++) {
          _batchCtrls[i].text = p.batchItems[i];
        }
      } else {
        _symbolLetter = p.symbolLetter;
        _exprCtrl.text = p.expression;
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
            'Please enter one or more sentences/expressions or upload an image.',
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
      You are a strict JSON extractor for SS1 Logical Reasoning: Simple Statements.
      Extract the exact sentence(s) or mathematical expression(s) the student wants classified as a sentence / logical statement.
      - If there is 1 item: {"isBatch": false, "expression": "7 + 5 ≠ 12", "symbolLetter": "p"}
      - If there are multiple items (2 to 5): {"isBatch": true, "items": ["Sit down!", "2 × 6 = 9"]}

      Return ONLY valid JSON.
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

      final bool batch = jsonMap['isBatch'] == true;
      setState(() {
        _isBatchMode = batch;
        if (batch) {
          final List<dynamic> list = (jsonMap['items'] as List?) ?? [];
          final List<String> strs = list.map((e) => e.toString()).take(5).toList();
          if (strs.isNotEmpty) {
            while (_batchCtrls.length < strs.length) {
              _batchCtrls.add(TextEditingController());
            }
            while (_batchCtrls.length > strs.length) {
              _batchCtrls.removeLast().dispose();
            }
            for (int i = 0; i < strs.length; i++) {
              _batchCtrls[i].text = strs[i];
            }
          }
        } else {
          _exprCtrl.text = (jsonMap['expression'] ?? inputText).toString();
          final String sl = (jsonMap['symbolLetter'] ?? 'p').toString().trim();
          if (sl.isNotEmpty) _symbolLetter = sl[0];
        }
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please tap a preset or type directly in the Visual Classifier.',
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
      if (_isBatchMode) {
        _result = SimpleStatementsLogic.solveBatch(
          _batchCtrls.map((c) => c.text).toList(),
        );
      } else {
        _result = SimpleStatementsLogic.solveSingle(
          expressionRaw: _exprCtrl.text,
          symbolLetterRaw: _symbolLetter,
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
    if (_isBatchMode) {
      final int filled =
          _batchCtrls.where((c) => c.text.trim().isNotEmpty).length;
      return '\\text{Batch Classification Table: } \\mathbf{$filled} \\text{ item(s) ready}';
    }
    final String raw = _exprCtrl.text.trim();
    if (raw.isEmpty) return '$_symbolLetter : \\; \\square';
    final String safe = raw
        .replaceAll('\\', '')
        .replaceAll('{', '\\{')
        .replaceAll('}', '\\}')
        .replaceAll('%', '\\%')
        .replaceAll('&', '\\&')
        .replaceAll('_', '\\_');
    return '$_symbolLetter : \\; \\text{$safe}';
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
    const presets = SimpleStatementsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Statement Examples (1-Tap):",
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
                    p.isBatch
                        ? Icons.table_chart_outlined
                        : Icons.fact_check_outlined,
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

  Widget _buildVisualClassifierEditor() {
    const List<String> symChoices = ['p', 'q', 'r', 'P', 'Q', 'R'];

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
            label: 'Live Statement Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Tests any English sentence, phrase, or math relation through the 3-Gate Logic Filter!',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                label: Text(
                  'Single Expression (3-Gate Flowchart)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: !_isBatchMode ? Colors.white : Colors.deepPurple,
                  ),
                ),
                selected: !_isBatchMode,
                selectedColor: Colors.deepPurple,
                backgroundColor: Colors.white,
                showCheckmark: false,
                onSelected: (_) => setState(() => _isBatchMode = false),
              ),
              ChoiceChip(
                label: Text(
                  'Batch Exam Table (2–5 Items)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _isBatchMode ? Colors.white : Colors.teal.shade800,
                  ),
                ),
                selected: _isBatchMode,
                selectedColor: Colors.teal.shade700,
                backgroundColor: Colors.white,
                showCheckmark: false,
                onSelected: (_) => setState(() => _isBatchMode = true),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (!_isBatchMode) ...[
            _buildSectionTitle("1. Choose Statement Symbol Letter:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: symChoices.map((s) {
                final bool sel = _symbolLetter == s;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    s,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _symbolLetter = s),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            _buildSectionTitle("2. Enter Any Sentence, Phrase, or Math Relation:"),
            const SizedBox(height: 8),
            TextField(
              controller: _exprCtrl,
              maxLines: 2,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.deepPurple,
              ),
              decoration: InputDecoration(
                hintText:
                'e.g. 7 + 5 ≠ 12, Sit down!, What is the value of π?, or As good as gold.',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 10),
            MathSymbolToolbar(
              activeController: _exprCtrl,
              onChanged: () => setState(() {}),
              customKeys: const [
                (label: '=', insert: ' = ', cursorBack: 0),
                (label: '≠', insert: ' ≠ ', cursorBack: 0),
                (label: '>', insert: ' > ', cursorBack: 0),
                (label: '<', insert: ' < ', cursorBack: 0),
                (label: '≥', insert: ' ≥ ', cursorBack: 0),
                (label: '≤', insert: ' ≤ ', cursorBack: 0),
                (label: '×', insert: ' × ', cursorBack: 0),
                (label: 'π', insert: 'π', cursorBack: 0),
                (label: '²', insert: '²', cursorBack: 0),
                (label: '{ }', insert: '{}', cursorBack: 1),
              ],
            ),
          ] else ...[
            _buildSectionTitle("1. Enter Up to 5 Items to Classify Side-by-Side:"),
            const SizedBox(height: 8),
            for (int i = 0; i < _batchCtrls.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: Colors.deepPurple.shade100,
                      foregroundColor: Colors.deepPurple,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _batchCtrls[i],
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: Colors.white,
                          hintText: 'Item ${i + 1} (e.g. Sit down! or 2 × 6 = 9)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    if (_batchCtrls.length > 2)
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _batchCtrls.removeAt(i).dispose();
                          });
                        },
                      ),
                  ],
                ),
              ),
            if (_batchCtrls.length < 5)
              TextButton.icon(
                onPressed: () =>
                    setState(() => _batchCtrls.add(TextEditingController())),
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Add Another Item'),
              ),
          ],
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
                  "🧩 Visual Classifier",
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
                    "Snap a photo of any 'Which of the following is a logical statement?' question!",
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
            maxLines: 3,
            decoration: InputDecoration(
              labelText: "Paste Exercise or Sentence(s)",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Which of these is a logical statement? 7 + 5 ≠ 12, Sit down!, Who is there?",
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
                "Extract & Classify Step-by-Step",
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
          _buildVisualClassifierEditor(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: const Icon(Icons.fact_check_rounded, color: Colors.white),
            label: Text(
              _isBatchMode
                  ? "Build Classification Table Step-by-Step"
                  : "Test Through 3-Gate Statement Filter",
              style: const TextStyle(
                fontSize: 16.5,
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
      SimpleStatementCanvasData cd,
      double canvasWidth,
      double canvasHeight,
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
                color: cd.gate3Pass || cd.isBatchMode
                    ? Colors.green.shade800
                    : Colors.red.shade800,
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
                  bgColor: Colors.green.shade50,
                  borderColor: Colors.green.shade700,
                  titleColor: Colors.green.shade900,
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
                color: cd.isBatchMode ? Colors.deepPurple.shade50 : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: cd.isBatchMode
                  ? Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: Math.tex(
                      cd.batchTableLaTeX,
                      textStyle: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                ),
              )
                  : CustomPaint(
                painter: _StatementFilterFlowchartPainter(data: cd),
                size: Size.infinite,
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
            decoration: BoxDecoration(
              color: cd.gate3Pass || cd.isBatchMode
                  ? Colors.green.shade800
                  : Colors.red.shade800,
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

    final SimpleStatementCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
    const double canvasHeight = 470.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                cd.isBatchMode
                    ? "1. Sentence vs. Statement Matrix:"
                    : "1. Interactive 3-Gate Statement Filter Flowchart:",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                  fontSize: 18,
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
              child: _buildVisualizerArea(cd, canvasWidth, canvasHeight),
            ),
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          "2. Final Verdict:",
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
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                border: Border.all(color: Colors.green.shade300, width: 2),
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
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade800,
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
          "3. Formal Logic Notation:",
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
          'Simple Statements',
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

/// CustomPainter drawing the 3-Gate Statement Filter Flowchart:
/// Gate 1 (Complete Sentence?) -> Gate 2 (Declaration?) -> Gate 3 (True or False?) -> Final Verdict!
class _StatementFilterFlowchartPainter extends CustomPainter {
  final SimpleStatementCanvasData data;

  const _StatementFilterFlowchartPainter({required this.data});

  void _drawArrow(Canvas canvas, Offset a, Offset b, Color col) {
    final Paint p = Paint()
      ..color = col
      ..strokeWidth = 2.2;
    canvas.drawLine(a, b, p);
    final double ang = math.atan2(b.dy - a.dy, b.dx - a.dx);
    const double hl = 7.5;
    canvas.drawLine(
      b,
      Offset(b.dx - hl * math.cos(ang - 0.45), b.dy - hl * math.sin(ang - 0.45)),
      p,
    );
    canvas.drawLine(
      b,
      Offset(b.dx - hl * math.cos(ang + 0.45), b.dy - hl * math.sin(ang + 0.45)),
      p,
    );
  }

  void _drawGateBox(
      Canvas canvas,
      Rect rect, {
        required String title,
        required String sub,
        required Color bg,
        required Color border,
        required Color titleColor,
      }) {
    final RRect rr = RRect.fromRectAndRadius(rect, const Radius.circular(10));
    canvas.drawRRect(rr, Paint()..color = bg);
    canvas.drawRRect(
      rr,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final TextPainter tp1 = TextPainter(
      text: TextSpan(
        text: title,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
          color: titleColor,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: rect.width - 12);

    final TextPainter tp2 = TextPainter(
      text: TextSpan(
        text: sub,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: Colors.grey.shade800,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: rect.width - 12);

    final double totalH = tp1.height + 4 + tp2.height;
    final double startY = rect.center.dy - totalH / 2;
    tp1.paint(canvas, Offset(rect.center.dx - tp1.width / 2, startY));
    tp2.paint(
      canvas,
      Offset(rect.center.dx - tp2.width / 2, startY + tp1.height + 4),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 260 || h < 120) return;

    const double boxW = 132.0;
    const double boxH = 74.0;
    final double cy = h * 0.48;
    final double gap = (w - 4 * boxW) / 5;

    final Rect g1 = Rect.fromLTWH(gap, cy - boxH / 2, boxW, boxH);
    final Rect g2 = Rect.fromLTWH(gap * 2 + boxW, cy - boxH / 2, boxW, boxH);
    final Rect g3 = Rect.fromLTWH(gap * 3 + boxW * 2, cy - boxH / 2, boxW, boxH);
    final Rect g4 = Rect.fromLTWH(gap * 4 + boxW * 3, cy - boxH / 2, boxW, boxH);

    // Gate 1: Complete Sentence?
    _drawGateBox(
      canvas,
      g1,
      title: 'Gate 1: Sentence?',
      sub: data.gate1Pass ? 'PASS ✓\nComplete Thought' : 'STOP ✗\nJust a Phrase',
      bg: data.gate1Pass ? Colors.green.shade50 : Colors.red.shade50,
      border: data.gate1Pass ? Colors.green.shade700 : Colors.red.shade700,
      titleColor: data.gate1Pass ? Colors.green.shade900 : Colors.red.shade900,
    );

    _drawArrow(
      canvas,
      Offset(g1.right + 2, cy),
      Offset(g2.left - 2, cy),
      data.gate1Pass ? Colors.green.shade700 : Colors.grey.shade400,
    );

    // Gate 2: Declaration?
    final bool g2Reached = data.gate1Pass;
    _drawGateBox(
      canvas,
      g2,
      title: 'Gate 2: Declaration?',
      sub: !g2Reached
          ? 'Skipped'
          : (data.gate2Pass ? 'PASS ✓\nDeclarative' : 'STOP ✗\n${data.gate2Category}'),
      bg: !g2Reached
          ? Colors.grey.shade100
          : (data.gate2Pass ? Colors.green.shade50 : Colors.red.shade50),
      border: !g2Reached
          ? Colors.grey.shade400
          : (data.gate2Pass ? Colors.green.shade700 : Colors.red.shade700),
      titleColor: !g2Reached
          ? Colors.grey.shade600
          : (data.gate2Pass ? Colors.green.shade900 : Colors.red.shade900),
    );

    _drawArrow(
      canvas,
      Offset(g2.right + 2, cy),
      Offset(g3.left - 2, cy),
      (g2Reached && data.gate2Pass)
          ? Colors.green.shade700
          : Colors.grey.shade400,
    );

    // Gate 3: Strictly True or False?
    final bool g3Reached = g2Reached && data.gate2Pass;
    _drawGateBox(
      canvas,
      g3,
      title: 'Gate 3: T or F?',
      sub: !g3Reached
          ? 'Skipped'
          : 'PASS ✓\n${data.truthValueBadge}',
      bg: !g3Reached ? Colors.grey.shade100 : Colors.green.shade50,
      border: !g3Reached ? Colors.grey.shade400 : Colors.green.shade700,
      titleColor: !g3Reached ? Colors.grey.shade600 : Colors.green.shade900,
    );

    _drawArrow(
      canvas,
      Offset(g3.right + 2, cy),
      Offset(g4.left - 2, cy),
      data.gate3Pass ? Colors.green.shade700 : Colors.red.shade600,
    );

    // Final Verdict Box
    _drawGateBox(
      canvas,
      g4,
      title: 'FINAL VERDICT',
      sub: data.verdictBadge,
      bg: data.gate3Pass ? Colors.deepPurple.shade50 : Colors.red.shade50,
      border: data.gate3Pass ? Colors.deepPurple : Colors.red.shade700,
      titleColor: data.gate3Pass ? Colors.deepPurple.shade900 : Colors.red.shade900,
    );
  }

  @override
  bool shouldRepaint(covariant _StatementFilterFlowchartPainter oldDelegate) =>
      true;
}