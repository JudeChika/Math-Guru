import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'triangle_constructions_logic.dart';
import 'triangle_constructions_models.dart';

class TriangleConstructionsScreen extends StatefulWidget {
  const TriangleConstructionsScreen({super.key});

  @override
  State<TriangleConstructionsScreen> createState() =>
      _TriangleConstructionsScreenState();
}

class _TriangleConstructionsScreenState
    extends State<TriangleConstructionsScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Builder
  int _triMode = 0; // 0: SSS, 1: SAS, 2: ASA/AAS, 3: RHS

  bool _isAasMode = false;
  bool _rhsUsesAngle = true;
  bool _useScale = false;
  int _followUpMode = 0; // 0: None, 1: Altitude, 2: Angle Bisector, 3: Locus O, 4: Perp + Parallel

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _labelsCtrl = TextEditingController();
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();
  final TextEditingController _realUnitCtrl = TextEditingController();
  final TextEditingController _scaleCtrl = TextEditingController();

  TriConstResult? _result;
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
    _realUnitCtrl.dispose();
    _scaleCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _labelsCtrl.clear();
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _realUnitCtrl.clear();
    _scaleCtrl.clear();
    _isAasMode = false;
    _useScale = false;
    _followUpMode = 0;
  }

  void _applyPreset(TriConstPreset p) {
    setState(() {
      _triMode = p.triMode;
      _labelsCtrl.text = p.labels;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
      _isAasMode = p.isAasMode;
      _rhsUsesAngle = p.rhsUsesAngle;
      _useScale = p.useScale;
      _realUnitCtrl.text = p.useScale ? p.realUnit : '';
      _scaleCtrl.text = p.useScale ? p.scaleCmPerReal : '';
      _followUpMode = p.followUpMode;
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
            'Please enter a triangle construction question or upload an image.',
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
      You are a strict JSON extractor for SS1 Construction of Triangles.
      Choose triMode:
      - 0 (SSS): p1=base, p2=leftSide, p3=rightSide.
      - 1 (SAS): p1=base, p2=leftSide, p3=includedAngleDeg at Left vertex.
      - 2 (ASA/AAS): p1=base, p2=leftBaseAngleDeg, p3=rightBaseAngleDeg (OR apexAngleDeg if isAasMode=true).
      - 3 (RHS): p1=hypotenuse, p2=acuteAngleDeg (rhsUsesAngle=true) OR baseLeg (rhsUsesAngle=false).
      - labels: "Left,Right,Apex" e.g. "A,B,C" or "Q,R,P".
      - useScale: true if scale given (e.g. "1 m to 0.5 cm" -> realUnit="m", scaleCmPerReal="0.5").
      - followUpMode: 0 (none), 1 (perpendicular height/altitude), 2 (angle bisector), 3 (angle bisector + perp bisector locus O), 4 (perp from vertex + parallel line).

      Return ONLY valid JSON:
      {"triMode": 2, "labels": "A,B,C", "p1": "4.8", "p2": "60", "p3": "75", "isAasMode": false, "rhsUsesAngle": true, "useScale": false, "realUnit": "m", "scaleCmPerReal": "1", "followUpMode": 1}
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
        _triMode = ((jsonMap['triMode'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _labelsCtrl.text = (jsonMap['labels'] ?? 'A,B,C').toString();
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _isAasMode = jsonMap['isAasMode'] == true;
        _rhsUsesAngle = jsonMap['rhsUsesAngle'] != false;
        _useScale = jsonMap['useScale'] == true;
        _realUnitCtrl.text = (jsonMap['realUnit'] ?? 'm').toString();
        _scaleCtrl.text = (jsonMap['scaleCmPerReal'] ?? '1').toString();
        _followUpMode =
            ((jsonMap['followUpMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please tap a Triangle Mode card or preset in the Visual Builder.',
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
    final res = TriangleConstructionsLogic.solve(
      triMode: _triMode,
      labelsRaw: _labelsCtrl.text,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      isAasMode: _isAasMode,
      rhsUsesAngle: _rhsUsesAngle,
      useScale: _useScale,
      realUnitRaw: _realUnitCtrl.text,
      scaleCmPerRealRaw: _scaleCtrl.text,
      followUpMode: _followUpMode,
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

  List<String> _previewLetters() {
    final parts = _labelsCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    const defs = ['A', 'B', 'C'];
    return List.generate(
      3,
          (i) => i < parts.length ? parts[i][0].toUpperCase() : defs[i],
    );
  }

  String _buildLivePreviewLaTeX() {
    final v = _previewLetters();
    String s(TextEditingController c) =>
        c.text.trim().isEmpty ? '\\square' : c.text.trim();
    final String u = _useScale && _realUnitCtrl.text.trim().isNotEmpty
        ? _realUnitCtrl.text.trim()
        : 'cm';

    switch (_triMode) {
      case 0:
        return '\\triangle ${v[0]}${v[1]}${v[2]}: \\; |${v[0]}${v[1]}|=${s(_p1Ctrl)}, \\; |${v[0]}${v[2]}|=${s(_p2Ctrl)}, \\; |${v[1]}${v[2]}|=${s(_p3Ctrl)}\\text{ $u}';
      case 1:
        return '\\triangle ${v[0]}${v[1]}${v[2]}: \\; |${v[0]}${v[1]}|=${s(_p1Ctrl)}\\text{ $u}, \\; |${v[0]}${v[2]}|=${s(_p2Ctrl)}\\text{ $u}, \\; \\angle ${v[0]}=${s(_p3Ctrl)}^\\circ';
      case 2:
        final String a2Lbl = _isAasMode ? '\\angle ${v[2]}' : '\\angle ${v[1]}';
        return '\\triangle ${v[0]}${v[1]}${v[2]}: \\; |${v[0]}${v[1]}|=${s(_p1Ctrl)}\\text{ $u}, \\; \\angle ${v[0]}=${s(_p2Ctrl)}^\\circ, \\; $a2Lbl=${s(_p3Ctrl)}^\\circ';
      default:
        return _rhsUsesAngle
            ? '\\text{Right } \\triangle ${v[0]}${v[1]}${v[2]}: \\; \\text{Hyp}=${s(_p1Ctrl)}\\text{ $u}, \\; \\angle ${v[0]}=${s(_p2Ctrl)}^\\circ'
            : '\\text{Right } \\triangle ${v[0]}${v[1]}${v[2]}: \\; \\text{Hyp}=${s(_p1Ctrl)}\\text{ $u}, \\; \\text{Leg}=${s(_p2Ctrl)}\\text{ $u}';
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
    const presets = TriangleConstructionsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Triangle Construction Examples (1-Tap):",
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
                    Icons.change_history_rounded,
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
      (id: 0, title: 'SSS', sub: '3 Sides\nGiven'),
      (id: 1, title: 'SAS', sub: '2 Sides &\n1 Angle'),
      (id: 2, title: 'ASA / AAS', sub: '1 Side &\n2 Angles'),
      (id: 3, title: 'RHS', sub: 'Right-Angled\nTriangle'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick What Is Given in Your Triangle Question:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _triMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _triMode = m.id;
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
                        Text(
                          m.title,
                          style: TextStyle(
                            fontSize: 14,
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

  Widget _buildVisualInputs() {
    final v = _previewLetters();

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
            label: 'Live Triangle Construction Plan:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Includes Interactive Compass Playback + Triangle Inequality Guardrail + Follow-Up Loci!',
          ),
          const SizedBox(height: 12),
          _buildSectionTitle("2. Enter Vertex Letters & Given Measurements:"),
          const SizedBox(height: 8),
          slot(
            _labelsCtrl,
            'Vertices (Left,Right,Apex — Opt)',
            'e.g. A,B,C or Q,R,P',
            kb: TextInputType.text,
          ),
          const SizedBox(height: 10),
          if (_triMode == 0) ...[
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'Base |${v[0]}${v[1]}|', 'e.g. 4.4')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p2Ctrl, 'Left |${v[0]}${v[2]}|', 'e.g. 3.3')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p3Ctrl, 'Right |${v[1]}${v[2]}|', 'e.g. 3.2')),
              ],
            ),
          ] else if (_triMode == 1) ...[
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'Base |${v[0]}${v[1]}|', 'e.g. 11')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p2Ctrl, 'Side |${v[0]}${v[2]}|', 'e.g. 9')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p3Ctrl, 'Angle ∠${v[0]} (°)', 'e.g. 60')),
              ],
            ),
          ] else if (_triMode == 2) ...[
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'ASA (Both Base Angles ∠${v[0]} & ∠${v[1]})',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: !_isAasMode ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: !_isAasMode,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _isAasMode = false),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'AAS (Base ∠${v[0]} & Apex ∠${v[2]})',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _isAasMode ? Colors.white : Colors.teal.shade800,
                    ),
                  ),
                  selected: _isAasMode,
                  selectedColor: Colors.teal.shade700,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _isAasMode = true),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'Base |${v[0]}${v[1]}|', 'e.g. 4.8')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p2Ctrl, 'Angle ∠${v[0]} (°)', 'e.g. 60')),
                const SizedBox(width: 6),
                Expanded(
                  child: slot(
                    _p3Ctrl,
                    _isAasMode ? 'Apex ∠${v[2]} (°)' : 'Angle ∠${v[1]} (°)',
                    _isAasMode ? 'e.g. 38' : 'e.g. 75',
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
                    'Hypotenuse + Acute Angle',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _rhsUsesAngle ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _rhsUsesAngle,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _rhsUsesAngle = true),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Hypotenuse + Base Leg',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: !_rhsUsesAngle ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: !_rhsUsesAngle,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _rhsUsesAngle = false),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'Hypotenuse (Longest)', 'e.g. 10')),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _rhsUsesAngle ? 'Acute Angle (°)' : 'Base Leg (cm)',
                    _rhsUsesAngle ? 'e.g. 15' : 'e.g. 6',
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Checkbox(
                value: _useScale,
                activeColor: Colors.deepPurple,
                onChanged: (val) => setState(() => _useScale = val ?? false),
              ),
              const Expanded(
                child: Text(
                  'Use Scale Drawing (e.g. 1 m = 0.5 cm for land plots)',
                  style: TextStyle(
                    fontSize: 12.5,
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
                  child: slot(
                    _realUnitCtrl,
                    'Real Unit',
                    'm',
                    kb: TextInputType.text,
                  ),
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
          const SizedBox(height: 6),
          _buildSectionTitle("3. Optional Follow-Up Construction on the Triangle:"),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              (m: 0, l: 'None'),
              (m: 1, l: 'Perp. Height (Altitude)'),
              (m: 2, l: 'Bisect ∠${v[0]}'),
              (m: 3, l: 'Locus O (Bisect + Perp. Bisector)'),
              (m: 4, l: 'Perp. Q + Parallel QR'),
            ].map((opt) {
              final bool sel = _followUpMode == opt.m;
              return ChoiceChip(
                visualDensity: VisualDensity.compact,
                label: Text(
                  opt.l,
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
                onSelected: (_) => setState(() => _followUpMode = opt.m),
              );
            }).toList(),
          ),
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
                  "📐 Triangle Builder",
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
                    "Snap a photo or type any SSS, SAS, ASA, AAS, RHS, or Scale-Drawing triangle question!",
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
              labelText: "Triangle Construction Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Construct ΔABC with |AB| = 4.8 cm, ∠BAC = 60°, ∠ABC = 75°, and measure the perpendicular height from C to AB.",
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
          _buildModeCards(),
          const SizedBox(height: 14),
          _buildVisualInputs(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: const Icon(Icons.change_history_rounded, color: Colors.white),
            label: const Text(
              "Construct Triangle Step-by-Step",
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

  Widget _buildPlaybackControlBar(TriConstResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final TriConstStep activeInfo =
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
                        ? '**Complete Triangle Shown!** Tap **Step 1** or **Next** to replay every compass arc one move at a time.'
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
      TriConstCanvasData cd,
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
                color: cd.isImpossibleTriangle
                    ? Colors.red.shade800
                    : Colors.green.shade800,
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
                  bgColor: cd.isImpossibleTriangle
                      ? Colors.red.shade50
                      : Colors.green.shade50,
                  borderColor: cd.isImpossibleTriangle
                      ? Colors.red.shade700
                      : Colors.green.shade700,
                  titleColor: cd.isImpossibleTriangle
                      ? Colors.red.shade900
                      : Colors.green.shade900,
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
                border: Border.all(
                  color: cd.isImpossibleTriangle
                      ? Colors.red.shade600
                      : Colors.deepPurple,
                  width: 1.8,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CustomPaint(
                  painter: _TriangleConstructionPainter(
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
              color: cd.isImpossibleTriangle
                  ? Colors.red.shade800
                  : Colors.green.shade800,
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

    final TriConstCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    const double canvasHeight = 530.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Triangle Construction Board:",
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
          "2. Verified Measurements & Checks:",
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
            final bool isRed = _result!.isImpossibleTriangle;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isRed ? Colors.red.shade50 : Colors.green.shade50,
                border: Border.all(
                  color: isRed ? Colors.red.shade400 : Colors.green.shade300,
                  width: 2,
                ),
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
                        color:
                        isRed ? Colors.red.shade900 : Colors.green.shade800,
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
          "4. Step-by-Step Construction Guide (Tap Any Step to Preview on Board!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.asMap().entries.map((e) {
          final TriConstStep st = e.value;
          final bool isActive =
              !_showAllSteps && _playbackStep == st.stepNumber;
          final List<String> mathLines = st.mathLinesLaTeX
              .map((String l) => l.trim())
              .where((String l) => l.isNotEmpty)
              .toList();

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            elevation: isActive ? 3 : 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isActive ? Colors.deepOrange : Colors.transparent,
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
                  backgroundColor: isActive
                      ? Colors.deepOrange
                      : Colors.deepPurple.shade100,
                  foregroundColor: isActive ? Colors.white : Colors.deepPurple,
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
          'Construction of Triangles',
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

/// Exact Euclidean Triangle Construction CustomPainter with Step-by-Step Playback!
/// Preserves strict 1:1 aspect ratio so every angle, triangle proportion, and compass arc is true to scale.
class _TriangleConstructionPainter extends CustomPainter {
  final TriConstCanvasData data;
  final int visibleUpToStep;
  final int highlightStep;

  const _TriangleConstructionPainter({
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
        double fontSize = 11.0,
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
        width: tp.width + 10,
        height: tp.height + 5,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(7)),
        Paint()..color = bgCol ?? Colors.white.withOpacity(0.92),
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

    // 2. Compute fixed world bounding box across ALL steps (no viewport jumps during playback!)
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
        include(
          arc.cx + arc.radius * math.cos(a),
          arc.cy + arc.radius * math.sin(a),
        );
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

    // 3. Draw Compass Arcs
    for (final arc in data.arcs) {
      if (arc.stepIndex > visibleUpToStep) continue;
      final bool isActive = arc.stepIndex == highlightStep;
      final Offset c = toCanvas(arc.cx, arc.cy);
      final Rect oval = Rect.fromCircle(center: c, radius: arc.radius * scale);

      final Paint ap = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = arc.isWarningArc
            ? 2.4
            : (arc.isAngleMarker ? 2.1 : (isActive ? 2.5 : 1.4))
        ..color = arc.isWarningArc
            ? Colors.red.shade600
            : (arc.isAngleMarker
            ? Colors.green.shade700
            : (isActive ? Colors.deepOrange : Colors.blueGrey.shade400));

      canvas.drawArc(oval, -arc.startAngleRad, -arc.sweepAngleRad, false, ap);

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

    // 5. Draw Line Segments & Triangle Sides
    for (final seg in data.segments) {
      if (seg.stepIndex > visibleUpToStep) continue;
      final bool isActive = seg.stepIndex == highlightStep;
      final Offset p1 = toCanvas(seg.x1, seg.y1);
      final Offset p2 = toCanvas(seg.x2, seg.y2);

      final Color col = isActive
          ? Colors.deepOrange
          : (seg.isFollowUpResult
          ? Colors.teal.shade700
          : (seg.isFinalTriangleSide
          ? Colors.red.shade700
          : (seg.isGuideline
          ? Colors.blueGrey.shade300
          : Colors.deepPurple.shade800)));

      final Paint sp = Paint()
        ..color = col
        ..strokeWidth = seg.isFinalTriangleSide
            ? 2.9
            : (seg.isFollowUpResult
            ? 2.6
            : (isActive ? 2.6 : (seg.isGuideline ? 1.4 : 2.0)))
        ..strokeCap = StrokeCap.round;

      if (seg.isDashed) {
        _drawDashed(canvas, p1, p2, sp);
      } else {
        canvas.drawLine(p1, p2, sp);
      }

      if (seg.arrowEnd) {
        final double ang = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);
        const double hl = 8.5;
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

      if (seg.parallelChevron) {
        final Offset mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
        final double ang = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);
        const double hl = 8.0;
        canvas.drawLine(
          mid,
          Offset(mid.dx - hl * math.cos(ang - 0.5), mid.dy - hl * math.sin(ang - 0.5)),
          sp,
        );
        canvas.drawLine(
          mid,
          Offset(mid.dx - hl * math.cos(ang + 0.5), mid.dy - hl * math.sin(ang + 0.5)),
          sp,
        );
      }

      if (seg.midLabel.isNotEmpty) {
        final Offset mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2 - 12);
        _drawText(
          canvas,
          seg.midLabel,
          mid,
          fontSize: 10.2,
          color: seg.isFollowUpResult
              ? Colors.teal.shade900
              : Colors.deepPurple.shade900,
          pillBg: true,
        );
      }
    }

    // 6. Draw Points & Vertex Labels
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
      canvas.drawCircle(
        c,
        isActive ? 4.6 : 3.4,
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

    // 7. Draw Active Compass Pin Indicator (only during step-by-step playback!)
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
  bool shouldRepaint(covariant _TriangleConstructionPainter oldDelegate) =>
      true;
}