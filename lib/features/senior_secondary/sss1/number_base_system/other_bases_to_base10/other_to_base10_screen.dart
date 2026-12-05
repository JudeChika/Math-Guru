import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'other_to_base10_logic.dart';
import 'other_to_base10_models.dart';

class OtherToBase10Screen extends StatefulWidget {
  const OtherToBase10Screen({super.key});

  @override
  State<OtherToBase10Screen> createState() => _OtherToBase10ScreenState();
}

class _OtherToBase10ScreenState extends State<OtherToBase10Screen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _convMode = 0; // 0: To Base 10, 1: Base-to-Base Bridge, 2: Find Unknown Base x
  int _methodChoice = 2; // Mode 0: 0=Expansion, 1=Horner's, 2=Both
  int _sourceBase = 2;
  int _targetBase = 5; // Mode 1 target base OR Mode 2 RHS base
  bool _useBase12TE = false;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _numberCtrl = TextEditingController();
  final TextEditingController _rhsCtrl = TextEditingController();

  OtherToBase10Result? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _numberCtrl.dispose();
    _rhsCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _numberCtrl.clear();
    _rhsCtrl.clear();
  }

  void _applyPreset(OtherToBase10Preset p) {
    setState(() {
      _convMode = p.convMode;
      _methodChoice = p.methodChoice;
      _numberCtrl.text = p.numberInput;
      _sourceBase = p.sourceBase;
      _targetBase = p.targetBase;
      _rhsCtrl.text = p.rhsInput;
      _useBase12TE = p.useBase12TE;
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
            'Please enter a number base question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Number Base Systems — Other Bases to Base 10, Base-to-Base Bridge, and Find Unknown Base x.
      Choose convMode:
      - convMode 0 (Convert from Other Base to Base 10):
        * numberInput = numeral string (e.g. "11011", "234", "1AB"), sourceBase = integer in [2,3,4,5,6,7,8,9,11,12,16],
          methodChoice = 0 for expansion, 1 for repeated multiplication/Horner, 2 for both (default 2).
      - convMode 1 (Convert from Base b1 to Base b2, neither is 10):
        * numberInput = numeral string, sourceBase = b1, targetBase = b2.
      - convMode 2 (Find unknown base x, e.g. "23_x = 17_10" or "124_x = 232_5" or "34_x = 10011_2"):
        * numberInput = LHS numeral in unknown base x (e.g. "124"), rhsInput = RHS numeral (e.g. "232"), targetBase = RHS base (e.g. 5 or 10).
      - useBase12TE: true only if base 12 uses T/E notation.

      Return ONLY valid JSON:
      {"convMode": 2, "methodChoice": 2, "numberInput": "124", "sourceBase": 2, "targetBase": 5, "rhsInput": "232", "useBase12TE": false}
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

      final int mode = ((jsonMap['convMode'] as num?)?.toInt() ?? 0).clamp(0, 2);
      final int srcB = (jsonMap['sourceBase'] as num?)?.toInt() ?? 2;
      final int dstB =
          (jsonMap['targetBase'] as num?)?.toInt() ?? (mode == 2 ? 10 : 5);

      setState(() {
        _convMode = mode;
        _methodChoice =
            ((jsonMap['methodChoice'] as num?)?.toInt() ?? 2).clamp(0, 2);
        _numberCtrl.text = (jsonMap['numberInput'] ?? '').toString();
        _rhsCtrl.text = (jsonMap['rhsInput'] ?? '').toString();
        _sourceBase = OtherToBase10Logic.supportedBases.contains(srcB)
            ? srcB
            : 2;
        if (mode == 2) {
          _targetBase =
          OtherToBase10Logic.rhsBases.contains(dstB) ? dstB : 10;
        } else {
          _targetBase =
          OtherToBase10Logic.supportedBases.contains(dstB) ? dstB : 5;
        }
        _useBase12TE = (jsonMap['useBase12TE'] as bool?) ?? false;
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Base Builder.',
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
    final res = OtherToBase10Logic.solve(
      convMode: _convMode,
      methodChoice: _methodChoice,
      numberInput: _numberCtrl.text,
      sourceBase: _sourceBase,
      targetBase: _convMode == 0 ? 10 : _targetBase,
      rhsInput: _rhsCtrl.text,
      useBase12TE: _useBase12TE,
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
    final String lhs = _numberCtrl.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(_numberCtrl.text.toUpperCase());
    final String rhs = _rhsCtrl.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(_rhsCtrl.text.toUpperCase());

    if (_convMode == 0) {
      return '${lhs}_{$_sourceBase} \\longrightarrow (\\; ? \\;)_{10}';
    }
    if (_convMode == 1) {
      return '${lhs}_{$_sourceBase} \\longrightarrow (\\text{Base 10}) \\longrightarrow (\\; ? \\;)_{$_targetBase}';
    }
    return '${lhs}_x = ${rhs}_{$_targetBase} \\implies x = ?';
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
    const presets = OtherToBase10Logic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1, WAEC & JAMB Number Base Examples (1-Tap):",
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
                    p.convMode == 2
                        ? Icons.help_outline_rounded
                        : (p.convMode == 1
                        ? Icons.swap_horiz_rounded
                        : Icons.calculate_rounded),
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
      (id: 0, title: 'To Base 10', sub: 'Expansion &\nHorner Method'),
      (id: 1, title: 'Base Bridge', sub: 'Two-Stage\nb₁ → 10 → b₂'),
      (id: 2, title: 'Find Base x', sub: 'Solve 23ₓ = 17₁₀\n& 124ₓ = 232₅'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Conversion / Equation Mode:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _convMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _convMode = m.id;
                      if (m.id == 2) {
                        _targetBase = 10;
                      } else if (m.id == 1 && _targetBase == 10) {
                        _targetBase = _sourceBase == 5 ? 2 : 5;
                      }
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
                            fontSize: 13.0,
                            fontWeight: FontWeight.bold,
                            color: sel ? Colors.amberAccent : Colors.deepPurple,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          m.sub,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.8,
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
    final bool showBase12Toggle = (_convMode == 0 && _sourceBase == 12) ||
        (_convMode == 1 && (_sourceBase == 12 || _targetBase == 12)) ||
        (_convMode == 2 && _targetBase == 12);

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
            label: 'Live Number Base Expression Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote: _convMode == 2
                ? 'Every valid base x MUST be a positive integer strictly greater than the largest digit!'
                : 'Every digit in Base b must be strictly less than b (0–9, A–F or Base-12 T, E).',
          ),
          const SizedBox(height: 12),

          if (_convMode == 0) ...[
            _buildSectionTitle("2. Choose Textbook Method:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Method 1: Expansion'),
                (id: 1, l: "Method 2: Horner's"),
                (id: 2, l: 'Compare Both Methods'),
              ].map((m) {
                final bool sel = _methodChoice == m.id;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    m.l,
                    style: TextStyle(
                      fontSize: 11.4,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.teal.shade700,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _methodChoice = m.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
          ],

          if (_convMode != 2) ...[
            MathSlotBox(
              controller: _numberCtrl,
              label: 'Numeral in Base $_sourceBase',
              hint: _sourceBase == 2
                  ? 'e.g. 11011'
                  : (_sourceBase == 16 ? 'e.g. 1AB' : 'e.g. 234'),
              keyboardType: TextInputType.text,
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: 12),
            _buildSectionTitle("Choose Source Base (b₁):"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: OtherToBase10Logic.supportedBases.map((b) {
                final bool sel = _sourceBase == b;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Base $b',
                    style: TextStyle(
                      fontSize: 11.4,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _sourceBase = b),
                );
              }).toList(),
            ),
            if (_convMode == 1) ...[
              const SizedBox(height: 12),
              _buildSectionTitle("Choose Target Base (b₂):"),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: OtherToBase10Logic.supportedBases.map((b) {
                  final bool sel = _targetBase == b;
                  return ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      'Base $b',
                      style: TextStyle(
                        fontSize: 11.4,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.teal.shade900,
                      ),
                    ),
                    selected: sel,
                    selectedColor: Colors.teal.shade700,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _targetBase = b),
                  );
                }).toList(),
              ),
            ],
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: MathSlotBox(
                    controller: _numberCtrl,
                    label: 'Left Numeral (Base x)',
                    hint: 'e.g. 23 or 124',
                    keyboardType: TextInputType.text,
                    onChanged: () => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MathSlotBox(
                    controller: _rhsCtrl,
                    label: 'Right Numeral (Base $_targetBase)',
                    hint: _targetBase == 10 ? 'e.g. 17' : 'e.g. 232',
                    keyboardType: TextInputType.text,
                    onChanged: () => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSectionTitle("Choose Right-Hand Side Base:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: OtherToBase10Logic.rhsBases.map((b) {
                final bool sel = _targetBase == b;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Base $b',
                    style: TextStyle(
                      fontSize: 11.4,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.teal.shade900,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.teal.shade700,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _targetBase = b),
                );
              }).toList(),
            ),
          ],

          if (showBase12Toggle) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Base-12 Digits:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.2,
                    color: Colors.deepPurple,
                  ),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'A (10), B (11)',
                    style: TextStyle(
                      fontSize: 11.2,
                      fontWeight: FontWeight.bold,
                      color: !_useBase12TE ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: !_useBase12TE,
                  selectedColor: Colors.deepPurple,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _useBase12TE = false),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'T (10), E (11) — WAEC',
                    style: TextStyle(
                      fontSize: 11.2,
                      fontWeight: FontWeight.bold,
                      color: _useBase12TE ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _useBase12TE,
                  selectedColor: Colors.deepOrange.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _useBase12TE = true),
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
                  "🔢 Base Builder",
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
                    "Snap a photo or type any WAEC/SS1 question converting from another base to Base 10, bridging between two bases, or solving for unknown base x (like 124ₓ = 232₅)!",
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
              labelText: "Number Base Conversion / Unknown Base Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Convert 11011₂ to base 5, or find the base x if 124ₓ = 232₅.",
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
            icon: const Icon(Icons.calculate_rounded, color: Colors.white),
            label: Text(
              _convMode == 2
                  ? "Solve for Unknown Base x"
                  : (_convMode == 1
                  ? "Convert via Two-Stage Base-10 Bridge"
                  : "Expand & Convert to Base 10"),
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

  /// Overflow-Safe Native Flutter Place-Value Breakdown Table.
  Widget _buildPlaceValueTableCard(OtherToBase10Result res) {
    final cols = res.placeColumns;
    if (cols.isEmpty) return const SizedBox.shrink();

    final Map<int, TableColumnWidth> colWidths = {
      0: const FixedColumnWidth(118),
      for (int i = 0; i < cols.length; i++) i + 1: const FixedColumnWidth(84),
    };

    Widget hdr(String text) => Container(
      height: 40,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12.0,
          color: Colors.indigo.shade900,
        ),
      ),
    );

    Widget texCell(String tex, {Color color = Colors.black87}) => Container(
      height: 40,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 6),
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
                  'Place-Value Power Breakdown Table (Base ${cols.first.base} → Base 10):',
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
                columnWidths: colWidths,
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: Colors.indigo.shade100),
                    children: [
                      hdr('Power Index'),
                      for (final c in cols)
                        texCell('${c.base}^{${c.powerIndex}}',
                            color: Colors.deepOrange.shade900),
                    ],
                  ),
                  TableRow(
                    decoration: const BoxDecoration(color: Colors.white),
                    children: [
                      hdr('Digit'),
                      for (final c in cols)
                        texCell(
                          c.digitValue >= 10
                              ? '${c.digitSymbol} (${c.digitValue})'
                              : c.digitSymbol,
                          color: Colors.deepPurple.shade900,
                        ),
                    ],
                  ),
                  TableRow(
                    decoration: BoxDecoration(color: Colors.grey.shade50),
                    children: [
                      hdr('Place Value'),
                      for (final c in cols)
                        texCell(c.placeValueText, color: Colors.teal.shade900),
                    ],
                  ),
                  TableRow(
                    decoration: BoxDecoration(color: Colors.green.shade50),
                    children: [
                      hdr('Product d·bᵏ'),
                      for (final c in cols)
                        texCell(c.productText, color: Colors.green.shade900),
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

  Widget _buildPlaybackControlBar(OtherToBase10Result res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final OtherToBase10Step activeInfo =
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
                        ? '**Interactive Superscript Power-Tag & Bridge Board Shown!** Tap **Step 1** or any step card below to spotlight each stage.'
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
      OtherToBase10CanvasData cd,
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
                  painter: _OtherToBase10BoardPainter(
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

    final OtherToBase10CanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 700.0);
    final double canvasHeight =
    cd.visualKind == OtherToBase10VisualKind.twoStageBridgeBoard
        ? math.max(540.0, 280.0 + (cd.bridgeLadderRows.length + 1) * 32.0)
        : (cd.visualKind == OtherToBase10VisualKind.dualMethodBoard
        ? 560.0
        : 510.0);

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
        if (_result!.digitKeyNote.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.teal.shade300, width: 1.4),
            ),
            child: Row(
              children: [
                Icon(Icons.key_rounded, color: Colors.teal.shade800, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _result!.digitKeyNote,
                    style: TextStyle(
                      fontSize: 12.6,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (_result!.shortcutNote.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.blue.shade300, width: 1.4),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.bolt_rounded, color: Colors.blue.shade800, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _result!.shortcutNote,
                    style: TextStyle(
                      fontSize: 12.6,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (_result!.placeColumns.isNotEmpty) ...[
          _buildPlaceValueTableCard(_result!),
          const SizedBox(height: 20),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Place-Value & Bridge Visualizer:",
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
          height: math.min(canvasHeight, 620.0),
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
          "2. Verified Base Conversion & Equation Answers:",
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
        ..._result!.steps.map((OtherToBase10Step st) {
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
                            : '🔢 ${st.ruleUsed}',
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
          'Other Bases to Base 10',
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

/// Interactive Superscript Power-Tag Expansion, Horner's Accumulator Chain,
/// Two-Stage Base-to-Base Bridge Ladder, and Unknown Base x Board CustomPainter!
class _OtherToBase10BoardPainter extends CustomPainter {
  final OtherToBase10CanvasData data;
  final int highlightStep;

  const _OtherToBase10BoardPainter({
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

  void _drawArrow(
      Canvas canvas,
      Offset from,
      Offset to,
      Color color, {
        double strokeWidth = 2.6,
      }) {
    final Paint p = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(from, to, p);
    final double ang = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const double head = 8.5;
    canvas.drawLine(
      to,
      Offset(to.dx - head * math.cos(ang - 0.5),
          to.dy - head * math.sin(ang - 0.5)),
      p,
    );
    canvas.drawLine(
      to,
      Offset(to.dx - head * math.cos(ang + 0.5),
          to.dy - head * math.sin(ang + 0.5)),
      p,
    );
  }

  void _drawSuperscriptExpansion(
      Canvas canvas,
      Rect bounds, {
        required bool tagHot,
        required bool prodHot,
        required bool showSymbolicX,
      }) {
    final cols = data.placeColumns;
    if (cols.isEmpty) return;

    _drawText(
      canvas,
      showSymbolicX
          ? 'Superscript Power-Tag Expansion in Unknown Base x'
          : 'Method 1: Superscript Power-Tag Expansion (Base ${data.sourceBase} → Base 10)',
      Offset(bounds.center.dx, bounds.top + 14),
      fontSize: 10.8,
      color: Colors.deepPurple.shade900,
    );

    final int n = cols.length;
    const double padX = 16.0;
    final double usableW = bounds.width - padX * 2;
    const double gap = 8.0;
    final double tileW = math.min(68.0, (usableW - gap * (n - 1)) / n);
    final double totalW = n * tileW + (n - 1) * gap;
    final double startX = bounds.center.dx - totalW / 2;

    final double tagY = bounds.top + 40.0;
    final double digitY = bounds.top + 68.0;
    final double powY = bounds.top + 102.0;
    final double prodY = bounds.top + 132.0;

    for (int i = 0; i < n; i++) {
      final c = cols[i];
      final double cx = startX + i * (tileW + gap) + tileW / 2;

      // Floating superscript power tag above digit!
      _drawText(
        canvas,
        showSymbolicX ? 'x^${c.powerIndex}' : '${c.powerIndex}',
        Offset(cx, tagY),
        fontSize: 10.6,
        color: tagHot ? Colors.deepOrange.shade900 : Colors.red.shade800,
        pillBg: true,
        pillColor: tagHot ? Colors.amber.shade200 : Colors.red.shade50,
      );

      // Digit tile
      final Rect tileR = Rect.fromCenter(
        center: Offset(cx, digitY),
        width: math.min(tileW - 4, 48.0),
        height: 30.0,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(tileR, const Radius.circular(7)),
        Paint()..color = Colors.deepPurple.shade50,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(tileR, const Radius.circular(7)),
        Paint()
          ..color = Colors.deepPurple.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      _drawText(
        canvas,
        c.digitSymbol,
        tileR.center,
        fontSize: 13.0,
        color: Colors.deepPurple.shade900,
      );

      // Place value (b^k)
      _drawText(
        canvas,
        showSymbolicX
            ? '× ${c.base}^${c.powerIndex}'
            : '× ${c.placeValueText}',
        Offset(cx, powY),
        fontSize: 9.4,
        color: Colors.teal.shade900,
      );

      // Evaluated term product (d * b^k)
      _drawText(
        canvas,
        c.productText,
        Offset(cx, prodY),
        fontSize: 10.6,
        color: prodHot ? Colors.deepOrange.shade900 : Colors.green.shade900,
        pillBg: true,
        pillColor: prodHot ? Colors.amber.shade100 : Colors.green.shade50,
      );

      // Plus sign between product pills
      if (i < n - 1) {
        _drawText(
          canvas,
          '+',
          Offset(cx + tileW / 2 + gap / 2, prodY),
          fontSize: 11.0,
          color: Colors.green.shade800,
        );
      }
    }

    // Bottom sum bar inside expansion panel
    _drawText(
      canvas,
      '= ${data.base10ValueText}₁₀',
      Offset(bounds.center.dx, math.min(bounds.bottom - 14, prodY + 26)),
      fontSize: 12.2,
      color: Colors.green.shade900,
      pillBg: true,
      pillColor: Colors.green.shade100,
    );
  }

  void _drawHornerChain(
      Canvas canvas,
      Rect bounds, {
        required bool hornerHot,
      }) {
    final steps = data.hornerSteps;
    if (steps.isEmpty) return;

    _drawText(
      canvas,
      "Method 2: Repeated Multiplication (Horner's Running Accumulator — Base ${data.sourceBase})",
      Offset(bounds.center.dx, bounds.top + 14),
      fontSize: 10.4,
      color: Colors.indigo.shade900,
    );

    final int n = steps.length;
    const double padX = 16.0;
    final double usableW = bounds.width - padX * 2;
    final double nodeW = math.min(92.0, (usableW - 18.0 * (n - 1)) / n);
    final double totalW = n * nodeW + (n - 1) * 18.0;
    final double startX = bounds.center.dx - totalW / 2;
    final double cy = bounds.top + (bounds.height - 16) * 0.56;

    for (int i = 0; i < n; i++) {
      final h = steps[i];
      final double xL = startX + i * (nodeW + 18.0);
      final Rect box = Rect.fromLTWH(xL, cy - 22, nodeW, 44);

      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(8)),
        Paint()
          ..color = i == n - 1
              ? Colors.green.shade100
              : (hornerHot ? Colors.amber.shade100 : Colors.indigo.shade50),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(8)),
        Paint()
          ..color = i == n - 1
              ? Colors.green.shade800
              : (hornerHot ? Colors.deepOrange : Colors.indigo.shade700)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );

      _drawText(
        canvas,
        i == 0 ? 'Start' : '×${h.base} + ${h.incomingDigitValue}',
        Offset(box.center.dx, box.top + 13),
        fontSize: 9.0,
        color: Colors.indigo.shade800,
      );
      _drawText(
        canvas,
        h.newAccText,
        Offset(box.center.dx, box.bottom - 13),
        fontSize: 11.4,
        color: i == n - 1 ? Colors.green.shade900 : Colors.black87,
      );

      if (i < n - 1) {
        _drawArrow(
          canvas,
          Offset(box.right + 2, cy),
          Offset(box.right + 16, cy),
          hornerHot ? Colors.deepOrange : Colors.indigo.shade700,
          strokeWidth: 2.0,
        );
      }
    }
  }

  void _drawBridgeLadder(
      Canvas canvas,
      Rect bounds, {
        required bool ladderHot,
        required bool arrowHot,
      }) {
    final rows = data.bridgeLadderRows;
    if (rows.isEmpty) return;

    _drawText(
      canvas,
      'Stage 2: Vertical Ladder (Base ${data.targetBase} ↑)',
      Offset(bounds.center.dx, bounds.top + 14),
      fontSize: 10.6,
      color: Colors.teal.shade900,
    );

    final int totalRows = rows.length + 1;
    final double usableH = bounds.height - 42.0;
    final double rowH = math.min(30.0, usableH / math.max(totalRows, 1));
    final double startY = bounds.top + 32.0;

    final double barX = bounds.center.dx - 44.0;
    final double divX = barX + 46.0;
    final double remX = barX + 118.0;
    final double arrX = barX + 166.0;

    final Paint bp = Paint()
      ..color = ladderHot ? Colors.deepOrange : Colors.deepPurple.shade800
      ..strokeWidth = ladderHot ? 2.5 : 1.9;

    for (int i = 0; i < rows.length; i++) {
      final r = rows[i];
      final double yC = startY + (i + 0.5) * rowH;
      final double yB = startY + (i + 1) * rowH;

      canvas.drawLine(Offset(barX, startY + i * rowH + 2), Offset(barX, yB), bp);
      canvas.drawLine(Offset(barX, yB), Offset(barX + 90.0, yB), bp);

      _drawText(canvas, '${r.divisorBase}', Offset(barX - 18, yC),
          fontSize: 11.4, color: Colors.teal.shade800);
      _drawText(canvas, r.dividendText, Offset(divX, yC),
          fontSize: 11.4, color: Colors.black87);
      _drawText(
        canvas,
        'R ${r.remainderSymbol}',
        Offset(remX, startY + (i + 1.5) * rowH),
        fontSize: 10.6,
        color: arrowHot ? Colors.deepOrange.shade900 : Colors.red.shade800,
        pillBg: true,
        pillColor: arrowHot ? Colors.amber.shade100 : Colors.red.shade50,
      );
    }

    // Terminal 0 row!
    _drawText(
      canvas,
      '0',
      Offset(divX, startY + (rows.length + 0.5) * rowH),
      fontSize: 12.0,
      color: Colors.green.shade900,
      pillBg: true,
      pillColor: Colors.green.shade50,
    );

    if (rows.length >= 2) {
      final double botY = startY + (rows.length + 0.6) * rowH;
      final double topY = startY + 1.2 * rowH;
      final Color col = arrowHot ? Colors.deepOrange : Colors.red.shade700;
      _drawArrow(canvas, Offset(arrX, botY), Offset(arrX, topY), col,
          strokeWidth: arrowHot ? 3.2 : 2.4);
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

    final bool tagHot = highlightStep != -1 &&
        data.powerTagHighlightSteps.contains(highlightStep);
    final bool prodHot = highlightStep != -1 &&
        data.productHighlightSteps.contains(highlightStep);
    final bool hornerHot = highlightStep != -1 &&
        data.hornerHighlightSteps.contains(highlightStep);
    final bool ladderHot = highlightStep != -1 &&
        data.ladderHighlightSteps.contains(highlightStep);
    final bool arrowHot = highlightStep != -1 &&
        data.arrowHighlightSteps.contains(highlightStep);

    switch (data.visualKind) {
      case OtherToBase10VisualKind.expansionBoard:
        _drawSuperscriptExpansion(
          canvas,
          Rect.fromLTWH(10, 8, size.width - 20, size.height - 16),
          tagHot: tagHot,
          prodHot: prodHot,
          showSymbolicX: false,
        );
        break;

      case OtherToBase10VisualKind.hornerChainBoard:
        _drawHornerChain(
          canvas,
          Rect.fromLTWH(10, 8, size.width - 20, size.height - 16),
          hornerHot: hornerHot,
        );
        break;

      case OtherToBase10VisualKind.dualMethodBoard:
        final double midY = size.height * 0.56;
        _drawSuperscriptExpansion(
          canvas,
          Rect.fromLTWH(10, 4, size.width - 20, midY - 8),
          tagHot: tagHot,
          prodHot: prodHot,
          showSymbolicX: false,
        );
        canvas.drawLine(
          Offset(20, midY),
          Offset(size.width - 20, midY),
          Paint()
            ..color = Colors.deepPurple.shade100
            ..strokeWidth = 1.4,
        );
        _drawHornerChain(
          canvas,
          Rect.fromLTWH(10, midY + 4, size.width - 20, size.height - midY - 8),
          hornerHot: hornerHot,
        );
        break;

      case OtherToBase10VisualKind.twoStageBridgeBoard:
        final double midX = size.width * 0.52;
        canvas.drawLine(
          Offset(midX, 14),
          Offset(midX, size.height - 14),
          Paint()
            ..color = Colors.deepPurple.shade100
            ..strokeWidth = 1.5,
        );
        _drawSuperscriptExpansion(
          canvas,
          Rect.fromLTWH(8, 8, midX - 18, size.height - 16),
          tagHot: tagHot,
          prodHot: prodHot,
          showSymbolicX: false,
        );
        _drawText(
          canvas,
          '=${data.base10ValueText}₁₀ →',
          Offset(midX, size.height * 0.50),
          fontSize: 10.2,
          color: Colors.deepOrange.shade900,
          pillBg: true,
          pillColor: Colors.amber.shade100,
        );
        _drawBridgeLadder(
          canvas,
          Rect.fromLTWH(midX + 10, 8, size.width - midX - 18, size.height - 16),
          ladderHot: ladderHot,
          arrowHot: arrowHot,
        );
        break;

      case OtherToBase10VisualKind.unknownBaseBoard:
        final double splitY = size.height * 0.64;
        _drawSuperscriptExpansion(
          canvas,
          Rect.fromLTWH(10, 4, size.width - 20, splitY - 6),
          tagHot: tagHot,
          prodHot: prodHot,
          showSymbolicX: true,
        );
        canvas.drawLine(
          Offset(24, splitY),
          Offset(size.width - 24, splitY),
          Paint()
            ..color = Colors.deepPurple.shade100
            ..strokeWidth = 1.4,
        );
        _drawText(
          canvas,
          'Equation: ${data.equationPlainText}   →   Solved Base x = ${data.solvedBaseX}',
          Offset(size.width / 2, splitY + 24),
          fontSize: 11.4,
          color: Colors.green.shade900,
          pillBg: true,
          pillColor: Colors.green.shade50,
        );
        if (data.rejectedRootNote.isNotEmpty) {
          _drawText(
            canvas,
            data.rejectedRootNote,
            Offset(size.width / 2, splitY + 52),
            fontSize: 10.2,
            color: Colors.red.shade800,
            pillBg: true,
            pillColor: Colors.red.shade50,
          );
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _OtherToBase10BoardPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}