import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'venn_problems_logic.dart';
import 'venn_problems_models.dart';

class VennProblemsScreen extends StatefulWidget {
  const VennProblemsScreen({super.key});

  @override
  State<VennProblemsScreen> createState() => _VennProblemsScreenState();
}

class _VennProblemsScreenState extends State<VennProblemsScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Manual Builder
  int _mode = 0; // 0: 2-Set Survey Word Problem, 1: 3-Set Survey Word Problem
  bool _isPercentage = false;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _nameACtrl = TextEditingController();
  final TextEditingController _nameBCtrl = TextEditingController();
  final TextEditingController _nameCCtrl = TextEditingController();

  final TextEditingController _uCtrl = TextEditingController();
  final TextEditingController _aCtrl = TextEditingController();
  final TextEditingController _bCtrl = TextEditingController();
  final TextEditingController _cCtrl = TextEditingController();
  final TextEditingController _abCtrl = TextEditingController();
  final TextEditingController _acCtrl = TextEditingController();
  final TextEditingController _bcCtrl = TextEditingController();
  final TextEditingController _abcCtrl = TextEditingController();
  final TextEditingController _neitherCtrl = TextEditingController();

  VennProblemResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _nameACtrl.dispose();
    _nameBCtrl.dispose();
    _nameCCtrl.dispose();
    _uCtrl.dispose();
    _aCtrl.dispose();
    _bCtrl.dispose();
    _cCtrl.dispose();
    _abCtrl.dispose();
    _acCtrl.dispose();
    _bcCtrl.dispose();
    _abcCtrl.dispose();
    _neitherCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _nameACtrl.clear();
    _nameBCtrl.clear();
    _nameCCtrl.clear();
    _uCtrl.clear();
    _aCtrl.clear();
    _bCtrl.clear();
    _cCtrl.clear();
    _abCtrl.clear();
    _acCtrl.clear();
    _bcCtrl.clear();
    _abcCtrl.clear();
    _neitherCtrl.clear();
  }

  void _applyPreset(VennProblemPreset p) {
    setState(() {
      _mode = p.mode;
      _isPercentage = p.isPercentage;
      _nameACtrl.text = p.nameA;
      _nameBCtrl.text = p.nameB;
      _nameCCtrl.text = p.nameC;
      _uCtrl.text = p.totalU;
      _aCtrl.text = p.nA;
      _bCtrl.text = p.nB;
      _cCtrl.text = p.nC;
      _abCtrl.text = p.nAB;
      _acCtrl.text = p.nAC;
      _bcCtrl.text = p.nBC;
      _abcCtrl.text = p.nABC;
      _neitherCtrl.text = p.neither;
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
              'Please enter a Venn diagram word problem or upload an image.'),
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
      You are a strict JSON extractor for SS1 Application of Venn Diagrams to Word Problems (2-Set and 3-Set Surveys).
      Extract the values; put "x" for the SINGLE unknown quantity to be solved for!
      - mode: 0 for 2-set problem, 1 for 3-set problem.
      - isPercentage: true if counts are percentages (totalU = "100"), else false.
      - nameA, nameB, nameC (empty if 2-set).
      - totalU, nA, nB, nC, nAB, nAC, nBC, nABC, neither ("0" if "each does at least one").

      Return ONLY valid JSON:
      {"mode": 0, "isPercentage": false, "nameA": "French", "nameB": "History", "nameC": "", "totalU": "40", "nA": "20", "nB": "23", "nC": "", "nAB": "x", "nAC": "", "nBC": "", "nABC": "", "neither": "6"}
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
        _mode = ((jsonMap['mode'] as num?)?.toInt() ?? 0).clamp(0, 1);
        _isPercentage = jsonMap['isPercentage'] == true;
        _nameACtrl.text = (jsonMap['nameA'] ?? '').toString();
        _nameBCtrl.text = (jsonMap['nameB'] ?? '').toString();
        _nameCCtrl.text = (jsonMap['nameC'] ?? '').toString();
        _uCtrl.text = (jsonMap['totalU'] ?? '').toString();
        _aCtrl.text = (jsonMap['nA'] ?? '').toString();
        _bCtrl.text = (jsonMap['nB'] ?? '').toString();
        _cCtrl.text = (jsonMap['nC'] ?? '').toString();
        _abCtrl.text = (jsonMap['nAB'] ?? '').toString();
        _acCtrl.text = (jsonMap['nAC'] ?? '').toString();
        _bcCtrl.text = (jsonMap['nBC'] ?? '').toString();
        _abcCtrl.text = (jsonMap['nABC'] ?? '').toString();
        _neitherCtrl.text = (jsonMap['neither'] ?? '0').toString();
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
      _result = VennProblemsLogic.solve(
        mode: _mode,
        isPercentage: _isPercentage,
        nameA: _nameACtrl.text,
        nameB: _nameBCtrl.text,
        nameC: _nameCCtrl.text,
        totalU: _uCtrl.text,
        nA: _aCtrl.text,
        nB: _bCtrl.text,
        nC: _cCtrl.text,
        nAB: _abCtrl.text,
        nAC: _acCtrl.text,
        nBC: _bcCtrl.text,
        nABC: _abcCtrl.text,
        neither: _neitherCtrl.text,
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
        labelStyle: TextStyle(color: Colors.deepPurple.shade700, fontSize: 12.5),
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
    const presets = VennProblemsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Optional Quick-Load Practice & WAEC Word Problems:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: presets.map((p) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ActionChip(
                  avatar: const Icon(Icons.donut_large_rounded,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Select Venn Diagram Problem Size:"),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              avatar: Icon(
                Icons.join_inner,
                size: 17,
                color: _mode == 0 ? Colors.white : Colors.deepPurple,
              ),
              label: Text(
                '2-Set Survey Problem (2 Circles)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12.5,
                  color: _mode == 0 ? Colors.white : Colors.deepPurple,
                ),
              ),
              selected: _mode == 0,
              selectedColor: Colors.deepPurple,
              backgroundColor: Colors.deepPurple.shade50,
              side: BorderSide(
                color:
                _mode == 0 ? Colors.deepPurple : Colors.deepPurple.shade200,
              ),
              showCheckmark: false,
              onSelected: (_) => setState(() {
                _mode = 0;
                _clearFields();
              }),
            ),
            ChoiceChip(
              avatar: Icon(
                Icons.workspaces_outline,
                size: 17,
                color: _mode == 1 ? Colors.white : Colors.deepPurple,
              ),
              label: Text(
                '3-Set Survey Problem (WAEC 3 Circles)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12.5,
                  color: _mode == 1 ? Colors.white : Colors.deepPurple,
                ),
              ),
              selected: _mode == 1,
              selectedColor: Colors.deepPurple,
              backgroundColor: Colors.deepPurple.shade50,
              side: BorderSide(
                color:
                _mode == 1 ? Colors.deepPurple : Colors.deepPurple.shade200,
              ),
              showCheckmark: false,
              onSelected: (_) => setState(() {
                _mode = 1;
                _clearFields();
              }),
            ),
          ],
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
            "2. Enter Problem Data (Leave the ONE Unknown Blank or Type 'x'):",
          ),
          const SizedBox(height: 6),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            dense: true,
            activeColor: Colors.deepPurple,
            title: const Text(
              "Values are Percentages (%)",
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
            value: _isPercentage,
            onChanged: (v) => setState(() => _isPercentage = v),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _buildTextField(_nameACtrl, "Set A Name", hint: "French"),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTextField(_nameBCtrl, "Set B Name", hint: "History"),
              ),
              if (_mode == 1) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTextField(
                      _nameCCtrl, "Set C Name", hint: "Geography"),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  _uCtrl,
                  "Total n(μ)",
                  hint: _isPercentage ? "100" : "e.g. 40 or x",
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTextField(
                  _neitherCtrl,
                  "Neither (Outside)",
                  hint: "e.g. 6, 0, or x",
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildTextField(_aCtrl, "n(A)", hint: "e.g. 20"),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTextField(_bCtrl, "n(B)", hint: "e.g. 23"),
              ),
              if (_mode == 1) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTextField(_cCtrl, "n(C)", hint: "e.g. 42"),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          if (_mode == 0)
            _buildTextField(
              _abCtrl,
              "Both n(A ∩ B) — leave blank or type 'x' if unknown",
              hint: "e.g. x or 10",
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _buildTextField(_abCtrl, "n(A ∩ B)", hint: "e.g. 12"),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTextField(_acCtrl, "n(A ∩ C)", hint: "e.g. 8"),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTextField(_bcCtrl, "n(B ∩ C)", hint: "e.g. 14"),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildTextField(
              _abcCtrl,
              "All Three n(A ∩ B ∩ C) — leave blank or type 'x' if unknown",
              hint: "e.g. x or 5",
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
                    "Snap a photo or paste any 2-Set or 3-Set WAEC Venn Diagram survey word problem!",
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
            maxLines: 4,
            decoration: InputDecoration(
              labelText: "Venn Diagram Word Problem",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. In a class of 40 students, 20 study French, 23 study History and 6 study neither. How many study both?",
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
                "Extract & Solve Word Problem",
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
            icon: const Icon(Icons.donut_large_rounded, color: Colors.white),
            label: const Text(
              "Draw Venn Diagram & Solve Step-by-Step",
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
                fontSize: 14.5,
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
      VennProblemCanvasData cd,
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
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: CustomPaint(
                painter: cd.mode == 0
                    ? _TwoSetProblemVennPainter(data: cd)
                    : _ThreeSetProblemVennPainter(data: cd),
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

    final VennProblemCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 660.0);
    final double canvasHeight = cd.mode == 1 ? 540.0 : 480.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Algebraic & Solved Venn Diagram:",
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
          "2. Final Answers (All WAEC Sub-Questions):",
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
          'Venn Diagram Word Problems',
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

/// CustomPainter for a 2-Set Word Problem Venn Diagram with Algebraic + Solved Region Labels.
class _TwoSetProblemVennPainter extends CustomPainter {
  final VennProblemCanvasData data;

  const _TwoSetProblemVennPainter({required this.data});

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 12.0,
        Color color = Colors.black87,
        FontWeight weight = FontWeight.bold,
      }) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: fontSize, color: color, fontWeight: weight),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: 130);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Rect box = Rect.fromLTWH(8, 8, size.width - 16, size.height - 16);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(10)),
      Paint()..color = Colors.purple.shade50.withValues(alpha: 0.65),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(10)),
      Paint()
        ..color = Colors.deepPurple.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    _drawText(
      canvas,
      data.totalLabel,
      Offset(box.right - 46, box.top + 16),
      fontSize: 13.5,
      color: Colors.deepPurple.shade900,
    );

    final double cx = size.width / 2;
    final double cy = size.height / 2 + 6;
    final double r = math.min(size.height * 0.37, 84.0);
    final Offset c1 = Offset(cx - r * 0.58, cy);
    final Offset c2 = Offset(cx + r * 0.58, cy);

    canvas.drawCircle(
        c1, r, Paint()..color = Colors.amber.shade200.withValues(alpha: 0.55));
    canvas.drawCircle(
        c2, r, Paint()..color = Colors.lightBlue.shade200.withValues(alpha: 0.55));
    canvas.drawCircle(
      c1,
      r,
      Paint()
        ..color = Colors.orange.shade900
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

    _drawText(canvas, data.set1Label, Offset(c1.dx - r * 0.48, cy - r - 12),
        fontSize: 12.5, color: Colors.orange.shade900);
    _drawText(canvas, data.set2Label, Offset(c2.dx + r * 0.48, cy - r - 12),
        fontSize: 12.5, color: Colors.blue.shade900);

    _drawText(canvas, data.regOnly1, Offset(c1.dx - r * 0.34, cy),
        fontSize: 12.5);
    _drawText(canvas, data.reg12Only, Offset(cx, cy),
        fontSize: 12.5, color: Colors.deepPurple.shade900);
    _drawText(canvas, data.regOnly2, Offset(c2.dx + r * 0.34, cy),
        fontSize: 12.5);
    _drawText(
      canvas,
      'Neither: ${data.regOutside}',
      Offset(box.left + 64, box.bottom - 18),
      fontSize: 12.0,
      color: Colors.red.shade800,
    );
  }

  @override
  bool shouldRepaint(covariant _TwoSetProblemVennPainter oldDelegate) => true;
}

/// CustomPainter for a 3-Set Word Problem Venn Diagram showing Algebraic + Solved Values in all 8 Regions!
class _ThreeSetProblemVennPainter extends CustomPainter {
  final VennProblemCanvasData data;

  const _ThreeSetProblemVennPainter({required this.data});

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.0,
        Color color = Colors.black87,
        FontWeight weight = FontWeight.bold,
      }) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: fontSize, color: color, fontWeight: weight),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: 84);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Rect box = Rect.fromLTWH(8, 6, size.width - 16, size.height - 12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(10)),
      Paint()..color = Colors.teal.shade50.withValues(alpha: 0.65),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(10)),
      Paint()
        ..color = Colors.deepPurple.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    _drawText(
      canvas,
      data.totalLabel,
      Offset(box.right - 46, box.top + 16),
      fontSize: 13.5,
      color: Colors.deepPurple.shade900,
    );

    final double cx = size.width / 2;
    final double cy = size.height / 2 + 6;
    final double r = math.min(size.height * 0.30, 78.0);
    final double offset = r * 0.58;

    final Offset c1 = Offset(cx - offset, cy - offset * 0.56);
    final Offset c2 = Offset(cx + offset, cy - offset * 0.56);
    final Offset c3 = Offset(cx, cy + offset * 0.78);

    canvas.drawCircle(
        c1, r, Paint()..color = Colors.orange.shade200.withValues(alpha: 0.45));
    canvas.drawCircle(
        c2, r, Paint()..color = Colors.lightBlue.shade200.withValues(alpha: 0.45));
    canvas.drawCircle(
        c3, r, Paint()..color = Colors.amber.shade200.withValues(alpha: 0.48));

    for (final item in [
      (c: c1, col: Colors.deepOrange.shade800),
      (c: c2, col: Colors.blue.shade800),
      (c: c3, col: Colors.green.shade800),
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
    _drawText(canvas, data.set1Label, Offset(c1.dx - r * 0.85, c1.dy - r * 0.78),
        fontSize: 12, color: Colors.deepOrange.shade900);
    _drawText(canvas, data.set2Label, Offset(c2.dx + r * 0.85, c2.dy - r * 0.78),
        fontSize: 12, color: Colors.blue.shade900);
    _drawText(canvas, data.set3Label, Offset(c3.dx + r * 0.96, c3.dy + r * 0.65),
        fontSize: 12, color: Colors.green.shade900);

    // 8 Disjoint Region Labels
    _drawText(canvas, data.regAll3, Offset(cx, cy - 2),
        fontSize: 11.0, color: Colors.deepPurple.shade900);
    _drawText(canvas, data.reg12Only, Offset(cx, cy - offset * 1.05),
        fontSize: 10.0, color: Colors.indigo.shade900);
    _drawText(canvas, data.reg13Only,
        Offset(cx - offset * 0.76, cy + offset * 0.34),
        fontSize: 10.0, color: Colors.brown.shade900);
    _drawText(canvas, data.reg23Only,
        Offset(cx + offset * 0.76, cy + offset * 0.34),
        fontSize: 10.0, color: Colors.teal.shade900);

    _drawText(canvas, data.regOnly1,
        Offset(c1.dx - r * 0.34, c1.dy - r * 0.12),
        fontSize: 10.5);
    _drawText(canvas, data.regOnly2,
        Offset(c2.dx + r * 0.34, c2.dy - r * 0.12),
        fontSize: 10.5);
    _drawText(canvas, data.regOnly3, Offset(c3.dx, c3.dy + r * 0.44),
        fontSize: 10.5);

    _drawText(
      canvas,
      'Neither: ${data.regOutside}',
      Offset(box.left + 64, box.bottom - 16),
      fontSize: 11.5,
      color: Colors.red.shade800,
    );
  }

  @override
  bool shouldRepaint(covariant _ThreeSetProblemVennPainter oldDelegate) => true;
}