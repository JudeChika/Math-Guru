import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'types_of_sets_logic.dart';
import 'types_of_sets_models.dart';

class TypesOfSetsScreen extends StatefulWidget {
  const TypesOfSetsScreen({super.key});

  @override
  State<TypesOfSetsScreen> createState() => _TypesOfSetsScreenState();
}

class _TypesOfSetsScreenState extends State<TypesOfSetsScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Manual Builder
  int _mode = 0;
  // 0: Equal vs. Equivalent Comparator
  // 1: Subset Checker (B ⊂ A) & Nested Venn Diagram
  // 2: All Subsets & Power Set Generator (2^n)
  // 3: Set Classifier (Empty / Singleton / Finite / Infinite / Universal Set μ)

  String _subsetModeType = 'roster'; // 'roster' or 'geometry'
  String _parentGeoShape = 'rectangle';
  String _childGeoShape = 'square';
  String _classifySub = 'universal_months'; // 'universal_months', 'custom_classify', 'special_rule'
  String _specialRuleKey = 'odd_and_even';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers initialized completely EMPTY on launch!
  final TextEditingController _ctrl1 = TextEditingController();
  final TextEditingController _ctrl2 = TextEditingController();

  TypesOfSetsResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _ctrl1.dispose();
    _ctrl2.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _applyPreset(TypesOfSetsPreset p) {
    setState(() {
      _mode = p.mode;
      _ctrl1.text = p.input1;
      _ctrl2.text = p.input2;
      if (p.mode == 1) {
        _subsetModeType = p.subOption.isEmpty ? 'roster' : p.subOption;
        if (_subsetModeType == 'geometry') {
          _parentGeoShape = p.input1;
          _childGeoShape = p.input2;
        }
      } else if (p.mode == 3) {
        _classifySub =
        p.subOption.isEmpty ? 'custom_classify' : p.subOption;
        if (_classifySub == 'special_rule') {
          _specialRuleKey = p.input1;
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
          content: Text('Please enter a Types of Sets question or upload an image.'),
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
      You are a strict JSON extractor for SS1 Types of Sets.
      Classify into mode 0, 1, 2, or 3:
      - mode 0 (Equal vs Equivalent): input1 = Set A elements (comma-separated), input2 = Set B elements.
      - mode 1 (Subset Checker B ⊂ A):
        - subOption "roster": input1 = Parent Set A elements, input2 = Child Set B elements.
        - subOption "geometry": input1 = parent shape ("square","rectangle","rhombus","quadrilateral"), input2 = child shape.
      - mode 2 (All Subsets & Power Set 2^n): input1 = elements (comma-separated, up to 5), input2 = set name ("A").
      - mode 3 (Classifier / Universal Set):
        - subOption "universal_months": input1 = starting letter ("A","B","K").
        - subOption "custom_classify": input1 = elements list (include "..." if infinite).

      Return ONLY valid JSON:
      {"mode": 2, "input1": "9, 10, 11", "input2": "N", "subOption": ""}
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
        _mode = ((jsonMap['mode'] as num?)?.toInt() ?? 0).clamp(0, 3);
        _ctrl1.text = (jsonMap['input1'] ?? '').toString();
        _ctrl2.text = (jsonMap['input2'] ?? '').toString();
        final String sub = (jsonMap['subOption'] ?? '').toString();
        if (_mode == 1) {
          _subsetModeType = sub == 'geometry' ? 'geometry' : 'roster';
          if (_subsetModeType == 'geometry') {
            _parentGeoShape = _ctrl1.text;
            _childGeoShape = _ctrl2.text;
          }
        } else if (_mode == 3 && sub.isNotEmpty) {
          _classifySub = sub;
        }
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
      if (_mode == 1 && _subsetModeType == 'geometry') {
        _result = TypesOfSetsLogic.solve(
          mode: 1,
          input1: _parentGeoShape,
          input2: _childGeoShape,
          subOption: 'geometry',
        );
      } else if (_mode == 3) {
        _result = TypesOfSetsLogic.solve(
          mode: 3,
          input1: _classifySub == 'special_rule' ? _specialRuleKey : _ctrl1.text,
          subOption: _classifySub,
        );
      } else {
        _result = TypesOfSetsLogic.solve(
          mode: _mode,
          input1: _ctrl1.text,
          input2: _ctrl2.text,
          subOption: _subsetModeType,
        );
      }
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
            child: Math.tex(
              latexExpr,
              textStyle: mathStyle ??
                  style.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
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
    const presets = TypesOfSetsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Optional Quick-Load Practice & Exam Examples:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: presets.map((p) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ActionChip(
                  avatar: const Icon(Icons.category_outlined,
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
      {'idx': 0, 'label': 'Equal (=) vs Equivalent (↔)', 'icon': Icons.compare_arrows},
      {'idx': 1, 'label': 'Subset Checker (B ⊂ A) & Venn', 'icon': Icons.donut_small_outlined},
      {'idx': 2, 'label': 'All Subsets & Power Set (2ⁿ)', 'icon': Icons.account_tree_outlined},
      {'idx': 3, 'label': 'Classifier & Universal Set μ', 'icon': Icons.category_outlined},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Select Types of Sets Module:"),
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
                _ctrl1.clear();
                _ctrl2.clear();
              }),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildModeSpecificForm() {
    const List<Map<String, String>> geoShapes = [
      {'k': 'square', 'l': 'A = {Squares}'},
      {'k': 'rectangle', 'l': 'B = {Rectangles}'},
      {'k': 'rhombus', 'l': 'C = {Rhombuses}'},
      {'k': 'quadrilateral', 'l': 'D = {Quadrilaterals}'},
    ];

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
          if (_mode == 0) ...[
            _buildSectionTitle("2. Enter Elements of Set A & Set B to Compare:"),
            const SizedBox(height: 10),
            _buildTextField(
              _ctrl1,
              "Set A Elements (comma-separated)",
              hint: "e.g. a, b, c, d or boy, girl, man",
            ),
            const SizedBox(height: 10),
            _buildTextField(
              _ctrl2,
              "Set B Elements (comma-separated)",
              hint: "e.g. d, c, a, b or a, b, c",
            ),
          ] else if (_mode == 1) ...[
            _buildSectionTitle("2. Test Whether B ⊂ A (Roster Lists or Geometry Shapes):"),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Element Lists (B ⊂ A)',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _subsetModeType == 'roster'
                          ? Colors.white
                          : Colors.deepPurple,
                    ),
                  ),
                  selected: _subsetModeType == 'roster',
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _subsetModeType = 'roster'),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    'Geometric Shapes Hierarchy',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _subsetModeType == 'geometry'
                          ? Colors.white
                          : Colors.deepPurple,
                    ),
                  ),
                  selected: _subsetModeType == 'geometry',
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) =>
                      setState(() => _subsetModeType = 'geometry'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_subsetModeType == 'roster') ...[
              _buildTextField(
                _ctrl1,
                "Parent Set A (Outer Oval)",
                hint: "e.g. Jos, Kano, Kaduna, Yola",
              ),
              const SizedBox(height: 10),
              _buildTextField(
                _ctrl2,
                "Tested Subset B (Inner Oval if B ⊂ A)",
                hint: "e.g. Kano, Kaduna (leave blank for ∅)",
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _childGeoShape,
                      decoration: InputDecoration(
                        labelText: 'Child Set (Left of ⊂)',
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: geoShapes
                          .map((s) => DropdownMenuItem(
                        value: s['k'],
                        child: Text(s['l']!, style: const TextStyle(fontSize: 12.5)),
                      ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _childGeoShape = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _parentGeoShape,
                      decoration: InputDecoration(
                        labelText: 'Parent Set (Right of ⊂)',
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: geoShapes
                          .map((s) => DropdownMenuItem(
                        value: s['k'],
                        child: Text(s['l']!, style: const TextStyle(fontSize: 12.5)),
                      ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _parentGeoShape = v);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ] else if (_mode == 2) ...[
            _buildSectionTitle(
                "2. Enter Up to 5 Distinct Elements to Generate All 2ⁿ Subsets:"),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _buildTextField(
                    _ctrl1,
                    "Elements (comma-separated, max 5)",
                    hint: "e.g. 9, 10, 11 or c, d, e, f",
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTextField(_ctrl2, "Set", hint: "S"),
                ),
              ],
            ),
          ] else ...[
            _buildSectionTitle("2. Choose Classifier Mode:"),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                {'k': 'universal_months', 'l': 'Universal μ (Months)'},
                {'k': 'custom_classify', 'l': 'Classify Custom Roster'},
                {'k': 'special_rule', 'l': 'Classic Rule Examples'},
              ].map((item) {
                final bool sel = _classifySub == item['k'];
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    item['l']!,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _classifySub = item['k']!),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            if (_classifySub == 'universal_months')
              _buildTextField(
                _ctrl1,
                "Starting Letter of Month (e.g. A, B, D, E, F, K)",
                hint: "e.g. A (April, August) or K (Empty Set ∅)",
              )
            else if (_classifySub == 'custom_classify')
              _buildTextField(
                _ctrl1,
                "Set Elements (leave blank for ∅, add '...' for infinite)",
                hint: "e.g. 2, 4, 6, ... or 7",
              )
            else
              DropdownButtonFormField<String>(
                value: _specialRuleKey,
                decoration: InputDecoration(
                  labelText: 'Select Classic Set Rule to Classify',
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'odd_and_even',
                    child: Text('{x : x is both odd and even}'),
                  ),
                  DropdownMenuItem(
                    value: 'fractions_0_1',
                    child: Text('{A fraction between 0 and 1}'),
                  ),
                  DropdownMenuItem(
                    value: 'counting_numbers',
                    child: Text('{x : x is a counting number}'),
                  ),
                  DropdownMenuItem(
                    value: 'pos_whole_lt_10',
                    child: Text('{Positive whole numbers less than 10}'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _specialRuleKey = v);
                },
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
                    "Snap a photo or type any Equal/Equivalent Sets, Subset (⊂), Power Set (2ⁿ), Empty/Finite/Infinite Set question!",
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
              labelText: "Types of Sets Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. List all possible subsets of {c, d, e, f}. Or: Draw a Venn diagram for A = {Jos, Kano, Kaduna, Yola}, B = {Kano, Kaduna}.",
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
                "Extract & Solve Step-by-Step",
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
            icon: const Icon(Icons.category_rounded, color: Colors.white),
            label: const Text(
              "Analyze & Visualize Step-by-Step",
              style: TextStyle(
                  fontSize: 17.0,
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
      TypesOfSetsCanvasData cd,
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
                color: cd.showSubsetVenn
                    ? Colors.grey.shade50
                    : Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.deepPurple, width: 1.8),
              ),
              child: cd.showSubsetVenn
                  ? CustomPaint(
                painter: _SubsetVennPainter(
                  setAName: cd.setAName,
                  setBName: cd.setBName,
                  onlyA: cd.onlyAElements,
                  both: cd.bothElements,
                  onlyB: cd.onlyBElements,
                  bIsSubsetOfA: cd.bIsSubsetOfA,
                  aEqualsB: cd.aEqualsB,
                ),
                size: Size.infinite,
              )
                  : Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: Math.tex(
                      cd.mainBoxLaTeX,
                      textStyle: const TextStyle(
                        fontSize: 13.5,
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
                color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final TypesOfSetsCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, _mode == 2 ? 740.0 : 640.0);
    final double canvasHeight = _mode == 2 ? 490.0 : 470.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Venn Diagram & Power Set Visualizer:",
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
          'Types of Sets',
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

/// CustomPainter rendering:
/// - Nested Ovals (Inner green B inside outer yellow A) when B ⊂ A (matching Fig. 5.2!)
/// - Overlapping Ovals when B ⊄ A but A ∩ B ≠ ∅
/// - Disjoint Ovals when A ∩ B = ∅
class _SubsetVennPainter extends CustomPainter {
  final String setAName;
  final String setBName;
  final List<String> onlyA;
  final List<String> both;
  final List<String> onlyB;
  final bool bIsSubsetOfA;
  final bool aEqualsB;

  const _SubsetVennPainter({
    required this.setAName,
    required this.setBName,
    required this.onlyA,
    required this.both,
    required this.onlyB,
    required this.bIsSubsetOfA,
    required this.aEqualsB,
  });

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
    )..layout(maxWidth: 160);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;

    if (bIsSubsetOfA) {
      // NESTED OVALS (B completely inside A)
      final double outerRx = math.min(size.width * 0.40, 210.0);
      final double outerRy = math.min(size.height * 0.44, 92.0);
      final Rect outerRect = Rect.fromCenter(
        center: Offset(cx, cy),
        width: outerRx * 2,
        height: outerRy * 2,
      );

      canvas.drawOval(outerRect, Paint()..color = Colors.amber.shade100);
      canvas.drawOval(
        outerRect,
        Paint()
          ..color = Colors.red.shade600
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8,
      );
      _drawText(
        canvas,
        aEqualsB ? '$setAName = $setBName' : setAName,
        Offset(cx + outerRx * 0.72, cy - outerRy * 0.80),
        fontSize: 15,
        color: Colors.red.shade900,
      );

      if (!aEqualsB) {
        // Inner oval for B
        final double innerRx = outerRx * 0.54;
        final double innerRy = outerRy * 0.52;
        final Rect innerRect = Rect.fromCenter(
          center: Offset(cx, cy),
          width: innerRx * 2,
          height: innerRy * 2,
        );
        canvas.drawOval(innerRect, Paint()..color = Colors.lightGreen.shade200);
        canvas.drawOval(
          innerRect,
          Paint()
            ..color = Colors.red.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        _drawText(
          canvas,
          setBName,
          Offset(cx + innerRx * 0.78, cy + innerRy * 0.45),
          fontSize: 13.5,
          color: Colors.green.shade900,
        );

        // Elements of B inside inner oval
        _drawText(
          canvas,
          both.isEmpty ? '∅' : both.take(5).join('\n'),
          Offset(cx, cy),
          fontSize: 12.0,
          color: Colors.black87,
        );

        // Elements of A \ B placed top & bottom inside the yellow outer ring
        if (onlyA.isNotEmpty) {
          final int half = (onlyA.length / 2).ceil();
          final String topStr = onlyA.take(half).join(', ');
          final String botStr = onlyA.skip(half).take(4).join(', ');
          _drawText(
            canvas,
            topStr,
            Offset(cx, cy - outerRy * 0.73),
            fontSize: 11.5,
            color: Colors.deepPurple.shade900,
          );
          if (botStr.isNotEmpty) {
            _drawText(
              canvas,
              botStr,
              Offset(cx, cy + outerRy * 0.73),
              fontSize: 11.5,
              color: Colors.deepPurple.shade900,
            );
          }
        }
      } else {
        // Equal sets: single shared oval
        _drawText(
          canvas,
          both.take(8).join(', '),
          Offset(cx, cy),
          fontSize: 13.0,
          color: Colors.deepPurple.shade900,
        );
      }
    } else if (both.isNotEmpty) {
      // OVERLAPPING OVALS (B ⊄ A, but A ∩ B ≠ ∅)
      final double r = math.min(size.height * 0.42, 82.0);
      final Offset cA = Offset(cx - r * 0.62, cy);
      final Offset cB = Offset(cx + r * 0.62, cy);

      canvas.drawCircle(
          cA, r, Paint()..color = Colors.amber.shade200.withValues(alpha: 0.55));
      canvas.drawCircle(cB, r,
          Paint()..color = Colors.lightGreen.shade200.withValues(alpha: 0.55));
      canvas.drawCircle(
        cA,
        r,
        Paint()
          ..color = Colors.deepPurple
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
      canvas.drawCircle(
        cB,
        r,
        Paint()
          ..color = Colors.green.shade800
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );

      _drawText(canvas, setAName, Offset(cA.dx - r * 0.72, cy - r * 0.82),
          fontSize: 15, color: Colors.deepPurple);
      _drawText(canvas, setBName, Offset(cB.dx + r * 0.72, cy - r * 0.82),
          fontSize: 15, color: Colors.green.shade900);

      _drawText(canvas, onlyA.take(4).join('\n'), Offset(cA.dx - r * 0.35, cy),
          fontSize: 11.5);
      _drawText(canvas, both.take(4).join('\n'), Offset(cx, cy),
          fontSize: 11.5, color: Colors.deepPurple.shade900);
      _drawText(canvas, onlyB.take(4).join('\n'), Offset(cB.dx + r * 0.35, cy),
          fontSize: 11.5, color: Colors.red.shade900);
    } else {
      // DISJOINT OVALS (A ∩ B = ∅)
      final double r = math.min(size.height * 0.40, 76.0);
      final Offset cA = Offset(cx - r * 1.25, cy);
      final Offset cB = Offset(cx + r * 1.25, cy);

      canvas.drawCircle(cA, r, Paint()..color = Colors.amber.shade100);
      canvas.drawCircle(cB, r, Paint()..color = Colors.lightGreen.shade100);
      canvas.drawCircle(
        cA,
        r,
        Paint()
          ..color = Colors.deepPurple
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
      canvas.drawCircle(
        cB,
        r,
        Paint()
          ..color = Colors.green.shade800
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );

      _drawText(canvas, setAName, Offset(cA.dx, cy - r - 12),
          fontSize: 14, color: Colors.deepPurple);
      _drawText(canvas, setBName, Offset(cB.dx, cy - r - 12),
          fontSize: 14, color: Colors.green.shade900);

      _drawText(canvas, onlyA.take(5).join('\n'), cA, fontSize: 11.5);
      _drawText(canvas, onlyB.take(5).join('\n'), cB,
          fontSize: 11.5, color: Colors.red.shade900);
    }
  }

  @override
  bool shouldRepaint(covariant _SubsetVennPainter oldDelegate) => true;
}