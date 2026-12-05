import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'allied_angles_logic.dart';
import 'allied_angles_models.dart';

class AlliedAnglesScreen extends StatefulWidget {
  const AlliedAnglesScreen({super.key});

  @override
  State<AlliedAnglesScreen> createState() => _AlliedAnglesScreenState();
}

class _AlliedAnglesScreenState extends State<AlliedAnglesScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _alliedMode = 0; // 0..3
  int _fnIndex = 0; // 0..5 (sin, cos, tan, cosec, sec, cot)
  int _anchorIndex = 1; // 0..8 (defaults to 90° + θ)
  int _eqVariant = 0; // Mode 2: 0=Single Fn, 1=Homogeneous, 2=Co-Function
  int _matrixQuad = 1; // Mode 3: 0=Q1, 1=Q2, 2=Q3, 3=Q4

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();

  AlliedAngleResult? _result;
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
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
  }

  void _applyPreset(AlliedAnglePreset p) {
    setState(() {
      _alliedMode = p.alliedMode;
      _fnIndex = p.fnIndex;
      _anchorIndex = p.anchorIndex;
      _eqVariant = p.eqVariant;
      _matrixQuad = p.matrixQuad;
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
            'Please enter an allied-angle identity or trig equation question or upload an image.',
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
      You are a strict JSON extractor for SS1 Trigonometry (2) — Trigonometric Ratios of Allied Angles.
      Choose alliedMode:
      - alliedMode 0 (2-Rule Allied Machine for identity like cos(90° + θ)):
        * fnIndex: 0=sin, 1=cos, 2=tan, 3=cosec, 4=sec, 5=cot
        * anchorIndex: 0=(90°-θ), 1=(90°+θ), 2=(180°-θ), 3=(180°+θ), 4=(270°-θ), 5=(270°+θ), 6=(360°-θ), 7=(360°+θ), 8=(-θ)
        * p1: optional acute test angle θ (e.g. "25" or "").
      - alliedMode 1 (Multi-Turn / General Angle Evaluator like cos 780°, cos 294°, sin 198°):
        * fnIndex: 0=sin, 1=cos, 2=tan; p1 = angle in degrees.
      - alliedMode 2 (Trig Equation Solver in 0° <= θ <= 360°):
        * eqVariant 0 (a*fn(θ) + b = c): fnIndex 0=sin, 1=cos, 2=tan; p1=a, p2=b, p3=c (e.g. "3 cos θ - 1 = 0" -> fnIndex=1, p1="3", p2="-1", p3="0").
        * eqVariant 1 (a*sin θ = b*cos θ): p1=a, p2=b.
        * eqVariant 2 (sin θ = cos β -> fnIndex=0, OR cos θ = sin β -> fnIndex=1): p1=β in degrees.
      - alliedMode 3 (4-Quadrant Reference Matrix): matrixQuad 0=Q1, 1=Q2, 2=Q3, 3=Q4.

      Return ONLY valid JSON:
      {"alliedMode": 2, "fnIndex": 1, "anchorIndex": 0, "eqVariant": 0, "matrixQuad": 0, "p1": "3", "p2": "-1", "p3": "0"}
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
        _alliedMode =
            ((jsonMap['alliedMode'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _fnIndex = ((jsonMap['fnIndex'] as num?)?.toInt() ?? 0).clamp(0, 5);
        _anchorIndex =
            ((jsonMap['anchorIndex'] as num?)?.toInt() ?? 0).clamp(0, 8);
        _eqVariant = ((jsonMap['eqVariant'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _matrixQuad =
            ((jsonMap['matrixQuad'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please tap a Mode Card or 1-tap preset in the Visual Builder.',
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
    final res = AlliedAnglesLogic.solve(
      alliedMode: _alliedMode,
      fnIndex: _fnIndex,
      anchorIndex: _anchorIndex,
      eqVariant: _eqVariant,
      matrixQuad: _matrixQuad,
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
    String s(TextEditingController c) => c.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(c.text);

    switch (_alliedMode) {
      case 0:
        final fn = AlliedAnglesLogic.fnLaTeX[_fnIndex.clamp(0, 5)];
        final arg = AlliedAnglesLogic.anchors[_anchorIndex.clamp(0, 8)].argLaTeX;
        return '$fn($arg) = \\; ?';
      case 1:
        final fn = AlliedAnglesLogic.fnLaTeX[_fnIndex.clamp(0, 2)];
        return '$fn(${s(_p1Ctrl)}^\\circ) \\longrightarrow \\text{Horizontal KEEP \\& Vertical SWAP}';
      case 2:
        if (_eqVariant == 0) {
          final fn = AlliedAnglesLogic.fnLaTeX[_fnIndex.clamp(0, 2)];
          return '${s(_p1Ctrl)}$fn\\theta + (${s(_p2Ctrl)}) = ${s(_p3Ctrl)} \\quad (0^\\circ \\le \\theta \\le 360^\\circ)';
        }
        if (_eqVariant == 1) {
          return '${s(_p1Ctrl)}\\sin\\theta = ${s(_p2Ctrl)}\\cos\\theta \\implies \\tan\\theta = ?';
        }
        final lFn = _fnIndex == 1 ? '\\cos' : '\\sin';
        final rFn = _fnIndex == 1 ? '\\sin' : '\\cos';
        return '$lFn\\theta = $rFn(${s(_p1Ctrl)}^\\circ) \\quad (0^\\circ \\le \\theta \\le 360^\\circ)';
      default:
        return '\\textbf{Quadrant ${_matrixQuad + 1} Matrix: } \\text{All 6 Functions Across Every Q${_matrixQuad + 1} Anchor}';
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
    const presets = AlliedAnglesLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 Allied-Angle & 0°–360° Equation Examples (1-Tap):",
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
                    p.alliedMode == 3
                        ? Icons.grid_on_rounded
                        : (p.alliedMode == 2
                        ? Icons.calculate_rounded
                        : Icons.sync_alt_rounded),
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
      (id: 0, title: '2-Rule Machine', sub: 'Derive All 42+\nIdentities Live'),
      (id: 1, title: 'Dual-Path Eval', sub: 'KEEP vs SWAP\n& Multi-Turns'),
      (id: 2, title: '0°–360° Eqs', sub: 'Solve 2 ASTC\nRoots Cleanly'),
      (id: 3, title: '42-ID Matrix', sub: 'Tap Any Cell\nTo Prove It!'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Allied Angles Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _alliedMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _alliedMode = m.id;
                      _fnIndex = 0;
                      _eqVariant = 0;
                      _clearFields();
                    });
                  },
                  child: Container(
                    width: 122,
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
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: sel ? Colors.amberAccent : Colors.deepPurple,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          m.sub,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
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
          TextInputType kb =
          const TextInputType.numberWithOptions(signed: true, decimal: true),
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
            label: 'Live Allied-Angle / Equation Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Rule 1: ASTC Sign of ORIGINAL Fn • Rule 2: 180°/360° KEEP • 90°/270° SWAP!',
          ),
          const SizedBox(height: 12),

          if (_alliedMode == 0) ...[
            _buildSectionTitle("2. Choose Original Trig Function (All 6 Supported!):"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: List.generate(6, (i) {
                final bool sel = _fnIndex == i;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    AlliedAnglesLogic.fnNames[i],
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.teal.shade700,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _fnIndex = i),
                );
              }),
            ),
            const SizedBox(height: 12),
            _buildSectionTitle("3. Choose Allied Anchor (Horizontal KEEP vs Vertical SWAP):"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: AlliedAnglesLogic.anchors.map((a) {
                final bool sel = _anchorIndex == a.index;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    a.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: a.isVerticalAnchor
                      ? Colors.deepOrange.shade700
                      : Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _anchorIndex = a.index),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            slot(
              _p1Ctrl,
              'Optional Acute Test Angle θ (°)',
              'e.g. 25 (default 25°)',
            ),
          ] else if (_alliedMode == 1) ...[
            _buildSectionTitle("2. Choose Function & Enter Any Angle (Including > 360°):"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: List.generate(3, (i) {
                final sel = _fnIndex == i;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    AlliedAnglesLogic.fnNames[i],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.teal.shade700,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _fnIndex = i),
                );
              }),
            ),
            const SizedBox(height: 10),
            slot(
              _p1Ctrl,
              'Angle θ in Degrees (−1080° to +1080°)',
              'e.g. 780, 294, 198, or 326',
            ),
          ] else if (_alliedMode == 2) ...[
            _buildSectionTitle("2. Choose Trig Equation Form (0° ≤ θ ≤ 360°):"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'a·fn(θ) + b = c'),
                (id: 1, l: 'a·sin θ = b·cos θ'),
                (id: 2, l: 'sin θ = cos β / cos θ = sin β'),
              ].map((o) {
                final sel = _eqVariant == o.id;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.teal.shade700,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() {
                      _eqVariant = o.id;
                      _fnIndex = 0;
                      _clearFields();
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            if (_eqVariant == 0) ...[
              Wrap(
                spacing: 8,
                children: List.generate(3, (i) {
                  final sel = _fnIndex == i;
                  return ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      AlliedAnglesLogic.fnNames[i],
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
                    onSelected: (_) => setState(() => _fnIndex = i),
                  );
                }),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Coeff a', 'e.g. 3')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'Const b', 'e.g. -1')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'RHS c', 'e.g. 0')),
                ],
              ),
            ] else if (_eqVariant == 1) ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Coeff a (sin θ)', 'e.g. 3')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Coeff b (cos θ)', 'e.g. 2')),
                ],
              ),
            ] else ...[
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      'sin θ = cos β',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: _fnIndex == 0 ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: _fnIndex == 0,
                    selectedColor: Colors.deepPurple,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _fnIndex = 0),
                  ),
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      'cos θ = sin β',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: _fnIndex == 1 ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: _fnIndex == 1,
                    selectedColor: Colors.deepPurple,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _fnIndex = 1),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              slot(_p1Ctrl, 'Known Angle β (°)', 'e.g. 60'),
            ],
          ] else ...[
            // Mode 3: Quadrant Selector for 42-Identity Matrix
            _buildSectionTitle("2. Pick Quadrant Tab for the 42-Identity Matrix:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Q1 (All +)'),
                (id: 1, l: 'Q2 (Sin +)'),
                (id: 2, l: 'Q3 (Tan +)'),
                (id: 3, l: 'Q4 (Cos +)'),
              ].map((q) {
                final sel = _matrixQuad == q.id;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    q.l,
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
                  onSelected: (_) {
                    setState(() => _matrixQuad = q.id);
                    _solveManual();
                  },
                );
              }).toList(),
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
                  "🔄 Allied Builder",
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
                    "Snap a photo or type any Allied-Angle identity, Multi-Turn angle (>360°), or 0°–360° trig equation like 3 sin θ = 2 cos θ!",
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
                  child: const Text("Remove", style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          TextField(
            controller: _aiController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: "Allied Angles / Trig Equation Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Solve 3 cos θ − 1 = 0 for values of θ between 0° and 360°.",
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
                "Extract & Launch Allied Solver",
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
            icon: const Icon(Icons.sync_alt_rounded, color: Colors.white),
            label: Text(
              _alliedMode == 3
                  ? "Open Interactive 42-Identity Matrix"
                  : (_alliedMode == 0
                  ? "Derive Allied Identity Live"
                  : "Solve & Plot on Unit Circle"),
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

  /// Overflow-Safe 4-Quadrant Allied-Angle Reference Matrix (All 42+ Identities!).
  /// Uses explicit `FixedColumnWidth` + `FittedBox` so `Math.tex` NEVER overflows.
  /// Tapping ANY cell jumps straight to its live 4-step proof in Mode 0!
  Widget _buildReferenceMatrixCard(AlliedAngleResult res) {
    final int colCount = res.matrixHeaders.length;
    final Map<int, TableColumnWidth> colWidths = {
      0: const FixedColumnWidth(72),
      for (int c = 0; c < colCount; c++) c + 1: const FixedColumnWidth(134),
    };

    Widget headerCell(String text) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12.5,
            color: Colors.indigo,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.indigo.shade300, width: 1.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.grid_on_rounded, color: Colors.indigo.shade800, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Quadrant ${res.matrixQuad + 1} Allied-Angle Matrix (Tap Any Identity to Prove Live!)',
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
                border: TableBorder.all(
                  color: Colors.indigo.shade100,
                  width: 1.0,
                ),
                columnWidths: colWidths,
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: Colors.indigo.shade100),
                    children: [
                      headerCell('Fn'),
                      for (final h in res.matrixHeaders) headerCell(h),
                    ],
                  ),
                  for (final row in res.matrixRows)
                    TableRow(
                      decoration: const BoxDecoration(color: Colors.white),
                      children: [
                        Container(
                          height: 48,
                          alignment: Alignment.center,
                          child: Text(
                            row.fnLabel,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        for (final cell in row.cells)
                          InkWell(
                            onTap: () {
                              setState(() {
                                _alliedMode = 0;
                                _fnIndex = row.fnIndex;
                                _anchorIndex = cell.anchorIndex;
                                _p1Ctrl.text = '25';
                              });
                              _solveManual();
                            },
                            child: Container(
                              height: 48,
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.center,
                                child: Math.tex(
                                  cell.resultLaTeX,
                                  textStyle: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: cell.resultLaTeX.startsWith('-')
                                        ? Colors.red.shade700
                                        : Colors.green.shade800,
                                  ),
                                ),
                              ),
                            ),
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

  Widget _buildPlaybackControlBar(AlliedAngleResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final AlliedAngleStep activeInfo =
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
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.deepPurple,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  _showAllSteps ? 'All $total Steps' : 'Step $_playbackStep / $total',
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
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
                        ? '**Complete Allied Unit Circle Shown!** Tap **Step 1** or any step card below to spotlight the anchor axis & ASTC sign.'
                        : '**Rule: ${activeInfo.ruleUsed}** — ${activeInfo.title}',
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
      AlliedCanvasData cd,
      double canvasWidth,
      double canvasHeight,
      ) {
    final int visibleUpTo = _showAllSteps ? cd.totalSteps : _playbackStep;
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
              decoration: BoxDecoration(
                color: const Color(0xFFFBFCFF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CustomPaint(
                  painter: _AlliedUnitCirclePainter(
                    data: cd,
                    visibleUpToStep: visibleUpTo,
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

    final AlliedCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    const double canvasHeight = 560.0;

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
        if (_result!.matrixRows.isNotEmpty) ...[
          _buildReferenceMatrixCard(_result!),
          const SizedBox(height: 22),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Allied-Angles Unit Circle:",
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
          "2. Verified Identities, Dual Paths & Solutions:",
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
            padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight on Circle!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((AlliedAngleStep st) {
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
                            : '🔄 Rule: ${st.ruleUsed}',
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
          'Allied Angles & Equations',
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

/// Exact Cartesian Allied-Angle Unit-Circle CustomPainter with 1:1 Aspect Ratio!
class _AlliedUnitCirclePainter extends CustomPainter {
  final AlliedCanvasData data;
  final int visibleUpToStep;
  final int highlightStep;

  const _AlliedUnitCirclePainter({
    required this.data,
    required this.visibleUpToStep,
    required this.highlightStep,
  });

  Color _colorForRole(AlliedLayerRole role, bool isActive) {
    if (isActive) return Colors.deepOrange;
    switch (role) {
      case AlliedLayerRole.axisLine:
        return Colors.blueGrey.shade600;
      case AlliedLayerRole.unitCircle:
        return Colors.deepPurple.shade600;
      case AlliedLayerRole.referenceRay:
        return Colors.teal.shade700;
      case AlliedLayerRole.alliedRay:
        return Colors.red.shade700;
      case AlliedLayerRole.secondRay:
        return Colors.indigo.shade700;
      case AlliedLayerRole.anchorAxis:
        return Colors.deepOrange.shade700;
      case AlliedLayerRole.angleArc:
        return Colors.green.shade700;
      case AlliedLayerRole.guideline:
        return Colors.blueGrey.shade300;
    }
  }

  void _drawDashed(Canvas canvas, Offset a, Offset b, Paint p) {
    final double d = (b - a).distance;
    if (d <= 0) return;
    final Offset dir = (b - a) / d;
    for (double t = 0; t < d; t += 8) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + 4.5, d), p);
    }
  }

  void _drawArrowHead(Canvas canvas, Offset tip, double ang, Paint p,
      {double hl = 8.0}) {
    canvas.drawLine(
      tip,
      Offset(tip.dx - hl * math.cos(ang - 0.44),
          tip.dy - hl * math.sin(ang - 0.44)),
      p,
    );
    canvas.drawLine(
      tip,
      Offset(tip.dx - hl * math.cos(ang + 0.44),
          tip.dy - hl * math.sin(ang + 0.44)),
      p,
    );
  }

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.0,
        Color color = Colors.black87,
        bool pillBg = false,
        Color? bgCol,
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
        RRect.fromRectAndRadius(r, const Radius.circular(7)),
        Paint()..color = bgCol ?? const Color.fromRGBO(255, 255, 255, 0.94),
      );
    }
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 100 || size.height < 100) return;

    // 1. Drafting paper background grid
    final Paint bgGrid = Paint()
      ..color = Colors.blueGrey.shade50
      ..strokeWidth = 0.8;
    for (double x = 0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), bgGrid);
    }
    for (double y = 0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), bgGrid);
    }

    // 2. Strict 1:1 uniform square coordinate mapping centred at O(0, 0)
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double unitR = math.min(size.width, size.height) * 0.36;

    Offset toCanvas(double wx, double wy) =>
        Offset(center.dx + wx * unitR, center.dy - wy * unitR);

    // 3. Soft Quadrant Highlight Wedges
    for (final q in data.highlightQuadrants) {
      if (q < 1 || q > 4) continue;
      final double startDeg = (q - 1) * 90.0;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: unitR),
        -startDeg * math.pi / 180.0,
        -math.pi / 2,
        true,
        Paint()
          ..color = Colors.deepPurple.withAlpha(22)
          ..style = PaintingStyle.fill,
      );
    }

    // 4. Unit Circle Circumference
    canvas.drawCircle(
      center,
      unitR,
      Paint()
        ..color = Colors.deepPurple.shade500
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // 5. Cartesian Axes & Boundary Labels
    final Paint axisP = Paint()
      ..color = Colors.blueGrey.shade600
      ..strokeWidth = 1.7;
    final Offset xNeg = toCanvas(-1.32, 0);
    final Offset xPos = toCanvas(1.32, 0);
    final Offset yNeg = toCanvas(0, -1.26);
    final Offset yPos = toCanvas(0, 1.26);
    canvas.drawLine(xNeg, xPos, axisP);
    canvas.drawLine(yNeg, yPos, axisP);
    _drawArrowHead(canvas, xPos, 0, axisP, hl: 7.5);
    _drawArrowHead(canvas, xNeg, math.pi, axisP, hl: 7.5);
    _drawArrowHead(canvas, yPos, -math.pi / 2, axisP, hl: 7.5);
    _drawArrowHead(canvas, yNeg, math.pi / 2, axisP, hl: 7.5);

    _drawText(canvas, '0° / 360° (KEEP)', Offset(xPos.dx - 22, xPos.dy + 14),
        fontSize: 9.8, color: Colors.blueGrey.shade800);
    _drawText(canvas, '180° (KEEP)', Offset(xNeg.dx + 18, xNeg.dy + 14),
        fontSize: 9.8, color: Colors.blueGrey.shade800);
    _drawText(canvas, '90° (SWAP)', Offset(yPos.dx + 38, yPos.dy + 6),
        fontSize: 9.8, color: Colors.deepOrange.shade800);
    _drawText(canvas, '270° (SWAP)', Offset(yNeg.dx + 40, yNeg.dy - 6),
        fontSize: 9.8, color: Colors.deepOrange.shade800);

    _drawText(canvas, 'Q1: All (+)', toCanvas(1.06, 0.96),
        fontSize: 10.4, color: Colors.deepPurple.shade400);
    _drawText(canvas, 'Q2: Sin (+)', toCanvas(-1.06, 0.96),
        fontSize: 10.4, color: Colors.deepPurple.shade400);
    _drawText(canvas, 'Q3: Tan (+)', toCanvas(-1.06, -0.96),
        fontSize: 10.4, color: Colors.deepPurple.shade400);
    _drawText(canvas, 'Q4: Cos (+)', toCanvas(1.06, -0.96),
        fontSize: 10.4, color: Colors.deepPurple.shade400);

    // 6. Shaded Reference Triangle Regions
    for (final fill in data.fills) {
      if (fill.stepIndex > visibleUpToStep || fill.vertices.length < 3) continue;
      final bool isActive = highlightStep != -1 &&
          (fill.stepIndex == highlightStep ||
              fill.activeOnSteps.contains(highlightStep));
      final Path path = Path();
      final Offset first = toCanvas(fill.vertices[0].x, fill.vertices[0].y);
      path.moveTo(first.dx, first.dy);
      for (int i = 1; i < fill.vertices.length; i++) {
        final Offset p = toCanvas(fill.vertices[i].x, fill.vertices[i].y);
        path.lineTo(p.dx, p.dy);
      }
      path.close();
      final Color col = _colorForRole(fill.role, isActive);
      canvas.drawPath(
        path,
        Paint()
          ..color = col.withAlpha(isActive ? 54 : 26)
          ..style = PaintingStyle.fill,
      );
    }

    // 7. General Rotation Spirals
    for (final sp in data.spirals) {
      if (sp.stepIndex > visibleUpToStep || sp.totalSweepDeg.abs() < 1e-4) {
        continue;
      }
      final bool isActive = highlightStep != -1 &&
          (sp.stepIndex == highlightStep ||
              sp.activeOnSteps.contains(highlightStep));
      final Color col = _colorForRole(sp.role, isActive);
      final Paint spiralP = Paint()
        ..color = col
        ..style = PaintingStyle.stroke
        ..strokeWidth = isActive ? 2.7 : 2.0
        ..strokeCap = StrokeCap.round;

      final int samples = math.max(24, (sp.totalSweepDeg.abs() / 4.0).round());
      final Path path = Path();
      Offset prevPt = center;
      Offset lastPt = center;
      for (int i = 0; i <= samples; i++) {
        final double t = i / samples;
        final double rad = (sp.totalSweepDeg * t) * math.pi / 180.0;
        final double r = sp.startRadius + (sp.endRadius - sp.startRadius) * t;
        final Offset pt = toCanvas(r * math.cos(rad), r * math.sin(rad));
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
        prevPt = lastPt;
        lastPt = pt;
      }
      canvas.drawPath(path, spiralP);
      _drawArrowHead(
        canvas,
        lastPt,
        math.atan2(lastPt.dy - prevPt.dy, lastPt.dx - prevPt.dx),
        spiralP,
        hl: 7.0,
      );
      if (sp.label.isNotEmpty) {
        final double midRad = (sp.totalSweepDeg * 0.52) * math.pi / 180.0;
        final double midR = (sp.startRadius + sp.endRadius) / 2.0 + 0.14;
        _drawText(
          canvas,
          sp.label,
          toCanvas(midR * math.cos(midRad), midR * math.sin(midRad)),
          fontSize: 10.2,
          color: col,
          pillBg: true,
        );
      }
    }

    // 8. Acute Arcs
    for (final arc in data.arcs) {
      if (arc.stepIndex > visibleUpToStep) continue;
      final bool isActive = highlightStep != -1 &&
          (arc.stepIndex == highlightStep ||
              arc.activeOnSteps.contains(highlightStep));
      final Offset c = toCanvas(arc.cx, arc.cy);
      final double rPx = arc.radius * unitR;
      final Color col = _colorForRole(arc.role, isActive);

      if (arc.fillSector) {
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: rPx),
          -arc.startAngleRad,
          -arc.sweepAngleRad,
          true,
          Paint()
            ..color = col.withAlpha(isActive ? 58 : 26)
            ..style = PaintingStyle.fill,
        );
      }
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: rPx),
        -arc.startAngleRad,
        -arc.sweepAngleRad,
        false,
        Paint()
          ..color = col
          ..style = PaintingStyle.stroke
          ..strokeWidth = isActive ? 2.6 : 1.9,
      );
    }

    // 9. Right Angles
    for (final ra in data.rightAngles) {
      if (ra.stepIndex > visibleUpToStep) continue;
      final double s = ra.sizeWorld;
      final Offset p0 = toCanvas(ra.vx, ra.vy);
      final Offset p1 = toCanvas(
        ra.vx + s * math.cos(ra.angle1Rad),
        ra.vy + s * math.sin(ra.angle1Rad),
      );
      final Offset p2 = toCanvas(
        ra.vx + s * math.cos(ra.angle2Rad),
        ra.vy + s * math.sin(ra.angle2Rad),
      );
      final Offset pc = Offset(p1.dx + p2.dx - p0.dx, p1.dy + p2.dy - p0.dy);
      final Paint rp = Paint()
        ..color = Colors.teal.shade800
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke;
      canvas.drawLine(p1, pc, rp);
      canvas.drawLine(pc, p2, rp);
    }

    // 10. Rays, Highlighted Anchor Axes & Dashed Projections
    for (final ln in data.lines) {
      if (ln.stepIndex > visibleUpToStep) continue;
      final bool isActive = highlightStep != -1 &&
          (ln.stepIndex == highlightStep ||
              ln.activeOnSteps.contains(highlightStep));
      final Offset p1 = toCanvas(ln.x1, ln.y1);
      final Offset p2 = toCanvas(ln.x2, ln.y2);
      final Color col = _colorForRole(ln.role, isActive);

      final Paint sp = Paint()
        ..color = col
        ..strokeWidth = ln.role == AlliedLayerRole.guideline
            ? 1.4
            : (ln.role == AlliedLayerRole.anchorAxis
            ? (isActive ? 3.8 : 2.6)
            : (isActive ? 3.2 : 2.5))
        ..strokeCap = StrokeCap.round;

      if (ln.isDashed) {
        _drawDashed(canvas, p1, p2, sp);
      } else {
        canvas.drawLine(p1, p2, sp);
      }

      if (ln.arrowEnd) {
        _drawArrowHead(
          canvas,
          p2,
          math.atan2(p2.dy - p1.dy, p2.dx - p1.dx),
          sp,
          hl: 8.5,
        );
      }

      if (ln.midLabel.isNotEmpty) {
        final Offset mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
        _drawText(
          canvas,
          ln.midLabel,
          Offset(
            (mid.dx + ln.labelOffsetX).clamp(62.0, size.width - 62.0),
            (mid.dy + ln.labelOffsetY).clamp(16.0, size.height - 16.0),
          ),
          fontSize: 10.2,
          color: isActive ? Colors.deepOrange.shade900 : col,
          pillBg: true,
        );
      }
    }

    // 11. Points & Vertex Labels
    for (final pt in data.points) {
      if (pt.stepIndex > visibleUpToStep) continue;
      final Offset c = toCanvas(pt.x, pt.y);
      canvas.drawCircle(
        c,
        pt.isHighlight ? 4.8 : 3.2,
        Paint()
          ..color = pt.isHighlight
              ? Colors.red.shade700
              : Colors.deepPurple.shade900,
      );
      _drawText(
        canvas,
        pt.label,
        Offset(
          (c.dx + pt.labelDx).clamp(28.0, size.width - 28.0),
          (c.dy + pt.labelDy).clamp(16.0, size.height - 16.0),
        ),
        fontSize: 11.4,
        color: pt.isHighlight ? Colors.red.shade900 : Colors.deepPurple.shade900,
        pillBg: pt.label.length > 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AlliedUnitCirclePainter oldDelegate) => true;
}