import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/features/user/subjects/application/subjects_controller.dart';

class SubjectScreenBody extends ConsumerStatefulWidget {
  final int classId;

  const SubjectScreenBody({super.key, required this.classId});

  @override
  ConsumerState<SubjectScreenBody> createState() => _SubjectScreenBodyState();
}

class _SubjectScreenBodyState extends ConsumerState<SubjectScreenBody> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(subjectsControllerProvider.notifier).fetchSubjects(widget.classId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(subjectsControllerProvider);

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              state.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.red),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => ref
                  .read(subjectsControllerProvider.notifier)
                  .fetchSubjects(widget.classId),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.subjects.isEmpty) {
      return const Center(
        child: Text('No subjects available'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.subjects.length,
      itemBuilder: (context, index) {
        final subject = state.subjects[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(subject.name),
            subtitle: subject.description != null
                ? Text(subject.description!)
                : null,
            trailing: subject.isLocked
                ? const Icon(Icons.lock, color: Colors.grey)
                : const Icon(Icons.arrow_forward_ios),
          ),
        );
      },
    );
  }
}
