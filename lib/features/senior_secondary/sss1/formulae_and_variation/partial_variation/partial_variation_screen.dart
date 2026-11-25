import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'partial_variation_logic.dart';
import 'partial_variation_models.dart';

class PartialVariationScreen extends StatefulWidget {
  const PartialVariationScreen({super.key});

  @override
  State<PartialVariationScreen> createState() => _PartialVariationScreenState();
}

class _PartialVariationScreenState extends State<PartialVariationScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Manual Builder
  int _modelType = 0;
  // 0: y = a + bx
  // 1: y = a + bx²
  // 2: y = a + b/x
  // 3: y = ax + bx²

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _varYCtrl = TextEditingController();
  final TextEditingController _varXCtrl = TextEditingController();
  final TextEditingController _x1Ctrl = TextEditingController();
  final TextEditingController _y1Ctrl = TextEditingController();
  final TextEditingController _x2Ctrl = TextEditingController();
  final TextEditingController _y2Ctrl = TextEditingController();
  final TextEditingController _qXCtrl = TextEditingController();
  final TextEditingController _qYCtrl = TextEditingController();
  final TextEditingController _feeCtrl = TextEditingController();

  PartialVarResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _varYCtrl.dispose();
    _varXCtrl.dispose();
    _x1Ctrl.dispose();
    _y1Ctrl.dispose();
    _x2Ctrl.dispose();
    _y2Ctrl.dispose();
    _qXCtrl.dispose();
    _qYCtrl.dispose();
    _feeCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _applyPreset(PartialVarPreset p) {
    setState(() {
      _modelType = p.modelType;
      _varYCtrl.text = p.varY;
      _varXCtrl.text = p.varX;
      _x1Ctrl.text = p.x1;
      _y1Ctrl.text = p.y1;
      _x2Ctrl.text = p.x2;
      _y2Ctrl.text = p.y2;
      _qXCtrl.text = p.queryX;
      _qYCtrl.text = p.queryY;
      _feeCtrl.text = p.breakEvenFee;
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
          content: Text('Please enter a partial variation question or upload an image.'),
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
      You are a strict JSON extractor for SS1 Partial Variation.
      - modelType: 0 for y = a + bx, 1 for y = a + bx^2, 2 for y = a + b/x, 3 for y = ax + bx^2.
      - varY, varX: single variable letters.
      - x1, y1: first known pair. x2, y2: second known pair.
      - queryX: new x to find y ("" if none). queryY: new y to find x ("" if none).
      - breakEvenFee: optional unit fee for break-even without loss ("" if none).

      Return ONLY valid JSON:
      {"modelType": 1, "varY": "r", "varX": "v", "x1": "30", "y1": "190", "x2": "50", "y2": "350", "queryX": "", "queryY": "302.5", "breakEvenFee": ""}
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
        _modelType = ((jsonMap['modelType'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _varYCtrl.text = (jsonMap['varY'] ?? 'y').toString();
        _varXCtrl.text = (jsonMap['varX'] ?? 'x').toString();
        _x1Ctrl.text = (jsonMap['x1'] ?? '').toString();
        _y1Ctrl.text = (jsonMap['y1'] ?? '').toString();
        _x2Ctrl.text = (jsonMap['x2'] ?? '').toString();
        _y2Ctrl.text = (jsonMap['y2'] ?? '').toString();
        _qXCtrl.text = (jsonMap['queryX'] ?? '').toString();
        _qYCtrl.text = (jsonMap['queryY'] ?? '').toString();
        _feeCtrl.text = (jsonMap['breakEvenFee'] ?? '').toString();
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'AI extraction failed. Please select a WAEC preset or use the Manual Builder.'),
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
      _result = PartialVariationLogic.solve(
        modelType: _modelType,
        varYRaw: _varYCtrl.text,
        varXRaw: _varXCtrl.text,
        x1Raw: _x1Ctrl.text,
        y1Raw: _y1Ctrl.text,
        x2Raw: _x2Ctrl.text,
        y2Raw: _y2Ctrl.text,
        queryXRaw: _qXCtrl.text,
        queryYRaw: _qYCtrl.text,
        breakEvenFeeRaw: _modelType == 0 ? _feeCtrl.text : '',
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_result != null && _result!.valid) {
        _canvasTransformController.value = Matrix4.identity();
      }
    });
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
    final RegExp inlineMathReg = RegExp(r'\$([^$]+)\$');
    final Iterable<RegExpMatch> matches = inlineMathReg.allMatches(text);
    if (matches.isEmpty) return Text(text, style: style);

    final List<InlineSpan> spans = [];
    int lastEnd = 0;
    for (final RegExpMatch m in matches) {
      if (m.start > lastEnd) {
        spans.add(
            TextSpan(text: text.substring(lastEnd, m.start), style: style));
      }
      final String latexExpr = (m.group(1) ?? '').trim();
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
      lastEnd = m.end;
    }
    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd), style: style));
    }
    return Text.rich(TextSpan(children: spans));
  }

  Widget _buildTextField(
      TextEditingController controller,
      String label, {
        String? hint,
      }) {
    return TextField(
      controller: controller,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Colors.deepPurple,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.deepPurple.shade700, fontSize: 12),
        hintText: hint,
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
        const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.deepPurple.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
        ),
      ),
    );
  }

  Widget _buildPresetsBar() {
    const presets = PartialVariationLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Optional Quick-Load Practice & WAEC Examples:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: presets.map((p) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ActionChip(
                  avatar: const Icon(Icons.stacked_line_chart_rounded,
                      size: 16, color: Colors.deepPurple),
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

  Widget _buildModelSelector() {
    const List<Map<String, dynamic>> models = [
      {'idx': 0, 'label': 'y = a + bx (Linear)'},
      {'idx': 1, 'label': 'y = a + bx² (Square)'},
      {'idx': 2, 'label': 'y = a + b/x (Inverse)'},
      {'idx': 3, 'label': 'y = ax + bx² (Two-Term)'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Select Partial Variation Model:"),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: models.map((m) {
            final int idx = m['idx'] as int;
            final bool sel = _modelType == idx;
            return ChoiceChip(
              label: Text(
                m['label'] as String,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: sel ? Colors.white : Colors.deepPurple,
                ),
              ),
              selected: sel,
              selectedColor: Colors.deepPurple,
              backgroundColor: Colors.deepPurple.shade50,
              side: BorderSide(
                color: sel ? Colors.deepPurple : Colors.deepPurple.shade200,
              ),
              showCheckmark: false,
              onSelected: (_) => setState(() => _modelType = idx),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildModeSpecificForm() {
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
          _buildSectionTitle("2. Variable Names & Two Known Data Pairs:"),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _buildTextField(_varYCtrl, "Left Var (e.g. c, r, y)", hint: "y")),
              const SizedBox(width: 8),
              Expanded(child: _buildTextField(_varXCtrl, "Right Var (e.g. d, v, x)", hint: "x")),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _buildTextField(_x1Ctrl, "Pair 1: x₁", hint: "e.g. 2 or 300")),
              const SizedBox(width: 8),
              Expanded(child: _buildTextField(_y1Ctrl, "Pair 1: y₁", hint: "e.g. 16 or 1250")),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _buildTextField(_x2Ctrl, "Pair 2: x₂", hint: "e.g. 7 or 1200")),
              const SizedBox(width: 8),
              Expanded(child: _buildTextField(_y2Ctrl, "Pair 2: y₂", hint: "e.g. 31 or 3500")),
            ],
          ),
          const SizedBox(height: 12),
          _buildSectionTitle("3. Optional Follow-Up Queries & Break-Even Fee:"),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildTextField(_qXCtrl, "Find y when x = (Opt.)", hint: "e.g. 1600")),
              const SizedBox(width: 8),
              Expanded(child: _buildTextField(_qYCtrl, "Find x when y = (Opt.)", hint: "e.g. 302.5")),
            ],
          ),
          if (_modelType == 0) ...[
            const SizedBox(height: 10),
            _buildTextField(
              _feeCtrl,
              "Unit Fee for Break-Even Without Loss (Optional, e.g. 360)",
              hint: "Solves Fee·x ≥ a + bx for least whole x",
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
                  "📷 AI Vision",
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
                  "🛠️ Manual Builder",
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
                    "Snap a photo or type any WAEC/SS1 Partial Variation word problem!",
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
                const Text("Image Attached",
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.green)),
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
              labelText: "Partial Variation Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Resistance r is partly constant and partly proportional to v². When v=30, r=190; when v=50, r=350. Find v when r=302.5.",
              border:
              OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),
          if (_isLoadingAI)
            const Center(
                child: CircularProgressIndicator(color: Colors.deepPurple))
          else
            ElevatedButton.icon(
              onPressed: _solveWithAI,
              icon: const Icon(Icons.auto_awesome, color: Colors.white),
              label: const Text(
                "Extract & Solve Partial Variation",
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: Colors.deepPurple,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
        ] else ...[
          _buildPresetsBar(),
          const SizedBox(height: 16),
          _buildModelSelector(),
          const SizedBox(height: 16),
          _buildModeSpecificForm(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: const Icon(Icons.stacked_line_chart_rounded, color: Colors.white),
            label: const Text(
              "Solve Simultaneous Partial Variation Step-by-Step",
              style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
              backgroundColor: Colors.deepPurple,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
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
      PartialVarCanvasData cd,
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
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: CustomPaint(
                painter: _PartialVariationGraphPainter(data: cd),
                size: Size.infinite,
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
                color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final PartialVarCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 640.0);
    const double canvasHeight = 490.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Partial Variation Curve:",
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
                  color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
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
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding:
              const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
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
                              padding:
                              const EdgeInsets.symmetric(vertical: 5.0),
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
          'Partial Variation',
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

/// CustomPainter plotting the Partial Variation curve (a + bx, a + bx², a + b/x, or ax + bx²)
/// with fixed intercept highlight (a), both given pairs, and optional predicted target point.
class _PartialVariationGraphPainter extends CustomPainter {
  final PartialVarCanvasData data;

  const _PartialVariationGraphPainter({required this.data});

  void _drawText(
      Canvas canvas,
      String text,
      Offset pos, {
        double fontSize = 10.0,
        Color color = Colors.black87,
        bool centerX = false,
        bool alignRight = false,
        bool centerY = false,
      }) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    double dx = pos.dx;
    double dy = pos.dy;
    if (centerX) dx -= tp.width / 2;
    if (alignRight) dx -= tp.width;
    if (centerY) dy -= tp.height / 2;
    tp.paint(canvas, Offset(dx, dy));
  }

  double _evalY(double x) {
    if (data.modelType == 0) return data.aVal + data.bVal * x;
    if (data.modelType == 1) return data.aVal + data.bVal * x * x;
    if (data.modelType == 2) return data.aVal + data.bVal / x;
    return data.aVal * x + data.bVal * x * x;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const double padL = 56.0;
    const double padR = 26.0;
    const double padT = 20.0;
    const double padB = 34.0;

    final double plotW = size.width - padL - padR;
    final double plotH = size.height - padT - padB;
    if (plotW <= 40 || plotH <= 40) return;

    final double maxX = math.max(
      math.max(data.x1.abs(), data.x2.abs()),
      math.max((data.x3 ?? 0).abs(), 1.0),
    ) *
        1.20;

    final List<double> sampleYs = [
      data.y1,
      data.y2,
      if (data.y3 != null) data.y3!,
      if (data.modelType != 2) data.aVal,
      0.0,
    ];
    double minY = sampleYs.reduce(math.min);
    double maxY = sampleYs.reduce(math.max);
    if (minY > 0) minY = 0;
    final double ySpan = math.max(maxY - minY, 1.0);
    maxY += ySpan * 0.12;
    if (minY < 0) minY -= ySpan * 0.12;

    Offset toCanvas(double x, double y) => Offset(
      padL + (x / maxX).clamp(0.0, 1.0) * plotW,
      padT + (1.0 - ((y - minY) / (maxY - minY)).clamp(0.0, 1.0)) * plotH,
    );

    // Gridlines
    final Paint gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1.0;
    for (int i = 0; i <= 4; i++) {
      final double gx = maxX * i / 4;
      final double gy = minY + (maxY - minY) * i / 4;
      canvas.drawLine(toCanvas(gx, minY), toCanvas(gx, maxY), gridPaint);
      canvas.drawLine(toCanvas(0, gy), toCanvas(maxX, gy), gridPaint);
      if (i > 0) {
        _drawText(canvas, gx.toStringAsFixed(1),
            Offset(toCanvas(gx, minY).dx, padT + plotH + 6),
            fontSize: 9.0, centerX: true);
      }
      _drawText(canvas, gy.toStringAsFixed(0),
          Offset(padL - 6, toCanvas(0, gy).dy),
          fontSize: 9.0, alignRight: true, centerY: true);
    }

    // Axes
    final Paint axisPaint = Paint()
      ..color = Colors.deepPurple.shade800
      ..strokeWidth = 2.0;
    final double zeroY = toCanvas(0, 0).dy;
    canvas.drawLine(Offset(padL, zeroY), Offset(padL + plotW + 8, zeroY), axisPaint);
    canvas.drawLine(Offset(padL, padT + plotH), Offset(padL, padT - 6), axisPaint);

    _drawText(canvas, '${data.varY}-axis', Offset(padL + 6, 2),
        fontSize: 11, color: Colors.deepPurple.shade900);
    _drawText(canvas, '${data.varX}-axis',
        Offset(padL + plotW, padT + plotH + 18),
        fontSize: 11, color: Colors.deepPurple.shade900, alignRight: true);

    // Smooth Curve
    final Path path = Path();
    bool started = false;
    final int startStep = data.modelType == 2 ? 2 : 0;
    for (int s = startStep; s <= 120; s++) {
      final double x = maxX * s / 120.0;
      final double y = _evalY(x);
      if (y < minY || y > maxY) continue;
      final Offset pt = toCanvas(x, y);
      if (!started) {
        path.moveTo(pt.dx, pt.dy);
        started = true;
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.deepPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8,
    );

    // Highlight fixed intercept (0, a) for models 0 and 1
    if ((data.modelType == 0 || data.modelType == 1) &&
        data.aVal >= minY &&
        data.aVal <= maxY) {
      final Offset pa = toCanvas(0, data.aVal);
      canvas.drawCircle(pa, 5.0, Paint()..color = Colors.orange.shade800);
      _drawText(canvas, 'a=${data.aVal.toStringAsFixed(0)}',
          Offset(pa.dx + 8, pa.dy - 10),
          fontSize: 9.5, color: Colors.orange.shade900);
    }

    // Plot Given Pair 1 & Pair 2 in Blue
    for (final pt in [(x: data.x1, y: data.y1), (x: data.x2, y: data.y2)]) {
      final Offset p = toCanvas(pt.x, pt.y);
      canvas.drawCircle(p, 5.5, Paint()..color = Colors.blue.shade800);
      _drawText(
        canvas,
        '(${pt.x.toStringAsFixed(0)}, ${pt.y.toStringAsFixed(0)})',
        Offset(math.min(p.dx + 6, padL + plotW - 58), math.max(p.dy - 14, padT + 4)),
        fontSize: 9.5,
        color: Colors.blue.shade900,
      );
    }

    // Plot Queried Point in Green
    if (data.x3 != null && data.y3 != null) {
      final Offset p3 = toCanvas(data.x3!, data.y3!);
      canvas.drawCircle(p3, 6.0, Paint()..color = Colors.green.shade800);
      canvas.drawCircle(p3, 2.5, Paint()..color = Colors.white);
      _drawText(
        canvas,
        '(${data.x3!.toStringAsFixed(1)}, ${data.y3!.toStringAsFixed(1)})',
        Offset(math.min(p3.dx + 6, padL + plotW - 64), math.max(p3.dy + 6, padT + 14)),
        fontSize: 10.0,
        color: Colors.green.shade900,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PartialVariationGraphPainter oldDelegate) => true;
}