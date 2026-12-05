import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/services/math_ai_service.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'sum_and_product_of_roots_logic.dart';
import 'sum_and_product_of_roots_models.dart';

class SumAndProductOfRootsScreen extends StatefulWidget {
  const SumAndProductOfRootsScreen({super.key});

  @override
  State<SumAndProductOfRootsScreen> createState() =>
      _SumAndProductOfRootsScreenState();
}

class _SumAndProductOfRootsScreenState
    extends State<SumAndProductOfRootsScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Sum & Product Builder
  int _toolMode = 0; // 0..4
  int _subOption = 0; // For Mode 0: 0 = Standard a, b, c; 1 = Rearrange LHS = RHS

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _varCtrl = TextEditingController();
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();

  SumProductRootsResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _varCtrl.dispose();
    _p1Ctrl.dispose();
    _p2Ctrl.dispose();
    _p3Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _varCtrl.clear();
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
  }

  void _applyPreset(SumProductRootsPreset p) {
    setState(() {
      _toolMode = p.toolMode;
      _subOption = p.subOption;
      _varCtrl.text = p.varName == 'x' ? '' : p.varName;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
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
            'Please enter a sum & product of roots question or upload a photo.',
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
      final String promptText = '''
      You are a strict JSON extractor for SS2 Mathematics — Sum & Product of Roots of Quadratic Equations.
      Choose toolMode:
      - toolMode 0 (Find sum α+β and product αβ from an equation):
        * subOption 0 (Already standard ax^2 + bx + c = 0): varName = variable letter, p1 = a, p2 = b, p3 = c.
        * subOption 1 (Needs rearrangement LHS = RHS, e.g. 2x^2 + 9x = 6, a(a - 1) = 5, x + 1/x = 3): varName = variable letter, p1 = LHS string, p2 = RHS string, p3 = "".
      - toolMode 1 (Form equation ax^2 + bx + c = 0 given sum and product of roots):
        * varName = variable letter (default "x"), p1 = sum (integer, fraction like "3/2", or decimal like "1.5"), p2 = product (e.g. "-1.2" or "-5/2").
      - toolMode 2 (Form equation given two individual roots α and β):
        * varName = variable letter, p1 = α, p2 = β.
      - toolMode 3 (Evaluate symmetric functions like α^2 + β^2, 1/α + 1/β, (α - β)^2 from ax^2 + bx + c = 0):
        * varName = variable letter, p1 = a, p2 = b, p3 = c.
      - toolMode 4 (Derive x^2 - (α + β)x + αβ = 0).

      Return ONLY valid JSON:
      {"toolMode": 0, "subOption": 0, "varName": "x", "p1": "5", "p2": "-4", "p3": "-9"}
      User Prompt: "$inputText"
      ''';

      Uint8List? imageBytes;
      if (_selectedImage != null) {
        imageBytes = await _selectedImage!.readAsBytes();
      }

      // Uses centralized MathAiService (gemini-3.8-flash -> gemini-3.5-flash-lite -> gemini-4-hydrogen)
      final Map<String, dynamic> jsonMap = await MathAiService.extractJson(
        prompt: promptText,
        imageBytes: imageBytes,
      );
      if (!mounted) return;

      final String extractedVar = (jsonMap['varName'] ?? 'x').toString().trim();
      setState(() {
        _toolMode = ((jsonMap['toolMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _subOption = ((jsonMap['subOption'] as num?)?.toInt() ?? 0).clamp(0, 1);
        _varCtrl.text = extractedVar == 'x' ? '' : extractedVar;
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _inputMode = 1;
      });
      _solveManual();
    } on MathAiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Tool Card or 1-tap preset in the Builder.',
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
    final res = SumProductRootsLogic.solve(
      toolMode: _toolMode,
      subOption: _subOption,
      varNameRaw: _varCtrl.text.trim().isEmpty ? 'x' : _varCtrl.text.trim(),
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
    );
    setState(() {
      _result = res;
      _showAllSteps = true;
      _playbackStep = res.valid ? res.canvasData.totalSteps : 1;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_result != null && _result!.valid) {
        _canvasTransformController.value = Matrix4.identity();
      }
    });
  }

  String _previewNum(TextEditingController c, String fb) {
    final t = c.text.trim();
    if (t.isEmpty) return fb;
    final f = RegExp(r'^([+-]?\d+)\s*/\s*(\d+)$').firstMatch(t);
    if (f != null) {
      final numStr = f.group(1)!;
      final neg = numStr.startsWith('-');
      final absN = neg ? numStr.substring(1) : numStr;
      return '${neg ? "-" : ""}\\frac{$absN}{${f.group(2)}}';
    }
    return MathInputSanitizer.termToLaTeX(t);
  }

  String _buildLivePreviewLaTeX() {
    final String v = _varCtrl.text.trim().isEmpty
        ? 'x'
        : _varCtrl.text.trim().replaceAll(RegExp(r'[^a-zA-Z]'), '');
    final String sym = v.isEmpty ? 'x' : v[0];

    switch (_toolMode) {
      case 0:
        if (_subOption == 1) {
          final l = _p1Ctrl.text.trim().isEmpty
              ? '2$sym^2 + 9$sym'
              : _p1Ctrl.text.trim();
          final r = _p2Ctrl.text.trim().isEmpty ? '6' : _p2Ctrl.text.trim();
          return '$l = $r \\longrightarrow \\alpha + \\beta \\; \\& \\; \\alpha\\beta';
        }
        return '(${_previewNum(_p1Ctrl, "5")})$sym^2 + (${_previewNum(_p2Ctrl, "-4")})$sym + (${_previewNum(_p3Ctrl, "-9")}) = 0 \\longrightarrow \\alpha + \\beta, \\; \\alpha\\beta';
      case 1:
        return '$sym^2 - (${_previewNum(_p1Ctrl, "\\alpha+\\beta")})$sym + (${_previewNum(_p2Ctrl, "\\alpha\\beta")}) = 0';
      case 2:
        return '\\alpha = ${_previewNum(_p1Ctrl, "9")}, \\; \\beta = ${_previewNum(_p2Ctrl, "-1")} \\longrightarrow a$sym^2 + b$sym + c = 0';
      case 3:
        return '(${_previewNum(_p1Ctrl, "2")})$sym^2 + (${_previewNum(_p2Ctrl, "-5")})$sym + (${_previewNum(_p3Ctrl, "1")}) = 0 \\longrightarrow \\alpha^2 + \\beta^2, \\; \\frac{1}{\\alpha} + \\frac{1}{\\beta}';
      default:
        return '(x - \\alpha)(x - \\beta) = 0 \\iff x^2 - (\\alpha + \\beta)x + \\alpha\\beta = 0';
    }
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
    const presets = SumProductRootsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS2 Examples 10–11, Exercise 3f & WAEC Problems (1-Tap):",
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: presets.map((p) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ActionChip(
                  avatar: const Icon(
                    Icons.compare_arrows_rounded,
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

  Widget _buildModeCards() {
    const List<({int id, String title, String sub})> modes = [
      (id: 0, title: 'Eq → α+β, αβ', sub: 'Find Sum &\nProduct (Ex. 10)'),
      (id: 1, title: 'α+β, αβ → Eq', sub: 'Form Equation\n(Ex. 11 & 3f Q2)'),
      (id: 2, title: 'Roots α, β → Eq', sub: 'Build Equation\nfrom 2 Roots'),
      (id: 3, title: 'Symmetric WAEC', sub: 'α²+β², 1/α+1/β\n& (α − β)²'),
      (id: 4, title: 'Derivation Guide', sub: 'Prove Equation\n(1) (Page 39)'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Sum & Product of Roots Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _toolMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _toolMode = m.id;
                      _subOption = 0;
                      _clearFields();
                    });
                  },
                  child: Container(
                    width: 132,
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      color: sel ? Colors.deepPurple : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: sel
                            ? Colors.deepPurple
                            : Colors.deepPurple.shade200,
                        width: sel ? 2.2 : 1.4,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          m.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.2,
                            fontWeight: FontWeight.bold,
                            color: sel ? Colors.amberAccent : Colors.deepPurple,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          m.sub,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: sel
                                ? Colors.white
                                : Colors.deepPurple.shade800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildVisualInputs() {
    Widget slot(
        TextEditingController ctrl,
        String label,
        String hint, {
          TextInputType kb = TextInputType.text,
        }) =>
        MathSlotBox(
          controller: ctrl,
          label: label,
          hint: hint,
          keyboardType: kb,
          onChanged: () => setState(() {}),
        );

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
            label: 'Live Sum & Product Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Equation (1): x² − (α + β)x + αβ = 0. Supports integers (-5), fractions (3/2, -7/3), and decimals (1.5, -1.2)!',
          ),
          const SizedBox(height: 12),

          if (_toolMode == 0) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Standard ax² + bx + c = 0'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Rearrange LHS = RHS'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_subOption == 0) ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Coeff. a (x²)', 'e.g. 5')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Coeff. b (x)', 'e.g. -4')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p3Ctrl, 'Constant c', 'e.g. -9')),
                ],
              ),
              const SizedBox(height: 10),
              slot(
                _varCtrl,
                'Variable Letter (Optional, defaults to x)',
                'e.g. x, y, a',
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      'Left-Hand Side (LHS)',
                      'e.g. 2x^2 + 9x, a(a - 1), x + 1/x',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      'Right-Hand Side (RHS)',
                      'e.g. 6, 5, 3, 3x + 1',
                    ),
                  ),
                ],
              ),
            ],
          ] else if (_toolMode == 1) ...[
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    'Sum of Roots (α + β)',
                    'e.g. -5, 1.5, 3/2, -7/3',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    'Product of Roots (αβ)',
                    'e.g. 6, -1.2, -5/2, 0',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            slot(
              _varCtrl,
              'Variable Letter (Optional, defaults to x)',
              'e.g. x',
            ),
          ] else if (_toolMode == 2) ...[
            Row(
              children: [
                Expanded(
                  child: slot(_p1Ctrl, 'First Root (α)', 'e.g. 9 or 2/3'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p2Ctrl, 'Second Root (β)', 'e.g. -1 or -1/2'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            slot(
              _varCtrl,
              'Variable Letter (Optional, defaults to x)',
              'e.g. x',
            ),
          ] else if (_toolMode == 3) ...[
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'Coeff. a (x²)', 'e.g. 2')),
                const SizedBox(width: 8),
                Expanded(child: slot(_p2Ctrl, 'Coeff. b (x)', 'e.g. -5')),
                const SizedBox(width: 8),
                Expanded(child: slot(_p3Ctrl, 'Constant c', 'e.g. 1')),
              ],
            ),
            const SizedBox(height: 10),
            slot(
              _varCtrl,
              'Variable Letter (Optional, defaults to x)',
              'e.g. x',
            ),
          ] else ...[
            const Text(
              'Tap the button below to view the complete derivation of x² − (α + β)x + αβ = 0 and Vieta’s formulas α + β = −b/a and αβ = c/a.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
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
                  "📐 Sum & Product Builder",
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
                    "Powered by Gemini 3.8 Flash! Snap a photo or type any sum & product of roots question (e.g. find sum & product of x + 1/x = 3, or form the equation for sum 3/2 and product -5/2).",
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
                  child:
                  const Text("Remove", style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          TextField(
            controller: _aiController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: "Sum & Product of Roots Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Find the equation whose sum and product of roots are 1.5 and -1.2.",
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
          _buildModeCards(),
          const SizedBox(height: 14),
          _buildVisualInputs(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: const Icon(Icons.compare_arrows_rounded, color: Colors.white),
            label: Text(
              _toolMode == 4
                  ? "Show Complete Derivation & Guide"
                  : (_toolMode == 1 || _toolMode == 2
                  ? "Form Quadratic Equation Step-by-Step"
                  : "Find Sum & Product Step-by-Step"),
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

  Widget _buildGivenSummaryCard(SumProductRootsResult res) {
    if (res.givenSummaryItems.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.indigo.shade300, width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.fact_check_rounded,
                  color: Colors.indigo.shade800, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Given Information & Setup:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Colors.indigo.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in res.givenSummaryItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo.shade800,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: 13.2,
                        color: Colors.grey.shade900,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControlBar(SumProductRootsResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final SumProductRootsStep activeInfo =
    res.steps[(activeStep - 1).clamp(0, res.steps.length - 1)];

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.deepPurple.shade200, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _showAllSteps = false;
                    _playbackStep = 1;
                  });
                },
                icon: const Icon(Icons.replay_rounded, size: 16),
                label: const Text('Step 1', style: TextStyle(fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.deepPurple,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
              ),
              ElevatedButton.icon(
                onPressed: (!_showAllSteps && _playbackStep <= 1)
                    ? null
                    : () {
                  setState(() {
                    if (_showAllSteps) {
                      _showAllSteps = false;
                      _playbackStep = math.max(1, total - 1);
                    } else {
                      _playbackStep = math.max(1, _playbackStep - 1);
                    }
                  });
                },
                icon: const Icon(Icons.chevron_left_rounded, size: 18),
                label: const Text('Prev', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.deepPurple,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.deepPurple,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  _showAllSteps
                      ? 'All $total Steps'
                      : 'Step $_playbackStep / $total',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: (!_showAllSteps && _playbackStep >= total)
                    ? null
                    : () {
                  setState(() {
                    if (_showAllSteps) {
                      _showAllSteps = false;
                      _playbackStep = 1;
                    } else {
                      _playbackStep = math.min(total, _playbackStep + 1);
                    }
                  });
                },
                icon: const Icon(Icons.chevron_right_rounded, size: 18),
                label: const Text('Next', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
              ),
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    _showAllSteps = true;
                    _playbackStep = total;
                  });
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.green.shade800,
                  side: BorderSide(color: Colors.green.shade700),
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                child: const Text(
                  'Show All',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.shade300),
            ),
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline_rounded,
                    size: 16, color: Colors.orange.shade800),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildRichMathText(
                    _showAllSteps
                        ? '**Interactive Vieta Coefficient Bridge Shown!** Tap **Step 1** or any step card below to spotlight each transformation.'
                        : '**${activeInfo.ruleUsed}** — ${activeInfo.title}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade900,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
      SumProductCanvasData cd,
      double canvasWidth,
      double canvasHeight,
      ) {
    final int highlightStep = _showAllSteps ? -1 : _playbackStep;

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
                fontSize: 12.8,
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
              decoration: BoxDecoration(
                color: const Color(0xFFFBFCFF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CustomPaint(
                  painter: _SumProductRootsBoardPainter(
                    data: cd,
                    highlightStep: highlightStep,
                  ),
                  size: Size.infinite,
                ),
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

    final SumProductCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
    const double canvasHeight = 500.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 28),
        if (_result!.ruleRecallTitle.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade400, width: 1.6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb_rounded,
                        color: Colors.orange.shade800, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _result!.ruleRecallTitle,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                          color: Colors.orange.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _buildRichMathText(
                  _result!.ruleRecallBody,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Colors.grey.shade900,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
        if (_result!.givenSummaryItems.isNotEmpty) ...[
          _buildGivenSummaryCard(_result!),
          const SizedBox(height: 20),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Sum & Product Vieta Bridge Board:",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                  fontSize: 18,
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
        const SizedBox(height: 10),
        _buildPlaybackControlBar(_result!),
        const SizedBox(height: 10),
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
        const SizedBox(height: 30),
        const Text(
          "2. Verified Sum, Product & Formed Equation Answers:",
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
          "3. Exam-Ready Solution Protocol:",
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding:
            const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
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
                            fontSize: 14.0,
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight on Board!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((SumProductRootsStep st) {
          final bool isActive = !_showAllSteps && _playbackStep == st.stepNumber;
          final List<String> mathLines = st.mathLinesLaTeX
              .map((String l) => l.trim())
              .where((String l) => l.isNotEmpty)
              .toList();

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            elevation: isActive ? 3 : 1,
            color: st.isRuleRecall ? Colors.amber.shade50 : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isActive
                    ? Colors.deepOrange
                    : (st.isRuleRecall
                    ? Colors.orange.shade300
                    : Colors.transparent),
                width: isActive ? 2.0 : 1.2,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                setState(() {
                  _showAllSteps = false;
                  _playbackStep = st.stepNumber;
                });
              },
              child: ListTile(
                contentPadding:
                const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                leading: CircleAvatar(
                  backgroundColor: isActive
                      ? Colors.deepOrange
                      : (st.isRuleRecall
                      ? Colors.orange.shade700
                      : Colors.deepPurple.shade100),
                  foregroundColor: (isActive || st.isRuleRecall)
                      ? Colors.white
                      : Colors.deepPurple,
                  child: Text(
                    '${st.stepNumber}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      margin: const EdgeInsets.only(bottom: 4),
                      decoration: BoxDecoration(
                        color: st.isRuleRecall
                            ? Colors.orange.shade200
                            : Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        st.isRuleRecall
                            ? '💡 ${st.ruleUsed}'
                            : '📐 ${st.ruleUsed}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade900,
                        ),
                      ),
                    ),
                    _buildRichMathText(
                      st.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    _buildRichMathText(
                      st.description,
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
                                padding:
                                const EdgeInsets.symmetric(vertical: 5.0),
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Math.tex(
                                    mLine,
                                    textStyle: const TextStyle(
                                      fontSize: 14.2,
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
          'Sum & Product of Roots',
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

/// Interactive Vieta Coefficient Bridge & Symmetric Identities CustomPainter!
class _SumProductRootsBoardPainter extends CustomPainter {
  final SumProductCanvasData data;
  final int highlightStep;

  const _SumProductRootsBoardPainter({
    required this.data,
    required this.highlightStep,
  });

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.4,
        Color color = Colors.black87,
        bool pillBg = false,
        Color? pillColor,
      }) {
    if (text.isEmpty) return;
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

    if (pillBg) {
      final Rect r = Rect.fromCenter(
        center: center,
        width: tp.width + 10,
        height: tp.height + 5,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(6)),
        Paint()..color = pillColor ?? const Color.fromRGBO(255, 255, 255, 0.94),
      );
    }
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  void _drawArrow(Canvas canvas, Offset from, Offset to, Color color) {
    canvas.drawLine(
      from,
      to,
      Paint()
        ..color = color
        ..strokeWidth = 2.0,
    );
    final double ang = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const double head = 8.0;
    final Path p = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(to.dx - head * math.cos(ang - 0.45),
          to.dy - head * math.sin(ang - 0.45))
      ..lineTo(to.dx - head * math.cos(ang + 0.45),
          to.dy - head * math.sin(ang + 0.45))
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  void _drawBox(
      Canvas canvas,
      Rect rect, {
        required String title,
        required String value,
        required Color bg,
        required Color border,
        required Color textColor,
        bool hot = false,
      }) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(10)),
      Paint()..color = hot ? Colors.amber.shade100 : bg,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(10)),
      Paint()
        ..color = hot ? Colors.deepOrange : border
        ..style = PaintingStyle.stroke
        ..strokeWidth = hot ? 2.4 : 1.7,
    );
    _drawText(
      canvas,
      title,
      Offset(rect.center.dx, rect.top + rect.height * 0.30),
      fontSize: 10.0,
      color: Colors.blueGrey.shade700,
    );
    _drawText(
      canvas,
      value,
      Offset(rect.center.dx, rect.top + rect.height * 0.68),
      fontSize: 12.0,
      color: textColor,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 220 || size.height < 140) return;

    // 1. Subtle Blueprint Grid
    final Paint gridP = Paint()
      ..color = Colors.blueGrey.shade50
      ..strokeWidth = 0.8;
    for (double x = 0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridP);
    }
    for (double y = 0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridP);
    }

    final bool s1Hot = highlightStep != -1 &&
        data.stage1HighlightSteps.contains(highlightStep);
    final bool s2Hot = highlightStep != -1 &&
        data.stage2HighlightSteps.contains(highlightStep);
    final bool s3Hot = highlightStep != -1 &&
        data.stage3HighlightSteps.contains(highlightStep);

    final double cx = size.width / 2;

    if (data.visualKind == SumProductVisualKind.symmetricIdentitiesBoard) {
      _drawText(
        canvas,
        'Symmetric Identities Powered by (α + β) and αβ',
        Offset(cx, 16),
        fontSize: 11.4,
        color: Colors.deepPurple.shade900,
      );

      final Rect topBox = Rect.fromCenter(
        center: Offset(cx, 56),
        width: math.min(size.width - 48, 440),
        height: 44,
      );
      _drawBox(
        canvas,
        topBox,
        title: 'Base Vieta Values from ${data.standardEqPlain}',
        value: 'α + β = ${data.sumPlain}     •     αβ = ${data.productPlain}',
        bg: Colors.deepPurple.shade50,
        border: Colors.deepPurple.shade500,
        textColor: Colors.deepPurple.shade900,
        hot: s1Hot,
      );

      final double cardW = (size.width - 68) / 2;
      final double cardH = 54.0;
      final Rect r1 = Rect.fromLTWH(24, 100, cardW, cardH);
      final Rect r2 = Rect.fromLTWH(44 + cardW, 100, cardW, cardH);
      final Rect r3 = Rect.fromLTWH(24, 166, cardW, cardH);
      final Rect r4 = Rect.fromLTWH(44 + cardW, 166, cardW, cardH);

      _drawBox(
        canvas,
        r1,
        title: 'α² + β² = (α + β)² − 2αβ',
        value: data.sumSquaresPlain,
        bg: Colors.teal.shade50,
        border: Colors.teal.shade700,
        textColor: Colors.teal.shade900,
        hot: s2Hot,
      );
      _drawBox(
        canvas,
        r2,
        title: '(α − β)² = (α + β)² − 4αβ',
        value: data.diffSquaredPlain,
        bg: Colors.indigo.shade50,
        border: Colors.indigo.shade700,
        textColor: Colors.indigo.shade900,
        hot: s2Hot,
      );
      _drawBox(
        canvas,
        r3,
        title: '1/α + 1/β = (α + β) / αβ',
        value: data.sumReciprocalsPlain,
        bg: Colors.green.shade50,
        border: Colors.green.shade700,
        textColor: Colors.green.shade900,
        hot: s3Hot,
      );
      _drawBox(
        canvas,
        r4,
        title: 'α/β + β/α = (α² + β²) / αβ',
        value: data.ratioSumPlain,
        bg: Colors.amber.shade50,
        border: Colors.orange.shade800,
        textColor: Colors.orange.shade900,
        hot: s3Hot,
      );
      return;
    }

    if (data.visualKind == SumProductVisualKind.vietaToEquationBuilderBoard) {
      _drawText(
        canvas,
        'Equation Builder Flow:  ${data.variableSymbol}² − (α + β)${data.variableSymbol} + αβ = 0',
        Offset(cx, 16),
        fontSize: 11.4,
        color: Colors.deepPurple.shade900,
      );

      final double wHalf = math.min((size.width - 72) / 2, 230);
      final Rect topL = Rect.fromLTWH(cx - wHalf - 12, 34, wHalf, 48);
      final Rect topR = Rect.fromLTWH(cx + 12, 34, wHalf, 48);

      _drawBox(
        canvas,
        topL,
        title: data.rootAlphaPlain.isNotEmpty
            ? 'Sum (α = ${data.rootAlphaPlain}, β = ${data.rootBetaPlain})'
            : 'Given Sum (α + β)',
        value: 'α + β = ${data.sumPlain}',
        bg: Colors.deepPurple.shade50,
        border: Colors.deepPurple.shade500,
        textColor: Colors.deepPurple.shade900,
        hot: s1Hot,
      );
      _drawBox(
        canvas,
        topR,
        title: 'Given Product (αβ)',
        value: 'αβ = ${data.productPlain}',
        bg: Colors.teal.shade50,
        border: Colors.teal.shade600,
        textColor: Colors.teal.shade900,
        hot: s1Hot,
      );

      final Rect midBox = Rect.fromCenter(
        center: Offset(cx, 126),
        width: math.min(size.width - 56, 420),
        height: 46,
      );
      _drawArrow(canvas, Offset(topL.center.dx, topL.bottom),
          Offset(cx - 48, midBox.top), Colors.deepPurple);
      _drawArrow(canvas, Offset(topR.center.dx, topR.bottom),
          Offset(cx + 48, midBox.top), Colors.teal.shade700);

      _drawBox(
        canvas,
        midBox,
        title: 'Substitute Into ${data.variableSymbol}² − (α + β)${data.variableSymbol} + αβ = 0',
        value: data.monicEqPlain,
        bg: Colors.amber.shade50,
        border: Colors.orange.shade800,
        textColor: Colors.orange.shade900,
        hot: s2Hot,
      );

      final Rect botBox = Rect.fromCenter(
        center: Offset(cx, 198),
        width: math.min(size.width - 56, 420),
        height: 48,
      );
      _drawArrow(canvas, Offset(cx, midBox.bottom), Offset(cx, botBox.top),
          Colors.green.shade800);
      _drawText(
        canvas,
        data.lcmMultiplierPlain,
        Offset(cx + 58, (midBox.bottom + botBox.top) / 2),
        fontSize: 10.0,
        color: Colors.green.shade900,
        pillBg: true,
      );

      _drawBox(
        canvas,
        botBox,
        title: 'Final Integer Equation (a${data.variableSymbol}² + b${data.variableSymbol} + c = 0)',
        value: data.standardEqPlain,
        bg: Colors.green.shade50,
        border: Colors.green.shade800,
        textColor: Colors.green.shade900,
        hot: s3Hot,
      );
      return;
    }

    // Default: Equation → Monic Form → Sum & Product Vieta Bridge (Modes 0 & 4)
    _drawText(
      canvas,
      'Vieta Coefficient Bridge: Standard Equation → Monic Form → Sum & Product',
      Offset(cx, 16),
      fontSize: 11.4,
      color: Colors.deepPurple.shade900,
    );

    final Rect topBox = Rect.fromCenter(
      center: Offset(cx, 54),
      width: math.min(size.width - 56, 420),
      height: 44,
    );
    _drawBox(
      canvas,
      topBox,
      title: 'Standard Form (a${data.variableSymbol}² + b${data.variableSymbol} + c = 0)',
      value: data.standardEqPlain,
      bg: Colors.deepPurple.shade50,
      border: Colors.deepPurple.shade600,
      textColor: Colors.deepPurple.shade900,
      hot: s1Hot,
    );

    final Rect midBox = Rect.fromCenter(
      center: Offset(cx, 122),
      width: math.min(size.width - 56, 420),
      height: 44,
    );
    _drawArrow(canvas, Offset(cx, topBox.bottom), Offset(cx, midBox.top),
        Colors.deepPurple);
    _drawText(
      canvas,
      'Divide by a',
      Offset(cx + 50, (topBox.bottom + midBox.top) / 2),
      fontSize: 9.8,
      color: Colors.deepPurple.shade800,
      pillBg: true,
    );

    _drawBox(
      canvas,
      midBox,
      title: 'Compare with ${data.variableSymbol}² − (α + β)${data.variableSymbol} + αβ = 0',
      value: data.monicEqPlain,
      bg: Colors.amber.shade50,
      border: Colors.orange.shade800,
      textColor: Colors.orange.shade900,
      hot: s2Hot,
    );

    final double wHalf = math.min((size.width - 72) / 2, 230);
    final Rect botL = Rect.fromLTWH(cx - wHalf - 12, 174, wHalf, 48);
    final Rect botR = Rect.fromLTWH(cx + 12, 174, wHalf, 48);

    _drawArrow(canvas, Offset(cx - 50, midBox.bottom),
        Offset(botL.center.dx, botL.top), Colors.green.shade800);
    _drawArrow(canvas, Offset(cx + 50, midBox.bottom),
        Offset(botR.center.dx, botR.top), Colors.teal.shade700);

    _drawBox(
      canvas,
      botL,
      title: 'Sum of Roots (α + β = −b/a)',
      value: 'α + β = ${data.sumPlain}',
      bg: Colors.green.shade50,
      border: Colors.green.shade800,
      textColor: Colors.green.shade900,
      hot: s3Hot,
    );
    _drawBox(
      canvas,
      botR,
      title: 'Product of Roots (αβ = c/a)',
      value: 'αβ = ${data.productPlain}',
      bg: Colors.teal.shade50,
      border: Colors.teal.shade700,
      textColor: Colors.teal.shade900,
      hot: s3Hot,
    );
  }

  @override
  bool shouldRepaint(covariant _SumProductRootsBoardPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}