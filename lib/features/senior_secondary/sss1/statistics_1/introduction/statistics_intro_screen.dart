import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'statistics_intro_logic.dart';
import 'statistics_intro_models.dart';

class StatisticsIntroScreen extends StatefulWidget {
  const StatisticsIntroScreen({super.key});

  @override
  State<StatisticsIntroScreen> createState() => _StatisticsIntroScreenState();
}

class _StatisticsIntroScreenState extends State<StatisticsIntroScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _introMode = 0; // 0..3
  int _variant = 0;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _labelCtrl = TextEditingController();
  final TextEditingController _dataCtrl = TextEditingController();
  final TextEditingController _k1Ctrl = TextEditingController();
  final TextEditingController _k2Ctrl = TextEditingController();

  StatIntroResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _labelCtrl.dispose();
    _dataCtrl.dispose();
    _k1Ctrl.dispose();
    _k2Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _labelCtrl.clear();
    _dataCtrl.clear();
    _k1Ctrl.clear();
    _k2Ctrl.clear();
  }

  void _applyPreset(StatIntroPreset p) {
    setState(() {
      _introMode = p.introMode;
      _variant = p.variant;
      _labelCtrl.text = p.dataLabel;
      _dataCtrl.text = p.rawData;
      _k1Ctrl.text = p.k1;
      _k2Ctrl.text = p.k2;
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
            'Please enter a raw data / array question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Statistics (1) — Introduction (Raw Data, Arrays & Dot Plots).
      Choose introMode:
      - introMode 0 (Raw Data to Sorted Array): variant 0=Ascending, 1=Descending, 2=Both.
      - introMode 1 (Threshold Query / Filter on Data):
        * variant 0 = at least k (>= k), 1 = greater than k (> k), 2 = at most k (<= k),
          3 = less than k (< k), 4 = between a and b (a <= x <= b), 5 = equal to k (= k).
        * k1 = threshold k (or lower bound a), k2 = upper bound b (for variant 4).
      - introMode 2 (Dot Plot Visualizer).
      - dataLabel: short descriptive label (e.g. "Test Marks", "Shoe Sizes", "Ages").
      - rawData: comma-separated list of ALL extracted numbers (keep EVERY duplicate!).

      Return ONLY valid JSON:
      {"introMode": 0, "variant": 0, "dataLabel": "Test Marks", "rawData": "8, 9, 0, 5, 4, 3, 2, 1, 7, 4", "k1": "", "k2": ""}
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
        _introMode =
            ((jsonMap['introMode'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _variant = ((jsonMap['variant'] as num?)?.toInt() ?? 0).clamp(0, 5);
        _labelCtrl.text = (jsonMap['dataLabel'] ?? '').toString();
        _dataCtrl.text = (jsonMap['rawData'] ?? '').toString();
        _k1Ctrl.text = (jsonMap['k1'] ?? '').toString();
        _k2Ctrl.text = (jsonMap['k2'] ?? '').toString();
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Data Builder.',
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
    final res = StatisticsIntroLogic.solve(
      introMode: _introMode,
      variant: _variant,
      dataLabel: _labelCtrl.text,
      rawData: _dataCtrl.text,
      k1Raw: _k1Ctrl.text,
      k2Raw: _k2Ctrl.text,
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
    final int count = _dataCtrl.text
        .trim()
        .split(RegExp(r'[,;\s\n]+'))
        .where((t) => t.isNotEmpty)
        .length;
    String s(TextEditingController c) => c.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(c.text);

    switch (_introMode) {
      case 0:
        final String ord = _variant == 0
            ? '\\text{Ascending}'
            : (_variant == 1 ? '\\text{Descending}' : '\\text{Asc \\& Desc}');
        return '\\text{Raw Data } (N = $count) \\longrightarrow $ord \\text{ Array}';
      case 1:
        final String cond = _variant == 0
            ? 'x \\ge ${s(_k1Ctrl)}'
            : (_variant == 1
            ? 'x > ${s(_k1Ctrl)}'
            : (_variant == 2
            ? 'x \\le ${s(_k1Ctrl)}'
            : (_variant == 3
            ? 'x < ${s(_k1Ctrl)}'
            : (_variant == 4
            ? '${s(_k1Ctrl)} \\le x \\le ${s(_k2Ctrl)}'
            : 'x = ${s(_k1Ctrl)}'))));
        return '\\text{Filter } ($cond) \\text{ on } N = $count \\text{ Values}';
      case 2:
        return '\\text{Dot Plot: } N = $count \\text{ Stacked Observations}';
      default:
        return '\\textbf{Statistics Vocabulary: } \\text{Raw Data, Array, Discrete, Continuous, Range}';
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
    const presets = StatisticsIntroLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 Raw Data, Array & Dot-Plot Examples (1-Tap):",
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
                    p.introMode == 2
                        ? Icons.scatter_plot_rounded
                        : (p.introMode == 3
                        ? Icons.menu_book_rounded
                        : Icons.sort_rounded),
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
      (id: 0, title: 'Array Sorter', sub: 'Raw Data →\nAsc / Desc Array'),
      (id: 1, title: 'Array Filter', sub: 'Count ≥ k, < k\n& Percentages'),
      (id: 2, title: 'Dot Plot', sub: 'Visual Stack &\nMode Spotlight'),
      (id: 3, title: 'Data Vocab', sub: 'Discrete vs.\nContinuous Guide'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Statistics Introduction Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _introMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _introMode = m.id;
                      _variant = 0;
                      _clearFields();
                    });
                  },
                  child: Container(
                    width: 124,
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
          TextInputType kb =
          const TextInputType.numberWithOptions(signed: true, decimal: true),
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
            label: 'Live Data & Array Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Separate raw numbers with commas, spaces, or new lines — keep EVERY repeated value!',
          ),
          const SizedBox(height: 12),

          if (_introMode == 3) ...[
            const Text(
              'Tap "Open Vocabulary Explorer" below to inspect Raw Data, Arrays, Discrete vs. Continuous Data, and launch live examples with 1 tap.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.deepPurple,
              ),
            ),
          ] else ...[
            if (_introMode == 0) ...[
              _buildSectionTitle("2. Choose Sort Order:"),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: const [
                  (id: 0, l: 'Ascending (Smallest → Largest)'),
                  (id: 1, l: 'Descending (Largest → Smallest)'),
                  (id: 2, l: 'Show Both Orders'),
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
            ] else if (_introMode == 1) ...[
              _buildSectionTitle("2. Choose Threshold Query Condition:"),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: const [
                  (id: 0, l: 'At least k (≥ k)'),
                  (id: 1, l: 'Greater than k (> k)'),
                  (id: 2, l: 'At most k (≤ k)'),
                  (id: 3, l: 'Less than k (< k)'),
                  (id: 4, l: 'Between a & b'),
                  (id: 5, l: 'Exactly k (= k)'),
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
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _variant = o.id),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
            ],

            TextField(
              controller: _labelCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Data Label (Optional)',
                hintText: 'e.g. Test Marks, Shoe Sizes, Ages',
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
                labelText: 'Raw Data Values (Comma or Space Separated)',
                hintText: 'e.g. 8, 9, 0, 5, 4, 3, 2, 1, 7, 4, 6, 4',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            if (_introMode == 1) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: slot(
                      _k1Ctrl,
                      _variant == 4 ? 'Lower Bound a' : 'Target Value k',
                      'e.g. 5',
                    ),
                  ),
                  if (_variant == 4) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: slot(_k2Ctrl, 'Upper Bound b', 'e.g. 8'),
                    ),
                  ],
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
                  "📊 Data Builder",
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
                    "Snap a photo of any raw table of scores/ages or type a question like 'Arrange the marks in ascending array and find how many scored at least 5'!",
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
              labelText: "Raw Data / Array Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Arrange 8, 9, 0, 5, 4, 3, 2, 1, 7, 4 in ascending array and find the range.",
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
                "Extract & Organise Data",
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
            icon: const Icon(Icons.sort_rounded, color: Colors.white),
            label: Text(
              _introMode == 3
                  ? "Open Vocabulary Explorer"
                  : (_introMode == 2
                  ? "Generate Dot Plot & Analyse"
                  : "Organise & Solve Step-by-Step"),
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

  /// Overflow-Safe Statistical Vocabulary Table (Mode 3).
  Widget _buildVocabTableCard(StatIntroResult res) {
    Widget headerCell(String title) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Text(
          title,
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
              Icon(Icons.menu_book_rounded,
                  color: Colors.indigo.shade800, size: 21),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Data Types & Vocabulary Matrix (Tap Any Term to Launch Live Demo!)',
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
                  0: FixedColumnWidth(122),
                  1: FixedColumnWidth(240),
                  2: FixedColumnWidth(240),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: Colors.indigo.shade100),
                    children: [
                      headerCell('Term'),
                      headerCell('Clear Definition'),
                      headerCell('SS1 Classroom Example'),
                    ],
                  ),
                  for (final row in res.vocabRows)
                    TableRow(
                      decoration: const BoxDecoration(color: Colors.white),
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              _introMode = row.targetMode;
                              _variant = 0;
                              _labelCtrl.text = row.term;
                              _dataCtrl.text = row.sampleData;
                            });
                            _solveManual();
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Text(
                              row.term,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Colors.deepPurple,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            row.definition,
                            style: const TextStyle(
                              fontSize: 12.2,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            row.classroomExample,
                            style: TextStyle(
                              fontSize: 12.0,
                              color: Colors.teal.shade900,
                              fontWeight: FontWeight.w600,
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

  Widget _buildPlaybackControlBar(StatIntroResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final StatIntroStep activeInfo =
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
                        ? '**Complete Statistical Data Board Shown!** Tap **Step 1** or any step card below to highlight each stage.'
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
      StatIntroCanvasData cd,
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
                  painter: _StatisticsIntroPainter(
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

    final StatIntroCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
    final double canvasHeight = cd.sortedValues.length > 32 ? 590.0 : 540.0;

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
        if (_result!.vocabRows.isNotEmpty) ...[
          _buildVocabTableCard(_result!),
          const SizedBox(height: 22),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Data Array & Dot-Plot Board:",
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
          "2. Verified Statistical Summary Answers:",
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
        ..._result!.steps.map((StatIntroStep st) {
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
          'Statistics (1): Introduction',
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

/// Interactive Raw Data / Sorted Array Tile Board & Dot-Plot CustomPainter.
class _StatisticsIntroPainter extends CustomPainter {
  final StatIntroCanvasData data;
  final int highlightStep;

  const _StatisticsIntroPainter({
    required this.data,
    required this.highlightStep,
  });

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 10.6,
        Color color = Colors.black87,
        bool bold = true,
      }) {
    if (text.isEmpty) return;
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.bold : FontWeight.w600,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 200 || size.height < 140) return;

    // 1. Subtle Graph-Paper Grid
    final Paint gridP = Paint()
      ..color = Colors.blueGrey.shade50
      ..strokeWidth = 0.8;
    for (double x = 0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridP);
    }
    for (double y = 0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridP);
    }

    // -------------------------------------------------------------------------
    // A. DOT PLOT BOARD (MODE 2)
    // -------------------------------------------------------------------------
    if (data.visualKind == StatIntroVisualKind.dotPlotBoard) {
      final buckets = data.buckets;
      if (buckets.isEmpty) return;

      const double padL = 42.0, padR = 42.0, padT = 36.0, padB = 46.0;
      final double plotW = size.width - padL - padR;
      final double baseY = size.height - padB;
      final double usableH = baseY - padT - 18;

      // Number line axis
      final Paint axisP = Paint()
        ..color = Colors.deepPurple.shade800
        ..strokeWidth = 2.0;
      canvas.drawLine(Offset(padL - 14, baseY), Offset(size.width - padR + 14, baseY), axisP);

      _drawText(
        canvas,
        'Dot Plot of ${data.dataLabel} (1 Dot = 1 Observation • Orange = Mode)',
        Offset(size.width / 2, 16),
        fontSize: 11.2,
        color: Colors.deepPurple.shade800,
      );

      final int maxC = buckets.fold<int>(1, (m, b) => math.max(m, b.count));
      final double dotStepY = math.min(20.0, usableH / math.max(maxC, 1));
      final double dotR = math.min(7.2, math.max(3.6, dotStepY * 0.38));

      final int cols = buckets.length;
      for (int i = 0; i < cols; i++) {
        final b = buckets[i];
        final double cx = cols == 1
            ? size.width / 2
            : padL + (i / (cols - 1)) * plotW;

        // Axis tick & label
        canvas.drawLine(Offset(cx, baseY - 4), Offset(cx, baseY + 5), axisP);
        _drawText(
          canvas,
          b.label,
          Offset(cx, baseY + 18),
          fontSize: 10.6,
          color: b.isMode ? Colors.deepOrange.shade900 : Colors.deepPurple.shade900,
        );

        // Stacked glowing dots
        final Color dotCol =
        b.isMode ? Colors.deepOrange.shade700 : Colors.teal.shade700;
        for (int k = 0; k < b.count; k++) {
          final double cy = baseY - 12 - k * dotStepY;
          canvas.drawCircle(
            Offset(cx, cy),
            dotR + 1.5,
            Paint()..color = dotCol.withAlpha(42),
          );
          canvas.drawCircle(Offset(cx, cy), dotR, Paint()..color = dotCol);
        }

        // Frequency badge above column
        final double topY = baseY - 12 - (b.count - 1) * dotStepY - dotR - 11;
        _drawText(
          canvas,
          'f=${b.count}',
          Offset(cx, topY.clamp(28.0, baseY - 22)),
          fontSize: 9.6,
          color: b.isMode ? Colors.deepOrange.shade900 : Colors.indigo.shade800,
        );
      }
      return;
    }

    // -------------------------------------------------------------------------
    // B. ARRAY BOARD (MODE 0) & THRESHOLD FILTER BOARD (MODE 1)
    // -------------------------------------------------------------------------
    final bool rawHot =
        highlightStep != -1 && data.rawHighlightSteps.contains(highlightStep);
    final bool extHot = highlightStep != -1 &&
        data.extremesHighlightSteps.contains(highlightStep);
    final bool sortHot = highlightStep != -1 &&
        data.sortedHighlightSteps.contains(highlightStep);

    final bool isFilterMode =
        data.visualKind == StatIntroVisualKind.filterArrayBoard;

    void drawTileGrid({
      required String title,
      required List<double> values,
      required double topY,
      required double maxH,
      required bool highlightExtremes,
      required bool applyFilter,
      required bool colourByGroup,
      required bool borderGlow,
    }) {
      _drawText(
        canvas,
        title,
        Offset(size.width / 2, topY + 10),
        fontSize: 11.2,
        color: borderGlow ? Colors.deepOrange.shade900 : Colors.deepPurple.shade900,
      );

      final int n = values.length;
      if (n == 0) return;

      const double padX = 18.0;
      final double availW = size.width - padX * 2;
      final int perRow = n <= 12 ? n : (n <= 24 ? 12 : (n <= 40 ? 10 : 12));
      final int rows = (n / perRow).ceil();

      const double gap = 6.0;
      final double tileW = math.min(54.0, (availW - gap * (perRow - 1)) / perRow);
      final double tileH = math.min(28.0, (maxH - 26.0 - gap * (rows - 1)) / rows);
      final double gridW = perRow * tileW + (perRow - 1) * gap;
      final double startX = (size.width - gridW) / 2;
      final double startY = topY + 24.0;

      const List<Color> groupPalette = [
        Color(0xFFEDE7F6),
        Color(0xFFE0F2F1),
        Color(0xFFFFF8E1),
        Color(0xFFE3F2FD),
        Color(0xFFFCE4EC),
      ];
      int groupIdx = 0;

      for (int i = 0; i < n; i++) {
        if (i > 0 && (values[i] - values[i - 1]).abs() > 1e-9) {
          groupIdx++;
        }
        final int r = i ~/ perRow;
        final int c = i % perRow;
        final Rect rect = Rect.fromLTWH(
          startX + c * (tileW + gap),
          startY + r * (tileH + gap),
          tileW,
          tileH,
        );

        final double v = values[i];
        final bool isMin = (v - data.minVal).abs() < 1e-9;
        final bool isMax = (v - data.maxVal).abs() < 1e-9;
        final bool isMatched =
            applyFilter && data.matchedSortedIndices.contains(i);

        Color bg = Colors.white;
        Color borderCol = Colors.deepPurple.shade200;
        Color txtCol = Colors.black87;

        if (applyFilter) {
          if (isMatched) {
            bg = Colors.green.shade100;
            borderCol = Colors.green.shade700;
            txtCol = Colors.green.shade900;
          } else {
            bg = Colors.grey.shade100;
            borderCol = Colors.grey.shade300;
            txtCol = Colors.grey.shade600;
          }
        } else if (highlightExtremes && isMin) {
          bg = Colors.blue.shade100;
          borderCol = Colors.blue.shade700;
          txtCol = Colors.blue.shade900;
        } else if (highlightExtremes && isMax) {
          bg = Colors.red.shade100;
          borderCol = Colors.red.shade700;
          txtCol = Colors.red.shade900;
        } else if (colourByGroup) {
          bg = groupPalette[groupIdx % groupPalette.length];
          borderCol = borderGlow ? Colors.deepOrange : Colors.deepPurple.shade300;
        } else if (borderGlow) {
          bg = Colors.amber.shade50;
          borderCol = Colors.deepOrange;
        }

        final RRect rr = RRect.fromRectAndRadius(rect, const Radius.circular(6));
        canvas.drawRRect(rr, Paint()..color = bg);
        canvas.drawRRect(
          rr,
          Paint()
            ..color = borderCol
            ..style = PaintingStyle.stroke
            ..strokeWidth = (isMatched || (highlightExtremes && (isMin || isMax)))
                ? 2.0
                : 1.2,
        );
        _drawText(
          canvas,
          StatisticsIntroLogic.fmt(v),
          rect.center,
          fontSize: math.min(11.4, tileH * 0.46),
          color: txtCol,
        );
      }
    }

    if (isFilterMode) {
      drawTileGrid(
        title: 'Sorted Array (${data.dataLabel}) — ${data.filterBadgeText}',
        values: data.sortedValues,
        topY: 14,
        maxH: size.height - 24,
        highlightExtremes: false,
        applyFilter: true,
        colourByGroup: false,
        borderGlow: sortHot,
      );
    } else {
      // Split vertically: Top half = Raw Unsorted Data, Bottom half = Sorted Array!
      final double midY = size.height * 0.48;
      drawTileGrid(
        title: 'Raw Unsorted Data (N = ${data.rawValues.length}) — Blue = Min, Red = Max',
        values: data.rawValues,
        topY: 8,
        maxH: midY - 12,
        highlightExtremes: extHot || highlightStep == -1,
        applyFilter: false,
        colourByGroup: false,
        borderGlow: rawHot,
      );

      canvas.drawLine(
        Offset(24, midY),
        Offset(size.width - 24, midY),
        Paint()
          ..color = Colors.deepPurple.shade200
          ..strokeWidth = 1.4,
      );

      drawTileGrid(
        title:
        'Sorted ${data.isDescendingDisplay ? "Descending" : "Ascending"} Array (Colour-Grouped Identical Values)',
        values: data.sortedValues,
        topY: midY + 8,
        maxH: size.height - midY - 14,
        highlightExtremes: extHot,
        applyFilter: false,
        colourByGroup: true,
        borderGlow: sortHot,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StatisticsIntroPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}