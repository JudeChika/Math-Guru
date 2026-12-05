import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'pie_chart_logic.dart';
import 'pie_chart_models.dart';

class PieChartSs1Screen extends StatefulWidget {
  const PieChartSs1Screen({super.key});

  @override
  State<PieChartSs1Screen> createState() => _PieChartSs1ScreenState();
}

class _PieChartSs1ScreenState extends State<PieChartSs1Screen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _pieMode = 0; // 0..4
  int _variant = 0; // Mode 2: 0 = Total T given, 1 = One slice count given
  bool _showProtractorRim = true;
  int _explodedSectorIndex = -1;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _dataCtrl = TextEditingController();
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();

  String _pendingTypoNote = '';
  PieChartResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _titleCtrl.dispose();
    _dataCtrl.dispose();
    _p1Ctrl.dispose();
    _p2Ctrl.dispose();
    _p3Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _titleCtrl.clear();
    _dataCtrl.clear();
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _pendingTypoNote = '';
  }

  void _applyPreset(PieChartPreset p) {
    setState(() {
      _pieMode = p.pieMode;
      _variant = p.variant;
      _titleCtrl.text = p.chartTitle;
      _dataCtrl.text = p.dataRaw;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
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
            'Please enter a pie chart question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Statistics (2) — Pie Chart.
      Choose pieMode:
      - pieMode 0 (Frequency-to-Pie-Chart): dataRaw="Label:Freq, ...", p1=optional highlighted label.
      - pieMode 1 (Percentage-to-Pie-Chart): dataRaw="Label:Percent, ...", p1=optional Total Amount (e.g. "10800"), p2=optional currency symbol (e.g. "₦").
      - pieMode 2 (Reverse Pie Chart — Angles to Counts):
        * variant 0 (Total T Given + Angles, optional single missing angle "x"): dataRaw="Pawpaw:100, Apple:x, Orange:100, Banana:115", p1=Total T (e.g. "400").
        * variant 1 (One Slice Count Given + Angles): dataRaw="A:60, B:120, C:100, D:80", p2=known slice label, p3=known slice count.
      - pieMode 3 (Algebraic Linear-Angle Pie Chart): dataRaw="Further Maths:2x-24, Geography:3x-18, ...", p1=optional Total T, p2=optional target label.
      - pieMode 4 (Remaining-Angles Ratio): dataRaw="30, 45, 60, 90" (known angles), p1="2:1" (remaining ratio).
      - chartTitle: concise descriptive title.

      Return ONLY valid JSON:
      {"pieMode": 3, "variant": 0, "chartTitle": "Subjects Studied", "dataRaw": "Further Maths:2x-24, Geography:3x-18, French:x+12, History:2x+12, Biology:x", "p1": "60", "p2": "Further Maths", "p3": ""}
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
        _pieMode = ((jsonMap['pieMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 1);
        _titleCtrl.text = (jsonMap['chartTitle'] ?? '').toString();
        _dataCtrl.text = (jsonMap['dataRaw'] ?? '').toString();
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _pendingTypoNote = '';
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Pie Chart Builder.',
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
    final res = PieChartLogic.solve(
      pieMode: _pieMode,
      variant: _variant,
      chartTitle: _titleCtrl.text,
      dataRaw: _dataCtrl.text,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      typoNote: _pendingTypoNote,
    );
    setState(() {
      _result = res;
      _showAllSteps = true;
      _playbackStep = res.valid ? res.canvasData.totalSteps : 1;
      _explodedSectorIndex =
      res.valid ? res.canvasData.defaultExplodedIndex : -1;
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

    switch (_pieMode) {
      case 0:
        return '\\theta_i = \\frac{f_i}{\\sum f} \\times 360^\\circ, \\qquad \\sum \\theta_i = 360^\\circ';
      case 1:
        return '\\theta_i = \\frac{p_i}{100} \\times 360^\\circ = 3.6^\\circ p_i, \\quad \\text{Value} = \\frac{p_i}{100} \\times ${s(_p1Ctrl, fb: "T")}';
      case 2:
        return _variant == 0
            ? 'n_i = \\frac{\\theta_i}{360^\\circ} \\times ${s(_p1Ctrl, fb: "T")} \\quad (\\sum \\theta_i = 360^\\circ)'
            : 'T = ${s(_p3Ctrl, fb: "n_k")} \\times \\frac{360^\\circ}{\\theta_k} \\implies n_i = \\frac{\\theta_i}{360^\\circ} T';
      case 3:
        return '\\sum (a_i x + b_i) = 360^\\circ \\implies x = ?, \\quad n_i = \\frac{\\theta_i}{360^\\circ} \\times ${s(_p1Ctrl, fb: "T")}';
      default:
        return '\\theta_{\\text{rem}} = 360^\\circ - \\sum \\theta_{\\text{known}} \\quad (\\text{Ratio: } ${s(_p1Ctrl, fb: "2:1")})';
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
    const presets = PieChartLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1, WAEC & JAMB Pie Chart Examples (1-Tap):",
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
                    Icons.pie_chart_rounded,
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
      (id: 0, title: 'Freq → Pie', sub: 'Counts to\nSector Angles'),
      (id: 1, title: '% → Pie & ₦', sub: 'Percentages to\nAngles & Amounts'),
      (id: 2, title: 'Reverse Read', sub: 'Angles to\nExact Counts'),
      (id: 3, title: 'Algebraic x', sub: 'Solve 2x − 24\n& Find Counts'),
      (id: 4, title: 'Angle Ratio', sub: 'Share 360° − Σ\nIn Ratio a : b'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Pie Chart Solver Mode:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _pieMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _pieMode = m.id;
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
            label: 'Live Pie Chart Formula Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'All sector angles around the centre of a pie chart MUST sum to 360°!',
          ),
          const SizedBox(height: 12),

          if (_pieMode == 2) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: const [
                (id: 0, l: 'Total Quantity T Given'),
                (id: 1, l: 'One Slice Count Given → Find Total'),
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
                  onSelected: (_) => setState(() {
                    _variant = o.id;
                    _clearFields();
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
          ],

          TextField(
            controller: _titleCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Chart Title (Optional)',
              hintText: 'e.g. Exam Grades, Monthly Expenditure, Grocery Fruits',
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _dataCtrl,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: _pieMode == 0
                  ? 'Category : Frequency Pairs'
                  : (_pieMode == 1
                  ? 'Category : Percentage (%) Pairs (Sum = 100%)'
                  : (_pieMode == 2
                  ? 'Category : Angle (°) Pairs (Use "x" for 1 Missing Angle)'
                  : (_pieMode == 3
                  ? 'Category : Algebraic Angle Expressions'
                  : 'Known Sector Angles (° Separated by Commas)'))),
              hintText: _pieMode == 0
                  ? 'e.g. Grade A:34, Grade B:42, Grade C:30, Grade D:40, Grade E:34'
                  : (_pieMode == 1
                  ? 'e.g. Pension:5, Tax:25, Food:40, Transport:10, Rent:12.5, Others:7.5'
                  : (_pieMode == 2
                  ? 'e.g. Pawpaw:100, Apple:x, Orange:100, Banana:115'
                  : (_pieMode == 3
                  ? 'e.g. Further Maths:2x-24, Geography:3x-18, French:x+12, History:2x+12, Biology:x'
                  : 'e.g. 30, 45, 60, 90'))),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 10),

          if (_pieMode == 0)
            slot(_p1Ctrl, 'Optional Target Category to Spotlight', 'e.g. Stocks')
          else if (_pieMode == 1)
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: slot(
                    _p1Ctrl,
                    'Optional Total Amount / Salary',
                    'e.g. 10800',
                    kb: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p2Ctrl, 'Currency (opt)', '₦'),
                ),
              ],
            )
          else if (_pieMode == 2 && _variant == 0)
              slot(
                _p1Ctrl,
                'Grand Total Quantity T',
                'e.g. 400',
                kb: const TextInputType.numberWithOptions(decimal: true),
              )
            else if (_pieMode == 2 && _variant == 1)
                Row(
                  children: [
                    Expanded(
                      child: slot(_p2Ctrl, 'Known Slice Label', 'e.g. Grade A'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: slot(
                        _p3Ctrl,
                        'Known Slice Count',
                        'e.g. 15',
                        kb: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ],
                )
              else if (_pieMode == 3)
                  Row(
                    children: [
                      Expanded(
                        child: slot(
                          _p1Ctrl,
                          'Optional Total Population T',
                          'e.g. 60',
                          kb: const TextInputType.numberWithOptions(decimal: true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: slot(_p2Ctrl, 'Target Sector (opt)', 'e.g. Further Maths'),
                      ),
                    ],
                  )
                else
                  slot(_p1Ctrl, 'Ratio of Remaining Sectors', 'e.g. 2:1 or 3:2:1'),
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
                  "🥧 Pie Chart Builder",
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
                    "Snap a photo of any printed WAEC/JAMB pie chart diagram, expenditure table, or algebraic sector problem to solve automatically!",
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
              labelText: "Pie Chart Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. On a pie chart of 60 students, Further Maths is (2x−24)°, Geography (3x−18)°, French (x+12)°, History (2x+12)°, and Biology x°. How many study Further Maths?",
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
                "Extract & Build Pie Chart",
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
            icon: const Icon(Icons.pie_chart_rounded, color: Colors.white),
            label: const Text(
              "Calculate Sector Angles & Draw Pie Chart",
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

  /// Overflow-Safe Horizontally Scrollable Pie Chart Table with Protractor
  /// Cumulative Angles — tapping any row explodes & spotlights that slice!
  Widget _buildSectorTableCard(PieChartResult res) {
    final bool showAmt = res.showAmountColumn;
    final Map<int, TableColumnWidth> colWidths = {};
    int c = 0;
    colWidths[c++] = const FixedColumnWidth(118); // Category
    colWidths[c++] = const FixedColumnWidth(88); // Input / %
    if (showAmt) colWidths[c++] = const FixedColumnWidth(96); // Count / Value
    colWidths[c++] = const FixedColumnWidth(92); // Sector Angle
    colWidths[c++] = const FixedColumnWidth(116); // Protractor Mark (Cum)
    colWidths[c++] = const FixedColumnWidth(76); // Share %

    Widget hdr(String text) {
      return Container(
        height: 44,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12.2,
            color: Colors.indigo.shade900,
          ),
        ),
      );
    }

    Widget cell(String text,
        {Color color = Colors.black87, bool bold = false}) {
      return Container(
        height: 44,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.6,
              fontWeight: bold ? FontWeight.bold : FontWeight.w600,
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
                  'Complete Sectorial Angle & Protractor Table (Tap Any Row to Explode Slice!)',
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
                columnWidths: colWidths,
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: Colors.indigo.shade100),
                    children: [
                      hdr('Sector'),
                      hdr('Given'),
                      if (showAmt) hdr('Exact Value'),
                      hdr('Angle (°)'),
                      hdr('Protractor'),
                      hdr('% Share'),
                    ],
                  ),
                  for (final s in res.sectors)
                    TableRow(
                      decoration: BoxDecoration(
                        color: _explodedSectorIndex == s.index
                            ? Colors.amber.shade100
                            : Colors.white,
                      ),
                      children: [
                        InkWell(
                          onTap: () => setState(() {
                            _explodedSectorIndex =
                            _explodedSectorIndex == s.index ? -1 : s.index;
                          }),
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Row(
                              children: [
                                Container(
                                  width: 11,
                                  height: 11,
                                  decoration: BoxDecoration(
                                    color: _PieChartBoardPainter
                                        .sliceColor(s.index),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    s.label,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.2,
                                      color: Colors.deepPurple,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        cell(s.rawInputExpr),
                        if (showAmt)
                          cell(
                            s.frequencyOrAmount != null
                                ? '${res.amountPrefix}${PieChartLogic.fmt(s.frequencyOrAmount!)}'
                                : '—',
                            color: Colors.green.shade900,
                            bold: true,
                          ),
                        cell(
                          '${PieChartLogic.fmt(s.angleDeg, maxDec: 1)}°',
                          color: Colors.deepPurple.shade900,
                          bold: true,
                        ),
                        cell(
                          '${PieChartLogic.fmt(s.startAngleDeg, maxDec: 1)}° → ${PieChartLogic.fmt(s.endAngleDeg, maxDec: 1)}°',
                          color: Colors.teal.shade900,
                        ),
                        cell('${PieChartLogic.fmt(s.percentage, maxDec: 1)}%'),
                      ],
                    ),
                  TableRow(
                    decoration: BoxDecoration(color: Colors.green.shade100),
                    children: [
                      hdr('TOTAL'),
                      cell('—'),
                      if (showAmt)
                        cell(
                          res.grandTotalAmount != null
                              ? '${res.amountPrefix}${PieChartLogic.fmt(res.grandTotalAmount!)}'
                              : '—',
                          color: Colors.green.shade900,
                          bold: true,
                        ),
                      cell('360° ✓', color: Colors.green.shade900, bold: true),
                      cell('0° → 360°', color: Colors.green.shade900, bold: true),
                      cell('100%', color: Colors.green.shade900, bold: true),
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

  Widget _buildPlaybackControlBar(PieChartResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final PieChartStep activeInfo =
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
              FilterChip(
                visualDensity: VisualDensity.compact,
                label: Text(
                  _showProtractorRim ? '360° Protractor: ON' : 'Protractor: OFF',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: _showProtractorRim
                        ? Colors.white
                        : Colors.teal.shade900,
                  ),
                ),
                selected: _showProtractorRim,
                selectedColor: Colors.teal.shade700,
                showCheckmark: false,
                onSelected: (v) => setState(() => _showProtractorRim = v),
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
                        ? '**Interactive Protractor Pie Chart Shown!** Tap any row in the Sector Table above to pop out & inspect that slice.'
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
      PieChartCanvasData cd,
      double canvasWidth,
      double canvasHeight,
      ) {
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
                  painter: _PieChartBoardPainter(
                    data: cd,
                    showProtractorRim: _showProtractorRim,
                    explodedIndex: _explodedSectorIndex,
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

    final PieChartCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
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
        if (_result!.sectors.isNotEmpty) ...[
          _buildSectorTableCard(_result!),
          const SizedBox(height: 22),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Protractor-Rim Pie Chart Board:",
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
          "2. Verified Pie Chart Angles, Counts & Sums:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((PieChartStep st) {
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
                            : '🥧 ${st.ruleUsed}',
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
          'Statistics (2): Pie Chart',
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

/// True 1:1 Uniform Circle Pie Chart Painter with an Optional 360° Protractor
/// Rim (showing cumulative degree marks from 0° clockwise/anticlockwise) and
/// interactive exploded-slice spotlighting!
class _PieChartBoardPainter extends CustomPainter {
  final PieChartCanvasData data;
  final bool showProtractorRim;
  final int explodedIndex;

  const _PieChartBoardPainter({
    required this.data,
    required this.showProtractorRim,
    required this.explodedIndex,
  });

  static const List<Color> _palette = [
    Color(0xFF5C6BC0), // Indigo
    Color(0xFF26A69A), // Teal
    Color(0xFFFFA726), // Warm Orange
    Color(0xFFEC407A), // Rose
    Color(0xFF66BB6A), // Emerald
    Color(0xFFAB47BC), // Purple
    Color(0xFF42A5F5), // Sky Blue
    Color(0xFFFF7043), // Deep Orange
    Color(0xFF8D6E63), // Warm Brown
    Color(0xFF78909C), // Blue Grey
  ];

  static Color sliceColor(int idx) => _palette[idx % _palette.length];

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 10.0,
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

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 200 || size.height < 160 || data.sectors.isEmpty) return;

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

    // 2. Strict 1:1 Circle Geometry (Left-Centre for Pie, Right Column for Legend)
    final double pieAreaW = size.width * 0.66;
    final Offset center = Offset(pieAreaW * 0.50, size.height * 0.52);
    final double radius = math.min(pieAreaW * 0.34, size.height * 0.35);

    _drawText(
      canvas,
      data.chartTitle,
      Offset(center.dx, 14),
      fontSize: 11.4,
      color: Colors.deepPurple.shade900,
    );

    // 3. Optional 360° Protractor Degree Rim (0° at top 12-o'clock, moving clockwise!)
    if (showProtractorRim) {
      final double rimR = radius + 14.0;
      canvas.drawCircle(
        center,
        rimR,
        Paint()
          ..color = Colors.teal.shade200
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );

      for (int deg = 0; deg < 360; deg += 10) {
        final double rad = (deg - 90.0) * math.pi / 180.0;
        final bool isMajor = deg % 30 == 0;
        final double tickIn = rimR - (isMajor ? 6.0 : 3.0);
        final double tickOut = rimR + (isMajor ? 4.0 : 1.5);
        canvas.drawLine(
          Offset(center.dx + tickIn * math.cos(rad),
              center.dy + tickIn * math.sin(rad)),
          Offset(center.dx + tickOut * math.cos(rad),
              center.dy + tickOut * math.sin(rad)),
          Paint()
            ..color = isMajor ? Colors.teal.shade700 : Colors.teal.shade300
            ..strokeWidth = isMajor ? 1.5 : 0.9,
        );
        if (deg % 90 == 0) {
          _drawText(
            canvas,
            '$deg°',
            Offset(
              center.dx + (rimR + 15) * math.cos(rad),
              center.dy + (rimR + 14) * math.sin(rad),
            ),
            fontSize: 9.0,
            color: Colors.teal.shade800,
          );
        }
      }
    }

    // 4. Draw Every Sector Slice (Starting at 12-o'clock = -90°, sweeping clockwise!)
    for (final s in data.sectors) {
      final double startRad = (s.startAngleDeg - 90.0) * math.pi / 180.0;
      final double sweepRad = s.angleDeg * math.pi / 180.0;
      final double midRad = startRad + sweepRad / 2.0;

      final bool isExploded = s.index == explodedIndex;
      final double popDist = isExploded ? 10.0 : 0.0;
      final Offset c = Offset(
        center.dx + popDist * math.cos(midRad),
        center.dy + popDist * math.sin(midRad),
      );
      final Rect oval = Rect.fromCircle(center: c, radius: radius);

      final Color col = sliceColor(s.index);
      canvas.drawArc(
        oval,
        startRad,
        sweepRad,
        true,
        Paint()
          ..color = col.withAlpha(isExploded ? 235 : 195)
          ..style = PaintingStyle.fill,
      );
      canvas.drawArc(
        oval,
        startRad,
        sweepRad,
        true,
        Paint()
          ..color = isExploded ? Colors.deepOrange.shade900 : Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = isExploded ? 2.6 : 1.8,
      );

      // Slice Angle Label (inside for wide slices, clean outer pill for narrow slices)
      final String sliceLbl = '${PieChartLogic.fmt(s.angleDeg, maxDec: 1)}°';
      if (s.angleDeg >= 24.0) {
        _drawText(
          canvas,
          sliceLbl,
          Offset(
            c.dx + radius * 0.60 * math.cos(midRad),
            c.dy + radius * 0.60 * math.sin(midRad),
          ),
          fontSize: 10.0,
          color: Colors.black87,
          pillBg: true,
        );
      } else {
        final double tipR = radius + (showProtractorRim ? 28.0 : 18.0);
        final Offset pEdge = Offset(
          c.dx + radius * 0.92 * math.cos(midRad),
          c.dy + radius * 0.92 * math.sin(midRad),
        );
        final Offset pOut = Offset(
          c.dx + tipR * math.cos(midRad),
          c.dy + tipR * math.sin(midRad),
        );
        canvas.drawLine(
          pEdge,
          pOut,
          Paint()
            ..color = Colors.deepPurple.shade700
            ..strokeWidth = 1.2,
        );
        _drawText(
          canvas,
          sliceLbl,
          pOut,
          fontSize: 9.2,
          color: Colors.deepPurple.shade900,
          pillBg: true,
        );
      }
    }

    // Crisp centre dot
    canvas.drawCircle(center, 3.5, Paint()..color = Colors.white);

    // 5. Right-Side Interactive Legend Panel
    final double legX = pieAreaW + 14.0;
    final double legW = size.width - legX - 12.0;
    _drawText(
      canvas,
      'Legend (Sector Angles)',
      Offset(legX + legW / 2, 22),
      fontSize: 10.6,
      color: Colors.deepPurple.shade900,
    );

    final int n = data.sectors.length;
    final double rowH = math.min(26.0, (size.height - 54.0) / math.max(n, 1));
    double curY = 42.0;

    for (final s in data.sectors) {
      final bool isExp = s.index == explodedIndex;
      final Color col = sliceColor(s.index);

      if (isExp) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(legX - 4, curY - 9, legW + 4, rowH - 2),
            const Radius.circular(6),
          ),
          Paint()..color = Colors.amber.shade100,
        );
      }

      canvas.drawCircle(Offset(legX + 6, curY), 5.5, Paint()..color = col);

      final String qtyStr = (data.showValuesInSlices && s.frequencyOrAmount != null)
          ? ' (${data.amountPrefix}${PieChartLogic.fmt(s.frequencyOrAmount!)})'
          : '';
      final String rowTxt =
          '${s.label}: ${PieChartLogic.fmt(s.angleDeg, maxDec: 1)}°$qtyStr';

      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: rowTxt,
          style: TextStyle(
            fontSize: n > 8 ? 9.2 : 10.0,
            fontWeight: isExp ? FontWeight.bold : FontWeight.w600,
            color: isExp ? Colors.deepOrange.shade900 : Colors.black87,
          ),
        ),
        maxLines: 1,
        ellipsis: '…',
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: math.max(40.0, legW - 18.0));

      tp.paint(canvas, Offset(legX + 16, curY - tp.height / 2));
      curY += rowH;
    }
  }

  @override
  bool shouldRepaint(covariant _PieChartBoardPainter oldDelegate) =>
      oldDelegate.data != data ||
          oldDelegate.showProtractorRim != showProtractorRim ||
          oldDelegate.explodedIndex != explodedIndex;
}