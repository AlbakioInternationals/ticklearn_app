import 'package:flutter/material.dart';
import 'package:ticklearn_app/features/user/quick_test/presentation/widgets/body.dart';

class QuickTestScreen extends StatelessWidget {
  final int? topicId;
  final String? topicName;
  final List<int>? selectedTopics;

  const QuickTestScreen({
    super.key,
    this.topicId,
    this.topicName,
    this.selectedTopics,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: QuickTestScreenBody(
        topicId: topicId,
        topicName: topicName,
        selectedTopics: selectedTopics,
      ),
    );
  }
}
