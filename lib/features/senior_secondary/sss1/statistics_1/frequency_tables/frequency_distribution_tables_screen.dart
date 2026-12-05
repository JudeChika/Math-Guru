import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'frequency_distribution_tables_logic.dart';
import 'frequency_distribution_tables_models.dart';

class FrequencyDisributionTablesScreen extends StatefulWidget {
  const FrequencyDisributionTablesScreen({super.key});

  @override
  State<FrequencyDisributionTablesScreen> createState() => _FrequencyDisributionTablesScreenState();
}

class _FrequencyDisributionTablesScreenState extends State<FrequencyDisributionTablesScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _tableMode = 0; // 0..4

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _labelCtrl = TextEditingController();
  final TextEditingController _dataCtrl = TextEditingController();
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();

  String _pendingTypoNote = '';
  FreqTableResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _labelCtrl.dispose();
    _dataCtrl.dispose();
    _p1Ctrl.dispose();
    _p2Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _labelCtrl.clear();
    _dataCtrl.clear();
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _pendingTypoNote = '';
  }

  void _applyPreset(FreqTablePreset p) {
    setState(() {
      _tableMode = p.tableMode;
      _labelCtrl.text = p.dataLabel;
      _dataCtrl.text = p.rawOrPairs;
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
            'Please enter a frequency table question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Statistics (1) — Frequency Tables.
      Choose tableMode:
      - tableMode 0 (Ungrouped Tally & Frequency Table from raw numbers):
        * rawOrPairs = comma-separated raw numbers (keep EVERY duplicate!).
      - tableMode 1 (Grouped Frequency Table with Class Boundaries from raw numbers):
        * rawOrPairs = comma-separated raw numbers, p1 = first lower limit (e.g. "45"), p2 = first upper limit (e.g. "49").
      - tableMode 2 (Algebraic Missing Frequency Given Total Σf):
        * rawOrPairs = "score:freqExpr" pairs (e.g. "1:20, 2:2x, 3:60, 4:40, 5:x, 6:50"), p1 = total N (e.g. "260"), p2 = optional query (e.g. ">= 4").
      - tableMode 3 (Algebraic Missing Frequency Given Mean x̄):
        * rawOrPairs = "score:freqExpr" pairs (e.g. "1:1, 2:1, 3:5, 4:3, 5:k, 6:6, 7:2, 8:2, 9:3, 10:4"), p1 = given mean (e.g. "6"), p2 = optional probability query (e.g. "< 6").
      - tableMode 4 (Pre-Built Frequency Table Analytics — Mean, Median, Mode, Pass/Fail):
        * rawOrPairs = "score:freq" pairs (e.g. "2:3, 3:1, 4:5, 5:2, 6:4"), p1 = optional pass mark (e.g. "5").
      - dataLabel: short descriptive name (e.g. "Marks", "Length (cm)", "Days Absent").

      Return ONLY valid JSON:
      {"tableMode": 3, "dataLabel": "Test Score", "rawOrPairs": "1:1, 2:1, 3:5, 4:3, 5:k, 6:6, 7:2, 8:2, 9:3, 10:4", "p1": "6", "p2": "< 6"}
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
        _tableMode =
            ((jsonMap['tableMode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _labelCtrl.text = (jsonMap['dataLabel'] ?? '').toString();
        _dataCtrl.text = (jsonMap['rawOrPairs'] ?? '').toString();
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
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Table Builder.',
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
    final res = FrequencyDisributionTablesLogic.solve(
      tableMode: _tableMode,
      dataLabel: _labelCtrl.text,
      rawOrPairs: _dataCtrl.text,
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
    String s(TextEditingController c, {String fb = '\\square'}) =>
        c.text.trim().isEmpty ? fb : MathInputSanitizer.termToLaTeX(c.text);

    switch (_tableMode) {
      case 0:
        return '\\text{Raw Data} \\longrightarrow \\text{Tally Table} \\; (\\sum f = N, \\; \\bar{x} = \\frac{\\sum fx}{\\sum f})';
      case 1:
        return '\\text{First Class: } ${s(_p1Ctrl, fb: "L_1")}\\text{–}${s(_p2Ctrl, fb: "U_1")} \\longrightarrow \\text{Boundaries } [L-0.5, \\; U+0.5]';
      case 2:
        return '\\sum f(x) = ${s(_p1Ctrl, fb: "N")} \\implies \\text{Solve Unknown } x';
      case 3:
        return '\\frac{\\sum fx}{\\sum f} = ${s(_p1Ctrl, fb: "\\bar{x}")} \\implies \\text{Solve Unknown } k';
      default:
        return '\\text{Table Analytics: } \\sum f, \\; \\bar{x} = \\frac{\\sum fx}{\\sum f}, \\; \\text{Pass } (\\ge ${s(_p1Ctrl, fb: "p")})';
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
    const presets = FrequencyDisributionTablesLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1, WAEC & JAMB Frequency Table Examples (1-Tap):",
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
                    p.tableMode == 2 || p.tableMode == 3
                        ? Icons.functions_rounded
                        : Icons.table_chart_rounded,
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
      (id: 0, title: 'Ungrouped Tally', sub: '5-Bundle Tallies\n& Mean/Median'),
      (id: 1, title: 'Grouped Table', sub: 'Class Boundaries\n& Midpoints'),
      (id: 2, title: 'Missing x (Σf)', sub: 'Solve Unknown\nFrom Total N'),
      (id: 3, title: 'Missing k (x̄)', sub: 'Solve Unknown\nFrom Mean x̄'),
      (id: 4, title: 'Table Analytics', sub: 'Pre-Built Table\nPass/Fail & x̄'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Frequency Table Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _tableMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _tableMode = m.id;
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

    final bool isPairMode = _tableMode >= 2;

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
            label: 'Live Frequency Table Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote: isPairMode
                ? 'Enter Value:Frequency pairs separated by commas, e.g. "1:20, 2:2x, 3:60" or "5:k".'
                : 'Enter raw observations separated by commas or spaces — keep EVERY repeated value!',
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _labelCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Data Label (Optional)',
              hintText: 'e.g. Marks, Die Outcome, Length (cm), Days Absent',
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
              labelText: isPairMode
                  ? 'Value : Frequency Pairs (Comma-Separated)'
                  : 'Raw Data Observations (Comma or Space Separated)',
              hintText: _tableMode == 2
                  ? 'e.g. 1:20, 2:2x, 3:60, 4:40, 5:x, 6:50'
                  : (_tableMode == 3
                  ? 'e.g. 1:1, 2:1, 3:5, 4:3, 5:k, 6:6, 7:2, 8:2, 9:3, 10:4'
                  : (_tableMode == 4
                  ? 'e.g. 2:3, 3:1, 4:5, 5:2, 6:4, 7:2, 8:3'
                  : 'e.g. 4, 1, 2, 3, 5, 5, 4, 6, 3, 3, 2, 3')),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          if (_tableMode == 1) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: slot(_p1Ctrl, 'First Lower Limit L₁', 'e.g. 45 (opt)'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p2Ctrl, 'First Upper Limit U₁', 'e.g. 49 (opt)'),
                ),
              ],
            ),
          ] else if (_tableMode == 2) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: slot(_p1Ctrl, 'Given Total Frequency N', 'e.g. 260'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    'Optional Query (e.g. >= 4)',
                    '>= 4',
                    kb: TextInputType.text,
                  ),
                ),
              ],
            ),
          ] else if (_tableMode == 3) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: slot(_p1Ctrl, 'Given Mean x̄', 'e.g. 6'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    'Optional Prob Query (e.g. < 6)',
                    '< 6',
                    kb: TextInputType.text,
                  ),
                ),
              ],
            ),
          ] else if (_tableMode == 4) ...[
            const SizedBox(height: 10),
            slot(_p1Ctrl, 'Optional Pass Mark (for Pass/Fail Split)', 'e.g. 5'),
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
                  "📋 Table Builder",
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
                    "Snap a photo of any raw data table, grouped class-interval problem, or WAEC missing-frequency (x or k) table!",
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
              labelText: "Frequency Table Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Construct a grouped frequency table using class intervals 45–49, 50–54... and state the class boundaries.",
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
                "Extract & Build Frequency Table",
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
            icon: const Icon(Icons.table_chart_rounded, color: Colors.white),
            label: const Text(
              "Build Frequency Table & Solve Step-by-Step",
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

  /// Overflow-Safe Horizontally Scrollable Frequency Table with Authentic
  /// Vector 5-Stroke Crossed Tally Bundles!
  Widget _buildFrequencyTableCard(FreqTableResult res) {
    final bool grouped = res.isGrouped;
    final bool tallies = res.showTallies;

    final Map<int, TableColumnWidth> colWidths = {};
    int cIdx = 0;
    colWidths[cIdx++] = FixedColumnWidth(grouped ? 96 : 82); // Outcome / Class
    if (grouped) {
      colWidths[cIdx++] = const FixedColumnWidth(116); // Class Boundary
      colWidths[cIdx++] = const FixedColumnWidth(84); // Midpoint x_m
    }
    if (tallies) {
      colWidths[cIdx++] = const FixedColumnWidth(150); // Authentic 5-Bundle Tallies
    }
    colWidths[cIdx++] = const FixedColumnWidth(88); // Frequency f
    colWidths[cIdx++] = const FixedColumnWidth(82); // Cum. Freq
    colWidths[cIdx++] = const FixedColumnWidth(92); // fx / f*x_m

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
              fontSize: 12.6,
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
        height: 44,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13.0,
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
                  grouped
                      ? 'Complete Grouped Frequency Table (True Boundaries, Midpoints & 5-Bundle Tallies):'
                      : (tallies
                      ? 'Complete Ungrouped Tally & Frequency Table (Authentic 5-Stroke Bundles):'
                      : 'Completed Frequency Table (Σf & Σfx Verified):'),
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
                  // Header Row
                  TableRow(
                    decoration: BoxDecoration(color: Colors.indigo.shade100),
                    children: [
                      hdr(grouped ? '\\textbf{Class}' : '\\textbf{Value } x'),
                      if (grouped) hdr('\\textbf{Boundary}'),
                      if (grouped) hdr('\\textbf{Mid } x_m'),
                      if (tallies) hdr('\\textbf{Tally (5s)}'),
                      hdr('\\textbf{Freq } f'),
                      hdr('\\textbf{Cum. } f'),
                      hdr(grouped ? '\\textbf{f} \\cdot \\textbf{x}_m' : '\\textbf{f} \\cdot \\textbf{x}'),
                    ],
                  ),
                  // Data Rows
                  for (final row in res.tableRows)
                    TableRow(
                      decoration: BoxDecoration(
                        color: row.isSolvedUnknown
                            ? Colors.amber.shade50
                            : (row.isQueryMatch
                            ? Colors.green.shade50
                            : (row.isModal
                            ? Colors.deepPurple.shade50
                            : Colors.white)),
                      ),
                      children: [
                        cell(
                          row.label,
                          color: row.isModal
                              ? Colors.deepPurple.shade900
                              : Colors.black87,
                          bold: true,
                        ),
                        if (grouped)
                          cell(
                            row.boundaryLabel,
                            color: Colors.teal.shade900,
                          ),
                        if (grouped)
                          cell(FrequencyDisributionTablesLogic.fmt(row.midpoint)),
                        if (tallies)
                          Container(
                            height: 44,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: _TallyMarksWidget(count: row.frequency),
                          ),
                        cell(
                          row.isSolvedUnknown
                              ? row.rawFreqExpr
                              : '${row.frequency}',
                          color: row.isSolvedUnknown
                              ? Colors.deepOrange.shade900
                              : (row.isModal
                              ? Colors.deepPurple.shade900
                              : Colors.black87),
                          bold: true,
                        ),
                        cell('${row.cumulativeFreq}',
                            color: Colors.blueGrey.shade700),
                        cell(
                          FrequencyDisributionTablesLogic.fmt(row.fxProduct),
                          color: Colors.indigo.shade900,
                        ),
                      ],
                    ),
                  // Total Summary Row
                  TableRow(
                    decoration: BoxDecoration(color: Colors.green.shade100),
                    children: [
                      hdr('\\textbf{Total}'),
                      if (grouped) cell('—'),
                      if (grouped) cell('—'),
                      if (tallies) cell('${res.totalFrequency} strokes', bold: true),
                      cell('\\u03A3f = ${res.totalFrequency}'
                          .replaceAll('\\u03A3', 'Σ'),
                          color: Colors.green.shade900, bold: true),
                      cell('${res.totalFrequency}',
                          color: Colors.green.shade900, bold: true),
                      cell(
                        FrequencyDisributionTablesLogic.fmt(res.sumFx),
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

  Widget _buildPlaybackControlBar(FreqTableResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final FreqTableStep activeInfo =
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
                        ? '**Complete Frequency Distribution Shown!** Tap **Step 1** or any step card below to spotlight each stage.'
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
      FreqTableCanvasData cd,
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
                  painter: _FrequencyTableVisualPainter(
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

    final FreqTableCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
    const double canvasHeight = 520.0;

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
        if (_result!.tableRows.isNotEmpty) ...[
          _buildFrequencyTableCard(_result!),
          const SizedBox(height: 22),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Frequency Distribution Board:",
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
          "2. Verified Frequency Table & Statistical Answers:",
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
        ..._result!.steps.map((FreqTableStep st) {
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
                            : '📋 ${st.ruleUsed}',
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
          'Statistics (1): Frequency Tables',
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

/// Authentic Vector 5-Stroke Crossed Tally Bundle Widget!
/// Draws 4 vertical deep-purple strokes crossed diagonally by a 5th crimson
/// stroke for every bundle of 5, plus clean spacing for remaining strokes.
class _TallyMarksWidget extends StatelessWidget {
  final int count;

  const _TallyMarksWidget({required this.count});

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return Text(
        '—',
        style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.bold),
      );
    }
    final int fullGroups = count ~/ 5;
    final int rem = count % 5;
    // Cap rendered vector width cleanly for very large frequencies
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
      // 5th diagonal slash crossing all 4 strokes!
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

/// Interactive Frequency Distribution Board Painter (Supports Ungrouped Bars,
/// Touching Grouped Boundary Bars, Algebraic Missing-x/k Spotlights & Thresholds).
class _FrequencyTableVisualPainter extends CustomPainter {
  final FreqTableCanvasData data;
  final int highlightStep;

  const _FrequencyTableVisualPainter({
    required this.data,
    required this.highlightStep,
  });

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 10.2,
        Color color = Colors.black87,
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
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 200 || size.height < 140 || data.rows.isEmpty) return;

    const double padL = 48.0, padR = 26.0, padT = 30.0, padB = 42.0;
    final double plotW = size.width - padL - padR;
    final double plotH = size.height - padT - padB;
    final double baseY = padT + plotH;

    // 1. Graph-paper gridlines
    final Paint minorGrid = Paint()
      ..color = const Color(0xFFE7F3EE)
      ..strokeWidth = 0.8;
    final Paint majorGrid = Paint()
      ..color = const Color(0xFFB7DCCE)
      ..strokeWidth = 1.2;

    final int maxF = data.rows.fold<int>(1, (m, r) => math.max(m, r.frequency));
    final int yStep = maxF <= 10
        ? 2
        : (maxF <= 25 ? 5 : (maxF <= 60 ? 10 : 20));
    final int yMax = ((maxF / yStep).ceil() * yStep).clamp(yStep, 10000);

    for (int yVal = 0; yVal <= yMax; yVal += yStep) {
      final double py = baseY - (yVal / yMax) * plotH;
      canvas.drawLine(Offset(padL, py), Offset(padL + plotW, py), majorGrid);
      _drawText(
        canvas,
        '$yVal',
        Offset(padL - 20, py),
        fontSize: 9.8,
        color: Colors.blueGrey.shade900,
      );
    }
    for (double x = padL; x <= padL + plotW; x += 28) {
      canvas.drawLine(Offset(x, padT), Offset(x, baseY), minorGrid);
    }

    // 2. Axes (mandatory zero origin on frequency axis!)
    final Paint axisP = Paint()
      ..color = Colors.blueGrey.shade800
      ..strokeWidth = 1.9;
    canvas.drawLine(Offset(padL, baseY), Offset(padL + plotW, baseY), axisP);
    canvas.drawLine(Offset(padL, padT), Offset(padL, baseY), axisP);

    _drawText(canvas, 'Freq (f)', Offset(padL - 4, padT - 13),
        fontSize: 10.4, color: Colors.deepPurple.shade900);
    _drawText(
      canvas,
      data.queryLegendText.isNotEmpty
          ? data.queryLegendText
          : (data.isGrouped
          ? 'Touching Bars on True Class Boundaries (Orange = Modal Class)'
          : 'Frequency Distribution of ${data.dataLabel} (Orange = Highlighted)'),
      Offset(padL + plotW / 2, 13),
      fontSize: 10.6,
      color: Colors.deepPurple.shade800,
    );

    final int count = data.rows.length;
    final double slotW = plotW / count;
    final double barW = data.isGrouped ? slotW : slotW * 0.66;

    final bool modalHot =
        highlightStep == -1 || data.modalHighlightSteps.contains(highlightStep);
    final bool unkHot = highlightStep == -1 ||
        data.unknownHighlightSteps.contains(highlightStep);
    final bool queryHot =
        highlightStep == -1 || data.queryHighlightSteps.contains(highlightStep);

    for (int i = 0; i < count; i++) {
      final row = data.rows[i];
      final double cx = padL + (i + 0.5) * slotW;
      final double barH = (row.frequency / yMax) * plotH;
      final Rect barR = Rect.fromLTWH(cx - barW / 2, baseY - barH, barW, barH);

      Color fillCol = Colors.teal.shade400.withAlpha(175);
      Color borderCol = Colors.teal.shade900;

      if (row.isSolvedUnknown && unkHot) {
        fillCol = Colors.deepOrange.shade400.withAlpha(205);
        borderCol = Colors.deepOrange.shade900;
      } else if (row.isQueryMatch && queryHot) {
        fillCol = Colors.green.shade500.withAlpha(195);
        borderCol = Colors.green.shade900;
      } else if (row.isModal && modalHot && data.visualKind != FreqTableVisualKind.thresholdAnalytics) {
        fillCol = Colors.amber.shade600.withAlpha(200);
        borderCol = Colors.deepOrange.shade900;
      } else if (data.visualKind == FreqTableVisualKind.thresholdAnalytics &&
          !row.isQueryMatch) {
        fillCol = Colors.blueGrey.shade200;
        borderCol = Colors.blueGrey.shade600;
      }

      canvas.drawRect(barR, Paint()..color = fillCol);
      canvas.drawRect(
        barR,
        Paint()
          ..color = borderCol
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.7,
      );

      // Frequency label directly above bar
      _drawText(
        canvas,
        '${row.frequency}',
        Offset(cx, (baseY - barH - 10).clamp(padT + 8, baseY - 10)),
        fontSize: 9.8,
        color: borderCol,
      );

      // X-axis label
      _drawText(
        canvas,
        data.isGrouped ? row.label : row.label,
        Offset(cx, baseY + 14),
        fontSize: count > 9 ? 8.8 : 9.8,
        color: Colors.black87,
      );
      if (data.isGrouped && row.boundaryLabel.isNotEmpty) {
        _drawText(
          canvas,
          row.boundaryLabel,
          Offset(cx, baseY + 28),
          fontSize: 8.0,
          color: Colors.teal.shade900,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FrequencyTableVisualPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}