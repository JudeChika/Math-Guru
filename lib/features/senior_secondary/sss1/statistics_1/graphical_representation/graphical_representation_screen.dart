import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'graphical_representation_logic.dart';
import 'graphical_representation_models.dart';

class GraphicalRepresentationScreen extends StatefulWidget {
  const GraphicalRepresentationScreen({super.key});

  @override
  State<GraphicalRepresentationScreen> createState() =>
      _GraphicalRepresentationScreenState();
}

class _GraphicalRepresentationScreenState
    extends State<GraphicalRepresentationScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _chartMode = 0; // 0..4
  int _variant = 0;
  bool _connectTrendLine = false;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _xLabelCtrl = TextEditingController();
  final TextEditingController _yLabelCtrl = TextEditingController();
  final TextEditingController _dataCtrl = TextEditingController();
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();

  String _pendingTypoNote = '';
  GraphRepResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _xLabelCtrl.dispose();
    _yLabelCtrl.dispose();
    _dataCtrl.dispose();
    _p1Ctrl.dispose();
    _p2Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _xLabelCtrl.clear();
    _yLabelCtrl.clear();
    _dataCtrl.clear();
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _pendingTypoNote = '';
  }

  void _applyPreset(GraphRepPreset p) {
    setState(() {
      _chartMode = p.chartMode;
      _variant = p.variant;
      _connectTrendLine = p.connectTrendLine;
      _xLabelCtrl.text = p.xLabel;
      _yLabelCtrl.text = p.yLabel;
      _dataCtrl.text = p.dataRaw;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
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
            'Please enter a line graph, bar chart, or histogram question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Statistics (1) — Graphical Representation of Data.
      Choose chartMode:
      - chartMode 0 (Line Graph): variant 0=Vertical, 1=Horizontal; connectTrendLine=true if connected trend line; dataRaw="Cat:Freq, ...".
      - chartMode 1 (Bar Chart + WAEC Read-Off): variant 0=Vertical, 1=Horizontal; dataRaw="Cat:Freq, ..."; p1=optional query1 (e.g. ">= 50"), p2=optional query2 (e.g. "35-50").
      - chartMode 2 (Equal-Width Histogram):
        * variant 0 = Pre-Grouped Table (dataRaw="Lo-Hi:Freq, ...", p1=optional query like "> 40").
        * variant 1 = Raw Data (dataRaw="45, 55, 65...", p1=first lower limit e.g. "45", p2=first upper limit e.g. "49").
      - chartMode 3 (Unequal-Width Frequency-Density Histogram): dataRaw="Lo-Hi:Freq, ..." with unequal class widths.
      - chartMode 4 (Bar Chart vs Histogram Comparator).
      - xLabel, yLabel: axis labels.

      Return ONLY valid JSON:
      {"chartMode": 1, "variant": 0, "connectTrendLine": false, "xLabel": "% Marks", "yLabel": "Students", "dataRaw": "20:20, 35:35, 40:40, 50:45, 65:25, 80:15", "p1": ">= 50", "p2": "35-50"}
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
        _chartMode =
            ((jsonMap['chartMode'] as num?)?.toInt() ?? 1).clamp(0, 4);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 1);
        _connectTrendLine = (jsonMap['connectTrendLine'] as bool?) ?? false;
        _xLabelCtrl.text = (jsonMap['xLabel'] ?? '').toString();
        _yLabelCtrl.text = (jsonMap['yLabel'] ?? '').toString();
        _dataCtrl.text = (jsonMap['dataRaw'] ?? '').toString();
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _pendingTypoNote = '';
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Graph Builder.',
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
    final res = GraphicalRepresentationLogic.solve(
      chartMode: _chartMode,
      variant: _variant,
      connectTrendLine: _connectTrendLine,
      xLabel: _xLabelCtrl.text,
      yLabel: _yLabelCtrl.text,
      dataRaw: _dataCtrl.text,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      typoNote: _pendingTypoNote,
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
    switch (_chartMode) {
      case 0:
        return '\\text{${_variant == 1 ? "Horizontal" : "Vertical"} Line Graph: Length} \\propto f \\; (\\text{Zero Origin})';
      case 1:
        return '\\text{${_variant == 1 ? "Horizontal" : "Vertical"} Bar Chart: Equal Widths \\& Equal Gaps}';
      case 2:
        return '\\text{Equal-Width Histogram: Zero Gaps on True Boundaries } [L - 0.5, \\; U + 0.5]';
      case 3:
        return '\\text{Unequal-Width Histogram: } \\text{FD} = \\frac{f}{w}, \\quad \\text{Bar Area} = w \\times \\text{FD} = f';
      default:
        return '\\textbf{Bar Chart (Gaps)} \\quad \\text{vs.} \\quad \\textbf{Histogram (Touching Boundaries)}';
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
    const presets = GraphicalRepresentationLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1, WAEC & JAMB Chart Examples (1-Tap):",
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
                    p.chartMode == 0
                        ? Icons.show_chart_rounded
                        : (p.chartMode == 4
                        ? Icons.compare_arrows_rounded
                        : Icons.bar_chart_rounded),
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
      (id: 0, title: 'Line Graph', sub: 'Vertical &\nHorizontal'),
      (id: 1, title: 'Bar Chart', sub: 'Equal Gaps &\nWAEC Read-Off'),
      (id: 2, title: 'Histogram', sub: 'Touching True\nBoundaries'),
      (id: 3, title: 'Unequal Hist', sub: 'Freq Density\nFD = f ÷ w'),
      (id: 4, title: 'Bar vs Hist', sub: 'Visual Side-by-\nSide Compare'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Graphical Representation Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _chartMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _chartMode = m.id;
                      _variant = 0;
                      _connectTrendLine = false;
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
            label: 'Live Graph-Paper Chart Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote: _chartMode <= 1
                ? 'Enter Category:Frequency pairs (e.g. White:2, Red:7, Blue:6 or 20:20, 35:35).'
                : (_chartMode == 2 || _chartMode == 3
                ? 'Enter Class:Frequency pairs (e.g. 45-49:1, 50-54:3) — true boundaries computed automatically!'
                : 'Compare Bar Charts vs. Histograms visually side-by-side!'),
          ),
          const SizedBox(height: 12),

          if (_chartMode == 4) ...[
            const Text(
              'Tap "Compare Bar Chart vs. Histogram" below to view the side-by-side visual contrast and complete 5-point WAEC exam comparison table.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.deepPurple,
              ),
            ),
          ] else ...[
            if (_chartMode == 0 || _chartMode == 1) ...[
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      _chartMode == 0
                          ? 'Vertical Line Graph'
                          : 'Vertical Bar Chart',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: _variant == 0 ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: _variant == 0,
                    selectedColor: Colors.teal.shade700,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _variant = 0),
                  ),
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      _chartMode == 0
                          ? 'Horizontal Line Graph'
                          : 'Horizontal Bar Chart',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: _variant == 1 ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: _variant == 1,
                    selectedColor: Colors.teal.shade700,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _variant = 1),
                  ),
                  if (_chartMode == 0)
                    ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        _connectTrendLine ? 'Trend Line: ON' : 'Trend Line: OFF',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: _connectTrendLine
                              ? Colors.white
                              : Colors.deepPurple,
                        ),
                      ),
                      selected: _connectTrendLine,
                      selectedColor: Colors.deepOrange.shade700,
                      showCheckmark: false,
                      onSelected: (_) =>
                          setState(() => _connectTrendLine = !_connectTrendLine),
                    ),
                ],
              ),
              const SizedBox(height: 10),
            ] else if (_chartMode == 2) ...[
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      'Pre-Grouped Table (Lo-Hi:Freq)',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: _variant == 0 ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: _variant == 0,
                    selectedColor: Colors.teal.shade700,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _variant = 0;
                      _clearFields();
                    }),
                  ),
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      'From Raw Data + Interval',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: _variant == 1 ? Colors.white : Colors.deepPurple,
                      ),
                    ),
                    selected: _variant == 1,
                    selectedColor: Colors.teal.shade700,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _variant = 1;
                      _clearFields();
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _xLabelCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Category / X-Axis Label',
                      hintText: _chartMode <= 1 ? 'e.g. Colour' : 'e.g. Length (cm)',
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _yLabelCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Frequency / Y-Axis Label',
                      hintText: _chartMode == 3
                          ? 'Freq Density (f ÷ w)'
                          : 'e.g. Frequency',
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _dataCtrl,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: (_chartMode == 2 && _variant == 1)
                    ? 'Raw Data Observations (Comma or Space Separated)'
                    : (_chartMode <= 1
                    ? 'Category : Frequency Pairs'
                    : 'Class Interval (Lo-Hi) : Frequency Pairs'),
                hintText: _chartMode <= 1
                    ? 'e.g. White:2, Red:7, Blue:6, Green:7, Yellow:8'
                    : (_chartMode == 2 && _variant == 1
                    ? 'e.g. 45, 55, 65, 60, 61, 68, 59, 54, 64, 50'
                    : (_chartMode == 3
                    ? 'e.g. 0-9:5, 10-19:8, 20-39:24, 40-69:18'
                    : 'e.g. 45-49:1, 50-54:3, 55-59:6, 60-64:7')),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            if (_chartMode == 1) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      'Optional Query 1 (e.g. >= 50)',
                      '>= 50',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      'Optional Range Query (e.g. 35-50)',
                      '35-50',
                    ),
                  ),
                ],
              ),
            ] else if (_chartMode == 2 && _variant == 0) ...[
              const SizedBox(height: 10),
              slot(
                _p1Ctrl,
                'Optional Read-Off Query (e.g. > 40 or <= 50)',
                '> 40',
              ),
            ] else if (_chartMode == 2 && _variant == 1) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _p1Ctrl,
                      'First Lower Limit L₁',
                      'e.g. 45',
                      kb: const TextInputType.numberWithOptions(
                          signed: true, decimal: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: slot(
                      _p2Ctrl,
                      'First Upper Limit U₁',
                      'e.g. 49',
                      kb: const TextInputType.numberWithOptions(
                          signed: true, decimal: true),
                    ),
                  ),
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
                  "📊 Graph Builder",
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
                    "Snap a photo of any WAEC/JAMB line graph, bar chart, or histogram question (equal or unequal widths) to plot and analyse automatically!",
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
              labelText: "Line Graph / Bar Chart / Histogram Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Draw a histogram for marks 10-19 (8), 20-29 (8), 30-39 (15), 40-49 (12), 50-59 (7) using true class boundaries.",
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
                "Extract & Plot Statistical Graph",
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
            icon: const Icon(Icons.bar_chart_rounded, color: Colors.white),
            label: Text(
              _chartMode == 4
                  ? "Compare Bar Chart vs. Histogram"
                  : "Plot True-Scale Chart & Analyse",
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

  /// Overflow-Safe Histogram Class-Boundary & Frequency-Density Table (Modes 2 & 3).
  Widget _buildHistogramDataTableCard(GraphRepResult res) {
    final bool showFD = res.showFrequencyDensityCol;
    final Map<int, TableColumnWidth> colWidths = {
      0: const FixedColumnWidth(96),
      1: const FixedColumnWidth(118),
      2: const FixedColumnWidth(72),
      3: const FixedColumnWidth(78),
      if (showFD) 4: const FixedColumnWidth(104),
      if (showFD) 5: const FixedColumnWidth(96),
    };

    Widget hdr(String tex) {
      return Container(
        height: 44,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Math.tex(
            tex,
            textStyle: TextStyle(
              fontSize: 12.4,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade900,
            ),
          ),
        ),
      );
    }

    Widget cell(String text,
        {Color color = Colors.black87, bool bold = false}) {
      return Container(
        height: 42,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.8,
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
                  showFD
                      ? 'Unequal-Width Frequency Density Table (FD = f ÷ w, Area = w × FD = f):'
                      : 'Histogram Plotting Table (True Class Boundaries & Class Widths):',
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
                      hdr('\\textbf{Class}'),
                      hdr('\\textbf{True Boundary}'),
                      hdr('\\textbf{Width } w'),
                      hdr('\\textbf{Freq } f'),
                      if (showFD) hdr('\\textbf{FD} = f/w'),
                      if (showFD) hdr('\\textbf{Area} = w\\cdot\\text{FD}'),
                    ],
                  ),
                  for (final b in res.histogramTable)
                    TableRow(
                      decoration: BoxDecoration(
                        color: b.isQueryMatch
                            ? Colors.green.shade50
                            : (b.isModal ? Colors.amber.shade50 : Colors.white),
                      ),
                      children: [
                        cell(b.classLabel, bold: true),
                        cell(b.boundaryLabel, color: Colors.teal.shade900),
                        cell(GraphicalRepresentationLogic.fmt(b.width)),
                        cell(GraphicalRepresentationLogic.fmt(b.frequency),
                            bold: true,
                            color: b.isModal
                                ? Colors.deepOrange.shade900
                                : Colors.black87),
                        if (showFD)
                          cell(
                            GraphicalRepresentationLogic.fmt(
                              b.frequencyDensity,
                              maxDec: 3,
                            ),
                            bold: true,
                            color: Colors.deepPurple.shade900,
                          ),
                        if (showFD)
                          cell(
                            GraphicalRepresentationLogic.fmt(
                              b.width * b.frequencyDensity,
                            ),
                            color: Colors.green.shade900,
                            bold: true,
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

  /// Overflow-Safe 5-Point Bar Chart vs. Histogram Exam Table (Mode 4).
  Widget _buildComparisonTableCard(GraphRepResult res) {
    Widget hdr(String text) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12.5,
            color: Colors.indigo.shade900,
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
              Icon(Icons.compare_arrows_rounded,
                  color: Colors.indigo.shade800, size: 21),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '5 Key Differences Between a Bar Chart & a Histogram (WAEC Exam Table):',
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
                  0: FixedColumnWidth(145),
                  1: FixedColumnWidth(235),
                  2: FixedColumnWidth(245),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: Colors.indigo.shade100),
                    children: [
                      hdr('Feature'),
                      hdr('Bar Chart (Discrete)'),
                      hdr('Histogram (Continuous)'),
                    ],
                  ),
                  for (final row in res.comparisonRows)
                    TableRow(
                      decoration: const BoxDecoration(color: Colors.white),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            row.feature,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            row.barChartRule,
                            style: const TextStyle(
                              fontSize: 12.2,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            row.histogramRule,
                            style: TextStyle(
                              fontSize: 12.2,
                              fontWeight: FontWeight.w600,
                              color: Colors.teal.shade900,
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

  Widget _buildPlaybackControlBar(GraphRepResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final GraphRepStep activeInfo =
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
                        ? '**Complete True-Scale Graph-Paper Chart Shown!** Tap **Step 1** or any step card below to spotlight each feature.'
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
      GraphRepCanvasData cd,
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
                  painter: _GraphicalRepresentationPainter(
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

    final GraphRepCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 700.0);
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
        if (_result!.histogramTable.isNotEmpty) ...[
          _buildHistogramDataTableCard(_result!),
          const SizedBox(height: 20),
        ],
        if (_result!.comparisonRows.isNotEmpty) ...[
          _buildComparisonTableCard(_result!),
          const SizedBox(height: 20),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive True-Scale Graph-Paper Chart:",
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
          "2. Verified Chart & Read-Off Analytics Answers:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight on Chart!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((GraphRepStep st) {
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
                            : '📊 ${st.ruleUsed}',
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
          'Graphical Representation of Data',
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

/// True-Scale Graph-Paper Painter supporting Vertical/Horizontal Line Graphs,
/// Vertical/Horizontal Bar Charts, Equal-Width Histograms (with exact class
/// boundary ticks & zigzag x-axis breaks), Unequal-Width Frequency-Density
/// Histograms (proportional widths & Bar Area = f), and the Split-Canvas
/// Bar Chart vs. Histogram Visual Comparator!
class _GraphicalRepresentationPainter extends CustomPainter {
  final GraphRepCanvasData data;
  final int highlightStep;

  const _GraphicalRepresentationPainter({
    required this.data,
    required this.highlightStep,
  });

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
        width: tp.width + 8,
        height: tp.height + 4,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(5)),
        Paint()..color = const Color.fromRGBO(255, 255, 255, 0.94),
      );
    }
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  /// Picks a clean WAEC graph-paper axis ceiling & major tick step.
  ({double yMax, double yStep}) _niceAxisScale(double maxVal) {
    if (maxVal <= 0) return (yMax: 10.0, yStep: 2.0);
    final double rawStep = maxVal / 5.0;
    final double mag = math.pow(10, (math.log(rawStep) / math.ln10).floor()).toDouble();
    final double norm = rawStep / mag;
    final double niceNorm = norm <= 1.0
        ? 1.0
        : (norm <= 2.0 ? 2.0 : (norm <= 5.0 ? 5.0 : 10.0));
    final double step = niceNorm * mag;
    final double top = ((maxVal / step).ceil() * step);
    return (yMax: math.max(step, top), yStep: step);
  }

  void _drawGraphPaperGrid(Canvas canvas, Rect plotRect, double yMax, double yStep,
      {bool drawHorizontalTicks = true}) {
    final Paint minorGrid = Paint()
      ..color = const Color(0xFFE7F3EE)
      ..strokeWidth = 0.75;
    final Paint majorGrid = Paint()
      ..color = const Color(0xFFB7DCCE)
      ..strokeWidth = 1.2;

    for (double x = plotRect.left; x <= plotRect.right + 0.5; x += 24) {
      canvas.drawLine(
          Offset(x, plotRect.top), Offset(x, plotRect.bottom), minorGrid);
    }

    if (drawHorizontalTicks) {
      final int steps = (yMax / yStep).round();
      for (int i = 0; i <= steps; i++) {
        final double val = i * yStep;
        final double py = plotRect.bottom - (val / yMax) * plotRect.height;
        canvas.drawLine(
            Offset(plotRect.left, py), Offset(plotRect.right, py), majorGrid);
        _drawText(
          canvas,
          GraphicalRepresentationLogic.fmt(val, maxDec: 2),
          Offset(plotRect.left - 22, py),
          fontSize: 9.4,
          color: Colors.blueGrey.shade900,
        );
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 220 || size.height < 140) return;

    final Paint axisP = Paint()
      ..color = Colors.blueGrey.shade900
      ..strokeWidth = 1.9;

    final bool modalHot =
        highlightStep == -1 || data.modalHighlightSteps.contains(highlightStep);
    final bool queryHot =
        highlightStep == -1 || data.queryHighlightSteps.contains(highlightStep);
    final bool boundHot = highlightStep != -1 &&
        data.boundaryHighlightSteps.contains(highlightStep);

    // =========================================================================
    // 1. BAR CHART VS. HISTOGRAM VISUAL COMPARATOR (MODE 4)
    // =========================================================================
    if (data.visualKind == GraphRepVisualKind.barVsHistogramComparator) {
      final double midX = size.width / 2;
      canvas.drawLine(
        Offset(midX, 14),
        Offset(midX, size.height - 14),
        Paint()
          ..color = Colors.deepPurple.shade100
          ..strokeWidth = 1.6,
      );

      // Left Mini Bar Chart (Equal Gaps!)
      final Rect lRect = Rect.fromLTWH(44, 42, midX - 66, size.height - 88);
      _drawGraphPaperGrid(canvas, lRect, 10, 2);
      canvas.drawLine(lRect.bottomLeft, lRect.bottomRight, axisP);
      canvas.drawLine(lRect.topLeft, lRect.bottomLeft, axisP);
      _drawText(canvas, 'Bar Chart (Discrete — Equal Gaps!)',
          Offset(lRect.center.dx, 18),
          fontSize: 11.0, color: Colors.deepPurple.shade900);

      const List<({String l, double v})> bSample = [
        (l: 'Red', v: 7),
        (l: 'Blue', v: 6),
        (l: 'Green', v: 9),
        (l: 'Gold', v: 5),
      ];
      final double slotW = lRect.width / bSample.length;
      for (int i = 0; i < bSample.length; i++) {
        final double cx = lRect.left + (i + 0.5) * slotW;
        final double bh = (bSample[i].v / 10.0) * lRect.height;
        final double bw = slotW * 0.54;
        final Rect r = Rect.fromLTWH(cx - bw / 2, lRect.bottom - bh, bw, bh);
        canvas.drawRect(r, Paint()..color = Colors.indigo.shade300);
        canvas.drawRect(
            r,
            Paint()
              ..color = Colors.indigo.shade900
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6);
        _drawText(canvas, bSample[i].l, Offset(cx, lRect.bottom + 14),
            fontSize: 9.6);
      }
      _drawText(canvas, '← Equal Gaps →',
          Offset(lRect.left + slotW, lRect.bottom - 24),
          fontSize: 9.2, color: Colors.red.shade900, pillBg: true);

      // Right Mini Histogram (Zero Gaps on True Boundaries!)
      final Rect rRect =
      Rect.fromLTWH(midX + 46, 42, size.width - midX - 68, size.height - 88);
      _drawGraphPaperGrid(canvas, rRect, 10, 2);
      canvas.drawLine(rRect.bottomLeft, rRect.bottomRight, axisP);
      canvas.drawLine(rRect.topLeft, rRect.bottomLeft, axisP);
      _drawText(canvas, 'Histogram (Continuous — ZERO Gaps!)',
          Offset(rRect.center.dx, 18),
          fontSize: 11.0, color: Colors.teal.shade900);

      const List<double> hVals = [4, 8, 9, 5];
      const List<String> hTicks = ['9.5', '19.5', '29.5', '39.5', '49.5'];
      final double hSlot = (rRect.width - 18) / hVals.length;
      final double hStart = rRect.left + 12;
      for (int i = 0; i < hVals.length; i++) {
        final double x0 = hStart + i * hSlot;
        final double bh = (hVals[i] / 10.0) * rRect.height;
        final Rect r = Rect.fromLTWH(x0, rRect.bottom - bh, hSlot, bh);
        canvas.drawRect(r, Paint()..color = Colors.teal.shade300);
        canvas.drawRect(
            r,
            Paint()
              ..color = Colors.teal.shade900
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6);
      }
      for (int i = 0; i < hTicks.length; i++) {
        _drawText(canvas, hTicks[i], Offset(hStart + i * hSlot, rRect.bottom + 14),
            fontSize: 9.0, color: Colors.teal.shade900);
      }
      _drawText(canvas, 'Touching Boundaries!',
          Offset(hStart + hSlot * 2, rRect.bottom - 24),
          fontSize: 9.2, color: Colors.teal.shade900, pillBg: true);
      return;
    }

    // =========================================================================
    // 2. HORIZONTAL LINE GRAPH & HORIZONTAL BAR CHART
    // =========================================================================
    if (data.visualKind == GraphRepVisualKind.horizontalLineGraph ||
        data.visualKind == GraphRepVisualKind.horizontalBarChart) {
      final items = data.discreteItems;
      if (items.isEmpty) return;

      final double maxF =
      items.fold<double>(1.0, (m, i) => math.max(m, i.frequency));
      final scale = _niceAxisScale(maxF);

      final Rect plotRect =
      Rect.fromLTWH(82, 32, size.width - 116, size.height - 72);
      final Paint majorGrid = Paint()
        ..color = const Color(0xFFB7DCCE)
        ..strokeWidth = 1.15;

      final int xSteps = (scale.yMax / scale.yStep).round();
      for (int i = 0; i <= xSteps; i++) {
        final double val = i * scale.yStep;
        final double px = plotRect.left + (val / scale.yMax) * plotRect.width;
        canvas.drawLine(
            Offset(px, plotRect.top), Offset(px, plotRect.bottom), majorGrid);
        _drawText(
          canvas,
          GraphicalRepresentationLogic.fmt(val),
          Offset(px, plotRect.bottom + 14),
          fontSize: 9.4,
          color: Colors.blueGrey.shade900,
        );
      }

      canvas.drawLine(plotRect.bottomLeft, plotRect.bottomRight, axisP);
      canvas.drawLine(plotRect.topLeft, plotRect.bottomLeft, axisP);
      _drawText(canvas, data.yAxisTitle,
          Offset(plotRect.center.dx, plotRect.bottom + 30),
          fontSize: 10.2, color: Colors.deepPurple.shade900);
      _drawText(canvas, data.xAxisTitle, Offset(40, plotRect.top - 12),
          fontSize: 10.2, color: Colors.deepPurple.shade900);

      final bool isBar =
          data.visualKind == GraphRepVisualKind.horizontalBarChart;
      final double slotH = plotRect.height / items.length;

      for (int i = 0; i < items.length; i++) {
        final it = items[i];
        final double cy = plotRect.top + (i + 0.5) * slotH;
        final double lenPx = (it.frequency / scale.yMax) * plotRect.width;

        Color col = Colors.teal.shade700;
        if (it.isQueryMatch && queryHot) {
          col = Colors.green.shade700;
        } else if (it.isModal && modalHot) {
          col = Colors.deepOrange.shade700;
        }

        if (isBar) {
          final double barH = math.min(28.0, slotH * 0.62);
          final Rect r =
          Rect.fromLTWH(plotRect.left, cy - barH / 2, lenPx, barH);
          canvas.drawRect(r, Paint()..color = col.withAlpha(175));
          canvas.drawRect(
            r,
            Paint()
              ..color = col
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.7,
          );
        } else {
          canvas.drawLine(
            Offset(plotRect.left, cy),
            Offset(plotRect.left + lenPx, cy),
            Paint()
              ..color = col
              ..strokeWidth = 3.6
              ..strokeCap = StrokeCap.round,
          );
          canvas.drawCircle(
              Offset(plotRect.left + lenPx, cy), 5.0, Paint()..color = col);
        }

        _drawText(canvas, it.label, Offset(plotRect.left - 38, cy),
            fontSize: 9.8, color: Colors.black87);
        _drawText(
          canvas,
          GraphicalRepresentationLogic.fmt(it.frequency),
          Offset(plotRect.left + lenPx + 15, cy),
          fontSize: 9.8,
          color: col,
        );
      }
      return;
    }

    // =========================================================================
    // 3. VERTICAL LINE GRAPH & VERTICAL BAR CHART
    // =========================================================================
    if (data.visualKind == GraphRepVisualKind.verticalLineGraph ||
        data.visualKind == GraphRepVisualKind.verticalBarChart) {
      final items = data.discreteItems;
      if (items.isEmpty) return;

      final double maxF =
      items.fold<double>(1.0, (m, i) => math.max(m, i.frequency));
      final scale = _niceAxisScale(maxF);

      final Rect plotRect =
      Rect.fromLTWH(56, 32, size.width - 82, size.height - 76);
      _drawGraphPaperGrid(canvas, plotRect, scale.yMax, scale.yStep);
      canvas.drawLine(plotRect.bottomLeft, plotRect.bottomRight, axisP);
      canvas.drawLine(plotRect.topLeft, plotRect.bottomLeft, axisP);

      _drawText(canvas, data.yAxisTitle, Offset(plotRect.left + 20, 14),
          fontSize: 10.2, color: Colors.deepPurple.shade900);
      _drawText(
        canvas,
        data.queryLegendText.isNotEmpty ? data.queryLegendText : data.xAxisTitle,
        Offset(plotRect.center.dx, plotRect.bottom + 32),
        fontSize: 10.2,
        color: data.queryLegendText.isNotEmpty
            ? Colors.green.shade900
            : Colors.deepPurple.shade900,
      );

      final bool isBar = data.visualKind == GraphRepVisualKind.verticalBarChart;
      final double slotW = plotRect.width / items.length;
      final List<Offset> tipPts = [];

      for (int i = 0; i < items.length; i++) {
        final it = items[i];
        final double cx = plotRect.left + (i + 0.5) * slotW;
        final double hPx = (it.frequency / scale.yMax) * plotRect.height;
        final Offset tip = Offset(cx, plotRect.bottom - hPx);
        tipPts.add(tip);

        Color col = Colors.teal.shade700;
        if (it.isQueryMatch && queryHot) {
          col = Colors.green.shade700;
        } else if (it.isModal && modalHot && data.queryLegendText.isEmpty) {
          col = Colors.deepOrange.shade700;
        }

        if (isBar) {
          final double barW = math.min(54.0, slotW * 0.60);
          final Rect r = Rect.fromLTWH(cx - barW / 2, tip.dy, barW, hPx);
          canvas.drawRect(r, Paint()..color = col.withAlpha(175));
          canvas.drawRect(
            r,
            Paint()
              ..color = col
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.8,
          );
        } else {
          canvas.drawLine(
            Offset(cx, plotRect.bottom),
            tip,
            Paint()
              ..color = col
              ..strokeWidth = 3.8
              ..strokeCap = StrokeCap.round,
          );
          canvas.drawCircle(tip, 5.2, Paint()..color = col);
        }

        _drawText(
          canvas,
          GraphicalRepresentationLogic.fmt(it.frequency),
          Offset(cx, (tip.dy - 11).clamp(plotRect.top + 8, plotRect.bottom - 10)),
          fontSize: 9.8,
          color: col,
        );
        _drawText(
          canvas,
          it.label,
          Offset(cx, plotRect.bottom + 14),
          fontSize: items.length > 8 ? 8.8 : 9.8,
          color: Colors.black87,
        );
      }

      if (!isBar && data.connectTrendLine && tipPts.length >= 2) {
        final Path trend = Path()..moveTo(tipPts.first.dx, tipPts.first.dy);
        for (int i = 1; i < tipPts.length; i++) {
          trend.lineTo(tipPts[i].dx, tipPts[i].dy);
        }
        canvas.drawPath(
          trend,
          Paint()
            ..color = Colors.red.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
      }
      return;
    }

    // =========================================================================
    // 4. EQUAL-WIDTH HISTOGRAM & UNEQUAL-WIDTH FREQUENCY-DENSITY HISTOGRAM
    // =========================================================================
    final bins = data.histogramBins;
    if (bins.isEmpty) return;

    final bool isUnequal =
        data.visualKind == GraphRepVisualKind.unequalHistogram;
    final double maxYVal = bins.fold<double>(
      0.1,
          (m, b) => math.max(m, isUnequal ? b.frequencyDensity : b.frequency),
    );
    final scale = _niceAxisScale(maxYVal);

    final Rect plotRect =
    Rect.fromLTWH(58, 32, size.width - 84, size.height - 78);
    _drawGraphPaperGrid(canvas, plotRect, scale.yMax, scale.yStep);
    canvas.drawLine(plotRect.bottomLeft, plotRect.bottomRight, axisP);
    canvas.drawLine(plotRect.topLeft, plotRect.bottomLeft, axisP);

    _drawText(canvas, data.yAxisTitle, Offset(plotRect.left + 44, 14),
        fontSize: 10.0, color: Colors.deepPurple.shade900);
    _drawText(
      canvas,
      data.queryLegendText.isNotEmpty ? data.queryLegendText : data.xAxisTitle,
      Offset(plotRect.center.dx, plotRect.bottom + 34),
      fontSize: 10.0,
      color: data.queryLegendText.isNotEmpty
          ? Colors.green.shade900
          : Colors.deepPurple.shade900,
    );

    final double minB = bins.first.lowerBound;
    final double maxB = bins.last.upperBound;
    final double spanB = math.max(1.0, maxB - minB);
    final bool hasScaleBreak = minB > 0.5;
    final double xStartPx = plotRect.left + (hasScaleBreak ? 26.0 : 0.0);
    final double usableW = plotRect.right - xStartPx - 12.0;

    // Draw crisp zigzag scale break on x-axis when first boundary > 0!
    if (hasScaleBreak) {
      final double y0 = plotRect.bottom;
      final Path zz = Path()
        ..moveTo(plotRect.left + 6, y0)
        ..lineTo(plotRect.left + 10, y0 - 6)
        ..lineTo(plotRect.left + 15, y0 + 6)
        ..lineTo(plotRect.left + 20, y0 - 6)
        ..lineTo(plotRect.left + 24, y0);
      canvas.drawPath(
        zz,
        Paint()
          ..color = Colors.red.shade700
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      _drawText(canvas, '0', Offset(plotRect.left - 8, y0 + 13),
          fontSize: 9.2, color: Colors.blueGrey.shade900);
    }

    double toX(double boundaryVal) =>
        xStartPx + ((boundaryVal - minB) / spanB) * usableW;

    for (final b in bins) {
      final double xL = toX(b.lowerBound);
      final double xR = toX(b.upperBound);
      final double valY = isUnequal ? b.frequencyDensity : b.frequency;
      final double hPx = (valY / scale.yMax) * plotRect.height;
      final Rect barR = Rect.fromLTWH(xL, plotRect.bottom - hPx, xR - xL, hPx);

      Color fillCol = Colors.teal.shade400.withAlpha(170);
      Color borderCol = Colors.teal.shade900;

      if (b.isQueryMatch && queryHot) {
        fillCol = Colors.green.shade500.withAlpha(195);
        borderCol = Colors.green.shade900;
      } else if (b.isModal && modalHot && data.queryLegendText.isEmpty) {
        fillCol = Colors.amber.shade600.withAlpha(200);
        borderCol = Colors.deepOrange.shade900;
      }

      canvas.drawRect(barR, Paint()..color = fillCol);
      canvas.drawRect(
        barR,
        Paint()
          ..color = boundHot ? Colors.deepOrange : borderCol
          ..style = PaintingStyle.stroke
          ..strokeWidth = boundHot ? 2.4 : 1.7,
      );

      // Value badge above bar
      _drawText(
        canvas,
        isUnequal
            ? 'FD=${GraphicalRepresentationLogic.fmt(b.frequencyDensity, maxDec: 2)}'
            : GraphicalRepresentationLogic.fmt(b.frequency),
        Offset(barR.center.dx,
            (barR.top - 10).clamp(plotRect.top + 8, plotRect.bottom - 10)),
        fontSize: 9.2,
        color: borderCol,
      );

      // Inside bar for Unequal-Width Histogram: show Area = f!
      if (isUnequal && hPx > 26 && (xR - xL) > 36) {
        _drawText(
          canvas,
          'f=${GraphicalRepresentationLogic.fmt(b.frequency)}',
          barR.center,
          fontSize: 9.6,
          color: Colors.black87,
          pillBg: true,
        );
      }
    }

    // Draw exact True Class Boundary ticks strictly at bar edges!
    final Set<double> boundaryTicks = {
      for (final b in bins) b.lowerBound,
      bins.last.upperBound,
    };
    final List<double> sortedTicks = boundaryTicks.toList()..sort();
    for (int i = 0; i < sortedTicks.length; i++) {
      final double bx = toX(sortedTicks[i]);
      canvas.drawLine(
        Offset(bx, plotRect.bottom),
        Offset(bx, plotRect.bottom + 5),
        axisP,
      );
      _drawText(
        canvas,
        GraphicalRepresentationLogic.fmt(sortedTicks[i], maxDec: 1),
        Offset(bx, plotRect.bottom + 15),
        fontSize: sortedTicks.length > 9 ? 8.2 : 9.2,
        color: boundHot ? Colors.deepOrange.shade900 : Colors.teal.shade900,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GraphicalRepresentationPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}