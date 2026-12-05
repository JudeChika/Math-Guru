import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'complementary_angles_models.dart';

/// Parsed linear expression of the form `a * v + b` (e.g. `3θ + 30`, `θ - 60`, `2x`, `56.3`).
/// Supports ASCII letters AND Greek `θ` (converted internally to `θ` for clean textbook LaTeX!).
class _CompLinearExpr {
  final double coeff;
  final double constant;
  final String? varName;
  final String displayRaw;

  const _CompLinearExpr({
    required this.coeff,
    required this.constant,
    required this.varName,
    required this.displayRaw,
  });

  double evaluate(double xVal) => coeff * xVal + constant;

  static String varToLaTeX(String v) => v == 'θ' ? '\\theta' : v;

  String toLaTeX(String fallbackVar) {
    final String v = varName ?? fallbackVar;
    final String vTex = varToLaTeX(v);
    final bool hasVar = coeff.abs() > 1e-9;
    final bool hasConst = constant.abs() > 1e-9;
    if (!hasVar && !hasConst) return '0';

    final StringBuffer sb = StringBuffer();
    if (hasVar) {
      if ((coeff - 1.0).abs() < 1e-9) {
        sb.write(vTex);
      } else if ((coeff + 1.0).abs() < 1e-9) {
        sb.write('-$vTex');
      } else {
        sb.write('${ComplementaryAnglesLogic.fmt(coeff)}$vTex');
      }
    }
    if (hasConst) {
      if (hasVar) {
        sb.write(constant > 0
            ? ' + ${ComplementaryAnglesLogic.fmt(constant)}^\\circ'
            : ' - ${ComplementaryAnglesLogic.fmt(constant.abs())}^\\circ');
      } else {
        sb.write('${ComplementaryAnglesLogic.fmt(constant)}^\\circ');
      }
    }
    return sb.toString();
  }

  /// Renders `90° - (a*v + b)` expanded step-by-step for textbook clarity!
  String ninetyMinusExpandedLaTeX(String fallbackVar) {
    final String v = varName ?? fallbackVar;
    final String vTex = varToLaTeX(v);
    final double newConst = 90.0 - constant;
    final double newCoeff = -coeff;
    final StringBuffer sb = StringBuffer();
    sb.write('${ComplementaryAnglesLogic.fmt(newConst)}^\\circ');
    if (newCoeff.abs() > 1e-9) {
      final double absC = newCoeff.abs();
      final String term =
      (absC - 1.0).abs() < 1e-9 ? vTex : '${ComplementaryAnglesLogic.fmt(absC)}$vTex';
      sb.write(newCoeff > 0 ? ' + $term' : ' - $term');
    }
    return sb.toString();
  }
}

class ComplementaryAnglesLogic {
  // ===========================================================================
  // CURATED SS1, WAEC & NECO COMPLEMENTARY ANGLES PRESETS (Zero page numbers)
  // ===========================================================================
  static const List<CompAnglePreset> examPresets = [
    // Mode 0: Formal Proof Studio
    CompAnglePreset(
      chipLabel: "Proof: sin θ = cos(90° − θ) & cos θ = sin(90° − θ)",
      compMode: 0,
      variant: 0,
    ),
    CompAnglePreset(
      chipLabel: "Proof + Check (θ = 35°): Verify Both Identities Live!",
      compMode: 0,
      variant: 0,
      p1: "35",
    ),

    // Mode 1: Direct Complementary Equation Solver
    CompAnglePreset(
      chipLabel: "Direct: sin θ = cos 40° → θ = 50°",
      compMode: 1,
      variant: 0,
      p1: "θ",
      p2: "40",
    ),
    CompAnglePreset(
      chipLabel: "Direct: cos a = sin 56.3° → a = 33.7°",
      compMode: 1,
      variant: 1,
      p1: "a",
      p2: "56.3",
    ),
    CompAnglePreset(
      chipLabel: "Direct: sin 19.35° = cos 2θ → θ = 35.33°",
      compMode: 1,
      variant: 0,
      p1: "19.35",
      p2: "2θ",
    ),
    CompAnglePreset(
      chipLabel: "Direct: sin 79.5° = cos 2x → x = 5.25°",
      compMode: 1,
      variant: 0,
      p1: "79.5",
      p2: "2x",
    ),
    CompAnglePreset(
      chipLabel: "NECO Direct: sin x = cos 60° → x = 30°",
      compMode: 1,
      variant: 0,
      p1: "x",
      p2: "60",
    ),

    // Mode 2: Linear Algebraic Co-Function Equation Solver
    CompAnglePreset(
      chipLabel: "Classic: sin θ = cos θ → θ = 45°",
      compMode: 2,
      variant: 0,
      p1: "θ",
      p2: "θ",
    ),
    CompAnglePreset(
      chipLabel: "Algebra: sin 3θ = cos 2θ → θ = 18°",
      compMode: 2,
      variant: 0,
      p1: "3θ",
      p2: "2θ",
    ),
    CompAnglePreset(
      chipLabel: "Algebra: cos(θ + 10°) = sin θ → θ = 40°",
      compMode: 2,
      variant: 1,
      p1: "θ + 10",
      p2: "θ",
    ),
    CompAnglePreset(
      chipLabel: "Algebra: cos 2θ = sin(θ + 10°) → θ = 26.67°",
      compMode: 2,
      variant: 1,
      p1: "2θ",
      p2: "θ + 10",
    ),
    CompAnglePreset(
      chipLabel: "Sign-Flip Algebra: sin 3θ = cos(θ − 60°) → θ = 37.5°",
      compMode: 2,
      variant: 0,
      p1: "3θ",
      p2: "θ - 60",
    ),
    CompAnglePreset(
      chipLabel: "Bracket Algebra: sin(3θ + 30°) = cos 4θ → θ = 8.57°",
      compMode: 2,
      variant: 0,
      p1: "3θ + 30",
      p2: "4θ",
    ),
    CompAnglePreset(
      chipLabel: "Non-Terminating: sin 3θ = cos 4θ → θ = 90°/7 ≈ 12.86°",
      compMode: 2,
      variant: 0,
      p1: "3θ",
      p2: "4θ",
    ),

    // Mode 3: Complementary Right-Triangle Ratio Bridge
    CompAnglePreset(
      chipLabel: "Ratio Bridge: cos A = 0.7 → sin C = 0.7 & 3rd Angle = 44.4°",
      compMode: 3,
      variant: 0,
      p1: "0.7",
    ),
    CompAnglePreset(
      chipLabel: "Ratio Bridge: sin A = 3/5 → cos C = 3/5 & ∠C = 53.1°",
      compMode: 3,
      variant: 1,
      p1: "3/5",
    ),
  ];

  static double _degToRad(double d) => d * math.pi / 180.0;
  static double _radToDeg(double r) => r * 180.0 / math.pi;

  static String fmt(double v, {int maxDec = 2}) {
    if (v.abs() < 1e-9) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  static String fmt4(double v) {
    if (v.abs() < 1e-9) return '0.0000';
    return v.toStringAsFixed(4);
  }

  static int _gcd(int a, int b) {
    int x = a.abs();
    int y = b.abs();
    while (y != 0) {
      final int t = x % y;
      x = y;
      y = t;
    }
    return x == 0 ? 1 : x;
  }

  static String _reducedFracLaTeX(double numD, double denD) {
    final int nI = (numD * 1000).round();
    final int dI = (denD * 1000).round();
    if (dI == 0) return '\\text{Undefined}';
    int n = nI;
    int d = dI;
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final int g = _gcd(n, d);
    n ~/= g;
    d ~/= g;
    if (d == 1) return '$n';
    if (n < 0) return '-\\frac{${-n}}{$d}';
    return '\\frac{$n}{$d}';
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
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|=|≠|²|√|Δ|θ)');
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

  static double _parsePosRatio(String raw, String name) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll(' ', '')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a positive ratio for $name.');
    }
    if (s.contains('/')) {
      final parts = s.split('/');
      if (parts.length == 2) {
        final double? a = double.tryParse(parts[0]);
        final double? b = double.tryParse(parts[1]);
        if (a != null && b != null && a > 0 && b > 0) return a / b;
      }
    }
    final double? v = double.tryParse(s);
    if (v == null || v <= 0) {
      throw FormatException('$name must be a positive number (e.g. 0.7 or 3/5).');
    }
    return v;
  }

  /// Parses a linear angle expression such as `3θ + 30`, `θ - 60`, `2x`, `theta`, `56.3`, or `2(θ + 10)`.
  static _CompLinearExpr _parseLinearExpr(String raw, String slotName) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll(RegExp(r'theta', caseSensitive: false), 'θ')
        .replaceAll(' ', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter an angle or linear expression for $slotName.');
    }

    final RegExp parenReg = RegExp(r'^([+-]?\d*\.?\d*)\(([^()]+)\)$');
    final Match? pm = parenReg.firstMatch(s);
    if (pm != null) {
      final String kStr = pm.group(1)!;
      final double k = (kStr.isEmpty || kStr == '+')
          ? 1.0
          : (kStr == '-' ? -1.0 : double.tryParse(kStr) ?? 1.0);
      final _CompLinearExpr inner = _parseLinearExpr(pm.group(2)!, slotName);
      return _CompLinearExpr(
        coeff: inner.coeff * k,
        constant: inner.constant * k,
        varName: inner.varName,
        displayRaw: raw.trim(),
      );
    }
    if (s.startsWith('(') && s.endsWith(')')) {
      s = s.substring(1, s.length - 1);
    }

    final RegExp termReg = RegExp(r'[+-]?[^+-]+');
    final List<String> tokens = termReg
        .allMatches(s)
        .map((m) => m.group(0)!)
        .where((t) => t.isNotEmpty)
        .toList();

    double coeff = 0.0;
    double constant = 0.0;
    String? varName;

    for (final String tok in tokens) {
      final RegExp varMatch = RegExp(r'^([+-]?\d*\.?\d*)([a-zA-Zθ])$');
      final Match? vm = varMatch.firstMatch(tok);
      if (vm != null) {
        final String numPart = vm.group(1)!;
        final String letter = vm.group(2)!;
        if (varName != null && varName != letter) {
          throw FormatException(
            'Use only ONE unknown letter across both sides (found "$varName" and "$letter").',
          );
        }
        varName = letter;
        if (numPart.isEmpty || numPart == '+') {
          coeff += 1.0;
        } else if (numPart == '-') {
          coeff -= 1.0;
        } else {
          final double? c = double.tryParse(numPart);
          if (c == null) {
            throw FormatException('Invalid coefficient "$tok" in $slotName.');
          }
          coeff += c;
        }
      } else {
        final double? c = double.tryParse(tok);
        if (c == null) {
          throw FormatException(
            'Invalid term "$tok" in $slotName. Use simple angle terms like θ, 3θ + 30, 2x, or 56.3.',
          );
        }
        constant += c;
      }
    }

    return _CompLinearExpr(
      coeff: coeff,
      constant: constant,
      varName: varName,
      displayRaw: raw.trim(),
    );
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<CompAngleStep> steps,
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
  static CompAngleResult solve({
    required int compMode,
    int variant = 0,
    String p1Raw = '',
    String p2Raw = '',
  }) {
    try {
      switch (compMode) {
        case 0:
          return _solveFormalCoFunctionProof(p1Raw: p1Raw);
        case 1:
          return _solveCoFunctionEquation(
            compMode: 1,
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 2:
          return _solveCoFunctionEquation(
            compMode: 2,
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 3:
          return _solveComplementaryRatioBridge(
            variant: variant,
            p1Raw: p1Raw,
          );
        default:
          return CompAngleResult.error(
            compMode: compMode,
            variant: variant,
            message: 'Unknown Complementary Angles mode.',
          );
      }
    } catch (e) {
      return CompAngleResult.error(
        compMode: compMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your angle expressions and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: FORMAL PROOF STUDIO — CO-FUNCTION IDENTITIES (Fig. 15.4)
  // Proves sin θ = cos(90° − θ) and cos θ = sin(90° − θ) + optional numeric test!
  // ===========================================================================
  static CompAngleResult _solveFormalCoFunctionProof({required String p1Raw}) {
    double? testDeg;
    if (p1Raw.trim().isNotEmpty) {
      final double v = _parsePosRatio(p1Raw, 'Test Acute Angle θ (°)');
      if (v >= 90.0 - 1e-6) {
        throw const FormatException(
          'Test angle θ must be strictly acute (between 0° and 90°), e.g. 35°.',
        );
      }
      testDeg = v;
    }

    final double drawTheta = (testDeg ?? 34.0).clamp(18.0, 72.0);
    final double compTheta = 90.0 - drawTheta;
    const double hypB = 4.2;
    final double sideA = hypB * math.cos(_degToRad(drawTheta)); // Horizontal BC
    final double sideC = hypB * math.sin(_degToRad(drawTheta)); // Vertical AB

    const proof = CompFormalProof(
      theoremTitle: 'Complementary Angle Co-Function Identities',
      statementWords:
      'In any right-angled triangle, the sine of an acute angle equals the cosine of its complementary angle, and the cosine equals the sine of its complementary angle.',
      givenLaTeX:
      '\\triangle ABC \\text{ with } \\hat{B} = 90^\\circ, \\; \\hat{C} = \\theta, \\; |AB|=c, \\; |BC|=a, \\; |AC|=b',
      toProveLaTeX:
      '\\sin\\theta = \\cos(90^\\circ - \\theta) \\quad \\text{and} \\quad \\cos\\theta = \\sin(90^\\circ - \\theta)',
      constructionText:
      'No extra construction line needed — use the exact same sides c (opposite ∠C, adjacent to ∠A) and a (adjacent to ∠C, opposite ∠A)!',
      proofRows: [
        CompProofRow(statementLaTeX: '\\hat{A} + 90^\\circ + \\theta = 180^\\circ \\implies \\hat{A} = (90^\\circ - \\theta)', reasonText: 'Sum of angles in △ABC = 180° (so ∠A and ∠C are complementary!)', stepIndex: 1),
        CompProofRow(statementLaTeX: '\\sin\\theta = \\frac{\\text{OPP to } \\hat{C}}{\\text{HYP}} = \\frac{c}{b}', reasonText: 'SOH standing at vertex C (side c is OPPOSITE ∠C)', stepIndex: 2),
        CompProofRow(statementLaTeX: '\\cos(90^\\circ - \\theta) = \\frac{\\text{ADJ to } \\hat{A}}{\\text{HYP}} = \\frac{c}{b}', reasonText: 'CAH standing at vertex A (the SAME side c is ADJACENT to ∠A!)', stepIndex: 2),
        CompProofRow(statementLaTeX: '\\therefore \\; \\sin\\theta = \\cos(90^\\circ - \\theta)', reasonText: 'Both expressions equal the exact same fraction c/b! (Identity 1 Proved)', stepIndex: 2),
        CompProofRow(statementLaTeX: '\\cos\\theta = \\frac{a}{b} \\quad \\text{and} \\quad \\sin(90^\\circ - \\theta) = \\frac{a}{b}', reasonText: 'Side a is ADJACENT to ∠C AND OPPOSITE to ∠A = (90° − θ)!', stepIndex: 3),
        CompProofRow(statementLaTeX: '\\therefore \\; \\cos\\theta = \\sin(90^\\circ - \\theta)', reasonText: 'Both expressions equal a/b! (Identity 2 Proved — Q.E.D.)', stepIndex: 3),
      ],
    );

    final List<CompAngleStep> steps = [
      const CompAngleStep(
        stepNumber: 1,
        ruleUsed: 'Angle Sum of Right △ABC (Complementary Pair)',
        title: 'Step 1: Show Why the Two Acute Angles Are \$\\theta\$ and \$(90^\\circ - \\theta)\$!',
        description:
        '• Because **\$\\hat{B} = 90^\\circ\$**, Theorem 1 gives **\$\\hat{A} + 90^\\circ + \\theta = 180^\\circ \\implies \\hat{A} = (90^\\circ - \\theta)\$**.\n'
            '• Notice **\$\\theta + (90^\\circ - \\theta) = 90^\\circ\$** — any two angles adding to **\$90^\\circ\$** are called **complementary angles**!',
        mathLinesLaTeX: [
          '\\hat{C} = \\theta, \\qquad \\hat{A} = (90^\\circ - \\theta)',
          '\\theta + (90^\\circ - \\theta) = \\mathbf{90^\\circ} \\quad (\\text{Complementary pair!})',
        ],
        isRuleRecall: true,
      ),
      const CompAngleStep(
        stepNumber: 2,
        ruleUsed: 'Same Side c = OPP to ∠C AND ADJ to ∠A!',
        title: 'Step 2: Prove Identity 1 — \$\\sin\\theta = \\frac{c}{b} = \\cos(90^\\circ - \\theta)\$!',
        description:
        '• Look at crimson vertical side **\$c = |AB|\$**:\n'
            '  – Standing at corner **\$C\$** (\$\\theta\$), side **\$c\$** is **OPPOSITE** → **\$\\sin\\theta = \\frac{c}{b}\$**.\n'
            '  – Standing at corner **\$A\$** (\$90^\\circ - \\theta\$), the **EXACT SAME side \$c\$** is **ADJACENT** → **\$\\cos(90^\\circ - \\theta) = \\frac{c}{b}\$**!\n'
            '• Since both equal **\$\\frac{c}{b}\$**, **\$\\sin\\theta = \\cos(90^\\circ - \\theta)\$** ✓!',
        mathLinesLaTeX: [
          '\\sin\\theta = \\frac{c}{b} \\quad \\text{and} \\quad \\cos(90^\\circ - \\theta) = \\frac{c}{b}',
          '\\therefore \\; \\mathbf{\\sin\\theta = \\cos(90^\\circ - \\theta)}',
        ],
      ),
      const CompAngleStep(
        stepNumber: 3,
        ruleUsed: 'Same Side a = ADJ to ∠C AND OPP to ∠A!',
        title: 'Step 3: Prove Identity 2 — \$\\cos\\theta = \\frac{a}{b} = \\sin(90^\\circ - \\theta)\$!',
        description:
        '• Now look at teal horizontal side **\$a = |BC|\$**:\n'
            '  – From corner **\$C\$** (\$\\theta\$), side **\$a\$** is **ADJACENT** → **\$\\cos\\theta = \\frac{a}{b}\$**.\n'
            '  – From corner **\$A\$** (\$90^\\circ - \\theta\$), the **EXACT SAME side \$a\$** is **OPPOSITE** → **\$\\sin(90^\\circ - \\theta) = \\frac{a}{b}\$**!\n'
            '• Therefore **\$\\cos\\theta = \\sin(90^\\circ - \\theta)\$** ✓ (**Q.E.D.**)!',
        mathLinesLaTeX: [
          '\\cos\\theta = \\frac{a}{b} \\quad \\text{and} \\quad \\sin(90^\\circ - \\theta) = \\frac{a}{b}',
          '\\therefore \\; \\mathbf{\\cos\\theta = \\sin(90^\\circ - \\theta)} \\quad (\\text{Q.E.D.})',
        ],
      ),
    ];

    if (testDeg != null) {
      final double cDeg = 90.0 - testDeg;
      final double sT = math.sin(_degToRad(testDeg));
      final double cC = math.cos(_degToRad(cDeg));
      final double cT = math.cos(_degToRad(testDeg));
      final double sC = math.sin(_degToRad(cDeg));
      steps.add(CompAngleStep(
        stepNumber: 4,
        ruleUsed: 'Live Numeric Verification (θ = ${fmt(testDeg)}°, 90° − θ = ${fmt(cDeg)}°)',
        title: 'Step 4: Verify Both Co-Function Identities Live With \$\\theta = ${fmt(testDeg)}^\\circ\$!',
        description:
        '• Check 1: **\$\\sin(${fmt(testDeg)}^\\circ) = ${fmt4(sT)}\$** AND **\$\\cos(${fmt(cDeg)}^\\circ) = ${fmt4(cC)}\$** ✓ (exact match!).\n'
            '• Check 2: **\$\\cos(${fmt(testDeg)}^\\circ) = ${fmt4(cT)}\$** AND **\$\\sin(${fmt(cDeg)}^\\circ) = ${fmt4(sC)}\$** ✓ (exact match!).',
        mathLinesLaTeX: [
          '\\sin(${fmt(testDeg)}^\\circ) = \\cos(${fmt(cDeg)}^\\circ) = \\mathbf{${fmt4(sT)}} \\; \\checkmark',
          '\\cos(${fmt(testDeg)}^\\circ) = \\sin(${fmt(cDeg)}^\\circ) = \\mathbf{${fmt4(cT)}} \\; \\checkmark',
        ],
      ));
    }

    final double angCRad = math.atan2(sideC, sideA);
    final double angARad = math.atan2(-sideC, sideA);

    final String hTex = testDeg != null
        ? '\\textbf{Co-Function Proof + Live Check: } \\theta = ${fmt(testDeg)}^\\circ, \\; 90^\\circ - \\theta = ${fmt(compTheta)}^\\circ'
        : '\\textbf{Formal Proof: } \\sin\\theta = \\cos(90^\\circ - \\theta) \\; \\& \\; \\cos\\theta = \\sin(90^\\circ - \\theta)';

    return CompAngleResult(
      compMode: 0,
      variant: 0,
      ruleRecallTitle: 'Why "Co-Sine" Means "Complementary Sine"!',
      ruleRecallBody:
      'The prefix **"co-"** in **cosine** literally stands for **complementary** — because the side that is **OPP** to **\$\\theta\$** is simultaneously **ADJ** to **\$(90^\\circ - \\theta)\$**!',
      formalProof: proof,
      finalAnswersLaTeX: {
        'Identity 1': '\\mathbf{\\sin\\theta = \\cos(90^\\circ - \\theta)}',
        'Identity 2': '\\mathbf{\\cos\\theta = \\sin(90^\\circ - \\theta)}',
        if (testDeg != null)
          'Live Check (${fmt(testDeg)}° / ${fmt(compTheta)}°)':
          '\\sin(${fmt(testDeg)}^\\circ) = \\cos(${fmt(compTheta)}^\\circ) = \\mathbf{${fmt4(math.sin(_degToRad(testDeg)))}}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, const [
        '\\therefore \\; \\mathbf{\\sin\\theta = \\cos(90^\\circ - \\theta)} \\quad \\text{and} \\quad \\mathbf{\\cos\\theta = \\sin(90^\\circ - \\theta)} \\; (\\text{Q.E.D.})',
      ]),
      steps: steps,
      canvasData: CompCanvasData(
        totalSteps: steps.length,
        fills: [
          CompFilledRegion(vertices: [(x: 0, y: 0), (x: sideA, y: 0), (x: 0, y: sideC)], stepIndex: 1),
        ],
        points: [
          const CompGeomPoint(x: 0, y: 0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
          CompGeomPoint(x: sideA, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14, isHighlight: true),
          CompGeomPoint(x: 0, y: sideC, label: 'A', stepIndex: 1, labelDx: -14, labelDy: -14, isHighlight: true),
        ],
        lines: [
          CompGeomLine(
            x1: 0,
            y1: 0,
            x2: 0,
            y2: sideC,
            stepIndex: 1,
            role: CompLayerRole.sideC,
            midLabel: 'c (OPP θ / ADJ A)',
            labelOffsetX: -48,
            labelOffsetY: 0,
            activeOnSteps: const [2],
          ),
          CompGeomLine(
            x1: 0,
            y1: 0,
            x2: sideA,
            y2: 0,
            stepIndex: 1,
            role: CompLayerRole.sideA,
            midLabel: 'a (ADJ θ / OPP A)',
            labelOffsetY: 18,
            activeOnSteps: const [3],
          ),
          CompGeomLine(
            x1: 0,
            y1: sideC,
            x2: sideA,
            y2: 0,
            stepIndex: 1,
            role: CompLayerRole.hypotenuseB,
            midLabel: 'HYP = b',
            labelOffsetX: 28,
            labelOffsetY: -12,
            activeOnSteps: const [2, 3],
          ),
        ],
        arcs: [
          CompGeomArc(
            cx: sideA,
            cy: 0,
            radius: math.min(sideA, sideC) * 0.34,
            startAngleRad: math.pi - angCRad,
            sweepAngleRad: angCRad,
            stepIndex: 1,
            role: CompLayerRole.angleTheta,
            label: testDeg != null ? 'θ=${fmt(testDeg)}°' : 'θ',
            labelRadiusOffset: 0.60,
            activeOnSteps: const [1, 2, 3],
          ),
          CompGeomArc(
            cx: 0,
            cy: sideC,
            radius: math.min(sideA, sideC) * 0.34,
            startAngleRad: -math.pi / 2,
            sweepAngleRad: angARad + math.pi / 2,
            stepIndex: 1,
            role: CompLayerRole.angleComp,
            arcCount: 2,
            label: testDeg != null ? '${fmt(compTheta)}°' : '90°−θ',
            labelRadiusOffset: 0.62,
            activeOnSteps: const [1, 2, 3],
          ),
        ],
        rightAngles: [
          CompGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(sideA, sideC) * 0.16, stepIndex: 1),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{Same side } c \\implies \\sin\\theta = \\cos(90^\\circ - \\theta); \\quad \\text{Same side } a \\implies \\cos\\theta = \\sin(90^\\circ - \\theta)',
        card1Title: 'Identity 1',
        card1LaTeX: '\\sin\\theta = \\cos(90^\\circ - \\theta)',
        card2Title: 'Identity 2',
        card2LaTeX: '\\cos\\theta = \\sin(90^\\circ - \\theta)',
        card3Title: 'Angle Sum',
        card3LaTeX: '\\mathbf{90^\\circ} \\; \\checkmark',
        bottomSummaryLaTeX: '\\sin\\theta = \\cos(90^\\circ - \\theta) \\quad \\& \\quad \\cos\\theta = \\sin(90^\\circ - \\theta) \\; (\\text{Q.E.D.})',
      ),
    );
  }

  // ===========================================================================
  // MODES 1 & 2: DIRECT & LINEAR ALGEBRAIC CO-FUNCTION EQUATION SOLVER
  // Covers Examples 4, 5, 6a, 6b, Exercise 15.1 #3a–e, #4a–e, Ex. 15.4 #4a!
  // ===========================================================================
  static CompAngleResult _solveCoFunctionEquation({
    required int compMode,
    required int variant, // 0: sin(LHS) = cos(RHS), 1: cos(LHS) = sin(RHS)
    required String p1Raw,
    required String p2Raw,
  }) {
    final bool lhsIsSin = variant == 0;
    final String lhsFn = lhsIsSin ? 'sin' : 'cos';
    final String rhsFn = lhsIsSin ? 'cos' : 'sin';

    final _CompLinearExpr eL = _parseLinearExpr(p1Raw, 'Left Angle ($lhsFn)');
    final _CompLinearExpr eR = _parseLinearExpr(p2Raw, 'Right Angle ($rhsFn)');

    if (eL.varName != null && eR.varName != null && eL.varName != eR.varName) {
      throw FormatException(
        'Please use only ONE unknown letter across both sides (found "${eL.varName}" and "${eR.varName}").',
      );
    }
    final String v = eL.varName ?? eR.varName ?? 'θ';
    final String vTex = _CompLinearExpr.varToLaTeX(v);
    final String lhsArgTex = eL.toLaTeX(v);
    final String rhsArgTex = eR.toLaTeX(v);

    // Solve A + B = 90°  <=>  90° - A = B
    // (eL.coeff + eR.coeff) * x + (eL.constant + eR.constant) = 90
    final double sumCoeff = eL.coeff + eR.coeff;
    final double sumConst = eL.constant + eR.constant;
    if (sumCoeff.abs() < 1e-9) {
      throw const FormatException(
        'No unknown variable remains when adding both angles (the variable cancelled out!). Check your expressions — e.g. sin(3θ) = cos(2θ).',
      );
    }

    final double rhsTarget = 90.0 - sumConst;
    final double solX = rhsTarget / sumCoeff;
    final double evalL = eL.evaluate(solX);
    final double evalR = eR.evaluate(solX);
    final bool exactTerminating = (solX * 100 - (solX * 100).round()).abs() < 1e-6;
    final String exactFracTex = _reducedFracLaTeX(rhsTarget, sumCoeff);

    final double lhsTrigVal =
    lhsIsSin ? math.sin(_degToRad(evalL)) : math.cos(_degToRad(evalL));
    final double rhsTrigVal =
    lhsIsSin ? math.cos(_degToRad(evalR)) : math.sin(_degToRad(evalR));

    final String eqRawTex = '\\$lhsFn($lhsArgTex) = \\$rhsFn($rhsArgTex)';
    final String convertedLhsArg = eL.ninetyMinusExpandedLaTeX(v);

    final List<CompAngleStep> steps = [];

    // Step 1: Convert LHS to match RHS function (Textbook method!)
    steps.add(CompAngleStep(
      stepNumber: 1,
      ruleUsed: 'Co-Function Identity (Match Both Trig Functions!)',
      title: 'Step 1: Rewrite \$\\$lhsFn($lhsArgTex)\$ Using \$\\$lhsFn A = \\$rhsFn(90^\\circ - A)\$ So BOTH Sides Use \$\\$rhsFn\$!',
      description:
      '• To remove the trig functions cleanly, BOTH sides must have the **exact same trig function** (**\$\\$rhsFn\$**)!\n'
          '• Replace **\$\\$lhsFn($lhsArgTex)\$** with **\$\\$rhsFn\\bigl(90^\\circ - ($lhsArgTex)\\bigr)\$**${eL.constant.abs() > 1e-9 ? ' — watch the minus sign flip inside the brackets: **\$90^\\circ - ($lhsArgTex) = $convertedLhsArg\$**!' : '!'}',
      mathLinesLaTeX: [
        '\\$lhsFn($lhsArgTex) = \\$rhsFn\\bigl(90^\\circ - ($lhsArgTex)\\bigr) = \\$rhsFn($convertedLhsArg)',
        '\\therefore \\; \\$rhsFn($convertedLhsArg) = \\$rhsFn($rhsArgTex)',
      ],
      isRuleRecall: true,
    ));

    // Step 2: Equate arguments & show fast A + B = 90° shortcut!
    steps.add(CompAngleStep(
      stepNumber: 2,
      ruleUsed: 'Drop Matching $rhsFn & Equate Angles (Shortcut: A + B = 90°!)',
      title: 'Step 2: Equate Both Angles → \$$convertedLhsArg = $rhsArgTex\$ (Same as \$A + B = 90^\\circ\$!)',
      description:
      '• Since **\$\\$rhsFn(\\text{Left}) = \\$rhsFn(\\text{Right})\$**, equate the two angles directly: **\$$convertedLhsArg = $rhsArgTex\$**.\n'
          '• **Fast Complementary Shortcut:** Notice moving **\$$lhsArgTex\$** to the right side immediately gives **\$($lhsArgTex) + ($rhsArgTex) = 90^\\circ\$**!',
      mathLinesLaTeX: [
        '$convertedLhsArg = $rhsArgTex',
        '\\text{Equivalently: } ($lhsArgTex) + ($rhsArgTex) = 90^\\circ',
      ],
    ));

    // Step 3: Collect like terms & isolate variable step-by-step
    final String coeffTerm =
    (sumCoeff - 1.0).abs() < 1e-9 ? vTex : '${fmt(sumCoeff)}$vTex';
    final String groupedLine = sumConst.abs() < 1e-9
        ? '$coeffTerm = 90^\\circ'
        : (sumConst > 0
        ? '$coeffTerm + ${fmt(sumConst)}^\\circ = 90^\\circ'
        : '$coeffTerm - ${fmt(sumConst.abs())}^\\circ = 90^\\circ');

    steps.add(CompAngleStep(
      stepNumber: 3,
      ruleUsed: 'Collect Like Terms & Isolate $v',
      title: 'Step 3: Group \$$vTex\$-Terms Together & Constant Degrees Together!',
      description:
      '• Add coefficients of **\$$vTex\$**: **\$${fmt(eL.coeff)} + ${fmt(eR.coeff)} = ${fmt(sumCoeff)}\$** (**\$$coeffTerm\$**).\n'
          '• Combine constants: **\$${fmt(eL.constant)}^\\circ + ${fmt(eR.constant)}^\\circ = ${fmt(sumConst)}^\\circ\$**${sumConst.abs() > 1e-9 ? ', then move it across to the right-hand side (sign flips!)' : ''}!',
      mathLinesLaTeX: [
        groupedLine,
        if (sumConst.abs() > 1e-9)
          '$coeffTerm = 90^\\circ ${sumConst > 0 ? "- ${fmt(sumConst)}^\\circ" : "+ ${fmt(sumConst.abs())}^\\circ"} = \\mathbf{${fmt(rhsTarget)}^\\circ}',
      ],
    ));

    // Step 4: Divide by coefficient (if != 1) & Substitute back to verify BOTH sum = 90° AND 4-d.p. trig match!
    final bool needsDiv = (sumCoeff - 1.0).abs() > 1e-9;
    final String solDisplayTex = exactTerminating
        ? '\\mathbf{${fmt(solX)}^\\circ}'
        : '\\mathbf{$exactFracTex^\\circ \\approx ${fmt(solX)}^\\circ}';

    steps.add(CompAngleStep(
      stepNumber: 4,
      ruleUsed: needsDiv ? 'Divide & Double-Verify!' : 'Double-Verify Solution!',
      title: needsDiv
          ? 'Step 4: Divide by \$${fmt(sumCoeff)}\$ → \$$vTex = ${exactTerminating ? "${fmt(solX)}^\\circ" : "$exactFracTex^\\circ \\approx ${fmt(solX)}^\\circ"}\$ & Verify Both Sides!'
          : 'Step 4: Substitute \$$vTex = ${fmt(solX)}^\\circ\$ Back to Verify Sum = \$90^\\circ\$ & Exact Trig Equality!',
      description:
      '• ${needsDiv ? 'Divide both sides by **\$${fmt(sumCoeff)}\$**: **\$$vTex = \\frac{${fmt(rhsTarget)}^\\circ}{${fmt(sumCoeff)}} = ${exactTerminating ? "${fmt(solX)}^\\circ" : "$exactFracTex^\\circ \\approx ${fmt(solX)}^\\circ"}\$**.\n• ' : ''}'
          '**Substitute Back:** Left angle = **\$${fmt(evalL)}^\\circ\$**, Right angle = **\$${fmt(evalR)}^\\circ\$**.\n'
          '• **Complementary Sum Check:** **\$${fmt(evalL)}^\\circ + (${fmt(evalR)}^\\circ) = \\mathbf{90^\\circ}\$** ✓!\n'
          '• **4-d.p. Trig Identity Check:** **\$\\$lhsFn(${fmt(evalL)}^\\circ) = ${fmt4(lhsTrigVal)}\$** AND **\$\\$rhsFn(${fmt(evalR)}^\\circ) = ${fmt4(rhsTrigVal)}\$** ✓ (100% identical!)${(evalL < 0 || evalR < 0) ? '\n• *(Note: One angle is negative and the other is obtuse — the identity **\$\\sin A = \\cos(90^\\circ - A)\$** still holds identically for ALL real angles!)*' : ''}',
      mathLinesLaTeX: [
        if (needsDiv) '$vTex = \\frac{${fmt(rhsTarget)}^\\circ}{${fmt(sumCoeff)}} = $solDisplayTex',
        '\\text{Angles: } ${fmt(evalL)}^\\circ + (${fmt(evalR)}^\\circ) = \\mathbf{90^\\circ} \\; \\checkmark',
        '\\$lhsFn(${fmt(evalL)}^\\circ) = \\$rhsFn(${fmt(evalR)}^\\circ) = \\mathbf{${fmt4(lhsTrigVal)}} \\; \\checkmark',
      ],
    ));

    // Build synchronized complementary right-triangle diagram!
    final double drawDeg = (evalL > 0 && evalL < 90)
        ? evalL.clamp(16.0, 74.0)
        : 38.0;
    const double hyp = 4.2;
    final double adj = hyp * math.cos(_degToRad(drawDeg));
    final double opp = hyp * math.sin(_degToRad(drawDeg));
    final double angCRad = math.atan2(opp, adj);
    final double angARad = math.atan2(-opp, adj);

    final String hTex = '\\textbf{Solve: } $eqRawTex';
    return CompAngleResult(
      compMode: compMode,
      variant: variant,
      ruleRecallTitle: 'Golden Rule: sin(A) = cos(B) Whenever A + B = 90°!',
      ruleRecallBody:
      'Convert one side using **\$\\$lhsFn A = \\$rhsFn(90^\\circ - A)\$** (watching minus signs carefully!) or equate **\$A + B = 90^\\circ\$** directly, then always verify **\$\\$lhsFn(\\text{LHS}) = \\$rhsFn(\\text{RHS})\$**!',
      finalAnswersLaTeX: {
        'Solved $v': '$vTex = $solDisplayTex',
        'Both Angles': '${fmt(evalL)}^\\circ \\text{ and } ${fmt(evalR)}^\\circ',
        'Sum Check': '${fmt(evalL)}^\\circ + (${fmt(evalR)}^\\circ) = 90^\\circ \\; \\checkmark',
        '4-d.p. Trig Match': '\\mathbf{${fmt4(lhsTrigVal)}} \\; \\checkmark',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; $vTex = $solDisplayTex \\quad (\\text{Check: } \\$lhsFn(${fmt(evalL)}^\\circ) = \\$rhsFn(${fmt(evalR)}^\\circ) = ${fmt4(lhsTrigVal)} \\; \\checkmark)',
      ]),
      steps: steps,
      canvasData: CompCanvasData(
        totalSteps: steps.length,
        fills: [
          CompFilledRegion(vertices: [(x: 0, y: 0), (x: adj, y: 0), (x: 0, y: opp)], stepIndex: 1),
        ],
        points: [
          const CompGeomPoint(x: 0, y: 0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
          CompGeomPoint(x: adj, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14, isHighlight: true),
          CompGeomPoint(x: 0, y: opp, label: 'A', stepIndex: 1, labelDx: -14, labelDy: -14, isHighlight: true),
        ],
        lines: [
          CompGeomLine(x1: 0, y1: 0, x2: 0, y2: opp, stepIndex: 1, role: CompLayerRole.sideC, midLabel: 'c', labelOffsetX: -18, labelOffsetY: 0),
          CompGeomLine(x1: 0, y1: 0, x2: adj, y2: 0, stepIndex: 1, role: CompLayerRole.sideA, midLabel: 'a', labelOffsetY: 16),
          CompGeomLine(x1: 0, y1: opp, x2: adj, y2: 0, stepIndex: 1, role: CompLayerRole.hypotenuseB, midLabel: 'b', labelOffsetX: 16, labelOffsetY: -10),
        ],
        arcs: [
          CompGeomArc(
            cx: adj,
            cy: 0,
            radius: math.min(adj, opp) * 0.34,
            startAngleRad: math.pi - angCRad,
            sweepAngleRad: angCRad,
            stepIndex: 1,
            role: CompLayerRole.angleTheta,
            label: '${fmt(evalL)}°',
            labelRadiusOffset: 0.62,
            activeOnSteps: const [1, 4],
          ),
          CompGeomArc(
            cx: 0,
            cy: opp,
            radius: math.min(adj, opp) * 0.34,
            startAngleRad: -math.pi / 2,
            sweepAngleRad: angARad + math.pi / 2,
            stepIndex: 1,
            role: CompLayerRole.angleComp,
            arcCount: 2,
            label: '${fmt(evalR)}°',
            labelRadiusOffset: 0.62,
            activeOnSteps: const [2, 4],
          ),
        ],
        rightAngles: [
          CompGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(adj, opp) * 0.16, stepIndex: 1),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '($lhsArgTex) + ($rhsArgTex) = 90^\\circ \\implies $vTex = ${exactTerminating ? "${fmt(solX)}^\\circ" : "$exactFracTex^\\circ"}',
        card1Title: 'Solved $v',
        card1LaTeX: solDisplayTex,
        card2Title: 'Angle Pair',
        card2LaTeX: '${fmt(evalL)}^\\circ, \\; ${fmt(evalR)}^\\circ',
        card3Title: 'Trig Match',
        card3LaTeX: '\\mathbf{${fmt4(lhsTrigVal)}}',
        bottomSummaryLaTeX: '\\therefore \\; $vTex = $solDisplayTex \\quad (${fmt(evalL)}^\\circ + ${fmt(evalR)}^\\circ = 90^\\circ \\; \\checkmark)',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: COMPLEMENTARY RIGHT-TRIANGLE RATIO BRIDGE (Ex. 15.1 #5 & Co-Function Shortcut)
  // Given cos A = k (or sin A = k) -> immediately know sin C = k + both angles A & C!
  // ===========================================================================
  static CompAngleResult _solveComplementaryRatioBridge({
    required int variant, // 0: given cos A = k, 1: given sin A = k
    required String p1Raw,
  }) {
    final bool givenCos = variant == 0;
    final String givenFn = givenCos ? 'cos' : 'sin';
    final String coFn = givenCos ? 'sin' : 'cos';
    final double k = _parsePosRatio(p1Raw, 'Given $givenFn A');
    if (k >= 1.0 - 1e-9) {
      throw FormatException(
        'In a right-angled triangle, $givenFn A for an acute angle MUST be strictly between 0 and 1 (e.g. 0.7 or 3/5)!',
      );
    }

    final double angA = givenCos ? _radToDeg(math.acos(k)) : _radToDeg(math.asin(k));
    final double angC = 90.0 - angA;
    final double otherRatio = math.sqrt(1.0 - k * k);

    final List<CompAngleStep> steps = [
      CompAngleStep(
        stepNumber: 1,
        ruleUsed: 'Instant Co-Function Bridge (Zero Extra Work!)',
        title: 'Step 1: Because \$\\hat{A} + \\hat{C} = 90^\\circ\$, \$\\$coFn\\hat{C} = \\$givenFn\\hat{A} = ${fmt4(k)}\$ Immediately!',
        description:
        '• In right-angled **\$\\triangle ABC\$** (\$\\hat{B} = 90^\\circ\$), acute angles **\$\\hat{A}\$** and **\$\\hat{C}\$** are **complementary** (**\$\\hat{C} = 90^\\circ - \\hat{A}\$**).\n'
            '• Therefore **\$\\$coFn\\hat{C} = \\$coFn(90^\\circ - \\hat{A}) = \\$givenFn\\hat{A} = \\mathbf{${fmt4(k)}}\$** — without even computing **\$\\hat{A}\$** first!',
        mathLinesLaTeX: [
          '\\$coFn\\hat{C} = \\$givenFn\\hat{A} = \\mathbf{${fmt4(k)}} \\quad (\\text{Complementary angles!})',
        ],
        isRuleRecall: true,
      ),
      CompAngleStep(
        stepNumber: 2,
        ruleUsed: 'Find First Acute Angle ∠A via Inverse Trig',
        title: 'Step 2: Find \$\\hat{A} = \\$givenFn^{-1}(${fmt4(k)}) \\approx ${fmt(angA, maxDec: 1)}^\\circ\$!',
        description:
        '• Using 4-figure tables / calculator: **\$\\hat{A} = \\$givenFn^{-1}(${fmt4(k)}) = ${fmt(angA, maxDec: 2)}^\\circ \\approx \\mathbf{${fmt(angA, maxDec: 1)}^\\circ}\$**!',
        mathLinesLaTeX: ['\\hat{A} = \\$givenFn^{-1}(${fmt4(k)}) = \\mathbf{${fmt(angA, maxDec: 1)}^\\circ} \\; (${fmt(angA, maxDec: 2)}^\\circ)'],
      ),
      CompAngleStep(
        stepNumber: 3,
        ruleUsed: 'Find the Third Angle ∠C = 90° − ∠A (+ Cross-Check!)',
        title: 'Step 3: Find the Third Angle \$\\hat{C} = 90^\\circ - ${fmt(angA, maxDec: 1)}^\\circ = ${fmt(angC, maxDec: 1)}^\\circ\$!',
        description:
        '• **Method A (Subtract from \$90^\\circ\$):** **\$\\hat{C} = 90^\\circ - ${fmt(angA, maxDec: 2)}^\\circ = ${fmt(angC, maxDec: 2)}^\\circ \\approx \\mathbf{${fmt(angC, maxDec: 1)}^\\circ}\$**.\n'
            '• **Method B (Direct Co-Function Inverse!):** **\$\\hat{C} = \\$coFn^{-1}(${fmt4(k)}) = \\mathbf{${fmt(angC, maxDec: 1)}^\\circ}\$** ✓ — BOTH methods give the exact same answer!\n'
            '• **Bonus Ratio:** **\$\\$coFn\\hat{A} = \\$givenFn\\hat{C} = \\sqrt{1 - (${fmt4(k)})^2} = \\mathbf{${fmt4(otherRatio)}}\$**!',
        mathLinesLaTeX: [
          '\\hat{C} = 90^\\circ - ${fmt(angA, maxDec: 1)}^\\circ = \\$coFn^{-1}(${fmt4(k)}) = \\mathbf{${fmt(angC, maxDec: 1)}^\\circ}',
          '\\text{Check: } 90^\\circ + ${fmt(angA, maxDec: 1)}^\\circ + ${fmt(angC, maxDec: 1)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark',
        ],
      ),
    ];

    const double hyp = 4.2;
    final double sideAB = hyp * math.cos(_degToRad(angA)); // vertical c (adj to A)
    final double sideBC = hyp * math.sin(_degToRad(angA)); // horizontal a (opp to A)

    final String hTex = '\\textbf{Complementary Ratio Bridge: } \\$givenFn\\hat{A} = ${fmt4(k)} \\implies \\hat{C} \\approx ${fmt(angC, maxDec: 1)}^\\circ';
    return CompAngleResult(
      compMode: 3,
      variant: variant,
      ruleRecallTitle: '2-Way Shortcut: Find the Third Angle via 90° − ∠A OR Directly via $coFn⁻¹(k)!',
      ruleRecallBody: 'Because **\$\\$coFn\\hat{C} = \\$givenFn\\hat{A} = ${fmt4(k)}\$**, taking **\$\\$coFn^{-1}(${fmt4(k)})\$** lands straight on the third angle **\$\\hat{C} = ${fmt(angC, maxDec: 1)}^\\circ\$**!',
      finalAnswersLaTeX: {
        'Instant Co-Ratio': '\\$coFn\\hat{C} = \\mathbf{${fmt4(k)}}',
        'Angle ∠A': '\\mathbf{${fmt(angA, maxDec: 1)}^\\circ} \\; (${fmt(angA, maxDec: 2)}^\\circ)',
        'Third Angle ∠C': '\\mathbf{${fmt(angC, maxDec: 1)}^\\circ} \\; (${fmt(angC, maxDec: 2)}^\\circ)',
        'Partner Ratio ($coFn A)': '${fmt4(otherRatio)}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\$coFn\\hat{C} = ${fmt4(k)}, \\quad \\hat{A} \\approx ${fmt(angA, maxDec: 1)}^\\circ, \\quad \\mathbf{\\hat{C} \\approx ${fmt(angC, maxDec: 1)}^\\circ}',
      ]),
      steps: steps,
      canvasData: CompCanvasData(
        totalSteps: steps.length,
        fills: [
          CompFilledRegion(vertices: [(x: 0, y: 0), (x: sideBC, y: 0), (x: 0, y: sideAB)], stepIndex: 1),
        ],
        points: [
          const CompGeomPoint(x: 0, y: 0, label: 'B', stepIndex: 1, labelDx: -14, labelDy: 14),
          CompGeomPoint(x: sideBC, y: 0, label: 'C', stepIndex: 1, labelDx: 14, labelDy: 14, isHighlight: true),
          CompGeomPoint(x: 0, y: sideAB, label: 'A', stepIndex: 1, labelDx: -14, labelDy: -14, isHighlight: true),
        ],
        lines: [
          CompGeomLine(x1: 0, y1: 0, x2: 0, y2: sideAB, stepIndex: 1, role: CompLayerRole.sideC, midLabel: givenCos ? fmt4(k) : fmt4(otherRatio), labelOffsetX: -30, labelOffsetY: 0),
          CompGeomLine(x1: 0, y1: 0, x2: sideBC, y2: 0, stepIndex: 1, role: CompLayerRole.sideA, midLabel: givenCos ? fmt4(otherRatio) : fmt4(k), labelOffsetY: 16),
          CompGeomLine(x1: 0, y1: sideAB, x2: sideBC, y2: 0, stepIndex: 1, role: CompLayerRole.hypotenuseB, midLabel: 'HYP = 1', labelOffsetX: 28, labelOffsetY: -12),
        ],
        arcs: [
          CompGeomArc(
            cx: 0,
            cy: sideAB,
            radius: math.min(sideAB, sideBC) * 0.34,
            startAngleRad: -math.pi / 2,
            sweepAngleRad: math.atan2(-sideAB, sideBC) + math.pi / 2,
            stepIndex: 2,
            role: CompLayerRole.angleComp,
            arcCount: 2,
            label: 'A=${fmt(angA, maxDec: 1)}°',
            labelRadiusOffset: 0.62,
            activeOnSteps: const [2],
          ),
          CompGeomArc(
            cx: sideBC,
            cy: 0,
            radius: math.min(sideAB, sideBC) * 0.34,
            startAngleRad: math.pi - math.atan2(sideAB, sideBC),
            sweepAngleRad: math.atan2(sideAB, sideBC),
            stepIndex: 3,
            role: CompLayerRole.angleTheta,
            label: 'C=${fmt(angC, maxDec: 1)}°',
            labelRadiusOffset: 0.65,
            activeOnSteps: const [1, 3],
          ),
        ],
        rightAngles: [
          CompGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: math.min(sideAB, sideBC) * 0.16, stepIndex: 1),
        ],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\$coFn\\hat{C} = \\$givenFn\\hat{A} = ${fmt4(k)} \\implies \\hat{A}\\approx ${fmt(angA, maxDec: 1)}^\\circ, \\; \\hat{C}\\approx ${fmt(angC, maxDec: 1)}^\\circ',
        card1Title: 'Instant $coFn C',
        card1LaTeX: '\\mathbf{${fmt4(k)}}',
        card2Title: 'Angle ∠A',
        card2LaTeX: '${fmt(angA, maxDec: 1)}^\\circ',
        card3Title: '3rd Angle ∠C',
        card3LaTeX: '\\mathbf{${fmt(angC, maxDec: 1)}^\\circ}',
        bottomSummaryLaTeX: '\\hat{A} \\approx ${fmt(angA, maxDec: 1)}^\\circ, \\qquad \\mathbf{\\text{Third Angle } \\hat{C} \\approx ${fmt(angC, maxDec: 1)}^\\circ}',
      ),
    );
  }
}