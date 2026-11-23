import 'package:flutter/material.dart';
import 'package:math_guru/features/senior_secondary/sss1/number_base_system/base10_to_other_bases/base10_to_other_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/number_base_system/basic_operations/number_base_operations_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/number_base_system/computer_applications/computer_number_bases_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/number_base_system/decimal_fractions_to_base10/base_fraction_to_base10_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/number_base_system/equations_involving_bases/number_base_equations_screen.dart';
import 'package:math_guru/features/senior_secondary/sss1/number_base_system/other_bases_to_base10/other_to_base10_screen.dart';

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