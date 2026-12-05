import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'number_base_equations_logic.dart';
import 'number_base_equations_models.dart';

class NumberBaseEquationsScreen extends StatefulWidget {
  const NumberBaseEquationsScreen({super.key});

  @override
  State<NumberBaseEquationsScreen> createState() =>
      _NumberBaseEquationsScreenState();
}

class _NumberBaseEquationsScreenState extends State<NumberBaseEquationsScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _eqMode = 0; // 0: Unknown Base x, 1: Missing Digit x, 2: Linear in Base b, 3: Simultaneous in Base b
  int _base1 = 5; // Mode 1 LHS base OR Mode 2/3 working base b
  int _base2 = 10; // Mode 0/1 RHS base
  bool _coeffsInBaseB = false; // Mode 2/3 toggle
  bool _isSubtractOp = false; // Mode 0/2 ± toggle

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();
  final TextEditingController _p4Ctrl = TextEditingController();
  final TextEditingController _p5Ctrl = TextEditingController();
  final TextEditingController _p6Ctrl = TextEditingController();

  BaseEquationResult? _result;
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
    _p5Ctrl.dispose();
    _p6Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _p4Ctrl.clear();
    _p5Ctrl.clear();
    _p6Ctrl.clear();
  }

  void _applyPreset(BaseEquationPreset p) {
    setState(() {
      _eqMode = p.eqMode;
      _base1 = p.base1;
      _base2 = p.base2;
      _coeffsInBaseB = p.coeffsInBaseB;
      _isSubtractOp = p.isSubtractOp;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
      _p4Ctrl.text = p.p4;
      _p5Ctrl.text = p.p5;
      _p6Ctrl.text = p.p6;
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
            'Please enter a number base equation or upload a photo.',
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
      You are a strict JSON extractor for SS1 Number Base Systems — Number Base Equations.
      Choose eqMode:
      - eqMode 0 (Find Unknown Base x, e.g. "132_x = 42_10", "124_x = 232_5", "23_x + 14_x = 25_10", "1011_x = 31_10"):
        * p1 = first LHS numeral in base x, p2 = optional second LHS numeral in base x (empty if single term),
          isSubtractOp = true if p1 - p2 else false, p3 = RHS numeral, base2 = RHS base (default 10).
      - eqMode 1 (Find Missing Digit x inside a numeral, e.g. "2x3_5 = 68_10" or "1x01_2 = 13_10"):
        * p1 = numeral pattern with lowercase "x" (e.g. "2x3"), base1 = LHS base, p2 = RHS numeral, base2 = RHS base (default 10).
      - eqMode 2 (Linear Equation in Base b: a*x ± c_b = d_b):
        * p1 = coeff a, p2 = constant c (in base1), p3 = RHS d (in base1), base1 = equation base b (e.g. 2 or 5),
          isSubtractOp = true if minus else false, coeffsInBaseB = true if coeff a is also in base b else false.
      - eqMode 3 (Simultaneous Equations in Base b: a1*x + b1*y = c1_b and a2*x + b2*y = c2_b):
        * p1=a1, p2=b1, p3=c1, p4=a2, p5=b2, p6=c2, base1 = base b, coeffsInBaseB = true if a1,b1,a2,b2 are also in base b else false.

      Return ONLY valid JSON:
      {"eqMode": 0, "base1": 5, "base2": 10, "coeffsInBaseB": false, "isSubtractOp": false, "p1": "132", "p2": "", "p3": "42", "p4": "", "p5": "", "p6": ""}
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

      final int mode = ((jsonMap['eqMode'] as num?)?.toInt() ?? 0).clamp(0, 3);
      final int b1 = (jsonMap['base1'] as num?)?.toInt() ?? 5;
      final int b2 = (jsonMap['base2'] as num?)?.toInt() ?? 10;

      setState(() {
        _eqMode = mode;
        _base1 = NumberBaseEquationsLogic.supportedBases.contains(b1) && b1 != 10
            ? b1
            : 5;
        _base2 = NumberBaseEquationsLogic.supportedBases.contains(b2) ? b2 : 10;
        _coeffsInBaseB = (jsonMap['coeffsInBaseB'] as bool?) ?? false;
        _isSubtractOp = (jsonMap['isSubtractOp'] as bool?) ?? false;
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _p4Ctrl.text = (jsonMap['p4'] ?? '').toString();
        _p5Ctrl.text = (jsonMap['p5'] ?? '').toString();
        _p6Ctrl.text = (jsonMap['p6'] ?? '').toString();
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Equation Builder.',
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
    final res = NumberBaseEquationsLogic.solve(
      eqMode: _eqMode,
      base1: _base1,
      base2: _base2,
      coeffsInBaseB: _coeffsInBaseB,
      isSubtractOp: _isSubtractOp,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      p4Raw: _p4Ctrl.text,
      p5Raw: _p5Ctrl.text,
      p6Raw: _p6Ctrl.text,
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

    switch (_eqMode) {
      case 0:
        final String t1 = '${s(_p1Ctrl)}_x';
        final String t2 = _p2Ctrl.text.trim().isEmpty
            ? ''
            : ' ${_isSubtractOp ? "-" : "+"} ${s(_p2Ctrl)}_x';
        return '$t1$t2 = ${s(_p3Ctrl)}_{$_base2} \\implies x = ?';
      case 1:
        return '${s(_p1Ctrl, fb: "2x3")}_{$_base1} = ${s(_p2Ctrl)}_{$_base2} \\implies x = ?';
      case 2:
        final String aTex = _coeffsInBaseB
            ? '${s(_p1Ctrl, fb: "1")}_{$_base1}x'
            : '${s(_p1Ctrl, fb: "1")}x';
        return '$aTex ${_isSubtractOp ? "-" : "+"} ${s(_p2Ctrl)}_{$_base1} = ${s(_p3Ctrl)}_{$_base1}';
      default:
        return '${s(_p1Ctrl, fb: "a_1")}x + ${s(_p2Ctrl, fb: "b_1")}y = ${s(_p3Ctrl)}_{$_base1}, \\quad ${s(_p4Ctrl, fb: "a_2")}x + ${s(_p5Ctrl, fb: "b_2")}y = ${s(_p6Ctrl)}_{$_base1}';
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
    const presets = NumberBaseEquationsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1, WAEC & JAMB Number Base Equation Examples (1-Tap):",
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
                    p.eqMode == 3
                        ? Icons.grid_view_rounded
                        : Icons.functions_rounded,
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
      (id: 0, title: 'Unknown Base x', sub: 'Linear, Quad\n& Cubic Base x'),
      (id: 1, title: 'Missing Digit', sub: 'Find Digit x\nin 2x3₅ = 68₁₀'),
      (id: 2, title: 'Linear Base b', sub: 'Solve ax ± c = d\nin Base b'),
      (id: 3, title: 'Simultaneous', sub: '2×2 System in\nNumber Bases'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Number Base Equation Type:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _eqMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _eqMode = m.id;
                      _isSubtractOp = false;
                      _coeffsInBaseB = false;
                      if (m.id == 0 || m.id == 1) _base2 = 10;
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

  Widget _buildBaseChips({
    required String title,
    required int selectedBase,
    required List<int> bases,
    required Color activeColor,
    required ValueChanged<int> onPick,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(title),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: bases.map((b) {
            final bool sel = selectedBase == b;
            return ChoiceChip(
              visualDensity: VisualDensity.compact,
              label: Text(
                'Base $b',
                style: TextStyle(
                  fontSize: 11.2,
                  fontWeight: FontWeight.bold,
                  color: sel ? Colors.white : Colors.deepPurple,
                ),
              ),
              selected: sel,
              selectedColor: activeColor,
              backgroundColor: Colors.white,
              showCheckmark: false,
              onSelected: (_) => onPick(b),
            );
          }).toList(),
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

    final List<int> nonBase10 = NumberBaseEquationsLogic.supportedBases
        .where((b) => b != 10)
        .toList();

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
            label: 'Live Number Base Equation Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote: _eqMode == 0
                ? 'Leave the 2nd Base-x term blank for single-term equations like 132ₓ = 42₁₀.'
                : (_eqMode == 1
                ? 'Use lowercase "x" for the missing digit (e.g. 2x3 or x24).'
                : 'Every Base-b term is converted cleanly to Base 10 before solving!'),
          ),
          const SizedBox(height: 12),

          if (_eqMode == 0) ...[
            Row(
              children: [
                Expanded(
                  child: slot(_p1Ctrl, 'LHS 1 (Base x)', 'e.g. 132 or 124'),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: slot(_p2Ctrl, 'LHS 2 (Optional)', 'e.g. 14'),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: slot(_p3Ctrl, 'RHS (Base $_base2)', 'e.g. 42 or 232'),
                ),
              ],
            ),
            if (_p2Ctrl.text.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'LHS Operation:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12.2,
                      color: Colors.deepPurple,
                    ),
                  ),
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      '+ (Add)',
                      style: TextStyle(
                        fontSize: 11.4,
                        fontWeight: FontWeight.bold,
                        color: !_isSubtractOp ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: !_isSubtractOp,
                    selectedColor: Colors.teal.shade700,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _isSubtractOp = false),
                  ),
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      '− (Subtract)',
                      style: TextStyle(
                        fontSize: 11.4,
                        fontWeight: FontWeight.bold,
                        color: _isSubtractOp ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: _isSubtractOp,
                    selectedColor: Colors.deepOrange.shade700,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _isSubtractOp = true),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            _buildBaseChips(
              title: '2. Choose Right-Hand Side Base:',
              selectedBase: _base2,
              bases: NumberBaseEquationsLogic.supportedBases,
              activeColor: Colors.teal.shade700,
              onPick: (b) => setState(() => _base2 = b),
            ),
          ] else if (_eqMode == 1) ...[
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    'Numeral Pattern (Base $_base1)',
                    'e.g. 2x3 or 1x01',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p2Ctrl, 'RHS Value (Base $_base2)', 'e.g. 68'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildBaseChips(
              title: '2. Choose Left-Hand Side Base:',
              selectedBase: _base1,
              bases: nonBase10,
              activeColor: Colors.deepPurple,
              onPick: (b) => setState(() => _base1 = b),
            ),
            const SizedBox(height: 10),
            _buildBaseChips(
              title: '3. Choose Right-Hand Side Base:',
              selectedBase: _base2,
              bases: NumberBaseEquationsLogic.supportedBases,
              activeColor: Colors.teal.shade700,
              onPick: (b) => setState(() => _base2 = b),
            ),
          ] else if (_eqMode == 2) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    '+ (a·x + c = d)',
                    style: TextStyle(
                      fontSize: 11.4,
                      fontWeight: FontWeight.bold,
                      color: !_isSubtractOp ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: !_isSubtractOp,
                  selectedColor: Colors.teal.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _isSubtractOp = false),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    '− (a·x − c = d)',
                    style: TextStyle(
                      fontSize: 11.4,
                      fontWeight: FontWeight.bold,
                      color: _isSubtractOp ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _isSubtractOp,
                  selectedColor: Colors.deepOrange.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _isSubtractOp = true),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    _coeffsInBaseB ? 'Coeff a in Base $_base1' : 'Coeff a in Base 10',
                    style: TextStyle(
                      fontSize: 11.4,
                      fontWeight: FontWeight.bold,
                      color: _coeffsInBaseB ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _coeffsInBaseB,
                  selectedColor: Colors.deepPurple,
                  showCheckmark: false,
                  onSelected: (_) =>
                      setState(() => _coeffsInBaseB = !_coeffsInBaseB),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'Coeff a', 'e.g. 1 or 2')),
                const SizedBox(width: 6),
                Expanded(
                    child: slot(_p2Ctrl, 'c (Base $_base1)', 'e.g. 101')),
                const SizedBox(width: 6),
                Expanded(
                    child: slot(_p3Ctrl, 'd (Base $_base1)', 'e.g. 1110')),
              ],
            ),
            const SizedBox(height: 12),
            _buildBaseChips(
              title: '2. Choose Equation Base (b):',
              selectedBase: _base1,
              bases: nonBase10,
              activeColor: Colors.deepPurple,
              onPick: (b) => setState(() => _base1 = b),
            ),
          ] else ...[
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Coeffs in Base 10, RHS in Base $_base1',
                    style: TextStyle(
                      fontSize: 11.3,
                      fontWeight: FontWeight.bold,
                      color: !_coeffsInBaseB ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: !_coeffsInBaseB,
                  selectedColor: Colors.teal.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _coeffsInBaseB = false),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'All Numbers in Base $_base1',
                    style: TextStyle(
                      fontSize: 11.3,
                      fontWeight: FontWeight.bold,
                      color: _coeffsInBaseB ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _coeffsInBaseB,
                  selectedColor: Colors.deepPurple,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _coeffsInBaseB = true),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Equation (1):  a₁x + b₁y = c₁',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12.2,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'a₁', 'e.g. 2')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p2Ctrl, 'b₁', 'e.g. 1')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p3Ctrl, 'c₁ (Base $_base1)', 'e.g. 1101')),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Equation (2):  a₂x + b₂y = c₂',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12.2,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(child: slot(_p4Ctrl, 'a₂', 'e.g. 1')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p5Ctrl, 'b₂', 'e.g. -1')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p6Ctrl, 'c₂ (Base $_base1)', 'e.g. 100')),
              ],
            ),
            const SizedBox(height: 12),
            _buildBaseChips(
              title: '2. Choose System Base (b):',
              selectedBase: _base1,
              bases: nonBase10,
              activeColor: Colors.deepPurple,
              onPick: (b) => setState(() => _base1 = b),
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
                  "⚖️ Equation Builder",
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
                    "Snap a photo or type any WAEC/JAMB number base equation (unknown base x, missing digit like 2x3₅ = 68₁₀, linear, or simultaneous equations)!",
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
              labelText: "Number Base Equation Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Find the base x if 132ₓ = 42₁₀, or solve simultaneously 2x + y = 1101₂ and x − y = 100₂.",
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
                "Extract & Solve Equation Step-by-Step",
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
            icon: const Icon(Icons.functions_rounded, color: Colors.white),
            label: const Text(
              "Solve Number Base Equation Step-by-Step",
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

  Widget _buildPlaybackControlBar(BaseEquationResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final BaseEquationStep activeInfo =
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
                        ? '**Interactive Equation & Root-Validity Board Shown!** Tap **Step 1** or any step card below to spotlight each stage.'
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
      BaseEquationCanvasData cd,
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
                  painter: _NumberBaseEquationBoardPainter(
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

    final BaseEquationCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 700.0);
    const double canvasHeight = 510.0;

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
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Equation & Root-Validity Visualizer:",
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
          "2. Verified Number Base Equation Answers:",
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
        ..._result!.steps.map((BaseEquationStep st) {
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
                            : '⚖️ ${st.ruleUsed}',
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
          'Number Base Equations',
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

/// Interactive Number Base Equation Board CustomPainter!
/// - Mode 0: Draws superscript x-power tiles + Root-Validity Number Line (Red
///           forbidden zone `x <= maxDigit`, crossed-out rejected root, glowing
///           green valid base `x`)!
/// - Mode 1: Draws Place-Value Slot Tiles with mystery `x` box + Valid Digit
///           Window bar (`[minD .. base-1]`)!
/// - Mode 2 & 3: Draws a crisp 3-Stage Base-10 Balance & Verification Checkboard!
class _NumberBaseEquationBoardPainter extends CustomPainter {
  final BaseEquationCanvasData data;
  final int highlightStep;

  const _NumberBaseEquationBoardPainter({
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

  void _drawSlotStrip(
      Canvas canvas,
      Rect bounds, {
        required bool setupHot,
        required bool solvedHot,
        required String header,
      }) {
    final slots = data.digitSlots;
    if (slots.isEmpty) return;

    _drawText(
      canvas,
      header,
      Offset(bounds.center.dx, bounds.top + 14),
      fontSize: 10.8,
      color: Colors.deepPurple.shade900,
    );

    final int n = slots.length;
    const double gap = 10.0;
    final double tileW = math.min(72.0, (bounds.width - 40 - gap * (n - 1)) / n);
    final double totalW = n * tileW + (n - 1) * gap;
    final double startX = bounds.center.dx - totalW / 2;

    final double tagY = bounds.top + 38.0;
    final double boxY = bounds.top + 68.0;
    final double pvY = bounds.top + 96.0;

    for (int i = 0; i < n; i++) {
      final sl = slots[i];
      final double cx = startX + i * (tileW + gap) + tileW / 2;

      _drawText(
        canvas,
        sl.placeValueText,
        Offset(cx, tagY),
        fontSize: 10.0,
        color: setupHot ? Colors.deepOrange.shade900 : Colors.teal.shade900,
        pillBg: true,
        pillColor: setupHot ? Colors.amber.shade100 : Colors.teal.shade50,
      );

      final Rect box = Rect.fromCenter(
        center: Offset(cx, boxY),
        width: math.min(tileW - 2, 50.0),
        height: 30.0,
      );
      final bool isUnk = sl.isUnknown;
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(7)),
        Paint()
          ..color = isUnk
              ? (solvedHot ? Colors.green.shade100 : Colors.amber.shade100)
              : Colors.deepPurple.shade50,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(7)),
        Paint()
          ..color = isUnk
              ? (solvedHot ? Colors.green.shade800 : Colors.deepOrange)
              : Colors.deepPurple.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = isUnk ? 2.2 : 1.5,
      );

      final String label = isUnk && sl.solvedValue != null
          ? 'x=${sl.solvedValue}'
          : sl.symbol;
      _drawText(
        canvas,
        label,
        box.center,
        fontSize: isUnk ? 11.4 : 13.0,
        color: isUnk
            ? (solvedHot ? Colors.green.shade900 : Colors.deepOrange.shade900)
            : Colors.deepPurple.shade900,
      );

      _drawText(
        canvas,
        'pos ${sl.powerIndex}',
        Offset(cx, pvY),
        fontSize: 8.8,
        color: Colors.blueGrey.shade700,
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

    final bool setupHot = highlightStep != -1 &&
        data.setupHighlightSteps.contains(highlightStep);
    final bool solveHot = highlightStep != -1 &&
        data.solveHighlightSteps.contains(highlightStep);
    final bool validHot = highlightStep != -1 &&
        data.validityHighlightSteps.contains(highlightStep);
    final bool verifyHot = highlightStep != -1 &&
        data.verifyHighlightSteps.contains(highlightStep);

    switch (data.visualKind) {
    // =======================================================================
    // MODE 0: UNKNOWN BASE x + ROOT-VALIDITY NUMBER LINE
    // =======================================================================
      case BaseEquationVisualKind.unknownBaseValidityBoard:
        final double midY = size.height * 0.50;
        _drawSlotStrip(
          canvas,
          Rect.fromLTWH(10, 4, size.width - 20, midY - 6),
          setupHot: setupHot,
          solvedHot: verifyHot,
          header: 'Equation: ${data.equationPlainText}',
        );

        canvas.drawLine(
          Offset(20, midY),
          Offset(size.width - 20, midY),
          Paint()
            ..color = Colors.deepPurple.shade100
            ..strokeWidth = 1.4,
        );

        // Root-Validity Number Line (Forbidden Red Zone vs. Valid Green Zone)
        _drawText(
          canvas,
          'Base Validity Number Line (Valid Base MUST Satisfy x ≥ ${data.minAllowedBase})',
          Offset(size.width / 2, midY + 18),
          fontSize: 10.6,
          color: validHot ? Colors.deepOrange.shade900 : Colors.deepPurple.shade900,
        );

        final double lineY = midY + 58;
        final double xL = 48.0;
        final double xR = size.width - 48.0;

        final double minScale = math.min(
          (data.rejectedRoot ?? -2.0) - 2.0,
          -2.0,
        );
        final double maxScale = math.max(
          (data.solvedBaseX ?? 8).toDouble() + 3.0,
          data.minAllowedBase + 4.0,
        );
        double mapX(double v) =>
            xL + ((v - minScale) / (maxScale - minScale)) * (xR - xL);

        final double cutX = mapX(data.minAllowedBase - 0.5);

        // Shaded red forbidden band (x <= maxDigit) & green valid band (x >= minAllowedBase)
        canvas.drawRect(
          Rect.fromLTRB(xL, lineY - 12, cutX, lineY + 12),
          Paint()..color = Colors.red.withAlpha(32),
        );
        canvas.drawRect(
          Rect.fromLTRB(cutX, lineY - 12, xR, lineY + 12),
          Paint()..color = Colors.green.withAlpha(32),
        );

        // Main axis line
        canvas.drawLine(
          Offset(xL, lineY),
          Offset(xR, lineY),
          Paint()
            ..color = Colors.blueGrey.shade800
            ..strokeWidth = 2.0,
        );
        // Cutoff vertical divider
        canvas.drawLine(
          Offset(cutX, lineY - 16),
          Offset(cutX, lineY + 16),
          Paint()
            ..color = Colors.red.shade700
            ..strokeWidth = 2.0,
        );

        _drawText(
          canvas,
          'Forbidden (x ≤ ${data.maxDigitFound})',
          Offset((xL + cutX) / 2, lineY + 24),
          fontSize: 9.4,
          color: Colors.red.shade800,
        );
        _drawText(
          canvas,
          'Valid Base Zone (x ≥ ${data.minAllowedBase})',
          Offset((cutX + xR) / 2, lineY + 24),
          fontSize: 9.4,
          color: Colors.green.shade800,
        );

        // Plot Rejected Root (Red Crossed Dot)
        if (data.rejectedRoot != null) {
          final double rx = mapX(data.rejectedRoot!).clamp(xL + 16, xR - 16);
          canvas.drawCircle(Offset(rx, lineY), 6.0, Paint()..color = Colors.red.shade700);
          final String rLbl =
          (data.rejectedRoot! - data.rejectedRoot!.round()).abs() < 1e-9
              ? 'Rejected x=${data.rejectedRoot!.round()}'
              : 'Rejected x=${data.rejectedRoot!.toStringAsFixed(1)}';
          _drawText(
            canvas,
            rLbl,
            Offset(rx, lineY - 22),
            fontSize: 9.4,
            color: Colors.red.shade900,
            pillBg: true,
            pillColor: Colors.red.shade50,
          );
        }

        // Plot Valid Solved Base x (Glowing Emerald Dot)
        if (data.solvedBaseX != null) {
          final double sx = mapX(data.solvedBaseX!.toDouble()).clamp(xL + 16, xR - 16);
          canvas.drawCircle(
            Offset(sx, lineY),
            10.5,
            Paint()..color = Colors.green.withAlpha(70),
          );
          canvas.drawCircle(Offset(sx, lineY), 6.5, Paint()..color = Colors.green.shade800);
          _drawText(
            canvas,
            'Valid Base x = ${data.solvedBaseX} ✓',
            Offset(sx, lineY - 22),
            fontSize: 10.2,
            color: Colors.green.shade900,
            pillBg: true,
            pillColor: Colors.green.shade100,
          );
        }
        break;

    // =======================================================================
    // MODE 1: MISSING DIGIT SLOT BOARD + VALID DIGIT WINDOW
    // =======================================================================
      case BaseEquationVisualKind.missingDigitSlotBoard:
        final double midY = size.height * 0.56;
        _drawSlotStrip(
          canvas,
          Rect.fromLTWH(10, 4, size.width - 20, midY - 6),
          setupHot: setupHot,
          solvedHot: solveHot,
          header: 'Base-${data.workBase} Place-Value Slots  (${data.equationPlainText})',
        );

        canvas.drawLine(
          Offset(20, midY),
          Offset(size.width - 20, midY),
          Paint()
            ..color = Colors.deepPurple.shade100
            ..strokeWidth = 1.4,
        );

        _drawText(
          canvas,
          'Valid Digit Window in Base ${data.workBase} (${data.minAllowedDigit} ≤ x ≤ ${data.maxAllowedDigit})',
          Offset(size.width / 2, midY + 18),
          fontSize: 10.6,
          color: Colors.deepPurple.shade900,
        );

        // Draw discrete digit bubbles from 0 to workBase - 1
        final int count = data.workBase;
        final double bubbleW = math.min(34.0, (size.width - 56) / math.max(count, 1));
        final double totalBW = count * bubbleW;
        final double startBX = size.width / 2 - totalBW / 2;
        final double by = midY + 52;

        for (int d = 0; d < count; d++) {
          final double cx = startBX + (d + 0.5) * bubbleW;
          final bool forbiddenLead = d < data.minAllowedDigit;
          final bool isSolved = d == data.solvedDigitX;
          canvas.drawCircle(
            Offset(cx, by),
            isSolved ? 14.0 : 11.5,
            Paint()
              ..color = isSolved
                  ? Colors.green.shade700
                  : (forbiddenLead ? Colors.red.shade100 : Colors.deepPurple.shade50),
          );
          _drawText(
            canvas,
            d < 10 ? '$d' : String.fromCharCode(55 + d),
            Offset(cx, by),
            fontSize: isSolved ? 11.4 : 10.0,
            color: isSolved
                ? Colors.white
                : (forbiddenLead ? Colors.red.shade700 : Colors.deepPurple.shade900),
          );
        }
        break;

    // =======================================================================
    // MODES 2 & 3: BALANCE & VERIFICATION CHECKBOARD
    // =======================================================================
      case BaseEquationVisualKind.linearBalanceBoard:
      case BaseEquationVisualKind.simultaneousCheckBoard:
        final double cx = size.width / 2;
        void drawStageBox(
            double topY,
            double h,
            String tag,
            String line1,
            String line2,
            Color borderCol,
            Color bgCol,
            ) {
          final Rect r = Rect.fromLTWH(28, topY, size.width - 56, h);
          canvas.drawRRect(
            RRect.fromRectAndRadius(r, const Radius.circular(9)),
            Paint()..color = bgCol,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(r, const Radius.circular(9)),
            Paint()
              ..color = borderCol
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.8,
          );
          _drawText(canvas, tag, Offset(cx, topY + 13),
              fontSize: 9.8, color: borderCol);
          _drawText(canvas, line1, Offset(cx, topY + (line2.isEmpty ? 34 : 31)),
              fontSize: 11.2, color: Colors.black87);
          if (line2.isNotEmpty) {
            _drawText(canvas, line2, Offset(cx, topY + 49),
                fontSize: 11.0, color: Colors.black87);
          }
        }

        final bool isSim =
            data.visualKind == BaseEquationVisualKind.simultaneousCheckBoard;
        drawStageBox(
          14,
          isSim ? 64 : 52,
          'Stage 1: Base-${data.workBase} → Base-10 System',
          data.lhsEquationLine1,
          isSim ? data.lhsEquationLine2 : '',
          setupHot ? Colors.deepOrange : Colors.deepPurple.shade700,
          setupHot ? Colors.amber.shade50 : Colors.deepPurple.shade50,
        );

        drawStageBox(
          isSim ? 90 : 80,
          56,
          'Stage 2: Solved Values (Base 10 & Base ${data.workBase})',
          data.base10SummaryLine,
          data.baseBSummaryLine,
          solveHot ? Colors.deepOrange : Colors.teal.shade800,
          solveHot ? Colors.amber.shade50 : Colors.teal.shade50,
        );

        drawStageBox(
          isSim ? 158 : 150,
          48,
          'Stage 3: Back-Substitution Verification',
          data.verificationLine,
          '',
          verifyHot ? Colors.deepOrange : Colors.green.shade800,
          verifyHot ? Colors.amber.shade50 : Colors.green.shade50,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _NumberBaseEquationBoardPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}