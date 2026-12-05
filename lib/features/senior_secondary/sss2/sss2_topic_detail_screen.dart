import 'package:flutter/material.dart';
import 'package:math_guru/features/junior_secondary/jss2/bearings_and_distances/bearings_and_distances/bearings_and_distances_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/quadratic_equations/quadratic_word_problems/quadratic_word_problems_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/approximation_and_errors/approximations/approximations_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/approximation_and_errors/degree_of_accuracy/degree_of_accuracy_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/approximation_and_errors/percentage_error/percentage_error_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/circle_geometry/angles_in_a_circle/angles_in_a_circle_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/circle_geometry/chords_and_arcs/chords_and_arcs_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/circle_geometry/cyclic_quadrilaterals/cyclic_quadrilaterals_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/logarithms/logs_greater_than_one/logs_gt_one_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/logarithms/logs_less_than_one/logs_lt_one_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/logarithms/powers_roots_less_than_one/powers_roots_lt_one_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/logarithms/simple_log_equations/simple_log_equations_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/logarithms/standard_form_less_than_one/standard_form_lt_one_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/algebraic_process_1/completing_the_square/completing_the_square_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/algebraic_process_1/irrational_roots/irrational_roots_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/algebraic_process_1/quadratic_equations/quadratic_revision_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/algebraic_process_1/quadratic_formula/quadratic_formula_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/algebraic_process_1/sum_and_product_of_roots/sum_and_product_of_roots_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/trigonometry_sine_rule/the_sine_rule/the_sine_rule_screen.dart';
import 'package:math_guru/features/senior_secondary/sss2/trigonometry_sine_rule/trigonometric_ratios/trigonometric_ratios_screen.dart';

class Sss2TopicDetailScreen extends StatelessWidget {
  final String topic;
  final String subtopic;
  const Sss2TopicDetailScreen({
    super.key,
    required this.topic,
    required this.subtopic,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (subtopic == 'Logarithms of numbers greater than 1') {
      return const LogsGtOneScreen();
    }
    if (subtopic == 'Expressing numbers less than 1 in standard form') {
      return const StandardFormLtOneScreen();
    }
    if (subtopic == 'Logarithms of numbers less than 1') {
      return const LogsLtOneScreen();
    }
    if (subtopic == 'Powers and roots of numbers less than 1') {
      return const PowersRootsLtOneScreen();
    }
    if (subtopic == 'Solving simple logarithmic equations') {
      return const SimpleLogEquationsScreen();
    }
    if (subtopic == 'Chords and Arcs') {
      return const ChordsAndArcsScreen();
    }
    if (subtopic == 'Angles in a Circle') {
      return const AnglesInCircleScreen();
    }
    if (subtopic == 'Cyclic Quadrilaterals') {
      return const CyclicQuadrilateralsScreen();
    }
    if (subtopic == 'Quadratic Equation') {
      return const QuadraticRevisionScreen();
    }
    if (subtopic == 'Equations with Irrational Roots') {
      return const IrrationalRootsScreen();
    }
    if (subtopic == 'Completing the Square Method') {
      return const CompletingTheSquareScreen();
    }
    if (subtopic == 'The Quadratic Formula') {
      return const QuadraticFormulaScreen();
    }
    if (subtopic == 'Sum & Product of Roots') {
      return const SumAndProductOfRootsScreen();
    }
    if (subtopic == 'Word Problems Leading to Quadratic Equations') {
      return const QuadraticWordProblemsScreen();
    }
    if (subtopic == 'Approximation') {
      return const ApproximationsScreen();
    }
    if (subtopic == 'Percentage Error') {
      return const PercentageErrorScreen();
    }
    if (subtopic == 'Degree of Accuracy') {
      return const DegreeOfAccuracyScreen();
    }
    if (subtopic == 'Trigonometrical Ratio') {
      return const TrigonometricRatiosScreen();
    }
    if (subtopic == 'The Sine Rule') {
      return const TheSineRuleScreen();
    }
    if (subtopic == 'Bearings & Distances') {
      return const BearingsAndDistancesScreen();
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