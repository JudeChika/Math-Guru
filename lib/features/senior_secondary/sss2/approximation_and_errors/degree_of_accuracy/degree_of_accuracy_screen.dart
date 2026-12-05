import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/services/math_ai_service.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'degree_of_accuracy_logic.dart';
import 'degree_of_accuracy_models.dart';

class DegreeOfAccuracyScreen extends StatefulWidget {
  const DegreeOfAccuracyScreen({super.key});

  @override
  State<DegreeOfAccuracyScreen> createState() => _DegreeOfAccuracyScreenState();
}

class _DegreeOfAccuracyScreenState extends State<DegreeOfAccuracyScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Degree of Accuracy Builder
  int _toolMode = 0; // 0..4
  int _subOption = 0;
  int _exprType = 0;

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

  DegreeOfAccuracyResult? _result;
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

  void _applyPreset(DegreeOfAccuracyPreset p) {
    setState(() {
      _toolMode = p.toolMode;
      _subOption = p.subOption;
      _exprType = p.exprType;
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
            'Please enter a degree-of-accuracy question or upload a photo.',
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
      You are a strict JSON extractor for SS2 Mathematics — Degree of Accuracy (Section 4.3 & Exercise 4c).
      Choose toolMode:
      - toolMode 0 (Geometry & Mensuration Accuracy):
        * subOption 0 (Circle area π r^2): p1 = radius r, p2 = π (default "3.14"), unit = "cm" or "m".
        * subOption 1 (Sphere volume (4/3) π r^3): p1 = radius r, p2 = π (default "3.14"), unit = "cm".
        * subOption 2 (Right-triangle hypotenuse √(a^2 + b^2)): p1 = side a, p2 = side b, unit = "cm" or "m".
        * subOption 3 (Room wall & floor diagonals): p1 = Length L, p2 = Width W, p3 = Height H, unit = "m".
      - toolMode 1 (Speed, Time & Quotient Bounds):
        * subOption 0 (Journey d km in h hours m min s sec -> nearest 1/4 hr & 1 s.f. speed): p1 = d, p2 = h, p3 = m, p4 = s.
        * subOption 1 (Rounded distance & time speed estimate & bounds): p1 = distance, p2 = distUnit u_D (e.g. "1000"), p3 = time, p4 = timeUnit u_T (e.g. "1").
      - toolMode 2 (Scientific expression evaluation):
        * exprType: 0 = π*√a, 1 = 2π*a, 2 = a^3, 3 = π/a, 4 = 1/√a, 5 = √a/b, 6 = a/√b.
        * p1 = a, p2 = b (or π value like "3.142" if usesPi).
      - toolMode 3 (Cardboard stack / pile thickness bounds):
        * p1 = sheet thickness in mm (e.g. "0.8"), p2 = rounding unit in mm (e.g. "0.1"), p3 = number of sheets N (e.g. "328"), p4 = target pile height in cm (e.g. "50").
      - toolMode 4 (Chapter 4 Master Summary).

      Return ONLY valid JSON:
      {"toolMode": 0, "subOption": 0, "exprType": 0, "p1": "3.5", "p2": "3.14", "p3": "", "p4": "", "unit": "cm"}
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
        _subOption = ((jsonMap['subOption'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _exprType = ((jsonMap['exprType'] as num?)?.toInt() ?? 0)
            .clamp(0, DegreeOfAccuracyLogic.expressionTypes.length - 1);
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _p4Ctrl.text = (jsonMap['p4'] ?? '').toString();
        final String u = (jsonMap['unit'] ?? 'cm').toString().trim();
        _unitCtrl.text = u.isEmpty ? 'cm' : u;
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
    final res = DegreeOfAccuracyLogic.solve(
      toolMode: _toolMode,
      subOption: _subOption,
      exprType: _exprType,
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
        if (_subOption == 0) {
          return 'A = (${s(_p2Ctrl, fb: "3.14")}) \\times (${s(_p1Ctrl, fb: "3.5")})^2 \\longrightarrow \\text{Round to Least Input s.f.}';
        } else if (_subOption == 1) {
          return 'V = \\frac{4}{3}(${s(_p2Ctrl, fb: "3.14")})(${s(_p1Ctrl, fb: "21")})^3 \\longrightarrow \\text{Round to Least Input s.f.}';
        } else if (_subOption == 2) {
          return '|AC| = \\sqrt{(${s(_p1Ctrl, fb: "45")})^2 + (${s(_p2Ctrl, fb: "124")})^2}';
        } else {
          return 'L = ${s(_p1Ctrl, fb: "4.6")}, \\; W = ${s(_p2Ctrl, fb: "3.7")}, \\; H = ${s(_p3Ctrl, fb: "3.2")} \\longrightarrow \\text{Wall \\& Floor Diagonals}';
        }
      case 1:
        if (_subOption == 0) {
          return 'd = ${s(_p1Ctrl, fb: "100")}\\text{ km}, \\; t = ${s(_p2Ctrl, fb: "1")}\\text{h } ${s(_p3Ctrl, fb: "38")}\\text{m } ${s(_p4Ctrl, fb: "45")}\\text{s} \\longrightarrow \\text{Speed (1 s.f.)}';
        }
        return 'v = \\frac{${s(_p1Ctrl, fb: "5000")}\\text{ km}}{${s(_p3Ctrl, fb: "6")}\\text{ h}} \\longrightarrow \\text{Estimate \\& Quotient Bounds}';
      case 2:
        final spec = DegreeOfAccuracyLogic.expressionTypes[_exprType];
        return '${spec.templateLaTeX} \\longrightarrow \\text{Evaluate Full \\& Round to Appropriate s.f.}';
      case 3:
        return 't = ${s(_p1Ctrl, fb: "0.8")}\\text{ mm} \\pm \\frac{${s(_p2Ctrl, fb: "0.1")}}{2} \\longrightarrow ${s(_p3Ctrl, fb: "328")}\\text{ sheets \\& } ${s(_p4Ctrl, fb: "50")}\\text{ cm pile}';
      default:
        return '\\text{Chapter 4 Master Summary: All 6 Approximation \\& Error Rules (p. 47)}';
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
    const presets = DegreeOfAccuracyLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS2 Example 11, Exercise 4c Q1–Q8 & Chapter Summary (1-Tap):",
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
                    Icons.verified_outlined,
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
      (id: 0, title: 'Geometry & Area', sub: 'Circle, Sphere,\nRight △ & Room'),
      (id: 1, title: 'Speed & Time', sub: 'Nearest ¼ h &\nSpeed Bounds'),
      (id: 2, title: 'Tables / Calc.', sub: 'π, √a & Powers\n(Ex. 4c Q4–Q5)'),
      (id: 3, title: 'Stack Bounds', sub: 'Sheet Pile Min\n& Max (Q6)'),
      (id: 4, title: 'Ch. 4 Summary', sub: 'All 6 Rules\n(Page 47)'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Degree of Accuracy Tool:"),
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
                      _exprType = 0;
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
            label: 'Live Degree of Accuracy Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Rule #6 (p. 47): Never round intermediate values, and never give a final answer to MORE s.f. than the least accurate input!',
          ),
          const SizedBox(height: 12),

          if (_toolMode == 0) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Circle Area (Ex. 11)'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Sphere Volume (Q2)'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Right △ Hypotenuse (Q3)'),
                  selected: _subOption == 2,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 2;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Room Diagonals (Q7)'),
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
            if (_subOption == 0 || _subOption == 1) ...[
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      'Radius r',
                      _subOption == 0 ? 'e.g. 3.5' : 'e.g. 21',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      'Value of π (default 3.14)',
                      'e.g. 3.14 or 3.142',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              slot(_unitCtrl, 'Unit (defaults to cm)', 'e.g. cm or m'),
            ] else if (_subOption == 2) ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Side AB', 'e.g. 45')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Side BC', 'e.g. 124')),
                ],
              ),
              const SizedBox(height: 10),
              slot(_unitCtrl, 'Unit (defaults to cm)', 'e.g. cm or m'),
            ] else ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Length L', 'e.g. 4.6')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Width W', 'e.g. 3.7')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p3Ctrl, 'Height H', 'e.g. 3.2')),
                ],
              ),
              const SizedBox(height: 10),
              slot(_unitCtrl, 'Unit (defaults to m)', 'e.g. m'),
            ],
          ] else if (_toolMode == 1) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('h : min : s → Nearest ¼ h (Q1)'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Speed Estimate & Bounds (Q8)'),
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
            if (_subOption == 0) ...[
              slot(_p1Ctrl, 'Distance (km)', 'e.g. 100'),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: slot(_p2Ctrl, 'Hours', 'e.g. 1')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p3Ctrl, 'Minutes', 'e.g. 38')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p4Ctrl, 'Seconds', 'e.g. 45')),
                ],
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Distance (km)', 'e.g. 5000')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Dist. Unit u_D', 'e.g. 1000')),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: slot(_p3Ctrl, 'Time (hours)', 'e.g. 6')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p4Ctrl, 'Time Unit u_T', 'e.g. 1')),
                ],
              ),
            ],
          ] else if (_toolMode == 2) ...[
            DropdownButtonFormField<int>(
              initialValue: _exprType,
              decoration: InputDecoration(
                labelText: 'Expression Pattern (Exercise 4c Q4 & Q5)',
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
                for (int i = 0; i < DegreeOfAccuracyLogic.expressionTypes.length; i++)
                  DropdownMenuItem(
                    value: i,
                    child: Text(
                      DegreeOfAccuracyLogic.expressionTypes[i].label,
                      style: const TextStyle(fontSize: 13.5),
                    ),
                  ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _exprType = v);
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    'Value of a',
                    'e.g. 3, 5.289, 2.41, 110, 80',
                  ),
                ),
                if (DegreeOfAccuracyLogic.expressionTypes[_exprType].usesPi ||
                    DegreeOfAccuracyLogic.expressionTypes[_exprType].needsB) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      DegreeOfAccuracyLogic.expressionTypes[_exprType].usesPi
                          ? 'Value of π (default 3.142)'
                          : 'Value of b',
                      DegreeOfAccuracyLogic.expressionTypes[_exprType].usesPi
                          ? 'e.g. 3.142'
                          : 'e.g. 9 or 12.5',
                    ),
                  ),
                ],
              ],
            ),
          ] else if (_toolMode == 3) ...[
            Row(
              children: [
                Expanded(
                  child: slot(_p1Ctrl, 'Sheet Thickness (mm)', 'e.g. 0.8'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p2Ctrl, 'Rounding Unit u (mm)', 'e.g. 0.1'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: slot(_p3Ctrl, 'Number of Sheets (N)', 'e.g. 328'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p4Ctrl, 'Target Pile Height (cm)', 'e.g. 50'),
                ),
              ],
            ),
          ] else ...[
            const Text(
              'Tap the button below to view the complete SS2 Chapter 4 Master Summary Reference covering all 6 Approximation & Error rules (p. 47).',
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
                  "📐 Degree of Accuracy Builder",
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
                    "Powered by Gemini 3.8 Flash! Snap a photo or type any SS2/WAEC Degree of Accuracy question (circle area, sphere volume, triangle/room diagonals, speed/time, or cardboard stack bounds).",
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
              labelText: "Degree of Accuracy Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Calculate the area of a circle of radius 3.5 cm (take π = 3.14), or a sheet of cardboard is 0.8 mm thick...",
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
                "Extract & Calculate with Appropriate Accuracy",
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
            icon: const Icon(Icons.verified_outlined, color: Colors.white),
            label: Text(
              _toolMode == 4
                  ? "Show Complete Chapter 4 Summary"
                  : "Calculate & Verify Degree of Accuracy",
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

  Widget _buildGivenSummaryCard(DegreeOfAccuracyResult res) {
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
                  'Given Data & Limiting Precision Check:',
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

  Widget _buildPlaybackControlBar(DegreeOfAccuracyResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final DegreeOfAccuracyStep activeInfo =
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
                        ? '**Interactive Precision & Accuracy Board Shown!** Tap **Step 1** or any step card below to spotlight each stage.'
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
      DegreeOfAccuracyCanvasData cd,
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
                  painter: _DegreeOfAccuracyBoardPainter(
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

    final DegreeOfAccuracyCanvasData cd = _result!.canvasData;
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
                "1. Interactive Degree of Accuracy & Precision Board:",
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
          "2. Verified Results with Appropriate Degree of Accuracy:",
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
        ..._result!.steps.map((DegreeOfAccuracyStep st) {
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
          'Degree of Accuracy',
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

/// Interactive Precision Pipeline, Right-Triangle Diagonal & Stack Bounds CustomPainter!
class _DegreeOfAccuracyBoardPainter extends CustomPainter {
  final DegreeOfAccuracyCanvasData data;
  final int highlightStep;

  const _DegreeOfAccuracyBoardPainter({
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

  void _drawBox(
      Canvas canvas,
      Rect rect, {
        required String text,
        required Color bg,
        required Color border,
        required Color textColor,
        double fontSize = 11.0,
        bool hot = false,
      }) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      Paint()..color = hot ? Colors.amber.shade100 : bg,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      Paint()
        ..color = hot ? Colors.deepOrange : border
        ..style = PaintingStyle.stroke
        ..strokeWidth = hot ? 2.4 : 1.7,
    );
    _drawText(canvas, text, rect.center, fontSize: fontSize, color: textColor);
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
      case DegreeOfAccuracyVisualKind.rightTriangleDiagonalBoard:
        _drawText(
          canvas,
          data.triangleTitle,
          Offset(cx, 16),
          fontSize: 11.4,
          color: Colors.deepPurple.shade900,
        );

        final double maxW = math.min(size.width * 0.44, 240.0);
        final double maxH = math.min(size.height * 0.56, 130.0);
        final double ratio =
        (data.sideA / math.max(data.sideB, 0.01)).clamp(0.32, 0.92);
        final double bPx = maxW;
        final double aPx = math.min(maxH, bPx * ratio);

        final Offset pB = Offset(cx + bPx / 2, size.height * 0.74);
        final Offset pC = Offset(cx - bPx / 2, pB.dy);
        final Offset pA = Offset(pB.dx, pB.dy - aPx);

        final Path tri = Path()
          ..moveTo(pA.dx, pA.dy)
          ..lineTo(pB.dx, pB.dy)
          ..lineTo(pC.dx, pC.dy)
          ..close();

        canvas.drawPath(tri, Paint()..color = Colors.deepPurple.shade50);
        canvas.drawPath(
          tri,
          Paint()
            ..color = s1Hot ? Colors.deepOrange : Colors.deepPurple.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );

        // Right-angle square marker at B
        canvas.drawRect(
          Rect.fromLTWH(pB.dx - 12, pB.dy - 12, 12, 12),
          Paint()
            ..color = Colors.orange.shade800
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );

        // Highlight hypotenuse AC
        canvas.drawLine(
          pA,
          pC,
          Paint()
            ..color = s2Hot ? Colors.deepOrange : Colors.green.shade800
            ..strokeWidth = s2Hot ? 3.4 : 2.6,
        );

        _drawText(canvas, data.sideALabel, Offset(pB.dx + 68, (pA.dy + pB.dy) / 2),
            fontSize: 10.6, color: Colors.deepPurple.shade900, pillBg: true);
        _drawText(canvas, data.sideBLabel, Offset(cx, pB.dy + 18),
            fontSize: 10.6, color: Colors.teal.shade900, pillBg: true);
        _drawText(
          canvas,
          data.hypotenuseLabel,
          Offset((pA.dx + pC.dx) / 2 - 44, (pA.dy + pC.dy) / 2 - 12),
          fontSize: 10.6,
          color: Colors.green.shade900,
          pillBg: true,
          pillColor: Colors.green.shade50,
        );
        break;

      case DegreeOfAccuracyVisualKind.stackPileBoundsBoard:
        _drawText(
          canvas,
          'Stack Bounds Propagation (${data.unitThicknessRangePlain})',
          Offset(cx, 16),
          fontSize: 11.4,
          color: Colors.deepPurple.shade900,
        );

        final double cardW = math.min((size.width - 68) / 2, 260.0);
        final Rect topL = Rect.fromLTWH(cx - cardW - 12, 38, cardW, 56);
        final Rect topR = Rect.fromLTWH(cx + 12, 38, cardW, 56);
        final Rect botL = Rect.fromLTWH(cx - cardW - 12, 110, cardW, 56);
        final Rect botR = Rect.fromLTWH(cx + 12, 110, cardW, 56);

        _drawBox(
          canvas,
          topL,
          text: '(a) ${data.minHeightLabel}',
          bg: Colors.teal.shade50,
          border: Colors.teal.shade700,
          textColor: Colors.teal.shade900,
          fontSize: 10.6,
          hot: s2Hot,
        );
        _drawBox(
          canvas,
          topR,
          text: '(a) ${data.maxHeightLabel}',
          bg: Colors.indigo.shade50,
          border: Colors.indigo.shade700,
          textColor: Colors.indigo.shade900,
          fontSize: 10.6,
          hot: s2Hot,
        );
        _drawBox(
          canvas,
          botL,
          text: '(b) ${data.maxCountLabel}',
          bg: Colors.green.shade50,
          border: Colors.green.shade800,
          textColor: Colors.green.shade900,
          fontSize: 10.8,
          hot: s3Hot,
        );
        _drawBox(
          canvas,
          botR,
          text: '(b) ${data.minCountLabel}',
          bg: Colors.amber.shade50,
          border: Colors.orange.shade800,
          textColor: Colors.orange.shade900,
          fontSize: 10.8,
          hot: s3Hot,
        );
        break;

      case DegreeOfAccuracyVisualKind.accuracyPipelineBoard:
        _drawText(
          canvas,
          'Accuracy Pipeline: Input s.f. → Unrounded Calculation → Final s.f. & Rough Check',
          Offset(cx, 16),
          fontSize: 11.2,
          color: Colors.deepPurple.shade900,
        );

        final double halfW = math.min((size.width - 68) / 2, 260.0);
        final Rect in1 = Rect.fromLTWH(cx - halfW - 12, 36, halfW, 42);
        final Rect in2 = Rect.fromLTWH(cx + 12, 36, halfW, 42);
        final Rect mid = Rect.fromCenter(
            center: Offset(cx, 108),
            width: math.min(size.width - 56, 460.0),
            height: 40);
        final Rect botL = Rect.fromLTWH(cx - halfW - 12, 142, halfW, 46);
        final Rect botR = Rect.fromLTWH(cx + 12, 142, halfW, 46);

        _drawBox(
          canvas,
          in1,
          text: data.input1Summary,
          bg: Colors.deepPurple.shade50,
          border: Colors.deepPurple.shade600,
          textColor: Colors.deepPurple.shade900,
          fontSize: 10.6,
          hot: s1Hot,
        );
        _drawBox(
          canvas,
          in2,
          text: data.input2Summary,
          bg: Colors.indigo.shade50,
          border: Colors.indigo.shade600,
          textColor: Colors.indigo.shade900,
          fontSize: 10.6,
          hot: s1Hot,
        );
        _drawBox(
          canvas,
          mid,
          text: '${data.limitingSfBadge}   •   Unrounded: ${data.unroundedValuePlain}',
          bg: Colors.amber.shade50,
          border: Colors.orange.shade800,
          textColor: Colors.orange.shade900,
          fontSize: 10.6,
          hot: s2Hot,
        );
        _drawBox(
          canvas,
          botL,
          text: 'Final: ${data.finalRoundedPlain}',
          bg: Colors.green.shade50,
          border: Colors.green.shade800,
          textColor: Colors.green.shade900,
          fontSize: 11.0,
          hot: s3Hot,
        );
        _drawBox(
          canvas,
          botR,
          text: data.roughEstimatePlain,
          bg: Colors.teal.shade50,
          border: Colors.teal.shade700,
          textColor: Colors.teal.shade900,
          fontSize: 10.4,
          hot: s3Hot,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _DegreeOfAccuracyBoardPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}