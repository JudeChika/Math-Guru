import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'quadratic_graphs_logic.dart';
import 'quadratic_graphs_models.dart';

class QuadraticGraphsScreen extends StatefulWidget {
  const QuadraticGraphsScreen({super.key});

  @override
  State<QuadraticGraphsScreen> createState() => _QuadraticGraphsScreenState();
}

class _QuadraticGraphsScreenState extends State<QuadraticGraphsScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Builder
  String _signB = '+';
  String _signC = '+';
  String _stepSize = '1';
  bool _hasYShift = false;
  bool _showExtraQueries = false;

  String _relSignB = '+';
  String _relSignC = '+';
  int _inequalityMode = 0; // 0: None, 1: y > 0, 2: y < 0

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _aCtrl = TextEditingController();
  final TextEditingController _bCtrl = TextEditingController();
  final TextEditingController _cCtrl = TextEditingController();
  final TextEditingController _yShiftCtrl = TextEditingController();
  final TextEditingController _xFromCtrl = TextEditingController();
  final TextEditingController _xToCtrl = TextEditingController();

  final TextEditingController _qYCtrl = TextEditingController();
  final TextEditingController _relACtrl = TextEditingController();
  final TextEditingController _relBCtrl = TextEditingController();
  final TextEditingController _relCCtrl = TextEditingController();

  QuadGraphResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _aCtrl.dispose();
    _bCtrl.dispose();
    _cCtrl.dispose();
    _yShiftCtrl.dispose();
    _xFromCtrl.dispose();
    _xToCtrl.dispose();
    _qYCtrl.dispose();
    _relACtrl.dispose();
    _relBCtrl.dispose();
    _relCCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _applyPreset(QuadGraphPreset p) {
    setState(() {
      _aCtrl.text = p.a;
      _signB = p.signB;
      _bCtrl.text = p.b;
      _signC = p.signC;
      _cCtrl.text = p.c;
      _yShiftCtrl.text = p.yShift;
      _hasYShift = p.yShift.trim().isNotEmpty;
      _xFromCtrl.text = p.xFrom;
      _xToCtrl.text = p.xTo;
      _stepSize = p.stepSize;
      _qYCtrl.text = p.queryY;
      _relACtrl.text = p.relA;
      _relSignB = p.relSignB;
      _relBCtrl.text = p.relB;
      _relSignC = p.relSignC;
      _relCCtrl.text = p.relC;
      _inequalityMode = p.inequalityMode;
      _showExtraQueries = p.queryY.trim().isNotEmpty ||
          p.relA.trim().isNotEmpty ||
          p.inequalityMode != 0;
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
            'Please enter a quadratic graph question or upload an image.',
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
      You are a strict JSON extractor for SS1 Graphs of Quadratic Equations.
      - a: coefficient of x^2 (may be negative).
      - signB ("+" or "-"), b: magnitude of x coefficient.
      - signC ("+" or "-"), c: magnitude of constant.
      - yShift: "" if written as y = ..., or signed shift like "-1" if written as y - 1 = 4x - x^2.
      - xFrom, xTo: domain range strings (e.g. "-3", "3").
      - stepSize: "1" or "0.5".
      - queryY: optional y value to find x for ("" if none).
      - relA, relSignB, relB, relSignC, relC: optional related equation to solve using the graph ("" if none).
      - inequalityMode: 0 (none), 1 (y > 0), 2 (y < 0).

      Return ONLY valid JSON:
      {"a": "2", "signB": "-", "b": "1", "signC": "-", "c": "10", "yShift": "", "xFrom": "-3", "xTo": "3", "stepSize": "1", "queryY": "-5", "relA": "2", "relSignB": "-", "relB": "1", "relSignC": "-", "relC": "6", "inequalityMode": 0}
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
        _aCtrl.text = (jsonMap['a'] ?? '1').toString();
        _signB = (jsonMap['signB'] ?? '+').toString() == '-' ? '-' : '+';
        _bCtrl.text = (jsonMap['b'] ?? '0').toString();
        _signC = (jsonMap['signC'] ?? '+').toString() == '-' ? '-' : '+';
        _cCtrl.text = (jsonMap['c'] ?? '0').toString();
        _yShiftCtrl.text = (jsonMap['yShift'] ?? '').toString();
        _hasYShift = _yShiftCtrl.text.trim().isNotEmpty;
        _xFromCtrl.text = (jsonMap['xFrom'] ?? '-3').toString();
        _xToCtrl.text = (jsonMap['xTo'] ?? '3').toString();
        final String st = (jsonMap['stepSize'] ?? '1').toString();
        _stepSize = st == '0.5' ? '0.5' : '1';
        _qYCtrl.text = (jsonMap['queryY'] ?? '').toString();
        _relACtrl.text = (jsonMap['relA'] ?? '').toString();
        _relSignB = (jsonMap['relSignB'] ?? '+').toString() == '-' ? '-' : '+';
        _relBCtrl.text = (jsonMap['relB'] ?? '').toString();
        _relSignC = (jsonMap['relSignC'] ?? '+').toString() == '-' ? '-' : '+';
        _relCCtrl.text = (jsonMap['relC'] ?? '').toString();
        _inequalityMode =
            ((jsonMap['inequalityMode'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _showExtraQueries = _qYCtrl.text.trim().isNotEmpty ||
            _relACtrl.text.trim().isNotEmpty ||
            _inequalityMode != 0;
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
      _result = QuadraticGraphsLogic.solve(
        aRaw: _aCtrl.text,
        signB: _signB,
        bRaw: _bCtrl.text,
        signC: _signC,
        cRaw: _cCtrl.text,
        yShiftRaw: _hasYShift ? _yShiftCtrl.text : '',
        xFromRaw: _xFromCtrl.text,
        xToRaw: _xToCtrl.text,
        stepSizeRaw: _stepSize,
        queryYRaw: _showExtraQueries ? _qYCtrl.text : '',
        relARaw: _showExtraQueries ? _relACtrl.text : '',
        relSignB: _relSignB,
        relBRaw: _showExtraQueries ? _relBCtrl.text : '',
        relSignC: _relSignC,
        relCRaw: _showExtraQueries ? _relCCtrl.text : '',
        inequalityMode: _showExtraQueries ? _inequalityMode : 0,
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_result != null && _result!.valid) {
        _canvasTransformController.value = Matrix4.identity();
      }
    });
  }

  String _buildLivePreviewLaTeX() {
    final String a = _aCtrl.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(_aCtrl.text.trim());
    final String b = _bCtrl.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(_bCtrl.text.trim());
    final String c = _cCtrl.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(_cCtrl.text.trim());
    final String lhs = (_hasYShift && _yShiftCtrl.text.trim().isNotEmpty)
        ? 'y ${_yShiftCtrl.text.trim().startsWith('-') ? _yShiftCtrl.text.trim() : '+ ${_yShiftCtrl.text.trim()}'}'
        : 'y';
    final String xf =
    _xFromCtrl.text.trim().isEmpty ? '\\square' : _xFromCtrl.text.trim();
    final String xt =
    _xToCtrl.text.trim().isEmpty ? '\\square' : _xToCtrl.text.trim();

    return '$lhs = ${a == '1' ? '' : a}x^2 $_signB ${b == '1' ? '' : b}x $_signC $c \\quad ($xf \\le x \\le $xt)';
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
    const presets = QuadraticGraphsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Quadratic Graph Examples (1-Tap):",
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
                    Icons.show_chart_rounded,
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

  Widget _buildVisualSlotsEditor() {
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
            label: 'Live Quadratic Function Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Generates the full textbook Table of Values + Millimetre Graph Paper!',
          ),
          const SizedBox(height: 14),
          _buildSectionTitle("1. Enter the Quadratic Function Coefficients:"),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: MathSlotBox(
                  controller: _aCtrl,
                  label: 'a (of x²)',
                  hint: '1 or -1',
                  onChanged: () => setState(() {}),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: SignTogglePill(
                  currentSign: _signB,
                  onToggle: (s) => setState(() => _signB = s),
                ),
              ),
              Expanded(
                child: MathSlotBox(
                  controller: _bCtrl,
                  label: 'b (of x)',
                  hint: '2 or 0',
                  onChanged: () => setState(() {}),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: SignTogglePill(
                  currentSign: _signC,
                  onToggle: (s) => setState(() => _signC = s),
                ),
              ),
              Expanded(
                child: MathSlotBox(
                  controller: _cCtrl,
                  label: 'c (Const)',
                  hint: '5 or 10',
                  onChanged: () => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Checkbox(
                value: _hasYShift,
                activeColor: Colors.deepPurple,
                onChanged: (v) {
                  setState(() {
                    _hasYShift = v ?? false;
                    if (!_hasYShift) _yShiftCtrl.clear();
                  });
                },
              ),
              const Expanded(
                child: Text(
                  'WAEC shifted y form (e.g. y − 1 = 4x − x²)',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
            ],
          ),
          if (_hasYShift) ...[
            MathSlotBox(
              controller: _yShiftCtrl,
              label: 'Number added/subtracted next to y (e.g. -1 for y − 1)',
              hint: '-1',
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 10),
          _buildSectionTitle("2. Set the Domain (x-Range) & Table Step Size:"),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: MathSlotBox(
                  controller: _xFromCtrl,
                  label: 'From x =',
                  hint: '-3 or -4',
                  onChanged: () => setState(() {}),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'to',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
              Expanded(
                child: MathSlotBox(
                  controller: _xToCtrl,
                  label: 'To x =',
                  hint: '3 or 4',
                  onChanged: () => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  Text(
                    'Step:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple.shade700,
                    ),
                  ),
                  Row(
                    children: ['1', '0.5'].map((st) {
                      final bool sel = _stepSize == st;
                      return Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            st,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: sel ? Colors.white : Colors.deepPurple,
                            ),
                          ),
                          selected: sel,
                          selectedColor: Colors.deepPurple,
                          backgroundColor: Colors.white,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _stepSize = st),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Checkbox(
                value: _showExtraQueries,
                activeColor: Colors.deepPurple,
                onChanged: (v) =>
                    setState(() => _showExtraQueries = v ?? false),
              ),
              const Expanded(
                child: Text(
                  'Add Extra Graph Questions (Find x at y=k, Related Equation, or y > 0)',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
            ],
          ),
          if (_showExtraQueries) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MathSlotBox(
                    controller: _qYCtrl,
                    label: 'Find x when y = (Optional, e.g. -5)',
                    hint: '-5',
                    onChanged: () => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Solve Related Equation Using Graph (= 0) (Optional):',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple.shade800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: MathSlotBox(
                          controller: _relACtrl,
                          label: 'a₂ (x²)',
                          hint: '2',
                          onChanged: () => setState(() {}),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: SignTogglePill(
                          currentSign: _relSignB,
                          onToggle: (s) => setState(() => _relSignB = s),
                        ),
                      ),
                      Expanded(
                        child: MathSlotBox(
                          controller: _relBCtrl,
                          label: 'b₂ (x)',
                          hint: '1',
                          onChanged: () => setState(() {}),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: SignTogglePill(
                          currentSign: _relSignC,
                          onToggle: (s) => setState(() => _relSignC = s),
                        ),
                      ),
                      Expanded(
                        child: MathSlotBox(
                          controller: _relCCtrl,
                          label: 'c₂',
                          hint: '6',
                          onChanged: () => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Highlight Inequality Region (Optional):',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple.shade800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: [
                      (m: 0, l: 'None'),
                      (m: 1, l: 'y > 0 (Above x-axis)'),
                      (m: 2, l: 'y < 0 (Below x-axis)'),
                    ].map((opt) {
                      final bool sel = _inequalityMode == opt.m;
                      return ChoiceChip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          opt.l,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: sel ? Colors.white : Colors.deepPurple,
                          ),
                        ),
                        selected: sel,
                        selectedColor: Colors.teal.shade700,
                        backgroundColor: Colors.grey.shade100,
                        showCheckmark: false,
                        onSelected: (_) =>
                            setState(() => _inequalityMode = opt.m),
                      );
                    }).toList(),
                  ),
                ],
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
                    "Snap a photo or type any WAEC Quadratic Graph question (including tables & related equations)!",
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
              labelText: "Quadratic Graph Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Draw the graph of y = 2x² - x - 10 for x from -3 to +3. Use your graph to solve 2x² - x - 6 = 0.",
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
                "Extract, Build Table & Plot Graph",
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
          _buildVisualSlotsEditor(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: const Icon(Icons.show_chart_rounded, color: Colors.white),
            label: const Text(
              "Build Table & Plot Quadratic Graph",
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
      QuadGraphCanvasData cd,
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
          Text(
            cd.recommendedScaleNote,
            style: TextStyle(
              fontSize: 12.0,
              fontWeight: FontWeight.bold,
              color: Colors.teal.shade800,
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
                color: const Color(0xFFF3FCFF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.teal.shade400, width: 1.8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CustomPaint(
                  painter: _QuadraticGraphPaperPainter(data: cd),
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

    final QuadGraphCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    const double canvasHeight = 560.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Millimetre Graph Paper:",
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
                        fontSize: 16.5,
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
          "3. Mathematical Workings & Table of Values:",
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
          'Graphs of Quadratic Equations',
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

/// CustomPainter rendering realistic textbook Millimetre Graph Paper with:
/// - Cyan major & minor grid subdivisions
/// - Smooth parabola curve + plotted table coordinates
/// - Axis of symmetry (purple dashed), Vertex (orange), Roots (green)
/// - Optional Related-Equation Line (red dashed) & drop-lines (mirroring Fig. 8.8!)
/// - Optional Inequality x-axis highlight (y > 0 or y < 0)
class _QuadraticGraphPaperPainter extends CustomPainter {
  final QuadGraphCanvasData data;

  const _QuadraticGraphPaperPainter({required this.data});

  void _drawDashed(Canvas canvas, Offset a, Offset b, Paint p) {
    final double dist = (b - a).distance;
    if (dist <= 0) return;
    final Offset dir = (b - a) / dist;
    for (double t = 0; t < dist; t += 8) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + 4.5, dist), p);
    }
  }

  void _drawText(
      Canvas canvas,
      String text,
      Offset pos, {
        double fontSize = 9.5,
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

  double _niceStep(double span, int targetTicks) {
    final double raw = span / math.max(targetTicks, 2);
    final double mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final double norm = raw / mag;
    if (norm <= 1.2) return 1 * mag;
    if (norm <= 2.5) return 2 * mag;
    if (norm <= 6.0) return 5 * mag;
    return 10 * mag;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const double padL = 42.0;
    const double padR = 24.0;
    const double padT = 18.0;
    const double padB = 26.0;

    final double plotW = size.width - padL - padR;
    final double plotH = size.height - padT - padB;
    if (plotW <= 60 || plotH <= 60) return;

    final double xPad = math.max((data.xMax - data.xMin) * 0.12, 0.6);
    final double viewXMin = math.min(data.xMin, 0.0) - xPad;
    final double viewXMax = math.max(data.xMax, 0.0) + xPad;

    final List<double> ys = [
      0.0,
      data.vertexY,
      ...data.tablePoints.map((p) => p.y),
      if (data.queryY != null) data.queryY!,
      if (data.hasRelatedLine) data.relLineK,
    ];
    double yMin = ys.reduce(math.min);
    double yMax = ys.reduce(math.max);
    final double ySpan = math.max(yMax - yMin, 6.0);
    yMin -= ySpan * 0.12;
    yMax += ySpan * 0.12;

    Offset toCanvas(double x, double y) => Offset(
      padL + ((x - viewXMin) / (viewXMax - viewXMin)) * plotW,
      padT + (1.0 - ((y - yMin) / (yMax - yMin))) * plotH,
    );

    final Rect plotRect = Rect.fromLTWH(padL, padT, plotW, plotH);
    canvas.save();
    canvas.clipRect(plotRect);

    // Millimetre Grid (Major + 5x5 Minor Cyan Lines)
    final double xStep = _niceStep(viewXMax - viewXMin, 8);
    final double yStep = _niceStep(yMax - yMin, 8);

    final Paint minorPaint = Paint()
      ..color = Colors.cyan.shade100.withOpacity(0.65)
      ..strokeWidth = 0.6;
    final Paint majorPaint = Paint()
      ..color = Colors.cyan.shade300.withOpacity(0.85)
      ..strokeWidth = 1.1;

    final double firstX = (viewXMin / xStep).floor() * xStep;
    for (double gx = firstX; gx <= viewXMax + xStep; gx += xStep) {
      for (int m = 1; m < 5; m++) {
        final double mx = gx + (xStep * m / 5.0);
        final double px = toCanvas(mx, 0).dx;
        canvas.drawLine(Offset(px, padT), Offset(px, padT + plotH), minorPaint);
      }
      final double px = toCanvas(gx, 0).dx;
      canvas.drawLine(Offset(px, padT), Offset(px, padT + plotH), majorPaint);
    }

    final double firstY = (yMin / yStep).floor() * yStep;
    for (double gy = firstY; gy <= yMax + yStep; gy += yStep) {
      for (int m = 1; m < 5; m++) {
        final double my = gy + (yStep * m / 5.0);
        final double py = toCanvas(0, my).dy;
        canvas.drawLine(Offset(padL, py), Offset(padL + plotW, py), minorPaint);
      }
      final double py = toCanvas(0, gy).dy;
      canvas.drawLine(Offset(padL, py), Offset(padL + plotW, py), majorPaint);
    }

    // Optional Inequality Shading along x-axis
    if (data.inequalityMode != 0) {
      final bool wantPos = data.inequalityMode == 1;
      final double zeroY = toCanvas(0, 0).dy;
      final Paint shadePaint = Paint()
        ..color = Colors.teal.withOpacity(0.28)
        ..strokeWidth = 8.0;
      const int segs = 120;
      for (int i = 0; i < segs; i++) {
        final double x1 = viewXMin + (viewXMax - viewXMin) * i / segs;
        final double x2 = viewXMin + (viewXMax - viewXMin) * (i + 1) / segs;
        final double xm = (x1 + x2) / 2;
        final double ym = data.a * xm * xm + data.b * xm + data.c;
        if ((wantPos && ym > 0) || (!wantPos && ym < 0)) {
          canvas.drawLine(
            Offset(toCanvas(x1, 0).dx, zeroY),
            Offset(toCanvas(x2, 0).dx, zeroY),
            shadePaint,
          );
        }
      }
    }

    // Coordinate Axes (x = 0 and y = 0)
    final double originX = toCanvas(0, 0).dx.clamp(padL, padL + plotW);
    final double originY = toCanvas(0, 0).dy.clamp(padT, padT + plotH);
    final Paint axisPaint = Paint()
      ..color = Colors.black87
      ..strokeWidth = 2.0;
    canvas.drawLine(Offset(padL, originY), Offset(padL + plotW, originY), axisPaint);
    canvas.drawLine(Offset(originX, padT), Offset(originX, padT + plotH), axisPaint);

    // Axis of Symmetry (Vertical Purple Dashed Line)
    final double symPx = toCanvas(data.axisOfSymmetry, 0).dx;
    _drawDashed(
      canvas,
      Offset(symPx, padT),
      Offset(symPx, padT + plotH),
      Paint()
        ..color = Colors.purple.shade400
        ..strokeWidth = 1.5,
    );

    // Smooth Parabola Curve (over the user's table domain [xMin, xMax])
    final Path curvePath = Path();
    const int steps = 160;
    for (int i = 0; i <= steps; i++) {
      final double x = data.xMin + (data.xMax - data.xMin) * i / steps;
      final double y = data.a * x * x + data.b * x + data.c;
      final Offset pt = toCanvas(x, y);
      if (i == 0) {
        curvePath.moveTo(pt.dx, pt.dy);
      } else {
        curvePath.lineTo(pt.dx, pt.dy);
      }
    }
    canvas.drawPath(
      curvePath,
      Paint()
        ..color = Colors.deepPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8,
    );

    // Plot Table Points as crisp dots
    final Paint dotPaint = Paint()..color = Colors.deepPurple.shade900;
    for (final pt in data.tablePoints) {
      canvas.drawCircle(toCanvas(pt.x, pt.y), 3.6, dotPaint);
    }

    // Optional y = queryY horizontal blue dashed line + vertical drops
    if (data.queryY != null) {
      final double qyPx = toCanvas(0, data.queryY!).dy;
      final Paint blueDash = Paint()
        ..color = Colors.blue.shade700
        ..strokeWidth = 1.6;
      _drawDashed(canvas, Offset(padL, qyPx), Offset(padL + plotW, qyPx), blueDash);
      for (final double rx in data.queryYIntersections) {
        final Offset hit = toCanvas(rx, data.queryY!);
        _drawDashed(canvas, hit, Offset(hit.dx, originY), blueDash);
        canvas.drawCircle(hit, 4.5, Paint()..color = Colors.blue.shade800);
      }
    }

    // Optional Related-Equation Line (Red Dashed, mirroring Textbook Fig. 8.8!)
    if (data.hasRelatedLine) {
      final Paint redDash = Paint()
        ..color = Colors.red.shade700
        ..strokeWidth = 1.9;
      final Offset pStart =
      toCanvas(viewXMin, data.relLineM * viewXMin + data.relLineK);
      final Offset pEnd =
      toCanvas(viewXMax, data.relLineM * viewXMax + data.relLineK);
      _drawDashed(canvas, pStart, pEnd, redDash);
      for (final hit in data.relIntersections) {
        final Offset pt = toCanvas(hit.x, hit.y);
        _drawDashed(canvas, pt, Offset(pt.dx, originY), redDash);
        canvas.drawCircle(pt, 5.2, Paint()..color = Colors.red.shade800);
        canvas.drawCircle(pt, 2.2, Paint()..color = Colors.white);
      }
      _drawText(
        canvas,
        data.relLineLabelPlain,
        Offset(
          padL + plotW - 6,
          (toCanvas(viewXMax, data.relLineM * viewXMax + data.relLineK).dy - 12)
              .clamp(padT + 10, padT + plotH - 16),
        ),
        fontSize: 10.0,
        color: Colors.red.shade900,
        alignRight: true,
      );
    }

    // Highlight Vertex (Orange)
    final Offset vPt = toCanvas(data.axisOfSymmetry, data.vertexY);
    canvas.drawCircle(vPt, 5.8, Paint()..color = Colors.deepOrange);
    canvas.drawCircle(vPt, 2.4, Paint()..color = Colors.white);

    // Highlight Roots on x-axis (Green)
    for (final double r in data.roots) {
      final Offset rPt = toCanvas(r, 0);
      canvas.drawCircle(rPt, 5.2, Paint()..color = Colors.green.shade700);
      canvas.drawCircle(rPt, 2.0, Paint()..color = Colors.white);
    }

    canvas.restore();

    // Axis Tick Labels (Drawn Outside Clip so never cut off!)
    for (double gx = firstX; gx <= viewXMax + 1e-6; gx += xStep) {
      if (gx < viewXMin || gx > viewXMax) continue;
      final double px = toCanvas(gx, 0).dx;
      final String lbl =
      (gx - gx.roundToDouble()).abs() < 1e-6 ? '${gx.round()}' : gx.toStringAsFixed(1);
      _drawText(
        canvas,
        lbl,
        Offset(px, padT + plotH + 6),
        fontSize: 9.0,
        centerX: true,
      );
    }
    for (double gy = firstY; gy <= yMax + 1e-6; gy += yStep) {
      if (gy < yMin || gy > yMax) continue;
      final double py = toCanvas(0, gy).dy;
      final String lbl =
      (gy - gy.roundToDouble()).abs() < 1e-6 ? '${gy.round()}' : gy.toStringAsFixed(1);
      _drawText(
        canvas,
        lbl,
        Offset(padL - 5, py),
        fontSize: 9.0,
        alignRight: true,
        centerY: true,
      );
    }

    _drawText(
      canvas,
      'y',
      Offset(originX + 6, padT - 14),
      fontSize: 11.5,
      color: Colors.deepPurple.shade900,
    );
    _drawText(
      canvas,
      'x',
      Offset(padL + plotW + 6, originY),
      fontSize: 11.5,
      color: Colors.deepPurple.shade900,
      centerY: true,
    );
  }

  @override
  bool shouldRepaint(covariant _QuadraticGraphPaperPainter oldDelegate) => true;
}