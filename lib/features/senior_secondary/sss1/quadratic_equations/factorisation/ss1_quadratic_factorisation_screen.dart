import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'ss1_quadratic_factorisation_logic.dart';
import 'ss1_quadratic_factorisation_models.dart';

class Ss1QuadraticFactorisationScreen extends StatefulWidget {
  const Ss1QuadraticFactorisationScreen({super.key});

  @override
  State<Ss1QuadraticFactorisationScreen> createState() =>
      _Ss1QuadraticFactorisationScreenState();
}

class _Ss1QuadraticFactorisationScreenState
    extends State<Ss1QuadraticFactorisationScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Builder
  bool _isEquation = false; // false: Factorise Expression, true: Solve Equation
  int _shapeType = 0;
  // 0: Standard Trinomial (ax² ± bx ± c)
  // 1: Binomial (ax² ± bx)
  // 2: Cubic / HCF First (ax³ ± bx² ± cx)
  // 3: Two-Variable (ax² ± bxy ± cy²)
  // 4: Compound Product (a(xy)² ± b(xy) ± c)

  String _var1 = 'x';
  String _var2 = 'y';
  String _signB = '+';
  String _signC = '+';
  bool _showCustomRhs = false;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _aCtrl = TextEditingController();
  final TextEditingController _bCtrl = TextEditingController();
  final TextEditingController _cCtrl = TextEditingController();
  final TextEditingController _rhsVarCtrl = TextEditingController();
  final TextEditingController _rhsConstCtrl = TextEditingController();

  QuadFactorResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _aCtrl.dispose();
    _bCtrl.dispose();
    _cCtrl.dispose();
    _rhsVarCtrl.dispose();
    _rhsConstCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearSlots() {
    _aCtrl.clear();
    _bCtrl.clear();
    _cCtrl.clear();
    _rhsVarCtrl.clear();
    _rhsConstCtrl.clear();
    _signB = '+';
    _signC = '+';
    _showCustomRhs = false;
  }

  void _applyPreset(QuadFactorPreset p) {
    setState(() {
      _isEquation = p.isEquation;
      _shapeType = p.shapeType;
      _var1 = p.var1;
      _var2 = p.var2;
      _aCtrl.text = p.coeffA;
      _signB = p.signB;
      _bCtrl.text = p.coeffB;
      _signC = p.signC;
      _cCtrl.text = p.coeffC;
      _rhsVarCtrl.text = p.rhsVarCoeff;
      _rhsConstCtrl.text = p.rhsConst;
      _showCustomRhs =
          p.rhsVarCoeff.trim().isNotEmpty || p.rhsConst.trim().isNotEmpty;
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
            'Please enter a quadratic expression/equation or upload an image.',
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
      You are a strict JSON extractor for SS1 Quadratic Factorisation & Equations.
      - isEquation: true if solving "= ...", false if only factorising.
      - shapeType: 0 (ax^2+bx+c), 1 (ax^2+bx), 2 (ax^3+bx^2+cx), 3 (ax^2+bxy+cy^2), 4 (a*x^2*y^2+b*x*y+c).
      - var1, var2: single variable letters (e.g. "x", "y").
      - coeffA: leading coefficient (may be negative or fraction like "1/16").
      - signB, coeffB: sign ("+" or "-") and positive magnitude of middle coefficient.
      - signC, coeffC: sign ("+" or "-") and positive magnitude of last coefficient.
      - rhsVarCoeff, rhsConst: optional terms on the RHS (e.g. for 6t^2 = 25t + 9 -> rhsVarCoeff: "25", rhsConst: "9").

      Return ONLY valid JSON:
      {"isEquation": true, "shapeType": 0, "var1": "t", "var2": "y", "coeffA": "6", "signB": "+", "coeffB": "0", "signC": "+", "coeffC": "0", "rhsVarCoeff": "25", "rhsConst": "9"}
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
        _shapeType = ((jsonMap['shapeType'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _var1 = (jsonMap['var1'] ?? 'x').toString().trim().isEmpty
            ? 'x'
            : jsonMap['var1'].toString().trim()[0];
        _var2 = (jsonMap['var2'] ?? 'y').toString().trim().isEmpty
            ? 'y'
            : jsonMap['var2'].toString().trim()[0];
        _aCtrl.text = (jsonMap['coeffA'] ?? '1').toString();
        _signB = (jsonMap['signB'] ?? '+').toString() == '-' ? '-' : '+';
        _bCtrl.text = (jsonMap['coeffB'] ?? '0').toString();
        _signC = (jsonMap['signC'] ?? '+').toString() == '-' ? '-' : '+';
        _cCtrl.text = (jsonMap['coeffC'] ?? '0').toString();
        _rhsVarCtrl.text = (jsonMap['rhsVarCoeff'] ?? '').toString();
        _rhsConstCtrl.text = (jsonMap['rhsConst'] ?? '').toString();
        _showCustomRhs = _rhsVarCtrl.text.trim().isNotEmpty ||
            _rhsConstCtrl.text.trim().isNotEmpty;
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
      _result = QuadraticFactorisationLogic.solve(
        isEquation: _isEquation,
        shapeType: _shapeType,
        var1Raw: _var1,
        var2Raw: _var2,
        coeffARaw: _aCtrl.text,
        signB: _signB,
        coeffBRaw: _bCtrl.text,
        signC: _signC,
        coeffCRaw: _cCtrl.text,
        rhsVarCoeffRaw: _isEquation && _showCustomRhs ? _rhsVarCtrl.text : '',
        rhsConstRaw: _isEquation && _showCustomRhs ? _rhsConstCtrl.text : '',
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_result != null && _result!.valid) {
        _canvasTransformController.value = Matrix4.identity();
      }
    });
  }

  /// Generates the live textbook LaTeX preview as the student fills the coefficient slots.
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

    String lhs;
    if (_shapeType == 0) {
      lhs = '${a == '1' ? '' : a}$_var1^2 $_signB ${b == '1' ? '' : b}$_var1 $_signC $c';
    } else if (_shapeType == 1) {
      lhs = '${a == '1' ? '' : a}$_var1^2 $_signB ${b == '1' ? '' : b}$_var1';
    } else if (_shapeType == 2) {
      lhs = '${a == '1' ? '' : a}$_var1^3 $_signB ${b == '1' ? '' : b}$_var1^2 $_signC ${c == '1' ? '' : c}$_var1';
    } else if (_shapeType == 3) {
      lhs = '${a == '1' ? '' : a}$_var1^2 $_signB ${b == '1' ? '' : b}$_var1$_var2 $_signC ${c == '1' ? '' : c}$_var2^2';
    } else {
      lhs = '${a == '1' ? '' : a}$_var1^2$_var2^2 $_signB ${b == '1' ? '' : b}$_var1$_var2 $_signC $c';
    }

    final bool eqAllowed = _isEquation && _shapeType <= 2;
    if (!eqAllowed) return lhs;

    if (!_showCustomRhs ||
        (_rhsVarCtrl.text.trim().isEmpty &&
            _rhsConstCtrl.text.trim().isEmpty)) {
      return '$lhs = 0';
    }
    final List<String> rhsParts = [];
    if (_rhsVarCtrl.text.trim().isNotEmpty) {
      rhsParts.add(
        '${MathInputSanitizer.termToLaTeX(_rhsVarCtrl.text.trim())}$_var1',
      );
    }
    if (_rhsConstCtrl.text.trim().isNotEmpty) {
      final String rc = _rhsConstCtrl.text.trim();
      final String rcTex = MathInputSanitizer.termToLaTeX(rc);
      if (rhsParts.isNotEmpty && !rc.startsWith('-') && !rc.startsWith('−')) {
        rhsParts.add('+ $rcTex');
      } else {
        rhsParts.add(rcTex);
      }
    }
    return '$lhs = ${rhsParts.join(' ')}';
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
    const presets = QuadraticFactorisationLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Factorisation Examples (1-Tap):",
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
                        : Icons.call_split_rounded,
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
      (id: 0, title: 'Standard\nTrinomial', tex: 'ax^2 \\pm bx \\pm c'),
      (id: 1, title: 'Binomial\n(Common x)', tex: 'ax^2 \\pm bx'),
      (id: 2, title: 'Cubic\n(HCF First)', tex: 'ax^3 \\pm bx^2 \\pm cx'),
      (id: 3, title: 'Two-Letter\nQuadratic', tex: 'ax^2 \\pm bxy \\pm cy^2'),
      (id: 4, title: 'Compound\n(xy)² Form', tex: 'ax^2y^2 \\pm bxy \\pm c'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Shape That Matches Your Question:"),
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
                      if (sh.id > 2) _isEquation = false;
                      _clearSlots();
                    });
                  },
                  child: Container(
                    width: 128,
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

  Widget _buildVisualSlotsEditor() {
    const List<String> varChoices = ['x', 'y', 't', 'u', 'v', 'r', 'p', 'h'];
    final bool canSolveEquation = _shapeType <= 2;

    String termLabelA() {
      if (_shapeType == 2) return '$_var1³';
      if (_shapeType == 4) return '$_var1²$_var2²';
      return '$_var1²';
    }

    String termLabelB() {
      if (_shapeType == 2) return '$_var1²';
      if (_shapeType == 3 || _shapeType == 4) return '$_var1$_var2';
      return _var1;
    }

    String termLabelC() {
      if (_shapeType == 2) return _var1;
      if (_shapeType == 3) return '$_var2²';
      return 'Constant';
    }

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
            label: 'Live Quadratic Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Fill in the number boxes below — leave a box as 1 for plain $_var1²!',
          ),
          const SizedBox(height: 12),
          if (canSolveEquation) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: Text(
                    'Factorise Expression Only',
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
                  onSelected: (_) => setState(() => _isEquation = false),
                ),
                ChoiceChip(
                  label: Text(
                    'Solve Equation (= 0 or RHS)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _isEquation ? Colors.white : Colors.green.shade800,
                    ),
                  ),
                  selected: _isEquation,
                  selectedColor: Colors.green.shade700,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _isEquation = true),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          _buildSectionTitle("2. Choose Your Variable Letter:"),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: varChoices.map((v) {
                final bool sel = _var1 == v;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      v,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: sel,
                    selectedColor: Colors.deepPurple,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _var1 = v),
                  ),
                );
              }).toList(),
            ),
          ),
          if (_shapeType == 3 || _shapeType == 4) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Second Letter:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple.shade700,
                  ),
                ),
                const SizedBox(width: 8),
                ...['y', 'k', 'n', 'q', 'b'].map((v) {
                  final bool sel = _var2 == v;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        v,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: sel ? Colors.white : Colors.teal.shade800,
                        ),
                      ),
                      selected: sel,
                      selectedColor: Colors.teal.shade700,
                      backgroundColor: Colors.white,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _var2 = v),
                    ),
                  );
                }),
              ],
            ),
          ],
          const SizedBox(height: 14),
          _buildSectionTitle("3. Enter the Coefficients (Whole Numbers or Fractions):"),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: MathSlotBox(
                  controller: _aCtrl,
                  label: 'a (${termLabelA()})',
                  hint: '1 or 4',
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
                  label: 'b (${termLabelB()})',
                  hint: '9 or 1/2',
                  onChanged: () => setState(() {}),
                ),
              ),
              if (_shapeType != 1) ...[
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
                    label: 'c (${termLabelC()})',
                    hint: '14 or 9',
                    onChanged: () => setState(() {}),
                  ),
                ),
              ],
            ],
          ),
          if (canSolveEquation && _isEquation) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Checkbox(
                  value: _showCustomRhs,
                  activeColor: Colors.deepPurple,
                  onChanged: (v) {
                    setState(() {
                      _showCustomRhs = v ?? false;
                      if (!_showCustomRhs) {
                        _rhsVarCtrl.clear();
                        _rhsConstCtrl.clear();
                      }
                    });
                  },
                ),
                const Expanded(
                  child: Text(
                    'My equation has terms on the Right-Hand Side (e.g. = 25t + 9 or = 34)',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
              ],
            ),
            if (_showCustomRhs) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Text(
                    '= ',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  Expanded(
                    child: MathSlotBox(
                      controller: _rhsVarCtrl,
                      label: 'RHS $_var1-term (Opt)',
                      hint: 'e.g. 25',
                      onChanged: () => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: MathSlotBox(
                      controller: _rhsConstCtrl,
                      label: 'RHS Constant (Opt)',
                      hint: 'e.g. 9 or 34',
                      onChanged: () => setState(() {}),
                    ),
                  ),
                ],
              ),
            ],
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
                    "Snap a photo or type any quadratic expression or equation to factorise and solve!",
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
              labelText: "Quadratic Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Solve 6t² = 25t + 9 by factorisation, or Factorise 12x²y² - 11xy - 1",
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
            icon: Icon(
              _isEquation ? Icons.functions_rounded : Icons.call_split_rounded,
              color: Colors.white,
            ),
            label: Text(
              _isEquation
                  ? "Factorise & Solve Quadratic Step-by-Step"
                  : "Factorise Expression Step-by-Step",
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
      QuadFactorCanvasData cd,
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
                color: cd.showDiamond ? Colors.white : Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: cd.showDiamond
                  ? CustomPaint(
                painter: _SplittingDiamondPainter(data: cd),
                size: Size.infinite,
              )
                  : Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Math.tex(
                    cd.fallbackBoxLaTeX,
                    textStyle: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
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

    final QuadFactorCanvasData cd = _result!.canvasData;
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
                "1. Interactive Splitting-Diamond Diagram:",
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
          'Factorisation of Quadratics',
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

/// CustomPainter drawing the Textbook Method 2 Splitting-Diamond / Cross Diagram:
/// Original trinomial at top -> diagonal product arrows to a*c -> split into 2 winning
/// middle terms -> curved outer arrows dropping first & last terms -> 4-term grouping -> final factors!
class _SplittingDiamondPainter extends CustomPainter {
  final QuadFactorCanvasData data;

  const _SplittingDiamondPainter({required this.data});

  void _drawArrow(Canvas canvas, Offset from, Offset to, Paint paint) {
    canvas.drawLine(from, to, paint);
    final double angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const double headLen = 8.0;
    final Offset p1 = Offset(
      to.dx - headLen * math.cos(angle - 0.45),
      to.dy - headLen * math.sin(angle - 0.45),
    );
    final Offset p2 = Offset(
      to.dx - headLen * math.cos(angle + 0.45),
      to.dy - headLen * math.sin(angle + 0.45),
    );
    canvas.drawLine(to, p1, paint);
    canvas.drawLine(to, p2, paint);
  }

  void _drawBadge(
      Canvas canvas,
      String text,
      Offset center, {
        required Color bg,
        required Color border,
        required Color textColor,
        double fontSize = 13.0,
        double padH = 12,
        double padV = 6,
      }) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final Rect rect = Rect.fromCenter(
      center: center,
      width: tp.width + padH * 2,
      height: tp.height + padV * 2,
    );
    final RRect rr = RRect.fromRectAndRadius(rect, const Radius.circular(8));
    canvas.drawRRect(rr, Paint()..color = bg);
    canvas.drawRRect(
      rr,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double h = size.height;
    if (size.width < 120 || h < 120) return;

    final double topY = h * 0.14;
    final double midY = h * 0.46;
    final double splitY = h * 0.75;
    final double botY = h * 0.92;

    final Offset topCenter = Offset(cx, topY);
    final Offset prodCenter = Offset(cx, midY);
    final Offset splitL = Offset(cx - 88, splitY);
    final Offset splitR = Offset(cx + 88, splitY);
    final Offset outerL = Offset(cx - 210, splitY);
    final Offset outerR = Offset(cx + 210, splitY);

    final Paint arrowPink = Paint()
      ..color = Colors.pink.shade600
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final Paint arrowPurple = Paint()
      ..color = Colors.deepPurple.shade600
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // Diagonal cross arrows from first & last parts of top box down to product center
    _drawArrow(
      canvas,
      Offset(cx - 56, topY + 18),
      Offset(cx - 10, midY - 22),
      arrowPink,
    );
    _drawArrow(
      canvas,
      Offset(cx + 56, topY + 18),
      Offset(cx + 10, midY - 22),
      arrowPink,
    );

    // Splitting arrows from product down to the two winning middle terms
    _drawArrow(
      canvas,
      Offset(cx - 14, midY + 22),
      Offset(splitL.dx + 12, splitY - 18),
      arrowPurple,
    );
    _drawArrow(
      canvas,
      Offset(cx + 14, midY + 22),
      Offset(splitR.dx - 12, splitY - 18),
      arrowPurple,
    );

    // Curved outer arrows dropping first term & last term down into 4-term row
    final Path leftCurve = Path()
      ..moveTo(cx - 90, topY)
      ..quadraticBezierTo(cx - 230, midY, outerL.dx, splitY - 20);
    canvas.drawPath(leftCurve, arrowPink);
    _drawArrow(
      canvas,
      Offset(outerL.dx - 2, splitY - 28),
      Offset(outerL.dx, splitY - 18),
      arrowPink,
    );

    final Path rightCurve = Path()
      ..moveTo(cx + 90, topY)
      ..quadraticBezierTo(cx + 230, midY, outerR.dx, splitY - 20);
    canvas.drawPath(rightCurve, arrowPink);
    _drawArrow(
      canvas,
      Offset(outerR.dx + 2, splitY - 28),
      Offset(outerR.dx, splitY - 18),
      arrowPink,
    );

    // Top Expression Badge
    _drawBadge(
      canvas,
      data.originalExprPlain,
      topCenter,
      bg: Colors.deepPurple.shade50,
      border: Colors.deepPurple,
      textColor: Colors.deepPurple.shade900,
      fontSize: 14.0,
      padH: 18,
    );

    // Center Product & Target Sum Badge
    _drawBadge(
      canvas,
      'Product: ${data.productAcPlain}  |  ${data.targetSumPlain}',
      prodCenter,
      bg: Colors.amber.shade50,
      border: Colors.orange.shade800,
      textColor: Colors.orange.shade900,
      fontSize: 12.5,
      padH: 14,
    );

    // 4-Term Split Row Badges
    _drawBadge(
      canvas,
      data.firstTermPlain,
      outerL,
      bg: Colors.blue.shade50,
      border: Colors.blue.shade600,
      textColor: Colors.blue.shade900,
      fontSize: 12.5,
    );
    _drawBadge(
      canvas,
      data.splitLeftPlain,
      splitL,
      bg: Colors.deepPurple.shade50,
      border: Colors.deepPurple,
      textColor: Colors.deepPurple.shade900,
      fontSize: 12.5,
    );
    _drawBadge(
      canvas,
      data.splitRightPlain,
      splitR,
      bg: Colors.deepPurple.shade50,
      border: Colors.deepPurple,
      textColor: Colors.deepPurple.shade900,
      fontSize: 12.5,
    );
    _drawBadge(
      canvas,
      data.lastTermPlain,
      outerR,
      bg: Colors.blue.shade50,
      border: Colors.blue.shade600,
      textColor: Colors.blue.shade900,
      fontSize: 12.5,
    );

    // Final Factored Badge at Bottom
    _drawBadge(
      canvas,
      'Factored: ${data.factoredLinePlain}',
      Offset(cx, botY),
      bg: Colors.green.shade50,
      border: Colors.green.shade700,
      textColor: Colors.green.shade900,
      fontSize: 13.0,
      padH: 18,
      padV: 5,
    );
  }

  @override
  bool shouldRepaint(covariant _SplittingDiamondPainter oldDelegate) => true;
}