import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'compound_statements_logic.dart';
import 'compound_statements_models.dart';

class CompoundStatementsScreen extends StatefulWidget {
  const CompoundStatementsScreen({super.key});

  @override
  State<CompoundStatementsScreen> createState() =>
      _CompoundStatementsScreenState();
}

class _CompoundStatementsScreenState extends State<CompoundStatementsScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Builder
  int _mode = 0; // 0: Decompose (Split) Sentence, 1: Combine Two Simple Statements
  String _sym1 = 'P';
  String _sym2 = 'Q';
  String _connectiveKey = 'and';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _sentenceCtrl = TextEditingController();
  final TextEditingController _sub1Ctrl = TextEditingController();
  final TextEditingController _sub2Ctrl = TextEditingController();

  CompoundStatementResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _sentenceCtrl.dispose();
    _sub1Ctrl.dispose();
    _sub2Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _applyPreset(CompoundStatementPreset p) {
    setState(() {
      _mode = p.mode;
      _sym1 = p.sym1;
      _sym2 = p.sym2;
      _connectiveKey = p.connectiveKey;
      _sentenceCtrl.text = p.sentence;
      _sub1Ctrl.text = p.sub1;
      _sub2Ctrl.text = p.sub2;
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
            'Please enter a compound statement question or upload an image.',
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
      You are a strict JSON extractor for SS1 Compound Statements.
      - mode: 0 if the user gives ONE sentence to split/classify as simple vs compound; 1 if the user gives TWO separate statements P and Q to combine.
      - For mode 0: {"mode": 0, "sentence": "Bidemi is rich but Adeleke is poor.", "sym1": "P", "sym2": "Q"}
      - For mode 1: {"mode": 1, "sub1": "John is tall", "sub2": "John is handsome", "connectiveKey": "and", "sym1": "P", "sym2": "Q"}
      connectiveKey must be one of ["and", "but", "or", "implies", "iff"].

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

      final int m = ((jsonMap['mode'] as num?)?.toInt() ?? 0).clamp(0, 1);
      setState(() {
        _mode = m;
        final String s1 = (jsonMap['sym1'] ?? 'P').toString().trim();
        final String s2 = (jsonMap['sym2'] ?? 'Q').toString().trim();
        if (s1.isNotEmpty) _sym1 = s1[0];
        if (s2.isNotEmpty) _sym2 = s2[0];
        if (m == 0) {
          _sentenceCtrl.text = (jsonMap['sentence'] ?? inputText).toString();
        } else {
          _sub1Ctrl.text = (jsonMap['sub1'] ?? '').toString();
          _sub2Ctrl.text = (jsonMap['sub2'] ?? '').toString();
          final String ck = (jsonMap['connectiveKey'] ?? 'and').toString();
          if (['and', 'but', 'or', 'implies', 'iff'].contains(ck)) {
            _connectiveKey = ck;
          }
        }
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please tap a preset or type directly in the Visual Builder.',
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
        _result = CompoundStatementsLogic.decompose(
          sentenceRaw: _sentenceCtrl.text,
          sym1Raw: _sym1,
          sym2Raw: _sym2,
        );
      } else {
        _result = CompoundStatementsLogic.combine(
          sub1Raw: _sub1Ctrl.text,
          sub2Raw: _sub2Ctrl.text,
          connectiveKey: _connectiveKey,
          sym1Raw: _sym1,
          sym2Raw: _sym2,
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
      final String t = _sentenceCtrl.text.trim();
      if (t.isEmpty) return '\\text{Enter a sentence to split into } $_sym1 \\text{ and } $_sym2';
      final String safe = t
          .replaceAll('\\', '')
          .replaceAll('{', '\\{')
          .replaceAll('}', '\\}')
          .replaceAll('%', '\\%')
          .replaceAll('&', '\\&')
          .replaceAll('_', '\\_');
      return '\\text{"$safe"}';
    }
    String symTex;
    switch (_connectiveKey) {
      case 'or':
        symTex = '\\lor';
        break;
      case 'implies':
        symTex = '\\Rightarrow';
        break;
      case 'iff':
        symTex = '\\Leftrightarrow';
        break;
      default:
        symTex = '\\land';
    }
    return '$_sym1 \\; $symTex \\; $_sym2';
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
    const presets = CompoundStatementsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Compound Statement Examples (1-Tap):",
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
                    p.mode == 0 ? Icons.call_split_rounded : Icons.call_merge_rounded,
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

  Widget _buildVisualBuilder() {
    const List<({String k, String label})> connOptions = [
      (k: 'and', label: 'and (∧)'),
      (k: 'but', label: 'but (∧)'),
      (k: 'or', label: 'or (∨)'),
      (k: 'implies', label: 'If ... then (⇒)'),
      (k: 'iff', label: 'if and only if (⇔)'),
    ];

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
            label: 'Live Compound Statement Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote: _mode == 0
                ? 'Detects connectives ("and", "but", "or", "if...then", "iff"), restores implied subjects, & writes symbols!'
                : 'Combines two simple statements cleanly into natural English and symbolic form!',
          ),
          const SizedBox(height: 12),
          _buildSectionTitle("1. Choose Action:"),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                avatar: Icon(
                  Icons.call_split_rounded,
                  size: 16,
                  color: _mode == 0 ? Colors.white : Colors.deepPurple,
                ),
                label: Text(
                  'Split / Classify a Sentence',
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
                  Icons.call_merge_rounded,
                  size: 16,
                  color: _mode == 1 ? Colors.white : Colors.deepPurple,
                ),
                label: Text(
                  'Combine 2 Simple Statements',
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
          const SizedBox(height: 12),
          _buildSectionTitle("2. Choose Statement Letters:"),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: [
              (a: 'P', b: 'Q'),
              (a: 'K', b: 'L'),
              (a: 'S', b: 'R'),
              (a: 'X', b: 'Y'),
            ].map((pair) {
              final bool sel = _sym1 == pair.a && _sym2 == pair.b;
              return ChoiceChip(
                visualDensity: VisualDensity.compact,
                label: Text(
                  '${pair.a} & ${pair.b}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: sel ? Colors.white : Colors.deepPurple,
                  ),
                ),
                selected: sel,
                selectedColor: Colors.deepPurple,
                backgroundColor: Colors.white,
                showCheckmark: false,
                onSelected: (_) => setState(() {
                  _sym1 = pair.a;
                  _sym2 = pair.b;
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          if (_mode == 0) ...[
            _buildSectionTitle("3. Enter Any Sentence to Analyze & Split:"),
            const SizedBox(height: 8),
            TextField(
              controller: _sentenceCtrl,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.deepPurple,
              ),
              decoration: InputDecoration(
                hintText:
                'e.g. Bidemi is rich but Adeleke is poor. or She is not intelligent or does not study.',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ] else ...[
            _buildSectionTitle("3. Enter Simple Statements $_sym1 and $_sym2 & Pick Connective:"),
            const SizedBox(height: 8),
            MathSlotBox(
              controller: _sub1Ctrl,
              label: 'Simple Statement $_sym1',
              hint: 'e.g. John is tall',
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: connOptions.map((c) {
                final bool sel = _connectiveKey == c.k;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    c.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _connectiveKey = c.k),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            MathSlotBox(
              controller: _sub2Ctrl,
              label: 'Simple Statement $_sym2',
              hint: 'e.g. John is handsome',
              onChanged: () => setState(() {}),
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
                  "🧩 Visual Builder",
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
                    "Snap a photo or type any compound-statement splitting or combining exercise!",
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
              labelText: "Compound Statement Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Identify the substatements in: 'She is not intelligent or does not study.'",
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
                "Extract & Analyze Compound Statement",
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
              _mode == 0 ? Icons.call_split_rounded : Icons.call_merge_rounded,
              color: Colors.white,
            ),
            label: Text(
              _mode == 0
                  ? "Split & Analyze Sentence Step-by-Step"
                  : "Combine Into Compound Statement",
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
      CompoundStatementCanvasData cd,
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
                color: Colors.green.shade800,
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
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: CustomPaint(
                painter: _SentenceSplitterBridgePainter(data: cd),
                size: Size.infinite,
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.green.shade800,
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

    final CompoundStatementCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    const double canvasHeight = 485.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Sentence Splitter / Connective Bridge Diagram:",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                  fontSize: 17.5,
                ),
              ),
            ),
            SizedBox(width: 8),
            Text(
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
          "2. Final Results:",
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
                        fontSize: 15.5,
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
          "3. Formal Workings:",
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
          'Compound Statements',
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

/// CustomPainter drawing the Sentence Splitter / Connective Bridge Diagram:
/// Top: Full Compound Sentence -> Center: Connective Bridge Badge -> Bottom: Substatement P & Substatement Q
/// (highlighting any restored implied subject in amber!).
class _SentenceSplitterBridgePainter extends CustomPainter {
  final CompoundStatementCanvasData data;

  const _SentenceSplitterBridgePainter({required this.data});

  void _drawCard(
      Canvas canvas,
      Rect r, {
        required String title,
        required String body,
        String? badge,
        required Color bg,
        required Color border,
        required Color titleColor,
      }) {
    final RRect rr = RRect.fromRectAndRadius(r, const Radius.circular(10));
    canvas.drawRRect(rr, Paint()..color = bg);
    canvas.drawRRect(
      rr,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9,
    );

    final TextPainter tpTitle = TextPainter(
      text: TextSpan(
        text: title,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: titleColor,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width - 14);

    final TextPainter tpBody = TextPainter(
      text: TextSpan(
        text: body,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width - 16);

    tpTitle.paint(canvas, Offset(r.center.dx - tpTitle.width / 2, r.top + 7));
    tpBody.paint(
      canvas,
      Offset(r.center.dx - tpBody.width / 2, r.top + 7 + tpTitle.height + 4),
    );

    if (badge != null && badge.isNotEmpty) {
      final TextPainter tpB = TextPainter(
        text: TextSpan(
          text: badge,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.bold,
            color: Colors.orange.shade900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: r.width - 12);
      tpB.paint(
        canvas,
        Offset(r.center.dx - tpB.width / 2, r.bottom - tpB.height - 5),
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 240 || h < 120) return;

    final double cx = w / 2;

    if (!data.isCompound) {
      final Rect singleRect = Rect.fromCenter(
        center: Offset(cx, h / 2),
        width: w * 0.78,
        height: h * 0.56,
      );
      _drawCard(
        canvas,
        singleRect,
        title: 'SINGLE SIMPLE STATEMENT (${data.sub1Symbol}) — NO CONNECTIVE',
        body: data.fullSentencePlain,
        badge: 'Contains only ONE independent idea',
        bg: Colors.deepPurple.shade50,
        border: Colors.deepPurple,
        titleColor: Colors.deepPurple.shade900,
      );
      return;
    }

    // Top Card: Full Compound Sentence
    final Rect topRect = Rect.fromCenter(
      center: Offset(cx, h * 0.17),
      width: w * 0.88,
      height: h * 0.28,
    );
    _drawCard(
      canvas,
      topRect,
      title: 'COMPOUND STATEMENT (${data.symbolicFormulaPlain})',
      body: data.fullSentencePlain,
      bg: Colors.deepPurple.shade50,
      border: Colors.deepPurple,
      titleColor: Colors.deepPurple.shade900,
    );

    // Middle Connective Bridge Pill
    final Rect midRect = Rect.fromCenter(
      center: Offset(cx, h * 0.49),
      width: 220,
      height: 36,
    );
    final RRect midRR =
    RRect.fromRectAndRadius(midRect, const Radius.circular(18));
    canvas.drawRRect(midRR, Paint()..color = Colors.amber.shade100);
    canvas.drawRRect(
      midRR,
      Paint()
        ..color = Colors.orange.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final TextPainter midTp = TextPainter(
      text: TextSpan(
        text: 'Connective: "${data.connectiveWordPlain}" (${data.connectiveSymbolPlain})',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
          color: Colors.orange.shade900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: midRect.width - 12);
    midTp.paint(
      canvas,
      Offset(midRect.center.dx - midTp.width / 2, midRect.center.dy - midTp.height / 2),
    );

    // Bottom Left & Right Substatement Cards
    final double botY = h * 0.80;
    final double botW = w * 0.43;
    final double botH = h * 0.34;
    final Rect leftBot =
    Rect.fromCenter(center: Offset(w * 0.25, botY), width: botW, height: botH);
    final Rect rightBot =
    Rect.fromCenter(center: Offset(w * 0.75, botY), width: botW, height: botH);

    // Connector Lines
    final Paint lineP = Paint()
      ..color = Colors.deepPurple.shade400
      ..strokeWidth = 2.0;
    canvas.drawLine(Offset(cx, topRect.bottom), Offset(cx, midRect.top), lineP);
    canvas.drawLine(
      Offset(midRect.left + 28, midRect.bottom),
      Offset(leftBot.center.dx, leftBot.top),
      lineP,
    );
    canvas.drawLine(
      Offset(midRect.right - 28, midRect.bottom),
      Offset(rightBot.center.dx, rightBot.top),
      lineP,
    );

    _drawCard(
      canvas,
      leftBot,
      title: 'SUBSTATEMENT ${data.sub1Symbol}',
      body: data.sub1Plain,
      bg: Colors.blue.shade50,
      border: Colors.blue.shade700,
      titleColor: Colors.blue.shade900,
    );

    _drawCard(
      canvas,
      rightBot,
      title: 'SUBSTATEMENT ${data.sub2Symbol}',
      body: data.sub2Plain,
      badge: data.restoredSubjectNote,
      bg: Colors.green.shade50,
      border: Colors.green.shade700,
      titleColor: Colors.green.shade900,
    );
  }

  @override
  bool shouldRepaint(covariant _SentenceSplitterBridgePainter oldDelegate) =>
      true;
}