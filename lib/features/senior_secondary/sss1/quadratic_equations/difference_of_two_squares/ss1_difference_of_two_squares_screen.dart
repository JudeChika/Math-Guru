import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'ss1_difference_of_two_squares_logic.dart';
import 'ss1_difference_of_two_squares_models.dart';

class Ss1DifferenceOfTwoSquaresScreen extends StatefulWidget {
  const Ss1DifferenceOfTwoSquaresScreen({super.key});

  @override
  State<Ss1DifferenceOfTwoSquaresScreen> createState() =>
      _Ss1DifferenceOfTwoSquaresScreenState();
}

class _Ss1DifferenceOfTwoSquaresScreenState
    extends State<Ss1DifferenceOfTwoSquaresScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Builder
  bool _isEquation = false;
  bool _isLhsEqualsRhs = false;
  int _shapeType = 0;
  // 0: Standard Square − Square (a·v₁² − b·v₂²)
  // 1: Bracket First ((p·v₁ ± q·v₂)² − K)
  // 2: Constant First (K − (p·v₁ ± q·v₂)²)

  String _midSign = '-';
  String _brSign = '+';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _leftCoeffCtrl = TextEditingController();
  final TextEditingController _leftVarCtrl = TextEditingController();
  final TextEditingController _rightCoeffCtrl = TextEditingController();
  final TextEditingController _rightVarCtrl = TextEditingController();

  final TextEditingController _brPCtrl = TextEditingController();
  final TextEditingController _brV1Ctrl = TextEditingController();
  final TextEditingController _brQCtrl = TextEditingController();
  final TextEditingController _brV2Ctrl = TextEditingController();

  DiffSquaresResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _leftCoeffCtrl.dispose();
    _leftVarCtrl.dispose();
    _rightCoeffCtrl.dispose();
    _rightVarCtrl.dispose();
    _brPCtrl.dispose();
    _brV1Ctrl.dispose();
    _brQCtrl.dispose();
    _brV2Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearSlots() {
    _leftCoeffCtrl.clear();
    _leftVarCtrl.clear();
    _rightCoeffCtrl.clear();
    _rightVarCtrl.clear();
    _brPCtrl.clear();
    _brV1Ctrl.clear();
    _brQCtrl.clear();
    _brV2Ctrl.clear();
    _midSign = '-';
    _brSign = '+';
    _isLhsEqualsRhs = false;
  }

  void _applyPreset(DiffSquaresPreset p) {
    setState(() {
      _isEquation = p.isEquation;
      _isLhsEqualsRhs = p.isLhsEqualsRhs;
      _shapeType = p.shapeType;
      _midSign = p.midSign;
      _leftCoeffCtrl.text = p.leftCoeff;
      _leftVarCtrl.text = p.leftVar;
      _rightCoeffCtrl.text = p.rightCoeff;
      _rightVarCtrl.text = p.rightVar;
      _brPCtrl.text = p.brP;
      _brV1Ctrl.text = p.brV1;
      _brSign = p.brSign;
      _brQCtrl.text = p.brQ;
      _brV2Ctrl.text = p.brV2;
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
            'Please enter a Difference of Two Squares question or upload an image.',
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
      You are a strict JSON extractor for SS1 Difference of Two Squares.
      - isEquation: true if solving an equation, false if only factorising.
      - isLhsEqualsRhs: true if written as "169 = a^2" or "4x^2 = 25", false if "= 0".
      - shapeType: 0 for c1*v1^2 - c2*v2^2, 1 for (p*v1 ± q*v2)^2 - c2, 2 for c1 - (p*v1 ± q*v2)^2.
      - leftCoeff, leftVar, rightCoeff, rightVar: e.g. for 1/225 - 4c^2 -> leftCoeff:"1/225", leftVar:"", rightCoeff:"4", rightVar:"c".
      - brP, brV1, brSign, brQ, brV2: bracket terms for shapes 1 or 2.

      Return ONLY valid JSON:
      {"isEquation": false, "isLhsEqualsRhs": false, "shapeType": 2, "leftCoeff": "100", "leftVar": "", "rightCoeff": "1", "rightVar": "", "brP": "2", "brV1": "a", "brSign": "-", "brQ": "3", "brV2": "b"}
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
        _isEquation = jsonMap['isEquation'] == true;
        _isLhsEqualsRhs = jsonMap['isLhsEqualsRhs'] == true;
        _shapeType = ((jsonMap['shapeType'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _midSign = '-';
        _leftCoeffCtrl.text = (jsonMap['leftCoeff'] ?? '1').toString();
        _leftVarCtrl.text = (jsonMap['leftVar'] ?? '').toString();
        _rightCoeffCtrl.text = (jsonMap['rightCoeff'] ?? '1').toString();
        _rightVarCtrl.text = (jsonMap['rightVar'] ?? '').toString();
        _brPCtrl.text = (jsonMap['brP'] ?? '1').toString();
        _brV1Ctrl.text = (jsonMap['brV1'] ?? 'x').toString();
        _brSign = (jsonMap['brSign'] ?? '+').toString() == '-' ? '-' : '+';
        _brQCtrl.text = (jsonMap['brQ'] ?? '1').toString();
        _brV2Ctrl.text = (jsonMap['brV2'] ?? 'y').toString();
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please select a preset or use the Visual Builder.',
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
      _result = DifferenceOfTwoSquaresLogic.solve(
        isEquation: _shapeType == 0 ? _isEquation : false,
        shapeType: _shapeType,
        leftCoeffRaw: _leftCoeffCtrl.text,
        leftVarRaw: _leftVarCtrl.text,
        midSign: _midSign,
        rightCoeffRaw: _rightCoeffCtrl.text,
        rightVarRaw: _rightVarCtrl.text,
        brPRaw: _brPCtrl.text,
        brV1Raw: _brV1Ctrl.text,
        brSign: _brSign,
        brQRaw: _brQCtrl.text,
        brV2Raw: _brV2Ctrl.text,
        isLhsEqualsRhs: _isLhsEqualsRhs,
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_result != null && _result!.valid) {
        _canvasTransformController.value = Matrix4.identity();
      }
    });
  }

  String _previewTermSq(String coeffRaw, String varRaw) {
    final String c = coeffRaw.trim();
    final String v = varRaw.replaceAll(RegExp(r'[^a-zA-Z]'), '');
    final String vSq = v.isEmpty ? '' : v.split('').map((ch) => '$ch^2').join();
    if (c.isEmpty && v.isEmpty) return '\\square';
    if (v.isEmpty) return MathInputSanitizer.termToLaTeX(c);
    if (c.isEmpty || c == '1') return vSq;
    return '${MathInputSanitizer.termToLaTeX(c)}$vSq';
  }

  String _previewBracketTerm(String cRaw, String vRaw) {
    final String c = cRaw.trim();
    final String v = vRaw.replaceAll(RegExp(r'[^a-zA-Z]'), '');
    if (c.isEmpty && v.isEmpty) return '\\square';
    if (v.isEmpty) return MathInputSanitizer.termToLaTeX(c);
    if (c.isEmpty || c == '1') return v;
    return '${MathInputSanitizer.termToLaTeX(c)}$v';
  }

  String _buildLivePreviewLaTeX() {
    if (_shapeType == 0) {
      final String lhs = _previewTermSq(_leftCoeffCtrl.text, _leftVarCtrl.text);
      final String rhs = _previewTermSq(_rightCoeffCtrl.text, _rightVarCtrl.text);
      if (_isEquation && _isLhsEqualsRhs) return '$lhs = $rhs';
      return '$lhs $_midSign $rhs${_isEquation ? ' = 0' : ''}';
    }
    final String br =
        '(${_previewBracketTerm(_brPCtrl.text, _brV1Ctrl.text)} $_brSign ${_previewBracketTerm(_brQCtrl.text, _brV2Ctrl.text)})^2';
    if (_shapeType == 1) {
      final String k = _rightCoeffCtrl.text.trim().isEmpty
          ? '\\square'
          : MathInputSanitizer.termToLaTeX(_rightCoeffCtrl.text.trim());
      return '$br $_midSign $k';
    } else {
      final String k = _leftCoeffCtrl.text.trim().isEmpty
          ? '\\square'
          : MathInputSanitizer.termToLaTeX(_leftCoeffCtrl.text.trim());
      return '$k $_midSign $br';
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
    const presets = DifferenceOfTwoSquaresLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Difference of Two Squares Examples (1-Tap):",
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
                    p.isEquation
                        ? Icons.functions_rounded
                        : Icons.grid_view_rounded,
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

  Widget _buildShapeCards() {
    const List<({int id, String title, String tex})> shapes = [
      (id: 0, title: 'Square −\nSquare', tex: 'a\\square^2 - b\\square^2'),
      (id: 1, title: 'Bracket² −\nNumber', tex: '(\\square \\pm \\square)^2 - k'),
      (id: 2, title: 'Number −\nBracket²', tex: 'k - (\\square \\pm \\square)^2'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Shape That Looks Like Your Question:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: shapes.map((sh) {
              final bool sel = _shapeType == sh.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _shapeType = sh.id;
                      if (sh.id != 0) _isEquation = false;
                      _clearSlots();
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
                          sh.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: sel
                                ? Colors.white
                                : Colors.deepPurple.shade800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Math.tex(
                            sh.tex,
                            textStyle: TextStyle(
                              fontSize: 13.0,
                              fontWeight: FontWeight.bold,
                              color:
                              sel ? Colors.amberAccent : Colors.deepPurple,
                            ),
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

  Widget _buildBracketCard() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.deepPurple.shade200, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Inside the Squared Bracket ( ... )²:',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: MathSlotBox(
                  controller: _brPCtrl,
                  label: 'Coeff 1',
                  hint: '1 or 2',
                  onChanged: () => setState(() {}),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: MathSlotBox(
                  controller: _brV1Ctrl,
                  label: 'Var 1',
                  hint: 'x or a',
                  onChanged: () => setState(() {}),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: SignTogglePill(
                  currentSign: _brSign,
                  onToggle: (s) => setState(() => _brSign = s),
                ),
              ),
              Expanded(
                child: MathSlotBox(
                  controller: _brQCtrl,
                  label: 'Coeff 2',
                  hint: '1 or 3',
                  onChanged: () => setState(() {}),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: MathSlotBox(
                  controller: _brV2Ctrl,
                  label: 'Var 2 (Opt)',
                  hint: 'y or b',
                  onChanged: () => setState(() {}),
                ),
              ),
            ],
          ),
        ],
      ),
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
            label: 'Live Difference of Two Squares Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Leave a letter box empty for a pure number (like 121 or 1/9)!',
          ),
          const SizedBox(height: 12),
          if (_shapeType == 0) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: Text(
                    'Factorise Only',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: !_isEquation ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: !_isEquation,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _isEquation = false;
                    _isLhsEqualsRhs = false;
                  }),
                ),
                ChoiceChip(
                  label: Text(
                    'Solve Equation (= 0)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: (_isEquation && !_isLhsEqualsRhs)
                          ? Colors.white
                          : Colors.green.shade800,
                    ),
                  ),
                  selected: _isEquation && !_isLhsEqualsRhs,
                  selectedColor: Colors.green.shade700,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _isEquation = true;
                    _isLhsEqualsRhs = false;
                    _midSign = '-';
                  }),
                ),
                ChoiceChip(
                  label: Text(
                    'Solve Equation (LHS = RHS)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: (_isEquation && _isLhsEqualsRhs)
                          ? Colors.white
                          : Colors.teal.shade800,
                    ),
                  ),
                  selected: _isEquation && _isLhsEqualsRhs,
                  selectedColor: Colors.teal.shade700,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _isEquation = true;
                    _isLhsEqualsRhs = true;
                    _midSign = '-';
                  }),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildSectionTitle("2. Fill in the First Term and Second Term:"),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.deepPurple.shade200,
                  width: 1.4,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'First Square Term:',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple.shade700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: MathSlotBox(
                          controller: _leftCoeffCtrl,
                          label: 'Number / Fraction',
                          hint: '1, 36, or 4/25',
                          onChanged: () => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: MathSlotBox(
                          controller: _leftVarCtrl,
                          label: 'Letter² (Opt)',
                          hint: 'b, x, or blank',
                          onChanged: () => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: (_isEquation && _isLhsEqualsRhs)
                    ? const Text(
                  '=',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                )
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SignTogglePill(
                      currentSign: _midSign,
                      onToggle: (s) => setState(() => _midSign = s),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _midSign == '-'
                          ? 'Difference (−) ✓'
                          : 'Sum (+) — cannot factorise!',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _midSign == '-'
                            ? Colors.green.shade800
                            : Colors.red.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.deepPurple.shade200,
                  width: 1.4,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Second Square Term:',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple.shade700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: MathSlotBox(
                          controller: _rightCoeffCtrl,
                          label: 'Number / Fraction',
                          hint: '121, 75, or 1/9',
                          onChanged: () => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: MathSlotBox(
                          controller: _rightVarCtrl,
                          label: 'Letter² (Opt)',
                          hint: 'blank, a, or q',
                          onChanged: () => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ] else if (_shapeType == 1) ...[
            _buildSectionTitle("2. Fill in the Squared Bracket & Subtracted Number:"),
            const SizedBox(height: 10),
            _buildBracketCard(),
            const SizedBox(height: 10),
            Row(
              children: [
                SignTogglePill(
                  currentSign: _midSign,
                  onToggle: (s) => setState(() => _midSign = s),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: MathSlotBox(
                    controller: _rightCoeffCtrl,
                    label: 'Perfect Square Constant',
                    hint: 'e.g. 9, 16, or 25',
                    onChanged: () => setState(() {}),
                  ),
                ),
              ],
            ),
          ] else ...[
            _buildSectionTitle("2. Fill in the Starting Number & Subtracted Bracket²:"),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: MathSlotBox(
                    controller: _leftCoeffCtrl,
                    label: 'Perfect Square Constant',
                    hint: 'e.g. 100 or 36',
                    onChanged: () => setState(() {}),
                  ),
                ),
                const SizedBox(width: 10),
                SignTogglePill(
                  currentSign: _midSign,
                  onToggle: (s) => setState(() => _midSign = s),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildBracketCard(),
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
                    "Snap a photo or type any Difference of Two Squares expression or equation!",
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
              labelText: "Difference of Two Squares Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Factorise 100 - (2a - 3b)² or Solve (4/25)u² - 1/9 = 0",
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
                "Extract & Factorise Step-by-Step",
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
          _buildShapeCards(),
          const SizedBox(height: 14),
          _buildVisualSlotsEditor(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: const Icon(Icons.grid_view_rounded, color: Colors.white),
            label: Text(
              (_shapeType == 0 && _isEquation)
                  ? "Factorise & Solve Step-by-Step"
                  : "Factorise Difference of Two Squares",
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
      DiffSquaresCanvasData cd,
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
                painter: _DiffSquaresAreaTilePainter(data: cd),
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
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade300, width: 1.5),
          ),
          child: Text(
            _result!.errorMessage ?? "Invalid input.",
            style: TextStyle(
              color: Colors.red.shade900,
              fontWeight: FontWeight.bold,
              fontSize: 14.5,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final DiffSquaresCanvasData cd = _result!.canvasData;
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
                "1. Geometric Area Proof (Why A² − B² = (A−B)(A+B)):",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                  fontSize: 17.5,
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
          'Difference of Two Squares',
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

/// CustomPainter drawing the classic geometric cut-and-rearrange proof of A² − B² = (A − B)(A + B):
/// Left: Large square A × A with a small corner square B × B removed (leaving two strips).
/// Right: The two strips rearranged into a single rectangle of height (A − B) and width (A + B)!
class _DiffSquaresAreaTilePainter extends CustomPainter {
  final DiffSquaresCanvasData data;

  const _DiffSquaresAreaTilePainter({required this.data});

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.5,
        Color color = Colors.black87,
      }) {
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
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 240 || h < 110) return;

    final String aLbl = data.labelAPlain;
    final String bLbl = data.labelBPlain;

    final double bigSide = math.min(h * 0.66, w * 0.24);
    final double smallSide = bigSide * 0.38;
    final double diffSide = bigSide - smallSide;

    // LEFT DIAGRAM: Square A² with corner B² cut out
    final double leftX = w * 0.09;
    final double leftY = (h - bigSide) / 2 + 6;

    // Top rectangle (A × (A - B)) in purple
    final Rect topStrip = Rect.fromLTWH(leftX, leftY, bigSide, diffSide);
    canvas.drawRect(topStrip, Paint()..color = Colors.deepPurple.shade100);
    canvas.drawRect(
      topStrip,
      Paint()
        ..color = Colors.deepPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Bottom-left strip ((A - B) × B) in teal
    final Rect botStrip =
    Rect.fromLTWH(leftX, leftY + diffSide, diffSide, smallSide);
    canvas.drawRect(botStrip, Paint()..color = Colors.teal.shade100);
    canvas.drawRect(
      botStrip,
      Paint()
        ..color = Colors.teal.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Bottom-right cut-out square (B × B) in light red
    final Rect cutSquare = Rect.fromLTWH(
      leftX + diffSide,
      leftY + diffSide,
      smallSide,
      smallSide,
    );
    canvas.drawRect(cutSquare, Paint()..color = Colors.red.shade50);
    canvas.drawRect(
      cutSquare,
      Paint()
        ..color = Colors.red.shade400
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    _drawText(canvas, aLbl, Offset(leftX + bigSide / 2, leftY - 12),
        color: Colors.deepPurple.shade900);
    _drawText(canvas, '$aLbl − $bLbl',
        Offset(leftX - 24, leftY + diffSide / 2),
        fontSize: 10.0, color: Colors.deepPurple.shade900);
    _drawText(canvas, '−$bLbl²', cutSquare.center,
        fontSize: 10.5, color: Colors.red.shade800);
    _drawText(
      canvas,
      'Area = $aLbl² − $bLbl²',
      Offset(leftX + bigSide / 2, leftY + bigSide + 15),
      fontSize: 11.5,
      color: Colors.deepPurple.shade900,
    );

    // MIDDLE ARROW
    final double arrowStartX = leftX + bigSide + 18;
    final double arrowEndX = w * 0.46;
    final double arrowY = h / 2;
    final Paint arrowPaint = Paint()
      ..color = Colors.orange.shade800
      ..strokeWidth = 2.4;
    canvas.drawLine(
      Offset(arrowStartX, arrowY),
      Offset(arrowEndX, arrowY),
      arrowPaint,
    );
    canvas.drawLine(
      Offset(arrowEndX, arrowY),
      Offset(arrowEndX - 9, arrowY - 6),
      arrowPaint,
    );
    canvas.drawLine(
      Offset(arrowEndX, arrowY),
      Offset(arrowEndX - 9, arrowY + 6),
      arrowPaint,
    );
    _drawText(
      canvas,
      'Rotate & Join',
      Offset((arrowStartX + arrowEndX) / 2, arrowY - 14),
      fontSize: 10.5,
      color: Colors.orange.shade900,
    );

    // RIGHT DIAGRAM: Rearranged rectangle of width (A + B) and height (A − B)
    final double rightX = w * 0.52;
    final double rightY = (h - diffSide) / 2 + 6;

    final Rect rectA = Rect.fromLTWH(rightX, rightY, bigSide, diffSide);
    final Rect rectB =
    Rect.fromLTWH(rightX + bigSide, rightY, smallSide, diffSide);

    canvas.drawRect(rectA, Paint()..color = Colors.deepPurple.shade100);
    canvas.drawRect(
      rectA,
      Paint()
        ..color = Colors.deepPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawRect(rectB, Paint()..color = Colors.teal.shade100);
    canvas.drawRect(
      rectB,
      Paint()
        ..color = Colors.teal.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    _drawText(canvas, aLbl, Offset(rectA.center.dx, rightY - 12),
        color: Colors.deepPurple.shade900);
    _drawText(canvas, '+ $bLbl', Offset(rectB.center.dx, rightY - 12),
        color: Colors.teal.shade800);
    _drawText(
      canvas,
      '$aLbl − $bLbl',
      Offset(rightX + bigSide + smallSide + 26, rightY + diffSide / 2),
      fontSize: 10.5,
      color: Colors.green.shade900,
    );
    _drawText(
      canvas,
      'Width = $aLbl + $bLbl',
      Offset(rightX + (bigSide + smallSide) / 2, rightY + diffSide + 14),
      fontSize: 11.0,
      color: Colors.green.shade900,
    );
    _drawText(
      canvas,
      'Area = ${data.factoredPlain}',
      Offset(rightX + (bigSide + smallSide) / 2, rightY + diffSide + 30),
      fontSize: 11.5,
      color: Colors.green.shade800,
    );
  }

  @override
  bool shouldRepaint(covariant _DiffSquaresAreaTilePainter oldDelegate) => true;
}