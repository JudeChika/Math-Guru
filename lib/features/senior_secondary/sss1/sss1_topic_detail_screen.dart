import 'package:flutter/material.dart';
import 'package:math_guru/features/junior_secondary/jss3/substitution_formulae_change/change_of_subject/change_of_subject_screen.dart';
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
import 'package:math_guru/features/senior_secondary/sss1/sets_1/elements/set_elements_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/sets_1/set_notation/set_notation_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/sets_2/operations_on_sets/set_operations_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/sets_2/venn_diagram_problems/venn_problems_screen.dart';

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
    if (subtopic == 'Change of subject of formulae') {
      return ChangeOfSubjectScreen();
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