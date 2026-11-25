import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'set_operations_logic.dart';
import 'set_operations_models.dart';

class SetOperationsScreen extends StatefulWidget {
  const SetOperationsScreen({super.key});

  @override
  State<SetOperationsScreen> createState() => _SetOperationsScreenState();
}

class _SetOperationsScreenState extends State<SetOperationsScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Manual Builder
  int _mode = 0;
  // 0: 2-Set Operations (μ, A, B) + Live 2-Circle Venn Diagram
  // 1: 3-Set Operations (μ, P, Q, R) + Live 3-Circle 8-Region Venn Diagram
  // 2: Set-Builder Inequalities, Quadratic Roots & Distributive Law Verifier
  String _setNames = 'A,B,C';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _uCtrl = TextEditingController();
  final TextEditingController _s1Ctrl = TextEditingController();
  final TextEditingController _s2Ctrl = TextEditingController();
  final TextEditingController _s3Ctrl = TextEditingController();

  SetOperationsResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _uCtrl.dispose();
    _s1Ctrl.dispose();
    _s2Ctrl.dispose();
    _s3Ctrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _applyPreset(SetOperationsPreset p) {
    setState(() {
      _mode = p.mode;
      _setNames = p.setNames;
      _uCtrl.text = p.universalInput;
      _s1Ctrl.text = p.set1Input;
      _s2Ctrl.text = p.set2Input;
      _s3Ctrl.text = p.set3Input;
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
              'Please enter a set operations question or upload an image.'),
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
      You are a strict JSON extractor for SS1 Operations on Sets (Union, Intersection, Complement, Disjoint, 3-Set Venn, Inequalities, Distributive Law).
      Classify into mode 0, 1, or 2:
      - mode 0 (2-Set Operations): universalInput (optional, e.g. "1..19" or "a, b, c, d, e, f, g, h"), set1Input, set2Input, set3Input="", setNames="A,B".
      - mode 1 (3-Set Operations): universalInput (optional), set1Input, set2Input, set3Input, setNames="P,Q,R" or "A,B,C".
      - mode 2 (Set-Builder Inequalities like "2 <= x < 5" OR Distributive Law proof): universalInput, set1Input, set2Input, set3Input (optional).

      Return ONLY valid JSON:
      {"mode": 1, "universalInput": "1..12", "set1Input": "2, 4, 5, 7", "set2Input": "1, 2, 5, 6, 8", "set3Input": "1, 2, 4, 6, 9", "setNames": "P,Q,R"}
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
        _mode = ((jsonMap['mode'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _uCtrl.text = (jsonMap['universalInput'] ?? '').toString();
        _s1Ctrl.text = (jsonMap['set1Input'] ?? '').toString();
        _s2Ctrl.text = (jsonMap['set2Input'] ?? '').toString();
        _s3Ctrl.text = (jsonMap['set3Input'] ?? '').toString();
        _setNames = (jsonMap['setNames'] ?? 'A,B,C').toString();
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'AI extraction failed. Please select a practice preset or use the Manual Builder.'),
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
      _result = SetOperationsLogic.solve(
        mode: _mode,
        universalInput: _uCtrl.text,
        set1Input: _s1Ctrl.text,
        set2Input: _s2Ctrl.text,
        set3Input: _mode == 0 ? '' : _s3Ctrl.text,
        setNamesRaw: _setNames,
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
        labelStyle: TextStyle(color: Colors.deepPurple.shade700, fontSize: 13),
        hintText: hint,
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
        const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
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
    const presets = SetOperationsLogic.examPresets;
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
                  avatar: const Icon(Icons.join_inner_rounded,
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

  Widget _buildModeSelector() {
    const List<Map<String, dynamic>> modes = [
      {'idx': 0, 'label': '2-Set Ops (∪, ∩, \', De Morgan)', 'icon': Icons.join_inner},
      {'idx': 1, 'label': '3-Set Ops & 8-Region Venn', 'icon': Icons.workspaces_outline},
      {'idx': 2, 'label': 'Inequalities & Distributive Proof', 'icon': Icons.rule_rounded},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Select Set Operations Mode:"),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: modes.map((m) {
            final int idx = m['idx'] as int;
            final bool sel = _mode == idx;
            return ChoiceChip(
              avatar: Icon(
                m['icon'] as IconData,
                size: 17,
                color: sel ? Colors.white : Colors.deepPurple,
              ),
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
              onSelected: (_) => setState(() {
                _mode = idx;
                _uCtrl.clear();
                _s1Ctrl.clear();
                _s2Ctrl.clear();
                _s3Ctrl.clear();
              }),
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
          _buildSectionTitle(
            _mode == 0
                ? "2. Enter Universal Set μ (Optional), Set A & Set B:"
                : (_mode == 1
                ? "2. Enter Universal Set μ (Optional) & Sets P, Q, R:"
                : "2. Enter Inequality Rules (e.g. 2 <= x < 5), Quadratics, or Rosters:"),
          ),
          const SizedBox(height: 6),
          Text(
            "Supports comma lists (1, 2, 3), ranges (1..12), inequalities (3 <= x <= 7), and quadratic roots (x^2 - 5x + 6 = 0).",
            style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 10),
          _buildTextField(
            _uCtrl,
            "Universal Set μ (Optional — leave blank if none)",
            hint: "e.g. 1..12, a,b,c,d,e,f,g,h, or 0 <= x <= 15",
          ),
          const SizedBox(height: 10),
          _buildTextField(
            _s1Ctrl,
            _mode == 1 ? "First Set (P or A)" : "Set A",
            hint: "e.g. 2, 4, 5, 7 or 1 < x < 4",
          ),
          const SizedBox(height: 10),
          _buildTextField(
            _s2Ctrl,
            _mode == 1 ? "Second Set (Q or B)" : "Set B",
            hint: "e.g. 1, 2, 5, 6, 8 or -1 <= x < 3",
          ),
          if (_mode == 1 || _mode == 2) ...[
            const SizedBox(height: 10),
            _buildTextField(
              _s3Ctrl,
              _mode == 1
                  ? "Third Set (R or C)"
                  : "Third Set C (Optional — for Distributive Law Proof)",
              hint: "e.g. 1, 2, 4, 6, 9 or -4 <= x <= 0",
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
                    "Snap a photo or type any 2-set or 3-set Union, Intersection, Complement, Inequality, or Distributive Law question!",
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
              labelText: "Operations on Sets Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Given μ={1..12}, P={2,4,5,7}, Q={1,2,5,6,8}, R={1,2,4,6,9}, draw the Venn diagram and find all intersections.",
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
                "Extract & Compute Set Operations",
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
          _buildModeSelector(),
          const SizedBox(height: 16),
          _buildModeSpecificForm(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: const Icon(Icons.join_inner_rounded, color: Colors.white),
            label: const Text(
              "Compute Operations & Draw Venn Diagram",
              style: TextStyle(
                  fontSize: 16.5,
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
      SetOperationsCanvasData cd,
      double canvasWidth,
      double canvasHeight,
      ) {
    Widget centerVisual;
    if (cd.vennType == 0) {
      centerVisual = CustomPaint(
        painter: _TwoSetUniversalVennPainter(data: cd),
        size: Size.infinite,
      );
    } else if (cd.vennType == 1) {
      centerVisual = CustomPaint(
        painter: _ThreeSetUniversalVennPainter(data: cd),
        size: Size.infinite,
      );
    } else {
      centerVisual = Center(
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
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: centerVisual,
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
                color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final SetOperationsCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    final double canvasHeight = cd.vennType == 1 ? 520.0 : 470.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Universal-Set Venn Diagram:",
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
                        fontSize: 16.5,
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
          'Operations on Sets',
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

/// CustomPainter for a Universal-Set Rectangle μ with 2 Sets (Overlapping or Disjoint).
class _TwoSetUniversalVennPainter extends CustomPainter {
  final SetOperationsCanvasData data;

  const _TwoSetUniversalVennPainter({required this.data});

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.5,
        Color color = Colors.black87,
        FontWeight weight = FontWeight.bold,
        double maxWidth = 110,
      }) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: fontSize, color: color, fontWeight: weight),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: maxWidth);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  String _formatBucket(List<String> list, {int maxItems = 8}) {
    if (list.isEmpty) return '';
    if (list.length <= maxItems) return list.join(', ');
    return '${list.take(maxItems).join(', ')}, ...';
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Universal Set μ Rectangle
    final Rect box = Rect.fromLTWH(8, 8, size.width - 16, size.height - 16);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(8)),
      Paint()..color = Colors.lime.shade50,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(8)),
      Paint()
        ..color = Colors.deepPurple.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    _drawText(
      canvas,
      'μ',
      Offset(box.right - 18, box.top + 16),
      fontSize: 16,
      color: Colors.deepPurple.shade900,
    );

    final double cx = size.width / 2;
    final double cy = size.height / 2 + 4;
    final bool isDisjoint = data.both12.isEmpty;
    final double r = math.min(size.height * 0.37, 82.0);

    final Offset c1 = Offset(isDisjoint ? cx - r * 1.20 : cx - r * 0.58, cy);
    final Offset c2 = Offset(isDisjoint ? cx + r * 1.20 : cx + r * 0.58, cy);

    // Draw translucent circles
    canvas.drawCircle(
        c1, r, Paint()..color = Colors.pink.shade200.withValues(alpha: 0.48));
    canvas.drawCircle(
        c2, r, Paint()..color = Colors.lightBlue.shade200.withValues(alpha: 0.48));

    canvas.drawCircle(
      c1,
      r,
      Paint()
        ..color = Colors.pink.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    canvas.drawCircle(
      c2,
      r,
      Paint()
        ..color = Colors.blue.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // Circle Labels
    _drawText(canvas, data.set1Name, Offset(c1.dx - r * 0.68, cy - r * 0.85),
        fontSize: 15, color: Colors.pink.shade900);
    _drawText(canvas, data.set2Name, Offset(c2.dx + r * 0.68, cy - r * 0.85),
        fontSize: 15, color: Colors.blue.shade900);

    // Place Elements in Disjoint Regions
    _drawText(
      canvas,
      _formatBucket(data.only1),
      Offset(isDisjoint ? c1.dx : c1.dx - r * 0.36, cy),
      fontSize: 11.5,
      maxWidth: r * 1.05,
    );
    if (!isDisjoint) {
      _drawText(
        canvas,
        _formatBucket(data.both12, maxItems: 5),
        Offset(cx, cy),
        fontSize: 11.5,
        color: Colors.deepPurple.shade900,
        maxWidth: r * 0.72,
      );
    }
    _drawText(
      canvas,
      _formatBucket(data.only2),
      Offset(isDisjoint ? c2.dx : c2.dx + r * 0.36, cy),
      fontSize: 11.5,
      maxWidth: r * 1.05,
    );

    // Outside Elements (A ∪ B)' along bottom-left corner inside μ
    if (data.outsideAll.isNotEmpty) {
      _drawText(
        canvas,
        _formatBucket(data.outsideAll, maxItems: 8),
        Offset(box.left + 84, box.bottom - 18),
        fontSize: 11.0,
        color: Colors.green.shade900,
        maxWidth: 160,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TwoSetUniversalVennPainter oldDelegate) => true;
}

/// CustomPainter for a Universal-Set Rectangle μ with 3 Overlapping Circles & All 8 Disjoint Regions!
class _ThreeSetUniversalVennPainter extends CustomPainter {
  final SetOperationsCanvasData data;

  const _ThreeSetUniversalVennPainter({required this.data});

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.0,
        Color color = Colors.black87,
        FontWeight weight = FontWeight.bold,
        double maxWidth = 76,
      }) {
    if (text.isEmpty) return;
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: fontSize, color: color, fontWeight: weight),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: maxWidth);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  String _fmt(List<String> list) {
    if (list.isEmpty) return '';
    if (list.length <= 4) return list.join(', ');
    return '${list.take(4).join(', ')}...';
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Universal Set μ Box (Light Green)
    final Rect box = Rect.fromLTWH(8, 6, size.width - 16, size.height - 12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(8)),
      Paint()..color = Colors.lightGreen.shade50,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(8)),
      Paint()
        ..color = Colors.deepPurple.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    _drawText(canvas, 'μ', Offset(box.right - 18, box.top + 16),
        fontSize: 15, color: Colors.deepPurple.shade900);

    final double cx = size.width / 2;
    final double cy = size.height / 2 + 4;
    final double r = math.min(size.height * 0.30, 74.0);
    final double offset = r * 0.56;

    // 3 Circle Centers: Top-Left (Set 1), Top-Right (Set 2), Bottom-Center (Set 3)
    final Offset c1 = Offset(cx - offset, cy - offset * 0.58);
    final Offset c2 = Offset(cx + offset, cy - offset * 0.58);
    final Offset c3 = Offset(cx, cy + offset * 0.78);

    // Translucent Fills
    canvas.drawCircle(
        c1, r, Paint()..color = Colors.amber.shade200.withValues(alpha: 0.45));
    canvas.drawCircle(
        c2, r, Paint()..color = Colors.pink.shade200.withValues(alpha: 0.45));
    canvas.drawCircle(
        c3, r, Paint()..color = Colors.indigo.shade200.withValues(alpha: 0.45));

    // Crisp Borders
    for (final item in [
      (c: c1, col: Colors.orange.shade900),
      (c: c2, col: Colors.pink.shade800),
      (c: c3, col: Colors.indigo.shade800),
    ]) {
      canvas.drawCircle(
        item.c,
        r,
        Paint()
          ..color = item.col
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    // Set Labels
    _drawText(canvas, data.set1Name, Offset(c1.dx - r * 0.88, c1.dy - r * 0.72),
        fontSize: 15, color: Colors.orange.shade900);
    _drawText(canvas, data.set2Name, Offset(c2.dx + r * 0.88, c2.dy - r * 0.72),
        fontSize: 15, color: Colors.pink.shade900);
    _drawText(canvas, data.set3Name, Offset(c3.dx + r * 0.96, c3.dy + r * 0.65),
        fontSize: 15, color: Colors.indigo.shade900);

    // 8 Disjoint Region Coordinates
    // 1. Center (All 3)
    _drawText(canvas, _fmt(data.allThree), Offset(cx, cy - 2),
        fontSize: 11.5, color: Colors.blue.shade900, maxWidth: 46);
    // 2. P ∩ Q ∩ R' (Top middle)
    _drawText(canvas, _fmt(data.only12Not3), Offset(cx, cy - offset * 1.05),
        fontSize: 10.5, color: Colors.deepOrange.shade900, maxWidth: 54);
    // 3. P ∩ R ∩ Q' (Lower left overlap)
    _drawText(canvas, _fmt(data.only13Not2),
        Offset(cx - offset * 0.72, cy + offset * 0.34),
        fontSize: 10.5, color: Colors.purple.shade900, maxWidth: 52);
    // 4. P' ∩ Q ∩ R (Lower right overlap)
    _drawText(canvas, _fmt(data.only23Not1),
        Offset(cx + offset * 0.72, cy + offset * 0.34),
        fontSize: 10.5, color: Colors.brown.shade900, maxWidth: 52);
    // 5. Only Set 1 (Far top-left)
    _drawText(canvas, _fmt(data.only1),
        Offset(c1.dx - r * 0.34, c1.dy - r * 0.12),
        fontSize: 10.5, maxWidth: 64);
    // 6. Only Set 2 (Far top-right)
    _drawText(canvas, _fmt(data.only2),
        Offset(c2.dx + r * 0.34, c2.dy - r * 0.12),
        fontSize: 10.5, maxWidth: 64);
    // 7. Only Set 3 (Bottom)
    _drawText(canvas, _fmt(data.only3), Offset(c3.dx, c3.dy + r * 0.44),
        fontSize: 10.5, maxWidth: 74);
    // 8. Outside all 3 (Bottom-left inside μ)
    if (data.outsideAll.isNotEmpty) {
      _drawText(
        canvas,
        'Outside: ${_fmt(data.outsideAll)}',
        Offset(box.left + 84, box.bottom - 16),
        fontSize: 10.5,
        color: Colors.green.shade900,
        maxWidth: 155,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ThreeSetUniversalVennPainter oldDelegate) => true;
}