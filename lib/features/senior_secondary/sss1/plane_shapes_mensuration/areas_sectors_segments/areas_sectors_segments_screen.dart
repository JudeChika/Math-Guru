import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'areas_sectors_segments_logic.dart';
import 'areas_sectors_segments_models.dart';

class AreasSectorsSegmentsScreen extends StatefulWidget {
  const AreasSectorsSegmentsScreen({super.key});

  @override
  State<AreasSectorsSegmentsScreen> createState() =>
      _AreasSectorsSegmentsScreenState();
}

class _AreasSectorsSegmentsScreenState
    extends State<AreasSectorsSegmentsScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _areaMode = 0; // 0..4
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
  final TextEditingController _p3Ctrl = TextEditingController();

  String _pendingTypoNote = '';
  SectorSegmentAreaResult? _result;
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
    _pendingTypoNote = '';
  }

  void _applyPreset(SectorSegmentAreaPreset p) {
    setState(() {
      _areaMode = p.areaMode;
      _variant = p.variant;
      _useDiameter = p.useDiameter;
      _piMode = p.piMode;
      _unit = p.unit;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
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
            'Please enter a sector/segment area or pie-chart question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Plane Shapes: Mensuration — Areas of Sectors and Segments.
      Choose areaMode:
      - areaMode 0 (Area of a Sector):
        * variant 0=Minor Sector (p1=radius/diameter, p2=angle°), variant 1=Major Sector (p1=radius/diameter, p2=minor angle°),
          variant 2=Reverse Find r (p1=area, p2=angle°), variant 3=Reverse Find θ (p1=area, p2=radius/diameter).
        * useDiameter=true if diameter given.
      - areaMode 1 (Area of a Minor Segment): p1=radius/diameter, p2=angle°; useDiameter=true if diameter.
      - areaMode 2 (Area of a Major Segment): p1=radius/diameter, p2=minor chord angle°; useDiameter=true if diameter.
      - areaMode 3 (Proportional Circle Area & Pie-Chart Algebra):
        * variant 0 (Given Circle Area & Angle θ): p1=circle area, p2=angle θ°.
        * variant 1 (Pie Chart Unknown x%): p1=comma-separated known percentages (e.g. "21, 7"), p2=count of equal x% sectors (e.g. "2").
      - areaMode 4 (Annular Sector / Shaded Concentric Ring Band): p1=outer radius R, p2=inner radius r, p3=angle θ°.
      - piMode: 0 for 22/7, 1 for 3.142, 2 for exact pi. unit: "cm", "m", or "mm".

      Return ONLY valid JSON:
      {"areaMode": 1, "variant": 0, "useDiameter": false, "piMode": 0, "unit": "cm", "p1": "7", "p2": "135", "p3": ""}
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
        _areaMode = ((jsonMap['areaMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _useDiameter = (jsonMap['useDiameter'] as bool?) ?? false;
        _piMode = ((jsonMap['piMode'] as num?)?.toInt() ?? 0).clamp(0, 2);
        final String u = (jsonMap['unit'] ?? 'cm').toString();
        _unit = AreasSectorsSegmentsLogic.units.contains(u) ? u : 'cm';
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _pendingTypoNote = '';
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Area Builder.',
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
    final res = AreasSectorsSegmentsLogic.solve(
      areaMode: _areaMode,
      variant: _variant,
      useDiameter: _useDiameter,
      piMode: _piMode,
      unit: _unit,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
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

    switch (_areaMode) {
      case 0:
        if (_variant == 0) {
          return 'A_{\\text{sector}} = \\frac{${s(_p2Ctrl)}^\\circ}{360^\\circ} \\times \\pi (${_useDiameter ? "\\frac{${s(_p1Ctrl)}}{2}" : s(_p1Ctrl)})^2';
        }
        if (_variant == 1) {
          return 'A_{\\text{major}} = \\frac{360^\\circ - ${s(_p2Ctrl)}^\\circ}{360^\\circ} \\times \\pi r^2';
        }
        if (_variant == 2) {
          return '\\frac{${s(_p2Ctrl)}^\\circ}{360^\\circ}\\pi r^2 = ${s(_p1Ctrl)} \\implies r = ?';
        }
        return '\\frac{\\theta}{360^\\circ}\\pi r^2 = ${s(_p1Ctrl)} \\implies \\theta = ?';
      case 1:
        return 'A_{\\text{minor seg}} = \\frac{${s(_p2Ctrl)}^\\circ}{360^\\circ}\\pi r^2 - \\frac{1}{2}r^2\\sin(${s(_p2Ctrl)}^\\circ)';
      case 2:
        return 'A_{\\text{major seg}} = \\pi r^2 - A_{\\text{minor seg}} = A_{\\text{major sector}} + A_{\\triangle}';
      case 3:
        return _variant == 0
            ? 'A_{\\text{sector}} = \\frac{${s(_p2Ctrl)}^\\circ}{360^\\circ} \\times ${s(_p1Ctrl)}'
            : '${s(_p2Ctrl)}x\\% + \\sum(\\text{known}) = 100\\% \\implies \\theta = ?';
      default:
        return 'A_{\\text{band}} = \\frac{${s(_p3Ctrl)}^\\circ}{360^\\circ} \\times \\pi(${s(_p1Ctrl)}^2 - ${s(_p2Ctrl)}^2)';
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
    const presets = AreasSectorsSegmentsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Sector / Segment Area Examples (1-Tap):",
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
                    p.areaMode == 3
                        ? Icons.pie_chart_rounded
                        : Icons.donut_small_rounded,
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
      (id: 0, title: 'Sector Area', sub: 'Minor, Major\n& Reverse r, θ'),
      (id: 1, title: 'Minor Segment', sub: 'Sector − △POQ\n(½r² sin α)'),
      (id: 2, title: 'Major Segment', sub: 'Dual-Method\nCircle − Minor'),
      (id: 3, title: 'Pie & Ratio', sub: 'A_circle Ratio\n& Pie Algebra'),
      (id: 4, title: 'Ring Sector', sub: 'Concentric Band\nπ(R² − r²)'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Sector & Segment Area Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _areaMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _areaMode = m.id;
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
    Widget slot(
        TextEditingController ctrl,
        String label,
        String hint, {
          TextInputType kb =
          const TextInputType.numberWithOptions(signed: false, decimal: true),
        }) =>
        MathSlotBox(
          controller: ctrl,
          label: label,
          hint: hint,
          keyboardType: kb,
          onChanged: () => setState(() {}),
        );

    final bool needsPi = _areaMode != 3;
    final bool needsUnit = !(_areaMode == 3 && _variant == 1);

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
            label: 'Live Sector / Segment Area Formula Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Minor Segment = Sector − ½r² sin α • Major Segment = Circle − Minor Segment.',
          ),
          const SizedBox(height: 10),
          if (needsUnit || needsPi) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (needsUnit) ...[
                  const Text(
                    'Unit:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      color: Colors.deepPurple,
                    ),
                  ),
                  for (final u in AreasSectorsSegmentsLogic.units)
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
                ],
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
                    if (!(_areaMode == 0 && (_variant == 2 || _variant == 3)) &&
                        _areaMode != 2)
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
          ],

          if (_areaMode == 0) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Minor Sector Area'),
                (id: 1, l: 'Major Sector Area'),
                (id: 2, l: 'Find Radius r'),
                (id: 3, l: 'Find Angle θ'),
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
                  selectedColor: o.id == 1
                      ? Colors.deepOrange.shade700
                      : Colors.teal.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _variant = o.id;
                    _clearFields();
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            if (_variant != 2) ...[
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
            ],
            if (_variant == 0 || _variant == 1)
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      _useDiameter ? 'Diameter d ($_unit)' : 'Radius r ($_unit)',
                      _useDiameter ? 'e.g. 42' : 'e.g. 21',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      _variant == 1 ? 'Minor Angle (°)' : 'Central Angle θ (°)',
                      _variant == 1 ? 'e.g. 90' : 'e.g. 70',
                    ),
                  ),
                ],
              )
            else if (_variant == 2)
              Row(
                children: [
                  Expanded(
                    child: slot(_p1Ctrl, 'Sector Area A ($_unit²)', 'e.g. 269.5'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(_p2Ctrl, 'Central Angle θ (°)', 'e.g. 70'),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: slot(_p1Ctrl, 'Sector Area A ($_unit²)', 'e.g. 189.8'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      _useDiameter ? 'Diameter d ($_unit)' : 'Radius r ($_unit)',
                      'e.g. 12',
                    ),
                  ),
                ],
              ),
          ] else if (_areaMode == 1 || _areaMode == 2) ...[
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
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    _useDiameter ? 'Diameter d ($_unit)' : 'Radius r ($_unit)',
                    _areaMode == 1 ? 'e.g. 7' : 'e.g. 3',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _areaMode == 1
                        ? 'Central Angle α (°)'
                        : 'Minor Chord Angle α (°)',
                    _areaMode == 1 ? 'e.g. 135' : 'e.g. 85',
                  ),
                ),
              ],
            ),
          ] else if (_areaMode == 3) ...[
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Circle Area Given → Sector Area'),
                (id: 1, l: 'Pie Chart Unknown x% → Angle'),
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
                  Expanded(
                    child:
                    slot(_p1Ctrl, 'Total Circle Area ($_unit²)', 'e.g. 72'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(_p2Ctrl, 'Sector Angle θ (°)', 'e.g. 40'),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      'Known %s (Comma-Separated)',
                      'e.g. 21, 7',
                      kb: TextInputType.text,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(_p2Ctrl, 'Equal x% Sectors', 'e.g. 2'),
                  ),
                ],
              ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: slot(_p1Ctrl, 'Outer Radius R ($_unit)', 'e.g. 13'),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: slot(_p2Ctrl, 'Inner Radius r ($_unit)', 'e.g. 10'),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: slot(_p3Ctrl, 'Angle θ (°)', 'e.g. 120'),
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
                  "📐 Area Builder",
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
                    "Snap a photo or type any WAEC/SS1 area of sector, minor/major segment, pie chart, or shaded ring sector question!",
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
              labelText: "Sector / Segment Area Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. A segment of a circle whose radius is 7 cm subtends an angle of 135° at the centre. Calculate the area of the segment.",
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
                "Extract & Launch Area Solver",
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
            icon: const Icon(Icons.donut_small_rounded, color: Colors.white),
            label: const Text(
              "Solve Area Step-by-Step",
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

  Widget _buildPlaybackControlBar(SectorSegmentAreaResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final SectorSegmentAreaStep activeInfo =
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
                        ? '**Complete Shaded Region Shown!** Tap **Step 1** or any step card below to highlight Sector vs. Triangle vs. Segment.'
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
      SectorSegmentAreaCanvasData cd,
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
                  painter: _SectorSegmentAreaPainter(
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

    final SectorSegmentAreaCanvasData cd = _result!.canvasData;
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
                "1. Interactive Shaded Sector & Segment Board:",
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
          "2. Verified Sector, Segment & Pie-Chart Answers:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight Region!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((SectorSegmentAreaStep st) {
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
          'Areas of Sectors & Segments',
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

/// True-Scale 1:1 Uniform Circle Sector, Minor/Major Segment, Pie Chart &
/// Annular Ring Band CustomPainter.
class _SectorSegmentAreaPainter extends CustomPainter {
  final SectorSegmentAreaCanvasData data;
  final int highlightStep;

  const _SectorSegmentAreaPainter({
    required this.data,
    required this.highlightStep,
  });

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

    final Offset center = Offset(size.width / 2, size.height / 2);
    final double rPx = math.min(size.width, size.height) * 0.35;
    final Rect oval = Rect.fromCircle(center: center, radius: rPx);

    // -------------------------------------------------------------------------
    // A. PIE CHART MODE
    // -------------------------------------------------------------------------
    if (data.visualKind == SectorSegmentAreaVisualKind.pieChart) {
      double startRad = 0.0;
      const List<Color> basePalette = [
        Color(0xFF90CAF9),
        Color(0xFFFFCC80),
        Color(0xFFCE93D8),
        Color(0xFFB0BEC5),
      ];
      int knownIdx = 0;

      for (final slice in data.pieSlices) {
        final double sweepRad = slice.angleDeg * math.pi / 180.0;
        final Color fillCol = slice.isTarget
            ? Colors.green.shade300
            : basePalette[knownIdx++ % basePalette.length];

        canvas.drawArc(
          oval,
          -startRad,
          -sweepRad,
          true,
          Paint()
            ..color = fillCol
            ..style = PaintingStyle.fill,
        );
        canvas.drawArc(
          oval,
          -startRad,
          -sweepRad,
          true,
          Paint()
            ..color = Colors.deepPurple.shade800
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );

        final double midRad = startRad + sweepRad / 2.0;
        _drawText(
          canvas,
          slice.label,
          Offset(
            center.dx + rPx * 0.62 * math.cos(midRad),
            center.dy - rPx * 0.62 * math.sin(midRad),
          ),
          fontSize: 10.6,
          color: slice.isTarget
              ? Colors.green.shade900
              : Colors.deepPurple.shade900,
          pillBg: true,
        );
        startRad += sweepRad;
      }
      return;
    }

    // -------------------------------------------------------------------------
    // B. ANNULAR SECTOR (CONCENTRIC RING BAND) MODE
    // -------------------------------------------------------------------------
    if (data.visualKind == SectorSegmentAreaVisualKind.annularSector) {
      final double innerRatio =
      (data.innerRadiusVal / data.outerRadiusVal).clamp(0.25, 0.82);
      final double innerRPx = rPx * innerRatio;
      final Rect innerOval = Rect.fromCircle(center: center, radius: innerRPx);
      final double sweepRad = data.centralAngleDeg * math.pi / 180.0;

      // Full concentric circles (faint)
      canvas.drawCircle(
        center,
        rPx,
        Paint()
          ..color = Colors.indigo.shade200
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      canvas.drawCircle(
        center,
        innerRPx,
        Paint()
          ..color = Colors.indigo.shade200
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );

      // Shaded annular band sector
      final Path bandPath = Path()
        ..moveTo(center.dx + innerRPx, center.dy)
        ..lineTo(center.dx + rPx, center.dy)
        ..arcTo(oval, 0, -sweepRad, false)
        ..lineTo(
          center.dx + innerRPx * math.cos(sweepRad),
          center.dy - innerRPx * math.sin(sweepRad),
        )
        ..arcTo(innerOval, -sweepRad, sweepRad, false)
        ..close();

      canvas.drawPath(
        bandPath,
        Paint()
          ..color = Colors.teal.withAlpha(76)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        bandPath,
        Paint()
          ..color = Colors.deepPurple.shade800
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );

      // Dashed inner radii
      final Paint innerRadP = Paint()
        ..color = Colors.indigo.shade600
        ..strokeWidth = 1.6;
      canvas.drawLine(center, Offset(center.dx + innerRPx, center.dy), innerRadP);
      canvas.drawLine(
        center,
        Offset(
          center.dx + innerRPx * math.cos(sweepRad),
          center.dy - innerRPx * math.sin(sweepRad),
        ),
        innerRadP,
      );

      _drawText(
        canvas,
        'R = ${AreasSectorsSegmentsLogic.fmt(data.outerRadiusVal)} ${data.unit}',
        Offset(center.dx + rPx * 0.56, center.dy + 15),
        fontSize: 10.6,
        color: Colors.deepPurple.shade900,
        pillBg: true,
      );
      _drawText(
        canvas,
        'r = ${AreasSectorsSegmentsLogic.fmt(data.innerRadiusVal)} ${data.unit}',
        Offset(center.dx + innerRPx * 0.50, center.dy - 14),
        fontSize: 10.2,
        color: Colors.indigo.shade900,
        pillBg: true,
      );
      final double midAng = sweepRad / 2.0;
      _drawText(
        canvas,
        '${AreasSectorsSegmentsLogic.fmt(data.centralAngleDeg)}°',
        Offset(
          center.dx + (innerRPx * 0.42) * math.cos(midAng),
          center.dy - (innerRPx * 0.42) * math.sin(midAng),
        ),
        fontSize: 10.4,
        color: Colors.green.shade900,
        pillBg: true,
      );
      return;
    }

    // -------------------------------------------------------------------------
    // C. SECTOR, MINOR SEGMENT & MAJOR SEGMENT MODES
    // -------------------------------------------------------------------------
    final double sweepRad = data.centralAngleDeg * math.pi / 180.0;
    final Offset ptP = Offset(center.dx + rPx, center.dy);
    final Offset ptQ = Offset(
      center.dx + rPx * math.cos(sweepRad),
      center.dy - rPx * math.sin(sweepRad),
    );

    final bool sectorHot =
        highlightStep != -1 && data.sectorHighlightSteps.contains(highlightStep);
    final bool triHot = highlightStep != -1 &&
        data.triangleHighlightSteps.contains(highlightStep);
    final bool segHot = highlightStep != -1 &&
        data.segmentHighlightSteps.contains(highlightStep);

    // Base Circle Outline
    canvas.drawCircle(
      center,
      rPx,
      Paint()
        ..color = Colors.indigo.shade200
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    if (data.visualKind == SectorSegmentAreaVisualKind.sector) {
      canvas.drawArc(
        oval,
        0,
        -sweepRad,
        true,
        Paint()
          ..color = (sectorHot ? Colors.deepOrange : Colors.teal)
              .withAlpha(sectorHot ? 74 : 46)
          ..style = PaintingStyle.fill,
      );
    } else if (data.visualKind == SectorSegmentAreaVisualKind.minorSegment) {
      // 1. Triangle △POQ fill (Amber/Indigo)
      final Path triPath = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(ptP.dx, ptP.dy)
        ..lineTo(ptQ.dx, ptQ.dy)
        ..close();
      canvas.drawPath(
        triPath,
        Paint()
          ..color = (triHot ? Colors.deepOrange : Colors.amber.shade700)
              .withAlpha(triHot ? 74 : 34)
          ..style = PaintingStyle.fill,
      );

      // 2. Minor Segment crescent fill (Emerald/Teal)
      final Path segPath = Path()
        ..moveTo(ptP.dx, ptP.dy)
        ..arcTo(oval, 0, -sweepRad, false)
        ..lineTo(ptP.dx, ptP.dy)
        ..close();
      canvas.drawPath(
        segPath,
        Paint()
          ..color = (segHot ? Colors.deepOrange : Colors.green.shade700)
              .withAlpha(segHot ? 90 : 62)
          ..style = PaintingStyle.fill,
      );
    } else {
      // Major Segment: Major sector (reflex 360° - α) PLUS △POQ!
      final double majorSweep = 2.0 * math.pi - sweepRad;
      canvas.drawArc(
        oval,
        -sweepRad,
        -majorSweep,
        true,
        Paint()
          ..color = (segHot ? Colors.deepOrange : Colors.green.shade700)
              .withAlpha(segHot ? 76 : 48)
          ..style = PaintingStyle.fill,
      );
      final Path triPath = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(ptP.dx, ptP.dy)
        ..lineTo(ptQ.dx, ptQ.dy)
        ..close();
      canvas.drawPath(
        triPath,
        Paint()
          ..color = (triHot ? Colors.deepOrange : Colors.teal)
              .withAlpha(triHot ? 82 : 44)
          ..style = PaintingStyle.fill,
      );
    }

    // Radii OP & OQ
    final Paint radPaint = Paint()
      ..color = Colors.deepPurple.shade800
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, ptP, radPaint);
    canvas.drawLine(center, ptQ, radPaint);

    // Chord PQ in Minor/Major Segment modes
    if (data.visualKind == SectorSegmentAreaVisualKind.minorSegment ||
        data.visualKind == SectorSegmentAreaVisualKind.majorSegment) {
      canvas.drawLine(
        ptP,
        ptQ,
        Paint()
          ..color = Colors.red.shade700
          ..strokeWidth = 2.6,
      );
    }

    // Highlighted Arc Boundary
    if (data.visualKind == SectorSegmentAreaVisualKind.majorSegment) {
      canvas.drawArc(
        oval,
        -sweepRad,
        -(2.0 * math.pi - sweepRad),
        false,
        Paint()
          ..color = Colors.green.shade800
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4,
      );
    } else {
      canvas.drawArc(
        oval,
        0,
        -sweepRad,
        false,
        Paint()
          ..color = Colors.red.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4,
      );
    }

    // Central Angle Marker at O
    final double angArcR = rPx * 0.22;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: angArcR),
      0,
      -sweepRad,
      false,
      Paint()
        ..color = Colors.green.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    final double midAng = sweepRad / 2.0;
    _drawText(
      canvas,
      '${AreasSectorsSegmentsLogic.fmt(data.centralAngleDeg, maxDec: 1)}°',
      Offset(
        center.dx + (angArcR + 24) * math.cos(midAng),
        center.dy - (angArcR + 20) * math.sin(midAng),
      ),
      fontSize: 10.5,
      color: Colors.green.shade900,
      pillBg: true,
    );

    // Points & Radius Pill
    canvas.drawCircle(center, 4.0, Paint()..color = Colors.deepPurple.shade900);
    canvas.drawCircle(ptP, 4.4, Paint()..color = Colors.red.shade700);
    canvas.drawCircle(ptQ, 4.4, Paint()..color = Colors.red.shade700);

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
      'r = ${AreasSectorsSegmentsLogic.fmt(data.outerRadiusVal)} ${data.unit}',
      Offset(center.dx + rPx * 0.52, center.dy + 14),
      fontSize: 10.5,
      color: Colors.deepPurple.shade900,
      pillBg: true,
    );
  }

  @override
  bool shouldRepaint(covariant _SectorSegmentAreaPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}