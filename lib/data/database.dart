import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// ReviewType - 記録の種類（ビルトイン）
enum ReviewType {
  overall, // その日の総合評価（1日1件のみ）
  event, // 個別イベント
  health, // 体調
  mental, // メンタル状態
  custom, // カスタムカテゴリ
}

extension ReviewTypeExtension on ReviewType {
  String get displayName {
    switch (this) {
      case ReviewType.overall:
        return '総合';
      case ReviewType.event:
        return 'イベント';
      case ReviewType.health:
        return '体調';
      case ReviewType.mental:
        return 'メンタル';
      case ReviewType.custom:
        return 'カスタム';
    }
  }

  String get icon {
    switch (this) {
      case ReviewType.overall:
        return '⭐';
      case ReviewType.event:
        return '📅';
      case ReviewType.health:
        return '💪';
      case ReviewType.mental:
        return '🧠';
      case ReviewType.custom:
        return '🏷️';
    }
  }
}

/// カスタムカテゴリテーブル
class CustomCategories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get icon => text().withDefault(const Constant('📌'))();
  IntColumn get color => integer().withDefault(const Constant(0xFF9E9E9E))();
  DateTimeColumn get createdAt => dateTime()();
}

/// ReviewLogsテーブル定義
class ReviewLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get timestamp => dateTime()();
  RealColumn get rating => real()();
  IntColumn get type => intEnum<ReviewType>()();
  TextColumn get title => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get dateKey => text()(); // YYYY-MM-DD形式
  IntColumn get customCategoryId =>
      integer().nullable().references(CustomCategories, #id)();
}

/// AppDatabase - Driftデータベース
@DriftDatabase(tables: [ReviewLogs, CustomCategories])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.createTable(customCategories);
          await m.addColumn(reviewLogs, reviewLogs.customCategoryId);
        }
      },
    );
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'starlog_db');
  }

  /// 今日の日付キーを取得
  static String todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  // ========== カスタムカテゴリ操作 ==========

  /// 全カスタムカテゴリを取得
  Future<List<CustomCategory>> getAllCustomCategories() {
    return (select(
      customCategories,
    )..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
  }

  /// カスタムカテゴリを追加
  Future<int> addCustomCategory({
    required String name,
    String icon = '📌',
    int color = 0xFF9E9E9E,
  }) {
    return into(customCategories).insert(
      CustomCategoriesCompanion(
        name: Value(name),
        icon: Value(icon),
        color: Value(color),
        createdAt: Value(DateTime.now()),
      ),
    );
  }

  /// カスタムカテゴリを削除
  Future<int> deleteCustomCategory(int id) {
    return (delete(customCategories)..where((t) => t.id.equals(id))).go();
  }

  // ========== ReviewLog操作 ==========

  /// 指定日のログを全て取得
  Future<List<ReviewLog>> getLogsForDate(String dateKey) {
    return (select(reviewLogs)..where((t) => t.dateKey.equals(dateKey))).get();
  }

  /// 今日の総合評価を取得
  Future<ReviewLog?> getTodayOverall() {
    return (select(reviewLogs)
          ..where((t) => t.dateKey.equals(todayKey()))
          ..where((t) => t.type.equals(ReviewType.overall.index)))
        .getSingleOrNull();
  }

  /// 今日のイベントログ一覧を取得（overall以外）
  Future<List<ReviewLog>> getTodayEvents() {
    return (select(reviewLogs)
          ..where((t) => t.dateKey.equals(todayKey()))
          ..where((t) => t.type.isNotValue(ReviewType.overall.index))
          ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
        .get();
  }

  /// 総合評価のUpsert（1日1件のみ保証）
  Future<void> upsertOverall({required double rating, String? note}) async {
    final existing = await getTodayOverall();
    final now = DateTime.now();
    final key = todayKey();

    if (existing != null) {
      await (update(reviewLogs)..where((t) => t.id.equals(existing.id))).write(
        ReviewLogsCompanion(
          rating: Value(rating),
          note: Value(note),
          timestamp: Value(now),
        ),
      );
    } else {
      await into(reviewLogs).insert(
        ReviewLogsCompanion(
          timestamp: Value(now),
          rating: Value(rating),
          type: Value(ReviewType.overall),
          note: Value(note),
          dateKey: Value(key),
        ),
      );
    }
  }

  /// イベントログを追加
  Future<void> addEvent({
    required ReviewType type,
    required double rating,
    String? title,
    String? note,
    int? customCategoryId,
  }) async {
    final now = DateTime.now();
    final key = todayKey();

    await into(reviewLogs).insert(
      ReviewLogsCompanion(
        timestamp: Value(now),
        rating: Value(rating),
        type: Value(type),
        title: Value(title),
        note: Value(note),
        dateKey: Value(key),
        customCategoryId: Value(customCategoryId),
      ),
    );
  }

  /// ログを削除
  Future<int> deleteLog(int id) {
    return (delete(reviewLogs)..where((t) => t.id.equals(id))).go();
  }
}
