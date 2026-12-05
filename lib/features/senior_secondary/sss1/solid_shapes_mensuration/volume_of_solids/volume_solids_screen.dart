import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'volume_solids_logic.dart';
import 'volume_solids_models.dart';

class VolumeSolidsScreen extends StatefulWidget {
  const VolumeSolidsScreen({super.key});

  @override
  State<VolumeSolidsScreen> createState() => _VolumeSolidsScreenState();
}

class _VolumeSolidsScreenState extends State<VolumeSolidsScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _volMode = 0; // 0..4
  int _variant = 0;
  int _subVariant = 0;
  bool _useDiameter = false;
  int _piMode = 0; // 0 = 22/7, 1 = 3.142, 2 = Exact π
  String _unit = 'cm';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();
  final TextEditingController _p4Ctrl = TextEditingController();

  String _pendingTypoNote = '';
  SolidVolumeResult? _result;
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
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _p4Ctrl.clear();
    _pendingTypoNote = '';
  }

  void _applyPreset(SolidVolumePreset p) {
    setState(() {
      _volMode = p.volMode;
      _variant = p.variant;
      _subVariant = p.subVariant;
      _useDiameter = p.useDiameter;
      _piMode = p.piMode;
      _unit = p.unit;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
      _p4Ctrl.text = p.p4;
      _pendingTypoNote = p.typoNote;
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
            'Please enter a solid volume or liquid-transfer question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Solid Shapes: Mensuration — Volume of Solid Shapes.
      Choose volMode:
      - volMode 0 (Cube, Cuboid & Prisms):
        * variant 0 = Cube: subVariant 0=Forward (p1=edge), 1=Reverse Edge from V (p1=V).
        * variant 1 = Cuboid: subVariant 0=Forward (p1=x, p2=y, p3=z), 1=Reverse Height z (p1=V, p2=x, p3=y).
        * variant 2 = Triangular Prism: subVariant 0=2 legs a,b & L (p1=a, p2=b, p3=L), 1=Leg, Hypotenuse & L (p1=leg, p2=hyp, p3=L), 2=Base, Height & L (p1=b, p2=h, p3=L).
        * variant 3 = Trapezoidal Prism: subVariant 0=Direct Height h (p1=a, p2=b, p3=h, p4=L), 1=Slant Side s (p1=a, p2=b, p3=s, p4=L).
      - volMode 1 (Cylinder Volume):
        * variant 0 = Forward Volume & Litres (p1=r or d, p2=h, p3=fillFraction e.g. "1" or "0.5").
        * variant 1 = Reverse Height h (p1=V, p2=r or d).
        * variant 2 = Reverse Radius r (p1=V, p2=h).
      - volMode 2 (Cone & Pyramid Volume):
        * variant 0 = Cone from r/d & Height h (p1=r or d, p2=h, p3=fillFraction e.g. "1" or "0.5").
        * variant 1 = Cone from r/d & Slant Height l (p1=r or d, p2=l).
        * variant 2 = Cone from Base Area A & Height h (p1=area A, p2=h).
        * variant 3 = Reverse Cone (subVariant 0=Find r given V & h: p1=V, p2=h; subVariant 1=Find h given V & r: p1=V, p2=r).
        * variant 4 = Pyramid (p1=baseL, p2=baseW, p3=height h).
      - volMode 3 (Liquid Transfer V1 = V2 -> h2):
        * variant 0=Cylinder->Cylinder, 1=Cone->Cylinder, 2=Cylinder->Cone; p1=r1 or d1, p2=h1, p3=r2 or d2.
      - volMode 4 (1/3 Ratio Comparison Lab): p1=r or d, p2=h.
      - useDiameter: true if diameter given. piMode: 0 for 22/7, 1 for 3.142, 2 for exact pi. unit: "cm", "m", or "mm".

      Return ONLY valid JSON:
      {"volMode": 3, "variant": 0, "subVariant": 0, "useDiameter": false, "piMode": 0, "unit": "cm", "p1": "3", "p2": "49", "p3": "7", "p4": ""}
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
        _volMode = ((jsonMap['volMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _subVariant =
            ((jsonMap['subVariant'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _useDiameter = (jsonMap['useDiameter'] as bool?) ?? false;
        _piMode = ((jsonMap['piMode'] as num?)?.toInt() ?? 0).clamp(0, 2);
        final String u = (jsonMap['unit'] ?? 'cm').toString();
        _unit = VolumeSolidsLogic.units.contains(u) ? u : 'cm';
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _p4Ctrl.text = (jsonMap['p4'] ?? '').toString();
        _pendingTypoNote = '';
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Volume Builder.',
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
    final res = VolumeSolidsLogic.solve(
      volMode: _volMode,
      variant: _variant,
      subVariant: _subVariant,
      useDiameter: _useDiameter,
      piMode: _piMode,
      unit: _unit,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      p4Raw: _p4Ctrl.text,
      typoNote: _pendingTypoNote,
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
        c.text.trim().isEmpty ? fb : MathInputSanitizer.termToLaTeX(c.text);

    switch (_volMode) {
      case 0:
        if (_variant == 0) {
          return _subVariant == 0
              ? '\\text{Cube: } V = (${s(_p1Ctrl)})^3'
              : 'S^3 = ${s(_p1Ctrl)} \\implies S = \\sqrt[3]{${s(_p1Ctrl)}}';
        }
        if (_variant == 1) {
          return _subVariant == 0
              ? '\\text{Cuboid: } V = ${s(_p1Ctrl)} \\times ${s(_p2Ctrl)} \\times ${s(_p3Ctrl)}'
              : 'z = \\frac{${s(_p1Ctrl)}}{${s(_p2Ctrl)} \\times ${s(_p3Ctrl)}}';
        }
        if (_variant == 2) {
          return '\\text{Triangular Prism: } V = A_{\\triangle} \\times ${s(_p3Ctrl)}';
        }
        return '\\text{Trapezoidal Prism: } V = \\frac{1}{2}(${s(_p1Ctrl)} + ${s(_p2Ctrl)})h \\times ${s(_p4Ctrl)}';
      case 1:
        if (_variant == 0) {
          return '\\text{Cylinder: } V = ${s(_p3Ctrl, fb: "1")} \\times \\pi r^2 (${s(_p2Ctrl)})';
        }
        if (_variant == 1) {
          return 'h = \\frac{${s(_p1Ctrl)}}{\\pi r^2}';
        }
        return 'r = \\sqrt{\\frac{${s(_p1Ctrl)}}{\\pi (${s(_p2Ctrl)})}}';
      case 2:
        if (_variant == 4) {
          return '\\text{Pyramid: } V = \\frac{1}{3} \\times (${s(_p1Ctrl)} \\times ${s(_p2Ctrl, fb: s(_p1Ctrl))}) \\times ${s(_p3Ctrl)}';
        }
        return '\\text{Cone: } V = \\frac{1}{3}\\pi r^2 h';
      case 3:
        return 'V_1 = V_2 \\implies h_2 = ?';
      default:
        return 'V_{\\text{cylinder}} = \\pi r^2 h \\quad \\text{vs.} \\quad V_{\\text{cone}} = \\frac{1}{3}\\pi r^2 h';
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
    const presets = VolumeSolidsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Volume & Capacity Examples (1-Tap):",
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
                    p.volMode == 3
                        ? Icons.water_drop_rounded
                        : Icons.view_in_ar_rounded,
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
      (id: 0, title: 'Cube & Prisms', sub: 'Cube, Cuboid,\nTri & Trap Prism'),
      (id: 1, title: 'Cylinder Vol', sub: 'πr²h, Litres &\nReverse r, h'),
      (id: 2, title: 'Cone & Pyramid', sub: '⅓ Base × h &\nReverse r, h'),
      (id: 3, title: 'Water Transfer', sub: 'Pour V₁ = V₂\nFind Depth h₂'),
      (id: 4, title: '1/3 Ratio Lab', sub: 'Cylinder vs.\nCone (3 : 1)'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the 3D Solid Volume Studio:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _volMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _volMode = m.id;
                      _variant = 0;
                      _subVariant = 0;
                      _useDiameter = false;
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
    Widget slot(TextEditingController ctrl, String label, String hint) =>
        MathSlotBox(
          controller: ctrl,
          label: label,
          hint: hint,
          keyboardType:
          const TextInputType.numberWithOptions(signed: false, decimal: true),
          onChanged: () => setState(() {}),
        );

    final bool needsPi = (_volMode == 1) ||
        (_volMode == 2 && _variant != 2 && _variant != 4) ||
        (_volMode == 4);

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
            label: 'Live 3D Volume Formula Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Uniform Prisms/Cylinders: V = Base Area × h  •  Tapered Cones/Pyramids: V = ⅓ × Base Area × h.',
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Unit:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12.5,
                  color: Colors.deepPurple,
                ),
              ),
              for (final u in VolumeSolidsLogic.units)
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    u,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _unit == u ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _unit == u,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _unit = u),
                ),
              if (needsPi) ...[
                const SizedBox(width: 6),
                const Text(
                  'π:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                    color: Colors.deepPurple,
                  ),
                ),
                for (final p in [
                  (id: 0, l: '22/7'),
                  (id: 1, l: '3.142'),
                  if (!(_volMode == 1 && (_variant == 1 || _variant == 2)) &&
                      !(_volMode == 2 && _variant == 3))
                    (id: 2, l: 'Exact π'),
                ])
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      p.l,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: _piMode == p.id
                            ? Colors.white
                            : Colors.teal.shade900,
                      ),
                    ),
                    selected: _piMode == p.id,
                    selectedColor: Colors.teal.shade700,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _piMode = p.id),
                  ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          if (_volMode == 0) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Cube (S³)'),
                (id: 1, l: 'Cuboid (xyz)'),
                (id: 2, l: 'Triangular Prism'),
                (id: 3, l: 'Trapezoidal Prism'),
              ].map((o) {
                final sel = _variant == o.id;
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
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _variant = o.id;
                    _subVariant = 0;
                    _clearFields();
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            if (_variant == 0) ...[
              Wrap(
                spacing: 8,
                children: const [
                  (id: 0, l: 'Find Volume V (Given Edge S)'),
                  (id: 1, l: 'Find Edge S (Given Volume V)'),
                ].map((o) {
                  final sel = _subVariant == o.id;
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
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _subVariant = o.id;
                      _clearFields();
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              slot(
                _p1Ctrl,
                _subVariant == 0 ? 'Cube Edge S ($_unit)' : 'Cube Volume V ($_unit³)',
                _subVariant == 0 ? 'e.g. 5.5' : 'e.g. 125',
              ),
            ] else if (_variant == 1) ...[
              Wrap(
                spacing: 8,
                children: const [
                  (id: 0, l: 'Find Volume V'),
                  (id: 1, l: 'Find Height z (Given V, x, y)'),
                ].map((o) {
                  final sel = _subVariant == o.id;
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
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _subVariant = o.id;
                      _clearFields();
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              if (_subVariant == 0)
                Row(
                  children: [
                    Expanded(child: slot(_p1Ctrl, 'Length x ($_unit)', 'e.g. 12')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p2Ctrl, 'Breadth y ($_unit)', 'e.g. 11')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p3Ctrl, 'Height z ($_unit)', 'e.g. 5')),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(child: slot(_p1Ctrl, 'Volume V ($_unit³)', 'e.g. 660')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p2Ctrl, 'Length x ($_unit)', 'e.g. 12')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p3Ctrl, 'Breadth y ($_unit)', 'e.g. 11')),
                  ],
                ),
            ] else if (_variant == 2) ...[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: const [
                  (id: 0, l: '2 Right-Triangle Legs'),
                  (id: 1, l: 'Leg & Hypotenuse'),
                  (id: 2, l: 'Base b & Height h'),
                ].map((o) {
                  final sel = _subVariant == o.id;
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
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _subVariant = o.id;
                      _clearFields();
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      _subVariant == 2 ? 'Base b ($_unit)' : 'Leg a ($_unit)',
                      'e.g. 3',
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      _subVariant == 1
                          ? 'Hypotenuse ($_unit)'
                          : (_subVariant == 0 ? 'Leg b ($_unit)' : 'Height h ($_unit)'),
                      _subVariant == 1 ? 'e.g. 5' : 'e.g. 4',
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Prism Length L ($_unit)', 'e.g. 7')),
                ],
              ),
            ] else ...[
              Wrap(
                spacing: 8,
                children: const [
                  (id: 0, l: 'Direct Height h Given'),
                  (id: 1, l: 'Slanted Side s Given (Pythagoras h)'),
                ].map((o) {
                  final sel = _subVariant == o.id;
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
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _subVariant = o.id;
                      _clearFields();
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Top Side a ($_unit)', 'e.g. 6')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Bottom Side b ($_unit)', 'e.g. 10')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p3Ctrl,
                      _subVariant == 0 ? 'Trap Height h ($_unit)' : 'Slanted Side s ($_unit)',
                      _subVariant == 0 ? 'e.g. 3' : 'e.g. 5',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p4Ctrl, 'Prism Length L ($_unit)', 'e.g. 15')),
                ],
              ),
            ],
          ] else if (_volMode == 1) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Find Volume & Litres'),
                (id: 1, l: 'Find Height h (Given V)'),
                (id: 2, l: 'Find Radius r (Given V)'),
              ].map((o) {
                final sel = _variant == o.id;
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
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _variant = o.id;
                    _clearFields();
                  }),
                );
              }).toList(),
            ),
            if (_variant != 2) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      'Radius r Given',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: !_useDiameter ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: !_useDiameter,
                    selectedColor: Colors.deepPurple,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _useDiameter = false),
                  ),
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      'Diameter d Given',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: _useDiameter ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: _useDiameter,
                    selectedColor: Colors.deepPurple,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _useDiameter = true),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            if (_variant == 0)
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      _useDiameter ? 'Diameter d ($_unit)' : 'Radius r ($_unit)',
                      'e.g. 21',
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'Height h ($_unit)', 'e.g. 90')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Fill Fraction', '1 or 0.5')),
                ],
              )
            else if (_variant == 1)
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Volume V ($_unit³)', 'e.g. 308')),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      _useDiameter ? 'Diameter d ($_unit)' : 'Radius r ($_unit)',
                      'e.g. 7',
                    ),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Volume V ($_unit³)', 'e.g. 390')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Height h ($_unit)', 'e.g. 12')),
                ],
              ),
          ] else if (_volMode == 2) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Cone (r/d & Height h)'),
                (id: 1, l: 'Cone (r/d & Slant l)'),
                (id: 2, l: 'Cone (Base Area & h)'),
                (id: 3, l: 'Reverse Cone (r or h)'),
                (id: 4, l: 'Pyramid (⅓ Base × h)'),
              ].map((o) {
                final sel = _variant == o.id;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
                    style: TextStyle(
                      fontSize: 11.2,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.teal.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _variant = o.id;
                    _subVariant = 0;
                    _clearFields();
                  }),
                );
              }).toList(),
            ),
            if (_variant == 0 || _variant == 1) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      'Radius r Given',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: !_useDiameter ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: !_useDiameter,
                    selectedColor: Colors.deepPurple,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _useDiameter = false),
                  ),
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      'Diameter d Given',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: _useDiameter ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: _useDiameter,
                    selectedColor: Colors.deepPurple,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _useDiameter = true),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            if (_variant == 0)
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      _useDiameter ? 'Diameter d ($_unit)' : 'Radius r ($_unit)',
                      'e.g. 15',
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'Height h ($_unit)', 'e.g. 25')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Fill Fraction', '1 or 0.5')),
                ],
              )
            else if (_variant == 1)
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      _useDiameter ? 'Diameter d ($_unit)' : 'Radius r ($_unit)',
                      'e.g. 7',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Slant Height l ($_unit)', 'e.g. 15')),
                ],
              )
            else if (_variant == 2)
                Row(
                  children: [
                    Expanded(child: slot(_p1Ctrl, 'Base Area A ($_unit²)', 'e.g. 20')),
                    const SizedBox(width: 8),
                    Expanded(child: slot(_p2Ctrl, 'Height h ($_unit)', 'e.g. 3.5')),
                  ],
                )
              else if (_variant == 3) ...[
                  Wrap(
                    spacing: 8,
                    children: const [
                      (id: 0, l: 'Find Radius r (Given V & h)'),
                      (id: 1, l: 'Find Height h (Given V & r)'),
                    ].map((o) {
                      final sel = _subVariant == o.id;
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
                        showCheckmark: false,
                        onSelected: (_) => setState(() {
                          _subVariant = o.id;
                          _clearFields();
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: slot(_p1Ctrl, 'Cone Volume V ($_unit³)', 'e.g. 1848')),
                      const SizedBox(width: 8),
                      Expanded(
                        child: slot(
                          _p2Ctrl,
                          _subVariant == 0 ? 'Height h ($_unit)' : 'Radius r ($_unit)',
                          _subVariant == 0 ? 'e.g. 9' : 'e.g. 7',
                        ),
                      ),
                    ],
                  ),
                ] else
                  Row(
                    children: [
                      Expanded(child: slot(_p1Ctrl, 'Base Length ($_unit)', 'e.g. 13')),
                      const SizedBox(width: 6),
                      Expanded(child: slot(_p2Ctrl, 'Base Width (opt)', 'same if sq')),
                      const SizedBox(width: 6),
                      Expanded(child: slot(_p3Ctrl, 'Height h ($_unit)', 'e.g. 20')),
                    ],
                  ),
          ] else if (_volMode == 3) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Cylinder → Cylinder'),
                (id: 1, l: 'Cone → Cylinder'),
                (id: 2, l: 'Cylinder → Cone'),
              ].map((o) {
                final sel = _variant == o.id;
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
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _variant = o.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'Container 1 r₁ ($_unit)', 'e.g. 3')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p2Ctrl, 'Container 1 h₁ ($_unit)', 'e.g. 49')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p3Ctrl, 'Container 2 r₂ ($_unit)', 'e.g. 7')),
              ],
            ),
          ] else ...[
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'Shared Radius r ($_unit)', '7')),
                const SizedBox(width: 8),
                Expanded(child: slot(_p2Ctrl, 'Shared Height h ($_unit)', '12')),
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
                  "🧊 Volume Builder",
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
                    "Snap a photo or type any WAEC/SS1 volume, litres capacity, or liquid-transfer question!",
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
              labelText: "Volume of Solid Shapes Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. A measuring cylinder of radius 3 cm contains water to a height of 49 cm. If this water is poured into a cylinder of radius 7 cm, what will be the height of the water column?",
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
                "Extract & Launch 3D Volume Solver",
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
            icon: const Icon(Icons.view_in_ar_rounded, color: Colors.white),
            label: const Text(
              "Solve 3D Volume & Capacity Step-by-Step",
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

  Widget _buildPlaybackControlBar(SolidVolumeResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final SolidVolumeStep activeInfo =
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
                        ? '**Complete 3D Volume & Cross-Section Shown!** Tap **Step 1** or any step card below to spotlight each stage.'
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
      SolidVolumeCanvasData cd,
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
                  painter: _SolidVolumePainter(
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

    final SolidVolumeCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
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
          const SizedBox(height: 16),
        ],
        if (_result!.typoNotice.isNotEmpty) ...[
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
                Icon(Icons.info_outline_rounded,
                    color: Colors.blue.shade800, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _result!.typoNotice,
                    style: TextStyle(
                      fontSize: 12.8,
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
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive 3D Volume & Liquid Fill Board:",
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
          "2. Verified Volume, Capacity & Dimension Answers:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight on Solid!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((SolidVolumeStep st) {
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
                            : '🧊 ${st.ruleUsed}',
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
          'Volume of Solid Shapes',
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

/// 3D Isometric Volume, Liquid-Fill, Container Transfer & 1/3 Ratio CustomPainter.
class _SolidVolumePainter extends CustomPainter {
  final SolidVolumeCanvasData data;
  final int highlightStep;

  const _SolidVolumePainter({
    required this.data,
    required this.highlightStep,
  });

  void _drawDashed(Canvas canvas, Offset a, Offset b, Paint p) {
    final double d = (b - a).distance;
    if (d <= 0) return;
    final Offset dir = (b - a) / d;
    for (double t = 0; t < d; t += 7) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + 4.0, d), p);
    }
  }

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 10.6,
        Color color = Colors.black87,
        bool pillBg = false,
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
        width: tp.width + 9,
        height: tp.height + 4,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(6)),
        Paint()..color = const Color.fromRGBO(255, 255, 255, 0.94),
      );
    }
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  void _drawCylinder3D(
      Canvas canvas, {
        required Offset center,
        required double rx,
        required double ry,
        required double hPx,
        required double fillFraction,
        required Paint edgeP,
        required Paint hiddenP,
        required Color baseFill,
        required Color liquidFill,
        required String rLabel,
        required String hLabel,
      }) {
    final Offset topC = Offset(center.dx, center.dy - hPx / 2);
    final Offset botC = Offset(center.dx, center.dy + hPx / 2);
    final Rect topOval = Rect.fromCenter(center: topC, width: rx * 2, height: ry * 2);
    final Rect botOval = Rect.fromCenter(center: botC, width: rx * 2, height: ry * 2);

    // Shaded base
    canvas.drawOval(botOval, Paint()..color = baseFill);

    // Liquid column fill (up to fillFraction * hPx)
    final double f = fillFraction.clamp(0.08, 1.0);
    final double liqH = hPx * f;
    final Offset liqTopC = Offset(center.dx, botC.dy - liqH);
    final Rect liqTopOval =
    Rect.fromCenter(center: liqTopC, width: rx * 2, height: ry * 2);

    final Path liqPath = Path()
      ..moveTo(liqTopC.dx - rx, liqTopC.dy)
      ..lineTo(botC.dx - rx, botC.dy)
      ..arcTo(botOval, math.pi, -math.pi, false)
      ..lineTo(liqTopC.dx + rx, liqTopC.dy)
      ..arcTo(liqTopOval, 0, math.pi, false)
      ..close();
    canvas.drawPath(liqPath, Paint()..color = liquidFill);
    canvas.drawOval(liqTopOval, Paint()..color = liquidFill.withAlpha(90));
    canvas.drawOval(
      liqTopOval,
      Paint()
        ..color = Colors.teal.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    canvas.drawOval(topOval, edgeP);
    canvas.drawArc(botOval, 0, math.pi, false, edgeP);
    canvas.drawArc(botOval, math.pi, math.pi, false, hiddenP);
    canvas.drawLine(Offset(topC.dx - rx, topC.dy), Offset(botC.dx - rx, botC.dy), edgeP);
    canvas.drawLine(Offset(topC.dx + rx, topC.dy), Offset(botC.dx + rx, botC.dy), edgeP);

    _drawDashed(
      canvas,
      botC,
      Offset(botC.dx + rx, botC.dy),
      Paint()
        ..color = Colors.indigo.shade700
        ..strokeWidth = 1.8,
    );
    _drawText(canvas, rLabel, Offset(botC.dx + rx * 0.5, botC.dy + 15),
        fontSize: 10.0, pillBg: true);
    _drawText(canvas, hLabel, Offset(botC.dx + rx + 26, center.dy),
        fontSize: 10.0, pillBg: true);
  }

  void _drawCone3D(
      Canvas canvas, {
        required Offset center,
        required double rx,
        required double ry,
        required double hPx,
        required double fillFraction,
        required Paint edgeP,
        required Paint hiddenP,
        required Color baseFill,
        required Color liquidFill,
        required String rLabel,
        required String hLabel,
      }) {
    final Offset apex = Offset(center.dx, center.dy - hPx / 2);
    final Offset botC = Offset(center.dx, center.dy + hPx / 2);
    final Rect botOval = Rect.fromCenter(center: botC, width: rx * 2, height: ry * 2);

    canvas.drawOval(botOval, Paint()..color = baseFill);

    // Liquid cone fill (height scales as cbrt(fillFraction) from base)
    final double f = fillFraction.clamp(0.08, 1.0);
    final double hRatio = math.pow(f, 1.0 / 3.0).toDouble();
    final double liqH = hPx * hRatio;
    final double liqRx = rx * (1.0 - hRatio * 0.0); // full base when upright cone
    final double topScale = (1.0 - hRatio).clamp(0.0, 1.0);
    final Offset liqTopC = Offset(center.dx, botC.dy - liqH);
    final Rect liqTopOval = Rect.fromCenter(
      center: liqTopC,
      width: rx * 2 * topScale,
      height: ry * 2 * topScale,
    );

    final Path coneFillP = Path()
      ..moveTo(liqTopC.dx - rx * topScale, liqTopC.dy)
      ..lineTo(botC.dx - liqRx, botC.dy)
      ..arcTo(botOval, math.pi, -math.pi, false)
      ..lineTo(liqTopC.dx + rx * topScale, liqTopC.dy)
      ..close();
    canvas.drawPath(coneFillP, Paint()..color = liquidFill);
    if (topScale > 0.05) {
      canvas.drawOval(
        liqTopOval,
        Paint()
          ..color = Colors.teal.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    canvas.drawArc(botOval, 0, math.pi, false, edgeP);
    canvas.drawArc(botOval, math.pi, math.pi, false, hiddenP);
    canvas.drawLine(apex, Offset(botC.dx - rx, botC.dy), edgeP);
    canvas.drawLine(apex, Offset(botC.dx + rx, botC.dy), edgeP);

    _drawDashed(
      canvas,
      apex,
      botC,
      Paint()
        ..color = Colors.teal.shade700
        ..strokeWidth = 1.8,
    );
    _drawDashed(
      canvas,
      botC,
      Offset(botC.dx + rx, botC.dy),
      Paint()
        ..color = Colors.indigo.shade700
        ..strokeWidth = 1.8,
    );

    _drawText(canvas, rLabel, Offset(botC.dx + rx * 0.5, botC.dy + 15),
        fontSize: 10.0, pillBg: true);
    _drawText(canvas, hLabel, Offset(botC.dx - 24, center.dy + 6),
        fontSize: 10.0, pillBg: true);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 200 || size.height < 140) return;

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

    final bool baseHot =
        highlightStep != -1 && data.baseHighlightSteps.contains(highlightStep);
    final bool hHot = highlightStep != -1 &&
        data.heightHighlightSteps.contains(highlightStep);
    final bool vHot = highlightStep != -1 &&
        data.volumeHighlightSteps.contains(highlightStep);

    final Paint edgeP = Paint()
      ..color = Colors.deepPurple.shade800
      ..strokeWidth = 2.3
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final Paint hiddenP = Paint()
      ..color = Colors.blueGrey.shade300
      ..strokeWidth = 1.5;

    final Color baseFill = baseHot
        ? Colors.deepOrange.withAlpha(70)
        : Colors.indigo.withAlpha(36);
    final Color volFill = vHot
        ? Colors.deepOrange.withAlpha(56)
        : Colors.teal.withAlpha(42);

    final Offset center = Offset(size.width / 2, size.height * 0.52);

    switch (data.visualKind) {
    // =======================================================================
    // 1. LIQUID TRANSFER (Container 1 -> Container 2)
    // =======================================================================
      case SolidVolumeKind.liquidTransfer:
        final Offset leftC = Offset(size.width * 0.27, size.height * 0.53);
        final Offset rightC = Offset(size.width * 0.73, size.height * 0.53);

        _drawText(canvas, 'Container 1 (V₁)', Offset(leftC.dx, 16),
            fontSize: 11.2, color: Colors.deepPurple.shade800);
        _drawText(canvas, 'Pour V₁ = V₂ →', Offset(size.width * 0.50, size.height * 0.48),
            fontSize: 10.8, color: Colors.teal.shade900, pillBg: true);
        _drawText(canvas, 'Container 2 (V₂)', Offset(rightC.dx, 16),
            fontSize: 11.2, color: Colors.deepPurple.shade800);

        if (data.transferFromCone) {
          _drawCone3D(
            canvas,
            center: leftC,
            rx: 52,
            ry: 16,
            hPx: 140,
            fillFraction: 1.0,
            edgeP: edgeP,
            hiddenP: hiddenP,
            baseFill: baseFill,
            liquidFill: Colors.teal.withAlpha(54),
            rLabel: 'r₁ = ${VolumeSolidsLogic.fmt(data.dim1)}',
            hLabel: 'h₁ = ${VolumeSolidsLogic.fmt(data.dim2)}',
          );
        } else {
          _drawCylinder3D(
            canvas,
            center: leftC,
            rx: 46,
            ry: 15,
            hPx: 140,
            fillFraction: 1.0,
            edgeP: edgeP,
            hiddenP: hiddenP,
            baseFill: baseFill,
            liquidFill: Colors.teal.withAlpha(54),
            rLabel: 'r₁ = ${VolumeSolidsLogic.fmt(data.dim1)}',
            hLabel: 'h₁ = ${VolumeSolidsLogic.fmt(data.dim2)}',
          );
        }

        final double fill2 =
        (data.secondHeightVal / math.max(data.dim2 * 1.4, data.secondHeightVal * 1.25))
            .clamp(0.18, 0.88);
        if (data.transferToCone) {
          _drawCone3D(
            canvas,
            center: rightC,
            rx: 58,
            ry: 17,
            hPx: 140,
            fillFraction: fill2,
            edgeP: edgeP,
            hiddenP: hiddenP,
            baseFill: baseFill,
            liquidFill: (hHot ? Colors.deepOrange : Colors.teal).withAlpha(64),
            rLabel: 'r₂ = ${VolumeSolidsLogic.fmt(data.dim4)}',
            hLabel: 'h₂ = ${VolumeSolidsLogic.fmt(data.secondHeightVal)}',
          );
        } else {
          _drawCylinder3D(
            canvas,
            center: rightC,
            rx: 58,
            ry: 17,
            hPx: 140,
            fillFraction: fill2,
            edgeP: edgeP,
            hiddenP: hiddenP,
            baseFill: baseFill,
            liquidFill: (hHot ? Colors.deepOrange : Colors.teal).withAlpha(64),
            rLabel: 'r₂ = ${VolumeSolidsLogic.fmt(data.dim4)}',
            hLabel: 'h₂ = ${VolumeSolidsLogic.fmt(data.secondHeightVal)}',
          );
        }
        break;

    // =======================================================================
    // 2. 1/3 RATIO COMPARISON LAB (Cylinder vs. Cone)
    // =======================================================================
      case SolidVolumeKind.ratioComparison:
        final Offset leftC = Offset(size.width * 0.28, size.height * 0.53);
        final Offset rightC = Offset(size.width * 0.72, size.height * 0.53);

        _drawText(canvas, 'Cylinder: V = πr²h (3 Parts)', Offset(leftC.dx, 16),
            fontSize: 11.2, color: Colors.deepPurple.shade800);
        _drawText(canvas, 'Cone: V = ⅓ πr²h (1 Part)', Offset(rightC.dx, 16),
            fontSize: 11.2, color: Colors.teal.shade900);

        _drawCylinder3D(
          canvas,
          center: leftC,
          rx: 56,
          ry: 17,
          hPx: 148,
          fillFraction: 1.0,
          edgeP: edgeP,
          hiddenP: hiddenP,
          baseFill: baseFill,
          liquidFill: Colors.deepPurple.withAlpha(32),
          rLabel: 'r = ${VolumeSolidsLogic.fmt(data.dim1)}',
          hLabel: 'h = ${VolumeSolidsLogic.fmt(data.dim2)}',
        );
        _drawCone3D(
          canvas,
          center: rightC,
          rx: 56,
          ry: 17,
          hPx: 148,
          fillFraction: 1.0,
          edgeP: edgeP,
          hiddenP: hiddenP,
          baseFill: baseFill,
          liquidFill: Colors.teal.withAlpha(56),
          rLabel: 'r = ${VolumeSolidsLogic.fmt(data.dim1)}',
          hLabel: 'h = ${VolumeSolidsLogic.fmt(data.dim2)}',
        );
        break;

    // =======================================================================
    // 3. CYLINDER
    // =======================================================================
      case SolidVolumeKind.cylinder:
        _drawCylinder3D(
          canvas,
          center: center,
          rx: 66,
          ry: 20,
          hPx: 158,
          fillFraction: data.fillFraction,
          edgeP: edgeP,
          hiddenP: hiddenP,
          baseFill: baseFill,
          liquidFill: volFill,
          rLabel: 'r = ${VolumeSolidsLogic.fmt(data.dim1)} ${data.unit}',
          hLabel: 'h = ${VolumeSolidsLogic.fmt(data.dim2)} ${data.unit}',
        );
        break;

    // =======================================================================
    // 4. CONE
    // =======================================================================
      case SolidVolumeKind.cone:
        _drawCone3D(
          canvas,
          center: center,
          rx: 70,
          ry: 20,
          hPx: 158,
          fillFraction: data.fillFraction,
          edgeP: edgeP,
          hiddenP: hiddenP,
          baseFill: baseFill,
          liquidFill: volFill,
          rLabel: 'r = ${VolumeSolidsLogic.fmt(data.dim1)} ${data.unit}',
          hLabel: 'h = ${VolumeSolidsLogic.fmt(data.dim2)} ${data.unit}',
        );
        break;

    // =======================================================================
    // 5. CUBE & CUBOID
    // =======================================================================
      case SolidVolumeKind.cube:
      case SolidVolumeKind.cuboid:
        final bool isCube = data.visualKind == SolidVolumeKind.cube;
        final double w = isCube ? 116.0 : 144.0;
        final double h = isCube ? 116.0 : 94.0;
        const double dx = 46.0, dy = -34.0;

        final Offset p0 = Offset(center.dx - w / 2 - 18, center.dy + h / 2 + 16);
        final Offset p1 = Offset(p0.dx + w, p0.dy);
        final Offset p2 = Offset(p1.dx, p1.dy - h);
        final Offset p3 = Offset(p0.dx, p0.dy - h);
        final Offset b0 = Offset(p0.dx + dx, p0.dy + dy);
        final Offset b1 = Offset(p1.dx + dx, p1.dy + dy);
        final Offset b2 = Offset(p2.dx + dx, p2.dy + dy);
        final Offset b3 = Offset(p3.dx + dx, p3.dy + dy);

        final Path frontF = Path()..addPolygon([p0, p1, p2, p3], true);
        final Path rightF = Path()..addPolygon([p1, b1, b2, p2], true);
        final Path topF = Path()..addPolygon([p3, p2, b2, b3], true);
        final Path botF = Path()..addPolygon([p0, p1, b1, b0], true);

        canvas.drawPath(frontF, Paint()..color = volFill);
        canvas.drawPath(rightF, Paint()..color = volFill);
        canvas.drawPath(topF, Paint()..color = volFill);
        canvas.drawPath(botF, Paint()..color = baseFill);

        _drawDashed(canvas, p0, b0, hiddenP);
        _drawDashed(canvas, b0, b1, hiddenP);
        _drawDashed(canvas, b0, b3, hiddenP);

        canvas.drawPath(frontF, edgeP);
        canvas.drawPath(rightF, edgeP);
        canvas.drawLine(p3, b3, edgeP);
        canvas.drawLine(b3, b2, edgeP);

        _drawText(
          canvas,
          '${VolumeSolidsLogic.fmt(data.dim1)} ${data.unit}',
          Offset((p0.dx + p1.dx) / 2, p0.dy + 14),
          pillBg: true,
        );
        if (!isCube) {
          _drawText(
            canvas,
            '${VolumeSolidsLogic.fmt(data.dim2)} ${data.unit}',
            Offset((p1.dx + b1.dx) / 2 + 24, (p1.dy + b1.dy) / 2 + 8),
            pillBg: true,
          );
          _drawText(
            canvas,
            '${VolumeSolidsLogic.fmt(data.dim3)} ${data.unit}',
            Offset(b1.dx + 24, (b1.dy + b2.dy) / 2),
            pillBg: true,
          );
        }
        break;

    // =======================================================================
    // 6. TRIANGULAR & TRAPEZOIDAL PRISMS
    // =======================================================================
      case SolidVolumeKind.triangularPrism:
      case SolidVolumeKind.trapezoidalPrism:
        final bool isTrap = data.visualKind == SolidVolumeKind.trapezoidalPrism;
        const double depthX = 86.0, depthY = -44.0;
        final List<Offset> frontPts = !isTrap
            ? [
          Offset(center.dx - 86, center.dy + 54),
          Offset(center.dx + 28, center.dy + 54),
          Offset(center.dx - 54, center.dy - 42),
        ]
            : [
          Offset(center.dx - 88, center.dy + 54),
          Offset(center.dx + 34, center.dy + 54),
          Offset(center.dx - 16, center.dy - 36),
          Offset(center.dx - 88, center.dy - 36),
        ];
        final List<Offset> backPts =
        frontPts.map((p) => Offset(p.dx + depthX, p.dy + depthY)).toList();

        for (int i = 0; i < frontPts.length; i++) {
          final int next = (i + 1) % frontPts.length;
          final Path sideP = Path()
            ..addPolygon(
                [frontPts[i], frontPts[next], backPts[next], backPts[i]], true);
          canvas.drawPath(sideP, Paint()..color = volFill);
          canvas.drawPath(sideP, edgeP);
        }
        final Path frontEnd = Path()..addPolygon(frontPts, true);
        canvas.drawPath(frontEnd, Paint()..color = baseFill);
        canvas.drawPath(frontEnd, edgeP);

        _drawText(
          canvas,
          'Length L = ${VolumeSolidsLogic.fmt(data.dim4)} ${data.unit}',
          Offset((frontPts[1].dx + backPts[1].dx) / 2 + 40,
              (frontPts[1].dy + backPts[1].dy) / 2 + 12),
          pillBg: true,
        );
        break;

    // =======================================================================
    // 7. PYRAMID
    // =======================================================================
      case SolidVolumeKind.pyramid:
        final Offset apex = Offset(center.dx, center.dy - 82);
        final Offset cBase = Offset(center.dx, center.dy + 48);
        final Offset fL = Offset(cBase.dx - 82, cBase.dy + 26);
        final Offset fR = Offset(cBase.dx + 46, cBase.dy + 26);
        final Offset bR = Offset(cBase.dx + 82, cBase.dy - 26);
        final Offset bL = Offset(cBase.dx - 46, cBase.dy - 26);

        canvas.drawPath(
            Path()..addPolygon([fL, fR, bR, bL], true), Paint()..color = baseFill);
        canvas.drawPath(
            Path()..addPolygon([apex, fL, fR], true), Paint()..color = volFill);
        canvas.drawPath(
            Path()..addPolygon([apex, fR, bR], true), Paint()..color = volFill);

        _drawDashed(canvas, bL, bR, hiddenP);
        _drawDashed(canvas, bL, fL, hiddenP);
        _drawDashed(canvas, apex, bL, hiddenP);

        canvas.drawLine(fL, fR, edgeP);
        canvas.drawLine(fR, bR, edgeP);
        canvas.drawLine(apex, fL, edgeP);
        canvas.drawLine(apex, fR, edgeP);
        canvas.drawLine(apex, bR, edgeP);

        _drawDashed(
          canvas,
          apex,
          cBase,
          Paint()
            ..color = Colors.teal.shade700
            ..strokeWidth = 2.0,
        );
        _drawText(
          canvas,
          'h = ${VolumeSolidsLogic.fmt(data.dim3)} ${data.unit}',
          Offset(cBase.dx - 28, (apex.dy + cBase.dy) / 2),
          color: Colors.teal.shade900,
          pillBg: true,
        );
        _drawText(
          canvas,
          '${VolumeSolidsLogic.fmt(data.dim1)} × ${VolumeSolidsLogic.fmt(data.dim2)} ${data.unit}',
          Offset((fL.dx + fR.dx) / 2, fL.dy + 15),
          pillBg: true,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _SolidVolumePainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}