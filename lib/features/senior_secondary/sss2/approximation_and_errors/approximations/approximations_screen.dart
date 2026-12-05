import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/services/math_ai_service.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'approximations_logic.dart';
import 'approximations_models.dart';

class ApproximationsScreen extends StatefulWidget {
  const ApproximationsScreen({super.key});

  @override
  State<ApproximationsScreen> createState() => _ApproximationsScreenState();
}

class _ApproximationsScreenState extends State<ApproximationsScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Approximations Builder
  int _toolMode = 0; // 0..4
  int _subOption = 0;
  int _placeValueIndex = 0;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();
  final TextEditingController _unitCtrl = TextEditingController();

  ApproximationResult? _result;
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
    _unitCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _unitCtrl.clear();
  }

  void _applyPreset(ApproximationPreset p) {
    setState(() {
      _toolMode = p.toolMode;
      _subOption = p.subOption;
      _placeValueIndex = p.placeValueIndex;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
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
            'Please enter an approximation / rounding question or upload a photo.',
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
      You are a strict JSON extractor for SS2 Mathematics — Numerical Processes (2): Approximations (Rounding, Significant Figures, Range of Values, Rough Estimation).
      Choose toolMode:
      - toolMode 0 (Decimal Places or Place-Value Rounding):
        * subOption 0 (Decimal places): p1 = number string (e.g. "163.864"), p2 = number of d.p. (e.g. "2").
        * subOption 1 (Nearest whole/10/100/1000/10000/100000/million/billion): p1 = number string, placeValueIndex = 0 (whole), 1 (10), 2 (100), 3 (1000), 4 (10000), 5 (100000), 6 (million), 7 (billion).
      - toolMode 1 (Significant Figures Rounding):
        * p1 = number string (e.g. "0.002487"), p2 = count of s.f. (e.g. "2").
      - toolMode 2 (Range of Values / Upper & Lower Bounds):
        * p1 = rounded value (e.g. "13"), p2 = rounding unit step u (e.g. "1" for nearest whole/billion, "0.1" for 1 d.p., "10" for nearest 10), unit = optional suffix (e.g. "billion", "m").
      - toolMode 3 (1 s.f. Rough Estimation & Order-of-Magnitude Check):
        * subOption 0 (Quotient (a * b) / c): p1 = a, p2 = b, p3 = c.
        * subOption 1 (Product a * b): p1 = a, p2 = b.
        * subOption 2 (Sum of comma-separated list rounded to step): p1 = comma-separated numbers, p2 = rounding step (e.g. "100000").
      - toolMode 4 (Rounding & Significant Zeros Concept Guide).

      Return ONLY valid JSON:
      {"toolMode": 1, "subOption": 0, "placeValueIndex": 0, "p1": "0.002487", "p2": "2", "p3": "", "unit": ""}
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
        _subOption = ((jsonMap['subOption'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _placeValueIndex = ((jsonMap['placeValueIndex'] as num?)?.toInt() ?? 0)
            .clamp(0, ApproximationsLogic.placeValues.length - 1);
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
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
    final res = ApproximationsLogic.solve(
      toolMode: _toolMode,
      subOption: _subOption,
      placeValueIndex: _placeValueIndex,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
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
        if (_subOption == 0) {
          return '${s(_p1Ctrl, fb: "163.864")} \\xrightarrow{\\text{to } ${s(_p2Ctrl, fb: "2")} \\text{ d.p.}} \\text{Rounded Value}';
        } else {
          final pvLabel = ApproximationsLogic
              .placeValues[_placeValueIndex].label
              .split('(')
              .first
              .trim();
          return '${s(_p1Ctrl, fb: "163.864")} \\xrightarrow{\\text{$pvLabel}} \\text{Rounded Value}';
        }
      case 1:
        return '${s(_p1Ctrl, fb: "0.002487")} \\xrightarrow{\\text{to } ${s(_p2Ctrl, fb: "2")} \\text{ s.f.}} \\text{Rounded Value}';
      case 2:
        final v = s(_p1Ctrl, fb: '13');
        final u = s(_p2Ctrl, fb: '1');
        return '$v \\pm \\frac{$u}{2} \\longrightarrow [\\text{Lower Bound}, \\; \\text{Upper Bound})';
      case 3:
        if (_subOption == 0) {
          return '\\frac{${s(_p1Ctrl, fb: "1.386")} \\times ${s(_p2Ctrl, fb: "0.0894")}}{${s(_p3Ctrl, fb: "15.67")}} \\longrightarrow \\text{Exact vs. 1 s.f. Estimate}';
        } else if (_subOption == 1) {
          return '${s(_p1Ctrl, fb: "3655")} \\times ${s(_p2Ctrl, fb: "12")} \\longrightarrow \\text{Exact vs. 1 s.f. Estimate}';
        } else {
          return '\\sum (\\text{Rounded Entries}) \\longrightarrow \\text{Estimated Total}';
        }
      default:
        return '\\text{0–4 Round Down } \\downarrow \\quad | \\quad \\text{5–9 Round Up } \\uparrow';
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
    const presets = ApproximationsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS2 Examples 1–6 & Exercise 4a Problems (1-Tap):",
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
                    Icons.tune_rounded,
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
      (id: 0, title: 'd.p. & Place', sub: 'Decimal Places &\nNearest 10/100/…'),
      (id: 1, title: 'Sig. Figures', sub: '1st..kth s.f. &\nZero Rules'),
      (id: 2, title: 'Bounds Range', sub: 'Lower & Upper\nLimits (± u/2)'),
      (id: 3, title: '1 s.f. Estimate', sub: 'Rough Check &\nOrder of Mag.'),
      (id: 4, title: 'Concept Guide', sub: 'Rounding & 3\nZero Rules'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Approximations Tool:"),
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
                      _placeValueIndex = 0;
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
            label: 'Live Approximation Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Digits 0–4 round down (unchanged); digits 5–9 round up (+1). Leading zeros in decimals like 0.002487 are NOT significant!',
          ),
          const SizedBox(height: 12),

          if (_toolMode == 0) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Decimal Places (d.p.)'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _p2Ctrl.clear();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Nearest Whole / 10 / 100 / …'),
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
            if (_subOption == 0) ...[
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: slot(
                      _p1Ctrl,
                      'Number to Round',
                      'e.g. 163.864 or 18.954',
                      kb: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      'Decimal Places',
                      'e.g. 1 or 2',
                      kb: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ] else ...[
              slot(
                _p1Ctrl,
                'Number to Round',
                'e.g. 163.864 or 2748924000',
                kb: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                initialValue: _placeValueIndex,
                decoration: InputDecoration(
                  labelText: 'Target Place Value',
                  labelStyle: const TextStyle(color: Colors.deepPurple),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                items: [
                  for (int i = 0; i < ApproximationsLogic.placeValues.length; i++)
                    DropdownMenuItem(
                      value: i,
                      child: Text(
                        ApproximationsLogic.placeValues[i].label,
                        style: const TextStyle(fontSize: 13.5),
                      ),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _placeValueIndex = v);
                },
              ),
            ],
            const SizedBox(height: 10),
            slot(
              _unitCtrl,
              'Unit / Currency (Optional)',
              'e.g. ₦, m, cm, km²',
            ),
          ] else if (_toolMode == 1) ...[
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: slot(
                    _p1Ctrl,
                    'Number to Round',
                    'e.g. 0.002487, 8.026, 50.95',
                    kb: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    'Sig. Figs (s.f.)',
                    'e.g. 1, 2, 3',
                    kb: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            slot(
              _unitCtrl,
              'Unit / Currency (Optional)',
              'e.g. ₦, m, km²',
            ),
          ] else if (_toolMode == 2) ...[
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    'Rounded Value (x)',
                    'e.g. 13 or 2.8',
                    kb: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    'Rounding Unit (u)',
                    'e.g. 1, 0.1, 10',
                    kb: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            slot(
              _unitCtrl,
              'Scale / Unit (Optional)',
              'e.g. billion, million, m, cm',
            ),
          ] else if (_toolMode == 3) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('(a × b) ÷ c (Ex. 6)'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Product a × b'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Sum Data List (Q9)'),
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
            if (_subOption == 0)
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Num. a', 'e.g. 1.386')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Num. b', 'e.g. 0.0894')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p3Ctrl, 'Denom. c', 'e.g. 15.67')),
                ],
              )
            else if (_subOption == 1) ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Factor a', 'e.g. 3655')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Factor b', 'e.g. 12')),
                ],
              ),
              const SizedBox(height: 10),
              slot(_unitCtrl, 'Unit / Currency (Optional)', 'e.g. ₦ or billion'),
            ] else ...[
              slot(
                _p1Ctrl,
                'Numbers (Comma-Separated)',
                'e.g. 320120, 269546, 532705, 501992, 646155',
              ),
              const SizedBox(height: 10),
              slot(
                _p2Ctrl,
                'Round Each To Nearest',
                'e.g. 100000 or 1000',
                kb: TextInputType.number,
              ),
            ],
          ] else ...[
            const Text(
              'Tap the button below to view the complete Section 4.1 Concept Guide on Rounding, the 3 Rules of Significant Zeros, Bounds, and 1 s.f. Estimation.',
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
                  "📐 Approximations Builder",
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
                    "Powered by Gemini 3.8 Flash! Snap a photo or type any rounding, significant-figures, bounds, or rough-estimation question.",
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
              labelText: "Approximation / Rounding Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Round off 0.002487 to 2 significant figures, or estimate (1.386 × 0.0894) / 15.67.",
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
                "Extract & Approximate Step-by-Step",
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
            icon: const Icon(Icons.tune_rounded, color: Colors.white),
            label: Text(
              _toolMode == 4
                  ? "Show Rounding & Significant Zeros Guide"
                  : "Approximate & Verify Step-by-Step",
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

  Widget _buildGivenSummaryCard(ApproximationResult res) {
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
                  'Given Data & Target Accuracy:',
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

  Widget _buildPlaybackControlBar(ApproximationResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final ApproximationStep activeInfo =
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
                        ? '**Interactive Digit-Anatomy & Cutoff Board Shown!** Tap **Step 1** or any step card below to spotlight the cutoff bar and decider digit.'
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
      ApproximationCanvasData cd,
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
                  painter: _ApproximationsBoardPainter(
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

    final ApproximationCanvasData cd = _result!.canvasData;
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
                "1. Interactive Digit-Anatomy & Approximation Board:",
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
          "2. Verified Approximation & Bounds Answers:",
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
        ..._result!.steps.map((ApproximationStep st) {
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
          'Approximations',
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

/// Interactive Digit-Anatomy Cutoff Highlighter, Bounds Interval Ruler &
/// Rough-Estimate Order-of-Magnitude CustomPainter!
class _ApproximationsBoardPainter extends CustomPainter {
  final ApproximationCanvasData data;
  final int highlightStep;

  const _ApproximationsBoardPainter({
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
      case ApproximationVisualKind.digitAnatomyBoard:
        final tiles = data.digitTiles;
        if (tiles.isEmpty) return;

        _drawText(
          canvas,
          'Digit-by-Digit Cutoff Anatomy: ${data.originalDisplay}  →  ${data.roundedDisplay}',
          Offset(cx, 18),
          fontSize: 11.4,
          color: Colors.deepPurple.shade900,
        );

        final int n = tiles.length;
        const double gap = 6.0;
        final double tileW =
        math.min(48.0, (size.width - 48 - gap * (n - 1)) / n).clamp(24.0, 48.0);
        const double tileH = 48.0;
        final double totalW = n * tileW + (n - 1) * gap;
        final double startX = cx - totalW / 2;
        final double tileY = size.height * 0.44 - tileH / 2;

        for (int i = 0; i < n; i++) {
          final t = tiles[i];
          final double x = startX + i * (tileW + gap);
          final Rect r = Rect.fromLTWH(x, tileY, tileW, tileH);

          Color bg = Colors.white;
          Color border = Colors.blueGrey.shade300;
          Color fg = Colors.black87;

          switch (t.role) {
            case DigitTileRole.leadingZero:
              bg = Colors.grey.shade200;
              border = Colors.grey.shade400;
              fg = Colors.grey.shade600;
              break;
            case DigitTileRole.keptDigit:
              bg = s1Hot ? Colors.deepPurple.shade100 : Colors.deepPurple.shade50;
              border = Colors.deepPurple.shade500;
              fg = Colors.deepPurple.shade900;
              break;
            case DigitTileRole.cutoffTarget:
              bg = s1Hot || s3Hot ? Colors.teal.shade100 : Colors.teal.shade50;
              border = s1Hot || s3Hot ? Colors.deepOrange : Colors.teal.shade800;
              fg = Colors.teal.shade900;
              break;
            case DigitTileRole.deciderDigit:
              bg = s2Hot ? Colors.orange.shade200 : Colors.amber.shade100;
              border = s2Hot ? Colors.deepOrange : Colors.orange.shade800;
              fg = Colors.orange.shade900;
              break;
            case DigitTileRole.droppedOrPlaceholder:
              bg = Colors.grey.shade100;
              border = Colors.grey.shade300;
              fg = Colors.grey.shade500;
              break;
            case DigitTileRole.decimalPoint:
            case DigitTileRole.signChar:
              bg = Colors.transparent;
              border = Colors.transparent;
              fg = Colors.deepPurple.shade900;
              break;
          }

          if (t.role != DigitTileRole.decimalPoint &&
              t.role != DigitTileRole.signChar) {
            canvas.drawRRect(
              RRect.fromRectAndRadius(r, const Radius.circular(8)),
              Paint()..color = bg,
            );
            canvas.drawRRect(
              RRect.fromRectAndRadius(r, const Radius.circular(8)),
              Paint()
                ..color = border
                ..style = PaintingStyle.stroke
                ..strokeWidth = (t.role == DigitTileRole.cutoffTarget ||
                    t.role == DigitTileRole.deciderDigit)
                    ? 2.2
                    : 1.4,
            );
          }

          _drawText(
            canvas,
            t.char,
            r.center,
            fontSize: t.role == DigitTileRole.decimalPoint ? 22.0 : 17.5,
            color: fg,
          );

          if (t.topBadge.isNotEmpty) {
            _drawText(
              canvas,
              t.topBadge,
              Offset(r.center.dx, tileY - 12),
              fontSize: 8.8,
              color: t.role == DigitTileRole.deciderDigit
                  ? Colors.orange.shade900
                  : (t.role == DigitTileRole.cutoffTarget
                  ? Colors.teal.shade900
                  : Colors.blueGrey.shade700),
            );
          }
          if (t.bottomLabel.isNotEmpty) {
            _drawText(
              canvas,
              t.bottomLabel,
              Offset(r.center.dx, tileY + tileH + 12),
              fontSize: 8.8,
              color: t.role == DigitTileRole.deciderDigit
                  ? Colors.deepOrange.shade900
                  : Colors.blueGrey.shade700,
            );
          }

          // Vertical Red Cutoff Bar right after the cutoffTarget tile
          if (t.hasCutoffAfter) {
            final double cutX = r.right + gap / 2;
            canvas.drawLine(
              Offset(cutX, tileY - 22),
              Offset(cutX, tileY + tileH + 22),
              Paint()
                ..color = Colors.red.shade700
                ..strokeWidth = 2.8,
            );
          }
        }

        // Bottom Decision Pill
        _drawText(
          canvas,
          '${data.deciderSummaryText}   →   Final Answer: ${data.roundedDisplay}',
          Offset(cx, size.height * 0.84),
          fontSize: 11.4,
          color: s3Hot ? Colors.deepOrange.shade900 : Colors.green.shade900,
          pillBg: true,
          pillColor: s3Hot ? Colors.amber.shade100 : Colors.green.shade50,
        );
        break;

      case ApproximationVisualKind.rangeNumberLineBoard:
        _drawText(
          canvas,
          'Range of Actual Values Around ${data.centerValueLabel} (${data.toleranceLabel})',
          Offset(cx, 18),
          fontSize: 11.4,
          color: Colors.deepPurple.shade900,
        );

        final double axisY = size.height * 0.56;
        final double leftX = size.width * 0.14;
        final double rightX = size.width * 0.86;
        final double lowX = size.width * 0.30;
        final double highX = size.width * 0.70;

        // Shaded uncertainty interval box (emulating Textbook Fig. 4.1!)
        final Rect band = Rect.fromLTRB(lowX, axisY - 28, highX, axisY + 28);
        canvas.drawRect(
          band,
          Paint()
            ..color = s3Hot
                ? Colors.amber.shade100.withValues(alpha: 0.75)
                : Colors.indigo.shade100.withValues(alpha: 0.55),
        );
        canvas.drawRect(
          band,
          Paint()
            ..color = s3Hot ? Colors.deepOrange : Colors.indigo.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );

        // Main horizontal number line
        canvas.drawLine(
          Offset(leftX, axisY),
          Offset(rightX, axisY),
          Paint()
            ..color = Colors.blueGrey.shade800
            ..strokeWidth = 2.2,
        );

        // Filled dot at Lower Bound (inclusive ≤), Open dot at Upper Bound (strict <)
        canvas.drawCircle(
          Offset(lowX, axisY),
          6.0,
          Paint()..color = s2Hot ? Colors.deepOrange : Colors.green.shade800,
        );
        canvas.drawCircle(
          Offset(highX, axisY),
          6.0,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          Offset(highX, axisY),
          6.0,
          Paint()
            ..color = s3Hot ? Colors.deepOrange : Colors.red.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );
        canvas.drawCircle(
          Offset(cx, axisY),
          5.0,
          Paint()..color = Colors.deepPurple.shade800,
        );

        _drawText(canvas, 'Lower Bound\n${data.lowerBoundLabel}',
            Offset(lowX, axisY - 46),
            fontSize: 10.4, color: Colors.green.shade900, pillBg: true);
        _drawText(canvas, 'Upper Bound\n${data.upperBoundLabel}',
            Offset(highX, axisY - 46),
            fontSize: 10.4, color: Colors.red.shade900, pillBg: true);
        _drawText(canvas, 'Rounded: ${data.centerValueLabel}',
            Offset(cx, axisY + 42),
            fontSize: 10.8, color: Colors.deepPurple.shade900, pillBg: true);
        _drawText(canvas, data.rangeNoteLabel, Offset(cx, size.height - 16),
            fontSize: 10.6,
            color: Colors.indigo.shade900,
            pillBg: true,
            pillColor: Colors.indigo.shade50);
        break;

      case ApproximationVisualKind.estimationOrderBoard:
        _drawText(
          canvas,
          'Exact Calculator Result vs. 1 s.f. Rough Estimate Check',
          Offset(cx, 16),
          fontSize: 11.4,
          color: Colors.deepPurple.shade900,
        );

        final double cardW = math.min((size.width - 68) / 2, 260.0);
        final Rect leftBox = Rect.fromLTWH(cx - cardW - 12, 38, cardW, 92);
        final Rect rightBox = Rect.fromLTWH(cx + 12, 38, cardW, 92);

        // Left Card: 1 s.f. Rough Estimate
        canvas.drawRRect(
          RRect.fromRectAndRadius(leftBox, const Radius.circular(10)),
          Paint()..color = s2Hot ? Colors.amber.shade100 : Colors.amber.shade50,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(leftBox, const Radius.circular(10)),
          Paint()
            ..color = s2Hot ? Colors.deepOrange : Colors.orange.shade800
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        _drawText(canvas, '1 s.f. Rough Estimate',
            Offset(leftBox.center.dx, leftBox.top + 18),
            fontSize: 10.4, color: Colors.orange.shade900);
        _drawText(canvas, data.roughExprPlain,
            Offset(leftBox.center.dx, leftBox.top + 44),
            fontSize: 10.4, color: Colors.black87);
        _drawText(canvas, '= ${data.roughResultPlain}',
            Offset(leftBox.center.dx, leftBox.top + 72),
            fontSize: 13.0, color: Colors.orange.shade900);

        // Right Card: Exact Calculator Value
        canvas.drawRRect(
          RRect.fromRectAndRadius(rightBox, const Radius.circular(10)),
          Paint()
            ..color = s1Hot ? Colors.deepPurple.shade100 : Colors.deepPurple.shade50,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rightBox, const Radius.circular(10)),
          Paint()
            ..color = s1Hot ? Colors.deepOrange : Colors.deepPurple.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        _drawText(canvas, 'Exact Calculator Value',
            Offset(rightBox.center.dx, rightBox.top + 18),
            fontSize: 10.4, color: Colors.deepPurple.shade900);
        _drawText(canvas, data.exactExprPlain,
            Offset(rightBox.center.dx, rightBox.top + 44),
            fontSize: 10.4, color: Colors.black87);
        _drawText(canvas, '= ${data.exactResultPlain}',
            Offset(rightBox.center.dx, rightBox.top + 72),
            fontSize: 13.0, color: Colors.deepPurple.shade900);

        // Bottom Order-of-Magnitude Verification Banner
        final Rect botBox = Rect.fromCenter(
          center: Offset(cx, 174),
          width: math.min(size.width - 56, 460.0),
          height: 44,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(botBox, const Radius.circular(8)),
          Paint()
            ..color = data.orderMatches
                ? (s3Hot ? Colors.green.shade100 : Colors.green.shade50)
                : Colors.red.shade50,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(botBox, const Radius.circular(8)),
          Paint()
            ..color = data.orderMatches
                ? (s3Hot ? Colors.deepOrange : Colors.green.shade800)
                : Colors.red.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        _drawText(
          canvas,
          data.orderMatchBadge,
          botBox.center,
          fontSize: 11.4,
          color: data.orderMatches ? Colors.green.shade900 : Colors.red.shade900,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ApproximationsBoardPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}