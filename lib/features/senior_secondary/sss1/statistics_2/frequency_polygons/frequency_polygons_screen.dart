import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'frequency_polygons_logic.dart';
import 'frequency_polygons_models.dart';

class FrequencyPolygonsScreen extends StatefulWidget {
  const FrequencyPolygonsScreen({super.key});

  @override
  State<FrequencyPolygonsScreen> createState() =>
      _FrequencyPolygonsScreenState();
}

class _FrequencyPolygonsScreenState extends State<FrequencyPolygonsScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _polyMode = 0; // 0..3
  bool _showHistogramBackdrop = true;
  bool _showCoordPins = true;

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
  FreqPolygonResult? _result;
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

  void _applyPreset(FreqPolygonPreset p) {
    setState(() {
      _polyMode = p.polyMode;
      _showHistogramBackdrop = p.showHistogramDefault;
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
            'Please enter a frequency polygon question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Statistics (2) — Frequency Polygons.
      Choose polyMode:
      - polyMode 0 (Method 1 — Histogram + Frequency Polygon Overlay):
        * dataRaw = "Lo-Hi:Freq, ..." (e.g. "0-9:5, 10-19:18, 20-29:23").
      - polyMode 1 (Method 2 — Direct Midpoint Coordinate Plotter, no histogram):
        * dataRaw = "Lo-Hi:Freq, ..." (e.g. "50-59:3, 60-69:10, 100-109:0").
      - polyMode 2 (Raw Data -> Grouped Table -> Frequency Polygon):
        * dataRaw = comma-separated raw numbers (keep EVERY duplicate!), p1 = first lower limit (e.g. "10"), p2 = first upper limit (e.g. "19").
      - polyMode 3 (Dual Frequency Polygon Comparator):
        * dataRaw = "Lo-Hi:Freq1:Freq2, ..." (e.g. "0-9:2:4, 10-19:5:8"), p1 = Series 1 name, p2 = Series 2 name.
      - xLabel, yLabel: axis titles.

      Return ONLY valid JSON:
      {"polyMode": 0, "xLabel": "Minutes", "yLabel": "Calls", "dataRaw": "0-9:5, 10-19:18, 20-29:23, 30-39:17, 40-49:14, 50-59:3", "p1": "", "p2": ""}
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
        _polyMode = ((jsonMap['polyMode'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _showHistogramBackdrop = _polyMode == 0 || _polyMode == 2;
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
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Polygon Builder.',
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
    final res = FrequencyPolygonsLogic.solve(
      polyMode: _polyMode,
      showHistogramDefault: _showHistogramBackdrop,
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
      if (res.valid) {
        _showHistogramBackdrop = res.canvasData.defaultShowHistogram;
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

    switch (_polyMode) {
      case 0:
        return '\\text{Method 1: Histogram} + \\text{Midpoints } \\left(\\frac{L+U}{2}, \\; f\\right) + \\text{Zero Anchors}';
      case 1:
        return '\\text{Method 2: Plot } (x_m, f) \\text{ Directly} \\implies \\text{Closed Polygon}';
      case 2:
        return '\\text{Raw Data} \\to \\text{Classes } ${s(_p1Ctrl, fb: "L_1")}\\text{–}${s(_p2Ctrl, fb: "U_1")} \\to \\text{Frequency Polygon}';
      default:
        return '\\text{Dual Overlay: } \\text{Series 1 (Red)} \\quad \\text{vs.} \\quad \\text{Series 2 (Blue)}';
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
    const presets = FrequencyPolygonsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Frequency Polygon Examples (1-Tap):",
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
                    p.polyMode == 3
                        ? Icons.compare_arrows_rounded
                        : Icons.timeline_rounded,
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
      (id: 0, title: 'Hist + Poly', sub: 'Method 1:\nHistogram Overlay'),
      (id: 1, title: 'Direct Coords', sub: 'Method 2:\nMidpoint Plotter'),
      (id: 2, title: 'Raw → Polygon', sub: 'Tally Table →\nClosed Polygon'),
      (id: 3, title: 'Dual Compare', sub: 'Superimpose Two\nDistributions'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Frequency Polygon Mode:"),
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
                      _showHistogramBackdrop = m.id == 0 || m.id == 2;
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
            label: 'Live Frequency Polygon Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote: _polyMode == 2
                ? 'Enter raw observations separated by commas or spaces — authentic 5-bundle tallies generated automatically!'
                : (_polyMode == 3
                ? 'Use "Lo-Hi:Freq1:Freq2" pairs (e.g. 0-9:2:4, 10-19:5:8) to overlay two distributions!'
                : 'Use "Lo-Hi:Freq" pairs (e.g. 0-9:5, 10-19:18, 20-29:23) — zero-closure anchors added automatically!'),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _xLabelCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'X-Axis Label (Optional)',
                    hintText: 'e.g. Minutes, Marks, Mass (kg)',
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
                    labelText: 'Y-Axis Label (Optional)',
                    hintText: 'e.g. Frequency, Students',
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
              labelText: _polyMode == 2
                  ? 'Raw Data Observations (Comma or Space Separated)'
                  : (_polyMode == 3
                  ? 'Dual Series (Lower-Upper : Freq1 : Freq2)'
                  : 'Grouped Table (Lower-Upper : Frequency)'),
              hintText: _polyMode == 2
                  ? 'e.g. 24, 38, 42, 15, 31, 47, 52, 36, 29, 44'
                  : (_polyMode == 3
                  ? 'e.g. 0-9:2:4, 10-19:5:8, 20-29:12:14, 30-39:15:10'
                  : 'e.g. 0-9:5, 10-19:18, 20-29:23, 30-39:17, 40-49:14, 50-59:3'),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          if (_polyMode == 2) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    'First Lower Limit L₁ (opt)',
                    'e.g. 10',
                    kb: const TextInputType.numberWithOptions(
                        signed: true, decimal: true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    'First Upper Limit U₁ (opt)',
                    'e.g. 19',
                    kb: const TextInputType.numberWithOptions(
                        signed: true, decimal: true),
                  ),
                ),
              ],
            ),
          ] else if (_polyMode == 3) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: slot(_p1Ctrl, 'Series 1 Name (Red)', 'e.g. SS1A'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p2Ctrl, 'Series 2 Name (Blue)', 'e.g. SS1B'),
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
                  "📈 Polygon Builder",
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
                    "Snap a photo of any grouped frequency table, raw marks list, or WAEC frequency polygon question to plot and solve automatically!",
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
              labelText: "Frequency Polygon Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Construct a histogram and frequency polygon for 0-9:5, 10-19:18, 20-29:23, 30-39:17, 40-49:14, 50-59:3.",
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
                "Extract & Plot Frequency Polygon",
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
            icon: const Icon(Icons.timeline_rounded, color: Colors.white),
            label: const Text(
              "Build Table & Plot Frequency Polygon",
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

  /// Overflow-Safe Horizontally Scrollable Frequency Polygon Table with
  /// Exact Midpoints, True Boundaries, Coordinates & Authentic 5-Bundle Tallies!
  Widget _buildPolygonTableCard(FreqPolygonResult res) {
    final bool dual = res.isDualSeries;
    final bool tallies = res.showTallies;

    final Map<int, TableColumnWidth> colWidths = {};
    int c = 0;
    colWidths[c++] = const FixedColumnWidth(92); // Class
    colWidths[c++] = const FixedColumnWidth(112); // True Boundary
    colWidths[c++] = const FixedColumnWidth(84); // Midpoint x_m
    if (tallies) colWidths[c++] = const FixedColumnWidth(144); // 5-Bundle Tally
    colWidths[c++] = const FixedColumnWidth(84); // Freq 1
    if (dual) {
      colWidths[c++] = const FixedColumnWidth(84); // Freq 2
    } else {
      colWidths[c++] = const FixedColumnWidth(104); // Coordinate (x_m, f)
    }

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
              fontSize: 12.2,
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
                  dual
                      ? 'Dual-Distribution Midpoint & Frequency Table (${res.series1Name} vs. ${res.series2Name}):'
                      : (tallies
                      ? 'Grouped Tally, Class Boundary & Midpoint Table (Authentic 5-Stroke Bundles):'
                      : 'Frequency Polygon Coordinate Table (True Boundaries & Exact Midpoints):'),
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
                      hdr('\\textbf{Boundary}'),
                      hdr('\\textbf{Mid } x_m'),
                      if (tallies) hdr('\\textbf{Tally (5s)}'),
                      hdr(dual
                          ? '\\textbf{${res.series1Name.replaceAll(r"$", "")}}'
                          : '\\textbf{Freq } f'),
                      if (dual)
                        hdr('\\textbf{${res.series2Name.replaceAll(r"$", "")}}')
                      else
                        hdr('\\textbf{Vertex } (x_m, f)'),
                    ],
                  ),
                  for (final b in res.bins)
                    TableRow(
                      decoration: BoxDecoration(
                        color: (!dual && b.isModal1)
                            ? Colors.amber.shade50
                            : Colors.white,
                      ),
                      children: [
                        cell(b.classLabel, bold: true),
                        cell(b.boundaryLabel, color: Colors.teal.shade900),
                        cell(
                          FrequencyPolygonsLogic.fmt(b.midpoint, maxDec: 1),
                          color: Colors.deepPurple.shade900,
                          bold: true,
                        ),
                        if (tallies)
                          Container(
                            height: 42,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: _TallyMarksWidget(
                              count: b.frequency1.round(),
                            ),
                          ),
                        cell(
                          FrequencyPolygonsLogic.fmt(b.frequency1),
                          color: b.isModal1
                              ? Colors.red.shade800
                              : Colors.black87,
                          bold: true,
                        ),
                        if (dual)
                          cell(
                            FrequencyPolygonsLogic.fmt(b.frequency2 ?? 0),
                            color: b.isModal2
                                ? Colors.indigo.shade900
                                : Colors.black87,
                            bold: true,
                          )
                        else
                          cell(
                            '(${FrequencyPolygonsLogic.fmt(b.midpoint, maxDec: 1)}, ${FrequencyPolygonsLogic.fmt(b.frequency1)})',
                            color: Colors.deepPurple,
                          ),
                      ],
                    ),
                  TableRow(
                    decoration: BoxDecoration(color: Colors.green.shade100),
                    children: [
                      hdr('\\textbf{TOTAL}'),
                      cell('—'),
                      cell('—'),
                      if (tallies)
                        cell('${FrequencyPolygonsLogic.fmt(res.totalFreq1)} strokes',
                            bold: true),
                      cell(
                        'Σf = ${FrequencyPolygonsLogic.fmt(res.totalFreq1)}',
                        color: Colors.green.shade900,
                        bold: true,
                      ),
                      if (dual)
                        cell(
                          'Σf₂ = ${FrequencyPolygonsLogic.fmt(res.totalFreq2)}',
                          color: Colors.green.shade900,
                          bold: true,
                        )
                      else
                        cell(
                          'Closed ✓',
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

  Widget _buildPlaybackControlBar(FreqPolygonResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final FreqPolygonStep activeInfo =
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
              if (!res.isDualSeries)
                FilterChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    _showHistogramBackdrop ? 'Histogram: ON' : 'Histogram: OFF',
                    style: TextStyle(
                      fontSize: 11.2,
                      fontWeight: FontWeight.bold,
                      color: _showHistogramBackdrop
                          ? Colors.white
                          : Colors.teal.shade900,
                    ),
                  ),
                  selected: _showHistogramBackdrop,
                  selectedColor: Colors.teal.shade700,
                  showCheckmark: false,
                  onSelected: (v) =>
                      setState(() => _showHistogramBackdrop = v),
                ),
              FilterChip(
                visualDensity: VisualDensity.compact,
                label: Text(
                  _showCoordPins ? 'Coords: ON' : 'Coords: OFF',
                  style: TextStyle(
                    fontSize: 11.2,
                    fontWeight: FontWeight.bold,
                    color: _showCoordPins
                        ? Colors.white
                        : Colors.deepPurple.shade900,
                  ),
                ),
                selected: _showCoordPins,
                selectedColor: Colors.deepPurple,
                showCheckmark: false,
                onSelected: (v) => setState(() => _showCoordPins = v),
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
                        ? '**Complete Closed Frequency Polygon Shown!** Toggle **Histogram: ON/OFF** to switch between Method 1 & Method 2 live!'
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
      FreqPolygonCanvasData cd,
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
                  painter: _FrequencyPolygonBoardPainter(
                    data: cd,
                    showHistogram: !cd.isDualSeries && _showHistogramBackdrop,
                    showCoords: _showCoordPins,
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

    final FreqPolygonCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 700.0);
    const double canvasHeight = 550.0;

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
        if (_result!.bins.isNotEmpty) ...[
          _buildPolygonTableCard(_result!),
          const SizedBox(height: 20),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive True-Scale Frequency Polygon Board:",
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
          "2. Verified Frequency Polygon & Statistical Summary:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight on Graph!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((FreqPolygonStep st) {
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
          'Statistics (2): Frequency Polygons',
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

/// Authentic Vector 5-Stroke Crossed Tally Bundle Widget (Mode 2: Raw → Polygon).
class _TallyMarksWidget extends StatelessWidget {
  final int count;

  const _TallyMarksWidget({required this.count});

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return Text(
        '—',
        style:
        TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.bold),
      );
    }
    final int fullGroups = count ~/ 5;
    final int rem = count % 5;
    if (count > 25) {
      return Text(
        '$fullGroups×(5-bundle)${rem > 0 ? " + $rem" : ""}',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
          color: Colors.deepPurple.shade800,
        ),
      );
    }

    final double totalW =
        fullGroups * 26.0 + (rem > 0 ? rem * 5.0 + 4.0 : 0.0) + 4.0;
    return SizedBox(
      width: totalW,
      height: 24,
      child: CustomPaint(
        painter: _TallyBundlePainter(count: count),
      ),
    );
  }
}

class _TallyBundlePainter extends CustomPainter {
  final int count;

  const _TallyBundlePainter({required this.count});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint vertP = Paint()
      ..color = Colors.deepPurple.shade800
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;
    final Paint crossP = Paint()
      ..color = Colors.red.shade700
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final int groups = count ~/ 5;
    final int rem = count % 5;
    double x = 3.0;
    const double topY = 4.0;
    const double botY = 20.0;

    for (int g = 0; g < groups; g++) {
      final double startX = x;
      for (int i = 0; i < 4; i++) {
        canvas.drawLine(Offset(x, topY), Offset(x, botY), vertP);
        x += 4.6;
      }
      final double endX = x - 4.6;
      canvas.drawLine(
        Offset(startX - 2.0, botY - 1.5),
        Offset(endX + 2.5, topY + 1.5),
        crossP,
      );
      x += 7.5;
    }

    for (int r = 0; r < rem; r++) {
      canvas.drawLine(Offset(x, topY), Offset(x, botY), vertP);
      x += 4.6;
    }
  }

  @override
  bool shouldRepaint(covariant _TallyBundlePainter oldDelegate) =>
      oldDelegate.count != count;
}

/// True-Scale Graph-Paper Painter for Closed Frequency Polygons (Method 1 with
/// Translucent Histogram Overlay, Method 2 Direct Midpoints, and Mode 3 Dual
/// Distribution Overlay).
class _FrequencyPolygonBoardPainter extends CustomPainter {
  final FreqPolygonCanvasData data;
  final bool showHistogram;
  final bool showCoords;
  final int highlightStep;

  const _FrequencyPolygonBoardPainter({
    required this.data,
    required this.showHistogram,
    required this.showCoords,
    required this.highlightStep,
  });

  void _drawDashed(Canvas canvas, Offset a, Offset b, Paint p) {
    final double d = (b - a).distance;
    if (d <= 0) return;
    final Offset dir = (b - a) / d;
    for (double t = 0; t < d; t += 6) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + 3.5, d), p);
    }
  }

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 9.8,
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

  ({double yMax, double yStep}) _niceAxisScale(double maxVal) {
    if (maxVal <= 0) return (yMax: 10.0, yStep: 2.0);
    final double rawStep = maxVal / 5.0;
    final double mag =
    math.pow(10, (math.log(rawStep) / math.ln10).floor()).toDouble();
    final double norm = rawStep / mag;
    final double niceNorm = norm <= 1.0
        ? 1.0
        : (norm <= 2.0 ? 2.0 : (norm <= 5.0 ? 5.0 : 10.0));
    final double step = niceNorm * mag;
    final double top = ((maxVal / step).ceil() * step);
    return (yMax: math.max(step, top), yStep: step);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 220 || size.height < 140 || data.series1Vertices.isEmpty) {
      return;
    }

    final Rect plotRect =
    Rect.fromLTWH(56, 34, size.width - 84, size.height - 82);

    // 1. Compute Y-axis ceiling across Series 1 (and Series 2 if dual)
    double maxF = 1.0;
    for (final v in data.series1Vertices) {
      if (v.y > maxF) maxF = v.y;
    }
    for (final v in data.series2Vertices) {
      if (v.y > maxF) maxF = v.y;
    }
    final scale = _niceAxisScale(maxF);

    // 2. Graph-paper gridlines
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

    final int ySteps = (scale.yMax / scale.yStep).round();
    for (int i = 0; i <= ySteps; i++) {
      final double yVal = i * scale.yStep;
      final double py = plotRect.bottom - (yVal / scale.yMax) * plotRect.height;
      canvas.drawLine(
          Offset(plotRect.left, py), Offset(plotRect.right, py), majorGrid);
      _drawText(
        canvas,
        FrequencyPolygonsLogic.fmt(yVal),
        Offset(plotRect.left - 22, py),
        fontSize: 9.4,
        color: Colors.blueGrey.shade900,
      );
    }

    // 3. Axes (mandatory zero origin on vertical frequency axis)
    final Paint axisP = Paint()
      ..color = Colors.blueGrey.shade900
      ..strokeWidth = 1.9;
    canvas.drawLine(plotRect.bottomLeft, plotRect.bottomRight, axisP);
    canvas.drawLine(plotRect.topLeft, plotRect.bottomLeft, axisP);

    _drawText(canvas, data.yAxisTitle, Offset(plotRect.left + 32, 14),
        fontSize: 10.0, color: Colors.deepPurple.shade900);
    _drawText(canvas, '${data.xAxisTitle} (Exact Class Midpoints)',
        Offset(plotRect.center.dx, plotRect.bottom + 34),
        fontSize: 10.0, color: Colors.deepPurple.shade900);

    // 4. Horizontal coordinate mapping across all anchors & bin boundaries
    double minX = data.series1Vertices.first.x;
    double maxX = data.series1Vertices.last.x;
    if (showHistogram && data.bins.isNotEmpty) {
      minX = math.min(minX, data.bins.first.lowerBound);
      maxX = math.max(maxX, data.bins.last.upperBound);
    }
    final double spanX = math.max(1.0, maxX - minX);
    final bool hasZigzag = minX > data.classWidth * 0.6;
    final double xPadLeft = hasZigzag ? 32.0 : 18.0;
    final double xStartPx = plotRect.left + xPadLeft;
    final double usableW = plotRect.width - xPadLeft - 18.0;

    if (hasZigzag) {
      final double y0 = plotRect.bottom;
      final Path zz = Path()
        ..moveTo(plotRect.left + 5, y0)
        ..lineTo(plotRect.left + 9, y0 - 6)
        ..lineTo(plotRect.left + 14, y0 + 6)
        ..lineTo(plotRect.left + 19, y0 - 6)
        ..lineTo(plotRect.left + 23, y0);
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

    double toX(double val) => xStartPx + ((val - minX) / spanX) * usableW;
    double toY(double fVal) =>
        plotRect.bottom - (fVal / scale.yMax) * plotRect.height;

    final bool histHot = highlightStep != -1 &&
        data.histogramHighlightSteps.contains(highlightStep);
    final bool midHot = highlightStep != -1 &&
        data.midpointHighlightSteps.contains(highlightStep);
    final bool anchorHot = highlightStep != -1 &&
        data.anchorHighlightSteps.contains(highlightStep);
    final bool polyHot = highlightStep != -1 &&
        data.polygonHighlightSteps.contains(highlightStep);

    // 5. Optional Translucent Histogram Overlay (Method 1!)
    if (showHistogram && data.bins.isNotEmpty) {
      for (final b in data.bins) {
        final double xL = toX(b.lowerBound);
        final double xR = toX(b.upperBound);
        final double yTop = toY(b.frequency1);
        final Rect r =
        Rect.fromLTWH(xL, yTop, xR - xL, plotRect.bottom - yTop);
        canvas.drawRect(
          r,
          Paint()
            ..color = (histHot ? Colors.amber.shade400 : Colors.teal.shade300)
                .withAlpha(histHot ? 92 : 68),
        );
        canvas.drawRect(
          r,
          Paint()
            ..color = histHot ? Colors.deepOrange.shade700 : Colors.teal.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = histHot ? 1.8 : 1.3,
        );
      }
    }

    // Helper to draw a closed polygon series (shading + straight lines + vertices)
    void drawPolygonSeries(
        List<PolygonVertex> verts, {
          required Color lineColor,
          required Color fillColor,
          required double labelYOffset,
        }) {
      if (verts.length < 2) return;

      final Path linePath = Path();
      final Path fillPath = Path();
      for (int i = 0; i < verts.length; i++) {
        final Offset pt = Offset(toX(verts[i].x), toY(verts[i].y));
        if (i == 0) {
          linePath.moveTo(pt.dx, pt.dy);
          fillPath.moveTo(pt.dx, plotRect.bottom);
          fillPath.lineTo(pt.dx, pt.dy);
        } else {
          linePath.lineTo(pt.dx, pt.dy);
          fillPath.lineTo(pt.dx, pt.dy);
        }
      }
      fillPath.lineTo(toX(verts.last.x), plotRect.bottom);
      fillPath.close();

      // Translucent polygon interior fill
      canvas.drawPath(fillPath, Paint()..color = fillColor);

      // Crisp straight ruler segments
      canvas.drawPath(
        linePath,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = polyHot ? 3.5 : 2.8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

      // Plot vertices & coordinate pins
      for (final v in verts) {
        final Offset pt = Offset(toX(v.x), toY(v.y));

        // Vertical dashed midpoint guide down to x-axis
        if (!v.isAnchor && !data.isDualSeries) {
          _drawDashed(
            canvas,
            pt,
            Offset(pt.dx, plotRect.bottom),
            Paint()
              ..color = Colors.deepPurple.shade200
              ..strokeWidth = 1.0,
          );
        }

        final Color dotCol = v.isAnchor
            ? (anchorHot ? Colors.deepOrange : Colors.green.shade800)
            : (v.isModal ? Colors.deepOrange.shade800 : lineColor);
        final double dotR = v.isAnchor
            ? (anchorHot ? 6.0 : 4.8)
            : (midHot || v.isModal ? 5.6 : 4.6);

        canvas.drawCircle(pt, dotR + 2.4, Paint()..color = dotCol.withAlpha(55));
        canvas.drawCircle(pt, dotR + 0.9, Paint()..color = Colors.white);
        canvas.drawCircle(pt, dotR, Paint()..color = dotCol);

        if (showCoords) {
          final double dy = v.isAnchor ? -14.0 : labelYOffset;
          _drawText(
            canvas,
            v.coordLabel,
            Offset(
              pt.dx.clamp(plotRect.left + 28, plotRect.right - 28),
              (pt.dy + dy).clamp(plotRect.top + 10, plotRect.bottom - 12),
            ),
            fontSize: verts.length > 9 ? 8.2 : 8.9,
            color: dotCol,
            pillBg: true,
          );
        }
      }
    }

    // 6. Draw Primary Polygon (Crimson Red) & Optional Secondary Polygon (Indigo Blue)
    drawPolygonSeries(
      data.series1Vertices,
      lineColor: Colors.red.shade700,
      fillColor: Colors.red.withAlpha(showHistogram ? 24 : 38),
      labelYOffset: -15.0,
    );

    if (data.isDualSeries && data.series2Vertices.isNotEmpty) {
      drawPolygonSeries(
        data.series2Vertices,
        lineColor: Colors.indigo.shade700,
        fillColor: Colors.indigo.withAlpha(32),
        labelYOffset: 16.0,
      );

      // Compact Dual Legend Pill (Top-Right inside plot header)
      final double ly = 14.0;
      double lx = plotRect.right - 170;
      canvas.drawLine(
        Offset(lx, ly),
        Offset(lx + 18, ly),
        Paint()
          ..color = Colors.red.shade700
          ..strokeWidth = 3.0,
      );
      _drawText(canvas, data.series1Name, Offset(lx + 42, ly),
          fontSize: 10.0, color: Colors.red.shade900);
      lx += 82;
      canvas.drawLine(
        Offset(lx, ly),
        Offset(lx + 18, ly),
        Paint()
          ..color = Colors.indigo.shade700
          ..strokeWidth = 3.0,
      );
      _drawText(canvas, data.series2Name, Offset(lx + 42, ly),
          fontSize: 10.0, color: Colors.indigo.shade900);
    }

    // 7. X-Axis Midpoint & Anchor Ticks
    for (final v in data.series1Vertices) {
      final double bx = toX(v.x);
      canvas.drawLine(
        Offset(bx, plotRect.bottom),
        Offset(bx, plotRect.bottom + 5),
        axisP,
      );
      _drawText(
        canvas,
        FrequencyPolygonsLogic.fmt(v.x, maxDec: 1),
        Offset(bx, plotRect.bottom + 15),
        fontSize: data.series1Vertices.length > 9 ? 8.2 : 9.2,
        color: v.isAnchor ? Colors.green.shade900 : Colors.deepPurple.shade900,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FrequencyPolygonBoardPainter oldDelegate) =>
      oldDelegate.data != data ||
          oldDelegate.showHistogram != showHistogram ||
          oldDelegate.showCoords != showCoords ||
          oldDelegate.highlightStep != highlightStep;
}