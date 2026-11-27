import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'sss1_change_of_subject_models.dart';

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
  bool get isMixed => den != 1 && num.abs() > den;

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

  /// Shows the exact step-by-step conversion from mixed number to improper fraction.
  String mixedToImproperStepsLaTeX() {
    if (!isMixed) return toLaTeX();
    final String sign = num < 0 ? '-' : '';
    final int an = num.abs();
    final int w = an ~/ den;
    final int r = an % den;
    final int prod = w * den;
    return '$sign$w\\frac{$r}{$den} = $sign\\frac{($w \\times $den) + $r}{$den} = $sign\\frac{$prod + $r}{$den} = $sign\\frac{$an}{$den}';
  }
}

class Sss1ChangeOfSubjectLogic {
  // ===========================================================================
  // CURATED PRACTICE & WAEC EXAMINATION PRESETS (No direct textbook page refs)
  // ===========================================================================
  static const List<Sss1ChangeOfSubjectPreset> examPresets = [
    // Mode 0: Linear, Bracketed & Fractional
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Velocity Formula: v = u + at (Make u Subject)",
      mode: 0,
      formulaKey: "v_u_at",
      targetSubject: "u",
      customEquation: "v = u + at",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Velocity Formula: v = u + at (Make a Subject)",
      mode: 0,
      formulaKey: "v_u_at",
      targetSubject: "a",
      customEquation: "v = u + at",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Velocity Formula: v = u + at (Make t Subject)",
      mode: 0,
      formulaKey: "v_u_at",
      targetSubject: "t",
      customEquation: "v = u + at",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Straight Line: y = mx + c (Make x Subject)",
      mode: 0,
      formulaKey: "y_mx_c",
      targetSubject: "x",
      customEquation: "y = mx + c",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "WAEC Fractional: t = 3P/r + S (Make r Subject)",
      mode: 0,
      formulaKey: "t_3p_r_s",
      targetSubject: "r",
      customEquation: "t = 3P/r + S",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "WAEC Mensuration: V = πh²(r − h/3) (Make r Subject)",
      mode: 0,
      formulaKey: "v_pih2_r_h3",
      targetSubject: "r",
      customEquation: "V = πh²(r - h/3)",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Arithmetic Series: S = (n/2)[2a + (n − 1)d] (Make d Subject)",
      mode: 0,
      formulaKey: "s_ap_series",
      targetSubject: "d",
      customEquation: "S = (n/2)(2a + (n-1)d)",
    ),

    // Mode 1: Repeated Subject (Collect & Factorise)
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Repeated Subject: r = (s + t)/(st) (Make t Subject)",
      mode: 1,
      formulaKey: "r_st",
      targetSubject: "t",
      customEquation: "r = (s + t)/(st)",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Mirror/Lens Formula (2 Methods): 1/u = 1/f − 1/v (Make v)",
      mode: 1,
      formulaKey: "lens_minus",
      targetSubject: "v",
      customEquation: "1/u = 1/f - 1/v",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "WAEC Current Formula: I = nE/(R + nr) (Make n Subject)",
      mode: 1,
      formulaKey: "i_ne_rnr",
      targetSubject: "n",
      customEquation: "I = nE/(R + nr)",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Factorise Twice: x(a − b) = y(b + a) (Make a Subject)",
      mode: 1,
      formulaKey: "xab_yba",
      targetSubject: "a",
      customEquation: "x(a - b) = y(b + a)",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Fractional Factor: a/y + a/z = 1 (Make a Subject)",
      mode: 1,
      formulaKey: "ay_az_1",
      targetSubject: "a",
      customEquation: "a/y + a/z = 1",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Repeated Bracket: ax = b(c + x) (Make x Subject)",
      mode: 1,
      formulaKey: "ax_bcx",
      targetSubject: "x",
      customEquation: "ax = b(c + x)",
    ),

    // Mode 2: Squares & Square Roots
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Radical Fraction: x = √((n² − m²)/m) (Make n Subject)",
      mode: 2,
      formulaKey: "rad_n2_m2_m",
      targetSubject: "n",
      customEquation: "x = √((n² - m²)/m)",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Radical Fraction: x = √((n² − m²)/m) (Make m Subject)",
      mode: 2,
      formulaKey: "rad_n2_m2_m",
      targetSubject: "m",
      customEquation: "x = √((n² - m²)/m)",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Pendulum Radical: T = 2π√((h² + k²)/(gh)) (Make g Subject)",
      mode: 2,
      formulaKey: "pendulum_g",
      targetSubject: "g",
      customEquation: "T = 2π√((h² + k²)/(gh))",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "WAEC Impedance: I = √(E/(R² + W²L²)) (Make R Subject)",
      mode: 2,
      formulaKey: "waec_impedance",
      targetSubject: "R",
      customEquation: "I = √(E/(R² + W²L²))",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "WAEC Radical: t = √(pq/r − r²q) (Make q Subject)",
      mode: 2,
      formulaKey: "waec_t_pq",
      targetSubject: "q",
      customEquation: "t = √(pq/r - r²q)",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Square Root Linear: √(x² + a²) = 3a (Make a Subject)",
      mode: 2,
      formulaKey: "sqrt_x2a2_3a",
      targetSubject: "a",
      customEquation: "√(x² + a²) = 3a",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Kinetic & Potential Energy: E = mv²/2 + mgh (Make v Subject)",
      mode: 2,
      formulaKey: "energy_v",
      targetSubject: "v",
      customEquation: "E = mv²/2 + mgh",
    ),

    // Mode 3: Word Problems — Rearrange & Numerical Substitution
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Cone Radius: V = (1/3)πr²h (V = 898 1/3, h = 70, π = 22/7)",
      mode: 3,
      formulaKey: "wp_cone",
      targetSubject: "r",
      subValues: "V=898 1/3, h=70, pi=22/7",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Electricity Bill: b = 40 + 2W/3 (Find W when b = ₦2456)",
      mode: 3,
      formulaKey: "wp_bill",
      targetSubject: "W",
      subValues: "b=2456",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Simple Interest Time: I = PRT/100 (P=3800, R=4 1/2, I=342)",
      mode: 3,
      formulaKey: "wp_interest",
      targetSubject: "T",
      subValues: "P=3800, R=4 1/2, I=342",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "WAEC Intercepts: x/a + y/b = 1 (Make x, eval a=4, b=1, y=-2)",
      mode: 3,
      formulaKey: "wp_intercepts",
      targetSubject: "x",
      subValues: "a=4, b=1, y=-2",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Energy Velocity: E = mv²/2 + mgh (m=35, h=15, g=9.8, E=7600)",
      mode: 3,
      formulaKey: "wp_energy",
      targetSubject: "v",
      subValues: "m=35, h=15, g=9.8, E=7600",
    ),
    Sss1ChangeOfSubjectPreset(
      chipLabel: "Lens Focal Length: 1/f = 1/u + 1/v (Make v, eval f=6, u=10)",
      mode: 3,
      formulaKey: "wp_lens_eval",
      targetSubject: "v",
      subValues: "f=6, u=10",
    ),
    Sss1ChangeOfSubjectPreset(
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
  static Sss1ChangeOfSubjectResult solveVisualTemplate({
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
      return Sss1ChangeOfSubjectResult.error(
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
    return (
    found: false,
    isSquared: false,
    otherFactors: MathInputSanitizer.termToLaTeX(clean),
    );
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
  static Sss1ChangeOfSubjectResult _solveTemplateLinear({
    required String t,
    required String l,
    required String a,
    required String b,
    required String c,
    required String sign,
  }) {
    if (l.isEmpty || a.isEmpty || b.isEmpty) {
      throw const FormatException(
        'Please fill in the Left, First, and Second boxes.',
      );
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
        pipeline: _buildPipelineTable([
          (op: '$t is already the subject!', eq: '\\mathbf{$origLaTeX}'),
        ]),
        steps: [
          Sss1ChangeOfSubjectStep(
            title: 'Already the Subject!',
            description:
            '• **Goal:** Making \$$t\$ the subject means leaving \$$t\$ completely alone on the Left-Hand Side (LHS) with a positive sign and power of 1.\n'
                '• Look closely at \$$origLaTeX\$ — \$$t\$ is already standing completely by itself on the left, and does not appear anywhere on the right. No rearranging is needed!',
            mathLinesLaTeX: ['\\mathbf{$origLaTeX}'],
          ),
        ],
      );
    }

    if (a == t) {
      final String inv = sign == '+' ? '-' : '+';
      final String opWord = sign == '+' ? 'subtract' : 'add';
      final String opWordCap = sign == '+' ? 'Subtract' : 'Add';
      final String attachedWord =
      sign == '+' ? 'added to' : 'subtracted from';
      final String ans = '$t = $lTex $inv $prodTex';

      return _buildResult(
        mode: 0,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ans,
        pipeline: _buildPipelineTable([
          (op: 'Original Formula', eq: origLaTeX),
          (
          op: '$opWordCap $prodTex on both sides',
          eq: '$lTex $inv $prodTex = $t',
          ),
          (op: 'Write subject $t on LHS', eq: '\\mathbf{$ans}'),
        ]),
        steps: [
          Sss1ChangeOfSubjectStep(
            title: 'Step 1: Spot What Is Attached to \$$t\$',
            description:
            '• **Goal:** We want \$$t\$ to stand completely alone on one side of the equals sign.\n'
                '• In \$$origLaTeX\$, the term \$$prodTex\$ is **$attachedWord** \$$t\$.\n'
                '• **Balance Scale Rule:** To cancel \$$sign $prodTex\$, perform the opposite (inverse) operation — **$opWord** \$$prodTex\$ on **BOTH** sides so the equation stays balanced.',
            mathLinesLaTeX: [
              origLaTeX,
              '$lTex $inv $prodTex = $t $sign $prodTex $inv $prodTex',
            ],
          ),
          Sss1ChangeOfSubjectStep(
            title: 'Step 2: Cancel & Simplify the Right-Hand Side',
            description:
            '• On the Right-Hand Side (RHS), \$$sign $prodTex $inv $prodTex = 0\$, so those two terms cancel each other out completely.\n'
                '• That leaves \$$t\$ standing all by itself on the RHS!',
            mathLinesLaTeX: ['$lTex $inv $prodTex = $t'],
          ),
          Sss1ChangeOfSubjectStep(
            title: 'Step 3: Write the New Subject \$$t\$ on the Left-Hand Side',
            description:
            '• In mathematics, we always write the subject on the **Left-Hand Side (LHS)**.\n'
                '• Just like "5 = 2 + 3" is the exact same statement as "2 + 3 = 5", we can swap both sides cleanly without changing any signs.',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{$ans}'],
          ),
        ],
      );
    }

    final bool targetIsB = (b == t);
    final bool targetIsC = (c == t);
    if (targetIsB || targetIsC) {
      final String other = targetIsB ? cTex : bTex;
      final String isolatedProd =
      sign == '+' ? '$lTex - $aTex' : '$aTex - $lTex';
      final String ans = other.isEmpty
          ? '$t = $isolatedProd'
          : '$t = \\frac{$isolatedProd}{$other}';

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

      final List<Sss1ChangeOfSubjectStep> steps = [];
      if (sign == '+') {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step 1: Unwrap Addition First — Subtract \$$aTex\$ from Both Sides',
            description:
            '• **Why subtract first?** Think of **Reverse BODMAS** (unwrapping a parcel from the outside in): \$$t\$ is ${other.isNotEmpty ? 'first multiplied by \$$other\$, and then \$$aTex\$ is added' : 'added to \$$aTex\$'}. So we undo the **addition** first!\n'
                '• Subtract \$$aTex\$ from **BOTH** sides. On the RHS, \$$aTex - $aTex = 0\$, leaving \$$prodTex\$ alone.',
            mathLinesLaTeX: [
              origLaTeX,
              '$lTex - $aTex = $aTex - $aTex + $prodTex',
              '$lTex - $aTex = $prodTex',
            ],
          ),
        );
      } else {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step 1: Make the \$$t\$-Term Positive by Moving It to the LHS',
            description:
            '• **Watch Out!** In \$$origLaTeX\$, the term containing \$$t\$ has a **minus sign** (\$-$prodTex\$) in front of it.\n'
                '• To avoid messy negative signs later, add \$$prodTex\$ to **BOTH** sides so it moves across to the LHS and becomes **positive** (\$+$prodTex\$)!',
            mathLinesLaTeX: [
              origLaTeX,
              '$lTex + $prodTex = $aTex - $prodTex + $prodTex',
              '$lTex + $prodTex = $aTex',
            ],
          ),
        );
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step 2: Isolate \$$prodTex\$ by Subtracting \$$lTex\$ from Both Sides',
            description:
            '• Now \$$lTex\$ is added to \$$prodTex\$ on the LHS.\n'
                '• Subtract \$$lTex\$ from **BOTH** sides so \$$lTex - $lTex = 0\$ on the LHS, leaving \$$prodTex\$ completely isolated.',
            mathLinesLaTeX: [
              '$lTex - $lTex + $prodTex = $aTex - $lTex',
              '$prodTex = $aTex - $lTex',
            ],
          ),
        );
      }

      if (other.isNotEmpty) {
        final int stepNum = sign == '+' ? 2 : 3;
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNum: Undo Multiplication — Divide Both Sides by \$$other\$',
            description:
            '• Right now, \$$t\$ is being **multiplied** by \$$other\$ (remember: \$$prodTex\$ means \$$t \\times $other\$).\n'
                '• The opposite of multiplying by \$$other\$ is **dividing by \$$other\$**. Divide the **ENTIRE** expression on both sides by \$$other\$.\n'
                '• On the side with \$$t\$, the \$$other\$ in the top and bottom cancel out (\$\\frac{$other}{$other} = 1\$), leaving \$$t\$ completely alone!',
            mathLinesLaTeX: [
              '$prodTex = $isolatedProd',
              '\\frac{$prodTex}{$other} = \\frac{$isolatedProd}{$other}',
              '\\therefore \\; \\mathbf{$ans}',
            ],
          ),
        );
      } else {
        final int stepNum = sign == '+' ? 2 : 3;
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNum: Write \$$t\$ on the Left-Hand Side',
            description:
            '• \$$t\$ is now completely isolated with no other factors attached to it. Write it neatly on the LHS.',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{$ans}'],
          ),
        );
      }

      return _buildResult(
        mode: 0,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ans,
        pipeline: _buildPipelineTable(stages),
        steps: steps,
      );
    }

    throw FormatException(
      'Target letter "$t" was not found in the formula slots.',
    );
  }

  // ---------------------------------------------------------------------------
  // TEMPLATE 1: FRACTION + TERM `L = (Top / Bot) ± Term`
  // ---------------------------------------------------------------------------
  static Sss1ChangeOfSubjectResult _solveTemplateFractionPlusTerm({
    required String t,
    required String l,
    required String top,
    required String bot,
    required String term,
    required String sign,
  }) {
    if (l.isEmpty || top.isEmpty || bot.isEmpty) {
      throw const FormatException(
        'Please fill in Left, Top, and Bottom boxes.',
      );
    }
    final String lTex = MathInputSanitizer.termToLaTeX(l);
    final String topTex = MathInputSanitizer.termToLaTeX(top);
    final String botTex = MathInputSanitizer.termToLaTeX(bot);
    final String termTex =
    term.isEmpty ? '' : MathInputSanitizer.termToLaTeX(term);
    final String origLaTeX = term.isEmpty
        ? '$lTex = \\frac{$topTex}{$botTex}'
        : '$lTex = \\frac{$topTex}{$botTex} $sign $termTex';

    if (l == t) {
      return _buildResult(
        mode: 0,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: origLaTeX,
        pipeline: _buildPipelineTable([
          (op: '$t is already the subject', eq: '\\mathbf{$origLaTeX}'),
        ]),
        steps: [
          Sss1ChangeOfSubjectStep(
            title: 'Already the Subject!',
            description:
            '• \$$t\$ is already standing completely alone on the Left-Hand Side with no powers or other terms attached.',
            mathLinesLaTeX: ['\\mathbf{$origLaTeX}'],
          ),
        ],
      );
    }

    if (term == t) {
      final String ans = sign == '+'
          ? '$t = $lTex - \\frac{$topTex}{$botTex}'
          : '$t = \\frac{$topTex}{$botTex} - $lTex';
      final List<Sss1ChangeOfSubjectStep> steps = sign == '+'
          ? [
        Sss1ChangeOfSubjectStep(
          title: 'Step 1: Move the Whole Fraction Away from \$$t\$',
          description:
          '• **Goal:** Isolate \$$t\$ on one side.\n'
              '• Treat the entire fraction \$\\frac{$topTex}{$botTex}\$ as a single block that is **added** to \$$t\$.\n'
              '• Subtract \$\\frac{$topTex}{$botTex}\$ from **BOTH** sides so it cancels out on the RHS.',
          mathLinesLaTeX: [
            origLaTeX,
            '$lTex - \\frac{$topTex}{$botTex} = \\frac{$topTex}{$botTex} - \\frac{$topTex}{$botTex} + $t',
            '$lTex - \\frac{$topTex}{$botTex} = $t',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 2: Write \$$t\$ on the Left-Hand Side',
          description:
          '• Swap both sides so the new subject \$$t\$ stands cleanly on the LHS.',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{$ans}'],
        ),
      ]
          : [
        Sss1ChangeOfSubjectStep(
          title: 'Step 1: Make \$$t\$ Positive by Adding \$$t\$ to Both Sides',
          description:
          '• Because \$$t\$ has a minus sign (\$-$t\$) on the RHS, add \$$t\$ to **BOTH** sides first so it moves to the LHS as positive \$+$t\$.',
          mathLinesLaTeX: [
            origLaTeX,
            '$lTex + $t = \\frac{$topTex}{$botTex} - $t + $t',
            '$lTex + $t = \\frac{$topTex}{$botTex}',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 2: Subtract \$$lTex\$ from Both Sides to Leave \$$t\$ Alone',
          description:
          '• Subtract \$$lTex\$ from **BOTH** sides. On the LHS, \$$lTex - $lTex = 0\$, leaving \$$t\$ as the subject!',
          mathLinesLaTeX: [
            '$lTex - $lTex + $t = \\frac{$topTex}{$botTex} - $lTex',
            '\\therefore \\; \\mathbf{$ans}',
          ],
        ),
      ];

      return _buildResult(
        mode: 0,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ans,
        pipeline: _buildPipelineTable([
          (op: 'Original Formula', eq: origLaTeX),
          (op: 'Isolate $t', eq: '\\mathbf{$ans}'),
        ]),
        steps: steps,
      );
    }

    final String invSign = sign == '+' ? '-' : '+';
    final String opWord = sign == '+' ? 'Subtract' : 'Add';
    final String lhsAfterMove =
    term.isEmpty ? lTex : '($lTex $invSign $termTex)';
    final String lhsNoParens = term.isEmpty ? lTex : '$lTex $invSign $termTex';

    final topCheck = _extractFactor(top, t);
    final botCheck = _extractFactor(bot, t);

    // Target is in the DENOMINATOR
    if (botCheck.found && !topCheck.found) {
      final String denomExtra =
      botCheck.otherFactors == '1' ? '' : botCheck.otherFactors;
      final String divisor = '$denomExtra$lhsAfterMove';
      final String rhsFrac = '\\frac{$topTex}{$divisor}';
      final String targetPow = botCheck.isSquared ? '${t}^2' : t;
      final String ans =
      botCheck.isSquared ? '$t = \\pm\\sqrt{$rhsFrac}' : '$t = $rhsFrac';

      final List<Sss1ChangeOfSubjectStep> steps = [];
      int stepNo = 1;

      if (term.isNotEmpty) {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNo: Isolate the Fraction Term First',
            description:
            '• **Why first?** By **Reverse BODMAS**, always remove loose terms added or subtracted *outside* the fraction before trying to clear the denominator.\n'
                '• **$opWord** \$$termTex\$ on **BOTH** sides so \$\\frac{$topTex}{$botTex}\$ stands alone on the RHS.',
            mathLinesLaTeX: [
              origLaTeX,
              '$lTex $invSign $termTex = \\frac{$topTex}{$botTex} $sign $termTex $invSign $termTex',
              '$lhsNoParens = \\frac{$topTex}{$botTex}',
            ],
          ),
        );
        stepNo++;
      }

      steps.add(
        Sss1ChangeOfSubjectStep(
          title: 'Step $stepNo: Bring \$$t\$ Out of the Denominator (Multiply by \$$botTex\$)',
          description:
          '• **Important Rule:** A subject can NEVER stay trapped in the denominator (bottom) of a fraction!\n'
              '• Multiply **BOTH** sides by \$$botTex\$. ${term.isNotEmpty ? 'Put brackets around \$($lhsNoParens)\$ so \$$botTex\$ multiplies the ENTIRE left-hand side.' : ''}\n'
              '• On the RHS, the \$$botTex\$ in the numerator and denominator cancel out cleanly, leaving \$$topTex\$.',
          mathLinesLaTeX: [
            '$botTex \\times $lhsAfterMove = \\frac{$topTex}{$botTex} \\times $botTex',
            '$botTex$lhsAfterMove = $topTex',
          ],
        ),
      );
      stepNo++;

      steps.add(
        Sss1ChangeOfSubjectStep(
          title: 'Step $stepNo: Divide Both Sides by \$$divisor\$ to Isolate \$$targetPow\$',
          description:
          '• Look at the LHS: \$$targetPow\$ is being multiplied by \$$divisor\$.\n'
              '• Divide **BOTH** sides by \$$divisor\$. On the LHS, \$$divisor\$ cancels top and bottom, leaving \$$targetPow\$ completely alone!',
          mathLinesLaTeX: [
            '\\frac{$botTex$lhsAfterMove}{$divisor} = \\frac{$topTex}{$divisor}',
            '$targetPow = $rhsFrac',
            if (!botCheck.isSquared) '\\therefore \\; \\mathbf{$ans}',
          ],
        ),
      );
      stepNo++;

      if (botCheck.isSquared) {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNo: Undo the Square — Take the Square Root of Both Sides',
            description:
            '• Right now we have \$${t}^2\$, not \$$t\$. The opposite of squaring is taking the **square root** (\$\\sqrt{\\;}\$).\n'
                '• **Watch Out!** Always include **\$\\pm\$** (plus or minus) when taking the square root of an algebraic expression, because both \$(+$t)^2\$ and \$(-$t)^2\$ equal \$${t}^2\$.',
            mathLinesLaTeX: [
              '\\sqrt{${t}^2} = \\pm\\sqrt{$rhsFrac}',
              '\\therefore \\; \\mathbf{$ans}',
            ],
          ),
        );
      }

      return _buildResult(
        mode: botCheck.isSquared ? 2 : 0,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ans,
        pipeline: _buildPipelineTable([
          (op: 'Original Formula', eq: origLaTeX),
          if (term.isNotEmpty)
            (
            op: '$opWord $termTex on both sides',
            eq: '$lhsNoParens = \\frac{$topTex}{$botTex}',
            ),
          (
          op: 'Multiply both sides by $botTex',
          eq: '$botTex$lhsAfterMove = $topTex',
          ),
          (op: 'Divide by $divisor', eq: '$targetPow = $rhsFrac'),
          if (botCheck.isSquared)
            (op: 'Take square root of both sides', eq: '\\mathbf{$ans}'),
        ]),
        steps: steps,
      );
    }

    // Target is in the NUMERATOR
    if (topCheck.found && !botCheck.found) {
      final String prodNum = '$botTex$lhsAfterMove';
      final String rhsVal = topCheck.otherFactors == '1'
          ? prodNum
          : '\\frac{$prodNum}{${topCheck.otherFactors}}';
      final String targetPow = topCheck.isSquared ? '${t}^2' : t;
      final String ans =
      topCheck.isSquared ? '$t = \\pm\\sqrt{$rhsVal}' : '$t = $rhsVal';

      final List<Sss1ChangeOfSubjectStep> steps = [];
      int stepNo = 1;

      if (term.isNotEmpty) {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNo: Isolate the Fraction Term First',
            description:
            '• **Why first?** By **Reverse BODMAS**, remove \$$sign $termTex\$ from the outside of the fraction before touching the denominator \$$botTex\$.\n'
                '• **$opWord** \$$termTex\$ on **BOTH** sides so it cancels out on the RHS.',
            mathLinesLaTeX: [
              origLaTeX,
              '$lTex $invSign $termTex = \\frac{$topTex}{$botTex} $sign $termTex $invSign $termTex',
              '$lhsNoParens = \\frac{$topTex}{$botTex}',
            ],
          ),
        );
        stepNo++;
      }

      steps.add(
        Sss1ChangeOfSubjectStep(
          title: 'Step $stepNo: Clear the Denominator — Multiply Both Sides by \$$botTex\$',
          description:
          '• Because \$$topTex\$ is being **divided** by \$$botTex\$, multiply **BOTH** sides by \$$botTex\$ to clear the fraction.\n'
              '• ${term.isNotEmpty ? 'Remember to wrap \$($lhsNoParens)\$ in brackets so \$$botTex\$ multiplies BOTH \$$lTex\$ and \$$termTex\$!' : 'On the RHS, \$$botTex\$ cancels top and bottom.'}',
          mathLinesLaTeX: [
            '$botTex \\times $lhsAfterMove = \\frac{$topTex}{$botTex} \\times $botTex',
            '$prodNum = $topTex',
          ],
        ),
      );
      stepNo++;

      if (topCheck.otherFactors != '1') {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title:
            'Step $stepNo: Divide Both Sides by \$${topCheck.otherFactors}\$ to Isolate \$$targetPow\$',
            description:
            '• On the RHS, \$$targetPow\$ is multiplied by \$${topCheck.otherFactors}\$.\n'
                '• Divide **BOTH** sides by \$${topCheck.otherFactors}\$ so it cancels out on the RHS, then write \$$targetPow\$ on the LHS.',
            mathLinesLaTeX: [
              '\\frac{$prodNum}{${topCheck.otherFactors}} = \\frac{$topTex}{${topCheck.otherFactors}}',
              '$targetPow = $rhsVal',
              if (!topCheck.isSquared) '\\therefore \\; \\mathbf{$ans}',
            ],
          ),
        );
        stepNo++;
      } else {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNo: Write \$$targetPow\$ on the Left-Hand Side',
            description:
            '• \$$targetPow\$ is now completely alone on the RHS. Swap both sides so \$$targetPow\$ sits cleanly on the LHS.',
            mathLinesLaTeX: [
              '$targetPow = $prodNum',
              if (!topCheck.isSquared) '\\therefore \\; \\mathbf{$ans}',
            ],
          ),
        );
        stepNo++;
      }

      if (topCheck.isSquared) {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNo: Undo the Square — Take the Square Root of Both Sides',
            description:
            '• To turn \$${t}^2\$ into \$$t\$, take the **square root** of **BOTH** sides.\n'
                '• **Watch Out!** Include **\$\\pm\$** because both a positive and a negative value give the same square when multiplied by themselves.',
            mathLinesLaTeX: [
              '\\sqrt{${t}^2} = \\pm\\sqrt{$rhsVal}',
              '\\therefore \\; \\mathbf{$ans}',
            ],
          ),
        );
      }

      return _buildResult(
        mode: topCheck.isSquared ? 2 : 0,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ans,
        pipeline: _buildPipelineTable([
          (op: 'Original Formula', eq: origLaTeX),
          if (term.isNotEmpty)
            (
            op: '$opWord $termTex on both sides',
            eq: '$lhsNoParens = \\frac{$topTex}{$botTex}',
            ),
          (op: 'Multiply both sides by $botTex', eq: '$prodNum = $topTex'),
          if (topCheck.otherFactors != '1')
            (
            op: 'Divide both sides by ${topCheck.otherFactors}',
            eq: '$targetPow = $rhsVal',
            ),
          if (topCheck.isSquared)
            (op: 'Take square root of both sides', eq: '\\mathbf{$ans}'),
        ]),
        steps: steps,
      );
    }

    throw FormatException('Target "$t" could not be isolated in this template.');
  }

  // ---------------------------------------------------------------------------
  // TEMPLATE 2: REPEATED-SUBJECT FRACTION `L = (Top1 ± Top2) / (Bot1 ± Bot2)`
  // ---------------------------------------------------------------------------
  static Sss1ChangeOfSubjectResult _solveTemplateRepeatedFraction({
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
      throw const FormatException(
        'Please fill in Left, Top 1, and Bottom 1 boxes.',
      );
    }

    final String lTex = MathInputSanitizer.termToLaTeX(l);
    final String t1Tex = MathInputSanitizer.termToLaTeX(top1);
    final String t2Tex =
    top2.isEmpty ? '' : MathInputSanitizer.termToLaTeX(top2);
    final String b1Tex = MathInputSanitizer.termToLaTeX(bot1);
    final String b2Tex =
    bot2.isEmpty ? '' : MathInputSanitizer.termToLaTeX(bot2);

    final String numFull = top2.isEmpty ? t1Tex : '$t1Tex $signTop $t2Tex';
    final String denFull = bot2.isEmpty ? b1Tex : '$b1Tex $signBot $b2Tex';
    final String origLaTeX = '$lTex = \\frac{$numFull}{$denFull}';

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

    String joinWithTarget(List<String> coeffs) {
      final List<String> withT = coeffs.map((s) {
        final String sgn = s.substring(0, 1);
        final String body = s.substring(1);
        return '$sgn${body == '1' ? t : '$body$t'}';
      }).toList();
      return joinSigned(withT);
    }

    // Flip signs if all t-coefficients are negative, OR if the RHS is purely negative
    // while t-coefficients have a mix of signs (avoids ugly leading minus signs like -IR/(Ir-E)).
    final bool allTNeg = tCoeffs.every((s) => s.startsWith('-'));
    final bool allConstNegAndMixedT = constTerms.isNotEmpty &&
        constTerms.every((s) => s.startsWith('-')) &&
        tCoeffs.any((s) => s.startsWith('-'));
    final bool shouldFlip = allTNeg || allConstNegAndMixedT;

    final List<String> finalTCoeffs = shouldFlip
        ? tCoeffs
        .map((s) => '${s.startsWith('+') ? '-' : '+'}${s.substring(1)}')
        .toList()
        : tCoeffs;
    final List<String> finalConst = shouldFlip
        ? constTerms
        .map((s) => '${s.startsWith('+') ? '-' : '+'}${s.substring(1)}')
        .toList()
        : constTerms;

    final String unfactoredLHS = joinWithTarget(finalTCoeffs);
    final String bracketStr = joinSigned(finalTCoeffs);
    final String rhsStr = joinSigned(finalConst);
    final String ansLaTeX = bracketStr == '1'
        ? '$t = $rhsStr'
        : '$t = \\frac{$rhsStr}{$bracketStr}';

    final String expandedLHS =
    bot2.isEmpty ? '$lTex$b1Tex' : '$lTex$b1Tex $signBot $lTex$b2Tex';

    final pipe = _buildPipelineTable([
      (op: 'Original Formula', eq: origLaTeX),
      (op: 'Multiply both sides by ($denFull)', eq: '$lTex($denFull) = $numFull'),
      if (bot2.isNotEmpty)
        (op: 'Expand bracket on LHS', eq: '$expandedLHS = $numFull'),
      (op: 'Collect all $t-terms on one side', eq: '$unfactoredLHS = $rhsStr'),
      if (finalTCoeffs.length > 1)
        (op: 'Factorise out $t', eq: '$t($bracketStr) = $rhsStr'),
      if (bracketStr != '1')
        (op: 'Divide both sides by ($bracketStr)', eq: '\\mathbf{$ansLaTeX}'),
    ]);

    final List<Sss1ChangeOfSubjectStep> steps = [];
    int stepNo = 1;

    steps.add(
      Sss1ChangeOfSubjectStep(
        title: 'Step $stepNo: Clear the Fraction by Multiplying Both Sides by \$($denFull)\$',
        description:
        '• **First Step for Fractions:** We cannot collect terms containing \$$t\$ while some are trapped on top of a fraction and others are at the bottom!\n'
            '• Multiply **BOTH** sides by the entire denominator \$($denFull)\$. On the RHS, the denominator cancels out completely.',
        mathLinesLaTeX: [
          origLaTeX,
          '$lTex \\times ($denFull) = \\frac{$numFull}{$denFull} \\times ($denFull)',
          bot2.isEmpty ? '$expandedLHS = $numFull' : '$lTex($denFull) = $numFull',
        ],
      ),
    );
    stepNo++;

    if (bot2.isNotEmpty) {
      steps.add(
        Sss1ChangeOfSubjectStep(
          title: 'Step $stepNo: Expand the Bracket on the Left-Hand Side',
          description:
          '• Multiply the outside term \$$lTex\$ by **each term** inside the bracket \$($b1Tex $signBot $b2Tex)\$:\n'
              '  1. \$$lTex \\times $b1Tex = $lTex$b1Tex\$\n'
              '  2. \$$lTex \\times ($signBot $b2Tex) = $signBot $lTex$b2Tex\$\n'
              '• Now every term is completely free of brackets and fractions!',
          mathLinesLaTeX: [
            '$lTex($denFull) = $numFull',
            '$expandedLHS = $numFull',
          ],
        ),
      );
      stepNo++;
    }

    steps.add(
      Sss1ChangeOfSubjectStep(
        title: 'Step $stepNo: Gather Every \$$t\$-Term onto One Side',
        description:
        '• **Golden Rule for Repeated Subjects:** Move **every term that contains \$$t\$** onto one side of the equals sign, and move **every term that does NOT contain \$$t\$** onto the opposite side.\n'
            '• **Watch Out!** Whenever a term crosses over the equals sign (\$=\$), its sign flips (\$+\$ becomes \$-\$, and \$-\$ becomes \$+\$).',
        mathLinesLaTeX: [
          '$expandedLHS = $numFull',
          '$unfactoredLHS = $rhsStr',
        ],
      ),
    );
    stepNo++;

    if (finalTCoeffs.length > 1) {
      steps.add(
        Sss1ChangeOfSubjectStep(
          title: 'Step $stepNo: Factorise \$$t\$ Out as the Common Factor',
          description:
          '• Right now \$$t\$ still appears in **${finalTCoeffs.length} separate terms** on the LHS (\$$unfactoredLHS\$), so we cannot divide yet.\n'
              '• **The Magic Trick (Factorisation):** Pull the common letter \$$t\$ outside a bracket! Write everything else that was multiplying \$$t\$ inside the bracket.\n'
              '• Look — \$$t\$ now appears **ONLY ONCE**!',
          mathLinesLaTeX: [
            '$unfactoredLHS = $rhsStr',
            '$t($bracketStr) = $rhsStr',
          ],
        ),
      );
      stepNo++;
    }

    if (bracketStr != '1') {
      steps.add(
        Sss1ChangeOfSubjectStep(
          title: 'Step $stepNo: Divide Both Sides by \$($bracketStr)\$',
          description:
          '• Now \$$t\$ is simply being **multiplied** by the bracket \$($bracketStr)\$.\n'
              '• Divide **BOTH** sides by \$($bracketStr)\$. On the LHS, \$($bracketStr)\$ cancels top and bottom, leaving \$$t\$ completely alone as the subject!',
          mathLinesLaTeX: [
            '\\frac{$t($bracketStr)}{$bracketStr} = \\frac{$rhsStr}{$bracketStr}',
            '\\therefore \\; \\mathbf{$ansLaTeX}',
          ],
        ),
      );
    } else {
      steps.add(
        Sss1ChangeOfSubjectStep(
          title: 'Step $stepNo: Final Rearranged Formula',
          description: '• \$$t\$ is now completely isolated on the LHS!',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{$ansLaTeX}'],
        ),
      );
    }

    return _buildResult(
      mode: 1,
      origLaTeX: origLaTeX,
      target: t,
      finalLaTeX: ansLaTeX,
      pipeline: pipe,
      steps: steps,
    );
  }

  // ---------------------------------------------------------------------------
  // TEMPLATE 3: RECIPROCAL FORMULA `1/A = 1/B ± 1/C`
  // ---------------------------------------------------------------------------
  static Sss1ChangeOfSubjectResult _solveTemplateReciprocal({
    required String t,
    required String a,
    required String b,
    required String c,
    required String sign,
  }) {
    if (a.isEmpty || b.isEmpty || c.isEmpty) {
      throw const FormatException(
        'Please enter all three denominators (e.g. u, f, v).',
      );
    }
    final String aT = MathInputSanitizer.termToLaTeX(a);
    final String bT = MathInputSanitizer.termToLaTeX(b);
    final String cT = MathInputSanitizer.termToLaTeX(c);
    final String origLaTeX =
        '\\frac{1}{$aT} = \\frac{1}{$bT} $sign \\frac{1}{$cT}';

    // Express isolated form as: 1/t = 1/p (op) 1/q = (q op p) / (pq)
    late String p;
    late String q;
    late String op;
    late String moveExplanation;
    late List<String> moveLines;

    if (t == a) {
      p = bT;
      q = cT;
      op = sign;
      moveExplanation =
      '• Look at \$$origLaTeX\$ — the fraction \$\\frac{1}{$aT}\$ is already positive and standing alone on the LHS! We can jump straight to combining the two fractions on the RHS.';
      moveLines = [origLaTeX];
    } else if (t == b) {
      p = aT;
      q = cT;
      op = sign == '+' ? '-' : '+';
      final String opWord = sign == '+' ? 'Subtract' : 'Add';
      moveExplanation =
      '• We want \$\\frac{1}{$bT}\$ to stand alone.\n'
          '• **$opWord** \$\\frac{1}{$cT}\$ on **BOTH** sides so it cancels out on the RHS, then place \$\\frac{1}{$bT}\$ on the LHS.';
      moveLines = [
        origLaTeX,
        '\\frac{1}{$aT} $op \\frac{1}{$cT} = \\frac{1}{$bT}',
        '\\frac{1}{$bT} = \\frac{1}{$aT} $op \\frac{1}{$cT}',
      ];
    } else if (t == c) {
      if (sign == '+') {
        p = aT;
        q = bT;
        op = '-';
        moveExplanation =
        '• We want \$\\frac{1}{$cT}\$ to stand alone.\n'
            '• **Subtract** \$\\frac{1}{$bT}\$ from **BOTH** sides so it cancels out on the RHS, then place \$\\frac{1}{$cT}\$ on the LHS.';
        moveLines = [
          origLaTeX,
          '\\frac{1}{$aT} - \\frac{1}{$bT} = \\frac{1}{$cT}',
          '\\frac{1}{$cT} = \\frac{1}{$aT} - \\frac{1}{$bT}',
        ];
      } else {
        p = bT;
        q = aT;
        op = '-';
        moveExplanation =
        '• **Watch Out!** In \$$origLaTeX\$, \$\\frac{1}{$cT}\$ has a **minus sign** in front of it!\n'
            '• First **add** \$\\frac{1}{$cT}\$ to both sides so it moves to the LHS and becomes **positive**, then **subtract** \$\\frac{1}{$aT}\$ from both sides.';
        moveLines = [
          origLaTeX,
          '\\frac{1}{$aT} + \\frac{1}{$cT} = \\frac{1}{$bT}',
          '\\frac{1}{$cT} = \\frac{1}{$bT} - \\frac{1}{$aT}',
        ];
      }
    } else {
      throw FormatException('Target letter "$t" must be one of $a, $b, or $c.');
    }

    final String lcd = '$p$q';
    final String expandedFrac = '\\frac{$q}{$lcd} $op \\frac{$p}{$lcd}';
    final String combinedRhs = '\\frac{$q $op $p}{$lcd}';
    final String ans = '$t = \\frac{$lcd}{$q $op $p}';

    final pipe = _buildPipelineTable([
      (op: 'Original Reciprocal Formula', eq: origLaTeX),
      (op: 'Isolate 1/$t positively on LHS', eq: '\\frac{1}{$t} = \\frac{1}{$p} $op \\frac{1}{$q}'),
      (op: 'Rewrite RHS over LCD ($lcd)', eq: '\\frac{1}{$t} = $expandedFrac'),
      (op: 'Combine into a single fraction', eq: '\\frac{1}{$t} = $combinedRhs'),
      (op: 'Take reciprocal (flip both sides)', eq: '\\mathbf{$ans}'),
    ]);

    // Also compute Method 2 (Multiply through by full LCD = a*b*c)
    final String fullLcd = '$aT$bT$cT';

    return _buildResult(
      mode: 1,
      origLaTeX: origLaTeX,
      target: t,
      finalLaTeX: ans,
      pipeline: pipe,
      steps: [
        Sss1ChangeOfSubjectStep(
          title: 'Step 1: Isolate \$\\frac{1}{$t}\$ with a Positive Sign',
          description: moveExplanation,
          mathLinesLaTeX: moveLines,
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 2: Find the Least Common Denominator (LCD) on the RHS',
          description:
          '• **Watch Out (Common Exam Mistake!):** You can **NEVER** flip individual fractions separately (for example, \$\\frac{1}{$t} = \\frac{1}{$p} $op \\frac{1}{$q}\$ does **NOT** mean \$$t = $p $op $q\$!).\n'
              '• First, combine the two fractions on the RHS into **one single fraction** using their LCD = \$$lcd\$:\n'
              '  1. Multiply top and bottom of \$\\frac{1}{$p}\$ by \$$q\$ to get \$\\frac{$q}{$lcd}\$.\n'
              '  2. Multiply top and bottom of \$\\frac{1}{$q}\$ by \$$p\$ to get \$\\frac{$p}{$lcd}\$.',
          mathLinesLaTeX: [
            '\\frac{1}{$t} = \\frac{1 \\times $q}{$p \\times $q} $op \\frac{1 \\times $p}{$q \\times $p}',
            '\\frac{1}{$t} = $expandedFrac',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 3: Combine the Numerators Over the Single Denominator \$$lcd\$',
          description:
          '• Now that both fractions share the exact same denominator \$$lcd\$, combine their numerators over one single fraction bar.',
          mathLinesLaTeX: ['\\frac{1}{$t} = $combinedRhs'],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 4: Take the Reciprocal (Flip Both Sides Upside Down)',
          description:
          '• Because we now have **one single fraction** on the LHS (\$\\frac{1}{$t}\$) equal to **one single fraction** on the RHS (\$\\frac{$q $op $p}{$lcd}\$), we can flip **BOTH** fractions upside down!\n'
              '• Flipping \$\\frac{1}{$t}\$ gives \$\\frac{$t}{1} = $t\$, and flipping \$\\frac{$q $op $p}{$lcd}\$ gives \$\\frac{$lcd}{$q $op $p}\$.',
          mathLinesLaTeX: [
            '\\frac{$t}{1} = \\frac{$lcd}{$q $op $p}',
            '\\therefore \\; \\mathbf{$ans}',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Bonus Check (Alternative Method — Multiply Through by LCD = \$$fullLcd\$)',
          description:
          '• **Alternative WAEC Method:** Multiply EVERY term in the original formula by \$$fullLcd\$ to clear all denominators at once, collect \$$t\$-terms, factorise \$$t\$, and divide. You get the exact same answer!',
          mathLinesLaTeX: [
            '$bT$cT = $aT$cT $sign $aT$bT',
            '$t($q $op $p) = $lcd \\implies \\mathbf{$ans}',
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // TEMPLATE 4: SQUARE ROOT OF A FRACTION `L = K · √((Top1 ± Top2) / (Bot1 ± Bot2))`
  // ---------------------------------------------------------------------------
  static Sss1ChangeOfSubjectResult _solveTemplateRadicalFraction({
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
    final String t2Tex =
    top2.isEmpty ? '' : MathInputSanitizer.termToLaTeX(top2);
    final String b1Tex = MathInputSanitizer.termToLaTeX(bot1);
    final String b2Tex =
    bot2.isEmpty ? '' : MathInputSanitizer.termToLaTeX(bot2);

    final String numTex = top2.isEmpty ? t1Tex : '$t1Tex $signTop $t2Tex';
    final String denTex = bot2.isEmpty ? b1Tex : '$b1Tex $signBot $b2Tex';
    final String origLaTeX = '$lTex = $kTex\\sqrt{\\frac{$numTex}{$denTex}}';

    if (l == t) {
      return _buildResult(
        mode: 2,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: origLaTeX,
        pipeline: _buildPipelineTable([
          (op: '$t is already the subject', eq: '\\mathbf{$origLaTeX}'),
        ]),
        steps: [
          Sss1ChangeOfSubjectStep(
            title: 'Already the Subject!',
            description:
            '• \$$t\$ is already standing completely alone on the Left-Hand Side.',
            mathLinesLaTeX: ['\\mathbf{$origLaTeX}'],
          ),
        ],
      );
    }

    final String lSq = _squareSymbolLaTeX(l);
    final String kSq = hasK ? _squareSymbolLaTeX(k) : '1';
    final String lhsSquared = hasK ? '\\frac{$lSq}{$kSq}' : lSq;

    final exT1 = _extractFactor(top1, t);
    final exT2 = _extractFactor(top2, t);
    final exB1 = _extractFactor(bot1, t);
    final exB2 = _extractFactor(bot2, t);

    final bool inTop = exT1.found || exT2.found;
    final bool inBot = exB1.found || exB2.found;

    // Shared opening steps for every radical-fraction case:
    List<Sss1ChangeOfSubjectStep> buildRadicalOpeningSteps() {
      final List<Sss1ChangeOfSubjectStep> out = [];
      int n = 1;
      if (hasK) {
        out.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $n: Isolate the Square Root First — Divide Both Sides by \$$kTex\$',
            description:
            '• **Why divide first?** Right now \$$kTex\$ is sitting *outside* the square root multiplying it. Isolating the square root sign before squaring makes the algebra much cleaner!\n'
                '• Divide **BOTH** sides by \$$kTex\$ so \$$kTex\$ cancels out on the RHS.',
            mathLinesLaTeX: [
              origLaTeX,
              '\\frac{$lTex}{$kTex} = \\frac{$kTex\\sqrt{\\frac{$numTex}{$denTex}}}{$kTex}',
              '\\frac{$lTex}{$kTex} = \\sqrt{\\frac{$numTex}{$denTex}}',
            ],
          ),
        );
        n++;
      }

      out.add(
        Sss1ChangeOfSubjectStep(
          title: 'Step $n: Remove the Square Root — Square Both Sides',
          description:
          '• **Why square?** Our target \$$t\$ is trapped inside the square root (\$\\sqrt{\\;}\$). Squaring is the exact opposite of taking a square root, so \$(\\sqrt{\\text{expression}})^2 = \\text{expression}\$.\n'
              '• Square **BOTH** sides carefully. ${hasK ? '**Watch Out!** Square BOTH the numerator and every factor in the denominator: \$(\\frac{$lTex}{$kTex})^2 = \\frac{$lSq}{$kSq}\$.' : 'On the LHS, \$($lTex)^2 = $lSq\$, and on the RHS the square root sign disappears completely!'}',
          mathLinesLaTeX: [
            hasK
                ? '\\left(\\frac{$lTex}{$kTex}\\right)^2 = \\left(\\sqrt{\\frac{$numTex}{$denTex}}\\right)^2'
                : '($lTex)^2 = \\left(\\sqrt{\\frac{$numTex}{$denTex}}\\right)^2',
            '$lhsSquared = \\frac{$numTex}{$denTex}',
          ],
        ),
      );
      return out;
    }

    // -------------------------------------------------------------------------
    // SPECIAL CASE A: Target appears squared in Top AND linear in Bottom!
    // e.g. x = √((n² - m²)/m), make m subject
    // -------------------------------------------------------------------------
    if (inTop &&
        inBot &&
        bot2.isEmpty &&
        !exB1.isSquared &&
        (exT1.isSquared || exT2.isSquared)) {
      final bool isT2 = exT2.found;
      final String otherTop = isT2 ? t1Tex : t2Tex;
      final bool sqTermNegOnRHS = isT2 && signTop == '-';
      final String bCoeff =
      exB1.otherFactors == '1' ? lSq : '${exB1.otherFactors}$lSq';
      final String aCoeff = isT2 ? exT2.otherFactors : exT1.otherFactors;
      final String aQuad =
      hasK ? (aCoeff == '1' ? kSq : '$kSq$aCoeff') : aCoeff;
      final String cQuad = hasK ? '$kSq$otherTop' : otherTop;

      final bool cIsPositiveInQuad =
      sqTermNegOnRHS ? false : (isT2 ? true : signTop == '+');
      final String bSignInQuad = sqTermNegOnRHS ? '+' : '-';
      final String cSignInQuad = cIsPositiveInQuad ? '+' : '-';
      final String aPrefix = aQuad == '1' ? '' : aQuad;

      final String quadEq =
          '$aPrefix${t}^2 $bSignInQuad $bCoeff$t $cSignInQuad $cQuad = 0';

      final String negBStr = sqTermNegOnRHS ? '-$bCoeff' : bCoeff;
      final String discSign = cIsPositiveInQuad ? '-' : '+';
      final String fourAC =
      aQuad == '1' ? '4$cQuad' : '4($aQuad)($cQuad)';
      final String denom2A = aQuad == '1' ? '2' : '2($aQuad)';

      final String ansLaTeX =
          '$t = \\frac{$negBStr \\pm \\sqrt{($bCoeff)^2 $discSign $fourAC}}{$denom2A}';

      final pipe = _buildPipelineTable([
        (op: 'Original Formula', eq: origLaTeX),
        if (hasK)
          (
          op: 'Divide both sides by $kTex',
          eq: '\\frac{$lTex}{$kTex} = \\sqrt{\\frac{$numTex}{$denTex}}',
          ),
        (
        op: 'Square both sides to remove √',
        eq: '$lhsSquared = \\frac{$numTex}{$denTex}',
        ),
        (
        op: 'Multiply by denominator',
        eq: '$bCoeff$t = ${hasK ? '$kSq($numTex)' : numTex}',
        ),
        (op: 'Rearrange into quadratic in $t', eq: quadEq),
        (op: 'Apply Quadratic Formula', eq: '\\mathbf{$ansLaTeX}'),
      ]);

      final List<Sss1ChangeOfSubjectStep> steps = buildRadicalOpeningSteps();
      int stepNo = steps.length + 1;

      steps.add(
        Sss1ChangeOfSubjectStep(
          title: 'Step $stepNo: Clear the Denominator (\$$denTex\$)',
          description:
          '• Multiply **BOTH** sides by \$$denTex\$${hasK ? ' (and by \$$kSq\$ to clear the left denominator as well)' : ''} so there are no fractions left anywhere.',
          mathLinesLaTeX: [
            '$lhsSquared = \\frac{$numTex}{$denTex}',
            '$bCoeff$t = ${hasK ? '$kSq($numTex)' : numTex}',
          ],
        ),
      );
      stepNo++;

      steps.add(
        Sss1ChangeOfSubjectStep(
          title: 'Step $stepNo: Recognise & Rearrange Into a Standard Quadratic Equation',
          description:
          '• **Spot the Pattern!** Notice that our target letter appears as **BOTH** \$${t}^2\$ (squared) AND \$$t\$ (linear). That means this is a **quadratic equation** in \$$t\$!\n'
              '• Move every term onto one side so the equation equals **0**, matching the standard form \$a${t}^2 + b$t + c = 0\$.\n'
              '• Comparing coefficients gives: \$a = $aQuad\$, \$b = ${sqTermNegOnRHS ? bCoeff : '-$bCoeff'}\$, and \$c = ${cIsPositiveInQuad ? cQuad : '-$cQuad'}\$.',
          mathLinesLaTeX: [
            quadEq,
            'a = $aQuad, \\quad b = ${sqTermNegOnRHS ? bCoeff : '-$bCoeff'}, \\quad c = ${cIsPositiveInQuad ? cQuad : '-$cQuad'}',
          ],
        ),
      );
      stepNo++;

      steps.add(
        Sss1ChangeOfSubjectStep(
          title: 'Step $stepNo: Substitute \$a, b, c\$ Into the Quadratic Formula',
          description:
          '• Because we cannot factorise this algebraic quadratic by inspection, apply the **Quadratic Formula**: \$$t = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}\$.\n'
              '• Substitute \$a = $aQuad\$, \$b = ${sqTermNegOnRHS ? bCoeff : '-$bCoeff'}\$, and \$c = ${cIsPositiveInQuad ? cQuad : '-$cQuad'}\$, then simplify the signs carefully under the square root!',
          mathLinesLaTeX: [
            '$t = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}',
            '$t = \\frac{-(${sqTermNegOnRHS ? bCoeff : '-$bCoeff'}) \\pm \\sqrt{(${sqTermNegOnRHS ? bCoeff : '-$bCoeff'})^2 - 4($aQuad)(${cIsPositiveInQuad ? cQuad : '-$cQuad'})}}{2($aQuad)}',
            '\\therefore \\; \\mathbf{$ansLaTeX}',
          ],
        ),
      );

      return _buildResult(
        mode: 2,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ansLaTeX,
        pipeline: pipe,
        steps: steps,
      );
    }

    // -------------------------------------------------------------------------
    // CASE B: Target appears ONLY in Numerator (Top1 or Top2)
    // -------------------------------------------------------------------------
    if (inTop && !inBot) {
      final bool isT1 = exT1.found;
      final ex = isT1 ? exT1 : exT2;
      final String otherTop = isT1 ? t2Tex : t1Tex;

      final String lhsCross =
      hasK ? '\\frac{$lSq($denTex)}{$kSq}' : '$denTex$lSq';
      String isolatedTerm;
      String moveTip;
      if (otherTop.isEmpty) {
        isolatedTerm = lhsCross;
        moveTip = '';
      } else if (isT1) {
        final String inv = signTop == '+' ? '-' : '+';
        isolatedTerm = '$lhsCross $inv $otherTop';
        moveTip =
        '• Because \$$otherTop\$ is ${signTop == '+' ? 'added to' : 'subtracted from'} the \$$t\$-term, **${signTop == '+' ? 'subtract' : 'add'}** \$$otherTop\$ on **BOTH** sides.';
      } else {
        isolatedTerm =
        signTop == '+' ? '$lhsCross - $otherTop' : '$otherTop - $lhsCross';
        moveTip = signTop == '+'
            ? '• **Subtract** \$$otherTop\$ from **BOTH** sides so the \$$t\$-term stands alone.'
            : '• **Watch Out!** The \$$t\$-term has a minus sign on the RHS. Add it to the LHS (so it becomes positive!) and subtract \$$lhsCross\$ from both sides.';
      }

      final String targetPow = ex.isSquared ? '${t}^2' : t;
      final String fullTargetTerm =
      ex.otherFactors == '1' ? targetPow : '${ex.otherFactors}$targetPow';
      final String divided = ex.otherFactors == '1'
          ? isolatedTerm
          : '\\frac{$isolatedTerm}{${ex.otherFactors}}';
      final String ansLaTeX =
      ex.isSquared ? '$t = \\pm\\sqrt{$divided}' : '$t = $divided';

      final pipe = _buildPipelineTable([
        (op: 'Original Formula', eq: origLaTeX),
        if (hasK)
          (
          op: 'Divide both sides by $kTex (Isolate √)',
          eq: '\\frac{$lTex}{$kTex} = \\sqrt{\\frac{$numTex}{$denTex}}',
          ),
        (
        op: 'Square both sides to remove √',
        eq: '$lhsSquared = \\frac{$numTex}{$denTex}',
        ),
        (op: 'Multiply both sides by $denTex', eq: '$lhsCross = $numTex'),
        if (otherTop.isNotEmpty)
          (op: 'Isolate the $t-term', eq: '$fullTargetTerm = $isolatedTerm'),
        if (ex.otherFactors != '1')
          (
          op: 'Divide both sides by ${ex.otherFactors}',
          eq: '$targetPow = $divided',
          ),
        if (ex.isSquared)
          (op: 'Take square root of both sides', eq: '\\mathbf{$ansLaTeX}'),
      ]);

      final List<Sss1ChangeOfSubjectStep> steps = buildRadicalOpeningSteps();
      int stepNo = steps.length + 1;

      steps.add(
        Sss1ChangeOfSubjectStep(
          title: 'Step $stepNo: Clear the Denominator — Multiply Both Sides by \$$denTex\$',
          description:
          '• Multiply **BOTH** sides by the denominator \$$denTex\$ so the fraction disappears completely.\n'
              '• On the RHS, \$$denTex\$ cancels top and bottom, leaving only the numerator \$$numTex\$.',
          mathLinesLaTeX: [
            '$denTex \\times $lhsSquared = \\frac{$numTex}{$denTex} \\times $denTex',
            '$lhsCross = $numTex',
          ],
        ),
      );
      stepNo++;

      if (otherTop.isNotEmpty) {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNo: Isolate the Term Containing \$$t\$ (\$$fullTargetTerm\$)',
            description:
            '$moveTip\n• Write the isolated term \$$fullTargetTerm\$ cleanly on the LHS.',
            mathLinesLaTeX: ['$fullTargetTerm = $isolatedTerm'],
          ),
        );
        stepNo++;
      }

      if (ex.otherFactors != '1') {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNo: Divide Both Sides by \$${ex.otherFactors}\$',
            description:
            '• Because \$$targetPow\$ is multiplied by \$${ex.otherFactors}\$, divide **BOTH** sides by \$${ex.otherFactors}\$ so it cancels out on the LHS.',
            mathLinesLaTeX: [
              '\\frac{$fullTargetTerm}{${ex.otherFactors}} = \\frac{$isolatedTerm}{${ex.otherFactors}}',
              '$targetPow = $divided',
              if (!ex.isSquared) '\\therefore \\; \\mathbf{$ansLaTeX}',
            ],
          ),
        );
        stepNo++;
      } else if (!ex.isSquared) {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNo: Write \$$t\$ as the Subject on the LHS',
            description: '• \$$t\$ is now completely alone on the LHS!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{$ansLaTeX}'],
          ),
        );
        stepNo++;
      }

      if (ex.isSquared) {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNo: Undo the Square — Take the Square Root of Both Sides',
            description:
            '• We have \$${t}^2 = $divided\$, but we want \$$t\$ (without the power of 2).\n'
                '• Take the **square root** of **BOTH** sides, and include **\$\\pm\$** because both a positive and a negative root square to the same value!',
            mathLinesLaTeX: [
              '\\sqrt{${t}^2} = \\pm\\sqrt{$divided}',
              '\\therefore \\; \\mathbf{$ansLaTeX}',
            ],
          ),
        );
      }

      return _buildResult(
        mode: 2,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ansLaTeX,
        pipeline: pipe,
        steps: steps,
      );
    }

    // -------------------------------------------------------------------------
    // CASE C: Target appears ONLY in Denominator (Bot1 or Bot2)
    // -------------------------------------------------------------------------
    if (inBot && !inTop) {
      final bool isB1 = exB1.found;
      final ex = isB1 ? exB1 : exB2;
      final String otherBot = isB1 ? b2Tex : b1Tex;

      final String rhsFrac = hasK
          ? '\\frac{$kSq($numTex)}{$lSq}'
          : '\\frac{$numTex}{$lSq}';

      String isolatedTerm;
      String moveTip;
      if (otherBot.isEmpty) {
        isolatedTerm = rhsFrac;
        moveTip = '';
      } else if (isB1) {
        final String inv = signBot == '+' ? '-' : '+';
        isolatedTerm = '$rhsFrac $inv $otherBot';
        moveTip =
        '• Because \$$otherBot\$ is ${signBot == '+' ? 'added to' : 'subtracted from'} the \$$t\$-term, **${signBot == '+' ? 'subtract' : 'add'}** \$$otherBot\$ on **BOTH** sides.';
      } else {
        isolatedTerm =
        signBot == '+' ? '$rhsFrac - $otherBot' : '$otherBot - $rhsFrac';
        moveTip = signBot == '+'
            ? '• **Subtract** \$$otherBot\$ from **BOTH** sides so the \$$t\$-term stands alone.'
            : '• **Watch Out!** The \$$t\$-term has a minus sign. Add it to the opposite side so it becomes positive, and subtract \$$rhsFrac\$ from both sides.';
      }

      final String targetPow = ex.isSquared ? '${t}^2' : t;
      final String fullTargetTerm =
      ex.otherFactors == '1' ? targetPow : '${ex.otherFactors}$targetPow';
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
          (
          op: 'Divide both sides by $kTex (Isolate √)',
          eq: '\\frac{$lTex}{$kTex} = \\sqrt{\\frac{$numTex}{$denTex}}',
          ),
        (
        op: 'Square both sides to remove √',
        eq: '$lhsSquared = \\frac{$numTex}{$denTex}',
        ),
        (
        op: 'Multiply by ($denTex) & isolate it',
        eq: '$denTex = $rhsFrac',
        ),
        if (otherBot.isNotEmpty)
          (op: 'Isolate the $t-term', eq: '$fullTargetTerm = $isolatedTerm'),
        if (ex.otherFactors != '1')
          (
          op: 'Divide both sides by ${ex.otherFactors}',
          eq: '$targetPow = $divided',
          ),
        if (ex.isSquared)
          (op: 'Take square root of both sides', eq: '\\mathbf{$ansLaTeX}'),
      ]);

      final List<Sss1ChangeOfSubjectStep> steps = buildRadicalOpeningSteps();
      int stepNo = steps.length + 1;

      steps.add(
        Sss1ChangeOfSubjectStep(
          title: 'Step $stepNo: Bring \$$t\$ Out of the Denominator (Cross-Multiply)',
          description:
          '• Our target \$$t\$ is currently trapped in the **denominator** (\$($denTex)\$). Remember: a subject must NEVER stay at the bottom of a fraction!\n'
              '• Cross-multiply (multiply both sides by \$($denTex)\$${hasK ? ' and by \$$kSq\$' : ''}) so \$($denTex)\$ moves up onto the main line.',
          mathLinesLaTeX: [
            '$lhsSquared = \\frac{$numTex}{$denTex}',
            '$lSq($denTex) = ${hasK ? '$kSq($numTex)' : numTex}',
          ],
        ),
      );
      stepNo++;

      steps.add(
        Sss1ChangeOfSubjectStep(
          title: 'Step $stepNo: Divide Both Sides by \$$lSq\$ to Free \$($denTex)\$',
          description:
          '• Divide **BOTH** sides by \$$lSq\$ so \$$lSq\$ cancels out on the LHS, leaving \$$denTex\$ standing freely on the LHS.',
          mathLinesLaTeX: [
            '\\frac{$lSq($denTex)}{$lSq} = $rhsFrac',
            '$denTex = $rhsFrac',
          ],
        ),
      );
      stepNo++;

      if (otherBot.isNotEmpty) {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNo: Isolate the \$$t\$-Term (\$$fullTargetTerm\$)',
            description: moveTip,
            mathLinesLaTeX: [
              '$fullTargetTerm = $isolatedTerm',
              if (ex.otherFactors == '1' && !ex.isSquared)
                '\\therefore \\; \\mathbf{$ansLaTeX}',
            ],
          ),
        );
        stepNo++;
      }

      if (ex.otherFactors != '1') {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNo: Divide Both Sides by \$${ex.otherFactors}\$',
            description:
            '• Right now \$$targetPow\$ is still multiplied by \$${ex.otherFactors}\$.\n'
                '• Divide **BOTH** sides by \$${ex.otherFactors}\$ (which places \$${ex.otherFactors}\$ into the denominator on the RHS) so \$$targetPow\$ stands completely alone!',
            mathLinesLaTeX: [
              '\\frac{$fullTargetTerm}{${ex.otherFactors}} = $divided',
              '$targetPow = $divided',
              if (!ex.isSquared) '\\therefore \\; \\mathbf{$ansLaTeX}',
            ],
          ),
        );
        stepNo++;
      } else if (otherBot.isEmpty && !ex.isSquared) {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNo: Final Rearranged Formula',
            description: '• \$$t\$ is now completely isolated on the LHS!',
            mathLinesLaTeX: ['\\therefore \\; \\mathbf{$ansLaTeX}'],
          ),
        );
        stepNo++;
      }

      if (ex.isSquared) {
        steps.add(
          Sss1ChangeOfSubjectStep(
            title: 'Step $stepNo: Undo the Square — Take the Square Root of Both Sides',
            description:
            '• Finally, take the **square root** of **BOTH** sides to turn \$${t}^2\$ into \$$t\$.\n'
                '• **Watch Out!** Remember to put **\$\\pm\$** in front of the square root for a general algebraic formula.',
            mathLinesLaTeX: [
              '\\sqrt{${t}^2} = \\pm\\sqrt{$divided}',
              '\\therefore \\; \\mathbf{$ansLaTeX}',
            ],
          ),
        );
      }

      return _buildResult(
        mode: 2,
        origLaTeX: origLaTeX,
        target: t,
        finalLaTeX: ansLaTeX,
        pipeline: pipe,
        steps: steps,
      );
    }

    throw FormatException(
      'Could not isolate "$t" automatically. Make sure "$t" is placed in one of the formula boxes.',
    );
  }

  // ===========================================================================
  // MASTER ROUTER (PRESETS, AI VISION & QUICK-TYPE EQUATIONS)
  // ===========================================================================
  static Sss1ChangeOfSubjectResult solve({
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
      return Sss1ChangeOfSubjectResult.error(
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
  static Sss1ChangeOfSubjectResult _solveVelocity(String target) {
    final String t = target.toLowerCase();
    if (t == 'u' || t == 'a' || t == 't' || t == 'v') {
      return _solveTemplateLinear(
        t: t,
        l: 'v',
        a: 'u',
        b: 'a',
        c: 't',
        sign: '+',
      );
    }
    throw const FormatException(
      'For v = u + at, choose target letter u, a, or t.',
    );
  }

  static Sss1ChangeOfSubjectResult _solveStraightLine(String target) {
    final String t = target.toLowerCase();
    if (t == 'x' || t == 'm' || t == 'c' || t == 'y') {
      return _solveTemplateLinear(
        t: t,
        l: 'y',
        a: 'c',
        b: 'm',
        c: 'x',
        sign: '+',
      );
    }
    throw const FormatException(
      'For y = mx + c, choose target letter x, m, or c.',
    );
  }

  static Sss1ChangeOfSubjectResult _solveWaecT3PrS(String target) {
    return _solveTemplateFractionPlusTerm(
      t: target,
      l: 't',
      top: '3P',
      bot: 'r',
      term: 'S',
      sign: '+',
    );
  }

  static Sss1ChangeOfSubjectResult _solveWaecVpih2(String target) {
    final pipe = _buildPipelineTable([
      (
      op: 'Original WAEC Formula',
      eq: 'V = \\pi h^2\\left(r - \\frac{h}{3}\\right)',
      ),
      (
      op: 'Divide both sides by πh²',
      eq: '\\frac{V}{\\pi h^2} = r - \\frac{h}{3}',
      ),
      (
      op: 'Add h/3 to both sides',
      eq: '\\frac{V}{\\pi h^2} + \\frac{h}{3} = r',
      ),
      (
      op: 'Write r on LHS (or combine LCD)',
      eq: '\\mathbf{r = \\frac{V}{\\pi h^2} + \\frac{h}{3} = \\frac{3V + \\pi h^3}{3\\pi h^2}}',
      ),
    ]);
    return _buildResult(
      mode: 0,
      origLaTeX: 'V = \\pi h^2\\left(r - \\frac{h}{3}\\right)',
      target: 'r',
      finalLaTeX: 'r = \\frac{V}{\\pi h^2} + \\frac{h}{3}',
      pipeline: pipe,
      steps: const [
        Sss1ChangeOfSubjectStep(
          title: 'Step 1: Divide Both Sides by \$\\pi h^2\$ to Open the Bracket',
          description:
          '• **Smart Shortcut:** Our target \$r\$ is trapped inside the bracket \$\\left(r - \\frac{h}{3}\\right)\$, and the whole bracket is being multiplied by \$\\pi h^2\$.\n'
              '• Instead of expanding the bracket, divide **BOTH** sides by \$\\pi h^2\$ first! On the RHS, \$\\pi h^2\$ cancels top and bottom, freeing \$r - \\frac{h}{3}\$ immediately.',
          mathLinesLaTeX: [
            'V = \\pi h^2\\left(r - \\frac{h}{3}\\right)',
            '\\frac{V}{\\pi h^2} = \\frac{\\pi h^2\\left(r - \\frac{h}{3}\\right)}{\\pi h^2}',
            '\\frac{V}{\\pi h^2} = r - \\frac{h}{3}',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 2: Add \$\\frac{h}{3}\$ to Both Sides to Isolate \$r\$',
          description:
          '• Now \$\\frac{h}{3}\$ is being **subtracted** from \$r\$.\n'
              '• Add \$\\frac{h}{3}\$ to **BOTH** sides. On the RHS, \$-\\frac{h}{3} + \\frac{h}{3} = 0\$, leaving \$r\$ completely alone!',
          mathLinesLaTeX: [
            '\\frac{V}{\\pi h^2} + \\frac{h}{3} = r - \\frac{h}{3} + \\frac{h}{3}',
            '\\frac{V}{\\pi h^2} + \\frac{h}{3} = r',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 3: Write \$r\$ on the Left-Hand Side',
          description:
          '• Swap both sides so the new subject \$r\$ sits cleanly on the LHS.',
          mathLinesLaTeX: ['\\therefore \\; \\mathbf{r = \\frac{V}{\\pi h^2} + \\frac{h}{3}}'],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 4: Optional Single-Fraction Exam Form (Using LCD = \$3\\pi h^2\$)',
          description:
          '• **Exam Tip:** Sometimes multiple-choice (WAEC OBJ) answers combine the two fractions into one single fraction!\n'
              '• The Least Common Denominator of \$\\pi h^2\$ and \$3\$ is \$3\\pi h^2\$.\n'
              '  1. Multiply top and bottom of \$\\frac{V}{\\pi h^2}\$ by \$3\$ to get \$\\frac{3V}{3\\pi h^2}\$.\n'
              '  2. Multiply top and bottom of \$\\frac{h}{3}\$ by \$\\pi h^2\$ to get \$\\frac{\\pi h^3}{3\\pi h^2}\$ (remember: \$h \\times h^2 = h^3\$!).',
          mathLinesLaTeX: [
            'r = \\frac{3V}{3\\pi h^2} + \\frac{\\pi h^3}{3\\pi h^2}',
            '\\mathbf{r = \\frac{3V + \\pi h^3}{3\\pi h^2}}',
          ],
        ),
      ],
    );
  }

  static Sss1ChangeOfSubjectResult _solveApSeries(String target) {
    final pipe = _buildPipelineTable([
      (op: 'Original Formula', eq: 'S = \\frac{n}{2}[2a + (n - 1)d]'),
      (op: 'Multiply both sides by 2', eq: '2S = n[2a + (n - 1)d]'),
      (op: 'Divide both sides by n', eq: '\\frac{2S}{n} = 2a + (n - 1)d'),
      (op: 'Subtract 2a from both sides', eq: '\\frac{2S}{n} - 2a = (n - 1)d'),
      (
      op: 'Combine RHS/LHS over LCD n',
      eq: '\\frac{2S - 2an}{n} = (n - 1)d',
      ),
      (op: 'Divide by (n − 1)', eq: '\\mathbf{d = \\frac{2S - 2an}{n(n - 1)}}'),
    ]);
    return _buildResult(
      mode: 0,
      origLaTeX: 'S = \\frac{n}{2}[2a + (n - 1)d]',
      target: 'd',
      finalLaTeX: 'd = \\frac{2S - 2an}{n(n - 1)}',
      pipeline: pipe,
      steps: const [
        Sss1ChangeOfSubjectStep(
          title: 'Step 1: Clear the Fraction — Multiply Both Sides by \$2\$',
          description:
          '• **Goal:** Unwrap the formula layer by layer from the outside in until \$d\$ stands completely alone.\n'
              '• First, clear the denominator \$2\$ by multiplying **BOTH** sides by \$2\$. On the RHS, \$2 \\times \\frac{n}{2} = n\$.',
          mathLinesLaTeX: [
            'S = \\frac{n}{2}[2a + (n - 1)d]',
            '2 \\times S = 2 \\times \\frac{n}{2}[2a + (n - 1)d]',
            '2S = n[2a + (n - 1)d]',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 2: Remove the Outside Factor \$n\$ — Divide Both Sides by \$n\$',
          description:
          '• Now \$n\$ is multiplying the entire square bracket \$[2a + (n - 1)d]\$.\n'
              '• Divide **BOTH** sides by \$n\$ so \$n\$ cancels on the RHS and the outer square bracket drops away cleanly!',
          mathLinesLaTeX: [
            '\\frac{2S}{n} = \\frac{n[2a + (n - 1)d]}{n}',
            '\\frac{2S}{n} = 2a + (n - 1)d',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 3: Peel Off \$2a\$ — Subtract \$2a\$ from Both Sides',
          description:
          '• By **Reverse BODMAS**, undo the addition of \$2a\$ before dividing by \$(n - 1)\$.\n'
              '• Subtract \$2a\$ from **BOTH** sides so \$2a - 2a = 0\$ on the RHS.',
          mathLinesLaTeX: [
            '\\frac{2S}{n} - 2a = 2a - 2a + (n - 1)d',
            '\\frac{2S}{n} - 2a = (n - 1)d',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 4: Combine \$\\frac{2S}{n} - 2a\$ Into One Clean Fraction',
          description:
          '• Rewrite \$2a\$ as \$\\frac{2a}{1} = \\frac{2an}{n}\$ so both terms on the LHS share the common denominator \$n\$.\n'
              '• Subtract their numerators to get \$\\frac{2S - 2an}{n}\$.',
          mathLinesLaTeX: [
            '\\frac{2S}{n} - \\frac{2an}{n} = (n - 1)d',
            '\\frac{2S - 2an}{n} = (n - 1)d',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 5: Divide Both Sides by \$(n - 1)\$ to Isolate \$d\$',
          description:
          '• Finally, \$d\$ is multiplied by the bracket \$(n - 1)\$.\n'
              '• Divide **BOTH** sides by \$(n - 1)\$ (which puts \$(n - 1)\$ beside \$n\$ in the denominator on the LHS), then write \$d\$ on the LHS!',
          mathLinesLaTeX: [
            '\\frac{2S - 2an}{n(n - 1)} = \\frac{(n - 1)d}{n - 1}',
            '\\therefore \\; \\mathbf{d = \\frac{2S - 2an}{n(n - 1)}}',
          ],
        ),
      ],
    );
  }

  static Sss1ChangeOfSubjectResult _solveRSt(String target) {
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

  static Sss1ChangeOfSubjectResult _solveLensMinus(String target) {
    return _solveTemplateReciprocal(
      t: target,
      a: 'u',
      b: 'f',
      c: 'v',
      sign: '-',
    );
  }

  static Sss1ChangeOfSubjectResult _solveWaecCurrentI(String target) {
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

  static Sss1ChangeOfSubjectResult _solveXabYba(String target) {
    final pipe = _buildPipelineTable([
      (op: 'Original Formula', eq: 'x(a - b) = y(b + a)'),
      (op: 'Expand both brackets', eq: 'ax - bx = by + ay'),
      (op: 'Collect a-terms on LHS, others on RHS', eq: 'ax - ay = by + bx'),
      (op: 'Factorise a on LHS (and b on RHS)', eq: 'a(x - y) = b(x + y)'),
      (
      op: 'Divide both sides by (x − y)',
      eq: '\\mathbf{a = \\frac{b(x + y)}{x - y}}',
      ),
    ]);
    return _buildResult(
      mode: 1,
      origLaTeX: 'x(a - b) = y(b + a)',
      target: 'a',
      finalLaTeX: 'a = \\frac{b(x + y)}{x - y}',
      pipeline: pipe,
      steps: const [
        Sss1ChangeOfSubjectStep(
          title: 'Step 1: Expand Both Brackets Completely',
          description:
          '• **Why expand?** Our target letter \$a\$ is trapped inside **two different brackets** — one on the LHS and one on the RHS! We must open both brackets before we can bring all \$a\$-terms together.\n'
              '• Multiply \$x\$ into \$(a - b)\$ to get \$ax - bx\$, and multiply \$y\$ into \$(b + a)\$ to get \$by + ay\$.',
          mathLinesLaTeX: [
            'x(a - b) = y(b + a)',
            'x \\cdot a - x \\cdot b = y \\cdot b + y \\cdot a',
            'ax - bx = by + ay',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 2: Collect All \$a\$-Terms on the LHS and Non-\$a\$ Terms on the RHS',
          description:
          '• Move \$+ay\$ from the RHS to the LHS — its sign flips to \$-ay\$.\n'
              '• Move \$-bx\$ from the LHS to the RHS — its sign flips to \$+bx\$.\n'
              '• Now every term on the LHS contains \$a\$, and no term on the RHS contains \$a\$!',
          mathLinesLaTeX: [
            'ax - bx = by + ay',
            'ax - ay = by + bx',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 3: Factorise Out \$a\$ on the LHS (and \$b\$ on the RHS)',
          description:
          '• Since \$a\$ appears in both \$ax\$ and \$-ay\$, pull \$a\$ outside a bracket: \$ax - ay = a(x - y)\$.\n'
              '• On the RHS, notice \$b\$ is also common to both \$by\$ and \$bx\$, so we can tidy it up as \$b(y + x) = b(x + y)\$.',
          mathLinesLaTeX: [
            'ax - ay = by + bx',
            'a(x - y) = b(x + y)',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 4: Divide Both Sides by \$(x - y)\$ to Isolate \$a\$',
          description:
          '• Now \$a\$ is multiplied by \$(x - y)\$. Divide **BOTH** sides by \$(x - y)\$.\n'
              '• On the LHS, \$(x - y)\$ cancels top and bottom, leaving \$a\$ completely alone as the subject!',
          mathLinesLaTeX: [
            '\\frac{a(x - y)}{x - y} = \\frac{b(x + y)}{x - y}',
            '\\therefore \\; \\mathbf{a = \\frac{b(x + y)}{x - y}}',
          ],
        ),
      ],
    );
  }

  static Sss1ChangeOfSubjectResult _solveAyAz1(String target) {
    final pipe = _buildPipelineTable([
      (op: 'Original Formula', eq: '\\frac{a}{y} + \\frac{a}{z} = 1'),
      (op: 'Multiply every term by LCD (yz)', eq: 'az + ay = yz'),
      (op: 'Factorise out a on LHS', eq: 'a(y + z) = yz'),
      (op: 'Divide both sides by (y + z)', eq: '\\mathbf{a = \\frac{yz}{y + z}}'),
    ]);
    return _buildResult(
      mode: 1,
      origLaTeX: '\\frac{a}{y} + \\frac{a}{z} = 1',
      target: 'a',
      finalLaTeX: 'a = \\frac{yz}{y + z}',
      pipeline: pipe,
      steps: const [
        Sss1ChangeOfSubjectStep(
          title: 'Step 1: Find the LCD and Clear All Denominators',
          description:
          '• The denominators are \$y\$ and \$z\$, so their Least Common Denominator (LCD) is \$yz\$.\n'
              '• **Watch Out!** Multiply **EVERY SINGLE TERM** on both sides — including the \$1\$ on the RHS — by \$yz\$:\n'
              '  1. \$yz \\times \\frac{a}{y} = az\$ (\$y\$ cancels!)\n'
              '  2. \$yz \\times \\frac{a}{z} = ay\$ (\$z\$ cancels!)\n'
              '  3. \$yz \\times 1 = yz\$',
          mathLinesLaTeX: [
            '\\frac{a}{y} + \\frac{a}{z} = 1',
            'yz\\left(\\frac{a}{y}\\right) + yz\\left(\\frac{a}{z}\\right) = yz(1)',
            'az + ay = yz',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 2: Factorise \$a\$ Out on the Left-Hand Side',
          description:
          '• Notice that \$a\$ appears in both terms on the LHS (\$az + ay\$).\n'
              '• Pull \$a\$ outside a bracket as the common factor so \$a\$ appears **only once**: \$a(z + y) = a(y + z)\$.',
          mathLinesLaTeX: ['a(y + z) = yz'],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 3: Divide Both Sides by \$(y + z)\$ to Isolate \$a\$',
          description:
          '• Divide **BOTH** sides by the bracket \$(y + z)\$. On the LHS, \$(y + z)\$ cancels top and bottom, leaving \$a\$ alone!',
          mathLinesLaTeX: [
            '\\frac{a(y + z)}{y + z} = \\frac{yz}{y + z}',
            '\\therefore \\; \\mathbf{a = \\frac{yz}{y + z}}',
          ],
        ),
      ],
    );
  }

  static Sss1ChangeOfSubjectResult _solveAxBcx(String target) {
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
        Sss1ChangeOfSubjectStep(
          title: 'Step 1: Expand the Bracket on the Right-Hand Side',
          description:
          '• Our target \$x\$ appears both on the LHS and inside the bracket \$(c + x)\$ on the RHS.\n'
              '• Multiply \$b\$ by each term inside the bracket: \$b \\times c = bc\$ and \$b \\times x = bx\$.',
          mathLinesLaTeX: [
            'ax = b(c + x)',
            'ax = bc + bx',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 2: Collect All \$x\$-Terms on the Left-Hand Side',
          description:
          '• Subtract \$bx\$ from **BOTH** sides so \$+bx\$ moves across to the LHS as \$-bx\$.\n'
              '• Now both \$x\$-terms stand together on the LHS, while \$bc\$ stays on the RHS.',
          mathLinesLaTeX: [
            'ax - bx = bc + bx - bx',
            'ax - bx = bc',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 3: Factorise \$x\$ Out as the Common Factor',
          description:
          '• Pull the common letter \$x\$ outside a bracket so it appears only once: \$ax - bx = x(a - b)\$.',
          mathLinesLaTeX: ['x(a - b) = bc'],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 4: Divide Both Sides by \$(a - b)\$ to Isolate \$x\$',
          description:
          '• Divide **BOTH** sides by \$(a - b)\$. On the LHS, \$(a - b)\$ cancels top and bottom, leaving \$x\$ alone as the subject!',
          mathLinesLaTeX: [
            '\\frac{x(a - b)}{a - b} = \\frac{bc}{a - b}',
            '\\therefore \\; \\mathbf{x = \\frac{bc}{a - b}}',
          ],
        ),
      ],
    );
  }

  static Sss1ChangeOfSubjectResult _solvePendulumG(String target) {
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

  static Sss1ChangeOfSubjectResult _solveWaecImpedance(String target) {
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

  static Sss1ChangeOfSubjectResult _solveWaecTPq(String target) {
    final pipe = _buildPipelineTable([
      (op: 'Original WAEC Formula', eq: 't = \\sqrt{\\frac{pq}{r} - r^2q}'),
      (op: 'Square both sides', eq: 't^2 = \\frac{pq}{r} - r^2q'),
      (op: 'Multiply every term by r', eq: 'rt^2 = pq - r^3q'),
      (op: 'Factorise q out on RHS', eq: 'rt^2 = q(p - r^3)'),
      (
      op: 'Divide both sides by (p − r³)',
      eq: '\\mathbf{q = \\frac{rt^2}{p - r^3}}',
      ),
    ]);
    return _buildResult(
      mode: 2,
      origLaTeX: 't = \\sqrt{\\frac{pq}{r} - r^2q}',
      target: 'q',
      finalLaTeX: 'q = \\frac{rt^2}{p - r^3}',
      pipeline: pipe,
      steps: const [
        Sss1ChangeOfSubjectStep(
          title: 'Step 1: Remove the Square Root — Square Both Sides',
          description:
          '• Because our target \$q\$ is trapped inside the square root sign, square **BOTH** sides first.\n'
              '• On the LHS, \$t\$ becomes \$t^2\$. On the RHS, squaring cancels the square root completely.',
          mathLinesLaTeX: [
            't = \\sqrt{\\frac{pq}{r} - r^2q}',
            't^2 = \\left(\\sqrt{\\frac{pq}{r} - r^2q}\\right)^2',
            't^2 = \\frac{pq}{r} - r^2q',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 2: Clear the Denominator \$r\$ by Multiplying EVERY Term by \$r\$',
          description:
          '• **Watch Out!** Do NOT multiply only the fraction by \$r\$ — you must multiply **EVERY SINGLE TERM** on both sides by \$r\$:\n'
              '  1. \$r \\times t^2 = rt^2\$\n'
              '  2. \$r \\times \\frac{pq}{r} = pq\$ (\$r\$ cancels!)\n'
              '  3. \$r \\times r^2q = r^3q\$ (using the Law of Indices: \$r^1 \\times r^2 = r^{1+2} = r^3\$!).',
          mathLinesLaTeX: [
            'r(t^2) = r\\left(\\frac{pq}{r}\\right) - r(r^2q)',
            'rt^2 = pq - r^3q',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 3: Factorise \$q\$ Out on the Right-Hand Side',
          description:
          '• Both terms on the RHS (\$pq\$ and \$-r^3q\$) contain \$q\$! Pull \$q\$ outside a bracket so it appears only once.',
          mathLinesLaTeX: ['rt^2 = q(p - r^3)'],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 4: Divide Both Sides by \$(p - r^3)\$ and Write \$q\$ on the LHS',
          description:
          '• Divide **BOTH** sides by \$(p - r^3)\$ so it cancels on the RHS, then swap sides to write \$q\$ neatly on the LHS!',
          mathLinesLaTeX: [
            '\\frac{rt^2}{p - r^3} = \\frac{q(p - r^3)}{p - r^3}',
            '\\therefore \\; \\mathbf{q = \\frac{rt^2}{p - r^3}}',
          ],
        ),
      ],
    );
  }

  static Sss1ChangeOfSubjectResult _solveSqrtX2A2(String target) {
    final pipe = _buildPipelineTable([
      (op: 'Original Formula', eq: '\\sqrt{x^2 + a^2} = 3a'),
      (op: 'Square both sides (note: (3a)² = 9a²)', eq: 'x^2 + a^2 = 9a^2'),
      (op: 'Subtract a² from both sides', eq: 'x^2 = 9a^2 - a^2 = 8a^2'),
      (op: 'Divide both sides by 8', eq: 'a^2 = \\frac{x^2}{8}'),
      (
      op: 'Take square root of both sides',
      eq: '\\mathbf{a = \\pm\\sqrt{\\frac{x^2}{8}} = \\pm\\frac{x}{2\\sqrt{2}}}',
      ),
    ]);
    return _buildResult(
      mode: 2,
      origLaTeX: '\\sqrt{x^2 + a^2} = 3a',
      target: 'a',
      finalLaTeX: 'a = \\pm\\sqrt{\\frac{x^2}{8}}',
      pipeline: pipe,
      steps: const [
        Sss1ChangeOfSubjectStep(
          title: 'Step 1: Square Both Sides Carefully',
          description:
          '• To free \$a^2\$ from inside the square root, square **BOTH** sides.\n'
              '• **Watch Out (Classic WAEC Trap!):** On the RHS, you must square **BOTH** the \$3\$ AND the \$a\$: \$(3a)^2 = 3^2 \\times a^2 = 9a^2\$ (NOT \$3a^2\$!).',
          mathLinesLaTeX: [
            '\\sqrt{x^2 + a^2} = 3a',
            '\\left(\\sqrt{x^2 + a^2}\\right)^2 = (3a)^2',
            'x^2 + a^2 = 9a^2',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 2: Collect Like Terms in \$a^2\$ Together',
          description:
          '• Notice that \$a^2\$ appears on both sides! Subtract \$a^2\$ from **BOTH** sides to gather them on the RHS.\n'
              '• Think of \$9a^2 - 1a^2\$ just like "9 apples minus 1 apple = 8 apples", so \$9a^2 - a^2 = 8a^2\$.',
          mathLinesLaTeX: [
            'x^2 + a^2 - a^2 = 9a^2 - a^2',
            'x^2 = 8a^2',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 3: Divide Both Sides by \$8\$ to Isolate \$a^2\$',
          description:
          '• Divide **BOTH** sides by \$8\$ so \$8\$ cancels out on the RHS, then write \$a^2\$ on the LHS.',
          mathLinesLaTeX: [
            '\\frac{x^2}{8} = \\frac{8a^2}{8}',
            'a^2 = \\frac{x^2}{8}',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 4: Take the Square Root of Both Sides & Simplify the Surd',
          description:
          '• Take the **square root** of both sides (with **\$\\pm\$**).\n'
              '• **Bonus Simplification:** Since \$\\sqrt{x^2} = x\$ and \$\\sqrt{8} = \\sqrt{4 \\times 2} = 2\\sqrt{2}\$, you can also write the answer cleanly as \$\\pm\\frac{x}{2\\sqrt{2}}\$!',
          mathLinesLaTeX: [
            'a = \\pm\\sqrt{\\frac{x^2}{8}}',
            '\\therefore \\; \\mathbf{a = \\pm\\sqrt{\\frac{x^2}{8}} = \\pm\\frac{x}{2\\sqrt{2}}}',
          ],
        ),
      ],
    );
  }

  static Sss1ChangeOfSubjectResult _solveEnergySymbolic(String target) {
    return _solveTemplateFractionPlusTerm(
      t: target,
      l: 'E',
      top: 'mv^2',
      bot: '2',
      term: 'mgh',
      sign: '+',
    );
  }

  static Sss1ChangeOfSubjectResult _solveGeneralCustomFormula(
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
      throw const FormatException(
        'Please enter a single equation with one "=".',
      );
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

      final Match? numBin =
      RegExp(r'^([^+-]+)([+-])([^+-]+)$').firstMatch(numStr);
      final Match? denBin =
      RegExp(r'^([^+-]+)([+-])([^+-]+)$').firstMatch(denStr);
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

    // Simple addition/subtraction: t ± p2 = rhs
    final RegExp addSubReg =
    RegExp(r'^([a-zA-Z0-9]+)\s*([+-])\s*([a-zA-Z0-9]+)$');
    if (lhs.contains(t) && !rhs.contains(t)) {
      final Match? m = addSubReg.firstMatch(lhs);
      if (m != null && m.group(1) == t) {
        final String op = m.group(2)!;
        final String p2 = m.group(3)!;
        final String inv = op == '+' ? '-' : '+';
        final String opWord = op == '+' ? 'Subtract' : 'Add';
        final String ans = '$t = $rhs $inv $p2';
        return _buildResult(
          mode: mode,
          origLaTeX: '$lhs = $rhs',
          target: t,
          finalLaTeX: ans,
          pipeline: _buildPipelineTable([
            (op: 'Original Formula', eq: '$lhs = $rhs'),
            (op: '$opWord $p2 on both sides', eq: '\\mathbf{$ans}'),
          ]),
          steps: [
            Sss1ChangeOfSubjectStep(
              title: 'Step 1: Undo \$$op $p2\$ by Applying the Inverse Operation',
              description:
              '• **Balance Scale Rule:** Because \$$p2\$ is ${op == '+' ? 'added to' : 'subtracted from'} \$$t\$, **$opWord** \$$p2\$ on **BOTH** sides.\n'
                  '• On the LHS, \$$op $p2 $inv $p2 = 0\$, leaving \$$t\$ completely alone!',
              mathLinesLaTeX: [
                '$lhs = $rhs',
                '$t $op $p2 $inv $p2 = $rhs $inv $p2',
                '\\therefore \\; \\mathbf{$ans}',
              ],
            ),
          ],
        );
      }

      // Linear ax ± b = rhs
      final RegExp linReg = RegExp(
        r'^([a-zA-Z0-9]+)\*?' + RegExp.escape(t) + r'\s*([+-])\s*([a-zA-Z0-9]+)$',
      );
      final Match? lm = linReg.firstMatch(lhs);
      if (lm != null) {
        final String coeff = lm.group(1)!;
        final String op = lm.group(2)!;
        final String constant = lm.group(3)!;
        final String inv = op == '+' ? '-' : '+';
        final String opWord = op == '+' ? 'Subtract' : 'Add';
        final String ans = '$t = \\frac{$rhs $inv $constant}{$coeff}';
        return _buildResult(
          mode: mode,
          origLaTeX: '$lhs = $rhs',
          target: t,
          finalLaTeX: ans,
          pipeline: _buildPipelineTable([
            (op: 'Original Formula', eq: '$lhs = $rhs'),
            (
            op: '$opWord $constant on both sides',
            eq: '$coeff$t = $rhs $inv $constant',
            ),
            (op: 'Divide both sides by $coeff', eq: '\\mathbf{$ans}'),
          ]),
          steps: [
            Sss1ChangeOfSubjectStep(
              title: 'Step 1: Isolate \$$coeff$t\$ First (Reverse BODMAS)',
              description:
              '• Undo the ${op == '+' ? 'addition' : 'subtraction'} of \$$constant\$ before touching the multiplier \$$coeff\$.\n'
                  '• **$opWord** \$$constant\$ on **BOTH** sides so it cancels out on the LHS.',
              mathLinesLaTeX: [
                '$lhs = $rhs',
                '$coeff$t $op $constant $inv $constant = $rhs $inv $constant',
                '$coeff$t = $rhs $inv $constant',
              ],
            ),
            Sss1ChangeOfSubjectStep(
              title: 'Step 2: Divide Both Sides by \$$coeff\$ to Isolate \$$t\$',
              description:
              '• Divide **BOTH** sides by \$$coeff\$ so \$$coeff\$ cancels top and bottom on the LHS, leaving \$$t\$ alone!',
              mathLinesLaTeX: [
                '\\frac{$coeff$t}{$coeff} = \\frac{$rhs $inv $constant}{$coeff}',
                '\\therefore \\; \\mathbf{$ans}',
              ],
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
  static Sss1ChangeOfSubjectResult _solveWordProblem(
      String key,
      String target,
      String rawSubValues,
      ) {
    final Map<String, String> vals = _parseKeyValues(rawSubValues);

    // -------------------------------------------------------------------------
    // WORD PROBLEM 1: CONE VOLUME V = (1/3)πr²h
    // -------------------------------------------------------------------------
    if (key == 'wp_cone') {
      final _CosFrac vFrac = _CosFrac.parse(vals['v'] ?? '898 1/3');
      final _CosFrac hFrac = _CosFrac.parse(vals['h'] ?? '70');
      final _CosFrac piFrac = _CosFrac.parse(vals['pi'] ?? '22/7');

      final _CosFrac num3V = const _CosFrac(3, 1) * vFrac;
      final _CosFrac denPiH = piFrac * hFrac;
      final _CosFrac rSq = num3V / denPiH;
      if (rSq.num < 0) {
        throw const FormatException(
          'Volume and height must be positive so r² is positive.',
        );
      }

      final int? rn = _exactIntSqrt(rSq.num);
      final int? rd = _exactIntSqrt(rSq.den);

      String rAnsLaTeX;
      String rDecStr;
      String sqrtDetailLine;
      if (rn != null && rd != null) {
        final _CosFrac exactR = _CosFrac.from(rn, rd);
        rAnsLaTeX = exactR.isInt
            ? exactR.toLaTeX()
            : '${exactR.toLaTeX()} = ${exactR.toMixedLaTeX()}';
        rDecStr = _cleanDouble(exactR.toDouble);
        sqrtDetailLine = rSq.isInt
            ? 'r = \\sqrt{${rSq.num}} = \\mathbf{$rAnsLaTeX\\text{ cm}}'
            : 'r = \\frac{\\sqrt{${rSq.num}}}{\\sqrt{${rSq.den}}} = \\frac{$rn}{$rd}${exactR.isMixed ? ' = ${exactR.toMixedLaTeX()}' : ''} = \\mathbf{$rDecStr\\text{ cm}}';
      } else {
        rDecStr = _cleanDouble(math.sqrt(rSq.toDouble));
        rAnsLaTeX = rDecStr;
        sqrtDetailLine =
        'r = \\sqrt{${rSq.toLaTeX()}} \\approx \\mathbf{$rDecStr\\text{ cm}}';
      }

      final pipe = _buildPipelineTable([
        (op: 'Volume of Cone Formula', eq: 'V = \\frac{1}{3}\\pi r^2 h'),
        (op: 'Multiply both sides by 3', eq: '3V = \\pi r^2 h'),
        (op: 'Divide both sides by πh', eq: 'r^2 = \\frac{3V}{\\pi h}'),
        (
        op: 'Take positive square root (r > 0)',
        eq: '\\mathbf{r = \\sqrt{\\frac{3V}{\\pi h}}}',
        ),
        (
        op: 'Substitute exact fractions',
        eq: 'r = \\sqrt{${rSq.toLaTeX()}} = \\mathbf{$rAnsLaTeX\\text{ cm}}',
        ),
      ]);

      return Sss1ChangeOfSubjectResult(
        mode: 3,
        finalAnswersLaTeX: {
          'Rearranged Formula': '\\mathbf{r = \\sqrt{\\frac{3V}{\\pi h}}}',
          'Value of r²': rSq.toLaTeX(),
          'Radius (r)':
          '\\mathbf{$rAnsLaTeX\\text{ cm}} \\; ($rDecStr\\text{ cm})',
        },
        workingsLaTeX: [
          '\\textbf{Part A: Make } r \\textbf{ the Subject of } V = \\frac{1}{3}\\pi r^2 h',
          '3 \\times V = 3 \\times \\frac{1}{3}\\pi r^2 h \\implies 3V = \\pi r^2 h',
          '\\frac{3V}{\\pi h} = \\frac{\\pi r^2 h}{\\pi h} \\implies r^2 = \\frac{3V}{\\pi h}',
          '\\mathbf{r = \\sqrt{\\frac{3V}{\\pi h}}} \\quad (\\text{taking } r > 0)',
          '',
          '\\textbf{Part B: Convert Mixed Fractions \\& Substitute Values}',
          if (vFrac.isMixed) 'V = ${vFrac.mixedToImproperStepsLaTeX()}',
          '3V = 3 \\times ${vFrac.toLaTeX()} = ${num3V.toLaTeX()}',
          '\\pi h = ${piFrac.toLaTeX()} \\times ${hFrac.toLaTeX()} = ${denPiH.toLaTeX()}',
          'r^2 = \\frac{${num3V.toLaTeX()}}{${denPiH.toLaTeX()}} = \\mathbf{${rSq.toLaTeX()}}',
          sqrtDetailLine,
        ],
        steps: [
          const Sss1ChangeOfSubjectStep(
            title: 'Step 1 (Part A): Clear the Fraction \$\\frac{1}{3}\$ — Multiply Both Sides by \$3\$',
            description:
            '• **Goal:** First make the radius \$r\$ the subject of \$V = \\frac{1}{3}\\pi r^2 h\$ before plugging in any numbers!\n'
                '• Multiply **BOTH** sides by \$3\$ so \$3 \\times \\frac{1}{3} = 1\$ on the RHS.',
            mathLinesLaTeX: [
              'V = \\frac{1}{3}\\pi r^2 h',
              '3 \\times V = 3 \\times \\frac{1}{3}\\pi r^2 h',
              '3V = \\pi r^2 h',
            ],
          ),
          const Sss1ChangeOfSubjectStep(
            title: 'Step 2 (Part A): Divide Both Sides by \$\\pi h\$ to Isolate \$r^2\$',
            description:
            '• On the RHS, \$r^2\$ is multiplied by BOTH \$\\pi\$ and \$h\$.\n'
                '• Divide **BOTH** sides by \$\\pi h\$ so \$\\pi\$ and \$h\$ cancel out on the RHS, leaving \$r^2\$ alone.',
            mathLinesLaTeX: [
              '\\frac{3V}{\\pi h} = \\frac{\\pi r^2 h}{\\pi h}',
              'r^2 = \\frac{3V}{\\pi h}',
            ],
          ),
          const Sss1ChangeOfSubjectStep(
            title: 'Step 3 (Part A): Take the Positive Square Root to Find \$r\$',
            description:
            '• Take the square root of **BOTH** sides to turn \$r^2\$ into \$r\$.\n'
                '• **Why no minus sign here?** Because \$r\$ is the **radius of a cone** (a real physical length), it can only be **positive** (\$r > 0\$).',
            mathLinesLaTeX: ['\\mathbf{r = \\sqrt{\\frac{3V}{\\pi h}}}'],
          ),
          Sss1ChangeOfSubjectStep(
            title: 'Step 4 (Part B): Convert Mixed Numbers & Compute Numerator and Denominator',
            description:
            '• ${vFrac.isMixed ? 'First convert the mixed number \$V = ${vFrac.toMixedLaTeX()}\$ into an improper fraction (multiply the whole number by the denominator, then add the numerator).\n• ' : ''}Next, calculate the **top** (\$3V\$) and the **bottom** (\$\\pi h\$) separately so the fractions cancel cleanly!',
            mathLinesLaTeX: [
              if (vFrac.isMixed) 'V = ${vFrac.mixedToImproperStepsLaTeX()}',
              '\\text{Top: } 3V = 3 \\times ${vFrac.toLaTeX()} = ${num3V.toLaTeX()}',
              '\\text{Bottom: } \\pi h = ${piFrac.toLaTeX()} \\times ${hFrac.toLaTeX()} = ${denPiH.toLaTeX()}',
            ],
          ),
          Sss1ChangeOfSubjectStep(
            title: 'Step 5 (Part B): Divide to Get \$r^2\$, Then Take the Square Root',
            description:
            '• Divide the top by the bottom and reduce the fraction to its lowest terms to find \$r^2 = ${rSq.toLaTeX()}\$.\n'
                '• Finally, take the square root${rn != null && rd != null && !rSq.isInt ? ' of the numerator and denominator separately (\$\\sqrt{${rSq.num}} = $rn\$ and \$\\sqrt{${rSq.den}} = $rd\$)' : ''} to get the final radius!',
            mathLinesLaTeX: [
              'r^2 = \\frac{${num3V.toLaTeX()}}{${denPiH.toLaTeX()}} = ${rSq.toLaTeX()}',
              sqrtDetailLine,
            ],
          ),
        ],
        canvasData: Sss1ChangeOfSubjectCanvasData(
          headerLaTeX: '\\text{Cone Volume Word Problem: } V = \\frac{1}{3}\\pi r^2 h',
          subHeaderLaTeX:
          'r = \\sqrt{\\frac{3V}{\\pi h}} = \\mathbf{$rAnsLaTeX\\text{ cm}}',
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

    // -------------------------------------------------------------------------
    // WORD PROBLEM 2: ELECTRICITY BILL b = 40 + 2W/3
    // -------------------------------------------------------------------------
    if (key == 'wp_bill') {
      final _CosFrac bFrac = _CosFrac.parse(vals['b'] ?? '2456');
      final _CosFrac diff = bFrac - const _CosFrac(40, 1);
      final _CosFrac times3 = const _CosFrac(3, 1) * diff;
      final _CosFrac wFrac = times3 / const _CosFrac(2, 1);
      final String wStr = _cleanDouble(wFrac.toDouble);

      final pipe = _buildPipelineTable([
        (op: 'Electricity Bill Formula', eq: 'b = 40 + \\frac{2W}{3}'),
        (op: 'Subtract 40 from both sides', eq: 'b - 40 = \\frac{2W}{3}'),
        (op: 'Multiply both sides by 3', eq: '3(b - 40) = 2W'),
        (op: 'Divide both sides by 2', eq: '\\mathbf{W = \\frac{3(b - 40)}{2}}'),
        (
        op: 'Substitute b = ${bFrac.toLaTeX()}',
        eq: 'W = \\frac{3(${diff.toLaTeX()})}{2} = \\mathbf{$wStr\\text{ kWh}}',
        ),
      ]);

      return Sss1ChangeOfSubjectResult(
        mode: 3,
        finalAnswersLaTeX: {
          'Formula for W': '\\mathbf{W = \\frac{3(b - 40)}{2}}',
          'Kilowatt-Hours (W)': '\\mathbf{$wStr\\text{ kWh}}',
        },
        workingsLaTeX: [
          '\\textbf{Part A: Make } W \\textbf{ the Subject of } b = 40 + \\frac{2W}{3}',
          'b - 40 = 40 - 40 + \\frac{2W}{3} \\implies b - 40 = \\frac{2W}{3}',
          '3(b - 40) = 3 \\times \\frac{2W}{3} \\implies 3(b - 40) = 2W',
          '\\frac{3(b - 40)}{2} = \\frac{2W}{2} \\implies \\mathbf{W = \\frac{3(b - 40)}{2}}',
          '',
          '\\textbf{Part B: Substitute } b = ${bFrac.toLaTeX()}',
          'W = \\frac{3(${bFrac.toLaTeX()} - 40)}{2} = \\frac{3 \\times ${diff.toLaTeX()}}{2} = \\frac{${times3.toLaTeX()}}{2} = \\mathbf{$wStr\\text{ kWh}}',
        ],
        steps: [
          const Sss1ChangeOfSubjectStep(
            title: 'Step 1 (Part A): Subtract the Fixed Charge (\$40\$) from Both Sides',
            description:
            '• **Reverse BODMAS:** Remove the loose \$40\$ that is added outside the fraction first.\n'
                '• Subtract \$40\$ from **BOTH** sides so \$40 - 40 = 0\$ on the RHS, leaving the fraction \$\\frac{2W}{3}\$ alone.',
            mathLinesLaTeX: [
              'b = 40 + \\frac{2W}{3}',
              'b - 40 = \\frac{2W}{3}',
            ],
          ),
          const Sss1ChangeOfSubjectStep(
            title: 'Step 2 (Part A): Clear the Denominator — Multiply Both Sides by \$3\$',
            description:
            '• Multiply **BOTH** sides by \$3\$ to cancel the denominator \$3\$ on the RHS.\n'
                '• **Watch Out!** Put brackets around \$(b - 40)\$ so \$3\$ multiplies BOTH \$b\$ and \$-40\$!',
            mathLinesLaTeX: [
              '3(b - 40) = 3 \\times \\frac{2W}{3}',
              '3(b - 40) = 2W',
            ],
          ),
          const Sss1ChangeOfSubjectStep(
            title: 'Step 3 (Part A): Divide Both Sides by \$2\$ to Isolate \$W\$',
            description:
            '• Divide **BOTH** sides by \$2\$ so \$2\$ cancels on the RHS, then write \$W\$ neatly on the LHS.',
            mathLinesLaTeX: [
              '\\frac{3(b - 40)}{2} = \\frac{2W}{2}',
              '\\mathbf{W = \\frac{3(b - 40)}{2}}',
            ],
          ),
          Sss1ChangeOfSubjectStep(
            title: 'Step 4 (Part B): Substitute \$b = ${bFrac.toLaTeX()}\$ & Evaluate Using BODMAS',
            description:
            '• Replace \$b\$ with \$${bFrac.toLaTeX()}\$ and follow **BODMAS** step by step:\n'
                '  1. **Bracket first:** \$${bFrac.toLaTeX()} - 40 = ${diff.toLaTeX()}\$.\n'
                '  2. **Multiply by 3:** \$3 \\times ${diff.toLaTeX()} = ${times3.toLaTeX()}\$.\n'
                '  3. **Divide by 2:** \$${times3.toLaTeX()} \\div 2 = $wStr\$ kilowatt-hours!',
            mathLinesLaTeX: [
              'W = \\frac{3(${bFrac.toLaTeX()} - 40)}{2}',
              'W = \\frac{3 \\times ${diff.toLaTeX()}}{2} = \\frac{${times3.toLaTeX()}}{2}',
              '\\therefore \\; W = \\mathbf{$wStr\\text{ kWh}}',
            ],
          ),
        ],
        canvasData: Sss1ChangeOfSubjectCanvasData(
          headerLaTeX: '\\text{Electricity Bill Word Problem: } b = 40 + \\frac{2W}{3}',
          subHeaderLaTeX: 'W = \\frac{3(b - 40)}{2} = \\mathbf{$wStr\\text{ kWh}}',
          card1Title: 'Bill (b)',
          card1LaTeX: bFrac.toLaTeX(),
          card2Title: 'Formula',
          card2LaTeX: 'W = \\frac{3(b - 40)}{2}',
          card3Title: 'Usage (W)',
          card3LaTeX: '\\mathbf{$wStr\\text{ kWh}}',
          mainBoxLaTeX: pipe,
          bottomSummaryLaTeX:
          '\\therefore \\; W = \\mathbf{$wStr\\text{ kilowatt-hours}}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // WORD PROBLEM 3: SIMPLE INTEREST I = PRT/100
    // -------------------------------------------------------------------------
    if (key == 'wp_interest') {
      final _CosFrac p = _CosFrac.parse(vals['p'] ?? '3800');
      final _CosFrac r = _CosFrac.parse(vals['r'] ?? '4 1/2');
      final _CosFrac iVal = _CosFrac.parse(vals['i'] ?? '342');
      final _CosFrac num100I = const _CosFrac(100, 1) * iVal;
      final _CosFrac denPR = p * r;
      final _CosFrac tAns = num100I / denPR;

      final pipe = _buildPipelineTable([
        (op: 'Simple Interest Formula', eq: 'I = \\frac{PRT}{100}'),
        (op: 'Multiply both sides by 100', eq: '100I = PRT'),
        (op: 'Divide both sides by PR', eq: '\\mathbf{T = \\frac{100I}{PR}}'),
        (
        op: 'Substitute values & simplify',
        eq: 'T = \\frac{${num100I.toLaTeX()}}{${denPR.toLaTeX()}} = \\mathbf{${tAns.toMixedLaTeX()}\\text{ years}}',
        ),
      ]);

      return Sss1ChangeOfSubjectResult(
        mode: 3,
        finalAnswersLaTeX: {
          'Formula for T': '\\mathbf{T = \\frac{100I}{PR}}',
          'Time (T)': '\\mathbf{${tAns.toMixedLaTeX()}\\text{ years}}',
        },
        workingsLaTeX: [
          '\\textbf{Part A: Make } T \\textbf{ the Subject of } I = \\frac{PRT}{100}',
          '100 \\times I = 100 \\times \\frac{PRT}{100} \\implies 100I = PRT',
          '\\frac{100I}{PR} = \\frac{PRT}{PR} \\implies \\mathbf{T = \\frac{100I}{PR}}',
          '',
          '\\textbf{Part B: Substitute } P = ${p.toLaTeX()}, \\; R = ${r.toMixedLaTeX()}, \\; I = ${iVal.toLaTeX()}',
          if (r.isMixed) 'R = ${r.mixedToImproperStepsLaTeX()}',
          '\\text{Top: } 100I = 100 \\times ${iVal.toLaTeX()} = ${num100I.toLaTeX()}',
          '\\text{Bottom: } PR = ${p.toLaTeX()} \\times ${r.toLaTeX()} = ${denPR.toLaTeX()}',
          'T = \\frac{${num100I.toLaTeX()}}{${denPR.toLaTeX()}} = \\mathbf{${tAns.toMixedLaTeX()}\\text{ years}}',
        ],
        steps: [
          const Sss1ChangeOfSubjectStep(
            title: 'Step 1 (Part A): Clear the Denominator — Multiply Both Sides by \$100\$',
            description:
            '• First clear the fraction by multiplying **BOTH** sides by \$100\$.\n'
                '• On the RHS, the \$100\$ on top cancels the \$100\$ at the bottom, leaving \$PRT\$.',
            mathLinesLaTeX: [
              'I = \\frac{PRT}{100}',
              '100 \\times I = 100 \\times \\frac{PRT}{100}',
              '100I = PRT',
            ],
          ),
          const Sss1ChangeOfSubjectStep(
            title: 'Step 2 (Part A): Divide Both Sides by \$PR\$ to Isolate \$T\$',
            description:
            '• Since \$T\$ is being multiplied by \$P\$ and \$R\$, divide **BOTH** sides by \$PR\$.\n'
                '• On the RHS, \$PR\$ cancels top and bottom, leaving \$T\$ alone!',
            mathLinesLaTeX: [
              '\\frac{100I}{PR} = \\frac{PRT}{PR}',
              '\\mathbf{T = \\frac{100I}{PR}}',
            ],
          ),
          Sss1ChangeOfSubjectStep(
            title: 'Step 3 (Part B): Convert Mixed Fraction Rate & Compute Top and Bottom',
            description:
            '• ${r.isMixed ? 'Convert the mixed fraction rate \$R = ${r.toMixedLaTeX()}\$ into an improper fraction first.\n• ' : ''}Compute the numerator (\$100 \\times I\$) and the denominator (\$P \\times R\$) separately so nothing gets messy!',
            mathLinesLaTeX: [
              if (r.isMixed) 'R = ${r.mixedToImproperStepsLaTeX()}',
              '\\text{Top: } 100 \\times ${iVal.toLaTeX()} = ${num100I.toLaTeX()}',
              '\\text{Bottom: } ${p.toLaTeX()} \\times ${r.toLaTeX()} = ${denPR.toLaTeX()}',
            ],
          ),
          Sss1ChangeOfSubjectStep(
            title: 'Step 4 (Part B): Divide to Find the Exact Time \$T\$',
            description:
            '• Divide the top (\$${num100I.toLaTeX()}\$) by the bottom (\$${denPR.toLaTeX()}\$) to find the time in years.',
            mathLinesLaTeX: [
              'T = \\frac{${num100I.toLaTeX()}}{${denPR.toLaTeX()}}',
              '\\therefore \\; T = \\mathbf{${tAns.toMixedLaTeX()}\\text{ years}}',
            ],
          ),
        ],
        canvasData: Sss1ChangeOfSubjectCanvasData(
          headerLaTeX: '\\text{Simple Interest Substitution: } T = \\frac{100I}{PR}',
          subHeaderLaTeX: 'T = \\mathbf{${tAns.toMixedLaTeX()}\\text{ years}}',
          card1Title: 'Subject',
          card1LaTeX: 'T = \\frac{100I}{PR}',
          card2Title: 'Rate (R)',
          card2LaTeX: '${r.toLaTeX()}\\%',
          card3Title: 'Time (T)',
          card3LaTeX: '\\mathbf{${tAns.toMixedLaTeX()}\\text{ yrs}}',
          mainBoxLaTeX: pipe,
          bottomSummaryLaTeX:
          '\\therefore \\; T = \\mathbf{${tAns.toMixedLaTeX()}\\text{ years}}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // WORD PROBLEM 4: INTERCEPTS x/a + y/b = 1
    // -------------------------------------------------------------------------
    if (key == 'wp_intercepts') {
      final _CosFrac a = _CosFrac.parse(vals['a'] ?? '4');
      final _CosFrac b = _CosFrac.parse(vals['b'] ?? '1');
      final _CosFrac y = _CosFrac.parse(vals['y'] ?? '-2');
      final _CosFrac bMinusY = b - y;
      final _CosFrac numVal = a * bMinusY;
      final _CosFrac xAns = numVal / b;

      final pipe = _buildPipelineTable([
        (op: 'Original WAEC Formula', eq: '\\frac{x}{a} + \\frac{y}{b} = 1'),
        (
        op: 'Subtract y/b from both sides',
        eq: '\\frac{x}{a} = 1 - \\frac{y}{b} = \\frac{b - y}{b}',
        ),
        (
        op: 'Multiply both sides by a',
        eq: '\\mathbf{x = \\frac{a(b - y)}{b}}',
        ),
        (
        op: 'Substitute a, b, y',
        eq: 'x = \\frac{${a.toLaTeX()}(${b.toLaTeX()} - (${y.toLaTeX()}))}{${b.toLaTeX()}} = \\mathbf{${xAns.toMixedLaTeX()}}',
        ),
      ]);

      return Sss1ChangeOfSubjectResult(
        mode: 3,
        finalAnswersLaTeX: {
          'Formula for x': '\\mathbf{x = \\frac{a(b - y)}{b}}',
          'Evaluated Value': '\\mathbf{x = ${xAns.toMixedLaTeX()}}',
        },
        workingsLaTeX: [
          '\\textbf{Part A: Make } x \\textbf{ the Subject of } \\frac{x}{a} + \\frac{y}{b} = 1',
          '\\frac{x}{a} = 1 - \\frac{y}{b} = \\frac{b}{b} - \\frac{y}{b} = \\frac{b - y}{b}',
          'a \\times \\frac{x}{a} = a \\times \\frac{b - y}{b} \\implies \\mathbf{x = \\frac{a(b - y)}{b}}',
          '',
          '\\textbf{Part B: Substitute } a = ${a.toLaTeX()}, \\; b = ${b.toLaTeX()}, \\; y = ${y.toLaTeX()}',
          'b - y = ${b.toLaTeX()} - (${y.toLaTeX()}) = ${bMinusY.toLaTeX()}',
          'x = \\frac{${a.toLaTeX()} \\times ${bMinusY.toLaTeX()}}{${b.toLaTeX()}} = \\frac{${numVal.toLaTeX()}}{${b.toLaTeX()}} = \\mathbf{${xAns.toMixedLaTeX()}}',
        ],
        steps: [
          const Sss1ChangeOfSubjectStep(
            title: 'Step 1 (Part A): Isolate \$\\frac{x}{a}\$ by Subtracting \$\\frac{y}{b}\$',
            description:
            '• Because \$\\frac{y}{b}\$ is added to \$\\frac{x}{a}\$, subtract \$\\frac{y}{b}\$ from **BOTH** sides so \$\\frac{x}{a}\$ stands alone on the LHS.',
            mathLinesLaTeX: [
              '\\frac{x}{a} + \\frac{y}{b} = 1',
              '\\frac{x}{a} = 1 - \\frac{y}{b}',
            ],
          ),
          const Sss1ChangeOfSubjectStep(
            title: 'Step 2 (Part A): Combine the RHS Over Common Denominator \$b\$',
            description:
            '• Rewrite \$1\$ as \$\\frac{b}{b}\$ so both terms on the RHS share the same denominator \$b\$, then subtract their numerators.',
            mathLinesLaTeX: [
              '\\frac{x}{a} = \\frac{b}{b} - \\frac{y}{b}',
              '\\frac{x}{a} = \\frac{b - y}{b}',
            ],
          ),
          const Sss1ChangeOfSubjectStep(
            title: 'Step 3 (Part A): Multiply Both Sides by \$a\$ to Isolate \$x\$',
            description:
            '• Since \$x\$ is divided by \$a\$, multiply **BOTH** sides by \$a\$. On the LHS, \$a\$ cancels top and bottom, leaving \$x\$ completely alone!',
            mathLinesLaTeX: [
              'a \\times \\frac{x}{a} = a \\times \\frac{b - y}{b}',
              '\\mathbf{x = \\frac{a(b - y)}{b}}',
            ],
          ),
          Sss1ChangeOfSubjectStep(
            title: 'Step 4 (Part B): Substitute \$a = ${a.toLaTeX()}\$, \$b = ${b.toLaTeX()}\$, \$y = ${y.toLaTeX()}\$',
            description:
            '• ${y.num < 0 ? '**Watch Out for Double Negatives!** Subtracting a negative number turns into **addition**: \$${b.toLaTeX()} - (${y.toLaTeX()}) = ${bMinusY.toLaTeX()}\$!\n• ' : 'Evaluate inside the bracket first: \$b - y = ${b.toLaTeX()} - ${y.toLaTeX()} = ${bMinusY.toLaTeX()}\$.\n• '}Next multiply by \$a = ${a.toLaTeX()}\$ to get \$${numVal.toLaTeX()}\$, and finally divide by \$b = ${b.toLaTeX()}\$.',
            mathLinesLaTeX: [
              'x = \\frac{${a.toLaTeX()}(${b.toLaTeX()} - (${y.toLaTeX()}))}{${b.toLaTeX()}}',
              'x = \\frac{${a.toLaTeX()} \\times ${bMinusY.toLaTeX()}}{${b.toLaTeX()}} = \\frac{${numVal.toLaTeX()}}{${b.toLaTeX()}}',
              '\\therefore \\; x = \\mathbf{${xAns.toMixedLaTeX()}}',
            ],
          ),
        ],
        canvasData: Sss1ChangeOfSubjectCanvasData(
          headerLaTeX: '\\text{Intercept Formula: } \\frac{x}{a} + \\frac{y}{b} = 1',
          subHeaderLaTeX:
          'x = \\frac{a(b - y)}{b} = \\mathbf{${xAns.toMixedLaTeX()}}',
          card1Title: 'Subject',
          card1LaTeX: 'x = \\frac{a(b - y)}{b}',
          card2Title: 'b − y',
          card2LaTeX: bMinusY.toLaTeX(),
          card3Title: 'Value of x',
          card3LaTeX: '\\mathbf{${xAns.toMixedLaTeX()}}',
          mainBoxLaTeX: pipe,
          bottomSummaryLaTeX: '\\therefore \\; x = \\mathbf{${xAns.toMixedLaTeX()}}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // WORD PROBLEM 5: MECHANICAL ENERGY E = mv²/2 + mgh
    // -------------------------------------------------------------------------
    if (key == 'wp_energy') {
      final double m = _CosFrac.parse(vals['m'] ?? '35').toDouble;
      final double h = _CosFrac.parse(vals['h'] ?? '15').toDouble;
      final double g = _CosFrac.parse(vals['g'] ?? '9.8').toDouble;
      final double eVal = _CosFrac.parse(vals['e'] ?? '7600').toDouble;

      final double mgh = m * g * h;
      final double eDiff = eVal - mgh;
      final double twoDiff = 2.0 * eDiff;
      final double vSq = twoDiff / m;
      if (vSq < 0) {
        throw const FormatException(
          'Total energy E must be ≥ mgh so v² is non-negative.',
        );
      }
      final double vVal = math.sqrt(vSq);
      final String vStr = _cleanDouble(vVal, maxDec: 2);

      final pipe = _buildPipelineTable([
        (op: 'Energy Formula', eq: 'E = \\frac{mv^2}{2} + mgh'),
        (op: 'Subtract mgh from both sides', eq: 'E - mgh = \\frac{mv^2}{2}'),
        (op: 'Multiply by 2 & divide by m', eq: 'v^2 = \\frac{2(E - mgh)}{m}'),
        (
        op: 'Take positive square root',
        eq: '\\mathbf{v = \\sqrt{\\frac{2(E - mgh)}{m}}}',
        ),
        (
        op: 'Compute mgh & v²',
        eq: 'v^2 = \\frac{${_cleanDouble(twoDiff)}}{${_cleanDouble(m)}} = ${_cleanDouble(vSq, maxDec: 2)}',
        ),
        (op: 'Take square root', eq: '\\mathbf{v \\approx $vStr\\text{ m/s}}'),
      ]);

      return Sss1ChangeOfSubjectResult(
        mode: 3,
        finalAnswersLaTeX: {
          'Formula for v': '\\mathbf{v = \\sqrt{\\frac{2(E - mgh)}{m}}}',
          'Velocity (v)': '\\mathbf{$vStr\\text{ m/s}}',
        },
        workingsLaTeX: [
          '\\textbf{Part A: Make } v \\textbf{ the Subject of } E = \\frac{mv^2}{2} + mgh',
          'E - mgh = \\frac{mv^2}{2}',
          '2(E - mgh) = mv^2 \\implies v^2 = \\frac{2(E - mgh)}{m}',
          '\\mathbf{v = \\sqrt{\\frac{2(E - mgh)}{m}}}',
          '',
          '\\textbf{Part B: Substitute } m = ${_cleanDouble(m)}, \\; h = ${_cleanDouble(h)}, \\; g = ${_cleanDouble(g)}, \\; E = ${_cleanDouble(eVal)}',
          'mgh = ${_cleanDouble(m)} \\times ${_cleanDouble(g)} \\times ${_cleanDouble(h)} = ${_cleanDouble(mgh)}',
          'E - mgh = ${_cleanDouble(eVal)} - ${_cleanDouble(mgh)} = ${_cleanDouble(eDiff)}',
          'v^2 = \\frac{2 \\times ${_cleanDouble(eDiff)}}{${_cleanDouble(m)}} = \\frac{${_cleanDouble(twoDiff)}}{${_cleanDouble(m)}} \\approx ${_cleanDouble(vSq, maxDec: 2)}',
          'v = \\sqrt{${_cleanDouble(vSq, maxDec: 2)}} \\approx \\mathbf{$vStr\\text{ m/s}}',
        ],
        steps: [
          const Sss1ChangeOfSubjectStep(
            title: 'Step 1 (Part A): Subtract \$mgh\$ from Both Sides',
            description:
            '• **Reverse BODMAS:** Always remove the added term \$+mgh\$ outside the fraction first.\n'
                '• Subtract \$mgh\$ from **BOTH** sides so \$\\frac{mv^2}{2}\$ stands alone on the RHS.',
            mathLinesLaTeX: [
              'E = \\frac{mv^2}{2} + mgh',
              'E - mgh = \\frac{mv^2}{2}',
            ],
          ),
          const Sss1ChangeOfSubjectStep(
            title: 'Step 2 (Part A): Multiply by \$2\$ and Divide by \$m\$ to Isolate \$v^2\$',
            description:
            '• First multiply **BOTH** sides by \$2\$ (wrapping \$(E - mgh)\$ in brackets) to clear the denominator \$2\$.\n'
                '• Next divide **BOTH** sides by \$m\$ so \$m\$ cancels on the RHS, leaving \$v^2\$ alone.',
            mathLinesLaTeX: [
              '2(E - mgh) = mv^2',
              'v^2 = \\frac{2(E - mgh)}{m}',
            ],
          ),
          const Sss1ChangeOfSubjectStep(
            title: 'Step 3 (Part A): Take the Square Root of Both Sides',
            description:
            '• Take the positive square root of both sides to get the speed \$v\$ on its own.',
            mathLinesLaTeX: ['\\mathbf{v = \\sqrt{\\frac{2(E - mgh)}{m}}}'],
          ),
          Sss1ChangeOfSubjectStep(
            title: 'Step 4 (Part B): Calculate Potential Energy (\$mgh\$) and \$E - mgh\$',
            description:
            '• Work from the inside out so the arithmetic stays easy:\n'
                '  1. Multiply \$m \\times g \\times h = ${_cleanDouble(m)} \\times ${_cleanDouble(g)} \\times ${_cleanDouble(h)} = ${_cleanDouble(mgh)}\$.\n'
                '  2. Subtract from \$E\$: \$${_cleanDouble(eVal)} - ${_cleanDouble(mgh)} = ${_cleanDouble(eDiff)}\$.',
            mathLinesLaTeX: [
              'mgh = ${_cleanDouble(m)} \\times ${_cleanDouble(g)} \\times ${_cleanDouble(h)} = ${_cleanDouble(mgh)}',
              'E - mgh = ${_cleanDouble(eVal)} - ${_cleanDouble(mgh)} = ${_cleanDouble(eDiff)}',
            ],
          ),
          Sss1ChangeOfSubjectStep(
            title: 'Step 5 (Part B): Find \$v^2\$ and Take the Square Root for Final Velocity',
            description:
            '• Multiply \$${_cleanDouble(eDiff)}\$ by \$2\$ to get \$${_cleanDouble(twoDiff)}\$, then divide by \$m = ${_cleanDouble(m)}\$ to obtain \$v^2 \\approx ${_cleanDouble(vSq, maxDec: 2)}\$.\n'
                '• Finally, take the square root to get **$vStr m/s**!',
            mathLinesLaTeX: [
              'v^2 = \\frac{2 \\times ${_cleanDouble(eDiff)}}{${_cleanDouble(m)}} = \\frac{${_cleanDouble(twoDiff)}}{${_cleanDouble(m)}} \\approx ${_cleanDouble(vSq, maxDec: 2)}',
              'v = \\sqrt{${_cleanDouble(vSq, maxDec: 2)}} \\approx \\mathbf{$vStr\\text{ m/s}}',
            ],
          ),
        ],
        canvasData: Sss1ChangeOfSubjectCanvasData(
          headerLaTeX:
          '\\text{Mechanical Energy Substitution: } v = \\sqrt{\\frac{2(E - mgh)}{m}}',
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

    // -------------------------------------------------------------------------
    // WORD PROBLEM 6: LENS FORMULA 1/f = 1/u + 1/v
    // -------------------------------------------------------------------------
    if (key == 'wp_lens_eval') {
      final _CosFrac f = _CosFrac.parse(vals['f'] ?? '6');
      final _CosFrac u = _CosFrac.parse(vals['u'] ?? '10');
      final _CosFrac uMinusF = u - f;
      if (uMinusF.num == 0) {
        throw const FormatException(
          'u and f cannot be equal (division by zero in u − f).',
        );
      }
      final _CosFrac uf = u * f;
      final _CosFrac vAns = uf / uMinusF;

      final pipe = _buildPipelineTable([
        (op: 'Lens Formula', eq: '\\frac{1}{f} = \\frac{1}{u} + \\frac{1}{v}'),
        (
        op: 'Subtract 1/u & combine LCD',
        eq: '\\frac{1}{v} = \\frac{u - f}{uf}',
        ),
        (op: 'Invert both sides', eq: '\\mathbf{v = \\frac{uf}{u - f}}'),
        (
        op: 'Substitute f, u',
        eq: 'v = \\frac{${uf.toLaTeX()}}{${uMinusF.toLaTeX()}} = \\mathbf{${vAns.toMixedLaTeX()}}',
        ),
      ]);

      return Sss1ChangeOfSubjectResult(
        mode: 3,
        finalAnswersLaTeX: {
          'Formula for v': '\\mathbf{v = \\frac{uf}{u - f}}',
          'Value of v': '\\mathbf{v = ${vAns.toMixedLaTeX()}}',
        },
        workingsLaTeX: [
          '\\textbf{Part A: Make } v \\textbf{ the Subject of } \\frac{1}{f} = \\frac{1}{u} + \\frac{1}{v}',
          '\\frac{1}{v} = \\frac{1}{f} - \\frac{1}{u} = \\frac{u}{uf} - \\frac{f}{uf} = \\frac{u - f}{uf}',
          '\\text{Invert both sides: } \\mathbf{v = \\frac{uf}{u - f}}',
          '',
          '\\textbf{Part B: Substitute } f = ${f.toLaTeX()}, \\; u = ${u.toLaTeX()}',
          'v = \\frac{${u.toLaTeX()} \\times ${f.toLaTeX()}}{${u.toLaTeX()} - ${f.toLaTeX()}} = \\frac{${uf.toLaTeX()}}{${uMinusF.toLaTeX()}} = \\mathbf{${vAns.toMixedLaTeX()}}',
        ],
        steps: [
          const Sss1ChangeOfSubjectStep(
            title: 'Step 1 (Part A): Isolate \$\\frac{1}{v}\$ by Subtracting \$\\frac{1}{u}\$',
            description:
            '• Subtract \$\\frac{1}{u}\$ from **BOTH** sides so \$\\frac{1}{v}\$ stands alone on one side.',
            mathLinesLaTeX: [
              '\\frac{1}{f} = \\frac{1}{u} + \\frac{1}{v}',
              '\\frac{1}{v} = \\frac{1}{f} - \\frac{1}{u}',
            ],
          ),
          const Sss1ChangeOfSubjectStep(
            title: 'Step 2 (Part A): Combine Over LCD \$uf\$ Before Flipping',
            description:
            '• **Watch Out!** Never flip individual terms separately! Combine \$\\frac{1}{f} - \\frac{1}{u}\$ into one single fraction over LCD \$uf\$:\n'
                '  1. \$\\frac{1}{f} = \\frac{u}{uf}\$\n'
                '  2. \$\\frac{1}{u} = \\frac{f}{uf}\$',
            mathLinesLaTeX: [
              '\\frac{1}{v} = \\frac{u}{uf} - \\frac{f}{uf}',
              '\\frac{1}{v} = \\frac{u - f}{uf}',
            ],
          ),
          const Sss1ChangeOfSubjectStep(
            title: 'Step 3 (Part A): Take the Reciprocal (Flip Both Fractions)',
            description:
            '• Now flip both sides upside down to make \$v\$ the subject!',
            mathLinesLaTeX: ['\\mathbf{v = \\frac{uf}{u - f}}'],
          ),
          Sss1ChangeOfSubjectStep(
            title: 'Step 4 (Part B): Substitute \$f = ${f.toLaTeX()}\$ & \$u = ${u.toLaTeX()}\$',
            description:
            '• Calculate the top (\$u \\times f = ${u.toLaTeX()} \\times ${f.toLaTeX()} = ${uf.toLaTeX()}\$) and the bottom (\$u - f = ${u.toLaTeX()} - ${f.toLaTeX()} = ${uMinusF.toLaTeX()}\$), then divide!',
            mathLinesLaTeX: [
              'v = \\frac{${u.toLaTeX()} \\times ${f.toLaTeX()}}{${u.toLaTeX()} - ${f.toLaTeX()}}',
              'v = \\frac{${uf.toLaTeX()}}{${uMinusF.toLaTeX()}}',
              '\\therefore \\; v = \\mathbf{${vAns.toMixedLaTeX()}}',
            ],
          ),
        ],
        canvasData: Sss1ChangeOfSubjectCanvasData(
          headerLaTeX: '\\text{Lens Formula Substitution: } v = \\frac{uf}{u - f}',
          subHeaderLaTeX: 'v = \\mathbf{${vAns.toMixedLaTeX()}}',
          card1Title: 'Subject',
          card1LaTeX: 'v = \\frac{uf}{u - f}',
          card2Title: 'u − f',
          card2LaTeX: uMinusF.toLaTeX(),
          card3Title: 'Value of v',
          card3LaTeX: '\\mathbf{${vAns.toMixedLaTeX()}}',
          mainBoxLaTeX: pipe,
          bottomSummaryLaTeX: '\\therefore \\; v = \\mathbf{${vAns.toMixedLaTeX()}}',
        ),
      );
    }

    // -------------------------------------------------------------------------
    // WORD PROBLEM 7: SQUARE FACTOR x² = a² − a²w²
    // -------------------------------------------------------------------------
    final _CosFrac x = _CosFrac.parse(vals['x'] ?? '10');
    final _CosFrac w = _CosFrac.parse(vals['w'] ?? '1/2');
    final _CosFrac xSq = x * x;
    final _CosFrac wSq = w * w;
    final _CosFrac oneMinusW2 = const _CosFrac(1, 1) - wSq;
    if (oneMinusW2.num <= 0) {
      throw const FormatException(
        'Value of w must satisfy w² < 1 so (1 − w²) is positive.',
      );
    }
    final _CosFrac aSq = xSq / oneMinusW2;
    final String a2dp = math.sqrt(aSq.toDouble).toStringAsFixed(2);

    final pipe = _buildPipelineTable([
      (op: 'Original Formula', eq: 'x^2 = a^2 - a^2w^2'),
      (op: 'Factorise out a² on RHS', eq: 'x^2 = a^2(1 - w^2)'),
      (op: 'Divide by (1 − w²)', eq: 'a^2 = \\frac{x^2}{1 - w^2}'),
      (op: 'Take square root', eq: '\\mathbf{a = \\pm\\sqrt{\\frac{x^2}{1 - w^2}}}'),
      (
      op: 'Substitute x, w',
      eq: 'a = \\pm\\sqrt{${aSq.toLaTeX()}} \\approx \\mathbf{\\pm $a2dp} \\; (2\\text{ d.p.})',
      ),
    ]);

    return Sss1ChangeOfSubjectResult(
      mode: 3,
      finalAnswersLaTeX: {
        'Formula for a': '\\mathbf{a = \\pm\\sqrt{\\frac{x^2}{1 - w^2}}}',
        'Value of a (2 d.p.)': '\\mathbf{\\pm $a2dp}',
      },
      workingsLaTeX: [
        '\\textbf{Part A: Make } a \\textbf{ the Subject of } x^2 = a^2 - a^2w^2',
        'x^2 = a^2(1 - w^2) \\implies a^2 = \\frac{x^2}{1 - w^2}',
        '\\mathbf{a = \\pm\\sqrt{\\frac{x^2}{1 - w^2}}}',
        '',
        '\\textbf{Part B: Substitute } x = ${x.toLaTeX()}, \\; w = ${w.toLaTeX()}',
        'x^2 = (${x.toLaTeX()})^2 = ${xSq.toLaTeX()}, \\quad w^2 = \\left(${w.toLaTeX()}\\right)^2 = ${wSq.toLaTeX()}',
        '1 - w^2 = 1 - ${wSq.toLaTeX()} = ${oneMinusW2.toLaTeX()}',
        'a^2 = ${xSq.toLaTeX()} \\div ${oneMinusW2.toLaTeX()} = ${xSq.toLaTeX()} \\times \\frac{${oneMinusW2.den}}{${oneMinusW2.num}} = ${aSq.toLaTeX()}',
        'a = \\pm\\sqrt{${aSq.toLaTeX()}} \\approx \\mathbf{\\pm $a2dp} \\; (2\\text{ d.p.})',
      ],
      steps: [
        const Sss1ChangeOfSubjectStep(
          title: 'Step 1 (Part A): Spot the Repeated \$a^2\$ & Factorise It Out',
          description:
          '• Notice that \$a^2\$ appears in **BOTH** terms on the RHS (\$a^2\$ and \$-a^2w^2\$).\n'
              '• **Watch Out!** Remember that \$a^2\$ by itself means \$1 \\cdot a^2\$. When you pull \$a^2\$ outside a bracket, a **\$1\$** stays behind: \$a^2 - a^2w^2 = a^2(1 - w^2)\$!',
          mathLinesLaTeX: [
            'x^2 = a^2 - a^2w^2',
            'x^2 = a^2(1 - w^2)',
          ],
        ),
        const Sss1ChangeOfSubjectStep(
          title: 'Step 2 (Part A): Divide Both Sides by \$(1 - w^2)\$ & Take the Square Root',
          description:
          '• Divide **BOTH** sides by \$(1 - w^2)\$ to isolate \$a^2\$, then take the square root of both sides (with **\$\\pm\$**).',
          mathLinesLaTeX: [
            'a^2 = \\frac{x^2}{1 - w^2}',
            '\\mathbf{a = \\pm\\sqrt{\\frac{x^2}{1 - w^2}}}',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 3 (Part B): Compute \$x^2\$, \$w^2\$, and \$(1 - w^2)\$ First',
          description:
          '• Square \$x = ${x.toLaTeX()}\$ and \$w = ${w.toLaTeX()}\$ separately, then subtract \$w^2\$ from \$1\$.',
          mathLinesLaTeX: [
            'x^2 = (${x.toLaTeX()})^2 = ${xSq.toLaTeX()}',
            'w^2 = \\left(${w.toLaTeX()}\\right)^2 = ${wSq.toLaTeX()}',
            '1 - w^2 = 1 - ${wSq.toLaTeX()} = ${oneMinusW2.toLaTeX()}',
          ],
        ),
        Sss1ChangeOfSubjectStep(
          title: 'Step 4 (Part B): Divide by the Fraction & Take the Square Root',
          description:
          '• **Keep, Change, Flip!** To divide \$${xSq.toLaTeX()}\$ by \$${oneMinusW2.toLaTeX()}\$, multiply \$${xSq.toLaTeX()}\$ by the reciprocal \$\\frac{${oneMinusW2.den}}{${oneMinusW2.num}}\$ to get \$a^2 = ${aSq.toLaTeX()}\$.\n'
              '• Finally, take the square root and round to 2 decimal places: **\$\\pm $a2dp\$**.',
          mathLinesLaTeX: [
            'a^2 = ${xSq.toLaTeX()} \\div ${oneMinusW2.toLaTeX()} = ${xSq.toLaTeX()} \\times \\frac{${oneMinusW2.den}}{${oneMinusW2.num}} = ${aSq.toLaTeX()}',
            'a = \\pm\\sqrt{${aSq.toLaTeX()}} \\approx \\mathbf{\\pm $a2dp} \\; (2\\text{ d.p.})',
          ],
        ),
      ],
      canvasData: Sss1ChangeOfSubjectCanvasData(
        headerLaTeX: '\\text{Factorise \\& Substitute: } x^2 = a^2 - a^2w^2',
        subHeaderLaTeX:
        'a = \\pm\\sqrt{\\frac{x^2}{1 - w^2}} \\approx \\mathbf{\\pm $a2dp}',
        card1Title: '1 − w²',
        card1LaTeX: oneMinusW2.toLaTeX(),
        card2Title: 'Exact a²',
        card2LaTeX: aSq.toLaTeX(),
        card3Title: 'Value (2 d.p.)',
        card3LaTeX: '\\mathbf{\\pm $a2dp}',
        mainBoxLaTeX: pipe,
        bottomSummaryLaTeX:
        '\\therefore \\; a \\approx \\mathbf{\\pm $a2dp} \\; (2\\text{ d.p.})',
      ),
    );
  }

  static Sss1ChangeOfSubjectResult _buildResult({
    required int mode,
    required String origLaTeX,
    required String target,
    required String finalLaTeX,
    required String pipeline,
    required List<Sss1ChangeOfSubjectStep> steps,
    List<String> extraWorkings = const [],
  }) {
    // Build clean line-by-line workings from the detailed steps (avoiding repeating the pipeline table!)
    final List<String> lineByLineWorkings = [
      '\\textbf{Problem: Make } $target \\textbf{ the Subject of } $origLaTeX',
      '',
    ];
    for (int i = 0; i < steps.length; i++) {
      final step = steps[i];
      for (final String line in step.mathLinesLaTeX) {
        final String trimmed = line.trim();
        if (trimmed.isNotEmpty) {
          // Avoid repeating the exact same equation consecutively
          if (lineByLineWorkings.isEmpty ||
              lineByLineWorkings.last != trimmed) {
            lineByLineWorkings.add(trimmed);
          }
        }
      }
      if (i < steps.length - 1) {
        lineByLineWorkings.add('');
      }
    }
    if (extraWorkings.isNotEmpty) {
      lineByLineWorkings.add('');
      lineByLineWorkings.addAll(extraWorkings);
    }

    return Sss1ChangeOfSubjectResult(
      mode: mode,
      finalAnswersLaTeX: {
        'Original Formula': origLaTeX,
        'Target Subject': '\\mathbf{$target}',
        'Rearranged Formula': '\\mathbf{$finalLaTeX}',
      },
      workingsLaTeX: lineByLineWorkings,
      steps: steps,
      canvasData: Sss1ChangeOfSubjectCanvasData(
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