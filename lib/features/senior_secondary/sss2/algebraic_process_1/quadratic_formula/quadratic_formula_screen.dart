import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/services/math_ai_service.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'quadratic_formula_logic.dart';
import 'quadratic_formula_models.dart';

class QuadraticFormulaScreen extends StatefulWidget {
  const QuadraticFormulaScreen({super.key});

  @override
  State<QuadraticFormulaScreen> createState() => _QuadraticFormulaScreenState();
}

class _QuadraticFormulaScreenState extends State<QuadraticFormulaScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Quadratic Formula Builder
  int _toolMode = 0; // 0..3
  int _roundingOption = 0; // 0 = 2 d.p., 1 = 1 d.p., 2 = 3 s.f.

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _varCtrl = TextEditingController();
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();

  QuadraticFormulaResult? _result;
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

  void _applyPreset(QuadraticFormulaPreset p) {
    setState(() {
      _toolMode = p.toolMode;
      _roundingOption = p.roundingOption;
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
            'Please enter a quadratic formula question or upload a photo.',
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
      You are a strict JSON extractor for SS2 Mathematics — The Quadratic Formula.
      Choose toolMode:
      - toolMode 0 (Standard form ax^2 + bx + c = 0):
        * varName = variable letter (e.g. "x")
        * p1 = a, p2 = b, p3 = c (signed numbers). Example: 3x^2 - 5x - 7 = 0 -> p1="3", p2="-5", p3="-7".
      - toolMode 1 (Equation needing rearrangement LHS = RHS, e.g. 3x^2 - 5x = 7):
        * varName = variable letter
        * p1 = LHS expression string (e.g. "3x^2 - 5x"), p2 = RHS expression string (e.g. "7").
      - toolMode 2 (Discriminant / Nature of roots question):
        * varName = variable letter, p1 = a, p2 = b, p3 = c.
      - toolMode 3 (Derive the quadratic formula from ax^2 + bx + c = 0).

      roundingOption: 0 = 2 decimal places (default), 1 = 1 decimal place, 2 = 3 significant figures.

      Return ONLY valid JSON:
      {"toolMode": 0, "roundingOption": 0, "varName": "x", "p1": "3", "p2": "-5", "p3": "-7"}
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
        _toolMode = ((jsonMap['toolMode'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _roundingOption =
            ((jsonMap['roundingOption'] as num?)?.toInt() ?? 0).clamp(0, 2);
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
    final res = QuadraticFormulaLogic.solve(
      toolMode: _toolMode,
      roundingOption: _roundingOption,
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

  String _buildLivePreviewLaTeX() {
    final String v = _varCtrl.text.trim().isEmpty
        ? 'x'
        : _varCtrl.text.trim().replaceAll(RegExp(r'[^a-zA-Z]'), '');
    final String sym = v.isEmpty ? 'x' : v[0];
    String s(TextEditingController c, {String fb = '\\square'}) =>
        c.text.trim().isEmpty
            ? fb
            : MathInputSanitizer.termToLaTeX(c.text.trim());

    switch (_toolMode) {
      case 0:
        return '(${s(_p1Ctrl, fb: "3")})$sym^2 + (${s(_p2Ctrl, fb: "-5")})$sym + (${s(_p3Ctrl, fb: "-7")}) = 0 \\longrightarrow $sym = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}';
      case 1:
        final l = _p1Ctrl.text.trim().isEmpty
            ? '3$sym^2 - 5$sym'
            : _p1Ctrl.text.trim();
        final r = _p2Ctrl.text.trim().isEmpty ? '7' : _p2Ctrl.text.trim();
        return '$l = $r \\longrightarrow a$sym^2 + b$sym + c = 0';
      case 2:
        return '\\Delta = (${s(_p2Ctrl, fb: "b")})^2 - 4(${s(_p1Ctrl, fb: "a")})(${s(_p3Ctrl, fb: "c")})';
      default:
        return 'ax^2 + bx + c = 0 \\implies x = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}';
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
    const presets = QuadraticFormulaLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS2 Example 9, Derivation & Exercise 3e Problems (1-Tap):",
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
                    Icons.calculate_rounded,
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
      (id: 0, title: 'ax² + bx + c = 0', sub: 'Standard Formula\n& Auto-Check'),
      (id: 1, title: 'Rearrange = 0', sub: 'LHS = RHS\nThen Formula'),
      (id: 2, title: 'Discriminant Δ', sub: 'b² − 4ac &\nNature of Roots'),
      (id: 3, title: 'Derivation Proof', sub: 'Prove Formula\n(Page 38)'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Quadratic Formula Tool:"),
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
                      _clearFields();
                    });
                  },
                  child: Container(
                    width: 134,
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
            label: 'Live Quadratic Formula Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Formula: x = (−b ± √(b² − 4ac)) / 2a. Always include the minus sign with negative coefficients!',
          ),
          const SizedBox(height: 12),

          if (_toolMode == 0 || _toolMode == 2) ...[
            Row(
              children: [
                Expanded(
                  child: slot(_p1Ctrl, 'Coeff. a (x²)', 'e.g. 3'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p2Ctrl, 'Coeff. b (x)', 'e.g. -5'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p3Ctrl, 'Constant c', 'e.g. -7'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            slot(
              _varCtrl,
              'Variable Letter (Optional, defaults to x)',
              'e.g. x, y, m',
            ),
          ] else if (_toolMode == 1) ...[
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    'Left-Hand Side (LHS)',
                    'e.g. 3x^2 - 5x',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    'Right-Hand Side (RHS)',
                    'e.g. 7 or -6',
                  ),
                ),
              ],
            ),
          ] else ...[
            const Text(
              'Tap the button below to view the complete 6-step textbook proof deriving the Quadratic Formula from ax² + bx + c = 0.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],

          if (_toolMode != 3) ...[
            const SizedBox(height: 12),
            const Text(
              'Decimal Rounding (for Irrational Roots):',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('2 d.p. (Textbook)', style: TextStyle(fontSize: 12)),
                  selected: _roundingOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _roundingOption = 0),
                ),
                ChoiceChip(
                  label: const Text('1 d.p.', style: TextStyle(fontSize: 12)),
                  selected: _roundingOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _roundingOption = 1),
                ),
                ChoiceChip(
                  label: const Text('3 s.f.', style: TextStyle(fontSize: 12)),
                  selected: _roundingOption == 2,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _roundingOption = 2),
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
                  "📐 Quadratic Formula Builder",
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
                    "Powered by Gemini 3.8 Flash! Snap a photo or type any quadratic equation to solve with the Quadratic Formula step-by-step.",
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
              labelText: "Quadratic Formula Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Find, correct to 2 decimal places, the roots of 3x^2 - 5x - 7 = 0.",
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
                "Extract & Solve with Quadratic Formula",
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
            icon: const Icon(Icons.calculate_rounded, color: Colors.white),
            label: Text(
              _toolMode == 3
                  ? "Show Complete Formula Derivation"
                  : (_toolMode == 2
                  ? "Analyze Discriminant & Solve Step-by-Step"
                  : "Solve with Quadratic Formula Step-by-Step"),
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

  Widget _buildGivenSummaryCard(QuadraticFormulaResult res) {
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
                  'Given Equation & Identified Coefficients:',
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

  Widget _buildPlaybackControlBar(QuadraticFormulaResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final QuadraticFormulaStep activeInfo =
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
                        ? '**Interactive Discriminant Dashboard & Parabola Plot Shown!** Tap **Step 1** or any step card below to spotlight each stage.'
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
      QuadraticFormulaCanvasData cd,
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
                  painter: _QuadraticFormulaBoardPainter(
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

    final QuadraticFormulaCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
    const double canvasHeight = 520.0;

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
                "1. Interactive Discriminant & Parabola Roots Board:",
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
          "2. Verified Discriminant & Quadratic Formula Answers:",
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
        ..._result!.steps.map((QuadraticFormulaStep st) {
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
          'The Quadratic Formula',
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

/// Interactive Discriminant Dashboard & Parabola Vertex/Roots CustomPainter!
class _QuadraticFormulaBoardPainter extends CustomPainter {
  final QuadraticFormulaCanvasData data;
  final int highlightStep;

  const _QuadraticFormulaBoardPainter({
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

  void _drawDerivationFlow(Canvas canvas, Size size) {
    _drawText(
      canvas,
      '6-Stage Proof: Completing the Square on ax² + bx + c = 0',
      Offset(size.width / 2, 18),
      fontSize: 11.6,
      color: Colors.deepPurple.shade900,
    );

    const List<String> stages = [
      '1. Divide by a:   x² + (b/a)x + c/a = 0',
      '2. Move c/a:   x² + (b/a)x = −c/a',
      '3. Add (b/2a)² to both sides',
      '4. Factorise:   (x + b/2a)² = (b² − 4ac) / 4a²',
      '5. Take ±√:   x + b/2a = ±√(b² − 4ac) / 2a',
      '6. Isolate x:   x = (−b ± √(b² − 4ac)) / 2a',
    ];

    const int cols = 2;
    const int rows = 3;
    final double padX = 22.0;
    final double padTop = 36.0;
    final double gapX = 16.0;
    final double gapY = 12.0;
    final double cardW = (size.width - 2 * padX - gapX) / cols;
    final double cardH = (size.height - padTop - 16 - gapY * (rows - 1)) / rows;

    for (int i = 0; i < stages.length; i++) {
      final int r = i ~/ cols;
      final int c = i % cols;
      final double x = padX + c * (cardW + gapX);
      final double y = padTop + r * (cardH + gapY);
      final Rect box = Rect.fromLTWH(x, y, cardW, cardH);

      final bool active = highlightStep == i + 1;
      final bool isFinal = i == stages.length - 1;

      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(8)),
        Paint()
          ..color = active
              ? Colors.amber.shade100
              : (isFinal ? Colors.green.shade50 : Colors.deepPurple.shade50),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(8)),
        Paint()
          ..color = active
              ? Colors.deepOrange
              : (isFinal ? Colors.green.shade800 : Colors.deepPurple.shade400)
          ..style = PaintingStyle.stroke
          ..strokeWidth = active ? 2.4 : 1.5,
      );

      _drawText(
        canvas,
        stages[i],
        box.center,
        fontSize: 10.6,
        color: isFinal ? Colors.green.shade900 : Colors.deepPurple.shade900,
      );
    }
  }

  void _drawParabolaPanel(Canvas canvas, Rect panel, bool rootHot) {
    _drawText(
      canvas,
      'Parabola Sketch & ${data.variableSymbol}-Intercepts',
      Offset(panel.center.dx, panel.top + 14),
      fontSize: 11.0,
      color: Colors.deepPurple.shade900,
    );

    final double a = data.coeffA == 0 ? 1.0 : data.coeffA;
    final double b = data.coeffB;
    final double c = data.coeffC;
    double evalY(double x) => a * x * x + b * x + c;

    double span;
    if (data.hasRealRoots && (data.root1Value - data.root2Value).abs() > 1e-4) {
      span = math.max(3.0, (data.root1Value - data.root2Value).abs() * 0.9);
    } else {
      span = 4.0;
    }

    final double xMin = data.vertexX - span;
    final double xMax = data.vertexX + span;

    double yMin = 0.0;
    double yMax = 0.0;
    for (int i = 0; i <= 40; i++) {
      final double x = xMin + (xMax - xMin) * (i / 40.0);
      final double y = evalY(x);
      yMin = math.min(yMin, y);
      yMax = math.max(yMax, y);
    }
    if ((yMax - yMin).abs() < 1e-4) {
      yMin -= 5.0;
      yMax += 5.0;
    }
    final double yPad = (yMax - yMin) * 0.2;
    yMin -= yPad;
    yMax += yPad;

    final Rect plot = Rect.fromLTRB(
      panel.left + 18,
      panel.top + 32,
      panel.right - 16,
      panel.bottom - 18,
    );

    double mapX(double x) =>
        plot.left + ((x - xMin) / (xMax - xMin)) * plot.width;
    double mapY(double y) =>
        plot.bottom - ((y - yMin) / (yMax - yMin)) * plot.height;

    final double yZero = mapY(0.0).clamp(plot.top, plot.bottom);
    canvas.drawLine(
      Offset(plot.left, yZero),
      Offset(plot.right, yZero),
      Paint()
        ..color = Colors.blueGrey.shade600
        ..strokeWidth = 1.6,
    );
    _drawText(
      canvas,
      data.variableSymbol,
      Offset(plot.right - 4, yZero - 10),
      fontSize: 10.5,
      color: Colors.blueGrey.shade800,
    );

    if (xMin <= 0 && xMax >= 0) {
      final double xZero = mapX(0.0);
      canvas.drawLine(
        Offset(xZero, plot.top),
        Offset(xZero, plot.bottom),
        Paint()
          ..color = Colors.blueGrey.shade300
          ..strokeWidth = 1.2,
      );
    }

    // Axis of symmetry x = -b / 2a
    final double vxPx = mapX(data.vertexX);
    for (double y = plot.top; y < plot.bottom; y += 8) {
      canvas.drawLine(
        Offset(vxPx, y),
        Offset(vxPx, math.min(y + 4, plot.bottom)),
        Paint()
          ..color = Colors.orange.shade300
          ..strokeWidth = 1.2,
      );
    }

    // Smooth parabola curve
    final Path curve = Path();
    for (int i = 0; i <= 80; i++) {
      final double x = xMin + (xMax - xMin) * (i / 80.0);
      final double px = mapX(x);
      final double py = mapY(evalY(x)).clamp(plot.top, plot.bottom);
      if (i == 0) {
        curve.moveTo(px, py);
      } else {
        curve.lineTo(px, py);
      }
    }
    canvas.drawPath(
      curve,
      Paint()
        ..color = Colors.deepPurple.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    // Vertex dot
    final Offset vPt = Offset(vxPx, mapY(data.vertexY).clamp(plot.top, plot.bottom));
    canvas.drawCircle(vPt, 4.5, Paint()..color = Colors.orange.shade800);
    _drawText(
      canvas,
      data.vertexLabelText,
      vPt + Offset(0, a > 0 ? 15 : -15),
      fontSize: 9.6,
      color: Colors.orange.shade900,
      pillBg: true,
    );

    // Root intercept dots (if real roots exist)
    if (data.hasRealRoots) {
      final Color rColor = rootHot ? Colors.deepOrange : Colors.green.shade800;
      final Offset p1 = Offset(mapX(data.root1Value), yZero);
      canvas.drawCircle(p1, 5.5, Paint()..color = rColor);
      _drawText(
        canvas,
        data.root1Label,
        p1 + const Offset(0, -16),
        fontSize: 10.0,
        color: rColor,
        pillBg: true,
      );

      if ((data.root1Value - data.root2Value).abs() > 1e-4) {
        final Offset p2 = Offset(mapX(data.root2Value), yZero);
        canvas.drawCircle(p2, 5.5, Paint()..color = rColor);
        _drawText(
          canvas,
          data.root2Label,
          p2 + const Offset(0, 16),
          fontSize: 10.0,
          color: rColor,
          pillBg: true,
        );
      }
    } else {
      _drawText(
        canvas,
        'No ${data.variableSymbol}-axis crossing (Δ < 0)',
        Offset(plot.center.dx, yZero + (a > 0 ? 16 : -16)),
        fontSize: 10.0,
        color: Colors.red.shade800,
        pillBg: true,
        pillColor: Colors.red.shade50,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 220 || size.height < 140) return;

    // Subtle Blueprint Grid
    final Paint gridP = Paint()
      ..color = Colors.blueGrey.shade50
      ..strokeWidth = 0.8;
    for (double x = 0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridP);
    }
    for (double y = 0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridP);
    }

    if (data.visualKind == QuadraticFormulaVisualKind.derivationBlueprintBoard) {
      _drawDerivationFlow(canvas, size);
      return;
    }

    final bool coeffHot = highlightStep != -1 &&
        data.coeffHighlightSteps.contains(highlightStep);
    final bool discHot = highlightStep != -1 &&
        data.discriminantHighlightSteps.contains(highlightStep);
    final bool rootHot = highlightStep != -1 &&
        data.rootEvalHighlightSteps.contains(highlightStep);

    final double splitX = size.width * 0.48;
    final Rect leftPanel = Rect.fromLTWH(8, 8, splitX - 14, size.height - 16);
    final Rect rightPanel =
    Rect.fromLTWH(splitX + 6, 8, size.width - splitX - 14, size.height - 16);

    canvas.drawLine(
      Offset(splitX, 16),
      Offset(splitX, size.height - 16),
      Paint()
        ..color = Colors.deepPurple.shade100
        ..strokeWidth = 1.4,
    );

    // Left Panel: Discriminant & Formula Breakdown Dashboard
    _drawText(
      canvas,
      'Discriminant & Formula Dashboard',
      Offset(leftPanel.center.dx, leftPanel.top + 14),
      fontSize: 11.0,
      color: Colors.deepPurple.shade900,
    );

    final double boxW = leftPanel.width - 24;
    final Rect b1 = Rect.fromCenter(
      center: Offset(leftPanel.center.dx, leftPanel.top + 60),
      width: boxW,
      height: 42,
    );
    final Rect b2 = Rect.fromCenter(
      center: Offset(leftPanel.center.dx, leftPanel.top + 116),
      width: boxW,
      height: 46,
    );
    final Rect b3 = Rect.fromCenter(
      center: Offset(leftPanel.center.dx, leftPanel.top + 174),
      width: boxW,
      height: 44,
    );

    // Box 1: Coefficients a, b, c
    canvas.drawRRect(
      RRect.fromRectAndRadius(b1, const Radius.circular(8)),
      Paint()..color = coeffHot ? Colors.amber.shade100 : Colors.deepPurple.shade50,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(b1, const Radius.circular(8)),
      Paint()
        ..color = coeffHot ? Colors.deepOrange : Colors.deepPurple.shade500
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    _drawText(canvas, data.coeffSummaryText, b1.center,
        fontSize: 11.2, color: Colors.deepPurple.shade900);

    // Box 2: Discriminant Δ = b² - 4ac
    canvas.drawRRect(
      RRect.fromRectAndRadius(b2, const Radius.circular(8)),
      Paint()..color = discHot ? Colors.orange.shade100 : Colors.amber.shade50,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(b2, const Radius.circular(8)),
      Paint()
        ..color = discHot ? Colors.deepOrange : Colors.orange.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    _drawText(canvas, data.discFormulaText, b2.center,
        fontSize: 11.2, color: Colors.orange.shade900);

    // Box 3: Nature of Roots Badge
    final Color natureBg = data.hasRealRoots
        ? (rootHot ? Colors.amber.shade100 : Colors.green.shade50)
        : Colors.red.shade50;
    final Color natureBorder = data.hasRealRoots
        ? (rootHot ? Colors.deepOrange : Colors.green.shade800)
        : Colors.red.shade700;
    canvas.drawRRect(
      RRect.fromRectAndRadius(b3, const Radius.circular(8)),
      Paint()..color = natureBg,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(b3, const Radius.circular(8)),
      Paint()
        ..color = natureBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    _drawText(canvas, data.natureBadgeText, b3.center,
        fontSize: 10.6, color: natureBorder);

    // Right Panel: Live Parabola Sketch
    _drawParabolaPanel(canvas, rightPanel, rootHot);
  }

  @override
  bool shouldRepaint(covariant _QuadraticFormulaBoardPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}