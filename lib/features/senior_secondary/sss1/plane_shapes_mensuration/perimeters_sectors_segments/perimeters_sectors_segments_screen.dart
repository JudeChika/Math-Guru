import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'perimeters_sectors_segments_logic.dart';
import 'perimeters_sectors_segments_models.dart';

class PerimetersSectorsSegmentsScreen extends StatefulWidget {
  const PerimetersSectorsSegmentsScreen({super.key});

  @override
  State<PerimetersSectorsSegmentsScreen> createState() =>
      _PerimetersSectorsSegmentsScreenState();
}

class _PerimetersSectorsSegmentsScreenState
    extends State<PerimetersSectorsSegmentsScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _perimMode = 0; // 0..4
  int _variant = 0; // Mode-specific variant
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

  SectorSegmentPerimResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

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
  }

  void _applyPreset(SectorSegmentPerimPreset p) {
    setState(() {
      _perimMode = p.perimMode;
      _variant = p.variant;
      _useDiameter = p.useDiameter;
      _piMode = p.piMode;
      _unit = p.unit;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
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
            'Please enter a sector/segment perimeter or chord question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Plane Shapes: Mensuration — Perimeters of Sectors and Segments.
      Choose perimMode:
      - perimMode 0 (Perimeter of a Sector): variant 0=Minor, 1=Major; p1=radius or diameter, p2=angle°; useDiameter=true if diameter.
      - perimMode 1 (Reverse Sector Perimeter):
        * variant 0 (Find r given P & θ): p1=perimeter P, p2=angle θ°.
        * variant 1 (Find θ given P & r): p1=perimeter P, p2=radius r.
      - perimMode 2 (Chord Length & Distance-From-Centre):
        * variant 0 (Forward from r & α): p1=radius r, p2=angle α°.
        * variant 1 (Reverse from r & chord c): p1=radius r, p2=chord c.
        * variant 2 (Reverse from r & centre distance d): p1=radius r, p2=distance d.
      - perimMode 3 (Perimeter of a Segment): variant 0=Minor, 1=Major; p1=radius or diameter, p2=angle α°; useDiameter=true if diameter.
      - perimMode 4 (Sector vs Segment Comparator): p1=radius r, p2=angle α°.
      - piMode: 0 for 22/7, 1 for 3.142, 2 for exact pi. unit: "cm", "m", or "mm".

      Return ONLY valid JSON:
      {"perimMode": 1, "variant": 0, "useDiameter": false, "piMode": 0, "unit": "cm", "p1": "105", "p2": "70"}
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
        _perimMode =
            ((jsonMap['perimMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _useDiameter = (jsonMap['useDiameter'] as bool?) ?? false;
        _piMode = ((jsonMap['piMode'] as num?)?.toInt() ?? 0).clamp(0, 2);
        final String u = (jsonMap['unit'] ?? 'cm').toString();
        _unit = PerimetersSectorsSegmentsLogic.units.contains(u) ? u : 'cm';
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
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
    final res = PerimetersSectorsSegmentsLogic.solve(
      perimMode: _perimMode,
      variant: _variant,
      useDiameter: _useDiameter,
      piMode: _piMode,
      unit: _unit,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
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

    switch (_perimMode) {
      case 0:
        final String rTex =
        _useDiameter ? 'r = \\frac{${s(_p1Ctrl)}}{2}' : 'r = ${s(_p1Ctrl)}';
        return 'P_{\\text{sector}} = 2r + \\frac{${s(_p2Ctrl)}^\\circ}{360^\\circ}(2\\pi r) \\quad ($rTex)';
      case 1:
        return _variant == 0
            ? 'P = 2r + \\frac{${s(_p2Ctrl)}^\\circ}{360^\\circ}(2\\pi r) = ${s(_p1Ctrl)} \\implies r = ?'
            : 'P = 2(${s(_p2Ctrl)}) + l = ${s(_p1Ctrl)} \\implies \\theta = ?';
      case 2:
        if (_variant == 0) {
          return 'PQ = 2(${s(_p1Ctrl)})\\sin\\left(\\frac{${s(_p2Ctrl)}^\\circ}{2}\\right), \\quad OR = ${s(_p1Ctrl)}\\cos\\left(\\frac{${s(_p2Ctrl)}^\\circ}{2}\\right)';
        }
        if (_variant == 1) {
          return '\\sin\\left(\\frac{\\alpha}{2}\\right) = \\frac{${s(_p2Ctrl)}}{2(${s(_p1Ctrl)})} \\implies \\alpha = ?';
        }
        return '\\cos\\left(\\frac{\\alpha}{2}\\right) = \\frac{${s(_p2Ctrl)}}{${s(_p1Ctrl)}} \\implies \\alpha = ?';
      case 3:
        final String rTex =
        _useDiameter ? 'r = \\frac{${s(_p1Ctrl)}}{2}' : 'r = ${s(_p1Ctrl)}';
        return 'P_{\\text{segment}} = \\frac{${s(_p2Ctrl)}^\\circ}{360^\\circ}(2\\pi r) + 2r\\sin\\left(\\frac{${s(_p2Ctrl)}^\\circ}{2}\\right) \\quad ($rTex)';
      default:
        return 'P_{\\text{sector}} = 2r + l \\quad \\text{vs.} \\quad P_{\\text{segment}} = PQ + l';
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
    const presets = PerimetersSectorsSegmentsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Sector / Segment Examples (1-Tap):",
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
                    p.perimMode == 2
                        ? Icons.straighten_rounded
                        : Icons.pie_chart_outline_rounded,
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
      (id: 0, title: 'Sector Perim', sub: '2r + l\nMinor & Major'),
      (id: 1, title: 'Reverse Sector', sub: 'Find r or θ\nFrom Perim P'),
      (id: 2, title: 'Chord Studio', sub: '2r sin(α/2) &\nCentre Dist OR'),
      (id: 3, title: 'Segment Perim', sub: 'Arc l + Chord\nMinor & Major'),
      (id: 4, title: 'Comparator', sub: 'Sector (2r+l)\nvs Seg (c+l)'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Sector & Segment Perimeter Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _perimMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _perimMode = m.id;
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

    final bool needsPi = _perimMode != 2;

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
            label: 'Live Sector / Segment Perimeter Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Sector = 2r + l (includes 2 radii) • Segment = Chord + l (NO radii!).',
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
              for (final u in PerimetersSectorsSegmentsLogic.units)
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
                  if (_perimMode == 0 || _perimMode == 3 || _perimMode == 4)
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

          if (_perimMode == 0 || _perimMode == 3) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    _perimMode == 0 ? 'Minor Sector' : 'Minor Segment',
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
                    _perimMode == 0 ? 'Major Sector' : 'Major Segment',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _variant == 1 ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _variant == 1,
                  selectedColor: Colors.deepOrange.shade700,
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
                    _useDiameter ? 'Diameter d ($_unit)' : 'Radius r ($_unit)',
                    _useDiameter ? 'e.g. 14' : 'e.g. 21',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p2Ctrl, 'Subtended Angle (°)', 'e.g. 90'),
                ),
              ],
            ),
          ] else if (_perimMode == 1) ...[
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Find Radius r (Given P & θ)'),
                (id: 1, l: 'Find Angle θ (Given P & r)'),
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
                  selectedColor: Colors.deepPurple,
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
                  child: slot(_p1Ctrl, 'Sector Perimeter P ($_unit)', 'e.g. 105'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _variant == 0 ? 'Central Angle θ (°)' : 'Radius r ($_unit)',
                    _variant == 0 ? 'e.g. 70' : 'e.g. 7',
                  ),
                ),
              ],
            ),
          ] else if (_perimMode == 2) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Find Chord PQ & Dist OR'),
                (id: 1, l: 'Find Angle α (Given Chord)'),
                (id: 2, l: 'Find Angle α (Given Dist OR)'),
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
                  child: slot(_p1Ctrl, 'Circle Radius r ($_unit)', 'e.g. 14'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _variant == 0
                        ? 'Central Angle α (°)'
                        : (_variant == 1
                        ? 'Chord Length PQ ($_unit)'
                        : 'Centre Dist OR ($_unit)'),
                    _variant == 0
                        ? 'e.g. 120'
                        : (_variant == 1 ? 'e.g. 14.8' : 'e.g. 3'),
                  ),
                ),
              ],
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: slot(_p1Ctrl, 'Circle Radius r ($_unit)', 'e.g. 5'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p2Ctrl, 'Central Angle α (°)', 'e.g. 70'),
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
                  "📐 Sector & Segment Builder",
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
                    "Snap a photo or type any WAEC/SS1 perimeter of sector, perimeter of segment, or chord length question!",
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
              labelText: "Sector / Segment Perimeter or Chord Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. A chord PQ of a circle of radius 10.4 cm is 14.8 cm long. Calculate the angle subtended by the chord at the centre.",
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
                "Extract & Launch Perimeter Solver",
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
            icon: const Icon(
              Icons.pie_chart_outline_rounded,
              color: Colors.white,
            ),
            label: const Text(
              "Solve Perimeter & Chord Step-by-Step",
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

  Widget _buildPlaybackControlBar(SectorSegmentPerimResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final SectorSegmentPerimStep activeInfo =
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
                        ? '**Complete Sector & Segment Boundary Shown!** Tap **Step 1** or any step card below to spotlight each edge.'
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
      SectorSegmentPerimCanvasData cd,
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
                  painter: _SectorSegmentPerimeterPainter(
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

    final SectorSegmentPerimCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 640.0);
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
                "1. Interactive Sector & Segment Boundary Board:",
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
          "2. Verified Perimeter, Chord & Angle Answers:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight on Circle!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((SectorSegmentPerimStep st) {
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
          'Perimeters of Sectors & Segments',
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

/// True-Scale 1:1 Uniform Circle Sector & Segment Boundary CustomPainter.
class _SectorSegmentPerimeterPainter extends CustomPainter {
  final SectorSegmentPerimCanvasData data;
  final int highlightStep;

  const _SectorSegmentPerimeterPainter({
    required this.data,
    required this.highlightStep,
  });

  void _drawDashed(Canvas canvas, Offset a, Offset b, Paint p) {
    final double d = (b - a).distance;
    if (d <= 0) return;
    final Offset dir = (b - a) / d;
    for (double t = 0; t < d; t += 8) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + 4.5, d), p);
    }
  }

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.0,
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
        width: tp.width + 10,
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
    if (size.width < 120 || size.height < 120) return;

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

    // 2. Strict 1:1 Uniform Circle Centred at O
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double rPx = math.min(size.width, size.height) * 0.34;
    final Rect oval = Rect.fromCircle(center: center, radius: rPx);

    final double sweepRad = data.centralAngleDeg * math.pi / 180.0;
    final Offset ptP = Offset(center.dx + rPx, center.dy);
    final Offset ptQ = Offset(
      center.dx + rPx * math.cos(sweepRad),
      center.dy - rPx * math.sin(sweepRad),
    );

    final bool radiiHot =
        highlightStep != -1 && data.radiiHighlightSteps.contains(highlightStep);
    final bool arcHot =
        highlightStep != -1 && data.arcHighlightSteps.contains(highlightStep);
    final bool chordHot =
        highlightStep != -1 && data.chordHighlightSteps.contains(highlightStep);
    final bool bisectorHot = highlightStep != -1 &&
        data.bisectorHighlightSteps.contains(highlightStep);

    // 3. Base Circle Outline
    canvas.drawCircle(
      center,
      rPx,
      Paint()
        ..color = Colors.indigo.shade100
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // 4. Shaded Interior (Sector Wedge vs. Segment Crescent)
    if (data.visualKind == SectorSegmentVisualKind.sector ||
        data.visualKind == SectorSegmentVisualKind.comparator) {
      canvas.drawArc(
        oval,
        0,
        -sweepRad,
        true,
        Paint()
          ..color = Colors.deepPurple.withAlpha(24)
          ..style = PaintingStyle.fill,
      );
    }

    if (data.visualKind == SectorSegmentVisualKind.segment ||
        data.visualKind == SectorSegmentVisualKind.comparator) {
      // Fill the segment region bounded by arc PQ and chord PQ
      final Path segPath = Path()
        ..moveTo(ptP.dx, ptP.dy)
        ..arcTo(oval, 0, -sweepRad, false)
        ..lineTo(ptP.dx, ptP.dy)
        ..close();
      canvas.drawPath(
        segPath,
        Paint()
          ..color = Colors.teal.withAlpha(46)
          ..style = PaintingStyle.fill,
      );
    }

    // 5. Highlighted Curved Arc PQ (Thick Crimson Red / Deep Orange)
    canvas.drawArc(
      oval,
      0,
      -sweepRad,
      false,
      Paint()
        ..color = arcHot ? Colors.deepOrange : Colors.red.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = arcHot ? 5.2 : 4.2
        ..strokeCap = StrokeCap.round,
    );

    // 6. Straight Radii OP & OQ (Solid for Sector/Chord/Comparator; Dashed for Segment)
    final Color radCol =
    radiiHot ? Colors.deepOrange : Colors.deepPurple.shade800;
    final Paint radPaint = Paint()
      ..color = radCol
      ..strokeWidth = radiiHot ? 4.0 : 2.5
      ..strokeCap = StrokeCap.round;

    if (data.visualKind == SectorSegmentVisualKind.segment) {
      _drawDashed(
        canvas,
        center,
        ptP,
        Paint()
          ..color = Colors.deepPurple.shade300
          ..strokeWidth = 1.7,
      );
      _drawDashed(
        canvas,
        center,
        ptQ,
        Paint()
          ..color = Colors.deepPurple.shade300
          ..strokeWidth = 1.7,
      );
    } else {
      canvas.drawLine(center, ptP, radPaint);
      canvas.drawLine(center, ptQ, radPaint);
    }

    // 7. Straight Chord PQ (Drawn in Chord, Segment, and Comparator modes)
    if (data.visualKind != SectorSegmentVisualKind.sector) {
      final Color chordCol =
      chordHot ? Colors.deepOrange : Colors.teal.shade700;
      canvas.drawLine(
        ptP,
        ptQ,
        Paint()
          ..color = chordCol
          ..strokeWidth = chordHot ? 4.5 : 3.2
          ..strokeCap = StrokeCap.round,
      );
      _drawText(
        canvas,
        'Chord PQ = ${PerimetersSectorsSegmentsLogic.fmt(data.chordVal)} ${data.unit}',
        Offset((ptP.dx + ptQ.dx) / 2, (ptP.dy + ptQ.dy) / 2 + 12),
        fontSize: 10.4,
        color: chordHot ? Colors.deepOrange.shade900 : Colors.teal.shade900,
        pillBg: true,
      );
    }

    // 8. Perpendicular Bisector OR ⊥ PQ in Chord Studio Mode
    if (data.visualKind == SectorSegmentVisualKind.chord) {
      final Offset midR = Offset((ptP.dx + ptQ.dx) / 2, (ptP.dy + ptQ.dy) / 2);
      final Color biCol =
      bisectorHot ? Colors.deepOrange : Colors.indigo.shade700;
      _drawDashed(
        canvas,
        center,
        midR,
        Paint()
          ..color = biCol
          ..strokeWidth = bisectorHot ? 3.0 : 2.0,
      );

      // Crisp 90° right-angle square corner at R
      final Offset uOR = (center - midR);
      final Offset uRQ = (ptQ - midR);
      if (uOR.distance > 1 && uRQ.distance > 1) {
        final Offset e1 = (uOR / uOR.distance) * 10.0;
        final Offset e2 = (uRQ / uRQ.distance) * 10.0;
        final Paint rp = Paint()
          ..color = biCol
          ..strokeWidth = 1.6
          ..style = PaintingStyle.stroke;
        canvas.drawLine(midR + e1, midR + e1 + e2, rp);
        canvas.drawLine(midR + e1 + e2, midR + e2, rp);
      }

      canvas.drawCircle(midR, 3.6, Paint()..color = biCol);
      _drawText(canvas, 'R', Offset(midR.dx - 11, midR.dy - 10),
          fontSize: 10.8, color: biCol);
      _drawText(
        canvas,
        'OR = ${PerimetersSectorsSegmentsLogic.fmt(data.perpDistVal)}',
        Offset((center.dx + midR.dx) / 2 - 26, (center.dy + midR.dy) / 2),
        fontSize: 10.0,
        color: biCol,
        pillBg: true,
      );
    }

    // 9. Central Angle Arc Marker at O
    final double angArcR = rPx * 0.23;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: angArcR),
      0,
      -sweepRad,
      false,
      Paint()
        ..color = Colors.green.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    final double midAng = sweepRad / 2.0;
    _drawText(
      canvas,
      '${PerimetersSectorsSegmentsLogic.fmt(data.centralAngleDeg, maxDec: 1)}°',
      Offset(
        center.dx + (angArcR + 22) * math.cos(midAng),
        center.dy - (angArcR + 20) * math.sin(midAng),
      ),
      fontSize: 10.5,
      color: Colors.green.shade900,
      pillBg: true,
    );

    // 10. Points & Dimension Pills
    canvas.drawCircle(center, 4.0, Paint()..color = Colors.deepPurple.shade900);
    canvas.drawCircle(ptP, 4.5, Paint()..color = Colors.red.shade700);
    canvas.drawCircle(ptQ, 4.5, Paint()..color = Colors.red.shade700);

    _drawText(canvas, 'O', Offset(center.dx - 12, center.dy + 12),
        fontSize: 11.5, color: Colors.deepPurple.shade900);
    _drawText(canvas, 'P', Offset(ptP.dx + 14, ptP.dy),
        fontSize: 11.5, color: Colors.deepPurple.shade900);
    _drawText(
      canvas,
      'Q',
      Offset(
        ptQ.dx + 15 * math.cos(sweepRad),
        ptQ.dy - 15 * math.sin(sweepRad),
      ),
      fontSize: 11.5,
      color: Colors.deepPurple.shade900,
    );

    _drawText(
      canvas,
      'r = ${PerimetersSectorsSegmentsLogic.fmt(data.radiusVal)} ${data.unit}',
      Offset(center.dx + rPx * 0.52, center.dy + 14),
      fontSize: 10.5,
      color: radiiHot ? Colors.deepOrange.shade900 : Colors.deepPurple.shade900,
      pillBg: true,
    );

    _drawText(
      canvas,
      'Arc l = ${PerimetersSectorsSegmentsLogic.fmt(data.arcVal)} ${data.unit}',
      Offset(
        (center.dx + (rPx + 36) * math.cos(midAng))
            .clamp(68.0, size.width - 68.0),
        (center.dy - (rPx + 26) * math.sin(midAng))
            .clamp(18.0, size.height - 18.0),
      ),
      fontSize: 10.8,
      color: arcHot ? Colors.deepOrange.shade900 : Colors.red.shade900,
      pillBg: true,
    );
  }

  @override
  bool shouldRepaint(covariant _SectorSegmentPerimeterPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}