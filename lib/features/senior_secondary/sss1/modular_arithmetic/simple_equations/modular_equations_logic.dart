import 'dart:math' as math;
import 'modular_equations_models.dart';

class ModularEquationsLogic {
  // ===========================================================================
  // CURATED PRACTICE & EXAMINATION PRESETS (No direct textbook page references)
  // ===========================================================================
  static const List<ModularEqPreset> examPresets = [
    ModularEqPreset(
      chipLabel: "Linear Mod 6: 2x + 1 ≡ 3 (mod 6)",
      mode: 0,
      coeffA: "2",
      coeffB: "1",
      rhsD: "3",
      modulus: "6",
    ),
    ModularEqPreset(
      chipLabel: "Simple Mod 5: x + 3 ≡ 4 (mod 5)",
      mode: 0,
      coeffA: "1",
      coeffB: "3",
      rhsD: "4",
      modulus: "5",
    ),
    ModularEqPreset(
      chipLabel: "Bracketed Mod 8: 2(x − 5) ≡ 2 (mod 8) → 2x − 10 ≡ 2",
      mode: 0,
      coeffA: "2",
      coeffB: "-10",
      rhsD: "2",
      modulus: "8",
    ),
    ModularEqPreset(
      chipLabel: "WAEC Mod 5: 2n × 4 ≡ 3 (mod 5) → 8n ≡ 3",
      mode: 0,
      coeffA: "8",
      coeffB: "0",
      rhsD: "3",
      modulus: "5",
      varName: "n",
    ),
    ModularEqPreset(
      chipLabel: "WAEC Mod 5: 2 × (3n) ≡ 2 (mod 5) → 6n ≡ 2",
      mode: 0,
      coeffA: "6",
      coeffB: "0",
      rhsD: "2",
      modulus: "5",
      varName: "n",
    ),
    ModularEqPreset(
      chipLabel: "Direct Eval Mod 6: x ≡ 4 × 2 (mod 6)",
      mode: 0,
      coeffA: "1",
      coeffB: "0",
      rhsD: "8",
      modulus: "6",
    ),
    ModularEqPreset(
      chipLabel: "Quadratic Mod 6: x² ≡ 4 (mod 6)",
      mode: 1,
      coeffA: "1",
      coeffB: "0",
      coeffC: "0",
      rhsD: "4",
      modulus: "6",
    ),
    ModularEqPreset(
      chipLabel: "Quadratic Mod 6: x² ≡ 1 (mod 6)",
      mode: 1,
      coeffA: "1",
      coeffB: "0",
      coeffC: "0",
      rhsD: "1",
      modulus: "6",
    ),
    ModularEqPreset(
      chipLabel: "Quadratic Mod 7: x² + 1 ≡ 2 (mod 7)",
      mode: 1,
      coeffA: "1",
      coeffB: "0",
      coeffC: "1",
      rhsD: "2",
      modulus: "7",
    ),
    ModularEqPreset(
      chipLabel: "Quadratic Mod 4: x² + 1 ≡ 2 (mod 4)",
      mode: 1,
      coeffA: "1",
      coeffB: "0",
      coeffC: "1",
      rhsD: "2",
      modulus: "4",
    ),
    ModularEqPreset(
      chipLabel: "WAEC Quadratic Mod 5: m² − 2m ≡ 0 (mod 5)",
      mode: 1,
      coeffA: "1",
      coeffB: "-2",
      coeffC: "0",
      rhsD: "0",
      modulus: "5",
      varName: "m",
    ),
  ];

  static int _modPos(int x, int m) => ((x % m) + m) % m;

  static int _gcd(int a, int b) {
    a = a.abs();
    b = b.abs();
    while (b != 0) {
      final int t = b;
      b = a % b;
      a = t;
    }
    return a == 0 ? 1 : a;
  }

  static String _fmtLinearLHS(int a, int b, String v) {
    final String ax = a == 1 ? v : (a == -1 ? '-$v' : '${a}$v');
    if (b == 0) return ax;
    return b > 0 ? '$ax + $b' : '$ax - ${b.abs()}';
  }

  static String _fmtQuadLHS(int a, int b, int c, String v) {
    final List<String> parts = [];
    if (a != 0) {
      parts.add(a == 1 ? '${v}^2' : (a == -1 ? '-${v}^2' : '$a${v}^2'));
    }
    if (b != 0) {
      final String sgn =
      parts.isEmpty ? (b < 0 ? '-' : '') : (b < 0 ? ' - ' : ' + ');
      final int ab = b.abs();
      parts.add('$sgn${ab == 1 ? '' : '$ab'}$v');
    }
    if (c != 0 || parts.isEmpty) {
      final String sgn =
      parts.isEmpty ? (c < 0 ? '-' : '') : (c < 0 ? ' - ' : ' + ');
      parts.add('$sgn${c.abs()}');
    }
    return parts.join();
  }

  // ===========================================================================
  // MASTER ROUTER
  // ===========================================================================
  static ModularEqResult solve({
    required int mode,
    required String coeffAStr,
    String coeffBStr = '0',
    String coeffCStr = '0',
    required String rhsDStr,
    required String modulusStr,
    String varName = 'x',
  }) {
    try {
      final int? m = int.tryParse(modulusStr.trim());
      if (m == null || m < 2 || m > 30) {
        throw const FormatException(
          'Please enter a valid modulus m between 2 and 30.',
        );
      }

      final String v =
      varName.trim().isEmpty ? 'x' : varName.trim()[0].toLowerCase();

      final int? a = int.tryParse(coeffAStr.trim().isEmpty ? '1' : coeffAStr.trim());
      final int? b = int.tryParse(coeffBStr.trim().isEmpty ? '0' : coeffBStr.trim());
      final int? c = int.tryParse(coeffCStr.trim().isEmpty ? '0' : coeffCStr.trim());
      final int? d = int.tryParse(rhsDStr.trim());

      if (a == null || b == null || c == null || d == null) {
        throw const FormatException(
          'All coefficients and the right-hand value must be valid integers.',
        );
      }
      if (a == 0) {
        throw const FormatException(
          'The leading coefficient (a) cannot be 0.',
        );
      }

      if (mode == 0) {
        return _solveLinear(a, b, d, m, v);
      } else {
        return _solveQuadratic(a, b, c, d, m, v);
      }
    } catch (e) {
      return ModularEqResult.error(
        mode: mode,
        message: e is FormatException
            ? e.message
            : 'Please check your equation values and try again.',
      );
    }
  }

  // ===========================================================================
  // MODE 0: LINEAR MODULAR EQUATION ax + b ≡ d (mod m)
  // ===========================================================================
  static ModularEqResult _solveLinear(int a, int b, int d, int m, String v) {
    final String origEqLaTeX = "${_fmtLinearLHS(a, b, v)} \\equiv $d \\pmod{$m}";

    // Step 1: Isolate a*v ≡ d - b (mod m)
    final int rhsRaw = d - b;
    final int aRed = _modPos(a, m);
    final int rhsRed = _modPos(rhsRaw, m);

    final int g = _gcd(aRed, m);
    final List<int> solutions = [];
    final List<String> testRows = [];

    for (int cand = 0; cand < m; cand++) {
      final int lhsVal = a * cand + b;
      final int lhsMod = _modPos(lhsVal, m);
      final int rhsMod = _modPos(d, m);
      final bool ok = lhsMod == rhsMod;
      if (ok) solutions.add(cand);
      testRows.add(
        "$cand & $a($cand)${b >= 0 ? ' + $b' : ' - ${b.abs()}'} = $lhsVal & \\mathbf{$lhsMod} & ${ok ? '\\mathbf{\\checkmark \\; (\\text{Matches } $rhsMod)}' : '\\times'} \\\\ \\hline ",
      );
    }

    final String testTableLaTeX =
        "\\begin{array}{|c|c|c|c|} \\hline "
        "\\textbf{$v} & \\textbf{Evaluate LHS} & \\textbf{LHS (mod $m)} & \\textbf{Match } ($rhsRed\\text{?}) \\\\ \\hline "
        "${testRows.join()}"
        "\\end{array}";

    final String solDisplayLaTeX = solutions.isEmpty
        ? "\\mathbf{\\text{No Solution in mod } $m}"
        : "\\mathbf{$v = ${solutions.join(' \\text{ or } ')} \\pmod{$m}}";

    final List<String> algebraicStepsLaTeX = [
      origEqLaTeX,
      if (b != 0) "${a}$v \\equiv $d ${b > 0 ? '- $b' : '+ ${b.abs()}'} \\pmod{$m}",
      if (b != 0) "${a}$v \\equiv $rhsRaw \\pmod{$m}",
      "${aRed}$v \\equiv $rhsRed \\pmod{$m}",
    ];

    if (solutions.isEmpty) {
      algebraicStepsLaTeX.add(
        "\\text{GCD check: } \\gcd($aRed, $m) = $g \\text{ does NOT divide } $rhsRed \\implies \\mathbf{\\text{No Solution.}}",
      );
    } else if (aRed == 1) {
      algebraicStepsLaTeX.add(
        "\\therefore \\; $v = \\mathbf{$rhsRed \\pmod{$m}}",
      );
    } else {
      // Show adding multiples of m to rhsRed until divisible by aRed
      int mult = 0;
      while ((rhsRed + mult * m) % aRed != 0 && mult <= m) {
        mult++;
      }
      final int adj = rhsRed + mult * m;
      final int firstRoot = adj ~/ aRed;
      if (mult > 0) {
        algebraicStepsLaTeX.add(
          "\\text{Add } ${mult * m} \\text{ to } $rhsRed: \\; ${aRed}$v = $adj \\implies $v = \\frac{$adj}{$aRed} = \\mathbf{$firstRoot}",
        );
      } else {
        algebraicStepsLaTeX.add(
          "\\text{Divide both sides by } $aRed: \\; $v = \\frac{$rhsRed}{$aRed} = \\mathbf{$firstRoot}",
        );
      }
      if (solutions.length > 1) {
        algebraicStepsLaTeX.add(
          "\\text{Because } \\gcd($aRed, $m) = $g > 1, \\text{ there are } $g \\text{ solutions spaced by } \\frac{$m}{$g} = ${m ~/ g}: \\; $solDisplayLaTeX",
        );
      }
    }

    final List<String> workings = [
      "\\textbf{Problem: Solve } $origEqLaTeX",
      "",
      "\\textbf{Step 1: Isolate the } $v\\textbf{-Term \\& Reduce Modulo $m}",
      ...algebraicStepsLaTeX,
      "",
      "\\textbf{Step 2: Verify Every Residue in } \\mathbb{Z}_{$m} = \\{0, 1, \\dots, ${m - 1}\\}",
      testTableLaTeX,
      "\\therefore \\; $solDisplayLaTeX",
    ];

    final List<ModularEqStep> steps = [
      ModularEqStep(
        title: "Step 1: Isolate \$$v\$ & Reduce Both Sides Modulo $m\$",
        description: b != 0
            ? "• Move the constant term ($b) to the right-hand side (\$$d ${b > 0 ? '- $b' : '+ ${b.abs()}'} = $rhsRaw\$) and reduce both sides modulo $m\$ to get \$${aRed}$v \\equiv $rhsRed \\pmod{$m}\$."
            : "• Reduce both sides modulo $m\$ to get \$${aRed}$v \\equiv $rhsRed \\pmod{$m}\$.",
        mathLinesLaTeX: algebraicStepsLaTeX,
      ),
      ModularEqStep(
        title: "Step 2: Complete Residue Verification Table (\$\\mathbb{Z}_{$m}\$)",
        description: solutions.isEmpty
            ? "• Testing all values \$0, 1, \\dots, ${m - 1}\$ confirms that no residue satisfies the equation."
            : "• Testing every residue in \$\\mathbb{Z}_{$m}\$ guarantees we find EVERY valid solution (${solutions.length > 1 ? 'including multiple solutions when \\gcd($aRed, $m) > 1' : 'unique solution'}): \$$solDisplayLaTeX\$.",
        mathLinesLaTeX: [testTableLaTeX, "\\therefore \\; $solDisplayLaTeX"],
      ),
    ];

    return ModularEqResult(
      mode: 0,
      finalAnswersLaTeX: {
        "Equation": origEqLaTeX,
        "Reduced Form": "${aRed}$v \\equiv $rhsRed \\pmod{$m}",
        "Solution(s)": solDisplayLaTeX,
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: ModularEqCanvasData(
        headerLaTeX: "\\text{Linear Modular Equation: } $origEqLaTeX",
        subHeaderLaTeX:
        "\\text{Reduced: } ${aRed}$v \\equiv $rhsRed \\pmod{$m} \\implies $solDisplayLaTeX",
        card1Title: "Modulus",
        card1LaTeX: "m = $m",
        card2Title: "Solutions Found",
        card2LaTeX: "${solutions.length}",
        card3Title: "Answer(s)",
        card3LaTeX: solDisplayLaTeX,
        mainBoxLaTeX: testTableLaTeX,
        bottomSummaryLaTeX: "\\therefore \\; $solDisplayLaTeX",
      ),
    );
  }

  // ===========================================================================
  // MODE 1: QUADRATIC MODULAR EQUATION ax^2 + bx + c ≡ d (mod m)
  // ===========================================================================
  static ModularEqResult _solveQuadratic(
      int a, int b, int c, int d, int m, String v) {
    final String origEqLaTeX =
        "${_fmtQuadLHS(a, b, c, v)} \\equiv $d \\pmod{$m}";
    final int targetMod = _modPos(d, m);
    final int isolatedRhs = _modPos(d - c, m);

    // Build complete residue test table across Z_m
    final List<int> solutions = [];
    final List<String> testRows = [];
    for (int cand = 0; cand < m; cand++) {
      final int lhsVal = a * cand * cand + b * cand + c;
      final int lhsMod = _modPos(lhsVal, m);
      final bool ok = lhsMod == targetMod;
      if (ok) solutions.add(cand);
      testRows.add(
        "$cand & $a($cand)^2${b == 0 ? '' : (b > 0 ? ' + $b($cand)' : ' - ${b.abs()}($cand)')}${c == 0 ? '' : (c > 0 ? ' + $c' : ' - ${c.abs()}')} = $lhsVal & \\mathbf{$lhsMod} & ${ok ? '\\mathbf{\\checkmark}' : '\\times'} \\\\ \\hline ",
      );
    }

    final String testTableLaTeX =
        "\\begin{array}{|c|c|c|c|} \\hline "
        "\\textbf{$v} & \\textbf{Evaluate LHS} & \\textbf{LHS (mod $m)} & \\textbf{Equals $targetMod?} \\\\ \\hline "
        "${testRows.join()}"
        "\\end{array}";

    final String solDisplayLaTeX = solutions.isEmpty
        ? "\\mathbf{\\text{No Solution in mod } $m}"
        : "\\mathbf{$v = ${solutions.join(' \\text{ or } ')} \\pmod{$m}}";

    // Textbook Square-Root Shortcut when a == 1 && b == 0 && isolatedRhs is a perfect square!
    final List<String> algMethodLaTeX = [origEqLaTeX];
    if (a == 1 && b == 0) {
      if (c != 0) {
        algMethodLaTeX.addAll([
          "${v}^2 \\equiv $d ${c > 0 ? '- $c' : '+ ${c.abs()}'} \\pmod{$m}",
          "${v}^2 \\equiv $isolatedRhs \\pmod{$m}",
        ]);
      }
      final int root = math.sqrt(isolatedRhs).round();
      if (root * root == isolatedRhs) {
        final int negRootPos = _modPos(-root, m);
        algMethodLaTeX.addAll([
          "$v \\equiv \\pm $root \\pmod{$m}",
          "$v = $root \\pmod{$m} \\quad \\text{or} \\quad $v = -$root \\pmod{$m} = -$root + $m = \\mathbf{$negRootPos \\pmod{$m}}",
        ]);
      }
    }

    final List<String> workings = [
      "\\textbf{Problem: Solve the Quadratic Congruence } $origEqLaTeX",
      "",
      "\\textbf{Step 1: Simplify / Isolate Using Modular Algebra}",
      ...algMethodLaTeX,
      "",
      "\\textbf{Step 2: Complete Residue Test Across } \\mathbb{Z}_{$m} = \\{0, 1, \\dots, ${m - 1}\\}",
      testTableLaTeX,
      "\\therefore \\; $solDisplayLaTeX",
    ];

    final List<ModularEqStep> steps = [
      ModularEqStep(
        title: "Step 1: Apply Algebraic Simplification Modulo $m\$",
        description: (a == 1 && b == 0)
            ? "• Isolate \$${v}^2 \\equiv $isolatedRhs \\pmod{$m}\$. Remember that a negative root \$-k \\pmod{$m}\$ wraps around to \$-k + $m \\pmod{$m}\$."
            : "• Reduce the quadratic congruence modulo $m\$ so we can identify all roots in \$\\mathbb{Z}_{$m}\$.",
        mathLinesLaTeX: algMethodLaTeX,
      ),
      ModularEqStep(
        title: "Step 2: Test Every Residue in \$\\mathbb{Z}_{$m}\$ (Guarantees No Missed Roots)",
        description: solutions.isEmpty
            ? "• Testing all residues \$0, 1, \\dots, ${m - 1}\$ shows no value of \$$v\$ satisfies the congruence."
            : "• Testing every residue in \$\\mathbb{Z}_{$m}\$ confirms the complete solution set: \$$solDisplayLaTeX\$.",
        mathLinesLaTeX: [testTableLaTeX, "\\therefore \\; $solDisplayLaTeX"],
      ),
    ];

    return ModularEqResult(
      mode: 1,
      finalAnswersLaTeX: {
        "Equation": origEqLaTeX,
        "Target Residue": "$targetMod \\pmod{$m}",
        "Solution(s)": solDisplayLaTeX,
      },
      workingsLaTeX: workings,
      steps: steps,
      canvasData: ModularEqCanvasData(
        headerLaTeX: "\\text{Quadratic Modular Equation: } $origEqLaTeX",
        subHeaderLaTeX: "\\text{Complete solution set in } \\mathbb{Z}_{$m}: \\; $solDisplayLaTeX",
        card1Title: "Modulus",
        card1LaTeX: "m = $m",
        card2Title: "Roots Found",
        card2LaTeX: "${solutions.length}",
        card3Title: "Solution(s)",
        card3LaTeX: solDisplayLaTeX,
        mainBoxLaTeX: testTableLaTeX,
        bottomSummaryLaTeX: "\\therefore \\; $solDisplayLaTeX",
      ),
    );
  }
}