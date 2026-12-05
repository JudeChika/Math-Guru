import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'number_base_operations_logic.dart';
import 'number_base_operations_models.dart';

class NumberBaseOperationsScreen extends StatefulWidget {
  const NumberBaseOperationsScreen({super.key});

  @override
  State<NumberBaseOperationsScreen> createState() =>
      _NumberBaseOperationsScreenState();
}

class _NumberBaseOperationsScreenState
    extends State<NumberBaseOperationsScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _mode = 0; // 0: +, 1: −, 2: ×, 3: ÷, 4: Base-b + / × Tables
  int _base = 5;
  bool _isMultTable = false;
  int _spotRow = 2;
  int _spotCol = 3;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _op1Ctrl = TextEditingController();
  final TextEditingController _op2Ctrl = TextEditingController();
  final TextEditingController _op3Ctrl = TextEditingController();

  NumberBaseOpResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _op1Ctrl.dispose();
    _op2Ctrl.dispose();
    _op3Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _op1Ctrl.clear();
    _op2Ctrl.clear();
    _op3Ctrl.clear();
  }

  void _applyPreset(NumberBaseOpPreset p) {
    setState(() {
      _mode = p.mode;
      _base = p.base;
      _isMultTable = p.isMultTable;
      _op1Ctrl.text = p.operand1;
      _op2Ctrl.text = p.operand2;
      _op3Ctrl.text = p.operand3;
      _spotRow = math.min(2, p.base - 1);
      _spotCol = math.min(3, p.base - 1);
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
            'Please enter a number base operation question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Mathematics: Basic Operations in Number Base Systems (Base 2 to 16).
      Classify mode:
      - mode 0: Addition (+), operand1, operand2, operand3 (optional 3rd term).
      - mode 1: Subtraction (−), operand1, operand2.
      - mode 2: Multiplication (×), operand1, operand2.
      - mode 3: Division (÷), operand1 (dividend), operand2 (divisor).
      - mode 4: Base-b Addition or Multiplication Table (isMultTable = true for ×, false for +).
      - base: integer from [2, 3, 4, 5, 6, 7, 8, 9, 12, 16].

      Return ONLY valid JSON:
      {"mode": 1, "operand1": "402", "operand2": "134", "operand3": "", "base": 5, "isMultTable": false}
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

      final int rawBase = (jsonMap['base'] as num?)?.toInt() ?? 5;
      setState(() {
        _mode = ((jsonMap['mode'] as num?)?.toInt() ?? 0).clamp(0, 4);
        _base = NumberBaseOperationsLogic.supportedBases.contains(rawBase)
            ? rawBase
            : 5;
        _isMultTable = (jsonMap['isMultTable'] as bool?) ?? false;
        _op1Ctrl.text = (jsonMap['operand1'] ?? '').toString();
        _op2Ctrl.text = (jsonMap['operand2'] ?? '').toString();
        _op3Ctrl.text = (jsonMap['operand3'] ?? '').toString();
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Operations Builder.',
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
    final res = NumberBaseOperationsLogic.solve(
      mode: _mode,
      operand1Str: _op1Ctrl.text,
      operand2Str: _op2Ctrl.text,
      operand3Str: _mode == 0 ? _op3Ctrl.text : '',
      base: _base,
      isMultTable: _isMultTable,
      tableRow: _spotRow,
      tableCol: _spotCol,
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
        : MathInputSanitizer.termToLaTeX(c.text.trim().toUpperCase());

    if (_mode == 4) {
      return '\\textbf{Base-$_base } ${_isMultTable ? "\\text{Multiplication (}\\times\\text{)}" : "\\text{Addition (}+\\text{)}"} \\textbf{ Table}';
    }
    if (_mode == 0) {
      final String t3 = _op3Ctrl.text.trim().isEmpty
          ? ''
          : ' + ${s(_op3Ctrl)}_{$_base}';
      return '${s(_op1Ctrl)}_{$_base} + ${s(_op2Ctrl)}_{$_base}$t3';
    }
    final String op = _mode == 1 ? '-' : (_mode == 2 ? '\\times' : '\\div');
    return '${s(_op1Ctrl)}_{$_base} $op ${s(_op2Ctrl)}_{$_base}';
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
    const presets = NumberBaseOperationsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Base Operations Examples (1-Tap):",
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
                    p.mode == 4
                        ? Icons.table_chart_rounded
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
      (id: 0, title: 'Addition (+)', sub: '2 or 3 Terms\nCarry Board'),
      (id: 1, title: 'Subtract (−)', sub: 'Crossed-Out\n+b Borrowing'),
      (id: 2, title: 'Multiply (×)', sub: 'Shifted Partial\nProducts'),
      (id: 3, title: 'Divide (÷)', sub: 'Long-Division\nBracket'),
      (id: 4, title: 'Base Tables', sub: 'Interactive + / ×\nCayley Table'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Base Arithmetic Operation:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _mode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _mode = m.id;
                      if (m.id == 4 && _base > 12) _base = 5;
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
                            fontSize: 12.8,
                            fontWeight: FontWeight.bold,
                            color: sel ? Colors.amberAccent : Colors.deepPurple,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          m.sub,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.6,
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
          keyboardType: TextInputType.text,
          onChanged: () => setState(() {}),
        );

    final List<int> baseList = _mode == 4
        ? NumberBaseOperationsLogic.tableBases
        : NumberBaseOperationsLogic.supportedBases;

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
            label: 'Live Number Base Operation Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote: _mode == 4
                ? 'Choose a base (2–12) and tap any cell in the generated table to inspect its exact calculation!'
                : 'Every digit in Base $_base must be strictly less than $_base.',
          ),
          const SizedBox(height: 12),

          if (_mode == 4) ...[
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Addition (+) Table',
                    style: TextStyle(
                      fontSize: 11.6,
                      fontWeight: FontWeight.bold,
                      color: !_isMultTable ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: !_isMultTable,
                  selectedColor: Colors.teal.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _isMultTable = false),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Multiplication (×) Table',
                    style: TextStyle(
                      fontSize: 11.6,
                      fontWeight: FontWeight.bold,
                      color: _isMultTable ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _isMultTable,
                  selectedColor: Colors.deepOrange.shade700,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _isMultTable = true),
                ),
              ],
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: slot(
                    _op1Ctrl,
                    _mode == 3
                        ? 'Dividend (Base $_base)'
                        : (_mode == 1 ? 'Top Number' : 'First Number'),
                    _base == 2 ? 'e.g. 11011' : 'e.g. 234',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _op2Ctrl,
                    _mode == 3
                        ? 'Divisor (Base $_base)'
                        : (_mode == 1 ? 'Bottom Number' : 'Second Number'),
                    _base == 2 ? 'e.g. 10110' : 'e.g. 143',
                  ),
                ),
              ],
            ),
            if (_mode == 0) ...[
              const SizedBox(height: 8),
              slot(
                _op3Ctrl,
                'Third Number (Optional — for 3-Term Addition)',
                'Leave blank for 2 numbers',
              ),
            ],
          ],

          const SizedBox(height: 12),
          _buildSectionTitle("2. Choose Working Number Base:"),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: baseList.map((b) {
              final bool sel = _base == b;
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
                onSelected: (_) => setState(() {
                  _base = b;
                  _spotRow = math.min(_spotRow, b - 1);
                  _spotCol = math.min(_spotCol, b - 1);
                }),
              );
            }).toList(),
          ),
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
                  "🧮 Operations Builder",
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
                    "Snap a photo or type any WAEC/SS1 Addition, Subtraction, Multiplication, Division, or Base-Table question in Base 2–16!",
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
              labelText: "Number Base Operation Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Evaluate 402₅ − 134₅, or multiply 234₅ by 32₅, or construct a Base 6 multiplication table.",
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
                "Extract & Solve Operation",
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
              _mode == 4
                  ? "Generate Interactive Base-$_base Table"
                  : "Solve Operation Step-by-Step",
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

  /// Overflow-Safe Native Flutter Divisor Multiples Table (Mode 3) OR
  /// Interactive Tappable Base-b Addition / Multiplication Table (Mode 4)!
  Widget _buildAuxiliaryTableCard(NumberBaseOpResult res) {
    if (res.divisorMultiples.isNotEmpty) {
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
                    'Complete Base-${res.canvasData.base} Divisor Multiples Reference Table:',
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
                  columnWidths: {
                    0: const FixedColumnWidth(116),
                    for (int i = 0; i < res.divisorMultiples.length; i++)
                      i + 1: const FixedColumnWidth(76),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(color: Colors.indigo.shade100),
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('Multiplier',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        for (final m in res.divisorMultiples)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                '× ${m.multiplierSym}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple.shade900,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    TableRow(
                      decoration: const BoxDecoration(color: Colors.white),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text('Base ${res.canvasData.base}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        for (final m in res.divisorMultiples)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                m.productBaseB,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade900,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    TableRow(
                      decoration: BoxDecoration(color: Colors.grey.shade50),
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('Base 10',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        for (final m in res.divisorMultiples)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                m.productBase10,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blueGrey.shade700,
                                ),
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

    if (res.cayleyGrid.isNotEmpty) {
      const String digits = '0123456789ABCDEF';
      final int b = res.cayleyBase;
      final String op = res.cayleyIsMult ? '×' : '+';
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
                Icon(Icons.grid_on_rounded,
                    color: Colors.indigo.shade800, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Interactive Base-$b ($op) Table — Tap Any Cell to Inspect Its Calculation!',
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
                  columnWidths: {
                    for (int i = 0; i <= b; i++) i: const FixedColumnWidth(50),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(color: Colors.deepPurple),
                      children: [
                        Container(
                          height: 40,
                          alignment: Alignment.center,
                          child: Text(
                            op,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.amberAccent,
                            ),
                          ),
                        ),
                        for (int c = 0; c < b; c++)
                          Container(
                            height: 40,
                            alignment: Alignment.center,
                            child: Text(
                              digits[c],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                    for (int r = 0; r < b; r++)
                      TableRow(
                        children: [
                          Container(
                            height: 40,
                            color: Colors.indigo.shade100,
                            alignment: Alignment.center,
                            child: Text(
                              digits[r],
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                                color: Colors.indigo.shade900,
                              ),
                            ),
                          ),
                          for (int c = 0; c < b; c++)
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _spotRow = r;
                                  _spotCol = c;
                                });
                                _solveManual();
                              },
                              child: Container(
                                height: 40,
                                color: (r == _spotRow && c == _spotCol)
                                    ? Colors.amber.shade200
                                    : (r == _spotRow || c == _spotCol
                                    ? Colors.deepPurple.shade50
                                    : Colors.white),
                                alignment: Alignment.center,
                                child: Text(
                                  res.cayleyGrid[r][c],
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.0,
                                    color: (r == _spotRow && c == _spotCol)
                                        ? Colors.deepOrange.shade900
                                        : Colors.black87,
                                  ),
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

    return const SizedBox.shrink();
  }

  Widget _buildPlaybackControlBar(NumberBaseOpResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final NumberBaseOpStep activeInfo =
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
                        ? '**Complete Column Arithmetic Board Shown!** Tap **Step 1** or any step card below to spotlight each stage.'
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
      NumberBaseOpCanvasData cd,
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
                  painter: _BaseOperationsColumnPainter(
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

    final NumberBaseOpCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
    final double canvasHeight =
    cd.visualKind == NumberBaseOpVisualKind.longDivisionBracketBoard
        ? math.max(520.0, 290.0 + cd.divisionSteps.length * 46.0)
        : (cd.visualKind == NumberBaseOpVisualKind.multiplicationCascadeBoard
        ? math.max(490.0, 320.0 + cd.partialRows.length * 32.0)
        : 490.0);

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
        if (_result!.divisorMultiples.isNotEmpty ||
            _result!.cayleyGrid.isNotEmpty) ...[
          _buildAuxiliaryTableCard(_result!),
          const SizedBox(height: 20),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Column Working & Bracket Board:",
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
          "2. Verified Base Operation Answers:",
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
        ..._result!.steps.map((NumberBaseOpStep st) {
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
                            : '🧮 ${st.ruleUsed}',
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
          'Number Base Operations',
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

/// Interactive Column Arithmetic, Visual Crossed-Out Borrowing, Partial-Product
/// Cascade & Authentic Long-Division Bracket CustomPainter!
class _BaseOperationsColumnPainter extends CustomPainter {
  final NumberBaseOpCanvasData data;
  final int highlightStep;

  const _BaseOperationsColumnPainter({
    required this.data,
    required this.highlightStep,
  });

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 14.0,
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

    final bool workHot = highlightStep != -1 &&
        data.workHighlightSteps.contains(highlightStep);
    final bool resHot = highlightStep != -1 &&
        data.resultHighlightSteps.contains(highlightStep);

    final Paint ruleP = Paint()
      ..color = Colors.deepPurple.shade800
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    switch (data.visualKind) {
    // =======================================================================
    // MODE 0: COLUMN ADDITION WITH ACCURATELY SHIFTED CARRIES ABOVE COL + 1!
    // =======================================================================
      case NumberBaseOpVisualKind.additionColumnBoard:
        final rows = data.addendRows;
        final carries = data.carryAboveCols;
        final int totalCols = carries.length;
        if (totalCols == 0) return;

        final double colW = math.min(44.0, (size.width - 140) / totalCols);
        final double gridW = totalCols * colW;
        final double startX = size.width / 2 - gridW / 2 + 14;
        final double rowH = 30.0;
        final double topY = 26.0;

        // Carry row (accurately aligned directly above column `col + 1`!)
        _drawText(canvas, 'Carry:', Offset(startX - 36, topY),
            fontSize: 10.6, color: Colors.deepOrange.shade800);
        for (int c = 0; c < totalCols; c++) {
          if (carries[c] > 0) {
            _drawText(
              canvas,
              '+${carries[c]}',
              Offset(startX + (c + 0.5) * colW, topY),
              fontSize: 11.4,
              color: Colors.deepOrange.shade900,
              pillBg: true,
              pillColor: workHot ? Colors.amber.shade200 : Colors.amber.shade50,
            );
          }
        }

        // Addend rows (right-aligned)
        for (int r = 0; r < rows.length; r++) {
          final double y = topY + (r + 1.15) * rowH;
          if (r == rows.length - 1) {
            _drawText(canvas, '+', Offset(startX - 24, y),
                fontSize: 16.0, color: Colors.deepPurple.shade800);
          }
          final String padded = rows[r].padLeft(totalCols, ' ');
          for (int c = 0; c < totalCols; c++) {
            if (padded[c] != ' ') {
              _drawText(
                canvas,
                padded[c],
                Offset(startX + (c + 0.5) * colW, y),
                fontSize: 15.0,
                color: Colors.black87,
              );
            }
          }
        }

        // Horizontal rule & Result row
        final double lineY = topY + (rows.length + 0.72) * rowH;
        canvas.drawLine(
            Offset(startX - 28, lineY), Offset(startX + gridW + 10, lineY), ruleP);

        final double resY = lineY + 20.0;
        _drawText(canvas, 'Base ${data.base}:', Offset(startX - 42, resY),
            fontSize: 11.2, color: Colors.green.shade800);
        final String resPad = data.resultDigits.padLeft(totalCols, ' ');
        for (int c = 0; c < totalCols; c++) {
          if (resPad[c] != ' ') {
            _drawText(
              canvas,
              resPad[c],
              Offset(startX + (c + 0.5) * colW, resY),
              fontSize: 16.0,
              color: resHot ? Colors.deepOrange.shade900 : Colors.green.shade900,
              pillBg: resHot,
              pillColor: Colors.green.shade100,
            );
          }
        }
        canvas.drawLine(Offset(startX - 28, resY + 16),
            Offset(startX + gridW + 10, resY + 16), ruleP);
        break;

    // =======================================================================
    // MODE 1: SUBTRACTION WITH CROSSED-OUT DIGITS & +b REGROUPING BADGES!
    // =======================================================================
      case NumberBaseOpVisualKind.subtractionBorrowBoard:
        final cols = data.subColumns;
        final int n = cols.length;
        if (n == 0) return;

        final double colW = math.min(54.0, (size.width - 140) / n);
        final double gridW = n * colW;
        final double startX = size.width / 2 - gridW / 2 + 16;

        final double regroupY = 30.0;
        final double topY = 66.0;
        final double botY = 102.0;
        final double lineY = 122.0;
        final double resY = 144.0;

        _drawText(canvas, 'Regroup:', Offset(startX - 42, regroupY),
            fontSize: 10.4, color: Colors.teal.shade800);
        _drawText(canvas, '−', Offset(startX - 26, botY),
            fontSize: 17.0, color: Colors.deepPurple.shade800);
        _drawText(
          canvas,
          data.isNegativeResult ? '− (Base ${data.base}):' : 'Base ${data.base}:',
          Offset(startX - 46, resY),
          fontSize: 11.0,
          color: Colors.green.shade800,
        );

        for (int i = 0; i < n; i++) {
          final c = cols[i];
          final double cx = startX + (i + 0.5) * colW;

          // Revised regrouped value above top digit if borrowed or lent!
          if (c.wasLender || c.receivedBorrow) {
            _drawText(
              canvas,
              '${c.effectiveTopVal}',
              Offset(cx, regroupY),
              fontSize: 11.4,
              color: c.receivedBorrow
                  ? Colors.teal.shade900
                  : Colors.deepOrange.shade900,
              pillBg: true,
              pillColor: c.receivedBorrow
                  ? Colors.teal.shade50
                  : Colors.amber.shade100,
            );
          }

          // Original top digit (crossed out with crimson diagonal slash if modified!)
          _drawText(
            canvas,
            c.originalTopSym,
            Offset(cx, topY),
            fontSize: 15.0,
            color: (c.wasLender || c.receivedBorrow)
                ? Colors.blueGrey.shade400
                : Colors.black87,
          );
          if (c.wasLender || c.receivedBorrow) {
            canvas.drawLine(
              Offset(cx - 10, topY + 9),
              Offset(cx + 10, topY - 9),
              Paint()
                ..color = Colors.red.shade700
                ..strokeWidth = 1.9,
            );
          }

          // Bottom digit
          _drawText(canvas, c.bottomSym, Offset(cx, botY),
              fontSize: 15.0, color: Colors.black87);

          // Result digit
          _drawText(
            canvas,
            c.resultSym,
            Offset(cx, resY),
            fontSize: 16.0,
            color: resHot ? Colors.deepOrange.shade900 : Colors.green.shade900,
          );
        }

        canvas.drawLine(
            Offset(startX - 28, lineY), Offset(startX + gridW + 10, lineY), ruleP);
        canvas.drawLine(Offset(startX - 28, resY + 16),
            Offset(startX + gridW + 10, resY + 16), ruleP);
        break;

    // =======================================================================
    // MODE 2: LONG MULTIPLICATION WITH SHIFTED PARTIAL PRODUCTS
    // =======================================================================
      case NumberBaseOpVisualKind.multiplicationCascadeBoard:
        final int totalCols = math.max(
          data.resultDigits.length,
          math.max(data.multTop.length, data.multBot.length),
        );
        final double colW = math.min(40.0, (size.width - 140) / math.max(totalCols, 1));
        final double gridW = totalCols * colW;
        final double startX = size.width / 2 - gridW / 2 + 14;
        final double rowH = 26.0;
        double y = 24.0;

        void drawAlignedRow(String digits, String prefix, Color col,
            {double fs = 14.4}) {
          if (prefix.isNotEmpty) {
            _drawText(canvas, prefix, Offset(startX - 30, y),
                fontSize: 12.0, color: Colors.deepPurple.shade800);
          }
          final String pad = digits.padLeft(totalCols, ' ');
          for (int c = 0; c < totalCols; c++) {
            if (pad[c] != ' ') {
              _drawText(canvas, pad[c], Offset(startX + (c + 0.5) * colW, y),
                  fontSize: fs, color: col);
            }
          }
        }

        drawAlignedRow(data.multTop, '', Colors.black87);
        y += rowH;
        drawAlignedRow(data.multBot, '×', Colors.black87);
        y += rowH * 0.55;
        canvas.drawLine(
            Offset(startX - 28, y), Offset(startX + gridW + 10, y), ruleP);
        y += rowH * 0.65;

        if (data.partialRows.length > 1) {
          for (int i = 0; i < data.partialRows.length; i++) {
            drawAlignedRow(
              data.partialRows[i],
              i == data.partialRows.length - 1 ? '+' : '',
              workHot ? Colors.deepOrange.shade900 : Colors.teal.shade900,
              fs: 13.8,
            );
            y += rowH;
          }
          y -= rowH * 0.45;
          canvas.drawLine(
              Offset(startX - 28, y), Offset(startX + gridW + 10, y), ruleP);
          y += rowH * 0.65;
        }

        drawAlignedRow(
          data.resultDigits,
          'Base ${data.base}:',
          resHot ? Colors.deepOrange.shade900 : Colors.green.shade900,
          fs: 15.6,
        );
        canvas.drawLine(Offset(startX - 28, y + 14),
            Offset(startX + gridW + 10, y + 14), ruleP);
        break;

    // =======================================================================
    // MODE 3: AUTHENTIC LONG-DIVISION BRACKET (`divisor ) dividend`)!
    // =======================================================================
      case NumberBaseOpVisualKind.longDivisionBracketBoard:
        final steps = data.divisionSteps;
        final String divd = data.dividendDigits;
        final int n = divd.length;
        if (n == 0) return;

        final double colW = math.min(34.0, (size.width - 180) / math.max(n, 1));
        final double divdW = n * colW;
        final double bracketX = size.width / 2 - divdW / 2 + 24;
        final double qY = 26.0;
        final double topBarY = 44.0;
        final double divdY = 60.0;

        // Quotient digits aligned directly above the dividend digits!
        final String qPad = data.quotientDigits.padLeft(n, ' ');
        for (int i = 0; i < n; i++) {
          if (qPad[i] != ' ') {
            _drawText(
              canvas,
              qPad[i],
              Offset(bracketX + 10 + (i + 0.5) * colW, qY),
              fontSize: 15.0,
              color: resHot ? Colors.deepOrange.shade900 : Colors.green.shade900,
            );
          }
        }

        // Authentic Long-Division Bracket `divisor ) dividend`
        canvas.drawLine(
          Offset(bracketX + 4, topBarY),
          Offset(bracketX + 14 + divdW, topBarY),
          ruleP,
        );
        canvas.drawLine(
          Offset(bracketX + 4, topBarY),
          Offset(bracketX + 4, divdY + 14),
          ruleP,
        );

        // Divisor on left & Dividend inside bracket
        _drawText(
          canvas,
          '${data.divisorDigits} (b${data.base})',
          Offset(bracketX - 38, divdY),
          fontSize: 12.4,
          color: Colors.teal.shade900,
        );
        for (int i = 0; i < n; i++) {
          _drawText(
            canvas,
            divd[i],
            Offset(bracketX + 10 + (i + 0.5) * colW, divdY),
            fontSize: 15.0,
            color: Colors.black87,
          );
        }

        // Subtraction cascade steps underneath!
        double curY = divdY + 24.0;
        final double stepH = math.min(
            38.0, (size.height - curY - 22.0) / math.max(steps.length, 1));
        for (final st in steps) {
          final double rightEdgeX =
              bracketX + 10 + (st.dividendCharIndex + 1) * colW;
          final double midX = rightEdgeX - colW * 0.9;
          _drawText(
            canvas,
            '− ${st.multipleSubtractedBaseB}  →  R ${st.remainderAfterBaseB}',
            Offset(midX.clamp(120.0, size.width - 120.0), curY),
            fontSize: 11.2,
            color: workHot ? Colors.deepOrange.shade900 : Colors.deepPurple.shade900,
            pillBg: true,
            pillColor: Colors.deepPurple.shade50,
          );
          curY += stepH;
        }
        break;

    // =======================================================================
    // MODE 4: CAYLEY TABLE SPOTLIGHT PANEL
    // =======================================================================
      case NumberBaseOpVisualKind.cayleyTableSpotlight:
        _drawText(
          canvas,
          'Selected Cell Calculation in Base ${data.base}:',
          Offset(size.width / 2, size.height * 0.30),
          fontSize: 13.0,
          color: Colors.deepPurple.shade900,
        );
        _drawText(
          canvas,
          data.spotlightExplainLine,
          Offset(size.width / 2, size.height * 0.56),
          fontSize: 14.5,
          color: Colors.green.shade900,
          pillBg: true,
          pillColor: Colors.amber.shade100,
        );
        _drawText(
          canvas,
          'Tap any cell in the interactive Base-${data.base} table above to inspect another entry!',
          Offset(size.width / 2, size.height * 0.80),
          fontSize: 11.0,
          color: Colors.blueGrey.shade700,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _BaseOperationsColumnPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}