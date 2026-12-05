import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/services/math_ai_service.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'percentage_error_logic.dart';
import 'percentage_error_models.dart';

class PercentageErrorScreen extends StatefulWidget {
  const PercentageErrorScreen({super.key});

  @override
  State<PercentageErrorScreen> createState() => _PercentageErrorScreenState();
}

class _PercentageErrorScreenState extends State<PercentageErrorScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Percentage Error Builder
  int _toolMode = 0; // 0..4
  int _subOption = 0;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();
  final TextEditingController _p4Ctrl = TextEditingController();
  final TextEditingController _unitCtrl = TextEditingController();

  PercentageErrorResult? _result;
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
    _unitCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _p4Ctrl.clear();
    _unitCtrl.clear();
  }

  void _applyPreset(PercentageErrorPreset p) {
    setState(() {
      _toolMode = p.toolMode;
      _subOption = p.subOption;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
      _p4Ctrl.text = p.p4;
      _unitCtrl.text = p.unit;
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
            'Please enter a percentage error question or upload a photo.',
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
      You are a strict JSON extractor for SS2 Mathematics — Percentage Error (Section 4.2).
      Choose toolMode & subOption:
      - toolMode 0 (Rounded Measurement Error where true value is unknown):
        * subOption 0 (Single precision): p1 = measurement (e.g. "2.8" or "5"), p2 = rounding unit u (e.g. "0.1" for 1 d.p., "1" for nearest whole, "10" for nearest 10, "100" for 2 s.f. on 6400).
        * subOption 1 (Compare multiple precisions on same measurement): p1 = measurement, p2 = comma-separated rounding units (e.g. "1, 10, 100").
      - toolMode 1 (Known True Value vs. Measured Value):
        * p1 = true/actual value (e.g. "1.75"), p2 = measured/estimated value (e.g. "1.80").
      - toolMode 2 (Compound Area Percentage Error):
        * subOption 0 (Square): p1 = true side (e.g. "5"), p2 = measured side (e.g. "4.9").
        * subOption 1 (Rectangle): p1 = true length, p2 = measured length, p3 = true width, p4 = measured width.
      - toolMode 3 (Reverse Percentage Error):
        * subOption 0 (Given true value & unsigned % error -> two possible measurements): p1 = true value (e.g. "20"), p2 = percentage error (e.g. "5").
        * subOption 1 (Given measured value & signed % error -> recover true value): p1 = measured value (e.g. "69.3"), p2 = signed % error (e.g. "-1").
      - toolMode 4 (Formula decision guide).

      Return ONLY valid JSON:
      {"toolMode": 1, "subOption": 0, "p1": "1.75", "p2": "1.80", "p3": "", "p4": "", "unit": "m"}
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
        _subOption = ((jsonMap['subOption'] as num?)?.toInt() ?? 0).clamp(0, 1);
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _p4Ctrl.text = (jsonMap['p4'] ?? '').toString();
        _unitCtrl.text = (jsonMap['unit'] ?? '').toString();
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
    final res = PercentageErrorLogic.solve(
      toolMode: _toolMode,
      subOption: _subOption,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      p4Raw: _p4Ctrl.text,
      unitRaw: _unitCtrl.text,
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
        if (_subOption == 1) {
          return '\\text{Measurement } = ${s(_p1Ctrl, fb: "400")} \\; (\\text{Compare precisions})';
        }
        return '\\pm\\frac{${s(_p2Ctrl, fb: "0.1")} / 2}{${s(_p1Ctrl, fb: "2.8")}} \\times 100\\%';
      case 1:
        return '\\frac{${s(_p2Ctrl, fb: "1.80")} - ${s(_p1Ctrl, fb: "1.75")}}{${s(_p1Ctrl, fb: "1.75")}} \\times 100\\%';
      case 2:
        if (_subOption == 0) {
          return '\\text{True Side} = ${s(_p1Ctrl, fb: "5")}, \\; \\text{Meas. Side} = ${s(_p2Ctrl, fb: "4.9")} \\longrightarrow \\text{Side \\& Area \\% Error}';
        }
        return '${s(_p1Ctrl, fb: "L")} \\times ${s(_p3Ctrl, fb: "W")} \\; \\text{vs.} \\; ${s(_p2Ctrl, fb: "L_m")} \\times ${s(_p4Ctrl, fb: "W_m")}';
      case 3:
        if (_subOption == 0) {
          return '${s(_p1Ctrl, fb: "20")} \\pm ${s(_p2Ctrl, fb: "5")}\\% \\longrightarrow \\text{Two Possible Measurements}';
        }
        return '\\left(1 + \\frac{${s(_p2Ctrl, fb: "-1")}}{100}\\right)T = ${s(_p1Ctrl, fb: "69.3")} \\longrightarrow T';
      default:
        return '\\frac{\\text{Error}}{\\text{Measurement}} \\times 100\\% \\quad \\text{vs.} \\quad \\frac{\\text{Error}}{\\text{True Value}} \\times 100\\%';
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
    const presets = PercentageErrorLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS2 Examples 7–10, Fig. 4.1 & Exercise 4b (1-Tap):",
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
                    Icons.percent_rounded,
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
      (id: 0, title: 'Rounded Meas.', sub: '÷ Measurement\n(Fig. 4.1, Ex. 7–8)'),
      (id: 1, title: 'True vs Meas.', sub: '÷ True Value\n(Ex. 9 & Q4–Q7)'),
      (id: 2, title: 'Area % Error', sub: 'Square / Rect.\n(Ex. 10 & Q10)'),
      (id: 3, title: 'Reverse % Err', sub: 'Find Measurements\nor True Value'),
      (id: 4, title: 'Formula Guide', sub: 'Denominator &\nAccuracy Rules'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Percentage Error Tool:"),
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
                    width: 132,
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

  Widget _buildVisualInputs() {
    Widget slot(
        TextEditingController ctrl,
        String label,
        String hint, {
          TextInputType kb = TextInputType.text,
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
            label: 'Live Percentage Error Formula Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Unknown true value → divide by Measurement. Known true value → divide by True Value!',
          ),
          const SizedBox(height: 12),

          if (_toolMode == 0) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Single Precision'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _p2Ctrl.clear();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Compare Precisions (Ex. 8)'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _p2Ctrl.clear();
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
                    'Measured Value',
                    _subOption == 0 ? 'e.g. 2.8 or 5' : 'e.g. 400',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _subOption == 0
                        ? 'Rounding Unit (u)'
                        : 'Rounding Units (comma list)',
                    _subOption == 0
                        ? 'e.g. 0.1, 1, 10, 100'
                        : 'e.g. 1, 10, 100',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            slot(_unitCtrl, 'Unit (Optional)', 'e.g. m, cm, km, litres'),
          ] else if (_toolMode == 1) ...[
            Row(
              children: [
                Expanded(
                  child: slot(_p1Ctrl, 'True / Actual Value', 'e.g. 1.75 or 8'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    'Measured / Estimated Value',
                    'e.g. 1.80 or 8.5',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            slot(_unitCtrl, 'Unit (Optional)', 'e.g. m, cm, ml'),
          ] else if (_toolMode == 2) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Square (Ex. 10 & Q10)'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _p3Ctrl.clear();
                    _p4Ctrl.clear();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Rectangle (L × W)'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _p3Ctrl.clear();
                    _p4Ctrl.clear();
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
                    _subOption == 0 ? 'True Side' : 'True Length',
                    'e.g. 5',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _subOption == 0 ? 'Measured Side' : 'Measured Length',
                    'e.g. 4.9',
                  ),
                ),
              ],
            ),
            if (_subOption == 1) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: slot(_p3Ctrl, 'True Width', 'e.g. 4')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p4Ctrl, 'Measured Width', 'e.g. 3.8')),
                ],
              ),
            ],
            const SizedBox(height: 10),
            slot(_unitCtrl, 'Unit (defaults to cm)', 'e.g. cm or m'),
          ] else if (_toolMode == 3) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Two Measurements (Q8)'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Find True Value (Q9)'),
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
                    _subOption == 0 ? 'True Value' : 'Measured Value',
                    _subOption == 0 ? 'e.g. 20' : 'e.g. 69.3',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _subOption == 0
                        ? 'Percentage Error (%)'
                        : 'Signed % Error',
                    _subOption == 0 ? 'e.g. 5' : 'e.g. -1 or +2',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            slot(_unitCtrl, 'Unit (Optional)', 'e.g. cm or km'),
          ] else ...[
            const Text(
              'Tap the button below to view the complete Section 4.2 Formula Decision Guide (when to divide by Measurement vs. True Value).',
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
                  "📐 Percentage Error Builder",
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
                    "Powered by Gemini 3.8 Flash! Snap a photo or type any SS2/WAEC percentage error question (rounded measurements, true vs. measured, area error, or reverse % error).",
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
              labelText: "Percentage Error Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. A stick of length 1.75 m was measured by a boy as 1.80 m. Find the percentage error in his measurement.",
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
                "Extract & Calculate Percentage Error",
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
            icon: const Icon(Icons.percent_rounded, color: Colors.white),
            label: Text(
              _toolMode == 4
                  ? "Show Percentage Error Formula Guide"
                  : "Calculate Percentage Error Step-by-Step",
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

  Widget _buildGivenSummaryCard(PercentageErrorResult res) {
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
                  'Given Measurement Data & Formula Rule:',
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

  Widget _buildPlaybackControlBar(PercentageErrorResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final PercentageErrorStep activeInfo =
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
                        ? '**Interactive Error-Interval & Accuracy Board Shown!** Tap **Step 1** or any step card below to spotlight each stage.'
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
      PercentageErrorCanvasData cd,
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
                  painter: _PercentageErrorBoardPainter(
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

    final PercentageErrorCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
    const double canvasHeight = 500.0;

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
                "1. Interactive Error-Interval & Accuracy Board:",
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
          "2. Verified Error & Percentage Error Answers:",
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
        ..._result!.steps.map((PercentageErrorStep st) {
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
          'Percentage Error',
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

/// Interactive Fig. 4.1 Error-Interval Ruler, True vs. Measured Gauge &
/// Compound Area Error CustomPainter!
class _PercentageErrorBoardPainter extends CustomPainter {
  final PercentageErrorCanvasData data;
  final int highlightStep;

  const _PercentageErrorBoardPainter({
    required this.data,
    required this.highlightStep,
  });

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

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 220 || size.height < 140) return;

    // Subtle Blueprint Grid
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
      case PercentageErrorVisualKind.fig41IntervalRulerBoard:
        _drawText(
          canvas,
          'Fig. 4.1 Range of Actual Measurement & Uncertainty Band',
          Offset(cx, 16),
          fontSize: 11.4,
          color: Colors.deepPurple.shade900,
        );

        final double axisY = size.height * 0.50;
        final double leftX = size.width * 0.14;
        final double rightX = size.width * 0.86;
        final double lowX = size.width * 0.30;
        final double highX = size.width * 0.70;

        // Shaded rectangle (exact Fig. 4.1 diagram style!)
        final Rect band = Rect.fromLTRB(lowX, axisY - 26, highX, axisY + 26);
        canvas.drawRect(
          band,
          Paint()
            ..color = s1Hot
                ? Colors.amber.shade100.withValues(alpha: 0.8)
                : Colors.indigo.shade100.withValues(alpha: 0.55),
        );
        canvas.drawRect(
          band,
          Paint()
            ..color = s1Hot ? Colors.deepOrange : Colors.indigo.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.9,
        );

        // Main horizontal ruler line + ticks
        canvas.drawLine(
          Offset(leftX, axisY),
          Offset(rightX, axisY),
          Paint()
            ..color = Colors.blueGrey.shade800
            ..strokeWidth = 2.2,
        );
        for (final tx in [leftX, lowX, cx, highX, rightX]) {
          canvas.drawLine(
            Offset(tx, axisY - 8),
            Offset(tx, axisY + 8),
            Paint()
              ..color = Colors.blueGrey.shade800
              ..strokeWidth = 1.8,
          );
        }

        _drawText(canvas, data.lowerBoundLabel, Offset(lowX, axisY - 40),
            fontSize: 10.6, color: Colors.indigo.shade900, pillBg: true);
        _drawText(canvas, data.upperBoundLabel, Offset(highX, axisY - 40),
            fontSize: 10.6, color: Colors.indigo.shade900, pillBg: true);
        _drawText(canvas, data.measurementLabel, Offset(cx, axisY + 40),
            fontSize: 11.0, color: Colors.deepPurple.shade900, pillBg: true);
        _drawText(canvas, data.absErrorLabel, Offset(cx, axisY - 12),
            fontSize: 10.2,
            color: s2Hot ? Colors.deepOrange.shade900 : Colors.orange.shade900);

        // Bottom Percentage Error Summary Pill
        _drawText(
          canvas,
          data.pctErrorBadge,
          Offset(cx, size.height - 16),
          fontSize: 11.2,
          color: s3Hot ? Colors.deepOrange.shade900 : Colors.green.shade900,
          pillBg: true,
          pillColor: s3Hot ? Colors.amber.shade100 : Colors.green.shade50,
        );
        break;

      case PercentageErrorVisualKind.trueVsMeasuredGaugeBoard:
        _drawText(
          canvas,
          'True Value vs. Measured Value Comparison',
          Offset(cx, 16),
          fontSize: 11.4,
          color: Colors.deepPurple.shade900,
        );

        final double maxVal =
        math.max(data.trueNumeric, data.measuredNumeric).clamp(0.001, 1e18);
        final double maxBarW = math.min(size.width * 0.56, 330.0);
        final double barLeft = cx - maxBarW / 2;

        final double trueW = (data.trueNumeric / maxVal) * maxBarW;
        final double measW = (data.measuredNumeric / maxVal) * maxBarW;

        final Rect trueBar = Rect.fromLTWH(barLeft, 44, trueW, 34);
        final Rect measBar = Rect.fromLTWH(barLeft, 94, measW, 34);

        canvas.drawRRect(
          RRect.fromRectAndRadius(trueBar, const Radius.circular(6)),
          Paint()..color = Colors.deepPurple.shade100,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(trueBar, const Radius.circular(6)),
          Paint()
            ..color = Colors.deepPurple.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );
        _drawText(canvas, data.trueValueLabel,
            Offset(barLeft + maxBarW / 2, 61),
            fontSize: 11.0, color: Colors.deepPurple.shade900, pillBg: true);

        canvas.drawRRect(
          RRect.fromRectAndRadius(measBar, const Radius.circular(6)),
          Paint()
            ..color = s1Hot
                ? Colors.amber.shade100
                : (data.isOverestimate ? Colors.orange.shade100 : Colors.teal.shade100),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(measBar, const Radius.circular(6)),
          Paint()
            ..color = s1Hot
                ? Colors.deepOrange
                : (data.isOverestimate ? Colors.orange.shade800 : Colors.teal.shade800)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );
        _drawText(canvas, data.measuredValueLabel,
            Offset(barLeft + maxBarW / 2, 111),
            fontSize: 11.0, color: Colors.black87, pillBg: true);

        // Bottom Error & % Error Callout
        final Rect resBox = Rect.fromCenter(
          center: Offset(cx, 174),
          width: math.min(size.width - 56, 460.0),
          height: 46,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(resBox, const Radius.circular(8)),
          Paint()
            ..color = s2Hot || s3Hot ? Colors.amber.shade100 : Colors.green.shade50,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(resBox, const Radius.circular(8)),
          Paint()
            ..color = s2Hot || s3Hot ? Colors.deepOrange : Colors.green.shade800
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        _drawText(
          canvas,
          '${data.signedErrorLabel}   →   ${data.pctExactAndDecLabel}',
          resBox.center,
          fontSize: 11.4,
          color: Colors.green.shade900,
        );
        break;

      case PercentageErrorVisualKind.compoundAreaErrorBoard:
        _drawText(
          canvas,
          'Compound Error: Side Error vs. Area Error Overlay',
          Offset(cx, 16),
          fontSize: 11.4,
          color: Colors.deepPurple.shade900,
        );

        final double maxDim = math.max(
          math.max(data.trueSide1, data.measSide1),
          math.max(data.trueSide2, data.measSide2),
        );
        final double scale = math.min(124.0 / math.max(maxDim, 0.01), 36.0);
        final double tW = (data.trueSide1 * scale).clamp(50.0, 140.0);
        final double tH = (data.trueSide2 * scale).clamp(50.0, 140.0);
        final double mW = (data.measSide1 * scale).clamp(44.0, 148.0);
        final double mH = (data.measSide2 * scale).clamp(44.0, 148.0);

        final double leftX = size.width * 0.16;
        final double topY = 44.0;

        final Rect trueRect = Rect.fromLTWH(leftX, topY, tW, tH);
        final Rect measRect = Rect.fromLTWH(leftX, topY, mW, mH);

        canvas.drawRect(
          trueRect,
          Paint()..color = Colors.deepPurple.shade50,
        );
        canvas.drawRect(
          trueRect,
          Paint()
            ..color = Colors.deepPurple.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );

        canvas.drawRect(
          measRect,
          Paint()..color = Colors.orange.shade200.withValues(alpha: 0.45),
        );
        canvas.drawRect(
          measRect,
          Paint()
            ..color = s1Hot ? Colors.deepOrange : Colors.orange.shade800
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );

        // Right-side summary cards
        final double cardX = size.width * 0.68;
        final double cardW = math.min(size.width * 0.44, 240.0);

        final Rect c1 = Rect.fromCenter(
            center: Offset(cardX, 66), width: cardW, height: 38);
        final Rect c2 = Rect.fromCenter(
            center: Offset(cardX, 114), width: cardW, height: 38);
        final Rect c3 = Rect.fromCenter(
            center: Offset(cardX, 166), width: cardW, height: 42);

        canvas.drawRRect(
          RRect.fromRectAndRadius(c1, const Radius.circular(8)),
          Paint()..color = Colors.deepPurple.shade50,
        );
        _drawText(canvas, data.trueAreaLabel, c1.center,
            fontSize: 10.6, color: Colors.deepPurple.shade900);

        canvas.drawRRect(
          RRect.fromRectAndRadius(c2, const Radius.circular(8)),
          Paint()..color = Colors.amber.shade50,
        );
        _drawText(canvas, data.measAreaLabel, c2.center,
            fontSize: 10.6, color: Colors.orange.shade900);

        canvas.drawRRect(
          RRect.fromRectAndRadius(c3, const Radius.circular(8)),
          Paint()
            ..color = s3Hot ? Colors.amber.shade100 : Colors.green.shade50,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(c3, const Radius.circular(8)),
          Paint()
            ..color = s3Hot ? Colors.deepOrange : Colors.green.shade800
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );
        _drawText(
          canvas,
          '${data.sidePctErrorLabel}   |   ${data.areaPctErrorLabel}',
          c3.center,
          fontSize: 10.0,
          color: Colors.green.shade900,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _PercentageErrorBoardPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}