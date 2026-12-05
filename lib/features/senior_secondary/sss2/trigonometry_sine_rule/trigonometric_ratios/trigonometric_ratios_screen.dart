import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/services/math_ai_service.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'trigonometric_ratios_logic.dart';
import 'trigonometric_ratios_models.dart';

class TrigonometricRatiosScreen extends StatefulWidget {
  const TrigonometricRatiosScreen({super.key});

  @override
  State<TrigonometricRatiosScreen> createState() =>
      _TrigonometricRatiosScreenState();
}

class _TrigonometricRatiosScreenState extends State<TrigonometricRatiosScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Trig Ratios Builder
  int _toolMode = 0; // 0..4
  int _ratioType = 0; // 0 = sin, 1 = cos, 2 = tan
  int _subOption = 0;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();

  TrigRatiosResult? _result;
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

  void _applyPreset(TrigRatiosPreset p) {
    setState(() {
      _toolMode = p.toolMode;
      _ratioType = p.ratioType;
      _subOption = p.subOption;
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
            'Please enter a trigonometric ratios question or upload a photo.',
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
      final String promptText = '''
      You are a strict JSON extractor for SS2 Mathematics — Trigonometric Ratios (0° to 360°, Section 5.1 & Exercise 5a).
      ratioType: 0 = sin, 1 = cos, 2 = tan.
      Choose toolMode:
      - toolMode 0 (Evaluate sin/cos/tan of an angle, including obtuse, reflex, or negative angles like cos 127°, tan 236°, sin(-219°)):
        * ratioType = 0/1/2, p1 = signed angle in degrees (e.g. "127", "-219", "-125.2").
      - toolMode 1 (Solve sin θ = k, cos θ = k, or tan θ = k for θ):
        * ratioType = 0/1/2, subOption = 0 if range is 0° to 360° (default), 1 if range is 0° to 180°.
        * p1 = numeric value k (e.g. "0.2874", "-0.8271", "-2.106").
      - toolMode 2 (Right-angled triangle SOH-CAH-TOA):
        * subOption 0 = Opp & Adj, 1 = Opp & Hyp, 2 = Adj & Hyp; p1, p2 = given side lengths.
      - toolMode 3 (Degrees & minutes conversion):
        * subOption 0 = D°M' to decimal (p1 = degrees, p2 = minutes); subOption 1 = decimal to D°M' (p1 = decimal degrees).
      - toolMode 4 (ACTS / CAST quadrant guide).

      Return ONLY valid JSON:
      {"toolMode": 0, "ratioType": 1, "subOption": 0, "p1": "127", "p2": ""}
      User Prompt: "$inputText"
      ''';

      Uint8List? imageBytes;
      if (_selectedImage != null) {
        imageBytes = await _selectedImage!.readAsBytes();
      }

      // Uses centralized MathAiService (gemini-3.8-flash -> gemini-3.5-flash-lite -> gemini-4-hydrogen)
      final Map<String, dynamic> jsonMap = await MathAiService.extractJson(
        prompt: promptText,
        imageBytes: imageBytes,
      );
      if (!mounted) return;

      setState(() {
        _toolMode = ((jsonMap['toolMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _ratioType = ((jsonMap['ratioType'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _subOption = ((jsonMap['subOption'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _inputMode = 1;
      });
      _solveManual();
    } on MathAiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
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
    final res = TrigRatiosLogic.solve(
      toolMode: _toolMode,
      ratioType: _ratioType,
      subOption: _subOption,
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
    String s(TextEditingController c, {String fb = '\\square'}) =>
        c.text.trim().isEmpty
            ? fb
            : MathInputSanitizer.termToLaTeX(c.text.trim());
    final String fnTex = '\\${TrigRatiosLogic.ratioNames[_ratioType]}';

    switch (_toolMode) {
      case 0:
        return '$fnTex(${s(_p1Ctrl, fb: "127")}^\\circ) \\longrightarrow \\text{Quadrant \\& 4-Figure Value}';
      case 1:
        final String rng =
        _subOption == 1 ? '0^\\circ < \\theta < 180^\\circ' : '0^\\circ < \\theta < 360^\\circ';
        return '$fnTex\\theta = ${s(_p1Ctrl, fb: "-0.8271")} \\; ($rng) \\longrightarrow \\theta';
      case 2:
        if (_subOption == 0) {
          return '\\text{Opp} = ${s(_p1Ctrl, fb: "3")}, \\; \\text{Adj} = ${s(_p2Ctrl, fb: "4")} \\longrightarrow \\sin\\theta, \\cos\\theta, \\tan\\theta';
        } else if (_subOption == 1) {
          return '\\text{Opp} = ${s(_p1Ctrl, fb: "3")}, \\; \\text{Hyp} = ${s(_p2Ctrl, fb: "5")} \\longrightarrow \\sin\\theta, \\cos\\theta, \\tan\\theta';
        }
        return '\\text{Adj} = ${s(_p1Ctrl, fb: "4")}, \\; \\text{Hyp} = ${s(_p2Ctrl, fb: "5")} \\longrightarrow \\sin\\theta, \\cos\\theta, \\tan\\theta';
      case 3:
        if (_subOption == 0) {
          return '${s(_p1Ctrl, fb: "63")}^\\circ ${s(_p2Ctrl, fb: "18")}\' \\xrightarrow{\\div 60} \\text{Decimal Degrees}';
        }
        return '${s(_p1Ctrl, fb: "41.89")}^\\circ \\xrightarrow{\\times 60} D^\\circ M\'';
      default:
        return '\\text{ACTS: Q1 All (+)} \\; | \\; \\text{Q2 Sin (+)} \\; | \\; \\text{Q3 Tan (+)} \\; | \\; \\text{Q4 Cos (+)}';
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
    const presets = TrigRatiosLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS2 Examples 1–2 & Exercise 5a Problems (1-Tap):",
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
                    Icons.explore_outlined,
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
      (id: 0, title: 'Find Ratio', sub: 'sin, cos, tan of\nAny Angle (°)'),
      (id: 1, title: 'Solve for θ', sub: '0°–360° or\n0°–180° (Ex. 2)'),
      (id: 2, title: 'SOH-CAH-TOA', sub: 'Right △OMP\n(Fig. 5.1)'),
      (id: 3, title: 'Deg ↔ Min', sub: 'D°M\' ↔ D.d°\n(Sine Rule Prep)'),
      (id: 4, title: 'ACTS Guide', sub: '4-Quadrant\nTable (p. 55)'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Trigonometric Ratios Tool:"),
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
                    width: 130,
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
                            fontSize: 12.2,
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

  Widget _buildRatioChoiceRow() {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        ChoiceChip(
          label: const Text('sin θ', style: TextStyle(fontWeight: FontWeight.bold)),
          selected: _ratioType == 0,
          selectedColor: Colors.deepPurple.shade100,
          onSelected: (_) => setState(() => _ratioType = 0),
        ),
        ChoiceChip(
          label: const Text('cos θ', style: TextStyle(fontWeight: FontWeight.bold)),
          selected: _ratioType == 1,
          selectedColor: Colors.deepPurple.shade100,
          onSelected: (_) => setState(() => _ratioType = 1),
        ),
        ChoiceChip(
          label: const Text('tan θ', style: TextStyle(fontWeight: FontWeight.bold)),
          selected: _ratioType == 2,
          selectedColor: Colors.deepPurple.shade100,
          onSelected: (_) => setState(() => _ratioType = 2),
        ),
      ],
    );
  }

  Widget _buildVisualInputs() {
    Widget slot(
        TextEditingController ctrl,
        String label,
        String hint, {
          TextInputType kb = const TextInputType.numberWithOptions(
            signed: true,
            decimal: true,
          ),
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
            label: 'Live Trigonometric Ratios Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'ACTS (Fig. 5.9): Q1 All (+), Q2 Sin (+), Q3 Tan (+), Q4 Cos (+). Always measure reference angle α to the horizontal x-axis!',
          ),
          const SizedBox(height: 12),

          if (_toolMode == 0) ...[
            _buildRatioChoiceRow(),
            const SizedBox(height: 12),
            slot(
              _p1Ctrl,
              'Angle θ in Degrees (positive or negative)',
              'e.g. 127, 236, 308, -219, -125.2',
            ),
          ] else if (_toolMode == 1) ...[
            _buildRatioChoiceRow(),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Range: 0° to 360° (Ex. 2 & Q2)'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _subOption = 0),
                ),
                ChoiceChip(
                  label: const Text('Range: 0° to 180° (Ex. 5a Q3)'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _subOption = 1),
                ),
              ],
            ),
            const SizedBox(height: 12),
            slot(
              _p1Ctrl,
              'Value of ${TrigRatiosLogic.ratioNames[_ratioType]} θ (with sign)',
              'e.g. 0.2874, 0.9361, -0.8271, -2.106',
            ),
          ] else if (_toolMode == 2) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Opp & Adj'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Opp & Hyp'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Adj & Hyp'),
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
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    _subOption == 2 ? 'Adjacent |OM|' : 'Opposite |MP|',
                    _subOption == 2 ? 'e.g. 4' : 'e.g. 3',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _subOption == 0 ? 'Adjacent |OM|' : 'Hypotenuse |OP|',
                    _subOption == 0 ? 'e.g. 4' : 'e.g. 5',
                  ),
                ),
              ],
            ),
          ] else if (_toolMode == 3) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('D°M\' → Decimal°'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Decimal° → D°M\''),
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
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Whole Degrees (D°)', 'e.g. 63')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Minutes (M\')', 'e.g. 18')),
                ],
              )
            else
              slot(_p1Ctrl, 'Decimal Angle (Degrees)', 'e.g. 41.89'),
          ] else ...[
            const Text(
              'Tap the button below to view the complete 4-Quadrant ACTS / CAST Reference Table (Section 5.1 & Summary p. 55).',
              style: TextStyle(
                fontSize: 13,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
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
                  "📐 Trig Ratios Builder",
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
                    "Powered by Gemini 3.8 Flash! Snap a photo or type any trig ratio question (e.g. find sin(−219°), or solve cos θ = −0.8271 between 0° and 360°).",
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
              labelText: "Trigonometric Ratios Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Find the values of θ lying between 0° and 360° for tan θ = -2.106.",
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
                "Extract & Solve Trig Ratio Step-by-Step",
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
            icon: const Icon(Icons.explore_outlined, color: Colors.white),
            label: Text(
              _toolMode == 4
                  ? "Show Complete ACTS Quadrant Guide"
                  : "Solve Trigonometric Ratio Step-by-Step",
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

  Widget _buildGivenSummaryCard(TrigRatiosResult res) {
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
                  'Given Angle / Ratio & Quadrant Setup:',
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

  Widget _buildPlaybackControlBar(TrigRatiosResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final TrigRatiosStep activeInfo =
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
                        ? '**Interactive 4-Quadrant Unit Circle & ACTS Board Shown!** Tap **Step 1** or any step card below to spotlight the ray and reference triangle.'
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
      TrigRatiosCanvasData cd,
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
                  painter: _TrigRatiosBoardPainter(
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

    final TrigRatiosCanvasData cd = _result!.canvasData;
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
                "1. Interactive 4-Quadrant Unit Circle & ACTS Board:",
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
          "2. Verified Trigonometric Ratio & Angle Answers:",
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
        ..._result!.steps.map((TrigRatiosStep st) {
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
          'Trigonometric Ratios (0°–360°)',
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

/// Interactive 4-Quadrant Unit Circle + ACTS Diagram, Fig. 5.1 SOH-CAH-TOA
/// Triangle & D°M' Conversion CustomPainter!
class _TrigRatiosBoardPainter extends CustomPainter {
  final TrigRatiosCanvasData data;
  final int highlightStep;

  const _TrigRatiosBoardPainter({
    required this.data,
    required this.highlightStep,
  });

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.2,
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

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    final total = (p2 - p1).distance;
    if (total <= 0) return;
    final unit = (p2 - p1) / total;
    const double dash = 5.0;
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

    final bool s1Hot = highlightStep != -1 &&
        data.stage1HighlightSteps.contains(highlightStep);
    final bool s2Hot = highlightStep != -1 &&
        data.stage2HighlightSteps.contains(highlightStep);
    final bool s3Hot = highlightStep != -1 &&
        data.stage3HighlightSteps.contains(highlightStep);

    final double cx = size.width / 2;

    switch (data.visualKind) {
      case TrigRatiosVisualKind.rightTriangleSohCahToaBoard:
        _drawText(
          canvas,
          'Fig. 5.1 Right-Angled △OMP (SOH-CAH-TOA)',
          Offset(cx, 16),
          fontSize: 11.4,
          color: Colors.deepPurple.shade900,
        );

        final double maxW = math.min(size.width * 0.44, 240.0);
        final double maxH = math.min(size.height * 0.56, 130.0);
        final double ratio =
        (data.oppLen / math.max(data.adjLen, 0.01)).clamp(0.35, 0.92);
        final double adjPx = maxW;
        final double oppPx = math.min(maxH, adjPx * ratio);

        final Offset pM = Offset(cx + adjPx / 2, size.height * 0.74);
        final Offset pO = Offset(cx - adjPx / 2, pM.dy);
        final Offset pP = Offset(pM.dx, pM.dy - oppPx);

        final Path tri = Path()
          ..moveTo(pO.dx, pO.dy)
          ..lineTo(pM.dx, pM.dy)
          ..lineTo(pP.dx, pP.dy)
          ..close();
        canvas.drawPath(tri, Paint()..color = Colors.deepPurple.shade50);
        canvas.drawPath(
          tri,
          Paint()
            ..color = s1Hot ? Colors.deepOrange : Colors.deepPurple.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );

        // Right-angle square marker at M
        canvas.drawRect(
          Rect.fromLTWH(pM.dx - 12, pM.dy - 12, 12, 12),
          Paint()
            ..color = Colors.orange.shade800
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );

        // Acute angle arc at O
        final double thetaRad = math.atan2(oppPx, adjPx);
        canvas.drawArc(
          Rect.fromCircle(center: pO, radius: 28),
          -thetaRad,
          thetaRad,
          false,
          Paint()
            ..color = s3Hot ? Colors.deepOrange : Colors.teal.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );

        _drawText(canvas, 'O', pO + const Offset(-14, 4), color: Colors.deepPurple.shade900);
        _drawText(canvas, 'M', pM + const Offset(12, 4), color: Colors.deepPurple.shade900);
        _drawText(canvas, 'P', pP + const Offset(8, -12), color: Colors.deepPurple.shade900);
        _drawText(canvas, data.oppLabel, Offset(pM.dx + 64, (pP.dy + pM.dy) / 2),
            fontSize: 10.6, color: Colors.deepPurple.shade900, pillBg: true);
        _drawText(canvas, data.adjLabel, Offset(cx, pM.dy + 18),
            fontSize: 10.6, color: Colors.teal.shade900, pillBg: true);
        _drawText(
          canvas,
          data.hypLabel,
          Offset((pO.dx + pP.dx) / 2 - 42, (pO.dy + pP.dy) / 2 - 14),
          fontSize: 10.6,
          color: Colors.orange.shade900,
          pillBg: true,
        );
        _drawText(
          canvas,
          data.acuteThetaLabel,
          pO + const Offset(56, -14),
          fontSize: 10.4,
          color: Colors.green.shade900,
          pillBg: true,
          pillColor: Colors.green.shade50,
        );
        break;

      case TrigRatiosVisualKind.dmsConversionFlowBoard:
        _drawText(
          canvas,
          'Degrees & Minutes Conversion Flow (1° = 60\')',
          Offset(cx, 18),
          fontSize: 11.4,
          color: Colors.deepPurple.shade900,
        );

        final double w = math.min(size.width - 56, 440.0);
        final Rect b1 = Rect.fromCenter(center: Offset(cx, 62), width: w, height: 42);
        final Rect b2 = Rect.fromCenter(center: Offset(cx, 122), width: w, height: 44);
        final Rect b3 = Rect.fromCenter(center: Offset(cx, 182), width: w, height: 44);

        for (final item in [
          (rect: b1, text: 'Input:  ${data.dmsInputPlain}', bg: Colors.deepPurple.shade50, br: Colors.deepPurple.shade600, hot: s1Hot),
          (rect: b2, text: data.dmsMidStepPlain, bg: Colors.amber.shade50, br: Colors.orange.shade800, hot: s2Hot),
          (rect: b3, text: 'Result:  ${data.dmsOutputPlain}', bg: Colors.green.shade50, br: Colors.green.shade800, hot: s3Hot),
        ]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(item.rect, const Radius.circular(8)),
            Paint()..color = item.hot ? Colors.amber.shade100 : item.bg,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(item.rect, const Radius.circular(8)),
            Paint()
              ..color = item.hot ? Colors.deepOrange : item.br
              ..style = PaintingStyle.stroke
              ..strokeWidth = item.hot ? 2.4 : 1.8,
          );
          _drawText(canvas, item.text, item.rect.center,
              fontSize: 11.6, color: Colors.black87);
        }
        break;

      case TrigRatiosVisualKind.unitCircleActsBoard:
        final Offset origin = Offset(size.width * 0.34, size.height * 0.52);
        final double pxR = math.min(size.width * 0.24, size.height * 0.38).clamp(58.0, 94.0);

        // Highlight active quadrant(s) softly inside circle
        for (final q in data.activeQuadrants) {
          final double startScreenAngle = q == 1
              ? -math.pi / 2
              : (q == 2 ? math.pi : (q == 3 ? math.pi / 2 : 0.0));
          canvas.drawArc(
            Rect.fromCircle(center: origin, radius: pxR),
            startScreenAngle,
            math.pi / 2,
            true,
            Paint()
              ..color = (s1Hot ? Colors.amber.shade200 : Colors.deepPurple.shade100)
                  .withValues(alpha: 0.45),
          );
        }

        // Unit circle outline
        canvas.drawCircle(
          origin,
          pxR,
          Paint()
            ..color = Colors.deepPurple.shade500
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );

        // Cartesian axes Ox and Oy
        final Paint axisP = Paint()
          ..color = Colors.blueGrey.shade700
          ..strokeWidth = 1.6;
        canvas.drawLine(
          Offset(origin.dx - pxR - 18, origin.dy),
          Offset(origin.dx + pxR + 20, origin.dy),
          axisP,
        );
        canvas.drawLine(
          Offset(origin.dx, origin.dy - pxR - 16),
          Offset(origin.dx, origin.dy + pxR + 16),
          axisP,
        );
        _drawText(canvas, 'x (0°)', Offset(origin.dx + pxR + 30, origin.dy),
            fontSize: 9.2, color: Colors.blueGrey.shade800);
        _drawText(canvas, 'y (90°)', Offset(origin.dx, origin.dy - pxR - 22),
            fontSize: 9.2, color: Colors.blueGrey.shade800);

        // ACTS Quadrant labels inside each quadrant
        final double qOff = pxR * 0.54;
        _drawText(canvas, 'A\n(Q1)', Offset(origin.dx + qOff, origin.dy - qOff),
            fontSize: 9.4, color: Colors.deepPurple.shade700);
        _drawText(canvas, 'S\n(Q2)', Offset(origin.dx - qOff, origin.dy - qOff),
            fontSize: 9.4, color: Colors.teal.shade800);
        _drawText(canvas, 'T\n(Q3)', Offset(origin.dx - qOff, origin.dy + qOff),
            fontSize: 9.4, color: Colors.orange.shade900);
        _drawText(canvas, 'C\n(Q4)', Offset(origin.dx + qOff, origin.dy + qOff),
            fontSize: 9.4, color: Colors.indigo.shade800);

        // Draw each terminal ray OP + reference triangle drop to horizontal x-axis
        for (int i = 0; i < data.rayAnglesDeg.length; i++) {
          final double deg = data.rayAnglesDeg[i];
          final double rad = deg * math.pi / 180.0;
          final Offset ptP = Offset(
            origin.dx + pxR * math.cos(rad),
            origin.dy - pxR * math.sin(rad),
          );
          final Offset footM = Offset(ptP.dx, origin.dy);

          // Dashed vertical drop to x-axis (reference triangle)
          if ((ptP.dy - origin.dy).abs() > 6 && (ptP.dx - origin.dx).abs() > 6) {
            _drawDashedLine(
              canvas,
              ptP,
              footM,
              Paint()
                ..color = s2Hot ? Colors.deepOrange : Colors.teal.shade700
                ..strokeWidth = 1.8,
            );
          }

          // Terminal ray OP
          final Color rayCol = (s2Hot || s3Hot)
              ? Colors.deepOrange
              : (i == 0 ? Colors.deepPurple.shade900 : Colors.green.shade800);
          canvas.drawLine(
            origin,
            ptP,
            Paint()
              ..color = rayCol
              ..strokeWidth = 2.6,
          );
          canvas.drawCircle(ptP, 4.5, Paint()..color = rayCol);

          // Rotation arc for first ray
          if (i == 0 && deg > 0 && deg < 360) {
            canvas.drawArc(
              Rect.fromCircle(center: origin, radius: 22.0),
              0.0,
              -rad,
              false,
              Paint()
                ..color = Colors.orange.shade800
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2.0,
            );
          }
        }

        // Right-side ACTS & Reference Angle Dashboard Cards
        final double rightX = size.width * 0.74;
        final double cardW = math.min(size.width * 0.42, 240.0);

        final Rect c1 = Rect.fromCenter(
            center: Offset(rightX, size.height * 0.28), width: cardW, height: 42);
        final Rect c2 = Rect.fromCenter(
            center: Offset(rightX, size.height * 0.54), width: cardW, height: 42);
        final Rect c3 = Rect.fromCenter(
            center: Offset(rightX, size.height * 0.80), width: cardW, height: 42);

        for (final card in [
          (r: c1, txt: data.signBadgeText, bg: Colors.deepPurple.shade50, br: Colors.deepPurple.shade600, hot: s1Hot),
          (r: c2, txt: 'Acute Ref. Angle α = ${TrigRatiosLogic.fmt(data.referenceAngleDeg)}° (to x-axis)', bg: Colors.amber.shade50, br: Colors.orange.shade800, hot: s2Hot),
          (r: c3, txt: data.raySummaryText, bg: Colors.green.shade50, br: Colors.green.shade800, hot: s3Hot),
        ]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(card.r, const Radius.circular(8)),
            Paint()..color = card.hot ? Colors.amber.shade100 : card.bg,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(card.r, const Radius.circular(8)),
            Paint()
              ..color = card.hot ? Colors.deepOrange : card.br
              ..style = PaintingStyle.stroke
              ..strokeWidth = card.hot ? 2.4 : 1.7,
          );
          _drawText(canvas, card.txt, card.r.center,
              fontSize: 10.2, color: Colors.black87);
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _TrigRatiosBoardPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}