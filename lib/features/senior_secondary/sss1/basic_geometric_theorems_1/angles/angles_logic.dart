import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'angles_models.dart';

/// Parsed linear expression of the form `a * v + b` (e.g. `2x + 15`, `3y - 5`, `48`).
class _LinearExpr {
  final double coeff;
  final double constant;
  final String? varName;
  final String displayRaw;

  const _LinearExpr({
    required this.coeff,
    required this.constant,
    required this.varName,
    required this.displayRaw,
  });

  double evaluate(double xVal) => coeff * xVal + constant;

  String toLaTeX(String fallbackVar) {
    final String v = varName ?? fallbackVar;
    final bool hasVar = coeff.abs() > 1e-9;
    final bool hasConst = constant.abs() > 1e-9;
    if (!hasVar && !hasConst) return '0';

    final StringBuffer sb = StringBuffer();
    if (hasVar) {
      if ((coeff - 1.0).abs() < 1e-9) {
        sb.write(v);
      } else if ((coeff + 1.0).abs() < 1e-9) {
        sb.write('-$v');
      } else {
        sb.write('${AnglesLogic.fmt(coeff)}$v');
      }
    }
    if (hasConst) {
      if (hasVar) {
        sb.write(constant > 0
            ? ' + ${AnglesLogic.fmt(constant)}'
            : ' - ${AnglesLogic.fmt(constant.abs())}');
      } else {
        sb.write(AnglesLogic.fmt(constant));
      }
    }
    return sb.toString();
  }
}

class AnglesLogic {
  // ===========================================================================
  // CURATED SS1 & WAEC ANGLE PRESETS (Zero textbook page numbers)
  // ===========================================================================
  static const List<AnglePreset> examPresets = [
    // Mode 0: Classifier & Revolution Explorer
    AnglePreset(
      chipLabel: "Classify: 38° (Acute + Complement)",
      angleMode: 0,
      variant: 0,
      p1: "38",
    ),
    AnglePreset(
      chipLabel: "Classify: 135° (Obtuse + Supplement)",
      angleMode: 0,
      variant: 0,
      p1: "135",
    ),
    AnglePreset(
      chipLabel: "Classify: 245° (Reflex Angle)",
      angleMode: 0,
      variant: 0,
      p1: "245",
    ),
    AnglePreset(
      chipLabel: "Revolution: 1/4 Turn (= 90° Right Angle)",
      angleMode: 0,
      variant: 1,
      p1: "1",
      p2: "4",
    ),

    // Mode 1: Straight Line (180°)
    AnglePreset(
      chipLabel: "Straight Line: 65° & 48° → Find x",
      angleMode: 1,
      variant: 0,
      p1: "65",
      p2: "48",
    ),
    AnglePreset(
      chipLabel: "Straight Line Algebra: 2x+10°, 3x−5°, x+25°",
      angleMode: 1,
      variant: 1,
      p1: "2x + 10",
      p2: "3x - 5",
      p3: "x + 25",
    ),

    // Mode 2: Angles at a Point (360°)
    AnglePreset(
      chipLabel: "At a Point: 110°, 85°, 95° → Find d",
      angleMode: 2,
      variant: 0,
      p1: "110",
      p2: "85",
      p3: "95",
    ),
    AnglePreset(
      chipLabel: "Point Algebra: x, 2x+15°, 3x−10°, 4x+5°",
      angleMode: 2,
      variant: 1,
      p1: "x",
      p2: "2x + 15",
      p3: "3x - 10",
      p4: "4x + 5",
    ),

    // Mode 3: Vertically Opposite Angles (X-Shape)
    AnglePreset(
      chipLabel: "Vertically Opposite: One Angle = 58° → All 4",
      angleMode: 3,
      variant: 0,
      p1: "58",
    ),
    AnglePreset(
      chipLabel: "X-Shape Algebra: (3x − 15)° & (2x + 25)°",
      angleMode: 3,
      variant: 1,
      p1: "3x - 15",
      p2: "2x + 25",
    ),

    // Mode 4: Parallel Lines & Transversal (F, Z, C)
    AnglePreset(
      chipLabel: "Parallel Transversal: 65° → Unlock F, Z, C & All 8",
      angleMode: 4,
      variant: 0,
      p1: "65",
    ),
    AnglePreset(
      chipLabel: "Alternate (Z-Shape) Algebra: 2x+20° & 3x−10°",
      angleMode: 4,
      variant: 1,
      relationType: 1,
      p1: "2x + 20",
      p2: "3x - 10",
    ),
    AnglePreset(
      chipLabel: "Co-Interior (C-Shape) Algebra: 3x+15° & 2x+25°",
      angleMode: 4,
      variant: 1,
      relationType: 2,
      p1: "3x + 15",
      p2: "2x + 25",
    ),
  ];

  static double _degToRad(double d) => d * math.pi / 180.0;

  static String fmt(double v, {int maxDec = 2}) {
    if (v.abs() < 1e-9) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    String s = v.toStringAsFixed(maxDec);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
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
    final RegExp symReg = RegExp(r'(°|→|∠|⊥|∥|½|−|×|÷|=|≠|≤|≥)');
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
          case '≤':
            out.write(' \\le ');
            break;
          case '≥':
            out.write(' \\ge ');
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

  static double _parsePos(String raw, String name) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a positive number for $name.');
    }
    final double? v = double.tryParse(s);
    if (v == null || v <= 0) {
      throw FormatException('$name must be a positive number greater than 0.');
    }
    return v;
  }

  /// Parses a linear expression such as `2x + 10`, `3x - 5`, `x`, `45`, or `2(x + 5)`.
  static _LinearExpr _parseLinearExpr(String raw, String slotName) {
    String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll(' ', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter an expression or angle for $slotName.');
    }

    // Expand simple single-level brackets k(ax + b) -> (k*a)x + (k*b)
    final RegExp parenReg = RegExp(r'^([+-]?\d*\.?\d*)\(([^()]+)\)$');
    final Match? pm = parenReg.firstMatch(s);
    if (pm != null) {
      final String kStr = pm.group(1)!;
      final double k = (kStr.isEmpty || kStr == '+')
          ? 1.0
          : (kStr == '-' ? -1.0 : double.tryParse(kStr) ?? 1.0);
      final _LinearExpr inner = _parseLinearExpr(pm.group(2)!, slotName);
      return _LinearExpr(
        coeff: inner.coeff * k,
        constant: inner.constant * k,
        varName: inner.varName,
        displayRaw: raw.trim(),
      );
    }

    // Strip outer wrapping parentheses like (2x + 10)
    if (s.startsWith('(') && s.endsWith(')')) {
      s = s.substring(1, s.length - 1);
    }

    // Tokenize into signed terms (+2x, -5, +x, 30)
    final RegExp termReg = RegExp(r'[+-]?[^+-]+');
    final List<String> tokens = termReg
        .allMatches(s)
        .map((m) => m.group(0)!)
        .where((t) => t.isNotEmpty)
        .toList();

    if (tokens.isEmpty) {
      throw FormatException('Could not read "$raw" in $slotName.');
    }

    double coeff = 0.0;
    double constant = 0.0;
    String? varName;

    for (final String tok in tokens) {
      final RegExp varMatch = RegExp(r'^([+-]?\d*\.?\d*)([a-zA-Z])$');
      final Match? vm = varMatch.firstMatch(tok);
      if (vm != null) {
        final String numPart = vm.group(1)!;
        final String letter = vm.group(2)!;
        if (varName != null && varName != letter) {
          throw FormatException(
            'Use only ONE variable letter per problem (found both "$varName" and "$letter").',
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
            throw FormatException('Invalid coefficient in "$tok" ($slotName).');
          }
          coeff += c;
        }
      } else {
        final double? c = double.tryParse(tok);
        if (c == null) {
          throw FormatException(
            'Invalid term "$tok" in $slotName. Use simple linear terms like 2x + 10 or 45.',
          );
        }
        constant += c;
      }
    }

    return _LinearExpr(
      coeff: coeff,
      constant: constant,
      varName: varName,
      displayRaw: raw.trim(),
    );
  }

  static List<String> _buildProtocol(
      String headerTex,
      List<AngleTheoremStep> steps,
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
  static AngleTheoremResult solve({
    required int angleMode,
    int variant = 0,
    int relationType = 0,
    required String p1Raw,
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
  }) {
    try {
      switch (angleMode) {
        case 0:
          return _solveAngleClassifier(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 1:
          return _solveStraightLine(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
          );
        case 2:
          return _solveAnglesAtPoint(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            p4Raw: p4Raw,
          );
        case 3:
          return _solveVerticallyOpposite(
            variant: variant,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 4:
          return _solveParallelTransversal(
            variant: variant,
            relationType: relationType,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        default:
          return AngleTheoremResult.error(
            angleMode: angleMode,
            variant: variant,
            message: 'Unknown angle mode.',
          );
      }
    } catch (e) {
      return AngleTheoremResult.error(
        angleMode: angleMode,
        variant: variant,
        message: e is FormatException
            ? e.message
            : 'Please check your angle inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: ANGLE CLASSIFIER & REVOLUTION EXPLORER
  // ===========================================================================
  static AngleTheoremResult _solveAngleClassifier({
    required int variant,
    required String p1Raw,
    required String p2Raw,
  }) {
    final bool isFraction = variant == 1;
    late double theta;
    String revFracTex = '';
    final List<AngleTheoremStep> steps = [];
    int stepNo = 1;

    if (isFraction) {
      final double numVal = _parsePos(p1Raw, 'Numerator of Revolution');
      final double denVal = _parsePos(p2Raw, 'Denominator of Revolution');
      theta = (numVal / denVal) * 360.0;
      if (theta > 360.0 + 1e-6) {
        throw const FormatException(
          'Fraction of a revolution cannot exceed 1 full turn (360°). Ensure Numerator ≤ Denominator.',
        );
      }
      revFracTex = '\\frac{${fmt(numVal)}}{${fmt(denVal)}}';
      steps.add(
        AngleTheoremStep(
          stepNumber: stepNo++,
          ruleUsed: 'Full Revolution = 360°',
          title: 'Step 1: Convert Fraction of a Revolution ($revFracTex) Into Degrees!',
          description:
          '• One complete turn (full revolution) around a point equals **\$360^\\circ\$** (which is **\$4 \\times 90^\\circ\$** right angles).\n'
              '• Multiply the fraction by **\$360^\\circ\$**: **\$$revFracTex \\times 360^\\circ = ${fmt(theta)}^\\circ\$**!',
          mathLinesLaTeX: [
            '\\theta = $revFracTex \\times 360^\\circ = \\mathbf{${fmt(theta)}^\\circ}',
          ],
          isRuleRecall: true,
        ),
      );
    } else {
      theta = _parsePos(p1Raw, 'Angle θ (°)');
      if (theta > 360.0 + 1e-6) {
        throw const FormatException(
          'Please enter an angle strictly greater than 0° and at most 360°.',
        );
      }
      steps.add(
        AngleTheoremStep(
          stepNumber: stepNo++,
          ruleUsed: 'Angle Classification Benchmarks',
          title: 'Step 1: Recall the 6 Angle Benchmarks (\$0^\\circ, 90^\\circ, 180^\\circ, 360^\\circ\$)',
          description:
          '• **Acute:** Less than **\$90^\\circ\$** (\$0^\\circ < \\theta < 90^\\circ\$)\n'
              '• **Right:** Exactly **\$90^\\circ\$** (quarter of a revolution)\n'
              '• **Obtuse:** Between **\$90^\\circ\$** and **\$180^\\circ\$** (\$90^\\circ < \\theta < 180^\\circ\$)\n'
              '• **Straight:** Exactly **\$180^\\circ\$** (two right angles)\n'
              '• **Reflex:** Between **\$180^\\circ\$** and **\$360^\\circ\$** (\$180^\\circ < \\theta < 360^\\circ\$)\n'
              '• **Full Revolution:** Exactly **\$360^\\circ\$** (four right angles)',
          mathLinesLaTeX: ['\\text{Given Angle: } \\theta = \\mathbf{${fmt(theta)}^\\circ}'],
          isRuleRecall: true,
        ),
      );
    }

    // Exact classification
    late String angleType;
    late String rangeTex;
    late String typeDesc;
    if ((theta - 90.0).abs() < 1e-6) {
      angleType = 'Right Angle';
      rangeTex = '\\theta = 90^\\circ \\; (\\frac{1}{4}\\text{ revolution})';
      typeDesc = 'Because **\$\\theta = 90^\\circ\$** exactly, the two rays are perpendicular (a quarter turn) — marked with a crisp **square corner**!';
    } else if (theta < 90.0) {
      angleType = 'Acute Angle';
      rangeTex = '0^\\circ < ${fmt(theta)}^\\circ < 90^\\circ';
      typeDesc = 'Because **\$${fmt(theta)}^\\circ\$** is strictly less than **\$90^\\circ\$**, it is sharper than a square corner — an **Acute Angle**!';
    } else if ((theta - 180.0).abs() < 1e-6) {
      angleType = 'Straight Angle';
      rangeTex = '\\theta = 180^\\circ = 2 \\times 90^\\circ';
      typeDesc = 'Because **\$\\theta = 180^\\circ\$** exactly, the two rays point in exact opposite directions forming a **Straight Line** (two right angles)!';
    } else if (theta < 180.0) {
      angleType = 'Obtuse Angle';
      rangeTex = '90^\\circ < ${fmt(theta)}^\\circ < 180^\\circ';
      typeDesc = 'Because **\$${fmt(theta)}^\\circ\$** is wider than **\$90^\\circ\$** but smaller than a flat **\$180^\\circ\$** straight line, it is an **Obtuse Angle**!';
    } else if ((theta - 360.0).abs() < 1e-6) {
      angleType = 'Full Revolution';
      rangeTex = '\\theta = 360^\\circ = 4 \\times 90^\\circ';
      typeDesc = 'Because **\$\\theta = 360^\\circ\$** exactly, the ray has rotated all the way around back to its starting position — **4 right angles**!';
    } else {
      angleType = 'Reflex Angle';
      rangeTex = '180^\\circ < ${fmt(theta)}^\\circ < 360^\\circ';
      typeDesc = 'Because **\$${fmt(theta)}^\\circ\$** sweeps PAST a **\$180^\\circ\$** straight line (but stops before **\$360^\\circ\$**), it is a **Reflex Angle**!';
    }

    // Build diagram geometry
    const double armLen = 3.8;
    final double rad = _degToRad(theta);
    final double bx = armLen * math.cos(rad);
    final double by = armLen * math.sin(rad);

    final List<AngleGeomPoint> pts = [
      const AngleGeomPoint(x: 0, y: 0, label: 'O', stepIndex: 2, labelDx: -14, labelDy: 14, isVertexHighlight: true),
      const AngleGeomPoint(x: armLen, y: 0, label: 'A', stepIndex: 2, labelDx: 14, labelDy: 4),
      AngleGeomPoint(x: bx, y: by, label: 'B', stepIndex: 2, labelDx: bx >= 0 ? 12 : -14, labelDy: by >= 0 ? -12 : 14),
    ];

    final List<AngleGeomLine> lines = [
      const AngleGeomLine(x1: 0, y1: 0, x2: armLen, y2: 0, stepIndex: 2, role: AngleLayerRole.baseLine, arrowEnd: true),
      AngleGeomLine(x1: 0, y1: 0, x2: bx, y2: by, stepIndex: 2, role: AngleLayerRole.baseLine, arrowEnd: true),
    ];

    final List<AngleGeomArc> arcs = [];
    final List<AngleGeomRightAngle> rAngles = [];

    if ((theta - 90.0).abs() < 1e-6) {
      rAngles.add(const AngleGeomRightAngle(vx: 0, vy: 0, angle1Rad: 0, angle2Rad: math.pi / 2, sizeWorld: 0.65, stepIndex: 2));
      arcs.add(AngleGeomArc(
        cx: 0,
        cy: 0,
        radius: 1.25,
        startAngleRad: 0,
        sweepAngleRad: math.pi / 2,
        stepIndex: 2,
        role: AngleLayerRole.targetAngle,
        label: '90° (Right)',
        activeOnSteps: const [2, 3],
      ));
    } else {
      arcs.add(AngleGeomArc(
        cx: 0,
        cy: 0,
        radius: theta > 180 ? 1.15 : 1.35,
        startAngleRad: 0,
        sweepAngleRad: rad,
        stepIndex: 2,
        role: AngleLayerRole.targetAngle,
        label: '${fmt(theta)}°',
        labelRadiusOffset: 0.65,
        activeOnSteps: const [2, 3],
      ));
    }

    steps.add(
      AngleTheoremStep(
        stepNumber: stepNo++,
        ruleUsed: 'Geometric Rotation Diagram',
        title: 'Step 2: Draw Initial Ray \$\\overrightarrow{OA}\$ & Rotate Counter-Clockwise Through \$${fmt(theta)}^\\circ\$ to \$\\overrightarrow{OB}\$',
        description:
        '• Start along horizontal ray **\$\\overrightarrow{OA}\$** at **\$0^\\circ\$**, keep vertex **\$O\$** fixed, and open counter-clockwise through **\$${fmt(theta)}^\\circ\$** to ray **\$\\overrightarrow{OB}\$**.',
        mathLinesLaTeX: ['\\angle AOB = \\mathbf{${fmt(theta)}^\\circ}'],
      ),
    );

    steps.add(
      AngleTheoremStep(
        stepNumber: stepNo++,
        ruleUsed: 'Classification Verdict',
        title: 'Step 3: Classify \$${fmt(theta)}^\\circ\$ → **$angleType**!',
        description: '• $typeDesc',
        mathLinesLaTeX: ['$rangeTex \\implies \\mathbf{\\text{$angleType}}'],
      ),
    );

    // Step 4: Partner angles (Complement, Supplement, Reflex Partner) + dotted reference lines
    final List<String> partnerBullets = [];
    final List<String> partnerMath = [];
    final Map<String, String> answers = {
      'Angle Type': '\\mathbf{\\text{$angleType}}',
      'Exact Size': '\\mathbf{${fmt(theta)}^\\circ}',
    };

    if (theta < 90.0) {
      final double comp = 90.0 - theta;
      lines.add(const AngleGeomLine(x1: 0, y1: 0, x2: 0, y2: armLen * 0.9, stepIndex: 4, role: AngleLayerRole.guideline, isDashed: true, arrowEnd: true, midLabel: '90° Ref'));
      arcs.add(AngleGeomArc(
        cx: 0,
        cy: 0,
        radius: 1.85,
        startAngleRad: rad,
        sweepAngleRad: math.pi / 2 - rad,
        stepIndex: 4,
        role: AngleLayerRole.highlightShape,
        fillSector: false,
        label: 'Comp ${fmt(comp)}°',
        activeOnSteps: const [4],
      ));
      partnerBullets.add('• **Complementary Partner (adds to \$90^\\circ\$):** **\$90^\\circ - ${fmt(theta)}^\\circ = ${fmt(comp)}^\\circ\$**');
      partnerMath.add('\\text{Complement} = 90^\\circ - ${fmt(theta)}^\\circ = \\mathbf{${fmt(comp)}^\\circ}');
      answers['Complement (90° − θ)'] = '\\mathbf{${fmt(comp)}^\\circ}';
    }
    if (theta < 180.0) {
      final double supp = 180.0 - theta;
      lines.add(const AngleGeomLine(x1: 0, y1: 0, x2: -armLen * 0.9, y2: 0, stepIndex: 4, role: AngleLayerRole.guideline, isDashed: true, arrowEnd: true, midLabel: '180° Ref'));
      partnerBullets.add('• **Supplementary Partner (adds to \$180^\\circ\$):** **\$180^\\circ - ${fmt(theta)}^\\circ = ${fmt(supp)}^\\circ\$**');
      partnerMath.add('\\text{Supplement} = 180^\\circ - ${fmt(theta)}^\\circ = \\mathbf{${fmt(supp)}^\\circ}');
      answers['Supplement (180° − θ)'] = '\\mathbf{${fmt(supp)}^\\circ}';
    }
    if (theta < 360.0) {
      final double refPartner = 360.0 - theta;
      partnerBullets.add('• **Full-Turn Partner (adds to \$360^\\circ\$):** **\$360^\\circ - ${fmt(theta)}^\\circ = ${fmt(refPartner)}^\\circ\$**');
      partnerMath.add('\\text{360° Partner} = 360^\\circ - ${fmt(theta)}^\\circ = \\mathbf{${fmt(refPartner)}^\\circ}');
      if (theta >= 180.0) {
        answers['Inner Angle (360° − θ)'] = '\\mathbf{${fmt(refPartner)}^\\circ}';
      }
    } else {
      partnerBullets.add('• **Four Right Angles Check:** **\$4 \\times 90^\\circ = 360^\\circ\$** (1 full turn!).');
      partnerMath.add('360^\\circ = 4 \\times 90^\\circ \\; (\\text{4 Right Angles})');
      answers['Right Angles'] = '4 \\times 90^\\circ = 360^\\circ';
    }

    steps.add(
      AngleTheoremStep(
        stepNumber: stepNo++,
        ruleUsed: 'Partner Angle Relations',
        title: 'Step 4: Find Complementary, Supplementary & Full-Turn Partner Angles!',
        description: partnerBullets.join('\n'),
        mathLinesLaTeX: partnerMath,
      ),
    );

    final String headerTex = '\\textbf{Angle Classification: } \\angle AOB = ${fmt(theta)}^\\circ';
    return AngleTheoremResult(
      angleMode: 0,
      variant: variant,
      ruleRecallTitle: 'Angle Classification & Turn Facts',
      ruleRecallBody:
      'An angle measures the amount of turn between two rays diverging from the same vertex **\$O\$**: **Acute (\$<90^\\circ\$)**, **Right (\$90^\\circ\$)**, **Obtuse (\$90^\\circ\\text{–}180^\\circ\$)**, **Straight (\$180^\\circ\$)**, **Reflex (\$180^\\circ\\text{–}360^\\circ\$)**, and **Full Turn (\$360^\\circ\$)**.',
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(headerTex, steps, partnerMath),
      steps: steps,
      canvasData: AngleCanvasData(
        totalSteps: steps.length,
        points: pts,
        lines: lines,
        arcs: arcs,
        rightAngles: rAngles,
        headerLaTeX: headerTex,
        subHeaderLaTeX: '$rangeTex \\implies \\mathbf{\\text{$angleType}}',
        card1Title: 'Angle Size',
        card1LaTeX: '\\mathbf{${fmt(theta)}^\\circ}',
        card2Title: 'Classification',
        card2LaTeX: '\\mathbf{\\text{$angleType}}',
        card3Title: theta < 180 ? 'Supplement' : '360° Partner',
        card3LaTeX: theta < 180
            ? '${fmt(180 - theta)}^\\circ'
            : '${fmt(360 - theta)}^\\circ',
        bottomSummaryLaTeX: '${fmt(theta)}^\\circ \\text{ is a(n) } \\mathbf{\\text{$angleType}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: ANGLES ON A STRAIGHT LINE (SUM = 180°)
  // ===========================================================================
  static AngleTheoremResult _solveStraightLine({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
  }) {
    final List<AngleGeomPoint> pts = [];
    final List<AngleGeomLine> lines = [];
    final List<AngleGeomArc> arcs = [];
    final List<AngleGeomRightAngle> rAngles = [];
    final List<AngleTheoremStep> steps = [];

    const double lineHalf = 4.0;
    const double rayLen = 3.6;

    if (variant == 0) {
      // Numeric Missing Angle on a Straight Line
      final List<double> known = [_parsePos(p1Raw, 'First Known Angle')];
      if (p2Raw.trim().isNotEmpty) known.add(_parsePos(p2Raw, 'Second Known Angle'));
      if (p3Raw.trim().isNotEmpty) known.add(_parsePos(p3Raw, 'Third Known Angle'));

      final double knownSum = known.fold(0.0, (a, b) => a + b);
      if (knownSum >= 180.0 - 1e-6) {
        throw FormatException(
          'Impossible Straight Line! The known angles already sum to ${fmt(knownSum)}° (≥ 180°). Angles on a straight line must add up to exactly 180°.',
        );
      }
      final double unknownX = 180.0 - knownSum;
      final List<double> allAngles = [...known, unknownX];

      // Step 1: Rule recall + draw straight line AOB
      lines.add(const AngleGeomLine(
        x1: -lineHalf,
        y1: 0,
        x2: lineHalf,
        y2: 0,
        stepIndex: 1,
        role: AngleLayerRole.baseLine,
        arrowStart: true,
        arrowEnd: true,
      ));
      pts.add(const AngleGeomPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: 0, labelDy: 16, isVertexHighlight: true));
      pts.add(const AngleGeomPoint(x: -lineHalf, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14));
      pts.add(const AngleGeomPoint(x: lineHalf, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14));

      final String knownEq = known.map((a) => '${fmt(a)}^\\circ').join(' + ');
      steps.add(
        AngleTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Straight Line Theorem (180°)',
          title: 'Step 1: State the Straight-Line Theorem & Write the Full Equation',
          description:
          '• **Golden Rule:** The sum of adjacent angles standing on a **straight line** is **ALWAYS \$180^\\circ\$** (two right angles: \$2 \\times 90^\\circ\$).\n'
              '• Add every angle along line **\$AOB\$** (including unknown **\$x\$**) and set the total equal to **\$180^\\circ\$**!',
          mathLinesLaTeX: ['$knownEq + x = 180^\\circ \\quad (\\text{Angles on a straight line})'],
          isRuleRecall: true,
        ),
      );

      // Draw all rays & sectors!
      double cumDeg = 0.0;
      for (int i = 0; i < allAngles.length; i++) {
        final double deg = allAngles[i];
        final bool isTarget = i == allAngles.length - 1;
        final double startRad = _degToRad(cumDeg);
        final double sweepRad = _degToRad(deg);

        if (i < allAngles.length - 1) {
          final double endRad = _degToRad(cumDeg + deg);
          lines.add(AngleGeomLine(
            x1: 0,
            y1: 0,
            x2: rayLen * math.cos(endRad),
            y2: rayLen * math.sin(endRad),
            stepIndex: 2,
            role: AngleLayerRole.baseLine,
            arrowEnd: true,
          ));
        }

        arcs.add(AngleGeomArc(
          cx: 0,
          cy: 0,
          radius: isTarget ? 1.55 : 1.25 + (i % 2) * 0.25,
          startAngleRad: startRad,
          sweepAngleRad: sweepRad,
          stepIndex: isTarget ? 3 : 2,
          role: isTarget ? AngleLayerRole.targetAngle : AngleLayerRole.baseLine,
          label: isTarget ? 'x = ${fmt(unknownX)}°' : '${fmt(deg)}°',
          labelRadiusOffset: 0.65,
          activeOnSteps: isTarget ? const [3, 4] : const [2],
        ));
        cumDeg += deg;
      }

      steps.add(
        AngleTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Combine Known Angles',
          title: known.length > 1
              ? 'Step 2: Add All Known Angles Together First'
              : 'Step 2: Identify the Known Angle on the Straight Line',
          description: known.length > 1
              ? '• Add the **${known.length} known angles** carefully before subtracting: **\$$knownEq = ${fmt(knownSum)}^\\circ\$**.'
              : '• The single known angle on straight line **\$AOB\$** is **\$${fmt(knownSum)}^\\circ\$**.',
          mathLinesLaTeX: [
            if (known.length > 1) '$knownEq = \\mathbf{${fmt(knownSum)}^\\circ}',
            '${fmt(knownSum)}^\\circ + x = 180^\\circ',
          ],
        ),
      );

      steps.add(
        AngleTheoremStep(
          stepNumber: 3,
          ruleUsed: 'Isolate Unknown x',
          title: 'Step 3: Subtract \$${fmt(knownSum)}^\\circ\$ From Both Sides to Find \$x\$!',
          description:
          '• Subtract **\$${fmt(knownSum)}^\\circ\$** from both sides so **\$x\$** stands completely alone on the left:\n'
              '• **\$x = 180^\\circ - ${fmt(knownSum)}^\\circ = ${fmt(unknownX)}^\\circ\$**!',
          mathLinesLaTeX: [
            'x = 180^\\circ - ${fmt(knownSum)}^\\circ',
            '\\therefore \\; \\mathbf{x = ${fmt(unknownX)}^\\circ}',
          ],
        ),
      );

      steps.add(
        AngleTheoremStep(
          stepNumber: 4,
          ruleUsed: '180° Verification Check',
          title: 'Step 4: Double-Check by Adding ALL Angles Back Together!',
          description:
          '• Substitute **\$x = ${fmt(unknownX)}^\\circ\$** back into the straight line: **\$$knownEq + ${fmt(unknownX)}^\\circ = 180^\\circ\$** ✓ — 100% verified!',
          mathLinesLaTeX: ['$knownEq + ${fmt(unknownX)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark'],
        ),
      );

      final String hTex = '\\textbf{Angles on a Straight Line: } $knownEq + x = 180^\\circ';
      return AngleTheoremResult(
        angleMode: 1,
        variant: 0,
        ruleRecallTitle: 'Theorem: Angles on a Straight Line = 180°',
        ruleRecallBody:
        'Adjacent angles that sit together on a straight line ALWAYS add up to **\$180^\\circ\$** (two right angles). Never guess — add the known angles first, then subtract from **\$180^\\circ\$**!',
        finalAnswersLaTeX: {
          'Missing Angle x': '\\mathbf{${fmt(unknownX)}^\\circ}',
          'Sum of Known Angles': '${fmt(knownSum)}^\\circ',
          'Verification Check': '${fmt(knownSum)}^\\circ + ${fmt(unknownX)}^\\circ = 180^\\circ \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\mathbf{x = ${fmt(unknownX)}^\\circ} \\quad (\\text{Check: } ${fmt(knownSum)}^\\circ + ${fmt(unknownX)}^\\circ = 180^\\circ \\; \\checkmark)',
        ]),
        steps: steps,
        canvasData: AngleCanvasData(
          totalSteps: steps.length,
          points: pts,
          lines: lines,
          arcs: arcs,
          rightAngles: rAngles,
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Sum of angles on a straight line} = 180^\\circ',
          card1Title: 'Known Sum',
          card1LaTeX: '${fmt(knownSum)}^\\circ',
          card2Title: 'Missing x',
          card2LaTeX: '\\mathbf{${fmt(unknownX)}^\\circ}',
          card3Title: 'Total Check',
          card3LaTeX: '180^\\circ \\; \\checkmark',
          bottomSummaryLaTeX: 'x = 180^\\circ - ${fmt(knownSum)}^\\circ = \\mathbf{${fmt(unknownX)}^\\circ}',
        ),
      );
    } else {
      // Variant 1: Algebraic Expressions Summing to 180°
      final List<String> rawInputs = [p1Raw, p2Raw, p3Raw]
          .where((e) => e.trim().isNotEmpty)
          .toList();
      if (rawInputs.length < 2) {
        throw const FormatException(
          'Please enter at least 2 angle expressions on the straight line (e.g. 2x + 10 and 3x - 5).',
        );
      }

      final List<_LinearExpr> exprs = [
        for (int i = 0; i < rawInputs.length; i++)
          _parseLinearExpr(rawInputs[i], 'Angle ${i + 1}'),
      ];
      return _solveLinearSumEquation(
        angleMode: 1,
        variant: 1,
        targetSum: 180.0,
        ruleName: 'Angles on a Straight Line = 180°',
        ruleBody:
        'When angles on a straight line are written with algebra (like **\$2x + 10^\\circ\$**), add ALL expressions to **\$180^\\circ\$**, group like terms carefully, solve for the letter, and ALWAYS substitute back to verify every single angle!',
        exprs: exprs,
        isStraightLine: true,
      );
    }
  }

  // ===========================================================================
  // MODE 2: ANGLES AT A POINT (SUM = 360°)
  // ===========================================================================
  static AngleTheoremResult _solveAnglesAtPoint({
    required int variant,
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String p4Raw,
  }) {
    final List<AngleGeomPoint> pts = [];
    final List<AngleGeomLine> lines = [];
    final List<AngleGeomArc> arcs = [];
    final List<AngleTheoremStep> steps = [];
    const double rayLen = 3.6;

    if (variant == 0) {
      // Numeric Missing Angle at a Point
      final List<String> raws = [p1Raw, p2Raw, p3Raw, p4Raw]
          .where((s) => s.trim().isNotEmpty)
          .toList();
      if (raws.length < 2) {
        throw const FormatException(
          'Please enter at least 2 known angles around the point (e.g. 110, 85, 95).',
        );
      }
      final List<double> known = [
        for (int i = 0; i < raws.length; i++)
          _parsePos(raws[i], 'Angle ${i + 1}'),
      ];
      final double knownSum = known.fold(0.0, (a, b) => a + b);
      if (knownSum >= 360.0 - 1e-6) {
        throw FormatException(
          'Impossible Angles at a Point! The known angles already sum to ${fmt(knownSum)}° (≥ 360°).',
        );
      }
      final double missing = 360.0 - knownSum;
      final List<double> allAngles = [...known, missing];
      final String knownEq = known.map((a) => '${fmt(a)}^\\circ').join(' + ');

      pts.add(const AngleGeomPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: 0, labelDy: -16, isVertexHighlight: true));

      double cumDeg = 0.0;
      for (int i = 0; i < allAngles.length; i++) {
        final double deg = allAngles[i];
        final bool isTarget = i == allAngles.length - 1;
        final double startRad = _degToRad(cumDeg);
        lines.add(AngleGeomLine(
          x1: 0,
          y1: 0,
          x2: rayLen * math.cos(startRad),
          y2: rayLen * math.sin(startRad),
          stepIndex: 1,
          role: AngleLayerRole.baseLine,
          arrowEnd: true,
        ));
        arcs.add(AngleGeomArc(
          cx: 0,
          cy: 0,
          radius: isTarget ? 1.55 : 1.2 + (i % 2) * 0.25,
          startAngleRad: startRad,
          sweepAngleRad: _degToRad(deg),
          stepIndex: isTarget ? 3 : 2,
          role: isTarget ? AngleLayerRole.targetAngle : AngleLayerRole.baseLine,
          label: isTarget ? 'd = ${fmt(missing)}°' : '${fmt(deg)}°',
          labelRadiusOffset: 0.65,
          activeOnSteps: isTarget ? const [3, 4] : const [2],
        ));
        cumDeg += deg;
      }

      steps.add(
        AngleTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Angles at a Point Theorem (360°)',
          title: 'Step 1: State the Angles-at-a-Point Theorem (\$4 \\times 90^\\circ = 360^\\circ\$)',
          description:
          '• **Golden Rule:** All angles meeting completely around a single point **\$O\$** add up to **\$360^\\circ\$** (four right angles).\n'
              '• Set up the complete equation with unknown angle **\$d\$**!',
          mathLinesLaTeX: ['$knownEq + d = 360^\\circ \\quad (\\text{Angles at a point})'],
          isRuleRecall: true,
        ),
      );
      steps.add(
        AngleTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Sum Known Angles',
          title: 'Step 2: Add All Known Angles Around Point \$O\$',
          description: '• Combine the known angles carefully: **\$$knownEq = ${fmt(knownSum)}^\\circ\$**.',
          mathLinesLaTeX: [
            '$knownEq = \\mathbf{${fmt(knownSum)}^\\circ}',
            '${fmt(knownSum)}^\\circ + d = 360^\\circ',
          ],
        ),
      );
      steps.add(
        AngleTheoremStep(
          stepNumber: 3,
          ruleUsed: 'Isolate Missing Angle',
          title: 'Step 3: Subtract \$${fmt(knownSum)}^\\circ\$ From \$360^\\circ\$ to Find \$d\$!',
          description: '• Subtract **\$${fmt(knownSum)}^\\circ\$** from both sides to isolate **\$d\$**: **\$d = 360^\\circ - ${fmt(knownSum)}^\\circ = ${fmt(missing)}^\\circ\$**!',
          mathLinesLaTeX: [
            'd = 360^\\circ - ${fmt(knownSum)}^\\circ = \\mathbf{${fmt(missing)}^\\circ}',
          ],
        ),
      );
      steps.add(
        AngleTheoremStep(
          stepNumber: 4,
          ruleUsed: '360° Verification Check',
          title: 'Step 4: Verify Full-Turn Total Equals \$360^\\circ\$!',
          description: '• Check: **\$$knownEq + ${fmt(missing)}^\\circ = 360^\\circ\$** ✓ — exact full revolution!',
          mathLinesLaTeX: ['$knownEq + ${fmt(missing)}^\\circ = \\mathbf{360^\\circ} \\; \\checkmark'],
        ),
      );

      final String hTex = '\\textbf{Angles at a Point: } $knownEq + d = 360^\\circ';
      return AngleTheoremResult(
        angleMode: 2,
        variant: 0,
        ruleRecallTitle: 'Theorem: Angles at a Point = 360° (4 Right Angles)',
        ruleRecallBody:
        'The sum of all angles radiating completely around a single point **\$O\$** is ALWAYS **\$360^\\circ = 4 \\times 90^\\circ\$**.',
        finalAnswersLaTeX: {
          'Missing Angle d': '\\mathbf{${fmt(missing)}^\\circ}',
          'Sum of Known Angles': '${fmt(knownSum)}^\\circ',
          'Full-Turn Check': '${fmt(knownSum)}^\\circ + ${fmt(missing)}^\\circ = 360^\\circ \\; \\checkmark',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\mathbf{d = ${fmt(missing)}^\\circ} \\quad (\\text{Check: } 360^\\circ \\; \\checkmark)',
        ]),
        steps: steps,
        canvasData: AngleCanvasData(
          totalSteps: steps.length,
          points: pts,
          lines: lines,
          arcs: arcs,
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\text{Sum of angles at a point} = 4 \\times 90^\\circ = 360^\\circ',
          card1Title: 'Known Sum',
          card1LaTeX: '${fmt(knownSum)}^\\circ',
          card2Title: 'Missing d',
          card2LaTeX: '\\mathbf{${fmt(missing)}^\\circ}',
          card3Title: 'Total Check',
          card3LaTeX: '360^\\circ \\; \\checkmark',
          bottomSummaryLaTeX: 'd = 360^\\circ - ${fmt(knownSum)}^\\circ = \\mathbf{${fmt(missing)}^\\circ}',
        ),
      );
    } else {
      // Variant 1: Algebraic Expressions Around a Point (= 360°)
      final List<String> rawInputs = [p1Raw, p2Raw, p3Raw, p4Raw]
          .where((e) => e.trim().isNotEmpty)
          .toList();
      if (rawInputs.length < 2) {
        throw const FormatException(
          'Please enter at least 2 algebraic angle expressions around the point.',
        );
      }
      final List<_LinearExpr> exprs = [
        for (int i = 0; i < rawInputs.length; i++)
          _parseLinearExpr(rawInputs[i], 'Angle ${i + 1}'),
      ];
      return _solveLinearSumEquation(
        angleMode: 2,
        variant: 1,
        targetSum: 360.0,
        ruleName: 'Angles at a Point = 360°',
        ruleBody:
        'Add ALL algebraic expressions around point **\$O\$** equal to **\$360^\\circ\$**, group variable terms and constant numbers separately, solve for the unknown letter, and substitute back to get every single angle!',
        exprs: exprs,
        isStraightLine: false,
      );
    }
  }

  /// Shared zero-skipped-step linear sum solver for Straight Line (180°) & Point (360°).
  static AngleTheoremResult _solveLinearSumEquation({
    required int angleMode,
    required int variant,
    required double targetSum,
    required String ruleName,
    required String ruleBody,
    required List<_LinearExpr> exprs,
    required bool isStraightLine,
  }) {
    String? vLetter;
    for (final e in exprs) {
      if (e.varName != null) {
        if (vLetter != null && vLetter != e.varName) {
          throw FormatException(
            'Use only one unknown letter across all angles (found "$vLetter" and "${e.varName}").',
          );
        }
        vLetter = e.varName;
      }
    }
    final String v = vLetter ?? 'x';

    final double totalCoeff = exprs.fold(0.0, (s, e) => s + e.coeff);
    final double totalConst = exprs.fold(0.0, (s, e) => s + e.constant);
    if (totalCoeff.abs() < 1e-9) {
      throw FormatException(
        'No unknown variable found (total coefficient of $v is 0). Include a variable like 2x + 10!',
      );
    }

    final double rhs = targetSum - totalConst;
    final double solX = rhs / totalCoeff;
    final List<double> evals = exprs.map((e) => e.evaluate(solX)).toList();

    for (int i = 0; i < evals.length; i++) {
      if (evals[i] <= 1e-6) {
        throw FormatException(
          'Solving gives $v = ${fmt(solX)}°, which makes Angle ${i + 1} = ${fmt(evals[i])}° (≤ 0°). Please check your expressions!',
        );
      }
    }

    // Build zero-skipped-step narrative
    final List<AngleTheoremStep> steps = [];
    final String eqRaw = exprs.map((e) => '(${e.toLaTeX(v)})^\\circ').join(' + ');
    final String varGroup = exprs
        .where((e) => e.coeff.abs() > 1e-9)
        .map((e) => e.coeff == 1 ? v : (e.coeff == -1 ? '-$v' : '${fmt(e.coeff)}$v'))
        .join(' + ')
        .replaceAll('+ -', '- ');
    final List<double> constTerms =
    exprs.where((e) => e.constant.abs() > 1e-9).map((e) => e.constant).toList();
    final String constGroup = constTerms.isEmpty
        ? '0'
        : constTerms
        .asMap()
        .entries
        .map((entry) => entry.key == 0
        ? fmt(entry.value)
        : (entry.value >= 0 ? '+ ${fmt(entry.value)}' : '- ${fmt(entry.value.abs())}'))
        .join(' ');

    final String groupedLeft = totalConst.abs() < 1e-9
        ? '${fmt(totalCoeff)}$v'
        : (totalConst > 0
        ? '${fmt(totalCoeff)}$v + ${fmt(totalConst)}^\\circ'
        : '${fmt(totalCoeff)}$v - ${fmt(totalConst.abs())}^\\circ');

    steps.add(
      AngleTheoremStep(
        stepNumber: 1,
        ruleUsed: ruleName,
        title: 'Step 1: Apply $ruleName & Set Up the Full Equation',
        description: '• Add every angle expression and set the sum equal to **\$${fmt(targetSum)}^\\circ\$**.',
        mathLinesLaTeX: ['$eqRaw = ${fmt(targetSum)}^\\circ'],
        isRuleRecall: true,
      ),
    );

    steps.add(
      AngleTheoremStep(
        stepNumber: 2,
        ruleUsed: 'Collect Like Terms',
        title: 'Step 2: Group All \$$v\$-Terms Together & All Constant Numbers Together!',
        description:
        '• Put the **\$$v\$-terms** in one group (**\$$varGroup = ${fmt(totalCoeff)}$v\$**) and the **plain numbers** in another group (**\$$constGroup = ${fmt(totalConst)}^\\circ\$**)!',
        mathLinesLaTeX: [
          '($varGroup) + ($constGroup) = ${fmt(targetSum)}^\\circ',
          '$groupedLeft = ${fmt(targetSum)}^\\circ',
        ],
      ),
    );

    if (totalConst.abs() > 1e-9) {
      final String moveOp = totalConst > 0 ? 'Subtract' : 'Add';
      final String rhsExpr = totalConst > 0
          ? '${fmt(targetSum)}^\\circ - ${fmt(totalConst)}^\\circ'
          : '${fmt(targetSum)}^\\circ + ${fmt(totalConst.abs())}^\\circ';
      steps.add(
        AngleTheoremStep(
          stepNumber: 3,
          ruleUsed: 'Move Constant to RHS',
          title: 'Step 3: $moveOp \$${fmt(totalConst.abs())}^\\circ\$ ${totalConst > 0 ? "From" : "To"} Both Sides!',
          description:
          '• Move **\$${fmt(totalConst)}^\\circ\$** to the right-hand side (its sign flips!): **\$${fmt(totalCoeff)}$v = $rhsExpr = ${fmt(rhs)}^\\circ\$**.',
          mathLinesLaTeX: [
            '${fmt(totalCoeff)}$v = $rhsExpr',
            '${fmt(totalCoeff)}$v = \\mathbf{${fmt(rhs)}^\\circ}',
          ],
        ),
      );
    }

    final int divStepNo = steps.length + 1;
    steps.add(
      AngleTheoremStep(
        stepNumber: divStepNo,
        ruleUsed: 'Divide by Coefficient',
        title: 'Step $divStepNo: Divide Both Sides by \$${fmt(totalCoeff)}\$ to Solve for \$$v\$!',
        description:
        '• Divide both sides cleanly by **\$${fmt(totalCoeff)}\$**: **\$$v = \\frac{${fmt(rhs)}^\\circ}{${fmt(totalCoeff)}} = ${fmt(solX)}^\\circ\$**!',
        mathLinesLaTeX: [
          '$v = \\frac{${fmt(rhs)}^\\circ}{${fmt(totalCoeff)}} = \\mathbf{${fmt(solX)}^\\circ}',
        ],
      ),
    );

    final int subStepNo = steps.length + 1;
    final List<String> subLines = [
      for (int i = 0; i < exprs.length; i++)
        '\\text{Angle } ${i + 1}: \\; ${exprs[i].toLaTeX(v)} = \\mathbf{${fmt(evals[i])}^\\circ}',
      '\\text{Check Sum: } ${evals.map((a) => '${fmt(a)}^\\circ').join(' + ')} = \\mathbf{${fmt(targetSum)}^\\circ} \\; \\checkmark',
    ];
    steps.add(
      AngleTheoremStep(
        stepNumber: subStepNo,
        ruleUsed: 'Substitute & Verify',
        title: 'Step $subStepNo: Substitute \$$v = ${fmt(solX)}^\\circ\$ Back Into EVERY Angle & Verify Sum = \$${fmt(targetSum)}^\\circ\$!',
        description:
        '• Never stop at **\$$v\$**! Substitute **\$$v = ${fmt(solX)}^\\circ\$** back into each original expression to unlock every angle size and confirm they sum to **\$${fmt(targetSum)}^\\circ\$** ✓!',
        mathLinesLaTeX: subLines,
      ),
    );

    // Build exact Euclidean diagram
    const double rayLen = 3.6;
    final List<AngleGeomPoint> pts = [
      AngleGeomPoint(
        x: 0,
        y: 0,
        label: 'O',
        stepIndex: 1,
        labelDx: 0,
        labelDy: isStraightLine ? 16 : -16,
        isVertexHighlight: true,
      ),
    ];
    final List<AngleGeomLine> lines = [];
    final List<AngleGeomArc> arcs = [];

    if (isStraightLine) {
      lines.add(const AngleGeomLine(
        x1: -4.0,
        y1: 0,
        x2: 4.0,
        y2: 0,
        stepIndex: 1,
        role: AngleLayerRole.baseLine,
        arrowStart: true,
        arrowEnd: true,
      ));
      pts.add(const AngleGeomPoint(x: -4.0, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 14));
      pts.add(const AngleGeomPoint(x: 4.0, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 14));
    }

    double cumDeg = 0.0;
    for (int i = 0; i < evals.length; i++) {
      final double deg = evals[i];
      final double startRad = _degToRad(cumDeg);
      if (!isStraightLine) {
        lines.add(AngleGeomLine(
          x1: 0,
          y1: 0,
          x2: rayLen * math.cos(startRad),
          y2: rayLen * math.sin(startRad),
          stepIndex: 1,
          role: AngleLayerRole.baseLine,
          arrowEnd: true,
        ));
      } else if (i < evals.length - 1) {
        final double endRad = _degToRad(cumDeg + deg);
        lines.add(AngleGeomLine(
          x1: 0,
          y1: 0,
          x2: rayLen * math.cos(endRad),
          y2: rayLen * math.sin(endRad),
          stepIndex: 1,
          role: AngleLayerRole.baseLine,
          arrowEnd: true,
        ));
      }

      arcs.add(AngleGeomArc(
        cx: 0,
        cy: 0,
        radius: 1.25 + (i % 2) * 0.30,
        startAngleRad: startRad,
        sweepAngleRad: _degToRad(deg),
        stepIndex: 1,
        role: i == evals.length - 1
            ? AngleLayerRole.targetAngle
            : AngleLayerRole.baseLine,
        label: '${exprs[i].displayRaw.replaceAll(" ", "")} = ${fmt(deg)}°',
        labelRadiusOffset: 0.72,
        activeOnSteps: [subStepNo],
      ));
      cumDeg += deg;
    }

    final Map<String, String> answers = {
      'Solved $v': '\\mathbf{$v = ${fmt(solX)}^\\circ}',
      'All Angles': evals.map((a) => '${fmt(a)}^\\circ').join(', \\; '),
      'Total Check': '\\mathbf{${fmt(targetSum)}^\\circ} \\; \\checkmark',
    };

    final String hTex = '\\textbf{$ruleName (Algebra): } $eqRaw = ${fmt(targetSum)}^\\circ';
    return AngleTheoremResult(
      angleMode: angleMode,
      variant: variant,
      ruleRecallTitle: ruleName,
      ruleRecallBody: ruleBody,
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\mathbf{$v = ${fmt(solX)}^\\circ}',
        ...subLines,
      ]),
      steps: steps,
      canvasData: AngleCanvasData(
        totalSteps: steps.length,
        points: pts,
        lines: lines,
        arcs: arcs,
        headerLaTeX: hTex,
        subHeaderLaTeX: '$groupedLeft = ${fmt(targetSum)}^\\circ \\implies $v = ${fmt(solX)}^\\circ',
        card1Title: 'Equation',
        card1LaTeX: '$groupedLeft = ${fmt(targetSum)}^\\circ',
        card2Title: 'Value of $v',
        card2LaTeX: '\\mathbf{${fmt(solX)}^\\circ}',
        card3Title: 'Sum Check',
        card3LaTeX: '${fmt(targetSum)}^\\circ \\; \\checkmark',
        bottomSummaryLaTeX: '$v = \\mathbf{${fmt(solX)}^\\circ} \\implies \\text{Angles: } ${evals.map((a) => '${fmt(a)}^\\circ').join(', \\; ')}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: VERTICALLY OPPOSITE ANGLES (X-SHAPE — Fig. 13.7)
  // ===========================================================================
  static AngleTheoremResult _solveVerticallyOpposite({
    required int variant,
    required String p1Raw,
    required String p2Raw,
  }) {
    final List<AngleTheoremStep> steps = [];
    late double angA;
    String? extraVar;
    double? solVar;
    String expr1Tex = '';
    String expr2Tex = '';

    if (variant == 0) {
      angA = _parsePos(p1Raw, 'Known Angle a (°)');
      if (angA >= 180.0 - 1e-6) {
        throw const FormatException(
          'An angle between two intersecting straight lines must be strictly between 0° and 180°.',
        );
      }

      final double angX = 180.0 - angA;

      steps.add(
        AngleTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Vertically Opposite Angles Theorem',
          title: 'Step 1: Recall Vertically Opposite Angles & Draw the X-Intersection!',
          description:
          '• When two straight lines **\$\\overline{AB}\$** and **\$\\overline{CD}\$** cross at **\$O\$**, the angles directly across from each other (**\$a\$** and **\$b\$**; **\$x\$** and **\$y\$**) are **ALWAYS EQUAL**!',
          mathLinesLaTeX: ['a = b, \\qquad x = y \\quad (\\text{Vertically opposite angles})'],
          isRuleRecall: true,
        ),
      );

      steps.add(
        AngleTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Mini-Proof (Why a = b!)',
          title: 'Step 2: Prove WHY \$a = b\$ Using Straight-Line Supplementary Pairs!',
          description:
          '• Along straight line **\$\\overline{CD}\$**: **\$a + x = 180^\\circ \\implies a = 180^\\circ - x\$**.\n'
              '• Along straight line **\$\\overline{AB}\$**: **\$b + x = 180^\\circ \\implies b = 180^\\circ - x\$**.\n'
              '• Since BOTH **\$a\$** and **\$b\$** equal **\$180^\\circ - x\$**, they MUST be identical: **\$a = b = ${fmt(angA)}^\\circ\$**!',
          mathLinesLaTeX: [
            'a + x = 180^\\circ \\; \\text{and} \\; b + x = 180^\\circ \\implies \\mathbf{b = a = ${fmt(angA)}^\\circ}',
          ],
        ),
      );

      steps.add(
        AngleTheoremStep(
          stepNumber: 3,
          ruleUsed: 'Angles on a Straight Line (180°)',
          title: 'Step 3: Find the Adjacent Pair \$x\$ and \$y\$ via Straight-Line Supplement!',
          description:
          '• Since **\$a\$** and **\$x\$** sit together on straight line **\$\\overline{CD}\$**, they sum to **\$180^\\circ\$**:\n'
              '• **\$x = 180^\\circ - ${fmt(angA)}^\\circ = ${fmt(angX)}^\\circ\$**, and its vertically opposite partner **\$y = x = ${fmt(angX)}^\\circ\$**!',
          mathLinesLaTeX: [
            'x = 180^\\circ - ${fmt(angA)}^\\circ = \\mathbf{${fmt(angX)}^\\circ}',
            'y = x = \\mathbf{${fmt(angX)}^\\circ} \\quad (\\text{Vertically opposite})',
          ],
        ),
      );

      steps.add(
        AngleTheoremStep(
          stepNumber: 4,
          ruleUsed: '360° Full-Turn Verification',
          title: 'Step 4: Verify All 4 Angles Around \$O\$ Sum to \$360^\\circ\$!',
          description:
          '• Add all 4 angles: **\$${fmt(angA)}^\\circ + ${fmt(angX)}^\\circ + ${fmt(angA)}^\\circ + ${fmt(angX)}^\\circ = 360^\\circ\$** ✓!',
          mathLinesLaTeX: [
            'a + x + b + y = ${fmt(angA)}^\\circ + ${fmt(angX)}^\\circ + ${fmt(angA)}^\\circ + ${fmt(angX)}^\\circ = \\mathbf{360^\\circ} \\; \\checkmark',
          ],
        ),
      );
    } else {
      // Variant 1: Algebraic Vertically Opposite Pair (e.g. 3x - 15 and 2x + 25)
      final _LinearExpr e1 = _parseLinearExpr(p1Raw, 'First Opposite Angle');
      final _LinearExpr e2 = _parseLinearExpr(p2Raw, 'Second Opposite Angle');
      if (e1.varName != null && e2.varName != null && e1.varName != e2.varName) {
        throw FormatException('Use the same variable letter in both expressions (found ${e1.varName} and ${e2.varName}).');
      }
      extraVar = e1.varName ?? e2.varName ?? 'x';
      expr1Tex = e1.toLaTeX(extraVar);
      expr2Tex = e2.toLaTeX(extraVar);

      final double diffCoeff = e1.coeff - e2.coeff;
      final double diffConst = e2.constant - e1.constant;
      if (diffCoeff.abs() < 1e-9) {
        throw const FormatException(
          'The variable coefficients are identical on both sides, so the variable cancels out! Please enter two distinct expressions.',
        );
      }
      solVar = diffConst / diffCoeff;
      angA = e1.evaluate(solVar);
      if (angA <= 1e-6 || angA >= 180.0 - 1e-6) {
        throw FormatException(
          'Solving gives $extraVar = ${fmt(solVar)}°, making each angle ${fmt(angA)}° (must be strictly between 0° and 180°).',
        );
      }
      final double angX = 180.0 - angA;

      steps.add(
        AngleTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Vertically Opposite Angles Are Equal',
          title: 'Step 1: Equate Both Vertically Opposite Expressions!',
          description:
          '• Because vertically opposite angles at an X-intersection are **ALWAYS equal**, set the two expressions directly equal to each other!',
          mathLinesLaTeX: ['$expr1Tex = $expr2Tex \\quad (\\text{Vertically opposite angles})'],
          isRuleRecall: true,
        ),
      );

      steps.add(
        AngleTheoremStep(
          stepNumber: 2,
          ruleUsed: 'Collect Like Terms',
          title: 'Step 2: Move \$$extraVar\$-Terms to LHS & Constants to RHS!',
          description:
          '• Subtract **\$${fmt(e2.coeff)}$extraVar\$** from both sides and move **\$${fmt(e1.constant)}\$** to the right side:',
          mathLinesLaTeX: [
            '${fmt(e1.coeff)}$extraVar - ${fmt(e2.coeff)}$extraVar = ${fmt(e2.constant)} - (${fmt(e1.constant)})',
            '${fmt(diffCoeff)}$extraVar = \\mathbf{${fmt(diffConst)}}',
          ],
        ),
      );

      steps.add(
        AngleTheoremStep(
          stepNumber: 3,
          ruleUsed: 'Solve for $extraVar',
          title: 'Step 3: Divide Both Sides by \$${fmt(diffCoeff)}\$ to Find \$$extraVar\$!',
          description:
          '• Dividing gives **\$$extraVar = \\frac{${fmt(diffConst)}}{${fmt(diffCoeff)}} = ${fmt(solVar)}^\\circ\$**!',
          mathLinesLaTeX: [
            '$extraVar = \\frac{${fmt(diffConst)}}{${fmt(diffCoeff)}} = \\mathbf{${fmt(solVar)}^\\circ}',
          ],
        ),
      );

      steps.add(
        AngleTheoremStep(
          stepNumber: 4,
          ruleUsed: 'Substitute & Unlock All 4 Angles',
          title: 'Step 4: Substitute \$$extraVar = ${fmt(solVar)}^\\circ\$ Back & Unlock All 4 X-Angles!',
          description:
          '• Opposite pair: **\$a = $expr1Tex = ${fmt(angA)}^\\circ\$** and **\$b = $expr2Tex = ${fmt(angA)}^\\circ\$** ✓ (exact match!).\n'
              '• Adjacent straight-line pair: **\$x = y = 180^\\circ - ${fmt(angA)}^\\circ = ${fmt(angX)}^\\circ\$**!\n'
              '• Full-turn check: **\$${fmt(angA)}^\\circ + ${fmt(angX)}^\\circ + ${fmt(angA)}^\\circ + ${fmt(angX)}^\\circ = 360^\\circ\$** ✓!',
          mathLinesLaTeX: [
            'a = b = \\mathbf{${fmt(angA)}^\\circ}, \\qquad x = y = 180^\\circ - ${fmt(angA)}^\\circ = \\mathbf{${fmt(angX)}^\\circ}',
          ],
        ),
      );
    }

    // Build exact X-intersection Euclidean scene (Fig. 13.7)
    final double angX = 180.0 - angA;
    final double rad = _degToRad(angA);
    const double len = 3.8;

    final List<AngleGeomLine> lines = [
      const AngleGeomLine(x1: -len, y1: 0, x2: len, y2: 0, stepIndex: 1, role: AngleLayerRole.baseLine, arrowStart: true, arrowEnd: true),
      AngleGeomLine(
        x1: -len * math.cos(rad),
        y1: -len * math.sin(rad),
        x2: len * math.cos(rad),
        y2: len * math.sin(rad),
        stepIndex: 1,
        role: AngleLayerRole.baseLine,
        arrowStart: true,
        arrowEnd: true,
      ),
    ];

    final List<AngleGeomPoint> pts = [
      const AngleGeomPoint(x: 0, y: 0, label: 'O', stepIndex: 1, labelDx: 0, labelDy: -18, isVertexHighlight: true),
      const AngleGeomPoint(x: -len, y: 0, label: 'A', stepIndex: 1, labelDx: -14, labelDy: 6),
      const AngleGeomPoint(x: len, y: 0, label: 'B', stepIndex: 1, labelDx: 14, labelDy: 6),
      AngleGeomPoint(x: len * math.cos(rad), y: len * math.sin(rad), label: 'C', stepIndex: 1, labelDx: 12, labelDy: -10),
      AngleGeomPoint(x: -len * math.cos(rad), y: -len * math.sin(rad), label: 'D', stepIndex: 1, labelDx: -12, labelDy: 14),
    ];

    final List<AngleGeomArc> arcs = [
      AngleGeomArc(
        cx: 0,
        cy: 0,
        radius: 1.35,
        startAngleRad: 0,
        sweepAngleRad: rad,
        stepIndex: 1,
        role: AngleLayerRole.targetAngle,
        label: 'a = ${fmt(angA)}°',
        activeOnSteps: const [1, 2, 4],
      ),
      AngleGeomArc(
        cx: 0,
        cy: 0,
        radius: 1.35,
        startAngleRad: math.pi,
        sweepAngleRad: rad,
        stepIndex: 2,
        role: AngleLayerRole.targetAngle,
        label: 'b = ${fmt(angA)}°',
        activeOnSteps: const [2, 4],
      ),
      AngleGeomArc(
        cx: 0,
        cy: 0,
        radius: 1.15,
        startAngleRad: rad,
        sweepAngleRad: math.pi - rad,
        stepIndex: 3,
        role: AngleLayerRole.highlightShape,
        isDoubleArc: true,
        label: 'x = ${fmt(angX)}°',
        activeOnSteps: const [3, 4],
      ),
      AngleGeomArc(
        cx: 0,
        cy: 0,
        radius: 1.15,
        startAngleRad: math.pi + rad,
        sweepAngleRad: math.pi - rad,
        stepIndex: 3,
        role: AngleLayerRole.highlightShape,
        isDoubleArc: true,
        label: 'y = ${fmt(angX)}°',
        activeOnSteps: const [3, 4],
      ),
    ];

    final String hTex = variant == 0
        ? '\\textbf{Vertically Opposite Angles (X-Shape): } a = ${fmt(angA)}^\\circ'
        : '\\textbf{Vertically Opposite Algebra: } $expr1Tex = $expr2Tex';

    final Map<String, String> answers = {
      if (solVar != null && extraVar != null)
        'Solved $extraVar': '\\mathbf{$extraVar = ${fmt(solVar)}^\\circ}',
      'Opposite Pair (a = b)': '\\mathbf{${fmt(angA)}^\\circ}',
      'Adjacent Pair (x = y)': '\\mathbf{${fmt(angX)}^\\circ}',
      '360° Check': '${fmt(angA)}^\\circ + ${fmt(angX)}^\\circ + ${fmt(angA)}^\\circ + ${fmt(angX)}^\\circ = 360^\\circ \\; \\checkmark',
    };

    return AngleTheoremResult(
      angleMode: 3,
      variant: variant,
      ruleRecallTitle: 'Elementary Theorem: Vertically Opposite Angles Are Equal',
      ruleRecallBody:
      'When two straight lines cross in an **X-shape**, opposite angles are ALWAYS equal (**\$a = b\$** and **\$x = y\$**), and adjacent angles always add up to **\$180^\\circ\$**!',
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\textbf{All 4 X-Angles: } a = b = \\mathbf{${fmt(angA)}^\\circ}, \\quad x = y = \\mathbf{${fmt(angX)}^\\circ}',
      ]),
      steps: steps,
      canvasData: AngleCanvasData(
        totalSteps: steps.length,
        points: pts,
        lines: lines,
        arcs: arcs,
        headerLaTeX: hTex,
        subHeaderLaTeX: 'a = b = ${fmt(angA)}^\\circ, \\qquad x = y = ${fmt(angX)}^\\circ',
        card1Title: 'Opposite Pair',
        card1LaTeX: '\\mathbf{${fmt(angA)}^\\circ}',
        card2Title: 'Adjacent Pair',
        card2LaTeX: '\\mathbf{${fmt(angX)}^\\circ}',
        card3Title: solVar != null ? 'Solved $extraVar' : '360° Check',
        card3LaTeX: solVar != null ? '\\mathbf{${fmt(solVar)}^\\circ}' : '360^\\circ \\; \\checkmark',
        bottomSummaryLaTeX: 'a = b = \\mathbf{${fmt(angA)}^\\circ}, \\quad x = y = \\mathbf{${fmt(angX)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: PARALLEL LINES & TRANSVERSAL (F-SHAPE, Z-SHAPE & C-SHAPE)
  // ===========================================================================
  static AngleTheoremResult _solveParallelTransversal({
    required int variant,
    required int relationType,
    required String p1Raw,
    required String p2Raw,
  }) {
    final List<AngleTheoremStep> steps = [];
    late double theta; // Acute/primary angle at upper-right / lower-right corresponding pair
    double? solVar;
    String? varLbl;
    String expr1Tex = '';
    String expr2Tex = '';

    if (variant == 0) {
      theta = _parsePos(p1Raw, 'Known Angle θ (°)');
      if (theta >= 180.0 - 1e-6) {
        throw const FormatException('Transversal angle must be strictly between 0° and 180°.');
      }
      final double supp = 180.0 - theta;

      steps.add(
        AngleTheoremStep(
          stepNumber: 1,
          ruleUsed: 'Parallel Lines & Transversal (F, Z, C)',
          title: 'Step 1: Draw Parallel Lines \$\\overline{AB} \\parallel \\overline{CD}\$ Cut by Transversal \$\\overline{EF}\$',
          description:
          '• Notice the matching arrows (**`>`**) on **\$\\overline{AB}\$** and **\$\\overline{CD}\$** — they tell us the two lines are **parallel**!\n'
              '• Starting with given angle **\$a = ${fmt(theta)}^\\circ\$** at the upper intersection **\$P\$**, we can unlock all 7 remaining angles using **F**, **Z**, and **C** shapes!',
          mathLinesLaTeX: ['\\overline{AB} \\parallel \\overline{CD}, \\qquad a = \\mathbf{${fmt(theta)}^\\circ}'],
          isRuleRecall: true,
        ),
      );

      steps.add(
        AngleTheoremStep(
          stepNumber: 2,
          ruleUsed: 'F-Shape (Corresponding Angles Equal)',
          title: 'Step 2 (F-Shape!): Identify Corresponding Angle \$b = a = ${fmt(theta)}^\\circ\$',
          description:
          '• Trace the glowing **F-shape** along the transversal and the right arms of both parallel lines!\n'
              '• Angles sitting in the **exact same matching corner** of the two intersections are **Corresponding Angles** — so **\$b = a = ${fmt(theta)}^\\circ\$**!',
          mathLinesLaTeX: ['b = a = \\mathbf{${fmt(theta)}^\\circ} \\quad (\\text{Corresponding angles — F-Shape})'],
        ),
      );

      steps.add(
        AngleTheoremStep(
          stepNumber: 3,
          ruleUsed: 'Z-Shape (Alternate Angles Equal)',
          title: 'Step 3 (Z-Shape!): Identify Alternate Interior Angles \$x = y = ${fmt(theta)}^\\circ\$',
          description:
          '• Trace the glowing **Z-shape** zig-zagging between the two parallel lines!\n'
              '• Angles tucked on **opposite sides** inside the Z-corners are **Alternate Angles** — so **\$x = y = ${fmt(theta)}^\\circ\$**!',
          mathLinesLaTeX: ['x = y = \\mathbf{${fmt(theta)}^\\circ} \\quad (\\text{Alternate angles — Z-Shape})'],
        ),
      );

      steps.add(
        AngleTheoremStep(
          stepNumber: 4,
          ruleUsed: 'C/U-Shape (Co-Interior Angles = 180°)',
          title: 'Step 4 (C-Shape!): Find Co-Interior (Allied) Angle \$c = 180^\\circ - ${fmt(theta)}^\\circ = ${fmt(supp)}^\\circ\$',
          description:
          '• Trace the glowing **C-shape** (or U-shape) trapping two interior angles on the **same side** of the transversal.\n'
              '• Co-interior angles ALWAYS add up to **\$180^\\circ\$**: **\$c + b = 180^\\circ \\implies c = 180^\\circ - ${fmt(theta)}^\\circ = ${fmt(supp)}^\\circ\$**!',
          mathLinesLaTeX: [
            'c + ${fmt(theta)}^\\circ = 180^\\circ \\implies c = 180^\\circ - ${fmt(theta)}^\\circ = \\mathbf{${fmt(supp)}^\\circ}',
          ],
        ),
      );

      steps.add(
        AngleTheoremStep(
          stepNumber: 5,
          ruleUsed: 'Unlock All 8 Angles',
          title: 'Step 5: Complete All 8 Angles Across Both Intersections \$P\$ and \$Q\$!',
          description:
          '• Every parallel-line transversal has ONLY **two distinct angle sizes** repeating symmetrically:\n'
              '• **Four matching angles = \$${fmt(theta)}^\\circ\$** and **four supplementary angles = \$${fmt(supp)}^\\circ\$**!',
          mathLinesLaTeX: [
            '\\text{Group 1 (4 angles)} = \\mathbf{${fmt(theta)}^\\circ}, \\qquad \\text{Group 2 (4 angles)} = \\mathbf{${fmt(supp)}^\\circ}',
            '\\text{Check at each intersection: } 2(${fmt(theta)}^\\circ) + 2(${fmt(supp)}^\\circ) = \\mathbf{360^\\circ} \\; \\checkmark',
          ],
        ),
      );
    } else {
      // Variant 1: Algebraic Pair (0: Corresponding F =, 1: Alternate Z =, 2: Co-Interior C += 180°)
      final _LinearExpr e1 = _parseLinearExpr(p1Raw, 'First Angle Expression');
      final _LinearExpr e2 = _parseLinearExpr(p2Raw, 'Second Angle Expression');
      if (e1.varName != null && e2.varName != null && e1.varName != e2.varName) {
        throw FormatException('Use the same variable letter in both expressions (found ${e1.varName} and ${e2.varName}).');
      }
      varLbl = e1.varName ?? e2.varName ?? 'x';
      expr1Tex = e1.toLaTeX(varLbl);
      expr2Tex = e2.toLaTeX(varLbl);

      if (relationType == 0 || relationType == 1) {
        final String relName = relationType == 0
            ? 'Corresponding Angles (F-Shape)'
            : 'Alternate Angles (Z-Shape)';
        final double diffCoeff = e1.coeff - e2.coeff;
        final double diffConst = e2.constant - e1.constant;
        if (diffCoeff.abs() < 1e-9) {
          throw const FormatException(
            'The variable coefficients are identical on both sides! Please enter two distinct expressions.',
          );
        }
        solVar = diffConst / diffCoeff;
        theta = e1.evaluate(solVar);
        if (theta <= 1e-6 || theta >= 180.0 - 1e-6) {
          throw FormatException(
            'Solving gives $varLbl = ${fmt(solVar)}°, making the angle ${fmt(theta)}° (must be strictly between 0° and 180°).',
          );
        }
        final double supp = 180.0 - theta;

        steps.add(
          AngleTheoremStep(
            stepNumber: 1,
            ruleUsed: relName,
            title: 'Step 1: Identify $relName & Set Both Expressions Equal!',
            description: '• Because **$relName** between parallel lines are **EQUAL**, write **\$$expr1Tex = $expr2Tex\$**!',
            mathLinesLaTeX: ['$expr1Tex = $expr2Tex \\quad (\\text{$relName})'],
            isRuleRecall: true,
          ),
        );
        steps.add(
          AngleTheoremStep(
            stepNumber: 2,
            ruleUsed: 'Collect Like Terms',
            title: 'Step 2: Group \$$varLbl\$-Terms on LHS & Constants on RHS!',
            description: '• Rearrange carefully without skipping any sign flip:',
            mathLinesLaTeX: [
              '${fmt(e1.coeff)}$varLbl - ${fmt(e2.coeff)}$varLbl = ${fmt(e2.constant)} - (${fmt(e1.constant)})',
              '${fmt(diffCoeff)}$varLbl = \\mathbf{${fmt(diffConst)}}',
            ],
          ),
        );
        steps.add(
          AngleTheoremStep(
            stepNumber: 3,
            ruleUsed: 'Solve for $varLbl',
            title: 'Step 3: Divide by \$${fmt(diffCoeff)}\$ to Find \$$varLbl\$!',
            description: '• Dividing both sides gives **\$$varLbl = \\frac{${fmt(diffConst)}}{${fmt(diffCoeff)}} = ${fmt(solVar)}^\\circ\$**!',
            mathLinesLaTeX: ['$varLbl = \\frac{${fmt(diffConst)}}{${fmt(diffCoeff)}} = \\mathbf{${fmt(solVar)}^\\circ}'],
          ),
        );
        steps.add(
          AngleTheoremStep(
            stepNumber: 4,
            ruleUsed: 'Substitute & Unlock All 8 Angles',
            title: 'Step 4: Substitute \$$varLbl = ${fmt(solVar)}^\\circ\$ Back & Verify All 8 Parallel Angles!',
            description:
            '• Both expressions evaluate to **\$${fmt(theta)}^\\circ\$** ✓ (exact match!).\n'
                '• Supplementary partners = **\$180^\\circ - ${fmt(theta)}^\\circ = ${fmt(supp)}^\\circ\$**!',
            mathLinesLaTeX: [
              '\\text{Primary Angles} = \\mathbf{${fmt(theta)}^\\circ}, \\qquad \\text{Supplementary Angles} = \\mathbf{${fmt(supp)}^\\circ}',
            ],
          ),
        );
      } else {
        // Co-Interior (C-Shape): Expr1 + Expr2 = 180°
        final double sumCoeff = e1.coeff + e2.coeff;
        final double sumConst = e1.constant + e2.constant;
        if (sumCoeff.abs() < 1e-9) {
          throw const FormatException('Variable cancels out! Please enter valid linear expressions.');
        }
        final double rhs = 180.0 - sumConst;
        solVar = rhs / sumCoeff;
        final double a1 = e1.evaluate(solVar);
        final double a2 = e2.evaluate(solVar);
        if (a1 <= 1e-6 || a2 <= 1e-6 || a1 >= 180.0 - 1e-6 || a2 >= 180.0 - 1e-6) {
          throw FormatException(
            'Solving gives $varLbl = ${fmt(solVar)}°, yielding invalid angles (${fmt(a1)}°, ${fmt(a2)}°).',
          );
        }
        theta = a1;

        steps.add(
          AngleTheoremStep(
            stepNumber: 1,
            ruleUsed: 'Co-Interior Angles (C-Shape = 180°)',
            title: 'Step 1: Identify Co-Interior (C-Shape) Angles & Sum to \$180^\\circ\$!',
            description: '• Co-interior angles trapped inside the **C-shape** between parallel lines ALWAYS add up to **\$180^\\circ\$**!',
            mathLinesLaTeX: ['($expr1Tex) + ($expr2Tex) = 180^\\circ \\quad (\\text{Co-interior angles})'],
            isRuleRecall: true,
          ),
        );
        steps.add(
          AngleTheoremStep(
            stepNumber: 2,
            ruleUsed: 'Collect Like Terms',
            title: 'Step 2: Group \$$varLbl\$-Terms & Constants Together!',
            description: '• Add coefficients of **\$$varLbl\$** and add constant numbers cleanly:',
            mathLinesLaTeX: [
              '${fmt(sumCoeff)}$varLbl ${sumConst >= 0 ? "+ ${fmt(sumConst)}" : "- ${fmt(sumConst.abs())}"} = 180^\\circ',
              '${fmt(sumCoeff)}$varLbl = 180^\\circ ${sumConst >= 0 ? "- ${fmt(sumConst)}" : "+ ${fmt(sumConst.abs())}"} = \\mathbf{${fmt(rhs)}^\\circ}',
            ],
          ),
        );
        steps.add(
          AngleTheoremStep(
            stepNumber: 3,
            ruleUsed: 'Solve for $varLbl',
            title: 'Step 3: Divide by \$${fmt(sumCoeff)}\$ to Find \$$varLbl\$!',
            description: '• Divide both sides cleanly: **\$$varLbl = \\frac{${fmt(rhs)}^\\circ}{${fmt(sumCoeff)}} = ${fmt(solVar)}^\\circ\$**!',
            mathLinesLaTeX: ['$varLbl = \\frac{${fmt(rhs)}^\\circ}{${fmt(sumCoeff)}} = \\mathbf{${fmt(solVar)}^\\circ}'],
          ),
        );
        steps.add(
          AngleTheoremStep(
            stepNumber: 4,
            ruleUsed: 'Substitute & Verify',
            title: 'Step 4: Substitute \$$varLbl = ${fmt(solVar)}^\\circ\$ Into Both Co-Interior Angles & Verify \$180^\\circ\$!',
            description:
            '• Angle 1 = **\$${fmt(a1)}^\\circ\$** and Angle 2 = **\$${fmt(a2)}^\\circ\$**.\n'
                '• Verification: **\$${fmt(a1)}^\\circ + ${fmt(a2)}^\\circ = 180^\\circ\$** ✓!',
            mathLinesLaTeX: [
              '\\text{Angle 1} = \\mathbf{${fmt(a1)}^\\circ}, \\qquad \\text{Angle 2} = \\mathbf{${fmt(a2)}^\\circ}',
              '${fmt(a1)}^\\circ + ${fmt(a2)}^\\circ = \\mathbf{180^\\circ} \\; \\checkmark',
            ],
          ),
        );
      }
    }

    // Build Euclidean Parallel-Lines + Transversal Scene (Figs. 13.8 & 13.9)
    final double supp = 180.0 - theta;
    final double drawDeg = theta.clamp(25.0, 155.0);
    final double rad = _degToRad(drawDeg);
    const double yTop = 1.4;
    const double yBot = -1.4;
    final double dxHalf = (yTop / math.tan(rad)).clamp(-2.0, 2.0);
    final double px = dxHalf;
    final double qx = -dxHalf;
    const double lineHalfW = 4.2;

    // Transversal endpoints extending past P and Q
    final double tDx = px - qx;
    final double tDy = yTop - yBot;
    final double tLen = math.sqrt(tDx * tDx + tDy * tDy);
    final double ux = tDx / tLen;
    final double uy = tDy / tLen;
    const double tExt = 1.55;

    final List<AngleGeomLine> lines = [
      const AngleGeomLine(
        x1: -lineHalfW,
        y1: yTop,
        x2: lineHalfW,
        y2: yTop,
        stepIndex: 1,
        role: AngleLayerRole.parallelLine,
        arrowEnd: true,
        parallelChevrons: 1,
      ),
      const AngleGeomLine(
        x1: -lineHalfW,
        y1: yBot,
        x2: lineHalfW,
        y2: yBot,
        stepIndex: 1,
        role: AngleLayerRole.parallelLine,
        arrowEnd: true,
        parallelChevrons: 1,
      ),
      AngleGeomLine(
        x1: qx - tExt * ux,
        y1: yBot - tExt * uy,
        x2: px + tExt * ux,
        y2: yTop + tExt * uy,
        stepIndex: 1,
        role: AngleLayerRole.transversal,
        arrowStart: true,
        arrowEnd: true,
      ),
    ];

    final List<AngleGeomPoint> pts = [
      AngleGeomPoint(x: px, y: yTop, label: 'P', stepIndex: 1, labelDx: -14, labelDy: -16, isVertexHighlight: true),
      AngleGeomPoint(x: qx, y: yBot, label: 'Q', stepIndex: 1, labelDx: 14, labelDy: 16, isVertexHighlight: true),
      const AngleGeomPoint(x: -lineHalfW, y: yTop, label: 'A', stepIndex: 1, labelDx: -12, labelDy: -12),
      const AngleGeomPoint(x: lineHalfW, y: yTop, label: 'B', stepIndex: 1, labelDx: 12, labelDy: -12),
      const AngleGeomPoint(x: -lineHalfW, y: yBot, label: 'C', stepIndex: 1, labelDx: -12, labelDy: 14),
      const AngleGeomPoint(x: lineHalfW, y: yBot, label: 'D', stepIndex: 1, labelDx: 12, labelDy: 14),
    ];

    final double transUpAng = math.atan2(uy, ux);
    final double transDnAng = transUpAng + math.pi;

    final List<AngleGeomArc> arcs = [
      // Upper-right above top line: a = theta (F-Shape top)
      AngleGeomArc(
        cx: px,
        cy: yTop,
        radius: 0.92,
        startAngleRad: 0,
        sweepAngleRad: transUpAng,
        stepIndex: 1,
        role: AngleLayerRole.targetAngle,
        label: 'a = ${fmt(theta)}°',
        labelRadiusOffset: 0.52,
        activeOnSteps: const [1, 2],
      ),
      // Lower-right above bottom line: b = theta (Corresponding F-Shape!)
      AngleGeomArc(
        cx: qx,
        cy: yBot,
        radius: 0.92,
        startAngleRad: 0,
        sweepAngleRad: transUpAng,
        stepIndex: 2,
        role: AngleLayerRole.targetAngle,
        label: 'b = ${fmt(theta)}°',
        labelRadiusOffset: 0.52,
        activeOnSteps: const [2, 3, 4],
      ),
      // Upper-left below top line: x = theta (Alternate Z-Shape with b!)
      AngleGeomArc(
        cx: px,
        cy: yTop,
        radius: 0.92,
        startAngleRad: math.pi,
        sweepAngleRad: transDnAng - math.pi,
        stepIndex: variant == 0 ? 3 : 2,
        role: AngleLayerRole.targetAngle,
        label: 'x = ${fmt(theta)}°',
        labelRadiusOffset: 0.52,
        activeOnSteps: const [3],
      ),
      // Upper-right below top line: c = 180 - theta (Co-Interior C-Shape with b!)
      AngleGeomArc(
        cx: px,
        cy: yTop,
        radius: 0.85,
        startAngleRad: transDnAng,
        sweepAngleRad: 2 * math.pi - transDnAng,
        stepIndex: variant == 0 ? 4 : 1,
        role: AngleLayerRole.highlightShape,
        isDoubleArc: true,
        label: 'c = ${fmt(supp)}°',
        labelRadiusOffset: 0.58,
        activeOnSteps: const [4],
      ),
    ];

    final String hTex = variant == 0
        ? '\\textbf{Parallel Lines \\& Transversal: } \\theta = ${fmt(theta)}^\\circ'
        : '\\textbf{Parallel Lines Algebra: } $expr1Tex \\; \\& \\; $expr2Tex';

    final Map<String, String> answers = {
      if (solVar != null && varLbl != null)
        'Solved $varLbl': '\\mathbf{$varLbl = ${fmt(solVar)}^\\circ}',
      'Corresponding (F) & Alternate (Z)': '\\mathbf{${fmt(theta)}^\\circ}',
      'Co-Interior (C) Partner': '\\mathbf{${fmt(supp)}^\\circ}',
      'All 8 Angles': '4 \\times ${fmt(theta)}^\\circ \\; \\text{and} \\; 4 \\times ${fmt(supp)}^\\circ',
    };

    return AngleTheoremResult(
      angleMode: 4,
      variant: variant,
      ruleRecallTitle: 'Parallel Lines & Transversal Rules (F, Z & C)',
      ruleRecallBody:
      'When a transversal crosses two parallel lines (**`>`**): **F-Shape (Corresponding angles)** are EQUAL, **Z-Shape (Alternate angles)** are EQUAL, and **C/U-Shape (Co-interior angles)** sum to **\$180^\\circ\$**!',
      finalAnswersLaTeX: answers,
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\textbf{Parallel Angle Pair: } \\mathbf{${fmt(theta)}^\\circ} \\text{ and } \\mathbf{${fmt(supp)}^\\circ} \\; (${fmt(theta)}^\\circ + ${fmt(supp)}^\\circ = 180^\\circ \\; \\checkmark)',
      ]),
      steps: steps,
      canvasData: AngleCanvasData(
        totalSteps: steps.length,
        points: pts,
        lines: lines,
        arcs: arcs,
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\text{F (Corr.)} = ${fmt(theta)}^\\circ \\; | \\; \\text{Z (Alt.)} = ${fmt(theta)}^\\circ \\; | \\; \\text{C (Co-int.)} = ${fmt(supp)}^\\circ',
        card1Title: 'F & Z Angles',
        card1LaTeX: '\\mathbf{${fmt(theta)}^\\circ}',
        card2Title: 'C-Shape Partner',
        card2LaTeX: '\\mathbf{${fmt(supp)}^\\circ}',
        card3Title: solVar != null ? 'Solved $varLbl' : 'Check Sum',
        card3LaTeX: solVar != null ? '\\mathbf{${fmt(solVar)}^\\circ}' : '180^\\circ \\; \\checkmark',
        bottomSummaryLaTeX: '\\text{Parallel Angles: } \\mathbf{${fmt(theta)}^\\circ} \\text{ (4 angles) \\& } \\mathbf{${fmt(supp)}^\\circ} \\text{ (4 angles)}',
      ),
    );
  }
}