import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'joint_variation_logic.dart';
import 'joint_variation_models.dart';

class JointVariationScreen extends StatefulWidget {
  const JointVariationScreen({super.key});

  @override
  State<JointVariationScreen> createState() => _JointVariationScreenState();
}

class _JointVariationScreenState extends State<JointVariationScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Builder
  int _mode = 0; // 0: Combined/Joint Variation Solver, 1: WAEC Percentage Change
  String _pow1 = '1'; // '1', '2', '3', '1/2', '-1', '-2', '-3', '-1/2'
  String _pow2 = '-2';

  // Mode 0 kid-friendly follow-up selector: 'none', 'y', 'x1', 'x2'
  String _queryUnknown = 'none';

  // Mode 1 kid-friendly percentage direction signs ('+' = Increase, '-' = Decrease)
  String _pctSign1 = '+';
  String _pctSign2 = '+';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _varYCtrl = TextEditingController();
  final TextEditingController _var1Ctrl = TextEditingController();
  final TextEditingController _var2Ctrl = TextEditingController();
  final TextEditingController _y1Ctrl = TextEditingController();
  final TextEditingController _x1InitCtrl = TextEditingController();
  final TextEditingController _x2InitCtrl = TextEditingController();
  final TextEditingController _qYCtrl = TextEditingController();
  final TextEditingController _qX1Ctrl = TextEditingController();
  final TextEditingController _qX2Ctrl = TextEditingController();

  JointVarResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _varYCtrl.dispose();
    _var1Ctrl.dispose();
    _var2Ctrl.dispose();
    _y1Ctrl.dispose();
    _x1InitCtrl.dispose();
    _x2InitCtrl.dispose();
    _qYCtrl.dispose();
    _qX1Ctrl.dispose();
    _qX2Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  bool _isUnknownToken(String raw) {
    final String s = raw.trim().toLowerCase();
    return s.isEmpty || s == 'x' || s == '?' || s == 'find';
  }

  void _setPctField(
      String raw,
      void Function(String sign) setSign,
      TextEditingController ctrl,
      ) {
    final String s = raw.trim().replaceAll('−', '-').replaceAll('%', '');
    if (s.isEmpty) {
      setSign('+');
      ctrl.text = '';
    } else if (s.startsWith('-')) {
      setSign('-');
      ctrl.text = s.substring(1).trim();
    } else if (s.startsWith('+')) {
      setSign('+');
      ctrl.text = s.substring(1).trim();
    } else {
      setSign('+');
      ctrl.text = s;
    }
  }

  String _assembledSignedPct(String sign, String raw) {
    final String mag = raw.trim().replaceAll('−', '-').replaceAll('%', '');
    if (mag.isEmpty) return '';
    if (mag.startsWith('-') || mag.startsWith('+')) return mag;
    return '$sign$mag';
  }

  void _applyPreset(JointVarPreset p) {
    setState(() {
      _mode = p.mode;
      _varYCtrl.text = p.varY;
      _var1Ctrl.text = p.varX1;
      _var2Ctrl.text = p.varX2;
      _pow1 = p.pow1;
      _pow2 = p.pow2;
      _y1Ctrl.text = p.y1;
      _x1InitCtrl.text = p.x1Init;
      _x2InitCtrl.text = p.x2Init;

      if (p.mode == 1) {
        _queryUnknown = 'none';
        _qYCtrl.clear();
        _setPctField(p.qX1, (s) => _pctSign1 = s, _qX1Ctrl);
        _setPctField(p.qX2, (s) => _pctSign2 = s, _qX2Ctrl);
      } else {
        final bool hasAny = p.qY.trim().isNotEmpty ||
            p.qX1.trim().isNotEmpty ||
            p.qX2.trim().isNotEmpty;
        if (!hasAny) {
          _queryUnknown = 'none';
          _qYCtrl.clear();
          _qX1Ctrl.clear();
          _qX2Ctrl.clear();
        } else if (_isUnknownToken(p.qY)) {
          _queryUnknown = 'y';
          _qYCtrl.clear();
          _qX1Ctrl.text = p.qX1;
          _qX2Ctrl.text = p.qX2;
        } else if (_isUnknownToken(p.qX1)) {
          _queryUnknown = 'x1';
          _qYCtrl.text = p.qY;
          _qX1Ctrl.clear();
          _qX2Ctrl.text = p.qX2;
        } else {
          _queryUnknown = 'x2';
          _qYCtrl.text = p.qY;
          _qX1Ctrl.text = p.qX1;
          _qX2Ctrl.clear();
        }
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
            'Please enter a joint variation question or upload an image.',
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
      You are a strict JSON extractor for SS1 Joint / Combined Variation (y = k * x1^pow1 * x2^pow2).
      - mode: 0 for standard/combined joint variation, 1 for percentage change.
      - varY, varX1, varX2: single variable letters.
      - pow1, pow2: one of "1", "2", "3", "1/2", "-1", "-2", "-3", "-1/2" (negative means inversely proportional!).
      - y1, x1Init, x2Init: initial known values (mode 0).
      - qY, qX1, qX2: follow-up query values (put "x" for the unknown in mode 0; put signed % changes in qX1 & qX2 in mode 1).

      Return ONLY valid JSON:
      {"mode": 0, "varY": "x", "varX1": "y", "varX2": "z", "pow1": "3", "pow2": "-2", "y1": "108", "x1Init": "3", "x2Init": "4", "qY": "4000", "qX1": "10", "qX2": "x"}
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

      const validPows = ['1', '2', '3', '1/2', '-1', '-2', '-3', '-1/2'];
      final int extractedMode =
      ((jsonMap['mode'] as num?)?.toInt() ?? 0).clamp(0, 1);
      final String qY = (jsonMap['qY'] ?? '').toString();
      final String qX1 = (jsonMap['qX1'] ?? '').toString();
      final String qX2 = (jsonMap['qX2'] ?? '').toString();

      setState(() {
        _mode = extractedMode;
        _varYCtrl.text = (jsonMap['varY'] ?? 'y').toString();
        _var1Ctrl.text = (jsonMap['varX1'] ?? 'x').toString();
        _var2Ctrl.text = (jsonMap['varX2'] ?? 'z').toString();
        final String p1 = (jsonMap['pow1'] ?? '1').toString();
        final String p2 = (jsonMap['pow2'] ?? '1').toString();
        if (validPows.contains(p1)) _pow1 = p1;
        if (validPows.contains(p2)) _pow2 = p2;
        _y1Ctrl.text = (jsonMap['y1'] ?? '').toString();
        _x1InitCtrl.text = (jsonMap['x1Init'] ?? '').toString();
        _x2InitCtrl.text = (jsonMap['x2Init'] ?? '').toString();

        if (extractedMode == 1) {
          _queryUnknown = 'none';
          _qYCtrl.clear();
          _setPctField(qX1, (s) => _pctSign1 = s, _qX1Ctrl);
          _setPctField(qX2, (s) => _pctSign2 = s, _qX2Ctrl);
        } else {
          final bool hasAny = qY.trim().isNotEmpty ||
              qX1.trim().isNotEmpty ||
              qX2.trim().isNotEmpty;
          if (!hasAny) {
            _queryUnknown = 'none';
            _qYCtrl.clear();
            _qX1Ctrl.clear();
            _qX2Ctrl.clear();
          } else if (_isUnknownToken(qY)) {
            _queryUnknown = 'y';
            _qYCtrl.clear();
            _qX1Ctrl.text = qX1;
            _qX2Ctrl.text = qX2;
          } else if (_isUnknownToken(qX1)) {
            _queryUnknown = 'x1';
            _qYCtrl.text = qY;
            _qX1Ctrl.clear();
            _qX2Ctrl.text = qX2;
          } else {
            _queryUnknown = 'x2';
            _qYCtrl.text = qY;
            _qX1Ctrl.text = qX1;
            _qX2Ctrl.clear();
          }
        }
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please select a WAEC/JAMB preset or use the Visual Builder.',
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

    String qYArg = '';
    String qX1Arg = '';
    String qX2Arg = '';

    if (_mode == 1) {
      qX1Arg = _assembledSignedPct(_pctSign1, _qX1Ctrl.text);
      qX2Arg = _assembledSignedPct(_pctSign2, _qX2Ctrl.text);
    } else if (_queryUnknown != 'none') {
      qYArg = _queryUnknown == 'y' ? 'x' : _qYCtrl.text;
      qX1Arg = _queryUnknown == 'x1' ? 'x' : _qX1Ctrl.text;
      qX2Arg = _queryUnknown == 'x2' ? 'x' : _qX2Ctrl.text;
    }

    setState(() {
      _result = JointVariationLogic.solve(
        mode: _mode,
        varYRaw: _varYCtrl.text,
        varX1Raw: _var1Ctrl.text,
        varX2Raw: _var2Ctrl.text,
        pow1: _pow1,
        pow2: _pow2,
        y1Raw: _y1Ctrl.text,
        x1InitRaw: _x1InitCtrl.text,
        x2InitRaw: _x2InitCtrl.text,
        qYRaw: qYArg,
        qX1Raw: qX1Arg,
        qX2Raw: qX2Arg,
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_result != null && _result!.valid) {
        _canvasTransformController.value = Matrix4.identity();
      }
    });
  }

  String _activeYLabel() =>
      _varYCtrl.text.trim().isEmpty ? 'y' : _varYCtrl.text.trim()[0];
  String _active1Label() =>
      _var1Ctrl.text.trim().isEmpty ? 'x' : _var1Ctrl.text.trim()[0];
  String _active2Label() =>
      _var2Ctrl.text.trim().isEmpty ? 'z' : _var2Ctrl.text.trim()[0];

  String _formatTermForPreview(String varTex, String powKey) {
    final String posKey = powKey.startsWith('-') ? powKey.substring(1) : powKey;
    switch (posKey) {
      case '2':
        return '$varTex^2';
      case '3':
        return '$varTex^3';
      case '1/2':
        return '\\sqrt{$varTex}';
      default:
        return varTex;
    }
  }

  /// Generates the live textbook LaTeX preview for the joint/combined variation statement!
  String _buildLivePreviewLaTeX() {
    final String vY = _varYCtrl.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(_varYCtrl.text.trim()[0]);
    final String v1 = _var1Ctrl.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(_var1Ctrl.text.trim()[0]);
    final String v2 = _var2Ctrl.text.trim().isEmpty
        ? '\\square'
        : MathInputSanitizer.termToLaTeX(_var2Ctrl.text.trim()[0]);

    final bool inv1 = _pow1.startsWith('-');
    final bool inv2 = _pow2.startsWith('-');
    final String e1 = _formatTermForPreview(v1, _pow1);
    final String e2 = _formatTermForPreview(v2, _pow2);

    final List<String> tops = [];
    final List<String> bots = [];
    if (inv1) {
      bots.add(e1);
    } else {
      tops.add(e1);
    }
    if (inv2) {
      bots.add(e2);
    } else {
      tops.add(e2);
    }

    final String rhs = bots.isEmpty
        ? tops.join('\\,')
        : '\\frac{${tops.isEmpty ? '1' : tops.join('\\,')}}{${bots.join('\\,')}}';
    return '$vY \\propto $rhs';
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

  /// Kid-friendly visual variable relation card (Direct/Top vs Inverse/Bottom + Power chips).
  Widget _buildVarRelationCard({
    required String cardTitle,
    required TextEditingController letterCtrl,
    required String letterHint,
    required String currentPowKey,
    required ValueChanged<String> onPowChanged,
  }) {
    final bool isInv = currentPowKey.startsWith('-');
    final String posKey = isInv ? currentPowKey.substring(1) : currentPowKey;
    final String letterPreview =
    letterCtrl.text.trim().isEmpty ? letterHint : letterCtrl.text.trim()[0];

    const List<({String k, String tex})> magPows = [
      (k: '1', tex: '\\square'),
      (k: '2', tex: '\\square^2'),
      (k: '3', tex: '\\square^3'),
      (k: '1/2', tex: '\\sqrt{\\square}'),
    ];

    void updateKey(bool newInv, String newPos) {
      onPowChanged(newInv ? '-$newPos' : newPos);
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isInv ? Colors.orange.shade300 : Colors.deepPurple.shade200,
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                cardTitle,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple.shade800,
                ),
              ),
              const SizedBox(width: 8),
              MathSlotBox(
                controller: letterCtrl,
                hint: letterHint,
                width: 54,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        'Direct (Top)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: !isInv ? Colors.white : Colors.deepPurple,
                        ),
                      ),
                      selected: !isInv,
                      selectedColor: Colors.deepPurple,
                      backgroundColor: Colors.deepPurple.shade50,
                      showCheckmark: false,
                      onSelected: (_) => updateKey(false, posKey),
                    ),
                    ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        'Inverse (Bottom)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isInv ? Colors.white : Colors.deepOrange,
                        ),
                      ),
                      selected: isInv,
                      selectedColor: Colors.deepOrange,
                      backgroundColor: Colors.orange.shade50,
                      showCheckmark: false,
                      onSelected: (_) => updateKey(true, posKey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Power of $letterPreview:',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
              ...magPows.map((mp) {
                final bool sel = posKey == mp.k;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Math.tex(
                    mp.tex.replaceAll('\\square', letterPreview),
                    textStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: isInv ? Colors.deepOrange : Colors.deepPurple,
                  backgroundColor: Colors.grey.shade100,
                  showCheckmark: false,
                  onSelected: (_) => updateKey(isInv, mp.k),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPresetsBar() {
    const presets = JointVariationLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load WAEC & JAMB Joint Variation Examples (1-Tap):",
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
                    Icons.hub_outlined,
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

  Widget _buildModeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Joint Variation Type:"),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              avatar: Icon(
                Icons.hub_outlined,
                size: 17,
                color: _mode == 0 ? Colors.white : Colors.deepPurple,
              ),
              label: Text(
                'Joint / Combined Law & Solver',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: _mode == 0 ? Colors.white : Colors.deepPurple,
                ),
              ),
              selected: _mode == 0,
              selectedColor: Colors.deepPurple,
              backgroundColor: Colors.deepPurple.shade50,
              side: BorderSide(
                color: _mode == 0
                    ? Colors.deepPurple
                    : Colors.deepPurple.shade200,
              ),
              showCheckmark: false,
              onSelected: (_) => setState(() => _mode = 0),
            ),
            ChoiceChip(
              avatar: Icon(
                Icons.percent_rounded,
                size: 17,
                color: _mode == 1 ? Colors.white : Colors.deepPurple,
              ),
              label: Text(
                'Percentage Change (WAEC Exam)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: _mode == 1 ? Colors.white : Colors.deepPurple,
                ),
              ),
              selected: _mode == 1,
              selectedColor: Colors.deepPurple,
              backgroundColor: Colors.deepPurple.shade50,
              side: BorderSide(
                color: _mode == 1
                    ? Colors.deepPurple
                    : Colors.deepPurple.shade200,
              ),
              showCheckmark: false,
              onSelected: (_) => setState(() => _mode = 1),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildModeSpecificForm() {
    final String yLbl = _activeYLabel();
    final String v1Lbl = _active1Label();
    final String v2Lbl = _active2Label();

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
            label: 'Live Joint Variation Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Pick Direct (Top) or Inverse (Bottom) and tap powers to match your question!',
          ),
          const SizedBox(height: 14),
          _buildSectionTitle("2. Set Your Left Variable & Right-Side Relations:"),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Left-Hand Variable:',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple.shade800,
                ),
              ),
              const SizedBox(width: 10),
              MathSlotBox(
                controller: _varYCtrl,
                hint: 'x',
                width: 66,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(width: 10),
              Text(
                'varies with:',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.grey.shade700,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildVarRelationCard(
            cardTitle: 'Var 1:',
            letterCtrl: _var1Ctrl,
            letterHint: 'y',
            currentPowKey: _pow1,
            onPowChanged: (k) => setState(() => _pow1 = k),
          ),
          const SizedBox(height: 8),
          _buildVarRelationCard(
            cardTitle: 'Var 2:',
            letterCtrl: _var2Ctrl,
            letterHint: 'z',
            currentPowKey: _pow2,
            onPowChanged: (k) => setState(() => _pow2 = k),
          ),
          const SizedBox(height: 16),
          if (_mode == 0) ...[
            _buildSectionTitle(
              "3. Enter the Known Starting Values (To Find Constant k):",
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: MathSlotBox(
                    controller: _y1Ctrl,
                    label: 'Given $yLbl',
                    hint: 'e.g. 108',
                    onChanged: () => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MathSlotBox(
                    controller: _x1InitCtrl,
                    label: 'Given $v1Lbl',
                    hint: 'e.g. 3',
                    onChanged: () => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MathSlotBox(
                    controller: _x2InitCtrl,
                    label: 'Given $v2Lbl',
                    hint: 'e.g. 4',
                    onChanged: () => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSectionTitle("4. Optional Follow-Up Question (Tap What to Find):"),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                (k: 'none', label: 'Law Only'),
                (k: 'y', label: 'Find $yLbl'),
                (k: 'x1', label: 'Find $v1Lbl'),
                (k: 'x2', label: 'Find $v2Lbl'),
              ].map((opt) {
                final bool sel = _queryUnknown == opt.k;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    opt.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor:
                  opt.k == 'none' ? Colors.deepPurple : Colors.green.shade700,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _queryUnknown = opt.k),
                );
              }).toList(),
            ),
            if (_queryUnknown != 'none') ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  if (_queryUnknown != 'y')
                    Expanded(
                      child: MathSlotBox(
                        controller: _qYCtrl,
                        label: 'New $yLbl =',
                        hint: 'e.g. 4000',
                        onChanged: () => setState(() {}),
                      ),
                    ),
                  if (_queryUnknown != 'y' && _queryUnknown != 'x1')
                    const SizedBox(width: 8),
                  if (_queryUnknown != 'x1')
                    Expanded(
                      child: MathSlotBox(
                        controller: _qX1Ctrl,
                        label: 'New $v1Lbl =',
                        hint: 'e.g. 10',
                        onChanged: () => setState(() {}),
                      ),
                    ),
                  if (_queryUnknown != 'x2') const SizedBox(width: 8),
                  if (_queryUnknown != 'x2')
                    Expanded(
                      child: MathSlotBox(
                        controller: _qX2Ctrl,
                        label: 'New $v2Lbl =',
                        hint: 'e.g. 2',
                        onChanged: () => setState(() {}),
                      ),
                    ),
                ],
              ),
            ],
          ] else ...[
            _buildSectionTitle(
              "3. Tap + (Increase) or − (Decrease) & Enter % Changes:",
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                SignTogglePill(
                  currentSign: _pctSign1,
                  onToggle: (s) => setState(() => _pctSign1 = s),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MathSlotBox(
                    controller: _qX1Ctrl,
                    label: '$v1Lbl % (${_pctSign1 == '+' ? 'Increase' : 'Decrease'})',
                    hint: 'e.g. 3 or 10',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: () => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                SignTogglePill(
                  currentSign: _pctSign2,
                  onToggle: (s) => setState(() => _pctSign2 = s),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MathSlotBox(
                    controller: _qX2Ctrl,
                    label: '$v2Lbl % (${_pctSign2 == '+' ? 'Increase' : 'Decrease'})',
                    hint: 'e.g. 3 or 20',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: () => setState(() {}),
                  ),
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
                    "Snap a photo or type any WAEC/JAMB Joint or Combined Variation question!",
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
              labelText: "Joint Variation Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. x varies directly as the cube of y and inversely as the square of z. If x = 108 when y = 3, z = 4, find z when x = 4000, y = 10.",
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
                "Extract & Solve Joint Variation",
                style: TextStyle(
                  fontSize: 17,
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
          const SizedBox(height: 16),
          _buildModeSelector(),
          const SizedBox(height: 16),
          _buildModeSpecificForm(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: const Icon(Icons.hub_rounded, color: Colors.white),
            label: const Text(
              "Solve Joint Variation Step-by-Step",
              style: TextStyle(
                fontSize: 17.0,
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
      JointVarCanvasData cd,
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
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: Math.tex(
                      cd.mainBoxLaTeX,
                      textStyle: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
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

    final JointVarCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    const double canvasHeight = 445.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Joint Variation Visualizer:",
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
          'Joint Variation',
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