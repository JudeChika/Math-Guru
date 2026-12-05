import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/services/math_ai_service.dart';
import '../../../../../core/widgets/math_input_kit.dart';
import 'bearings_and_distances_logic.dart';
import 'bearings_and_distances_models.dart';

class BearingsAndDistancesScreen extends StatefulWidget {
  const BearingsAndDistancesScreen({super.key});

  @override
  State<BearingsAndDistancesScreen> createState() =>
      _BearingsAndDistancesScreenState();
}

class _BearingsAndDistancesScreenState
    extends State<BearingsAndDistancesScreen> {
  int _inputMode = 1; // 0: AI Photo / Text, 1: Bearings & Distances Builder
  int _toolMode = 1; // Default to East–West Baseline or 0..5
  int _subOption = 0;

  final TextEditingController _aiController = TextEditingController();
  bool _isLoadingAI = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // All manual controllers start completely EMPTY on launch!
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _p3Ctrl = TextEditingController();
  final TextEditingController _p4Ctrl = TextEditingController();
  final TextEditingController _unitCtrl = TextEditingController();

  BearingsDistancesResult? _result;
  int _playbackStep = 1;
  bool _showAllSteps = true;

  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _aiController.dispose();
    _p1Ctrl.dispose();
    _p2Ctrl.dispose();
    _p3Ctrl.dispose();
    _p4Ctrl.dispose();
    _unitCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _p1Ctrl.clear();
    _p2Ctrl.clear();
    _p3Ctrl.clear();
    _p4Ctrl.clear();
    _unitCtrl.clear();
  }

  void _applyPreset(BearingsDistancesPreset p) {
    setState(() {
      _toolMode = p.toolMode;
      _subOption = p.subOption;
      _p1Ctrl.text = p.p1;
      _p2Ctrl.text = p.p2;
      _p3Ctrl.text = p.p3;
      _p4Ctrl.text = p.p4;
      _unitCtrl.text = p.unit;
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
            'Please enter a bearings or real-life Sine Rule question or upload a photo.',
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
      final String promptText = '''
      You are a strict JSON extractor for SS2 Mathematics — Bearings, Distances & Real-Life Applications of the Sine Rule (Section 5.3 & Exercise 5c).
      Keep compass bearings like "S36°W", "N45°E", or 3-figure bearings like "159", "256".
      Choose toolMode & subOption:
      - toolMode 0 (Convert Compass <-> 3-Figure Bearing & Back-Bearing): p1 = bearing string (e.g. "S36°W" or "216").
      - toolMode 1 (East-West Baseline Two-Point Bearings: point X is due East of point Y by distance d):
        * p1 = baseline distance d, p2 = bearing of target from WEST point Y, p3 = bearing of target from EAST point X, unit = "m" or "km".
      - toolMode 2 (Two Ships / Objects A & B from Port P):
        * subOption 0 (Given |PA| and bearing of B from A — Example 7): p1 = bearing P->A, p2 = bearing P->B, p3 = |PA|, p4 = bearing A->B.
        * subOption 1 (Given |AB| and bearing of A from B — Ex. 5c Q5): p1 = bearing P->A, p2 = bearing P->B, p3 = |AB|, p4 = bearing B->A.
      - toolMode 3 (Two-Leg Journey / Flight Path):
        * subOption 0 (Given final bearing from Start — Ex. 5c Q2, Q6 WAEC): p1 = leg 1 bearing, p2 = leg 1 distance, p3 = leg 2 bearing, p4 = final bearing of end point from start.
        * subOption 1 (Given final distance |AC| from Start — Ex. 5c Q3): p1 = leg 1 bearing, p2 = leg 1 distance, p3 = leg 2 bearing, p4 = final distance |AC|.
      - toolMode 4 (Real-Life Applications):
        * subOption 0 (Stay wires / included base with 2 ground angles — Q9): p1 = angle A, p2 = angle B, p3 = base |AB|.
        * subOption 1 (Hanging strings / aircraft detour with 2 angles & 1 slanted side — Q7, Q8): p1 = angle opposite known side, p2 = other angle, p3 = known slanted side.
        * subOption 2 (Two angles of elevation on SAME side of building — Q10): p1 = smaller (farther) angle α, p2 = larger (closer) angle β, p3 = distance |AB|.
      - toolMode 5 (Chapter 5 Master Summary).

      Return ONLY valid JSON:
      {"toolMode": 1, "subOption": 0, "p1": "200", "p2": "S78°E", "p3": "S36°W", "p4": "", "unit": "m"}
      User Prompt: "$inputText"
      ''';

      Uint8List? imageBytes;
      if (_selectedImage != null) {
        imageBytes = await _selectedImage!.readAsBytes();
      }

      // Uses centralized MathAiService (gemini-3.8-flash -> gemini-3.5-flash-lite -> gemini-4-hydrogen)
      final Map<String, dynamic> jsonMap = await MathAiService.extractJson(
        prompt: promptText,
        imageBytes: imageBytes,
      );
      if (!mounted) return;

      setState(() {
        _toolMode = ((jsonMap['toolMode'] as num?)?.toInt() ?? 1).clamp(0, 5);
        _subOption = ((jsonMap['subOption'] as num?)?.toInt() ?? 0).clamp(0, 2);
        _p1Ctrl.text = (jsonMap['p1'] ?? '').toString();
        _p2Ctrl.text = (jsonMap['p2'] ?? '').toString();
        _p3Ctrl.text = (jsonMap['p3'] ?? '').toString();
        _p4Ctrl.text = (jsonMap['p4'] ?? '').toString();
        final String u = (jsonMap['unit'] ?? 'm').toString().trim();
        _unitCtrl.text = u.isEmpty ? 'm' : u;
        _inputMode = 1;
      });
      _solveManual();
    } on MathAiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'AI extraction failed. Please pick a Tool Card or 1-tap preset in the Builder.',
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
    final res = BearingsDistancesLogic.solve(
      toolMode: _toolMode,
      subOption: _subOption,
      p1Raw: _p1Ctrl.text,
      p2Raw: _p2Ctrl.text,
      p3Raw: _p3Ctrl.text,
      p4Raw: _p4Ctrl.text,
      unitRaw: _unitCtrl.text.trim().isEmpty ? 'm' : _unitCtrl.text.trim(),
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

  String _pv(TextEditingController c, String fb) {
    final t = c.text.trim();
    return t.isEmpty ? fb : t.replaceAll('°', '^\\circ');
  }

  String _buildLivePreviewLaTeX() {
    switch (_toolMode) {
      case 0:
        return '\\text{Bearing: } ${_pv(_p1Ctrl, "S36^\\circ W")} \\longleftrightarrow \\text{3-Figure \\& Back-Bearing}';
      case 1:
        return '|YX| = ${_pv(_p1Ctrl, "200")}, \\; Y\\to T: ${_pv(_p2Ctrl, "S78^\\circ E")}, \\; X\\to T: ${_pv(_p3Ctrl, "S36^\\circ W")} \\longrightarrow |YT|';
      case 2:
        return 'P\\to A: ${_pv(_p1Ctrl, "159^\\circ")}, \\; P\\to B: ${_pv(_p2Ctrl, "215^\\circ")}, \\; \\text{Dist}: ${_pv(_p3Ctrl, "9")} \\longrightarrow \\triangle PAB';
      case 3:
        return '\\text{Leg 1: } ${_pv(_p1Ctrl, "045^\\circ")} \\; (${_pv(_p2Ctrl, "200")}) \\longrightarrow \\text{Leg 2: } ${_pv(_p3Ctrl, "120^\\circ")}';
      case 4:
        if (_subOption == 2) {
          return '\\alpha = ${_pv(_p1Ctrl, "25")}^\\circ, \\; \\beta = ${_pv(_p2Ctrl, "37")}^\\circ, \\; |AB| = ${_pv(_p3Ctrl, "57")} \\longrightarrow |AT|, \\; |BT|';
        }
        return '\\angle_1 = ${_pv(_p1Ctrl, "58")}^\\circ, \\; \\angle_2 = ${_pv(_p2Ctrl, "67")}^\\circ, \\; \\text{Side} = ${_pv(_p3Ctrl, "21")} \\longrightarrow \\text{Sine Rule}';
      default:
        return '\\text{Chapter 5 Summary: Ratios (0}^\\circ\\text{–360}^\\circ\\text{), Sine Rule \\& Bearings (p. 55)}';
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
    const presets = BearingsDistancesLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          "Quick-Load SS2 Examples 6–7, Exercise 5c Q1–Q10 & Chapter Summary (1-Tap):",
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
                    Icons.navigation_outlined,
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
      (id: 0, title: 'Bearing Conv.', sub: 'Compass ↔ 3-Fig\n& Back-Bearing'),
      (id: 1, title: 'E–W Baseline', sub: 'Ex. 6, Q1 & Q4\n(2 Sightings)'),
      (id: 2, title: '2 Ships / Port', sub: 'Ex. 7 & Q5\n(From Port P)'),
      (id: 3, title: '2-Leg Journey', sub: 'Q2, Q3 & Q6\n(Walk / Flight)'),
      (id: 4, title: 'Wires & Elev.', sub: 'Q7–Q10: Strings,\nPoles & Height'),
      (id: 5, title: 'Ch. 5 Summary', sub: 'Master Review\n(Page 55)'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Pick the Bearings & Applications Tool:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((m) {
              final bool sel = _toolMode == m.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _toolMode = m.id;
                      _subOption = 0;
                      _clearFields();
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
                          m.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.2,
                            fontWeight: FontWeight.bold,
                            color: sel ? Colors.amberAccent : Colors.deepPurple,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          m.sub,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.5,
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
    Widget slot(
        TextEditingController ctrl,
        String label,
        String hint, {
          TextInputType kb = TextInputType.text,
        }) =>
        MathSlotBox(
          controller: ctrl,
          label: label,
          hint: hint,
          keyboardType: kb,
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
            label: 'Live Bearings & Applications Preview:',
            latex: _buildLivePreviewLaTeX(),
            helperNote:
            'Enter bearings in 3-figure format (078, 159, 256) OR compass format (S36°W, N45°E, West, South)!',
          ),
          const SizedBox(height: 12),

          if (_toolMode == 0) ...[
            slot(
              _p1Ctrl,
              'Bearing (Compass or 3-Figure)',
              'e.g. S36°W, S78°E, N45°E, 216, 078',
            ),
          ] else if (_toolMode == 1) ...[
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: slot(_p1Ctrl, 'Baseline |YX| (X due East of Y)', 'e.g. 200 or 34'),
                ),
                const SizedBox(width: 8),
                Expanded(child: slot(_unitCtrl, 'Unit', 'm or km')),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: slot(_p2Ctrl, 'Bearing from West Pt (Y)', 'e.g. S78°E or 319'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(_p3Ctrl, 'Bearing from East Pt (X)', 'e.g. S36°W or 288'),
                ),
              ],
            ),
          ] else if (_toolMode == 2) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Given |PA| & A→B (Ex. 7)'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Given |AB| & B→A (Q5)'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'Bearing P → A', 'e.g. 159 or 225')),
                const SizedBox(width: 8),
                Expanded(child: slot(_p2Ctrl, 'Bearing P → B', 'e.g. 215 or 116')),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p3Ctrl,
                    _subOption == 0 ? 'Distance |PA|' : 'Distance |AB|',
                    _subOption == 0 ? 'e.g. 9' : 'e.g. 3.9',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p4Ctrl,
                    _subOption == 0 ? 'Bearing A → B' : 'Bearing B → A',
                    _subOption == 0 ? 'e.g. 256' : 'e.g. 258',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            slot(_unitCtrl, 'Unit (defaults to km)', 'e.g. km or m'),
          ] else if (_toolMode == 3) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Final Bearing from Start (Q2, Q6)'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Final Distance |AC| (Q3)'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: slot(_p1Ctrl, 'Leg 1 Bearing', 'e.g. N45°E, 270, 078')),
                const SizedBox(width: 8),
                Expanded(child: slot(_p2Ctrl, 'Leg 1 Distance', 'e.g. 200, 4, 285')),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: slot(_p3Ctrl, 'Leg 2 Bearing', 'e.g. S60°E, 197, 180')),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p4Ctrl,
                    _subOption == 0 ? 'Bearing Start → End' : 'Distance |AC|',
                    _subOption == 0 ? 'e.g. 090 or 225' : 'e.g. 307',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            slot(_unitCtrl, 'Unit', 'e.g. km or m'),
          ] else if (_toolMode == 4) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Stay Wires / Base (Q9)'),
                  selected: _subOption == 0,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 0;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Strings / Detour (Q7–Q8)'),
                  selected: _subOption == 1,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 1;
                    _clearFields();
                  }),
                ),
                ChoiceChip(
                  label: const Text('Elevation Same Side (Q10)'),
                  selected: _subOption == 2,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (_) => setState(() {
                    _subOption = 2;
                    _clearFields();
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: slot(
                    _p1Ctrl,
                    _subOption == 2
                        ? 'Far Angle α (°)'
                        : (_subOption == 1 ? 'Angle Opp. Known Side (°)' : 'Left Ground Angle (°)'),
                    _subOption == 2 ? 'e.g. 25' : (_subOption == 1 ? 'e.g. 38' : 'e.g. 58'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: slot(
                    _p2Ctrl,
                    _subOption == 2
                        ? 'Near Angle β (°)'
                        : (_subOption == 1 ? 'Second Angle (°)' : 'Right Ground Angle (°)'),
                    _subOption == 2 ? 'e.g. 37' : (_subOption == 1 ? 'e.g. 74' : 'e.g. 67'),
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
                    _p3Ctrl,
                    _subOption == 1 ? 'Known Slanted Side' : 'Base Distance |AB|',
                    _subOption == 2 ? 'e.g. 57' : (_subOption == 1 ? 'e.g. 2.6' : 'e.g. 21'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: slot(_unitCtrl, 'Unit', 'm or km')),
              ],
            ),
          ] else ...[
            const Text(
              'Tap the button below to view the complete SS2 Chapter 5 Master Summary Reference (Acute Ratios, 4-Quadrant ACTS Table, Sine Rule & Bearings — p. 55).',
              style: TextStyle(
                fontSize: 13,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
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
                  "🧭 Bearings & Apps Builder",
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
                    "Powered by Gemini 3.8 Flash! Snap a photo or type any SS2/WAEC bearings, flights, ships, stay-wire, or angle-of-elevation word problem.",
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
              labelText: "Bearings & Distances Question",
              labelStyle: const TextStyle(color: Colors.deepPurple),
              hintText:
              "e.g. Two ships A and B leave a port P on bearings 159° and 215°. A is 9 km from P and the bearing of B from A is 256°. Find |PB|.",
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
                "Extract & Solve Bearing Problem Step-by-Step",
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
            icon: const Icon(Icons.navigation_outlined, color: Colors.white),
            label: Text(
              _toolMode == 5
                  ? "Show Complete Chapter 5 Summary"
                  : "Solve Bearings & Distances Step-by-Step",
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

  Widget _buildGivenSummaryCard(BearingsDistancesResult res) {
    if (res.givenSummaryItems.isEmpty) return const SizedBox.shrink();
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
              Icon(Icons.fact_check_rounded,
                  color: Colors.indigo.shade800, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Given Navigation / Geometry Setup:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Colors.indigo.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in res.givenSummaryItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo.shade800,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: 13.2,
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

  Widget _buildPlaybackControlBar(BearingsDistancesResult res) {
    final int total = res.canvasData.totalSteps;
    final int activeStep = _showAllSteps ? total : _playbackStep;
    final BearingsDistancesStep activeInfo =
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
                        ? '**Interactive True North-Line Navigation & Elevation Map Shown!** Tap **Step 1** or any step card below to spotlight each deduction.'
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
      BearingsCanvasData cd,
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
                  painter: _BearingsBoardPainter(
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

    final BearingsCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);
    const double canvasHeight = 520.0;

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
          const SizedBox(height: 20),
        ],
        if (_result!.givenSummaryItems.isNotEmpty) ...[
          _buildGivenSummaryCard(_result!),
          const SizedBox(height: 20),
        ],
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive True North-Line Navigation & Elevation Board:",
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
          "2. Verified Bearings, Distances & Heights:",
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
        ..._result!.steps.map((BearingsDistancesStep st) {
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
                            : '🧭 ${st.ruleUsed}',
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
          'Bearings & Distances',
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

/// Interactive True North-Line Navigation Map, Compass Rose & Building Elevation
/// / Stay-Wires CustomPainter!
class _BearingsBoardPainter extends CustomPainter {
  final BearingsCanvasData data;
  final int highlightStep;

  const _BearingsBoardPainter({
    required this.data,
    required this.highlightStep,
  });

  void _drawText(
      Canvas canvas,
      String text,
      Offset center, {
        double fontSize = 10.8,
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

  void _drawNorthArrow(Canvas canvas, Offset origin, Color color) {
    const double len = 34.0;
    final Offset tip = Offset(origin.dx, origin.dy - len);
    canvas.drawLine(
      origin,
      tip,
      Paint()
        ..color = color
        ..strokeWidth = 1.8,
    );
    final Path head = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - 4, tip.dy + 7)
      ..lineTo(tip.dx + 4, tip.dy + 7)
      ..close();
    canvas.drawPath(head, Paint()..color = color);
    _drawText(canvas, 'N', tip + const Offset(0, -8),
        fontSize: 10.0, color: color);
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    final total = (p2 - p1).distance;
    if (total <= 0) return;
    final unit = (p2 - p1) / total;
    const double dash = 5.0;
    const double gap = 4.0;
    double dist = 0.0;
    while (dist < total) {
      final end = math.min(dist + dash, total);
      canvas.drawLine(p1 + unit * dist, p1 + unit * end, paint);
      dist += dash + gap;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 220 || size.height < 140) return;

    // Subtle Blueprint Grid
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
    final bool s3Hot = highlightStep != -1 &&
        data.stage3HighlightSteps.contains(highlightStep);

    final double cx = size.width / 2;

    switch (data.visualKind) {
      case BearingsVisualKind.compassRoseBoard:
        final Offset origin = Offset(size.width * 0.34, size.height * 0.54);
        final double pxR =
        math.min(size.width * 0.23, size.height * 0.38).clamp(58.0, 92.0);

        canvas.drawCircle(
          origin,
          pxR,
          Paint()
            ..color = Colors.deepPurple.shade400
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );

        // N-S and E-W axes
        final Paint axisP = Paint()
          ..color = Colors.blueGrey.shade600
          ..strokeWidth = 1.5;
        canvas.drawLine(Offset(origin.dx, origin.dy - pxR - 12),
            Offset(origin.dx, origin.dy + pxR + 12), axisP);
        canvas.drawLine(Offset(origin.dx - pxR - 12, origin.dy),
            Offset(origin.dx + pxR + 12, origin.dy), axisP);

        _drawText(canvas, 'N (000°)', Offset(origin.dx, origin.dy - pxR - 20),
            fontSize: 9.6, color: Colors.deepPurple.shade900);
        _drawText(canvas, 'E (090°)', Offset(origin.dx + pxR + 28, origin.dy),
            fontSize: 9.4, color: Colors.blueGrey.shade800);
        _drawText(canvas, 'S (180°)', Offset(origin.dx, origin.dy + pxR + 18),
            fontSize: 9.4, color: Colors.blueGrey.shade800);
        _drawText(canvas, 'W (270°)', Offset(origin.dx - pxR - 28, origin.dy),
            fontSize: 9.4, color: Colors.blueGrey.shade800);

        // Forward bearing ray (clockwise from North!)
        final double fRad = data.bearingDeg * math.pi / 180.0;
        final Offset fTip = Offset(
          origin.dx + pxR * math.sin(fRad),
          origin.dy - pxR * math.cos(fRad),
        );
        canvas.drawLine(
          origin,
          fTip,
          Paint()
            ..color = s1Hot ? Colors.deepOrange : Colors.deepPurple.shade900
            ..strokeWidth = 2.8,
        );
        canvas.drawCircle(fTip, 4.5, Paint()..color = Colors.deepPurple.shade900);

        // Clockwise bearing arc from North (-pi/2)
        if (data.bearingDeg > 0) {
          canvas.drawArc(
            Rect.fromCircle(center: origin, radius: 24.0),
            -math.pi / 2,
            fRad,
            false,
            Paint()
              ..color = Colors.orange.shade800
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.2,
          );
        }

        // Dashed reverse / back-bearing ray
        final double bRad = data.backBearingDeg * math.pi / 180.0;
        final Offset bTip = Offset(
          origin.dx + pxR * 0.85 * math.sin(bRad),
          origin.dy - pxR * 0.85 * math.cos(bRad),
        );
        _drawDashedLine(
          canvas,
          origin,
          bTip,
          Paint()
            ..color = s2Hot ? Colors.deepOrange : Colors.teal.shade700
            ..strokeWidth = 2.0,
        );

        // Right-side summary cards
        final double rightX = size.width * 0.74;
        final double cardW = math.min(size.width * 0.42, 236.0);
        for (final item in [
          (y: size.height * 0.28, txt: '3-Figure:  ${data.threeFigureText}', bg: Colors.deepPurple.shade50, br: Colors.deepPurple.shade600, hot: s1Hot),
          (y: size.height * 0.54, txt: 'Compass:  ${data.compassText}', bg: Colors.amber.shade50, br: Colors.orange.shade800, hot: s1Hot),
          (y: size.height * 0.80, txt: 'Back-Bearing:  ${data.backBearingText}', bg: Colors.green.shade50, br: Colors.green.shade800, hot: s2Hot),
        ]) {
          final Rect r = Rect.fromCenter(
              center: Offset(rightX, item.y), width: cardW, height: 42);
          canvas.drawRRect(
            RRect.fromRectAndRadius(r, const Radius.circular(8)),
            Paint()..color = item.hot ? Colors.amber.shade100 : item.bg,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(r, const Radius.circular(8)),
            Paint()
              ..color = item.hot ? Colors.deepOrange : item.br
              ..style = PaintingStyle.stroke
              ..strokeWidth = item.hot ? 2.4 : 1.7,
          );
          _drawText(canvas, item.txt, r.center,
              fontSize: 10.6, color: Colors.black87);
        }
        break;

      case BearingsVisualKind.elevationAndWiresBoard:
        _drawText(
          canvas,
          data.appSubKind == 'elevationSameSide'
              ? 'Angles of Elevation on Same Side of Building (Ex. 5c Q10)'
              : (data.appSubKind == 'poleWires'
              ? 'Electricity Pole Support Wires (Fig. 5.17)'
              : 'Hanging Strings / Detour Sine Rule Triangle (Fig. 5.16)'),
          Offset(cx, 15),
          fontSize: 11.2,
          color: Colors.deepPurple.shade900,
        );

        final double groundY = size.height * 0.78;
        if (data.appSubKind == 'elevationSameSide') {
          final Offset pA = Offset(size.width * 0.16, groundY);
          final Offset pB = Offset(size.width * 0.50, groundY);
          final Offset pFoot = Offset(size.width * 0.78, groundY);
          final Offset pTop = Offset(pFoot.dx, size.height * 0.24);

          // Ground line + building vertical wall
          canvas.drawLine(
            Offset(pA.dx - 18, groundY),
            Offset(pFoot.dx + 18, groundY),
            Paint()
              ..color = Colors.brown.shade600
              ..strokeWidth = 2.4,
          );
          canvas.drawLine(
            pFoot,
            pTop,
            Paint()
              ..color = Colors.blueGrey.shade800
              ..strokeWidth = 4.0,
          );
          canvas.drawRect(
            Rect.fromLTWH(pFoot.dx - 11, groundY - 11, 11, 11),
            Paint()
              ..color = Colors.orange.shade800
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );

          // Sightlines AT and BT
          canvas.drawLine(
            pA,
            pTop,
            Paint()
              ..color = s2Hot ? Colors.deepOrange : Colors.deepPurple.shade700
              ..strokeWidth = 2.4,
          );
          canvas.drawLine(
            pB,
            pTop,
            Paint()
              ..color = s2Hot ? Colors.deepOrange : Colors.teal.shade700
              ..strokeWidth = 2.4,
          );

          _drawText(canvas, 'A', pA + const Offset(-10, 12));
          _drawText(canvas, 'B', pB + const Offset(0, 12));
          _drawText(canvas, 'T', pTop + const Offset(0, -12));
          _drawText(canvas, '${BearingsDistancesLogic.fmt(data.appAngle1Deg)}°',
              pA + const Offset(34, -10),
              fontSize: 9.8, color: Colors.deepPurple.shade900, pillBg: true);
          _drawText(canvas, '${BearingsDistancesLogic.fmt(data.appAngle2Deg)}°',
              pB + const Offset(28, -12),
              fontSize: 9.8, color: Colors.teal.shade900, pillBg: true);
          _drawText(canvas, data.appTopAngleLabel, pTop + const Offset(-32, 24),
              fontSize: 9.6, color: Colors.orange.shade900, pillBg: true);
          _drawText(canvas, data.appBaseLabel, Offset((pA.dx + pB.dx) / 2, groundY + 18),
              fontSize: 10.2, color: Colors.brown.shade900, pillBg: true);
          _drawText(canvas, data.appLeg1Label,
              Offset((pA.dx + pTop.dx) / 2 - 22, (pA.dy + pTop.dy) / 2 - 14),
              fontSize: 10.0, color: Colors.deepPurple.shade900, pillBg: true);
          _drawText(canvas, data.appLeg2Label,
              Offset((pB.dx + pTop.dx) / 2 + 24, (pB.dy + pTop.dy) / 2 + 6),
              fontSize: 10.0, color: Colors.teal.shade900, pillBg: true);
          _drawText(canvas, data.appHeightLabel,
              Offset(pFoot.dx + 44, (pFoot.dy + pTop.dy) / 2),
              fontSize: 10.0, color: Colors.green.shade900, pillBg: true);
        } else {
          // Stay wires (pole in middle) OR Hanging mass (beam on top)
          final bool inverted = data.appSubKind == 'hangingMass';
          final Offset pL = Offset(size.width * 0.22, inverted ? size.height * 0.28 : groundY);
          final Offset pR = Offset(size.width * 0.78, inverted ? size.height * 0.28 : groundY);
          final Offset pApex = Offset(cx + 22, inverted ? size.height * 0.78 : size.height * 0.24);

          final Path tri = Path()
            ..moveTo(pL.dx, pL.dy)
            ..lineTo(pR.dx, pR.dy)
            ..lineTo(pApex.dx, pApex.dy)
            ..close();
          canvas.drawPath(tri, Paint()..color = Colors.deepPurple.shade50);
          canvas.drawPath(
            tri,
            Paint()
              ..color = s2Hot ? Colors.deepOrange : Colors.deepPurple.shade700
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.4,
          );

          if (!inverted) {
            // Vertical pole from apex down to ground
            canvas.drawLine(
              pApex,
              Offset(pApex.dx, groundY),
              Paint()
                ..color = Colors.brown.shade700
                ..strokeWidth = 4.0,
            );
          }

          _drawText(canvas, '${BearingsDistancesLogic.fmt(data.appAngle1Deg)}°',
              pL + Offset(26, inverted ? 16 : -14),
              fontSize: 9.8, color: Colors.deepPurple.shade900, pillBg: true);
          _drawText(canvas, '${BearingsDistancesLogic.fmt(data.appAngle2Deg)}°',
              pR + Offset(-26, inverted ? 16 : -14),
              fontSize: 9.8, color: Colors.teal.shade900, pillBg: true);
          _drawText(canvas, data.appTopAngleLabel,
              pApex + Offset(0, inverted ? -22 : 22),
              fontSize: 9.8, color: Colors.orange.shade900, pillBg: true);
          _drawText(canvas, data.appBaseLabel,
              Offset(cx, pL.dy + (inverted ? -16 : 18)),
              fontSize: 10.4, color: Colors.brown.shade900, pillBg: true);
          _drawText(canvas, data.appLeg1Label,
              Offset((pL.dx + pApex.dx) / 2 - 24, (pL.dy + pApex.dy) / 2),
              fontSize: 10.2, color: Colors.deepPurple.shade900, pillBg: true);
          _drawText(canvas, data.appLeg2Label,
              Offset((pR.dx + pApex.dx) / 2 + 28, (pR.dy + pApex.dy) / 2),
              fontSize: 10.2, color: Colors.teal.shade900, pillBg: true);
        }
        break;

      case BearingsVisualKind.navigationTriangleBoard:
        _drawText(
          canvas,
          data.mapSubtitle.isEmpty
              ? 'True-to-Scale Navigation Map (Parallel North Lines)'
              : data.mapSubtitle,
          Offset(cx, 14),
          fontSize: 10.8,
          color: Colors.deepPurple.shade900,
        );

        // Map math coordinates (East = +x, North = +y) to screen coordinates (East = +x, North = -y)
        final List<Offset> pts = [
          data.pt1,
          data.pt2,
          data.pt3,
          if (data.showPerpendicularFoot && data.perpFootPt != null)
            data.perpFootPt!,
        ];
        double minX = pts.first.dx, maxX = pts.first.dx;
        double minY = pts.first.dy, maxY = pts.first.dy;
        for (final p in pts) {
          minX = math.min(minX, p.dx);
          maxX = math.max(maxX, p.dx);
          minY = math.min(minY, p.dy);
          maxY = math.max(maxY, p.dy);
        }

        final double rawW = math.max(maxX - minX, 0.01);
        final double rawH = math.max(maxY - minY, 0.01);
        final double availW = size.width * 0.62;
        final double availH = size.height * 0.54;
        final double scale = math.min(availW / rawW, availH / rawH);

        final double drawnW = rawW * scale;
        final double drawnH = rawH * scale;
        final double baseX = cx - drawnW / 2;
        final double baseY = size.height * 0.58 + drawnH / 2;

        Offset mapPt(Offset p) => Offset(
          baseX + (p.dx - minX) * scale,
          baseY - (p.dy - minY) * scale,
        );

        final Offset s1 = mapPt(data.pt1);
        final Offset s2 = mapPt(data.pt2);
        final Offset s3 = mapPt(data.pt3);
        final Offset centroid = Offset(
          (s1.dx + s2.dx + s3.dx) / 3.0,
          (s1.dy + s2.dy + s3.dy) / 3.0,
        );

        final Path tri = Path()
          ..moveTo(s1.dx, s1.dy)
          ..lineTo(s2.dx, s2.dy)
          ..lineTo(s3.dx, s3.dy)
          ..close();
        canvas.drawPath(
            tri, Paint()..color = Colors.deepPurple.shade50.withValues(alpha: 0.55));
        canvas.drawPath(
          tri,
          Paint()
            ..color = s3Hot ? Colors.deepOrange : Colors.deepPurple.shade700
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );

        // Optional perpendicular altitude line (WAEC Q6b)
        if (data.showPerpendicularFoot && data.perpFootPt != null) {
          final Offset sFoot = mapPt(data.perpFootPt!);
          _drawDashedLine(
            canvas,
            s2,
            sFoot,
            Paint()
              ..color = Colors.green.shade800
              ..strokeWidth = 2.0,
          );
          _drawText(
            canvas,
            data.perpLabel,
            Offset((s2.dx + sFoot.dx) / 2 + 34, (s2.dy + sFoot.dy) / 2),
            fontSize: 9.6,
            color: Colors.green.shade900,
            pillBg: true,
            pillColor: Colors.green.shade50,
          );
        }

        // Parallel True North Arrows!
        final Color northCol =
        s1Hot ? Colors.deepOrange : Colors.blueGrey.shade700;
        if (data.showNorthAtV1) _drawNorthArrow(canvas, s1, northCol);
        if (data.showNorthAtV2) _drawNorthArrow(canvas, s2, northCol);
        if (data.showNorthAtV3) _drawNorthArrow(canvas, s3, northCol);

        // Vertex Dots
        for (final p in [s1, s2, s3]) {
          canvas.drawCircle(p, 4.2, Paint()..color = Colors.deepPurple.shade900);
        }

        Offset pushOut(Offset pt, double dist) {
          final Offset v = pt - centroid;
          return pt + (v / math.max(v.distance, 1.0)) * dist;
        }

        Offset pushIn(Offset pt, double dist) {
          final Offset v = centroid - pt;
          return pt + (v / math.max(v.distance, 1.0)) * dist;
        }

        Offset sideMidOut(Offset a, Offset b, double dist) {
          final Offset mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
          final Offset out = mid - centroid;
          return mid + (out / math.max(out.distance, 1.0)) * dist;
        }

        _drawText(canvas, data.v1Label, pushOut(s1, 14),
            fontSize: 11.8, color: Colors.deepPurple.shade900);
        _drawText(canvas, data.v2Label, pushOut(s2, 14),
            fontSize: 11.8, color: Colors.teal.shade900);
        _drawText(canvas, data.v3Label, pushOut(s3, 14),
            fontSize: 11.8, color: Colors.indigo.shade900);

        _drawText(canvas, data.angle1Label, pushIn(s1, 22),
            fontSize: 9.4, color: s2Hot ? Colors.deepOrange : Colors.deepPurple.shade900, pillBg: true);
        _drawText(canvas, data.angle2Label, pushIn(s2, 22),
            fontSize: 9.4, color: s2Hot ? Colors.deepOrange : Colors.teal.shade900, pillBg: true);
        _drawText(canvas, data.angle3Label, pushIn(s3, 22),
            fontSize: 9.4, color: s2Hot ? Colors.deepOrange : Colors.indigo.shade900, pillBg: true);

        _drawText(canvas, data.side12Label, sideMidOut(s1, s2, 18),
            fontSize: 9.8, color: Colors.deepPurple.shade900, pillBg: true);
        _drawText(canvas, data.side23Label, sideMidOut(s2, s3, 20),
            fontSize: 9.8, color: Colors.teal.shade900, pillBg: true);
        _drawText(canvas, data.side13Label, sideMidOut(s1, s3, 20),
            fontSize: 9.8, color: Colors.green.shade900, pillBg: true);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _BearingsBoardPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.highlightStep != highlightStep;
}