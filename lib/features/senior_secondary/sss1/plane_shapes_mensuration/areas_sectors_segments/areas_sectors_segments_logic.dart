import 'dart:math' as math;
import '../../../../../core/widgets/math_input_kit.dart';
import 'areas_sectors_segments_models.dart';

class AreasSectorsSegmentsLogic {
  static const List<String> units = ['cm', 'm', 'mm'];

  // ===========================================================================
  // CURATED SS1 & WAEC SECTOR & SEGMENT AREA PRESETS (Zero page numbers!)
  // ===========================================================================
  static const List<SectorSegmentAreaPreset> examPresets = [
    // Mode 0: Area of a Sector (Minor, Major & Reverse)
    SectorSegmentAreaPreset(
      chipLabel: "Minor Sector Area: r = 21 cm, θ = 70° → 269.5 cm²",
      areaMode: 0,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "21",
      p2: "70",
    ),
    SectorSegmentAreaPreset(
      chipLabel: "Major Sector Area: r = 10 cm, Minor 90° → 235.71 cm²",
      areaMode: 0,
      variant: 1,
      piMode: 0,
      unit: 'cm',
      p1: "10",
      p2: "90",
    ),
    SectorSegmentAreaPreset(
      chipLabel: "Minor Sector Area: r = 15 cm, θ = 140° → 275 cm²",
      areaMode: 0,
      variant: 0,
      piMode: 0,
      unit: 'cm',
      p1: "15",
      p2: "140",
    ),
    SectorSegmentAreaPreset(
      chipLabel: "Reverse Sector: Area = 189.8 cm², r = 12 cm → θ = 151°",
      areaMode: 0,
      variant: 3,
      piMode: 0,
      unit: 'cm',
      p1: "189.8",
      p2: "12",
    ),

    // Mode 1: Area of a Minor Segment (Sector - Triangle)
    SectorSegmentAreaPreset(
      chipLabel: "Minor Segment: r = 7 cm, α = 135° → 40.43 cm²",
      areaMode: 1,
      piMode: 0,
      unit: 'cm',
      p1: "7",
      p2: "135",
    ),
    SectorSegmentAreaPreset(
      chipLabel: "Minor Segment: r = 6 cm, θ = 45° → 1.41 cm²",
      areaMode: 1,
      piMode: 0,
      unit: 'cm',
      p1: "6",
      p2: "45",
    ),
    SectorSegmentAreaPreset(
      chipLabel: "Minor Segment: r = 14 cm, α = 120° → 120.46 cm²",
      areaMode: 1,
      piMode: 0,
      unit: 'cm',
      p1: "14",
      p2: "120",
    ),
    SectorSegmentAreaPreset(
      chipLabel: "Minor Segment: r = 9 cm, α = 70° → 11.44 cm²",
      areaMode: 1,
      piMode: 0,
      unit: 'cm',
      p1: "9",
      p2: "70",
    ),

    // Mode 2: Area of a Major Segment (Dual-Method Proof!)
    SectorSegmentAreaPreset(
      chipLabel: "Major Segment (Dual Proof): r = 3 cm, α = 85° → 26.09 cm²",
      areaMode: 2,
      piMode: 0,
      unit: 'cm',
      p1: "3",
      p2: "85",
    ),
    SectorSegmentAreaPreset(
      chipLabel: "Major Segment: r = 15 cm, α = 140° → 432.16 cm²",
      areaMode: 2,
      piMode: 0,
      unit: 'cm',
      p1: "15",
      p2: "140",
    ),

    // Mode 3: Proportional Circle Area & Pie-Chart Sector Algebra
    SectorSegmentAreaPreset(
      chipLabel: "WAEC Proportional: Circle Area = 72 cm², θ = 40° → 8 cm²",
      areaMode: 3,
      variant: 0,
      unit: 'cm',
      p1: "72",
      p2: "40",
    ),
    SectorSegmentAreaPreset(
      chipLabel: "WAEC Pie Chart: Known 21% & 7%, 2 Equal x% → 130°",
      areaMode: 3,
      variant: 1,
      p1: "21, 7",
      p2: "2",
      typoNote:
      'Print-Slip Notice: In standard textbook Fig. 17.24, the two known slices are printed as 21% and 79% (which already sum to 100%). The intended values matching the 130° exam answer are 21% and 7% (leaving 72% ÷ 2 = 36% → 129.6° ≈ 130°).',
    ),

    // Mode 4: Annular Sector / Shaded Ring Band
    SectorSegmentAreaPreset(
      chipLabel: "WAEC Ring Sector: R = 13 cm, r = 10 cm, θ = 120° → 72.29 cm²",
      areaMode: 4,
      piMode: 0,
      unit: 'cm',
      p1: "13",
      p2: "10",
      p3: "120",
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

  /// Exact special-angle surd for `0.5 * r^2 * sin(thetaDeg)` when `thetaDeg`
  /// is a multiple of 30° or 45° inside (0°, 180°), or null otherwise.
  static String? _exactTriangleSurdLaTeX(double halfR2, double thetaDeg) {
    final double acute = thetaDeg <= 90.0 ? thetaDeg : (180.0 - thetaDeg);
    if ((acute - 30.0).abs() < 1e-5) {
      return fmt(halfR2 * 0.5);
    }
    if ((acute - 45.0).abs() < 1e-5) {
      return '\\frac{${fmt(halfR2)}}{\\sqrt{2}}';
    }
    if ((acute - 60.0).abs() < 1e-5) {
      return '\\frac{${fmt(halfR2)}\\sqrt{3}}{2}';
    }
    if ((acute - 90.0).abs() < 1e-5) {
      return fmt(halfR2);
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
    final RegExp symReg = RegExp(r'(°|→|≈|½|−|×|÷|=|≠|≤|≥|²|√|Δ|π|θ|α)');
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
      List<SectorSegmentAreaStep> steps,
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
  static SectorSegmentAreaResult solve({
    required int areaMode,
    int variant = 0,
    bool useDiameter = false,
    int piMode = 0,
    String unit = 'cm',
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String typoNote = '',
  }) {
    try {
      switch (areaMode) {
        case 0:
          return _solveSectorArea(
            variant: variant.clamp(0, 3),
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
          );
        case 1:
          return _solveMinorSegmentArea(
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            radOrDiamRaw: p1Raw,
            angleRaw: p2Raw,
          );
        case 2:
          return _solveMajorSegmentArea(
            useDiameter: useDiameter,
            piMode: piMode.clamp(0, 2),
            u: unit,
            radOrDiamRaw: p1Raw,
            angleRaw: p2Raw,
          );
        case 3:
          return _solveProportionalAndPieChart(
            variant: variant.clamp(0, 1),
            u: unit,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            typoNote: typoNote,
          );
        case 4:
          return _solveAnnularSector(
            piMode: piMode.clamp(0, 2),
            u: unit,
            outerRRaw: p1Raw,
            innerRRaw: p2Raw,
            angleRaw: p3Raw,
          );
        default:
          return SectorSegmentAreaResult.error(
            areaMode: areaMode,
            message: 'Unknown Sector & Segment Area mode.',
          );
      }
    } catch (e) {
      return SectorSegmentAreaResult.error(
        areaMode: areaMode,
        message: e is FormatException
            ? e.message
            : 'Please check your sector/segment area inputs and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: AREA OF A SECTOR (MINOR, MAJOR & REVERSE — Examples 8 & 9)
  // ===========================================================================
  static SectorSegmentAreaResult _solveSectorArea({
    required int variant, // 0=Minor, 1=Major, 2=Reverse Find r, 3=Reverse Find θ
    required bool useDiameter,
    required int piMode,
    required String u,
    required String p1Raw,
    required String p2Raw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';

    if (variant == 0 || variant == 1) {
      final bool isMajor = variant == 1;
      final double rawDim = _parsePos(
        p1Raw,
        useDiameter ? 'Diameter d ($u)' : 'Radius r ($u)',
      );
      final double givenAngle = _parsePos(p2Raw, 'Subtended Angle (°)');
      if (givenAngle >= 360.0) {
        throw const FormatException(
          'Subtended angle must be strictly between 0° and 360°.',
        );
      }

      final double r = useDiameter ? rawDim / 2.0 : rawDim;
      final double d = 2.0 * r;
      final double activeTheta = isMajor ? (360.0 - givenAngle) : givenAngle;
      final double pi = _piVal(piMode);
      final double circleArea = pi * r * r;
      final double sectorArea = (activeTheta / 360.0) * circleArea;

      final frac = _reduceAngleFraction(activeTheta);
      final bool hasReducedFrac = frac.den > 0 && frac.den < 360;
      final String fracTex = hasReducedFrac
          ? '\\frac{${frac.num}}{${frac.den}}'
          : '\\frac{${fmt(activeTheta)}^\\circ}{360^\\circ}';

      final String sectorDisp =
      _fmtPiQty((activeTheta / 360.0) * r * r, piMode);
      final String circleDisp = _fmtPiQty(r * r, piMode);

      final List<SectorSegmentAreaStep> steps = [
        SectorSegmentAreaStep(
          stepNumber: 1,
          ruleUsed: 'Proportional Area Formula: A_sector = (θ / 360°) × πr²',
          title: isMajor
              ? 'Step 1: Find Major Sector Angle \$\\theta_{\\text{major}} = 360^\\circ - ${fmt(givenAngle)}^\\circ = ${fmt(activeTheta)}^\\circ\$ & Recall \$A = \\frac{\\theta}{360^\\circ}\\pi r^2\$!'
              : 'Step 1: Identify \$r = ${fmt(r)}$uTex\$, \$\\theta = ${fmt(activeTheta)}^\\circ\$ & Recall \$A = \\frac{\\theta}{360^\\circ}\\pi r^2\$!',
          description:
          '${useDiameter ? '• Halve diameter first: **\$r = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.\n' : ''}'
              '${isMajor ? '• For the **Major Sector**, subtract the minor angle from **\$360^\\circ\$**: **\$\\theta_{\\text{major}} = 360^\\circ - ${fmt(givenAngle)}^\\circ = \\mathbf{${fmt(activeTheta)}^\\circ}\$**.\n' : ''}'
              '• A sector occupies the fraction **\$\\frac{\\theta}{360^\\circ}\$** of the whole circle\'s area **\$\\pi r^2\$**.',
          mathLinesLaTeX: [
            if (useDiameter) 'r = \\frac{${fmt(d)}}{2} = \\mathbf{${fmt(r)}$uTex}',
            if (isMajor)
              '\\theta_{\\text{major}} = 360^\\circ - ${fmt(givenAngle)}^\\circ = \\mathbf{${fmt(activeTheta)}^\\circ}',
            'A_{\\text{sector}} = \\frac{\\theta}{360^\\circ} \\times \\pi r^2 \\quad (\\pi = ${_piTex(piMode)})',
          ],
          isRuleRecall: true,
        ),
        SectorSegmentAreaStep(
          stepNumber: 2,
          ruleUsed: 'Reduce Fraction θ / 360° & Square Radius (r² = ${fmt(r * r)})',
          title: hasReducedFrac
              ? 'Step 2: Reduce \$\\frac{${fmt(activeTheta)}^\\circ}{360^\\circ} = \\frac{${frac.num}}{${frac.den}}\$ and Square Radius \$r^2 = (${fmt(r)})^2 = ${fmt(r * r)}\$!'
              : 'Step 2: Square the Radius → \$r^2 = (${fmt(r)})^2 = ${fmt(r * r)}$u2Tex\$!',
          description:
          '${hasReducedFrac ? '• Divide numerator and denominator by their HCF: **\$\\frac{${fmt(activeTheta)}^\\circ}{360^\\circ} = \\mathbf{\\frac{${frac.num}}{${frac.den}}}\$**.\n' : ''}'
              '• **Square Radius:** **\$r^2 = ${fmt(r)} \\times ${fmt(r)} = \\mathbf{${fmt(r * r)}$u2Tex}\$** (Full circle area **\$\\pi r^2 = $circleDisp$u2Tex\$**).',
          mathLinesLaTeX: [
            if (hasReducedFrac)
              '\\frac{${fmt(activeTheta)}^\\circ}{360^\\circ} = \\mathbf{\\frac{${frac.num}}{${frac.den}}}',
            'r^2 = (${fmt(r)})^2 = \\mathbf{${fmt(r * r)}$u2Tex}',
          ],
        ),
        SectorSegmentAreaStep(
          stepNumber: 3,
          ruleUsed: 'Multiply & Cancel to Find Area of Sector',
          title: 'Step 3: Multiply \$A_{\\text{sector}} = $fracTex \\times ${_piTex(piMode)} \\times ${fmt(r * r)} = $sectorDisp$u2Tex\$!',
          description:
          '• **Area of ${isMajor ? "Major" : "Minor"} Sector:** **\$A = $fracTex \\times ${_piTex(piMode)} \\times ${fmt(r * r)} = \\mathbf{$sectorDisp$u2Tex}\$** ✓!',
          mathLinesLaTeX: [
            'A_{\\text{sector}} = $fracTex \\times ${_piTex(piMode)} \\times ${fmt(r * r)} = \\mathbf{$sectorDisp$u2Tex}',
          ],
        ),
      ];

      final String titleLbl =
      isMajor ? 'Area of Major Sector' : 'Area of Minor Sector';
      final String hTex =
          '\\textbf{$titleLbl: } r = ${fmt(r)}$uTex, \\; \\theta = ${fmt(activeTheta)}^\\circ';
      return SectorSegmentAreaResult(
        areaMode: 0,
        ruleRecallTitle: 'Area of a Sector Formula: A = (θ / 360°) × πr²',
        ruleRecallBody:
        'For a **Major Sector**, always subtract the minor angle from **\$360^\\circ\$** first (**\$\\theta_{\\text{major}} = 360^\\circ - \\theta\$**), reduce **\$\\frac{\\theta}{360^\\circ}\$** to lowest terms, and square **\$r\$**!',
        finalAnswersLaTeX: {
          'Subtended Angle': '${fmt(activeTheta)}^\\circ',
          'Full Circle Area (πr²)': '$circleDisp$u2Tex',
          titleLbl: '\\mathbf{$sectorDisp$u2Tex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; A_{\\text{sector}} = \\mathbf{$sectorDisp$u2Tex}',
        ]),
        steps: steps,
        canvasData: SectorSegmentAreaCanvasData(
          totalSteps: steps.length,
          visualKind: SectorSegmentAreaVisualKind.sector,
          outerRadiusVal: r,
          centralAngleDeg: activeTheta,
          isMajor: isMajor,
          sectorAreaVal: sectorArea,
          circleAreaVal: circleArea,
          unit: u,
          sectorHighlightSteps: const [1, 3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'A_{\\text{sector}} = $fracTex \\times \\pi r^2 = \\mathbf{$sectorDisp$u2Tex}',
          card1Title: 'Radius r',
          card1LaTeX: '${fmt(r)}$uTex',
          card2Title: 'Sector Angle',
          card2LaTeX: '${fmt(activeTheta)}^\\circ',
          card3Title: 'Sector Area',
          card3LaTeX: '\\mathbf{$sectorDisp$u2Tex}',
          bottomSummaryLaTeX:
          'A_{\\text{sector}} = \\mathbf{$sectorDisp$u2Tex}',
        ),
      );
    }

    final double pi = _piVal(piMode == 2 ? 0 : piMode);
    final String piTex = _piTex(piMode == 2 ? 0 : piMode);

    if (variant == 2) {
      // Reverse Find r given Sector Area A and Angle θ
      final double area = _parsePos(p1Raw, 'Sector Area A ($u²)');
      final double theta = _parsePos(p2Raw, 'Central Angle θ (°)');
      if (theta >= 360.0) {
        throw const FormatException('Central angle θ must be strictly less than 360°.');
      }
      final double r2 = (area * 360.0) / (pi * theta);
      final double r = math.sqrt(r2);
      final double circleArea = pi * r * r;

      final List<SectorSegmentAreaStep> steps = [
        SectorSegmentAreaStep(
          stepNumber: 1,
          ruleUsed: 'Substitute A and θ Into A = (θ / 360°) × πr²',
          title: 'Step 1: Isolate \$r^2\$ → \$r^2 = \\frac{${fmt(area)} \\times 360^\\circ}{$piTex \\times ${fmt(theta)}^\\circ} = ${fmt(r2, maxDec: 4)}\$!',
          description:
          '• **\$${fmt(area)} = \\frac{${fmt(theta)}^\\circ}{360^\\circ} \\times $piTex \\times r^2 \\implies r^2 = \\frac{${fmt(area)} \\times 360}{$piTex \\times ${fmt(theta)}} = \\mathbf{${fmt(r2, maxDec: 4)}}\$**.',
          mathLinesLaTeX: [
            'r^2 = \\frac{${fmt(area)} \\times 360^\\circ}{$piTex \\times ${fmt(theta)}^\\circ} = \\mathbf{${fmt(r2, maxDec: 4)}}',
          ],
          isRuleRecall: true,
        ),
        SectorSegmentAreaStep(
          stepNumber: 2,
          ruleUsed: 'Take Positive Square Root → Radius r',
          title: 'Step 2: Take Square Root → \$r = \\sqrt{${fmt(r2, maxDec: 4)}} = ${fmt(r)}$uTex\$!',
          description:
          '• **\$r = \\sqrt{${fmt(r2, maxDec: 4)}} = \\mathbf{${fmt(r)}$uTex}\$** (Diameter **\$d = ${fmt(2 * r)}$uTex\$**) ✓!',
          mathLinesLaTeX: [
            'r = \\sqrt{${fmt(r2, maxDec: 4)}} = \\mathbf{${fmt(r)}$uTex}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Find Radius from Sector Area: } A = ${fmt(area)}$u2Tex, \\; \\theta = ${fmt(theta)}^\\circ';
      return SectorSegmentAreaResult(
        areaMode: 0,
        ruleRecallTitle: 'Making r the Subject of Sector Area: r = √[(360° × A) ÷ (πθ)]',
        ruleRecallBody:
        'Isolate **\$r^2\$** completely before taking the square root!',
        finalAnswersLaTeX: {
          'Radius (r)': '\\mathbf{${fmt(r)}$uTex}',
          'Diameter (d)': '${fmt(2 * r)}$uTex',
          'Full Circle Area': '${fmt(circleArea)}$u2Tex',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; r = \\mathbf{${fmt(r)}$uTex}',
        ]),
        steps: steps,
        canvasData: SectorSegmentAreaCanvasData(
          totalSteps: steps.length,
          visualKind: SectorSegmentAreaVisualKind.sector,
          outerRadiusVal: r,
          centralAngleDeg: theta,
          sectorAreaVal: area,
          circleAreaVal: circleArea,
          unit: u,
          sectorHighlightSteps: const [1, 2],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'r = \\sqrt{\\frac{${fmt(area)} \\times 360^\\circ}{\\pi(${fmt(theta)}^\\circ)}} = \\mathbf{${fmt(r)}$uTex}',
          card1Title: 'Sector Area A',
          card1LaTeX: '${fmt(area)}$u2Tex',
          card2Title: 'Angle θ',
          card2LaTeX: '${fmt(theta)}^\\circ',
          card3Title: 'Radius r',
          card3LaTeX: '\\mathbf{${fmt(r)}$uTex}',
          bottomSummaryLaTeX: 'r = \\mathbf{${fmt(r)}$uTex}',
        ),
      );
    }

    // Variant 3: Reverse Find Central Angle θ given Sector Area A and Radius r
    final double area = _parsePos(p1Raw, 'Sector Area A ($u²)');
    final double rawDim = _parsePos(
      p2Raw,
      useDiameter ? 'Diameter d ($u)' : 'Radius r ($u)',
    );
    final double r = useDiameter ? rawDim / 2.0 : rawDim;
    final double circleArea = pi * r * r;
    if (area >= circleArea - 1e-6) {
      throw FormatException(
        'Sector area A (${fmt(area)} $u²) cannot exceed the full circle area πr² (${fmt(circleArea)} $u²)!',
      );
    }
    final double theta = (area * 360.0) / circleArea;

    final List<SectorSegmentAreaStep> steps = [
      SectorSegmentAreaStep(
        stepNumber: 1,
        ruleUsed: 'Compute Full Circle Area πr²',
        title: 'Step 1: Compute Full Circle Area \$\\pi r^2 = $piTex \\times (${fmt(r)})^2 = ${fmt(circleArea)}$u2Tex\$!',
        description:
        '• **\$\\pi r^2 = $piTex \\times ${fmt(r * r)} = \\mathbf{${fmt(circleArea)}$u2Tex}\$**.',
        mathLinesLaTeX: [
          '\\pi r^2 = $piTex \\times (${fmt(r)})^2 = \\mathbf{${fmt(circleArea)}$u2Tex}',
        ],
        isRuleRecall: true,
      ),
      SectorSegmentAreaStep(
        stepNumber: 2,
        ruleUsed: 'Solve for Central Angle θ = (A × 360°) ÷ (πr²)',
        title: 'Step 2: Divide Sector Area by Circle Area & Multiply by \$360^\\circ\$ → \$\\theta = ${fmt(theta, maxDec: 1)}^\\circ\$!',
        description:
        '• **\$\\theta = \\frac{${fmt(area)} \\times 360^\\circ}{${fmt(circleArea)}} = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ}\$** (nearest degree: **\$${theta.round()}^\\circ\$**) ✓!',
        mathLinesLaTeX: [
          '\\theta = \\frac{${fmt(area)} \\times 360^\\circ}{${fmt(circleArea)}} = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Find Angle from Sector Area: } A = ${fmt(area)}$u2Tex, \\; r = ${fmt(r)}$uTex';
    return SectorSegmentAreaResult(
      areaMode: 0,
      ruleRecallTitle: 'Making θ the Subject of Sector Area: θ = (A × 360°) ÷ (πr²)',
      ruleRecallBody:
      'Because **\$\\frac{\\theta}{360^\\circ} = \\frac{A_{\\text{sector}}}{\\pi r^2}\$**, multiplying by **\$360^\\circ\$** gives **\$\\theta = \\frac{360^\\circ \\cdot A}{\\pi r^2}\$**!',
      finalAnswersLaTeX: {
        'Full Circle Area (πr²)': '${fmt(circleArea)}$u2Tex',
        'Central Angle (θ)': '\\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
        'Nearest Degree': '\\mathbf{${theta.round()}^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; \\theta = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
      ]),
      steps: steps,
      canvasData: SectorSegmentAreaCanvasData(
        totalSteps: steps.length,
        visualKind: SectorSegmentAreaVisualKind.sector,
        outerRadiusVal: r,
        centralAngleDeg: theta,
        sectorAreaVal: area,
        circleAreaVal: circleArea,
        unit: u,
        sectorHighlightSteps: const [1, 2],
        headerLaTeX: hTex,
        subHeaderLaTeX: '\\theta = \\frac{${fmt(area)} \\times 360^\\circ}{${fmt(circleArea)}} = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
        card1Title: 'Sector Area A',
        card1LaTeX: '${fmt(area)}$u2Tex',
        card2Title: 'Radius r',
        card2LaTeX: '${fmt(r)}$uTex',
        card3Title: 'Angle θ',
        card3LaTeX: '\\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
        bottomSummaryLaTeX: '\\theta = \\mathbf{${fmt(theta, maxDec: 1)}^\\circ}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: AREA OF A MINOR SEGMENT (Sector − △POQ — Example 10, Ex. 17.4 #3–8)
  // ===========================================================================
  static SectorSegmentAreaResult _solveMinorSegmentArea({
    required bool useDiameter,
    required int piMode,
    required String u,
    required String radOrDiamRaw,
    required String angleRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final double rawDim = _parsePos(
      radOrDiamRaw,
      useDiameter ? 'Diameter d ($u)' : 'Radius r ($u)',
    );
    final double alpha = _parsePos(angleRaw, 'Subtended Angle α (°)');
    if (alpha >= 180.0) {
      throw const FormatException(
        'For a Minor Segment, central angle α must be strictly between 0° and 180° (use Major Segment mode for reflex angles > 180°).',
      );
    }

    final double r = useDiameter ? rawDim / 2.0 : rawDim;
    final double pi = _piVal(piMode);
    final double circleArea = pi * r * r;
    final double sectorArea = (alpha / 360.0) * circleArea;
    final double sinAlpha = math.sin(_degToRad(alpha));
    final double triArea = 0.5 * r * r * sinAlpha;
    final double segArea = sectorArea - triArea;

    final frac = _reduceAngleFraction(alpha);
    final bool hasReducedFrac = frac.den > 0 && frac.den < 360;
    final String fracTex = hasReducedFrac
        ? '\\frac{${frac.num}}{${frac.den}}'
        : '\\frac{${fmt(alpha)}^\\circ}{360^\\circ}';

    final String sectorDisp = _fmtPiQty((alpha / 360.0) * r * r, piMode);
    final String? triSurd = _exactTriangleSurdLaTeX(0.5 * r * r, alpha);
    final String obtuseNote = alpha > 90.0
        ? '\\sin ${fmt(alpha)}^\\circ = \\sin(180^\\circ - ${fmt(alpha)}^\\circ) = \\sin ${fmt(180.0 - alpha)}^\\circ = ${fmt(sinAlpha, maxDec: 4)}'
        : '\\sin ${fmt(alpha)}^\\circ = ${fmt(sinAlpha, maxDec: 4)}';

    final List<SectorSegmentAreaStep> steps = [
      SectorSegmentAreaStep(
        stepNumber: 1,
        ruleUsed: 'Step 1 — Area of Whole Sector POQ = (α / 360°) × πr²',
        title: 'Step 1: Compute Area of Whole Sector \$POQ\$ → \$A_{\\text{sector}} = $fracTex \\times ${_piTex(piMode)} \\times (${fmt(r)})^2 = $sectorDisp$u2Tex\$!',
        description:
        '${useDiameter ? '• Halve diameter to get radius: **\$r = \\frac{${fmt(rawDim)}}{2} = \\mathbf{${fmt(r)}$uTex}\$**.\n' : ''}'
            '• First find the area of the entire pizza-slice sector **\$POQ\$**:\n'
            '• **\$A_{\\text{sector}} = $fracTex \\times ${_piTex(piMode)} \\times ${fmt(r * r)} = \\mathbf{$sectorDisp$u2Tex}\$**.',
        mathLinesLaTeX: [
          'A_{\\text{sector}} = $fracTex \\times ${_piTex(piMode)} \\times (${fmt(r)})^2 = \\mathbf{$sectorDisp$u2Tex}',
        ],
        isRuleRecall: true,
      ),
      SectorSegmentAreaStep(
        stepNumber: 2,
        ruleUsed: 'Step 2 — Area of Isosceles Triangle △POQ = ½ r² sin α',
        title: 'Step 2: Compute Area of \$\\triangle POQ\$ → \$A_{\\triangle} = \\frac{1}{2}(${fmt(r)})^2 \\sin ${fmt(alpha)}^\\circ = ${fmt(triArea)}$u2Tex\$!',
        description:
        '• Because **\$OP = OQ = r = ${fmt(r)}$uTex\$** with included angle **\$\\alpha = ${fmt(alpha)}^\\circ\$**:\n'
            '  – **\$$obtuseNote\$**.\n'
            '• **\$A_{\\triangle POQ} = \\frac{1}{2} r^2 \\sin\\alpha = \\frac{1}{2}(${fmt(r * r)})(${fmt(sinAlpha, maxDec: 4)}) = ${triSurd != null ? "$triSurd \\approx " : ""}\\mathbf{${fmt(triArea)}$u2Tex}\$**.',
        mathLinesLaTeX: [
          obtuseNote,
          'A_{\\triangle} = \\frac{1}{2}(${fmt(r)})^2 \\sin ${fmt(alpha)}^\\circ = ${triSurd != null ? "$triSurd \\approx " : ""}\\mathbf{${fmt(triArea)}$u2Tex}',
        ],
      ),
      SectorSegmentAreaStep(
        stepNumber: 3,
        ruleUsed: 'Step 3 — Subtract Triangle from Sector → Minor Segment Area',
        title: 'Step 3: Subtract \$A_{\\text{segment}} = $sectorDisp - ${fmt(triArea)} = ${fmt(segArea)}$u2Tex\$!',
        description:
        '• Removing **\$\\triangle POQ\$** from Sector **\$POQ\$** leaves the green shaded segment crescent:\n'
            '• **\$A_{\\text{segment}} = A_{\\text{sector}} - A_{\\triangle} = $sectorDisp - ${fmt(triArea)} = \\mathbf{${fmt(segArea)}$u2Tex}\$** ✓!',
        mathLinesLaTeX: [
          'A_{\\text{segment}} = $sectorDisp - ${fmt(triArea)} = \\mathbf{${fmt(segArea)}$u2Tex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Area of Minor Segment: } r = ${fmt(r)}$uTex, \\; \\alpha = ${fmt(alpha)}^\\circ';
    return SectorSegmentAreaResult(
      areaMode: 1,
      ruleRecallTitle: 'Minor Segment Formula: A_segment = Area(Sector) − Area(△POQ)',
      ruleRecallBody:
      'Always compute **Sector Area (\$\\frac{\\alpha}{360^\\circ}\\pi r^2\$)** and **Isosceles Triangle Area (\$\\frac{1}{2}r^2\\sin\\alpha\$)** separately, then **subtract**!',
      finalAnswersLaTeX: {
        'Sector Area': '$sectorDisp$u2Tex',
        'Triangle Area (△POQ)': '${fmt(triArea)}$u2Tex',
        'Minor Segment Area': '\\mathbf{${fmt(segArea)}$u2Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; A_{\\text{segment}} = $sectorDisp - ${fmt(triArea)} = \\mathbf{${fmt(segArea)}$u2Tex}',
      ]),
      steps: steps,
      canvasData: SectorSegmentAreaCanvasData(
        totalSteps: steps.length,
        visualKind: SectorSegmentAreaVisualKind.minorSegment,
        outerRadiusVal: r,
        centralAngleDeg: alpha,
        sectorAreaVal: sectorArea,
        triangleAreaVal: triArea,
        segmentAreaVal: segArea,
        circleAreaVal: circleArea,
        unit: u,
        sectorHighlightSteps: const [1],
        triangleHighlightSteps: const [2],
        segmentHighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'A_{\\text{seg}} = $sectorDisp - ${fmt(triArea)} = \\mathbf{${fmt(segArea)}$u2Tex}',
        card1Title: 'Sector Area',
        card1LaTeX: '$sectorDisp$u2Tex',
        card2Title: 'Triangle △POQ',
        card2LaTeX: '${fmt(triArea)}$u2Tex',
        card3Title: 'Minor Segment',
        card3LaTeX: '\\mathbf{${fmt(segArea)}$u2Tex}',
        bottomSummaryLaTeX:
        'A_{\\text{minor seg}} = A_{\\text{sector}} - A_{\\triangle} = \\mathbf{${fmt(segArea)}$u2Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: AREA OF A MAJOR SEGMENT (DUAL-METHOD PROOF — Example 11, Fig. 17.22)
  // ===========================================================================
  static SectorSegmentAreaResult _solveMajorSegmentArea({
    required bool useDiameter,
    required int piMode,
    required String u,
    required String radOrDiamRaw,
    required String angleRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final double rawDim = _parsePos(
      radOrDiamRaw,
      useDiameter ? 'Diameter d ($u)' : 'Radius r ($u)',
    );
    final double minorAlpha = _parsePos(angleRaw, 'Minor Chord Angle α (°)');
    if (minorAlpha >= 180.0) {
      throw const FormatException(
        'Enter the minor angle α (< 180°) subtended by the chord; the major segment covers the reflex side (360° − α).',
      );
    }

    final double r = useDiameter ? rawDim / 2.0 : rawDim;
    final double pi = _piVal(piMode == 2 ? 0 : piMode);
    final String piTex = _piTex(piMode == 2 ? 0 : piMode);

    final double circleArea = pi * r * r;
    final double minorSector = (minorAlpha / 360.0) * circleArea;
    final double triArea = 0.5 * r * r * math.sin(_degToRad(minorAlpha));
    final double minorSeg = minorSector - triArea;
    final double majorSegA = circleArea - minorSeg;

    final double majorAngle = 360.0 - minorAlpha;
    final double majorSector = (majorAngle / 360.0) * circleArea;
    final double majorSegB = majorSector + triArea;

    final List<SectorSegmentAreaStep> steps = [
      SectorSegmentAreaStep(
        stepNumber: 1,
        ruleUsed: 'Method A (Step 1) — Whole Circle Area & Minor Segment Area',
        title: 'Step 1 (Method A): Find Full Circle \$\\pi r^2 = ${fmt(circleArea)}$u2Tex\$ and Minor Segment \$A_{\\text{minor}} = ${fmt(minorSeg)}$u2Tex\$!',
        description:
        '• **Full Circle Area:** **\$\\pi r^2 = $piTex \\times (${fmt(r)})^2 = \\mathbf{${fmt(circleArea)}$u2Tex}\$**.\n'
            '• **Minor Sector (\$${fmt(minorAlpha)}^\\circ\$):** **\$\\frac{${fmt(minorAlpha)}^\\circ}{360^\\circ} \\times ${fmt(circleArea)} = ${fmt(minorSector)}$u2Tex\$**.\n'
            '• **Triangle \$\\triangle POQ\$:** **\$\\frac{1}{2}(${fmt(r)})^2 \\sin ${fmt(minorAlpha)}^\\circ = ${fmt(triArea)}$u2Tex\$**.\n'
            '• **Minor Segment:** **\$${fmt(minorSector)} - ${fmt(triArea)} = \\mathbf{${fmt(minorSeg)}$u2Tex}\$**.',
        mathLinesLaTeX: [
          'A_{\\text{circle}} = \\mathbf{${fmt(circleArea)}$u2Tex}, \\qquad A_{\\text{minor seg}} = ${fmt(minorSector)} - ${fmt(triArea)} = \\mathbf{${fmt(minorSeg)}$u2Tex}',
        ],
        isRuleRecall: true,
      ),
      SectorSegmentAreaStep(
        stepNumber: 2,
        ruleUsed: 'Method A (Step 2) — Subtract Minor Segment from Whole Circle',
        title: 'Step 2 (Method A): \$A_{\\text{major seg}} = A_{\\text{circle}} - A_{\\text{minor seg}} = ${fmt(circleArea)} - ${fmt(minorSeg)} = ${fmt(majorSegA)}$u2Tex\$!',
        description:
        '• Removing the minor segment from the full circle leaves the large shaded major segment:\n'
            '• **\$A_{\\text{major seg}} = ${fmt(circleArea)} - ${fmt(minorSeg)} = \\mathbf{${fmt(majorSegA)}$u2Tex}\$**.',
        mathLinesLaTeX: [
          'A_{\\text{major seg}} = ${fmt(circleArea)} - ${fmt(minorSeg)} = \\mathbf{${fmt(majorSegA)}$u2Tex}',
        ],
      ),
      SectorSegmentAreaStep(
        stepNumber: 3,
        ruleUsed: 'Method B Cross-Check — Major Sector (360° − α) PLUS Triangle △POQ!',
        title: 'Step 3 (Method B Check): Major Sector (\$${fmt(majorSector)}$u2Tex\$) + \$\\triangle POQ\$ (\$${fmt(triArea)}$u2Tex\$) = **\$${fmt(majorSegB)}$u2Tex\$** ✓!',
        description:
        '• Notice visually on the circle: the major segment equals the **Major Sector (\$${fmt(majorAngle)}^\\circ\$)** **PLUS** **\$\\triangle POQ\$**!\n'
            '• **\$A_{\\text{major sector}} = \\frac{${fmt(majorAngle)}^\\circ}{360^\\circ} \\times ${fmt(circleArea)} = ${fmt(majorSector)}$u2Tex\$**.\n'
            '• **Add Triangle:** **\$${fmt(majorSector)} + ${fmt(triArea)} = \\mathbf{${fmt(majorSegB)}$u2Tex}\$** — 100% identical to Method A ✓!',
        mathLinesLaTeX: [
          'A_{\\text{major seg}} = \\frac{${fmt(majorAngle)}^\\circ}{360^\\circ}\\pi r^2 + \\frac{1}{2}r^2\\sin ${fmt(minorAlpha)}^\\circ = ${fmt(majorSector)} + ${fmt(triArea)} = \\mathbf{${fmt(majorSegB)}$u2Tex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Area of Major Segment: } r = ${fmt(r)}$uTex, \\; \\alpha_{\\text{minor}} = ${fmt(minorAlpha)}^\\circ';
    return SectorSegmentAreaResult(
      areaMode: 2,
      ruleRecallTitle: 'Two Ways to Find a Major Segment (Both Always Match!)',
      ruleRecallBody:
      '**Method A:** **\$A_{\\text{circle}} - A_{\\text{minor seg}}\$**.  **Method B:** **\$A_{\\text{major sector}} + A_{\\triangle POQ}\$** (notice we **ADD** the triangle to the major sector, whereas we **SUBTRACT** it from the minor sector!).',
      finalAnswersLaTeX: {
        'Full Circle Area': '${fmt(circleArea)}$u2Tex',
        'Minor Segment': '${fmt(minorSeg)}$u2Tex',
        'Major Segment (Method A)': '\\mathbf{${fmt(majorSegA)}$u2Tex}',
        'Major Segment (Method B)': '\\mathbf{${fmt(majorSegB)}$u2Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; A_{\\text{major seg}} = \\mathbf{${fmt(majorSegA)}$u2Tex}',
      ]),
      steps: steps,
      canvasData: SectorSegmentAreaCanvasData(
        totalSteps: steps.length,
        visualKind: SectorSegmentAreaVisualKind.majorSegment,
        outerRadiusVal: r,
        centralAngleDeg: minorAlpha,
        isMajor: true,
        sectorAreaVal: majorSector,
        triangleAreaVal: triArea,
        segmentAreaVal: majorSegA,
        circleAreaVal: circleArea,
        unit: u,
        sectorHighlightSteps: const [1],
        triangleHighlightSteps: const [3],
        segmentHighlightSteps: const [2, 3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'A_{\\text{major seg}} = ${fmt(circleArea)} - ${fmt(minorSeg)} = \\mathbf{${fmt(majorSegA)}$u2Tex}',
        card1Title: 'Full Circle',
        card1LaTeX: '${fmt(circleArea)}$u2Tex',
        card2Title: 'Minor Segment',
        card2LaTeX: '${fmt(minorSeg)}$u2Tex',
        card3Title: 'Major Segment',
        card3LaTeX: '\\mathbf{${fmt(majorSegA)}$u2Tex}',
        bottomSummaryLaTeX:
        'A_{\\text{major seg}} = \\mathbf{${fmt(majorSegA)}$u2Tex}',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: PROPORTIONAL CIRCLE-AREA & PIE-CHART ALGEBRA (Ex. 17.4 #9 & #10)
  // ===========================================================================
  static SectorSegmentAreaResult _solveProportionalAndPieChart({
    required int variant, // 0 = Circle Area Given Directly (#10), 1 = Pie Chart Algebra (#9)
    required String u,
    required String p1Raw,
    required String p2Raw,
    String typoNote = '',
  }) {
    final String u2Tex = '\\text{ $u}^2';

    if (variant == 0) {
      // Ex. 17.4 #10 WAEC: Circle Area = 72 cm², θ = 40° -> Sector Area = 8 cm²
      final double circleArea = _parsePos(p1Raw, 'Total Circle Area ($u²)');
      final double theta = _parsePos(p2Raw, 'Sector Angle θ (°)');
      if (theta >= 360.0) {
        throw const FormatException('Sector angle θ must be strictly less than 360°.');
      }

      final double sectorArea = (theta / 360.0) * circleArea;
      final frac = _reduceAngleFraction(theta);
      final bool hasReducedFrac = frac.den > 0 && frac.den < 360;
      final String fracTex = hasReducedFrac
          ? '\\frac{${frac.num}}{${frac.den}}'
          : '\\frac{${fmt(theta)}^\\circ}{360^\\circ}';

      final List<SectorSegmentAreaStep> steps = [
        SectorSegmentAreaStep(
          stepNumber: 1,
          ruleUsed: 'Direct Ratio: A_sector / A_circle = θ / 360° (No Need to Find r!)',
          title: 'Step 1: Set Up Direct Proportion → \$A_{\\text{sector}} = $fracTex \\times ${fmt(circleArea)} = ${fmt(sectorArea)}$u2Tex\$!',
          description:
          '• **Exam Shortcut:** Because **\$A_{\\text{circle}} = \\pi r^2 = ${fmt(circleArea)}$u2Tex\$** is ALREADY given, substitute it directly into **\$A_{\\text{sector}} = \\frac{\\theta}{360^\\circ} \\times A_{\\text{circle}}\$** without wasting time solving for radius **\$r\$**!\n'
              '• **\$A_{\\text{sector}} = $fracTex \\times ${fmt(circleArea)} = \\mathbf{${fmt(sectorArea)}$u2Tex}\$** ✓!',
          mathLinesLaTeX: [
            'A_{\\text{sector}} = \\frac{${fmt(theta)}^\\circ}{360^\\circ} \\times ${fmt(circleArea)} = $fracTex \\times ${fmt(circleArea)} = \\mathbf{${fmt(sectorArea)}$u2Tex}',
          ],
          isRuleRecall: true,
        ),
      ];

      final String hTex =
          '\\textbf{Proportional Sector Area: } A_{\\text{circle}} = ${fmt(circleArea)}$u2Tex, \\; \\theta = ${fmt(theta)}^\\circ';
      return SectorSegmentAreaResult(
        areaMode: 3,
        ruleRecallTitle: 'WAEC Speed Shortcut: A_sector = (θ / 360°) × A_circle',
        ruleRecallBody:
        'Whenever the question gives the **total area of the circle** directly, multiply **\$\\frac{\\theta}{360^\\circ}\$** by **\$A_{\\text{circle}}\$** in one step!',
        finalAnswersLaTeX: {
          'Total Circle Area': '${fmt(circleArea)}$u2Tex',
          'Angle Fraction': fracTex,
          'Sector Area': '\\mathbf{${fmt(sectorArea)}$u2Tex}',
        },
        workingsLaTeX: _buildProtocol(hTex, steps, [
          '\\therefore \\; A_{\\text{sector}} = \\mathbf{${fmt(sectorArea)}$u2Tex}',
        ]),
        steps: steps,
        canvasData: SectorSegmentAreaCanvasData(
          totalSteps: 1,
          visualKind: SectorSegmentAreaVisualKind.sector,
          outerRadiusVal: math.sqrt(circleArea / math.pi),
          centralAngleDeg: theta,
          sectorAreaVal: sectorArea,
          circleAreaVal: circleArea,
          unit: u,
          sectorHighlightSteps: const [1],
          headerLaTeX: hTex,
          subHeaderLaTeX: 'A_{\\text{sector}} = $fracTex \\times ${fmt(circleArea)} = \\mathbf{${fmt(sectorArea)}$u2Tex}',
          card1Title: 'Circle Area',
          card1LaTeX: '${fmt(circleArea)}$u2Tex',
          card2Title: 'Angle θ',
          card2LaTeX: '${fmt(theta)}^\\circ',
          card3Title: 'Sector Area',
          card3LaTeX: '\\mathbf{${fmt(sectorArea)}$u2Tex}',
          bottomSummaryLaTeX:
          'A_{\\text{sector}} = \\mathbf{${fmt(sectorArea)}$u2Tex}',
        ),
      );
    }

    // Variant 1: Pie-Chart Sector Algebra (Ex. 17.4 #9 WAEC: known %s + n equal x% sectors = 100%)
    final List<String> tokens = p1Raw
        .split(RegExp(r'[,;\s]+'))
        .map((t) => t.replaceAll('%', '').trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.isEmpty) {
      throw const FormatException(
        'Please enter the known sector percentage(s) separated by commas, e.g. "21, 7".',
      );
    }
    final List<double> knownPcts = tokens
        .map((t) => _parsePos(t, 'Known Sector Percentage'))
        .toList();
    final int equalCount = _parsePos(
      p2Raw.trim().isEmpty ? '2' : p2Raw,
      'Number of Equal Unknown Sectors',
    ).round();
    if (equalCount < 1 || equalCount > 12) {
      throw const FormatException(
        'Number of equal unknown sectors must be between 1 and 12.',
      );
    }

    final double knownSum = knownPcts.fold(0.0, (a, b) => a + b);
    if (knownSum >= 100.0 - 1e-6) {
      throw FormatException(
        'The known percentages already sum to ${fmt(knownSum)}% (≥ 100%), leaving nothing for the unknown sectors!',
      );
    }

    final double remPct = 100.0 - knownSum;
    final double eachPct = remPct / equalCount;
    final double eachAngle = (eachPct / 100.0) * 360.0;

    final String knownSumTex = knownPcts.map((v) => '${fmt(v)}\\%').join(' + ');
    final List<SectorSegmentAreaStep> steps = [
      SectorSegmentAreaStep(
        stepNumber: 1,
        ruleUsed: 'Sum of All Pie-Chart Sectors = 100% (and 360°)',
        title: 'Step 1: Set Sum of All Percentages Equal to \$100\\%\$ → \$${equalCount}x + ${fmt(knownSum)} = 100\$!',
        description:
        '• A complete pie chart represents **\$100\\%\$** (or **\$360^\\circ\$**).\n'
            '• Known sectors sum to **\$$knownSumTex = ${fmt(knownSum)}\\%\$**.\n'
            '• Adding the **$equalCount equal unknown sector(s)** of **\$x\\%\$** each: **\$${equalCount}x + ${fmt(knownSum)} = 100\$**.',
        mathLinesLaTeX: [
          '${equalCount}x + ${fmt(knownSum)} = 100 \\implies ${equalCount}x = 100 - ${fmt(knownSum)} = \\mathbf{${fmt(remPct)}}',
        ],
        isRuleRecall: true,
      ),
      SectorSegmentAreaStep(
        stepNumber: 2,
        ruleUsed: 'Solve for Each Unknown Percentage x%',
        title: 'Step 2: Divide by $equalCount → Each Unknown Sector Is \$x = \\frac{${fmt(remPct)}}{$equalCount} = ${fmt(eachPct)}\\%\$!',
        description:
        '• **\$x = \\frac{${fmt(remPct)}}{$equalCount} = \\mathbf{${fmt(eachPct)}\\%}\$**.',
        mathLinesLaTeX: [
          'x = \\frac{${fmt(remPct)}}{$equalCount} = \\mathbf{${fmt(eachPct)}\\%}',
        ],
      ),
      SectorSegmentAreaStep(
        stepNumber: 3,
        ruleUsed: 'Convert Percentage to Central Angle: θ = (x / 100) × 360°',
        title: 'Step 3: Multiply by \$360^\\circ\$ → Central Angle \$\\theta = \\frac{${fmt(eachPct)}}{100} \\times 360^\\circ = ${fmt(eachAngle, maxDec: 1)}^\\circ \\approx ${eachAngle.round()}^\\circ\$!',
        description:
        '• **\$\\theta = \\frac{${fmt(eachPct)}}{100} \\times 360^\\circ = \\mathbf{${fmt(eachAngle, maxDec: 1)}^\\circ}\$** (nearest whole degree: **\$${eachAngle.round()}^\\circ\$**) ✓!',
        mathLinesLaTeX: [
          '\\theta = \\frac{${fmt(eachPct)}}{100} \\times 360^\\circ = \\mathbf{${fmt(eachAngle, maxDec: 1)}^\\circ} \\approx \\mathbf{${eachAngle.round()}^\\circ}',
        ],
      ),
    ];

    final List<({String label, double angleDeg, bool isTarget})> slices = [
      for (final kp in knownPcts)
        (
        label: '${fmt(kp)}%',
        angleDeg: (kp / 100.0) * 360.0,
        isTarget: false,
        ),
      for (int i = 0; i < equalCount; i++)
        (
        label: 'x=${fmt(eachPct)}% (${eachAngle.round()}°)',
        angleDeg: eachAngle,
        isTarget: true,
        ),
    ];

    final String hTex =
        '\\textbf{Pie-Chart Sector Algebra: } ${equalCount}x\\% + ${fmt(knownSum)}\\% = 100\\%';
    return SectorSegmentAreaResult(
      areaMode: 3,
      ruleRecallTitle: 'Pie Chart Conversion: Percentage → Angle = (% ÷ 100) × 360°',
      ruleRecallBody:
      'First solve **\$\\sum(\\text{all sectors}) = 100\\%\$** to find the unknown percentage **\$x\\%\$**, then multiply **\$\\frac{x}{100}\$** by **\$360^\\circ\$**!',
      typoNotice: typoNote,
      finalAnswersLaTeX: {
        'Unknown Percentage (x)': '\\mathbf{${fmt(eachPct)}\\%}',
        'Exact Angle': '\\mathbf{${fmt(eachAngle, maxDec: 1)}^\\circ}',
        'Nearest Whole Degree': '\\mathbf{${eachAngle.round()}^\\circ}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        'x = \\mathbf{${fmt(eachPct)}\\%} \\implies \\theta = \\mathbf{${fmt(eachAngle, maxDec: 1)}^\\circ} \\approx \\mathbf{${eachAngle.round()}^\\circ}',
      ]),
      steps: steps,
      canvasData: SectorSegmentAreaCanvasData(
        totalSteps: steps.length,
        visualKind: SectorSegmentAreaVisualKind.pieChart,
        centralAngleDeg: eachAngle,
        pieSlices: slices,
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'x = ${fmt(eachPct)}\\% \\implies \\theta = \\mathbf{${fmt(eachAngle, maxDec: 1)}^\\circ} \\approx \\mathbf{${eachAngle.round()}^\\circ}',
        card1Title: 'Known Sum',
        card1LaTeX: '${fmt(knownSum)}\\%',
        card2Title: 'Each x%',
        card2LaTeX: '\\mathbf{${fmt(eachPct)}\\%}',
        card3Title: 'Sector Angle',
        card3LaTeX: '\\mathbf{${eachAngle.round()}^\\circ}',
        bottomSummaryLaTeX:
        'x = ${fmt(eachPct)}\\% \\implies \\theta = \\mathbf{${fmt(eachAngle, maxDec: 1)}^\\circ} \\; (\\text{Nearest deg: } ${eachAngle.round()}^\\circ)',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: ANNULAR SECTOR / SHADED CONCENTRIC RING BAND (WAEC Fig. 18.24)
  // ===========================================================================
  static SectorSegmentAreaResult _solveAnnularSector({
    required int piMode,
    required String u,
    required String outerRRaw,
    required String innerRRaw,
    required String angleRaw,
  }) {
    final String uTex = '\\text{ $u}';
    final String u2Tex = '\\text{ $u}^2';
    final double bigR = _parsePos(outerRRaw, 'Outer Radius R ($u)');
    final double smallR = _parsePos(innerRRaw, 'Inner Radius r ($u)');
    if (smallR >= bigR) {
      throw const FormatException(
        'Outer radius R must be strictly greater than inner radius r.',
      );
    }
    final double theta = _parsePos(angleRaw, 'Central Angle θ (°)');
    if (theta >= 360.0) {
      throw const FormatException('Central angle θ must be strictly less than 360°.');
    }

    final double pi = _piVal(piMode);
    final double diffSq = bigR * bigR - smallR * smallR;
    final double bandArea = (theta / 360.0) * pi * diffSq;
    final String bandDisp = _fmtPiQty((theta / 360.0) * diffSq, piMode);

    final frac = _reduceAngleFraction(theta);
    final bool hasReducedFrac = frac.den > 0 && frac.den < 360;
    final String fracTex = hasReducedFrac
        ? '\\frac{${frac.num}}{${frac.den}}'
        : '\\frac{${fmt(theta)}^\\circ}{360^\\circ}';

    final List<SectorSegmentAreaStep> steps = [
      SectorSegmentAreaStep(
        stepNumber: 1,
        ruleUsed: 'Annular Sector Formula = (θ / 360°) × π(R² − r²)',
        title: 'Step 1: Subtract Inner Sector from Outer Sector → \$A_{\\text{band}} = \\frac{\\theta}{360^\\circ}\\pi(R^2 - r^2)\$!',
        description:
        '• **Outer Sector Area:** **\$\\frac{${fmt(theta)}^\\circ}{360^\\circ}\\pi R^2\$**; **Inner Sector Area:** **\$\\frac{${fmt(theta)}^\\circ}{360^\\circ}\\pi r^2\$**.\n'
            '• Factor out **\$\\frac{\\theta}{360^\\circ}\\pi\$**: **\$A_{\\text{shaded}} = $fracTex \\times ${_piTex(piMode)} \\times (R - r)(R + r)\$**.',
        mathLinesLaTeX: [
          'A_{\\text{shaded}} = $fracTex \\times ${_piTex(piMode)} \\times (R - r)(R + r)',
        ],
        isRuleRecall: true,
      ),
      SectorSegmentAreaStep(
        stepNumber: 2,
        ruleUsed: 'Difference of Two Squares: R² − r² = (R − r)(R + r)',
        title: 'Step 2: Evaluate \$(${fmt(bigR)} - ${fmt(smallR)})(${fmt(bigR)} + ${fmt(smallR)}) = ${fmt(bigR - smallR)} \\times ${fmt(bigR + smallR)} = ${fmt(diffSq)}\$!',
        description:
        '• **\$R - r = ${fmt(bigR)} - ${fmt(smallR)} = ${fmt(bigR - smallR)}\$** and **\$R + r = ${fmt(bigR)} + ${fmt(smallR)} = ${fmt(bigR + smallR)}\$**.\n'
            '• **\$R^2 - r^2 = ${fmt(bigR - smallR)} \\times ${fmt(bigR + smallR)} = \\mathbf{${fmt(diffSq)}}\$**.',
        mathLinesLaTeX: [
          'R^2 - r^2 = (${fmt(bigR)} - ${fmt(smallR)})(${fmt(bigR)} + ${fmt(smallR)}) = \\mathbf{${fmt(diffSq)}}',
        ],
      ),
      SectorSegmentAreaStep(
        stepNumber: 3,
        ruleUsed: 'Multiply to Obtain Shaded Band Area',
        title: 'Step 3: Multiply \$A_{\\text{shaded}} = $fracTex \\times ${_piTex(piMode)} \\times ${fmt(diffSq)} = $bandDisp$u2Tex\$!',
        description:
        '• **Shaded Band Area:** **\$A_{\\text{shaded}} = \\mathbf{$bandDisp$u2Tex}\$** ✓!',
        mathLinesLaTeX: [
          'A_{\\text{shaded}} = $fracTex \\times ${_piTex(piMode)} \\times ${fmt(diffSq)} = \\mathbf{$bandDisp$u2Tex}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Annular Sector Band: } R = ${fmt(bigR)}$uTex, \\; r = ${fmt(smallR)}$uTex, \\; \\theta = ${fmt(theta)}^\\circ';
    return SectorSegmentAreaResult(
      areaMode: 4,
      ruleRecallTitle: 'Concentric Ring Sector Shortcut: A = (θ / 360°) × π(R − r)(R + r)',
      ruleRecallBody:
      'Using **\$R^2 - r^2 = (R - r)(R + r)\$** makes cancelling with **\$360^\\circ\$** and **\$\\pi = \\frac{22}{7}\$** super clean in WAEC exams!',
      finalAnswersLaTeX: {
        'R² − r²': '${fmt(diffSq)}$u2Tex',
        'Shaded Band Area': '\\mathbf{$bandDisp$u2Tex}',
      },
      workingsLaTeX: _buildProtocol(hTex, steps, [
        '\\therefore \\; A_{\\text{shaded}} = \\mathbf{$bandDisp$u2Tex}',
      ]),
      steps: steps,
      canvasData: SectorSegmentAreaCanvasData(
        totalSteps: steps.length,
        visualKind: SectorSegmentAreaVisualKind.annularSector,
        outerRadiusVal: bigR,
        innerRadiusVal: smallR,
        centralAngleDeg: theta,
        sectorAreaVal: bandArea,
        unit: u,
        segmentHighlightSteps: const [1, 3],
        headerLaTeX: hTex,
        subHeaderLaTeX: 'A_{\\text{shaded}} = $fracTex \\times \\pi(${fmt(bigR)}^2 - ${fmt(smallR)}^2) = \\mathbf{$bandDisp$u2Tex}',
        card1Title: 'Outer / Inner',
        card1LaTeX: '${fmt(bigR)}, \\; ${fmt(smallR)}',
        card2Title: 'Angle θ',
        card2LaTeX: '${fmt(theta)}^\\circ',
        card3Title: 'Shaded Area',
        card3LaTeX: '\\mathbf{$bandDisp$u2Tex}',
        bottomSummaryLaTeX:
        'A_{\\text{shaded}} = \\mathbf{$bandDisp$u2Tex}',
      ),
    );
  }
}