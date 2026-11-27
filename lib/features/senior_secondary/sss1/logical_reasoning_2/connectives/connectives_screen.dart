import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'connectives_logic.dart';
import 'connectives_models.dart';

class ConnectivesScreen extends StatefulWidget {
  const ConnectivesScreen({super.key});

  @override
  State<ConnectivesScreen> createState() => _ConnectivesScreenState();
}

class _ConnectivesScreenState extends State<ConnectivesScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Builder
  int _mode = 0; // 0: Concrete Conjunction Check, 1: Conjunction Truth Table, 2: 6-Connectives Wallchart

  String _pSym = 'P';
  String _qSym = 'Q';
  bool _negP = false;
  bool _negQ = false;
  bool _negWhole = false;
  String _pTruthChoice = 'auto'; // 'auto', 'T', 'F'
  String _qTruthChoice = 'auto'; // 'auto', 'T', 'F'
  String _tableKey = 'and';
  String _wallchartKey = 'and';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _pTextCtrl = TextEditingController();
  final TextEditingController _qTextCtrl = TextEditingController();

  ConnectivesResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _pTextCtrl.dispose();
    _qTextCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _applyPreset(ConnectivesPreset p) {
    setState(() {
      _mode = p.mode;
      _pSym = p.pSym;
      _qSym = p.qSym;
      _pTextCtrl.text = p.pText;
      _qTextCtrl.text = p.qText;
      _negP = p.negP;
      _negQ = p.negQ;
      _negWhole = p.negWhole;
      _pTruthChoice = p.pTruthChoice;
      _qTruthChoice = p.qTruthChoice;
      _tableKey = p.tableKey;
      _wallchartKey = p.wallchartKey;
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
            'Please enter a connectives/conjunction question or upload an image.',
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
      const apiKey = 'AQ.Ab8RN6KkjCtOzLWqngmHJauciZcFBcOm0yrBvlw5O_-NEU_A9w';
      final model = GenerativeModel(model: 'gemini-3.5-flash', apiKey: apiKey);

      final promptText = '''
      You are a strict JSON extractor for SS1 Logical Connectives & Conjunction (∧).
      - mode: 0 for evaluating/forming a concrete conjunction ("Nigeria is in Africa and 7 is odd"), 1 for drawing a conjunction truth table ("draw truth table for ~P ∧ Q" or "~(P ∧ Q)"), 2 for listing connectives.
      - pSym, qSym: variable letters (default "P", "Q").
      - pText, qText: text of the two simple statements.
      - negP, negQ, negWhole: booleans for mode 0.
      - tableKey: one of ["and", "notAnd", "notP_and_Q", "P_and_notQ", "notP_and_notQ"] for mode 1.

      Return ONLY valid JSON:
      {"mode": 0, "pSym": "P", "qSym": "Q", "pText": "Nigeria is in Africa", "qText": "7 is an odd number", "negP": false, "negQ": false, "negWhole": false, "tableKey": "and"}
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

      final int m = ((jsonMap['mode'] as num?)?.toInt() ?? 0).clamp(0, 2);
      setState(() {
        _mode = m;
        final String ps = (jsonMap['pSym'] ?? 'P').toString().trim();
        final String qs = (jsonMap['qSym'] ?? 'Q').toString().trim();
        if (ps.isNotEmpty) _pSym = ps[0];
        if (qs.isNotEmpty) _qSym = qs[0];
        _pTextCtrl.text = (jsonMap['pText'] ?? '').toString();
        _qTextCtrl.text = (jsonMap['qText'] ?? '').toString();
        _negP = jsonMap['negP'] == true;
        _negQ = jsonMap['negQ'] == true;
        _negWhole = jsonMap['negWhole'] == true;
        _pTruthChoice = 'auto';
        _qTruthChoice = 'auto';
        final String tk = (jsonMap['tableKey'] ?? 'and').toString();
        if (['and', 'notAnd', 'notP_and_Q', 'P_and_notQ', 'notP_and_notQ']
            .contains(tk)) {
          _tableKey = tk;
        }
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please tap a preset or use the Visual Builder.',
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
    setState(() {
      if (_mode == 0) {
        _result = ConnectivesLogic.solveConjunctionCheck(
          pSymRaw: _pSym,
          qSymRaw: _qSym,
          pTextRaw: _pTextCtrl.text,
          qTextRaw: _qTextCtrl.text,
          negP: _negP,
          negQ: _negQ,
          negWhole: _negWhole,
          pTruthChoice: _pTruthChoice,
          qTruthChoice: _qTruthChoice,
        );
      } else if (_mode == 1) {
        _result = ConnectivesLogic.solveConjunctionTable(
          pSymRaw: _pSym,
          qSymRaw: _qSym,
          pTextRaw: _pTextCtrl.text,
          qTextRaw: _qTextCtrl.text,
          tableKey: _tableKey,
        );
      } else {
        _result = ConnectivesLogic.solveWallchart(_wallchartKey);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_result != null && _result!.valid) {
        _canvasTransformController.value = Matrix4.identity();
      }
    });
  }

  String _buildLivePreviewLaTeX() {
    if (_mode == 0) {
      final String l = _negP ? '\\sim $_pSym' : _pSym;
      final String r = _negQ ? '\\sim $_qSym' : _qSym;
      return _negWhole ? '\\sim($l \\land $r)' : '$l \\land $r';
    } else if (_mode == 1) {
      switch (_tableKey) {
        case 'notAnd':
          return '\\sim($_pSym \\land $_qSym)';
        case 'notP_and_Q':
          return '\\sim $_pSym \\land $_qSym';
        case 'P_and_notQ':
          return '$_pSym \\land \\sim $_qSym';
        case 'notP_and_notQ':
          return '(\\sim $_pSym) \\land (\\sim $_qSym)';
        default:
          return '$_pSym \\land $_qSym';
      }
    }
    final active = ConnectivesLogic.sixConnectives.firstWhere(
          (c) => c.key == _wallchartKey,
      orElse: () => ConnectivesLogic.sixConnectives.first,
    );
    return '\\text{${active.name}: } \\mathbf{${active.symbolLaTeX}}';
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

  /// Renders rich pedagogical text supporting inline LaTeX (`$...$`),
  /// bold callouts (`**...**`), and italic emphasis (`*...*`), including
  /// inline LaTeX nested inside bold or italic spans.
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
    const presets = ConnectivesLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Connectives & Conjunction Examples (1-Tap):",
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
                    p.mode == 0
                        ? Icons.electric_bolt_rounded
                        : (p.mode == 1
                        ? Icons.grid_on_rounded
                        : Icons.menu_book_rounded),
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

  Widget _buildVisualBuilder() {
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
            label: 'Live Conjunction / Connective Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote: _mode == 0
                ? 'Evaluates P ∧ Q (and negations!) with a Series-Switch Circuit Visualizer!'
                : (_mode == 1
                ? 'Builds a complete 4-row colour-coded Conjunction Truth Table!'
                : 'Tap any of the 6 connectives below to inspect its symbol, truth rule & example!'),
          ),
          const SizedBox(height: 12),
          _buildSectionTitle("1. Pick Mode:"),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              (m: 0, l: 'Conjunction Checker (∧)'),
              (m: 1, l: 'Conjunction Truth Table'),
              (m: 2, l: '6 Connectives Wallchart'),
            ].map((opt) {
              final bool sel = _mode == opt.m;
              return ChoiceChip(
                label: Text(
                  opt.l,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: sel ? Colors.white : Colors.deepPurple,
                  ),
                ),
                selected: sel,
                selectedColor: Colors.deepPurple,
                backgroundColor: Colors.white,
                showCheckmark: false,
                onSelected: (_) => setState(() => _mode = opt.m),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          if (_mode == 0 || _mode == 1) ...[
            Row(
              children: [
                Text(
                  'Letters:',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple.shade800,
                  ),
                ),
                const SizedBox(width: 8),
                ...[
                  (a: 'P', b: 'Q'),
                  (a: 'K', b: 'L'),
                  (a: 'A', b: 'B'),
                ].map((pair) {
                  final bool sel = _pSym == pair.a && _qSym == pair.b;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        '${pair.a} & ${pair.b}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: sel ? Colors.white : Colors.deepPurple,
                        ),
                      ),
                      selected: sel,
                      selectedColor: Colors.deepPurple,
                      backgroundColor: Colors.white,
                      showCheckmark: false,
                      onSelected: (_) => setState(() {
                        _pSym = pair.a;
                        _qSym = pair.b;
                      }),
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 10),
            MathSlotBox(
              controller: _pTextCtrl,
              label: 'Statement $_pSym ${_mode == 1 ? '(Optional Meaning)' : ''}',
              hint: 'e.g. Nigeria is in Africa',
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: 8),
            MathSlotBox(
              controller: _qTextCtrl,
              label: 'Statement $_qSym ${_mode == 1 ? '(Optional Meaning)' : ''}',
              hint: 'e.g. 7 is an odd number',
              onChanged: () => setState(() {}),
            ),
          ],
          if (_mode == 0) ...[
            const SizedBox(height: 12),
            _buildSectionTitle("2. Optional Negations (~) & Manual Truth Toggles:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                FilterChip(
                  label: Text(
                    'Negate $_pSym (~$_pSym)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _negP ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _negP,
                  selectedColor: Colors.deepOrange,
                  checkmarkColor: Colors.white,
                  backgroundColor: Colors.white,
                  onSelected: (v) => setState(() => _negP = v),
                ),
                FilterChip(
                  label: Text(
                    'Negate $_qSym (~$_qSym)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _negQ ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _negQ,
                  selectedColor: Colors.deepOrange,
                  checkmarkColor: Colors.white,
                  backgroundColor: Colors.white,
                  onSelected: (v) => setState(() => _negQ = v),
                ),
                FilterChip(
                  label: Text(
                    'Negate Whole ~(...)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _negWhole ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: _negWhole,
                  selectedColor: Colors.deepOrange,
                  checkmarkColor: Colors.white,
                  backgroundColor: Colors.white,
                  onSelected: (v) => setState(() => _negWhole = v),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$_pSym Truth Value:',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple.shade700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        children: ['auto', 'T', 'F'].map((ch) {
                          final bool sel = _pTruthChoice == ch;
                          return ChoiceChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              ch == 'auto' ? 'Auto' : ch,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: sel ? Colors.white : Colors.deepPurple,
                              ),
                            ),
                            selected: sel,
                            selectedColor: ch == 'F'
                                ? Colors.red.shade700
                                : (ch == 'T'
                                ? Colors.green.shade700
                                : Colors.deepPurple),
                            backgroundColor: Colors.white,
                            showCheckmark: false,
                            onSelected: (_) =>
                                setState(() => _pTruthChoice = ch),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$_qSym Truth Value:',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple.shade700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        children: ['auto', 'T', 'F'].map((ch) {
                          final bool sel = _qTruthChoice == ch;
                          return ChoiceChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              ch == 'auto' ? 'Auto' : ch,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: sel ? Colors.white : Colors.deepPurple,
                              ),
                            ),
                            selected: sel,
                            selectedColor: ch == 'F'
                                ? Colors.red.shade700
                                : (ch == 'T'
                                ? Colors.green.shade700
                                : Colors.deepPurple),
                            backgroundColor: Colors.white,
                            showCheckmark: false,
                            onSelected: (_) =>
                                setState(() => _qTruthChoice = ch),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ] else if (_mode == 1) ...[
            const SizedBox(height: 12),
            _buildSectionTitle("2. Tap the Conjunction Expression to Tabulate:"),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                (k: 'and', l: '$_pSym ∧ $_qSym'),
                (k: 'notAnd', l: '~($_pSym ∧ $_qSym)'),
                (k: 'notP_and_Q', l: '~$_pSym ∧ $_qSym'),
                (k: 'P_and_notQ', l: '$_pSym ∧ ~$_qSym'),
                (k: 'notP_and_notQ', l: '(~$_pSym) ∧ (~$_qSym)'),
              ].map((opt) {
                final bool sel = _tableKey == opt.k;
                return ChoiceChip(
                  label: Text(
                    opt.l,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _tableKey = opt.k),
                );
              }).toList(),
            ),
          ] else ...[
            _buildSectionTitle("2. Tap Any of the 6 Connectives to Spotlight:"),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ConnectivesLogic.sixConnectives.map((c) {
                final bool sel = _wallchartKey == c.key;
                return ChoiceChip(
                  label: Text(
                    '${c.name} (${c.symbolPlain})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() => _wallchartKey = c.key);
                    _solveManual();
                  },
                );
              }).toList(),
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
                  "🧩 Visual Builder",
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
                    "Snap a photo or type any Conjunction (∧) or Connectives exercise!",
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
                  child: const Text(
                    "Remove",
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          TextField(
            controller: _aiController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: "Connectives / Conjunction Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Construct a truth table for ~P ∧ Q, or Is 'Nigeria is in Africa and 7 is an even number' true?",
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
                "Extract & Solve Step-by-Step",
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
          _buildVisualBuilder(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: Icon(
              _mode == 0
                  ? Icons.electric_bolt_rounded
                  : (_mode == 1
                  ? Icons.grid_on_rounded
                  : Icons.menu_book_rounded),
              color: Colors.white,
            ),
            label: Text(
              _mode == 0
                  ? "Evaluate Conjunction (∧) Step-by-Step"
                  : (_mode == 1
                  ? "Build Conjunction Truth Table"
                  : "View 6 Connectives Wallchart"),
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

  double _colWidthForHeader(String plainHeader) {
    return math.max(72.0, plainHeader.length * 11.5 + 38.0);
  }

  Widget _buildTruthPill(bool isTrue) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: isTrue ? Colors.green.shade100 : Colors.red.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isTrue ? Colors.green.shade700 : Colors.red.shade700,
          width: 1.4,
        ),
      ),
      child: Text(
        isTrue ? 'T' : 'F',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13.5,
          color: isTrue ? Colors.green.shade900 : Colors.red.shade900,
        ),
      ),
    );
  }

  Widget _buildTruthTableMatrix(ConnectivesCanvasData cd) {
    const double scenarioW = 165.0;
    final Map<int, TableColumnWidth> widths = {
      0: const FixedColumnWidth(scenarioW),
      for (int i = 0; i < cd.colHeadersPlain.length; i++)
        i + 1: FixedColumnWidth(_colWidthForHeader(cd.colHeadersPlain[i])),
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Table(
          columnWidths: widths,
          border: TableBorder.all(
            color: Colors.deepPurple.shade200,
            width: 1.4,
            borderRadius: BorderRadius.circular(8),
          ),
          children: [
            TableRow(
              decoration: BoxDecoration(color: Colors.deepPurple.shade100),
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: Text(
                    'Row',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
                for (final hTex in cd.colHeadersLaTeX)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Math.tex(
                          hTex,
                          textStyle: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            for (int r = 0; r < cd.rows.length; r++)
              TableRow(
                decoration: BoxDecoration(
                  color: r.isEven ? Colors.white : Colors.grey.shade50,
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    child: Text(
                      cd.rowScenarios[r],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                  for (final v in cd.rows[r])
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 7,
                      ),
                      child: Center(child: _buildTruthPill(v)),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisualizerArea(
      ConnectivesCanvasData cd,
      double canvasWidth,
      double canvasHeight,
      bool isSuccess,
      ) {
    Widget body;
    if (cd.mode == 0) {
      body = CustomPaint(
        painter: _SeriesSwitchGatePainter(data: cd),
        size: Size.infinite,
      );
    } else if (cd.mode == 1) {
      body = Center(child: _buildTruthTableMatrix(cd));
    } else {
      body = Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Math.tex(
              cd.wallchartBoxLaTeX,
              textStyle: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
          ),
        ),
      );
    }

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
                color: isSuccess ? Colors.green.shade800 : Colors.red.shade800,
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
                  bgColor: isSuccess ? Colors.green.shade50 : Colors.red.shade50,
                  borderColor:
                  isSuccess ? Colors.green.shade700 : Colors.red.shade700,
                  titleColor:
                  isSuccess ? Colors.green.shade900 : Colors.red.shade900,
                ),
              ),
            ],
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cd.mode == 0
                    ? Colors.white
                    : Colors.deepPurple.shade50.withOpacity(0.45),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: body,
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
            decoration: BoxDecoration(
              color: isSuccess ? Colors.green.shade800 : Colors.red.shade800,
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

    final ConnectivesCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    double requiredWidth = 680.0;
    if (cd.mode == 1) {
      requiredWidth = math.max(
        680.0,
        165.0 +
            cd.colHeadersPlain.fold<double>(
              0.0,
                  (s, h) => s + _colWidthForHeader(h),
            ) +
            84.0,
      );
    }
    final double canvasWidth = math.max(screenWidth, requiredWidth);
    final double canvasHeight = cd.mode == 1 ? 500.0 : 475.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                cd.mode == 0
                    ? "1. Series-Switch Conjunction Visualizer:"
                    : (cd.mode == 1
                    ? "1. Colour-Coded Conjunction Truth Table:"
                    : "1. All 6 Logical Connectives Wallchart:"),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                  fontSize: 17.5,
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
        const SizedBox(height: 12),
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
              child: _buildVisualizerArea(
                cd,
                canvasWidth,
                canvasHeight,
                _result!.highlightSuccess,
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          "2. Final Results:",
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
            final bool redCard =
                entry.key == 'Final Truth Value' && !_result!.highlightSuccess;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: redCard ? Colors.red.shade50 : Colors.green.shade50,
                border: Border.all(
                  color: redCard ? Colors.red.shade400 : Colors.green.shade300,
                  width: 2,
                ),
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
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        color: redCard
                            ? Colors.red.shade900
                            : Colors.green.shade800,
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
          "3. Exam-Ready Workings:",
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 20.0,
              horizontal: 16.0,
            ),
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
                            fontSize: 14.5,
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
          "4. Step-by-Step Breakdown:",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.asMap().entries.map((e) {
          final List<String> mathLines = e.value.mathLinesLaTeX
              .map((String l) => l.trim())
              .where((String l) => l.isNotEmpty)
              .toList();

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 16,
              ),
              leading: CircleAvatar(
                backgroundColor: Colors.deepPurple.shade100,
                foregroundColor: Colors.deepPurple,
                child: Text(
                  '${e.key + 1}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              title: _buildRichMathText(
                e.value.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Colors.deepPurple,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
                  _buildRichMathText(
                    e.value.description,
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
                              padding: const EdgeInsets.symmetric(
                                vertical: 5.0,
                              ),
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
          'Connectives & Conjunction (∧)',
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

/// CustomPainter drawing a kid-friendly Series Circuit Truth-Gate for Conjunction (AND):
/// Battery -> Switch 1 (Closed if T, Open if F) -> Switch 2 (Closed if T, Open if F) -> Lightbulb!
/// Visually proves why Conjunction (∧) ONLY turns ON (True) when BOTH switches are closed!
class _SeriesSwitchGatePainter extends CustomPainter {
  final ConnectivesCanvasData data;

  const _SeriesSwitchGatePainter({required this.data});

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.0,
        Color color = Colors.black87,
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
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  void _drawSwitch(
      Canvas canvas,
      double startX,
      double endX,
      double y,
      String label,
      bool isClosed,
      ) {
    final Color swColor = isClosed ? Colors.green.shade700 : Colors.red.shade700;
    canvas.drawCircle(Offset(startX, y), 4.5, Paint()..color = swColor);
    canvas.drawCircle(Offset(endX, y), 4.5, Paint()..color = swColor);

    final Paint armPaint = Paint()
      ..color = swColor
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    if (isClosed) {
      canvas.drawLine(Offset(startX, y), Offset(endX, y), armPaint);
    } else {
      canvas.drawLine(Offset(startX, y), Offset(endX - 8, y - 24), armPaint);
    }

    _drawText(
      canvas,
      '$label = ${isClosed ? 'T (Closed)' : 'F (Open)'}',
      Offset((startX + endX) / 2, y + 22),
      fontSize: 11.0,
      color: swColor,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 260 || h < 110) return;

    final double cy = h * 0.50;
    final bool innerOn = data.effPVal && data.effQVal;
    final Color wireColor =
    innerOn ? Colors.green.shade600 : Colors.grey.shade500;
    final Paint wirePaint = Paint()
      ..color = wireColor
      ..strokeWidth = 2.6;

    // Power Source on Left
    final double srcX = w * 0.10;
    canvas.drawCircle(
      Offset(srcX, cy),
      20,
      Paint()..color = Colors.deepPurple.shade50,
    );
    canvas.drawCircle(
      Offset(srcX, cy),
      20,
      Paint()
        ..color = Colors.deepPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    _drawText(canvas, 'START', Offset(srcX, cy),
        fontSize: 9.5, color: Colors.deepPurple.shade900);

    // Wire to Switch 1
    final double s1L = w * 0.22;
    final double s1R = w * 0.36;
    canvas.drawLine(Offset(srcX + 20, cy), Offset(s1L, cy), wirePaint);
    _drawSwitch(canvas, s1L, s1R, cy, data.pLabelPlain, data.effPVal);

    // Wire between Switch 1 and Switch 2
    final double s2L = w * 0.46;
    final double s2R = w * 0.60;
    canvas.drawLine(
      Offset(s1R, cy),
      Offset(s2L, cy),
      Paint()
        ..color = data.effPVal ? Colors.green.shade600 : Colors.grey.shade400
        ..strokeWidth = 2.6,
    );
    _drawSwitch(canvas, s2L, s2R, cy, data.qLabelPlain, data.effQVal);

    // Wire to Bulb / Inverter
    final double bulbX = w * 0.84;
    if (data.negWhole) {
      final double invX = w * 0.70;
      canvas.drawLine(Offset(s2R, cy), Offset(invX - 18, cy), wirePaint);
      canvas.drawCircle(Offset(invX, cy), 18, Paint()..color = Colors.amber.shade100);
      canvas.drawCircle(
        Offset(invX, cy),
        18,
        Paint()
          ..color = Colors.orange.shade800
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      _drawText(canvas, '~', Offset(invX, cy),
          fontSize: 18, color: Colors.orange.shade900);
      _drawText(canvas, 'Flip', Offset(invX, cy + 28),
          fontSize: 9.5, color: Colors.orange.shade900);
      canvas.drawLine(
        Offset(invX + 18, cy),
        Offset(bulbX - 24, cy),
        Paint()
          ..color = data.finalResult ? Colors.green.shade600 : Colors.red.shade400
          ..strokeWidth = 2.6,
      );
    } else {
      canvas.drawLine(Offset(s2R, cy), Offset(bulbX - 24, cy), wirePaint);
    }

    // Output Bulb on Right
    final bool bulbOn = data.finalResult;
    canvas.drawCircle(
      Offset(bulbX, cy),
      24,
      Paint()..color = bulbOn ? Colors.amber.shade200 : Colors.grey.shade200,
    );
    canvas.drawCircle(
      Offset(bulbX, cy),
      24,
      Paint()
        ..color = bulbOn ? Colors.green.shade800 : Colors.red.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
    _drawText(
      canvas,
      bulbOn ? 'T\n(ON)' : 'F\n(OFF)',
      Offset(bulbX, cy),
      fontSize: 12.0,
      color: bulbOn ? Colors.green.shade900 : Colors.red.shade900,
    );

    _drawText(
      canvas,
      'Series Rule (AND): BOTH switches must be CLOSED (T) for current to pass!',
      Offset(w / 2, h * 0.14),
      fontSize: 11.0,
      color: Colors.deepPurple.shade800,
    );
  }

  @override
  bool shouldRepaint(covariant _SeriesSwitchGatePainter oldDelegate) => true;
}