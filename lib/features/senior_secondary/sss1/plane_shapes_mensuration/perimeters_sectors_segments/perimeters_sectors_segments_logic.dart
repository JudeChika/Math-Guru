import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'perimeters_sectors_segments_models.dart';

class PerimetersSectorsSegmentsLogic {
  static const List<String> units = ['cm', 'm', 'mm'];

  // ===========================================================================
  // CURATED SS1 & WAEC SECTOR & SEGMENT PERIMETER PRESETS (Zero page numbers!)
  // ===========================================================================
  static const List<SectorSegmentPerimPreset> examPresets = [
    // Mode 0: Perimeter of a Sector (Minor & Major)
    SectorSegmentPerimPreset(
      chipLabel: "Sector Perim: r = 21 cm, θ = 90° → 75 cm",
      perimMode: 0,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "21",
      p2: "90",
    ),
    SectorSegmentPerimPreset(
      chipLabel: "Sector Perim: r = 35 cm, α = 150° → 161.67 cm",
      perimMode: 0,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "35",
      p2: "150",
    ),
    SectorSegmentPerimPreset(
      chipLabel: "Major Sector Perim: r = 7 cm, Minor 90° → 47 cm",
      perimMode: 0,
      variant: 1,
      piMode: 0,
      unit: 'cm',
      p1: "7",
      p2: "90",
    ),

    // Mode 1: Reverse Sector Perimeter Solver
    SectorSegmentPerimPreset(
      chipLabel: "Find Radius r: Sector Perim = 105 cm, θ = 70° → 32.59 cm",
      perimMode: 1,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "105",
      p2: "70",
    ),
    SectorSegmentPerimPreset(
      chipLabel: "Find Radius r: Sector Perim = 50 cm, θ = 85° → 14.35 cm",
      perimMode: 1,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "50",
      p2: "85",
    ),
    SectorSegmentPerimPreset(
      chipLabel: "Find Angle θ: Sector Perim = 25 cm, r = 7 cm → 90°",
      perimMode: 1,
      variant: 1,
      piMode: 0,
      unit: 'cm',
      p1: "25",
      p2: "7",
    ),

    // Mode 2: Chord Length & Distance-From-Centre Studio
    SectorSegmentPerimPreset(
      chipLabel: "Chord Length: r = 14 cm, α = 120° → 14√3 (24.25 cm)",
      perimMode: 2,
      variant: 0,
      unit: 'cm',
      p1: "14",
      p2: "120",
    ),
    SectorSegmentPerimPreset(
      chipLabel: "Find Angle from Chord: r = 10.4 cm, c = 14.8 cm → 90.7°",
      perimMode: 2,
      variant: 1,
      unit: 'cm',
      p1: "10.4",
      p2: "14.8",
    ),
    SectorSegmentPerimPreset(
      chipLabel: "Find Angle from Dist: r = 12 cm, d = 3 cm → 151°",
      perimMode: 2,
      variant: 2,
      unit: 'cm',
      p1: "12",
      p2: "3",
    ),

    // Mode 3: Perimeter of a Segment (Minor & Major)
    SectorSegmentPerimPreset(
      chipLabel: "Segment Perim: r = 3.5 cm, α = 90° → 5.5 + 7/√2 (10.45 cm)",
      perimMode: 3,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "3.5",
      p2: "90",
    ),
    SectorSegmentPerimPreset(
      chipLabel: "Segment Perim: r = 49 cm, α = 60° → 100.33 cm",
      perimMode: 3,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "49",
      p2: "60",
    ),
    SectorSegmentPerimPreset(
      chipLabel: "Segment Perim: r = 21 cm, α = 135° → 88.30 cm",
      perimMode: 3,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "21",
      p2: "135",
    ),

    // Mode 4: Sector vs. Segment Comparator
    SectorSegmentPerimPreset(
      chipLabel: "Compare Sector vs Segment: r = 5 cm, α = 70°",
      perimMode: 4,
      piMode: 0,
      unit: 'cm',
      p1: "5",
      p2: "70",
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

  static int _gcd(int a, int b) {
    int x = a.abs(), y = b.abs();
    while (y != 0) {
      final int t = x % y;
      x = y;
      y = t;
    }
    return x == 0 ? 1 : x;
  }

  static ({int num, int den}) _reduceAngleFraction(double deg) {
    if ((deg - deg.roundToDouble()).abs() < 1e-6) {
      final int n = deg.round();
      final int g = _gcd(n, 360);
      return (num: n ~/ g, den: 360 ~/ g);
    }
    if ((deg * 2 - (deg * 2).roundToDouble()).abs() < 1e-6) {
      final int n = (deg * 2).round();
      final int g = _gcd(n, 720);
      return (num: n ~/ g, den: 720 ~/ g);
    }
    return (num: 0, den: 0);
  }

  static double _piVal(int piMode) =>
      piMode == 0 ? 22.0 / 7.0 : (piMode == 1 ? 3.142 : math.pi);

  static String _piTex(int piMode) =>
      piMode == 0 ? '\\frac{22}{7}' : (piMode == 1 ? '3.142' : '\\pi');

  static String _fmtPiQty(double coeff, int piMode, {int maxDec = 2}) {
    if (piMode == 2) {
      if (coeff.abs() < 1e-9) return '0';
      if ((coeff - 1.0).abs() < 1e-9) return '\\pi';
      return '${fmt(coeff, maxDec: maxDec)}\\pi';
    }
    return fmt(coeff * _piVal(piMode), maxDec: maxDec);
  }

  /// Formats `2r * sin(halfDeg)` in exact special-angle surd LaTeX when
  /// `halfDeg` is 30°, 45°, or 60°, or null otherwise.
  static String? _exactChordSurdLaTeX(double twoR, double halfDeg) {
    if ((halfDeg - 30.0).abs() < 1e-5) {
      return fmt(twoR * 0.5);
    }
    if ((halfDeg - 45.0).abs() < 1e-5) {
      return '\\frac{${fmt(twoR)}}{\\sqrt{2}} = ${fmt(twoR * 0.5)}\\sqrt{2}';
    }
    if ((halfDeg - 60.0).abs() < 1e-5) {
      return '${fmt(twoR * 0.5)}\\sqrt{3}';
    }
    return null;
  }

  static double _parsePos(String raw, String name) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll('−', '-')
        .replaceAll(',', '')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a positive number for $name.');
    }
    double? v;
    if (s.contains('/')) {
      final parts = s.split('/');
      if (parts.length == 2) {
        final double? a = double.tryParse(parts[0].trim());
        final double? b = double.tryParse(parts[1].trim());
        if (a != null && b != null && b != 0) v = a / b;
      }
    } else {
      v = double.tryParse(s);
    }
    if (v == null || v <= 0) {
      throw FormatException('$name must be a positive number greater than 0.');
    }
    return v;
  }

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

  static String _richTitleToLaTeX(String title) {
    final String cleaned = title
        .replaceFirst(RegExp(r'^Step\s+\d+\s*:\s*'), '')
        .replaceFirst(RegExp(r'^Step\s+\d+\s+'), '')
        .trim();

    final RegExp mathReg = RegExp(r'\$([^$]+)\$');
    final RegExp symReg = RegExp(r'(°|→|≈|⊥|½|−|×|÷|=|≠|≤|≥|²|√|Δ|π|θ|α)');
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
          case '≈':
            out.write(' \\approx ');
            break;
          case '⊥':
            out.write(' \\perp ');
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
          case '²':
            out.write('^{2}');
            break;
          case '√':
            out.write('\\sqrt{}');
            break;
          case 'Δ':
            out.write('\\triangle ');
            break;
          case 'π':
            out.write('\\pi');
            break;
          case 'θ':
            out.write('\\theta');
            break;
          case 'α':
            out.write('\\alpha');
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
      List<SectorSegmentPerimStep> steps,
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
  static SectorSegmentPerimResult solve({
    required int perimMode,
    int variant = 0,
    bool useDiameter = false,
    int piMode = 0,
    String unit = 'cm',
    String p1Raw = '',
    String p2Raw = '',
  }) {
    try {
      switch (perimMode) {
        case 0:
          return _solveSectorPerimeter(
            isMajor: variant == 1,
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            radOrDiamRaw: p1Raw,
            angleRaw: p2Raw,
          );
        case 1:
          return _solveReverseSectorPerimeter(
            variant: variant.clamp(0, 1),
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 2:
          return _solveChordStudio(
            variant: variant.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 3:
          return _solveSegmentPerimeter(
            isMajor: variant == 1,
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            radOrDiamRaw: p1Raw,
            angleRaw: p2Raw,
          );
        case 4:
          return _solveComparator(
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            radOrDiamRaw: p1Raw,
            angleRaw: p2Raw,
          );
        default:
          return SectorSegmentPerimResult.error(
            perimMode: perimMode,
            message: 'Unknown Sector & Segment Perimeter mode.',
          );
      }
    } catch (e) {
      return SectorSegmentPerimResult.error(
        perimMode: perimMode,
        message: e is FormatException
            ? e.message
            : 'Please check your sector/segment inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: PERIMETER OF A SECTOR (MINOR & MAJOR — Example 5, Ex. 17.3 #1–3, #8)
  // ===========================================================================
  static SectorSegmentPerimResult _solveSectorPerimeter({
    required bool isMajor,
    required bool useDiameter,
    required int piMode,
    required String u,
    required String radOrDiamRaw,
    required String angleRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final double rawDim = _parsePos(
      radOrDiamRaw,
      useDiameter ? 'Diameter d ($u)' : 'Radius r ($u)',
    );
    final double givenAngle = _parsePos(angleRaw, 'Subtended Angle (°)');
    if (givenAngle >= 360.0) {
      throw const FormatException(
        'Subtended angle must be strictly between 0° and 360°.',
      );
    }

    final double r = useDiameter ? rawDim / 2.0 : rawDim;
    final double d = 2.0 * r;
    final double activeTheta = isMajor ? (360.0 - givenAngle) : givenAngle;
    final double pi = _piVal(piMode);
    final double arc = (activeTheta / 360.0) * 2.0 * pi * r;
    final double perim = 2.0 * r + arc;

    final frac = _reduceAngleFraction(activeTheta);
    final bool hasReducedFrac = frac.den > 0 && frac.den < 360;
    final String fracTex = hasReducedFrac
        ? '\\frac{${frac.num}}{${frac.den}}'
        : '\\frac{${fmt(activeTheta)}^\\circ}{360^\\circ}';

    final String arcDisp = _fmtPiQty((activeTheta / 360.0) * 2.0 * r, piMode);
    final String perimDisp = piMode == 2
        ? '${fmt(2.0 * r)} + $arcDisp'
        : fmt(perim);

    final List<SectorSegmentPerimStep> steps = [
      SectorSegmentPerimStep(
        stepNumber: 1,
        ruleUsed: 'Perimeter of a Sector = 2r + l (Two Straight Radii + Curved Arc)',
        title: isMajor
            ? 'Step 1: Find Major Sector Angle \$\\theta_{\\text{major}} = 360^\\circ - ${fmt(givenAngle)}^\\circ = ${fmt(activeTheta)}^\\circ\$ & Recall \$P = 2r + l\$!'
            : 'Step 1: Identify All 3 Boundary Edges of the Sector → \$P = OP + OQ + \\text{Arc } PQ = 2r + l\$!',
        description:
        '${useDiameter ? '• Convert diameter to radius first: **\$r = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.\n' : ''}'
            '${isMajor ? '• Because we want the **Major Sector**, subtract the minor angle from **\$360^\\circ\$**: **\$\\theta_{\\text{major}} = 360^\\circ - ${fmt(givenAngle)}^\\circ = \\mathbf{${fmt(activeTheta)}^\\circ}\$**.\n' : ''}'
            '• **Exam Guardrail:** A sector is bounded by **TWO straight radii (\$r + r = 2r\$)** AND the **curved arc (\$l\$)** — never stop after finding \$l\$ alone!',
        mathLinesLaTeX: [
          if (useDiameter) 'r = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}$uTex}',
          if (isMajor)
            '\\theta_{\\text{major}} = 360^\\circ - ${fmt(givenAngle)}^\\circ = \\mathbf{${fmt(activeTheta)}^\\circ}',
          'P_{\\text{sector}} = r + r + l = 2r + \\frac{\\theta}{360^\\circ} \\times 2\\pi r',
        ],
        isRuleRecall: true,
      ),
      SectorSegmentPerimStep(
        stepNumber: 2,
        ruleUsed: 'Compute Curved Arc Length l = (θ / 360°) × 2πr',
        title: 'Step 2: Calculate Curved Arc Length \$l = $fracTex \\times 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = $arcDisp$uTex\$!',
        description:
        '${hasReducedFrac ? '• Reduce **\$\\frac{${fmt(activeTheta)}^\\circ}{360^\\circ} = \\mathbf{\\frac{${frac.num}}{${frac.den}}}\$**.\n' : ''}'
            '• **Arc Length:** **\$l = $fracTex \\times 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = \\mathbf{$arcDisp$uTex}\$**.',
        mathLinesLaTeX: [
          'l = $fracTex \\times 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = \\mathbf{$arcDisp$uTex}',
        ],
      ),
      SectorSegmentPerimStep(
        stepNumber: 3,
        ruleUsed: 'Add Two Straight Radii (2r) + Curved Arc (l)',
        title: 'Step 3: Add \$2r = ${fmt(2 * r)}$uTex\$ and \$l = $arcDisp$uTex\$ → Total Perimeter \$P = $perimDisp$uTex\$!',
        description:
        '• **Two Straight Radii:** **\$2r = 2 \\times ${fmt(r)} = \\mathbf{${fmt(2 * r)}$uTex}\$**.\n'
            '• **Total Sector Perimeter:** **\$P = ${fmt(2 * r)} + $arcDisp = \\mathbf{$perimDisp$uTex}\$** ✓!',
        mathLinesLaTeX: [
          'P_{\\text{sector}} = 2(${fmt(r)}) + $arcDisp = ${fmt(2 * r)} + $arcDisp = \\mathbf{$perimDisp$uTex}',
        ],
      ),
    ];

    final String label = isMajor ? 'Major Sector Perimeter' : 'Sector Perimeter';
    final String hTex =
        '\\textbf{$label: } r = ${fmt(r)}$uTex, \\; \\theta = ${fmt(activeTheta)}^\\circ';
    return SectorSegmentPerimResult(
      perimMode: 0,
      ruleRecallTitle: 'Sector Perimeter Guardrail: Don\'t Forget the Two Straight Radii (+ 2r)!',
      ruleRecallBody:
      'A pizza-slice sector has **3 boundary edges**: two straight radii (**\$r + r = 2r\$**) plus the curved arc (**\$l = \\frac{\\theta}{360^\\circ}\\times 2\\pi r\$**). So **\$P_{\\text{sector}} = 2r + l\$**!',
      finalAnswersLaTeX: {
        'Two Radii (2r)': '${fmt(2 * r)}$uTex',
        'Arc Length (l)': '$arcDisp$uTex',
        'Perimeter of Sector': '\\mathbf{$perimDisp$uTex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; P_{\\text{sector}} = \\mathbf{$perimDisp$uTex}',
      ]),
      steps: steps,
      canvasData: SectorSegmentPerimCanvasData(
        totalSteps: steps.length,
        visualKind: SectorSegmentVisualKind.sector,
        radiusVal: r,
        centralAngleDeg: activeTheta,
        isMajor: isMajor,
        arcVal: arc,
        chordVal: 2.0 * r * math.sin(_degToRad(activeTheta / 2.0)),
        perpDistVal: r * math.cos(_degToRad(activeTheta / 2.0)),
        sectorPerimVal: perim,
        segmentPerimVal: arc + 2.0 * r * math.sin(_degToRad(activeTheta / 2.0)),
        unit: u,
        radiiHighlightSteps: const [1, 3],
        arcHighlightSteps: const [2, 3],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'P_{\\text{sector}} = 2r + l = ${fmt(2 * r)} + $arcDisp = \\mathbf{$perimDisp$uTex}',
        card1Title: 'Two Radii (2r)',
        card1LaTeX: '${fmt(2 * r)}$uTex',
        card2Title: 'Arc Length l',
        card2LaTeX: '$arcDisp$uTex',
        card3Title: 'Total Perimeter',
        card3LaTeX: '\\mathbf{$perimDisp$uTex}',
        bottomSummaryLaTeX:
        'P_{\\text{sector}} = 2r + l = \\mathbf{$perimDisp$uTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: REVERSE SECTOR PERIMETER SOLVER (Find r or θ given P — Example 6)
  // ===========================================================================
  static SectorSegmentPerimResult _solveReverseSectorPerimeter({
    required int variant, // 0 = Find r given P & θ, 1 = Find θ given P & r
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final double pi = _piVal(piMode == 2 ? 0 : piMode);
    final String piTex = _piTex(piMode == 2 ? 0 : piMode);

    if (variant == 0) {
      // Find r given Sector Perimeter P and Central Angle θ (Example 6 & Rev. Ex. 17 #4)
      final double perim = _parsePos(p1Raw, 'Sector Perimeter P ($u)');
      final double theta = _parsePos(p2Raw, 'Central Angle θ (°)');
      if (theta >= 360.0) {
        throw const FormatException('Central angle θ must be strictly less than 360°.');
      }

      // Exact rational bracket when piMode == 0 (22/7) and integer theta!
      String bracketFractionTex = '';
      int bracketNum = 0;
      int bracketDen = 0;
      if (piMode == 0 && (theta - theta.roundToDouble()).abs() < 1e-6) {
        // l = (theta / 360) * 2 * (22 / 7) * r = (44 * theta) / 2520 * r
        final int rawN = 44 * theta.round();
        const int rawD = 2520;
        final int g = _gcd(rawN, rawD);
        final int arcN = rawN ~/ g;
        final int arcD = rawD ~/ g;
        // 2 + arcN / arcD = (2 * arcD + arcN) / arcD
        bracketNum = 2 * arcD + arcN;
        bracketDen = arcD;
        bracketFractionTex =
        'r\\left(2 + \\frac{$arcN}{$arcD}\\right) = \\frac{$bracketNum}{$bracketDen}r';
      }

      final double coeffR = 2.0 + (theta / 360.0) * 2.0 * pi;
      final double r = perim / coeffR;
      final double arc = perim - 2.0 * r;

      final List<SectorSegmentPerimStep> steps = [
        SectorSegmentPerimStep(
          stepNumber: 1,
          ruleUsed: 'Express Arc Length l in Terms of Unknown Radius r',
          title: 'Step 1: Substitute \$\\theta = ${fmt(theta)}^\\circ\$ and \$\\pi = $piTex\$ Into \$l = \\frac{\\theta}{360^\\circ} \\times 2\\pi r\$!',
          description:
          '• **\$l = \\frac{${fmt(theta)}^\\circ}{360^\\circ} \\times 2 \\times $piTex \\times r = ${fmt(coeffR - 2.0, maxDec: 4)}r\$**.',
          mathLinesLaTeX: [
            'l = \\frac{${fmt(theta)}^\\circ}{360^\\circ} \\times 2 \\times $piTex \\times r',
          ],
          isRuleRecall: true,
        ),
        SectorSegmentPerimStep(
          stepNumber: 2,
          ruleUsed: 'Factor Out r in P = 2r + l',
          title: bracketFractionTex.isNotEmpty
              ? 'Step 2: Factor Out \$r\$ → \$P = $bracketFractionTex = ${fmt(perim)}\$!'
              : 'Step 2: Factor Out \$r\$ → \$P = r\\left(2 + ${fmt(coeffR - 2.0, maxDec: 4)}\\right) = ${fmt(coeffR, maxDec: 4)}r = ${fmt(perim)}\$!',
          description:
          '• Substitute into **\$P = 2r + l\$** and factor out **\$r\$** so you can divide cleanly.',
          mathLinesLaTeX: [
            if (bracketFractionTex.isNotEmpty)
              '$bracketFractionTex = ${fmt(perim)}'
            else
              '${fmt(coeffR, maxDec: 4)}r = ${fmt(perim)}',
          ],
        ),
        SectorSegmentPerimStep(
          stepNumber: 3,
          ruleUsed: 'Solve for Radius r',
          title: bracketFractionTex.isNotEmpty
              ? 'Step 3: Multiply by Reciprocal → \$r = \\frac{${fmt(perim)} \\times $bracketDen}{$bracketNum} = ${fmt(r)}$uTex\$!'
              : 'Step 3: Divide Both Sides → \$r = \\frac{${fmt(perim)}}{${fmt(coeffR, maxDec: 4)}} = ${fmt(r)}$uTex\$!',
          description:
          '• **Radius:** **\$r = \\mathbf{${fmt(r)}$uTex}\$** (Diameter **\$d = ${fmt(2 * r)}$uTex\$, Arc Length **\$l = ${fmt(arc)}$uTex\$**) ✓!',
          mathLinesLaTeX: [
            if (bracketFractionTex.isNotEmpty)
              'r = \\frac{${fmt(perim)} \\times $bracketDen}{$bracketNum} = \\mathbf{${fmt(r)}$uTex}'
            else
              'r = \\frac{${fmt(perim)}}{${fmt(coeffR, maxDec: 4)}} = \\mathbf{${fmt(r)}$uTex}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Find Radius from Sector Perimeter: } P = ${fmt(perim)}$uTex, \\; \\theta = ${fmt(theta)}^\\circ';
      return SectorSegmentPerimResult(
        perimMode: 1,
        ruleRecallTitle: 'Factoring Trick: P = r(2 + θπ / 180°)',
        ruleRecallBody:
        'Because both **\$2r\$** and **\$l\$** contain **\$r\$**, factor out **\$r\$** first (**\$P = r(2 + \\frac{\\theta}{360^\\circ}\\cdot 2\\pi)\$**) and divide **\$P\$** by the bracket!',
        finalAnswersLaTeX: {
          'Radius (r)': '\\mathbf{${fmt(r)}$uTex}',
          'Diameter (d)': '${fmt(2 * r)}$uTex',
          'Arc Length (l)': '${fmt(arc)}$uTex',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; r = \\mathbf{${fmt(r)}$uTex}',
        ]),
        steps: steps,
        canvasData: SectorSegmentPerimCanvasData(
          totalSteps: steps.length,
          visualKind: SectorSegmentVisualKind.sector,
          radiusVal: r,
          centralAngleDeg: theta,
          arcVal: arc,
          chordVal: 2.0 * r * math.sin(_degToRad(theta / 2.0)),
          perpDistVal: r * math.cos(_degToRad(theta / 2.0)),
          sectorPerimVal: perim,
          segmentPerimVal: arc + 2.0 * r * math.sin(_degToRad(theta / 2.0)),
          unit: u,
          radiiHighlightSteps: const [2, 3],
          arcHighlightSteps: const [1, 3],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'P = 2r + l = ${fmt(perim)}$uTex \\implies r = \\mathbf{${fmt(r)}$uTex}',
          card1Title: 'Given Perim P',
          card1LaTeX: '${fmt(perim)}$uTex',
          card2Title: 'Angle θ',
          card2LaTeX: '${fmt(theta)}^\\circ',
          card3Title: 'Radius r',
          card3LaTeX: '\\mathbf{${fmt(r)}$uTex}',
          bottomSummaryLaTeX: 'r = \\mathbf{${fmt(r)}$uTex} \\quad (d = ${fmt(2 * r)}$uTex)',
        ),
      );
    }

    // Variant 1: Find Central Angle θ given Sector Perimeter P and Radius r
    final double perim = _parsePos(p1Raw, 'Sector Perimeter P ($u)');
    final double r = _parsePos(p2Raw, 'Radius r ($u)');
    final double twoR = 2.0 * r;
    if (perim <= twoR + 1e-6) {
      throw FormatException(
        'Sector perimeter P (${fmt(perim)} $u) must be strictly greater than the two radii 2r (${fmt(twoR)} $u)!',
      );
    }
    final double arc = perim - twoR;
    final double circ = 2.0 * pi * r;
    if (arc >= circ - 1e-6) {
      throw FormatException(
        'Remaining arc length l = P − 2r (${fmt(arc)} $u) exceeds the full circumference 2πr (${fmt(circ)} $u)!',
      );
    }
    final double theta = (arc * 360.0) / circ;

    final List<SectorSegmentPerimStep> steps = [
      SectorSegmentPerimStep(
        stepNumber: 1,
        ruleUsed: 'Subtract Two Straight Radii (2r) to Isolate Arc Length l',
        title: 'Step 1: Subtract \$2r = ${fmt(twoR)}$uTex\$ from Perimeter \$P = ${fmt(perim)}$uTex\$ → Arc \$l = ${fmt(arc)}$uTex\$!',
        description:
        '• Since **\$P_{\\text{sector}} = 2r + l\$**: **\$l = P - 2r = ${fmt(perim)} - 2(${fmt(r)}) = ${fmt(perim)} - ${fmt(twoR)} = \\mathbf{${fmt(arc)}$uTex}\$**.',
        mathLinesLaTeX: [
          'l = P - 2r = ${fmt(perim)} - ${fmt(twoR)} = \\mathbf{${fmt(arc)}$uTex}',
        ],
        isRuleRecall: true,
      ),
      SectorSegmentPerimStep(
        stepNumber: 2,
        ruleUsed: 'Solve for Central Angle θ = (l × 360°) ÷ (2πr)',
        title: 'Step 2: Substitute \$l = ${fmt(arc)}$uTex\$ and \$2\\pi r = ${fmt(circ)}$uTex\$ → \$\\theta = ${fmt(theta, maxDec: 1)}^\\circ\$!',
        description:
        '• **\$\\theta = \\frac{l \\times 360^\\circ}{2\\pi r} = \\frac{${fmt(arc)} \\times 360^\\circ}{2 \\times $piTex \\times ${fmt(r)}} = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ}\$** ✓!',
        mathLinesLaTeX: [
          '\\theta = \\frac{${fmt(arc)} \\times 360^\\circ}{${fmt(circ)}} = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Find Angle from Sector Perimeter: } P = ${fmt(perim)}$uTex, \\; r = ${fmt(r)}$uTex';
    return SectorSegmentPerimResult(
      perimMode: 1,
      ruleRecallTitle: 'Two-Step Angle Solver: First Isolate l = P − 2r, Then Find θ!',
      ruleRecallBody:
      'Never divide total sector perimeter **\$P\$** directly by **\$2\\pi r\$** — subtract the two straight radii **\$2r\$** first to isolate the curved arc **\$l\$**!',
      finalAnswersLaTeX: {
        'Arc Length (l = P − 2r)': '${fmt(arc)}$uTex',
        'Central Angle (θ)': '\\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
        'Nearest Degree': '\\mathbf{${theta.round()}^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\theta = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
      ]),
      steps: steps,
      canvasData: SectorSegmentPerimCanvasData(
        totalSteps: steps.length,
        visualKind: SectorSegmentVisualKind.sector,
        radiusVal: r,
        centralAngleDeg: theta,
        arcVal: arc,
        chordVal: 2.0 * r * math.sin(_degToRad(theta / 2.0)),
        perpDistVal: r * math.cos(_degToRad(theta / 2.0)),
        sectorPerimVal: perim,
        segmentPerimVal: arc + 2.0 * r * math.sin(_degToRad(theta / 2.0)),
        unit: u,
        radiiHighlightSteps: const [1],
        arcHighlightSteps: const [1, 2],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'l = ${fmt(arc)}$uTex \\implies \\theta = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
        card1Title: 'Arc Length l',
        card1LaTeX: '${fmt(arc)}$uTex',
        card2Title: 'Radius r',
        card2LaTeX: '${fmt(r)}$uTex',
        card3Title: 'Angle θ',
        card3LaTeX: '\\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
        bottomSummaryLaTeX: '\\theta = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: CHORD LENGTH & DISTANCE-FROM-CENTRE STUDIO (Fixed Fig. 17.18!)
  // ===========================================================================
  static SectorSegmentPerimResult _solveChordStudio({
    required int variant, // 0 = Forward (r & α), 1 = Reverse from Chord c, 2 = Reverse from Dist d
    required String u,
    required String p1Raw,
    required String p2Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final double r = _parsePos(p1Raw, 'Radius r ($u)');

    if (variant == 0) {
      // Forward: given r and central angle α -> find chord PQ and perpendicular distance OR
      final double alpha = _parsePos(p2Raw, 'Central Angle α (°)');
      if (alpha >= 360.0) {
        throw const FormatException('Central angle α must be strictly less than 360°.');
      }
      // Note: for reflex angle α > 180°, chord subtends 360° - α on the minor side
      final double chordAngle = alpha <= 180.0 ? alpha : (360.0 - alpha);
      final double halfDeg = chordAngle / 2.0;
      final double halfChord = r * math.sin(_degToRad(halfDeg));
      final double chord = 2.0 * halfChord;
      final double perpDist = r * math.cos(_degToRad(halfDeg));
      final String? surdTex = _exactChordSurdLaTeX(2.0 * r, halfDeg);

      final List<SectorSegmentPerimStep> steps = [
        SectorSegmentPerimStep(
          stepNumber: 1,
          ruleUsed: 'Bisect Isosceles △POQ With Perpendicular OR ⊥ PQ',
          title: 'Step 1: Drop Perpendicular Bisector \$OR \\perp PQ\$ → Half-Angle \$\\frac{\\alpha}{2} = \\frac{${fmt(chordAngle)}^\\circ}{2} = ${fmt(halfDeg)}^\\circ\$!',
          description:
          '• In isosceles **\$\\triangle POQ\$** (**\$OP = OQ = r = ${fmt(r)}$uTex\$**), dropping **\$OR \\perp PQ\$** bisects both the central angle and the chord (**\$PQ = 2QR\$**).\n'
              '• In right-angled **\$\\triangle QOR\$**: **\$\\angle QOR = \\frac{${fmt(chordAngle)}^\\circ}{2} = \\mathbf{${fmt(halfDeg)}^\\circ}\$** and **\$\\sin(${fmt(halfDeg)}^\\circ) = \\frac{QR}{OQ} = \\frac{QR}{r}\$**.',
          mathLinesLaTeX: [
            '\\angle QOR = \\frac{${fmt(chordAngle)}^\\circ}{2} = \\mathbf{${fmt(halfDeg)}^\\circ}, \\qquad QR = r\\sin\\left(\\frac{\\alpha}{2}\\right)',
          ],
          isRuleRecall: true,
        ),
        SectorSegmentPerimStep(
          stepNumber: 2,
          ruleUsed: 'Chord Length Formula: PQ = 2r sin(α / 2)',
          title: 'Step 2: Double Half-Chord \$QR\$ → Chord \$PQ = 2(${fmt(r)})\\sin ${fmt(halfDeg)}^\\circ = ${fmt(chord)}$uTex\$!',
          description:
          '• **Half-Chord:** **\$QR = ${fmt(r)} \\times \\sin ${fmt(halfDeg)}^\\circ = ${fmt(r)} \\times ${fmt(math.sin(_degToRad(halfDeg)), maxDec: 4)} = ${fmt(halfChord)}$uTex\$**.\n'
              '• **Full Chord:** **\$PQ = 2QR = 2(${fmt(r)})\\sin ${fmt(halfDeg)}^\\circ = ${surdTex != null ? "$surdTex \\approx " : ""}\\mathbf{${fmt(chord)}$uTex}\$**.',
          mathLinesLaTeX: [
            'PQ = 2r\\sin\\left(\\frac{\\alpha}{2}\\right) = ${fmt(2 * r)}\\sin ${fmt(halfDeg)}^\\circ = ${surdTex != null ? "$surdTex \\approx " : ""}\\mathbf{${fmt(chord)}$uTex}',
          ],
        ),
        SectorSegmentPerimStep(
          stepNumber: 3,
          ruleUsed: 'Perpendicular Distance from Centre: OR = r cos(α / 2)',
          title: 'Step 3: Find Distance from Centre \$OR = ${fmt(r)}\\cos ${fmt(halfDeg)}^\\circ = ${fmt(perpDist)}$uTex\$!',
          description:
          '• In the same right-angled **\$\\triangle QOR\$**: **\$OR = r\\cos ${fmt(halfDeg)}^\\circ = ${fmt(r)} \\times ${fmt(math.cos(_degToRad(halfDeg)), maxDec: 4)} = \\mathbf{${fmt(perpDist)}$uTex}\$** ✓!',
          mathLinesLaTeX: [
            'OR = r\\cos ${fmt(halfDeg)}^\\circ = \\mathbf{${fmt(perpDist)}$uTex}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Chord Length Proof: } r = ${fmt(r)}$uTex, \\; \\alpha = ${fmt(chordAngle)}^\\circ';
      return SectorSegmentPerimResult(
        perimMode: 2,
        ruleRecallTitle: 'Clean Chord Derivation: PQ = 2r sin(α / 2)',
        ruleRecallBody:
        'Dropping **\$OR \\perp PQ\$** splits isosceles **\$\\triangle POQ\$** into two right-angled triangles with angle **\$\\frac{\\alpha}{2}\$** and hypotenuse **\$r\$**, giving **\$QR = r\\sin(\\frac{\\alpha}{2})\$** and **\$PQ = 2r\\sin(\\frac{\\alpha}{2})\$**!',
        finalAnswersLaTeX: {
          'Half-Chord (QR)': '${fmt(halfChord)}$uTex',
          'Full Chord (PQ)': surdTex != null
              ? '$surdTex \\approx \\mathbf{${fmt(chord)}$uTex}'
              : '\\mathbf{${fmt(chord)}$uTex}',
          'Distance from Centre (OR)': '${fmt(perpDist)}$uTex',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\text{Chord } PQ = \\mathbf{${fmt(chord)}$uTex}, \\qquad OR = \\mathbf{${fmt(perpDist)}$uTex}',
        ]),
        steps: steps,
        canvasData: SectorSegmentPerimCanvasData(
          totalSteps: steps.length,
          visualKind: SectorSegmentVisualKind.chord,
          radiusVal: r,
          centralAngleDeg: chordAngle,
          arcVal: (chordAngle / 360.0) * 2.0 * math.pi * r,
          chordVal: chord,
          perpDistVal: perpDist,
          sectorPerimVal: 2.0 * r + (chordAngle / 360.0) * 2.0 * math.pi * r,
          segmentPerimVal: chord + (chordAngle / 360.0) * 2.0 * math.pi * r,
          unit: u,
          chordHighlightSteps: const [2],
          bisectorHighlightSteps: const [1, 3],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'PQ = 2r\\sin(${fmt(halfDeg)}^\\circ) = \\mathbf{${fmt(chord)}$uTex}',
          card1Title: 'Half-Angle α/2',
          card1LaTeX: '${fmt(halfDeg)}^\\circ',
          card2Title: 'Chord PQ',
          card2LaTeX: '\\mathbf{${fmt(chord)}$uTex}',
          card3Title: 'Centre Dist OR',
          card3LaTeX: '${fmt(perpDist)}$uTex',
          bottomSummaryLaTeX:
          '\\text{Chord } PQ = \\mathbf{${fmt(chord)}$uTex} \\quad | \\quad OR = ${fmt(perpDist)}$uTex',
        ),
      );
    }

    if (variant == 1) {
      // Reverse from Chord Length c (Rev. Ex. 17 #16: r = 10.4, c = 14.8 -> α = 90.7°)
      final double chord = _parsePos(p2Raw, 'Chord Length PQ ($u)');
      if (chord > 2.0 * r + 1e-6) {
        throw FormatException(
          'A chord (${fmt(chord)} $u) can NEVER be longer than the diameter 2r (${fmt(2 * r)} $u)!',
        );
      }
      final double halfChord = chord / 2.0;
      final double sinHalf = (halfChord / r).clamp(0.0, 1.0);
      final double halfDeg = _radToDeg(math.asin(sinHalf));
      final double alpha = 2.0 * halfDeg;
      final double perpDist = math.sqrt(math.max(0.0, r * r - halfChord * halfChord));

      final List<SectorSegmentPerimStep> steps = [
        SectorSegmentPerimStep(
          stepNumber: 1,
          ruleUsed: 'Bisect Chord PQ → Right Triangle with Hypotenuse r',
          title: 'Step 1: Halve Chord \$PQ = ${fmt(chord)}$uTex\$ → \$QR = \\frac{${fmt(chord)}}{2} = ${fmt(halfChord)}$uTex\$!',
          description:
          '• Perpendicular **\$OR \\perp PQ\$** cuts the chord into two equal halves: **\$QR = \\frac{${fmt(chord)}}{2} = \\mathbf{${fmt(halfChord)}$uTex}\$**.',
          mathLinesLaTeX: [
            'QR = \\frac{${fmt(chord)}}{2} = \\mathbf{${fmt(halfChord)}$uTex}',
          ],
          isRuleRecall: true,
        ),
        SectorSegmentPerimStep(
          stepNumber: 2,
          ruleUsed: 'Inverse Sine for Half-Angle α/2, Then Double for α',
          title: 'Step 2: Solve \$\\sin\\left(\\frac{\\alpha}{2}\\right) = \\frac{${fmt(halfChord)}}{${fmt(r)}} = ${fmt(sinHalf, maxDec: 4)}\$ → \$\\alpha = ${fmt(alpha, maxDec: 1)}^\\circ\$!',
          description:
          '• **\$\\frac{\\alpha}{2} = \\sin^{-1}(${fmt(sinHalf, maxDec: 4)}) = ${fmt(halfDeg, maxDec: 2)}^\\circ\$**.\n'
              '• Double to get full angle at centre: **\$\\alpha = 2 \\times ${fmt(halfDeg, maxDec: 2)}^\\circ = \\mathbf{${fmt(alpha, maxDec: 1)}^\\circ}\$** (Distance from centre **\$OR = \\sqrt{${fmt(r)}^2 - ${fmt(halfChord)}^2} = ${fmt(perpDist)}$uTex\$**) ✓!',
          mathLinesLaTeX: [
            '\\frac{\\alpha}{2} = \\sin^{-1}\\left(\\frac{${fmt(halfChord)}}{${fmt(r)}}\\right) = ${fmt(halfDeg, maxDec: 2)}^\\circ',
            '\\alpha = 2(${fmt(halfDeg, maxDec: 2)}^\\circ) = \\mathbf{${fmt(alpha, maxDec: 1)}^\\circ}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Find Angle from Chord: } r = ${fmt(r)}$uTex, \\; PQ = ${fmt(chord)}$uTex';
      return SectorSegmentPerimResult(
        perimMode: 2,
        ruleRecallTitle: 'Angle Subtended by a Chord: α = 2 sin⁻¹(Chord ÷ 2r)',
        ruleRecallBody:
        'Always halve the chord first (**\$QR = c/2\$**), find **\$\\frac{\\alpha}{2} = \\sin^{-1}(QR / r)\$**, and multiply by **2** for the full central angle **\$\\alpha\$**!',
        finalAnswersLaTeX: {
          'Half-Angle (α / 2)': '${fmt(halfDeg, maxDec: 2)}^\\circ',
          'Central Angle (α)': '\\mathbf{${fmt(alpha, maxDec: 1)}^\\circ}',
          'Centre Distance (OR)': '${fmt(perpDist)}$uTex',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; \\alpha = \\mathbf{${fmt(alpha, maxDec: 1)}^\\circ}',
        ]),
        steps: steps,
        canvasData: SectorSegmentPerimCanvasData(
          totalSteps: steps.length,
          visualKind: SectorSegmentVisualKind.chord,
          radiusVal: r,
          centralAngleDeg: alpha,
          arcVal: (alpha / 360.0) * 2.0 * math.pi * r,
          chordVal: chord,
          perpDistVal: perpDist,
          sectorPerimVal: 2.0 * r + (alpha / 360.0) * 2.0 * math.pi * r,
          segmentPerimVal: chord + (alpha / 360.0) * 2.0 * math.pi * r,
          unit: u,
          chordHighlightSteps: const [1],
          bisectorHighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX: '\\alpha = 2\\sin^{-1}(${fmt(sinHalf, maxDec: 4)}) = \\mathbf{${fmt(alpha, maxDec: 1)}^\\circ}',
          card1Title: 'Half-Chord QR',
          card1LaTeX: '${fmt(halfChord)}$uTex',
          card2Title: 'Central Angle α',
          card2LaTeX: '\\mathbf{${fmt(alpha, maxDec: 1)}^\\circ}',
          card3Title: 'Centre Dist OR',
          card3LaTeX: '${fmt(perpDist)}$uTex',
          bottomSummaryLaTeX: '\\alpha = \\mathbf{${fmt(alpha, maxDec: 1)}^\\circ}',
        ),
      );
    }

    // Variant 2: Reverse from Distance from Centre d = OR (Rev. Ex. 17 #17: r = 12, d = 3 -> α = 151°)
    final double dist = _parsePos(p2Raw, 'Distance from Centre OR ($u)');
    if (dist >= r) {
      throw FormatException(
        'Distance from centre OR (${fmt(dist)} $u) must be strictly less than the radius r (${fmt(r)} $u)!',
      );
    }
    final double cosHalf = (dist / r).clamp(0.0, 1.0);
    final double halfDeg = _radToDeg(math.acos(cosHalf));
    final double alpha = 2.0 * halfDeg;
    final double halfChord = math.sqrt(r * r - dist * dist);
    final double chord = 2.0 * halfChord;

    final List<SectorSegmentPerimStep> steps = [
      SectorSegmentPerimStep(
        stepNumber: 1,
        ruleUsed: 'Use Cosine in Right-Angled △QOR: cos(α/2) = OR / r',
        title: 'Step 1: Set Up \$\\cos\\left(\\frac{\\alpha}{2}\\right) = \\frac{OR}{r} = \\frac{${fmt(dist)}}{${fmt(r)}} = ${fmt(cosHalf, maxDec: 4)}\$!',
        description:
        '• In right-angled **\$\\triangle QOR\$**, **\$OR = ${fmt(dist)}$uTex\$** is **adjacent** to **\$\\frac{\\alpha}{2}\$** and radius **\$OQ = ${fmt(r)}$uTex\$** is the **hypotenuse**.',
        mathLinesLaTeX: [
          '\\cos\\left(\\frac{\\alpha}{2}\\right) = \\frac{${fmt(dist)}}{${fmt(r)}} = ${fmt(cosHalf, maxDec: 4)}',
        ],
        isRuleRecall: true,
      ),
      SectorSegmentPerimStep(
        stepNumber: 2,
        ruleUsed: 'Inverse Cosine & Pythagoras for Chord Length',
        title: 'Step 2: Find \$\\frac{\\alpha}{2} = ${fmt(halfDeg, maxDec: 2)}^\\circ\$ → Central Angle \$\\alpha = ${fmt(alpha, maxDec: 1)}^\\circ\$ (Chord \$PQ = ${fmt(chord)}$uTex\$)!',
        description:
        '• **\$\\frac{\\alpha}{2} = \\cos^{-1}(${fmt(cosHalf, maxDec: 4)}) = ${fmt(halfDeg, maxDec: 2)}^\\circ \\implies \\alpha = \\mathbf{${fmt(alpha, maxDec: 1)}^\\circ}\$**.\n'
            '• **Chord Length:** **\$PQ = 2\\sqrt{${fmt(r)}^2 - ${fmt(dist)}^2} = 2\\sqrt{${fmt(r * r - dist * dist)}} = \\mathbf{${fmt(chord)}$uTex}\$** ✓!',
        mathLinesLaTeX: [
          '\\alpha = 2(${fmt(halfDeg, maxDec: 2)}^\\circ) = \\mathbf{${fmt(alpha, maxDec: 1)}^\\circ}',
          'PQ = 2\\sqrt{${fmt(r)}^2 - ${fmt(dist)}^2} = \\mathbf{${fmt(chord)}$uTex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Chord & Angle from Distance: } r = ${fmt(r)}$uTex, \\; OR = ${fmt(dist)}$uTex';
    return SectorSegmentPerimResult(
      perimMode: 2,
      ruleRecallTitle: 'Distance-From-Centre Rule: cos(α / 2) = d ÷ r',
      ruleRecallBody:
      'When given distance **\$d = OR\$** from the centre to the chord, **\$\\cos(\\frac{\\alpha}{2}) = \\frac{d}{r}\$** gives the half-angle and **\$PQ = 2\\sqrt{r^2 - d^2}\$** gives the chord!',
      finalAnswersLaTeX: {
        'Central Angle (α)': '\\mathbf{${fmt(alpha, maxDec: 1)}^\\circ}',
        'Nearest Degree': '\\mathbf{${alpha.round()}^\\circ}',
        'Chord Length (PQ)': '\\mathbf{${fmt(chord)}$uTex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\alpha = \\mathbf{${fmt(alpha, maxDec: 1)}^\\circ}, \\qquad PQ = \\mathbf{${fmt(chord)}$uTex}',
      ]),
      steps: steps,
      canvasData: SectorSegmentPerimCanvasData(
        totalSteps: steps.length,
        visualKind: SectorSegmentVisualKind.chord,
        radiusVal: r,
        centralAngleDeg: alpha,
        arcVal: (alpha / 360.0) * 2.0 * math.pi * r,
        chordVal: chord,
        perpDistVal: dist,
        sectorPerimVal: 2.0 * r + (alpha / 360.0) * 2.0 * math.pi * r,
        segmentPerimVal: chord + (alpha / 360.0) * 2.0 * math.pi * r,
        unit: u,
        chordHighlightSteps: const [2],
        bisectorHighlightSteps: const [1],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\alpha = \\mathbf{${fmt(alpha, maxDec: 1)}^\\circ} \\quad | \\quad PQ = \\mathbf{${fmt(chord)}$uTex}',
        card1Title: 'Distance OR',
        card1LaTeX: '${fmt(dist)}$uTex',
        card2Title: 'Central Angle α',
        card2LaTeX: '\\mathbf{${fmt(alpha, maxDec: 1)}^\\circ}',
        card3Title: 'Chord PQ',
        card3LaTeX: '\\mathbf{${fmt(chord)}$uTex}',
        bottomSummaryLaTeX:
        '\\alpha = \\mathbf{${fmt(alpha, maxDec: 1)}^\\circ}, \\quad PQ = \\mathbf{${fmt(chord)}$uTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: PERIMETER OF A SEGMENT (MINOR & MAJOR — Example 7, Ex. 17.3 #4–6)
  // ===========================================================================
  static SectorSegmentPerimResult _solveSegmentPerimeter({
    required bool isMajor,
    required bool useDiameter,
    required int piMode,
    required String u,
    required String radOrDiamRaw,
    required String angleRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final double rawDim = _parsePos(
      radOrDiamRaw,
      useDiameter ? 'Diameter d ($u)' : 'Radius r ($u)',
    );
    final double givenAlpha = _parsePos(angleRaw, 'Central Angle α (°)');
    if (givenAlpha >= 360.0) {
      throw const FormatException('Central angle α must be strictly less than 360°.');
    }

    final double r = useDiameter ? rawDim / 2.0 : rawDim;
    final double arcAngle = isMajor ? (360.0 - givenAlpha) : givenAlpha;
    final double chordAngle = givenAlpha <= 180.0 ? givenAlpha : (360.0 - givenAlpha);
    final double halfDeg = chordAngle / 2.0;

    final double pi = _piVal(piMode);
    final double arc = (arcAngle / 360.0) * 2.0 * pi * r;
    final double chord = 2.0 * r * math.sin(_degToRad(halfDeg));
    final double perim = arc + chord;

    final frac = _reduceAngleFraction(arcAngle);
    final bool hasReducedFrac = frac.den > 0 && frac.den < 360;
    final String fracTex = hasReducedFrac
        ? '\\frac{${frac.num}}{${frac.den}}'
        : '\\frac{${fmt(arcAngle)}^\\circ}{360^\\circ}';

    final String arcDisp = _fmtPiQty((arcAngle / 360.0) * 2.0 * r, piMode);
    final String? chordSurd = _exactChordSurdLaTeX(2.0 * r, halfDeg);

    final List<SectorSegmentPerimStep> steps = [
      SectorSegmentPerimStep(
        stepNumber: 1,
        ruleUsed: 'Perimeter of a Segment = Curved Arc (l) + Straight Chord (c)',
        title: 'Step 1: Recall Segment Boundary → \$P_{\\text{segment}} = \\text{Arc } l + \\text{Chord } PQ = \\frac{${fmt(arcAngle)}^\\circ}{360^\\circ}(2\\pi r) + 2r\\sin\\left(\\frac{${fmt(chordAngle)}^\\circ}{2}\\right)\$!',
        description:
        '${useDiameter ? '• Convert diameter to radius: **\$r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.\n' : ''}'
            '• **Exam Guardrail:** Unlike a sector, a segment does **NOT** include the two radii! Its boundary consists solely of the **curved arc** and the **straight chord**.',
        mathLinesLaTeX: [
          'P_{\\text{segment}} = \\frac{${fmt(arcAngle)}^\\circ}{360^\\circ} \\times 2\\pi r + 2r\\sin(${fmt(halfDeg)}^\\circ)',
        ],
        isRuleRecall: true,
      ),
      SectorSegmentPerimStep(
        stepNumber: 2,
        ruleUsed: 'Compute Curved Arc Length l',
        title: 'Step 2: Calculate Curved Arc Length \$l = $fracTex \\times 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = $arcDisp$uTex\$!',
        description:
        '• **Arc Length:** **\$l = $fracTex \\times 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = \\mathbf{$arcDisp$uTex}\$**.',
        mathLinesLaTeX: [
          'l = $fracTex \\times 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = \\mathbf{$arcDisp$uTex}',
        ],
      ),
      SectorSegmentPerimStep(
        stepNumber: 3,
        ruleUsed: 'Compute Straight Chord Length PQ = 2r sin(α / 2)',
        title: 'Step 3: Calculate Straight Chord \$PQ = 2(${fmt(r)})\\sin ${fmt(halfDeg)}^\\circ = ${fmt(chord)}$uTex\$!',
        description:
        '• **Half-Angle:** **\$\\frac{${fmt(chordAngle)}^\\circ}{2} = ${fmt(halfDeg)}^\\circ\$**.\n'
            '• **Chord Length:** **\$PQ = ${fmt(2 * r)} \\times \\sin ${fmt(halfDeg)}^\\circ = ${chordSurd != null ? "$chordSurd \\approx " : ""}\\mathbf{${fmt(chord)}$uTex}\$**.',
        mathLinesLaTeX: [
          'PQ = 2(${fmt(r)})\\sin ${fmt(halfDeg)}^\\circ = ${chordSurd != null ? "$chordSurd \\approx " : ""}\\mathbf{${fmt(chord)}$uTex}',
        ],
      ),
      SectorSegmentPerimStep(
        stepNumber: 4,
        ruleUsed: 'Sum Arc + Chord → Segment Perimeter',
        title: 'Step 4: Add Arc & Chord → \$P_{\\text{segment}} = $arcDisp + ${fmt(chord)} = ${fmt(perim)}$uTex\$!',
        description:
        '• **Total Segment Perimeter:** **\$P_{\\text{segment}} = $arcDisp + ${fmt(chord)} = \\mathbf{${fmt(perim)}$uTex}\$** ✓!',
        mathLinesLaTeX: [
          'P_{\\text{segment}} = $arcDisp + ${fmt(chord)} = \\mathbf{${fmt(perim)}$uTex}',
        ],
      ),
    ];

    final String titlePrefix =
    isMajor ? 'Major Segment Perimeter' : 'Minor Segment Perimeter';
    final String hTex =
        '\\textbf{$titlePrefix: } r = ${fmt(r)}$uTex, \\; \\alpha = ${fmt(givenAlpha)}^\\circ';
    return SectorSegmentPerimResult(
      perimMode: 3,
      ruleRecallTitle: 'Segment Perimeter = Arc + Chord (NO Radii!)',
      ruleRecallBody:
      'A segment is cut off by a **chord**, not two radii: **\$P_{\\text{segment}} = \\frac{\\theta}{360^\\circ}(2\\pi r) + 2r\\sin(\\frac{\\alpha}{2})\$**.',
      finalAnswersLaTeX: {
        'Curved Arc (l)': '$arcDisp$uTex',
        'Straight Chord (PQ)': chordSurd != null
            ? '$chordSurd \\approx ${fmt(chord)}$uTex'
            : '${fmt(chord)}$uTex',
        'Segment Perimeter': '\\mathbf{${fmt(perim)}$uTex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; P_{\\text{segment}} = \\mathbf{${fmt(perim)}$uTex}',
      ]),
      steps: steps,
      canvasData: SectorSegmentPerimCanvasData(
        totalSteps: steps.length,
        visualKind: SectorSegmentVisualKind.segment,
        radiusVal: r,
        centralAngleDeg: arcAngle,
        isMajor: isMajor,
        arcVal: arc,
        chordVal: chord,
        perpDistVal: r * math.cos(_degToRad(halfDeg)),
        sectorPerimVal: 2.0 * r + arc,
        segmentPerimVal: perim,
        unit: u,
        arcHighlightSteps: const [2, 4],
        chordHighlightSteps: const [3, 4],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'P_{\\text{segment}} = l + PQ = $arcDisp + ${fmt(chord)} = \\mathbf{${fmt(perim)}$uTex}',
        card1Title: 'Arc Length l',
        card1LaTeX: '$arcDisp$uTex',
        card2Title: 'Chord PQ',
        card2LaTeX: '${fmt(chord)}$uTex',
        card3Title: 'Segment Perim',
        card3LaTeX: '\\mathbf{${fmt(perim)}$uTex}',
        bottomSummaryLaTeX:
        'P_{\\text{segment}} = l + PQ = \\mathbf{${fmt(perim)}$uTex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: SECTOR VS. SEGMENT SIDE-BY-SIDE COMPARATOR (Ex. 17.3 #7)
  // ===========================================================================
  static SectorSegmentPerimResult _solveComparator({
    required bool useDiameter,
    required int piMode,
    required String u,
    required String radOrDiamRaw,
    required String angleRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final double rawDim = _parsePos(
      radOrDiamRaw,
      useDiameter ? 'Diameter d ($u)' : 'Radius r ($u)',
    );
    final double alpha = _parsePos(angleRaw, 'Central Angle α (°)');
    if (alpha >= 180.0) {
      throw const FormatException('Please enter an angle α strictly between 0° and 180° for minor comparison.');
    }

    final double r = useDiameter ? rawDim / 2.0 : rawDim;
    final double pi = _piVal(piMode);
    final double halfDeg = alpha / 2.0;
    final double chord = 2.0 * r * math.sin(_degToRad(halfDeg));
    final double arc = (alpha / 360.0) * 2.0 * pi * r;
    final double sectorPerim = 2.0 * r + arc;
    final double segmentPerim = chord + arc;
    final double diff = sectorPerim - segmentPerim;

    final List<SectorSegmentPerimStep> steps = [
      SectorSegmentPerimStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Straight Chord PQ = 2r sin(α / 2)',
        title: 'Step 1: Compute Straight Chord \$PQ = 2(${fmt(r)})\\sin ${fmt(halfDeg)}^\\circ = ${fmt(chord)}$uTex\$!',
        description:
        '• **Chord Length:** **\$PQ = ${fmt(2 * r)}\\sin ${fmt(halfDeg)}^\\circ = \\mathbf{${fmt(chord)}$uTex}\$**.',
        mathLinesLaTeX: [
          'PQ = 2(${fmt(r)})\\sin ${fmt(halfDeg)}^\\circ = \\mathbf{${fmt(chord)}$uTex}',
        ],
        isRuleRecall: true,
      ),
      SectorSegmentPerimStep(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Shared Curved Arc PQ = (α / 360°) × 2πr',
        title: 'Step 2: Compute Shared Curved Arc \$l = \\frac{${fmt(alpha)}^\\circ}{360^\\circ} \\times 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = ${fmt(arc)}$uTex\$!',
        description:
        '• Both the sector and the segment share the **exact same curved arc**: **\$l = \\mathbf{${fmt(arc)}$uTex}\$**.',
        mathLinesLaTeX: [
          'l = \\frac{${fmt(alpha)}^\\circ}{360^\\circ} \\times 2 \\times ${_piTex(piMode)} \\times ${fmt(r)} = \\mathbf{${fmt(arc)}$uTex}',
        ],
      ),
      SectorSegmentPerimStep(
        stepNumber: 3,
        ruleUsed: 'Step 3 — Compare Sector Perimeter (2r + l) vs. Segment Perimeter (PQ + l)',
        title: 'Step 3: Sector Perim = **\$${fmt(sectorPerim)}$uTex\$** vs. Segment Perim = **\$${fmt(segmentPerim)}$uTex\$** (Difference = \$2r - PQ = ${fmt(diff)}$uTex\$)!',
        description:
        '• **Perimeter of Sector:** **\$2r + l = ${fmt(2 * r)} + ${fmt(arc)} = \\mathbf{${fmt(sectorPerim)}$uTex}\$**.\n'
            '• **Perimeter of Segment:** **\$PQ + l = ${fmt(chord)} + ${fmt(arc)} = \\mathbf{${fmt(segmentPerim)}$uTex}\$**.\n'
            '• **Why Sector > Segment:** By the triangle inequality in **\$\\triangle POQ\$**, **\$OP + OQ = ${fmt(2 * r)}$uTex > PQ = ${fmt(chord)}$uTex\$** by **\$${fmt(diff)}$uTex\$** ✓!',
        mathLinesLaTeX: [
          'P_{\\text{sector}} = 2(${fmt(r)}) + ${fmt(arc)} = \\mathbf{${fmt(sectorPerim)}$uTex}',
          'P_{\\text{segment}} = ${fmt(chord)} + ${fmt(arc)} = \\mathbf{${fmt(segmentPerim)}$uTex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Sector vs. Segment Comparator: } r = ${fmt(r)}$uTex, \\; \\alpha = ${fmt(alpha)}^\\circ';
    return SectorSegmentPerimResult(
      perimMode: 4,
      ruleRecallTitle: 'Sector vs. Segment: Same Curved Arc l, Different Straight Edges!',
      ruleRecallBody:
      'Both share the curved arc **\$l\$**, so **\$P_{\\text{sector}} - P_{\\text{segment}} = (2r + l) - (PQ + l) = 2r - PQ > 0\$** always!',
      finalAnswersLaTeX: {
        'Chord (PQ)': '${fmt(chord)}$uTex',
        'Arc (l)': '${fmt(arc)}$uTex',
        'Sector Perimeter': '\\mathbf{${fmt(sectorPerim)}$uTex}',
        'Segment Perimeter': '\\mathbf{${fmt(segmentPerim)}$uTex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'P_{\\text{sector}} = \\mathbf{${fmt(sectorPerim)}$uTex}, \\qquad P_{\\text{segment}} = \\mathbf{${fmt(segmentPerim)}$uTex}',
      ]),
      steps: steps,
      canvasData: SectorSegmentPerimCanvasData(
        totalSteps: steps.length,
        visualKind: SectorSegmentVisualKind.comparator,
        radiusVal: r,
        centralAngleDeg: alpha,
        arcVal: arc,
        chordVal: chord,
        perpDistVal: r * math.cos(_degToRad(halfDeg)),
        sectorPerimVal: sectorPerim,
        segmentPerimVal: segmentPerim,
        unit: u,
        radiiHighlightSteps: const [3],
        arcHighlightSteps: const [2],
        chordHighlightSteps: const [1, 3],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'P_{\\text{sector}} = ${fmt(sectorPerim)}$uTex \\quad | \\quad P_{\\text{segment}} = ${fmt(segmentPerim)}$uTex',
        card1Title: 'Chord & Arc',
        card1LaTeX: '${fmt(chord)}, \\; ${fmt(arc)}',
        card2Title: 'Sector Perim',
        card2LaTeX: '\\mathbf{${fmt(sectorPerim)}$uTex}',
        card3Title: 'Segment Perim',
        card3LaTeX: '\\mathbf{${fmt(segmentPerim)}$uTex}',
        bottomSummaryLaTeX:
        'P_{\\text{sector}} = \\mathbf{${fmt(sectorPerim)}$uTex} \\quad > \\quad P_{\\text{segment}} = \\mathbf{${fmt(segmentPerim)}$uTex}',
      ),
    );
  }
}