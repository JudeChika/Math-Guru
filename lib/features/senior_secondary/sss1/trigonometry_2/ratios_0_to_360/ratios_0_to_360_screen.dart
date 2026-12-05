import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'ratios_0_to_360_logic.dart';
import 'ratios_0_to_360_models.dart';

class Ratios0To360Screen extends StatefulWidget {
  const Ratios0To360Screen({super.key});

  @override
  State<Ratios0To360Screen> createState() => _Ratios0To360ScreenState();
}

class _Ratios0To360ScreenState extends State<Ratios0To360Screen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _ratioMode = 0; // 0..4
  int _variant = 0;
  int _domainMode = 0; // Mode 3: 0 = Acute Q1, 1 = Full Circle 0°..360°
  int _exprPreset = 0; // Mode 3: 0..4
  int _rhsFn = 2; // Mode 4: 0=sin, 1=cos, 2=tan

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // Manual controller starts completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();

  Ratios360Result? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _p1Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _domainMode = 0;
    _exprPreset = 0;
  }

  void _applyPreset(Ratios360Preset p) {
    setState(() {
      _ratioMode = p.ratioMode;
      _variant = p.variant;
      _domainMode = p.domainMode;
      _exprPreset = p.exprPreset;
      _rhsFn = p.rhsFn;
      _p1Ctrl.text = p.p1;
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
            'Please enter a 0°–360° trig ratio question or upload an image.',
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
      You are a strict JSON extractor for SS1 Trigonometry (2) — Trigonometric Ratios of Angles Between 0° and 360°.
      Choose ratioMode & variant:
      - ratioMode 0 (Projection & ASTC Proof): variant 0=Q1, 1=Q2, 2=Q3, 3=Q4; p1=optional angle.
      - ratioMode 1 (Acute Equivalent & Table Evaluator): variant 0=All 3, 1=sin, 2=cos, 3=tan; p1=angle in degrees (e.g. "120", "251", "-154").
      - ratioMode 2 (Table 16.4 Special Angles in 4 Quadrants): p1=special angle (30,45,60,120,135,150,210,225,240,300,315,330).
      - ratioMode 3 (Given One Ratio -> Other Ratios / Expressions):
        * variant: 0=given sin, 1=given cos, 2=given tan.
        * domainMode: 0=Acute Q1 only, 1=Full Circle 0°..360° (set 1 if ratio is negative or asks to locate quadrants).
        * exprPreset: 0=Other 2 ratios only, 1=sin x & cos 2x, 2=sin x + cos 2x, 3=sin θ + tan θ (3 s.f.), 4=sin θ = cos θ -> tan 2θ.
        * p1 = ratio value (e.g. "3/5", "0.125", "-√3/2", "2.5", "0.6781").
      - ratioMode 4 (Cross-Ratio Equation like cos x = tan 39°):
        * variant: LHS fn (0=sin x, 1=cos x, 2=tan x), rhsFn: RHS fn (0=sin, 1=cos, 2=tan), p1=RHS angle in degrees.

      Return ONLY valid JSON:
      {"ratioMode": 4, "variant": 1, "domainMode": 0, "exprPreset": 0, "rhsFn": 2, "p1": "39"}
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
        _ratioMode = ((jsonMap['ratioMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _domainMode =
            ((jsonMap['domainMode'] as num?)?.toInt() ?? 0).clamp(0, 1);
        _exprPreset =
            ((jsonMap['exprPreset'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _rhsFn = ((jsonMap['rhsFn'] as num?)?.toInt() ?? 2).clamp(0, 2);
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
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
    final res = Ratios0To360Logic.solve(
      ratioMode: _ratioMode,
      variant: _variant,
      domainMode: _domainMode,
      exprPreset: _exprPreset,
      rhsFn: _rhsFn,
      p1Raw: _p1Ctrl.text,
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

    switch (_ratioMode) {
      case 0:
        return '\\textbf{ASTC Sign Proof: } \\text{Quadrant } ${_variant.clamp(0, 3) + 1} \\; (\\sin=\\frac{y}{r}, \\; \\cos=\\frac{x}{r}, \\; \\tan=\\frac{y}{x})';
      case 1:
        final fn = _variant == 1
            ? '\\sin'
            : (_variant == 2
            ? '\\cos'
            : (_variant == 3 ? '\\tan' : '\\text{sin, cos, tan of }'));
        return '$fn(${s(_p1Ctrl)}^\\circ) \\longrightarrow \\pm \\text{Acute } \\alpha';
      case 2:
        return '\\textbf{Table 16.4 (Fixed): } 30^\\circ, 45^\\circ, 60^\\circ \\text{ Across } \\theta, \\; 180^\\circ-\\theta, \\; 180^\\circ+\\theta, \\; 360^\\circ-\\theta';
      case 3:
        if (_exprPreset == 4) {
          return '\\sin\\theta = \\cos\\theta \\implies \\tan 2\\theta = ?';
        }
        final fn = _variant == 0 ? 'sin' : (_variant == 1 ? 'cos' : 'tan');
        return '\\text{Given } \\$fn\\theta = ${s(_p1Ctrl)} \\; (${_domainMode == 0 ? "0^\\circ < \\theta < 90^\\circ" : "0^\\circ \\le \\theta \\le 360^\\circ"})';
      default:
        final lFn = _variant == 0 ? 'sin' : (_variant == 1 ? 'cos' : 'tan');
        final rFn = _rhsFn == 0 ? 'sin' : (_rhsFn == 1 ? 'cos' : 'tan');
        return '\\$lFn x = \\$rFn(${s(_p1Ctrl)}^\\circ) \\implies x = ?';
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
    const presets = Ratios0To360Logic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1, WAEC & Cowbell Maths 0°–360° Examples (1-Tap):",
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
                    p.ratioMode == 2
                        ? Icons.grid_on_rounded
                        : (p.ratioMode == 0
                        ? Icons.compass_calibration_rounded
                        : Icons.functions_rounded),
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
      (id: 0, title: 'ASTC Proof', sub: 'Projections x,y\n& Table 16.3'),
      (id: 1, title: 'Acute Equiv', sub: '0°–360° & 4-Fig\nTable Eval'),
      (id: 2, title: 'Table 16.4', sub: '30°, 45°, 60°\nAll 4 Quads'),
      (id: 3, title: 'Given Ratio', sub: 'Multi-Quad &\nExpressions'),
      (id: 4, title: 'Cross-Ratio', sub: 'cos x = tan 39°\nCowbell Solver'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the 0°–360° Trig Ratios Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _ratioMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _ratioMode = m.id;
                      _variant = 0;
                      _clearFields();
                    });
                  },
                  child: Container(
                    width: 118,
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
    if (_ratioMode == 0) {
      opts = const [
        (id: 0, label: 'Q1 (All +)'),
        (id: 1, label: 'Q2 (Sin +)'),
        (id: 2, label: 'Q3 (Tan +)'),
        (id: 3, label: 'Q4 (Cos +)'),
      ];
    } else if (_ratioMode == 1) {
      opts = const [
        (id: 0, label: 'All 3 (sin, cos, tan)'),
        (id: 1, label: 'sin Only'),
        (id: 2, label: 'cos Only'),
        (id: 3, label: 'tan Only'),
      ];
    } else if (_ratioMode == 3) {
      opts = const [
        (id: 0, label: 'Given sin θ'),
        (id: 1, label: 'Given cos θ'),
        (id: 2, label: 'Given tan θ'),
      ];
    } else if (_ratioMode == 4) {
      opts = const [
        (id: 0, label: 'sin x ='),
        (id: 1, label: 'cos x ='),
        (id: 2, label: 'tan x ='),
      ];
    } else {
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
          onSelected: (_) => setState(() => _variant = o.id),
        );
      }).toList(),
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
            label: 'Live 0°–360° Trig Ratio Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Projection r > 0 Always • ASTC Signs • Fixed Table 16.4 (180° + θ) • Multi-Quadrant Solutions!',
          ),
          if (_ratioMode != 2) ...[
            const SizedBox(height: 12),
            _buildSectionTitle(
              _ratioMode == 0
                  ? "2. Select Quadrant to Prove ASTC Signs:"
                  : (_ratioMode == 4
                  ? "2. Choose Left-Hand Side Function:"
                  : "2. Choose Function Option:"),
            ),
            const SizedBox(height: 6),
            _buildVariantSelector(),
          ],
          const SizedBox(height: 12),

          if (_ratioMode == 0) ...[
            slot(
              _p1Ctrl,
              'Optional Test Angle θ (Or Leave Blank)',
              'e.g. 142, 218, or 322',
              kb: const TextInputType.numberWithOptions(
                  signed: true, decimal: true),
            ),
          ] else if (_ratioMode == 1) ...[
            slot(
              _p1Ctrl,
              'Angle θ in Degrees (−1080° to +1080°)',
              'e.g. 120, 251, or -154',
              kb: const TextInputType.numberWithOptions(
                  signed: true, decimal: true),
            ),
          ] else if (_ratioMode == 2) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.deepPurple.shade200),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.deepPurple, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tap the purple button below to open the Fixed Interactive Table 16.4 — then tap ANY angle cell to spotlight its quadrant triangle!',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (_ratioMode == 3) ...[
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Acute Only (0° < θ < 90°)',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color:
                      _domainMode == 0 ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _domainMode == 0,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _domainMode = 0),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Full Circle (0° ≤ θ ≤ 360°)',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color:
                      _domainMode == 1 ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _domainMode == 1,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _domainMode = 1),
                ),
              ],
            ),
            const SizedBox(height: 10),
            slot(
              _p1Ctrl,
              'Given ${_variant == 0 ? "sin θ" : (_variant == 1 ? "cos θ" : "tan θ")} (+/− Fraction, Decimal or Surd)',
              'e.g. 3/5, 0.125, -√3/2, or 2.5',
            ),
            const SizedBox(height: 8),
            MathSymbolToolbar(
              activeController: _p1Ctrl,
              onChanged: () => setState(() {}),
              customKeys: const [
                (label: '−', insert: '-', cursorBack: 0),
                (label: '√3/2', insert: '√3/2', cursorBack: 0),
                (label: '√2/2', insert: '√2/2', cursorBack: 0),
                (label: '1/2', insert: '1/2', cursorBack: 0),
                (label: '√3', insert: '√3', cursorBack: 0),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Optional Follow-Up Expression:',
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
                (id: 0, l: 'Other 2 Ratios Only'),
                (id: 1, l: 'sin x & cos 2x'),
                (id: 2, l: 'sin x + cos 2x'),
                (id: 3, l: 'sin θ + tan θ (3 s.f.)'),
                (id: 4, l: 'sin θ = cos θ → tan 2θ'),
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
          ] else ...[
            // Mode 4: Cross-Ratio Equation Solver (Example 8 Cowbell Maths)
            _buildSectionTitle("3. Choose Right-Hand Side Function & Known Angle β:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'sin β'),
                (id: 1, l: 'cos β'),
                (id: 2, l: 'tan β'),
              ].map((o) {
                final sel = _rhsFn == o.id;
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
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _rhsFn = o.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            slot(
              _p1Ctrl,
              'Known RHS Angle β (°)',
              'e.g. 39 or 60',
              kb: const TextInputType.numberWithOptions(decimal: true),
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
                  "🧭 ASTC Builder",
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
                    "Snap a photo or type any 0°–360° ASTC, Acute Equivalent, Negative Ratio, or Cowbell Maths cross-ratio question!",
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
              labelText: "0°–360° Trig Ratio Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Given that sin x = -√3/2, find tan x and cos x, and locate their quadrants.",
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
                "Extract & Launch ASTC Solver",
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
            icon: const Icon(Icons.compass_calibration_rounded,
                color: Colors.white),
            label: Text(
              _ratioMode == 2
                  ? "Open Fixed Interactive Table 16.4"
                  : "Solve & Visualise on Unit Circle",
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

  /// Renders Table 16.3 — The 2×2 ASTC Sign Matrix (tappable to switch quadrants!).
  Widget _buildTable163AstcCard(int activeQuadIndex) {
    Widget quadTile(int qIdx, String badge, String lines, bool isSel) {
      return InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          setState(() {
            _ratioMode = 0;
            _variant = qIdx;
            _p1Ctrl.clear();
          });
          _solveManual();
        },
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSel ? Colors.amber.shade100 : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSel ? Colors.deepOrange : Colors.indigo.shade200,
              width: isSel ? 2.0 : 1.2,
            ),
          ),
          child: Column(
            children: [
              Text(
                badge,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                  color: isSel ? Colors.deepOrange.shade900 : Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                lines,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ],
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
              Icon(Icons.grid_view_rounded,
                  color: Colors.indigo.shade800, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Table 16.3 — Interactive ASTC Sign Matrix (Tap Any Quadrant!)',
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
          Row(
            children: [
              Expanded(
                child: quadTile(1, 'Q2 — S (Sine +)', '+sin θ\n−cos θ\n−tan θ',
                    activeQuadIndex == 1),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: quadTile(0, 'Q1 — A (All +)', '+sin θ\n+cos θ\n+tan θ',
                    activeQuadIndex == 0),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: quadTile(2, 'Q3 — T (Tan +)', '−sin θ\n−cos θ\n+tan θ',
                    activeQuadIndex == 2),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: quadTile(3, 'Q4 — C (Cos +)', '−sin θ\n+cos θ\n−tan θ',
                    activeQuadIndex == 3),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Overflow-Safe Fixed Table 16.4 (Special Angles in All 4 Quadrants!).
  /// Uses explicit `FixedColumnWidth` + `FittedBox` so `Math.tex` NEVER overflows!
  Widget _buildTable164Card(Ratios360Result res) {
    Widget headerCell(String text) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: Colors.indigo,
          ),
        ),
      );
    }

    Widget cell(String tex, int degTarget) {
      final bool isSel = res.selectedSpecialDeg == degTarget;
      return InkWell(
        onTap: () {
          setState(() => _p1Ctrl.text = '$degTarget');
          _solveManual();
        },
        child: Container(
          height: 46,
          color: isSel ? Colors.amber.shade100 : Colors.transparent,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: Math.tex(
              tex,
              textStyle: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: isSel ? Colors.deepOrange.shade900 : Colors.deepPurple,
              ),
            ),
          ),
        ),
      );
    }

    TableRow familyHeader(int baseDeg) {
      final int q2 = 180 - baseDeg;
      final int q3 = 180 + baseDeg;
      final int q4 = 360 - baseDeg;
      return TableRow(
        decoration: BoxDecoration(color: Colors.deepPurple.shade50),
        children: [
          headerCell('Base $baseDeg°'),
          headerCell('$baseDeg°'),
          headerCell('$q2°'),
          headerCell('$q3°'),
          headerCell('$q4°'),
        ],
      );
    }

    final List<TableRow> allRows = [
      TableRow(
        decoration: BoxDecoration(color: Colors.indigo.shade100),
        children: [
          headerCell('Ratio'),
          headerCell('Q1: θ'),
          headerCell('Q2: 180° − θ'),
          headerCell('Q3: 180° + θ'),
          headerCell('Q4: 360° − θ'),
        ],
      ),
    ];

    int? lastFamily;
    for (final r in res.table164Rows) {
      if (lastFamily != r.baseAngleDeg) {
        allRows.add(familyHeader(r.baseAngleDeg));
        lastFamily = r.baseAngleDeg;
      }
      final int b = r.baseAngleDeg;
      allRows.add(
        TableRow(
          decoration: const BoxDecoration(color: Colors.white),
          children: [
            Container(
              height: 46,
              alignment: Alignment.center,
              child: Text(
                r.label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
            ),
            cell(r.q1LaTeX, b),
            cell(r.q2LaTeX, 180 - b),
            cell(r.q3LaTeX, 180 + b),
            cell(r.q4LaTeX, 360 - b),
          ],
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
              Icon(Icons.table_chart_rounded,
                  color: Colors.indigo.shade800, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Fixed Table 16.4 — Tap Any Cell to Spotlight That Special Angle on the Circle!',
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
                columnWidths: const {
                  0: FixedColumnWidth(78),
                  1: FixedColumnWidth(114),
                  2: FixedColumnWidth(118),
                  3: FixedColumnWidth(118),
                  4: FixedColumnWidth(118),
                },
                children: allRows,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControlBar(Ratios360Result res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final Ratios360Step activeInfo =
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
                        ? '**Complete ASTC Unit Circle Shown!** Tap **Step 1** or any step card below to spotlight the projections & signs.'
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
      Ratios360CanvasData cd,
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
                  painter: _Ratios360UnitCirclePainter(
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

    final Ratios360CanvasData cd = _result!.canvasData;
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
        if (_result!.table164Rows.isNotEmpty) ...[
          _buildTable164Card(_result!),
          const SizedBox(height: 22),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive ASTC & Projection Board:",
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
        if (_result!.showTable163Astc) ...[
          const SizedBox(height: 22),
          _buildTable163AstcCard(_result!.variant),
        ],
        const SizedBox(height: 30),
        const Text(
          "2. Verified Ratios, Surds & Multi-Quadrant Solutions:",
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
        ..._result!.steps.map((Ratios360Step st) {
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
                            : '🧭 Rule: ${st.ruleUsed}',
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
          'Trig Ratios: 0° to 360°',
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

/// Exact Cartesian Projection & ASTC Unit-Circle CustomPainter with 1:1 Aspect Ratio!
class _Ratios360UnitCirclePainter extends CustomPainter {
  final Ratios360CanvasData data;
  final int visibleUpToStep;
  final int highlightStep;

  const _Ratios360UnitCirclePainter({
    required this.data,
    required this.visibleUpToStep,
    required this.highlightStep,
  });

  Color _colorForRole(Ratios360LayerRole role, bool isActive) {
    if (isActive) return Colors.deepOrange;
    switch (role) {
      case Ratios360LayerRole.axisLine:
        return Colors.blueGrey.shade600;
      case Ratios360LayerRole.unitCircle:
        return Colors.deepPurple.shade600;
      case Ratios360LayerRole.radiusOp:
        return Colors.red.shade700;
      case Ratios360LayerRole.secondRay:
        return Colors.indigo.shade700;
      case Ratios360LayerRole.projX:
        return Colors.teal.shade700;
      case Ratios360LayerRole.projY:
        return Colors.deepOrange.shade700;
      case Ratios360LayerRole.angleArc:
        return Colors.green.shade700;
      case Ratios360LayerRole.guideline:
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

    // 2. Strict 1:1 uniform square coordinate mapping centred at O(0, 0)
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double unitR = math.min(size.width, size.height) * 0.36;

    Offset toCanvas(double wx, double wy) =>
        Offset(center.dx + wx * unitR, center.dy - wy * unitR);

    // 3. Soft Quadrant Highlight Wedges (supports 1 or 2 valid quadrants!)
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

    // 5. Cartesian Axes & Boundary Degree Labels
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

    _drawText(canvas, '+x (0°/360°)', Offset(xPos.dx - 16, xPos.dy + 14),
        fontSize: 10.0, color: Colors.blueGrey.shade800);
    _drawText(canvas, '−x (180°)', Offset(xNeg.dx + 14, xNeg.dy + 14),
        fontSize: 10.0, color: Colors.blueGrey.shade800);
    _drawText(canvas, '+y (90°)', Offset(yPos.dx + 32, yPos.dy + 6),
        fontSize: 10.0, color: Colors.blueGrey.shade800);
    _drawText(canvas, '−y (270°)', Offset(yNeg.dx + 34, yNeg.dy - 6),
        fontSize: 10.0, color: Colors.blueGrey.shade800);

    if (data.showAstcBadges) {
      _drawText(canvas, 'Q1: All (+)', toCanvas(1.06, 0.96),
          fontSize: 10.4, color: Colors.deepPurple.shade400);
      _drawText(canvas, 'Q2: Sin (+)', toCanvas(-1.06, 0.96),
          fontSize: 10.4, color: Colors.deepPurple.shade400);
      _drawText(canvas, 'Q3: Tan (+)', toCanvas(-1.06, -0.96),
          fontSize: 10.4, color: Colors.deepPurple.shade400);
      _drawText(canvas, 'Q4: Cos (+)', toCanvas(1.06, -0.96),
          fontSize: 10.4, color: Colors.deepPurple.shade400);
    }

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
          ..color = col.withAlpha(isActive ? 54 : 28)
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

    // 8. Acute Reference Angle Arcs (α strictly to the x-axis)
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
            lblPos.dx.clamp(42.0, size.width - 42.0),
            lblPos.dy.clamp(16.0, size.height - 16.0),
          ),
          fontSize: 10.2,
          color: isActive ? Colors.deepOrange.shade900 : col,
          pillBg: true,
        );
      }
    }

    // 9. Right-Angle Corner Markers at Foot R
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

    // 10. Radii OP, OP₂ & Orthogonal Projections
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
        ..strokeWidth = ln.role == Ratios360LayerRole.guideline
            ? 1.4
            : (isActive ? 3.2 : 2.6)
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
            (mid.dx + ln.labelOffsetX).clamp(48.0, size.width - 48.0),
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
          (c.dx + pt.labelDx).clamp(24.0, size.width - 24.0),
          (c.dy + pt.labelDy).clamp(16.0, size.height - 16.0),
        ),
        fontSize: 11.8,
        color: pt.isHighlight ? Colors.red.shade900 : Colors.deepPurple.shade900,
        pillBg: pt.label.length > 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Ratios360UnitCirclePainter oldDelegate) => true;
}