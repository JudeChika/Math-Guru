import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'menstrual_arithmetic_logic.dart';
import 'menstrual_arithmetic_models.dart';

class MenstrualArithmeticScreen extends StatefulWidget {
  const MenstrualArithmeticScreen({super.key});

  @override
  State<MenstrualArithmeticScreen> createState() =>
      _MenstrualArithmeticScreenState();
}

class _MenstrualArithmeticScreenState extends State<MenstrualArithmeticScreen> {
  int _startMonth = 7; // July
  bool _inclusiveCounting = true;

  final TextEditingController _dayCtrl = TextEditingController();
  final TextEditingController _flowCtrl = TextEditingController();
  final TextEditingController _cycleCtrl = TextEditingController();
  final TextEditingController _countCtrl = TextEditingController();

  MenstrualResult? _result;
  final TransformationController _canvasTransformController =
  TransformationController();

  @override
  void dispose() {
    _dayCtrl.dispose();
    _flowCtrl.dispose();
    _cycleCtrl.dispose();
    _countCtrl.dispose();
    _canvasTransformController.dispose();
    super.dispose();
  }

  void _applyPreset(MenstrualPreset p) {
    setState(() {
      _startMonth = p.startMonth;
      _dayCtrl.text = '${p.startDay}';
      _flowCtrl.text = '${p.flowDays}';
      _cycleCtrl.text = '${p.cycleLength}';
      _countCtrl.text = '${p.numCycles}';
      _inclusiveCounting = p.inclusiveDay1Counting;
    });
    _solve();
  }

  void _solve() {
    FocusScope.of(context).unfocus();
    final int day = int.tryParse(_dayCtrl.text.trim()) ?? 0;
    final int flow = int.tryParse(
        _flowCtrl.text.trim().isEmpty ? '5' : _flowCtrl.text.trim()) ??
        5;
    final int cycle = int.tryParse(
        _cycleCtrl.text.trim().isEmpty ? '28' : _cycleCtrl.text.trim()) ??
        28;
    final int count = int.tryParse(
        _countCtrl.text.trim().isEmpty ? '6' : _countCtrl.text.trim()) ??
        6;

    setState(() {
      _result = MenstrualArithmeticLogic.solve(
        startMonth: _startMonth,
        startDay: day,
        flowDays: flow,
        cycleLength: cycle,
        numCycles: count,
        inclusiveDay1Counting: _inclusiveCounting,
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
      keyboardType: TextInputType.number,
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
    const presets = MenstrualArithmeticLogic.examPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Optional Quick-Load Cycle & Ovulation Examples:"),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: presets.map((p) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ActionChip(
                  avatar: const Icon(Icons.calendar_month_rounded,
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

  Widget _buildForm() {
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
          _buildSectionTitle("Enter Cycle Start Date & Parameters:"),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<int>(
                  value: _startMonth,
                  decoration: InputDecoration(
                    labelText: 'Start Month',
                    filled: true,
                    fillColor: Colors.white,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: List.generate(
                    12,
                        (i) => DropdownMenuItem(
                      value: i + 1,
                      child: Text(MenstrualArithmeticLogic.monthNames[i]),
                    ),
                  ),
                  onChanged: (v) {
                    if (v != null) setState(() => _startMonth = v);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTextField(
                  _dayCtrl,
                  "Start Day",
                  hint: "e.g. 5",
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  _flowCtrl,
                  "Flow Days",
                  hint: "Default: 5",
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTextField(
                  _cycleCtrl,
                  "Cycle Length",
                  hint: "Default: 28",
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTextField(
                  _countCtrl,
                  "Cycles to Show",
                  hint: "Default: 6",
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            dense: true,
            activeColor: Colors.deepPurple,
            title: const Text(
              "Inclusive Day-1 Counting (Standard 28-Day Chart)",
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              "Counts Start Date as Day 1 so the 28th day marks the next cycle start (+27 days)",
              style: TextStyle(fontSize: 11.5),
            ),
            value: _inclusiveCounting,
            onChanged: (v) => setState(() => _inclusiveCounting = v),
          ),
        ],
      ),
    );
  }

  /// Builds a visual Multi-Month Calendar Grid where Period Start Dates are CIRCLED (Pink)
  /// and Ovulation Days are BOXED (Indigo Rectangle), just like the curriculum chart!
  Widget _buildVisualCycleCalendar(List<MenstrualCycleEntry> cycles) {
    if (cycles.isEmpty) return const SizedBox.shrink();

    // Collect distinct (year, month) pairs spanning the projected cycles
    final List<({int year, int month})> months = [];
    DateTime cur = DateTime(cycles.first.periodStart.year, cycles.first.periodStart.month, 1);
    final DateTime last = DateTime(cycles.last.ovulationDay.year, cycles.last.ovulationDay.month, 1);
    while (!cur.isAfter(last) && months.length < 7) {
      months.add((year: cur.year, month: cur.month));
      cur = DateTime(cur.year, cur.month + 1, 1);
    }

    bool isPeriodStart(int y, int m, int d) => cycles.any((c) =>
    c.periodStart.year == y &&
        c.periodStart.month == m &&
        c.periodStart.day == d);

    bool isOvulation(int y, int m, int d) => cycles.any((c) =>
    c.ovulationDay.year == y &&
        c.ovulationDay.month == m &&
        c.ovulationDay.day == d);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final ym in months) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 44,
                  child: Text(
                    MenstrualArithmeticLogic.monthShort[ym.month - 1],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
                Expanded(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: List.generate(
                      MenstrualArithmeticLogic.daysInMonth(ym.year, ym.month),
                          (idx) {
                        final int day = idx + 1;
                        final bool pStart = isPeriodStart(ym.year, ym.month, day);
                        final bool ovul = isOvulation(ym.year, ym.month, day);

                        return Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: pStart
                                ? Colors.pink.shade100
                                : (ovul ? Colors.indigo.shade100 : Colors.white),
                            shape: pStart ? BoxShape.circle : BoxShape.rectangle,
                            borderRadius: pStart ? null : BorderRadius.circular(4),
                            border: Border.all(
                              color: pStart
                                  ? Colors.pink.shade700
                                  : (ovul
                                  ? Colors.indigo.shade700
                                  : Colors.grey.shade300),
                              width: (pStart || ovul) ? 1.8 : 0.8,
                            ),
                          ),
                          child: Text(
                            '$day',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: (pStart || ovul)
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: pStart
                                  ? Colors.pink.shade900
                                  : (ovul
                                  ? Colors.indigo.shade900
                                  : Colors.black87),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 6, color: Colors.deepPurple.shade100),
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

    final MenstrualCanvasData cd = _result!.canvasData;
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    final double canvasWidth = math.max(screenWidth, 680.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 28),
        const Text(
          "1. Interactive Multi-Month Cycle & Ovulation Chart:",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.deepPurple.shade200, width: 2),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildMathCard(
                      title: cd.card2Title,
                      latex: cd.card2LaTeX,
                      bgColor: Colors.amber.shade50,
                      borderColor: Colors.orange.shade800,
                      titleColor: Colors.orange.shade900,
                    ),
                  ),
                  const SizedBox(width: 8),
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
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.pink.shade100,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.pink.shade700, width: 1.6),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text("Period Start",
                      style:
                      TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 18),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.indigo.shade100,
                      borderRadius: BorderRadius.circular(3),
                      border:
                      Border.all(color: Colors.indigo.shade700, width: 1.6),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text("Ovulation Day (14th Day)",
                      style:
                      TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              _buildVisualCycleCalendar(cd.cycles),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          "2. Key Cycle Summary:",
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
                            fontSize: 15.0,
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
                                    fontSize: 15.0,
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
          'Menstrual Arithmetic',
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
            _buildForm(),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _solve,
              icon: const Icon(Icons.calendar_month_rounded, color: Colors.white),
              label: const Text(
                "Generate Cycle & Ovulation Chart",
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