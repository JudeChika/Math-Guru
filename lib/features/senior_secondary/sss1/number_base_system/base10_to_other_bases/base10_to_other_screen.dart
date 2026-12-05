import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'base10_to_other_logic.dart';
import 'base10_to_other_models.dart';

class Base10ToOtherScreen extends StatefulWidget {
  const Base10ToOtherScreen({super.key});

  @override
  State<Base10ToOtherScreen> createState() => _Base10ToOtherScreenState();
}

class _Base10ToOtherScreenState extends State<Base10ToOtherScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _convMode = 0; // 0: Whole Numbers, 1: Decimals & Fractions, 2: Multi-Base Compare
  int _targetBase = 2;
  bool _useBase12TE = false; // Base-12 toggle: A,B vs T,E

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _numberCtrl = TextEditingController();

  Base10ConversionResult? _result;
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

  void _applyPreset(Base10ToOtherPreset p) {
    setState(() {
      _convMode = p.convMode;
      _numberCtrl.text = p.decimalInput;
      _targetBase = p.targetBase;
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
            'Please enter a Base 10 conversion question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Number Base Systems — Converting Base 10 to Other Bases.
      Extract:
      - convMode: 0 for whole number (e.g. 45), 1 for decimal or fraction (e.g. 13.625, 5.3, 5/8, 25 3/4), 2 for multi-base comparison.
      - decimalInput: clean Base 10 number string (e.g. "45", "13.625", "5/8").
      - targetBase: integer from [2, 3, 4, 5, 6, 7, 8, 9, 11, 12, 16] (default 2).
      - useBase12TE: true only if targetBase == 12 and user asks for T/E notation.

      Return ONLY valid JSON:
      {"convMode": 0, "decimalInput": "139", "targetBase": 5, "useBase12TE": false}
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

      final int rawBase = (jsonMap['targetBase'] as num?)?.toInt() ?? 2;
      setState(() {
        _convMode = ((jsonMap['convMode'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _numberCtrl.text = (jsonMap['decimalInput'] ?? '').toString();
        _targetBase = Base10ToOtherLogic.supportedBases.contains(rawBase)
            ? rawBase
            : 2;
        _useBase12TE = (jsonMap['useBase12TE'] as bool?) ?? false;
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please enter the Base 10 number or pick a 1-tap preset below.',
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
    final res = Base10ToOtherLogic.solve(
      convMode: _convMode,
      decimalInput: _numberCtrl.text,
      targetBase: _targetBase,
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
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(raw);
    if (_convMode == 2) {
      return '${numTex}_{10} \\longrightarrow (\\text{Base 2, 5, 8, 12 \\& 16})';
    }
    return '${numTex}_{10} \\longrightarrow (\\; ? \\;)_{$_targetBase}';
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
    const presets = Base10ToOtherLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Base-10 Conversion Examples (1-Tap):",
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
                    p.convMode == 2
                        ? Icons.compare_arrows_rounded
                        : Icons.calculate_rounded,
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
      (id: 0, title: 'Whole Number', sub: 'Vertical Division\nLadder (↑)'),
      (id: 1, title: 'Decimal / Frac', sub: 'Exact Cycles &\nNeg-Power Check'),
      (id: 2, title: 'Multi-Base', sub: 'Compare Bases\n2, 5, 8, 12 & 16'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Base-10 Conversion Mode:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _convMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _convMode = m.id;
                      _numberCtrl.clear();
                    });
                  },
                  child: Container(
                    width: 132,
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
            label: 'Live Conversion Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote: _convMode == 1
                ? 'Accepts decimals (13.625, 5.3), fractions (5/8), or mixed fractions (25 3/4).'
                : 'Whole numbers divide down to terminal 0 — read remainders bottom-to-top (↑)!',
          ),
          const SizedBox(height: 12),

          MathSlotBox(
            controller: _numberCtrl,
            label: _convMode == 1
                ? 'Base 10 Decimal or Fraction'
                : 'Base 10 Whole Number',
            hint: _convMode == 1
                ? 'e.g. 13.625, 5.3, or 5/8'
                : 'e.g. 45, 139, or 427',
            keyboardType: _convMode == 1
                ? TextInputType.text
                : TextInputType.number,
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 12),

          if (_convMode != 2) ...[
            _buildSectionTitle("2. Choose Target Base:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: Base10ToOtherLogic.supportedBases.map((b) {
                final bool sel = _targetBase == b;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Base $b',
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
                  onSelected: (_) => setState(() => _targetBase = b),
                );
              }).toList(),
            ),
          ],

          // Base-12 Notation Toggle (A, B vs. T, E)
          if (_targetBase == 12 || _convMode == 2) ...[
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
                  "🔢 Base Builder",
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
                    "Snap a photo or type any WAEC/SS1 Base 10 conversion question (whole numbers, decimals, or fractions like 13.625₁₀ to Base 2)!",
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
              labelText: "Base 10 to Other Bases Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Convert 139 in base ten to base five, or convert 13.625₁₀ to binary.",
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
              _convMode == 2
                  ? "Compare Across All Bases"
                  : "Convert & Draw Vertical Ladder",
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

  /// Overflow-Safe Native Flutter Table for Multi-Base Comparator (Mode 2) OR
  /// Detailed Division/Multiplication Step Table (Modes 0 & 1).
  Widget _buildOverflowSafeDataTable(Base10ConversionResult res) {
    Widget hdr(String text) => Container(
      height: 42,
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

    Widget cell(String text,
        {Color color = Colors.black87, bool bold = false}) =>
        Container(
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

    if (res.multiBaseRows.isNotEmpty) {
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
                    color: Colors.indigo.shade800, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Multi-Base Comparison Table (Tap Any Base Row to Switch Live Ladder!)',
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
                  border: TableBorder.all(color: Colors.indigo.shade100),
                  columnWidths: const {
                    0: FixedColumnWidth(135),
                    1: FixedColumnWidth(155),
                    2: FixedColumnWidth(72),
                    3: FixedColumnWidth(155),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(color: Colors.indigo.shade100),
                      children: [
                        hdr('Base System'),
                        hdr('Converted Value'),
                        hdr('Digits'),
                        hdr('Digit Set'),
                      ],
                    ),
                    for (final r in res.multiBaseRows)
                      TableRow(
                        decoration: BoxDecoration(
                          color: r.base == res.canvasData.targetBase
                              ? Colors.amber.shade100
                              : Colors.white,
                        ),
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() => _targetBase = r.base);
                              _solveManual();
                            },
                            child: cell(
                              r.baseName,
                              color: Colors.deepPurple,
                              bold: true,
                            ),
                          ),
                          Container(
                            height: 42,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Math.tex(
                                r.resultLaTeX,
                                textStyle: TextStyle(
                                  fontSize: 13.6,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade900,
                                ),
                              ),
                            ),
                          ),
                          cell('${r.digitCount}'),
                          cell(r.digitKeyNote, color: Colors.blueGrey.shade800),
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

    if (res.fractionRows.isNotEmpty) {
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
                    'Fractional Repeated-Multiplication Table (Read Carries Top → Bottom ↓):',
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
                  border: TableBorder.all(color: Colors.indigo.shade100),
                  columnWidths: const {
                    0: FixedColumnWidth(56),
                    1: FixedColumnWidth(114),
                    2: FixedColumnWidth(88),
                    3: FixedColumnWidth(96),
                    4: FixedColumnWidth(104),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(color: Colors.indigo.shade100),
                      children: [
                        hdr('Step'),
                        hdr('Fraction × b'),
                        hdr('Product'),
                        hdr('Carry ↓'),
                        hdr('Remainder'),
                      ],
                    ),
                    for (final r in res.fractionRows)
                      TableRow(
                        decoration: BoxDecoration(
                          color: r.isCycleMember
                              ? Colors.purple.shade50
                              : Colors.white,
                        ),
                        children: [
                          cell('${r.stepIndex}'),
                          cell('${r.inputFracText} × ${r.multiplierBase}'),
                          cell(r.productText),
                          cell(
                            r.integerCarry >= 10
                                ? '${r.carrySymbol} (${r.integerCarry})'
                                : r.carrySymbol,
                            color: Colors.red.shade800,
                            bold: true,
                          ),
                          cell(r.remainingFracText,
                              color: Colors.teal.shade900),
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

    return const SizedBox.shrink();
  }

  Widget _buildPlaybackControlBar(Base10ConversionResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final Base10ConversionStep activeInfo =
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
                        ? '**Authentic Vertical Division Ladder Shown!** Tap **Step 1** or any step card below to spotlight each stage.'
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
      Base10CanvasData cd,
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
                  painter: _VerticalDivisionLadderPainter(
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

    final Base10CanvasData cd = _result!.canvasData;
    final int maxRows = math.max(cd.ladderRows.length + 1, cd.fractionRows.length);
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
    final double canvasHeight = math.max(520.0, 265.0 + maxRows * 34.0);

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
                      fontSize: 12.8,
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
        if (_result!.multiBaseRows.isNotEmpty ||
            _result!.fractionRows.isNotEmpty) ...[
          _buildOverflowSafeDataTable(_result!),
          const SizedBox(height: 20),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Authentic Vertical Division Ladder Visualizer:",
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
          "2. Verified Base Conversion Answers:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight on Ladder!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((Base10ConversionStep st) {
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
          'Base 10 to Other Bases',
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

/// Authentic Nigerian/WAEC SS1 Vertical Repeated-Division Ladder + Fractional
/// Multiplication Strip CustomPainter!
/// Draws the exact textbook L-bracket ladder down to the terminal `0` row with
/// a bold upward crimson remainder arrow (`↑`), and in Decimal/Fraction Mode
/// draws the paired downward multiplication carry strip (`↓`) with recurring
/// cycle brackets.
class _VerticalDivisionLadderPainter extends CustomPainter {
  final Base10CanvasData data;
  final int highlightStep;

  const _VerticalDivisionLadderPainter({
    required this.data,
    required this.highlightStep,
  });

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 12.2,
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

  void _drawArrow(
      Canvas canvas,
      Offset from,
      Offset to,
      Color color, {
        double strokeWidth = 2.8,
      }) {
    final Paint p = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(from, to, p);
    final double ang = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const double head = 9.0;
    canvas.drawLine(
      to,
      Offset(to.dx - head * math.cos(ang - 0.5),
          to.dy - head * math.sin(ang - 0.5)),
      p,
    );
    canvas.drawLine(
      to,
      Offset(to.dx - head * math.cos(ang + 0.5),
          to.dy - head * math.sin(ang + 0.5)),
      p,
    );
  }

  void _drawWholeLadder(
      Canvas canvas,
      Rect bounds, {
        required bool ladderHot,
        required bool arrowHot,
      }) {
    final rows = data.ladderRows;
    if (rows.isEmpty) return;

    _drawText(
      canvas,
      'Vertical Repeated-Division Ladder (Base ${data.targetBase})',
      Offset(bounds.center.dx, bounds.top + 14),
      fontSize: 11.4,
      color: Colors.deepPurple.shade900,
    );

    final int totalVisualRows = rows.length + 1; // +1 for terminal 0 row!
    final double usableH = bounds.height - 46.0;
    final double rowH = math.min(34.0, usableH / math.max(totalVisualRows, 1));
    final double startY = bounds.top + 34.0;

    final double verticalBarX = bounds.center.dx - 52.0;
    final double dividendCenterX = verticalBarX + 58.0;
    final double remX = verticalBarX + 144.0;
    final double arrowX = verticalBarX + 206.0;

    final Paint bracketP = Paint()
      ..color = ladderHot ? Colors.deepOrange : Colors.deepPurple.shade800
      ..strokeWidth = ladderHot ? 2.6 : 2.1
      ..strokeCap = StrokeCap.round;

    // Draw each division rung: Base | Dividend   R <symbol>
    for (int i = 0; i < rows.length; i++) {
      final r = rows[i];
      final double yCenter = startY + (i + 0.5) * rowH;
      final double yBottom = startY + (i + 1) * rowH;

      // Vertical bar segment & horizontal underline under dividend
      canvas.drawLine(
        Offset(verticalBarX, startY + i * rowH + 2),
        Offset(verticalBarX, yBottom),
        bracketP,
      );
      canvas.drawLine(
        Offset(verticalBarX, yBottom),
        Offset(verticalBarX + 114.0, yBottom),
        bracketP,
      );

      // Divisor (target base) on the left
      _drawText(
        canvas,
        '${r.divisorBase}',
        Offset(verticalBarX - 24.0, yCenter),
        fontSize: 12.6,
        color: Colors.teal.shade800,
      );

      // Dividend on the right of the vertical bar
      _drawText(
        canvas,
        r.dividendText,
        Offset(dividendCenterX, yCenter),
        fontSize: 12.6,
        color: Colors.black87,
      );

      // Remainder R column aligned with the quotient row (next row down!)
      final double remY = startY + (i + 1.5) * rowH;
      final String remLabel = r.remainderValue >= 10
          ? 'R ${r.remainderSymbol} (${r.remainderValue})'
          : 'R ${r.remainderSymbol}';
      _drawText(
        canvas,
        remLabel,
        Offset(remX, remY),
        fontSize: 11.6,
        color: arrowHot ? Colors.deepOrange.shade900 : Colors.red.shade800,
        pillBg: true,
        pillColor: arrowHot ? Colors.amber.shade100 : Colors.red.shade50,
      );
    }

    // Terminal 0 row directly beneath the last horizontal bar!
    final double zeroY = startY + (rows.length + 0.5) * rowH;
    _drawText(
      canvas,
      '0',
      Offset(dividendCenterX, zeroY),
      fontSize: 13.0,
      color: Colors.green.shade800,
      pillBg: true,
      pillColor: Colors.green.shade50,
    );

    // Bold Crimson UPWARD arrow (↑) showing Bottom-to-Top reading!
    if (rows.length >= 2) {
      final double arrowBotY = startY + (rows.length + 0.7) * rowH;
      final double arrowTopY = startY + 1.2 * rowH;
      final Color arrCol =
      arrowHot ? Colors.deepOrange : Colors.red.shade700;
      _drawArrow(
        canvas,
        Offset(arrowX, arrowBotY),
        Offset(arrowX, arrowTopY),
        arrCol,
        strokeWidth: arrowHot ? 3.4 : 2.6,
      );
      _drawText(
        canvas,
        'Read ↑',
        Offset(arrowX + 32, (arrowTopY + arrowBotY) / 2),
        fontSize: 10.6,
        color: arrCol,
        pillBg: true,
      );
    }
  }

  void _drawFractionStrip(
      Canvas canvas,
      Rect bounds, {
        required bool fracHot,
        required bool arrowHot,
      }) {
    final rows = data.fractionRows;
    if (rows.isEmpty) return;

    _drawText(
      canvas,
      'Fractional Multiplication (Read Carries ↓)',
      Offset(bounds.center.dx, bounds.top + 14),
      fontSize: 11.2,
      color: Colors.teal.shade900,
    );

    final double usableH = bounds.height - 46.0;
    final double rowH = math.min(32.0, usableH / math.max(rows.length, 1));
    final double startY = bounds.top + 34.0;
    final double exprX = bounds.left + bounds.width * 0.36;
    final double carryX = bounds.left + bounds.width * 0.74;
    final double arrowX = bounds.left + bounds.width * 0.90;

    for (int i = 0; i < rows.length; i++) {
      final r = rows[i];
      final double yC = startY + (i + 0.5) * rowH;

      if (r.isCycleMember) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(bounds.left + 8, startY + i * rowH + 2,
                bounds.width - 16, rowH - 4),
            const Radius.circular(6),
          ),
          Paint()..color = Colors.purple.withAlpha(24),
        );
      }

      _drawText(
        canvas,
        '${r.inputFracText} × ${r.multiplierBase} = ${r.productText}',
        Offset(exprX, yC),
        fontSize: 10.6,
        color: fracHot ? Colors.deepOrange.shade900 : Colors.black87,
      );

      _drawText(
        canvas,
        r.integerCarry >= 10
            ? '${r.carrySymbol} (${r.integerCarry})'
            : r.carrySymbol,
        Offset(carryX, yC),
        fontSize: 11.4,
        color: Colors.red.shade800,
        pillBg: true,
        pillColor: r.isCycleMember ? Colors.purple.shade100 : Colors.red.shade50,
      );
    }

    // Bold Crimson DOWNWARD arrow (↓) showing Top-to-Bottom reading!
    if (rows.length >= 2) {
      final double arrTop = startY + 0.3 * rowH;
      final double arrBot = startY + (rows.length - 0.3) * rowH;
      final Color arrCol =
      arrowHot ? Colors.deepOrange : Colors.red.shade700;
      _drawArrow(
        canvas,
        Offset(arrowX, arrTop),
        Offset(arrowX, arrBot),
        arrCol,
        strokeWidth: arrowHot ? 3.2 : 2.5,
      );
    }

    if (data.isRecurringFraction) {
      _drawText(
        canvas,
        'Shaded = Recurring Cycle!',
        Offset(bounds.center.dx, bounds.bottom - 10),
        fontSize: 9.8,
        color: Colors.purple.shade900,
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

    final bool ladderHot = highlightStep != -1 &&
        data.ladderHighlightSteps.contains(highlightStep);
    final bool upArrowHot = highlightStep != -1 &&
        data.upwardArrowHighlightSteps.contains(highlightStep);
    final bool fracHot = highlightStep != -1 &&
        data.fractionHighlightSteps.contains(highlightStep);
    final bool downArrowHot = highlightStep != -1 &&
        data.downwardArrowHighlightSteps.contains(highlightStep);

    if (data.visualKind == Base10VisualKind.decimalSplitBoard) {
      final double midX = size.width * 0.48;
      canvas.drawLine(
        Offset(midX, 14),
        Offset(midX, size.height - 14),
        Paint()
          ..color = Colors.deepPurple.shade100
          ..strokeWidth = 1.5,
      );
      _drawWholeLadder(
        canvas,
        Rect.fromLTWH(8, 6, midX - 16, size.height - 12),
        ladderHot: ladderHot,
        arrowHot: upArrowHot,
      );
      _drawFractionStrip(
        canvas,
        Rect.fromLTWH(midX + 8, 6, size.width - midX - 16, size.height - 12),
        fracHot: fracHot,
        arrowHot: downArrowHot,
      );
    } else {
      _drawWholeLadder(
        canvas,
        Rect.fromLTWH(12, 6, size.width - 24, size.height - 12),
        ladderHot: ladderHot,
        arrowHot: upArrowHot,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VerticalDivisionLadderPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}