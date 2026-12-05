import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/services/math_ai_service.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'the_sine_rule_logic.dart';
import 'the_sine_rule_models.dart';

class TheSineRuleScreen extends StatefulWidget {
  const TheSineRuleScreen({super.key});

  @override
  State<TheSineRuleScreen> createState() => _TheSineRuleScreenState();
}

class _TheSineRuleScreenState extends State<TheSineRuleScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Sine Rule Builder
  int _toolMode = 0; // 0..4
  int _subOption = 0;
  String _triangleLetters = 'ABC';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();
  final TextEditingController _unitCtrl = TextEditingController();

  SineRuleResult? _result;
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

  void _applyPreset(SineRulePreset p) {
    setState(() {
      _toolMode = p.toolMode;
      _subOption = p.subOption;
      _triangleLetters = p.triangleLetters;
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
            'Please enter a Sine Rule triangle question or upload a photo.',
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
      You are a strict JSON extractor for SS2 Mathematics — The Sine Rule (Section 5.2 & Exercise 5b).
      triangleLetters: "ABC", "PQR", or "XYZ".
      Keep degrees & minutes format like "63°18'" or "101°15'" if the user wrote minutes!
      Choose toolMode:
      - toolMode 0 (Two Angles & One Side — AAS or ASA):
        * subOption 0 (ASA — given side is INCLUDED between the two given angles, e.g. B=39°, C=82°, a=6.73): p1 = first angle (B), p2 = second angle (C), p3 = included side (a).
        * subOption 1 (AAS — given side is OPPOSITE one of the two given angles, e.g. A=29°, B=36°, b=15.8): p1 = angle WITHOUT opposite side (A), p2 = angle WITH opposite side (B), p3 = known opposite side (b).
      - toolMode 1 (Two Sides & Angle Opposite One of Them — SSA, e.g. C=116°, c=17.7, a=12.5 or B=63°18', b=9.5, a=7.1):
        * p1 = known angle, p2 = side OPPOSITE the known angle, p3 = second known side.
      - toolMode 2 (Quick Single-Ratio): subOption 0 = find side, subOption 1 = find angle.
      - toolMode 3 (Formal proof of the Sine Rule).
      - toolMode 4 (When to use the Sine Rule guide).

      Return ONLY valid JSON:
      {"toolMode": 1, "subOption": 0, "triangleLetters": "ABC", "p1": "63°18'", "p2": "9.5", "p3": "7.1", "unit": "cm"}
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

      final String tl = (jsonMap['triangleLetters'] ?? 'ABC').toString().toUpperCase();
      setState(() {
        _toolMode = ((jsonMap['toolMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _subOption = ((jsonMap['subOption'] as num?)?.toInt() ?? 0).clamp(0, 1);
        _triangleLetters = (tl == 'PQR' || tl == 'XYZ') ? tl : 'ABC';
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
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
    final res = SineRuleLogic.solve(
      toolMode: _toolMode,
      subOption: _subOption,
      triangleLetters: _triangleLetters,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      unitRaw: _unitCtrl.text.trim().isEmpty ? 'cm' : _unitCtrl.text.trim(),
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

  String _previewRaw(TextEditingController c, String fb) {
    final t = c.text.trim();
    if (t.isEmpty) return fb;
    return t.replaceAll('°', '^\\circ');
  }

  String _buildLivePreviewLaTeX() {
    final String v1 = _triangleLetters[0];
    final String v2 = _triangleLetters[1];
    final String v3 = _triangleLetters[2];
    final String s1 = v1.toLowerCase();
    final String s2 = v2.toLowerCase();
    final String s3 = v3.toLowerCase();

    switch (_toolMode) {
      case 0:
        if (_subOption == 0) {
          return '$v2 = ${_previewRaw(_p1Ctrl, "39^\\circ")}, \\; $v3 = ${_previewRaw(_p2Ctrl, "82^\\circ")}, \\; $s1 = ${_previewRaw(_p3Ctrl, "6.73")} \\longrightarrow \\text{Solve } \\triangle $v1$v2$v3';
        }
        return '$v1 = ${_previewRaw(_p1Ctrl, "29^\\circ")}, \\; $v2 = ${_previewRaw(_p2Ctrl, "36^\\circ")}, \\; $s2 = ${_previewRaw(_p3Ctrl, "15.8")} \\longrightarrow \\text{Solve } \\triangle $v1$v2$v3';
      case 1:
        return '\\frac{\\sin $v2}{${_previewRaw(_p3Ctrl, s2)}} = \\frac{\\sin(${_previewRaw(_p1Ctrl, v1)})}{${_previewRaw(_p2Ctrl, s1)}} \\longrightarrow $v2, \\; $v3, \\; $s3';
      case 2:
        if (_subOption == 0) {
          return '\\frac{b}{\\sin(${_previewRaw(_p3Ctrl, "B")})} = \\frac{${_previewRaw(_p1Ctrl, "a")}}{\\sin(${_previewRaw(_p2Ctrl, "A")})} \\longrightarrow b';
        }
        return '\\frac{\\sin B}{${_previewRaw(_p3Ctrl, "b")}} = \\frac{\\sin(${_previewRaw(_p2Ctrl, "A")})}{${_previewRaw(_p1Ctrl, "a")}} \\longrightarrow B';
      case 3:
        return '\\text{Formal Proof: } \\frac{a}{\\sin A} = \\frac{b}{\\sin B} = \\frac{c}{\\sin C} \\; (\\text{Acute \\& Obtuse})';
      default:
        return '\\frac{a}{\\sin A} = \\frac{b}{\\sin B} = \\frac{c}{\\sin C} \\quad | \\quad \\frac{\\sin A}{a} = \\frac{\\sin B}{b} = \\frac{\\sin C}{c}';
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
    const presets = SineRuleLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS2 Examples 3–5, Proof, Exercise 5b & WAEC Problems (1-Tap):",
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
      (id: 0, title: '2 Angles + Side', sub: 'AAS / ASA\n(Ex. 3 & Q1–3)'),
      (id: 1, title: '2 Sides + Opp ∠', sub: 'SSA & Ambiguous\n(Ex. 4–5 & WAEC)'),
      (id: 2, title: 'Quick Ratio', sub: 'Single Unknown\nSide or Angle'),
      (id: 3, title: 'Formal Proof', sub: 'Acute & Obtuse\n(Page 51)'),
      (id: 4, title: 'Rule Guide', sub: 'When to Use\nthe Sine Rule'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Sine Rule Tool:"),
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

  Widget _buildLetteringRow() {
    return Wrap(
      spacing: 8,
      children: ['ABC', 'PQR', 'XYZ'].map((l) {
        return ChoiceChip(
          label: Text('△$l', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          selected: _triangleLetters == l,
          selectedColor: Colors.deepPurple.shade100,
          onSelected: (_) => setState(() => _triangleLetters = l),
        );
      }).toList(),
    );
  }

  Widget _buildVisualInputs() {
    final String v1 = _triangleLetters[0];
    final String v2 = _triangleLetters[1];
    final String v3 = _triangleLetters[2];
    final String s1 = v1.toLowerCase();
    final String s2 = v2.toLowerCase();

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
            label: 'Live Sine Rule Formula Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Angles accept decimals (63.3) OR degrees & minutes (63°18\', 101°15\')! Answers automatically show 3 s.f., 1 d.p., and nearest minute.',
          ),
          const SizedBox(height: 12),

          if (_toolMode == 0) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: Text('Included Side $s1 (ASA — Ex. 3)'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: Text('Opposite Side $s2 (AAS — Q1)'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildLetteringRow(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    _subOption == 0 ? 'Angle $v2 (° or D°M\')' : 'Angle $v1 (° or D°M\')',
                    _subOption == 0 ? 'e.g. 39' : 'e.g. 29',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _subOption == 0 ? 'Angle $v3 (° or D°M\')' : 'Angle $v2 (° or D°M\')',
                    _subOption == 0 ? 'e.g. 82' : 'e.g. 36',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: slot(
                    _p3Ctrl,
                    _subOption == 0 ? 'Included Side $s1' : 'Opposite Side $s2',
                    _subOption == 0 ? 'e.g. 6.73' : 'e.g. 15.8',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_unitCtrl, 'Unit', 'cm or m'),
                ),
              ],
            ),
          ] else if (_toolMode == 1) ...[
            _buildLetteringRow(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    'Known Angle $v1 (° or D°M\')',
                    'e.g. 63°18\' or 116',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    'Opposite Side $s1',
                    'e.g. 9.5 or 17.7',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: slot(
                    _p3Ctrl,
                    'Second Side $s2',
                    'e.g. 7.1 or 12.5',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_unitCtrl, 'Unit', 'cm or m'),
                ),
              ],
            ),
          ] else if (_toolMode == 2) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Find Unknown Side b'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Find Unknown Angle B'),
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
                Expanded(child: slot(_p1Ctrl, 'Known Side a', 'e.g. 12.5')),
                const SizedBox(width: 8),
                Expanded(child: slot(_p2Ctrl, 'Known Opp. Angle A', 'e.g. 59')),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: slot(
                    _p3Ctrl,
                    _subOption == 0 ? 'Opposite Angle B' : 'Second Side b',
                    _subOption == 0 ? 'e.g. 82' : 'e.g. 9.5',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: slot(_unitCtrl, 'Unit', 'cm or m')),
              ],
            ),
          ] else if (_toolMode == 3) ...[
            const Text(
              'Tap the button below to view the complete Formal Proof of the Sine Rule for BOTH acute-angled (Fig. 5.10a) and obtuse-angled (Fig. 5.10b) triangles.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ] else ...[
            const Text(
              'Tap the button below to view the complete Sine Rule Decision Guide (AAS/ASA vs. SSA vs. Cosine Rule).',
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
                  "📐 Sine Rule Builder",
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
                    "Powered by Gemini 3.8 Flash! Snap a photo or type any SS2/WAEC Sine Rule triangle question (including degrees & minutes like 63°18' or 101°15').",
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
              labelText: "Sine Rule Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. In △ABC, a = 7.1 cm, b = 9.5 cm and B = 63°18'. Solve the triangle completely.",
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
                "Extract & Solve Triangle with Sine Rule",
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
              _toolMode == 3
                  ? "Show Complete Proof of the Sine Rule"
                  : (_toolMode == 4
                  ? "Show Sine Rule Decision Guide"
                  : "Solve Triangle with Sine Rule Step-by-Step"),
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

  Widget _buildGivenSummaryCard(SineRuleResult res) {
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
                  'Given Triangle Measurements & Setup:',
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

  Widget _buildPlaybackControlBar(SineRuleResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final SineRuleStep activeInfo =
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
                        ? '**Interactive True-to-Scale Triangle Board Shown!** Tap **Step 1** or any step card below to spotlight each opposite pair.'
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
      SineRuleCanvasData cd,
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
                  painter: _SineRuleBoardPainter(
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

    final SineRuleCanvasData cd = _result!.canvasData;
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
                "1. Interactive True-to-Scale Sine Rule Triangle Board:",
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
          "2. Verified Triangle Angles & Side Lengths:",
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
        ..._result!.steps.map((SineRuleStep st) {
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
          'The Sine Rule',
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

/// Interactive True-to-Scale Euclidean Triangle & Sine Rule Proof CustomPainter!
class _SineRuleBoardPainter extends CustomPainter {
  final SineRuleCanvasData data;
  final int highlightStep;

  const _SineRuleBoardPainter({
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

  void _drawAngleArc(
      Canvas canvas,
      Offset vertex,
      Offset p1,
      Offset p2,
      Color color,
      ) {
    double a1 = math.atan2(p1.dy - vertex.dy, p1.dx - vertex.dx);
    double a2 = math.atan2(p2.dy - vertex.dy, p2.dx - vertex.dx);
    double sweep = a2 - a1;
    while (sweep <= -math.pi) {
      sweep += 2 * math.pi;
    }
    while (sweep > math.pi) {
      sweep -= 2 * math.pi;
    }
    final rect = Rect.fromCircle(center: vertex, radius: 22.0);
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

  void _drawProofDiagrams(Canvas canvas, Size size, bool s1Hot, bool s2Hot) {
    final double midX = size.width / 2;
    canvas.drawLine(
      Offset(midX, 14),
      Offset(midX, size.height - 14),
      Paint()
        ..color = Colors.deepPurple.shade100
        ..strokeWidth = 1.4,
    );

    // Left: Fig. 5.10a Acute-Angled △ABC
    _drawText(canvas, 'Fig. 5.10a: Acute-Angled △ABC',
        Offset(midX / 2, 16),
        fontSize: 10.8, color: Colors.deepPurple.shade900);
    final Offset a1B = Offset(midX * 0.16, size.height * 0.78);
    final Offset a1C = Offset(midX * 0.84, size.height * 0.78);
    final Offset a1A = Offset(midX * 0.56, size.height * 0.24);
    final Offset a1H = Offset(a1A.dx, a1B.dy);

    final Path tri1 = Path()
      ..moveTo(a1A.dx, a1A.dy)
      ..lineTo(a1B.dx, a1B.dy)
      ..lineTo(a1C.dx, a1C.dy)
      ..close();
    canvas.drawPath(tri1, Paint()..color = Colors.deepPurple.shade50);
    canvas.drawPath(
      tri1,
      Paint()
        ..color = Colors.deepPurple.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    _drawDashedLine(
      canvas,
      a1A,
      a1H,
      Paint()
        ..color = s1Hot ? Colors.deepOrange : Colors.orange.shade800
        ..strokeWidth = 2.2,
    );
    canvas.drawRect(
      Rect.fromLTWH(a1H.dx, a1H.dy - 10, 10, 10),
      Paint()
        ..color = Colors.orange.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    _drawText(canvas, 'A', a1A + const Offset(0, -12), color: Colors.deepPurple.shade900);
    _drawText(canvas, 'B', a1B + const Offset(-12, 6), color: Colors.deepPurple.shade900);
    _drawText(canvas, 'C', a1C + const Offset(12, 6), color: Colors.deepPurple.shade900);
    _drawText(canvas, 'h', Offset(a1H.dx - 10, (a1A.dy + a1H.dy) / 2), color: Colors.orange.shade900);
    _drawText(canvas, 'c', Offset((a1A.dx + a1B.dx) / 2 - 12, (a1A.dy + a1B.dy) / 2), color: Colors.teal.shade900);
    _drawText(canvas, 'b', Offset((a1A.dx + a1C.dx) / 2 + 12, (a1A.dy + a1C.dy) / 2), color: Colors.indigo.shade900);
    _drawText(canvas, 'a', Offset((a1B.dx + a1C.dx) / 2, a1B.dy + 14), color: Colors.deepPurple.shade900);

    // Right: Fig. 5.10b Obtuse-Angled △ABC (BC produced to foot of altitude h)
    _drawText(canvas, 'Fig. 5.10b: Obtuse-Angled △ABC (C > 90°)',
        Offset(midX + midX / 2, 16),
        fontSize: 10.8, color: Colors.deepPurple.shade900);
    final Offset a2B = Offset(midX + midX * 0.14, size.height * 0.78);
    final Offset a2C = Offset(midX + midX * 0.56, size.height * 0.78);
    final Offset a2H = Offset(midX + midX * 0.84, size.height * 0.78);
    final Offset a2A = Offset(a2H.dx, size.height * 0.24);

    final Path tri2 = Path()
      ..moveTo(a2A.dx, a2A.dy)
      ..lineTo(a2B.dx, a2B.dy)
      ..lineTo(a2C.dx, a2C.dy)
      ..close();
    canvas.drawPath(tri2, Paint()..color = Colors.teal.shade50);
    canvas.drawPath(
      tri2,
      Paint()
        ..color = Colors.teal.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    _drawDashedLine(
      canvas,
      a2C,
      a2H,
      Paint()
        ..color = Colors.blueGrey.shade600
        ..strokeWidth = 1.8,
    );
    _drawDashedLine(
      canvas,
      a2A,
      a2H,
      Paint()
        ..color = s2Hot ? Colors.deepOrange : Colors.orange.shade800
        ..strokeWidth = 2.2,
    );
    canvas.drawRect(
      Rect.fromLTWH(a2H.dx - 10, a2H.dy - 10, 10, 10),
      Paint()
        ..color = Colors.orange.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    _drawText(canvas, 'A', a2A + const Offset(0, -12), color: Colors.teal.shade900);
    _drawText(canvas, 'B', a2B + const Offset(-12, 6), color: Colors.teal.shade900);
    _drawText(canvas, 'C', a2C + const Offset(-4, 14), color: Colors.teal.shade900);
    _drawText(canvas, 'h', Offset(a2H.dx + 10, (a2A.dy + a2H.dy) / 2), color: Colors.orange.shade900);
    _drawText(canvas, '180°−C', Offset(a2C.dx + 28, a2C.dy - 14),
        fontSize: 9.2, color: Colors.red.shade800, pillBg: true);
    _drawText(canvas, 'b', Offset((a2A.dx + a2C.dx) / 2 - 12, (a2A.dy + a2C.dy) / 2), color: Colors.indigo.shade900);
    _drawText(canvas, 'c', Offset((a2A.dx + a2B.dx) / 2 - 14, (a2A.dy + a2B.dy) / 2 - 6), color: Colors.teal.shade900);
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

    if (data.visualKind == SineRuleVisualKind.sineRuleProofBoard) {
      _drawProofDiagrams(canvas, size, s1Hot, s2Hot);
      return;
    }

    final double cx = size.width / 2;
    _drawText(
      canvas,
      data.diagramSubtitle.isEmpty
          ? 'Proportional Euclidean △${data.v1Label}${data.v2Label}${data.v3Label}'
          : data.diagramSubtitle,
      Offset(cx, 15),
      fontSize: 11.2,
      color: Colors.deepPurple.shade900,
    );

    // Compute TRUE Euclidean coordinates for △V1 V2 V3!
    // Place side1 (opposite V1, joining V2 and V3) horizontally on the bottom:
    // V2 = (0, 0), V3 = (side1, 0), V1 = (side3 * cos(angle2), side3 * sin(angle2))
    final double s1 = math.max(data.side1, 0.01);
    final double s3 = math.max(data.side3, 0.01);
    final double rad2 = data.angle2Deg.clamp(8.0, 164.0) * math.pi / 180.0;

    final Offset rawV2 = Offset.zero;
    final Offset rawV3 = Offset(s1, 0.0);
    final Offset rawV1 = Offset(s3 * math.cos(rad2), -s3 * math.sin(rad2));

    final double minX = math.min(0.0, math.min(rawV3.dx, rawV1.dx));
    final double maxX = math.max(0.0, math.max(rawV3.dx, rawV1.dx));
    final double minY = math.min(0.0, rawV1.dy);
    final double maxY = 0.0;

    final double rawW = math.max(maxX - minX, 0.01);
    final double rawH = math.max(maxY - minY, 0.01);

    final double availW = size.width * 0.64;
    final double availH =
    data.isAmbiguousTwoTriangles ? size.height * 0.46 : size.height * 0.56;
    final double scale = math.min(availW / rawW, availH / rawH);

    final double drawnW = rawW * scale;
    final double drawnH = rawH * scale;
    final double offsetX = cx - drawnW / 2 - minX * scale;
    final double offsetY =
        (data.isAmbiguousTwoTriangles ? size.height * 0.46 : size.height * 0.52) +
            drawnH / 2 -
            maxY * scale;

    Offset mapPt(Offset p) => Offset(offsetX + p.dx * scale, offsetY + p.dy * scale);

    final Offset pV1 = mapPt(rawV1);
    final Offset pV2 = mapPt(rawV2);
    final Offset pV3 = mapPt(rawV3);
    final Offset centroid = Offset(
      (pV1.dx + pV2.dx + pV3.dx) / 3.0,
      (pV1.dy + pV2.dy + pV3.dy) / 3.0,
    );

    final Path triPath = Path()
      ..moveTo(pV1.dx, pV1.dy)
      ..lineTo(pV2.dx, pV2.dy)
      ..lineTo(pV3.dx, pV3.dy)
      ..close();

    canvas.drawPath(triPath, Paint()..color = Colors.deepPurple.shade50.withValues(alpha: 0.65));

    // Draw color-coded sides (matching opposite angles!)
    final Color cPair1 = s1Hot ? Colors.deepOrange : Colors.deepPurple.shade700;
    final Color cPair2 = s2Hot ? Colors.deepOrange : Colors.teal.shade700;
    final Color cPair3 = s3Hot ? Colors.deepOrange : Colors.indigo.shade700;

    // Side 1 joins V2–V3 (opposite V1)
    canvas.drawLine(pV2, pV3, Paint()..color = cPair1..strokeWidth = 2.6);
    // Side 2 joins V1–V3 (opposite V2)
    canvas.drawLine(pV1, pV3, Paint()..color = cPair2..strokeWidth = 2.6);
    // Side 3 joins V1–V2 (opposite V3)
    canvas.drawLine(pV1, pV2, Paint()..color = cPair3..strokeWidth = 2.6);

    // Draw angle arcs at each vertex
    _drawAngleArc(canvas, pV1, pV2, pV3, cPair1);
    _drawAngleArc(canvas, pV2, pV3, pV1, cPair2);
    _drawAngleArc(canvas, pV3, pV1, pV2, cPair3);

    Offset pushOut(Offset pt, double dist) {
      final Offset v = pt - centroid;
      final double len = math.max(v.distance, 1.0);
      return pt + (v / len) * dist;
    }

    Offset pushIn(Offset pt, double dist) {
      final Offset v = centroid - pt;
      final double len = math.max(v.distance, 1.0);
      return pt + (v / len) * dist;
    }

    // Vertex Labels outside
    _drawText(canvas, data.v1Label, pushOut(pV1, 14), fontSize: 12.0, color: cPair1);
    _drawText(canvas, data.v2Label, pushOut(pV2, 14), fontSize: 12.0, color: cPair2);
    _drawText(canvas, data.v3Label, pushOut(pV3, 14), fontSize: 12.0, color: cPair3);

    // Interior Angle Badges
    _drawText(canvas, data.angle1Text, pushIn(pV1, 26),
        fontSize: 9.8, color: cPair1, pillBg: true);
    _drawText(canvas, data.angle2Text, pushIn(pV2, 28),
        fontSize: 9.8, color: cPair2, pillBg: true);
    _drawText(canvas, data.angle3Text, pushIn(pV3, 28),
        fontSize: 9.8, color: cPair3, pillBg: true);

    // Side Length Pills along outward midpoint normals
    Offset sideLabelPos(Offset a, Offset b, double dist) {
      final Offset mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
      final Offset out = mid - centroid;
      final double len = math.max(out.distance, 1.0);
      return mid + (out / len) * dist;
    }

    _drawText(canvas, data.side1Text, sideLabelPos(pV2, pV3, 18),
        fontSize: 10.2, color: cPair1, pillBg: true);
    _drawText(canvas, data.side2Text, sideLabelPos(pV1, pV3, 24),
        fontSize: 10.2, color: cPair2, pillBg: true);
    _drawText(canvas, data.side3Text, sideLabelPos(pV1, pV2, 24),
        fontSize: 10.2, color: cPair3, pillBg: true);

    // Optional Ambiguous Case 2nd-Triangle Notice Banner
    if (data.isAmbiguousTwoTriangles && data.secondTriangleNote.isNotEmpty) {
      _drawText(
        canvas,
        data.secondTriangleNote,
        Offset(cx, size.height - 16),
        fontSize: 10.4,
        color: Colors.deepOrange.shade900,
        pillBg: true,
        pillColor: Colors.amber.shade100,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SineRuleBoardPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}