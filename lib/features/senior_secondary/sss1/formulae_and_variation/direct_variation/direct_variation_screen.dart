import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'direct_variation_logic.dart';
import 'direct_variation_models.dart';

class DirectVariationScreen extends StatefulWidget {
  const DirectVariationScreen({super.key});

  @override
  State<DirectVariationScreen> createState() => _DirectVariationScreenState();
}

class _DirectVariationScreenState extends State<DirectVariationScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Builder
  int _mode = 0; // 0: Standard/Power Direct (y ∝ x^p), 1: Shifted Direct ((y ± c) ∝ x^p)
  String _powerKey = '1'; // '1', '2', '3', '1/2', '1/3'
  String _shiftSign = '-'; // '+' or '-' for kid-friendly shifted direct builder

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _varYCtrl = TextEditingController();
  final TextEditingController _varXCtrl = TextEditingController();
  final TextEditingController _shiftCtrl = TextEditingController();
  final TextEditingController _y1Ctrl = TextEditingController();
  final TextEditingController _x1Ctrl = TextEditingController();
  final TextEditingController _qXCtrl = TextEditingController();
  final TextEditingController _qYCtrl = TextEditingController();

  DirectVarResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _varYCtrl.dispose();
    _varXCtrl.dispose();
    _shiftCtrl.dispose();
    _y1Ctrl.dispose();
    _x1Ctrl.dispose();
    _qXCtrl.dispose();
    _qYCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  /// Splits a signed shift string like "-3" or "+2" into `_shiftSign` and positive magnitude text.
  void _setShiftFromSignedString(String raw) {
    final String s = raw.trim().replaceAll('−', '-');
    if (s.isEmpty || s == '0') {
      _shiftSign = '-';
      _shiftCtrl.text = '';
    } else if (s.startsWith('-')) {
      _shiftSign = '-';
      _shiftCtrl.text = s.substring(1).trim();
    } else if (s.startsWith('+')) {
      _shiftSign = '+';
      _shiftCtrl.text = s.substring(1).trim();
    } else {
      _shiftSign = '+';
      _shiftCtrl.text = s;
    }
  }

  String _assembledSignedShift() {
    if (_mode != 1) return '0';
    final String mag = _shiftCtrl.text.trim().replaceAll('−', '-');
    if (mag.isEmpty) return '0';
    // If user typed a leading sign manually anyway, respect it cleanly
    if (mag.startsWith('-') || mag.startsWith('+')) return mag;
    return '$_shiftSign$mag';
  }

  void _applyPreset(DirectVarPreset p) {
    setState(() {
      _mode = p.mode;
      _powerKey = p.powerKey;
      _varYCtrl.text = p.varY;
      _varXCtrl.text = p.varX;
      if (p.mode == 1) {
        _setShiftFromSignedString(p.shiftC);
      } else {
        _shiftCtrl.clear();
      }
      _y1Ctrl.text = p.y1;
      _x1Ctrl.text = p.x1;
      _qXCtrl.text = p.queryX;
      _qYCtrl.text = p.queryY;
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
            'Please enter a direct variation question or upload an image.',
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
      You are a strict JSON extractor for SS1 Direct Variation (y ∝ x^p or (y + shiftC) ∝ x^p).
      - mode: 0 for standard direct variation, 1 for shifted like (x - 3) ∝ y^2.
      - varY: dependent letter (e.g. "P", "a", "y"), varX: independent letter (e.g. "R", "b", "x").
      - powerKey: "1", "2", "3", "1/2", or "1/3".
      - shiftC: "0" if mode 0, or signed shift like "-3" for (x - 3).
      - y1, x1: initial known pair.
      - queryX: new x value to find y ("" if none). queryY: new y value to find x ("" if none).

      Return ONLY valid JSON:
      {"mode": 0, "varY": "a", "varX": "b", "powerKey": "2", "shiftC": "0", "y1": "3", "x1": "2", "queryX": "3", "queryY": "12"}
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
        _mode = ((jsonMap['mode'] as num?)?.toInt() ?? 0).clamp(0, 1);
        _varYCtrl.text = (jsonMap['varY'] ?? 'y').toString();
        _varXCtrl.text = (jsonMap['varX'] ?? 'x').toString();
        final String pk = (jsonMap['powerKey'] ?? '1').toString();
        if (['1', '2', '3', '1/2', '1/3'].contains(pk)) _powerKey = pk;
        _setShiftFromSignedString((jsonMap['shiftC'] ?? '').toString());
        _y1Ctrl.text = (jsonMap['y1'] ?? '').toString();
        _x1Ctrl.text = (jsonMap['x1'] ?? '').toString();
        _qXCtrl.text = (jsonMap['queryX'] ?? '').toString();
        _qYCtrl.text = (jsonMap['queryY'] ?? '').toString();
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please select a practice preset or use the Visual Builder.',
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
      _result = DirectVariationLogic.solve(
        mode: _mode,
        varYRaw: _varYCtrl.text,
        varXRaw: _varXCtrl.text,
        powerKey: _powerKey,
        shiftCRaw: _assembledSignedShift(),
        y1Raw: _y1Ctrl.text,
        x1Raw: _x1Ctrl.text,
        queryXRaw: _qXCtrl.text,
        queryYRaw: _qYCtrl.text,
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_result != null && _result!.valid) {
        _canvasTransformController.value = Matrix4.identity();
      }
    });
  }

  /// Generates the live textbook LaTeX preview for the current direct variation statement.
  String _buildLivePreviewLaTeX() {
    final String vY = _varYCtrl.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(_varYCtrl.text.trim()[0]);
    final String vX = _varXCtrl.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(_varXCtrl.text.trim()[0]);

    String rhs;
    switch (_powerKey) {
      case '2':
        rhs = '$vX^2';
        break;
      case '3':
        rhs = '$vX^3';
        break;
      case '1/2':
        rhs = '\\sqrt{$vX}';
        break;
      case '1/3':
        rhs = '\\sqrt[3]{$vX}';
        break;
      default:
        rhs = vX;
    }

    if (_mode == 1) {
      final String c = _shiftCtrl.text.trim().isEmpty
          ? '\\square'
          : MathInputSanitizer.termToLaTeX(_shiftCtrl.text.trim());
      return '($vY $_shiftSign $c) \\propto $rhs';
    }
    return '$vY \\propto $rhs';
  }

  String _activeYLabel() =>
      _varYCtrl.text.trim().isEmpty ? 'y' : _varYCtrl.text.trim()[0];

  String _activeXLabel() =>
      _varXCtrl.text.trim().isEmpty ? 'x' : _varXCtrl.text.trim()[0];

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
    const presets = DirectVariationLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Quick-Load WAEC & JAMB Direct Variation Examples (1-Tap):"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: presets.map((p) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ActionChip(
                  avatar: const Icon(
                    Icons.trending_up_rounded,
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

  Widget _buildModeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Variation Shape:"),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              avatar: Icon(
                Icons.show_chart,
                size: 17,
                color: _mode == 0 ? Colors.white : Colors.deepPurple,
              ),
              label: Text(
                'Standard / Power Direct (y ∝ xᵖ)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: _mode == 0 ? Colors.white : Colors.deepPurple,
                ),
              ),
              selected: _mode == 0,
              selectedColor: Colors.deepPurple,
              backgroundColor: Colors.deepPurple.shade50,
              side: BorderSide(
                color: _mode == 0
                    ? Colors.deepPurple
                    : Colors.deepPurple.shade200,
              ),
              showCheckmark: false,
              onSelected: (_) => setState(() => _mode = 0),
            ),
            ChoiceChip(
              avatar: Icon(
                Icons.auto_graph,
                size: 17,
                color: _mode == 1 ? Colors.white : Colors.deepPurple,
              ),
              label: Text(
                'Shifted Direct (JAMB: (y ± c) ∝ xᵖ)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: _mode == 1 ? Colors.white : Colors.deepPurple,
                ),
              ),
              selected: _mode == 1,
              selectedColor: Colors.deepPurple,
              backgroundColor: Colors.deepPurple.shade50,
              side: BorderSide(
                color: _mode == 1
                    ? Colors.deepPurple
                    : Colors.deepPurple.shade200,
              ),
              showCheckmark: false,
              onSelected: (_) => setState(() => _mode = 1),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildModeSpecificForm() {
    const List<({String k, String label, String tex})> powers = [
      (k: '1', label: 'Linear', tex: '\\square'),
      (k: '2', label: 'Square', tex: '\\square^2'),
      (k: '3', label: 'Cube', tex: '\\square^3'),
      (k: '1/2', label: 'Sq Root', tex: '\\sqrt{\\square}'),
      (k: '1/3', label: 'Cube Root', tex: '\\sqrt[3]{\\square}'),
    ];

    final String yLbl = _activeYLabel();
    final String xLbl = _activeXLabel();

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
            label: 'Live Proportionality Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Tap a power chip and fill the boxes below — watch your equation update live!',
          ),
          const SizedBox(height: 14),
          _buildSectionTitle("2. Tap the Power / Root on the Right Side:"),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: powers.map((p) {
              final bool sel = _powerKey == p.k;
              return ChoiceChip(
                visualDensity: VisualDensity.compact,
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${p.label} ',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    Math.tex(
                      p.tex,
                      textStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.amberAccent : Colors.deepPurple,
                      ),
                    ),
                  ],
                ),
                selected: sel,
                selectedColor: Colors.deepPurple,
                backgroundColor: Colors.white,
                showCheckmark: false,
                onSelected: (_) => setState(() => _powerKey = p.k),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          _buildSectionTitle("3. Fill in Your Variable Letters${_mode == 1 ? ' & Shift' : ''}:"),
          const SizedBox(height: 8),
          Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_mode == 1)
                    const Text(
                      '(',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  MathSlotBox(
                    controller: _varYCtrl,
                    hint: 'y',
                    label: 'Left',
                    width: 68,
                    onChanged: () => setState(() {}),
                  ),
                  if (_mode == 1) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: SignTogglePill(
                        currentSign: _shiftSign,
                        onToggle: (s) => setState(() => _shiftSign = s),
                      ),
                    ),
                    MathSlotBox(
                      controller: _shiftCtrl,
                      hint: '3',
                      label: 'Shift',
                      width: 68,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: () => setState(() {}),
                    ),
                    const Text(
                      ')',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '∝',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                  MathSlotBox(
                    controller: _varXCtrl,
                    hint: 'x',
                    label: 'Right',
                    width: 68,
                    onChanged: () => setState(() {}),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildSectionTitle("4. Enter the Known Pair (To Find Constant k):"),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: MathSlotBox(
                  controller: _y1Ctrl,
                  label: 'Given $yLbl',
                  hint: 'e.g. 10 or 3',
                  onChanged: () => setState(() {}),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'when',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                    fontSize: 13,
                  ),
                ),
              ),
              Expanded(
                child: MathSlotBox(
                  controller: _x1Ctrl,
                  label: 'Given $xLbl',
                  hint: 'e.g. 12 or 2',
                  onChanged: () => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSectionTitle("5. Optional Follow-Up Questions (Leave Blank If Not Asked):"),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: MathSlotBox(
                  controller: _qXCtrl,
                  label: 'Find $yLbl when $xLbl =',
                  hint: 'e.g. 3 or 5',
                  onChanged: () => setState(() {}),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MathSlotBox(
                  controller: _qYCtrl,
                  label: 'Find $xLbl when $yLbl =',
                  hint: 'e.g. 6 or 12',
                  onChanged: () => setState(() {}),
                ),
              ),
            ],
          ),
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
                    "Snap a photo or type any WAEC/JAMB Direct Variation question!",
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
              labelText: "Direct Variation Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. If y varies directly as the square of x, and y = 98 when x = 7, calculate y when x = 5.",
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
                "Extract & Solve Direct Variation",
                style: TextStyle(
                  fontSize: 17,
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
          const SizedBox(height: 16),
          _buildModeSelector(),
          const SizedBox(height: 16),
          _buildModeSpecificForm(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: const Icon(Icons.trending_up_rounded, color: Colors.white),
            label: const Text(
              "Solve & Plot Direct Variation Step-by-Step",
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
      DirectVarCanvasData cd,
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
                painter: _DirectVariationGraphPainter(data: cd),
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
                    fontSize: 14.0,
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

    final DirectVarCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 640.0);
    const double canvasHeight = 490.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Direct Variation Graph:",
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
          "2. Final Answers:",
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
                        fontSize: 17.0,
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
          "3. Mathematical Workings (Line-by-Line):",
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
          'Direct Variation',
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

/// CustomPainter plotting the smooth Direct Variation curve y = k * x^p - c
/// with highlighted Initial Point (x1, y1) and Queried Point (x2, y2).
class _DirectVariationGraphPainter extends CustomPainter {
  final DirectVarCanvasData data;

  const _DirectVariationGraphPainter({required this.data});

  void _drawDashed(Canvas canvas, Offset a, Offset b, Paint p) {
    final double dist = (b - a).distance;
    if (dist <= 0) return;
    final Offset dir = (b - a) / dist;
    for (double t = 0; t < dist; t += 9) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + 5, dist), p);
    }
  }

  void _drawText(
      Canvas canvas,
      String text,
      Offset pos, {
        double fontSize = 10.5,
        Color color = Colors.black87,
        bool centerX = false,
        bool alignRight = false,
        bool centerY = false,
      }) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    double dx = pos.dx;
    double dy = pos.dy;
    if (centerX) dx -= tp.width / 2;
    if (alignRight) dx -= tp.width;
    if (centerY) dy -= tp.height / 2;
    tp.paint(canvas, Offset(dx, dy));
  }

  @override
  void paint(Canvas canvas, Size size) {
    const double padL = 48.0;
    const double padR = 24.0;
    const double padT = 20.0;
    const double padB = 34.0;

    final double plotW = size.width - padL - padR;
    final double plotH = size.height - padT - padB;
    if (plotW <= 40 || plotH <= 40) return;

    final double maxX = math.max(
      data.x1.abs(),
      math.max((data.x2 ?? 0).abs(), 1.0),
    ) *
        1.25;

    double evalY(double x) =>
        data.kVal * math.pow(x, data.powerP).toDouble() - data.shiftC;

    double maxY = math.max(
      data.y1.abs(),
      math.max((data.y2 ?? 0).abs(), evalY(maxX).abs()),
    );
    if (maxY <= 0) maxY = 10.0;
    maxY *= 1.15;

    Offset toCanvas(double x, double y) => Offset(
      padL + (x / maxX).clamp(0.0, 1.0) * plotW,
      padT + (1.0 - (y / maxY).clamp(0.0, 1.0)) * plotH,
    );

    // Gridlines
    final Paint gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1.0;
    for (int i = 1; i <= 4; i++) {
      final double gx = maxX * i / 4;
      final double gy = maxY * i / 4;
      canvas.drawLine(toCanvas(gx, 0), toCanvas(gx, maxY), gridPaint);
      canvas.drawLine(toCanvas(0, gy), toCanvas(maxX, gy), gridPaint);
      _drawText(
        canvas,
        gx.toStringAsFixed(1),
        Offset(toCanvas(gx, 0).dx, padT + plotH + 6),
        fontSize: 9.5,
        centerX: true,
      );
      _drawText(
        canvas,
        gy.toStringAsFixed(1),
        Offset(padL - 6, toCanvas(0, gy).dy),
        fontSize: 9.5,
        alignRight: true,
        centerY: true,
      );
    }

    // Axes
    final Paint axisPaint = Paint()
      ..color = Colors.deepPurple.shade800
      ..strokeWidth = 2.0;
    canvas.drawLine(
      toCanvas(0, 0),
      Offset(padL + plotW + 8, padT + plotH),
      axisPaint,
    );
    canvas.drawLine(toCanvas(0, 0), Offset(padL, padT - 6), axisPaint);

    _drawText(
      canvas,
      '${data.varY}-axis',
      Offset(padL + 6, 2),
      fontSize: 11,
      color: Colors.deepPurple.shade900,
    );
    _drawText(
      canvas,
      '${data.varX}-axis',
      Offset(padL + plotW, padT + plotH + 18),
      fontSize: 11,
      color: Colors.deepPurple.shade900,
      alignRight: true,
    );

    // Smooth Curve
    final Path path = Path();
    bool started = false;
    for (int s = 0; s <= 100; s++) {
      final double x = maxX * s / 100.0;
      final double y = evalY(x);
      if (y < 0 || y > maxY) continue;
      final Offset pt = toCanvas(x, y);
      if (!started) {
        path.moveTo(pt.dx, pt.dy);
        started = true;
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.deepPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8,
    );

    // Mark Initial Point (x1, y1) in Blue
    if (data.x1 >= 0 && data.y1 >= 0) {
      final Offset p1 = toCanvas(data.x1, data.y1);
      final Paint dashBlue = Paint()
        ..color = Colors.blue.shade600
        ..strokeWidth = 1.4;
      _drawDashed(canvas, Offset(padL, p1.dy), p1, dashBlue);
      _drawDashed(canvas, p1, Offset(p1.dx, padT + plotH), dashBlue);
      canvas.drawCircle(p1, 5.5, Paint()..color = Colors.blue.shade800);
      _drawText(
        canvas,
        '(${data.x1.toStringAsFixed(1)}, ${data.y1.toStringAsFixed(1)})',
        Offset(
          math.min(p1.dx + 6, padL + plotW - 54),
          math.max(p1.dy - 14, padT + 4),
        ),
        fontSize: 10.5,
        color: Colors.blue.shade900,
      );
    }

    // Mark Queried Point (x2, y2) in Green
    if (data.x2 != null && data.y2 != null && data.x2! >= 0 && data.y2! >= 0) {
      final Offset p2 = toCanvas(data.x2!, data.y2!);
      final Paint dashGreen = Paint()
        ..color = Colors.green.shade700
        ..strokeWidth = 1.6;
      _drawDashed(canvas, Offset(padL, p2.dy), p2, dashGreen);
      _drawDashed(canvas, p2, Offset(p2.dx, padT + plotH), dashGreen);
      canvas.drawCircle(p2, 6.0, Paint()..color = Colors.green.shade800);
      canvas.drawCircle(p2, 2.5, Paint()..color = Colors.white);
      _drawText(
        canvas,
        '(${data.x2!.toStringAsFixed(1)}, ${data.y2!.toStringAsFixed(1)})',
        Offset(
          math.min(p2.dx + 6, padL + plotW - 58),
          math.max(p2.dy + 6, padT + 14),
        ),
        fontSize: 10.5,
        color: Colors.green.shade900,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DirectVariationGraphPainter oldDelegate) =>
      true;
}