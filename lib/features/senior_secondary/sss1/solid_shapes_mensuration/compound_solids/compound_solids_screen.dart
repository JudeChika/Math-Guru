import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'compound_solids_logic.dart';
import 'compound_solids_models.dart';

class CompoundSolidsScreen extends StatefulWidget {
  const CompoundSolidsScreen({super.key});

  @override
  State<CompoundSolidsScreen> createState() => _CompoundSolidsScreenState();
}

class _CompoundSolidsScreenState extends State<CompoundSolidsScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _compMode = 0; // 0..4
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
  final TextEditingController _p5Ctrl = TextEditingController();

  String _pendingTypoNote = '';
  CompoundSolidResult? _result;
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
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _p4Ctrl.clear();
    _p5Ctrl.clear();
    _pendingTypoNote = '';
  }

  void _applyPreset(CompoundSolidPreset p) {
    setState(() {
      _compMode = p.compMode;
      _variant = p.variant;
      _subVariant = p.subVariant;
      _useDiameter = p.useDiameter;
      _piMode = p.piMode;
      _unit = p.unit;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
      _p4Ctrl.text = p.p4;
      _p5Ctrl.text = p.p5;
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
            'Please enter a compound solid question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Solid Shapes: Mensuration — Surface Areas and Volumes of Compound Shapes.
      Choose compMode:
      - compMode 0 (Cone + Cylinder Composite — Hut, Tent, Silo, Bullet):
        * variant 0 = Open Floor (tent/hut), variant 1 = Closed Base (silo/bullet).
        * p1 = r or d, p2 = h_cyl, p3 = h_cone; useDiameter = true if diameter given.
      - compMode 1 (Cylinder + Hemisphere(s)):
        * variant 0 = 1 Hemisphere on Closed Cylinder (p1=r or d, p2=h_cyl).
        * variant 1 = 2 Hemispheres / Drug Capsule (subVariant 0 = h_cyl given, subVariant 1 = total capsule length L given; p1=r or d, p2=h_cyl or L).
      - compMode 2 (Cylinder + 2 Cones / Double-Sharpened Pencil): p1=r or d, p2=h_cyl, p3=h_cone.
      - compMode 3 (Stepped L-Prism & Cylindrical Wedge Slice):
        * variant 0 = Stepped L-Prism (p1=totalW, p2=tallH, p3=stepH, p4=stepW, p5=depth d).
        * variant 1 = Cylindrical Wedge Slice (p1=r or d, p2=height h, p3=sector angle θ°).
      - compMode 4 (Compound 2D Regions):
        * variant 0 = Joined Semicircles (p1=big R, p2=small r).
        * variant 1 = Rectangle + Semicircular Arch Window (p1=semicircle r, p2=rect height h).
        * variant 2 = Square Minus Circle/Sector Cut-Out (p1=square s, p2=cut-out radius r, p3=angle θ° e.g. "360" or "80").
      - piMode: 0 for 22/7, 1 for 3.142, 2 for exact pi. unit: "cm", "m", or "mm".

      Return ONLY valid JSON:
      {"compMode": 1, "variant": 0, "subVariant": 0, "useDiameter": false, "piMode": 0, "unit": "cm", "p1": "7", "p2": "10", "p3": "", "p4": "", "p5": ""}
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
        _compMode = ((jsonMap['compMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _subVariant =
            ((jsonMap['subVariant'] as num?)?.toInt() ?? 0).clamp(0, 1);
        _useDiameter = (jsonMap['useDiameter'] as bool?) ?? false;
        _piMode = ((jsonMap['piMode'] as num?)?.toInt() ?? 0).clamp(0, 2);
        final String u = (jsonMap['unit'] ?? 'cm').toString();
        _unit = CompoundSolidsLogic.units.contains(u) ? u : 'cm';
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _p4Ctrl.text = (jsonMap['p4'] ?? '').toString();
        _p5Ctrl.text = (jsonMap['p5'] ?? '').toString();
        _pendingTypoNote = '';
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Compound Builder.',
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
    final res = CompoundSolidsLogic.solve(
      compMode: _compMode,
      variant: _variant,
      subVariant: _subVariant,
      useDiameter: _useDiameter,
      piMode: _piMode,
      unit: _unit,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      p4Raw: _p4Ctrl.text,
      p5Raw: _p5Ctrl.text,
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

    switch (_compMode) {
      case 0:
        return '\\text{SA} = \\pi r l + 2\\pi r(${s(_p2Ctrl)})${_variant == 1 ? " + \\pi r^2" : ""}, \\quad V = \\frac{1}{3}\\pi r^2(${s(_p3Ctrl)}) + \\pi r^2(${s(_p2Ctrl)})';
      case 1:
        return _variant == 0
            ? '\\text{TSA} = 2\\pi r(${s(_p2Ctrl)}) + 3\\pi r^2, \\quad V = \\pi r^2(${s(_p2Ctrl)}) + \\frac{2}{3}\\pi r^3'
            : '\\text{Capsule: } \\text{TSA} = 2\\pi r h_{\\text{cyl}} + 4\\pi r^2, \\quad V = \\pi r^2 h_{\\text{cyl}} + \\frac{4}{3}\\pi r^3';
      case 2:
        return '\\text{Pencil: } \\text{TSA} = 2\\pi r(${s(_p2Ctrl)}) + 2\\pi r l, \\quad V = \\pi r^2(${s(_p2Ctrl)}) + \\frac{2}{3}\\pi r^2(${s(_p3Ctrl)})';
      case 3:
        return _variant == 0
            ? '\\text{Stepped L-Prism: } V = A_{\\text{cross}} \\times ${s(_p5Ctrl)}'
            : '\\text{Wedge: } V = \\frac{${s(_p3Ctrl)}^\\circ}{360^\\circ}\\pi r^2(${s(_p2Ctrl)})';
      default:
        if (_variant == 0) {
          return 'A = \\frac{1}{2}\\pi(${s(_p1Ctrl)})^2 + \\frac{1}{2}\\pi(${s(_p2Ctrl)})^2';
        }
        if (_variant == 1) {
          return 'A = 2(${s(_p1Ctrl)})(${s(_p2Ctrl)}) + \\frac{1}{2}\\pi(${s(_p1Ctrl)})^2';
        }
        return 'A_{\\text{shaded}} = (${s(_p1Ctrl)})^2 - \\frac{${s(_p3Ctrl)}^\\circ}{360^\\circ}\\pi(${s(_p2Ctrl)})^2';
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
    const presets = CompoundSolidsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Compound Shapes Examples (1-Tap):",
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
                    Icons.layers_rounded,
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
      (id: 0, title: 'Cone + Cyl', sub: 'Hut, Tent,\nSilo & Bullet'),
      (id: 1, title: 'Hemi + Cyl', sub: 'Bowl Dome &\nDrug Capsule'),
      (id: 2, title: 'Double Pencil', sub: 'Cylinder +\n2 Conical Tips'),
      (id: 3, title: 'L-Prism / Wedge', sub: 'Stepped Block\n& Cyl Wedge'),
      (id: 4, title: '2D Compound', sub: 'Semicircles &\nSquare Cut-Out'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Compound Solid / Shape Family:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _compMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _compMode = m.id;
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

    final bool needsPi = !(_compMode == 3 && _variant == 0);
    final bool needsRadDiam = _compMode == 0 ||
        _compMode == 1 ||
        _compMode == 2 ||
        (_compMode == 3 && _variant == 1);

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
            label: 'Live Compound Shape Formula Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Exposed Surface Area excludes hidden internal joins; Total Volume adds all sub-volumes!',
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
              for (final u in CompoundSolidsLogic.units)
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
                for (final p in const [
                  (id: 0, l: '22/7'),
                  (id: 1, l: '3.142'),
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
          if (needsRadDiam) ...[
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
          const SizedBox(height: 12),

          if (_compMode == 0) ...[
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Open Floor (Tent / Hut)'),
                (id: 1, l: 'Closed Flat Base (Silo / Bullet)'),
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
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    _useDiameter ? 'Diameter d ($_unit)' : 'Radius r ($_unit)',
                    'e.g. 10',
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(child: slot(_p2Ctrl, 'Cylinder h ($_unit)', 'e.g. 30')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p3Ctrl, 'Cone h ($_unit)', 'e.g. 15')),
              ],
            ),
          ] else if (_compMode == 1) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: '1 Hemisphere (Bowl Dome)'),
                (id: 1, l: '2 Hemispheres (Drug Capsule)'),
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
            if (_variant == 1) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: const [
                  (id: 0, l: 'Cylinder Body Length h_cyl Given'),
                  (id: 1, l: 'Total Capsule Length L Given'),
                ].map((o) {
                  final sel = _subVariant == o.id;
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
                    selectedColor: Colors.deepOrange.shade700,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _subVariant = o.id),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 10),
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
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    (_variant == 1 && _subVariant == 1)
                        ? 'Total Capsule Length L ($_unit)'
                        : 'Cylinder Height h ($_unit)',
                    'e.g. 10',
                  ),
                ),
              ],
            ),
          ] else if (_compMode == 2) ...[
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    _useDiameter ? 'Diameter d ($_unit)' : 'Radius r ($_unit)',
                    'e.g. 1',
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(child: slot(_p2Ctrl, 'Shaft Length ($_unit)', 'e.g. 10')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p3Ctrl, 'Each Tip h ($_unit)', 'e.g. 3')),
              ],
            ),
          ] else if (_compMode == 3) ...[
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Stepped L-Prism'),
                (id: 1, l: 'Cylindrical Wedge Slice'),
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
            if (_variant == 0) ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Total Width W', 'e.g. 8')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'Tall Height H', 'e.g. 10')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Step Height', 'e.g. 6')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: slot(_p4Ctrl, 'Step Width', 'e.g. 6')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p5Ctrl, 'Extrusion Depth d', 'e.g. 4')),
                ],
              ),
            ] else
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      _useDiameter ? 'Diameter d ($_unit)' : 'Radius r ($_unit)',
                      'e.g. 7',
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'Height h ($_unit)', 'e.g. 15')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Angle θ (°)', 'e.g. 120')),
                ],
              ),
          ] else ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Joined Semicircles'),
                (id: 1, l: 'Arch Window (Rect + Semi)'),
                (id: 2, l: 'Square Minus Circle/Sector'),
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
                      child: slot(_p1Ctrl, 'Big Semicircle R ($_unit)', 'e.g. 7')),
                  const SizedBox(width: 8),
                  Expanded(
                      child: slot(_p2Ctrl, 'Small Semicircle r ($_unit)', 'e.g. 3.5')),
                ],
              )
            else if (_variant == 1)
              Row(
                children: [
                  Expanded(
                      child: slot(_p1Ctrl, 'Semicircle Radius r ($_unit)', 'e.g. 35')),
                  const SizedBox(width: 8),
                  Expanded(
                      child: slot(_p2Ctrl, 'Rectangle Height h ($_unit)', 'e.g. 50')),
                ],
              )
            else
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Square Side s ($_unit)', 'e.g. 10')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'Cut-Out r ($_unit)', 'e.g. 4')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Angle θ° (360=full)', '360')),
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
                  "🧩 Compound Builder",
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
                    "Snap a photo or type any WAEC/SS1 compound solid question (cone+cylinder hut/bullet, hemisphere+cylinder dome/capsule, pencil, wedge, or cut-out)!",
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
              labelText: "Compound Shapes Surface Area / Volume Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. A solid is a cylinder of radius 7 cm and height 10 cm surmounted by a hemispherical bowl. Calculate its total surface area and volume.",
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
                "Extract & Launch Compound Solver",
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
            icon: const Icon(Icons.layers_rounded, color: Colors.white),
            label: const Text(
              "Solve Compound Shape Step-by-Step",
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

  Widget _buildPlaybackControlBar(CompoundSolidResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final CompoundSolidStep activeInfo =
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
                        ? '**Complete Compound Solid & Exposed Surfaces Shown!** Tap **Step 1** or any step card below to spotlight each component.'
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
      CompoundSolidCanvasData cd,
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
                  painter: _CompoundSolidPainter(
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

    final CompoundSolidCanvasData cd = _result!.canvasData;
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
                "1. Interactive Compound Shape Board:",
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
          "2. Verified Compound Surface Area & Volume Answers:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight Component!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((CompoundSolidStep st) {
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
                            : '🧩 ${st.ruleUsed}',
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
          'Compound Shapes: Area & Volume',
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

/// CustomPainter for all 9 Compound 3D & 2D Mensuration Families.
class _CompoundSolidPainter extends CustomPainter {
  final CompoundSolidCanvasData data;
  final int highlightStep;

  const _CompoundSolidPainter({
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

    final bool p1Hot =
        highlightStep != -1 && data.part1HighlightSteps.contains(highlightStep);
    final bool p2Hot =
        highlightStep != -1 && data.part2HighlightSteps.contains(highlightStep);
    final bool totHot =
        highlightStep != -1 && data.totalHighlightSteps.contains(highlightStep);

    final Paint edgeP = Paint()
      ..color = Colors.deepPurple.shade800
      ..strokeWidth = 2.3
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final Paint hiddenP = Paint()
      ..color = Colors.blueGrey.shade400
      ..strokeWidth = 1.5;

    final Color capFill = (p1Hot || totHot)
        ? Colors.deepOrange.withAlpha(64)
        : Colors.amber.shade700.withAlpha(42);
    final Color bodyFill = (p2Hot || totHot)
        ? Colors.deepOrange.withAlpha(56)
        : Colors.teal.withAlpha(40);

    final Offset center = Offset(size.width / 2, size.height * 0.52);

    switch (data.visualKind) {
    // =======================================================================
    // 1. CONE ON CYLINDER (Hut, Tent, Silo, Bullet)
    // =======================================================================
      case CompoundVisualKind.coneOnCylinder:
        const double rx = 64.0, ry = 18.0, cylH = 104.0, coneH = 74.0;
        final Offset apex = Offset(center.dx, center.dy - (cylH + coneH) / 2);
        final Offset joinC = Offset(center.dx, apex.dy + coneH);
        final Offset botC = Offset(center.dx, joinC.dy + cylH);
        final Rect joinOval =
        Rect.fromCenter(center: joinC, width: rx * 2, height: ry * 2);
        final Rect botOval =
        Rect.fromCenter(center: botC, width: rx * 2, height: ry * 2);

        // Cylinder body fill
        final Path cylP = Path()
          ..moveTo(joinC.dx - rx, joinC.dy)
          ..lineTo(botC.dx - rx, botC.dy)
          ..arcTo(botOval, math.pi, -math.pi, false)
          ..lineTo(joinC.dx + rx, joinC.dy)
          ..arcTo(joinOval, 0, math.pi, false)
          ..close();
        canvas.drawPath(cylP, Paint()..color = bodyFill);

        // Conical roof fill
        final Path coneP = Path()
          ..moveTo(apex.dx, apex.dy)
          ..lineTo(joinC.dx - rx, joinC.dy)
          ..arcTo(joinOval, math.pi, -math.pi, false)
          ..close();
        canvas.drawPath(coneP, Paint()..color = capFill);

        // Hidden internal join ellipse
        canvas.drawArc(joinOval, 0, math.pi, false, edgeP);
        canvas.drawArc(joinOval, math.pi, math.pi, false, hiddenP);
        canvas.drawArc(botOval, 0, math.pi, false, edgeP);
        canvas.drawArc(botOval, math.pi, math.pi, false, hiddenP);

        canvas.drawLine(apex, Offset(joinC.dx - rx, joinC.dy), edgeP);
        canvas.drawLine(apex, Offset(joinC.dx + rx, joinC.dy), edgeP);
        canvas.drawLine(
            Offset(joinC.dx - rx, joinC.dy), Offset(botC.dx - rx, botC.dy), edgeP);
        canvas.drawLine(
            Offset(joinC.dx + rx, joinC.dy), Offset(botC.dx + rx, botC.dy), edgeP);

        _drawDashed(canvas, apex, joinC,
            Paint()..color = Colors.teal.shade700..strokeWidth = 1.7);
        _drawDashed(canvas, joinC, Offset(joinC.dx + rx, joinC.dy),
            Paint()..color = Colors.indigo.shade700..strokeWidth = 1.6);

        _drawText(canvas, 'l = ${CompoundSolidsLogic.fmt(data.slantOrExtra)}',
            Offset(joinC.dx + rx * 0.5 + 24, (apex.dy + joinC.dy) / 2),
            fontSize: 9.8, pillBg: true);
        _drawText(canvas, 'h_cyl = ${CompoundSolidsLogic.fmt(data.height1)}',
            Offset(joinC.dx + rx + 34, (joinC.dy + botC.dy) / 2),
            fontSize: 9.8, pillBg: true);
        _drawText(canvas, 'r = ${CompoundSolidsLogic.fmt(data.radiusOrWidth)}',
            Offset(joinC.dx + rx * 0.5, joinC.dy + 13),
            fontSize: 9.6, pillBg: true);
        break;

    // =======================================================================
    // 2. HEMISPHERE ON CYLINDER (Bowl Dome)
    // =======================================================================
      case CompoundVisualKind.hemisphereOnCylinder:
        const double rx = 68.0, ry = 18.0, cylH = 106.0;
        final Offset joinC = Offset(center.dx, center.dy - 14);
        final Offset botC = Offset(center.dx, joinC.dy + cylH);
        final Rect joinOval =
        Rect.fromCenter(center: joinC, width: rx * 2, height: ry * 2);
        final Rect botOval =
        Rect.fromCenter(center: botC, width: rx * 2, height: ry * 2);
        final Rect domeOval = Rect.fromCircle(center: joinC, radius: rx);

        // Cylinder body
        final Path cylP = Path()
          ..moveTo(joinC.dx - rx, joinC.dy)
          ..lineTo(botC.dx - rx, botC.dy)
          ..arcTo(botOval, math.pi, -math.pi, false)
          ..lineTo(joinC.dx + rx, joinC.dy)
          ..close();
        canvas.drawPath(cylP, Paint()..color = bodyFill);

        // Hemisphere dome
        canvas.drawArc(domeOval, math.pi, math.pi, true, Paint()..color = capFill);
        canvas.drawArc(domeOval, math.pi, math.pi, false, edgeP);

        canvas.drawArc(joinOval, 0, math.pi, false, edgeP);
        canvas.drawArc(joinOval, math.pi, math.pi, false, hiddenP);
        canvas.drawArc(botOval, 0, math.pi, false, edgeP);
        canvas.drawArc(botOval, math.pi, math.pi, false, hiddenP);
        canvas.drawLine(
            Offset(joinC.dx - rx, joinC.dy), Offset(botC.dx - rx, botC.dy), edgeP);
        canvas.drawLine(
            Offset(joinC.dx + rx, joinC.dy), Offset(botC.dx + rx, botC.dy), edgeP);

        _drawText(canvas, 'r = ${CompoundSolidsLogic.fmt(data.radiusOrWidth)} ${data.unit}',
            Offset(joinC.dx, joinC.dy - rx - 12),
            fontSize: 10.0, pillBg: true);
        _drawText(canvas, 'h = ${CompoundSolidsLogic.fmt(data.height1)} ${data.unit}',
            Offset(joinC.dx + rx + 30, (joinC.dy + botC.dy) / 2),
            fontSize: 10.0, pillBg: true);
        break;

    // =======================================================================
    // 3. CAPSULE (Horizontal Cylinder + 2 Hemispherical Caps)
    // =======================================================================
      case CompoundVisualKind.capsule:
        const double rPx = 46.0, cylW = 148.0;
        final Offset leftC = Offset(center.dx - cylW / 2, center.dy);
        final Offset rightC = Offset(center.dx + cylW / 2, center.dy);

        // Middle cylinder
        final Rect midR =
        Rect.fromCenter(center: center, width: cylW, height: rPx * 2);
        canvas.drawRect(midR, Paint()..color = bodyFill);

        // Left & right hemispherical caps
        canvas.drawArc(Rect.fromCircle(center: leftC, radius: rPx),
            math.pi / 2, math.pi, true, Paint()..color = capFill);
        canvas.drawArc(Rect.fromCircle(center: rightC, radius: rPx),
            -math.pi / 2, math.pi, true, Paint()..color = capFill);

        canvas.drawArc(Rect.fromCircle(center: leftC, radius: rPx),
            math.pi / 2, math.pi, false, edgeP);
        canvas.drawArc(Rect.fromCircle(center: rightC, radius: rPx),
            -math.pi / 2, math.pi, false, edgeP);
        canvas.drawLine(
            Offset(leftC.dx, leftC.dy - rPx), Offset(rightC.dx, rightC.dy - rPx), edgeP);
        canvas.drawLine(
            Offset(leftC.dx, leftC.dy + rPx), Offset(rightC.dx, rightC.dy + rPx), edgeP);

        _drawDashed(canvas, Offset(leftC.dx, leftC.dy - rPx),
            Offset(leftC.dx, leftC.dy + rPx), hiddenP);
        _drawDashed(canvas, Offset(rightC.dx, rightC.dy - rPx),
            Offset(rightC.dx, rightC.dy + rPx), hiddenP);

        _drawText(canvas, 'h_cyl = ${CompoundSolidsLogic.fmt(data.height1)} ${data.unit}',
            Offset(center.dx, center.dy + rPx + 15),
            fontSize: 10.0, pillBg: true);
        _drawText(canvas, 'r = ${CompoundSolidsLogic.fmt(data.radiusOrWidth)}',
            Offset(leftC.dx - 18, leftC.dy),
            fontSize: 9.8, pillBg: true);
        break;

    // =======================================================================
    // 4. DOUBLE-SHARPENED PENCIL (Horizontal Cylinder + 2 Cones)
    // =======================================================================
      case CompoundVisualKind.doubleConePencil:
        const double rPx = 36.0, cylW = 152.0, tipW = 54.0;
        final Offset leftJoin = Offset(center.dx - cylW / 2, center.dy);
        final Offset rightJoin = Offset(center.dx + cylW / 2, center.dy);
        final Offset leftTip = Offset(leftJoin.dx - tipW, center.dy);
        final Offset rightTip = Offset(rightJoin.dx + tipW, center.dy);

        canvas.drawRect(
            Rect.fromCenter(center: center, width: cylW, height: rPx * 2),
            Paint()..color = bodyFill);
        canvas.drawPath(
            Path()
              ..addPolygon([
                leftTip,
                Offset(leftJoin.dx, leftJoin.dy - rPx),
                Offset(leftJoin.dx, leftJoin.dy + rPx)
              ], true),
            Paint()..color = capFill);
        canvas.drawPath(
            Path()
              ..addPolygon([
                rightTip,
                Offset(rightJoin.dx, rightJoin.dy - rPx),
                Offset(rightJoin.dx, rightJoin.dy + rPx)
              ], true),
            Paint()..color = capFill);

        canvas.drawLine(Offset(leftJoin.dx, leftJoin.dy - rPx),
            Offset(rightJoin.dx, rightJoin.dy - rPx), edgeP);
        canvas.drawLine(Offset(leftJoin.dx, leftJoin.dy + rPx),
            Offset(rightJoin.dx, rightJoin.dy + rPx), edgeP);
        canvas.drawLine(leftTip, Offset(leftJoin.dx, leftJoin.dy - rPx), edgeP);
        canvas.drawLine(leftTip, Offset(leftJoin.dx, leftJoin.dy + rPx), edgeP);
        canvas.drawLine(rightTip, Offset(rightJoin.dx, rightJoin.dy - rPx), edgeP);
        canvas.drawLine(rightTip, Offset(rightJoin.dx, rightJoin.dy + rPx), edgeP);
        _drawDashed(canvas, Offset(leftJoin.dx, leftJoin.dy - rPx),
            Offset(leftJoin.dx, leftJoin.dy + rPx), hiddenP);
        _drawDashed(canvas, Offset(rightJoin.dx, rightJoin.dy - rPx),
            Offset(rightJoin.dx, rightJoin.dy + rPx), hiddenP);

        _drawText(canvas, 'Shaft = ${CompoundSolidsLogic.fmt(data.height1)} ${data.unit}',
            Offset(center.dx, center.dy + rPx + 15),
            fontSize: 10.0, pillBg: true);
        _drawText(canvas, 'l = ${CompoundSolidsLogic.fmt(data.slantOrExtra)}',
            Offset(rightJoin.dx + 24, center.dy - rPx - 8),
            fontSize: 9.8, pillBg: true);
        break;

    // =======================================================================
    // 5. STEPPED L-PRISM
    // =======================================================================
      case CompoundVisualKind.steppedLPrism:
        const double depthX = 68.0, depthY = -36.0;
        final double wScale = 142.0 / math.max(data.radiusOrWidth, 1.0);
        final double hScale = 132.0 / math.max(data.height1, 1.0);
        final double sc = math.min(wScale, hScale);

        final double W = data.radiusOrWidth * sc;
        final double H = data.height1 * sc;
        final double hS = data.height2 * sc;
        final double wS = data.slantOrExtra * sc;
        final double leftW = W - wS;

        final Offset o = Offset(center.dx - W / 2 - 22, center.dy + H / 2 + 16);
        final List<Offset> fPts = [
          o,
          Offset(o.dx + W, o.dy),
          Offset(o.dx + W, o.dy - hS),
          Offset(o.dx + leftW, o.dy - hS),
          Offset(o.dx + leftW, o.dy - H),
          Offset(o.dx, o.dy - H),
        ];
        final List<Offset> bPts =
        fPts.map((p) => Offset(p.dx + depthX, p.dy + depthY)).toList();

        for (int i = 0; i < fPts.length; i++) {
          final int next = (i + 1) % fPts.length;
          final Path sideP = Path()
            ..addPolygon([fPts[i], fPts[next], bPts[next], bPts[i]], true);
          canvas.drawPath(sideP, Paint()..color = bodyFill);
          canvas.drawPath(sideP, edgeP);
        }
        final Path frontP = Path()..addPolygon(fPts, true);
        canvas.drawPath(frontP, Paint()..color = capFill);
        canvas.drawPath(frontP, edgeP);

        _drawText(canvas, 'Depth = ${CompoundSolidsLogic.fmt(data.depthOrAngle)} ${data.unit}',
            Offset((fPts[1].dx + bPts[1].dx) / 2 + 36,
                (fPts[1].dy + bPts[1].dy) / 2 + 10),
            fontSize: 10.0, pillBg: true);
        break;

    // =======================================================================
    // 6. CYLINDRICAL WEDGE SLICE
    // =======================================================================
      case CompoundVisualKind.cylindricalWedge:
        const double rx = 82.0, ry = 28.0, hPx = 118.0;
        final Offset topC = Offset(center.dx - 12, center.dy - hPx / 2);
        final Offset botC = Offset(center.dx - 12, center.dy + hPx / 2);
        final double sweepRad =
            (data.depthOrAngle.clamp(25.0, 260.0)) * math.pi / 180.0;

        final Offset tA = Offset(topC.dx + rx, topC.dy);
        final Offset tB = Offset(
            topC.dx + rx * math.cos(sweepRad), topC.dy - ry * math.sin(sweepRad));
        final Offset bA = Offset(botC.dx + rx, botC.dy);
        final Offset bB = Offset(
            botC.dx + rx * math.cos(sweepRad), botC.dy - ry * math.sin(sweepRad));

        // Flat cut faces
        canvas.drawPath(Path()..addPolygon([topC, tA, bA, botC], true),
            Paint()..color = bodyFill);
        canvas.drawPath(Path()..addPolygon([topC, tB, bB, botC], true),
            Paint()..color = bodyFill);

        // Top sector
        final Rect topOval =
        Rect.fromCenter(center: topC, width: rx * 2, height: ry * 2);
        canvas.drawArc(topOval, 0, -sweepRad, true, Paint()..color = capFill);
        canvas.drawArc(topOval, 0, -sweepRad, true, edgeP);

        canvas.drawLine(topC, botC, edgeP);
        canvas.drawLine(tA, bA, edgeP);
        canvas.drawLine(tB, bB, edgeP);
        canvas.drawLine(botC, bA, edgeP);
        canvas.drawLine(botC, bB, edgeP);

        _drawText(canvas, 'r = ${CompoundSolidsLogic.fmt(data.radiusOrWidth)}',
            Offset((botC.dx + bA.dx) / 2, botC.dy + 14),
            fontSize: 10.0, pillBg: true);
        _drawText(canvas, 'h = ${CompoundSolidsLogic.fmt(data.height1)}',
            Offset(bA.dx + 24, (tA.dy + bA.dy) / 2),
            fontSize: 10.0, pillBg: true);
        _drawText(canvas, 'θ = ${CompoundSolidsLogic.fmt(data.depthOrAngle)}°',
            Offset(topC.dx + 22, topC.dy - 14),
            fontSize: 9.8, pillBg: true);
        break;

    // =======================================================================
    // 7. 2D JOINED SEMICIRCLES (Example 18 WAEC — Fig. 18.20)
    // =======================================================================
      case CompoundVisualKind.joinedSemicircles:
        const double bigR = 88.0;
        final double smallR =
        (bigR * (data.height2 / math.max(data.radiusOrWidth, 0.1)))
            .clamp(24.0, 68.0);
        final Offset bigC = Offset(center.dx - smallR * 0.4, center.dy + 18);
        final Offset smallC = Offset(bigC.dx + bigR - smallR, bigC.dy);

        // Upper bigger semicircle
        final Rect bigOval = Rect.fromCircle(center: bigC, radius: bigR);
        canvas.drawArc(bigOval, math.pi, math.pi, true, Paint()..color = capFill);
        canvas.drawArc(bigOval, math.pi, math.pi, false, edgeP);

        // Lower smaller semicircle
        final Rect smallOval = Rect.fromCircle(center: smallC, radius: smallR);
        canvas.drawArc(smallOval, 0, math.pi, true, Paint()..color = bodyFill);
        canvas.drawArc(smallOval, 0, math.pi, false, edgeP);

        canvas.drawLine(
            Offset(bigC.dx - bigR, bigC.dy), Offset(bigC.dx + bigR, bigC.dy), edgeP);

        _drawText(canvas, 'R = ${CompoundSolidsLogic.fmt(data.radiusOrWidth)} ${data.unit}',
            Offset(bigC.dx - bigR * 0.45, bigC.dy - 14),
            fontSize: 10.2, pillBg: true);
        _drawText(canvas, 'r = ${CompoundSolidsLogic.fmt(data.height2)} ${data.unit}',
            Offset(smallC.dx, smallC.dy + smallR * 0.55),
            fontSize: 10.0, pillBg: true);
        break;

    // =======================================================================
    // 8. 2D ARCH WINDOW (Rectangle + Semicircular Top — Ex. 18.4 #7 WAEC)
    // =======================================================================
      case CompoundVisualKind.archWindow:
        const double rPx = 56.0, hPx = 92.0;
        final Offset topC = Offset(center.dx, center.dy - 12);
        final Rect rectR = Rect.fromLTWH(topC.dx - rPx, topC.dy, rPx * 2, hPx);
        final Rect semiOval = Rect.fromCircle(center: topC, radius: rPx);

        canvas.drawRect(rectR, Paint()..color = bodyFill);
        canvas.drawRect(rectR, edgeP);
        canvas.drawArc(semiOval, math.pi, math.pi, true, Paint()..color = capFill);
        canvas.drawArc(semiOval, math.pi, math.pi, false, edgeP);

        _drawText(canvas, 'r = ${CompoundSolidsLogic.fmt(data.radiusOrWidth)} ${data.unit}',
            Offset(topC.dx, topC.dy - 14),
            fontSize: 10.2, pillBg: true);
        _drawText(canvas, 'h = ${CompoundSolidsLogic.fmt(data.height1)} ${data.unit}',
            Offset(rectR.right + 28, rectR.center.dy),
            fontSize: 10.2, pillBg: true);
        break;

    // =======================================================================
    // 9. 2D SQUARE MINUS CIRCLE / SECTOR CUT-OUT (Rev. Ex. 18 #7 & #15)
    // =======================================================================
      case CompoundVisualKind.squareCutOut:
        const double sqPx = 164.0;
        final Rect sqR = Rect.fromCenter(center: center, width: sqPx, height: sqPx);
        final double rPx =
        (sqPx * 0.5 * (data.height2 / math.max(data.radiusOrWidth * 0.5, 0.1)))
            .clamp(28.0, sqPx * 0.48);

        canvas.drawRect(sqR, Paint()..color = bodyFill);
        canvas.drawRect(sqR, edgeP);

        final double sweepRad = data.depthOrAngle * math.pi / 180.0;
        final Rect cutOval = Rect.fromCircle(center: center, radius: rPx);
        canvas.drawArc(
          cutOval,
          0,
          -sweepRad,
          sweepRad < 6.28,
          Paint()
            ..color = const Color(0xFFFBFCFF)
            ..style = PaintingStyle.fill,
        );
        canvas.drawArc(cutOval, 0, -sweepRad, sweepRad < 6.28, edgeP);

        _drawText(canvas, 's = ${CompoundSolidsLogic.fmt(data.radiusOrWidth)} ${data.unit}',
            Offset(sqR.center.dx, sqR.bottom + 14),
            fontSize: 10.2, pillBg: true);
        _drawText(canvas, 'r = ${CompoundSolidsLogic.fmt(data.height2)} ${data.unit}',
            Offset(center.dx, center.dy + 12),
            fontSize: 10.0, pillBg: true);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _CompoundSolidPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}