import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Data structure for topics and their subtopics
const Map<String, List<String>> sss2Topics = {
  'Numerical Processes 1: Logarithms': [
    'Logarithms of numbers greater than 1',
    'Expressing numbers less than 1 in standard form',
    'Logarithms of numbers less than 1',
    'Powers and roots of numbers less than 1',
    'Solving simple logarithmic equations',
  ],
  'Circle Geometry': [
    'Chords and Arcs',
    'Angles in a Circle',
    'Cyclic Quadrilaterals',
  ],
  'Algebraic Process 1: Quadratic Equation': [
    'Quadratic Equation',
    'Equations with Irrational Roots',
    'Completing the Square Method',
    'The Quadratic Formula',
    'Sum & Product of Roots',
    'Word Problems Leading to Quadratic Equations',
  ],
  'Numerical Processes 2: Approximation & Errors': [
    'Approximation',
    'Percentage Error',
    'Degree of Accuracy',
  ],
  'Trigonometry 1: The Sine Rule': [
    'Trigonometrical Ratio',
    'The Sine Rule',
    'Bearings & Distances',
  ],
  'Geometrical Ratios': [
    'Equal Intercepts',
    'Proportional Division of the Sides of a Triangle',
    'Bisector on an Angle in a Triangle',
    'Similar Triangles',
  ],
  'Algebraic Processes 2: Simultaneous Linear & Quadratic Equations': [
    'Simultaneous Linear Equation',
    'Simultaneous Linear Equation & Quadratic Equation',
  ],
  'Statistics 1: Measures of Central Tendency': [
    'The Mean',
    'Median & Mode',
    'Comparison and Mean & Mode',
    'Rates & Mixtures',
  ],
  'Trigonometry 2: The Cosine Rule': [
    'The Cosine Rule',
    'Combining Sine & Cosine Rules',
    'Bearings & Distances',
  ],
  'Algebraic Processes 3: Linear Inequalities': [
    'Linear Inequalities in One Variable',
    'Linear Inequalities in Two Variables',
    'Linear Programming',
  ],
  'Statistics 2: Probability': [
    'Experimental Probability',
    'Theoretical Probability',
    'Combines Probabilities',
    'Outcome Tables and Tree Diagrams',
  ],
  'Circle Geometry 2: Tangents': [
    'Tangent to a Circle',
    'Tangents from an External Point',
    'Alternate Segment',
  ],
  'Vectors': [
    'Vector Quantities',
    'Sum & Difference Vectors',
    'Scalar Multiplication',
    'Vector Components',
    'Vector Algebra',
  ],
  'Statistics 3: Grouped Data': [
    'Presentation of Grouped Data',
    'Measures of Central Tendency',
    'Cumulative Frequency',
  ],
  'Transformation Geometry': [
    'Congruences',
    'Properties of Plane Shapes',
    'Enlargement',
    'Combining Transformations',
  ],
  'Algebraic Processes 4: Gradients of Straight Lines & Curves': [
    'Gradient of a Straight Line',
    'Sketching Graphs of Straight Lines',
    'Equations of a Straight Line',
    'Gradient of a Curve',
  ],
  'Algebraic Processes 5: Algebraic Fractions': [
    'Simplification of Fractions',
    'Substitution in Fractions',
    'Equations With Fractions',
    'Undefined Fractions',
  ],
  'Numerical Processes 3: Sequences & Series': [
    'Sequences',
    'Arithmetic Progression',
    'Geometric Progression',
    'Series',
    'The Sum of an Arithmetic Series',
    'The Sum of a Geometric Series',
  ],
  'Statistics 4: Measures of Dispersion': [
    'Dispersion & Variation',
    'Measures of Dispersion',
    'Standard Deviation',
  ],
  'Logical Reasoning Valid Argument': [
    'Simple & Compound Statements',
    'Valid Argument',
    'Standard Deviation',
  ],
};

class Sss2TopicsScreen extends StatelessWidget {
  const Sss2TopicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SSS 2 Topics'),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Select a topic",
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 20,
                color: Colors.purple,
              ),
            ),
            const SizedBox(height: 5),
            Expanded(
              child: ListView(
                children: [
                  for (final entry in sss2Topics.entries)
                    _TopicExpansionTile(
                      topic: entry.key,
                      subtopics: entry.value,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicExpansionTile extends StatelessWidget {
  final String topic;
  final List<String> subtopics;
  const _TopicExpansionTile({required this.topic, required this.subtopics});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ExpansionTile(
        title: Text(
          topic,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.purple,
          ),
        ),
        children: [
          for (final subtopic in subtopics)
            ListTile(
              title: Text(
                subtopic,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: (textTheme.bodySmall?.fontSize ?? 12) + 3, // Slightly larger than bodySmall but smaller than bodyMedium
                  color: Colors.black,
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 15),
              onTap: () {
                context.push(
                  '/sss2-topic/${Uri.encodeComponent(topic)}/${Uri.encodeComponent(subtopic)}',
                );
              },
            ),
        ],
      ),
    );
  }
}