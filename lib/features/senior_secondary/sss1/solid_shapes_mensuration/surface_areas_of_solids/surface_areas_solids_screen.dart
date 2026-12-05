import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'surface_areas_solids_logic.dart';
import 'surface_areas_solids_models.dart';

class SurfaceAreasSolidsScreen extends StatefulWidget {
  const SurfaceAreasSolidsScreen({super.key});

  @override
  State<SurfaceAreasSolidsScreen> createState() =>
      _SurfaceAreasSolidsScreenState();
}

class _SurfaceAreasSolidsScreenState extends State<SurfaceAreasSolidsScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _solidMode = 0; // 0..4
  int _variant = 0; // Mode-specific variant
  int _closureCase = 0; // Mode 0 closure/reverse selector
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
  SolidSurfaceResult? _result;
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

  void _applyPreset(SolidSurfacePreset p) {
    setState(() {
      _solidMode = p.solidMode;
      _variant = p.variant;
      _closureCase = p.closureCase;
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
            'Please enter a solid surface area question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Solid Shapes: Mensuration — Surface Areas of Solids.
      Choose solidMode:
      - solidMode 0 (Cube & Cuboid):
        * variant 0 = Cube: closureCase 0=Closed 6-face (p1=edge), 1=Open-top 5-face (p1=edge), 2=Reverse Edge from SA (p1=SA).
        * variant 1 = Cuboid: closureCase 0=Closed 6-face (p1=x, p2=y, p3=z), 1=Open-top 5-face (p1=x, p2=y, p3=z), 2=4 walls only (p1=x, p2=y, p3=z), 3=Reverse Height z (p1=SA, p2=x, p3=y).
      - solidMode 1 (Cylinder):
        * variant 0=Hollow Both Open, 1=One End Closed, 2=Both Ends Closed, 3=Reverse Height h (p1=CSA, p2=r or d).
        * p1=r or d (for variants 0-2), p2=height h; useDiameter=true if diameter given.
      - solidMode 2 (Cone):
        * variant 0=Given r/d & Slant l (p1=r or d, p2=l), variant 1=Given r/d & Height h (p1=r or d, p2=h), variant 2=Folded from Sector (p1=sector radius l, p2=sector angle θ°).
      - solidMode 3 (Prism):
        * variant 0=Right-Triangular (p1=leg a, p2=leg b, p3=length L), variant 1=General Triangular (p1=a, p2=b, p3=c, p4=length L), variant 2=Trapezoidal (p1=top a, p2=bottom b, p3=slant s, p4=length L).
      - solidMode 4 (Square-Based Pyramid):
        * variant 0=Given Base Side s & Height h (p1=s, p2=h), variant 1=Given Base Side s & Face Slant l_face (p1=s, p2=l_face).
      - piMode: 0 for 22/7, 1 for 3.142, 2 for exact pi. unit: "cm", "m", or "mm".

      Return ONLY valid JSON:
      {"solidMode": 4, "variant": 0, "closureCase": 0, "useDiameter": false, "piMode": 0, "unit": "cm", "p1": "6", "p2": "13", "p3": "", "p4": ""}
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
        _solidMode =
            ((jsonMap['solidMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _closureCase =
            ((jsonMap['closureCase'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _useDiameter = (jsonMap['useDiameter'] as bool?) ?? false;
        _piMode = ((jsonMap['piMode'] as num?)?.toInt() ?? 0).clamp(0, 2);
        final String u = (jsonMap['unit'] ?? 'cm').toString();
        _unit = SurfaceAreasSolidsLogic.units.contains(u) ? u : 'cm';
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
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the 3D Builder.',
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
    final res = SurfaceAreasSolidsLogic.solve(
      solidMode: _solidMode,
      variant: _variant,
      closureCase: _closureCase,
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
    String s(TextEditingController c) => c.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(c.text);

    switch (_solidMode) {
      case 0:
        if (_variant == 0) {
          if (_closureCase == 2) {
            return '6x^2 = ${s(_p1Ctrl)} \\implies x = \\sqrt{\\frac{${s(_p1Ctrl)}}{6}}';
          }
          final int f = _closureCase == 1 ? 5 : 6;
          return '\\text{Cube: } \\text{SA} = ${f}(${s(_p1Ctrl)})^2';
        }
        if (_closureCase == 3) {
          return '2(${s(_p2Ctrl)})(${s(_p3Ctrl)}) + 2(${s(_p2Ctrl)} + ${s(_p3Ctrl)})z = ${s(_p1Ctrl)}';
        }
        return '\\text{Cuboid: } \\text{SA} = 2(${s(_p1Ctrl)}\\cdot ${s(_p2Ctrl)} + ${s(_p2Ctrl)}\\cdot ${s(_p3Ctrl)} + ${s(_p1Ctrl)}\\cdot ${s(_p3Ctrl)})';
      case 1:
        if (_variant == 0) return '\\text{Hollow Cylinder: } \\text{CSA} = 2\\pi r h';
        if (_variant == 1) return '\\text{1-End Closed: } \\text{SA} = 2\\pi r h + \\pi r^2';
        if (_variant == 2) return '\\text{Closed Tin: } \\text{TSA} = 2\\pi r(h + r)';
        return '2\\pi r h = ${s(_p1Ctrl)} \\implies h = ?';
      case 2:
        if (_variant == 2) {
          return 'r = \\frac{${s(_p2Ctrl)}^\\circ}{360^\\circ}(${s(_p1Ctrl)}), \\quad \\text{TSA} = \\pi r(l + r)';
        }
        return '\\text{Cone: } \\text{CSA} = \\pi r l, \\quad \\text{TSA} = \\pi r(l + r)';
      case 3:
        return '\\text{Prism: } \\text{TSA} = 2(\\text{End Area}) + (\\text{End Perim} \\times ${s(_variant == 0 ? _p3Ctrl : _p4Ctrl)})';
      default:
        return '\\text{Square Pyramid: } \\text{TSA} = (${s(_p1Ctrl)})^2 + 4\\left(\\frac{1}{2} \\cdot ${s(_p1Ctrl)} \\cdot l_{\\text{face}}\\right)';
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
    const presets = SurfaceAreasSolidsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Solid Surface Area Examples (1-Tap):",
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
                    Icons.view_in_ar_rounded,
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
      (id: 0, title: 'Cube & Cuboid', sub: '6-Face, 5-Face\n& Reverse Edge'),
      (id: 1, title: 'Cylinder SA', sub: 'Open, 1-End,\nClosed & Rev h'),
      (id: 2, title: 'Cone SA', sub: 'πrl, πr(l+r) &\nSector-Folded'),
      (id: 3, title: 'Prisms SA', sub: 'Triangular &\nTrapezoidal'),
      (id: 4, title: 'Pyramid SA', sub: 'Square Base +\n4 Triangles'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the 3D Solid Surface Area Studio:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _solidMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _solidMode = m.id;
                      _variant = 0;
                      _closureCase = 0;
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

    final bool needsPi = _solidMode == 1 || _solidMode == 2;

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
            label: 'Live 3D Surface Area Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Count every exposed face of the 3D solid (open ends are excluded from Surface Area!).',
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
              for (final u in SurfaceAreasSolidsLogic.units)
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
                  if (!(_solidMode == 1 && _variant == 3)) (id: 2, l: 'Exact π'),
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

          if (_solidMode == 0) ...[
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Cube (6x²)'),
                (id: 1, l: 'Cuboid (2(xy+yz+xz))'),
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
                    _closureCase = 0;
                    _clearFields();
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            if (_variant == 0) ...[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: const [
                  (id: 0, l: 'Closed Cube (6 Faces)'),
                  (id: 1, l: 'Open-Top Cube (5 Faces)'),
                  (id: 2, l: 'Find Edge from TSA'),
                ].map((o) {
                  final sel = _closureCase == o.id;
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
                      _closureCase = o.id;
                      _clearFields();
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              slot(
                _p1Ctrl,
                _closureCase == 2
                    ? 'Total Surface Area ($_unit²)'
                    : 'Cube Edge x ($_unit)',
                _closureCase == 2 ? 'e.g. 290' : 'e.g. 5',
              ),
            ] else ...[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: const [
                  (id: 0, l: 'Closed (6 Faces)'),
                  (id: 1, l: 'Open-Top (5 Faces)'),
                  (id: 2, l: '4 Walls Only'),
                  (id: 3, l: 'Find Height z from SA'),
                ].map((o) {
                  final sel = _closureCase == o.id;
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
                      _closureCase = o.id;
                      _clearFields();
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              if (_closureCase == 3)
                Row(
                  children: [
                    Expanded(
                      child: slot(_p1Ctrl, 'Total SA ($_unit²)', 'e.g. 130'),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: slot(_p2Ctrl, 'Length x ($_unit)', 'e.g. 7'),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: slot(_p3Ctrl, 'Width y ($_unit)', 'e.g. 5'),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: slot(_p1Ctrl, 'Length x ($_unit)', 'e.g. 8'),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: slot(_p2Ctrl, 'Width y ($_unit)', 'e.g. 3.5'),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: slot(_p3Ctrl, 'Height z ($_unit)', 'e.g. 6'),
                    ),
                  ],
                ),
            ],
          ] else if (_solidMode == 1) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Hollow (Both Open)'),
                (id: 1, l: '1 End Closed (Cup)'),
                (id: 2, l: 'Both Ends Closed (Tin)'),
                (id: 3, l: 'Find Height h from CSA'),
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
            const SizedBox(height: 10),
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
            const SizedBox(height: 10),
            if (_variant == 3)
              Row(
                children: [
                  Expanded(
                    child: slot(_p1Ctrl, 'Curved SA ($_unit²)', 'e.g. 704'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      _useDiameter
                          ? 'Base Diameter d ($_unit)'
                          : 'Base Radius r ($_unit)',
                      'e.g. 8',
                    ),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      _useDiameter
                          ? 'Base Diameter d ($_unit)'
                          : 'Base Radius r ($_unit)',
                      'e.g. 21',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(_p2Ctrl, 'Cylinder Height h ($_unit)', 'e.g. 35'),
                  ),
                ],
              ),
          ] else if (_solidMode == 2) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Given Base & Slant l'),
                (id: 1, l: 'Given Base & Height h'),
                (id: 2, l: 'Folded from Sector (l, θ)'),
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
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    _variant == 2
                        ? 'Sector Radius l ($_unit)'
                        : (_useDiameter
                        ? 'Base Diameter d ($_unit)'
                        : 'Base Radius r ($_unit)'),
                    _variant == 2 ? 'e.g. 7' : 'e.g. 10',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _variant == 0
                        ? 'Slant Height l ($_unit)'
                        : (_variant == 1
                        ? 'Perp. Height h ($_unit)'
                        : 'Sector Angle θ (°)'),
                    _variant == 0
                        ? 'e.g. 45'
                        : (_variant == 1 ? 'e.g. 12' : 'e.g. 270'),
                  ),
                ),
              ],
            ),
          ] else if (_solidMode == 3) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Right-Triangular Prism'),
                (id: 1, l: 'General Triangular (SSS)'),
                (id: 2, l: 'Trapezoidal Prism'),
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
            const SizedBox(height: 10),
            if (_variant == 0)
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Leg a ($_unit)', 'e.g. 3')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'Leg b ($_unit)', 'e.g. 4')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Length L ($_unit)', 'e.g. 7')),
                ],
              )
            else if (_variant == 1) ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Side a ($_unit)', 'e.g. 5')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'Side b ($_unit)', 'e.g. 6')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Side c ($_unit)', 'e.g. 7')),
                ],
              ),
              const SizedBox(height: 8),
              slot(_p4Ctrl, 'Prism Length L ($_unit)', 'e.g. 10'),
            ] else ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Top Side a ($_unit)', 'e.g. 3')),
                  const SizedBox(width: 8),
                  Expanded(
                      child: slot(_p2Ctrl, 'Bottom Side b ($_unit)', 'e.g. 8')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                      child: slot(_p3Ctrl, 'Slanted Side s ($_unit)', 'e.g. 6')),
                  const SizedBox(width: 8),
                  Expanded(
                      child: slot(_p4Ctrl, 'Prism Length L ($_unit)', 'e.g. 10')),
                ],
              ),
            ],
          ] else ...[
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Given Base s & Height h'),
                (id: 1, l: 'Given Base s & Face Slant l'),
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
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: slot(_p1Ctrl, 'Square Base Side s ($_unit)', 'e.g. 6'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _variant == 0
                        ? 'Perp. Height h ($_unit)'
                        : 'Face Slant Height l ($_unit)',
                    _variant == 0 ? 'e.g. 13' : 'e.g. 13.34',
                  ),
                ),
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
                  "🧊 3D Solid Builder",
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
                    "Snap a photo or type any WAEC/SS1 surface area question for a Cube, Cuboid, Cylinder, Cone, Prism, or Pyramid!",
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
              labelText: "Surface Area of Solids Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. A square-based pyramid has height 13 cm and square base side 6 cm. Calculate its total surface area.",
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
                "Extract & Launch 3D Surface Solver",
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
              "Solve 3D Surface Area Step-by-Step",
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

  Widget _buildPlaybackControlBar(SolidSurfaceResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final SolidSurfaceStep activeInfo =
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
                        ? '**Complete 3D Solid & Unfolded Net Shown!** Tap **Step 1** or any step card below to spotlight each face.'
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
      SolidSurfaceCanvasData cd,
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
                  painter: _SolidSurfaceAndNetPainter(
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

    final SolidSurfaceCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 700.0);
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
                "1. Split-Canvas 3D Solid & Unfolded 2D Net:",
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
          "2. Verified Surface Area & Dimension Answers:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight Faces!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((SolidSurfaceStep st) {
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
                            : '📐 ${st.ruleUsed}',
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
          'Surface Areas of Solids',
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

/// Split-Canvas 3D Isometric Solid (Left) + Unfolded 2D Net / Face Breakdown (Right).
class _SolidSurfaceAndNetPainter extends CustomPainter {
  final SolidSurfaceCanvasData data;
  final int highlightStep;

  const _SolidSurfaceAndNetPainter({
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
        double fontSize = 10.4,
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
        width: tp.width + 8,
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

  void _drawRightAngle(
      Canvas canvas, Offset v, Offset dirA, Offset dirB, Paint p) {
    if (dirA.distance < 1 || dirB.distance < 1) return;
    final Offset e1 = (dirA / dirA.distance) * 9.0;
    final Offset e2 = (dirB / dirB.distance) * 9.0;
    canvas.drawLine(v + e1, v + e1 + e2, p);
    canvas.drawLine(v + e1 + e2, v + e2, p);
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

    // Split canvas: Left 54% = 3D Isometric Solid, Right 46% = Unfolded 2D Net
    final double splitX = size.width * 0.54;
    canvas.drawLine(
      Offset(splitX, 14),
      Offset(splitX, size.height - 14),
      Paint()
        ..color = Colors.deepPurple.shade100
        ..strokeWidth = 1.4,
    );

    final Offset leftCenter = Offset(splitX * 0.50, size.height * 0.54);
    final Offset rightCenter =
    Offset(splitX + (size.width - splitX) * 0.50, size.height * 0.54);

    final bool baseHot =
        highlightStep != -1 && data.baseHighlightSteps.contains(highlightStep);
    final bool latHot = highlightStep != -1 &&
        data.lateralHighlightSteps.contains(highlightStep);
    final bool totHot =
        highlightStep != -1 && data.totalHighlightSteps.contains(highlightStep);

    final Paint edgeP = Paint()
      ..color = Colors.deepPurple.shade800
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final Paint hiddenP = Paint()
      ..color = Colors.blueGrey.shade300
      ..strokeWidth = 1.5;

    final Color baseFill = (baseHot || totHot)
        ? Colors.deepOrange.withAlpha(65)
        : Colors.teal.withAlpha(42);
    final Color latFill = (latHot || totHot)
        ? Colors.deepOrange.withAlpha(56)
        : Colors.deepPurple.withAlpha(24);

    _drawText(canvas, '3D Solid View', Offset(leftCenter.dx, 14),
        fontSize: 11.0, color: Colors.deepPurple.shade800);
    _drawText(canvas, 'Unfolded 2D Net (Faces)', Offset(rightCenter.dx, 14),
        fontSize: 11.0, color: Colors.teal.shade900);

    switch (data.solidKind) {
    // =======================================================================
    // 1. CUBE & CUBOID (3D Isometric Box + 6-Face Cross Net)
    // =======================================================================
      case SolidSurfaceKind.cube:
      case SolidSurfaceKind.cuboid:
        final bool isCube = data.solidKind == SolidSurfaceKind.cube;
        final double w = isCube ? 92.0 : 108.0;
        final double h = isCube ? 92.0 : 76.0;
        const double dx = 36.0;
        const double dy = -26.0;

        final Offset p0 = Offset(leftCenter.dx - w / 2 - 14, leftCenter.dy + h / 2 + 12);
        final Offset p1 = Offset(p0.dx + w, p0.dy);
        final Offset p2 = Offset(p1.dx, p1.dy - h);
        final Offset p3 = Offset(p0.dx, p0.dy - h);

        final Offset b0 = Offset(p0.dx + dx, p0.dy + dy);
        final Offset b1 = Offset(p1.dx + dx, p1.dy + dy);
        final Offset b2 = Offset(p2.dx + dx, p2.dy + dy);
        final Offset b3 = Offset(p3.dx + dx, p3.dy + dy);

        // Front & Right faces (Lateral walls)
        final Path frontFace = Path()
          ..moveTo(p0.dx, p0.dy)
          ..lineTo(p1.dx, p1.dy)
          ..lineTo(p2.dx, p2.dy)
          ..lineTo(p3.dx, p3.dy)
          ..close();
        final Path rightFace = Path()
          ..moveTo(p1.dx, p1.dy)
          ..lineTo(b1.dx, b1.dy)
          ..lineTo(b2.dx, b2.dy)
          ..lineTo(p2.dx, p2.dy)
          ..close();
        canvas.drawPath(frontFace, Paint()..color = latFill);
        canvas.drawPath(rightFace, Paint()..color = latFill);

        // Top face (if closed)
        if (data.closureCase == 0) {
          final Path topFace = Path()
            ..moveTo(p3.dx, p3.dy)
            ..lineTo(p2.dx, p2.dy)
            ..lineTo(b2.dx, b2.dy)
            ..lineTo(b3.dx, b3.dy)
            ..close();
          canvas.drawPath(topFace, Paint()..color = baseFill);
        }

        // Hidden back edges
        _drawDashed(canvas, p0, b0, hiddenP);
        _drawDashed(canvas, b0, b1, hiddenP);
        _drawDashed(canvas, b0, b3, hiddenP);

        // Visible solid edges
        canvas.drawPath(frontFace, edgeP);
        canvas.drawPath(rightFace, edgeP);
        canvas.drawLine(p3, b3, edgeP);
        canvas.drawLine(b3, b2, edgeP);

        _drawText(
          canvas,
          '${SurfaceAreasSolidsLogic.fmt(data.dim1)} ${data.unit}',
          Offset((p0.dx + p1.dx) / 2, p0.dy + 13),
          pillBg: true,
        );
        if (!isCube) {
          _drawText(
            canvas,
            '${SurfaceAreasSolidsLogic.fmt(data.dim2)}',
            Offset((p1.dx + b1.dx) / 2 + 16, (p1.dy + b1.dy) / 2 + 8),
            pillBg: true,
          );
          _drawText(
            canvas,
            '${SurfaceAreasSolidsLogic.fmt(data.dim3)}',
            Offset(b1.dx + 16, (b1.dy + b2.dy) / 2),
            pillBg: true,
          );
        }

        // Right Panel: 2D Cross Net
        const double nw = 48.0, nh = 38.0;
        final Offset nc = rightCenter;
        void drawNetRect(Rect r, Color col, String lbl) {
          canvas.drawRect(r, Paint()..color = col);
          canvas.drawRect(r, edgeP);
          _drawText(canvas, lbl, r.center, fontSize: 9.2);
        }

        // Base center
        drawNetRect(Rect.fromCenter(center: nc, width: nw, height: nh), baseFill, 'Base');
        // 4 side walls
        drawNetRect(Rect.fromCenter(center: Offset(nc.dx, nc.dy - nh), width: nw, height: nh), latFill, 'Back');
        drawNetRect(Rect.fromCenter(center: Offset(nc.dx, nc.dy + nh), width: nw, height: nh), latFill, 'Front');
        drawNetRect(Rect.fromCenter(center: Offset(nc.dx - nw, nc.dy), width: nw, height: nh), latFill, 'Left');
        drawNetRect(Rect.fromCenter(center: Offset(nc.dx + nw, nc.dy), width: nw, height: nh), latFill, 'Right');
        // Top lid (only if closed 6-face!)
        if (data.closureCase == 0) {
          drawNetRect(Rect.fromCenter(center: Offset(nc.dx, nc.dy - 2 * nh), width: nw, height: nh), baseFill, 'Top');
        }
        break;

    // =======================================================================
    // 2. CYLINDER (3D Cylinder + Unrolled Rectangle 2πr × h & 0/1/2 Circles)
    // =======================================================================
      case SolidSurfaceKind.cylinder:
        const double rx = 52.0, ry = 17.0, cylH = 128.0;
        final Offset topC = Offset(leftCenter.dx, leftCenter.dy - cylH / 2);
        final Offset botC = Offset(leftCenter.dx, leftCenter.dy + cylH / 2);

        // Curved wall fill
        final Path wallPath = Path()
          ..moveTo(topC.dx - rx, topC.dy)
          ..lineTo(botC.dx - rx, botC.dy)
          ..arcTo(Rect.fromCenter(center: botC, width: rx * 2, height: ry * 2), math.pi, -math.pi, false)
          ..lineTo(topC.dx + rx, topC.dy)
          ..arcTo(Rect.fromCenter(center: topC, width: rx * 2, height: ry * 2), 0, math.pi, false)
          ..close();
        canvas.drawPath(wallPath, Paint()..color = latFill);

        final Rect topOval = Rect.fromCenter(center: topC, width: rx * 2, height: ry * 2);
        final Rect botOval = Rect.fromCenter(center: botC, width: rx * 2, height: ry * 2);

        if (data.closureCase >= 1) {
          canvas.drawOval(botOval, Paint()..color = baseFill);
        }
        if (data.closureCase == 2) {
          canvas.drawOval(topOval, Paint()..color = baseFill);
        }

        canvas.drawOval(topOval, edgeP);
        canvas.drawArc(botOval, 0, math.pi, false, edgeP);
        canvas.drawArc(botOval, math.pi, math.pi, false, hiddenP);
        canvas.drawLine(Offset(topC.dx - rx, topC.dy), Offset(botC.dx - rx, botC.dy), edgeP);
        canvas.drawLine(Offset(topC.dx + rx, topC.dy), Offset(botC.dx + rx, botC.dy), edgeP);

        _drawDashed(canvas, topC, Offset(topC.dx + rx, topC.dy), Paint()..color = Colors.teal.shade700..strokeWidth = 1.8);
        _drawText(canvas, 'r = ${SurfaceAreasSolidsLogic.fmt(data.dim1)}', Offset(topC.dx + rx * 0.5, topC.dy - 12), fontSize: 9.8, pillBg: true);
        _drawText(canvas, 'h = ${SurfaceAreasSolidsLogic.fmt(data.dim2)}', Offset(topC.dx + rx + 26, leftCenter.dy), fontSize: 10.0, pillBg: true);

        // Right Panel: Unrolled Rectangle (2πr × h) + 0, 1, or 2 Circles
        final Rect unrolledRect = Rect.fromCenter(center: rightCenter, width: 148, height: 82);
        canvas.drawRect(unrolledRect, Paint()..color = latFill);
        canvas.drawRect(unrolledRect, edgeP);
        _drawText(canvas, '2πrh', unrolledRect.center, fontSize: 10.8, color: Colors.deepPurple.shade900);
        _drawText(canvas, 'Width = 2πr', Offset(unrolledRect.center.dx, unrolledRect.bottom + 11), fontSize: 9.4);

        const double netR = 22.0;
        if (data.closureCase >= 1) {
          final Offset botCircleC = Offset(unrolledRect.center.dx, unrolledRect.bottom + netR + 22);
          canvas.drawCircle(botCircleC, netR, Paint()..color = baseFill);
          canvas.drawCircle(botCircleC, netR, edgeP);
          _drawText(canvas, 'πr²', botCircleC, fontSize: 9.4);
        }
        if (data.closureCase == 2) {
          final Offset topCircleC = Offset(unrolledRect.center.dx, unrolledRect.top - netR - 6);
          canvas.drawCircle(topCircleC, netR, Paint()..color = baseFill);
          canvas.drawCircle(topCircleC, netR, edgeP);
          _drawText(canvas, 'πr²', topCircleC, fontSize: 9.4);
        }
        break;

    // =======================================================================
    // 3. CONE (3D Cone + Unfolded Sector πrl & Base Circle πr²)
    // =======================================================================
      case SolidSurfaceKind.cone:
        const double rx = 56.0, ry = 17.0, coneH = 128.0;
        final Offset apex = Offset(leftCenter.dx, leftCenter.dy - coneH / 2 - 6);
        final Offset baseC = Offset(leftCenter.dx, leftCenter.dy + coneH / 2);
        final Rect baseOval = Rect.fromCenter(center: baseC, width: rx * 2, height: ry * 2);

        final Path coneWall = Path()
          ..moveTo(apex.dx, apex.dy)
          ..lineTo(baseC.dx - rx, baseC.dy)
          ..arcTo(baseOval, math.pi, -math.pi, false)
          ..lineTo(apex.dx, apex.dy)
          ..close();
        canvas.drawPath(coneWall, Paint()..color = latFill);
        canvas.drawOval(baseOval, Paint()..color = baseFill);

        canvas.drawArc(baseOval, 0, math.pi, false, edgeP);
        canvas.drawArc(baseOval, math.pi, math.pi, false, hiddenP);
        canvas.drawLine(apex, Offset(baseC.dx - rx, baseC.dy), edgeP);
        canvas.drawLine(apex, Offset(baseC.dx + rx, baseC.dy), edgeP);

        _drawDashed(canvas, apex, baseC, Paint()..color = Colors.teal.shade700..strokeWidth = 1.8);
        _drawDashed(canvas, baseC, Offset(baseC.dx + rx, baseC.dy), Paint()..color = Colors.indigo.shade700..strokeWidth = 1.8);
        _drawRightAngle(canvas, baseC, const Offset(0, -1), const Offset(1, 0), Paint()..color = Colors.teal.shade800..strokeWidth = 1.4..style = PaintingStyle.stroke);

        _drawText(canvas, 'l = ${SurfaceAreasSolidsLogic.fmt(data.dim3)}', Offset(baseC.dx + rx * 0.5 + 24, leftCenter.dy - 8), fontSize: 10.0, pillBg: true);
        _drawText(canvas, 'r = ${SurfaceAreasSolidsLogic.fmt(data.dim1)}', Offset(baseC.dx + rx * 0.5, baseC.dy + 15), fontSize: 9.8, pillBg: true);

        // Right Panel: Unfolded Sector (πrl) + Base Circle (πr²)
        final Offset secC = Offset(rightCenter.dx, rightCenter.dy - 46);
        const double secR = 72.0;
        final Rect secOval = Rect.fromCircle(center: secC, radius: secR);
        canvas.drawArc(secOval, math.pi * 0.18, math.pi * 0.64, true, Paint()..color = latFill);
        canvas.drawArc(secOval, math.pi * 0.18, math.pi * 0.64, true, edgeP);
        _drawText(canvas, 'πrl', Offset(secC.dx, secC.dy + 42), fontSize: 10.5, color: Colors.deepPurple.shade900);

        final Offset baseNetC = Offset(rightCenter.dx, rightCenter.dy + 54);
        canvas.drawCircle(baseNetC, 25.0, Paint()..color = baseFill);
        canvas.drawCircle(baseNetC, 25.0, edgeP);
        _drawText(canvas, 'πr²', baseNetC, fontSize: 9.8);
        break;

    // =======================================================================
    // 4. TRIANGULAR & TRAPEZOIDAL PRISMS (3D Prism + End Cross-Section)
    // =======================================================================
      case SolidSurfaceKind.triangularPrism:
      case SolidSurfaceKind.trapezoidalPrism:
        final bool isTrap = data.solidKind == SolidSurfaceKind.trapezoidalPrism;
        const double depthX = 64.0, depthY = -36.0;

        late List<Offset> frontPts;
        if (!isTrap) {
          frontPts = [
            Offset(leftCenter.dx - 64, leftCenter.dy + 46),
            Offset(leftCenter.dx + 22, leftCenter.dy + 46),
            Offset(leftCenter.dx - 44, leftCenter.dy - 34),
          ];
        } else {
          frontPts = [
            Offset(leftCenter.dx - 68, leftCenter.dy + 46),
            Offset(leftCenter.dx + 26, leftCenter.dy + 46),
            Offset(leftCenter.dx - 16, leftCenter.dy - 26),
            Offset(leftCenter.dx - 68, leftCenter.dy - 26),
          ];
        }
        final List<Offset> backPts =
        frontPts.map((p) => Offset(p.dx + depthX, p.dy + depthY)).toList();

        // Lateral wall fills
        for (int i = 0; i < frontPts.length; i++) {
          final int next = (i + 1) % frontPts.length;
          final Path sideP = Path()
            ..moveTo(frontPts[i].dx, frontPts[i].dy)
            ..lineTo(frontPts[next].dx, frontPts[next].dy)
            ..lineTo(backPts[next].dx, backPts[next].dy)
            ..lineTo(backPts[i].dx, backPts[i].dy)
            ..close();
          canvas.drawPath(sideP, Paint()..color = latFill);
          canvas.drawPath(sideP, edgeP);
        }

        // Front end cross-section fill
        final Path frontEnd = Path()..addPolygon(frontPts, true);
        canvas.drawPath(frontEnd, Paint()..color = baseFill);
        canvas.drawPath(frontEnd, edgeP);

        _drawText(
          canvas,
          'L = ${SurfaceAreasSolidsLogic.fmt(data.dim4)} ${data.unit}',
          Offset((frontPts[1].dx + backPts[1].dx) / 2 + 28,
              (frontPts[1].dy + backPts[1].dy) / 2 + 10),
          fontSize: 10.0,
          pillBg: true,
        );

        // Right Panel: 2D End Cross-Section + Lateral Strip
        final Rect stripR = Rect.fromCenter(
            center: Offset(rightCenter.dx, rightCenter.dy + 34),
            width: 146,
            height: 54);
        canvas.drawRect(stripR, Paint()..color = latFill);
        canvas.drawRect(stripR, edgeP);
        _drawText(canvas, 'Side Walls = Perim × L', stripR.center, fontSize: 9.6);

        final List<Offset> miniEnd = !isTrap
            ? [
          Offset(rightCenter.dx - 44, rightCenter.dy - 14),
          Offset(rightCenter.dx + 44, rightCenter.dy - 14),
          Offset(rightCenter.dx - 24, rightCenter.dy - 68),
        ]
            : [
          Offset(rightCenter.dx - 48, rightCenter.dy - 14),
          Offset(rightCenter.dx + 48, rightCenter.dy - 14),
          Offset(rightCenter.dx + 16, rightCenter.dy - 64),
          Offset(rightCenter.dx - 48, rightCenter.dy - 64),
        ];
        final Path miniP = Path()..addPolygon(miniEnd, true);
        canvas.drawPath(miniP, Paint()..color = baseFill);
        canvas.drawPath(miniP, edgeP);
        _drawText(canvas, '2 × End Area', Offset(rightCenter.dx, rightCenter.dy - 32),
            fontSize: 9.6);
        break;

    // =======================================================================
    // 5. SQUARE-BASED PYRAMID (3D Pyramid showing h, l_face & e + Star Net)
    // =======================================================================
      case SolidSurfaceKind.squarePyramid:
        final Offset apex = Offset(leftCenter.dx, leftCenter.dy - 72);
        final Offset cBase = Offset(leftCenter.dx, leftCenter.dy + 42);
        final Offset fL = Offset(cBase.dx - 64, cBase.dy + 22);
        final Offset fR = Offset(cBase.dx + 36, cBase.dy + 22);
        final Offset bR = Offset(cBase.dx + 64, cBase.dy - 22);
        final Offset bL = Offset(cBase.dx - 36, cBase.dy - 22);

        final Path baseSq = Path()..addPolygon([fL, fR, bR, bL], true);
        canvas.drawPath(baseSq, Paint()..color = baseFill);

        final Path frontTri = Path()..addPolygon([apex, fL, fR], true);
        final Path rightTri = Path()..addPolygon([apex, fR, bR], true);
        canvas.drawPath(frontTri, Paint()..color = latFill);
        canvas.drawPath(rightTri, Paint()..color = latFill);

        _drawDashed(canvas, bL, bR, hiddenP);
        _drawDashed(canvas, bL, fL, hiddenP);
        _drawDashed(canvas, apex, bL, hiddenP);

        canvas.drawLine(fL, fR, edgeP);
        canvas.drawLine(fR, bR, edgeP);
        canvas.drawLine(apex, fL, edgeP);
        canvas.drawLine(apex, fR, edgeP);
        canvas.drawLine(apex, bR, edgeP);

        // Perpendicular height h & Face Slant height l_face to midpoint of front edge!
        final Offset midFront = Offset((fL.dx + fR.dx) / 2, (fL.dy + fR.dy) / 2);
        _drawDashed(canvas, apex, cBase,
            Paint()..color = Colors.teal.shade700..strokeWidth = 1.8);
        _drawDashed(canvas, cBase, midFront,
            Paint()..color = Colors.teal.shade700..strokeWidth = 1.6);
        canvas.drawLine(apex, midFront,
            Paint()..color = Colors.red.shade700..strokeWidth = 2.1);

        _drawText(
          canvas,
          'l_face = ${SurfaceAreasSolidsLogic.fmt(data.dim3)}',
          Offset(midFront.dx - 34, (apex.dy + midFront.dy) / 2 + 6),
          fontSize: 9.6,
          color: Colors.red.shade900,
          pillBg: true,
        );
        _drawText(
          canvas,
          'e = ${SurfaceAreasSolidsLogic.fmt(data.dim4)}',
          Offset((apex.dx + bR.dx) / 2 + 24, (apex.dy + bR.dy) / 2),
          fontSize: 9.6,
          color: Colors.deepPurple.shade900,
          pillBg: true,
        );
        _drawText(
          canvas,
          's = ${SurfaceAreasSolidsLogic.fmt(data.dim1)} ${data.unit}',
          Offset(midFront.dx, midFront.dy + 14),
          fontSize: 9.8,
          pillBg: true,
        );

        // Right Panel: 4-Petal Star Net (1 Square + 4 Congruent Triangles)
        const double ns = 46.0, petal = 42.0;
        final Rect sqR = Rect.fromCenter(center: rightCenter, width: ns, height: ns);
        canvas.drawRect(sqR, Paint()..color = baseFill);
        canvas.drawRect(sqR, edgeP);
        _drawText(canvas, 's²', sqR.center, fontSize: 10.2);

        void drawPetal(Offset a, Offset b, Offset tip) {
          final Path p = Path()..addPolygon([a, b, tip], true);
          canvas.drawPath(p, Paint()..color = latFill);
          canvas.drawPath(p, edgeP);
        }

        drawPetal(sqR.topLeft, sqR.topRight, Offset(sqR.center.dx, sqR.top - petal));
        drawPetal(sqR.bottomLeft, sqR.bottomRight, Offset(sqR.center.dx, sqR.bottom + petal));
        drawPetal(sqR.topLeft, sqR.bottomLeft, Offset(sqR.left - petal, sqR.center.dy));
        drawPetal(sqR.topRight, sqR.bottomRight, Offset(sqR.right + petal, sqR.center.dy));
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _SolidSurfaceAndNetPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}