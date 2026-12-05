import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'sine_cosine_tangent_logic.dart';
import 'sine_cosine_tangent_models.dart';

class SineCosineTangentScreen extends StatefulWidget {
  const SineCosineTangentScreen({super.key});

  @override
  State<SineCosineTangentScreen> createState() =>
      _SineCosineTangentScreenState();
}

class _SineCosineTangentScreenState extends State<SineCosineTangentScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _sctMode = 0; // 0..4
  int _variant = 0;
  int _refCorner = 0; // Mode 0 Variant 0: 0 = ∠B, 1 = ∠C
  int _exprPreset = 0; // Mode 4 expression selector (0..5)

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

  TrigRatioResult? _result;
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
    _refCorner = 0;
    _exprPreset = 0;
  }

  void _applyPreset(TrigRatioPreset p) {
    setState(() {
      _sctMode = p.sctMode;
      _variant = p.variant;
      _refCorner = p.refCorner;
      _exprPreset = p.exprPreset;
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
            'Please enter a sine, cosine, or tangent question or upload an image.',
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
      // Replace with your project's Gemini API key or --dart-define=GEMINI_API_KEY=...
      const String apiKey = String.fromEnvironment(
        'GEMINI_API_KEY',
        defaultValue: 'AQ.Ab8RN6KkjCtOzLWqngmHJauciZcFBcOm0yrBvlw5O_-NEU_A9w',
      );
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: apiKey);

      final promptText = '''
      You are a strict JSON extractor for SS1 Trigonometry (1) — Sine, Cosine & Tangent.
      Choose sctMode & variant:
      - sctMode 0 (SOH-CAH-TOA Labeller & Similarity): variant 0 (Right Triangle Labeller: p1=Vertical Leg AC, p2=Base Leg AB, p3=Hyp BC optional, refCorner: 0=∠B, 1=∠C), variant 1 (Nested Similar Triangles: p1=Base, p2=Height).
      - sctMode 1 (4-Figure Trig Table / Obtuse Angle): p1=angle in degrees (0 < θ < 180).
      - sctMode 2 (Inverse Trig Finder): variant 0=All 3, 1=sin⁻¹ only, 2=cos⁻¹ only, 3=tan⁻¹ only; p1=ratio decimal/fraction.
      - sctMode 3 (Find Remaining Acute Angles / Smallest Angle From Sides): p1=Leg 1, p2=Leg 2, p3=Hypotenuse (optional).
      - sctMode 4 (Given One Ratio -> Evaluate Expression): variant 0=given sin, 1=given cos, 2=given tan; p1=fraction or decimal (e.g. "1/2", "0.6", "8/15");
        exprPreset: 0=All 3 Ratios Only, 1=(cos x+sin x)/(2sin x+cos x), 2=2cos x+3sin x, 3=(sin θ+cos θ)/(cos θ(1-cos θ)), 4=(sin θ-1)/(cos θ(1-cos θ)), 5=custom p4*sin + p5*cos + p6*tan.

      Return ONLY valid JSON:
      {"sctMode": 4, "variant": 2, "refCorner": 0, "exprPreset": 1, "p1": "1/2", "p2": "", "p3": "", "p4": "", "p5": "", "p6": ""}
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
        _sctMode = ((jsonMap['sctMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _refCorner = ((jsonMap['refCorner'] as num?)?.toInt() ?? 0).clamp(0, 1);
        _exprPreset =
            ((jsonMap['exprPreset'] as num?)?.toInt() ?? 0).clamp(0, 5);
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
    final res = SineCosineTangentLogic.solve(
      sctMode: _sctMode,
      variant: _variant,
      refCorner: _refCorner,
      exprPreset: _exprPreset,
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
    String s(TextEditingController c) => c.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(c.text);

    switch (_sctMode) {
      case 0:
        return _variant == 0
            ? '\\text{Ref } \\hat{${_refCorner == 0 ? "B" : "C"}}: \\; |AC|=${s(_p1Ctrl)}, \\; |AB|=${s(_p2Ctrl)}, \\; |BC|=${s(_p3Ctrl)}'
            : '\\text{Nested Similar } \\triangle\\text{s: Base } ${s(_p1Ctrl)}, \\; \\text{Height } ${s(_p2Ctrl)}';
      case 1:
        return '\\sin(${s(_p1Ctrl)}^\\circ), \\quad \\cos(${s(_p1Ctrl)}^\\circ), \\quad \\tan(${s(_p1Ctrl)}^\\circ)';
      case 2:
        if (_variant == 1) return '\\theta = \\sin^{-1}(${s(_p1Ctrl)})';
        if (_variant == 2) return '\\theta = \\cos^{-1}(${s(_p1Ctrl)})';
        if (_variant == 3) return '\\theta = \\tan^{-1}(${s(_p1Ctrl)})';
        return '\\sin^{-1}, \\; \\cos^{-1}, \\; \\tan^{-1}\\text{ of } ${s(_p1Ctrl)}';
      case 3:
        return '\\text{Right } \\triangle: \\; |AC|=${s(_p1Ctrl)}, \\; |AB|=${s(_p2Ctrl)}, \\; |BC|=${s(_p3Ctrl)} \\to \\hat{B}, \\; \\hat{C}';
      default:
        final fn = _variant == 0 ? 'sin' : (_variant == 1 ? 'cos' : 'tan');
        return '\\text{Given } \\$fn\\theta = ${s(_p1Ctrl)} \\implies \\text{Exact Ratios \\& Expression}';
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
    const presets = SineCosineTangentLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Sine, Cosine & Tangent Examples (1-Tap):",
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
      (id: 0, title: 'SOH-CAH-TOA', sub: 'Labeller &\nSimilarity'),
      (id: 1, title: '4-Fig Tables', sub: 'Acute & Obtuse\nQuadrant II'),
      (id: 2, title: 'Inverse Trig', sub: 'sin⁻¹, cos⁻¹, tan⁻¹\n& 3rd Angle'),
      (id: 3, title: 'Find Angles', sub: 'From Sides &\nSmallest ∠'),
      (id: 4, title: 'Given Ratio', sub: 'Unlock All 3 &\nWAEC Exprs'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Sine, Cosine & Tangent Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _sctMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _sctMode = m.id;
                      _variant = 0;
                      _clearFields();
                    });
                  },
                  child: Container(
                    width: 120,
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

  Widget _buildVariantSelector() {
    List<({int id, String label})> opts;
    switch (_sctMode) {
      case 0:
        opts = const [
          (id: 0, label: 'Interactive SOH-CAH-TOA Labeller'),
          (id: 1, label: 'Nested Similar Triangles Scale Demo'),
        ];
        break;
      case 2:
        opts = const [
          (id: 0, label: 'All 3 (sin⁻¹, cos⁻¹, tan⁻¹)'),
          (id: 1, label: 'sin⁻¹ Only'),
          (id: 2, label: 'cos⁻¹ Only'),
          (id: 3, label: 'tan⁻¹ Only'),
        ];
        break;
      case 4:
        opts = const [
          (id: 0, label: 'Given sin θ'),
          (id: 1, label: 'Given cos θ'),
          (id: 2, label: 'Given tan θ'),
        ];
        break;
      default:
        return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: opts.map((o) {
        final bool sel = _variant == o.id;
        return ChoiceChip(
          visualDensity: VisualDensity.compact,
          label: Text(
            o.label,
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
              _variant = o.id;
              if (_sctMode == 0) _clearFields();
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildVisualInputs() {
    Widget slot(
        TextEditingController ctrl,
        String label,
        String hint, {
          TextInputType kb = const TextInputType.numberWithOptions(decimal: true),
        }) =>
        MathSlotBox(
          controller: ctrl,
          label: label,
          hint: hint,
          keyboardType: kb,
          onChanged: () => setState(() {}),
        );

    final bool hasVariants = _sctMode == 0 || _sctMode == 2 || _sctMode == 4;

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
            label: 'Live SOH-CAH-TOA / Ratio Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Includes Live OPP/ADJ/HYP Role Swapping + 4-Figure Table Rules + Exact Surd Simplifier!',
          ),
          if (hasVariants) ...[
            const SizedBox(height: 12),
            _buildSectionTitle("2. Choose Mode Option:"),
            const SizedBox(height: 6),
            _buildVariantSelector(),
          ],
          const SizedBox(height: 12),
          _buildSectionTitle("3. Enter Triangle Sides, Angle or Trig Ratio:"),
          const SizedBox(height: 8),

          // Mode 0: SOH-CAH-TOA Labeller & Similarity Explorer
          if (_sctMode == 0) ...[
            if (_variant == 0) ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Vertical |AC|', 'e.g. 6')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'Base |AB|', 'e.g. 8')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Hyp |BC| (Opt)', 'e.g. 10')),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      'Stand at Corner ∠B (Bottom-Right)',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: _refCorner == 0 ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: _refCorner == 0,
                    selectedColor: Colors.deepPurple,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _refCorner = 0),
                  ),
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      'Stand at Corner ∠C (Top-Left)',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: _refCorner == 1 ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: _refCorner == 1,
                    selectedColor: Colors.deepPurple,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _refCorner = 1),
                  ),
                ],
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Base |AB| (cm)', 'e.g. 3')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Height |BP| (cm)', 'e.g. 2.8')),
                ],
              ),
            ],
          ]
          // Mode 1: 4-Figure Trig Table & Obtuse Quadrant II
          else if (_sctMode == 1) ...[
            slot(_p1Ctrl, 'Angle θ in Degrees (0° < θ < 180°)', 'e.g. 41, 81.3, 135'),
          ]
          // Mode 2: Inverse Trig Angle Finder
          else if (_sctMode == 2) ...[
              slot(
                _p1Ctrl,
                'Trig Ratio Value (Decimal or Fraction)',
                'e.g. 0.6000, 0.7, or 3/5',
                kb: TextInputType.text,
              ),
            ]
            // Mode 3: Remaining Acute Angles From Sides (Smallest Angle Rule!)
            else if (_sctMode == 3) ...[
                Text(
                  'Enter ANY 2 or all 3 sides of the right triangle (leave unknown side blank):',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.grey.shade700,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(child: slot(_p1Ctrl, 'Leg |AC|', 'e.g. 5')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p2Ctrl, 'Leg |AB|', 'e.g. 8')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p3Ctrl, 'Hyp |BC| (Opt)', 'Opt')),
                  ],
                ),
              ]
              // Mode 4: Given One Ratio -> Unlock All & Evaluate Expression
              else ...[
                  slot(
                    _p1Ctrl,
                    'Given ${_variant == 0 ? "sin θ" : (_variant == 1 ? "cos θ" : "tan θ")} (Fraction or Decimal)',
                    'e.g. 1/2, 0.6, or 8/15',
                    kb: TextInputType.text,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Choose Expression to Evaluate (Exact Surd & Fraction Engine):',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple.shade800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: const [
                      (id: 0, l: 'All 3 Ratios Only'),
                      (id: 1, l: '(cos+sin)/(2sin+cos)'),
                      (id: 2, l: '2cos + 3sin'),
                      (id: 3, l: '(sin+cos)/[cos(1−cos)]'),
                      (id: 4, l: '(sin−1)/[cos(1−cos)]'),
                      (id: 5, l: 'Custom p·sin+q·cos+r·tan'),
                    ].map((o) {
                      final sel = _exprPreset == o.id;
                      return ChoiceChip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          o.l,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: sel ? Colors.white : Colors.deepPurple,
                          ),
                        ),
                        selected: sel,
                        selectedColor: Colors.deepPurple,
                        backgroundColor: Colors.white,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _exprPreset = o.id),
                      );
                    }).toList(),
                  ),
                  if (_exprPreset == 5) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: slot(_p4Ctrl, 'Coeff p (sin)', 'e.g. 3',
                              kb: const TextInputType.numberWithOptions(signed: true, decimal: true)),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: slot(_p5Ctrl, 'Coeff q (cos)', 'e.g. 2',
                              kb: const TextInputType.numberWithOptions(signed: true, decimal: true)),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: slot(_p6Ctrl, 'Coeff r (tan)', 'e.g. 0',
                              kb: const TextInputType.numberWithOptions(signed: true, decimal: true)),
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
                  "📐 SOH-CAH-TOA Builder",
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
                    "Snap a photo or type any SOH-CAH-TOA, 4-Figure Table, Obtuse Angle, Inverse Trig, or Given-Ratio WAEC problem!",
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
              labelText: "Trigonometric Ratio Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Given that sin x = 0.6, evaluate 2cos x + 3sin x without tables.",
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
                "Extract & Launch Step-by-Step Solver",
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
              "Solve & Visualise Step-by-Step",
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

  /// Renders the live Activity 15.1 Similar Triangles Ratio Table!
  Widget _buildSimilarityTableCard(List<SimilarTriTableRow> rows) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.teal.shade300, width: 1.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.table_chart_rounded, color: Colors.teal.shade800, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Live Similar Triangles Table — Notice sin θ, cos θ, tan θ NEVER Change!',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Colors.teal.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(Colors.teal.shade100),
              dataRowColor: WidgetStateProperty.all(Colors.white),
              columnSpacing: 16,
              horizontalMargin: 10,
              columns: const [
                DataColumn(label: Text('Triangle', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))),
                DataColumn(label: Text('Base (ADJ)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))),
                DataColumn(label: Text('Height (OPP)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))),
                DataColumn(label: Text('Hyp (HYP)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))),
                DataColumn(label: Text('sin θ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple))),
                DataColumn(label: Text('cos θ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple))),
                DataColumn(label: Text('tan θ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple))),
              ],
              rows: rows.map((r) {
                return DataRow(cells: [
                  DataCell(Text(r.triangleName, style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(r.baseAdj)),
                  DataCell(Text(r.oppHeight)),
                  DataCell(Text(r.hypLength)),
                  DataCell(Text(r.sinVal, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green))),
                  DataCell(Text(r.cosVal, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green))),
                  DataCell(Text(r.tanVal, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green))),
                ]);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControlBar(TrigRatioResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final TrigRatioStep activeInfo =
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
                        ? '**Complete Trigonometry Diagram Shown!** Tap **Step 1** or any step card below to spotlight each SOH-CAH-TOA move.'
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
      TrigCanvasData cd,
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
                  painter: _TrigRatioPainter(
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

    final TrigCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    const double canvasHeight = 540.0;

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
                "1. Interactive SOH-CAH-TOA & Ratio Board:",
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
        if (_result!.similarityTableRows.isNotEmpty) ...[
          const SizedBox(height: 22),
          _buildSimilarityTableCard(_result!.similarityTableRows),
        ],
        const SizedBox(height: 30),
        const Text(
          "2. Verified Answers, Exact Ratios & Checks:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight on Board!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((TrigRatioStep st) {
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
                            : '📐 Rule: ${st.ruleUsed}',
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
          'Sine, Cosine & Tangent',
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

/// Exact Euclidean SOH-CAH-TOA & Quadrant II CustomPainter with Step-by-Step Spotlight!
/// Renders colour-coded OPP (crimson), ADJ (teal), HYP (deep purple) sides, right-angle
/// corners, nested similar triangles, and Quadrant II coordinate diagrams.
class _TrigRatioPainter extends CustomPainter {
  final TrigCanvasData data;
  final int visibleUpToStep;
  final int highlightStep;

  const _TrigRatioPainter({
    required this.data,
    required this.visibleUpToStep,
    required this.highlightStep,
  });

  Color _colorForRole(TrigLayerRole role, bool isActive) {
    if (isActive) return Colors.deepOrange;
    switch (role) {
      case TrigLayerRole.oppositeSide:
        return Colors.red.shade700;
      case TrigLayerRole.adjacentSide:
        return Colors.teal.shade700;
      case TrigLayerRole.hypotenuseSide:
        return Colors.deepPurple.shade700;
      case TrigLayerRole.auxiliaryLine:
        return Colors.indigo.shade600;
      case TrigLayerRole.targetResult:
        return Colors.green.shade700;
      case TrigLayerRole.guideline:
        return Colors.blueGrey.shade400;
    }
  }

  void _drawDashed(Canvas canvas, Offset a, Offset b, Paint p) {
    final double d = (b - a).distance;
    if (d <= 0) return;
    final Offset dir = (b - a) / d;
    for (double t = 0; t < d; t += 9) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + 5, d), p);
    }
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

    // 1. Subtle drafting paper background grid
    final Paint bgGrid = Paint()
      ..color = Colors.blueGrey.shade50
      ..strokeWidth = 0.8;
    for (double x = 0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), bgGrid);
    }
    for (double y = 0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), bgGrid);
    }

    // 2. Fixed world bounding box across ALL elements (zero viewport jump!)
    double minX = double.infinity;
    double maxX = double.negativeInfinity;
    double minY = double.infinity;
    double maxY = double.negativeInfinity;

    void include(double x, double y) {
      if (x < minX) minX = x;
      if (x > maxX) maxX = x;
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
    }

    for (final pt in data.points) {
      include(pt.x, pt.y);
    }
    for (final ln in data.lines) {
      include(ln.x1, ln.y1);
      include(ln.x2, ln.y2);
    }
    for (final arc in data.arcs) {
      for (int i = 0; i <= 8; i++) {
        final double a = arc.startAngleRad + arc.sweepAngleRad * i / 8.0;
        include(
          arc.cx + (arc.radius + arc.labelRadiusOffset) * math.cos(a),
          arc.cy + (arc.radius + arc.labelRadiusOffset) * math.sin(a),
        );
      }
    }

    if (!minX.isFinite) return;
    final double wSpan = math.max(maxX - minX, 2.5);
    final double hSpan = math.max(maxY - minY, 2.5);
    const double pad = 48.0;

    final double scale =
    math.min((size.width - pad * 2) / wSpan, (size.height - pad * 2) / hSpan);
    final double midX = (minX + maxX) / 2;
    final double midY = (minY + maxY) / 2;

    Offset toCanvas(double wx, double wy) => Offset(
      size.width / 2 + (wx - midX) * scale,
      size.height / 2 - (wy - midY) * scale,
    );

    // 3. Draw Soft Shaded Triangle Fills
    for (final fill in data.fills) {
      if (fill.stepIndex > visibleUpToStep || fill.vertices.length < 3) continue;
      final Path path = Path();
      final Offset first = toCanvas(fill.vertices[0].x, fill.vertices[0].y);
      path.moveTo(first.dx, first.dy);
      for (int i = 1; i < fill.vertices.length; i++) {
        final Offset p = toCanvas(fill.vertices[i].x, fill.vertices[i].y);
        path.lineTo(p.dx, p.dy);
      }
      path.close();
      final Color col = _colorForRole(fill.role, false);
      canvas.drawPath(
        path,
        Paint()
          ..color = col.withAlpha(20)
          ..style = PaintingStyle.fill,
      );
    }

    // 4. Draw Angle Sectors & Arcs
    for (final arc in data.arcs) {
      if (arc.stepIndex > visibleUpToStep) continue;
      final bool isActive = highlightStep != -1 &&
          (arc.stepIndex == highlightStep ||
              arc.activeOnSteps.contains(highlightStep));
      final Offset c = toCanvas(arc.cx, arc.cy);
      final double rPx = arc.radius * scale;
      final Color col = _colorForRole(arc.role, isActive);

      if (arc.fillSector) {
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: rPx),
          -arc.startAngleRad,
          -arc.sweepAngleRad,
          true,
          Paint()
            ..color = col.withAlpha(isActive ? 60 : 30)
            ..style = PaintingStyle.fill,
        );
      }

      final Paint strokeP = Paint()
        ..color = col
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = isActive ? 2.7 : 2.0;

      for (int k = 0; k < arc.arcCount.clamp(1, 2); k++) {
        final double kr = math.max(7.0, rPx - k * 5.0);
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: kr),
          -arc.startAngleRad,
          -arc.sweepAngleRad,
          false,
          strokeP,
        );
      }

      if (arc.label.isNotEmpty) {
        final double midA = arc.startAngleRad + arc.sweepAngleRad / 2.0;
        final Offset lblPos = toCanvas(
          arc.cx + (arc.radius + arc.labelRadiusOffset) * math.cos(midA),
          arc.cy + (arc.radius + arc.labelRadiusOffset) * math.sin(midA),
        );
        _drawText(
          canvas,
          arc.label,
          Offset(
            lblPos.dx.clamp(46.0, size.width - 46.0),
            lblPos.dy.clamp(16.0, size.height - 16.0),
          ),
          fontSize: 10.5,
          color: isActive ? Colors.deepOrange.shade900 : col,
          pillBg: true,
          bgCol: isActive
              ? Colors.amber.shade100
              : const Color.fromRGBO(255, 255, 255, 0.94),
        );
      }
    }

    // 5. Draw Right-Angle Markers
    for (final ra in data.rightAngles) {
      if (ra.stepIndex > visibleUpToStep) continue;
      final bool isActive = highlightStep != -1 &&
          (ra.stepIndex == highlightStep ||
              ra.activeOnSteps.contains(highlightStep));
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
        ..color = isActive ? Colors.deepOrange : Colors.teal.shade800
        ..strokeWidth = isActive ? 2.2 : 1.8
        ..style = PaintingStyle.stroke;
      canvas.drawLine(p1, pc, rp);
      canvas.drawLine(pc, p2, rp);
    }

    // 6. Draw Colour-Coded OPP / ADJ / HYP Sides & Coordinate Axes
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
        ..strokeWidth = ln.role == TrigLayerRole.guideline
            ? 1.5
            : (isActive ? 3.2 : 2.6)
        ..strokeCap = StrokeCap.round;

      if (ln.isDashed) {
        _drawDashed(canvas, p1, p2, sp);
      } else {
        canvas.drawLine(p1, p2, sp);
      }

      final double segAng = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);
      final Offset mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);

      void drawArrowAt(Offset tip, double ang) {
        const double hl = 8.0;
        canvas.drawLine(
          tip,
          Offset(tip.dx - hl * math.cos(ang - 0.42),
              tip.dy - hl * math.sin(ang - 0.42)),
          sp,
        );
        canvas.drawLine(
          tip,
          Offset(tip.dx - hl * math.cos(ang + 0.42),
              tip.dy - hl * math.sin(ang + 0.42)),
          sp,
        );
      }

      if (ln.arrowEnd) drawArrowAt(p2, segAng);
      if (ln.arrowStart) drawArrowAt(p1, segAng + math.pi);

      if (ln.midLabel.isNotEmpty) {
        _drawText(
          canvas,
          ln.midLabel,
          Offset(
            (mid.dx + ln.labelOffsetX).clamp(48.0, size.width - 48.0),
            (mid.dy + ln.labelOffsetY).clamp(16.0, size.height - 16.0),
          ),
          fontSize: 10.5,
          color: isActive ? Colors.deepOrange.shade900 : col,
          pillBg: true,
          bgCol: isActive
              ? Colors.amber.shade100
              : const Color.fromRGBO(255, 255, 255, 0.94),
        );
      }
    }

    // 7. Draw Points & Vertex Labels
    for (final pt in data.points) {
      if (pt.stepIndex > visibleUpToStep) continue;
      final Offset c = toCanvas(pt.x, pt.y);
      canvas.drawCircle(
        c,
        pt.isHighlight ? 4.8 : 3.3,
        Paint()
          ..color = pt.isHighlight
              ? Colors.green.shade700
              : Colors.deepPurple.shade900,
      );
      _drawText(
        canvas,
        pt.label,
        Offset(
          (c.dx + pt.labelDx).clamp(16.0, size.width - 16.0),
          (c.dy + pt.labelDy).clamp(16.0, size.height - 16.0),
        ),
        fontSize: 12.0,
        color: pt.isHighlight ? Colors.green.shade900 : Colors.red.shade900,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrigRatioPainter oldDelegate) => true;
}