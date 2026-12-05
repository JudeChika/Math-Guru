import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'base_fraction_to_base10_logic.dart';
import 'base_fraction_to_base10_models.dart';

class BaseFractionToBase10Screen extends StatefulWidget {
  const BaseFractionToBase10Screen({super.key});

  @override
  State<BaseFractionToBase10Screen> createState() =>
      _BaseFractionToBase10ScreenState();
}

class _BaseFractionToBase10ScreenState
    extends State<BaseFractionToBase10Screen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _convMode = 0; // 0: Fraction to Base 10, 1: Fractional Base-to-Base Bridge
  int _sourceBase = 2;
  int _targetBase = 4; // Used in Mode 1
  bool _useBase12TE = false;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _numberCtrl = TextEditingController();

  BaseFractionToBase10Result? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _numberCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _applyPreset(BaseFractionPreset p) {
    setState(() {
      _convMode = p.convMode;
      _numberCtrl.text = p.numberInput;
      _sourceBase = p.sourceBase;
      _targetBase = p.convMode == 1 ? p.targetBase : 4;
      _useBase12TE = p.useBase12TE;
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
            'Please enter a fractional base conversion question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Number Base Systems — Conversion of Decimal Fractions from Other Bases to Base 10 (or Base-to-Base Fractional Bridge).
      Choose convMode:
      - convMode 0: Convert fractional number in sourceBase to Base 10 (e.g. "110.101₂ to base 10", "23.14₅ to base 10").
      - convMode 1: Convert fractional number in sourceBase to another non-10 targetBase (e.g. "110.101₂ to base 4").
      - numberInput: fractional numeral with radix point "." (e.g. "110.101", "0.1101", "A2.4").
      - sourceBase: integer in [2,3,4,5,6,7,8,9,11,12,16].
      - targetBase: 10 for convMode 0, or integer in [2,3,4,5,6,7,8,9,11,12,16] for convMode 1.
      - useBase12TE: true only if base 12 uses T/E notation.

      Return ONLY valid JSON:
      {"convMode": 0, "numberInput": "110.101", "sourceBase": 2, "targetBase": 10, "useBase12TE": false}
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

      final int mode = ((jsonMap['convMode'] as num?)?.toInt() ?? 0).clamp(0, 1);
      final int srcB = (jsonMap['sourceBase'] as num?)?.toInt() ?? 2;
      final int dstB = (jsonMap['targetBase'] as num?)?.toInt() ?? 4;

      setState(() {
        _convMode = mode;
        _numberCtrl.text = (jsonMap['numberInput'] ?? '').toString();
        _sourceBase = BaseFractionToBase10Logic.supportedBases.contains(srcB)
            ? srcB
            : 2;
        _targetBase = BaseFractionToBase10Logic.supportedBases.contains(dstB)
            ? dstB
            : (_sourceBase == 4 ? 2 : 4);
        _useBase12TE = (jsonMap['useBase12TE'] as bool?) ?? false;
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please enter the fractional base number or pick a 1-tap preset below.',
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
    final res = BaseFractionToBase10Logic.solve(
      convMode: _convMode,
      numberStr: _numberCtrl.text,
      sourceBase: _sourceBase,
      targetBase: _convMode == 0 ? 10 : _targetBase,
      useBase12TE: _useBase12TE,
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
    final String raw = _numberCtrl.text.trim();
    final String numTex = raw.isEmpty
        ? '\\square.\\square'
        : MathInputSanitizer.termToLaTeX(raw.toUpperCase());
    if (_convMode == 1) {
      return '${numTex}_{$_sourceBase} \\longrightarrow (\\text{Base 10}) \\longrightarrow (\\; ? \\;)_{$_targetBase}';
    }
    return '${numTex}_{$_sourceBase} \\longrightarrow (\\; ? \\;)_{10}';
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
    const presets = BaseFractionToBase10Logic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1, WAEC & NECO Base Fraction Examples (1-Tap):",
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
                    p.convMode == 1
                        ? Icons.swap_horiz_rounded
                        : Icons.percent_rounded,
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
      (id: 0, title: 'To Base 10', sub: 'Exact Fraction &\nRecurring Decimal'),
      (id: 1, title: 'Frac Bridge', sub: 'Two-Stage\nb₁ → 10 → b₂'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Fractional Conversion Mode:"),
        const SizedBox(height: 8),
        Row(
          children: modes.map((m) {
            final bool sel = _convMode == m.id;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: m.id == 0 ? 8.0 : 0.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _convMode = m.id;
                      if (m.id == 1 && _targetBase == _sourceBase) {
                        _targetBase = _sourceBase == 4 ? 2 : 4;
                      }
                      _numberCtrl.clear();
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 10,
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
                            fontSize: 11.0,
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
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildVisualInputs() {
    final bool showBase12Toggle =
        _sourceBase == 12 || (_convMode == 1 && _targetBase == 12);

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
            label: 'Live Fractional Base Expression Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Always include a radix point "." (e.g. 110.101, 0.1101, 23.14, or A2.4).',
          ),
          const SizedBox(height: 12),

          MathSlotBox(
            controller: _numberCtrl,
            label: 'Fractional Numeral in Base $_sourceBase',
            hint: _sourceBase == 2
                ? 'e.g. 110.101 or 0.1101'
                : (_sourceBase == 16 ? 'e.g. A2.4' : 'e.g. 23.14'),
            keyboardType: TextInputType.text,
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 12),

          _buildSectionTitle("2. Choose Source Base (b₁):"),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: BaseFractionToBase10Logic.supportedBases.map((b) {
              final bool sel = _sourceBase == b;
              return ChoiceChip(
                visualDensity: VisualDensity.compact,
                label: Text(
                  'Base $b',
                  style: TextStyle(
                    fontSize: 11.4,
                    fontWeight: FontWeight.bold,
                    color: sel ? Colors.white : Colors.deepPurple,
                  ),
                ),
                selected: sel,
                selectedColor: Colors.deepPurple,
                backgroundColor: Colors.white,
                showCheckmark: false,
                onSelected: (_) => setState(() => _sourceBase = b),
              );
            }).toList(),
          ),

          if (_convMode == 1) ...[
            const SizedBox(height: 12),
            _buildSectionTitle("3. Choose Target Base (b₂):"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: BaseFractionToBase10Logic.supportedBases.map((b) {
                final bool sel = _targetBase == b;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Base $b',
                    style: TextStyle(
                      fontSize: 11.4,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.teal.shade900,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.teal.shade700,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _targetBase = b),
                );
              }).toList(),
            ),
          ],

          if (showBase12Toggle) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Base-12 Digits:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.2,
                    color: Colors.deepPurple,
                  ),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'A (10), B (11)',
                    style: TextStyle(
                      fontSize: 11.2,
                      fontWeight: FontWeight.bold,
                      color: !_useBase12TE ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: !_useBase12TE,
                  selectedColor: Colors.deepPurple,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _useBase12TE = false),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'T (10), E (11) — WAEC',
                    style: TextStyle(
                      fontSize: 11.2,
                      fontWeight: FontWeight.bold,
                      color: _useBase12TE ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _useBase12TE,
                  selectedColor: Colors.deepOrange.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _useBase12TE = true),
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
                  "🔢 Fraction Builder",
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
                    "Snap a photo or type any bicimal / base-fraction conversion question (like 110.101₂ to Base 10 or 110.101₂ to Base 4)!",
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
              labelText: "Fractional Number Base Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Convert 110.101₂ to base ten, or express 23.14₅ as a Base 10 decimal.",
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
                "Extract & Convert Step-by-Step",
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
            icon: const Icon(Icons.calculate_rounded, color: Colors.white),
            label: Text(
              _convMode == 1
                  ? "Convert Fraction via Base-10 Bridge"
                  : "Expand Negative Powers & Convert to Base 10",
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

  /// Overflow-Safe Native Flutter Radix Place-Value Table (Whole + '.' + Fraction).
  Widget _buildRadixPlaceValueTableCard(BaseFractionToBase10Result res) {
    final wCols = res.wholeColumns;
    final fCols = res.fracColumns;
    if (wCols.isEmpty || fCols.isEmpty) return const SizedBox.shrink();

    final int totalDataCols = wCols.length + 1 + fCols.length;
    final Map<int, TableColumnWidth> colWidths = {
      0: const FixedColumnWidth(108),
      for (int i = 0; i < totalDataCols; i++)
        i + 1: FixedColumnWidth(i == wCols.length ? 38 : 82),
    };

    Widget hdr(String text) => Container(
      height: 40,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 11.8,
          color: Colors.indigo.shade900,
        ),
      ),
    );

    Widget texCell(String tex, {Color color = Colors.black87, Color? bg}) =>
        Container(
          height: 40,
          color: bg,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Math.tex(
              tex,
              textStyle: TextStyle(
                fontSize: 12.6,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        );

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
                  color: Colors.indigo.shade800, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Radix-Point Place-Value Table (Positive Powers Left • Negative Powers Right):',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.4,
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
                border: TableBorder.all(color: Colors.indigo.shade100),
                columnWidths: colWidths,
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: Colors.indigo.shade100),
                    children: [
                      hdr('Power'),
                      for (final c in wCols)
                        texCell(c.powerLaTeX, color: Colors.deepPurple.shade900),
                      texCell('\\mathbf{.}',
                          color: Colors.red.shade800, bg: Colors.red.shade50),
                      for (final c in fCols)
                        texCell(c.powerLaTeX, color: Colors.deepOrange.shade900),
                    ],
                  ),
                  TableRow(
                    decoration: const BoxDecoration(color: Colors.white),
                    children: [
                      hdr('Digit'),
                      for (final c in wCols)
                        texCell(
                          c.digitValue >= 10
                              ? '${c.digitSymbol} (${c.digitValue})'
                              : c.digitSymbol,
                          color: Colors.black87,
                        ),
                      texCell('\\mathbf{.}',
                          color: Colors.red.shade800, bg: Colors.red.shade50),
                      for (final c in fCols)
                        texCell(
                          c.digitValue >= 10
                              ? '${c.digitSymbol} (${c.digitValue})'
                              : c.digitSymbol,
                          color: Colors.black87,
                        ),
                    ],
                  ),
                  TableRow(
                    decoration: BoxDecoration(color: Colors.grey.shade50),
                    children: [
                      hdr('Place Value'),
                      for (final c in wCols)
                        texCell(c.placeValueLaTeX, color: Colors.teal.shade900),
                      texCell('\\cdot',
                          color: Colors.red.shade800, bg: Colors.red.shade50),
                      for (final c in fCols)
                        texCell(c.placeValueLaTeX, color: Colors.teal.shade900),
                    ],
                  ),
                  TableRow(
                    decoration: BoxDecoration(color: Colors.green.shade50),
                    children: [
                      hdr('Exact Term'),
                      for (final c in wCols)
                        texCell(c.termFractionLaTeX,
                            color: Colors.green.shade900),
                      texCell('+',
                          color: Colors.red.shade800, bg: Colors.red.shade50),
                      for (final c in fCols)
                        texCell(c.termFractionLaTeX,
                            color: Colors.green.shade900),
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

  Widget _buildPlaybackControlBar(BaseFractionToBase10Result res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final BaseFractionToBase10Step activeInfo =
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
                        ? '**Interactive Radix-Point & Negative-Power Board Shown!** Tap **Step 1** or any step card below to spotlight whole vs. fractional powers.'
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
      BaseFractionCanvasData cd,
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
                fontSize: 12.8,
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
                  painter: _RadixPowerBoardPainter(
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

    final BaseFractionCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 720.0);
    final double canvasHeight =
    cd.visualKind == BaseFractionVisualKind.fractionalBridgeBoard
        ? 580.0
        : 490.0;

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
        if (_result!.digitKeyNote.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.teal.shade300, width: 1.4),
            ),
            child: Row(
              children: [
                Icon(Icons.key_rounded, color: Colors.teal.shade800, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _result!.digitKeyNote,
                    style: TextStyle(
                      fontSize: 12.6,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        _buildRadixPlaceValueTableCard(_result!),
        const SizedBox(height: 20),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Negative-Power Radix Board:",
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
          height: math.min(canvasHeight, 620.0),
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
          "2. Verified Exact Fraction & Decimal Answers:",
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
        ..._result!.steps.map((BaseFractionToBase10Step st) {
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
                            : '🔢 ${st.ruleUsed}',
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
          'Base Fractions to Base 10',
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

/// Interactive Radix-Point Superscript Power Board CustomPainter!
/// Displays positive powers left of the glowing crimson Radix Point `.`,
/// negative powers right of the Radix Point, and (in Mode 1) the paired
/// Stage 2 Whole-Part Division ↑ + Fraction-Part Multiplication ↓ summary!
class _RadixPowerBoardPainter extends CustomPainter {
  final BaseFractionCanvasData data;
  final int highlightStep;

  const _RadixPowerBoardPainter({
    required this.data,
    required this.highlightStep,
  });

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.2,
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
        width: tp.width + 10,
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

  void _drawRadixExpansion(
      Canvas canvas,
      Rect bounds, {
        required bool wholeHot,
        required bool radixHot,
        required bool fracHot,
      }) {
    final wCols = data.wholeColumns;
    final fCols = data.fracColumns;
    if (wCols.isEmpty || fCols.isEmpty) return;

    _drawText(
      canvas,
      'Positive Powers (≥ 0) Left of Radix Point  •  Negative Powers (−1, −2, …) Right of Radix Point',
      Offset(bounds.center.dx, bounds.top + 14),
      fontSize: 10.6,
      color: Colors.deepPurple.shade900,
    );

    final int totalTiles = wCols.length + fCols.length;
    const double padX = 16.0;
    const double dotSlotW = 28.0;
    const double gap = 7.0;
    final double usableW =
        bounds.width - padX * 2 - dotSlotW - gap * (totalTiles);
    final double tileW = math.min(68.0, usableW / math.max(totalTiles, 1));
    final double fullW =
        totalTiles * tileW + dotSlotW + gap * (totalTiles);
    double curX = bounds.center.dx - fullW / 2;

    final double tagY = bounds.top + 42.0;
    final double digitY = bounds.top + 72.0;
    final double placeY = bounds.top + 105.0;
    final double termY = bounds.top + 134.0;

    void drawColumn(RadixPlaceColumn c, double cx, bool hot) {
      final bool isNeg = c.isFractional;
      final Color tagCol = hot
          ? Colors.deepOrange.shade900
          : (isNeg ? Colors.red.shade800 : Colors.deepPurple.shade900);
      final Color tagBg = hot
          ? Colors.amber.shade200
          : (isNeg ? Colors.red.shade50 : Colors.deepPurple.shade50);

      // Superscript power tag above digit
      _drawText(
        canvas,
        isNeg ? '${c.powerIndex}' : '+${c.powerIndex}',
        Offset(cx, tagY),
        fontSize: 10.4,
        color: tagCol,
        pillBg: true,
        pillColor: tagBg,
      );

      // Digit tile
      final Rect tileR = Rect.fromCenter(
        center: Offset(cx, digitY),
        width: math.min(tileW - 2, 46.0),
        height: 30.0,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(tileR, const Radius.circular(7)),
        Paint()
          ..color = hot
              ? Colors.amber.shade50
              : (isNeg ? Colors.orange.shade50 : Colors.deepPurple.shade50),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(tileR, const Radius.circular(7)),
        Paint()
          ..color = hot
              ? Colors.deepOrange
              : (isNeg ? Colors.deepOrange.shade700 : Colors.deepPurple.shade700)
          ..style = PaintingStyle.stroke
          ..strokeWidth = hot ? 2.2 : 1.5,
      );
      _drawText(
        canvas,
        c.digitSymbol,
        tileR.center,
        fontSize: 13.0,
        color: Colors.black87,
      );

      // Place value (b^k or 1/b^k)
      _drawText(
        canvas,
        '× ${c.placeValuePlain}',
        Offset(cx, placeY),
        fontSize: 9.2,
        color: Colors.teal.shade900,
      );

      // Exact term product
      _drawText(
        canvas,
        c.termPlain,
        Offset(cx, termY),
        fontSize: 10.4,
        color: hot ? Colors.deepOrange.shade900 : Colors.green.shade900,
        pillBg: true,
        pillColor: hot ? Colors.amber.shade100 : Colors.green.shade50,
      );
    }

    // Draw Whole-Part Columns
    for (final c in wCols) {
      drawColumn(c, curX + tileW / 2, wholeHot);
      curX += tileW + gap;
    }

    // Glowing Crimson Radix Point Separator!
    final double dotCx = curX + dotSlotW / 2;
    canvas.drawLine(
      Offset(dotCx, bounds.top + 28),
      Offset(dotCx, termY + 14),
      Paint()
        ..color = radixHot ? Colors.deepOrange : Colors.red.shade200
        ..strokeWidth = radixHot ? 2.2 : 1.4,
    );
    canvas.drawCircle(
      Offset(dotCx, digitY + 4),
      radixHot ? 7.5 : 6.0,
      Paint()..color = Colors.red.shade700,
    );
    _drawText(
      canvas,
      'Radix',
      Offset(dotCx, tagY),
      fontSize: 8.6,
      color: Colors.red.shade800,
      pillBg: true,
    );
    curX += dotSlotW + gap;

    // Draw Fractional-Part Columns
    for (final c in fCols) {
      drawColumn(c, curX + tileW / 2, fracHot);
      curX += tileW + gap;
    }

    // Bottom sum bar inside panel
    _drawText(
      canvas,
      'Whole = ${data.wholeSumText}   +   Fraction = ${data.fracSumPlainText}   =   ${data.totalBase10PlainText}₁₀',
      Offset(bounds.center.dx, math.min(bounds.bottom - 14, termY + 26)),
      fontSize: 11.4,
      color: Colors.green.shade900,
      pillBg: true,
      pillColor: Colors.green.shade100,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 220 || size.height < 140) return;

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

    final bool wholeHot = highlightStep != -1 &&
        data.wholeHighlightSteps.contains(highlightStep);
    final bool radixHot = highlightStep != -1 &&
        data.radixPointHighlightSteps.contains(highlightStep);
    final bool fracHot = highlightStep != -1 &&
        data.negPowerHighlightSteps.contains(highlightStep);
    final bool stage2Hot = highlightStep != -1 &&
        data.bridgeStage2HighlightSteps.contains(highlightStep);

    if (data.visualKind == BaseFractionVisualKind.fractionalBridgeBoard) {
      final double midY = size.height * 0.56;
      _drawRadixExpansion(
        canvas,
        Rect.fromLTWH(8, 4, size.width - 16, midY - 6),
        wholeHot: wholeHot,
        radixHot: radixHot,
        fracHot: fracHot,
      );
      canvas.drawLine(
        Offset(20, midY),
        Offset(size.width - 20, midY),
        Paint()
          ..color = Colors.deepPurple.shade200
          ..strokeWidth = 1.5,
      );

      // Stage 2 Split Summary Strip (Left = Whole Ladder ↑, Right = Frac Mult ↓)
      final double midX = size.width * 0.50;
      _drawText(
        canvas,
        'Stage 2A: Divide ${data.wholeSumText} by ${data.targetBase} (↑)',
        Offset(midX * 0.50, midY + 18),
        fontSize: 10.4,
        color: stage2Hot ? Colors.deepOrange.shade900 : Colors.deepPurple.shade900,
      );
      final String ladderLine = data.bridgeLadderRows
          .map((r) => '${r.dividendText}÷${r.divisorBase}=${r.quotientText} R ${r.remainderSymbol}')
          .join('  |  ');
      _drawText(
        canvas,
        ladderLine,
        Offset(midX * 0.50, midY + 46),
        fontSize: 9.8,
        color: Colors.black87,
        pillBg: true,
        pillColor: Colors.deepPurple.shade50,
      );

      _drawText(
        canvas,
        'Stage 2B: Multiply ${data.fracSumPlainText} × ${data.targetBase} (↓)',
        Offset(midX + (size.width - midX) * 0.50, midY + 18),
        fontSize: 10.4,
        color: stage2Hot ? Colors.deepOrange.shade900 : Colors.teal.shade900,
      );
      final String multLine = data.bridgeMultRows
          .take(4)
          .map((r) => '${r.inputFracText}×${r.multiplierBase}→${r.carrySymbol}')
          .join('  |  ');
      _drawText(
        canvas,
        multLine,
        Offset(midX + (size.width - midX) * 0.50, midY + 46),
        fontSize: 9.8,
        color: Colors.black87,
        pillBg: true,
        pillColor: Colors.teal.shade50,
      );

      _drawText(
        canvas,
        'Combined Base-${data.targetBase} Result = ${data.finalTargetPlainText} (Base ${data.targetBase})',
        Offset(size.width / 2, size.height - 16),
        fontSize: 11.4,
        color: Colors.green.shade900,
        pillBg: true,
        pillColor: Colors.green.shade100,
      );
    } else {
      _drawRadixExpansion(
        canvas,
        Rect.fromLTWH(8, 8, size.width - 16, size.height - 16),
        wholeHot: wholeHot,
        radixHot: radixHot,
        fracHot: fracHot,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadixPowerBoardPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}