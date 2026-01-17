import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/database.dart';
import '../../logic/review_notifier.dart';
import '../common/star_rating_widget.dart';
import '../input/input_bottom_sheet.dart';

/// ホーム画面（タイムライン）
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayOverall = ref.watch(todayOverallProvider);
    final todayEvents = ref.watch(todayEventsProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ヘッダー
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('yyyy年M月d日（E）', 'ja').format(DateTime.now()),
                      style: TextStyle(color: Colors.grey[400], fontSize: 14),
                    ),
                    const Gap(4),
                    Text(
                      'StarLog',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),

            // Daily Overall Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: todayOverall.when(
                  data: (overall) => _DailyOverallCard(overall: overall),
                  loading: () => const _DailyOverallCardSkeleton(),
                  error: (e, _) => Text('エラー: $e'),
                ),
              ),
            ),

            const SliverGap(24),

            // カテゴリ別イベントリスト
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  '今日の記録',
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

            const SliverGap(12),

            todayEvents.when(
              data: (events) => events.isEmpty
                  ? const SliverToBoxAdapter(child: _EmptyEventsCard())
                  : _CategorizedEventsList(events: events),
              loading: () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SliverToBoxAdapter(child: Text('エラー: $e')),
            ),

            const SliverGap(100), // FABの下にスペース
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showInputBottomSheet(context),
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('記録'),
      ),
    );
  }
}

/// Daily Overall Card
class _DailyOverallCard extends StatelessWidget {
  const _DailyOverallCard({required this.overall});

  final ReviewLog? overall;

  @override
  Widget build(BuildContext context) {
    if (overall == null) {
      return _buildEmptyCard(context);
    }

    return GestureDetector(
      onTap: () => showInputBottomSheet(context, isOverallOnly: true),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.indigo.shade900, Colors.purple.shade900],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.purple.withAlpha(51),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('⭐', style: TextStyle(fontSize: 24)),
                const Gap(8),
                Text(
                  '今日の評価',
                  style: TextStyle(color: Colors.grey[300], fontSize: 14),
                ),
              ],
            ),
            const Gap(16),
            Center(
              child: StarRatingWidget(
                rating: overall!.rating,
                size: 40,
                readOnly: true,
              ),
            ),
            const Gap(8),
            Center(
              child: Text(
                '${overall!.rating}',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
            ),
            if (overall!.note != null && overall!.note!.isNotEmpty) ...[
              const Gap(16),
              Text(
                overall!.note!,
                style: TextStyle(color: Colors.grey[300], fontSize: 14),
              ),
            ],
            const Gap(8),
            Center(
              child: Text(
                'タップして編集',
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCard(BuildContext context) {
    return GestureDetector(
      onTap: () => showInputBottomSheet(context, isOverallOnly: true),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.amber.withAlpha(127), width: 2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            const Text('⭐', style: TextStyle(fontSize: 48)),
            const Gap(16),
            Text(
              '今日の星をつける',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Gap(8),
            Text(
              '1日を振り返って評価しましょう',
              style: TextStyle(color: Colors.grey[500], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

/// Daily Overall Cardのスケルトン
class _DailyOverallCardSkeleton extends StatelessWidget {
  const _DailyOverallCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: Colors.grey.withAlpha(38),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

/// イベント空の場合のカード
class _EmptyEventsCard extends StatelessWidget {
  const _EmptyEventsCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.grey.withAlpha(26),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.event_note_outlined,
                size: 48,
                color: Colors.grey[600],
              ),
              const Gap(12),
              Text(
                'まだイベントがありません',
                style: TextStyle(color: Colors.grey[500], fontSize: 14),
              ),
              const Gap(4),
              Text(
                '＋ボタンで記録を追加しましょう',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// カテゴリ別イベントリスト
class _CategorizedEventsList extends ConsumerWidget {
  const _CategorizedEventsList({required this.events});

  final List<ReviewLog> events;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customCategories = ref.watch(customCategoriesProvider);

    // カテゴリごとにグループ化
    final grouped = <String, List<ReviewLog>>{};

    for (final event in events) {
      String categoryKey;
      if (event.type == ReviewType.custom && event.customCategoryId != null) {
        categoryKey = 'custom_${event.customCategoryId}';
      } else {
        categoryKey = event.type.name;
      }
      grouped.putIfAbsent(categoryKey, () => []).add(event);
    }

    final categoryKeys = grouped.keys.toList();

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverList.builder(
        itemCount: categoryKeys.length,
        itemBuilder: (context, index) {
          final key = categoryKeys[index];
          final categoryEvents = grouped[key]!;

          // カテゴリの表示名とアイコンを取得
          String categoryName;
          String categoryIcon;

          if (key.startsWith('custom_')) {
            final categoryId = int.tryParse(key.replaceFirst('custom_', ''));
            categoryName = 'カスタム';
            categoryIcon = '🏷️';

            customCategories.whenData((categories) {
              final cat = categories
                  .where((c) => c.id == categoryId)
                  .firstOrNull;
              if (cat != null) {
                categoryName = cat.name;
                categoryIcon = cat.icon;
              }
            });
          } else {
            final type = ReviewType.values.firstWhere((t) => t.name == key);
            categoryName = type.displayName;
            categoryIcon = type.icon;
          }

          return Padding(
            padding: EdgeInsets.only(
              bottom: index < categoryKeys.length - 1 ? 20 : 0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // カテゴリヘッダー
                Row(
                  children: [
                    Text(categoryIcon, style: const TextStyle(fontSize: 20)),
                    const Gap(8),
                    Text(
                      categoryName,
                      style: TextStyle(
                        color: Colors.grey[300],
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Gap(12),
                // カテゴリ内のイベント
                ...categoryEvents.map(
                  (log) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _EventListItem(log: log),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// イベントリストアイテム
class _EventListItem extends ConsumerWidget {
  const _EventListItem({required this.log});

  final ReviewLog log;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: Key(log.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade900,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        ref.read(todayEventsProvider.notifier).deleteEvent(log.id);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.withAlpha(38),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (log.title != null && log.title!.isNotEmpty)
                    Text(
                      log.title!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                  const Gap(4),
                  StarRatingWidget(
                    rating: log.rating,
                    size: 16,
                    readOnly: true,
                  ),
                  // メモがある場合は表示
                  if (log.note != null && log.note!.isNotEmpty) ...[
                    const Gap(6),
                    Text(
                      log.note!,
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
