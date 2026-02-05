import 'package:flutter/material.dart';
import 'package:ticklearn_app/features/user/mcq_viewer/presentation/widgets/body.dart';

class MCQViewerScreen extends StatelessWidget {
  final List<int> topicIds;
  final String subject;
  final int subjectId;
  final int mcqs;
  final int shortQs;
  final int longQs;
  final bool auto;
  final String time;

  const MCQViewerScreen({
    super.key,
    required this.topicIds,
    required this.subject,
    required this.subjectId,
    required this.mcqs,
    required this.shortQs,
    required this.longQs,
    required this.auto,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MCQViewerScreenBody(
        topicIds: topicIds,
        subject: subject,
        subjectId: subjectId,
        mcqs: mcqs,
        shortQs: shortQs,
        longQs: longQs,
        auto: auto,
        time: time,
      ),
    );
  }
}
