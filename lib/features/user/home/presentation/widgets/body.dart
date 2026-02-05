import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/features/user/home/application/home_controller.dart';

class HomeBody extends ConsumerStatefulWidget {
  const HomeBody({super.key, required this.classId});
  final int classId;

  @override
  ConsumerState<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends ConsumerState<HomeBody> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(homeSubjectsControllerProvider(widget.classId).notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeSubjectsControllerProvider(widget.classId));
    final controller = ref.read(
      homeSubjectsControllerProvider(widget.classId).notifier,
    );

    return SafeArea(
      top: false, // shell appbar already uses top
      bottom: false,
      child: Column(
        children: [
          // Banner (offline/error)
          if (state.bannerMessage != null && state.bannerMessage!.isNotEmpty)
            _TopBanner(message: state.bannerMessage!),

          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.refresh,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // ---- RESPONSIVE GRID SETTINGS ----
                  // Fixed-ish card size, wrap as screen changes
                  const double minCardWidth = 160; // controls wrapping
                  const double maxCardWidth = 210; // prevents too-wide cards
                  const double gap = 14;

                  // how many cards can fit
                  final usableW = constraints.maxWidth - (16 * 2); // padding
                  int columns = (usableW / (minCardWidth + gap)).floor();
                  columns = columns.clamp(2, 4); // portrait: 2, landscape: 3-4

                  final totalGap = gap * (columns - 1);
                  final rawCardW = (usableW - totalGap) / columns;
                  final cardW = rawCardW.clamp(minCardWidth, maxCardWidth);

                  // ---- DATA ----
                  final items = state.subjectsRaw;

                  return CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      const SliverToBoxAdapter(child: SizedBox(height: 10)),

                      // Title row
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Text(
                                "Subjects",
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                              ),
                              const Spacer(),
                              if (state.loading)
                                const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),

                      const SliverToBoxAdapter(child: SizedBox(height: 12)),

                      // Loading (no cache)
                      if (state.loading && items.isEmpty)
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(18),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        ),

                      // Empty state
                      if (!state.loading && items.isEmpty)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(child: Text("No subjects found.")),
                        ),

                      // ✅ WRAP GRID (not SliverGrid) -> wraps on rotation naturally
                      if (items.isNotEmpty)
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverToBoxAdapter(
                            child: Wrap(
                              spacing: gap,
                              runSpacing: gap,
                              children: List.generate(items.length, (index) {
                                final m = items[index];
                                final title = (m['name'] ?? '').toString();
                                final img = (m['fullLogoUrl'] ?? '').toString();
                                final subjectId = m['id'] as int;

                                return SizedBox(
                                  width: cardW,
                                  height: 140, // ✅ fixed height
                                  child: _SubjectCard(
                                    title: title,
                                    imageUrl: img,
                                    onTap: () {
                                      debugPrint("Subject tapped: $title (ID: $subjectId)");
                                      // Navigate to chapters screen
                                      context.push(
                                        '/u/chapters',
                                        extra: {
                                          'subjectId': subjectId,
                                          'subjectName': title,
                                          'logoUrl': img,
                                          'subjectColor': null,
                                        },
                                      );
                                    },
                                  ),
                                );
                              }),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          Divider(color: AppColors.textSecondary),
        ],
      ),
    );
  }
}

// -------------------- Banner --------------------
class _TopBanner extends StatelessWidget {
  const _TopBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.banner,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: AppColors.primary, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------- Subject Card (inside same file) --------------------
class _SubjectCard extends StatelessWidget {
  const _SubjectCard({
    required this.title,
    required this.imageUrl,
    required this.onTap,
  });

  final String title;
  final String imageUrl;
  final VoidCallback onTap;

  IconData _fallbackIconFor(String title) {
    final t = title.toLowerCase();
    if (t.contains('chem')) return Icons.science_outlined;
    if (t.contains('bio')) return Icons.biotech_outlined;
    if (t.contains('phys')) return Icons.bolt_outlined;
    if (t.contains('math')) return Icons.calculate_outlined;
    if (t.contains('eng')) return Icons.menu_book_outlined;
    if (t.contains('urdu')) return Icons.translate_outlined;
    return Icons.school_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl.trim().isNotEmpty;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: hasImage
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Icon(
                            _fallbackIconFor(title),
                            size: 52,
                            color: AppColors.primary,
                          ),
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return SizedBox(
                              height: 28,
                              width: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                value: progress.expectedTotalBytes == null
                                    ? null
                                    : progress.cumulativeBytesLoaded /
                                          progress.expectedTotalBytes!,
                              ),
                            );
                          },
                        )
                      : Icon(
                          _fallbackIconFor(title),
                          size: 52,
                          color: AppColors.primary,
                        ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
