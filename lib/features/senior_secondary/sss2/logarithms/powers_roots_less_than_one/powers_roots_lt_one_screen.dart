import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'powers_roots_lt_one_logic.dart';
import 'powers_roots_lt_one_models.dart';

class PowersRootsLtOneScreen extends StatefulWidget {
  const PowersRootsLtOneScreen({super.key});

  @override
  State<PowersRootsLtOneScreen> createState() => _PowersRootsLtOneScreenState();
}

class _PowersRootsLtOneScreenState extends State<PowersRootsLtOneScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _prMode = 0; // 0..3
  int _variant = 0;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();
  final TextEditingController _p4Ctrl = TextEditingController();
  final TextEditingController _outerCtrl = TextEditingController();

  PowersRootsLtOneResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _p1Ctrl.dispose();
    _p2Ctrl.dispose();
    _p3Ctrl.dispose();
    _p4Ctrl.dispose();
    _outerCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _p4Ctrl.clear();
    _outerCtrl.clear();
  }

  void _applyPreset(PowersRootsPreset p) {
    setState(() {
      _prMode = p.prMode;
      _variant = p.variant;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
      _p4Ctrl.text = p.p4;
      _outerCtrl.text = p.outerExp;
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
            'Please enter a powers/roots bar-logarithm question or upload a photo.',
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
      const String apiKey = String.fromEnvironment(
        'GEMINI_API_KEY',
        defaultValue: 'AQ.Ab8RN6KkjCtOzLWqngmHJauciZcFBcOm0yrBvlw5O_-NEU_A9w',
      );
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: apiKey);

      final promptText = '''
      You are a strict JSON extractor for SS2 Mathematics — Powers and Roots of Numbers Less Than 1.
      Choose prMode:
      - prMode 0 (Bar-Notation Multiplication/Division Drill):
        * variant 0 = Multiply (p1 = bar log like "b2.7", p2 = integer multiplier like "4"),
        * variant 1 = Divide (p1 = bar log like "b4.7", p2 = integer divisor like "3").
      - prMode 1 (Power of a Number < 1): p1 = number (e.g. "0.085" or "5.375e-6"), p2 = integer power (e.g. "3").
      - prMode 2 (Root or Fractional Power of a Number < 1):
        * variant 0 = Root (p1 = number like "0.0007", p2 = root index like "4"),
        * variant 1 = Fractional power a^(p/r) (p1 = number like "0.07634", p2 = numerator p like "3", p3 = denominator r like "4").
      - prMode 3 (Compound Fractional Root / Power: outerRoot-th root of [(p1 * optional p2) / (p3 * optional p4)]):
        * variant 0 = Outer root (outerExp = root index e.g. "5" or "2"), variant 1 = Outer power (outerExp = power e.g. "2").

      Return ONLY valid JSON:
      {"prMode": 3, "variant": 0, "p1": "6.231", "p2": "", "p3": "242.7", "p4": "", "outerExp": "5"}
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

      setState(() {
        _prMode = ((jsonMap['prMode'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 1);
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _p4Ctrl.text = (jsonMap['p4'] ?? '').toString();
        _outerCtrl.text = (jsonMap['outerExp'] ?? '2').toString();
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Builder.',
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
    final res = PowersRootsLtOneLogic.solve(
      prMode: _prMode,
      variant: _variant,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      p4Raw: _p4Ctrl.text,
      outerExpRaw: _outerCtrl.text.trim().isEmpty ? '2' : _outerCtrl.text,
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
    String s(TextEditingController c, {String fb = '\\square'}) =>
        c.text.trim().isEmpty
            ? fb
            : MathInputSanitizer.termToLaTeX(c.text.trim());

    switch (_prMode) {
      case 0:
        return _variant == 0
            ? '${s(_p1Ctrl, fb: "\\bar{2}.7")} \\times ${s(_p2Ctrl, fb: "4")}'
            : '${s(_p1Ctrl, fb: "\\bar{4}.7")} \\div ${s(_p2Ctrl, fb: "3")} \\; (\\text{Split Characteristic})';
      case 1:
        return '(${s(_p1Ctrl, fb: "0.085")})^{${s(_p2Ctrl, fb: "3")}}';
      case 2:
        return _variant == 0
            ? '\\sqrt[${s(_p2Ctrl, fb: "4")}]{${s(_p1Ctrl, fb: "0.0007")}}'
            : '(${s(_p1Ctrl, fb: "0.07634")})^{${s(_p2Ctrl, fb: "3")}/${s(_p3Ctrl, fb: "4")}}';
      default:
        final String n2 = _p2Ctrl.text.trim().isEmpty
            ? ''
            : ' \\times ${s(_p2Ctrl)}';
        final String d2 = _p4Ctrl.text.trim().isEmpty
            ? ''
            : ' \\times ${s(_p4Ctrl)}';
        final String inner =
            '\\frac{${s(_p1Ctrl, fb: "6.231")}$n2}{${s(_p3Ctrl, fb: "242.7")}$d2}';
        return _variant == 0
            ? '\\sqrt[${s(_outerCtrl, fb: "5")}]{$inner}'
            : '\\left($inner\\right)^{${s(_outerCtrl, fb: "2")}}';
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
    const presets = PowersRootsLtOneLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS2 & WAEC Powers/Roots (< 1) Examples (1-Tap):",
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
                    Icons.functions_rounded,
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
      (id: 0, title: 'Bar × / ÷ Drill', sub: 'Carry & Char\nSplitting Studio'),
      (id: 1, title: 'Powers (< 1)', sub: 'aᵏ & Scientific\nNotation Powers'),
      (id: 2, title: 'Roots (< 1)', sub: 'ⁿ√a & Fractional\na^(p/r) Roots'),
      (id: 3, title: 'WAEC Compound', sub: 'ⁿ√[(a×b)÷(c×d)]\nFull Solver'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Powers & Roots (< 1) Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _prMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _prMode = m.id;
                      _variant = 0;
                      _clearFields();
                    });
                  },
                  child: Container(
                    width: 124,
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
                            fontSize: 12.8,
                            fontWeight: FontWeight.bold,
                            color: sel ? Colors.amberAccent : Colors.deepPurple,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          m.sub,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.6,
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
            label: 'Live Powers & Roots (< 1) Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'When dividing a bar logarithm by r, split the negative characteristic into the closest multiple of r below it!',
          ),
          const SizedBox(height: 12),

          if (_prMode == 0) ...[
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Multiply (n̄.xxxx × k)'),
                (id: 1, l: 'Divide (n̄.xxxx ÷ r)'),
              ].map((o) {
                final bool sel = _variant == o.id;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
                    style: TextStyle(
                      fontSize: 11.4,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.teal.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _variant = o.id;
                    _clearFields();
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: slot(
                    _p1Ctrl,
                    'Bar Logarithm (e.g. b4.7)',
                    _variant == 0 ? 'e.g. b2.7' : 'e.g. b4.7',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _variant == 0 ? 'Multiplier k' : 'Divisor r',
                    _variant == 0 ? 'e.g. 4' : 'e.g. 3',
                    kb: TextInputType.number,
                  ),
                ),
              ],
            ),
          ] else if (_prMode == 1) ...[
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: slot(
                    _p1Ctrl,
                    'Number (e.g. 0.085 or 5.375e-6)',
                    'e.g. 0.085',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    'Power k',
                    'e.g. 3',
                    kb: TextInputType.number,
                  ),
                ),
              ],
            ),
          ] else if (_prMode == 2) ...[
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Root (ⁿ√a)'),
                (id: 1, l: 'Fractional Power (a^(p/r))'),
              ].map((o) {
                final bool sel = _variant == o.id;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
                    style: TextStyle(
                      fontSize: 11.4,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.teal.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _variant = o.id;
                    _clearFields();
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: slot(_p1Ctrl, 'Number a', 'e.g. 0.0007'),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _variant == 0 ? 'Root Index n' : 'Power p',
                    _variant == 0 ? 'e.g. 4' : 'e.g. 3',
                    kb: TextInputType.number,
                  ),
                ),
                if (_variant == 1) ...[
                  const SizedBox(width: 6),
                  Expanded(
                    child: slot(
                      _p3Ctrl,
                      'Root r',
                      'e.g. 4',
                      kb: TextInputType.number,
                    ),
                  ),
                ],
              ],
            ),
          ] else ...[
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Outer Root ⁿ√(…)'),
                (id: 1, l: 'Outer Power (…)ᵖ'),
              ].map((o) {
                final bool sel = _variant == o.id;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
                    style: TextStyle(
                      fontSize: 11.4,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.teal.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _variant = o.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'Numerator 1', 'e.g. 6.231')),
                const SizedBox(width: 8),
                Expanded(child: slot(_p2Ctrl, 'Numerator 2 (opt)', 'leave blank')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: slot(_p3Ctrl, 'Denominator 1', 'e.g. 242.7')),
                const SizedBox(width: 8),
                Expanded(child: slot(_p4Ctrl, 'Denominator 2 (opt)', 'leave blank')),
              ],
            ),
            const SizedBox(height: 8),
            slot(
              _outerCtrl,
              _variant == 0
                  ? 'Outer Root Index n (e.g. 2 for √, 5 for ⁵√)'
                  : 'Outer Power Exponent p',
              'e.g. 5',
              kb: TextInputType.number,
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
                  "📊 Powers & Roots Builder",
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
                    "Snap a photo or type any SS2/WAEC power or root of a number less than 1 (e.g. ⁵√(6.231 ÷ 242.7) or ⁴√0.0007)!",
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
              labelText: "Powers & Roots (< 1) Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Use logarithm tables to evaluate ⁵√(6.231 ÷ 242.7) to 3 significant figures.",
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
                "Extract & Evaluate Step-by-Step",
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
            icon: const Icon(Icons.table_chart_rounded, color: Colors.white),
            label: const Text(
              "Evaluate Power / Root Step-by-Step",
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
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// Authentic WAEC Two-Column `Number | Bar Log` Native Flutter Table!
  Widget _buildNumberLogTableCard(PowersRootsLtOneResult res) {
    if (res.numberLogRows.isEmpty) return const SizedBox.shrink();

    Widget hdr(String text) => Container(
      height: 42,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12.2,
          color: Colors.indigo.shade900,
        ),
      ),
    );

    Widget texCell(String tex, {Color color = Colors.black87}) => Container(
      height: 42,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Math.tex(
          tex,
          textStyle: TextStyle(
            fontSize: 13.0,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );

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
              Icon(Icons.table_chart_rounded,
                  color: Colors.indigo.shade800, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'WAEC Two-Column Number | Bar-Log Workings Table:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Colors.indigo.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Table(
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                border: TableBorder.all(color: Colors.indigo.shade100),
                columnWidths: const {
                  0: FixedColumnWidth(134),
                  1: FixedColumnWidth(122),
                  2: FixedColumnWidth(104),
                  3: FixedColumnWidth(116),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: Colors.indigo.shade100),
                    children: [
                      hdr('Expression'),
                      hdr('Standard Form'),
                      hdr('Operation'),
                      hdr('Bar Log Column'),
                    ],
                  ),
                  for (final r in res.numberLogRows)
                    TableRow(
                      decoration: BoxDecoration(
                        color: r.isSummaryRow
                            ? (r.isDenominator
                            ? Colors.amber.shade100
                            : Colors.green.shade100)
                            : (r.isDenominator
                            ? Colors.red.shade50
                            : Colors.white),
                      ),
                      children: [
                        texCell(r.numberLaTeX,
                            color: Colors.deepPurple.shade900),
                        r.standardFormLaTeX.isEmpty
                            ? const Center(child: Text('—'))
                            : texCell(r.standardFormLaTeX,
                            color: Colors.teal.shade900),
                        Center(
                          child: Text(
                            r.operationNote,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12.0,
                              color: r.isDenominator
                                  ? Colors.red.shade900
                                  : Colors.deepPurple.shade800,
                            ),
                          ),
                        ),
                        texCell(
                          r.logLaTeX,
                          color: r.isSummaryRow
                              ? Colors.green.shade900
                              : Colors.black87,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControlBar(PowersRootsLtOneResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final PowersRootsLtOneStep activeInfo =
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
                        ? '**Interactive Characteristic-Splitting Board Shown!** Tap **Step 1** or any step card below to spotlight each step.'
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
      PowersRootsCanvasData cd,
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
                  painter: _PowersRootsSplitPainter(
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

    final PowersRootsCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
    const double canvasHeight = 490.0;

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
          const SizedBox(height: 16),
        ],
        if (_result!.numberLogRows.isNotEmpty) ...[
          _buildNumberLogTableCard(_result!),
          const SizedBox(height: 20),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Characteristic-Splitting & Antilog Board:",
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
          "2. Verified Power & Root Answers:",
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
        ..._result!.steps.map((PowersRootsLtOneStep st) {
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
                            : '📊 ${st.ruleUsed}',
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
          'Powers & Roots (< 1)',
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

/// Interactive Characteristic-Splitting & Antilog Board CustomPainter!
class _PowersRootsSplitPainter extends CustomPainter {
  final PowersRootsCanvasData data;
  final int highlightStep;

  const _PowersRootsSplitPainter({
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
        width: tp.width + 12,
        height: tp.height + 6,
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

  void _drawMulDivCard(
      Canvas canvas,
      Rect bounds,
      BarMulDivBreakdown br, {
        required bool s1Hot,
        required bool s2Hot,
      }) {
    _drawText(
      canvas,
      br.isDivision
          ? 'Bar-Log Division With Characteristic Splitting (÷ ${br.factor})'
          : 'Bar-Log Multiplication With Mantissa Carry (× ${br.factor})',
      Offset(bounds.center.dx, bounds.top + 14),
      fontSize: 10.8,
      color: Colors.deepPurple.shade900,
    );

    final double cx = bounds.center.dx;
    final double y1 = bounds.top + 46.0;
    final double y2 = bounds.top + 88.0;

    if (br.isDivision) {
      _drawText(
        canvas,
        br.neededCharSplit
            ? 'Split Step:  ${br.inputLog.toPlain()} ÷ ${br.factor}  =  ${br.splitExpressionPlain}'
            : 'Direct Division:  ${br.inputLog.toPlain()} ÷ ${br.factor}',
        Offset(cx, y1),
        fontSize: 11.4,
        color: s1Hot ? Colors.deepOrange.shade900 : Colors.teal.shade900,
        pillBg: true,
        pillColor: s1Hot ? Colors.amber.shade100 : Colors.teal.shade50,
      );
      _drawText(
        canvas,
        'Resulting Bar Logarithm  =  ${br.resultLog.toPlain()}',
        Offset(cx, y2),
        fontSize: 12.2,
        color: s2Hot ? Colors.deepOrange.shade900 : Colors.green.shade900,
        pillBg: true,
        pillColor: s2Hot ? Colors.amber.shade100 : Colors.green.shade100,
      );
    } else {
      _drawText(
        canvas,
        'Mantissa: ${br.mantissaProductPlain}',
        Offset(cx, y1),
        fontSize: 10.8,
        color: s1Hot ? Colors.deepOrange.shade900 : Colors.teal.shade900,
        pillBg: true,
        pillColor: s1Hot ? Colors.amber.shade100 : Colors.teal.shade50,
      );
      _drawText(
        canvas,
        'Characteristic: ${br.charProductPlain}   →   ${br.resultLog.toPlain()}',
        Offset(cx, y2),
        fontSize: 11.4,
        color: s2Hot ? Colors.deepOrange.shade900 : Colors.green.shade900,
        pillBg: true,
        pillColor: s2Hot ? Colors.amber.shade100 : Colors.green.shade100,
      );
    }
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

    if (data.visualKind == PowersRootsVisualKind.barMulDivSplitBoard &&
        data.mulDivBreakdown != null) {
      _drawMulDivCard(
        canvas,
        Rect.fromLTWH(12, 12, size.width - 24, size.height - 24),
        data.mulDivBreakdown!,
        s1Hot: s1Hot,
        s2Hot: s2Hot,
      );
      return;
    }

    // Modes 1, 2 & 3: Top = Bar Log Split/Multiply | Bottom = Antilog & Standard Form Output
    final double midY = size.height * 0.56;
    if (data.mulDivBreakdown != null) {
      _drawMulDivCard(
        canvas,
        Rect.fromLTWH(10, 4, size.width - 20, midY - 6),
        data.mulDivBreakdown!,
        s1Hot: s1Hot,
        s2Hot: s2Hot,
      );
    }

    canvas.drawLine(
      Offset(24, midY),
      Offset(size.width - 24, midY),
      Paint()
        ..color = Colors.deepPurple.shade100
        ..strokeWidth = 1.4,
    );

    if (data.antilogTrace != null) {
      final t = data.antilogTrace!;
      _drawText(
        canvas,
        '4-Figure Antilog(.${t.fourSigDigits}) = ${t.combinedFourDigits}   →   Standard Form: ${t.standardFormPlain}   →   3 s.f.: ${data.rounded3SfPlain}',
        Offset(size.width / 2, midY + (size.height - midY) * 0.50),
        fontSize: 10.8,
        color: s3Hot ? Colors.deepOrange.shade900 : Colors.green.shade900,
        pillBg: true,
        pillColor: s3Hot ? Colors.amber.shade100 : Colors.green.shade50,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PowersRootsSplitPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}