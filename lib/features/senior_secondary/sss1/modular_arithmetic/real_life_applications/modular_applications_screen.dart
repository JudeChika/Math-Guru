import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'modular_applications_logic.dart';
import 'modular_applications_models.dart';

class ModularApplicationsScreen extends StatefulWidget {
  const ModularApplicationsScreen({super.key});

  @override
  State<ModularApplicationsScreen> createState() =>
      _ModularApplicationsScreenState();
}

class _ModularApplicationsScreenState extends State<ModularApplicationsScreen> {
  int _mode = 0;
  // 0: Rotational Duty, 1: Market Days & Meetings, 2: Circular Track, 3: Mod-m Disc, 4: Birth Year
  String _selectedDay = 'Tuesday';
  String _marketSub = 'forward'; // 'forward', 'backward', 'meetings'

  final TextEditingController _ctrl1 = TextEditingController();
  final TextEditingController _ctrl2 = TextEditingController();
  final TextEditingController _ctrl3 = TextEditingController();

  ModularAppResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _ctrl1.dispose();
    _ctrl2.dispose();
    _ctrl3.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _applyPreset(ModularAppPreset p) {
    setState(() {
      _mode = p.mode;
      if (p.mode == 0) {
        _ctrl1.text = p.input1;
        _selectedDay = p.input2;
        _ctrl3.text = p.input3;
      } else if (p.mode == 1) {
        _marketSub = p.subOption.isEmpty ? 'forward' : p.subOption;
        if (_marketSub == 'meetings') {
          _ctrl1.text = p.input1;
          _ctrl2.text = p.input2;
          _ctrl3.text = p.input3;
        } else {
          _selectedDay = p.input1;
          _ctrl2.text = p.input2;
        }
      } else {
        _ctrl1.text = p.input1;
        _ctrl2.text = p.input2;
        _ctrl3.text = p.input3;
      }
    });
    _solve();
  }

  void _solve() {
    FocusScope.of(context).unfocus();
    setState(() {
      if (_mode == 0) {
        _result = ModularApplicationsLogic.solve(
          mode: 0,
          input1: _ctrl1.text,
          input2: _selectedDay,
          input3: _ctrl3.text.trim().isEmpty ? '7' : _ctrl3.text,
        );
      } else if (_mode == 1) {
        _result = ModularApplicationsLogic.solve(
          mode: 1,
          input1: _marketSub == 'meetings' ? _ctrl1.text : _selectedDay,
          input2: _ctrl2.text,
          input3: _ctrl3.text,
          subOption: _marketSub,
        );
      } else {
        _result = ModularApplicationsLogic.solve(
          mode: _mode,
          input1: _ctrl1.text,
          input2: _ctrl2.text,
          input3: _ctrl3.text,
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
    const presets = ModularApplicationsLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Optional Quick-Load Real-Life & Exam Examples:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: presets.map((p) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ActionChip(
                  avatar: const Icon(Icons.public_rounded,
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
      {'idx': 0, 'label': 'Rotational Shifts', 'icon': Icons.loop_rounded},
      {'idx': 1, 'label': 'Market Days & Meetings', 'icon': Icons.event_repeat},
      {'idx': 2, 'label': 'Circular Track', 'icon': Icons.directions_run},
      {'idx': 3, 'label': 'Modular Disc (WAEC)', 'icon': Icons.donut_large},
      {'idx': 4, 'label': 'Age / Birth Year', 'icon': Icons.cake_outlined},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("1. Select Real-Life Application:"),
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
                _ctrl3.clear();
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
          if (_mode == 0) ...[
            _buildSectionTitle("2. Enter Rotational Shift Parameters:"),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    _ctrl1,
                    "Workers / Shift Interval",
                    hint: "e.g. 4 drivers",
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTextField(
                    _ctrl3,
                    "Workweek Days (Default 7)",
                    hint: "7 (or 5 for Mon–Fri)",
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _selectedDay,
              decoration: InputDecoration(
                labelText: 'Starting Day of the Week',
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              items: ModularApplicationsLogic.weekDays
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedDay = v);
              },
            ),
          ] else if (_mode == 1) ...[
            _buildSectionTitle("2. Choose Market / Meeting Type:"),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: const [
                {'k': 'forward', 'l': 'Next Market Day (+)'},
                {'k': 'backward', 'l': 'Last Market Day (−)'},
                {'k': 'meetings', 'l': 'Weekly Meeting Dates'},
              ].map((item) {
                final bool sel = _marketSub == item['k'];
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
                  onSelected: (_) => setState(() => _marketSub = item['k']!),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            if (_marketSub == 'meetings') ...[
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      _ctrl1,
                      "Known Date (YYYY-MM-DD)",
                      hint: "e.g. 2026-02-20",
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTextField(
                      _ctrl2,
                      "Known Meeting #",
                      hint: "e.g. 7",
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildTextField(
                _ctrl3,
                "Target Meeting Numbers (comma-separated)",
                hint: "e.g. 1, 10, 20",
              ),
            ] else ...[
              DropdownButtonFormField<String>(
                value: _selectedDay,
                decoration: InputDecoration(
                  labelText: _marketSub == 'backward'
                      ? 'Next Market Day'
                      : 'First / Current Market Day',
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: ModularApplicationsLogic.weekDays
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedDay = v);
                },
              ),
              const SizedBox(height: 10),
              _buildTextField(
                _ctrl2,
                "Market Interval (Days)",
                hint: "e.g. 6 or 5",
              ),
            ],
          ] else if (_mode == 2) ...[
            _buildSectionTitle("2. Enter Circular Track & Distance Run:"),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    _ctrl1,
                    "Track Length (m)",
                    hint: "e.g. 440",
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTextField(
                    _ctrl2,
                    "Distance Run (m)",
                    hint: "e.g. 900",
                  ),
                ),
              ],
            ),
          ] else if (_mode == 3) ...[
            _buildSectionTitle("2. Enter Modular Disc Expression (+ Clockwise, − Anticlockwise):"),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildTextField(
                    _ctrl1,
                    "Expression (e.g. 5 + 4 - 1)",
                    hint: "e.g. 2 + 5 or 1 - 5",
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTextField(
                    _ctrl2,
                    "Disc Mod m",
                    hint: "e.g. 6",
                  ),
                ),
              ],
            ),
          ] else ...[
            _buildSectionTitle("2. Enter Reference Year & Age:"),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    _ctrl1,
                    "Reference Year",
                    hint: "e.g. 2011",
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTextField(
                    _ctrl2,
                    "Age (Years)",
                    hint: "e.g. 20",
                  ),
                ),
              ],
            ),
          ],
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
      ModularAppCanvasData cd,
      double canvasWidth,
      double canvasHeight,
      ) {
    Widget centerVisual;
    if (cd.visualType == 0) {
      centerVisual = CustomPaint(
        painter: _StarShiftPainter(visitedDayIndices: cd.visitedDayIndices),
        size: Size.infinite,
      );
    } else if (cd.visualType == 1) {
      centerVisual = CustomPaint(
        painter: _CircularTrackPainter(
          trackLength: cd.trackLength,
          distanceRun: cd.distanceRun,
        ),
        size: Size.infinite,
      );
    } else if (cd.visualType == 2) {
      centerVisual = CustomPaint(
        painter: _ModDiscPainter(
          modulus: cd.discModulus,
          startVal: cd.discStart,
          endVal: cd.discEnd,
        ),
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
                fontSize: 14.5,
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
                color: Colors.deepPurple.shade50,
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

    final ModularAppCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 640.0);
    const double canvasHeight = 470.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "1. Interactive Real-Life Modular Visualizer:",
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
              minScale: 0.4,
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
                            fontSize: 15.5,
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
                                    fontSize: 15.5,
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
          'Real-Life Modular Applications',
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
            _buildPresetsBar(),
            const SizedBox(height: 16),
            _buildModeSelector(),
            const SizedBox(height: 16),
            _buildModeSpecificForm(),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _solve,
              icon: const Icon(Icons.calculate, color: Colors.white),
              label: const Text(
                "Solve & Visualize Step-by-Step",
                style: TextStyle(
                    fontSize: 17.5,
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
            _buildResultView(),
          ],
        ),
      ),
    );
  }
}

/// Star-Cycle Diagram Painter for Rotational Shift Schedules on the 7-Day Circle.
class _StarShiftPainter extends CustomPainter {
  final List<int> visitedDayIndices;

  const _StarShiftPainter({required this.visitedDayIndices});

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = math.min(size.width, size.height) * 0.36;

    canvas.drawCircle(center, radius, Paint()..color = Colors.yellow.shade100);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.green.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );

    Offset posForDay(int dayIdx, double r) {
      final double ang = (dayIdx * (360 / 7) - 90) * math.pi / 180;
      return Offset(center.dx + r * math.cos(ang), center.dy + r * math.sin(ang));
    }

    // Draw star chords connecting successive duty turns
    final Paint chordPaint = Paint()
      ..color = Colors.blue.shade700
      ..strokeWidth = 2.0;
    for (int i = 0; i < visitedDayIndices.length - 1; i++) {
      final Offset p1 = posForDay(visitedDayIndices[i], radius);
      final Offset p2 = posForDay(visitedDayIndices[i + 1], radius);
      canvas.drawLine(p1, p2, chordPaint);
    }

    // Draw day dots & labels
    for (int d = 0; d < 7; d++) {
      final Offset dotPos = posForDay(d, radius);
      final Offset lblPos = posForDay(d, radius + 24);
      final bool isStart =
          visitedDayIndices.isNotEmpty && d == visitedDayIndices.first;

      canvas.drawCircle(
        dotPos,
        isStart ? 6.5 : 4.5,
        Paint()..color = isStart ? Colors.red.shade700 : Colors.deepPurple,
      );

      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: ModularApplicationsLogic.weekDaysShort[d],
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: isStart ? Colors.red.shade800 : Colors.black87,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
          canvas, Offset(lblPos.dx - tp.width / 2, lblPos.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _StarShiftPainter oldDelegate) => true;
}

/// Circular Running Track Painter showing Start Line & Final Stop Position.
class _CircularTrackPainter extends CustomPainter {
  final double trackLength;
  final double distanceRun;

  const _CircularTrackPainter({
    required this.trackLength,
    required this.distanceRun,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = math.min(size.width, size.height) * 0.38;

    // Track ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.deepPurple.shade200
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14.0,
    );

    final double rem = distanceRun % trackLength;
    final double sweepRad = (rem / trackLength) * 2 * math.pi;

    // Remainder arc highlighted in green
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepRad,
      false,
      Paint()
        ..color = Colors.green.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8.0
        ..strokeCap = StrokeCap.round,
    );

    // Start marker (Top = 0 m)
    final Offset startPos = Offset(center.dx, center.dy - radius);
    canvas.drawCircle(startPos, 7, Paint()..color = Colors.red.shade700);

    // Stop marker
    final double endAngle = -math.pi / 2 + sweepRad;
    final Offset endPos = Offset(
      center.dx + radius * math.cos(endAngle),
      center.dy + radius * math.sin(endAngle),
    );
    canvas.drawCircle(endPos, 7.5, Paint()..color = Colors.green.shade900);

    void drawLabel(String text, Offset p, Color c) {
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(p.dx - tp.width / 2, p.dy - tp.height / 2));
    }

    drawLabel("START (0 m)", Offset(center.dx, center.dy - radius - 18),
        Colors.red.shade800);
    drawLabel("Track = ${trackLength.round()} m", center, Colors.deepPurple);
  }

  @override
  bool shouldRepaint(covariant _CircularTrackPainter oldDelegate) => true;
}

/// Clockwise (+) / Anticlockwise (−) Mod-m Disc Painter (WAEC Fig. 2.4).
class _ModDiscPainter extends CustomPainter {
  final int modulus;
  final int startVal;
  final int endVal;

  const _ModDiscPainter({
    required this.modulus,
    required this.startVal,
    required this.endVal,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = math.min(size.width, size.height) * 0.36;

    canvas.drawCircle(center, radius, Paint()..color = Colors.lightBlue.shade50);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.orange.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );

    for (int i = 0; i < modulus; i++) {
      final double ang = (i * (360 / modulus) - 90) * math.pi / 180;
      final Offset dot = Offset(
        center.dx + radius * math.cos(ang),
        center.dy + radius * math.sin(ang),
      );
      final Offset lbl = Offset(
        center.dx + (radius + 20) * math.cos(ang),
        center.dy + (radius + 20) * math.sin(ang),
      );
      final bool isStart = i == startVal;
      final bool isEnd = i == endVal;

      canvas.drawCircle(
        dot,
        isEnd ? 7.0 : (isStart ? 6.0 : 4.0),
        Paint()
          ..color = isEnd
              ? Colors.green.shade800
              : (isStart ? Colors.blue.shade700 : Colors.deepPurple),
      );

      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: '$i',
          style: TextStyle(
            fontSize: 13.0,
            fontWeight: FontWeight.bold,
            color: isEnd
                ? Colors.green.shade900
                : (isStart ? Colors.blue.shade900 : Colors.black87),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(lbl.dx - tp.width / 2, lbl.dy - tp.height / 2));
    }

    // Pointer to landing residue
    final double endAng = (endVal * (360 / modulus) - 90) * math.pi / 180;
    canvas.drawLine(
      center,
      Offset(
        center.dx + radius * 0.72 * math.cos(endAng),
        center.dy + radius * 0.72 * math.sin(endAng),
      ),
      Paint()
        ..color = Colors.green.shade800
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 4.5, Paint()..color = Colors.deepPurple);
  }

  @override
  bool shouldRepaint(covariant _ModDiscPainter oldDelegate) => true;
}