import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'sss1_change_of_subject_logic.dart';
import 'sss1_change_of_subject_models.dart';

class Sss1ChangeOfSubjectScreen extends StatefulWidget {
  const Sss1ChangeOfSubjectScreen({super.key});

  @override
  State<Sss1ChangeOfSubjectScreen> createState() =>
      _Sss1ChangeOfSubjectScreenState();
}

class _Sss1ChangeOfSubjectScreenState extends State<Sss1ChangeOfSubjectScreen> {
  int _inputMode = 1; // 0: AI Vision, 1: Visual Formula Builder
  int _builderTab = 0; // 0: Visual Shape Builder (Templates 0–4), 1: Word Problems + Substitution

  // Active Visual Formula Shape Template:
  // 0: Linear (L = A ± B·C)
  // 1: Fraction + Term (L = Top/Bot ± Term)
  // 2: Repeated-Subject Fraction (L = (Top1 ± Top2) / (Bot1 ± Bot2))
  // 3: Reciprocal (1/A = 1/B ± 1/C)
  // 4: Square Root of a Fraction (L = K·√((Top1 ± Top2)/(Bot1 ± Bot2)))
  int _templateId = 4;

  String _sign1 = '-';
  String _sign2 = '+';
  String _selectedTarget = '';
  String _selectedWpKey = 'wp_cone';
  String _presetOverrideKey = '';
  String _presetOverrideEq = '';

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // Visual Slot Controllers (All Initialized Completely EMPTY on Launch!)
  final TextEditingController _slotL = TextEditingController();
  final TextEditingController _slotK = TextEditingController();
  final TextEditingController _slotA = TextEditingController();
  final TextEditingController _slotB = TextEditingController();
  final TextEditingController _slotC = TextEditingController();
  final TextEditingController _slotD = TextEditingController();

  // Word Problem Individual Variable Boxes (No raw "V=898 1/3, h=70" typing!)
  final TextEditingController _wpBox1 = TextEditingController();
  final TextEditingController _wpBox2 = TextEditingController();
  final TextEditingController _wpBox3 = TextEditingController();
  final TextEditingController _wpBox4 = TextEditingController();

  TextEditingController? _activeSlotController;

  Sss1ChangeOfSubjectResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _slotL.dispose();
    _slotK.dispose();
    _slotA.dispose();
    _slotB.dispose();
    _slotC.dispose();
    _slotD.dispose();
    _wpBox1.dispose();
    _wpBox2.dispose();
    _wpBox3.dispose();
    _wpBox4.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearVisualSlots() {
    _slotL.clear();
    _slotK.clear();
    _slotA.clear();
    _slotB.clear();
    _slotC.clear();
    _slotD.clear();
    _selectedTarget = '';
    _presetOverrideKey = '';
    _presetOverrideEq = '';
  }

  void _clearWpBoxes() {
    _wpBox1.clear();
    _wpBox2.clear();
    _wpBox3.clear();
    _wpBox4.clear();
  }

  void _applyPreset(Sss1ChangeOfSubjectPreset p) {
    setState(() {
      _presetOverrideKey = '';
      _presetOverrideEq = '';
      if (p.mode == 3) {
        _builderTab = 1;
        _selectedWpKey = p.formulaKey;
        _selectedTarget = p.targetSubject;
        _clearWpBoxes();
        final Map<String, String> vals = {};
        for (final String part in p.subValues.split(',')) {
          if (part.contains('=')) {
            final idx = part.indexOf('=');
            vals[part.substring(0, idx).trim().toLowerCase()] =
                part.substring(idx + 1).trim();
          }
        }
        if (p.formulaKey == 'wp_cone') {
          _wpBox1.text = vals['v'] ?? '';
          _wpBox2.text = vals['h'] ?? '';
          _wpBox3.text = vals['pi'] ?? '22/7';
        } else if (p.formulaKey == 'wp_bill') {
          _wpBox1.text = vals['b'] ?? '';
        } else if (p.formulaKey == 'wp_interest') {
          _wpBox1.text = vals['p'] ?? '';
          _wpBox2.text = vals['r'] ?? '';
          _wpBox3.text = vals['i'] ?? '';
        } else if (p.formulaKey == 'wp_intercepts') {
          _wpBox1.text = vals['a'] ?? '';
          _wpBox2.text = vals['b'] ?? '';
          _wpBox3.text = vals['y'] ?? '';
        } else if (p.formulaKey == 'wp_energy') {
          _wpBox1.text = vals['m'] ?? '';
          _wpBox2.text = vals['h'] ?? '';
          _wpBox3.text = vals['g'] ?? '';
          _wpBox4.text = vals['e'] ?? '';
        } else if (p.formulaKey == 'wp_lens_eval') {
          _wpBox1.text = vals['f'] ?? '';
          _wpBox2.text = vals['u'] ?? '';
        } else if (p.formulaKey == 'wp_a2w2') {
          _wpBox1.text = vals['x'] ?? '';
          _wpBox2.text = vals['w'] ?? '';
        }
      } else {
        _builderTab = 0;
        _clearVisualSlots();
        _selectedTarget = p.targetSubject;

        // Populate the matching Visual Shape Template slots!
        if (p.formulaKey == 'v_u_at') {
          _templateId = 0;
          _slotL.text = 'v';
          _slotA.text = 'u';
          _sign1 = '+';
          _slotB.text = 'a';
          _slotC.text = 't';
        } else if (p.formulaKey == 'y_mx_c') {
          _templateId = 0;
          _slotL.text = 'y';
          _slotA.text = 'c';
          _sign1 = '+';
          _slotB.text = 'm';
          _slotC.text = 'x';
        } else if (p.formulaKey == 't_3p_r_s') {
          _templateId = 1;
          _slotL.text = 't';
          _slotA.text = '3P';
          _slotB.text = 'r';
          _sign1 = '+';
          _slotC.text = 'S';
        } else if (p.formulaKey == 'energy_v') {
          _templateId = 1;
          _slotL.text = 'E';
          _slotA.text = 'mv²';
          _slotB.text = '2';
          _sign1 = '+';
          _slotC.text = 'mgh';
        } else if (p.formulaKey == 'r_st') {
          _templateId = 2;
          _slotL.text = 'r';
          _slotA.text = 's';
          _sign1 = '+';
          _slotB.text = 't';
          _slotC.text = 'st';
          _slotD.text = '';
        } else if (p.formulaKey == 'i_ne_rnr') {
          _templateId = 2;
          _slotL.text = 'I';
          _slotA.text = 'nE';
          _slotB.text = '';
          _slotC.text = 'R';
          _sign2 = '+';
          _slotD.text = 'nr';
        } else if (p.formulaKey == 'lens_minus') {
          _templateId = 3;
          _slotL.text = 'u';
          _slotA.text = 'f';
          _sign1 = '-';
          _slotB.text = 'v';
        } else if (p.formulaKey == 'rad_n2_m2_m') {
          _templateId = 4;
          _slotL.text = 'x';
          _slotK.text = '';
          _slotA.text = 'n²';
          _sign1 = '-';
          _slotB.text = 'm²';
          _slotC.text = 'm';
          _slotD.text = '';
        } else if (p.formulaKey == 'pendulum_g') {
          _templateId = 4;
          _slotL.text = 'T';
          _slotK.text = '2π';
          _slotA.text = 'h²';
          _sign1 = '+';
          _slotB.text = 'k²';
          _slotC.text = 'gh';
          _slotD.text = '';
        } else if (p.formulaKey == 'waec_impedance') {
          _templateId = 4;
          _slotL.text = 'I';
          _slotK.text = '';
          _slotA.text = 'E';
          _slotB.text = '';
          _slotC.text = 'R²';
          _sign2 = '+';
          _slotD.text = 'W²L²';
        } else {
          // Archetype solved directly (e.g. V = πh²(r - h/3), AP Series, x(a-b)=y(b+a), etc.)
          _presetOverrideKey = p.formulaKey;
          _presetOverrideEq = p.customEquation;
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
            'Please enter a change-of-subject question or upload an image.',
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
      You are a strict JSON extractor for SS1 Change of Subject of Formulae.
      Return ONLY valid JSON:
      {"mode": 2, "formulaKey": "", "customEquation": "x = sqrt((n^2 - m^2)/m)", "targetSubject": "n", "subValues": ""}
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

      final int m = ((jsonMap['mode'] as num?)?.toInt() ?? 0).clamp(0, 3);
      final String fk = (jsonMap['formulaKey'] ?? '').toString();
      final String eq = (jsonMap['customEquation'] ?? '').toString();
      final String tgt = (jsonMap['targetSubject'] ?? '').toString();
      final String subs = (jsonMap['subValues'] ?? '').toString();

      setState(() {
        _result = Sss1ChangeOfSubjectLogic.solve(
          mode: m,
          formulaKey: fk,
          targetSubject: tgt,
          customEquation: eq,
          subValues: subs,
        );
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please tap a Visual Shape Card or preset in the Visual Builder.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingAI = false);
    }
  }

  String _assembleWordProblemSubValues() {
    switch (_selectedWpKey) {
      case 'wp_cone':
        return 'V=${_wpBox1.text}, h=${_wpBox2.text}, pi=${_wpBox3.text.trim().isEmpty ? '22/7' : _wpBox3.text}';
      case 'wp_bill':
        return 'b=${_wpBox1.text}';
      case 'wp_interest':
        return 'P=${_wpBox1.text}, R=${_wpBox2.text}, I=${_wpBox3.text}';
      case 'wp_intercepts':
        return 'a=${_wpBox1.text}, b=${_wpBox2.text}, y=${_wpBox3.text}';
      case 'wp_energy':
        return 'm=${_wpBox1.text}, h=${_wpBox2.text}, g=${_wpBox3.text}, E=${_wpBox4.text}';
      case 'wp_lens_eval':
        return 'f=${_wpBox1.text}, u=${_wpBox2.text}';
      default:
        return 'x=${_wpBox1.text}, w=${_wpBox2.text}';
    }
  }

  void _solveManual() {
    FocusScope.of(context).unfocus();
    setState(() {
      if (_builderTab == 1) {
        _result = Sss1ChangeOfSubjectLogic.solve(
          mode: 3,
          formulaKey: _selectedWpKey,
          targetSubject: _selectedTarget.isEmpty ? 'r' : _selectedTarget,
          subValues: _assembleWordProblemSubValues(),
        );
      } else if (_presetOverrideKey.isNotEmpty) {
        _result = Sss1ChangeOfSubjectLogic.solve(
          mode: 0,
          formulaKey: _presetOverrideKey,
          targetSubject: _selectedTarget,
          customEquation: _presetOverrideEq,
        );
      } else {
        _result = Sss1ChangeOfSubjectLogic.solveVisualTemplate(
          templateId: _templateId,
          targetSubject: _selectedTarget,
          slotL: _slotL.text,
          slotA: _slotA.text,
          slotB: _slotB.text,
          slotC: _slotC.text,
          slotD: _slotD.text,
          slotK: _slotK.text,
          sign1: _sign1,
          sign2: _sign2,
        );
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_result != null && _result!.valid) {
        _canvasTransformController.value = Matrix4.identity();
      }
    });
  }

  /// Generates the live textbook LaTeX preview for whatever shape & boxes the student is editing!
  String _buildLivePreviewLaTeX() {
    if (_presetOverrideEq.isNotEmpty) {
      return MathInputSanitizer.termToLaTeX(_presetOverrideEq);
    }
    final String l = MathInputSanitizer.termToLaTeX(_slotL.text);
    final String k = _slotK.text.trim().isEmpty || _slotK.text.trim() == '1'
        ? ''
        : MathInputSanitizer.termToLaTeX(_slotK.text);
    final String a = MathInputSanitizer.termToLaTeX(_slotA.text);
    final String b = MathInputSanitizer.termToLaTeX(_slotB.text);
    final String c = MathInputSanitizer.termToLaTeX(_slotC.text);
    final String d = MathInputSanitizer.termToLaTeX(_slotD.text);

    if (_templateId == 0) {
      final String prod = _slotC.text.trim().isEmpty ? b : '$b$c';
      return '$l = $a $_sign1 $prod';
    } else if (_templateId == 1) {
      final String tail = _slotC.text.trim().isEmpty ? '' : ' $_sign1 $c';
      return '$l = \\frac{$a}{$b}$tail';
    } else if (_templateId == 2) {
      final String top = _slotB.text.trim().isEmpty ? a : '$a $_sign1 $b';
      final String bot = _slotD.text.trim().isEmpty ? c : '$c $_sign2 $d';
      return '$l = \\frac{$top}{$bot}';
    } else if (_templateId == 3) {
      return '\\frac{1}{$l} = \\frac{1}{$a} $_sign1 \\frac{1}{$b}';
    } else {
      final String top = _slotB.text.trim().isEmpty ? a : '$a $_sign1 $b';
      final String bot = _slotD.text.trim().isEmpty ? c : '$c $_sign2 $d';
      return '$l = $k\\sqrt{\\frac{$top}{$bot}}';
    }
  }

  List<String> _detectedLetters() {
    if (_presetOverrideEq.isNotEmpty) {
      return MathInputSanitizer.extractVariableLetters([_presetOverrideEq]);
    }
    return MathInputSanitizer.extractVariableLetters([
      _slotL.text,
      _slotK.text,
      _slotA.text,
      _slotB.text,
      _slotC.text,
      _slotD.text,
    ]);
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
    const presets = Sss1ChangeOfSubjectLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Quick-Load WAEC & SS1 Formula Examples (1-Tap):"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: presets.map((p) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ActionChip(
                  avatar: const Icon(
                    Icons.swap_horiz_rounded,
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

  /// Kid-Friendly Visual Shape Selector showing REAL `Math.tex` textbook shapes!
  Widget _buildShapeCardPicker() {
    const List<({int id, String title, String shapeLaTeX})> shapes = [
      (
      id: 4,
      title: 'Square Root\nFraction',
      shapeLaTeX: '\\square = \\sqrt{\\frac{\\square \\pm \\square}{\\square}}',
      ),
      (
      id: 0,
      title: 'Linear\nFormula',
      shapeLaTeX: '\\square = \\square \\pm \\square\\square',
      ),
      (
      id: 1,
      title: 'Fraction\n+ Term',
      shapeLaTeX: '\\square = \\frac{\\square}{\\square} \\pm \\square',
      ),
      (
      id: 2,
      title: 'Repeated\nFraction',
      shapeLaTeX: '\\square = \\frac{\\square \\pm \\square}{\\square \\pm \\square}',
      ),
      (
      id: 3,
      title: 'Reciprocal\n(1/u = …)',
      shapeLaTeX: '\\frac{1}{\\square} = \\frac{1}{\\square} \\pm \\frac{1}{\\square}',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Shape That Looks Like Your Formula:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: shapes.map((sh) {
              final bool sel =
                  _templateId == sh.id && _presetOverrideKey.isEmpty;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _templateId = sh.id;
                      _clearVisualSlots();
                    });
                  },
                  child: Container(
                    width: 128,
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
                          sh.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: sel
                                ? Colors.white
                                : Colors.deepPurple.shade800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Math.tex(
                            sh.shapeLaTeX,
                            textStyle: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: sel
                                  ? Colors.amberAccent
                                  : Colors.deepPurple,
                            ),
                            onErrorFallback: (_) => Text(
                              sh.title.replaceAll('\n', ' '),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: sel
                                    ? Colors.amberAccent
                                    : Colors.deepPurple,
                              ),
                            ),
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

  /// Renders the visual, textbook-shaped input boxes for the chosen formula template!
  /// Uses uniform borders with ClipRRect/BorderRadius (preventing Flutter paint errors)
  /// and responsive full-width fraction cards so numerator and denominator slots are always visible.
  Widget _buildVisualSlotsEditor() {
    void onSlotChanged() => setState(() {
      _presetOverrideKey = '';
      _presetOverrideEq = '';
    });

    Widget slotField(
        TextEditingController ctrl,
        String hint, {
          double? w,
          String? lbl,
        }) {
      return MathSlotBox(
        controller: ctrl,
        hint: hint,
        label: lbl,
        width: w,
        onTap: () => setState(() => _activeSlotController = ctrl),
        onChanged: onSlotChanged,
      );
    }

    Widget shapeBody;
    if (_templateId == 0) {
      // Linear: [L] = [A] (±) [B] × [C]
      shapeBody = Column(
        children: [
          Row(
            children: [
              Expanded(child: slotField(_slotL, 'v', lbl: 'Left')),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '=',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(child: slotField(_slotA, 'u', lbl: 'Term 1')),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SignTogglePill(
                currentSign: _sign1,
                onToggle: (s) => setState(() => _sign1 = s),
              ),
              const SizedBox(width: 8),
              Expanded(child: slotField(_slotB, 'a', lbl: 'Factor 1')),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  '×',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
              Expanded(child: slotField(_slotC, 't (Opt)', lbl: 'Factor 2')),
            ],
          ),
        ],
      );
    } else if (_templateId == 1) {
      // Fraction + Term: [L] = [Top]/[Bot] (±) [Term]
      shapeBody = Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              slotField(_slotL, 't', w: 66, lbl: 'Left'),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '=',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.deepPurple.shade200,
                      width: 1.4,
                    ),
                  ),
                  child: Column(
                    children: [
                      slotField(_slotA, '3P', lbl: 'Numerator (Top)'),
                      Container(
                        width: double.infinity,
                        height: 2.5,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        color: Colors.deepPurple,
                      ),
                      slotField(_slotB, 'r', lbl: 'Denominator (Bottom)'),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SignTogglePill(
                currentSign: _sign1,
                onToggle: (s) => setState(() => _sign1 = s),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: slotField(
                  _slotC,
                  'S (Optional)',
                  lbl: 'Extra Term Outside Fraction',
                ),
              ),
            ],
          ),
        ],
      );
    } else if (_templateId == 2) {
      // Repeated Fraction: [L] = ([Top1] ± [Top2]) / ([Bot1] ± [Bot2])
      shapeBody = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              slotField(_slotL, 'r', w: 84, lbl: 'Left'),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '=   Fraction:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.deepPurple.shade200,
                width: 1.4,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: slotField(_slotA, 's', lbl: 'Top 1')),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: SignTogglePill(
                        currentSign: _sign1,
                        onToggle: (s) => setState(() => _sign1 = s),
                      ),
                    ),
                    Expanded(
                      child: slotField(_slotB, 't (Opt)', lbl: 'Top 2 (Opt)'),
                    ),
                  ],
                ),
                Container(
                  width: double.infinity,
                  height: 2.5,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  color: Colors.deepPurple,
                ),
                Row(
                  children: [
                    Expanded(child: slotField(_slotC, 'st', lbl: 'Bottom 1')),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: SignTogglePill(
                        currentSign: _sign2,
                        onToggle: (s) => setState(() => _sign2 = s),
                      ),
                    ),
                    Expanded(
                      child: slotField(
                        _slotD,
                        'Opt.',
                        lbl: 'Bottom 2 (Opt)',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    } else if (_templateId == 3) {
      // Reciprocal: 1/[L] = 1/[A] (±) 1/[B]
      Widget recipBox(TextEditingController ctrl, String hint, String lbl) =>
          Column(
            children: [
              const Text(
                '1',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Container(
                width: 68,
                height: 2.2,
                margin: const EdgeInsets.symmetric(vertical: 4),
                color: Colors.deepPurple,
              ),
              slotField(ctrl, hint, w: 72, lbl: lbl),
            ],
          );
      shapeBody = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          recipBox(_slotL, 'u', 'Left'),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '=',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          recipBox(_slotA, 'f', 'Term 1'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: SignTogglePill(
              currentSign: _sign1,
              onToggle: (s) => setState(() => _sign1 = s),
            ),
          ),
          recipBox(_slotB, 'v', 'Term 2'),
        ],
      );
    } else {
      // TEMPLATE 4: Square Root of a Fraction!
      // [L] = [K] · √( ([Top1] ± [Top2]) / ([Bot1] ± [Bot2]) )
      // NOTE: Uses uniform Border.all + ClipRRect (NEVER non-uniform Border + BorderRadius!)
      // so both Numerator (Top) and Denominator (Bottom) paint cleanly and fit on all screens.
      shapeBody = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                flex: 2,
                child: slotField(_slotL, 'x', lbl: 'Left Side'),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '=',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                flex: 3,
                child: slotField(
                  _slotK,
                  '1 or 2π',
                  lbl: 'Outside √ (Opt)',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 10, right: 4),
                child: Text(
                  '√',
                  style: TextStyle(
                    fontSize: 44,
                    height: 1.0,
                    fontWeight: FontWeight.w400,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.deepPurple.shade200,
                        width: 1.4,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Radical vinculum (top bar of √) rendered safely as a bar widget
                        Container(
                          height: 3.5,
                          color: Colors.deepPurple,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Numerator (Top inside √):',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple.shade700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: slotField(
                                      _slotA,
                                      'n²',
                                      lbl: 'Top 1',
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    child: SignTogglePill(
                                      currentSign: _sign1,
                                      onToggle: (s) =>
                                          setState(() => _sign1 = s),
                                    ),
                                  ),
                                  Expanded(
                                    child: slotField(
                                      _slotB,
                                      'm²',
                                      lbl: 'Top 2 (Opt)',
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                width: double.infinity,
                                height: 2.5,
                                margin: const EdgeInsets.symmetric(vertical: 10),
                                color: Colors.deepPurple,
                              ),
                              Text(
                                'Denominator (Bottom inside √):',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple.shade700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: slotField(
                                      _slotC,
                                      'm',
                                      lbl: 'Bottom 1',
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    child: SignTogglePill(
                                      currentSign: _sign2,
                                      onToggle: (s) =>
                                          setState(() => _sign2 = s),
                                    ),
                                  ),
                                  Expanded(
                                    child: slotField(
                                      _slotD,
                                      'Opt.',
                                      lbl: 'Bottom 2 (Opt)',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }

    final List<String> detectedVars = _detectedLetters();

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
            latex: _buildLivePreviewLaTeX(),
            helperNote: _presetOverrideKey.isNotEmpty
                ? 'Loaded WAEC archetype — tap any Shape Card above to build your own custom formula!'
                : 'Tap any box below and use the ² / π buttons to fill your formula!',
          ),
          const SizedBox(height: 12),
          _buildSectionTitle("2. Fill in the Formula Boxes:"),
          const SizedBox(height: 10),
          shapeBody,
          const SizedBox(height: 12),
          MathSymbolToolbar(
            activeController: _activeSlotController ?? _slotA,
            onChanged: onSlotChanged,
            customKeys: const [
              (label: '²', insert: '²', cursorBack: 0),
              (label: '³', insert: '³', cursorBack: 0),
              (label: 'π', insert: 'π', cursorBack: 0),
              (label: '2π', insert: '2π', cursorBack: 0),
              (label: 'a', insert: 'a', cursorBack: 0),
              (label: 'm', insert: 'm', cursorBack: 0),
              (label: 'n', insert: 'n', cursorBack: 0),
              (label: 'x', insert: 'x', cursorBack: 0),
              (label: 'r', insert: 'r', cursorBack: 0),
            ],
          ),
          const SizedBox(height: 14),
          _buildSectionTitle("3. Tap the Letter to Make the Subject:"),
          const SizedBox(height: 8),
          if (detectedVars.isEmpty)
            Text(
              'Fill in letters above (e.g. x, n, m) and they will appear here as tappable buttons!',
              style: TextStyle(
                fontSize: 12.5,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: detectedVars.map((letter) {
                final bool sel = _selectedTarget == letter;
                return ChoiceChip(
                  label: Text(
                    'Make "$letter" the subject',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.green.shade700,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: sel
                        ? Colors.green.shade700
                        : Colors.deepPurple.shade300,
                    width: 1.6,
                  ),
                  showCheckmark: true,
                  checkmarkColor: Colors.white,
                  onSelected: (_) => setState(() => _selectedTarget = letter),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  /// Kid-Friendly Word Problems Builder with SEPARATE labelled boxes (zero "V=898 1/3, h=70" strings!).
  Widget _buildWordProblemsForm() {
    const List<Map<String, String>> wpTemplates = [
      {'k': 'wp_cone', 'l': 'Cone Volume: V = (1/3)πr²h (Find r)', 't': 'r'},
      {'k': 'wp_bill', 'l': 'Electricity Bill: b = 40 + 2W/3 (Find W)', 't': 'W'},
      {'k': 'wp_interest', 'l': 'Simple Interest: I = PRT/100 (Find T)', 't': 'T'},
      {'k': 'wp_intercepts', 'l': 'Intercepts: x/a + y/b = 1 (Find x)', 't': 'x'},
      {'k': 'wp_energy', 'l': 'Energy: E = mv²/2 + mgh (Find v)', 't': 'v'},
      {'k': 'wp_lens_eval', 'l': 'Lens Formula: 1/f = 1/u + 1/v (Find v)', 't': 'v'},
      {'k': 'wp_a2w2', 'l': 'Square Factor: x² = a² − a²w² (Find a)', 't': 'a'},
    ];

    Widget box(TextEditingController c, String label, String hint) =>
        MathSlotBox(controller: c, label: label, hint: hint);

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
          _buildSectionTitle("1. Choose Word Problem Formula:"),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _selectedWpKey,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            items: wpTemplates
                .map(
                  (e) => DropdownMenuItem(
                value: e['k'],
                child: Text(
                  e['l']!,
                  style: const TextStyle(fontSize: 12.5),
                ),
              ),
            )
                .toList(),
            onChanged: (v) {
              if (v != null) {
                final match = wpTemplates.firstWhere((e) => e['k'] == v);
                setState(() {
                  _selectedWpKey = v;
                  _selectedTarget = match['t']!;
                  _clearWpBoxes();
                });
              }
            },
          ),
          const SizedBox(height: 14),
          _buildSectionTitle("2. Enter the Given Numbers in Each Box:"),
          const SizedBox(height: 10),
          if (_selectedWpKey == 'wp_cone')
            Row(
              children: [
                Expanded(child: box(_wpBox1, 'Volume (V)', '898 1/3')),
                const SizedBox(width: 8),
                Expanded(child: box(_wpBox2, 'Height (h)', '70')),
                const SizedBox(width: 8),
                Expanded(child: box(_wpBox3, 'π (Pi)', '22/7')),
              ],
            )
          else if (_selectedWpKey == 'wp_bill')
            box(_wpBox1, 'Electricity Bill (b in ₦)', '2456')
          else if (_selectedWpKey == 'wp_interest')
              Row(
                children: [
                  Expanded(child: box(_wpBox1, 'Principal (P)', '3800')),
                  const SizedBox(width: 8),
                  Expanded(child: box(_wpBox2, 'Rate (R%)', '4 1/2')),
                  const SizedBox(width: 8),
                  Expanded(child: box(_wpBox3, 'Interest (I)', '342')),
                ],
              )
            else if (_selectedWpKey == 'wp_intercepts')
                Row(
                  children: [
                    Expanded(child: box(_wpBox1, 'a', '4')),
                    const SizedBox(width: 8),
                    Expanded(child: box(_wpBox2, 'b', '1')),
                    const SizedBox(width: 8),
                    Expanded(child: box(_wpBox3, 'y', '-2')),
                  ],
                )
              else if (_selectedWpKey == 'wp_energy')
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: box(_wpBox1, 'Mass (m)', '35')),
                          const SizedBox(width: 8),
                          Expanded(child: box(_wpBox2, 'Height (h)', '15')),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: box(_wpBox3, 'Gravity (g)', '9.8')),
                          const SizedBox(width: 8),
                          Expanded(child: box(_wpBox4, 'Energy (E)', '7600')),
                        ],
                      ),
                    ],
                  )
                else if (_selectedWpKey == 'wp_lens_eval')
                    Row(
                      children: [
                        Expanded(child: box(_wpBox1, 'Focal length (f)', '6')),
                        const SizedBox(width: 8),
                        Expanded(child: box(_wpBox2, 'Object dist (u)', '10')),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Expanded(child: box(_wpBox1, 'Value of x', '10')),
                        const SizedBox(width: 8),
                        Expanded(child: box(_wpBox2, 'Value of w', '1/2')),
                      ],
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
                    "Snap a photo of any Change of Subject formula from your notebook or textbook — no typing needed!",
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
              labelText: "Or Type Question in Plain English",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Make n the subject of x = square root of (n squared minus m squared) over m",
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
                "Snap / Extract & Rearrange Formula",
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
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                avatar: Icon(
                  Icons.widgets_outlined,
                  size: 17,
                  color: _builderTab == 0 ? Colors.white : Colors.deepPurple,
                ),
                label: Text(
                  'Visual Formula Shapes',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                    color: _builderTab == 0 ? Colors.white : Colors.deepPurple,
                  ),
                ),
                selected: _builderTab == 0,
                selectedColor: Colors.deepPurple,
                backgroundColor: Colors.deepPurple.shade50,
                showCheckmark: false,
                onSelected: (_) => setState(() => _builderTab = 0),
              ),
              ChoiceChip(
                avatar: Icon(
                  Icons.calculate_outlined,
                  size: 17,
                  color: _builderTab == 1 ? Colors.white : Colors.deepPurple,
                ),
                label: Text(
                  'Word Problems + Numbers',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                    color: _builderTab == 1 ? Colors.white : Colors.deepPurple,
                  ),
                ),
                selected: _builderTab == 1,
                selectedColor: Colors.deepPurple,
                backgroundColor: Colors.deepPurple.shade50,
                showCheckmark: false,
                onSelected: (_) => setState(() => _builderTab = 1),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_builderTab == 0) ...[
            _buildShapeCardPicker(),
            const SizedBox(height: 14),
            _buildVisualSlotsEditor(),
          ] else
            _buildWordProblemsForm(),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _solveManual,
            icon: const Icon(Icons.swap_horiz_rounded, color: Colors.white),
            label: const Text(
              "Rearrange Formula Step-by-Step",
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
      Sss1ChangeOfSubjectCanvasData cd,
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
                        fontSize: 14.0,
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

    final Sss1ChangeOfSubjectCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
    const double canvasHeight = 460.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Transformation Pipeline Visualizer:",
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
          'Change of Subject of Formulae',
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