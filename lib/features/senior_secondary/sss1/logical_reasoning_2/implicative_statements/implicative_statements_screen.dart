import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'implicative_statements_logic.dart';
import 'implicative_statements_models.dart';

class ImplicativeStatementsScreen extends StatefulWidget {
  const ImplicativeStatementsScreen({super.key});

  @override
  State<ImplicativeStatementsScreen> createState() =>
      _ImplicativeStatementsScreenState();
}

class _ImplicativeStatementsScreenState
    extends State<ImplicativeStatementsScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Builder
  int _mode = 0; // 0: Build & Evaluate P ⇒ Q, 1: Converse/Inverse/Contrapositive, 2: Custom Table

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

  ImplicativeResult? _result;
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

  void _applyPreset(ImplicativePreset p) {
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
            'Please enter an implicative (If... then...) question or upload an image.',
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
      You are a strict JSON extractor for SS1 Implicative (Conditional) Statements (P ⇒ Q).
      Choose mode:
      - mode 0: Evaluate or identify Antecedent/Consequent of "If P, then Q" (pSym, qSym, pText, qText).
      - mode 1: Converse, Inverse, Contrapositive, or WAEC "Which statement is equivalent to A?" (pSym, qSym, pText, qText — make sure pText is the IF-clause!).
      - mode 2: Symbolic Implication Truth Table (exprRaw using P, Q, R, S and ~, ∧, ∨, ⇒, parentheses).

      Return ONLY valid JSON. Example:
      {"mode": 1, "pSym": "P", "qSym": "Q", "pText": "A student is in the final year", "qText": "The student is allowed to wear a white shirt"}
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

      final int m = ((jsonMap['mode'] as num?)?.toInt() ?? 0).clamp(0, 2);
      setState(() {
        _mode = m;
        if (m == 0 || m == 1) {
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
        _result = ImplicativeStatementsLogic.solveImplicationCheck(
          pSymRaw: _pSym,
          qSymRaw: _qSym,
          pTextRaw: _pTextCtrl.text,
          qTextRaw: _qTextCtrl.text,
          pTruthChoice: _pTruthChoice,
          qTruthChoice: _qTruthChoice,
        );
      } else if (_mode == 1) {
        _result = ImplicativeStatementsLogic.solveFourWayLab(
          pSymRaw: _pSym,
          qSymRaw: _qSym,
          pTextRaw: _pTextCtrl.text,
          qTextRaw: _qTextCtrl.text,
        );
      } else {
        _result = ImplicativeStatementsLogic.solveImplicationTable(_exprCtrl.text);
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
      return '$_pSym \\Rightarrow $_qSym \\quad (\\text{If } $_pSym, \\text{ then } $_qSym)';
    } else if (_mode == 1) {
      return '$_pSym \\Rightarrow $_qSym \\; \\equiv \\; \\sim $_qSym \\Rightarrow \\sim $_pSym';
    }
    final String t = _exprCtrl.text.trim();
    if (t.isEmpty) return '\\square \\Rightarrow \\square';
    return t
        .replaceAll('~', '\\sim ')
        .replaceAll('∧', ' \\land ')
        .replaceAll('∨', ' \\lor ')
        .replaceAll('⇒', ' \\Rightarrow ');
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
    const presets = ImplicativeStatementsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Implication Examples (1-Tap):",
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
                        ? Icons.arrow_forward_rounded
                        : (p.mode == 1
                        ? Icons.explore_outlined
                        : Icons.grid_on_rounded),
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
            label: 'Live Implicative Statement Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote: _mode == 0
                ? 'Tests Antecedent ⇒ Consequent using the Broken Promise Rule (False ONLY at T ⇒ F)!'
                : (_mode == 1
                ? 'Generates Original, Converse, Inverse & Contrapositive + proves P ⇒ Q ≡ ~Q ⇒ ~P!'
                : 'Tap the logic keypad below to build any 2-var or 3-var implication truth table!'),
          ),
          const SizedBox(height: 12),
          _buildSectionTitle("1. Pick Conditional Tool:"),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              (m: 0, l: 'If P, then Q Checker'),
              (m: 1, l: 'Converse / Inverse / Contrapositive'),
              (m: 2, l: 'Implication Truth Table'),
            ].map((o) {
              final bool sel = _mode == o.m;
              return ChoiceChip(
                label: Text(
                  o.l,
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
                onSelected: (_) => setState(() => _mode = o.m),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          if (_mode == 0 || _mode == 1) ...[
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
                  (a: 'S', b: 'R'),
                  (a: 'A', b: 'B'),
                ].map((pair) {
                  final bool sel = _pSym == pair.a && _qSym == pair.b;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        '${pair.a} ⇒ ${pair.b}',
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
              label: 'Antecedent ($_pSym — the "IF" clause)',
              hint: 'e.g. 2 + 3 = 5 or A student is in final year',
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: 8),
            MathSlotBox(
              controller: _qTextCtrl,
              label: 'Consequent ($_qSym — the "THEN" clause)',
              hint: 'e.g. 3 + 4 > 9 or He wears a white shirt',
              onChanged: () => setState(() {}),
            ),
          ],
          if (_mode == 0) ...[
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
          ] else if (_mode == 2) ...[
            MathSlotBox(
              controller: _exprCtrl,
              label: 'Implication Formula (1–3 Letters)',
              hint: 'e.g. ~P ⇒ Q or (P ∧ Q) ⇒ R',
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
                      (label: 'S', insert: 'S', cursorBack: 0),
                      (label: '~', insert: '~', cursorBack: 0),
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
                    "Snap a photo or type any 'If... then...', Converse/Inverse/Contrapositive, or Implication question!",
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
              labelText: "Implication Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. A student is allowed to wear a white shirt if he is in the final year. Find an equivalent statement.",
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
                "Extract & Solve Implication",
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
              _mode == 0
                  ? Icons.arrow_forward_rounded
                  : (_mode == 1
                  ? Icons.explore_rounded
                  : Icons.grid_on_rounded),
              color: Colors.white,
            ),
            label: Text(
              _mode == 0
                  ? "Evaluate Implication (P ⇒ Q) Step-by-Step"
                  : (_mode == 1
                  ? "Generate Converse, Inverse & Contrapositive"
                  : "Build Implication Truth Table"),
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
    return math.max(70.0, plainHeader.length * 10.5 + 36.0);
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

  Widget _buildTruthTableMatrix(ImplicativeCanvasData cd) {
    const double scenarioW = 175.0;
    final Map<int, TableColumnWidth> widths = {
      0: const FixedColumnWidth(scenarioW),
      for (int i = 0; i < cd.colHeadersPlain.length; i++)
        i + 1: FixedColumnWidth(_colWidthForHeader(cd.colHeadersPlain[i])),
    };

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
                for (final hTex in cd.colHeadersLaTeX)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Math.tex(
                          hTex,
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
                  color: r == cd.brokenRowIdx
                      ? Colors.red.shade50
                      : (r.isEven ? Colors.white : Colors.grey.shade50),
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
                        fontWeight: r == cd.brokenRowIdx
                            ? FontWeight.bold
                            : FontWeight.w600,
                        color: r == cd.brokenRowIdx
                            ? Colors.red.shade900
                            : Colors.grey.shade800,
                      ),
                    ),
                  ),
                  for (final v in cd.rows[r])
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Center(child: _buildTruthPill(v)),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisualizerArea(
      ImplicativeCanvasData cd,
      double canvasWidth,
      double canvasHeight,
      bool isSuccess,
      ) {
    Widget body;
    if (cd.mode == 0) {
      body = CustomPaint(
        painter: _PromiseArrowPainter(data: cd),
        size: Size.infinite,
      );
    } else if (cd.mode == 1) {
      body = CustomPaint(
        painter: _FourWayCompassPainter(data: cd),
        size: Size.infinite,
      );
    } else {
      body = Center(child: _buildTruthTableMatrix(cd));
    }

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
                color: cd.mode == 2
                    ? Colors.deepPurple.shade50.withOpacity(0.45)
                    : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: body,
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

    final ImplicativeCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    double requiredWidth = 680.0;
    if (cd.mode == 2) {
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
    cd.mode == 2 && cd.rows.length > 4 ? 580.0 : (cd.mode == 1 ? 520.0 : 485.0);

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
                    ? "1. Broken-Promise Implication Visualizer:"
                    : (cd.mode == 1
                    ? "1. 4-Way Conditional Equivalence Compass:"
                    : "1. Colour-Coded Implication Truth Table:"),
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
                entry.key.startsWith('Implication') && !_result!.highlightSuccess;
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
                        fontSize: 15.5,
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
          'Implicative Statements (⇒)',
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

/// CustomPainter drawing the Antecedent (P) ──⇒── Consequent (Q) Broken-Promise Arrow Visualizer.
class _PromiseArrowPainter extends CustomPainter {
  final ImplicativeCanvasData data;

  const _PromiseArrowPainter({required this.data});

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

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 260 || h < 110) return;

    final double cy = h * 0.44;
    final Rect leftCard = Rect.fromCenter(
      center: Offset(w * 0.22, cy),
      width: w * 0.36,
      height: h * 0.64,
    );
    final Rect rightCard = Rect.fromCenter(
      center: Offset(w * 0.78, cy),
      width: w * 0.36,
      height: h * 0.64,
    );

    _drawCard(
      canvas,
      leftCard,
      'ANTECEDENT (${data.pSym} — IF)',
      data.pTextPlain,
      'Truth: ${data.pVal ? 'TRUE (T)' : 'FALSE (F)'}',
      data.pVal,
      Colors.deepPurple,
    );
    _drawCard(
      canvas,
      rightCard,
      'CONSEQUENT (${data.qSym} — THEN)',
      data.qTextPlain,
      'Truth: ${data.qVal ? 'TRUE (T)' : 'FALSE (F)'}',
      data.qVal,
      Colors.teal.shade700,
    );

    // Big Implication Arrow in Middle
    final Color arrowCol =
    data.finalVal ? Colors.green.shade700 : Colors.red.shade700;
    final Paint ap = Paint()
      ..color = arrowCol
      ..strokeWidth = 3.0;
    canvas.drawLine(
      Offset(leftCard.right + 8, cy - 4),
      Offset(rightCard.left - 14, cy - 4),
      ap,
    );
    canvas.drawLine(
      Offset(leftCard.right + 8, cy + 4),
      Offset(rightCard.left - 14, cy + 4),
      ap,
    );
    canvas.drawLine(
      Offset(rightCard.left - 18, cy - 12),
      Offset(rightCard.left - 6, cy),
      ap,
    );
    canvas.drawLine(
      Offset(rightCard.left - 18, cy + 12),
      Offset(rightCard.left - 6, cy),
      ap,
    );

    final TextPainter badge = TextPainter(
      text: TextSpan(
        text: data.promiseStatusPlain,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
          color: arrowCol,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    badge.paint(canvas, Offset(w / 2 - badge.width / 2, h * 0.85));
  }

  @override
  bool shouldRepaint(covariant _PromiseArrowPainter oldDelegate) => true;
}

/// CustomPainter drawing the 4-Way Conditional Compass showing the green diagonal equivalence bridge
/// between Original (P ⇒ Q) and Contrapositive (~Q ⇒ ~P), and amber bridge between Converse and Inverse!
class _FourWayCompassPainter extends CustomPainter {
  final ImplicativeCanvasData data;

  const _FourWayCompassPainter({required this.data});

  void _drawQuad(
      Canvas canvas,
      Rect r,
      String title,
      String body,
      Color bg,
      Color border,
      Color titleColor,
      ) {
    final RRect rr = RRect.fromRectAndRadius(r, const Radius.circular(10));
    canvas.drawRRect(rr, Paint()..color = bg);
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
          color: titleColor,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width - 12);

    final TextPainter t2 = TextPainter(
      text: TextSpan(
        text: body,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 3,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width - 14);

    t1.paint(canvas, Offset(r.center.dx - t1.width / 2, r.top + 6));
    t2.paint(canvas, Offset(r.center.dx - t2.width / 2, r.top + 22));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 260 || h < 140) return;

    final double cw = w * 0.42;
    final double ch = h * 0.40;
    final Rect tl = Rect.fromLTWH(8, 6, cw, ch); // Original
    final Rect tr = Rect.fromLTWH(w - cw - 8, 6, cw, ch); // Converse
    final Rect bl = Rect.fromLTWH(8, h - ch - 6, cw, ch); // Inverse
    final Rect br = Rect.fromLTWH(w - cw - 8, h - ch - 6, cw, ch); // Contrapositive

    // Diagonal Equivalence Lines!
    canvas.drawLine(
      Offset(tl.right, tl.bottom),
      Offset(br.left, br.top),
      Paint()
        ..color = Colors.green.shade700
        ..strokeWidth = 3.0,
    );
    canvas.drawLine(
      Offset(tr.left, tr.bottom),
      Offset(bl.right, bl.top),
      Paint()
        ..color = Colors.orange.shade600
        ..strokeWidth = 2.0,
    );

    _drawQuad(
      canvas,
      tl,
      'ORIGINAL (${data.pSym} ⇒ ${data.qSym}) ✓',
      data.originalPlain,
      Colors.green.shade50,
      Colors.green.shade700,
      Colors.green.shade900,
    );
    _drawQuad(
      canvas,
      br,
      'CONTRAPOSITIVE (~${data.qSym} ⇒ ~${data.pSym}) ✓',
      data.contrapositivePlain,
      Colors.green.shade50,
      Colors.green.shade700,
      Colors.green.shade900,
    );
    _drawQuad(
      canvas,
      tr,
      'CONVERSE (${data.qSym} ⇒ ${data.pSym})',
      data.conversePlain,
      Colors.amber.shade50,
      Colors.orange.shade700,
      Colors.orange.shade900,
    );
    _drawQuad(
      canvas,
      bl,
      'INVERSE (~${data.pSym} ⇒ ~${data.qSym})',
      data.inversePlain,
      Colors.amber.shade50,
      Colors.orange.shade700,
      Colors.orange.shade900,
    );

    // Center Equivalence Badge
    final Offset mid = Offset(w / 2, h / 2);
    final Rect pill = Rect.fromCenter(center: mid, width: 108, height: 28);
    final RRect prr = RRect.fromRectAndRadius(pill, const Radius.circular(14));
    canvas.drawRRect(prr, Paint()..color = Colors.green.shade800);
    final TextPainter eqTp = TextPainter(
      text: const TextSpan(
        text: 'Green ≡ Same!',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    eqTp.paint(canvas, Offset(mid.dx - eqTp.width / 2, mid.dy - eqTp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _FourWayCompassPainter oldDelegate) => true;
}