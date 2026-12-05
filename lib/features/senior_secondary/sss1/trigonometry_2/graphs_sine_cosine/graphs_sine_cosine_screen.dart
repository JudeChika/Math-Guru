import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'graphs_sine_cosine_logic.dart';
import 'graphs_sine_cosine_models.dart';

class GraphsSineCosineScreen extends StatefulWidget {
  const GraphsSineCosineScreen({super.key});

  @override
  State<GraphsSineCosineScreen> createState() => _GraphsSineCosineScreenState();
}

class _GraphsSineCosineScreenState extends State<GraphsSineCosineScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _graphMode = 0; // 0..4
  int _variant = 0; // Mode 0: 0=sin, 1=cos, 2=both; Mode 1: 0=single, 1=two terms
  int _fn1 = 0; // Mode 1: 0=sin, 1=cos
  int _fn2 = 0; // Mode 1: 0=sin, 1=cos

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _a1Ctrl = TextEditingController();
  final TextEditingController _k1Ctrl = TextEditingController();
  final TextEditingController _phi1Ctrl = TextEditingController();
  final TextEditingController _b1Ctrl = TextEditingController();
  final TextEditingController _m1Ctrl = TextEditingController();
  final TextEditingController _phi2Ctrl = TextEditingController();
  final TextEditingController _c1Ctrl = TextEditingController();

  final TextEditingController _a2Ctrl = TextEditingController();
  final TextEditingController _k2Ctrl = TextEditingController();
  final TextEditingController _phi3Ctrl = TextEditingController();
  final TextEditingController _b2Ctrl = TextEditingController();
  final TextEditingController _m2Ctrl = TextEditingController();
  final TextEditingController _phi4Ctrl = TextEditingController();
  final TextEditingController _c2Ctrl = TextEditingController();

  final TextEditingController _tMinCtrl = TextEditingController();
  final TextEditingController _tMaxCtrl = TextEditingController();
  final TextEditingController _tStepCtrl = TextEditingController();
  final TextEditingController _targetYCtrl = TextEditingController();

  String _pendingTypoNote = '';
  TrigGraphResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;
  double _animatorSliderDeg = 30.0;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _a1Ctrl.dispose();
    _k1Ctrl.dispose();
    _phi1Ctrl.dispose();
    _b1Ctrl.dispose();
    _m1Ctrl.dispose();
    _phi2Ctrl.dispose();
    _c1Ctrl.dispose();
    _a2Ctrl.dispose();
    _k2Ctrl.dispose();
    _phi3Ctrl.dispose();
    _b2Ctrl.dispose();
    _m2Ctrl.dispose();
    _phi4Ctrl.dispose();
    _c2Ctrl.dispose();
    _tMinCtrl.dispose();
    _tMaxCtrl.dispose();
    _tStepCtrl.dispose();
    _targetYCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _a1Ctrl.clear();
    _k1Ctrl.clear();
    _phi1Ctrl.clear();
    _b1Ctrl.clear();
    _m1Ctrl.clear();
    _phi2Ctrl.clear();
    _c1Ctrl.clear();
    _a2Ctrl.clear();
    _k2Ctrl.clear();
    _phi3Ctrl.clear();
    _b2Ctrl.clear();
    _m2Ctrl.clear();
    _phi4Ctrl.clear();
    _c2Ctrl.clear();
    _tMinCtrl.clear();
    _tMaxCtrl.clear();
    _tStepCtrl.clear();
    _targetYCtrl.clear();
    _pendingTypoNote = '';
  }

  void _applyPreset(TrigGraphPreset p) {
    setState(() {
      _graphMode = p.graphMode;
      _variant = p.variant;
      _fn1 = p.fn1;
      _fn2 = p.fn2;
      _a1Ctrl.text = p.a1;
      _k1Ctrl.text = p.k1;
      _phi1Ctrl.text = p.phi1;
      _b1Ctrl.text = p.b1;
      _m1Ctrl.text = p.m1;
      _phi2Ctrl.text = p.phi2;
      _c1Ctrl.text = p.c1;
      _a2Ctrl.text = p.a2;
      _k2Ctrl.text = p.k2;
      _phi3Ctrl.text = p.phi3;
      _b2Ctrl.text = p.b2;
      _m2Ctrl.text = p.m2;
      _phi4Ctrl.text = p.phi4;
      _c2Ctrl.text = p.c2;
      _tMinCtrl.text = p.thetaMin;
      _tMaxCtrl.text = p.thetaMax;
      _tStepCtrl.text = p.thetaStep;
      _targetYCtrl.text = p.targetY;
      _pendingTypoNote = p.typoNote;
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
            'Please enter a sine/cosine graph question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Trigonometry (2) — Graphs of Sine and Cosine Functions.
      Choose graphMode:
      - graphMode 0 (Unit-Circle Wave Animator for basic y = sin θ or y = cos θ):
        * variant: 0=sin θ, 1=cos θ, 2=both; a1: starting angle in degrees (default "30").
      - graphMode 1 (Table-of-Values Evaluator like "sin 120° - 1" or "sin 90° + sin 300°" or "3 cos 30°"):
        * variant: 0=single trig term (a1*fn1(k1°) + c1), 1=two trig terms (a1*fn1(k1°) + b1*fn2(m1°) + c1)
        * fn1: 0=sin, 1=cos; fn2: 0=sin, 1=cos; k1=angle1, m1=angle2, c1=constant.
      - graphMode 2 (Single Curve Plotter y = a1*sin(k1*θ + phi1) + b1*cos(m1*θ + phi2) + c1 on [thetaMin, thetaMax] step thetaStep):
        * e.g. "y = 3 sin 2θ - cos θ for 0° <= θ <= 180° step 30°" -> a1="3", k1="2", phi1="0", b1="-1", m1="1", phi2="0", c1="0", thetaMin="0", thetaMax="180", thetaStep="30".
        * Fix obvious textbook typos like "y = cos 3" -> b1="1", m1="3", or "y = 3 sin θ = 2" -> a1="3", k1="1", c1="-2".
      - graphMode 3 (Dual-Curve Graphical Solver solving y1 = y2 on [thetaMin, thetaMax]):
        * Curve 1: a1*sin(k1*θ + phi1) + b1*cos(m1*θ + phi2) + c1
        * Curve 2: a2*sin(k2*θ + phi3) + b2*cos(m2*θ + phi4) + c2
        * e.g. "cos(θ + 36°) = sin θ for 0° <= θ <= 180°" -> b1="1", m1="1", phi2="36", a2="1", k2="1", thetaMin="0", thetaMax="180", thetaStep="30".
      - graphMode 4 (Horizontal-Line Root Finder solving f(θ) = targetY):
        * Curve: a1*sin(k1*θ + phi1) + b1*cos(m1*θ + phi2) + c1, targetY = RHS number.

      Return ONLY valid JSON:
      {"graphMode": 2, "variant": 0, "fn1": 0, "fn2": 0, "a1": "3", "k1": "2", "phi1": "0", "b1": "-1", "m1": "1", "phi2": "0", "c1": "0", "a2": "", "k2": "", "phi3": "", "b2": "", "m2": "", "phi4": "", "c2": "", "thetaMin": "0", "thetaMax": "180", "thetaStep": "30", "targetY": ""}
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

      String str(String key) => (jsonMap[key] ?? '').toString();

      setState(() {
        _graphMode =
            ((jsonMap['graphMode'] as num?)?.toInt() ?? 2).clamp(0, 4);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _fn1 = ((jsonMap['fn1'] as num?)?.toInt() ?? 0).clamp(0, 1);
        _fn2 = ((jsonMap['fn2'] as num?)?.toInt() ?? 0).clamp(0, 1);
        _a1Ctrl.text = str('a1');
        _k1Ctrl.text = str('k1');
        _phi1Ctrl.text = str('phi1');
        _b1Ctrl.text = str('b1');
        _m1Ctrl.text = str('m1');
        _phi2Ctrl.text = str('phi2');
        _c1Ctrl.text = str('c1');
        _a2Ctrl.text = str('a2');
        _k2Ctrl.text = str('k2');
        _phi3Ctrl.text = str('phi3');
        _b2Ctrl.text = str('b2');
        _m2Ctrl.text = str('m2');
        _phi4Ctrl.text = str('phi4');
        _c2Ctrl.text = str('c2');
        _tMinCtrl.text = str('thetaMin');
        _tMaxCtrl.text = str('thetaMax');
        _tStepCtrl.text = str('thetaStep');
        _targetYCtrl.text = str('targetY');
        _pendingTypoNote = '';
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Wave Builder.',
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
    final res = GraphsSineCosineLogic.solve(
      graphMode: _graphMode,
      variant: _variant,
      fn1: _fn1,
      fn2: _fn2,
      a1Raw: _a1Ctrl.text,
      k1Raw: _k1Ctrl.text,
      phi1Raw: _phi1Ctrl.text,
      b1Raw: _b1Ctrl.text,
      m1Raw: _m1Ctrl.text,
      phi2Raw: _phi2Ctrl.text,
      c1Raw: _c1Ctrl.text,
      a2Raw: _a2Ctrl.text,
      k2Raw: _k2Ctrl.text,
      phi3Raw: _phi3Ctrl.text,
      b2Raw: _b2Ctrl.text,
      m2Raw: _m2Ctrl.text,
      phi4Raw: _phi4Ctrl.text,
      c2Raw: _c2Ctrl.text,
      thetaMinRaw: _tMinCtrl.text.trim().isEmpty ? '0' : _tMinCtrl.text,
      thetaMaxRaw: _tMaxCtrl.text.trim().isEmpty
          ? (_graphMode == 2 || _graphMode == 3 ? '180' : '360')
          : _tMaxCtrl.text,
      thetaStepRaw: _tStepCtrl.text.trim().isEmpty ? '30' : _tStepCtrl.text,
      targetYRaw: _targetYCtrl.text,
      typoNote: _pendingTypoNote,
    );

    setState(() {
      _result = res;
      _showAllSteps = true;
      _playbackStep = res.valid ? res.canvasData.totalSteps : 1;
      if (res.valid && res.canvasData.isUnitCircleAnimator) {
        _animatorSliderDeg = res.canvasData.defaultSliderDeg;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_result != null && _result!.valid) {
        _canvasTransformController.value = Matrix4.identity();
      }
    });
  }

  String _buildLivePreviewLaTeX() {
    String s(TextEditingController c, {String fallback = '\\square'}) =>
        c.text.trim().isEmpty ? fallback : MathInputSanitizer.termToLaTeX(c.text);

    switch (_graphMode) {
      case 0:
        final String w = _variant == 0
            ? 'y = \\sin\\theta'
            : (_variant == 1
            ? 'y = \\cos\\theta'
            : 'y = \\sin\\theta \\; \\& \\; y = \\cos\\theta');
        return '$w \\quad (0^\\circ \\le \\theta \\le 360^\\circ, \\; \\theta_0 = ${s(_a1Ctrl, fallback: "30")}^\\circ)';
      case 1:
        final f1 = _fn1 == 0 ? '\\sin' : '\\cos';
        final f2 = _fn2 == 0 ? '\\sin' : '\\cos';
        if (_variant == 0) {
          return '${s(_a1Ctrl, fallback: "1")}$f1(${s(_k1Ctrl)}^\\circ) + (${s(_c1Ctrl, fallback: "0")})';
        }
        return '${s(_a1Ctrl, fallback: "1")}$f1(${s(_k1Ctrl)}^\\circ) + ${s(_b1Ctrl, fallback: "1")}$f2(${s(_m1Ctrl)}^\\circ) + (${s(_c1Ctrl, fallback: "0")})';
      case 2:
        return 'y = ${s(_a1Ctrl, fallback: "A")}\\sin(${s(_k1Ctrl, fallback: "k")}\\theta + ${s(_phi1Ctrl, fallback: "0")}^\\circ) + ${s(_b1Ctrl, fallback: "B")}\\cos(${s(_m1Ctrl, fallback: "m")}\\theta + ${s(_phi2Ctrl, fallback: "0")}^\\circ) + ${s(_c1Ctrl, fallback: "0")}';
      case 3:
        return 'y_1(\\theta) = y_2(\\theta) \\quad \\text{on } [${s(_tMinCtrl, fallback: "0")}^\\circ, \\; ${s(_tMaxCtrl, fallback: "180")}^\\circ]';
      default:
        return 'f(\\theta) = ${s(_targetYCtrl, fallback: "k")} \\quad \\text{on } [${s(_tMinCtrl, fallback: "0")}^\\circ, \\; ${s(_tMaxCtrl, fallback: "360")}^\\circ]';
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
    const presets = GraphsSineCosineLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Sine/Cosine Graph Examples (1-Tap):",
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
                    p.graphMode == 0
                        ? Icons.motion_photos_on_rounded
                        : (p.graphMode == 3
                        ? Icons.compare_arrows_rounded
                        : Icons.show_chart_rounded),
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
      (id: 0, title: 'Wave Animator', sub: 'Unit Circle →\nSine / Cosine'),
      (id: 1, title: 'Table Eval', sub: '30°-Interval\nExpressions'),
      (id: 2, title: 'Single Curve', sub: 'WAEC Table,\nMax/Min/Sym'),
      (id: 3, title: 'Dual Solver', sub: 'Intersect Two\nWaves y₁ = y₂'),
      (id: 4, title: 'Line Roots', sub: 'Horizontal Line\ny = k Read-Off'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Sine & Cosine Graphing Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _graphMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _graphMode = m.id;
                      _variant = 0;
                      _fn1 = 0;
                      _fn2 = 0;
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

  Widget _buildCurveSlotGroup({
    required String header,
    required Color accent,
    required TextEditingController aCtrl,
    required TextEditingController kCtrl,
    required TextEditingController phi1Ctrl,
    required TextEditingController bCtrl,
    required TextEditingController mCtrl,
    required TextEditingController phi2Ctrl,
    required TextEditingController cCtrl,
  }) {
    Widget slot(TextEditingController ctrl, String label, String hint) =>
        MathSlotBox(
          controller: ctrl,
          label: label,
          hint: hint,
          keyboardType:
          const TextInputType.numberWithOptions(signed: true, decimal: true),
          onChanged: () => setState(() {}),
        );

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withAlpha(90), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            header,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
              color: accent,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: slot(aCtrl, 'A (sin)', 'e.g. 3')),
              const SizedBox(width: 6),
              Expanded(child: slot(kCtrl, 'k (freq)', 'e.g. 2')),
              const SizedBox(width: 6),
              Expanded(child: slot(phi1Ctrl, 'φ₁ (°)', '0')),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: slot(bCtrl, 'B (cos)', 'e.g. -1')),
              const SizedBox(width: 6),
              Expanded(child: slot(mCtrl, 'm (freq)', 'e.g. 1')),
              const SizedBox(width: 6),
              Expanded(child: slot(phi2Ctrl, 'φ₂ (°)', '0')),
            ],
          ),
          const SizedBox(height: 8),
          slot(cCtrl, 'Constant Shift C', 'e.g. 0 or -1'),
        ],
      ),
    );
  }

  Widget _buildIntervalRow() {
    Widget slot(TextEditingController ctrl, String label, String hint) =>
        MathSlotBox(
          controller: ctrl,
          label: label,
          hint: hint,
          keyboardType:
          const TextInputType.numberWithOptions(signed: true, decimal: true),
          onChanged: () => setState(() {}),
        );

    return Row(
      children: [
        Expanded(child: slot(_tMinCtrl, 'θ_min (°)', '0')),
        const SizedBox(width: 6),
        Expanded(child: slot(_tMaxCtrl, 'θ_max (°)', '180 or 360')),
        const SizedBox(width: 6),
        Expanded(child: slot(_tStepCtrl, 'Step Δθ', '30')),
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
          const TextInputType.numberWithOptions(signed: true, decimal: true),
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
            label: 'Live Wave / Graph Formula Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Leave unused sin/cos coefficients blank (defaults to 0; frequencies default to 1).',
          ),
          const SizedBox(height: 12),

          if (_graphMode == 0) ...[
            _buildSectionTitle("2. Choose Fundamental Wave to Animate:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'y = sin θ'),
                (id: 1, l: 'y = cos θ'),
                (id: 2, l: 'Compare Both (sin & cos)'),
              ].map((o) {
                final sel = _variant == o.id;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
                    style: TextStyle(
                      fontSize: 12,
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
            slot(
              _a1Ctrl,
              'Optional Starting Angle θ (°)',
              'e.g. 30 (0° to 360°)',
            ),
          ] else if (_graphMode == 1) ...[
            _buildSectionTitle("2. Expression Form (30°-Interval Table Eval):"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'a·fn₁(θ₁) + c'),
                (id: 1, l: 'a·fn₁(θ₁) + b·fn₂(θ₂) + c'),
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
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'sin',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _fn1 == 0 ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _fn1 == 0,
                  selectedColor: Colors.deepPurple,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _fn1 = 0),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'cos',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _fn1 == 1 ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _fn1 == 1,
                  selectedColor: Colors.deepPurple,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _fn1 = 1),
                ),
                const SizedBox(width: 10),
                Expanded(child: slot(_a1Ctrl, 'Coeff a', '1')),
                const SizedBox(width: 6),
                Expanded(child: slot(_k1Ctrl, 'Angle θ₁°', '120')),
              ],
            ),
            if (_variant == 1) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      'sin',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _fn2 == 0 ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: _fn2 == 0,
                    selectedColor: Colors.indigo,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _fn2 = 0),
                  ),
                  const SizedBox(width: 6),
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      'cos',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _fn2 == 1 ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: _fn2 == 1,
                    selectedColor: Colors.indigo,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _fn2 = 1),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: slot(_b1Ctrl, 'Coeff b', '1')),
                  const SizedBox(width: 6),
                  Expanded(child: slot(_m1Ctrl, 'Angle θ₂°', '300')),
                ],
              ),
            ],
            const SizedBox(height: 10),
            slot(_c1Ctrl, 'Constant c (Optional)', 'e.g. -1 or 0'),
          ] else if (_graphMode == 2) ...[
            _buildCurveSlotGroup(
              header: 'Curve: y = A·sin(kθ + φ₁) + B·cos(mθ + φ₂) + C',
              accent: Colors.red.shade700,
              aCtrl: _a1Ctrl,
              kCtrl: _k1Ctrl,
              phi1Ctrl: _phi1Ctrl,
              bCtrl: _b1Ctrl,
              mCtrl: _m1Ctrl,
              phi2Ctrl: _phi2Ctrl,
              cCtrl: _c1Ctrl,
            ),
            const SizedBox(height: 10),
            _buildIntervalRow(),
          ] else if (_graphMode == 3) ...[
            _buildCurveSlotGroup(
              header:
              'Curve 1 (Crimson Red): y₁ = A₁·sin(k₁θ + φ₁) + B₁·cos(m₁θ + φ₂) + C₁',
              accent: Colors.red.shade700,
              aCtrl: _a1Ctrl,
              kCtrl: _k1Ctrl,
              phi1Ctrl: _phi1Ctrl,
              bCtrl: _b1Ctrl,
              mCtrl: _m1Ctrl,
              phi2Ctrl: _phi2Ctrl,
              cCtrl: _c1Ctrl,
            ),
            const SizedBox(height: 10),
            _buildCurveSlotGroup(
              header:
              'Curve 2 (Indigo Blue): y₂ = A₂·sin(k₂θ + φ₃) + B₂·cos(m₂θ + φ₄) + C₂',
              accent: Colors.indigo.shade700,
              aCtrl: _a2Ctrl,
              kCtrl: _k2Ctrl,
              phi1Ctrl: _phi3Ctrl,
              bCtrl: _b2Ctrl,
              mCtrl: _m2Ctrl,
              phi2Ctrl: _phi4Ctrl,
              cCtrl: _c2Ctrl,
            ),
            const SizedBox(height: 10),
            _buildIntervalRow(),
          ] else ...[
            _buildCurveSlotGroup(
              header: 'Wave Curve: y = A·sin(kθ + φ₁) + B·cos(mθ + φ₂) + C',
              accent: Colors.red.shade700,
              aCtrl: _a1Ctrl,
              kCtrl: _k1Ctrl,
              phi1Ctrl: _phi1Ctrl,
              bCtrl: _b1Ctrl,
              mCtrl: _m1Ctrl,
              phi2Ctrl: _phi2Ctrl,
              cCtrl: _c1Ctrl,
            ),
            const SizedBox(height: 10),
            slot(
              _targetYCtrl,
              'Target Horizontal Line y = k',
              'e.g. 0.5, -0.5, or 0',
            ),
            const SizedBox(height: 10),
            _buildIntervalRow(),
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
                  "📈 Wave Builder",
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
                    "Snap a photo or type any WAEC/SS1 sine or cosine graph question, table of values, or dual-curve equation like sin 2θ = cos 3θ!",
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
              labelText: "Sine / Cosine Graph Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Draw the graph of y = 3 sin 2θ − cos θ for 0° ≤ θ ≤ 180° at intervals of 30° and find its roots and maximum value.",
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
                "Extract & Launch Wave Grapher",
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
            icon: const Icon(Icons.show_chart_rounded, color: Colors.white),
            label: Text(
              _graphMode == 0
                  ? "Launch Unit-Circle Wave Animator"
                  : (_graphMode == 3
                  ? "Plot Dual Curves & Pin Intersections"
                  : "Build Table & Plot Smooth Graph"),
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

  /// Overflow-Safe Horizontally Scrollable Value Table (`FixedColumnWidth` +
  /// `FittedBox(fit: BoxFit.scaleDown)` around every `Math.tex` cell).
  Widget _buildOverflowSafeValueTable(TrigValueTable tbl) {
    final int colCount = tbl.columns.length;
    final Map<int, TableColumnWidth> colWidths = {
      0: const FixedColumnWidth(134),
      for (int i = 0; i < colCount; i++) i + 1: const FixedColumnWidth(76),
    };

    Widget mathCell(
        String latex, {
          Color color = Colors.black87,
          double fontSize = 13.0,
          bool isHeader = false,
          bool isSelected = false,
          VoidCallback? onTap,
        }) {
      final Widget content = Container(
        height: 44,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        color: isSelected ? Colors.amber.shade100 : null,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.center,
          child: Math.tex(
            latex,
            textStyle: TextStyle(
              fontSize: fontSize,
              fontWeight:
              isHeader || isSelected ? FontWeight.bold : FontWeight.w600,
              color: isSelected ? Colors.deepOrange.shade900 : color,
            ),
          ),
        ),
      );
      if (onTap == null) return content;
      return InkWell(onTap: onTap, child: content);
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
                  tbl.title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Colors.indigo.shade900,
                  ),
                ),
              ),
            ],
          ),
          if (tbl.subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              tbl.subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.indigo.shade800,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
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
                columnWidths: colWidths,
                children: [
                  // Header row: θ angles
                  TableRow(
                    decoration: BoxDecoration(color: Colors.indigo.shade100),
                    children: [
                      mathCell(
                        '\\theta',
                        color: Colors.indigo.shade900,
                        fontSize: 14,
                        isHeader: true,
                      ),
                      for (final col in tbl.columns)
                        mathCell(
                          col.angleHeaderLaTeX,
                          color: Colors.indigo.shade900,
                          fontSize: 12.8,
                          isHeader: true,
                          isSelected: tbl.tappableForAnimator &&
                              (_animatorSliderDeg - col.angleDeg).abs() < 1.5,
                          onTap: tbl.tappableForAnimator
                              ? () => setState(
                                () => _animatorSliderDeg = col.angleDeg,
                          )
                              : null,
                        ),
                    ],
                  ),
                  // Value rows
                  for (int r = 0; r < tbl.rowHeadersLaTeX.length; r++)
                    TableRow(
                      decoration: BoxDecoration(
                        color: r == tbl.rowHeadersLaTeX.length - 1
                            ? Colors.green.shade50
                            : Colors.white,
                      ),
                      children: [
                        mathCell(
                          tbl.rowHeadersLaTeX[r],
                          color: Colors.deepPurple.shade900,
                          fontSize: 12.2,
                          isHeader: true,
                        ),
                        for (final col in tbl.columns)
                          mathCell(
                            col.rowValuesLaTeX[r],
                            color: r == tbl.rowHeadersLaTeX.length - 1
                                ? Colors.green.shade900
                                : Colors.black87,
                            fontSize: 12.6,
                            isSelected: tbl.tappableForAnimator &&
                                (_animatorSliderDeg - col.angleDeg).abs() < 1.5,
                            onTap: tbl.tappableForAnimator
                                ? () => setState(
                                  () => _animatorSliderDeg = col.angleDeg,
                            )
                                : null,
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

  /// Live Angle Slider & 30°-Snap Chips shown right above Mode 0's Split-Canvas Animator!
  Widget _buildAnimatorSliderBar() {
    final double sinV = math.sin(_animatorSliderDeg * math.pi / 180.0);
    final double cosV = math.cos(_animatorSliderDeg * math.pi / 180.0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
              Icon(Icons.tune_rounded, color: Colors.teal.shade800, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Live Angle θ = ${_animatorSliderDeg.round()}°   •   sin θ = ${GraphsSineCosineLogic.fmt2(sinV)}   •   cos θ = ${GraphsSineCosineLogic.fmt2(cosV)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                    color: Colors.teal.shade900,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: _animatorSliderDeg,
            min: 0.0,
            max: 360.0,
            divisions: 360,
            activeColor: Colors.teal.shade700,
            inactiveColor: Colors.teal.shade100,
            label: '${_animatorSliderDeg.round()}°',
            onChanged: (v) => setState(() => _animatorSliderDeg = v),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                0,
                30,
                60,
                90,
                120,
                150,
                180,
                210,
                240,
                270,
                300,
                330,
                360,
              ].map((deg) {
                final bool sel = (_animatorSliderDeg - deg).abs() < 1.5;
                return Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      '$deg°',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.teal.shade900,
                      ),
                    ),
                    selected: sel,
                    selectedColor: Colors.teal.shade700,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    onSelected: (_) =>
                        setState(() => _animatorSliderDeg = deg.toDouble()),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControlBar(TrigGraphResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final TrigGraphStep activeInfo =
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
                        ? '**Complete True-Scale Graph Shown!** Tap **Step 1** or any step card below to isolate that move on the graph.'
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
      TrigGraphCanvasData cd,
      double canvasWidth,
      double canvasHeight,
      ) {
    final int visibleUpTo = _showAllSteps ? cd.totalSteps : _playbackStep;
    final int highlightStep = _showAllSteps ? -1 : _playbackStep;

    return Container(
      width: canvasWidth,
      height: canvasHeight,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Math.tex(
              cd.headerLaTeX,
              textStyle: const TextStyle(
                fontSize: 14.8,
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
                fontSize: 12.6,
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
                  painter: cd.isUnitCircleAnimator
                      ? _UnitCircleWaveAnimatorPainter(
                    waveType: cd.animatorWaveType,
                    angleDeg: _animatorSliderDeg,
                  )
                      : _TrueScaleTrigGraphPainter(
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
                    fontSize: 13.4,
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

    final TrigGraphCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 720.0);
    const double canvasHeight = 560.0;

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
          const SizedBox(height: 16),
        ],
        if (_result!.typoNotice.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.blue.shade300, width: 1.4),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded,
                    color: Colors.blue.shade800, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _result!.typoNotice,
                    style: TextStyle(
                      fontSize: 12.8,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (_result!.valueTable != null) ...[
          _buildOverflowSafeValueTable(_result!.valueTable!),
          const SizedBox(height: 20),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                cd.isUnitCircleAnimator
                    ? "1. Split-Canvas Unit-Circle Wave Animator:"
                    : "1. Interactive True-Scale Graph-Paper Board:",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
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
        if (cd.isUnitCircleAnimator) ...[
          _buildAnimatorSliderBar(),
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
          "2. Verified Roots, Extrema & Graphical Answers:",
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
                        fontSize: 15.2,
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight on Graph!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((TrigGraphStep st) {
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
                            : '📈 ${st.ruleUsed}',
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
          'Graphs of Sine & Cosine',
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

// =============================================================================
// PAINTER 1: SPLIT-CANVAS UNIT-CIRCLE TO WAVE ANIMATOR (MODE 0)
// Left = True 1:1 Unit Circle (r = 1); Right = 0°–360° Smooth Wave Graph!
// =============================================================================
class _UnitCircleWaveAnimatorPainter extends CustomPainter {
  final int waveType; // 0 = sin θ, 1 = cos θ, 2 = Both
  final double angleDeg;

  const _UnitCircleWaveAnimatorPainter({
    required this.waveType,
    required this.angleDeg,
  });

  void _drawDashed(Canvas canvas, Offset a, Offset b, Paint p) {
    final double d = (b - a).distance;
    if (d <= 0) return;
    final Offset dir = (b - a) / d;
    for (double t = 0; t < d; t += 8) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + 4.5, d), p);
    }
  }

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 10.5,
        Color color = Colors.black87,
        bool pillBg = false,
      }) {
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
        width: tp.width + 8,
        height: tp.height + 4,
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
    if (size.width < 200 || size.height < 140) return;

    // Split canvas: Left 34% = Unit Circle, Right 66% = Smooth Wave Graph
    final double splitX = size.width * 0.34;
    final double midY = size.height * 0.52;
    final double unitR = math.min(splitX * 0.36, size.height * 0.34);

    final Offset circleCenter = Offset(splitX * 0.50, midY);

    // 1. Subtle Divider between Circle & Wave
    canvas.drawLine(
      Offset(splitX, 14),
      Offset(splitX, size.height - 14),
      Paint()
        ..color = Colors.deepPurple.shade100
        ..strokeWidth = 1.4,
    );

    // 2. Left Panel: True 1:1 Unit Circle & Axes
    final Paint axisP = Paint()
      ..color = Colors.blueGrey.shade600
      ..strokeWidth = 1.4;
    canvas.drawLine(
      Offset(circleCenter.dx - unitR * 1.24, circleCenter.dy),
      Offset(circleCenter.dx + unitR * 1.24, circleCenter.dy),
      axisP,
    );
    canvas.drawLine(
      Offset(circleCenter.dx, circleCenter.dy - unitR * 1.24),
      Offset(circleCenter.dx, circleCenter.dy + unitR * 1.24),
      axisP,
    );
    canvas.drawCircle(
      circleCenter,
      unitR,
      Paint()
        ..color = Colors.deepPurple.shade500
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    _drawText(canvas, 'Unit Circle (r = 1)', Offset(circleCenter.dx, 14),
        fontSize: 11, color: Colors.deepPurple.shade800);
    _drawText(canvas, '+1', Offset(circleCenter.dx - 16, circleCenter.dy - unitR),
        fontSize: 9.8, color: Colors.blueGrey.shade800);
    _drawText(canvas, '−1', Offset(circleCenter.dx - 16, circleCenter.dy + unitR),
        fontSize: 9.8, color: Colors.blueGrey.shade800);

    final double rad = angleDeg * math.pi / 180.0;
    final double cosV = math.cos(rad);
    final double sinV = math.sin(rad);
    final Offset pCircle = Offset(
      circleCenter.dx + cosV * unitR,
      circleCenter.dy - sinV * unitR,
    );
    final Offset pFootX = Offset(pCircle.dx, circleCenter.dy);

    // Angle sweep sector on unit circle
    canvas.drawArc(
      Rect.fromCircle(center: circleCenter, radius: unitR * 0.28),
      0,
      -rad,
      true,
      Paint()
        ..color = Colors.teal.withAlpha(48)
        ..style = PaintingStyle.fill,
    );
    canvas.drawArc(
      Rect.fromCircle(center: circleCenter, radius: unitR * 0.28),
      0,
      -rad,
      false,
      Paint()
        ..color = Colors.teal.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Radius ray OP
    canvas.drawLine(
      circleCenter,
      pCircle,
      Paint()
        ..color = Colors.deepPurple.shade800
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    // Vertical leg = sin θ (Crimson Red), Horizontal leg = cos θ (Indigo Blue)
    if (waveType == 0 || waveType == 2) {
      canvas.drawLine(
        pFootX,
        pCircle,
        Paint()
          ..color = Colors.red.shade700
          ..strokeWidth = 3.2,
      );
    }
    if (waveType == 1 || waveType == 2) {
      canvas.drawLine(
        circleCenter,
        pFootX,
        Paint()
          ..color = Colors.indigo.shade700
          ..strokeWidth = 3.2,
      );
    }
    canvas.drawCircle(pCircle, 5.2, Paint()..color = Colors.deepOrange);

    // 3. Right Panel: True-Scale Graph-Paper Wave (0° to 360°)
    final double waveLeft = splitX + 40;
    final double waveRight = size.width - 24;
    final double waveW = math.max(100.0, waveRight - waveLeft);

    Offset toWave(double deg, double yVal) => Offset(
      waveLeft + (deg / 360.0) * waveW,
      midY - yVal * unitR,
    );

    // Graph-paper vertical & horizontal gridlines (every 30° and every 0.5)
    final Paint minorGrid = Paint()
      ..color = const Color(0xFFE1EFEA)
      ..strokeWidth = 0.85;
    final Paint majorGrid = Paint()
      ..color = const Color(0xFFB5DACB)
      ..strokeWidth = 1.3;

    for (int d = 0; d <= 360; d += 30) {
      final double x = toWave(d.toDouble(), 0).dx;
      canvas.drawLine(
        Offset(x, midY - unitR * 1.24),
        Offset(x, midY + unitR * 1.24),
        d % 90 == 0 ? majorGrid : minorGrid,
      );
      if (d % 60 == 0 || d == 90 || d == 270) {
        _drawText(
          canvas,
          '$d°',
          Offset(x, midY + unitR * 1.24 + 12),
          fontSize: 9.8,
          color: Colors.blueGrey.shade800,
        );
      }
    }

    for (final double yTick in [-1.0, -0.5, 0.0, 0.5, 1.0]) {
      final double y = toWave(0, yTick).dy;
      canvas.drawLine(
        Offset(waveLeft, y),
        Offset(waveRight, y),
        yTick == 0 ? axisP : (yTick.abs() == 1.0 ? majorGrid : minorGrid),
      );
      final String lbl = yTick == 0
          ? '0'
          : (yTick == 0.5
          ? '+½'
          : (yTick == -0.5 ? '−½' : (yTick > 0 ? '+1' : '−1')));
      _drawText(
        canvas,
        lbl,
        Offset(waveLeft - 17, y),
        fontSize: 9.8,
        color: Colors.blueGrey.shade900,
      );
    }

    // Y-axis line on wave panel
    canvas.drawLine(
      Offset(waveLeft, midY - unitR * 1.24),
      Offset(waveLeft, midY + unitR * 1.24),
      axisP,
    );

    // Draw Sine Wave (Crimson Red)
    if (waveType == 0 || waveType == 2) {
      final Path fullSin = Path();
      final Path tracedSin = Path();
      for (int i = 0; i <= 360; i++) {
        final Offset pt = toWave(i.toDouble(), math.sin(i * math.pi / 180.0));
        if (i == 0) {
          fullSin.moveTo(pt.dx, pt.dy);
          tracedSin.moveTo(pt.dx, pt.dy);
        } else {
          fullSin.lineTo(pt.dx, pt.dy);
          if (i <= angleDeg) tracedSin.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(
        fullSin,
        Paint()
          ..color = Colors.red.shade200
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      canvas.drawPath(
        tracedSin,
        Paint()
          ..color = Colors.red.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round,
      );

      // Horizontal dashed projection bridge straight from P on Unit Circle to (θ, sin θ)!
      final Offset pWaveSin = toWave(angleDeg, sinV);
      _drawDashed(
        canvas,
        pCircle,
        pWaveSin,
        Paint()
          ..color = Colors.red.shade600
          ..strokeWidth = 1.7,
      );
      canvas.drawCircle(pWaveSin, 5.5, Paint()..color = Colors.red.shade700);
      _drawText(
        canvas,
        'sin ${angleDeg.round()}° = ${GraphsSineCosineLogic.fmt2(sinV)}',
        Offset(
          pWaveSin.dx.clamp(waveLeft + 54, waveRight - 54),
          (pWaveSin.dy - 17).clamp(18.0, size.height - 18.0),
        ),
        fontSize: 10.2,
        color: Colors.red.shade900,
        pillBg: true,
      );
    }

    // Draw Cosine Wave (Indigo Blue)
    if (waveType == 1 || waveType == 2) {
      final Path fullCos = Path();
      final Path tracedCos = Path();
      for (int i = 0; i <= 360; i++) {
        final Offset pt = toWave(i.toDouble(), math.cos(i * math.pi / 180.0));
        if (i == 0) {
          fullCos.moveTo(pt.dx, pt.dy);
          tracedCos.moveTo(pt.dx, pt.dy);
        } else {
          fullCos.lineTo(pt.dx, pt.dy);
          if (i <= angleDeg) tracedCos.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(
        fullCos,
        Paint()
          ..color = Colors.indigo.shade200
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      canvas.drawPath(
        tracedCos,
        Paint()
          ..color = Colors.indigo.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round,
      );

      final Offset pWaveCos = toWave(angleDeg, cosV);
      final Offset cosHeightOnCircleAxis =
      Offset(circleCenter.dx, circleCenter.dy - cosV * unitR);
      _drawDashed(
        canvas,
        cosHeightOnCircleAxis,
        pWaveCos,
        Paint()
          ..color = Colors.indigo.shade500
          ..strokeWidth = 1.6,
      );
      canvas.drawCircle(pWaveCos, 5.5, Paint()..color = Colors.indigo.shade700);
      _drawText(
        canvas,
        'cos ${angleDeg.round()}° = ${GraphsSineCosineLogic.fmt2(cosV)}',
        Offset(
          pWaveCos.dx.clamp(waveLeft + 54, waveRight - 54),
          (pWaveCos.dy + (waveType == 2 ? 17 : -17))
              .clamp(18.0, size.height - 18.0),
        ),
        fontSize: 10.2,
        color: Colors.indigo.shade900,
        pillBg: true,
      );
    }

    _drawText(
      canvas,
      waveType == 0
          ? 'Wave Graph: y = sin θ (0°–360°)'
          : (waveType == 1
          ? 'Wave Graph: y = cos θ (0°–360°)'
          : 'Red: y = sin θ   |   Blue: y = cos θ'),
      Offset((waveLeft + waveRight) / 2, 14),
      fontSize: 11,
      color: Colors.deepPurple.shade800,
    );
  }

  @override
  bool shouldRepaint(covariant _UnitCircleWaveAnimatorPainter oldDelegate) =>
      oldDelegate.angleDeg != angleDeg || oldDelegate.waveType != waveType;
}

// =============================================================================
// PAINTER 2: TRUE-SCALE GRAPH-PAPER TRIGONOMETRIC PLOTTER (MODES 1–4)
// Draws major/minor graph-paper gridlines, smooth curves, symmetry axes,
// horizontal target lines, curve legends, and glowing intersection/root pins!
// =============================================================================
class _TrueScaleTrigGraphPainter extends CustomPainter {
  final TrigGraphCanvasData data;
  final int visibleUpToStep;
  final int highlightStep;

  const _TrueScaleTrigGraphPainter({
    required this.data,
    required this.visibleUpToStep,
    required this.highlightStep,
  });

  void _drawDashed(Canvas canvas, Offset a, Offset b, Paint p) {
    final double d = (b - a).distance;
    if (d <= 0) return;
    final Offset dir = (b - a) / d;
    for (double t = 0; t < d; t += 8) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + 4.5, d), p);
    }
  }

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 10.4,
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
        width: tp.width + 9,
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
    if (size.width < 160 || size.height < 140) return;

    const double padL = 52.0;
    const double padR = 26.0;
    const double padT = 28.0;
    const double padB = 34.0;

    final double plotW = size.width - padL - padR;
    final double plotH = size.height - padT - padB;
    final double tSpan = math.max(1.0, data.thetaMax - data.thetaMin);
    final double ySpan = math.max(1.0, data.yMax - data.yMin);

    Offset toCanvas(double thetaDeg, double yVal) => Offset(
      padL + ((thetaDeg - data.thetaMin) / tSpan) * plotW,
      padT + ((data.yMax - yVal) / ySpan) * plotH,
    );

    final Rect plotRect = Rect.fromLTWH(padL, padT, plotW, plotH);

    // 1. True-Scale Graph Paper Minor & Major Gridlines (5 subdivisions per major square!)
    final Paint minorGrid = Paint()
      ..color = const Color(0xFFE7F3EE)
      ..strokeWidth = 0.7;
    final Paint majorGrid = Paint()
      ..color = const Color(0xFFB7DCCE)
      ..strokeWidth = 1.25;

    final double xStep = data.thetaMajorStep;
    final double xSub = xStep / 5.0;
    for (double t = data.thetaMin; t <= data.thetaMax + 1e-4; t += xSub) {
      final double x = toCanvas(t, 0).dx;
      final bool isMajor = ((t - data.thetaMin) / xStep -
          ((t - data.thetaMin) / xStep).round())
          .abs() <
          0.02;
      canvas.drawLine(
        Offset(x, padT),
        Offset(x, padT + plotH),
        isMajor ? majorGrid : minorGrid,
      );
    }

    final double yStep = data.yMajorStep;
    final double ySub = yStep / 5.0;
    for (double y = data.yMin; y <= data.yMax + 1e-4; y += ySub) {
      final double py = toCanvas(data.thetaMin, y).dy;
      final bool isMajor = ((y / yStep) - (y / yStep).round()).abs() < 0.02;
      canvas.drawLine(
        Offset(padL, py),
        Offset(padL + plotW, py),
        isMajor ? majorGrid : minorGrid,
      );
    }

    // 2. Main Axes (y = 0 horizontal θ-axis & left vertical y-axis)
    final Paint axisP = Paint()
      ..color = Colors.blueGrey.shade800
      ..strokeWidth = 1.8;

    final double yZeroPx = toCanvas(data.thetaMin, 0.0).dy;
    if (0.0 >= data.yMin - 1e-6 && 0.0 <= data.yMax + 1e-6) {
      canvas.drawLine(
        Offset(padL, yZeroPx),
        Offset(padL + plotW, yZeroPx),
        axisP,
      );
    }
    canvas.drawLine(
      Offset(padL, padT),
      Offset(padL, padT + plotH),
      axisP,
    );

    // Axis Tick Labels (zero mislabeled signs!)
    for (double t = data.thetaMin; t <= data.thetaMax + 1e-4; t += xStep) {
      final double x = toCanvas(t, 0).dx;
      _drawText(
        canvas,
        '${GraphsSineCosineLogic.fmt(t)}°',
        Offset(x, padT + plotH + 15),
        fontSize: 9.8,
        color: Colors.blueGrey.shade900,
      );
    }
    for (double y = data.yMin; y <= data.yMax + 1e-4; y += yStep) {
      final double py = toCanvas(data.thetaMin, y).dy;
      _drawText(
        canvas,
        GraphsSineCosineLogic.fmt(y, maxDec: 1),
        Offset(padL - 22, py),
        fontSize: 9.8,
        color: Colors.blueGrey.shade900,
      );
    }
    _drawText(canvas, 'y', Offset(padL - 12, padT - 12),
        fontSize: 11.5, color: Colors.deepPurple.shade900);
    _drawText(
      canvas,
      'θ (°)',
      Offset(
        padL + plotW + 6,
        yZeroPx.clamp(padT + 12, padT + plotH - 12) - 12,
      ),
      fontSize: 10.5,
      color: Colors.deepPurple.shade900,
    );

    // Clip waves strictly inside the graph-paper border
    canvas.save();
    canvas.clipRect(plotRect.inflate(2));

    // 3. Vertical Lines of Symmetry (Violet Dashed)
    for (final sym in data.symmetryLines) {
      if (sym.stepIndex > visibleUpToStep) continue;
      final bool isActive = highlightStep != -1 &&
          (sym.stepIndex == highlightStep ||
              sym.activeOnSteps.contains(highlightStep));
      final double sx = toCanvas(sym.thetaDeg, 0).dx;
      _drawDashed(
        canvas,
        Offset(sx, padT),
        Offset(sx, padT + plotH),
        Paint()
          ..color = isActive ? Colors.deepOrange : Colors.purple.shade600
          ..strokeWidth = isActive ? 2.6 : 1.9,
      );
      _drawText(
        canvas,
        sym.label,
        Offset(sx.clamp(padL + 60, padL + plotW - 60), padT + 14),
        fontSize: 10.2,
        color: isActive ? Colors.deepOrange.shade900 : Colors.purple.shade900,
        pillBg: true,
      );
    }

    // 4. Horizontal Target Line y = k (Deep Orange Dashed — Mode 4)
    final ht = data.horizontalTarget;
    if (ht != null && ht.stepIndex <= visibleUpToStep) {
      final bool isActive = highlightStep != -1 &&
          (ht.stepIndex == highlightStep ||
              ht.activeOnSteps.contains(highlightStep));
      final double hy = toCanvas(data.thetaMin, ht.yTarget).dy;
      _drawDashed(
        canvas,
        Offset(padL, hy),
        Offset(padL + plotW, hy),
        Paint()
          ..color = Colors.deepOrange.shade700
          ..strokeWidth = isActive ? 2.8 : 2.1,
      );
      _drawText(
        canvas,
        ht.label,
        Offset(
          padL + plotW - 44,
          (hy - 13).clamp(padT + 12, padT + plotH - 12),
        ),
        fontSize: 10.4,
        color: Colors.deepOrange.shade900,
        pillBg: true,
      );
    }

    // 5. Smooth High-Resolution Trigonometric Wave Curves
    for (final curve in data.curves) {
      if (curve.stepIndex > visibleUpToStep) continue;
      final bool isActive =
          highlightStep != -1 && curve.stepIndex == highlightStep;
      final Path path = Path();
      final int samples = math.max(240, (tSpan * 2).round());
      for (int i = 0; i <= samples; i++) {
        final double deg = data.thetaMin + (tSpan * i / samples);
        final Offset pt = toCanvas(deg, curve.evaluate(deg));
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color =
          curve.isPrimary ? Colors.red.shade700 : Colors.indigo.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = isActive ? 3.4 : 2.7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // 6. Plotted Points, Roots, Turning Points & Glowing Intersection Pins
    for (final mk in data.markers) {
      if (mk.stepIndex > visibleUpToStep) continue;
      final bool isActive = highlightStep != -1 &&
          (mk.stepIndex == highlightStep ||
              mk.activeOnSteps.contains(highlightStep));
      final Offset p = toCanvas(mk.thetaDeg, mk.yVal);

      if (mk.dropVerticalLine) {
        _drawDashed(
          canvas,
          p,
          Offset(p.dx, yZeroPx.clamp(padT, padT + plotH)),
          Paint()
            ..color = Colors.green.shade700
            ..strokeWidth = isActive ? 2.2 : 1.5,
        );
      }
      if (mk.dropHorizontalLine) {
        _drawDashed(
          canvas,
          p,
          Offset(padL, p.dy),
          Paint()
            ..color = Colors.amber.shade800
            ..strokeWidth = isActive ? 2.0 : 1.4,
        );
      }

      late Color dotCol;
      late double radius;
      switch (mk.kind) {
        case TrigMarkerKind.tablePoint:
          dotCol = Colors.deepPurple.shade800;
          radius = 3.5;
          break;
        case TrigMarkerKind.root:
        case TrigMarkerKind.intersection:
          dotCol = Colors.green.shade700;
          radius = isActive ? 6.5 : 5.4;
          break;
        case TrigMarkerKind.maximum:
          dotCol = Colors.deepOrange.shade700;
          radius = 5.4;
          break;
        case TrigMarkerKind.minimum:
          dotCol = Colors.teal.shade700;
          radius = 5.4;
          break;
        case TrigMarkerKind.readOff:
          dotCol = Colors.deepOrange.shade700;
          radius = isActive ? 6.5 : 5.4;
          break;
      }

      // Soft outer glow halo for key roots, intersections, extrema & read-offs
      if (mk.kind != TrigMarkerKind.tablePoint) {
        canvas.drawCircle(
          p,
          radius + 3.2,
          Paint()..color = dotCol.withAlpha(isActive ? 95 : 55),
        );
        canvas.drawCircle(p, radius + 1.1, Paint()..color = Colors.white);
      }
      canvas.drawCircle(p, radius, Paint()..color = dotCol);

      if (mk.label.isNotEmpty) {
        final Offset lblPos = Offset(
          (p.dx + mk.labelOffsetX).clamp(padL + 34, padL + plotW - 34),
          (p.dy + mk.labelOffsetY).clamp(padT + 14, padT + plotH - 14),
        );
        _drawText(
          canvas,
          mk.label,
          lblPos,
          fontSize: 9.8,
          color: dotCol,
          pillBg: true,
        );
      }
    }

    canvas.restore();

    // 7. Compact Curve Legend Pill (Top-Left inside Plot Header)
    final visibleCurves =
    data.curves.where((c) => c.stepIndex <= visibleUpToStep).toList();
    if (visibleCurves.isNotEmpty) {
      double lx = padL + 10;
      final double ly = padT - 13;
      for (final c in visibleCurves) {
        if (c.legendLabel.isEmpty) continue;
        final Color cCol =
        c.isPrimary ? Colors.red.shade700 : Colors.indigo.shade700;
        canvas.drawLine(
          Offset(lx, ly),
          Offset(lx + 16, ly),
          Paint()
            ..color = cCol
            ..strokeWidth = 3.0
            ..strokeCap = StrokeCap.round,
        );
        final TextPainter tp = TextPainter(
          text: TextSpan(
            text: c.legendLabel,
            style: TextStyle(
              fontSize: 10.2,
              fontWeight: FontWeight.bold,
              color: cCol,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(lx + 20, ly - tp.height / 2));
        lx += 20 + tp.width + 18;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrueScaleTrigGraphPainter oldDelegate) =>
      oldDelegate.data != data ||
          oldDelegate.visibleUpToStep != visibleUpToStep ||
          oldDelegate.highlightStep != highlightStep;
}