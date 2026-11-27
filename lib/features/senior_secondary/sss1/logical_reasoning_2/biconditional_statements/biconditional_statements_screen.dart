import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'biconditional_statements_logic.dart';
import 'biconditional_statements_models.dart';

class BiconditionalStatementsScreen extends StatefulWidget {
  const BiconditionalStatementsScreen({super.key});

  @override
  State<BiconditionalStatementsScreen> createState() =>
      _BiconditionalStatementsScreenState();
}

class _BiconditionalStatementsScreenState
    extends State<BiconditionalStatementsScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Builder
  int _mode = 0; // 0: Biconditional Checker (P ⇔ Q), 1: Complex Compound Truth Table

  String _pSym = 'P';
  String _qSym = 'Q';
  String _pTruthChoice = 'auto';
  String _qTruthChoice = 'auto';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _pTextCtrl = TextEditingController();
  final TextEditingController _qTextCtrl = TextEditingController();
  final TextEditingController _exprCtrl = TextEditingController();

  BiconditionalResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _pTextCtrl.dispose();
    _qTextCtrl.dispose();
    _exprCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _applyPreset(BiconditionalPreset p) {
    setState(() {
      _mode = p.mode;
      _pSym = p.pSym;
      _qSym = p.qSym;
      _pTextCtrl.text = p.pText;
      _qTextCtrl.text = p.qText;
      _pTruthChoice = p.pTruthChoice;
      _qTruthChoice = p.qTruthChoice;
      _exprCtrl.text = p.exprRaw;
    });
    _solveManual();
  }

  void _backspaceExpr() {
    final String t = _exprCtrl.text;
    if (t.isEmpty) return;
    _exprCtrl.text = t.substring(0, t.length - 1);
    _exprCtrl.selection = TextSelection.collapsed(offset: _exprCtrl.text.length);
    setState(() {});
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
            'Please enter a biconditional or compound truth-table question, or upload an image.',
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
      You are a strict JSON extractor for SS1 Biconditional Statements (⇔) & Complex Compound Truth Tables.
      Choose mode:
      - mode 0: Concrete English/math "P if and only if Q" statement to evaluate (pSym, qSym, pText, qText).
      - mode 1: Symbolic compound expression to build a full truth table for (exprRaw using P, Q, R, K, L and ~, ∧, ∨, ⇒, ⇔, parentheses).

      Return ONLY valid JSON. Example:
      {"mode": 1, "exprRaw": "(P ∨ Q) ⇔ (P ∨ ~Q)"}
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

      final int m = ((jsonMap['mode'] as num?)?.toInt() ?? 1).clamp(0, 1);
      setState(() {
        _mode = m;
        if (m == 0) {
          final String ps = (jsonMap['pSym'] ?? 'P').toString().trim();
          final String qs = (jsonMap['qSym'] ?? 'Q').toString().trim();
          if (ps.isNotEmpty) _pSym = ps[0];
          if (qs.isNotEmpty) _qSym = qs[0];
          _pTextCtrl.text = (jsonMap['pText'] ?? '').toString();
          _qTextCtrl.text = (jsonMap['qText'] ?? '').toString();
          _pTruthChoice = 'auto';
          _qTruthChoice = 'auto';
        } else {
          _exprCtrl.text = (jsonMap['exprRaw'] ?? '').toString();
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
        _result = BiconditionalStatementsLogic.solveBiconditionalCheck(
          pSymRaw: _pSym,
          qSymRaw: _qSym,
          pTextRaw: _pTextCtrl.text,
          qTextRaw: _qTextCtrl.text,
          pTruthChoice: _pTruthChoice,
          qTruthChoice: _qTruthChoice,
        );
      } else {
        _result = BiconditionalStatementsLogic.solveComplexTable(_exprCtrl.text);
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
      return '$_pSym \\Leftrightarrow $_qSym \\quad (\\text{$_pSym if and only if $_qSym})';
    }
    final String t = _exprCtrl.text.trim();
    if (t.isEmpty) return '\\square \\Leftrightarrow \\square';
    return t
        .replaceAll('~', '\\sim ')
        .replaceAll('∧', ' \\land ')
        .replaceAll('∨', ' \\lor ')
        .replaceAll('⇒', ' \\Rightarrow ')
        .replaceAll('⇔', ' \\Leftrightarrow ');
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
    const presets = BiconditionalStatementsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Biconditional & Compound Table Examples (1-Tap):",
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
                    p.mode == 0 ? Icons.sync_alt_rounded : Icons.grid_on_rounded,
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
            label: 'Live Biconditional / Compound Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote: _mode == 0
                ? 'Tests P ⇔ Q ("if and only if") using the Two-Way Bridge & Twins Rule!'
                : 'Auto-generates every intermediate column for ANY 1, 2, or 3-variable logic formula!',
          ),
          const SizedBox(height: 12),
          _buildSectionTitle("1. Pick Mode:"),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                avatar: Icon(
                  Icons.sync_alt_rounded,
                  size: 16,
                  color: _mode == 0 ? Colors.white : Colors.deepPurple,
                ),
                label: Text(
                  'P ⇔ Q ("If and Only If") Checker',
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
                  Icons.grid_on_rounded,
                  size: 16,
                  color: _mode == 1 ? Colors.white : Colors.deepPurple,
                ),
                label: Text(
                  'Complex Compound Truth Table (All 5 Connectives)',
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
          if (_mode == 0) ...[
            Row(
              children: [
                Text(
                  'Letters:',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple.shade800,
                  ),
                ),
                const SizedBox(width: 8),
                ...[
                  (a: 'P', b: 'Q'),
                  (a: 'K', b: 'L'),
                  (a: 'A', b: 'B'),
                ].map((pair) {
                  final bool sel = _pSym == pair.a && _qSym == pair.b;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        '${pair.a} ⇔ ${pair.b}',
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
                        _pSym = pair.a;
                        _qSym = pair.b;
                      }),
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 10),
            MathSlotBox(
              controller: _pTextCtrl,
              label: 'Statement $_pSym',
              hint: 'e.g. Goats can fly',
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: 8),
            MathSlotBox(
              controller: _qTextCtrl,
              label: 'Statement $_qSym',
              hint: 'e.g. Goats have wings',
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$_pSym Truth Value:',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple.shade700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        children: ['auto', 'T', 'F'].map((ch) {
                          final bool sel = _pTruthChoice == ch;
                          return ChoiceChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              ch == 'auto' ? 'Auto' : ch,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: sel ? Colors.white : Colors.deepPurple,
                              ),
                            ),
                            selected: sel,
                            selectedColor: ch == 'F'
                                ? Colors.red.shade700
                                : (ch == 'T'
                                ? Colors.green.shade700
                                : Colors.deepPurple),
                            backgroundColor: Colors.white,
                            showCheckmark: false,
                            onSelected: (_) =>
                                setState(() => _pTruthChoice = ch),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$_qSym Truth Value:',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple.shade700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        children: ['auto', 'T', 'F'].map((ch) {
                          final bool sel = _qTruthChoice == ch;
                          return ChoiceChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              ch == 'auto' ? 'Auto' : ch,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: sel ? Colors.white : Colors.deepPurple,
                              ),
                            ),
                            selected: sel,
                            selectedColor: ch == 'F'
                                ? Colors.red.shade700
                                : (ch == 'T'
                                ? Colors.green.shade700
                                : Colors.deepPurple),
                            backgroundColor: Colors.white,
                            showCheckmark: false,
                            onSelected: (_) =>
                                setState(() => _qTruthChoice = ch),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ] else ...[
            _buildSectionTitle("2. Build Any Compound Statement With the Logic Keypad:"),
            const SizedBox(height: 8),
            MathSlotBox(
              controller: _exprCtrl,
              label: 'Compound Logic Formula (1–3 Letters)',
              hint: 'e.g. (P ∨ Q) ⇔ (P ∨ ~Q) or ~(P ∧ ~Q)',
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: MathSymbolToolbar(
                    activeController: _exprCtrl,
                    onChanged: () => setState(() {}),
                    customKeys: const [
                      (label: 'P', insert: 'P', cursorBack: 0),
                      (label: 'Q', insert: 'Q', cursorBack: 0),
                      (label: 'R', insert: 'R', cursorBack: 0),
                      (label: 'K', insert: 'K', cursorBack: 0),
                      (label: 'L', insert: 'L', cursorBack: 0),
                      (label: '~', insert: '~', cursorBack: 0),
                      (label: '⇔', insert: ' ⇔ ', cursorBack: 0),
                      (label: '⇒', insert: ' ⇒ ', cursorBack: 0),
                      (label: '∧', insert: ' ∧ ', cursorBack: 0),
                      (label: '∨', insert: ' ∨ ', cursorBack: 0),
                      (label: '( )', insert: '()', cursorBack: 1),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Backspace',
                  onPressed: _backspaceExpr,
                  icon: const Icon(Icons.backspace_outlined, color: Colors.red),
                ),
              ],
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
                    "Snap a photo or type any 'if and only if' (⇔) statement or complex truth-table exercise!",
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
              labelText: "Biconditional / Compound Table Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Determine the truth values of (P ∨ Q) ⇔ (P ∨ ~Q), or Goats can fly if and only if goats have wings.",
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
                "Extract & Solve Step-by-Step",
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
              _mode == 0 ? Icons.sync_alt_rounded : Icons.grid_on_rounded,
              color: Colors.white,
            ),
            label: Text(
              _mode == 0
                  ? "Evaluate Biconditional (P ⇔ Q) Step-by-Step"
                  : "Build Complete Multi-Column Truth Table",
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

  double _colWidthForHeader(String plainHeader) {
    return math.max(70.0, plainHeader.length * 10.2 + 38.0);
  }

  Widget _buildTruthPill(bool isTrue) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isTrue ? Colors.green.shade100 : Colors.red.shade100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isTrue ? Colors.green.shade700 : Colors.red.shade700,
          width: 1.4,
        ),
      ),
      child: Text(
        isTrue ? 'T' : 'F',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13.0,
          color: isTrue ? Colors.green.shade900 : Colors.red.shade900,
        ),
      ),
    );
  }

  Widget _buildTruthTableMatrix(BiconditionalCanvasData cd) {
    const double scenarioW = 175.0;
    final Map<int, TableColumnWidth> widths = {
      0: const FixedColumnWidth(scenarioW),
      for (int i = 0; i < cd.colHeadersPlain.length; i++)
        i + 1: FixedColumnWidth(_colWidthForHeader(cd.colHeadersPlain[i])),
    };

    final int lastCol = cd.colHeadersLaTeX.length - 1;
    final Color? lastColHeaderBg = cd.classificationTag == 'TAUTOLOGY'
        ? Colors.green.shade100
        : (cd.classificationTag == 'CONTRADICTION'
        ? Colors.red.shade100
        : Colors.amber.shade100);
    final Color? lastColCellBg = cd.classificationTag == 'TAUTOLOGY'
        ? Colors.green.shade50
        : (cd.classificationTag == 'CONTRADICTION'
        ? Colors.red.shade50
        : Colors.amber.shade50.withOpacity(0.55));

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Table(
          columnWidths: widths,
          border: TableBorder.all(
            color: Colors.deepPurple.shade200,
            width: 1.4,
            borderRadius: BorderRadius.circular(8),
          ),
          children: [
            TableRow(
              decoration: BoxDecoration(color: Colors.deepPurple.shade100),
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: Text(
                    'Row',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12.0,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
                for (int ci = 0; ci < cd.colHeadersLaTeX.length; ci++)
                  Container(
                    color: ci == lastCol ? lastColHeaderBg : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Math.tex(
                          cd.colHeadersLaTeX[ci],
                          textStyle: const TextStyle(
                            fontSize: 14.0,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            for (int r = 0; r < cd.rows.length; r++)
              TableRow(
                decoration: BoxDecoration(
                  color: r.isEven ? Colors.white : Colors.grey.shade50,
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Text(
                      cd.rowScenarios[r],
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                  for (int ci = 0; ci < cd.rows[r].length; ci++)
                    Container(
                      color: ci == lastCol ? lastColCellBg : null,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Center(child: _buildTruthPill(cd.rows[r][ci])),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisualizerArea(
      BiconditionalCanvasData cd,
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
                color: cd.mode == 0
                    ? Colors.white
                    : Colors.deepPurple.shade50.withOpacity(0.45),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: cd.mode == 0
                  ? CustomPaint(
                painter: _TwoWayBridgePainter(data: cd),
                size: Size.infinite,
              )
                  : Center(child: _buildTruthTableMatrix(cd)),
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

    final BiconditionalCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    double requiredWidth = 680.0;
    if (cd.mode == 1) {
      requiredWidth = math.max(
        680.0,
        175.0 +
            cd.colHeadersPlain.fold<double>(
              0.0,
                  (s, h) => s + _colWidthForHeader(h),
            ) +
            84.0,
      );
    }
    final double canvasWidth = math.max(screenWidth, requiredWidth);
    final double canvasHeight =
    cd.mode == 1 && cd.rows.length > 4 ? 590.0 : 495.0;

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
                    ? "1. Two-Way Biconditional Bridge Diagram:"
                    : "1. Colour-Coded Multi-Column Truth Table:",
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
                _result!.highlightSuccess,
              ),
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
            final bool redCard =
                entry.key == 'Truth Value' && !_result!.highlightSuccess;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: redCard ? Colors.red.shade50 : Colors.green.shade50,
                border: Border.all(
                  color: redCard ? Colors.red.shade400 : Colors.green.shade300,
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
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        color: redCard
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
          "3. Exam-Ready Workings:",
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
          'Biconditional Statements (⇔)',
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

/// CustomPainter drawing the Two-Way Bridge Diagram for Biconditional Statements (P ⇔ Q):
/// Shows Forward Arrow (P ⇒ Q) on top AND Backward Arrow (Q ⇒ P) below, proving why BOTH
/// directions must hold (Twins Rule: T ⇔ T = T and F ⇔ F = T!).
class _TwoWayBridgePainter extends CustomPainter {
  final BiconditionalCanvasData data;

  const _TwoWayBridgePainter({required this.data});

  void _drawCard(
      Canvas canvas,
      Rect r,
      String title,
      String body,
      String pill,
      bool isTrue,
      Color border,
      ) {
    final RRect rr = RRect.fromRectAndRadius(r, const Radius.circular(10));
    canvas.drawRRect(
      rr,
      Paint()..color = isTrue ? Colors.green.shade50 : Colors.red.shade50,
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final TextPainter t1 = TextPainter(
      text: TextSpan(
        text: title,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: border,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width - 14);

    final TextPainter t2 = TextPainter(
      text: TextSpan(
        text: body,
        style: const TextStyle(
          fontSize: 12.0,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width - 16);

    final TextPainter t3 = TextPainter(
      text: TextSpan(
        text: pill,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
          color: isTrue ? Colors.green.shade900 : Colors.red.shade900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    t1.paint(canvas, Offset(r.center.dx - t1.width / 2, r.top + 8));
    t2.paint(canvas, Offset(r.center.dx - t2.width / 2, r.center.dy - t2.height / 2));
    t3.paint(canvas, Offset(r.center.dx - t3.width / 2, r.bottom - t3.height - 8));
  }

  void _drawDirectedBridge(
      Canvas canvas,
      double x1,
      double x2,
      double y,
      bool pointRight,
      String label,
      bool ok,
      ) {
    final Color col = ok ? Colors.green.shade700 : Colors.red.shade700;
    final Paint p = Paint()
      ..color = col
      ..strokeWidth = 2.6;
    canvas.drawLine(Offset(x1, y), Offset(x2, y), p);
    if (pointRight) {
      canvas.drawLine(Offset(x2 - 9, y - 6), Offset(x2, y), p);
      canvas.drawLine(Offset(x2 - 9, y + 6), Offset(x2, y), p);
    } else {
      canvas.drawLine(Offset(x1 + 9, y - 6), Offset(x1, y), p);
      canvas.drawLine(Offset(x1 + 9, y + 6), Offset(x1, y), p);
    }
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: col,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((x1 + x2) / 2 - tp.width / 2, y - 16));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 260 || h < 120) return;

    final double cy = h * 0.44;
    final Rect leftCard = Rect.fromCenter(
      center: Offset(w * 0.21, cy),
      width: w * 0.34,
      height: h * 0.64,
    );
    final Rect rightCard = Rect.fromCenter(
      center: Offset(w * 0.79, cy),
      width: w * 0.34,
      height: h * 0.64,
    );

    _drawCard(
      canvas,
      leftCard,
      'STATEMENT ${data.pSym}',
      data.pTextPlain,
      'Truth: ${data.pVal ? 'TRUE (T)' : 'FALSE (F)'}',
      data.pVal,
      Colors.deepPurple,
    );
    _drawCard(
      canvas,
      rightCard,
      'STATEMENT ${data.qSym}',
      data.qTextPlain,
      'Truth: ${data.qVal ? 'TRUE (T)' : 'FALSE (F)'}',
      data.qVal,
      Colors.teal.shade700,
    );

    // Top Bridge: Forward P ⇒ Q
    _drawDirectedBridge(
      canvas,
      leftCard.right + 10,
      rightCard.left - 10,
      cy - 18,
      true,
      '${data.pSym} ⇒ ${data.qSym} = ${data.fwdVal ? 'T ✓' : 'F ✗'}',
      data.fwdVal,
    );

    // Bottom Bridge: Backward Q ⇒ P
    _drawDirectedBridge(
      canvas,
      leftCard.right + 10,
      rightCard.left - 10,
      cy + 26,
      false,
      '${data.qSym} ⇒ ${data.pSym} = ${data.bwdVal ? 'T ✓' : 'F ✗'}',
      data.bwdVal,
    );

    // Verdict Stamp at Bottom
    final TextPainter badge = TextPainter(
      text: TextSpan(
        text: data.twinsStatusPlain,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
          color: data.finalVal ? Colors.green.shade800 : Colors.red.shade800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    badge.paint(canvas, Offset(w / 2 - badge.width / 2, h * 0.85));
  }

  @override
  bool shouldRepaint(covariant _TwoWayBridgePainter oldDelegate) => true;
}