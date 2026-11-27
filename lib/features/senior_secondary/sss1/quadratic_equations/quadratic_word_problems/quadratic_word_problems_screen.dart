import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'quadratic_word_problems_logic.dart';
import 'quadratic_word_problems_models.dart';

class QuadraticWordProblemsScreen extends StatefulWidget {
  const QuadraticWordProblemsScreen({super.key});

  @override
  State<QuadraticWordProblemsScreen> createState() =>
      _QuadraticWordProblemsScreenState();
}

class _QuadraticWordProblemsScreenState
    extends State<QuadraticWordProblemsScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Story Builder
  int _storyType = 0;
  // 0: Sum & Product
  // 1: Difference & Product
  // 2: Rectangle (Area & Perimeter)
  // 3: Difference & Sum of Squares (Ages)
  // 4: Difference & Difference of Squares (Heights)
  // 5: Cut-Off Poles
  // 6: Number Sentence

  String _sumScale = '1'; // '1', '1/2', '2'
  String _prodScale = '1'; // '1', '2', '1/4'
  String _contextName = 'Numbers';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _v1Ctrl = TextEditingController();
  final TextEditingController _v2Ctrl = TextEditingController();
  final TextEditingController _v3Ctrl = TextEditingController();
  final TextEditingController _v4Ctrl = TextEditingController();
  final TextEditingController _v5Ctrl = TextEditingController();
  final TextEditingController _unitCtrl = TextEditingController();

  QuadWordResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _v1Ctrl.dispose();
    _v2Ctrl.dispose();
    _v3Ctrl.dispose();
    _v4Ctrl.dispose();
    _v5Ctrl.dispose();
    _unitCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearSlots() {
    _v1Ctrl.clear();
    _v2Ctrl.clear();
    _v3Ctrl.clear();
    _v4Ctrl.clear();
    _v5Ctrl.clear();
    _unitCtrl.clear();
    _sumScale = '1';
    _prodScale = '1';
  }

  void _applyPreset(QuadWordPreset p) {
    setState(() {
      _storyType = p.storyType;
      _contextName = p.contextName;
      _v1Ctrl.text = p.val1;
      _v2Ctrl.text = p.val2;
      _v3Ctrl.text = p.val3;
      _v4Ctrl.text = p.val4;
      _v5Ctrl.text = p.val5;
      _unitCtrl.text = p.unit;
      if (p.storyType == 0) {
        _sumScale = p.val3.isEmpty ? '1' : p.val3;
        _prodScale = p.val4.isEmpty ? '1' : p.val4;
      }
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
            'Please enter a quadratic word problem or upload an image.',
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
      You are a strict JSON extractor for SS1 Word Problems Leading to Quadratic Equations.
      Choose storyType:
      - 0: Sum & Product (val1=givenSum, val2=givenProduct, val3=sumScale like "1" or "1/2", val4=prodScale like "1", "2", "1/4", val5=optional subtracted bad items from bigger).
      - 1: Difference & Product (val1=difference, val2=product).
      - 2: Rectangle Area & Perimeter (val1=perimeter, val2=area).
      - 3: Difference & Sum of Squares (val1=difference, val2=sumOfSquares).
      - 4: Difference & Difference of Squares (val1=difference, val2=diffOfSquares).
      - 5: Cut-Off Poles (val1=cutFromEach, val2=presentSum, val3=origProduct).
      - 6: Single Number Sentence a*x^2 + b*x = c*x + d (val1=a, val2=b, val3=c, val4=d).
      Also extract unit (e.g. "cm", "m", "years", "oranges", or "").

      Return ONLY valid JSON:
      {"storyType": 2, "val1": "60", "val2": "161", "val3": "", "val4": "", "val5": "", "unit": "cm"}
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

      final int st = ((jsonMap['storyType'] as num?)?.toInt() ?? 0).clamp(0, 6);
      setState(() {
        _storyType = st;
        _v1Ctrl.text = (jsonMap['val1'] ?? '').toString();
        _v2Ctrl.text = (jsonMap['val2'] ?? '').toString();
        _v3Ctrl.text = (jsonMap['val3'] ?? '').toString();
        _v4Ctrl.text = (jsonMap['val4'] ?? '').toString();
        _v5Ctrl.text = (jsonMap['val5'] ?? '').toString();
        _unitCtrl.text = (jsonMap['unit'] ?? '').toString();
        if (st == 0) {
          _sumScale = _v3Ctrl.text.trim().isEmpty ? '1' : _v3Ctrl.text.trim();
          _prodScale = _v4Ctrl.text.trim().isEmpty ? '1' : _v4Ctrl.text.trim();
        }
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please tap a Story Card or preset in the Visual Builder.',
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
      _result = QuadraticWordProblemsLogic.solve(
        storyType: _storyType,
        val1Raw: _v1Ctrl.text,
        val2Raw: _v2Ctrl.text,
        val3Raw: _storyType == 0 ? _sumScale : _v3Ctrl.text,
        val4Raw: _storyType == 0 ? _prodScale : _v4Ctrl.text,
        val5Raw: _v5Ctrl.text,
        unitRaw: _unitCtrl.text,
        contextName: _contextName,
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_result != null && _result!.valid) {
        _canvasTransformController.value = Matrix4.identity();
      }
    });
  }

  String _buildLivePreviewLaTeX() {
    String s(TextEditingController c) =>
        c.text.trim().isEmpty ? '\\square' : c.text.trim();

    switch (_storyType) {
      case 0:
        final String sPre = _sumScale == '1' ? '' : '${MathInputSanitizer.termToLaTeX(_sumScale)}';
        final String pPre = _prodScale == '1' ? '' : '${MathInputSanitizer.termToLaTeX(_prodScale)}';
        return '$sPre(x + y) = ${s(_v1Ctrl)}, \\quad $pPre(xy) = ${s(_v2Ctrl)}';
      case 1:
        return 'x(x + ${s(_v1Ctrl)}) = ${s(_v2Ctrl)}';
      case 2:
        return '2(L + B) = ${s(_v1Ctrl)}, \\quad L \\times B = ${s(_v2Ctrl)}';
      case 3:
        return 'x^2 + (x + ${s(_v1Ctrl)})^2 = ${s(_v2Ctrl)}';
      case 4:
        return '(x + ${s(_v1Ctrl)})^2 - x^2 = ${s(_v2Ctrl)}';
      case 5:
        return '(x - ${s(_v1Ctrl)}) + (y - ${s(_v1Ctrl)}) = ${s(_v2Ctrl)}, \\quad xy = ${s(_v3Ctrl)}';
      default:
        return '${s(_v1Ctrl)}x^2 + ${s(_v2Ctrl)}x = ${s(_v3Ctrl)}x + (${s(_v4Ctrl)})';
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
    const presets = QuadraticWordProblemsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & WAEC Quadratic Word Problems (1-Tap):",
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
                    Icons.menu_book_rounded,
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

  Widget _buildStoryCards() {
    const List<({int id, String title, IconData icon})> stories = [
      (id: 0, title: 'Sum &\nProduct', icon: Icons.add_circle_outline),
      (id: 1, title: 'Difference &\nProduct', icon: Icons.straighten_rounded),
      (id: 2, title: 'Rectangle\nArea & Perim.', icon: Icons.crop_landscape_rounded),
      (id: 3, title: 'Ages &\nSum of Sq.', icon: Icons.people_outline_rounded),
      (id: 4, title: 'Heights &\nDiff. of Sq.', icon: Icons.height_rounded),
      (id: 5, title: 'Cut-Off\nPoles', icon: Icons.content_cut_rounded),
      (id: 6, title: 'Number\nSentence', icon: Icons.tag_rounded),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Story Type That Matches Your Word Problem:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: stories.map((st) {
              final bool sel = _storyType == st.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _storyType = st.id;
                      _clearSlots();
                    });
                  },
                  child: Container(
                    width: 112,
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
                        Icon(
                          st.icon,
                          size: 22,
                          color: sel ? Colors.amberAccent : Colors.deepPurple,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          st.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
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

  Widget _buildStoryInputs() {
    Widget slot(
        TextEditingController ctrl,
        String label,
        String hint,
        ) =>
        MathSlotBox(
          controller: ctrl,
          label: label,
          hint: hint,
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
            label: 'Live Story-to-Algebra Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Just fill in the plain numbers from your story — we build and solve the quadratic step by step!',
          ),
          const SizedBox(height: 14),
          _buildSectionTitle("2. Enter the Numbers From Your Word Problem:"),
          const SizedBox(height: 10),
          if (_storyType == 0) ...[
            Row(
              children: [
                Expanded(child: slot(_v1Ctrl, 'Given Sum Value', 'e.g. 13 or 22')),
                const SizedBox(width: 10),
                Expanded(child: slot(_v2Ctrl, 'Given Product Value', 'e.g. 40 or 120')),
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
                        'Sum Clue Type:',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple.shade700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        children: [
                          (k: '1', l: 'Exact Sum'),
                          (k: '1/2', l: 'Half Sum'),
                        ].map((o) {
                          final bool sel = _sumScale == o.k;
                          return ChoiceChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              o.l,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: sel ? Colors.white : Colors.deepPurple,
                              ),
                            ),
                            selected: sel,
                            selectedColor: Colors.deepPurple,
                            backgroundColor: Colors.white,
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _sumScale = o.k),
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
                        'Product Clue Type:',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple.shade700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        children: [
                          (k: '1', l: 'Exact'),
                          (k: '2', l: 'Twice'),
                          (k: '1/4', l: '1/4'),
                        ].map((o) {
                          final bool sel = _prodScale == o.k;
                          return ChoiceChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              o.l,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: sel ? Colors.white : Colors.deepPurple,
                              ),
                            ),
                            selected: sel,
                            selectedColor: Colors.deepPurple,
                            backgroundColor: Colors.white,
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _prodScale = o.k),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: slot(
                    _v5Ctrl,
                    'Bad / Removed from Bigger (Opt)',
                    'e.g. 5 (bad oranges)',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_unitCtrl, 'Unit (Opt)', 'oranges'),
                ),
              ],
            ),
          ] else if (_storyType == 1) ...[
            Row(
              children: [
                Expanded(child: slot(_v1Ctrl, 'Difference', 'e.g. 5')),
                const SizedBox(width: 8),
                Expanded(child: slot(_v2Ctrl, 'Product', 'e.g. 66')),
                const SizedBox(width: 8),
                Expanded(child: slot(_unitCtrl, 'Unit (Opt)', 'cm')),
              ],
            ),
          ] else if (_storyType == 2) ...[
            Row(
              children: [
                Expanded(child: slot(_v1Ctrl, 'Perimeter (P)', 'e.g. 24 or 60')),
                const SizedBox(width: 8),
                Expanded(child: slot(_v2Ctrl, 'Area (A)', 'e.g. 35 or 161')),
                const SizedBox(width: 8),
                Expanded(child: slot(_unitCtrl, 'Unit', 'm or cm')),
              ],
            ),
          ] else if (_storyType == 3) ...[
            Row(
              children: [
                Expanded(child: slot(_v1Ctrl, 'Difference (Exceeds by)', 'e.g. 15')),
                const SizedBox(width: 8),
                Expanded(child: slot(_v2Ctrl, 'Sum of Squares', 'e.g. 725')),
                const SizedBox(width: 8),
                Expanded(child: slot(_unitCtrl, 'Unit', 'years')),
              ],
            ),
          ] else if (_storyType == 4) ...[
            Row(
              children: [
                Expanded(child: slot(_v1Ctrl, 'Difference', 'e.g. 9')),
                const SizedBox(width: 8),
                Expanded(child: slot(_v2Ctrl, 'Difference of Squares', 'e.g. 120')),
                const SizedBox(width: 8),
                Expanded(child: slot(_unitCtrl, 'Unit (Opt)', 'cm')),
              ],
            ),
          ] else if (_storyType == 5) ...[
            Row(
              children: [
                Expanded(child: slot(_v1Ctrl, 'Cut From Each', 'e.g. 2')),
                const SizedBox(width: 8),
                Expanded(child: slot(_v2Ctrl, 'Present Sum', 'e.g. 30')),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: slot(_v3Ctrl, 'Original Product (Before Cutting)', 'e.g. 285'),
                ),
                const SizedBox(width: 8),
                Expanded(child: slot(_unitCtrl, 'Unit', 'cm')),
              ],
            ),
          ] else ...[
            Row(
              children: [
                Expanded(child: slot(_v1Ctrl, 'LHS x² Coeff', '0 or 1')),
                const SizedBox(width: 8),
                Expanded(child: slot(_v2Ctrl, 'LHS x Coeff', 'e.g. 4')),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: slot(_v3Ctrl, 'RHS x Coeff', 'e.g. 7')),
                const SizedBox(width: 8),
                Expanded(child: slot(_v4Ctrl, 'RHS Constant', 'e.g. -27')),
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
                  "🧩 Story Builder",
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
                    "Snap a photo or type any quadratic word problem in plain English — we'll translate and solve it step-by-step!",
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
            maxLines: 4,
            decoration: InputDecoration(
              labelText: "Quadratic Word Problem",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. The perimeter of a rectangular table top is 60 cm and its area is 161 cm². Find the length and breadth.",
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
                "Translate & Solve Word Problem",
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
          _buildStoryCards(),
          const SizedBox(height: 14),
          _buildStoryInputs(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: const Icon(Icons.menu_book_rounded, color: Colors.white),
            label: const Text(
              "Solve Word Problem Step-by-Step",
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
      QuadWordCanvasData cd,
      double canvasWidth,
      double canvasHeight,
      ) {
    Widget centerContent;
    if (cd.diagramMode == 1) {
      centerContent = CustomPaint(
        painter: _RectangleStoryPainter(data: cd),
        size: Size.infinite,
      );
    } else if (cd.diagramMode == 2) {
      centerContent = CustomPaint(
        painter: _CutOffPolesPainter(data: cd),
        size: Size.infinite,
      );
    } else {
      centerContent = Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Math.tex(
              cd.mainBoxLaTeX,
              textStyle: const TextStyle(
                fontSize: 14.0,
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
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cd.diagramMode == 0
                    ? Colors.deepPurple.shade50
                    : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: centerContent,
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
                    fontSize: 14.0,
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

    final QuadWordCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    const double canvasHeight = 475.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Visual Story Diagram & Translation:",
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
              child: _buildVisualizerArea(cd, canvasWidth, canvasHeight),
            ),
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          "2. Final Answers:",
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
                        fontSize: 17.0,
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
          "3. Mathematical Workings (Line-by-Line):",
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
          'Quadratic Word Problems',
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

/// CustomPainter drawing a crisp labelled Rectangle Diagram for Area & Perimeter word problems.
class _RectangleStoryPainter extends CustomPainter {
  final QuadWordCanvasData data;

  const _RectangleStoryPainter({required this.data});

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 12.0,
        Color color = Colors.deepPurple,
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
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 180 || h < 90) return;

    final double rectW = w * 0.56;
    final double rectH = h * 0.54;
    final Rect rect = Rect.fromCenter(
      center: Offset(w * 0.44, h * 0.50),
      width: rectW,
      height: rectH,
    );

    canvas.drawRect(rect, Paint()..color = Colors.deepPurple.shade50);
    canvas.drawRect(
      rect,
      Paint()
        ..color = Colors.deepPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );

    // Right-angle corner marker
    const double sq = 12.0;
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.bottom - sq, sq, sq),
      Paint()
        ..color = Colors.deepPurple.shade400
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    _drawText(
      canvas,
      data.rectLengthLabel,
      Offset(rect.center.dx, rect.top - 14),
      fontSize: 12.5,
      color: Colors.deepPurple.shade900,
    );
    _drawText(
      canvas,
      data.rectBreadthLabel,
      Offset(rect.right + 86, rect.center.dy),
      fontSize: 11.5,
      color: Colors.teal.shade800,
    );
    _drawText(
      canvas,
      data.rectAreaLabel,
      rect.center,
      fontSize: 14.0,
      color: Colors.green.shade800,
    );
    _drawText(
      canvas,
      data.rectPerimLabel,
      Offset(rect.center.dx, rect.bottom + 15),
      fontSize: 11.5,
      color: Colors.orange.shade900,
    );
  }

  @override
  bool shouldRepaint(covariant _RectangleStoryPainter oldDelegate) => true;
}

/// CustomPainter drawing Two Unequal Poles with dashed red cut-off pieces at each end!
class _CutOffPolesPainter extends CustomPainter {
  final QuadWordCanvasData data;

  const _CutOffPolesPainter({required this.data});

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.5,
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
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w < 220 || h < 100) return;

    void drawPole({
      required double y,
      required double totalW,
      required String origLabel,
      required String remLabel,
      required Color barColor,
    }) {
      const double startX = 40.0;
      const double barH = 26.0;
      const double cutW = 54.0;
      final double remW = math.max(totalW - cutW, 80.0);

      final Rect remRect = Rect.fromLTWH(startX, y, remW, barH);
      final Rect cutRect = Rect.fromLTWH(startX + remW, y, cutW, barH);

      canvas.drawRect(remRect, Paint()..color = barColor.withOpacity(0.18));
      canvas.drawRect(
        remRect,
        Paint()
          ..color = barColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );

      canvas.drawRect(cutRect, Paint()..color = Colors.red.shade50);
      canvas.drawRect(
        cutRect,
        Paint()
          ..color = Colors.red.shade600
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );

      // Cut divider line
      canvas.drawLine(
        Offset(startX + remW, y - 6),
        Offset(startX + remW, y + barH + 6),
        Paint()
          ..color = Colors.red.shade700
          ..strokeWidth = 2.2,
      );

      _drawText(
        canvas,
        origLabel,
        Offset(startX + totalW / 2, y - 13),
        fontSize: 11.5,
        color: Colors.deepPurple.shade900,
      );
      _drawText(
        canvas,
        remLabel,
        remRect.center,
        fontSize: 11.0,
        color: barColor,
      );
      _drawText(
        canvas,
        data.poleCutLabel,
        cutRect.center,
        fontSize: 10.5,
        color: Colors.red.shade800,
      );
    }

    drawPole(
      y: h * 0.24,
      totalW: w * 0.78,
      origLabel: data.pole1OrigLabel,
      remLabel: data.pole1RemLabel,
      barColor: Colors.deepPurple,
    );
    drawPole(
      y: h * 0.66,
      totalW: w * 0.62,
      origLabel: data.pole2OrigLabel,
      remLabel: data.pole2RemLabel,
      barColor: Colors.teal.shade700,
    );
  }

  @override
  bool shouldRepaint(covariant _CutOffPolesPainter oldDelegate) => true;
}