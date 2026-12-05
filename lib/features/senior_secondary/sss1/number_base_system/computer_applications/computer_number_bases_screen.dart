import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'computer_number_bases_logic.dart';
import 'computer_number_bases_models.dart';

class ComputerNumberBasesScreen extends StatefulWidget {
  const ComputerNumberBasesScreen({super.key});

  @override
  State<ComputerNumberBasesScreen> createState() =>
      _ComputerNumberBasesScreenState();
}

class _ComputerNumberBasesScreenState extends State<ComputerNumberBasesScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Visual Builder
  int _mode = 0; // 0: Grouping, 1: Storage, 2: ASCII, 3: Logic Gates, 4: 2's Comp & RGB

  String _subOption = 'bin_to_hex';
  String _fromUnit = 'KB';
  String _toUnit = 'Bits';
  String _selectedGate = 'AND';

  // Live Interactive Logic-Gate Input Switches (Mode 3)!
  int _gateInputA = 1;
  int _gateInputB = 1;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _ctrl1 = TextEditingController();

  ComputerBaseResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _ctrl1.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _applyPreset(ComputerBasePreset p) {
    setState(() {
      _mode = p.mode;
      _ctrl1.text = p.input1;
      if (p.mode == 0) {
        _subOption = p.subOption;
      } else if (p.mode == 1) {
        _fromUnit = p.input2;
        _toUnit = p.subOption;
      } else if (p.mode == 2) {
        _subOption = p.subOption.isEmpty ? 'encode' : p.subOption;
      } else if (p.mode == 3) {
        _selectedGate = p.input1;
      } else if (p.mode == 4) {
        _subOption = p.subOption.isEmpty ? 'twos_encode' : p.subOption;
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
            'Please enter an ICT / computer number base question or upload a photo.',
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
      You are a strict JSON extractor for SS1 Mathematics & ICT — Applications of Number Bases in Computers.
      Classify mode:
      - mode 0 (3-Bit / 4-Bit Fast Grouping: Binary <-> Octal / Hex):
        * subOption: "bin_to_hex", "bin_to_oct", "hex_to_bin", or "oct_to_bin".
        * input1: clean number string (e.g. "1101101011" or "2F9").
      - mode 1 (Computer Storage / Memory Units: Bits, Nibbles, Bytes, KB, MB, GB, TB):
        * input1: numeric value (e.g. "4"), input2: fromUnit, subOption: toUnit.
      - mode 2 (ASCII Text <-> Binary / Hex):
        * subOption: "encode" (text->binary/hex), "decode_bin" (8-bit binary->text), or "decode_hex" (hex bytes->text).
        * input1: text string or space-separated bytes.
      - mode 3 (Digital Logic Gates & Truth Tables):
        * input1: one of "AND", "OR", "NOT", "NAND", "NOR", "XOR".
      - mode 4 (8-Bit 2's Complement OR 24-Bit RGB Hex Color):
        * subOption: "twos_encode" (signed integer -128..127), "twos_decode" (8-bit binary->decimal), or "rgb_hex" (#RRGGBB).
        * input1: value (e.g. "-25", "11100111", or "#4E5AE8").

      Return ONLY valid JSON:
      {"mode": 0, "input1": "1101101011", "input2": "", "subOption": "bin_to_hex"}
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

      final int m = ((jsonMap['mode'] as num?)?.toInt() ?? 0).clamp(0, 4);
      final String i1 = (jsonMap['input1'] ?? '').toString();
      final String i2 = (jsonMap['input2'] ?? '').toString();
      final String sub = (jsonMap['subOption'] ?? '').toString();

      setState(() {
        _mode = m;
        _ctrl1.text = i1;
        if (m == 0) {
          _subOption = const [
            'bin_to_hex',
            'bin_to_oct',
            'hex_to_bin',
            'oct_to_bin',
          ].contains(sub)
              ? sub
              : 'bin_to_hex';
        } else if (m == 1) {
          _fromUnit = ComputerNumberBasesLogic.storageUnits.contains(i2)
              ? i2
              : 'KB';
          _toUnit = ComputerNumberBasesLogic.storageUnits.contains(sub)
              ? sub
              : 'Bits';
        } else if (m == 2) {
          _subOption =
          const ['encode', 'decode_bin', 'decode_hex'].contains(sub)
              ? sub
              : 'encode';
        } else if (m == 3) {
          final String g = i1.trim().toUpperCase();
          _selectedGate =
          ComputerNumberBasesLogic.logicGates.contains(g) ? g : 'AND';
        } else {
          _subOption =
          const ['twos_encode', 'twos_decode', 'rgb_hex'].contains(sub)
              ? sub
              : 'twos_encode';
        }
        _inputMode = 1;
      });
      _solveManual();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Mode Card or 1-tap preset in the Computer Builder.',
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
    late ComputerBaseResult res;
    if (_mode == 0) {
      res = ComputerNumberBasesLogic.solve(
        mode: 0,
        input1: _ctrl1.text,
        subOption: _subOption,
      );
    } else if (_mode == 1) {
      res = ComputerNumberBasesLogic.solve(
        mode: 1,
        input1: _ctrl1.text,
        input2: _fromUnit,
        subOption: _toUnit,
      );
    } else if (_mode == 2) {
      res = ComputerNumberBasesLogic.solve(
        mode: 2,
        input1: _ctrl1.text,
        subOption: _subOption,
      );
    } else if (_mode == 3) {
      res = ComputerNumberBasesLogic.solve(
        mode: 3,
        input1: _selectedGate,
      );
    } else {
      res = ComputerNumberBasesLogic.solve(
        mode: 4,
        input1: _ctrl1.text,
        subOption: _subOption,
      );
    }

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
    final String raw = _ctrl1.text.trim();
    final String safeRaw = raw.isEmpty
        ? '\\square'
        : '\\text{${ComputerNumberBasesLogic.escTexText(raw)}}';

    switch (_mode) {
      case 0:
        if (_subOption == 'bin_to_hex') {
          return '${safeRaw}_2 \\xrightarrow{4\\text{-bit}} (\\; ? \\;)_{16}';
        }
        if (_subOption == 'bin_to_oct') {
          return '${safeRaw}_2 \\xrightarrow{3\\text{-bit}} (\\; ? \\;)_8';
        }
        if (_subOption == 'hex_to_bin') {
          return '${safeRaw}_{16} \\xrightarrow{4\\text{-bit}} (\\; ? \\;)_2';
        }
        return '${safeRaw}_8 \\xrightarrow{3\\text{-bit}} (\\; ? \\;)_2';
      case 1:
        return '$safeRaw \\text{ $_fromUnit} \\longrightarrow (\\; ? \\;) \\text{ $_toUnit}';
      case 2:
        return _subOption == 'encode'
            ? '\\text{ASCII Encode: } "$safeRaw" \\longrightarrow \\text{8-Bit Bytes \\& Hex}'
            : '\\text{ASCII Decode: } $safeRaw \\longrightarrow \\text{Text}';
      case 3:
        return '\\textbf{$_selectedGate Logic Gate} \\; (0 = \\text{OFF}, \\; 1 = \\text{ON})';
      default:
        if (_subOption == 'rgb_hex') {
          return '\\text{24-Bit RGB Color: } $safeRaw \\longrightarrow rgb(R, G, B)';
        }
        return _subOption == 'twos_decode'
            ? '\\text{8-Bit 2\'s Comp Decode: } ${safeRaw}_2 \\longrightarrow (\\; ? \\;)_{10}'
            : '\\text{8-Bit 2\'s Comp Encode: } ${safeRaw}_{10} \\longrightarrow (\\; ? \\;)_2';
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
    const presets = ComputerNumberBasesLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS1 & ICT Computer Examples (1-Tap):",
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
                    Icons.memory_rounded,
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
      (id: 0, title: 'Bit Grouping', sub: '3-Bit Octal &\n4-Bit Hex'),
      (id: 1, title: 'Memory Units', sub: 'Bits, Bytes,\nKB..TB (2¹⁰)'),
      (id: 2, title: 'ASCII Codec', sub: 'Text ↔ 8-Bit\nBinary & Hex'),
      (id: 3, title: 'Logic Gates', sub: 'Live Circuit &\nTruth Table'),
      (id: 4, title: "2's Comp/RGB", sub: 'Signed Bytes &\n24-Bit Colors'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Computer Application Module:"),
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
                      _ctrl1.clear();
                      if (m.id == 0) _subOption = 'bin_to_hex';
                      if (m.id == 2) _subOption = 'encode';
                      if (m.id == 4) _subOption = 'twos_encode';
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
                            fontSize: 12.6,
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
            label: 'Live Computer Systems Expression Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Computers store instructions, text, images, and logic purely in Binary (Base 2) and Hexadecimal (Base 16).',
          ),
          const SizedBox(height: 12),

          if (_mode == 0) ...[
            _buildSectionTitle("2. Choose Grouping Direction:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (k: 'bin_to_hex', l: 'Binary → Hex (4-Bit)'),
                (k: 'bin_to_oct', l: 'Binary → Octal (3-Bit)'),
                (k: 'hex_to_bin', l: 'Hex → Binary'),
                (k: 'oct_to_bin', l: 'Octal → Binary'),
              ].map((o) {
                final bool sel = _subOption == o.k;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
                    style: TextStyle(
                      fontSize: 11.4,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.teal.shade700,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _subOption = o.k),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            MathSlotBox(
              controller: _ctrl1,
              label: _subOption.startsWith('bin')
                  ? 'Binary Number (0s and 1s)'
                  : (_subOption.startsWith('hex')
                  ? 'Hexadecimal Number (0–9, A–F)'
                  : 'Octal Number (0–7)'),
              hint: _subOption.startsWith('bin')
                  ? 'e.g. 1101101011'
                  : (_subOption.startsWith('hex') ? 'e.g. 2F9' : 'e.g. 745'),
              keyboardType: TextInputType.text,
              onChanged: () => setState(() {}),
            ),
          ] else if (_mode == 1) ...[
            MathSlotBox(
              controller: _ctrl1,
              label: 'Storage / Memory Size',
              hint: 'e.g. 4, 2.5, or 1',
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _fromUnit,
                    decoration: InputDecoration(
                      labelText: 'From Unit',
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: ComputerNumberBasesLogic.storageUnits
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _fromUnit = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _toUnit,
                    decoration: InputDecoration(
                      labelText: 'To Unit',
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: ComputerNumberBasesLogic.storageUnits
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _toUnit = v);
                    },
                  ),
                ),
              ],
            ),
          ] else if (_mode == 2) ...[
            _buildSectionTitle("2. Choose ASCII Direction:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (k: 'encode', l: 'Text → Binary & Hex'),
                (k: 'decode_hex', l: 'Hex Bytes → Text'),
                (k: 'decode_bin', l: '8-Bit Binary → Text'),
              ].map((o) {
                final bool sel = _subOption == o.k;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
                    style: TextStyle(
                      fontSize: 11.4,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.teal.shade700,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _subOption = o.k;
                    _ctrl1.clear();
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            MathSlotBox(
              controller: _ctrl1,
              label: _subOption == 'encode'
                  ? 'ASCII Text String (Max 10 Chars)'
                  : (_subOption == 'decode_hex'
                  ? 'Hex Bytes (Space-Separated)'
                  : '8-Bit Binary Bytes (Space-Separated)'),
              hint: _subOption == 'encode'
                  ? 'e.g. MATH or A#1'
                  : (_subOption == 'decode_hex'
                  ? 'e.g. 47 55 52 55'
                  : 'e.g. 01001000 01001001'),
              keyboardType: TextInputType.text,
              onChanged: () => setState(() {}),
            ),
          ] else if (_mode == 3) ...[
            _buildSectionTitle("2. Choose Digital Logic Gate:"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ComputerNumberBasesLogic.logicGates.map((g) {
                final bool sel = _selectedGate == g;
                return ChoiceChip(
                  label: Text(
                    '$g Gate',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() => _selectedGate = g);
                    _solveManual();
                  },
                );
              }).toList(),
            ),
          ] else ...[
            _buildSectionTitle("2. Choose Tool (2's Complement or RGB Color):"),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                (k: 'twos_encode', l: "Encode 2's Comp (Dec → 8-Bit)"),
                (k: 'twos_decode', l: "Decode 2's Comp (8-Bit → Dec)"),
                (k: 'rgb_hex', l: 'RGB Hex Color (#RRGGBB)'),
              ].map((o) {
                final bool sel = _subOption == o.k;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    o.l,
                    style: TextStyle(
                      fontSize: 11.3,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  selected: sel,
                  selectedColor: Colors.teal.shade700,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _subOption = o.k;
                    _ctrl1.clear();
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            MathSlotBox(
              controller: _ctrl1,
              label: _subOption == 'rgb_hex'
                  ? '6-Digit Hex Color Code'
                  : (_subOption == 'twos_decode'
                  ? 'Signed 8-Bit Binary Byte'
                  : 'Signed Integer (−128 to +127)'),
              hint: _subOption == 'rgb_hex'
                  ? 'e.g. #4E5AE8'
                  : (_subOption == 'twos_decode'
                  ? 'e.g. 11100111'
                  : 'e.g. -25'),
              keyboardType: TextInputType.text,
              onChanged: () => setState(() {}),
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
                  "💻 Computer Builder",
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
                    "Snap a photo or type any SS1 / ICT question on binary grouping, storage units (KB/MB/GB/TB), ASCII, logic gates, 2's complement, or RGB hex colors!",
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
              labelText: "Computer Number Base Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Convert 4 KB to bits, or find the 8-bit 2's complement of −25, or build the XOR gate truth table.",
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
                "Extract & Compute Step-by-Step",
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
            icon: const Icon(Icons.memory_rounded, color: Colors.white),
            label: const Text(
              "Compute & Visualize Step-by-Step",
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

  /// Overflow-Safe Native Flutter Tables for ASCII Bytes (Mode 2) &
  /// Interactive Logic-Gate Truth Table (Mode 3)!
  Widget _buildNativeDataTableCard(ComputerBaseResult res) {
    if (res.asciiEntries.isNotEmpty) {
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
                Icon(Icons.text_fields_rounded,
                    color: Colors.indigo.shade800, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'ASCII Character Byte Table (1 Character = 1 Byte = 8 Bits):',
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
                  columnWidths: const {
                    0: FixedColumnWidth(72),
                    1: FixedColumnWidth(104),
                    2: FixedColumnWidth(132),
                    3: FixedColumnWidth(88),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(color: Colors.indigo.shade100),
                      children: const [
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Center(
                              child: Text('Char',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12))),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Center(
                              child: Text('ASCII (10)',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12))),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Center(
                              child: Text('8-Bit Binary',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12))),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Center(
                              child: Text('Hex (16)',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12))),
                        ),
                      ],
                    ),
                    for (final e in res.asciiEntries)
                      TableRow(
                        decoration: const BoxDecoration(color: Colors.white),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Center(
                              child: Text(
                                e.charDisplay,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Center(child: Text('${e.asciiCode}')),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Center(
                              child: Text(
                                e.binary8Bit,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                  color: Colors.teal.shade900,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Center(
                              child: Text(
                                '${e.hex2Digit}₁₆',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade900,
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

    if (res.truthRows.isNotEmpty) {
      final bool isNot = res.canvasData.gateType == 'NOT';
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
                Icon(Icons.developer_board_rounded,
                    color: Colors.indigo.shade800, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Interactive ${res.canvasData.gateType} Truth Table (Tap Any Row to Test on Circuit!)',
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
                  columnWidths: isNot
                      ? const {
                    0: FixedColumnWidth(110),
                    1: FixedColumnWidth(140),
                  }
                      : const {
                    0: FixedColumnWidth(96),
                    1: FixedColumnWidth(96),
                    2: FixedColumnWidth(140),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(color: Colors.indigo.shade100),
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: Center(
                              child: Text('Input A',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.5))),
                        ),
                        if (!isNot)
                          const Padding(
                            padding: EdgeInsets.all(8),
                            child: Center(
                                child: Text('Input B',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12.5))),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Center(
                              child: Text(
                                  'Output (${res.canvasData.booleanFormulaPlain})',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.5))),
                        ),
                      ],
                    ),
                    for (final r in res.truthRows)
                      TableRow(
                        decoration: BoxDecoration(
                          color: (r.inputA == _gateInputA &&
                              (isNot || r.inputB == _gateInputB))
                              ? Colors.amber.shade200
                              : Colors.white,
                        ),
                        children: [
                          InkWell(
                            onTap: () => setState(() {
                              _gateInputA = r.inputA;
                              if (r.inputB != null) _gateInputB = r.inputB!;
                            }),
                            child: Padding(
                              padding: const EdgeInsets.all(9),
                              child: Center(
                                child: Text(
                                  '${r.inputA}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                          if (!isNot)
                            InkWell(
                              onTap: () => setState(() {
                                _gateInputA = r.inputA;
                                if (r.inputB != null) _gateInputB = r.inputB!;
                              }),
                              child: Padding(
                                padding: const EdgeInsets.all(9),
                                child: Center(
                                  child: Text(
                                    '${r.inputB}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ),
                          InkWell(
                            onTap: () => setState(() {
                              _gateInputA = r.inputA;
                              if (r.inputB != null) _gateInputB = r.inputB!;
                            }),
                            child: Padding(
                              padding: const EdgeInsets.all(9),
                              child: Center(
                                child: Text(
                                  '${r.outputY} (${r.outputY == 1 ? "ON" : "OFF"})',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: r.outputY == 1
                                        ? Colors.green.shade800
                                        : Colors.blueGrey.shade700,
                                  ),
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

  /// Live Logic-Gate Toggle Switch Bar (Mode 3)!
  Widget _buildLiveGateSwitchBar(ComputerBaseCanvasData cd) {
    final bool isNot = cd.gateType == 'NOT';
    final int outY = ComputerNumberBasesLogic.evalGate(
      cd.gateType,
      _gateInputA,
      _gateInputB,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.teal.shade300, width: 1.5),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          ChoiceChip(
            label: Text(
              'Input A = $_gateInputA (${_gateInputA == 1 ? "ON" : "OFF"})',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _gateInputA == 1 ? Colors.white : Colors.blueGrey.shade900,
              ),
            ),
            selected: _gateInputA == 1,
            selectedColor: Colors.green.shade700,
            backgroundColor: Colors.white,
            showCheckmark: false,
            onSelected: (_) =>
                setState(() => _gateInputA = _gateInputA == 1 ? 0 : 1),
          ),
          if (!isNot)
            ChoiceChip(
              label: Text(
                'Input B = $_gateInputB (${_gateInputB == 1 ? "ON" : "OFF"})',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color:
                  _gateInputB == 1 ? Colors.white : Colors.blueGrey.shade900,
                ),
              ),
              selected: _gateInputB == 1,
              selectedColor: Colors.green.shade700,
              backgroundColor: Colors.white,
              showCheckmark: false,
              onSelected: (_) =>
                  setState(() => _gateInputB = _gateInputB == 1 ? 0 : 1),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: outY == 1 ? Colors.green.shade800 : Colors.blueGrey.shade700,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Output Y = $outY (${outY == 1 ? "HIGH / ON" : "LOW / OFF"})',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControlBar(ComputerBaseResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final ComputerBaseStep activeInfo =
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
                        ? '**Interactive Computer Systems Schematic Shown!** Tap **Step 1** or any step card below to spotlight each stage.'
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
      ComputerBaseCanvasData cd,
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
                  painter: _ComputerSystemsVisualPainter(
                    data: cd,
                    highlightStep: highlightStep,
                    liveGateA: _gateInputA,
                    liveGateB: _gateInputB,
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

    final ComputerBaseCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 700.0);
    const double canvasHeight = 510.0;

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
        if (_result!.infoNotice.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.blue.shade300, width: 1.4),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded,
                    color: Colors.blue.shade800, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _result!.infoNotice,
                    style: TextStyle(
                      fontSize: 12.6,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (_result!.asciiEntries.isNotEmpty || _result!.truthRows.isNotEmpty) ...[
          _buildNativeDataTableCard(_result!),
          const SizedBox(height: 20),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Computer Systems Schematic:",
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
        if (cd.visualKind == ComputerBaseVisualKind.logicGateCircuitBoard) ...[
          _buildLiveGateSwitchBar(cd),
          const SizedBox(height: 10),
        ] else ...[
          _buildPlaybackControlBar(_result!),
          const SizedBox(height: 10),
        ],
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
        const SizedBox(height: 30),
        const Text(
          "2. Verified Computer Systems Answers:",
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
          "4. Step-by-Step Guide (Tap Any Step to Spotlight on Schematic!):",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 17.5,
          ),
        ),
        const SizedBox(height: 8),
        ..._result!.steps.map((ComputerBaseStep st) {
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
                            : '💻 ${st.ruleUsed}',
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
          'Number Bases in Computers',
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

/// Interactive Computer Systems CustomPainter covering all 6 Visual Schematics:
/// 1. 3-Bit / 4-Bit Grouping Brackets
/// 2. Binary Powers-of-2 Storage Hierarchy Ladder (Bits → TB)
/// 3. ASCII 8-Bit Character Byte Registers
/// 4. Authentic IEEE/ANSI Logic Gate Circuits with Live Green/Grey Signal Wires
/// 5. Signed 8-Bit 2's Complement Register (−128, 64, 32, 16, 8, 4, 2, 1)
/// 6. 24-Bit RGB True-Color Swatch, Channel Intensity Bars & Binary Bytes
class _ComputerSystemsVisualPainter extends CustomPainter {
  final ComputerBaseCanvasData data;
  final int highlightStep;
  final int liveGateA;
  final int liveGateB;

  const _ComputerSystemsVisualPainter({
    required this.data,
    required this.highlightStep,
    required this.liveGateA,
    required this.liveGateB,
  });

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 11.2,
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

    final bool s1Hot = highlightStep != -1 &&
        data.stage1HighlightSteps.contains(highlightStep);
    final bool s2Hot = highlightStep != -1 &&
        data.stage2HighlightSteps.contains(highlightStep);

    switch (data.visualKind) {
    // =======================================================================
    // 1. 3-BIT / 4-BIT COMPUTER GROUPING BRACKETS
    // =======================================================================
      case ComputerBaseVisualKind.bitGroupingBoard:
        final groups = data.bitGroups;
        if (groups.isEmpty) return;

        _drawText(
          canvas,
          data.isExpandingToBinary
              ? 'Direct Base-${data.otherBase} → ${data.groupSize}-Bit Binary Expansion'
              : 'Direct ${data.groupSize}-Bit Binary Grouping → Base ${data.otherBase} (Weights: ${data.groupSize == 4 ? "8-4-2-1" : "4-2-1"})',
          Offset(size.width / 2, 18),
          fontSize: 11.2,
          color: Colors.deepPurple.shade900,
        );

        final int n = groups.length;
        const double gap = 12.0;
        final double boxW =
        math.min(92.0, (size.width - 48 - gap * (n - 1)) / n);
        final double totalW = n * boxW + (n - 1) * gap;
        final double startX = size.width / 2 - totalW / 2;

        final double topY = 58.0;
        final double midY = 104.0;
        final double botY = 148.0;

        const List<Color> blockPalette = [
          Color(0xFFEDE7F6),
          Color(0xFFE0F2F1),
          Color(0xFFFFF8E1),
          Color(0xFFE3F2FD),
        ];

        for (int i = 0; i < n; i++) {
          final g = groups[i];
          final double cx = startX + i * (boxW + gap) + boxW / 2;
          final Color bg = blockPalette[i % blockPalette.length];

          final Rect topBox =
          Rect.fromCenter(center: Offset(cx, topY), width: boxW, height: 34);
          final Rect botBox =
          Rect.fromCenter(center: Offset(cx, botY), width: boxW, height: 34);

          canvas.drawRRect(
              RRect.fromRectAndRadius(topBox, const Radius.circular(8)),
              Paint()..color = s1Hot ? Colors.amber.shade100 : bg);
          canvas.drawRRect(
            RRect.fromRectAndRadius(topBox, const Radius.circular(8)),
            Paint()
              ..color = s1Hot ? Colors.deepOrange : Colors.deepPurple.shade600
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );

          canvas.drawRRect(
              RRect.fromRectAndRadius(botBox, const Radius.circular(8)),
              Paint()..color = s2Hot ? Colors.green.shade100 : Colors.green.shade50);
          canvas.drawRRect(
            RRect.fromRectAndRadius(botBox, const Radius.circular(8)),
            Paint()
              ..color = Colors.green.shade800
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.8,
          );

          _drawText(
            canvas,
            data.isExpandingToBinary ? g.targetDigit : g.bits,
            topBox.center,
            fontSize: 13.0,
            color: Colors.deepPurple.shade900,
          );
          _drawText(
            canvas,
            '↓ (${g.decimalValue}₁₀)',
            Offset(cx, midY),
            fontSize: 10.0,
            color: Colors.teal.shade900,
          );
          _drawText(
            canvas,
            data.isExpandingToBinary ? g.bits : g.targetDigit,
            botBox.center,
            fontSize: 13.4,
            color: Colors.green.shade900,
          );
        }
        break;

    // =======================================================================
    // 2. BINARY POWERS-OF-2 STORAGE HIERARCHY LADDER (Bits → TB)
    // =======================================================================
      case ComputerBaseVisualKind.storageLadderBoard:
        _drawText(
          canvas,
          'Binary Computer Memory Ladder (×4, ×2, then ×1,024 = 2¹⁰ at Every Prefix!)',
          Offset(size.width / 2, 18),
          fontSize: 10.8,
          color: Colors.deepPurple.shade900,
        );

        const units = ComputerNumberBasesLogic.storageUnits;
        const stepLabels = ['×4', '×2', '×1024', '×1024', '×1024', '×1024'];
        final int n = units.length;
        const double gap = 16.0;
        final double boxW =
        math.min(72.0, (size.width - 40 - gap * (n - 1)) / n);
        final double totalW = n * boxW + (n - 1) * gap;
        final double startX = size.width / 2 - totalW / 2;
        final double cy = size.height * 0.48;

        for (int i = 0; i < n; i++) {
          final String u = units[i];
          final bool isFrom = u == data.fromUnit;
          final bool isTo = u == data.toUnit;
          final double cx = startX + i * (boxW + gap) + boxW / 2;
          final Rect r =
          Rect.fromCenter(center: Offset(cx, cy), width: boxW, height: 42);

          canvas.drawRRect(
            RRect.fromRectAndRadius(r, const Radius.circular(8)),
            Paint()
              ..color = isFrom
                  ? Colors.deepPurple.shade100
                  : (isTo ? Colors.green.shade100 : Colors.white),
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(r, const Radius.circular(8)),
            Paint()
              ..color = isFrom
                  ? Colors.deepPurple
                  : (isTo ? Colors.green.shade800 : Colors.blueGrey.shade300)
              ..style = PaintingStyle.stroke
              ..strokeWidth = (isFrom || isTo) ? 2.4 : 1.3,
          );
          _drawText(
            canvas,
            u,
            r.center,
            fontSize: 12.2,
            color: isFrom
                ? Colors.deepPurple.shade900
                : (isTo ? Colors.green.shade900 : Colors.black87),
          );
          if (isFrom) {
            _drawText(canvas, 'FROM', Offset(cx, cy - 30),
                fontSize: 9.2, color: Colors.deepPurple);
          }
          if (isTo) {
            _drawText(canvas, 'TARGET', Offset(cx, cy + 31),
                fontSize: 9.2, color: Colors.green.shade800);
          }

          if (i < n - 1) {
            final double x1 = r.right + 1;
            final double x2 = r.right + gap - 1;
            canvas.drawLine(
              Offset(x1, cy),
              Offset(x2, cy),
              Paint()
                ..color = Colors.teal.shade700
                ..strokeWidth = 1.6,
            );
            _drawText(
              canvas,
              stepLabels[i],
              Offset((x1 + x2) / 2, cy - 11),
              fontSize: 8.2,
              color: Colors.teal.shade900,
            );
          }
        }

        _drawText(
          canvas,
          '${data.inputStorageText}  =  ${data.totalBitsFormatted} bits  =  ${data.outputStorageText}',
          Offset(size.width / 2, size.height - 22),
          fontSize: 11.4,
          color: Colors.green.shade900,
          pillBg: true,
          pillColor: Colors.green.shade50,
        );
        break;

    // =======================================================================
    // 3. ASCII 8-BIT CHARACTER BYTE STREAM
    // =======================================================================
      case ComputerBaseVisualKind.asciiByteStreamBoard:
        final items = data.asciiEntries;
        if (items.isEmpty) return;

        _drawText(
          canvas,
          data.isAsciiDecoding
              ? 'ASCII Byte Stream Decoder (Byte → Decimal → Character)'
              : 'ASCII Character Byte Registers (1 Character = 1 Byte = 8 Bits)',
          Offset(size.width / 2, 18),
          fontSize: 11.0,
          color: Colors.deepPurple.shade900,
        );

        final int n = items.length;
        const double gap = 8.0;
        final double cardW =
        math.min(112.0, (size.width - 36 - gap * (n - 1)) / n);
        final double totalW = n * cardW + (n - 1) * gap;
        final double startX = size.width / 2 - totalW / 2;
        final double cy = size.height * 0.56;

        for (int i = 0; i < n; i++) {
          final e = items[i];
          final double cx = startX + i * (cardW + gap) + cardW / 2;
          final Rect r =
          Rect.fromCenter(center: Offset(cx, cy), width: cardW, height: 108);
          canvas.drawRRect(
            RRect.fromRectAndRadius(r, const Radius.circular(8)),
            Paint()..color = Colors.deepPurple.shade50,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(r, const Radius.circular(8)),
            Paint()
              ..color = Colors.deepPurple.shade700
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );

          _drawText(canvas, "'${e.charDisplay}'", Offset(cx, r.top + 18),
              fontSize: 13.0, color: Colors.deepPurple.shade900);
          _drawText(canvas, 'ASCII ${e.asciiCode}', Offset(cx, r.top + 42),
              fontSize: 9.8, color: Colors.blueGrey.shade800);
          _drawText(canvas, e.binary8Bit, Offset(cx, r.top + 66),
              fontSize: cardW < 72 ? 8.2 : 9.8, color: Colors.teal.shade900);
          _drawText(
            canvas,
            '${e.hex2Digit}₁₆',
            Offset(cx, r.bottom - 16),
            fontSize: 10.8,
            color: Colors.green.shade900,
            pillBg: true,
            pillColor: Colors.green.shade50,
          );
        }
        break;

    // =======================================================================
    // 4. INTERACTIVE IEEE/ANSI LOGIC GATE CIRCUIT SCHEMATIC!
    // =======================================================================
      case ComputerBaseVisualKind.logicGateCircuitBoard:
        final String g = data.gateType;
        final bool isNot = g == 'NOT';
        final int outY = ComputerNumberBasesLogic.evalGate(g, liveGateA, liveGateB);

        final Color wireACol =
        liveGateA == 1 ? Colors.green.shade700 : Colors.blueGrey.shade400;
        final Color wireBCol =
        liveGateB == 1 ? Colors.green.shade700 : Colors.blueGrey.shade400;
        final Color wireYCol =
        outY == 1 ? Colors.green.shade700 : Colors.blueGrey.shade400;

        final Offset c = Offset(size.width * 0.50, size.height * 0.52);
        const double gateW = 104.0;
        const double gateH = 82.0;
        final double gateLeft = c.dx - gateW / 2;
        final double gateRight = c.dx + gateW / 2;

        _drawText(
          canvas,
          'Interactive IEEE/ANSI $g Gate Circuit  (${data.booleanFormulaPlain})',
          Offset(size.width / 2, 18),
          fontSize: 11.4,
          color: Colors.deepPurple.shade900,
        );

        // Input wires
        final double inStart = gateLeft - 115;
        if (isNot) {
          canvas.drawLine(
            Offset(inStart, c.dy),
            Offset(gateLeft, c.dy),
            Paint()
              ..color = wireACol
              ..strokeWidth = liveGateA == 1 ? 4.2 : 2.6,
          );
          _drawText(
            canvas,
            'A = $liveGateA',
            Offset(inStart - 34, c.dy),
            fontSize: 12.0,
            color: wireACol,
            pillBg: true,
            pillColor: liveGateA == 1 ? Colors.green.shade50 : Colors.grey.shade100,
          );
        } else {
          final double yA = c.dy - 22;
          final double yB = c.dy + 22;
          final double wireEnd =
          (g == 'OR' || g == 'NOR' || g == 'XOR') ? gateLeft + 14 : gateLeft;
          canvas.drawLine(
            Offset(inStart, yA),
            Offset(wireEnd, yA),
            Paint()
              ..color = wireACol
              ..strokeWidth = liveGateA == 1 ? 4.2 : 2.6,
          );
          canvas.drawLine(
            Offset(inStart, yB),
            Offset(wireEnd, yB),
            Paint()
              ..color = wireBCol
              ..strokeWidth = liveGateB == 1 ? 4.2 : 2.6,
          );
          _drawText(
            canvas,
            'A = $liveGateA',
            Offset(inStart - 34, yA),
            fontSize: 12.0,
            color: wireACol,
            pillBg: true,
            pillColor: liveGateA == 1 ? Colors.green.shade50 : Colors.grey.shade100,
          );
          _drawText(
            canvas,
            'B = $liveGateB',
            Offset(inStart - 34, yB),
            fontSize: 12.0,
            color: wireBCol,
            pillBg: true,
            pillColor: liveGateB == 1 ? Colors.green.shade50 : Colors.grey.shade100,
          );
        }

        // Output wire + LED Indicator Bulb!
        final bool hasBubble = g == 'NOT' || g == 'NAND' || g == 'NOR';
        final double outStart = hasBubble ? gateRight + 16 : gateRight;
        final double outEnd = gateRight + 115;
        canvas.drawLine(
          Offset(outStart, c.dy),
          Offset(outEnd, c.dy),
          Paint()
            ..color = wireYCol
            ..strokeWidth = outY == 1 ? 4.5 : 2.6,
        );

        // Glowing LED Bulb at Output
        final Offset ledC = Offset(outEnd + 20, c.dy);
        if (outY == 1) {
          canvas.drawCircle(
              ledC, 22, Paint()..color = Colors.green.withAlpha(65));
        }
        canvas.drawCircle(
          ledC,
          13,
          Paint()
            ..color = outY == 1 ? Colors.green.shade600 : Colors.blueGrey.shade300,
        );
        canvas.drawCircle(
          ledC,
          13,
          Paint()
            ..color = Colors.black54
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        _drawText(canvas, '$outY', ledC, fontSize: 12.0, color: Colors.white);
        _drawText(
          canvas,
          outY == 1 ? 'Y = 1 (ON)' : 'Y = 0 (OFF)',
          Offset(ledC.dx, ledC.dy + 26),
          fontSize: 10.6,
          color: wireYCol,
        );

        // Gate Body Shape (IEEE/ANSI standard)
        final Paint bodyFill = Paint()..color = Colors.deepPurple.shade50;
        final Paint bodyStroke = Paint()
          ..color = Colors.deepPurple.shade800
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeJoin = StrokeJoin.round;

        final Path gatePath = Path();
        if (g == 'NOT') {
          gatePath
            ..moveTo(gateLeft, c.dy - gateH / 2)
            ..lineTo(gateRight, c.dy)
            ..lineTo(gateLeft, c.dy + gateH / 2)
            ..close();
        } else if (g == 'AND' || g == 'NAND') {
          final double flatW = gateW * 0.52;
          gatePath
            ..moveTo(gateLeft, c.dy - gateH / 2)
            ..lineTo(gateLeft + flatW, c.dy - gateH / 2)
            ..arcTo(
              Rect.fromCenter(
                center: Offset(gateLeft + flatW, c.dy),
                width: (gateW - flatW) * 2,
                height: gateH,
              ),
              -math.pi / 2,
              math.pi,
              false,
            )
            ..lineTo(gateLeft, c.dy + gateH / 2)
            ..close();
        } else {
          // OR, NOR, XOR curved input & pointed nose
          gatePath
            ..moveTo(gateLeft, c.dy - gateH / 2)
            ..quadraticBezierTo(
                gateLeft + gateW * 0.65, c.dy - gateH / 2, gateRight, c.dy)
            ..quadraticBezierTo(gateLeft + gateW * 0.65, c.dy + gateH / 2,
                gateLeft, c.dy + gateH / 2)
            ..quadraticBezierTo(
                gateLeft + 22, c.dy, gateLeft, c.dy - gateH / 2)
            ..close();
          if (g == 'XOR') {
            final Path xorBar = Path()
              ..moveTo(gateLeft - 9, c.dy - gateH / 2)
              ..quadraticBezierTo(
                  gateLeft + 13, c.dy, gateLeft - 9, c.dy + gateH / 2);
            canvas.drawPath(xorBar, bodyStroke);
          }
        }
        canvas.drawPath(gatePath, bodyFill);
        canvas.drawPath(gatePath, bodyStroke);

        if (hasBubble) {
          final Offset bubC = Offset(gateRight + 8, c.dy);
          canvas.drawCircle(bubC, 7.5, Paint()..color = Colors.white);
          canvas.drawCircle(bubC, 7.5, bodyStroke);
        }

        _drawText(
          canvas,
          g,
          Offset(c.dx - (isNot ? 14 : 4), c.dy),
          fontSize: 13.0,
          color: Colors.deepPurple.shade900,
        );
        break;

    // =======================================================================
    // 5. SIGNED 8-BIT 2's COMPLEMENT REGISTER (−128, 64, 32, 16, 8, 4, 2, 1)
    // =======================================================================
      case ComputerBaseVisualKind.twosComplementBoard:
        _drawText(
          canvas,
          'Signed 8-Bit Register (MSB Sign Bit = −128  •  Remaining Bits = +64 … +1)',
          Offset(size.width / 2, 18),
          fontSize: 10.8,
          color: Colors.deepPurple.shade900,
        );

        const List<int> weights = [-128, 64, 32, 16, 8, 4, 2, 1];
        const double gap = 8.0;
        final double bitW = math.min(60.0, (size.width - 48 - gap * 7) / 8);
        final double totalW = 8 * bitW + 7 * gap;
        final double startX = size.width / 2 - totalW / 2;

        final double wtY = 48.0;
        final double boxY = 84.0;
        final double contribY = 122.0;

        for (int i = 0; i < 8; i++) {
          final double cx = startX + i * (bitW + gap) + bitW / 2;
          final bool isMsb = i == 0;
          final String bit = data.finalSignedBits8[i];
          final bool active = bit == '1';

          _drawText(
            canvas,
            isMsb ? '−128' : '+${weights[i]}',
            Offset(cx, wtY),
            fontSize: 10.0,
            color: isMsb ? Colors.red.shade800 : Colors.teal.shade900,
          );

          final Rect box =
          Rect.fromCenter(center: Offset(cx, boxY), width: bitW, height: 38);
          canvas.drawRRect(
            RRect.fromRectAndRadius(box, const Radius.circular(8)),
            Paint()
              ..color = isMsb
                  ? (active ? Colors.red.shade100 : Colors.green.shade50)
                  : (active ? Colors.deepPurple.shade100 : Colors.white),
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(box, const Radius.circular(8)),
            Paint()
              ..color = isMsb
                  ? Colors.red.shade700
                  : (active
                  ? Colors.deepPurple.shade800
                  : Colors.blueGrey.shade300)
              ..style = PaintingStyle.stroke
              ..strokeWidth = (isMsb || active) ? 2.0 : 1.3,
          );
          _drawText(
            canvas,
            bit,
            box.center,
            fontSize: 15.0,
            color: isMsb ? Colors.red.shade900 : Colors.deepPurple.shade900,
          );

          _drawText(
            canvas,
            active ? '${weights[i]}' : '0',
            Offset(cx, contribY),
            fontSize: 10.2,
            color: active ? Colors.green.shade900 : Colors.grey.shade500,
          );
        }

        _drawText(
          canvas,
          'Signed Value = ${data.signedDecimalVal}₁₀   |   1\'s Comp = ${data.onesCompBits8}₂',
          Offset(size.width / 2, size.height - 20),
          fontSize: 11.4,
          color: Colors.green.shade900,
          pillBg: true,
          pillColor: Colors.green.shade50,
        );
        break;

    // =======================================================================
    // 6. 24-BIT RGB HEX COLOR SWATCH & CHANNEL INTENSITY BARS
    // =======================================================================
      case ComputerBaseVisualKind.rgbColorRegisterBoard:
        final Color swatchCol = Color(data.previewColorArgb ?? 0xFF4E5AE8);

        // Left: Large True-Color Swatch Preview
        final Rect swatchR = Rect.fromLTWH(28, 26, 150, size.height - 52);
        canvas.drawRRect(
          RRect.fromRectAndRadius(swatchR, const Radius.circular(14)),
          Paint()..color = swatchCol,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(swatchR, const Radius.circular(14)),
          Paint()
            ..color = Colors.black54
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        _drawText(
          canvas,
          '#${data.hexColorClean}',
          swatchR.center,
          fontSize: 14.0,
          color: Colors.black87,
          pillBg: true,
        );

        // Right: 3 Channel Intensity Bars + 8-Bit Binary Registers
        final double barLeft = 208.0;
        final double barMaxW = math.max(120.0, size.width - barLeft - 140);
        final channels = [
          (
          lbl: 'RED (${data.hexColorClean.substring(0, 2)}₁₆)',
          val: data.redVal,
          col: Colors.red.shade600,
          ),
          (
          lbl: 'GREEN (${data.hexColorClean.substring(2, 4)}₁₆)',
          val: data.greenVal,
          col: Colors.green.shade600,
          ),
          (
          lbl: 'BLUE (${data.hexColorClean.substring(4, 6)}₁₆)',
          val: data.blueVal,
          col: Colors.blue.shade600,
          ),
        ];

        for (int i = 0; i < 3; i++) {
          final ch = channels[i];
          final double y = 44.0 + i * 54.0;
          _drawText(
            canvas,
            '${ch.lbl}  =  ${ch.val} / 255',
            Offset(barLeft + barMaxW / 2, y - 14),
            fontSize: 10.6,
            color: ch.col,
          );

          final Rect track = Rect.fromLTWH(barLeft, y, barMaxW, 18);
          canvas.drawRRect(
            RRect.fromRectAndRadius(track, const Radius.circular(9)),
            Paint()..color = Colors.grey.shade200,
          );
          final double fillW = math.max(8.0, (ch.val / 255.0) * barMaxW);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(barLeft, y, fillW, 18), const Radius.circular(9)),
            Paint()..color = ch.col,
          );

          final String bin8 = ch.val.toRadixString(2).padLeft(8, '0');
          _drawText(
            canvas,
            '${bin8}₂',
            Offset(barLeft + barMaxW + 58, y + 9),
            fontSize: 10.4,
            color: Colors.deepPurple.shade900,
            pillBg: true,
            pillColor: Colors.deepPurple.shade50,
          );
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ComputerSystemsVisualPainter oldDelegate) =>
      oldDelegate.data != data ||
          oldDelegate.highlightStep != highlightStep ||
          oldDelegate.liveGateA != liveGateA ||
          oldDelegate.liveGateB != liveGateB;
}