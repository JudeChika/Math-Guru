import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'angles_in_a_circle_logic.dart';
import 'angles_in_a_circle_models.dart';

class AnglesInCircleScreen extends StatefulWidget {
  const AnglesInCircleScreen({super.key});

  @override
  State<AnglesInCircleScreen> createState() => _AnglesInCircleScreenState();
}

class _AnglesInCircleScreenState extends State<AnglesInCircleScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Angles in a Circle Builder
  int _toolMode = 0; // 0..5
  int _subOption = 0;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();

  AnglesInCircleResult? _result;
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
  }

  void _applyPreset(AnglesInCirclePreset p) {
    setState(() {
      _toolMode = p.toolMode;
      _subOption = p.subOption;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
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
            'Please enter an angles-in-a-circle question or upload a photo.',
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
      You are a strict JSON extractor for SS2 Mathematics — Circle Geometry 1: Angles in a Circle.
      Choose toolMode:
      - toolMode 0 (Angle at Centre & Circumference — Theorem 11):
        * subOption 0 (Given circumference angle): p1 = angle in degrees (e.g. "33").
        * subOption 1 (Given central angle < 180): p1 = angle in degrees (e.g. "150").
        * subOption 2 (Given reflex central angle > 180): p1 = angle in degrees (e.g. "294").
      - toolMode 1 (Isosceles Radii Triangle △OAB + Circle Angles):
        * subOption 0 (Given base angle of radii triangle): p1 = base angle in degrees (e.g. "36").
        * subOption 1 (Given central angle): p1 = central angle in degrees.
        * subOption 2 (Given circumference angle): p1 = circumference angle in degrees.
        * subOption 3 (Two radii triangles N^MO = a, N^LO = b): p1 = "a", p2 = "b" (numbers or letters).
      - toolMode 2 (Angles in the Same Segment — Theorem 12):
        * subOption 0 (Direct same-segment + centre): p1 = circumference angle in degrees (e.g. "32").
        * subOption 1 (Bow-tie intersecting chords): p1 = first angle, p2 = second angle (e.g. "40", "32").
      - toolMode 3 (Angle in a Semicircle — Theorem 13):
        * subOption 0 (Diameter + acute angle -> find other acute & same-segment angle): p1 = acute angle (e.g. "63").
        * subOption 1 (Diameter & chord Pythagoras): p1 = diameter, p2 = known chord.
      - toolMode 4 (Algebraic Circle Angle Equations):
        * subOption 0 (Central = 2 × Circumference): p1 = central expr (e.g. "4x + 20"), p2 = circ expr (e.g. "3x - 10").
        * subOption 1 (Same segment equal): p1 = first expr, p2 = second expr.
      - toolMode 5 (Formal Proofs):
        * subOption 0 = Theorem 11 proof, 1 = Theorem 12 proof, 2 = Theorem 13 proof.

      Return ONLY valid JSON:
      {"toolMode": 0, "subOption": 0, "p1": "33", "p2": "", "p3": ""}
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
        _toolMode = ((jsonMap['toolMode'] as num?)?.toInt() ?? 0).clamp(0, 5);
        _subOption = ((jsonMap['subOption'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Tool Card or 1-tap preset in the Builder.',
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
    final res = AnglesInCircleLogic.solve(
      toolMode: _toolMode,
      subOption: _subOption,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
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
        c.text.trim().isEmpty
            ? fb
            : MathInputSanitizer.termToLaTeX(c.text.trim());

    switch (_toolMode) {
      case 0:
        if (_subOption == 0) {
          return 'X\\hat{W}Z = ${s(_p1Ctrl, fb: "33")}^\\circ \\longrightarrow X\\hat{O}Z = 2 \\times X\\hat{W}Z \\; \\& \\; \\text{reflex } X\\hat{O}Z';
        } else if (_subOption == 1) {
          return 'P\\hat{O}R = ${s(_p1Ctrl, fb: "150")}^\\circ \\longrightarrow P\\hat{Q}R = \\frac{1}{2}P\\hat{O}R \\; \\& \\; P\\hat{S}R';
        } else {
          return '\\text{reflex } A\\hat{O}B = ${s(_p1Ctrl, fb: "294")}^\\circ \\longrightarrow A\\hat{Q}B = \\frac{1}{2}\\text{reflex } A\\hat{O}B';
        }
      case 1:
        if (_subOption == 0) {
          return 'O\\hat{P}Q = ${s(_p1Ctrl, fb: "36")}^\\circ \\; (|OP|=|OQ|) \\longrightarrow P\\hat{O}Q \\; \\& \\; P\\hat{R}Q';
        } else if (_subOption == 1) {
          return 'A\\hat{O}B = ${s(_p1Ctrl, fb: "108")}^\\circ \\longrightarrow O\\hat{A}B = O\\hat{B}A = \\frac{180^\\circ - A\\hat{O}B}{2}';
        } else if (_subOption == 2) {
          return 'A\\hat{P}B = ${s(_p1Ctrl, fb: "46")}^\\circ \\longrightarrow A\\hat{O}B = 2A\\hat{P}B \\longrightarrow O\\hat{A}B';
        } else {
          final aS = _p1Ctrl.text.trim().isEmpty ? 'a' : _p1Ctrl.text.trim();
          final bS = _p2Ctrl.text.trim().isEmpty ? 'b' : _p2Ctrl.text.trim();
          return 'N\\hat{M}O = $aS, \\; N\\hat{L}O = $bS \\longrightarrow M\\hat{O}L = 2($aS + $bS)';
        }
      case 2:
        if (_subOption == 0) {
          return 'A\\hat{P}B = ${s(_p1Ctrl, fb: "32")}^\\circ \\longrightarrow A\\hat{Q}B = A\\hat{P}B \\; \\& \\; A\\hat{O}B = 2A\\hat{P}B';
        } else {
          return 'B\\hat{A}D = ${s(_p1Ctrl, fb: "40")}^\\circ, \\; A\\hat{D}C = ${s(_p2Ctrl, fb: "32")}^\\circ \\longrightarrow B\\hat{C}D, \\; A\\hat{B}C, \\; A\\hat{X}D';
        }
      case 3:
        if (_subOption == 0) {
          return '\\text{Diameter } PQ, \\; P\\hat{Q}M = ${s(_p1Ctrl, fb: "63")}^\\circ \\longrightarrow P\\hat{M}Q = 90^\\circ, \\; Q\\hat{N}M';
        } else {
          return '\\text{Diameter } |AB| = ${s(_p1Ctrl, fb: "13")}, \\; |AX| = ${s(_p2Ctrl, fb: "5")} \\longrightarrow |BX|';
        }
      case 4:
        final e1 = _p1Ctrl.text.trim().isEmpty
            ? (_subOption == 0 ? '4x + 20' : '3x + 14')
            : _p1Ctrl.text.trim();
        final e2 = _p2Ctrl.text.trim().isEmpty
            ? (_subOption == 0 ? '3x - 10' : '5x - 18')
            : _p2Ctrl.text.trim();
        return _subOption == 0
            ? '($e1)^\\circ = 2($e2)^\\circ \\longrightarrow x'
            : '($e1)^\\circ = ($e2)^\\circ \\longrightarrow x';
      default:
        if (_subOption == 0) {
          return '\\text{Theorem 11 Proof: } A\\hat{O}B = 2 \\times A\\hat{P}B';
        } else if (_subOption == 1) {
          return '\\text{Theorem 12 Proof: } A\\hat{P}B = A\\hat{Q}B';
        } else {
          return '\\text{Theorem 13 Proof: } \\text{Angle in Semicircle } A\\hat{X}B = 90^\\circ';
        }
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
    const presets = AnglesInCircleLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS2 Proofs, Examples & WAEC Problems (1-Tap):",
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
      (id: 0, title: 'Centre & Circ.', sub: 'Theorem 11:\n2 × Circ. Angle'),
      (id: 1, title: 'Isosceles Radii', sub: '|OA| = |OB|\nBase Angles'),
      (id: 2, title: 'Same Segment', sub: 'Theorem 12 &\nBow-Tie Chords'),
      (id: 3, title: 'Semicircle 90°', sub: 'Theorem 13:\nDiameter Right ∠'),
      (id: 4, title: 'Algebraic x', sub: 'Solve Linear\nAngle Equations'),
      (id: 5, title: 'Theorem Proofs', sub: 'Theorems 11,\n12 & 13'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Angles in a Circle Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _toolMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _toolMode = m.id;
                      _subOption = 0;
                      _clearFields();
                    });
                  },
                  child: Container(
                    width: 126,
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
                            fontSize: 12.6,
                            fontWeight: FontWeight.bold,
                            color: sel ? Colors.amberAccent : Colors.deepPurple,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          m.sub,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.5,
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
            label: 'Live Circle Angles Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Theorems 11–13: Angle at centre = 2 × angle at circumference; angles in same segment are equal; angle in a semicircle = 90°.',
          ),
          const SizedBox(height: 12),

          if (_toolMode == 0) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Given Circ. Angle'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Given Central Angle'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Given Reflex Central'),
                  selected: _subOption == 2,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 2;
                    _clearFields();
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            slot(
              _p1Ctrl,
              _subOption == 0
                  ? 'Circumference Angle (degrees, 0°–180°)'
                  : (_subOption == 1
                  ? 'Acute/Obtuse Central Angle (0°–180°)'
                  : 'Reflex Central Angle (180°–360°)'),
              _subOption == 0
                  ? 'e.g. 33 or 119'
                  : (_subOption == 1 ? 'e.g. 150' : 'e.g. 294'),
            ),
          ] else if (_toolMode == 1) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Given Base Angle'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Given Central Angle'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Given Circ. Angle'),
                  selected: _subOption == 2,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 2;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Dual Radii (N^MO, N^LO)'),
                  selected: _subOption == 3,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 3;
                    _clearFields();
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_subOption == 3)
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      'Angle N^MO (or letter a)',
                      'e.g. a or 28',
                      kb: TextInputType.text,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      'Angle N^LO (or letter b)',
                      'e.g. b or 53',
                      kb: TextInputType.text,
                    ),
                  ),
                ],
              )
            else
              slot(
                _p1Ctrl,
                _subOption == 0
                    ? 'Base Angle O^PQ (degrees)'
                    : (_subOption == 1
                    ? 'Central Angle AÔB (degrees)'
                    : 'Circumference Angle A^PB (degrees)'),
                _subOption == 0
                    ? 'e.g. 36'
                    : (_subOption == 1 ? 'e.g. 108' : 'e.g. 46'),
              ),
          ] else if (_toolMode == 2) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Direct Same-Segment + Centre'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Bow-Tie Intersecting Chords'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_subOption == 0)
              slot(_p1Ctrl, 'Circumference Angle A^PB (degrees)', 'e.g. 32')
            else
              Row(
                children: [
                  Expanded(
                    child: slot(_p1Ctrl, 'First Angle BÂD (°)', 'e.g. 40'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(_p2Ctrl, 'Second Angle A^DC (°)', 'e.g. 32'),
                  ),
                ],
              ),
          ] else if (_toolMode == 3) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Angle in Semicircle (90°)'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Diameter & Chords Length'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_subOption == 0)
              slot(_p1Ctrl, 'Acute Angle at Diameter End P^QM (°)', 'e.g. 63')
            else
              Row(
                children: [
                  Expanded(
                    child: slot(_p1Ctrl, 'Diameter |AB| (cm)', 'e.g. 13'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(_p2Ctrl, 'Known Chord |AX| (cm)', 'e.g. 5'),
                  ),
                ],
              ),
          ] else if (_toolMode == 4) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Central = 2 × Circumference'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Same Segment Equal'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    _subOption == 0
                        ? 'Central Angle Expr (in x)'
                        : 'First Angle Expr (in x)',
                    _subOption == 0 ? 'e.g. 4x + 20' : 'e.g. 3x + 14',
                    kb: TextInputType.text,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _subOption == 0
                        ? 'Circumference Expr (in x)'
                        : 'Second Angle Expr (in x)',
                    _subOption == 0 ? 'e.g. 3x - 10' : 'e.g. 5x - 18',
                    kb: TextInputType.text,
                  ),
                ),
              ],
            ),
          ] else ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Theorem 11 Proof'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _subOption = 0),
                ),
                ChoiceChip(
                  label: const Text('Theorem 12 Proof'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _subOption = 1),
                ),
                ChoiceChip(
                  label: const Text('Theorem 13 Proof'),
                  selected: _subOption == 2,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _subOption = 2),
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
                  "📐 Angles in a Circle Builder",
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
                    "Snap a photo or type any SS2/WAEC Angles in a Circle question to solve it step-by-step!",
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
              labelText: "Angles in a Circle Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. O is the centre of circle WXYZ. If XŴZ = 33°, find XÔZ and XŶZ.",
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
                "Extract & Solve Step-by-Step",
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
              _toolMode == 5
                  ? "Show Complete Theorem Proof"
                  : "Solve Circle Angles Step-by-Step",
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

  Widget _buildGivenSummaryCard(AnglesInCircleResult res) {
    if (res.givenSummaryItems.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.indigo.shade300, width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.fact_check_rounded,
                  color: Colors.indigo.shade800, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Given Geometric Information & Setup:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Colors.indigo.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in res.givenSummaryItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo.shade800,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: 13.2,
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

  Widget _buildPlaybackControlBar(AnglesInCircleResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final AnglesInCircleStep activeInfo =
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
                        ? '**Interactive Circle Angles Diagram Shown!** Tap **Step 1** or any step card below to spotlight each central angle, circumference angle, or radius.'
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
      AnglesInCircleCanvasData cd,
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
                fontSize: 12.8,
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
                  painter: _AnglesInCircleBoardPainter(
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

    final AnglesInCircleCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
    const double canvasHeight = 520.0;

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
        if (_result!.givenSummaryItems.isNotEmpty) ...[
          _buildGivenSummaryCard(_result!),
          const SizedBox(height: 20),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Circle Angles Geometry Board:",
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
          "2. Verified Angle Measurements & Answers:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight on Board!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((AnglesInCircleStep st) {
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
                                      fontSize: 14.2,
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
          'Angles in a Circle',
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

/// Interactive Euclidean Circle Angles CustomPainter (Theorems 11, 12 & 13)!
class _AnglesInCircleBoardPainter extends CustomPainter {
  final AnglesInCircleCanvasData data;
  final int highlightStep;

  const _AnglesInCircleBoardPainter({
    required this.data,
    required this.highlightStep,
  });

  Offset _ptOnCircle(Offset c, double r, double deg) {
    final rad = deg * math.pi / 180.0;
    return Offset(c.dx + r * math.cos(rad), c.dy + r * math.sin(rad));
  }

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.4,
        Color color = Colors.black87,
        bool pillBg = false,
        Color? pillColor,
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
        Paint()..color = pillColor ?? const Color.fromRGBO(255, 255, 255, 0.94),
      );
    }
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  void _drawAngleSector(
      Canvas canvas,
      Offset vertex,
      Offset p1,
      Offset p2,
      double radius,
      Color color, {
        bool reflex = false,
      }) {
    double a1 = math.atan2(p1.dy - vertex.dy, p1.dx - vertex.dx);
    double a2 = math.atan2(p2.dy - vertex.dy, p2.dx - vertex.dx);
    double sweep = a2 - a1;
    while (sweep <= -math.pi) {
      sweep += 2 * math.pi;
    }
    while (sweep > math.pi) {
      sweep -= 2 * math.pi;
    }
    if (reflex) {
      sweep = sweep > 0 ? sweep - 2 * math.pi : sweep + 2 * math.pi;
    }
    final rect = Rect.fromCircle(center: vertex, radius: radius);
    canvas.drawArc(
      rect,
      a1,
      sweep,
      true,
      Paint()..color = color.withValues(alpha: 0.16),
    );
    canvas.drawArc(
      rect,
      a1,
      sweep,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  void _drawRightAngleAtCircumference(
      Canvas canvas,
      Offset vertex,
      Offset p1,
      Offset p2,
      Color color,
      ) {
    final u1 = (p1 - vertex) / (p1 - vertex).distance;
    final u2 = (p2 - vertex) / (p2 - vertex).distance;
    const double s = 11.0;
    final q1 = vertex + u1 * s;
    final q2 = q1 + u2 * s;
    final q3 = vertex + u2 * s;
    final path = Path()
      ..moveTo(q1.dx, q1.dy)
      ..lineTo(q2.dx, q2.dy)
      ..lineTo(q3.dx, q3.dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    final total = (p2 - p1).distance;
    if (total <= 0) return;
    final unit = (p2 - p1) / total;
    const double dash = 6.0;
    const double gap = 4.0;
    double dist = 0.0;
    while (dist < total) {
      final end = math.min(dist + dash, total);
      canvas.drawLine(p1 + unit * dist, p1 + unit * end, paint);
      dist += dash + gap;
    }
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

    final bool centreHot = highlightStep != -1 &&
        data.centralAngleHighlightSteps.contains(highlightStep);
    final bool circHot = highlightStep != -1 &&
        data.circAngleHighlightSteps.contains(highlightStep);
    final bool radiiHot = highlightStep != -1 &&
        data.radiiHighlightSteps.contains(highlightStep);
    final bool segHot = highlightStep != -1 &&
        data.sameSegmentHighlightSteps.contains(highlightStep);

    final center = Offset(size.width / 2, size.height / 2);
    final double pxR = math.min(size.width, size.height) * 0.37;

    // Main Circle
    canvas.drawCircle(
      center,
      pxR,
      Paint()
        ..color = Colors.deepPurple.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    // Centre O
    canvas.drawCircle(center, 4.0, Paint()..color = Colors.deepPurple.shade900);
    _drawText(
      canvas,
      'O',
      center + const Offset(0, -14),
      fontSize: 12.2,
      color: Colors.deepPurple.shade900,
    );

    switch (data.visualKind) {
      case AnglesInCircleVisualKind.centreAndCircumferenceBoard:
        final double halfCentral =
            (data.centralAngleDeg.clamp(36.0, 150.0)) / 2.0;
        final pLeft = _ptOnCircle(center, pxR, 90.0 + halfCentral);
        final pRight = _ptOnCircle(center, pxR, 90.0 - halfCentral);
        final pTop = _ptOnCircle(center, pxR, -108.0);
        final pBottom = _ptOnCircle(center, pxR, 90.0);

        final radPaint = Paint()
          ..color = centreHot ? Colors.deepOrange : Colors.deepPurple.shade700
          ..strokeWidth = centreHot ? 3.2 : 2.3;
        canvas.drawLine(center, pLeft, radPaint);
        canvas.drawLine(center, pRight, radPaint);

        final circPaint = Paint()
          ..color = circHot ? Colors.deepOrange : Colors.teal.shade700
          ..strokeWidth = circHot ? 3.0 : 2.2;
        canvas.drawLine(pLeft, pTop, circPaint);
        canvas.drawLine(pRight, pTop, circPaint);

        _drawAngleSector(
          canvas,
          center,
          pRight,
          pLeft,
          24.0,
          centreHot ? Colors.deepOrange : Colors.deepPurple,
        );
        _drawAngleSector(
          canvas,
          pTop,
          pLeft,
          pRight,
          22.0,
          circHot ? Colors.deepOrange : Colors.teal.shade700,
        );

        if (data.showReflexArc) {
          _drawAngleSector(
            canvas,
            center,
            pLeft,
            pRight,
            17.0,
            Colors.orange.shade800,
            reflex: true,
          );
        }

        if (data.showBottomVertex) {
          final botPaint = Paint()
            ..color = segHot ? Colors.deepOrange : Colors.indigo.shade600
            ..strokeWidth = segHot ? 3.0 : 2.0;
          canvas.drawLine(pLeft, pBottom, botPaint);
          canvas.drawLine(pRight, pBottom, botPaint);
          _drawAngleSector(
            canvas,
            pBottom,
            pRight,
            pLeft,
            20.0,
            segHot ? Colors.deepOrange : Colors.indigo.shade700,
          );
          _drawText(canvas, data.bottomVertexLabel, pBottom + const Offset(0, 14));
          if (data.bottomAngleLabel.isNotEmpty) {
            _drawText(
              canvas,
              data.bottomAngleLabel,
              pBottom + const Offset(0, -24),
              color: Colors.indigo.shade900,
              pillBg: true,
            );
          }
        }

        _drawText(canvas, data.leftVertexLabel, pLeft + const Offset(-14, 6));
        _drawText(canvas, data.rightVertexLabel, pRight + const Offset(14, 6));
        _drawText(canvas, data.topVertexLabel, pTop + const Offset(-6, -14));

        if (data.centralAngleLabel.isNotEmpty) {
          _drawText(
            canvas,
            data.centralAngleLabel,
            center + const Offset(0, 32),
            color: Colors.deepPurple.shade900,
            pillBg: true,
          );
        }
        if (data.topAngleLabel.isNotEmpty) {
          _drawText(
            canvas,
            data.topAngleLabel,
            pTop + const Offset(4, 28),
            color: Colors.teal.shade900,
            pillBg: true,
          );
        }
        if (data.reflexAngleLabel.isNotEmpty && data.showReflexArc) {
          _drawText(
            canvas,
            'reflex ${data.reflexAngleLabel}',
            center + const Offset(38, -22),
            fontSize: 10.2,
            color: Colors.orange.shade900,
            pillBg: true,
          );
        }
        break;

      case AnglesInCircleVisualKind.isoscelesRadiiTriangleBoard:
        final double halfCentral =
            (data.centralAngleDeg.clamp(44.0, 148.0)) / 2.0;
        final pLeft = _ptOnCircle(center, pxR, 90.0 + halfCentral);
        final pRight = _ptOnCircle(center, pxR, 90.0 - halfCentral);
        final pTop = _ptOnCircle(center, pxR, -90.0);

        final radPaint = Paint()
          ..color = radiiHot ? Colors.deepOrange : Colors.deepPurple.shade700
          ..strokeWidth = radiiHot ? 3.2 : 2.4;
        canvas.drawLine(center, pLeft, radPaint);
        canvas.drawLine(center, pRight, radPaint);

        if (data.showDualRadiiTriangles) {
          _drawDashedLine(canvas, center, pTop, radPaint);
        } else {
          canvas.drawLine(
            pLeft,
            pRight,
            Paint()
              ..color = radiiHot ? Colors.deepOrange : Colors.orange.shade800
              ..strokeWidth = 2.3,
          );
        }

        final circPaint = Paint()
          ..color = circHot ? Colors.deepOrange : Colors.teal.shade700
          ..strokeWidth = circHot ? 3.0 : 2.1;
        canvas.drawLine(pLeft, pTop, circPaint);
        canvas.drawLine(pRight, pTop, circPaint);

        _drawAngleSector(
          canvas,
          center,
          pRight,
          pLeft,
          24.0,
          centreHot ? Colors.deepOrange : Colors.deepPurple,
        );

        _drawText(canvas, data.leftVertexLabel, pLeft + const Offset(-14, 6));
        _drawText(canvas, data.rightVertexLabel, pRight + const Offset(14, 6));
        _drawText(canvas, data.topVertexLabel, pTop + const Offset(0, -14));

        if (data.centralAngleLabel.isNotEmpty) {
          _drawText(
            canvas,
            data.centralAngleLabel,
            center + const Offset(0, 32),
            color: Colors.deepPurple.shade900,
            pillBg: true,
          );
        }
        if (data.topAngleLabel.isNotEmpty) {
          _drawText(
            canvas,
            data.topAngleLabel,
            pTop + const Offset(0, 28),
            color: Colors.teal.shade900,
            pillBg: true,
          );
        }
        if (data.leftAngleLabel.isNotEmpty) {
          _drawText(
            canvas,
            data.leftAngleLabel,
            pLeft + const Offset(28, -8),
            color: Colors.orange.shade900,
            pillBg: true,
          );
        }
        if (data.rightAngleLabel.isNotEmpty) {
          _drawText(
            canvas,
            data.rightAngleLabel,
            pRight + const Offset(-28, -8),
            color: Colors.orange.shade900,
            pillBg: true,
          );
        }
        break;

      case AnglesInCircleVisualKind.sameSegmentBowTieBoard:
        if (data.showSameSegmentSecondVertex) {
          final pA = _ptOnCircle(center, pxR, 132.0);
          final pB = _ptOnCircle(center, pxR, 48.0);
          final pP = _ptOnCircle(center, pxR, -124.0);
          final pQ = _ptOnCircle(center, pxR, -56.0);

          final segPaint = Paint()
            ..color = segHot ? Colors.deepOrange : Colors.teal.shade700
            ..strokeWidth = segHot ? 3.0 : 2.2;
          canvas.drawLine(pA, pP, segPaint);
          canvas.drawLine(pB, pP, segPaint);
          canvas.drawLine(pA, pQ, segPaint);
          canvas.drawLine(pB, pQ, segPaint);

          final radPaint = Paint()
            ..color = centreHot ? Colors.deepOrange : Colors.deepPurple.shade400
            ..strokeWidth = centreHot ? 2.8 : 1.7;
          _drawDashedLine(canvas, center, pA, radPaint);
          _drawDashedLine(canvas, center, pB, radPaint);

          _drawAngleSector(canvas, pP, pA, pB, 22.0, Colors.teal.shade700);
          _drawAngleSector(canvas, pQ, pA, pB, 22.0, Colors.indigo.shade700);

          _drawText(canvas, 'A', pA + const Offset(-14, 6));
          _drawText(canvas, 'B', pB + const Offset(14, 6));
          _drawText(canvas, 'P', pP + const Offset(-8, -14));
          _drawText(canvas, 'Q', pQ + const Offset(8, -14));

          if (data.topAngleLabel.isNotEmpty) {
            _drawText(canvas, data.topAngleLabel, pP + const Offset(6, 26),
                color: Colors.teal.shade900, pillBg: true);
          }
          if (data.bottomAngleLabel.isNotEmpty) {
            _drawText(canvas, data.bottomAngleLabel, pQ + const Offset(-6, 26),
                color: Colors.indigo.shade900, pillBg: true);
          }
          if (data.centralAngleLabel.isNotEmpty) {
            _drawText(canvas, data.centralAngleLabel, center + const Offset(0, 30),
                color: Colors.deepPurple.shade900, pillBg: true);
          }
        } else {
          // Bow-tie intersecting chords AC and BD
          final pA = _ptOnCircle(center, pxR, 145.0);
          final pB = _ptOnCircle(center, pxR, 35.0);
          final pD = _ptOnCircle(center, pxR, -135.0);
          final pC = _ptOnCircle(center, pxR, -45.0);

          final chordP = Paint()
            ..color = segHot ? Colors.deepOrange : Colors.teal.shade700
            ..strokeWidth = segHot ? 3.0 : 2.3;
          canvas.drawLine(pA, pD, chordP);
          canvas.drawLine(pB, pC, chordP);
          canvas.drawLine(pA, pC, chordP);
          canvas.drawLine(pB, pD, chordP);

          _drawText(canvas, data.leftVertexLabel, pA + const Offset(-14, 4));
          _drawText(canvas, data.rightVertexLabel, pB + const Offset(14, 4));
          _drawText(canvas, data.topVertexLabel, pD + const Offset(-10, -14));
          _drawText(canvas, data.bottomVertexLabel, pC + const Offset(10, -14));

          if (data.leftAngleLabel.isNotEmpty) {
            _drawText(canvas, data.leftAngleLabel, pA + const Offset(28, -10),
                color: Colors.teal.shade900, pillBg: true);
          }
          if (data.topAngleLabel.isNotEmpty) {
            _drawText(canvas, data.topAngleLabel, pD + const Offset(12, 24),
                color: Colors.indigo.shade900, pillBg: true);
          }
          if (data.bottomAngleLabel.isNotEmpty) {
            _drawText(canvas, data.bottomAngleLabel, pC + const Offset(-14, 24),
                color: Colors.teal.shade900, pillBg: true);
          }
          if (data.rightAngleLabel.isNotEmpty) {
            _drawText(canvas, data.rightAngleLabel, pB + const Offset(-28, -10),
                color: Colors.indigo.shade900, pillBg: true);
          }
        }
        break;

      case AnglesInCircleVisualKind.semicircleRightAngleBoard:
        final pLeft = Offset(center.dx - pxR, center.dy);
        final pRight = Offset(center.dx + pxR, center.dy);
        final pTop = _ptOnCircle(center, pxR, -58.0);
        final pBottom = _ptOnCircle(center, pxR, 118.0);

        // Diameter through O
        canvas.drawLine(
          pLeft,
          pRight,
          Paint()
            ..color = centreHot ? Colors.deepOrange : Colors.deepPurple.shade800
            ..strokeWidth = centreHot ? 3.4 : 2.6,
        );

        final triPaint = Paint()
          ..color = circHot ? Colors.deepOrange : Colors.teal.shade700
          ..strokeWidth = circHot ? 3.0 : 2.3;
        canvas.drawLine(pLeft, pTop, triPaint);
        canvas.drawLine(pRight, pTop, triPaint);

        if (data.showSemicircleRightAngle) {
          _drawRightAngleAtCircumference(
            canvas,
            pTop,
            pLeft,
            pRight,
            centreHot ? Colors.deepOrange : Colors.orange.shade800,
          );
        }

        if (data.showBottomVertex) {
          final segP = Paint()
            ..color = segHot ? Colors.deepOrange : Colors.indigo.shade600
            ..strokeWidth = segHot ? 3.0 : 2.0;
          canvas.drawLine(pRight, pBottom, segP);
          canvas.drawLine(pTop, pBottom, segP);
          _drawText(canvas, data.bottomVertexLabel, pBottom + const Offset(-10, 14));
          if (data.bottomAngleLabel.isNotEmpty) {
            _drawText(canvas, data.bottomAngleLabel, pBottom + const Offset(16, -22),
                color: Colors.indigo.shade900, pillBg: true);
          }
        }

        _drawText(canvas, data.leftVertexLabel, pLeft + const Offset(-14, 0));
        _drawText(canvas, data.rightVertexLabel, pRight + const Offset(14, 0));
        _drawText(canvas, data.topVertexLabel, pTop + const Offset(8, -14));

        if (data.leftAngleLabel.isNotEmpty) {
          _drawText(canvas, data.leftAngleLabel, pLeft + const Offset(34, -14),
              color: Colors.teal.shade900, pillBg: true);
        }
        if (data.rightAngleLabel.isNotEmpty) {
          _drawText(canvas, data.rightAngleLabel, pRight + const Offset(-32, -16),
              color: Colors.orange.shade900, pillBg: true);
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _AnglesInCircleBoardPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}