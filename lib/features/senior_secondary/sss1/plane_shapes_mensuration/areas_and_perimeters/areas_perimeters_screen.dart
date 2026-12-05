import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'areas_perimeters_logic.dart';
import 'areas_perimeters_models.dart';

class AreasPerimetersScreen extends StatefulWidget {
  const AreasPerimetersScreen({super.key});

  @override
  State<AreasPerimetersScreen> createState() => _AreasPerimetersScreenState();
}

class _AreasPerimetersScreenState extends State<AreasPerimetersScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _toolMode = 0; // 0..4
  int _shapeIndex = 0; // 0..6
  int _variant = 0; // Shape/mode sub-variant
  int _piMode = 0; // 0 = 22/7, 1 = 3.142, 2 = Exact π
  String _unit = 'cm';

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

  AreaPerimResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;
  double _parallelSlideShift = 2.5;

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
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _p4Ctrl.clear();
    _p5Ctrl.clear();
  }

  void _applyPreset(AreaPerimPreset p) {
    setState(() {
      _toolMode = p.toolMode;
      _shapeIndex = p.shapeIndex;
      _variant = p.variant;
      _piMode = p.piMode;
      _unit = p.unit;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
      _p4Ctrl.text = p.p4;
      _p5Ctrl.text = p.p5;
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
            'Please enter a plane-shape area/perimeter question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Plane Shapes: Mensuration — Areas and Perimeters.
      Choose toolMode:
      - toolMode 0 (Standard Plane Shapes Studio):
        * shapeIndex: 0=Circle, 1=Square, 2=Rectangle, 3=Parallelogram, 4=Rhombus, 5=Triangle, 6=Trapezium
        * For Circle: variant 0=Radius r (p1=r), variant 1=Diameter d (p1=d).
        * For Square: variant 0=Side S (p1=S), variant 1=Diagonal d (p1=d).
        * For Rectangle: p1=length x, p2=width y.
        * For Parallelogram: variant 0=Base & Height (p1=base, p2=height, p3=optional slant), variant 1=Two sides & angle (p1=base x, p2=slant y, p3=angle°).
        * For Rhombus: variant 0=Two Diagonals (p1=d1, p2=d2), variant 1=Side & angle (p1=side x, p2=angle°).
        * For Triangle: variant 0=Base & Height (p1=base, p2=height, p3=side1, p4=side2), variant 1=SAS (p1=a, p2=c, p3=angle°), variant 2=SSS (p1=a, p2=b, p3=c).
        * For Trapezium: variant 0=General (p1=top x, p2=bottom y, p3=height h, p4=slant p, p5=slant q), variant 1=Right-angled (p1=x, p2=y, p3=h), variant 2=Isosceles (p1=x, p2=y, p3=h).
      - toolMode 1 (Reverse & Word Problems):
        * variant 0=Circle from Area (p1=area), variant 1=Circle from Circumference (p1=circ), variant 2=Rectangle l=k*w+d with Perimeter P (p1=P, p2=k, p3=d).
      - toolMode 2 (Compound Shapes):
        * variant 0=L-Shape (p1=outerW, p2=outerH, p3=notchW, p4=notchH), variant 1=Rect+Semicircle(s) (p1=diameter d, p2=rectHeight, p3="1" or "2"), variant 2=Trapezium+Rect (p1=baseW, p2=rectH, p3=topW, p4=trapH), variant 3=Annulus (p1=outerR, p2=innerR).
      - toolMode 3 (Same-Base Parallels Theorem): variant 0=Triangles (p1=base, p2=height), variant 1=Parallelograms (p1=base, p2=height).
      - piMode: 0 for 22/7, 1 for 3.142, 2 for exact pi. unit: "cm", "m", or "mm".

      Return ONLY valid JSON:
      {"toolMode": 0, "shapeIndex": 3, "variant": 1, "piMode": 0, "unit": "cm", "p1": "15.5", "p2": "10", "p3": "35", "p4": "", "p5": ""}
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
        _toolMode = ((jsonMap['toolMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _shapeIndex =
            ((jsonMap['shapeIndex'] as num?)?.toInt() ?? 0).clamp(0, 6);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _piMode = ((jsonMap['piMode'] as num?)?.toInt() ?? 0).clamp(0, 2);
        final String u = (jsonMap['unit'] ?? 'cm').toString();
        _unit = AreasPerimetersLogic.units.contains(u) ? u : 'cm';
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _p4Ctrl.text = (jsonMap['p4'] ?? '').toString();
        _p5Ctrl.text = (jsonMap['p5'] ?? '').toString();
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Shape Builder.',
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
    final res = AreasPerimetersLogic.solve(
      toolMode: _toolMode,
      shapeIndex: _shapeIndex,
      variant: _variant,
      piMode: _piMode,
      unit: _unit,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      p4Raw: _p4Ctrl.text,
      p5Raw: _p5Ctrl.text,
    );
    setState(() {
      _result = res;
      _showAllSteps = true;
      _playbackStep = res.valid ? res.canvasData.totalSteps : 1;
      if (res.valid && res.canvasData.isParallelTheoremLab) {
        _parallelSlideShift = res.canvasData.defaultSlideShift;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_result != null && _result!.valid) {
        _canvasTransformController.value = Matrix4.identity();
      }
    });
  }

  String _buildLivePreviewLaTeX() {
    String s(TextEditingController c, {String fb = '\\square'}) =>
        c.text.trim().isEmpty ? fb : MathInputSanitizer.termToLaTeX(c.text);

    if (_toolMode == 0) {
      switch (_shapeIndex) {
        case 0:
          return _variant == 0
              ? '\\text{Circle: } r = ${s(_p1Ctrl)}\\text{ $_unit} \\implies C = 2\\pi r, \\; A = \\pi r^2'
              : '\\text{Circle: } d = ${s(_p1Ctrl)}\\text{ $_unit} \\implies r = \\frac{d}{2}, \\; A = \\pi r^2';
        case 1:
          return _variant == 0
              ? '\\text{Square: } S = ${s(_p1Ctrl)}\\text{ $_unit} \\implies P = 4S, \\; A = S^2'
              : '\\text{Square: } d = ${s(_p1Ctrl)}\\text{ $_unit} \\implies S = \\frac{d}{\\sqrt{2}}';
        case 2:
          return '\\text{Rectangle: } x = ${s(_p1Ctrl)}, \\; y = ${s(_p2Ctrl)} \\implies P = 2(x+y), \\; A = xy';
        case 3:
          return _variant == 0
              ? '\\text{Parallelogram: } x = ${s(_p1Ctrl)}, \\; h = ${s(_p2Ctrl)} \\implies A = xh'
              : '\\text{Parallelogram: } x = ${s(_p1Ctrl)}, \\; y = ${s(_p2Ctrl)}, \\; \\alpha = ${s(_p3Ctrl)}^\\circ';
        case 4:
          return _variant == 0
              ? '\\text{Rhombus: } d_1 = ${s(_p1Ctrl)}, \\; d_2 = ${s(_p2Ctrl)} \\implies A = \\frac{1}{2}d_1 d_2'
              : '\\text{Rhombus: } x = ${s(_p1Ctrl)}, \\; \\alpha = ${s(_p2Ctrl)}^\\circ';
        case 5:
          if (_variant == 0) {
            return '\\text{Triangle: } b = ${s(_p1Ctrl)}, \\; h = ${s(_p2Ctrl)} \\implies A = \\frac{1}{2}bh';
          }
          if (_variant == 1) {
            return '\\text{Triangle (SAS): } a = ${s(_p1Ctrl)}, \\; c = ${s(_p2Ctrl)}, \\; \\beta = ${s(_p3Ctrl)}^\\circ';
          }
          return '\\text{Triangle (SSS): } a = ${s(_p1Ctrl)}, \\; b = ${s(_p2Ctrl)}, \\; c = ${s(_p3Ctrl)}';
        default:
          return '\\text{Trapezium: } x = ${s(_p1Ctrl)}, \\; y = ${s(_p2Ctrl)}, \\; h = ${s(_p3Ctrl)} \\implies A = \\frac{1}{2}(x+y)h';
      }
    }
    if (_toolMode == 1) {
      if (_variant == 0) return '\\text{Given Area } A = ${s(_p1Ctrl)}\\text{ $_unit}^2 \\implies r = \\sqrt{A/\\pi}';
      if (_variant == 1) return '\\text{Given Circumference } C = ${s(_p1Ctrl)}\\text{ $_unit} \\implies r = C/(2\\pi)';
      return '\\text{Rectangle: } P = ${s(_p1Ctrl)}\\text{ $_unit}, \\; l = ${s(_p2Ctrl, fb: "2")}w + ${s(_p3Ctrl, fb: "0")}';
    }
    if (_toolMode == 2) {
      if (_variant == 0) return '\\text{L-Shape: } (${s(_p1Ctrl)} \\times ${s(_p2Ctrl)}) - (${s(_p3Ctrl)} \\times ${s(_p4Ctrl)})';
      if (_variant == 1) return '\\text{Arch / Semicircle: } d = ${s(_p1Ctrl)}, \\; h = ${s(_p2Ctrl, fb: "0")}';
      if (_variant == 2) return '\\text{Trapezium + Rectangle Composite}';
      return '\\text{Concentric Ring: } R = ${s(_p1Ctrl)}, \\; r = ${s(_p2Ctrl)} \\implies A = \\pi(R^2 - r^2)';
    }
    if (_toolMode == 3) {
      return _variant == 0
          ? '\\text{Same-Base Triangles Between Parallels: } \\triangle PXY = \\triangle QXY'
          : '\\text{Same-Base Parallelograms Between Parallels: } ABEF = ABCD';
    }
    return '\\textbf{7-Shape Formula Matrix: } \\text{Tap Any Row to Launch Live Solver}';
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
    const presets = AreasPerimetersLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Mensuration Examples (1-Tap):",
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
                    p.toolMode == 4
                        ? Icons.table_chart_rounded
                        : (p.toolMode == 3
                        ? Icons.compare_arrows_rounded
                        : Icons.straighten_rounded),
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
      (id: 0, title: '7 Plane Shapes', sub: 'Area & Perim\nOf Every Shape'),
      (id: 1, title: 'Reverse & Word', sub: 'Find r, l, w\nFrom A or P'),
      (id: 2, title: 'Compound Cut', sub: 'L-Shape, Arch,\nRing & Composite'),
      (id: 3, title: 'Parallel Thm', sub: 'Same Base &\nParallel Lines'),
      (id: 4, title: '7-Shape Table', sub: 'Tap Any Row\nTo Load Shape'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Plane Mensuration Tool:"),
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
                            fontSize: 13.0,
                            fontWeight: FontWeight.bold,
                            color: sel ? Colors.amberAccent : Colors.deepPurple,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          m.sub,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.8,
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

  Widget _buildUnitAndPiRow({bool showPi = false}) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          'Unit:',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12.5,
            color: Colors.deepPurple,
          ),
        ),
        for (final u in AreasPerimetersLogic.units)
          ChoiceChip(
            visualDensity: VisualDensity.compact,
            label: Text(
              u,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: _unit == u ? Colors.white : Colors.deepPurple,
              ),
            ),
            selected: _unit == u,
            selectedColor: Colors.deepPurple,
            backgroundColor: Colors.white,
            showCheckmark: false,
            onSelected: (_) => setState(() => _unit = u),
          ),
        if (showPi) ...[
          const SizedBox(width: 6),
          const Text(
            'π:',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
              color: Colors.deepPurple,
            ),
          ),
          for (final p in const [
            (id: 0, l: '22/7'),
            (id: 1, l: '3.142'),
            (id: 2, l: 'Exact π'),
          ])
            ChoiceChip(
              visualDensity: VisualDensity.compact,
              label: Text(
                p.l,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: _piMode == p.id ? Colors.white : Colors.teal.shade900,
                ),
              ),
              selected: _piMode == p.id,
              selectedColor: Colors.teal.shade700,
              backgroundColor: Colors.white,
              showCheckmark: false,
              onSelected: (_) => setState(() => _piMode = p.id),
            ),
        ],
      ],
    );
  }

  Widget _buildVisualInputs() {
    Widget slot(TextEditingController ctrl, String label, String hint) =>
        MathSlotBox(
          controller: ctrl,
          label: label,
          hint: hint,
          keyboardType:
          const TextInputType.numberWithOptions(signed: false, decimal: true),
          onChanged: () => setState(() {}),
        );

    final bool needsPi = (_toolMode == 0 && _shapeIndex == 0) ||
        (_toolMode == 1 && (_variant == 0 || _variant == 1)) ||
        (_toolMode == 2 && (_variant == 1 || _variant == 3));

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
            label: 'Live Plane Mensuration Formula Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Always check units (cm, m, mm) and ensure height h is perpendicular (90°) to the base.',
          ),
          const SizedBox(height: 10),
          if (_toolMode != 4) ...[
            _buildUnitAndPiRow(showPi: needsPi),
            const SizedBox(height: 12),
          ],

          if (_toolMode == 0) ...[
            _buildSectionTitle("2. Choose Plane Shape:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: List.generate(7, (i) {
                final sel = _shapeIndex == i;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    AreasPerimetersLogic.shapeNames[i],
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
                      _shapeIndex = i;
                      _variant = 0;
                      _clearFields();
                    });
                  },
                );
              }),
            ),
            const SizedBox(height: 12),

            // Shape-specific sub-variants & input slots
            if (_shapeIndex == 0) ...[
              Wrap(
                spacing: 8,
                children: const [
                  (id: 0, l: 'Radius r Given'),
                  (id: 1, l: 'Diameter d Given'),
                ].map((o) {
                  final sel = _variant == o.id;
                  return ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      o.l,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: sel,
                    selectedColor: Colors.deepPurple,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _variant = o.id;
                      _p1Ctrl.clear();
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              slot(
                _p1Ctrl,
                _variant == 0 ? 'Radius r ($_unit)' : 'Diameter d ($_unit)',
                _variant == 0 ? 'e.g. 10.5 or 7' : 'e.g. 14',
              ),
            ] else if (_shapeIndex == 1) ...[
              Wrap(
                spacing: 8,
                children: const [
                  (id: 0, l: 'Side S Given'),
                  (id: 1, l: 'Diagonal d Given'),
                ].map((o) {
                  final sel = _variant == o.id;
                  return ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      o.l,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: sel,
                    selectedColor: Colors.deepPurple,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _variant = o.id;
                      _p1Ctrl.clear();
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              slot(
                _p1Ctrl,
                _variant == 0 ? 'Side Length S ($_unit)' : 'Diagonal d ($_unit)',
                'e.g. 26.4',
              ),
            ] else if (_shapeIndex == 2) ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Length x ($_unit)', 'e.g. 12')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Width y ($_unit)', 'e.g. 8')),
                ],
              ),
            ] else if (_shapeIndex == 3) ...[
              Wrap(
                spacing: 8,
                children: const [
                  (id: 0, l: 'Base x & Height h'),
                  (id: 1, l: 'Adjacent Sides x, y & Angle α'),
                ].map((o) {
                  final sel = _variant == o.id;
                  return ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      o.l,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: sel,
                    selectedColor: Colors.deepPurple,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _variant = o.id;
                      _clearFields();
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              if (_variant == 0)
                Row(
                  children: [
                    Expanded(child: slot(_p1Ctrl, 'Base x ($_unit)', 'e.g. 15')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p2Ctrl, 'Height h ($_unit)', 'e.g. 8')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p3Ctrl, 'Slant y (opt)', 'e.g. 10')),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(child: slot(_p1Ctrl, 'Base x ($_unit)', 'e.g. 15.5')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p2Ctrl, 'Slant y ($_unit)', 'e.g. 10')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p3Ctrl, 'Angle α (°)', 'e.g. 35')),
                  ],
                ),
            ] else if (_shapeIndex == 4) ...[
              Wrap(
                spacing: 8,
                children: const [
                  (id: 0, l: 'Two Diagonals d₁ & d₂'),
                  (id: 1, l: 'Side x & Acute Angle α'),
                ].map((o) {
                  final sel = _variant == o.id;
                  return ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      o.l,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: sel,
                    selectedColor: Colors.deepPurple,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _variant = o.id;
                      _clearFields();
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              if (_variant == 0)
                Row(
                  children: [
                    Expanded(child: slot(_p1Ctrl, 'Diagonal d₁ ($_unit)', 'e.g. 8')),
                    const SizedBox(width: 8),
                    Expanded(child: slot(_p2Ctrl, 'Diagonal d₂ ($_unit)', 'e.g. 6')),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(child: slot(_p1Ctrl, 'Side x ($_unit)', 'e.g. 5')),
                    const SizedBox(width: 8),
                    Expanded(child: slot(_p2Ctrl, 'Angle α (°)', 'e.g. 60')),
                  ],
                ),
            ] else if (_shapeIndex == 5) ...[
              Wrap(
                spacing: 6,
                children: const [
                  (id: 0, l: 'Base b & Height h'),
                  (id: 1, l: 'SAS (a, c & Angle β)'),
                  (id: 2, l: 'SSS (All 3 Sides)'),
                ].map((o) {
                  final sel = _variant == o.id;
                  return ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      o.l,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: sel,
                    selectedColor: Colors.deepPurple,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _variant = o.id;
                      _clearFields();
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              if (_variant == 0) ...[
                Row(
                  children: [
                    Expanded(child: slot(_p1Ctrl, 'Base b ($_unit)', 'e.g. 12')),
                    const SizedBox(width: 8),
                    Expanded(child: slot(_p2Ctrl, 'Height h ($_unit)', 'e.g. 8')),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: slot(_p3Ctrl, 'Side 2 (opt)', 'for P')),
                    const SizedBox(width: 8),
                    Expanded(child: slot(_p4Ctrl, 'Side 3 (opt)', 'for P')),
                  ],
                ),
              ] else if (_variant == 1)
                Row(
                  children: [
                    Expanded(child: slot(_p1Ctrl, 'Side a ($_unit)', 'e.g. 14')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p2Ctrl, 'Side c ($_unit)', 'e.g. 16')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p3Ctrl, 'Angle β (°)', 'e.g. 30')),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(child: slot(_p1Ctrl, 'Side a ($_unit)', 'e.g. 6')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p2Ctrl, 'Side b ($_unit)', 'e.g. 8')),
                    const SizedBox(width: 6),
                    Expanded(child: slot(_p3Ctrl, 'Side c ($_unit)', 'e.g. 10')),
                  ],
                ),
            ] else ...[
              Wrap(
                spacing: 6,
                children: const [
                  (id: 0, l: 'General (p, q Given)'),
                  (id: 1, l: 'Right-Angled'),
                  (id: 2, l: 'Isosceles (p = q)'),
                ].map((o) {
                  final sel = _variant == o.id;
                  return ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      o.l,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: sel,
                    selectedColor: Colors.deepPurple,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _variant = o.id;
                      _p4Ctrl.clear();
                      _p5Ctrl.clear();
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Top x ($_unit)', 'e.g. 5')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'Bottom y ($_unit)', 'e.g. 9')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Height h ($_unit)', 'e.g. 3')),
                ],
              ),
              if (_variant == 0) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: slot(_p4Ctrl, 'Left Slant p ($_unit)', 'e.g. 4')),
                    const SizedBox(width: 8),
                    Expanded(child: slot(_p5Ctrl, 'Right Slant q ($_unit)', 'e.g. 5')),
                  ],
                ),
              ],
            ],
          ] else if (_toolMode == 1) ...[
            _buildSectionTitle("2. Choose Reverse / Word-Problem Type:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Circle from Area A'),
                (id: 1, l: 'Circle from Circumference C'),
                (id: 2, l: 'Rectangle: l = k·w + d & P'),
              ].map((o) {
                final sel = _variant == o.id;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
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
                  onSelected: (_) => setState(() {
                    _variant = o.id;
                    _clearFields();
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            if (_variant == 0)
              slot(_p1Ctrl, 'Circle Area A ($_unit²)', 'e.g. 205')
            else if (_variant == 1)
              slot(_p1Ctrl, 'Circumference C ($_unit)', 'e.g. 90')
            else
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Perimeter P ($_unit)', 'e.g. 72')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'Multiplier k', 'e.g. 2')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Extra d (opt)', '0')),
                ],
              ),
          ] else if (_toolMode == 2) ...[
            _buildSectionTitle("2. Choose Compound / Cut-Out Shape:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'L-Shape Cut-Out'),
                (id: 1, l: 'Semicircle / Arch Window'),
                (id: 2, l: 'Trapezium + Rectangle'),
                (id: 3, l: 'Concentric Ring (Annulus)'),
              ].map((o) {
                final sel = _variant == o.id;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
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
                  onSelected: (_) => setState(() {
                    _variant = o.id;
                    _clearFields();
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            if (_variant == 0) ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Outer Width W', 'e.g. 5')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Outer Height H', 'e.g. 3')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: slot(_p3Ctrl, 'Notch Width', 'e.g. 3')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p4Ctrl, 'Notch Height', 'e.g. 1')),
                ],
              ),
            ] else if (_variant == 1) ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Diameter d ($_unit)', 'e.g. 10')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p2Ctrl, 'Rect Height (0=pure)', '0')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_p3Ctrl, 'Ends (1 or 2)', '1')),
                ],
              ),
            ] else if (_variant == 2) ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Base Width W', 'e.g. 7')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Rect Height h₁', 'e.g. 4')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: slot(_p3Ctrl, 'Top Width a', 'e.g. 1')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p4Ctrl, 'Trap Height h₂', 'e.g. 4')),
                ],
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(child: slot(_p1Ctrl, 'Outer Radius R ($_unit)', 'e.g. 5')),
                  const SizedBox(width: 8),
                  Expanded(child: slot(_p2Ctrl, 'Inner Radius r ($_unit)', 'e.g. 2')),
                ],
              ),
            ],
          ] else if (_toolMode == 3) ...[
            _buildSectionTitle("2. Choose Same-Base Between-Parallels Figure:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Triangles (△PXY = △QXY)'),
                (id: 1, l: 'Parallelograms (ABEF = ABCD)'),
              ].map((o) {
                final sel = _variant == o.id;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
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
                  onSelected: (_) => setState(() => _variant = o.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'Common Base ($_unit)', 'e.g. 8')),
                const SizedBox(width: 8),
                Expanded(child: slot(_p2Ctrl, 'Perp. Height h ($_unit)', 'e.g. 5')),
              ],
            ),
          ] else ...[
            const Text(
              'Tap "Open 7-Shape Reference Matrix" below to inspect all 7 formulas and tap any shape to launch its live solver.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.deepPurple,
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
                    "Snap a photo or type any plane-shape area, perimeter, compound cut-out, or parallel-line problem!",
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
              labelText: "Plane Shapes Area / Perimeter Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. The length of a rectangular garden is twice its width. If the perimeter is 72 m, calculate the width and area.",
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
                "Extract & Launch Mensuration Solver",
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
            icon: const Icon(Icons.straighten_rounded, color: Colors.white),
            label: Text(
              _toolMode == 4
                  ? "Open 7-Shape Reference Matrix"
                  : "Solve Area & Perimeter Step-by-Step",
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

  /// Overflow-Safe 7-Shape Formula Reference Matrix (Mode 4).
  Widget _buildFormulaMatrixCard(AreaPerimResult res) {
    Widget cell(
        String latex, {
          bool isHeader = false,
          Color color = Colors.black87,
        }) {
      return Container(
        height: 48,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.center,
          child: Math.tex(
            latex,
            textStyle: TextStyle(
              fontSize: 13.0,
              fontWeight: isHeader ? FontWeight.bold : FontWeight.w600,
              color: color,
            ),
          ),
        ),
      );
    }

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
              Icon(Icons.table_chart_rounded,
                  color: Colors.indigo.shade800, size: 21),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '7 Plane Shapes Formula Matrix (Tap Any Shape Row to Launch!)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Colors.indigo.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Table(
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                border: TableBorder.all(
                  color: Colors.indigo.shade100,
                  width: 1.0,
                ),
                columnWidths: const {
                  0: FixedColumnWidth(116),
                  1: FixedColumnWidth(150),
                  2: FixedColumnWidth(175),
                  3: FixedColumnWidth(195),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: Colors.indigo.shade100),
                    children: [
                      cell('\\textbf{Plane Shape}',
                          isHeader: true, color: Colors.indigo.shade900),
                      cell('\\textbf{Perimeter}',
                          isHeader: true, color: Colors.indigo.shade900),
                      cell('\\textbf{Area}',
                          isHeader: true, color: Colors.indigo.shade900),
                      cell('\\textbf{Key Geometric Rule}',
                          isHeader: true, color: Colors.indigo.shade900),
                    ],
                  ),
                  for (final row in res.formulaRows)
                    TableRow(
                      decoration: const BoxDecoration(color: Colors.white),
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              _toolMode = 0;
                              _shapeIndex = row.shapeIndex;
                              _variant = 0;
                              _clearFields();
                            });
                          },
                          child: Container(
                            height: 48,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              row.shapeName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Colors.deepPurple,
                              ),
                            ),
                          ),
                        ),
                        cell(row.perimeterLaTeX, color: Colors.black87),
                        cell(row.areaLaTeX, color: Colors.green.shade900),
                        Container(
                          height: 48,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            row.keyNote,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParallelSlideBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.teal.shade300, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.swap_horiz_rounded,
                  color: Colors.teal.shade800, size: 19),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Slide Top Vertex Along Parallel Line (Shift = ${_parallelSlideShift.toStringAsFixed(1)}) — Area Remains 100% Locked!',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.2,
                    color: Colors.teal.shade900,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: _parallelSlideShift,
            min: -3.5,
            max: 4.5,
            activeColor: Colors.teal.shade700,
            inactiveColor: Colors.teal.shade100,
            onChanged: (v) => setState(() => _parallelSlideShift = v),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControlBar(AreaPerimResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final AreaPerimStep activeInfo =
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
                        ? '**Complete Mensuration Diagram Shown!** Tap **Step 1** or any step card below to spotlight each measurement.'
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
      AreaPerimCanvasData cd,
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
                  painter: _PlaneShapesMensurationPainter(
                    data: cd,
                    visibleUpToStep: visibleUpTo,
                    highlightStep: highlightStep,
                    parallelSlideShift: _parallelSlideShift,
                    isParaVariant: _variant == 1,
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

    final AreaPerimCanvasData cd = _result!.canvasData;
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
        if (_result!.formulaRows.isNotEmpty) ...[
          _buildFormulaMatrixCard(_result!),
          const SizedBox(height: 22),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive True-Scale Plane Shape Board:",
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
        if (cd.isParallelTheoremLab) ...[
          _buildParallelSlideBar(),
          const SizedBox(height: 10),
        ] else ...[
          _buildPlaybackControlBar(_result!),
          const SizedBox(height: 10),
        ],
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
          "2. Verified Area, Perimeter & Dimension Answers:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight on Diagram!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((AreaPerimStep st) {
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
          'Areas & Perimeters of Plane Shapes',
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

/// True-Scale 1:1 Uniform Aspect-Ratio Plane-Shape CustomPainter.
class _PlaneShapesMensurationPainter extends CustomPainter {
  final AreaPerimCanvasData data;
  final int visibleUpToStep;
  final int highlightStep;
  final double parallelSlideShift;
  final bool isParaVariant;

  const _PlaneShapesMensurationPainter({
    required this.data,
    required this.visibleUpToStep,
    required this.highlightStep,
    required this.parallelSlideShift,
    required this.isParaVariant,
  });

  Color _colorForRole(MensurationRole role, bool isActive) {
    if (isActive) return Colors.deepOrange;
    switch (role) {
      case MensurationRole.perimeterEdge:
        return Colors.deepPurple.shade800;
      case MensurationRole.heightDrop:
        return Colors.teal.shade700;
      case MensurationRole.diagonalLine:
        return Colors.indigo.shade700;
      case MensurationRole.parallelGuide:
        return Colors.blueGrey.shade600;
      case MensurationRole.highlightShape:
        return Colors.deepOrange.shade700;
      case MensurationRole.arcCurve:
        return Colors.red.shade700;
      case MensurationRole.angleArc:
        return Colors.green.shade700;
    }
  }

  void _drawDashed(Canvas canvas, Offset a, Offset b, Paint p) {
    final double d = (b - a).distance;
    if (d <= 0) return;
    final Offset dir = (b - a) / d;
    for (double t = 0; t < d; t += 8) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + 4.5, d), p);
    }
  }

  void _drawParallelArrows(Canvas canvas, Offset a, Offset b, Paint p) {
    final Offset mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final double ang = math.atan2(b.dy - a.dy, b.dx - a.dx);
    for (final double off in [-4.0, 4.0]) {
      final Offset tip =
      Offset(mid.dx + off * math.cos(ang), mid.dy + off * math.sin(ang));
      canvas.drawLine(
        tip,
        Offset(tip.dx - 7 * math.cos(ang - 0.45),
            tip.dy - 7 * math.sin(ang - 0.45)),
        p,
      );
      canvas.drawLine(
        tip,
        Offset(tip.dx - 7 * math.cos(ang + 0.45),
            tip.dy - 7 * math.sin(ang + 0.45)),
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
        width: tp.width + 9,
        height: tp.height + 5,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(6)),
        Paint()..color = const Color.fromRGBO(255, 255, 255, 0.94),
      );
    }
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 120 || size.height < 120) return;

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

    // 2. Compute World Bounding Box across all polygons, circles, segments & points
    double minX = double.infinity, maxX = -double.infinity;
    double minY = double.infinity, maxY = -double.infinity;

    void includePt(double x, double y) {
      if (x < minX) minX = x;
      if (x > maxX) maxX = x;
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
    }

    for (final poly in data.polygons) {
      for (final v in poly.vertices) {
        includePt(v.x, v.y);
      }
    }
    for (final c in data.circles) {
      includePt(c.cx - c.radius, c.cy - c.radius);
      includePt(c.cx + c.radius, c.cy + c.radius);
    }
    for (final seg in data.segments) {
      includePt(seg.x1, seg.y1);
      includePt(seg.x2, seg.y2);
    }
    for (final pt in data.points) {
      includePt(pt.x, pt.y);
    }

    if (!minX.isFinite) return;
    final double worldW = math.max(1.0, maxX - minX);
    final double worldH = math.max(1.0, maxY - minY);
    final double midX = 0.5 * (minX + maxX);
    final double midY = 0.5 * (minY + maxY);

    // Strict 1:1 uniform scale so circles stay true circles and 90° stays 90°!
    final double scale = math.min(
      (size.width - 110) / worldW,
      (size.height - 76) / worldH,
    );
    final Offset canvasCenter = Offset(size.width / 2, size.height / 2);

    Offset toCanvas(double wx, double wy) => Offset(
      canvasCenter.dx + (wx - midX) * scale,
      canvasCenter.dy - (wy - midY) * scale,
    );

    // 3. Draw Filled Polygons
    for (final poly in data.polygons) {
      if (poly.stepIndex > visibleUpToStep || poly.vertices.length < 3) {
        continue;
      }
      final bool isActive = highlightStep != -1 &&
          (poly.stepIndex == highlightStep ||
              poly.activeOnSteps.contains(highlightStep));
      final Path path = Path();
      final Offset p0 = toCanvas(poly.vertices[0].x, poly.vertices[0].y);
      path.moveTo(p0.dx, p0.dy);
      double sumX = 0, sumY = 0;
      for (int i = 0; i < poly.vertices.length; i++) {
        final Offset pi = toCanvas(poly.vertices[i].x, poly.vertices[i].y);
        if (i > 0) path.lineTo(pi.dx, pi.dy);
        sumX += pi.dx;
        sumY += pi.dy;
      }
      path.close();

      final Color col = _colorForRole(poly.role, isActive);
      canvas.drawPath(
        path,
        Paint()
          ..color = col.withAlpha(isActive ? 54 : 26)
          ..style = PaintingStyle.fill,
      );
      if (poly.centerLabel.isNotEmpty) {
        _drawText(
          canvas,
          poly.centerLabel,
          Offset(sumX / poly.vertices.length, sumY / poly.vertices.length),
          fontSize: 11.4,
          color: Colors.deepPurple.shade900,
          pillBg: true,
        );
      }
    }

    // 4. Live Sheared Secondary Shape in Mode 3 (Same-Base Parallels Theorem!)
    if (data.isParallelTheoremLab) {
      final Path p2 = Path();
      if (isParaVariant) {
        final Offset a = toCanvas(-2.5, 0);
        final Offset b = toCanvas(2.5, 0);
        final Offset c = toCanvas(2.5 + parallelSlideShift, 4.0);
        final Offset d = toCanvas(-2.5 + parallelSlideShift, 4.0);
        p2
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..lineTo(c.dx, c.dy)
          ..lineTo(d.dx, d.dy)
          ..close();
      } else {
        final Offset a = toCanvas(-2.5, 0);
        final Offset b = toCanvas(2.5, 0);
        final Offset q = toCanvas(parallelSlideShift, 4.0);
        p2
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..lineTo(q.dx, q.dy)
          ..close();
      }
      canvas.drawPath(
        p2,
        Paint()
          ..color = Colors.deepOrange.withAlpha(38)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        p2,
        Paint()
          ..color = Colors.deepOrange.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }

    // 5. Draw Circles, Annuli & Semicircular Arcs
    for (final c in data.circles) {
      if (c.stepIndex > visibleUpToStep) continue;
      final bool isActive = highlightStep != -1 &&
          (c.stepIndex == highlightStep ||
              c.activeOnSteps.contains(highlightStep));
      final Offset center = toCanvas(c.cx, c.cy);
      final double rPx = c.radius * scale;
      final Rect oval = Rect.fromCircle(center: center, radius: rPx);
      final Color col = _colorForRole(c.role, isActive);

      if (c.fillRegion) {
        canvas.drawArc(
          oval,
          -c.startAngleRad,
          -c.sweepAngleRad,
          c.sweepAngleRad.abs() < 6.28,
          Paint()
            ..color = c.isCutOut
                ? const Color(0xFFFBFCFF)
                : col.withAlpha(isActive ? 54 : 26)
            ..style = PaintingStyle.fill,
        );
      }

      canvas.drawArc(
        oval,
        -c.startAngleRad,
        -c.sweepAngleRad,
        false,
        Paint()
          ..color = col
          ..style = PaintingStyle.stroke
          ..strokeWidth = isActive ? 3.2 : 2.5,
      );

      if (c.closeChord) {
        final Offset pStart = Offset(
          center.dx + rPx * math.cos(c.startAngleRad),
          center.dy - rPx * math.sin(c.startAngleRad),
        );
        final Offset pEnd = Offset(
          center.dx + rPx * math.cos(c.startAngleRad + c.sweepAngleRad),
          center.dy - rPx * math.sin(c.startAngleRad + c.sweepAngleRad),
        );
        canvas.drawLine(
          pStart,
          pEnd,
          Paint()
            ..color = col
            ..strokeWidth = isActive ? 3.2 : 2.5,
        );
      }
    }

    // 6. Draw Right-Angle Markers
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

    // 7. Draw Interior Angle Arcs
    for (final arc in data.angleArcs) {
      if (arc.stepIndex > visibleUpToStep) continue;
      final Offset v = toCanvas(arc.vx, arc.vy);
      final double rPx = arc.radiusWorld * scale;
      canvas.drawArc(
        Rect.fromCircle(center: v, radius: rPx),
        -arc.startAngleRad,
        -arc.sweepAngleRad,
        false,
        Paint()
          ..color = Colors.green.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      if (arc.label.isNotEmpty) {
        final double midA = arc.startAngleRad + arc.sweepAngleRad / 2.0;
        _drawText(
          canvas,
          arc.label,
          Offset(
            v.dx + (rPx + 18) * math.cos(midA),
            v.dy - (rPx + 18) * math.sin(midA),
          ),
          fontSize: 10.5,
          color: Colors.green.shade900,
          pillBg: true,
        );
      }
    }

    // 8. Draw Edges, Height Drops, Diagonals & Parallel Guides
    for (final seg in data.segments) {
      if (seg.stepIndex > visibleUpToStep) continue;
      final bool isActive = highlightStep != -1 &&
          (seg.stepIndex == highlightStep ||
              seg.activeOnSteps.contains(highlightStep));
      final Offset a = toCanvas(seg.x1, seg.y1);
      final Offset b = toCanvas(seg.x2, seg.y2);
      final Color col = _colorForRole(seg.role, isActive);

      final Paint sp = Paint()
        ..color = col
        ..strokeWidth = isActive ? 3.2 : 2.3
        ..strokeCap = StrokeCap.round;

      if (seg.isDashed) {
        _drawDashed(canvas, a, b, sp);
      } else {
        canvas.drawLine(a, b, sp);
      }

      if (seg.parallelArrows) {
        _drawParallelArrows(canvas, a, b, sp);
      }

      if (seg.label.isNotEmpty) {
        final Offset mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
        _drawText(
          canvas,
          seg.label,
          Offset(
            (mid.dx + seg.labelOffsetX).clamp(44.0, size.width - 44.0),
            (mid.dy + seg.labelOffsetY).clamp(16.0, size.height - 16.0),
          ),
          fontSize: 10.8,
          color: isActive ? Colors.deepOrange.shade900 : col,
          pillBg: true,
        );
      }
    }

    // 9. Draw Vertex Points
    for (final pt in data.points) {
      if (pt.stepIndex > visibleUpToStep) continue;
      final Offset c = toCanvas(pt.x, pt.y);
      if (pt.showDot) {
        canvas.drawCircle(
          c,
          3.8,
          Paint()..color = Colors.deepPurple.shade900,
        );
      }
      _drawText(
        canvas,
        pt.label,
        Offset(
          (c.dx + pt.labelDx).clamp(24.0, size.width - 24.0),
          (c.dy + pt.labelDy).clamp(16.0, size.height - 16.0),
        ),
        fontSize: 11.5,
        color: Colors.deepPurple.shade900,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PlaneShapesMensurationPainter oldDelegate) =>
      true;
}