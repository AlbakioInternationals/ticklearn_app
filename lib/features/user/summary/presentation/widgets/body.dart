import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/features/user/summary/application/summary_controller.dart';

class SummaryScreenBody extends ConsumerStatefulWidget {
  const SummaryScreenBody({super.key});

  @override
  ConsumerState<SummaryScreenBody> createState() => _SummaryScreenBodyState();
}

class _SummaryScreenBodyState extends ConsumerState<SummaryScreenBody> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(summaryControllerProvider.notifier).fetchSummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(summaryControllerProvider);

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
              onPressed: () => ref.read(summaryControllerProvider.notifier).fetchSummary(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Center(
      child: Text(
        state.summaryData.isEmpty
            ? 'No summary data available'
            : state.summaryData.toString(),
      ),
    );
  }
}
