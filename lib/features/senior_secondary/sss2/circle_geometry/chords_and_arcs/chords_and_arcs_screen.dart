import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'chords_and_arcs_logic.dart';
import 'chords_and_arcs_models.dart';

class ChordsAndArcsScreen extends StatefulWidget {
  const ChordsAndArcsScreen({super.key});

  @override
  State<ChordsAndArcsScreen> createState() => _ChordsAndArcsScreenState();
}

class _ChordsAndArcsScreenState extends State<ChordsAndArcsScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Chords & Arcs Builder
  int _toolMode = 0; // 0..5
  int _subOption = 0;
  int _roundingOption = 0;
  bool _useDiameter = false;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();

  ChordsAndArcsResult? _result;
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

  void _applyPreset(ChordsAndArcsPreset p) {
    setState(() {
      _toolMode = p.toolMode;
      _subOption = p.subOption;
      _roundingOption = p.roundingOption;
      _useDiameter = p.useDiameter;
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
            'Please enter a chords & arcs question or upload a photo.',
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
      You are a strict JSON extractor for SS2 Mathematics — Circle Geometry 1: Chords and Arcs.
      Choose toolMode:
      - toolMode 0 (Single Chord, Radius & Distance):
        * subOption 0 (Find distance |OM| from centre): p1 = radius (or diameter if useDiameter true), p2 = chord length |AB|.
        * subOption 1 (Find chord length |AB|): p1 = radius (or diameter if useDiameter true), p2 = distance |OM|.
        * subOption 2 (Find radius r): p1 = chord length |AB|, p2 = distance |OM|.
      - toolMode 1 (Two Parallel Chords):
        * subOption 0 = opposite sides of centre, 1 = same side of centre, 2 = both cases.
        * p1 = radius r, p2 = chord 1 |AB|, p3 = chord 2 |CD|.
      - toolMode 2 (Compare Distances of Two Chords):
        * p1 = radius r, p2 = chord |AB|, p3 = chord |CD|.
      - toolMode 3 (Inscribed Isosceles Triangle ABC):
        * p1 = equal side |AB|=|BC|, p2 = base |AC|.
      - toolMode 4 (Inscribed Equilateral Triangle):
        * p1 = side length s.
      - toolMode 5 (Algebraic Formula / Theorem Proof):
        * subOption 0 = find |AB| in terms of radius p1 (e.g. "r") and distance p2 (e.g. "a").
        * subOption 1 = find |OM| in terms of radius p1 (e.g. "r") and chord p2 (e.g. "c").
        * subOption 2 = Theorem 10 proof, 3 = Converse Rule 1 proof, 4 = Converse Rule 2, 5 = Concept 2.1.

      roundingOption: 0 = exact + 2 d.p., 1 = 1 decimal place, 2 = 1 significant figure, 3 = nearest whole number.

      Return ONLY valid JSON:
      {"toolMode": 0, "subOption": 0, "roundingOption": 0, "useDiameter": false, "p1": "10", "p2": "12", "p3": ""}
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
        _subOption = ((jsonMap['subOption'] as num?)?.toInt() ?? 0).clamp(0, 5);
        _roundingOption =
            ((jsonMap['roundingOption'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _useDiameter = jsonMap['useDiameter'] == true;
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
    final res = ChordsAndArcsLogic.solve(
      toolMode: _toolMode,
      subOption: _subOption,
      roundingOption: _roundingOption,
      useDiameter: _useDiameter,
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
          return '${_useDiameter ? "d" : "r"} = ${s(_p1Ctrl, fb: "10")}, \\; |AB| = ${s(_p2Ctrl, fb: "12")} \\longrightarrow |OM| = \\sqrt{r^2 - \\left(\\frac{|AB|}{2}\\right)^2}';
        } else if (_subOption == 1) {
          return '${_useDiameter ? "d" : "r"} = ${s(_p1Ctrl, fb: "26")}, \\; |OM| = ${s(_p2Ctrl, fb: "10")} \\longrightarrow |AB| = 2\\sqrt{r^2 - |OM|^2}';
        } else {
          return '|AB| = ${s(_p1Ctrl, fb: "24")}, \\; |OM| = ${s(_p2Ctrl, fb: "13")} \\longrightarrow r = \\sqrt{|OM|^2 + \\left(\\frac{|AB|}{2}\\right)^2}';
        }
      case 1:
        return 'r = ${s(_p1Ctrl, fb: "13")}, \\; |AB| = ${s(_p2Ctrl, fb: "10")}, \\; |CD| = ${s(_p3Ctrl, fb: "24")} \\longrightarrow |MN|';
      case 2:
        return 'r = ${s(_p1Ctrl, fb: "12")}, \\; |AB| = ${s(_p2Ctrl, fb: "10")}, \\; |CD| = ${s(_p3Ctrl, fb: "8")} \\longrightarrow |OM| \\text{ vs. } |ON|';
      case 3:
        return '|AB|=|BC|=${s(_p1Ctrl, fb: "13")}, \\; |AC|=${s(_p2Ctrl, fb: "10")} \\longrightarrow |BM| \\& r';
      case 4:
        return '\\text{Equilateral Side } s = ${s(_p1Ctrl, fb: "20")} \\longrightarrow |OM| = \\frac{s\\sqrt{3}}{6}';
      default:
        if (_subOption == 0) {
          final rS = _p1Ctrl.text.trim().isEmpty ? 'r' : _p1Ctrl.text.trim();
          final aS = _p2Ctrl.text.trim().isEmpty ? 'a' : _p2Ctrl.text.trim();
          return '|AO| = $rS, \\; |OM| = $aS \\longrightarrow |AB| = 2\\sqrt{$rS^2 - $aS^2}';
        } else if (_subOption == 1) {
          final rS = _p1Ctrl.text.trim().isEmpty ? 'r' : _p1Ctrl.text.trim();
          final cS = _p2Ctrl.text.trim().isEmpty ? 'c' : _p2Ctrl.text.trim();
          return '|AO| = $rS, \\; |AB| = $cS \\longrightarrow |OM| = \\frac{\\sqrt{4$rS^2 - $cS^2}}{2}';
        } else if (_subOption == 2) {
          return '\\text{Theorem 10: } |AM| = |MB| \\implies \\angle AMO = \\angle BMO = 90^\\circ';
        } else if (_subOption == 3) {
          return '\\text{Converse Rule 1: } \\overline{OM} \\perp \\overline{AB} \\implies |AM| = |MB|';
        } else if (_subOption == 4) {
          return '\\text{Rule 2: } O \\in \\text{Perpendicular Bisector of } \\overline{AB}';
        } else {
          return '\\text{Concept 2.1: Minor/Major Arcs \\& Minor/Major Segments}';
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
    const presets = ChordsAndArcsLogic.examPresets;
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

  Widget _buildModeCards() {
    const List<({int id, String title, String sub})> modes = [
      (id: 0, title: 'Single Chord', sub: 'Chord, Radius\n& Distance'),
      (id: 1, title: 'Parallel Chords', sub: 'Opposite or\nSame Side of O'),
      (id: 2, title: 'Two Chords', sub: 'Compare |OM|\nand |ON|'),
      (id: 3, title: 'Isosceles △', sub: 'Inscribed △ABC\nHeight & r'),
      (id: 4, title: 'Equilateral △', sub: 'Distance from\nCentre O'),
      (id: 5, title: 'Proofs & Formula', sub: 'Theorems 10 &\nAlgebraic'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Chords & Arcs Tool:"),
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
                      _useDiameter = false;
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
            label: 'Live Chords & Arcs Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Theorem 10: A line from centre O to the mid-point M of chord AB meets AB at 90° (∠AMO = 90°).',
          ),
          const SizedBox(height: 12),

          if (_toolMode == 0) ...[
            // Target selector for Single Chord
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Find Distance |OM|'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Find Chord |AB|'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Find Radius r'),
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
            if (_subOption == 0) ...[
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      _useDiameter ? 'Diameter d (cm)' : 'Radius r = |AO| (cm)',
                      _useDiameter ? 'e.g. 20' : 'e.g. 10',
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: Text(_useDiameter ? 'Diameter' : 'Radius'),
                    selected: _useDiameter,
                    selectedColor: Colors.deepPurple.shade100,
                    onSelected: (v) => setState(() => _useDiameter = v),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              slot(_p2Ctrl, 'Chord Length |AB| (cm)', 'e.g. 12'),
            ] else if (_subOption == 1) ...[
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      _useDiameter ? 'Diameter d (cm)' : 'Radius r = |AO| (cm)',
                      _useDiameter ? 'e.g. 52' : 'e.g. 26',
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: Text(_useDiameter ? 'Diameter' : 'Radius'),
                    selected: _useDiameter,
                    selectedColor: Colors.deepPurple.shade100,
                    onSelected: (v) => setState(() => _useDiameter = v),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              slot(_p2Ctrl, 'Distance from Centre |OM| (cm)', 'e.g. 10'),
            ] else ...[
              slot(_p1Ctrl, 'Chord Length |AB| (cm)', 'e.g. 24'),
              const SizedBox(height: 10),
              slot(_p2Ctrl, 'Distance from Centre |OM| (cm)', 'e.g. 13'),
            ],
          ] else if (_toolMode == 1) ...[
            slot(_p1Ctrl, 'Radius of Circle r (cm)', 'e.g. 13'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: slot(_p2Ctrl, 'Chord 1 |AB| (cm)', 'e.g. 10'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p3Ctrl, 'Chord 2 |CD| (cm)', 'e.g. 24'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Opposite Sides of O'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _subOption = 0),
                ),
                ChoiceChip(
                  label: const Text('Same Side of O'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _subOption = 1),
                ),
                ChoiceChip(
                  label: const Text('Both Cases'),
                  selected: _subOption == 2,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _subOption = 2),
                ),
              ],
            ),
          ] else if (_toolMode == 2) ...[
            slot(_p1Ctrl, 'Radius of Circle r (cm)', 'e.g. 12'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: slot(_p2Ctrl, 'Chord |AB| (cm)', 'e.g. 10'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p3Ctrl, 'Chord |CD| (cm)', 'e.g. 8'),
                ),
              ],
            ),
          ] else if (_toolMode == 3) ...[
            slot(_p1Ctrl, 'Equal Sides |AB| = |BC| (cm)', 'e.g. 13'),
            const SizedBox(height: 10),
            slot(_p2Ctrl, 'Base Chord |AC| (cm)', 'e.g. 10'),
          ] else if (_toolMode == 4) ...[
            slot(_p1Ctrl, 'Side Length of Equilateral △ABC (cm)', 'e.g. 20'),
          ] else ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Formula: Chord |AB|'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Formula: Distance |OM|'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Theorem 10 Proof'),
                  selected: _subOption == 2,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _subOption = 2),
                ),
                ChoiceChip(
                  label: const Text('Converse Rule 1 Proof'),
                  selected: _subOption == 3,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _subOption = 3),
                ),
                ChoiceChip(
                  label: const Text('Converse Rule 2'),
                  selected: _subOption == 4,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _subOption = 4),
                ),
                ChoiceChip(
                  label: const Text('Concept 2.1: Arcs & Segments'),
                  selected: _subOption == 5,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _subOption = 5),
                ),
              ],
            ),
            if (_subOption == 0 || _subOption == 1) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      'Radius Symbol |AO|',
                      'e.g. r',
                      kb: TextInputType.text,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      _subOption == 0
                          ? 'Distance Symbol |OM|'
                          : 'Chord Symbol |AB|',
                      _subOption == 0 ? 'e.g. a' : 'e.g. c',
                      kb: TextInputType.text,
                    ),
                  ),
                ],
              ),
            ],
          ],

          // Rounding Options (shown for numeric modes 0..4)
          if (_toolMode != 5) ...[
            const SizedBox(height: 12),
            const Text(
              'Rounding Format:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Exact + 2 d.p.', style: TextStyle(fontSize: 12)),
                  selected: _roundingOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _roundingOption = 0),
                ),
                ChoiceChip(
                  label: const Text('1 d.p.', style: TextStyle(fontSize: 12)),
                  selected: _roundingOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _roundingOption = 1),
                ),
                ChoiceChip(
                  label: const Text('1 s.f.', style: TextStyle(fontSize: 12)),
                  selected: _roundingOption == 2,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _roundingOption = 2),
                ),
                ChoiceChip(
                  label: const Text('Nearest Whole', style: TextStyle(fontSize: 12)),
                  selected: _roundingOption == 3,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() => _roundingOption = 3),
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
                  "📐 Chords & Arcs Builder",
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
                    "Snap a photo or type any SS2/WAEC Chords & Arcs question to solve it step-by-step!",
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
              labelText: "Chords & Arcs Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. A chord of a circle is 12 cm long. The radius of the circle is 10 cm. Calculate the distance of the mid-point of the chord from the centre.",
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
            icon: const Icon(Icons.architecture_rounded, color: Colors.white),
            label: Text(
              _toolMode == 5 && _subOption >= 2
                  ? "Show Complete Proof & Diagram"
                  : "Solve Circle Geometry Step-by-Step",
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

  Widget _buildGivenSummaryCard(ChordsAndArcsResult res) {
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

  Widget _buildPlaybackControlBar(ChordsAndArcsResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final ChordsAndArcsStep activeInfo =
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
                        ? '**Interactive Euclidean Circle Diagram Shown!** Tap **Step 1** or any step card below to spotlight each chord, radius, or perpendicular.'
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
      ChordsAndArcsCanvasData cd,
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
                  painter: _ChordsAndArcsBoardPainter(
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

    final ChordsAndArcsCanvasData cd = _result!.canvasData;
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
                "1. Interactive Circle & Chord Geometry Board:",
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
          "2. Verified Geometric Measurements & Answers:",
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
        ..._result!.steps.map((ChordsAndArcsStep st) {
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
          'Chords and Arcs',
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

/// Interactive Euclidean Circle, Chords, Radii & Perpendicular CustomPainter!
class _ChordsAndArcsBoardPainter extends CustomPainter {
  final ChordsAndArcsCanvasData data;
  final int highlightStep;

  const _ChordsAndArcsBoardPainter({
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

  void _drawRightAngleBox(
      Canvas canvas,
      Offset vertex,
      Offset dir1,
      Offset dir2,
      Color color,
      ) {
    const double s = 10.0;
    final p1 = vertex + dir1 * s;
    final p2 = p1 + dir2 * s;
    final p3 = vertex + dir2 * s;
    final path = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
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

  void _drawTickMark(Canvas canvas, Offset mid, Color color) {
    canvas.drawLine(
      Offset(mid.dx, mid.dy - 5),
      Offset(mid.dx, mid.dy + 5),
      Paint()
        ..color = color
        ..strokeWidth = 2.0,
    );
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

    final bool chordHot = highlightStep != -1 &&
        data.chordHighlightSteps.contains(highlightStep);
    final bool perpHot = highlightStep != -1 &&
        data.perpHighlightSteps.contains(highlightStep);
    final bool radiiHot = highlightStep != -1 &&
        data.radiiHighlightSteps.contains(highlightStep);
    final bool secondHot = highlightStep != -1 &&
        data.secondChordHighlightSteps.contains(highlightStep);

    final center = Offset(size.width / 2, size.height / 2);
    final double pxR = math.min(size.width, size.height) * 0.37;

    // Optional shaded minor & major segments
    if (data.shadeSegments) {
      final double ratio =
      (data.chord1Distance / data.radius).clamp(-0.90, 0.90);
      final double yOffset = pxR * ratio;
      final double halfSpan =
      math.sqrt(math.max(0.0, pxR * pxR - yOffset * yOffset));
      final double startAngle = math.atan2(yOffset, halfSpan);
      final double sweepMinor = math.pi - 2 * startAngle;

      final minorPath = Path()
        ..addArc(Rect.fromCircle(center: center, radius: pxR), startAngle,
            sweepMinor)
        ..close();
      canvas.drawPath(
        minorPath,
        Paint()..color = Colors.amber.shade100.withValues(alpha: 0.7),
      );

      final majorPath = Path()
        ..addArc(Rect.fromCircle(center: center, radius: pxR),
            startAngle + sweepMinor, 2 * math.pi - sweepMinor)
        ..close();
      canvas.drawPath(
        majorPath,
        Paint()..color = Colors.deepPurple.shade50.withValues(alpha: 0.7),
      );
    }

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
      center + const Offset(-12, -12),
      fontSize: 12.2,
      color: Colors.deepPurple.shade900,
    );

    switch (data.visualKind) {
      case ChordsAndArcsVisualKind.partsOfCircleBoard:
        final double y = pxR * 0.42;
        final double x = math.sqrt(pxR * pxR - y * y);
        final pA = Offset(center.dx - x, center.dy + y);
        final pB = Offset(center.dx + x, center.dy + y);

        canvas.drawLine(
          pA,
          pB,
          Paint()
            ..color = chordHot ? Colors.deepOrange : Colors.teal.shade700
            ..strokeWidth = chordHot ? 3.2 : 2.5,
        );
        _drawText(canvas, 'A', pA + const Offset(-14, 0));
        _drawText(canvas, 'B', pB + const Offset(14, 0));
        _drawText(canvas, 'Major Arc', Offset(center.dx, center.dy - pxR - 14),
            color: Colors.deepPurple.shade900, pillBg: true);
        _drawText(canvas, 'Minor Arc', Offset(center.dx, center.dy + pxR + 14),
            color: Colors.orange.shade900, pillBg: true);
        _drawText(canvas, 'Major Segment', Offset(center.dx, center.dy - 36),
            color: Colors.deepPurple.shade800);
        _drawText(canvas, 'Minor Segment', Offset(center.dx, center.dy + y + 18),
            color: Colors.brown.shade800);

        if (data.showSameSegmentAngles) {
          final pP = Offset(center.dx + pxR * math.cos(-2.25),
              center.dy + pxR * math.sin(-2.25));
          final pQ = Offset(center.dx + pxR * math.cos(-1.45),
              center.dy + pxR * math.sin(-1.45));
          final segP = Paint()
            ..color = secondHot ? Colors.deepOrange : Colors.deepPurple.shade400
            ..strokeWidth = secondHot ? 2.4 : 1.6;
          canvas.drawLine(pA, pP, segP);
          canvas.drawLine(pB, pP, segP);
          canvas.drawLine(pA, pQ, segP);
          canvas.drawLine(pB, pQ, segP);
          _drawText(canvas, 'P', pP + const Offset(-10, -12));
          _drawText(canvas, 'Q', pQ + const Offset(8, -12));
        }
        break;

      case ChordsAndArcsVisualKind.singleChordRightTriangleBoard:
        final double ratio = data.radius > 0
            ? (data.chord1Distance / data.radius).clamp(0.0, 0.90)
            : 0.6;
        final double y = pxR * ratio;
        final double x = math.sqrt(math.max(0.0, pxR * pxR - y * y));

        final pA = Offset(center.dx - x, center.dy + y);
        final pB = Offset(center.dx + x, center.dy + y);
        final pM = Offset(center.dx, center.dy + y);

        final radP = Paint()
          ..color = radiiHot ? Colors.deepOrange : Colors.deepPurple.shade600
          ..strokeWidth = radiiHot ? 3.0 : 2.0;
        canvas.drawLine(center, pA, radP);
        if (data.showSecondRadius) {
          _drawDashedLine(canvas, center, pB, radP);
        }

        final chordP = Paint()
          ..color = chordHot ? Colors.deepOrange : Colors.teal.shade700
          ..strokeWidth = chordHot ? 3.4 : 2.6;
        canvas.drawLine(pA, pB, chordP);

        if (y > 4) {
          final perpP = Paint()
            ..color = perpHot ? Colors.deepOrange : Colors.orange.shade800
            ..strokeWidth = perpHot ? 3.2 : 2.2;
          canvas.drawLine(center, pM, perpP);
          if (data.showRightAngle1) {
            _drawRightAngleBox(
                canvas, pM, const Offset(-1, 0), const Offset(0, -1), perpP.color);
          }
        }

        if (data.showEqualTicks1 && x > 20) {
          _drawTickMark(
              canvas, Offset((pA.dx + pM.dx) / 2, pM.dy), chordP.color);
          _drawTickMark(
              canvas, Offset((pM.dx + pB.dx) / 2, pM.dy), chordP.color);
        }

        _drawText(canvas, data.chord1StartLabel, pA + const Offset(-14, 0));
        _drawText(canvas, data.chord1EndLabel, pB + const Offset(14, 0));
        _drawText(canvas, data.chord1MidLabel, pM + const Offset(0, 14));

        if (data.radiusLabel.isNotEmpty) {
          _drawText(
            canvas,
            data.radiusLabel,
            Offset((center.dx + pA.dx) / 2 - 24, (center.dy + pA.dy) / 2 - 8),
            color: Colors.deepPurple.shade900,
            pillBg: true,
          );
        }
        if (data.distance1Label.isNotEmpty && y > 10) {
          _drawText(
            canvas,
            data.distance1Label,
            Offset(center.dx + 28, (center.dy + pM.dy) / 2),
            color: Colors.orange.shade900,
            pillBg: true,
          );
        }
        if (data.halfChord1Label.isNotEmpty && x > 24) {
          _drawText(
            canvas,
            data.halfChord1Label,
            Offset((pA.dx + pM.dx) / 2, pM.dy + 16),
            color: Colors.teal.shade900,
            pillBg: true,
          );
        }
        break;

      case ChordsAndArcsVisualKind.parallelChordsBoard:
        final double r = data.radius > 0 ? data.radius : 13.0;
        final double r1 = (data.chord1Distance / r).clamp(0.15, 0.88);
        final double r2 = ((data.chord2Distance ?? 5.0) / r).clamp(0.15, 0.88);

        final double y1 = pxR * r1;
        final double x1 = math.sqrt(math.max(0.0, pxR * pxR - y1 * y1));
        final double y2Mag = pxR * r2;
        final double x2 = math.sqrt(math.max(0.0, pxR * pxR - y2Mag * y2Mag));
        final double y2 = data.chord2OppositeSide ? -y2Mag : y2Mag;

        final pA = Offset(center.dx - x1, center.dy + y1);
        final pB = Offset(center.dx + x1, center.dy + y1);
        final pM = Offset(center.dx, center.dy + y1);

        final pC = Offset(center.dx - x2, center.dy + y2);
        final pD = Offset(center.dx + x2, center.dy + y2);
        final pN = Offset(center.dx, center.dy + y2);

        final radP = Paint()
          ..color = Colors.deepPurple.shade400
          ..strokeWidth = 1.6;
        _drawDashedLine(canvas, center, pA, radP);
        _drawDashedLine(canvas, center, pC, radP);

        canvas.drawLine(
          pA,
          pB,
          Paint()
            ..color = chordHot ? Colors.deepOrange : Colors.teal.shade700
            ..strokeWidth = 2.6,
        );
        canvas.drawLine(
          pC,
          pD,
          Paint()
            ..color = secondHot ? Colors.deepOrange : Colors.indigo.shade700
            ..strokeWidth = 2.6,
        );

        final perpP = Paint()
          ..color = perpHot ? Colors.deepOrange : Colors.orange.shade800
          ..strokeWidth = 2.2;
        canvas.drawLine(center, pM, perpP);
        canvas.drawLine(center, pN, perpP);
        _drawRightAngleBox(
            canvas, pM, const Offset(-1, 0), const Offset(0, -1), perpP.color);
        _drawRightAngleBox(
            canvas,
            pN,
            const Offset(-1, 0),
            Offset(0, data.chord2OppositeSide ? 1 : -1),
            perpP.color);

        _drawText(canvas, 'A', pA + const Offset(-14, 0));
        _drawText(canvas, 'B', pB + const Offset(14, 0));
        _drawText(canvas, 'M', pM + const Offset(0, 14));
        _drawText(canvas, 'C', pC + const Offset(-14, 0));
        _drawText(canvas, 'D', pD + const Offset(14, 0));
        _drawText(canvas, 'N', pN + const Offset(0, -14));

        if (data.distance1Label.isNotEmpty) {
          _drawText(
            canvas,
            data.distance1Label,
            Offset(center.dx + 28, (center.dy + pM.dy) / 2),
            color: Colors.orange.shade900,
            pillBg: true,
          );
        }
        if (data.distance2Label.isNotEmpty) {
          _drawText(
            canvas,
            data.distance2Label,
            Offset(center.dx + 28, (center.dy + pN.dy) / 2),
            color: Colors.indigo.shade900,
            pillBg: true,
          );
        }
        break;

      case ChordsAndArcsVisualKind.twoSeparateChordsBoard:
        final double r = data.radius > 0 ? data.radius : 12.0;
        final double r1 = (data.chord1Distance / r).clamp(0.2, 0.88);
        final double r2 = ((data.chord2Distance ?? 9.0) / r).clamp(0.2, 0.88);

        final double y1 = pxR * r1;
        final double x1 = math.sqrt(math.max(0.0, pxR * pxR - y1 * y1));
        final pA = Offset(center.dx - x1, center.dy + y1);
        final pB = Offset(center.dx + x1, center.dy + y1);
        final pM = Offset(center.dx, center.dy + y1);

        final double d2 = pxR * r2;
        final double half2 = math.sqrt(math.max(0.0, pxR * pxR - d2 * d2));
        const double angle = -0.65;
        final dir = Offset(math.cos(angle), math.sin(angle));
        final perp = Offset(-dir.dy, dir.dx);
        final pN = center + dir * d2;
        final pC = pN - perp * half2;
        final pD = pN + perp * half2;

        canvas.drawLine(
          pA,
          pB,
          Paint()
            ..color = chordHot ? Colors.deepOrange : Colors.teal.shade700
            ..strokeWidth = 2.6,
        );
        canvas.drawLine(
          pC,
          pD,
          Paint()
            ..color = secondHot ? Colors.deepOrange : Colors.indigo.shade700
            ..strokeWidth = 2.6,
        );

        final perpP = Paint()
          ..color = perpHot ? Colors.deepOrange : Colors.orange.shade800
          ..strokeWidth = 2.2;
        canvas.drawLine(center, pM, perpP);
        canvas.drawLine(center, pN, perpP);
        _drawRightAngleBox(
            canvas, pM, const Offset(-1, 0), const Offset(0, -1), perpP.color);

        _drawText(canvas, 'A', pA + const Offset(-14, 0));
        _drawText(canvas, 'B', pB + const Offset(14, 0));
        _drawText(canvas, 'M', pM + const Offset(0, 14));
        _drawText(canvas, 'C', pC + const Offset(8, -12));
        _drawText(canvas, 'D', pD + const Offset(10, 8));
        _drawText(canvas, 'N', pN + const Offset(12, -6));
        break;

      case ChordsAndArcsVisualKind.inscribedTriangleBoard:
        final double r = data.radius > 0 ? data.radius : 10.0;
        final double ratio = (data.chord1Distance / r).clamp(-0.65, 0.85);
        final double y = pxR * ratio;
        final double x = math.sqrt(math.max(0.0, pxR * pxR - y * y));

        final pApex = Offset(center.dx, center.dy - pxR);
        final pA = Offset(center.dx - x, center.dy + y);
        final pC = Offset(center.dx + x, center.dy + y);
        final pM = Offset(center.dx, center.dy + y);

        final triPath = Path()
          ..moveTo(pApex.dx, pApex.dy)
          ..lineTo(pA.dx, pA.dy)
          ..lineTo(pC.dx, pC.dy)
          ..close();
        canvas.drawPath(
          triPath,
          Paint()
            ..color = chordHot ? Colors.deepOrange : Colors.teal.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6,
        );

        final altP = Paint()
          ..color = perpHot ? Colors.deepOrange : Colors.orange.shade800
          ..strokeWidth = 2.2;
        canvas.drawLine(pApex, pM, altP);
        _drawRightAngleBox(
            canvas, pM, const Offset(-1, 0), const Offset(0, -1), altP.color);

        _drawDashedLine(
          canvas,
          center,
          pA,
          Paint()
            ..color = radiiHot ? Colors.deepOrange : Colors.deepPurple.shade600
            ..strokeWidth = radiiHot ? 2.6 : 1.8,
        );

        _drawText(canvas, data.apexLabel, pApex + const Offset(0, -14));
        _drawText(canvas, data.chord1StartLabel, pA + const Offset(-14, 0));
        _drawText(canvas, data.chord1EndLabel, pC + const Offset(14, 0));
        _drawText(canvas, data.chord1MidLabel, pM + const Offset(0, 14));

        if (data.sideLabel.isNotEmpty) {
          _drawText(
            canvas,
            data.sideLabel,
            Offset((pApex.dx + pC.dx) / 2 + 24, (pApex.dy + pC.dy) / 2),
            color: Colors.teal.shade900,
            pillBg: true,
          );
        }
        if (data.baseLabel.isNotEmpty) {
          _drawText(
            canvas,
            data.baseLabel,
            Offset(center.dx, pM.dy + 28),
            color: Colors.deepPurple.shade900,
            pillBg: true,
          );
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ChordsAndArcsBoardPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}