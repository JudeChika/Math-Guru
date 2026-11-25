import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

/// Utility that silently converts kid-friendly math symbols (√, ×, ÷, ², ³, π, ≤, ≥, −)
/// into clean backend-parseable strings and formats expressions for live `Math.tex` preview.
class MathInputSanitizer {
  /// Normalizes friendly symbols into standard ASCII math tokens for logic engines.
  static String sanitize(String raw) {
    String s = raw.trim();
    s = s
        .replaceAll('×', '*')
        .replaceAll('·', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('–', '-')
        .replaceAll('²', '^2')
        .replaceAll('³', '^3')
        .replaceAll('⁴', '^4')
        .replaceAll('⁰', '^0')
        .replaceAll('¹', '^1')
        .replaceAll('π', 'pi')
        .replaceAll('≤', '<=')
        .replaceAll('≥', '>=')
        .replaceAll('√', 'sqrt');
    return s;
  }

  /// Converts a single simple term (e.g. "n^2", "n²", "2pi", "W^2L^2", "h/3") into clean LaTeX.
  static String termToLaTeX(String raw, {String emptyPlaceholder = '\\square'}) {
    String s = raw.trim();
    if (s.isEmpty) return emptyPlaceholder;

    // Convert unicode superscripts and symbols to LaTeX
    s = s
        .replaceAll('²', '^2')
        .replaceAll('³', '^3')
        .replaceAll('⁴', '^4')
        .replaceAll('⁰', '^0')
        .replaceAll('¹', '^1')
        .replaceAll('−', '-')
        .replaceAll('×', '\\times ')
        .replaceAll('*', '')
        .replaceAll('π', '\\pi ')
        .replaceAll(RegExp(r'\bpi\b', caseSensitive: false), '\\pi ');

    // Wrap multi-char exponents like ^(1/2) or ^-3 in braces
    s = s.replaceAllMapped(
      RegExp(r'\^\(([^()]+)\)'),
          (m) => '^{${m.group(1)}}',
    );
    s = s.replaceAllMapped(
      RegExp(r'\^(-?\d+)'),
          (m) => '^{${m.group(1)}}',
    );

    // Simple fraction a/b -> \frac{a}{b}
    final RegExp simpleFrac = RegExp(r'^([a-zA-Z0-9\\^{} ]+)/([a-zA-Z0-9\\^{} ]+)$');
    final Match? fm = simpleFrac.firstMatch(s);
    if (fm != null) {
      return '\\frac{${fm.group(1)!.trim()}}{${fm.group(2)!.trim()}}';
    }

    // Simple sqrt(...) -> \sqrt{...}
    s = s.replaceAllMapped(
      RegExp(r'(?:sqrt|√)\(([^()]+)\)', caseSensitive: false),
          (m) => '\\sqrt{${m.group(1)}}',
    );

    return s;
  }

  /// Extracts unique single-letter variable candidates from a list of slot strings
  /// (ignoring 'pi' and 'sqrt') so kids can simply TAP the letter they want as the subject!
  static List<String> extractVariableLetters(List<String> slotValues) {
    final List<String> ordered = [];
    final Set<String> seen = {};
    for (final String raw in slotValues) {
      final String stripped = raw
          .replaceAll(RegExp(r'\bsqrt\b', caseSensitive: false), '')
          .replaceAll(RegExp(r'\bpi\b', caseSensitive: false), '')
          .replaceAll('π', '');
      for (final RegExpMatch m in RegExp(r'[a-zA-Z]').allMatches(stripped)) {
        final String ch = m.group(0)!;
        if (seen.add(ch)) {
          ordered.add(ch);
        }
      }
    }
    return ordered;
  }
}

/// Real-time textbook-style `Math.tex` preview card that updates as the student fills slots.
/// Always overflow-safe with horizontal scrolling and error fallback.
class LiveMathPreviewBanner extends StatelessWidget {
  final String label;
  final String latex;
  final String? helperNote;

  const LiveMathPreviewBanner({
    super.key,
    this.label = 'Live Formula Preview (Textbook View):',
    required this.latex,
    this.helperNote,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.deepPurple.shade300, width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.visibility_outlined,
                  size: 16, color: Colors.deepPurple),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Math.tex(
              latex.trim().isEmpty ? '\\square' : latex,
              textStyle: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
              onErrorFallback: (_) => Text(
                latex,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
            ),
          ),
          if (helperNote != null && helperNote!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              helperNote!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.grey.shade700,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact one-tap Math Symbol Toolbar that inserts friendly textbook symbols
/// directly at the cursor position of the active `TextEditingController`.
class MathSymbolToolbar extends StatelessWidget {
  final TextEditingController? activeController;
  final VoidCallback? onChanged;
  final List<({String label, String insert, int cursorBack})>? customKeys;

  const MathSymbolToolbar({
    super.key,
    required this.activeController,
    this.onChanged,
    this.customKeys,
  });

  static const List<({String label, String insert, int cursorBack})>
  defaultFormulaKeys = [
    (label: 'x²', insert: '²', cursorBack: 0),
    (label: 'x³', insert: '³', cursorBack: 0),
    (label: '√( )', insert: '√()', cursorBack: 1),
    (label: 'π', insert: 'π', cursorBack: 0),
    (label: '×', insert: '×', cursorBack: 0),
    (label: '÷', insert: '/', cursorBack: 0),
    (label: '+', insert: ' + ', cursorBack: 0),
    (label: '−', insert: ' - ', cursorBack: 0),
    (label: '( )', insert: '()', cursorBack: 1),
    (label: '=', insert: ' = ', cursorBack: 0),
  ];

  void _insertSymbol(String insert, int cursorBack) {
    final TextEditingController? ctrl = activeController;
    if (ctrl == null) return;
    final String text = ctrl.text;
    final TextSelection sel = ctrl.selection;
    final int start = sel.isValid && sel.start >= 0 ? sel.start : text.length;
    final int end = sel.isValid && sel.end >= 0 ? sel.end : text.length;

    final String newText = text.replaceRange(start, end, insert);
    final int newOffset =
    (start + insert.length - cursorBack).clamp(0, newText.length);
    ctrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newOffset),
    );
    onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final keys = customKeys ?? defaultFormulaKeys;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.deepPurple.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tap a Math Symbol to Insert (No Coding Syntax Needed!):',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.deepPurple.shade700,
            ),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: keys.map((k) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _insertSymbol(k.insert, k.cursorBack),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border:
                          Border.all(color: Colors.deepPurple.shade200),
                        ),
                        child: Text(
                          k.label,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                            color: Colors.deepPurple,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact textbook-style slot text box used inside visual fraction/radical/power templates.
class MathSlotBox extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String? label;
  final double? width;
  final VoidCallback? onChanged;
  final VoidCallback? onTap;
  final TextInputType keyboardType;

  const MathSlotBox({
    super.key,
    required this.controller,
    required this.hint,
    this.label,
    this.width,
    this.onChanged,
    this.onTap,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    final Widget field = TextField(
      controller: controller,
      keyboardType: keyboardType,
      textAlign: TextAlign.center,
      onTap: onTap,
      onChanged: (_) => onChanged?.call(),
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 15,
        color: Colors.deepPurple,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: 11, color: Colors.deepPurple.shade700),
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.deepPurple.shade300, width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.deepPurple, width: 2.2),
        ),
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: field);
    }
    return field;
  }
}

/// Visual `[Base]^[Power]` widget with a raised miniature exponent slot at the top-right,
/// matching how indices actually appear in textbooks.
class VisualPowerBox extends StatelessWidget {
  final TextEditingController baseController;
  final TextEditingController powerController;
  final String baseHint;
  final String powerHint;
  final VoidCallback? onChanged;
  final ValueChanged<TextEditingController>? onFocusController;

  const VisualPowerBox({
    super.key,
    required this.baseController,
    required this.powerController,
    this.baseHint = 'Base',
    this.powerHint = 'Power',
    this.onChanged,
    this.onFocusController,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: MathSlotBox(
            controller: baseController,
            hint: baseHint,
            width: 68,
            onTap: () => onFocusController?.call(baseController),
            onChanged: onChanged,
          ),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 62,
          child: TextField(
            controller: powerController,
            textAlign: TextAlign.center,
            onTap: () => onFocusController?.call(powerController),
            onChanged: (_) => onChanged?.call(),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
              color: Colors.deepOrange,
            ),
            decoration: InputDecoration(
              hintText: powerHint,
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 11),
              isDense: true,
              filled: true,
              fillColor: Colors.amber.shade50,
              contentPadding:
              const EdgeInsets.symmetric(vertical: 7, horizontal: 5),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: BorderSide(color: Colors.orange.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide:
                BorderSide(color: Colors.orange.shade800, width: 1.8),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Visual `[Number]_[Base]` widget with a lowered miniature base subscript box at bottom-right,
/// eliminating underscore syntax like `132_x`.
class VisualSubscriptBox extends StatelessWidget {
  final TextEditingController numberController;
  final TextEditingController baseController;
  final String numberHint;
  final String baseHint;
  final VoidCallback? onChanged;

  const VisualSubscriptBox({
    super.key,
    required this.numberController,
    required this.baseController,
    this.numberHint = '132',
    this.baseHint = 'x',
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: MathSlotBox(
            controller: numberController,
            hint: numberHint,
            width: 72,
            onChanged: onChanged,
          ),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 46,
          child: TextField(
            controller: baseController,
            textAlign: TextAlign.center,
            onChanged: (_) => onChanged?.call(),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
              color: Colors.teal,
            ),
            decoration: InputDecoration(
              hintText: baseHint,
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 11),
              isDense: true,
              filled: true,
              fillColor: Colors.teal.shade50,
              contentPadding:
              const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: BorderSide(color: Colors.teal.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: BorderSide(color: Colors.teal.shade800, width: 1.8),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Tappable `+` / `−` sign toggle button so students never type operator symbols manually.
class SignTogglePill extends StatelessWidget {
  final String currentSign; // '+' or '-'
  final ValueChanged<String> onToggle;

  const SignTogglePill({
    super.key,
    required this.currentSign,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPlus = currentSign != '-';
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => onToggle(isPlus ? '-' : '+'),
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isPlus ? Colors.deepPurple.shade100 : Colors.orange.shade100,
          shape: BoxShape.circle,
          border: Border.all(
            color: isPlus ? Colors.deepPurple : Colors.deepOrange,
            width: 1.5,
          ),
        ),
        child: Text(
          isPlus ? '+' : '−',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isPlus ? Colors.deepPurple.shade900 : Colors.deepOrange.shade900,
          ),
        ),
      ),
    );
  }
}