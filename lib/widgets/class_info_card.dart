import 'package:flutter/material.dart';

import '../data/dummy_data.dart';

/// Shows the class name and section.
class ClassInfoCard extends StatelessWidget {
  const ClassInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.class_),
        title: Text(DummyData.className),
        subtitle: Text('Section: ${DummyData.section}'),
      ),
    );
  }
}