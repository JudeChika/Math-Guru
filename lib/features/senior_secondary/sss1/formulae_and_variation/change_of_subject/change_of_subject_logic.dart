import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'change_of_subject_models.dart';

/// Exact Rational Number helper for mixed-fraction numerical substitutions (e.g. 898 1/3, π = 22/7, 4 1/2).
class _CosFrac {
  final int num;
  final int den;

  const _CosFrac(this.num, [this.den = 1]);

  static int gcd(int a, int b) {
    a = a.abs();
    b = b.abs();
    while (b != 0) {
      final int t = b;
      b = a % b;
      a = t;
    }
    return a == 0 ? 1 : a;
  }

  factory _CosFrac.from(int n, [int d = 1]) {
    if (d == 0) throw const FormatException('Denominator cannot be zero.');
    if (n == 0) return const _CosFrac(0, 1);
    final int sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final int an = n.abs();
    final int ad = d.abs();
    final int g = gcd(an, ad);
    return _CosFrac(sign * (an ~/ g), ad ~/ g);
  }

  factory _CosFrac.parse(String raw) {
    final String s = raw.trim().replaceAll('−', '-').replaceAll(',', '');
    if (s.isEmpty) throw const FormatException('Empty numerical value.');

    // Mixed fraction e.g. "898 1/3" or "4 1/2"
    final RegExp mixedReg = RegExp(r'^([+-]?\d+)\s+(\d+)\s*/\s*(\d+)$');
    final Match? mm = mixedReg.firstMatch(s);
    if (mm != null) {
      final int w = int.parse(mm.group(1)!);
      final int n = int.parse(mm.group(2)!);
      final int d = int.parse(mm.group(3)!);
      final int sign = w < 0 ? -1 : 1;
      return _CosFrac.from(sign * (w.abs() * d + n), d);
    }

    // Simple fraction e.g. "22/7" or "5/6"
    final RegExp fracReg = RegExp(r'^([+-]?\d+)\s*/\s*(\d+)$');
    final Match? fm = fracReg.firstMatch(s);
    if (fm != null) {
      return _CosFrac.from(int.parse(fm.group(1)!), int.parse(fm.group(2)!));
    }

    // Decimal e.g. "9.8"
    if (s.contains('.')) {
      final bool neg = s.startsWith('-');
      final String clean = neg ? s.substring(1) : s;
      final List<String> p = clean.split('.');
      final int d = math.pow(10, p[1].length).toInt();
      final int n = int.parse(p[0]) * d + int.parse(p[1]);
      return _CosFrac.from(neg ? -n : n, d);
    }

    return _CosFrac.from(int.parse(s), 1);
  }

  _CosFrac operator +(_CosFrac o) =>
      _CosFrac.from(num * o.den + o.num * den, den * o.den);
  _CosFrac operator -(_CosFrac o) =>
      _CosFrac.from(num * o.den - o.num * den, den * o.den);
  _CosFrac operator *(_CosFrac o) => _CosFrac.from(num * o.num, den * o.den);
  _CosFrac operator /(_CosFrac o) {
    if (o.num == 0) throw const FormatException('Cannot divide by zero.');
    return _CosFrac.from(num * o.den, den * o.num);
  }

  double get toDouble => num / den;
  bool get isInt => den == 1;

  String toLaTeX() {
    if (num == 0) return '0';
    final String sign = num < 0 ? '-' : '';
    final int an = num.abs();
    if (den == 1) return '$sign$an';
    return '$sign\\frac{$an}{$den}';
  }

  String toMixedLaTeX() {
    if (den == 1 || num.abs() < den) return toLaTeX();
    final String sign = num < 0 ? '-' : '';
    final int an = num.abs();
    final int w = an ~/ den;
    final int r = an % den;
    if (r == 0) return '$sign$w';
    return '$sign$w\\frac{$r}{$den}';
  }
}

class ChangeOfSubjectLogic {
  // ===========================================================================
  // CURATED PRACTICE & WAEC EXAMINATION PRESETS (No direct textbook page refs)
  // ===========================================================================
  static const List<ChangeOfSubjectPreset> examPresets = [
    // Mode 0: Linear, Bracketed & Fractional
    ChangeOfSubjectPreset(
      chipLabel: "Velocity Formula: v = u + at (Make u Subject)",
      mode: 0,
      formulaKey: "v_u_at",
      targetSubject: "u",
      customEquation: "v = u + at",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Velocity Formula: v = u + at (Make a Subject)",
      mode: 0,
      formulaKey: "v_u_at",
      targetSubject: "a",
      customEquation: "v = u + at",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Velocity Formula: v = u + at (Make t Subject)",
      mode: 0,
      formulaKey: "v_u_at",
      targetSubject: "t",
      customEquation: "v = u + at",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Straight Line: y = mx + c (Make x Subject)",
      mode: 0,
      formulaKey: "y_mx_c",
      targetSubject: "x",
      customEquation: "y = mx + c",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "WAEC Fractional: t = 3P/r + S (Make r Subject)",
      mode: 0,
      formulaKey: "t_3p_r_s",
      targetSubject: "r",
      customEquation: "t = 3P/r + S",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "WAEC Mensuration: V = πh²(r − h/3) (Make r Subject)",
      mode: 0,
      formulaKey: "v_pih2_r_h3",
      targetSubject: "r",
      customEquation: "V = πh²(r - h/3)",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Arithmetic Series: S = (n/2)[2a + (n − 1)d] (Make d Subject)",
      mode: 0,
      formulaKey: "s_ap_series",
      targetSubject: "d",
      customEquation: "S = (n/2)(2a + (n-1)d)",
    ),

    // Mode 1: Repeated Subject (Collect & Factorise)
    ChangeOfSubjectPreset(
      chipLabel: "Repeated Subject: r = (s + t)/(st) (Make t Subject)",
      mode: 1,
      formulaKey: "r_st",
      targetSubject: "t",
      customEquation: "r = (s + t)/(st)",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Mirror/Lens Formula (2 Methods): 1/u = 1/f − 1/v (Make v)",
      mode: 1,
      formulaKey: "lens_minus",
      targetSubject: "v",
      customEquation: "1/u = 1/f - 1/v",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "WAEC Current Formula: I = nE/(R + nr) (Make n Subject)",
      mode: 1,
      formulaKey: "i_ne_rnr",
      targetSubject: "n",
      customEquation: "I = nE/(R + nr)",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Factorise Twice: x(a − b) = y(b + a) (Make a Subject)",
      mode: 1,
      formulaKey: "xab_yba",
      targetSubject: "a",
      customEquation: "x(a - b) = y(b + a)",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Fractional Factor: a/y + a/z = 1 (Make a Subject)",
      mode: 1,
      formulaKey: "ay_az_1",
      targetSubject: "a",
      customEquation: "a/y + a/z = 1",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Repeated Bracket: ax = b(c + x) (Make x Subject)",
      mode: 1,
      formulaKey: "ax_bcx",
      targetSubject: "x",
      customEquation: "ax = b(c + x)",
    ),

    // Mode 2: Squares & Square Roots
    ChangeOfSubjectPreset(
      chipLabel: "Radical Fraction: x = √((n² − m²)/m) (Make n Subject)",
      mode: 2,
      formulaKey: "rad_n2_m2_m",
      targetSubject: "n",
      customEquation: "x = √((n² - m²)/m)",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Radical Fraction: x = √((n² − m²)/m) (Make m Subject)",
      mode: 2,
      formulaKey: "rad_n2_m2_m",
      targetSubject: "m",
      customEquation: "x = √((n² - m²)/m)",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Pendulum Radical: T = 2π√((h² + k²)/(gh)) (Make g Subject)",
      mode: 2,
      formulaKey: "pendulum_g",
      targetSubject: "g",
      customEquation: "T = 2π√((h² + k²)/(gh))",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "WAEC Impedance: I = √(E/(R² + W²L²)) (Make R Subject)",
      mode: 2,
      formulaKey: "waec_impedance",
      targetSubject: "R",
      customEquation: "I = √(E/(R² + W²L²))",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "WAEC Radical: t = √(pq/r − r²q) (Make q Subject)",
      mode: 2,
      formulaKey: "waec_t_pq",
      targetSubject: "q",
      customEquation: "t = √(pq/r - r²q)",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Square Root Linear: √(x² + a²) = 3a (Make a Subject)",
      mode: 2,
      formulaKey: "sqrt_x2a2_3a",
      targetSubject: "a",
      customEquation: "√(x² + a²) = 3a",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Kinetic & Potential Energy: E = mv²/2 + mgh (Make v Subject)",
      mode: 2,
      formulaKey: "energy_v",
      targetSubject: "v",
      customEquation: "E = mv²/2 + mgh",
    ),

    // Mode 3: Word Problems — Rearrange & Numerical Substitution
    ChangeOfSubjectPreset(
      chipLabel: "Cone Radius: V = (1/3)πr²h (V = 898 1/3, h = 70, π = 22/7)",
      mode: 3,
      formulaKey: "wp_cone",
      targetSubject: "r",
      subValues: "V=898 1/3, h=70, pi=22/7",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Electricity Bill: b = 40 + 2W/3 (Find W when b = ₦2456)",
      mode: 3,
      formulaKey: "wp_bill",
      targetSubject: "W",
      subValues: "b=2456",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Simple Interest Time: I = PRT/100 (P=3800, R=4 1/2, I=342)",
      mode: 3,
      formulaKey: "wp_interest",
      targetSubject: "T",
      subValues: "P=3800, R=4 1/2, I=342",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "WAEC Intercepts: x/a + y/b = 1 (Make x, eval a=4, b=1, y=-2)",
      mode: 3,
      formulaKey: "wp_intercepts",
      targetSubject: "x",
      subValues: "a=4, b=1, y=-2",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Energy Velocity: E = mv²/2 + mgh (m=35, h=15, g=9.8, E=7600)",
      mode: 3,
      formulaKey: "wp_energy",
      targetSubject: "v",
      subValues: "m=35, h=15, g=9.8, E=7600",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Lens Focal Length: 1/f = 1/u + 1/v (Make v, eval f=6, u=10)",
      mode: 3,
      formulaKey: "wp_lens_eval",
      targetSubject: "v",
      subValues: "f=6, u=10",
    ),
    ChangeOfSubjectPreset(
      chipLabel: "Square Factor: x² = a² − a²w² (Make a, eval x=10, w=1/2)",
      mode: 3,
      formulaKey: "wp_a2w2",
      targetSubject: "a",
      subValues: "x=10, w=1/2",
    ),
  ];

  static String _cleanDouble(double v, {int maxDec = 2}) {
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static int? _exactIntSqrt(int n) {
    if (n < 0) return null;
    final int r = math.sqrt(n).round();
    return r * r == n ? r : null;
  }

  static Map<String, String> _parseKeyValues(String raw) {
    final Map<String, String> map = {};
    for (final String chunk in raw.split(',')) {
      if (!chunk.contains('=')) continue;
      final int idx = chunk.indexOf('=');
      final String k = chunk.substring(0, idx).trim();
      final String v = chunk.substring(idx + 1).trim();
      if (k.isNotEmpty && v.isNotEmpty) {
        map[k] = v;
        map[k.toLowerCase()] = v;
      }
    }
    return map;
  }

  /// Helper to build the crisp Reverse-BODMAS Transformation Pipeline Box in LaTeX.
  static String _buildPipelineTable(List<({String op, String eq})> stages) {
    final StringBuffer sb = StringBuffer();
    sb.write(
        '\\begin{array}{|l|c|} \\hline \\textbf{Operation on Both Sides} & \\textbf{Resulting Equation} \\\\ \\hline ');
    for (final s in stages) {
      sb.write('\\text{${s.op}} & ${s.eq} \\\\ \\hline ');
    }
    sb.write('\\end{array}');
    return sb.toString();
  }

  // ===========================================================================
  // VISUAL TEMPLATE SOLVER (NO PROGRAMMING SYNTAX NEEDED!)
  // ===========================================================================
  /// Solves any formula built from one of the 5 Kid-Friendly Visual Textbook Shape Cards:
  /// - templateId 0: Linear: `L = A ± B·C` (e.g. v = u + at, y = mx + c)
  /// - templateId 1: Fraction + Term: `L = (Top / Bot) ± Term` (e.g. t = 3P/r + S, b = 2W/3 + 40)
  /// - templateId 2: Repeated-Subject Fraction: `L = (Top1 ± Top2) / (Bot1 ± Bot2)` (e.g. r = (s+t)/(st), I = nE/(R+nr))
  /// - templateId 3: Reciprocal Sum/Diff: `1/A = 1/B ± 1/C` (e.g. 1/u = 1/f - 1/v)
  /// - templateId 4: Square Root of a Fraction: `L = K · √((Top1 ± Top2) / (Bot1 ± Bot2))` (e.g. x = √((n²-m²)/m), T = 2π√((h²+k²)/(gh)))
  static ChangeOfSubjectResult solveVisualTemplate({
    required int templateId,
    required String targetSubject,
    required String slotL,
    required String slotA,
    required String slotB,
    required String slotC,
    required String slotD,
    required String slotK,
    required String sign1, // '+' or '-'
    required String sign2, // '+' or '-'
  }) {
    try {
      final String t = targetSubject.trim();
      if (t.isEmpty) {
        throw const FormatException(
          'Please tap the letter you want to make the subject.',
        );
      }

      if (templateId == 0) {
        return _solveTemplateLinear(
          t: t,
          l: slotL.trim(),
          a: slotA.trim(),
          b: slotB.trim(),
          c: slotC.trim(),
          sign: sign1 == '-' ? '-' : '+',
        );
      } else if (templateId == 1) {
        return _solveTemplateFractionPlusTerm(
          t: t,
          l: slotL.trim(),
          top: slotA.trim(),
          bot: slotB.trim(),
          term: slotC.trim(),
          sign: sign1 == '-' ? '-' : '+',
        );
      } else if (templateId == 2) {
        return _solveTemplateRepeatedFraction(
          t: t,
          l: slotL.trim(),
          top1: slotA.trim(),
          top2: slotB.trim(),
          signTop: sign1 == '-' ? '-' : '+',
          bot1: slotC.trim(),
          bot2: slotD.trim(),
          signBot: sign2 == '-' ? '-' : '+',
        );
      } else if (templateId == 3) {
        return _solveTemplateReciprocal(
          t: t,
          a: slotL.trim(),
          b: slotA.trim(),
          c: slotB.trim(),
          sign: sign1 == '-' ? '-' : '+',
        );
      } else {
        return _solveTemplateRadicalFraction(
          t: t,
          l: slotL.trim(),
          k: slotK.trim(),
          top1: slotA.trim(),
          top2: slotB.trim(),
          signTop: sign1 == '-' ? '-' : '+',
          bot1: slotC.trim(),
          bot2: slotD.trim(),
          signBot: sign2 == '-' ? '-' : '+',
        );
      }
    } catch (e) {
      return ChangeOfSubjectResult.error(
        mode: templateId == 4 ? 2 : (templateId == 2 || templateId == 3 ? 1 : 0),
        message: e is FormatException
            ? e.message
            : 'Please fill in the highlighted slots and tap a target letter.',
      );
    }
  }

  /// Helper to split a simple product term like "2πr" or "gh" or "at" removing one target factor `t`.
  static ({bool found, bool isSquared, String otherFactors}) _extractFactor(
      String rawTerm,
      String t,
      ) {
    final String clean = MathInputSanitizer.sanitize(rawTerm).replaceAll(' ', '');
    if (clean.isEmpty) {
      return (found: false, isSquared: false, otherFactors: '');
    }
    final String sqToken = '$t^2';
    if (clean.contains(sqToken)) {
      String rem = clean.replaceFirst(sqToken, '');
      rem = rem.replaceAll(RegExp(r'^\*+|\*+$'), '').replaceAll('**', '*');
      return (
      found: true,
      isSquared: true,
      otherFactors: rem.isEmpty ? '1' : MathInputSanitizer.termToLaTeX(rem),
      );
    }
    if (clean.contains(t)) {
      String rem = clean.replaceFirst(t, '');
      rem = rem.replaceAll(RegExp(r'^\*+|\*+$'), '').replaceAll('**', '*');
      return (
      found: true,
      isSquared: false,
      otherFactors: rem.isEmpty ? '1' : MathInputSanitizer.termToLaTeX(rem),
      );
    }
    return (found: false, isSquared: false, otherFactors: MathInputSanitizer.termToLaTeX(clean));
  }

  static String _squareSymbolLaTeX(String raw) {
    final String s = MathInputSanitizer.sanitize(raw).replaceAll(' ', '');
    if (s == '1' || s.isEmpty) return '1';
    if (s == '2pi' || s == '2*pi') return '4\\pi^2';
    final int? iv = int.tryParse(s);
    if (iv != null) return '${iv * iv}';
    final String tex = MathInputSanitizer.termToLaTeX(s);
    if (s.length == 1) return '${tex}^2';
    return '($tex)^2';
  }

  // ---------------------------------------------------------------------------
  // TEMPLATE 0: LINEAR `L = A ± B·C`
  // ---------------------------------------------------------------------------
  static ChangeOfSubjectResult _solveTemplateLinear({
    required String t,
    required String l,
    required String a,
    required String b,
    required String c,
    required String sign,
  }) {
    if (l.isEmpty || a.isEmpty || b.isEmpty) {
      throw const FormatException('Please fill in the Left, First, and Second boxes.');
    }
    final String lTex = MathInputSanitizer.termToLaTeX(l);
    final String aTex = MathInputSanitizer.termToLaTeX(a);
    final String bTex = MathInputSanitizer.termToLaTeX(b);
    final String cTex = c.isEmpty ? '' : MathInputSanitizer.termToLaTeX(c);
    final String prodTex = c.isEmpty ? bTex : '$bTex$cTex';
    final String origLaTeX = '$lTex = $aTex $sign $prodTex';

    if (l == t) {
      return _buildResult(
        mode: 0,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: origLaTeX,
        pipeline: _buildPipelineTable([(op: '$t is already the subject!', eq: '\\mathbf{$origLaTeX}')]),
        steps: [
          ChangeOfSubjectStep(
            title: 'Already Isolated!',
            description: '• \$$t\$ is already standing alone on the Left-Hand Side.',
            mathLinesLaTeX: ['\\mathbf{$origLaTeX}'],
          ),
        ],
      );
    }

    if (a == t) {
      final String inv = sign == '+' ? '-' : '+';
      final String ans = '$t = $lTex $inv $prodTex';
      return _buildResult(
        mode: 0,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ans,
        pipeline: _buildPipelineTable([
          (op: 'Original Formula', eq: origLaTeX),
          (op: '${sign == '+' ? 'Subtract' : 'Add'} $prodTex on both sides', eq: '$lTex $inv $prodTex = $t'),
          (op: 'Write subject $t on LHS', eq: '\\mathbf{$ans}'),
        ]),
        steps: [
          ChangeOfSubjectStep(
            title: 'Step 1: Move \$$prodTex\$ to the Other Side',
            description:
            '• Because \$$prodTex\$ is ${sign == '+' ? 'added to' : 'subtracted from'} \$$t\$, ${sign == '+' ? 'subtract' : 'add'} \$$prodTex\$ on BOTH sides.',
            mathLinesLaTeX: ['$lTex $inv $prodTex = $t', '\\therefore \\; \\mathbf{$ans}'],
          ),
        ],
      );
    }

    // Target is B or C (or inside product B*C)
    final bool targetIsB = (b == t);
    final bool targetIsC = (c == t);
    if (targetIsB || targetIsC) {
      final String other = targetIsB ? cTex : bTex;
      final String isolatedProd = sign == '+' ? '$lTex - $aTex' : '$aTex - $lTex';
      final String ans = other.isEmpty ? '$t = $isolatedProd' : '$t = \\frac{$isolatedProd}{$other}';
      final List<({String op, String eq})> stages = [
        (op: 'Original Formula', eq: origLaTeX),
        if (sign == '+')
          (op: 'Subtract $aTex from both sides', eq: '$lTex - $aTex = $prodTex')
        else ...[
          (op: 'Add $prodTex to both sides', eq: '$lTex + $prodTex = $aTex'),
          (op: 'Subtract $lTex from both sides', eq: '$prodTex = $aTex - $lTex'),
        ],
        if (other.isNotEmpty)
          (op: 'Divide both sides by $other', eq: '\\mathbf{$ans}')
        else
          (op: 'Write $t on LHS', eq: '\\mathbf{$ans}'),
      ];
      return _buildResult(
        mode: 0,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ans,
        pipeline: _buildPipelineTable(stages),
        steps: [
          ChangeOfSubjectStep(
            title: 'Step 1: Isolate the Product Term (\$$prodTex\$)',
            description: sign == '+'
                ? '• Peel off addition first by subtracting \$$aTex\$ from both sides: \$$lTex - $aTex = $prodTex\$.'
                : '• Move \$-$prodTex\$ to the left (so it becomes positive!) and subtract \$$lTex\$ from both sides: \$$prodTex = $aTex - $lTex\$.',
            mathLinesLaTeX: ['$prodTex = $isolatedProd'],
          ),
          if (other.isNotEmpty)
            ChangeOfSubjectStep(
              title: 'Step 2: Divide Both Sides by \$$other\$',
              description:
              '• Divide both sides by \$$other\$ so \$$t\$ stands completely alone on the LHS.',
              mathLinesLaTeX: ['\\therefore \\; \\mathbf{$ans}'],
            ),
        ],
      );
    }

    throw FormatException('Target letter "$t" was not found in the formula slots.');
  }

  // ---------------------------------------------------------------------------
  // TEMPLATE 1: FRACTION + TERM `L = (Top / Bot) ± Term`
  // ---------------------------------------------------------------------------
  static ChangeOfSubjectResult _solveTemplateFractionPlusTerm({
    required String t,
    required String l,
    required String top,
    required String bot,
    required String term,
    required String sign,
  }) {
    if (l.isEmpty || top.isEmpty || bot.isEmpty) {
      throw const FormatException('Please fill in Left, Top, and Bottom boxes.');
    }
    final String lTex = MathInputSanitizer.termToLaTeX(l);
    final String topTex = MathInputSanitizer.termToLaTeX(top);
    final String botTex = MathInputSanitizer.termToLaTeX(bot);
    final String termTex = term.isEmpty ? '' : MathInputSanitizer.termToLaTeX(term);
    final String origLaTeX = term.isEmpty
        ? '$lTex = \\frac{$topTex}{$botTex}'
        : '$lTex = \\frac{$topTex}{$botTex} $sign $termTex';

    if (l == t) {
      return _buildResult(
        mode: 0,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: origLaTeX,
        pipeline: _buildPipelineTable([(op: '$t is already the subject', eq: '\\mathbf{$origLaTeX}')]),
        steps: [
          ChangeOfSubjectStep(
            title: 'Already Isolated',
            description: '• \$$t\$ is already the subject.',
            mathLinesLaTeX: ['\\mathbf{$origLaTeX}'],
          ),
        ],
      );
    }

    if (term == t) {
      final String ans = sign == '+'
          ? '$t = $lTex - \\frac{$topTex}{$botTex}'
          : '$t = \\frac{$topTex}{$botTex} - $lTex';
      return _buildResult(
        mode: 0,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ans,
        pipeline: _buildPipelineTable([
          (op: 'Original Formula', eq: origLaTeX),
          (op: 'Isolate $t', eq: '\\mathbf{$ans}'),
        ]),
        steps: [
          ChangeOfSubjectStep(
            title: 'Step 1: Isolate \$$t\$ by Moving the Fraction Term',
            description: sign == '+'
                ? '• Subtract \$\\frac{$topTex}{$botTex}\$ from both sides.'
                : '• Add \$$t\$ to both sides and subtract \$$lTex\$ from both sides.',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{$ans}'],
          ),
        ],
      );
    }

    final String invSign = sign == '+' ? '-' : '+';
    final String lhsAfterMove = term.isEmpty ? lTex : '($lTex $invSign $termTex)';
    final String lhsNoParens = term.isEmpty ? lTex : '$lTex $invSign $termTex';

    final topCheck = _extractFactor(top, t);
    final botCheck = _extractFactor(bot, t);

    if (botCheck.found && !topCheck.found) {
      final String denomExtra = botCheck.otherFactors == '1' ? '' : botCheck.otherFactors;
      final String rhsFrac = '\\frac{$topTex}{$denomExtra$lhsAfterMove}';
      final String ans = botCheck.isSquared ? '$t = \\pm\\sqrt{$rhsFrac}' : '$t = $rhsFrac';
      return _buildResult(
        mode: botCheck.isSquared ? 2 : 0,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ans,
        pipeline: _buildPipelineTable([
          (op: 'Original Formula', eq: origLaTeX),
          if (term.isNotEmpty)
            (op: '${sign == '+' ? 'Subtract' : 'Add'} $termTex on both sides', eq: '$lhsNoParens = \\frac{$topTex}{$botTex}'),
          (op: 'Multiply both sides by $botTex', eq: '$botTex$lhsAfterMove = $topTex'),
          (op: 'Divide by $denomExtra$lhsAfterMove', eq: '${botCheck.isSquared ? '${t}^2' : t} = $rhsFrac'),
          if (botCheck.isSquared) (op: 'Take square root of both sides', eq: '\\mathbf{$ans}'),
        ]),
        steps: [
          if (term.isNotEmpty)
            ChangeOfSubjectStep(
              title: 'Step 1: Isolate the Fraction First',
              description:
              '• ${sign == '+' ? 'Subtract' : 'Add'} \$$termTex\$ on both sides so the fraction stands alone.',
              mathLinesLaTeX: ['$lhsNoParens = \\frac{$topTex}{$botTex}'],
            ),
          ChangeOfSubjectStep(
            title: 'Step ${term.isNotEmpty ? 2 : 1}: Cross-Multiply & Divide to Isolate \$$t\$',
            description:
            '• Multiply both sides by \$$botTex\$ to bring \$$t\$ out of the denominator, then divide by \$$denomExtra$lhsAfterMove\$.',
            mathLinesLaTeX: ['$botTex$lhsAfterMove = $topTex', '\\therefore \\; \\mathbf{$ans}'],
          ),
        ],
      );
    }

    if (topCheck.found && !botCheck.found) {
      final String prodNum = '$botTex$lhsAfterMove';
      final String rhsVal = topCheck.otherFactors == '1'
          ? prodNum
          : '\\frac{$prodNum}{${topCheck.otherFactors}}';
      final String ans = topCheck.isSquared ? '$t = \\pm\\sqrt{$rhsVal}' : '$t = $rhsVal';
      return _buildResult(
        mode: topCheck.isSquared ? 2 : 0,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ans,
        pipeline: _buildPipelineTable([
          (op: 'Original Formula', eq: origLaTeX),
          if (term.isNotEmpty)
            (op: '${sign == '+' ? 'Subtract' : 'Add'} $termTex on both sides', eq: '$lhsNoParens = \\frac{$topTex}{$botTex}'),
          (op: 'Multiply both sides by $botTex', eq: '$prodNum = $topTex'),
          if (topCheck.otherFactors != '1')
            (op: 'Divide both sides by ${topCheck.otherFactors}', eq: '${topCheck.isSquared ? '${t}^2' : t} = $rhsVal'),
          if (topCheck.isSquared) (op: 'Take square root of both sides', eq: '\\mathbf{$ans}'),
        ]),
        steps: [
          if (term.isNotEmpty)
            ChangeOfSubjectStep(
              title: 'Step 1: Move \$$termTex\$ to the Left-Hand Side',
              description: '• Isolate the fraction term first.',
              mathLinesLaTeX: ['$lhsNoParens = \\frac{$topTex}{$botTex}'],
            ),
          ChangeOfSubjectStep(
            title: 'Step ${term.isNotEmpty ? 2 : 1}: Multiply Both Sides by \$$botTex\$ & Isolate \$$t\$',
            description:
            '• Multiply both sides by \$$botTex\$ to clear the denominator${topCheck.otherFactors != '1' ? ', then divide by \$${topCheck.otherFactors}\$' : ''}.',
            mathLinesLaTeX: ['$prodNum = $topTex', '\\therefore \\; \\mathbf{$ans}'],
          ),
        ],
      );
    }

    throw FormatException('Target "$t" could not be isolated in this template.');
  }

  // ---------------------------------------------------------------------------
  // TEMPLATE 2: REPEATED-SUBJECT FRACTION `L = (Top1 ± Top2) / (Bot1 ± Bot2)`
  // ---------------------------------------------------------------------------
  static ChangeOfSubjectResult _solveTemplateRepeatedFraction({
    required String t,
    required String l,
    required String top1,
    required String top2,
    required String signTop,
    required String bot1,
    required String bot2,
    required String signBot,
  }) {
    if (l.isEmpty || top1.isEmpty || bot1.isEmpty) {
      throw const FormatException('Please fill in Left, Top 1, and Bottom 1 boxes.');
    }

    // Check known curated shortcuts first
    final String lTex = MathInputSanitizer.termToLaTeX(l);
    final String t1Tex = MathInputSanitizer.termToLaTeX(top1);
    final String t2Tex = top2.isEmpty ? '' : MathInputSanitizer.termToLaTeX(top2);
    final String b1Tex = MathInputSanitizer.termToLaTeX(bot1);
    final String b2Tex = bot2.isEmpty ? '' : MathInputSanitizer.termToLaTeX(bot2);

    final String numFull = top2.isEmpty ? t1Tex : '$t1Tex $signTop $t2Tex';
    final String denFull = bot2.isEmpty ? b1Tex : '$b1Tex $signBot $b2Tex';
    final String origLaTeX = '$lTex = \\frac{$numFull}{$denFull}';

    // Collect linear terms in t from: L*(Bot1 ± Bot2) = Top1 ± Top2
    // => (L*Bot1 ± L*Bot2) - Top1 ∓ Top2 = 0
    final List<String> tCoeffs = [];
    final List<String> constTerms = [];

    void processTerm(String raw, String prefix, bool isPositive) {
      if (raw.isEmpty) return;
      final ex = _extractFactor(raw, t);
      if (ex.isSquared) {
        throw const FormatException(
          'For squared terms inside a fraction, please use the Square Root / Squared template!',
        );
      }
      final String combinedOther = prefix.isEmpty
          ? ex.otherFactors
          : (ex.otherFactors == '1' ? prefix : '$prefix${ex.otherFactors}');
      final String sgn = isPositive ? '+' : '-';
      if (ex.found) {
        tCoeffs.add('$sgn$combinedOther');
      } else {
        // Move non-t terms to RHS (invert sign!)
        constTerms.add('${isPositive ? '-' : '+'}$combinedOther');
      }
    }

    processTerm(bot1, lTex, true);
    if (bot2.isNotEmpty) processTerm(bot2, lTex, signBot == '+');
    processTerm(top1, '', false);
    if (top2.isNotEmpty) processTerm(top2, '', signTop == '-');

    if (tCoeffs.isEmpty) {
      throw FormatException('Target letter "$t" was not found in the fraction.');
    }

    String joinSigned(List<String> terms) {
      if (terms.isEmpty) return '0';
      // If first term is negative and another is positive, put positive first for textbook neatness!
      final List<String> ordered = List<String>.from(terms);
      final int firstPos = ordered.indexWhere((s) => s.startsWith('+'));
      if (firstPos > 0) {
        final String p = ordered.removeAt(firstPos);
        ordered.insert(0, p);
      }
      final StringBuffer sb = StringBuffer();
      for (int i = 0; i < ordered.length; i++) {
        final String s = ordered[i];
        final bool pos = s.startsWith('+');
        final String body = s.substring(1);
        if (i == 0) {
          sb.write(pos ? body : '-$body');
        } else {
          sb.write(pos ? ' + $body' : ' - $body');
        }
      }
      return sb.toString();
    }

    // If ALL terms in tCoeffs are negative and ALL in constTerms are negative, multiply both sides by -1!
    final bool allTNeg = tCoeffs.every((s) => s.startsWith('-'));
    final List<String> finalTCoeffs = allTNeg
        ? tCoeffs.map((s) => '+${s.substring(1)}').toList()
        : tCoeffs;
    final List<String> finalConst = allTNeg
        ? constTerms
        .map((s) => '${s.startsWith('+') ? '-' : '+'}${s.substring(1)}')
        .toList()
        : constTerms;

    final String bracketStr = joinSigned(finalTCoeffs);
    final String rhsStr = joinSigned(finalConst);
    final String ansLaTeX = bracketStr == '1'
        ? '$t = $rhsStr'
        : '$t = \\frac{$rhsStr}{$bracketStr}';

    final String expandedLHS = bot2.isEmpty
        ? '$lTex$b1Tex'
        : '$lTex$b1Tex $signBot $lTex$b2Tex';

    final pipe = _buildPipelineTable([
      (op: 'Original Formula', eq: origLaTeX),
      (op: 'Cross-multiply by denominator', eq: '$lTex($denFull) = $numFull'),
      if (bot2.isNotEmpty) (op: 'Expand bracket on LHS', eq: '$expandedLHS = $numFull'),
      (op: 'Collect all $t-terms on LHS', eq: '$t($bracketStr) = $rhsStr'),
      (op: 'Divide both sides by ($bracketStr)', eq: '\\mathbf{$ansLaTeX}'),
    ]);

    return _buildResult(
      mode: 1,
      origLaTeX: origLaTeX,
      target: t,
      finalLaTeX: ansLaTeX,
      pipeline: pipe,
      steps: [
        ChangeOfSubjectStep(
          title: 'Step 1: Cross-Multiply to Clear the Denominator',
          description:
          '• Multiply both sides by the entire denominator \$($denFull)\$${bot2.isNotEmpty ? ' and expand the bracket' : ''}.',
          mathLinesLaTeX: [
            '$lTex($denFull) = $numFull',
            if (bot2.isNotEmpty) '$expandedLHS = $numFull',
          ],
        ),
        ChangeOfSubjectStep(
          title: 'Step 2: Collect Every \$$t\$-Term Together & Factorise \$$t\$ Out',
          description:
          '• Move all terms containing \$$t\$ to one side and all other terms to the opposite side, then pull \$$t\$ outside a bracket: \$$t($bracketStr) = $rhsStr\$.',
          mathLinesLaTeX: ['$t($bracketStr) = $rhsStr'],
        ),
        ChangeOfSubjectStep(
          title: 'Step 3: Divide Both Sides by \$($bracketStr)\$',
          description:
          '• Dividing both sides by the bracket \$($bracketStr)\$ leaves \$$t\$ alone as the subject!',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{$ansLaTeX}'],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // TEMPLATE 3: RECIPROCAL FORMULA `1/A = 1/B ± 1/C`
  // ---------------------------------------------------------------------------
  static ChangeOfSubjectResult _solveTemplateReciprocal({
    required String t,
    required String a,
    required String b,
    required String c,
    required String sign,
  }) {
    if (a.isEmpty || b.isEmpty || c.isEmpty) {
      throw const FormatException('Please enter all three denominators (e.g. u, f, v).');
    }
    final String aT = MathInputSanitizer.termToLaTeX(a);
    final String bT = MathInputSanitizer.termToLaTeX(b);
    final String cT = MathInputSanitizer.termToLaTeX(c);
    final String origLaTeX = '\\frac{1}{$aT} = \\frac{1}{$bT} $sign \\frac{1}{$cT}';

    String combinedRecip;
    String ans;
    String isoLine;

    if (t == a) {
      isoLine = '\\frac{1}{$aT} = \\frac{$cT $sign $bT}{$bT$cT}';
      combinedRecip = '\\frac{$bT$cT}{$cT $sign $bT}';
      ans = '$aT = $combinedRecip';
    } else if (t == b) {
      final String inv = sign == '+' ? '-' : '+';
      isoLine = '\\frac{1}{$bT} = \\frac{1}{$aT} $inv \\frac{1}{$cT} = \\frac{$cT $inv $aT}{$aT$cT}';
      combinedRecip = '\\frac{$aT$cT}{$cT $inv $aT}';
      ans = '$bT = $combinedRecip';
    } else if (t == c) {
      if (sign == '+') {
        isoLine = '\\frac{1}{$cT} = \\frac{1}{$aT} - \\frac{1}{$bT} = \\frac{$bT - $aT}{$aT$bT}';
        combinedRecip = '\\frac{$aT$bT}{$bT - $aT}';
      } else {
        isoLine = '\\frac{1}{$cT} = \\frac{1}{$bT} - \\frac{1}{$aT} = \\frac{$aT - $bT}{$aT$bT}';
        combinedRecip = '\\frac{$aT$bT}{$aT - $bT}';
      }
      ans = '$cT = $combinedRecip';
    } else {
      throw FormatException('Target letter "$t" must be one of $a, $b, or $c.');
    }

    final pipe = _buildPipelineTable([
      (op: 'Original Reciprocal Formula', eq: origLaTeX),
      (op: 'Isolate 1/$t & combine over LCD', eq: isoLine),
      (op: 'Invert (flip) both sides', eq: '\\mathbf{$ans}'),
    ]);

    return _buildResult(
      mode: 1,
      origLaTeX: origLaTeX,
      target: t,
      finalLaTeX: ans,
      pipeline: pipe,
      steps: [
        ChangeOfSubjectStep(
          title: 'Step 1: Isolate \$\\frac{1}{$t}\$ & Combine the Other Two Fractions',
          description:
          '• Move \$\\frac{1}{$t}\$ so it stands positively on the LHS, then combine the two fractions on the RHS using their Least Common Denominator (LCD).',
          mathLinesLaTeX: [isoLine],
        ),
        ChangeOfSubjectStep(
          title: 'Step 2: Take the Reciprocal (Flip Both Fractions)',
          description:
          '• Flipping both sides immediately gives \$$ans\$ cleanly without leaving any negative sign in the numerator!',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{$ans}'],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // TEMPLATE 4: SQUARE ROOT OF A FRACTION `L = K · √((Top1 ± Top2) / (Bot1 ± Bot2))`
  // Covers `x = √((n² - m²)/m)`, `T = 2π√((h² + k²)/(gh))`, `I = √(E/(R² + W²L²))`!
  // ---------------------------------------------------------------------------
  static ChangeOfSubjectResult _solveTemplateRadicalFraction({
    required String t,
    required String l,
    required String k,
    required String top1,
    required String top2,
    required String signTop,
    required String bot1,
    required String bot2,
    required String signBot,
  }) {
    if (l.isEmpty || top1.isEmpty || bot1.isEmpty) {
      throw const FormatException(
        'Please fill in Left side, Numerator (Top 1), and Denominator (Bottom 1).',
      );
    }

    final bool hasK = k.isNotEmpty && k != '1';
    final String lTex = MathInputSanitizer.termToLaTeX(l);
    final String kTex = hasK ? MathInputSanitizer.termToLaTeX(k) : '';
    final String t1Tex = MathInputSanitizer.termToLaTeX(top1);
    final String t2Tex = top2.isEmpty ? '' : MathInputSanitizer.termToLaTeX(top2);
    final String b1Tex = MathInputSanitizer.termToLaTeX(bot1);
    final String b2Tex = bot2.isEmpty ? '' : MathInputSanitizer.termToLaTeX(bot2);

    final String numTex = top2.isEmpty ? t1Tex : '$t1Tex $signTop $t2Tex';
    final String denTex = bot2.isEmpty ? b1Tex : '$b1Tex $signBot $b2Tex';
    final String origLaTeX = '$lTex = $kTex\\sqrt{\\frac{$numTex}{$denTex}}';

    if (l == t) {
      return _buildResult(
        mode: 2,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: origLaTeX,
        pipeline: _buildPipelineTable([(op: '$t is already the subject', eq: '\\mathbf{$origLaTeX}')]),
        steps: [
          ChangeOfSubjectStep(
            title: 'Already Isolated',
            description: '• \$$t\$ is already standing alone on the LHS.',
            mathLinesLaTeX: ['\\mathbf{$origLaTeX}'],
          ),
        ],
      );
    }

    final String lSq = _squareSymbolLaTeX(l);
    final String kSq = hasK ? _squareSymbolLaTeX(k) : '1';
    final String lhsSquared = hasK ? '\\frac{$lSq}{$kSq}' : lSq;

    // Step 1 & 2 common to every variable inside the radical:
    // Isolate √ -> Square both sides -> Cross-multiply:
    // lSq * (denTex) = kSq * (numTex)
    final exT1 = _extractFactor(top1, t);
    final exT2 = _extractFactor(top2, t);
    final exB1 = _extractFactor(bot1, t);
    final exB2 = _extractFactor(bot2, t);

    final bool inTop = exT1.found || exT2.found;
    final bool inBot = exB1.found || exB2.found;

    // SPECIAL CASE A (Your exact example!): Target appears squared in Top AND linear in Bottom!
    // e.g. x = √((n² - m²)/m), make m the subject! -> m*x² = n² - m² -> m² + x²m - n² = 0!
    if (inTop && inBot && bot2.isEmpty && !exB1.isSquared && (exT1.isSquared || exT2.isSquared)) {
      final bool isT2 = exT2.found;
      final String otherTop = isT2 ? t1Tex : t2Tex;
      final bool sqTermNegOnRHS = isT2 && signTop == '-';
      final String bCoeff = exB1.otherFactors == '1' ? lSq : '${exB1.otherFactors}$lSq';
      final String aCoeff = (isT2 ? exT2.otherFactors : exT1.otherFactors);
      final String aQuad = hasK
          ? (aCoeff == '1' ? kSq : '$kSq$aCoeff')
          : aCoeff;
      final String cQuad = hasK ? '$kSq$otherTop' : otherTop;

      // For x = √((n² - m²)/m) -> m² + x²m - n² = 0 => m = (-x² ± √(x⁴ + 4n²)) / 2
      final String quadEq = sqTermNegOnRHS
          ? '${aQuad == '1' ? '' : aQuad}${t}^2 + $bCoeff$t - $cQuad = 0'
          : '${aQuad == '1' ? '' : aQuad}${t}^2 - $bCoeff$t ${isT2 ? (signTop == '+' ? '+ $cQuad' : '- $cQuad') : (signTop == '+' ? '+ $cQuad' : '- $cQuad')} = 0';

      final String ansLaTeX = sqTermNegOnRHS && aQuad == '1'
          ? '$t = \\frac{-$bCoeff \\pm \\sqrt{($bCoeff)^2 + 4$cQuad}}{2}'
          : '$t = \\frac{${sqTermNegOnRHS ? '-$bCoeff' : bCoeff} \\pm \\sqrt{($bCoeff)^2 + 4($aQuad)($cQuad)}}{2($aQuad)}';

      final pipe = _buildPipelineTable([
        (op: 'Original Formula', eq: origLaTeX),
        if (hasK) (op: 'Divide both sides by $kTex', eq: '\\frac{$lTex}{$kTex} = \\sqrt{\\frac{$numTex}{$denTex}}'),
        (op: 'Square both sides to remove √', eq: '$lhsSquared = \\frac{$numTex}{$denTex}'),
        (op: 'Cross-multiply by $denTex', eq: '$bCoeff$t = ${hasK ? '$kSq($numTex)' : numTex}'),
        (op: 'Rearrange into quadratic in $t', eq: quadEq),
        (op: 'Apply Quadratic Formula', eq: '\\mathbf{$ansLaTeX}'),
      ]);

      return _buildResult(
        mode: 2,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ansLaTeX,
        pipeline: pipe,
        steps: [
          ChangeOfSubjectStep(
            title: 'Step 1: Square Both Sides & Clear the Denominator (\$$denTex\$)',
            description:
            '• ${hasK ? 'Divide by \$$kTex\$ first, then square' : 'Square'} both sides to remove the square root, then multiply both sides by \$$denTex\$.',
            mathLinesLaTeX: [
              '$lhsSquared = \\frac{$numTex}{$denTex}',
              '$bCoeff$t = ${hasK ? '$kSq($numTex)' : numTex}',
            ],
          ),
          ChangeOfSubjectStep(
            title: 'Step 2: Collect All Terms into a Standard Quadratic Equation in \$$t\$',
            description:
            '• Because \$$t\$ appears as BOTH \$${t}^2\$ and \$$t\$, bring every term onto the LHS to form \$a${t}^2 + b$t + c = 0\$.',
            mathLinesLaTeX: [quadEq],
          ),
          ChangeOfSubjectStep(
            title: 'Step 3: Solve for \$$t\$ Using the Quadratic Formula',
            description:
            '• Substitute the coefficients into \$$t = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}\$ to make \$$t\$ the subject!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{$ansLaTeX}'],
          ),
        ],
      );
    }

    // CASE B: Target appears ONLY in Numerator (Top1 or Top2) — e.g. x = √((n² - m²)/m), make n the subject!
    if (inTop && !inBot) {
      final bool isT1 = exT1.found;
      final ex = isT1 ? exT1 : exT2;
      final String otherTop = isT1 ? t2Tex : t1Tex;

      final String lhsCross = hasK ? '\\frac{$lSq($denTex)}{$kSq}' : '$denTex$lSq';
      String isolatedTerm;
      if (otherTop.isEmpty) {
        isolatedTerm = lhsCross;
      } else if (isT1) {
        final String inv = signTop == '+' ? '-' : '+';
        isolatedTerm = '$lhsCross $inv $otherTop';
      } else {
        isolatedTerm =
        signTop == '+' ? '$lhsCross - $otherTop' : '$otherTop - $lhsCross';
      }

      final String divided = ex.otherFactors == '1'
          ? isolatedTerm
          : '\\frac{$isolatedTerm}{${ex.otherFactors}}';
      final String ansLaTeX =
      ex.isSquared ? '$t = \\pm\\sqrt{$divided}' : '$t = $divided';

      final pipe = _buildPipelineTable([
        (op: 'Original Formula', eq: origLaTeX),
        if (hasK)
          (op: 'Divide both sides by $kTex (Isolate √)', eq: '\\frac{$lTex}{$kTex} = \\sqrt{\\frac{$numTex}{$denTex}}'),
        (op: 'Square both sides to remove √', eq: '$lhsSquared = \\frac{$numTex}{$denTex}'),
        (op: 'Multiply both sides by $denTex', eq: '$lhsCross = $numTex'),
        if (otherTop.isNotEmpty)
          (op: 'Isolate the $t-term', eq: '${ex.otherFactors == '1' ? '' : ex.otherFactors}${ex.isSquared ? '${t}^2' : t} = $isolatedTerm'),
        if (ex.otherFactors != '1')
          (op: 'Divide both sides by ${ex.otherFactors}', eq: '${ex.isSquared ? '${t}^2' : t} = $divided'),
        if (ex.isSquared)
          (op: 'Take square root of both sides', eq: '\\mathbf{$ansLaTeX}'),
      ]);

      return _buildResult(
        mode: 2,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ansLaTeX,
        pipeline: pipe,
        steps: [
          ChangeOfSubjectStep(
            title: 'Step 1: ${hasK ? 'Isolate the Radical & ' : ''}Square Both Sides',
            description: hasK
                ? '• First divide both sides by \$$kTex\$, then square both sides so the square root sign disappears completely.'
                : '• Square both sides to remove the square root sign: \$$lhsSquared = \\frac{$numTex}{$denTex}\$.',
            mathLinesLaTeX: ['$lhsSquared = \\frac{$numTex}{$denTex}'],
          ),
          ChangeOfSubjectStep(
            title: 'Step 2: Multiply Both Sides by the Denominator (\$$denTex\$)',
            description:
            '• Clear the fraction by multiplying both sides by \$$denTex\$: \$$lhsCross = $numTex\$.',
            mathLinesLaTeX: ['$lhsCross = $numTex'],
          ),
          ChangeOfSubjectStep(
            title: 'Step 3: Isolate \$${ex.isSquared ? '${t}^2' : t}\$${ex.isSquared ? ' & Take the Square Root' : ''}',
            description: ex.isSquared
                ? '• Move \$$otherTop\$ to the other side to isolate \$${t}^2 = $divided\$, then take the square root of both sides: \$$ansLaTeX\$.'
                : '• Move the remaining terms across to leave \$$t\$ alone on the LHS.',
            mathLinesLaTeX: [
              '${ex.isSquared ? '${t}^2' : t} = $divided',
              '\\therefore \\; \\mathbf{$ansLaTeX}',
            ],
          ),
        ],
      );
    }

    // CASE C: Target appears ONLY in Denominator (Bot1 or Bot2) — e.g. T = 2π√((h²+k²)/(gh)) make g, OR I = √(E/(R²+W²L²)) make R!
    if (inBot && !inTop) {
      final bool isB1 = exB1.found;
      final ex = isB1 ? exB1 : exB2;
      final String otherBot = isB1 ? b2Tex : b1Tex;

      final String rhsFrac = hasK
          ? '\\frac{$kSq($numTex)}{$lSq}'
          : '\\frac{$numTex}{$lSq}';

      String isolatedTerm;
      if (otherBot.isEmpty) {
        isolatedTerm = rhsFrac;
      } else if (isB1) {
        final String inv = signBot == '+' ? '-' : '+';
        isolatedTerm = '$rhsFrac $inv $otherBot';
      } else {
        isolatedTerm =
        signBot == '+' ? '$rhsFrac - $otherBot' : '$otherBot - $rhsFrac';
      }

      final String divided = ex.otherFactors == '1'
          ? isolatedTerm
          : (otherBot.isEmpty
          ? (hasK
          ? '\\frac{$kSq($numTex)}{${ex.otherFactors}$lSq}'
          : '\\frac{$numTex}{${ex.otherFactors}$lSq}')
          : '\\frac{$isolatedTerm}{${ex.otherFactors}}');
      final String ansLaTeX =
      ex.isSquared ? '$t = \\pm\\sqrt{$divided}' : '$t = $divided';

      final pipe = _buildPipelineTable([
        (op: 'Original Formula', eq: origLaTeX),
        if (hasK)
          (op: 'Divide both sides by $kTex (Isolate √)', eq: '\\frac{$lTex}{$kTex} = \\sqrt{\\frac{$numTex}{$denTex}}'),
        (op: 'Square both sides to remove √', eq: '$lhsSquared = \\frac{$numTex}{$denTex}'),
        (op: 'Cross-multiply & divide by $lSq', eq: '$denTex = $rhsFrac'),
        if (otherBot.isNotEmpty)
          (op: 'Isolate the $t-term', eq: '${ex.otherFactors == '1' ? '' : ex.otherFactors}${ex.isSquared ? '${t}^2' : t} = $isolatedTerm'),
        if (ex.otherFactors != '1')
          (op: 'Divide both sides by ${ex.otherFactors}', eq: '${ex.isSquared ? '${t}^2' : t} = $divided'),
        if (ex.isSquared)
          (op: 'Take square root of both sides', eq: '\\mathbf{$ansLaTeX}'),
      ]);

      return _buildResult(
        mode: 2,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ansLaTeX,
        pipeline: pipe,
        steps: [
          ChangeOfSubjectStep(
            title: 'Step 1: ${hasK ? 'Divide by \$$kTex\$ & ' : ''}Square Both Sides',
            description:
            '• Remove the square root by squaring both sides: \$$lhsSquared = \\frac{$numTex}{$denTex}\$.',
            mathLinesLaTeX: ['$lhsSquared = \\frac{$numTex}{$denTex}'],
          ),
          ChangeOfSubjectStep(
            title: 'Step 2: Bring the Denominator Up by Cross-Multiplying',
            description:
            '• Swap \$$lSq\$ with \$($denTex)\$ to obtain \$$denTex = $rhsFrac\$.',
            mathLinesLaTeX: ['$denTex = $rhsFrac'],
          ),
          ChangeOfSubjectStep(
            title: 'Step 3: Isolate \$$t\$ Completely',
            description: ex.isSquared
                ? '• Isolate \$${t}^2 = $divided\$, then take the square root of both sides: \$$ansLaTeX\$.'
                : '• Divide through by the remaining factor(s) to get \$$ansLaTeX\$.',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{$ansLaTeX}'],
          ),
        ],
      );
    }

    throw FormatException(
      'Could not isolate "$t" automatically. Make sure "$t" is placed in one of the formula boxes.',
    );
  }

  // ===========================================================================
  // MASTER ROUTER (PRESETS, AI VISION & QUICK-TYPE EQUATIONS)
  // ===========================================================================
  static ChangeOfSubjectResult solve({
    required int mode,
    required String formulaKey,
    required String targetSubject,
    String customEquation = '',
    String subValues = '',
  }) {
    try {
      final String target = targetSubject.trim();
      if (target.isEmpty) {
        throw const FormatException(
          'Please select or enter the target letter to make the subject (e.g. u, a, t, n, r, or g).',
        );
      }

      String resolvedKey = formulaKey.trim();
      final String sanitizedEq = MathInputSanitizer.sanitize(customEquation);
      final String eqNorm = sanitizedEq.replaceAll(' ', '').toLowerCase();

      if (resolvedKey.isEmpty || resolvedKey == 'custom') {
        resolvedKey = _detectArchetypeFromCustom(eqNorm, mode);
      }

      if (mode == 3) {
        return _solveWordProblem(resolvedKey, target, subValues);
      }

      switch (resolvedKey) {
        case 'v_u_at':
          return _solveVelocity(target);
        case 'y_mx_c':
          return _solveStraightLine(target);
        case 't_3p_r_s':
          return _solveWaecT3PrS(target);
        case 'v_pih2_r_h3':
          return _solveWaecVpih2(target);
        case 's_ap_series':
          return _solveApSeries(target);
        case 'r_st':
          return _solveRSt(target);
        case 'lens_minus':
          return _solveLensMinus(target);
        case 'i_ne_rnr':
          return _solveWaecCurrentI(target);
        case 'xab_yba':
          return _solveXabYba(target);
        case 'ay_az_1':
          return _solveAyAz1(target);
        case 'ax_bcx':
          return _solveAxBcx(target);
        case 'rad_n2_m2_m':
          return _solveTemplateRadicalFraction(
            t: target,
            l: 'x',
            k: '1',
            top1: 'n^2',
            top2: 'm^2',
            signTop: '-',
            bot1: 'm',
            bot2: '',
            signBot: '+',
          );
        case 'pendulum_g':
          return _solvePendulumG(target);
        case 'waec_impedance':
          return _solveWaecImpedance(target);
        case 'waec_t_pq':
          return _solveWaecTPq(target);
        case 'sqrt_x2a2_3a':
          return _solveSqrtX2A2(target);
        case 'energy_v':
          return _solveEnergySymbolic(target);
        default:
          return _solveGeneralCustomFormula(mode, sanitizedEq, target);
      }
    } catch (e) {
      return ChangeOfSubjectResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your formula and target letter and try again.',
      );
    }
  }

  static String _detectArchetypeFromCustom(String norm, int mode) {
    if (norm == 'v=u+at' || norm == 'u+at=v') return 'v_u_at';
    if (norm == 'y=mx+c' || norm == 'mx+c=y') return 'y_mx_c';
    if (norm.contains('3p/r+s')) return 't_3p_r_s';
    if (norm.contains('h^2') && norm.contains('h/3')) return 'v_pih2_r_h3';
    if (norm.contains('(n/2)') && norm.contains('(n-1)d')) return 's_ap_series';
    if (norm.contains('(s+t)/(st)') || norm.contains('(s+t)/st')) return 'r_st';
    if (norm == '1/u=1/f-1/v') return 'lens_minus';
    if (norm.contains('ne/(r+nr)')) return 'i_ne_rnr';
    if (norm == 'x(a-b)=y(b+a)') return 'xab_yba';
    if (norm == 'a/y+a/z=1') return 'ay_az_1';
    if (norm == 'ax=b(c+x)') return 'ax_bcx';
    if (norm.contains('n^2-m^2') && norm.contains('/m')) return 'rad_n2_m2_m';
    if (norm.contains('h^2+k^2') && norm.contains('gh')) return 'pendulum_g';
    if (norm.contains('w^2') && norm.contains('l^2')) return 'waec_impedance';
    if (norm.contains('pq/r') && norm.contains('r^2')) return 'waec_t_pq';
    if (norm.contains('sqrt(x^2+a^2)=3a')) return 'sqrt_x2a2_3a';
    if (norm.contains('mv^2/2+mgh')) return 'energy_v';
    return 'custom';
  }

  // ===========================================================================
  // MODE 0–2 ARCHETYPES
  // ===========================================================================
  static ChangeOfSubjectResult _solveVelocity(String target) {
    final String t = target.toLowerCase();
    if (t == 'u') {
      final pipe = _buildPipelineTable([
        (op: 'Original Formula', eq: 'v = u + at'),
        (op: 'Subtract at from both sides', eq: 'v - at = u + at - at'),
        (op: 'Simplify RHS', eq: 'v - at = u'),
        (op: 'Swap LHS & RHS (Subject on left)', eq: '\\mathbf{u = v - at}'),
      ]);
      return _buildResult(
        mode: 0,
        origLaTeX: 'v = u + at',
        target: 'u',
        finalLaTeX: 'u = v - at',
        pipeline: pipe,
        steps: const [
          ChangeOfSubjectStep(
            title: 'Step 1: Identify the Term Attached to \$u\$',
            description:
            '• In \$v = u + at\$, the term \$+at\$ is added to \$u\$. Subtract \$at\$ from BOTH sides.',
            mathLinesLaTeX: ['v - at = u + at - at', 'v - at = u'],
          ),
          ChangeOfSubjectStep(
            title: 'Step 2: Write the Subject \$u\$ on the Left-Hand Side (LHS)',
            description: '• Write the subject alone on the LHS: \$u = v - at\$.',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{u = v - at}'],
          ),
        ],
      );
    } else if (t == 'a' || t == 't') {
      final String other = t == 'a' ? 't' : 'a';
      final pipe = _buildPipelineTable([
        (op: 'Original Formula', eq: 'v = u + at'),
        (op: 'Subtract u from both sides', eq: 'v - u = u - u + at'),
        (op: 'Simplify', eq: 'v - u = at'),
        (op: 'Divide both sides by $other', eq: '\\frac{v - u}{$other} = \\frac{at}{$other}'),
        (op: 'Cancel $other & write $t on LHS', eq: '\\mathbf{$t = \\frac{v - u}{$other}}'),
      ]);
      return _buildResult(
        mode: 0,
        origLaTeX: 'v = u + at',
        target: t,
        finalLaTeX: '$t = \\frac{v - u}{$other}',
        pipeline: pipe,
        steps: [
          const ChangeOfSubjectStep(
            title: 'Step 1: Isolate the Product Term (\$at\$) by Subtracting \$u\$',
            description:
            '• Subtract \$u\$ from both sides first: \$v - u = at\$.',
            mathLinesLaTeX: ['v - u = u + at - u', 'v - u = at'],
          ),
          ChangeOfSubjectStep(
            title: 'Step 2: Divide Both Sides by \$$other\$ to Isolate \$$t\$',
            description: '• Divide both sides by \$$other\$ and cancel \$$other\$ on the RHS.',
            mathLinesLaTeX: [
              '\\frac{v - u}{$other} = \\frac{at}{$other}',
              '\\therefore \\; \\mathbf{$t = \\frac{v - u}{$other}}',
            ],
          ),
        ],
      );
    }
    throw const FormatException('For v = u + at, choose target letter u, a, or t.');
  }

  static ChangeOfSubjectResult _solveStraightLine(String target) {
    final String t = target.toLowerCase();
    if (t == 'x' || t == 'm') {
      final String other = t == 'x' ? 'm' : 'x';
      final pipe = _buildPipelineTable([
        (op: 'Original Formula', eq: 'y = mx + c'),
        (op: 'Subtract c from both sides', eq: 'y - c = mx'),
        (op: 'Divide both sides by $other', eq: '\\frac{y - c}{$other} = $t'),
        (op: 'Write $t on LHS', eq: '\\mathbf{$t = \\frac{y - c}{$other}}'),
      ]);
      return _buildResult(
        mode: 0,
        origLaTeX: 'y = mx + c',
        target: t,
        finalLaTeX: '$t = \\frac{y - c}{$other}',
        pipeline: pipe,
        steps: [
          const ChangeOfSubjectStep(
            title: 'Step 1: Subtract \$c\$ from Both Sides',
            description: '• Remove the added constant \$c\$ first: \$y - c = mx\$.',
            mathLinesLaTeX: ['y - c = mx + c - c', 'y - c = mx'],
          ),
          ChangeOfSubjectStep(
            title: 'Step 2: Divide Both Sides by \$$other\$',
            description: '• Divide both sides by \$$other\$ so \$$t\$ stands alone on the LHS.',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{$t = \\frac{y - c}{$other}}'],
          ),
        ],
      );
    }
    final pipe = _buildPipelineTable([
      (op: 'Original Formula', eq: 'y = mx + c'),
      (op: 'Subtract mx from both sides', eq: 'y - mx = c'),
      (op: 'Write c on LHS', eq: '\\mathbf{c = y - mx}'),
    ]);
    return _buildResult(
      mode: 0,
      origLaTeX: 'y = mx + c',
      target: 'c',
      finalLaTeX: 'c = y - mx',
      pipeline: pipe,
      steps: const [
        ChangeOfSubjectStep(
          title: 'Step 1: Subtract \$mx\$ from Both Sides',
          description: '• Subtract \$mx\$ from both sides to isolate \$c\$: \$c = y - mx\$.',
          mathLinesLaTeX: ['y - mx = c \\implies \\mathbf{c = y - mx}'],
        ),
      ],
    );
  }

  static ChangeOfSubjectResult _solveWaecT3PrS(String target) {
    return _solveTemplateFractionPlusTerm(
      t: target,
      l: 't',
      top: '3P',
      bot: 'r',
      term: 'S',
      sign: '+',
    );
  }

  static ChangeOfSubjectResult _solveWaecVpih2(String target) {
    final pipe = _buildPipelineTable([
      (op: 'Original WAEC Formula', eq: 'V = \\pi h^2\\left(r - \\frac{h}{3}\\right)'),
      (op: 'Divide both sides by πh²', eq: '\\frac{V}{\\pi h^2} = r - \\frac{h}{3}'),
      (op: 'Add h/3 to both sides', eq: '\\frac{V}{\\pi h^2} + \\frac{h}{3} = r'),
      (op: 'Write r on LHS (or combine LCD)', eq: '\\mathbf{r = \\frac{V}{\\pi h^2} + \\frac{h}{3} = \\frac{3V + \\pi h^3}{3\\pi h^2}}'),
    ]);
    return _buildResult(
      mode: 0,
      origLaTeX: 'V = \\pi h^2\\left(r - \\frac{h}{3}\\right)',
      target: 'r',
      finalLaTeX: 'r = \\frac{V}{\\pi h^2} + \\frac{h}{3}',
      pipeline: pipe,
      steps: const [
        ChangeOfSubjectStep(
          title: 'Step 1: Divide Both Sides by \$\\pi h^2\$ to Free the Bracket',
          description:
          '• Dividing both sides by \$\\pi h^2\$ removes the outer bracket cleanly.',
          mathLinesLaTeX: ['\\frac{V}{\\pi h^2} = r - \\frac{h}{3}'],
        ),
        ChangeOfSubjectStep(
          title: 'Step 2: Add \$\\frac{h}{3}\$ to Both Sides',
          description: '• Add \$\\frac{h}{3}\$ to both sides to isolate \$r\$.',
          mathLinesLaTeX: [
            'r = \\frac{V}{\\pi h^2} + \\frac{h}{3}',
            '\\text{Single fraction form: } \\mathbf{r = \\frac{3V + \\pi h^3}{3\\pi h^2}}',
          ],
        ),
      ],
    );
  }

  static ChangeOfSubjectResult _solveApSeries(String target) {
    final pipe = _buildPipelineTable([
      (op: 'Original Formula', eq: 'S = \\frac{n}{2}[2a + (n - 1)d]'),
      (op: 'Multiply both sides by 2', eq: '2S = n[2a + (n - 1)d]'),
      (op: 'Divide both sides by n', eq: '\\frac{2S}{n} = 2a + (n - 1)d'),
      (op: 'Subtract 2a from both sides', eq: '\\frac{2S}{n} - 2a = (n - 1)d'),
      (op: 'Divide by (n − 1)', eq: '\\mathbf{d = \\frac{2S - 2an}{n(n - 1)}}'),
    ]);
    return _buildResult(
      mode: 0,
      origLaTeX: 'S = \\frac{n}{2}[2a + (n - 1)d]',
      target: 'd',
      finalLaTeX: 'd = \\frac{2S - 2an}{n(n - 1)}',
      pipeline: pipe,
      steps: const [
        ChangeOfSubjectStep(
          title: 'Step 1: Clear the Fraction \$\\frac{n}{2}\$',
          description: '• Multiply both sides by 2, then divide both sides by \$n\$.',
          mathLinesLaTeX: ['2S = n[2a + (n - 1)d]', '\\frac{2S}{n} = 2a + (n - 1)d'],
        ),
        ChangeOfSubjectStep(
          title: 'Step 2: Subtract \$2a\$ & Divide by \$(n - 1)\$',
          description: '• Subtract \$2a\$ and divide both sides by \$(n - 1)\$.',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{d = \\frac{2S - 2an}{n(n - 1)}}'],
        ),
      ],
    );
  }

  static ChangeOfSubjectResult _solveRSt(String target) {
    return _solveTemplateRepeatedFraction(
      t: target,
      l: 'r',
      top1: 's',
      top2: 't',
      signTop: '+',
      bot1: 'st',
      bot2: '',
      signBot: '+',
    );
  }

  static ChangeOfSubjectResult _solveLensMinus(String target) {
    return _solveTemplateReciprocal(
      t: target,
      a: 'u',
      b: 'f',
      c: 'v',
      sign: '-',
    );
  }

  static ChangeOfSubjectResult _solveWaecCurrentI(String target) {
    return _solveTemplateRepeatedFraction(
      t: target,
      l: 'I',
      top1: 'nE',
      top2: '',
      signTop: '+',
      bot1: 'R',
      bot2: 'nr',
      signBot: '+',
    );
  }

  static ChangeOfSubjectResult _solveXabYba(String target) {
    final pipe = _buildPipelineTable([
      (op: 'Original Formula', eq: 'x(a - b) = y(b + a)'),
      (op: 'Expand both brackets', eq: 'ax - bx = by + ay'),
      (op: 'Collect a-terms on LHS, others on RHS', eq: 'ax - ay = by + bx'),
      (op: 'Factorise a on LHS (and b on RHS)', eq: 'a(x - y) = b(x + y)'),
      (op: 'Divide both sides by (x − y)', eq: '\\mathbf{a = \\frac{b(x + y)}{x - y}}'),
    ]);
    return _buildResult(
      mode: 1,
      origLaTeX: 'x(a - b) = y(b + a)',
      target: 'a',
      finalLaTeX: 'a = \\frac{b(x + y)}{x - y}',
      pipeline: pipe,
      steps: const [
        ChangeOfSubjectStep(
          title: 'Step 1: Expand Both Brackets Completely',
          description: '• Multiply out both sides: \$ax - bx = by + ay\$.',
          mathLinesLaTeX: ['ax - bx = by + ay'],
        ),
        ChangeOfSubjectStep(
          title: 'Step 2: Collect All \$a\$-Terms on LHS & Factorise \$a\$',
          description: '• Subtract \$ay\$ and add \$bx\$ to both sides, then divide by \$(x - y)\$.',
          mathLinesLaTeX: ['a(x - y) = b(x + y)', '\\therefore \\; \\mathbf{a = \\frac{b(x + y)}{x - y}}'],
        ),
      ],
    );
  }

  static ChangeOfSubjectResult _solveAyAz1(String target) {
    final pipe = _buildPipelineTable([
      (op: 'Original Formula', eq: '\\frac{a}{y} + \\frac{a}{z} = 1'),
      (op: 'Multiply every term by LCD (yz)', eq: 'az + ay = yz'),
      (op: 'Factorise out a on LHS', eq: 'a(z + y) = yz'),
      (op: 'Divide both sides by (y + z)', eq: '\\mathbf{a = \\frac{yz}{y + z}}'),
    ]);
    return _buildResult(
      mode: 1,
      origLaTeX: '\\frac{a}{y} + \\frac{a}{z} = 1',
      target: 'a',
      finalLaTeX: 'a = \\frac{yz}{y + z}',
      pipeline: pipe,
      steps: const [
        ChangeOfSubjectStep(
          title: 'Step 1: Clear Denominators Using LCD = \$yz\$',
          description: '• Multiply every term by \$yz\$: \$az + ay = yz\$.',
          mathLinesLaTeX: ['az + ay = yz'],
        ),
        ChangeOfSubjectStep(
          title: 'Step 2: Factorise \$a\$ & Divide by \$(y + z)\$',
          description: '• Pull \$a\$ out of both terms: \$a(y + z) = yz \\implies a = \\frac{yz}{y + z}\$.',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{a = \\frac{yz}{y + z}}'],
        ),
      ],
    );
  }

  static ChangeOfSubjectResult _solveAxBcx(String target) {
    final pipe = _buildPipelineTable([
      (op: 'Original Formula', eq: 'ax = b(c + x)'),
      (op: 'Expand RHS bracket', eq: 'ax = bc + bx'),
      (op: 'Subtract bx from both sides', eq: 'ax - bx = bc'),
      (op: 'Factorise x out on LHS', eq: 'x(a - b) = bc'),
      (op: 'Divide both sides by (a − b)', eq: '\\mathbf{x = \\frac{bc}{a - b}}'),
    ]);
    return _buildResult(
      mode: 1,
      origLaTeX: 'ax = b(c + x)',
      target: 'x',
      finalLaTeX: 'x = \\frac{bc}{a - b}',
      pipeline: pipe,
      steps: const [
        ChangeOfSubjectStep(
          title: 'Step 1: Expand Bracket & Collect \$x\$-Terms on LHS',
          description: '• Expand \$b(c + x) = bc + bx\$, then subtract \$bx\$ from both sides.',
          mathLinesLaTeX: ['ax = bc + bx', 'ax - bx = bc'],
        ),
        ChangeOfSubjectStep(
          title: 'Step 2: Factorise \$x\$ & Divide by \$(a - b)\$',
          description: '• Factor out \$x\$ to get \$x(a - b) = bc\$, then divide both sides by \$(a - b)\$.',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{x = \\frac{bc}{a - b}}'],
        ),
      ],
    );
  }

  static ChangeOfSubjectResult _solvePendulumG(String target) {
    return _solveTemplateRadicalFraction(
      t: target,
      l: 'T',
      k: '2pi',
      top1: 'h^2',
      top2: 'k^2',
      signTop: '+',
      bot1: 'gh',
      bot2: '',
      signBot: '+',
    );
  }

  static ChangeOfSubjectResult _solveWaecImpedance(String target) {
    return _solveTemplateRadicalFraction(
      t: target,
      l: 'I',
      k: '1',
      top1: 'E',
      top2: '',
      signTop: '+',
      bot1: 'R^2',
      bot2: 'W^2L^2',
      signBot: '+',
    );
  }

  static ChangeOfSubjectResult _solveWaecTPq(String target) {
    final pipe = _buildPipelineTable([
      (op: 'Original WAEC Formula', eq: 't = \\sqrt{\\frac{pq}{r} - r^2q}'),
      (op: 'Square both sides', eq: 't^2 = \\frac{pq}{r} - r^2q'),
      (op: 'Multiply every term by r', eq: 'rt^2 = pq - r^3q'),
      (op: 'Factorise q out on RHS', eq: 'rt^2 = q(p - r^3)'),
      (op: 'Divide both sides by (p − r³)', eq: '\\mathbf{q = \\frac{rt^2}{p - r^3}}'),
    ]);
    return _buildResult(
      mode: 2,
      origLaTeX: 't = \\sqrt{\\frac{pq}{r} - r^2q}',
      target: 'q',
      finalLaTeX: 'q = \\frac{rt^2}{p - r^3}',
      pipeline: pipe,
      steps: const [
        ChangeOfSubjectStep(
          title: 'Step 1: Square Both Sides & Multiply Through by \$r\$',
          description: '• Square both sides, then multiply EVERY term by \$r\$: \$rt^2 = pq - r^3q\$.',
          mathLinesLaTeX: ['t^2 = \\frac{pq}{r} - r^2q', 'rt^2 = pq - r^3q'],
        ),
        ChangeOfSubjectStep(
          title: 'Step 2: Factorise Out \$q\$ & Divide by \$(p - r^3)\$',
          description: '• Factor \$q\$ from both terms on the RHS and divide by \$(p - r^3)\$.',
          mathLinesLaTeX: ['rt^2 = q(p - r^3)', '\\therefore \\; \\mathbf{q = \\frac{rt^2}{p - r^3}}'],
        ),
      ],
    );
  }

  static ChangeOfSubjectResult _solveSqrtX2A2(String target) {
    final pipe = _buildPipelineTable([
      (op: 'Original Formula', eq: '\\sqrt{x^2 + a^2} = 3a'),
      (op: 'Square both sides (note: (3a)² = 9a²)', eq: 'x^2 + a^2 = 9a^2'),
      (op: 'Subtract a² from both sides', eq: 'x^2 = 9a^2 - a^2 = 8a^2'),
      (op: 'Divide both sides by 8', eq: 'a^2 = \\frac{x^2}{8}'),
      (op: 'Take square root of both sides', eq: '\\mathbf{a = \\pm\\sqrt{\\frac{x^2}{8}} = \\pm\\frac{x}{2\\sqrt{2}}}'),
    ]);
    return _buildResult(
      mode: 2,
      origLaTeX: '\\sqrt{x^2 + a^2} = 3a',
      target: 'a',
      finalLaTeX: 'a = \\pm\\sqrt{\\frac{x^2}{8}}',
      pipeline: pipe,
      steps: const [
        ChangeOfSubjectStep(
          title: 'Step 1: Square Both Sides Carefully',
          description: '• Remember: squaring \$3a\$ gives \$(3a)^2 = 9a^2\$.',
          mathLinesLaTeX: ['x^2 + a^2 = 9a^2'],
        ),
        ChangeOfSubjectStep(
          title: 'Step 2: Collect \$a^2\$ Terms, Divide by 8 & Take Square Root',
          description: '• Subtract \$a^2\$: \$8a^2 = x^2\$, divide by 8, and take the square root.',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{a = \\pm\\sqrt{\\frac{x^2}{8}}}'],
        ),
      ],
    );
  }

  static ChangeOfSubjectResult _solveEnergySymbolic(String target) {
    return _solveTemplateFractionPlusTerm(
      t: target,
      l: 'E',
      top: 'mv^2',
      bot: '2',
      term: 'mgh',
      sign: '+',
    );
  }

  static ChangeOfSubjectResult _solveGeneralCustomFormula(
      int mode,
      String rawEq,
      String target,
      ) {
    final String cleaned = MathInputSanitizer.sanitize(rawEq);
    if (!cleaned.contains('=')) {
      throw const FormatException(
        'Please use one of the Visual Shape Cards above or include an "=" sign.',
      );
    }

    final List<String> sides = cleaned.split('=');
    if (sides.length != 2) {
      throw const FormatException('Please enter a single equation with one "=".');
    }

    final String lhs = sides[0].trim();
    final String rhs = sides[1].trim();
    final String t = target.trim();

    // Auto-route radical fraction expressions like x = sqrt((n^2 - m^2)/m)
    final RegExp radFracReg = RegExp(
      r'^([^=]+)=\s*([a-zA-Z0-9*]*)\s*sqrt\(\s*\(?([^()]+)\)?\s*/\s*\(?([^()]+)\)?\s*\)$',
      caseSensitive: false,
    );
    final Match? rfm = radFracReg.firstMatch(cleaned.replaceAll(' ', ''));
    if (rfm != null) {
      final String lPart = rfm.group(1)!;
      final String kPart = rfm.group(2)!.replaceAll('*', '');
      final String numStr = rfm.group(3)!;
      final String denStr = rfm.group(4)!;

      final Match? numBin = RegExp(r'^([^+-]+)([+-])([^+-]+)$').firstMatch(numStr);
      final Match? denBin = RegExp(r'^([^+-]+)([+-])([^+-]+)$').firstMatch(denStr);
      return _solveTemplateRadicalFraction(
        t: t,
        l: lPart,
        k: kPart.isEmpty ? '1' : kPart,
        top1: numBin != null ? numBin.group(1)! : numStr,
        top2: numBin != null ? numBin.group(3)! : '',
        signTop: numBin != null ? numBin.group(2)! : '+',
        bot1: denBin != null ? denBin.group(1)! : denStr,
        bot2: denBin != null ? denBin.group(3)! : '',
        signBot: denBin != null ? denBin.group(2)! : '+',
      );
    }

    // Simple addition/subtraction: a + b = c
    final RegExp addSubReg = RegExp(r'^([a-zA-Z0-9]+)\s*([+-])\s*([a-zA-Z0-9]+)$');
    if (lhs.contains(t) && !rhs.contains(t)) {
      final Match? m = addSubReg.firstMatch(lhs);
      if (m != null && m.group(1) == t) {
        final String op = m.group(2)!;
        final String p2 = m.group(3)!;
        final String inv = op == '+' ? '-' : '+';
        final String ans = '$t = $rhs $inv $p2';
        return _buildResult(
          mode: mode,
          origLaTeX: '$lhs = $rhs',
          target: t,
          finalLaTeX: ans,
          pipeline: _buildPipelineTable([
            (op: 'Original Formula', eq: '$lhs = $rhs'),
            (op: '${op == '+' ? 'Subtract' : 'Add'} $p2 on both sides', eq: '\\mathbf{$ans}'),
          ]),
          steps: [
            ChangeOfSubjectStep(
              title: 'Step 1: Apply the Inverse Operation to Both Sides',
              description:
              '• ${op == '+' ? 'Subtract' : 'Add'} \$$p2\$ on both sides: \$$ans\$.',
              mathLinesLaTeX: ['\\therefore \\; \\mathbf{$ans}'],
            ),
          ],
        );
      }

      // Linear ax + b = d
      final RegExp linReg = RegExp(
        r'^([a-zA-Z0-9]+)\*?' + RegExp.escape(t) + r'\s*([+-])\s*([a-zA-Z0-9]+)$',
      );
      final Match? lm = linReg.firstMatch(lhs);
      if (lm != null) {
        final String coeff = lm.group(1)!;
        final String op = lm.group(2)!;
        final String constant = lm.group(3)!;
        final String inv = op == '+' ? '-' : '+';
        final String ans = '$t = \\frac{$rhs $inv $constant}{$coeff}';
        return _buildResult(
          mode: mode,
          origLaTeX: '$lhs = $rhs',
          target: t,
          finalLaTeX: ans,
          pipeline: _buildPipelineTable([
            (op: 'Original Formula', eq: '$lhs = $rhs'),
            (op: '${op == '+' ? 'Subtract' : 'Add'} $constant on both sides', eq: '$coeff$t = $rhs $inv $constant'),
            (op: 'Divide both sides by $coeff', eq: '\\mathbf{$ans}'),
          ]),
          steps: [
            ChangeOfSubjectStep(
              title: 'Step 1: Isolate \$$coeff$t\$ & Divide by \$$coeff\$',
              description: '• Move \$$constant\$ across, then divide both sides by \$$coeff\$.',
              mathLinesLaTeX: ['$coeff$t = $rhs $inv $constant', '\\therefore \\; \\mathbf{$ans}'],
            ),
          ],
        );
      }
    }

    throw const FormatException(
      'Tip: Pick one of the Visual Formula Shape Cards above so you never have to type syntax!',
    );
  }

  // ===========================================================================
  // MODE 3: WORD PROBLEMS — REARRANGE + EXACT NUMERICAL SUBSTITUTION
  // ===========================================================================
  static ChangeOfSubjectResult _solveWordProblem(
      String key,
      String target,
      String rawSubValues,
      ) {
    final Map<String, String> vals = _parseKeyValues(rawSubValues);

    if (key == 'wp_cone') {
      final _CosFrac vFrac = _CosFrac.parse(vals['v'] ?? '898 1/3');
      final _CosFrac hFrac = _CosFrac.parse(vals['h'] ?? '70');
      final _CosFrac piFrac = _CosFrac.parse(vals['pi'] ?? '22/7');

      final _CosFrac rSq = (_CosFrac(3, 1) * vFrac) / (piFrac * hFrac);
      final int? rn = _exactIntSqrt(rSq.num);
      final int? rd = _exactIntSqrt(rSq.den);

      String rAnsLaTeX;
      String rDecStr;
      if (rn != null && rd != null) {
        final _CosFrac exactR = _CosFrac.from(rn, rd);
        rAnsLaTeX = exactR.isInt
            ? exactR.toLaTeX()
            : '${exactR.toLaTeX()} = ${exactR.toMixedLaTeX()}';
        rDecStr = _cleanDouble(exactR.toDouble);
      } else {
        rDecStr = _cleanDouble(math.sqrt(rSq.toDouble));
        rAnsLaTeX = rDecStr;
      }

      final pipe = _buildPipelineTable([
        (op: 'Volume of Cone Formula', eq: 'V = \\frac{1}{3}\\pi r^2 h'),
        (op: 'Multiply both sides by 3', eq: '3V = \\pi r^2 h'),
        (op: 'Divide both sides by πh', eq: 'r^2 = \\frac{3V}{\\pi h}'),
        (op: 'Take positive square root (r > 0)', eq: '\\mathbf{r = \\sqrt{\\frac{3V}{\\pi h}}}'),
        (op: 'Substitute exact fractions', eq: 'r = \\sqrt{${rSq.toLaTeX()}} = \\mathbf{$rAnsLaTeX\\text{ cm}}'),
      ]);

      return ChangeOfSubjectResult(
        mode: 3,
        finalAnswersLaTeX: {
          'Rearranged Formula': '\\mathbf{r = \\sqrt{\\frac{3V}{\\pi h}}}',
          'Value of r²': rSq.toLaTeX(),
          'Radius (r)': '\\mathbf{$rAnsLaTeX\\text{ cm}} \\; ($rDecStr\\text{ cm})',
        },
        workingsLaTeX: [
          '\\textbf{Part A: Make } r \\textbf{ the Subject of } V = \\frac{1}{3}\\pi r^2 h',
          '3V = \\pi r^2 h \\implies r^2 = \\frac{3V}{\\pi h} \\implies \\mathbf{r = \\sqrt{\\frac{3V}{\\pi h}}}',
          '',
          '\\textbf{Part B: Convert Mixed Fractions \\& Substitute Numerical Values}',
          'V = ${vFrac.toMixedLaTeX()} = ${vFrac.toLaTeX()}, \\quad h = ${hFrac.toLaTeX()}, \\quad \\pi = ${piFrac.toLaTeX()}',
          'r^2 = \\frac{3 \\times ${vFrac.toLaTeX()}}{${piFrac.toLaTeX()} \\times ${hFrac.toLaTeX()}} = \\mathbf{${rSq.toLaTeX()}}',
          'r = \\sqrt{${rSq.toLaTeX()}} = \\mathbf{$rAnsLaTeX\\text{ cm}} \\; ($rDecStr\\text{ cm})',
        ],
        steps: [
          const ChangeOfSubjectStep(
            title: 'Step 1: Rearrange \$V = \\frac{1}{3}\\pi r^2 h\$ for Radius \$r\$',
            description:
            '• Multiply both sides by 3, divide both sides by \$\\pi h\$, and take the positive square root.',
            mathLinesLaTeX: ['3V = \\pi r^2 h', 'r^2 = \\frac{3V}{\\pi h}', '\\mathbf{r = \\sqrt{\\frac{3V}{\\pi h}}}'],
          ),
          ChangeOfSubjectStep(
            title: 'Step 2: Convert Mixed Fractions & Simplify Exactly Inside the Root',
            description:
            '• Convert \$V = ${vFrac.toMixedLaTeX()} = ${vFrac.toLaTeX()}\$ and substitute \$\\pi = ${piFrac.toLaTeX()}\$, \$h = ${hFrac.toLaTeX()}\$.\n'
                '• Cancel common factors to obtain \$r^2 = ${rSq.toLaTeX()}\$, then take the exact square root!',
            mathLinesLaTeX: ['r^2 = ${rSq.toLaTeX()}', '\\therefore \\; \\mathbf{r = $rAnsLaTeX\\text{ cm}}'],
          ),
        ],
        canvasData: ChangeOfSubjectCanvasData(
          headerLaTeX: '\\text{Cone Volume Word Problem: } V = \\frac{1}{3}\\pi r^2 h',
          subHeaderLaTeX: 'r = \\sqrt{\\frac{3V}{\\pi h}} = \\mathbf{$rAnsLaTeX\\text{ cm}}',
          card1Title: 'Formula for r',
          card1LaTeX: 'r = \\sqrt{\\frac{3V}{\\pi h}}',
          card2Title: 'Exact r²',
          card2LaTeX: rSq.toLaTeX(),
          card3Title: 'Final Radius',
          card3LaTeX: '\\mathbf{$rAnsLaTeX\\text{ cm}}',
          mainBoxLaTeX: pipe,
          bottomSummaryLaTeX: '\\therefore \\; r = \\mathbf{$rAnsLaTeX\\text{ cm}}',
        ),
      );
    }

    if (key == 'wp_bill') {
      final _CosFrac bFrac = _CosFrac.parse(vals['b'] ?? '2456');
      final _CosFrac diff = bFrac - const _CosFrac(40, 1);
      final _CosFrac wFrac = (diff * const _CosFrac(3, 1)) / const _CosFrac(2, 1);
      final String wStr = _cleanDouble(wFrac.toDouble);

      final pipe = _buildPipelineTable([
        (op: 'Electricity Bill Formula', eq: 'b = 40 + \\frac{2W}{3}'),
        (op: 'Subtract 40 from both sides', eq: 'b - 40 = \\frac{2W}{3}'),
        (op: 'Multiply both sides by 3', eq: '3(b - 40) = 2W'),
        (op: 'Divide both sides by 2', eq: '\\mathbf{W = \\frac{3(b - 40)}{2}}'),
        (op: 'Substitute b = ${bFrac.toLaTeX()}', eq: 'W = \\frac{3(${diff.toLaTeX()})}{2} = \\mathbf{$wStr\\text{ kWh}}'),
      ]);

      return ChangeOfSubjectResult(
        mode: 3,
        finalAnswersLaTeX: {
          'Formula for W': '\\mathbf{W = \\frac{3(b - 40)}{2}}',
          'Kilowatt-Hours (W)': '\\mathbf{$wStr\\text{ kWh}}',
        },
        workingsLaTeX: [
          '\\textbf{Formula: } b = 40 + \\frac{2W}{3}',
          'b - 40 = \\frac{2W}{3} \\implies 3(b - 40) = 2W \\implies \\mathbf{W = \\frac{3(b - 40)}{2}}',
          '',
          'W = \\frac{3(${bFrac.toLaTeX()} - 40)}{2} = \\frac{3 \\times ${diff.toLaTeX()}}{2} = \\mathbf{$wStr\\text{ kWh}}',
        ],
        steps: [
          const ChangeOfSubjectStep(
            title: 'Step 1: Make \$W\$ the Subject of \$b = 40 + \\frac{2W}{3}\$',
            description: '• Subtract 40, multiply by 3, and divide by 2 to get \$W = \\frac{3(b - 40)}{2}\$.',
            mathLinesLaTeX: ['W = \\frac{3(b - 40)}{2}'],
          ),
          ChangeOfSubjectStep(
            title: 'Step 2: Substitute \$b = ${bFrac.toLaTeX()}\$ & Evaluate',
            description: '• Subtract 40, multiply by 3, and divide by 2 to get **$wStr kilowatt-hours**.',
            mathLinesLaTeX: ['\\therefore \\; W = \\mathbf{$wStr\\text{ kWh}}'],
          ),
        ],
        canvasData: ChangeOfSubjectCanvasData(
          headerLaTeX: '\\text{Electricity Bill Word Problem: } b = 40 + \\frac{2W}{3}',
          subHeaderLaTeX: 'W = \\frac{3(b - 40)}{2} = \\mathbf{$wStr\\text{ kWh}}',
          card1Title: 'Bill (b)',
          card1LaTeX: bFrac.toLaTeX(),
          card2Title: 'Formula',
          card2LaTeX: 'W = \\frac{3(b - 40)}{2}',
          card3Title: 'Usage (W)',
          card3LaTeX: '\\mathbf{$wStr\\text{ kWh}}',
          mainBoxLaTeX: pipe,
          bottomSummaryLaTeX: '\\therefore \\; W = \\mathbf{$wStr\\text{ kilowatt-hours}}',
        ),
      );
    }

    if (key == 'wp_interest') {
      final _CosFrac p = _CosFrac.parse(vals['p'] ?? '3800');
      final _CosFrac r = _CosFrac.parse(vals['r'] ?? '4 1/2');
      final _CosFrac iVal = _CosFrac.parse(vals['i'] ?? '342');
      final _CosFrac tAns = (const _CosFrac(100, 1) * iVal) / (p * r);

      final pipe = _buildPipelineTable([
        (op: 'Simple Interest Formula', eq: 'I = \\frac{PRT}{100}'),
        (op: 'Multiply both sides by 100', eq: '100I = PRT'),
        (op: 'Divide both sides by PR', eq: '\\mathbf{T = \\frac{100I}{PR}}'),
        (op: 'Substitute values & simplify', eq: 'T = \\frac{100 \\times ${iVal.toLaTeX()}}{${p.toLaTeX()} \\times ${r.toLaTeX()}} = \\mathbf{${tAns.toMixedLaTeX()}\\text{ years}}'),
      ]);

      return ChangeOfSubjectResult(
        mode: 3,
        finalAnswersLaTeX: {
          'Formula for T': '\\mathbf{T = \\frac{100I}{PR}}',
          'Time (T)': '\\mathbf{${tAns.toMixedLaTeX()}\\text{ years}}',
        },
        workingsLaTeX: [
          'I = \\frac{PRT}{100} \\implies 100I = PRT \\implies \\mathbf{T = \\frac{100I}{PR}}',
          'T = \\frac{100 \\times ${iVal.toLaTeX()}}{${p.toLaTeX()} \\times ${r.toLaTeX()}} = \\mathbf{${tAns.toMixedLaTeX()}\\text{ years}}',
        ],
        steps: [
          const ChangeOfSubjectStep(
            title: 'Step 1: Make \$T\$ the Subject of \$I = \\frac{PRT}{100}\$',
            description: '• Multiply by 100 and divide by \$PR\$: \$T = \\frac{100I}{PR}\$.',
            mathLinesLaTeX: ['T = \\frac{100I}{PR}'],
          ),
          ChangeOfSubjectStep(
            title: 'Step 2: Substitute Given Values & Simplify',
            description: '• Evaluate to get **${tAns.toMixedLaTeX()} years**.',
            mathLinesLaTeX: [pipe],
          ),
        ],
        canvasData: ChangeOfSubjectCanvasData(
          headerLaTeX: '\\text{Simple Interest Substitution: } T = \\frac{100I}{PR}',
          subHeaderLaTeX: 'T = \\mathbf{${tAns.toMixedLaTeX()}\\text{ years}}',
          card1Title: 'Subject',
          card1LaTeX: 'T = \\frac{100I}{PR}',
          card2Title: 'Rate (R)',
          card2LaTeX: '${r.toLaTeX()}\\%',
          card3Title: 'Time (T)',
          card3LaTeX: '\\mathbf{${tAns.toMixedLaTeX()}\\text{ yrs}}',
          mainBoxLaTeX: pipe,
          bottomSummaryLaTeX: '\\therefore \\; T = \\mathbf{${tAns.toMixedLaTeX()}\\text{ years}}',
        ),
      );
    }

    if (key == 'wp_intercepts') {
      final _CosFrac a = _CosFrac.parse(vals['a'] ?? '4');
      final _CosFrac b = _CosFrac.parse(vals['b'] ?? '1');
      final _CosFrac y = _CosFrac.parse(vals['y'] ?? '-2');
      final _CosFrac xAns = a * (const _CosFrac(1, 1) - (y / b));

      final pipe = _buildPipelineTable([
        (op: 'Original WAEC Formula', eq: '\\frac{x}{a} + \\frac{y}{b} = 1'),
        (op: 'Subtract y/b from both sides', eq: '\\frac{x}{a} = 1 - \\frac{y}{b} = \\frac{b - y}{b}'),
        (op: 'Multiply both sides by a', eq: '\\mathbf{x = \\frac{a(b - y)}{b}}'),
        (op: 'Substitute a, b, y', eq: 'x = \\frac{${a.toLaTeX()}(${b.toLaTeX()} - (${y.toLaTeX()}))}{${b.toLaTeX()}} = \\mathbf{${xAns.toMixedLaTeX()}}'),
      ]);

      return ChangeOfSubjectResult(
        mode: 3,
        finalAnswersLaTeX: {
          'Formula for x': '\\mathbf{x = \\frac{a(b - y)}{b}}',
          'Evaluated Value': '\\mathbf{x = ${xAns.toMixedLaTeX()}}',
        },
        workingsLaTeX: [
          '\\frac{x}{a} + \\frac{y}{b} = 1 \\implies \\mathbf{x = \\frac{a(b - y)}{b}}',
          'x = \\frac{${a.toLaTeX()}(${b.toLaTeX()} - (${y.toLaTeX()}))}{${b.toLaTeX()}} = \\mathbf{${xAns.toMixedLaTeX()}}',
        ],
        steps: [
          const ChangeOfSubjectStep(
            title: 'Step 1: Isolate \$\\frac{x}{a}\$ & Multiply Both Sides by \$a\$',
            description: '• Subtract \$\\frac{y}{b}\$ from both sides and multiply by \$a\$.',
            mathLinesLaTeX: ['\\mathbf{x = \\frac{a(b - y)}{b}}'],
          ),
          ChangeOfSubjectStep(
            title: 'Step 2: Substitute Given Values',
            description: '• Substituting gives \$x = ${xAns.toMixedLaTeX()}\$.',
            mathLinesLaTeX: [pipe],
          ),
        ],
        canvasData: ChangeOfSubjectCanvasData(
          headerLaTeX: '\\text{Intercept Formula: } \\frac{x}{a} + \\frac{y}{b} = 1',
          subHeaderLaTeX: 'x = \\frac{a(b - y)}{b} = \\mathbf{${xAns.toMixedLaTeX()}}',
          card1Title: 'Subject',
          card1LaTeX: 'x = \\frac{a(b - y)}{b}',
          card2Title: 'b − y',
          card2LaTeX: (b - y).toLaTeX(),
          card3Title: 'Value of x',
          card3LaTeX: '\\mathbf{${xAns.toMixedLaTeX()}}',
          mainBoxLaTeX: pipe,
          bottomSummaryLaTeX: '\\therefore \\; x = \\mathbf{${xAns.toMixedLaTeX()}}',
        ),
      );
    }

    if (key == 'wp_energy') {
      final double m = _CosFrac.parse(vals['m'] ?? '35').toDouble;
      final double h = _CosFrac.parse(vals['h'] ?? '15').toDouble;
      final double g = _CosFrac.parse(vals['g'] ?? '9.8').toDouble;
      final double eVal = _CosFrac.parse(vals['e'] ?? '7600').toDouble;

      final double mgh = m * g * h;
      final double vSq = 2.0 * (eVal - mgh) / m;
      if (vSq < 0) {
        throw const FormatException('Total energy E must be ≥ mgh so v² is non-negative.');
      }
      final double vVal = math.sqrt(vSq);
      final String vStr = _cleanDouble(vVal, maxDec: 2);

      final pipe = _buildPipelineTable([
        (op: 'Energy Formula', eq: 'E = \\frac{mv^2}{2} + mgh'),
        (op: 'Rearrange for v', eq: '\\mathbf{v = \\sqrt{\\frac{2(E - mgh)}{m}}}'),
        (op: 'Compute mgh', eq: 'mgh = ${_cleanDouble(m)} \\times ${_cleanDouble(g)} \\times ${_cleanDouble(h)} = ${_cleanDouble(mgh)}'),
        (op: 'Compute v²', eq: 'v^2 = \\frac{2(${_cleanDouble(eVal)} - ${_cleanDouble(mgh)})}{${_cleanDouble(m)}} = ${_cleanDouble(vSq, maxDec: 2)}'),
        (op: 'Take square root', eq: '\\mathbf{v \\approx $vStr\\text{ m/s}}'),
      ]);

      return ChangeOfSubjectResult(
        mode: 3,
        finalAnswersLaTeX: {
          'Formula for v': '\\mathbf{v = \\sqrt{\\frac{2(E - mgh)}{m}}}',
          'Velocity (v)': '\\mathbf{$vStr\\text{ m/s}}',
        },
        workingsLaTeX: [
          'E - mgh = \\frac{mv^2}{2} \\implies \\mathbf{v = \\sqrt{\\frac{2(E - mgh)}{m}}}',
          'v = \\sqrt{\\frac{2(${_cleanDouble(eVal - mgh)})}{${_cleanDouble(m)}}} = \\sqrt{${_cleanDouble(vSq, maxDec: 2)}} \\approx \\mathbf{$vStr\\text{ m/s}}',
        ],
        steps: [
          const ChangeOfSubjectStep(
            title: 'Step 1: Make \$v\$ the Subject of \$E = \\frac{mv^2}{2} + mgh\$',
            description: '• Subtract \$mgh\$, multiply by 2, divide by \$m\$, and take the square root.',
            mathLinesLaTeX: ['v = \\sqrt{\\frac{2(E - mgh)}{m}}'],
          ),
          ChangeOfSubjectStep(
            title: 'Step 2: Substitute Given Values & Evaluate \$v\$',
            description: '• Evaluating gives **$vStr m/s**.',
            mathLinesLaTeX: [pipe],
          ),
        ],
        canvasData: ChangeOfSubjectCanvasData(
          headerLaTeX: '\\text{Mechanical Energy Substitution: } v = \\sqrt{\\frac{2(E - mgh)}{m}}',
          subHeaderLaTeX: 'v \\approx \\mathbf{$vStr\\text{ m/s}}',
          card1Title: 'mgh',
          card1LaTeX: _cleanDouble(mgh),
          card2Title: 'v²',
          card2LaTeX: _cleanDouble(vSq, maxDec: 2),
          card3Title: 'Velocity (v)',
          card3LaTeX: '\\mathbf{$vStr\\text{ m/s}}',
          mainBoxLaTeX: pipe,
          bottomSummaryLaTeX: '\\therefore \\; v \\approx \\mathbf{$vStr\\text{ m/s}}',
        ),
      );
    }

    if (key == 'wp_lens_eval') {
      final _CosFrac f = _CosFrac.parse(vals['f'] ?? '6');
      final _CosFrac u = _CosFrac.parse(vals['u'] ?? '10');
      final _CosFrac vAns = (u * f) / (u - f);

      final pipe = _buildPipelineTable([
        (op: 'Lens Formula', eq: '\\frac{1}{f} = \\frac{1}{u} + \\frac{1}{v}'),
        (op: 'Subtract 1/u & combine LCD', eq: '\\frac{1}{v} = \\frac{u - f}{uf}'),
        (op: 'Invert both sides', eq: '\\mathbf{v = \\frac{uf}{u - f}}'),
        (op: 'Substitute f, u', eq: 'v = \\frac{${u.toLaTeX()} \\times ${f.toLaTeX()}}{${u.toLaTeX()} - ${f.toLaTeX()}} = \\mathbf{${vAns.toMixedLaTeX()}}'),
      ]);

      return ChangeOfSubjectResult(
        mode: 3,
        finalAnswersLaTeX: {
          'Formula for v': '\\mathbf{v = \\frac{uf}{u - f}}',
          'Value of v': '\\mathbf{v = ${vAns.toMixedLaTeX()}}',
        },
        workingsLaTeX: [
          '\\frac{1}{v} = \\frac{1}{f} - \\frac{1}{u} = \\frac{u - f}{uf} \\implies \\mathbf{v = \\frac{uf}{u - f}}',
          'v = \\frac{${u.toLaTeX()} \\times ${f.toLaTeX()}}{${u.toLaTeX()} - ${f.toLaTeX()}} = \\mathbf{${vAns.toMixedLaTeX()}}',
        ],
        steps: [
          const ChangeOfSubjectStep(
            title: 'Step 1: Make \$v\$ the Subject of \$\\frac{1}{f} = \\frac{1}{u} + \\frac{1}{v}\$',
            description: '• Subtract \$\\frac{1}{u}\$, combine over LCD \$uf\$, and invert both sides.',
            mathLinesLaTeX: ['\\mathbf{v = \\frac{uf}{u - f}}'],
          ),
          ChangeOfSubjectStep(
            title: 'Step 2: Substitute \$f = ${f.toLaTeX()}\$ & \$u = ${u.toLaTeX()}\$',
            description: '• Evaluating gives \$v = ${vAns.toMixedLaTeX()}\$.',
            mathLinesLaTeX: [pipe],
          ),
        ],
        canvasData: ChangeOfSubjectCanvasData(
          headerLaTeX: '\\text{Lens Formula Substitution: } v = \\frac{uf}{u - f}',
          subHeaderLaTeX: 'v = \\mathbf{${vAns.toMixedLaTeX()}}',
          card1Title: 'Subject',
          card1LaTeX: 'v = \\frac{uf}{u - f}',
          card2Title: 'u − f',
          card2LaTeX: (u - f).toLaTeX(),
          card3Title: 'Value of v',
          card3LaTeX: '\\mathbf{${vAns.toMixedLaTeX()}}',
          mainBoxLaTeX: pipe,
          bottomSummaryLaTeX: '\\therefore \\; v = \\mathbf{${vAns.toMixedLaTeX()}}',
        ),
      );
    }

    // wp_a2w2: x^2 = a^2 - a^2*w^2
    final _CosFrac x = _CosFrac.parse(vals['x'] ?? '10');
    final _CosFrac w = _CosFrac.parse(vals['w'] ?? '1/2');
    final _CosFrac oneMinusW2 = const _CosFrac(1, 1) - (w * w);
    final _CosFrac aSq = (x * x) / oneMinusW2;
    final String a2dp = math.sqrt(aSq.toDouble).toStringAsFixed(2);

    final pipe = _buildPipelineTable([
      (op: 'Original Formula', eq: 'x^2 = a^2 - a^2w^2'),
      (op: 'Factorise out a² on RHS', eq: 'x^2 = a^2(1 - w^2)'),
      (op: 'Divide by (1 − w²)', eq: 'a^2 = \\frac{x^2}{1 - w^2}'),
      (op: 'Take square root', eq: '\\mathbf{a = \\sqrt{\\frac{x^2}{1 - w^2}}}'),
      (op: 'Substitute x, w', eq: 'a = \\sqrt{${aSq.toLaTeX()}} \\approx \\mathbf{\\pm $a2dp} \\; (2\\text{ d.p.})'),
    ]);

    return ChangeOfSubjectResult(
      mode: 3,
      finalAnswersLaTeX: {
        'Formula for a': '\\mathbf{a = \\sqrt{\\frac{x^2}{1 - w^2}}}',
        'Value of a (2 d.p.)': '\\mathbf{\\pm $a2dp}',
      },
      workingsLaTeX: [
        'x^2 = a^2(1 - w^2) \\implies \\mathbf{a = \\sqrt{\\frac{x^2}{1 - w^2}}}',
        'a^2 = \\frac{(${x.toLaTeX()})^2}{${oneMinusW2.toLaTeX()}} = ${aSq.toLaTeX()} \\implies a \\approx \\mathbf{\\pm $a2dp} \\; (2\\text{ d.p.})',
      ],
      steps: [
        const ChangeOfSubjectStep(
          title: 'Step 1: Factorise Out \$a^2\$ & Isolate \$a\$',
          description: '• Factor \$a^2\$ out on the RHS, divide by \$(1 - w^2)\$, and take the square root.',
          mathLinesLaTeX: ['a = \\sqrt{\\frac{x^2}{1 - w^2}}'],
        ),
        ChangeOfSubjectStep(
          title: 'Step 2: Substitute \$x = ${x.toLaTeX()}\$ & \$w = ${w.toLaTeX()}\$',
          description: '• Evaluating gives \$a \\approx \\pm $a2dp\$ (2 d.p.).',
          mathLinesLaTeX: [pipe],
        ),
      ],
      canvasData: ChangeOfSubjectCanvasData(
        headerLaTeX: '\\text{Factorise \\& Substitute: } x^2 = a^2 - a^2w^2',
        subHeaderLaTeX: 'a = \\sqrt{\\frac{x^2}{1 - w^2}} \\approx \\mathbf{\\pm $a2dp}',
        card1Title: '1 − w²',
        card1LaTeX: oneMinusW2.toLaTeX(),
        card2Title: 'Exact a²',
        card2LaTeX: aSq.toLaTeX(),
        card3Title: 'Value (2 d.p.)',
        card3LaTeX: '\\mathbf{\\pm $a2dp}',
        mainBoxLaTeX: pipe,
        bottomSummaryLaTeX: '\\therefore \\; a \\approx \\mathbf{\\pm $a2dp} \\; (2\\text{ d.p.})',
      ),
    );
  }

  static ChangeOfSubjectResult _buildResult({
    required int mode,
    required String origLaTeX,
    required String target,
    required String finalLaTeX,
    required String pipeline,
    required List<ChangeOfSubjectStep> steps,
    List<String> extraWorkings = const [],
  }) {
    return ChangeOfSubjectResult(
      mode: mode,
      finalAnswersLaTeX: {
        'Original Formula': origLaTeX,
        'Target Subject': '\\mathbf{$target}',
        'Rearranged Formula': '\\mathbf{$finalLaTeX}',
      },
      workingsLaTeX: [
        '\\textbf{Problem: Make } $target \\textbf{ the Subject of } $origLaTeX',
        '',
        '\\textbf{Step-by-Step Reverse-BODMAS Transformation:}',
        pipeline,
        ...extraWorkings,
        '',
        '\\therefore \\; \\mathbf{$finalLaTeX}',
      ],
      steps: steps,
      canvasData: ChangeOfSubjectCanvasData(
        headerLaTeX: '\\text{Make } $target \\text{ the Subject: } $origLaTeX',
        subHeaderLaTeX: '\\text{Final Formula: } \\mathbf{$finalLaTeX}',
        card1Title: 'Original',
        card1LaTeX: origLaTeX,
        card2Title: 'Subject',
        card2LaTeX: '\\mathbf{$target}',
        card3Title: 'Result',
        card3LaTeX: '\\mathbf{$finalLaTeX}',
        mainBoxLaTeX: pipeline,
        bottomSummaryLaTeX: '\\therefore \\; \\mathbf{$finalLaTeX}',
      ),
    );
  }
}