import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'congruent_triangles_logic.dart';
import 'congruent_triangles_models.dart';

class CongruentTrianglesScreen extends StatefulWidget {
  const CongruentTrianglesScreen({super.key});

  @override
  State<CongruentTrianglesScreen> createState() =>
      _CongruentTrianglesScreenState();
}

class _CongruentTrianglesScreenState extends State<CongruentTrianglesScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _congMode = 0; // 0..4
  int _variant = 0;

  // Mode 3 position selectors (0 = Between ∠1 & ∠2, 1 = Opposite ∠1, 2 = Opposite ∠2)
  int _pos1 = 0;
  int _pos2 = 0;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _eq1Ctrl = TextEditingController();
  final TextEditingController _eq2Ctrl = TextEditingController();
  final TextEditingController _eq3Ctrl = TextEditingController();

  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();
  final TextEditingController _p4Ctrl = TextEditingController();
  final TextEditingController _p5Ctrl = TextEditingController();
  final TextEditingController _p6Ctrl = TextEditingController();

  TextEditingController? _activeEqController;

  CongResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _eq1Ctrl.dispose();
    _eq2Ctrl.dispose();
    _eq3Ctrl.dispose();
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
    _eq1Ctrl.clear();
    _eq2Ctrl.clear();
    _eq3Ctrl.clear();
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _p4Ctrl.clear();
    _p5Ctrl.clear();
    _p6Ctrl.clear();
    _pos1 = 0;
    _pos2 = 0;
  }

  void _applyPreset(CongPreset p) {
    setState(() {
      _congMode = p.congMode;
      _variant = p.variant;
      _eq1Ctrl.text = p.eq1;
      _eq2Ctrl.text = p.eq2;
      _eq3Ctrl.text = p.eq3;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
      _pos1 = p.pos1;
      _p4Ctrl.text = p.p4;
      _p5Ctrl.text = p.p5;
      _p6Ctrl.text = p.p6;
      _pos2 = p.pos2;
    });
    _solveManual();
  }

  void _insertQuickEquality(String token) {
    setState(() {
      if (_activeEqController != null) {
        _activeEqController!.text = token;
      } else if (_eq1Ctrl.text.trim().isEmpty) {
        _eq1Ctrl.text = token;
      } else if (_eq2Ctrl.text.trim().isEmpty) {
        _eq2Ctrl.text = token;
      } else {
        _eq3Ctrl.text = token;
      }
    });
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
            'Please enter a congruent triangles question or upload an image.',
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
      // Replace with your project's Gemini API key or --dart-define=GEMINI_API_KEY=...
      const String apiKey = String.fromEnvironment(
        'GEMINI_API_KEY',
        defaultValue: 'AQ.Ab8RN6KkjCtOzLWqngmHJauciZcFBcOm0yrBvlw5O_-NEU_A9w',
      );
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: apiKey);

      final promptText = '''
      You are a strict JSON extractor for SS1 Basic Geometric Theorems (2) — Congruent Triangles.
      Choose congMode & variant:
      - congMode 0 (Tests & Traps Studio): variant 0=SAS, 1=ASA/AAS, 2=SSS, 3=RHS, 4=SSA Ambiguous Trap, 5=AAA Similarity Trap.
      - congMode 1 (Triangle Pair Checker △ABC vs △PQR): eq1, eq2, eq3 encoded like "AB=PQ", "BC=QR", "AC=PR", "AB=RQ", "B=Q", "C=P", "A=P", or "R90:B=Q" for 90° right angles.
      - congMode 2 (Composite Shared-Side Figures): variant 0=Altitude Split RHS (△PQR≡△PTR), 1=Overlapping ASA (△PQR≡△UQV), 2=Kite Diagonal SSS (△ABC≡△ABY), 3=Parallelogram Strip AAS (△ABC≡△PQR), 4=Tri-Split SSS (△ABC≡△AFC), 5=Bowtie Diagonals SAS (△ABC≡△AST), 6=Rectangle Diagonal RHS (△ABC≡△CDA), 7=Central-Star Hexagon SAS.
      - congMode 3 (WAEC Angle-Side-Position Trap): Tri 1 (p1=ang1, p2=ang2, p3=side, pos1: 0=Between, 1=Opp Ang1, 2=Opp Ang2), Tri 2 (p4=ang1, p5=ang2, p6=side, pos2: 0=Between, 1=Opp Ang1, 2=Opp Ang2).
      - congMode 4 (Formal Congruence Rider Proofs): variant 0=Intersecting Lines ∠ACY=∠AZB (SAS), 1=Kite Perpendicular Bisector |PQ|=|PS| & ∠QRP=∠SRP (SAS).

      Return ONLY valid JSON:
      {"congMode": 1, "variant": 0, "eq1": "AB=RQ", "eq2": "B=Q", "eq3": "C=P", "p1": "", "p2": "", "p3": "", "pos1": 0, "p4": "", "p5": "", "p6": "", "pos2": 0}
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
        _congMode = ((jsonMap['congMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 7);
        _eq1Ctrl.text = (jsonMap['eq1'] ?? '').toString();
        _eq2Ctrl.text = (jsonMap['eq2'] ?? '').toString();
        _eq3Ctrl.text = (jsonMap['eq3'] ?? '').toString();
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _pos1 = ((jsonMap['pos1'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _p4Ctrl.text = (jsonMap['p4'] ?? '').toString();
        _p5Ctrl.text = (jsonMap['p5'] ?? '').toString();
        _p6Ctrl.text = (jsonMap['p6'] ?? '').toString();
        _pos2 = ((jsonMap['pos2'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please tap a Mode Card or 1-tap preset in the Visual Builder.',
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
    final res = CongruentTrianglesLogic.solve(
      congMode: _congMode,
      variant: _variant,
      eq1: _eq1Ctrl.text,
      eq2: _eq2Ctrl.text,
      eq3: _eq3Ctrl.text,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      pos1: _pos1,
      p4Raw: _p4Ctrl.text,
      p5Raw: _p5Ctrl.text,
      p6Raw: _p6Ctrl.text,
      pos2: _pos2,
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

    switch (_congMode) {
      case 0:
        const titles = [
          '\\textbf{Test 1 (SAS): } \\text{2 Sides \\& Included Angle}',
          '\\textbf{Test 2 (ASA / AAS): } \\text{2 Angles \\& Corresponding Side}',
          '\\textbf{Test 3 (SSS): } \\text{All 3 Corresponding Sides Equal}',
          '\\textbf{Test 4 (RHS): } \\text{Right Angle, Hypotenuse \\& Side}',
          '\\textbf{TRAP 1 (SSA): } \\text{Ambiguous Non-Included Angle!}',
          '\\textbf{TRAP 2 (AAA): } \\text{Similar Only — NOT Congruent!}',
        ];
        return titles[_variant.clamp(0, 5)];
      case 1:
        String fmtEq(TextEditingController c) {
          final t = c.text.trim();
          return t.isEmpty ? '\\square' : '\\text{${t.replaceAll(r'\', '')}}';
        }
        return '\\triangle ABC \\; ? \\; \\triangle PQR: \\quad ${fmtEq(_eq1Ctrl)}, \\; ${fmtEq(_eq2Ctrl)}, \\; ${fmtEq(_eq3Ctrl)}';
      case 2:
        const labels = [
          '\\text{Altitude Split: } \\triangle PQR \\equiv \\triangle PTR \\; (\\text{RHS})',
          '\\text{Overlapping: } \\triangle PQR \\equiv \\triangle UQV \\; (\\text{ASA})',
          '\\text{Kite Diagonal: } \\triangle ABC \\equiv \\triangle ABY \\; (\\text{SSS})',
          '\\text{∥gm Strip: } \\triangle ABC \\equiv \\triangle PQR \\; (\\text{AAS})',
          '\\text{Tri-Split: } \\triangle ABC \\equiv \\triangle AFC \\; (\\text{SSS})',
          '\\text{Bowtie Diags: } \\triangle ABC \\equiv \\triangle AST \\; (\\text{SAS})',
          '\\text{Rect. Diag: } \\triangle ABC \\equiv \\triangle CDA \\; (\\text{RHS})',
          '\\text{Star Hexagon: } \\triangle OAB \\equiv \\triangle ODE \\; (\\text{SAS})',
        ];
        return labels[_variant.clamp(0, 7)];
      case 3:
        return '\\triangle 1(${s(_p1Ctrl)}^\\circ, ${s(_p2Ctrl)}^\\circ, ${s(_p3Ctrl)}) \\; \\text{vs.} \\; \\triangle 2(${s(_p4Ctrl)}^\\circ, ${s(_p5Ctrl)}^\\circ, ${s(_p6Ctrl)})';
      default:
        return _variant == 0
            ? '\\textbf{Rider 1: } |AC|=|AZ|, \\; |BC|=|YZ| \\implies \\text{Prove } \\hat{ACY} = \\hat{AZB}'
            : '\\textbf{Rider 2: } \\overline{PR}\\perp\\overline{QS}, \\; |QT|=|ST| \\implies |PQ|=|PS|, \\; \\hat{QRP}=\\hat{SRP}';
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
    const presets = CongruentTrianglesLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 Congruence Tests, Traps & WAEC Riders (1-Tap):",
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: presets.map((p) {
              final bool isTrap = p.chipLabel.contains('TRAP') ||
                  p.chipLabel.contains('Trap');
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ActionChip(
                  avatar: Icon(
                    isTrap
                        ? Icons.warning_amber_rounded
                        : (p.congMode == 4
                        ? Icons.menu_book_rounded
                        : Icons.compare_arrows_rounded),
                    size: 16,
                    color: isTrap ? Colors.deepOrange : Colors.deepPurple,
                  ),
                  label: Text(
                    p.chipLabel,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: isTrap ? Colors.deepOrange.shade900 : Colors.deepPurple,
                    ),
                  ),
                  backgroundColor: isTrap
                      ? Colors.amber.shade50
                      : Colors.deepPurple.shade50,
                  side: BorderSide(
                    color: isTrap
                        ? Colors.orange.shade300
                        : Colors.deepPurple.shade200,
                  ),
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
      (id: 0, title: '4 Tests & Traps', sub: 'SAS, ASA, SSS,\nRHS + SSA/AAA'),
      (id: 1, title: 'Pair Checker', sub: '△ABC vs △PQR\n& Vertex Order'),
      (id: 2, title: 'Composites', sub: '8 Shared-Side &\nOverlap Figures'),
      (id: 3, title: 'WAEC Trap', sub: 'Angle-Side\nPosition Check'),
      (id: 4, title: 'Rider Proofs', sub: '4-Part WAEC\nFormal Riders'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Congruent Triangles Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _congMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _congMode = m.id;
                      _variant = 0;
                      _clearFields();
                    });
                  },
                  child: Container(
                    width: 122,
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
    switch (_congMode) {
      case 0:
        opts = const [
          (id: 0, label: 'SAS (Included ∠)'),
          (id: 1, label: 'ASA / AAS'),
          (id: 2, label: 'SSS (3 Sides)'),
          (id: 3, label: 'RHS (90° Hyp Side)'),
          (id: 4, label: 'TRAP: SSA Ambiguous'),
          (id: 5, label: 'TRAP: AAA Similar Only'),
        ];
        break;
      case 2:
        opts = const [
          (id: 0, label: 'Altitude Split (RHS)'),
          (id: 1, label: 'Overlapping △s (ASA)'),
          (id: 2, label: 'Kite Diagonal (SSS)'),
          (id: 3, label: '∥gm Strip (AAS)'),
          (id: 4, label: 'Tri-Split (SSS)'),
          (id: 5, label: 'Bowtie Diags (SAS)'),
          (id: 6, label: 'Rectangle Diag (RHS)'),
          (id: 7, label: 'Star Hexagon (SAS)'),
        ];
        break;
      case 4:
        opts = const [
          (id: 0, label: 'Intersecting Lines (Prove ∠ACY = ∠AZB)'),
          (id: 1, label: 'Kite Bisector (Prove |PQ|=|PS| & ∠QRP=∠SRP)'),
        ];
        break;
      default:
        return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: opts.map((o) {
        final bool sel = _variant == o.id;
        final bool isTrap = o.label.startsWith('TRAP');
        return ChoiceChip(
          visualDensity: VisualDensity.compact,
          label: Text(
            o.label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: sel
                  ? Colors.white
                  : (isTrap ? Colors.deepOrange.shade900 : Colors.deepPurple),
            ),
          ),
          selected: sel,
          selectedColor:
          isTrap ? Colors.deepOrange.shade700 : Colors.teal.shade700,
          backgroundColor: isTrap ? Colors.amber.shade50 : Colors.white,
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

  Widget _buildPositionChips(int currentPos, ValueChanged<int> onPick) {
    const List<({int id, String label})> posOpts = [
      (id: 0, label: 'Between ∠1 & ∠2'),
      (id: 1, label: 'Opposite ∠1'),
      (id: 2, label: 'Opposite ∠2'),
    ];
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: posOpts.map((o) {
        final bool sel = currentPos == o.id;
        return ChoiceChip(
          visualDensity: VisualDensity.compact,
          label: Text(
            o.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: sel ? Colors.white : Colors.deepPurple,
            ),
          ),
          selected: sel,
          selectedColor: Colors.teal.shade700,
          backgroundColor: Colors.white,
          showCheckmark: false,
          onSelected: (_) => onPick(o.id),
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
          VoidCallback? onTap,
        }) =>
        MathSlotBox(
          controller: ctrl,
          label: label,
          hint: hint,
          keyboardType: kb,
          onTap: onTap,
          onChanged: () => setState(() {}),
        );

    final bool needsNoInputs =
        _congMode == 0 || _congMode == 2 || _congMode == 4;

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
            label: 'Live Congruence Analysis Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Includes Vertex-Order Correspondence Table + SSA/AAA Trap Detection + 4-Part WAEC Proofs!',
          ),
          if (_congMode == 0 || _congMode == 2 || _congMode == 4) ...[
            const SizedBox(height: 12),
            _buildSectionTitle("2. Choose Test, Composite Figure, or Rider:"),
            const SizedBox(height: 6),
            _buildVariantSelector(),
          ],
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
                      'No manual numbers needed! Tap the purple button below to launch the interactive diagram, vertex correspondence table, and step-by-step proof.',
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
          ] else if (_congMode == 1) ...[
            _buildSectionTitle(
              "2. Enter (or 1-Tap) 3 Equalities Between △ABC and △PQR:",
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: slot(
                    _eq1Ctrl,
                    'Equality 1',
                    'e.g. AB=PQ',
                    kb: TextInputType.text,
                    onTap: () => _activeEqController = _eq1Ctrl,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: slot(
                    _eq2Ctrl,
                    'Equality 2',
                    'e.g. BC=QR',
                    kb: TextInputType.text,
                    onTap: () => _activeEqController = _eq2Ctrl,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: slot(
                    _eq3Ctrl,
                    'Equality 3',
                    'e.g. B=Q',
                    kb: TextInputType.text,
                    onTap: () => _activeEqController = _eq3Ctrl,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '1-Tap Equality Tokens (tap a box above, then tap a token):',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Colors.deepPurple.shade700,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                'AB=PQ',
                'BC=QR',
                'AC=PR',
                'AB=RQ',
                'BC=RQ',
                'A=P',
                'B=Q',
                'C=R',
                'C=P',
                'C=Q',
                'R90:B=Q',
              ].map((tok) {
                return ActionChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    tok,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  backgroundColor: Colors.white,
                  side: BorderSide(color: Colors.deepPurple.shade200),
                  onPressed: () => _insertQuickEquality(tok),
                );
              }).toList(),
            ),
          ] else ...[
            // Mode 3: WAEC Angle-Side-Position Trap Solver
            _buildSectionTitle("2. Enter Triangle 1 Angles, Side & Position:"),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'Δ1 Angle 1 (°)', 'e.g. 70')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p2Ctrl, 'Δ1 Angle 2 (°)', 'e.g. 50')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p3Ctrl, 'Δ1 Side (cm)', 'e.g. 11')),
              ],
            ),
            const SizedBox(height: 6),
            _buildPositionChips(_pos1, (v) => setState(() => _pos1 = v)),
            const Divider(height: 22),
            _buildSectionTitle("3. Enter Triangle 2 Angles, Side & Position:"),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: slot(_p4Ctrl, 'Δ2 Angle 1 (°)', 'e.g. 70')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p5Ctrl, 'Δ2 Angle 2 (°)', 'e.g. 50')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p6Ctrl, 'Δ2 Side (cm)', 'e.g. 11')),
              ],
            ),
            const SizedBox(height: 6),
            _buildPositionChips(_pos2, (v) => setState(() => _pos2 = v)),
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
                  "△ Congruence Builder",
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
                    "Snap a photo or type any SAS, ASA/AAS, SSS, RHS, Ambiguous SSA, Vertex-Order, or Congruence Rider question!",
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
              labelText: "Congruent Triangles Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. In △ABC and △PQR, |AB|=|RQ|, ∠B=∠Q, and ∠C=∠P. Are they congruent? Give the exact vertex order and remaining 3 equal elements.",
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
                "Extract & Check Congruence",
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
              _congMode == 4
                  ? Icons.menu_book_rounded
                  : Icons.compare_arrows_rounded,
              color: Colors.white,
            ),
            label: Text(
              _congMode == 4
                  ? "Launch Interactive 4-Part Rider Proof"
                  : "Test Congruence & Vertex Order",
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

  /// Prominent colour-coded Verdict Banner (Green / Amber Trap / Red Not Congruent).
  Widget _buildVerdictBanner(CongResult res) {
    final bool isOk = res.verdict == CongVerdict.congruent;
    final bool isTrap = res.verdict == CongVerdict.ambiguousTrap;
    final Color bg = isOk
        ? Colors.green.shade50
        : (isTrap ? Colors.amber.shade50 : Colors.red.shade50);
    final Color border = isOk
        ? Colors.green.shade600
        : (isTrap ? Colors.deepOrange.shade500 : Colors.red.shade600);
    final Color fg = isOk
        ? Colors.green.shade900
        : (isTrap ? Colors.deepOrange.shade900 : Colors.red.shade900);
    final IconData icon = isOk
        ? Icons.verified_rounded
        : (isTrap ? Icons.warning_amber_rounded : Icons.cancel_rounded);
    final String heading = isOk
        ? 'CONGRUENT TRIANGLES CONFIRMED ✓'
        : (isTrap
        ? 'AMBIGUOUS / SIMILARITY TRAP — NOT NECESSARILY CONGRUENT!'
        : 'NOT CONGRUENT — POSITION OR LENGTH MISMATCH ✕');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 2.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: fg, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  heading,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          if (res.ruleRecallTitle.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              res.ruleRecallTitle,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
                color: fg,
              ),
            ),
          ],
          if (res.ruleRecallBody.isNotEmpty) ...[
            const SizedBox(height: 4),
            _buildRichMathText(
              res.ruleRecallBody,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade900,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Renders the Vertex-by-Vertex Correspondence Table & Remaining Equal Elements (CPCTC).
  Widget _buildCorrespondenceCard(CongResult res) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.teal.shade300, width: 1.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.swap_horiz_rounded,
                  color: Colors.teal.shade800, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Vertex-by-Vertex Correspondence Table (Strict Naming Order)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.teal.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.teal.shade200),
            ),
            child: Column(
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade100,
                    borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(7)),
                  ),
                  child: const Row(
                    children: [
                      SizedBox(
                        width: 78,
                        child: Text(
                          'Matching',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.teal,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Why These Vertices Pair Together',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.teal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (int i = 0; i < res.correspondenceRows.length; i++) ...[
                  if (i > 0)
                    Divider(
                        height: 1, thickness: 1, color: Colors.teal.shade50),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 78,
                          child: Math.tex(
                            '${res.correspondenceRows[i].leftVertex} \\leftrightarrow ${res.correspondenceRows[i].rightVertex}',
                            textStyle: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            res.correspondenceRows[i].reasonText,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey.shade800,
                              height: 1.35,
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
          if (res.remainingEqualElementsLaTeX.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Remaining 3 Equal Elements Unlocked Automatically (CPCTC):',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12.5,
                color: Colors.teal.shade900,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: res.remainingEqualElementsLaTeX.map((elem) {
                return Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.teal.shade300),
                  ),
                  child: Math.tex(
                    elem,
                    textStyle: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal.shade900,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  /// Official WAEC 4-part Formal Proof Card synced with diagram playback.
  Widget _buildFormalProofCard(CongFormalProof proof) {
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

  Widget _buildPlaybackControlBar(CongResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final CongStep activeInfo =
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
                        ? '**Complete Congruence Diagram Shown!** Tap **Step 1**, any proof row, or any step card below to spotlight each condition.'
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
      CongResult res,
      double canvasWidth,
      double canvasHeight,
      ) {
    final CongCanvasData cd = res.canvasData;
    final int visibleUpTo = _showAllSteps ? cd.totalSteps : _playbackStep;
    final int highlightStep = _showAllSteps ? -1 : _playbackStep;
    final Color footerColor = res.verdict == CongVerdict.congruent
        ? Colors.green.shade800
        : (res.verdict == CongVerdict.ambiguousTrap
        ? Colors.deepOrange.shade800
        : Colors.red.shade800);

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
                color: footerColor,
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
                  bgColor: res.verdict == CongVerdict.congruent
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderColor: footerColor,
                  titleColor: footerColor,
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
                  color: res.verdict == CongVerdict.congruent
                      ? Colors.deepPurple
                      : footerColor,
                  width: 1.8,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CustomPaint(
                  painter: _CongruentTrianglesPainter(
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
              color: footerColor,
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

    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    const double canvasHeight = 540.0;
    final bool isOk = _result!.verdict == CongVerdict.congruent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 28),
        _buildVerdictBanner(_result!),
        const SizedBox(height: 20),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Congruence & Trap Board:",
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
              child: _buildVisualizerArea(_result!, canvasWidth, canvasHeight),
            ),
          ),
        ),
        if (_result!.correspondenceRows.isNotEmpty) ...[
          const SizedBox(height: 22),
          _buildCorrespondenceCard(_result!),
        ],
        if (_result!.formalProof != null) ...[
          const SizedBox(height: 22),
          _buildFormalProofCard(_result!.formalProof!),
        ],
        const SizedBox(height: 30),
        const Text(
          "2. Verified Verdict, Conditions & Checks:",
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
                color: isOk ? Colors.green.shade50 : Colors.amber.shade50,
                border: Border.all(
                  color: isOk ? Colors.green.shade300 : Colors.orange.shade400,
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
                        color: isOk
                            ? Colors.green.shade800
                            : Colors.deepOrange.shade900,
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
          "3. Exam-Ready Proof / Congruence Protocol:",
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
        ..._result!.steps.map((CongStep st) {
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
                            : '△ Rule: ${st.ruleUsed}',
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
          'Congruent Triangles',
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

/// Exact Euclidean Congruent Triangles CustomPainter with Step-by-Step Spotlight!
/// Renders shaded congruent regions, single/double/triple side ticks (`|`, `||`, `|||`),
/// single/double/triple angle arcs, dashed SSA swing arcs, parallel chevrons, and 90° corners.
class _CongruentTrianglesPainter extends CustomPainter {
  final CongCanvasData data;
  final int visibleUpToStep;
  final int highlightStep;

  const _CongruentTrianglesPainter({
    required this.data,
    required this.visibleUpToStep,
    required this.highlightStep,
  });

  Color _colorForRole(CongLayerRole role, bool isActive) {
    if (isActive) return Colors.deepOrange;
    switch (role) {
      case CongLayerRole.triangleOne:
        return Colors.red.shade700;
      case CongLayerRole.triangleTwo:
        return Colors.indigo.shade700;
      case CongLayerRole.auxiliaryLine:
        return Colors.deepPurple.shade600;
      case CongLayerRole.highlightMatch:
        return Colors.teal.shade700;
      case CongLayerRole.targetResult:
        return Colors.green.shade700;
      case CongLayerRole.warningTrap:
        return Colors.deepOrange.shade700;
      case CongLayerRole.guideline:
        return Colors.blueGrey.shade400;
    }
  }

  void _drawDashedLine(Canvas canvas, Offset a, Offset b, Paint p) {
    final double d = (b - a).distance;
    if (d <= 0) return;
    final Offset dir = (b - a) / d;
    for (double t = 0; t < d; t += 9) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + 5, d), p);
    }
  }

  void _drawDashedArc(
      Canvas canvas,
      Offset center,
      double radius,
      double startRad,
      double sweepRad,
      Paint p,
      ) {
    const int segments = 18;
    final double step = sweepRad / segments;
    for (int i = 0; i < segments; i += 2) {
      final double a0 = startRad + step * i;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -a0,
        -step * 1.15,
        false,
        p,
      );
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

    // 2. Fixed world bounding box across ALL elements (zero viewport jump!)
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
    final double wSpan = math.max(maxX - minX, 2.5);
    final double hSpan = math.max(maxY - minY, 2.5);
    const double pad = 42.0;

    final double scale =
    math.min((size.width - pad * 2) / wSpan, (size.height - pad * 2) / hSpan);
    final double midX = (minX + maxX) / 2;
    final double midY = (minY + maxY) / 2;

    Offset toCanvas(double wx, double wy) => Offset(
      size.width / 2 + (wx - midX) * scale,
      size.height / 2 - (wy - midY) * scale,
    );

    // 3. Draw Soft Shaded Triangle Fills
    for (final fill in data.fills) {
      if (fill.stepIndex > visibleUpToStep || fill.vertices.length < 3) continue;
      final bool isActive = highlightStep != -1 &&
          (fill.stepIndex == highlightStep ||
              fill.activeOnSteps.contains(highlightStep));
      final Path path = Path();
      final Offset first = toCanvas(fill.vertices[0].x, fill.vertices[0].y);
      path.moveTo(first.dx, first.dy);
      for (int i = 1; i < fill.vertices.length; i++) {
        final Offset p = toCanvas(fill.vertices[i].x, fill.vertices[i].y);
        path.lineTo(p.dx, p.dy);
      }
      path.close();
      final Color col = _colorForRole(fill.role, isActive);
      canvas.drawPath(
        path,
        Paint()
          ..color = col.withAlpha(isActive ? 45 : 22)
          ..style = PaintingStyle.fill,
      );
    }

    // 4. Draw Angle Sectors, Multi-Arcs & Dashed SSA Swing Arcs
    for (final arc in data.arcs) {
      if (arc.stepIndex > visibleUpToStep) continue;
      final bool isActive = highlightStep != -1 &&
          (arc.stepIndex == highlightStep ||
              arc.activeOnSteps.contains(highlightStep));
      final Offset c = toCanvas(arc.cx, arc.cy);
      final double rPx = arc.radius * scale;
      final Color col = _colorForRole(arc.role, isActive);

      if (arc.fillSector && !arc.isDashed) {
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: rPx),
          -arc.startAngleRad,
          -arc.sweepAngleRad,
          true,
          Paint()
            ..color = col.withAlpha(isActive ? 60 : 28)
            ..style = PaintingStyle.fill,
        );
      }

      final Paint strokeP = Paint()
        ..color = col
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = isActive ? 2.7 : 1.9;

      if (arc.isDashed) {
        _drawDashedArc(
          canvas,
          c,
          rPx,
          arc.startAngleRad,
          arc.sweepAngleRad,
          strokeP,
        );
      } else {
        for (int k = 0; k < arc.arcCount.clamp(1, 3); k++) {
          final double kr = math.max(7.0, rPx - k * 5.0);
          canvas.drawArc(
            Rect.fromCircle(center: c, radius: kr),
            -arc.startAngleRad,
            -arc.sweepAngleRad,
            false,
            strokeP,
          );
        }
      }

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
            lblPos.dx.clamp(44.0, size.width - 44.0),
            lblPos.dy.clamp(16.0, size.height - 16.0),
          ),
          fontSize: 10.4,
          color: isActive ? Colors.deepOrange.shade900 : col,
          pillBg: true,
          bgCol: isActive
              ? Colors.amber.shade100
              : const Color.fromRGBO(255, 255, 255, 0.92),
        );
      }
    }

    // 5. Draw Right-Angle Markers
    for (final ra in data.rightAngles) {
      if (ra.stepIndex > visibleUpToStep) continue;
      final bool isActive = highlightStep != -1 &&
          (ra.stepIndex == highlightStep ||
              ra.activeOnSteps.contains(highlightStep));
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
        ..color = isActive ? Colors.deepOrange : Colors.teal.shade800
        ..strokeWidth = isActive ? 2.2 : 1.7
        ..style = PaintingStyle.stroke;
      canvas.drawLine(p1, pc, rp);
      canvas.drawLine(pc, p2, rp);
    }

    // 6. Draw Triangle Sides, Shared Lines, Parallel Chevrons & Triple Equal Ticks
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
        ..strokeWidth = ln.role == CongLayerRole.guideline
            ? 1.5
            : (isActive ? 3.1 : 2.5)
        ..strokeCap = StrokeCap.round;

      if (ln.isDashed) {
        _drawDashedLine(canvas, p1, p2, sp);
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

      if (ln.parallelChevrons > 0) {
        const double hl = 7.5;
        final double ux = math.cos(segAng);
        final double uy = math.sin(segAng);
        for (int c = 0; c < ln.parallelChevrons; c++) {
          final double shift = (c - (ln.parallelChevrons - 1) / 2.0) * 6.5;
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

      if (ln.equalTickMarks > 0) {
        final double ux = math.cos(segAng);
        final double uy = math.sin(segAng);
        final double nx = -uy;
        final double ny = ux;
        const double tickHalf = 5.5;
        final double baseOffset = ln.parallelChevrons > 0 ? 15.0 : 0.0;
        for (int t = 0; t < ln.equalTickMarks.clamp(1, 3); t++) {
          final double shift =
              baseOffset + (t - (ln.equalTickMarks - 1) / 2.0) * 5.0;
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
        _drawText(
          canvas,
          ln.midLabel,
          Offset(
            mid.dx.clamp(42.0, size.width - 42.0),
            (mid.dy + ln.labelOffsetY).clamp(16.0, size.height - 16.0),
          ),
          fontSize: 10.4,
          color: isActive ? Colors.deepOrange.shade900 : col,
          pillBg: true,
          bgCol: isActive
              ? Colors.amber.shade100
              : const Color.fromRGBO(255, 255, 255, 0.92),
        );
      }
    }

    // 7. Draw Points & Vertex Labels
    for (final pt in data.points) {
      if (pt.stepIndex > visibleUpToStep) continue;
      final Offset c = toCanvas(pt.x, pt.y);
      canvas.drawCircle(
        c,
        pt.isHighlight ? 4.6 : 3.3,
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
  bool shouldRepaint(covariant _CongruentTrianglesPainter oldDelegate) => true;
}