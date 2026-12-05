import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'quadrilaterals_logic.dart';
import 'quadrilaterals_models.dart';

class QuadrilateralsScreen extends StatefulWidget {
  const QuadrilateralsScreen({super.key});

  @override
  State<QuadrilateralsScreen> createState() => _QuadrilateralsScreenState();
}

class _QuadrilateralsScreenState extends State<QuadrilateralsScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _quadMode = 0; // 0..6 (Rect/Sq, Rhombus, Parallelogram, Kite, Trapezium, Irregular, Ratio)
  int _variant = 0; // Sub-variant within the selected quadrilateral mode
  bool _includePerpInRatio = true; // For Mode 6 Variant 0 (erect l1 at D to find |DP|)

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
  final TextEditingController _p5Ctrl = TextEditingController();

  QuadConstResult? _result;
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
    _p5Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _labelsCtrl.clear();
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _p4Ctrl.clear();
    _p5Ctrl.clear();
    _includePerpInRatio = true;
  }

  void _applyPreset(QuadConstPreset p) {
    setState(() {
      _quadMode = p.quadMode;
      _variant = p.variant;
      _labelsCtrl.text = p.labels;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
      _p4Ctrl.text = p.p4;
      _p5Ctrl.text = p.p5;
      _includePerpInRatio = p.includePerpInRatio;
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
            'Please enter a quadrilateral or ratio-division question or upload an image.',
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
      You are a strict JSON extractor for SS1 Construction of Quadrilaterals & Line-Ratio Division.
      Choose quadMode and variant:
      - quadMode 0 (Square & Rectangle): variant 0 (Rectangle: p1=L, p2=B), variant 1 (Square: p1=side).
      - quadMode 1 (Rhombus): variant 0 (Diagonals: p1=d1, p2=d2), variant 1 (Side & Angle: p1=side, p2=angleDeg).
      - quadMode 2 (Parallelogram): variant 0 (Diagonals: p1=d1, p2=d2, p3=angleBetweenDeg), variant 1 (2 Sides & Angle: p1=base, p2=slant, p3=angleDeg).
      - quadMode 3 (Kite): variant 0 (Main Axis & Opposite Angles: p1=axis, p2=angleB, p3=angleD), variant 1 (2 Diagonals & Split: p1=mainAxis, p2=minorAxis, p3=splitDist).
      - quadMode 4 (Trapezium): variant 0 (Parallel Sides + Height + Angle: p1=bottom, p2=top, p3=height, p4=angleDeg), variant 1 (Parallel Sides + Slant + Angle: p1=bottom, p2=top, p3=slant, p4=angleDeg).
      - quadMode 5 (Irregular Quad):
        * variant 0 (4 Sides + 1 Corner Angle): p1=base, p2=leftSide, p3=cornerAngleDeg, p4=topSide, p5=rightSide.
        * variant 1 (4 Sides + 1 Diagonal): p1=base, p2=rightSide, p3=diagonal, p4=leftSide, p5=topSide.
        * variant 2 (4 Sides + Angle With Diagonal): p1=baseAB, p2=angleCAB, p3=sideBC, p4=sideAD, p5=sideCD.
      - quadMode 6 (Line-Ratio Division m:n):
        * variant 0 (Triangle SAS + Ratio + Perp): p1=base, p2=leftSide, p3=angleDeg, p4=m, p5=n, includePerpInRatio=true.
        * variant 1 (Standalone Segment Ratio): p1=length, p2=m, p3=n, includePerpInRatio=false.

      Return ONLY valid JSON:
      {"quadMode": 4, "variant": 0, "labels": "P,Q,R,S", "p1": "5", "p2": "2", "p3": "3", "p4": "45", "p5": "", "includePerpInRatio": true}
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
        _quadMode = ((jsonMap['quadMode'] as num?)?.toInt() ?? 0).clamp(0, 6);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _labelsCtrl.text = (jsonMap['labels'] ?? '').toString();
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _p4Ctrl.text = (jsonMap['p4'] ?? '').toString();
        _p5Ctrl.text = (jsonMap['p5'] ?? '').toString();
        _includePerpInRatio = jsonMap['includePerpInRatio'] != false;
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please tap a Shape Card or 1-tap preset in the Visual Builder.',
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
    final res = QuadrilateralsLogic.solve(
      quadMode: _quadMode,
      variant: _variant,
      labelsRaw: _labelsCtrl.text,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      p4Raw: _p4Ctrl.text,
      p5Raw: _p5Ctrl.text,
      includePerpInRatio: _includePerpInRatio,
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

    switch (_quadMode) {
      case 0:
        final v = _previewLetters(_variant == 1 ? ['A', 'B', 'C', 'D'] : ['P', 'Q', 'R', 'S']);
        return _variant == 1
            ? '\\text{Square } ${v.join()}: \\; L = B = ${s(_p1Ctrl)}\\text{ cm}'
            : '\\text{Rectangle } ${v.join()}: \\; L = ${s(_p1Ctrl)}\\text{ cm}, \\; B = ${s(_p2Ctrl)}\\text{ cm}';
      case 1:
        final v = _previewLetters(['A', 'B', 'C', 'D']);
        return _variant == 0
            ? '\\text{Rhombus } ${v.join()}: \\; d_1 = ${s(_p1Ctrl)}\\text{ cm}, \\; d_2 = ${s(_p2Ctrl)}\\text{ cm}'
            : '\\text{Rhombus } ${v.join()}: \\; s = ${s(_p1Ctrl)}\\text{ cm}, \\; \\angle ${v[0]} = ${s(_p2Ctrl)}^\\circ';
      case 2:
        final v = _previewLetters(['P', 'Q', 'R', 'S']);
        return _variant == 0
            ? '\\text{Parallelogram } ${v.join()}: \\; d_1=${s(_p1Ctrl)}, \\; d_2=${s(_p2Ctrl)}\\text{ cm}, \\; \\theta=${s(_p3Ctrl)}^\\circ'
            : '\\text{Parallelogram } ${v.join()}: \\; a=${s(_p1Ctrl)}, \\; b=${s(_p2Ctrl)}\\text{ cm}, \\; \\angle ${v[0]}=${s(_p3Ctrl)}^\\circ';
      case 3:
        final v = _previewLetters(['A', 'B', 'C', 'D']);
        return _variant == 0
            ? '\\text{Kite } ${v.join()}: \\; |${v[1]}${v[3]}|=${s(_p1Ctrl)}\\text{ cm}, \\; \\angle ${v[1]}=${s(_p2Ctrl)}^\\circ, \\; \\angle ${v[3]}=${s(_p3Ctrl)}^\\circ'
            : '\\text{Kite } ${v.join()}: \\; d_1=${s(_p1Ctrl)}, \\; d_2=${s(_p2Ctrl)}\\text{ cm}, \\; k=${s(_p3Ctrl)}\\text{ cm}';
      case 4:
        final v = _previewLetters(['P', 'Q', 'R', 'S']);
        return _variant == 0
            ? '\\text{Trapezium } ${v.join()}: \\; a=${s(_p1Ctrl)}, \\; b=${s(_p2Ctrl)}, \\; h=${s(_p3Ctrl)}\\text{ cm}, \\; \\angle ${v[1]}=${s(_p4Ctrl)}^\\circ'
            : '\\text{Trapezium } ${v.join()}: \\; a=${s(_p1Ctrl)}, \\; b=${s(_p2Ctrl)}, \\; s=${s(_p3Ctrl)}\\text{ cm}, \\; \\angle ${v[1]}=${s(_p4Ctrl)}^\\circ';
      case 5:
        if (_variant == 0) {
          final v = _previewLetters(['S', 'R', 'Q', 'P']);
          return '\\text{Quad } ${v.join()}: \\; |${v[0]}${v[1]}|=${s(_p1Ctrl)}, \\; |${v[0]}${v[3]}|=${s(_p2Ctrl)}, \\; \\angle ${v[0]}=${s(_p3Ctrl)}^\\circ, \\; |${v[3]}${v[2]}|=${s(_p4Ctrl)}, \\; |${v[1]}${v[2]}|=${s(_p5Ctrl)}';
        } else if (_variant == 1) {
          final v = _previewLetters(['O', 'P', 'M', 'N']);
          return '\\text{Quad } ${v.join()}: \\; |${v[0]}${v[1]}|=${s(_p1Ctrl)}, \\; |${v[1]}${v[2]}|=${s(_p2Ctrl)}, \\; \\text{Diag } |${v[0]}${v[2]}|=${s(_p3Ctrl)}, \\; |${v[0]}${v[3]}|=${s(_p4Ctrl)}, \\; |${v[2]}${v[3]}|=${s(_p5Ctrl)}';
        } else {
          final v = _previewLetters(['A', 'B', 'C', 'D']);
          return '\\text{Quad } ${v.join()}: \\; |${v[0]}${v[1]}|=${s(_p1Ctrl)}, \\; \\angle ${v[2]}${v[0]}${v[1]}=${s(_p2Ctrl)}^\\circ, \\; |${v[1]}${v[2]}|=${s(_p3Ctrl)}, \\; |${v[0]}${v[3]}|=${s(_p4Ctrl)}, \\; |${v[2]}${v[3]}|=${s(_p5Ctrl)}';
        }
      default:
        final v = _previewLetters(_variant == 0 ? ['B', 'C', 'A'] : ['A', 'B', 'C']);
        return _variant == 0
            ? '\\triangle ${v[2]}${v[0]}${v[1]}: \\; |${v[0]}${v[1]}|=${s(_p1Ctrl)}, \\; |${v[0]}${v[2]}|=${s(_p2Ctrl)}, \\; \\angle ${v[0]}=${s(_p3Ctrl)}^\\circ, \\; \\text{Ratio } ${s(_p4Ctrl)}:${s(_p5Ctrl)}'
            : '\\text{Divide } |${v[0]}${v[1]}|=${s(_p1Ctrl)}\\text{ cm} \\text{ in Ratio } ${s(_p2Ctrl)} : ${s(_p3Ctrl)}';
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
  /// bold callouts (`**...**`), and italic emphasis (`*...*`).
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
    const presets = QuadrilateralsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Quadrilateral Examples (1-Tap):",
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
                    Icons.crop_square_rounded,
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
    const List<({int id, String title, String sub})> modes = [
      (id: 0, title: 'Rect / Sq', sub: 'Square &\nRectangle'),
      (id: 1, title: 'Rhombus', sub: 'Diagonals or\nSide & ∠'),
      (id: 2, title: 'Parallelogram', sub: 'Diagonals or\n2 Sides & ∠'),
      (id: 3, title: 'Kite', sub: 'Axis & Angles\nor Diagonals'),
      (id: 4, title: 'Trapezium', sub: 'Parallel Sides\n+ Height/Slant'),
      (id: 5, title: 'Irregular', sub: 'General\n4-Sided Quad'),
      (id: 6, title: 'Ratio m:n', sub: 'Line Division\n+ Perp l₁'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Quadrilateral or Ratio Construction:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _quadMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _quadMode = m.id;
                      _variant = 0;
                      _clearFields();
                    });
                  },
                  child: Container(
                    width: 118,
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
                            fontSize: 13.5,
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

  Widget _buildVariantSelector() {
    List<({int id, String label})> opts;
    switch (_quadMode) {
      case 0:
        opts = const [
          (id: 0, label: 'Rectangle (L & B)'),
          (id: 1, label: 'Square (L = B)'),
        ];
        break;
      case 1:
        opts = const [
          (id: 0, label: 'Both Diagonals (d₁, d₂)'),
          (id: 1, label: 'Side s & Angle θ'),
        ];
        break;
      case 2:
        opts = const [
          (id: 0, label: 'Both Diagonals + Angle'),
          (id: 1, label: '2 Adjacent Sides + Angle'),
        ];
        break;
      case 3:
        opts = const [
          (id: 0, label: 'Main Axis + 2 Opposite ∠s'),
          (id: 1, label: 'Main & Minor Diagonals + Split'),
        ];
        break;
      case 4:
        opts = const [
          (id: 0, label: 'Parallel Sides + Height h + ∠'),
          (id: 1, label: 'Parallel Sides + Slant Side + ∠'),
        ];
        break;
      case 5:
        opts = const [
          (id: 0, label: '4 Sides + 1 Corner Angle'),
          (id: 1, label: '4 Sides + 1 Diagonal'),
          (id: 2, label: '4 Sides + Angle With Diagonal'),
        ];
        break;
      default:
        opts = const [
          (id: 0, label: 'Triangle SAS + Ratio m:n (+ Perp l₁)'),
          (id: 1, label: 'Standalone Segment Ratio m:n'),
        ];
        break;
    }

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: opts.map((o) {
        final bool sel = _variant == o.id;
        return ChoiceChip(
          visualDensity: VisualDensity.compact,
          label: Text(
            o.label,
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
          onSelected: (_) {
            setState(() {
              _variant = o.id;
              _clearFields();
            });
          },
        );
      }).toList(),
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

    final String labelHint = _quadMode == 6
        ? (_variant == 0 ? 'e.g. B,C,A (BaseLeft,BaseRight,Apex)' : 'e.g. A,B')
        : 'e.g. P,Q,R,S or A,B,C,D';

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
            label: 'Live Construction Plan (Textbook View):',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Includes Step 1 Property Recall + Interactive Compass Playback + Zero Skipped Steps!',
          ),
          const SizedBox(height: 12),
          _buildSectionTitle("2. Choose Given Information Variant:"),
          const SizedBox(height: 6),
          _buildVariantSelector(),
          const SizedBox(height: 12),
          _buildSectionTitle("3. Enter Vertex Letters (Optional) & Measurements:"),
          const SizedBox(height: 8),
          slot(
            _labelsCtrl,
            'Vertex Letters (Optional)',
            labelHint,
            kb: TextInputType.text,
          ),
          const SizedBox(height: 10),

          // Mode 0: Square & Rectangle
          if (_quadMode == 0) ...[
            if (_variant == 1)
              slot(_p1Ctrl, 'Square Side Length (cm)', 'e.g. 4')
            else
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Length L (cm)', 'e.g. 6')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Breadth B (cm)', 'e.g. 4')),
                ],
              ),
          ]
          // Mode 1: Rhombus
          else if (_quadMode == 1) ...[
            if (_variant == 0)
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Diagonal d₁ (cm)', 'e.g. 6')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Diagonal d₂ (cm)', 'e.g. 4')),
                ],
              )
            else
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Side Length s (cm)', 'e.g. 5')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Included Angle (°)', 'e.g. 60')),
                ],
              ),
          ]
          // Mode 2: Parallelogram
          else if (_quadMode == 2) ...[
              if (_variant == 0)
                Row(
                  children: [
                    Expanded(child: slot(_p1Ctrl, 'Diag d₁ (cm)', 'e.g. 8')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p2Ctrl, 'Diag d₂ (cm)', 'e.g. 6')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p3Ctrl, 'Angle (°)', 'e.g. 60')),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(child: slot(_p1Ctrl, 'Base a (cm)', 'e.g. 6.4')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p2Ctrl, 'Slant b (cm)', 'e.g. 4.7')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p3Ctrl, 'Angle (°)', 'e.g. 120')),
                  ],
                ),
            ]
            // Mode 3: Kite
            else if (_quadMode == 3) ...[
                if (_variant == 0)
                  Row(
                    children: [
                      Expanded(child: slot(_p1Ctrl, 'Main Axis (cm)', 'e.g. 8')),
                      const SizedBox(width: 6),
                      Expanded(child: slot(_p2Ctrl, 'Angle ∠B (°)', 'e.g. 90')),
                      const SizedBox(width: 6),
                      Expanded(child: slot(_p3Ctrl, 'Angle ∠D (°)', 'e.g. 60')),
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(child: slot(_p1Ctrl, 'Main Axis (cm)', 'e.g. 10')),
                      const SizedBox(width: 6),
                      Expanded(child: slot(_p2Ctrl, 'Minor Axis (cm)', 'e.g. 6')),
                      const SizedBox(width: 6),
                      Expanded(child: slot(_p3Ctrl, 'Split k (cm)', 'e.g. 3')),
                    ],
                  ),
              ]
              // Mode 4: Trapezium
              else if (_quadMode == 4) ...[
                  Row(
                    children: [
                      Expanded(child: slot(_p1Ctrl, 'Bottom Base a', 'e.g. 5')),
                      const SizedBox(width: 8),
                      Expanded(child: slot(_p2Ctrl, 'Top Parallel b', 'e.g. 2')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: slot(
                          _p3Ctrl,
                          _variant == 0 ? 'Height h (cm)' : 'Slant Side s (cm)',
                          _variant == 0 ? 'e.g. 3' : 'e.g. 6',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: slot(_p4Ctrl, 'Base Angle (°)', _variant == 0 ? 'e.g. 45' : 'e.g. 30'),
                      ),
                    ],
                  ),
                ]
                // Mode 5: Irregular Quadrilateral
                else if (_quadMode == 5) ...[
                    if (_variant == 0) ...[
                      Row(
                        children: [
                          Expanded(child: slot(_p1Ctrl, 'Base |SR|', 'e.g. 8')),
                          const SizedBox(width: 6),
                          Expanded(child: slot(_p2Ctrl, 'Left |SP|', 'e.g. 6')),
                          const SizedBox(width: 6),
                          Expanded(child: slot(_p3Ctrl, 'Angle ∠S (°)', 'e.g. 60')),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: slot(_p4Ctrl, 'Top |PQ|', 'e.g. 6')),
                          const SizedBox(width: 8),
                          Expanded(child: slot(_p5Ctrl, 'Right |RQ|', 'e.g. 7')),
                        ],
                      ),
                    ] else if (_variant == 1) ...[
                      Row(
                        children: [
                          Expanded(child: slot(_p1Ctrl, 'Base |OP|', 'e.g. 11')),
                          const SizedBox(width: 6),
                          Expanded(child: slot(_p2Ctrl, 'Side |PM|', 'e.g. 6')),
                          const SizedBox(width: 6),
                          Expanded(child: slot(_p3Ctrl, 'Diag |OM|', 'e.g. 9')),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: slot(_p4Ctrl, 'Side |ON|', 'e.g. 5')),
                          const SizedBox(width: 8),
                          Expanded(child: slot(_p5Ctrl, 'Side |MN|', 'e.g. 8')),
                        ],
                      ),
                    ] else ...[
                      Row(
                        children: [
                          Expanded(child: slot(_p1Ctrl, 'Base |AB|', 'e.g. 4')),
                          const SizedBox(width: 6),
                          Expanded(child: slot(_p2Ctrl, '∠CAB (°)', 'e.g. 30')),
                          const SizedBox(width: 6),
                          Expanded(child: slot(_p3Ctrl, 'Side |BC|', 'e.g. 5')),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: slot(_p4Ctrl, 'Side |AD|', 'e.g. 3.5')),
                          const SizedBox(width: 8),
                          Expanded(child: slot(_p5Ctrl, 'Side |CD|', 'e.g. 5')),
                        ],
                      ),
                    ],
                  ]
                  // Mode 6: WAEC Line-Ratio Division m : n
                  else ...[
                      if (_variant == 0) ...[
                        Row(
                          children: [
                            Expanded(child: slot(_p1Ctrl, 'Base |BC|', 'e.g. 8')),
                            const SizedBox(width: 6),
                            Expanded(child: slot(_p2Ctrl, 'Side |BA|', 'e.g. 6')),
                            const SizedBox(width: 6),
                            Expanded(child: slot(_p3Ctrl, 'Angle ∠B (°)', 'e.g. 60')),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(child: slot(_p4Ctrl, 'Ratio Part m', 'e.g. 8')),
                            const SizedBox(width: 8),
                            Expanded(child: slot(_p5Ctrl, 'Ratio Part n', 'e.g. 2')),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Checkbox(
                              value: _includePerpInRatio,
                              activeColor: Colors.deepPurple,
                              onChanged: (val) =>
                                  setState(() => _includePerpInRatio = val ?? true),
                            ),
                            const Expanded(
                              child: Text(
                                'Erect 90° perpendicular l₁ at D to meet opposite side at P (measure |DP|)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.deepPurple,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        Row(
                          children: [
                            Expanded(child: slot(_p1Ctrl, 'Segment |AB| (cm)', 'e.g. 10.2')),
                            const SizedBox(width: 6),
                            Expanded(child: slot(_p2Ctrl, 'Part m', 'e.g. 2')),
                            const SizedBox(width: 6),
                            Expanded(child: slot(_p3Ctrl, 'Part n', 'e.g. 3')),
                          ],
                        ),
                      ],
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
                  "📐 Shape Builder",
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
                    "Snap a photo or type any Rectangle, Square, Rhombus, Parallelogram, Kite, Trapezium, Irregular Quad, or Ratio-Division question!",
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
              labelText: "Quadrilateral / Ratio Construction Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Construct a rhombus ABCD with diagonals 6 cm and 4 cm, and measure the length of each side.",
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
              "Construct Shape Step-by-Step",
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

  Widget _buildPlaybackControlBar(QuadConstResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final QuadConstStep activeInfo =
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
                        ? '**Complete Construction Shown!** Tap **Step 1** or **Next** to replay every compass arc one move at a time.'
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
      QuadConstCanvasData cd,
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
                color: cd.isImpossibleShape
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
                  bgColor: cd.isImpossibleShape
                      ? Colors.red.shade50
                      : Colors.green.shade50,
                  borderColor: cd.isImpossibleShape
                      ? Colors.red.shade700
                      : Colors.green.shade700,
                  titleColor: cd.isImpossibleShape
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
                  color: cd.isImpossibleShape
                      ? Colors.red.shade600
                      : Colors.deepPurple,
                  width: 1.8,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CustomPaint(
                  painter: _QuadrilateralConstructionPainter(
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
              color: cd.isImpossibleShape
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

    final QuadConstCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    const double canvasHeight = 540.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 28),
        if (_result!.propertyRecallTitle.isNotEmpty) ...[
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
                      Icons.lightbulb_rounded,
                      color: Colors.orange.shade800,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _result!.propertyRecallTitle,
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
                  _result!.propertyRecallBody,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Colors.grey.shade900,
                    height: 1.45,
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
                "1. Interactive Construction Board:",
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
          "4. Step-by-Step Construction Guide (Tap Any Step to Preview on Board!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((QuadConstStep st) {
          final bool isActive =
              !_showAllSteps && _playbackStep == st.stepNumber;
          final List<String> mathLines = st.mathLinesLaTeX
              .map((String l) => l.trim())
              .where((String l) => l.isNotEmpty)
              .toList();

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            elevation: isActive ? 3 : 1,
            color: st.isPropertyRecall ? Colors.amber.shade50 : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isActive
                    ? Colors.deepOrange
                    : (st.isPropertyRecall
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
                      : (st.isPropertyRecall
                      ? Colors.orange.shade700
                      : Colors.deepPurple.shade100),
                  foregroundColor: (isActive || st.isPropertyRecall)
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
                        color: st.isPropertyRecall
                            ? Colors.orange.shade200
                            : Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        st.isPropertyRecall
                            ? '💡 ${st.toolUsed}'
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
          'Construction of Quadrilaterals',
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

/// Exact Euclidean Quadrilateral & Ratio-Division CustomPainter with Step-by-Step Playback!
/// Preserves strict 1:1 uniform aspect ratio, renders parallel chevrons (`>` / `>>`),
/// equal-side tick marks (`|` / `||`), diagonals, compass arcs, and glowing pin badges.
class _QuadrilateralConstructionPainter extends CustomPainter {
  final QuadConstCanvasData data;
  final int visibleUpToStep;
  final int highlightStep;

  const _QuadrilateralConstructionPainter({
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

    // 2. Fixed world bounding box across ALL steps (zero viewport jump during playback!)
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
    const double pad = 44.0;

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

    // 5. Draw Segments, Sides, Diagonals, Parallel Chevrons & Equal Ticks
    for (final seg in data.segments) {
      if (seg.stepIndex > visibleUpToStep) continue;
      final bool isActive = seg.stepIndex == highlightStep;
      final Offset p1 = toCanvas(seg.x1, seg.y1);
      final Offset p2 = toCanvas(seg.x2, seg.y2);

      final Color col = isActive
          ? Colors.deepOrange
          : (seg.isFollowUpResult
          ? Colors.teal.shade700
          : (seg.isFinalShapeSide
          ? Colors.red.shade700
          : (seg.isDiagonal
          ? Colors.indigo.shade600
          : (seg.isGuideline
          ? Colors.blueGrey.shade300
          : Colors.deepPurple.shade800))));

      final Paint sp = Paint()
        ..color = col
        ..strokeWidth = seg.isFinalShapeSide
            ? 2.9
            : (seg.isFollowUpResult
            ? 2.6
            : (isActive
            ? 2.6
            : (seg.isDiagonal
            ? 1.9
            : (seg.isGuideline ? 1.4 : 2.0))))
        ..strokeCap = StrokeCap.round;

      if (seg.isDashed) {
        _drawDashed(canvas, p1, p2, sp);
      } else {
        canvas.drawLine(p1, p2, sp);
      }

      final double segAng = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);
      final Offset mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);

      if (seg.arrowEnd) {
        const double hl = 8.5;
        canvas.drawLine(
          p2,
          Offset(p2.dx - hl * math.cos(segAng - 0.42),
              p2.dy - hl * math.sin(segAng - 0.42)),
          sp,
        );
        canvas.drawLine(
          p2,
          Offset(p2.dx - hl * math.cos(segAng + 0.42),
              p2.dy - hl * math.sin(segAng + 0.42)),
          sp,
        );
      }

      // Parallel chevrons (> or >>)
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

      // Equal-length perpendicular tick marks (| or ||)
      if (seg.equalTickMarks > 0) {
        final double ux = math.cos(segAng);
        final double uy = math.sin(segAng);
        final double nx = -uy;
        final double ny = ux;
        const double tickHalf = 5.5;
        final double baseOffset = seg.parallelChevrons > 0 ? 15.0 : 0.0;
        for (int t = 0; t < seg.equalTickMarks; t++) {
          final double shift =
              baseOffset + (t - (seg.equalTickMarks - 1) / 2.0) * 5.0;
          final Offset center =
          Offset(mid.dx + ux * shift, mid.dy + uy * shift);
          canvas.drawLine(
            Offset(center.dx - nx * tickHalf, center.dy - ny * tickHalf),
            Offset(center.dx + nx * tickHalf, center.dy + ny * tickHalf),
            sp,
          );
        }
      }

      if (seg.midLabel.isNotEmpty) {
        final Offset lblCenter = Offset(mid.dx, mid.dy - 13);
        _drawText(
          canvas,
          seg.midLabel,
          lblCenter,
          fontSize: 10.2,
          color: seg.isFollowUpResult
              ? Colors.teal.shade900
              : (seg.isDiagonal
              ? Colors.indigo.shade900
              : Colors.deepPurple.shade900),
          pillBg: true,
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
          Offset(c.dx, c.dy - 6),
          Offset(c.dx, c.dy + 6),
          Paint()
            ..color = Colors.deepPurple.shade800
            ..strokeWidth = 2.0,
        );
      }
      canvas.drawCircle(
        c,
        isActive ? 4.8 : (pt.isHighlightPoint ? 4.4 : 3.4),
        Paint()
          ..color = isActive
              ? Colors.deepOrange
              : (pt.isHighlightPoint
              ? Colors.teal.shade700
              : Colors.deepPurple.shade900),
      );
      _drawText(
        canvas,
        pt.label,
        Offset(c.dx + pt.labelDx, c.dy + pt.labelDy),
        fontSize: 12.0,
        color: isActive
            ? Colors.deepOrange.shade900
            : (pt.isHighlightPoint
            ? Colors.teal.shade900
            : Colors.red.shade800),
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
  bool shouldRepaint(covariant _QuadrilateralConstructionPainter oldDelegate) =>
      true;
}