import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/database.dart';
import '../../logic/review_notifier.dart';
import '../common/category_chip.dart';
import '../common/star_rating_widget.dart';

/// 入力モーダルを表示
Future<void> showInputBottomSheet(
  BuildContext context, {
  bool isOverallOnly = false,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => InputBottomSheet(isOverallOnly: isOverallOnly),
  );
}

/// 選択可能な絵文字リスト
const List<String> availableIcons = [
  '📌',
  '💼',
  '🎮',
  '📚',
  '🎵',
  '🍴',
  '☕',
  '🏃',
  '🧘',
  '💪',
  '🧠',
  '❤️',
  '🎯',
  '✈️',
  '🏠',
  '🛒',
  '📱',
  '💻',
  '🎬',
  '🎨',
  '📝',
  '💡',
  '🔔',
  '⭐',
];

/// カテゴリ追加ダイアログ
Future<void> showAddCategoryDialog(BuildContext context, WidgetRef ref) async {
  final nameController = TextEditingController();
  String selectedIcon = '📌';

  final result = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('カテゴリを追加'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'カテゴリ名',
                hintText: '例: 仕事、趣味',
              ),
              autofocus: true,
            ),
            const Gap(20),
            Text(
              'アイコン',
              style: TextStyle(color: Colors.grey[400], fontSize: 14),
            ),
            const Gap(12),
            SizedBox(
              width: 280,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: availableIcons.map((icon) {
                  final isSelected = icon == selectedIcon;
                  return GestureDetector(
                    onTap: () => setState(() => selectedIcon = icon),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.amber.withAlpha(51)
                            : Colors.grey.withAlpha(38),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? Colors.amber : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(icon, style: const TextStyle(fontSize: 22)),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('追加'),
          ),
        ],
      ),
    ),
  );

  if (result == true && nameController.text.isNotEmpty) {
    await ref
        .read(customCategoriesProvider.notifier)
        .addCategory(name: nameController.text, icon: selectedIcon);
  }
}

/// 入力BottomSheet
class InputBottomSheet extends HookConsumerWidget {
  const InputBottomSheet({super.key, this.isOverallOnly = false});

  final bool isOverallOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedType = useState(
      isOverallOnly ? ReviewType.overall : ReviewType.event,
    );
    final selectedCustomCategoryId = useState<int?>(null);
    final rating = useState(3.0);
    final titleController = useTextEditingController();
    final noteController = useTextEditingController();
    final isLoading = useState(false);
    final isInitialized = useState(false);

    // Overall編集時に既存の値を読み込む
    final todayOverall = ref.watch(todayOverallProvider);
    final customCategories = ref.watch(customCategoriesProvider);

    useEffect(() {
      if (isOverallOnly && !isInitialized.value) {
        todayOverall.whenData((overall) {
          if (overall != null) {
            rating.value = overall.rating;
            noteController.text = overall.note ?? '';
            isInitialized.value = true;
          }
        });
      }
      return null;
    }, [todayOverall]);

    Future<void> handleSave() async {
      isLoading.value = true;
      try {
        if (selectedType.value == ReviewType.overall) {
          await ref
              .read(todayOverallProvider.notifier)
              .upsertOverall(
                rating.value,
                note: noteController.text.isEmpty ? null : noteController.text,
              );
        } else {
          await ref
              .read(todayEventsProvider.notifier)
              .addEvent(
                type: selectedType.value,
                rating: rating.value,
                title: titleController.text.isEmpty
                    ? null
                    : titleController.text,
                note: noteController.text.isEmpty ? null : noteController.text,
                customCategoryId: selectedType.value == ReviewType.custom
                    ? selectedCustomCategoryId.value
                    : null,
              );
        }
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      } finally {
        isLoading.value = false;
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ハンドル
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[600],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Gap(24),

              // タイトル
              Text(
                isOverallOnly ? '今日の星をつける' : '新しい記録',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Gap(24),

              // 星評価
              Center(
                child: StarRatingWidget(
                  rating: rating.value,
                  size: 48,
                  onRatingUpdate: (value) => rating.value = value,
                ),
              ),
              const Gap(8),
              Center(
                child: Text(
                  '${rating.value.toInt()}',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber[400],
                  ),
                ),
              ),
              const Gap(24),

              // カテゴリ選択（Overall以外）
              if (!isOverallOnly) ...[
                Text(
                  'カテゴリ',
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Gap(12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    // ビルトインカテゴリ（overall, custom以外）
                    for (final type in ReviewType.values.where(
                      (t) => t != ReviewType.overall && t != ReviewType.custom,
                    ))
                      CategoryChip(
                        type: type,
                        isSelected: selectedType.value == type,
                        onTap: () {
                          selectedType.value = type;
                          selectedCustomCategoryId.value = null;
                        },
                      ),
                    // カスタムカテゴリ
                    ...customCategories.maybeWhen(
                      data: (categories) => categories.map(
                        (cat) => _CustomCategoryChip(
                          category: cat,
                          isSelected:
                              selectedType.value == ReviewType.custom &&
                              selectedCustomCategoryId.value == cat.id,
                          onTap: () {
                            selectedType.value = ReviewType.custom;
                            selectedCustomCategoryId.value = cat.id;
                          },
                        ),
                      ),
                      orElse: () => <Widget>[],
                    ),
                    // 追加ボタン
                    GestureDetector(
                      onTap: () => showAddCategoryDialog(context, ref),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.withAlpha(38),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.grey.withAlpha(76)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add, size: 16, color: Colors.grey[400]),
                            const SizedBox(width: 4),
                            Text(
                              '追加',
                              style: TextStyle(color: Colors.grey[400]),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const Gap(24),

                // タイトル入力
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'タイトル（任意）',
                    hintText: '例: ランチ、朝の散歩',
                    filled: true,
                    fillColor: Colors.grey.withAlpha(38),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const Gap(16),
              ],

              // メモ入力
              TextField(
                controller: noteController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'メモ（任意）',
                  hintText: isOverallOnly ? '今日はどんな1日でしたか？' : '詳細を記録...',
                  filled: true,
                  fillColor: Colors.grey.withAlpha(38),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const Gap(24),

              // 保存ボタン
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading.value ? null : handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          '保存',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const Gap(16),
            ],
          ),
        ),
      ),
    );
  }
}

/// カスタムカテゴリチップ
class _CustomCategoryChip extends StatelessWidget {
  const _CustomCategoryChip({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final CustomCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final chipColor = Color(category.color);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? chipColor.withAlpha(51)
              : Colors.grey.withAlpha(38),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? chipColor : Colors.grey.withAlpha(76),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(category.icon, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              category.name,
              style: TextStyle(
                color: isSelected ? chipColor : Colors.grey[400],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
