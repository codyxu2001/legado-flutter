part of '../app_database.dart';

/// 书籍-分组多对多关系 DAO（Flutter 扩展）。
///
/// Flutter schema 用独立表 `book_group_members` 替代 Android `Book.group`
/// 位标记。无对应 Android DAO，作为 Flutter 文本阅读主链路的分组关系访问器。
@DriftAccessor(tables: <Type>[BookGroupMembers])
class BookGroupMemberDao extends DatabaseAccessor<AppDatabase>
    with _$BookGroupMemberDaoMixin {
  BookGroupMemberDao(super.db);

  /// 查询某分组的全部书籍 URL。
  Future<List<String>> bookUrlsByGroup(BigInt groupId) {
    return (select(
      bookGroupMembers,
    )..where((t) => t.groupId.equals(groupId))).map((row) => row.bookUrl).get();
  }

  /// 查询某书籍所属的全部分组 ID。
  Future<List<BigInt>> groupIdsByBook(String bookUrl) {
    return (select(
      bookGroupMembers,
    )..where((t) => t.bookUrl.equals(bookUrl))).map((row) => row.groupId).get();
  }

  /// 监听某分组的书籍 URL 列表。
  Stream<List<String>> watchBookUrlsByGroup(BigInt groupId) {
    return (select(bookGroupMembers)..where((t) => t.groupId.equals(groupId)))
        .map((row) => row.bookUrl)
        .watch();
  }

  /// 监听某书籍的分组 ID 列表。
  Stream<List<BigInt>> watchGroupIdsByBook(String bookUrl) {
    return (select(bookGroupMembers)..where((t) => t.bookUrl.equals(bookUrl)))
        .map((row) => row.groupId)
        .watch();
  }

  /// 添加成员关系（已存在则忽略）。
  Future<void> addMember({
    required String bookUrl,
    required BigInt groupId,
    required DateTime createdAt,
  }) {
    return into(bookGroupMembers).insert(
      BookGroupMembersCompanion.insert(
        bookUrl: bookUrl,
        groupId: groupId,
        createdAt: createdAt,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  /// 批量添加成员关系（已存在则忽略）。
  Future<void> addMembers(List<BookGroupMembersCompanion> members) async {
    await batch((batch) {
      batch.insertAll(
        bookGroupMembers,
        members,
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  /// 移除成员关系。
  Future<int> removeMember(String bookUrl, BigInt groupId) {
    return (delete(bookGroupMembers)
          ..where((t) => t.bookUrl.equals(bookUrl) & t.groupId.equals(groupId)))
        .go();
  }

  /// 移除某书籍的全部分组关系。
  Future<int> removeByBook(String bookUrl) {
    return (delete(
      bookGroupMembers,
    )..where((t) => t.bookUrl.equals(bookUrl))).go();
  }

  /// 移除某分组的全部成员关系。
  Future<int> removeByGroup(BigInt groupId) {
    return (delete(
      bookGroupMembers,
    )..where((t) => t.groupId.equals(groupId))).go();
  }
}
