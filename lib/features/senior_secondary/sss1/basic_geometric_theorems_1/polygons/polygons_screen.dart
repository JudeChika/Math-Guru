import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'polygons_logic.dart';
import 'polygons_models.dart';

class PolygonsScreen extends StatefulWidget {
  const PolygonsScreen({super.key});

  @override
  State<PolygonsScreen> createState() => _PolygonsScreenState();
}

class _PolygonsScreenState extends State<PolygonsScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Polygon Builder
  int _polyMode = 0; // 0..5
  int _variant = 0;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();
  final TextEditingController _p4Ctrl = TextEditingController();
  final TextEditingController _p5Ctrl = TextEditingController();
  final TextEditingController _p6Ctrl = TextEditingController();

  PolyTheoremResult? _result;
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
    _p5Ctrl.dispose();
    _p6Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _p4Ctrl.clear();
    _p5Ctrl.clear();
    _p6Ctrl.clear();
  }

  void _applyPreset(PolyPreset p) {
    setState(() {
      _polyMode = p.polyMode;
      _variant = p.variant;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
      _p4Ctrl.text = p.p4;
      _p5Ctrl.text = p.p5;
      _p6Ctrl.text = p.p6;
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
          content: Text('Please enter a polygon question or upload an image.'),
        ),
      );
      return;
    }

    setState(() {
      _isLoadingAI = true;
      _result = null;
    });

    try {
      // Replace with your project's Gemini API key or --dart-define=GEMINI_API_KEY=...
      const String apiKey = String.fromEnvironment(
        'GEMINI_API_KEY',
        defaultValue: 'AQ.Ab8RN6KkjCtOzLWqngmHJauciZcFBcOm0yrBvlw5O_-NEU_A9w',
      );
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: apiKey);

      final promptText = '''
      You are a strict JSON extractor for SS1 Basic Geometric Theorems — Polygons.
      Choose polyMode & variant:
      - polyMode 0 (Polygon Explorer): variant 0 (number of sides n in p1), variant 1 (re-entrant demo).
      - polyMode 1 (Formal Proofs): variant 0 (Theorem 4 interior sum), variant 1 (Theorem 5 exterior sum).
      - polyMode 2 (Interior Sum <-> Sides): variant 0 (given n in p1 -> sum), variant 1 (given sum in p1 -> find n).
      - polyMode 3 (Regular Polygon Angle <-> Sides): variant 0 (given each interior angle in p1 -> find n), variant 1 (given each exterior angle in p1 -> find n), variant 2 (algebraic side count e.g. "2A + 1" in p1 and interior angle in p2 -> find A).
      - polyMode 4 (Algebraic Polygon Angles): variant 0 (interior angles in p1..p6), variant 1 (exterior angles in p1..p6).
      - polyMode 5 (Partially Equal & Exterior Bridge): variant 0 (total sides n in p1, one known angle in p2, rest equal), variant 1 (n-1 known interior angles in p1..p6 -> find missing interior & exterior).

      Return ONLY valid JSON:
      {"polyMode": 4, "variant": 1, "p1": "y", "p2": "2y + 5", "p3": "y + 15", "p4": "2y + 10", "p5": "", "p6": ""}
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
        _polyMode = ((jsonMap['polyMode'] as num?)?.toInt() ?? 0).clamp(0, 5);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _p4Ctrl.text = (jsonMap['p4'] ?? '').toString();
        _p5Ctrl.text = (jsonMap['p5'] ?? '').toString();
        _p6Ctrl.text = (jsonMap['p6'] ?? '').toString();
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please tap a Polygon Mode card or 1-tap preset in the Visual Builder.',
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
    final res = PolygonsLogic.solve(
      polyMode: _polyMode,
      variant: _variant,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      p4Raw: _p4Ctrl.text,
      p5Raw: _p5Ctrl.text,
      p6Raw: _p6Ctrl.text,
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
    String s(TextEditingController c) => c.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(c.text);

    switch (_polyMode) {
      case 0:
        return _variant == 0
            ? '\\text{Explore Regular Polygon: } n = ${s(_p1Ctrl)} \\text{ sides}'
            : '\\text{Re-entrant (Concave) Polygon: Reflex } \\angle > 180^\\circ';
      case 1:
        return _variant == 0
            ? '\\textbf{Theorem 4 Proof: } \\text{Interior Sum} = (2n - 4)\\text{ right }\\angle\\text{s}'
            : '\\textbf{Theorem 5 Proof: } \\text{Exterior Sum} = 4\\text{ right }\\angle\\text{s} = 360^\\circ';
      case 2:
        return _variant == 0
            ? '\\text{Interior Sum} = (2 \\times ${s(_p1Ctrl)} - 4) \\times 90^\\circ'
            : '(2n - 4) \\times 90^\\circ = ${s(_p1Ctrl)}^\\circ \\implies n = ?';
      case 3:
        if (_variant == 0) {
          return '\\text{Regular Int } = ${s(_p1Ctrl)}^\\circ \\implies n = \\frac{360^\\circ}{180^\\circ - ${s(_p1Ctrl)}^\\circ}';
        }
        if (_variant == 1) {
          return '\\text{Regular Ext } = ${s(_p1Ctrl)}^\\circ \\implies n = \\frac{360^\\circ}{${s(_p1Ctrl)}^\\circ}';
        }
        return '${s(_p1Ctrl)}\\text{ sides}, \\; \\text{Int} = ${s(_p2Ctrl)}^\\circ';
      case 4:
        final filled = [_p1Ctrl, _p2Ctrl, _p3Ctrl, _p4Ctrl, _p5Ctrl, _p6Ctrl]
            .where((c) => c.text.trim().isNotEmpty)
            .map((c) => '(${s(c)})^\\circ')
            .toList();
        final lhs = filled.isEmpty
            ? '(\\square)^\\circ + (\\square)^\\circ + (\\square)^\\circ'
            : filled.join(' + ');
        final rhs = _variant == 1
            ? '360^\\circ'
            : (filled.length >= 3 ? '${(filled.length - 2) * 180}^\\circ' : '(n-2)\\times 180^\\circ');
        return '$lhs = $rhs';
      default:
        if (_variant == 0) {
          return 'n=${s(_p1Ctrl)}, \\; \\text{1 Angle}=${s(_p2Ctrl)}^\\circ, \\; \\text{Rest Equal} = x';
        }
        final filled = [_p1Ctrl, _p2Ctrl, _p3Ctrl, _p4Ctrl, _p5Ctrl, _p6Ctrl]
            .where((c) => c.text.trim().isNotEmpty)
            .map((c) => '${s(c)}^\\circ')
            .toList();
        final lhs = filled.isEmpty ? '\\square^\\circ + \\square^\\circ + \\square^\\circ' : filled.join(' + ');
        return '$lhs + \\text{Int} \\to \\text{Exterior } \\angle';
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
    const presets = PolygonsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 Polygon Proofs & WAEC Exam Problems (1-Tap):",
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: presets.map((p) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ActionChip(
                  avatar: Icon(
                    p.polyMode == 1
                        ? Icons.menu_book_rounded
                        : Icons.hexagon_outlined,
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
      (id: 0, title: 'Explorer', sub: 'Names, Class\n& Triangles'),
      (id: 1, title: 'Formal Proofs', sub: 'Theorems 4\n& 5 Studio'),
      (id: 2, title: 'Sum ↔ Sides', sub: '(2n−4)×90°\n& Find n'),
      (id: 3, title: 'Regular ∠s', sub: 'Int/Ext ∠\n& (2A+1)'),
      (id: 4, title: 'Algebra ∠s', sub: 'Int or Ext\nLinear Terms'),
      (id: 5, title: 'Mixed & Ext', sub: 'Equal Rest &\n4th Ext Bridge'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Polygon Topic or Problem Type:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _polyMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _polyMode = m.id;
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
    switch (_polyMode) {
      case 0:
        opts = const [
          (id: 0, label: 'Convex / Regular Polygon (n = 3..20)'),
          (id: 1, label: 'Re-entrant (Concave) Demo'),
        ];
        break;
      case 1:
        opts = const [
          (id: 0, label: 'Theorem 4 (Interior Sum = (2n − 4) Right ∠s)'),
          (id: 1, label: 'Theorem 5 (Exterior Sum = 4 Right ∠s = 360°)'),
        ];
        break;
      case 2:
        opts = const [
          (id: 0, label: 'Given n (or Name) → Find Interior Sum'),
          (id: 1, label: 'Given Interior Sum S° → Find Sides n'),
        ];
        break;
      case 3:
        opts = const [
          (id: 0, label: 'Given Each Interior ∠ → Find n'),
          (id: 1, label: 'Given Each Exterior ∠ → Find n'),
          (id: 2, label: 'Algebraic Sides (2A+1) + Int ∠ → Find A'),
        ];
        break;
      case 4:
        opts = const [
          (id: 0, label: 'Interior Angles Sum = (2n − 4) × 90°'),
          (id: 1, label: 'Exterior Angles Sum = 360°'),
        ];
        break;
      default:
        opts = const [
          (id: 0, label: '1 Known Angle + Remaining (n − 1) Equal'),
          (id: 1, label: '(n − 1) Known Angles → Missing Int & Ext ∠'),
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

  /// 1-tap Table 13.1 quick picker for Mode 0 / Mode 2 Variant 0!
  Widget _buildQuickPolygonNameChips() {
    const List<({int n, String name})> quickNames = [
      (n: 3, name: 'Triangle (3)'),
      (n: 4, name: 'Quad (4)'),
      (n: 5, name: 'Pentagon (5)'),
      (n: 6, name: 'Hexagon (6)'),
      (n: 7, name: 'Heptagon (7)'),
      (n: 8, name: 'Octagon (8)'),
      (n: 9, name: 'Nonagon (9)'),
      (n: 10, name: 'Decagon (10)'),
      (n: 12, name: 'Dodecagon (12)'),
      (n: 15, name: 'Pentedecagon (15)'),
      (n: 20, name: 'Icosagon (20)'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          'Or Tap Any Polygon From Table 13.1:',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: Colors.deepPurple.shade700,
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: quickNames.map((q) {
              return Padding(
                padding: const EdgeInsets.only(right: 6.0),
                child: ActionChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    q.name,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  backgroundColor: Colors.white,
                  side: BorderSide(color: Colors.deepPurple.shade200),
                  onPressed: () {
                    setState(() => _p1Ctrl.text = '${q.n}');
                    _solveManual();
                  },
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

    final bool needsNoInputs =
        _polyMode == 1 || (_polyMode == 0 && _variant == 1);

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
            label: 'Live Polygon Equation / Theorem Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Includes 4-Part WAEC Formal Proofs + Table 13.1 Triangulation + Zero Skipped Algebra!',
          ),
          const SizedBox(height: 12),
          _buildSectionTitle("2. Choose Mode Variant:"),
          const SizedBox(height: 6),
          _buildVariantSelector(),
          const SizedBox(height: 12),

          if (needsNoInputs) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.deepPurple.shade200),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.deepPurple, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'No manual numbers needed! Tap the purple button below to launch the interactive diagram & step-by-step formal proof.',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            _buildSectionTitle("3. Enter Polygon Sides, Angles or Expressions:"),
            const SizedBox(height: 8),

            // Mode 0 Variant 0: Polygon Explorer
            if (_polyMode == 0) ...[
              slot(
                _p1Ctrl,
                'Number of Sides n (or Name)',
                'e.g. 6, 12, or Octagon',
                kb: TextInputType.text,
              ),
              _buildQuickPolygonNameChips(),
            ]
            // Mode 2: Interior Sum <-> Sides
            else if (_polyMode == 2) ...[
              if (_variant == 0) ...[
                slot(
                  _p1Ctrl,
                  'Number of Sides n (or Name)',
                  'e.g. 12 or Dodecagon',
                  kb: TextInputType.text,
                ),
                _buildQuickPolygonNameChips(),
              ] else
                slot(_p1Ctrl, 'Sum of Interior Angles (°)', 'e.g. 900 or 2520'),
            ]
            // Mode 3: Regular Polygon Angle <-> Sides
            else if (_polyMode == 3) ...[
                if (_variant == 0)
                  slot(_p1Ctrl, 'Each Interior Angle (°)', 'e.g. 156 or 150')
                else if (_variant == 1)
                  slot(_p1Ctrl, 'Each Exterior Angle (°)', 'e.g. 24 or 30')
                else
                  Row(
                    children: [
                      Expanded(
                        child: slot(_p1Ctrl, 'Sides Expression', 'e.g. 2A + 1',
                            kb: TextInputType.text),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: slot(_p2Ctrl, 'Each Interior ∠ (°)', 'e.g. 140'),
                      ),
                    ],
                  ),
              ]
              // Mode 4: Algebraic Interior / Exterior Polygon Angles (up to 6 slots!)
              else if (_polyMode == 4) ...[
                  Text(
                    'Fill 3 to 6 angle boxes (leave unused boxes empty — n is counted automatically!).',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.grey.shade700,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                          child: slot(_p1Ctrl, 'Angle 1', 'e.g. y',
                              kb: TextInputType.text)),
                      const SizedBox(width: 6),
                      Expanded(
                          child: slot(_p2Ctrl, 'Angle 2', 'e.g. 2y+5',
                              kb: TextInputType.text)),
                      const SizedBox(width: 6),
                      Expanded(
                          child: slot(_p3Ctrl, 'Angle 3', 'e.g. y+15',
                              kb: TextInputType.text)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                          child: slot(_p4Ctrl, 'Angle 4 (Opt)', 'e.g. 2y+10',
                              kb: TextInputType.text)),
                      const SizedBox(width: 6),
                      Expanded(
                          child: slot(_p5Ctrl, 'Angle 5 (Opt)', 'e.g. x+20',
                              kb: TextInputType.text)),
                      const SizedBox(width: 6),
                      Expanded(
                          child: slot(_p6Ctrl, 'Angle 6 (Opt)', 'Opt',
                              kb: TextInputType.text)),
                    ],
                  ),
                ]
                // Mode 5: Partially Equal & Exterior Bridge
                else ...[
                    if (_variant == 0)
                      Row(
                        children: [
                          Expanded(
                            child: slot(_p1Ctrl, 'Sides n (or Name)', 'e.g. 8 or 5',
                                kb: TextInputType.text),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: slot(_p2Ctrl, 'One Known Angle (°)', 'e.g. 156'),
                          ),
                        ],
                      )
                    else ...[
                      Text(
                        'Enter the (n − 1) known interior angles (leave unused boxes empty):',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey.shade700,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: slot(_p1Ctrl, 'Angle 1 (°)', 'e.g. 98')),
                          const SizedBox(width: 6),
                          Expanded(child: slot(_p2Ctrl, 'Angle 2 (°)', 'e.g. 72')),
                          const SizedBox(width: 6),
                          Expanded(child: slot(_p3Ctrl, 'Angle 3 (Opt)', 'e.g. 105')),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: slot(_p4Ctrl, 'Angle 4 (Opt)', 'Opt')),
                          const SizedBox(width: 6),
                          Expanded(child: slot(_p5Ctrl, 'Angle 5 (Opt)', 'Opt')),
                          const SizedBox(width: 6),
                          Expanded(child: slot(_p6Ctrl, 'Angle 6 (Opt)', 'Opt')),
                        ],
                      ),
                    ],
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
                  "⬡ Polygon Builder",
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
                    "Snap a photo or type any Polygon Interior/Exterior Sum, Regular Polygon, or WAEC Algebraic Angle question!",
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
                  child: const Text("Remove", style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          TextField(
            controller: _aiController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: "Polygon Theorem Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. A regular polygon of (2A + 1) sides has 140° as the size of each interior angle. Find A.",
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
                "Extract & Launch Step-by-Step Solver",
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
            icon: Icon(
              _polyMode == 1
                  ? Icons.menu_book_rounded
                  : Icons.hexagon_rounded,
              color: Colors.white,
            ),
            label: Text(
              _polyMode == 1
                  ? "Launch Interactive Formal Proof"
                  : "Solve & Visualise Step-by-Step",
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

  /// Official WAEC 4-part Formal Proof Card synced with diagram playback.
  Widget _buildFormalProofCard(PolyFormalProof proof) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.indigo.shade300, width: 1.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_rounded,
                  color: Colors.indigo.shade800, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Official WAEC 4-Part Formal Proof — ${proof.theoremTitle}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                    color: Colors.indigo.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            proof.statementWords,
            style: TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: Colors.grey.shade800,
              height: 1.4,
            ),
          ),
          const Divider(height: 18),
          _buildProofMetaRow('1. Given:', proof.givenLaTeX, isMath: true),
          const SizedBox(height: 6),
          _buildProofMetaRow('2. To Prove:', proof.toProveLaTeX, isMath: true),
          const SizedBox(height: 6),
          _buildProofMetaRow('3. Construction:', proof.constructionText,
              isMath: false),
          const SizedBox(height: 12),
          Text(
            '4. Formal Proof (Tap any row to spotlight on the board!):',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: Colors.indigo.shade900,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.indigo.shade200),
            ),
            child: Column(
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade100,
                    borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(7)),
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Text(
                          'Statement',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.indigo,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        flex: 5,
                        child: Text(
                          'Geometric Reason',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.indigo,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (int i = 0; i < proof.proofRows.length; i++) ...[
                  if (i > 0)
                    Divider(
                        height: 1, thickness: 1, color: Colors.indigo.shade50),
                  InkWell(
                    onTap: () {
                      setState(() {
                        _showAllSteps = false;
                        _playbackStep = proof.proofRows[i].stepIndex;
                      });
                    },
                    child: Container(
                      color: (!_showAllSteps &&
                          _playbackStep == proof.proofRows[i].stepIndex)
                          ? Colors.amber.shade50
                          : Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 5,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Math.tex(
                                proof.proofRows[i].statementLaTeX,
                                textStyle: const TextStyle(
                                  fontSize: 13.0,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 5,
                            child: Text(
                              proof.proofRows[i].reasonText,
                              style: TextStyle(
                                fontSize: 12.0,
                                color: Colors.grey.shade800,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProofMetaRow(String label, String content,
      {required bool isMath}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
              color: Colors.indigo.shade900,
            ),
          ),
        ),
        Expanded(
          child: isMath
              ? SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Math.tex(
              content,
              textStyle: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
          )
              : Text(
            content,
            style: TextStyle(
              fontSize: 12.5,
              color: Colors.grey.shade900,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaybackControlBar(PolyTheoremResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final PolyTheoremStep activeInfo =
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
                        ? '**Complete Polygon Board Shown!** Tap **Step 1**, any proof row, or any step card below to spotlight each move.'
                        : '**Rule: ${activeInfo.ruleUsed}** — ${activeInfo.title}',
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
      PolyCanvasData cd,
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
                  painter: _PolygonTheoremPainter(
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

    final PolyCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    const double canvasHeight = 540.0;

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
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Polygon Theorem Board:",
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
        if (_result!.formalProof != null) ...[
          const SizedBox(height: 24),
          _buildFormalProofCard(_result!.formalProof!),
        ],
        const SizedBox(height: 30),
        const Text(
          "2. Verified Answers & Checks:",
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
          "3. Exam-Ready Proof / Solution Protocol:",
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
            padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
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
        ..._result!.steps.map((PolyTheoremStep st) {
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
                            : '⬡ Rule: ${st.ruleUsed}',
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
          'Polygons & Angle Theorems',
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

/// Exact Euclidean Polygon Theorem CustomPainter with Step-by-Step Spotlight!
class _PolygonTheoremPainter extends CustomPainter {
  final PolyCanvasData data;
  final int visibleUpToStep;
  final int highlightStep;

  const _PolygonTheoremPainter({
    required this.data,
    required this.visibleUpToStep,
    required this.highlightStep,
  });

  Color _colorForRole(PolyLayerRole role, bool isActive) {
    if (isActive) return Colors.deepOrange;
    switch (role) {
      case PolyLayerRole.polygonEdge:
        return Colors.red.shade700;
      case PolyLayerRole.auxiliaryLine:
        return Colors.deepPurple.shade600;
      case PolyLayerRole.highlightShape:
        return Colors.teal.shade700;
      case PolyLayerRole.targetResult:
        return Colors.green.shade700;
      case PolyLayerRole.guideline:
        return Colors.blueGrey.shade400;
    }
  }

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

    // 1. Subtle drafting paper grid
    final Paint bgGrid = Paint()
      ..color = Colors.blueGrey.shade50
      ..strokeWidth = 0.8;
    for (double x = 0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), bgGrid);
    }
    for (double y = 0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), bgGrid);
    }

    // 2. Fixed world bounding box across ALL elements (no viewport jump!)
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

    for (final f in data.fills) {
      for (final v in f.vertices) {
        include(v.x, v.y);
      }
    }
    for (final pt in data.points) {
      include(pt.x, pt.y);
    }
    for (final ln in data.lines) {
      include(ln.x1, ln.y1);
      include(ln.x2, ln.y2);
    }
    for (final arc in data.arcs) {
      for (int i = 0; i <= 8; i++) {
        final double a = arc.startAngleRad + arc.sweepAngleRad * i / 8.0;
        include(
          arc.cx + (arc.radius + arc.labelRadiusOffset) * math.cos(a),
          arc.cy + (arc.radius + arc.labelRadiusOffset) * math.sin(a),
        );
      }
    }

    if (!minX.isFinite) return;
    final double wSpan = math.max(maxX - minX, 3.0);
    final double hSpan = math.max(maxY - minY, 3.0);
    const double pad = 42.0;

    final double scale =
    math.min((size.width - pad * 2) / wSpan, (size.height - pad * 2) / hSpan);
    final double midX = (minX + maxX) / 2;
    final double midY = (minY + maxY) / 2;

    Offset toCanvas(double wx, double wy) => Offset(
      size.width / 2 + (wx - midX) * scale,
      size.height / 2 - (wy - midY) * scale,
    );

    // 3. Draw Soft Translucent Polygon Fills
    for (final fill in data.fills) {
      if (fill.stepIndex > visibleUpToStep || fill.vertices.length < 3) continue;
      final Path path = Path();
      final Offset first = toCanvas(fill.vertices[0].x, fill.vertices[0].y);
      path.moveTo(first.dx, first.dy);
      for (int i = 1; i < fill.vertices.length; i++) {
        final Offset p = toCanvas(fill.vertices[i].x, fill.vertices[i].y);
        path.lineTo(p.dx, p.dy);
      }
      path.close();
      final Color col = _colorForRole(fill.role, false);
      canvas.drawPath(
        path,
        Paint()
          ..color = col.withAlpha(22)
          ..style = PaintingStyle.fill,
      );
    }

    // 4. Draw Angle Arcs & Sectors
    for (final arc in data.arcs) {
      if (arc.stepIndex > visibleUpToStep) continue;
      final bool isActive = highlightStep != -1 &&
          (arc.stepIndex == highlightStep ||
              arc.activeOnSteps.contains(highlightStep));
      final Offset c = toCanvas(arc.cx, arc.cy);
      final double rPx = arc.radius * scale;
      final Rect oval = Rect.fromCircle(center: c, radius: rPx);
      final Color col = _colorForRole(arc.role, isActive);

      if (arc.fillSector) {
        canvas.drawArc(
          oval,
          -arc.startAngleRad,
          -arc.sweepAngleRad,
          true,
          Paint()
            ..color = col.withAlpha(isActive ? 60 : 32)
            ..style = PaintingStyle.fill,
        );
      }

      final Paint strokeP = Paint()
        ..color = col
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = isActive ? 2.7 : 1.9;

      canvas.drawArc(oval, -arc.startAngleRad, -arc.sweepAngleRad, false, strokeP);

      if (arc.label.isNotEmpty) {
        final double midA = arc.startAngleRad + arc.sweepAngleRad / 2.0;
        final Offset lblPos = toCanvas(
          arc.cx + (arc.radius + arc.labelRadiusOffset) * math.cos(midA),
          arc.cy + (arc.radius + arc.labelRadiusOffset) * math.sin(midA),
        );
        _drawText(
          canvas,
          arc.label,
          Offset(
            lblPos.dx.clamp(46.0, size.width - 46.0),
            lblPos.dy.clamp(16.0, size.height - 16.0),
          ),
          fontSize: 10.3,
          color: isActive ? Colors.deepOrange.shade900 : col,
          pillBg: true,
          bgCol: isActive
              ? Colors.amber.shade100
              : const Color.fromRGBO(255, 255, 255, 0.92),
        );
      }
    }

    // 5. Draw Polygon Edges, Diagonals, Spokes & Extended Rays
    for (final ln in data.lines) {
      if (ln.stepIndex > visibleUpToStep) continue;
      final bool isActive = highlightStep != -1 &&
          (ln.stepIndex == highlightStep ||
              ln.activeOnSteps.contains(highlightStep));
      final Offset p1 = toCanvas(ln.x1, ln.y1);
      final Offset p2 = toCanvas(ln.x2, ln.y2);
      final Color col = _colorForRole(ln.role, isActive);

      final Paint sp = Paint()
        ..color = col
        ..strokeWidth = ln.role == PolyLayerRole.guideline
            ? 1.5
            : (isActive ? 3.0 : 2.4)
        ..strokeCap = StrokeCap.round;

      if (ln.isDashed) {
        _drawDashed(canvas, p1, p2, sp);
      } else {
        canvas.drawLine(p1, p2, sp);
      }

      final double segAng = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);
      final Offset mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);

      if (ln.arrowEnd) {
        const double hl = 8.0;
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

      if (ln.equalTickMarks > 0) {
        final double ux = math.cos(segAng);
        final double uy = math.sin(segAng);
        final double nx = -uy;
        final double ny = ux;
        const double tickHalf = 5.0;
        for (int t = 0; t < ln.equalTickMarks; t++) {
          final double shift = (t - (ln.equalTickMarks - 1) / 2.0) * 5.0;
          final Offset center =
          Offset(mid.dx + ux * shift, mid.dy + uy * shift);
          canvas.drawLine(
            Offset(center.dx - nx * tickHalf, center.dy - ny * tickHalf),
            Offset(center.dx + nx * tickHalf, center.dy + ny * tickHalf),
            sp,
          );
        }
      }

      if (ln.midLabel.isNotEmpty) {
        _drawText(canvas, ln.midLabel, Offset(mid.dx, mid.dy - 12),
            fontSize: 10.2, color: col, pillBg: true);
      }
    }

    // 6. Draw Points & Vertex Labels
    for (final pt in data.points) {
      if (pt.stepIndex > visibleUpToStep) continue;
      final Offset c = toCanvas(pt.x, pt.y);
      canvas.drawCircle(
        c,
        pt.isHighlight ? 4.8 : 3.2,
        Paint()
          ..color = pt.isHighlight
              ? Colors.green.shade700
              : Colors.deepPurple.shade900,
      );
      _drawText(
        canvas,
        pt.label,
        Offset(
          (c.dx + pt.labelDx).clamp(16.0, size.width - 16.0),
          (c.dy + pt.labelDy).clamp(16.0, size.height - 16.0),
        ),
        fontSize: 12.0,
        color: pt.isHighlight ? Colors.green.shade900 : Colors.red.shade900,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PolygonTheoremPainter oldDelegate) => true;
}