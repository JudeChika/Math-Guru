import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'frustum_logic.dart';
import 'frustum_models.dart';

class FrustumScreen extends StatefulWidget {
  const FrustumScreen({super.key});

  @override
  State<FrustumScreen> createState() => _FrustumScreenState();
}

class _FrustumScreenState extends State<FrustumScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _frustumMode = 0; // 0..3
  int _variant = 0;
  int _closureCase = 0; // 0 = Open both ends, 1 = Bucket (bottom closed), 2 = Both closed
  bool _useDiameter = false;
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

  FrustumResult? _result;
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
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _p4Ctrl.clear();
  }

  void _applyPreset(FrustumPreset p) {
    setState(() {
      _frustumMode = p.frustumMode;
      _variant = p.variant;
      _closureCase = p.closureCase;
      _useDiameter = p.useDiameter;
      _piMode = p.piMode;
      _unit = p.unit;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
      _p4Ctrl.text = p.p4;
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
            'Please enter a frustum volume/surface area question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Solid Shapes: Mensuration — Surface Area and Volume of Frustum.
      Choose frustumMode:
      - frustumMode 0 (Conical Frustum Volume): p1=top r or d, p2=bottom r or d, p3=vertical height/depth h; useDiameter=true if diameters given.
      - frustumMode 1 (Conical Frustum Surface Area):
        * variant 0 = Vertical height h given (p1=top r/d, p2=bottom r/d, p3=height h),
        * variant 1 = Frustum slant height l_f given directly (p1=top r/d, p2=bottom r/d, p3=slant height l_f),
        * variant 2 = Large cone (R, L_full) & removed top cone (r, l_top) given (p1=R, p2=L_full, p3=r, p4=l_top).
        * closureCase: 0=Open both ends (lampshade), 1=Bucket (bottom closed), 2=Closed both ends.
      - frustumMode 2 (Bucket-to-Cylinder Water Transfer): p1=bucket r1, p2=bucket r2, p3=bucket depth h, p4=receiving cylinder radius r_c.
      - frustumMode 3 (Square Pyramidal Frustum): variant 0=vertical height h given (p1=top side a, p2=bottom side b, p3=h), variant 1=face slant l_f given (p1=a, p2=b, p3=l_f).
      - piMode: 0 for 22/7, 1 for 3.142, 2 for exact pi. unit: "cm", "m", or "mm".

      Return ONLY valid JSON:
      {"frustumMode": 0, "variant": 0, "closureCase": 0, "useDiameter": true, "piMode": 0, "unit": "cm", "p1": "14", "p2": "10", "p3": "9", "p4": ""}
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
        _frustumMode =
            ((jsonMap['frustumMode'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _closureCase =
            ((jsonMap['closureCase'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _useDiameter = (jsonMap['useDiameter'] as bool?) ?? false;
        _piMode = ((jsonMap['piMode'] as num?)?.toInt() ?? 0).clamp(0, 2);
        final String u = (jsonMap['unit'] ?? 'cm').toString();
        _unit = FrustumLogic.units.contains(u) ? u : 'cm';
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _p4Ctrl.text = (jsonMap['p4'] ?? '').toString();
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Frustum Builder.',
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
    final res = FrustumLogic.solve(
      frustumMode: _frustumMode,
      variant: _variant,
      closureCase: _closureCase,
      useDiameter: _useDiameter,
      piMode: _piMode,
      unit: _unit,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      p4Raw: _p4Ctrl.text,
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

    switch (_frustumMode) {
      case 0:
        return 'V_{\\text{frustum}} = \\frac{1}{3}\\pi (${s(_p3Ctrl)})(R^2 + Rr + r^2)';
      case 1:
        return '\\text{CSA} = \\pi(R + r)l_f, \\quad l_f = \\sqrt{h^2 + (R - r)^2}';
      case 2:
        return '\\pi (${s(_p4Ctrl)})^2 h_{\\text{water}} = \\frac{1}{3}\\pi (${s(_p3Ctrl)})(R^2 + Rr + r^2)';
      default:
        return 'V = \\frac{1}{3}(${s(_p3Ctrl)})(b^2 + ab + a^2), \\quad \\text{CSA} = 2(a + b)l_f';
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
    const presets = FrustumLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Frustum Examples (1-Tap):",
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
                    p.frustumMode == 2
                        ? Icons.water_drop_rounded
                        : Icons.filter_alt_rounded,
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
      (id: 0, title: 'Frustum Volume', sub: 'Similar Triangles\n+ ⅓πh(R²+Rr+r²)'),
      (id: 1, title: 'Frustum SA', sub: 'Lampshade, Bucket\n& Closed TSA'),
      (id: 2, title: 'Bucket → Cyl', sub: 'Pour Water &\nFind Depth h₂'),
      (id: 3, title: 'Pyramid Frust', sub: 'Square Base\nVolume & SA'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Frustum Mensuration Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _frustumMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _frustumMode = m.id;
                      _variant = 0;
                      _closureCase = 0;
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

    final bool needsPi = _frustumMode == 0 || _frustumMode == 1;
    final bool needsRadDiam = _frustumMode != 3;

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
            label: 'Live Frustum Formula Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Apex Extension: x / r = (x + h) / R  •  Frustum Slant: l_f = √[h² + (R − r)²].',
          ),
          const SizedBox(height: 10),
          Wrap(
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
              for (final u in FrustumLogic.units)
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
              if (needsPi) ...[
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
                        color: _piMode == p.id
                            ? Colors.white
                            : Colors.teal.shade900,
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
          ),
          if (needsRadDiam) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Radii (r) Given',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: !_useDiameter ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: !_useDiameter,
                  selectedColor: Colors.deepPurple,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _useDiameter = false),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Diameters (d) Given',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _useDiameter ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _useDiameter,
                  selectedColor: Colors.deepPurple,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _useDiameter = true),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),

          if (_frustumMode == 0)
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    _useDiameter ? 'Top Diam d₁ ($_unit)' : 'Top Radius r₁ ($_unit)',
                    _useDiameter ? 'e.g. 14' : 'e.g. 4',
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _useDiameter ? 'Bot Diam d₂ ($_unit)' : 'Bot Radius r₂ ($_unit)',
                    _useDiameter ? 'e.g. 10' : 'e.g. 7',
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: slot(_p3Ctrl, 'Depth / Height h ($_unit)', 'e.g. 9'),
                ),
              ],
            )
          else if (_frustumMode == 1) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Vertical Height h Given'),
                (id: 1, l: 'Slant Height l_f Given'),
                (id: 2, l: 'Full Cone & Top Cone Given'),
              ].map((o) {
                final sel = _variant == o.id;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
                    style: TextStyle(
                      fontSize: 11.2,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.teal.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _variant = o.id;
                    _clearFields();
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Open Both Ends (Lampshade)'),
                (id: 1, l: 'Bottom Closed (Bucket)'),
                (id: 2, l: 'Both Ends Closed (TSA)'),
              ].map((o) {
                final sel = _closureCase == o.id;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
                    style: TextStyle(
                      fontSize: 11.2,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.deepOrange.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _closureCase = o.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            if (_variant == 2) ...[
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      _useDiameter ? 'Full Cone Diam D' : 'Full Cone R ($_unit)',
                      'e.g. 12',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(_p2Ctrl, 'Full Cone Slant L ($_unit)', 'e.g. 24'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p3Ctrl,
                      _useDiameter ? 'Top Cone Diam d' : 'Top Cone r ($_unit)',
                      'e.g. 6',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(_p4Ctrl, 'Top Cone Slant l ($_unit)', 'e.g. 12'),
                  ),
                ],
              ),
            ] else
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      _useDiameter ? 'Top Diam d₁ ($_unit)' : 'Top Radius r₁ ($_unit)',
                      _useDiameter ? 'e.g. 18' : 'e.g. 5',
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      _useDiameter ? 'Bot Diam d₂ ($_unit)' : 'Bot Radius r₂ ($_unit)',
                      _useDiameter ? 'e.g. 30' : 'e.g. 10',
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: slot(
                      _p3Ctrl,
                      _variant == 0 ? 'Height h ($_unit)' : 'Slant l_f ($_unit)',
                      _variant == 0 ? 'e.g. 12' : 'e.g. 40',
                    ),
                  ),
                ],
              ),
          ] else if (_frustumMode == 2) ...[
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    _useDiameter ? 'Bucket Bot d₁' : 'Bucket Bot r₁ ($_unit)',
                    'e.g. 18',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _useDiameter ? 'Bucket Top d₂' : 'Bucket Top r₂ ($_unit)',
                    'e.g. 28',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: slot(_p3Ctrl, 'Bucket Depth h ($_unit)', 'e.g. 30'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p4Ctrl,
                    _useDiameter ? 'Cylinder Diam d_c' : 'Cylinder Radius r_c',
                    'e.g. 20',
                  ),
                ),
              ],
            ),
          ] else ...[
            Wrap(
              spacing: 8,
              children: const [
                (id: 0, l: 'Vertical Height h Given'),
                (id: 1, l: 'Face Slant Height l_f Given'),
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
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _variant = o.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'Top Square Side a ($_unit)', 'e.g. 4')),
                const SizedBox(width: 6),
                Expanded(child: slot(_p2Ctrl, 'Bot Square Side b ($_unit)', 'e.g. 10')),
                const SizedBox(width: 6),
                Expanded(
                  child: slot(
                    _p3Ctrl,
                    _variant == 0 ? 'Height h ($_unit)' : 'Face Slant l_f',
                    'e.g. 4',
                  ),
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
                  "🪣 Frustum Builder",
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
                    "Snap a photo or type any WAEC/SS1 frustum volume, lampshade surface area, or bucket-to-cylinder transfer question!",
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
              labelText: "Frustum Surface Area / Volume Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. A bucket full of water is in the form of a frustum of a cone of radii 18 cm and 28 cm and depth 30 cm. Find the depth of water when poured into a cylinder of radius 20 cm.",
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
                "Extract & Launch Frustum Solver",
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
            icon: const Icon(Icons.filter_alt_rounded, color: Colors.white),
            label: const Text(
              "Solve Frustum Step-by-Step",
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

  Widget _buildPlaybackControlBar(FrustumResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final FrustumStep activeInfo =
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
                        ? '**Complete 3D Frustum & Ghost Apex Extension Shown!** Tap **Step 1** or any step card below to highlight each stage.'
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
      FrustumCanvasData cd,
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
                  painter: _FrustumAndApexPainter(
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

    final FrustumCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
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
                "1. Interactive 3D Frustum & Similar-Triangles Board:",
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
          "2. Verified Frustum Volume, Surface Area & Apex Answers:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight on Frustum!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((FrustumStep st) {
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
                            : '🪣 ${st.ruleUsed}',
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
          'Surface Area & Volume of Frustum',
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

/// 3D Frustum + Ghost Similar-Triangles Apex Extension + Bucket Transfer Painter.
class _FrustumAndApexPainter extends CustomPainter {
  final FrustumCanvasData data;
  final int highlightStep;

  const _FrustumAndApexPainter({
    required this.data,
    required this.highlightStep,
  });

  void _drawDashed(Canvas canvas, Offset a, Offset b, Paint p) {
    final double d = (b - a).distance;
    if (d <= 0) return;
    final Offset dir = (b - a) / d;
    for (double t = 0; t < d; t += 7) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + 4.0, d), p);
    }
  }

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 10.4,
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

  void _drawConicalFrustumWithApex(
      Canvas canvas, {
        required Offset center,
        required double topDim,
        required double botDim,
        required double heightH,
        required double apexX,
        required String unit,
        required bool showApexCone,
        required bool apexHot,
        required bool slantHot,
        required bool bodyHot,
        required double slantLf,
      }) {
    final bool inverted = topDim > botDim; // wider at top (bucket) vs wider at bottom (lampshade)
    final double bigR = math.max(topDim, botDim);
    final double smallR = math.min(topDim, botDim);
    final double ratio = (smallR / bigR).clamp(0.28, 0.78);

    const double bigRx = 74.0;
    final double smallRx = bigRx * ratio;
    const double bigRy = 19.0;
    final double smallRy = bigRy * ratio;

    final double topRx = inverted ? bigRx : smallRx;
    final double botRx = inverted ? smallRx : bigRx;
    final double topRy = inverted ? bigRy : smallRy;
    final double botRy = inverted ? smallRy : bigRy;

    final double frustumH = showApexCone ? 104.0 : 138.0;
    final double apexOffset = showApexCone ? 56.0 : 0.0;

    final Offset topC = Offset(
      center.dx,
      inverted ? center.dy - frustumH / 2 - apexOffset * 0.35 : center.dy - frustumH / 2 + apexOffset * 0.45,
    );
    final Offset botC = Offset(topC.dx, topC.dy + frustumH);

    final Rect topOval = Rect.fromCenter(center: topC, width: topRx * 2, height: topRy * 2);
    final Rect botOval = Rect.fromCenter(center: botC, width: botRx * 2, height: botRy * 2);

    final Paint edgeP = Paint()
      ..color = Colors.deepPurple.shade800
      ..strokeWidth = 2.3
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final Paint hiddenP = Paint()
      ..color = Colors.blueGrey.shade300
      ..strokeWidth = 1.5;

    // 1. Ghost Removed Cone Extension (above if upright, below if inverted bucket!)
    if (showApexCone) {
      final Offset apexPt = inverted
          ? Offset(botC.dx, botC.dy + apexOffset)
          : Offset(topC.dx, topC.dy - apexOffset);
      final Paint ghostP = Paint()
        ..color = apexHot ? Colors.deepOrange : Colors.amber.shade800
        ..strokeWidth = apexHot ? 2.4 : 1.7;

      if (inverted) {
        _drawDashed(canvas, Offset(botC.dx - botRx, botC.dy), apexPt, ghostP);
        _drawDashed(canvas, Offset(botC.dx + botRx, botC.dy), apexPt, ghostP);
        _drawDashed(canvas, botC, apexPt, ghostP);
        _drawText(
          canvas,
          'x = ${FrustumLogic.fmt(apexX)}',
          Offset(botC.dx + 34, (botC.dy + apexPt.dy) / 2),
          fontSize: 9.8,
          color: apexHot ? Colors.deepOrange.shade900 : Colors.amber.shade900,
          pillBg: true,
        );
      } else {
        _drawDashed(canvas, Offset(topC.dx - topRx, topC.dy), apexPt, ghostP);
        _drawDashed(canvas, Offset(topC.dx + topRx, topC.dy), apexPt, ghostP);
        _drawDashed(canvas, topC, apexPt, ghostP);
        _drawText(
          canvas,
          'x = ${FrustumLogic.fmt(apexX)}',
          Offset(topC.dx + 34, (topC.dy + apexPt.dy) / 2),
          fontSize: 9.8,
          color: apexHot ? Colors.deepOrange.shade900 : Colors.amber.shade900,
          pillBg: true,
        );
      }
      canvas.drawCircle(apexPt, 3.6, Paint()..color = ghostP.color);
    }

    // 2. Frustum Body Fill
    final Path bodyP = Path()
      ..moveTo(topC.dx - topRx, topC.dy)
      ..lineTo(botC.dx - botRx, botC.dy)
      ..arcTo(botOval, math.pi, -math.pi, false)
      ..lineTo(topC.dx + topRx, topC.dy)
      ..arcTo(topOval, 0, math.pi, false)
      ..close();
    canvas.drawPath(
      bodyP,
      Paint()
        ..color = (bodyHot ? Colors.deepOrange : Colors.teal)
            .withAlpha(bodyHot ? 58 : 38),
    );

    // 3. Top & Bottom Ellipses
    canvas.drawOval(topOval, Paint()..color = Colors.indigo.withAlpha(24));
    canvas.drawOval(topOval, edgeP);
    canvas.drawArc(botOval, 0, math.pi, false, edgeP);
    canvas.drawArc(botOval, math.pi, math.pi, false, hiddenP);

    // 4. Slant Edges
    final Paint slantP = Paint()
      ..color = slantHot ? Colors.deepOrange : Colors.deepPurple.shade800
      ..strokeWidth = slantHot ? 3.8 : 2.3;
    canvas.drawLine(Offset(topC.dx - topRx, topC.dy), Offset(botC.dx - botRx, botC.dy), slantP);
    canvas.drawLine(Offset(topC.dx + topRx, topC.dy), Offset(botC.dx + botRx, botC.dy), slantP);

    // 5. Internal Vertical Axis h & Radii Labels
    _drawDashed(
      canvas,
      topC,
      botC,
      Paint()
        ..color = Colors.teal.shade700
        ..strokeWidth = 1.8,
    );
    _drawDashed(
      canvas,
      topC,
      Offset(topC.dx + topRx, topC.dy),
      Paint()
        ..color = Colors.indigo.shade700
        ..strokeWidth = 1.6,
    );
    _drawDashed(
      canvas,
      botC,
      Offset(botC.dx + botRx, botC.dy),
      Paint()
        ..color = Colors.indigo.shade700
        ..strokeWidth = 1.6,
    );

    _drawText(
      canvas,
      '${inverted ? "R" : "r"} = ${FrustumLogic.fmt(topDim)}',
      Offset(topC.dx + topRx * 0.5, topC.dy - 12),
      fontSize: 9.8,
      pillBg: true,
    );
    _drawText(
      canvas,
      '${inverted ? "r" : "R"} = ${FrustumLogic.fmt(botDim)}',
      Offset(botC.dx + botRx * 0.5, botC.dy + 15),
      fontSize: 9.8,
      pillBg: true,
    );
    _drawText(
      canvas,
      'h = ${FrustumLogic.fmt(heightH)} $unit',
      Offset(topC.dx - 32, (topC.dy + botC.dy) / 2),
      fontSize: 9.8,
      color: Colors.teal.shade900,
      pillBg: true,
    );
    if (slantLf > 0) {
      _drawText(
        canvas,
        'l_f = ${FrustumLogic.fmt(slantLf)}',
        Offset((topC.dx + topRx + botC.dx + botRx) / 2 + 28,
            (topC.dy + botC.dy) / 2),
        fontSize: 9.8,
        color: slantHot ? Colors.deepOrange.shade900 : Colors.deepPurple.shade900,
        pillBg: true,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 200 || size.height < 140) return;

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

    final bool apexHot =
        highlightStep != -1 && data.apexHighlightSteps.contains(highlightStep);
    final bool slantHot =
        highlightStep != -1 && data.slantHighlightSteps.contains(highlightStep);
    final bool bodyHot =
        highlightStep != -1 && data.bodyHighlightSteps.contains(highlightStep);

    final Offset center = Offset(size.width / 2, size.height * 0.52);

    if (data.visualKind == FrustumVisualKind.bucketTransfer) {
      // Split-Canvas: Left = Frustum Bucket, Right = Receiving Cylinder
      final Offset leftC = Offset(size.width * 0.28, size.height * 0.53);
      final Offset rightC = Offset(size.width * 0.73, size.height * 0.53);

      _drawText(canvas, 'Frustum Bucket', Offset(leftC.dx, 14),
          fontSize: 11.0, color: Colors.deepPurple.shade800);
      _drawText(canvas, 'Pour Water →', Offset(size.width * 0.51, size.height * 0.48),
          fontSize: 10.6, color: Colors.teal.shade900, pillBg: true);
      _drawText(canvas, 'Receiving Cylinder', Offset(rightC.dx, 14),
          fontSize: 11.0, color: Colors.deepPurple.shade800);

      _drawConicalFrustumWithApex(
        canvas,
        center: leftC,
        topDim: data.topDim,
        botDim: data.bottomDim,
        heightH: data.heightH,
        apexX: data.apexHeightX,
        unit: data.unit,
        showApexCone: false,
        apexHot: false,
        slantHot: false,
        bodyHot: bodyHot,
        slantLf: 0,
      );

      // Draw Receiving Cylinder on the Right
      const double rx = 56.0, ry = 17.0, cylH = 138.0;
      final Offset topC = Offset(rightC.dx, rightC.dy - cylH / 2);
      final Offset botC = Offset(rightC.dx, rightC.dy + cylH / 2);
      final Rect topOval = Rect.fromCenter(center: topC, width: rx * 2, height: ry * 2);
      final Rect botOval = Rect.fromCenter(center: botC, width: rx * 2, height: ry * 2);

      final double liqH = cylH * 0.62;
      final Offset liqTopC = Offset(rightC.dx, botC.dy - liqH);
      final Rect liqOval = Rect.fromCenter(center: liqTopC, width: rx * 2, height: ry * 2);

      final Path liqP = Path()
        ..moveTo(liqTopC.dx - rx, liqTopC.dy)
        ..lineTo(botC.dx - rx, botC.dy)
        ..arcTo(botOval, math.pi, -math.pi, false)
        ..lineTo(liqTopC.dx + rx, liqTopC.dy)
        ..arcTo(liqOval, 0, math.pi, false)
        ..close();
      canvas.drawPath(liqP, Paint()..color = Colors.teal.withAlpha(56));
      canvas.drawOval(
        liqOval,
        Paint()
          ..color = Colors.teal.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );

      final Paint edgeP = Paint()
        ..color = Colors.deepPurple.shade800
        ..strokeWidth = 2.3
        ..style = PaintingStyle.stroke;
      canvas.drawOval(topOval, edgeP);
      canvas.drawArc(botOval, 0, math.pi, false, edgeP);
      canvas.drawLine(Offset(topC.dx - rx, topC.dy), Offset(botC.dx - rx, botC.dy), edgeP);
      canvas.drawLine(Offset(topC.dx + rx, topC.dy), Offset(botC.dx + rx, botC.dy), edgeP);

      _drawText(
        canvas,
        'r_c = ${FrustumLogic.fmt(data.cylinderRadiusRc)} ${data.unit}',
        Offset(botC.dx, botC.dy + 15),
        fontSize: 10.0,
        pillBg: true,
      );
      _drawText(
        canvas,
        'h_water = ${FrustumLogic.fmt(data.cylinderWaterDepth)} ${data.unit}',
        Offset(botC.dx + rx + 36, botC.dy - liqH / 2),
        fontSize: 10.0,
        color: Colors.teal.shade900,
        pillBg: true,
      );
      return;
    }

    if (data.visualKind == FrustumVisualKind.pyramidalFrustum) {
      // 3D Square-Based Pyramidal Frustum + Ghost Apex Pyramid
      final Offset apex = Offset(center.dx, center.dy - 102);
      final Offset topC = Offset(center.dx, center.dy - 36);
      final Offset botC = Offset(center.dx, center.dy + 56);

      final Offset tFL = Offset(topC.dx - 44, topC.dy + 14);
      final Offset tFR = Offset(topC.dx + 24, topC.dy + 14);
      final Offset tBR = Offset(topC.dx + 44, topC.dy - 14);
      final Offset tBL = Offset(topC.dx - 24, topC.dy - 14);

      final Offset bFL = Offset(botC.dx - 86, botC.dy + 26);
      final Offset bFR = Offset(botC.dx + 46, botC.dy + 26);
      final Offset bBR = Offset(botC.dx + 86, botC.dy - 26);
      final Offset bBL = Offset(botC.dx - 46, botC.dy - 26);

      final Paint edgeP = Paint()
        ..color = Colors.deepPurple.shade800
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round;
      final Paint ghostP = Paint()
        ..color = apexHot ? Colors.deepOrange : Colors.amber.shade800
        ..strokeWidth = apexHot ? 2.4 : 1.7;

      // Ghost top pyramid lines
      _drawDashed(canvas, apex, tFL, ghostP);
      _drawDashed(canvas, apex, tFR, ghostP);
      _drawDashed(canvas, apex, tBR, ghostP);
      _drawDashed(canvas, apex, topC, ghostP);

      // Shaded frustum faces
      canvas.drawPath(
        Path()..addPolygon([tFL, tFR, bFR, bFL], true),
        Paint()..color = (bodyHot ? Colors.deepOrange : Colors.teal).withAlpha(46),
      );
      canvas.drawPath(
        Path()..addPolygon([tFR, tBR, bBR, bFR], true),
        Paint()..color = (bodyHot ? Colors.deepOrange : Colors.teal).withAlpha(34),
      );
      canvas.drawPath(
        Path()..addPolygon([tFL, tFR, tBR, tBL], true),
        Paint()..color = Colors.indigo.withAlpha(28),
      );

      canvas.drawPath(Path()..addPolygon([tFL, tFR, tBR, tBL], true), edgeP);
      canvas.drawLine(bFL, bFR, edgeP);
      canvas.drawLine(bFR, bBR, edgeP);
      canvas.drawLine(tFL, bFL, edgeP);
      canvas.drawLine(tFR, bFR, edgeP);
      canvas.drawLine(tBR, bBR, edgeP);
      _drawDashed(
        canvas,
        bBL,
        bFL,
        Paint()
          ..color = Colors.blueGrey.shade300
          ..strokeWidth = 1.5,
      );
      _drawDashed(
        canvas,
        bBL,
        bBR,
        Paint()
          ..color = Colors.blueGrey.shade300
          ..strokeWidth = 1.5,
      );

      _drawText(
        canvas,
        'x = ${FrustumLogic.fmt(data.apexHeightX)}',
        Offset(apex.dx + 32, (apex.dy + topC.dy) / 2),
        fontSize: 9.8,
        color: apexHot ? Colors.deepOrange.shade900 : Colors.amber.shade900,
        pillBg: true,
      );
      _drawText(
        canvas,
        'a = ${FrustumLogic.fmt(data.topDim)} ${data.unit}',
        Offset((tFL.dx + tFR.dx) / 2, tFL.dy - 12),
        fontSize: 9.8,
        pillBg: true,
      );
      _drawText(
        canvas,
        'b = ${FrustumLogic.fmt(data.bottomDim)} ${data.unit}',
        Offset((bFL.dx + bFR.dx) / 2, bFL.dy + 14),
        fontSize: 9.8,
        pillBg: true,
      );
      return;
    }

    // Conical Frustum Volume or Surface Area
    _drawConicalFrustumWithApex(
      canvas,
      center: center,
      topDim: data.topDim,
      botDim: data.bottomDim,
      heightH: data.heightH,
      apexX: data.apexHeightX,
      unit: data.unit,
      showApexCone: data.visualKind == FrustumVisualKind.conicalVolume,
      apexHot: apexHot,
      slantHot: slantHot,
      bodyHot: bodyHot,
      slantLf: data.slantHeightLf,
    );
  }

  @override
  bool shouldRepaint(covariant _FrustumAndApexPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}