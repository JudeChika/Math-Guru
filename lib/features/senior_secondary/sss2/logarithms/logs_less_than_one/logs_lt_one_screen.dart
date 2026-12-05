import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'logs_lt_one_logic.dart';
import 'logs_lt_one_models.dart';

class LogsLtOneScreen extends StatefulWidget {
  const LogsLtOneScreen({super.key});

  @override
  State<LogsLtOneScreen> createState() => _LogsLtOneScreenState();
}

class _LogsLtOneScreenState extends State<LogsLtOneScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _ltMode = 0; // 0..3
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

  LogsLtOneResult? _result;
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
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _p4Ctrl.clear();
  }

  void _applyPreset(LogsLtOnePreset p) {
    setState(() {
      _ltMode = p.ltMode;
      _variant = p.variant;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
      _p4Ctrl.text = p.p4;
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
            'Please enter a bar-notation logarithm question or upload a photo.',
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
      You are a strict JSON extractor for SS2 Mathematics — Logarithms of Numbers Less Than 1 (Bar Notation, Multiplication & Division).
      Choose ltMode:
      - ltMode 0 (Single Bar Log or Antilog):
        * variant 0 (Find log10 of N < 1): p1 = decimal like "0.005812".
        * variant 1 (Find Antilog of bar n.mmmm): p1 = positive bar characteristic integer (e.g. "2" for bar 2), p2 = 4-digit positive mantissa (e.g. "5682").
      - ltMode 1 (Bar-Notation Addition/Subtraction Drill):
        * variant 0 = Add 2 logs (p1, p2), variant 1 = Subtract 2 logs (p1 - p2), variant 2 = Add 3 logs (p1, p2, p3).
        * Format bar logs as "b3.7" for bar 3.7, and positive logs as "1.7627".
      - ltMode 2 (Multiplication / Division with numbers < 1):
        * variant 0 = Product p1 * p2 (* optional p3), variant 1 = Quotient p1 / p2.
      - ltMode 3 (Combined Fraction (p1 * optional p2) / (p3 * optional p4)):
        * e.g. (4.762 * 0.007853) / 0.0129 -> p1="4.762", p2="0.007853", p3="0.0129", p4="".

      Return ONLY valid JSON:
      {"ltMode": 3, "variant": 0, "p1": "4.762", "p2": "0.007853", "p3": "0.0129", "p4": ""}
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
        _ltMode = ((jsonMap['ltMode'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _p4Ctrl.text = (jsonMap['p4'] ?? '').toString();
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
    final res = LogsLtOneLogic.solve(
      ltMode: _ltMode,
      variant: _variant,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      p4Raw: _p4Ctrl.text,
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

  String _previewBarTerm(TextEditingController c, String fb) {
    final String raw = c.text.trim();
    if (raw.isEmpty) return fb;
    try {
      return LogsLtOneLogic.parseBarLogInput(raw, '').toLaTeX();
    } catch (_) {
      return MathInputSanitizer.termToLaTeX(raw);
    }
  }

  String _buildLivePreviewLaTeX() {
    String s(TextEditingController c, {String fb = '\\square'}) =>
        c.text.trim().isEmpty
            ? fb
            : MathInputSanitizer.termToLaTeX(c.text.trim());

    switch (_ltMode) {
      case 0:
        if (_variant == 0) {
          return '\\log_{10}(${s(_p1Ctrl, fb: "0.005812")}) = \\bar{n}.\\text{mantissa}';
        }
        return '\\text{Antilog}\\left(\\bar{${s(_p1Ctrl, fb: "2")}}.${s(_p2Ctrl, fb: "5682")}\\right)';
      case 1:
        final String t1 = _previewBarTerm(_p1Ctrl, '\\bar{3}.7');
        final String t2 = _previewBarTerm(_p2Ctrl, '\\bar{5}.8');
        if (_variant == 1) return '$t1 - $t2';
        if (_variant == 2) {
          final String t3 = _previewBarTerm(_p3Ctrl, '\\bar{1}.7782');
          return '$t1 + $t2 + $t3';
        }
        return '$t1 + $t2';
      case 2:
        if (_variant == 1) {
          return '${s(_p1Ctrl, fb: "0.7685")} \\div ${s(_p2Ctrl, fb: "341.5")}';
        }
        final String t3 = _p3Ctrl.text.trim().isEmpty
            ? ''
            : ' \\times ${s(_p3Ctrl)}';
        return '${s(_p1Ctrl, fb: "0.0842")} \\times ${s(_p2Ctrl, fb: "0.619")}$t3';
      default:
        final String n2 = _p2Ctrl.text.trim().isEmpty
            ? ''
            : ' \\times ${s(_p2Ctrl)}';
        final String d2 = _p4Ctrl.text.trim().isEmpty
            ? ''
            : ' \\times ${s(_p4Ctrl)}';
        return '\\frac{${s(_p1Ctrl, fb: "4.762")}$n2}{${s(_p3Ctrl, fb: "0.0129")}$d2}';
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
    const presets = LogsLtOneLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS2 & WAEC Bar-Notation Examples (1-Tap):",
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
      (id: 0, title: 'Bar Log/Anti', sub: 'Decimal < 1 ↔\nBar Notation n̄.m'),
      (id: 1, title: 'Bar + / − Drill', sub: 'Carries (+1) &\nBorrows (−1)'),
      (id: 2, title: 'Mul & Div < 1', sub: 'Number | Log\nWith Bar Chars'),
      (id: 3, title: 'Bar Fractions', sub: '(a × b) ÷ (c × d)\nWAEC Solver'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Bar-Logarithm Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _ltMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _ltMode = m.id;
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
            label: 'Live Bar-Notation Logarithm Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote: _ltMode == 1
                ? 'Type "b3.7" or "bar3.7" for 3̄.7 (and normal "1.76" for positive logs)!'
                : 'In bar notation, ONLY the characteristic is negative — the 4-figure mantissa is ALWAYS positive.',
          ),
          const SizedBox(height: 12),

          if (_ltMode == 0) ...[
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Find log₁₀(N) for N < 1'),
                (id: 1, l: 'Find Antilog(n̄.xxxx)'),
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
            if (_variant == 0)
              slot(
                _p1Ctrl,
                'Decimal Number (0 < N < 1)',
                'e.g. 0.005812 or 0.031',
                kb: const TextInputType.numberWithOptions(decimal: true),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      'Bar Char n (for n̄)',
                      'e.g. 2',
                      kb: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: slot(
                      _p2Ctrl,
                      'Positive Mantissa (.xxxx)',
                      'e.g. 5682',
                      kb: TextInputType.number,
                    ),
                  ),
                ],
              ),
          ] else if (_ltMode == 1) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Add 2 Logs (L₁ + L₂)'),
                (id: 1, l: 'Subtract 2 Logs (L₁ − L₂)'),
                (id: 2, l: 'Add 3 Logs (L₁ + L₂ + L₃)'),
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
                Expanded(child: slot(_p1Ctrl, 'Log 1 (e.g. b3.7)', 'b3.7')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p2Ctrl, 'Log 2 (e.g. b5.8)', 'b5.8')),
                if (_variant == 2) ...[
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Log 3', 'b1.7782')),
                ],
              ],
            ),
          ] else if (_ltMode == 2) ...[
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Product (a × b [× c])'),
                (id: 1, l: 'Quotient (a ÷ b)'),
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
                  child: slot(
                    _p1Ctrl,
                    _variant == 1 ? 'Numerator a' : 'Number 1',
                    _variant == 1 ? 'e.g. 0.7685' : 'e.g. 0.0842',
                    kb: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _variant == 1 ? 'Denominator b' : 'Number 2',
                    _variant == 1 ? 'e.g. 341.5' : 'e.g. 0.619',
                    kb: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                if (_variant == 0) ...[
                  const SizedBox(width: 6),
                  Expanded(
                    child: slot(
                      _p3Ctrl,
                      'Number 3 (opt)',
                      'e.g. 0.6',
                      kb: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                ],
              ],
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    'Numerator 1',
                    'e.g. 4.762',
                    kb: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    'Numerator 2 (opt)',
                    'e.g. 0.007853',
                    kb: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p3Ctrl,
                    'Denominator 1',
                    'e.g. 0.0129',
                    kb: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p4Ctrl,
                    'Denominator 2 (opt)',
                    'e.g. 15.2',
                    kb: const TextInputType.numberWithOptions(decimal: true),
                  ),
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
                  "📊 Bar-Log Builder",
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
                    "Snap a photo or type any SS2/WAEC bar-notation logarithm question (e.g. 5̄.3 − 2̄.7 or (4.762 × 0.007853) ÷ 0.0129)!",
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
              labelText: "Bar-Notation Logarithm Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Evaluate (4.762 × 0.007853) ÷ 0.0129 using 4-figure log tables.",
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
                "Extract & Evaluate in Bar Notation",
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
              "Solve Using Bar-Notation Log Tables",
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
  Widget _buildBarNumberLogTableCard(LogsLtOneResult res) {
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
                  0: FixedColumnWidth(116),
                  1: FixedColumnWidth(124),
                  2: FixedColumnWidth(96),
                  3: FixedColumnWidth(116),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: Colors.indigo.shade100),
                    children: [
                      hdr('Number'),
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

  Widget _buildPlaybackControlBar(LogsLtOneResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final LogsLtOneStep activeInfo =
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
                        ? '**Interactive Bar-Notation Board Shown!** Tap **Step 1** or any step card below to spotlight each step.'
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
      LogsLtOneCanvasData cd,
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
                  painter: _LogsLtOneBoardPainter(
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

    final LogsLtOneCanvasData cd = _result!.canvasData;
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
          _buildBarNumberLogTableCard(_result!),
          const SizedBox(height: 20),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Bar-Notation & Lookup Board:",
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
          "2. Verified Bar-Notation & Rounded Answers:",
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
        ..._result!.steps.map((LogsLtOneStep st) {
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
          'Logarithms (< 1)',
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

/// Interactive Bar-Notation Split-Anatomy (Directed Characteristic vs. Positive
/// Mantissa) & 4-Figure Crosshair CustomPainter!
class _LogsLtOneBoardPainter extends CustomPainter {
  final LogsLtOneCanvasData data;
  final int highlightStep;

  const _LogsLtOneBoardPainter({
    required this.data,
    required this.highlightStep,
  });

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.2,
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

  void _drawLookupCrosshair(
      Canvas canvas,
      Rect bounds,
      BarFourFigureLookup t, {
        required bool s1Hot,
        required bool s2Hot,
        required bool s3Hot,
      }) {
    _drawText(
      canvas,
      t.isAntilog
          ? '4-Figure Antilog Crosshair (Positive Mantissa .${t.fourSigDigits})'
          : '4-Figure Log Crosshair (Significant Digits ${t.fourSigDigits})',
      Offset(bounds.center.dx, bounds.top + 14),
      fontSize: 10.8,
      color: Colors.deepPurple.shade900,
    );

    final double cx = bounds.center.dx;
    final double tableTop = bounds.top + 34.0;
    const double cellW = 116.0;
    const double cellH = 34.0;

    final List<String> headers = [
      'Row (${t.rowKey})',
      'Col (${t.colDigit})',
      'Main Entry',
      'Diff (+${t.diffDigit})',
    ];
    final List<String> vals = [
      t.rowKey,
      t.colDigit,
      t.mainEntry,
      '+${t.meanDiffAdd}',
    ];

    final double startX = cx - (headers.length * cellW) / 2;
    for (int i = 0; i < headers.length; i++) {
      final Rect hRect =
      Rect.fromLTWH(startX + i * cellW, tableTop, cellW, cellH);
      final Rect vRect =
      Rect.fromLTWH(startX + i * cellW, tableTop + cellH, cellW, cellH);

      canvas.drawRect(hRect, Paint()..color = Colors.indigo.shade100);
      canvas.drawRect(
        hRect,
        Paint()
          ..color = Colors.indigo.shade300
          ..style = PaintingStyle.stroke,
      );

      final bool hot = s2Hot && (i == 2 || i == 3);
      canvas.drawRect(
        vRect,
        Paint()..color = hot ? Colors.amber.shade100 : Colors.white,
      );
      canvas.drawRect(
        vRect,
        Paint()
          ..color = hot ? Colors.deepOrange : Colors.indigo.shade300
          ..style = PaintingStyle.stroke
          ..strokeWidth = hot ? 2.0 : 1.0,
      );

      _drawText(canvas, headers[i], hRect.center,
          fontSize: 9.8, color: Colors.indigo.shade900);
      _drawText(
        canvas,
        vals[i],
        vRect.center,
        fontSize: 12.2,
        color: i == 3
            ? Colors.red.shade800
            : (i == 2 ? Colors.teal.shade900 : Colors.black87),
      );
    }

    final double botY = tableTop + cellH * 2 + 28.0;
    final String cLabel = t.characteristic < 0
        ? '${t.characteristic.abs()}\u0304 (${t.characteristic})'
        : '${t.characteristic}';
    final String summary = t.isAntilog
        ? 'Antilog(0.${t.fourSigDigits}) = ${t.combinedFourDigits}   →   × 10^(${t.characteristic}) = ${t.finalResultPlain}'
        : 'Bar Char $cLabel   +   Positive Mantissa (+0.${t.combinedFourDigits})   =   ${t.finalResultPlain}';
    _drawText(
      canvas,
      summary,
      Offset(cx, botY),
      fontSize: 10.6,
      color: (s1Hot || s3Hot)
          ? Colors.deepOrange.shade900
          : Colors.green.shade900,
      pillBg: true,
      pillColor: s3Hot ? Colors.amber.shade100 : Colors.green.shade50,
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

    // MODE 1: Split Characteristic vs. Positive Mantissa Carry/Borrow Board!
    if (data.visualKind == LogsLtOneVisualKind.barArithmeticBoard &&
        data.arithmeticBreakdown != null) {
      final br = data.arithmeticBreakdown!;
      final double midX = size.width * 0.48;

      _drawText(
        canvas,
        'Split Bar-Notation Columns: Directed Characteristic  |  Always-Positive Mantissa',
        Offset(size.width / 2, 16),
        fontSize: 10.8,
        color: Colors.deepPurple.shade900,
      );

      // Left Panel: Directed Characteristic Column
      final Rect leftR =
      Rect.fromLTWH(20, 34, midX - 30, size.height - 84);
      canvas.drawRRect(
        RRect.fromRectAndRadius(leftR, const Radius.circular(10)),
        Paint()..color = s3Hot ? Colors.amber.shade50 : Colors.red.shade50,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(leftR, const Radius.circular(10)),
        Paint()
          ..color = s3Hot ? Colors.deepOrange : Colors.red.shade400
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      _drawText(
        canvas,
        'Characteristic Column (Directed)',
        Offset(leftR.center.dx, leftR.top + 16),
        fontSize: 10.4,
        color: Colors.red.shade900,
      );
      _drawText(
        canvas,
        br.charWorkPlain,
        Offset(leftR.center.dx, leftR.center.dy + 6),
        fontSize: 11.4,
        color: Colors.black87,
        pillBg: true,
      );

      // Right Panel: Positive Mantissa Column
      final Rect rightR = Rect.fromLTWH(
          midX + 10, 34, size.width - midX - 30, size.height - 84);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rightR, const Radius.circular(10)),
        Paint()..color = s2Hot ? Colors.amber.shade50 : Colors.green.shade50,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rightR, const Radius.circular(10)),
        Paint()
          ..color = s2Hot ? Colors.deepOrange : Colors.green.shade600
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      _drawText(
        canvas,
        'Mantissa Column (Always Positive)',
        Offset(rightR.center.dx, rightR.top + 16),
        fontSize: 10.4,
        color: Colors.green.shade900,
      );
      _drawText(
        canvas,
        br.mantWorkPlain,
        Offset(rightR.center.dx, rightR.center.dy + 6),
        fontSize: 10.4,
        color: Colors.black87,
        pillBg: true,
      );

      // Center Carry/Borrow Bridge Badge
      if (br.carryOrBorrow != 0) {
        final String bridgeTxt = br.carryOrBorrow > 0
            ? '← Carry +${br.carryOrBorrow}'
            : 'Borrow −1 | +1.0 →';
        _drawText(
          canvas,
          bridgeTxt,
          Offset(midX, leftR.center.dy - 24),
          fontSize: 10.0,
          color: Colors.deepOrange.shade900,
          pillBg: true,
          pillColor: Colors.amber.shade200,
        );
      }

      // Bottom Combined Result Banner
      _drawText(
        canvas,
        'Combined Bar-Notation Result = ${br.result.toPlain()}',
        Offset(size.width / 2, size.height - 22),
        fontSize: 12.2,
        color: Colors.green.shade900,
        pillBg: true,
        pillColor: Colors.green.shade100,
      );
      return;
    }

    // MODE 0: Single Lookup Crosshair
    if (data.visualKind == LogsLtOneVisualKind.barLookupBoard &&
        data.primaryLookup != null) {
      _drawLookupCrosshair(
        canvas,
        Rect.fromLTWH(10, 8, size.width - 20, size.height - 16),
        data.primaryLookup!,
        s1Hot: s1Hot,
        s2Hot: s2Hot,
        s3Hot: s3Hot,
      );
      return;
    }

    // MODES 2 & 3: Antilog Lookup Crosshair + 1 s.f. Rough Sanity Check
    if (data.primaryLookup != null) {
      final double midY = size.height * 0.64;
      _drawLookupCrosshair(
        canvas,
        Rect.fromLTWH(10, 4, size.width - 20, midY - 6),
        data.primaryLookup!,
        s1Hot: s1Hot,
        s2Hot: s2Hot,
        s3Hot: s3Hot,
      );

      canvas.drawLine(
        Offset(24, midY),
        Offset(size.width - 24, midY),
        Paint()
          ..color = Colors.deepPurple.shade100
          ..strokeWidth = 1.4,
      );

      final String sanityLine = data.roughEstimatePlain.isNotEmpty
          ? 'Rough Check (1 s.f.): ${data.roughEstimatePlain}   |   4-Fig Antilog = ${data.tableResultPlain}   →   3 s.f. = ${data.rounded3SfPlain}'
          : '4-Fig Antilog = ${data.tableResultPlain}   →   Rounded (3 s.f.) = ${data.rounded3SfPlain}';
      _drawText(
        canvas,
        sanityLine,
        Offset(size.width / 2, midY + (size.height - midY) * 0.50),
        fontSize: 11.0,
        color: Colors.green.shade900,
        pillBg: true,
        pillColor: Colors.green.shade50,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LogsLtOneBoardPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}