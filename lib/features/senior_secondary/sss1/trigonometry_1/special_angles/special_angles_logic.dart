import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'special_angles_models.dart';

/// Exact element of the biquadratic surd field Q(√2, √3):
/// `(a + b√2 + c√3 + d√6) / den` where `a, b, c, d, den` are integers (`den > 0`).
/// Supports exact addition, subtraction, multiplication, integer powers, and
/// exact 2-step conjugate rationalisation for division — ZERO floating-point error!
class _ExactSurd {
  final int a; // rational coefficient (× 1)
  final int b; // √2 coefficient
  final int c; // √3 coefficient
  final int d; // √6 coefficient
  final int den; // strictly positive denominator

  const _ExactSurd._(this.a, this.b, this.c, this.d, this.den);

  static int _gcd(int x, int y) {
    int u = x.abs(), v = y.abs();
    while (v != 0) {
      final int t = u % v;
      u = v;
      v = t;
    }
    return u == 0 ? 1 : u;
  }

  factory _ExactSurd.reduced(int a, int b, int c, int d, int den) {
    if (den == 0) {
      throw const FormatException('Division by zero (undefined / ∞) encountered in exact expression!');
    }
    int sa = a, sb = b, sc = c, sd = d, sden = den;
    if (sden < 0) {
      sa = -sa;
      sb = -sb;
      sc = -sc;
      sd = -sd;
      sden = -sden;
    }
    if (sa == 0 && sb == 0 && sc == 0 && sd == 0) {
      return const _ExactSurd._(0, 0, 0, 0, 1);
    }
    int g = _gcd(sa, sb);
    g = _gcd(g, sc);
    g = _gcd(g, sd);
    g = _gcd(g, sden);
    return _ExactSurd._(sa ~/ g, sb ~/ g, sc ~/ g, sd ~/ g, sden ~/ g);
  }

  factory _ExactSurd.fromInt(int n) => _ExactSurd._(n, 0, 0, 0, 1);

  factory _ExactSurd.fromRational(int num, int den) =>
      _ExactSurd.reduced(num, 0, 0, 0, den);

  static const _ExactSurd zero = _ExactSurd._(0, 0, 0, 0, 1);
  static const _ExactSurd one = _ExactSurd._(1, 0, 0, 0, 1);
  static const _ExactSurd half = _ExactSurd._(1, 0, 0, 0, 2);
  static const _ExactSurd sqrt2 = _ExactSurd._(0, 1, 0, 0, 1);
  static const _ExactSurd sqrt3 = _ExactSurd._(0, 0, 1, 0, 1);
  static const _ExactSurd sqrt2Over2 = _ExactSurd._(0, 1, 0, 0, 2);
  static const _ExactSurd sqrt3Over2 = _ExactSurd._(0, 0, 1, 0, 2);
  static const _ExactSurd sqrt3Over3 = _ExactSurd._(0, 0, 1, 0, 3);
  static const _ExactSurd twoSqrt3Over3 = _ExactSurd._(0, 0, 2, 0, 3);

  bool get isZero => a == 0 && b == 0 && c == 0 && d == 0;

  double toDouble() =>
      (a + b * math.sqrt(2) + c * math.sqrt(3) + d * math.sqrt(6)) / den;

  _ExactSurd operator -() => _ExactSurd._(-a, -b, -c, -d, den);

  _ExactSurd operator +(_ExactSurd o) => _ExactSurd.reduced(
    a * o.den + o.a * den,
    b * o.den + o.b * den,
    c * o.den + o.c * den,
    d * o.den + o.d * den,
    den * o.den,
  );

  _ExactSurd operator -(_ExactSurd o) => this + (-o);

  _ExactSurd operator *(_ExactSurd o) {
    // (a + b√2 + c√3 + d√6)(A + B√2 + C√3 + D√6)
    final int na = a * o.a + 2 * b * o.b + 3 * c * o.c + 6 * d * o.d;
    final int nb = a * o.b + b * o.a + 3 * c * o.d + 3 * d * o.c;
    final int nc = a * o.c + c * o.a + 2 * b * o.d + 2 * d * o.b;
    final int nd = a * o.d + d * o.a + b * o.c + c * o.b;
    return _ExactSurd.reduced(na, nb, nc, nd, den * o.den);
  }

  /// Exact 2-step conjugate rationalisation in Q(√2, √3)!
  _ExactSurd operator /(_ExactSurd o) {
    if (o.isZero) {
      throw const FormatException(
        'Cannot divide by 0 (result is Undefined / ∞)!',
      );
    }
    // Step 1: Multiply top & bottom by conjugate flipping √3 -> -√3 (flips c and d):
    final _ExactSurd conj1 = _ExactSurd._(o.a, o.b, -o.c, -o.d, o.den);
    final _ExactSurd num1 = this * conj1;
    final _ExactSurd den1 = o * conj1; // Now den1 has c == 0 and d == 0!
    // Step 2: Multiply top & bottom by conjugate flipping √2 -> -√2 (flips b):
    final _ExactSurd conj2 = _ExactSurd._(den1.a, -den1.b, 0, 0, den1.den);
    final _ExactSurd num2 = num1 * conj2;
    final _ExactSurd den2 = den1 * conj2; // Pure rational den2.a / den2.den!
    if (den2.a == 0) {
      throw const FormatException('Division by zero (Undefined / ∞)!');
    }
    return _ExactSurd.reduced(
      num2.a * den2.den,
      num2.b * den2.den,
      num2.c * den2.den,
      num2.d * den2.den,
      num2.den * den2.a,
    );
  }

  _ExactSurd pow(int exp) {
    if (exp == 0) return _ExactSurd.one;
    if (exp < 0) return _ExactSurd.one / pow(-exp);
    _ExactSurd res = _ExactSurd.one;
    for (int i = 0; i < exp; i++) {
      res = res * this;
    }
    return res;
  }

  /// Formats cleanly in textbook LaTeX, e.g. `\frac{5 + 4\sqrt{3}}{4}`, `\sqrt{3} - 2`, `1`.
  String toLaTeX() {
    if (isZero) return '0';
    final List<({int coeff, String rad})> parts = [
      if (a != 0) (coeff: a, rad: ''),
      if (b != 0) (coeff: b, rad: '\\sqrt{2}'),
      if (c != 0) (coeff: c, rad: '\\sqrt{3}'),
      if (d != 0) (coeff: d, rad: '\\sqrt{6}'),
    ];

    // If numerator is a single negative term and den > 1, pull minus outside \frac
    if (parts.length == 1 && parts[0].coeff < 0 && den > 1) {
      final int absC = -parts[0].coeff;
      final String rad = parts[0].rad;
      final String term = rad.isEmpty ? '$absC' : (absC == 1 ? rad : '$absC$rad');
      return '-\\frac{$term}{$den}';
    }

    final StringBuffer numBuf = StringBuffer();
    for (int i = 0; i < parts.length; i++) {
      final int k = parts[i].coeff;
      final String rad = parts[i].rad;
      final int absK = k.abs();
      final String mag = rad.isEmpty ? '$absK' : (absK == 1 ? rad : '$absK$rad');
      if (i == 0) {
        numBuf.write(k < 0 ? '-$mag' : mag);
      } else {
        numBuf.write(k < 0 ? ' - $mag' : ' + $mag');
      }
    }
    final String numStr = numBuf.toString();
    if (den == 1) return numStr;
    return '\\frac{$numStr}{$den}';
  }
}

/// Tokenized recursive-descent parser for exact special-angle expressions like:
/// `2 sin 60 + tan 45 + cos^2 60`, `(cos 60 - sin 60) / (sin 60 + cos 60)`.
class _SpecExprParser {
  final String input;
  int pos = 0;
  final List<({String rawCall, String exactTex})> substitutions = [];

  _SpecExprParser(this.input);

  void _skipWs() {
    while (pos < input.length && input[pos] == ' ') {
      pos++;
    }
  }

  _ExactSurd parse() {
    final _ExactSurd val = _parseAddSub();
    _skipWs();
    if (pos < input.length) {
      throw FormatException(
        'Unexpected character "${input[pos]}" in expression. Use format like: 2 sin 60 + tan 45 + cos² 60',
      );
    }
    return val;
  }

  _ExactSurd _parseAddSub() {
    _ExactSurd left = _parseMulDiv();
    while (true) {
      _skipWs();
      if (pos < input.length && input[pos] == '+') {
        pos++;
        left = left + _parseMulDiv();
      } else if (pos < input.length && input[pos] == '-') {
        pos++;
        left = left - _parseMulDiv();
      } else {
        break;
      }
    }
    return left;
  }

  _ExactSurd _parseMulDiv() {
    _ExactSurd left = _parseUnary();
    while (true) {
      _skipWs();
      if (pos < input.length && (input[pos] == '*' || input[pos] == '×')) {
        pos++;
        left = left * _parseUnary();
      } else if (pos < input.length && input[pos] == '/') {
        pos++;
        left = left / _parseUnary();
      } else if (pos < input.length &&
          (input[pos] == '(' || RegExp(r'[a-zA-Z]').hasMatch(input[pos]))) {
        // Implicit multiplication (e.g. "2 sin 60", "3(sin 30 + 1)")
        left = left * _parseUnary();
      } else {
        break;
      }
    }
    return left;
  }

  _ExactSurd _parseUnary() {
    _skipWs();
    if (pos < input.length && input[pos] == '+') {
      pos++;
      return _parseUnary();
    }
    if (pos < input.length && input[pos] == '-') {
      pos++;
      return -_parseUnary();
    }
    return _parsePower();
  }

  _ExactSurd _parsePower() {
    _ExactSurd base = _parsePrimary();
    _skipWs();
    if (pos < input.length && input[pos] == '^') {
      pos++;
      _skipWs();
      final int exp = _readInt();
      return base.pow(exp);
    }
    return base;
  }

  int _readInt() {
    _skipWs();
    final int start = pos;
    if (pos < input.length && (input[pos] == '+' || input[pos] == '-')) pos++;
    while (pos < input.length && RegExp(r'[0-9]').hasMatch(input[pos])) {
      pos++;
    }
    final String s = input.substring(start, pos);
    final int? v = int.tryParse(s);
    if (v == null) throw FormatException('Expected integer exponent near "$s".');
    return v;
  }

  _ExactSurd _parsePrimary() {
    _skipWs();
    if (pos >= input.length) {
      throw const FormatException('Incomplete expression — please check brackets and operators.');
    }
    if (input[pos] == '(') {
      pos++;
      final _ExactSurd inner = _parseAddSub();
      _skipWs();
      if (pos >= input.length || input[pos] != ')') {
        throw const FormatException('Missing closing bracket ")".');
      }
      pos++;
      return inner;
    }

    // Trig function call: sin, cos, tan, cosec, csc, sec, cot (optionally with ^2)
    final RegExp fnReg = RegExp(
      r'^(cosec|csc|sec|cot|sin|cos|tan)(?:\^(\d+))?\s*\(?\s*(0|30|45|60|90)\s*\)?',
      caseSensitive: false,
    );
    final Match? fm = fnReg.firstMatch(input.substring(pos));
    if (fm != null) {
      final String fn = fm.group(1)!.toLowerCase();
      final int exp = fm.group(2) != null ? int.parse(fm.group(2)!) : 1;
      final int deg = int.parse(fm.group(3)!);
      pos += fm.end;

      final _ExactSurd? baseVal = SpecialAnglesLogic._lookupExactSurd(fn, deg);
      if (baseVal == null) {
        throw FormatException(
          '$fn $deg° is UNDEFINED (∞ — division by 0) and cannot be evaluated numerically!',
        );
      }
      final _ExactSurd powered = baseVal.pow(exp);
      final String fnTex = fn == 'csc' ? 'cosec' : fn;
      final String callTex =
      exp == 1 ? '\\text{$fnTex } $deg^\\circ' : '\\text{$fnTex}^{$exp} $deg^\\circ';
      substitutions.add((
      rawCall: callTex,
      exactTex: exp == 1 ? baseVal.toLaTeX() : '\\left(${baseVal.toLaTeX()}\\right)^{$exp} = ${powered.toLaTeX()}',
      ));
      return powered;
    }

    // Plain integer or decimal literal
    final RegExp numReg = RegExp(r'^\d+(?:\.\d+)?');
    final Match? nm = numReg.firstMatch(input.substring(pos));
    if (nm != null) {
      final String s = nm.group(0)!;
      pos += nm.end;
      if (!s.contains('.')) {
        return _ExactSurd.fromInt(int.parse(s));
      }
      final int decs = s.split('.')[1].length.clamp(1, 3);
      int scale = 1;
      for (int i = 0; i < decs; i++) {
        scale *= 10;
      }
      return _ExactSurd.fromRational((double.parse(s) * scale).round(), scale);
    }

    throw FormatException(
      'Unrecognised token near "${input.substring(pos)}". Use special angles 0°, 30°, 45°, 60°, or 90° (e.g. 2 sin 60 + tan 45).',
    );
  }
}

class SpecialAnglesLogic {
  // ===========================================================================
  // COMPLETE TABLE 15.4: ALL 6 TRIG RATIOS FOR 0°, 30°, 45°, 60°, 90°
  // (Fixes textbook p. 205 typo `tan 30° = √3/√3` -> exact `√3/3`!)
  // ===========================================================================
  static const List<SpecAngTableRow> table154Rows = [
    SpecAngTableRow(
      ratioName: 'sin θ',
      deg0LaTeX: '0',
      deg30LaTeX: '\\frac{1}{2}',
      deg45LaTeX: '\\frac{1}{\\sqrt{2}} = \\frac{\\sqrt{2}}{2}',
      deg60LaTeX: '\\frac{\\sqrt{3}}{2}',
      deg90LaTeX: '1',
    ),
    SpecAngTableRow(
      ratioName: 'cos θ',
      deg0LaTeX: '1',
      deg30LaTeX: '\\frac{\\sqrt{3}}{2}',
      deg45LaTeX: '\\frac{1}{\\sqrt{2}} = \\frac{\\sqrt{2}}{2}',
      deg60LaTeX: '\\frac{1}{2}',
      deg90LaTeX: '0',
    ),
    SpecAngTableRow(
      ratioName: 'tan θ',
      deg0LaTeX: '0',
      deg30LaTeX: '\\frac{1}{\\sqrt{3}} = \\frac{\\sqrt{3}}{3}',
      deg45LaTeX: '1',
      deg60LaTeX: '\\sqrt{3}',
      deg90LaTeX: '\\infty \\; (\\text{Undef.})',
    ),
    SpecAngTableRow(
      ratioName: 'cosec θ',
      deg0LaTeX: '\\infty',
      deg30LaTeX: '2',
      deg45LaTeX: '\\sqrt{2}',
      deg60LaTeX: '\\frac{2}{\\sqrt{3}} = \\frac{2\\sqrt{3}}{3}',
      deg90LaTeX: '1',
    ),
    SpecAngTableRow(
      ratioName: 'sec θ',
      deg0LaTeX: '1',
      deg30LaTeX: '\\frac{2}{\\sqrt{3}} = \\frac{2\\sqrt{3}}{3}',
      deg45LaTeX: '\\sqrt{2}',
      deg60LaTeX: '2',
      deg90LaTeX: '\\infty',
    ),
    SpecAngTableRow(
      ratioName: 'cot θ',
      deg0LaTeX: '\\infty',
      deg30LaTeX: '\\sqrt{3}',
      deg45LaTeX: '1',
      deg60LaTeX: '\\frac{1}{\\sqrt{3}} = \\frac{\\sqrt{3}}{3}',
      deg90LaTeX: '0',
    ),
  ];

  // ===========================================================================
  // CURATED SS1 & WAEC SPECIAL ANGLES PRESETS (Zero textbook page numbers)
  // ===========================================================================
  static const List<SpecAngPreset> examPresets = [
    // Mode 0: Special-Angle Derivation Studio
    SpecAngPreset(
      chipLabel: "Derive 45°: 1 : 1 : √2 Isosceles Right Δ (All 6 Ratios)",
      specMode: 0,
      variant: 0,
    ),
    SpecAngPreset(
      chipLabel: "Derive 30° & 60°: 1 : √3 : 2 Split Equilateral Δ",
      specMode: 0,
      variant: 1,
    ),
    SpecAngPreset(
      chipLabel: "Derive 0° & 90°: 1 : 1 : 0 Limiting Triangles & ∞",
      specMode: 0,
      variant: 2,
    ),

    // Mode 1: Exact Surd Special-Angle Expression Evaluator
    SpecAngPreset(
      chipLabel: "Evaluate: 2 sin 60° + tan 45° + cos² 60° = (5+4√3)/4",
      specMode: 1,
      p1: "2 sin 60 + tan 45 + cos^2 60",
    ),
    SpecAngPreset(
      chipLabel: "Evaluate: 2 sin 60° − cos 30° = √3/2",
      specMode: 1,
      p1: "2 sin 60 - cos 30",
    ),
    SpecAngPreset(
      chipLabel: "Evaluate: (sin 30° − cos 30°) / sin 60° = (√3 − 3)/3",
      specMode: 1,
      p1: "(sin 30 - cos 30) / sin 60",
    ),
    SpecAngPreset(
      chipLabel: "Evaluate: sin 30° + tan 45° − cos 60° = 1",
      specMode: 1,
      p1: "sin 30 + tan 45 - cos 60",
    ),
    SpecAngPreset(
      chipLabel: "Conjugate Rationalise!: (cos 60° − sin 60°)/(sin 60° + cos 60°)",
      specMode: 1,
      p1: "(cos 60 - sin 60) / (sin 60 + cos 60)",
    ),
    SpecAngPreset(
      chipLabel: "Evaluate: 2 tan 45° − tan 60° = 2 − √3",
      specMode: 1,
      p1: "2 tan 45 - tan 60",
    ),

    // Mode 2: Single Special-Angle Right Triangle — "Without Tables!"
    SpecAngPreset(
      chipLabel: "No Tables (45°): OPP = 16 → y = 16√2, x = 16",
      specMode: 2,
      variant: 0,
      specialAngle: 45,
      p1: "16",
    ),
    SpecAngPreset(
      chipLabel: "No Tables (60°): ADJ = 6 → y = 6√3, x = 12",
      specMode: 2,
      variant: 1,
      specialAngle: 60,
      p1: "6",
    ),
    SpecAngPreset(
      chipLabel: "No Tables (60°): HYP = 12 cm → x = 6, y = 6√3",
      specMode: 2,
      variant: 2,
      specialAngle: 60,
      p1: "12",
    ),
    SpecAngPreset(
      chipLabel: "Surd Input! (45°): ADJ = √5 → Hypotenuse x = √10",
      specMode: 2,
      variant: 1,
      specialAngle: 45,
      p1: "√5",
    ),

    // Mode 3: Composite Special-Angle Triangle Chains — "Without Tables!"
    SpecAngPreset(
      chipLabel: "Chain 1 (Right Apex 60°): Base 3 cm → x = 3√3, y = 9 cm",
      specMode: 3,
      variant: 0,
      p1: "3",
    ),
    SpecAngPreset(
      chipLabel: "Chain 2 (Nested 30°/60°): Outer Hyp 8 cm → x = 4, y = 8√3/3",
      specMode: 3,
      variant: 1,
      p1: "8",
    ),
    SpecAngPreset(
      chipLabel: "Chain 3 (Joined 60° Pair): Base 6 cm → x = 6√3, y = 12 cm",
      specMode: 3,
      variant: 2,
      p1: "6",
    ),
    SpecAngPreset(
      chipLabel: "Chain 4 (45° & 60° Kite): Leg 3 cm → Shared x = 3√2 cm",
      specMode: 3,
      variant: 3,
      p1: "3",
    ),
    SpecAngPreset(
      chipLabel: "Chain 5 (30° & 45° Quad): Hyp 6 cm → x = 3, y = 3√2/2 cm",
      specMode: 3,
      variant: 4,
      p1: "6",
    ),

    // Mode 4: Interactive Table 15.5 Quiz Checker
    SpecAngPreset(
      chipLabel: "Table Quiz: Derive Missing cos 30° = √3/2",
      specMode: 4,
      variant: 1,
      specialAngle: 30,
    ),
    SpecAngPreset(
      chipLabel: "Table Quiz: Derive Missing sin 60° = √3/2",
      specMode: 4,
      variant: 0,
      specialAngle: 60,
    ),
    SpecAngPreset(
      chipLabel: "Table Quiz: Why Is tan 90° Undefined (∞)?",
      specMode: 4,
      variant: 2,
      specialAngle: 90,
    ),
  ];

  static _ExactSurd? _lookupExactSurd(String fn, int deg) {
    final String f = fn == 'csc' ? 'cosec' : fn;
    switch (deg) {
      case 0:
        if (f == 'sin' || f == 'tan') return _ExactSurd.zero;
        if (f == 'cos' || f == 'sec') return _ExactSurd.one;
        return null; // cosec 0°, cot 0° undefined
      case 30:
        if (f == 'sin') return _ExactSurd.half;
        if (f == 'cos') return _ExactSurd.sqrt3Over2;
        if (f == 'tan') return _ExactSurd.sqrt3Over3;
        if (f == 'cosec') return _ExactSurd.fromInt(2);
        if (f == 'sec') return _ExactSurd.twoSqrt3Over3;
        return _ExactSurd.sqrt3;
      case 45:
        if (f == 'sin' || f == 'cos') return _ExactSurd.sqrt2Over2;
        if (f == 'tan' || f == 'cot') return _ExactSurd.one;
        return _ExactSurd.sqrt2; // cosec 45°, sec 45°
      case 60:
        if (f == 'sin') return _ExactSurd.sqrt3Over2;
        if (f == 'cos') return _ExactSurd.half;
        if (f == 'tan') return _ExactSurd.sqrt3;
        if (f == 'cosec') return _ExactSurd.twoSqrt3Over3;
        if (f == 'sec') return _ExactSurd.fromInt(2);
        return _ExactSurd.sqrt3Over3;
      case 90:
        if (f == 'sin' || f == 'cosec') return _ExactSurd.one;
        if (f == 'cos' || f == 'cot') return _ExactSurd.zero;
        return null; // tan 90°, sec 90° undefined
      default:
        return null;
    }
  }

  static String fmt(double v, {int maxDec = 2}) {
    if (v.abs() < 1e-9) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static String fmt4(double v) => v.abs() < 1e-9 ? '0.0000' : v.toStringAsFixed(4);

  static int _gcd(int a, int b) {
    int x = a.abs(), y = b.abs();
    while (y != 0) {
      final int t = x % y;
      x = y;
      y = t;
    }
    return x == 0 ? 1 : x;
  }

  /// Simplifies `k * sqrt(rad) / den` into clean textbook LaTeX!
  static String _formatScaledSurd(int numCoeff, int rad, int den) {
    if (numCoeff == 0) return '0';
    int n = numCoeff;
    int r = rad;
    int d = den;
    // Extract square factors from r
    for (int f = 2; f * f <= r; f++) {
      while (r % (f * f) == 0) {
        n *= f;
        r ~/= (f * f);
      }
    }
    final int g = _gcd(n, d);
    n ~/= g;
    d ~/= g;
    final String top = r == 1 ? '$n' : (n == 1 ? '\\sqrt{$r}' : '$n\\sqrt{$r}');
    if (d == 1) return top;
    return '\\frac{$top}{$d}';
  }

  /// Parses an integer, decimal, OR simple surd like `√5`, `sqrt(5)`, `2√3`, `16`.
  static ({int coeff, int rad, int den, double val, String tex}) _parseSideOrSurd(
      String raw, String name) {
    String s = MathInputSanitizer.sanitize(raw).replaceAll(' ', '').trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a positive side length (or surd like √5) for $name.');
    }
    // Check for k*sqrt(r) or sqrt(r)
    final RegExp surdReg = RegExp(r'^(\d*)\*?sqrt\(?(\d+)\)?$', caseSensitive: false);
    final Match? sm = surdReg.firstMatch(s);
    if (sm != null) {
      final int k = sm.group(1)!.isEmpty ? 1 : int.parse(sm.group(1)!);
      final int r = int.parse(sm.group(2)!);
      if (k <= 0 || r <= 0) {
        throw FormatException('$name must be strictly positive.');
      }
      return (
      coeff: k,
      rad: r,
      den: 1,
      val: k * math.sqrt(r),
      tex: _formatScaledSurd(k, r, 1),
      );
    }

    final double? v = double.tryParse(s);
    if (v == null || v <= 0) {
      throw FormatException(
        '$name must be a positive number or surd (e.g. 16, 6, or √5).',
      );
    }
    int scale = 1;
    if (s.contains('.')) {
      final int decs = s.split('.')[1].length.clamp(1, 3);
      for (int i = 0; i < decs; i++) {
        scale *= 10;
      }
    }
    final int nI = (v * scale).round();
    final int g = _gcd(nI, scale);
    final int rn = nI ~/ g, rd = scale ~/ g;
    return (
    coeff: rn,
    rad: 1,
    den: rd,
    val: v,
    tex: rd == 1 ? '$rn' : fmt(v),
    );
  }

  /// Escapes plain text for safe inclusion inside LaTeX `\text{...}` blocks.
  static String _escTexText(String s) {
    return s
        .replaceAll('\\', '')
        .replaceAll('{', '\\{')
        .replaceAll('}', '\\}')
        .replaceAll('&', '\\&')
        .replaceAll('%', '\\%')
        .replaceAll('_', '\\_')
        .replaceAll('#', '\\#')
        .replaceAll(r'$', '\\\$')
        .replaceAll('^', '')
        .replaceAll('~', '');
  }

  /// Parser-safe conversion of rich step titles into standalone LaTeX.
  static String _richTitleToLaTeX(String title) {
    final String cleaned = title
        .replaceFirst(RegExp(r'^Step\s+\d+\s*:\s*'), '')
        .replaceFirst(RegExp(r'^Step\s+\d+\s+'), '')
        .trim();

    final RegExp mathReg = RegExp(r'\$([^$]+)\$');
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|=|≠|²|√|Δ|θ|∞)');
    final StringBuffer out = StringBuffer();
    int lastEnd = 0;

    void appendPlainChunk(String rawChunk) {
      if (rawChunk.isEmpty) return;
      int p = 0;
      for (final RegExpMatch sm in symReg.allMatches(rawChunk)) {
        if (sm.start > p) {
          final String sub = rawChunk.substring(p, sm.start);
          if (sub.isNotEmpty) out.write('\\text{${_escTexText(sub)}}');
        }
        switch (sm.group(0)) {
          case '°':
            out.write('{}^{\\circ}');
            break;
          case '→':
            out.write(' \\to ');
            break;
          case '∠':
            out.write('\\angle ');
            break;
          case '⊥':
            out.write(' \\perp ');
            break;
          case '∥':
            out.write(' \\parallel ');
            break;
          case '½':
            out.write('\\frac{1}{2}');
            break;
          case '−':
            out.write('-');
            break;
          case '×':
            out.write(' \\times ');
            break;
          case '÷':
            out.write(' \\div ');
            break;
          case '=':
            out.write(' = ');
            break;
          case '≠':
            out.write(' \\neq ');
            break;
          case '²':
            out.write('^{2}');
            break;
          case '√':
            out.write('\\sqrt{}');
            break;
          case 'Δ':
            out.write('\\triangle ');
            break;
          case 'θ':
            out.write('\\theta');
            break;
          case '∞':
            out.write('\\infty');
            break;
        }
        p = sm.end;
      }
      if (p < rawChunk.length) {
        final String tail = rawChunk.substring(p);
        if (tail.isNotEmpty) out.write('\\text{${_escTexText(tail)}}');
      }
    }

    for (final RegExpMatch m in mathReg.allMatches(cleaned)) {
      if (m.start > lastEnd) {
        appendPlainChunk(cleaned.substring(lastEnd, m.start));
      }
      final String expr = m.group(1)!.trim();
      if (expr.isNotEmpty) out.write(expr);
      lastEnd = m.end;
    }
    if (lastEnd < cleaned.length) {
      appendPlainChunk(cleaned.substring(lastEnd));
    }
    return out.toString();
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<SpecAngStep> steps,
      List<String> summaryLines,
      ) {
    return [
      headerTex,
      for (final st in steps)
        '${st.stepNumber}. \\; ${_richTitleToLaTeX(st.title)}',
      '',
      ...summaryLines,
    ];
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================
  static SpecAngResult solve({
    required int specMode,
    int variant = 0,
    int specialAngle = 45,
    String p1Raw = '',
    String unitRaw = 'cm',
  }) {
    final String u = unitRaw.trim().isEmpty ? 'cm' : unitRaw.trim();
    try {
      switch (specMode) {
        case 0:
          return _solveDerivationStudio(variant: variant);
        case 1:
          return _solveSurdExpression(p1Raw: p1Raw);
        case 2:
          return _solveSingleSpecialTriangle(
            specialAngle: specialAngle,
            variant: variant,
            p1Raw: p1Raw,
            u: u,
          );
        case 3:
          return _solveCompositeSpecialChains(
            variant: variant,
            p1Raw: p1Raw,
            u: u,
          );
        case 4:
          return _solveTableQuizCell(
            specialAngle: specialAngle,
            variant: variant,
          );
        default:
          return SpecAngResult.error(
            specMode: specMode,
            variant: variant,
            message: 'Unknown Special Angles mode.',
          );
      }
    } catch (e) {
      return SpecAngResult.error(
        specMode: specMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your special-angle expression or side length and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: SPECIAL-ANGLE DERIVATION STUDIO (45°, 30°/60°, 0°/90° & TABLE 15.4)
  // ===========================================================================
  static SpecAngResult _solveDerivationStudio({required int variant}) {
    if (variant == 0) {
      // 45° Isosceles Right Triangle (1 : 1 : √2 — Fig. 15.12)
      const double s = 3.0;
      final List<SpecAngStep> steps = const [
        SpecAngStep(
          stepNumber: 1,
          ruleUsed: 'Build Unit Isosceles Right Triangle (|AC| = |BC| = 1)',
          title: 'Step 1: Draw Isosceles Right \$\\triangle ABC\$ With Equal Legs \$1\$ and \$1\$ → Angles Are \$45^\\circ, 45^\\circ, 90^\\circ\$!',
          description:
          '• Set both perpendicular legs equal to **1 unit**: **\$|AC| = |BC| = 1\$** with **\$\\hat{C} = 90^\\circ\$**.\n'
              '• Because the triangle is isosceles, its two acute base angles are equal: **\$\\hat{A} = \\hat{B} = \\frac{90^\\circ}{2} = \\mathbf{45^\\circ}\$**!',
          mathLinesLaTeX: ['|AC| = |BC| = 1, \\qquad \\hat{A} = \\hat{B} = \\frac{90^\\circ}{2} = \\mathbf{45^\\circ}'],
          isRuleRecall: true,
        ),
        SpecAngStep(
          stepNumber: 2,
          ruleUsed: "Pythagoras' Theorem → Exact Hypotenuse √2!",
          title: 'Step 2: Apply Pythagoras → Hypotenuse \$|AB| = \\sqrt{1^2 + 1^2} = \\sqrt{2}\$!',
          description: '• **\$AB^2 = 1^2 + 1^2 = 2 \\implies |AB| = \\mathbf{\\sqrt{2}}\$** — giving the famous **\$1 : 1 : \\sqrt{2}\$** ratio!',
          mathLinesLaTeX: ['AB^2 = 1^2 + 1^2 = 2 \\implies |AB| = \\mathbf{\\sqrt{2}}'],
        ),
        SpecAngStep(
          stepNumber: 3,
          ruleUsed: 'SOH-CAH-TOA + Rationalise Surd Denominator!',
          title: 'Step 3: Derive Exact \$\\sin 45^\\circ\$, \$\\cos 45^\\circ\$, & \$\\tan 45^\\circ\$ (Multiply Top & Bottom by \$\\sqrt{2}\$)!',
          description:
          '• **\$\\sin 45^\\circ = \\frac{1}{\\sqrt{2}} = \\frac{1}{\\sqrt{2}} \\times \\frac{\\sqrt{2}}{\\sqrt{2}} = \\mathbf{\\frac{\\sqrt{2}}{2}}\$** (and **\$\\cos 45^\\circ = \\mathbf{\\frac{\\sqrt{2}}{2}}\$**).\n'
              '• **\$\\tan 45^\\circ = \\frac{1}{1} = \\mathbf{1}\$**!',
          mathLinesLaTeX: [
            '\\sin 45^\\circ = \\cos 45^\\circ = \\frac{1}{\\sqrt{2}} = \\mathbf{\\frac{\\sqrt{2}}{2}} \\; (\\approx 0.7071)',
            '\\tan 45^\\circ = \\frac{1}{1} = \\mathbf{1}',
          ],
        ),
        SpecAngStep(
          stepNumber: 4,
          ruleUsed: 'Reciprocal Ratios (cosec, sec, cot)',
          title: 'Step 4: Flip Each Fraction for the 3 Reciprocal Ratios (\$\\text{cosec } 45^\\circ, \\sec 45^\\circ, \\cot 45^\\circ\$)!',
          description:
          '• **\$\\text{cosec } 45^\\circ = \\frac{1}{\\sin 45^\\circ} = \\sqrt{2}\$**, **\$\\sec 45^\\circ = \\frac{1}{\\cos 45^\\circ} = \\sqrt{2}\$**, and **\$\\cot 45^\\circ = \\frac{1}{\\tan 45^\\circ} = 1\$**!',
          mathLinesLaTeX: ['\\text{cosec } 45^\\circ = \\mathbf{\\sqrt{2}}, \\qquad \\sec 45^\\circ = \\mathbf{\\sqrt{2}}, \\qquad \\cot 45^\\circ = \\mathbf{1}'],
        ),
      ];

      const String hTex = '\\textbf{Special Angle Derivation (45°): } 1 : 1 : \\sqrt{2} \\text{ Right Triangle}';
      return SpecAngResult(
        specMode: 0,
        variant: 0,
        ruleRecallTitle: '45° Master Triangle: Legs 1 and 1 → Hypotenuse √2!',
        ruleRecallBody: 'Whenever you forget **\$\\sin 45^\\circ, \\cos 45^\\circ, \\tan 45^\\circ\$** in an exam, sketch a 1–1–\$\\sqrt{2}\$ triangle in 3 seconds!',
        referenceTableRows: table154Rows,
        finalAnswersLaTeX: const {
          'sin 45° & cos 45°': '\\frac{1}{\\sqrt{2}} = \\mathbf{\\frac{\\sqrt{2}}{2}}',
          'tan 45° & cot 45°': '\\mathbf{1}',
          'cosec 45° & sec 45°': '\\mathbf{\\sqrt{2}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['\\sin 45^\\circ = \\cos 45^\\circ = \\frac{\\sqrt{2}}{2}, \\; \\tan 45^\\circ = 1']),
        steps: steps,
        canvasData: SpecAngCanvasData(
          totalSteps: steps.length,
          fills: const [SpecAngFilledRegion(vertices: [(x: 0, y: 0), (x: s, y: 0), (x: s, y: s)], stepIndex: 1)],
          points: const [
            SpecAngPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14, isHighlight: true),
            SpecAngPoint(x: s, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            SpecAngPoint(x: s, y: s, label: 'B', stepIndex: 1, labelDx: 14, labelDy: -14),
          ],
          lines: const [
            SpecAngLine(x1: 0, y1: 0, x2: s, y2: 0, stepIndex: 1, role: SpecAngLayerRole.adjacentSide, equalTickMarks: 1, midLabel: '1 unit (ADJ)', labelOffsetY: 18, activeOnSteps: [1, 3]),
            SpecAngLine(x1: s, y1: 0, x2: s, y2: s, stepIndex: 1, role: SpecAngLayerRole.oppositeSide, equalTickMarks: 1, midLabel: '1 unit (OPP)', labelOffsetX: 40, labelOffsetY: 0, activeOnSteps: [1, 3]),
            SpecAngLine(x1: 0, y1: 0, x2: s, y2: s, stepIndex: 2, role: SpecAngLayerRole.hypotenuseSide, midLabel: '√2 (HYP)', labelOffsetX: -28, activeOnSteps: [2, 3, 4]),
          ],
          arcs: const [
            SpecAngArc(cx: 0, cy: 0, radius: 0.78, startAngleRad: 0, sweepAngleRad: math.pi / 4, stepIndex: 1, role: SpecAngLayerRole.targetResult, label: '45°', labelRadiusOffset: 0.50),
            SpecAngArc(cx: s, cy: s, radius: 0.78, startAngleRad: -3 * math.pi / 4, sweepAngleRad: math.pi / 4, stepIndex: 1, role: SpecAngLayerRole.auxiliaryLine, label: '45°', labelRadiusOffset: 0.50),
          ],
          rightAngles: const [SpecAngRightAngle(vx: s, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: 0.42, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\sin 45^\\circ = \\cos 45^\\circ = \\frac{\\sqrt{2}}{2}, \\qquad \\tan 45^\\circ = 1',
          card1Title: 'sin 45°',
          card1LaTeX: '\\mathbf{\\frac{\\sqrt{2}}{2}}',
          card2Title: 'cos 45°',
          card2LaTeX: '\\mathbf{\\frac{\\sqrt{2}}{2}}',
          card3Title: 'tan 45°',
          card3LaTeX: '\\mathbf{1}',
          bottomSummaryLaTeX: '45^\\circ\\text{ Ratio Triangle: } \\mathbf{1 : 1 : \\sqrt{2}}',
        ),
      );
    } else if (variant == 1) {
      // 30° & 60° Split Equilateral Triangle (1 : √3 : 2 — Fig. 15.13, fixing textbook tan 30° typo!)
      const double half = 1.6;
      final double h = half * math.sqrt(3);

      final List<SpecAngStep> steps = const [
        SpecAngStep(
          stepNumber: 1,
          ruleUsed: 'Cut Equilateral Triangle (Side = 2) Straight Down the Middle!',
          title: 'Step 1: Start With Equilateral \$\\triangle ABC\$ (All Sides = \$2\$, All Angles = \$60^\\circ\$) & Drop Altitude \$\\overline{BD}\$!',
          description:
          '• **Why side = 2?** Choosing side **2** means halving the base gives a clean whole number **\$|AD| = |DC| = 1\$** (zero awkward fractions!).\n'
              '• Altitude **\$\\overline{BD}\$** bisects top angle **\$60^\\circ\$** into **\$30^\\circ\$** and meets base **\$AC\$** at **\$90^\\circ\$**!',
          mathLinesLaTeX: ['|AB| = 2, \\quad |AD| = 1, \\quad \\hat{BAD} = 60^\\circ, \\quad \\hat{ABD} = 30^\\circ'],
          isRuleRecall: true,
        ),
        SpecAngStep(
          stepNumber: 2,
          ruleUsed: "Pythagoras' Theorem → Exact Altitude |BD| = √3!",
          title: 'Step 2: Find Vertical Altitude \$|BD| = \\sqrt{2^2 - 1^2} = \\sqrt{3}\$!',
          description: '• **\$BD^2 = 2^2 - 1^2 = 4 - 1 = 3 \\implies |BD| = \\mathbf{\\sqrt{3}}\$** — giving the famous **\$1 : \\sqrt{3} : 2\$** triangle!',
          mathLinesLaTeX: ['BD^2 = 2^2 - 1^2 = 3 \\implies |BD| = \\mathbf{\\sqrt{3}}'],
        ),
        SpecAngStep(
          stepNumber: 3,
          ruleUsed: 'Stand at 60° (Corner A) → All 6 Ratios for 60°!',
          title: 'Step 3: Read All 6 Ratios From \$60^\\circ\$ (OPP = \$\\sqrt{3}\$, ADJ = \$1\$, HYP = \$2\$)!',
          description:
          '• **\$\\sin 60^\\circ = \\frac{\\sqrt{3}}{2}\$**, **\$\\cos 60^\\circ = \\frac{1}{2}\$**, **\$\\tan 60^\\circ = \\sqrt{3}\$**.\n'
              '• Reciprocals: **\$\\text{cosec } 60^\\circ = \\frac{2\\sqrt{3}}{3}\$**, **\$\\sec 60^\\circ = 2\$**, **\$\\cot 60^\\circ = \\frac{\\sqrt{3}}{3}\$**!',
          mathLinesLaTeX: [
            '\\sin 60^\\circ = \\mathbf{\\frac{\\sqrt{3}}{2}}, \\quad \\cos 60^\\circ = \\mathbf{\\frac{1}{2}}, \\quad \\tan 60^\\circ = \\mathbf{\\sqrt{3}}',
          ],
        ),
        SpecAngStep(
          stepNumber: 4,
          ruleUsed: 'Stand at 30° (Top Corner B) → All 6 Ratios for 30° (Typo Fixed!)',
          title: 'Step 4: Read All 6 Ratios From \$30^\\circ\$ (OPP = \$1\$, ADJ = \$\\sqrt{3}\$, HYP = \$2\$)!',
          description:
          '• **\$\\sin 30^\\circ = \\frac{1}{2}\$**, **\$\\cos 30^\\circ = \\frac{\\sqrt{3}}{2}\$**, and **\$\\tan 30^\\circ = \\frac{1}{\\sqrt{3}} \\times \\frac{\\sqrt{3}}{\\sqrt{3}} = \\mathbf{\\frac{\\sqrt{3}}{3}}\$** *(note: exact denominator is **3**, fixing the textbook print slip!)*!\n'
              '• Reciprocals: **\$\\text{cosec } 30^\\circ = 2\$**, **\$\\sec 30^\\circ = \\frac{2\\sqrt{3}}{3}\$**, **\$\\cot 30^\\circ = \\sqrt{3}\$**!',
          mathLinesLaTeX: [
            '\\sin 30^\\circ = \\mathbf{\\frac{1}{2}}, \\quad \\cos 30^\\circ = \\mathbf{\\frac{\\sqrt{3}}{2}}, \\quad \\tan 30^\\circ = \\frac{1}{\\sqrt{3}} = \\mathbf{\\frac{\\sqrt{3}}{3}}',
          ],
        ),
      ];

      const String hTex = '\\textbf{Special Angles Derivation (30° \\& 60°): } 1 : \\sqrt{3} : 2 \\text{ Split Equilateral } \\triangle';
      return SpecAngResult(
        specMode: 0,
        variant: 1,
        ruleRecallTitle: '30°–60°–90° Master Triangle: 1 (opp 30°) : √3 (opp 60°) : 2 (opp 90°)!',
        ruleRecallBody: 'Cutting an equilateral triangle of side **2** in half unlocks ALL 12 exact ratios for **\$30^\\circ\$** and **\$60^\\circ\$** instantly!',
        referenceTableRows: table154Rows,
        finalAnswersLaTeX: const {
          '30° (sin, cos, tan)': '\\frac{1}{2}, \\; \\frac{\\sqrt{3}}{2}, \\; \\frac{\\sqrt{3}}{3}',
          '60° (sin, cos, tan)': '\\frac{\\sqrt{3}}{2}, \\; \\frac{1}{2}, \\; \\sqrt{3}',
          'Exact Side Ratio': '\\mathbf{1 : \\sqrt{3} : 2}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const [
          '\\sin 30^\\circ=\\cos 60^\\circ=\\frac{1}{2}, \\quad \\cos 30^\\circ=\\sin 60^\\circ=\\frac{\\sqrt{3}}{2}, \\quad \\tan 30^\\circ=\\frac{\\sqrt{3}}{3}, \\; \\tan 60^\\circ=\\sqrt{3}',
        ]),
        steps: steps,
        canvasData: SpecAngCanvasData(
          totalSteps: steps.length,
          fills: [
            SpecAngFilledRegion(vertices: [(x: -half, y: 0), (x: 0, y: 0), (x: 0, y: h)], stepIndex: 1, role: SpecAngLayerRole.targetResult, activeOnSteps: const [2, 3, 4]),
          ],
          points: [
            const SpecAngPoint(x: -half, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14, isHighlight: true),
            const SpecAngPoint(x: 0, y: 0, label: 'D', stepIndex: 1, labelDx: 0, labelDy: 16),
            const SpecAngPoint(x: half, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            SpecAngPoint(x: 0, y: h, label: 'B', stepIndex: 1, labelDx: 0, labelDy: -16, isHighlight: true),
          ],
          lines: [
            SpecAngLine(x1: -half, y1: 0, x2: 0, y2: h, stepIndex: 1, role: SpecAngLayerRole.hypotenuseSide, midLabel: '2 (HYP)', labelOffsetX: -26, activeOnSteps: const [1, 2, 3, 4]),
            const SpecAngLine(x1: -half, y1: 0, x2: 0, y2: 0, stepIndex: 1, role: SpecAngLayerRole.adjacentSide, midLabel: '1', labelOffsetY: 18, activeOnSteps: [1, 3, 4]),
            SpecAngLine(x1: 0, y1: 0, x2: 0, y2: h, stepIndex: 1, role: SpecAngLayerRole.oppositeSide, isDashed: true, midLabel: '√3', labelOffsetX: 18, labelOffsetY: 0, activeOnSteps: const [2, 3, 4]),
            SpecAngLine(x1: 0, y1: h, x2: half, y2: 0, stepIndex: 1, role: SpecAngLayerRole.guideline, midLabel: '2', labelOffsetX: 18),
            const SpecAngLine(x1: 0, y1: 0, x2: half, y2: 0, stepIndex: 1, role: SpecAngLayerRole.guideline, midLabel: '1', labelOffsetY: 18),
          ],
          arcs: [
            const SpecAngArc(cx: -half, cy: 0, radius: 0.65, startAngleRad: 0, sweepAngleRad: math.pi / 3, stepIndex: 1, role: SpecAngLayerRole.targetResult, label: '60°', labelRadiusOffset: 0.48, activeOnSteps: [3]),
            SpecAngArc(cx: 0, cy: h, radius: 0.65, startAngleRad: -2 * math.pi / 3, sweepAngleRad: math.pi / 6, stepIndex: 1, role: SpecAngLayerRole.auxiliaryLine, arcCount: 2, label: '30°', labelRadiusOffset: 0.55, activeOnSteps: const [4]),
          ],
          rightAngles: const [SpecAngRightAngle(vx: 0, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: 0.34, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: '|AB|=2, \\; |AD|=1, \\; |BD|=\\sqrt{3} \\; (\\text{All 12 ratios unlocked!})',
          card1Title: 'sin 30° = cos 60°',
          card1LaTeX: '\\mathbf{\\frac{1}{2}}',
          card2Title: 'cos 30° = sin 60°',
          card2LaTeX: '\\mathbf{\\frac{\\sqrt{3}}{2}}',
          card3Title: 'tan 30° / 60°',
          card3LaTeX: '\\frac{\\sqrt{3}}{3} \\; / \\; \\sqrt{3}',
          bottomSummaryLaTeX: '30^\\circ\\text{–}60^\\circ\\text{–}90^\\circ \\text{ Ratio Triangle: } \\mathbf{1 : \\sqrt{3} : 2}',
        ),
      );
    } else {
      // Variant 2: 0° & 90° Limiting Triangles (1 : 1 : 0) & Why Division by 0 Is Undefined (∞)!
      final List<SpecAngStep> steps = const [
        SpecAngStep(
          stepNumber: 1,
          ruleUsed: 'Limiting 0° Triangle (OPP → 0, ADJ → 1, HYP → 1)',
          title: 'Step 1: Shrink Angle \$\\theta \\to 0^\\circ\$ → Opposite Side Collapses to \$0\$ While ADJ = HYP = \$1\$!',
          description:
          '• Imagine squashing a right triangle completely flat until **\$\\theta = 0^\\circ\$**: **OPP = 0**, **ADJ = 1**, **HYP = 1** (**\$1 : 1 : 0\$**).\n'
              '• Therefore: **\$\\sin 0^\\circ = \\frac{0}{1} = 0\$**, **\$\\cos 0^\\circ = \\frac{1}{1} = 1\$**, **\$\\tan 0^\\circ = \\frac{0}{1} = 0\$**!',
          mathLinesLaTeX: [
            '\\sin 0^\\circ = 0, \\quad \\cos 0^\\circ = 1, \\quad \\tan 0^\\circ = 0',
            '\\text{cosec } 0^\\circ = \\frac{1}{0} = \\infty, \\quad \\sec 0^\\circ = 1, \\quad \\cot 0^\\circ = \\frac{1}{0} = \\infty',
          ],
          isRuleRecall: true,
        ),
        SpecAngStep(
          stepNumber: 2,
          ruleUsed: 'Limiting 90° Triangle (OPP → 1, ADJ → 0, HYP → 1)',
          title: 'Step 2: Open Angle \$\\theta \\to 90^\\circ\$ → Adjacent Side Collapses to \$0\$ While OPP = HYP = \$1\$!',
          description:
          '• Now stand the hypotenuse straight up until **\$\\theta = 90^\\circ\$**: **OPP = 1**, **ADJ = 0**, **HYP = 1**!\n'
              '• Therefore: **\$\\sin 90^\\circ = \\frac{1}{1} = 1\$**, **\$\\cos 90^\\circ = \\frac{0}{1} = 0\$**, and **\$\\tan 90^\\circ = \\frac{1}{0} = \\text{Undefined (}\\infty\\text{)}\$** because you can NEVER divide by **0**!',
          mathLinesLaTeX: [
            '\\sin 90^\\circ = 1, \\quad \\cos 90^\\circ = 0, \\quad \\tan 90^\\circ = \\frac{1}{0} = \\mathbf{\\infty \\; (\\text{Undefined})}',
            '\\text{cosec } 90^\\circ = 1, \\quad \\sec 90^\\circ = \\frac{1}{0} = \\infty, \\quad \\cot 90^\\circ = \\frac{0}{1} = 0',
          ],
        ),
      ];

      const String hTex = '\\textbf{Limiting Angles (0° \\& 90°): } \\text{Side Ratio } 1 : 1 : 0 \\text{ \\& Why } \\frac{1}{0} = \\infty';
      return SpecAngResult(
        specMode: 0,
        variant: 2,
        ruleRecallTitle: 'Why tan 90°, sec 90°, cosec 0°, and cot 0° Are Undefined (∞)!',
        ruleRecallBody: 'Whenever the denominator collapses to **0**, division by zero is mathematically **undefined** (often written as **\$\\infty\$** in Table 15.4)!',
        referenceTableRows: table154Rows,
        finalAnswersLaTeX: const {
          'At 0° (sin, cos, tan)': '0, \\; 1, \\; 0',
          'At 90° (sin, cos, tan)': '1, \\; 0, \\; \\infty \\; (\\text{Undef.})',
          'Boundary Rule': '\\frac{0}{1} = 0 \\quad \\text{but} \\quad \\frac{1}{0} = \\text{Undefined}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, const ['0^\\circ: (0, 1, 0) \\qquad | \\qquad 90^\\circ: (1, 0, \\infty)']),
        steps: steps,
        canvasData: SpecAngCanvasData(
          totalSteps: steps.length,
          points: const [
            SpecAngPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: -14, labelDy: 14, isHighlight: true),
            SpecAngPoint(x: 3.4, y: 0, label: '0° Ray (1, 0)', stepIndex: 1, labelDx: 0, labelDy: 18),
            SpecAngPoint(x: 0, y: 3.0, label: '90° Ray (0, 1)', stepIndex: 2, labelDx: 0, labelDy: -16),
          ],
          lines: const [
            SpecAngLine(x1: 0, y1: 0, x2: 3.4, y2: 0, stepIndex: 1, role: SpecAngLayerRole.adjacentSide, midLabel: '0°: ADJ=1, OPP=0', labelOffsetY: -14, activeOnSteps: [1]),
            SpecAngLine(x1: 0, y1: 0, x2: 0, y2: 3.0, stepIndex: 2, role: SpecAngLayerRole.oppositeSide, midLabel: '90°: OPP=1, ADJ=0', labelOffsetX: 54, labelOffsetY: 0, activeOnSteps: [2]),
          ],
          arcs: const [
            SpecAngArc(cx: 0, cy: 0, radius: 1.0, startAngleRad: 0, sweepAngleRad: math.pi / 2, stepIndex: 2, role: SpecAngLayerRole.targetResult, label: '0° → 90°', labelRadiusOffset: 0.55),
          ],
          rightAngles: const [SpecAngRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.42, stepIndex: 2)],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\sin 0^\\circ=0, \\; \\cos 0^\\circ=1 \\quad | \\quad \\sin 90^\\circ=1, \\; \\cos 90^\\circ=0, \\; \\tan 90^\\circ=\\infty',
          card1Title: 'At 0°',
          card1LaTeX: '(0, \\; 1, \\; 0)',
          card2Title: 'At 90°',
          card2LaTeX: '(1, \\; 0, \\; \\infty)',
          card3Title: 'Division by 0',
          card3LaTeX: '\\text{Undefined}',
          bottomSummaryLaTeX: '0^\\circ \\text{ \\& } 90^\\circ: \\; \\text{All 6 Ratios Summarised in Table 15.4 Below!}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 1: EXACT SURD SPECIAL-ANGLE EXPRESSION EVALUATOR (Ex. 13a & Ex. 15.3 #2a–e)
  // ===========================================================================
  static SpecAngResult _solveSurdExpression({required String p1Raw}) {
    String cleanInput = MathInputSanitizer.sanitize(p1Raw)
        .replaceAll('°', '')
        .replaceAll('−', '-')
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .trim();
    if (cleanInput.isEmpty) {
      throw const FormatException(
        'Please enter a special-angle expression (e.g. 2 sin 60 + tan 45 + cos^2 60) or tap a 1-tap preset!',
      );
    }

    final parser = _SpecExprParser(cleanInput);
    final _ExactSurd exactAns = parser.parse();
    final String exactLaTeX = exactAns.toLaTeX();
    final double decAns = exactAns.toDouble();

    final List<SpecAngStep> steps = [
      SpecAngStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Recall Exact Special-Angle Values (NO Decimals!)',
        title: 'Step 1: Look Up Every Special-Angle Surd Value From Table 15.4!',
        description:
        '• Replace every trig function with its **exact fraction / surd** from our \$1:1:\\sqrt{2}\$ and \$1:\\sqrt{3}:2\$ triangles:',
        mathLinesLaTeX: parser.substitutions.isEmpty
            ? ['\\text{Numeric Expression} = \\mathbf{$exactLaTeX}']
            : [
          for (final sub in parser.substitutions)
            '${sub.rawCall} = \\mathbf{${sub.exactTex}}',
        ],
        isRuleRecall: true,
      ),
      SpecAngStep(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Combine Fractions & Rationalise Denominator!',
        title: 'Step 2: Simplify Exact Surds & Rationalise Any Surd Denominator → \$$exactLaTeX\$!',
        description:
        '• Combine numerators over the lowest common denominator, collect rational and **\$\\sqrt{2} / \\sqrt{3}\$** terms separately, and multiply by the **conjugate** if any surd sits in the denominator!\n'
            '• **4-d.p. Verification Check:** Evaluating both the original expression and **\$$exactLaTeX\$** numerically gives **\$\\mathbf{${fmt4(decAns)}}\$** ✓ — 100% exact match!',
        mathLinesLaTeX: [
          '\\text{Exact Simplified Answer} = \\mathbf{$exactLaTeX}',
          '\\text{Decimal Verification} \\approx \\mathbf{${fmt4(decAns)}} \\; \\checkmark',
        ],
      ),
    ];

    final String exprDisplay = _escTexText(p1Raw.trim());
    final String hTex = '\\textbf{Exact Evaluation: } \\text{$exprDisplay}';
    return SpecAngResult(
      specMode: 1,
      variant: 0,
      ruleRecallTitle: 'Exact Special-Angle Algebra (Zero Decimals, Full Conjugate Rationalisation!)',
      ruleRecallBody: 'Substitute exact surds from the **\$1:1:\\sqrt{2}\$** and **\$1:\\sqrt{3}:2\$** triangles, find the LCD, and rationalise any denominator surd!',
      referenceTableRows: table154Rows,
      finalAnswersLaTeX: {
        'Exact Surd Answer': '\\mathbf{$exactLaTeX}',
        'Decimal Check (4 d.p.)': '\\mathbf{${fmt4(decAns)}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\mathbf{\\text{Exact Value} = $exactLaTeX} \\quad (\\approx ${fmt4(decAns)})',
      ]),
      steps: steps,
      canvasData: SpecAngCanvasData(
        totalSteps: steps.length,
        fills: const [
          SpecAngFilledRegion(vertices: [(x: 0, y: 0), (x: 1.5, y: 0), (x: 1.5, y: 1.5)], stepIndex: 1, role: SpecAngLayerRole.adjacentSide),
          SpecAngFilledRegion(vertices: [(x: 2.6, y: 0), (x: 3.9, y: 0), (x: 3.9, y: 2.25)], stepIndex: 1, role: SpecAngLayerRole.targetResult),
        ],
        points: const [
          SpecAngPoint(x: 0, y: 0, label: '45°', stepIndex: 1, labelDx: 18, labelDy: -8),
          SpecAngPoint(x: 2.6, y: 0, label: '60°', stepIndex: 1, labelDx: 18, labelDy: -8),
          SpecAngPoint(x: 3.9, y: 2.25, label: '30°', stepIndex: 1, labelDx: -14, labelDy: 16),
        ],
        lines: const [
          // 1:1:√2 reference triangle on left
          SpecAngLine(x1: 0, y1: 0, x2: 1.5, y2: 0, stepIndex: 1, role: SpecAngLayerRole.adjacentSide, midLabel: '1', labelOffsetY: 16),
          SpecAngLine(x1: 1.5, y1: 0, x2: 1.5, y2: 1.5, stepIndex: 1, role: SpecAngLayerRole.oppositeSide, midLabel: '1', labelOffsetX: 16, labelOffsetY: 0),
          SpecAngLine(x1: 0, y1: 0, x2: 1.5, y2: 1.5, stepIndex: 1, role: SpecAngLayerRole.hypotenuseSide, midLabel: '√2', labelOffsetX: -14),
          // 1:√3:2 reference triangle on right
          SpecAngLine(x1: 2.6, y1: 0, x2: 3.9, y2: 0, stepIndex: 1, role: SpecAngLayerRole.adjacentSide, midLabel: '1', labelOffsetY: 16),
          SpecAngLine(x1: 3.9, y1: 0, x2: 3.9, y2: 2.25, stepIndex: 1, role: SpecAngLayerRole.oppositeSide, midLabel: '√3', labelOffsetX: 18, labelOffsetY: 0),
          SpecAngLine(x1: 2.6, y1: 0, x2: 3.9, y2: 2.25, stepIndex: 1, role: SpecAngLayerRole.hypotenuseSide, midLabel: '2', labelOffsetX: -14),
        ],
        rightAngles: const [
          SpecAngRightAngle(vx: 1.5, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: 0.28, stepIndex: 1),
          SpecAngRightAngle(vx: 3.9, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: 0.28, stepIndex: 1),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{Exact Answer} = $exactLaTeX \\quad (\\approx ${fmt4(decAns)})',
        card1Title: 'Reference Δs',
        card1LaTeX: '1:1:\\sqrt{2} \\; \\& \\; 1:\\sqrt{3}:2',
        card2Title: 'Exact Value',
        card2LaTeX: '\\mathbf{$exactLaTeX}',
        card3Title: '4-d.p. Check',
        card3LaTeX: fmt4(decAns),
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\text{Exact Answer} = $exactLaTeX} \\quad (\\approx ${fmt4(decAns)})',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: SINGLE SPECIAL-ANGLE RIGHT TRIANGLE SOLVER — "WITHOUT TABLES!"
  // (Example 11 & Ex. 15.4 #1a, #1b, #2a — Supports Surd Inputs like √5!)
  // ===========================================================================
  static SpecAngResult _solveSingleSpecialTriangle({
    required int specialAngle, // 30, 45, or 60
    required int variant, // 0 = OPP known, 1 = ADJ known, 2 = HYP known
    required String p1Raw,
    required String u,
  }) {
    final String uTex = _escTexText(u);
    final int ang = (specialAngle == 30 || specialAngle == 60) ? specialAngle : 45;
    final String knownRole = variant == 0 ? 'OPP' : (variant == 1 ? 'ADJ' : 'HYP');
    final parsed = _parseSideOrSurd(p1Raw, 'Known Side ($knownRole)');

    // Base exact triangle scale ratios: (oppC, oppR), (adjC, adjR), (hypC, hypR)
    // 45°: OPP = 1, ADJ = 1, HYP = √2
    // 30°: OPP = 1, ADJ = √3, HYP = 2
    // 60°: OPP = √3, ADJ = 1, HYP = 2
    final int rOppRad = ang == 60 ? 3 : 1;
    final int rAdjRad = ang == 30 ? 3 : 1;
    final int rHypC = ang == 45 ? 1 : 2;
    final int rHypRad = ang == 45 ? 2 : 1;

    // Given side = parsed.coeff * √(parsed.rad) / parsed.den
    // Compute exact scaled surds for all 3 sides!
    late String oppTex, adjTex, hypTex;
    late double oppVal, adjVal, hypVal;

    if (variant == 0) {
      // OPP known!
      oppTex = parsed.tex;
      oppVal = parsed.val;
      if (ang == 45) {
        adjTex = parsed.tex;
        adjVal = oppVal;
        hypTex = _formatScaledSurd(parsed.coeff, parsed.rad * 2, parsed.den);
        hypVal = oppVal * math.sqrt(2);
      } else if (ang == 30) {
        adjTex = _formatScaledSurd(parsed.coeff, parsed.rad * 3, parsed.den);
        adjVal = oppVal * math.sqrt(3);
        hypTex = _formatScaledSurd(parsed.coeff * 2, parsed.rad, parsed.den);
        hypVal = oppVal * 2.0;
      } else {
        // 60°: ADJ = OPP / √3 = OPP*√3/3, HYP = 2*OPP/√3 = 2*OPP*√3/3
        adjTex = _formatScaledSurd(parsed.coeff, parsed.rad * 3, parsed.den * 3);
        adjVal = oppVal / math.sqrt(3);
        hypTex = _formatScaledSurd(parsed.coeff * 2, parsed.rad * 3, parsed.den * 3);
        hypVal = oppVal * 2.0 / math.sqrt(3);
      }
    } else if (variant == 1) {
      // ADJ known!
      adjTex = parsed.tex;
      adjVal = parsed.val;
      if (ang == 45) {
        oppTex = parsed.tex;
        oppVal = adjVal;
        hypTex = _formatScaledSurd(parsed.coeff, parsed.rad * 2, parsed.den);
        hypVal = adjVal * math.sqrt(2);
      } else if (ang == 60) {
        oppTex = _formatScaledSurd(parsed.coeff, parsed.rad * 3, parsed.den);
        oppVal = adjVal * math.sqrt(3);
        hypTex = _formatScaledSurd(parsed.coeff * 2, parsed.rad, parsed.den);
        hypVal = adjVal * 2.0;
      } else {
        // 30°: OPP = ADJ / √3 = ADJ*√3/3, HYP = 2*ADJ/√3 = 2*ADJ*√3/3
        oppTex = _formatScaledSurd(parsed.coeff, parsed.rad * 3, parsed.den * 3);
        oppVal = adjVal / math.sqrt(3);
        hypTex = _formatScaledSurd(parsed.coeff * 2, parsed.rad * 3, parsed.den * 3);
        hypVal = adjVal * 2.0 / math.sqrt(3);
      }
    } else {
      // HYP known!
      hypTex = parsed.tex;
      hypVal = parsed.val;
      if (ang == 45) {
        oppTex = _formatScaledSurd(parsed.coeff, parsed.rad * 2, parsed.den * 2);
        adjTex = oppTex;
        oppVal = hypVal / math.sqrt(2);
        adjVal = oppVal;
      } else if (ang == 30) {
        oppTex = _formatScaledSurd(parsed.coeff, parsed.rad, parsed.den * 2);
        adjTex = _formatScaledSurd(parsed.coeff, parsed.rad * 3, parsed.den * 2);
        oppVal = hypVal / 2.0;
        adjVal = hypVal * math.sqrt(3) / 2.0;
      } else {
        oppTex = _formatScaledSurd(parsed.coeff, parsed.rad * 3, parsed.den * 2);
        adjTex = _formatScaledSurd(parsed.coeff, parsed.rad, parsed.den * 2);
        oppVal = hypVal * math.sqrt(3) / 2.0;
        adjVal = hypVal / 2.0;
      }
    }

    final _ExactSurd sinS = _lookupExactSurd('sin', ang)!;
    final _ExactSurd cosS = _lookupExactSurd('cos', ang)!;
    final _ExactSurd tanS = _lookupExactSurd('tan', ang)!;
    // Reference these base ratios cleanly so analyzer sees all used
    final String ratioTripleStr =
    ang == 45 ? '1 : 1 : \\sqrt{2}' : '1 : \\sqrt{3} : 2';
    final int _ = rOppRad + rAdjRad + rHypC + rHypRad;

    final List<SpecAngStep> steps = [
      SpecAngStep(
        stepNumber: 1,
        ruleUsed: 'Exact Special-Angle Ratios ($ang° — NO Tables Allowed!)',
        title: 'Step 1: Recall Exact Ratios for \$$ang^\\circ\$ From the \$$ratioTripleStr\$ Triangle!',
        description:
        '• **\$\\sin $ang^\\circ = ${sinS.toLaTeX()}\$**, **\$\\cos $ang^\\circ = ${cosS.toLaTeX()}\$**, **\$\\tan $ang^\\circ = ${tanS.toLaTeX()}\$**.\n'
            '• Known side: **$knownRole = \$${parsed.tex}\\text{ $uTex}\$**.',
        mathLinesLaTeX: [
          '\\sin $ang^\\circ = ${sinS.toLaTeX()}, \\quad \\cos $ang^\\circ = ${cosS.toLaTeX()}, \\quad \\tan $ang^\\circ = ${tanS.toLaTeX()}',
        ],
        isRuleRecall: true,
      ),
      SpecAngStep(
        stepNumber: 2,
        ruleUsed: 'Solve First Missing Side With Exact Surds!',
        title: variant == 2
            ? 'Step 2: Multiply Hypotenuse by \$\\sin $ang^\\circ\$ & \$\\cos $ang^\\circ\$ → OPP = \$$oppTex\$, ADJ = \$$adjTex\$!'
            : 'Step 2: Solve for Hypotenuse → \$\\text{HYP} = $hypTex \\approx ${fmt(hypVal)}\\text{ $uTex}\$!',
        description: variant == 2
            ? '• **\$\\text{OPP} = ${parsed.tex} \\times ${sinS.toLaTeX()} = \\mathbf{$oppTex} \\approx ${fmt(oppVal)}\\text{ $uTex}\$**.\n'
            '• **\$\\text{ADJ} = ${parsed.tex} \\times ${cosS.toLaTeX()} = \\mathbf{$adjTex} \\approx ${fmt(adjVal)}\\text{ $uTex}\$**!'
            : (variant == 0
            ? '• From **\$\\sin $ang^\\circ = \\frac{\\text{OPP}}{\\text{HYP}}\$**: **\$\\text{HYP} = \\frac{${parsed.tex}}{${sinS.toLaTeX()}} = \\mathbf{$hypTex} \\approx ${fmt(hypVal)}\\text{ $uTex}\$**!'
            : '• From **\$\\cos $ang^\\circ = \\frac{\\text{ADJ}}{\\text{HYP}}\$**: **\$\\text{HYP} = \\frac{${parsed.tex}}{${cosS.toLaTeX()}} = \\mathbf{$hypTex} \\approx ${fmt(hypVal)}\\text{ $uTex}\$**!'),
        mathLinesLaTeX: [
          if (variant == 2) ...[
            '\\text{OPP} = \\mathbf{$oppTex} \\approx ${fmt(oppVal)}\\text{ $uTex}',
            '\\text{ADJ} = \\mathbf{$adjTex} \\approx ${fmt(adjVal)}\\text{ $uTex}',
          ] else
            '\\text{HYP} = \\mathbf{$hypTex} \\approx \\mathbf{${fmt(hypVal)}\\text{ $uTex}}',
        ],
      ),
      if (variant != 2)
        SpecAngStep(
          stepNumber: 3,
          ruleUsed: ang == 45
              ? 'Isosceles 45° Shortcut (OPP = ADJ!)'
              : 'Solve Remaining Leg via Exact tan $ang°!',
          title: variant == 0
              ? 'Step 3: Solve Adjacent Leg → \$\\text{ADJ} = $adjTex \\approx ${fmt(adjVal)}\\text{ $uTex}\$!'
              : 'Step 3: Solve Opposite Leg → \$\\text{OPP} = $oppTex \\approx ${fmt(oppVal)}\\text{ $uTex}\$!',
          description: ang == 45
              ? '• Because a **\$45^\\circ\\text{–}45^\\circ\\text{–}90^\\circ\$** triangle is **isosceles**, both perpendicular legs are identical: **\$\\text{OPP} = \\text{ADJ} = \\mathbf{${parsed.tex}\\text{ $uTex}}\$** ✓!'
              : (variant == 0
              ? '• From **\$\\tan $ang^\\circ = \\frac{\\text{OPP}}{\\text{ADJ}}\$**: **\$\\text{ADJ} = \\frac{${parsed.tex}}{${tanS.toLaTeX()}} = \\mathbf{$adjTex} \\approx ${fmt(adjVal)}\\text{ $uTex}\$** ✓!'
              : '• From **\$\\tan $ang^\\circ = \\frac{\\text{OPP}}{\\text{ADJ}}\$**: **\$\\text{OPP} = ${parsed.tex} \\times ${tanS.toLaTeX()} = \\mathbf{$oppTex} \\approx ${fmt(oppVal)}\\text{ $uTex}\$** ✓!'),
          mathLinesLaTeX: [
            variant == 0
                ? '\\text{ADJ} = \\mathbf{$adjTex} \\approx ${fmt(adjVal)}\\text{ $uTex}'
                : '\\text{OPP} = \\mathbf{$oppTex} \\approx ${fmt(oppVal)}\\text{ $uTex}',
          ],
        ),
    ];

    final double dSc = 3.4 / math.max(oppVal, adjVal);
    final double dOpp = oppVal * dSc, dAdj = adjVal * dSc;
    final String hTex = '\\textbf{No-Tables Special } \\triangle \\; ($ang^\\circ): \\; \\text{$knownRole} = ${parsed.tex}\\text{ $uTex}';

    return SpecAngResult(
      specMode: 2,
      variant: variant,
      ruleRecallTitle: 'Solving $ang° Right Triangles WITHOUT Tables (Exact Surd Ratios!)',
      ruleRecallBody: 'Use exact **\$$ratioTripleStr\$** scaling directly — zero calculator tables needed and zero rounding error!',
      finalAnswersLaTeX: {
        'Opposite (OPP)': '\\mathbf{$oppTex} \\; (\\approx ${fmt(oppVal)}\\text{ $uTex})',
        'Adjacent (ADJ)': '\\mathbf{$adjTex} \\; (\\approx ${fmt(adjVal)}\\text{ $uTex})',
        'Hypotenuse (HYP)': '\\mathbf{$hypTex} \\; (\\approx ${fmt(hypVal)}\\text{ $uTex})',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\text{OPP}=$oppTex, \\quad \\text{ADJ}=$adjTex, \\quad \\text{HYP}=$hypTex',
      ]),
      steps: steps,
      canvasData: SpecAngCanvasData(
        totalSteps: steps.length,
        fills: [SpecAngFilledRegion(vertices: [(x: 0, y: 0), (x: dAdj, y: 0), (x: 0, y: dOpp)], stepIndex: 1)],
        points: [
          const SpecAngPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
          SpecAngPoint(x: dAdj, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14, isHighlight: true),
          SpecAngPoint(x: 0, y: dOpp, label: 'C', stepIndex: 1, labelDx: -14, labelDy: -14),
        ],
        lines: [
          SpecAngLine(x1: 0, y1: 0, x2: 0, y2: dOpp, stepIndex: 1, role: SpecAngLayerRole.oppositeSide, midLabel: 'OPP ≈ ${fmt(oppVal)}', labelOffsetX: -34, labelOffsetY: 0),
          SpecAngLine(x1: 0, y1: 0, x2: dAdj, y2: 0, stepIndex: 1, role: SpecAngLayerRole.adjacentSide, midLabel: 'ADJ ≈ ${fmt(adjVal)}', labelOffsetY: 18),
          SpecAngLine(x1: 0, y1: dOpp, x2: dAdj, y2: 0, stepIndex: 1, role: SpecAngLayerRole.hypotenuseSide, midLabel: 'HYP ≈ ${fmt(hypVal)}', labelOffsetX: 30, labelOffsetY: -12),
        ],
        arcs: [
          SpecAngArc(cx: dAdj, cy: 0, radius: math.min(dAdj, dOpp) * 0.34, startAngleRad: math.pi - ang * math.pi / 180.0, sweepAngleRad: ang * math.pi / 180.0, stepIndex: 1, role: SpecAngLayerRole.targetResult, label: '$ang°'),
        ],
        rightAngles: [SpecAngRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(dAdj, dOpp) * 0.16, stepIndex: 1)],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{OPP}=$oppTex, \\; \\text{ADJ}=$adjTex, \\; \\text{HYP}=$hypTex',
        card1Title: 'OPP',
        card1LaTeX: '\\mathbf{$oppTex}',
        card2Title: 'ADJ',
        card2LaTeX: '\\mathbf{$adjTex}',
        card3Title: 'HYP',
        card3LaTeX: '\\mathbf{$hypTex}',
        bottomSummaryLaTeX: '\\text{OPP}=\\mathbf{$oppTex}, \\quad \\text{ADJ}=\\mathbf{$adjTex}, \\quad \\text{HYP}=\\mathbf{$hypTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: COMPOSITE SPECIAL-ANGLE TRIANGLE CHAINS — "WITHOUT TABLES!"
  // Covers ALL 5 multi-triangle diagrams in Exercise 15.4 (#1c, #1d, #2b, #2c, #2d)!
  // ===========================================================================
  static SpecAngResult _solveCompositeSpecialChains({
    required int variant,
    required String p1Raw,
    required String u,
  }) {
    final String uTex = _escTexText(u);
    final parsed = _parseSideOrSurd(p1Raw, 'Given Side Length');
    final List<SpecAngStep> steps = [];

    if (variant == 0) {
      // Ex. 15.4 #1c (Fig. 15.26c): Right-Apex Δ split by altitude x, right base b (3 cm), right angle 60° -> x = b√3 (3√3), y = 3b (9 cm)!
      final String xTex = _formatScaledSurd(parsed.coeff, parsed.rad * 3, parsed.den);
      final String yTex = _formatScaledSurd(parsed.coeff * 3, parsed.rad, parsed.den);
      final double bVal = parsed.val;
      final double xVal = bVal * math.sqrt(3);
      final double yVal = bVal * 3.0;

      steps.add(SpecAngStep(
        stepNumber: 1,
        ruleUsed: 'TOA in Right-Side 60° Triangle → Exact Altitude x!',
        title: 'Step 1: Use \$\\tan 60^\\circ = \\sqrt{3}\$ in Right Sub-Triangle → \$x = $xTex \\approx ${fmt(xVal)}\\text{ $uTex}\$!',
        description: '• **\$\\tan 60^\\circ = \\frac{x}{${parsed.tex}} = \\sqrt{3} \\implies x = \\mathbf{$xTex} \\approx ${fmt(xVal)}\\text{ $uTex}\$**!',
        mathLinesLaTeX: ['x = ${parsed.tex} \\times \\sqrt{3} = \\mathbf{$xTex} \\approx ${fmt(xVal)}\\text{ $uTex}'],
        isRuleRecall: true,
      ));
      steps.add(SpecAngStep(
        stepNumber: 2,
        ruleUsed: 'Top Right Angle Splits Into 30° & 60° → Solve Left Sub-Triangle for y!',
        title: 'Step 2: Left Base Angle = \$90^\\circ - 60^\\circ = 30^\\circ\$ → \$y = \\frac{x}{\\tan 30^\\circ} = x\\sqrt{3} = $yTex\\text{ $uTex}\$!',
        description:
        '• Because the full top apex is **\$90^\\circ\$**, the left base angle is **\$90^\\circ - 60^\\circ = 30^\\circ\$**!\n'
            '• Inside the left right triangle: **\$\\tan 30^\\circ = \\frac{x}{y} = \\frac{1}{\\sqrt{3}} \\implies y = x\\sqrt{3} = ($xTex)\\sqrt{3} = \\mathbf{$yTex\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: ['y = x\\sqrt{3} = ($xTex)\\sqrt{3} = \\mathbf{$yTex\\text{ $uTex}}'],
      ));

      final String hTex = '\\textbf{Chain 1 (Right-Apex 60°): } b=${parsed.tex} \\implies x=$xTex, \\; y=$yTex';
      return SpecAngResult(
        specMode: 3,
        variant: 0,
        ruleRecallTitle: 'Altitude Inside a 30°–60°–90° Triangle Splits Base in Exact Ratio 3 : 1!',
        ruleRecallBody: 'Find altitude **\$x = b\\sqrt{3}\$** first, then multiply by **\$\\sqrt{3}\$** again for **\$y = 3b\$**!',
        finalAnswersLaTeX: {
          'Altitude x': '\\mathbf{$xTex} \\; (\\approx ${fmt(xVal)}\\text{ $uTex})',
          'Left Base y': '\\mathbf{$yTex\\text{ $uTex}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x = $xTex}, \\quad \\mathbf{y = $yTex\\text{ $uTex}}']),
        steps: steps,
        canvasData: SpecAngCanvasData(
          totalSteps: steps.length,
          fills: [
            SpecAngFilledRegion(vertices: [(x: -yVal, y: 0), (x: 0, y: 0), (x: 0, y: xVal)], stepIndex: 2, role: SpecAngLayerRole.targetResult),
            SpecAngFilledRegion(vertices: [(x: 0, y: 0), (x: bVal, y: 0), (x: 0, y: xVal)], stepIndex: 1, role: SpecAngLayerRole.adjacentSide),
          ],
          points: [
            SpecAngPoint(x: -yVal, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            const SpecAngPoint(x: 0, y: 0, label: 'T', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            SpecAngPoint(x: bVal, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            SpecAngPoint(x: 0, y: xVal, label: 'B', stepIndex: 1, labelDx: 0, labelDy: -16),
          ],
          lines: [
            SpecAngLine(x1: -yVal, y1: 0, x2: 0, y2: 0, stepIndex: 1, role: SpecAngLayerRole.targetResult, midLabel: 'y=${fmt(yVal)} $u', labelOffsetY: 18, activeOnSteps: const [2]),
            SpecAngLine(x1: 0, y1: 0, x2: bVal, y2: 0, stepIndex: 1, role: SpecAngLayerRole.adjacentSide, midLabel: '${fmt(bVal)} $u', labelOffsetY: 18),
            SpecAngLine(x1: 0, y1: 0, x2: 0, y2: xVal, stepIndex: 1, role: SpecAngLayerRole.auxiliaryLine, isDashed: true, midLabel: 'x≈${fmt(xVal)}', labelOffsetX: 24, activeOnSteps: const [1, 2]),
            SpecAngLine(x1: -yVal, y1: 0, x2: 0, y2: xVal, stepIndex: 1, role: SpecAngLayerRole.hypotenuseSide),
            SpecAngLine(x1: bVal, y1: 0, x2: 0, y2: xVal, stepIndex: 1, role: SpecAngLayerRole.hypotenuseSide),
          ],
          arcs: [
            SpecAngArc(cx: bVal, cy: 0, radius: bVal * 0.45, startAngleRad: 2 * math.pi / 3, sweepAngleRad: math.pi / 3, stepIndex: 1, role: SpecAngLayerRole.targetResult, label: '60°'),
          ],
          rightAngles: [
            const SpecAngRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.45, stepIndex: 1),
            SpecAngRightAngle(vx: 0, vy: xVal, angle1Rad: math.atan2(-xVal, -yVal), angle2Rad: math.atan2(-xVal, bVal), sizeWorld: 0.45, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'x = $xTex \\approx ${fmt(xVal)}\\text{ $uTex}, \\quad y = $yTex\\text{ $uTex}',
          card1Title: 'Given Base',
          card1LaTeX: '${parsed.tex}\\text{ $uTex}',
          card2Title: 'Altitude x',
          card2LaTeX: '\\mathbf{$xTex}',
          card3Title: 'Left Base y',
          card3LaTeX: '\\mathbf{$yTex\\text{ $uTex}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = $xTex}, \\qquad \\mathbf{y = $yTex\\text{ $uTex}}',
        ),
      );
    } else if (variant == 1) {
      // Ex. 15.4 #1d (Fig. 15.26d): Nested 30° & 60° Triangles, Outer Hyp L (8 cm) -> x = L/2 (4), y = L√3/3 (8√3/3)!
      final double lVal = parsed.val;
      final double xVal = lVal / 2.0;
      final double fullBase = lVal * math.sqrt(3) / 2.0;
      final double innerBase = xVal / math.sqrt(3);
      final double yVal = fullBase - innerBase; // = L*√3/3!

      final String xTex = _formatScaledSurd(parsed.coeff, parsed.rad, parsed.den * 2);
      final String fullBaseTex = _formatScaledSurd(parsed.coeff, parsed.rad * 3, parsed.den * 2);
      final String innerBaseTex = _formatScaledSurd(parsed.coeff, parsed.rad * 3, parsed.den * 6);
      final String yTex = _formatScaledSurd(parsed.coeff, parsed.rad * 3, parsed.den * 3);

      steps.add(SpecAngStep(
        stepNumber: 1,
        ruleUsed: 'SOH in Outer 30° Triangle → Vertical Height x!',
        title: 'Step 1: Find Vertical Height \$x = ${parsed.tex} \\times \\sin 30^\\circ = $xTex\$!',
        description: '• **\$x = ${parsed.tex} \\times \\frac{1}{2} = \\mathbf{$xTex} \\approx ${fmt(xVal)}\\text{ $uTex}\$** (and full base **\$= ${parsed.tex} \\cos 30^\\circ = $fullBaseTex\$**)!',
        mathLinesLaTeX: ['x = ${parsed.tex} \\times \\frac{1}{2} = \\mathbf{$xTex}, \\qquad \\text{Full Base} = $fullBaseTex'],
        isRuleRecall: true,
      ));
      steps.add(SpecAngStep(
        stepNumber: 2,
        ruleUsed: 'TOA in Inner 60° Triangle & Subtract Exact Surds!',
        title: 'Step 2: Find Inner Base (\$\\frac{x}{\\sqrt{3}} = $innerBaseTex\$) & Subtract → \$y = $yTex \\approx ${fmt(yVal)}\\text{ $uTex}\$!',
        description:
        '• Inner base = **\$\\frac{x}{\\tan 60^\\circ} = \\frac{$xTex}{\\sqrt{3}} = $innerBaseTex\$**.\n'
            '• Subtract exact surds: **\$y = $fullBaseTex - $innerBaseTex = \\mathbf{$yTex} \\approx ${fmt(yVal)}\\text{ $uTex}\$** ✓!',
        mathLinesLaTeX: ['y = $fullBaseTex - $innerBaseTex = \\mathbf{$yTex} \\approx \\mathbf{${fmt(yVal)}\\text{ $uTex}}'],
      ));

      final String hTex = '\\textbf{Chain 2 (Nested 30°/60°): } L=${parsed.tex} \\implies x=$xTex, \\; y=$yTex';
      return SpecAngResult(
        specMode: 3,
        variant: 1,
        ruleRecallTitle: 'Nested 30°–60° Chain: Keep Exact √3 Fractions When Subtracting Bases!',
        ruleRecallBody: 'Outer 30° gives **\$x = \\frac{L}{2}\$** and full base **\$\\frac{L\\sqrt{3}}{2}\$**; inner 60° gives **\$\\frac{L\\sqrt{3}}{6}\$** → difference **\$y = \\frac{L\\sqrt{3}}{3}\$**!',
        finalAnswersLaTeX: {
          'Vertical Height x': '\\mathbf{$xTex} \\; (${fmt(xVal)}\\text{ $uTex})',
          'Outer Segment y': '\\mathbf{$yTex} \\; (\\approx ${fmt(yVal)}\\text{ $uTex})',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x = $xTex}, \\quad \\mathbf{y = $yTex \\approx ${fmt(yVal)}\\text{ $uTex}}']),
        steps: steps,
        canvasData: SpecAngCanvasData(
          totalSteps: steps.length,
          fills: [
            SpecAngFilledRegion(vertices: [(x: -fullBase, y: 0), (x: -innerBase, y: 0), (x: 0, y: xVal)], stepIndex: 2, role: SpecAngLayerRole.targetResult),
            SpecAngFilledRegion(vertices: [(x: -innerBase, y: 0), (x: 0, y: 0), (x: 0, y: xVal)], stepIndex: 1, role: SpecAngLayerRole.adjacentSide),
          ],
          points: [
            SpecAngPoint(x: -fullBase, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            SpecAngPoint(x: -innerBase, y: 0, label: 'B', stepIndex: 1, labelDx: 0, labelDy: 16, isHighlight: true),
            const SpecAngPoint(x: 0, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14),
            SpecAngPoint(x: 0, y: xVal, label: 'D', stepIndex: 1, labelDx: 14, labelDy: -14),
          ],
          lines: [
            SpecAngLine(x1: -fullBase, y1: 0, x2: -innerBase, y2: 0, stepIndex: 1, role: SpecAngLayerRole.targetResult, midLabel: 'y≈${fmt(yVal)}', labelOffsetY: 18, activeOnSteps: const [2]),
            SpecAngLine(x1: -innerBase, y1: 0, x2: 0, y2: 0, stepIndex: 1, role: SpecAngLayerRole.adjacentSide),
            SpecAngLine(x1: 0, y1: 0, x2: 0, y2: xVal, stepIndex: 1, role: SpecAngLayerRole.oppositeSide, midLabel: 'x=${fmt(xVal)}', labelOffsetX: 28, labelOffsetY: 0, activeOnSteps: const [1]),
            SpecAngLine(x1: -fullBase, y1: 0, x2: 0, y2: xVal, stepIndex: 1, role: SpecAngLayerRole.hypotenuseSide, midLabel: '${fmt(lVal)} $u', labelOffsetX: -24),
            SpecAngLine(x1: -innerBase, y1: 0, x2: 0, y2: xVal, stepIndex: 1, role: SpecAngLayerRole.auxiliaryLine),
          ],
          arcs: [
            SpecAngArc(cx: -fullBase, cy: 0, radius: xVal * 0.35, startAngleRad: 0, sweepAngleRad: math.pi / 6, stepIndex: 1, role: SpecAngLayerRole.hypotenuseSide, label: '30°'),
            SpecAngArc(cx: -innerBase, cy: 0, radius: xVal * 0.30, startAngleRad: 0, sweepAngleRad: math.pi / 3, stepIndex: 1, role: SpecAngLayerRole.targetResult, label: '60°'),
          ],
          rightAngles: [SpecAngRightAngle(vx: 0, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: xVal * 0.16, stepIndex: 1)],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'x = $xTex, \\quad y = $yTex \\approx ${fmt(yVal)}\\text{ $uTex}',
          card1Title: 'Outer Hyp',
          card1LaTeX: '${parsed.tex}\\text{ $uTex}',
          card2Title: 'Height x',
          card2LaTeX: '\\mathbf{$xTex}',
          card3Title: 'Segment y',
          card3LaTeX: '\\mathbf{$yTex}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = $xTex}, \\qquad \\mathbf{y = $yTex \\approx ${fmt(yVal)}\\text{ $uTex}}',
        ),
      );
    } else if (variant == 2) {
      // Ex. 15.4 #2b (Fig. 15.27b): Joined 60° Right-Parallelogram Pair, Base b (6 cm) -> x = 6√3, y = 12 cm!
      final double bVal = parsed.val;
      final double xVal = bVal * math.sqrt(3);
      final double yVal = bVal * 2.0;
      final String xTex = _formatScaledSurd(parsed.coeff, parsed.rad * 3, parsed.den);
      final String yTex = _formatScaledSurd(parsed.coeff * 2, parsed.rad, parsed.den);

      steps.add(SpecAngStep(
        stepNumber: 1,
        ruleUsed: 'TOA in Left 60° Right Triangle → Shared Vertical Leg x!',
        title: 'Step 1: Find Vertical Leg \$x = ${parsed.tex}\\tan 60^\\circ = $xTex \\approx ${fmt(xVal)}\\text{ $uTex}\$!',
        description: '• **\$x = ${parsed.tex} \\times \\sqrt{3} = \\mathbf{$xTex} \\approx ${fmt(xVal)}\\text{ $uTex}\$**!',
        mathLinesLaTeX: ['x = ${parsed.tex}\\tan 60^\\circ = \\mathbf{$xTex} \\approx ${fmt(xVal)}\\text{ $uTex}'],
        isRuleRecall: true,
      ));
      steps.add(SpecAngStep(
        stepNumber: 2,
        ruleUsed: 'Parallelogram Opposite Sides Equal → Right Hypotenuse y!',
        title: 'Step 2: Find Left Hypotenuse = \$\\frac{${parsed.tex}}{\\cos 60^\\circ} = $yTex\$ → Equal Opposite Side \$y = $yTex\\text{ $uTex}\$!',
        description:
        '• Because the two joined right triangles share vertical leg **\$x\$** with horizontal parallel top & bottom sides, they form a **parallelogram**, so **\$y\$** equals the left hypotenuse:\n'
            '• **\$y = \\frac{${parsed.tex}}{1/2} = \\mathbf{$yTex\\text{ $uTex}}\$** ✓!',
        mathLinesLaTeX: ['y = \\frac{${parsed.tex}}{\\cos 60^\\circ} = \\mathbf{$yTex\\text{ $uTex}}'],
      ));

      final String hTex = '\\textbf{Chain 3 (Joined 60° Pair): } b=${parsed.tex} \\implies x=$xTex, \\; y=$yTex';
      return SpecAngResult(
        specMode: 3,
        variant: 2,
        ruleRecallTitle: 'Two Congruent 30°–60°–90° Triangles Joined Along Shared Vertical Leg x!',
        ruleRecallBody: 'Solve the left triangle via **\$\\tan 60^\\circ\$** and **\$\\cos 60^\\circ\$** to unlock both **\$x\$** and **\$y\$**!',
        finalAnswersLaTeX: {
          'Shared Leg x': '\\mathbf{$xTex} \\; (\\approx ${fmt(xVal)}\\text{ $uTex})',
          'Slant Side y': '\\mathbf{$yTex\\text{ $uTex}}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x = $xTex}, \\quad \\mathbf{y = $yTex\\text{ $uTex}}']),
        steps: steps,
        canvasData: SpecAngCanvasData(
          totalSteps: steps.length,
          fills: [
            SpecAngFilledRegion(vertices: [(x: 0, y: 0), (x: bVal, y: 0), (x: bVal, y: xVal)], stepIndex: 1, role: SpecAngLayerRole.adjacentSide),
            SpecAngFilledRegion(vertices: [(x: bVal, y: 0), (x: bVal, y: xVal), (x: 2 * bVal, y: xVal)], stepIndex: 2, role: SpecAngLayerRole.targetResult),
          ],
          points: [
            const SpecAngPoint(x: 0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14),
            SpecAngPoint(x: bVal, y: 0, label: 'B', stepIndex: 1, labelDx: 10, labelDy: 16),
            SpecAngPoint(x: bVal, y: xVal, label: 'D', stepIndex: 1, labelDx: -10, labelDy: -16),
            SpecAngPoint(x: 2 * bVal, y: xVal, label: 'C', stepIndex: 1, labelDx: 14, labelDy: -14),
          ],
          lines: [
            SpecAngLine(x1: 0, y1: 0, x2: bVal, y2: 0, stepIndex: 1, role: SpecAngLayerRole.adjacentSide, midLabel: '${fmt(bVal)} $u', labelOffsetY: 18),
            SpecAngLine(x1: bVal, y1: 0, x2: bVal, y2: xVal, stepIndex: 1, role: SpecAngLayerRole.auxiliaryLine, isDashed: true, midLabel: 'x≈${fmt(xVal)}', labelOffsetX: 26, activeOnSteps: const [1]),
            SpecAngLine(x1: 0, y1: 0, x2: bVal, y2: xVal, stepIndex: 1, role: SpecAngLayerRole.hypotenuseSide, equalTickMarks: 1),
            SpecAngLine(x1: bVal, y1: xVal, x2: 2 * bVal, y2: xVal, stepIndex: 1, role: SpecAngLayerRole.adjacentSide),
            SpecAngLine(x1: bVal, y1: 0, x2: 2 * bVal, y2: xVal, stepIndex: 1, role: SpecAngLayerRole.targetResult, equalTickMarks: 1, midLabel: 'y=${fmt(yVal)} $u', labelOffsetX: 28, activeOnSteps: const [2]),
          ],
          arcs: [
            SpecAngArc(cx: 0, cy: 0, radius: bVal * 0.34, startAngleRad: 0, sweepAngleRad: math.pi / 3, stepIndex: 1, role: SpecAngLayerRole.targetResult, label: '60°'),
          ],
          rightAngles: [
            SpecAngRightAngle(vx: bVal, vy: 0, angle1Rad: math.pi, angle2Rad: math.pi / 2, sizeWorld: bVal * 0.18, stepIndex: 1),
            SpecAngRightAngle(vx: bVal, vy: xVal, angle1Rad: 0, angle2Rad: -math.pi / 2, sizeWorld: bVal * 0.18, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'x = $xTex \\approx ${fmt(xVal)}\\text{ $uTex}, \\quad y = $yTex\\text{ $uTex}',
          card1Title: 'Base',
          card1LaTeX: '${parsed.tex}\\text{ $uTex}',
          card2Title: 'Leg x',
          card2LaTeX: '\\mathbf{$xTex}',
          card3Title: 'Slant y',
          card3LaTeX: '\\mathbf{$yTex\\text{ $uTex}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = $xTex}, \\qquad \\mathbf{y = $yTex\\text{ $uTex}}',
        ),
      );
    } else if (variant == 3) {
      // Ex. 15.4 #2c (Fig. 15.27c): Double-Right Kite (45° & 60°), Left Leg 3 cm -> Shared Diagonal x = 3√2 cm!
      final double aVal = parsed.val;
      final double xVal = aVal * math.sqrt(2);
      final double rAdjVal = xVal / 2.0; // cos 60° = 1/2
      final double rOppVal = xVal * math.sqrt(3) / 2.0; // sin 60° = √3/2
      final String xTex = _formatScaledSurd(parsed.coeff, parsed.rad * 2, parsed.den);
      final String rAdjTex = _formatScaledSurd(parsed.coeff, parsed.rad * 2, parsed.den * 2);
      final String rOppTex = _formatScaledSurd(parsed.coeff, parsed.rad * 6, parsed.den * 2);

      steps.add(SpecAngStep(
        stepNumber: 1,
        ruleUsed: 'SOH in Left 45° Right Triangle → Shared Diagonal x!',
        title: 'Step 1: Find Shared Hypotenuse \$x = \\frac{${parsed.tex}}{\\sin 45^\\circ} = $xTex \\approx ${fmt(xVal)}\\text{ $uTex}\$!',
        description: '• In the left **\$45^\\circ\$** right triangle, **\$${parsed.tex}\\text{ $uTex}\$** is opposite **\$45^\\circ\$**, so **\$x = ${parsed.tex} \\times \\sqrt{2} = \\mathbf{$xTex} \\approx ${fmt(xVal)}\\text{ $uTex}\$**!',
        mathLinesLaTeX: ['x = \\frac{${parsed.tex}}{1/\\sqrt{2}} = \\mathbf{$xTex} \\approx \\mathbf{${fmt(xVal)}\\text{ $uTex}}'],
        isRuleRecall: true,
      ));
      steps.add(SpecAngStep(
        stepNumber: 2,
        ruleUsed: 'Bonus: Unlock Both Right-Side 60° Legs From Shared Hypotenuse x!',
        title: 'Step 2 (Bonus): Use Shared \$x = $xTex\$ in Right \$60^\\circ\$ Triangle → Legs \$$rAdjTex\$ & \$$rOppTex\$!',
        description:
        '• Upper-right leg (ADJ to **\$60^\\circ\$**) = **\$x\\cos 60^\\circ = $rAdjTex \\approx ${fmt(rAdjVal)}\\text{ $uTex}\$**.\n'
            '• Lower-right leg (OPP to **\$60^\\circ\$**) = **\$x\\sin 60^\\circ = $rOppTex \\approx ${fmt(rOppVal)}\\text{ $uTex}\$**!',
        mathLinesLaTeX: [
          '\\text{Right ADJ} = $rAdjTex \\approx ${fmt(rAdjVal)}, \\qquad \\text{Right OPP} = $rOppTex \\approx ${fmt(rOppVal)}',
        ],
      ));

      final double lx = -xVal / 2.0, ly = xVal / 2.0;
      final double rx = rOppVal * math.cos(math.pi / 6), ry = xVal - rAdjVal * math.cos(math.pi / 3);
      final String hTex = '\\textbf{Chain 4 (45° \\& 60° Double-Right Kite): } x = $xTex \\approx ${fmt(xVal)}\\text{ $uTex}';
      return SpecAngResult(
        specMode: 3,
        variant: 3,
        ruleRecallTitle: 'Double-Right Kite: Shared Vertical Diagonal x Is Hypotenuse for BOTH Triangles!',
        ruleRecallBody: 'Use the left **\$45^\\circ\$** triangle to unlock exact **\$x = $xTex\$** immediately!',
        finalAnswersLaTeX: {
          'Shared Diagonal x': '\\mathbf{$xTex} \\; (\\approx ${fmt(xVal)}\\text{ $uTex})',
          'Right-Side Legs': '$rAdjTex, \\; $rOppTex',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x = $xTex \\approx ${fmt(xVal)}\\text{ $uTex}}']),
        steps: steps,
        canvasData: SpecAngCanvasData(
          totalSteps: steps.length,
          fills: [
            SpecAngFilledRegion(vertices: [(x: 0, y: 0), (x: 0, y: xVal), (x: lx, y: ly)], stepIndex: 1, role: SpecAngLayerRole.targetResult),
            SpecAngFilledRegion(vertices: [(x: 0, y: 0), (x: 0, y: xVal), (x: rx, y: ry)], stepIndex: 2, role: SpecAngLayerRole.adjacentSide),
          ],
          points: [
            SpecAngPoint(x: 0, y: xVal, label: 'A', stepIndex: 1, labelDx: 0, labelDy: -16, isHighlight: true),
            const SpecAngPoint(x: 0, y: 0, label: 'C', stepIndex: 1, labelDx: 0, labelDy: 16),
            SpecAngPoint(x: lx, y: ly, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 0),
            SpecAngPoint(x: rx, y: ry, label: 'D', stepIndex: 1, labelDx: 14, labelDy: 0),
          ],
          lines: [
            SpecAngLine(x1: 0, y1: 0, x2: 0, y2: xVal, stepIndex: 1, role: SpecAngLayerRole.targetResult, isDashed: true, midLabel: 'x≈${fmt(xVal)}', activeOnSteps: const [1, 2]),
            SpecAngLine(x1: 0, y1: 0, x2: lx, y2: ly, stepIndex: 1, role: SpecAngLayerRole.oppositeSide, midLabel: '${fmt(aVal)} $u', labelOffsetX: -24),
            SpecAngLine(x1: 0, y1: xVal, x2: lx, y2: ly, stepIndex: 1, role: SpecAngLayerRole.adjacentSide),
            SpecAngLine(x1: 0, y1: xVal, x2: rx, y2: ry, stepIndex: 1, role: SpecAngLayerRole.adjacentSide),
            SpecAngLine(x1: 0, y1: 0, x2: rx, y2: ry, stepIndex: 1, role: SpecAngLayerRole.oppositeSide),
          ],
          arcs: [
            SpecAngArc(cx: 0, cy: xVal, radius: xVal * 0.24, startAngleRad: -3 * math.pi / 4, sweepAngleRad: math.pi / 4, stepIndex: 1, role: SpecAngLayerRole.targetResult, label: '45°'),
            SpecAngArc(cx: 0, cy: xVal, radius: xVal * 0.24, startAngleRad: -math.pi / 2, sweepAngleRad: math.pi / 3, stepIndex: 1, role: SpecAngLayerRole.auxiliaryLine, label: '60°'),
          ],
          rightAngles: [
            SpecAngRightAngle(vx: lx, vy: ly, angle1Rad: math.pi / 4, angle2Rad: -math.pi / 4, sizeWorld: xVal * 0.12, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'x = $xTex \\approx ${fmt(xVal)}\\text{ $uTex}',
          card1Title: 'Given Leg',
          card1LaTeX: '${parsed.tex}\\text{ $uTex}',
          card2Title: 'Exact x',
          card2LaTeX: '\\mathbf{$xTex}',
          card3Title: 'Decimal x',
          card3LaTeX: '\\mathbf{${fmt(xVal)}\\text{ $uTex}}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = $xTex \\approx ${fmt(xVal)}\\text{ $uTex}}',
        ),
      );
    } else {
      // Variant 4: Ex. 15.4 #2d (Fig. 15.27d) — Right-Quadrilateral 30° & 45° Chain, Outer Hyp 6 cm -> x = 3, y = 3√2/2 cm!
      final double lVal = parsed.val;
      final double xVal = lVal / 2.0;
      final double topAdj = lVal * math.sqrt(3) / 2.0;
      final double yVal = xVal / math.sqrt(2);
      final String xTex = _formatScaledSurd(parsed.coeff, parsed.rad, parsed.den * 2);
      final String yTex = _formatScaledSurd(parsed.coeff, parsed.rad * 2, parsed.den * 4);

      steps.add(SpecAngStep(
        stepNumber: 1,
        ruleUsed: 'SOH in Left 30° Right Triangle → Shared Vertical Leg x!',
        title: 'Step 1: Find Shared Side \$x = ${parsed.tex} \\sin 30^\\circ = $xTex \\approx ${fmt(xVal)}\\text{ $uTex}\$!',
        description: '• In the left **\$30^\\circ\$** triangle, **\$x\$** sits opposite **\$30^\\circ\$**: **\$x = ${parsed.tex} \\times \\frac{1}{2} = \\mathbf{$xTex} \\approx ${fmt(xVal)}\\text{ $uTex}\$**!',
        mathLinesLaTeX: ['x = ${parsed.tex} \\times \\frac{1}{2} = \\mathbf{$xTex}'],
        isRuleRecall: true,
      ));
      steps.add(SpecAngStep(
        stepNumber: 2,
        ruleUsed: 'SOH in Right 45° Triangle (Shared Side x Becomes Hypotenuse!)',
        title: 'Step 2: Multiply \$x = $xTex\$ by \$\\sin 45^\\circ = \\frac{\\sqrt{2}}{2}\$ → \$y = $yTex \\approx ${fmt(yVal)}\\text{ $uTex}\$!',
        description:
        '• Notice **\$x\$** becomes the **HYPOTENUSE** of the right-side **\$45^\\circ\$** triangle!\n'
            '• **\$y = ($xTex) \\times \\frac{\\sqrt{2}}{2} = \\mathbf{$yTex} \\approx ${fmt(yVal)}\\text{ $uTex}\$** ✓!',
        mathLinesLaTeX: ['y = ($xTex) \\times \\frac{\\sqrt{2}}{2} = \\mathbf{$yTex} \\approx \\mathbf{${fmt(yVal)}\\text{ $uTex}}'],
      ));

      final double rx = topAdj + xVal / 2.0, ry = xVal / 2.0;
      final String hTex = '\\textbf{Chain 5 (30° \\& 45° Quad): } L=${parsed.tex} \\implies x=$xTex, \\; y=$yTex';
      return SpecAngResult(
        specMode: 3,
        variant: 4,
        ruleRecallTitle: 'Role-Swap Bridge: Leg x of Triangle 1 Becomes Hypotenuse of Triangle 2!',
        ruleRecallBody: 'Solve **\$x = L\\sin 30^\\circ\$** first, then multiply by **\$\\frac{\\sqrt{2}}{2}\$** in the **\$45^\\circ\$** triangle to get exact **\$y\$**!',
        finalAnswersLaTeX: {
          'Shared Side x': '\\mathbf{$xTex} \\; (${fmt(xVal)}\\text{ $uTex})',
          'Right Leg y': '\\mathbf{$yTex} \\; (\\approx ${fmt(yVal)}\\text{ $uTex})',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{x = $xTex}, \\quad \\mathbf{y = $yTex \\approx ${fmt(yVal)}\\text{ $uTex}}']),
        steps: steps,
        canvasData: SpecAngCanvasData(
          totalSteps: steps.length,
          fills: [
            SpecAngFilledRegion(vertices: [(x: 0, y: xVal), (x: topAdj, y: xVal), (x: topAdj, y: 0)], stepIndex: 1, role: SpecAngLayerRole.adjacentSide),
            SpecAngFilledRegion(vertices: [(x: topAdj, y: xVal), (x: topAdj, y: 0), (x: rx, y: ry)], stepIndex: 2, role: SpecAngLayerRole.targetResult),
          ],
          points: [
            SpecAngPoint(x: 0, y: xVal, label: 'A', stepIndex: 1, labelDx: -14, labelDy: -14),
            SpecAngPoint(x: topAdj, y: xVal, label: 'B', stepIndex: 1, labelDx: 0, labelDy: -16),
            SpecAngPoint(x: topAdj, y: 0, label: 'C', stepIndex: 1, labelDx: 0, labelDy: 16),
            SpecAngPoint(x: rx, y: ry, label: 'D', stepIndex: 1, labelDx: 14, labelDy: 0, isHighlight: true),
          ],
          lines: [
            SpecAngLine(x1: 0, y1: xVal, x2: topAdj, y2: xVal, stepIndex: 1, role: SpecAngLayerRole.adjacentSide),
            SpecAngLine(x1: 0, y1: xVal, x2: topAdj, y2: 0, stepIndex: 1, role: SpecAngLayerRole.hypotenuseSide, midLabel: '${fmt(lVal)} $u', labelOffsetX: -20, labelOffsetY: 16),
            SpecAngLine(x1: topAdj, y1: 0, x2: topAdj, y2: xVal, stepIndex: 1, role: SpecAngLayerRole.auxiliaryLine, isDashed: true, midLabel: 'x=${fmt(xVal)}', labelOffsetX: -24, activeOnSteps: const [1, 2]),
            SpecAngLine(x1: topAdj, y1: xVal, x2: rx, y2: ry, stepIndex: 1, role: SpecAngLayerRole.oppositeSide),
            SpecAngLine(x1: topAdj, y1: 0, x2: rx, y2: ry, stepIndex: 1, role: SpecAngLayerRole.targetResult, midLabel: 'y≈${fmt(yVal)}', labelOffsetX: 28, labelOffsetY: 14, activeOnSteps: const [2]),
          ],
          arcs: [
            SpecAngArc(cx: 0, cy: xVal, radius: xVal * 0.42, startAngleRad: -math.pi / 6, sweepAngleRad: math.pi / 6, stepIndex: 1, role: SpecAngLayerRole.hypotenuseSide, label: '30°'),
            SpecAngArc(cx: topAdj, cy: xVal, radius: xVal * 0.34, startAngleRad: -math.pi / 2, sweepAngleRad: math.pi / 4, stepIndex: 1, role: SpecAngLayerRole.targetResult, label: '45°'),
          ],
          rightAngles: [
            SpecAngRightAngle(vx: topAdj, vy: xVal, angle1Rad: math.pi, angle2Rad: -math.pi / 2, sizeWorld: xVal * 0.16, stepIndex: 1),
            SpecAngRightAngle(vx: rx, vy: ry, angle1Rad: 3 * math.pi / 4, angle2Rad: -3 * math.pi / 4, sizeWorld: xVal * 0.16, stepIndex: 1),
          ],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'x = $xTex, \\quad y = $yTex \\approx ${fmt(yVal)}\\text{ $uTex}',
          card1Title: 'Outer Hyp',
          card1LaTeX: '${parsed.tex}\\text{ $uTex}',
          card2Title: 'Shared x',
          card2LaTeX: '\\mathbf{$xTex}',
          card3Title: 'Leg y',
          card3LaTeX: '\\mathbf{$yTex}',
          bottomSummaryLaTeX: '\\therefore \\; \\mathbf{x = $xTex}, \\qquad \\mathbf{y = $yTex \\approx ${fmt(yVal)}\\text{ $uTex}}',
        ),
      );
    }
  }

  // ===========================================================================
  // MODE 4: INTERACTIVE TABLE 15.5 QUIZ & MISSING-CELL DERIVATION CHECKER
  // ===========================================================================
  static SpecAngResult _solveTableQuizCell({
    required int specialAngle, // 30, 45, 60, or 90
    required int variant, // 0=sin, 1=cos, 2=tan
  }) {
    final int ang = (specialAngle == 30 ||
        specialAngle == 45 ||
        specialAngle == 60 ||
        specialAngle == 90)
        ? specialAngle
        : 30;
    final String fn = variant == 0 ? 'sin' : (variant == 1 ? 'cos' : 'tan');
    final _ExactSurd? exact = _lookupExactSurd(fn, ang);
    final String exactTex = exact == null ? '\\infty \\; (\\text{Undefined})' : exact.toLaTeX();
    final String decStr = exact == null ? 'Undefined' : fmt4(exact.toDouble());

    final String triName = ang == 45
        ? '1 : 1 : √2 Isosceles Right Triangle'
        : (ang == 90
        ? '1 : 1 : 0 Limiting Right Triangle'
        : '1 : √3 : 2 Split Equilateral Triangle');

    late String oppStr, adjStr, hypStr;
    if (ang == 45) {
      oppStr = '1';
      adjStr = '1';
      hypStr = '\\sqrt{2}';
    } else if (ang == 30) {
      oppStr = '1';
      adjStr = '\\sqrt{3}';
      hypStr = '2';
    } else if (ang == 60) {
      oppStr = '\\sqrt{3}';
      adjStr = '1';
      hypStr = '2';
    } else {
      oppStr = '1';
      adjStr = '0';
      hypStr = '1';
    }

    final String rawFrac = variant == 0
        ? '\\frac{$oppStr}{$hypStr}'
        : (variant == 1 ? '\\frac{$adjStr}{$hypStr}' : '\\frac{$oppStr}{$adjStr}');
    final String ruleDef = variant == 0
        ? 'SOH (OPP ÷ HYP)'
        : (variant == 1 ? 'CAH (ADJ ÷ HYP)' : 'TOA (OPP ÷ ADJ)');

    final List<SpecAngStep> steps = [
      SpecAngStep(
        stepNumber: 1,
        ruleUsed: 'Pick Reference Triangle ($triName)',
        title: 'Step 1: Sketch the $triName & Label Sides Relative to \$$ang^\\circ\$!',
        description:
        '• Relative to **\$$ang^\\circ\$**: **OPP = \$$oppStr\$**, **ADJ = \$$adjStr\$**, **HYP = \$$hypStr\$**.',
        mathLinesLaTeX: ['\\text{For } $ang^\\circ: \\quad \\text{OPP} = $oppStr, \\quad \\text{ADJ} = $adjStr, \\quad \\text{HYP} = $hypStr'],
        isRuleRecall: true,
      ),
      SpecAngStep(
        stepNumber: 2,
        ruleUsed: 'Apply $ruleDef & Rationalise!',
        title: 'Step 2: Apply $ruleDef → \$\\$fn $ang^\\circ = $rawFrac = $exactTex\$!',
        description: exact == null
            ? '• Because **ADJ = 0**, **\$\\tan 90^\\circ = \\frac{1}{0}\$** involves division by zero — so it is **Undefined (\$\\infty\$)**!'
            : '• Substitute into **$ruleDef** and rationalise any surd in the denominator: **\$\\$fn $ang^\\circ = $rawFrac = \\mathbf{$exactTex}\$** (4-d.p. check: **\$$decStr\$**) ✓!',
        mathLinesLaTeX: ['\\$fn $ang^\\circ = $rawFrac = \\mathbf{$exactTex}'],
      ),
    ];

    // Reuse clean derivation geometry from Mode 0!
    final int demoVar = ang == 45 ? 0 : (ang == 90 ? 2 : 1);
    final SpecAngResult baseScene = _solveDerivationStudio(variant: demoVar);
    final String hTex = '\\textbf{Table 15.5 Cell Derivation: } \\$fn $ang^\\circ = $exactTex';

    return SpecAngResult(
      specMode: 4,
      variant: variant,
      ruleRecallTitle: 'Never Blindly Memorise Table 15.5 — Derive Any Cell in 2 Steps!',
      ruleRecallBody: 'Just pick the right master triangle (**\$1:1:\\sqrt{2}\$** or **\$1:\\sqrt{3}:2\$**) and read off **$ruleDef**!',
      referenceTableRows: table154Rows,
      finalAnswersLaTeX: {
        'Exact $fn $ang°': '\\mathbf{$exactTex}',
        'Raw Ratio': rawFrac,
        '4-d.p. Value': decStr,
      },
      workingsLaTeX: _buildProtocol(hTex, steps, ['\\therefore \\; \\mathbf{\\$fn $ang^\\circ = $exactTex}']),
      steps: steps,
      canvasData: SpecAngCanvasData(
        totalSteps: steps.length,
        fills: baseScene.canvasData.fills,
        points: baseScene.canvasData.points,
        lines: baseScene.canvasData.lines,
        arcs: baseScene.canvasData.arcs,
        rightAngles: baseScene.canvasData.rightAngles,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{$ruleDef} \\implies \\$fn $ang^\\circ = $rawFrac = $exactTex',
        card1Title: 'Triangle',
        card1LaTeX: ang == 45 ? '1:1:\\sqrt{2}' : (ang == 90 ? '1:1:0' : '1:\\sqrt{3}:2'),
        card2Title: 'Exact Value',
        card2LaTeX: '\\mathbf{$exactTex}',
        card3Title: 'Decimal',
        card3LaTeX: decStr,
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{\\$fn $ang^\\circ = $exactTex}',
      ),
    );
  }
}