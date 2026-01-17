import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database.dart';

/// データベースのプロバイダー（シングルトン）
final databaseProvider = Provider((ref) => AppDatabase());

/// 今日の総合評価を管理するプロバイダー
final todayOverallProvider =
    AsyncNotifierProvider<TodayOverallNotifier, ReviewLog?>(
      TodayOverallNotifier.new,
    );

class TodayOverallNotifier extends AsyncNotifier<ReviewLog?> {
  @override
  Future<ReviewLog?> build() async {
    final db = ref.read(databaseProvider);
    return db.getTodayOverall();
  }

  /// 総合評価をUpsert
  Future<void> upsertOverall(double rating, {String? note}) async {
    final db = ref.read(databaseProvider);
    await db.upsertOverall(rating: rating, note: note);
    ref.invalidateSelf();
  }
}

/// 今日のイベント一覧を管理するプロバイダー
final todayEventsProvider =
    AsyncNotifierProvider<TodayEventsNotifier, List<ReviewLog>>(
      TodayEventsNotifier.new,
    );

class TodayEventsNotifier extends AsyncNotifier<List<ReviewLog>> {
  @override
  Future<List<ReviewLog>> build() async {
    final db = ref.read(databaseProvider);
    return db.getTodayEvents();
  }

  /// イベントを追加
  Future<void> addEvent({
    required ReviewType type,
    required double rating,
    String? title,
    String? note,
    int? customCategoryId,
  }) async {
    final db = ref.read(databaseProvider);
    await db.addEvent(
      type: type,
      rating: rating,
      title: title,
      note: note,
      customCategoryId: customCategoryId,
    );
    ref.invalidateSelf();
  }

  /// イベントを削除
  Future<void> deleteEvent(int id) async {
    final db = ref.read(databaseProvider);
    await db.deleteLog(id);
    ref.invalidateSelf();
  }
}

/// カスタムカテゴリ一覧を管理するプロバイダー
final customCategoriesProvider =
    AsyncNotifierProvider<CustomCategoriesNotifier, List<CustomCategory>>(
      CustomCategoriesNotifier.new,
    );

class CustomCategoriesNotifier extends AsyncNotifier<List<CustomCategory>> {
  @override
  Future<List<CustomCategory>> build() async {
    final db = ref.read(databaseProvider);
    return db.getAllCustomCategories();
  }

  /// カスタムカテゴリを追加
  Future<void> addCategory({
    required String name,
    String icon = '📌',
    int color = 0xFF9E9E9E,
  }) async {
    final db = ref.read(databaseProvider);
    await db.addCustomCategory(name: name, icon: icon, color: color);
    ref.invalidateSelf();
  }

  /// カスタムカテゴリを削除
  Future<void> deleteCategory(int id) async {
    final db = ref.read(databaseProvider);
    await db.deleteCustomCategory(id);
    ref.invalidateSelf();
  }
}
