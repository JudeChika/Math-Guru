import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'negation_statements_logic.dart';
import 'negation_statements_models.dart';

class NegationStatementsScreen extends StatefulWidget {
  const NegationStatementsScreen({super.key});

  @override
  State<NegationStatementsScreen> createState() =>
      _NegationStatementsScreenState();
}

class _NegationStatementsScreenState extends State<NegationStatementsScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Builder
  int _mode = 0; // 0: English / Verbal Statement, 1: Math Relation / Inequality
  String _symbolLetter = 'P';
  bool _avoidNot = false;
  String _mathOp = '>';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _stmtCtrl = TextEditingController();
  final TextEditingController _lhsCtrl = TextEditingController();
  final TextEditingController _rhsCtrl = TextEditingController();
  final TextEditingController _condCtrl = TextEditingController();

  NegationResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _stmtCtrl.dispose();
    _lhsCtrl.dispose();
    _rhsCtrl.dispose();
    _condCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _applyPreset(NegationPreset p) {
    setState(() {
      _mode = p.mode;
      _symbolLetter = p.symbolLetter;
      _avoidNot = p.avoidNot;
      _stmtCtrl.text = p.statementText;
      _lhsCtrl.text = p.mathLhs;
      _mathOp = p.mathOp;
      _rhsCtrl.text = p.mathRhs;
      _condCtrl.text = p.mathCondition;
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
            'Please enter a statement to negate or upload an image.',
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
      You are a strict JSON extractor for SS1 Logical Reasoning: Negation of Statements (~P).
      - mode: 0 for English statement, 1 for math relation/inequality (e.g. x + 1 >= 4, 3 + 7 = 8, x > 5).
      - symbolLetter: single letter like "P", "Q", "R", "S".
      - For mode 0: statementText, avoidNot (true if question says "without using the word not").
      - For mode 1: mathLhs, mathOp in ["=","≠",">","<","≥","≤","∈","∉"], mathRhs, mathCondition ("" if none).

      Return ONLY valid JSON:
      {"mode": 1, "symbolLetter": "R", "mathLhs": "x + 1", "mathOp": "≥", "mathRhs": "4", "mathCondition": ""}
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
        final String sl = (jsonMap['symbolLetter'] ?? 'P').toString().trim();
        _symbolLetter = sl.isEmpty ? 'P' : sl[0];
        if (m == 0) {
          _stmtCtrl.text = (jsonMap['statementText'] ?? inputText).toString();
          _avoidNot = jsonMap['avoidNot'] == true;
        } else {
          _lhsCtrl.text = (jsonMap['mathLhs'] ?? '').toString();
          final String op = (jsonMap['mathOp'] ?? '>').toString();
          if (['=', '≠', '>', '<', '≥', '≤', '∈', '∉'].contains(op)) _mathOp = op;
          _rhsCtrl.text = (jsonMap['mathRhs'] ?? '').toString();
          _condCtrl.text = (jsonMap['mathCondition'] ?? '').toString();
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
      if (_mode == 1) {
        _result = NegationStatementsLogic.solveMathRelation(
          symbolLetterRaw: _symbolLetter,
          lhsRaw: _lhsCtrl.text,
          opRaw: _mathOp,
          rhsRaw: _rhsCtrl.text,
          conditionRaw: _condCtrl.text,
        );
      } else {
        _result = NegationStatementsLogic.solveVerbalStatement(
          symbolLetterRaw: _symbolLetter,
          statementRaw: _stmtCtrl.text,
          avoidNot: _avoidNot,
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
    if (_mode == 1) {
      final String l = _lhsCtrl.text.trim().isEmpty
          ? '\\square'
          : MathInputSanitizer.termToLaTeX(_lhsCtrl.text.trim());
      final String r = _rhsCtrl.text.trim().isEmpty
          ? '\\square'
          : MathInputSanitizer.termToLaTeX(_rhsCtrl.text.trim());
      final String opT = _mathOp == '≠'
          ? '\\neq'
          : (_mathOp == '≥'
          ? '\\ge'
          : (_mathOp == '≤'
          ? '\\le'
          : (_mathOp == '∈'
          ? '\\in'
          : (_mathOp == '∉' ? '\\notin' : _mathOp))));
      return '$_symbolLetter : \\; $l $opT $r \\quad \\longrightarrow \\quad \\sim $_symbolLetter = ?';
    }
    final String raw = _stmtCtrl.text.trim();
    if (raw.isEmpty) {
      return '$_symbolLetter : \\; \\square \\quad \\longrightarrow \\quad \\sim $_symbolLetter = ?';
    }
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
    const presets = NegationStatementsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Negation Examples (1-Tap):",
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
                    p.mode == 1 ? Icons.linear_scale_rounded : Icons.flip_rounded,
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
    const List<String> symList = ['P', 'Q', 'R', 'S', 'p', 'q'];
    const List<String> ops = ['=', '≠', '>', '<', '≥', '≤', '∈', '∉'];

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
            label: 'Live Statement & Negation Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Handles verbs, "All/Every" quantifiers, double-negative traps, inequalities & avoiding "not"!',
          ),
          const SizedBox(height: 12),
          _buildSectionTitle("1. Pick Statement Type:"),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                label: Text(
                  'English / Verbal Statement',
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
                label: Text(
                  'Math Relation / Inequality (x > 5, x + 1 ≥ 4)',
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
          _buildSectionTitle("2. Choose Statement Letter:"),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: symList.map((s) {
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
          const SizedBox(height: 14),
          if (_mode == 0) ...[
            _buildSectionTitle("3. Enter the Statement to Negate:"),
            const SizedBox(height: 8),
            TextField(
              controller: _stmtCtrl,
              maxLines: 2,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.deepPurple,
              ),
              decoration: InputDecoration(
                hintText:
                'e.g. All women are beautiful., y is not a perfect square., or Osogbo has an airport.',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Checkbox(
                  value: _avoidNot,
                  activeColor: Colors.deepPurple,
                  onChanged: (v) => setState(() => _avoidNot = v ?? false),
                ),
                const Expanded(
                  child: Text(
                    'Write negation WITHOUT using the word "not" (use opposite concept)',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            _buildSectionTitle("3. Build Your Math Relation / Inequality:"),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: MathSlotBox(
                    controller: _lhsCtrl,
                    label: 'Left Side',
                    hint: 'e.g. x or x + 1',
                    onChanged: () => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MathSlotBox(
                    controller: _rhsCtrl,
                    label: 'Right Side',
                    hint: 'e.g. 5 or 4',
                    onChanged: () => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ops.map((op) {
                final bool sel = _mathOp == op;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    op,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _mathOp = op),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            MathSlotBox(
              controller: _condCtrl,
              label: 'Optional Condition (e.g. if x = 3)',
              hint: 'Leave blank if none',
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
                    "Snap a photo or type any 'Write the negation (~P) of...' question!",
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
              labelText: "Negation Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Let R: x + 1 ≥ 4, what is ~R? or Write the negation of 'The principal was absent' without using 'not'.",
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
                "Extract & Negate Statement",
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
            icon: const Icon(Icons.flip_rounded, color: Colors.white),
            label: Text(
              "Form Negation (~$_symbolLetter) Step-by-Step",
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
      NegationCanvasData cd,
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
              child: cd.showNumberLine
                  ? CustomPaint(
                painter: _NumberLineComplementPainter(data: cd),
                size: Size.infinite,
              )
                  : CustomPaint(
                painter: _TruthFlipMirrorPainter(data: cd),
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

    final NegationCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    const double canvasHeight = 475.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                cd.showNumberLine
                    ? "1. Number-Line Complement Diagram (Open ○ vs Solid ●):"
                    : "1. Interactive Truth-Flip Negation Mirror:",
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
              child: _buildVisualizerArea(cd, canvasWidth, canvasHeight),
            ),
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          "2. Final Negated Forms:",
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
          'Negation of Logical Statements',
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

/// CustomPainter drawing two stacked Number Lines:
/// Top line: Original inequality P (e.g. x > 5 with OPEN circle ○ shading right)
/// Bottom line: Negated inequality ~P (e.g. x ≤ 5 with SOLID circle ● shading left)
/// Visually proves zero gaps and zero overlaps at the boundary number!
class _NumberLineComplementPainter extends CustomPainter {
  final NegationCanvasData data;

  const _NumberLineComplementPainter({required this.data});

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.0,
        Color color = Colors.black87,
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
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  void _drawNumberLineRow({
    required Canvas canvas,
    required double y,
    required double startX,
    required double endX,
    required String rowLabel,
    required bool shadeRight,
    required bool includeBoundary,
    required Color accentColor,
  }) {
    final double midX = (startX + endX) / 2;
    final double stepPx = (endX - startX) / 8;

    // Row title on the left
    _drawText(
      canvas,
      rowLabel,
      Offset(startX - 58, y),
      fontSize: 11.5,
      color: accentColor,
    );

    // Base axis line
    canvas.drawLine(
      Offset(startX, y),
      Offset(endX, y),
      Paint()
        ..color = Colors.grey.shade500
        ..strokeWidth = 2.0,
    );

    // Ticks and numbers around boundaryValue
    for (int k = -3; k <= 3; k++) {
      final double tx = midX + k * stepPx;
      canvas.drawLine(
        Offset(tx, y - 5),
        Offset(tx, y + 5),
        Paint()
          ..color = Colors.grey.shade600
          ..strokeWidth = 1.4,
      );
      final double val = data.boundaryValue + k;
      final String lbl = (val - val.roundToDouble()).abs() < 1e-6
          ? '${val.round()}'
          : val.toStringAsFixed(1);
      _drawText(
        canvas,
        lbl,
        Offset(tx, y + 16),
        fontSize: 10.0,
        color: k == 0 ? accentColor : Colors.grey.shade700,
      );
    }

    // Thick shaded ray (right or left)
    final double rayY = y - 16;
    final double rayEnd = shadeRight ? endX - 6 : startX + 6;
    final Paint rayPaint = Paint()
      ..color = accentColor
      ..strokeWidth = 3.6;
    canvas.drawLine(Offset(midX, rayY), Offset(rayEnd, rayY), rayPaint);

    // Arrowhead at ray end
    final double dir = shadeRight ? 1.0 : -1.0;
    canvas.drawLine(
      Offset(rayEnd, rayY),
      Offset(rayEnd - dir * 9, rayY - 6),
      rayPaint,
    );
    canvas.drawLine(
      Offset(rayEnd, rayY),
      Offset(rayEnd - dir * 9, rayY + 6),
      rayPaint,
    );

    // Stem connecting boundary tick up to ray
    canvas.drawLine(
      Offset(midX, y),
      Offset(midX, rayY),
      Paint()
        ..color = accentColor.withOpacity(0.55)
        ..strokeWidth = 1.6,
    );

    // Open circle ○ (excluded) vs Solid circle ● (included!)
    canvas.drawCircle(
      Offset(midX, rayY),
      6.5,
      Paint()..color = includeBoundary ? accentColor : Colors.white,
    );
    canvas.drawCircle(
      Offset(midX, rayY),
      6.5,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    _drawText(
      canvas,
      includeBoundary ? '● Included' : '○ Excluded',
      Offset(midX, rayY - 14),
      fontSize: 9.5,
      color: accentColor,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 260 || h < 120) return;

    const double startX = 128.0;
    final double endX = w - 24.0;
    final double midX = (startX + endX) / 2;

    // Vertical dashed boundary alignment line connecting both number lines
    for (double ty = h * 0.14; ty < h * 0.88; ty += 8) {
      canvas.drawLine(
        Offset(midX, ty),
        Offset(midX, math.min(ty + 4, h * 0.88)),
        Paint()
          ..color = Colors.orange.shade400
          ..strokeWidth = 1.4,
      );
    }

    _drawNumberLineRow(
      canvas: canvas,
      y: h * 0.34,
      startX: startX,
      endX: endX,
      rowLabel: '${data.symbolLetter}: ${data.origInequalityPlain}',
      shadeRight: data.origShadeRight,
      includeBoundary: data.origIncludeBoundary,
      accentColor: Colors.deepPurple,
    );

    _drawNumberLineRow(
      canvas: canvas,
      y: h * 0.78,
      startX: startX,
      endX: endX,
      rowLabel: '~${data.symbolLetter}: ${data.negInequalityPlain}',
      shadeRight: !data.origShadeRight,
      includeBoundary: !data.origIncludeBoundary,
      accentColor: Colors.green.shade800,
    );
  }

  @override
  bool shouldRepaint(covariant _NumberLineComplementPainter oldDelegate) => true;
}

/// CustomPainter drawing the Truth-Flip Mirror Diagram for verbal & quantifier statements.
class _TruthFlipMirrorPainter extends CustomPainter {
  final NegationCanvasData data;

  const _TruthFlipMirrorPainter({required this.data});

  void _drawCard(
      Canvas canvas,
      Rect r, {
        required String header,
        required String body,
        required String truthFooter,
        required Color bg,
        required Color border,
        required Color headerColor,
      }) {
    final RRect rr = RRect.fromRectAndRadius(r, const Radius.circular(10));
    canvas.drawRRect(rr, Paint()..color = bg);
    canvas.drawRRect(
      rr,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final TextPainter hTp = TextPainter(
      text: TextSpan(
        text: header,
        style: TextStyle(
          fontSize: 12.0,
          fontWeight: FontWeight.bold,
          color: headerColor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width - 16);

    final TextPainter bTp = TextPainter(
      text: TextSpan(
        text: body,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 3,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width - 18);

    final TextPainter fTp = TextPainter(
      text: TextSpan(
        text: truthFooter,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
          color: headerColor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width - 16);

    hTp.paint(canvas, Offset(r.center.dx - hTp.width / 2, r.top + 10));
    bTp.paint(canvas, Offset(r.center.dx - bTp.width / 2, r.center.dy - bTp.height / 2));
    fTp.paint(canvas, Offset(r.center.dx - fTp.width / 2, r.bottom - fTp.height - 10));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 260 || h < 110) return;

    final double cardW = w * 0.38;
    final double cardH = h * 0.78;
    final double cy = h / 2;

    final Rect leftCard =
    Rect.fromCenter(center: Offset(w * 0.22, cy), width: cardW, height: cardH);
    final Rect rightCard =
    Rect.fromCenter(center: Offset(w * 0.78, cy), width: cardW, height: cardH);

    _drawCard(
      canvas,
      leftCard,
      header: 'ORIGINAL (${data.symbolLetter})',
      body: data.origStatementPlain,
      truthFooter: 'Truth Value: ${data.origTruthCode}',
      bg: Colors.deepPurple.shade50,
      border: Colors.deepPurple,
      headerColor: Colors.deepPurple.shade900,
    );

    _drawCard(
      canvas,
      rightCard,
      header: 'NEGATION (~${data.symbolLetter})',
      body: data.negStatementPlain,
      truthFooter: 'Flipped Truth: ${data.negTruthCode}',
      bg: Colors.green.shade50,
      border: Colors.green.shade700,
      headerColor: Colors.green.shade900,
    );

    // Center Negation Flip Badge
    final Offset mid = Offset(w * 0.50, cy);
    canvas.drawCircle(mid, 28, Paint()..color = Colors.amber.shade100);
    canvas.drawCircle(
      mid,
      28,
      Paint()
        ..color = Colors.orange.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    final TextPainter tildeTp = TextPainter(
      text: TextSpan(
        text: '~',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.orange.shade900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tildeTp.paint(
      canvas,
      Offset(mid.dx - tildeTp.width / 2, mid.dy - tildeTp.height / 2 - 2),
    );

    final TextPainter lblTp = TextPainter(
      text: TextSpan(
        text: 'FLIP TRUTH',
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
          color: Colors.orange.shade900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    lblTp.paint(canvas, Offset(mid.dx - lblTp.width / 2, mid.dy + 34));
  }

  @override
  bool shouldRepaint(covariant _TruthFlipMirrorPainter oldDelegate) => true;
}