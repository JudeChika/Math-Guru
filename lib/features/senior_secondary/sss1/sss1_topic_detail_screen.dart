import 'package:flutter/material.dart';
import 'package:math_guru/features/senior_secondary/sss1/basic_geometric_theorems_1/angles/angles_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/basic_geometric_theorems_1/elementary_theorems/elementary_theorems_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/basic_geometric_theorems_1/isosceles_equilateral_triangles/isosceles_equilateral_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/basic_geometric_theorems_1/polygons/polygons_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/basic_geometric_theorems_2/congruent_triangles/congruent_triangles_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/basic_geometric_theorems_2/more_elementary_theorems/more_elementary_theorems_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/basic_geometric_theorems_2/quadrilaterals/quadrilaterals_theorems_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/basic_geometrical_constructions/basic_constructions/basic_constructions_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/basic_geometrical_constructions/triangle_constructions/triangle_constructions_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/constructions_quadrilaterals_loci/locus_of_a_point/locus_of_a_point_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/constructions_quadrilaterals_loci/quadrilaterals/quadrilaterals_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/formulae_and_variation/change_of_subject/sss1_change_of_subject_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/formulae_and_variation/direct_variation/direct_variation_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/formulae_and_variation/inverse_variation/inverse_variation_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/formulae_and_variation/joint_variation/joint_variation_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/formulae_and_variation/partial_variation/partial_variation_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/indices/basic_indices/basic_indices_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/indices/fractional_indices/fractional_indices_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/indices/indicial_equations/indicial_equations_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/indices/product_of_indices/product_of_indices_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/indices/standard_form/standard_form_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logarithms/antilogarithm_tables/antilog_tables_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logarithms/capital_markets/capital_markets_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logarithms/indices_and_logarithms/indices_and_logs_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logarithms/logarithm_graphs/log_graphs_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logarithms/logarithm_tables/log_tables_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logical_reasoning_1/negation_statements/negation_statements_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logical_reasoning_1/real_life_logic/real_life_logic_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logical_reasoning_1/truth_tables/truth_tables_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logical_reasoning_2/biconditional_statements/biconditional_statements_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logical_reasoning_2/compound_statements/compound_statements_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logical_reasoning_2/connectives/connectives_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logical_reasoning_2/contradiction/contradiction_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logical_reasoning_2/disjunction/disjunction_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logical_reasoning_2/implicative_statements/implicative_statements_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/logical_reasoning_2/tautology/tautology_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/modular_arithmetic/algebraic_processes/modular_algebra_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/modular_arithmetic/basic_arithmetic_revision/arithmetic_revision_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/modular_arithmetic/circular_variables/circular_variables_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/modular_arithmetic/menstrual_arithmetic/menstrual_arithmetic_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/modular_arithmetic/real_life_applications/modular_applications_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/modular_arithmetic/simple_equations/modular_equations_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/number_base_system/base10_to_other_bases/base10_to_other_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/number_base_system/basic_operations/number_base_operations_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/number_base_system/computer_applications/computer_number_bases_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/number_base_system/decimal_fractions_to_base10/base_fraction_to_base10_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/number_base_system/equations_involving_bases/number_base_equations_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/number_base_system/other_bases_to_base10/other_to_base10_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/plane_shapes_mensuration/arc_length/arc_length_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/plane_shapes_mensuration/areas_and_perimeters/areas_perimeters_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/plane_shapes_mensuration/areas_sectors_segments/areas_sectors_segments_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/plane_shapes_mensuration/perimeters_sectors_segments/perimeters_sectors_segments_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/plane_shapes_mensuration/sector_and_cone/sector_and_cone_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/quadratic_equations/construction_from_roots/quadratic_construction_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/quadratic_equations/difference_of_two_squares/ss1_difference_of_two_squares_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/quadratic_equations/factorisation/ss1_quadratic_factorisation_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/quadratic_equations/quadratic_graphs/quadratic_graphs_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/quadratic_equations/quadratic_word_problems/quadratic_word_problems_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/sets_1/elements/set_elements_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/sets_1/set_notation/set_notation_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/sets_2/operations_on_sets/set_operations_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/sets_2/venn_diagram_problems/venn_problems_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/solid_shapes_mensuration/compound_solids/compound_solids_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/solid_shapes_mensuration/frustum_surface_volume/frustum_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/solid_shapes_mensuration/surface_areas_of_solids/surface_areas_solids_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/solid_shapes_mensuration/volume_of_solids/volume_solids_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/statistics_1/frequency_tables/frequency_distribution_tables_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/statistics_1/graphical_representation/graphical_representation_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/statistics_1/introduction/statistics_intro_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/statistics_2/frequency_polygons/frequency_polygons_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/statistics_2/pie_chart/pie_chart_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/trigonometry_1/complementary_angles/complementary_angles_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/trigonometry_1/pythagoras_theorem/pythagoras_theorem_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/trigonometry_1/sine_cosine_tangent/sine_cosine_tangent_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/trigonometry_1/solving_right_angled_triangles/solving_right_triangles_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/trigonometry_1/special_angles/special_angles_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/trigonometry_2/allied_angles/allied_angles_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/trigonometry_2/graphs_sine_cosine/graphs_sine_cosine_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/trigonometry_2/introduction/general_angles_intro_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/trigonometry_2/ratios_0_to_360/ratios_0_to_360_screen.dart';

import 'logical_reasoning_1/simple_statements/simple_statements_screen.dart';
import 'logical_reasoning_1/true_false_statements/true_false_statements_screen.dart';

class Sss1TopicDetailScreen extends StatelessWidget {
  final String topic;
  final String subtopic;
  const Sss1TopicDetailScreen({
    super.key,
    required this.topic,
    required this.subtopic,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (subtopic == 'Conversion of numbers in base 10 to other bases') {
      return const Base10ToOtherScreen();
    }
    if (subtopic == 'Conversion of numbers in other bases to base 10') {
      return const OtherToBase10Screen();
    }
    if (subtopic == 'Conversion of decimal fractions from other bases to base 10') {
      return const BaseFractionToBase10Screen();
    }
    if (subtopic == 'Basic operations involving number base system') {
      return const NumberBaseOperationsScreen();
    }
    if (subtopic == 'Equations involving number base system') {
      return const NumberBaseEquationsScreen();
    }
    if (subtopic == 'Application of number base system to computers') {
      return const ComputerNumberBasesScreen();
    }
    if (subtopic == 'Addition, Subtraction, Multiplication and Division') {
      return const ArithmeticRevisionScreen();
    }
    if (subtopic == 'Circular variables and modular arithmetic') {
      return const CircularVariablesScreen();
    }
    if (subtopic == 'Algebraic processes involving modular arithmetic') {
      return const ModularAlgebraScreen();
    }
    if (subtopic == 'Simple equations in modular arithmetic') {
      return const ModularEquationsScreen();
    }
    if (subtopic == 'Application of modular arithmetic to real-life situations') {
      return const ModularApplicationsScreen();
    }
    if (subtopic == 'Menstrual arithmetic') {
      return const MenstrualArithmeticScreen();
    }
    if (subtopic == 'Standard form') {
      return const Sss1StandardFormScreen();
    }
    if (subtopic == 'Indices') {
      return const BasicIndicesScreen();
    }
    if (subtopic == 'Product of indices (Product law)') {
      return const ProductOfIndicesScreen();
    }
    if (subtopic == 'Fractional indices') {
      return const FractionalIndicesScreen();
    }
    if (subtopic == 'Problems involving indicial equations') {
      return IndicialEquationsScreen();
    }
    if (subtopic == 'Relationship between indices and logarithms') {
      return IndicesAndLogsScreen();
    }
    if (subtopic == 'Use of graphs in logarithms') {
      return LogGraphsScreen();
    }
    if (subtopic == 'Use of logarithm tables') {
      return LogTablesScreen();
    }
    if (subtopic == 'Antilogarithm tables') {
      return AntilogTablesScreen();
    }
    if (subtopic == 'Application of logarithms to capital markets') {
      return CapitalMarketsScreen();
    }
    if (subtopic == 'Set notation') {
      return SetNotationScreen();
    }
    if (subtopic == 'Elements') {
      return SetElementsScreen();
    }
    if (subtopic == 'Operations on sets') {
      return SetOperationsScreen();
    }
    if (subtopic == 'Application of Venn diagrams to solving problems on sets') {
      return VennProblemsScreen();
    }
    if (subtopic == 'Change of subject of formula') {
      return Sss1ChangeOfSubjectScreen();
    }
    if (subtopic == 'Direct variation') {
      return DirectVariationScreen();
    }
    if (subtopic == 'Inverse variation') {
      return InverseVariationScreen();
    }
    if (subtopic == 'Joint variation') {
      return JointVariationScreen();
    }
    if (subtopic == 'Partial variation') {
      return PartialVariationScreen();
    }
    if (subtopic == 'Factorisation') {
      return Ss1QuadraticFactorisationScreen();
    }
    if (subtopic == 'Difference of two squares') {
      return Ss1DifferenceOfTwoSquaresScreen();
    }
    if (subtopic == 'Construction of quadratic equations with given roots') {
      return QuadraticConstructionScreen();
    }
    if (subtopic == 'Graphs of quadratic equations') {
      return QuadraticGraphsScreen();
    }
    if (subtopic == 'Word problems leading to quadratic equations') {
      return QuadraticWordProblemsScreen();
    }
    if (subtopic == 'Simple statements') {
      return SimpleStatementsScreen();
    }
    if (subtopic == 'True and false statements') {
      return TrueFalseStatementsScreen();
    }
    if (subtopic == 'Negation of logical statements') {
      return NegationStatementsScreen();
    }
    if (subtopic == 'Truth tables') {
      return TruthTablesScreen();
    }
    if (subtopic == 'Application to real-life situations') {
      return RealLifeLogicScreen();
    }
    if (subtopic == 'Compound statements') {
      return CompoundStatementsScreen();
    }
    if (subtopic == 'Connectives') {
      return ConnectivesScreen();
    }
    if (subtopic == 'Disjunction') {
      return DisjunctionScreen();
    }
    if (subtopic == 'Implicative (or conditional) statements') {
      return ImplicativeStatementsScreen();
    }
    if (subtopic == 'Bi-conditional statements') {
      return BiconditionalStatementsScreen();
    }
    if (subtopic == 'Tautology') {
      return TautologyScreen();
    }
    if (subtopic == 'Contradiction') {
      return ContradictionScreen();
    }
    if (subtopic == 'Basic geometrical constructions') {
      return BasicConstructionsScreen();
    }
    if (subtopic == 'Construction of triangles') {
      return TriangleConstructionsScreen();
    }
    if (subtopic == 'Construction of quadrilaterals and loci') {
      return QuadrilateralsScreen();
    }
    if (subtopic == 'Locus of a point') {
      return LocusOfAPointScreen();
    }
    if (subtopic == 'Angles') {
      return AnglesScreen();
    }
    if (subtopic == 'Elementary theorems') {
      return ElementaryTheoremsScreen();
    }
    if (subtopic == 'Polygons') {
      return PolygonsScreen();
    }
    if (subtopic == 'Isosceles and equilateral triangles') {
      return IsoscelesEquilateralScreen();
    }
    if (subtopic == 'Quadrilaterals') {
      return QuadrilateralsTheoremsScreen();
    }
    if (subtopic == 'More elementary theorems') {
      return MoreElementaryTheoremsScreen();
    }
    if (subtopic == 'Congruent triangles') {
      return CongruentTrianglesScreen();
    }
    if (subtopic == 'Intercept') {
      return CongruentTrianglesScreen();
    }
    if (subtopic == 'Sine, cosine and tangent') {
      return SineCosineTangentScreen();
    }
    if (subtopic == 'Complementary angles') {
      return ComplementaryAnglesScreen();
    }
    if (subtopic == 'Solving problems on right-angled triangle') {
      return SolvingRightTrianglesScreen();
    }
    if (subtopic == 'Pythagoras theorem') {
      return PythagorasTheoremScreen();
    }
    if (subtopic == 'Special angles: 45°, 30° and 60°') {
      return SpecialAnglesScreen();
    }
    if (subtopic == 'Introduction') {
      return GeneralAnglesIntroScreen();
    }
    if (subtopic == 'Trigonometrical ratios of angles between 0° and 360°') {
      return Ratios0To360Screen();
    }
    if (subtopic == 'Trigonometrical ratios of allied angles') {
      return AlliedAnglesScreen();
    }
    if (subtopic == 'Graphs of sine and cosine functions') {
      return GraphsSineCosineScreen();
    }
    if (subtopic == 'Areas and perimeters of plane shapes') {
      return AreasPerimetersScreen();
    }
    if (subtopic == 'Length of an arc of a circle') {
      return ArcLengthScreen();
    }
    if (subtopic == 'Perimeters of sectors and segments') {
      return PerimetersSectorsSegmentsScreen();
    }
    if (subtopic == 'Areas of sectors and segments of a circle') {
      return AreasSectorsSegmentsScreen();
    }
    if (subtopic == 'Relationship between the sector of a circle and the surface area of a cone') {
      return SectorAndConeScreen();
    }
    if (subtopic == 'Surface areas of solids') {
      return SurfaceAreasSolidsScreen();
    }
    if (subtopic == 'Volume of solid shapes') {
      return VolumeSolidsScreen();
    }
    if (subtopic == 'Surface area and volume of frustum') {
      return FrustumScreen();
    }
    if (subtopic == 'Surface areas and volumes of compound shapes') {
      return CompoundSolidsScreen();
    }
    if (subtopic == 'Statistics Introduction') {
      return StatisticsIntroScreen();
    }
    if (subtopic == 'Frequency tables') {
      return FrequencyDisributionTablesScreen();
    }
    if (subtopic == 'Graphical representation of data') {
      return GraphicalRepresentationScreen();
    }
    if (subtopic == 'Pie chart') {
      return PieChartSs1Screen();
    }
    if (subtopic == 'Frequency polygons') {
      return FrequencyPolygonsScreen();
    }


    return Scaffold(
      appBar: AppBar(
        title: Text('$topic - $subtopic'),
      ),
      body: Center(
        child: Text(
          'Content for $topic\n$subtopic',
          style: textTheme.titleLarge?.copyWith(
            color: Colors.deepPurple,
            fontWeight: FontWeight.bold,
            fontFamily: "Poppins",
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}