import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'basic_constructions_logic.dart';
import 'basic_constructions_models.dart';

class BasicConstructionsScreen extends StatefulWidget {
  const BasicConstructionsScreen({super.key});

  @override
  State<BasicConstructionsScreen> createState() =>
      _BasicConstructionsScreenState();
}

class _BasicConstructionsScreenState extends State<BasicConstructionsScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Builder
  int _shapeType = 5;
  // 0: Line Segment
  // 1: Parallel Lines
  // 2: Perpendicular Lines
  // 3: Bisect Any Angle
  // 4: Copy Equivalent Angle
  // 5: Special & Compound Angles

  String _parallelMode = 'transversal'; // 'transversal' or 'distance'
  String _perpMode = 'bisector'; // 'bisector', 'outside', 'on_line'
  String _selectedSpecialAngle = ''; // Empty on launch so student picks or taps a preset!

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();
  final TextEditingController _labelsCtrl = TextEditingController();

  BasicConstResult? _result;
  int _playbackStep = 1; // 1..totalSteps
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _p1Ctrl.dispose();
    _p2Ctrl.dispose();
    _p3Ctrl.dispose();
    _labelsCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _labelsCtrl.clear();
    _selectedSpecialAngle = '';
  }

  void _applyPreset(BasicConstPreset p) {
    setState(() {
      _shapeType = p.shapeType;
      _clearFields();
      _p1Ctrl.text = p.param1;
      _p2Ctrl.text = p.param2;
      _p3Ctrl.text = p.param3;
      _labelsCtrl.text = p.labels;
      if (p.shapeType == 1 && p.subMode.isNotEmpty) _parallelMode = p.subMode;
      if (p.shapeType == 2 && p.subMode.isNotEmpty) _perpMode = p.subMode;
      if (p.shapeType == 5) _selectedSpecialAngle = p.param1;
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
            'Please enter a geometrical construction question or upload an image.',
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
      const apiKey = 'AQ.Ab8RN6KkjCtOzLWqngmHJauciZcFBcOm0yrBvlw5O_-NEU_A9w';
      final model = GenerativeModel(model: 'gemini-3.5-flash', apiKey: apiKey);

      final promptText = '''
      You are a strict JSON extractor for SS1 Basic Geometrical Constructions.
      Choose shapeType:
      - 0: Line Segment (param1=length in cm, labels="P,Q")
      - 1: Parallel Lines (subMode="transversal" with param1=angle OR subMode="distance" with param1=length, param2=distance apart)
      - 2: Perpendicular Lines (subMode="bisector" with param1=length; OR subMode="outside" with param1=baseLen, param2=xPos, param3=height; OR subMode="on_line" with param1=baseLen, param2=xPos, param3=perpHeight)
      - 3: Bisect Any Angle (param1=angle in degrees, labels="A,B,C")
      - 4: Copy Equivalent Angle (param1=angle in degrees)
      - 5: Special/Compound Angle with ruler & compass (param1 one of "15","22.5","30","45","60","75","90","105","120","135","150","165")

      Return ONLY valid JSON:
      {"shapeType": 5, "subMode": "", "param1": "75", "param2": "", "param3": "", "labels": "A,B"}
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

      final int st = ((jsonMap['shapeType'] as num?)?.toInt() ?? 5).clamp(0, 5);
      final String sm = (jsonMap['subMode'] ?? '').toString();
      final String p1 = (jsonMap['param1'] ?? '').toString();

      setState(() {
        _shapeType = st;
        _p1Ctrl.text = p1;
        _p2Ctrl.text = (jsonMap['param2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['param3'] ?? '').toString();
        _labelsCtrl.text = (jsonMap['labels'] ?? 'A,B').toString();
        if (st == 1 && ['transversal', 'distance'].contains(sm)) {
          _parallelMode = sm;
        }
        if (st == 2 && ['bisector', 'outside', 'on_line'].contains(sm)) {
          _perpMode = sm;
        }
        if (st == 5) _selectedSpecialAngle = p1;
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please tap a Construction Card or preset in the Visual Builder.',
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
    final String sub = _shapeType == 1
        ? _parallelMode
        : (_shapeType == 2 ? _perpMode : '');
    final String p1 = _shapeType == 5 ? _selectedSpecialAngle : _p1Ctrl.text;

    final res = BasicConstructionsLogic.solve(
      shapeType: _shapeType,
      subMode: sub,
      param1: p1,
      param2: _p2Ctrl.text,
      param3: _p3Ctrl.text,
      labels: _labelsCtrl.text,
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
    String s(TextEditingController c) =>
        c.text.trim().isEmpty ? '\\square' : c.text.trim();

    switch (_shapeType) {
      case 0:
        return '|\\overline{PQ}| = ${s(_p1Ctrl)}\\text{ cm}';
      case 1:
        return _parallelMode == 'transversal'
            ? '\\overline{PQ} \\parallel \\overline{AB} \\quad (\\text{Copy } ${s(_p1Ctrl)}^\\circ \\text{ on transversal})'
            : '\\overline{PQ} \\parallel \\overline{XY} \\quad (L = ${s(_p1Ctrl)}\\text{ cm}, \\; d = ${s(_p2Ctrl)}\\text{ cm})';
      case 2:
        if (_perpMode == 'bisector') {
          return '\\text{Perpendicular Bisector of } |\\overline{AB}| = ${s(_p1Ctrl)}\\text{ cm}';
        }
        if (_perpMode == 'outside') {
          return '\\text{Drop } \\perp \\text{ from external } P \\text{ (height } ${s(_p3Ctrl)}\\text{ cm})';
        }
        return '\\text{Erect } \\perp \\text{ at } N \\text{ (${s(_p2Ctrl)} cm on ${s(_p1Ctrl)} cm line)}';
      case 3:
        return '\\text{Bisect } \\angle ABC = ${s(_p1Ctrl)}^\\circ';
      case 4:
        return '\\text{Copy } \\angle ABC = ${s(_p1Ctrl)}^\\circ \\longrightarrow \\angle PQR';
      default:
        if (_selectedSpecialAngle.isEmpty) {
          return '\\text{Tap a Special Angle: } 15^\\circ, \\; 22\\frac{1}{2}^\\circ, \\; 30^\\circ, \\; 45^\\circ, \\; 60^\\circ, \\; 75^\\circ, \\; 90^\\circ, \\dots';
        }
        final String disp =
        _selectedSpecialAngle == '22.5' ? '22\\frac{1}{2}' : _selectedSpecialAngle;
        return '\\text{Construct } \\mathbf{$disp^\\circ} \\text{ Using Ruler \\& Compasses ONLY}';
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

  /// Renders rich pedagogical text supporting inline LaTeX (`$...$`),
  /// bold callouts (`**...**`), and italic emphasis (`*...*`), including
  /// inline LaTeX nested inside bold or italic spans.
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
    const presets = BasicConstructionsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Construction Examples (1-Tap):",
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
                    Icons.architecture_rounded,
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

  Widget _buildShapeCards() {
    const List<({int id, String title, IconData icon})> shapes = [
      (id: 5, title: 'Special &\nCompound ∠', icon: Icons.architecture_rounded),
      (id: 0, title: 'Line\nSegment', icon: Icons.straighten_rounded),
      (id: 1, title: 'Parallel\nLines (∥)', icon: Icons.drag_handle_rounded),
      (id: 2, title: 'Perpendicular\nLines (⊥)', icon: Icons.border_inner_rounded),
      (id: 3, title: 'Bisect Any\nAngle', icon: Icons.call_split_rounded),
      (id: 4, title: 'Copy Equal\nAngle', icon: Icons.copy_rounded),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick Your Basic Geometrical Construction:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: shapes.map((sh) {
              final bool sel = _shapeType == sh.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _shapeType = sh.id;
                      _clearFields();
                    });
                  },
                  child: Container(
                    width: 112,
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
                        Icon(
                          sh.icon,
                          size: 22,
                          color: sel ? Colors.amberAccent : Colors.deepPurple,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          sh.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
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
            label: 'Live Construction Plan:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Includes Interactive Compass-and-Ruler Step Playback so you can draw along in your notebook!',
          ),
          const SizedBox(height: 14),
          if (_shapeType == 0) ...[
            _buildSectionTitle("2. Enter Segment Length & Endpoint Letters:"),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: slot(_p1Ctrl, 'Length (cm)', 'e.g. 4.7 or 10.8'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _labelsCtrl,
                    'Letters (Opt)',
                    'P,Q',
                    kb: TextInputType.text,
                  ),
                ),
              ],
            ),
          ] else if (_shapeType == 1) ...[
            _buildSectionTitle("2. Choose Parallel Construction Method:"),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: Text(
                    'Copy Angle on Transversal (Fig. 11.2)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _parallelMode == 'transversal'
                          ? Colors.white
                          : Colors.deepPurple,
                    ),
                  ),
                  selected: _parallelMode == 'transversal',
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _parallelMode = 'transversal'),
                ),
                ChoiceChip(
                  label: Text(
                    'Fixed Distance Apart (e.g. 2.5 cm)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _parallelMode == 'distance'
                          ? Colors.white
                          : Colors.deepPurple,
                    ),
                  ),
                  selected: _parallelMode == 'distance',
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _parallelMode = 'distance'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_parallelMode == 'transversal')
              slot(_p1Ctrl, 'Transversal Slant Angle (°)', 'e.g. 60')
            else
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Line Length (cm)', 'e.g. 6')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Gap Apart (cm)', 'e.g. 2.5 or 3')),
                ],
              ),
          ] else if (_shapeType == 2) ...[
            _buildSectionTitle("2. Choose Perpendicular Construction Variant:"),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                (k: 'bisector', l: 'Perp. Bisector of AB'),
                (k: 'outside', l: 'From Point P OUTSIDE Line'),
                (k: 'on_line', l: 'At Point N ON Line'),
              ].map((o) {
                final bool sel = _perpMode == o.k;
                return ChoiceChip(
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
                  onSelected: (_) => setState(() => _perpMode = o.k),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            if (_perpMode == 'bisector')
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: slot(_p1Ctrl, 'Segment Length (cm)', 'e.g. 6 or 3.5'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(
                      _labelsCtrl,
                      'Letters',
                      'A,B',
                      kb: TextInputType.text,
                    ),
                  ),
                ],
              )
            else if (_perpMode == 'outside')
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Base Len (cm)', 'e.g. 3 or 6')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'P Pos (cm)', 'e.g. 2')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'P Height (cm)', 'e.g. 1.5')),
                ],
              )
            else
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Base Len (cm)', 'e.g. 8')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'N Pos (cm)', 'e.g. 3.5')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Height (Opt)', 'e.g. 6')),
                ],
              ),
          ] else if (_shapeType == 3) ...[
            _buildSectionTitle("2. Enter Any Angle (10°–175°) to Bisect:"),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: slot(_p1Ctrl, 'Given Angle (°)', 'e.g. 60, 85, or 105'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _labelsCtrl,
                    'Letters',
                    'A,B,C',
                    kb: TextInputType.text,
                  ),
                ),
              ],
            ),
          ] else if (_shapeType == 4) ...[
            _buildSectionTitle("2. Enter the Given Angle (°) to Copy With Compasses:"),
            const SizedBox(height: 10),
            slot(_p1Ctrl, 'Original Angle Size (°)', 'e.g. 30, 15, or 95'),
          ] else ...[
            _buildSectionTitle("2. Tap Any Special or Compound Angle (Ruler & Compasses ONLY!):"),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: BasicConstructionsLogic.supportedSpecialAngles.map((ang) {
                final String key =
                (ang - ang.roundToDouble()).abs() < 1e-6 ? '${ang.round()}' : '$ang';
                final String label = ang == 22.5 ? '22½°' : '$key°';
                final bool sel = _selectedSpecialAngle == key;
                return ChoiceChip(
                  label: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: sel ? Colors.deepPurple : Colors.deepPurple.shade200,
                    width: 1.5,
                  ),
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _selectedSpecialAngle = key),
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
                  "📐 Construction Builder",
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
                    "Snap a photo or type any SS1 Basic Geometrical Construction question!",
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
              labelText: "Construction Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Construct angle 75° using ruler and a pair of compasses only, or Construct a perpendicular bisector of 6 cm.",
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
                "Extract & Launch Compass Playback",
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
          _buildShapeCards(),
          const SizedBox(height: 14),
          _buildVisualInputs(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: const Icon(Icons.architecture_rounded, color: Colors.white),
            label: const Text(
              "Construct With Compass & Ruler Step-by-Step",
              style: TextStyle(
                fontSize: 16.0,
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

  Widget _buildPlaybackControlBar(BasicConstResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final BasicConstStep activeInfo = res.steps[
    (activeStep - 1).clamp(0, res.steps.length - 1)];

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
                Icon(
                  Icons.handyman_rounded,
                  size: 16,
                  color: Colors.orange.shade800,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildRichMathText(
                    _showAllSteps
                        ? '**Complete Drawing Shown!** Tap **Step 1** or **Next** to replay each compass swing one move at a time.'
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
      BasicConstCanvasData cd,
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
                  painter: _EuclideanConstructionPainter(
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

    final BasicConstCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    const double canvasHeight = 520.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Compass & Ruler Board:",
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
          "2. Verified Measurements & Properties:",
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
                        fontSize: 16.0,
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
          "4. Step-by-Step Compass & Ruler Guide (Tap Any Step to Preview on Board!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.asMap().entries.map((e) {
          final BasicConstStep st = e.value;
          final bool isActiveOnBoard =
              !_showAllSteps && _playbackStep == st.stepNumber;
          final List<String> mathLines = st.mathLinesLaTeX
              .map((String l) => l.trim())
              .where((String l) => l.isNotEmpty)
              .toList();

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            elevation: isActiveOnBoard ? 3 : 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isActiveOnBoard
                    ? Colors.deepOrange
                    : Colors.transparent,
                width: 2.0,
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
                  backgroundColor: isActiveOnBoard
                      ? Colors.deepOrange
                      : Colors.deepPurple.shade100,
                  foregroundColor:
                  isActiveOnBoard ? Colors.white : Colors.deepPurple,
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
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '🛠️ Tool: ${st.toolUsed}',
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
          'Basic Geometrical Constructions',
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

/// Exact Euclidean Compass-and-Ruler CustomPainter with Step-by-Step Playback!
/// Preserves uniform 1:1 aspect ratio so every compass arc is a true circle and every angle is exact.
class _EuclideanConstructionPainter extends CustomPainter {
  final BasicConstCanvasData data;
  final int visibleUpToStep;
  final int highlightStep; // -1 when showing all steps

  const _EuclideanConstructionPainter({
    required this.data,
    required this.visibleUpToStep,
    required this.highlightStep,
  });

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
        double fontSize = 11.5,
        Color color = Colors.black87,
        bool pillBg = false,
        Color? bgCol,
      }) {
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
        width: tp.width + 12,
        height: tp.height + 6,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(8)),
        Paint()..color = bgCol ?? Colors.amber.shade100,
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

    // 1. Subtle blueprint drafting paper grid
    final Paint bgGrid = Paint()
      ..color = Colors.blueGrey.shade50
      ..strokeWidth = 0.8;
    for (double x = 0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), bgGrid);
    }
    for (double y = 0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), bgGrid);
    }

    // 2. Compute world bounding box over ALL primitives (so playback never jumps/rescales!)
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
      for (int i = 0; i <= 8; i++) {
        final double a = arc.startAngleRad + arc.sweepAngleRad * i / 8.0;
        include(arc.cx + arc.radius * math.cos(a), arc.cy + arc.radius * math.sin(a));
      }
    }

    if (!minX.isFinite) return;
    final double wSpan = math.max(maxX - minX, 2.0);
    final double hSpan = math.max(maxY - minY, 2.0);
    const double pad = 42.0;

    final double scaleX = (size.width - pad * 2) / wSpan;
    final double scaleY = (size.height - pad * 2) / hSpan;
    final double scale = math.min(scaleX, scaleY);

    final double worldMidX = (minX + maxX) / 2;
    final double worldMidY = (minY + maxY) / 2;

    Offset toCanvas(double wx, double wy) => Offset(
      size.width / 2 + (wx - worldMidX) * scale,
      size.height / 2 - (wy - worldMidY) * scale,
    );

    // 3. Draw Compass Arcs & Angle Markers
    for (final arc in data.arcs) {
      if (arc.stepIndex > visibleUpToStep) continue;
      final bool isActive = arc.stepIndex == highlightStep;
      final Offset c = toCanvas(arc.cx, arc.cy);
      final double pr = arc.radius * scale;
      final Rect oval = Rect.fromCircle(center: c, radius: pr);

      final Paint arcPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = arc.isAngleMarker
            ? 2.2
            : (isActive ? 2.6 : 1.5)
        ..color = arc.isAngleMarker
            ? Colors.green.shade700
            : (isActive ? Colors.deepOrange : Colors.blueGrey.shade400);

      canvas.drawArc(
        oval,
        -arc.startAngleRad,
        -arc.sweepAngleRad,
        false,
        arcPaint,
      );

      if (arc.label.isNotEmpty) {
        final double midAng = arc.startAngleRad + arc.sweepAngleRad / 2;
        final Offset lblPos = toCanvas(
          arc.cx + (arc.radius + 0.55) * math.cos(midAng),
          arc.cy + (arc.radius + 0.55) * math.sin(midAng),
        );
        _drawText(
          canvas,
          arc.label,
          lblPos,
          fontSize: 11.0,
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
      final Offset pCorner = Offset(p1.dx + p2.dx - p0.dx, p1.dy + p2.dy - p0.dy);

      final Paint raPaint = Paint()
        ..color = Colors.deepPurple.shade700
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke;
      canvas.drawLine(p1, pCorner, raPaint);
      canvas.drawLine(pCorner, p2, raPaint);
    }

    // 5. Draw Line Segments & Rays
    for (final seg in data.segments) {
      if (seg.stepIndex > visibleUpToStep) continue;
      final bool isActive = seg.stepIndex == highlightStep;
      final Offset p1 = toCanvas(seg.x1, seg.y1);
      final Offset p2 = toCanvas(seg.x2, seg.y2);

      final Color col = isActive
          ? Colors.deepOrange
          : (seg.isFinalResult
          ? Colors.red.shade700
          : (seg.isGuideline
          ? Colors.blueGrey.shade300
          : Colors.deepPurple.shade800));

      final Paint sp = Paint()
        ..color = col
        ..strokeWidth = seg.isFinalResult
            ? 3.0
            : (isActive ? 2.8 : (seg.isGuideline ? 1.5 : 2.1))
        ..strokeCap = StrokeCap.round;

      if (seg.isDashed) {
        _drawDashed(canvas, p1, p2, sp);
      } else {
        canvas.drawLine(p1, p2, sp);
      }

      // Optional Arrowhead at End
      if (seg.arrowEnd) {
        final double ang = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);
        const double hl = 9.0;
        canvas.drawLine(
          p2,
          Offset(p2.dx - hl * math.cos(ang - 0.42), p2.dy - hl * math.sin(ang - 0.42)),
          sp,
        );
        canvas.drawLine(
          p2,
          Offset(p2.dx - hl * math.cos(ang + 0.42), p2.dy - hl * math.sin(ang + 0.42)),
          sp,
        );
      }

      // Optional Parallel Chevron '>' at Midpoint
      if (seg.parallelChevron) {
        final Offset mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
        final double ang = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);
        const double hl = 8.5;
        canvas.drawLine(
          mid,
          Offset(mid.dx - hl * math.cos(ang - 0.52), mid.dy - hl * math.sin(ang - 0.52)),
          sp,
        );
        canvas.drawLine(
          mid,
          Offset(mid.dx - hl * math.cos(ang + 0.52), mid.dy - hl * math.sin(ang + 0.52)),
          sp,
        );
      }

      if (seg.midLabel.isNotEmpty) {
        final Offset mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2 - 14);
        _drawText(
          canvas,
          seg.midLabel,
          mid,
          fontSize: 11.0,
          color: seg.isFinalResult ? Colors.red.shade900 : Colors.deepPurple.shade900,
          pillBg: true,
          bgCol: Colors.white.withOpacity(0.9),
        );
      }
    }

    // 6. Draw Points & Labels
    for (final pt in data.points) {
      if (pt.stepIndex > visibleUpToStep) continue;
      final bool isActive = pt.stepIndex == highlightStep;
      final Offset c = toCanvas(pt.x, pt.y);

      if (pt.showTick) {
        canvas.drawLine(
          Offset(c.dx, c.dy - 7),
          Offset(c.dx, c.dy + 7),
          Paint()
            ..color = Colors.deepPurple.shade800
            ..strokeWidth = 2.0,
        );
      }
      canvas.drawCircle(
        c,
        isActive ? 4.8 : 3.4,
        Paint()..color = isActive ? Colors.deepOrange : Colors.deepPurple.shade900,
      );
      _drawText(
        canvas,
        pt.label,
        Offset(c.dx + pt.labelDx, c.dy + pt.labelDy),
        fontSize: 12.0,
        color: isActive ? Colors.deepOrange.shade900 : Colors.red.shade800,
      );
    }

    // 7. Draw Active Compass Pin Marker (ONLY during step-by-step playback!)
    if (highlightStep != -1) {
      for (final pin in data.compassPins) {
        if (pin.stepIndex != highlightStep) continue;
        final Offset c = toCanvas(pin.x, pin.y);
        canvas.drawCircle(
          c,
          12.0,
          Paint()..color = Colors.orange.withOpacity(0.25),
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
            c.dx.clamp(95.0, size.width - 95.0),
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
  bool shouldRepaint(covariant _EuclideanConstructionPainter oldDelegate) =>
      true;
}