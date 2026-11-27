import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'true_false_statements_logic.dart';
import 'true_false_statements_models.dart';

class TrueFalseStatementsScreen extends StatefulWidget {
  const TrueFalseStatementsScreen({super.key});

  @override
  State<TrueFalseStatementsScreen> createState() =>
      _TrueFalseStatementsScreenState();
}

class _TrueFalseStatementsScreenState extends State<TrueFalseStatementsScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Builder
  int _shapeType = 0;
  // 0: Arithmetic / Inequality
  // 1: Number Property
  // 2: Roman Numerals
  // 3: Set Membership
  // 4: Trig Ratio
  // 5: Compound AND / OR
  // 6: Geometry / Algebra / Knowledge

  String _arithOp = '=';
  String _numProp = 'prime';
  String _setOp = 'in';
  String _trigTarget = 'sin';
  String _compoundOp = 'AND';
  String _knowledgeKey = 'geo_square_rect';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _f1Ctrl = TextEditingController();
  final TextEditingController _f2Ctrl = TextEditingController();
  final TextEditingController _f3Ctrl = TextEditingController();
  final TextEditingController _f4Ctrl = TextEditingController();
  TextEditingController? _activeCtrl;

  TrueFalseResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _f1Ctrl.dispose();
    _f2Ctrl.dispose();
    _f3Ctrl.dispose();
    _f4Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _f1Ctrl.clear();
    _f2Ctrl.clear();
    _f3Ctrl.clear();
    _f4Ctrl.clear();
  }

  void _applyPreset(TrueFalsePreset p) {
    setState(() {
      _shapeType = p.shapeType;
      _clearFields();
      _f1Ctrl.text = p.f1;
      _f2Ctrl.text = p.f2;
      _f3Ctrl.text = p.f3;
      _f4Ctrl.text = p.f4;
      if (p.shapeType == 0) _arithOp = p.opKey.isEmpty ? '=' : p.opKey;
      if (p.shapeType == 1) _numProp = p.opKey.isEmpty ? 'prime' : p.opKey;
      if (p.shapeType == 3) _setOp = p.opKey.isEmpty ? 'in' : p.opKey;
      if (p.shapeType == 4) _trigTarget = p.opKey.isEmpty ? 'sin' : p.opKey;
      if (p.shapeType == 5) _compoundOp = p.opKey.isEmpty ? 'AND' : p.opKey;
      if (p.shapeType == 6) {
        _knowledgeKey = p.opKey.isEmpty ? 'geo_square_rect' : p.opKey;
      }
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
            'Please enter a statement to check (True or False) or upload an image.',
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
      You are a strict JSON extractor for SS1 True and False Statements.
      Choose shapeType:
      - 0: Arithmetic/Inequality (f1=LHS, opKey in ["=","≠",">","<","≥","≤"], f2=RHS)
      - 1: Number Property (f1=number, opKey in ["prime","multiple","factor","even","odd","square"], f2=second number if multiple/factor)
      - 2: Roman Numerals (f1=arabicNumber, f2=claimedRoman)
      - 3: Set Membership (f1=element, opKey in ["in","notin"], f2="2, 4, 6, 8")
      - 4: Trig Ratio (If tan θ = f1/f2, then opKey("sin"/"cos") θ = f3/f4)
      - 5: Compound AND/OR (f1=clause1, opKey in ["AND","OR"], f2=clause2)
      - 6: Geometry/Algebra fact (opKey in ["geo_square_rect","geo_trap_rect","geo_circle_rad","cal_april","num_prime_even","geo_scalene","geo_equilateral","geo_angles_deg","alg_diff_sq","geo_kite_adj","geo_rhombus_opp"])

      Return ONLY valid JSON:
      {"shapeType": 0, "f1": "34", "opKey": ">", "f2": "5 * 7", "f3": "", "f4": ""}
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

      final int st = ((jsonMap['shapeType'] as num?)?.toInt() ?? 0).clamp(0, 6);
      final String op = (jsonMap['opKey'] ?? '').toString();
      setState(() {
        _shapeType = st;
        _f1Ctrl.text = (jsonMap['f1'] ?? '').toString();
        _f2Ctrl.text = (jsonMap['f2'] ?? '').toString();
        _f3Ctrl.text = (jsonMap['f3'] ?? '').toString();
        _f4Ctrl.text = (jsonMap['f4'] ?? '').toString();
        if (st == 0 && ['=', '≠', '>', '<', '≥', '≤'].contains(op)) _arithOp = op;
        if (st == 1 && ['prime', 'multiple', 'factor', 'even', 'odd', 'square'].contains(op)) _numProp = op;
        if (st == 3 && ['in', 'notin'].contains(op)) _setOp = op;
        if (st == 4 && ['sin', 'cos'].contains(op)) _trigTarget = op;
        if (st == 5 && ['AND', 'OR'].contains(op.toUpperCase())) _compoundOp = op.toUpperCase();
        if (st == 6 && op.isNotEmpty) _knowledgeKey = op;
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please tap a Shape Card or preset in the Visual Builder.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingAI = false);
    }
  }

  String _activeOpKey() {
    switch (_shapeType) {
      case 0:
        return _arithOp;
      case 1:
        return _numProp;
      case 3:
        return _setOp;
      case 4:
        return _trigTarget;
      case 5:
        return _compoundOp;
      case 6:
        return _knowledgeKey;
      default:
        return '';
    }
  }

  void _solveManual() {
    FocusScope.of(context).unfocus();
    setState(() {
      _result = TrueFalseStatementsLogic.solve(
        shapeType: _shapeType,
        f1: _f1Ctrl.text,
        f2: _f2Ctrl.text,
        f3: _f3Ctrl.text,
        f4: _f4Ctrl.text,
        opKey: _activeOpKey(),
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_result != null && _result!.valid) {
        _canvasTransformController.value = Matrix4.identity();
      }
    });
  }

  String _buildLivePreviewLaTeX() {
    String s(TextEditingController c) =>
        c.text.trim().isEmpty ? '\\square' : c.text.trim();

    switch (_shapeType) {
      case 0:
        final String opT = _arithOp == '≠'
            ? '\\neq'
            : (_arithOp == '≥' ? '\\ge' : (_arithOp == '≤' ? '\\le' : _arithOp));
        final String l = _f1Ctrl.text.trim().isEmpty
            ? '\\square'
            : MathInputSanitizer.termToLaTeX(_f1Ctrl.text.trim());
        final String r = _f2Ctrl.text.trim().isEmpty
            ? '\\square'
            : MathInputSanitizer.termToLaTeX(_f2Ctrl.text.trim());
        return '$l $opT $r';
      case 1:
        if (_numProp == 'multiple' || _numProp == 'factor') {
          return '${s(_f1Ctrl)} \\text{ is a $_numProp of } ${s(_f2Ctrl)}';
        }
        return '${s(_f1Ctrl)} \\text{ is $_numProp}';
      case 2:
        return '${s(_f1Ctrl)} \\text{ in Roman numerals is } \\text{${_f2Ctrl.text.trim().isEmpty ? '?' : _f2Ctrl.text.trim().toUpperCase()}}';
      case 3:
        final String sym = _setOp == 'in' ? '\\in' : '\\notin';
        return '${s(_f1Ctrl)} $sym \\{${_f2Ctrl.text.trim().isEmpty ? '\\dots' : _f2Ctrl.text.trim()}\\}';
      case 4:
        return '\\text{If } \\tan\\theta = \\frac{${s(_f1Ctrl)}}{${s(_f2Ctrl)}}, \\; \\$_trigTarget\\theta = \\frac{${s(_f3Ctrl)}}{${s(_f4Ctrl)}}';
      case 5:
        final String sym = _compoundOp == 'AND' ? '\\land' : '\\lor';
        return 'P \\; $sym \\; Q \\quad (\\text{$_compoundOp})';
      default:
        final match = TrueFalseStatementsLogic.knowledgeOptions
            .firstWhere((e) => e.key == _knowledgeKey);
        return '\\text{${match.label}}';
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
    const presets = TrueFalseStatementsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC True/False Examples (1-Tap):",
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
                    Icons.rule_rounded,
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
    const List<({int id, String title, IconData icon})> shapes = [
      (id: 0, title: 'Arithmetic /\nInequality', icon: Icons.calculate_outlined),
      (id: 1, title: 'Prime /\nMultiple', icon: Icons.tag_rounded),
      (id: 2, title: 'Roman\nNumerals', icon: Icons.history_edu_rounded),
      (id: 3, title: 'Set\nMember (∈)', icon: Icons.data_array_rounded),
      (id: 4, title: 'Trig Ratio\n(tan → sin)', icon: Icons.change_history_rounded),
      (id: 5, title: 'Compound\nAND / OR', icon: Icons.join_inner_rounded),
      (id: 6, title: 'Geometry &\nFacts', icon: Icons.category_outlined),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Type of Statement to Verify:"),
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
                      _clearFields();
                    });
                  },
                  child: Container(
                    width: 108,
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
                        Icon(
                          sh.icon,
                          size: 22,
                          color: sel ? Colors.amberAccent : Colors.deepPurple,
                        ),
                        const SizedBox(height: 6),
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
    Widget slot(TextEditingController c, String label, String hint) =>
        MathSlotBox(
          controller: c,
          label: label,
          hint: hint,
          onTap: () => setState(() => _activeCtrl = c),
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
            label: 'Live Statement Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote: 'We prove step-by-step whether this statement is True (T) or False (F)!',
          ),
          const SizedBox(height: 14),
          _buildSectionTitle("2. Fill in the Statement Details:"),
          const SizedBox(height: 10),
          if (_shapeType == 0) ...[
            Row(
              children: [
                Expanded(child: slot(_f1Ctrl, 'Left Side (LHS)', 'e.g. 34 or 2 + 5')),
                const SizedBox(width: 8),
                Expanded(child: slot(_f2Ctrl, 'Right Side (RHS)', 'e.g. 5 × 7 or 7')),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              children: ['=', '≠', '>', '<', '≥', '≤'].map((op) {
                final bool sel = _arithOp == op;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    op,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _arithOp = op),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            MathSymbolToolbar(
              activeController: _activeCtrl ?? _f1Ctrl,
              onChanged: () => setState(() {}),
              customKeys: const [
                (label: '×', insert: ' × ', cursorBack: 0),
                (label: '÷', insert: ' ÷ ', cursorBack: 0),
                (label: '+', insert: ' + ', cursorBack: 0),
                (label: '−', insert: ' − ', cursorBack: 0),
                (label: '²', insert: '²', cursorBack: 0),
                (label: '( )', insert: '()', cursorBack: 1),
              ],
            ),
          ] else if (_shapeType == 1) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                (k: 'prime', l: 'Prime'),
                (k: 'multiple', l: 'Multiple of'),
                (k: 'factor', l: 'Factor of'),
                (k: 'even', l: 'Even'),
                (k: 'odd', l: 'Odd'),
                (k: 'square', l: 'Perfect Square'),
              ].map((o) {
                final bool sel = _numProp == o.k;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _numProp = o.k),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: slot(_f1Ctrl, 'Number to Test', 'e.g. 51 or 85')),
                if (_numProp == 'multiple' || _numProp == 'factor') ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(
                      _f2Ctrl,
                      _numProp == 'multiple' ? 'Multiple of...' : 'Factor of...',
                      _numProp == 'multiple' ? 'e.g. 7' : 'e.g. 51',
                    ),
                  ),
                ],
              ],
            ),
          ] else if (_shapeType == 2) ...[
            Row(
              children: [
                Expanded(child: slot(_f1Ctrl, 'Arabic Number', 'e.g. 1974')),
                const SizedBox(width: 10),
                Expanded(child: slot(_f2Ctrl, 'Claimed Roman', 'e.g. MCMLXXIV')),
              ],
            ),
          ] else if (_shapeType == 3) ...[
            Row(
              children: [
                Expanded(flex: 2, child: slot(_f1Ctrl, 'Element', 'e.g. 3')),
                const SizedBox(width: 8),
                Column(
                  children: [
                    ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        '∈ (In)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _setOp == 'in' ? Colors.white : Colors.deepPurple,
                        ),
                      ),
                      selected: _setOp == 'in',
                      selectedColor: Colors.deepPurple,
                      backgroundColor: Colors.white,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _setOp = 'in'),
                    ),
                    ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        '∉ (Not In)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _setOp == 'notin' ? Colors.white : Colors.deepPurple,
                        ),
                      ),
                      selected: _setOp == 'notin',
                      selectedColor: Colors.deepPurple,
                      backgroundColor: Colors.white,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _setOp = 'notin'),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: slot(_f2Ctrl, 'Set Members', 'e.g. 2, 4, 6, 8'),
                ),
              ],
            ),
          ] else if (_shapeType == 4) ...[
            Row(
              children: [
                const Text(
                  'Given tan θ =  ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
                Expanded(child: slot(_f1Ctrl, 'Opp', '3')),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text('/', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                Expanded(child: slot(_f2Ctrl, 'Adj', '5')),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Wrap(
                  spacing: 4,
                  children: ['sin', 'cos'].map((t) {
                    final bool sel = _trigTarget == t;
                    return ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        '$t θ =',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: sel ? Colors.white : Colors.deepPurple,
                        ),
                      ),
                      selected: sel,
                      selectedColor: Colors.deepPurple,
                      backgroundColor: Colors.white,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _trigTarget = t),
                    );
                  }).toList(),
                ),
                const SizedBox(width: 8),
                Expanded(child: slot(_f3Ctrl, 'Top', '4')),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text('/', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                Expanded(child: slot(_f4Ctrl, 'Bottom', '5')),
              ],
            ),
          ] else if (_shapeType == 5) ...[
            slot(_f1Ctrl, 'Statement 1 (P)', 'e.g. 3 + 8 = 11 or Accra is in Ghana'),
            const SizedBox(height: 8),
            Center(
              child: Wrap(
                spacing: 10,
                children: ['AND', 'OR'].map((op) {
                  final bool sel = _compoundOp == op;
                  return ChoiceChip(
                    label: Text(
                      op == 'AND' ? 'AND (∧ — Both Must Be True)' : 'OR (∨ — At Least One True)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: sel,
                    selectedColor: Colors.deepPurple,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _compoundOp = op),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            slot(_f2Ctrl, 'Statement 2 (Q)', 'e.g. 4 is an even number or Lagos is in Nigeria'),
          ] else ...[
            DropdownButtonFormField<String>(
              value: _knowledgeKey,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Pick a Geometry, Algebra, or Knowledge Statement',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              items: TrueFalseStatementsLogic.knowledgeOptions
                  .map(
                    (o) => DropdownMenuItem(
                  value: o.key,
                  child: Text(o.label, style: const TextStyle(fontSize: 13)),
                ),
              )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _knowledgeKey = v);
              },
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
                    "Snap a photo or type any 'Indicate T or F for the truth value of...' question!",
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
              labelText: "Statement to Verify (T or F)",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. If tan θ = 3/5, then sin θ = 4/5, or 85 is a multiple of 7",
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
                "Extract & Verify Truth Value",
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
            icon: const Icon(Icons.rule_rounded, color: Colors.white),
            label: const Text(
              "Check Truth Value (T or F) Step-by-Step",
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
      TrueFalseCanvasData cd,
      double canvasWidth,
      double canvasHeight,
      ) {
    Widget centerViz;
    if (cd.diagramMode == 0) {
      centerViz = CustomPaint(
        painter: _TruthScalePainter(data: cd),
        size: Size.infinite,
      );
    } else if (cd.diagramMode == 1) {
      centerViz = CustomPaint(
        painter: _TrigTriangleTruthPainter(data: cd),
        size: Size.infinite,
      );
    } else {
      centerViz = Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Math.tex(
              cd.mainBoxLaTeX,
              textStyle: const TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
          ),
        ),
      );
    }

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
                color: cd.isTrue ? Colors.green.shade800 : Colors.red.shade800,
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
                  bgColor: cd.isTrue ? Colors.green.shade50 : Colors.red.shade50,
                  borderColor:
                  cd.isTrue ? Colors.green.shade700 : Colors.red.shade700,
                  titleColor:
                  cd.isTrue ? Colors.green.shade900 : Colors.red.shade900,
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
                color: cd.diagramMode == 2
                    ? Colors.deepPurple.shade50
                    : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: centerViz,
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
            decoration: BoxDecoration(
              color: cd.isTrue ? Colors.green.shade800 : Colors.red.shade800,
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

    final TrueFalseCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    const double canvasHeight = 470.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Visual Proof & Truth Verification:",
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
          "2. Final Verdict:",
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
            final bool isTruthCard = entry.key == 'Truth Value';
            final Color bg = isTruthCard
                ? (_result!.isTrue ? Colors.green.shade50 : Colors.red.shade50)
                : Colors.green.shade50;
            final Color border = isTruthCard
                ? (_result!.isTrue ? Colors.green.shade400 : Colors.red.shade400)
                : Colors.green.shade300;
            final Color txtCol = isTruthCard
                ? (_result!.isTrue ? Colors.green.shade900 : Colors.red.shade900)
                : Colors.green.shade800;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: bg,
                border: Border.all(color: border, width: 2),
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
                        color: txtCol,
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
          "3. Mathematical Proof (Line-by-Line):",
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
          'True & False Statements',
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

/// CustomPainter drawing a visual LHS vs RHS Comparison Scale with a clear TRUE (T) / FALSE (F) stamp.
class _TruthScalePainter extends CustomPainter {
  final TrueFalseCanvasData data;

  const _TruthScalePainter({required this.data});

  void _drawBox(
      Canvas canvas,
      Rect r,
      String top,
      String bigVal,
      Color bg,
      Color border,
      Color txtColor,
      ) {
    final RRect rr = RRect.fromRectAndRadius(r, const Radius.circular(10));
    canvas.drawRRect(rr, Paint()..color = bg);
    canvas.drawRRect(
      rr,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final TextPainter tp1 = TextPainter(
      text: TextSpan(
        text: top,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: Colors.grey.shade700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width - 12);

    final TextPainter tp2 = TextPainter(
      text: TextSpan(
        text: bigVal,
        style: TextStyle(
          fontSize: 22.0,
          fontWeight: FontWeight.bold,
          color: txtColor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width - 12);

    tp1.paint(canvas, Offset(r.center.dx - tp1.width / 2, r.top + 14));
    tp2.paint(canvas, Offset(r.center.dx - tp2.width / 2, r.bottom - tp2.height - 14));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 240 || h < 100) return;

    final double cy = h * 0.44;
    const double boxW = 180.0;
    const double boxH = 80.0;

    final Rect lhsRect = Rect.fromCenter(
      center: Offset(w * 0.25, cy),
      width: boxW,
      height: boxH,
    );
    final Rect rhsRect = Rect.fromCenter(
      center: Offset(w * 0.75, cy),
      width: boxW,
      height: boxH,
    );

    _drawBox(
      canvas,
      lhsRect,
      'LHS: ${data.lhsLabel}',
      data.lhsVal,
      Colors.deepPurple.shade50,
      Colors.deepPurple,
      Colors.deepPurple.shade900,
    );
    _drawBox(
      canvas,
      rhsRect,
      'RHS: ${data.rhsLabel}',
      data.rhsVal,
      Colors.teal.shade50,
      Colors.teal.shade700,
      Colors.teal.shade900,
    );

    // Center Relation Circle
    final Offset mid = Offset(w * 0.50, cy);
    canvas.drawCircle(
      mid,
      26,
      Paint()..color = data.isTrue ? Colors.green.shade100 : Colors.red.shade100,
    );
    canvas.drawCircle(
      mid,
      26,
      Paint()
        ..color = data.isTrue ? Colors.green.shade700 : Colors.red.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    final TextPainter opTp = TextPainter(
      text: TextSpan(
        text: data.relSymbol,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: data.isTrue ? Colors.green.shade900 : Colors.red.shade900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    opTp.paint(canvas, Offset(mid.dx - opTp.width / 2, mid.dy - opTp.height / 2));

    // Verdict Banner Below
    final TextPainter vTp = TextPainter(
      text: TextSpan(
        text: data.isTrue
            ? '✓ VERIFIED: ${data.lhsVal} ${data.relSymbol} ${data.rhsVal} IS TRUE (T)'
            : '✗ CONTRADICTION: ${data.lhsVal} ${data.relSymbol} ${data.rhsVal} IS FALSE (F)',
        style: TextStyle(
          fontSize: 13.0,
          fontWeight: FontWeight.bold,
          color: data.isTrue ? Colors.green.shade800 : Colors.red.shade800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    vTp.paint(canvas, Offset(w / 2 - vTp.width / 2, h * 0.84));
  }

  @override
  bool shouldRepaint(covariant _TruthScalePainter oldDelegate) => true;
}

/// CustomPainter drawing a crisp Right-Angled Triangle proving Trig Ratio Truth Statements!
class _TrigTriangleTruthPainter extends CustomPainter {
  final TrueFalseCanvasData data;

  const _TrigTriangleTruthPainter({required this.data});

  void _drawText(
      Canvas canvas,
      String text,
      Offset pos, {
        double fontSize = 12.0,
        Color color = Colors.deepPurple,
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
    tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 240 || h < 100) return;

    final Offset a = Offset(w * 0.14, h * 0.80); // angle theta corner (bottom-left)
    final Offset b = Offset(w * 0.50, h * 0.80); // right-angle corner (bottom-right)
    final Offset c = Offset(w * 0.50, h * 0.18); // top-right

    final Path tri = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..close();

    canvas.drawPath(tri, Paint()..color = Colors.deepPurple.shade50);
    canvas.drawPath(
      tri,
      Paint()
        ..color = Colors.deepPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    // Right-angle square marker at B
    const double sq = 14.0;
    canvas.drawRect(
      Rect.fromLTWH(b.dx - sq, b.dy - sq, sq, sq),
      Paint()
        ..color = Colors.deepPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Angle θ label near A
    _drawText(canvas, 'θ', Offset(a.dx + 28, a.dy - 14),
        fontSize: 14.0, color: Colors.orange.shade900);

    // Side Labels
    _drawText(canvas, data.adjLabel, Offset((a.dx + b.dx) / 2, b.dy + 16),
        color: Colors.deepPurple.shade900);
    _drawText(canvas, data.oppLabel, Offset(b.dx + 44, (b.dy + c.dy) / 2),
        color: Colors.teal.shade800);
    _drawText(
      canvas,
      data.hypLabel,
      Offset((a.dx + c.dx) / 2 - 36, (a.dy + c.dy) / 2 - 10),
      color: Colors.orange.shade900,
    );

    // Side-by-side comparison box on the right
    final double rx = w * 0.78;
    _drawText(canvas, data.givenRatioLabel, Offset(rx, h * 0.28),
        fontSize: 12.5, color: Colors.deepPurple.shade900);
    _drawText(canvas, data.actualRatioLabel, Offset(rx, h * 0.50),
        fontSize: 13.0, color: Colors.green.shade800);
    _drawText(
      canvas,
      data.claimedRatioLabel,
      Offset(rx, h * 0.72),
      fontSize: 12.5,
      color: data.isTrue ? Colors.green.shade800 : Colors.red.shade800,
    );
  }

  @override
  bool shouldRepaint(covariant _TrigTriangleTruthPainter oldDelegate) => true;
}