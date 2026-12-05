import 'dart:math' as math;
import 'dart:ui';
import '../../../../../core/widgets/math_input_kit.dart';
import 'bearings_and_distances_models.dart';

class BearingsDistancesLogic {
  static const double _eps = 1e-9;
  static const double _degToRad = math.pi / 180.0;
  static const double _radToDeg = 180.0 / math.pi;

  // ===========================================================================
  // CURATED SS2 & WAEC PRESETS (Aligned to NGM SS2 Section 5.3 & Exercise 5c)
  // ===========================================================================
  static const List<BearingsDistancesPreset> examPresets = [
    // Textbook Worked Examples 6 & 7 + Chapter 5 Summary
    BearingsDistancesPreset(
      chipLabel: "Example 6: Tree S36°W from X, S78°E from Y (200 m) → 177 m",
      toolMode: 1,
      p1: "200",
      p2: "S78°E",
      p3: "S36°W",
      unit: "m",
    ),
    BearingsDistancesPreset(
      chipLabel: "Example 7: Ships 159° & 215°, |PA| = 9 km, A→B 256° → 13.6 km",
      toolMode: 2,
      subOption: 0,
      p1: "159",
      p2: "215",
      p3: "9",
      p4: "256",
      unit: "km",
    ),
    BearingsDistancesPreset(
      chipLabel: "Chapter 5 Master Summary: Ratios, ACTS & Sine Rule (p. 55)",
      toolMode: 5,
    ),

    // Bearing Notation Revision (Page 53)
    BearingsDistancesPreset(
      chipLabel: "Convert Compass → 3-Figure: S36°W → 216° (Back: 036°)",
      toolMode: 0,
      p1: "S36°W",
    ),
    BearingsDistancesPreset(
      chipLabel: "Convert 3-Figure → Compass: 102° → S78°E (Back: 282°)",
      toolMode: 0,
      p1: "102",
    ),

    // Exercise 5c Q1–Q10 (All 10 Textbook Problems!)
    BearingsDistancesPreset(
      chipLabel: "Ex. 5c Q1: Flagpole N18°W from X, N40°E from Y (34 m)",
      toolMode: 1,
      p1: "34",
      p2: "N40°E",
      p3: "N18°W",
      unit: "m",
    ),
    BearingsDistancesPreset(
      chipLabel: "Ex. 5c Q2: Walk West 4 km → 197° until SW (225°) of Start",
      toolMode: 3,
      subOption: 0,
      p1: "270",
      p2: "4",
      p3: "197",
      p4: "225",
      unit: "km",
    ),
    BearingsDistancesPreset(
      chipLabel: "Ex. 5c Q3: Walk 285 m on 078° → South to 307 m from A",
      toolMode: 3,
      subOption: 1,
      p1: "078",
      p2: "285",
      p3: "180",
      p4: "307",
      unit: "m",
    ),
    BearingsDistancesPreset(
      chipLabel: "Ex. 5c Q4: House 319° from A, 288° from B (317 m East)",
      toolMode: 1,
      p1: "317",
      p2: "319",
      p3: "288",
      unit: "m",
    ),
    BearingsDistancesPreset(
      chipLabel: "Ex. 5c Q5: Ships 225° & 116° from P, |AB| = 3.9 km (258°)",
      toolMode: 2,
      subOption: 1,
      p1: "225",
      p2: "116",
      p3: "3.9",
      p4: "258",
      unit: "km",
    ),
    BearingsDistancesPreset(
      chipLabel: "Ex. 5c Q6 (WAEC): Flight N45°E 200 km → S60°E to East of X",
      toolMode: 3,
      subOption: 0,
      p1: "N45°E",
      p2: "200",
      p3: "S60°E",
      p4: "090",
      unit: "km",
    ),
    BearingsDistancesPreset(
      chipLabel: "Ex. 5c Q7 (Fig. 5.16): Hanging Mass (38°, 74°, 2.6 m String)",
      toolMode: 4,
      subOption: 1,
      p1: "38",
      p2: "74",
      p3: "2.6",
      unit: "m",
    ),
    BearingsDistancesPreset(
      chipLabel: "Ex. 5c Q8: Aircraft Detour (27°, 66°, |AC| = 220 km → |AB|)",
      toolMode: 4,
      subOption: 1,
      p1: "66",
      p2: "27",
      p3: "220",
      unit: "km",
    ),
    BearingsDistancesPreset(
      chipLabel: "Ex. 5c Q9 (Fig. 5.17): Pole Stay Wires (58°, 67°, |AB| = 21 m)",
      toolMode: 4,
      subOption: 0,
      p1: "58",
      p2: "67",
      p3: "21",
      unit: "m",
    ),
    BearingsDistancesPreset(
      chipLabel: "Ex. 5c Q10: Building Elevation 25° & 37°, |AB| = 57 m",
      toolMode: 4,
      subOption: 2,
      p1: "25",
      p2: "37",
      p3: "57",
      unit: "m",
    ),
  ];

  // ===========================================================================
  // UNIVERSAL BEARING PARSER (3-FIGURE, COMPASS N/S-E/W & CARDINAL WORDS!)
  // ===========================================================================

  /// Parses ANY bearing notation into a normalized 3-figure bearing in `[0°, 360°)`:
  /// - 3-figure / numeric: `"078"`, `"159°"`, `"216"`
  /// - Compass notation: `"S36°W"`, `"S78°E"`, `"N18°W"`, `"N45°E"`, `"N 40 E"`
  /// - Cardinal / intercardinal words: `"N"`, `"E"`, `"S"`, `"W"`, `"NE"`, `"SE"`, `"SW"`, `"NW"`, `"North"`, `"East"`, `"South"`, `"West"`
  static _ParsedBearing _parseBearing(String raw, String fieldName) {
    final String s = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll('−', '-')
        .trim();
    if (s.isEmpty) {
      throw FormatException('Please enter a bearing for $fieldName.');
    }

    final String up = s.toUpperCase().replaceAll(' ', '');

    // 1. Named cardinal / intercardinal directions
    const Map<String, ({double deg, String label})> cardinals = {
      'N': (deg: 0.0, label: 'Due North (000°)'),
      'NORTH': (deg: 0.0, label: 'Due North (000°)'),
      'NE': (deg: 45.0, label: 'North-East (N45°E = 045°)'),
      'NORTHEAST': (deg: 45.0, label: 'North-East (N45°E = 045°)'),
      'E': (deg: 90.0, label: 'Due East (090°)'),
      'EAST': (deg: 90.0, label: 'Due East (090°)'),
      'SE': (deg: 135.0, label: 'South-East (S45°E = 135°)'),
      'SOUTHEAST': (deg: 135.0, label: 'South-East (S45°E = 135°)'),
      'S': (deg: 180.0, label: 'Due South (180°)'),
      'SOUTH': (deg: 180.0, label: 'Due South (180°)'),
      'SW': (deg: 225.0, label: 'South-West (S45°W = 225°)'),
      'SOUTHWEST': (deg: 225.0, label: 'South-West (S45°W = 225°)'),
      'W': (deg: 270.0, label: 'Due West (270°)'),
      'WEST': (deg: 270.0, label: 'Due West (270°)'),
      'NW': (deg: 315.0, label: 'North-West (N45°W = 315°)'),
      'NORTHWEST': (deg: 315.0, label: 'North-West (N45°W = 315°)'),
    };
    if (cardinals.containsKey(up)) {
      final c = cardinals[up]!;
      return _ParsedBearing(
        deg3Fig: c.deg,
        wasCompass: true,
        origText: raw.trim(),
        conversionLaTeX:
        '\\text{${_escTexText(c.label)}} \\implies \\mathbf{${fmt3FigLaTeX(c.deg)}}',
      );
    }

    // 2. Compass bearing: e.g. S36W, N45E, N18.5W, S78E
    final RegExp compReg = RegExp(r'^([NS])(\d+(?:\.\d+)?)([EW])$');
    final RegExpMatch? cm = compReg.firstMatch(up);
    if (cm != null) {
      final String ns = cm.group(1)!;
      final double ang = double.parse(cm.group(2)!);
      final String ew = cm.group(3)!;
      if (ang < 0 || ang > 90) {
        throw FormatException(
          'The acute angle in compass bearing "$raw" must lie between 0° and 90°.',
        );
      }

      double deg;
      String convTex;
      final String angFmt = fmt(ang, decimals: 1);
      if (ns == 'N' && ew == 'E') {
        deg = ang;
        convTex =
        '\\text{N}$angFmt^\\circ\\text{E} = 000^\\circ + $angFmt^\\circ = \\mathbf{${fmt3FigLaTeX(deg)}}';
      } else if (ns == 'S' && ew == 'E') {
        deg = 180.0 - ang;
        convTex =
        '\\text{S}$angFmt^\\circ\\text{E} = 180^\\circ - $angFmt^\\circ = \\mathbf{${fmt3FigLaTeX(deg)}}';
      } else if (ns == 'S' && ew == 'W') {
        deg = 180.0 + ang;
        convTex =
        '\\text{S}$angFmt^\\circ\\text{W} = 180^\\circ + $angFmt^\\circ = \\mathbf{${fmt3FigLaTeX(deg)}}';
      } else {
        deg = 360.0 - ang;
        convTex =
        '\\text{N}$angFmt^\\circ\\text{W} = 360^\\circ - $angFmt^\\circ = \\mathbf{${fmt3FigLaTeX(deg)}}';
      }
      deg = deg % 360.0;
      return _ParsedBearing(
        deg3Fig: deg,
        wasCompass: true,
        origText: '$ns$angFmt°$ew',
        conversionLaTeX: convTex,
      );
    }

    // 3. Standard 3-figure numeric bearing (0 to 360)
    final double? val = double.tryParse(up);
    if (val == null || val.isNaN || val.isInfinite || val < 0 || val > 360) {
      throw FormatException(
        '"$raw" is not a valid bearing for $fieldName. Enter a 3-figure bearing (000–360) or compass bearing (e.g. S36°W, N45°E).',
      );
    }
    final double norm = val % 360.0;
    return _ParsedBearing(
      deg3Fig: norm,
      wasCompass: false,
      origText: fmt3FigPlain(norm),
    );
  }

  static double _parsePositive(String raw, String fieldName) {
    final String cleaned = MathInputSanitizer.sanitize(raw)
        .replaceAll(',', '')
        .replaceAll('km', '')
        .replaceAll('m', '')
        .replaceAll(' ', '')
        .trim();
    if (cleaned.isEmpty) {
      throw FormatException('Please enter a positive number for $fieldName.');
    }
    final double? val = double.tryParse(cleaned);
    if (val == null || val.isNaN || val.isInfinite || val <= 0) {
      throw FormatException('$fieldName must be greater than 0.');
    }
    return val;
  }

  static double _parseAcuteAngle(String raw, String fieldName) {
    final String cleaned = MathInputSanitizer.sanitize(raw)
        .replaceAll('°', '')
        .replaceAll(' ', '')
        .trim();
    final double? val = double.tryParse(cleaned);
    if (val == null || val <= 0 || val >= 180) {
      throw FormatException('$fieldName must be between 0° and 180°.');
    }
    return val;
  }

  static String fmt(double value, {int decimals = 2}) {
    if (value.isNaN || value.isInfinite) return '0';
    if (value.abs() < 1e-10) return '0';
    if ((value - value.roundToDouble()).abs() < 1e-7) {
      return value.round().toString();
    }
    String fixed = value.toStringAsFixed(decimals);
    if (fixed.contains('.')) {
      fixed = fixed.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return fixed;
  }

  static String fmt3Sf(double val) {
    if (val.isNaN || val.isInfinite || val.abs() < 1e-12) return '0';
    final double absVal = val.abs();
    final int mag = (math.log(absVal) / math.ln10).floor();
    final int dec = math.max(0, 2 - mag);
    return val.toStringAsFixed(dec);
  }

  static String fmtSin4(double deg) => math.sin(deg * _degToRad).toStringAsFixed(4);

  /// Formats a bearing in true 3-figure notation (`005°`, `045°`, `159°`, `294.8°`).
  static String fmt3FigPlain(double deg) {
    double d = deg % 360.0;
    if (d < 0) d += 360.0;
    if ((d - d.roundToDouble()).abs() < 1e-5) {
      final int r = d.round() % 360;
      return '${r.toString().padLeft(3, '0')}°';
    }
    final int whole = d.floor();
    final String decPart = d.toStringAsFixed(1).split('.')[1];
    return '${whole.toString().padLeft(3, '0')}.$decPart°';
  }

  static String fmt3FigLaTeX(double deg) =>
      fmt3FigPlain(deg).replaceAll('°', '^\\circ');

  static String toCompassPlain(double deg) {
    double d = deg % 360.0;
    if (d < 0) d += 360.0;
    if (d.abs() < 1e-5 || (360.0 - d).abs() < 1e-5) return 'Due North';
    if ((d - 90.0).abs() < 1e-5) return 'Due East';
    if ((d - 180.0).abs() < 1e-5) return 'Due South';
    if ((d - 270.0).abs() < 1e-5) return 'Due West';
    if (d < 90.0) return 'N${fmt(d, decimals: 1)}°E';
    if (d < 180.0) return 'S${fmt(180.0 - d, decimals: 1)}°E';
    if (d < 270.0) return 'S${fmt(d - 180.0, decimals: 1)}°W';
    return 'N${fmt(360.0 - d, decimals: 1)}°W';
  }

  static double backBearingOf(double deg) => (deg + 180.0) % 360.0;

  /// Smallest angle in `[0°, 180°]` between two bearing rays from the same point.
  static double angleBetweenBearings(double b1, double b2) {
    double diff = (b1 - b2).abs() % 360.0;
    if (diff > 180.0) diff = 360.0 - diff;
    return diff;
  }

  /// Unit vector in math (East = +x, North = +y) coordinates for a 3-figure bearing.
  static Offset _bearingUnitVec(double deg) {
    final double r = deg * _degToRad;
    return Offset(math.sin(r), math.cos(r));
  }

  static String _sinEvalNote(double deg) {
    final String dTex = '${fmt(deg, decimals: 1)}^\\circ';
    final String sVal = fmtSin4(deg);
    if (deg > 90.0 + _eps) {
      return '\\sin $dTex = \\sin(180^\\circ - $dTex) = \\sin ${fmt(180.0 - deg, decimals: 1)}^\\circ = $sVal';
    }
    return '\\sin $dTex = $sVal';
  }

  // ===========================================================================
  // LATEX ESCAPING & FULL-WORKING SECTION 3 PROTOCOL BUILDER
  // ===========================================================================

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
        .replaceAll('**', '')
        .trim();

    final RegExp mathReg = RegExp(r'\$([^$]+)\$');
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±|°|△|∠)');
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
          case '→':
            out.write(' \\to ');
            break;
          case '≈':
            out.write(' \\approx ');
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
          case '✓':
            out.write(' \\checkmark ');
            break;
          case '∴':
            out.write('\\therefore ');
            break;
          case '±':
            out.write(' \\pm ');
            break;
          case '°':
            out.write('^\\circ');
            break;
          case '△':
            out.write('\\triangle ');
            break;
          case '∠':
            out.write('\\angle ');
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

  static String _ensurePureLaTeX(String tex) {
    return tex
        .replaceAll('∴', '\\therefore ')
        .replaceAll('×', ' \\times ')
        .replaceAll('÷', ' \\div ')
        .replaceAll('≈', ' \\approx ')
        .replaceAll('−', '-')
        .replaceAll('±', '\\pm ')
        .replaceAll('°', '^\\circ')
        .replaceAll('△', '\\triangle ')
        .replaceAll('∠', '\\angle ')
        .replaceAll('≤', ' \\le ')
        .replaceAll('≥', ' \\ge ')
        .replaceAll('≠', ' \\neq ');
  }

  static String _ruleReasonToLaTeX(String reason) {
    final RegExp symReg = RegExp(r'(→|≈|−|×|÷|=|≠|≤|≥|✓|∴|±|°|△|∠)');
    final StringBuffer out = StringBuffer();
    int p = 0;
    for (final RegExpMatch sm in symReg.allMatches(reason)) {
      if (sm.start > p) {
        final String sub = reason.substring(p, sm.start);
        if (sub.isNotEmpty) out.write('\\text{${_escTexText(sub)}}');
      }
      switch (sm.group(0)) {
        case '→':
          out.write(' \\to ');
          break;
        case '≈':
          out.write(' \\approx ');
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
        case '✓':
          out.write(' \\checkmark ');
          break;
        case '∴':
          out.write('\\therefore ');
          break;
        case '±':
          out.write(' \\pm ');
          break;
        case '°':
          out.write('^\\circ');
          break;
        case '△':
          out.write('\\triangle ');
          break;
        case '∠':
          out.write('\\angle ');
          break;
      }
      p = sm.end;
    }
    if (p < reason.length) {
      final String tail = reason.substring(p);
      if (tail.isNotEmpty) out.write('\\text{${_escTexText(tail)}}');
    }
    return out.toString();
  }

  /// Builds the full, unabridged mathematical working for Section 3
  /// ("Exam-Ready Solution Protocol"), printing Given Information, every
  /// Step Title, its Rule/Reason, and every single indented LaTeX equation
  /// line by line so young SS2 students follow every North-line deduction cleanly.
  static List<String> _buildProtocol(
      String headerTex,
      List<String> givenSummaryItems,
      List<BearingsDistancesStep> steps,
      List<String> summaryLines,
      ) {
    final List<String> lines = [
      _ensurePureLaTeX(headerTex),
    ];

    if (givenSummaryItems.isNotEmpty) {
      lines.add('');
      lines.add('\\textbf{Given Navigation / Geometry Setup:}');
      for (final g in givenSummaryItems) {
        lines.add('\\bullet \\; ${_ruleReasonToLaTeX(g)}');
      }
    }

    for (final st in steps) {
      lines.add('');
      lines.add(
        '\\textbf{Step ${st.stepNumber}:} \\; ${_richTitleToLaTeX(st.title)}',
      );
      lines.add(
        '\\quad \\textit{Rule / Reason: } ${_ruleReasonToLaTeX(st.ruleUsed)}',
      );
      for (final mLine in st.mathLinesLaTeX) {
        final String trimmed = mLine.trim();
        if (trimmed.isNotEmpty) {
          lines.add('\\qquad ${_ensurePureLaTeX(trimmed)}');
        }
      }
    }

    lines.add('');
    for (final sLine in summaryLines) {
      if (sLine.trim().isNotEmpty) {
        lines.add(_ensurePureLaTeX(sLine.trim()));
      }
    }
    return lines;
  }

  // ===========================================================================
  // MASTER SOLVER ROUTER
  // ===========================================================================

  static BearingsDistancesResult solve({
    required int toolMode,
    int subOption = 0,
    String p1Raw = '',
    String p2Raw = '',
    String p3Raw = '',
    String p4Raw = '',
    String unitRaw = 'm',
  }) {
    try {
      final String unit = unitRaw.trim().isEmpty ? 'm' : unitRaw.trim();
      switch (toolMode) {
        case 0:
          return _solveBearingConverter(p1Raw);
        case 1:
          return _solveEastWestBaseline(
            distRaw: p1Raw,
            bearingFromWestRaw: p2Raw,
            bearingFromEastRaw: p3Raw,
            unit: unit,
          );
        case 2:
          return _solveTwoShipsFromPort(
            knownDistanceBetweenShips: subOption == 1,
            bARaw: p1Raw,
            bBRaw: p2Raw,
            distRaw: p3Raw,
            crossBearingRaw: p4Raw,
            unit: unit,
          );
        case 3:
          return _solveTwoLegJourney(
            givenFinalDistance: subOption == 1,
            leg1BearRaw: p1Raw,
            leg1DistRaw: p2Raw,
            leg2BearRaw: p3Raw,
            finalParamRaw: p4Raw,
            unit: unit,
          );
        case 4:
          return _solveRealLifeApplications(
            subOption: subOption,
            p1Raw: p1Raw,
            p2Raw: p2Raw,
            p3Raw: p3Raw,
            unit: unit,
          );
        case 5:
          return _solveChapter5MasterSummary();
        default:
          return BearingsDistancesResult.error(
            toolMode: toolMode,
            message: 'Unknown Bearings & Distances tool mode.',
          );
      }
    } catch (e) {
      return BearingsDistancesResult.error(
        toolMode: toolMode,
        message: e is FormatException
            ? e.message
            : 'Please check your input values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: COMPASS ↔ 3-FIGURE BEARING & BACK-BEARING CONVERTER (PAGE 53)
  // ===========================================================================

  static BearingsDistancesResult _solveBearingConverter(String rawBearing) {
    final b = _parseBearing(rawBearing, 'Bearing');
    final double d = b.deg3Fig;
    final String threeFig = fmt3FigPlain(d);
    final String comp = toCompassPlain(d);
    final double back = backBearingOf(d);
    final String backThreeFig = fmt3FigPlain(back);
    final String backComp = toCompassPlain(back);

    final String backRuleTex = d < 180.0
        ? '${fmt3FigLaTeX(d)} + 180^\\circ = \\mathbf{${fmt3FigLaTeX(back)}}'
        : '${fmt3FigLaTeX(d)} - 180^\\circ = \\mathbf{${fmt3FigLaTeX(back)}}';

    final List<String> given = [
      'Input bearing: ${b.origText}',
      'Remember: 3-figure bearings ALWAYS measure CLOCKWISE from true North (000°) using 3 digits!',
    ];

    final List<BearingsDistancesStep> steps = [
      BearingsDistancesStep(
        stepNumber: 1,
        ruleUsed: 'Convert Between Compass Bearing (N/S–E/W) and 3-Figure Bearing (Clockwise from N)',
        title: 'Step 1: Equivalent Representations → 3-Figure = **$threeFig** | Compass = **$comp**!',
        description: b.wasCompass
            ? '• Read the compass bearing **${b.origText}** carefully from North (**000°**) or South (**180°**) and convert to clockwise angle from **North**:'
            : '• Locate **$threeFig** in the compass quadrants (**N = 000°, E = 090°, S = 180°, W = 270°**) and measure the acute angle from North or South:',
        mathLinesLaTeX: [
          if (b.conversionLaTeX != null) b.conversionLaTeX!,
          '\\text{3-Figure Bearing} = \\mathbf{${fmt3FigLaTeX(d)}}, \\qquad \\text{Compass Bearing} = \\mathbf{\\text{${_escTexText(comp)}}}',
        ],
        isRuleRecall: true,
      ),
      BearingsDistancesStep(
        stepNumber: 2,
        ruleUsed: 'Back-Bearing (Reverse Bearing) Rule: Add 180° if < 180°; Subtract 180° if ≥ 180°',
        title: 'Step 2: Reverse / Back-Bearing = **$backThreeFig** (**$backComp**) ✓!',
        description:
        '• If the bearing of **B from A** is **$threeFig**, then the reverse bearing of **A from B** points in the exact opposite direction (**${d < 180.0 ? "+ 180°" : "− 180°"}**):',
        mathLinesLaTeX: [
          '\\text{Back-Bearing} = $backRuleTex \\quad (\\text{Compass: } \\text{${_escTexText(backComp)}})',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Bearing Conversion: } ${fmt3FigLaTeX(d)} \\iff \\text{${_escTexText(comp)}} \\quad (\\text{Back: } ${fmt3FigLaTeX(back)})';

    return BearingsDistancesResult(
      toolMode: 0,
      ruleRecallTitle: '3-Figure Bearings Always Start at North (000°) & Turn Clockwise!',
      ruleRecallBody:
      'Quick compass conversion: **NθE = θ**, **SθE = 180° − θ**, **SθW = 180° + θ**, **NθW = 360° − θ**. For the **reverse (back) bearing**, simply add or subtract **180°**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        '3-Figure Bearing': '\\mathbf{${fmt3FigLaTeX(d)}}',
        'Compass Bearing': '\\mathbf{\\text{${_escTexText(comp)}}}',
        'Back-Bearing (3-Fig.)': '\\mathbf{${fmt3FigLaTeX(back)}}',
        'Back-Bearing (Compass)': '\\text{${_escTexText(backComp)}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; ${fmt3FigLaTeX(d)} = \\text{${_escTexText(comp)}}, \\qquad \\text{Back-Bearing} = \\mathbf{${fmt3FigLaTeX(back)}} \\; (\\text{${_escTexText(backComp)}})',
      ]),
      steps: steps,
      canvasData: BearingsCanvasData(
        totalSteps: steps.length,
        visualKind: BearingsVisualKind.compassRoseBoard,
        bearingDeg: d,
        backBearingDeg: back,
        threeFigureText: threeFig,
        compassText: comp,
        backBearingText: '$backThreeFig ($backComp)',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Forward: } ${fmt3FigLaTeX(d)} \\; (\\text{${_escTexText(comp)}}) \\quad | \\quad \\text{Back: } ${fmt3FigLaTeX(back)} \\; (\\text{${_escTexText(backComp)}})',
        card1Title: '3-Figure',
        card1LaTeX: '\\mathbf{${fmt3FigLaTeX(d)}}',
        card2Title: 'Compass',
        card2LaTeX: '\\mathbf{\\text{${_escTexText(comp)}}}',
        card3Title: 'Back-Bearing',
        card3LaTeX: '\\mathbf{${fmt3FigLaTeX(back)}}',
        bottomSummaryLaTeX:
        '${fmt3FigLaTeX(d)} \\iff \\text{${_escTexText(comp)}} \\quad | \\quad \\text{Reverse} = ${fmt3FigLaTeX(back)}',
      ),
    );
  }

  // ===========================================================================
  // MODE 1: EAST–WEST BASELINE TWO-POINT BEARINGS (EXAMPLE 6, EX. 5c Q1 & Q4)
  // ===========================================================================

  static BearingsDistancesResult _solveEastWestBaseline({
    required String distRaw,
    required String bearingFromWestRaw,
    required String bearingFromEastRaw,
    required String unit,
  }) {
    final double baseD = _parsePositive(distRaw, 'East–West Baseline Distance |YX|');
    final bY = _parseBearing(bearingFromWestRaw, 'Bearing of Target T from West Point Y');
    final bX = _parseBearing(bearingFromEastRaw, 'Bearing of Target T from East Point X');

    // Place Y = (0, 0) and X = (baseD, 0) (X is due East of Y: bearing Y→X = 090°, X→Y = 270°)
    final Offset dY = _bearingUnitVec(bY.deg3Fig);
    final Offset dX = _bearingUnitVec(bX.deg3Fig);

    // Solve Y + tY * dY = X + tX * dX  =>  tY * dY - tX * dX = (baseD, 0)
    // Determinant = dY.dx * (-dX.dy) - dY.dy * (-dX.dx) = dY.dy * dX.dx - dY.dx * dX.dy
    final double det = dY.dy * dX.dx - dY.dx * dX.dy;
    if (det.abs() < 1e-6) {
      throw const FormatException(
        'The two bearing rays from Y and X are parallel and never intersect! Please check the bearings.',
      );
    }

    // Using Cramer's rule:
    // tY * dY.dx - tX * dX.dx = baseD
    // tY * dY.dy - tX * dX.dy = 0
    // => tY = (baseD * (-dX.dy)) / (dY.dx * (-dX.dy) - dY.dy * (-dX.dx)) = (-baseD * dX.dy) / (-det) = baseD * dX.dy / det
    // Wait let's check directly:
    // detM = dY.dx * (-dX.dy) - (-dX.dx) * dY.dy = dY.dy * dX.dx - dY.dx * dX.dy = det
    // tY = (baseD * (-dX.dy) - 0) / det = -baseD * dX.dy / det
    // tX = (dY.dx * 0 - baseD * dY.dy) / det = -baseD * dY.dy / det
    final double distYT = (-baseD * dX.dy) / det;
    final double distXT = (-baseD * dY.dy) / det;

    if (distYT <= _eps || distXT <= _eps) {
      throw FormatException(
        'The two sightlines from Y (${fmt3FigPlain(bY.deg3Fig)}) and X (${fmt3FigPlain(bX.deg3Fig)}) diverge instead of meeting at a target point T! Please check which point is East and which is West.',
      );
    }

    final Offset ptY = Offset.zero;
    final Offset ptX = Offset(baseD, 0.0);
    final Offset ptT = ptY + dY * distYT;

    // Exact interior angles of △XYT
    final double angY = angleBetweenBearings(bY.deg3Fig, 90.0);
    final double angX = angleBetweenBearings(bX.deg3Fig, 270.0);
    final double angT = 180.0 - (angY + angX);

    final String yt3Sf = fmt3Sf(distYT);
    final String xt3Sf = fmt3Sf(distXT);
    final String ytWhole = distYT.round().toString();

    final List<String> given = [
      'East–West baseline: Point X is ${fmt(baseD)} $unit due East of point Y (bearing Y→X = 090°, X→Y = 270°)',
      'Bearing of target T from West point Y: ${bY.origText} (${fmt3FigPlain(bY.deg3Fig)})',
      'Bearing of target T from East point X: ${bX.origText} (${fmt3FigPlain(bX.deg3Fig)})',
    ];

    final List<BearingsDistancesStep> steps = [];
    int stepNum = 1;

    if (bY.wasCompass || bX.wasCompass) {
      steps.add(BearingsDistancesStep(
        stepNumber: stepNum++,
        ruleUsed: 'Convert Compass Bearings to 3-Figure Bearings (Clockwise from North)',
        title: 'Step 1: Convert to 3-Figure Bearings → From Y = **${fmt3FigPlain(bY.deg3Fig)}**, From X = **${fmt3FigPlain(bX.deg3Fig)}**!',
        description:
        '• Converting both sightings to 3-figure bearings from North (**000°**) makes finding the interior angles along the East–West line (**090° / 270°**) effortless:',
        mathLinesLaTeX: [
          if (bY.conversionLaTeX != null) '\\text{From } Y: \\; ${bY.conversionLaTeX}',
          if (bX.conversionLaTeX != null) '\\text{From } X: \\; ${bX.conversionLaTeX}',
        ],
        isRuleRecall: true,
      ));
    }

    final int angStepIdx = stepNum;
    steps.add(BearingsDistancesStep(
      stepNumber: stepNum++,
      ruleUsed: 'Use Vertical North Lines (N⊥East–West) & Triangle Angle Sum = 180°',
      title: 'Step ${stepNum - 1}: Find Interior Angles → **\$X\\hat{Y}T = ${fmt(angY, decimals: 1)}^\\circ\$**, **\$Y\\hat{X}T = ${fmt(angX, decimals: 1)}^\\circ\$**, **\$Y\\hat{T}X = ${fmt(angT, decimals: 1)}^\\circ\$**!',
      description:
      '• At **Y**, due East is **090°**; the angle between East (**090°**) and ray **YT** (**${fmt3FigPlain(bY.deg3Fig)}**) is **\$X\\hat{Y}T = ${fmt(angY, decimals: 1)}^\\circ\$**.\n'
          '• At **X**, due West is **270°**; the angle between West (**270°**) and ray **XT** (**${fmt3FigPlain(bX.deg3Fig)}**) is **\$Y\\hat{X}T = ${fmt(angX, decimals: 1)}^\\circ\$**.\n'
          '• Subtract both from **180°** to obtain the third angle **\$Y\\hat{T}X\$** opposite baseline **|YX| = ${fmt(baseD)} $unit**:',
      mathLinesLaTeX: [
        'X\\hat{Y}T = \\text{angle between } 090^\\circ \\text{ and } ${fmt3FigLaTeX(bY.deg3Fig)} = \\mathbf{${fmt(angY, decimals: 1)}^\\circ}',
        'Y\\hat{X}T = \\text{angle between } 270^\\circ \\text{ and } ${fmt3FigLaTeX(bX.deg3Fig)} = \\mathbf{${fmt(angX, decimals: 1)}^\\circ}',
        'Y\\hat{T}X = 180^\\circ - (${fmt(angY, decimals: 1)}^\\circ + ${fmt(angX, decimals: 1)}^\\circ) = 180^\\circ - ${fmt(angY + angX, decimals: 1)}^\\circ = \\mathbf{${fmt(angT, decimals: 1)}^\\circ}',
      ],
      isRuleRecall: steps.isEmpty,
    ));

    final int sineStepIdx = stepNum;
    steps.add(BearingsDistancesStep(
      stepNumber: stepNum++,
      ruleUsed: 'The Sine Rule in △XYT (Put Unknown |YT| on Top-Left)',
      title: 'Step ${stepNum - 1}: Find Distance **|YT| = $yt3Sf $unit** (Nearest Whole: **$ytWhole $unit**) and **|XT| = $xt3Sf $unit** ✓!',
      description:
      '• In **\$\\triangle XYT\$**, baseline **|YX| = ${fmt(baseD)} $unit** sits opposite **\$Y\\hat{T}X = ${fmt(angT, decimals: 1)}^\\circ\$**.\n'
          '• Apply the Sine Rule to calculate **|YT|** (opposite **\$Y\\hat{X}T\$**) and **|XT|** (opposite **\$X\\hat{Y}T\$**):',
      mathLinesLaTeX: [
        '\\frac{|YT|}{\\sin Y\\hat{X}T} = \\frac{|YX|}{\\sin Y\\hat{T}X} \\implies \\frac{|YT|}{\\sin ${fmt(angX, decimals: 1)}^\\circ} = \\frac{${fmt(baseD)}}{\\sin ${fmt(angT, decimals: 1)}^\\circ}',
        _sinEvalNote(angT),
        '|YT| = \\frac{${fmt(baseD)} \\times \\sin ${fmt(angX, decimals: 1)}^\\circ}{\\sin ${fmt(angT, decimals: 1)}^\\circ} = \\frac{${fmt(baseD)} \\times ${fmtSin4(angX)}}{${fmtSin4(angT)}} = ${fmt(distYT, decimals: 2)}\\text{ $unit} \\approx \\mathbf{$yt3Sf\\text{ $unit}} \\; (\\text{nearest whole: } $ytWhole\\text{ $unit})',
        '|XT| = \\frac{${fmt(baseD)} \\times \\sin ${fmt(angY, decimals: 1)}^\\circ}{\\sin ${fmt(angT, decimals: 1)}^\\circ} = \\frac{${fmt(baseD)} \\times ${fmtSin4(angY)}}{${fmtSin4(angT)}} = ${fmt(distXT, decimals: 2)}\\text{ $unit} \\approx \\mathbf{$xt3Sf\\text{ $unit}}',
      ],
    ));

    final String hTex =
        '\\textbf{East–West Bearings: } |YX| = ${fmt(baseD)}\\text{ $unit} \\implies |YT| = \\mathbf{$yt3Sf\\text{ $unit}}, \\; |XT| = \\mathbf{$xt3Sf\\text{ $unit}}';

    return BearingsDistancesResult(
      toolMode: 1,
      ruleRecallTitle: 'Worked Example 6 Strategy: Vertical North Lines Meet an East–West Line at 90°!',
      ruleRecallBody:
      'Draw vertical **North arrows** at BOTH **Y** and **X**! East is **090°** and West is **270°**, giving interior angles **\$X\\hat{Y}T\$** and **\$Y\\hat{X}T\$** directly, then **180°** gives **\$Y\\hat{T}X\$** for the Sine Rule!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Interior Angles': '${fmt(angY, decimals: 1)}^\\circ, \\; ${fmt(angX, decimals: 1)}^\\circ, \\; ${fmt(angT, decimals: 1)}^\\circ',
        'Distance |YT| (from Y)': '\\mathbf{$yt3Sf\\text{ $unit}} \\; (\\text{whole: } $ytWhole\\text{ $unit})',
        'Distance |XT| (from X)': '\\mathbf{$xt3Sf\\text{ $unit}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; |YT| = \\mathbf{$yt3Sf\\text{ $unit}} \\; ($ytWhole\\text{ $unit to nearest whole}), \\qquad |XT| = \\mathbf{$xt3Sf\\text{ $unit}}',
      ]),
      steps: steps,
      canvasData: BearingsCanvasData(
        totalSteps: steps.length,
        visualKind: BearingsVisualKind.navigationTriangleBoard,
        pt1: ptY,
        pt2: ptX,
        pt3: ptT,
        v1Label: 'Y',
        v2Label: 'X',
        v3Label: 'T',
        showNorthAtV1: true,
        showNorthAtV2: true,
        showNorthAtV3: false,
        side12Label: '${fmt(baseD)} $unit (E–W)',
        side13Label: '|YT| = $yt3Sf $unit',
        side23Label: '|XT| = $xt3Sf $unit',
        angle1Label: '${fmt(angY, decimals: 1)}°',
        angle2Label: '${fmt(angX, decimals: 1)}°',
        angle3Label: '${fmt(angT, decimals: 1)}°',
        mapSubtitle: 'True-to-Scale Navigation Map (Fig. 5.14 Style — Parallel North Lines at Y & X)',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: [angStepIdx],
        stage3HighlightSteps: [sineStepIdx],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        'X\\hat{Y}T = ${fmt(angY, decimals: 1)}^\\circ, \\; Y\\hat{X}T = ${fmt(angX, decimals: 1)}^\\circ, \\; Y\\hat{T}X = ${fmt(angT, decimals: 1)}^\\circ',
        card1Title: 'Angle at T',
        card1LaTeX: '${fmt(angT, decimals: 1)}^\\circ',
        card2Title: 'Distance |YT|',
        card2LaTeX: '\\mathbf{$yt3Sf\\text{ $unit}}',
        card3Title: 'Distance |XT|',
        card3LaTeX: '\\mathbf{$xt3Sf\\text{ $unit}}',
        bottomSummaryLaTeX:
        '|YT| = \\mathbf{$yt3Sf\\text{ $unit}} \\quad | \\quad |XT| = \\mathbf{$xt3Sf\\text{ $unit}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 2: TWO SHIPS / OBJECTS FROM PORT P (EXAMPLE 7 & EXERCISE 5c Q5)
  // ===========================================================================

  static BearingsDistancesResult _solveTwoShipsFromPort({
    required bool knownDistanceBetweenShips, // false = Example 7 (|PA| & bearing A→B), true = Ex. 5c Q5 (|AB| & bearing B→A)
    required String bARaw,
    required String bBRaw,
    required String distRaw,
    required String crossBearingRaw,
    required String unit,
  }) {
    final bPA = _parseBearing(bARaw, 'Bearing of Ship A from Port P');
    final bPB = _parseBearing(bBRaw, 'Bearing of Ship B from Port P');
    final double givenDist = _parsePositive(
      distRaw,
      knownDistanceBetweenShips ? 'Distance |AB| Between Ships' : 'Distance |PA| from Port P',
    );
    final bCross = _parseBearing(
      crossBearingRaw,
      knownDistanceBetweenShips ? 'Bearing of Ship A from Ship B' : 'Bearing of Ship B from Ship A',
    );

    final double angP = angleBetweenBearings(bPA.deg3Fig, bPB.deg3Fig);
    if (angP <= _eps || angP >= 180.0 - _eps) {
      throw const FormatException(
        'The bearings of A and B from P are collinear (0° or 180° apart) and do not form a triangle.',
      );
    }

    // Back-bearings to Port P from A and from B
    final double backPfromA = backBearingOf(bPA.deg3Fig);
    final double backPfromB = backBearingOf(bPB.deg3Fig);

    // Cross bearing:
    // If Example 7 (subOption 0): bCross is bearing of B from A -> angle at A = angle(backPfromA, bCross)
    // If Ex. 5c Q5 (subOption 1): bCross is bearing of A from B -> angle at B = angle(backPfromB, bCross)
    double angA, angB;
    String crossStepTitle;
    List<String> crossLines;

    if (!knownDistanceBetweenShips) {
      angA = angleBetweenBearings(backPfromA, bCross.deg3Fig);
      if (angP + angA >= 180.0 - _eps) {
        throw FormatException(
          'Impossible bearings! B^PA (${fmt(angP)}°) + PÂB (${fmt(angA)}°) = ${fmt(angP + angA)}° ≥ 180°.',
        );
      }
      angB = 180.0 - (angP + angA);

      final double coIntNap = bPA.deg3Fig <= 180.0
          ? (180.0 - bPA.deg3Fig)
          : (bPA.deg3Fig - 180.0);

      crossStepTitle =
      'Step 2: Use Parallel North Lines at **A** → **\$P\\hat{A}B = ${fmt(angA, decimals: 1)}^\\circ\$** and **\$\\hat{B} = ${fmt(angB, decimals: 1)}^\\circ\$**!';
      crossLines = [
        '\\text{Back-bearing of } P \\text{ from } A = ${fmt3FigLaTeX(bPA.deg3Fig)} ${bPA.deg3Fig < 180 ? "+" : "-"} 180^\\circ = \\mathbf{${fmt3FigLaTeX(backPfromA)}} \\; (\\text{co-interior } N\\hat{A}P = ${fmt(coIntNap, decimals: 1)}^\\circ)',
        'P\\hat{A}B = \\text{angle between } ${fmt3FigLaTeX(backPfromA)} \\text{ and } ${fmt3FigLaTeX(bCross.deg3Fig)} = \\mathbf{${fmt(angA, decimals: 1)}^\\circ}',
        '\\hat{B} = 180^\\circ - (${fmt(angP, decimals: 1)}^\\circ + ${fmt(angA, decimals: 1)}^\\circ) = 180^\\circ - ${fmt(angP + angA, decimals: 1)}^\\circ = \\mathbf{${fmt(angB, decimals: 1)}^\\circ}',
      ];
    } else {
      angB = angleBetweenBearings(backPfromB, bCross.deg3Fig);
      if (angP + angB >= 180.0 - _eps) {
        throw FormatException(
          'Impossible bearings! A^PB (${fmt(angP)}°) + P^BA (${fmt(angB)}°) = ${fmt(angP + angB)}° ≥ 180°.',
        );
      }
      angA = 180.0 - (angP + angB);
      crossStepTitle =
      'Step 2: Use Parallel North Lines at **B** → **\$P\\hat{B}A = ${fmt(angB, decimals: 1)}^\\circ\$** and **\$P\\hat{A}B = ${fmt(angA, decimals: 1)}^\\circ\$**!';
      crossLines = [
        '\\text{Back-bearing of } P \\text{ from } B = ${fmt3FigLaTeX(bPB.deg3Fig)} ${bPB.deg3Fig < 180 ? "+" : "-"} 180^\\circ = \\mathbf{${fmt3FigLaTeX(backPfromB)}}',
        'P\\hat{B}A = \\text{angle between } ${fmt3FigLaTeX(backPfromB)} \\text{ and } ${fmt3FigLaTeX(bCross.deg3Fig)} = \\mathbf{${fmt(angB, decimals: 1)}^\\circ}',
        'P\\hat{A}B = 180^\\circ - (${fmt(angP, decimals: 1)}^\\circ + ${fmt(angB, decimals: 1)}^\\circ) = 180^\\circ - ${fmt(angP + angB, decimals: 1)}^\\circ = \\mathbf{${fmt(angA, decimals: 1)}^\\circ}',
      ];
    }

    // Solve all 3 side lengths via the Sine Rule
    double distPA, distPB, distAB;
    List<String> sineLines;
    String targetName, targetVal3Sf;

    if (!knownDistanceBetweenShips) {
      distPA = givenDist;
      distPB = distPA * math.sin(angA * _degToRad) / math.sin(angB * _degToRad);
      distAB = distPA * math.sin(angP * _degToRad) / math.sin(angB * _degToRad);
      targetName = '|PB|';
      targetVal3Sf = fmt3Sf(distPB);
      sineLines = [
        '\\frac{|PB|}{\\sin P\\hat{A}B} = \\frac{|PA|}{\\sin \\hat{B}} \\implies \\frac{|PB|}{\\sin ${fmt(angA, decimals: 1)}^\\circ} = \\frac{${fmt(distPA)}}{\\sin ${fmt(angB, decimals: 1)}^\\circ}',
        '|PB| = \\frac{${fmt(distPA)} \\times \\sin ${fmt(angA, decimals: 1)}^\\circ}{\\sin ${fmt(angB, decimals: 1)}^\\circ} = \\frac{${fmt(distPA)} \\times ${fmtSin4(angA)}}{${fmtSin4(angB)}} = ${fmt(distPB, decimals: 2)}\\text{ $unit} \\approx \\mathbf{$targetVal3Sf\\text{ $unit}} \\; (\\text{to 3 s.f.})',
        '|AB| = \\frac{${fmt(distPA)} \\times \\sin ${fmt(angP, decimals: 1)}^\\circ}{\\sin ${fmt(angB, decimals: 1)}^\\circ} = ${fmt(distAB, decimals: 2)}\\text{ $unit} \\approx \\mathbf{${fmt3Sf(distAB)}\\text{ $unit}}',
      ];
    } else {
      distAB = givenDist;
      distPA = distAB * math.sin(angB * _degToRad) / math.sin(angP * _degToRad);
      distPB = distAB * math.sin(angA * _degToRad) / math.sin(angP * _degToRad);
      targetName = '|PA|';
      targetVal3Sf = fmt3Sf(distPA);
      sineLines = [
        '\\frac{|PA|}{\\sin P\\hat{B}A} = \\frac{|AB|}{\\sin A\\hat{P}B} \\implies \\frac{|PA|}{\\sin ${fmt(angB, decimals: 1)}^\\circ} = \\frac{${fmt(distAB)}}{\\sin ${fmt(angP, decimals: 1)}^\\circ}',
        _sinEvalNote(angP),
        '|PA| = \\frac{${fmt(distAB)} \\times \\sin ${fmt(angB, decimals: 1)}^\\circ}{\\sin ${fmt(angP, decimals: 1)}^\\circ} = \\frac{${fmt(distAB)} \\times ${fmtSin4(angB)}}{${fmtSin4(angP)}} = ${fmt(distPA, decimals: 2)}\\text{ $unit} \\approx \\mathbf{$targetVal3Sf\\text{ $unit}} \\; (\\text{to 3 s.f.})',
        '|PB| = \\frac{${fmt(distAB)} \\times \\sin ${fmt(angA, decimals: 1)}^\\circ}{\\sin ${fmt(angP, decimals: 1)}^\\circ} = ${fmt(distPB, decimals: 2)}\\text{ $unit} \\approx \\mathbf{${fmt3Sf(distPB)}\\text{ $unit}}',
      ];
    }

    // True map coordinates with Port P at origin
    final Offset ptP = Offset.zero;
    final Offset ptA = _bearingUnitVec(bPA.deg3Fig) * distPA;
    final Offset ptB = _bearingUnitVec(bPB.deg3Fig) * distPB;

    final List<String> given = [
      'Port P: Ship A is on bearing ${fmt3FigPlain(bPA.deg3Fig)}; Ship B is on bearing ${fmt3FigPlain(bPB.deg3Fig)}',
      if (!knownDistanceBetweenShips)
        '|PA| = ${fmt(distPA)} $unit and bearing of B from A = ${fmt3FigPlain(bCross.deg3Fig)}'
      else
        '|AB| = ${fmt(distAB)} $unit and bearing of A from B = ${fmt3FigPlain(bCross.deg3Fig)}',
    ];

    final List<BearingsDistancesStep> steps = [
      BearingsDistancesStep(
        stepNumber: 1,
        ruleUsed: 'Angle Between Two Bearings From the Same Port P',
        title: 'Step 1: Find Angle at Port **P** → **\$B\\hat{P}A = ${fmt(angP, decimals: 1)}^\\circ\$**!',
        description:
        '• Subtract the two 3-figure bearings measured from North at Port **P** (taking the smaller angle < 180°):',
        mathLinesLaTeX: [
          'B\\hat{P}A = |${fmt3FigLaTeX(bPB.deg3Fig)} - ${fmt3FigLaTeX(bPA.deg3Fig)}| = \\mathbf{${fmt(angP, decimals: 1)}^\\circ}',
        ],
        isRuleRecall: true,
      ),
      BearingsDistancesStep(
        stepNumber: 2,
        ruleUsed: 'Parallel North Lines (Back-Bearing / Co-Interior Angles) & 180° Sum',
        title: crossStepTitle,
        description:
        '• Draw a vertical **North arrow** at **${knownDistanceBetweenShips ? "B" : "A"}** parallel to the North line at **P**.\n'
            '• Find the back-bearing of **P** (add or subtract **180°**), compute the interior angle between **P** and the other ship, and subtract from **180°** for the 3rd angle:',
        mathLinesLaTeX: crossLines,
      ),
      BearingsDistancesStep(
        stepNumber: 3,
        ruleUsed: 'Apply the Sine Rule in △PAB',
        title: 'Step 3: Solve Distance **$targetName = $targetVal3Sf $unit** (to 3 s.f.) ✓!',
        description:
        '• Apply the Sine Rule with the unknown side in the top-left numerator:',
        mathLinesLaTeX: sineLines,
      ),
    ];

    final String hTex =
        '\\textbf{Two Ships from Port P: } |PA| = ${fmt3Sf(distPA)}\\text{ $unit}, \\; |PB| = ${fmt3Sf(distPB)}\\text{ $unit}, \\; |AB| = ${fmt3Sf(distAB)}\\text{ $unit}';

    return BearingsDistancesResult(
      toolMode: 2,
      ruleRecallTitle: 'Worked Example 7 Rule: Parallel North Lines Unlock Every Interior Bearing Angle!',
      ruleRecallBody:
      'At the turning point (**A** or **B**), the back-bearing back to Port **P** is ALWAYS **\$\\text{bearing} \\pm 180^\\circ\$** — comparing it with the cross-bearing immediately gives the interior triangle angle!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Angles (P, A, B)': '${fmt(angP, decimals: 1)}^\\circ, \\; ${fmt(angA, decimals: 1)}^\\circ, \\; ${fmt(angB, decimals: 1)}^\\circ',
        'Distance |PA|': '\\mathbf{${fmt3Sf(distPA)}\\text{ $unit}}',
        'Distance |PB|': '\\mathbf{${fmt3Sf(distPB)}\\text{ $unit}}',
        'Distance |AB|': '\\mathbf{${fmt3Sf(distAB)}\\text{ $unit}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\therefore \\; $targetName = \\mathbf{$targetVal3Sf\\text{ $unit}} \\quad (\\text{to 3 s.f.})',
      ]),
      steps: steps,
      canvasData: BearingsCanvasData(
        totalSteps: steps.length,
        visualKind: BearingsVisualKind.navigationTriangleBoard,
        pt1: ptP,
        pt2: ptA,
        pt3: ptB,
        v1Label: 'P',
        v2Label: 'A',
        v3Label: 'B',
        showNorthAtV1: true,
        showNorthAtV2: !knownDistanceBetweenShips,
        showNorthAtV3: knownDistanceBetweenShips,
        side12Label: '|PA| = ${fmt3Sf(distPA)} $unit',
        side13Label: '|PB| = ${fmt3Sf(distPB)} $unit',
        side23Label: '|AB| = ${fmt3Sf(distAB)} $unit',
        angle1Label: '${fmt(angP, decimals: 1)}°',
        angle2Label: '${fmt(angA, decimals: 1)}°',
        angle3Label: '${fmt(angB, decimals: 1)}°',
        mapSubtitle: 'True-to-Scale Navigation Map (Fig. 5.15 Style — Port P, Ships A & B)',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\hat{P} = ${fmt(angP, decimals: 1)}^\\circ, \\; \\hat{A} = ${fmt(angA, decimals: 1)}^\\circ, \\; \\hat{B} = ${fmt(angB, decimals: 1)}^\\circ \\implies $targetName = \\mathbf{$targetVal3Sf\\text{ $unit}}',
        card1Title: 'Angle at P',
        card1LaTeX: '${fmt(angP, decimals: 1)}^\\circ',
        card2Title: 'Target $targetName',
        card2LaTeX: '\\mathbf{$targetVal3Sf\\text{ $unit}}',
        card3Title: 'Other Side',
        card3LaTeX: '${knownDistanceBetweenShips ? fmt3Sf(distPB) : fmt3Sf(distAB)}\\text{ $unit}',
        bottomSummaryLaTeX:
        '\\therefore \\; $targetName = \\mathbf{$targetVal3Sf\\text{ $unit}} \\quad (\\text{to 3 s.f.})',
      ),
    );
  }

  // ===========================================================================
  // MODE 3: TWO-LEG JOURNEY / FLIGHT PATH (EX. 5c Q2, Q3 & Q6 WAEC)
  // ===========================================================================

  static BearingsDistancesResult _solveTwoLegJourney({
    required bool givenFinalDistance, // false = Q2 & Q6 WAEC (given final bearing from start), true = Q3 (given final distance |AC|)
    required String leg1BearRaw,
    required String leg1DistRaw,
    required String leg2BearRaw,
    required String finalParamRaw,
    required String unit,
  }) {
    final b1 = _parseBearing(leg1BearRaw, 'Leg 1 Bearing (Start → Turn Point)');
    final double d1 = _parsePositive(leg1DistRaw, 'Leg 1 Distance');
    final b2 = _parseBearing(leg2BearRaw, 'Leg 2 Bearing (Turn Point → End)');

    final double backFromTurn = backBearingOf(b1.deg3Fig);
    final double angTurn = angleBetweenBearings(backFromTurn, b2.deg3Fig);
    if (angTurn <= _eps || angTurn >= 180.0 - _eps) {
      throw const FormatException(
        'Leg 1 and Leg 2 lie on a straight line (turn angle 0° or 180°) and do not form a triangle.',
      );
    }

    final Offset ptStart = Offset.zero;
    final Offset ptTurn = _bearingUnitVec(b1.deg3Fig) * d1;

    if (!givenFinalDistance) {
      // SubOption 0 (Ex. 5c Q2 & Q6 WAEC): Given final bearing of End Z from Start X!
      final bEnd = _parseBearing(finalParamRaw, 'Bearing of Final Point Z from Start X');
      final Offset dirLeg2 = _bearingUnitVec(b2.deg3Fig);
      final Offset dirEnd = _bearingUnitVec(bEnd.deg3Fig);

      // Solve ptTurn + t2 * dirLeg2 = tEnd * dirEnd
      final double det = dirLeg2.dx * (-dirEnd.dy) - dirLeg2.dy * (-dirEnd.dx);
      if (det.abs() < 1e-6) {
        throw const FormatException(
          'Leg 2 never reaches the required final bearing line from the starting point.',
        );
      }
      final double d2 = ((-ptTurn.dx) * (-dirEnd.dy) - (-ptTurn.dy) * (-dirEnd.dx)) / det;
      final double dEnd = (dirLeg2.dx * (-ptTurn.dy) - dirLeg2.dy * (-ptTurn.dx)) / det;

      if (d2 <= _eps || dEnd <= _eps) {
        throw const FormatException(
          'Leg 2 heads away from the final bearing ray from the start! Check the bearings.',
        );
      }

      final Offset ptEnd = dirEnd * dEnd;
      final double angStart = angleBetweenBearings(b1.deg3Fig, bEnd.deg3Fig);
      final double angEnd = 180.0 - (angStart + angTurn);

      // WAEC Q6(b): Perpendicular distance from Turn Point Y to straight line XZ!
      final double perpDist = d1 * math.sin(angStart * _degToRad);
      final double projAlongEnd = d1 * math.cos(angStart * _degToRad);
      final Offset perpFoot = dirEnd * projAlongEnd;

      final List<String> given = [
        'Leg 1: Start X → Turn Y on bearing ${b1.origText} (${fmt3FigPlain(b1.deg3Fig)}) for ${fmt(d1)} $unit',
        'Leg 2: Turn Y → End Z on bearing ${b2.origText} (${fmt3FigPlain(b2.deg3Fig)})',
        'End point Z lies on bearing ${bEnd.origText} (${fmt3FigPlain(bEnd.deg3Fig)}) from Start X',
      ];

      final List<BearingsDistancesStep> steps = [
        BearingsDistancesStep(
          stepNumber: 1,
          ruleUsed: 'Parallel North Lines at X and Y → Interior Angles of △XYZ',
          title: 'Step 1: Deduce Angles **\$\\hat{X} = ${fmt(angStart, decimals: 1)}^\\circ\$**, **\$\\hat{Y} = ${fmt(angTurn, decimals: 1)}^\\circ\$**, and **\$\\hat{Z} = ${fmt(angEnd, decimals: 1)}^\\circ\$**!',
          description:
          '• At **X**: angle between **XY** (**${fmt3FigPlain(b1.deg3Fig)}**) and **XZ** (**${fmt3FigPlain(bEnd.deg3Fig)}**) is **\$\\hat{X} = ${fmt(angStart, decimals: 1)}^\\circ\$**.\n'
              '• At **Y**: back-bearing of **X** from **Y** is **${fmt3FigPlain(backFromTurn)}**; angle between **${fmt3FigPlain(backFromTurn)}** and Leg 2 (**${fmt3FigPlain(b2.deg3Fig)}**) is **\$\\hat{Y} = ${fmt(angTurn, decimals: 1)}^\\circ\$**.\n'
              '• Triangle angle sum gives **\$\\hat{Z} = 180^\\circ - (${fmt(angStart, decimals: 1)}^\\circ + ${fmt(angTurn, decimals: 1)}^\\circ) = ${fmt(angEnd, decimals: 1)}^\\circ\$**.',
          mathLinesLaTeX: [
            if (b1.conversionLaTeX != null) b1.conversionLaTeX!,
            if (b2.conversionLaTeX != null) b2.conversionLaTeX!,
            '\\hat{X} = \\mathbf{${fmt(angStart, decimals: 1)}^\\circ}, \\quad \\text{Back-bearing } Y\\to X = ${fmt3FigLaTeX(backFromTurn)} \\implies \\hat{Y} = \\mathbf{${fmt(angTurn, decimals: 1)}^\\circ}',
            '\\hat{Z} = 180^\\circ - (${fmt(angStart, decimals: 1)}^\\circ + ${fmt(angTurn, decimals: 1)}^\\circ) = \\mathbf{${fmt(angEnd, decimals: 1)}^\\circ}',
          ],
          isRuleRecall: true,
        ),
        BearingsDistancesStep(
          stepNumber: 2,
          ruleUsed: 'Part (a): The Sine Rule in △XYZ for Distance |XZ| (and Leg 2 |YZ|)',
          title: 'Step 2 (Part a): Distance from Start to End **|XZ| = ${fmt3Sf(dEnd)} $unit** (to 3 s.f.)!',
          description:
          '• Apply the Sine Rule with **|XZ|** (opposite **\$\\hat{Y}\$**) and known Leg 1 **|XY| = ${fmt(d1)} $unit** (opposite **\$\\hat{Z}\$**):',
          mathLinesLaTeX: [
            '\\frac{|XZ|}{\\sin \\hat{Y}} = \\frac{|XY|}{\\sin \\hat{Z}} \\implies |XZ| = \\frac{${fmt(d1)} \\times \\sin ${fmt(angTurn, decimals: 1)}^\\circ}{\\sin ${fmt(angEnd, decimals: 1)}^\\circ}',
            _sinEvalNote(angTurn),
            '|XZ| = \\frac{${fmt(d1)} \\times ${fmtSin4(angTurn)}}{${fmtSin4(angEnd)}} = ${fmt(dEnd, decimals: 2)}\\text{ $unit} \\approx \\mathbf{${fmt3Sf(dEnd)}\\text{ $unit}} \\; (\\text{to 3 s.f.})',
            '|YZ| = \\frac{${fmt(d1)} \\times \\sin ${fmt(angStart, decimals: 1)}^\\circ}{\\sin ${fmt(angEnd, decimals: 1)}^\\circ} = ${fmt(d2, decimals: 2)}\\text{ $unit} \\approx \\mathbf{${fmt3Sf(d2)}\\text{ $unit}}',
          ],
        ),
        BearingsDistancesStep(
          stepNumber: 3,
          ruleUsed: 'Part (b) (WAEC Q6b): Shortest / Perpendicular Distance from Y to Line XZ',
          title: 'Step 3 (Part b): Perpendicular Distance from **Y** to **XZ** = **${fmt3Sf(perpDist)} $unit** ✓!',
          description:
          '• Dropping a perpendicular **YN ⊥ XZ** forms a right-angled triangle **\$\\triangle XNY\$** with hypotenuse **|XY| = ${fmt(d1)} $unit** and acute angle **\$\\hat{X} = ${fmt(angStart, decimals: 1)}^\\circ\$**:',
          mathLinesLaTeX: [
            '\\sin \\hat{X} = \\frac{|YN|}{|XY|} \\implies |YN| = ${fmt(d1)} \\times \\sin ${fmt(angStart, decimals: 1)}^\\circ',
            '|YN| = ${fmt(d1)} \\times ${fmtSin4(angStart)} = ${fmt(perpDist, decimals: 2)}\\text{ $unit} \\approx \\mathbf{${fmt3Sf(perpDist)}\\text{ $unit}} \\; (\\text{to 3 s.f.})',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Two-Leg Flight / Walk: } |XZ| = \\mathbf{${fmt3Sf(dEnd)}\\text{ $unit}}, \\; \\text{Perp. Dist.} = \\mathbf{${fmt3Sf(perpDist)}\\text{ $unit}}';

      return BearingsDistancesResult(
        toolMode: 3,
        ruleRecallTitle: 'WAEC Two-Leg Journey Pattern: Back-Bearing Gives the Turn Angle, Sine Rule Gives |XZ|!',
        ruleRecallBody:
        'Remember Part (b) of WAEC Q6: the **distance from point Y to line XZ** ALWAYS means the **shortest perpendicular distance** (**\$|XY|\\sin\\hat{X}\$**)!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          '(a) Distance |XZ| (3 s.f.)': '\\mathbf{${fmt3Sf(dEnd)}\\text{ $unit}}',
          '(b) Distance Y to XZ': '\\mathbf{${fmt3Sf(perpDist)}\\text{ $unit}}',
          'Leg 2 Distance |YZ|': '${fmt3Sf(d2)}\\text{ $unit}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\text{(a) } |XZ| = \\mathbf{${fmt3Sf(dEnd)}\\text{ $unit}}, \\qquad \\text{(b) Perp. distance } Y \\text{ to } XZ = \\mathbf{${fmt3Sf(perpDist)}\\text{ $unit}}',
        ]),
        steps: steps,
        canvasData: BearingsCanvasData(
          totalSteps: steps.length,
          visualKind: BearingsVisualKind.navigationTriangleBoard,
          pt1: ptStart,
          pt2: ptTurn,
          pt3: ptEnd,
          v1Label: 'X',
          v2Label: 'Y',
          v3Label: 'Z',
          showNorthAtV1: true,
          showNorthAtV2: true,
          showNorthAtV3: false,
          side12Label: '${fmt(d1)} $unit',
          side23Label: '${fmt3Sf(d2)} $unit',
          side13Label: '|XZ| = ${fmt3Sf(dEnd)} $unit',
          angle1Label: '${fmt(angStart, decimals: 1)}°',
          angle2Label: '${fmt(angTurn, decimals: 1)}°',
          angle3Label: '${fmt(angEnd, decimals: 1)}°',
          showPerpendicularFoot: true,
          perpFootPt: perpFoot,
          perpLabel: 'Perp = ${fmt3Sf(perpDist)} $unit',
          mapSubtitle: 'Two-Leg Path △XYZ with Perpendicular Altitude from Y to XZ',
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [3],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          '\\text{(a) } |XZ| = \\mathbf{${fmt3Sf(dEnd)}\\text{ $unit}} \\quad | \\quad \\text{(b) } Y\\text{ to } XZ = \\mathbf{${fmt3Sf(perpDist)}\\text{ $unit}}',
          card1Title: 'Angles (X, Y, Z)',
          card1LaTeX: '${fmt(angStart, decimals: 0)}^\\circ, ${fmt(angTurn, decimals: 0)}^\\circ, ${fmt(angEnd, decimals: 0)}^\\circ',
          card2Title: '(a) |XZ|',
          card2LaTeX: '\\mathbf{${fmt3Sf(dEnd)}\\text{ $unit}}',
          card3Title: '(b) Y to XZ',
          card3LaTeX: '\\mathbf{${fmt3Sf(perpDist)}\\text{ $unit}}',
          bottomSummaryLaTeX:
          '\\text{(a) } |XZ| = \\mathbf{${fmt3Sf(dEnd)}\\text{ $unit}} \\quad | \\quad \\text{(b) Perp.} = \\mathbf{${fmt3Sf(perpDist)}\\text{ $unit}}',
        ),
      );
    }

    // SubOption 1 (Ex. 5c Q3): Given final distance |AC| from Start A! (SSA Triangle!)
    final double dEnd = _parsePositive(finalParamRaw, 'Final Distance |AC| from Start A');
    final double sinEnd = (d1 * math.sin(angTurn * _degToRad)) / dEnd;
    if (sinEnd > 1.0 + 1e-6) {
      throw FormatException(
        'No triangle can be formed! Final distance |AC| (${fmt(dEnd)} $unit) is too short to reach Leg 2.',
      );
    }

    final double angEnd = math.asin(sinEnd.clamp(0.0, 1.0)) * _radToDeg;
    if (angTurn + angEnd >= 180.0 - _eps) {
      throw const FormatException('Impossible triangle: B + C ≥ 180°.');
    }
    final double angStart = 180.0 - (angTurn + angEnd);
    final double d2 = dEnd * math.sin(angStart * _degToRad) / math.sin(angTurn * _degToRad);

    final Offset ptEnd = ptTurn + _bearingUnitVec(b2.deg3Fig) * d2;
    // Exact bearing of Start A from End C: vector from ptEnd to ptStart = -ptEnd
    final double bearAfromC =
        (math.atan2(-ptEnd.dx, -ptEnd.dy) * _radToDeg + 360.0) % 360.0;

    final List<String> given = [
      'Leg 1: Start A → B on bearing ${fmt3FigPlain(b1.deg3Fig)} for ${fmt(d1)} $unit',
      'Leg 2: Turn at B onto bearing ${fmt3FigPlain(b2.deg3Fig)} to C where |AC| = ${fmt(dEnd)} $unit',
    ];

    final List<BearingsDistancesStep> steps = [
      BearingsDistancesStep(
        stepNumber: 1,
        ruleUsed: 'Parallel North Line at B → Interior Angle A^BC',
        title: 'Step 1: Find Turn Angle **\$A\\hat{B}C = ${fmt(angTurn, decimals: 1)}^\\circ\$**!',
        description:
        '• Back-bearing of **A** from **B** is **${fmt3FigPlain(backFromTurn)}**. The angle between **${fmt3FigPlain(backFromTurn)}** and Leg 2 (**${fmt3FigPlain(b2.deg3Fig)}**) gives **\$A\\hat{B}C = ${fmt(angTurn, decimals: 1)}^\\circ\$**:',
        mathLinesLaTeX: [
          '\\text{Back-bearing } B\\to A = ${fmt3FigLaTeX(backFromTurn)}',
          'A\\hat{B}C = |${fmt3FigLaTeX(backFromTurn)} - ${fmt3FigLaTeX(b2.deg3Fig)}| = \\mathbf{${fmt(angTurn, decimals: 1)}^\\circ}',
        ],
        isRuleRecall: true,
      ),
      BearingsDistancesStep(
        stepNumber: 2,
        ruleUsed: 'The Sine Rule (SSA) for Angle C & Angle A',
        title: 'Step 2: Solve **\$\\hat{C} = ${fmt(angEnd, decimals: 1)}^\\circ\$** and **\$\\hat{A} = ${fmt(angStart, decimals: 1)}^\\circ\$**!',
        description:
        '• Apply **\$\\frac{\\sin C}{|AB|} = \\frac{\\sin B}{|AC|}\$** to find **\$\\hat{C}\$**, then subtract from **180°** to find **\$\\hat{A}\$**:',
        mathLinesLaTeX: [
          '\\sin C = \\frac{${fmt(d1)} \\times \\sin ${fmt(angTurn, decimals: 1)}^\\circ}{${fmt(dEnd)}} = \\frac{${fmt(d1)} \\times ${fmtSin4(angTurn)}}{${fmt(dEnd)}} = ${sinEnd.toStringAsFixed(4)}',
          '\\hat{C} = \\sin^{-1}(${sinEnd.toStringAsFixed(4)}) = \\mathbf{${fmt(angEnd, decimals: 1)}^\\circ}',
          '\\hat{A} = 180^\\circ - (${fmt(angTurn, decimals: 1)}^\\circ + ${fmt(angEnd, decimals: 1)}^\\circ) = \\mathbf{${fmt(angStart, decimals: 1)}^\\circ}',
        ],
      ),
      BearingsDistancesStep(
        stepNumber: 3,
        ruleUsed: 'Find Bearing of A from C & Leg 2 Distance |BC|',
        title: 'Step 3: Bearing of **A from C** = **${fmt3FigPlain(bearAfromC)}**, **|BC| = ${fmt3Sf(d2)} $unit** ✓!',
        description:
        '• Using the North line at **C** (back-bearing of **B** from **C** is **${fmt3FigPlain(backBearingOf(b2.deg3Fig))}**) and interior angle **\$\\hat{C} = ${fmt(angEnd, decimals: 1)}^\\circ\$** gives the bearing of **A from C** = **${fmt3FigPlain(bearAfromC)}** (≈ **${bearAfromC.round().toString().padLeft(3, '0')}°**).\n'
            '• Apply the Sine Rule one last time for **|BC|**:',
        mathLinesLaTeX: [
          '\\text{Bearing of } A \\text{ from } C = \\mathbf{${fmt3FigLaTeX(bearAfromC)}} \\quad (\\text{Compass: } \\text{${_escTexText(toCompassPlain(bearAfromC))}})',
          '|BC| = \\frac{${fmt(dEnd)} \\times \\sin ${fmt(angStart, decimals: 1)}^\\circ}{\\sin ${fmt(angTurn, decimals: 1)}^\\circ} = \\frac{${fmt(dEnd)} \\times ${fmtSin4(angStart)}}{${fmtSin4(angTurn)}} = ${fmt(d2, decimals: 2)}\\text{ $unit} \\approx \\mathbf{${fmt3Sf(d2)}\\text{ $unit}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Two-Leg Walk (SSA): } \\text{Bearing } C\\to A = \\mathbf{${fmt3FigLaTeX(bearAfromC)}}, \\; |BC| = \\mathbf{${fmt3Sf(d2)}\\text{ $unit}}';

    return BearingsDistancesResult(
      toolMode: 3,
      ruleRecallTitle: 'Exercise 5c Q3 Strategy: Solve SSA with Sine Rule, Then Measure Clockwise from North at C!',
      ruleRecallBody:
      'When walking due South (**180°**) from **B** to **C**, the North line at **C** points straight back along **CB** (**000°**), so the bearing of **A from C** is **\$360^\\circ - \\hat{C}\$**!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Bearing of A from C': '\\mathbf{${fmt3FigLaTeX(bearAfromC)}} \\; (\\text{${_escTexText(toCompassPlain(bearAfromC))}})',
        'Distance |BC| (3 s.f.)': '\\mathbf{${fmt3Sf(d2)}\\text{ $unit}}',
        'Interior Angles (A, B, C)': '${fmt(angStart, decimals: 1)}^\\circ, \\; ${fmt(angTurn, decimals: 1)}^\\circ, \\; ${fmt(angEnd, decimals: 1)}^\\circ',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\text{Bearing of } A \\text{ from } C = \\mathbf{${fmt3FigLaTeX(bearAfromC)}}, \\qquad |BC| = \\mathbf{${fmt3Sf(d2)}\\text{ $unit}}',
      ]),
      steps: steps,
      canvasData: BearingsCanvasData(
        totalSteps: steps.length,
        visualKind: BearingsVisualKind.navigationTriangleBoard,
        pt1: ptStart,
        pt2: ptTurn,
        pt3: ptEnd,
        v1Label: 'A',
        v2Label: 'B',
        v3Label: 'C',
        showNorthAtV1: true,
        showNorthAtV2: true,
        showNorthAtV3: true,
        side12Label: '${fmt(d1)} $unit',
        side23Label: '|BC| = ${fmt3Sf(d2)} $unit',
        side13Label: '${fmt(dEnd)} $unit',
        angle1Label: '${fmt(angStart, decimals: 1)}°',
        angle2Label: '${fmt(angTurn, decimals: 1)}°',
        angle3Label: '${fmt(angEnd, decimals: 1)}°',
        mapSubtitle: 'Two-Leg Walk △ABC (North Arrows at A, B & C)',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [3],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Bearing of } A \\text{ from } C = \\mathbf{${fmt3FigLaTeX(bearAfromC)}} \\quad | \\quad |BC| = \\mathbf{${fmt3Sf(d2)}\\text{ $unit}}',
        card1Title: 'Angle C',
        card1LaTeX: '${fmt(angEnd, decimals: 1)}^\\circ',
        card2Title: 'Bearing C→A',
        card2LaTeX: '\\mathbf{${fmt3FigLaTeX(bearAfromC)}}',
        card3Title: 'Distance |BC|',
        card3LaTeX: '\\mathbf{${fmt3Sf(d2)}\\text{ $unit}}',
        bottomSummaryLaTeX:
        '\\text{Bearing } C\\to A = \\mathbf{${fmt3FigLaTeX(bearAfromC)}} \\quad | \\quad |BC| = \\mathbf{${fmt3Sf(d2)}\\text{ $unit}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 4: REAL-LIFE APPLICATIONS — WIRES, HANGING STRINGS, DETOURS & ELEVATION
  //         (EXERCISE 5c Q7 Fig. 5.16, Q8, Q9 Fig. 5.17, Q10)
  // ===========================================================================

  static BearingsDistancesResult _solveRealLifeApplications({
    required int subOption, // 0 = Stay Wires / Included Base (Q9), 1 = Hanging Strings / Detour (Q7, Q8), 2 = Elevation Same Side (Q10)
    required String p1Raw,
    required String p2Raw,
    required String p3Raw,
    required String unit,
  }) {
    if (subOption == 2) {
      // Exercise 5c Q10: Two angles of elevation α (farther A) and β (closer B) on SAME side of building, |AB| = d
      final double alpha = _parseAcuteAngle(p1Raw, 'Farther Angle of Elevation (α at A)');
      final double beta = _parseAcuteAngle(p2Raw, 'Closer Angle of Elevation (β at B)');
      final double d = _parsePositive(p3Raw, 'Distance Between Points |AB|');

      if (beta <= alpha + _eps || beta >= 90.0 - _eps) {
        throw const FormatException(
          'The closer angle of elevation β must be strictly larger than the farther angle α (and both < 90°, e.g. 25° and 37°).',
        );
      }

      final double obtuseB = 180.0 - beta;
      final double topT = beta - alpha; // Exterior angle of △ABT!
      final double distBT = d * math.sin(alpha * _degToRad) / math.sin(topT * _degToRad);
      final double distAT = d * math.sin(obtuseB * _degToRad) / math.sin(topT * _degToRad);
      final double height = distBT * math.sin(beta * _degToRad);

      final List<String> given = [
        'Points A and B lie on level ground on the SAME side of a building, |AB| = ${fmt(d)} $unit',
        'Angle of elevation of top T from A: α = ${fmt(alpha)}°; from closer point B: β = ${fmt(beta)}°',
      ];

      final List<BearingsDistancesStep> steps = [
        BearingsDistancesStep(
          stepNumber: 1,
          ruleUsed: 'Straight Line Angles (180°) & Exterior Angle of a Triangle',
          title: 'Step 1: Find **\$A\\hat{B}T = ${fmt(obtuseB)}^\\circ\$** and Top Angle **\$A\\hat{T}B = ${fmt(beta)}^\\circ - ${fmt(alpha)}^\\circ = ${fmt(topT)}^\\circ\$**!',
          description:
          '• Along level ground **AB**, the obtuse interior angle is **\$A\\hat{B}T = 180^\\circ - ${fmt(beta)}^\\circ = ${fmt(obtuseB)}^\\circ\$**.\n'
              '• By the exterior-angle theorem (or 180° triangle sum), **\$A\\hat{T}B = ${fmt(beta)}^\\circ - ${fmt(alpha)}^\\circ = ${fmt(topT)}^\\circ\$**:',
          mathLinesLaTeX: [
            'A\\hat{B}T = 180^\\circ - ${fmt(beta)}^\\circ = \\mathbf{${fmt(obtuseB)}^\\circ} \\quad (\\text{angles on a straight line})',
            'A\\hat{T}B = ${fmt(beta)}^\\circ - ${fmt(alpha)}^\\circ = \\mathbf{${fmt(topT)}^\\circ} \\quad (\\text{ext. angle of } \\triangle ABT)',
          ],
          isRuleRecall: true,
        ),
        BearingsDistancesStep(
          stepNumber: 2,
          ruleUsed: 'The Sine Rule in △ABT for Distances |AT| and |BT|',
          title: 'Step 2: Distance **|BT| = ${distBT.round()} $unit** and **|AT| = ${distAT.round()} $unit** (Nearest Whole) ✓!',
          description:
          '• Apply the Sine Rule with known base **|AB| = ${fmt(d)} $unit** opposite **\$A\\hat{T}B = ${fmt(topT)}^\\circ\$** (remember **\$\\sin ${fmt(obtuseB)}^\\circ = \\sin ${fmt(beta)}^\\circ\$**!):',
          mathLinesLaTeX: [
            '|BT| = \\frac{${fmt(d)} \\times \\sin ${fmt(alpha)}^\\circ}{\\sin ${fmt(topT)}^\\circ} = \\frac{${fmt(d)} \\times ${fmtSin4(alpha)}}{${fmtSin4(topT)}} = ${fmt(distBT, decimals: 2)}\\text{ $unit} \\approx \\mathbf{${distBT.round()}\\text{ $unit}}',
            '|AT| = \\frac{${fmt(d)} \\times \\sin ${fmt(obtuseB)}^\\circ}{\\sin ${fmt(topT)}^\\circ} = \\frac{${fmt(d)} \\times ${fmtSin4(obtuseB)}}{${fmtSin4(topT)}} = ${fmt(distAT, decimals: 2)}\\text{ $unit} \\approx \\mathbf{${distAT.round()}\\text{ $unit}}',
            '\\text{Bonus — Building Height } h = |BT|\\sin ${fmt(beta)}^\\circ = ${fmt(height, decimals: 2)}\\text{ $unit} \\approx \\mathbf{${height.round()}\\text{ $unit}}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Angles of Elevation: } |AT| \\approx \\mathbf{${distAT.round()}\\text{ $unit}}, \\; |BT| \\approx \\mathbf{${distBT.round()}\\text{ $unit}}';

      return BearingsDistancesResult(
        toolMode: 4,
        ruleRecallTitle: 'Exercise 5c Q10: Top Angle A^TB Simply Equals β − α (Exterior Angle of △ABT)!',
        ruleRecallBody:
        'Because **\$A\\hat{B}T = 180^\\circ - \\beta\$**, the Sine Rule instantly gives both slant distances **|AT|** and **|BT|** (and **\$h = |BT|\\sin\\beta\$** gives the exact building height)!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Distance from A (|AT|)': '\\mathbf{${distAT.round()}\\text{ $unit}} \\; (${fmt3Sf(distAT)})',
          'Distance from B (|BT|)': '\\mathbf{${distBT.round()}\\text{ $unit}} \\; (${fmt3Sf(distBT)})',
          'Building Height (h)': '${height.round()}\\text{ $unit} \\; (${fmt3Sf(height)})',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; |AT| \\approx \\mathbf{${distAT.round()}\\text{ $unit}}, \\qquad |BT| \\approx \\mathbf{${distBT.round()}\\text{ $unit}}',
        ]),
        steps: steps,
        canvasData: BearingsCanvasData(
          totalSteps: steps.length,
          visualKind: BearingsVisualKind.elevationAndWiresBoard,
          appSubKind: 'elevationSameSide',
          appAngle1Deg: alpha,
          appAngle2Deg: beta,
          appBaseLabel: '|AB| = ${fmt(d)} $unit',
          appLeg1Label: '|AT| = ${distAT.round()} $unit',
          appLeg2Label: '|BT| = ${distBT.round()} $unit',
          appHeightLabel: 'h ≈ ${height.round()} $unit',
          appTopAngleLabel: '${fmt(topT)}°',
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'A\\hat{T}B = ${fmt(topT)}^\\circ \\implies |BT| \\approx ${distBT.round()}\\text{ $unit}, \\; |AT| \\approx ${distAT.round()}\\text{ $unit}',
          card1Title: 'Top Angle A^TB',
          card1LaTeX: '${fmt(topT)}^\\circ',
          card2Title: 'Distance |AT|',
          card2LaTeX: '\\mathbf{${distAT.round()}\\text{ $unit}}',
          card3Title: 'Distance |BT|',
          card3LaTeX: '\\mathbf{${distBT.round()}\\text{ $unit}}',
          bottomSummaryLaTeX:
          '|AT| \\approx \\mathbf{${distAT.round()}\\text{ $unit}} \\quad | \\quad |BT| \\approx \\mathbf{${distBT.round()}\\text{ $unit}} \\quad | \\quad h \\approx ${height.round()}\\text{ $unit}',
        ),
      );
    }

    if (subOption == 0) {
      // Exercise 5c Q9 (Fig. 5.17): Stay wires making angles A & B with ground, included base |AB| = d
      final double angA = _parseAcuteAngle(p1Raw, 'Left Ground Angle (A)');
      final double angB = _parseAcuteAngle(p2Raw, 'Right Ground Angle (B)');
      final double baseAB = _parsePositive(p3Raw, 'Base Distance |AB|');
      if (angA + angB >= 180.0 - _eps) {
        throw const FormatException('Sum of base angles A + B must be strictly less than 180°.');
      }

      final double angTop = 180.0 - (angA + angB);
      final double wireAT = baseAB * math.sin(angB * _degToRad) / math.sin(angTop * _degToRad);
      final double wireBT = baseAB * math.sin(angA * _degToRad) / math.sin(angTop * _degToRad);

      final List<String> given = [
        'Two stay wires support a vertical pole from points A and B on level ground (|AB| = ${fmt(baseAB)} $unit)',
        'Wire angles with the ground: Â = ${fmt(angA)}° and B̂ = ${fmt(angB)}°',
      ];

      final List<BearingsDistancesStep> steps = [
        BearingsDistancesStep(
          stepNumber: 1,
          ruleUsed: 'Angle Sum of △ABT = 180° (Find Apex Angle at Top of Pole)',
          title: 'Step 1: Top Angle **\$A\\hat{T}B = 180^\\circ - (${fmt(angA)}^\\circ + ${fmt(angB)}^\\circ) = ${fmt(angTop)}^\\circ\$**!',
          description:
          '• Subtract both ground angles from **180°** to find the angle opposite base **|AB| = ${fmt(baseAB)} $unit**:',
          mathLinesLaTeX: [
            'A\\hat{T}B = 180^\\circ - (${fmt(angA)}^\\circ + ${fmt(angB)}^\\circ) = \\mathbf{${fmt(angTop)}^\\circ}',
          ],
          isRuleRecall: true,
        ),
        BearingsDistancesStep(
          stepNumber: 2,
          ruleUsed: 'The Sine Rule for Both Stay Wire Lengths |AT| and |BT|',
          title: 'Step 2: Wire Lengths = **${fmt3Sf(wireAT)} $unit** and **${fmt3Sf(wireBT)} $unit** ✓!',
          description:
          '• Apply the Sine Rule twice using known pair (**|AB| = ${fmt(baseAB)} $unit**, **\$A\\hat{T}B = ${fmt(angTop)}^\\circ\$**):',
          mathLinesLaTeX: [
            '|AT| = \\frac{${fmt(baseAB)} \\times \\sin ${fmt(angB)}^\\circ}{\\sin ${fmt(angTop)}^\\circ} = \\frac{${fmt(baseAB)} \\times ${fmtSin4(angB)}}{${fmtSin4(angTop)}} = ${fmt(wireAT, decimals: 2)}\\text{ $unit} \\approx \\mathbf{${fmt3Sf(wireAT)}\\text{ $unit}}',
            '|BT| = \\frac{${fmt(baseAB)} \\times \\sin ${fmt(angA)}^\\circ}{\\sin ${fmt(angTop)}^\\circ} = \\frac{${fmt(baseAB)} \\times ${fmtSin4(angA)}}{${fmtSin4(angTop)}} = ${fmt(wireBT, decimals: 2)}\\text{ $unit} \\approx \\mathbf{${fmt3Sf(wireBT)}\\text{ $unit}}',
          ],
        ),
      ];

      final String hTex =
          '\\textbf{Support Stay Wires: } |AT| = \\mathbf{${fmt3Sf(wireAT)}\\text{ $unit}}, \\; |BT| = \\mathbf{${fmt3Sf(wireBT)}\\text{ $unit}}';

      return BearingsDistancesResult(
        toolMode: 4,
        ruleRecallTitle: 'Exercise 5c Q9 (Fig. 5.17): Find the Apex Angle First, Then Apply the Sine Rule!',
        ruleRecallBody:
        'Base **|AB|** sits directly opposite apex angle **\$A\\hat{T}B = 180^\\circ - (A + B)\$**, giving both wire lengths immediately!',
        givenSummaryItems: given,
        finalAnswersLaTeX: {
          'Apex Angle (A^TB)': '${fmt(angTop)}^\\circ',
          'Wire 1 (|AT|, 3 s.f.)': '\\mathbf{${fmt3Sf(wireAT)}\\text{ $unit}}',
          'Wire 2 (|BT|, 3 s.f.)': '\\mathbf{${fmt3Sf(wireBT)}\\text{ $unit}}',
        },
        workingsLaTeX: _buildProtocol(hTex, given, steps, [
          '\\therefore \\; \\text{Wire lengths are } \\mathbf{${fmt3Sf(wireAT)}\\text{ $unit}} \\text{ and } \\mathbf{${fmt3Sf(wireBT)}\\text{ $unit}}',
        ]),
        steps: steps,
        canvasData: BearingsCanvasData(
          totalSteps: steps.length,
          visualKind: BearingsVisualKind.elevationAndWiresBoard,
          appSubKind: 'poleWires',
          appAngle1Deg: angA,
          appAngle2Deg: angB,
          appBaseLabel: '|AB| = ${fmt(baseAB)} $unit',
          appLeg1Label: '${fmt3Sf(wireAT)} $unit',
          appLeg2Label: '${fmt3Sf(wireBT)} $unit',
          appTopAngleLabel: '${fmt(angTop)}°',
          stage1HighlightSteps: const [1],
          stage2HighlightSteps: const [2],
          stage3HighlightSteps: const [2],
          headerLaTeX: hTex,
          subHeaderLaTeX:
          'A\\hat{T}B = ${fmt(angTop)}^\\circ \\implies |AT| = ${fmt3Sf(wireAT)}\\text{ $unit}, \\; |BT| = ${fmt3Sf(wireBT)}\\text{ $unit}',
          card1Title: 'Apex Angle',
          card1LaTeX: '${fmt(angTop)}^\\circ',
          card2Title: 'Wire |AT|',
          card2LaTeX: '\\mathbf{${fmt3Sf(wireAT)}\\text{ $unit}}',
          card3Title: 'Wire |BT|',
          card3LaTeX: '\\mathbf{${fmt3Sf(wireBT)}\\text{ $unit}}',
          bottomSummaryLaTeX:
          '\\text{Wires: } \\mathbf{${fmt3Sf(wireAT)}\\text{ $unit}} \\quad \\text{and} \\quad \\mathbf{${fmt3Sf(wireBT)}\\text{ $unit}}',
        ),
      );
    }

    // SubOption 1 (Ex. 5c Q7 Hanging Mass Fig. 5.16 & Q8 Aircraft Detour):
    // Given angle oppKnownAng (opposite knownSide), secondAng (other base angle), and knownSide!
    final double oppKnownAng = _parseAcuteAngle(p1Raw, 'Angle Opposite Known Side');
    final double secondAng = _parseAcuteAngle(p2Raw, 'Second Base Angle');
    final double knownSide = _parsePositive(p3Raw, 'Known Slanted Side');
    if (oppKnownAng + secondAng >= 180.0 - _eps) {
      throw const FormatException('Sum of both angles must be strictly less than 180°.');
    }

    final double thirdAng = 180.0 - (oppKnownAng + secondAng);
    final double otherSlanted =
        knownSide * math.sin(secondAng * _degToRad) / math.sin(oppKnownAng * _degToRad);
    final double baseSide =
        knownSide * math.sin(thirdAng * _degToRad) / math.sin(oppKnownAng * _degToRad);

    final List<String> given = [
      'Known slanted side = ${fmt(knownSide)} $unit (opposite angle ${fmt(oppKnownAng)}°)',
      'Second angle = ${fmt(secondAng)}° → Third angle = 180° − (${fmt(oppKnownAng)}° + ${fmt(secondAng)}°) = ${fmt(thirdAng)}°',
    ];

    final List<BearingsDistancesStep> steps = [
      BearingsDistancesStep(
        stepNumber: 1,
        ruleUsed: 'Triangle Angle Sum = 180°',
        title: 'Step 1: Find Third Angle **\$= 180^\\circ - (${fmt(oppKnownAng)}^\\circ + ${fmt(secondAng)}^\\circ) = ${fmt(thirdAng)}^\\circ\$**!',
        description:
        '• Subtract the two given angles from **180°** to find the third angle opposite the base/direct route:',
        mathLinesLaTeX: [
          '\\text{Third Angle} = 180^\\circ - (${fmt(oppKnownAng)}^\\circ + ${fmt(secondAng)}^\\circ) = \\mathbf{${fmt(thirdAng)}^\\circ}',
        ],
        isRuleRecall: true,
      ),
      BearingsDistancesStep(
        stepNumber: 2,
        ruleUsed: 'The Sine Rule for Both Unknown Sides (Other String / Direct Distance)',
        title: 'Step 2: Other Slanted Side = **${fmt3Sf(otherSlanted)} $unit**, Direct Base = **${fmt3Sf(baseSide)} $unit** ✓!',
        description:
        '• Using the known opposite pair (**${fmt(knownSide)} $unit** opposite **${fmt(oppKnownAng)}°**):',
        mathLinesLaTeX: [
          '\\text{Other Slanted Side} = \\frac{${fmt(knownSide)} \\times \\sin ${fmt(secondAng)}^\\circ}{\\sin ${fmt(oppKnownAng)}^\\circ} = \\frac{${fmt(knownSide)} \\times ${fmtSin4(secondAng)}}{${fmtSin4(oppKnownAng)}} = ${fmt(otherSlanted, decimals: 2)}\\text{ $unit} \\approx \\mathbf{${fmt3Sf(otherSlanted)}\\text{ $unit}}',
          '\\text{Direct Base / Route} = \\frac{${fmt(knownSide)} \\times \\sin ${fmt(thirdAng)}^\\circ}{\\sin ${fmt(oppKnownAng)}^\\circ} = \\frac{${fmt(knownSide)} \\times ${fmtSin4(thirdAng)}}{${fmtSin4(oppKnownAng)}} = ${fmt(baseSide, decimals: 2)}\\text{ $unit} \\approx \\mathbf{${fmt3Sf(baseSide)}\\text{ $unit}}',
        ],
      ),
    ];

    final String hTex =
        '\\textbf{Sine Rule Application: } \\text{Other Side} = \\mathbf{${fmt3Sf(otherSlanted)}\\text{ $unit}}, \\; \\text{Direct Base} = \\mathbf{${fmt3Sf(baseSide)}\\text{ $unit}}';

    return BearingsDistancesResult(
      toolMode: 4,
      ruleRecallTitle: 'Exercise 5c Q7 & Q8: Match the Known Side with the Angle Directly Opposite It!',
      ruleRecallBody:
      'Whether solving a **hanging mass on two strings** (Fig. 5.16) or an **aircraft detour** (Q8), the Sine Rule computes both remaining sides in one clean ratio!',
      givenSummaryItems: given,
      finalAnswersLaTeX: {
        'Third Angle': '${fmt(thirdAng)}^\\circ',
        'Other Slanted Side (3 s.f.)': '\\mathbf{${fmt3Sf(otherSlanted)}\\text{ $unit}}',
        'Direct Base / |AB| (3 s.f.)': '\\mathbf{${fmt3Sf(baseSide)}\\text{ $unit}}',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, [
        '\\text{Other Slanted Side} = \\mathbf{${fmt3Sf(otherSlanted)}\\text{ $unit}}, \\qquad \\text{Direct Base} = \\mathbf{${fmt3Sf(baseSide)}\\text{ $unit}}',
      ]),
      steps: steps,
      canvasData: BearingsCanvasData(
        totalSteps: steps.length,
        visualKind: BearingsVisualKind.elevationAndWiresBoard,
        appSubKind: 'hangingMass',
        appAngle1Deg: oppKnownAng,
        appAngle2Deg: secondAng,
        appBaseLabel: 'Direct Base = ${fmt3Sf(baseSide)} $unit',
        appLeg1Label: '${fmt3Sf(otherSlanted)} $unit',
        appLeg2Label: '${fmt(knownSide)} $unit',
        appTopAngleLabel: '${fmt(thirdAng)}°',
        stage1HighlightSteps: const [1],
        stage2HighlightSteps: const [2],
        stage3HighlightSteps: const [2],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{Other Side} = \\mathbf{${fmt3Sf(otherSlanted)}\\text{ $unit}} \\quad | \\quad \\text{Base} = \\mathbf{${fmt3Sf(baseSide)}\\text{ $unit}}',
        card1Title: 'Third Angle',
        card1LaTeX: '${fmt(thirdAng)}^\\circ',
        card2Title: 'Other Side',
        card2LaTeX: '\\mathbf{${fmt3Sf(otherSlanted)}\\text{ $unit}}',
        card3Title: 'Direct Base',
        card3LaTeX: '\\mathbf{${fmt3Sf(baseSide)}\\text{ $unit}}',
        bottomSummaryLaTeX:
        '\\text{Other Side} = \\mathbf{${fmt3Sf(otherSlanted)}\\text{ $unit}} \\quad | \\quad \\text{Base} = \\mathbf{${fmt3Sf(baseSide)}\\text{ $unit}}',
      ),
    );
  }

  // ===========================================================================
  // MODE 5: CHAPTER 5 MASTER SUMMARY REFERENCE (TEXTBOOK PAGE 55)
  // ===========================================================================

  static BearingsDistancesResult _solveChapter5MasterSummary() {
    const List<String> given = [
      'Complete Chapter 5 Master Reference: Trigonometry (1) — The Sine Rule (Sections 5.1–5.3, Page 55)',
    ];

    const List<BearingsDistancesStep> steps = [
      BearingsDistancesStep(
        stepNumber: 1,
        ruleUsed: 'Summary 1 — Acute Trigonometric Ratios in Right-Angled △OMP (Fig. 5.18)',
        title: '1. SOH-CAH-TOA: **sin θ = Opp/Hyp**, **cos θ = Adj/Hyp**, **tan θ = Opp/Adj**!',
        description:
        '• For any acute angle **θ** in a right-angled triangle **\$\\triangle OMP\$**:',
        mathLinesLaTeX: [
          '\\sin\\theta = \\frac{|MP|}{|OP|}, \\qquad \\cos\\theta = \\frac{|OM|}{|OP|}, \\qquad \\tan\\theta = \\frac{|MP|}{|OM|}',
        ],
        isRuleRecall: true,
      ),
      BearingsDistancesStep(
        stepNumber: 2,
        ruleUsed: 'Summary 2 — Four-Quadrant ACTS / CAST Table (0° to 360°)',
        title: '2. Signs & Reference Angles Across All 4 Quadrants!',
        description:
        '• **1st Q (0°–90°):** All **+** (**θ**).  • **2nd Q (90°–180°):** Sin **+** (**180° − θ**).  • **3rd Q (180°–270°):** Tan **+** (**θ − 180°**).  • **4th Q (270°–360°):** Cos **+** (**360° − θ**).',
        mathLinesLaTeX: [
          '\\sin(180^\\circ - \\theta) = +\\sin\\theta, \\qquad \\cos(180^\\circ - \\theta) = -\\cos\\theta, \\qquad \\tan(180^\\circ - \\theta) = -\\tan\\theta',
        ],
      ),
      BearingsDistancesStep(
        stepNumber: 3,
        ruleUsed: 'Summary 3 & 4 — Solving Triangles with the Sine Rule (Fig. 5.19)',
        title: '3. The Sine Rule: **\$\\frac{a}{\\sin A} = \\frac{b}{\\sin B} = \\frac{c}{\\sin C}\$**!',
        description:
        '• To **solve a triangle** means to calculate ALL unknown sides and angles.\n'
            '• Use the **Sine Rule** whenever **2 angles and any side (AAS/ASA)** OR **2 sides and the angle opposite one of them (SSA)** are given!',
        mathLinesLaTeX: [
          '\\frac{a}{\\sin A} = \\frac{b}{\\sin B} = \\frac{c}{\\sin C} \\qquad \\text{or} \\qquad \\frac{\\sin A}{a} = \\frac{\\sin B}{b} = \\frac{\\sin C}{c}',
        ],
      ),
      BearingsDistancesStep(
        stepNumber: 4,
        ruleUsed: 'Bearings & Real-Life Applications Checklist (Section 5.3)',
        title: '4. Always Draw Parallel North Arrows at Every Station & Convert to 3-Figure Bearings ✓!',
        description:
        '• Draw a clearly labelled diagram with **N** arrows at every vertex, convert compass bearings (**S36°W → 216°**) to 3-figure bearings, find the interior angles using back-bearings (**±180°**) and **180°** triangle sums, and apply the Sine Rule!',
        mathLinesLaTeX: [
          '\\text{3-Figure Bearings (Clockwise from N)} \\longrightarrow \\text{Interior Angles} \\longrightarrow \\text{Sine Rule } \\checkmark',
        ],
      ),
    ];

    const String hTex =
        '\\textbf{Chapter 5 Master Summary: } \\text{Trig Ratios (0}^\\circ\\text{–360}^\\circ\\text{), Sine Rule \\& Bearings}';

    return BearingsDistancesResult(
      toolMode: 5,
      ruleRecallTitle: 'SS2 Chapter 5 Complete! Master Ratios, the Sine Rule & Bearings for WAEC!',
      ruleRecallBody:
      'Every bearing, elevation, and non-right-angled triangle problem in Chapter 5 flows smoothly from drawing a clean diagram and applying the Sine Rule!',
      givenSummaryItems: given,
      finalAnswersLaTeX: const {
        'SOH-CAH-TOA': '\\sin = \\frac{O}{H}, \\; \\cos = \\frac{A}{H}, \\; \\tan = \\frac{O}{A}',
        'ACTS Rule': 'Q1\\text{ All}, \\; Q2\\text{ Sin}, \\; Q3\\text{ Tan}, \\; Q4\\text{ Cos}',
        'Sine Rule': '\\mathbf{\\frac{a}{\\sin A} = \\frac{b}{\\sin B} = \\frac{c}{\\sin C}}',
        'Back-Bearing': '\\theta \\pm 180^\\circ',
      },
      workingsLaTeX: _buildProtocol(hTex, given, steps, const [
        '\\text{SS2 Chapter 5: Trigonometry (1) — The Sine Rule Complete } \\checkmark',
      ]),
      steps: steps,
      canvasData: const BearingsCanvasData(
        totalSteps: 4,
        visualKind: BearingsVisualKind.compassRoseBoard,
        bearingDeg: 159.0,
        backBearingDeg: 339.0,
        threeFigureText: '159°',
        compassText: 'S21°E',
        backBearingText: '339° (N21°W)',
        stage1HighlightSteps: [1],
        stage2HighlightSteps: [2, 3],
        stage3HighlightSteps: [4],
        headerLaTeX: hTex,
        subHeaderLaTeX:
        '\\text{SOH-CAH-TOA } | \\text{ 4-Quadrant ACTS } | \\text{ Sine Rule } | \\text{ 3-Figure Bearings \\& Elevation}',
        card1Title: 'ACTS',
        card1LaTeX: 'A, \\; S, \\; T, \\; C',
        card2Title: 'Sine Rule',
        card2LaTeX: '\\frac{a}{\\sin A} = \\frac{b}{\\sin B}',
        card3Title: 'Bearings',
        card3LaTeX: '\\text{Clockwise from N}',
        bottomSummaryLaTeX:
        '\\frac{a}{\\sin A} = \\frac{b}{\\sin B} = \\frac{c}{\\sin C} \\quad (\\text{Chapter 5 Mastered!})',
      ),
    );
  }
}

class _ParsedBearing {
  final double deg3Fig;
  final bool wasCompass;
  final String origText;
  final String? conversionLaTeX;

  const _ParsedBearing({
    required this.deg3Fig,
    required this.wasCompass,
    required this.origText,
    this.conversionLaTeX,
  });
}