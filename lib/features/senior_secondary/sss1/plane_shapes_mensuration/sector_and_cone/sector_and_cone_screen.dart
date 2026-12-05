import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'sector_and_cone_logic.dart';
import 'sector_and_cone_models.dart';

class SectorAndConeScreen extends StatefulWidget {
  const SectorAndConeScreen({super.key});

  @override
  State<SectorAndConeScreen> createState() => _SectorAndConeScreenState();
}

class _SectorAndConeScreenState extends State<SectorAndConeScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _coneMode = 0; // 0..4
  int _variant = 0; // Mode-specific variant
  bool _useDiameter = false;
  bool _csaIsMultipleOfPi = true; // Mode 3 toggle: kπ vs plain number
  int _piMode = 0; // 0 = 22/7, 1 = 3.142, 2 = Exact π
  String _unit = 'cm';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();

  String _pendingTypoNote = '';
  SectorConeResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;
  double _foldingSliderDeg = 216.0;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _p1Ctrl.dispose();
    _p2Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _pendingTypoNote = '';
  }

  void _applyPreset(SectorConePreset p) {
    setState(() {
      _coneMode = p.coneMode;
      _variant = p.variant;
      _useDiameter = p.useDiameter;
      _csaIsMultipleOfPi = p.csaIsMultipleOfPi;
      _piMode = p.piMode;
      _unit = p.unit;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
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
            'Please enter a sector-to-cone or cone surface area question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Plane Shapes: Mensuration — Relationship Between the Sector of a Circle and the Surface Area of a Cone.
      Choose coneMode:
      - coneMode 0 (Folding Proof Lab): p1 = sector radius l, p2 = sector angle θ°.
      - coneMode 1 (Fold Sector Into Cone Solver):
        * variant 0 (Given Sector Radius l & Sector Angle θ): p1 = sector radius l, p2 = sector angle θ°.
        * variant 1 (Given Cone Base Radius r & Sector Angle θ -> find sector radius l): p1 = cone base radius r, p2 = sector angle θ°.
      - coneMode 2 (Cone Dimensions & Surface Area Calculator):
        * variant 0 (Given Base Radius/Diameter & Height h): p1 = r or d, p2 = height h; useDiameter = true if diameter.
        * variant 1 (Given Base Radius/Diameter & Slant Height l): p1 = r or d, p2 = slant height l; useDiameter = true if diameter.
      - coneMode 3 (Reverse Curved Surface Area Solver):
        * variant 0 (Find r given CSA & Slant Height l): p1 = CSA value (if "50π", p1="50" and csaIsMultipleOfPi=true), p2 = slant height l.
        * variant 1 (Find l given CSA & Base Radius r): p1 = CSA value, p2 = base radius r.
      - coneMode 4 (Conical Light Beam & Divergent Angle): p1 = circular light patch radius (or diameter if useDiameter=true), p2 = perpendicular distance from source to wall.
      - piMode: 0 for 22/7, 1 for 3.142, 2 for exact pi. unit: "cm", "m", or "mm".

      Return ONLY valid JSON:
      {"coneMode": 1, "variant": 0, "useDiameter": false, "csaIsMultipleOfPi": false, "piMode": 0, "unit": "cm", "p1": "7.2", "p2": "300"}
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
        _coneMode = ((jsonMap['coneMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 1);
        _useDiameter = (jsonMap['useDiameter'] as bool?) ?? false;
        _csaIsMultipleOfPi = (jsonMap['csaIsMultipleOfPi'] as bool?) ?? false;
        _piMode = ((jsonMap['piMode'] as num?)?.toInt() ?? 0).clamp(0, 2);
        final String u = (jsonMap['unit'] ?? 'cm').toString();
        _unit = SectorAndConeLogic.units.contains(u) ? u : 'cm';
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _pendingTypoNote = '';
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Builder.',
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
    final res = SectorAndConeLogic.solve(
      coneMode: _coneMode,
      variant: _variant,
      useDiameter: _useDiameter,
      csaIsMultipleOfPi: _csaIsMultipleOfPi,
      piMode: _piMode,
      unit: _unit,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      typoNote: _pendingTypoNote,
    );
    setState(() {
      _result = res;
      _showAllSteps = true;
      _playbackStep = res.valid ? res.canvasData.totalSteps : 1;
      if (res.valid) {
        _foldingSliderDeg = res.canvasData.sectorAngleDeg.clamp(30.0, 345.0);
      }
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

    switch (_coneMode) {
      case 0:
        return '\\frac{r}{l} = \\frac{${s(_p2Ctrl, fb: "216")}^\\circ}{360^\\circ}, \\quad \\text{CSA} = \\pi r l \\quad (l = ${s(_p1Ctrl, fb: "10")}\\text{ $_unit})';
      case 1:
        return _variant == 0
            ? 'r = \\frac{${s(_p2Ctrl)}^\\circ}{360^\\circ} \\times ${s(_p1Ctrl)}, \\quad h = \\sqrt{l^2 - r^2}, \\quad \\beta = 2\\sin^{-1}\\left(\\frac{r}{l}\\right)'
            : 'l = \\frac{360^\\circ \\times ${s(_p1Ctrl)}}{${s(_p2Ctrl)}^\\circ}, \\quad h = \\sqrt{l^2 - r^2}';
      case 2:
        final String rTex =
        _useDiameter ? 'r = \\frac{${s(_p1Ctrl)}}{2}' : 'r = ${s(_p1Ctrl)}';
        return _variant == 0
            ? 'l = \\sqrt{r^2 + (${s(_p2Ctrl)})^2}, \\quad \\text{CSA} = \\pi r l \\quad ($rTex)'
            : 'h = \\sqrt{(${s(_p2Ctrl)})^2 - r^2}, \\quad \\text{CSA} = \\pi r l \\quad ($rTex)';
      case 3:
        final String csaTex =
        _csaIsMultipleOfPi ? '${s(_p1Ctrl)}\\pi' : s(_p1Ctrl);
        return _variant == 0
            ? '\\pi r (${s(_p2Ctrl)}) = $csaTex \\implies r = ?'
            : '\\pi (${s(_p2Ctrl)}) l = $csaTex \\implies l = ?';
      default:
        final String rTex =
        _useDiameter ? 'r = \\frac{${s(_p1Ctrl)}}{2}' : 'r = ${s(_p1Ctrl)}';
        return 'l = \\sqrt{(${s(_p2Ctrl)})^2 + r^2}, \\quad \\beta = 2\\tan^{-1}\\left(\\frac{r}{${s(_p2Ctrl)}}\\right) \\quad ($rTex)';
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
    const presets = SectorAndConeLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Sector-to-Cone Examples (1-Tap):",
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
                    p.coneMode == 0
                        ? Icons.view_in_ar_rounded
                        : (p.coneMode == 4
                        ? Icons.highlight_rounded
                        : Icons.change_history_rounded),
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
      (id: 0, title: 'Folding Proof', sub: 'Live 2D Sector\n→ 3D Cone Lab'),
      (id: 1, title: 'Fold Sector', sub: 'Find r, l, h, β\n& CSA of Cone'),
      (id: 2, title: 'Cone SA & Dim', sub: 'CSA = πrl &\nTSA = πr(l+r)'),
      (id: 3, title: 'Reverse CSA', sub: 'Find r or l\nFrom CSA (kπ)'),
      (id: 4, title: 'Light Beam', sub: 'Slant Ray l &\nDivergent β'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Sector & Cone Solver Mode:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _coneMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _coneMode = m.id;
                      _variant = 0;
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

    final bool needsPi = _coneMode != 4;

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
            label: 'Live Sector-to-Cone Formula Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Sector Radius = Slant Height l • Curved Arc = Base Rim 2πr • Vertical Angle β = 2 sin⁻¹(r/l).',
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
              for (final u in SectorAndConeLogic.units)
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
                  if (_coneMode != 3) (id: 2, l: 'Exact π'),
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

          if (_coneMode == 0)
            Row(
              children: [
                Expanded(
                  child: slot(_p1Ctrl, 'Sector Radius l ($_unit)', '10'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p2Ctrl, 'Sector Angle θ (°)', '216'),
                ),
              ],
            )
          else if (_coneMode == 1) ...[
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Given Sector Radius l & θ → Find r, h, β'),
                (id: 1, l: 'Given Cone Radius r & θ → Find l, h, β'),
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
                  child: slot(
                    _p1Ctrl,
                    _variant == 0
                        ? 'Sector Radius l ($_unit)'
                        : 'Cone Base Radius r ($_unit)',
                    _variant == 0 ? 'e.g. 7.2' : 'e.g. 7',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p2Ctrl, 'Sector Angle θ (°)', 'e.g. 300'),
                ),
              ],
            ),
          ] else if (_coneMode == 2) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Given Height h',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _variant == 0 ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _variant == 0,
                  selectedColor: Colors.teal.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _variant = 0),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Given Slant Height l',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _variant == 1 ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _variant == 1,
                  selectedColor: Colors.teal.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _variant = 1),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    _useDiameter ? 'Diameter d Given' : 'Radius r Given',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _useDiameter ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _useDiameter,
                  selectedColor: Colors.deepPurple,
                  showCheckmark: false,
                  onSelected: (_) =>
                      setState(() => _useDiameter = !_useDiameter),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    _useDiameter
                        ? 'Base Diameter d ($_unit)'
                        : 'Base Radius r ($_unit)',
                    _useDiameter ? 'e.g. 24' : 'e.g. 5',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _variant == 0
                        ? 'Perp. Height h ($_unit)'
                        : 'Slant Height l ($_unit)',
                    _variant == 0 ? 'e.g. 8' : 'e.g. 13',
                  ),
                ),
              ],
            ),
          ] else if (_coneMode == 3) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Find Radius r (Given l)',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _variant == 0 ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _variant == 0,
                  selectedColor: Colors.teal.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _variant = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Find Slant l (Given r)',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _variant == 1 ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _variant == 1,
                  selectedColor: Colors.teal.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _variant = 1;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    _csaIsMultipleOfPi
                        ? 'CSA = kπ (e.g. 50π)'
                        : 'CSA = Plain Number',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _csaIsMultipleOfPi
                          ? Colors.white
                          : Colors.deepPurple,
                    ),
                  ),
                  selected: _csaIsMultipleOfPi,
                  selectedColor: Colors.deepOrange.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(
                          () => _csaIsMultipleOfPi = !_csaIsMultipleOfPi),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    _csaIsMultipleOfPi
                        ? 'CSA Coeff k (in kπ $_unit²)'
                        : 'Curved SA ($_unit²)',
                    _csaIsMultipleOfPi ? 'e.g. 50' : 'e.g. 132',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _variant == 0
                        ? 'Slant Height l ($_unit)'
                        : 'Base Radius r ($_unit)',
                    'e.g. 8',
                  ),
                ),
              ],
            ),
          ] else ...[
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Patch Radius r Given',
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
                    'Patch Diameter d Given',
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
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    _useDiameter
                        ? 'Wall Patch Diameter d ($_unit)'
                        : 'Wall Patch Radius r ($_unit)',
                    'e.g. 12',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p2Ctrl, 'Distance to Wall h ($_unit)', 'e.g. 60'),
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
                  "📐 Sector & Cone Builder",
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
                    "Snap a photo or type any WAEC/SS1 sector-to-cone folding, cone surface area (CSA/TSA), or conical light beam question!",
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
              labelText: "Sector-to-Cone / Cone Surface Area Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. A sector of a circle of radius 7.2 cm subtends an angle of 300° at the centre. It is used to form a cone. Calculate its base radius and vertical angle.",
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
                "Extract & Launch Sector-to-Cone Solver",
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
            icon: const Icon(Icons.change_history_rounded, color: Colors.white),
            label: Text(
              _coneMode == 0
                  ? "Launch Interactive Folding Proof Lab"
                  : "Solve Sector & Cone Step-by-Step",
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

  /// Live Sector-Angle Folding Slider shown in Mode 0 (Folding Proof Studio).
  Widget _buildFoldingSliderBar(SectorConeCanvasData cd) {
    final double l = cd.sectorRadiusL;
    final double liveR = (_foldingSliderDeg / 360.0) * l;
    final double liveH = math.sqrt(math.max(0.0, l * l - liveR * liveR));
    final double liveBeta =
        2.0 * (math.asin((liveR / l).clamp(0.0, 1.0)) * 180.0 / math.pi);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.teal.shade300, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.view_in_ar_rounded,
                  color: Colors.teal.shade800, size: 19),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Sector θ = ${_foldingSliderDeg.round()}°   •   Cone r = ${SectorAndConeLogic.fmt(liveR)} ${cd.unit}   •   h = ${SectorAndConeLogic.fmt(liveH)} ${cd.unit}   •   Apex β = ${SectorAndConeLogic.fmt(liveBeta, maxDec: 1)}°',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.2,
                    color: Colors.teal.shade900,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: _foldingSliderDeg,
            min: 30.0,
            max: 345.0,
            divisions: 63,
            activeColor: Colors.teal.shade700,
            inactiveColor: Colors.teal.shade100,
            onChanged: (v) => setState(() => _foldingSliderDeg = v),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControlBar(SectorConeResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final SectorConeStep activeInfo =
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
                        ? '**Complete 2D Sector & 3D Cone Diagram Shown!** Tap **Step 1** or any step card below to highlight each corresponding edge.'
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
      SectorConeCanvasData cd,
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
                  painter: _SectorToConePainter(
                    data: cd,
                    highlightStep: highlightStep,
                    liveSectorAngleDeg:
                    cd.visualKind == SectorConeVisualKind.foldingProof
                        ? _foldingSliderDeg
                        : cd.sectorAngleDeg,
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

    final SectorConeCanvasData cd = _result!.canvasData;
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
                "1. Split-Canvas 2D Sector ↔ 3D Cone Board:",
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
        if (cd.visualKind == SectorConeVisualKind.foldingProof) ...[
          _buildFoldingSliderBar(cd),
          const SizedBox(height: 10),
        ] else ...[
          _buildPlaybackControlBar(_result!),
          const SizedBox(height: 10),
        ],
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
          "2. Verified Cone Dimensions, Surface Areas & Angles:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight on Diagram!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((SectorConeStep st) {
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
          'Sector & Surface Area of a Cone',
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

/// Split-Canvas 2D Sector ↔ 3D Right Circular Cone CustomPainter.
/// Draws the flat 2D circular sector on the left (matching Fig. 17.25a) and
/// the folded 3D right circular cone on the right (matching Fig. 17.25b),
/// colour-matching the red curved arc XY to the red circular base rim 2πr!
class _SectorToConePainter extends CustomPainter {
  final SectorConeCanvasData data;
  final int highlightStep;
  final double liveSectorAngleDeg;

  const _SectorToConePainter({
    required this.data,
    required this.highlightStep,
    required this.liveSectorAngleDeg,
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
        height: tp.height + 5,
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

    final bool arcHot =
        highlightStep != -1 && data.arcRimHighlightSteps.contains(highlightStep);
    final bool slantHot =
        highlightStep != -1 && data.slantHighlightSteps.contains(highlightStep);
    final bool heightHot = highlightStep != -1 &&
        data.heightHighlightSteps.contains(highlightStep);
    final bool angleHot =
        highlightStep != -1 && data.angleHighlightSteps.contains(highlightStep);

    // -------------------------------------------------------------------------
    // SPECIAL CONICAL LIGHT BEAM SCENE (MODE 4)
    // -------------------------------------------------------------------------
    if (data.visualKind == SectorConeVisualKind.lightBeamCone) {
      final Offset sourceS = Offset(size.width * 0.22, size.height * 0.50);
      final double wallX = size.width * 0.78;
      final double aspect = (data.baseRadiusR / math.max(data.heightH, 0.1))
          .clamp(0.18, 0.65);
      final double patchHalfH =
      math.min(size.height * 0.36, (wallX - sourceS.dx) * aspect);
      final double patchRx = math.max(18.0, patchHalfH * 0.32);

      final Offset topWall = Offset(wallX, sourceS.dy - patchHalfH);
      final Offset botWall = Offset(wallX, sourceS.dy + patchHalfH);
      final Offset wallCenter = Offset(wallX, sourceS.dy);

      // Warm golden light beam cone fill
      final Path beamPath = Path()
        ..moveTo(sourceS.dx, sourceS.dy)
        ..lineTo(topWall.dx, topWall.dy)
        ..lineTo(botWall.dx, botWall.dy)
        ..close();
      canvas.drawPath(
        beamPath,
        Paint()
          ..color = Colors.amber.withAlpha(56)
          ..style = PaintingStyle.fill,
      );

      // Circular light patch on wall (ellipse)
      final Rect wallOval = Rect.fromCenter(
        center: wallCenter,
        width: patchRx * 2,
        height: patchHalfH * 2,
      );
      canvas.drawOval(
        wallOval,
        Paint()
          ..color = Colors.amber.withAlpha(90)
          ..style = PaintingStyle.fill,
      );
      canvas.drawOval(
        wallOval,
        Paint()
          ..color = Colors.deepOrange.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );

      // Slant light rays from S
      final Paint rayP = Paint()
        ..color = slantHot ? Colors.deepOrange : Colors.deepPurple.shade800
        ..strokeWidth = slantHot ? 3.8 : 2.5;
      canvas.drawLine(sourceS, topWall, rayP);
      canvas.drawLine(sourceS, botWall, rayP);

      // Perpendicular distance h & patch radius r
      _drawDashed(
        canvas,
        sourceS,
        wallCenter,
        Paint()
          ..color = Colors.teal.shade700
          ..strokeWidth = 2.0,
      );
      _drawDashed(
        canvas,
        wallCenter,
        topWall,
        Paint()
          ..color = Colors.indigo.shade700
          ..strokeWidth = 2.0,
      );

      // Divergent angle arc β at S
      final double halfRad = math.atan2(patchHalfH, wallX - sourceS.dx);
      canvas.drawArc(
        Rect.fromCircle(center: sourceS, radius: 46),
        -halfRad,
        2 * halfRad,
        false,
        Paint()
          ..color = angleHot ? Colors.deepOrange : Colors.green.shade800
          ..style = PaintingStyle.stroke
          ..strokeWidth = angleHot ? 3.2 : 2.2,
      );

      canvas.drawCircle(sourceS, 5.5, Paint()..color = Colors.deepOrange);
      _drawText(canvas, 'Light Source S', Offset(sourceS.dx, sourceS.dy + 20),
          fontSize: 11.0, color: Colors.deepPurple.shade900);
      _drawText(
        canvas,
        'β = ${SectorAndConeLogic.fmt(data.verticalAngleDeg, maxDec: 1)}°',
        Offset(sourceS.dx + 74, sourceS.dy - 14),
        fontSize: 10.6,
        color: Colors.green.shade900,
        pillBg: true,
      );
      _drawText(
        canvas,
        'Slant l = ${SectorAndConeLogic.fmt(data.sectorRadiusL)} ${data.unit}',
        Offset((sourceS.dx + topWall.dx) / 2 - 12,
            (sourceS.dy + topWall.dy) / 2 - 14),
        fontSize: 10.6,
        color: Colors.deepPurple.shade900,
        pillBg: true,
      );
      _drawText(
        canvas,
        'Dist h = ${SectorAndConeLogic.fmt(data.heightH)} ${data.unit}',
        Offset((sourceS.dx + wallCenter.dx) / 2, sourceS.dy + 16),
        fontSize: 10.4,
        color: Colors.teal.shade900,
        pillBg: true,
      );
      _drawText(
        canvas,
        'r = ${SectorAndConeLogic.fmt(data.baseRadiusR)} ${data.unit}',
        Offset(wallCenter.dx + 34, (wallCenter.dy + topWall.dy) / 2),
        fontSize: 10.4,
        color: Colors.indigo.shade900,
        pillBg: true,
      );
      return;
    }

    // -------------------------------------------------------------------------
    // SPLIT-CANVAS: LEFT = 2D FLAT SECTOR OXY, RIGHT = 3D FOLDED CONE
    // -------------------------------------------------------------------------
    final double midDividerX = size.width * 0.48;
    canvas.drawLine(
      Offset(midDividerX, 16),
      Offset(midDividerX, size.height - 16),
      Paint()
        ..color = Colors.deepPurple.shade100
        ..strokeWidth = 1.4,
    );

    // 1. LEFT PANEL: 2D Circular Sector OXY
    final Offset secCenter = Offset(midDividerX * 0.50, size.height * 0.54);
    final double secR = math.min(midDividerX * 0.36, size.height * 0.35);
    final Rect secOval = Rect.fromCircle(center: secCenter, radius: secR);

    final double thetaRad = liveSectorAngleDeg * math.pi / 180.0;
    // Center the sector symmetrically upward so wide angles (e.g. 270°–320°) look balanced!
    final double startMathRad = math.pi / 2.0 - thetaRad / 2.0;

    final Offset ptX = Offset(
      secCenter.dx + secR * math.cos(startMathRad),
      secCenter.dy - secR * math.sin(startMathRad),
    );
    final Offset ptY = Offset(
      secCenter.dx + secR * math.cos(startMathRad + thetaRad),
      secCenter.dy - secR * math.sin(startMathRad + thetaRad),
    );

    // Sector interior fill
    canvas.drawArc(
      secOval,
      -startMathRad,
      -thetaRad,
      true,
      Paint()
        ..color = Colors.deepPurple.withAlpha(28)
        ..style = PaintingStyle.fill,
    );

    // Straight edges OX and OY (Slant height l)
    final Color slantCol =
    slantHot ? Colors.deepOrange : Colors.deepPurple.shade800;
    final Paint slantP = Paint()
      ..color = slantCol
      ..strokeWidth = slantHot ? 3.8 : 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(secCenter, ptX, slantP);
    canvas.drawLine(secCenter, ptY, slantP);

    // Curved Arc XY (Red — curls into cone base rim!)
    final Color arcCol = arcHot ? Colors.deepOrange : Colors.red.shade700;
    canvas.drawArc(
      secOval,
      -startMathRad,
      -thetaRad,
      false,
      Paint()
        ..color = arcCol
        ..style = PaintingStyle.stroke
        ..strokeWidth = arcHot ? 4.8 : 3.8
        ..strokeCap = StrokeCap.round,
    );

    // Sector central angle θ arc at O
    canvas.drawArc(
      Rect.fromCircle(center: secCenter, radius: secR * 0.25),
      -startMathRad,
      -thetaRad,
      false,
      Paint()
        ..color = Colors.green.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    canvas.drawCircle(secCenter, 3.8, Paint()..color = Colors.deepPurple.shade900);
    _drawText(canvas, 'O', Offset(secCenter.dx, secCenter.dy + 14),
        fontSize: 11.0, color: Colors.deepPurple.shade900);
    _drawText(canvas, 'X', Offset(ptX.dx + 12, ptX.dy),
        fontSize: 11.0, color: Colors.deepPurple.shade900);
    _drawText(canvas, 'Y', Offset(ptY.dx - 12, ptY.dy),
        fontSize: 11.0, color: Colors.deepPurple.shade900);

    _drawText(
      canvas,
      '2D Net Sector (θ = ${SectorAndConeLogic.fmt(liveSectorAngleDeg, maxDec: 1)}°)',
      Offset(secCenter.dx, 14),
      fontSize: 11.0,
      color: Colors.deepPurple.shade800,
    );
    _drawText(
      canvas,
      'l = ${SectorAndConeLogic.fmt(data.sectorRadiusL)} ${data.unit}',
      Offset((secCenter.dx + ptX.dx) / 2 + 24, (secCenter.dy + ptX.dy) / 2),
      fontSize: 10.2,
      color: slantCol,
      pillBg: true,
    );

    // Folding Bridge Arrow between Left & Right Panels
    _drawText(
      canvas,
      'Folds →',
      Offset(midDividerX, size.height * 0.48),
      fontSize: 10.6,
      color: Colors.teal.shade800,
      pillBg: true,
    );

    // 2. RIGHT PANEL: Folded 3D Right Circular Cone
    final double rightLeft = midDividerX + 20;
    final double rightW = size.width - rightLeft - 20;
    final double coneCenterX = rightLeft + rightW * 0.50;

    final double liveR = (liveSectorAngleDeg / 360.0) * data.sectorRadiusL;
    final double liveL = data.sectorRadiusL;
    final double ratioRL = (liveR / math.max(liveL, 0.01)).clamp(0.15, 0.96);

    final double coneSpanH = size.height * 0.64;
    final double maxBaseHalfW = rightW * 0.38;
    final double baseHalfW =
    math.min(maxBaseHalfW, coneSpanH * ratioRL * 0.85);
    final double coneH = math.max(
      46.0,
      coneSpanH * math.sqrt(math.max(0.08, 1.0 - ratioRL * ratioRL)),
    );

    final Offset apex = Offset(coneCenterX, size.height * 0.18);
    final Offset baseCenter = Offset(coneCenterX, apex.dy + coneH);
    final Offset baseLeft = Offset(coneCenterX - baseHalfW, baseCenter.dy);
    final Offset baseRight = Offset(coneCenterX + baseHalfW, baseCenter.dy);
    final double ellipseRy = math.max(12.0, baseHalfW * 0.28);

    // Cone Lateral Surface Shading
    final Path coneBody = Path()
      ..moveTo(apex.dx, apex.dy)
      ..lineTo(baseRight.dx, baseRight.dy)
      ..arcTo(
        Rect.fromCenter(
          center: baseCenter,
          width: baseHalfW * 2,
          height: ellipseRy * 2,
        ),
        0,
        math.pi,
        false,
      )
      ..lineTo(apex.dx, apex.dy)
      ..close();
    canvas.drawPath(
      coneBody,
      Paint()
        ..color = Colors.teal.withAlpha(32)
        ..style = PaintingStyle.fill,
    );

    // Base Ellipse (Back dashed half + Front solid Red half matching curved arc XY!)
    final Rect baseOval = Rect.fromCenter(
      center: baseCenter,
      width: baseHalfW * 2,
      height: ellipseRy * 2,
    );
    canvas.drawArc(
      baseOval,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = arcCol.withAlpha(130)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawArc(
      baseOval,
      0,
      math.pi,
      false,
      Paint()
        ..color = arcCol
        ..style = PaintingStyle.stroke
        ..strokeWidth = arcHot ? 4.4 : 3.4,
    );

    // Slant Edges of Cone (l)
    canvas.drawLine(apex, baseLeft, slantP);
    canvas.drawLine(apex, baseRight, slantP);

    // Perpendicular Height h & Base Radius r (Dashed Right Triangle inside Cone)
    if (data.isValidCone) {
      final Color hCol = heightHot ? Colors.deepOrange : Colors.teal.shade700;
      _drawDashed(
        canvas,
        apex,
        baseCenter,
        Paint()
          ..color = hCol
          ..strokeWidth = heightHot ? 3.2 : 2.0,
      );
      _drawDashed(
        canvas,
        baseCenter,
        baseRight,
        Paint()
          ..color = Colors.indigo.shade700
          ..strokeWidth = 2.0,
      );

      // 90° right-angle marker at base center
      final Paint rp = Paint()
        ..color = hCol
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(baseCenter.dx, baseCenter.dy - 9),
        Offset(baseCenter.dx + 9, baseCenter.dy - 9),
        rp,
      );
      canvas.drawLine(
        Offset(baseCenter.dx + 9, baseCenter.dy - 9),
        Offset(baseCenter.dx + 9, baseCenter.dy),
        rp,
      );

      // Vertical (Apex) Angle β at Apex
      final double apexHalfRad = math.atan2(baseHalfW, coneH);
      canvas.drawArc(
        Rect.fromCircle(center: apex, radius: 28),
        math.pi / 2.0 - apexHalfRad,
        2 * apexHalfRad,
        false,
        Paint()
          ..color = angleHot ? Colors.deepOrange : Colors.green.shade800
          ..style = PaintingStyle.stroke
          ..strokeWidth = angleHot ? 3.0 : 2.0,
      );

      final double liveBeta =
          2.0 * (math.asin(ratioRL.clamp(0.0, 1.0)) * 180.0 / math.pi);
      _drawText(
        canvas,
        'β = ${SectorAndConeLogic.fmt(liveBeta, maxDec: 1)}°',
        Offset(apex.dx, apex.dy + 40),
        fontSize: 10.0,
        color: angleHot ? Colors.deepOrange.shade900 : Colors.green.shade900,
        pillBg: true,
      );
      _drawText(
        canvas,
        'h = ${SectorAndConeLogic.fmt(math.sqrt(math.max(0.0, liveL * liveL - liveR * liveR)))}',
        Offset(baseCenter.dx - 24, (apex.dy + baseCenter.dy) / 2 + 8),
        fontSize: 10.0,
        color: hCol,
        pillBg: true,
      );
    }

    _drawText(
      canvas,
      '3D Right Circular Cone',
      Offset(coneCenterX, 14),
      fontSize: 11.0,
      color: Colors.deepPurple.shade800,
    );
    _drawText(
      canvas,
      'l = ${SectorAndConeLogic.fmt(liveL)}',
      Offset((apex.dx + baseRight.dx) / 2 + 22, (apex.dy + baseRight.dy) / 2),
      fontSize: 10.2,
      color: slantCol,
      pillBg: true,
    );
    _drawText(
      canvas,
      'r = ${SectorAndConeLogic.fmt(liveR)} ${data.unit}',
      Offset(baseCenter.dx + baseHalfW * 0.52, baseCenter.dy + 16),
      fontSize: 10.2,
      color: Colors.indigo.shade900,
      pillBg: true,
    );
  }

  @override
  bool shouldRepaint(covariant _SectorToConePainter oldDelegate) =>
      oldDelegate.data != data ||
          oldDelegate.highlightStep != highlightStep ||
          oldDelegate.liveSectorAngleDeg != liveSectorAngleDeg;
}