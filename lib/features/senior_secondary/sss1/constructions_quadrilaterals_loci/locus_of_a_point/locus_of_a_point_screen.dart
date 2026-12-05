import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'locus_of_a_point_logic.dart';
import 'locus_of_a_point_models.dart';

class LocusOfAPointScreen extends StatefulWidget {
  const LocusOfAPointScreen({super.key});

  @override
  State<LocusOfAPointScreen> createState() => _LocusOfAPointScreenState();
}

class _LocusOfAPointScreenState extends State<LocusOfAPointScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Locus Builder
  int _locusMode = 0; // 0: Mode A (5 Core Loci Explorer), 1: Mode B (WAEC Combined Workbench)

  // Mode A state
  int _coreLocusType = 0; // 0..4

  // Mode B state
  int _baseShapeType = 0; // 0: Triangle, 1: Ratio Segment, 2: Parallelogram/Trapezium
  int _baseSubType = 0; // Tri: 0=SAS,1=ASA,2=SSS; Quad: 0=Parallelogram,1=Trapezium
  bool _useScale = false;

  // Stackable Locus Layers (Mode B)
  bool _enableL1 = true;
  int _l1SideIndex = 0;

  bool _enableL2 = true;
  bool _l2IsPerpBisector = false;
  int _l2TargetIndex = 0;

  bool _enableL3 = false;
  int _l3Type = 0; // 0=Fixed Radius Circle, 1=90° Diameter Circle, 2=Circumcircle
  int _l3TargetIndex = 0;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _labelsCtrl = TextEditingController();
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();
  final TextEditingController _p4Ctrl = TextEditingController();
  final TextEditingController _realUnitCtrl = TextEditingController();
  final TextEditingController _scaleCtrl = TextEditingController();
  final TextEditingController _l3RadiusCtrl = TextEditingController();

  LocusResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _labelsCtrl.dispose();
    _p1Ctrl.dispose();
    _p2Ctrl.dispose();
    _p3Ctrl.dispose();
    _p4Ctrl.dispose();
    _realUnitCtrl.dispose();
    _scaleCtrl.dispose();
    _l3RadiusCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _labelsCtrl.clear();
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _p4Ctrl.clear();
    _realUnitCtrl.clear();
    _scaleCtrl.clear();
    _l3RadiusCtrl.clear();
    _useScale = false;
  }

  void _applyPreset(LocusPreset p) {
    setState(() {
      _locusMode = p.locusMode;
      _coreLocusType = p.coreLocusType;
      _baseShapeType = p.baseShapeType;
      _baseSubType = p.baseSubType;
      _labelsCtrl.text = p.labels;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
      _p4Ctrl.text = p.p4;
      _useScale = p.useScale;
      _realUnitCtrl.text = p.useScale ? p.realUnit : '';
      _scaleCtrl.text = p.useScale ? p.scaleCmPerReal : '';
      _enableL1 = p.enableL1;
      _l1SideIndex = p.l1SideIndex;
      _enableL2 = p.enableL2;
      _l2IsPerpBisector = p.l2IsPerpBisector;
      _l2TargetIndex = p.l2TargetIndex;
      _enableL3 = p.enableL3;
      _l3Type = p.l3Type;
      _l3TargetIndex = p.l3TargetIndex;
      _l3RadiusCtrl.text = p.l3Radius;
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
            'Please enter a locus question or upload an image.',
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
      // Replace with your project's Gemini API key or environment configuration.
      const String apiKey = String.fromEnvironment(
        'GEMINI_API_KEY',
        defaultValue: 'AQ.Ab8RN6KkjCtOzLWqngmHJauciZcFBcOm0yrBvlw5O_-NEU_A9w',
      );
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: apiKey);

      final promptText = '''
      You are a strict JSON extractor for SS1 Locus of a Point & Combined WAEC Loci.
      - locusMode: 0 (Single fundamental locus) or 1 (Combined WAEC loci on a base figure).
      - If locusMode=0: coreLocusType: 0 (circle radius p1), 1 (parallel lines: length p1, dist p2), 2 (perp bisector: length p1), 3 (angle bisector: arm p1, angle p2), 4 (90° diameter circle: diameter p1).
      - If locusMode=1:
        * baseShapeType: 0 (Triangle: baseSubType 0=SAS [base,left,ang], 1=ASA [base,angL,angR], 2=SSS [base,left,right]), 1 (Ratio Segment [len,m,n]), 2 (Quad: baseSubType 0=Parallelogram [a,b,ang], 1=Trapezium [a,b,ang,top]).
        * enableL1 (bool, perp bisector), l1SideIndex (0..2).
        * enableL2 (bool, angle bisector or 2nd perp bisector if l2IsPerpBisector=true), l2TargetIndex (0..2).
        * enableL3 (bool, circle), l3Type (0=fixed radius l3Radius around vertex l3TargetIndex, 1=90° diameter circle on side l3TargetIndex, 2=circumcircle).
        * useScale (bool), realUnit ("km"/"m"), scaleCmPerReal (e.g. "0.5").

      Return ONLY valid JSON:
      {"locusMode": 1, "coreLocusType": 0, "baseShapeType": 0, "baseSubType": 0, "labels": "Q,P,R", "p1": "7", "p2": "6", "p3": "60", "p4": "", "useScale": false, "realUnit": "km", "scaleCmPerReal": "1", "enableL1": true, "l1SideIndex": 0, "enableL2": true, "l2IsPerpBisector": false, "l2TargetIndex": 0, "enableL3": true, "l3Type": 1, "l3TargetIndex": 0, "l3Radius": ""}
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
        _locusMode = ((jsonMap['locusMode'] as num?)?.toInt() ?? 1).clamp(0, 1);
        _coreLocusType = ((jsonMap['coreLocusType'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _baseShapeType = ((jsonMap['baseShapeType'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _baseSubType = ((jsonMap['baseSubType'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _labelsCtrl.text = (jsonMap['labels'] ?? '').toString();
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _p4Ctrl.text = (jsonMap['p4'] ?? '').toString();
        _useScale = jsonMap['useScale'] == true;
        _realUnitCtrl.text = (jsonMap['realUnit'] ?? 'km').toString();
        _scaleCtrl.text = (jsonMap['scaleCmPerReal'] ?? '1').toString();
        _enableL1 = jsonMap['enableL1'] != false;
        _l1SideIndex = ((jsonMap['l1SideIndex'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _enableL2 = jsonMap['enableL2'] == true;
        _l2IsPerpBisector = jsonMap['l2IsPerpBisector'] == true;
        _l2TargetIndex = ((jsonMap['l2TargetIndex'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _enableL3 = jsonMap['enableL3'] == true;
        _l3Type = ((jsonMap['l3Type'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _l3TargetIndex = ((jsonMap['l3TargetIndex'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _l3RadiusCtrl.text = (jsonMap['l3Radius'] ?? '').toString();
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please tap a Locus Card or 1-tap preset in the Visual Builder.',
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
    final res = LocusOfAPointLogic.solve(
      locusMode: _locusMode,
      coreLocusType: _coreLocusType,
      baseShapeType: _baseShapeType,
      baseSubType: _baseSubType,
      labelsRaw: _labelsCtrl.text,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      p4Raw: _p4Ctrl.text,
      useScale: _useScale,
      realUnitRaw: _realUnitCtrl.text,
      scaleCmPerRealRaw: _scaleCtrl.text,
      enableL1: _enableL1,
      l1SideIndex: _l1SideIndex,
      enableL2: _enableL2,
      l2IsPerpBisector: _l2IsPerpBisector,
      l2TargetIndex: _l2TargetIndex,
      enableL3: _enableL3,
      l3Type: _l3Type,
      l3TargetIndex: _l3TargetIndex,
      l3RadiusRaw: _l3RadiusCtrl.text,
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

  List<String> _previewLetters(List<String> defaults) {
    final parts = _labelsCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return List.generate(
      defaults.length,
          (i) => i < parts.length ? parts[i][0].toUpperCase() : defaults[i],
    );
  }

  String _buildLivePreviewLaTeX() {
    String s(TextEditingController c) =>
        c.text.trim().isEmpty ? '\\square' : c.text.trim();

    if (_locusMode == 0) {
      switch (_coreLocusType) {
        case 0:
          final v = _previewLetters(['O']);
          return '\\text{Circle: Centre } ${v[0]}, \\; r = ${s(_p1Ctrl)}\\text{ cm}';
        case 1:
          final v = _previewLetters(['A', 'B']);
          return '\\text{Parallel Pair: } d = ${s(_p2Ctrl)}\\text{ cm from } \\overline{${v[0]}${v[1]}} (${s(_p1Ctrl)}\\text{ cm})';
        case 2:
          final v = _previewLetters(['A', 'B']);
          return '\\text{Perp. Bisector of } \\overline{${v[0]}${v[1]}} \\; (|${v[0]}${v[1]}|=${s(_p1Ctrl)}\\text{ cm})';
        case 3:
          final v = _previewLetters(['A', 'B', 'C']);
          return '\\text{Angle Bisector of } \\angle ${v[1]}${v[0]}${v[2]} = ${s(_p2Ctrl)}^\\circ';
        default:
          final v = _previewLetters(['P', 'Q']);
          return '\\text{Thales } 90^\\circ \\text{ Circle: Diameter } \\overline{${v[0]}${v[1]}} = ${s(_p1Ctrl)}\\text{ cm}';
      }
    }

    final List<String> layers = [];
    if (_enableL1) layers.add('l_1');
    if (_enableL2) layers.add('l_2');
    if (_enableL3) layers.add('l_3');
    final String layerStr = layers.isEmpty ? '\\text{None}' : layers.join(', \\; ');
    final String u = _useScale && _realUnitCtrl.text.trim().isNotEmpty
        ? _realUnitCtrl.text.trim()
        : 'cm';

    if (_baseShapeType == 0) {
      final v = _previewLetters(['A', 'B', 'C']);
      return '\\triangle ${v[0]}${v[1]}${v[2]} \\; (${s(_p1Ctrl)}, ${s(_p2Ctrl)}, ${s(_p3Ctrl)}\\text{ $u}) \\; + \\; \\text{Loci: } $layerStr';
    } else if (_baseShapeType == 1) {
      final v = _previewLetters(['A', 'B']);
      return '\\overline{${v[0]}${v[1]}}=${s(_p1Ctrl)}\\text{ $u} \\; (${s(_p2Ctrl)}:${s(_p3Ctrl)}) \\; + \\; \\text{Loci: } $layerStr';
    } else {
      final v = _previewLetters(['P', 'Q', 'R', 'S']);
      return '\\text{Quad } ${v.join()} \\; (${s(_p1Ctrl)}, ${s(_p2Ctrl)}, ${s(_p3Ctrl)}^\\circ) \\; + \\; \\text{Loci: } $layerStr';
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
    const presets = LocusOfAPointLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 Core Loci & WAEC Combined Examples (1-Tap):",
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
                    p.locusMode == 0
                        ? Icons.radio_button_checked_rounded
                        : Icons.layers_rounded,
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

  Widget _buildModeSwitcher() {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() {
                _locusMode = 0;
                _clearFields();
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
              decoration: BoxDecoration(
                color: _locusMode == 0 ? Colors.deepPurple : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _locusMode == 0
                      ? Colors.deepPurple
                      : Colors.deepPurple.shade200,
                  width: _locusMode == 0 ? 2.2 : 1.4,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'Mode A: 5 Core Loci',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: _locusMode == 0
                          ? Colors.amberAccent
                          : Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Learn Each Golden Locus',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: _locusMode == 0
                          ? Colors.white
                          : Colors.deepPurple.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() {
                _locusMode = 1;
                _clearFields();
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
              decoration: BoxDecoration(
                color: _locusMode == 1 ? Colors.deepPurple : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _locusMode == 1
                      ? Colors.deepPurple
                      : Colors.deepPurple.shade200,
                  width: _locusMode == 1 ? 2.2 : 1.4,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'Mode B: WAEC Workbench',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: _locusMode == 1
                          ? Colors.amberAccent
                          : Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Base Shape + 1–3 Loci',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: _locusMode == 1
                          ? Colors.white
                          : Colors.deepPurple.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCoreLocusCards() {
    const List<({int id, String title, String sub})> cards = [
      (id: 0, title: '1. Circle', sub: 'Dist r From\nPoint O'),
      (id: 1, title: '2. Parallels', sub: 'Dist d From\nLine AB'),
      (id: 2, title: '3. Perp. Bis.', sub: 'Equidistant\nFrom A & B'),
      (id: 3, title: '4. ∠ Bisector', sub: 'Equidistant\nFrom 2 Lines'),
      (id: 4, title: '5. Thales 90°', sub: 'Segment PQ\nSubtends 90°'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: cards.map((c) {
          final bool sel = _coreLocusType == c.id;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                setState(() {
                  _coreLocusType = c.id;
                  _clearFields();
                });
              },
              child: Container(
                width: 118,
                padding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                decoration: BoxDecoration(
                  color: sel ? Colors.teal.shade700 : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: sel
                        ? Colors.teal.shade700
                        : Colors.deepPurple.shade200,
                    width: sel ? 2.2 : 1.4,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      c.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.amberAccent : Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      c.sub,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: sel ? Colors.white : Colors.deepPurple.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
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
            label: 'Live Locus Construction Plan:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Includes Locus Translation Dictionary + Colour-Coded Layers + Exact Intersection Solver!',
          ),
          const SizedBox(height: 12),

          if (_locusMode == 0) ...[
            _buildSectionTitle("1. Pick One of the 5 Golden Loci:"),
            const SizedBox(height: 8),
            _buildCoreLocusCards(),
            const SizedBox(height: 12),
            _buildSectionTitle("2. Enter Labels (Optional) & Measurements:"),
            const SizedBox(height: 8),
            slot(
              _labelsCtrl,
              'Point Letters (Optional)',
              _coreLocusType == 0
                  ? 'e.g. O'
                  : (_coreLocusType == 3 ? 'e.g. A,B,C' : 'e.g. A,B'),
              kb: TextInputType.text,
            ),
            const SizedBox(height: 10),
            if (_coreLocusType == 0)
              slot(_p1Ctrl, 'Fixed Distance Radius r (cm)', 'e.g. 4')
            else if (_coreLocusType == 1)
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Line Length (cm)', 'e.g. 7')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Distance d (cm)', 'e.g. 2.5')),
                ],
              )
            else if (_coreLocusType == 2)
                slot(_p1Ctrl, 'Distance Between Points (cm)', 'e.g. 6')
              else if (_coreLocusType == 3)
                  Row(
                    children: [
                      Expanded(child: slot(_p1Ctrl, 'Arm Length (cm)', 'e.g. 6')),
                      const SizedBox(width: 8),
                      Expanded(child: slot(_p2Ctrl, 'Angle (°)', 'e.g. 60')),
                    ],
                  )
                else
                  slot(_p1Ctrl, 'Diameter Segment Length (cm)', 'e.g. 6'),
          ] else ...[
            // MODE B: WAEC COMBINED LOCI WORKBENCH
            _buildSectionTitle("1. Choose Base Figure:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: const [
                (id: 0, label: 'Triangle (SAS/ASA/SSS)'),
                (id: 1, label: 'Segment + Ratio m:n'),
                (id: 2, label: 'Parallelogram / Trapezium'),
              ].map((b) {
                final bool sel = _baseShapeType == b.id;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    b.label,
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
                    setState(() {
                      _baseShapeType = b.id;
                      _baseSubType = 0;
                      _clearFields();
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 8),

            if (_baseShapeType == 0) ...[
              Wrap(
                spacing: 8,
                children: const [
                  (id: 0, label: 'SAS'),
                  (id: 1, label: 'ASA'),
                  (id: 2, label: 'SSS'),
                ].map((st) {
                  final bool sel = _baseSubType == st.id;
                  return ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      st.label,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.teal.shade800,
                      ),
                    ),
                    selected: sel,
                    selectedColor: Colors.teal.shade700,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _baseSubType = st.id),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
            ] else if (_baseShapeType == 2) ...[
              Wrap(
                spacing: 8,
                children: const [
                  (id: 0, label: 'Parallelogram'),
                  (id: 1, label: 'Trapezium'),
                ].map((st) {
                  final bool sel = _baseSubType == st.id;
                  return ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      st.label,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.teal.shade800,
                      ),
                    ),
                    selected: sel,
                    selectedColor: Colors.teal.shade700,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _baseSubType = st.id),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
            ],

            slot(
              _labelsCtrl,
              'Vertex Letters (Optional)',
              _baseShapeType == 0
                  ? 'e.g. X,Y,Z or Q,P,R'
                  : (_baseShapeType == 1 ? 'e.g. A,B' : 'e.g. P,Q,R,S'),
              kb: TextInputType.text,
            ),
            const SizedBox(height: 8),

            if (_baseShapeType == 0) ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Base', 'e.g. 7')),
                  const SizedBox(width: 6),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      _baseSubType == 1 ? 'Left ∠ (°)' : 'Left Side',
                      _baseSubType == 1 ? 'e.g. 60' : 'e.g. 6',
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: slot(
                      _p3Ctrl,
                      _baseSubType == 2
                          ? 'Right Side'
                          : (_baseSubType == 1 ? 'Right ∠ (°)' : 'Angle (°)'),
                      _baseSubType == 2 ? 'e.g. 5' : 'e.g. 60',
                    ),
                  ),
                ],
              ),
            ] else if (_baseShapeType == 1) ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Segment |AB|', 'e.g. 10.2')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'Ratio m', 'e.g. 2')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Ratio n', 'e.g. 3')),
                ],
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Base a', 'e.g. 7')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'Slant b', 'e.g. 5')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Angle (°)', 'e.g. 120')),
                ],
              ),
              if (_baseSubType == 1) ...[
                const SizedBox(height: 8),
                slot(_p4Ctrl, 'Top Parallel Side (cm)', 'e.g. 4'),
              ],
            ],

            const SizedBox(height: 6),
            Row(
              children: [
                Checkbox(
                  value: _useScale,
                  activeColor: Colors.deepPurple,
                  onChanged: (val) => setState(() => _useScale = val ?? false),
                ),
                const Expanded(
                  child: Text(
                    'Use Scale Drawing (e.g. 1 km = 0.5 cm for Three Towns!)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
              ],
            ),
            if (_useScale) ...[
              Row(
                children: [
                  Expanded(
                    child: slot(_realUnitCtrl, 'Real Unit', 'km',
                        kb: TextInputType.text),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: slot(_scaleCtrl, 'cm per 1 real unit', 'e.g. 0.5'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],

            const Divider(height: 22),
            _buildSectionTitle("2. Stack Colour-Coded Locus Layers (l₁, l₂, l₃):"),
            const SizedBox(height: 8),

            // --- LOCUS l1 (Purple Dashed: Perp. Bisector) ---
            _buildLocusLayerBox(
              title: 'Locus l₁ (Purple Dashed): Perpendicular Bisector',
              accent: Colors.deepPurple,
              enabled: _enableL1,
              onToggle: (v) => setState(() => _enableL1 = v),
              child: Wrap(
                spacing: 6,
                children: [
                  (id: 0, l: _baseShapeType == 1 ? 'Whole Segment AB' : 'Base Side'),
                  (id: 1, l: _baseShapeType == 1 ? 'Right Part QB' : 'Left Side'),
                  (id: 2, l: _baseShapeType == 1 ? 'Left Part AQ' : 'Right Side'),
                ].map((o) {
                  final sel = _l1SideIndex == o.id;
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
                    onSelected: (_) => setState(() => _l1SideIndex = o.id),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),

            // --- LOCUS l2 (Teal Dashed: Angle Bisector or 2nd PB) ---
            _buildLocusLayerBox(
              title: 'Locus l₂ (Teal Dashed): Angle Bisector / 2nd Perp. Bisector',
              accent: Colors.teal.shade700,
              enabled: _enableL2,
              onToggle: (v) => setState(() => _enableL2 = v),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_baseShapeType != 1)
                    Wrap(
                      spacing: 6,
                      children: [
                        ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            'Angle Bisector',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: !_l2IsPerpBisector
                                  ? Colors.white
                                  : Colors.teal.shade800,
                            ),
                          ),
                          selected: !_l2IsPerpBisector,
                          selectedColor: Colors.teal.shade700,
                          backgroundColor: Colors.white,
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => _l2IsPerpBisector = false),
                        ),
                        ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            '2nd Perp. Bisector (Circumcentre)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _l2IsPerpBisector
                                  ? Colors.white
                                  : Colors.teal.shade800,
                            ),
                          ),
                          selected: _l2IsPerpBisector,
                          selectedColor: Colors.teal.shade700,
                          backgroundColor: Colors.white,
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => _l2IsPerpBisector = true),
                        ),
                      ],
                    ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: [
                      (id: 0, l: _l2IsPerpBisector ? 'Base Side' : '1st Vertex'),
                      (id: 1, l: _l2IsPerpBisector ? 'Left Side' : '2nd Vertex'),
                      (id: 2, l: _l2IsPerpBisector ? 'Right Side' : '3rd Vertex'),
                    ].map((o) {
                      final sel = _l2TargetIndex == o.id;
                      return ChoiceChip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          o.l,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: sel ? Colors.white : Colors.teal.shade800,
                          ),
                        ),
                        selected: sel,
                        selectedColor: Colors.teal.shade700,
                        backgroundColor: Colors.white,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _l2TargetIndex = o.id),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // --- LOCUS l3 (Orange Circle: Fixed Radius / Thales 90° / Circumcircle) ---
            _buildLocusLayerBox(
              title: 'Locus l₃ (Orange Circle): Fixed Radius / Thales 90° / Circumcircle',
              accent: Colors.deepOrange.shade700,
              enabled: _enableL3,
              onToggle: (v) => setState(() => _enableL3 = v),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: const [
                      (id: 0, l: 'Fixed Radius r'),
                      (id: 1, l: '90°-Subtended Diameter'),
                      (id: 2, l: 'Circumcircle'),
                    ].map((o) {
                      final sel = _l3Type == o.id;
                      return ChoiceChip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          o.l,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color:
                            sel ? Colors.white : Colors.deepOrange.shade900,
                          ),
                        ),
                        selected: sel,
                        selectedColor: Colors.deepOrange.shade700,
                        backgroundColor: Colors.white,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _l3Type = o.id),
                      );
                    }).toList(),
                  ),
                  if (_l3Type == 0) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: [
                        (id: 0, l: 'Centre: 1st Point'),
                        (id: 1, l: 'Centre: 2nd Point'),
                        (id: 2, l: _baseShapeType == 1 ? 'Centre: Div Point Q' : 'Centre: 3rd Point'),
                      ].map((o) {
                        final sel = _l3TargetIndex == o.id;
                        return ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            o.l,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: sel
                                  ? Colors.white
                                  : Colors.deepOrange.shade900,
                            ),
                          ),
                          selected: sel,
                          selectedColor: Colors.deepOrange.shade700,
                          backgroundColor: Colors.white,
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => _l3TargetIndex = o.id),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    slot(
                      _l3RadiusCtrl,
                      _useScale ? 'Circle Radius (Real Units)' : 'Circle Radius r (cm)',
                      'e.g. 4',
                    ),
                  ] else if (_l3Type == 1) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: const [
                        (id: 0, l: 'Diameter: Base Side'),
                        (id: 1, l: 'Diameter: Left Side'),
                        (id: 2, l: 'Diameter: Right Side'),
                      ].map((o) {
                        final sel = _l3TargetIndex == o.id;
                        return ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            o.l,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: sel
                                  ? Colors.white
                                  : Colors.deepOrange.shade900,
                            ),
                          ),
                          selected: sel,
                          selectedColor: Colors.deepOrange.shade700,
                          backgroundColor: Colors.white,
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => _l3TargetIndex = o.id),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLocusLayerBox({
    required String title,
    required Color accent,
    required bool enabled,
    required ValueChanged<bool> onToggle,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: enabled ? Colors.white : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: enabled ? accent : Colors.grey.shade300,
          width: enabled ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Switch(
                value: enabled,
                activeThumbColor: accent,
                onChanged: onToggle,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: enabled ? accent : Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
          if (enabled) ...[
            const SizedBox(height: 6),
            child,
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
                  "🧭 Locus Builder",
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
                    "Snap a photo or type any WAEC Locus question (equidistant from points/lines, constant distance, subtends 90°, or circumcircle)!",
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
              labelText: "Locus Construction Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Construct ΔQPR with |QP|=7 cm, |QR|=6 cm, ∠PQR=60°. Construct l₁ equidistant from Q and P, l₂ equidistant from QP and QR, and l₃ where QP subtends 90°. Measure |XY|.",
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
                "Extract & Launch Locus Playback",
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
          _buildModeSwitcher(),
          const SizedBox(height: 14),
          _buildVisualInputs(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: const Icon(Icons.explore_rounded, color: Colors.white),
            label: const Text(
              "Construct Locus Step-by-Step",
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

  Widget _buildPlaybackControlBar(LocusResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final LocusConstStep activeInfo =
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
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
                Icon(
                  Icons.handyman_rounded,
                  size: 16,
                  color: Colors.orange.shade800,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildRichMathText(
                    _showAllSteps
                        ? '**Complete Locus Board Shown!** Tap **Step 1** or **Next** to replay every locus layer one step at a time.'
                        : '**Tool: ${activeInfo.toolUsed}** — ${activeInfo.title}',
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
      LocusCanvasData cd,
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
                fontSize: 12.5,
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
                  painter: _LocusConstructionPainter(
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

    final LocusCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    const double canvasHeight = 540.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 28),
        if (_result!.decodedDictionary.isNotEmpty) ...[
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
                    Icon(
                      Icons.menu_book_rounded,
                      color: Colors.orange.shade800,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Locus Translation Dictionary (Plain English → Geometry)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.orange.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final entry in _result!.decodedDictionary)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5.0),
                    child: _buildRichMathText(
                      '• **"${entry.clue}"** → **${entry.meaning}**',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade900,
                        height: 1.4,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 22),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Locus Construction Board:",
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
        const SizedBox(height: 32),
        const Text(
          "2. Verified Intersections & Exam Measurements:",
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
          "3. Exam-Ready Construction Protocol:",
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
          "4. Step-by-Step Locus Guide (Tap Any Step to Preview on Board!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((LocusConstStep st) {
          final bool isActive =
              !_showAllSteps && _playbackStep == st.stepNumber;
          final List<String> mathLines = st.mathLinesLaTeX
              .map((String l) => l.trim())
              .where((String l) => l.isNotEmpty)
              .toList();

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            elevation: isActive ? 3 : 1,
            color: st.isDictionaryStep ? Colors.amber.shade50 : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isActive
                    ? Colors.deepOrange
                    : (st.isDictionaryStep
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
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                leading: CircleAvatar(
                  backgroundColor: isActive
                      ? Colors.deepOrange
                      : (st.isDictionaryStep
                      ? Colors.orange.shade700
                      : Colors.deepPurple.shade100),
                  foregroundColor: (isActive || st.isDictionaryStep)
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
                        horizontal: 8,
                        vertical: 2,
                      ),
                      margin: const EdgeInsets.only(bottom: 4),
                      decoration: BoxDecoration(
                        color: st.isDictionaryStep
                            ? Colors.orange.shade200
                            : Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        st.isDictionaryStep
                            ? '📖 ${st.toolUsed}'
                            : '🛠️ Tool: ${st.toolUsed}',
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
          'Locus of a Point',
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

/// Exact Euclidean Locus Construction CustomPainter with Colour-Coded Loci!
/// Preserves strict 1:1 uniform aspect ratio so every circle is perfectly round,
/// every right angle is 90°, and every intersection pin lands to sub-pixel precision.
class _LocusConstructionPainter extends CustomPainter {
  final LocusCanvasData data;
  final int visibleUpToStep;
  final int highlightStep;

  const _LocusConstructionPainter({
    required this.data,
    required this.visibleUpToStep,
    required this.highlightStep,
  });

  Color _colorForRole(LocusLayerRole role, bool isActive) {
    if (isActive) return Colors.deepOrange;
    switch (role) {
      case LocusLayerRole.baseShape:
        return Colors.red.shade700;
      case LocusLayerRole.guideline:
        return Colors.blueGrey.shade300;
      case LocusLayerRole.locus1Purple:
        return Colors.deepPurple.shade600;
      case LocusLayerRole.locus2Teal:
        return Colors.teal.shade700;
      case LocusLayerRole.locus3Orange:
        return Colors.orange.shade800;
      case LocusLayerRole.targetMeasurement:
        return Colors.green.shade700;
    }
  }

  void _drawDashed(Canvas canvas, Offset a, Offset b, Paint p) {
    final double d = (b - a).distance;
    if (d <= 0) return;
    final Offset dir = (b - a) / d;
    for (double t = 0; t < d; t += 9) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + 5.5, d), p);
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
        Paint()..color = bgCol ?? const Color.fromRGBO(255, 255, 255, 0.92),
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

    // 2. Fixed world bounding box across ALL steps (no viewport jumps!)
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
    for (final seg in data.segments) {
      include(seg.x1, seg.y1);
      include(seg.x2, seg.y2);
    }
    for (final arc in data.arcs) {
      if (arc.isFullCircle) {
        include(arc.cx - arc.radius, arc.cy - arc.radius);
        include(arc.cx + arc.radius, arc.cy + arc.radius);
      } else {
        for (int i = 0; i <= 8; i++) {
          final double a = arc.startAngleRad + arc.sweepAngleRad * i / 8.0;
          include(
            arc.cx + arc.radius * math.cos(a),
            arc.cy + arc.radius * math.sin(a),
          );
        }
      }
    }

    if (!minX.isFinite) return;
    final double wSpan = math.max(maxX - minX, 2.0);
    final double hSpan = math.max(maxY - minY, 2.0);
    const double pad = 42.0;

    final double scale =
    math.min((size.width - pad * 2) / wSpan, (size.height - pad * 2) / hSpan);
    final double midX = (minX + maxX) / 2;
    final double midY = (minY + maxY) / 2;

    Offset toCanvas(double wx, double wy) => Offset(
      size.width / 2 + (wx - midX) * scale,
      size.height / 2 - (wy - midY) * scale,
    );

    // 3. Draw Compass Arcs & Full Locus Circles
    for (final arc in data.arcs) {
      if (arc.stepIndex > visibleUpToStep) continue;
      final bool isActive = arc.stepIndex == highlightStep;
      final Offset c = toCanvas(arc.cx, arc.cy);
      final double rPx = arc.radius * scale;
      final Rect oval = Rect.fromCircle(center: c, radius: rPx);

      final Paint ap = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = arc.isFullCircle
            ? (isActive ? 2.8 : 2.3)
            : (arc.isAngleMarker ? 2.0 : (isActive ? 2.4 : 1.3))
        ..color = arc.isAngleMarker
            ? Colors.green.shade700
            : (arc.isFullCircle
            ? _colorForRole(arc.role, isActive)
            : (isActive ? Colors.deepOrange : Colors.blueGrey.shade400));

      if (arc.isFullCircle) {
        canvas.drawCircle(c, rPx, ap);
      } else {
        canvas.drawArc(oval, -arc.startAngleRad, -arc.sweepAngleRad, false, ap);
      }

      if (arc.label.isNotEmpty) {
        final double midA = arc.startAngleRad + arc.sweepAngleRad / 2;
        final Offset lblPos = toCanvas(
          arc.cx + (arc.radius + 0.45) * math.cos(midA),
          arc.cy + (arc.radius + 0.45) * math.sin(midA),
        );
        _drawText(
          canvas,
          arc.label,
          lblPos,
          fontSize: 10.5,
          color: Colors.green.shade900,
        );
      }
    }

    // 4. Draw Right-Angle Markers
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

    // 5. Draw Segments, Base Sides, Colour-Coded Loci & Target Measurements
    for (final seg in data.segments) {
      if (seg.stepIndex > visibleUpToStep) continue;
      final bool isActive = seg.stepIndex == highlightStep;
      final Offset p1 = toCanvas(seg.x1, seg.y1);
      final Offset p2 = toCanvas(seg.x2, seg.y2);

      final Color col = _colorForRole(seg.role, isActive);
      final double sw = seg.role == LocusLayerRole.baseShape
          ? 2.8
          : (seg.role == LocusLayerRole.targetMeasurement
          ? 2.7
          : (seg.role == LocusLayerRole.guideline
          ? 1.4
          : (isActive ? 2.8 : 2.2)));

      final Paint sp = Paint()
        ..color = col
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.round;

      if (seg.isDashed) {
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

      if (seg.arrowEnd) drawArrowAt(p2, segAng);
      if (seg.arrowStart) drawArrowAt(p1, segAng + math.pi);

      if (seg.parallelChevrons > 0) {
        const double hl = 7.5;
        final double ux = math.cos(segAng);
        final double uy = math.sin(segAng);
        for (int c = 0; c < seg.parallelChevrons; c++) {
          final double shift = (c - (seg.parallelChevrons - 1) / 2.0) * 7.0;
          final Offset base = Offset(mid.dx + ux * shift, mid.dy + uy * shift);
          canvas.drawLine(
            base,
            Offset(base.dx - hl * math.cos(segAng - 0.52),
                base.dy - hl * math.sin(segAng - 0.52)),
            sp,
          );
          canvas.drawLine(
            base,
            Offset(base.dx - hl * math.cos(segAng + 0.52),
                base.dy - hl * math.sin(segAng + 0.52)),
            sp,
          );
        }
      }

      if (seg.midLabel.isNotEmpty) {
        _drawText(
          canvas,
          seg.midLabel,
          Offset(mid.dx, mid.dy - 13),
          fontSize: 10.2,
          color: col,
          pillBg: true,
        );
      }
    }

    // 6. Draw Points & Glowing Green Exam Intersection Pins!
    for (final pt in data.points) {
      if (pt.stepIndex > visibleUpToStep) continue;
      final bool isActive = pt.stepIndex == highlightStep;
      final Offset c = toCanvas(pt.x, pt.y);

      if (pt.showTick) {
        canvas.drawLine(
          Offset(c.dx, c.dy - 6),
          Offset(c.dx, c.dy + 6),
          Paint()
            ..color = Colors.deepPurple.shade800
            ..strokeWidth = 2.0,
        );
      }

      if (pt.isIntersectionPin) {
        canvas.drawCircle(
          c,
          10.5,
          Paint()..color = const Color.fromRGBO(46, 125, 50, 0.22),
        );
        canvas.drawCircle(
          c,
          5.4,
          Paint()..color = Colors.green.shade700,
        );
        canvas.drawCircle(
          c,
          2.2,
          Paint()..color = Colors.white,
        );
      } else {
        canvas.drawCircle(
          c,
          isActive ? 4.6 : 3.4,
          Paint()
            ..color =
            isActive ? Colors.deepOrange : Colors.deepPurple.shade900,
        );
      }

      _drawText(
        canvas,
        pt.label,
        Offset(c.dx + pt.labelDx, c.dy + pt.labelDy),
        fontSize: pt.isIntersectionPin ? 12.5 : 11.8,
        color: pt.isIntersectionPin
            ? Colors.green.shade900
            : (isActive ? Colors.deepOrange.shade900 : Colors.red.shade800),
        pillBg: pt.isIntersectionPin,
        bgCol: pt.isIntersectionPin ? Colors.green.shade50 : null,
      );
    }

    // 7. Draw Active Compass Pin Indicator (only during step-by-step playback!)
    if (highlightStep != -1) {
      for (final pin in data.compassPins) {
        if (pin.stepIndex != highlightStep) continue;
        final Offset c = toCanvas(pin.x, pin.y);
        canvas.drawCircle(
          c,
          12.0,
          Paint()..color = const Color.fromRGBO(255, 152, 0, 0.25),
        );
        canvas.drawCircle(
          c,
          6.0,
          Paint()
            ..color = Colors.deepOrange
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        _drawText(
          canvas,
          '📍 ${pin.pinLabel}',
          Offset(
            c.dx.clamp(96.0, size.width - 96.0),
            (c.dy - 26).clamp(18.0, size.height - 18.0),
          ),
          fontSize: 10.5,
          color: Colors.deepOrange.shade900,
          pillBg: true,
          bgCol: Colors.amber.shade100,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LocusConstructionPainter oldDelegate) => true;
}